import '../errors/app_failure.dart';

/// The outcome of a repository call: a value or a failure.
///
/// Sealed, so a `switch` over it must handle both cases. Repositories
/// return this instead of throwing, which keeps exceptions out of Cubits
/// and views.
sealed class Result<T> {
  /// Base constructor for the two cases.
  const Result();
}

/// The call succeeded with [value].
final class Ok<T> extends Result<T> {
  /// Wraps the successful [value].
  const Ok(this.value);

  /// The value the call produced.
  final T value;

  @override
  bool operator ==(Object other) => other is Ok<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Ok($value)';
}

/// The call failed with [failure].
final class Err<T> extends Result<T> {
  /// Wraps the [failure].
  const Err(this.failure);

  /// What went wrong. Turn it into copy with `failureMessage`.
  final AppFailure failure;

  @override
  bool operator ==(Object other) => other is Err<T> && other.failure == failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'Err($failure)';
}
