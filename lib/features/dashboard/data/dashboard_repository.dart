import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/local_store.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/dio_failure.dart';
import '../../../core/result/result.dart';
import 'dashboard_snapshot.dart';
import 'dashboard_stats.dart';

/// Reads the dashboard statistics from the mock and keeps the last good
/// response on the device.
///
/// The only class that calls `GET /dashboard`. [load] returns a [Result]
/// and never throws.
class DashboardRepository {
  /// Creates the repository over the shared [ApiClient] and device [store].
  DashboardRepository({required ApiClient apiClient, required this._store})
    : _api = apiClient;

  final ApiClient _api;
  final LocalStore _store;

  /// Path of the dashboard endpoint on the mock.
  static const String dashboardPath = '/dashboard';

  /// Loads the statistics.
  ///
  /// A good response is returned with `fromCache: false` and saved to the
  /// cache, unless the session changed while it was in flight. When the request or parsing fails, the cached
  /// response is returned with `fromCache: true`. With no usable cache the
  /// failure is returned: Dio errors map through `failureFromDio`, and a
  /// body of the wrong shape is [UnknownFailure].
  Future<Result<DashboardSnapshot>> load() async {
    final AppFailure failure;
    final session = _api.session;
    try {
      final response = await _api.get(dashboardPath);
      final data = response.data;
      if (data is! Map<String, Object?>) {
        throw const FormatException('Dashboard body is not a JSON object.');
      }
      final stats = DashboardStats.fromJson(data);
      // A response that outlives its session must not refill the cache
      // that logout just cleared.
      if (_api.session == session) await _saveCache(stats);
      return Ok(DashboardSnapshot(stats, fromCache: false));
    } on DioException catch (error) {
      failure = failureFromDio(error);
    } on FormatException {
      failure = const UnknownFailure();
    } on TypeError {
      failure = const UnknownFailure();
    }
    final cached = await _readCache();
    if (cached != null) return Ok(DashboardSnapshot(cached, fromCache: true));
    return Err(failure);
  }

  /// Saves [stats]. A failed write only costs the offline fallback, so it
  /// does not fail the load.
  Future<void> _saveCache(DashboardStats stats) async {
    try {
      await _store.writeCache(LocalStore.dashboard, jsonEncode(stats.toJson()));
    } catch (_) {}
  }

  /// Returns the cached statistics, or null when there are none or the
  /// saved text cannot be read as statistics.
  Future<DashboardStats?> _readCache() async {
    try {
      final text = await _store.readCache(LocalStore.dashboard);
      if (text == null) return null;
      final data = jsonDecode(text);
      if (data is! Map<String, Object?>) return null;
      return DashboardStats.fromJson(data);
    } catch (_) {
      return null;
    }
  }
}
