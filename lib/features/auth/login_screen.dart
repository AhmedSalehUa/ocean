import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/eyebrow.dart';
import '../../core/widgets/trail_logo.dart';
import '../../l10n/app_l10n.dart';
import '../../routing/routes.dart';
import '../../services/locale_service.dart';
import 'auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _username = TextEditingController(text: '');
  final _password = TextEditingController(text: '');
  bool _obscure = true;

  static const _kSavedUsername = 'login.saved_username';
  static const _kSavedPassword = 'login.saved_password';
  static const _secure = FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  /// Pre-fills the inputs with the credentials from the last successful login.
  Future<void> _loadSavedCredentials() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = prefs.getString(_kSavedUsername);
      final pass = await _secure.read(key: _kSavedPassword);
      if (!mounted) return;
      if (user != null && _username.text.isEmpty) _username.text = user;
      if (pass != null && _password.text.isEmpty) _password.text = pass;
    } catch (_) {
      // Storage unavailable — the user can still type credentials.
    }
  }

  Future<void> _saveCredentials(String username, String password) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kSavedUsername, username);
      await _secure.write(key: _kSavedPassword, value: password);
    } catch (_) {}
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final username = _username.text.trim();
    final password = _password.text;
    final ok = await context.read<AuthProvider>().signIn(
          username: username,
          password: password,
        );
    if (!mounted) return;
    if (ok) {
      await _saveCredentials(username, password);
      if (!mounted) return;
      // Both roles use the same home/UI.
      context.go(Routes.dashboard);
    } else {
      final err = context.read<AuthProvider>().error;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final auth = context.watch<AuthProvider>();
    final locale = context.watch<LocaleService>();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          // Let the form scroll when the keyboard is up so the focused field
          // is pushed above it instead of being covered / overflowing.
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: locale.toggle,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      locale.isRtl ? t.languageEnglish : t.languageArabic,
                      style: AppType.mono11,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const AppChip(label: 'v 2.4.1', tone: ChipTone.ghost),
                ],
              ),
              const SizedBox(height: 24),
              const Center(child: OceanShipLockup(markSize: 140)),
              const SizedBox(height: 24),
              _Field(
                controller: _username,
                hint: t.username,
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 10),
              _Field(
                controller: _password,
                hint: t.password,
                icon: Icons.lock_outline,
                obscure: _obscure,
                trailing: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  color: AppColors.muted2,
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: auth.status == AuthStatus.signingIn ? t.verifyingToken : t.continueAction,
                loading: auth.status == AuthStatus.signingIn,
                trailing: const Icon(Icons.arrow_forward_rounded, size: 18),
                onPressed: _submit,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.trailing,
  });
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: AppType.body,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppType.body.copyWith(color: AppColors.muted2),
        prefixIcon: Icon(icon, color: AppColors.muted, size: 18),
        suffixIcon: trailing,
      ),
    );
  }
}
