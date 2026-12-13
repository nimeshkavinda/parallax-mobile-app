import 'package:go_router/go_router.dart';

import '../features/auth/cubit/session_state.dart';
import 'app_routes.dart';

/// Opens an order from outside the app's own screens, such as a push tap.
///
/// A signed-in merchant goes straight to the order's detail sheet. A
/// signed-out one goes to login first; the order is held here and the
/// router's redirect sends login to it once login or session restore
/// succeeds. The hold ends only when the router moves on from the order,
/// because one login can run the login redirect twice (the session refresh
/// and the splash both navigate) and the second run must land there too.
class OrderLinks {
  String? _pending;
  bool _delivered = false;

  /// Detail sheet location for order [orderId].
  static String location(String orderId) =>
      '${AppRoutes.orders}/${Uri.encodeComponent(orderId)}';

  /// The order location waiting for a sign-in, if any.
  String? get pending => _pending;

  /// Watches [router] to end the hold once the merchant has seen the held
  /// order and moved somewhere else.
  void attach(GoRouter router) {
    router.routerDelegate.addListener(() {
      final here = router.routerDelegate.currentConfiguration.uri.path;
      if (here == _pending) {
        _delivered = true;
      } else if (_delivered) {
        _pending = null;
        _delivered = false;
      }
    });
  }

  /// Navigates [router] to [orderId], or to login while [session] is signed
  /// out.
  ///
  /// Before the first route and on the splash nothing moves: the splash is
  /// still restoring the session and leaves for login itself, where the held
  /// order is picked up.
  void open(
    String orderId, {
    required GoRouter router,
    required SessionState session,
  }) {
    final target = location(orderId);
    _delivered = false;
    if (session is SessionSignedIn) {
      _pending = null;
      router.go(target);
      return;
    }
    _pending = target;
    final current = router.routerDelegate.currentConfiguration;
    final here = current.uri.path;
    if (current.isNotEmpty &&
        here != AppRoutes.splash &&
        here != AppRoutes.login) {
      router.go(AppRoutes.login);
    }
  }
}
