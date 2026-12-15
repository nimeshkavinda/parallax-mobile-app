import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/network/api_client.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/orders/data/order_detail.dart';
import 'package:parallax_mobile_app/features/orders/data/orders_repository.dart';
import 'package:parallax_mobile_app/features/orders/data/remark.dart';

import '../../../helpers/fake_http_adapter.dart';

/// Returns the saved order example for a GET path in the collection.
String _example(String path) {
  final collection = jsonDecode(
    File('postman/parallax-mock.postman_collection.json').readAsStringSync(),
  );
  if (collection case {'item': List<Object?> folders}) {
    final bodies = [
      for (final folder in folders)
        if (folder case {'name': 'Orders', 'item': List<Object?> requests})
          for (final request in requests)
            if (request
                case {
                  'request': {
                    'method': 'GET',
                    'url': {'raw': final String raw},
                  },
                  'response': [
                    {
                      'originalRequest': {
                        'method': 'GET',
                        'url': {'raw': final String saved},
                      },
                      'code': 200,
                      'body': final String body,
                    },
                  ],
                }
                when raw == '{{baseUrl}}$path' && saved == raw)
              body,
    ];
    expect(bodies, hasLength(1), reason: 'Expected one GET $path example');
    return bodies.single;
  }
  throw StateError('Invalid Postman collection');
}

const _body =
    '{"id":"A","status":"Confirmed","cod":250,"weight":"1kg",'
    '"createdAt":"2023-06-02T09:19:00Z",'
    '"summary":[{"title":"Customer Details","lines":["Mr. John Deo"]}],'
    '"remarks":['
    '{"author":"X","text":"old","tags":[],"readBy":0,"createdAt":"2023-06-01T00:00:00Z"},'
    '{"author":"Y","text":"new","tags":["T"],"readBy":2,"createdAt":"2023-06-08T00:00:00Z"}'
    ']}';

