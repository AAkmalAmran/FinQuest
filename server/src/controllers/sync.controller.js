const db = require('../config/db');

const UNAUTHORIZED_MESSAGE =
  'Sesi tidak valid atau telah berakhir. Silakan masuk kembali.';

const VALID_MONSTER_IDS = ['kopi', 'belanja', 'sushi'];
const LEGACY_MONSTER_ALIASES = { ongkir: 'sushi' };

function normalizeMonsterId(id) {
  return LEGACY_MONSTER_ALIASES[id] ?? id;
}
const VALID_CATEGORIES = [
  'food',
  'transport',
  'entertainment',
  'shopping',
  'other',
];
const VALID_TRANSACTION_TYPES = ['saving', 'expense'];
const VALID_WALLET_ICONS = ['wallet', 'card', 'bank', 'ewallet', 'savings'];
const VALID_WALLET_COLORS = [
  'blue',
  'green',
  'amber',
  'pink',
  'purple',
  'cyan',
  'slate',
  'teal',
];
const MAX_WALLETS = 10;
const DATE_KEY_REGEX = /^\d{4}-\d{2}-\d{2}$/;

function isPlainObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

function isNonEmptyString(value) {
  return typeof value === 'string' && value.trim().length > 0;
}

function toIsoTimestamp(value) {
  if (value instanceof Date) {
    return value.toISOString();
  }
  return value ?? null;
}

function addError(errors, field, message) {
  if (!errors[field]) {
    errors[field] = [];
  }
  errors[field].push(message);
}

function validateGameState(rawGameState, schemaVersion, errors) {
  if (!isPlainObject(rawGameState)) {
    addError(errors, 'game_state', 'game_state wajib berupa objek JSON.');
    return null;
  }

  const heroName = isNonEmptyString(rawGameState.hero_name)
    ? rawGameState.hero_name.trim()
    : '';
  if (!heroName || heroName.length > 50) {
    addError(
      errors,
      'game_state.hero_name',
      'Nama pahlawan wajib diisi (1-50 karakter).',
    );
  }

  const nonNegativeIntFields = ['gold', 'exp'];
  for (const field of nonNegativeIntFields) {
    if (!Number.isInteger(rawGameState[field]) || rawGameState[field] < 0) {
      addError(
        errors,
        `game_state.${field}`,
        `${field} wajib berupa bilangan bulat >= 0.`,
      );
    }
  }

  if (!Number.isInteger(rawGameState.level) || rawGameState.level < 1) {
    addError(
      errors,
      'game_state.level',
      'level wajib berupa bilangan bulat >= 1.',
    );
  }

  if (
    !Number.isInteger(rawGameState.attack_buff) ||
    rawGameState.attack_buff < 0 ||
    rawGameState.attack_buff > 150
  ) {
    addError(
      errors,
      'game_state.attack_buff',
      'attack_buff wajib berupa bilangan bulat 0 hingga 150.',
    );
  }

  const maxHpValid =
    Number.isInteger(rawGameState.max_hp) && rawGameState.max_hp > 0;
  if (!maxHpValid) {
    addError(
      errors,
      'game_state.max_hp',
      'max_hp wajib berupa bilangan bulat > 0.',
    );
  }

  if (
    !Number.isInteger(rawGameState.hp) ||
    rawGameState.hp < 0 ||
    (maxHpValid && rawGameState.hp > rawGameState.max_hp)
  ) {
    addError(
      errors,
      'game_state.hp',
      'hp wajib berupa bilangan bulat 0 hingga max_hp.',
    );
  }

  const normalizedCurrentMonsterId = normalizeMonsterId(
    rawGameState.current_monster_id,
  );
  if (!VALID_MONSTER_IDS.includes(normalizedCurrentMonsterId)) {
    addError(
      errors,
      'game_state.current_monster_id',
      'current_monster_id tidak valid.',
    );
  }

  if (typeof rawGameState.is_adventure_complete !== 'boolean') {
    addError(
      errors,
      'game_state.is_adventure_complete',
      'is_adventure_complete wajib berupa boolean.',
    );
  }

  if (typeof rawGameState.reminder_enabled !== 'boolean') {
    addError(
      errors,
      'game_state.reminder_enabled',
      'reminder_enabled wajib berupa boolean.',
    );
  }

  if (
    typeof rawGameState.last_regen_date !== 'string' ||
    !DATE_KEY_REGEX.test(rawGameState.last_regen_date)
  ) {
    addError(
      errors,
      'game_state.last_regen_date',
      'last_regen_date wajib berformat yyyy-MM-dd.',
    );
  }

  const sanitizedGameState = {
    hero_name: heroName,
    gold: rawGameState.gold,
    exp: rawGameState.exp,
    level: rawGameState.level,
    attack_buff: rawGameState.attack_buff,
    hp: rawGameState.hp,
    max_hp: rawGameState.max_hp,
    current_monster_id: normalizedCurrentMonsterId,
    is_adventure_complete: rawGameState.is_adventure_complete,
    last_regen_date: rawGameState.last_regen_date,
    reminder_enabled: rawGameState.reminder_enabled,
  };

  const avatarSlotFields = [
    'equipped_hair',
    'equipped_headgear',
    'equipped_armor',
    'equipped_weapon',
  ];
  const requiresAvatarFields = schemaVersion >= 2;

  for (const field of avatarSlotFields) {
    const hasField = Object.prototype.hasOwnProperty.call(rawGameState, field);
    if (!requiresAvatarFields && !hasField) {
      continue;
    }

    const val = rawGameState[field];
    if (val !== null && !isNonEmptyString(val)) {
      addError(
        errors,
        `game_state.${field}`,
        `${field} wajib berupa string atau null.`,
      );
    } else {
      sanitizedGameState[field] = val === null ? null : val.trim();
    }
  }

  const hasOwnedItems = Object.prototype.hasOwnProperty.call(
    rawGameState,
    'owned_items',
  );
  if (requiresAvatarFields || hasOwnedItems) {
    if (
      !Array.isArray(rawGameState.owned_items) ||
      !rawGameState.owned_items.every(isNonEmptyString)
    ) {
      addError(
        errors,
        'game_state.owned_items',
        'owned_items wajib berupa array string non-kosong.',
      );
    } else {
      sanitizedGameState.owned_items = rawGameState.owned_items.map((item) =>
        item.trim(),
      );
    }
  }

  return sanitizedGameState;
}

