import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/app/router.dart';
import 'package:parallax_mobile_app/app/theme/app_theme.dart';
import 'package:parallax_mobile_app/core/config/app_config.dart';
import 'package:parallax_mobile_app/core/errors/fallback_error_screen.dart';

void main() {
  group('buildRouter', () {
    testWidgets('an unknown path shows the fallback screen', (tester) async {
      final router = buildRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(
        RepositoryProvider<AppConfig>.value(
          value: const AppConfig(
            mockBaseUrl: 'https://mock.test',
            merchantBrandName: 'Demo Courier',
          ),
          child: MaterialApp.router(
            theme: buildAppTheme(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      router.go('/no-such-page');
      await tester.pumpAndSettle();

      expect(find.text(FallbackErrorScreen.message), findsOneWidget);
    });
  });
}
