import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/local_store.dart';
import 'package:parallax_mobile_app/core/network/api_client.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_repository.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_snapshot.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/memory_store.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MemoryStore store;

  setUp(() => store = MemoryStore());

  DashboardRepository build(List<FakeHandler> handlers) => DashboardRepository(
    apiClient: ApiClient(
      baseUrl: 'https://mock.test',
      adapter: FakeHttpAdapter(handlers),
    ),
    store: store,
  );

  group('DashboardRepository.load', () {
    test('returns fresh stats and caches them', () async {
      final result = await build([jsonResponse(200, demoDashboardBody)]).load();

      expect(result, const Ok(DashboardSnapshot(demoStats, fromCache: false)));
      final cached = jsonDecode(store.cache[LocalStore.dashboard]!);
      expect(cached, demoStats.toJson());
    });

    test('a response that outlives its session is not cached', () async {
      late final ApiClient api;
      api = ApiClient(
        baseUrl: 'https://mock.test',
        adapter: FakeHttpAdapter([
          (options) {
            api.setToken(null);
            return jsonResponse(200, demoDashboardBody)(options);
          },
        ]),
      )..setToken('token');

      final result = await DashboardRepository(
        apiClient: api,
        store: store,
      ).load();

      expect(result, const Ok(DashboardSnapshot(demoStats, fromCache: false)));
      expect(store.cache[LocalStore.dashboard], isNull);
    });

    test('asks for GET /dashboard', () async {
      final adapter = FakeHttpAdapter([jsonResponse(200, demoDashboardBody)]);
      await DashboardRepository(
        apiClient: ApiClient(baseUrl: 'https://mock.test', adapter: adapter),
        store: store,
      ).load();

      expect(adapter.requests.single.options.method, 'GET');
      expect(adapter.requests.single.options.path, '/dashboard');
    });

    test('a failed cache write still returns the fresh stats', () async {
      store.failCacheWrite = true;
      final result = await build([jsonResponse(200, demoDashboardBody)]).load();

      expect(result, const Ok(DashboardSnapshot(demoStats, fromCache: false)));
    });

    test('offline with a cache returns the cached stats', () async {
      store.cache[LocalStore.dashboard] = demoDashboardBody;
      final result = await build([offline]).load();

      expect(result, const Ok(DashboardSnapshot(demoStats, fromCache: true)));
    });

    test('a bad body with a cache returns the cached stats', () async {
      store.cache[LocalStore.dashboard] = demoDashboardBody;
      final result = await build([jsonResponse(200, '{"orders":{}}')]).load();

      expect(result, const Ok(DashboardSnapshot(demoStats, fromCache: true)));
    });

    test('offline with no cache is a network failure', () async {
      final result = await build([offline]).load();

      expect(result, const Err<DashboardSnapshot>(NetworkFailure()));
    });

    test('a server error with no cache is a server failure', () async {
      final result = await build([jsonResponse(500, '{}')]).load();

      expect(result, const Err<DashboardSnapshot>(ServerFailure()));
    });

    test('a body of the wrong shape with no cache is unknown', () async {
      final result = await build([jsonResponse(200, '[1, 2]')]).load();

      expect(result, const Err<DashboardSnapshot>(UnknownFailure()));
    });

    for (final (name, text) in [
      ('malformed JSON', '{"orders": '),
      ('JSON of the wrong shape', '{"orders": 1}'),
      ('a JSON list', '[]'),
    ]) {
      test('a cache holding $name counts as no cache', () async {
        store.cache[LocalStore.dashboard] = text;
        final result = await build([offline]).load();

        expect(result, const Err<DashboardSnapshot>(NetworkFailure()));
      });
    }
  });
}
