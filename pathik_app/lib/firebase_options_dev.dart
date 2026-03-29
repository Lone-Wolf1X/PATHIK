// ⚠️  PLACEHOLDER — replace after running:
//   flutterfire configure --project=pathik-dev --out=lib/firebase_options_dev.dart
//
// Make sure your DEV Firebase project is named e.g. "pathik-dev" in the console.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptionsDev {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptionsDev are not configured for this platform.',
        );
    }
  }

  // ── Replace the placeholder values below with your DEV project config ──

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'DEV_WEB_API_KEY',
    appId: 'DEV_WEB_APP_ID',
    messagingSenderId: 'DEV_SENDER_ID',
    projectId: 'pathik-dev',
    authDomain: 'pathik-dev.firebaseapp.com',
    storageBucket: 'pathik-dev.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'DEV_ANDROID_API_KEY',
    appId: 'DEV_ANDROID_APP_ID',
    messagingSenderId: 'DEV_SENDER_ID',
    projectId: 'pathik-dev',
    storageBucket: 'pathik-dev.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'DEV_IOS_API_KEY',
    appId: 'DEV_IOS_APP_ID',
    messagingSenderId: 'DEV_SENDER_ID',
    projectId: 'pathik-dev',
    storageBucket: 'pathik-dev.appspot.com',
    iosBundleId: 'com.pathik.app.dev',
  );
}
