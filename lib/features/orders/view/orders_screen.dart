/// My Orders groups the merchant's orders by their current status.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_radii.dart';
import '../../../app/theme/app_spacing.dart';
import '../cubit/orders_cubit.dart';
import 'orders_body.dart';

/// The two-column grid of order counts in the signed-in shell.
class OrdersScreen extends StatelessWidget {
  /// Creates the grid.
  const OrdersScreen({super.key});

  static const _tiles = <String?, String>{
    null: 'orders-count',
    'Draft': 'delivery-charge-exchange',
    'Confirmed': 'invoice-value',
    'Cancelled': 'pending-invoice',
    'Delivered': 'paid-coins',
    'Partially Delivered': 'approved',
    'Rescheduled': 'paid-coins',
    'Failed To Deliver': 'approved',
    'Pickup Rider Assigned': 'status-statistics',
    'Picked Up': 'orders-count-down',
  };

  @override
  Widget build(BuildContext context) {
    return OrdersBody(
      buildSliver: (context, state) {
        final theme = Theme.of(context);
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        return SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.s5),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.s6,
              mainAxisSpacing: AppSpacing.s5,
              mainAxisExtent: 144 * scale.clamp(1.0, double.infinity),
            ),
            delegate: SliverChildListDelegate([
              for (final tile in _tiles.entries)
                if (state == null)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: AppRadii.lg,
                    ),
                  )
                else
                  _StatusTile(
                    status: tile.key,
                    image: 'assets/images/icon-${tile.value}.png',
                    count: tile.key == null
                        ? state.total
                        : state.counts[tile.key]!,
                  ),
            ]),
          ),
        );
      },
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.status,
    required this.image,
    required this.count,
  });

  final String? status;
  final String image;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final icon = Image.asset(
      image,
      height: 48,
      width: 48,
      excludeFromSemantics: true,
    );
    final value = Text('$count', style: theme.textTheme.headlineSmall);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadii.lg,
        boxShadow: colors.cardShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadii.lg,
          onTap: () async {
            final grid = context.read<OrdersCubit>();
            await context.push<void>(AppRoutes.ordersByStatus(status));
            await grid.load(supersede: true);
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.s1,
            children: [
              if (status == null || status == 'Draft')
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.s2,
                  children: [icon, value],
                )
              else ...[
                Flexible(child: icon),
                value,
              ],
              Text(
                status ?? 'All Orders',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.inkSecondary,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
