import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_radii.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';

/// The inline card shown when a dashboard screen could not load and has
/// nothing to show: "Can't load {thing}.", the reason, and Retry.
class DashboardErrorCard extends StatelessWidget {
  /// Creates the card for [failure]. [onRetry] runs when Retry is tapped.
  const DashboardErrorCard({
    super.key,
    required this.failure,
    required this.onRetry,
    this.thing = 'dashboard',
  });

  /// What went wrong.
  final AppFailure failure;

  /// Starts a new load.
  final VoidCallback onRetry;

  /// What failed to load, as named in the copy, for example
  /// "status statistics".
  final String thing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headline = loadFailedMessage(thing);
    final detail = failureMessage(failure, thing: thing);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadii.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          children: [
            Text(
              headline,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
            if (detail != headline) ...[
              const SizedBox(height: AppSpacing.s2),
              Text(
                detail,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: AppSpacing.s2),
            TextButton(
              key: const Key('dashboard-retry'),
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
