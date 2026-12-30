import 'package:flutter/material.dart';

enum WalletIcon {
  wallet('wallet', 'Dompet', Icons.account_balance_wallet_outlined),
  card('card', 'Kartu', Icons.credit_card_outlined),
  bank('bank', 'Bank', Icons.account_balance_outlined),
  ewallet('ewallet', 'E-Wallet', Icons.smartphone_outlined),
  savings('savings', 'Tabungan', Icons.savings_outlined);

  const WalletIcon(this.key, this.label, this.icon);

  final String key;
  final String label;
  final IconData icon;

  static WalletIcon fromKey(String key) {
    return WalletIcon.values.firstWhere(
      (item) => item.key == key,
      orElse: () => WalletIcon.wallet,
    );
  }
}

enum WalletColor {
  blue('blue', 'Biru'),
  green('green', 'Hijau'),
  amber('amber', 'Oranye'),
  pink('pink', 'Merah Muda'),
  purple('purple', 'Ungu'),
  cyan('cyan', 'Biru Muda'),
  slate('slate', 'Abu-abu'),
  teal('teal', 'Hijau Toska');

  const WalletColor(this.key, this.label);

  final String key;
  final String label;

  static WalletColor fromKey(String key) {
    return WalletColor.values.firstWhere(
      (item) => item.key == key,
      orElse: () => WalletColor.blue,
    );
  }
}

class Wallet {
  const Wallet({
    required this.id,
    required this.name,
    required this.initialBalance,
    required this.icon,
    required this.color,
    required this.includeInTotal,
    required this.sortOrder,
  });

  static const String defaultWalletId = 'default_wallet';
  static const int maxWallets = 10;

  factory Wallet.defaultWallet() {
    return const Wallet(
      id: defaultWalletId,
      name: 'Dompet Utama',
      initialBalance: 0,
      icon: WalletIcon.wallet,
      color: WalletColor.blue,
      includeInTotal: true,
      sortOrder: 0,
    );
  }

  factory Wallet.fromMap(Map<String, dynamic> map) {
    final rawInclude = map['include_in_total'];
    final includeInTotal = switch (rawInclude) {
      bool b => b,
      num n => n != 0,
      _ => true,
    };
    return Wallet(
      id: map['id'] as String,
      name: map['name'] as String,
      initialBalance: (map['initial_balance'] as num?)?.toInt() ?? 0,
      icon: WalletIcon.fromKey((map['icon_key'] as String?) ?? 'wallet'),
      color: WalletColor.fromKey((map['color_key'] as String?) ?? 'blue'),
      includeInTotal: includeInTotal,
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String name;
  final int initialBalance;
  final WalletIcon icon;
  final WalletColor color;
  final bool includeInTotal;
  final int sortOrder;

  Wallet copyWith({
    String? name,
    int? initialBalance,
    WalletIcon? icon,
    WalletColor? color,
    bool? includeInTotal,
    int? sortOrder,
  }) {
    return Wallet(
      id: id,
      name: name ?? this.name,
      initialBalance: initialBalance ?? this.initialBalance,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      includeInTotal: includeInTotal ?? this.includeInTotal,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'name': name,
      'initial_balance': initialBalance,
      'icon_key': icon.key,
      'color_key': color.key,
      'include_in_total': includeInTotal ? 1 : 0,
      'sort_order': sortOrder,
    };
  }

  Map<String, dynamic> toSyncJson() {
    return {
      'id': id,
      'name': name,
      'initial_balance': initialBalance,
      'icon_key': icon.key,
      'color_key': color.key,
      'include_in_total': includeInTotal,
      'sort_order': sortOrder,
    };
  }
}
