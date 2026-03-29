// ⚠️  PLACEHOLDER — replace after running:
//   flutterfire configure --project=pathik-beta --out=lib/firebase_options_beta.dart
//
// Make sure your BETA Firebase project is named e.g. "pathik-beta" in the console.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptionsBeta {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptionsBeta are not configured for this platform.',
        );
    }
  }

  // ── Replace the placeholder values below with your BETA project config ──

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'BETA_WEB_API_KEY',
    appId: 'BETA_WEB_APP_ID',
    messagingSenderId: 'BETA_SENDER_ID',
    projectId: 'pathik-beta',
    authDomain: 'pathik-beta.firebaseapp.com',
    storageBucket: 'pathik-beta.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'BETA_ANDROID_API_KEY',
    appId: 'BETA_ANDROID_APP_ID',
    messagingSenderId: 'BETA_SENDER_ID',
    projectId: 'pathik-beta',
    storageBucket: 'pathik-beta.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'BETA_IOS_API_KEY',
    appId: 'BETA_IOS_APP_ID',
    messagingSenderId: 'BETA_SENDER_ID',
    projectId: 'pathik-beta',
    storageBucket: 'pathik-beta.appspot.com',
    iosBundleId: 'com.pathik.app.beta',
  );
}
