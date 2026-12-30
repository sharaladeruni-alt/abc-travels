import '../models/destination.dart';

/// Initial destination data, inserted into SQLite on first launch.
/// After that the app works fully offline from the local database.
String _img(String seed) => 'https://picsum.photos/seed/$seed/800/500';

final List<Destination> seedDestinations = [
  Destination(
    id: 1,
    name: 'Sigiriya Rock Fortress',
    location: 'Matale',
    category: 'Culture',
    description:
        'A 5th-century rock citadel rising 200 m above the jungle, famous for its frescoes, mirror wall and water gardens. A UNESCO World Heritage Site.',
    pricePerDay: 60,
    rating: 4.8,
    imageUrl: 'assets/images/sigiriya.jpg',
  ),
  Destination(
    id: 2,
    name: 'Ella & Nine Arches Bridge',
    location: 'Badulla',
    category: 'Nature',
    description:
        'A relaxed hill village with tea plantations, Little Adam\'s Peak, waterfalls and the iconic Nine Arches railway bridge.',
    pricePerDay: 40,
    rating: 4.7,
    imageUrl: 'assets/images/ella.jpg',
  ),
  Destination(
    id: 3,
    name: 'Galle Fort',
    location: 'Galle',
    category: 'Culture',
    description:
        'A Dutch-era fortified old town on the southern coast with cafes, boutiques, ramparts and a historic lighthouse.',
    pricePerDay: 55,
    rating: 4.6,
    imageUrl: 'assets/images/galle.jpg',
  ),
  Destination(
    id: 4,
    name: 'Yala National Park',
    location: 'Hambantota',
    category: 'Adventure',
    description:
        'Sri Lanka\'s most visited wildlife park, known for leopards, elephants, sloth bears and diverse birdlife. Jeep safaris available.',
    pricePerDay: 90,
    rating: 4.5,
    imageUrl: 'assets/images/yala.jpg',
  ),
  Destination(
    id: 5,
    name: 'Mirissa Beach',
    location: 'Matara',
    category: 'Beach',
    description:
        'A crescent beach popular for sunsets, surfing and seasonal whale and dolphin watching tours.',
    pricePerDay: 50,
    rating: 4.4,
    imageUrl: 'assets/images/mirissa.jpg',
  ),
  Destination(
    id: 6,
    name: 'Temple of the Tooth',
    location: 'Kandy',
    category: 'Culture',
    description:
        'Sacred Buddhist temple housing the relic of the tooth of the Buddha, beside Kandy Lake in the hill capital.',
    pricePerDay: 45,
    rating: 4.6,
    imageUrl: 'assets/images/kandy.jpg',
  ),
  Destination(
    id: 7,
    name: 'Arugam Bay',
    location: 'Ampara',
    category: 'Beach',
    description:
        'A laid-back east-coast surf town with world-class waves, lagoons and nearby Kumana bird sanctuary.',
    pricePerDay: 45,
    rating: 4.5,
    imageUrl: 'assets/images/arugam.jpg',
  ),
  Destination(
    id: 8,
    name: 'Nuwara Eliya',
    location: 'Nuwara Eliya',
    category: 'Nature',
    description:
        '"Little England" - a cool hill station with tea estates, Gregory Lake, Horton Plains and colonial architecture.',
    pricePerDay: 65,
    rating: 4.3,
    imageUrl: 'assets/images/nuwaraeliya.jpg',
  ),
  Destination(
    id: 9,
    name: 'Anuradhapura Sacred City',
    location: 'Anuradhapura',
    category: 'Culture',
    description:
    'Ancient capital with huge stupas, the sacred Sri Maha Bodhi tree and well-preserved ruins. A UNESCO World Heritage Site.',
    pricePerDay: 50,
    rating: 4.5,
    imageUrl: 'assets/images/anuradhapura.jpg',
  ),
  Destination(
    id: 10,
    name: 'Polonnaruwa Ancient City',
    location: 'Polonnaruwa',
    category: 'Culture',
    description:
    'Medieval capital with royal palace ruins, the Gal Vihara rock carvings and the Parakrama Samudra reservoir. Best explored by bicycle.',
    pricePerDay: 45,
    rating: 4.6,
    imageUrl: 'assets/images/polonnaruwa.jpg',
  ),
  Destination(
    id: 11,
    name: 'Horton Plains & World\'s End',
    location: 'Nuwara Eliya',
    category: 'Nature',
    description:
    'A cool highland plateau with misty grasslands, cloud forest, Baker\'s Falls and a dramatic cliff edge called World\'s End. Start early for clear views.',
    pricePerDay: 70,
    rating: 4.7,
    imageUrl: 'assets/images/hortonplains.jpg',
  ),
  Destination(
    id: 12,
    name: 'Pasikudah Beach',
    location: 'Batticaloa',
    category: 'Beach',
    description:
    'A long, shallow bay on the east coast with calm turquoise water, ideal for swimming, snorkelling and families.',
    pricePerDay: 55,
    rating: 4.4,
    imageUrl: 'assets/images/pasikudah.jpg',
  ),
  Destination(
    id: 13,
    name: 'Adam\'s Peak (Sri Pada)',
    location: 'Nuwara Eliya',
    category: 'Adventure',
    description:
    'A sacred mountain pilgrimage with about 5,500 steps. Most people climb at night to see the sunrise from the summit.',
    pricePerDay: 35,
    rating: 4.6,
    imageUrl: 'assets/images/adamspeak.jpg',
  ),
  Destination(
    id: 14,
    name: 'Nilaveli Beach',
    location: 'Trincomalee',
    category: 'Beach',
    description:
    'A quiet white-sand beach near Trincomalee, with boat trips to Pigeon Island National Park for snorkelling.',
    pricePerDay: 50,
    rating: 4.5,
    imageUrl: 'assets/images/nilaveli.jpg',
  ),
];
