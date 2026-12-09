import 'package:flutter/material.dart';

enum EquipmentSlot {
  armor('Armor', Icons.shield_outlined),
  headgear('Helm & Topi', Icons.face_retouching_natural),
  weapon('Senjata', Icons.gavel_outlined);

  const EquipmentSlot(this.label, this.icon);

  final String label;
  final IconData icon;
}

class EquipmentItem {
  const EquipmentItem({
    required this.id,
    required this.name,
    required this.slot,
    required this.price,
    required this.assetPath,
    required this.description,
    this.bonusAtk = 0,
    this.shieldPercent = 0,
  });

  final String id;
  final String name;
  final EquipmentSlot slot;
  final int price;
  final String assetPath;
  final String description;
  final int bonusAtk;
  final int shieldPercent;

  String get statSummary {
    final parts = <String>[];
    if (bonusAtk > 0) parts.add('+$bonusAtk Bonus ATK');
    if (shieldPercent > 0) parts.add('+$shieldPercent% Tameng');
    if (parts.isEmpty) return 'Kosmetik';
    return parts.join(' • ');
  }
}

class EquipmentCatalog {
  static const String baseBodyPrimaryAsset =
      'assets/images/avatar/body_default.png';
  static const String baseBodyFallbackAsset =
      'assets/images/avatar/body1.png';

  static const List<String> starterItemIds = [
    'armor_tunic',
    'headgear_bandana',
    'weapon_wooden_shield',
  ];

  static const List<EquipmentItem> items = [
    EquipmentItem(
      id: 'armor_tunic',
      name: 'Tunik Kurir Pemula',
      slot: EquipmentSlot.armor,
      price: 0,
      assetPath: 'assets/images/avatar/armor_tunic.png',
      description: 'Pakaian dasar hemat warna krem & cokelat.',
      shieldPercent: 5,
    ),
    EquipmentItem(
      id: 'armor_leather',
      name: 'Rompi Kulit Penjelajah',
      slot: EquipmentSlot.armor,
      price: 150,
      assetPath: 'assets/images/avatar/armor_leather.png',
      description: 'Rompi kulit tangguh pelindung anggaran harian.',
      shieldPercent: 15,
    ),
    EquipmentItem(
      id: 'armor_royal_gold',
      name: 'Zirah Ksatria Emas',
      slot: EquipmentSlot.armor,
      price: 700,
      assetPath: 'assets/images/avatar/armor_royal_gold.png',
      description: 'Zirah berlapis emas untuk pahlawan penabung sejati.',
      bonusAtk: 15,
      shieldPercent: 30,
    ),
    EquipmentItem(
      id: 'headgear_bandana',
      name: 'Ikat Kepala Petualang',
      slot: EquipmentSlot.headgear,
      price: 0,
      assetPath: 'assets/images/avatar/headgear_bandana.png',
      description: 'Bandana merah petualang penambah semangat menabung.',
      bonusAtk: 5,
    ),
    EquipmentItem(
      id: 'headgear_hood',
      name: 'Tudung Penjaga Hutan',
      slot: EquipmentSlot.headgear,
      price: 250,
      assetPath: 'assets/images/avatar/headgear_hood.png',
      description: 'Tudung rimba bagi pengatur anggaran disiplin.',
      bonusAtk: 10,
      shieldPercent: 10,
    ),
    EquipmentItem(
      id: 'headgear_knight_helm',
      name: 'Helm Ksatria Bersayap',
      slot: EquipmentSlot.headgear,
      price: 500,
      assetPath: 'assets/images/avatar/headgear_knight_helm.png',
      description: 'Helm baja gagah dengan hiasan sayap emas.',
      bonusAtk: 20,
      shieldPercent: 20,
    ),
    EquipmentItem(
      id: 'weapon_wooden_shield',
      name: 'Perisai Kayu Hemat',
      slot: EquipmentSlot.weapon,
      price: 0,
      assetPath: 'assets/images/avatar/weapon_wooden_shield.png',
      description: 'Perisai kayu bundar untuk menahan godaan jajan.',
      shieldPercent: 10,
    ),
    EquipmentItem(
      id: 'weapon_coin_sword',
      name: 'Pedang Koin Perunggu',
      slot: EquipmentSlot.weapon,
      price: 200,
      assetPath: 'assets/images/avatar/weapon_coin_sword.png',
      description: 'Pedang pendek bergagang emas dari hasil menabung.',
      bonusAtk: 25,
    ),
    EquipmentItem(
      id: 'weapon_golden_blade',
      name: 'Pedang Sultan & Perisai Emas',
      slot: EquipmentSlot.weapon,
      price: 800,
      assetPath: 'assets/images/avatar/weapon_golden_blade.png',
      description: 'Set pedang dan perisai emas penakluk Monster Boros.',
      bonusAtk: 50,
      shieldPercent: 15,
    ),
  ];

  static EquipmentItem? findById(String? id) {
    if (id == null) return null;
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  static List<EquipmentItem> bySlot(EquipmentSlot slot) {
    return items.where((item) => item.slot == slot).toList();
  }
}
