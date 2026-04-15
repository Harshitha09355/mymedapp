import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDtniTipxkW61dXC_VCRIDSBef__Suz-DI',
    appId: '1:738343680374:web:mymedapp',
    messagingSenderId: '738343680374',
    projectId: 'mymedapp-d9486',
    storageBucket: 'mymedapp-d9486.firebasestorage.app',
    authDomain: 'mymedapp-d9486.firebaseapp.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDtniTipxkW61dXC_VCRIDSBef__Suz-DI',
    appId: '1:738343680374:android:580c56b28cc91958062257',
    messagingSenderId: '738343680374',
    projectId: 'mymedapp-d9486',
    storageBucket: 'mymedapp-d9486.firebasestorage.app',
  );
}