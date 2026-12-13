import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/network/api_client.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/orders/data/order.dart';
import 'package:parallax_mobile_app/features/orders/data/orders_repository.dart';

import '../../../helpers/fake_http_adapter.dart';

const _body =
    '{"orders":[{"id":"A","status":"Cancelled"},{"id":"B","status":"Draft"}]}';

void main() {
  late FakeHttpAdapter adapter;

  OrdersRepository build(FakeHandler response, StatusReader reader) {
    adapter = FakeHttpAdapter([response]);
    return OrdersRepository(
      apiClient: ApiClient(baseUrl: 'https://mock.test', adapter: adapter)
        ..setToken('demo'),
      readStatuses: reader,
    );
  }

  test('Order round-trips names outside the known vocabulary', () {
    const json = {'id': 'CF1', 'status': 'In transit'};
    expect(Order.fromJson(json).toJson(), json);
  });

  test('the saved example includes the demo IDs with unique orders', () async {
    final collection = jsonDecode(
      File('postman/parallax-mock.postman_collection.json').readAsStringSync(),
    );
    if (collection case {'item': List<Object?> folders}) {
      final body = [
        for (final folder in folders)
          if (folder case {'name': 'Orders', 'item': List<Object?> requests})
            for (final request in requests)
              if (request case {
                'request': {'url': {'raw': '{{baseUrl}}/orders'}},
                'response': [{'body': String body}],
              })
                body,
      ].single;
      final repository = build(jsonResponse(200, body), (_) async => {});
      final result = await repository.fetchOrders();
      if (result is! Ok<List<Order>>) fail("Invalid mock orders");
      final value = result.value;
      expect(
        value,
        containsAll(const [
          Order(id: 'CF0003034', status: 'Confirmed'),
          Order(id: 'CFC0060300', status: 'Cancelled'),
        ]),
      );
      expect(value.map((order) => order.id).toSet(), hasLength(value.length));
    } else {
      fail('Invalid Postman collection');
    }
  });

  test(
    'authenticated GET overlays matching IDs only and keeps mock order',
    () async {
      late List<String> requested;
      final repository = build(jsonResponse(200, _body), (ids) async {
        requested = ids;
        return {'A': 'Delivered', 'C': 'Draft'};
      });
      final result = await repository.fetchOrders();
      final request = adapter.requests.single.options;
      expect(request.method, 'GET');
      expect(request.path, '/orders');
      expect(request.headers['Authorization'], 'Bearer demo');
      expect(requested, ['A', 'B']);
      expect(
        result,
        isA<Ok<List<Order>>>().having((ok) => ok.value, 'orders', const [
          Order(id: 'A', status: 'Delivered'),
          Order(id: 'B', status: 'Draft'),
        ]),
      );
    },
  );

  test('a failed status read leaves the mock intact', () async {
    final repository = build(
      jsonResponse(200, _body),
      (_) async => throw StateError('offline'),
    );
    expect(
      await repository.fetchOrders(),
      isA<Ok<List<Order>>>().having((ok) => ok.value, 'orders', const [
        Order(id: 'A', status: 'Cancelled'),
        Order(id: 'B', status: 'Draft'),
      ]),
    );
  });

  testWidgets('a stalled status read falls back within five seconds', (
    tester,
  ) async {
    final repository = build(
      jsonResponse(200, _body),
      (_) => Completer<Map<String, String>>().future,
    );
    final pending = repository.fetchOrders();
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(
      await pending,
      isA<Ok<List<Order>>>().having(
        (ok) => ok.value.first.status,
        'status',
        'Cancelled',
      ),
    );
  }, timeout: const Timeout(Duration(seconds: 10)));

  test('an empty page needs no live read', () async {
    var called = false;
    final repository = build(jsonResponse(200, '{"orders":[]}'), (_) async {
      called = true;
      return {};
    });
    expect(
      await repository.fetchOrders(),
      isA<Ok<List<Order>>>().having((ok) => ok.value, 'orders', isEmpty),
    );
    expect(called, isFalse);
  });

  test('offline request returns a network failure', () async {
    expect(
      await build(offline, (_) async => {}).fetchOrders(),
      const Err<Object>(NetworkFailure()),
    );
  });

  for (final body in [
    '{}',
    '{"orders":[1]}',
    '{"orders":[{"id":"A"}]}',
    '{"orders":[{"id":"A/B","status":"Draft"}]}',
    '{"orders":[{"id":"A","status":" "}]}',
    '{"orders":[{"id":1,"status":"Draft"}]}',
    '{"orders":[{"id":"A","status":"Draft"},{"id":"A","status":"Confirmed"}]}',
  ]) {
    test('rejects malformed or duplicate rows in $body', () async {
      expect(
        await build(jsonResponse(200, body), (_) async => {}).fetchOrders(),
        const Err<Object>(UnknownFailure()),
      );
    });
  }
}
