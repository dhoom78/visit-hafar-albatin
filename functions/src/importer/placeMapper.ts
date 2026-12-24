// Backend service: Google Places to Firestore place mapping.
import {FieldValue} from "firebase-admin/firestore";

import {CITY_NAME} from "../shared/config";
import {
  GoogleTextSearchPlace,
  PlaceCategory,
  PlaceDocument,
} from "../shared/types";

const PHOTO_PROXY_URL =
  `https://me-central1-${process.env.GCLOUD_PROJECT}.cloudfunctions.net/placePhoto`;

export const protectedManualFields = [
  "name",
  "nameAr",
  "category",
  "city",
  "address",
  "phone",
  "website",
  "photoUrl",
  "isFeatured",
  "isVerified",
] as const;

export function googleMapsUrlForPlace(
  googlePlaceId: string,
  lat: number,
  lng: number,
): string {
  const query = `${lat},${lng}`;
  return `https://www.google.com/maps/search/?api=1&query=${query}&query_place_id=${googlePlaceId}`;
}

export function mapGooglePlaceToFirestore(
  place: GoogleTextSearchPlace,
  category: PlaceCategory,
): Omit<PlaceDocument, "createdAt"> | null {
  const googlePlaceId = place.id;
  const lat = place.location?.latitude;
  const lng = place.location?.longitude;

  if (!googlePlaceId || typeof lat !== "number" || typeof lng !== "number") {
    return null;
  }

  const displayName = place.displayName?.text?.trim() || "Unnamed place";
  const photoName = place.photos?.find((photo) => photo.name)?.name;

  return {
    name: displayName,
    nameAr: displayName,
    category,
    city: CITY_NAME,
    address: place.formattedAddress ?? "",
    lat,
    lng,
    googlePlaceId,
    googleMapsUrl: googleMapsUrlForPlace(googlePlaceId, lat, lng),
    rating: place.rating ?? 0,
    userRatingsTotal: place.userRatingCount ?? 0,
    phone: place.internationalPhoneNumber ?? "",
    website: place.websiteUri ?? "",
    photoUrl: photoName
      ? `${PHOTO_PROXY_URL}?name=${encodeURIComponent(photoName)}`
      : "",
    types: place.types ?? [],
    source: "google_places",
    isActive: true,
    isFeatured: false,
    isVerified: false,
    manualEdited: false,
    lastSyncedAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  };
}

export function protectManualEdits(
  nextData: Record<string, unknown>,
  existingData: FirebaseFirestore.DocumentData,
): Record<string, unknown> {
  if (existingData.manualEdited !== true) {
    return nextData;
  }

  const protectedData = {...nextData};
  for (const field of protectedManualFields) {
    if (existingData[field] !== undefined) {
      protectedData[field] = existingData[field];
    }
  }

  protectedData.manualEdited = true;
  return protectedData;
}
