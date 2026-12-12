import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'fallback_error_screen.dart';

/// Signature of the logger the crash handlers write to.
typedef CrashLogger = void Function(Object error, StackTrace? stack);

/// Installs the app-wide safety net for unexpected errors.
///
/// - `FlutterError.onError` logs framework errors (build, layout, paint).
/// - `PlatformDispatcher.instance.onError` logs uncaught async errors and
///   returns true, which marks them handled so the app keeps running.
/// - `ErrorWidget.builder` shows [FallbackErrorScreen] in release builds.
///   Debug builds keep Flutter's red screen, which helps while developing.
///
/// [isRelease] is a parameter rather than a read of `kReleaseMode`, so tests
/// can check the release branch. [log] defaults to [debugPrint].
void installCrashHandlers({required bool isRelease, CrashLogger? log}) {
  final logger = log ?? _debugLog;

  FlutterError.onError = (details) {
    logger(details.exception, details.stack);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    logger(error, stack);
    return true;
  };

  if (isRelease) {
    ErrorWidget.builder = (details) => const FallbackErrorScreen();
  }
}

void _debugLog(Object error, StackTrace? stack) {
  debugPrint('Unhandled error: $error');
  if (stack != null) debugPrint(stack.toString());
}
