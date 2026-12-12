/// Route paths, so no screen spells a path by hand.
abstract final class AppRoutes {
  /// Launch screen. The router starts here.
  static const String splash = '/splash';

  /// Login form.
  static const String login = '/login';

  /// Dashboard, the first signed-in screen.
  static const String dashboard = '/dashboard';

  /// Status Statistics, opened by "show details" on the Dashboard.
  static const String dashboardStatus = '/dashboard/status';

  /// My Orders.
  static const String orders = '/orders';

  /// Paths that need a signed-in merchant.
  static const List<String> signedIn = [dashboard, dashboardStatus, orders];
}
