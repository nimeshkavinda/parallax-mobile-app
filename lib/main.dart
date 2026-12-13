import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';
import 'core/config/config_error_app.dart';
import 'core/config/config_result.dart';
import 'core/errors/crash_handlers.dart';
import 'core/local_store.dart';
import 'core/push/status_update.dart';
import 'features/notifications/data/notifications_repository.dart';

/// Android may start a separate Flutter engine before the app opens.
@pragma('vm:entry-point')
Future<void> saveBackgroundUpdate(RemoteMessage message) async {
  final update = StatusUpdate.fromMessage(message);
  if (update == null) return;
  await const NotificationsRepository(LocalStore()).save(update);
}

/// Entry point. Run with
/// `flutter run --dart-define-from-file=config/dev.json`.
///
/// Installs the crash handlers first, so even a config failure is covered,
/// then starts the app or, if config is invalid, the config error app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installCrashHandlers(isRelease: kReleaseMode);

  switch (AppConfig.fromEnvironment()) {
    case ConfigLoaded(:final config):
      try {
        // Native configuration keeps local builds independent of generated Dart files.
        await Firebase.initializeApp();
        FirebaseMessaging.onBackgroundMessage(saveBackgroundUpdate);
      } catch (_) {
        debugPrint(
          'Firebase initialization failed. Check the native configuration.',
        );
      }
      runApp(ParallaxApp(config: config));
    case ConfigMissing(:final keys):
      runApp(ConfigErrorApp(missingKeys: keys));
  }
}
