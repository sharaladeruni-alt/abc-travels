/// The signed-in user. [id] is the Firebase Authentication user id (uid).
class AppUser {
  final String id;
  final String name;
  final String email;
  final String? photoPath; // local file path of the profile photo, if any

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.photoPath,
  });

  /// Returns a copy with a new (or removed, when null) profile photo.
  AppUser withPhoto(String? path) =>
      AppUser(id: id, name: name, email: email, photoPath: path);

  /// First letters of the first and last name, e.g. "Kamal Perera" -> "KP".
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
