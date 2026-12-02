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
let userBToken;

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

describe('FinQuest Auth API (/api/v1/auth)', () => {
  before(async () => {
    if (useRealMysql) {
      await db.execute("DELETE FROM users WHERE email LIKE '%@finquest.test'");
    }

    await new Promise((resolve) => {
      server = app.listen(0, '127.0.0.1', () => {
        const address = server.address();
        baseUrl = `http://127.0.0.1:${address.port}`;
        resolve();
      });
    });
  });

  after(async () => {
    if (server) {
      await new Promise((resolve) => server.close(resolve));
    }
    if (useRealMysql) {
      await db.execute("DELETE FROM users WHERE email LIKE '%@finquest.test'");
      await db.pool.end();
    }
  });

  it('GET / returns server health message', async () => {
    const res = await requestJson('/', { method: 'GET' });
    assert.equal(res.status, 200);
    assert.deepEqual(res.body, { message: 'Server FinQuest berjalan!' });
  });

  it('POST /api/v1/auth/register rejects invalid payload with 422', async () => {
    const res = await requestJson('/api/v1/auth/register', {
      method: 'POST',
      body: JSON.stringify({
        display_name: 'A',
        email: 'bukan-email',
        password: '123',
      }),
    });

    assert.equal(res.status, 422);
    assert.equal(typeof res.body.message, 'string');
    assert.ok(Array.isArray(res.body.errors.display_name));
    assert.ok(Array.isArray(res.body.errors.email));
    assert.ok(Array.isArray(res.body.errors.password));
  });

  it('POST /api/v1/auth/register creates user and returns 201 + token', async () => {
    const res = await requestJson('/api/v1/auth/register', {
      method: 'POST',
      body: JSON.stringify({
        display_name: 'Pahlawan Hemat',
        email: '  Budi@FinQuest.TEST ',
        password: 'password123',
      }),
    });

    assert.equal(res.status, 201);
    assert.equal(typeof res.body.token, 'string');
    assert.ok(res.body.token.length > 20);
    assert.equal(typeof res.body.user.id, 'number');
    assert.equal(res.body.user.display_name, 'Pahlawan Hemat');
    assert.equal(res.body.user.email, 'budi@finquest.test');
    assert.equal(res.body.user.password_hash, undefined);

    userAToken = res.body.token;
  });

  it('POST /api/v1/auth/register rejects duplicate email with 422', async () => {
    const res = await requestJson('/api/v1/auth/register', {
      method: 'POST',
      body: JSON.stringify({
        display_name: 'Budi Lain',
        email: 'budi@finquest.test',
        password: 'password123',
      }),
    });

    assert.equal(res.status, 422);
    assert.equal(res.body.message, 'Email sudah terdaftar.');
    assert.deepEqual(res.body.errors, {
      email: ['Email sudah terdaftar.'],
    });
  });

  it('POST /api/v1/auth/login validates payload (422) and rejects wrong credentials (401)', async () => {
    const emptyRes = await requestJson('/api/v1/auth/login', {
      method: 'POST',
      body: JSON.stringify({ email: '', password: '' }),
    });
    assert.equal(emptyRes.status, 422);

    const wrongPassRes = await requestJson('/api/v1/auth/login', {
      method: 'POST',
      body: JSON.stringify({
        email: 'budi@finquest.test',
        password: 'salahpassword',
      }),
    });
    assert.equal(wrongPassRes.status, 401);
    assert.equal(wrongPassRes.body.message, 'Email atau kata sandi salah.');

    const unknownEmailRes = await requestJson('/api/v1/auth/login', {
      method: 'POST',
      body: JSON.stringify({
        email: 'tidakada@finquest.test',
        password: 'password123',
      }),
    });
    assert.equal(unknownEmailRes.status, 401);
    assert.equal(unknownEmailRes.body.message, 'Email atau kata sandi salah.');
  });

  it('POST /api/v1/auth/login returns 200 + token on valid credentials', async () => {
    const res = await requestJson('/api/v1/auth/login', {
      method: 'POST',
      body: JSON.stringify({
        email: 'BUDI@FINQUEST.TEST',
        password: 'password123',
      }),
    });

    assert.equal(res.status, 200);
    assert.equal(typeof res.body.token, 'string');
    assert.equal(res.body.user.email, 'budi@finquest.test');
    assert.equal(res.body.user.display_name, 'Pahlawan Hemat');
    assert.equal(res.body.user.password_hash, undefined);
  });

  it('GET /api/v1/auth/me rejects missing or tampered Bearer token with 401', async () => {
    const missingRes = await requestJson('/api/v1/auth/me', { method: 'GET' });
    assert.equal(missingRes.status, 401);

    const badRes = await requestJson('/api/v1/auth/me', {
      method: 'GET',
      headers: { Authorization: 'Bearer token.palsu.disini' },
    });
    assert.equal(badRes.status, 401);
  });

  it('GET /api/v1/auth/me enforces strict token-based user isolation', async () => {
    const registerB = await requestJson('/api/v1/auth/register', {
      method: 'POST',
      body: JSON.stringify({
        display_name: 'Siti Pahlawan',
        email: 'siti@finquest.test',
        password: 'password456',
      }),
    });
    assert.equal(registerB.status, 201);
    userBToken = registerB.body.token;

    const meARes = await requestJson('/api/v1/auth/me?user_id=2', {
      method: 'GET',
      headers: { Authorization: `Bearer ${userAToken}` },
    });
    assert.equal(meARes.status, 200);
    assert.equal(meARes.body.user.email, 'budi@finquest.test');
    assert.equal(meARes.body.last_backed_up_at, null);

    const meBRes = await requestJson('/api/v1/auth/me?user_id=1', {
      method: 'GET',
      headers: { Authorization: `Bearer ${userBToken}` },
    });
    assert.equal(meBRes.status, 200);
    assert.equal(meBRes.body.user.email, 'siti@finquest.test');
  });

  it('POST /api/v1/auth/logout requires auth (401) and returns 204 when authenticated', async () => {
    const unauthRes = await requestJson('/api/v1/auth/logout', {
      method: 'POST',
    });
    assert.equal(unauthRes.status, 401);

    const authRes = await requestJson('/api/v1/auth/logout', {
      method: 'POST',
      headers: { Authorization: `Bearer ${userAToken}` },
    });
    assert.equal(authRes.status, 204);
    assert.equal(authRes.rawBody, '');
  });

  it('returns 400 on malformed JSON and 404 on unknown route', async () => {
    const badJsonResponse = await fetch(`${baseUrl}/api/v1/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: '{"email":',
    });
    assert.equal(badJsonResponse.status, 400);
    const badJsonBody = await badJsonResponse.json();
    assert.equal(badJsonBody.message, 'Format JSON tidak valid.');

    const notFoundRes = await requestJson('/api/v1/tidak-ada', {
      method: 'GET',
    });
    assert.equal(notFoundRes.status, 404);
    assert.equal(notFoundRes.body.message, 'Endpoint tidak ditemukan.');
  });
});
