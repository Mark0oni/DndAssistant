#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты утилит для проекций в Firestore: setDocsByPath и deleteDocsByPath.
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const {
  deleteDocsByPath,
  setDocsByPath,
} = require('../services/projections/utils');

function createFakeFirestore() {
  const commits = [];
  return {
    commits,
    doc(path) {
      return { path };
    },
    batch() {
      const ops = [];
      return {
        set(ref, data) {
          ops.push({ type: 'set', path: ref.path, data });
        },
        delete(ref) {
          ops.push({ type: 'delete', path: ref.path });
        },
        async commit() {
          commits.push(ops.length);
        },
      };
    },
  };
}

test('setDocsByPath commits in chunks <= 450', async () => {
  const db = createFakeFirestore();
  const docs = Array.from({ length: 901 }, (_, i) => ({
    path: `users/u_1/friend_cards/u_${i}`,
    data: { i },
  }));
  await setDocsByPath(db, docs);
  assert.deepEqual(db.commits, [450, 450, 1]);
});

test('deleteDocsByPath commits in chunks <= 450', async () => {
  const db = createFakeFirestore();
  const paths = Array.from(
    { length: 905 },
    (_, i) => `users/u_1/notifications/${i}`
  );
  await deleteDocsByPath(db, paths);
  assert.deepEqual(db.commits, [450, 450, 5]);
});
