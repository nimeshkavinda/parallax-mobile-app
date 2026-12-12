import 'package:equatable/equatable.dart';

import 'login_validators.dart';

/// Where the login submission is. Sealed, so a `switch` over it must handle
/// every case.
sealed class LoginSubmission extends Equatable {
  /// Base constructor for the cases.
  const LoginSubmission();

  @override
  List<Object?> get props => [];
}

/// No valid submit has happened yet.
final class LoginIdle extends LoginSubmission {
  /// Creates the idle case.
  const LoginIdle();
}

/// The form passed validation on submit. No network call is made yet.
final class LoginSubmitted extends LoginSubmission {
  /// Creates the submitted case.
  const LoginSubmitted();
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
