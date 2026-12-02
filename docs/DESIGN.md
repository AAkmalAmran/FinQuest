# DESIGN.md

Design system for **FinQuest: Pahlawan Finansial**. All team members must follow this document so the UI stays consistent. If something here conflicts with `PRD.md`, flag it and update both in the same change. Code rules (architecture, naming, language) live in `AGENTS.md`.

## 1. Principles

1. **Finance side feels stable and trustworthy:** Deep green, warm parchment surfaces, and clear tabular numbers.
2. **Game side feels rewarding (Habitica-inspired Pixel RPG):** Crisp 16-bit pixel art sprites, sharp pixel borders, gold for coins/EXP, crimson/purple HP bars, used intentionally so the game HUD feels tactile without hurting financial readability.
3. **Material 3 first:** Use standard M3 components and customize shapes, borders, and colors globally through `app_theme.dart`, not per widget.
4. **Light and dark themes are both required** and share one unified definition.
5. **Localization:** All UI text is Indonesian (`id_ID`). Code, identifiers, and comments are English.

## 2. Brand & Extended RPG Palette

### 2.1 Core Brand Palette

| Name | Hex | Role |
| --- | --- | --- |
| Forest | `#2F6B3F` | Primary, seed color |
| Sage | `#7FB77E` | Secondary container, neutral status |
| Gold | `#F7C85C` | Tertiary, coin & EXP reward accent |
| Cream | `#FFF6C0` | Quest card & victory dialog tint |

Palette source: Color Hunt palette `2f6b3f7fb77ef7c85cfff6c0`.

### 2.2 Extended RPG & Surface Palette (Habitica-Inspired)

| Name | Hex | Role |
| --- | --- | --- |
| Parchment | `#FAF6E8` | Light mode main surface background (replaces stark white) |
| Crimson HP | `#C62828` | Hero HP bar fill & overspend damage highlight |
| Boss Purple | `#6A359C` | Monster Boros HP bar fill |
| Arcane Blue | `#1E6FA8` | Attack buff (`+50 ATK`) badge & quest timer accent |
| Ink Border | `#1B1C18` | Crisp 2px pixel frame outline (Light Mode) |

## 3. Mapping To Material 3

| Palette color | Theme slot | Use for |
| --- | --- | --- |
| Forest `#2F6B3F` | `primary`, `seedColor` | Main button (*Catat Tabungan*), app bar, active tab, key links |
| Parchment `#FAF6E8` | `surface` (Light) | Main screen background in light mode |
| Sage `#7FB77E` | `secondaryContainer` | Status chips, budget progress track, neutral badges |
| Gold `#F7C85C` | `tertiary` & `GameColors.expBar` | Gold coin icon, EXP bar fill, reward highlights |
| Cream `#FFF6C0` | `GameColors.questCard` | Quest mission card background, victory dialog accent |
| Crimson HP `#C62828` | `GameColors.heroHp` | Hero HP bar fill & low HP / penalty warning |
| Boss Purple `#6A359C` | `GameColors.monsterHp` | Monster Boros HP bar fill |
| Arcane Blue `#1E6FA8` | `GameColors.attackBuff` | Attack buff badge (`+50 ATK`) & buff active indicator |

Paired "on" colors (text and icons placed on top):

| Slot | Light mode on-color | Hex |
| --- | --- | --- |
| `primary` | `onPrimary` | `#FFFFFF` |
| `surface` (Parchment) | `onSurface` | `#1B1C18` |
| `secondaryContainer` | `onSecondaryContainer` | `#102A18` |
| `tertiary` | `onTertiary` | `#3A2A00` |
| `questCard` (Cream) | `onQuestCard` | `#1B1C18` |
| `heroHp` / `monsterHp` / `attackBuff` | White | `#FFFFFF` |

## 4. Contrast Rules (Measured, WCAG)

Ratios below were calculated from the hex values. Normal text needs **4.5:1** or more; large text and UI components need **3:1** or more.

| Pair | Ratio | Verdict |
| --- | --- | --- |
| White on Forest (`#2F6B3F`) | 6.37 | OK for all text |
| `#1B1C18` on Parchment (`#FAF6E8`) | 15.82 | OK for all text |
| Forest (`#2F6B3F`) on Parchment (`#FAF6E8`) | 5.89 | OK for all text |
| `#102A18` on Sage (`#7FB77E`) | 6.57 | OK for all text |
| `#3A2A00` on Gold (`#F7C85C`) | 8.85 | OK for all text |
| `#3A2A00` on Cream (`#FFF6C0`) | 12.70 | OK for all text |
| `#1B1C18` on Cream (`#FFF6C0`) | 15.66 | OK for all text |
| Forest (`#2F6B3F`) on Cream (`#FFF6C0`) | 5.82 | OK for all text |
| White on Crimson HP (`#C62828`) | 5.62 | OK for all text |
| White on Boss Purple (`#6A359C`) | 8.07 | OK for all text |
| White on Arcane Blue (`#1E6FA8`) | 5.39 | OK for all text |
| Arcane Blue (`#1E6FA8`) on Parchment (`#FAF6E8`) | 4.98 | OK for all text |
| Gold on Forest | 4.06 | Large text and icons only |
| White on Sage | 2.34 | FAIL, never use |
| Gold on white or Parchment | 1.57 | FAIL, never use for text or icons on a light surface |
| Forest on `#121212` | 2.94 | FAIL, do not use raw Forest as primary in dark mode |
| Gold on `#121212` | 11.93 | OK |
| Sage on `#121212` | 8.01 | OK |

