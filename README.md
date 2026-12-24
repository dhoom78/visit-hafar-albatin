# Visit Hafar Al-Batin · دليل حفر الباطن

**Android & iOS** · **Arabic & English** · **Flutter, Firebase, React and TypeScript**

Visit Hafar Al-Batin helps residents and visitors find places in Hafar Al-Batin, Saudi Arabia. They can compare ratings and review counts, save a shortlist, and open a destination in Google Maps.

دليل حفر الباطن يجمع المطاعم والمقاهي والفنادق وأماكن الترفيه والمعالم التراثية في تطبيق واحد. تقدر تتصفح الأماكن بدون حساب، وتقارن التقييمات، وتفتح الوجهة في خرائط Google. وإذا سجّلت دخولك، تقدر تحفظ أماكنك المفضلة وتضيف ملاحظة لكل مكان.

## A tour of the app

| Welcome | Explore | Compare places |
| :---: | :---: | :---: |
| <img src="docs/screenshots/welcome.jpg" width="245" alt="City introduction and Start Exploring button"> | <img src="docs/screenshots/explore.jpg" width="245" alt="Five categories with place counts"> | <img src="docs/screenshots/restaurants.jpg" width="245" alt="Restaurant ratings, addresses and Google Maps buttons"> |

The Explore screen shows **1,220 listings across five categories** in this snapshot. A visitor looking for dinner can browse 515 restaurants, switch between recommendations, highest ratings and most reviews, then open a route from the restaurant card.

| Search | Favorites | Account & preferences |
| :---: | :---: | :---: |
| <img src="docs/screenshots/search.jpg" width="245" alt="Search field, category shortcuts and recent searches"> | <img src="docs/screenshots/favorites.jpg" width="245" alt="Sign-in prompt for personal favorites"> | <img src="docs/screenshots/settings.jpg" width="245" alt="Account options, dark mode and language selection"> |

Search offers category shortcuts and recent queries. Signed-in users can save a place with a note to remember why they chose it. The interface supports light and dark themes and switches reading direction between Arabic and English.

## How the guide stays up to date

Editors use a [React dashboard](admin/src/) to preview Google Places results, review details and publish selected listings. A [scheduled function](functions/src/sync/scheduled.ts) refreshes the catalog weekly. The [import mapper](functions/src/importer/placeMapper.ts) preserves manual edits so an update can refresh ratings without overwriting an editor’s correction to an Arabic name.

| Component | Responsibility |
| --- | --- |
| [Flutter mobile app](lib/) | Displays the bilingual catalog, handles search and opens Google Maps. |
| [Firebase Authentication and Firestore](firestore.rules) | Allow public browsing, restrict catalog edits to active admins and keep favorites private to each account. |
| [TypeScript Cloud Functions](functions/src/) | Import listings, serve place photos and synchronize data from Google Places. |
| [Flutter tests](test/) | Check localization fallbacks, favorite identifiers, map links and the missing-configuration screen. |
