import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_session.dart';
import 'package:parallax_mobile_app/features/auth/data/merchant.dart';

const _merchantJson = {
  'id': 'MC-0002',
  'name': 'Iphone Store',
  'email': 'nadeesha@iphonestore.lk',
};

void main() {
  group('Merchant', () {
    test('parses the mock shape and round trips', () {
      final merchant = Merchant.fromJson(_merchantJson);
      expect(
        merchant,
        const Merchant(
          id: 'MC-0002',
          name: 'Iphone Store',
          email: 'nadeesha@iphonestore.lk',
        ),
      );
      expect(merchant.toJson(), _merchantJson);
    });

    test('a missing or mistyped field throws FormatException', () {
      expect(
        () =>
            Merchant.fromJson(const {'id': 'MC-0002', 'name': 'Iphone Store'}),
        throwsFormatException,
      );
      expect(
        () => Merchant.fromJson({..._merchantJson, 'id': 2}),
        throwsFormatException,
      );
    });
  });

  group('AuthSession', () {
    const json = {'token': 'mock-token', 'merchant': _merchantJson};

    test('parses the login body and round trips', () {
      final session = AuthSession.fromJson(json);
      expect(session.token, 'mock-token');
      expect(session.merchant.name, 'Iphone Store');
      expect(session.toJson(), json);
    });

    test('a missing token or bad merchant throws FormatException', () {
      expect(
        () => AuthSession.fromJson(const {'merchant': _merchantJson}),
        throwsFormatException,
      );
      expect(
        () => AuthSession.fromJson(const {'token': 't', 'merchant': 'x'}),
        throwsFormatException,
      );
      expect(
        () => AuthSession.fromJson(const {
          'token': 't',
          'merchant': {'id': 'MC-0002'},
        }),
        throwsFormatException,
      );
    });
  });
}
