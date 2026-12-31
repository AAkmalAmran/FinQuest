# Entity Relationship Diagram

FinQuest uses **two separate databases** with distinct roles:
1. **Local SQLite (`finquest.db`) on the device:** Primary active database for 100% offline-first gameplay and finance tracking (no login required).
2. **Server MySQL (`finquest_server`) on the laptop:** Optional cloud account and backup store served by **Express.js** for cross-device backup/restore.

---

## Part A: Local SQLite Database (`finquest.db`)

- **Engine:** SQLite via `sqflite` (`version: 4`, with `PRAGMA foreign_keys = ON`).
- **Money:** Stored as `INTEGER` (whole Rupiah).
- **Dates:** ISO-8601 strings (`date`) plus indexed local day key `yyyy-MM-dd` (`date_key`) for fast daily budget aggregation.

```mermaid
erDiagram
    GAME_STATE {
        integer id PK "CHECK (id = 1)"
        text hero_name "Default 'Pahlawan Hemat'"
        integer gold "Default 0"
        integer exp "Default 0"
        integer level "Default 1"
        integer attack_buff "Default 0 (0..150)"
        integer hp "Default 100 (0..max_hp)"
        integer max_hp "Default 100"
        text current_monster_id FK "Default 'kopi'"
        integer is_adventure_complete "0 or 1"
        text last_regen_date "yyyy-MM-dd"
        integer reminder_enabled "0 or 1"
        text equipped_hair "Nullable; NULL = bald"
        text equipped_headgear "Nullable; default 'headgear_bandana'"
        text equipped_armor "Nullable; default 'armor_tunic'"
        text equipped_weapon "Nullable; default 'weapon_wooden_shield'"
        text owned_items "JSON array string, default starter 3 items"
        text theme_mode "Default 'system' (system | light | dark)"
    }

    MONSTERS {
        text id PK "kopi | belanja | sushi"
        text name
        text description
        integer max_hp
        integer current_hp
        text asset_image_path
        integer sort_order UK "0, 1, 2"
    }

    BUDGETS {
        text category PK "food | transport | entertainment | shopping | other"
        integer daily_limit "CHECK (daily_limit >= 1000)"
    }

    WALLETS {
        text id PK "default_wallet or UUID v4"
        text name "1-30 chars"
        integer initial_balance "Default 0 (whole Rupiah)"
        text icon_key "wallet | card | bank | ewallet | savings"
        text color_key "blue | green | amber | pink | purple | cyan | slate | teal"
        integer include_in_total "0 or 1, default 1"
        integer sort_order "Default 0"
    }

    TRANSACTIONS {
        text id PK "UUID v4 string"
        text description "Max 100 chars"
        integer amount "CHECK (amount > 0)"
        text type "saving | expense"
        text category FK "NULL for saving; required for expense"
        text date "ISO-8601 local timestamp"
        text date_key "yyyy-MM-dd"
        text wallet_id FK "Default 'default_wallet'"
    }

    CLAIMED_ARTICLES {
        text url PK "Article URL"
        text claimed_date "yyyy-MM-dd"
    }

    MONSTERS ||--o| GAME_STATE : "active target"
    BUDGETS |o--o{ TRANSACTIONS : "categorizes expenses"
    WALLETS ||--o{ TRANSACTIONS : "tracks balance source"
```

### Relationship & Design Notes

