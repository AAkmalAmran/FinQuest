import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({required this.onRegister, super.key});

  final Future<void> Function(String displayName, String email, String password)
      onRegister;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _prefixRegex = RegExp(
    r'^(ApiException\([^)]*\)|Exception|StateError):\s*',
  );

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();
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
      await widget.onRegister(
        _nameCtrl.text.trim(),
        _emailCtrl.text.trim().toLowerCase(),
        _passwordCtrl.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      final String msg = error.toString().replaceFirst(_prefixRegex, '');
      setState(
        () => _errorMessage = msg.isEmpty ? 'Pendaftaran gagal. Coba lagi.' : msg,
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  InputDecoration _passDecoration(String label, bool obscured, VoidCallback toggle) {
    return InputDecoration(
      labelText: label,
      suffixIcon: IconButton(
        tooltip: obscured ? 'Tampilkan $label' : 'Sembunyikan $label',
        onPressed: toggle,
        icon: Icon(obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Buat akun opsional untuk mencadangkan progres ke server.',
                    style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  if (_errorMessage != null) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.error_outline, color: scheme.onErrorContainer),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: text.bodySmall?.copyWith(color: scheme.onErrorContainer),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: _nameCtrl,
                    enabled: !_isSubmitting,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Nama Pahlawan', hintText: 'Contoh: Pahlawan Hemat'),
                    validator: (String? v) {
                      final String t = v?.trim() ?? '';
                      if (t.isEmpty) return 'Nama pahlawan wajib diisi.';
                      if (t.length < 2 || t.length > 20) return 'Nama pahlawan harus 2 hingga 20 karakter.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailCtrl,
                    enabled: !_isSubmitting,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Email', hintText: 'nama@email.com'),
                    validator: (String? v) {
                      final String t = v?.trim() ?? '';
                      if (t.isEmpty) return 'Email wajib diisi.';
                      if (t.length > 255 || !_emailRegex.hasMatch(t)) return 'Format email tidak valid.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordCtrl,
                    enabled: !_isSubmitting,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    decoration: _passDecoration('Kata Sandi', _obscurePassword, () => setState(() => _obscurePassword = !_obscurePassword)),
                    validator: (String? v) {
                      final String raw = v ?? '';
                      if (raw.isEmpty) return 'Kata sandi wajib diisi.';
                      if (raw.length < 8) return 'Kata sandi minimal 8 karakter.';
                      if (raw.length > 72) return 'Kata sandi maksimal 72 karakter.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _confirmCtrl,
                    enabled: !_isSubmitting,
                    obscureText: _obscureConfirm,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: _passDecoration('Konfirmasi Kata Sandi', _obscureConfirm, () => setState(() => _obscureConfirm = !_obscureConfirm)),
                    validator: (String? v) {
                      if ((v ?? '').isEmpty) return 'Konfirmasi kata sandi wajib diisi.';
                      if (v != _passwordCtrl.text) return 'Konfirmasi kata sandi tidak cocok.';
                      return null;
                    },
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
          ),
        ),
      ),
    );
  }
}
