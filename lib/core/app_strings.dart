// Flutter localization: Arabic and English interface text.
import 'app_language.dart';

class AppStrings {
  const AppStrings._({
    required this.language,
    required this.appTitle,
    required this.about,
    required this.explore,
    required this.search,
    required this.favorites,
    required this.more,
    required this.aboutHeroTitle,
    required this.aboutHeroDescription,
    required this.aboutStatsTitle,
    required this.exploreEmptyTitle,
    required this.exploreEmptySubtitle,
    required this.searchHint,
    required this.searchSuggestionsTitle,
    required this.searchResultsTitle,
    required this.searchRecentTitle,
    required this.searchEmptyTitle,
    required this.searchEmptySubtitle,
    required this.favoritesTitle,
    required this.favoritesEmptyTitle,
    required this.favoritesEmptySubtitle,
    required this.favoritesAuthTitle,
    required this.favoritesAuthSubtitle,
    required this.moreTitle,
    required this.authSectionTitle,
    required this.accountSectionTitle,
    required this.supportSectionTitle,
    required this.feedbackSectionTitle,
    required this.customizationTitle,
    required this.darkModeTitle,
    required this.darkModeSubtitle,
    required this.languageTitle,
    required this.loginCta,
    required this.signupCta,
    required this.logoutCta,
    required this.editProfileCta,
    required this.saveChangesCta,
    required this.cancelLabel,
    required this.emailLabel,
    required this.phoneLabel,
    required this.passwordLabel,
    required this.nameLabel,
    required this.currentPasswordLabel,
    required this.newPasswordLabel,
    required this.authSheetTitle,
    required this.authSheetSubtitle,
    required this.profileEditTitle,
    required this.profileEditSubtitle,
    required this.favoriteReasonLabel,
    required this.favoriteReasonHint,
    required this.currentPasswordHelper,
    required this.tapToEditProfileLabel,
    required this.notProvidedLabel,
    required this.passwordHiddenValue,
    required this.saveFavoriteReasonCta,
    required this.signInLabel,
    required this.createAccountLabel,
    required this.authSubmitSignIn,
    required this.authSubmitSignUp,
    required this.mapButtonLabel,
    required this.openLinkLabel,
    required this.setupTitle,
    required this.setupSubtitle,
    required this.setupSteps,
    required this.retryLabel,
    required this.savedLabel,
    required this.popularLabel,
    required this.noSupportDataLabel,
    required this.feedbackButtonLabel,
    required this.userRoleLabel,
    required this.adminReadyLabel,
    required this.authRequiredSnack,
    required this.actionFailedSnack,
    required this.authSuccessSnack,
  });

  final AppLanguage language;
  final String appTitle;
  final String about;
  final String explore;
  final String search;
  final String favorites;
  final String more;
  final String aboutHeroTitle;
  final String aboutHeroDescription;
  final String aboutStatsTitle;
  final String exploreEmptyTitle;
  final String exploreEmptySubtitle;
  final String searchHint;
  final String searchSuggestionsTitle;
  final String searchResultsTitle;
  final String searchRecentTitle;
  final String searchEmptyTitle;
  final String searchEmptySubtitle;
  final String favoritesTitle;
  final String favoritesEmptyTitle;
  final String favoritesEmptySubtitle;
  final String favoritesAuthTitle;
  final String favoritesAuthSubtitle;
  final String moreTitle;
  final String authSectionTitle;
  final String accountSectionTitle;
  final String supportSectionTitle;
  final String feedbackSectionTitle;
  final String customizationTitle;
  final String darkModeTitle;
  final String darkModeSubtitle;
  final String languageTitle;
  final String loginCta;
  final String signupCta;
  final String logoutCta;
  final String editProfileCta;
  final String saveChangesCta;
  final String cancelLabel;
  final String emailLabel;
  final String phoneLabel;
  final String passwordLabel;
  final String nameLabel;
  final String currentPasswordLabel;
  final String newPasswordLabel;
  final String authSheetTitle;
  final String authSheetSubtitle;
  final String profileEditTitle;
  final String profileEditSubtitle;
  final String favoriteReasonLabel;
  final String favoriteReasonHint;
  final String currentPasswordHelper;
  final String tapToEditProfileLabel;
  final String notProvidedLabel;
  final String passwordHiddenValue;
  final String saveFavoriteReasonCta;
  final String signInLabel;
  final String createAccountLabel;
  final String authSubmitSignIn;
  final String authSubmitSignUp;
  final String mapButtonLabel;
  final String openLinkLabel;
  final String setupTitle;
  final String setupSubtitle;
  final String retryLabel;
  final String savedLabel;
  final String popularLabel;
  final String noSupportDataLabel;
  final String feedbackButtonLabel;
  final String userRoleLabel;
  final String adminReadyLabel;
  final String authRequiredSnack;
  final String actionFailedSnack;
  final String authSuccessSnack;
  final List<String> setupSteps;

