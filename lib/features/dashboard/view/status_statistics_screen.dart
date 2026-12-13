/// The Status Statistics screen, opened by "show details" on the
/// Dashboard.
///
/// Owns the per-status accordion read from the mock's paged
/// `GET /dashboard/status` through `StatusStatisticsCubit`: one item open
/// at a time, "see more" for the next page, and pull to refresh.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/widgets/back_header.dart';
import '../../../core/widgets/powered_by_footer.dart';
import '../cubit/status_statistics_cubit.dart';
import '../cubit/status_statistics_state.dart';
import 'dashboard_error_card.dart';
import 'status_accordion_item.dart';
import 'status_statistics_skeleton.dart';

/// Body of `/dashboard/status`, shown inside the signed-in shell.
///
/// Reads [StatusStatisticsCubit] from the route. A failed refresh or
/// "see more" keeps the list and shows a snackbar with Retry.
class StatusStatisticsScreen extends StatelessWidget {
  /// Creates the screen.
  const StatusStatisticsScreen({super.key});

  /// The title in the back header.
  static const String title = 'Status Statistics';

  /// What failed to load, as named in error copy.
  static const String thing = 'status statistics';

  /// The link text that loads the next page, as drawn.
  static const String seeMoreLabel = 'see more';

  @override
  Widget build(BuildContext context) {
    // The shell stays mounted after Back. Keep Retry on this route.
    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Theme.of(context).extension<AppColors>()!.surfacePage,
        body: _body(context.read<StatusStatisticsCubit>()),
      ),
    );
  }

  Widget _body(StatusStatisticsCubit cubit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BackHeader(title: title),
        Expanded(
          child: BlocConsumer<StatusStatisticsCubit, StatusStatisticsState>(
            listenWhen: (previous, current) =>
                previous is StatusStatisticsLoaded &&
                current is StatusStatisticsLoaded &&
                (current.actionFailure != null ||
                    (current.refreshing && !previous.refreshing) ||
                    (current.loadingMore && !previous.loadingMore)),
            listener: (context, state) {
              final messenger = ScaffoldMessenger.of(context);
              messenger.removeCurrentSnackBar();
              if (state case StatusStatisticsLoaded(
                actionFailure: final failed?,
              )) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(failureMessage(failed.failure, thing: thing)),
                    action: SnackBarAction(
                      label: 'Retry',
                      onPressed: switch (failed.action) {
                        StatusStatisticsAction.refresh => cubit.refresh,
                        StatusStatisticsAction.seeMore => cubit.seeMore,
                      },
                    ),
                  ),
                );
                cubit.clearActionFailure();
              }
            },
            builder: (context, state) {
              final content = switch (state) {
                StatusStatisticsLoading() => const StatusStatisticsSkeleton(),
                StatusStatisticsFailed(:final failure) => DashboardErrorCard(
                  failure: failure,
                  onRetry: cubit.load,
                  thing: thing,
                ),
                StatusStatisticsLoaded() => _StatusList(state: state),
              };
              return RefreshIndicator(
                onRefresh: cubit.refresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s4,
                        AppSpacing.s2,
                        AppSpacing.s4,
                        AppSpacing.s4,
                      ),
                      sliver: SliverToBoxAdapter(child: content),
                    ),
                    // Keeps the footer at the bottom of short content and
                    // after the list when it scrolls.
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: AppSpacing.s4,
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
          ),
        ),
      ],
    );
  }
}

class _StatusList extends StatelessWidget {
  const _StatusList({required this.state});

  final StatusStatisticsLoaded state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StatusStatisticsCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, stat) in state.items.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.s3),
          StatusAccordionItem(
            key: Key('status-item-$index'),
            stat: stat,
            open: state.openIndex == index,
            onToggle: () => cubit.open(index),
          ),
        ],
        if (state.loadingMore)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.s4),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (state.hasMore)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s3),
            child: Center(child: _SeeMoreButton(onPressed: cubit.seeMore)),
          ),
      ],
    );
  }
}

class _SeeMoreButton extends StatelessWidget {
  const _SeeMoreButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final linkSoft = theme.extension<AppColors>()!.linkSoft;
    return TextButton(
      key: const Key('status-see-more'),
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: linkSoft,
        textStyle: theme.textTheme.titleSmall,
        minimumSize: const Size(
          AppSpacing.minTapTarget,
          AppSpacing.minTapTarget,
        ),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(StatusStatisticsScreen.seeMoreLabel),
          Icon(Icons.expand_more, size: 20),
        ],
      ),
    );
  }
}
