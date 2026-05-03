#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Сервис для проекций уведомлений в Firestore.
 */

const readModelPaths = require('../firestore/read_model_paths');
const { getFirestoreAdminDb } = require('../firestore/admin');
const { deleteDocsByPath, setDocsByPath, toJsDate } = require('./utils');

class NotificationProjectionService {
  constructor({ db, firestoreDb, paths } = {}) {
    this.db = db || null;
    this.firestoreDb = firestoreDb || null;
    this.paths = paths || readModelPaths;
  }

  get firestore() {
    return this.firestoreDb || getFirestoreAdminDb();
  }
  
  async _resolveUserUids(userId) {
    const resolved = new Set([this.paths.uidForUserId(userId)]);
    if (!this.db) return [...resolved];
    try {
      const [rows] = await this.db
        .promise()
        .query('SELECT firebase_uid FROM users WHERE id = ? LIMIT 1', [userId]);
      if (rows.length > 0) {
        const firebaseUid = String(rows[0].firebase_uid || '').trim();
        if (firebaseUid) resolved.add(firebaseUid);
      }
    } catch (_) {}
    return [...resolved];
  }

  async upsertNotification({ userId, notificationId, payload }) {
    const firestore = this.firestore;
    if (!firestore) return;
    const userUids = await this._resolveUserUids(userId);
    for (const userUid of userUids) {
      await firestore.doc(this.paths.notificationDocPathByUid(userUid, notificationId)).set(
        {
          ...payload,
          userUid,
          isRead: payload.isRead === true,
          updatedAt: new Date(),
        },
        { merge: true }
      );
    }
  }

  async syncNotificationsForUser(userId) {
    const firestore = this.firestore;
    if (!this.db || !firestore) return;

    const [incomingRows] = await this.db.promise().query(
      `
      SELECT
        CONCAT(f.user_id, '_', f.friend_id) AS request_id,
        f.user_id AS related_user_id,
        u.login AS username,
        f.created_at
      FROM friends f
      JOIN users u ON u.id = f.user_id
      WHERE f.friend_id = ? AND f.status = 'pending'
      `,
      [userId]
    );

    const [inviteRows] = await this.db.promise().query(
      `
      SELECT
        si.session_id,
        si.invited_by,
        si.created_at,
        s.name AS session_name,
        u.login AS inviter_name
      FROM session_invites si
      JOIN sessions s ON s.id = si.session_id
      JOIN users u ON u.id = si.invited_by
      WHERE si.user_id = ? AND si.status = 'pending'
      `,
      [userId]
    );

    const docs = [];
    for (const row of incomingRows) {
      const notificationId = `friend_request:${row.request_id}`;
      const requesterName = String(row.username || 'Пользователь');
      docs.push({
        path: this.paths.notificationDocPath(userId, notificationId),
        data: {
          type: 'friend_request',
          title: 'Новая заявка в друзья',
          body: `${requesterName} отправил заявку в друзья`,
          relatedUserId: Number(row.related_user_id),
          requesterName,
          status: 'unread',
          isRead: false,
          createdAt: toJsDate(row.created_at, new Date()),
          updatedAt: new Date(),
        },
      });
    }

    for (const row of inviteRows) {
      const notificationId = `session_invite:${row.session_id}`;
      const inviterName = String(row.inviter_name || 'Мастер');
      const sessionName = String(row.session_name || 'сессию');
      docs.push({
        path: this.paths.notificationDocPath(userId, notificationId),
        data: {
          type: 'session_invite',
          title: 'Приглашение в приключение',
          body: `${inviterName} пригласил вас в "${sessionName}"`,
          relatedSessionId: Number(row.session_id),
          relatedUserId: Number(row.invited_by),
          inviterName,
          sessionName,
          status: 'unread',
          isRead: false,
          createdAt: toJsDate(row.created_at, new Date()),
          updatedAt: new Date(),
        },
      });
    }

    const userUids = await this._resolveUserUids(userId);
    for (const userUid of userUids) {
      const docsForUid = docs.map((doc) => ({
        path: doc.path.replace(this.paths.userRootDocPath(userId), this.paths.userRootDocPathByUid(userUid)),
        data: { ...doc.data, userUid },
      }));
      const snapshot = await firestore.collection(this.paths.notificationsCollectionPathByUid(userUid)).get();
      const nextPaths = new Set(docsForUid.map((doc) => doc.path));
      const stalePaths = snapshot.docs
        .map((doc) => doc.ref.path)
        .filter((path) => !nextPaths.has(path));

      await setDocsByPath(firestore, docsForUid);
      await deleteDocsByPath(firestore, stalePaths);
    }
  }
}

module.exports = { NotificationProjectionService };
