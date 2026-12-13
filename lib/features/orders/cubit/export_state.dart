import 'package:equatable/equatable.dart';

import '../../../core/errors/app_failure.dart';
import '../data/export_repository.dart';

/// The current download on one order list.
sealed class ExportState extends Equatable {
  /// Creates a download state.
  const ExportState();

  @override
  List<Object> get props => [];
}

/// The merchant can start a download.
final class ExportIdle extends ExportState {
  /// Creates the initial state.
  const ExportIdle();
}

/// The workbook is being created or written.
final class ExportSaving extends ExportState {
  /// Creates the progress state.
  const ExportSaving();
}

/// Downloads has published a workbook.
final class ExportSaved extends ExportState {
  /// Records the file for Open.
  const ExportSaved(this.file);

  /// The file Android saved.
  final SavedExport file;

  @override
  List<Object> get props => [file];
}

/// The workbook could not be saved or opened.
final class ExportFailure extends ExportState {
  /// Captures the reason for the snackbar.
  const ExportFailure(this.failure);

  /// The failure reported by the repository.
  final AppFailure failure;

  @override
  List<Object> get props => [failure];
}
