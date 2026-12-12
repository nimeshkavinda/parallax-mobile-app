import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:parallax_mobile_app/features/dashboard/cubit/dashboard_state.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_snapshot.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_stats.dart';

import '../../../helpers/mocks.dart';

const _fresh = Ok<DashboardSnapshot>(
  DashboardSnapshot(demoStats, fromCache: false),
);

const _cached = Ok<DashboardSnapshot>(
  DashboardSnapshot(demoStats, fromCache: true),
);

const _newer = DashboardStats(
  ordersCount: 3200,
  deliveryCharge: 4900,
  invoiceValue: 240000,
  pendingInvoice: 120000,
  paidInvoiceValue: 680000,
  approvedInvoice: 102000,
);

void main() {
  late MockDashboardRepository repository;

  setUp(() => repository = MockDashboardRepository());

  void answer(Result<DashboardSnapshot> result) =>
      when(repository.load).thenAnswer((_) async => result);

  group('DashboardCubit', () {
    test('starts loading', () {
      expect(DashboardCubit(repository).state, const DashboardLoading());
    });

    blocTest<DashboardCubit, DashboardState>(
      'load success shows the numbers online',
      build: () => DashboardCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [const DashboardLoaded(demoStats)],
    );

    blocTest<DashboardCubit, DashboardState>(
      'load failure with a cache shows the cached numbers offline',
      setUp: () => answer(_cached),
      build: () => DashboardCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [const DashboardLoaded(demoStats, offline: true)],
    );

    blocTest<DashboardCubit, DashboardState>(
      'load failure without a cache shows the failure',
      setUp: () => answer(const Err(NetworkFailure())),
      build: () => DashboardCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [const DashboardFailed(NetworkFailure())],
    );

    blocTest<DashboardCubit, DashboardState>(
      'retry after a failure shows loading, then the numbers',
      build: () => DashboardCubit(repository),
      seed: () => const DashboardFailed(NetworkFailure()),
      act: (cubit) => cubit.load(),
      expect: () => [
        const DashboardLoading(),
        const DashboardLoaded(demoStats),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'refresh keeps the numbers while it runs, then shows the new ones',
      setUp: () =>
          answer(const Ok(DashboardSnapshot(_newer, fromCache: false))),
      build: () => DashboardCubit(repository),
      seed: () => const DashboardLoaded(demoStats),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        const DashboardLoaded(demoStats, refreshing: true),
        const DashboardLoaded(_newer),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'refresh success clears the offline caption',
      setUp: () => answer(_fresh),
      build: () => DashboardCubit(repository),
      seed: () => const DashboardLoaded(demoStats, offline: true),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        const DashboardLoaded(demoStats, offline: true, refreshing: true),
        const DashboardLoaded(demoStats),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'failed refresh with no cache keeps the numbers and marks them offline',
      setUp: () => answer(const Err(ServerFailure())),
      build: () => DashboardCubit(repository),
      seed: () => const DashboardLoaded(_newer),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        const DashboardLoaded(_newer, refreshing: true),
        const DashboardLoaded(_newer, offline: true),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'failed refresh with a cache shows the cached numbers offline',
      setUp: () => answer(_cached),
      build: () => DashboardCubit(repository),
      seed: () => const DashboardLoaded(demoStats),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        const DashboardLoaded(demoStats, refreshing: true),
        const DashboardLoaded(demoStats, offline: true),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'refresh after a failure loads from scratch',
      build: () => DashboardCubit(repository),
      seed: () => const DashboardFailed(NetworkFailure()),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        const DashboardLoading(),
        const DashboardLoaded(demoStats),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'refresh during the first load does nothing',
      build: () => DashboardCubit(repository),
      act: (cubit) => cubit.refresh(),
      expect: () => <DashboardState>[],
      verify: (_) => verifyNever(repository.load),
    );

    test('a second refresh while one runs is ignored', () async {
      final pending = Completer<Result<DashboardSnapshot>>();
      when(repository.load).thenAnswer((_) => pending.future);
      final cubit = DashboardCubit(repository);
      addTearDown(cubit.close);
      cubit.emit(const DashboardLoaded(demoStats));

      final first = cubit.refresh();
      await cubit.refresh();
      pending.complete(_fresh);
      await first;

      verify(repository.load).called(1);
      expect(cubit.state, const DashboardLoaded(demoStats));
    });

    test('a load that finishes after close emits nothing', () async {
      final pending = Completer<Result<DashboardSnapshot>>();
      when(repository.load).thenAnswer((_) => pending.future);
      final cubit = DashboardCubit(repository);

      final load = cubit.load();
      await cubit.close();
      pending.complete(_fresh);

      await expectLater(load, completes);
    });
  });
}
