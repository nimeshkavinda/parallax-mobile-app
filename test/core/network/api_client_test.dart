import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/network/api_client.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  test('only the first current non-login 401 expires a session', () async {
    final sent = Completer<void>();
    final lateResponse = Completer<ResponseBody>();
    final unauthorized = jsonResponse(401, '{}');
    final adapter = FakeHttpAdapter([
      (_) {
        sent.complete();
        return lateResponse.future;
      },
      unauthorized,
      unauthorized,
      unauthorized,
    ]);
    var expired = 0;
    final api = ApiClient(baseUrl: 'https://mock.test', adapter: adapter)
      ..onExpired = () {
        expired++;
      }
      ..setToken('same');

    Future<void> rejected(String path) =>
        expectLater(api.post(path), throwsA(isA<DioException>()));
    final old = rejected('/orders');
    await sent.future;
    api.setToken(null);
    api.setToken('same');
    lateResponse.complete(ResponseBody.fromString('{}', 401));
    await old;
    await rejected('/auth/login');
    expect(expired, 0);
    await Future.wait([rejected('/orders'), rejected('/dashboard')]);
    expect(expired, 1);
  });
}