function validateMonsters(rawMonsters, errors) {
  if (!Array.isArray(rawMonsters)) {
    addError(errors, 'monsters', 'monsters wajib berupa array.');
    return null;
  }

  if (rawMonsters.length !== VALID_MONSTER_IDS.length) {
    addError(
      errors,
      'monsters',
      'monsters wajib berisi tepat 3 monster sesuai katalog.',
    );
    return null;
  }

  const seenIds = new Set();
  const sanitizedMonsters = [];

  for (let i = 0; i < rawMonsters.length; i += 1) {
    const item = rawMonsters[i];
    if (!isPlainObject(item)) {
      addError(errors, `monsters[${i}]`, 'Item monster wajib berupa objek.');
      continue;
    }

    const normalizedId = normalizeMonsterId(item.id);
    if (!VALID_MONSTER_IDS.includes(normalizedId)) {
      addError(errors, `monsters[${i}].id`, 'ID monster tidak valid.');
    } else if (seenIds.has(normalizedId)) {
      addError(errors, `monsters[${i}].id`, 'ID monster tidak boleh duplikat.');
    } else {
      seenIds.add(normalizedId);
    }

    if (!Number.isInteger(item.current_hp) || item.current_hp < 0) {
      addError(
        errors,
        `monsters[${i}].current_hp`,
        'current_hp monster wajib berupa bilangan bulat >= 0.',
      );
    }

    sanitizedMonsters.push({
      id: normalizedId,
      current_hp: item.current_hp,
    });
  }

  if (seenIds.size !== VALID_MONSTER_IDS.length) {
    addError(
      errors,
      'monsters',
      'Daftar monster harus mencakup kopi, belanja, dan sushi.',
    );
  }

  return sanitizedMonsters;
}

