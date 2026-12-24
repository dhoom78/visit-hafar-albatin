// Backend configuration: secrets, category rules, and import queries.
import {defineSecret} from "firebase-functions/params";

export const googlePlacesApiKey = defineSecret("GOOGLE_PLACES_API_KEY");

export const CITY_NAME = "Hafr Al Batin";
export const COUNTRY_NAME = "Saudi Arabia";

export const HAFAR_AL_BATIN_LOCATION_RESTRICTION = {
  rectangle: {
    low: {
      latitude: 28.30,
      longitude: 45.82,
    },
    high: {
      latitude: 28.55,
      longitude: 46.12,
    },
  },
} as const;

export const CATEGORY_RULES = {
  restaurant: {
    allowedTypes: [
      "restaurant",
      "meal_takeaway",
      "fast_food_restaurant",
      "middle_eastern_restaurant",
      "indian_restaurant",
      "turkish_restaurant",
      "pizza_restaurant",
      "hamburger_restaurant",
      "seafood_restaurant",
      "barbecue_restaurant",
      "breakfast_restaurant",
    ],
    blockedTypes: [
      "cafe",
      "coffee_shop",
      "bakery",
      "dessert_shop",
      "ice_cream_shop",
      "hotel",
      "lodging",
      "tourist_attraction",
      "park",
      "shopping_mall",
    ],
  },

  cafe: {
    allowedTypes: [
      "cafe",
      "coffee_shop",
      "espresso_bar",
      "tea_house",
    ],
    blockedTypes: [
      "restaurant",
      "meal_takeaway",
      "fast_food_restaurant",
      "bakery",
      "dessert_shop",
      "ice_cream_shop",
      "hotel",
      "lodging",
      "shopping_mall",
    ],
  },

  entertainment: {
    allowedTypes: [
      "amusement_center",
      "amusement_park",
      "park",
      "movie_theater",
      "bowling_alley",
      "video_arcade",
      "playground",
      "tourist_attraction",
    ],
    blockedTypes: [
      "restaurant",
      "cafe",
      "coffee_shop",
      "bakery",
      "hotel",
      "lodging",
      "shopping_mall",
    ],
  },

  heritage: {
    allowedTypes: [
      "museum",
      "historical_landmark",
      "cultural_landmark",
      "tourist_attraction",
    ],
    blockedTypes: [
      "restaurant",
      "cafe",
      "coffee_shop",
      "bakery",
      "hotel",
      "lodging",
      "park",
      "shopping_mall",
      "amusement_center",
      "amusement_park",
    ],
  },

  hotels: {
    allowedTypes: [
      "hotel",
      "lodging",
      "motel",
      "resort_hotel",
      "serviced_apartment",
      "apartment_hotel",
    ],
    blockedTypes: [
      "restaurant",
      "cafe",
      "coffee_shop",
      "bakery",
      "chalet",
      "farmstay",
      "campground",
      "park",
      "tourist_attraction",
    ],
  },
} as const;

export type ImportCategory = keyof typeof CATEGORY_RULES;

export const DEFAULT_IMPORT_QUERIES = {
  restaurant:
    "restaurants in Hafr Al Batin, Saudi Arabia -cafe -coffee -bakery -dessert -hotel -entertainment -heritage",
  cafe:
    "cafes coffee shops in Hafr Al Batin, Saudi Arabia -restaurant -food -hotel -entertainment -heritage",
  entertainment:
    "entertainment places in Hafr Al Batin, Saudi Arabia -restaurant -cafe -coffee -hotel -heritage",
  heritage:
    "historical heritage places in Hafr Al Batin, Saudi Arabia -restaurant -cafe -coffee -hotel -entertainment",
  hotels:
    "hotels serviced apartments in Hafr Al Batin, Saudi Arabia -restaurant -cafe -coffee -chalet -entertainment -heritage",
} as const;

