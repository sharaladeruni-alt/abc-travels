import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/trip.dart';

/// Cloud Firestore access. Data layout:
///   users/{uid}                      profile (name, email)
///   users/{uid}/favourites/{destId}  one document per saved destination
///   users/{uid}/trips/{tripId}       one document per trip
///
/// On Android and iOS Firestore keeps a local cache, so previously loaded
/// data stays readable offline and changes made offline are uploaded when
/// the connection returns. The streams below emit from that cache at once.
class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> _favourites(String uid) =>
      _user(uid).collection('favourites');
  CollectionReference<Map<String, dynamic>> _trips(String uid) =>
      _user(uid).collection('trips');

  // ---------- Profile ----------

  Future<void> saveProfile({
    required String uid,
    required String name,
    required String email,
  }) =>
      _user(uid).set({
        'name': name,
        'email': email,
        'created_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  // ---------- Favourites ----------

  /// Live set of the user's favourite destination ids.
  Stream<Set<int>> favouriteIds(String uid) => _favourites(uid)
      .snapshots()
      .map((snap) => snap.docs.map((d) => int.parse(d.id)).toSet());

  Future<void> setFavourite(String uid, int destinationId, bool value) {
    final ref = _favourites(uid).doc('$destinationId');
    return value ? ref.set({'added_at': FieldValue.serverTimestamp()}) : ref.delete();
  }

  // ---------- Trips ----------

  /// Live list of the user's trips, earliest first.
  Stream<List<Trip>> trips(String uid) => _trips(uid)
      .orderBy('start_date')
      .snapshots()
      .map((snap) =>
          snap.docs.map((d) => Trip.fromMap(d.id, uid, d.data())).toList());

  /// Creates the trip (no id) or updates it (has an id).
  Future<void> saveTrip(Trip trip) {
    final col = _trips(trip.userId);
    if (trip.id == null) return col.add(trip.toMap()).then((_) {});
    return col.doc(trip.id).set(trip.toMap());
  }

  Future<void> deleteTrip(String uid, String tripId) =>
      _trips(uid).doc(tripId).delete();

  // ---------- Account deletion ----------

  /// Removes the user's favourites, trips and profile in one batch.
  Future<void> deleteUserData(String uid) async {
    final batch = _db.batch();
    for (final d in (await _favourites(uid).get()).docs) {
      batch.delete(d.reference);
    }
    for (final d in (await _trips(uid).get()).docs) {
      batch.delete(d.reference);
    }
    batch.delete(_user(uid));
    await batch.commit();
  }
}
