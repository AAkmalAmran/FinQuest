# DESIGN.md

Design system for **FinQuest: Pahlawan Finansial**, synchronized with the Stitch visual specification (`docs/stitch/stitch_finquest_pixel_finance_tracker/finquest_pahlawan_finansial/DESIGN.md`) and adapted for Flutter Material 3 (`app/lib/core/theme/app_theme.dart`). All team members must follow this document so the UI stays consistent across all screens. If something here conflicts with `docs/PRD.md`, flag it and update both in the same change. Code rules (architecture, naming, language) live in `AGENTS.md`.

---

## 1. Brand & Style

This design system powers a Habitica-inspired 16-bit Pixel RPG personal finance tracker built on Material 3, localized for Indonesian (`id_ID`) users. It balances two distinct emotional registers:

- **Financial Stability & Trust:** Deep forest green, warm parchment surfaces, and tabular numerals keep budgets, balances, and transaction logs calm, legible, and grounded.
- **Rewarding 16-Bit RPG Tactility:** Crisp pixel art sprites, `2px` ink borders, `3px` hard drop shadows, and vibrant gold/crimson/purple HUD elements make saving money feel like defeating monsters and earning loot.

The visual style blends **Corporate / Modern (Material 3)** structure with **Tactile / Retro 16-bit Pixel RPG** framing:

1. **Material 3 first:** Build on standard M3 primitives and customize shapes, borders, typography, and colors globally through `app/lib/core/theme/app_theme.dart`, never ad-hoc per widget.
2. **Light and dark themes required:** Default to **Light Mode** on warm Parchment (`#FAF6E8` / `#FDF9EB`) rather than stark white, while supporting full **Dark Mode** from the same unified theme definition.
3. **Localization:** All user-facing UI text is Indonesian (`id_ID`). Code, identifiers, and comments are English.

---

## 2. Colors

### 2.1 Core Brand & RPG Anchors

Palette seed source: Color Hunt `2f6b3f7fb77ef7c85cfff6c0`, extended with Habitica-inspired RPG HUD accents.

| Name | Token | Hex | Role |
| :--- | :--- | :--- | :--- |
| **Forest** | `primary` (Light) / `primary-container` | `#2F6B3F` | Primary actions (*Catat Tabungan*), AppBar header, active navigation indicator, budget progress fill |
| **Deep Forest** | `deepForest` (Stitch `primary`) | `#135229` | High-contrast green text/accents on warm light surfaces (`+Rp` saving amounts, active tab text) |
| **Sage** | `secondaryContainer` | `#7FB77E` | Status chips (*"Semua"*, *"Sudah Diklaim"*, *"Target Aktif"*), budget badges, neutral indicators |
| **Gold** | `tertiary` / `GameColors.coin` / `expBar` | `#F7C85C` | Gold coin badges, `LV.` badge fill, EXP bar fill, reward highlights |
| **Parchment** | `surface` (Light) | `#FAF6E8` | Main screen background in Light Mode (warm parchment instead of stark white) |
| **Cream** | `GameColors.questCard` (`cream`) | `#FFF6C0` | Hero summary card, daily quest banner/cards, daily summary strip, and victory dialog tint |
| **Crimson HP** | `GameColors.heroHp` (`crimson-hp`) | `#C62828` | Hero HP bar fill, overspend damage highlights, `-Rp` expense accents, and secondary expense outline |
| **Boss Purple** | `GameColors.monsterHp` (`boss-purple`) | `#6A359C` | *Monster Boros* HP bar fill and monster HP counter |
| **Arcane Blue** | `GameColors.attackBuff` (`arcane-blue`) | `#1E6FA8` | Attack buff badges (`+50 ATK`, `+100 ATK`) and quest progress accents |
| **Ink Border** | `GameColors.pixelBorder` (`ink-border`) | `#1B1C18` | Crisp `2px` pixel frame outlines and `3px` hard drop shadows in Light Mode |

### 2.2 Stitch Material 3 Tonal & Surface Token Hierarchy (Light Mode)