  static AppStrings of(AppLanguage language) {
    switch (language) {
      case AppLanguage.ar:
        return _arabic;
      case AppLanguage.en:
        return _english;
    }
  }

  String categoriesCountLabel(int count) =>
      language == AppLanguage.ar ? '$count فئات' : '$count categories';

  String placesCountLabel(int count) =>
      language == AppLanguage.ar ? '$count وجهات' : '$count places';

  String favoriteCountLabel(int count) =>
      language == AppLanguage.ar ? '$count محفوظة' : '$count saved';

  String validationEmail() => language == AppLanguage.ar
      ? 'أدخل بريدًا إلكترونيًا صحيحًا.'
      : 'Enter a valid email address.';

  String validationPassword() => language == AppLanguage.ar
      ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل.'
      : 'Password must be at least 6 characters.';

  String validationName() => language == AppLanguage.ar
      ? 'أدخل اسمًا واضحًا للحساب.'
      : 'Enter a valid display name.';

  String validationPhone() => language == AppLanguage.ar
      ? 'أدخل رقم هاتف صحيحًا.'
      : 'Enter a valid phone number.';

  String validationFavoriteReason() => language == AppLanguage.ar
      ? 'اكتب سبب الإعجاب بهذا المكان.'
      : 'Write why you like this place.';

  String get favoriteReasonTitle =>
      language == AppLanguage.ar ? 'سبب الإعجاب' : 'Why do you like it?';

  String favoriteReasonSubtitle(String placeName) => language == AppLanguage.ar
      ? 'اكتب ملاحظة قصيرة عن سبب إعجابك بـ $placeName.'
      : 'Write a short note about why you liked $placeName.';

  String firebaseError(String code) {
    switch (code) {
      case 'invalid-email':
        return validationEmail();
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return language == AppLanguage.ar
            ? 'بيانات الدخول غير صحيحة.'
            : 'The email or password is incorrect.';
      case 'email-already-in-use':
        return language == AppLanguage.ar
            ? 'هذا البريد مستخدم بالفعل.'
            : 'This email is already in use.';
      case 'weak-password':
        return validationPassword();
      case 'requires-recent-login':
        return language == AppLanguage.ar
            ? 'أدخل كلمة المرور الحالية لتحديث البريد الإلكتروني أو كلمة المرور.'
            : 'Enter your current password to update email or password.';
      case 'network-request-failed':
        return language == AppLanguage.ar
            ? 'تعذر الاتصال. تحقق من الشبكة وحاول مرة أخرى.'
            : 'Unable to connect. Check your network and try again.';
      default:
        return language == AppLanguage.ar
            ? 'حدث خطأ غير متوقع. حاول مرة أخرى.'
            : 'Something went wrong. Please try again.';
    }
  }

  String get languageName => language == AppLanguage.ar ? 'العربية' : 'English';

  String languageLabel(AppLanguage value) =>
      value == AppLanguage.ar ? 'العربية' : 'English';

