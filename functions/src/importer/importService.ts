// Backend service: place import, Firestore writes, and sync logs.
import {getFirestore, FieldValue} from "firebase-admin/firestore";
import {logger} from "firebase-functions";

import {searchPlacesByText} from "./googlePlaces";
import {mapGooglePlaceToFirestore, protectManualEdits} from "./placeMapper";
import {HAFAR_AL_BATIN_LOCATION_RESTRICTION} from "../shared/config";
import {
  GoogleTextSearchPlace,
  ImportResult,
  PlaceCategory,
  PlaceDocument,
} from "../shared/types";

const MAX_BATCH_WRITES = 450;

type WriteOperation = {
  ref: FirebaseFirestore.DocumentReference;
  data: Record<string, unknown>;
  merge?: boolean;
};

export async function importPlacesForCategory(params: {
  apiKey: string;
  category: PlaceCategory;
  textQuery?: string;
  textQueries?: readonly string[];
  triggeredBy: "callable" | "scheduled";
  uid?: string;
}): Promise<ImportResult> {
  const db = getFirestore();
  const textQueries = normalizeTextQueries(params.textQueries ?? params.textQuery);
  const textQueryLabel = textQueries.join(" | ");
  const startedAt = FieldValue.serverTimestamp();
  const logRef = db.collection("sync_logs").doc();

  await logRef.set({
    category: params.category,
    textQuery: textQueryLabel,
    queryCount: textQueries.length,
    triggeredBy: params.triggeredBy,
    triggeredByUid: params.uid ?? null,
    status: "running",
    startedAt,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });

  try {
    const googlePlaces = await searchPlacesForCategory(
      params.apiKey,
      params.category,
      textQueries,
      async (downloadedCount) => {
        await logRef.set({
          fetchedCount: downloadedCount,
          updatedAt: FieldValue.serverTimestamp(),
        }, {merge: true});
      },
    );
    const incomingPlaces = googlePlaces
      .map((place) => mapGooglePlaceToFirestore(place, params.category))
      .filter((place): place is Omit<PlaceDocument, "createdAt"> => place !== null);

    await logRef.set({
      fetchedCount: incomingPlaces.length,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});

    let createdCount = 0;
    let updatedCount = 0;
    const fetchedPlaceIds = new Set<string>();
    const writeQueue: WriteOperation[] = [];

    const docRefs = incomingPlaces.map((place) =>
      db.collection("places").doc(place.googlePlaceId),
    );
    const existingSnapshots = docRefs.length > 0 ?
      await db.getAll(...docRefs) :
      [];

    for (let i = 0; i < incomingPlaces.length; i += 1) {
      const place = incomingPlaces[i];
      const docRef = docRefs[i];
      const existingSnapshot = existingSnapshots[i];
      fetchedPlaceIds.add(place.googlePlaceId);

      if (existingSnapshot && existingSnapshot.exists) {
        const existingData = existingSnapshot.data() ?? {};
        const nextData = protectManualEdits(place, existingData);
        writeQueue.push({ref: docRef, data: nextData, merge: true});
        updatedCount += 1;
      } else {
        writeQueue.push({
          ref: docRef,
          data: {
            ...place,
            createdAt: FieldValue.serverTimestamp(),
          },
        });
        createdCount += 1;
      }
    }

    await logRef.set({
      createdCount,
      updatedCount,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});

    await commitWriteQueue(writeQueue);
    const disabledCount = await disableMissingPlaces(params.category, fetchedPlaceIds);

    const result: ImportResult = {
      category: params.category,
      textQuery: textQueryLabel,
      queryCount: textQueries.length,
      fetchedCount: incomingPlaces.length,
      createdCount,
      updatedCount,
      disabledCount,
    };

    await logRef.set({
      ...result,
      status: "success",
      finishedAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});

    return result;
  } catch (error) {
    logger.error("Place import failed", error);
    await logRef.set({
      status: "failed",
      errorMessage: error instanceof Error ? error.message : String(error),
      finishedAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
    throw error;
  }
}

async function searchPlacesForCategory(
  apiKey: string,
  category: PlaceCategory,
  textQueries: readonly string[],
  onProgress?: (downloadedCount: number) => Promise<void>,
): Promise<GoogleTextSearchPlace[]> {
  const placesById = new Map<string, GoogleTextSearchPlace>();
  const searchOptions = searchOptionsForCategory(category);
  const PARALLEL_BATCH_SIZE = 8;

  for (let i = 0; i < textQueries.length; i += PARALLEL_BATCH_SIZE) {
    const batch = textQueries.slice(i, i + PARALLEL_BATCH_SIZE);
    const results = await Promise.all(
      batch.map((textQuery) =>
        searchPlacesByText(apiKey, textQuery, searchOptions).catch((err) => {
          logger.warn(`Search query failed: "${textQuery}"`, err);
          return [] as GoogleTextSearchPlace[];
        }),
      ),
    );
    for (const places of results) {
      for (const place of places) {
        if (place.id) {
          placesById.set(place.id, place);
        }
      }
    }
    if (onProgress) {
      await onProgress(placesById.size);
    }
  }

  return [...placesById.values()];
}

function searchOptionsForCategory(category: PlaceCategory) {
  void category;
  return {locationRestriction: HAFAR_AL_BATIN_LOCATION_RESTRICTION};
}

function normalizeTextQueries(
  value: string | readonly string[] | undefined,
): string[] {
  const queries = Array.isArray(value) ? value : [value ?? ""];
  const normalized = queries
    .map((query) => query.trim())
    .filter((query) => query.length >= 3);

  if (normalized.length === 0) {
    throw new Error("At least one valid text query is required.");
  }

  return [...new Set(normalized)];
}

export async function disableMissingPlaces(
  category: PlaceCategory,
  fetchedPlaceIds: Set<string>,
): Promise<number> {
  const db = getFirestore();
  const snapshot = await db
    .collection("places")
    .where("category", "==", category)
    .where("source", "==", "google_places")
    .where("isActive", "==", true)
    .get();

  let disabledCount = 0;
  let batch = db.batch();
  let writeCount = 0;

  for (const doc of snapshot.docs) {
    const data = doc.data();
    if (
      data.manualEdited === true ||
      !data.googlePlaceId ||
      fetchedPlaceIds.has(data.googlePlaceId)
    ) {
      continue;
    }

    batch.set(doc.ref, {
      isActive: false,
      updatedAt: FieldValue.serverTimestamp(),
    }, {merge: true});
    writeCount += 1;
    disabledCount += 1;

    if (writeCount >= MAX_BATCH_WRITES) {
      await batch.commit();
      batch = db.batch();
      writeCount = 0;
    }
  }

  if (writeCount > 0) {
    await batch.commit();
  }

  return disabledCount;
}

async function commitWriteQueue(
  writeQueue: WriteOperation[],
): Promise<void> {
  for (let index = 0; index < writeQueue.length; index += MAX_BATCH_WRITES) {
    const chunk = writeQueue.slice(index, index + MAX_BATCH_WRITES);
    const batch = getFirestore().batch();
    for (const operation of chunk) {
      if (operation.merge) {
        batch.set(operation.ref, operation.data, {merge: true});
      } else {
        batch.set(operation.ref, operation.data);
      }
    }
    await batch.commit();
  }
}
