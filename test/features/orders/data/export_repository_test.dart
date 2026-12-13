import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/orders/data/export_repository.dart';
import 'package:parallax_mobile_app/features/orders/data/order.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('orders/downloads');
  const repository = ExportRepository();
  const orders = [
    Order(id: '009', status: 'Pickup Rider Assigned'),
    Order(id: '001', status: 'Delivered'),
  ];
  const uri = 'content://media/external/downloads/45';
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('Downloads receives text IDs and statuses in displayed order', () async {
    late MethodCall sent;
    messenger.setMockMethodCallHandler(channel, (call) async {
      sent = call;
      return {'name': 'all-orders (1).xlsx', 'uri': uri};
    });
    expect(
      await repository.save(orders),
      const Ok((name: 'all-orders (1).xlsx', uri: uri)),
    );
    expect(sent.method, 'save');
    final workbook = switch (sent.arguments) {
      {'name': 'all-orders.xlsx', 'bytes': Uint8List bytes} =>
        Excel.decodeBytes(bytes),
      _ => fail('Expected all-orders.xlsx and workbook bytes'),
    };
    final rows = workbook.tables.values.single.rows;
    expect(rows.map((row) => row.map((cell) => cell!.value.toString())), [
      ['Order ID', 'Status'],
      ['009', 'Pickup Rider Assigned'],
      ['001', 'Delivered'],
    ]);
    expect(rows[1][0]!.value, isA<TextCellValue>());
    expect(await repository.open(uri), isA<Ok<void>>());
    expect(sent.method, 'open');
    expect(sent.arguments, uri);
  });

  test(
    'hyphenates the filter and maps denied saves and unavailable viewers',
    () async {
      late Object? name;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'save') name = call.arguments['name'];
        throw PlatformException(code: 'denied');
      });
      expect(
        await repository.save([orders.first], status: orders.first.status),
        const Err<SavedExport>(StorageFailure()),
      );
      expect(name, 'pickup-rider-assigned-orders.xlsx');
      expect(
        await repository.open(uri),
        const Err<void>(MissingViewerFailure()),
      );
    },
  );
}
