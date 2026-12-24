// Backend scheduled job: automatic place synchronization.
import {logger} from "firebase-functions";
import {onSchedule} from "firebase-functions/v2/scheduler";

import {EXTENDED_IMPORT_QUERIES, googlePlacesApiKey} from "../shared/config";
import {importPlacesForCategory} from "../importer/importService";
import {placeCategories} from "../shared/types";

export const scheduledSyncPlaces = onSchedule(
  {
    schedule: "0 3 * * 0",
    timeZone: "Asia/Riyadh",
    secrets: [googlePlacesApiKey],
    timeoutSeconds: 540,
    memory: "512MiB",
  },
  async () => {
    const apiKey = googlePlacesApiKey.value();
    for (const category of placeCategories) {
      const result = await importPlacesForCategory({
        apiKey,
        category,
        textQueries: EXTENDED_IMPORT_QUERIES[category],
        triggeredBy: "scheduled",
      });
      logger.info("Scheduled place sync completed", result);
    }
  },
);
