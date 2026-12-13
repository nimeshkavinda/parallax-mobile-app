import 'package:equatable/equatable.dart';

import '../../../core/errors/app_failure.dart';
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
  const SessionSignedOut({this.failure, this.cleaning = false});

  /// The reason sign-in is necessary.
  final AppFailure? failure;

  /// Cleanup must finish before another merchant can sign in.
  final bool cleaning;

  /// Whether login can proceed without racing cleanup.
  bool get canSubmit => !cleaning && failure is! SessionCleanupFailure;

  @override
  List<Object?> get props => [failure, cleaning];
}

/// A merchant is signed in.
final class SessionSignedIn extends SessionState {
  /// Creates the signed-in case for [merchant].
  const SessionSignedIn(this.merchant, {this.warning});

  /// Explains why a remembered login will end on restart.
  final AppFailure? warning;

  /// The signed-in merchant, shown in the drawer.
  final Merchant merchant;

  @override
  List<Object?> get props => [merchant, warning];
}
