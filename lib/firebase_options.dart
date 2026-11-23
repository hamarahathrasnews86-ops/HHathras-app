// Firebase app options for Hamara Hathras (project hamarahathras-f63b0).
// These are client identifiers from Firebase Console app configuration, not
// service-account credentials. Keep server credentials on WordPress only.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
          'Firebase notifications are not configured for web.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'Firebase is not configured for ${defaultTargetPlatform.name}.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCJDcSkkYwl2l7wXdr1gZR6iHBoxbQSt6k',
    appId: '1:296406248198:android:a70347eaf39cb143b78c87',
    messagingSenderId: '296406248198',
    projectId: 'hamarahathras-f63b0',
    storageBucket: 'hamarahathras-f63b0.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBBuNgC68bumeaQzHwGZNGTifeFUylNZ9w',
    appId: '1:296406248198:ios:d01946c4cb5b3df9b78c87',
    messagingSenderId: '296406248198',
    projectId: 'hamarahathras-f63b0',
    storageBucket: 'hamarahathras-f63b0.firebasestorage.app',
    iosBundleId: 'hamarahathras.com',
  );
}
