import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A recorded request: its options and the raw body text.
typedef SentRequest = ({RequestOptions options, String body});

/// Answers one request. Return a [ResponseBody] or throw a [DioException].
typedef FakeHandler = FutureOr<ResponseBody> Function(RequestOptions options);

/// An [HttpClientAdapter] that answers from [handlers] in order and records
/// every request, so tests run the real Dio pipeline without a network.
class FakeHttpAdapter implements HttpClientAdapter {
  /// Creates the adapter. Each request uses the next handler.
  FakeHttpAdapter(this.handlers);

  /// Handlers, used one per request in order.
  final List<FakeHandler> handlers;

  /// Requests seen so far, oldest first.
  final List<SentRequest> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
    }
    requests.add((options: options, body: utf8.decode(bytes)));
    return handlers[requests.length - 1](options);
  }

  @override
  void close({bool force = false}) {}
}

/// A JSON response with [status] and the raw [body] text.
FakeHandler jsonResponse(int status, String body) =>
    (_) => ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

/// A handler that fails as if the device were offline.
ResponseBody offline(RequestOptions options) =>
    throw DioException.connectionError(
      requestOptions: options,
      reason: 'offline',
    );
