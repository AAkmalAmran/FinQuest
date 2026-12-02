---
name: 'FinQuest: Pahlawan Finansial'
colors:
  surface: '#fdf9eb'
  surface-dim: '#dedacd'
  surface-bright: '#fdf9eb'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f8f4e6'
  surface-container: '#f2eee0'
  surface-container-high: '#ece8da'
  surface-container-highest: '#e6e2d5'
  on-surface: '#1c1c14'
  on-surface-variant: '#414940'
  inverse-surface: '#323128'
  inverse-on-surface: '#f5f1e3'
  outline: '#717970'
  outline-variant: '#c0c9be'
  surface-tint: '#2e6a3e'
  primary: '#135229'
  on-primary: '#ffffff'
  primary-container: '#2f6b3f'
  on-primary-container: '#a9e9b2'
  inverse-primary: '#96d5a0'
  secondary: '#356939'
  on-secondary: '#ffffff'
  secondary-container: '#b6f1b3'
  on-secondary-container: '#3b703e'
  tertiary: '#5c4300'
  on-tertiary: '#ffffff'
  tertiary-container: '#795a00'
  on-tertiary-container: '#ffd474'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#b1f2ba'
  primary-fixed-dim: '#96d5a0'
  on-primary-fixed: '#00210b'
  on-primary-fixed-variant: '#125128'
  secondary-fixed: '#b6f1b3'
  secondary-fixed-dim: '#9bd599'
  on-secondary-fixed: '#002106'
  on-secondary-fixed-variant: '#1c5123'
  tertiary-fixed: '#ffdf9d'
  tertiary-fixed-dim: '#eec055'
  on-tertiary-fixed: '#251a00'
  on-tertiary-fixed-variant: '#5b4300'
  background: '#fdf9eb'
  on-background: '#1c1c14'
  surface-variant: '#e6e2d5'
  cream: '#FFF6C0'
  crimson-hp: '#C62828'
  boss-purple: '#6A359C'
  arcane-blue: '#1E6FA8'
  ink-border: '#1B1C18'
typography:
  headline-lg:
    fontFamily: Pixelify Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
  headline-lg-mobile:
    fontFamily: Pixelify Sans
    fontSize: 26px
    fontWeight: '700'
    lineHeight: 32px
  headline-md:
    fontFamily: Pixelify Sans
    fontSize: 26px
    fontWeight: '700'
    lineHeight: 32px
  headline-sm:
    fontFamily: Pixelify Sans
    fontSize: 22px
    fontWeight: '700'
    lineHeight: 28px
  title-lg:
    fontFamily: Pixelify Sans
    fontSize: 18px
    fontWeight: '700'
    lineHeight: 24px
  title-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '700'
    lineHeight: 24px
  title-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '700'
    lineHeight: 20px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '700'
    lineHeight: 20px
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '700'
    lineHeight: 16px
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 11px
    fontWeight: '700'
    lineHeight: 16px
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

This design system powers a Habitica-inspired 16-bit Pixel RPG personal finance tracker built on Material 3, localized for Indonesian (`id_ID`) users. It balances two distinct emotional registers:

- **Financial Stability & Trust:** Deep forest green, warm parchment surfaces, and tabular numerals keep budgets, balances, and transaction logs calm, legible, and grounded.
- **Rewarding 16-Bit RPG Tactility:** Crisp pixel art sprites, 2px ink borders, 3px hard drop shadows, and vibrant gold/crimson/purple HUD elements make saving money feel like defeating monsters and earning loot.

The visual style blends **Corporate / Modern (Material 3)** structure with **Tactile / Retro 16-bit Pixel RPG** framing. Standard Material 3 components provide accessible, predictable interaction patterns, while global theme overrides apply 4px corners, crisp 2px pixel borders, and hard-edged shadows.

## Colors

The palette pairs a grounded natural finance scheme with high-contrast RPG HUD accents, defaulting to **Light Mode** on a warm Parchment (`#FAF6E8`) surface rather than stark white.

- **Primary (`#2F6B3F` Forest):** Used for primary actions (*Catat Tabungan*), app bars, active navigation indicators, and key links. Paired with `#FFFFFF` (`onPrimary`).
- **Secondary (`#7FB77E` Sage):** Used as `secondaryContainer` for status chips, budget progress tracks, and neutral badges. Paired with `#102A18` (`onSecondaryContainer`). Never place white text on Sage.
- **Tertiary (`#F7C85C` Gold):** Reserved for coin icons, EXP bar fills, and reward highlights. Paired with `#3A2A00` (`onTertiary`). Never place Gold text or icons directly on Parchment or white surfaces; place Gold on Forest or dark backgrounds, or use dark `#3A2A00` text on a Gold fill.
- **Neutral (`#FAF6E8` Parchment):** Main screen background in Light Mode, paired with `#1B1C18` (`onSurface`).
- **Named RPG Colors:**
  - `cream` (`#FFF6C0`): Quest mission card background and victory dialog tint, paired with `#1B1C18`.
  - `crimson-hp` (`#C62828`): Hero HP bar fill, overspend damage highlights, and error states, paired with `#FFFFFF`.
  - `boss-purple` (`#6A359C`): Monster Boros HP bar fill, paired with `#FFFFFF`.
  - `arcane-blue` (`#1E6FA8`): Attack buff badges (`+50 ATK`) and quest timer accents, paired with `#FFFFFF`.
  - `ink-border` (`#1B1C18`): Crisp 2px pixel frame outlines and hard drop shadows in Light Mode.

