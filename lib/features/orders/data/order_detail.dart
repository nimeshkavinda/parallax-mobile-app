import 'package:equatable/equatable.dart';

import 'order_summary_block.dart';
import 'remark.dart';

/// Everything the order detail sheet shows about one order.
final class OrderDetail extends Equatable {
  /// Creates the detail of order [id].
  const OrderDetail({
    required this.id,
    required this.status,
    required this.cod,
    required this.weight,
    required this.createdAt,
    required this.summary,
    required this.remarks,
  });

  /// Parses the mock's `GET /orders/{id}` body.
  ///
  /// Throws [FormatException] when a field is missing or has the wrong
  /// type. Remarks keep the order the body gives them in.
  factory OrderDetail.fromJson(Map<String, Object?> json) => switch (json) {
    {
      'id': String id,
      'status': String status,
      'cod': num cod,
      'weight': String weight,
      'createdAt': String createdAt,
      'summary': List<Object?> summary,
      'remarks': List<Object?> remarks,
    }
        when id.trim().isNotEmpty && status.trim().isNotEmpty =>
      OrderDetail(
        id: id,
        status: status,
        cod: cod,
        weight: weight,
        createdAt: DateTime.parse(createdAt),
        summary: List.unmodifiable(summary.map(_block)),
        remarks: List.unmodifiable(remarks.map(_remark)),
      ),
    _ => throw const FormatException('Invalid order detail.'),
  };

  static OrderSummaryBlock _block(Object? json) => switch (json) {
    Map<String, Object?> map => OrderSummaryBlock.fromJson(map),
    _ => throw const FormatException('Invalid summary block.'),
  };

  static Remark _remark(Object? json) => switch (json) {
    Map<String, Object?> map => Remark.fromJson(map),
    _ => throw const FormatException('Invalid remark.'),
  };

  /// The mock order ID, for example `CF0003034`.
  final String id;

  /// The status name, after any live status has been applied.
  final String status;

  /// Cash on delivery, in LKR.
  final num cod;

  /// Parcel weight as the mock gives it, for example "1kg".
  final String weight;

  /// When the order was created.
  final DateTime createdAt;

  /// The titled blocks after the order block, in mock order.
  final List<OrderSummaryBlock> summary;

  /// The order's remarks. The repository returns them newest first.
  final List<Remark> remarks;

  /// Returns a copy with [status] or [remarks] replaced.
  OrderDetail copyWith({String? status, List<Remark>? remarks}) => OrderDetail(
    id: id,
    status: status ?? this.status,
    cod: cod,
    weight: weight,
    createdAt: createdAt,
    summary: summary,
    remarks: remarks ?? this.remarks,
  );

  /// Returns the JSON shape [OrderDetail.fromJson] reads.
  Map<String, Object?> toJson() => {
    'id': id,
    'status': status,
    'cod': cod,
    'weight': weight,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'summary': [for (final block in summary) block.toJson()],
    'remarks': [for (final remark in remarks) remark.toJson()],
  };

  @override
  List<Object> get props => [
    id,
    status,
    cod,
    weight,
    createdAt,
    summary,
    remarks,
  ];
}
