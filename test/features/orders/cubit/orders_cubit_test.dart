import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/network/api_client.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/orders/cubit/orders_cubit.dart';
import 'package:parallax_mobile_app/features/orders/cubit/orders_state.dart';
import 'package:parallax_mobile_app/features/orders/data/order.dart';
import 'package:parallax_mobile_app/features/orders/data/orders_repository.dart';

import '../../../helpers/fake_http_adapter.dart';

class _Repository extends Mock implements OrdersRepository {}

void main() {
  const cancelled = Order(id: 'A', status: 'Cancelled');
  const draft = Order(id: 'B', status: 'Draft');
  late _Repository repository;
  setUp(() => repository = _Repository());

  blocTest<OrdersCubit, OrdersState>(
    'an empty response loads an empty list and zero counts',
    build: () {
      when(repository.fetchOrders).thenAnswer((_) async => const Ok([]));
      return OrdersCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const OrdersLoading(),
      isA<OrdersLoaded>()
          .having((s) => s.orders, 'rows', isEmpty)
          .having((s) => s.total, 'total', 0)
          .having((s) => s.counts.values, 'counts', everyElement(0)),
    ],
  );

  blocTest<OrdersCubit, OrdersState>(
    'a failed overlay loads mock orders, then refresh moves the order and both counts',
    build: () {
      var first = true;
      const body =
          '{"orders":[{"id":"A","status":"Cancelled"},{"id":"B","status":"Draft"}]}';
      final adapter = FakeHttpAdapter([
        jsonResponse(200, body),
        jsonResponse(200, body),
      ]);
      final orders = OrdersRepository(
        apiClient: ApiClient(baseUrl: 'https://mock.test', adapter: adapter),
        readStatuses: (_) async {
          if (first) {
            first = false;
            throw StateError('offline');
          }
          return {'A': 'Delivered'};
        },
      );
      return OrdersCubit(orders, status: 'Cancelled');
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.load();
    },
    expect: () => [
      const OrdersLoading(),
      isA<OrdersLoaded>()
          .having((s) => s.orders, 'rows', [cancelled])
          .having((s) => s.total, 'total', 2)
          .having((s) => s.counts['Cancelled'], 'cancelled', 1)
          .having((s) => s.counts['Delivered'], 'delivered', 0),
      isA<OrdersLoaded>()
          .having((s) => s.orders, 'rows', isEmpty)
          .having((s) => s.counts['Draft'], 'draft', 1)
          .having((s) => s.counts['Cancelled'], 'cancelled', 0)
          .having((s) => s.counts['Delivered'], 'delivered', 1),
    ],
  );

  blocTest<OrdersCubit, OrdersState>(
    'failure allows retry, failed refresh preserves all orders and counts',
    build: () => OrdersCubit(repository),
    act: (cubit) async {
      when(repository.fetchOrders)
          .thenAnswer((_) async => const Err(NetworkFailure()));
      await cubit.load();
      when(repository.fetchOrders)
          .thenAnswer((_) async => const Ok([draft, cancelled]));
      await cubit.load();
      when(repository.fetchOrders)
          .thenAnswer((_) async => const Err(ServerFailure()));
      await cubit.load();
    },
    expect: () => [
      const OrdersLoading(),
      const OrdersFailure(NetworkFailure()),
      const OrdersLoading(),
      isA<OrdersLoaded>().having((s) => s.orders, 'all', [draft, cancelled]),
      isA<OrdersLoaded>()
          .having((s) => s.orders, 'all', [draft, cancelled])
          .having((s) => s.counts['Draft'], 'draft', 1)
          .having((s) => s.refreshFailure, 'error', const ServerFailure()),
    ],
  );

  test('a late grid refresh cannot undo a delivery seen on return', () async {
    const delivered = Order(id: 'A', status: 'Delivered');
    final pending = Completer<Result<List<Order>>>();
    when(repository.fetchOrders).thenAnswer((_) => pending.future);
    final cubit = OrdersCubit(repository);
    addTearDown(cubit.close);
    final initial = cubit.load();
    when(repository.fetchOrders).thenAnswer((_) async => const Ok([delivered]));
    await cubit.load(supersede: true);
    pending.complete(const Ok([cancelled]));
    await initial;
    expect(cubit.state, OrdersLoaded(const [delivered]));
  });

  test(
    'overlapping loads share one request and late completion after pop is safe',
    () async {
      final pending = Completer<Result<List<Order>>>();
      when(repository.fetchOrders).thenAnswer((_) => pending.future);
      final cubit = OrdersCubit(repository);
      final load = cubit.load();
      await cubit.load();
      await cubit.close();
      pending.complete(const Ok([]));
      await load;
      verify(repository.fetchOrders).called(1);
    },
  );
}
