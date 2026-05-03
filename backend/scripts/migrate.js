#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Применяет миграции к базе данных.
 */

const fs = require('fs');
const path = require('path');
const mysql = require('mysql2');
require('dotenv').config();

function requireEnv(name) {
  const v = process.env[name];
  if (!v || String(v).trim().length === 0) {
    throw new Error(`Missing required env: ${name}`);
  }
  return v;
}

async function runMigrations() {
  const host = requireEnv('DB_HOST');
  const user = requireEnv('DB_USER');
  const password = process.env.DB_PASS ?? '';
  const database = requireEnv('DB_NAME');

  const db = mysql.createPool({
    host,
    user,
    password,
    database,
    waitForConnections: true,
    connectionLimit: 2,
    // В миграциях может быть несколько SQL-выражений (ALTER с проверками и т.д.)
    multipleStatements: true,
  });

  await db.promise().query(`
    CREATE TABLE IF NOT EXISTS schema_migrations (
      id INT AUTO_INCREMENT PRIMARY KEY,
      filename VARCHAR(255) NOT NULL UNIQUE,
      applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
  `);

  const dir = path.join(__dirname, '..', 'db', 'migrations');
  if (!fs.existsSync(dir)) {
    await db.promise().end();
    console.log('No migrations directory; nothing to apply.');
    return;
  }

  const files = fs
    .readdirSync(dir)
    .filter((f) => f.endsWith('.sql'))
    .sort();

  const [appliedRows] = await db.promise().query('SELECT filename FROM schema_migrations');
  const done = new Set(appliedRows.map((r) => r.filename));

  for (const filename of files) {
    if (done.has(filename)) continue;
    const full = path.join(dir, filename);
    const sql = fs.readFileSync(full, 'utf8').trim();
    if (sql.length > 0) {
      await db.promise().query(sql);
    }
    await db.promise().query('INSERT INTO schema_migrations (filename) VALUES (?)', [filename]);
    console.log(`Applied migration: ${filename}`);
  }

  await db.promise().end();
}

if (require.main === module) {
  runMigrations().catch((e) => {
    console.error(e?.message ?? e);
    process.exit(1);
  });
}

module.exports = { runMigrations };
