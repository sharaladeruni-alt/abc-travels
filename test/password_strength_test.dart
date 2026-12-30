import 'package:flutter_test/flutter_test.dart';
import 'package:abc_travels/utils/password_strength.dart';

void main() {
  test('empty password scores 0', () => expect(PasswordStrength.score(''), 0));
  test('short password is weak', () => expect(PasswordStrength.score('ab1'), 1));
  test('8 chars with letters and numbers is at least fair', () {
    expect(PasswordStrength.score('travel27'), greaterThanOrEqualTo(2));
  });
  test('long mixed password is strong', () {
    expect(PasswordStrength.score('Travel2027Lanka!'), 4);
  });
  test('labels', () {
    expect(PasswordStrength.label(1), 'Weak');
    expect(PasswordStrength.label(4), 'Strong');
    expect(PasswordStrength.label(0), '');
  });
}
