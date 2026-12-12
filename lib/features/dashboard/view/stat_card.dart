import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_radii.dart';
import '../../../app/theme/app_spacing.dart';

/// One number on a [StatCard]: icon, value and label.
class StatItem {
  /// Creates an item showing [value] over [label], next to [icon].
  const StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  /// Asset path of the 45px icon.
  final String icon;

  /// The value as shown, already shortened, for example "3.1k".
  final String value;

  /// The label under the value, for example "Orders Count".
  final String label;
}

/// A flat white statistics card: a centered title over a grid of
/// [StatItem]s, two per row.
///
/// Used for the Dashboard's Orders and Finance Statistics cards: radius 8,
/// no shadow.
class StatCard extends StatelessWidget {
  /// Creates the card titled [title] showing [items].
  const StatCard({
    super.key,
    required this.title,
    required this.items,
    required this.valueStyle,
  });

  /// Card title, for example "Orders Statistics".
  final String title;

  /// The numbers, laid out two per row in order.
  final List<StatItem> items;

  /// Text style of the values. Finance values are a step smaller.
  final TextStyle? valueStyle;

  /// Side of the square icon next to each value.
  static const double iconSize = 45;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpacing.s4));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _StatItemView(items[i], valueStyle: valueStyle)),
            const SizedBox(width: AppSpacing.s2),
            Expanded(
              child: i + 1 < items.length
                  ? _StatItemView(items[i + 1], valueStyle: valueStyle)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadii.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.s5),
            ...rows,
          ],
        ),
      ),
    );
  }
}

class _StatItemView extends StatelessWidget {
  const _StatItemView(this.item, {required this.valueStyle});

  final StatItem item;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            item.icon,
            width: StatCard.iconSize,
            height: StatCard.iconSize,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.value, style: valueStyle),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  item.label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.extension<AppColors>()!.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
