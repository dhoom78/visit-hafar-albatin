// Flutter data layer: Firestore places and categories.
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';
import '../models/place.dart';

class PlacesRepository {
  PlacesRepository(FirebaseFirestore firestore)
    : _categoriesStream = firestore.collection('categories').snapshots().map((
        snapshot,
      ) {
        final categories = snapshot.docs
            .map((doc) => Category.fromMap(doc.id, doc.data()))
            .where((category) => category.isPublished)
            .toList();
        return _mergeWithDefaultCategories(categories)
          ..sort(_compareCategories);
      }).asBroadcastStream(),
      _placesStream = firestore.collection('places').snapshots().map((
        snapshot,
      ) {
        final places =
            snapshot.docs
                .map((doc) => Place.fromMap(doc.id, doc.data()))
                .where((place) => place.isPublished)
                .toList()
              ..sort(_comparePlaces);
        return places;
      }).asBroadcastStream();

  final Stream<List<Category>> _categoriesStream;
  final Stream<List<Place>> _placesStream;

  Stream<List<Category>> watchCategories() => _categoriesStream;

  Stream<List<Place>> watchPlaces() => _placesStream;
}

List<Category> _mergeWithDefaultCategories(List<Category> firestoreCategories) {
  if (firestoreCategories.isEmpty) return List<Category>.of(_defaultCategories);

  final categoriesById = {
    for (final category in _defaultCategories) category.id: category,
    for (final category in firestoreCategories) category.id: category,
  };

  return categoriesById.values.toList();
}

int _compareCategories(Category a, Category b) {
  final orderComparison = a.sortOrder.compareTo(b.sortOrder);
  if (orderComparison != 0) return orderComparison;
  return a.id.compareTo(b.id);
}

int _comparePlaces(Place a, Place b) {
  final categoryComparison = _categoryOrder(
    a.categoryId,
  ).compareTo(_categoryOrder(b.categoryId));
  if (categoryComparison != 0) return categoryComparison;

  if (a.isFeatured != b.isFeatured) return a.isFeatured ? -1 : 1;

  final sortComparison = a.sortOrder.compareTo(b.sortOrder);
  if (sortComparison != 0) return sortComparison;

  final ratingComparison = (b.rating ?? 0).compareTo(a.rating ?? 0);
  if (ratingComparison != 0) return ratingComparison;

  final reviewsComparison = (b.userRatingsTotal ?? 0).compareTo(
    a.userRatingsTotal ?? 0,
  );
  if (reviewsComparison != 0) return reviewsComparison;

  return a.nameAr.compareTo(b.nameAr);
}

int _categoryOrder(String categoryId) {
  switch (categoryId) {
    case 'restaurant':
      return 10;
    case 'cafe':
      return 20;
    case 'entertainment':
      return 30;
    case 'heritage':
      return 40;
    case 'hotels':
      return 50;
    default:
      return 999;
  }
}

const List<Category> _defaultCategories = [
  Category(
    id: 'restaurant',
    nameAr: 'مطاعم',
    nameEn: 'Restaurants',
    descriptionAr: 'مطاعم ووجهات طعام في حفر الباطن',
    descriptionEn: 'Restaurants and dining spots in Hafr Al Batin',
    iconKey: 'restaurant',
    sortOrder: 10,
    isPublished: true,
    primaryColorHex: '#264653',
    secondaryColorHex: '#2A9D8F',
  ),
  Category(
    id: 'cafe',
    nameAr: 'كافيهات',
    nameEn: 'Cafee',
    descriptionAr: 'كافيهات ومقاهي محلية',
    descriptionEn: 'Local cafee and coffee spots',
    iconKey: 'cafe',
    sortOrder: 20,
    isPublished: true,
    primaryColorHex: '#7F5539',
    secondaryColorHex: '#B08968',
  ),
  Category(
    id: 'entertainment',
    nameAr: 'ترفيه',
    nameEn: 'Entertainment',
    descriptionAr: 'أماكن وأنشطة ترفيهية',
    descriptionEn: 'Entertainment places and activities',
    iconKey: 'entertainment',
    sortOrder: 30,
    isPublished: true,
    primaryColorHex: '#355070',
    secondaryColorHex: '#B56576',
  ),
  Category(
    id: 'heritage',
    nameAr: 'تراث',
    nameEn: 'Heritage',
    descriptionAr: 'وجهات تراثية وثقافية',
    descriptionEn: 'Heritage and cultural destinations',
    iconKey: 'heritage',
    sortOrder: 40,
    isPublished: true,
    primaryColorHex: '#3A5A40',
    secondaryColorHex: '#588157',
  ),
  Category(
    id: 'hotels',
    nameAr: 'فنادق',
    nameEn: 'Hotels',
    descriptionAr: 'فنادق وخيارات إقامة في حفر الباطن',
    descriptionEn: 'Hotels and stays in Hafr Al Batin',
    iconKey: 'hotels',
    sortOrder: 50,
    isPublished: true,
    primaryColorHex: '#1D3557',
    secondaryColorHex: '#457B9D',
  ),
];
