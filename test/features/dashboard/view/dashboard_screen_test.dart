import 'dart:async';

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/app/app_routes.dart';
import 'package:parallax_mobile_app/app/theme/app_colors.dart';
import 'package:parallax_mobile_app/app/theme/app_theme.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/core/widgets/powered_by_footer.dart';
import 'package:parallax_mobile_app/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_snapshot.dart';
import 'package:parallax_mobile_app/features/dashboard/view/dashboard_screen.dart';
import 'package:parallax_mobile_app/features/dashboard/view/dashboard_skeleton.dart';
import 'package:parallax_mobile_app/features/dashboard/view/stat_card.dart';
import 'package:parallax_mobile_app/features/dashboard/view/status_summary_card.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/skeleton.dart';

const _fresh = Ok<DashboardSnapshot>(
  DashboardSnapshot(demoStats, fromCache: false),
);

void main() {
  late MockDashboardRepository repository;

  setUp(() => repository = MockDashboardRepository());

  void answer(Result<DashboardSnapshot> result) =>
      when(repository.load).thenAnswer((_) async => result);

  /// Pumps the screen at `/dashboard` with a fresh Cubit that starts loading.
  Future<void> pumpScreen(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.dashboard,
      routes: [
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (context, _) => BlocProvider(
            create: (_) => DashboardCubit(repository)..load(),
            child: Scaffold(
              backgroundColor: Theme.of(context)
                  .extension<AppColors>()!
                  .surfacePage,
              body: const DashboardScreen(),
            ),
          ),
          routes: [
            GoRoute(path: 'status', builder: (_, _) => const Text('status')),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: buildAppTheme(), routerConfig: router),
    );
  }

  testWidgets('all three dashboard shadows fade into the page', (tester) async {
    await tester.binding.setSurfaceSize(const Size(376, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    answer(_fresh);
    final disabled = debugDisableShadows;
    debugDisableShadows = false;
    try {
      await pumpScreen(tester);
      await tester.pumpAndSettle();
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find
            .ancestor(
              of: find.byType(Scaffold),
              matching: find.byType(RepaintBoundary),
            )
            .first,
      );
      final pixels = await tester.runAsync(() async {
        final image = await boundary.toImage();
        try {
          return await image.toByteData();
        } finally {
          image.dispose();
        }
      });
      for (final card in [
        find.byType(StatCard).first,
        find.byType(StatCard).last,
        find.byType(StatusSummaryCard),
      ]) {
        final edge = boundary.globalToLocal(tester.getRect(card).bottomCenter);
        int red(int dy) => pixels!.getUint8(
          ((edge.dy.round() + dy) * boundary.size.width.round() +
                  edge.dx.round()) *
              4,
        );
        // Red channel below each card in dashboard.png. Allow for blur rounding.
        expect(red(0), closeTo(225, 5), reason: card.toString());
        expect(red(4), closeTo(239, 5), reason: card.toString());
        expect(red(10), closeTo(249, 2), reason: card.toString());
      }
    } finally {
      debugDisableShadows = disabled;
    }
  });

  testWidgets('first load shows the skeleton, then the three cards', (
    tester,
  ) async {
    final pending = Completer<Result<DashboardSnapshot>>();
    when(repository.load).thenAnswer((_) => pending.future);
    await pumpScreen(tester);
    await tester.pump();

    expect(find.byType(DashboardSkeleton), findsOneWidget);
    expectVisibleSkeleton(tester);
    expect(find.text('3.1k'), findsNothing);

    pending.complete(_fresh);
    await tester.pumpAndSettle();

    expect(find.byType(DashboardSkeleton), findsNothing);
    for (final text in [
      'Orders Statistics',
      '3.1k',
      'Orders Count',
      '4.8k',
      'Total Delivery Charge (LKR)',
      'Finance Statistics',
      '234.1k',
      'Invoice value (LKR)',
      '122.3k',
      'Pending Invoice (LKR)',
      '678.7k',
      'Paid Invoice value (LKR)',
      '101.1k',
      'Approved Invoice (LKR)',
      'Status Statistics',
      'show details',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text(DashboardScreen.offlineCaption), findsNothing);
    expect(find.byType(PoweredByFooter), findsOneWidget);
  });

  testWidgets('an error with no cache shows the copy and Retry reloads', (
    tester,
  ) async {
    answer(const Err(NetworkFailure()));
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text("Can't load dashboard."), findsOneWidget);
    expect(
      find.text("Can't reach the server. Check your connection and try again."),
      findsOneWidget,
    );

    answer(_fresh);
    await tester.tap(find.byKey(const Key('dashboard-retry')));
    await tester.pumpAndSettle();

    expect(find.text("Can't load dashboard."), findsNothing);
    expect(find.text('3.1k'), findsOneWidget);
    verify(repository.load).called(2);
  });

  testWidgets('a server error shows the load copy once', (tester) async {
    answer(const Err(ServerFailure()));
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text("Can't load dashboard."), findsOneWidget);
    expect(find.byKey(const Key('dashboard-retry')), findsOneWidget);
  });

  testWidgets('cached numbers carry the Offline caption', (tester) async {
    answer(const Ok(DashboardSnapshot(demoStats, fromCache: true)));
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text(DashboardScreen.offlineCaption), findsOneWidget);
    expect(find.text('3.1k'), findsOneWidget);
  });

  testWidgets('a failed pull to refresh keeps the numbers, now Offline', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    answer(const Err(NetworkFailure()));

    await tester.fling(find.text('3.1k'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    verify(repository.load).called(2);
    expect(find.text('3.1k'), findsOneWidget);
    expect(find.text(DashboardScreen.offlineCaption), findsOneWidget);
  });

  testWidgets('show details opens the status route', (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('dashboard-show-details')));
    await tester.tap(find.byKey(const Key('dashboard-show-details')));
    await tester.pumpAndSettle();

    expect(find.text('status'), findsOneWidget);
  });

  testWidgets('the cards fit a phone at 1.3 text scale', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('234.1k'), findsOneWidget);
  });
}
