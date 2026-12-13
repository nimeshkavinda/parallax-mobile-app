import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:parallax_mobile_app/app/app.dart';
import 'package:parallax_mobile_app/app/app_routes.dart';
import 'package:parallax_mobile_app/app/theme/app_theme.dart';
import 'package:parallax_mobile_app/core/config/app_config.dart';
import 'package:parallax_mobile_app/core/widgets/powered_by_footer.dart';
import 'package:parallax_mobile_app/features/auth/view/login_screen.dart';
import 'package:parallax_mobile_app/features/auth/view/splash_screen.dart';

import '../../../helpers/memory_store.dart';

const _config = AppConfig(
  mockBaseUrl: 'https://mock.test',
  merchantBrandName: 'Demo Courier',
);

void main() {
  testWidgets('splash shows the brand and footer until startup completes', (
    tester,
  ) async {
    final startup = Completer<void>();
    final router = GoRouter(
      initialLocation: AppRoutes.splash,
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (_, _) => SplashScreen(startup: () => startup.future),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (_, _) => const Text('login route'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      RepositoryProvider<AppConfig>.value(
        value: _config,
        child: MaterialApp.router(theme: buildAppTheme(), routerConfig: router),
      ),
    );
    await tester.pump();

    expect(find.text('Demo Courier'), findsOneWidget);
    expect(find.text(PoweredByFooter.text), findsOneWidget);
    expect(find.text('login route'), findsNothing);

    startup.complete();
    await tester.pumpAndSettle();

    expect(find.text('login route'), findsOneWidget);
  });

  testWidgets('the app launches on splash and lands on login', (tester) async {
    await tester.pumpWidget(ParallaxApp(config: _config, store: MemoryStore()));

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);

    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Demo Courier'), findsOneWidget);
  });
}
