import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/network/dio_failure.dart';

final _options = RequestOptions(path: '/auth/login');

DioException _ofType(DioExceptionType type) =>
    DioException(requestOptions: _options, type: type);

DioException _status(int code) => DioException.badResponse(
  statusCode: code,
  requestOptions: _options,
  response: Response<Object?>(requestOptions: _options, statusCode: code),
);

void main() {
  group('failureFromDio', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.connectionError,
    ]) {
      test('$type is a network failure', () {
        expect(failureFromDio(_ofType(type)), const NetworkFailure());
      });
    }

    final statuses = <int, AppFailure>{
      401: const UnauthorizedFailure(),
      403: const PermissionFailure(),
      404: const NotFoundFailure(),
      500: const ServerFailure(),
      503: const ServerFailure(),
      400: const UnknownFailure(),
      418: const UnknownFailure(),
    };
    statuses.forEach((code, failure) {
      test('status $code maps to ${failure.runtimeType}', () {
        expect(failureFromDio(_status(code)), failure);
      });
    });

    for (final type in [
      DioExceptionType.cancel,
      DioExceptionType.badCertificate,
      DioExceptionType.unknown,
    ]) {
      test('$type is unknown', () {
        expect(failureFromDio(_ofType(type)), const UnknownFailure());
      });
    }
  });
}
