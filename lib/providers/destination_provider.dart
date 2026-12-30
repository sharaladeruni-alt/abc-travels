import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/destination.dart';
import '../services/database_service.dart';
import '../services/firestore_service.dart';
import '../utils/app_exception.dart';

/// State management for destinations: loading, search, filters, favourites.
/// The destination catalogue comes from local SQLite; the user's favourites
/// are a live stream from Cloud Firestore.
class DestinationProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  final FirestoreService _fs = FirestoreService.instance;

  String? _userId;
  StreamSubscription<Set<int>>? _favSub;

  List<Destination> _base = []; // catalogue without favourite flags
  Set<int> _favIds = {};
  List<Destination> _all = []; // catalogue with favourite flags applied

  bool isLoading = false;
  String? error;

  String query = '';
  String? selectedCategory; // null = all categories
  double maxBudget = 100; // USD per day

  /// Called when the signed-in user changes (login / logout).
  void setUser(String? userId) {
    if (userId == _userId) return;
    _userId = userId;
    _favSub?.cancel();
    _favSub = null;
    _favIds = {};
    if (userId == null) {
      _base = [];
      _all = [];
      query = '';
      selectedCategory = null;
      maxBudget = 100;
      Future.microtask(notifyListeners);
    } else {
      Future.microtask(() {
        if (_userId != userId) return;
        _listenToFavourites(userId);
        load();
      });
    }
  }

  void _listenToFavourites(String userId) {
    _favSub = _fs.favouriteIds(userId).listen(
      (ids) {
        _favIds = ids;
        _rebuild();
        notifyListeners();
      },
      onError: (_) {
        error = 'Could not load your favourites.';
        notifyListeners();
      },
    );
  }

  void _rebuild() {
    _all = [for (final d in _base) d.copyWith(isFavourite: _favIds.contains(d.id))];
  }

  List<Destination> get filtered {
    final q = query.trim().toLowerCase();
    return _all.where((d) {
      final matchesText = q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.location.toLowerCase().contains(q);
      final matchesCategory =
          selectedCategory == null || d.category == selectedCategory;
      final matchesBudget = d.pricePerDay <= maxBudget;
      return matchesText && matchesCategory && matchesBudget;
    }).toList();
  }

  List<Destination> get favourites =>
      _all.where((d) => d.isFavourite).toList();

  List<Destination> get all => List.unmodifiable(_all);

  /// Unique, sorted category names (uses a Set collection).
  List<String> get categories =>
      (_all.map((d) => d.category).toSet().toList()..sort());

  Destination? byId(int id) {
    for (final d in _all) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Loads the destination catalogue from local storage.
  Future<void> load() async {
    if (_userId == null) return;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      _base = await _db.getDestinations();
      _rebuild();
    } on AppException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Something went wrong while loading destinations.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void setCategory(String? value) {
    selectedCategory = value;
    notifyListeners();
  }

  void setMaxBudget(double value) {
    maxBudget = value;
    notifyListeners();
  }

  void clearFilters() {
    query = '';
    selectedCategory = null;
    maxBudget = 100;
    notifyListeners();
  }

  /// Saves or removes a favourite. The write is not awaited: Firestore
  /// updates its local cache at once (so the heart changes immediately, even
  /// offline) and uploads the change as soon as it can.
  void toggleFavourite(Destination d) {
    final userId = _userId;
    if (userId == null) return;
    _fs.setFavourite(userId, d.id, !d.isFavourite).catchError((_) {
      error = 'Could not update favourite. Please try again.';
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _favSub?.cancel();
    super.dispose();
  }
}