| M3 / Stitch Token | Hex | Usage in Screens |
| :--- | :--- | :--- |
| `surface` / `parchment` | `#FAF6E8` | Default `Scaffold` background |
| `surfaceBright` (Stitch `surface`) | `#FDF9EB` | Bright parchment container & subtle icon button fill |
| `surfaceContainerLowest` | `#FFFFFF` | Monster battle card, transaction cards, input fields, HP bar tracks |
| `surfaceContainerLow` | `#F8F4E6` | Grouped section cards (e.g., Profile *Anggaran Harian* card) |
| `surfaceContainer` | `#F2EEE0` | Nested category rows, muted progress tracks, thumbnail placeholders |
| `surfaceContainerHigh` | `#ECE8DA` | Elevated sheet / secondary container fill |
| `surfaceContainerHighest` / `surfaceVariant` | `#E6E2D5` | Disabled reading-timer button, empty quest sword slots, muted tracks |
| `surfaceDim` | `#DEDACD` | Dimmed disabled elements and dividers |
| `onSurface` / `onBackground` | `#1B1C18` (`#1C1C14`) | Primary body and heading text on light/parchment/cream surfaces |
| `onSurfaceVariant` | `#414940` | Secondary metadata (timestamps, news source, `/ hari` subtitles, inactive nav tabs) |
| `outline` | `#717970` | Secondary muted separators and bullet dividers |
| `outlineVariant` | `#C0C9BE` | Subtle decorative borders when non-pixel framing is needed |
| `secondary` / `onSecondary` | `#356939` / `#FFFFFF` | Secondary accents |
| `secondaryContainer` / `onSecondaryContainer` | `#7FB77E` / `#102A18` | Sage status & filter chips (tonal soft variant: `#B6F1B3` / `#3B703E`) |
| `tertiary` / `onTertiary` | `#F7C85C` / `#3A2A00` | Gold pills, `LV.` badges, shop balance badge (warm fixed variants: `#EEC055` / `#FFDF9D` with `#251A00`; dark amber text on light surface: `#5C4300` / `#795A00`) |
| `error` / `onError` | `#BA1A1A` / `#FFFFFF` | Form validation errors and destructive actions |
| `errorContainer` / `onErrorContainer` | `#FFDAD6` / `#93000A` | Delete icon button tint and overspend warning banners |
| `inverseSurface` / `onInverseSurface` | `#323128` / `#F5F1E3` | SnackBars (`Transaksi dihapus` + *Urungkan*) |
| `inversePrimary` | `#96D5A0` | SnackBar action text (*Urungkan*) on dark `inverseSurface` |

### 2.3 Contrast Rules (Measured, WCAG AA)

Normal text requires **4.5:1** or higher; large text and UI components require **3:1** or higher.

| Pair | Ratio | Verdict |
| :--- | :--- | :--- |
| White (`#FFFFFF`) on Forest (`#2F6B3F`) | 6.37 | OK for all text |
| White (`#FFFFFF`) on Deep Forest (`#135229`) | 9.39 | OK for all text |
| `#1B1C18` on Parchment (`#FAF6E8` / `#FDF9EB`) | 15.82+ | OK for all text |
| Forest (`#2F6B3F`) on Parchment (`#FAF6E8`) | 5.89 | OK for all text |
| `#414940` (`onSurfaceVariant`) on Parchment (`#FAF6E8`) | 8.46 | OK for all text |
| `#102A18` on Sage (`#7FB77E`) | 6.57 | OK for all text |
| `#3A2A00` on Gold (`#F7C85C`) | 8.85 | OK for all text |
| `#251A00` on Warm Gold (`#EEC055` / `#FFDF9D`) | 10.40+ | OK for all text |
| `#5C4300` (Dark Amber) on Cream (`#FFF6C0`) | 7.65 | OK for all text |
| `#1B1C18` on Cream (`#FFF6C0`) | 15.66 | OK for all text |
| Forest (`#2F6B3F`) on Cream (`#FFF6C0`) | 5.82 | OK for all text |
| White (`#FFFFFF`) on Crimson HP (`#C62828`) | 5.62 | OK for all text |
| Crimson HP (`#C62828`) on White (`#FFFFFF`) | 5.62 | OK for all text |
| White (`#FFFFFF`) on Boss Purple (`#6A359C`) | 8.07 | OK for all text |
| White (`#FFFFFF`) on Arcane Blue (`#1E6FA8`) | 5.39 | OK for all text |
| Arcane Blue (`#1E6FA8`) on Parchment (`#FAF6E8`) | 4.98 | OK for all text |
| Gold (`#F7C85C`) on Forest (`#2F6B3F`) | 4.06 | Large text and icons only |
| White (`#FFFFFF`) on Sage (`#7FB77E`) | 2.34 | FAIL — never use |
| Gold (`#F7C85C`) on White or Parchment (`#FAF6E8`) | 1.57 | FAIL — never use for text or icons on a light surface |
| Forest (`#2F6B3F`) on Dark (`#121212`) | 2.94 | FAIL — do not pin raw Forest as `primary` in Dark Mode |
| Gold (`#F7C85C`) on Dark (`#121212`) | 11.93 | OK |
| Sage (`#7FB77E`) on Dark (`#121212`) | 8.01 | OK |

