// Flutter tab: project introduction and landing experience.
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/app_language.dart';
import '../../core/app_strings.dart';
import '../../models/app_settings.dart';
import '../../repositories/settings_repository.dart';

class AboutTab extends StatelessWidget {
  const AboutTab({
    super.key,
    required this.language,
    required this.strings,
    required this.settingsRepository,
    this.onStartExploring,
    this.onSignIn,
    this.isSignedIn = false,
  });

  final AppLanguage language;
  final AppStrings strings;
  final SettingsRepository settingsRepository;
  final VoidCallback? onStartExploring;
  final VoidCallback? onSignIn;
  final bool isSignedIn;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppSettings>(
      stream: settingsRepository.watchPublicSettings(),
      builder: (context, settingsSnapshot) {
        final settings = settingsSnapshot.data ?? AppSettings.empty();
        return _VentureHero(
          language: language,
          strings: strings,
          settings: settings,
          isSignedIn: isSignedIn,
          onStartExploring: onStartExploring,
          onSignIn: onSignIn,
        );
      },
    );
  }
}

class _VentureHero extends StatelessWidget {
  const _VentureHero({
    required this.language,
    required this.strings,
    required this.settings,
    required this.isSignedIn,
    required this.onStartExploring,
    required this.onSignIn,
  });

  final AppLanguage language;
  final AppStrings strings;
  final AppSettings settings;
  final bool isSignedIn;
  final VoidCallback? onStartExploring;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = settings.heroTitle(language, strings.aboutHeroTitle);
    final description = settings.heroDescription(
      language,
      strings.aboutHeroDescription,
    );
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final size = MediaQuery.sizeOf(context);
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final targetCacheWidth = (math.max(size.width, size.height) * pixelRatio)
        .round();

    return Stack(
      fit: StackFit.expand,
      children: [
        _ForestBackground(targetCacheWidth: targetCacheWidth),
        const _DarkVignette(),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 108),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 126,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BrandRow(title: strings.appTitle),
                        const SizedBox(height: 52),
                        Text(
                          title,
                          textAlign: isRtl ? TextAlign.right : TextAlign.left,
                          style: theme.textTheme.displayLarge?.copyWith(
                            color: Colors.white,
                            fontSize: 31,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                            letterSpacing: 0,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          description,
                          textAlign: isRtl ? TextAlign.right : TextAlign.left,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withValues(alpha: .88),
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: onStartExploring,
                            style: FilledButton.styleFrom(
                              backgroundColor: VentureColors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              language == AppLanguage.ar
                                  ? 'ابدأ الاستكشاف'
                                  : 'Start Exploring',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (!isSignedIn && onSignIn != null)
                          Center(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  language == AppLanguage.ar
                                      ? 'عضو بالفعل؟ '
                                      : 'Already a member? ',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: .75),
                                    fontSize: 13,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: onSignIn,
                                  child: Text(
                                    language == AppLanguage.ar
                                        ? 'تسجيل الدخول'
                                        : 'Sign In',
                                    style: const TextStyle(
                                      color: VentureColors.primaryLight,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BrandRow extends StatelessWidget {
  const _BrandRow({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: VentureColors.primary,
            borderRadius: BorderRadius.circular(11),
            boxShadow: [
              BoxShadow(
                color: VentureColors.primary.withValues(alpha: .35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.landscape_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ),
      ],
    );
  }
}

class _DarkVignette extends StatelessWidget {
  const _DarkVignette();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x332A3A2E), Color(0x5C0E1913), Color(0x8A0B130F)],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
      ),
    );
  }
}

class _ForestBackground extends StatelessWidget {
  const _ForestBackground({required this.targetCacheWidth});

  static const String _aboutImageAsset = 'assets/images/about-2.jpg';
  final int targetCacheWidth;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 3.2, sigmaY: 3.2),
          child: Image.asset(
            _aboutImageAsset,
            fit: BoxFit.cover,
            cacheWidth: targetCacheWidth,
            excludeFromSemantics: true,
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                VentureColors.forestDeep.withValues(alpha: .06),
                VentureColors.forestDeep.withValues(alpha: .14),
                VentureColors.forestDeep.withValues(alpha: .24),
                VentureColors.forestDeep.withValues(alpha: .38),
              ],
              stops: const [0.0, 0.3, 0.7, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}
