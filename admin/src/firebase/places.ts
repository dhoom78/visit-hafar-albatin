// Admin dashboard data layer: place CRUD and import function calls.
import {
  addDoc,
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  orderBy,
  query,
  serverTimestamp,
  updateDoc,
  writeBatch,
  DocumentData,
} from "@firebase/firestore";
import {httpsCallable} from "@firebase/functions";

import {firestore, functions} from "./config";
import {
  GooglePlaceCandidate,
  GooglePlacePreviewResult,
  Place,
  PlaceCategory,
  PlaceFormValues,
  ReviewedGooglePlacesSaveResult,
  placeCategories,
} from "../types/place";

const placesCollection = collection(firestore, "places");

export class DuplicatePlaceError extends Error {
  constructor(readonly existingPlace: Place) {
    super(`Place already exists: ${existingPlace.nameAr || existingPlace.name}`);
    this.name = "DuplicatePlaceError";
  }
}

export async function getAllPlaces(): Promise<Place[]> {
  const snapshot = await getDocs(query(placesCollection, orderBy("updatedAt", "desc")));
  return sortPlaces(snapshot.docs.map((placeDoc) => mapPlace(placeDoc.id, placeDoc.data())));
}

export async function getPlaceById(id: string): Promise<Place | null> {
  const snapshot = await getDoc(doc(firestore, "places", id));
  if (!snapshot.exists()) return null;
  return mapPlace(snapshot.id, snapshot.data());
}

export async function createPlace(data: PlaceFormValues): Promise<string> {
  const duplicate = await findDuplicatePlace(data);
  if (duplicate) {
    throw new DuplicatePlaceError(duplicate);
  }

  const snapshot = await addDoc(placesCollection, {
    ...data,
    source: "manual",
    manualEdited: true,
    lastSyncedAt: null,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  });

  return snapshot.id;
}

export async function updatePlace(id: string, data: Partial<PlaceFormValues>) {
  await updateDoc(doc(firestore, "places", id), {
    ...data,
    manualEdited: true,
    updatedAt: serverTimestamp(),
  });
}

export async function deletePlace(id: string) {
  await deleteDoc(doc(firestore, "places", id));
}

export async function updateManyPlaceCategories(
  ids: string[],
  category: PlaceCategory,
) {
  for (const chunk of chunkValues(ids)) {
    const batch = writeBatch(firestore);
    for (const id of chunk) {
      batch.update(doc(firestore, "places", id), {
        category,
        manualEdited: true,
        updatedAt: serverTimestamp(),
      });
    }
    await batch.commit();
  }
}

export async function deleteManyPlaces(ids: string[]) {
  for (const chunk of chunkValues(ids)) {
    const batch = writeBatch(firestore);
    for (const id of chunk) {
      batch.delete(doc(firestore, "places", id));
    }
    await batch.commit();
  }
}

export async function findDuplicatePlace(
  data: Pick<
    PlaceFormValues,
    "name" | "nameAr" | "category" | "address" | "googleMapsUrl" | "googlePlaceId" | "lat" | "lng"
  >,
  excludeId?: string,
): Promise<Place | null> {
  const places = await getAllPlaces();
  return findDuplicateInList(data, places, excludeId);
}

function findDuplicateInList(
  data: Pick<
    PlaceFormValues,
    "name" | "nameAr" | "category" | "address" | "googleMapsUrl" | "googlePlaceId" | "lat" | "lng"
  >,
  places: Place[],
  excludeId?: string,
): Place | null {
  return (
    places.find((place) => {
      if (excludeId && place.id === excludeId) return false;
      return placesMatch(data, place);
    }) ?? null
  );
}

export async function callPreviewGooglePlacesByCategory(
  category: PlaceCategory,
  textQuery: string,
): Promise<GooglePlacePreviewResult> {
  const callable = httpsCallable<
    {category: PlaceCategory; textQuery: string},
    GooglePlacePreviewResult
  >(functions, "previewGooglePlacesByCategory");
  const result = await callable({category, textQuery});
  return result.data;
}