Mandatory contrast guardrails:

1. **Never place white text on Sage (`#7FB77E`).** Always pair Sage with `onSecondaryContainer` (`#102A18`).
2. **Never draw Gold (`#F7C85C`) text or icons directly on white, Parchment, or Cream surfaces.** Place Gold on a dark or Forest background, wrap it inside a `2px` ink-bordered Gold badge with dark text (`#3A2A00` / `#251A00`), or use dark amber (`#5C4300` / `#795A00`) for inline icons/labels on light cards.
3. **Gold on Forest** is allowed only for icons and large text (`>= 18sp` bold).
4. **In Dark Mode, do not pin raw Forest (`#2F6B3F`) as `primary`**; let `ColorScheme.fromSeed` generate the readable light-green primary (`#96D5A0` range).
5. **Never rely on color alone to convey meaning** (e.g., saving vs expense, safe vs overspent); always pair status colors with icons (`+`/`-`, shield, check) or explicit Indonesian labels.

---

## 3. Typography

FinQuest uses a dual-font pairing bundled locally in `app/pubspec.yaml` so typography renders identically 100% offline (`NFR2`):

- **Display & RPG HUD (`Pixelify Sans`, family `'PixelifySans'`):** Used for screen headers, AppBar titles, Hero and Monster names, `LV.` badges, HP/EXP counters, quest action titles, and floating battle damage tags (`+50 ATK`, `-50 HP`).
- **Financial Data & Body (`Plus Jakarta Sans`, family `'PlusJakartaSans'`):** Used for transaction descriptions, Rupiah amounts, daily budget categories, news summaries, input fields, and filter/navigation labels.

### 3.1 Stitch Typography Scale

| Stitch Token | Flutter `TextTheme` Slot | Font Family | Size | Weight | Line Height |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `headline-lg` | `headlineLarge` | `Pixelify Sans` | `32sp` (`26sp` mobile) | `700` (Bold) | `40px` (`1.25`) |
| `headline-md` (`headline-lg-mobile`) | `headlineMedium` | `Pixelify Sans` | `26sp` | `700` (Bold) | `32px` (`1.23`) |
| `headline-sm` | `headlineSmall` | `Pixelify Sans` | `22sp` | `700` (Bold) | `28px` (`1.27`) |
| `title-lg` | `titleLarge` | `Pixelify Sans` | `18sp` | `700` (Bold) | `24px` (`1.33`) |
| `title-md` | `titleMedium` | `Plus Jakarta Sans` | `16sp` | `700` (Bold) | `24px` (`1.50`) |
| `title-sm` | `titleSmall` | `Plus Jakarta Sans` | `14sp` | `700` (Bold) | `20px` (`1.43`) |
| `body-lg` | `bodyLarge` | `Plus Jakarta Sans` | `16sp` | `400` (Regular) | `24px` (`1.50`) |
| `body-md` | `bodyMedium` | `Plus Jakarta Sans` | `14sp` | `400` (Regular) | `20px` (`1.43`) |
| `body-sm` | `bodySmall` | `Plus Jakarta Sans` | `12sp` | `400` (Regular) | `16px` (`1.33`) |
| `label-lg` | `labelLarge` | `Plus Jakarta Sans` | `14sp` | `700` (Bold) | `20px` (`1.43`) |
| `label-md` | `labelMedium` | `Plus Jakarta Sans` | `12sp` | `700` (Bold) | `16px` (`1.33`) |
| `label-sm` | `labelSmall` | `Plus Jakarta Sans` | `11sp` | `700` (Bold) | `16px` (`1.45`) |

