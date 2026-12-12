import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_radii.dart';
import '../../../app/theme/app_spacing.dart';
import 'stat_card.dart';

/// The Dashboard's Status Statistics card: icon, title and a
/// "show details" link.
///
/// Raised, unlike the flat Orders and Finance cards: radius 16 with the
/// card shadow.
class StatusSummaryCard extends StatelessWidget {
  /// Creates the card. [onShowDetails] runs when "show details" is tapped.
  const StatusSummaryCard({super.key, required this.onShowDetails});

  /// Opens the Status Statistics screen.
  final VoidCallback onShowDetails;

  /// The card title.
  static const String title = 'Status Statistics';

  /// The link text, as drawn.
  static const String showDetailsLabel = 'show details';

  /// Asset path of the card icon.
  static const String icon = 'assets/images/icon-status-statistics.png';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    return Container(
      constraints: const BoxConstraints(minHeight: 66),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadii.lg,
        boxShadow: colors.cardShadow,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      child: Row(
        children: [
          Image.asset(
            icon,
            width: StatCard.iconSize,
            height: StatCard.iconSize,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: AppSpacing.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.s2),
                Text(title, style: theme.textTheme.titleSmall),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    key: const Key('dashboard-show-details'),
                    onPressed: onShowDetails,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.linkSoft,
                      textStyle: theme.textTheme.titleSmall,
                      minimumSize: const Size(
                        AppSpacing.minTapTarget,
                        AppSpacing.minTapTarget,
                      ),
                    ),
                    child: const Text(showDetailsLabel),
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
