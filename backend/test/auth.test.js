#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты аутентификации и авторизации.
 */
const test = require('node:test');
const assert = require('node:assert/strict');

const express = require('express');
const request = require('supertest');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const { createApiRouter } = require('../routes/api');

process.env.NODE_ENV = 'test';

function createFakeDb() {
  const users = [];
  const refreshTokens = new Map(); // userId -> tokenHash
  const authSessions = new Map(); // sid -> { user_id, refresh_token_hash, revoked_at }
  const passwordResetTokens = [];
  const projectionOutbox = [];
  let projectionOutboxAutoId = 1;
  let userAutoId = 1;
  let prtAutoId = 1;

  const db = {
    promise() {
      return {
        // mysql2 отдаёт [rows, fields]
        async query(sql, params) {
          const q = String(sql).trim();

          if (
            q.startsWith('CREATE TABLE IF NOT EXISTS projection_outbox')
          ) {
            return [{ affectedRows: 0 }, []];
          }

          if (
            q.startsWith('INSERT INTO projection_outbox')
          ) {
            const [taskType, payloadJson] = params;
            projectionOutbox.push({
              id: projectionOutboxAutoId++,
              task_type: String(taskType),
              payload_json: typeof payloadJson === 'string' ? JSON.parse(payloadJson) : payloadJson,
              status: 'pending',
              attempts: 0,
              available_at: new Date(),
              last_error: null,
            });
            return [{ affectedRows: 1 }, []];
          }

          if (
            q.startsWith('SELECT id, task_type, payload_json, attempts') &&
            q.includes('FROM projection_outbox')
          ) {
            const limit = Number(params[0] ?? 20);
            const rows = projectionOutbox
              .filter((r) => r.status === 'pending')
              .slice(0, limit)
              .map((r) => ({
                id: r.id,
                task_type: r.task_type,
                payload_json: r.payload_json,
                attempts: r.attempts,
              }));
            return [rows, []];
          }

          if (
            q.startsWith("UPDATE projection_outbox SET status = 'done'")
          ) {
            const id = Number(params[0]);
            const row = projectionOutbox.find((r) => r.id === id);
            if (row) row.status = 'done';
            return [{ affectedRows: row ? 1 : 0 }, []];
          }

          if (
            q.startsWith('UPDATE projection_outbox') &&
            q.includes('SET attempts = ?')
          ) {
            const [attempts, lastError, status, _delay, idRaw] = params;
            const id = Number(idRaw);
            const row = projectionOutbox.find((r) => r.id === id);
            if (row) {
              row.attempts = Number(attempts);
              row.last_error = String(lastError);
              row.status = String(status);
            }
            return [{ affectedRows: row ? 1 : 0 }, []];
          }

          if (
            q.startsWith('SELECT * FROM users WHERE login = ?') ||
            q.startsWith(
              'SELECT id, login, email, password_hash, real_name, age, experience, preferred_role, roles, avatar_url, created_at, game_tab_entry_completed FROM users WHERE login = ?'
            )
          ) {
            const login = params[0];
            return [users.filter((u) => u.login === login), []];
          }

          if (q.startsWith('SELECT id FROM users WHERE login = ? AND id != ?')) {
            const [login, excludeId] = params;
            const u = users.find(
              (x) => x.login === login && Number(x.id) !== Number(excludeId)
            );
            return [u ? [{ id: u.id }] : [], []];
          }

          if (q.startsWith('SELECT id FROM users WHERE login = ?')) {
            const login = params[0];
            const u = users.find((x) => x.login === login);
            return [u ? [{ id: u.id }] : [], []];
          }

          if (q.startsWith('SELECT id FROM users WHERE LOWER(TRIM(email)) = ? AND id != ?')) {
            const [emailRaw, excludeId] = params;
            const email = String(emailRaw ?? '').toLowerCase();
            const u = users.find(
              (x) =>
                String(x.email ?? '')
                  .trim()
                  .toLowerCase() === email && Number(x.id) !== Number(excludeId)
            );
            return [u ? [{ id: u.id }] : [], []];
          }

          if (
            q.startsWith('SELECT id FROM users WHERE email = ?') ||
            q.startsWith('SELECT id FROM users WHERE LOWER(TRIM(email)) = ?')
          ) {
            const email = String(params[0] ?? '').toLowerCase();
            const u = users.find((x) => String(x.email ?? '').toLowerCase() === email);
            return [u ? [{ id: u.id }] : [], []];
          }

          if (
            q.startsWith(
              'SELECT id, login, email, real_name, age, experience, preferred_role, roles, avatar_url, created_at, game_tab_entry_completed FROM users WHERE id = ?'
            ) ||
            q.startsWith(
              'SELECT id, login, firebase_uid, email, real_name, age, experience, preferred_role, roles, avatar_url, created_at, game_tab_entry_completed FROM users WHERE id = ?'
            )
          ) {
            const id = params[0];
            const u = users.find((x) => x.id === id);
            if (!u) return [[], []];
            const { password_hash, ...safe } = u;
            return [[safe], []];
          }

          if (q.startsWith('SELECT id, password_hash FROM users WHERE id = ?')) {
            const id = params[0];
            const u = users.find((x) => x.id === id);
            return [u ? [{ id: u.id, password_hash: u.password_hash }] : [], []];
          }

          if (
            q.startsWith('SELECT id, login, email FROM users WHERE email = ? LIMIT 1') ||
            q.startsWith('SELECT id, login, email FROM users WHERE LOWER(TRIM(email)) = ? LIMIT 1')
          ) {
            const email = String(params[0] ?? '').toLowerCase();
            const u = users.find((x) => String(x.email ?? '').toLowerCase() === email);
            return [u ? [{ id: u.id, login: u.login, email: u.email }] : [], []];
          }

          if (q.startsWith('SELECT login FROM users WHERE id = ?')) {
            const id = params[0];
            const u = users.find((x) => x.id === id);
            return [u ? [{ login: u.login }] : [], []];
          }

          if (q.startsWith('INSERT INTO users')) {
            let firebase_uid = null;
            let login;
            let email = null;
            let password_hash;
            let real_name;
            let age;
            let experience;
            let preferred_role;
            let game_tab_entry_completed = 1;
            if (
              q.includes(
                '(firebase_uid, login, email, password_hash, real_name, age, experience, preferred_role, game_tab_entry_completed)'
              )
            ) {
              [
                firebase_uid,
                login,
                email,
                password_hash,
                real_name,
                age,
                experience,
                preferred_role,
              ] = params;
              game_tab_entry_completed = 0;
            } else if (
              q.includes('(firebase_uid, login, email, password_hash, real_name, age, experience, preferred_role)')
            ) {
              [
                firebase_uid,
                login,
                email,
                password_hash,
                real_name,
                age,
                experience,
                preferred_role,
              ] = params;
            } else {
              [login, email, password_hash, real_name, age, experience, preferred_role] = params;
            }
            const now = new Date().toISOString();
            users.push({
              id: userAutoId++,
              firebase_uid,
              login,
              email,
              password_hash,
              real_name,
              age,
              experience,
              preferred_role,
              roles: null,
              avatar_url: null,
              created_at: now,
              game_tab_entry_completed,
            });
            return [{ insertId: users[users.length - 1].id }, []];
          }

          if (q.startsWith('INSERT INTO refresh_tokens')) {
            const [user_id, tokenHash] = params;
            refreshTokens.set(user_id, tokenHash);
            return [{ affectedRows: 1 }, []];
          }

          if (q.startsWith('SELECT * FROM refresh_tokens WHERE token = ? OR token = ?')) {
            const tokenHash = params[0];
            const entry = [...refreshTokens.entries()].find(([, v]) => v === tokenHash);
            if (!entry) return [[], []];
            const [user_id, token] = entry;
            return [[{ user_id, token }], []];
          }

          if (q.startsWith('UPDATE refresh_tokens SET token = ? WHERE user_id = ?')) {
            const [tokenHash, user_id] = params;
            refreshTokens.set(user_id, tokenHash);
            return [{ affectedRows: 1 }, []];
          }

          if (q.startsWith('DELETE FROM refresh_tokens WHERE token = ?')) {
            const tokenHash = params[0];
            for (const [userId, v] of refreshTokens.entries()) {
              if (v === tokenHash) refreshTokens.delete(userId);
            }
            return [{ affectedRows: 1 }, []];
          }

          if (q.startsWith('INSERT INTO auth_sessions')) {
            const [id, user_id, refresh_token_hash] = params;
            authSessions.set(id, {
              id,
              user_id,
              refresh_token_hash,
              revoked_at: null,
            });
            return [{ affectedRows: 1 }, []];
          }

          if (q.startsWith('SELECT id, user_id, refresh_token_hash, revoked_at FROM auth_sessions WHERE id = ?')) {
            const id = params[0];
            const s = authSessions.get(id);
            return [s ? [s] : [], []];
          }

          if (q.startsWith('UPDATE auth_sessions SET last_used_at = NOW()')) {
            return [{ affectedRows: 1 }, []];
          }

          if (q.startsWith('UPDATE auth_sessions SET refresh_token_hash = ?')) {
            const [hash, id] = params;
            const s = authSessions.get(id);
            if (s) s.refresh_token_hash = hash;
            return [{ affectedRows: 1 }, []];
          }

          if (q.startsWith('UPDATE auth_sessions SET revoked_at = NOW() WHERE user_id = ?')) {
            const user_id = params[0];
            for (const s of authSessions.values()) {
              if (s.user_id === user_id) s.revoked_at = new Date().toISOString();
            }
            return [{ affectedRows: 1 }, []];
          }

          if (q.startsWith('UPDATE auth_sessions SET revoked_at = NOW() WHERE id = ?')) {
            const id = params[0];
            const s = authSessions.get(id);
            if (s) s.revoked_at = new Date().toISOString();
            return [{ affectedRows: 1 }, []];
          }

          if (q.startsWith('DELETE FROM password_reset_tokens WHERE user_id = ?')) {
            const userId = params[0];
            let removed = 0;
            for (let i = passwordResetTokens.length - 1; i >= 0; i--) {
              if (passwordResetTokens[i].user_id === userId) {
                passwordResetTokens.splice(i, 1);
                removed += 1;
              }
            }
            return [{ affectedRows: removed }, []];
          }

          if (q.startsWith('INSERT INTO password_reset_tokens')) {
            const [user_id, token_hash, expires_at] = params;
            const exp =
              expires_at instanceof Date ? expires_at : new Date(String(expires_at));
            const id = prtAutoId++;
            passwordResetTokens.push({
              id,
              user_id,
              token_hash,
              expires_at: exp,
              used_at: null,
            });
            return [{ insertId: id, affectedRows: 1 }, []];
          }

          if (q.startsWith('SELECT id, user_id FROM password_reset_tokens')) {
            const tokenHash = params[0];
            const now = new Date();
            const hit = passwordResetTokens.find(
              (t) =>
                t.token_hash === tokenHash &&
                t.used_at == null &&
                t.expires_at > now
            );
            return [hit ? [{ id: hit.id, user_id: hit.user_id }] : [], []];
          }

          if (q.startsWith('UPDATE users SET') && q.includes('WHERE id = ?')) {
            const id = Number(params[params.length - 1]);
            const u = users.find((x) => Number(x.id) === id);
            if (!u) return [{ affectedRows: 0 }, []];
            const whereIdx = q.indexOf(' WHERE id = ?');
            const setClause = q.slice('UPDATE users SET'.length, whereIdx).trim();
            const parts = setClause.split(', ').map((p) => p.trim());
            for (let i = 0; i < parts.length; i++) {
              const field = parts[i].replace(/\s*=\s*\?\s*$/, '').trim();
              u[field] = params[i];
            }
            return [{ affectedRows: 1 }, []];
          }

          // Projection queries triggered by auth routes.
          // In auth tests we only validate auth behavior, so empty read-model
          // snapshots are sufficient and prevent noisy "unsupported query" logs.
          if (
            (q.startsWith('SELECT') &&
              q.includes('AS friend_user_id') &&
              q.includes('FROM friends f')) ||
            (q.startsWith('SELECT') &&
              q.includes('AS request_id') &&
              q.includes('FROM friends f')) ||
            (q.startsWith('SELECT') &&
              q.includes('FROM session_invites si') &&
              q.includes("si.status = 'pending'")) ||
            (q.startsWith('SELECT friend_id') &&
              q.includes('FROM friends') &&
              q.includes("status = 'accepted'")) ||
            (q.startsWith('SELECT DISTINCT s.id') && q.includes('FROM sessions s'))
          ) {
            return [[], []];
          }

          throw new Error(`FakeDB: unsupported query: ${q}`);
        },
      };
    },
  };

  return db;
}