### 3.2 Tabular Currency Formatting

All currency values (formatted via `formatRupiah()` as `Rp 50.000` in `id_ID` locale, integer Rupiah only per `NFR7`/`NFR8`) MUST enable `const [FontFeature.tabularFigures()]` (`tabular-nums`) so digits align vertically in transaction lists, daily summaries, and budget bars.

---

## 4. Layout & Spacing

### 4.1 Spacing Scale (`4dp` Base Unit)

All padding, gaps, and margins snap to multiples of `4dp` to align cleanly with `2px` pixel borders and sprites:

| Stitch Token | Value | Typical Use |
| :--- | :--- | :--- |
| `space-xs` | `4dp` (`0.25rem`) | Tight label-to-bar gap, inline icon spacing |
| `space-sm` | `8dp` (`0.5rem`) | Chip row gap, dual-button grid gap, header pill gap |
| — | `12dp` (`0.75rem`) | Compact list card spacing |
| `space-md` / `gutter` / `margin` | `16dp` (`1.0rem`) | Standard screen horizontal margin, card internal padding, section gap |
| `space-lg` | `24dp` (`1.5rem`) | Tablet outer margin, major modal section separation |
| `space-xl` | `32dp` (`2.0rem`) | Empty-state hero spacing and bottom safe clearance |

### 4.2 Responsive Fluid Grid & `ResponsiveBody`

Every top-level screen wraps its content in `ResponsiveBody` (`maxWidth: 600` dp, horizontally centered) while adapting to the Stitch fluid grid tiers:

- **Mobile (`360dp–599dp`):** 4-column fluid grid with `16dp` outer margins and `16dp` gutters. Hero status, monster arena, budget strip, and quest cards stack vertically.
- **Tablet (`600dp–839dp`):** 8-column fluid grid with `24dp` outer margins and `16dp` gutters, centered within `ResponsiveBody` (`600dp` max width) so financial cards and forms never stretch awkwardly.
- **Desktop / Wide (`840dp+`):** 12-column fluid grid with `24dp` margins, constrained by `ResponsiveBody` (`600dp` max width) for comfortable financial reading.

Touch targets for all interactive controls (buttons, filter chips, list rows, switches, checkboxes) MUST be at least `48 x 48` dp (`minSize: Size(48, 48)`), with zero horizontal overflow on `360 x 640` dp screens and larger system text scales.

---

## 5. Elevation, Depth & Shapes

### 5.1 Elevation & Hard Pixel Shadows

Instead of soft Material blur shadows, FinQuest uses crisp pixel framing and solid hard drop shadows:

- **Zero Blur Elevation:** Set Material 3 `elevation: 0` (and `scrolledUnderElevation: 0`) on cards, AppBars, bottom sheets, and dialogs.
- **`2px` Pixel Borders:** Frame primary containers, cards, buttons, chips, HUD bars, and dialogs with a `2px` solid `GameColors.pixelBorder` (`#1B1C18` in Light Mode; `#8E9285` in Dark Mode).
- **`3px` Hard Drop Shadow:** Interactive cards and primary/secondary action buttons use an unblurred drop shadow (`BoxShadow(color: game.pixelBorder, offset: Offset(3, 3), blurRadius: 0)`). Micro badges, icon boxes, and filter chips use `1dp`–`2dp` hard shadows (`Offset(1, 1)` or `Offset(2, 2)`). On active press, interactive buttons may shift `Offset(2, 2)` and collapse the shadow for tactile 16-bit feedback.

### 5.2 Corner Radius Scale & Pixel Sprite Rendering

| Stitch Token | Radius | Usage |
| :--- | :--- | :--- |
| `sm` | `2dp` (`0.125rem`) | Micro log tags and thin inner progress bars |
| `DEFAULT` | `4dp` (`0.25rem`) | **Standard pixel radius** for all cards, buttons, dialogs, chips, HUD tracks, and input fields |
| `md` | `6dp` (`0.375rem`) | Medium inner badges |
| `lg` | `8dp` (`0.5rem`) | Modal bottom sheet top corners (paired with `2px` border) |
| `xl` | `12dp` (`0.75rem`) | Large dialog/sheet framing when needed |
| `full` | `9999dp` | Circular avatar icon button in top AppBar |

