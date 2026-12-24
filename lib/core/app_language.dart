// Flutter localization: supported app languages and text direction.
import 'package:flutter/widgets.dart';

enum AppLanguage { ar, en }

extension AppLanguageX on AppLanguage {
  TextDirection get direction =>
      this == AppLanguage.ar ? TextDirection.rtl : TextDirection.ltr;

  String get code => this == AppLanguage.ar ? 'ar' : 'en';

  String pick(String arabic, String english) =>
      this == AppLanguage.ar ? arabic : english;
}
