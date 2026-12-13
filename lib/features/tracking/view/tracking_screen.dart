/// Shows a simulated parcel journey and the merchant's order details.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/skeleton_block.dart';
import '../../../core/errors/failure_message.dart';
import '../../dashboard/view/dashboard_error_card.dart';
import '../../notifications/view/notifications_screen.dart';
import '../../orders/view/order_status_chip.dart';
import '../cubit/tracking_cubit.dart';
import 'parcel_map.dart';

/// Full-screen tracking with a separate card below the camera viewport.
class TrackingScreen extends StatelessWidget {
  /// Reads the route-scoped tracking Cubit.
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: const [NotificationBell()],
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.ordersByStatus(null));
            }
          },
        ),
        title: const Text('Track order'),
      ),
      body: SafeArea(
        child: BlocBuilder<TrackingCubit, TrackingState>(
          builder: (context, state) => switch (state) {
            TrackingInitial() || TrackingLoading() => Semantics(
              label: 'Loading tracking details',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: SkeletonBlock()),
                  SingleChildScrollView(
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.s4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: AppSpacing.s2,
                          children: [
                            SkeletonBlock(width: 120, height: 24),
                            SkeletonBlock(width: 208, height: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            TrackingFailed(:final failure) => Center(
              child: SingleChildScrollView(
                child: DashboardErrorCard(
                  failure: failure,
                  thing: 'route',
                  onRetry: context.read<TrackingCubit>().load,
                ),
              ),
            ),
            TrackingLoaded() => _Journey(state),
          },
        ),
      ),
    );
  }
}

class _Journey extends StatelessWidget {
  const _Journey(this.state);
  final TrackingLoaded state;

  @override
  Widget build(BuildContext context) {
    final (:order, :route, :hasMapsKey) = state.details;
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: route != null && hasMapsKey
              ? ParcelMap(route)
              : Icon(
                  Icons.map_outlined,
                  size: 64,
                  color: theme.colorScheme.outline,
                ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.55,
          ),
          child: SingleChildScrollView(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s2,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.s2,
                      children: [
                        Text(order.id, style: theme.textTheme.titleMedium),
                        OrderStatusChip(order.status),
                      ],
                    ),
                    if (route != null)
                      Text('${route.origin} → ${route.destination}'),
                    if (route == null || !hasMapsKey)
                      const Text(mapUnavailableMessage),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
