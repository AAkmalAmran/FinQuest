const assert = require('node:assert/strict');
const { after, before, describe, it } = require('node:test');

process.env.NODE_ENV = 'test';
if (!process.env.JWT_SECRET) {
  process.env.JWT_SECRET = 'finquest-test-only-jwt-secret-key-32-chars';
}

const useRealMysql = process.env.TEST_WITH_MYSQL === '1';
const db = require('../src/config/db');

function createInMemoryDbAdapter() {
  let nextUserId = 1;
  let nextBackupId = 1;
  const users = [];
  const backups = [];

  return async function execute(sql, params = []) {
    const normalized = sql.replace(/\s+/g, ' ').trim();

    if (normalized.startsWith('SELECT id FROM users WHERE email = ?')) {
      const [email] = params;
      const found = users
        .filter((u) => u.email === email)
        .map((u) => ({ id: u.id }));
      return [found, []];
    }

    if (
      normalized.startsWith(
        'INSERT INTO users (display_name, email, password_hash)',
      )
    ) {
      const [displayName, email, passwordHash] = params;
      if (users.some((u) => u.email === email)) {
        const dupError = new Error(`Duplicate entry '${email}'`);
        dupError.code = 'ER_DUP_ENTRY';
        throw dupError;
      }
      const id = nextUserId++;
      users.push({
        id,
        display_name: displayName,
        email,
        password_hash: passwordHash,
      });
      return [{ insertId: id }, []];
    }

    if (
      normalized.startsWith(
        'SELECT id, display_name, email, password_hash FROM users WHERE email = ?',
      )
    ) {
      const [email] = params;
      const found = users.filter((u) => u.email === email).slice(0, 1);
      return [found, []];
    }

    if (normalized.startsWith('SELECT id FROM users WHERE id = ?')) {
      const [userId] = params;
      const found = users
        .filter((u) => u.id === Number(userId))
        .map((u) => ({ id: u.id }));
      return [found, []];
    }

    if (normalized.startsWith('INSERT INTO user_backups')) {
      const [userId, payloadJson, transactionCount] = params;
      const numericUserId = Number(userId);
      const userExists = users.some((u) => u.id === numericUserId);
      if (!userExists) {
        const fkError = new Error('Foreign key constraint fails');
        fkError.code = 'ER_NO_REFERENCED_ROW_2';
        throw fkError;
      }

      const now = new Date();
      const existing = backups.find((b) => b.user_id === numericUserId);
      if (existing) {
        existing.payload_json = payloadJson;
        existing.transaction_count = transactionCount;
        existing.backed_up_at = now;
        return [{ affectedRows: 2, insertId: existing.id }, []];
      }

      const id = nextBackupId++;
      backups.push({
        id,
        user_id: numericUserId,
        payload_json: payloadJson,
        transaction_count: transactionCount,
        backed_up_at: now,
      });
      return [{ affectedRows: 1, insertId: id }, []];
    }

    if (
      normalized.startsWith(
        'SELECT transaction_count, backed_up_at FROM user_backups WHERE user_id = ?',
      )
    ) {
      const [userId] = params;
      const backup = backups.find((b) => b.user_id === Number(userId));
      if (!backup) {
        return [[], []];
      }
      return [
        [
          {
            transaction_count: backup.transaction_count,
            backed_up_at: backup.backed_up_at,
          },
        ],
        [],
      ];
    }

    if (
      normalized.includes('SELECT u.id AS user_id, b.payload_json, b.backed_up_at')
    ) {
      const [userId] = params;
      const user = users.find((u) => u.id === Number(userId));
      if (!user) {
        return [[], []];
      }
      const backup = backups.find((b) => b.user_id === user.id);
      return [
        [
          {
            user_id: user.id,
            payload_json: backup ? backup.payload_json : null,
            backed_up_at: backup ? backup.backed_up_at : null,
          },
        ],
        [],
      ];
    }

    if (normalized.includes('LEFT JOIN user_backups b ON b.user_id = u.id')) {
      const [userId] = params;
      const user = users.find((u) => u.id === Number(userId));
      if (!user) {
        return [[], []];
      }
      const backup = backups.find((b) => b.user_id === user.id);
      return [
        [
          {
            id: user.id,
            display_name: user.display_name,
            email: user.email,
            last_backed_up_at: backup ? backup.backed_up_at : null,
          },
        ],
        [],
      ];
    }

    throw new Error(`Unhandled SQL in test stub: ${normalized}`);
  };
}

