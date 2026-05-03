#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты MySQL Smoke.
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const express = require('express');
const mysql = require('mysql2');
const request = require('supertest');

const { createApiRouter } = require('../routes/api');

const skip = process.env.CI_MYSQL !== '1';

function requireEnv(name) {
  const v = process.env[name];
  if (!v || String(v).trim().length === 0) {
    throw new Error(`Missing required env: ${name}`);
  }
  return v;
}

test('MySQL: GET /api/health after init + migrations', { skip }, async () => {
  const db = mysql.createPool({
    host: requireEnv('DB_HOST'),
    user: requireEnv('DB_USER'),
    password: process.env.DB_PASS ?? '',
    database: requireEnv('DB_NAME'),
    waitForConnections: true,
    connectionLimit: 4,
  });

  const app = express();
  app.use(express.json({ limit: '2mb' }));
  app.use('/api', createApiRouter(db));

  const res = await request(app).get('/api/health');
  assert.equal(res.status, 200);
  assert.equal(res.body?.dbOk, true);

  await db.promise().end();
});