Rules that follow from this:
1. Never put white text on Sage. Use `onSecondaryContainer`.
2. Never draw a Gold icon or text directly on a white, Parchment, or light surface. Place it on a dark or Forest background, or put dark text (`#3A2A00`) on a Gold fill.
3. Gold on Forest is allowed only for icons and large text (for example a coin icon in the app bar).
4. In dark mode, do not use raw Forest as `primary` (see 5.1).

## 5. Theme Implementation

All theming lives in one file: `lib/theme/app_theme.dart`. No other file may define colors, borders, or text styles.

### 5.1 Light and dark schemes

1. **Light mode:** Generate the scheme from the Forest seed, pin the brand colors, and set `surface` to Parchment (`#FAF6E8`).
2. **Dark mode:** Generate the scheme from the same seed and do **not** pin Forest. `fromSeed` produces a lighter green primary that is readable on dark surfaces. Pin only Gold as `tertiary`.
3. **Pixel Shape Overrides:** Override `CardThemeData`, `FilledButtonThemeData`, `OutlinedButtonThemeData`, and `DialogThemeData` globally to use `4px` corner radius and `2px` solid outlines.

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const forest = Color(0xFF2F6B3F);
  static const sage = Color(0xFF7FB77E);
  static const gold = Color(0xFFF7C85C);
  static const cream = Color(0xFFFFF6C0);
  static const parchment = Color(0xFFFAF6E8);
}

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.forest,
      onPrimary: Colors.white,
      surface: AppColors.parchment,
      onSurface: const Color(0xFF1B1C18),
      secondaryContainer: AppColors.sage,
      onSecondaryContainer: const Color(0xFF102A18),
      tertiary: AppColors.gold,
      onTertiary: const Color(0xFF3A2A00),
    );
    return _build(scheme, const GameColors.light());
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      brightness: Brightness.dark,
    ).copyWith(
      tertiary: AppColors.gold,
      onTertiary: const Color(0xFF3A2A00),
    );
    return _build(scheme, const GameColors.dark());
  }

  static ThemeData _build(ColorScheme scheme, GameColors game) {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();
    final pixelDisplayFont = GoogleFonts.pixelifySans();

    final textTheme = baseTextTheme.copyWith(
      headlineMedium: pixelDisplayFont.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: pixelDisplayFont.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: pixelDisplayFont.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ).apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    final pixelShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(4),
      side: BorderSide(color: game.pixelBorder, width: 2),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: pixelShape,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: pixelShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          side: BorderSide(color: game.pixelBorder, width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: pixelShape,
      ),
      extensions: <ThemeExtension<dynamic>>[game],
    );
  }
}
```

### 5.2 Game-specific colors (theme extension)

Colors that have no Material slot (quest card, EXP bar, coin, Hero HP, Monster HP, Attack Buff, and pixel frame border) live in `GameColors` so widgets never hardcode them.

```dart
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
        onQuestCard = const Color(0xFF1B1C18),
        expBar = AppColors.gold,
        coin = AppColors.gold,
        heroHp = const Color(0xFFC62828),
        monsterHp = const Color(0xFF6A359C),
        attackBuff = const Color(0xFF1E6FA8),
        pixelBorder = const Color(0xFF1B1C18);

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
```

Access from a widget:

```dart
final game = Theme.of(context).extension<GameColors>()!;
final scheme = Theme.of(context).colorScheme;
```

### 5.3 Wiring in the app

```dart
MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: ThemeMode.system, // or the user's saved choice
  // ...
);
```

## 6. Usage Rules

1. Never write `Color(0xFF...)` or `Colors.xyz` inside a widget. Use `Theme.of(context).colorScheme`, `GameColors`, or `AppColors` only inside `app_theme.dart`.
2. Never hardcode `TextStyle` colors or arbitrary font families. Use `Theme.of(context).textTheme` and let it inherit the right on-color.
3. Use the semantic slot, not the raw color. Example: `colorScheme.primary`, not `AppColors.forest`.
4. Do not invent new brand colors. If a new color is needed, propose it by editing this file and `app_theme.dart` in the same change.
5. Error states and overspend penalties use `colorScheme.error` / `GameColors.heroHp`. Do not use gold or sage for errors.
6. Do not rely on color alone to convey meaning (for example overspend vs safe). Always include an icon or explicit text label.

## 7. Component Guidelines & Pixel RPG Art Direction

| Component | Style |
| --- | --- |
| **Pixel Frame & Hard Shadow** | All main cards (`Card`) and primary buttons use `4px` rounded corners, a `2px` solid `GameColors.pixelBorder` outline, and an optional hard drop shadow (`BoxShadow(color: game.pixelBorder, offset: Offset(3, 3), blurRadius: 0)`). |
| **Character & Monster Sprites** | Use 16-bit / 32-bit pixel art sprites (`assets/images/...`) for *Pahlawan Hemat* and *Monster Boros* (`kopi`, `belanja`, `ongkir`). Always render with `filterQuality: FilterQuality.none` so pixel edges stay crisp without blurring. |
| **Main button (*Catat Tabungan*)** | `FilledButton`, `primary` background, `onPrimary` text, pixel border. |
| **Secondary action (*Catat Pengeluaran*)** | `OutlinedButton` with `2px` border or `FilledButton.tonal`. |
| **App bar and headers** | `primary` (Forest in light mode) with title in `onPrimary` using `headlineSmall` (`Pixelify Sans`). |
| **Active tab and nav** | M3 `NavigationBar` with `primary` indicator and crisp pixel-style icons. |
| **Hero HP bar** | `GameColors.heroHp` fill inside a `2px` bordered rectangular track, paired with numeric label (e.g., `HP 85/100`). |
| **Monster HP bar** | `GameColors.monsterHp` fill inside a `2px` bordered rectangular track, paired with monster name and numeric HP. |
| **EXP bar** | `GameColors.expBar` fill on a muted track, paired with `LV.` badge and XP numbers. |
| **Gold coin icon** | `GameColors.coin`, placed on a dark or Forest background only (never on Parchment/white). |
| **Attack buff badge** | `GameColors.attackBuff` fill with white text (e.g., `+50 ATK`). |
| **Quest mission card** | `Card` with `GameColors.questCard` background, `onQuestCard` text, and `2px` pixel border. |
| **Victory dialog** | Cream (`questCard`) background, `2px` pixel border, Forest pixel title, Gold coin/star sprite. |
| **Layered Hero Avatar (`HeroAvatar`)** | `Stack` of identical-canvas transparent PNG layers (`base_body` → `armor` → `hair` → `headgear` → `weapon`) inside a `2px` `GameColors.pixelBorder` frame (`4px` radius), always rendered with `filterQuality: FilterQuality.none`. |
| **Avatar Shop Sheet (`AvatarShopSheet`)** | Scrollable modal bottom sheet with live `HeroAvatar` preview, Gold balance badge (`tertiary` fill + `onTertiary` text per WCAG), M3 `ChoiceChip` slot filters, and `2px` bordered item cards with explicit Indonesian status labels (*"Dipakai"*, *"Pakai"*, harga Gold, *"Gold kurang"*). |

## 8. Typography And Spacing

1. **Dual-Font Pairing:**
   * **Display & RPG HUD (`Pixelify Sans`):** Used for screen headers, Hero/Monster names, `LV.` badges, HP/EXP counters, and floating battle numbers (`+50 ATK`, `-20 HP`).
   * **Financial Data & Body (`Plus Jakarta Sans`):** Used for transaction descriptions, daily budget categories, news article summaries, and input fields.
2. **Tabular Currency Formatting:** Money is displayed as `Rp 50.000` (Rupiah, `id_ID` locale, integer only per NFR-07/NFR-08) using `fontFeatures: [FontFeature.tabularFigures()]` so numbers align vertically in lists.
3. **Spacing & Touch Targets:** Spacing uses multiples of `4` (`4, 8, 12, 16, 24, 32`). Standard screen padding is `16`. Touch targets must be at least `48 x 48` logical pixels.

## 9. Motion And Feedback

1. Game events (XP gain, level up, HP loss, coin earned, monster hit) get short, snappy feedback (`150` to `400 ms`, non-blocking), such as brief sprite shake or floating pixel damage text.
2. Level up and monster defeat use the Victory Dialog with the Cream accent. Do not stack multiple dialogs.
3. Respect the system reduce-motion setting (`MediaQuery.disableAnimationsOf(context)`) where practical.

## 10. States

Every screen must define these states, with short Indonesian copy:

| State | Requirement |
| --- | --- |
| **Loading** | Pixel-styled or M3 progress indicator; UI stays responsive. |
| **Empty** | Friendly message with a clear next action (e.g., *"Belum ada transaksi. Catat sekarang!"*). |
| **Error** | Short Indonesian message plus a *"Coba Lagi"* retry action; never expose a raw stack trace. |

## 11. Review Checklist (Before Merging UI Work)

1. No hardcoded colors, borders, or text styles inside widget files.
2. Verified in both Light Mode (Parchment `#FAF6E8`) and Dark Mode.
3. All text and icon pairs meet the WCAG contrast table in Section 4.
4. Gold is never placed on a light/Parchment surface for text or icons.
5. Pixel art sprites use `filterQuality: FilterQuality.none`.
6. Loading, empty, and error states exist with Indonesian copy.
7. UI strings are Indonesian and centralized per `AGENTS.md`.
8. Layout handles larger system text scales without overflow and fits small phone widths (`360dp`).