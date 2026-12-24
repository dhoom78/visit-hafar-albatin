// Backend service: Google Places Text Search requests.
import {HttpsError} from "firebase-functions/v2/https";

import {
  GoogleTextSearchPlace,
  GoogleTextSearchResponse,
} from "../shared/types";

const TEXT_SEARCH_URL = "https://places.googleapis.com/v1/places:searchText";
const PAGE_SIZE = 20;
const DEFAULT_MAX_PAGES = 10;

const FIELD_MASK = [
  "nextPageToken",
  "places.id",
  "places.displayName",
  "places.formattedAddress",
  "places.location",
  "places.rating",
  "places.userRatingCount",
  "places.types",
  "places.websiteUri",
  "places.internationalPhoneNumber",
  "places.photos",
].join(",");

type SearchPlacesByTextOptions = {
  includedType?: string;
  strictTypeFiltering?: boolean;
  locationRestriction?: Record<string, unknown>;
  maxPages?: number;
};

export async function searchPlacesByText(
  apiKey: string,
  textQuery: string,
  options: SearchPlacesByTextOptions = {},
): Promise<GoogleTextSearchPlace[]> {
  const places: GoogleTextSearchPlace[] = [];
  let pageToken: string | undefined;
  let pageCount = 0;
  const maxPages = options.maxPages ?? DEFAULT_MAX_PAGES;

  do {
    const response = await fetch(TEXT_SEARCH_URL, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-Goog-Api-Key": apiKey,
        "X-Goog-FieldMask": FIELD_MASK,
      },
      body: JSON.stringify({
        textQuery,
        regionCode: "SA",
        languageCode: "en",
        pageSize: PAGE_SIZE,
        pageToken,
        includedType: options.includedType,
        strictTypeFiltering: options.strictTypeFiltering,
        locationRestriction: options.locationRestriction,
      }),
    });

    if (!response.ok) {
      const body = await response.text();
      throw new HttpsError(
        "internal",
        `Google Places Text Search failed with ${response.status}: ${body}`,
      );
    }

    const data = (await response.json()) as GoogleTextSearchResponse;
    places.push(...(data.places ?? []));
    pageToken = data.nextPageToken;
    pageCount += 1;
  } while (pageToken && pageCount < maxPages);

  return places;
}
