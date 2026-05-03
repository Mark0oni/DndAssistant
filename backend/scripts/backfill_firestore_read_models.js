#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Заполняет Firestore read-модели для всех пользователей и сессий.
 */

const mysql = require('mysql2');
require('dotenv').config();

const { createProjectionServices } = require('../services/projections/create_projection_services');

function requireEnv(name) {
  const value = process.env[name];
  if (!value || String(value).trim().length === 0) {
    throw new Error(`Missing required env: ${name}`);
  }
  return value;
}

async function main() {
  const db = mysql.createPool({
    host: requireEnv('DB_HOST'),
    user: requireEnv('DB_USER'),
    password: process.env.DB_PASS ?? '',
    database: requireEnv('DB_NAME'),
    waitForConnections: true,
    connectionLimit: 2,
  });

  const services = createProjectionServices({ db });
  if (!services.firestoreDb) {
    throw new Error('Firebase Admin is not configured');
  }

  const [userRows] = await db.promise().query('SELECT id FROM users ORDER BY id ASC');
  const [sessionRows] = await db.promise().query('SELECT id FROM sessions ORDER BY id ASC');

  console.log(`[backfill_firestore_read_models] users=${userRows.length} sessions=${sessionRows.length}`);

  for (const row of userRows) {
    const userId = Number(row.id);
    console.log(`[backfill] user ${userId}: friends`);
    await services.friendProjectionService.syncFriendListForUser(userId);

    console.log(`[backfill] user ${userId}: notifications`);
    await services.notificationProjectionService.syncNotificationsForUser(userId);

    console.log(`[backfill] user ${userId}: session cards`);
    await services.sessionProjectionService.syncUserSessionCards(userId);
  }

  for (const row of sessionRows) {
    const sessionId = Number(row.id);
    console.log(`[backfill] session ${sessionId}: root + participants + cards`);
    await services.sessionProjectionService.syncSession(sessionId);

    console.log(`[backfill] session ${sessionId}: journal`);
    await services.journalProjectionService.syncSessionJournal(sessionId);
  }

  await db.promise().end();
  console.log('[backfill_firestore_read_models] completed');
}

main().catch((error) => {
  console.error('[backfill_firestore_read_models] failed');
  console.error(String(error?.stack || error));
  process.exit(1);
});
