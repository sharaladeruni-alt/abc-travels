import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../utils/password_strength.dart';
import '../utils/validators.dart';
import '../widgets/auth_scaffold.dart';

/// Account creation screen with validation and a live password-strength meter.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
        _nameCtrl.text, _emailCtrl.text, _passwordCtrl.text);
    if (!mounted) return;
    if (ok) {
      // The user is now signed in; close this screen so AuthGate's main app
      // is visible.
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(auth.error ?? 'Registration failed'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthProvider>().isBusy;
    final textTheme = Theme.of(context).textTheme;
    final toggle = IconButton(
      tooltip: _obscure ? 'Show passwords' : 'Hide passwords',
      icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
      onPressed: () => setState(() => _obscure = !_obscure),
    );

    return AuthScaffold(
      title: 'Create account',
      subtitle: 'Join ABC Travels and plan your next trip',
      showBack: true,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Your details', style: textTheme.titleLarge),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: authInputDecoration(context,
                  label: 'Full name', icon: Icons.person_outline),
              validator: Validators.name,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: authInputDecoration(context,
                  label: 'Email', icon: Icons.mail_outline),
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              decoration: authInputDecoration(
                context,
                label: 'Password',
                icon: Icons.lock_outline,
                helper: 'At least 8 characters, with letters and numbers',
                suffix: toggle,
              ),
              validator: Validators.newPassword,
            ),
            const SizedBox(height: 8),
            _StrengthMeter(controller: _passwordCtrl),
            const SizedBox(height: 16),
            TextFormField(
              controller: _confirmCtrl,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              decoration: authInputDecoration(context,
                  label: 'Confirm password', icon: Icons.lock_reset),
              validator: (v) => Validators.confirmPassword(v, _passwordCtrl.text),
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 24),
            AuthButton(label: 'Create account', busy: busy, onPressed: _submit),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Already have an account?'),
                TextButton(
                  onPressed: busy ? null : () => Navigator.maybePop(context),
                  child: const Text('Sign in'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Four-segment bar that fills as the password gets stronger.
class _StrengthMeter extends StatelessWidget {
  final TextEditingController controller;
  const _StrengthMeter({required this.controller});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = [scheme.error, Colors.orange, Colors.lightGreen, Colors.green];

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final score = PasswordStrength.score(value.text);
        return Row(
          children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 6,
                  margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: i < score
                        ? colors[score - 1]
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            SizedBox(
              width: 60,
              child: Text(
                PasswordStrength.label(score),
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        );
      },
    );
  }
}
