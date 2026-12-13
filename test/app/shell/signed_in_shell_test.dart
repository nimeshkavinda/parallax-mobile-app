import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/app/app_routes.dart';
import 'package:parallax_mobile_app/app/shell/signed_in_shell.dart';
import 'package:parallax_mobile_app/app/theme/app_theme.dart';
import 'package:parallax_mobile_app/core/config/app_config.dart';
import 'package:parallax_mobile_app/features/auth/cubit/session_cubit.dart';
import 'package:parallax_mobile_app/features/auth/cubit/session_state.dart';
import 'package:parallax_mobile_app/features/notifications/cubit/notifications_cubit.dart';
import 'package:parallax_mobile_app/features/notifications/data/notifications_repository.dart';

import '../../helpers/memory_store.dart';
import '../../helpers/mocks.dart';

const _config = AppConfig(
  mockBaseUrl: 'https://mock.test',
  merchantBrandName: 'Demo Courier',
);

/// Pumps the shell inside a small router, signed in as the demo merchant.
Future<(GoRouter, SessionCubit, MockSessionRepository)> _pumpShell(
  WidgetTester tester,
) async {
  final auth = MockSessionRepository();
  final session = SessionCubit(auth);
  await session.signedIn(demoSession);
  addTearDown(session.close);

  final router = GoRouter(
    initialLocation: AppRoutes.dashboard,
    routes: [
      GoRoute(path: AppRoutes.login, builder: (_, _) => const Text('login')),
      ShellRoute(
        builder: (context, state, child) =>
            SignedInShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, _) => const Text('dashboard body'),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (_, _) => const Text('orders body'),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    RepositoryProvider<AppConfig>.value(
      value: _config,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                NotificationsCubit(NotificationsRepository(MemoryStore())),
          ),
          BlocProvider.value(value: session),
        ],
        child: MaterialApp.router(theme: buildAppTheme(), routerConfig: router),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (router, session, auth);
}

Future<void> _openDrawer(WidgetTester tester) async {
  await tester.tap(find.byTooltip(SignedInShell.openMenuLabel));
  await tester.pumpAndSettle();
}

void main() {
  test('Status Statistics leaves the app bar title to its back header', () {
    expect(SignedInShell.titleFor(AppRoutes.dashboardStatus), isEmpty);
    expect(SignedInShell.titleFor(AppRoutes.dashboard), 'Dashboard');
  });

  testWidgets('the hamburger has the "Open menu" label', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpShell(tester);

    expect(
      tester.getSemantics(find.byKey(const Key('shell-menu'))),
      isSemantics(
        tooltip: SignedInShell.openMenuLabel,
        isButton: true,
        hasTapAction: true,
      ),
    );
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('the drawer shows brand, merchant name and the items', (
    tester,
  ) async {
    await _pumpShell(tester);
    expect(find.text('Dashboard'), findsOneWidget);

    await _openDrawer(tester);

    final drawer = find.byType(Drawer);
    for (final text in [
      'Demo Courier',
      'Iphone Store',
      'Dashboard',
      'My Orders',
      'Log out',
    ]) {
      expect(
        find.descendant(of: drawer, matching: find.text(text)),
        findsOneWidget,
      );
    }
  });

  testWidgets('My Orders opens orders and retitles the app bar', (
    tester,
  ) async {
    await _pumpShell(tester);
    await _openDrawer(tester);

    await tester.tap(find.byKey(const Key('drawer-orders')));
    await tester.pumpAndSettle();

    expect(find.text('orders body'), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('My Orders'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Log out closes the drawer and clears the session', (
    tester,
  ) async {
    final (_, session, auth) = await _pumpShell(tester);
    await _openDrawer(tester);

    await tester.tap(find.byKey(const Key('drawer-logout')));
    await tester.pumpAndSettle();

    expect(session.state, const SessionSignedOut());
    verify(() => auth.logout()).called(1);
    expect(find.byType(Drawer), findsNothing);
  });
}
