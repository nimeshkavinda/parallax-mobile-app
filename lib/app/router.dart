import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/errors/fallback_error_screen.dart';
import '../features/auth/cubit/login_cubit.dart';
import '../features/auth/cubit/session_cubit.dart';
import '../features/auth/cubit/session_state.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/view/login_screen.dart';
import '../features/auth/view/splash_screen.dart';
import '../features/dashboard/cubit/dashboard_cubit.dart';
import '../features/dashboard/cubit/status_statistics_cubit.dart';
import '../features/dashboard/data/dashboard_repository.dart';
import '../features/dashboard/data/status_statistics_repository.dart';
import '../features/dashboard/view/dashboard_screen.dart';
import '../features/dashboard/view/status_statistics_screen.dart';
import '../features/notifications/view/notifications_screen.dart';
import '../features/orders/cubit/export_cubit.dart';
import '../features/orders/cubit/order_detail_cubit.dart';
import '../features/orders/cubit/orders_cubit.dart';
import '../features/orders/data/export_repository.dart';
import '../features/orders/data/orders_repository.dart';
import '../features/orders/view/order_detail_sheet.dart';
import '../features/orders/view/order_list_screen.dart';
import '../features/orders/view/orders_screen.dart';
import '../features/tracking/cubit/tracking_cubit.dart';
import '../features/tracking/data/tracking_repository.dart';
import '../features/tracking/view/tracking_screen.dart';
import 'app_routes.dart';
import 'order_links.dart';
import 'shell/signed_in_shell.dart';
import 'theme/app_colors.dart';

/// Builds the app router. Call it once and keep the result.
///
/// Routes are matched by path. Route-scoped Cubits are created in each
/// route's builder and closed when the route leaves. Signed-in screens sit
/// in a shell route with the drawer. The redirect reads [session]; the app
/// calls `refresh` on the router whenever the session changes, so a login
/// or logout re-runs it. An unknown path shows the plain fallback screen
/// instead of go_router's default error page. An order held in [links]
/// opens once the merchant is signed in.
GoRouter buildRouter({required SessionCubit session, OrderLinks? links}) {
  final root = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: root,
    initialLocation: AppRoutes.splash,
    redirect: (context, state) =>
        sessionRedirect(session.state, state.matchedLocation, links: links),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => SplashScreen(startup: session.restore),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => BlocProvider(
          create: (context) =>
              LoginCubit(authRepository: context.read<AuthRepository>()),
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '${AppRoutes.orders}/:orderId/track',
        builder: (context, state) {
          final id = state.pathParameters['orderId']!;
          return BlocProvider(
            key: ValueKey(id),
            create: (context) => TrackingCubit(
              context.read<TrackingRepository>(),
              id,
              status: switch (state.extra) {
                String status => status,
                _ => null,
              },
            )..load(),
            child: const TrackingScreen(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            SignedInShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (context, state) => BlocProvider(
              create: (context) =>
                  DashboardCubit(context.read<DashboardRepository>())..load(),
              child: const DashboardScreen(),
            ),
            routes: [
              GoRoute(
                // Nested, so the Dashboard and its Cubit stay underneath.
                path: 'status',
                builder: (context, state) => BlocProvider(
                  create: (context) => StatusStatisticsCubit(
                    context.read<StatusStatisticsRepository>(),
                  )..load(),
                  child: const StatusStatisticsScreen(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (context, state) => BlocProvider(
              create: (context) =>
                  OrdersCubit(context.read<OrdersRepository>())..load(),
              child: const OrdersScreen(),
            ),
            routes: [
              GoRoute(
                path: 'status/:status',
                builder: (context, state) {
                  final name = state.pathParameters['status']!;
                  final status = name == 'all' ? null : name;
                  return MultiBlocProvider(
                    key: ValueKey(name),
                    providers: [
                      BlocProvider(
                        create: (context) => OrdersCubit(
                          context.read<OrdersRepository>(),
                          status: status,
                        )..load(),
                      ),
                      BlocProvider(
                        create: (context) => ExportCubit(
                          context.read<ExportRepository>(),
                          status: status,
                        ),
                      ),
                    ],
                    child: OrderListScreen(status: status),
                  );
                },
              ),
              GoRoute(
                // After status/:status, so /orders/status/<name> stays a list. A bare
                // /orders/status reads as an order ID and fails as not found.
                path: ':orderId',
                parentNavigatorKey: root,
                pageBuilder: (context, state) {
                  final id = state.pathParameters['orderId']!;
                  final composing =
                      state.uri.queryParameters['remark'] == 'new';
                  return _SheetPage(
                    // The route template alone would reuse the open sheet.
                    key: ValueKey((state.pageKey, id, state.extra)),
                    builder: (context) => switch (session.state) {
                      SessionSignedIn(:final merchant) => BlocProvider(
                        create: (context) => OrderDetailCubit(
                          context.read<OrdersRepository>(),
                          orderId: id,
                          author: merchant.name,
                          composing: composing,
                        )..load(),
                        child: const OrderDetailSheet(),
                      ),
                      // The redirect is already on its way to login.
                      SessionSignedOut() => const SizedBox.shrink(),
                    },
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const FallbackErrorScreen(),
  );
  links?.attach(router);
  return router;
}

/// Where the router should send a merchant in [session] who asked for
/// [location], or null to let them stay.
///
/// Signed out on a signed-in screen goes to login; signed in on login goes
/// to the order held in [links], if any, else to the dashboard. The splash
/// is left alone.
String? sessionRedirect(
  SessionState session,
  String location, {
  OrderLinks? links,
}) {
  final signedIn = session is SessionSignedIn;
  final needsSession =
      AppRoutes.signedIn.contains(location) ||
      location.startsWith('${AppRoutes.orders}/');
  if (!signedIn && needsSession) return AppRoutes.login;
  if (signedIn && location == AppRoutes.login) {
    return links?.pending ?? AppRoutes.dashboard;
  }
  return null;
}

/// A router page that shows its route as an inset modal sheet over
/// the shell, including its app bar. A swipe down,
/// a tap on the scrim, the close button and Android back all pop it.
class _SheetPage<T> extends Page<T> {
  const _SheetPage({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  Route<T> createRoute(BuildContext context) {
    final theme = Theme.of(context);
    return ModalBottomSheetRoute<T>(
      settings: this,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.89,
        child: SafeArea(
          top: false,
          minimum: EdgeInsets.only(
            bottom: MediaQuery.sizeOf(context).height * 0.05,
          ),
          child: builder(context),
        ),
      ),
      isScrollControlled: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      modalBarrierColor: theme.extension<AppColors>()!.scrim.withValues(
        alpha: 0.72,
      ),
      barrierLabel: MaterialLocalizations.of(context).scrimLabel,
    );
  }
}
