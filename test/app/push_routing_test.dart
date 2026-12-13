import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/app/app.dart';
import 'package:parallax_mobile_app/app/app_routes.dart';
import 'package:parallax_mobile_app/core/config/app_config.dart';
import 'package:parallax_mobile_app/core/network/api_client.dart';
import 'package:parallax_mobile_app/core/push/push_service.dart';
import 'package:parallax_mobile_app/features/auth/cubit/session_cubit.dart';
import 'package:parallax_mobile_app/features/auth/view/login_screen.dart';
import 'package:parallax_mobile_app/features/dashboard/view/dashboard_screen.dart';

import '../helpers/fake_http_adapter.dart';
import '../helpers/memory_store.dart';
import '../helpers/mocks.dart';

class _Push extends Mock implements PushService {}

const _config = AppConfig(
  mockBaseUrl: 'https://mock.test',
  merchantBrandName: 'Demo Courier',
);

const _loginBody =
    '{"token":"mock-token-mc-0002","merchant":{"id":"MC-0002",'
    '"name":"Iphone Store","email":"demo@example.com"}}';

const _orderLocation = '/orders/CFC0060300';

/// Answers the mock's login and dashboard calls by path.
ResponseBody _mock(RequestOptions options) => switch (options.path) {
  '/auth/login' => jsonResponse(200, _loginBody)(options) as ResponseBody,
  '/dashboard' => jsonResponse(200, demoDashboardBody)(options) as ResponseBody,
  _ => jsonResponse(404, '{}')(options) as ResponseBody,
};

void main() {
  late _Push push;
  late OpenOrder openOrder;
  String? launchOrder;

  setUp(() {
    push = _Push();
    launchOrder = null;
    when(() => push.start(onOpenOrder: any(named: 'onOpenOrder')))
        .thenAnswer((invocation) async {
          openOrder = invocation.namedArguments[#onOpenOrder] as OpenOrder;
          // A killed app replays its launch push from start, before restore.
          if (launchOrder case final orderId?) openOrder(orderId);
        });
    when(() => push.subscribe(any())).thenAnswer((_) async {});
    when(() => push.unsubscribe(any())).thenAnswer((_) async {});
    when(() => push.requestPermissionOnce()).thenAnswer((_) async => false);
    when(() => push.openNotificationSettings()).thenAnswer((_) async {});
    when(() => push.dispose()).thenAnswer((_) async {});
  });

  Future<void> pumpApp(WidgetTester tester, {String? savedSession}) async {
    final store = MemoryStore()..record = savedSession;
    await tester.pumpWidget(
      ParallaxApp(
        config: _config,
        store: store,
        push: push,
        apiClient: ApiClient(
          baseUrl: _config.mockBaseUrl,
          adapter: FakeHttpAdapter(List.filled(20, _mock)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String location(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Navigator).first))
          .routerDelegate
          .currentConfiguration
          .uri
          .path;

  Future<void> login(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(const Key('login-email')),
      'demo@example.com',
    );
    await tester.enterText(find.byKey(const Key('login-password')), 'demo1234');
    await tester.ensureVisible(find.byKey(const Key('login-submit')));
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
  }

  testWidgets('a tap while signed in opens the order', (tester) async {
    await pumpApp(tester, savedSession: _loginBody);
    expect(find.byType(DashboardScreen), findsOneWidget);

    openOrder('CFC0060300');
    await tester.pumpAndSettle();

    expect(location(tester), _orderLocation);
  });

  testWidgets('a tap while signed out opens login, then the order', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(LoginScreen), findsOneWidget);

    openOrder('CFC0060300');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await login(tester);

    expect(location(tester), _orderLocation);
  });

  testWidgets('a tap after logout goes through login to the order', (
    tester,
  ) async {
    await pumpApp(tester, savedSession: _loginBody);
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    verify(() => push.unsubscribe('MC-0002')).called(1);

    openOrder('CFC0060300');
    await tester.pumpAndSettle();
    await login(tester);

    expect(location(tester), _orderLocation);
  });

  testWidgets('the launch push of a killed, remembered app opens the order', (
    tester,
  ) async {
    launchOrder = 'CFC0060300';

    await pumpApp(tester, savedSession: _loginBody);

    expect(location(tester), _orderLocation);
    verify(() => push.subscribe('MC-0002')).called(1);
  });

  testWidgets('the launch push of a killed, signed-out app waits for login', (
    tester,
  ) async {
    launchOrder = 'CFC0060300';

    await pumpApp(tester);
    expect(find.byType(LoginScreen), findsOneWidget);

    await login(tester);

    expect(location(tester), _orderLocation);
  });

  testWidgets('a held order opens once: the next login goes to Dashboard', (
    tester,
  ) async {
    await pumpApp(tester);
    openOrder('CFC0060300');
    await tester.pumpAndSettle();
    await login(tester);
    expect(location(tester), _orderLocation);

    await BlocProvider.of<SessionCubit>(
      tester.element(find.byType(Navigator).first),
    ).logout();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    await login(tester);

    expect(location(tester), AppRoutes.dashboard);
  });

  group('notification permission', () {
    testWidgets('a denial shows the snackbar with a Settings action', (
      tester,
    ) async {
      when(() => push.requestPermissionOnce()).thenAnswer((_) async => true);

      await pumpApp(tester);
      await login(tester);

      expect(
        find.text('Status alerts are off. Turn on notifications in Settings.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Settings'));
      verify(() => push.openNotificationSettings()).called(1);
    });

    testWidgets('a grant shows nothing', (tester) async {
      await pumpApp(tester);
      await login(tester);

      verify(() => push.requestPermissionOnce()).called(1);
      expect(find.textContaining('Status alerts are off'), findsNothing);
    });
  });
}
