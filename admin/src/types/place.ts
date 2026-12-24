// Admin dashboard types: place records and import data.
import {Timestamp} from "@firebase/firestore";

// أنواع بيانات الأماكن في لوحة التحكم.
//
// هذا الملف يحدد شكل البيانات المستخدمة في React وFirestore مثل:
// - Place.
// - PlaceFormValues.
// - GooglePlaceCandidate.
// - نتائج الاستيراد من Cloud Functions.
export const placeCategories = [
  "restaurant",
  "cafe",
  "entertainment",
  "heritage",
  "hotels",
] as const;

export type PlaceCategory = (typeof placeCategories)[number];

export type PlaceSource = "google_places" | "manual";

export type Place = {
  id: string;
  name: string;
  nameAr: string;
  category: PlaceCategory;
  city: "Hafr Al Batin";
  address: string;
  lat: number;
  lng: number;
  googlePlaceId: string;
  googleMapsUrl: string;
  rating: number;
  userRatingsTotal: number;
  phone: string;
  website: string;
  photoUrl: string;
  types: string[];
  source: PlaceSource;
  isActive: boolean;
  isFeatured: boolean;
  isVerified: boolean;
  manualEdited: boolean;
  lastSyncedAt: Timestamp | null;
  createdAt: Timestamp | null;
  updatedAt: Timestamp | null;
};

export type PlaceFormValues = Omit<
  Place,
  "id" | "createdAt" | "updatedAt" | "lastSyncedAt"
>;

export type GooglePlaceCandidate = Omit<
  Place,
  "id" | "createdAt" | "updatedAt" | "lastSyncedAt"
> & {
  lastSyncedAt: null;
  exists: boolean;
};

export type GooglePlacePreviewResult = {
  category: PlaceCategory;
  textQuery: string;
  queryCount: number;
  fetchedCount: number;
  existingCount: number;
  candidates: GooglePlaceCandidate[];
};

export type ReviewedGooglePlacesSaveResult = {
  createdCount: number;
  updatedCount: number;
  skippedExistingCount: number;
  savedIds: string[];
};

export const categoryLabels: Record<PlaceCategory, string> = {
  restaurant: "Restaurants",
  cafe: "Cafes",
  entertainment: "Entertainment Places",
  heritage: "Heritage Places",
  hotels: "Hotels",
};

export const categoryDescriptions: Record<PlaceCategory, string> = {
  restaurant: "Dining places and restaurants.",
  cafe: "Coffee shops and cafe places.",
  entertainment: "Activities, games, and family entertainment.",
  heritage: "Cultural, historical, and heritage destinations.",
  hotels: "Hotels and accommodation options.",
};
