import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/dashboard/cubit/status_statistics_cubit.dart';
import 'package:parallax_mobile_app/features/dashboard/cubit/status_statistics_state.dart';
import 'package:parallax_mobile_app/features/dashboard/data/status_page.dart';

import '../../../helpers/mocks.dart';

final _page1 = StatusStatisticsLoaded(
  items: demoStatusPage1.statuses,
  hasMore: true,
);

final _all = StatusStatisticsLoaded(
  items: [...demoStatusPage1.statuses, ...demoStatusPage2.statuses],
  hasMore: false,
  page: 2,
);

void main() {
  late MockStatusStatisticsRepository repository;

  setUp(() => repository = MockStatusStatisticsRepository());

  void answerPage(int page, Result<StatusPage> result) {
    if (page == 1) {
      when(repository.load).thenAnswer((_) async => result);
    } else {
      when(() => repository.load(page: page)).thenAnswer((_) async => result);
    }
  }

  group('StatusStatisticsCubit', () {
    test('Retry after leaving the screen ignores both actions', () async {
      final cubit = StatusStatisticsCubit(repository);
      await cubit.load();
      await cubit.close();

      await cubit.refresh();
      await cubit.seeMore();

      verify(repository.load).called(1);
      verifyNever(() => repository.load(page: 2));
    });

    test('a late second page cannot overwrite a successful refresh', () async {
      final pending = Completer<Result<StatusPage>>();
      when(() => repository.load(page: 2)).thenAnswer((_) => pending.future);
      final cubit = StatusStatisticsCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      final pagination = cubit.seeMore();
      await cubit.refresh();
      expect(cubit.state, _page1);
      pending.complete(Ok(demoStatusPage2));
      await pagination;
      expect(cubit.state, _page1);
    });

    test('starts loading', () {
      expect(
        StatusStatisticsCubit(repository).state,
        const StatusStatisticsLoading(),
      );
    });

    blocTest<StatusStatisticsCubit, StatusStatisticsState>(
      'load success shows page 1 with the first item open',
      build: () => StatusStatisticsCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [_page1],
      verify: (cubit) {
        final state = cubit.state as StatusStatisticsLoaded;
        expect(state.openIndex, 0);
        expect(state.items, hasLength(6));
      },
    );

    blocTest<StatusStatisticsCubit, StatusStatisticsState>(
      'load failure shows the failure',
      setUp: () => answerPage(1, const Err(ServerFailure())),
      build: () => StatusStatisticsCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [const StatusStatisticsFailed(ServerFailure())],
    );

    blocTest<StatusStatisticsCubit, StatusStatisticsState>(
      'retry after a failure shows loading, then the list',
      build: () => StatusStatisticsCubit(repository),
      seed: () => const StatusStatisticsFailed(NetworkFailure()),
      act: (cubit) => cubit.load(),
      expect: () => [const StatusStatisticsLoading(), _page1],
    );

    blocTest<StatusStatisticsCubit, StatusStatisticsState>(
      'see more appends page 2 and hides itself',
      build: () => StatusStatisticsCubit(repository),
      seed: () => _page1,
      act: (cubit) => cubit.seeMore(),
      expect: () => [_page1.copyWith(loadingMore: true), _all],
      verify: (_) => verify(() => repository.load(page: 2)).called(1),
    );

    blocTest<StatusStatisticsCubit, StatusStatisticsState>(
      'see more failure keeps the six and reports the failure once',
      setUp: () => answerPage(2, const Err(NetworkFailure())),
      build: () => StatusStatisticsCubit(repository),
      seed: () => _page1,
      act: (cubit) async {
        await cubit.seeMore();
        cubit.clearActionFailure();
      },
      expect: () => [
        _page1.copyWith(loadingMore: true),
        _page1.withActionFailure(
          const StatusActionFailure(
            StatusStatisticsAction.seeMore,
            NetworkFailure(),
          ),
        ),
        _page1,
      ],
    );

    blocTest<StatusStatisticsCubit, StatusStatisticsState>(
      'see more does nothing on the last page',
      build: () => StatusStatisticsCubit(repository),
      seed: () => _all,
      act: (cubit) => cubit.seeMore(),
      expect: () => <StatusStatisticsState>[],
    );

    blocTest<StatusStatisticsCubit, StatusStatisticsState>(
      'refresh keeps the items until page 1 returns, then resets to it',
      build: () => StatusStatisticsCubit(repository),
      seed: () => _all,
      act: (cubit) => cubit.refresh(),
      expect: () => [_all.copyWith(refreshing: true), _page1],
    );

    blocTest<StatusStatisticsCubit, StatusStatisticsState>(
      'refresh failure keeps the items and reports the failure',
      setUp: () => answerPage(1, const Err(ServerFailure())),
      build: () => StatusStatisticsCubit(repository),
      seed: () => _all,
      act: (cubit) => cubit.refresh(),
      expect: () => [
        _all.copyWith(refreshing: true),
        _all.withActionFailure(
          const StatusActionFailure(
            StatusStatisticsAction.refresh,
            ServerFailure(),
          ),
        ),
      ],
    );

    blocTest<StatusStatisticsCubit, StatusStatisticsState>(
      'refresh after a failed first load runs a full load',
      build: () => StatusStatisticsCubit(repository),
      seed: () => const StatusStatisticsFailed(ServerFailure()),
      act: (cubit) => cubit.refresh(),
      expect: () => [const StatusStatisticsLoading(), _page1],
    );

    blocTest<StatusStatisticsCubit, StatusStatisticsState>(
      'opening another item closes the first; tapping it again closes it',
      build: () => StatusStatisticsCubit(repository),
      seed: () => _page1,
      act: (cubit) => cubit
        ..open(1)
        ..open(1),
      expect: () => [_page1.withOpenIndex(1), _page1.withOpenIndex(null)],
    );
  });
}
