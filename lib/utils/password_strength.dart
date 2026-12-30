/// Simple password strength estimate used by the registration screen.
/// This is guidance only; the real rule is in [Validators.newPassword].
class PasswordStrength {
  /// Returns 0 (empty) to 4 (strong).
  static int score(String password) {
    if (password.isEmpty) return 0;
    var points = 0;
    if (password.length >= 8) points++;
    if (RegExp(r'[A-Za-z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password)) {
      points++;
    }
    if (password.length >= 12) points++;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
            RegExp(r'[a-z]').hasMatch(password) ||
        RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      points++;
    }
    // A password that is still too short never scores above "weak".
    if (password.length < 8 && points > 1) points = 1;
    return points.clamp(1, 4);
  }

  static String label(int score) {
    switch (score) {
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Strong';
      default:
        return '';
    }
  }
}
