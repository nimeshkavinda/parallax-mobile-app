import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_stats.dart';

import '../../../helpers/mocks.dart';

void main() {
  group('DashboardStats', () {
    test('parses the mock body', () {
      final json = jsonDecode(demoDashboardBody) as Map<String, Object?>;
      expect(DashboardStats.fromJson(json), demoStats);
    });

    test('parses the example in the Postman collection', () {
      final collection = jsonDecode(
        File('postman/parallax-mock.postman_collection.json')
            .readAsStringSync(),
      ) as Map<String, Object?>;
      final folders = (collection['item']! as List<Object?>)
          .cast<Map<String, Object?>>();
      final dashboard = folders.firstWhere((f) => f['name'] == 'Dashboard');
      final request = (dashboard['item']! as List<Object?>)
          .cast<Map<String, Object?>>()
          .firstWhere((r) => r['name'] == 'Get dashboard statistics');
      final example =
          (request['response']! as List<Object?>).single!
              as Map<String, Object?>;
      final body = jsonDecode(example['body']! as String);
      expect(DashboardStats.fromJson(body as Map<String, Object?>), demoStats);
    });

    test('toJson round-trips through fromJson', () {
      final encoded = jsonEncode(demoStats.toJson());
      final decoded = jsonDecode(encoded) as Map<String, Object?>;
      expect(DashboardStats.fromJson(decoded), demoStats);
    });

    test('rejects a missing field', () {
      expect(
        () => DashboardStats.fromJson({
          'orders': {'count': 1},
          'finance': demoStats.toJson()['finance'],
        }),
        throwsFormatException,
      );
    });

    test('rejects a value that is not a number', () {
      final json = jsonDecode(demoDashboardBody) as Map<String, Object?>;
      (json['orders']! as Map<String, Object?>)['count'] = '3124';
      expect(() => DashboardStats.fromJson(json), throwsFormatException);
    });
  });
}
