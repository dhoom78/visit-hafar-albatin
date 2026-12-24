// Flutter services: shared repository container for app screens.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_repository.dart';
import 'favorites_repository.dart';
import 'places_repository.dart';
import 'settings_repository.dart';

class AppServices {
  const AppServices({
    required this.authRepository,
    required this.placesRepository,
    required this.favoritesRepository,
    required this.settingsRepository,
  });

  final AuthRepository authRepository;
  final PlacesRepository placesRepository;
  final FavoritesRepository favoritesRepository;
  final SettingsRepository settingsRepository;

  factory AppServices.live() {
    final firestore = FirebaseFirestore.instance;
    final auth = FirebaseAuth.instance;

    return AppServices(
      authRepository: AuthRepository(auth: auth, firestore: firestore),
      placesRepository: PlacesRepository(firestore),
      favoritesRepository: FavoritesRepository(firestore),
      settingsRepository: SettingsRepository(firestore),
    );
  }
}
