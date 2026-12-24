// Flutter tab: category browsing, place sorting, and favorite actions.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_language.dart';
import '../../core/app_strings.dart';
import '../../core/place_visuals.dart';
import '../../core/url_actions.dart';
import '../../models/category.dart';
import '../../models/favorite_item.dart';
import '../../models/place.dart';
import '../../repositories/favorites_repository.dart';
import '../../repositories/places_repository.dart';
import '../../widgets/empty_state_card.dart';
import '../../widgets/favorite_reason_sheet.dart';
import '../../widgets/place_card.dart';
import '../../widgets/venture_ui.dart';

class ExploreTab extends StatefulWidget {
  const ExploreTab({
    super.key,
    required this.language,
    required this.strings,
    required this.user,
    required this.placesRepository,
    required this.favoritesRepository,
    required this.onAuthRequired,
  });

  final AppLanguage language;
  final AppStrings strings;
  final User? user;
  final PlacesRepository placesRepository;
  final FavoritesRepository favoritesRepository;
  final VoidCallback onAuthRequired;

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  String? _selectedCategoryId;
  _ExploreSort? _selectedSort = _ExploreSort.recommended;
  late final Stream<List<Category>> _categoriesStream = widget.placesRepository
      .watchCategories();
  late final Stream<List<Place>> _placesStream = widget.placesRepository
      .watchPlaces();

  @override
  Widget build(BuildContext context) {
    return VenturePageBackground(
      child: SafeArea(
        child: StreamBuilder<List<Category>>(
          stream: _categoriesStream,
          builder: (context, categorySnapshot) {
            final categories = categorySnapshot.data ?? const <Category>[];
            final selectedCategory = _selectedCategory(categories);

            if (_selectedCategoryId != null && selectedCategory == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _selectedCategoryId = null;
                  });
                }
              });
            }

            return StreamBuilder<List<Place>>(
              stream: _placesStream,
              builder: (context, placesSnapshot) {
                final places = placesSnapshot.data ?? const <Place>[];
                final placeCounts = _placeCountsByCategory(places);
                final categoryPlaces = selectedCategory == null
                    ? const <Place>[]
                    : places
                          .where(
                            (place) => place.categoryId == selectedCategory.id,
                          )
                          .toList();
                final sortedCategoryPlaces = _sortPlaces(categoryPlaces);

                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    children: [
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: selectedCategory == null
                              ? _buildCategories(
                                  context,
                                  categories,
                                  placeCounts,
                                )
                              : _buildPlaces(
                                  context,
                                  selectedCategory,
                                  sortedCategoryPlaces,
                                ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCategories(
    BuildContext context,
    List<Category> categories,
    Map<String, int> placeCounts,
  ) {
    if (categories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: EmptyStateCard(
          icon: Icons.explore_outlined,
          title: widget.strings.exploreEmptyTitle,
          subtitle: widget.strings.exploreEmptySubtitle,
        ),
      );
    }

    return GridView.builder(
      key: const ValueKey('explore-categories'),
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 120),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: .88,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return _ExploreCategoryBlock(
          category: category,
          language: widget.language,
          placeCount: placeCounts[category.id] ?? 0,
          onTap: () {
            setState(() {
              _selectedCategoryId = category.id;
              _selectedSort = _ExploreSort.recommended;
            });
          },
        );
      },
    );
  }

  Widget _buildPlaces(
    BuildContext context,
    Category selectedCategory,
    List<Place> places,
  ) {
    if (places.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 120),
        child: EmptyStateCard(
          icon: Icons.place_outlined,
          title: widget.strings.searchEmptyTitle,
          subtitle: widget.strings.exploreEmptySubtitle,
        ),
      );
    }

    final user = widget.user;
    if (user == null) {
      return _PlacesList(
        category: selectedCategory,
        places: places,
        favorites: const <FavoriteItem>[],
        language: widget.language,
        strings: widget.strings,
        selectedSort: _currentSort,
        onSortChanged: _handleSortChanged,
        onBack: _handleBackToCategories,
        onFavoriteToggle: _toggleFavorite,
      );
    }

