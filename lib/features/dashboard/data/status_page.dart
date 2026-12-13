import 'package:equatable/equatable.dart';

import 'status_stat.dart';

/// One page of `GET /dashboard/status`: some statuses and whether more
/// pages follow.
class StatusPage extends Equatable {
  /// Creates a page of [statuses].
  const StatusPage({required this.statuses, required this.hasMore});

  /// Parses the body `{"statuses": [...], "hasMore": true}`.
  ///
  /// Throws [FormatException] when the body or any status has the wrong
  /// shape.
  factory StatusPage.fromJson(Map<String, Object?> json) {
    return switch (json) {
      {
        'statuses': final List<Object?> statuses,
        'hasMore': final bool hasMore,
      } =>
        StatusPage(
          statuses: [
            for (final item in statuses)
              if (item is Map<String, Object?>)
                StatusStat.fromJson(item)
              else
                throw const FormatException('Status entry is not an object.'),
          ],
          hasMore: hasMore,
        ),
      _ => throw const FormatException('Status page JSON has the wrong shape.'),
    };
  }

  /// The statuses on this page, in the order the mock lists them.
  final List<StatusStat> statuses;

  /// True when a later page holds more statuses.
  final bool hasMore;

  /// Returns the JSON shape [StatusPage.fromJson] reads.
  Map<String, Object?> toJson() => {
    'statuses': [for (final stat in statuses) stat.toJson()],
    'hasMore': hasMore,
  };

  @override
  List<Object?> get props => [statuses, hasMore];
}
