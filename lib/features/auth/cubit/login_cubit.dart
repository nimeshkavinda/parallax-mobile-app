import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result/result.dart';
import '../data/auth_repository.dart';
import 'login_state.dart';

/// Owns the login form: field values, validation, the eye toggle, Remember
/// me and the submission status.
///
/// The view calls its methods and rebuilds from its state with
/// `BlocBuilder`. A valid submit logs in through [AuthRepository]; the
/// outcome lands in [LoginState.submission].
class LoginCubit extends Cubit<LoginState> {
  /// Creates the Cubit with an empty form, logging in through
  /// [authRepository].
  LoginCubit({required AuthRepository authRepository})
    : _auth = authRepository,
      super(const LoginState());

  final AuthRepository _auth;

  /// Records new email field text. Resets the submission to [LoginIdle],
  /// since the edited form has not been sent, unless a request is running.
  void emailChanged(String value) =>
      emit(state.copyWith(email: value, submission: _submissionAfterEdit()));

  /// Records new password field text. Resets the submission to [LoginIdle],
  /// since the edited form has not been sent, unless a request is running.
  void passwordChanged(String value) =>
      emit(state.copyWith(password: value, submission: _submissionAfterEdit()));

  /// Shows the password if hidden, hides it if shown.
  void toggleObscurePassword() =>
      emit(state.copyWith(obscurePassword: !state.obscurePassword));

  /// Records whether Remember me is ticked.
  void rememberMeChanged(bool value) => emit(state.copyWith(rememberMe: value));

  /// Validates the form and, if it passes, logs in.
  ///
  /// Field errors start showing from the first call. An invalid form stays
  /// [LoginIdle]. A valid one moves to [LoginSubmitting], then to
  /// [LoginSucceeded] or [LoginFailed]. Calls while a request is running
  /// are ignored, so a double tap sends one request.
  Future<void> submit() async {
    if (state.submission is LoginSubmitting) return;
    if (!state.isValid) {
      emit(
        state.copyWith(submitAttempted: true, submission: const LoginIdle()),
      );
      return;
    }
    emit(
      state.copyWith(
        submitAttempted: true,
        submission: const LoginSubmitting(),
      ),
    );

    final result = await _auth.login(
      email: state.email.trim(),
      password: state.password,
    );
    if (isClosed) return;

    emit(
      state.copyWith(
        submission: switch (result) {
          Ok(:final value) => LoginSucceeded(value),
          Err(:final failure) => LoginFailed(failure),
        },
      ),
    );
  }

  LoginSubmission _submissionAfterEdit() => state.submission is LoginSubmitting
      ? state.submission
      : const LoginIdle();
}
