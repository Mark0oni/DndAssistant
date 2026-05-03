#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Сервис для проекций друзей в Firestore.
 */

const readModelPaths = require('../firestore/read_model_paths');
const { getFirestoreAdminDb } = require('../firestore/admin');
const { deleteDocsByPath, setDocsByPath, sortKeyParts, toJsDate } = require('./utils');

class FriendProjectionService {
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
        if (firebaseUid) {
          resolved.add(firebaseUid);
        }
      }
    } catch (_) {}
    return [...resolved];
  }

  async upsertFriendCard({ userId, friendUserId, card }) {
    const firestore = this.firestore;
    if (!firestore) return;
    const userUids = await this._resolveUserUids(userId);
    for (const userUid of userUids) {
      await firestore.doc(this.paths.friendCardDocPathByUid(userUid, friendUserId)).set(
        {
          ...card,
          userUid,
          friendUid: this.paths.uidForUserId(friendUserId),
          updatedAt: new Date(),
        },
        { merge: true }
      );
    }
  }

  async syncFriendListForUser(userId) {
    const firestore = this.firestore;
    if (!this.db || !firestore) return;

    const [acceptedRows] = await this.db.promise().query(
      `
      SELECT
        u.id AS friend_user_id,
        u.firebase_uid AS firebase_uid,
        u.login AS nickname,
        u.avatar_url AS avatar_url,
        u.preferred_role AS role,
        u.experience AS experience,
        u.real_name AS real_name,
        u.age AS age,
        u.created_at AS user_created_at,
        u.roles,
        u.game_tab_entry_completed,
        s.last_seen_at,
        (s.last_seen_at IS NOT NULL AND s.last_seen_at >= DATE_SUB(NOW(), INTERVAL 5 MINUTE)) AS is_online,
        (
          SELECT COUNT(DISTINCT m1.friend_id)
          FROM friends m1
          INNER JOIN friends m2 ON m1.friend_id = m2.friend_id
          WHERE m1.user_id = ? AND m1.status = 'accepted'
            AND m2.user_id = u.id AND m2.status = 'accepted'
        ) AS mutual_friends_count,
        (SELECT COUNT(*) FROM characters c WHERE c.user_id = u.id) AS characters_count
      FROM friends f
      JOIN users u ON u.id = f.friend_id
      LEFT JOIN (
        SELECT user_id, MAX(COALESCE(last_used_at, created_at)) AS last_seen_at
        FROM auth_sessions
        WHERE revoked_at IS NULL
        GROUP BY user_id
      ) s ON s.user_id = u.id
      WHERE f.user_id = ? AND f.status = 'accepted'
      `,
      [userId, userId]
    );

    const [incomingRows] = await this.db.promise().query(
      `
      SELECT
        u.id AS friend_user_id,
        u.firebase_uid AS firebase_uid,
        u.login AS nickname,
        u.avatar_url AS avatar_url,
        u.preferred_role AS role,
        u.experience AS experience,
        u.real_name AS real_name,
        u.age AS age,
        u.created_at AS user_created_at,
        u.roles,
        u.game_tab_entry_completed,
        f.created_at
      FROM friends f
      JOIN users u ON u.id = f.user_id
      WHERE f.friend_id = ? AND f.status = 'pending'
      `,
      [userId]
    );

    const [outgoingRows] = await this.db.promise().query(
      `
      SELECT
        u.id AS friend_user_id,
        u.firebase_uid AS firebase_uid,
        u.login AS nickname,
        u.avatar_url AS avatar_url,
        u.preferred_role AS role,
        u.experience AS experience,
        u.real_name AS real_name,
        u.age AS age,
        u.created_at AS user_created_at,
        u.roles,
        u.game_tab_entry_completed,
        f.created_at
      FROM friends f
      JOIN users u ON u.id = f.friend_id
      WHERE f.user_id = ? AND f.status = 'pending'
      `,
      [userId]
    );

    const nextDocs = new Map();
    const acceptedDocPaths = new Set();

    const upsertDoc = (path, data, { prefer = false } = {}) => {
      if (prefer || !nextDocs.has(path)) {
        nextDocs.set(path, data);
      }
    };

    for (const row of acceptedRows) {
      const friendUserId = Number(row.friend_user_id);
      const path = this.paths.friendCardDocPath(userId, friendUserId);
      acceptedDocPaths.add(path);
      upsertDoc(
        path,
        {
          userId,
          friendUserId,
          firebaseUid: row.firebase_uid || null,
          nickname: row.nickname || 'Unknown',
          avatarUrl: row.avatar_url || null,
          role: row.role || null,
          experience: row.experience || null,
          realName: row.real_name || null,
          age: row.age == null ? null : Number(row.age),
          profileCreatedAt: toJsDate(row.user_created_at),
          status: 'accepted',
          roles: normalizeRoles(row.roles),
          isOnline: row.is_online === 1 || row.is_online === true,
          lastSeenAt: toJsDate(row.last_seen_at),
          mutualFriendsCount: Number(row.mutual_friends_count || 0),
          charactersCount: Number(row.characters_count || 0),
          gameTabEntryCompleted: rowGameTabEntryCompleted(row),
          sortKey: sortKeyParts(['accepted', row.nickname || '', friendUserId]),
          updatedAt: new Date(),
        },
        { prefer: true }
      );
    }

    for (const row of incomingRows) {
      const friendUserId = Number(row.friend_user_id);
      const path = this.paths.friendCardDocPath(userId, friendUserId);
      if (acceptedDocPaths.has(path)) continue;
      upsertDoc(path, {
        userId,
        friendUserId,
        firebaseUid: row.firebase_uid || null,
        nickname: row.nickname || 'Unknown',
        avatarUrl: row.avatar_url || null,
        role: row.role || null,
        experience: row.experience || null,
        realName: row.real_name || null,
        age: row.age == null ? null : Number(row.age),
        profileCreatedAt: toJsDate(row.user_created_at),
        status: 'incoming_pending',
        roles: normalizeRoles(row.roles),
        isOnline: false,
        lastSeenAt: null,
        mutualFriendsCount: 0,
        charactersCount: 0,
        gameTabEntryCompleted: rowGameTabEntryCompleted(row),
        sortKey: sortKeyParts(['incoming', row.nickname || '', friendUserId]),
        updatedAt: new Date(),
        requestCreatedAt: toJsDate(row.created_at),
      });
    }

    for (const row of outgoingRows) {
      const friendUserId = Number(row.friend_user_id);
      const path = this.paths.friendCardDocPath(userId, friendUserId);
      if (acceptedDocPaths.has(path)) continue;
      upsertDoc(path, {
        userId,
        friendUserId,
        firebaseUid: row.firebase_uid || null,
        nickname: row.nickname || 'Unknown',
        avatarUrl: row.avatar_url || null,
        role: row.role || null,
        experience: row.experience || null,
        realName: row.real_name || null,
        age: row.age == null ? null : Number(row.age),
        profileCreatedAt: toJsDate(row.user_created_at),
        status: 'outgoing_pending',
        roles: normalizeRoles(row.roles),
        isOnline: false,
        lastSeenAt: null,
        mutualFriendsCount: 0,
        charactersCount: 0,
        gameTabEntryCompleted: rowGameTabEntryCompleted(row),
        sortKey: sortKeyParts(['outgoing', row.nickname || '', friendUserId]),
        updatedAt: new Date(),
        requestCreatedAt: toJsDate(row.created_at),
      });
    }

    const userUids = await this._resolveUserUids(userId);
    for (const userUid of userUids) {
      const docsForUid = [...nextDocs.entries()].map(([path, data]) => ({
        path: path.replace(this.paths.userRootDocPath(userId), this.paths.userRootDocPathByUid(userUid)),
        data: { ...data, userUid },
      }));
      const snapshot = await firestore.collection(this.paths.friendCardsCollectionPathByUid(userUid)).get();
      const nextPaths = new Set(docsForUid.map((doc) => doc.path));
      const stalePaths = snapshot.docs
        .map((doc) => doc.ref.path)
        .filter((path) => !nextPaths.has(path));
      await setDocsByPath(firestore, docsForUid);
      await deleteDocsByPath(firestore, stalePaths);
    }
  }

  async syncRelationship(userId, friendUserId) {
    await this.syncFriendListForUser(userId);
    await this.syncFriendListForUser(friendUserId);
  }

  async syncUserAndFriends(userId) {
    await this.syncFriendListForUser(userId);
    if (!this.db) return;

    const [rows] = await this.db.promise().query(
      `
      SELECT friend_id
      FROM friends
      WHERE user_id = ? AND status = 'accepted'
      `,
      [userId]
    );

    for (const row of rows) {
      await this.syncFriendListForUser(Number(row.friend_id));
    }
  }
}

function rowGameTabEntryCompleted(row) {
  const v = row.game_tab_entry_completed;
  if (v === null || v === undefined) return true;
  return v === 1 || v === true;
}

function normalizeRoles(rawRoles) {
  if (!rawRoles) return [];
  if (Array.isArray(rawRoles)) {
    return rawRoles.map((item) => String(item));
  }
  if (typeof rawRoles === 'string') {
    try {
      const parsed = JSON.parse(rawRoles);
      return Array.isArray(parsed) ? parsed.map((item) => String(item)) : [String(parsed)];
    } catch (_) {
      return [rawRoles];
    }
  }
  return [];
}

module.exports = { FriendProjectionService };
