import 'package:dio/dio.dart';

import '../errors/app_failure.dart';

/// Maps a [DioException] to the [AppFailure] the user should see.
///
/// Lives next to `ApiClient` so every repository shares one mapping.
/// Timeouts and connection errors are network failures. A bad response
/// maps by status code: 401 unauthorized, 403 permission, 404 not found,
/// 5xx server. Everything else, including a body that is not valid JSON,
/// is unknown.
AppFailure failureFromDio(DioException error) {
  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => const NetworkFailure(),
    DioExceptionType.badResponse => _failureFromStatus(
      error.response?.statusCode,
    ),
    _ => const UnknownFailure(),
  };
}

AppFailure _failureFromStatus(int? status) {
  return switch (status) {
    401 => const UnauthorizedFailure(),
    403 => const PermissionFailure(),
    404 => const NotFoundFailure(),
    final int code when code >= 500 => const ServerFailure(),
    _ => const UnknownFailure(),
  };
}
