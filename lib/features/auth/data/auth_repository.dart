import 'package:dio/dio.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/dio_failure.dart';
import '../../../core/result/result.dart';
import 'auth_session.dart';

/// Signs the merchant in against the mock backend.
///
/// The only class that calls the login endpoint. Every method returns a
/// [Result] and never throws, so Cubits handle failures with a `switch`.
class AuthRepository {
  /// Creates the repository over the shared [ApiClient].
  AuthRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  /// Path of the login endpoint on the mock.
  static const String loginPath = ApiClient.loginPath;

  /// Header that makes the Postman mock pick the example whose request
  /// body matches, so the wrong password gets the 401 example.
  static const Map<String, String> mockMatchBodyHeader = {
    'x-mock-match-request-body': 'true',
  };

  /// Logs in with [email] and [password].
  ///
  /// On success the token is set on the [ApiClient], so later requests
  /// carry it. A 401 becomes [UnauthorizedFailure], an unreadable body
  /// [UnknownFailure], and other errors map through `failureFromDio`.
  /// A 404 also becomes [UnauthorizedFailure]: the mock answers 404 when
  /// no saved example matches the body, which means the credentials are
  /// not known.
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _api.post(
        loginPath,
        data: {'email': email, 'password': password},
        headers: mockMatchBodyHeader,
      );
      final data = response.data;
      if (data is! Map<String, Object?>) {
        throw const FormatException('Login body is not a JSON object.');
      }
      final session = AuthSession.fromJson(data);
      _api.setToken(session.token);
      return Ok(session);
    } on DioException catch (error) {
      return switch (failureFromDio(error)) {
        NotFoundFailure() => const Err(UnauthorizedFailure()),
        final failure => Err(failure),
      };
    } on FormatException {
      return const Err(UnknownFailure());
    } on TypeError {
      return const Err(UnknownFailure());
    }
  }
}
