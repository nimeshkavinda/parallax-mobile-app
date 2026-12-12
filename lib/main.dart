import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';
import 'core/config/config_error_app.dart';
import 'core/config/config_result.dart';
import 'core/errors/crash_handlers.dart';

/// Entry point. Run with
/// `flutter run --dart-define-from-file=config/dev.json`.
///
/// Installs the crash handlers first, so even a config failure is covered,
/// then starts the app or, if config keys are empty, the config error app.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  installCrashHandlers(isRelease: kReleaseMode);

  switch (AppConfig.fromEnvironment()) {
    case ConfigLoaded(:final config):
      runApp(ParallaxApp(config: config));
    case ConfigMissing(:final keys):
      runApp(ConfigErrorApp(missingKeys: keys));
  }
}
