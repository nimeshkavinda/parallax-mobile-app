import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/features/auth/cubit/login_validators.dart';

void main() {
  group('validateEmail', () {
    test('empty or blank asks for an email', () {
      expect(validateEmail(''), 'Enter your email.');
      expect(validateEmail('   '), 'Enter your email.');
    });

    test('malformed asks for a valid email', () {
      for (final bad in [
        'nadeesha@',
        'nadeesha',
        '@store.lk',
        'a b@c.lk',
        'a@b',
      ]) {
        expect(validateEmail(bad), 'Enter a valid email.', reason: bad);
      }
    });

    test('well formed passes, ignoring outer spaces', () {
      expect(validateEmail('nadeesha@iphonestore.lk'), isNull);
      expect(validateEmail(' nadeesha@iphonestore.lk '), isNull);
    });
  });

  group('validatePassword', () {
    test('empty asks for a password', () {
      expect(validatePassword(''), 'Enter your password.');
    });

    test('any non-empty value passes', () {
      expect(validatePassword('secret'), isNull);
      expect(validatePassword(' '), isNull);
    });
  });
}
