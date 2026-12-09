class Monster {
  const Monster({
    required this.id,
    required this.name,
    required this.description,
    required this.maxHp,
    required this.currentHp,
    required this.assetImagePath,
    required this.sortOrder,
  });

  factory Monster.fromMap(Map<String, dynamic> map) {
    final id = map['id'] as String;
    final rawDesc = map['description'] as String?;
    return Monster(
      id: id,
      name: map['name'] as String,
      description: (rawDesc != null && rawDesc.isNotEmpty)
          ? rawDesc
          : _defaultDescriptionFor(id),
      maxHp: (map['max_hp'] as num).toInt(),
      currentHp: (map['current_hp'] as num).toInt(),
      assetImagePath: map['asset_image_path'] as String,
      sortOrder: (map['sort_order'] as num).toInt(),
    );
  }

  final String id;
  final String name;
  final String description;
  final int maxHp;
  final int currentHp;
  final String assetImagePath;
  final int sortOrder;

  bool get isDefeated => currentHp <= 0;

  Monster copyWith({
    int? currentHp,
  }) {
    return Monster(
      id: id,
      name: name,
      description: description,
      maxHp: maxHp,
      currentHp: currentHp ?? this.currentHp,
      assetImagePath: assetImagePath,
      sortOrder: sortOrder,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'max_hp': maxHp,
      'current_hp': currentHp,
      'asset_image_path': assetImagePath,
      'sort_order': sortOrder,
    };
  }

  Map<String, dynamic> toSyncJson() {
    return {
      'id': id,
      'current_hp': currentHp,
    };
  }

  static String _defaultDescriptionFor(String id) {
    return switch (id) {
      'kopi' => 'Suka menggoda beli kopi Rp 45.000 tiap sore!',
      'belanja' => 'Membisikkan diskon tanggal kembar setiap malam!',
      'sushi' => 'Mengajak jajan all-you-can-eat di akhir pekan!',
      _ => 'Monster godaan pengeluaran boros!',
    };
  }
}
