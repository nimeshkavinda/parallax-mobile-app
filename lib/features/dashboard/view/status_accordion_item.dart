import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_radii.dart';
import '../../../app/theme/app_spacing.dart';
import '../../orders/data/order_status.dart';
import '../data/status_stat.dart';
import 'ratio_ring.dart';

/// One status on the Status Statistics screen: a round badge beside the
/// status name, and when [open], the order count, delivery charge and
/// ratio.
///
/// Tapping anywhere on the item calls [onToggle]; the Cubit decides which
/// item is open.
class StatusAccordionItem extends StatelessWidget {
  /// Creates the item for [stat].
  const StatusAccordionItem({
    super.key,
    required this.stat,
    required this.open,
    required this.onToggle,
  });

  /// The numbers to show.
  final StatusStat stat;

  /// Whether the details are shown.
  final bool open;

  /// Opens or closes this item.
  final VoidCallback onToggle;

  /// Diameter of the round status badge.
  static const double badgeSize = 40;

  /// Size of the icon in each inner tile.
  static const double tileIconSize = 40;

  /// Title of the order count tile.
  static const String ordersLabel = 'No of Orders';

  /// Title of the delivery charge tile.
  static const String chargeLabel = 'Delivery Charge (LKR)';

  /// Returns the ratio line, for example "Ratio : 67%".
  static String ratioText(num ratio) => 'Ratio : $ratio%';

  /// Returns [charge] in LKR with two decimals, for example "50371.50".
  static String chargeText(num charge) => charge.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final status = OrderStatus.of(stat.status);
    final tone = colors.badgeColor(status.badge);
    final chevron = Icon(
      open ? Icons.expand_less : Icons.expand_more,
      color: colors.inkMuted,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadii.sm,
        boxShadow: colors.cardShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Semantics(
          expanded: open,
          child: InkWell(
            borderRadius: AppRadii.sm,
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: badgeSize,
                        height: badgeSize,
                        decoration: BoxDecoration(
                          color: tone,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          status.icon,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s4),
                      Expanded(
                        child: Text(
                          stat.status,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.inkMuted,
                          ),
                        ),
                      ),
                      if (!open) chevron,
                    ],
                  ),
                  if (open) ...[
                    const SizedBox(height: AppSpacing.s3),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _InnerTile(
                              title: ordersLabel,
                              icon: 'assets/images/icon-orders-count-down.png',
                              value: '${stat.orders}',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s3),
                          Expanded(
                            child: _InnerTile(
                              title: chargeLabel,
                              icon: 'assets/images/icon-delivery-charge.png',
                              value: chargeText(stat.deliveryCharge),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  ratioText(stat.ratio),
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              RatioRing(ratio: stat.ratio, color: tone),
                            ],
                          ),
                        ),
                        chevron,
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InnerTile extends StatelessWidget {
  const _InnerTile({
    required this.title,
    required this.icon,
    required this.value,
  });

  final String title;
  final String icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceTint,
        borderRadius: AppRadii.lg,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.inkMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            const SizedBox(height: AppSpacing.s2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  icon,
                  width: StatusAccordionItem.tileIconSize,
                  height: StatusAccordionItem.tileIconSize,
                  excludeFromSemantics: true,
                ),
                const SizedBox(width: AppSpacing.s2),
                Flexible(child: Text(value, style: theme.textTheme.titleSmall)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
