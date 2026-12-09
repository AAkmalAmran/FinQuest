import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('food', 'Makanan & Minuman', Icons.restaurant_outlined, 50000),
  transport('transport', 'Transportasi', Icons.directions_bus_outlined, 20000),
  entertainment('entertainment', 'Hiburan', Icons.movie_outlined, 30000),
  shopping('shopping', 'Belanja', Icons.shopping_bag_outlined, 50000),
  other('other', 'Lainnya', Icons.category_outlined, 30000);

  const ExpenseCategory(
    this.key,
    this.label,
    this.icon,
    this.defaultLimit,
  );

  final String key;
  final String label;
  final IconData icon;
  final int defaultLimit;

  static ExpenseCategory fromKey(String key) {
    return ExpenseCategory.values.firstWhere(
      (item) => item.key == key,
      orElse: () => ExpenseCategory.other,
    );
  }
}

class Budget {
  const Budget({
    required this.category,
    required this.dailyLimit,
  });

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      category: ExpenseCategory.fromKey(map['category'] as String),
      dailyLimit: (map['daily_limit'] as num).toInt(),
    );
  }

  final ExpenseCategory category;
  final int dailyLimit;

  Budget copyWith({int? dailyLimit}) {
    return Budget(
      category: category,
      dailyLimit: dailyLimit ?? this.dailyLimit,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'category': category.key,
      'daily_limit': dailyLimit,
    };
  }
}
