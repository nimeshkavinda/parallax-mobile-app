import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/config/app_config.dart';
import 'package:parallax_mobile_app/core/config/config_error_app.dart';
import 'package:parallax_mobile_app/core/config/config_result.dart';

void main() {
  group('parseConfig', () {
    test('returns ConfigLoaded when both keys have values', () {
      expect(
        parseConfig(baseUrl: ' https://mock.test ', brandName: 'Demo Courier'),
        const ConfigLoaded(
          AppConfig(
            mockBaseUrl: 'https://mock.test',
            merchantBrandName: 'Demo Courier',
          ),
        ),
      );
    });

    test('rejects a mock URL without a scheme or host', () {
      for (final url in ['mock.test', 'https://', '://']) {
        expect(
          parseConfig(baseUrl: url, brandName: 'Demo Courier'),
          const ConfigMissing(['MOCK_BASE_URL']),
        );
      }
    });

    test('lists every empty or blank key', () {
      expect(
        parseConfig(baseUrl: '', brandName: '  '),
        const ConfigMissing(['MOCK_BASE_URL', 'MERCHANT_BRAND_NAME']),
      );
    });

    test('lists only the empty key', () {
      expect(
        parseConfig(baseUrl: 'https://mock.test', brandName: ''),
        const ConfigMissing(['MERCHANT_BRAND_NAME']),
      );
    });
  });

  testWidgets('ConfigErrorApp names the missing keys and the run command', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ConfigErrorApp(missingKeys: ['MOCK_BASE_URL']),
    );

    expect(find.textContaining('MOCK_BASE_URL'), findsOneWidget);
    expect(
      find.text('flutter run --dart-define-from-file=config/dev.json'),
      findsOneWidget,
    );
  });
}
