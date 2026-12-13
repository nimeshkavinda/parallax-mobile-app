import 'package:dio/dio.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/dio_failure.dart';
import '../../../core/result/result.dart';
import 'status_page.dart';

/// Reads the per-status statistics from the mock, one page at a time.
///
/// The only class that calls `GET /dashboard/status`. [load] returns a
/// [Result] and never throws. Nothing is cached on the device.
class StatusStatisticsRepository {
  /// Creates the repository over the shared [ApiClient].
  StatusStatisticsRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  /// Path of the status statistics endpoint on the mock.
  static const String statusPath = '/dashboard/status';

  /// Loads [page], counted from 1.
  ///
  /// The first page is requested without a query, later pages with
  /// `?page=<n>`, matching the mock's saved examples. Dio errors map
  /// through `failureFromDio`, and a body of the wrong shape is
  /// [UnknownFailure].
  Future<Result<StatusPage>> load({int page = 1}) async {
    try {
      final response = await _api.get(
        statusPath,
        queryParameters: page == 1 ? null : {'page': page},
      );
      final data = response.data;
      if (data is! Map<String, Object?>) {
        throw const FormatException('Status body is not a JSON object.');
      }
      return Ok(StatusPage.fromJson(data));
    } on DioException catch (error) {
      return Err(failureFromDio(error));
    } on FormatException {
      return const Err(UnknownFailure());
    } on TypeError {
      return const Err(UnknownFailure());
    }
  }
}
