import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/app/app.dart';
import 'package:parallax_mobile_app/app/shell/signed_in_shell.dart';
import 'package:parallax_mobile_app/core/config/app_config.dart';
import 'package:parallax_mobile_app/core/network/api_client.dart';
import 'package:parallax_mobile_app/features/auth/view/login_screen.dart';
import 'package:parallax_mobile_app/features/dashboard/view/dashboard_placeholder.dart';

import '../helpers/fake_http_adapter.dart';

const _config = AppConfig(
  mockBaseUrl: 'https://mock.test',
  merchantBrandName: 'Demo Courier',
);

const _successBody =
    '{"token":"mock-token-mc-0002","merchant":{"id":"MC-0002",'
    '"name":"Iphone Store","email":"nadeesha@iphonestore.lk"}}';

void main() {
  testWidgets('log in, reach the dashboard in the shell, then log out', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter([
      jsonResponse(200, _successBody),
      jsonResponse(200, _successBody),
    ]);
    await tester.pumpWidget(
      ParallaxApp(
        config: _config,
        apiClient: ApiClient(baseUrl: _config.mockBaseUrl, adapter: adapter),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login-email')),
      'nadeesha@iphonestore.lk',
    );
    await tester.enterText(find.byKey(const Key('login-password')), 'demo1234');
    await tester.ensureVisible(find.byKey(const Key('login-submit')));
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardPlaceholder), findsOneWidget);
    expect(find.byType(SignedInShell), findsOneWidget);

    await tester.tap(find.byTooltip(SignedInShell.openMenuLabel));
    await tester.pumpAndSettle();
    expect(find.text('Iphone Store'), findsOneWidget);

    await tester.tap(find.byKey(const Key('drawer-logout')));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SignedInShell), findsNothing);

    // Logging in again sends no bearer, because logout dropped the token.
    await tester.enterText(
      find.byKey(const Key('login-email')),
      'nadeesha@iphonestore.lk',
    );
    await tester.enterText(find.byKey(const Key('login-password')), 'demo1234');
    await tester.ensureVisible(find.byKey(const Key('login-submit')));
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    expect(adapter.requests, hasLength(2));
    expect(
      adapter.requests.last.options.headers.containsKey('Authorization'),
      isFalse,
    );
    expect(find.byType(DashboardPlaceholder), findsOneWidget);
  });
}
