// Flutter model: public app settings and support contacts.
import '../core/app_language.dart';

class AppSettings {
  const AppSettings({
    this.heroTitleAr,
    this.heroTitleEn,
    this.heroDescriptionAr,
    this.heroDescriptionEn,
    this.feedbackUrl,
    this.feedbackLabelAr,
    this.feedbackLabelEn,
    this.supportContacts = const [],
  });

  final String? heroTitleAr;
  final String? heroTitleEn;
  final String? heroDescriptionAr;
  final String? heroDescriptionEn;
  final String? feedbackUrl;
  final String? feedbackLabelAr;
  final String? feedbackLabelEn;
  final List<SupportContact> supportContacts;

  factory AppSettings.empty() => const AppSettings();

  factory AppSettings.fromMap(Map<String, dynamic>? data) {
    if (data == null) return AppSettings.empty();

    final contacts = <SupportContact>[];
    final rawContacts = data['supportContacts'];
    if (rawContacts is List) {
      for (final item in rawContacts) {
        if (item is Map) {
          contacts.add(SupportContact.fromMap(Map<String, dynamic>.from(item)));
        }
      }
    }

    return AppSettings(
      heroTitleAr: data['heroTitleAr'] as String?,
      heroTitleEn: data['heroTitleEn'] as String?,
      heroDescriptionAr: data['heroDescriptionAr'] as String?,
      heroDescriptionEn: data['heroDescriptionEn'] as String?,
      feedbackUrl: data['feedbackUrl'] as String?,
      feedbackLabelAr: data['feedbackLabelAr'] as String?,
      feedbackLabelEn: data['feedbackLabelEn'] as String?,
      supportContacts: contacts,
    );
  }

  String heroTitle(AppLanguage language, String fallback) {
    final value = language == AppLanguage.ar ? heroTitleAr : heroTitleEn;
    if (value == null ||
        value.trim().isEmpty ||
        _looksLikeDeveloperCopy(value)) {
      return fallback;
    }
    return value;
  }

  String heroDescription(AppLanguage language, String fallback) {
    final value = language == AppLanguage.ar
        ? heroDescriptionAr
        : heroDescriptionEn;
    if (value == null ||
        value.trim().isEmpty ||
        _looksLikeDeveloperCopy(value)) {
      return fallback;
    }
    return value;
  }

  String feedbackLabel(AppLanguage language, String fallback) {
    final value = language == AppLanguage.ar
        ? feedbackLabelAr
        : feedbackLabelEn;
    return value == null || value.trim().isEmpty ? fallback : value;
  }

  bool get hasFeedback => feedbackUrl != null && feedbackUrl!.trim().isNotEmpty;

  bool get hasSupportContent => supportContacts.isNotEmpty || hasFeedback;
}

bool _looksLikeDeveloperCopy(String value) {
  final normalized = value.toLowerCase();
  return normalized.contains('firebase') ||
      normalized.contains('firestore') ||
      normalized.contains('backend') ||
      normalized.contains('dart-define') ||
      normalized.contains('configure') ||
      normalized.contains('collections');
}

class SupportContact {
  const SupportContact({
    required this.labelAr,
    required this.labelEn,
    required this.value,
    required this.actionUrl,
    this.actionLabelAr,
    this.actionLabelEn,
  });

  final String labelAr;
  final String labelEn;
  final String value;
  final String actionUrl;
  final String? actionLabelAr;
  final String? actionLabelEn;

  factory SupportContact.fromMap(Map<String, dynamic> data) {
    return SupportContact(
      labelAr: (data['labelAr'] as String?) ?? '',
      labelEn: (data['labelEn'] as String?) ?? '',
      value: (data['value'] as String?) ?? '',
      actionUrl: (data['actionUrl'] as String?) ?? '',
      actionLabelAr: data['actionLabelAr'] as String?,
      actionLabelEn: data['actionLabelEn'] as String?,
    );
  }

  String label(AppLanguage language) =>
      language == AppLanguage.ar ? labelAr : labelEn;

  String actionLabel(AppLanguage language) {
    final value = language == AppLanguage.ar ? actionLabelAr : actionLabelEn;
    return value == null || value.trim().isEmpty ? this.value : value;
  }
}
