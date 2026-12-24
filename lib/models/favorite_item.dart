// Flutter model: saved favorite place and user note.
import 'package:cloud_firestore/cloud_firestore.dart';

import 'place.dart';

class FavoriteItem {
  const FavoriteItem({
    required this.id,
    required this.placeId,
    required this.categoryId,
    required this.reason,
    this.nameAr,
    this.nameEn,
    this.summaryAr,
    this.summaryEn,
    this.tagAr,
    this.tagEn,
    this.ageLabelAr,
    this.ageLabelEn,
    this.imageUrl,
    this.mapsUrl,
    this.latitude,
    this.longitude,
    this.rating,
    this.userRatingsTotal,
    this.phone,
    this.website,
    this.placeDocId,
    this.googlePlaceId,
    this.isFeatured = false,
    this.isVerified = false,
    this.savedAt,
  });

  final String id;
  final String placeId;
  final String categoryId;
  final String reason;
  final String? nameAr;
  final String? nameEn;
  final String? summaryAr;
  final String? summaryEn;
  final String? tagAr;
  final String? tagEn;
  final String? ageLabelAr;
  final String? ageLabelEn;
  final String? imageUrl;
  final String? mapsUrl;
  final double? latitude;
  final double? longitude;
  final double? rating;
  final int? userRatingsTotal;
  final String? phone;
  final String? website;
  final String? placeDocId;
  final String? googlePlaceId;
  final bool isFeatured;
  final bool isVerified;
  final DateTime? savedAt;

  factory FavoriteItem.fromMap(Map<String, dynamic> data, String documentId) {
    return FavoriteItem(
      id: documentId,
      placeId: (data['placeId'] as String?) ?? documentId,
      categoryId: (data['categoryId'] as String?) ?? '',
      reason: (data['reason'] as String?)?.trim() ?? '',
      nameAr: _normalizedString(data['nameAr'] as String?),
      nameEn: _normalizedString(data['nameEn'] as String?),
      summaryAr: _normalizedString(data['summaryAr'] as String?),
      summaryEn: _normalizedString(data['summaryEn'] as String?),
      tagAr: _normalizedString(data['tagAr'] as String?),
      tagEn: _normalizedString(data['tagEn'] as String?),
      ageLabelAr: _normalizedString(data['ageLabelAr'] as String?),
      ageLabelEn: _normalizedString(data['ageLabelEn'] as String?),
      imageUrl: _normalizedString(data['imageUrl'] as String?),
      mapsUrl: _normalizedString(data['mapsUrl'] as String?),
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      rating: (data['rating'] as num?)?.toDouble(),
      userRatingsTotal: (data['userRatingsTotal'] as num?)?.toInt(),
      phone: _normalizedString(data['phone'] as String?),
      website: _normalizedString(data['website'] as String?),
      placeDocId: _normalizedString(data['placeDocId'] as String?),
      googlePlaceId: _normalizedString(data['googlePlaceId'] as String?),
      isFeatured: (data['isFeatured'] as bool?) ?? false,
      isVerified: (data['isVerified'] as bool?) ?? false,
      savedAt: (data['savedAt'] as Timestamp?)?.toDate(),
    );
  }

  List<String> get lookupKeys {
    final keys = <String>[];

    void addKey(String? value) {
      final trimmedValue = value?.trim() ?? '';
      if (trimmedValue.isEmpty || keys.contains(trimmedValue)) return;
      keys.add(trimmedValue);
    }

    addKey(id);
    addKey(placeId);
    addKey(placeDocId);
    addKey(googlePlaceId);

    return List<String>.unmodifiable(keys);
  }

  bool matchesPlace(Place place) {
    for (final key in lookupKeys) {
      if (place.matchesFavoriteId(key)) {
        return true;
      }
    }

    return false;
  }

  Place? toPlaceSnapshot() {
    final resolvedNameAr = nameAr ?? nameEn ?? '';
    final resolvedNameEn = nameEn ?? nameAr ?? '';

    if (resolvedNameAr.trim().isEmpty && resolvedNameEn.trim().isEmpty) {
      return null;
    }

    return Place(
      id: placeDocId ?? placeId,
      categoryId: categoryId,
      nameAr: resolvedNameAr,
      nameEn: resolvedNameEn,
      summaryAr: summaryAr ?? summaryEn ?? '',
      summaryEn: summaryEn ?? summaryAr ?? '',
      sortOrder: 0,
      isPublished: true,
      tagAr: tagAr,
      tagEn: tagEn,
      ageLabelAr: ageLabelAr,
      ageLabelEn: ageLabelEn,
      imageUrl: imageUrl,
      mapsUrl: mapsUrl,
      latitude: latitude,
      longitude: longitude,
      rating: rating,
      userRatingsTotal: userRatingsTotal,
      phone: phone,
      website: website,
      googlePlaceId: googlePlaceId,
      isFeatured: isFeatured,
      isVerified: isVerified,
    );
  }
}

String? _normalizedString(String? value) {
  final trimmedValue = value?.trim() ?? '';
  return trimmedValue.isEmpty ? null : trimmedValue;
}
