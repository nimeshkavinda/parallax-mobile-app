import 'package:equatable/equatable.dart';

import 'merchant.dart';

/// A successful login: the bearer token and the merchant it belongs to.
class AuthSession extends Equatable {
  /// Creates a session.
  const AuthSession({required this.token, required this.merchant});

  /// Parses the body of a successful `POST /auth/login`.
  ///
  /// Throws [FormatException] when a field is missing or has the wrong type,
  /// or when the token is blank.
  factory AuthSession.fromJson(Map<String, Object?> json) {
    return switch (json) {
      {
        'token': final String token,
        'merchant': final Map<String, Object?> merchant,
      }
          when token.trim().isNotEmpty =>
        AuthSession(token: token, merchant: Merchant.fromJson(merchant)),
      _ => throw const FormatException('Session JSON has the wrong shape.'),
    };
  }

  /// Token sent as `Authorization: Bearer <token>` on later requests.
  final String token;

  /// The merchant who signed in.
  final Merchant merchant;

  /// Returns the JSON shape [AuthSession.fromJson] reads.
  Map<String, Object?> toJson() => {
    'token': token,
    'merchant': merchant.toJson(),
  };

  @override
  List<Object?> get props => [token, merchant];
}
