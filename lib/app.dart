// Flutter app shell: MaterialApp, localization, theme, and startup state.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_language.dart';
import 'core/app_strings.dart';
import 'core/firebase_bootstrap.dart';
import 'repositories/app_services.dart';
import 'screens/backend_setup_screen.dart';
import 'screens/home_shell.dart';

class VentureColors {
  static const Color primary = Color(0xff2F8F3F);
  static const Color primaryDark = Color(0xff1F6B2C);
  static const Color primaryLight = Color(0xff4FB85C);
  static const Color mossAccent = Color(0xffA7C957);
  static const Color sandAccent = Color(0xffE7D7A5);

  static const Color forestDeep = Color(0xff0E1913);
  static const Color forestMid = Color(0xff142118);
  static const Color forestSoft = Color(0xff1C2A22);

  static const Color surfaceLight = Color(0xffF6F8F3);
  static const Color surfaceCardLight = Color(0xffFFFFFF);
  static const Color outlineLight = Color(0xffE3E8DE);

  static const Color textPrimaryLight = Color(0xff0F1712);
  static const Color textSecondaryLight = Color(0xff5E6A60);
}

final List<Locale> _supportedLocales = AppLanguage.values
    .map((language) => Locale(language.code))
    .toList(growable: false);

class HafarGuideApp extends StatefulWidget {
  const HafarGuideApp({super.key, required this.bootstrapResult});

  final FirebaseBootstrapResult bootstrapResult;

  @override
  State<HafarGuideApp> createState() => _HafarGuideAppState();
}

class _HafarGuideAppState extends State<HafarGuideApp> {
  ThemeMode _mode = ThemeMode.light;
  AppLanguage _language = AppLanguage.ar;
  late FirebaseBootstrapResult _bootstrapResult = widget.bootstrapResult;
  late final ThemeData _lightTheme = _buildLightTheme();
  late final ThemeData _darkTheme = _buildDarkTheme();
  AppServices? _services;

  @override
  void initState() {
    super.initState();
    if (_bootstrapResult.isReady) {
      _services = AppServices.live();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(_language);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: strings.appTitle,
      themeMode: _mode,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      locale: Locale(_language.code),
      supportedLocales: _supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: _language.direction,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _bootstrapResult.isReady && _services != null
          ? HomeShell(
              services: _services!,
              language: _language,
              isDarkMode: _mode == ThemeMode.dark,
              onThemeChanged: _handleThemeChanged,
              onLanguageChanged: _handleLanguageChanged,
            )
          : BackendSetupScreen(
              language: _language,
              errorMessage: _bootstrapResult.errorMessage,
              onRetry: _retryBootstrap,
              onLanguageChanged: _handleLanguageChanged,
            ),
    );
  }

  Future<void> _retryBootstrap() async {
    final result = await FirebaseBootstrap.initialize();
    setState(() {
      _bootstrapResult = result;
      _services = result.isReady ? AppServices.live() : null;
    });
  }

