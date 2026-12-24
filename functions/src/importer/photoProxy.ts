// Backend function: Google Places photo proxy without exposing API keys.
import {onRequest} from "firebase-functions/v2/https";

import {googlePlacesApiKey} from "../shared/config";

export const placePhoto = onRequest(
  {secrets: [googlePlacesApiKey], invoker: "public"},
  async (request, response) => {
    const photoName = String(request.query.name ?? "").trim();

    if (!photoName || !photoName.startsWith("places/")) {
      response.status(400).send("Missing photo name.");
      return;
    }

    const url = new URL(`https://places.googleapis.com/v1/${photoName}/media`);
    url.searchParams.set("maxWidthPx", "640");
    url.searchParams.set("maxHeightPx", "480");
    url.searchParams.set("key", googlePlacesApiKey.value());

    const photoResponse = await fetch(url);
    if (!photoResponse.ok) {
      response.status(photoResponse.status).send("Unable to load photo.");
      return;
    }

    const arrayBuffer = await photoResponse.arrayBuffer();
    const contentType =
      photoResponse.headers.get("content-type") ?? "image/jpeg";

    response.set("Content-Type", contentType);
    response.set("Cache-Control", "public, max-age=86400");
    response.set("Access-Control-Allow-Origin", "*");
    response.send(Buffer.from(arrayBuffer));
  },
);
