#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Интеграционные тесты точечных ограничений и инициативы.
 */

const test = require('node:test');
const assert = require('node:assert/strict');
const express = require('express');
const request = require('supertest');

const { registerSessionActionRoutes } = require('../routes/domain/session_action_routes');
const { sessionStopBodySchema } = require('../schemas/joi_schemas');

class Forbidden extends Error {
  constructor(message) {
    super(message);
    this.statusCode = 403;
  }
}

class NotFound extends Error {
  constructor(message) {
    super(message);
    this.statusCode = 404;
  }
}

function asyncHandler(fn) {
  return (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);
}

function validateParams(_schema) {
  return (req, _res, next) => {
    req.validatedParams = req.params;
    next();
  };
}

function validateBody(schema) {
  return (req, res, next) => {
    const { error, value } = schema.validate(req.body ?? {});
    if (error) return res.status(400).json({ error: error.message });
    req.validated = value;
    next();
  };
}

function setupApp({ dbQueryImpl, assertSessionMasterImpl } = {}) {
  const db = {
    promise() {
      return {
        query: dbQueryImpl,
      };
    },
  };

  const app = express();
  app.use(express.json());
  const router = express.Router();

  registerSessionActionRoutes(router, {
    db,
    projectionServices: {
      sessionProjectionService: { syncSession: async () => {} },
      notificationProjectionService: { syncNotificationsForUser: async () => {} },
      firestoreDb: null,
    },
    readModelPaths: null,
    asyncHandler,
    validateBody,
    validateParams,
    authenticateToken: (req, _res, next) => {
      req.user = { userId: 7 };
      next();
    },
    requireMaster: (_req, _res, next) => next(),
    joinSessionForUser: async () => {},
    isFriendOf: async () => true,
    assertSessionMaster:
      assertSessionMasterImpl ??
      (async () => ({
        id: 10,
        master_id: 7,
        is_active: 0,
        allow_join_by_code: 1,
        invite_code: 'CODE',
        name: 'n',
        description: '',
        max_players: 5,
      })),
    assertSessionAccess: async () => {},
    generateCode: () => 'X',
    SESSION_ROW_COLS: 'id',
    SESSION_LIST_SELECT_S: 's.id',
    PARTICIPANT_ROW_COLS: 'id',
    PARTICIPANT_ROW_COLS_SP: 'sp.id',
    createSessionBodySchema: { validate: () => ({ value: {} }) },
    updateSessionBodySchema: { validate: () => ({ value: {} }) },
    sessionPathIdParamSchema: { validate: () => ({ value: {} }) },
    sessionParticipantPathParamSchema: { validate: () => ({ value: {} }) },
    sessionJoinInviteCodeBodySchema: { validate: () => ({ value: {} }) },
    sessionInviteFriendBodySchema: { validate: () => ({ value: { friendId: 2 } }) },
    participantHpBodySchema: { validate: () => ({ value: {} }) },
    combatTurnBodySchema: { validate: () => ({ value: {} }) },
    sessionReadyBodySchema: { validate: () => ({ value: {} }) },
    sessionJournalCreateBodySchema: { validate: () => ({ value: {} }) },
    sessionModeChangeBodySchema: { validate: () => ({ value: {} }) },
    sessionStopBodySchema,
    sessionActionBodySchema: { validate: () => ({ value: {} }) },
    sessionQuickActionBodySchema: { validate: () => ({ value: {} }) },
    sessionDiceRollBodySchema: { validate: () => ({ value: {} }) },
    NotFound,
    Forbidden,
    ValidationError: class ValidationError extends Error {},
  });

  app.use('/api', router);
  // Простейший error handler как в приложении.
  app.use((err, _req, res, _next) => {
    const status = Number(err?.statusCode || 500);
    res.status(status).json({ error: String(err?.message ?? err) });
  });

  return app;
}

test('invite запрещён при is_active=1', async () => {
  const app = setupApp({
    assertSessionMasterImpl: async () => ({ is_active: 1 }),
    dbQueryImpl: async () => [[], []],
  });
  const res = await request(app).post('/api/sessions/10/invite').send({ friendId: 2 });
  assert.equal(res.status, 403);
  assert.match(res.body.error, /Нельзя приглашать/);
});

test('update session запрещён при is_active=1', async () => {
  const calls = [];
  const app = setupApp({
    assertSessionMasterImpl: async () => ({ is_active: 1, invite_code: 'C', allow_join_by_code: 1, name: 'n', description: '' }),
    dbQueryImpl: async (sql) => {
      calls.push(String(sql));
      return [[], []];
    },
  });
  const res = await request(app).put('/api/sessions/10').send({ name: 'x' });
  assert.equal(res.status, 403);
  assert.match(res.body.error, /Нельзя менять настройки/);
  assert.equal(calls.some((q) => q.includes('UPDATE sessions')), false);
});

test('stop session: сбрасывает is_active и участников', async () => {
  const calls = [];
  const app = setupApp({
    dbQueryImpl: async (sql, params) => {
      calls.push({ sql: String(sql), params });
      // _detectModeColumn
      if (String(sql).includes("information_schema.columns") && String(sql).includes("table_name = 'sessions'")) {
        return [[], []];
      }
      return [{ affectedRows: 1 }, []];
    },
  });
  const res = await request(app).post('/api/sessions/10/stop').send({});
  assert.equal(res.status, 200);
  assert.equal(calls.some((c) => c.sql.includes('UPDATE sessions') && c.sql.includes('is_active = 0')), true);
  assert.equal(
    calls.some(
      (c) =>
        c.sql.includes('UPDATE session_participants') &&
        c.sql.includes('is_active = 0') &&
        c.sql.includes('is_ready = 0')
    ),
    true
  );
});

test('roll initiative: participant row dex_score used when no character sheet (d20 + dexMod)', async () => {
  const origRandom = Math.random;
  Math.random = () => 0; // d20 = 1
  try {
    const updates = [];
    const app = setupApp({
      dbQueryImpl: async (sql, params) => {
        const q = String(sql);
        if (q.includes('SELECT id, role, character_id, initiative, dex_score')) {
          return [[{ id: 1, role: 'legacy_slot', character_id: null, initiative: 0, dex_score: 14, created_at: new Date() }], []];
        }
        if (q.includes('SELECT id, ability_scores') && q.includes('FROM characters')) {
          return [[{ id: 99, ability_scores: JSON.stringify({ dex: 10 }) }], []];
        }
        if (q.startsWith('UPDATE session_participants SET initiative')) {
          updates.push({ sql: q, params });
          return [{ affectedRows: 1 }, []];
        }
        if (q.includes('ORDER BY initiative DESC')) {
          return [[{ id: 1 }], []];
        }
        return [[], []];
      },
    });
    const res = await request(app).post('/api/sessions/10/combat/initiative/roll').send({});
    assert.equal(res.status, 200);
    // 14 => mod +2, d20=1 => total=3
    assert.equal(updates.length >= 1, true);
    assert.equal(Number(updates[0].params[0]), 3);
  } finally {
    Math.random = origRandom;
  }
});

