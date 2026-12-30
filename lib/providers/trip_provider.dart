import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/trip.dart';
import '../services/firestore_service.dart';

/// State management for the trip planner (create, edit, delete).
/// Trips are a live stream from Cloud Firestore, so the list updates
/// automatically, including from the offline cache.
class TripProvider extends ChangeNotifier {
  final FirestoreService _fs = FirestoreService.instance;

  String? _userId;
  StreamSubscription<List<Trip>>? _sub;

  List<Trip> trips = [];
  bool isLoading = false;
  String? error;

  /// Called when the signed-in user changes (login / logout).
  void setUser(String? userId) {
    if (userId == _userId) return;
    _userId = userId;
    _sub?.cancel();
    _sub = null;
    trips = [];
    error = null;
    if (userId == null) {
      isLoading = false;
      Future.microtask(notifyListeners);
    } else {
      isLoading = true;
      Future.microtask(() {
        if (_userId != userId) return;
        notifyListeners();
        _listen(userId);
      });
    }
  }

  void _listen(String userId) {
    _sub?.cancel();
    _sub = _fs.trips(userId).listen(
      (list) {
        trips = list;
        isLoading = false;
        error = null;
        notifyListeners();
      },
      onError: (_) {
        isLoading = false;
        error = 'Could not load your trips.';
        notifyListeners();
      },
    );
  }

  /// Used by the Retry button.
  Future<void> load() async {
    final userId = _userId;
    if (userId == null) return;
    isLoading = true;
    error = null;
    notifyListeners();
    _listen(userId);
  }

  /// Saves a new or existing trip. The write is not awaited: offline it is
  /// queued, the list updates from the local cache straight away, and the
  /// trip is uploaded when the connection returns.
  Future<bool> save(Trip trip) async {
    _fs.saveTrip(trip).catchError((_) {
      error = 'Could not save the trip.';
      notifyListeners();
    });
    return true;
  }

  Future<void> delete(Trip trip) async {
    final userId = _userId;
    if (trip.id == null || userId == null) return;
    _fs.deleteTrip(userId, trip.id!).catchError((_) {
      error = 'Could not delete the trip.';
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