if (!useRealMysql) {
  db.execute = createInMemoryDbAdapter();
}

const app = require('../src/index');

let server;
let baseUrl;
let userAToken;
let userAId;
let userBToken;
let userBId;

function buildValidV2Payload(overrides = {}) {
  return {
    schema_version: 2,
    game_state: {
      hero_name: 'Pahlawan Hemat',
      gold: 120,
      exp: 240,
      level: 3,
      attack_buff: 50,
      hp: 85,
      max_hp: 100,
      current_monster_id: 'kopi',
      is_adventure_complete: false,
      last_regen_date: '2026-11-25',
      reminder_enabled: true,
      equipped_hair: 'hair_default',
      equipped_headgear: 'headgear_knight',
      equipped_armor: null,
      equipped_weapon: 'weapon_wooden_sword',
      owned_items: ['hair_default', 'headgear_knight', 'weapon_wooden_sword'],
    },
    monsters: [
      { id: 'kopi', current_hp: 180 },
      { id: 'belanja', current_hp: 800 },
      { id: 'sushi', current_hp: 1500 },
    ],
    budgets: {
      food: 50000,
      transport: 20000,
      entertainment: 30000,
      shopping: 50000,
      other: 30000,
    },
    transactions: [
      {
        id: '550e8400-e29b-41d4-a716-446655440000',
        description: 'Makan siang',
        amount: 25000,
        type: 'expense',
        category: 'food',
        date: '2026-11-25T12:30:00',
        date_key: '2026-11-25',
      },
    ],
    claimed_articles: [
      { url: 'https://example.com/news-1', claimed_date: '2026-11-25' },
    ],
    ...overrides,
  };
}

async function requestJson(path, options = {}) {
  const response = await fetch(`${baseUrl}${path}`, {
    ...options,
    headers: {
      'Content-Type': 'application/json',
      Accept: 'application/json',
      ...(options.headers || {}),
    },
  });

  const text = await response.text();
  let body = null;
  if (text) {
    body = JSON.parse(text);
  }
  return { status: response.status, body, rawBody: text };
}

