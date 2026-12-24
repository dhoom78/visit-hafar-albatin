// Flutter tab: saved favorite places for signed-in users.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_language.dart';
import '../../core/app_strings.dart';
import '../../core/url_actions.dart';
import '../../models/favorite_item.dart';
import '../../models/place.dart';
import '../../repositories/favorites_repository.dart';
import '../../repositories/places_repository.dart';
import '../../widgets/empty_state_card.dart';
import '../../widgets/favorite_reason_sheet.dart';
import '../../widgets/place_card.dart';
import '../../widgets/venture_ui.dart';

class FavoritesTab extends StatelessWidget {
  const FavoritesTab({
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
  Widget build(BuildContext context) {
    return VenturePageBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: user == null
                    ? ListView(
                        padding: const EdgeInsets.only(bottom: 120),
                        children: [
                          EmptyStateCard(
                            icon: Icons.favorite_border,
                            title: strings.favoritesAuthTitle,
                            subtitle: strings.favoritesAuthSubtitle,
                            action: FilledButton(
                              onPressed: onAuthRequired,
                              child: Text(strings.loginCta),
                            ),
                          ),
                        ],
                      )
                    : StreamBuilder<List<FavoriteItem>>(
                        stream: favoritesRepository.watchFavorites(user!.uid),
                        builder: (context, favoriteSnapshot) {
                          final favorites =
                              favoriteSnapshot.data ?? const <FavoriteItem>[];
                          final favoriteIds = favorites
                              .map((favorite) => favorite.placeId)
                              .toList();

                          if (favoriteIds.isEmpty) {
                            return ListView(
                              padding: const EdgeInsets.only(bottom: 120),
                              children: [
                                EmptyStateCard(
                                  icon: Icons.favorite_border,
                                  title: strings.favoritesEmptyTitle,
                                  subtitle: strings.favoritesEmptySubtitle,
                                ),
                              ],
                            );
                          }

                          return StreamBuilder<List<Place>>(
                            stream: placesRepository.watchPlaces(),
                            builder: (context, placesSnapshot) {
                              final places =
                                  placesSnapshot.data ?? const <Place>[];
                              final favoritePlaces = favorites
                                  .map((favorite) {
                                    Place? place;
                                    for (final candidate in places) {
                                      if (favorite.matchesPlace(candidate)) {
                                        place = candidate;
                                        break;
                                      }
                                    }
                                    place ??= favorite.toPlaceSnapshot();
                                    if (place == null) return null;
                                    return (favorite: favorite, place: place);
                                  })
                                  .whereType<
                                    ({FavoriteItem favorite, Place place})
                                  >()
                                  .toList();

                              if (favoritePlaces.isEmpty) {
                                return ListView(
                                  padding: const EdgeInsets.only(bottom: 120),
                                  children: [
                                    EmptyStateCard(
                                      icon: Icons.favorite_border,
                                      title: strings.favoritesEmptyTitle,
                                      subtitle: strings.favoritesEmptySubtitle,
                                    ),
                                  ],
                                );
                              }

                              return ListView.separated(
                                padding: const EdgeInsets.only(bottom: 120),
                                itemCount: favoritePlaces.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final item = favoritePlaces[index];
                                  final place = item.place;
                                  final favorite = item.favorite;
                                  return PlaceCard(
                                    place: place,
                                    language: language,
                                    mapButtonLabel: strings.mapButtonLabel,
                                    isFavorite: true,
                                    favoriteReason: favorite.reason,
                                    onEditFavoriteReason: () async {
                                      final updatedReason =
                                          await showFavoriteReasonSheet(
                                            context: context,
                                            language: language,
                                            place: place,
                                            initialReason: favorite.reason,
                                          );
                                      if (updatedReason == null) return;
                                      await favoritesRepository
                                          .updateFavoriteReason(
                                            uid: user!.uid,
                                            favoriteId: favorite.id,
                                            reason: updatedReason,
                                          );
                                    },
                                    onToggleFavorite: () {
                                      favoritesRepository.toggleFavorite(
                                        uid: user!.uid,
                                        place: place,
                                        isFavorite: true,
                                        additionalDocumentIds:
                                            favorite.lookupKeys,
                                      );
                                    },
                                    onOpenMap: place.googleMapsUrl == null
                                        ? null
                                        : () async {
                                            final didLaunch =
                                                await openExternalUrl(
                                                  place.googleMapsUrl!,
                                                );
                                            if (!context.mounted || didLaunch) {
                                              return;
                                            }
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  strings.actionFailedSnack,
                                                ),
                                              ),
                                            );
                                          },
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
