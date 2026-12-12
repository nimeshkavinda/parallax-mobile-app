import 'package:equatable/equatable.dart';

import '../../../core/errors/app_failure.dart';
import '../data/status_stat.dart';

/// What Status Statistics shows. Sealed, so the view handles every case.
sealed class StatusStatisticsState extends Equatable {
  /// Base constructor for the cases.
  const StatusStatisticsState();

  @override
  List<Object?> get props => [];
}

/// The first load is running and there is nothing to show yet.
final class StatusStatisticsLoading extends StatusStatisticsState {
  /// Creates the loading state.
  const StatusStatisticsLoading();
}

/// A user action on a loaded list that can fail without losing the list.
enum StatusStatisticsAction {
  /// Pull to refresh.
  refresh,

  /// "see more".
  seeMore,
}

/// An action that failed, kept on the loaded state until the view has
/// shown it once.
final class StatusActionFailure extends Equatable {
  /// Creates the record of [action] failing with [failure].
  const StatusActionFailure(this.action, this.failure);

  /// The action to offer again as Retry.
  final StatusStatisticsAction action;

  /// What went wrong. Turn it into copy with `failureMessage`.
  final AppFailure failure;

  @override
  List<Object?> get props => [action, failure];
}

/// Statuses are on screen.
final class StatusStatisticsLoaded extends StatusStatisticsState {
  /// Creates the loaded state for [items].
  const StatusStatisticsLoaded({
    required this.items,
    required this.hasMore,
    this.page = 1,
    this.openIndex = 0,
    this.refreshing = false,
    this.loadingMore = false,
    this.actionFailure,
  });

  /// The statuses loaded so far, in mock order.
  final List<StatusStat> items;

  /// True when "see more" can load another page.
  final bool hasMore;

  /// The last page loaded, counted from 1.
  final int page;

  /// Index of the one open accordion item, or null when all are closed.
  final int? openIndex;

  /// True while a pull to refresh runs. [items] stays visible meanwhile.
  final bool refreshing;

  /// True while "see more" loads the next page.
  final bool loadingMore;

  /// A refresh or "see more" that just failed. The view shows it once in
  /// a snackbar and then clears it.
  final StatusActionFailure? actionFailure;

  /// Returns a copy with the given fields replaced. [actionFailure] is
  /// always cleared, since it is shown only once.
  StatusStatisticsLoaded copyWith({
    List<StatusStat>? items,
    bool? hasMore,
    int? page,
    bool? refreshing,
    bool? loadingMore,
  }) => StatusStatisticsLoaded(
    items: items ?? this.items,
    hasMore: hasMore ?? this.hasMore,
    page: page ?? this.page,
    openIndex: openIndex,
    refreshing: refreshing ?? this.refreshing,
    loadingMore: loadingMore ?? this.loadingMore,
  );

  /// Returns a copy with [openIndex] set to [index], which may be null.
  StatusStatisticsLoaded withOpenIndex(int? index) => StatusStatisticsLoaded(
    items: items,
    hasMore: hasMore,
    page: page,
    openIndex: index,
    refreshing: refreshing,
    loadingMore: loadingMore,
    actionFailure: actionFailure,
  );

  /// Returns a copy that carries [failure] for the view to show.
  StatusStatisticsLoaded withActionFailure(StatusActionFailure failure) =>
      StatusStatisticsLoaded(
        items: items,
        hasMore: hasMore,
        page: page,
        openIndex: openIndex,
        refreshing: refreshing,
        loadingMore: loadingMore,
        actionFailure: failure,
      );

  @override
  List<Object?> get props => [
    items,
    hasMore,
    page,
    openIndex,
    refreshing,
    loadingMore,
    actionFailure,
  ];
}

/// The first load failed and there is nothing to show.
final class StatusStatisticsFailed extends StatusStatisticsState {
  /// Creates the failed state for [failure].
  const StatusStatisticsFailed(this.failure);

  /// What went wrong. Turn it into copy with `failureMessage`.
  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}
