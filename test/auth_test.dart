import 'package:flutter_test/flutter_test.dart';
import 'package:abc_travels/utils/validators.dart';

void main() {
  group('Validators (auth)', () {
    test('email rejects invalid', () => expect(Validators.email('abc'), isNotNull));
    test('email accepts valid', () => expect(Validators.email('a@b.com'), isNull));
    test('password too short', () => expect(Validators.newPassword('abc123'), isNotNull));
    test('password needs a number', () => expect(Validators.newPassword('abcdefgh'), isNotNull));
    test('password accepts strong', () => expect(Validators.newPassword('travel2027'), isNull));
    test('confirm mismatch', () => expect(Validators.confirmPassword('x', 'y'), isNotNull));
    test('confirm match', () => expect(Validators.confirmPassword('x', 'x'), isNull));
  });
}