**Sprite Crispness Rule:** Every pixel art image (`monster_*.png`, `avatar/*.png`, pixel coin/sword icons) MUST render with `filterQuality: FilterQuality.none` (nearest-neighbor scaling) so pixel edges never blur.

---

## 6. Component Specifications

All components build on Material 3 primitives styled globally through `app_theme.dart`:

| Component | Specification |
| :--- | :--- |
| **AppBar & Headers** | `primary` (`#2F6B3F` Forest in Light Mode) background, `onPrimary` (`#FFFFFF`) title in `Pixelify Sans` (`headlineSmall` / `titleLarge`), `0` blur elevation, bottom `2px` `pixelBorder` (or `0 3px 0` hard border shadow). Optional header pills for Gold (`tertiary` fill + `onTertiary` text) and active buff (`attackBuff` fill + white text). |
| **Bottom Navigation (`NavigationBar`)** | 4 destinations (`Arena`, `Riwayat`, `Quest`, `Profil`) on `surface` background with top `pixelBorder` accent, `primary` active icon/indicator, `onSurfaceVariant` inactive items, labels in `labelSmall`. |
| **Primary Button (*Catat Tabungan*, *Baca & Klaim*)** | `FilledButton`, `primary` (`#2F6B3F`) fill, `onPrimary` (`#FFFFFF`) text (`labelLarge`), `4dp` radius, `2px` solid `pixelBorder`, `48dp` min height, `3px` hard drop shadow. |
| **Secondary Expense Button (*Catat Pengeluaran*)** | `OutlinedButton` (or custom M3 button) on `surfaceContainerLowest` (`#FFFFFF` in Light Mode), `2px` solid `GameColors.heroHp` (`#C62828`) or `pixelBorder` outline, `GameColors.heroHp` / `onSurface` label (`labelLarge`), `4dp` radius, `48dp` min height, `3px` hard drop shadow. |
| **Cards (Standard & Cream)** | `0` blur elevation, `4dp` radius, `2px` solid `pixelBorder`, `16dp` internal padding, `3px` hard drop shadow. Monster & transaction cards use `surfaceContainerLowest`; grouped settings cards use `surfaceContainerLow`; Hero summary, Quest mission cards, and daily summary banners use `GameColors.questCard` (`Cream` `#FFF6C0`) with `onQuestCard` (`#1B1C18`) text. |
| **Chips (Filter & Status)** | Active/status chips use `secondaryContainer` (`Sage` `#7FB77E`) fill with `onSecondaryContainer` (`#102A18`) text and `2px` `pixelBorder`; unselected filter chips use `surfaceContainerLowest` with `onSurface` text (`40dp`–`48dp` tap target). |
| **Transaction Lists** | Rendered via `ListView.builder`. Each row (`>= 48dp` height, `12dp`–`16dp` padding) displays category/saving icon box (`44x44dp`, `2px` border), title (`titleSmall`), category + time (`bodySmall` `tabularFigures`), and signed Rupiah amount (`titleMedium` bold `tabularFigures`: `+Rp` in `primary`, `-Rp` in `GameColors.heroHp`). |
| **Input Fields** | `4dp` rounded `OutlineInputBorder`, filled with `surfaceContainerLowest`, `2px` `pixelBorder` on focus, `error` (`#BA1A1A`) border on validation failure, `Plus Jakarta Sans` text, and explicit Indonesian labels/hints. |
| **Switches, Checkboxes & Radios** | Standard Material 3 controls tinted with `primary` (`#2F6B3F` Forest) active states and `>= 48 x 48` dp touch targets. |
| **RPG HUD Bars (`HpBar` & EXP)** | Rectangular `12dp`–`16dp` tracks (`surfaceContainerLowest` or `surfaceContainer`) with `2px` `pixelBorder` and `4dp` radius, filled with `GameColors.heroHp` (`#C62828`), `GameColors.monsterHp` (`#6A359C`), or `GameColors.expBar` (`#F7C85C`), always paired with `Pixelify Sans` numeric labels (e.g., `HP 85/100`, `HP Monster 180/300`, `LV. 5`). |
| **Attack Buff Badge** | `GameColors.attackBuff` (`#1E6FA8`) fill, `#FFFFFF` text (`+50 ATK`), `4dp` radius, `2px` `pixelBorder`. |
| **Victory & Level-Down Dialogs** | Non-dismissible `AlertDialog` with `4dp` radius and `2px` `pixelBorder`. Victory dialog uses `GameColors.questCard` (`Cream` `#FFF6C0`) tint, Forest `Pixelify Sans` title, and Gold reward summary (`+50 Gold`, `+50 EXP`). |
| **Layered Hero Avatar (`HeroAvatar`)** | `Stack` of identical-canvas transparent PNG layers (`base_body` -> `armor` -> `hair` -> `headgear` -> `weapon`) inside a `2px` `GameColors.pixelBorder` frame (`4dp` radius, `surfaceContainerLowest` backdrop), rendered with `filterQuality: FilterQuality.none`. |
| **Avatar Shop Sheet (`AvatarShopSheet`)** | Scrollable modal bottom sheet (`isScrollControlled: true`) with live `HeroAvatar` preview, Gold balance badge (`tertiary` fill + `onTertiary` text per WCAG), M3 `ChoiceChip` slot filters (`hair`, `headgear`, `armor`, `weapon`), and `2px` bordered 2-column item cards with Indonesian status labels (*"Dipakai"*, *"Pakai"*, Gold price, *"Gold belum cukup"*). |

