import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../data/destination_coordinates.dart';
import '../data/seed_destinations.dart';
import '../models/destination.dart';
import '../utils/app_exception.dart';

/// Local SQLite storage for the destination catalogue. Destinations are
/// bundled with the app, so browsing, searching and the map work offline.
/// (Users, favourites and trips are stored in Firebase.)
///
/// In a web browser SQLite is unavailable, so the seed list is used directly.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const int _dbVersion = 4;
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    try {
      final path = join(await getDatabasesPath(), 'abc_travels.db');
      return await openDatabase(
        path,
        version: _dbVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
        onOpen: _seedMissing,
      );
    } catch (_) {
      throw const AppException('Could not open the local database.');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE destinations(
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        price_per_day REAL NOT NULL,
        rating REAL NOT NULL,
        image_url TEXT NOT NULL,
        is_favourite INTEGER NOT NULL DEFAULT 0,
        latitude REAL,
        longitude REAL
      )''');
  }

  /// Older installs: add the map coordinate columns.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 4) {
      await db.execute('ALTER TABLE destinations ADD COLUMN latitude REAL');
      await db.execute('ALTER TABLE destinations ADD COLUMN longitude REAL');
    }
  }

  /// Inserts any seed destinations that are not already stored and fills in
  /// map coordinates. Existing rows are otherwise left untouched.
  Future<void> _seedMissing(Database db) async {
    final batch = db.batch();
    for (final seed in seedDestinations) {
      final d = withCoordinates(seed);
      batch.insert('destinations', d.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore);
      if (d.hasCoordinates) {
        batch.update(
            'destinations', {'latitude': d.latitude, 'longitude': d.longitude},
            where: 'id = ?', whereArgs: [d.id]);
      }
    }
    await batch.commit(noResult: true);
  }

  Future<List<Destination>> getDestinations() async {
    if (kIsWeb) {
      return seedDestinations.map(withCoordinates).toList()
        ..sort((a, b) => b.rating.compareTo(a.rating));
    }
    final db = await _database;
    final rows = await db.query('destinations', orderBy: 'rating DESC');
    return rows.map(Destination.fromMap).toList();
  }
}
