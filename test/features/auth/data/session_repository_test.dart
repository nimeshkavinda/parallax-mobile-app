import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/local_store.dart';
import 'package:parallax_mobile_app/core/network/api_client.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_session.dart';
import 'package:parallax_mobile_app/features/auth/data/session_repository.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/memory_store.dart';
import '../../../helpers/mocks.dart';

class _Firebase extends Mock implements FirebaseAuth {}

class _Credential extends Fake implements UserCredential {}

void main() {
  late MemoryStore disk;
  late _Firebase firebase;
  late ApiClient api;
  late FakeHttpAdapter adapter;
  SessionRepository build() =>
      SessionRepository(apiClient: api, store: disk, firebase: firebase);

  setUp(() {
    disk = MemoryStore();
    firebase = _Firebase();
    when(firebase.signOut).thenAnswer((_) async {});
    adapter = FakeHttpAdapter([jsonResponse(200, '{}')]);
    api = ApiClient(baseUrl: 'https://mock.test', adapter: adapter);
  });

  test('remembered login restores the profile and outbound bearer', () async {
    await build().start(demoSession, rememberMe: true);
    expect(jsonDecode(disk.record!), demoSession.toJson());
    expect(await build().restore(), const Ok<AuthSession?>(demoSession));
    await api.post('/orders');
    expect(
      adapter.requests.single.options.headers['Authorization'],
      'Bearer ${demoSession.token}',
    );
  });

  test('unchecked login removes an older record', () async {
    disk.cache[LocalStore.inbox] = 'old';
    disk.record = 'old';
    await build().start(demoSession, rememberMe: false);
    expect(await build().restore(), const Ok<AuthSession?>(null));
    expect(disk.cache, isEmpty);
    verify(firebase.signOut).called(1);
  });

  test('a failed save cannot expose a previous login', () async {
    disk.record = jsonEncode(demoSession.toJson());
    disk.failSave = true;
    disk.failDelete = true;
    api.setToken(demoSession.token);
    expect(
      await build().start(demoSession, rememberMe: true),
      const Err<void>(SessionCleanupFailure()),
    );
    expect(disk.pending, isTrue);
    disk.failDelete = false;
    expect(await build().restore(), const Ok<AuthSession?>(null));
    await api.post('/orders');
    expect(
      adapter.requests.single.options.headers,
      isNot(contains('Authorization')),
    );
  });

  test('read errors and malformed records never install a bearer', () async {
    disk.record = '{"token": "x"}';
    expect(
      await build().restore(),
      const Err<AuthSession?>(SessionReadFailure()),
    );
    disk.failRead = true;
    expect(
      await build().restore(),
      const Err<AuthSession?>(SessionReadFailure()),
    );
    await api.post('/orders');
    expect(
      adapter.requests.single.options.headers,
      isNot(contains('Authorization')),
    );
  });

  test(
    'failed deletion leaves a durable logout and retries on every launch',
    () async {
      disk.cache.addAll({
        LocalStore.inbox: 'messages',
        LocalStore.dashboard: 'stats',
      });
      disk.record = jsonEncode(demoSession.toJson());
      await build().restore();
      disk.failDelete = true;
      expect(await build().logout(), const Err<void>(SessionCleanupFailure()));
      expect(disk.cache, isEmpty);
      verify(firebase.signOut).called(1);
      expect(disk.pending, isTrue);
      expect(disk.record, isNotNull);
      expect(
        await build().restore(),
        const Err<AuthSession?>(SessionCleanupFailure()),
      );
      await api.post('/orders');
      expect(
        adapter.requests.single.options.headers,
        isNot(contains('Authorization')),
      );
      disk.failDelete = false;
      expect(await build().restore(), const Ok<AuthSession?>(null));
      expect(disk.record, isNull);
      expect(disk.pending, isFalse);
    },
  );

  test(
    'logout waits for late Firebase sign-in while clearing local data',
    () async {
      final pending = Completer<UserCredential>();
      when(firebase.signInAnonymously).thenAnswer((_) => pending.future);
      final repo = build();
      await repo.start(demoSession, rememberMe: true);
      unawaited(repo.signInAnonymously());
      final logout = repo.logout();
      await Future<void>.delayed(Duration.zero);
      expect(disk.record, isNull);
      verifyNever(firebase.signOut);
      pending.complete(_Credential());
      expect(await logout, const Ok<void>(null));
      verify(firebase.signOut).called(1);
    },
  );

  test(
    'anonymous failure returns a result without leaking the exception',
    () async {
      when(firebase.signInAnonymously).thenThrow(Exception());
      expect(
        await build().signInAnonymously(),
        const Err<void>(UnknownFailure()),
      );
    },
  );
}
