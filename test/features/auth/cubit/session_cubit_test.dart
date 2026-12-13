import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/push/push_service.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_session.dart';
import 'package:parallax_mobile_app/features/auth/cubit/session_cubit.dart';
import 'package:parallax_mobile_app/features/auth/cubit/session_state.dart';

import '../../../helpers/mocks.dart';

class _Push extends Mock implements PushService {}

void main() {
  late MockSessionRepository auth;

  setUp(() {
    auth = MockSessionRepository();
  });

  SessionCubit build() => SessionCubit(auth);

  group('SessionCubit', () {
    test('starts signed out', () {
      expect(build().state, const SessionSignedOut());
    });

    blocTest<SessionCubit, SessionState>(
      'restore opens Dashboard despite anonymous failure',
      build: () {
        when(auth.restore)
            .thenAnswer((_) async => const Ok<AuthSession?>(demoSession));
        when(auth.signInAnonymously)
            .thenAnswer((_) async => const Err(UnknownFailure()));
        return build();
      },
      act: (cubit) => cubit.restore(),
      expect: () => [const SessionSignedIn(demoMerchant)],
      verify: (_) => verify(auth.signInAnonymously).called(1),
    );

    for (final remember in [true, false]) {
      blocTest<SessionCubit, SessionState>(
        'signs in with Remember me set to $remember',
        build: build,
        act: (cubit) => cubit.signedIn(demoSession, rememberMe: remember),
        expect: () => [const SessionSignedIn(demoMerchant)],
        verify: (_) {
          verify(() => auth.start(demoSession, rememberMe: remember)).called(1);
          verify(auth.signInAnonymously).called(1);
        },
      );
    }

    blocTest<SessionCubit, SessionState>(
      'expiry removes access immediately and explains the next login',
      build: build,
      seed: () => const SessionSignedIn(demoMerchant),
      act: (cubit) => cubit.expire(),
      expect: () => [
        const SessionSignedOut(cleaning: true, failure: SessionExpired()),
        const SessionSignedOut(failure: SessionExpired()),
      ],
      verify: (_) => verify(auth.logout).called(1),
    );

    blocTest<SessionCubit, SessionState>(
      'logout drops the token through the repository and signs out',
      build: build,
      seed: () => const SessionSignedIn(demoMerchant),
      act: (cubit) => cubit.logout(),
      expect: () => [
        const SessionSignedOut(cleaning: true),
        const SessionSignedOut(),
      ],
      verify: (_) => verify(() => auth.logout()).called(1),
    );
  });

  group('SessionCubit push topic', () {
    late _Push push;

    setUp(() {
      push = _Push();
      when(() => push.setMerchant(any())).thenAnswer((_) async {});
    });

    SessionCubit withPush() => SessionCubit(auth, push: push);

    blocTest<SessionCubit, SessionState>(
      'login subscribes to the merchant topic',
      build: withPush,
      act: (cubit) => cubit.signedIn(demoSession),
      expect: () => [const SessionSignedIn(demoMerchant)],
      verify: (_) => verify(() => push.setMerchant('MC-0002')).called(1),
    );

    blocTest<SessionCubit, SessionState>(
      'restore subscribes to the merchant topic',
      build: () {
        when(auth.restore)
            .thenAnswer((_) async => const Ok<AuthSession?>(demoSession));
        return withPush();
      },
      act: (cubit) => cubit.restore(),
      expect: () => [const SessionSignedIn(demoMerchant)],
      verify: (_) => verify(() => push.setMerchant('MC-0002')).called(1),
    );

    for (final result in [
      const Ok<AuthSession?>(null),
      const Err<AuthSession?>(SessionReadFailure()),
    ]) {
      blocTest<SessionCubit, SessionState>(
        'restore clears the previous topic when it returns $result',
        build: () {
          when(auth.restore).thenAnswer((_) async => result);
          return withPush();
        },
        act: (cubit) => cubit.restore(),
        verify: (_) => verify(() => push.setMerchant(null)).called(1),
      );
    }

    blocTest<SessionCubit, SessionState>(
      'logout unsubscribes from the merchant topic',
      build: withPush,
      seed: () => const SessionSignedIn(demoMerchant),
      act: (cubit) => cubit.logout(),
      expect: () => [
        const SessionSignedOut(cleaning: true),
        const SessionSignedOut(),
      ],
      verify: (_) => verify(() => push.setMerchant(null)).called(1),
    );

    blocTest<SessionCubit, SessionState>(
      'logout while signed out makes no topic call',
      build: withPush,
      act: (cubit) => cubit.logout(),
      verify: (_) => verifyNever(() => push.setMerchant(any())),
    );
  });
}
