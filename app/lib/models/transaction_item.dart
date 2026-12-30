import 'budget.dart';
import 'wallet.dart';

enum TransactionType {
  saving('saving', 'Tabungan'),
  expense('expense', 'Pengeluaran');

  const TransactionType(this.key, this.label);

  final String key;
  final String label;

  static TransactionType fromKey(String key) {
    return TransactionType.values.firstWhere(
      (item) => item.key == key,
      orElse: () => TransactionType.expense,
    );
  }
}

class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.description,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    required this.dateKey,
    this.walletId = Wallet.defaultWalletId,
  });

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    final type = TransactionType.fromKey(map['type'] as String);
    final rawCategory = map['category'] as String?;
    final rawWalletId = (map['wallet_id'] as String?)?.trim();
    return TransactionItem(
      id: map['id'] as String,
      description: map['description'] as String,
      amount: (map['amount'] as num).toInt(),
      type: type,
      category: type == TransactionType.expense && rawCategory != null
          ? ExpenseCategory.fromKey(rawCategory)
          : null,
      date: DateTime.parse(map['date'] as String),
      dateKey: map['date_key'] as String,
      walletId: (rawWalletId != null && rawWalletId.isNotEmpty)
          ? rawWalletId
          : Wallet.defaultWalletId,
    );
  }

  final String id;
  final String description;
  final int amount;
  final TransactionType type;
  final ExpenseCategory? category;
  final DateTime date;
  final String dateKey;
  final String walletId;

  TransactionItem copyWith({
    String? description,
    int? amount,
    Object? category = _sentinel,
    String? walletId,
  }) {
    return TransactionItem(
      id: id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      type: type,
      category: identical(category, _sentinel)
          ? this.category
          : category as ExpenseCategory?,
      date: date,
      dateKey: dateKey,
      walletId: walletId ?? this.walletId,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'type': type.key,
      'category': type == TransactionType.expense ? category?.key : null,
      'date': date.toIso8601String(),
      'date_key': dateKey,
      'wallet_id': walletId,
    };
  }
}

const Object _sentinel = Object();
