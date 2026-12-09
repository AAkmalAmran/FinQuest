const path = require('node:path');
require('dotenv').config({ path: path.resolve(__dirname, '../.env') });

const cors = require('cors');
const express = require('express');
const db = require('./config/db');
const authRoutes = require('./routes/auth.routes');
const syncRoutes = require('./routes/sync.routes');

const app = express();

app.use(cors());
app.use(express.json({ limit: '5mb' }));

app.get('/', (_req, res) => {
  res.status(200).json({ message: 'Server FinQuest berjalan!' });
});

app.use('/api/v1/auth', authRoutes);
app.use('/api/v1/sync', syncRoutes);

app.use((_req, res) => {
  res.status(404).json({ message: 'Endpoint tidak ditemukan.' });
});

app.use((err, _req, res, _next) => {
  if (err instanceof SyntaxError && err.status === 400 && 'body' in err) {
    return res.status(400).json({ message: 'Format JSON tidak valid.' });
  }

  if (process.env.NODE_ENV !== 'test') {
    console.error('[FinQuest Server Error]', err);
  }

  return res.status(500).json({ message: 'Terjadi kesalahan pada server.' });
});

async function startServer() {
  if (!process.env.JWT_SECRET) {
    console.error(
      'Konfigurasi JWT_SECRET belum diatur. Salin server/.env.example menjadi server/.env terlebih dahulu.',
    );
    process.exit(1);
  }

  try {
    await db.checkDbConnection();
  } catch (err) {
    console.error(
      'Gagal terhubung ke MySQL. Pastikan layanan MySQL aktif dan konfigurasi DB_* di server/.env sudah benar.',
    );
    console.error(err.message);
    process.exit(1);
  }

  const port = Number(process.env.PORT || 8000);
  app.listen(port, () => {
    console.log(`Server FinQuest berjalan di http://localhost:${port}`);
  });
}

if (require.main === module) {
  startServer();
}

module.exports = app;
