import 'package:firebase_core/firebase_core.dart';

/// Shape of the `lib/firebase_options.dart` file that `flutterfire configure`
/// writes. The app does not import it: it reads the native config files the
/// same command writes, so a clone without Firebase config still compiles.
abstract final class DefaultFirebaseOptions {
  /// Android placeholders.
  static const android = FirebaseOptions(
    apiKey: 'ANDROID_API_KEY',
    appId: 'ANDROID_APP_ID',
    messagingSenderId: 'SENDER_ID',
    projectId: 'PROJECT_ID',
    storageBucket: 'STORAGE_BUCKET',
  );

  /// iOS placeholders.
  static const ios = FirebaseOptions(
    apiKey: 'IOS_API_KEY',
    appId: 'IOS_APP_ID',
    messagingSenderId: 'SENDER_ID',
    projectId: 'PROJECT_ID',
    storageBucket: 'STORAGE_BUCKET',
    iosBundleId: 'IOS_BUNDLE_ID',
  );
}
