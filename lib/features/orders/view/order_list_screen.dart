import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_radii.dart';
import '../../../app/theme/app_spacing.dart';
import '../data/order.dart';
import '../data/order_status.dart';
import 'orders_body.dart';

/// Shows the orders selected by the route's Cubit.
///
/// Tapping a row opens its detail sheet. The row's kebab menu offers View
/// details and Add remark.
class OrderListScreen extends StatelessWidget {
  /// Creates a list for [status], or All Orders when it is null.
  const OrderListScreen({super.key, required this.status});

  /// Semantic label and tooltip of each row's kebab menu button.
  static const String orderActionsLabel = 'Order actions';

  /// The active status name for the back header and empty state.
  final String? status;

  @override
  Widget build(BuildContext context) {
    return OrdersBody(
      title: status ?? 'All Orders',
      buildSliver: (context, state) {
        final orders = state?.orders;
        if (orders != null && orders.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyOrders(status: status),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s6,
            AppSpacing.s4,
            AppSpacing.s4,
          ),
          sliver: SliverList.separated(
            itemCount: orders?.length ?? 7,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s2),
            itemBuilder: (context, index) => _OrderRow(order: orders?[index]),
          ),
        );
      },
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});

  final Order? order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final order = this.order;
    if (order == null) {
      return Container(
        height: 56,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: AppRadii.sm,
        ),
      );
    }
    final chip = OrderStatus.of(order.status).chip;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadii.sm,
        boxShadow: colors.cardShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadii.sm,
          onTap: () => context.push(AppRoutes.orderDetail(order.id)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.s4,
                top: AppSpacing.s1,
                bottom: AppSpacing.s1,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      runAlignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s1,
                      children: [
                        Text(
                          order.id,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.inkMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Container(
                          decoration: ShapeDecoration(
                            color: colors.chipBackground(chip),
                            shape: const StadiumBorder(),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s3,
                            vertical: AppSpacing.s1,
                          ),
                          child: Text(
                            order.status,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.chipInk(chip),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<_OrderAction>(
                    key: Key('order-actions-${order.id}'),
                    tooltip: OrderListScreen.orderActionsLabel,
                    icon: const Icon(Icons.more_vert),
                    onSelected: (action) => context.push(
                      AppRoutes.orderDetail(
                        order.id,
                        addRemark: action == _OrderAction.addRemark,
                      ),
                    ),
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: _OrderAction.viewDetails,
                        child: Text('View details'),
                      ),
                      PopupMenuItem(
                        value: _OrderAction.addRemark,
                        child: Text('Add remark'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The choices in an order row's kebab menu.
enum _OrderAction { viewDetails, addRemark }

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders({required this.status});

  final String? status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badge = status == null ? null : OrderStatus.of(status!);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.s3,
      children: [
        CircleAvatar(
          backgroundColor: badge == null
              ? theme.colorScheme.primary
              : theme.extension<AppColors>()!.badgeColor(badge.badge),
          foregroundColor: theme.colorScheme.onPrimary,
          child: Icon(badge?.icon ?? Icons.receipt_long),
        ),
        Text(
          badge == null
              ? 'No orders.'
              : 'No ${badge.name.toLowerCase()} orders.',
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