  static const AppStrings _arabic = AppStrings._(
    language: AppLanguage.ar,
    appTitle: 'دليل حفر الباطن',
    about: 'نبذة',
    explore: 'اكتشف',
    search: 'بحث',
    favorites: 'المفضلة',
    more: 'المزيد',
    aboutHeroTitle: 'اكتشف أفضل وجهات حفر الباطن',
    aboutHeroDescription:
        'حفر الباطن مدينة سعودية في شمال شرق المملكة، تشتهر بموقعها الرابط بين مناطق المملكة ودول الخليج، وبحياتها المحلية النشطة التي تجمع المطاعم والكافيهات والأسواق والوجهات العائلية.',
    aboutStatsTitle: 'نظرة سريعة',
    exploreEmptyTitle: 'لا توجد أماكن حالياً',
    exploreEmptySubtitle:
        'ستظهر هنا المطاعم والكافيهات والوجهات المحلية عند توفرها.',
    searchHint: 'ابحث عن مطعم أو كافيه أو فندق أو وجهة',
    searchSuggestionsTitle: 'تصفح سريع',
    searchResultsTitle: 'نتائج البحث',
    searchRecentTitle: 'آخر عمليات البحث',
    searchEmptyTitle: 'لا توجد نتائج',
    searchEmptySubtitle: 'جرّب كلمة مختلفة أو تصفح الفئات المتاحة.',
    favoritesTitle: 'المفضلة',
    favoritesEmptyTitle: 'لا توجد أماكن محفوظة',
    favoritesEmptySubtitle:
        'احفظ الأماكن المهمة لتظهر هنا مباشرة بعد تسجيل الدخول.',
    favoritesAuthTitle: 'سجل الدخول لعرض المفضلة',
    favoritesAuthSubtitle:
        'سجّل الدخول لحفظ أماكنك المفضلة والعودة لها لاحقاً.',
    moreTitle: 'المزيد',
    authSectionTitle: 'الحساب',
    accountSectionTitle: 'بيانات الحساب',
    supportSectionTitle: 'الدعم والتواصل',
    feedbackSectionTitle: 'الملاحظات',
    customizationTitle: 'التخصيص',
    darkModeTitle: 'الوضع الداكن',
    darkModeSubtitle: 'التبديل بين الوضعين الفاتح والداكن',
    languageTitle: 'اللغة',
    loginCta: 'تسجيل الدخول',
    signupCta: 'إنشاء حساب',
    logoutCta: 'تسجيل الخروج',
    editProfileCta: 'تعديل البيانات',
    saveChangesCta: 'حفظ التغييرات',
    cancelLabel: 'إلغاء',
    emailLabel: 'البريد الإلكتروني',
    phoneLabel: 'رقم الهاتف',
    passwordLabel: 'كلمة المرور',
    nameLabel: 'الاسم',
    currentPasswordLabel: 'كلمة المرور الحالية',
    newPasswordLabel: 'كلمة مرور جديدة',
    authSheetTitle: 'حساب المستخدم',
    authSheetSubtitle: 'سجّل الدخول لحفظ المفضلة وتخصيص تجربتك.',
    profileEditTitle: 'تعديل الحساب',
    profileEditSubtitle:
        'حدّث الاسم ورقم الهاتف والبريد الإلكتروني، وأضف كلمة مرور جديدة عند الحاجة.',
    favoriteReasonLabel: 'سبب الإعجاب',
    favoriteReasonHint: 'مثال: المكان هادئ والخدمة ممتازة والموقع مناسب.',
    currentPasswordHelper: 'مطلوبة عند تغيير البريد الإلكتروني أو كلمة المرور.',
    tapToEditProfileLabel: 'اضغط لتعديل بيانات الحساب',
    notProvidedLabel: 'غير مضاف',
    passwordHiddenValue: '••••••••',
    saveFavoriteReasonCta: 'حفظ في المفضلة',
    signInLabel: 'دخول',
    createAccountLabel: 'حساب جديد',
    authSubmitSignIn: 'دخول',
    authSubmitSignUp: 'إنشاء الحساب',
    mapButtonLabel: 'افتح في Google Maps',
    openLinkLabel: 'فتح',
    setupTitle: 'تعذر تحميل التطبيق',
    setupSubtitle:
        'حدثت مشكلة أثناء الاتصال بالخدمة. تحقق من الإنترنت ثم حاول مرة أخرى.',
    setupSteps: [
      'تأكد من اتصال الجهاز بالإنترنت.',
      'أغلق التطبيق وافتحه مرة أخرى.',
      'إذا استمرت المشكلة، حاول لاحقاً.',
    ],
    retryLabel: 'إعادة المحاولة',
    savedLabel: 'محفوظة',
    popularLabel: 'شائع',
    noSupportDataLabel: 'لا توجد بيانات تواصل حالياً.',
    feedbackButtonLabel: 'إرسال',
    userRoleLabel: 'الدور',
    adminReadyLabel: 'دليل محلي متجدد',
    authRequiredSnack: 'سجل الدخول أولًا لحفظ هذا المكان في المفضلة.',
    actionFailedSnack: 'تعذر تنفيذ الإجراء المطلوب.',
    authSuccessSnack: 'تم تحديث الحساب بنجاح.',
  );

