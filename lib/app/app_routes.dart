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

  /// Status changes received on this device.
  static const String notifications = '/notifications';

  /// My Orders.
  static const String orders = '/orders';

  /// List location for a status name. Null opens All Orders.
  static String ordersByStatus(String? status) =>
      '$orders/status/${Uri.encodeComponent(status ?? 'all')}';

  /// Detail sheet location for order [id]. With [addRemark] the sheet
  /// opens on the add-remark form.
  static String orderDetail(String id, {bool addRemark = false}) =>
      '$orders/${Uri.encodeComponent(id)}${addRemark ? '?remark=new' : ''}';

  /// Full-screen tracking location for a single order.
  static String trackOrder(String id) =>
      '$orders/${Uri.encodeComponent(id)}/track';

  /// Paths that need a signed-in merchant.
  static const List<String> signedIn = [
    dashboard,
    dashboardStatus,
    orders,
    notifications,
  ];
}
