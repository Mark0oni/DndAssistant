#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Регрессии Joi-схем для «Игрового стола».
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const {
  createSessionBodySchema,
  updateSessionBodySchema,
  sessionModeChangeBodySchema,
  sessionStopBodySchema,
} = require('../schemas/joi_schemas');

test('createSession: maxPlayers не может быть больше 8', () => {
  const r = createSessionBodySchema.validate({
    name: 'Тест',
    allowJoinByCode: true,
    maxPlayers: 9,
  });
  assert.equal(Boolean(r.error), true);
});

test('updateSession: maxPlayers не может быть больше 8', () => {
  const r = updateSessionBodySchema.validate({ maxPlayers: 99 });
  assert.equal(Boolean(r.error), true);
});

test('mode change: принимает narration/actions/battle', () => {
  for (const mode of ['narration', 'actions', 'battle']) {
    const r = sessionModeChangeBodySchema.validate({ mode });
    assert.equal(Boolean(r.error), false);
  }
});

test('stop session: reason <= 500', () => {
  assert.equal(Boolean(sessionStopBodySchema.validate({}).error), false);
  assert.equal(Boolean(sessionStopBodySchema.validate({ reason: '' }).error), false);
  assert.equal(Boolean(sessionStopBodySchema.validate({ reason: 'ok' }).error), false);
  assert.equal(Boolean(sessionStopBodySchema.validate({ reason: 'x'.repeat(501) }).error), true);
});

