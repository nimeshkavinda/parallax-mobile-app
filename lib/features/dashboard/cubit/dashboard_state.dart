import 'package:equatable/equatable.dart';

import '../../../core/errors/app_failure.dart';
import '../data/dashboard_stats.dart';

/// What the Dashboard shows. Sealed, so the view handles every case.
sealed class DashboardState extends Equatable {
  /// Base constructor for the cases.
  const DashboardState();

  @override
  List<Object?> get props => [];
}

/// The first load is running and there is nothing to show yet.
final class DashboardLoading extends DashboardState {
  /// Creates the loading state.
  const DashboardLoading();
}

/// Numbers are on screen.
final class DashboardLoaded extends DashboardState {
  /// Creates the loaded state for [stats].
  const DashboardLoaded(
    this.stats, {
    this.offline = false,
    this.refreshing = false,
  });

  /// The numbers to show.
  final DashboardStats stats;

  /// True when the last request failed and [stats] may be out of date.
  final bool offline;

  /// True while a pull to refresh runs. [stats] stays visible meanwhile.
  final bool refreshing;

  /// Returns a copy with [offline] or [refreshing] replaced.
  DashboardLoaded copyWith({bool? offline, bool? refreshing}) =>
      DashboardLoaded(
        stats,
        offline: offline ?? this.offline,
        refreshing: refreshing ?? this.refreshing,
      );

  @override
  List<Object?> get props => [stats, offline, refreshing];
}

/// Loading failed and no numbers were ever available.
final class DashboardFailed extends DashboardState {
  /// Creates the failed state for [failure].
  const DashboardFailed(this.failure);

  /// What went wrong. Turn it into copy with `failureMessage`.
  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}
