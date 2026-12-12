import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result/result.dart';
import '../data/dashboard_repository.dart';
import 'dashboard_state.dart';

/// Loads and refreshes the Dashboard statistics.
///
/// Scoped to the Dashboard route, so each visit starts with a fresh load.
class DashboardCubit extends Cubit<DashboardState> {
  /// Creates the Cubit over [repository]. Call [load] to fetch.
  DashboardCubit(this._repository) : super(const DashboardLoading());

  final DashboardRepository _repository;

  /// Loads the statistics from scratch, showing the loading state first.
  Future<void> load() async {
    // Bloc emits the first state even when it equals the initial one.
    if (state is! DashboardLoading) emit(const DashboardLoading());
    final result = await _repository.load();
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => DashboardLoaded(
        value.stats,
        offline: value.fromCache,
      ),
      Err(:final failure) => DashboardFailed(failure),
    });
  }

  /// Reloads while keeping the current numbers on screen.
  ///
  /// A failed refresh keeps the numbers and marks them offline. With no
  /// numbers yet, this is the same as [load]. Does nothing while a load or
  /// refresh is already running.
  Future<void> refresh() async {
    final current = state;
    switch (current) {
      case DashboardLoading():
        return;
      case DashboardFailed():
        return load();
      case DashboardLoaded(refreshing: true):
        return;
      case DashboardLoaded():
        emit(current.copyWith(refreshing: true));
    }
    final result = await _repository.load();
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => DashboardLoaded(
        value.stats,
        offline: value.fromCache,
      ),
      Err() => current.copyWith(offline: true, refreshing: false),
    });
  }
}
