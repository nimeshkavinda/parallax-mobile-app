import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/widgets/back_header.dart';
import '../../../core/widgets/powered_by_footer.dart';
import '../../dashboard/view/dashboard_error_card.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';

/// Scroll area shared by the order grid and list.
class OrdersBody extends StatelessWidget {
  /// Creates a refreshable screen with a back header when [title] is set.
  const OrdersBody({super.key, this.title, required this.buildSliver});

  /// Title for the list's back header.
  final String? title;

  /// Builds the content or its skeleton while the first request runs.
  final Widget Function(BuildContext, OrdersLoaded?) buildSliver;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    // Keep Retry scoped to the current route when the shell stays mounted.
    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Theme.of(context).extension<AppColors>()!.surfacePage,
        body: Column(
          children: [
            if (title case final title?) BackHeader(title: title),
            Expanded(
              child: BlocConsumer<OrdersCubit, OrdersState>(
                listener: (context, state) {
                  final messenger = ScaffoldMessenger.of(context);
                  messenger.removeCurrentSnackBar();
                  if (state case OrdersLoaded(refreshFailure: final failure?)) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(failureMessage(failure, thing: 'orders')),
                        action: SnackBarAction(
                          label: 'Retry',
                          onPressed: cubit.load,
                        ),
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  final content = switch (state) {
                    OrdersFailure(:final failure) => SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.s4),
                        child: DashboardErrorCard(
                          thing: 'orders',
                          failure: failure,
                          onRetry: cubit.load,
                        ),
                      ),
                    ),
                    OrdersLoaded() => buildSliver(context, state),
                    OrdersInitial() || OrdersLoading() => SliverSemantics(
                      label: 'Loading orders',
                      sliver: buildSliver(context, null),
                    ),
                  };
                  return RefreshIndicator(
                    onRefresh: cubit.load,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        content,
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.s4,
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
        ),
      ),
    );
  }
}
