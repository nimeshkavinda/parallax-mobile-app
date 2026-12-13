import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/network/api_client.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/dashboard/data/status_statistics_repository.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/mocks.dart';

void main() {
  late FakeHttpAdapter adapter;

  StatusStatisticsRepository build(List<FakeHandler> handlers) {
    adapter = FakeHttpAdapter(handlers);
    return StatusStatisticsRepository(
      apiClient: ApiClient(baseUrl: 'https://mock.test', adapter: adapter),
    );
  }

  final page1Body = jsonEncode(demoStatusPage1.toJson());
  final page2Body = jsonEncode(demoStatusPage2.toJson());

  group('StatusStatisticsRepository.load', () {
    test('page 1 asks for GET /dashboard/status with no query', () async {
      final result = await build([jsonResponse(200, page1Body)]).load();

      expect(result, const Ok(demoStatusPage1));
      final options = adapter.requests.single.options;
      expect(options.method, 'GET');
      expect(options.path, '/dashboard/status');
      expect(options.queryParameters, isEmpty);
    });

    test('page 2 asks for ?page=2', () async {
      final result = await build([jsonResponse(200, page2Body)]).load(page: 2);

      expect(result, const Ok(demoStatusPage2));
      expect(adapter.requests.single.options.uri.query, 'page=2');
    });

    test('offline is a network failure', () async {
      final result = await build([offline]).load();

      expect(result, const Err<Object>(NetworkFailure()));
    });

    test('a 500 is a server failure', () async {
      final result = await build([jsonResponse(500, '{}')]).load();

      expect(result, const Err<Object>(ServerFailure()));
    });

    test('a body of the wrong shape is an unknown failure', () async {
      final result = await build([jsonResponse(200, '{"statuses": "none"}')])
          .load();

      expect(result, const Err<Object>(UnknownFailure()));
    });

    test('a body that is not an object is an unknown failure', () async {
      final result = await build([jsonResponse(200, '[]')]).load();

      expect(result, const Err<Object>(UnknownFailure()));
    });
  });
}