export async function callSaveReviewedGooglePlaces(
  places: GooglePlaceCandidate[],
): Promise<ReviewedGooglePlacesSaveResult> {
  const callable = httpsCallable<
    {places: GooglePlaceCandidate[]},
    ReviewedGooglePlacesSaveResult
  >(functions, "saveReviewedGooglePlaces");
  const result = await callable({places});
  return result.data;
}

function mapPlace(id: string, data: DocumentData): Place {
  return {
    id,
    name: data.name ?? "",
    nameAr: data.nameAr ?? data.name ?? "",
    category: data.category ?? "restaurant",
    city: data.city ?? "Hafr Al Batin",
    address: data.address ?? "",
    lat: Number(data.lat ?? 0),
    lng: Number(data.lng ?? 0),
    googlePlaceId: data.googlePlaceId ?? "",
    googleMapsUrl: data.googleMapsUrl ?? "",
    rating: Number(data.rating ?? 0),
    userRatingsTotal: Number(data.userRatingsTotal ?? 0),
    phone: data.phone ?? "",
    website: data.website ?? "",
    photoUrl: data.photoUrl ?? "",
    types: Array.isArray(data.types) ? data.types : [],
    source: data.source ?? "manual",
    isActive: data.isActive !== false,
    isFeatured: data.isFeatured === true,
    isVerified: data.isVerified === true,
    manualEdited: data.manualEdited === true,
    lastSyncedAt: data.lastSyncedAt ?? null,
    createdAt: data.createdAt ?? null,
    updatedAt: data.updatedAt ?? null,
  };
}

function sortPlaces(places: Place[]): Place[] {
  return [...places].sort((first, second) => {
    const categoryCompare =
      placeCategories.indexOf(first.category) - placeCategories.indexOf(second.category);
    if (categoryCompare !== 0) return categoryCompare;

    const firstName = first.nameAr || first.name;
    const secondName = second.nameAr || second.name;
    return firstName.localeCompare(secondName, ["ar", "en"]);
  });
}

function placesMatch(
  first: Pick<
    PlaceFormValues,
    "name" | "nameAr" | "category" | "address" | "googleMapsUrl" | "googlePlaceId" | "lat" | "lng"
  >,
  second: Pick<
    Place,
    "name" | "nameAr" | "category" | "address" | "googleMapsUrl" | "googlePlaceId" | "lat" | "lng"
  >,
): boolean {
  if (first.googlePlaceId && second.googlePlaceId && first.googlePlaceId === second.googlePlaceId) {
    return true;
  }

  if (
    normalizeUrl(first.googleMapsUrl) &&
    normalizeUrl(first.googleMapsUrl) === normalizeUrl(second.googleMapsUrl)
  ) {
    return true;
  }

  const firstName = normalizeText(first.nameAr || first.name);
  const secondName = normalizeText(second.nameAr || second.name);
  const firstAddress = normalizeText(first.address);
  const secondAddress = normalizeText(second.address);

  if (
    first.category === second.category &&
    Boolean(firstName) &&
    firstName === secondName &&
    Boolean(firstAddress) &&
    firstAddress === secondAddress
  ) {
    return true;
  }

  return (
    first.category === second.category &&
    Boolean(firstName) &&
    firstName === secondName &&
    Boolean(first.lat) &&
    Boolean(first.lng) &&
    Math.abs(Number(first.lat) - Number(second.lat)) < 0.00015 &&
    Math.abs(Number(first.lng) - Number(second.lng)) < 0.00015
  );
}

function normalizeText(value: string): string {
  return value
    .toLowerCase()
    .replace(/[^\p{Letter}\p{Number}]+/gu, " ")
    .trim();
}

function normalizeUrl(value: string): string {
  return value.trim().split("?")[0].replace(/\/$/, "");
}

function chunkValues<T>(values: T[], size = 400): T[][] {
  const chunks: T[][] = [];
  for (let index = 0; index < values.length; index += size) {
    chunks.push(values.slice(index, index + size));
  }
  return chunks;
}