  void _handleThemeChanged(bool isDark) {
    setState(() {
      _mode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _handleLanguageChanged(AppLanguage language) {
    setState(() {
      _language = language;
    });
  }

  ThemeData _buildLightTheme() {
    const seed = VentureColors.primary;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      primary: seed,
      onPrimary: Colors.white,
      surface: VentureColors.surfaceCardLight,
      onSurface: VentureColors.textPrimaryLight,
      outlineVariant: VentureColors.outlineLight,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: VentureColors.surfaceLight,
      fontFamily: 'SF Pro Display',
      navigationBarTheme: _navigationBarTheme(seed, Brightness.light),
      inputDecorationTheme: _inputDecorationTheme(Brightness.light),
      chipTheme: _chipTheme(Brightness.light),
      snackBarTheme: _snackBarTheme(Brightness.light),
      bottomSheetTheme: _bottomSheetTheme(Brightness.light),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: seed,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: .1,
          ),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -.8,
          height: 1.1,
        ),
        headlineLarge: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -.6,
          height: 1.1,
        ),
        headlineMedium: TextStyle(fontWeight: FontWeight.w700, height: 1.15),
        headlineSmall: TextStyle(fontWeight: FontWeight.w700, height: 1.2),
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(height: 1.55),
        bodyMedium: TextStyle(height: 1.55),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    const seed = VentureColors.primaryLight;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
      primary: seed,
      onPrimary: VentureColors.forestDeep,
      surface: VentureColors.forestMid,
      onSurface: Colors.white,
      outlineVariant: Colors.white.withValues(alpha: .08),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: VentureColors.forestDeep,
      fontFamily: 'SF Pro Display',
      navigationBarTheme: _navigationBarTheme(seed, Brightness.dark),
      inputDecorationTheme: _inputDecorationTheme(Brightness.dark),
      chipTheme: _chipTheme(Brightness.dark),
      snackBarTheme: _snackBarTheme(Brightness.dark),
      bottomSheetTheme: _bottomSheetTheme(Brightness.dark),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: VentureColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: .1,
          ),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -.8,
          height: 1.1,
        ),
        headlineLarge: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -.6,
          height: 1.1,
        ),
        headlineMedium: TextStyle(fontWeight: FontWeight.w700, height: 1.15),
        headlineSmall: TextStyle(fontWeight: FontWeight.w700, height: 1.2),
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(height: 1.55),
        bodyMedium: TextStyle(height: 1.55),
      ),
    );
  }

  NavigationBarThemeData _navigationBarTheme(
    Color seed,
    Brightness brightness,
  ) {
    final isDark = brightness == Brightness.dark;
    return NavigationBarThemeData(
      elevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      indicatorColor: seed.withValues(alpha: .18),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 13,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? seed
              : (isDark ? Colors.white70 : Colors.black.withValues(alpha: .7)),
        ),
      ),
    );
  }

  InputDecorationTheme _inputDecorationTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final fillColor = isDark
        ? Colors.white.withValues(alpha: .05)
        : Colors.white.withValues(alpha: .9);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: .08)
        : VentureColors.outlineLight;

    OutlineInputBorder border(Color color) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(color: color),
      );
    }

    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      hintStyle: TextStyle(
        color: isDark ? Colors.white54 : VentureColors.textSecondaryLight,
      ),
      labelStyle: TextStyle(
        color: isDark ? Colors.white70 : VentureColors.textSecondaryLight,
      ),
      prefixIconColor: isDark ? Colors.white70 : VentureColors.primaryDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: border(borderColor),
      enabledBorder: border(borderColor),
      focusedBorder: border(VentureColors.primary.withValues(alpha: .75)),
      errorBorder: border(const Color(0xffB3261E)),
      focusedErrorBorder: border(const Color(0xffB3261E)),
    );
  }

  ChipThemeData _chipTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ChipThemeData(
      backgroundColor: isDark
          ? Colors.white.withValues(alpha: .06)
          : VentureColors.primary.withValues(alpha: .08),
      selectedColor: VentureColors.primary.withValues(alpha: .18),
      disabledColor: Colors.grey.withValues(alpha: .12),
      side: BorderSide(
        color: isDark
            ? Colors.white.withValues(alpha: .08)
            : VentureColors.primary.withValues(alpha: .12),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white : VentureColors.textPrimaryLight,
      ),
      secondaryLabelStyle: const TextStyle(
        fontWeight: FontWeight.w700,
        color: VentureColors.primaryDark,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }

  SnackBarThemeData _snackBarTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark
          ? VentureColors.forestSoft
          : VentureColors.forestDeep,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    );
  }

  BottomSheetThemeData _bottomSheetTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return BottomSheetThemeData(
      backgroundColor: isDark ? VentureColors.forestMid : Colors.white,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: isDark ? VentureColors.forestMid : Colors.white,
      modalBarrierColor: Colors.black.withValues(alpha: .36),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    );
  }
}
