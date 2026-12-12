import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_radii.dart';
import '../../../app/theme/app_spacing.dart';
import 'status_accordion_item.dart';

/// Grey stand-ins shaped like the status accordion, shown during the first
/// load instead of a spinner. The first item is drawn open, as the real
/// list opens it.
class StatusStatisticsSkeleton extends StatelessWidget {
  /// Creates the skeleton.
  const StatusStatisticsSkeleton({super.key});

  /// Screen reader label for the whole skeleton.
  static const String semanticLabel = 'Loading status statistics';

  /// Number of stand-in items, one page of statuses.
  static const int itemCount = 6;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      container: true,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < itemCount; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.s3),
              _SkeletonItem(open: i == 0),
            ],
          ],
        ),
      ),
    );
  }
}

class _SkeletonItem extends StatelessWidget {
  const _SkeletonItem({required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadii.sm,
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              _Bone(
                width: StatusAccordionItem.badgeSize,
                height: StatusAccordionItem.badgeSize,
                circle: true,
              ),
              SizedBox(width: AppSpacing.s4),
              _Bone(width: 140, height: 16),
            ],
          ),
          if (open) ...[
            const SizedBox(height: AppSpacing.s3),
            const Row(
              children: [
                Expanded(child: _Bone(height: 88)),
                SizedBox(width: AppSpacing.s3),
                Expanded(child: _Bone(height: 88)),
              ],
            ),
            const SizedBox(height: AppSpacing.s3),
            const Center(child: _Bone(width: 96, height: 16)),
          ],
        ],
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  const _Bone({this.width, required this.height, this.circle = false});

  final double? width;
  final double height;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Container(
      width: width,
      height: height,
      decoration: circle
          ? BoxDecoration(color: color, shape: BoxShape.circle)
          : BoxDecoration(color: color, borderRadius: AppRadii.sm),
    );
  }
}
