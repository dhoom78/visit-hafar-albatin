// Backend entry point: Firebase initialization and function exports.
import {initializeApp} from "firebase-admin/app";
import {setGlobalOptions} from "firebase-functions/v2";

initializeApp();

setGlobalOptions({
  region: "me-central1",
  maxInstances: 10,
});

export {
  importPlacesByCategory,
  previewGooglePlacesByCategory,
  saveReviewedGooglePlaces,
  syncAllPlaces,
} from "./importer/callable";
export {placePhoto} from "./importer/photoProxy";
export {scheduledSyncPlaces} from "./sync/scheduled";
