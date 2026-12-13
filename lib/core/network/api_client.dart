import 'package:dio/dio.dart';

/// The one HTTP client for the Postman Mock Server.
///
/// Wraps a single Dio instance with the mock base URL and fixed timeouts.
/// After login, [setToken] makes every request carry
/// `Authorization: Bearer <token>`. Only repositories use this class; it
/// throws [DioException] and the calling repository maps that to an
/// `AppFailure` with `failureFromDio`.
class ApiClient {
  /// Creates the client for [baseUrl], the `MOCK_BASE_URL` config value.
  ///
  /// Tests pass an [adapter] to answer requests without a network.
  ApiClient({required String baseUrl, HttpClientAdapter? adapter})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: timeout,
          sendTimeout: timeout,
          receiveTimeout: timeout,
          contentType: Headers.jsonContentType,
          // A malformed error body must not mask the HTTP status.
          receiveDataWhenStatusError: false,
        ),
      ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _token;
          if (token != null && options.path != loginPath) {
            options.extra['generation'] = _generation;
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401 &&
              _token != null &&
              error.requestOptions.extra['generation'] == _generation) {
            setToken(null);
            onExpired?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  /// Connect, send and receive timeout for every request.
  static const Duration timeout = Duration(seconds: 15);

  /// Login failures concern credentials and cannot expire a session.
  static const loginPath = '/auth/login';

  /// Called once for an unauthorized response in the active session.
  void Function()? onExpired;

  int _generation = 0;
  final Dio _dio;
  String? _token;

  /// The base URL every request is sent to.
  String get baseUrl => _dio.options.baseUrl;

  /// Changes whenever the token is set or cleared, so a caller can tell
  /// that a response arrived after the session it was sent for had ended.
  int get session => _generation;

  /// Sets the session token sent as a bearer header. Null stops sending it.
  void setToken(String? token) {
    _generation++;
    _token = token;
  }

  /// Sends a POST to [path] with a JSON [data] body and extra [headers].
  ///
  /// Throws [DioException] on a network error, a non-2xx status or a body
  /// that is not valid JSON.
  Future<Response<Object?>> post(
    String path, {
    Object? data,
    Map<String, String>? headers,
  }) {
    return _dio.post<Object?>(
      path,
      data: data,
      options: Options(headers: headers),
    );
  }

  /// Sends a GET to [path] with optional [queryParameters]. The decoded
  /// JSON body is the response's `data`.
  ///
  /// Throws [DioException] on a network error, a non-2xx status or a body
  /// that is not valid JSON.
  Future<Response<Object?>> get(
    String path, {
    Map<String, Object?>? queryParameters,
  }) => _dio.get<Object?>(path, queryParameters: queryParameters);
}
