/// The order status vocabulary: the nine status names the backend sends,
/// with the badge tone, chip style and badge glyph for each.
///
/// This is the only place a status name is paired with its look. Widgets
/// ask [OrderStatus.of] and resolve tones to colors with [StatusColors],
/// so no widget holds a status color of its own.
library;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

/// The color a round status badge is filled with.
///
/// [StatusColors.badgeColor] turns a tone into the theme color.
enum StatusBadge {
  /// Legend color 1, purple.
  status1,

  /// Legend color 2, orange.
  status2,

  /// Legend color 3, green.
  status3,

  /// Legend color 4, light teal.
  status4,

  /// Legend color 5, blue.
  status5,

  /// Legend color 6, dark orange.
  status6,

  /// Legend color 7, bright green. Used for unknown statuses.
  status7,

  /// Legend color 8, yellow.
  status8,

  /// Legend color 9, pink.
  status9,

  /// The danger red, used for Cancelled.
  danger,
}

/// The background and text color pair of a status chip.
///
/// [StatusColors.chipBackground] and [StatusColors.chipInk] turn a style into
/// theme colors.
enum StatusChip {
  /// Blue, for Confirmed.
  confirmed,

  /// Red-brown, for Cancelled and Failed To Deliver.
  cancelled,

  /// Green, for Delivered and Partially Delivered.
  delivered,

  /// Grey, for every other status.
  neutral,
}

/// One status name and how it looks.
@immutable
class OrderStatus {
  /// Creates a status entry.
  const OrderStatus({
    required this.name,
    required this.badge,
    required this.chip,
    required this.icon,
  });

  /// The status name exactly as the backend sends it.
  final String name;

  /// Fill tone of the round badge.
  final StatusBadge badge;

  /// Style of the status chip on order rows.
  final StatusChip chip;

  /// White glyph drawn on the badge.
  final IconData icon;

  /// Every known status, keyed by name, in legend order.
  static const Map<String, OrderStatus> all = {
    'Pickup Rider Assigned': OrderStatus(
      name: 'Pickup Rider Assigned',
      badge: StatusBadge.status1,
      chip: StatusChip.neutral,
      icon: Icons.add,
    ),
    'Picked Up': OrderStatus(
      name: 'Picked Up',
      badge: StatusBadge.status2,
      chip: StatusChip.neutral,
      icon: Icons.check,
    ),
    'Confirmed': OrderStatus(
      name: 'Confirmed',
      badge: StatusBadge.status3,
      chip: StatusChip.confirmed,
      icon: Icons.check,
    ),
    'Delivered': OrderStatus(
      name: 'Delivered',
      badge: StatusBadge.status4,
      chip: StatusChip.delivered,
      icon: Icons.add,
    ),
    'Partially Delivered': OrderStatus(
      name: 'Partially Delivered',
      badge: StatusBadge.status5,
      chip: StatusChip.delivered,
      icon: Icons.check,
    ),
    'Cancelled': OrderStatus(
      name: 'Cancelled',
      badge: StatusBadge.danger,
      chip: StatusChip.cancelled,
      icon: Icons.pie_chart,
    ),
    'Draft': OrderStatus(
      name: 'Draft',
      badge: StatusBadge.status6,
      chip: StatusChip.neutral,
      icon: Icons.remove,
    ),
    'Rescheduled': OrderStatus(
      name: 'Rescheduled',
      badge: StatusBadge.status8,
      chip: StatusChip.neutral,
      icon: Icons.circle_outlined,
    ),
    'Failed To Deliver': OrderStatus(
      name: 'Failed To Deliver',
      badge: StatusBadge.status9,
      chip: StatusChip.cancelled,
      icon: Icons.star_border,
    ),
  };

  /// Returns the entry for [name]. A name outside the vocabulary gets the
  /// neutral chip and the `status7` badge, so a new backend status still
  /// shows with its own name.
  static OrderStatus of(String name) =>
      all[name] ??
      OrderStatus(
        name: name,
        badge: StatusBadge.status7,
        chip: StatusChip.neutral,
        icon: Icons.change_history,
      );
}

/// Resolves status tones and chip styles to the theme's colors, so the
/// theme never needs to know the status vocabulary.
extension StatusColors on AppColors {
  /// Returns the fill color of a status badge with [tone].
  Color badgeColor(StatusBadge tone) => switch (tone) {
    StatusBadge.status1 => status1,
    StatusBadge.status2 => status2,
    StatusBadge.status3 => status3,
    StatusBadge.status4 => status4,
    StatusBadge.status5 => status5,
    StatusBadge.status6 => status6,
    StatusBadge.status7 => status7,
    StatusBadge.status8 => status8,
    StatusBadge.status9 => status9,
    StatusBadge.danger => danger,
  };

  /// Returns the background color of a status chip in [style].
  Color chipBackground(StatusChip style) => switch (style) {
    StatusChip.confirmed => chipConfirmedBg,
    StatusChip.cancelled => chipCancelledBg,
    StatusChip.delivered => chipDeliveredBg,
    StatusChip.neutral => chipNeutralBg,
  };

  /// Returns the text color of a status chip in [style].
  Color chipInk(StatusChip style) => switch (style) {
    StatusChip.confirmed => chipConfirmedInk,
    StatusChip.cancelled => chipCancelledInk,
    StatusChip.delivered => chipDeliveredInk,
    StatusChip.neutral => chipNeutralInk,
  };
}
