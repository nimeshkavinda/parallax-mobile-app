import 'package:equatable/equatable.dart';

/// The numbers on the Dashboard's Orders and Finance Statistics cards, as
/// the mock's `GET /dashboard` returns them.
///
/// Values are kept exactly as received. Money values are in LKR.
class DashboardStats extends Equatable {
  /// Creates the statistics.
  const DashboardStats({
    required this.ordersCount,
    required this.deliveryCharge,
    required this.invoiceValue,
    required this.pendingInvoice,
    required this.paidInvoiceValue,
    required this.approvedInvoice,
  });

  /// Parses the `GET /dashboard` body:
  /// `{"orders": {...}, "finance": {...}}`.
  ///
  /// Throws [FormatException] when a field is missing or is not a number.
  factory DashboardStats.fromJson(Map<String, Object?> json) {
    return switch (json) {
      {
        'orders': {
          'count': final num ordersCount,
          'deliveryCharge': final num deliveryCharge,
        },
        'finance': {
          'invoiceValue': final num invoiceValue,
          'pendingInvoice': final num pendingInvoice,
          'paidInvoiceValue': final num paidInvoiceValue,
          'approvedInvoice': final num approvedInvoice,
        },
      } =>
        DashboardStats(
          ordersCount: ordersCount,
          deliveryCharge: deliveryCharge,
          invoiceValue: invoiceValue,
          pendingInvoice: pendingInvoice,
          paidInvoiceValue: paidInvoiceValue,
          approvedInvoice: approvedInvoice,
        ),
      _ => throw const FormatException('Dashboard JSON has the wrong shape.'),
    };
  }

  /// Number of orders.
  final num ordersCount;

  /// Total delivery charge, in LKR.
  final num deliveryCharge;

  /// Invoice value, in LKR.
  final num invoiceValue;

  /// Pending invoice amount, in LKR.
  final num pendingInvoice;

  /// Paid invoice value, in LKR.
  final num paidInvoiceValue;

  /// Approved invoice amount, in LKR.
  final num approvedInvoice;

  /// Returns the JSON shape [DashboardStats.fromJson] reads.
  Map<String, Object?> toJson() => {
    'orders': {'count': ordersCount, 'deliveryCharge': deliveryCharge},
    'finance': {
      'invoiceValue': invoiceValue,
      'pendingInvoice': pendingInvoice,
      'paidInvoiceValue': paidInvoiceValue,
      'approvedInvoice': approvedInvoice,
    },
  };

  @override
  List<Object?> get props => [
    ordersCount,
    deliveryCharge,
    invoiceValue,
    pendingInvoice,
    paidInvoiceValue,
    approvedInvoice,
  ];
}
