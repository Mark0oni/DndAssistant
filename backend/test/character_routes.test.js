#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты маршрутов персонажей.
 */

const test = require('node:test');
const assert = require('node:assert/strict');
const express = require('express');
const request = require('supertest');

const { registerCharacterRoutes } = require('../routes/domain/character_routes');

test('выбор персонажа: игрок может привязать своего персонажа', async () => {
  const db = {
    promise() {
      return {
        query: async (sql) => {
          const q = String(sql);
          if (q.includes('FROM session_participants WHERE id = ?')) {
            return [[{ id: 1, session_id: 1, user_id: 7, role: 'player' }], []];
          }
          if (q.includes('FROM characters WHERE id = ? AND user_id = ?')) {
            return [[{ id: 42, name: 'Тестовый герой', current_hp: 11, max_hp: 11, armor_class: 16 }], []];
          }
          if (q.includes('UPDATE session_participants')) {
            return [{ affectedRows: 1 }, []];
          }
          if (q.includes('CREATE TABLE IF NOT EXISTS session_events')) {
            return [{ affectedRows: 0 }, []];
          }
          if (q.includes('INSERT INTO session_events')) {
            return [{ insertId: 1 }, []];
          }
          if (q.includes('INSERT INTO session_journal')) {
            return [{ insertId: 1 }, []];
          }
          if (q.includes('SELECT id') && q.includes('FROM session_events')) {
            return [[], []];
          }
          return [[], []];
        },
      };
    },
  };

  const app = express();
  app.use(express.json());
  const router = express.Router();
  registerCharacterRoutes(router, {
    db,
    projectionServices: {
      sessionProjectionService: { syncSession: async () => {} },
      journalProjectionService: { syncSessionJournal: async () => {} },
    },
    authenticateToken: (req, _res, next) => {
      req.user = { userId: 7 };
      next();
    },
    asyncHandler: (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next),
    validateParams: () => (req, _res, next) => {
      req.validatedParams = req.params;
      next();
    },
    validateBody: () => (req, _res, next) => {
      req.validated = req.body;
      next();
    },
    numericCharacterIdParamSchema: {},
    sessionParticipantPathParamSchema: {},
    sessionParticipantCharacterBodySchema: {},
    CHARACTER_ROW_COLS: 'id, name, current_hp, max_hp, armor_class',
    PARTICIPANT_ROW_COLS: 'id, session_id, user_id, role',
    NotFound: class NotFound extends Error {},
    Forbidden: class Forbidden extends Error {},
  });
  app.use('/api', router);

  const response = await request(app)
    .put('/api/sessions/1/participants/1/character')
    .send({ character_id: 42 });

  assert.equal(response.status, 200);
  assert.equal(response.body.character_id, 42);
});

test('синхронизация: при ER_DUP_ENTRY вставляем персонажа без id и возвращаем insertId', async () => {
  let insertWithIdCalls = 0;
  const db = {
    promise() {
      return {
        query: async (sql) => {
          const q = String(sql);
          if (q.includes('information_schema.columns')) {
            return [[], []];
          }
          if (q.includes('FROM characters WHERE id = ? AND user_id = ?')) {
            return [[], []];
          }
          if (q.includes('INSERT INTO characters') && q.includes('id, user_id')) {
            insertWithIdCalls += 1;
            const err = new Error('Duplicate');
            err.code = 'ER_DUP_ENTRY';
            throw err;
          }
          if (q.includes('INSERT INTO characters') && q.includes('user_id, name')) {
            return [{ insertId: 901 }, []];
          }
          return [[], []];
        },
      };
    },
  };

  const app = express();
  app.use(express.json());
  const router = express.Router();
  registerCharacterRoutes(router, {
    db,
    projectionServices: {
      sessionProjectionService: { syncSessionsForUser: async () => {} },
    },
    authenticateToken: (req, _res, next) => {
      req.user = { userId: 99 };
      next();
    },
    asyncHandler: (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next),
    validateParams: () => (_req, _res, next) => next(),
    validateBody: () => (_req, _res, next) => next(),
    numericCharacterIdParamSchema: {},
    sessionParticipantPathParamSchema: {},
    sessionParticipantCharacterBodySchema: {},
    CHARACTER_ROW_COLS: 'id',
    PARTICIPANT_ROW_COLS: 'id',
    NotFound: class NotFound extends Error {},
    Forbidden: class Forbidden extends Error {},
    ValidationError: class ValidationError extends Error {},
  });
  app.use('/api', router);

  const response = await request(app)
    .post('/api/characters/sync')
    .send({
      id: 1,
      name: 'Герой',
      level: 1,
      experience: 0,
      race: 'Человек',
      characterClass: 'Варвар',
      background: 'Бездомный',
      alignment: 'Нейтральный',
      abilityScores: '{}',
      inspiration: 0,
      maxHp: 12,
      currentHp: 12,
      armorClass: 14,
      speed: 30,
      savingThrows: '{}',
      skills: '{}',
      expertiseSkills: '[]',
      deathSaveSuccess: 0,
      deathSaveFail: 0,
      hitDiceType: 'd12',
      hitDiceUsed: 0,
      conditions: '[]',
      attacks: '[]',
      equipment: '[]',
      currency: '{}',
      knownSpells: '[]',
      spellSlots: '{}',
      spellcastingAbility: null,
    });

  assert.equal(response.status, 200);
  assert.equal(insertWithIdCalls, 1);
  assert.equal(response.body.id, 901);
  assert.equal(response.body.success, true);
});