function createTestApp(db) {
  process.env.JWT_ACCESS_SECRET = 'test_access_secret';
  process.env.JWT_REFRESH_SECRET = 'test_refresh_secret';

  const app = express();
  app.use(express.json());
  app.use('/api', createApiRouter(db));
  return app;
}

test('auth: register -> login -> refresh returns new access+refresh', async () => {
  const db = createFakeDb();
  const app = createTestApp(db);

  const reg = await request(app).post('/api/register').send({
    login: 'alice',
    email: 'alice@example.com',
    password: 'password123',
    real_name: 'Alice',
    age: 25,
    experience: 'beginner',
    preferred_role: 'Игрок',
  });
  assert.equal(reg.statusCode, 201);

  const login = await request(app).post('/api/login').send({
    login: 'alice',
    password: 'password123',
  });
  assert.equal(login.statusCode, 200);
  assert.equal(typeof login.body.accessToken, 'string');
  assert.equal(typeof login.body.refreshToken, 'string');
  const decodedLoginRefresh = jwt.decode(login.body.refreshToken);
  assert.ok(decodedLoginRefresh && decodedLoginRefresh.sid);

  const refresh = await request(app).post('/api/refresh').send({
    refreshToken: login.body.refreshToken,
  });
  assert.equal(refresh.statusCode, 200);
  assert.equal(typeof refresh.body.accessToken, 'string');
  assert.equal(typeof refresh.body.refreshToken, 'string');
  const decodedNewRefresh = jwt.decode(refresh.body.refreshToken);
  assert.ok(decodedNewRefresh && decodedNewRefresh.sid);
  assert.equal(decodedNewRefresh.sid, decodedLoginRefresh.sid);

  // После ротации старый refresh должен отклоняться (повторное использование / несовпадение)
  const reuse = await request(app).post('/api/refresh').send({
    refreshToken: login.body.refreshToken,
  });
  assert.equal(reuse.statusCode, 403);
});

