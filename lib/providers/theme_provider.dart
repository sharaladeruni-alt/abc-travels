import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Light / dark mode preference, remembered separately for each user.
class ThemeProvider extends ChangeNotifier {
  String? _userId;
  ThemeMode mode = ThemeMode.light;

  bool get isDark => mode == ThemeMode.dark;

  String _key(String id) => 'dark_mode_$id';

  /// Called when the signed-in user changes (login / logout).
  void setUser(String? userId) {
    if (userId == _userId) return;
    _userId = userId;
    if (userId == null) {
      mode = ThemeMode.light;
      Future.microtask(notifyListeners);
    } else {
      Future.microtask(() => _load(userId));
    }
  }

  Future<void> _load(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dark = prefs.getBool(_key(userId)) ?? false;
      if (_userId == userId) {
        mode = dark ? ThemeMode.dark : ThemeMode.light;
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    mode = value ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    final id = _userId;
    if (id == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key(id), value);
    } catch (_) {}
  }
}