export const EXTENDED_IMPORT_QUERIES = {
  restaurant: [
    "restaurants in Hafr Al Batin Saudi Arabia -cafe -coffee -bakery -dessert",
    "مطاعم حفر الباطن",
    "family restaurants in Hafr Al Batin -cafe -coffee",
    "مطاعم عوائل حفر الباطن",
    "fast food restaurants in Hafr Al Batin",
    "مطاعم وجبات سريعة حفر الباطن",
    "Saudi restaurants in Hafr Al Batin",
    "مطاعم سعودية حفر الباطن",
    "Arabic restaurants in Hafr Al Batin",
    "مطاعم عربية حفر الباطن",
    "broasted restaurants in Hafr Al Batin",
    "مطاعم بروست حفر الباطن",
    "shawarma restaurants in Hafr Al Batin",
    "مطاعم شاورما حفر الباطن",
    "kabsa restaurants in Hafr Al Batin",
    "مطاعم كبسة حفر الباطن",
    "mandi restaurants in Hafr Al Batin",
    "مطاعم مندي حفر الباطن",
    "burger restaurants in Hafr Al Batin",
    "مطاعم برجر حفر الباطن",
    "pizza restaurants in Hafr Al Batin",
    "مطاعم بيتزا حفر الباطن",
    "Indian restaurants in Hafr Al Batin",
    "مطاعم هندية حفر الباطن",
    "Turkish restaurants in Hafr Al Batin",
    "مطاعم تركية حفر الباطن",
    "Yemeni restaurants in Hafr Al Batin",
    "مطاعم يمنية حفر الباطن",
    "Lebanese restaurants in Hafr Al Batin",
    "مطاعم لبنانية حفر الباطن",
    "grill restaurants in Hafr Al Batin",
    "مطاعم مشويات حفر الباطن",
    "seafood restaurants in Hafr Al Batin",
    "مطاعم اسماك حفر الباطن",
    "breakfast restaurants in Hafr Al Batin",
    "مطاعم فطور حفر الباطن",
  ],

  cafe: [
    "cafes in Hafr Al Batin Saudi Arabia -restaurant -food -hotel -entertainment -heritage",
    "coffee shops in Hafr Al Batin Saudi Arabia -restaurant -hotel",
    "كوفي حفر الباطن",
    "مقاهي حفر الباطن",
    "كافيهات حفر الباطن",
    "specialty coffee in Hafr Al Batin",
    "كوفي شوب حفر الباطن",
    "قهوة مختصة حفر الباطن",
    "tea house in Hafr Al Batin",
    "شاي حفر الباطن",
    "family cafe in Hafr Al Batin",
    "كوفي عوائل حفر الباطن",
    "espresso bar in Hafr Al Batin",
    "بوتيك كوفي حفر الباطن",
  ],

  entertainment: [
    "entertainment places in Hafr Al Batin -restaurant -cafe -hotel -heritage",
    "اماكن ترفيه حفر الباطن",
    "parks in Hafr Al Batin -restaurant -cafe",
    "حدائق حفر الباطن",
    "playgrounds in Hafr Al Batin",
    "العاب اطفال حفر الباطن",
    "kids play area in Hafr Al Batin",
    "ملاهي حفر الباطن",
    "amusement center in Hafr Al Batin",
    "cinema in Hafr Al Batin",
    "سينما حفر الباطن",
    "bowling in Hafr Al Batin",
    "بولينج حفر الباطن",
    "gaming center in Hafr Al Batin",
    "صالات العاب حفر الباطن",
  ],

  heritage: [
    "heritage places in Hafr Al Batin -restaurant -cafe -hotel -entertainment",
    "اماكن تراثية حفر الباطن",
    "historical places in Hafr Al Batin",
    "اماكن تاريخية حفر الباطن",
    "historical landmarks in Hafr Al Batin",
    "معالم تاريخية حفر الباطن",
    "museums in Hafr Al Batin",
    "متاحف حفر الباطن",
    "old market in Hafr Al Batin",
    "السوق القديم حفر الباطن",
  ],

  hotels: [
    "hotels in Hafr Al Batin Saudi Arabia -restaurant -cafe -coffee -chalet -entertainment -heritage",
    "فنادق حفر الباطن",
    "luxury hotels in Hafr Al Batin",
    "فنادق فاخرة حفر الباطن",
    "budget hotels in Hafr Al Batin",
    "فنادق اقتصادية حفر الباطن",
    "serviced apartments in Hafr Al Batin",
    "شقق فندقية حفر الباطن",
    "hotel apartments in Hafr Al Batin",
    "شقق مفروشة فندقية حفر الباطن",
    "resort hotels in Hafr Al Batin",
    "منتجعات فندقية حفر الباطن",
    "motel in Hafr Al Batin",
    "موتيل حفر الباطن",
    "lodging in Hafr Al Batin",
    "إقامة فندقية حفر الباطن",
  ],
} as const;
