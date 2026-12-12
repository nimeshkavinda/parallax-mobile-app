import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/features/dashboard/view/compact_number.dart';

void main() {
  group('compactNumber', () {
    test('keeps values below 1,000 whole', () {
      expect(compactNumber(0), '0');
      expect(compactNumber(76), '76');
      expect(compactNumber(999), '999');
      expect(compactNumber(12.4), '12');
    });

    test('shows thousands with one decimal and a k', () {
      expect(compactNumber(1000), '1.0k');
      expect(compactNumber(3124), '3.1k');
      expect(compactNumber(4812.5), '4.8k');
      expect(compactNumber(234112.75), '234.1k');
      expect(compactNumber(122318.0), '122.3k');
      expect(compactNumber(678742.25), '678.7k');
      expect(compactNumber(101095.5), '101.1k');
    });

    test('carries over at the unit boundaries', () {
      expect(compactNumber(999.6), '1.0k');
      expect(compactNumber(999950), '1.0M');
      expect(compactNumber(1250000), '1.3M');
    });

    test('keeps the sign of a negative value', () {
      expect(compactNumber(-4812.5), '-4.8k');
    });
  });
}
