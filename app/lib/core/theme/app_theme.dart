import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color forest = Color(0xFF2F6B3F);
  static const Color deepForest = Color(0xFF135229);
  static const Color sage = Color(0xFF7FB77E);
  static const Color gold = Color(0xFFF7C85C);
  static const Color warmGold = Color(0xFFEEC055);
  static const Color darkAmber = Color(0xFF5C4300);
  static const Color cream = Color(0xFFFFF6C0);
  static const Color parchment = Color(0xFFFAF6E8);

  static const Color surfaceBright = Color(0xFFFDF9EB);
  static const Color surfaceDim = Color(0xFFDEDACD);
  static const Color surfaceLowest = Color(0xFFFFFFFF);
  static const Color surfaceLow = Color(0xFFF8F4E6);
  static const Color surfaceContainer = Color(0xFFF2EEE0);
  static const Color surfaceHigh = Color(0xFFECE8DA);
  static const Color surfaceHighest = Color(0xFFE6E2D5);
  static const Color onSurface = Color(0xFF1B1C18);
  static const Color onSurfaceVariant = Color(0xFF414940);
  static const Color outline = Color(0xFF717970);
  static const Color outlineVariant = Color(0xFFC0C9BE);

  static const Color crimsonHp = Color(0xFFC62828);
  static const Color bossPurple = Color(0xFF6A359C);
  static const Color arcaneBlue = Color(0xFF1E6FA8);
  static const Color inkBorder = Color(0xFF1B1C18);
}

class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.forest,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFB1F2BA),
      onPrimaryContainer: const Color(0xFF00210B),
      secondary: const Color(0xFF356939),
      onSecondary: Colors.white,
      secondaryContainer: AppColors.sage,
      onSecondaryContainer: const Color(0xFF102A18),
      tertiary: AppColors.gold,
      onTertiary: const Color(0xFF3A2A00),
      tertiaryContainer: const Color(0xFFFFDF9D),
      onTertiaryContainer: const Color(0xFF251A00),
      error: const Color(0xFFBA1A1A),
      onError: Colors.white,
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF93000A),
      surface: AppColors.parchment,
      onSurface: AppColors.onSurface,
      surfaceBright: AppColors.surfaceBright,
      surfaceDim: AppColors.surfaceDim,
      surfaceContainerLowest: AppColors.surfaceLowest,
      surfaceContainerLow: AppColors.surfaceLow,
      surfaceContainer: AppColors.surfaceContainer,
      surfaceContainerHigh: AppColors.surfaceHigh,
      surfaceContainerHighest: AppColors.surfaceHighest,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
      inverseSurface: const Color(0xFF323128),
      onInverseSurface: const Color(0xFFF5F1E3),
      inversePrimary: const Color(0xFF96D5A0),
    );
    return _build(scheme, const GameColors.light());
  }

  static ThemeData get dark {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      brightness: Brightness.dark,
    ).copyWith(
      tertiary: AppColors.gold,
      onTertiary: const Color(0xFF3A2A00),
    );
    return _build(scheme, const GameColors.dark());
  }

  static ThemeData _build(ColorScheme scheme, GameColors game) {
    final TextTheme textTheme = const TextTheme(
      headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 40 / 32),
      headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, height: 32 / 26),
      headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 28 / 22),
      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 24 / 18),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 24 / 16),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 20 / 14),
      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 24 / 16),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 20 / 14),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 16 / 12),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 20 / 14),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, height: 16 / 12),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, height: 16 / 11),
    ).apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    final RoundedRectangleBorder pixelShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(4),
      side: BorderSide(color: game.pixelBorder, width: 2),
    );

    final OutlineInputBorder inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: game.pixelBorder, width: 2),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        titleTextStyle: textTheme.headlineSmall?.copyWith(color: scheme.onPrimary),
        shape: Border(bottom: BorderSide(color: game.pixelBorder, width: 2)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLowest,
        shape: pixelShape,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: textTheme.labelLarge,
          shape: pixelShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: scheme.surfaceContainerLowest,
          foregroundColor: scheme.onSurface,
          textStyle: textTheme.labelLarge,
          side: BorderSide(color: game.pixelBorder, width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        backgroundColor: scheme.surface,
        shape: pixelShape,
      ),
      extensions: <ThemeExtension<dynamic>>[game],
    );
  }
}

@immutable
class GameColors extends ThemeExtension<GameColors> {
  const GameColors({
    required this.questCard,
    required this.onQuestCard,
    required this.expBar,
    required this.coin,
    required this.heroHp,
    required this.monsterHp,
    required this.attackBuff,
    required this.pixelBorder,
  });

  const GameColors.light()
    : questCard = AppColors.cream,
      onQuestCard = AppColors.inkBorder,
      expBar = AppColors.gold,
      coin = AppColors.gold,
      heroHp = AppColors.crimsonHp,
      monsterHp = AppColors.bossPurple,
      attackBuff = AppColors.arcaneBlue,
      pixelBorder = AppColors.inkBorder;

  const GameColors.dark()
    : questCard = const Color(0xFF3A3520),
      onQuestCard = const Color(0xFFF2EBC8),
      expBar = AppColors.gold,
      coin = AppColors.gold,
      heroHp = const Color(0xFFEF5350),
      monsterHp = const Color(0xFFBA68C8),
      attackBuff = const Color(0xFF4FC3F7),
      pixelBorder = const Color(0xFF8E9285);

  final Color questCard;
  final Color onQuestCard;
  final Color expBar;
  final Color coin;
  final Color heroHp;
  final Color monsterHp;
  final Color attackBuff;
  final Color pixelBorder;

  List<BoxShadow> pixelShadow([double offset = 3]) => <BoxShadow>[
    BoxShadow(color: pixelBorder, offset: Offset(offset, offset), blurRadius: 0),
  ];

  @override
  GameColors copyWith({
    Color? questCard,
    Color? onQuestCard,
    Color? expBar,
    Color? coin,
    Color? heroHp,
    Color? monsterHp,
    Color? attackBuff,
    Color? pixelBorder,
  }) {
    return GameColors(
      questCard: questCard ?? this.questCard,
      onQuestCard: onQuestCard ?? this.onQuestCard,
      expBar: expBar ?? this.expBar,
      coin: coin ?? this.coin,
      heroHp: heroHp ?? this.heroHp,
      monsterHp: monsterHp ?? this.monsterHp,
      attackBuff: attackBuff ?? this.attackBuff,
      pixelBorder: pixelBorder ?? this.pixelBorder,
    );
  }

  @override
  GameColors lerp(ThemeExtension<GameColors>? other, double t) {
    if (other is! GameColors) return this;
    return GameColors(
      questCard: Color.lerp(questCard, other.questCard, t)!,
      onQuestCard: Color.lerp(onQuestCard, other.onQuestCard, t)!,
      expBar: Color.lerp(expBar, other.expBar, t)!,
      coin: Color.lerp(coin, other.coin, t)!,
      heroHp: Color.lerp(heroHp, other.heroHp, t)!,
      monsterHp: Color.lerp(monsterHp, other.monsterHp, t)!,
      attackBuff: Color.lerp(attackBuff, other.attackBuff, t)!,
      pixelBorder: Color.lerp(pixelBorder, other.pixelBorder, t)!,
    );
  }
}
