import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/destination_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/trip_provider.dart';
import '../services/profile_photo_service.dart';
import '../widgets/user_avatar.dart';

/// Profile tab: photo, account details, activity stats, preferences,
/// logout and account deletion.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();

    final trips = context.watch<TripProvider>().trips;
    final saved = context.watch<DestinationProvider>().favourites.length;
    final theme = context.watch<ThemeProvider>();

    // A trip is "upcoming" if it has not ended yet.
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final upcoming = trips.where((t) => !t.endDate.isBefore(today)).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---- Avatar with camera badge ----
          Center(
            child: Stack(
              children: [
                UserAvatar(user: user, radius: 56),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: IconButton.filled(
                    tooltip: 'Change photo',
                    icon: const Icon(Icons.camera_alt, size: 20),
                    onPressed: () => _showPhotoOptions(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(user.name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
          Text(user.email, textAlign: TextAlign.center),
          const SizedBox(height: 20),

          // ---- Stats ----
          Row(
            children: [
              _StatCard(label: 'Trips planned', value: trips.length, icon: Icons.luggage),
              _StatCard(label: 'Upcoming', value: upcoming, icon: Icons.event_available),
              _StatCard(label: 'Saved places', value: saved, icon: Icons.favorite),
            ],
          ),
          const SizedBox(height: 16),

          // ---- Preferences ----
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark mode'),
              subtitle: const Text('Remembered for your account'),
              value: theme.isDark,
              onChanged: theme.setDark,
            ),
          ),

          // ---- Account actions ----
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Log out'),
                  onTap: () => context.read<AuthProvider>().logout(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_forever,
                      color: Theme.of(context).colorScheme.error),
                  title: Text('Delete account',
                      style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  subtitle: const Text('Removes your profile, trips and favourites'),
                  onTap: () => _confirmDelete(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Photo handling ----------

  void _showPhotoOptions(BuildContext context) {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Profile photos are available in the Android/iOS app.')));
      return;
    }
    final hasPhoto = context.read<AuthProvider>().user?.photoPath != null;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pick(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pick(context, ImageSource.gallery);
              },
            ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Remove photo'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.read<AuthProvider>().updatePhoto(null);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picked = await ImagePicker()
          .pickImage(source: source, maxWidth: 800, imageQuality: 80);
      if (picked == null) return; // user cancelled
      final path = await ProfilePhotoService.savePicked(picked, auth.user!.id);
      await auth.updatePhoto(path);
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
          content: Text('Could not get the photo. Check permissions and try again.')));
    }
  }

  // ---------- Delete account ----------

  Future<void> _confirmDelete(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (password == null) return; // cancelled
    final ok = await auth.deleteAccount(password);
    if (!ok) {
      messenger.showSnackBar(
          SnackBar(content: Text(auth.error ?? 'Could not delete the account.')));
    }
    // On success AuthGate returns to the login screen automatically.
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text('$value', style: Theme.of(context).textTheme.headlineSmall),
              Text(label, textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for the password before the account is deleted.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _ctrl = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_ctrl.text.isEmpty) {
      setState(() => _error = 'Enter your password to confirm');
      return;
    }
    Navigator.pop(context, _ctrl.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete account?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
              'This permanently deletes your profile, trips and favourites. '
              'It cannot be undone.'),
          const SizedBox(height: 16),
          TextField(
            controller: _ctrl,
            obscureText: _obscure,
            decoration: InputDecoration(
              labelText: 'Password',
              errorText: _error,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: _submit,
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
