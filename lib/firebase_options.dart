// File generated manually from Firebase CLI sdkconfig for heartlink-7cd97.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for this platform - '
          'run `flutterfire configure` to generate options for mobile/desktop.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD9EiEJJzNVS13FZDWigspG8Km67g77nCc',
    appId: '1:820978496033:web:94eddd01c0d808f640a960',
    messagingSenderId: '820978496033',
    projectId: 'heartlink-7cd97',
    authDomain: 'heartlink-7cd97.firebaseapp.com',
    storageBucket: 'heartlink-7cd97.firebasestorage.app',
  );
}
