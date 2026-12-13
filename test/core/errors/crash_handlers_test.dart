import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/errors/crash_handlers.dart';
import 'package:parallax_mobile_app/core/errors/fallback_error_screen.dart';

class _Throws extends StatelessWidget {
  const _Throws();

  @override
  Widget build(BuildContext context) => throw StateError('boom');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late void Function(FlutterErrorDetails)? originalFlutterOnError;
  late ErrorCallback? originalPlatformOnError;
  late ErrorWidgetBuilder originalErrorWidgetBuilder;

  setUp(() {
    originalFlutterOnError = FlutterError.onError;
    originalPlatformOnError = PlatformDispatcher.instance.onError;
    originalErrorWidgetBuilder = ErrorWidget.builder;
  });

  tearDown(() {
    FlutterError.onError = originalFlutterOnError;
    PlatformDispatcher.instance.onError = originalPlatformOnError;
    ErrorWidget.builder = originalErrorWidgetBuilder;
  });

  group('installCrashHandlers', () {
    test('FlutterError.onError logs the error', () {
      final logged = <Object>[];
      installCrashHandlers(isRelease: true, log: (e, _) => logged.add(e));

      FlutterError.onError!(FlutterErrorDetails(exception: 'framework'));

      expect(logged, ['framework']);
    });

    test('the async handler logs and returns true', () {
      final logged = <Object>[];
      installCrashHandlers(isRelease: true, log: (e, _) => logged.add(e));

      final handled = PlatformDispatcher.instance.onError!(
        'async',
        StackTrace.current,
      );

      expect(handled, isTrue);
      expect(logged, ['async']);
    });

    test('release builder returns the fallback screen', () {
      installCrashHandlers(isRelease: true, log: (_, _) {});

      final widget = ErrorWidget.builder(
        FlutterErrorDetails(exception: 'build'),
      );

      expect(widget, isA<FallbackErrorScreen>());
    });

    test('debug keeps the default error widget builder', () {
      final before = ErrorWidget.builder;
      installCrashHandlers(isRelease: false, log: (_, _) {});

      expect(ErrorWidget.builder, same(before));
    });
  });

  testWidgets('a widget that throws in build shows the fallback in release', (
    tester,
  ) async {
    final originalOnError = FlutterError.onError;
    final originalBuilder = ErrorWidget.builder;
    final originalPlatformOnError = PlatformDispatcher.instance.onError;
    final logged = <Object>[];
    installCrashHandlers(isRelease: true, log: (e, _) => logged.add(e));

    await tester.pumpWidget(const _Throws());

    // Restore before the test ends: the test binding checks that
    // FlutterError.onError is back to its own handler.
    FlutterError.onError = originalOnError;
    ErrorWidget.builder = originalBuilder;
    PlatformDispatcher.instance.onError = originalPlatformOnError;

    expect(find.text(FallbackErrorScreen.message), findsOneWidget);
    expect(logged.single, isA<StateError>());
  });
}
