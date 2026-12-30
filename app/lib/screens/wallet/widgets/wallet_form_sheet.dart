import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/wallet.dart';
import '../../../providers/game_store.dart';
import '../../../utils/rupiah_input_formatter.dart';
import '../../../utils/validators.dart';
import '../../../widgets/responsive_body.dart';
import 'wallet_style_pickers.dart';

Future<bool?> showWalletFormSheet(
  BuildContext context, {
  Wallet? existing,
  bool canDelete = false,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => WalletFormSheet(existing: existing, canDelete: canDelete),
  );
}

class WalletFormSheet extends StatefulWidget {
  const WalletFormSheet({this.existing, this.canDelete = false, super.key});
  final Wallet? existing;
  final bool canDelete;

  @override
  State<WalletFormSheet> createState() => _WalletFormSheetState();
}

class _WalletFormSheetState extends State<WalletFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  late WalletIcon _icon;
  late WalletColor _color;
  late bool _includeInTotal;
  bool _isSubmitting = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _balanceController = TextEditingController(
      text: (existing != null && existing.initialBalance > 0)
          ? formatRupiahDigits(existing.initialBalance)
          : '',
    );
    _icon = existing?.icon ?? WalletIcon.wallet;
    _color = existing?.color ?? WalletColor.blue;
    _includeInTotal = existing?.includeInTotal ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    final store = context.read<GameStore>();
    final name = _nameController.text.trim();
    final initialBalance = parseRupiahDigits(_balanceController.text) ?? 0;
    try {
      if (_isEditing) {
        await store.updateWallet(
          widget.existing!.copyWith(
            name: name,
            initialBalance: initialBalance,
            icon: _icon,
            color: _color,
            includeInTotal: _includeInTotal,
          ),
        );
      } else {
        await store.createWallet(
          name: name,
          initialBalance: initialBalance,
          icon: _icon,
          color: _color,
          includeInTotal: _includeInTotal,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Bad state: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _confirmDelete() async {
    if (_isSubmitting || !_isEditing || !widget.canDelete) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Dompet?'),
        content: Text(
          'Transaksi di "${widget.existing!.name}" akan dipindahkan ke dompet lain yang tersisa.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Hapus')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isSubmitting = true);
    try {
      await context.read<GameStore>().deleteWallet(widget.existing!.id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus dompet. Coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        child: ResponsiveBody(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEditing ? 'Ubah Dompet / Rekening' : 'Tambah Dompet / Rekening',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close),
                      tooltip: 'Tutup',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  enabled: !_isSubmitting,
                  maxLength: 30,
                  decoration: InputDecoration(
                    labelText: 'Nama Dompet / Rekening',
                    prefixIcon: Icon(_icon.icon),
                    counterText: '',
                  ),
                  validator: Validators.validateWalletName,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _balanceController,
                  enabled: !_isSubmitting,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [RupiahInputFormatter(maxDigits: 12)],
                  decoration: const InputDecoration(
                    labelText: 'Saldo Awal',
                    prefixText: 'Rp ',
                    hintText: '0',
                  ),
                  validator: Validators.validateInitialBalance,
                ),
                const SizedBox(height: 16),
                Text('Pilih Ikon', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                WalletIconPicker(selected: _icon, enabled: !_isSubmitting, onSelected: (v) => setState(() => _icon = v)),
                const SizedBox(height: 16),
                Text('Pilih Warna', style: theme.textTheme.labelLarge),
                const SizedBox(height: 4),
                WalletColorPicker(selected: _color, enabled: !_isSubmitting, onSelected: (v) => setState(() => _color = v)),
                const SizedBox(height: 12),
                Material(
                  color: game.surfaceInput,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: SwitchListTile(
                    value: _includeInTotal,
                    onChanged: _isSubmitting ? null : (v) => setState(() => _includeInTotal = v),
                    title: Text('Sertakan di Saldo Utama', style: theme.textTheme.titleSmall),
                    subtitle: const Text('Saldo dompet ini dihitung ke total saldo utama.'),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _isSubmitting ? null : _save,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  child: Text(_isEditing ? 'Simpan Perubahan' : 'Tambah Dompet'),
                ),
                if (_isEditing && widget.canDelete) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _isSubmitting ? null : _confirmDelete,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: game.monsterHpText,
                      side: BorderSide(color: game.monsterHpText, width: 1.5),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus Dompet'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
