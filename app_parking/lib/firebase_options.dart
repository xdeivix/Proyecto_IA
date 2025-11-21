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
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDY7mJplI3ghguxdIJTbm4djMlNd0V_y-M',
    appId: '1:162731993901:web:60026422d65a285b3541a4',
    messagingSenderId: '162731993901',
    projectId: 'app-parking-scanner',
    authDomain: 'app-parking-scanner.firebaseapp.com',
    storageBucket: 'app-parking-scanner.firebasestorage.app',
    measurementId: 'G-NMXHX590FV',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAHClAH-OEK56sTxNjTKqttR94ZjDz2FT8',
    appId: '1:162731993901:android:dd39170f0e2d0c203541a4',
    messagingSenderId: '162731993901',
    projectId: 'app-parking-scanner',
    storageBucket: 'app-parking-scanner.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDeeWCpQ0ivLJbia2lOQr2Qkl8eO_y-nfs',
    appId: '1:162731993901:ios:97828af3b8047ee03541a4',
    messagingSenderId: '162731993901',
    projectId: 'app-parking-scanner',
    storageBucket: 'app-parking-scanner.firebasestorage.app',
    iosBundleId: 'com.example.appParking',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDeeWCpQ0ivLJbia2lOQr2Qkl8eO_y-nfs',
    appId: '1:162731993901:ios:97828af3b8047ee03541a4',
    messagingSenderId: '162731993901',
    projectId: 'app-parking-scanner',
    storageBucket: 'app-parking-scanner.firebasestorage.app',
    iosBundleId: 'com.example.appParking',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDY7mJplI3ghguxdIJTbm4djMlNd0V_y-M',
    appId: '1:162731993901:web:a1bf2a76484a3c2e3541a4',
    messagingSenderId: '162731993901',
    projectId: 'app-parking-scanner',
    authDomain: 'app-parking-scanner.firebaseapp.com',
    storageBucket: 'app-parking-scanner.firebasestorage.app',
    measurementId: 'G-771WS9H8KJ',
  );
}