test('GET /characters/:id — мастер или соучастник кампании может читать чужой привязанный лист', async () => {
  const CHARACTER_ROW_COLS_FULL =
    'id, user_id, name, level, experience, race, character_class, background, alignment, ability_scores, inspiration, max_hp, current_hp, armor_class, speed, saving_throws, skills, expertise_skills, death_save_success, death_save_fail, hit_dice_type, hit_dice_used, conditions, attacks, equipment, currency, known_spells, spell_slots, spellcasting_ability, created_at';

  const sharedRow = {
    id: 42,
    user_id: 8,
    name: 'Герой игрока',
    level: 3,
    experience: 900,
    race: 'Человек',
    character_class: 'Плут',
    background: 'Шарлатан',
    alignment: 'Хаотичный добрый',
    ability_scores: '{}',
    inspiration: 0,
    max_hp: 20,
    current_hp: 20,
    armor_class: 15,
    speed: '30',
    saving_throws: '{}',
    skills: '{}',
    expertise_skills: '[]',
    death_save_success: 0,
    death_save_fail: 0,
    hit_dice_type: 'd8',
    hit_dice_used: 0,
    conditions: '[]',
    attacks: '[]',
    equipment: '[]',
    currency: '{}',
    known_spells: '[]',
    spell_slots: '{}',
    spellcasting_ability: null,
    created_at: new Date('2020-01-01'),
  };

  const db = {
    promise() {
      return {
        query: async (sql) => {
          const q = String(sql);
          if (q.includes('FROM characters WHERE id = ? AND user_id = ?')) {
            return [[], []];
          }
          if (
            q.includes('FROM characters c') &&
            q.includes('INNER JOIN session_participants sp') &&
            q.includes('sessions s')
          ) {
            return [[sharedRow], []];
          }
          return [[], []];
        },
      };
    },
  };

  const app = express();
  app.use(express.json());
  const router = express.Router();
  registerCharacterRoutes(router, {
    db,
    projectionServices: {},
    authenticateToken: (req, _res, next) => {
      req.user = { userId: 1 };
      next();
    },
    asyncHandler: (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next),
    validateParams: () => (req, _res, next) => {
      req.validatedParams = req.params;
      next();
    },
    validateBody: () => (_req, _res, next) => next(),
    numericCharacterIdParamSchema: {},
    sessionParticipantPathParamSchema: {},
    sessionParticipantCharacterBodySchema: {},
    CHARACTER_ROW_COLS: CHARACTER_ROW_COLS_FULL,
    PARTICIPANT_ROW_COLS: 'id',
    NotFound: class NotFound extends Error {
      constructor(m) {
        super(m);
        this.statusCode = 404;
      }
    },
    Forbidden: class Forbidden extends Error {},
    ValidationError: class ValidationError extends Error {},
  });
  app.use('/api', router);

  const response = await request(app).get('/api/characters/42');
  assert.equal(response.status, 200);
  assert.equal(response.body.name, 'Герой игрока');
  assert.equal(response.body.id, 42);
});