---

## 7. Flutter Theme Implementation (`app/lib/core/theme/app_theme.dart`)

All colors, typography, component shapes, and `GameColors` live exclusively in `app/lib/core/theme/app_theme.dart`. No widget file may define raw `Color(0x...)` or `Colors.*` constants.

### 7.1 Light & Dark Schemes and Pixel Overrides

1. **Light mode:** Seed from `AppColors.forest` (`#2F6B3F`), pin the brand slots (`primary`, `secondaryContainer`, `tertiary`, `error`), and map the full Stitch warm parchment `surface` / `surfaceContainer*` hierarchy.
2. **Dark mode:** Seed from `AppColors.forest` with `Brightness.dark` and **do not pin raw Forest as `primary`** (`fromSeed` derives readable light-green primary `#96D5A0` range). Pin `AppColors.gold` (`#F7C85C`) as `tertiary` with dark `onTertiary` (`#3A2A00`).
3. **Offline fonts:** Reference `'PixelifySans'` and `'PlusJakartaSans'` bundled in `app/pubspec.yaml` (never import `google_fonts`, keeping `PRD.md` dependencies locked and `NFR2` 100% offline).

```dart
import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // Core Brand & RPG Anchors
  static const Color forest = Color(0xFF2F6B3F);
  static const Color deepForest = Color(0xFF135229);
  static const Color sage = Color(0xFF7FB77E);
  static const Color gold = Color(0xFFF7C85C);
  static const Color warmGold = Color(0xFFEEC055);
  static const Color darkAmber = Color(0xFF5C4300);
  static const Color cream = Color(0xFFFFF6C0);
  static const Color parchment = Color(0xFFFAF6E8);

  // Stitch Surface & Neutral Hierarchy (Light)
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

  // RPG Semantic Accents
  static const Color crimsonHp = Color(0xFFC62828);
  static const Color bossPurple = Color(0xFF6A359C);
  static const Color arcaneBlue = Color(0xFF1E6FA8);
  static const Color inkBorder = Color(0xFF1B1C18);
}

class AppTheme {
  const AppTheme._();

  static const String displayFontFamily = 'PixelifySans';
  static const String bodyFontFamily = 'PlusJakartaSans';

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
      headlineLarge: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 40 / 32,
      ),
      headlineMedium: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 32 / 26,
      ),
      headlineSmall: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 28 / 22,
      ),
      titleLarge: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 24 / 18,
      ),
      titleMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 24 / 16,
      ),
      titleSmall: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 20 / 14,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 20 / 14,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        height: 16 / 12,
      ),
      labelSmall: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 16 / 11,
      ),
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
      fontFamily: bodyFontFamily,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: scheme.onPrimary,
        ),
        shape: Border(
          bottom: BorderSide(color: game.pixelBorder, width: 2),
        ),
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        selectedColor: scheme.secondaryContainer,
        labelStyle: textTheme.labelMedium,
        side: BorderSide(color: game.pixelBorder, width: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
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
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 0,
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          side: BorderSide(color: game.pixelBorder, width: 2),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[game],
    );
  }
}
```

