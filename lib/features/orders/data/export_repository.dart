import 'dart:isolate';

import 'package:excel/excel.dart';
import 'package:flutter/services.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/result/result.dart';
import 'order.dart';

/// The name shown in Downloads and the URI Android assigned to that file.
typedef SavedExport = ({String name, String uri});

/// Builds a workbook locally and hands it to Android Downloads.
class ExportRepository {
  /// Creates a stateless export repository.
  const ExportRepository();

  static const _downloads = MethodChannel('orders/downloads');

  /// Saves the visible rows in their current order.
  Future<Result<SavedExport>> save(List<Order> orders, {String? status}) async {
    try {
      final slug = (status ?? 'all').trim().toLowerCase().replaceAll(
        RegExp('[^a-z0-9]+'),
        '-',
      );
      final bytes = await Isolate.run(() => _encode(orders));
      final file = await _downloads.invokeMethod<Object?>('save', {
        'name': '$slug-orders.xlsx',
        'bytes': bytes,
      });
      if (file case {'name': String name, 'uri': String uri}
          when name.isNotEmpty && uri.startsWith('content://media/')) {
        return Ok((name: name, uri: uri));
      }
      return const Err(StorageFailure());
    } catch (_) {
      return const Err(StorageFailure());
    }
  }

  /// Opens the exact download even when Android renamed a duplicate.
  Future<Result<void>> open(String uri) async {
    try {
      await _downloads.invokeMethod<void>('open', uri);
      return const Ok(null);
    } catch (_) {
      return const Err(MissingViewerFailure());
    }
  }
}

Uint8List _encode(List<Order> orders) {
  final workbook = Excel.createExcel();
  final sheet = workbook[workbook.getDefaultSheet()!];
  sheet.appendRow([TextCellValue('Order ID'), TextCellValue('Status')]);
  for (final order in orders) {
    sheet.appendRow([TextCellValue(order.id), TextCellValue(order.status)]);
  }
  return Uint8List.fromList(workbook.encode()!);
}
