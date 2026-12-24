# Visit Hafar Al-Batin · دليل حفر الباطن

**Available for download on Android and iPhone** · Arabic & English

دليل حفر الباطن تطبيق متاح للتحميل على أندرويد وآيفون. اكتشف مطاعم المدينة ومقاهيها ومعالمها، واحفظ أماكنك المفضلة مع ملاحظاتك، وافتح وجهتك مباشرة في خرائط Google.

## Explore the city

Visit Hafar Al-Batin helps residents and visitors decide where to go in Hafar Al-Batin, Saudi Arabia. Find a café, save it with a note about why you want to visit, then open directions in Google Maps when you're ready to go.

| Feature | In the mobile app |
| --- | --- |
| Explore | Browse restaurants, cafés, hotels, heritage sites and entertainment venues. |
| Search | Look up a place by name and return to recent searches. |
| Favorites | Save places to your account and add a personal note to each one. |
| Preferences | Switch between Arabic and English with right-to-left and left-to-right layouts, or turn on dark mode. |

## Behind the app

The **Flutter** app runs on Android and iOS. Editors use a **React and TypeScript** dashboard to review Google Places results, correct details and publish listings. **Firebase** handles authentication, data storage and scheduled updates.

```mermaid
flowchart LR
    P[Google Places] --> F[Cloud Functions]
    D[React dashboard] -->|Preview and approve| F
    F -->|Sync listings| S[(Cloud Firestore)]
    D -->|Edit details| S
    S -->|Places and categories| A[Flutter guide]
    A -->|Personal favorites| S
```

- **Editorial control** — The [import mapper](functions/src/importer/placeMapper.ts) preserves manually edited fields during synchronization. The [scheduled job](functions/src/sync/scheduled.ts) runs on Sundays at 03:00 Riyadh time.
- **Favorites** — The [place model](lib/models/place.dart) recognizes both Firestore document IDs and Google place IDs so an imported listing can still match an earlier favorite.
- **Access control** — [Firestore rules](firestore.rules) allow public reads of the catalog, restrict edits to active admins and keep favorite collections private to their owners.

## Source code

[Flutter app](lib/) · [Admin dashboard](admin/) · [Cloud Functions](functions/) · [Tests](test/)

For contributors, the [development guide](docs/development.md) covers local configuration, builds and tests.
