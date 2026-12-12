import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/features/dashboard/data/status_page.dart';
import 'package:parallax_mobile_app/features/dashboard/data/status_stat.dart';

import '../../../helpers/mocks.dart';

void main() {
  group('StatusStat', () {
    test('parses one status entry as given', () {
      final stat = StatusStat.fromJson(const {
        'status': 'Pickup Rider Assigned',
        'orders': 76,
        'deliveryCharge': 50371.5,
        'ratio': 67,
      });

      expect(stat, demoStatusPage1.statuses.first);
    });

    for (final ratio in [0, 100]) {
      test('accepts a ratio of $ratio%', () {
        final json = demoStatusPage1.statuses.first.toJson()..['ratio'] = ratio;
        expect(StatusStat.fromJson(json).ratio, ratio);
      });
    }

    for (final ratio in [-1, 101]) {
      test('rejects a ratio of $ratio%', () {
        final json = demoStatusPage1.statuses.first.toJson()..['ratio'] = ratio;
        expect(() => StatusStat.fromJson(json), throwsFormatException);
      });
    }

    test('round-trips through toJson', () {
      for (final stat in demoStatusPage2.statuses) {
        expect(StatusStat.fromJson(stat.toJson()), stat);
      }
    });

    test('a missing or mistyped field is a FormatException', () {
      expect(
        () => StatusStat.fromJson(const {'status': 'Draft', 'orders': 2}),
        throwsFormatException,
      );
      expect(
        () => StatusStat.fromJson(const {
          'status': 'Draft',
          'orders': '2',
          'deliveryCharge': 1,
          'ratio': 1,
        }),
        throwsFormatException,
      );
    });
  });

  group('StatusPage', () {
    test('parses a decoded page body', () {
      final body = jsonEncode(demoStatusPage1.toJson());
      final page = StatusPage.fromJson(
        jsonDecode(body) as Map<String, Object?>,
      );

      expect(page, demoStatusPage1);
    });

    test('parses both examples in the Postman collection', () {
      final collection = jsonDecode(
        File('postman/parallax-mock.postman_collection.json')
            .readAsStringSync(),
      ) as Map<String, Object?>;
      final dashboard = (collection['item']! as List<Object?>)
          .cast<Map<String, Object?>>()
          .firstWhere((f) => f['name'] == 'Dashboard');
      final request = (dashboard['item']! as List<Object?>)
          .cast<Map<String, Object?>>()
          .firstWhere((r) => r['name'] == 'Get status statistics');
      final pages = [
        for (final example
            in (request['response']! as List<Object?>)
                .cast<Map<String, Object?>>())
          StatusPage.fromJson(
            jsonDecode(example['body']! as String) as Map<String, Object?>,
          ),
      ];

      expect(pages, [demoStatusPage1, demoStatusPage2]);
    });

    test('a body without hasMore or with a bad entry is a FormatException', () {
      expect(
        () => StatusPage.fromJson(const {'statuses': []}),
        throwsFormatException,
      );
      expect(
        () => StatusPage.fromJson(const {
          'statuses': [1],
          'hasMore': false,
        }),
        throwsFormatException,
      );
    });
  });
}