1. **`MONSTERS ||--o| GAME_STATE`:** `game_state.current_monster_id` references `monsters.id` to explicitly track the active boss. When the active monster is defeated, `GameStore` advances `current_monster_id` to the monster with the next `sort_order` (or sets `is_adventure_complete = 1` on the last monster).
2. **`BUDGETS |o--o{ TRANSACTIONS`:** Every `expense` transaction references one of the 5 fixed categories in `budgets`; `saving` transactions store `category = NULL`.
3. **Standalone `claimed_articles`:** Because `finquest.db` is a single-user local database, `claimed_articles` intentionally has no foreign key—it acts purely as a local deduplication log to enforce the "once ever per URL" and "max 3 claims/day" rules. The daily *Tebas Godaan* reward is stored here too, under a dated `https://finquest.local/games/...` URL.
4. **Static Avatar Catalog & `game_state` Equipment Columns:** Cosmetic items (`hair`, `headgear`, `armor`, `weapon`) are defined as a static compile-time catalog in Dart (`avatar_catalog.dart`), so no separate SQLite item table is needed. `owned_items` stores owned item IDs as a JSON array string (parsed via `dart:convert`), while `equipped_*` columns store the active item ID per slot (`NULL` means unequipped, including `equipped_hair = NULL` for a bald hero). MySQL `user_backups.payload_json` automatically captures these fields without altering the server table schema.

### SQLite Constraints & Indexes

| Table | Constraint / Index | Purpose |
| :--- | :--- | :--- |
| `game_state` | `CHECK (id = 1)` | Enforces single-row profile on device |
| `game_state` | `FOREIGN KEY (current_monster_id) REFERENCES monsters(id)` | Ensures active battle target always points to a valid monster |
| `transactions` | `CHECK ((type = 'expense' AND category IS NOT NULL) OR (type = 'saving' AND category IS NULL))` | Matches `TransactionRecord` Dart invariant |
| `transactions` | `INDEX idx_transactions_daily ON transactions(date_key, category)` | Fast `SUM(amount)` for today's budget bars & overage check |
| `transactions` | `INDEX idx_transactions_date ON transactions(date DESC)` | Fast latest-100 History query |
| `transactions` | `INDEX idx_transactions_wallet ON transactions(wallet_id)` | Fast dynamic wallet balance aggregation |
| `transactions` | `FOREIGN KEY (wallet_id) REFERENCES wallets(id)` | Ensures every transaction points to an existing wallet |

---

## Part B: Server MySQL Database (`finquest_server` — Laptop)

- **Engine:** MySQL 8+ (served by Express.js + `mysql2`).
- **Design choice:** Each user stores one latest backup snapshot (`user_backups.payload_json`) containing the serialized SQLite tables. This guarantees atomic backup/restore with zero merge conflicts.

```mermaid
erDiagram
    USERS ||--o| USER_BACKUPS : "owns latest backup"

    USERS {
        bigint id PK "AUTO_INCREMENT"
        varchar display_name "2-20 chars"
        varchar email UK "Unique login email"
        varchar password_hash "Bcrypt"
        timestamp created_at
        timestamp updated_at
    }

    USER_BACKUPS {
        bigint id PK "AUTO_INCREMENT"
        bigint user_id FK, UK "ON DELETE CASCADE"
        longtext payload_json "Serialized SQLite snapshot"
        int transaction_count "Summary metadata"
        timestamp backed_up_at "Last sync time"
    }
```

---

## Enum & Code Reference

| Column | Allowed Values | UI Label (Indonesian) |
| :--- | :--- | :--- |
| `transactions.type` | `saving` | Tabungan |
| `transactions.type` | `expense` | Pengeluaran |
| `budgets.category` / `transactions.category` | `food` | Makanan & Minuman |
| | `transport` | Transportasi |
| | `entertainment` | Hiburan |
| | `shopping` | Belanja |
| | `other` | Lainnya |
| `monsters.id` | `kopi` | Monster Kopi Susu Mahal (300 HP) |
| | `belanja` | Monster Belanja Impulsif (800 HP) |
| | `sushi` | Monster Sushi Mewah (1500 HP) |
| `wallets.icon_key` | `wallet`, `card`, `bank`, `ewallet`, `savings` | Dompet, Kartu, Bank, E-Wallet, Tabungan |
| `wallets.color_key` | `blue`, `green`, `amber`, `pink`, `purple`, `cyan`, `slate`, `teal` | Preset kartu dompet (WCAG >= 4.5:1) |