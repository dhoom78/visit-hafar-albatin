// Backend callable functions: admin import, preview, save, and sync actions.
import {onCall, HttpsError} from "firebase-functions/v2/https";
import {FieldValue, getFirestore} from "firebase-admin/firestore";

import {assertAdmin} from "../admin/assertAdmin";
import {
  EXTENDED_IMPORT_QUERIES,
  HAFAR_AL_BATIN_LOCATION_RESTRICTION,
  googlePlacesApiKey,
} from "../shared/config";
import {
  GooglePlaceCandidate,
  GooglePlacePreviewResult,
  GoogleTextSearchPlace,
  ImportPlacesInput,
  ReviewedGooglePlacesSaveResult,
  placeCategories,
} from "../shared/types";
import {importPlacesForCategory} from "./importService";
import {searchPlacesByText} from "./googlePlaces";
import {mapGooglePlaceToFirestore} from "./placeMapper";

export const importPlacesByCategory = onCall(
  {
    secrets: [googlePlacesApiKey],
    timeoutSeconds: 540,
    memory: "1GiB",
    invoker: "public",
  },
  async (request) => {
    const uid = await assertAdmin(request.auth);
    const input = validateImportInput(request.data);

    const extendedQueries = EXTENDED_IMPORT_QUERIES[input.category];
    const textQueries = Array.from(
      new Set([input.textQuery, ...extendedQueries]),
    );

    return importPlacesForCategory({
      apiKey: googlePlacesApiKey.value(),
      category: input.category,
      textQueries,
      triggeredBy: "callable",
      uid,
    });
  },
);

export const syncAllPlaces = onCall(
  {
    secrets: [googlePlacesApiKey],
    timeoutSeconds: 540,
    memory: "1GiB",
    invoker: "public",
  },
  async (request) => {
    const uid = await assertAdmin(request.auth);
    const apiKey = googlePlacesApiKey.value();
    const categories = placeCategories;
    const results = [];

    for (const category of categories) {
      results.push(
        await importPlacesForCategory({
          apiKey,
          category,
          textQueries: EXTENDED_IMPORT_QUERIES[category],
          triggeredBy: "callable",
          uid,
        }),
      );
    }

    return {
      results,
      fetchedCount: results.reduce((total, item) => total + item.fetchedCount, 0),
      createdCount: results.reduce((total, item) => total + item.createdCount, 0),
      updatedCount: results.reduce((total, item) => total + item.updatedCount, 0),
      disabledCount: results.reduce((total, item) => total + item.disabledCount, 0),
    };
  },
);

export const previewGooglePlacesByCategory = onCall(
  {
    secrets: [googlePlacesApiKey],
    timeoutSeconds: 540,
    memory: "1GiB",
    invoker: "public",
  },
  async (request): Promise<GooglePlacePreviewResult> => {
    await assertAdmin(request.auth);
    const input = validateImportInput(request.data);
    const textQueries = importQueriesForInput(input);
    const googlePlacesById = new Map<string, GoogleTextSearchPlace>();

    for (const textQuery of textQueries) {
      const places = await searchPlacesByText(googlePlacesApiKey.value(), textQuery, {
        locationRestriction: HAFAR_AL_BATIN_LOCATION_RESTRICTION,
      });

      for (const place of places) {
        if (place.id) {
          googlePlacesById.set(place.id, place);
        }
      }
    }

    const mappedPlaces = [...googlePlacesById.values()]
      .map((place) => mapGooglePlaceToFirestore(place, input.category))
      .filter((place): place is NonNullable<typeof place> => place !== null);

    const db = getFirestore();
    const docRefs = mappedPlaces.map((place) =>
      db.collection("places").doc(place.googlePlaceId),
    );
    const existingSnapshots = docRefs.length > 0 ?
      await db.getAll(...docRefs) :
      [];

    let existingCount = 0;
    const candidates: GooglePlaceCandidate[] = mappedPlaces.map((place, index) => {
      const exists = existingSnapshots[index]?.exists === true;
      if (exists) existingCount += 1;

      return {
        name: place.name,
        nameAr: place.nameAr,
        category: place.category,
        city: place.city,
        address: place.address,
        lat: place.lat,
        lng: place.lng,
        googlePlaceId: place.googlePlaceId,
        googleMapsUrl: place.googleMapsUrl,
        rating: place.rating,
        userRatingsTotal: place.userRatingsTotal,
        phone: place.phone,
        website: place.website,
        photoUrl: place.photoUrl,
        types: place.types,
        source: place.source,
        isActive: place.isActive,
        isFeatured: place.isFeatured,
        isVerified: place.isVerified,
        manualEdited: place.manualEdited,
        lastSyncedAt: null,
        exists,
      };
    });

    return {
      category: input.category,
      textQuery: textQueries.join(" | "),
      queryCount: textQueries.length,
      fetchedCount: candidates.length,
      existingCount,
      candidates,
    };
  },
);

