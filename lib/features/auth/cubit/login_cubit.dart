import 'package:flutter_bloc/flutter_bloc.dart';

import 'login_state.dart';

/// Owns the login form: field values, validation, the eye toggle, Remember
/// me and the submission status.
///
/// The view calls its methods and rebuilds from its state with
/// `BlocBuilder`. Submit validates the form and makes no network call.
class LoginCubit extends Cubit<LoginState> {
  /// Creates the Cubit with an empty form.
  LoginCubit() : super(const LoginState());

  /// Records new email field text and resets the submission to
  /// [LoginIdle], since the edited form has not been submitted.
  void emailChanged(String value) =>
      emit(state.copyWith(email: value, submission: const LoginIdle()));

  /// Records new password field text and resets the submission to
  /// [LoginIdle], since the edited form has not been submitted.
  void passwordChanged(String value) =>
      emit(state.copyWith(password: value, submission: const LoginIdle()));

  /// Shows the password if hidden, hides it if shown.
  void toggleObscurePassword() =>
      emit(state.copyWith(obscurePassword: !state.obscurePassword));

  /// Records whether Remember me is ticked.
  void rememberMeChanged(bool value) => emit(state.copyWith(rememberMe: value));

  /// Validates the form. Errors start showing from this point on.
  ///
  /// A valid form moves the submission to [LoginSubmitted]. An invalid one
  /// leaves it [LoginIdle], and the field errors appear in the state.
  void submit() {
    emit(
      state.copyWith(
        submitAttempted: true,
        submission: state.isValid ? const LoginSubmitted() : const LoginIdle(),
      ),
    );
  }
}
