import 'package:equatable/equatable.dart';

import 'dashboard_stats.dart';

/// Dashboard numbers plus where they came from.
class DashboardSnapshot extends Equatable {
  /// Creates a snapshot of [stats].
  const DashboardSnapshot(this.stats, {required this.fromCache});

  /// The numbers to show.
  final DashboardStats stats;

  /// True when the mock could not be reached and [stats] is the last good
  /// response saved on the device.
  final bool fromCache;

  @override
  List<Object?> get props => [stats, fromCache];
}
