import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAaQCZiCZk_tV2ta5TrhwigezSLjFyB_V4',
    appId: '1:760926312425:web:53177432657e6e1084dd78', // ID générique basé sur votre projet
    messagingSenderId: '760926312425',
    projectId: 'health-app-ef8e7',
    authDomain: 'health-app-ef8e7.firebaseapp.com',
    storageBucket: 'health-app-ef8e7.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAaQCZiCZk_tV2ta5TrhwigezSLjFyB_V4',
    appId: '1:760926312425:android:fc174432657e6e1084dd78',
    messagingSenderId: '760926312425',
    projectId: 'health-app-ef8e7',
    storageBucket: 'health-app-ef8e7.firebasestorage.app',
  );
}
