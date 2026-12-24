// Flutter data layer: user favorites stored under users/{uid}/favorites.
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/favorite_item.dart';
import '../models/place.dart';

class FavoritesRepository {
  FavoritesRepository(this._firestore);

  final FirebaseFirestore _firestore;
  final Map<String, Stream<List<String>>> _favoriteIdsStreams =
      <String, Stream<List<String>>>{};
  final Map<String, Stream<List<FavoriteItem>>> _favoritesStreams =
      <String, Stream<List<FavoriteItem>>>{};

  CollectionReference<Map<String, dynamic>> _favoritesCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('favorites');
  }

  Stream<List<String>> watchFavoriteIds(String uid) {
    return _favoriteIdsStreams.putIfAbsent(
      uid,
      () => _favoritesCollection(uid)
          .snapshots()
          .map(
            (snapshot) =>
                _sortFavoriteDocs(snapshot.docs).map((doc) => doc.id).toList(),
          )
          .asBroadcastStream(),
    );
  }

  Stream<List<FavoriteItem>> watchFavorites(String uid) {
    return _favoritesStreams.putIfAbsent(
      uid,
      () => _favoritesCollection(uid)
          .snapshots()
          .map(
            (snapshot) => _sortFavoriteDocs(
              snapshot.docs,
            ).map((doc) => FavoriteItem.fromMap(doc.data(), doc.id)).toList(),
          )
          .asBroadcastStream(),
    );
  }

  Future<void> toggleFavorite({
    required String uid,
    required Place place,
    required bool isFavorite,
    String reason = '',
    Iterable<String> additionalDocumentIds = const <String>[],
  }) async {
    final collection = _favoritesCollection(uid);
    final documentIds = _favoriteDocumentIdsForPlace(
      place,
      additionalDocumentIds: additionalDocumentIds,
    );

    if (isFavorite) {
      final batch = _firestore.batch();
      for (final documentId in documentIds) {
        batch.delete(collection.doc(documentId));
      }
      await batch.commit();
      return;
    }

    final favoriteId = place.favoriteKey;
    final batch = _firestore.batch();

    for (final documentId in documentIds) {
      if (documentId == favoriteId) continue;
      batch.delete(collection.doc(documentId));
    }

    batch.set(collection.doc(favoriteId), {
      'placeId': favoriteId,
      'placeDocId': place.id,
      'categoryId': place.categoryId,
      'googlePlaceId': place.googlePlaceId,
      'nameAr': place.nameAr,
      'nameEn': place.nameEn,
      'summaryAr': place.summaryAr,
      'summaryEn': place.summaryEn,
      'tagAr': place.tagAr,
      'tagEn': place.tagEn,
      'ageLabelAr': place.ageLabelAr,
      'ageLabelEn': place.ageLabelEn,
      'imageUrl': place.imageUrl,
      'mapsUrl': place.mapsUrl,
      'latitude': place.latitude,
      'longitude': place.longitude,
      'rating': place.rating,
      'userRatingsTotal': place.userRatingsTotal,
      'phone': place.phone,
      'website': place.website,
      'isFeatured': place.isFeatured,
      'isVerified': place.isVerified,
      'reason': reason.trim(),
      'savedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> updateFavoriteReason({
    required String uid,
    required String favoriteId,
    required String reason,
  }) {
    return _favoritesCollection(uid).doc(favoriteId).set({
      'reason': reason.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  List<String> _favoriteDocumentIdsForPlace(
    Place place, {
    Iterable<String> additionalDocumentIds = const <String>[],
  }) {
    final documentIds = <String>{};

    void addDocumentId(String? value) {
      final trimmedValue = value?.trim() ?? '';
      if (trimmedValue.isEmpty) return;
      documentIds.add(trimmedValue);
    }

    addDocumentId(place.id);
    addDocumentId(place.favoriteKey);
    addDocumentId(place.googlePlaceId);

    for (final documentId in additionalDocumentIds) {
      addDocumentId(documentId);
    }

    return documentIds.toList(growable: false);
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _sortFavoriteDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final sortedDocs = List<QueryDocumentSnapshot<Map<String, dynamic>>>.of(
      docs,
    );
    sortedDocs.sort((first, second) {
      final firstSavedAt = (first.data()['savedAt'] as Timestamp?)?.toDate();
      final secondSavedAt = (second.data()['savedAt'] as Timestamp?)?.toDate();
      if (firstSavedAt == null && secondSavedAt == null) return 0;
      if (firstSavedAt == null) return 1;
      if (secondSavedAt == null) return -1;
      return secondSavedAt.compareTo(firstSavedAt);
    });
    return sortedDocs;
  }
}
