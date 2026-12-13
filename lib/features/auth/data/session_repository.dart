import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/local_store.dart';
import '../../../core/network/api_client.dart';
import '../../../core/result/result.dart';
import 'auth_session.dart';

/// Coordinates the merchant session and the separate anonymous Firebase
/// identity.
class SessionRepository {
  /// Uses the same HTTP client as the login request.
  SessionRepository({
    required ApiClient apiClient,
    this._store = const LocalStore(),
    this._firebase,
  }) : _api = apiClient;

  final ApiClient _api;
  final LocalStore _store;
  final FirebaseAuth? _firebase;
  Future<Result<void>> _firebaseWork = Future.value(const Ok(null));

  /// Completes interrupted cleanup before considering saved credentials.
  Future<Result<AuthSession?>> restore() async {
    try {
      if (await _store.logoutPending()) {
        return await _clearOnLaunch();
      }
      final raw = await _store.readSession();
      if (raw == null) return await _clearOnLaunch();
      final record = jsonDecode(raw);
      if (record is! Map<String, Object?>) throw const FormatException();
      final session = AuthSession.fromJson(record);
      _api.setToken(session.token);
      return Ok(session);
    } catch (_) {
      return _clearOnLaunch(readFailed: true);
    }
  }

  // Firebase persists its own identity even for a memory-only merchant.
  Future<Result<AuthSession?>> _clearOnLaunch({bool readFailed = false}) async {
    if (await logout() is Err) return const Err(SessionCleanupFailure());
    return readFailed ? const Err(SessionReadFailure()) : const Ok(null);
  }

  /// Keeps a login in memory only if no previous credentials can return.
  Future<Result<void>> start(
    AuthSession session, {
    required bool rememberMe,
  }) async {
    try {
      if (rememberMe) {
        await _store.saveSession(jsonEncode(session.toJson()));
      } else {
        await _store.deleteSession();
      }
      return const Ok(null);
    } catch (_) {
      if (rememberMe) {
        try {
          await _store.deleteSession();
          return const Err(SessionSaveFailure());
        } catch (_) {
          // A failed write may have left either merchant's token on disk.
        }
      }
      await logout();
      return const Err(SessionCleanupFailure());
    }
  }

  /// Lets protected reads wait for the current sign-in without delaying login.
  Future<Result<void>> get firebaseReady => _firebaseWork;

  /// Queues sign-in so a late completion cannot reverse a sign-out.
  Future<Result<void>> signInAnonymously() => _queueFirebase(true);

  Future<Result<void>> _queueFirebase(bool signIn) {
    return _firebaseWork = _firebaseWork.then((_) async {
      try {
        if (signIn) {
          await (_firebase ?? FirebaseAuth.instance).signInAnonymously();
        } else if (_firebase != null || Firebase.apps.isNotEmpty) {
          await (_firebase ?? FirebaseAuth.instance).signOut();
        }
        return const Ok(null);
      } catch (_) {
        debugPrint(
          signIn ? 'Anonymous sign-in failed.' : 'Firebase sign-out failed.',
        );
        return const Err(UnknownFailure());
      }
    });
  }

  /// Revokes access immediately and attempts every cleanup even after errors.
  Future<Result<void>> logout() async {
    _api.setToken(null);
    final signedOut = _queueFirebase(false);
    var failed = false;
    Future<void> attempt(Future<void> Function() action) async {
      try {
        await action();
      } catch (_) {
        failed = true;
      }
    }

    await attempt(_store.markLogout);
    await Future.wait([
      attempt(_store.deleteSession),
      attempt(_store.clearCache),
    ]);
    if (await signedOut is Err) failed = true;
    if (!failed) await attempt(_store.finishLogout);
    return failed ? const Err(SessionCleanupFailure()) : const Ok(null);
  }
}
