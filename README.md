# Visit Hafar Al-Batin · دليل حفر الباطن

A bilingual city guide for Hafar Al-Batin, Saudi Arabia. Visitors can search for a place in Arabic or English, save it with a personal note, and open directions in Google Maps. A separate dashboard lets editors review listings before adding them to the guide.

**Flutter · Dart · React · TypeScript · Firebase · Google Places**

## How a listing reaches the app

```mermaid
flowchart LR
    P[Google Places] --> F[Cloud Functions]
    D[React dashboard] -->|Preview and approve| F
    F -->|Sync listings| S[(Cloud Firestore)]
    D -->|Edit details| S
    S -->|Places and categories| A[Flutter guide]
    A -->|Personal favorites| S
```

- **Discovery** — Browse restaurants, cafés, hotels, heritage sites and entertainment venues. Switching languages also changes the reading direction.
- **Editorial control** — The [import mapper](functions/src/importer/placeMapper.ts) preserves manually edited fields during synchronization. The [scheduled job](functions/src/sync/scheduled.ts) runs on Sundays at 03:00 Riyadh time.
- **Favorites** — The [place model](lib/models/place.dart) recognizes both Firestore document IDs and Google place IDs so an imported listing can still match an earlier favorite.
- **Access control** — [Firestore rules](firestore.rules) allow public reads of the catalog, restrict edits to active admins and keep favorite collections private to their owners.

## Run the guide

Use Flutter 3.41.6 with a Firebase project of your own. Enable Firestore and Email/Password authentication, then register a web app.

```sh
git clone https://github.com/dhoom78/visit-hafar-albatin.git
cd visit-hafar-albatin
flutter pub get
cp firebase.web.example.json firebase.web.json
```

Fill in `firebase.web.json` with the web app configuration and run

```sh
flutter run -d chrome --dart-define-from-file=firebase.web.json
```

For Android, add `android/app/google-services.json`. For iOS, add `ios/Runner/GoogleService-Info.plist` and select your signing team in Xcode. Register the matching application IDs in Firebase.

## Manage content

1. Apply the included Firestore rules and indexes to your project with the Firebase CLI. Create a user in Authentication and add an `admins/{uid}` document with `role: "admin"` and `isActive: true`.
2. Run `cd admin && npm ci && cp .env.example .env`. Fill in the Firebase web settings, then run `npm run dev`. Configure Firebase Storage and its access rules if using image uploads.
3. To enable imports, install dependencies with `npm ci` in [functions](functions/). Set `GOOGLE_PLACES_API_KEY` using Firebase Secret Manager and deploy the functions to your project. The dashboard uses `me-central1` by default. Review API quotas and billing before enabling scheduled imports.

A new project starts with an empty catalog. Add a place in the dashboard or preview a Google Places search and save the selected results. Keep private credentials out of client configuration.

## Verify changes

```sh
flutter analyze
flutter test
(cd admin && npm ci && npm run lint && npm run build)
(cd functions && npm ci && npm run lint && npm run build)
```
