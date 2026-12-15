import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/app/theme/app_theme.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/orders/cubit/export_cubit.dart';
import 'package:parallax_mobile_app/features/orders/cubit/orders_cubit.dart';
import 'package:parallax_mobile_app/features/orders/data/order.dart';
import 'package:parallax_mobile_app/features/orders/data/order_status.dart';
import 'package:parallax_mobile_app/features/orders/data/export_repository.dart';
import 'package:parallax_mobile_app/features/orders/data/orders_repository.dart';
import 'package:parallax_mobile_app/features/orders/view/order_list_screen.dart';
import 'package:parallax_mobile_app/features/orders/view/orders_screen.dart';

import '../../../helpers/skeleton.dart';

class _Exports extends Mock implements ExportRepository {}

class _Repository extends Mock implements OrdersRepository {}

const _orders = Ok([
  Order(id: 'CF0003034', status: 'Confirmed'),
  Order(id: 'CFC0060300', status: 'Cancelled'),
  Order(id: 'CF0003036', status: 'Pickup Rider Assigned'),
]);

void main() {
  late _Exports exports;
  setUp(() => exports = _Exports());
  late _Repository repository;
  setUp(() => repository = _Repository());

  Future<void> show(
    WidgetTester tester, {
    bool grid = false,
    String? status,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: BlocProvider(
            create: (_) => OrdersCubit(repository, status: status)..load(),
            child: grid
                ? const OrdersScreen()
                : BlocProvider(
                    create: (_) => ExportCubit(exports, status: status),
                    child: OrderListScreen(status: status),
                  ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> pull(WidgetTester tester) async {
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  for (final grid in [true, false]) {
    group(grid ? 'Grid' : 'List', () {
      testWidgets('shows a skeleton, a load error and a working Retry', (
        tester,
      ) async {
        final pending = Completer<Result<List<Order>>>();
        when(repository.fetchOrders).thenAnswer((_) => pending.future);
        await show(tester, grid: grid);
        expect(find.bySemanticsLabel('Loading orders'), findsOneWidget);
        expectVisibleSkeleton(tester);
        pending.complete(const Err(NetworkFailure()));
        await tester.pumpAndSettle();
        expect(find.text("Can't load orders."), findsOneWidget);
        when(repository.fetchOrders).thenAnswer((_) async => _orders);
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(find.text('Cancelled'), findsOneWidget);
        expect(find.text('Retry'), findsNothing);
      });

      testWidgets('keeps data through refresh and reports failure with Retry', (
        tester,
      ) async {
        when(repository.fetchOrders).thenAnswer((_) async => _orders);
        await show(tester, grid: grid);
        await tester.pumpAndSettle();
        final pending = Completer<Result<List<Order>>>();
        when(repository.fetchOrders).thenAnswer((_) => pending.future);
        await pull(tester);
        expect(find.text('Cancelled'), findsOneWidget);
        pending.complete(const Err(ServerFailure()));
        await tester.pumpAndSettle();
        expect(find.text('Cancelled'), findsOneWidget);
        expect(find.text("Can't load orders."), findsOneWidget);
        when(repository.fetchOrders).thenAnswer((_) async => const Ok([]));
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(find.text(grid ? '3' : 'CFC0060300'), findsNothing);
        expect(find.text(grid ? '0' : 'No orders.'), findsWidgets);
      });
    });
  }

  testWidgets('shows two columns, all status names and zero counts', (
    tester,
  ) async {
    when(repository.fetchOrders).thenAnswer((_) async => _orders);
    await show(tester, grid: true);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.widgetWithText(InkWell, 'All Orders')).dy,
      tester.getTopLeft(find.widgetWithText(InkWell, 'Draft')).dy,
    );
    expect(find.byTooltip('Download orders as Excel'), findsNothing);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
    Iterable<String> visible() => OrderStatus.all.keys.where(
      (name) => find.text(name).hitTestable().evaluate().isNotEmpty,
    );
    final names = visible().toSet();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    names.addAll(visible());
    expect(names, unorderedEquals(OrderStatus.all.keys));
  });

  testWidgets('a changed status moves the count on refresh', (tester) async {
    when(repository.fetchOrders).thenAnswer(
      (_) async => const Ok([Order(id: 'CFC0060300', status: 'Cancelled')]),
    );
    await show(tester, grid: true);
    await tester.pumpAndSettle();

    Finder count(String status, int value) => find.descendant(
      of: find.widgetWithText(InkWell, status),
      matching: find.text('$value'),
    );
    expect(count('Cancelled', 1), findsOneWidget);
    expect(count('Delivered', 0), findsOneWidget);
    when(repository.fetchOrders).thenAnswer(
      (_) async => const Ok([Order(id: 'CFC0060300', status: 'Delivered')]),
    );
    await pull(tester);
    await tester.pumpAndSettle();
    expect(count('Cancelled', 0), findsOneWidget);
    expect(count('Delivered', 1), findsOneWidget);
  });

  testWidgets('an empty filter keeps its badge and can refresh', (
    tester,
  ) async {
    when(repository.fetchOrders).thenAnswer((_) async => const Ok([]));
    await show(tester, status: 'Cancelled');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back'), findsOneWidget);
    final button = find.ancestor(
      of: find.byTooltip('Download orders as Excel'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(button).onPressed, isNull);
    await tester.tap(button);
    verifyZeroInteractions(exports);
    expect(find.text('No cancelled orders.'), findsOneWidget);
    expect(find.byIcon(OrderStatus.of('Cancelled').icon), findsOneWidget);
    when(repository.fetchOrders).thenAnswer((_) async => _orders);
    await pull(tester);
    await tester.pumpAndSettle();
    expect(find.text('CFC0060300'), findsOneWidget);
    expect(find.text('CF0003034'), findsNothing);
    expect(find.text('Cancelled'), findsNWidgets(2));
    expect(find.text('No cancelled orders.'), findsNothing);
  });

  testWidgets('All Orders updates a named chip after refresh', (tester) async {
    when(repository.fetchOrders).thenAnswer((_) async => _orders);
    await show(tester);
    await tester.pumpAndSettle();
    expect(find.text('All Orders'), findsOneWidget);
    for (final order in _orders.value) {
      expect(find.text(order.id), findsOneWidget);
      expect(find.text(order.status), findsOneWidget);
    }
    when(repository.fetchOrders).thenAnswer(
      (_) async => const Ok([Order(id: 'CFC0060300', status: 'Delivered')]),
    );
    await pull(tester);
    await tester.pumpAndSettle();
    expect(find.text('CFC0060300'), findsOneWidget);
    expect(find.text('Delivered'), findsOneWidget);
    expect(find.text('Cancelled'), findsNothing);
  });

  testWidgets(
    'downloads the active filter, retries and reports a missing viewer',
    (tester) async {
      const file = (
        name: 'cancelled-orders.xlsx',
        uri: 'content://media/external/downloads/10',
      );
      final pending = Completer<Result<SavedExport>>();
      final visible = [_orders.value[1]];
      when(repository.fetchOrders).thenAnswer((_) async => _orders);
      when(() => exports.save(visible, status: 'Cancelled'))
          .thenAnswer((_) => pending.future);
      await show(tester, status: 'Cancelled');
      await tester.pumpAndSettle();
      final button = find.ancestor(
        of: find.byTooltip('Download orders as Excel'),
        matching: find.byType(IconButton),
      );
      expect(find.bySemanticsLabel('Download orders as Excel'), findsOneWidget);
      expect(tester.getSize(button).shortestSide, greaterThanOrEqualTo(48));
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('Saving orders...'), findsOneWidget);
      expect(tester.widget<IconButton>(button).onPressed, isNull);
      pending.complete(const Err(StorageFailure()));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't save the file."), findsOneWidget);
      when(() => exports.save(visible, status: 'Cancelled'))
          .thenAnswer((_) async => const Ok(file));
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(
        find.text('Orders saved to Downloads as cancelled-orders.xlsx.'),
        findsOneWidget,
      );
      when(() => exports.open(file.uri))
          .thenAnswer((_) async => const Err(MissingViewerFailure()));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('No app can open this file.'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      expect(find.text('CFC0060300'), findsOneWidget);
      verify(repository.fetchOrders).called(1);
    },
  );

  testWidgets('opening the order sheet hides the save message', (tester) async {
    const file = (
      name: 'all-orders.xlsx',
      uri: 'content://media/external/downloads/11',
    );
    when(repository.fetchOrders).thenAnswer((_) async => _orders);
    when(() => exports.save(_orders.value, status: null))
        .thenAnswer((_) async => const Ok(file));
    final root = GlobalKey<NavigatorState>();
    // Same shape as the app: the list in a shell, the sheet on the root
    // navigator above it.
    final router = GoRouter(
      navigatorKey: root,
      initialLocation: '/orders',
      routes: [
        ShellRoute(
          builder: (_, _, child) => child,
          routes: [
            GoRoute(
              path: '/orders',
              builder: (_, _) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => OrdersCubit(repository)..load()),
                  BlocProvider(create: (_) => ExportCubit(exports)),
                ],
                child: const OrderListScreen(status: null),
              ),
              routes: [
                GoRoute(
                  path: ':orderId',
                  parentNavigatorKey: root,
                  pageBuilder: (_, _) => CustomTransitionPage<void>(
                    opaque: false,
                    child: const SizedBox.shrink(),
                    transitionsBuilder: (_, _, _, child) => child,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: buildAppTheme(), routerConfig: router),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Download orders as Excel'));
    await tester.pumpAndSettle();
    const saved = 'Orders saved to Downloads as all-orders.xlsx.';
    expect(find.text(saved), findsOneWidget);

    router.go('/orders/CF0003034');
    await tester.pumpAndSettle();
    expect(find.text(saved), findsNothing);
  });

  testWidgets('refresh errors wait for save progress and Open', (tester) async {
    const file = (
      name: 'all-orders.xlsx',
      uri: 'content://media/external/downloads/1',
    );
    final pending = Completer<Result<SavedExport>>();
    when(repository.fetchOrders).thenAnswer((_) async => _orders);
    when(() => exports.save(_orders.value)).thenAnswer((_) => pending.future);
    when(() => exports.open(file.uri)).thenAnswer((_) async => const Ok(null));
    await show(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Download orders as Excel'));
    await tester.pumpAndSettle();
    when(repository.fetchOrders)
        .thenAnswer((_) async => const Err(ServerFailure()));
    await pull(tester);
    await tester.pumpAndSettle();
    expect(find.text('Saving orders...'), findsOneWidget);
    pending.complete(const Ok(file));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
    when(repository.fetchOrders).thenAnswer((_) async => _orders);
    await pull(tester);
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
    when(repository.fetchOrders)
        .thenAnswer((_) async => const Err(ServerFailure()));
    await pull(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    verify(() => exports.open(file.uri)).called(1);
    expect(find.text("Can't load orders."), findsOneWidget);
  });

  testWidgets('save Retry survives refresh errors until the list empties', (
    tester,
  ) async {
    when(repository.fetchOrders).thenAnswer((_) async => _orders);
    when(() => exports.save(_orders.value))
        .thenAnswer((_) async => const Err(StorageFailure()));
    await show(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Download orders as Excel'));
    await tester.pumpAndSettle();
    when(repository.fetchOrders)
        .thenAnswer((_) async => const Err(ServerFailure()));
    await pull(tester);
    await tester.pumpAndSettle();
    expect(find.text("Couldn't save the file."), findsOneWidget);
    when(repository.fetchOrders).thenAnswer((_) async => _orders);
    await pull(tester);
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    when(repository.fetchOrders).thenAnswer((_) async => const Ok([]));
    await pull(tester);
    await tester.pumpAndSettle();
    expect(find.text('No orders.'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(find.text("Couldn't save the file."), findsNothing);
    verify(() => exports.save(_orders.value)).called(1);
  });
}
