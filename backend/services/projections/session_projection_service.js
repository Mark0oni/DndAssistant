#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Сервис для проекций сессий в Firestore.
 * Хранит структурированные данные сессий в SQL и дублирует их в Firestore.
 */

const admin = require('firebase-admin');
const readModelPaths = require('../firestore/read_model_paths');
const { getFirestoreAdminDb } = require('../firestore/admin');
const { deleteDocsByPath, setDocsByPath, sortKeyParts } = require('./utils');

class SessionProjectionService {
  constructor({ db, firestoreDb, paths } = {}) {
    this.db = db || null;
    this.firestoreDb = firestoreDb || null;
    this.paths = paths || readModelPaths;
    this._sessionHasModeColumn = null;
    this._sessionHasMaxPlayersColumn = null;
    /** @type {{ dex: boolean, notes: boolean }|null} */
    this._participantExtraCols = null;
  }

  /** Кешируем наличие доп. колонок участника (dex_score, notes) */
  async _ensureParticipantExtraColumns() {
    if (this._participantExtraCols) {
      return this._participantExtraCols;
    }
    if (!this.db) {
      this._participantExtraCols = { dex: false, notes: false };
      return this._participantExtraCols;
    }
    const detect = async (name) => {
      const [rows] = await this.db.promise().query(
        `
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = DATABASE()
          AND table_name = 'session_participants'
          AND column_name = ?
        LIMIT 1
        `,
        [name]
      );
      return rows.length > 0;
    };
    const dex = await detect('dex_score');
    const notes = await detect('notes');
    this._participantExtraCols = { dex, notes };
    return this._participantExtraCols;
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

  async upsertSessionCardForUser({ userId, sessionId, card }) {
    const firestore = this.firestore;
    if (!firestore) return;
    const userUids = await this._resolveUserUids(userId);
    for (const userUid of userUids) {
      await firestore.doc(this.paths.sessionCardDocPathByUid(userUid, sessionId)).set(
        {
          ...card,
          userUid,
          updatedAt: new Date(),
        },
        { merge: true }
      );
    }
  }

  async syncSessionRootDoc(sessionId) {
    const firestore = this.firestore;
    if (!this.db || !firestore) return;

    const sessionState = await this._loadSessionState(sessionId);
    if (!sessionState) {
      await firestore.doc(this.paths.sessionRootDocPath(sessionId)).delete().catch(() => {});
      return;
    }

    const docRef = firestore.doc(this.paths.sessionRootDocPath(sessionId));
    const prevSnap = await docRef.get();
    const prev = prevSnap.exists ? prevSnap.data() || {} : {};
    const FieldValue = admin.firestore.FieldValue;
    const prevStarted = prev.isStarted === true || prev.isActive === true;
    const nowStarted = Boolean(sessionState.gameSessionStarted);

    const rootPayload = {
      sessionId: sessionState.session.id,
      title: sessionState.session.name,
      description: sessionState.session.description || '',
      code: sessionState.session.invite_code || null,
      masterId: sessionState.session.master_id,
      masterName: sessionState.session.master_name || null,
      masterAvatarUrl: sessionState.session.master_avatar_url || null,
      masterFirebaseUid: sessionState.session.master_firebase_uid || null,
      masterUid: this.paths.uidForUserId(sessionState.session.master_id),
      memberUids: sessionState.memberUids,
      memberUserIds: sessionState.memberUserIds,
      isActive: sessionState.gameSessionStarted,
      isStarted: sessionState.gameSessionStarted,
      hasCombatTurn: sessionState.hasCombatTurn,
      currentRound: Number(sessionState.session.current_round || 1),
      mode: sessionState.session.mode || null,
      currentTurnParticipantId: sessionState.currentTurnParticipantId,
      participantsCount: sessionState.participants.length,
      playerCount: sessionState.playerCount,
      maxPlayers: sessionState.maxPlayers,
      updatedAt: new Date(),
    };

    if (!nowStarted) {
      rootPayload.startedAt = FieldValue.delete();
    } else if (!prevStarted) {
      rootPayload.startedAt = new Date();
    } else if (!prev.startedAt) {
      rootPayload.startedAt = prev.updatedAt || new Date();
    }

    await docRef.set(rootPayload, { merge: true });
  }

  async syncSessionParticipants(sessionId) {
    const firestore = this.firestore;
    if (!this.db || !firestore) return;

    const sessionState = await this._loadSessionState(sessionId);
    if (!sessionState) return;

    const extraCols = await this._ensureParticipantExtraColumns();

    const docs = sessionState.participants.map((row) => {
      const data = {
        participantId: Number(row.id),
        sessionId,
        userId: Number(row.user_id),
        userUid: this.paths.uidForUserId(row.user_id),
        nickname: row.username || row.character_name || 'Unknown',
        avatarUrl: row.avatar_url || null,
        role: row.role,
        characterId: row.character_id != null ? Number(row.character_id) : null,
        characterName: row.character_name || null,
        initiative: Number(row.initiative || 0),
        hp: row.current_hp != null ? Number(row.current_hp) : null,
        maxHp: row.max_hp != null ? Number(row.max_hp) : null,
        armorClass: row.armor_class != null ? Number(row.armor_class) : null,
        isReady: row.is_ready === 1 || row.is_ready === true,
        isActive: row.is_active === 1 || row.is_active === true,
        updatedAt: new Date(),
      };
      if (extraCols.dex) {
        data.dexScore = row.dex_score != null ? Number(row.dex_score) : null;
      }
      if (extraCols.notes) {
        data.notes = row.notes != null ? String(row.notes) : null;
      }
      return {
        path: this.paths.sessionParticipantDocPath(sessionId, row.id),
        data,
      };
    });

    const snapshot = await firestore.collection(this.paths.sessionParticipantsCollectionPath(sessionId)).get();
    const nextPaths = new Set(docs.map((doc) => doc.path));
    const stalePaths = snapshot.docs
      .map((doc) => doc.ref.path)
      .filter((path) => !nextPaths.has(path));

    await setDocsByPath(firestore, docs);
    await deleteDocsByPath(firestore, stalePaths);
  }

  async syncSessionCardsForSession(sessionId) {
    const firestore = this.firestore;
    if (!this.db || !firestore) return;

    const sessionState = await this._loadSessionState(sessionId);
    if (!sessionState) return;

    const users = await this._loadUsersForSessionCards(sessionState);
    for (const user of users) {
      const relation = this._resolveRelation({
        currentUserId: user.id,
        sessionState,
      });

      if (!relation) {
        const userUids = await this._resolveUserUids(user.id);
        for (const userUid of userUids) {
          await firestore.doc(this.paths.sessionCardDocPathByUid(userUid, sessionId)).delete().catch(() => {});
        }
        continue;
      }

      await this.upsertSessionCardForUser({
        userId: user.id,
        sessionId,
        card: {
          sessionId,
          title: sessionState.session.name,
          code: sessionState.session.invite_code || null,
          description: sessionState.session.description || '',
          masterId: Number(sessionState.session.master_id),
          masterName: sessionState.session.master_name || null,
          masterAvatarUrl: sessionState.session.master_avatar_url || null,
          masterFirebaseUid: sessionState.session.master_firebase_uid || null,
          relation,
          inviteStatus: sessionState.invitesByUserId.get(user.id) || null,
          allowJoinByCode:
            sessionState.session.allow_join_by_code === 1 ||
            sessionState.session.allow_join_by_code === true,
          isActive: sessionState.gameSessionStarted,
          participantsCount: sessionState.participants.length,
          playerCount: sessionState.playerCount,
          maxPlayers: sessionState.maxPlayers,
          isStarted: sessionState.gameSessionStarted,
          hasCombatTurn: sessionState.hasCombatTurn,
          currentRound: Number(sessionState.session.current_round || 1),
          mode: sessionState.session.mode || null,
          currentTurnParticipantId: sessionState.currentTurnParticipantId,
          sortKey: sortKeyParts([relation, sessionState.session.name, sessionId]),
          updatedAt: new Date(),
        },
      });
    }
  }

  async syncSession(sessionId) {
    await this.syncSessionRootDoc(sessionId);
    await this.syncSessionParticipants(sessionId);
    await this.syncSessionCardsForSession(sessionId);
  }

  async deleteSession(sessionId) {
    const firestore = this.firestore;
    if (!firestore) return;

    const participantsSnapshot = await firestore
      .collection(this.paths.sessionParticipantsCollectionPath(sessionId))
      .get();
    await deleteDocsByPath(
      firestore,
      participantsSnapshot.docs.map((doc) => doc.ref.path)
    );

    const journalSnapshot = await firestore
      .collection(this.paths.sessionJournalCollectionPath(sessionId))
      .get();
    await deleteDocsByPath(
      firestore,
      journalSnapshot.docs.map((doc) => doc.ref.path)
    );

    const sessionDoc = firestore.doc(this.paths.sessionRootDocPath(sessionId));
    const sessionCards = await firestore.collectionGroup('session_cards').get();
    const staleCardPaths = sessionCards.docs
      .filter((doc) => doc.id === String(sessionId))
      .map((doc) => doc.ref.path);
    await deleteDocsByPath(firestore, staleCardPaths);
    await sessionDoc.delete().catch(() => {});
  }

  async syncUserSessionCards(userId) {
    const firestore = this.firestore;
    if (!this.db || !firestore) return;

    const [sessionRows] = await this.db.promise().query(
      `
      SELECT DISTINCT s.id
      FROM sessions s
      LEFT JOIN session_participants sp ON sp.session_id = s.id
      LEFT JOIN session_invites si ON si.session_id = s.id AND si.user_id = ?
      LEFT JOIN friends f ON f.user_id = s.master_id AND f.friend_id = ? AND f.status = 'accepted'
      WHERE s.master_id = ?
         OR sp.user_id = ?
         OR si.user_id = ?
         OR (s.allow_join_by_code = 1 AND s.master_id != ?)
         OR f.friend_id = ?
      `,
      [userId, userId, userId, userId, userId, userId, userId]
    );

    for (const row of sessionRows) {
      await this.syncSessionCardsForSession(Number(row.id));
    }
  }

  async syncSessionsForUser(userId) {
    if (!this.db) return;
    const [rows] = await this.db.promise().query(
      `
      SELECT DISTINCT s.id
      FROM sessions s
      LEFT JOIN session_participants sp ON sp.session_id = s.id
      LEFT JOIN session_invites si ON si.session_id = s.id
      WHERE s.master_id = ?
         OR sp.user_id = ?
         OR si.user_id = ?
      `,
      [userId, userId, userId]
    );

    for (const row of rows) {
      await this.syncSession(Number(row.id));
    }
  }

  async _loadSessionState(sessionId) {
    const hasModeColumn = await this._detectSessionModeColumn();
    const hasMaxPlayersColumn = await this._detectSessionMaxPlayersColumn();
    const [sessionRows] = await this.db.promise().query(
      `
      SELECT
        s.id,
        s.name,
        s.description,
        s.master_id,
        u.firebase_uid AS master_firebase_uid,
        u.avatar_url AS master_avatar_url,
        s.invite_code,
        s.allow_join_by_code,
        s.is_active,
        s.current_round,
        ${hasModeColumn ? 's.mode,' : 'NULL AS mode,'}
        ${hasMaxPlayersColumn ? 's.max_players,' : 'NULL AS max_players,'}
        s.created_at,
        u.login AS master_name
      FROM sessions s
      JOIN users u ON u.id = s.master_id
      WHERE s.id = ?
      `,
      [sessionId]
    );

    if (sessionRows.length === 0) return null;

    const extraCols = await this._ensureParticipantExtraColumns();
    const extraSelect =
      `${extraCols.dex ? '        sp.dex_score,\n' : ''}` +
      `${extraCols.notes ? '        sp.notes,\n' : ''}`;

    const [participants] = await this.db.promise().query(
      `
      SELECT
        sp.id,
        sp.session_id,
        sp.user_id,
        u.firebase_uid,
        sp.role,
        sp.character_id,
        sp.character_name,
        sp.max_hp,
        sp.current_hp,
        sp.armor_class,
        sp.initiative,
        sp.is_active,
        sp.is_ready,
${extraSelect}        sp.created_at,
        u.login AS username,
        u.avatar_url
      FROM session_participants sp
      LEFT JOIN users u ON u.id = sp.user_id
      WHERE sp.session_id = ?
      ORDER BY sp.initiative DESC, sp.created_at ASC
      `,
      [sessionId]
    );

    const [inviteRows] = await this.db.promise().query(
      `
      SELECT user_id, status
      FROM session_invites
      WHERE session_id = ?
      `,
      [sessionId]
    );

    const [friendRows] = await this.db.promise().query(
      `
      SELECT friend_id
      FROM friends
      WHERE user_id = ? AND status = 'accepted'
      `,
      [sessionRows[0].master_id]
    );

    const memberUids = [
      this.paths.uidForUserId(sessionRows[0].master_id),
      String(sessionRows[0].master_firebase_uid || '').trim(),
      ...participants.flatMap((row) => [
        this.paths.uidForUserId(row.user_id),
        String(row.firebase_uid || '').trim(),
      ]),
    ]
      .filter((value) => Boolean(value))
      .filter((value, index, array) => array.indexOf(value) === index);
    const memberUserIds = [
      Number(sessionRows[0].master_id),
      ...participants.map((row) => Number(row.user_id)),
    ].filter((value, index, array) => array.indexOf(value) === index);

    const currentTurn = participants.find((row) => row.is_active === 1 || row.is_active === true);
    const sessionRow = sessionRows[0];
    const maxPlayersVal = Number(sessionRow.max_players || 5);
    const playerCount = participants.filter((row) => String(row.role || '').toLowerCase() === 'player').length;
    const gameSessionStarted = sessionRow.is_active === 1 || sessionRow.is_active === true;
    return {
      session: sessionRow,
      participants,
      invitesByUserId: new Map(
        inviteRows.map((row) => [Number(row.user_id), String(row.status)])
      ),
      acceptedFriendIds: new Set(friendRows.map((row) => Number(row.friend_id))),
      memberUids,
      memberUserIds,
      currentTurnParticipantId: currentTurn ? Number(currentTurn.id) : null,
      maxPlayers: maxPlayersVal,
      playerCount,
      gameSessionStarted,
      hasCombatTurn: Boolean(currentTurn),
    };
  }

  async _detectSessionModeColumn() {
    if (typeof this._sessionHasModeColumn === 'boolean') {
      return this._sessionHasModeColumn;
    }
    const [rows] = await this.db.promise().query(
      `
      SELECT 1
      FROM information_schema.columns
      WHERE table_schema = DATABASE()
        AND table_name = 'sessions'
        AND column_name = 'mode'
      LIMIT 1
      `
    );
    this._sessionHasModeColumn = rows.length > 0;
    return this._sessionHasModeColumn;
  }

  async _detectSessionMaxPlayersColumn() {
    if (typeof this._sessionHasMaxPlayersColumn === 'boolean') {
      return this._sessionHasMaxPlayersColumn;
    }
    const [rows] = await this.db.promise().query(
      `
      SELECT 1
      FROM information_schema.columns
      WHERE table_schema = DATABASE()
        AND table_name = 'sessions'
        AND column_name = 'max_players'
      LIMIT 1
      `
    );
    this._sessionHasMaxPlayersColumn = rows.length > 0;
    return this._sessionHasMaxPlayersColumn;
  }

  async _loadUsersForSessionCards(sessionState) {
    const [users] = await this.db.promise().query(
      `
      SELECT id, preferred_role, roles
      FROM users
      `
    );
    return users
      .map((row) => ({
        id: Number(row.id),
        roles: normalizeRoles(row.roles, row.preferred_role),
      }))
      .filter((row) => row.roles.includes('Игрок') || row.id === Number(sessionState.session.master_id));
  }

  _resolveRelation({ currentUserId, sessionState }) {
    const masterId = Number(sessionState.session.master_id);
    if (currentUserId === masterId) return 'owner';

    const participant = sessionState.participants.find(
      (row) => Number(row.user_id) === currentUserId
    );
    if (participant) return 'participant';

    const inviteStatus = sessionState.invitesByUserId.get(currentUserId);
    if (inviteStatus === 'pending') return 'invite';
    // «accepted» без строки в session_participants не должен считаться участником лобби
    // (иначе карточка попадает в watchMySessions с кнопкой «В лобби», а участника ещё нет).
    if (inviteStatus === 'accepted') return 'invite';
    if (inviteStatus === 'declined') return null;

    const canJoinByCode =
      sessionState.session.allow_join_by_code === 1 ||
      sessionState.session.allow_join_by_code === true;
    if (canJoinByCode || sessionState.acceptedFriendIds.has(currentUserId)) {
      return 'available';
    }

    return null;
  }
}

function normalizeRoles(rawRoles, preferredRole) {
  if (Array.isArray(rawRoles)) {
    return rawRoles.map((item) => String(item));
  }
  if (typeof rawRoles === 'string' && rawRoles.trim().length === 0) {
    return preferredRole ? [String(preferredRole)] : [];
  }
  if (typeof rawRoles === 'string') {
    try {
      const parsed = JSON.parse(rawRoles);
      if (Array.isArray(parsed)) {
        return parsed.map((item) => String(item));
      }
      return [String(parsed)];
    } catch (_) {
      return [rawRoles];
    }
  }
  return preferredRole ? [String(preferredRole)] : [];
}

module.exports = { SessionProjectionService };
