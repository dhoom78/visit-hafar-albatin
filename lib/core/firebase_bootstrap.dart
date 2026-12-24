// Flutter backend setup: Firebase initialization and startup diagnostics.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseBootstrapResult {
  const FirebaseBootstrapResult._({required this.isReady, this.errorMessage});

  const FirebaseBootstrapResult.ready() : this._(isReady: true);

  const FirebaseBootstrapResult.failure(String message)
    : this._(isReady: false, errorMessage: message);

  final bool isReady;
  final String? errorMessage;
}

class FirebaseBootstrap {
  static Future<FirebaseBootstrapResult> initialize() async {
    try {
      final options = _FirebaseRuntimeOptions.fromEnvironment();
      if (options != null) {
        await Firebase.initializeApp(options: options);
      } else {
        await Firebase.initializeApp();
      }
      return const FirebaseBootstrapResult.ready();
    } on FirebaseException catch (error) {
      return FirebaseBootstrapResult.failure(
        _FirebaseBootstrapDiagnostics.describe(error),
      );
    } catch (error) {
      return FirebaseBootstrapResult.failure(error.toString());
    }
  }
}

class _FirebaseRuntimeOptions {
  static FirebaseOptions? fromEnvironment() {
    if (kIsWeb) {
      return _webOptions();
    }

    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => _nativeOptions(
        apiKeyKey: 'FIREBASE_IOS_API_KEY',
        appIdKey: 'FIREBASE_IOS_APP_ID',
        messagingSenderIdKey: 'FIREBASE_IOS_MESSAGING_SENDER_ID',
        projectIdKey: 'FIREBASE_IOS_PROJECT_ID',
        storageBucketKey: 'FIREBASE_IOS_STORAGE_BUCKET',
        bundleIdKey: 'FIREBASE_IOS_BUNDLE_ID',
      ),
      TargetPlatform.android => _nativeOptions(
        apiKeyKey: 'FIREBASE_ANDROID_API_KEY',
        appIdKey: 'FIREBASE_ANDROID_APP_ID',
        messagingSenderIdKey: 'FIREBASE_ANDROID_MESSAGING_SENDER_ID',
        projectIdKey: 'FIREBASE_ANDROID_PROJECT_ID',
        storageBucketKey: 'FIREBASE_ANDROID_STORAGE_BUCKET',
      ),
      TargetPlatform.macOS => _nativeOptions(
        apiKeyKey: 'FIREBASE_MACOS_API_KEY',
        appIdKey: 'FIREBASE_MACOS_APP_ID',
        messagingSenderIdKey: 'FIREBASE_MACOS_MESSAGING_SENDER_ID',
        projectIdKey: 'FIREBASE_MACOS_PROJECT_ID',
        storageBucketKey: 'FIREBASE_MACOS_STORAGE_BUCKET',
        bundleIdKey: 'FIREBASE_MACOS_BUNDLE_ID',
      ),
      _ => null,
    };
  }

  static FirebaseOptions _webOptions() {
    const apiKey = String.fromEnvironment('FIREBASE_WEB_API_KEY');
    const appId = String.fromEnvironment('FIREBASE_WEB_APP_ID');
    const messagingSenderId = String.fromEnvironment(
      'FIREBASE_WEB_MESSAGING_SENDER_ID',
    );
    const projectId = String.fromEnvironment('FIREBASE_WEB_PROJECT_ID');

    if (apiKey.isEmpty ||
        appId.isEmpty ||
        messagingSenderId.isEmpty ||
        projectId.isEmpty) {
      throw StateError('Missing Firebase web configuration. See README.md.');
    }

    return const FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      authDomain: String.fromEnvironment('FIREBASE_WEB_AUTH_DOMAIN'),
      storageBucket: String.fromEnvironment('FIREBASE_WEB_STORAGE_BUCKET'),
      measurementId: String.fromEnvironment('FIREBASE_WEB_MEASUREMENT_ID'),
      iosBundleId: String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID'),
    );
  }

  static FirebaseOptions? _nativeOptions({
    required String apiKeyKey,
    required String appIdKey,
    required String messagingSenderIdKey,
    required String projectIdKey,
    String? storageBucketKey,
    String? bundleIdKey,
  }) {
    final apiKey = String.fromEnvironment(apiKeyKey);
    final appId = String.fromEnvironment(appIdKey);
    final messagingSenderId = String.fromEnvironment(messagingSenderIdKey);
    final projectId = String.fromEnvironment(projectIdKey);

    if (apiKey.isEmpty ||
        appId.isEmpty ||
        messagingSenderId.isEmpty ||
        projectId.isEmpty) {
      return null;
    }

    final storageBucket = storageBucketKey == null
        ? ''
        : String.fromEnvironment(storageBucketKey);
    final bundleId = bundleIdKey == null
        ? ''
        : String.fromEnvironment(bundleIdKey);

    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: storageBucket.isEmpty ? null : storageBucket,
      iosBundleId: bundleId.isEmpty ? null : bundleId,
    );
  }
}

class _FirebaseBootstrapDiagnostics {
  static String describe(FirebaseException error) {
    final details = '${error.code} ${error.message ?? ''}'.toLowerCase();

    if (_isMissingNativeConfiguration(details)) {
      return switch (defaultTargetPlatform) {
        TargetPlatform.iOS => _iosMissingConfigurationMessage(error),
        TargetPlatform.macOS => _macosMissingConfigurationMessage(error),
        TargetPlatform.android => _androidMissingConfigurationMessage(error),
        _ => error.message ?? error.code,
      };
    }

    return error.message ?? error.code;
  }

  static bool _isMissingNativeConfiguration(String details) {
    return details.contains('not been correctly initialized') ||
        details.contains('default app has not yet been configured') ||
        details.contains('could not locate configuration file') ||
        details.contains('no app has been configured') ||
        details.contains('failed to get firebaseoptions');
  }

  static String _iosMissingConfigurationMessage(FirebaseException error) {
    final original = error.message ?? error.code;
    return 'Firebase is not configured for iOS.\n'
        'Add GoogleService-Info.plist to ios/Runner and make sure it is included in the Runner target, '
        'or run flutterfire configure for the iOS app (bundle id: com.dhoom.visithafaralbatin).\n\n'
        'Original error: $original';
  }

  static String _macosMissingConfigurationMessage(FirebaseException error) {
    final original = error.message ?? error.code;
    return 'Firebase is not configured for macOS.\n'
        'Add GoogleService-Info.plist to macos/Runner or provide the macOS Firebase options via --dart-define.\n\n'
        'Original error: $original';
  }

  static String _androidMissingConfigurationMessage(FirebaseException error) {
    final original = error.message ?? error.code;
    return 'Firebase is not configured for Android.\n'
        'Add google-services.json to android/app or provide the Android Firebase options via --dart-define.\n\n'
        'Original error: $original';
  }
}
