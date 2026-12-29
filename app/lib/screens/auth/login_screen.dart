import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/game_store.dart';
import 'register_screen.dart';
import 'widgets/auth_form_helpers.dart';
import 'widgets/auth_page_scaffold.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({this.onLogin, this.onRegister, super.key});

  final Future<void> Function(String email, String password)? onLogin;
  final Future<void> Function(String displayName, String email, String password)?
      onRegister;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final Future<void> Function(String, String) loginFn =
          widget.onLogin ?? context.read<GameStore>().login;
      await loginFn(
        _emailCtrl.text.trim().toLowerCase(),
        _passwordCtrl.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _errorMessage = cleanAuthError(error, 'Gagal masuk. Coba lagi.'),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _openRegister() {
    if (_isSubmitting) return;
    Navigator.of(context).pushReplacement<bool, bool>(
      MaterialPageRoute<bool>(
        builder: (_) => RegisterScreen(
          onRegister: widget.onRegister,
          onLogin: widget.onLogin,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canSwitch = widget.onRegister != null || widget.onLogin == null;
    return AuthPageScaffold(
      appBarTitle: 'Masuk Akun',
      headerIcon: Icons.shield_outlined,
      headline: 'Masuk ke FinQuest',
      subtitle: 'Masuk opsional untuk mencadangkan dan memulihkan progres ke server.',
      errorMessage: _errorMessage,
      switchLabel: canSwitch ? 'Belum punya akun? Daftar sekarang' : null,
      onSwitch: canSwitch ? _openRegister : null,
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextFormField(
              controller: _emailCtrl,
              enabled: !_isSubmitting,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'nama@email.com',
              ),
              validator: AuthValidators.email,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordCtrl,
              enabled: !_isSubmitting,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: AuthPasswordDecoration.build(
                'Kata Sandi',
                obscured: _obscurePassword,
                onToggle: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              validator: AuthValidators.loginPassword,
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Masuk'),
            ),
          ],
        ),
      ),
    );
  }
}
