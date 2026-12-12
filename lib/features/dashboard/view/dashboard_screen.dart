/// The dashboard feature: the first screen a signed-in merchant sees.
///
/// Owns the Orders, Finance and Status Statistics cards, read from the
/// mock's `GET /dashboard` through `DashboardCubit`, with the last good
/// response cached on the device for offline use.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/powered_by_footer.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../data/dashboard_stats.dart';
import 'compact_number.dart';
import 'dashboard_error_card.dart';
import 'dashboard_skeleton.dart';
import 'stat_card.dart';
import 'status_summary_card.dart';

/// Body of `/dashboard`, shown inside the signed-in shell.
///
/// Reads [DashboardCubit] from the route. Pull to refresh reloads while
/// the current numbers stay on screen.
class DashboardScreen extends StatelessWidget {
  /// Creates the screen.
  const DashboardScreen({super.key});

  /// Caption shown over numbers that came from the cache.
  static const String offlineCaption = 'Offline';

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DashboardCubit>();
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        final content = switch (state) {
          DashboardLoading() => const DashboardSkeleton(),
          DashboardFailed(:final failure) => DashboardErrorCard(
            failure: failure,
            onRetry: cubit.load,
          ),
          DashboardLoaded(:final stats, :final offline) => _DashboardCards(
            stats: stats,
            offline: offline,
          ),
        };
        return RefreshIndicator(
          onRefresh: cubit.refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.s4),
                sliver: SliverToBoxAdapter(child: content),
              ),
              // Keeps the footer at the bottom of short content and after
              // the cards when they scroll.
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: AppSpacing.s6,
                      bottom: AppSpacing.s4,
                    ),
                    child: PoweredByFooter(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DashboardCards extends StatelessWidget {
  const _DashboardCards({required this.stats, required this.offline});

  final DashboardStats stats;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (offline) ...[
          Row(
            key: const Key('dashboard-offline'),
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off, size: 16, color: colors.inkMuted),
              const SizedBox(width: AppSpacing.s1),
              Text(
                DashboardScreen.offlineCaption,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
        ],
        StatCard(
          title: 'Orders Statistics',
          valueStyle: theme.textTheme.headlineSmall,
          items: [
            StatItem(
              icon: 'assets/images/icon-orders-count.png',
              value: compactNumber(stats.ordersCount),
              label: 'Orders Count',
            ),
            StatItem(
              icon: 'assets/images/icon-delivery-charge-exchange.png',
              value: compactNumber(stats.deliveryCharge),
              label: 'Total Delivery Charge (LKR)',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        StatCard(
          title: 'Finance Statistics',
          valueStyle: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
          items: [
            StatItem(
              icon: 'assets/images/icon-invoice-value.png',
              value: compactNumber(stats.invoiceValue),
              label: 'Invoice value (LKR)',
            ),
            StatItem(
              icon: 'assets/images/icon-pending-invoice.png',
              value: compactNumber(stats.pendingInvoice),
              label: 'Pending Invoice (LKR)',
            ),
            StatItem(
              icon: 'assets/images/icon-paid-coins.png',
              value: compactNumber(stats.paidInvoiceValue),
              label: 'Paid Invoice value (LKR)',
            ),
            StatItem(
              icon: 'assets/images/icon-approved.png',
              value: compactNumber(stats.approvedInvoice),
              label: 'Approved Invoice (LKR)',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        StatusSummaryCard(
          onShowDetails: () => context.go(AppRoutes.dashboardStatus),
        ),
      ],
    );
  }
}