    return StreamBuilder<List<FavoriteItem>>(
      stream: widget.favoritesRepository.watchFavorites(user.uid),
      builder: (context, snapshot) {
        final favorites = snapshot.data ?? const <FavoriteItem>[];
        return _PlacesList(
          category: selectedCategory,
          places: places,
          favorites: favorites,
          language: widget.language,
          strings: widget.strings,
          selectedSort: _currentSort,
          onSortChanged: _handleSortChanged,
          onBack: _handleBackToCategories,
          onFavoriteToggle: _toggleFavorite,
        );
      },
    );
  }

  Future<void> _toggleFavorite(
    BuildContext context,
    Place place,
    bool isFavorite,
    Iterable<String> additionalFavoriteIds,
  ) async {
    final user = widget.user;
    if (user == null) {
      widget.onAuthRequired();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(widget.strings.authRequiredSnack)));
      return;
    }

    if (!mounted || !context.mounted) return;
    String reason = '';

    if (!isFavorite) {
      final submittedReason = await showFavoriteReasonSheet(
        context: context,
        language: widget.language,
        place: place,
      );
      if (submittedReason == null) return;
      reason = submittedReason;
    }

    await widget.favoritesRepository.toggleFavorite(
      uid: user.uid,
      place: place,
      isFavorite: isFavorite,
      reason: reason,
      additionalDocumentIds: additionalFavoriteIds,
    );
  }

  Category? _selectedCategory(List<Category> categories) {
    for (final category in categories) {
      if (category.id == _selectedCategoryId) return category;
    }
    return null;
  }

  Map<String, int> _placeCountsByCategory(List<Place> places) {
    final counts = <String, int>{};
    for (final place in places) {
      counts.update(place.categoryId, (count) => count + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  void _handleBackToCategories() {
    setState(() {
      _selectedCategoryId = null;
    });
  }

  void _handleSortChanged(_ExploreSort sort) {
    setState(() {
      _selectedSort = sort;
    });
  }

  List<Place> _sortPlaces(List<Place> places) {
    final sorted = List<Place>.of(places);

    int compareBySortOrder(Place a, Place b) {
      final sortOrderCompare = a.sortOrder.compareTo(b.sortOrder);
      if (sortOrderCompare != 0) return sortOrderCompare;
      return a.name(widget.language).compareTo(b.name(widget.language));
    }

    switch (_currentSort) {
      case _ExploreSort.recommended:
        sorted.sort(compareBySortOrder);
        break;
      case _ExploreSort.highestRated:
        sorted.sort((a, b) {
          final ratingCompare = (b.rating ?? -1).compareTo(a.rating ?? -1);
          if (ratingCompare != 0) return ratingCompare;
          final reviewsCompare = (b.userRatingsTotal ?? -1).compareTo(
            a.userRatingsTotal ?? -1,
          );
          if (reviewsCompare != 0) return reviewsCompare;
          return compareBySortOrder(a, b);
        });
        break;
      case _ExploreSort.mostReviewed:
        sorted.sort((a, b) {
          final reviewsCompare = (b.userRatingsTotal ?? -1).compareTo(
            a.userRatingsTotal ?? -1,
          );
          if (reviewsCompare != 0) return reviewsCompare;
          final ratingCompare = (b.rating ?? -1).compareTo(a.rating ?? -1);
          if (ratingCompare != 0) return ratingCompare;
          return compareBySortOrder(a, b);
        });
        break;
    }

    return sorted;
  }

  _ExploreSort get _currentSort => _selectedSort ?? _ExploreSort.recommended;
}

enum _ExploreSort { recommended, highestRated, mostReviewed }

String _categoryName(Category category, AppLanguage language) {
  if (language == AppLanguage.en) {
    switch (category.id) {
      case 'entertainment':
        return 'Entertainment';
      case 'heritage':
        return 'Heritage';
    }
  }

  return category.name(language);
}

class _PlacesList extends StatelessWidget {
  const _PlacesList({
    required this.category,
    required this.places,
    required this.favorites,
    required this.language,
    required this.strings,
    required this.selectedSort,
    required this.onSortChanged,
    required this.onBack,
    required this.onFavoriteToggle,
  });

  final Category category;
  final List<Place> places;
  final List<FavoriteItem> favorites;
  final AppLanguage language;
  final AppStrings strings;
  final _ExploreSort selectedSort;
  final ValueChanged<_ExploreSort> onSortChanged;
  final VoidCallback onBack;
  final Future<void> Function(
    BuildContext context,
    Place place,
    bool isFavorite,
    Iterable<String> additionalFavoriteIds,
  )
  onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      key: ValueKey('places-${category.id}'),
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 120),
      itemCount: places.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _CategoryHeader(
            category: category,
            language: language,
            placeCount: places.length,
            selectedSort: selectedSort,
            onSortChanged: onSortChanged,
            onBack: onBack,
          );
        }

        final place = places[index - 1];
        final matchingFavorites = favorites
            .where((favorite) => favorite.matchesPlace(place))
            .toList(growable: false);
        final isFavorite = matchingFavorites.isNotEmpty;
        return PlaceCard(
          place: place,
          language: language,
          mapButtonLabel: strings.mapButtonLabel,
          isFavorite: isFavorite,
          onToggleFavorite: () => onFavoriteToggle(
            context,
            place,
            isFavorite,
            matchingFavorites.expand((favorite) => favorite.lookupKeys),
          ),
          onOpenMap: place.googleMapsUrl == null
              ? null
              : () async {
                  final didLaunch = await openExternalUrl(place.googleMapsUrl!);
                  if (!context.mounted || didLaunch) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(strings.actionFailedSnack)),
                  );
                },
        );
      },
    );
  }
}

