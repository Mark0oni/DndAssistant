#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты сервиса струтурированных действий режима исследования/действий.
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const { joinSessionForUser } = require('../routes/helpers/session_join');
const { SessionCombatService } = require('../services/session/session_combat_service');
const { SessionDiceService } = require('../services/session/session_dice_service');
const { SessionActionService } = require('../services/session/session_action_service');

function createDbMock({ queryImpl }) {
  return {
    promise() {
      return {
        query: queryImpl,
      };
    },
  };
}

test('join by code: добавляет участника в сессию', async () => {
  const calls = [];
  const db = createDbMock({
    queryImpl: async (sql, params) => {
      calls.push({ sql: String(sql), params });
      if (String(sql).includes('SELECT 1 FROM session_invites')) return [[], []];
      if (String(sql).includes('INSERT INTO session_participants')) return [{ affectedRows: 1 }, []];
      if (String(sql).includes('UPDATE session_invites SET status')) return [{ affectedRows: 1 }, []];
      return [[], []];
    },
  });
  await joinSessionForUser({
    db,
    session: { id: 10, master_id: 1, allow_join_by_code: 1 },
    userId: 2,
    isFriendOf: async () => false,
    Forbidden: class Forbidden extends Error {},
  });
  assert.equal(calls.some((c) => c.sql.includes('INSERT INTO session_participants')), true);
});

test('join: мастер не может присоединиться к своей сессии', async () => {
  class Forbidden extends Error {}
  const db = createDbMock({
    queryImpl: async () => [[], []],
  });
  await assert.rejects(
    () =>
      joinSessionForUser({
        db,
        session: { id: 10, master_id: 7, allow_join_by_code: 1, is_active: 0 },
        userId: 7,
        isFriendOf: async () => true,
        Forbidden,
      }),
    Forbidden
  );
});

test('join: лимит игроков в сессии достигнут', async () => {
  class Forbidden extends Error {}
  const db = createDbMock({
    queryImpl: async (sql) => {
      const q = String(sql);
      if (q.includes('SELECT COUNT(*) AS participants_count')) {
        return [[{ participants_count: 8 }], []];
      }
      if (q.includes('SELECT 1 FROM session_invites')) return [[], []];
      return [[], []];
    },
  });
  await assert.rejects(
    () =>
      joinSessionForUser({
        db,
        session: { id: 10, master_id: 1, allow_join_by_code: 1, is_active: 0, max_players: 8 },
        userId: 2,
        isFriendOf: async () => true,
        Forbidden,
      }),
    (e) => e instanceof Forbidden && String(e.message).includes('Лимит игроков')
  );
});

test('изменение HP: combat service пишет обновление и событие', async () => {
  const eventCalls = [];
  const db = createDbMock({
    queryImpl: async (sql) => {
      if (String(sql).includes('UPDATE session_participants SET current_hp')) {
        return [{ affectedRows: 1 }, []];
      }
      return [[], []];
    },
  });
  const service = new SessionCombatService({
    db,
    projectionServices: {},
    sessionEventService: {
      appendEvent: async (payload) => {
        eventCalls.push(payload);
      },
    },
  });
  const ok = await service.updateHp({
    sessionId: 7,
    participantId: 17,
    actorUserId: 1,
    hp: 9,
  });
  assert.equal(ok, true);
  assert.equal(eventCalls.length, 1);
  assert.equal(eventCalls[0].eventType, 'participant_hp_changed');
});

test('переход хода: action service создает событие действия', async () => {
  const eventCalls = [];
  const actionService = new SessionActionService({
    sessionEventService: {
      appendEvent: async (payload) => {
        eventCalls.push(payload);
      },
    },
  });
  const result = await actionService.execute({
    sessionId: 4,
    actorUserId: 2,
    participantId: 8,
    actionType: 'player_note',
    payload: { note: 'Готов к двери' },
  });
  assert.equal(result.actionType, 'player_note');
  assert.equal(eventCalls[0].eventType, 'session_action');
});

test('бросок кубика: dice service возвращает результат и событие', async () => {
  const eventCalls = [];
  const service = new SessionDiceService({
    sessionEventService: {
      appendEvent: async (payload) => {
        eventCalls.push(payload);
      },
    },
  });
  const roll = await service.roll({
    sessionId: 12,
    actorUserId: 5,
    formula: '1d20+3',
    rollContext: 'initiative',
    sourceType: 'manual',
  });
  assert.equal(typeof roll.result.total, 'number');
  assert.equal(eventCalls.length, 1);
  assert.equal(eventCalls[0].eventType, 'dice_roll');
});
