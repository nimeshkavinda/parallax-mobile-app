/// Login field rules and their copy (EXPERIENCE.md Validation).
///
/// Pure functions, so the rules stay out of widgets and are unit
/// tested on their own.
library;

/// Shown when the email field is empty.
const String emailRequiredMessage = 'Enter your email.';

/// Shown when the email field does not look like an email address.
const String emailInvalidMessage = 'Enter a valid email.';

/// Shown when the password field is empty.
const String passwordRequiredMessage = 'Enter your password.';

// One @, no spaces, and a dot in the domain. Enough to catch typos; the
// server is the real judge of whether the account exists.
final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// Returns the error copy for [email], or null when it is valid.
///
/// Leading and trailing spaces are ignored.
String? validateEmail(String email) {
  final value = email.trim();
  if (value.isEmpty) return emailRequiredMessage;
  if (!_emailPattern.hasMatch(value)) return emailInvalidMessage;
  return null;
}

/// Returns the error copy for [password], or null when it is not empty.
///
/// Spaces count as characters, because a password may contain them.
String? validatePassword(String password) {
  if (password.isEmpty) return passwordRequiredMessage;
  return null;
}
