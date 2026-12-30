import 'dart:convert';
import 'dart:math';

import '../providers/game_rules.dart';
import 'equipment_item.dart';

class GameState {
  const GameState({
    required this.heroName,
    required this.gold,
    required this.exp,
    required this.level,
    required this.attackBuff,
    required this.hp,
    required this.maxHp,
    required this.currentMonsterId,
    required this.isAdventureComplete,
    required this.lastRegenDate,
    required this.reminderEnabled,
    required this.equippedHair,
    required this.equippedHeadgear,
    required this.equippedArmor,
    required this.equippedWeapon,
    required this.ownedItems,
    this.themeMode = 'system',
  });

  factory GameState.initial(String todayDateKey) {
    return GameState(
      heroName: 'Pahlawan Hemat',
      gold: 0,
      exp: 0,
      level: 1,
      attackBuff: 0,
      hp: 100,
      maxHp: 100,
      currentMonsterId: 'kopi',
      isAdventureComplete: false,
      lastRegenDate: todayDateKey,
      reminderEnabled: false,
      equippedHair: null,
      equippedHeadgear: 'headgear_bandana',
      equippedArmor: 'armor_tunic',
      equippedWeapon: 'weapon_wooden_shield',
      ownedItems: EquipmentCatalog.starterItemIds,
      themeMode: 'system',
    );
  }

  factory GameState.fromMap(Map<String, dynamic> map) {
    final rawOwned = map['owned_items'];
    List<String> parsedOwned;
    if (rawOwned is List) {
      parsedOwned = rawOwned.map((e) => e.toString()).toList();
    } else if (rawOwned is String && rawOwned.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawOwned) as List<dynamic>;
        parsedOwned = decoded.map((e) => e.toString()).toList();
      } catch (_) {
        parsedOwned = List<String>.from(EquipmentCatalog.starterItemIds);
      }
    } else {
      parsedOwned = List<String>.from(EquipmentCatalog.starterItemIds);
    }

    for (final starter in EquipmentCatalog.starterItemIds) {
      if (!parsedOwned.contains(starter)) {
        parsedOwned.add(starter);
      }
    }

    return GameState(
      heroName: (map['hero_name'] as String?) ?? 'Pahlawan Hemat',
      gold: (map['gold'] as num?)?.toInt() ?? 0,
      exp: (map['exp'] as num?)?.toInt() ?? 0,
      level: (map['level'] as num?)?.toInt() ?? 1,
      attackBuff: (map['attack_buff'] as num?)?.toInt() ?? 0,
      hp: (map['hp'] as num?)?.toInt() ?? 100,
      maxHp: (map['max_hp'] as num?)?.toInt() ?? 100,
      currentMonsterId: (map['current_monster_id'] as String?) ?? 'kopi',
      isAdventureComplete:
          map['is_adventure_complete'] == 1 || map['is_adventure_complete'] == true,
      lastRegenDate: (map['last_regen_date'] as String?) ?? '',
      reminderEnabled:
          map['reminder_enabled'] == 1 || map['reminder_enabled'] == true,
      equippedHair: map['equipped_hair'] as String?,
      equippedHeadgear: map['equipped_headgear'] as String?,
      equippedArmor: map['equipped_armor'] as String?,
      equippedWeapon: map['equipped_weapon'] as String?,
      ownedItems: List<String>.unmodifiable(parsedOwned),
      themeMode: _normalizeThemeMode(map['theme_mode'] as String?),
    );
  }

  static String _normalizeThemeMode(String? raw) {
    return switch (raw) {
      'light' => 'light',
      'dark' => 'dark',
      _ => 'system',
    };
  }

  final String heroName;
  final int gold;
  final int exp;
  final int level;
  final int attackBuff;
  final int hp;
  final int maxHp;
  final String currentMonsterId;
  final bool isAdventureComplete;
  final String lastRegenDate;
  final bool reminderEnabled;
  final String? equippedHair;
  final String? equippedHeadgear;
  final String? equippedArmor;
  final String? equippedWeapon;
  final List<String> ownedItems;
  final String themeMode;

  int get expIntoLevel => exp % 100;

  int get equipmentBonusAtk {
    var total = 0;
    for (final id in [equippedArmor, equippedHeadgear, equippedWeapon]) {
      total += EquipmentCatalog.findById(id)?.bonusAtk ?? 0;
    }
    return total;
  }

  int get shieldPercent {
    var total = 0;
    for (final id in [equippedArmor, equippedHeadgear, equippedWeapon]) {
      total += EquipmentCatalog.findById(id)?.shieldPercent ?? 0;
    }
    return min(GameRules.maxShieldPercent, total);
  }

  GameState copyWith({
    String? heroName,
    int? gold,
    int? exp,
    int? level,
    int? attackBuff,
    int? hp,
    int? maxHp,
    String? currentMonsterId,
    bool? isAdventureComplete,
    String? lastRegenDate,
    bool? reminderEnabled,
    Object? equippedHair = _sentinel,
    Object? equippedHeadgear = _sentinel,
    Object? equippedArmor = _sentinel,
    Object? equippedWeapon = _sentinel,
    List<String>? ownedItems,
    String? themeMode,
  }) {
    return GameState(
      heroName: heroName ?? this.heroName,
      gold: gold ?? this.gold,
      exp: exp ?? this.exp,
      level: level ?? this.level,
      attackBuff: attackBuff ?? this.attackBuff,
      hp: hp ?? this.hp,
      maxHp: maxHp ?? this.maxHp,
      currentMonsterId: currentMonsterId ?? this.currentMonsterId,
      isAdventureComplete: isAdventureComplete ?? this.isAdventureComplete,
      lastRegenDate: lastRegenDate ?? this.lastRegenDate,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      equippedHair: identical(equippedHair, _sentinel)
          ? this.equippedHair
          : equippedHair as String?,
      equippedHeadgear: identical(equippedHeadgear, _sentinel)
          ? this.equippedHeadgear
          : equippedHeadgear as String?,
      equippedArmor: identical(equippedArmor, _sentinel)
          ? this.equippedArmor
          : equippedArmor as String?,
      equippedWeapon: identical(equippedWeapon, _sentinel)
          ? this.equippedWeapon
          : equippedWeapon as String?,
      ownedItems: ownedItems ?? this.ownedItems,
      themeMode: themeMode == null ? this.themeMode : _normalizeThemeMode(themeMode),
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': 1,
      'hero_name': heroName,
      'gold': gold,
      'exp': exp,
      'level': level,
      'attack_buff': attackBuff,
      'hp': hp,
      'max_hp': maxHp,
      'current_monster_id': currentMonsterId,
      'is_adventure_complete': isAdventureComplete ? 1 : 0,
      'last_regen_date': lastRegenDate,
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'equipped_hair': equippedHair,
      'equipped_headgear': equippedHeadgear,
      'equipped_armor': equippedArmor,
      'equipped_weapon': equippedWeapon,
      'owned_items': jsonEncode(ownedItems),
      'theme_mode': themeMode,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'hero_name': heroName,
      'gold': gold,
      'exp': exp,
      'level': level,
      'attack_buff': attackBuff,
      'hp': hp,
      'max_hp': maxHp,
      'current_monster_id': currentMonsterId,
      'is_adventure_complete': isAdventureComplete,
      'last_regen_date': lastRegenDate,
      'reminder_enabled': reminderEnabled,
      'equipped_hair': equippedHair,
      'equipped_headgear': equippedHeadgear,
      'equipped_armor': equippedArmor,
      'equipped_weapon': equippedWeapon,
      'owned_items': ownedItems,
    };
  }
}

const Object _sentinel = Object();
