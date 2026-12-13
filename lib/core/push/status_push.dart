import 'package:equatable/equatable.dart';

/// A status-change push as the `sendStatusPush` Cloud Function sends it.
///
/// The Function and the app must agree on the topic name and the data keys.
/// This is the app's copy of both, matching `functions/src/send_status_push.ts`.
final class StatusPush extends Equatable {
  /// Creates a push for [orderId] moving to [status].
  const StatusPush({
    required this.orderId,
    required this.status,
    required this.merchantId,
  });

  /// Reads the push's `data` block, or returns null when it is not a status
  /// push or a field is missing, so a malformed push is ignored rather than
  /// opening a broken route.
  static StatusPush? fromData(Map<String, Object?> data) {
    return switch (data) {
      {
        'type': 'order_status',
        'orderId': final String orderId,
        'status': final String status,
        'merchantId': final String merchantId,
      }
          when orderId.isNotEmpty &&
              status.isNotEmpty &&
              merchantId.isNotEmpty =>
        StatusPush(orderId: orderId, status: status, merchantId: merchantId),
      _ => null,
    };
  }

  /// The FCM topic a merchant's device listens on.
  static String topicFor(String merchantId) => 'merchant-$merchantId';

  /// The order whose status changed, for example `CFC0060300`.
  final String orderId;

  /// The new status name, for example `Delivered`.
  final String status;

  /// The merchant the order belongs to.
  final String merchantId;

  /// Notification title, the same text the Function sends.
  String get title => 'Order status updated';

  /// Notification body, the same text the Function sends.
  String get body => 'Order $orderId is now $status.';

  @override
  List<Object?> get props => [orderId, status, merchantId];
}
