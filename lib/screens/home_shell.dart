// Flutter navigation: main tabs and signed-in user routing.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app.dart';
import '../core/app_language.dart';
import '../core/app_strings.dart';
import '../repositories/app_services.dart';
import '../screens/tabs/about_tab.dart';
import '../screens/tabs/explore_tab.dart';
import '../screens/tabs/favorites_tab.dart';
import '../screens/tabs/more_tab.dart';
import '../screens/tabs/search_tab.dart';
import '../widgets/auth_sheet.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.services,
    required this.language,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.onLanguageChanged,
  });

  final AppServices services;
  final AppLanguage language;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;
  final List<String> _recentSearches = <String>[];

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(widget.language);

    return StreamBuilder<User?>(
      stream: widget.services.authRepository.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        final pages = [
          AboutTab(
            language: widget.language,
            strings: strings,
            settingsRepository: widget.services.settingsRepository,
            isSignedIn: user != null,
            onStartExploring: () {
              setState(() {
                _currentIndex = 1;
              });
            },
            onSignIn: _openSignInSheet,
          ),
          ExploreTab(
            language: widget.language,
            strings: strings,
            user: user,
            placesRepository: widget.services.placesRepository,
            favoritesRepository: widget.services.favoritesRepository,
            onAuthRequired: _openSignInSheet,
          ),
          SearchTab(
            language: widget.language,
            strings: strings,
            user: user,
            placesRepository: widget.services.placesRepository,
            favoritesRepository: widget.services.favoritesRepository,
            recentSearches: _recentSearches,
            onRecentSearchAdded: _saveRecentSearch,
            onAuthRequired: _openSignInSheet,
          ),
          FavoritesTab(
            language: widget.language,
            strings: strings,
            user: user,
            placesRepository: widget.services.placesRepository,
            favoritesRepository: widget.services.favoritesRepository,
            onAuthRequired: _openSignInSheet,
          ),
          MoreTab(
            language: widget.language,
            strings: strings,
            user: user,
            authRepository: widget.services.authRepository,
            settingsRepository: widget.services.settingsRepository,
            isDarkMode: widget.isDarkMode,
            onThemeChanged: widget.onThemeChanged,
            onLanguageChanged: widget.onLanguageChanged,
            onAuthRequested: _openAuthSheet,
          ),
        ];
        final destinations = <_MainMenuItemData>[
          _MainMenuItemData(
            icon: Icons.info_outline_rounded,
            activeIcon: Icons.info_rounded,
            label: strings.about,
          ),
          _MainMenuItemData(
            icon: Icons.explore_outlined,
            activeIcon: Icons.explore_rounded,
            label: strings.explore,
          ),
          _MainMenuItemData(
            icon: Icons.search_rounded,
            activeIcon: Icons.search_rounded,
            label: strings.search,
          ),
          _MainMenuItemData(
            icon: Icons.favorite_border_rounded,
            activeIcon: Icons.favorite_rounded,
            label: strings.favorites,
          ),
          _MainMenuItemData(
            icon: Icons.more_horiz_rounded,
            activeIcon: Icons.more_horiz_rounded,
            label: strings.more,
          ),
        ];

        return Scaffold(
          extendBody: true,
          body: IndexedStack(index: _currentIndex, children: pages),
          bottomNavigationBar: _MainMenuBar(
            currentIndex: _currentIndex,
            items: destinations,
            onSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
        );
      },
    );
  }

  void _saveRecentSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    setState(() {
      _recentSearches.remove(trimmed);
      _recentSearches.insert(0, trimmed);
      if (_recentSearches.length > 8) {
        _recentSearches.removeLast();
      }
    });
  }

  void _openSignInSheet() {
    _openAuthSheet(AuthSheetMode.signIn);
  }

  void _openAuthSheet(AuthSheetMode mode) {
    showAuthSheet(
      context: context,
      authRepository: widget.services.authRepository,
      language: widget.language,
      initialMode: mode,
    );
  }
}

class _MainMenuItemData {
  const _MainMenuItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class _MainMenuBar extends StatelessWidget {
  const _MainMenuBar({
    required this.currentIndex,
    required this.items,
    required this.onSelected,
  });

  final int currentIndex;
  final List<_MainMenuItemData> items;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark
                ? VentureColors.forestDeep.withValues(alpha: .96)
                : Colors.white.withValues(alpha: .92),
            borderRadius: BorderRadius.circular(36),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: .08)
                  : theme.colorScheme.outlineVariant.withValues(alpha: .9),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? .35 : .08),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Row(
              children: [
                for (var index = 0; index < items.length; index++)
                  Expanded(
                    child: _MainMenuButton(
                      isSelected: index == currentIndex,
                      item: items[index],
                      onTap: () => onSelected(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MainMenuButton extends StatelessWidget {
  const _MainMenuButton({
    required this.isSelected,
    required this.item,
    required this.onTap,
  });

  final bool isSelected;
  final _MainMenuItemData item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = isDark ? Colors.white : VentureColors.primaryDark;
    final inactiveColor = isDark
        ? Colors.white.withValues(alpha: .55)
        : theme.colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: isSelected
                  ? VentureColors.primary.withValues(alpha: isDark ? 1 : .15)
                  : Colors.transparent,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: VentureColors.primary.withValues(
                          alpha: isDark ? .45 : .18,
                        ),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  duration: const Duration(milliseconds: 180),
                  scale: isSelected ? 1.1 : 1,
                  child: Icon(
                    isSelected ? item.activeIcon : item.icon,
                    color: isSelected ? activeColor : inactiveColor,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  style: TextStyle(
                    fontSize: 11,
                    color: isSelected ? activeColor : inactiveColor,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    letterSpacing: 0,
                  ),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
