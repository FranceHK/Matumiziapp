require('dotenv').config();
const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { Pool } = require('pg');

const pool = new Pool({ connectionString: process.env.DATABASE_URL });
const app = express();

app.use(cors());
app.use(express.json());

const EMAIL_RE = /^[\w.+-]+@[\w-]+\.[\w.-]+$/;

function toPublicUser(row) {
  return {
    id: row.id,
    email: row.email,
    firstName: row.first_name,
    lastName: row.last_name,
    phone: row.phone,
    currencyCode: row.currency_code,
    createdAt: row.created_at,
  };
}

function issueToken(userId) {
  return jwt.sign({ sub: userId }, process.env.JWT_SECRET, {
    expiresIn: '30d',
  });
}

app.get('/health', (req, res) => res.json({ ok: true }));

// ---------------------------------------------------------------------------
// Signup — create account directly (no OTP).
// Body: { email, password, firstName, lastName, phone, currencyCode }
// ---------------------------------------------------------------------------
app.post('/api/auth/signup', async (req, res) => {
  const { email, password, firstName, lastName, phone, currencyCode } =
    req.body ?? {};

  const normalizedEmail = String(email ?? '').trim().toLowerCase();
  if (!EMAIL_RE.test(normalizedEmail)) {
    return res.status(400).json({ error: 'Barua pepe si sahihi.' });
  }
  if (typeof password !== 'string' || password.length < 6) {
    return res
      .status(400)
      .json({ error: 'Password lazima iwe na angalau herufi 6.' });
  }
  if (!firstName || !lastName) {
    return res.status(400).json({ error: 'Jina linahitajika.' });
  }

  try {
    const existing = await pool.query(
      'SELECT id FROM users WHERE email = $1',
      [normalizedEmail],
    );
    if (existing.rowCount > 0) {
      return res
        .status(409)
        .json({ error: 'Barua pepe hii tayari ina akaunti.' });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const result = await pool.query(
      `INSERT INTO users (email, password_hash, first_name, last_name, phone, currency_code)
       VALUES ($1, $2, $3, $4, $5, COALESCE($6, 'TZS'))
       RETURNING *`,
      [
        normalizedEmail,
        passwordHash,
        firstName,
        lastName,
        phone || null,
        currencyCode || null,
      ],
    );
    const user = result.rows[0];
    return res
      .status(201)
      .json({ token: issueToken(user.id), user: toPublicUser(user) });
  } catch (err) {
    console.error('signup error:', err);
    return res.status(500).json({ error: 'Hitilafu ya seva. Jaribu tena.' });
  }
});

// ---------------------------------------------------------------------------
// Login — verify credentials and return JWT directly (no OTP).
// Body: { email, password }
// ---------------------------------------------------------------------------
app.post('/api/auth/login', async (req, res) => {
  const { email, password } = req.body ?? {};
  const normalizedEmail = String(email ?? '').trim().toLowerCase();

  if (!normalizedEmail || !password) {
    return res
      .status(400)
      .json({ error: 'Weka barua pepe na password.' });
  }

  try {
    const result = await pool.query('SELECT * FROM users WHERE email = $1', [
      normalizedEmail,
    ]);
    const user = result.rows[0];
    if (!user) {
      return res.status(401).json({ error: 'Barua pepe au password si sahihi.' });
    }

    const ok = await bcrypt.compare(password, user.password_hash);
    if (!ok) {
      return res.status(401).json({ error: 'Barua pepe au password si sahihi.' });
    }

    return res.json({ token: issueToken(user.id), user: toPublicUser(user) });
  } catch (err) {
    console.error('login error:', err);
    return res.status(500).json({ error: 'Hitilafu ya seva. Jaribu tena.' });
  }
});

// ---------------------------------------------------------------------------
// Backups
//
// The phone remains the source of truth; these endpoints only store and hand
// back one opaque snapshot per user. The server never parses the payload, so
// the app can change its own schema without a server deploy.
// ---------------------------------------------------------------------------

/** Rejects the request unless it carries a valid bearer token. */
function requireAuth(req, res, next) {
  const header = req.headers.authorization ?? '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) {
    return res.status(401).json({ error: 'Unahitaji kuingia kwanza.' });
  }
  try {
    req.userId = jwt.verify(token, process.env.JWT_SECRET).sub;
    return next();
  } catch {
    return res
      .status(401)
      .json({ error: 'Kipindi chako kimeisha. Ingia tena.' });
  }
}

app.post('/api/backup', requireAuth, async (req, res) => {
  const { payload, deviceName, schemaVersion } = req.body ?? {};

  if (payload === undefined || payload === null || typeof payload !== 'object') {
    return res.status(400).json({ error: 'Nakala haina data sahihi.' });
  }

  try {
    const result = await pool.query(
      `INSERT INTO backups (user_id, payload, device_name, schema_version)
       VALUES ($1, $2, $3, $4)
       ON CONFLICT (user_id) DO UPDATE
         SET payload = EXCLUDED.payload,
             device_name = EXCLUDED.device_name,
             schema_version = EXCLUDED.schema_version,
             updated_at = now()
       RETURNING updated_at, schema_version`,
      [req.userId, payload, deviceName ?? null, Number(schemaVersion) || 1],
    );
    return res.json({
      updatedAt: result.rows[0].updated_at,
      schemaVersion: result.rows[0].schema_version,
    });
  } catch (err) {
    console.error('backup save error:', err);
    return res.status(500).json({ error: 'Imeshindwa kuhifadhi nakala.' });
  }
});

app.get('/api/backup', requireAuth, async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT payload, device_name, schema_version, updated_at
         FROM backups WHERE user_id = $1`,
      [req.userId],
    );
    const row = result.rows[0];
    if (!row) {
      return res.status(404).json({ error: 'Hakuna nakala iliyohifadhiwa.' });
    }
    return res.json({
      payload: row.payload,
      deviceName: row.device_name,
      schemaVersion: row.schema_version,
      updatedAt: row.updated_at,
    });
  } catch (err) {
    console.error('backup read error:', err);
    return res.status(500).json({ error: 'Imeshindwa kusoma nakala.' });
  }
});

/// Metadata only — lets the app show "last backup" without pulling the whole
/// snapshot down.
app.get('/api/backup/status', requireAuth, async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT device_name, schema_version, updated_at,
              pg_column_size(payload) AS size_bytes
         FROM backups WHERE user_id = $1`,
      [req.userId],
    );
    const row = result.rows[0];
    if (!row) return res.json({ exists: false });
    return res.json({
      exists: true,
      deviceName: row.device_name,
      schemaVersion: row.schema_version,
      updatedAt: row.updated_at,
      sizeBytes: Number(row.size_bytes),
    });
  } catch (err) {
    console.error('backup status error:', err);
    return res.status(500).json({ error: 'Imeshindwa kusoma hali ya nakala.' });
  }
});

app.delete('/api/backup', requireAuth, async (req, res) => {
  try {
    await pool.query('DELETE FROM backups WHERE user_id = $1', [req.userId]);
    return res.json({ ok: true });
  } catch (err) {
    console.error('backup delete error:', err);
    return res.status(500).json({ error: 'Imeshindwa kufuta nakala.' });
  }
});

const port = process.env.PORT || 4000;
app.listen(port, '0.0.0.0', () => {
  console.log(`Matumizi Leo auth API listening on 0.0.0.0:${port}`);
});