test('security: /user must not expose password_hash', async () => {
  const db = createFakeDb();
  const app = createTestApp(db);

  const password_hash = await bcrypt.hash('password123', 10);
  await db
    .promise()
    .query(
      `INSERT INTO users (login, email, password_hash, real_name, age, experience, preferred_role)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      ['bob', 'bob@example.com', password_hash, null, null, 'beginner', 'Игрок']
    );

  const login = await request(app).post('/api/login').send({
    login: 'bob',
    password: 'password123',
  });
  assert.equal(login.statusCode, 200);

  const me = await request(app)
    .get('/api/user')
    .set('Authorization', `Bearer ${login.body.accessToken}`);
  assert.equal(me.statusCode, 200);
  assert.equal(me.body.password_hash, undefined);
  assert.equal(me.body.login, 'bob');
  assert.equal(me.body.email, 'bob@example.com');
});

test('validation: login rejects empty body fields', async () => {
  const db = createFakeDb();
  const app = createTestApp(db);

  const bad = await request(app).post('/api/login').send({ login: '', password: 'x' });
  assert.equal(bad.statusCode, 400);
  assert.ok(String(bad.body?.error || '').length > 0);
});

test('validation: register rejects password shorter than 10', async () => {
  const db = createFakeDb();
  const app = createTestApp(db);

  const bad = await request(app).post('/api/register').send({
    login: 'u1',
    email: 'u1@example.com',
    password: '123456789',
    experience: 'beginner',
    preferred_role: 'Игрок',
  });
  assert.equal(bad.statusCode, 400);
  assert.match(bad.body?.error || '', /10/);
});

test('validation: register rejects age under 13', async () => {
  const db = createFakeDb();
  const app = createTestApp(db);

  const bad = await request(app).post('/api/register').send({
    login: 'young',
    email: 'young@example.com',
    password: 'password123',
    age: 12,
    experience: 'beginner',
    preferred_role: 'Игрок',
  });
  assert.equal(bad.statusCode, 400);
});

test('validation: change-password rejects new password equal to old', async () => {
  const db = createFakeDb();
  const app = createTestApp(db);

  await request(app).post('/api/register').send({
    login: 'samepw',
    email: 'samepw@example.com',
    password: 'password123',
    age: 20,
    experience: 'beginner',
    preferred_role: 'Игрок',
  });

  const login = await request(app).post('/api/login').send({
    login: 'samepw',
    password: 'password123',
  });
  assert.equal(login.statusCode, 200);

  const r = await request(app)
    .put('/api/user/password')
    .set('Authorization', `Bearer ${login.body.accessToken}`)
    .send({ oldPassword: 'password123', newPassword: 'password123' });
  assert.equal(r.statusCode, 400);
  assert.match(String(r.body?.error || ''), /отличаться/);
});

test('auth: refresh without token returns 401', async () => {
  const db = createFakeDb();
  const app = createTestApp(db);

  const r = await request(app).post('/api/refresh').send({});
  assert.equal(r.statusCode, 401);
  assert.equal(r.body.error, 'Токен не предоставлен');
});

test('auth: forgot-password returns token in test env and reset updates password', async () => {
  const db = createFakeDb();
  const app = createTestApp(db);

  const password_hash = await bcrypt.hash('password123', 10);
  await db
    .promise()
    .query(
      `INSERT INTO users (login, email, password_hash, real_name, age, experience, preferred_role)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      ['carol', 'carol@example.com', password_hash, null, null, 'beginner', 'Игрок']
    );

  const forgot = await request(app).post('/api/auth/forgot-password').send({
    email: 'carol@example.com',
  });
  assert.equal(forgot.statusCode, 200);
  assert.equal(typeof forgot.body.resetToken, 'string');
  assert.ok(forgot.body.resetToken.length > 10);

  const reset = await request(app).post('/api/auth/reset-password').send({
    token: forgot.body.resetToken,
    newPassword: 'newpassword456',
  });
  assert.equal(reset.statusCode, 200);

  const loginOld = await request(app).post('/api/login').send({
    login: 'carol',
    password: 'password123',
  });
  assert.equal(loginOld.statusCode, 400);

  const loginNew = await request(app).post('/api/login').send({
    login: 'carol',
    password: 'newpassword456',
  });
  assert.equal(loginNew.statusCode, 200);
});

