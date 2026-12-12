import 'package:equatable/equatable.dart';

/// Every way a repository call can fail, as the user sees it.
///
/// Sealed, so `failureMessage` must give copy for each case. Repositories
/// map raw errors (Dio, parsing, platform) to one of these at the source
/// boundary.
sealed class AppFailure extends Equatable {
  /// Base constructor for the cases.
  const AppFailure();

  @override
  List<Object?> get props => [];
}

/// The device could not reach the server: offline, DNS or a timeout.
final class NetworkFailure extends AppFailure {
  /// Creates the network failure.
  const NetworkFailure();
}

/// The server rejected the credentials or the token (HTTP 401).
final class UnauthorizedFailure extends AppFailure {
  /// Creates the unauthorized failure.
  const UnauthorizedFailure();
}

/// The thing asked for does not exist (HTTP 404).
final class NotFoundFailure extends AppFailure {
  /// Creates the not found failure.
  const NotFoundFailure();
}

/// The server failed (HTTP 5xx).
final class ServerFailure extends AppFailure {
  /// Creates the server failure.
  const ServerFailure();
}

/// A file could not be read or written on the device.
final class StorageFailure extends AppFailure {
  /// Creates the storage failure.
  const StorageFailure();
}

/// The app lacks a permission it needs (HTTP 403 or an OS permission).
final class PermissionFailure extends AppFailure {
  /// Creates the permission failure.
  const PermissionFailure();
}

/// Anything else, such as a response body the app cannot parse.
final class UnknownFailure extends AppFailure {
  /// Creates the unknown failure.
  const UnknownFailure();
}
