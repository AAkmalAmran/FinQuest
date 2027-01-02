import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/wallet.dart';

typedef WalletCardPalette = ({Color fill, Color fillEnd, Color foreground});

class AppColors {
  static const royalPurple = Color(0xFF5E35B1);
  static const royalPurpleDeep = Color(0xFF4527A0);
  static const lavenderContainer = Color(0xFFEDE7F6);
  static const lavenderScaffold = Color(0xFFF4F2F8);
  static const surfaceCard = Color(0xFFFAF8FD);
  static const surfaceInput = Color(0xFFEFEBF5);
  static const textPrimary = Color(0xFF1C1B22);
  static const textSecondary = Color(0xFF6E6A7C);
  static const outlineSubtle = Color(0xFFE2DCEB);

  static const primaryDark = Color(0xFFB39DDB);
  static const appBarDark = Color(0xFF311B92);
  static const scaffoldDark = Color(0xFF121117);
  static const surfaceCardDark = Color(0xFF1E1C26);
  static const surfaceInputDark = Color(0xFF2A2735);
  static const textSecondaryDark = Color(0xFFB3AEC2);
  static const outlineDark = Color(0xFF3A3649);

  /// Accessible gradient fills paired with white foreground (>= 4.5:1 WCAG).
  static WalletCardPalette walletPalette(
    WalletColor color,
    Brightness brightness,
  ) {
    final isDark = brightness == Brightness.dark;
    return switch (color) {
      WalletColor.blue => (
          fill: isDark ? const Color(0xFF1565C0) : const Color(0xFF1565C0),
          fillEnd: isDark ? const Color(0xFF0D47A1) : const Color(0xFF0D47A1),
          foreground: Colors.white,
        ),
      WalletColor.green => (
          fill: isDark ? const Color(0xFF2E7D32) : const Color(0xFF2E7D32),
          fillEnd: isDark ? const Color(0xFF1B5E20) : const Color(0xFF1B5E20),
          foreground: Colors.white,
        ),
      WalletColor.amber => (
          fill: isDark ? const Color(0xFFB45309) : const Color(0xFFB45309),
          fillEnd: isDark ? const Color(0xFF92400E) : const Color(0xFF92400E),
          foreground: Colors.white,
        ),
      WalletColor.pink => (
          fill: isDark ? const Color(0xFFC2185B) : const Color(0xFFC2185B),
          fillEnd: isDark ? const Color(0xFF880E4F) : const Color(0xFF880E4F),
          foreground: Colors.white,
        ),
      WalletColor.purple => (
          fill: isDark ? const Color(0xFF6A1B9A) : const Color(0xFF7B1FA2),
          fillEnd: isDark ? const Color(0xFF4A148C) : const Color(0xFF5E35B1),
          foreground: Colors.white,
        ),
      WalletColor.cyan => (
          fill: isDark ? const Color(0xFF0E7490) : const Color(0xFF0E7490),
          fillEnd: isDark ? const Color(0xFF155E75) : const Color(0xFF155E75),
          foreground: Colors.white,
        ),
      WalletColor.slate => (
          fill: isDark ? const Color(0xFF475569) : const Color(0xFF475569),
          fillEnd: isDark ? const Color(0xFF334155) : const Color(0xFF334155),
          foreground: Colors.white,
        ),
      WalletColor.teal => (
          fill: isDark ? const Color(0xFF0F766E) : const Color(0xFF0F766E),
          fillEnd: isDark ? const Color(0xFF115E59) : const Color(0xFF115E59),
          foreground: Colors.white,
        ),
    };
  }
}

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.royalPurple,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.royalPurple,
      onPrimary: Colors.white,
      primaryContainer: AppColors.lavenderContainer,
      onPrimaryContainer: AppColors.royalPurpleDeep,
      surface: AppColors.surfaceCard,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      surfaceContainerHighest: AppColors.surfaceInput,
      outline: AppColors.outlineSubtle,
      outlineVariant: AppColors.outlineSubtle,
    );
    return _build(
      scheme,
      const GameColors.light(),
      scaffoldBackground: AppColors.lavenderScaffold,
      appBarBackground: AppColors.royalPurple,
      appBarForeground: Colors.white,
    );
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.royalPurple,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.primaryDark,
      onPrimary: AppColors.scaffoldDark,
      primaryContainer: AppColors.appBarDark,
      onPrimaryContainer: AppColors.lavenderContainer,
      surface: AppColors.surfaceCardDark,
      onSurface: Colors.white,
      onSurfaceVariant: AppColors.textSecondaryDark,
      surfaceContainerHighest: AppColors.surfaceInputDark,
      outline: AppColors.outlineDark,
      outlineVariant: AppColors.outlineDark,
    );
    return _build(
      scheme,
      const GameColors.dark(),
      scaffoldBackground: AppColors.scaffoldDark,
      appBarBackground: AppColors.appBarDark,
      appBarForeground: Colors.white,
    );
  }

  static BoxDecoration softCardDecoration(
    BuildContext context, {
    Color? color,
    Border? border,
    double radius = 18,
  }) {
    final game = Theme.of(context).extension<GameColors>()!;
    return BoxDecoration(
      color: color ?? game.surfaceCard,
      borderRadius: BorderRadius.circular(radius),
      border: border,
      boxShadow: [
        BoxShadow(
          color: game.cardShadow,
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static ThemeData _build(
    ColorScheme scheme,
    GameColors game, {
    required Color scaffoldBackground,
    required Color appBarBackground,
    required Color appBarForeground,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
    ).textTheme;

    TextStyle? jakarta(
      TextStyle? style, {
      double? fontSize,
      FontWeight? fontWeight,
      Color? color,
    }) {
      return GoogleFonts.plusJakartaSans(
        textStyle: style,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      );
    }

    final textTheme = base
        .copyWith(
          displayLarge: jakarta(base.displayLarge),
          displayMedium: jakarta(base.displayMedium),
          displaySmall: jakarta(base.displaySmall),
          headlineLarge: jakarta(base.headlineLarge, fontWeight: FontWeight.w700),
          headlineMedium: jakarta(
            base.headlineMedium,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
          headlineSmall: jakarta(
            base.headlineSmall,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          titleLarge: jakarta(
            base.titleLarge,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: jakarta(
            base.titleMedium,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
          titleSmall: jakarta(
            base.titleSmall,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          bodyLarge: jakarta(
            base.bodyLarge,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          bodyMedium: jakarta(
            base.bodyMedium,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
          bodySmall: jakarta(
            base.bodySmall,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: scheme.onSurfaceVariant,
          ),
          labelLarge: jakarta(
            base.labelLarge,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          labelMedium: jakarta(
            base.labelMedium,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          labelSmall: jakarta(
            base.labelSmall,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        )
        .apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        toolbarHeight: 56,
        backgroundColor: appBarBackground,
        foregroundColor: appBarForeground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: jakarta(
          base.titleLarge,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: appBarForeground,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: game.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          side: BorderSide(color: game.outlineSubtle, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: game.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: game.surfaceCard,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: game.surfaceInput,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        side: BorderSide(color: game.outlineSubtle),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: game.surfaceCard,
        indicatorColor: scheme.primaryContainer,
        elevation: 4,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return textTheme.labelMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            );
          }
          return textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: scheme.primary);
          }
          return IconThemeData(color: scheme.onSurfaceVariant);
        }),
      ),
      extensions: <ThemeExtension<dynamic>>[game],
    );
  }
}

@immutable
class GameColors extends ThemeExtension<GameColors> {
  const GameColors({
    required this.surfaceCard,
    required this.surfaceInput,
    required this.outlineSubtle,
    required this.progressTrack,
    required this.cardShadow,
    required this.heroHpFill,
    required this.heroHpText,
    required this.monsterHpFill,
    required this.monsterHpText,
    required this.goldBadgeFill,
    required this.goldBadgeText,
    required this.xpBadgeFill,
    required this.xpBadgeText,
    required this.buffBadgeFill,
    required this.buffBadgeText,
    required this.monsterStageBg,
    required this.onMonsterStage,
    required this.buttonDisabledFill,
    required this.buttonDisabledText,
    required this.savingActionFill,
    required this.onSavingAction,
    required this.damageBadgeFill,
    required this.onDamageBadge,
  });

  const GameColors.light()
      : surfaceCard = AppColors.surfaceCard,
        surfaceInput = AppColors.surfaceInput,
        outlineSubtle = AppColors.outlineSubtle,
        progressTrack = const Color(0xFFE6E2EE),
        cardShadow = const Color(0x142A1B4D),
        heroHpFill = const Color(0xFF4CAF50),
        heroHpText = const Color(0xFF2E7D32),
        monsterHpFill = const Color(0xFFE53935),
        monsterHpText = const Color(0xFFD32F2F),
        goldBadgeFill = const Color(0xFFFFF3D1),
        goldBadgeText = const Color(0xFF9A5B00),
        xpBadgeFill = const Color(0xFFE3F2FD),
        xpBadgeText = const Color(0xFF1565C0),
        buffBadgeFill = const Color(0xFFFFF4CC),
        buffBadgeText = const Color(0xFFA15C00),
        monsterStageBg = const Color(0xFF141318),
        onMonsterStage = Colors.white,
        buttonDisabledFill = const Color(0xFFE0DCE6),
        buttonDisabledText = const Color(0xFF8E8A99),
        savingActionFill = const Color(0xFF2E7D32),
        onSavingAction = Colors.white,
        damageBadgeFill = const Color(0xFFC62828),
        onDamageBadge = Colors.white;

  const GameColors.dark()
      : surfaceCard = AppColors.surfaceCardDark,
        surfaceInput = AppColors.surfaceInputDark,
        outlineSubtle = AppColors.outlineDark,
        progressTrack = const Color(0xFF4A4460),
        cardShadow = const Color(0x40000000),
        heroHpFill = const Color(0xFF66BB6A),
        heroHpText = const Color(0xFFA5D6A7),
        monsterHpFill = const Color(0xFFEF5350),
        monsterHpText = const Color(0xFFFF8A80),
        goldBadgeFill = const Color(0xFF3D3014),
        goldBadgeText = const Color(0xFFFFD54F),
        xpBadgeFill = const Color(0xFF162B45),
        xpBadgeText = const Color(0xFF90CAF9),
        buffBadgeFill = const Color(0xFF3D2E12),
        buffBadgeText = const Color(0xFFFFCA28),
        monsterStageBg = const Color(0xFF141318),
        onMonsterStage = Colors.white,
        buttonDisabledFill = const Color(0xFF2D2A38),
        buttonDisabledText = const Color(0xFF8E8A99),
        savingActionFill = const Color(0xFF66BB6A),
        onSavingAction = AppColors.scaffoldDark,
        damageBadgeFill = const Color(0xFFFF8A80),
        onDamageBadge = AppColors.scaffoldDark;

  final Color surfaceCard;
  final Color surfaceInput;
  final Color outlineSubtle;
  final Color progressTrack;
  final Color cardShadow;
  final Color heroHpFill;
  final Color heroHpText;
  final Color monsterHpFill;
  final Color monsterHpText;
  final Color goldBadgeFill;
  final Color goldBadgeText;
  final Color xpBadgeFill;
  final Color xpBadgeText;
  final Color buffBadgeFill;
  final Color buffBadgeText;
  final Color monsterStageBg;
  final Color onMonsterStage;
  final Color buttonDisabledFill;
  final Color buttonDisabledText;

  /// Fill for the "Catat Tabungan" action (>= 4.5:1 with [onSavingAction]).
  final Color savingActionFill;
  final Color onSavingAction;

  /// Fill for hero damage feedback pills (>= 4.5:1 with [onDamageBadge]).
  final Color damageBadgeFill;
  final Color onDamageBadge;

  @override
  GameColors copyWith({
    Color? surfaceCard,
    Color? surfaceInput,
    Color? outlineSubtle,
    Color? progressTrack,
    Color? cardShadow,
    Color? heroHpFill,
    Color? heroHpText,
    Color? monsterHpFill,
    Color? monsterHpText,
    Color? goldBadgeFill,
    Color? goldBadgeText,
    Color? xpBadgeFill,
    Color? xpBadgeText,
    Color? buffBadgeFill,
    Color? buffBadgeText,
    Color? monsterStageBg,
    Color? onMonsterStage,
    Color? buttonDisabledFill,
    Color? buttonDisabledText,
    Color? savingActionFill,
    Color? onSavingAction,
    Color? damageBadgeFill,
    Color? onDamageBadge,
  }) {
    return GameColors(
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceInput: surfaceInput ?? this.surfaceInput,
      outlineSubtle: outlineSubtle ?? this.outlineSubtle,
      progressTrack: progressTrack ?? this.progressTrack,
      cardShadow: cardShadow ?? this.cardShadow,
      heroHpFill: heroHpFill ?? this.heroHpFill,
      heroHpText: heroHpText ?? this.heroHpText,
      monsterHpFill: monsterHpFill ?? this.monsterHpFill,
      monsterHpText: monsterHpText ?? this.monsterHpText,
      goldBadgeFill: goldBadgeFill ?? this.goldBadgeFill,
      goldBadgeText: goldBadgeText ?? this.goldBadgeText,
      xpBadgeFill: xpBadgeFill ?? this.xpBadgeFill,
      xpBadgeText: xpBadgeText ?? this.xpBadgeText,
      buffBadgeFill: buffBadgeFill ?? this.buffBadgeFill,
      buffBadgeText: buffBadgeText ?? this.buffBadgeText,
      monsterStageBg: monsterStageBg ?? this.monsterStageBg,
      onMonsterStage: onMonsterStage ?? this.onMonsterStage,
      buttonDisabledFill: buttonDisabledFill ?? this.buttonDisabledFill,
      buttonDisabledText: buttonDisabledText ?? this.buttonDisabledText,
      savingActionFill: savingActionFill ?? this.savingActionFill,
      onSavingAction: onSavingAction ?? this.onSavingAction,
      damageBadgeFill: damageBadgeFill ?? this.damageBadgeFill,
      onDamageBadge: onDamageBadge ?? this.onDamageBadge,
    );
  }

  @override
  GameColors lerp(ThemeExtension<GameColors>? other, double t) {
    if (other is! GameColors) return this;
    return GameColors(
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceInput: Color.lerp(surfaceInput, other.surfaceInput, t)!,
      outlineSubtle: Color.lerp(outlineSubtle, other.outlineSubtle, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      heroHpFill: Color.lerp(heroHpFill, other.heroHpFill, t)!,
      heroHpText: Color.lerp(heroHpText, other.heroHpText, t)!,
      monsterHpFill: Color.lerp(monsterHpFill, other.monsterHpFill, t)!,
      monsterHpText: Color.lerp(monsterHpText, other.monsterHpText, t)!,
      goldBadgeFill: Color.lerp(goldBadgeFill, other.goldBadgeFill, t)!,
      goldBadgeText: Color.lerp(goldBadgeText, other.goldBadgeText, t)!,
      xpBadgeFill: Color.lerp(xpBadgeFill, other.xpBadgeFill, t)!,
      xpBadgeText: Color.lerp(xpBadgeText, other.xpBadgeText, t)!,
      buffBadgeFill: Color.lerp(buffBadgeFill, other.buffBadgeFill, t)!,
      buffBadgeText: Color.lerp(buffBadgeText, other.buffBadgeText, t)!,
      monsterStageBg: Color.lerp(monsterStageBg, other.monsterStageBg, t)!,
      onMonsterStage: Color.lerp(onMonsterStage, other.onMonsterStage, t)!,
      buttonDisabledFill:
          Color.lerp(buttonDisabledFill, other.buttonDisabledFill, t)!,
      buttonDisabledText:
          Color.lerp(buttonDisabledText, other.buttonDisabledText, t)!,
      savingActionFill:
          Color.lerp(savingActionFill, other.savingActionFill, t)!,
      onSavingAction: Color.lerp(onSavingAction, other.onSavingAction, t)!,
      damageBadgeFill: Color.lerp(damageBadgeFill, other.damageBadgeFill, t)!,
      onDamageBadge: Color.lerp(onDamageBadge, other.onDamageBadge, t)!,
    );
  }
}
