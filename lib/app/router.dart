import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/errors/fallback_error_screen.dart';
import '../features/auth/cubit/login_cubit.dart';
import '../features/auth/view/login_screen.dart';
import '../features/auth/view/splash_screen.dart';
import 'app_routes.dart';

/// Builds the app router. Call it once and keep the result.
///
/// Routes are matched by path. Route-scoped Cubits are created in each
/// route's builder and closed when the route leaves. An unknown path shows
/// the plain fallback screen instead of go_router's default error page.
GoRouter buildRouter() {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => BlocProvider(
          create: (_) => LoginCubit(),
          child: const LoginScreen(),
        ),
      ),
    ],
    errorBuilder: (context, state) => const FallbackErrorScreen(),
  );
}
