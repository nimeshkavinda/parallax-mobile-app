import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result/result.dart';
import '../data/export_repository.dart';
import '../data/order.dart';
import 'export_state.dart';

/// Coordinates downloads and opening the saved workbook for one list.
class ExportCubit extends Cubit<ExportState> {
  /// Uses the same status as the list route.
  ExportCubit(this._repository, {this._status}) : super(const ExportIdle());

  final ExportRepository _repository;
  final String? _status;

  /// Saves a snapshot of the displayed rows, including on Retry.
  Future<void> save(List<Order> orders) async {
    if (isClosed || orders.isEmpty || state is ExportSaving) return;
    emit(const ExportSaving());
    final result = await _repository.save(
      List.unmodifiable(orders),
      status: _status,
    );
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => ExportSaved(value),
      Err(:final failure) => ExportFailure(failure),
    });
  }

  /// Hands the saved file to the default spreadsheet app.
  Future<void> open() async {
    final saved = state;
    if (isClosed || saved is! ExportSaved) return;
    final result = await _repository.open(saved.file.uri);
    if (isClosed || !identical(state, saved)) return;
    if (result case Err(:final failure)) emit(ExportFailure(failure));
  }
}
