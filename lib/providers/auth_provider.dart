import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/profile_photo_service.dart';
import '../utils/app_exception.dart';

enum AuthStatus { unknown, loggedOut, loggedIn }

/// Holds the current session. Firebase Authentication remembers the signed-in
/// user between launches, so this provider simply listens to it.
class AuthProvider extends ChangeNotifier {
  final AuthService _auth = AuthService();
  StreamSubscription<User?>? _sub;

  AuthStatus status = AuthStatus.unknown;
  AppUser? user;
  String? error;
  bool isBusy = false;

  /// Called once at start-up: starts listening to Firebase's sign-in state.
  /// The first event restores a saved session (or reports signed out).
  Future<void> restoreSession() async {
    await _sub?.cancel();
    _sub = _auth.userChanges.listen(
      _onUser,
      onError: (_) {
        status = AuthStatus.loggedOut;
        notifyListeners();
      },
    );
  }

  Future<void> _onUser(User? firebaseUser) async {
    if (firebaseUser == null) {
      user = null;
      status = AuthStatus.loggedOut;
      notifyListeners();
      return;
    }
    String? photo;
    try {
      final prefs = await SharedPreferences.getInstance();
      photo = prefs.getString(_photoKey(firebaseUser.uid));
    } catch (_) {}
    user = AppUser(
      id: firebaseUser.uid,
      name: _displayName(firebaseUser),
      email: firebaseUser.email ?? '',
      photoPath: photo,
    );
    status = AuthStatus.loggedIn;
    notifyListeners();
  }

  String _displayName(User u) {
    final name = u.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return (u.email ?? 'Traveller').split('@').first;
  }

  String _photoKey(String uid) => 'photo_path_$uid';

  Future<bool> login(String email, String password) =>
      _run(() => _auth.login(email: email, password: password));

  Future<bool> register(String name, String email, String password) =>
      _run(() => _auth.register(name: name, email: email, password: password));

  Future<void> logout() => _auth.logout();

  /// Sets (or removes, when [path] is null) the profile photo. The photo is
  /// kept on this device; its path is remembered per user.
  Future<bool> updatePhoto(String? path) async {
    final current = user;
    if (current == null) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (path == null) {
        await prefs.remove(_photoKey(current.id));
      } else {
        await prefs.setString(_photoKey(current.id), path);
      }
      if (current.photoPath != path) {
        await ProfilePhotoService.delete(current.photoPath);
      }
      user = current.withPhoto(path);
      notifyListeners();
      return true;
    } catch (_) {
      error = 'Could not update your profile photo.';
      return false;
    }
  }

  /// Permanently deletes the account (password required) and signs out.
  Future<bool> deleteAccount(String password) async {
    final current = user;
    if (current == null) return false;
    isBusy = true;
    error = null;
    notifyListeners();
    try {
      await _auth.deleteAccount(password);
      await ProfilePhotoService.delete(current.photoPath);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_photoKey(current.id));
      await prefs.remove('dark_mode_${current.id}');
      // Firebase now reports "signed out", which updates the screens.
      return true;
    } on AppException catch (e) {
      error = e.message;
      return false;
    } catch (_) {
      error = 'Could not delete the account. Please try again.';
      return false;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  void clearError() {
    error = null;
  }

  /// Shared flow for login and registration with error handling.
  Future<bool> _run(Future<void> Function() action) async {
    isBusy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppException catch (e) {
      error = e.message;
      return false;
    } catch (_) {
      error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
