import 'package:equatable/equatable.dart';

/// The numbers for one status on the Status Statistics screen, as the
/// mock's `GET /dashboard/status` returns them.
///
/// Values are kept exactly as received.
class StatusStat extends Equatable {
  /// Creates the numbers for [status].
  const StatusStat({
    required this.status,
    required this.orders,
    required this.deliveryCharge,
    required this.ratio,
  });

  /// Parses one entry of the `statuses` list:
  /// `{"status": "...", "orders": 76, "deliveryCharge": 50371.5, "ratio": 67}`.
  ///
  /// Throws [FormatException] if a field is missing, has the wrong type,
  /// or the ratio falls outside 0% to 100%.
  factory StatusStat.fromJson(Map<String, Object?> json) {
    return switch (json) {
      {
        'status': final String status,
        'orders': final num orders,
        'deliveryCharge': final num deliveryCharge,
        'ratio': final num ratio,
      }
          when ratio >= 0 && ratio <= 100 =>
        StatusStat(
          status: status,
          orders: orders,
          deliveryCharge: deliveryCharge,
          ratio: ratio,
        ),
      _ => throw const FormatException('Invalid status statistics.'),
    };
  }

  /// The status name as the backend sends it.
  final String status;

  /// Number of orders in this status.
  final num orders;

  /// Delivery charge of those orders, in LKR.
  final num deliveryCharge;

  /// Share of all orders in this status, as a whole percent.
  final num ratio;

  /// Returns the JSON shape [StatusStat.fromJson] reads.
  Map<String, Object?> toJson() => {
    'status': status,
    'orders': orders,
    'deliveryCharge': deliveryCharge,
    'ratio': ratio,
  };

  @override
  List<Object?> get props => [status, orders, deliveryCharge, ratio];
}
