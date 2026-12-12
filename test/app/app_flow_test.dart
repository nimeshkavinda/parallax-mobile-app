import 'dart:async';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/app/app.dart';
import 'package:parallax_mobile_app/app/shell/signed_in_shell.dart';
import 'package:parallax_mobile_app/core/config/app_config.dart';
import 'package:parallax_mobile_app/core/network/api_client.dart';
import 'package:parallax_mobile_app/features/auth/view/login_screen.dart';
import 'package:parallax_mobile_app/core/local_store.dart';
import 'package:parallax_mobile_app/features/dashboard/view/dashboard_screen.dart';

import '../helpers/fake_http_adapter.dart';
import '../helpers/memory_store.dart';
import '../helpers/mocks.dart';

const _config = AppConfig(
  mockBaseUrl: 'https://mock.test',
  merchantBrandName: 'Demo Courier',
);

const _successBody =
    '{"token":"mock-token-mc-0002","merchant":{"id":"MC-0002",'
    '"name":"Iphone Store","email":"demo@example.com"}}';

void main() {
  Future<void> login(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(const Key('login-email')),
      'demo@example.com',
    );
    await tester.enterText(find.byKey(const Key('login-password')), 'demo1234');
    await tester.ensureVisible(find.byKey(const Key('login-submit')));
    await tester.tap(find.byKey(const Key('login-submit')));
  }

  testWidgets(
    'remembered launch restores Dashboard and expiry clears on retry',
    (tester) async {
      final store = MemoryStore()..record = _successBody;
      final api = ApiClient(
        baseUrl: _config.mockBaseUrl,
        adapter: FakeHttpAdapter([
          jsonResponse(200, demoDashboardBody),
          jsonResponse(401, '{}'),
          jsonResponse(401, '{}'),
        ]),
      );
      await tester.pumpWidget(
        ParallaxApp(config: _config, store: store, apiClient: api),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DashboardScreen), findsOneWidget);
      final rejected = expectLater(
        api.post('/orders'),
        throwsA(isA<DioException>()),
      );
      await tester.pumpAndSettle();
      await rejected;
      expect(store.record, isNull);
      final expired = find.text('Your session ended. Sign in again.');
      expect(expired, findsOneWidget);
      await login(tester);
      await tester.pumpAndSettle();
      expect(expired, findsNothing);
      expect(find.text('Wrong email or password.'), findsOneWidget);
    },
  );

  testWidgets('delayed save blocks taps and keyboard submit', (tester) async {
    final store = MemoryStore()..write = Completer<void>();
    final adapter = FakeHttpAdapter([
      jsonResponse(200, _successBody),
      jsonResponse(200, demoDashboardBody),
    ]);
    await tester.pumpWidget(
      ParallaxApp(
        config: _config,
        store: store,
        apiClient: ApiClient(baseUrl: _config.mockBaseUrl, adapter: adapter),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remember Me'));
    await login(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(store.saving, isTrue);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('login-submit')),
      warnIfMissed: false,
    );
    await tester.showKeyboard(find.byKey(const Key('login-password')));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(adapter.requests, hasLength(1));
    store.write!.complete();
    await tester.pumpAndSettle();
    expect(store.record, isNotNull);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets(
    'save failure warns on Dashboard and keeps the session in memory',
    (tester) async {
      final store = MemoryStore()..failSave = true;
      final adapter = FakeHttpAdapter([
        jsonResponse(200, _successBody),
        jsonResponse(200, demoDashboardBody),
      ]);
      await tester.pumpWidget(
        ParallaxApp(
          config: _config,
          store: store,
          apiClient: ApiClient(baseUrl: _config.mockBaseUrl, adapter: adapter),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remember Me'));
      await login(tester);
      await tester.pumpAndSettle();
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(
        find.text("Couldn't save your session. Sign in again next time."),
        findsOneWidget,
      );
      expect(store.record, isNull);
    },
  );

  testWidgets('failed cleanup blocks another login until Retry succeeds', (
    tester,
  ) async {
    final store = MemoryStore()
      ..record = _successBody
      ..failDelete = true;
    await tester.pumpWidget(ParallaxApp(config: _config, store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(SignedInShell.openMenuLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drawer-logout')));
    await tester.pumpAndSettle();
    expect(find.text('Log In'), findsNothing);
    expect(
      find.text("Couldn't finish signing out. Retry to clear your data."),
      findsOneWidget,
    );
    store.failDelete = false;
    final retry = find.text('Retry');
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(find.text('Log In'), findsOneWidget);
    expect(store.record, isNull);
  });

  testWidgets('log in, reach the dashboard in the shell, then log out', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter([
      jsonResponse(200, _successBody),
      jsonResponse(200, demoDashboardBody),
      jsonResponse(200, _successBody),
      jsonResponse(200, demoDashboardBody),
    ]);
    await tester.pumpWidget(
      ParallaxApp(
        config: _config,
        store: MemoryStore(),
        apiClient: ApiClient(baseUrl: _config.mockBaseUrl, adapter: adapter),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await login(tester);
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(SignedInShell), findsOneWidget);
    expect(find.text('3.1k'), findsOneWidget);
    expect(find.text('234.1k'), findsOneWidget);
    expect(
      adapter.requests[1].options.headers['Authorization'],
      'Bearer mock-token-mc-0002',
    );

    await tester.tap(find.byTooltip(SignedInShell.openMenuLabel));
    await tester.pumpAndSettle();
    expect(find.text('Iphone Store'), findsOneWidget);

    await tester.tap(find.byKey(const Key('drawer-logout')));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SignedInShell), findsNothing);

    // Logging in again sends no bearer, because logout dropped the token.
    await login(tester);
    await tester.pumpAndSettle();

    final logins = adapter.requests
        .where((request) => request.options.path == '/auth/login')
        .toList();
    expect(logins, hasLength(2));
    expect(logins.last.options.headers.containsKey('Authorization'), isFalse);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('an offline relaunch shows the cached numbers as Offline', (
    tester,
  ) async {
    final store = MemoryStore()
      ..record = _successBody
      ..cache[LocalStore.dashboard] = demoDashboardBody;
    await tester.pumpWidget(
      ParallaxApp(
        config: _config,
        store: store,
        apiClient: ApiClient(
          baseUrl: _config.mockBaseUrl,
          adapter: FakeHttpAdapter([offline]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('3.1k'), findsOneWidget);
    expect(find.text(DashboardScreen.offlineCaption), findsOneWidget);
  });
}