function validateBudgets(rawBudgets, errors) {
  if (!isPlainObject(rawBudgets)) {
    addError(errors, 'budgets', 'budgets wajib berupa objek JSON.');
    return null;
  }

  const sanitizedBudgets = {};
  for (const category of VALID_CATEGORIES) {
    const limit = rawBudgets[category];
    if (!Number.isInteger(limit) || limit < 1000) {
      addError(
        errors,
        `budgets.${category}`,
        `Batas anggaran ${category} wajib berupa bilangan bulat >= 1000.`,
      );
    } else {
      sanitizedBudgets[category] = limit;
    }
  }

  return sanitizedBudgets;
}

function validateWallets(rawWallets, errors) {
  if (!Array.isArray(rawWallets)) {
    addError(errors, 'wallets', 'wallets wajib berupa array.');
    return { wallets: null, walletIds: new Set() };
  }

  if (rawWallets.length < 1 || rawWallets.length > MAX_WALLETS) {
    addError(
      errors,
      'wallets',
      `wallets wajib berisi 1 hingga ${MAX_WALLETS} dompet.`,
    );
  }

  const walletIds = new Set();
  const sanitizedWallets = [];

  for (let i = 0; i < rawWallets.length; i += 1) {
    const wallet = rawWallets[i];
    if (!isPlainObject(wallet)) {
      addError(errors, `wallets[${i}]`, 'Item dompet wajib berupa objek.');
      continue;
    }

    const id = isNonEmptyString(wallet.id) ? wallet.id.trim() : '';
    if (!id) {
      addError(errors, `wallets[${i}].id`, 'ID dompet wajib diisi.');
    } else if (walletIds.has(id)) {
      addError(errors, `wallets[${i}].id`, 'ID dompet tidak boleh duplikat.');
    } else {
      walletIds.add(id);
    }

    const name = isNonEmptyString(wallet.name) ? wallet.name.trim() : '';
    if (!name || name.length > 30) {
      addError(
        errors,
        `wallets[${i}].name`,
        'Nama dompet wajib diisi (1-30 karakter).',
      );
    }

    if (!Number.isInteger(wallet.initial_balance)) {
      addError(
        errors,
        `wallets[${i}].initial_balance`,
        'initial_balance wajib berupa bilangan bulat.',
      );
    }

    if (!VALID_WALLET_ICONS.includes(wallet.icon_key)) {
      addError(errors, `wallets[${i}].icon_key`, 'icon_key dompet tidak valid.');
    }

    if (!VALID_WALLET_COLORS.includes(wallet.color_key)) {
      addError(
        errors,
        `wallets[${i}].color_key`,
        'color_key dompet tidak valid.',
      );
    }

    if (typeof wallet.include_in_total !== 'boolean') {
      addError(
        errors,
        `wallets[${i}].include_in_total`,
        'include_in_total wajib berupa boolean.',
      );
    }

    if (!Number.isInteger(wallet.sort_order) || wallet.sort_order < 0) {
      addError(
        errors,
        `wallets[${i}].sort_order`,
        'sort_order wajib berupa bilangan bulat >= 0.',
      );
    }

    sanitizedWallets.push({
      id,
      name,
      initial_balance: wallet.initial_balance,
      icon_key: wallet.icon_key,
      color_key: wallet.color_key,
      include_in_total: wallet.include_in_total,
      sort_order: wallet.sort_order,
    });
  }

  return { wallets: sanitizedWallets, walletIds };
}

