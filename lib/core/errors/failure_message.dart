import 'app_failure.dart';

/// Returns the user-facing copy for [failure].
///
/// This is the only place failure copy lives, so every screen words the
/// same failure the same way. Pass [thing] (for example "orders") when a
/// screen failed to load something; server, not found and unknown failures
/// then read "Can't load {thing}.".
String failureMessage(AppFailure failure, {String? thing}) {
  return switch (failure) {
    NetworkFailure() =>
      "Can't reach the server. Check your connection and try again.",
    UnauthorizedFailure() => 'Wrong email or password.',
    SessionExpired() => "Your session ended. Sign in again.",
    SessionReadFailure() => "Couldn't restore your session. Sign in again.",
    SessionSaveFailure() =>
      "Couldn't save your session. Sign in again next time.",
    SessionCleanupFailure() =>
      "Couldn't finish signing out. Retry to clear your data.",
    StorageFailure() => "Couldn't save the file.",
    MissingViewerFailure() => "No app can open this file.",
    PushPermissionDenied() =>
      'Status alerts are off. Turn on notifications in Settings.',
    PermissionFailure() => "The app doesn't have permission to do that.",
    ServerFailure() when thing != null => loadFailedMessage(thing),
    NotFoundFailure() when thing != null => loadFailedMessage(thing),
    UnknownFailure() when thing != null => loadFailedMessage(thing),
    ServerFailure() =>
      'Something went wrong on our side. Try again in a moment.',
    NotFoundFailure() => "We couldn't find that.",
    UnknownFailure() => 'Something went wrong. Try again.',
  };
}

/// Returns the headline of a load error card, "Can't load {thing}.".
///
/// Error cards show this above [failureMessage] when the two differ, so an
/// offline load reads "Can't load dashboard." and then says to check the
/// connection.
String loadFailedMessage(String thing) => "Can't load $thing.";

/// Shown when the order has no route or the build has no Maps key.
const mapUnavailableMessage = 'Map unavailable for this order.';
