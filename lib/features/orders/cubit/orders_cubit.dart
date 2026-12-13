import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result/result.dart';
import '../data/orders_repository.dart';
import 'orders_state.dart';

/// Loads one order route and keeps its data visible during refresh.
class OrdersCubit extends Cubit<OrdersState> {
  /// Selects all orders when [status] is null.
  OrdersCubit(this._repository, {this._status}) : super(const OrdersInitial());

  final OrdersRepository _repository;
  final String? _status;
  Object? _active;

  /// Ignores duplicate pulls. Returning from a list supersedes older grid reads.
  Future<void> load({bool supersede = false}) async {
    if (isClosed || (_active != null && !supersede)) return;
    final request = _active = Object();
    final current = state;
    final previous = current is OrdersLoaded ? current : null;
    emit(previous?.withRefreshFailure(null) ?? const OrdersLoading());
    final result = await _repository.fetchOrders();
    if (isClosed || _active != request) return;
    _active = null;
    emit(switch (result) {
      Ok(:final value) => OrdersLoaded(value, status: _status),
      Err(:final failure) =>
        previous?.withRefreshFailure(failure) ?? OrdersFailure(failure),
    });
  }
}
