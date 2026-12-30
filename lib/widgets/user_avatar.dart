import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../models/app_user.dart';

/// Circular profile picture; falls back to the user's initials.
class UserAvatar extends StatelessWidget {
  final AppUser user;
  final double radius;
  const UserAvatar({super.key, required this.user, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    ImageProvider? image;
    final path = user.photoPath;
    if (!kIsWeb && path != null) {
      final file = File(path);
      if (file.existsSync()) image = FileImage(file);
    }
    return CircleAvatar(
      radius: radius,
      backgroundImage: image,
      child: image == null
          ? Text(user.initials,
              style: TextStyle(fontSize: radius * 0.8, fontWeight: FontWeight.bold))
          : null,
    );
  }
}
