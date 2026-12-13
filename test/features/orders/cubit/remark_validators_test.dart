import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/features/orders/cubit/remark_validators.dart';

void main() {
  test('blank or spaces only asks for a remark', () {
    expect(validateRemark(''), remarkRequiredMessage);
    expect(validateRemark('   \n'), remarkRequiredMessage);
    expect(remarkRequiredMessage, 'Write a remark first.');
  });

  test('1 to 500 characters pass and 501 do not', () {
    expect(validateRemark('a'), isNull);
    expect(validateRemark('a' * 500), isNull);
    expect(validateRemark(' ${'a' * 500} '), isNull);
    expect(validateRemark('a' * 501), remarkTooLongMessage);
  });

  test('length counts an emoji once, as the field counter does', () {
    expect(validateRemark('\u{1F600}' * 500), isNull);
    expect(validateRemark('\u{1F600}' * 501), remarkTooLongMessage);
  });
}