### 7.2 `GameColors` Theme Extension

RPG semantic tokens (Cream quest/hero cards, EXP bar, Gold coin, Hero HP, Monster HP, Attack Buff, pixel border, and `3px` hard shadow helper) live in `GameColors`:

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
        BoxShadow(
          color: pixelBorder,
          offset: Offset(offset, offset),
          blurRadius: 0,
        ),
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
```

### 7.3 Accessing & Wiring the Theme

In widgets:

```dart
final GameColors game = Theme.of(context).extension<GameColors>()!;
final ColorScheme scheme = Theme.of(context).colorScheme;
final TextTheme text = Theme.of(context).textTheme;
```

In `app/lib/main.dart`:

```dart
MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: ThemeMode.system,
  // ...
);
```

---

## 8. Usage Rules

1. Never write `Color(0xFF...)` or `Colors.*` inside widget files. Use `Theme.of(context).colorScheme`, `GameColors`, or `AppColors` (inside `app_theme.dart` only).
2. Never hardcode arbitrary font families or ad-hoc `TextStyle` colors. Derive styles from `Theme.of(context).textTheme` and add `FontFeature.tabularFigures()` for currency/timer numbers.
3. Prefer semantic slots (`scheme.primary`, `scheme.surfaceContainerLowest`, `game.questCard`, `game.heroHp`) over raw palette names.
4. Do not invent new brand colors. Any token change must update both `docs/DESIGN.md` and `app/lib/core/theme/app_theme.dart` in the same commit.
5. Error states and overspend penalties use `scheme.error` / `game.heroHp`. Never use Gold or Sage for error feedback.

---

## 9. Motion, Feedback & Screen States

### 9.1 Motion & Tactile Feedback

1. Game events (monster hit, HP loss, EXP/Gold gain, quest claim) trigger short, non-blocking feedback (`150ms`–`400ms`), such as a brief sprite tilt/scale, floating pixel damage tag (`-50 HP`), or `2dp` button press shift.
2. Monster defeat and Hero HP depletion (`0 HP`) display a single modal dialog (`Cream` Victory Dialog or Level-Down Dialog). Never stack multiple dialogs.
3. Respect system accessibility preferences (`MediaQuery.disableAnimationsOf(context)`) where practical.

### 9.2 Required Screen States (Indonesian Copy)

Every data-driven screen must implement all three states:

| State | Requirement |
| :--- | :--- |
| **Loading** | Responsive M3 or pixel-framed progress indicator without blocking navigation. |
| **Empty** | Friendly Indonesian prompt with clear next step (e.g., *"Belum ada transaksi. Mulai catat di Arena!"*). |
| **Error** | Short Indonesian message plus a *"Coba Lagi"* retry button; never expose raw exceptions or stack traces. |

---

## 10. UI Review Checklist (Before Merging)

1. Zero hardcoded `Color(...)`, `Colors.*`, or custom borders outside `app/lib/core/theme/app_theme.dart`.
2. Verified in both Light Mode (Parchment `#FAF6E8` / `#FDF9EB`) and Dark Mode.
3. All foreground/background pairs pass the WCAG AA contrast table in Section 2.3 (no white on Sage; no Gold text/icons directly on white or Parchment).
4. Cards and primary/secondary action buttons apply `4dp` radius, `2px` `pixelBorder`, `0` blur elevation, and `3px` hard shadow (`game.pixelShadow()`).
5. All pixel sprites and `HeroAvatar` layers use `filterQuality: FilterQuality.none`.
6. Rupiah values use `formatRupiah()` (`id_ID`, integer only) with `FontFeature.tabularFigures()`.
7. Loading, Empty, and Error states exist with concise Indonesian copy.
8. Touch targets are `>= 48 x 48` dp, wrapped in `ResponsiveBody` (`600dp`), with zero overflow on `360 x 640` dp screens and larger system text scales.
