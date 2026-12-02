const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../config/db');

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const BCRYPT_ROUNDS = 10;

function signAccessToken(userId, email) {
  const secret = process.env.JWT_SECRET;
  if (!secret) {
    throw new Error('Missing JWT_SECRET environment variable');
  }
  return jwt.sign(
    { sub: String(userId), email },
    secret,
    {
      algorithm: 'HS256',
      expiresIn: process.env.JWT_EXPIRES_IN || '7d',
    },
  );
}

function validateRegisterInput(body) {
  const errors = {};
  const rawName = typeof body?.display_name === 'string' ? body.display_name.trim() : '';
  const rawEmail = typeof body?.email === 'string' ? body.email.trim().toLowerCase() : '';
  const rawPassword = typeof body?.password === 'string' ? body.password : '';

  if (!rawName) {
    errors.display_name = ['Nama pahlawan wajib diisi.'];
  } else if (rawName.length < 2 || rawName.length > 20) {
    errors.display_name = ['Nama pahlawan harus terdiri dari 2 hingga 20 karakter.'];
  }

  if (!rawEmail) {
    errors.email = ['Email wajib diisi.'];
  } else if (rawEmail.length > 255 || !EMAIL_REGEX.test(rawEmail)) {
    errors.email = ['Format email tidak valid.'];
  }

  if (!rawPassword) {
    errors.password = ['Kata sandi wajib diisi.'];
  } else if (rawPassword.length < 8) {
    errors.password = ['Kata sandi minimal 8 karakter.'];
  } else if (rawPassword.length > 72) {
    errors.password = ['Kata sandi maksimal 72 karakter.'];
  }

  return {
    errors,
    displayName: rawName,
    email: rawEmail,
    password: rawPassword,
  };
}

function validateLoginInput(body) {
  const errors = {};
  const rawEmail = typeof body?.email === 'string' ? body.email.trim().toLowerCase() : '';
  const rawPassword = typeof body?.password === 'string' ? body.password : '';

  if (!rawEmail) {
    errors.email = ['Email wajib diisi.'];
  } else if (rawEmail.length > 255 || !EMAIL_REGEX.test(rawEmail)) {
    errors.email = ['Format email tidak valid.'];
  }

  if (!rawPassword) {
    errors.password = ['Kata sandi wajib diisi.'];
  }

  return {
    errors,
    email: rawEmail,
    password: rawPassword,
  };
}

async function register(req, res, next) {
  try {
    const { errors, displayName, email, password } = validateRegisterInput(req.body);
    if (Object.keys(errors).length > 0) {
      return res.status(422).json({
        message: 'Data pendaftaran tidak valid.',
        errors,
      });
    }

    const [existingRows] = await db.execute(
      'SELECT id FROM users WHERE email = ? LIMIT 1',
      [email],
    );
    if (existingRows.length > 0) {
      return res.status(422).json({
        message: 'Email sudah terdaftar.',
        errors: { email: ['Email sudah terdaftar.'] },
      });
    }

    const passwordHash = await bcrypt.hash(password, BCRYPT_ROUNDS);
    let insertResult;
    try {
      [insertResult] = await db.execute(
        'INSERT INTO users (display_name, email, password_hash) VALUES (?, ?, ?)',
        [displayName, email, passwordHash],
      );
    } catch (err) {
      if (err && err.code === 'ER_DUP_ENTRY') {
        return res.status(422).json({
          message: 'Email sudah terdaftar.',
          errors: { email: ['Email sudah terdaftar.'] },
        });
      }
      throw err;
    }

    const userId = Number(insertResult.insertId);
    const token = signAccessToken(userId, email);

    return res.status(201).json({
      token,
      user: {
        id: userId,
        display_name: displayName,
        email,
      },
    });
  } catch (err) {
    return next(err);
  }
}

async function login(req, res, next) {
  try {
    const { errors, email, password } = validateLoginInput(req.body);
    if (Object.keys(errors).length > 0) {
      return res.status(422).json({
        message: 'Data masuk tidak valid.',
        errors,
      });
    }

    const [rows] = await db.execute(
      'SELECT id, display_name, email, password_hash FROM users WHERE email = ? LIMIT 1',
      [email],
    );
    if (rows.length === 0) {
      return res.status(401).json({
        message: 'Email atau kata sandi salah.',
      });
    }

    const user = rows[0];
    const passwordMatches = await bcrypt.compare(password, user.password_hash);
    if (!passwordMatches) {
      return res.status(401).json({
        message: 'Email atau kata sandi salah.',
      });
    }

    const userId = Number(user.id);
    const token = signAccessToken(userId, user.email);

    return res.status(200).json({
      token,
      user: {
        id: userId,
        display_name: user.display_name,
        email: user.email,
      },
    });
  } catch (err) {
    return next(err);
  }
}

async function me(req, res, next) {
  try {
    const [rows] = await db.execute(
      `SELECT u.id, u.display_name, u.email, b.backed_up_at AS last_backed_up_at
       FROM users u
       LEFT JOIN user_backups b ON b.user_id = u.id
       WHERE u.id = ?
       LIMIT 1`,
      [req.user.id],
    );

    if (rows.length === 0) {
      return res.status(401).json({
        message: 'Sesi tidak valid atau telah berakhir. Silakan masuk kembali.',
      });
    }

    const row = rows[0];
    const lastBackedUpAt =
      row.last_backed_up_at instanceof Date
        ? row.last_backed_up_at.toISOString()
        : row.last_backed_up_at ?? null;

    return res.status(200).json({
      user: {
        id: Number(row.id),
        display_name: row.display_name,
        email: row.email,
      },
      last_backed_up_at: lastBackedUpAt,
    });
  } catch (err) {
    return next(err);
  }
}

function logout(_req, res) {
  return res.status(204).send();
}

module.exports = {
  register,
  login,
  me,
  logout,
};
