import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/app/app_routes.dart';
import 'package:parallax_mobile_app/app/router.dart';
import 'package:parallax_mobile_app/app/theme/app_theme.dart';
import 'package:parallax_mobile_app/core/config/app_config.dart';
import 'package:parallax_mobile_app/core/errors/fallback_error_screen.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/auth/cubit/session_cubit.dart';
import 'package:parallax_mobile_app/features/auth/cubit/session_state.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_repository.dart';
import 'package:parallax_mobile_app/features/auth/view/login_screen.dart';
import 'package:parallax_mobile_app/features/dashboard/cubit/status_statistics_cubit.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_repository.dart';
import 'package:parallax_mobile_app/features/dashboard/data/status_statistics_repository.dart';
import 'package:parallax_mobile_app/features/dashboard/view/dashboard_screen.dart';
import 'package:parallax_mobile_app/features/dashboard/view/status_statistics_screen.dart';
import 'package:parallax_mobile_app/features/notifications/cubit/notifications_cubit.dart';
import 'package:parallax_mobile_app/features/notifications/data/notifications_repository.dart';
import 'package:parallax_mobile_app/features/orders/cubit/export_cubit.dart';
import 'package:parallax_mobile_app/features/orders/cubit/order_detail_cubit.dart';
import 'package:parallax_mobile_app/features/orders/cubit/orders_cubit.dart';
import 'package:parallax_mobile_app/features/orders/data/export_repository.dart';
import 'package:parallax_mobile_app/features/orders/data/order.dart';
import 'package:parallax_mobile_app/features/orders/data/order_detail.dart';
import 'package:parallax_mobile_app/features/orders/data/orders_repository.dart';
import 'package:parallax_mobile_app/features/orders/view/order_detail_sheet.dart';
import 'package:parallax_mobile_app/features/orders/view/order_list_screen.dart';
import 'package:parallax_mobile_app/features/orders/view/orders_screen.dart';
import 'package:parallax_mobile_app/features/tracking/cubit/tracking_cubit.dart';
import 'package:parallax_mobile_app/features/tracking/data/tracking_repository.dart';
import 'package:parallax_mobile_app/features/tracking/view/tracking_screen.dart';

import '../helpers/memory_store.dart';
import '../helpers/mocks.dart';

class _TrackingRepository extends Mock implements TrackingRepository {}

class _OrdersRepository extends Mock implements OrdersRepository {}

const _config = AppConfig(
  mockBaseUrl: 'https://mock.test',
  merchantBrandName: 'Demo Courier',
);