void main() {
  late FakeHttpAdapter adapter;

  OrdersRepository build(List<FakeHandler> responses, {StatusReader? reader}) {
    adapter = FakeHttpAdapter(responses);
    return OrdersRepository(
      apiClient: ApiClient(baseUrl: 'https://mock.test', adapter: adapter),
      readStatuses: reader ?? (_) async => {},
    );
  }

  T value<T>(Result<T> result) => switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw TestFailure('Expected Ok, got $failure'),
  };

  test(
    'a fast order response waits for sign-in before reading live status',
    () async {
      final ready = Completer<Result<void>>();
      final waiting = Completer<void>();
      var reads = 0;
      final repository = OrdersRepository(
        apiClient: ApiClient(
          baseUrl: 'https://mock.test',
          adapter: FakeHttpAdapter([jsonResponse(200, _body)]),
        ),
        firebaseReady: () {
          waiting.complete();
          return ready.future;
        },
        readStatuses: (ids) async {
          reads++;
          return {ids.single: 'Delivered'};
        },
      );
      final pending = repository.fetchOrder('A');
      await waiting.future;
      expect(reads, 0);
      ready.complete(const Ok(null));
      expect(value(await pending).status, 'Delivered');
      expect(reads, 1);
    },
  );

  test('every listed order has a matching detail example', () async {
    final repository = build([jsonResponse(200, _example('/orders'))]);
    final orders = value(await repository.fetchOrders());
    expect(orders, isNotEmpty);
    for (final order in orders) {
      final path = '/orders/${order.id}';
      final detailRepository = build([jsonResponse(200, _example(path))]);
      final detail = value(await detailRepository.fetchOrder(order.id));
      expect(adapter.requests.single.options.path, path);
      expect(detail.id, order.id);
      expect(detail.orderHistory.first.title, order.status);
      expect(detail.invoiceHistory.last.lines, contains('INV-${order.id}'));
      expect(OrderDetail.fromJson(detail.toJson()), detail);
      expect(detail.status, order.status, reason: order.id);
    }
  });

  test(
    'the CF0003034 example parses with three remarks newest first',
    () async {
      final repository = build([
        jsonResponse(200, _example('/orders/CF0003034')),
      ]);
      final detail = value(await repository.fetchOrder('CF0003034'));
      expect(adapter.requests.single.options.path, '/orders/CF0003034');
      expect(detail.status, 'Confirmed');
      expect(detail.cod, 250);
      expect(detail.summary.map((block) => block.title), [
        'Merchant Details',
        'Customer Details',
      ]);
      expect(detail.remarks, hasLength(3));
      final times = detail.remarks.map((remark) => remark.createdAt).toList();
      expect(times, [...times]..sort((a, b) => b.compareTo(a)));
      expect(detail.remarks.first.text, 'Stock sold out');
    },
  );

  test('the CFC0060300 example is Cancelled with no remarks', () async {
    final repository = build([
      jsonResponse(200, _example('/orders/CFC0060300')),
    ]);
    final detail = value(await repository.fetchOrder('CFC0060300'));
    expect(detail.status, 'Cancelled');
    expect(detail.remarks, isEmpty);
  });

  test('the live status replaces the mock status for that order', () async {
    late List<String> asked;
    final repository = build(
      [jsonResponse(200, _body)],
      reader: (ids) async {
        asked = ids;
        return {'A': 'Delivered'};
      },
    );
    expect(value(await repository.fetchOrder('A')).status, 'Delivered');
    expect(asked, ['A']);
  });

  test('a failed status read keeps the mock status', () async {
    final repository = build([
      jsonResponse(200, _body),
    ], reader: (_) async => throw StateError('offline'));
    expect(value(await repository.fetchOrder('A')).status, 'Confirmed');
  });

  test('a failed status read keeps the last live status', () async {
    var online = true;
    final repository = build(
      [jsonResponse(200, _body), jsonResponse(200, _body)],
      reader: (_) async =>
          online ? {'A': 'Delivered'} : throw StateError('offline'),
    );
    expect(value(await repository.fetchOrder('A')).status, 'Delivered');
    online = false;
    expect(value(await repository.fetchOrder('A')).status, 'Delivered');
  });

  test('a failed status read shows the status from a push', () async {
    final repository = build([
      jsonResponse(200, _body),
    ], reader: (_) async => throw StateError('offline'));
    repository.notePushedStatus('A', 'Delivered');
    expect(value(await repository.fetchOrder('A')).status, 'Delivered');
  });

  test('pushed statuses are gone after the session ends', () async {
    final repository = build([
      jsonResponse(200, _body),
    ], reader: (_) async => throw StateError('offline'));
    repository.notePushedStatus('A', 'Delivered');
    repository.clearSessionData();
    expect(value(await repository.fetchOrder('A')).status, 'Confirmed');
  });

  test('a body for another order is not found', () async {
    final repository = build([jsonResponse(200, _body)]);
    expect(
      await repository.fetchOrder('B'),
      const Err<OrderDetail>(NotFoundFailure()),
    );
  });

  test('HTTP 404 is not found and offline is a network failure', () async {
    final repository = build([jsonResponse(404, '{}'), offline]);
    expect(
      await repository.fetchOrder('A'),
      const Err<OrderDetail>(NotFoundFailure()),
    );
    expect(
      await repository.fetchOrder('A'),
      const Err<OrderDetail>(NetworkFailure()),
    );
  });

  for (final body in [
    '[]',
    '{"id":"A"}',
    _body.replaceFirst('"cod":250', '"cod":"250"'),
    _body.replaceFirst('"tags":[]', '"tags":[1]'),
    _body.replaceFirst('2023-06-02T09:19:00Z', 'yesterday'),
  ]) {
    test('rejects a malformed body: $body', () async {
      expect(
        await build([jsonResponse(200, body)]).fetchOrder('A'),
        const Err<OrderDetail>(UnknownFailure()),
      );
    });
  }

  test(
    'an added remark joins its order newest first on every later load',
    () async {
      final repository = build([
        jsonResponse(200, _body),
        jsonResponse(200, _body),
        jsonResponse(200, _body.replaceAll('"A"', '"B"')),
      ]);
      final remark = Remark(
        author: 'Iphone Store',
        text: 'Customer asked for evening delivery',
        createdAt: DateTime.utc(2023, 6, 9),
      );
      expect(await repository.addRemark('A', remark), Ok(remark));

      final first = value(await repository.fetchOrder('A'));
      expect(first.remarks.map((r) => r.text), [
        'Customer asked for evening delivery',
        'new',
        'old',
      ]);
      // A second load, as when the sheet is closed and reopened.
      expect(value(await repository.fetchOrder('A')).remarks.first, remark);
      // Other orders are untouched.
      expect(value(await repository.fetchOrder('B')).remarks, hasLength(2));
    },
  );

  test('added remarks are gone after the session ends', () async {
    final repository = build([jsonResponse(200, _body)]);
    await repository.addRemark(
      'A',
      Remark(author: 'Iphone Store', text: 'Hi', createdAt: DateTime.utc(2024)),
    );
    repository.clearSessionData();
    expect(value(await repository.fetchOrder('A')).remarks.map((r) => r.text), [
      'new',
      'old',
    ]);
  });

  test('OrderDetail and Remark round-trip through JSON', () {
    final json = jsonDecode(_body) as Map<String, Object?>;
    final detail = OrderDetail.fromJson(json);
    expect(OrderDetail.fromJson(detail.toJson()), detail);
    expect(detail.remarks.last.tags, ['T']);
  });

  test('newestFirst sorts by time and keeps ties in order', () {
    final at = DateTime.utc(2023);
    final a = Remark(author: 'A', text: 'a', createdAt: at);
    final b = Remark(author: 'B', text: 'b', createdAt: at);
    final c = Remark(author: 'C', text: 'c', createdAt: DateTime.utc(2024));
    expect(newestFirst([a, b, c]), [c, a, b]);
  });
}
