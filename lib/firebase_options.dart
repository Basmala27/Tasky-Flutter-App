// Firebase configuration file placeholder
// 
// This file needs to be generated using the Firebase CLI.
// 
// ## Setup Instructions:
// 
// 1. Install Firebase CLI:
//    ```
//    npm install -g firebase-tools
//    ```
// 
// 2. Install FlutterFire CLI:
//    ```
//    dart pub global activate flutterfire_cli
//    ```
// 
// 3. Login to Firebase:
//    ```
//    firebase login
//    ```
// 
// 4. Configure your app:
//    ```
//    flutterfire configure
//    ```
//    
//    This will:
//    - Create a Firebase project (or select existing)
//    - Register your app for each platform
//    - Generate this firebase_options.dart file
// 
// 5. The generated file will look like this:
// 
// ```dart
// import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
// 
// class DefaultFirebaseOptions {
//   static FirebaseOptions get currentPlatform {
//     // Platform-specific configuration
//   }
// }
// ```
// 
// ## Temporary Workaround:
// 
// Until Firebase is configured, the app will:
// - Skip Firebase initialization
// - Disable cloud sync features  
// - Work in offline-only mode
// 
// Authentication and cloud sync features will be available
// once Firebase is properly configured.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Placeholder Firebase options
/// Replace with actual configuration after running `flutterfire configure`
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Firebase has not been configured for web - '
        'you can run "flutterfire configure" to create firebase_options.dart',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        throw UnsupportedError(
          'Firebase has not been configured for Android - '
          'run "flutterfire configure" to create firebase_options.dart',
        );
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'Firebase has not been configured for iOS - '
          'run "flutterfire configure" to create firebase_options.dart',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'Firebase has not been configured for macOS - '
          'run "flutterfire configure" to create firebase_options.dart',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'Firebase has not been configured for Windows - '
          'run "flutterfire configure" to create firebase_options.dart',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Firebase has not been configured for Linux - '
          'run "flutterfire configure" to create firebase_options.dart',
        );
      default:
        throw UnsupportedError(
          'Firebase is not supported for this platform - '
          'run "flutterfire configure" to create firebase_options.dart',
        );
    }
  }
}
