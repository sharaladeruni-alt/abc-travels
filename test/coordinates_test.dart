import 'package:flutter_test/flutter_test.dart';
import 'package:abc_travels/data/destination_coordinates.dart';
import 'package:abc_travels/models/destination.dart';

Destination _d(int id, {double? lat, double? lng}) => Destination(
      id: id,
      name: 'X',
      location: 'Y',
      category: 'Culture',
      description: 'Z',
      pricePerDay: 10,
      rating: 4,
      imageUrl: 'a.jpg',
      latitude: lat,
      longitude: lng,
    );

void main() {
  test('all coordinates are inside Sri Lanka', () {
    destinationCoordinates.forEach((id, c) {
      expect(c[0], inInclusiveRange(5.8, 9.9), reason: 'latitude of $id');
      expect(c[1], inInclusiveRange(79.5, 82.0), reason: 'longitude of $id');
    });
  });

  test('withCoordinates fills in missing coordinates by id', () {
    final d = withCoordinates(_d(1));
    expect(d.hasCoordinates, isTrue);
    expect(d.latitude, 7.9570);
  });

  test('withCoordinates keeps coordinates a destination already has', () {
    final d = withCoordinates(_d(1, lat: 1.0, lng: 2.0));
    expect(d.latitude, 1.0);
  });

  test('unknown id stays without coordinates', () {
    expect(withCoordinates(_d(999)).hasCoordinates, isFalse);
  });
}
