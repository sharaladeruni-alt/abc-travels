import 'package:flutter_test/flutter_test.dart';
import 'package:abc_travels/utils/validators.dart';

void main() {
  group('Validators.tripTitle', () {
    test('rejects empty', () => expect(Validators.tripTitle(''), isNotNull));
    test('rejects too short', () => expect(Validators.tripTitle('ab'), isNotNull));
    test('accepts valid', () => expect(Validators.tripTitle('Kandy weekend'), isNull));
  });

  group('Validators.dateRange', () {
    test('rejects missing dates', () => expect(Validators.dateRange(null, null), isNotNull));
    test('rejects end before start', () {
      expect(Validators.dateRange(DateTime(2027, 1, 10), DateTime(2027, 1, 5)), isNotNull);
    });
    test('accepts valid range', () {
      expect(Validators.dateRange(DateTime(2027, 1, 5), DateTime(2027, 1, 10)), isNull);
    });
  });
}
