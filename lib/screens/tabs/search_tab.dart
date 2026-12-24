// Flutter tab: place search, suggestions, and recent searches.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_language.dart';
import '../../core/app_strings.dart';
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

class SearchTab extends StatefulWidget {
  const SearchTab({
    super.key,
    required this.language,
    required this.strings,
    required this.user,
    required this.placesRepository,
    required this.favoritesRepository,
    required this.recentSearches,
    required this.onRecentSearchAdded,
    required this.onAuthRequired,
  });

  final AppLanguage language;
  final AppStrings strings;
  final User? user;
  final PlacesRepository placesRepository;
  final FavoritesRepository favoritesRepository;
  final List<String> recentSearches;
  final ValueChanged<String> onRecentSearchAdded;
  final VoidCallback onAuthRequired;

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';
  late final Stream<List<Category>> _categoriesStream = widget.placesRepository
      .watchCategories();
  late final Stream<List<Place>> _placesStream = widget.placesRepository
      .watchPlaces();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VenturePageBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: StreamBuilder<List<Category>>(
            stream: _categoriesStream,
            builder: (context, categorySnapshot) {
              final categories = categorySnapshot.data ?? const <Category>[];
              return StreamBuilder<List<Place>>(
                stream: _placesStream,
                builder: (context, placesSnapshot) {
                  final places = placesSnapshot.data ?? const <Place>[];
                  final results = _filterPlaces(
                    query: _query,
                    places: places,
                    categories: categories,
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _controller,
                        onChanged: (value) {
                          final trimmedValue = value.trim();
                          if (trimmedValue == _query) return;
                          setState(() {
                            _query = trimmedValue;
                          });
                        },
                        onSubmitted: (value) => _commitSearch(value),
                        decoration: InputDecoration(
                          hintText: widget.strings.searchHint,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  onPressed: () {
                                    _controller.clear();
                                    setState(() {
                                      _query = '';
                                    });
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: _query.isEmpty
                              ? _SearchDiscoveryView(
                                  key: const ValueKey('search-discovery'),
                                  language: widget.language,
                                  strings: widget.strings,
                                  categories: categories,
                                  recentSearches: widget.recentSearches,
                                  onSuggestionSelected: (value) {
                                    _controller.text = value;
                                    setState(() {
                                      _query = value;
                                    });
                                    _commitSearch(value);
                                  },
                                )
                              : results.isEmpty
                              ? EmptyStateCard(
                                  key: const ValueKey('search-empty'),
                                  icon: Icons.search_off_outlined,
                                  title: widget.strings.searchEmptyTitle,
                                  subtitle: widget.strings.searchEmptySubtitle,
                                )
                              : _SearchResultsList(
                                  key: const ValueKey('search-results'),
                                  language: widget.language,
                                  strings: widget.strings,
                                  user: widget.user,
                                  places: results,
                                  favoritesRepository:
                                      widget.favoritesRepository,
                                  onAuthRequired: widget.onAuthRequired,
                                ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  List<Place> _filterPlaces({
    required String query,
    required List<Place> places,
    required List<Category> categories,
  }) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const <Place>[];

    final categoriesById = {
      for (final category in categories) category.id: category,
    };

    return places.where((place) {
      final category = categoriesById[place.categoryId];
      final haystack = [
        place.name(widget.language),
        place.summary(widget.language),
        place.tag(widget.language) ?? '',
        category?.name(widget.language) ?? '',
      ].join(' ').toLowerCase();

      return haystack.contains(normalized);
    }).toList();
  }

  void _commitSearch(String query) {
    final value = query.trim();
    if (value.isEmpty) return;
    widget.onRecentSearchAdded(value);
  }
}

class _SearchResultsList extends StatelessWidget {
  const _SearchResultsList({
    super.key,
    required this.language,
    required this.strings,
    required this.user,
    required this.places,
    required this.favoritesRepository,
    required this.onAuthRequired,
  });

  final AppLanguage language;
  final AppStrings strings;
  final User? user;
  final List<Place> places;
  final FavoritesRepository favoritesRepository;
  final VoidCallback onAuthRequired;

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return _ResultListView(
        language: language,
        strings: strings,
        favorites: const <FavoriteItem>[],
        places: places,
        onFavoriteToggle:
            (
              Place place,
              bool isFavorite,
              Iterable<String> additionalFavoriteIds,
            ) async {
              onAuthRequired();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings.authRequiredSnack)),
              );
            },
      );
    }

    return StreamBuilder<List<FavoriteItem>>(
      stream: favoritesRepository.watchFavorites(user!.uid),
      builder: (context, snapshot) {
        final favorites = snapshot.data ?? const <FavoriteItem>[];
        return _ResultListView(
          language: language,
          strings: strings,
          favorites: favorites,
          places: places,
          onFavoriteToggle: (place, isFavorite, additionalFavoriteIds) async {
            String reason = '';

            if (!isFavorite) {
              final submittedReason = await showFavoriteReasonSheet(
                context: context,
                language: language,
                place: place,
              );
              if (submittedReason == null) return;
              reason = submittedReason;
            }

            await favoritesRepository.toggleFavorite(
              uid: user!.uid,
              place: place,
              isFavorite: isFavorite,
              reason: reason,
              additionalDocumentIds: additionalFavoriteIds,
            );
          },
        );
      },
    );
  }
}

class _SearchDiscoveryView extends StatelessWidget {
  const _SearchDiscoveryView({
    super.key,
    required this.language,
    required this.strings,
    required this.categories,
    required this.recentSearches,
    required this.onSuggestionSelected,
  });

  final AppLanguage language;
  final AppStrings strings;
  final List<Category> categories;
  final List<String> recentSearches;
  final ValueChanged<String> onSuggestionSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        VenturePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.searchSuggestionsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              if (categories.isEmpty)
                EmptyStateCard(
                  icon: Icons.search_off_outlined,
                  title: strings.searchEmptyTitle,
                  subtitle: strings.exploreEmptySubtitle,
                )
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: categories
                      .take(6)
                      .map(
                        (category) => ActionChip(
                          avatar: const Icon(
                            Icons.auto_awesome_rounded,
                            size: 18,
                          ),
                          label: Text(category.name(language)),
                          onPressed: () =>
                              onSuggestionSelected(category.name(language)),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        VenturePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.searchRecentTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              if (recentSearches.isEmpty)
                EmptyStateCard(
                  icon: Icons.history_toggle_off,
                  title: strings.searchEmptyTitle,
                  subtitle: strings.searchEmptySubtitle,
                )
              else
                ...List.generate(recentSearches.length, (index) {
                  final recent = recentSearches[index];
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index == recentSearches.length - 1 ? 0 : 10,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => onSuggestionSelected(recent),
                        child: Ink(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: theme.colorScheme.primary.withValues(
                              alpha: .06,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.history_rounded,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(recent)),
                              Icon(
                                Icons.north_west_rounded,
                                size: 18,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResultListView extends StatelessWidget {
  const _ResultListView({
    required this.language,
    required this.strings,
    required this.favorites,
    required this.places,
    required this.onFavoriteToggle,
  });

  final AppLanguage language;
  final AppStrings strings;
  final List<FavoriteItem> favorites;
  final List<Place> places;
  final Future<void> Function(
    Place place,
    bool isFavorite,
    Iterable<String> additionalFavoriteIds,
  )
  onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: places.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final place = places[index];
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
