import 'package:flutter_test/flutter_test.dart';
import 'package:abc_travels/models/app_user.dart';

void main() {
  group('AppUser.initials', () {
    test('two names', () {
      expect(const AppUser(id: 'u1', name: 'Kamal Perera', email: 'a@b.com').initials, 'KP');
    });
    test('single name', () {
      expect(const AppUser(id: 'u1', name: 'kamal', email: 'a@b.com').initials, 'K');
    });
    test('extra spaces and three names use first and last', () {
      expect(const AppUser(id: 'u1', name: '  Nimal  Silva  Fernando ', email: 'a@b.com').initials, 'NF');
    });
  });

  group('AppUser.withPhoto', () {
    test('sets and clears the photo', () {
      const u = AppUser(id: 'u1', name: 'A B', email: 'a@b.com');
      final withPhoto = u.withPhoto('/x/y.jpg');
      expect(withPhoto.photoPath, '/x/y.jpg');
      expect(withPhoto.withPhoto(null).photoPath, isNull);
    });
  });
}