class _ExploreCategoryBlock extends StatelessWidget {
  const _ExploreCategoryBlock({
    required this.category,
    required this.language,
    required this.placeCount,
    required this.onTap,
  });

  final Category category;
  final AppLanguage language;
  final int placeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = categoryGradient(category);
    final categoryName = _categoryName(category, language);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: colors.last.withValues(alpha: .32),
                blurRadius: 22,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -18,
                top: -14,
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .08),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                left: 18,
                bottom: -22,
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .08),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .18),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            categoryIconForKey(category.iconKey),
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const Spacer(),
                        _CountBadge(count: placeCount, language: language),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      categoryName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      category.description(language),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: .82),
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({
    required this.category,
    required this.language,
    required this.placeCount,
    required this.selectedSort,
    required this.onSortChanged,
    required this.onBack,
  });

  final Category category;
  final AppLanguage language;
  final int placeCount;
  final _ExploreSort selectedSort;
  final ValueChanged<_ExploreSort> onSortChanged;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = categoryGradient(category);
    final categoryName = _categoryName(category, language);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: onBack,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: .16),
                  foregroundColor: Colors.white,
                ),
                icon: const BackButtonIcon(),
              ),
              const Spacer(),
              _CountBadge(count: placeCount, language: language),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            categoryName,
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  categoryIconForKey(category.iconKey),
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category.description(language),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: .88),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SortChip(
                label: language.pick('الافتراضي', 'Recommended'),
                isSelected: selectedSort == _ExploreSort.recommended,
                onTap: () => onSortChanged(_ExploreSort.recommended),
              ),
              _SortChip(
                label: language.pick('الأعلى تقييمًا', 'Top Rated'),
                isSelected: selectedSort == _ExploreSort.highestRated,
                onTap: () => onSortChanged(_ExploreSort.highestRated),
              ),
              _SortChip(
                label: language.pick('الأكثر تقييمات', 'Most Reviewed'),
                isSelected: selectedSort == _ExploreSort.mostReviewed,
                onTap: () => onSortChanged(_ExploreSort.mostReviewed),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.language});

  final int count;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final label = language == AppLanguage.ar ? '$count مكان' : '$count places';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: .22)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.white
                : Colors.white.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isSelected
                  ? Colors.white
                  : Colors.white.withValues(alpha: .22),
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: isSelected ? Colors.black87 : Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
