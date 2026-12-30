import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Stores profile photos inside the app's private documents folder, so they
/// stay available offline and are removed when the app is uninstalled.
class ProfilePhotoService {
  /// Copies the picked image into app storage and returns the new path.
  static Future<String> savePicked(XFile picked, String userId) async {
    final dir = await getApplicationDocumentsDirectory();
    // A unique name avoids Flutter showing a cached older photo.
    final dest = p.join(
        dir.path, 'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await File(picked.path).copy(dest);
    return dest;
  }

  /// Deletes a stored photo file (ignored if it no longer exists).
  static Future<void> delete(String? path) async {
    if (path == null || kIsWeb) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