test('validation: forgot-password rejects empty email', async () => {
  const db = createFakeDb();
  const app = createTestApp(db);

  const r = await request(app).post('/api/auth/forgot-password').send({ email: '' });
  assert.equal(r.statusCode, 400);
});

test('auth: username-available returns false for existing login', async () => {
  const db = createFakeDb();
  const app = createTestApp(db);

  await request(app).post('/api/register').send({
    login: 'taken',
    email: 'taken@example.com',
    password: 'password123',
    age: 20,
    experience: 'beginner',
    preferred_role: 'Игрок',
  });

  const checkTaken = await request(app).get('/api/auth/username-available').query({ login: 'taken' });
  assert.equal(checkTaken.statusCode, 200);
  assert.equal(checkTaken.body.available, false);

  const checkFree = await request(app).get('/api/auth/username-available').query({ login: 'free' });
  assert.equal(checkFree.statusCode, 200);
  assert.equal(checkFree.body.available, true);
});

test('auth: PUT /user/profile persists email (including from null)', async () => {
  const db = createFakeDb();
  const app = createTestApp(db);

  const password_hash = await bcrypt.hash('password123', 10);
  await db
    .promise()
    .query(
      `INSERT INTO users (login, email, password_hash, real_name, age, experience, preferred_role)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      ['profmail', null, password_hash, null, null, 'beginner', 'Игрок']
    );

  const login = await request(app).post('/api/login').send({
    login: 'profmail',
    password: 'password123',
  });
  assert.equal(login.statusCode, 200);

  const put = await request(app)
    .put('/api/user/profile')
    .set('Authorization', `Bearer ${login.body.accessToken}`)
    .send({
      username: 'profmail',
      email: 'newmail@example.com',
      realName: null,
      age: null,
    });
  assert.equal(put.statusCode, 200, String(put.body?.error ?? put.text));
  assert.equal(put.body.email, 'newmail@example.com');

  const me = await request(app)
    .get('/api/user')
    .set('Authorization', `Bearer ${login.body.accessToken}`);
  assert.equal(me.statusCode, 200);
  assert.equal(me.body.email, 'newmail@example.com');
});


