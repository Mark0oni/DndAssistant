#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты проекции уведомлений: проверяем стабильный payload-контракт.
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const { NotificationProjectionService } = require('../services/projections/notification_projection_service');

function createDbMock({ incomingRows = [], inviteRows = [], userRows = [] }) {
  return {
    promise() {
      return {
        async query(sql) {
          const text = String(sql);
          if (text.includes('FROM friends f')) return [incomingRows, []];
          if (text.includes('FROM session_invites si')) return [inviteRows, []];
          if (text.includes('SELECT firebase_uid FROM users')) return [userRows, []];
          return [[], []];
        },
      };
    },
  };
}

function createFirestoreMock() {
  const docs = new Map();

  function applySet(path, data, merge = false) {
    if (!merge || !docs.has(path)) {
      docs.set(path, { ...data });
      return;
    }
    docs.set(path, { ...docs.get(path), ...data });
  }

  return {
    docs,
    doc(path) {
      return {
        path,
        async set(data, options = {}) {
          applySet(path, data, options.merge === true);
        },
      };
    },
    collection(path) {
      return {
        async get() {
          const prefix = `${path}/`;
          const rows = [];
          for (const [docPath, data] of docs.entries()) {
            if (!docPath.startsWith(prefix)) continue;
            const rest = docPath.substring(prefix.length);
            if (rest.includes('/')) continue;
            rows.push({
              ref: { path: docPath },
              data: () => data,
            });
          }
          return { docs: rows };
        },
      };
    },
    batch() {
      const ops = [];
      return {
        set(ref, data, options = {}) {
          ops.push({ type: 'set', path: ref.path, data, merge: options.merge === true });
        },
        delete(ref) {
          ops.push({ type: 'delete', path: ref.path });
        },
        async commit() {
          for (const op of ops) {
            if (op.type === 'delete') {
              docs.delete(op.path);
              continue;
            }
            applySet(op.path, op.data, op.merge);
          }
        },
      };
    },
  };
}

test('syncNotificationsForUser: friend_request несет requesterName', async () => {
  const db = createDbMock({
    incomingRows: [
      {
        request_id: '10_20',
        related_user_id: 10,
        username: 'RogueFox',
        created_at: new Date('2026-04-27T20:00:00.000Z'),
      },
    ],
  });
  const firestore = createFirestoreMock();
  const service = new NotificationProjectionService({ db, firestoreDb: firestore });

  await service.syncNotificationsForUser(20);

  const doc = firestore.docs.get('users/u_20/notifications/friend_request:10_20');
  assert.ok(doc);
  assert.equal(doc.type, 'friend_request');
  assert.equal(doc.relatedUserId, 10);
  assert.equal(doc.requesterName, 'RogueFox');
  assert.equal(doc.isRead, false);
});

test('syncNotificationsForUser: session_invite несет inviterName/sessionName', async () => {
  const db = createDbMock({
    inviteRows: [
      {
        session_id: 77,
        invited_by: 7,
        inviter_name: 'DungeonMaster',
        session_name: 'Проклятая шахта',
        created_at: new Date('2026-04-27T21:00:00.000Z'),
      },
    ],
  });
  const firestore = createFirestoreMock();
  const service = new NotificationProjectionService({ db, firestoreDb: firestore });

  await service.syncNotificationsForUser(20);

  const doc = firestore.docs.get('users/u_20/notifications/session_invite:77');
  assert.ok(doc);
  assert.equal(doc.type, 'session_invite');
  assert.equal(doc.relatedSessionId, 77);
  assert.equal(doc.relatedUserId, 7);
  assert.equal(doc.inviterName, 'DungeonMaster');
  assert.equal(doc.sessionName, 'Проклятая шахта');
  assert.equal(doc.title, 'Приглашение в приключение');
});