/// Pumps the real router with the providers and refresh wiring the app uses.
Future<(GoRouter, SessionCubit)> _pumpRouter(WidgetTester tester) async {
  final auth = MockAuthRepository();
  final orders = _OrdersRepository();
  final tracking = _TrackingRepository();
  when(() => tracking.fetch('B', status: 'Partially Delivered')).thenAnswer(
    (_) async => const Ok((
      order: Order(id: 'B', status: 'Partially Delivered'),
      route: null,
      hasMapsKey: false,
    )),
  );
  when(orders.fetchOrders).thenAnswer(
    (_) async => const Ok([
      Order(id: 'A', status: 'Cancelled'),
      Order(id: 'B', status: 'Partially Delivered'),
    ]),
  );
  when(() => orders.fetchOrder(any())).thenAnswer(
    (call) async => Ok(
      OrderDetail(
        id: call.positionalArguments.first as String,
        status: 'Cancelled',
        cod: 250,
        weight: '1kg',
        createdAt: DateTime.utc(2023, 6, 2),
        summary: const [],
        remarks: const [],
      ),
    ),
  );
  final session = SessionCubit(MockSessionRepository());
  final router = buildRouter(session: session);
  addTearDown(router.dispose);
  addTearDown(session.close);

  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ExportRepository>.value(
          value: const ExportRepository(),
        ),
        RepositoryProvider<TrackingRepository>.value(value: tracking),
        RepositoryProvider<OrdersRepository>.value(value: orders),
        RepositoryProvider<AppConfig>.value(value: _config),
        RepositoryProvider<AuthRepository>.value(value: auth),
        RepositoryProvider<DashboardRepository>.value(
          value: MockDashboardRepository(),
        ),
        RepositoryProvider<StatusStatisticsRepository>.value(
          value: MockStatusStatisticsRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                NotificationsCubit(NotificationsRepository(MemoryStore())),
          ),
          BlocProvider.value(value: session),
        ],
        child: BlocListener<SessionCubit, SessionState>(
          listener: (_, _) => router.refresh(),
          child: MaterialApp.router(
            theme: buildAppTheme(),
            routerConfig: router,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (router, session);
}

void main() {
  group('sessionRedirect', () {
    const signedIn = SessionSignedIn(demoMerchant);
    const signedOut = SessionSignedOut();

    test('signed out on a signed-in screen goes to login', () {
      expect(sessionRedirect(signedOut, AppRoutes.dashboard), AppRoutes.login);
      expect(sessionRedirect(signedOut, AppRoutes.orders), AppRoutes.login);
      expect(
        sessionRedirect(signedOut, AppRoutes.orderDetail('CF0003034')),
        AppRoutes.login,
      );
      expect(
        sessionRedirect(signedOut, AppRoutes.dashboardStatus),
        AppRoutes.login,
      );
    });

    test('signed in on login goes to the dashboard', () {
      expect(sessionRedirect(signedIn, AppRoutes.login), AppRoutes.dashboard);
    });

    test('otherwise stays put, and the splash is left alone', () {
      expect(sessionRedirect(signedOut, AppRoutes.login), isNull);
      expect(sessionRedirect(signedOut, AppRoutes.splash), isNull);
      expect(sessionRedirect(signedIn, AppRoutes.splash), isNull);
      expect(sessionRedirect(signedIn, AppRoutes.dashboard), isNull);
      expect(sessionRedirect(signedIn, AppRoutes.orders), isNull);
      expect(
        sessionRedirect(signedIn, AppRoutes.orderDetail('CF0003034')),
        isNull,
      );
    });

    test('order paths encode the ID and the add-remark query', () {
      expect(AppRoutes.trackOrder('CF 1'), '/orders/CF%201/track');
      expect(AppRoutes.orderDetail('CF0003034'), '/orders/CF0003034');
      expect(
        AppRoutes.orderDetail('CF 1', addRemark: true),
        '/orders/CF%201?remark=new',
      );
    });
  });

  group('buildRouter', () {
    testWidgets('an unknown path shows the fallback screen', (tester) async {
      final (router, _) = await _pumpRouter(tester);

      router.go('/no-such-page');
      await tester.pumpAndSettle();

      expect(find.text(FallbackErrorScreen.message), findsOneWidget);
    });

    testWidgets('an unknown path sharing a route prefix shows the fallback', (
      tester,
    ) async {
      final (router, _) = await _pumpRouter(tester);
      router.go('/orders-invalid');
      await tester.pumpAndSettle();
      expect(find.text(FallbackErrorScreen.message), findsOneWidget);
    });

    testWidgets('/dashboard with no session opens login', (tester) async {
      final (router, _) = await _pumpRouter(tester);

      router.go(AppRoutes.dashboard);
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(DashboardScreen), findsNothing);
    });

    testWidgets('signing in moves login to the dashboard', (tester) async {
      final (router, session) = await _pumpRouter(tester);
      expect(find.byType(LoginScreen), findsOneWidget);

      session.signedIn(demoSession);
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.dashboard,
      );
    });

    testWidgets('show details opens Status Statistics and back closes it', (
      tester,
    ) async {
      final (router, session) = await _pumpRouter(tester);
      session.signedIn(demoSession);
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('dashboard-show-details')),
      );
      await tester.tap(find.byKey(const Key('dashboard-show-details')));
      await tester.pumpAndSettle();

      expect(find.byType(StatusStatisticsScreen), findsOneWidget);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.dashboardStatus,
      );
      // The title sits in the back header, not the app bar.
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Status Statistics'),
        ),
        findsNothing,
      );
      expect(find.text(StatusStatisticsScreen.title), findsOneWidget);
      expect(find.text('Pickup Rider Assigned'), findsOneWidget);
      final cubit = BlocProvider.of<StatusStatisticsCubit>(
        tester.element(find.byType(StatusStatisticsScreen)),
      );

      await tester.tap(find.byKey(const Key('back-header-back')));
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byType(StatusStatisticsScreen), findsNothing);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.dashboard,
      );
      expect(cubit.isClosed, isTrue);
    });

    testWidgets('signed-out access to an order list opens login', (
      tester,
    ) async {
      final (router, _) = await _pumpRouter(tester);
      router.go('/orders/status/Cancelled');
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(OrderListScreen), findsNothing);
    });

    testWidgets('tracking requires sign-in', (tester) async {
      final (router, _) = await _pumpRouter(tester);
      router.go('/orders/B/track');
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets(
      'Track order opens the selected row and Back keeps the filter',
      (tester) async {
        final (router, session) = await _pumpRouter(tester);
        await session.signedIn(demoSession);
        await tester.pumpAndSettle();
        router.go(AppRoutes.ordersByStatus('Partially Delivered'));
        await tester.pumpAndSettle();
        final list = tester
            .element(find.byType(OrderListScreen))
            .read<OrdersCubit>();
        await tester.tap(find.byKey(const Key('order-actions-B')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Track order'));
        await tester.pumpAndSettle();
        final screen = tester.element(find.byType(TrackingScreen));
        final tracking = screen.read<TrackingCubit>();
        expect(GoRouterState.of(screen).uri.path, '/orders/B/track');
        expect(find.text('B'), findsOneWidget);
        expect(find.text('Partially Delivered'), findsOneWidget);
        expect(find.text('Map unavailable for this order.'), findsOneWidget);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(tracking.isClosed, isTrue);
        expect(
          tester.element(find.byType(OrderListScreen)).read<OrdersCubit>(),
          same(list),
        );
        expect(find.text('B'), findsOneWidget);
        expect(find.text('A'), findsNothing);
      },
    );

    testWidgets('tiles select the list and Back closes only its Cubit', (
      tester,
    ) async {
      final (router, session) = await _pumpRouter(tester);
      await session.signedIn(demoSession);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('shell-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('drawer-orders')));
      await tester.pumpAndSettle();
      final grid = tester
          .element(find.byType(OrdersScreen))
          .read<OrdersCubit>();
      for (final name in ['Cancelled', 'Partially Delivered', 'All Orders']) {
        await tester.tap(find.text(name));
        await tester.pumpAndSettle();
        expect(
          GoRouterState.of(tester.element(find.byType(OrderListScreen)))
              .uri
              .pathSegments,
          ['orders', 'status', name == 'All Orders' ? 'all' : name],
        );
        expect(
          find.text('A'),
          name == 'Partially Delivered' ? findsNothing : findsOneWidget,
        );
        expect(
          find.text('B'),
          name == 'Cancelled' ? findsNothing : findsOneWidget,
        );
        final download = tester
            .element(find.byType(OrderListScreen))
            .read<ExportCubit>();
        final list = tester
            .element(find.byType(OrderListScreen))
            .read<OrdersCubit>();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(list.isClosed, isTrue);
        expect(download.isClosed, isTrue);
        expect(grid.isClosed, isFalse);
        expect(find.byType(OrdersScreen), findsOneWidget);
      }
    });

    testWidgets('Back reflects a delivery seen on the order list', (
      tester,
    ) async {
      final (router, session) = await _pumpRouter(tester);
      await session.signedIn(demoSession);
      await tester.pumpAndSettle();
      router.go(AppRoutes.orders);
      await tester.pumpAndSettle();
      final repository = tester
          .element(find.byType(OrdersScreen))
          .read<OrdersRepository>();
      Finder count(String name, String value) => find.descendant(
        of: find.widgetWithText(InkWell, name),
        matching: find.text(value),
      );
      expect(count('Cancelled', '1'), findsOneWidget);
      await tester.tap(find.text('All Orders'));
      await tester.pumpAndSettle();
      when(repository.fetchOrders).thenAnswer(
        (_) async => const Ok([Order(id: 'A', status: 'Delivered')]),
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.text('Delivered'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(count('Cancelled', '0'), findsOneWidget);
      expect(count('Delivered', '1'), findsOneWidget);
    });

    Future<GoRouter> openList(WidgetTester tester) async {
      final (router, session) = await _pumpRouter(tester);
      await session.signedIn(demoSession);
      await tester.pumpAndSettle();
      router.go(AppRoutes.ordersByStatus('Cancelled'));
      await tester.pumpAndSettle();
      return router;
    }

    for (final inset in [24.0, 48.0]) {
      testWidgets('order modal clears a $inset navigation bar', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(375, 812);
        tester.view.padding = FakeViewPadding(bottom: inset);
        tester.view.viewPadding = FakeViewPadding(bottom: inset);
        addTearDown(tester.view.reset);
        await openList(tester);
        await tester.tap(find.text('A'));
        await tester.pumpAndSettle();
        final card = find.descendant(
          of: find.byType(OrderDetailSheet),
          matching: find.byType(Scaffold),
        );
        final bottom = tester.getBottomLeft(card).dy;
        expect(812 - bottom, greaterThanOrEqualTo(inset + 12));
        if (inset == 24) expect(812 - bottom, closeTo(50, 3));
        final scroll = find.byKey(const Key('order-detail-scroll'));
        expect(tester.getBottomLeft(scroll).dy, lessThanOrEqualTo(bottom - 16));
      });
    }

    for (final (how, close) in <(String, Future<void> Function(WidgetTester))>[
      ('Android back', (tester) => tester.binding.handlePopRoute()),
      (
        'a tap over the app bar',
        (tester) => tester.tapAt(tester.getCenter(find.byType(AppBar))),
      ),
      ('the close X', (tester) => tester.tap(find.byTooltip('Close'))),
      (
        'a swipe down',
        (tester) => tester.flingFrom(
          tester.getTopLeft(find.byType(OrderDetailSheet)) +
              const Offset(60, 36),
          const Offset(0, 600),
          2000,
        ),
      ),
    ]) {
      testWidgets('a row tap opens the sheet and $how closes it', (
        tester,
      ) async {
        final router = await openList(tester);
        await tester.tap(find.text('A'));
        await tester.pumpAndSettle();
        expect(find.byType(OrderDetailSheet), findsOneWidget);
        expect(
          GoRouterState.of(tester.element(find.byType(OrderDetailSheet)))
              .uri
              .path,
          '/orders/A',
        );
        // The app bar remains visible behind the barrier.
        expect(find.byType(AppBar), findsOneWidget);
        final cubit = tester
            .element(find.byType(OrderDetailSheet))
            .read<OrderDetailCubit>();
        expect(cubit.author, demoMerchant.name);

        await close(tester);
        await tester.pumpAndSettle();

        expect(find.byType(OrderDetailSheet), findsNothing);
        expect(find.byType(OrderListScreen), findsOneWidget);
        expect(cubit.isClosed, isTrue);
        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          '/orders/status/Cancelled',
        );
      });
    }

    testWidgets('the kebab offers View details, Track order and Add remark', (
      tester,
    ) async {
      await openList(tester);
      expect(find.byTooltip('Order actions'), findsOneWidget);

      await tester.tap(find.byTooltip('Order actions'));
      await tester.pumpAndSettle();
      expect(find.text('View details'), findsOneWidget);
      expect(find.text('Track order'), findsOneWidget);
      await tester.tap(find.text('Add remark'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('order-remark-field')), findsOneWidget);
      expect(
        GoRouterState.of(tester.element(find.byType(OrderDetailSheet))).uri
            .toString(),
        '/orders/A?remark=new',
      );
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Order actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View details'));
      await tester.pumpAndSettle();
      expect(find.byType(OrderDetailSheet), findsOneWidget);
      expect(find.byKey(const Key('order-remark-field')), findsNothing);
      expect(find.text('No remarks yet.'), findsOneWidget);
    });

    testWidgets('a deep link opens the sheet over My Orders', (tester) async {
      final (router, session) = await _pumpRouter(tester);
      await session.signedIn(demoSession);
      await tester.pumpAndSettle();
      router.go(AppRoutes.orderDetail('CFC0060300'));
      await tester.pumpAndSettle();
      expect(find.byType(OrderDetailSheet), findsOneWidget);
      expect(find.text('CFC0060300'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(OrdersScreen), findsOneWidget);
    });

    testWidgets('signed-out access to an order opens login', (tester) async {
      final (router, _) = await _pumpRouter(tester);
      router.go(AppRoutes.orderDetail('CF0003034'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(OrderDetailSheet), findsNothing);
    });

    testWidgets('clearing the session opens login', (tester) async {
      final (router, session) = await _pumpRouter(tester);
      session.signedIn(demoSession);
      await tester.pumpAndSettle();
      router.go(AppRoutes.orders);
      await tester.pumpAndSettle();

      await session.logout();
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.login,
      );
    });
  });
}
