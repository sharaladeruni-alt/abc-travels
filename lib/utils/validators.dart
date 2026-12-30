/// Pure functions for input validation (easy to unit test).
class Validators {
  // ---------- Trip form ----------

  /// Trip title: required, 3-60 characters.
  static String? tripTitle(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter a trip title';
    if (v.length < 3) return 'Title must be at least 3 characters';
    if (v.length > 60) return 'Title must be 60 characters or fewer';
    return null;
  }

  /// Notes are optional but capped in length.
  static String? notes(String? value) {
    if ((value?.length ?? 0) > 300) return 'Notes must be 300 characters or fewer';
    return null;
  }

  /// Returns an error message if the date range is missing or invalid.
  static String? dateRange(DateTime? start, DateTime? end) {
    if (start == null || end == null) return 'Please select start and end dates';
    if (end.isBefore(start)) return 'End date cannot be before start date';
    return null;
  }

  // ---------- Registration / login ----------

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your name';
    if (v.length < 2) return 'Name must be at least 2 characters';
    if (v.length > 50) return 'Name must be 50 characters or fewer';
    return null;
  }

  static final RegExp _emailPattern =
      RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your email';
    if (!_emailPattern.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  /// Registration rule: at least 8 characters with a letter and a number.
  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please enter a password';
    if (v.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'[0-9]').hasMatch(v)) {
      return 'Use letters and numbers';
    }
    return null;
  }

  /// Login only checks that something was typed.
  static String? requiredPassword(String? value) =>
      (value == null || value.isEmpty) ? 'Please enter your password' : null;

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }
}
