import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'firebase_emulator_connector.dart';

abstract final class FirebaseRuntimeOptions {
  static const projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'demo-eureka',
  );

  static const _apiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: 'demo-api-key',
  );
  static const _fallbackAppId = String.fromEnvironment(
    'FIREBASE_APP_ID',
    defaultValue: '1:1234567890:web:eureka-emulator',
  );
  static const _webAppId = String.fromEnvironment(
    'FIREBASE_WEB_APP_ID',
    defaultValue: _fallbackAppId,
  );
  static const _androidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
    defaultValue: _fallbackAppId,
  );
  static const _iosAppId = String.fromEnvironment(
    'FIREBASE_IOS_APP_ID',
    defaultValue: _fallbackAppId,
  );
  static const _emulatorHostOverride = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
  );
  static const useEmulators = bool.fromEnvironment(
    'USE_FIREBASE_EMULATORS',
    defaultValue: true,
  );
  static const authEmulatorPort = 9099;
  static const firestoreEmulatorPort = 8081;
  static const _messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
    defaultValue: '1234567890',
  );
  static const _iosBundleId = String.fromEnvironment(
    'FIREBASE_IOS_BUNDLE_ID',
    defaultValue: 'com.eureka.fitness.eureka',
  );

  static String get emulatorHost {
    if (_emulatorHostOverride.isNotEmpty) return _emulatorHostOverride;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return '10.0.2.2';
    }
    return '127.0.0.1';
  }

  static FirebaseOptions get current => FirebaseOptions(
    apiKey: _apiKey,
    appId: kIsWeb
        ? _webAppId
        : switch (defaultTargetPlatform) {
            TargetPlatform.android => _androidAppId,
            TargetPlatform.iOS => _iosAppId,
            _ => _webAppId,
          },
    messagingSenderId: _messagingSenderId,
    projectId: projectId,
    authDomain: '$projectId.firebaseapp.com',
    iosBundleId: _iosBundleId,
  );

  static Future<void> connectToEmulators() async {
    if (!kDebugMode || !useEmulators) return;

    await FirebaseEmulatorConnector.connect(
      host: emulatorHost,
      authPort: authEmulatorPort,
      firestorePort: firestoreEmulatorPort,
    );
  }
}
