import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/brand_slot.dart';
import '../../features/auth/cubit/session_cubit.dart';
import '../../features/auth/cubit/session_state.dart';
import '../app_routes.dart';
import '../theme/app_spacing.dart';

/// The top-level navigation drawer: brand slot, merchant name, Dashboard,
/// My Orders and Log out.
///
/// Reads the merchant from `SessionCubit`. Log out calls
/// `SessionCubit.logout`, and the router then sends the merchant to login.
class AppDrawer extends StatelessWidget {
  /// Creates the drawer, highlighting the item for [location].
  const AppDrawer({super.key, required this.location});

  /// Path of the current screen, used to mark the selected item.
  final String location;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = context.watch<SessionCubit>().state;
    final merchantName = switch (session) {
      SessionSignedIn(:final merchant) => merchant.name,
      SessionSignedOut() => '',
    };

    void goTo(String route) {
      Navigator.of(context).pop();
      context.go(route);
    }

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandSlot(),
                  const SizedBox(height: AppSpacing.s2),
                  Text(merchantName, style: theme.textTheme.titleSmall),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              key: const Key('drawer-dashboard'),
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Dashboard'),
              selected: location.startsWith(AppRoutes.dashboard),
              onTap: () => goTo(AppRoutes.dashboard),
            ),
            ListTile(
              key: const Key('drawer-orders'),
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('My Orders'),
              selected: location.startsWith(AppRoutes.orders),
              onTap: () => goTo(AppRoutes.orders),
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              key: const Key('drawer-logout'),
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              onTap: () {
                Navigator.of(context).pop();
                context.read<SessionCubit>().logout();
              },
            ),
          ],
        ),
      ),
    );
  }
}
