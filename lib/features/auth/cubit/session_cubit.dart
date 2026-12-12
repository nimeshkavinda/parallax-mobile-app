import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import '../data/auth_session.dart';
import 'session_state.dart';

/// Holds the app-wide session: who is signed in, if anyone.
///
/// Provided once above the router. The login screen calls [signedIn] after
/// a successful login, the drawer calls [logout], and the router redirects
/// whenever the state changes.
class SessionCubit extends Cubit<SessionState> {
  /// Creates the Cubit signed out, over [authRepository].
  SessionCubit({required AuthRepository authRepository})
    : _auth = authRepository,
      super(const SessionSignedOut());

  final AuthRepository _auth;

  /// Records the merchant from a successful login [session].
  void signedIn(AuthSession session) => emit(SessionSignedIn(session.merchant));

  /// Drops the token and signs the merchant out.
  Future<void> logout() async {
    await _auth.logout();
    emit(const SessionSignedOut());
  }
}
