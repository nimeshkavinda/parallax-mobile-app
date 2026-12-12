import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/network/api_client.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_repository.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_session.dart';
import 'package:parallax_mobile_app/features/auth/data/merchant.dart';

import '../../../helpers/fake_http_adapter.dart';

const _baseUrl = 'https://mock.test';
const _successBody =
    '{"token":"mock-token-mc-0002","merchant":{"id":"MC-0002",'
    '"name":"Iphone Store","email":"nadeesha@iphonestore.lk"}}';
const _unauthorizedBody =
    '{"error":{"code":"invalid_credentials",'
    '"message":"Wrong email or password."}}';

const _session = AuthSession(
  token: 'mock-token-mc-0002',
  merchant: Merchant(
    id: 'MC-0002',
    name: 'Iphone Store',
    email: 'nadeesha@iphonestore.lk',
  ),
);

({AuthRepository repo, ApiClient api, FakeHttpAdapter adapter}) _build(
  List<FakeHandler> handlers,
) {
  final adapter = FakeHttpAdapter(handlers);
  final api = ApiClient(baseUrl: _baseUrl, adapter: adapter);
  return (repo: AuthRepository(apiClient: api), api: api, adapter: adapter);
}

Future<Result<AuthSession>> _login(
  AuthRepository repo, {
  String password = 'demo1234',
}) => repo.login(email: 'nadeesha@iphonestore.lk', password: password);

void main() {
  group('AuthRepository.login', () {
    test('posts the exact body and headers the mock matches on', () async {
      final t = _build([jsonResponse(200, _successBody)]);

      await _login(t.repo);

      final sent = t.adapter.requests.single;
      expect(sent.options.method, 'POST');
      expect(sent.options.uri.toString(), '$_baseUrl/auth/login');
      expect(
        sent.body,
        '{"email":"nadeesha@iphonestore.lk","password":"demo1234"}',
      );
      expect(sent.options.headers['x-mock-match-request-body'], 'true');
      expect(sent.options.contentType, 'application/json');
      expect(sent.options.headers.containsKey('Authorization'), isFalse);
    });

    test(
      '200 returns the session, then later requests carry the bearer',
      () async {
        final t = _build([
          jsonResponse(200, _successBody),
          jsonResponse(200, '{}'),
        ]);

        expect(await _login(t.repo), const Ok(_session));

        await t.api.post('/anything');
        expect(
          t.adapter.requests.last.options.headers['Authorization'],
          'Bearer mock-token-mc-0002',
        );
      },
    );

    test('401 is an unauthorized failure and sets no token', () async {
      final t = _build([
        jsonResponse(401, _unauthorizedBody),
        jsonResponse(200, '{}'),
      ]);

      expect(
        await _login(t.repo, password: 'wrong-password'),
        const Err<AuthSession>(UnauthorizedFailure()),
      );

      await t.api.post('/anything');
      expect(
        t.adapter.requests.last.options.headers.containsKey('Authorization'),
        isFalse,
      );
    });

    for (final (status, failure) in [
      (401, const UnauthorizedFailure()),
      (500, const ServerFailure()),
    ]) {
      test('a malformed error body preserves status $status', () async {
        final t = _build([jsonResponse(status, 'not JSON')]);
        expect(await _login(t.repo), Err<AuthSession>(failure));
      });
    }

    test('a blank token cannot start a session', () async {
      final body = _successBody.replaceFirst('mock-token-mc-0002', '  ');
      final t = _build([jsonResponse(200, body), jsonResponse(200, '{}')]);
      expect(await _login(t.repo), const Err<AuthSession>(UnknownFailure()));
      await t.api.post('/anything');
      expect(
        t.adapter.requests.last.options.headers.containsKey('Authorization'),
        isFalse,
      );
    });

    test('500 is a server failure', () async {
      final t = _build([jsonResponse(500, '{}')]);
      expect(await _login(t.repo), const Err<AuthSession>(ServerFailure()));
    });

    test('a connection error is a network failure', () async {
      final t = _build([offline]);
      expect(await _login(t.repo), const Err<AuthSession>(NetworkFailure()));
    });

    test('200 with a body that is not JSON is an unknown failure', () async {
      final t = _build([jsonResponse(200, 'not json')]);
      expect(await _login(t.repo), const Err<AuthSession>(UnknownFailure()));
    });

    test('200 with JSON of the wrong shape is an unknown failure', () async {
      final t = _build([jsonResponse(200, '{"token":42}')]);
      expect(await _login(t.repo), const Err<AuthSession>(UnknownFailure()));
    });
  });

  group('AuthRepository.logout', () {
    test('drops the token so later requests carry no bearer', () async {
      final t = _build([
        jsonResponse(200, _successBody),
        jsonResponse(200, '{}'),
      ]);
      await _login(t.repo);

      expect(await t.repo.logout(), isA<Ok<void>>());

      await t.api.post('/anything');
      expect(
        t.adapter.requests.last.options.headers.containsKey('Authorization'),
        isFalse,
      );
    });
  });

  test('ApiClient uses the configured base URL', () {
    expect(ApiClient(baseUrl: _baseUrl).baseUrl, _baseUrl);
  });
}
