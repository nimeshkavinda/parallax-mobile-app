import 'package:equatable/equatable.dart';

import '../../../core/errors/app_failure.dart';
import '../data/order.dart';
import '../data/order_status.dart';

/// Shared state for the status grid and the order list.
sealed class OrdersState extends Equatable {
  /// Creates a state for one route.
  const OrdersState();

  @override
  List<Object?> get props => [];
}

/// The route has yet to request orders.
final class OrdersInitial extends OrdersState {
  /// Creates the starting state.
  const OrdersInitial();
}

/// The first response is pending.
final class OrdersLoading extends OrdersState {
  /// Creates the loading state.
  const OrdersLoading();
}

/// No orders could be loaded.
final class OrdersFailure extends OrdersState {
  /// Records the failure for the retry card.
  const OrdersFailure(this.failure);

  /// Why the request failed.
  final AppFailure failure;

  @override
  List<Object> get props => [failure];
}

/// Counts and visible rows from the same merged response.
final class OrdersLoaded extends OrdersState {
  /// Counts all rows before selecting [status]. Null selects all orders.
  factory OrdersLoaded(List<Order> all, {String? status}) {
    final counts = {for (final name in OrderStatus.all.keys) name: 0};
    final visible = <Order>[];
    for (final order in all) {
      counts.update(order.status, (value) => value + 1, ifAbsent: () => 1);
      if (status == null || status == order.status) visible.add(order);
    }
    return OrdersLoaded._(
      List.unmodifiable(visible),
      Map.unmodifiable(counts),
      all.length,
      null,
    );
  }

  const OrdersLoaded._(
    this.orders,
    this.counts,
    this.total,
    this.refreshFailure,
  );

  /// Orders matching the selected tile.
  final List<Order> orders;

  /// Counts by status, including zero for each unused known status.
  final Map<String, int> counts;

  /// Number of orders before filtering.
  final int total;

  /// Why the last refresh failed, if it did.
  final AppFailure? refreshFailure;

  /// Keeps the displayed data while clearing or reporting a refresh error.
  OrdersLoaded withRefreshFailure(AppFailure? failure) =>
      OrdersLoaded._(orders, counts, total, failure);

  @override
  List<Object?> get props => [orders, counts, total, refreshFailure];
}
