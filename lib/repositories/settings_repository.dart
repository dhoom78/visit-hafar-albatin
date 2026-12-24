// Flutter data layer: public app settings from app_config/public.
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_settings.dart';

class SettingsRepository {
  SettingsRepository(FirebaseFirestore firestore)
    : _publicSettingsStream = firestore
          .collection('app_config')
          .doc('public')
          .snapshots()
          .map((snapshot) {
            return AppSettings.fromMap(snapshot.data());
          })
          .asBroadcastStream();

  final Stream<AppSettings> _publicSettingsStream;

  Stream<AppSettings> watchPublicSettings() => _publicSettingsStream;
}
