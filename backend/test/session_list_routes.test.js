#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты маршрутов списка сессий.
 */

const test = require('node:test');
const assert = require('node:assert/strict');
const express = require('express');
const request = require('supertest');

const { registerSessionListRoutes } = require('../routes/domain/session_list_routes');

function setupApp() {
  const db = {
    promise() {
      return {
        query: async (sql) => {
          const q = String(sql);
          if (q.includes('SELECT preferred_role, roles FROM users WHERE id = ?')) {
            return [[{ preferred_role: 'Игрок', roles: '["Игрок","Мастер"]' }], []];
          }
          if (q.includes('FROM session_invites si') && q.includes('WHERE si.user_id = ?')) {
            return [[{ session_id: 2, session_name: 'Тест', from_user: 'dm', status: 'pending', created_at: new Date().toISOString() }], []];
          }
          if (q.includes('FROM sessions s')) {
            return [[{ id: 2, name: 'Тест', master_id: 1, participants_count: 2 }], []];
          }
          return [[], []];
        },
      };
    },
  };

  const app = express();
  const router = express.Router();
  registerSessionListRoutes(router, {
    db,
    authenticateToken: (req, _res, next) => {
      req.user = { userId: 7 };
      next();
    },
    getUserRoles: () => ({ hasMaster: true, hasPlayer: true }),
  });
  app.use('/api', router);
  return app;
}

test('список сессий: возвращает data', async () => {
  const app = setupApp();
  const response = await request(app).get('/api/sessions');
  assert.equal(response.status, 200);
  assert.equal(Array.isArray(response.body.data), true);
});

test('доступные сессии: возвращает data', async () => {
  const app = setupApp();
  const response = await request(app).get('/api/sessions/available');
  assert.equal(response.status, 200);
  assert.equal(Array.isArray(response.body.data), true);
});

test('инвайты в сессии: возвращает pending приглашения', async () => {
  const app = setupApp();
  const response = await request(app).get('/api/sessions/invites');
  assert.equal(response.status, 200);
  assert.equal(Array.isArray(response.body.data), true);
});
