import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_radii.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/skeleton_block.dart';
import 'stat_card.dart';

/// Grey stand-ins shaped like the three Dashboard cards, shown during the
/// first load instead of a spinner.
class DashboardSkeleton extends StatelessWidget {
  /// Creates the skeleton.
  const DashboardSkeleton({super.key});

  /// Screen reader label for the whole skeleton.
  static const String semanticLabel = 'Loading dashboard';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: semanticLabel,
      container: true,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SkeletonStatCard(rows: 1),
            const SizedBox(height: AppSpacing.s4),
            const _SkeletonStatCard(rows: 2),
            const SizedBox(height: AppSpacing.s4),
            Container(
              height: 66,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: AppRadii.lg,
                boxShadow: theme.extension<AppColors>()!.cardShadow,
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
              child: const Row(
                children: [
                  SkeletonBlock(
                    width: StatCard.iconSize,
                    height: StatCard.iconSize,
                  ),
                  SizedBox(width: AppSpacing.s4),
                  SkeletonBlock(width: 140, height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonStatCard extends StatelessWidget {
  const _SkeletonStatCard({required this.rows});

  final int rows;

  @override
  Widget build(BuildContext context) {
    const item = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBlock(width: StatCard.iconSize, height: StatCard.iconSize),
        SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBlock(width: 64, height: 24),
              SizedBox(height: AppSpacing.s2),
              SkeletonBlock(width: 72, height: 14),
              SizedBox(height: AppSpacing.s1),
              SkeletonBlock(width: 56, height: 14),
            ],
          ),
        ),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppRadii.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          children: [
            const SkeletonBlock(width: 140, height: 16),
            const SizedBox(height: AppSpacing.s5),
            for (var i = 0; i < rows; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.s4),
              const Row(
                children: [
                  Expanded(child: item),
                  SizedBox(width: AppSpacing.s2),
                  Expanded(child: item),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