  static const AppStrings _english = AppStrings._(
    language: AppLanguage.en,
    appTitle: 'Hafar Al-Batin Guide',
    about: 'About',
    explore: 'Explore',
    search: 'Search',
    favorites: 'Favorites',
    more: 'More',
    aboutHeroTitle: 'Discover Hafar Al-Batin destinations',
    aboutHeroDescription:
        'Hafar Al-Batin is a city in northeastern Saudi Arabia, known for its strategic location connecting regions of the Kingdom and the Gulf, with an active local scene of restaurants, cafes, markets, and family-friendly destinations.',
    aboutStatsTitle: 'Quick Snapshot',
    exploreEmptyTitle: 'No places available yet',
    exploreEmptySubtitle:
        'Restaurants, cafes, hotels, and local destinations will appear here when available.',
    searchHint: 'Search for restaurants, cafes, hotels, or destinations',
    searchSuggestionsTitle: 'Quick browse',
    searchResultsTitle: 'Search results',
    searchRecentTitle: 'Recent searches',
    searchEmptyTitle: 'No results found',
    searchEmptySubtitle:
        'Try a different term or browse the available categories.',
    favoritesTitle: 'Favorites',
    favoritesEmptyTitle: 'No saved places yet',
    favoritesEmptySubtitle:
        'Save useful places and they will appear here after sign-in.',
    favoritesAuthTitle: 'Sign in to view favorites',
    favoritesAuthSubtitle:
        'Sign in to save favorite places and return to them later.',
    moreTitle: 'More',
    authSectionTitle: 'Account',
    accountSectionTitle: 'Account details',
    supportSectionTitle: 'Support and contacts',
    feedbackSectionTitle: 'Feedback',
    customizationTitle: 'Personalization',
    darkModeTitle: 'Dark mode',
    darkModeSubtitle: 'Switch between light and dark themes',
    languageTitle: 'Language',
    loginCta: 'Sign in',
    signupCta: 'Create account',
    logoutCta: 'Sign out',
    editProfileCta: 'Edit profile',
    saveChangesCta: 'Save changes',
    cancelLabel: 'Cancel',
    emailLabel: 'Email',
    phoneLabel: 'Phone',
    passwordLabel: 'Password',
    nameLabel: 'Name',
    currentPasswordLabel: 'Current password',
    newPasswordLabel: 'New password',
    authSheetTitle: 'User account',
    authSheetSubtitle:
        'Sign in to save favorites and personalize your experience.',
    profileEditTitle: 'Edit profile',
    profileEditSubtitle:
        'Update your name, phone, email, and password from one place.',
    favoriteReasonLabel: 'Why you liked it',
    favoriteReasonHint:
        'Example: quiet place, great service, and a convenient location.',
    currentPasswordHelper: 'Required when you change your email or password.',
    tapToEditProfileLabel: 'Tap to edit your account details',
    notProvidedLabel: 'Not added',
    passwordHiddenValue: '••••••••',
    saveFavoriteReasonCta: 'Save to favorites',
    signInLabel: 'Sign in',
    createAccountLabel: 'Sign up',
    authSubmitSignIn: 'Sign in',
    authSubmitSignUp: 'Create account',
    mapButtonLabel: 'Open in Google Maps',
    openLinkLabel: 'Open',
    setupTitle: 'Unable to load the app',
    setupSubtitle:
        'There was a problem connecting to the service. Check your internet connection and try again.',
    setupSteps: [
      'Make sure your device is connected to the internet.',
      'Close the app and open it again.',
      'If the problem continues, try again later.',
    ],
    retryLabel: 'Retry',
    savedLabel: 'Saved',
    popularLabel: 'Popular',
    noSupportDataLabel: 'No contact information is available right now.',
    feedbackButtonLabel: 'Send',
    userRoleLabel: 'Role',
    adminReadyLabel: 'Updated local guide',
    authRequiredSnack: 'Sign in first to save this place to favorites.',
    actionFailedSnack: 'The requested action could not be completed.',
    authSuccessSnack: 'Account updated successfully.',
  );
}
