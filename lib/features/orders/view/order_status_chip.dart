import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../data/order_status.dart';

/// The merchant's status label shared by order rows and tracking.
class OrderStatusChip extends StatelessWidget {
  /// Displays the backend name with its matching colors.
  const OrderStatusChip(this.status, {super.key});

  /// Current status name.
  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final chip = OrderStatus.of(status).chip;
    return Container(
      decoration: ShapeDecoration(
        color: colors.chipBackground(chip),
        shape: const StadiumBorder(),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s1,
      ),
      child: Text(
        status,
        style: theme.textTheme.bodySmall?.copyWith(color: colors.chipInk(chip)),
      ),
    );
  }
}
