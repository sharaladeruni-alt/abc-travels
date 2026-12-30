/// A tourist destination / attraction (OOP model class).
class Destination {
  final int id;
  final String name;
  final String location;
  final String category; // e.g. Beach, Culture, Nature, Adventure
  final String description;
  final double pricePerDay; // approximate budget in USD
  final double rating;
  final String imageUrl;
  final bool isFavourite;

  /// Map position (optional: destinations without it are simply not shown
  /// on the map).
  final double? latitude;
  final double? longitude;

  const Destination({
    required this.id,
    required this.name,
    required this.location,
    required this.category,
    required this.description,
    required this.pricePerDay,
    required this.rating,
    required this.imageUrl,
    this.isFavourite = false,
    this.latitude,
    this.longitude,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  /// Returns a copy with changed fields (models are immutable).
  Destination copyWith({bool? isFavourite, double? latitude, double? longitude}) =>
      Destination(
        id: id,
        name: name,
        location: location,
        category: category,
        description: description,
        pricePerDay: pricePerDay,
        rating: rating,
        imageUrl: imageUrl,
        isFavourite: isFavourite ?? this.isFavourite,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'location': location,
        'category': category,
        'description': description,
        'price_per_day': pricePerDay,
        'rating': rating,
        'image_url': imageUrl,
        'is_favourite': isFavourite ? 1 : 0,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory Destination.fromMap(Map<String, Object?> m) => Destination(
        id: m['id'] as int,
        name: m['name'] as String,
        location: m['location'] as String,
        category: m['category'] as String,
        description: m['description'] as String,
        pricePerDay: (m['price_per_day'] as num).toDouble(),
        rating: (m['rating'] as num).toDouble(),
        imageUrl: m['image_url'] as String,
        isFavourite: (m['is_favourite'] as int) == 1,
        latitude: (m['latitude'] as num?)?.toDouble(),
        longitude: (m['longitude'] as num?)?.toDouble(),
      );
}
