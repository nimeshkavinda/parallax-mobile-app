import 'package:firebase_messaging/firebase_messaging.dart';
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
import 'package:parallax_mobile_app/core/push/status_update.dart';
import 'package:parallax_mobile_app/features/auth/cubit/session_cubit.dart';
import 'package:parallax_mobile_app/features/auth/view/login_screen.dart';
import 'package:parallax_mobile_app/features/dashboard/view/dashboard_screen.dart';
import 'package:parallax_mobile_app/features/notifications/cubit/notifications_cubit.dart';
import 'package:parallax_mobile_app/features/orders/view/order_detail_sheet.dart';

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

void main() {
  late _Push push;
  late OpenOrder openOrder;
  String? launchOrder;
  late String status;

  FakeHandler responseFor(Uri uri) => switch (uri.path) {
    '/auth/login' => jsonResponse(200, _loginBody),
    '/dashboard' => jsonResponse(200, demoDashboardBody),
    '/orders' => jsonResponse(200, '{"orders":[]}'),
    _orderLocation || '/orders/CF0003034' => jsonResponse(
      200,
      '{"id":"${uri.pathSegments.last}","status":"$status",'
      '"cod":200,"weight":"1kg","createdAt":"2026-12-13T10:00:00Z",'
      '"summary":[],"remarks":[]}',
    ),
    _ => jsonResponse(404, '{}'),
  };

  setUp(() {
    push = _Push();
    launchOrder = null;
    status = 'Delivered';
    when(() => push.start(onOpenOrder: any(named: 'onOpenOrder')))
        .thenAnswer((invocation) async {
          openOrder = invocation.namedArguments[#onOpenOrder] as OpenOrder;
          // A killed app replays its launch push from start, before restore.
          if (launchOrder case final orderId?) openOrder(orderId);
        });
    when(() => push.setMerchant(any())).thenAnswer((_) async {});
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
          adapter: FakeHttpAdapter(
            List.filled(20, (options) => responseFor(options.uri)(options)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String location(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Navigator).first))
          .routerDelegate
          .state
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

  void expectOrder(WidgetTester tester, {String id = 'CFC0060300'}) {
    expect(location(tester), '/orders/$id');
    final sheet = find.byType(OrderDetailSheet);
    expect(sheet, findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text(id)), findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text(status)),
      findsOneWidget,
    );
  }

  testWidgets(
    'the bell clears unread updates and rows open the matching sheet',
    (tester) async {
      await pumpApp(tester, savedSession: _loginBody);
      final inbox = tester
          .element(find.byType(DashboardScreen))
          .read<NotificationsCubit>();
      for (final order in ['CF0003034', 'CFC0060300']) {
        await inbox.receive(
          StatusUpdate.fromMessage(
            RemoteMessage(
              messageId: order,
              data: {
                'type': 'order_status',
                'merchantId': 'MC-0002',
                'orderId': order,
                'status': status,
              },
            ),
          )!,
        );
      }
      await tester.pumpAndSettle();
      final bell = find.byTooltip('Notifications, 2 unread');
      expect(
        tester.getSemantics(bell),
        isSemantics(
          tooltip: 'Notifications, 2 unread',
          isButton: true,
          hasTapAction: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
        ),
      );
      await tester.tap(bell);
      await tester.pumpAndSettle();
      expect(location(tester), AppRoutes.notifications);
      final latest = find.text('Order CFC0060300 is now Delivered.');
      expect(
        tester.getTopLeft(latest).dy,
        lessThan(
          tester.getTopLeft(find.text('Order CF0003034 is now Delivered.')).dy,
        ),
      );
      await tester.tap(latest);
      await tester.pumpAndSettle();
      expectOrder(tester);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Notifications'), findsOneWidget);
      expect(find.text('2'), findsNothing);
      await tester.tap(find.byTooltip('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      await login(tester);
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('No status updates yet.'), findsOneWidget);
    },
  );

  testWidgets('a fresh inbox explains why there are no rows', (tester) async {
    await pumpApp(tester, savedSession: _loginBody);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('No status updates yet.'), findsOneWidget);
  });

  testWidgets('a tap replaces an open sheet and reloads the same order', (
    tester,
  ) async {
    await pumpApp(tester, savedSession: _loginBody);
    expect(find.byType(DashboardScreen), findsOneWidget);

    openOrder('CFC0060300');
    await tester.pumpAndSettle();
    expectOrder(tester);

    status = 'Confirmed';
    openOrder('CF0003034');
    await tester.pumpAndSettle();
    expectOrder(tester, id: 'CF0003034');

    status = 'Delivered';
    openOrder('CF0003034');
    await tester.pumpAndSettle();
    expectOrder(tester, id: 'CF0003034');

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(OrderDetailSheet), findsNothing);
    expect(location(tester), AppRoutes.orders);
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

    expectOrder(tester);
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
    verify(() => push.setMerchant(null)).called(1);

    openOrder('CFC0060300');
    await tester.pumpAndSettle();
    await login(tester);

    expectOrder(tester);
  });

  testWidgets('the launch push of a killed, remembered app opens the order', (
    tester,
  ) async {
    launchOrder = 'CFC0060300';

    await pumpApp(tester, savedSession: _loginBody);

    expectOrder(tester);
    verify(() => push.setMerchant('MC-0002')).called(1);
  });

  testWidgets('the launch push of a killed, signed-out app waits for login', (
    tester,
  ) async {
    launchOrder = 'CFC0060300';

    await pumpApp(tester);
    expect(find.byType(LoginScreen), findsOneWidget);

    await login(tester);

    expectOrder(tester);
  });

  testWidgets('a held order opens once: the next login goes to Dashboard', (
    tester,
  ) async {
    await pumpApp(tester);
    openOrder('CFC0060300');
    await tester.pumpAndSettle();
    await login(tester);
    expectOrder(tester);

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
