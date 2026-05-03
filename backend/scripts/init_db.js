#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Инициализирует базу данных с помощью скрипта init.sql.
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

async function main() {
  const host = requireEnv('DB_HOST');
  const user = requireEnv('DB_USER');
  const password = process.env.DB_PASS ?? '';
  const database = requireEnv('DB_NAME');

  const initPath = path.join(__dirname, '..', 'db', 'init.sql');
  if (!fs.existsSync(initPath)) {
    throw new Error(`init.sql not found at ${initPath}`);
  }

  const sql = fs.readFileSync(initPath, 'utf8');
  const db = mysql.createConnection({
    host,
    user,
    password,
    database,
    multipleStatements: true, // only for this init script
  });

  await db.promise().query(sql);
  await db.promise().end();
  console.log('DB schema ensured (init.sql)');
}

main().catch((e) => {
  console.error(e?.message ?? e);
  process.exit(1);
});

