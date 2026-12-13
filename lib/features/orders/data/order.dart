import 'package:equatable/equatable.dart';

/// An order as shown on the merchant's list.
final class Order extends Equatable {
  /// Creates a row with its current status.
  const Order({required this.id, required this.status});

  /// Parses a mock row. The ID must identify a single Firestore document.
  factory Order.fromJson(Map<String, Object?> json) => switch (json) {
    {'id': String id, 'status': String status}
        when id.trim().isNotEmpty &&
            !id.contains('/') &&
            status.trim().isNotEmpty =>
      Order(id: id, status: status),
    _ => throw const FormatException('Invalid order.'),
  };

  /// The mock order ID and Firestore document ID.
  final String id;

  /// The backend name, including names the app has no style for yet.
  final String status;

  /// Returns the mock representation.
  Map<String, String> toJson() => {'id': id, 'status': status};

  @override
  List<Object> get props => [id, status];
}
