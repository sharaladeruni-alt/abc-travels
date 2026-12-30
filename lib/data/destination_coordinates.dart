import '../models/destination.dart';

/// Map coordinates [latitude, longitude] for each destination, keyed by the
/// destination's id. Add a line here for every new destination you create.
/// (Find coordinates by right-clicking a place in Google Maps or on
/// openstreetmap.org and copying the numbers.)
const Map<int, List<double>> destinationCoordinates = {
  1: [7.9570, 80.7603], // Sigiriya Rock Fortress
  2: [6.8774, 81.0607], // Ella / Nine Arches Bridge
  3: [6.0280, 80.2170], // Galle Fort
  4: [6.3725, 81.5185], // Yala National Park
  5: [5.9483, 80.4716], // Mirissa Beach
  6: [7.2936, 80.6413], // Temple of the Tooth, Kandy
  7: [6.8403, 81.8357], // Arugam Bay
  8: [6.9497, 80.7891], // Nuwara Eliya
  9: [8.3114, 80.4037], // Anuradhapura
  10: [7.9403, 81.0188], // Polonnaruwa
  11: [6.8017, 80.8056], // Horton Plains / World's End
  12: [7.9228, 81.5614], // Pasikudah Beach
  13: [6.8096, 80.4994], // Adam's Peak
  14: [8.6957, 81.1875], // Nilaveli Beach
};

/// Fills in coordinates from [destinationCoordinates] when the destination
/// does not already carry its own.
Destination withCoordinates(Destination d) {
  if (d.hasCoordinates) return d;
  final c = destinationCoordinates[d.id];
  return c == null ? d : d.copyWith(latitude: c[0], longitude: c[1]);
}
