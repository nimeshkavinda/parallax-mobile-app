import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/widgets/back_header.dart';
import '../../../core/widgets/powered_by_footer.dart';
import '../../dashboard/view/dashboard_error_card.dart';
import '../cubit/export_state.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import 'export_button.dart';

/// Scroll area shared by the order grid and list.
class OrdersBody extends StatefulWidget {
  /// Creates a refreshable screen with a back header when [title] is set.
  const OrdersBody({super.key, this.title, required this.buildSliver});

  /// Title for the list's back header.
  final String? title;

  /// Builds the content or its skeleton while the first request runs.
  final Widget Function(BuildContext, OrdersLoaded?) buildSliver;

  @override
  State<OrdersBody> createState() => _OrdersBodyState();
}

class _OrdersBodyState extends State<OrdersBody> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  ExportState? _export;
  GoRouter? _router;
  String? _location;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.maybeOf(context);
    if (identical(router, _router)) return;
    _router?.routerDelegate.removeListener(_onLocationChanged);
    _router = router;
    _location = router?.routerDelegate.currentConfiguration.uri.path;
    router?.routerDelegate.addListener(_onLocationChanged);
  }

  // The order sheet opens on the root navigator, above this screen's
  // shell, so it can't reach this messenger and its scrim would show the
  // snackbar. Any move away from this location hides it instead.
  void _onLocationChanged() {
    final here = _router?.routerDelegate.currentConfiguration.uri.path;
    if (here != _location) _messenger.currentState?.hideCurrentSnackBar();
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_onLocationChanged);
    super.dispose();
  }

  void _showExport(BuildContext context, ExportState export, SnackBar message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    _export = export;
    messenger.showSnackBar(message).closed.then((_) {
      if (!context.mounted || !identical(_export, export)) return;
      _export = null;
      // Only show a deferred refresh error if it still applies.
      _showRefreshError(context, context.read<OrdersCubit>().state);
    });
  }

  void _showRefreshError(BuildContext context, OrdersState state) {
    final messenger = ScaffoldMessenger.of(context);
    if (_export != null) {
      if (_export case ExportFailure(failure: StorageFailure())
          when state is OrdersLoaded && state.orders.isEmpty) {
        messenger.removeCurrentSnackBar();
      }
      return;
    }
    messenger.removeCurrentSnackBar();
    if (state case OrdersLoaded(refreshFailure: final failure?)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(failureMessage(failure, thing: 'orders')),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: context.read<OrdersCubit>().load,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    // Keep Retry scoped to the current route when the shell stays mounted.
    return ScaffoldMessenger(
      key: _messenger,
      child: Scaffold(
        backgroundColor: Theme.of(context).extension<AppColors>()!.surfacePage,
        body: Column(
          children: [
            if (widget.title case final title?)
              BackHeader(
                title: title,
                trailing: ExportButton(showMessage: _showExport),
              ),
            Expanded(
              child: BlocConsumer<OrdersCubit, OrdersState>(
                listener: _showRefreshError,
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
                    OrdersLoaded() => widget.buildSliver(context, state),
                    OrdersInitial() || OrdersLoading() => SliverSemantics(
                      label: 'Loading orders',
                      sliver: widget.buildSliver(context, null),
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