All color pairs must meet WCAG AA contrast (4.5:1 for normal text, 3:1 for large text and UI components). Never rely on color alone to convey meaning; always pair status colors with icons or explicit Indonesian labels.

## Typography

This design system uses a dual-font pairing to separate RPG game HUD elements from financial data:

- **Display & RPG HUD (`Pixelify Sans`):** Used for screen headers, app bar titles, Hero and Monster names, `LV.` badges, HP/EXP counters, and floating battle numbers (`+50 ATK`, `-20 HP`).
- **Financial Data & Body (`Plus Jakarta Sans`):** Used for transaction descriptions, daily budget categories, input fields, and action labels.

All currency values (formatted as `Rp 50.000` in `id_ID` locale, integer only) must enable `tabularFigures` (`fontVariantNumeric: tabular-nums`) so numbers align vertically in transaction lists and budget summaries.

## Layout & Spacing

The layout follows a **fluid grid** built on a 4px (`0.25rem`) base unit (`4, 8, 12, 16, 24, 32`), ensuring crisp alignment with pixel borders and sprites.

- **Mobile (360dp–599dp):** 4-column fluid grid with `16px` (`1rem`) outer margins and `16px` (`1rem`) gutters. Cards and quest panels stack vertically.
- **Tablet (600dp–839dp):** 8-column fluid grid with `24px` (`1.5rem`) outer margins and `16px` (`1rem`) gutters, allowing two-column card pairing for Hero/Monster HUDs and transaction lists.
- **Desktop (840dp+):** 12-column fluid grid with `24px` (`1.5rem`) margins, constrained to a comfortable reading width for financial tables.

All interactive touch targets (buttons, chips, list items, checkboxes) must maintain a minimum size of `48 x 48` logical pixels. Layouts must accommodate larger system text scales without horizontal overflow on `360dp` screens.

## Elevation & Depth

Instead of soft Material elevation shadows, this design system uses **crisp pixel framing and hard drop shadows** to create a tactile 16-bit RPG feel:

- **Zero Blur Elevation:** Standard Material 3 `elevation` is set to `0` on cards and dialogs.
- **2px Pixel Borders:** Primary containers, cards, buttons, and dialogs are framed with a `2px` solid `#1B1C18` (`ink-border`) outline.
- **3px Hard Drop Shadow:** Interactive cards and primary action buttons use a solid, unblurred drop shadow (`offset: (3px, 3px), blurRadius: 0, color: #1B1C18`) to lift elements off the Parchment surface.

## Shapes

UI elements use a **Soft (`4px` / `0.25rem`)** corner radius across cards, buttons, dialogs, and input fields. This slight rounding softens the 2px pixel borders without losing the crisp, retro 16-bit silhouette.

Pixel art sprites (Hero, *Monster Boros* variants, coins, and status icons) must always be rendered with nearest-neighbor scaling (`filterQuality: FilterQuality.none`) so pixel edges remain sharp.

## Components

All components are built on Material 3 primitives and styled globally through the theme:

- **Buttons:**
  - *Primary (`FilledButton`):* `Forest` (`#2F6B3F`) background, `#FFFFFF` text, `4px` radius, `2px` solid `#1B1C18` border, `48px` minimum height, and optional `3px` hard drop shadow. Used for *Catat Tabungan*.
  - *Secondary (`OutlinedButton` / `FilledButton.tonal`):* `2px` solid `#1B1C18` border, `4px` radius, `48px` minimum height. Used for *Catat Pengeluaran*.
- **Cards:** `0` elevation, `4px` radius, `2px` solid `#1B1C18` border, `16px` internal padding. Quest mission cards use `Cream` (`#FFF6C0`) background with `#1B1C18` text.
- **Chips:** Use `Sage` (`#7FB77E`) `secondaryContainer` fill with `#102A18` text and `2px` pixel border for status and category filters.
- **Lists:** Transaction rows use `Plus Jakarta Sans` with `tabularFigures` for `Rp` amounts, `16px` horizontal padding, and `48px` minimum row height.
- **Input Fields:** `4px` rounded outline with `2px` `#1B1C18` border on focus, `Plus Jakarta Sans` text, and clear Indonesian labels.
- **Checkboxes & Radio Buttons:** Standard Material 3 controls tinted with `Forest` (`#2F6B3F`) active states and `48 x 48` touch targets.
- **RPG HUD Bars (Hero HP, Monster HP, EXP):** Rectangular tracks with `2px` `#1B1C18` borders, filled with `crimson-hp` (`#C62828`), `boss-purple` (`#6A359C`), or `Gold` (`#F7C85C`), always paired with `Pixelify Sans` numeric labels (e.g., `HP 85/100`, `LV. 5`).
- **Attack Buff Badge:** `arcane-blue` (`#1E6FA8`) fill with `#FFFFFF` `Pixelify Sans` text (e.g., `+50 ATK`).
- **Victory Dialog:** `Cream` (`#FFF6C0`) background, `2px` `#1B1C18` border, `Forest` `Pixelify Sans` title, and Gold coin/star pixel sprites.