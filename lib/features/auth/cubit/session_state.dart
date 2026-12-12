import 'package:equatable/equatable.dart';

import '../data/merchant.dart';

/// Whether a merchant is signed in. Sealed, so a `switch` must handle both.
///
/// The router reads it to decide which screens are reachable.
sealed class SessionState extends Equatable {
  /// Base constructor for the cases.
  const SessionState();

  @override
  List<Object?> get props => [];
}

/// No merchant is signed in. Signed-in screens redirect to login.
final class SessionSignedOut extends SessionState {
  /// Creates the signed-out case.
  const SessionSignedOut();
}

/// A merchant is signed in.
final class SessionSignedIn extends SessionState {
  /// Creates the signed-in case for [merchant].
  const SessionSignedIn(this.merchant);

  /// The signed-in merchant, shown in the drawer.
  final Merchant merchant;

  @override
  List<Object?> get props => [merchant];
}
