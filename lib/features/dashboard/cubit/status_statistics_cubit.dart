import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result/result.dart';
import '../data/status_statistics_repository.dart';
import 'status_statistics_state.dart';

/// Loads, pages and refreshes the per-status statistics, and tracks which
/// accordion item is open.
///
/// Scoped to the Status Statistics route, so each visit starts with a
/// fresh first page.
class StatusStatisticsCubit extends Cubit<StatusStatisticsState> {
  /// Creates the Cubit over [repository]. Call [load] to fetch.
  StatusStatisticsCubit(this._repository)
    : super(const StatusStatisticsLoading());

  final StatusStatisticsRepository _repository;

  int _revision = 0;

  /// Loads the first page from scratch, showing the loading state first.
  /// The first item opens by default.
  Future<void> load() async {
    // Bloc emits the first state even when it equals the initial one.
    if (state is! StatusStatisticsLoading) {
      emit(const StatusStatisticsLoading());
    }
    final result = await _repository.load();
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => StatusStatisticsLoaded(
        items: value.statuses,
        hasMore: value.hasMore,
      ),
      Err(:final failure) => StatusStatisticsFailed(failure),
    });
  }

  /// Reloads the first page while the current list stays on screen.
  ///
  /// Success resets the list to the first page. Failure keeps the list and
  /// reports the failure once through `actionFailure`. With no list yet,
  /// this is the same as [load]. Does nothing while a load or refresh is
  /// already running, or after the Cubit is closed. A successful refresh
  /// invalidates any pending page from the previous list.
  Future<void> refresh() async {
    // A snackbar Retry can outlive the route that closed this Cubit.
    if (isClosed) return;
    final current = state;
    switch (current) {
      case StatusStatisticsLoading():
        return;
      case StatusStatisticsFailed():
        return load();
      case StatusStatisticsLoaded(refreshing: true):
        return;
      case StatusStatisticsLoaded():
        emit(current.copyWith(refreshing: true));
    }
    final result = await _repository.load();
    final latest = state;
    if (isClosed || latest is! StatusStatisticsLoaded) return;
    switch (result) {
      case Ok(:final value):
        _revision++;
        final open = latest.openIndex;
        emit(
          StatusStatisticsLoaded(
            items: value.statuses,
            hasMore: value.hasMore,
            openIndex: open == null || open < value.statuses.length ? open : 0,
          ),
        );
      case Err(:final failure):
        emit(
          latest
              .copyWith(refreshing: false)
              .withActionFailure(
                StatusActionFailure(StatusStatisticsAction.refresh, failure),
              ),
        );
    }
  }

  /// Loads the next page and appends it to the list.
  ///
  /// Failure keeps the list and reports the failure once through
  /// `actionFailure`. Does nothing when there is no next page, while a
  /// refresh or another "see more" runs, or after the Cubit is closed.
  Future<void> seeMore() async {
    if (isClosed) return;
    final current = state;
    if (current is! StatusStatisticsLoaded ||
        !current.hasMore ||
        current.loadingMore ||
        current.refreshing) {
      return;
    }
    emit(current.copyWith(loadingMore: true));
    final revision = _revision;
    final next = current.page + 1;
    final result = await _repository.load(page: next);
    if (revision != _revision) return;
    final latest = state;
    if (isClosed || latest is! StatusStatisticsLoaded) return;
    emit(switch (result) {
      Ok(:final value) => latest.copyWith(
        items: [...latest.items, ...value.statuses],
        hasMore: value.hasMore,
        page: next,
        loadingMore: false,
      ),
      Err(:final failure) =>
        latest
            .copyWith(loadingMore: false)
            .withActionFailure(
              StatusActionFailure(StatusStatisticsAction.seeMore, failure),
            ),
    });
  }

  /// Opens the item at [index] and closes the others. Tapping the open
  /// item closes it, leaving all closed.
  void open(int index) {
    final current = state;
    if (current is! StatusStatisticsLoaded) return;
    emit(current.withOpenIndex(current.openIndex == index ? null : index));
  }

  /// Clears a reported action failure once the view has shown it.
  void clearActionFailure() {
    final current = state;
    if (current is! StatusStatisticsLoaded || current.actionFailure == null) {
      return;
    }
    emit(current.copyWith());
  }
}
