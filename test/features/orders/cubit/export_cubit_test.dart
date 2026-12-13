import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/orders/cubit/export_cubit.dart';
import 'package:parallax_mobile_app/features/orders/cubit/export_state.dart';
import 'package:parallax_mobile_app/features/orders/data/export_repository.dart';
import 'package:parallax_mobile_app/features/orders/data/order.dart';

class _Repository extends Mock implements ExportRepository {}

void main() {
  const rows = [Order(id: '0001', status: 'Cancelled')];
  const file = (
    name: 'cancelled-orders.xlsx',
    uri: 'content://media/external/downloads/99',
  );
  late _Repository repository;
  setUp(() => repository = _Repository());

  blocTest<ExportCubit, ExportState>(
    'saves once on repeated taps, then opens the saved URI',
    build: () {
      when(() => repository.save(rows, status: 'Cancelled'))
          .thenAnswer((_) async => const Ok(file));
      when(() => repository.open(file.uri))
          .thenAnswer((_) async => const Ok(null));
      return ExportCubit(repository, status: 'Cancelled');
    },
    act: (cubit) async {
      await Future.wait([cubit.save(rows), cubit.save(rows)]);
      await cubit.open();
    },
    expect: () => const [ExportSaving(), ExportSaved(file)],
    verify: (_) {
      verify(() => repository.save(rows, status: 'Cancelled')).called(1);
      verify(() => repository.open(file.uri)).called(1);
    },
  );

  blocTest<ExportCubit, ExportState>(
    'save failure allows retry',
    build: () {
      when(() => repository.save(rows))
          .thenAnswer((_) async => const Err(StorageFailure()));
      return ExportCubit(repository);
    },
    act: (cubit) async {
      await cubit.save(rows);
      when(() => repository.save(rows)).thenAnswer((_) async => const Ok(file));
      await cubit.save(rows);
    },
    expect: () => const [
      ExportSaving(),
      ExportFailure(StorageFailure()),
      ExportSaving(),
      ExportSaved(file),
    ],
  );

  blocTest<ExportCubit, ExportState>(
    'empty list does not write',
    build: () => ExportCubit(repository),
    act: (cubit) => cubit.save([]),
    expect: () => const <ExportState>[],
    verify: (_) => verifyZeroInteractions(repository),
  );

  test('closing the route during a save ignores completion', () async {
    final pending = Completer<Result<SavedExport>>();
    when(() => repository.save(rows)).thenAnswer((_) => pending.future);
    final cubit = ExportCubit(repository);
    final saving = cubit.save(rows);
    await cubit.close();
    pending.complete(const Ok(file));
    await saving;
    expect(cubit.state, const ExportSaving());
  });
}