export const saveReviewedGooglePlaces = onCall(
  {
    timeoutSeconds: 540,
    memory: "1GiB",
    invoker: "public",
  },
  async (request): Promise<ReviewedGooglePlacesSaveResult> => {
    await assertAdmin(request.auth);
    const input = validateReviewedGooglePlacesInput(request.data);
    const db = getFirestore();

    let createdCount = 0;
    const updatedCount = 0;
    let skippedExistingCount = 0;
    const savedIds: string[] = [];

    for (const candidate of input.places) {
      const docRef = db.collection("places").doc(candidate.googlePlaceId);
      const existingSnapshot = await docRef.get();

      if (existingSnapshot.exists) {
        skippedExistingCount += 1;
        continue;
      }

      const placeData = removeReviewFields(candidate);
      const nextData = {
        ...placeData,
        lastSyncedAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
      };

      await docRef.set({
        ...nextData,
        createdAt: FieldValue.serverTimestamp(),
      });
      createdCount += 1;

      savedIds.push(docRef.id);
    }

    return {createdCount, updatedCount, skippedExistingCount, savedIds};
  },
);

function validateImportInput(data: unknown): ImportPlacesInput {
  if (!data || typeof data !== "object") {
    throw new HttpsError("invalid-argument", "Missing import request data.");
  }

  const input = data as Partial<ImportPlacesInput>;

  if (!input.category || !placeCategories.includes(input.category)) {
    throw new HttpsError("invalid-argument", "Invalid place category.");
  }

  if (!input.textQuery || input.textQuery.trim().length < 3) {
    throw new HttpsError("invalid-argument", "A valid textQuery is required.");
  }

  return {
    category: input.category,
    textQuery: input.textQuery.trim(),
  };
}

function importQueriesForInput(input: ImportPlacesInput): string[] {
  const extendedQueries = EXTENDED_IMPORT_QUERIES[input.category];
  return Array.from(new Set([input.textQuery, ...extendedQueries]));
}

function validateReviewedGooglePlacesInput(data: unknown): {
  places: GooglePlaceCandidate[];
} {
  if (!data || typeof data !== "object") {
    throw new HttpsError("invalid-argument", "Missing places to save.");
  }

  const places = (data as {places?: unknown}).places;
  if (!Array.isArray(places) || places.length === 0) {
    throw new HttpsError("invalid-argument", "Select at least one place.");
  }

  return {
    places: places.map(validateGooglePlaceCandidate),
  };
}

function validateGooglePlaceCandidate(value: unknown): GooglePlaceCandidate {
  if (!value || typeof value !== "object") {
    throw new HttpsError("invalid-argument", "Invalid place candidate.");
  }

  const place = value as Partial<GooglePlaceCandidate>;
  if (!place.googlePlaceId || typeof place.googlePlaceId !== "string") {
    throw new HttpsError("invalid-argument", "Missing Google place ID.");
  }

  if (!place.category || !placeCategories.includes(place.category)) {
    throw new HttpsError("invalid-argument", "Invalid place category.");
  }

  return {
    name: stringValue(place.name),
    nameAr: stringValue(place.nameAr || place.name),
    category: place.category,
    city: "Hafr Al Batin",
    address: stringValue(place.address),
    lat: numberValue(place.lat),
    lng: numberValue(place.lng),
    googlePlaceId: place.googlePlaceId,
    googleMapsUrl: stringValue(place.googleMapsUrl),
    rating: numberValue(place.rating),
    userRatingsTotal: numberValue(place.userRatingsTotal),
    phone: stringValue(place.phone),
    website: stringValue(place.website),
    photoUrl: stringValue(place.photoUrl),
    types: Array.isArray(place.types) ?
      place.types.filter((item): item is string => typeof item === "string") :
      [],
    source: "google_places",
    isActive: place.isActive !== false,
    isFeatured: place.isFeatured === true,
    isVerified: place.isVerified === true,
    manualEdited: false,
    lastSyncedAt: null,
    exists: place.exists === true,
  };
}

function removeReviewFields(
  candidate: GooglePlaceCandidate,
): Omit<GooglePlaceCandidate, "exists" | "lastSyncedAt"> {
  const {exists, lastSyncedAt, ...placeData} = candidate;
  void exists;
  void lastSyncedAt;
  return placeData;
}

function stringValue(value: unknown): string {
  return typeof value === "string" ? value : "";
}

function numberValue(value: unknown): number {
  const next = Number(value ?? 0);
  return Number.isFinite(next) ? next : 0;
}
