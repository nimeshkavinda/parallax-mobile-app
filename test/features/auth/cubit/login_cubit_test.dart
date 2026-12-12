import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/features/auth/cubit/login_cubit.dart';
import 'package:parallax_mobile_app/features/auth/cubit/login_state.dart';

void main() {
  group('LoginCubit', () {
    test('starts empty, obscured, unticked, idle and with no errors', () {
      final state = LoginCubit().state;
      expect(state, const LoginState());
      expect(state.obscurePassword, isTrue);
      expect(state.emailError, isNull);
      expect(state.passwordError, isNull);
    });

    blocTest<LoginCubit, LoginState>(
      'typing before the first submit shows no errors',
      build: LoginCubit.new,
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
      build: LoginCubit.new,
      act: (cubit) => cubit.submit(),
      expect: () => [const LoginState(submitAttempted: true)],
      verify: (cubit) {
        expect(cubit.state.emailError, 'Enter your email.');
        expect(cubit.state.passwordError, 'Enter your password.');
      },
    );

    blocTest<LoginCubit, LoginState>(
      'bad email with a password shows only the email error',
      build: LoginCubit.new,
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
      build: LoginCubit.new,
      act: (cubit) => cubit
        ..submit()
        ..emailChanged('nadeesha@iphonestore.lk'),
      verify: (cubit) {
        expect(cubit.state.emailError, isNull);
        expect(cubit.state.passwordError, 'Enter your password.');
      },
    );

    blocTest<LoginCubit, LoginState>(
      'valid submit becomes submitted',
      build: LoginCubit.new,
      act: (cubit) => cubit
        ..emailChanged('nadeesha@iphonestore.lk')
        ..passwordChanged('secret')
        ..submit(),
      verify: (cubit) {
        expect(cubit.state.submission, const LoginSubmitted());
        expect(cubit.state.emailError, isNull);
        expect(cubit.state.passwordError, isNull);
      },
    );

    blocTest<LoginCubit, LoginState>(
      'editing a field after a valid submit resets the submission to idle',
      build: LoginCubit.new,
      seed: () => const LoginState(
        email: 'nadeesha@iphonestore.lk',
        password: 'secret',
        submitAttempted: true,
        submission: LoginSubmitted(),
      ),
      act: (cubit) => cubit
        ..emailChanged('nadeesha@iphonestore.lk')
        ..passwordChanged('')
        ..passwordChanged('secret')
        ..submit(),
      expect: () => [
        const LoginState(
          email: 'nadeesha@iphonestore.lk',
          password: 'secret',
          submitAttempted: true,
        ),
        const LoginState(
          email: 'nadeesha@iphonestore.lk',
          submitAttempted: true,
        ),
        const LoginState(
          email: 'nadeesha@iphonestore.lk',
          password: 'secret',
          submitAttempted: true,
        ),
        const LoginState(
          email: 'nadeesha@iphonestore.lk',
          password: 'secret',
          submitAttempted: true,
          submission: LoginSubmitted(),
        ),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'eye toggle shows, then hides the password',
      build: LoginCubit.new,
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
      build: LoginCubit.new,
      act: (cubit) => cubit.rememberMeChanged(true),
      expect: () => [const LoginState(rememberMe: true)],
    );
  });
}
