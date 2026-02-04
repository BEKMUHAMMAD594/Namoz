// lib/firebase_options.dart
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (Platform.isAndroid) {
      return android;
    } 
    if (Platform.isIOS) {
      return ios;
    }
    throw UnsupportedError(
      'This platform is not supported by Firebase',
    );
  }

  // Мушаххасоти Firebase барои Android
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBeyUtcoHSXTiFQwHcnItuMSKdK0rJkVyc',
    appId: '1:773255605978:android:2c64a83f854ac68cf07fe3',
    messagingSenderId: '773255605978', 
    projectId: 'yosin-3f788',
    storageBucket: 'yosin-3f788.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
  apiKey: 'AIzaSyDlXFBhYfPP6N67LtRXqJgDFbb5vsi9D7o',
  appId: '1:98956921654:ios:02de26aa727702b07f0197',
  messagingSenderId: '98956921654',
  projectId: 'new-books-f11ce',
  storageBucket: 'new-books-f11ce.firebasestorage.app',
  iosBundleId: 'com.bek.yosin',        // Bundle ID-и iOS
  iosClientId: '98956921654-xxxx.apps.googleusercontent.com', // Client ID аз plist (агар мавҷуд бошад)
);
}
