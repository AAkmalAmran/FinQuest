import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/game_store.dart';
import 'login_screen.dart';
import 'widgets/auth_form_helpers.dart';
import 'widgets/auth_page_scaffold.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({this.onRegister, this.onLogin, super.key});

  final Future<void> Function(String displayName, String email, String password)?
      onRegister;
  final Future<void> Function(String email, String password)? onLogin;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final registerFn = widget.onRegister ?? context.read<GameStore>().register;
      await registerFn(
        _nameCtrl.text.trim(),
        _emailCtrl.text.trim().toLowerCase(),
        _passwordCtrl.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _errorMessage = cleanAuthError(error, 'Pendaftaran gagal. Coba lagi.'),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _openLogin() {
    if (_isSubmitting) return;
    Navigator.of(context).pushReplacement<bool, bool>(
      MaterialPageRoute<bool>(
        builder: (_) => LoginScreen(onLogin: widget.onLogin, onRegister: widget.onRegister),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canSwitch = widget.onLogin != null || widget.onRegister == null;
    return AuthPageScaffold(
      appBarTitle: 'Daftar Akun',
      headerIcon: Icons.person_add_alt_1_outlined,
      headline: 'Buat Akun FinQuest',
      subtitle: 'Buat akun opsional untuk mencadangkan progres ke server.',
      errorMessage: _errorMessage,
      switchLabel: canSwitch ? 'Sudah punya akun? Masuk' : null,
      onSwitch: canSwitch ? _openLogin : null,
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextFormField(
              controller: _nameCtrl,
              enabled: !_isSubmitting,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Nama Pahlawan', hintText: 'Contoh: Pahlawan Hemat'),
              validator: AuthValidators.heroName,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailCtrl,
              enabled: !_isSubmitting,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Email', hintText: 'nama@email.com'),
              validator: AuthValidators.email,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordCtrl,
              enabled: !_isSubmitting,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              decoration: AuthPasswordDecoration.build(
                'Kata Sandi',
                obscured: _obscurePassword,
                onToggle: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              validator: AuthValidators.registerPassword,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirmCtrl,
              enabled: !_isSubmitting,
              obscureText: _obscureConfirm,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: AuthPasswordDecoration.build(
                'Konfirmasi Kata Sandi',
                obscured: _obscureConfirm,
                onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
              validator: (v) => AuthValidators.confirmPassword(v, _passwordCtrl.text),
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Daftar'),
            ),
          ],
        ),
      ),
    );
  }
}
