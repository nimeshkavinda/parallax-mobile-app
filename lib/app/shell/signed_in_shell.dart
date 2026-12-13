import 'package:material_ui/material_ui.dart';

import '../../features/notifications/view/notifications_screen.dart';
import '../app_routes.dart';
import '../theme/app_colors.dart';
import 'app_drawer.dart';

/// The frame around every signed-in screen: app bar, hamburger and drawer.
///
/// Built by the router's shell route, which passes the current [location]
/// and the matched screen as [child].
class SignedInShell extends StatelessWidget {
  /// Creates the shell around [child] at [location].
  const SignedInShell({super.key, required this.location, required this.child});

  /// Path of the screen inside the shell, for example `/dashboard`.
  final String location;

  /// The screen to show under the app bar.
  final Widget child;

  /// Semantic label and tooltip of the hamburger button.
  static const String openMenuLabel = 'Open menu';

  /// Returns the app bar title for [location]. Status Statistics has none,
  /// because its title sits in the back header under the app bar.
  static String titleFor(String location) {
    if (location.startsWith(AppRoutes.orders)) return 'My Orders';
    if (location == AppRoutes.dashboardStatus) return '';
    return 'Dashboard';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.extension<AppColors>()!.surfacePage,
      appBar: AppBar(
        actions: const [NotificationBell()],
        centerTitle: true,
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: theme.colorScheme.surface,
        title: Text(titleFor(location), style: theme.textTheme.titleLarge),
        leading: Builder(
          builder: (context) => IconButton(
            key: const Key('shell-menu'),
            tooltip: openMenuLabel,
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: AppDrawer(location: location),
      body: child,
    );
  }
}
