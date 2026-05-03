#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты routes/helpers/sql_fragments.js (константы SELECT/JOIN).
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const {
  SESSION_ROW_COLS,
  SESSION_LIST_SELECT_S,
  PARTICIPANT_ROW_COLS,
  PARTICIPANT_ROW_COLS_SP,
  FRIEND_ROW_COLS,
  CHARACTER_ROW_COLS,
} = require('../../../routes/helpers/sql_fragments');

test('SESSION_ROW_COLS включает ключевые поля sessions', () => {
  assert.match(SESSION_ROW_COLS, /master_id/);
  assert.match(SESSION_ROW_COLS, /invite_code/);
  assert.ok(!SESSION_ROW_COLS.includes(';'));
});

test('SESSION_LIST_SELECT_S добавляет подзапросы master_name и master_avatar_url', () => {
  assert.match(SESSION_LIST_SELECT_S, /master_name/);
  assert.match(SESSION_LIST_SELECT_S, /master_avatar_url/);
});

test('PARTICIPANT_ROW_COLS_SP префиксует колонки sp.', () => {
  assert.ok(PARTICIPANT_ROW_COLS_SP.startsWith('sp.'));
  assert.ok(PARTICIPANT_ROW_COLS_SP.includes('sp.session_id'));
});

test('FRIEND_ROW_COLS и CHARACTER_ROW_COLS непустые', () => {
  assert.ok(FRIEND_ROW_COLS.length > 10);
  assert.ok(CHARACTER_ROW_COLS.includes('ability_scores'));
});
