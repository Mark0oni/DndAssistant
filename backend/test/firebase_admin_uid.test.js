#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты Firebase Admin UID.
 */
const test = require('node:test');
const assert = require('node:assert/strict');

const {
  ensureFirebaseUidForUser,
} = require('../services/firestore/admin');

function createFakeDb(initialUidByUserId) {
  const state = {
    users: new Map(Object.entries(initialUidByUserId).map(([k, v]) => [Number(k), v])),
  };

  return {
    state,
    promise() {
      return {
        async query(sql, params) {
          const q = String(sql).trim();
          if (q.startsWith('SELECT firebase_uid FROM users WHERE id = ? LIMIT 1')) {
            const userId = Number(params[0]);
            if (!state.users.has(userId)) return [[], []];
            return [[{ firebase_uid: state.users.get(userId) }], []];
          }
          if (q.includes('SET firebase_uid = ? WHERE id = ? AND (firebase_uid IS NULL')) {
            const [nextUid, userId] = [String(params[0]), Number(params[1])];
            const current = state.users.get(userId);
            if (current == null || String(current).trim() === '') {
              state.users.set(userId, nextUid);
            }
            return [{ affectedRows: 1 }, []];
          }
          if (q.includes('SET firebase_uid = ? WHERE id = ? AND firebase_uid = ?')) {
            const [nextUid, userId, expected] = [
              String(params[0]),
              Number(params[1]),
              String(params[2]),
            ];
            const current = state.users.get(userId);
            if (String(current) === expected) {
              state.users.set(userId, nextUid);
            }
            return [{ affectedRows: 1 }, []];
          }
          throw new Error(`Unexpected SQL in test fake: ${q}`);
        },
      };
    },
  };
}

test('ensureFirebaseUidForUser returns persisted UID after empty value update', async () => {
  const db = createFakeDb({ 7: '' });
  const uid = await ensureFirebaseUidForUser(db, 7);
  assert.equal(uid, db.state.users.get(7));
  assert.match(uid, /^fu_[a-f0-9]{32}$/);
});

test('ensureFirebaseUidForUser keeps stable uid after parallel calls', async () => {
  const db = createFakeDb({ 8: 'u_8' });
  const [uidA, uidB] = await Promise.all([
    ensureFirebaseUidForUser(db, 8),
    ensureFirebaseUidForUser(db, 8),
  ]);
  assert.equal(uidA, uidB);
  assert.equal(db.state.users.get(8), uidA);
  assert.match(uidA, /^fu_[a-f0-9]{32}$/);
});
