import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/auth/cubit/login_cubit.dart';
import 'package:parallax_mobile_app/features/auth/cubit/login_state.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_session.dart';

import '../../../helpers/mocks.dart';

const _email = 'nadeesha@iphonestore.lk';

const _filled = LoginState(email: _email, password: 'demo1234');

void main() {
  late MockAuthRepository auth;

  setUp(() => auth = MockAuthRepository());

  LoginCubit build() => LoginCubit(authRepository: auth);

  void answerLogin(Result<AuthSession> result) {
    when(
      () => auth.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => result);
  }

  group('LoginCubit', () {
    test('starts empty, obscured, unticked, idle and with no errors', () {
      final state = build().state;
      expect(state, const LoginState());
      expect(state.obscurePassword, isTrue);
      expect(state.emailError, isNull);
      expect(state.passwordError, isNull);
    });

    blocTest<LoginCubit, LoginState>(
      'typing before the first submit shows no errors',
      build: build,
      act: (cubit) => cubit
        ..emailChanged('nadeesha@')
        ..passwordChanged(''),
      verify: (cubit) {
        expect(cubit.state.emailError, isNull);
        expect(cubit.state.passwordError, isNull);
      },
    );

    blocTest<LoginCubit, LoginState>(
      'empty submit shows both errors and stays idle',
      build: build,
      act: (cubit) => cubit.submit(),
      expect: () => [const LoginState(submitAttempted: true)],
      verify: (cubit) {
        expect(cubit.state.emailError, 'Enter your email.');
        expect(cubit.state.passwordError, 'Enter your password.');
      },
    );

    blocTest<LoginCubit, LoginState>(
      'bad email with a password shows only the email error',
      build: build,
      act: (cubit) => cubit
        ..emailChanged('nadeesha@')
        ..passwordChanged('secret')
        ..submit(),
      verify: (cubit) {
        expect(cubit.state.emailError, 'Enter a valid email.');
        expect(cubit.state.passwordError, isNull);
        expect(cubit.state.submission, const LoginIdle());
      },
    );

    blocTest<LoginCubit, LoginState>(
      'after a failed submit, a valid email clears its error live',
      build: build,
      act: (cubit) => cubit
        ..submit()
        ..emailChanged('nadeesha@iphonestore.lk'),
      verify: (cubit) {
        expect(cubit.state.emailError, isNull);
        expect(cubit.state.passwordError, 'Enter your password.');
      },
    );

    blocTest<LoginCubit, LoginState>(
      'valid submit logs in with the trimmed email and succeeds',
      setUp: () => answerLogin(const Ok(demoSession)),
      build: build,
      seed: () => const LoginState(email: ' $_email ', password: 'demo1234'),
      act: (cubit) => cubit.submit(),
      expect: () => [
        const LoginState(
          email: ' $_email ',
          password: 'demo1234',
          submitAttempted: true,
          submission: LoginSubmitting(),
        ),
        const LoginState(
          email: ' $_email ',
          password: 'demo1234',
          submitAttempted: true,
          submission: LoginSucceeded(demoSession),
        ),
      ],
      verify: (_) =>
          verify(() => auth.login(email: _email, password: 'demo1234'))
              .called(1),
    );

    final failures = <String, AppFailure>{
      '401': const UnauthorizedFailure(),
      'network': const NetworkFailure(),
      'server': const ServerFailure(),
    };
    failures.forEach((name, failure) {
      blocTest<LoginCubit, LoginState>(
        '$name failure ends in LoginFailed and keeps the email',
        setUp: () => answerLogin(Err(failure)),
        build: build,
        seed: () => _filled,
        act: (cubit) => cubit.submit(),
        expect: () => [
          _filled.copyWith(
            submitAttempted: true,
            submission: const LoginSubmitting(),
          ),
          _filled.copyWith(
            submitAttempted: true,
            submission: LoginFailed(failure),
          ),
        ],
      );
    });

    blocTest<LoginCubit, LoginState>(
      'an invalid form sends no request',
      build: build,
      act: (cubit) => cubit.submit(),
      verify: (_) => verifyNever(
        () => auth.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ),
    );

    test('a second submit while submitting is ignored', () async {
      final pending = Completer<Result<AuthSession>>();
      when(
        () => auth.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) => pending.future);
      final cubit = build()..emit(_filled);
      addTearDown(cubit.close);

      final first = cubit.submit();
      cubit.rememberMeChanged(true);
      await cubit.submit();
      expect(cubit.state.submission, const LoginSubmitting());

      pending.complete(const Ok(demoSession));
      await first;

      expect(cubit.state.submission, const LoginSucceeded(demoSession));
      verify(() => auth.login(email: _email, password: 'demo1234')).called(1);
    });

    blocTest<LoginCubit, LoginState>(
      'editing a field while submitting keeps the submission',
      build: build,
      seed: () => _filled.copyWith(
        submitAttempted: true,
        submission: const LoginSubmitting(),
      ),
      act: (cubit) => cubit.emailChanged('other@iphonestore.lk'),
      expect: () => [
        const LoginState(
          email: 'other@iphonestore.lk',
          password: 'demo1234',
          submitAttempted: true,
          submission: LoginSubmitting(),
        ),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'editing a field after a failure resets the submission to idle',
      build: build,
      seed: () => _filled.copyWith(
        submitAttempted: true,
        submission: const LoginFailed(UnauthorizedFailure()),
      ),
      act: (cubit) => cubit
        ..emailChanged(_email)
        ..passwordChanged(''),
      expect: () => [
        _filled.copyWith(submitAttempted: true),
        const LoginState(email: _email, submitAttempted: true),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'eye toggle shows, then hides the password',
      build: build,
      act: (cubit) => cubit
        ..toggleObscurePassword()
        ..toggleObscurePassword(),
      expect: () => [
        const LoginState(obscurePassword: false),
        const LoginState(),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'Remember me records the tick',
      build: build,
      act: (cubit) => cubit.rememberMeChanged(true),
      expect: () => [const LoginState(rememberMe: true)],
    );
  });
}
