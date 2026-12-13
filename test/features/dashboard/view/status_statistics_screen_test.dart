import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/app/app_routes.dart';
import 'package:parallax_mobile_app/app/theme/app_theme.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/core/widgets/powered_by_footer.dart';
import 'package:parallax_mobile_app/features/dashboard/cubit/status_statistics_cubit.dart';
import 'package:parallax_mobile_app/features/dashboard/data/status_page.dart';
import 'package:parallax_mobile_app/features/dashboard/view/ratio_ring.dart';
import 'package:parallax_mobile_app/features/dashboard/view/status_accordion_item.dart';
import 'package:parallax_mobile_app/features/dashboard/view/status_statistics_screen.dart';
import 'package:parallax_mobile_app/features/dashboard/view/status_statistics_skeleton.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/skeleton.dart';

void main() {
  late MockStatusStatisticsRepository repository;

  setUp(() => repository = MockStatusStatisticsRepository());

  /// Pumps the screen at `/dashboard/status` over a stand-in Dashboard,
  /// with a fresh Cubit that starts loading.
  Future<void> pumpScreen(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.dashboardStatus,
      routes: [
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (_, _) => const Text('dashboard body'),
          routes: [
            GoRoute(
              path: 'status',
              builder: (_, _) => BlocProvider(
                create: (_) => StatusStatisticsCubit(repository)..load(),
                child: const StatusStatisticsScreen(),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: buildAppTheme(),
        routerConfig: router,
        builder: (_, child) => Scaffold(body: child),
      ),
    );
  }

  Finder item(int index) => find.byKey(Key('status-item-$index'));

  Finder inItem(int index, String text) =>
      find.descendant(of: item(index), matching: find.text(text));

  testWidgets('opens on Pickup Rider Assigned with 76, 50371.50 and 67%', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text(StatusStatisticsScreen.title), findsOneWidget);
    expect(find.byType(StatusAccordionItem), findsNWidgets(6));
    expect(inItem(0, 'Pickup Rider Assigned'), findsOneWidget);
    expect(inItem(0, StatusAccordionItem.ordersLabel), findsOneWidget);
    expect(inItem(0, '76'), findsOneWidget);
    expect(inItem(0, StatusAccordionItem.chargeLabel), findsOneWidget);
    expect(inItem(0, '50371.50'), findsOneWidget);
    expect(inItem(0, 'Ratio : 67%'), findsOneWidget);
    expect(
      find.descendant(of: item(0), matching: find.byType(RatioRing)),
      findsOneWidget,
    );
    // Only the first item is open.
    expect(find.byType(RatioRing), findsOneWidget);
    for (final name in [
      'Picked Up',
      'Confirmed',
      'Cancelled',
      'Delivered',
      'Partially Delivered',
    ]) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    expect(find.byKey(const Key('status-see-more')), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(PoweredByFooter), 200);
    expect(find.byType(PoweredByFooter), findsOneWidget);
  });

  testWidgets('opening the second item closes the first', (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(item(1));
    await tester.pumpAndSettle();

    expect(inItem(0, '76'), findsNothing);
    expect(inItem(1, '14'), findsOneWidget);
    expect(inItem(1, '9278.00'), findsOneWidget);
    expect(inItem(1, 'Ratio : 12%'), findsOneWidget);
    expect(find.byType(RatioRing), findsOneWidget);
  });

  testWidgets('see more appends the last three statuses and hides itself', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('status-see-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('status-see-more')));
    await tester.pumpAndSettle();

    expect(find.byType(StatusAccordionItem), findsNWidgets(9));
    for (final name in ['Draft', 'Rescheduled', 'Failed To Deliver']) {
      expect(find.text(name, skipOffstage: false), findsOneWidget);
    }
    expect(
      find.byKey(const Key('status-see-more'), skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('a failed see more keeps the six and offers Retry', (
    tester,
  ) async {
    when(() => repository.load(page: 2))
        .thenAnswer((_) async => const Err(NetworkFailure()));
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('status-see-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('status-see-more')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(find.byType(StatusAccordionItem), findsNWidgets(6));
    expect(
      find.text("Can't reach the server. Check your connection and try again."),
      findsOneWidget,
    );
    when(() => repository.load(page: 2))
        .thenAnswer((_) async => const Ok(demoStatusPage2));
    await tester.tap(find.widgetWithText(SnackBarAction, 'Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(StatusAccordionItem), findsNWidgets(9));
  });

  Future<void> failRefresh(WidgetTester tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    when(repository.load).thenAnswer((_) async => const Err(ServerFailure()));

    await tester.fling(item(0), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.byType(StatusAccordionItem), findsNWidgets(6));
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text("Can't load status statistics."),
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(SnackBarAction, 'Retry'), findsOneWidget);
  }

  testWidgets('back dismisses the failed refresh snackbar', (tester) async {
    await failRefresh(tester);

    await tester.tap(find.byKey(const Key('back-header-back')));
    await tester.pumpAndSettle();

    expect(find.text('dashboard body'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a successful pull to refresh clears the prior error', (
    tester,
  ) async {
    await failRefresh(tester);
    when(repository.load).thenAnswer((_) async => const Ok(demoStatusPage2));

    await tester.fling(item(0), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(inItem(0, 'Draft'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('the first load shows the skeleton', (tester) async {
    final pending = Completer<Result<StatusPage>>();
    when(repository.load).thenAnswer((_) => pending.future);
    await pumpScreen(tester);
    await tester.pump();

    expect(find.byType(StatusStatisticsSkeleton), findsOneWidget);
    expectVisibleSkeleton(tester);
    expect(find.byType(StatusAccordionItem), findsNothing);

    pending.complete(const Ok(demoStatusPage1));
    await tester.pumpAndSettle();

    expect(find.byType(StatusStatisticsSkeleton), findsNothing);
    expect(find.byType(StatusAccordionItem), findsNWidgets(6));
  });

  testWidgets('a load error shows the copy and Retry reloads', (tester) async {
    when(repository.load).thenAnswer((_) async => const Err(ServerFailure()));
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.text("Can't load status statistics."), findsOneWidget);
    expect(find.byType(StatusAccordionItem), findsNothing);

    when(repository.load).thenAnswer((_) async => const Ok(demoStatusPage1));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text("Can't load status statistics."), findsNothing);
    expect(find.byType(StatusAccordionItem), findsNWidgets(6));
  });

  testWidgets('with reduced motion the ring is drawn without animation', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(
      tester.widget<PieChart>(find.byType(PieChart)).duration,
      Duration.zero,
    );
  });

  testWidgets('with motion allowed the ring animates', (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(
      tester.widget<PieChart>(find.byType(PieChart)).duration,
      RatioRing.animation,
    );
  });

  testWidgets('the back chevron returns to the Dashboard', (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('back-header-back')));
    await tester.pumpAndSettle();

    expect(find.text('dashboard body'), findsOneWidget);
    expect(find.byType(StatusStatisticsScreen), findsNothing);
  });

  testWidgets('the open item fits a phone at 1.3 text scale', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(inItem(0, '50371.50'), findsOneWidget);
  });
}
