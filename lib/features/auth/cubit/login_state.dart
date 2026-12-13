import 'package:equatable/equatable.dart';

import '../../../core/errors/app_failure.dart';
import '../data/auth_session.dart';
import 'login_validators.dart';

/// Where the login submission is. Sealed, so a `switch` over it must handle
/// every case.
sealed class LoginSubmission extends Equatable {
  /// Base constructor for the cases.
  const LoginSubmission();

  @override
  List<Object?> get props => [];
}

/// No login request is running, and the form has not been sent since its
/// last edit.
final class LoginIdle extends LoginSubmission {
  /// Creates the idle case.
  const LoginIdle();
}

/// The form passed validation and the login request is running. Further
/// submits are ignored until it finishes.
final class LoginSubmitting extends LoginSubmission {
  /// Creates the submitting case.
  const LoginSubmitting();
}

/// The mock accepted the credentials and returned [session].
final class LoginSucceeded extends LoginSubmission {
  /// Creates the success case with the new [session].
  const LoginSucceeded(this.session, {this.rememberMe = false});

  /// The choice at the time the merchant submitted the form.
  final bool rememberMe;

  /// The token and merchant from the mock.
  final AuthSession session;

  @override
  List<Object?> get props => [session, rememberMe];
}

/// The login request failed with [failure]. The view shows its copy under
/// the fields.
final class LoginFailed extends LoginSubmission {
  /// Creates the failure case with [failure].
  const LoginFailed(this.failure);

  /// Why the login failed.
  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// Immutable state of the login form, held by `LoginCubit`.
class LoginState extends Equatable {
  /// Creates a state. The defaults are an empty, untouched form.
  const LoginState({
    this.email = '',
    this.password = '',
    this.obscurePassword = true,
    this.rememberMe = false,
    this.submitAttempted = false,
    this.submission = const LoginIdle(),
  });

  /// Current email field text.
  final String email;

  /// Current password field text.
  final String password;

  /// Whether the password is hidden. The eye button flips it.
  final bool obscurePassword;

  /// Whether Remember me is ticked.
  final bool rememberMe;

  /// Whether the merchant has tapped Log In at least once. Errors show only
  /// after that, then update live as the merchant types.
  final bool submitAttempted;

  /// Where the submission is.
  final LoginSubmission submission;

  /// Error copy for the email field, or null when none should show.
  String? get emailError => submitAttempted ? validateEmail(email) : null;

  /// Error copy for the password field, or null when none should show.
  String? get passwordError =>
      submitAttempted ? validatePassword(password) : null;

  /// Prevents another submit until both the request and local setup finish.
  bool get busy =>
      submission is LoginSubmitting || submission is LoginSucceeded;

  /// Whether both fields pass validation, whether or not errors are shown.
  bool get isValid =>
      validateEmail(email) == null && validatePassword(password) == null;

  /// Returns a copy with the given fields replaced.
  LoginState copyWith({
    String? email,
    String? password,
    bool? obscurePassword,
    bool? rememberMe,
    bool? submitAttempted,
    LoginSubmission? submission,
  }) {
    return LoginState(
      email: email ?? this.email,
      password: password ?? this.password,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      rememberMe: rememberMe ?? this.rememberMe,
      submitAttempted: submitAttempted ?? this.submitAttempted,
      submission: submission ?? this.submission,
    );
  }

  @override
  List<Object?> get props => [
    email,
    password,
    obscurePassword,
    rememberMe,
    submitAttempted,
    submission,
  ];
}
