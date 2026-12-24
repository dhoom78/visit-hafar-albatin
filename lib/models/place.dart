// Flutter model: place listing displayed in the app.
import '../core/app_language.dart';

class Place {
  const Place({
    required this.id,
    required this.categoryId,
    required this.nameAr,
    required this.nameEn,
    required this.summaryAr,
    required this.summaryEn,
    required this.sortOrder,
    required this.isPublished,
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
    this.googlePlaceId,
    this.isFeatured = false,
    this.isVerified = false,
  });

  final String id;
  final String categoryId;
  final String nameAr;
  final String nameEn;
  final String summaryAr;
  final String summaryEn;
  final int sortOrder;
  final bool isPublished;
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
  final String? googlePlaceId;
  final bool isFeatured;
  final bool isVerified;

  factory Place.fromMap(String id, Map<String, dynamic> data) {
    return Place(
      id: id,
      categoryId:
          (data['categoryId'] as String?) ??
          (data['category'] as String?) ??
          '',
      nameAr:
          (data['nameAr'] as String?) ??
          (data['name'] as String?) ??
          (data['nameEn'] as String?) ??
          '',
      nameEn:
          (data['nameEn'] as String?) ??
          (data['name'] as String?) ??
          (data['nameAr'] as String?) ??
          '',
      summaryAr:
          (data['summaryAr'] as String?) ??
          (data['address'] as String?) ??
          (data['summaryEn'] as String?) ??
          '',
      summaryEn:
          (data['summaryEn'] as String?) ??
          (data['address'] as String?) ??
          (data['summaryAr'] as String?) ??
          '',
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
      isPublished:
          (data['isPublished'] as bool?) ?? (data['isActive'] as bool?) ?? true,
      tagAr: data['tagAr'] as String?,
      tagEn: data['tagEn'] as String?,
      ageLabelAr: data['ageLabelAr'] as String?,
      ageLabelEn: data['ageLabelEn'] as String?,
      imageUrl: (data['imageUrl'] as String?) ?? (data['photoUrl'] as String?),
      mapsUrl:
          (data['mapsUrl'] as String?) ?? (data['googleMapsUrl'] as String?),
      latitude:
          (data['latitude'] as num?)?.toDouble() ??
          (data['lat'] as num?)?.toDouble(),
      longitude:
          (data['longitude'] as num?)?.toDouble() ??
          (data['lng'] as num?)?.toDouble(),
      rating: (data['rating'] as num?)?.toDouble(),
      userRatingsTotal:
          (data['userRatingsTotal'] as num?)?.toInt() ??
          (data['reviewCount'] as num?)?.toInt(),
      phone:
          (data['phone'] as String?) ??
          (data['phoneNumber'] as String?) ??
          (data['internationalPhoneNumber'] as String?),
      website: data['website'] as String?,
      googlePlaceId: _normalizedString(data['googlePlaceId'] as String?),
      isFeatured: (data['isFeatured'] as bool?) ?? false,
      isVerified: (data['isVerified'] as bool?) ?? false,
    );
  }

  String name(AppLanguage language) =>
      language == AppLanguage.ar ? nameAr : nameEn;

  String summary(AppLanguage language) =>
      language == AppLanguage.ar ? summaryAr : summaryEn;

  String? tag(AppLanguage language) =>
      language == AppLanguage.ar ? tagAr : tagEn;

  String? age(AppLanguage language) =>
      language == AppLanguage.ar ? ageLabelAr : ageLabelEn;

  String get favoriteKey => googlePlaceId ?? id;

  bool matchesFavoriteId(String favoriteId) {
    final trimmedFavoriteId = favoriteId.trim();
    if (trimmedFavoriteId.isEmpty) return false;
    return trimmedFavoriteId == id || trimmedFavoriteId == favoriteKey;
  }

  String? get googleMapsUrl {
    if (mapsUrl != null && mapsUrl!.trim().isNotEmpty) return mapsUrl;
    if (latitude == null || longitude == null) return null;
    return 'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
  }
}

String? _normalizedString(String? value) {
  final trimmedValue = value?.trim() ?? '';
  return trimmedValue.isEmpty ? null : trimmedValue;
}
