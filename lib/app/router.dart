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
import '../features/orders/view/orders_placeholder.dart';
import 'app_routes.dart';
import 'shell/signed_in_shell.dart';

/// Builds the app router. Call it once and keep the result.
///
/// Routes are matched by path. Route-scoped Cubits are created in each
/// route's builder and closed when the route leaves. Signed-in screens sit
/// in a shell route with the drawer. The redirect reads [session]; the app
/// calls `refresh` on the router whenever the session changes, so a login
/// or logout re-runs it. An unknown path shows the plain fallback screen
/// instead of go_router's default error page.
GoRouter buildRouter({required SessionCubit session}) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) =>
        sessionRedirect(session.state, state.matchedLocation),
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
            builder: (context, state) => const OrdersPlaceholder(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const FallbackErrorScreen(),
  );
}

/// Where the router should send a merchant in [session] who asked for
/// [location], or null to let them stay.
///
/// Signed out on a signed-in screen goes to login; signed in on login goes
/// to the dashboard. The splash is left alone.
String? sessionRedirect(SessionState session, String location) {
  final signedIn = session is SessionSignedIn;
  final needsSession = AppRoutes.signedIn.contains(location);
  if (!signedIn && needsSession) return AppRoutes.login;
  if (signedIn && location == AppRoutes.login) return AppRoutes.dashboard;
  return null;
}
