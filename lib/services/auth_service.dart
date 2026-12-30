import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../utils/app_exception.dart';
import 'firestore_service.dart';

/// Registration, login and account management with Firebase Authentication.
/// Firebase stores and checks the passwords, so the app never handles
/// password hashes itself.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Emits the current user at start-up (restoring a saved session) and
  /// whenever the user signs in, signs out or their profile changes.
  Stream<User?> get userChanges => _auth.userChanges();

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      final user = cred.user!;
      await user.updateDisplayName(name.trim());
      await user.reload();
      // Profile document in Firestore (queued if the device is offline).
      FirestoreService.instance
          .saveProfile(uid: user.uid, name: name.trim(), email: email.trim())
          .catchError((_) {});
    } on FirebaseAuthException catch (e) {
      throw AppException(_message(e));
    }
  }

  Future<void> login({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      throw AppException(_message(e));
    }
  }

  Future<void> logout() => _auth.signOut();

  /// Permanently deletes the account after re-checking the password.
  /// Needs an internet connection.
  Future<void> deleteAccount(String password) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AppException('No signed-in user.');
    }
    try {
      await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: user.email!, password: password));
      await FirestoreService.instance.deleteUserData(user.uid);
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw AppException(_message(e, forDelete: true));
    } on FirebaseException catch (_) {
      throw const AppException(
          'Could not delete your data. Check your connection and try again.');
    }
  }

  /// Turns Firebase error codes into friendly messages. The same message is
  /// used for "no such user" and "wrong password" so the app does not reveal
  /// which emails are registered.
  String _message(FirebaseAuthException e, {bool forDelete = false}) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-login-credentials':
        return forDelete ? 'Incorrect password.' : 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'That password is too weak. Use at least 8 characters with letters and numbers.';
      case 'network-request-failed':
        return 'No internet connection. Please connect and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'requires-recent-login':
        return 'Please sign in again and retry.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
