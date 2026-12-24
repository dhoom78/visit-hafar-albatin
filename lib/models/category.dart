// Flutter model: place category such as restaurants or cafes.
import '../core/app_language.dart';

class Category {
  const Category({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.iconKey,
    required this.sortOrder,
    required this.isPublished,
    this.primaryColorHex,
    this.secondaryColorHex,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;
  final String iconKey;
  final int sortOrder;
  final bool isPublished;
  final String? primaryColorHex;
  final String? secondaryColorHex;

  factory Category.fromMap(String id, Map<String, dynamic> data) {
    return Category(
      id: id,
      nameAr: (data['nameAr'] as String?) ?? '',
      nameEn: (data['nameEn'] as String?) ?? '',
      descriptionAr: (data['descriptionAr'] as String?) ?? '',
      descriptionEn: (data['descriptionEn'] as String?) ?? '',
      iconKey: (data['iconKey'] as String?) ?? '',
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
      isPublished: (data['isPublished'] as bool?) ?? true,
      primaryColorHex: data['primaryColorHex'] as String?,
      secondaryColorHex: data['secondaryColorHex'] as String?,
    );
  }

  String name(AppLanguage language) =>
      language == AppLanguage.ar ? nameAr : nameEn;

  String description(AppLanguage language) =>
      language == AppLanguage.ar ? descriptionAr : descriptionEn;
}