describe('FinQuest Cloud Sync API (/api/v1/sync)', () => {
  before(async () => {
    if (useRealMysql) {
      await db.execute(
        "DELETE FROM users WHERE email LIKE '%@finquest.sync.test'",
      );
    }

    await new Promise((resolve) => {
      server = app.listen(0, '127.0.0.1', () => {
        const address = server.address();
        baseUrl = `http://127.0.0.1:${address.port}`;
        resolve();
      });
    });

    const regA = await requestJson('/api/v1/auth/register', {
      method: 'POST',
      body: JSON.stringify({
        display_name: 'Hero Sync A',
        email: 'sync-a@finquest.sync.test',
        password: 'password123',
      }),
    });
    assert.equal(regA.status, 201);
    userAToken = regA.body.token;
    userAId = regA.body.user.id;

    const regB = await requestJson('/api/v1/auth/register', {
      method: 'POST',
      body: JSON.stringify({
        display_name: 'Hero Sync B',
        email: 'sync-b@finquest.sync.test',
        password: 'password456',
      }),
    });
    assert.equal(regB.status, 201);
    userBToken = regB.body.token;
    userBId = regB.body.user.id;
  });

  after(async () => {
    if (server) {
      await new Promise((resolve) => server.close(resolve));
    }
    if (useRealMysql) {
      await db.execute(
        "DELETE FROM users WHERE email LIKE '%@finquest.sync.test'",
      );
      await db.pool.end();
    }
  });

  it('rejects missing or invalid Bearer token on backup and restore with 401', async () => {
    const unauthBackup = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      body: JSON.stringify(buildValidV2Payload()),
    });
    assert.equal(unauthBackup.status, 401);

    const badTokenBackup = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: 'Bearer token.tidak.valid' },
      body: JSON.stringify(buildValidV2Payload()),
    });
    assert.equal(badTokenBackup.status, 401);

    const unauthRestore = await requestJson('/api/v1/sync/restore', {
      method: 'GET',
    });
    assert.equal(unauthRestore.status, 401);

    const badTokenRestore = await requestJson('/api/v1/sync/restore', {
      method: 'GET',
      headers: { Authorization: 'Bearer token.tidak.valid' },
    });
    assert.equal(badTokenRestore.status, 401);
  });

  it('GET /api/v1/sync/restore returns 404 when no backup exists yet', async () => {
    const res = await requestJson('/api/v1/sync/restore', {
      method: 'GET',
      headers: { Authorization: `Bearer ${userAToken}` },
    });

    assert.equal(res.status, 404);
    assert.deepEqual(res.body, { message: 'Belum ada cadangan di server.' });
  });

  it('POST /api/v1/sync/backup rejects invalid payloads with 422', async () => {
    const invalidSchema = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(buildValidV2Payload({ schema_version: 99 })),
    });
    assert.equal(invalidSchema.status, 422);
    assert.ok(Array.isArray(invalidSchema.body.errors.schema_version));

    const floatBudget = buildValidV2Payload();
    floatBudget.budgets.food = 50000.5;
    const floatBudgetRes = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(floatBudget),
    });
    assert.equal(floatBudgetRes.status, 422);
    assert.ok(Array.isArray(floatBudgetRes.body.errors['budgets.food']));

    const lowBudget = buildValidV2Payload();
    lowBudget.budgets.transport = 500;
    const lowBudgetRes = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(lowBudget),
    });
    assert.equal(lowBudgetRes.status, 422);
    assert.ok(Array.isArray(lowBudgetRes.body.errors['budgets.transport']));

    const floatAmount = buildValidV2Payload();
    floatAmount.transactions[0].amount = 1500.75;
    const floatAmountRes = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(floatAmount),
    });
    assert.equal(floatAmountRes.status, 422);
    assert.ok(
      Array.isArray(floatAmountRes.body.errors['transactions[0].amount']),
    );

    const missingExpenseCategory = buildValidV2Payload();
    missingExpenseCategory.transactions[0].category = null;
    const missingCatRes = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(missingExpenseCategory),
    });
    assert.equal(missingCatRes.status, 422);
    assert.ok(
      Array.isArray(missingCatRes.body.errors['transactions[0].category']),
    );

    const savingWithCategory = buildValidV2Payload();
    savingWithCategory.transactions[0].type = 'saving';
    savingWithCategory.transactions[0].category = 'food';
    const savingCatRes = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(savingWithCategory),
    });
    assert.equal(savingCatRes.status, 422);
    assert.ok(
      Array.isArray(savingCatRes.body.errors['transactions[0].category']),
    );

    const incompleteMonsters = buildValidV2Payload({
      monsters: [{ id: 'kopi', current_hp: 100 }],
    });
    const monstersRes = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(incompleteMonsters),
    });
    assert.equal(monstersRes.status, 422);
    assert.ok(Array.isArray(monstersRes.body.errors.monsters));
  });

  it('POST /api/v1/sync/backup saves v2 snapshot, updates /auth/me, and GET restore returns it', async () => {
    const payload = buildValidV2Payload();
    const backupRes = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(payload),
    });

    assert.equal(backupRes.status, 200);
    assert.equal(backupRes.body.message, 'Data berhasil dicadangkan ke server.');
    assert.equal(backupRes.body.transaction_count, 1);
    assert.equal(typeof backupRes.body.backed_up_at, 'string');
    assert.ok(!Number.isNaN(Date.parse(backupRes.body.backed_up_at)));

    const meRes = await requestJson('/api/v1/auth/me', {
      method: 'GET',
      headers: { Authorization: `Bearer ${userAToken}` },
    });
    assert.equal(meRes.status, 200);
    assert.equal(typeof meRes.body.last_backed_up_at, 'string');

    const restoreRes = await requestJson('/api/v1/sync/restore', {
      method: 'GET',
      headers: { Authorization: `Bearer ${userAToken}` },
    });
    assert.equal(restoreRes.status, 200);
    assert.equal(typeof restoreRes.body.backed_up_at, 'string');
    assert.deepEqual(restoreRes.body.payload, payload);
  });

  it('POST /api/v1/sync/backup overwrites previous snapshot for the same user', async () => {
    const updatedPayload = buildValidV2Payload({
      transactions: [
        {
          id: '550e8400-e29b-41d4-a716-446655440000',
          description: 'Makan siang',
          amount: 25000,
          type: 'expense',
          category: 'food',
          date: '2026-11-25T12:30:00',
          date_key: '2026-11-25',
        },
        {
          id: '660e8400-e29b-41d4-a716-446655440001',
          description: 'Tabung harian',
          amount: 50000,
          type: 'saving',
          category: null,
          date: '2026-11-25T19:00:00',
          date_key: '2026-11-25',
        },
      ],
    });
    updatedPayload.game_state.gold = 170;

    const backupRes = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(updatedPayload),
    });

    assert.equal(backupRes.status, 200);
    assert.equal(backupRes.body.transaction_count, 2);

    const restoreRes = await requestJson('/api/v1/sync/restore', {
      method: 'GET',
      headers: { Authorization: `Bearer ${userAToken}` },
    });
    assert.equal(restoreRes.status, 200);
    assert.deepEqual(restoreRes.body.payload, updatedPayload);
  });

  it('supports schema_version 1 backward-compatible snapshots without avatar fields', async () => {
    const v1Payload = buildValidV2Payload({ schema_version: 1 });
    delete v1Payload.game_state.equipped_hair;
    delete v1Payload.game_state.equipped_headgear;
    delete v1Payload.game_state.equipped_armor;
    delete v1Payload.game_state.equipped_weapon;
    delete v1Payload.game_state.owned_items;

    const backupRes = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(v1Payload),
    });
    assert.equal(backupRes.status, 200);

    const restoreRes = await requestJson('/api/v1/sync/restore', {
      method: 'GET',
      headers: { Authorization: `Bearer ${userAToken}` },
    });
    assert.equal(restoreRes.status, 200);
    assert.deepEqual(restoreRes.body.payload, v1Payload);
  });

  it('maps legacy monster id ongkir to sushi during backup normalization', async () => {
    const legacyPayload = buildValidV2Payload({
      monsters: [
        { id: 'kopi', current_hp: 180 },
        { id: 'belanja', current_hp: 800 },
        { id: 'ongkir', current_hp: 1500 },
      ],
    });
    legacyPayload.game_state.current_monster_id = 'ongkir';

    const backupRes = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(legacyPayload),
    });
    assert.equal(backupRes.status, 200);

    const restoreRes = await requestJson('/api/v1/sync/restore', {
      method: 'GET',
      headers: { Authorization: `Bearer ${userAToken}` },
    });
    assert.equal(restoreRes.status, 200);
    assert.equal(restoreRes.body.payload.game_state.current_monster_id, 'sushi');
    assert.equal(restoreRes.body.payload.monsters[2].id, 'sushi');
  });

  it('enforces strict JWT user_id isolation and ignores spoofed user_id in body or query', async () => {
    const spoofedPayloadForA = buildValidV2Payload({
      user_id: userBId,
    });
    spoofedPayloadForA.game_state.hero_name = 'Hero Asli A';

    const backupARes = await requestJson(
      `/api/v1/sync/backup?user_id=${userBId}`,
      {
        method: 'POST',
        headers: { Authorization: `Bearer ${userAToken}` },
        body: JSON.stringify(spoofedPayloadForA),
      },
    );
    assert.equal(backupARes.status, 200);

    const restoreBEmpty = await requestJson(
      `/api/v1/sync/restore?user_id=${userAId}`,
      {
        method: 'GET',
        headers: { Authorization: `Bearer ${userBToken}` },
      },
    );
    assert.equal(restoreBEmpty.status, 404);
    assert.deepEqual(restoreBEmpty.body, {
      message: 'Belum ada cadangan di server.',
    });

    const payloadB = buildValidV2Payload({ transactions: [] });
    payloadB.game_state.hero_name = 'Hero Asli B';
    const backupBRes = await requestJson(
      `/api/v1/sync/backup?user_id=${userAId}`,
      {
        method: 'POST',
        headers: { Authorization: `Bearer ${userBToken}` },
        body: JSON.stringify({ ...payloadB, user_id: userAId }),
      },
    );
    assert.equal(backupBRes.status, 200);
    assert.equal(backupBRes.body.transaction_count, 0);

    const restoreARes = await requestJson('/api/v1/sync/restore', {
      method: 'GET',
      headers: { Authorization: `Bearer ${userAToken}` },
    });
    assert.equal(restoreARes.status, 200);
    assert.equal(restoreARes.body.payload.game_state.hero_name, 'Hero Asli A');
    assert.equal(restoreARes.body.payload.user_id, undefined);

    const restoreBRes = await requestJson('/api/v1/sync/restore', {
      method: 'GET',
      headers: { Authorization: `Bearer ${userBToken}` },
    });
    assert.equal(restoreBRes.status, 200);
    assert.equal(restoreBRes.body.payload.game_state.hero_name, 'Hero Asli B');
    assert.equal(restoreBRes.body.payload.user_id, undefined);
  });

  it('backs up and restores schema_version 3 payloads with wallets and wallet_id', async () => {
    const payloadV3 = buildValidV2Payload({
      schema_version: 3,
      wallets: [
        {
          id: 'default_wallet',
          name: 'Dompet Utama',
          initial_balance: 100000,
          icon_key: 'wallet',
          color_key: 'blue',
          include_in_total: true,
          sort_order: 0,
        },
        {
          id: 'ewallet-1',
          name: 'GoPay',
          initial_balance: 50000,
          icon_key: 'ewallet',
          color_key: 'teal',
          include_in_total: true,
          sort_order: 1,
        },
      ],
      transactions: [
        {
          id: '550e8400-e29b-41d4-a716-446655440010',
          description: 'Kopi sore',
          amount: 20000,
          type: 'expense',
          category: 'food',
          date: '2026-11-25T15:00:00',
          date_key: '2026-11-25',
          wallet_id: 'ewallet-1',
        },
      ],
    });

    const backupRes = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(payloadV3),
    });
    assert.equal(backupRes.status, 200);
    assert.equal(backupRes.body.transaction_count, 1);

    const restoreRes = await requestJson('/api/v1/sync/restore', {
      method: 'GET',
      headers: { Authorization: `Bearer ${userAToken}` },
    });
    assert.equal(restoreRes.status, 200);
    assert.equal(restoreRes.body.payload.schema_version, 3);
    assert.equal(restoreRes.body.payload.wallets.length, 2);
    assert.equal(restoreRes.body.payload.transactions[0].wallet_id, 'ewallet-1');
  });

  it('rejects invalid schema_version 3 wallets and orphan transaction wallet_id with 422', async () => {
    const invalidWalletPayload = buildValidV2Payload({
      schema_version: 3,
      wallets: [
        {
          id: 'w1',
          name: '',
          initial_balance: 1000,
          icon_key: 'invalid_icon',
          color_key: 'invalid_color',
          include_in_total: 'yes',
          sort_order: -1,
        },
      ],
      transactions: [
        {
          id: '550e8400-e29b-41d4-a716-446655440011',
          description: 'Makan malam',
          amount: 30000,
          type: 'expense',
          category: 'food',
          date: '2026-11-25T19:00:00',
          date_key: '2026-11-25',
          wallet_id: 'missing-wallet',
        },
      ],
    });

    const res = await requestJson('/api/v1/sync/backup', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
      body: JSON.stringify(invalidWalletPayload),
    });
    assert.equal(res.status, 422);
    assert.ok(res.body.errors['wallets[0].name']);
    assert.ok(res.body.errors['wallets[0].icon_key']);
    assert.ok(res.body.errors['wallets[0].color_key']);
    assert.ok(res.body.errors['wallets[0].include_in_total']);
    assert.ok(res.body.errors['wallets[0].sort_order']);
    assert.ok(res.body.errors['transactions[0].wallet_id']);
  });
});
