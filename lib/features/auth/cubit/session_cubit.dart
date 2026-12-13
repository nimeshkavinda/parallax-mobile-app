import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/push/push_service.dart';
import '../../../core/result/result.dart';
import '../data/auth_session.dart';
import '../data/session_repository.dart';
import 'session_state.dart';

/// Controls access to merchant screens across launches and session changes.
///
/// Also keeps the device on the signed-in merchant's push topic: subscribed
/// on login and restore, unsubscribed on logout and expiry.
class SessionCubit extends Cubit<SessionState> {
  /// Starts signed out until the splash checks secure storage. Without
  /// [push] the session works the same and no topic calls are made.
  SessionCubit(this._repository, {this._push})
    : super(const SessionSignedOut());

  final SessionRepository _repository;
  final PushService? _push;

  /// Restores the merchant before the splash leaves.
  Future<void> restore() async {
    if (state is SessionSignedIn) return;
    final result = await _repository.restore();
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        if (value != null) return _open(value);
        unawaited(_push?.setMerchant(null));
      case Err(:final failure):
        unawaited(_push?.setMerchant(null));
        emit(SessionSignedOut(failure: failure));
    }
  }

  /// Finishes local setup before opening the dashboard.
  Future<void> signedIn(AuthSession session, {bool rememberMe = false}) async {
    final result = await _repository.start(session, rememberMe: rememberMe);
    if (isClosed) return;
    switch (result) {
      case Ok():
        _open(session);
      case Err(failure: SessionSaveFailure()):
        _open(session, warning: const SessionSaveFailure());
      case Err(:final failure):
        emit(SessionSignedOut(failure: failure));
    }
  }

  void _open(AuthSession session, {AppFailure? warning}) {
    unawaited(_repository.signInAnonymously());
    // A failed subscribe only costs pushes; the merchant stays signed in.
    unawaited(_push?.setMerchant(session.merchant.id));
    emit(SessionSignedIn(session.merchant, warning: warning));
  }

  /// Clears a launch or expiry message on a new attempt.
  void clearMessage() {
    if (state case SessionSignedOut(canSubmit: true, failure: != null)) {
      emit(const SessionSignedOut());
    }
  }

  /// Revokes the current session once for an authenticated 401.
  Future<void> expire() async {
    if (state is SessionSignedIn) await logout(expired: true);
  }

  /// Removes access before waiting for disk or Firebase.
  Future<void> logout({bool expired = false}) async {
    if (state case SessionSignedOut(cleaning: true)) return;
    if (state is SessionSignedIn) unawaited(_push?.setMerchant(null));
    final message = expired ? const SessionExpired() : null;
    emit(SessionSignedOut(cleaning: true, failure: message));
    final result = await _repository.logout();
    if (!isClosed) {
      emit(
        SessionSignedOut(
          failure: result is Err ? const SessionCleanupFailure() : message,
        ),
      );
    }
  }
}