function validateTransactions(
  rawTransactions,
  errors,
  { schemaVersion = 2, walletIds = null } = {},
) {
  if (!Array.isArray(rawTransactions)) {
    addError(errors, 'transactions', 'transactions wajib berupa array.');
    return null;
  }

  const sanitizedTransactions = [];
  for (let i = 0; i < rawTransactions.length; i += 1) {
    const tx = rawTransactions[i];
    if (!isPlainObject(tx)) {
      addError(
        errors,
        `transactions[${i}]`,
        'Item transaksi wajib berupa objek.',
      );
      continue;
    }

    const id = isNonEmptyString(tx.id) ? tx.id.trim() : '';
    if (!id) {
      addError(errors, `transactions[${i}].id`, 'ID transaksi wajib diisi.');
    }

    const description = isNonEmptyString(tx.description)
      ? tx.description.trim()
      : '';
    if (!description || description.length > 100) {
      addError(
        errors,
        `transactions[${i}].description`,
        'Deskripsi transaksi wajib diisi (maksimal 100 karakter).',
      );
    }

    if (!Number.isInteger(tx.amount) || tx.amount <= 0) {
      addError(
        errors,
        `transactions[${i}].amount`,
        'Nominal transaksi wajib berupa bilangan bulat positif.',
      );
    }

    if (!VALID_TRANSACTION_TYPES.includes(tx.type)) {
      addError(
        errors,
        `transactions[${i}].type`,
        'Tipe transaksi harus saving atau expense.',
      );
    }

    let normalizedCategory = null;
    if (tx.type === 'saving') {
      if (tx.category !== null && tx.category !== undefined) {
        addError(
          errors,
          `transactions[${i}].category`,
          'Kategori transaksi saving wajib null.',
        );
      }
      normalizedCategory = null;
    } else if (tx.type === 'expense') {
      if (!VALID_CATEGORIES.includes(tx.category)) {
        addError(
          errors,
          `transactions[${i}].category`,
          'Kategori transaksi expense tidak valid.',
        );
      } else {
        normalizedCategory = tx.category;
      }
    }

    const date = isNonEmptyString(tx.date) ? tx.date.trim() : '';
    if (!date) {
      addError(
        errors,
        `transactions[${i}].date`,
        'Tanggal transaksi wajib diisi.',
      );
    }

    if (typeof tx.date_key !== 'string' || !DATE_KEY_REGEX.test(tx.date_key)) {
      addError(
        errors,
        `transactions[${i}].date_key`,
        'date_key transaksi wajib berformat yyyy-MM-dd.',
      );
    }

    const sanitizedTx = {
      id,
      description,
      amount: tx.amount,
      type: tx.type,
      category: normalizedCategory,
      date,
      date_key: tx.date_key,
    };

    if (schemaVersion >= 3) {
      const walletId = isNonEmptyString(tx.wallet_id)
        ? tx.wallet_id.trim()
        : '';
      if (!walletId) {
        addError(
          errors,
          `transactions[${i}].wallet_id`,
          'wallet_id transaksi wajib diisi.',
        );
      } else if (walletIds && !walletIds.has(walletId)) {
        addError(
          errors,
          `transactions[${i}].wallet_id`,
          'wallet_id transaksi tidak ditemukan pada daftar dompet.',
        );
      } else {
        sanitizedTx.wallet_id = walletId;
      }
    } else if (isNonEmptyString(tx.wallet_id)) {
      sanitizedTx.wallet_id = tx.wallet_id.trim();
    }

    sanitizedTransactions.push(sanitizedTx);
  }

  return sanitizedTransactions;
}

function validateClaimedArticles(rawArticles, errors) {
  if (!Array.isArray(rawArticles)) {
    addError(
      errors,
      'claimed_articles',
      'claimed_articles wajib berupa array.',
    );
    return null;
  }

  const sanitizedArticles = [];
  for (let i = 0; i < rawArticles.length; i += 1) {
    const article = rawArticles[i];
    if (!isPlainObject(article)) {
      addError(
        errors,
        `claimed_articles[${i}]`,
        'Item artikel klaim wajib berupa objek.',
      );
      continue;
    }

    const url = isNonEmptyString(article.url) ? article.url.trim() : '';
    if (!url) {
      addError(
        errors,
        `claimed_articles[${i}].url`,
        'URL artikel wajib diisi.',
      );
    }

    if (
      typeof article.claimed_date !== 'string' ||
      !DATE_KEY_REGEX.test(article.claimed_date)
    ) {
      addError(
        errors,
        `claimed_articles[${i}].claimed_date`,
        'claimed_date wajib berformat yyyy-MM-dd.',
      );
    }

    sanitizedArticles.push({
      url,
      claimed_date: article.claimed_date,
    });
  }

  return sanitizedArticles;
}

