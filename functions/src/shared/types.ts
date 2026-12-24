// Backend shared types: Cloud Functions data contracts.
import {Timestamp} from "firebase-admin/firestore";

export const placeCategories = [
  "restaurant",
  "cafe",
  "entertainment",
  "heritage",
  "hotels",
] as const;

export type PlaceCategory = (typeof placeCategories)[number];

export type PlaceSource = "google_places" | "manual";

export type PlaceDocument = {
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
  lastSyncedAt: FirebaseFirestore.FieldValue | Timestamp | null;
  createdAt: FirebaseFirestore.FieldValue | Timestamp;
  updatedAt: FirebaseFirestore.FieldValue | Timestamp;
};

export type ImportPlacesInput = {
  category: PlaceCategory;
  textQuery: string;
};

export type GooglePlaceCandidate = Omit<
  PlaceDocument,
  "createdAt" | "updatedAt" | "lastSyncedAt"
> & {
  lastSyncedAt: null;
  exists: boolean;
};

export type ImportResult = {
  category: PlaceCategory;
  textQuery: string;
  queryCount?: number;
  fetchedCount: number;
  createdCount: number;
  updatedCount: number;
  disabledCount: number;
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

export type GoogleTextSearchPlace = {
  id?: string;
  displayName?: {
    text?: string;
    languageCode?: string;
  };
  formattedAddress?: string;
  location?: {
    latitude?: number;
    longitude?: number;
  };
  rating?: number;
  userRatingCount?: number;
  types?: string[];
  websiteUri?: string;
  internationalPhoneNumber?: string;
  photos?: Array<{
    name?: string;
  }>;
};

export type GoogleTextSearchResponse = {
  places?: GoogleTextSearchPlace[];
  nextPageToken?: string;
};