function validateBackupPayload(body) {
  const errors = {};
  if (!isPlainObject(body)) {
    addError(errors, 'payload', 'Payload cadangan harus berupa objek JSON.');
    return { errors, sanitizedPayload: null, transactionCount: 0 };
  }

  const schemaVersion = body.schema_version;
  if (schemaVersion !== 1 && schemaVersion !== 2 && schemaVersion !== 3) {
    addError(
      errors,
      'schema_version',
      'schema_version harus bernilai 1, 2, atau 3.',
    );
  }

  const gameState = validateGameState(body.game_state, schemaVersion, errors);
  const monsters = validateMonsters(body.monsters, errors);
  const budgets = validateBudgets(body.budgets, errors);
  let wallets = null;
  let walletIds = null;
  if (schemaVersion === 3) {
    const walletResult = validateWallets(body.wallets, errors);
    wallets = walletResult.wallets;
    walletIds = walletResult.walletIds;
  }
  const transactions = validateTransactions(body.transactions, errors, {
    schemaVersion,
    walletIds,
  });
  const claimedArticles = validateClaimedArticles(
    body.claimed_articles,
    errors,
  );

  if (Object.keys(errors).length > 0) {
    return { errors, sanitizedPayload: null, transactionCount: 0 };
  }

  const sanitizedPayload = {
    schema_version: schemaVersion,
    game_state: gameState,
    monsters,
    budgets,
    transactions,
    claimed_articles: claimedArticles,
  };
  if (schemaVersion === 3) {
    sanitizedPayload.wallets = wallets;
  }

  return {
    errors,
    sanitizedPayload,
    transactionCount: transactions.length,
  };
}

async function backup(req, res, next) {
  try {
    const { errors, sanitizedPayload, transactionCount } =
      validateBackupPayload(req.body);
    if (Object.keys(errors).length > 0) {
      return res.status(422).json({
        message: 'Data cadangan tidak valid.',
        errors,
      });
    }

    const userId = req.user.id;
    const [userRows] = await db.execute(
      'SELECT id FROM users WHERE id = ? LIMIT 1',
      [userId],
    );
    if (userRows.length === 0) {
      return res.status(401).json({
        message: UNAUTHORIZED_MESSAGE,
      });
    }

    const payloadJson = JSON.stringify(sanitizedPayload);
    try {
      await db.execute(
        `INSERT INTO user_backups (user_id, payload_json, transaction_count, backed_up_at)
         VALUES (?, ?, ?, CURRENT_TIMESTAMP)
         ON DUPLICATE KEY UPDATE
           payload_json = VALUES(payload_json),
           transaction_count = VALUES(transaction_count),
           backed_up_at = CURRENT_TIMESTAMP`,
        [userId, payloadJson, transactionCount],
      );
    } catch (err) {
      if (err && err.code === 'ER_NO_REFERENCED_ROW_2') {
        return res.status(401).json({
          message: UNAUTHORIZED_MESSAGE,
        });
      }
      throw err;
    }

    const [backupRows] = await db.execute(
      `SELECT transaction_count, backed_up_at
       FROM user_backups
       WHERE user_id = ?
       LIMIT 1`,
      [userId],
    );

    const saved = backupRows[0];
    return res.status(200).json({
      message: 'Data berhasil dicadangkan ke server.',
      transaction_count: Number(saved.transaction_count),
      backed_up_at: toIsoTimestamp(saved.backed_up_at),
    });
  } catch (err) {
    return next(err);
  }
}

async function restore(req, res, next) {
  try {
    const userId = req.user.id;
    const [rows] = await db.execute(
      `SELECT u.id AS user_id, b.payload_json, b.backed_up_at
       FROM users u
       LEFT JOIN user_backups b ON b.user_id = u.id
       WHERE u.id = ?
       LIMIT 1`,
      [userId],
    );

    if (rows.length === 0) {
      return res.status(401).json({
        message: UNAUTHORIZED_MESSAGE,
      });
    }

    const row = rows[0];
    if (row.payload_json === null || row.payload_json === undefined) {
      return res.status(404).json({
        message: 'Belum ada cadangan di server.',
      });
    }

    const payload = JSON.parse(row.payload_json);
    return res.status(200).json({
      backed_up_at: toIsoTimestamp(row.backed_up_at),
      payload,
    });
  } catch (err) {
    return next(err);
  }
}

module.exports = {
  backup,
  restore,
  validateBackupPayload,
};
