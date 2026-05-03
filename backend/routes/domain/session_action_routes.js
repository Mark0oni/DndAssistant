/**
 * Маршруты операций с игровой сессией: CRUD, участники, ходы (под `/api`).
 * @param {import('express').Router} router
 * @param {Record<string, unknown>} deps
 */
function registerSessionActionRoutes(router, deps) {
  const { runProjectionWithRetry } = require('../../services/projections/retry');
  const { SessionEventService } = require('../../services/session/session_event_service');
  const { SessionLifecycleService } = require('../../services/session/session_lifecycle_service');
  const { SessionCombatService } = require('../../services/session/session_combat_service');
  const { SessionActionService } = require('../../services/session/session_action_service');
  const { SessionQuickActionService } = require('../../services/session/session_quick_action_service');
  const { SessionDiceService } = require('../../services/session/session_dice_service');
  const { CHARACTER_ROW_COLS } = require('../helpers/sql_fragments');
  const { assertLobbyOrParticipantReadAccess } = require('../helpers/session_access');
  const {
    db,
    projectionServices,
    readModelPaths,
    asyncHandler,
    validateBody,
    validateParams,
    authenticateToken,
    requireMaster,
    joinSessionForUser,
    isFriendOf,
    assertSessionMaster,
    assertSessionAccess,
    generateCode,
    SESSION_ROW_COLS,
    SESSION_LIST_SELECT_S,
    PARTICIPANT_ROW_COLS,
    PARTICIPANT_ROW_COLS_SP,
    createSessionBodySchema,
    updateSessionBodySchema,
    sessionPathIdParamSchema,
    sessionParticipantPathParamSchema,
    sessionJoinInviteCodeBodySchema,
    sessionInviteFriendBodySchema,
    participantHpBodySchema,
    combatTurnBodySchema,
    sessionReadyBodySchema,
    sessionJournalCreateBodySchema,
    sessionModeChangeBodySchema,
    sessionStopBodySchema,
    sessionActionBodySchema,
    sessionQuickActionBodySchema,
    sessionDiceRollBodySchema,
    NotFound,
    Forbidden,
    ValidationError,
  } = deps;

  const sessionEventService = new SessionEventService({ db, projectionServices });
  const lifecycleService = new SessionLifecycleService({
    db,
    projectionServices,
    sessionEventService,
  });
  const combatService = new SessionCombatService({
    db,
    projectionServices,
    sessionEventService,
  });
  const actionService = new SessionActionService({ sessionEventService });
  const quickActionService = new SessionQuickActionService({ sessionEventService });
  const diceService = new SessionDiceService({ sessionEventService });

  const detectParticipantDexScoreColumn = async () => {
    const [rows] = await db.promise().query(
      `
      SELECT 1
      FROM information_schema.columns
      WHERE table_schema = DATABASE()
        AND table_name = 'session_participants'
        AND column_name = 'dex_score'
      LIMIT 1
      `
    );
    return rows.length > 0;
  };

  const detectParticipantNotesColumn = async () => {
    const [rows] = await db.promise().query(
      `
      SELECT 1
      FROM information_schema.columns
      WHERE table_schema = DATABASE()
        AND table_name = 'session_participants'
        AND column_name = 'notes'
      LIMIT 1
      `
    );
    return rows.length > 0;
  };

  const getIdempotencyKey = (req) => {
    const raw = req.headers['x-idempotency-key'];
    if (typeof raw !== 'string') return null;
    const trimmed = raw.trim();
    if (!trimmed) return null;
    return trimmed.slice(0, 128);
  };

  const detectCharacterClassColumns = async () => {
    const [rows] = await db.promise().query(
      `
      SELECT column_name
      FROM information_schema.columns
      WHERE table_schema = DATABASE()
        AND table_name = 'characters'
        AND column_name IN ('character_class', 'class')
      `
    );
    const names = new Set(rows.map((r) => String(r.column_name)));
    return {
      hasCharacterClass: names.has('character_class'),
      hasLegacyClass: names.has('class'),
    };
  };

  const runProjection = async (job) => {
    await runProjectionWithRetry(job, { tag: 'session_projection' });
  };

  let sessionJournalAuthorColumn = null;
  let sessionJournalTextColumn = null;
  let sessionJournalHasLootColumn = null;
  /** @type {Set<string>|null} */
  let sessionJournalColumnsLower = null;
  let sessionHasMaxPlayersColumn = null;

  /**
   * Надёжно определяем набор колонок `session_journal` (mysql2 может отдавать
   * разные регистры ключей для information_schema; SHOW COLUMNS стабильнее).
   */
  const getSessionJournalColumnsLower = async () => {
    if (sessionJournalColumnsLower) {
      return sessionJournalColumnsLower;
    }
    const [rows] = await db.promise().query('SHOW COLUMNS FROM session_journal');
    sessionJournalColumnsLower = new Set(
      rows.map((row) => String(row.Field ?? row.field ?? '').toLowerCase())
    );
    return sessionJournalColumnsLower;
  };

  const detectSessionJournalAuthorColumn = async () => {
    if (sessionJournalAuthorColumn) {
      return sessionJournalAuthorColumn;
    }
    const names = await getSessionJournalColumnsLower();
    if (names.has('created_by')) {
      sessionJournalAuthorColumn = 'created_by';
    } else if (names.has('user_id')) {
      sessionJournalAuthorColumn = 'user_id';
    } else {
      sessionJournalAuthorColumn = null;
    }
    return sessionJournalAuthorColumn;
  };
  const detectSessionJournalTextColumn = async () => {
    if (sessionJournalTextColumn) {
      return sessionJournalTextColumn;
    }
    const names = await getSessionJournalColumnsLower();
    if (names.has('content')) {
      sessionJournalTextColumn = 'content';
    } else if (names.has('description')) {
      sessionJournalTextColumn = 'description';
    } else {
      sessionJournalTextColumn = 'description';
    }
    return sessionJournalTextColumn;
  };
  const detectSessionJournalLootColumn = async () => {
    if (typeof sessionJournalHasLootColumn === 'boolean') {
      return sessionJournalHasLootColumn;
    }
    const names = await getSessionJournalColumnsLower();
    sessionJournalHasLootColumn = names.has('loot');
    return sessionJournalHasLootColumn;
  };
  const detectSessionMaxPlayersColumn = async () => {
    if (typeof sessionHasMaxPlayersColumn === 'boolean') {
      return sessionHasMaxPlayersColumn;
    }
    const [rows] = await db.promise().query(
      `
      SELECT 1
      FROM information_schema.columns
      WHERE table_schema = DATABASE()
        AND table_name = 'sessions'
        AND column_name = 'max_players'
      LIMIT 1
      `
    );
    sessionHasMaxPlayersColumn = rows.length > 0;
    return sessionHasMaxPlayersColumn;
  };

  router.post(
    '/sessions',
    authenticateToken,
    requireMaster,
    validateBody(createSessionBodySchema),
    asyncHandler(async (req, res) => {
      const masterId = req.user.userId;
      const { name, description, allowJoinByCode, maxPlayers } = req.validated;
      const hasMaxPlayersColumn = await detectSessionMaxPlayersColumn();

      const inviteCode = allowJoinByCode ? generateCode(10) : null;

      const [result] = hasMaxPlayersColumn
        ? await db.promise().query(
            `
            INSERT INTO sessions (name, description, master_id, invite_code, allow_join_by_code, max_players, is_active, created_at)
            VALUES (?, ?, ?, ?, ?, ?, 0, NOW())
            `,
            [name, description ?? '', masterId, inviteCode, allowJoinByCode ? 1 : 0, Number(maxPlayers || 5)]
          )
        : await db.promise().query(
            `
            INSERT INTO sessions (name, description, master_id, invite_code, allow_join_by_code, is_active, created_at)
            VALUES (?, ?, ?, ?, ?, 0, NOW())
            `,
            [name, description ?? '', masterId, inviteCode, allowJoinByCode ? 1 : 0]
          );

      const sessionId = result.insertId;

      const [sessionRows] = await db.promise().query(
        `
        SELECT ${SESSION_LIST_SELECT_S},
               (SELECT COUNT(*) FROM session_participants sp WHERE sp.session_id = s.id) AS participants_count,
               (SELECT COUNT(*) FROM session_participants spc WHERE spc.session_id = s.id AND spc.role = 'player') AS player_count,
               ${hasMaxPlayersColumn ? 's.max_players' : 'NULL AS max_players'}
        FROM sessions s WHERE s.id = ?
        `,
        [sessionId]
      );

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(sessionId)
      );

      res.status(201).json(sessionRows[0]);
    })
  );


  router.put(
    '/sessions/:id',
    authenticateToken,
    requireMaster,
    validateParams(sessionPathIdParamSchema),
    validateBody(updateSessionBodySchema),
    asyncHandler(async (req, res) => {
      const masterId = req.user.userId;
      const sessionId = Number(req.validatedParams.id);
      const body = req.validated;
      const hasMaxPlayersColumn = await detectSessionMaxPlayersColumn();
      const rows0 = await assertSessionMaster(db, masterId, sessionId);
      if (Number(rows0.is_active || 0) === 1) {
        throw new Forbidden('Нельзя менять настройки запущенной кампании');
      }

      let inviteCode = rows0.invite_code;
      const prevAllow = rows0.allow_join_by_code === 1;
      const nextAllow =
        body.allowJoinByCode !== undefined ? !!body.allowJoinByCode : prevAllow;

      if (!prevAllow && nextAllow && (!inviteCode || inviteCode.length === 0)) inviteCode = generateCode(10);
      if (prevAllow && !nextAllow) inviteCode = null;

      const nextName = body.name !== undefined ? body.name : rows0.name;
      const nextDesc =
        body.description !== undefined ? body.description ?? '' : rows0.description ?? '';
      if (hasMaxPlayersColumn) {
        const nextMaxPlayers =
          body.maxPlayers !== undefined ? Number(body.maxPlayers) : Number(rows0.max_players || 5);
        await db.promise().query(
          `
          UPDATE sessions
          SET name = ?, description = ?, allow_join_by_code = ?, invite_code = ?, max_players = ?
          WHERE id = ?
          `,
          [nextName, nextDesc, nextAllow ? 1 : 0, inviteCode, nextMaxPlayers, sessionId]
        );
      } else {
        await db.promise().query(
          `
          UPDATE sessions
          SET name = ?, description = ?, allow_join_by_code = ?, invite_code = ?
          WHERE id = ?
          `,
          [nextName, nextDesc, nextAllow ? 1 : 0, inviteCode, sessionId]
        );
      }

      const [updatedRows] = await db.promise().query(
        `
        SELECT ${SESSION_LIST_SELECT_S},
               (SELECT COUNT(*) FROM session_participants sp WHERE sp.session_id = s.id) AS participants_count,
               (SELECT COUNT(*) FROM session_participants spc WHERE spc.session_id = s.id AND spc.role = 'player') AS player_count,
               ${hasMaxPlayersColumn ? 's.max_players' : 'NULL AS max_players'}
        FROM sessions s WHERE s.id = ?
        `,
        [sessionId]
      );

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(sessionId)
      );

      res.json(updatedRows[0]);
    })
  );


  router.delete(
    '/sessions/:id',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const masterId = req.user.userId;
      const sessionId = Number(req.validatedParams.id);
      const [sessionRows] = await db
        .promise()
        .query('SELECT id, master_id FROM sessions WHERE id = ? LIMIT 1', [sessionId]);

      if (sessionRows.length === 0) {
        const firestore = projectionServices?.firestoreDb;
        if (!firestore || !readModelPaths) {
          throw new NotFound('Сессия не найдена');
        }

        const ownerCardRef = firestore.doc(
          readModelPaths.sessionCardDocPath(masterId, sessionId)
        );
        const ownerCardSnap = await ownerCardRef.get();
        if (!ownerCardSnap.exists) {
          throw new NotFound('Сессия не найдена');
        }

        const ownerCard = ownerCardSnap.data() || {};
        const ownerIdFromCard = Number(ownerCard.masterId);
        const relationFromCard = String(ownerCard.relation || '');
        if (
          ownerIdFromCard !== Number(masterId) ||
          relationFromCard !== 'owner'
        ) {
          throw new Forbidden('Нет прав на удаление этой сессии');
        }

        await runProjection(() =>
          projectionServices.sessionProjectionService.deleteSession(sessionId)
        );
        return res.json({ message: 'Сессия удалена' });
      }

      const session = sessionRows[0];
      if (Number(session.master_id) !== Number(masterId)) {
        throw new Forbidden('Нет прав на удаление этой сессии');
      }

      await db.promise().query('DELETE FROM session_invites WHERE session_id = ?', [sessionId]);
      await db.promise().query('DELETE FROM session_participants WHERE session_id = ?', [sessionId]);
      await db.promise().query('DELETE FROM sessions WHERE id = ?', [sessionId]);

      await runProjection(() =>
        projectionServices.sessionProjectionService.deleteSession(sessionId)
      );

      res.json({ message: 'Сессия удалена' });
    })
  );


  router.post(
    '/sessions/:id/invite',
    authenticateToken,
    requireMaster,
    validateParams(sessionPathIdParamSchema),
    validateBody(sessionInviteFriendBodySchema),
    asyncHandler(async (req, res) => {
      const masterId = req.user.userId;
      const sessionId = Number(req.validatedParams.id);
      const { friendId } = req.validated;
      const rows0 = await assertSessionMaster(db, masterId, sessionId);
      if (Number(rows0.is_active || 0) === 1) {
        throw new Forbidden('Нельзя приглашать участников в запущенную кампанию');
      }

      const okFriend = await isFriendOf(masterId, friendId);
      if (!okFriend) throw new Forbidden('Можно приглашать только друзей');

      await db.promise().query(
        `
        INSERT INTO session_invites (session_id, user_id, invited_by, status, created_at)
        VALUES (?, ?, ?, 'pending', NOW())
        ON DUPLICATE KEY UPDATE status = 'pending'
        `,
        [sessionId, friendId, masterId]
      );

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(sessionId)
      );
      await runProjection(() =>
        projectionServices.notificationProjectionService.syncNotificationsForUser(friendId)
      );

      res.json({ message: 'Приглашение отправлено' });
    })
  );


  router.post(
    '/sessions/join',
    authenticateToken,
    validateBody(sessionJoinInviteCodeBodySchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const { inviteCode } = req.validated;

      const [sRows] = await db.promise().query(
        `SELECT ${SESSION_ROW_COLS} FROM sessions WHERE invite_code = ?`,
        [inviteCode]
      );
      if (sRows.length === 0) throw new NotFound('Сессия не найдена');

      const session = sRows[0];
      await joinSessionForUser({ db, session, userId, isFriendOf, Forbidden });

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(Number(session.id))
      );
      await runProjection(() =>
        projectionServices.notificationProjectionService.syncNotificationsForUser(userId)
      );

      res.json({ message: 'Вы присоединились к сессии' });
    })
  );


  router.post(
    '/sessions/:id/join',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const sessionId = Number(req.validatedParams.id);

      const [sRows] = await db.promise().query(
        `SELECT ${SESSION_ROW_COLS} FROM sessions WHERE id = ?`,
        [sessionId]
      );
      if (sRows.length === 0) throw new NotFound('Сессия не найдена');

      const session = sRows[0];
      await joinSessionForUser({ db, session, userId, isFriendOf, Forbidden });

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(sessionId)
      );
      await runProjection(() =>
        projectionServices.notificationProjectionService.syncNotificationsForUser(userId)
      );

      res.json({ message: 'Вы присоединились к сессии' });
    })
  );


  router.post(
    '/sessions/:id/invites/accept',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const sessionId = Number(req.validatedParams.id);

      const [sRows] = await db.promise().query('SELECT master_id FROM sessions WHERE id = ?', [sessionId]);
      if (sRows.length === 0) throw new NotFound('Сессия не найдена');
      if (Number(sRows[0].master_id) === Number(userId)) {
        throw new Forbidden('Нельзя присоединиться к своей сессии');
      }

      const [invRows] = await db.promise().query(
        `SELECT 1 FROM session_invites WHERE session_id = ? AND user_id = ? AND status = 'pending'`,
        [sessionId, userId]
      );
      if (invRows.length === 0) throw new NotFound('Приглашение не найдено');

      await db.promise().query(
        `UPDATE session_invites SET status = 'accepted' WHERE session_id = ? AND user_id = ?`,
        [sessionId, userId]
      );

      await db.promise().query(
        `
        INSERT INTO session_participants (session_id, user_id, role, created_at)
        VALUES (?, ?, 'player', NOW())
        ON DUPLICATE KEY UPDATE role = 'player'
        `,
        [sessionId, userId]
      );

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(sessionId)
      );
      await runProjection(() =>
        projectionServices.notificationProjectionService.syncNotificationsForUser(userId)
      );

      res.json({ message: 'Приглашение принято' });
    })
  );


  router.delete(
    '/sessions/:id/leave',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const sessionId = Number(req.validatedParams.id);

      const [sRows] = await db.promise().query(
        `SELECT ${SESSION_ROW_COLS} FROM sessions WHERE id = ?`,
        [sessionId]
      );
      if (sRows.length === 0) throw new NotFound('Сессия не найдена');

      const session = sRows[0];
      if (Number(session.master_id) === Number(userId)) {
        throw new Forbidden('Мастер не может покинуть сессию. Используйте удаление сессии.');
      }

      const [partRows] = await db.promise().query(
        `SELECT ${PARTICIPANT_ROW_COLS} FROM session_participants WHERE session_id = ? AND user_id = ?`,
        [sessionId, userId]
      );

      const [invRows] = await db.promise().query(
        `SELECT status FROM session_invites WHERE session_id = ? AND user_id = ? AND status IN ('pending','accepted') LIMIT 1`,
        [sessionId, userId]
      );

      if (partRows.length === 0 && invRows.length === 0) {
        throw new NotFound('Вы не являетесь участником этой сессии');
      }

      if (partRows.length > 0) {
        await db.promise().query(
          'DELETE FROM session_participants WHERE session_id = ? AND user_id = ?',
          [sessionId, userId]
        );
      }

      // Жёсткая фиксация declined (в т.ч. когда зашли по коду без строки invites): иначе
      // GET /sessions/available не отфильтровывает публичную кампанию после выхода.
      await db.promise().query(
        `
        INSERT INTO session_invites (session_id, user_id, invited_by, status, created_at)
        SELECT ?, ?, s.master_id, 'declined', NOW()
        FROM sessions s WHERE s.id = ?
        ON DUPLICATE KEY UPDATE status = 'declined', invited_by = VALUES(invited_by)
        `,
        [sessionId, userId, sessionId]
      );

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(sessionId)
      );
      await runProjection(() =>
        projectionServices.notificationProjectionService.syncNotificationsForUser(userId)
      );

      res.json({ message: 'Вы покинули сессию' });
    })
  );


  router.post(
    '/sessions/:id/invites/decline',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const sessionId = Number(req.validatedParams.id);

      const [invRows] = await db.promise().query(
        `SELECT 1 FROM session_invites WHERE session_id = ? AND user_id = ? AND status = 'pending'`,
        [sessionId, userId]
      );
      if (invRows.length === 0) throw new NotFound('Приглашение не найдено');

      await db.promise().query(
        `UPDATE session_invites SET status = 'declined' WHERE session_id = ? AND user_id = ?`,
        [sessionId, userId]
      );

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(sessionId)
      );
      await runProjection(() =>
        projectionServices.notificationProjectionService.syncNotificationsForUser(userId)
      );

      res.json({ message: 'Приглашение отклонено' });
    })
  );


  router.get(
    '/sessions/:id/participants',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;

      const [sessionRows] = await db
        .promise()
        .query('SELECT master_id, allow_join_by_code FROM sessions WHERE id = ?', [sessionId]);
      if (sessionRows.length === 0) throw new NotFound('Сессия не найдена');

      const session = sessionRows[0];
      const isMaster = Number(session.master_id) === Number(userId);

      const [participantRows] = await db.promise().query(
        `SELECT 1 FROM session_participants WHERE session_id = ? AND user_id = ?`,
        [sessionId, userId]
      );

      if (!isMaster && participantRows.length === 0) {
        let hasAccess = false;

        const [inviteRows] = await db.promise().query(
          `SELECT 1 FROM session_invites WHERE session_id = ? AND user_id = ? AND status IN ('pending', 'accepted') LIMIT 1`,
          [sessionId, userId]
        );

        if (inviteRows.length > 0) {
          hasAccess = true;
        } else if (session.allow_join_by_code === 1) {
          hasAccess = true;
        } else {
          hasAccess = await isFriendOf(session.master_id, userId);
        }

        if (!hasAccess) throw new Forbidden('Нет доступа к сессии');
      }

      const { hasCharacterClass, hasLegacyClass } =
        await detectCharacterClassColumns();
      const characterClassExpr = hasCharacterClass
        ? 'c.character_class'
        : hasLegacyClass
          ? 'c.`class`'
          : 'NULL';

      const hasDexScoreColumn = await detectParticipantDexScoreColumn();
      const hasNotesColumn = await detectParticipantNotesColumn();
      const optionalCols = [];
      if (hasDexScoreColumn) optionalCols.push('sp.dex_score');
      if (hasNotesColumn) optionalCols.push('sp.notes');
      const optionalSelect = optionalCols.length ? `, ${optionalCols.join(', ')}` : '';

      const [rows] = await db.promise().query(
        `
        SELECT 
          ${PARTICIPANT_ROW_COLS_SP}${optionalSelect},
          u.login AS username,
          u.avatar_url,
          c.name AS character_name_from_char,
          c.current_hp AS character_current_hp,
          c.max_hp AS character_max_hp,
          c.armor_class AS character_armor_class,
          c.level AS character_level,
          c.race AS character_race,
          ${characterClassExpr} AS character_class
        FROM session_participants sp
        LEFT JOIN users u ON u.id = sp.user_id
        LEFT JOIN characters c ON c.id = sp.character_id
        WHERE sp.session_id = ?
        ORDER BY sp.initiative DESC, sp.created_at ASC
        `,
        [sessionId]
      );

      const data = rows.map((r) => {
        const isPlayerWithCharacter = r.role === 'player' && r.character_id != null;
        const payload = {
          id: r.id,
          session_id: r.session_id,
          user_id: r.user_id,
          username: r.username || 'Unknown',
          avatar_url: r.avatar_url,
          role: r.role,
          character_id: r.character_id,
          character_name: isPlayerWithCharacter ? r.character_name_from_char : r.character_name,
          current_hp: isPlayerWithCharacter
            ? (r.character_current_hp ?? r.current_hp)
            : r.current_hp,
          max_hp: isPlayerWithCharacter ? (r.character_max_hp ?? r.max_hp) : r.max_hp,
          armor_class: isPlayerWithCharacter
            ? (r.character_armor_class ?? r.armor_class)
            : r.armor_class,
          initiative: r.initiative || 0,
          is_active: r.is_active || 0,
          is_ready: r.is_ready == null ? 0 : Number(r.is_ready),
          created_at: r.created_at,
          character_level: r.character_level,
          character_race: r.character_race,
          character_class: r.character_class,
        };
        if (hasDexScoreColumn) {
          payload.dex_score =
            r.dex_score == null || r.dex_score === '' ? null : Number(r.dex_score);
        }
        if (hasNotesColumn) {
          payload.notes = r.notes == null ? null : String(r.notes);
        }
        return payload;
      });

      res.json({ data });
    })
  );

  router.get(
    '/sessions/:id/participants/:participantId/character-view',
    authenticateToken,
    validateParams(sessionParticipantPathParamSchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const participantId = Number(req.validatedParams.participantId);
      const userId = req.user.userId;

      await assertLobbyOrParticipantReadAccess(db, sessionId, userId, isFriendOf);

      const [pRows] = await db.promise().query(
        `SELECT id, character_id FROM session_participants WHERE id = ? AND session_id = ? LIMIT 1`,
        [participantId, sessionId]
      );
      if (pRows.length === 0) throw new NotFound('Участник не найден');
      const cid = pRows[0].character_id;
      if (cid == null) throw new NotFound('Персонаж не найден');

      const [cRows] = await db
        .promise()
        .query(`SELECT ${CHARACTER_ROW_COLS} FROM characters WHERE id = ? LIMIT 1`, [cid]);
      if (cRows.length === 0) throw new NotFound('Персонаж не найден');

      res.json(cRows[0]);
    })
  );

  router.delete(
    '/sessions/:id/participants/:participantId',
    authenticateToken,
    requireMaster,
    validateParams(sessionParticipantPathParamSchema),
    asyncHandler(async (req, res) => {
      const masterId = req.user.userId;
      const sessionId = Number(req.validatedParams.id);
      const participantId = Number(req.validatedParams.participantId);

      await assertSessionMaster(db, masterId, sessionId);

      const [participantRows] = await db.promise().query(
        `SELECT ${PARTICIPANT_ROW_COLS} FROM session_participants WHERE id = ? AND session_id = ?`,
        [participantId, sessionId]
      );
      if (participantRows.length === 0) throw new NotFound('Участник не найден');

      const participant = participantRows[0];

      if (participant.role === 'player' && Number(participant.user_id) === Number(masterId)) {
        throw new Forbidden('Нельзя удалить мастера из сессии');
      }

      await db.promise().query(
        'DELETE FROM session_participants WHERE id = ? AND session_id = ?',
        [participantId, sessionId]
      );

      // Если это игрок — фиксируем «недопуск» через declined-инвайт, чтобы сессия исчезла из доступных
      // (даже если она публичная или мастер в друзьях).
      if (participant.role === 'player' && participant.user_id != null) {
        await db.promise().query(
          `
          INSERT INTO session_invites (session_id, user_id, invited_by, status, created_at)
          VALUES (?, ?, ?, 'declined', NOW())
          ON DUPLICATE KEY UPDATE status = 'declined', invited_by = VALUES(invited_by)
          `,
          [sessionId, Number(participant.user_id), masterId]
        );
      }

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(sessionId)
      );

      res.json({ message: 'Участник удален из сессии' });
    })
  );


  router.put(
    '/sessions/:id/participants/:participantId/hp',
    authenticateToken,
    requireMaster,
    validateParams(sessionParticipantPathParamSchema),
    validateBody(participantHpBodySchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const participantId = Number(req.validatedParams.participantId);
      const userId = req.user.userId;
      const { hp } = req.validated;

      await assertSessionMaster(db, userId, sessionId);

      const success = await combatService.updateHp({
        sessionId,
        participantId,
        actorUserId: userId,
        hp: Number(hp),
        idempotencyKey: getIdempotencyKey(req),
      });
      if (!success) {
        throw new NotFound('Участник не найден');
      }

      res.json({ message: 'HP обновлено' });
    })
  );


  router.get(
    '/sessions/:id/current-turn',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;

      await assertSessionAccess(db, userId, sessionId);

      const [rows] = await db.promise().query(
        `
        SELECT 
          ${PARTICIPANT_ROW_COLS_SP},
          u.login AS username,
          u.avatar_url,
          c.name AS character_name_from_char,
          c.current_hp AS character_current_hp,
          c.max_hp AS character_max_hp,
          c.armor_class AS character_armor_class
        FROM session_participants sp
        LEFT JOIN users u ON u.id = sp.user_id
        LEFT JOIN characters c ON c.id = sp.character_id
        WHERE sp.session_id = ? AND sp.is_active = 1
        LIMIT 1
        `,
        [sessionId]
      );

      if (rows.length === 0) {
        return res.json({ data: null });
      }

      const r = rows[0];
      const isPlayerWithCharacter = r.role === 'player' && r.character_id != null;
      res.json({
        data: {
          id: r.id,
          session_id: r.session_id,
          user_id: r.user_id,
          username: r.username || 'Unknown',
          avatar_url: r.avatar_url,
          role: r.role,
          character_id: r.character_id,
          character_name: isPlayerWithCharacter ? r.character_name_from_char : r.character_name,
          current_hp: isPlayerWithCharacter
            ? (r.character_current_hp ?? r.current_hp)
            : r.current_hp,
          max_hp: isPlayerWithCharacter ? (r.character_max_hp ?? r.max_hp) : r.max_hp,
          armor_class: isPlayerWithCharacter
            ? (r.character_armor_class ?? r.armor_class)
            : r.armor_class,
          initiative: r.initiative || 0,
          is_active: r.is_active || 0,
          created_at: r.created_at,
        },
      });
    })
  );


  router.get(
    '/sessions/:id/round',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;

      const { session } = await assertSessionAccess(db, userId, sessionId);
      res.json({ round: session.current_round || 1 });
    })
  );


  router.post(
    '/sessions/:id/turns',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    validateBody(combatTurnBodySchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;
      const { participant_id, action } = req.validated;

      const { session, isMaster } = await assertSessionAccess(db, userId, sessionId);

      const [participantRows] = await db.promise().query(
        `SELECT ${PARTICIPANT_ROW_COLS} FROM session_participants WHERE id = ? AND session_id = ?`,
        [participant_id, sessionId]
      );
      if (participantRows.length === 0) throw new NotFound('Участник не найден');

      const participant = participantRows[0];

      if (!isMaster && Number(participant.user_id) !== Number(userId)) {
        throw new Forbidden('Вы можете делать ход только за себя');
      }

      await db.promise().query(
        `
        INSERT INTO session_turns (session_id, participant_id, round_number, turn_order, action, created_at)
        VALUES (?, ?, ?, 1, ?, NOW())
        `,
        [sessionId, participant_id, session.current_round || 1, action || '']
      );

      await sessionEventService.appendEvent({
        sessionId,
        actorUserId: userId,
        participantId: participant_id,
        eventType: 'combat_turn_action',
        summary: 'Выполнено действие хода',
        payload: {
          action: action || '',
          round: Number(session.current_round || 1),
        },
        idempotencyKey: getIdempotencyKey(req),
      });

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(sessionId)
      );

      res.json({ message: 'Ход выполнен' });
    })
  );


  router.put(
    '/sessions/:id/ready',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    validateBody(sessionReadyBodySchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;
      const isReady = req.validated.is_ready === true;

      await assertSessionAccess(db, userId, sessionId);
      const success = await combatService.setReady({
        sessionId,
        userId,
        isReady,
        idempotencyKey: getIdempotencyKey(req),
      });
      if (!success) {
        throw new NotFound('Участник не найден');
      }

      res.json({ message: 'Готовность обновлена' });
    })
  );

  router.post(
    '/sessions/:id/start',
    authenticateToken,
    requireMaster,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;

      await assertSessionMaster(db, userId, sessionId);
      const [participants] = await db.promise().query(
        `SELECT ${PARTICIPANT_ROW_COLS} FROM session_participants WHERE session_id = ? ORDER BY initiative DESC, created_at ASC`,
        [sessionId]
      );
      await db.promise().query('UPDATE sessions SET current_round = 1 WHERE id = ?', [sessionId]);
      await db.promise().query('UPDATE session_participants SET is_active = 0 WHERE session_id = ?', [
        sessionId,
      ]);
      if (participants.length > 0) {
        await db.promise().query('UPDATE session_participants SET is_active = 1 WHERE id = ?', [
          participants[0].id,
        ]);
      }

      await lifecycleService.startSession({
        sessionId,
        actorUserId: userId,
        idempotencyKey: getIdempotencyKey(req),
      });

      res.json({ message: 'Игра началась' });
    })
  );

  router.post(
    '/sessions/:id/combat/end',
    authenticateToken,
    requireMaster,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;

      await assertSessionMaster(db, userId, sessionId);
      await db.promise().query('UPDATE sessions SET current_round = 1 WHERE id = ?', [sessionId]);
      await db.promise().query('UPDATE session_participants SET is_active = 0 WHERE session_id = ?', [
        sessionId,
      ]);

      await lifecycleService.updateMode({
        sessionId,
        actorUserId: userId,
        mode: 'action',
        idempotencyKey: getIdempotencyKey(req),
      });
      await sessionEventService.appendEvent({
        sessionId,
        actorUserId: userId,
        eventType: 'combat_finished',
        summary: 'Бой завершен мастером',
        payload: {},
        idempotencyKey: getIdempotencyKey(req),
      });

      res.json({ message: 'Бой завершен' });
    })
  );

  router.get(
    '/sessions/:id/journal',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;
      const authorColumn = await detectSessionJournalAuthorColumn();
      const textColumn = await detectSessionJournalTextColumn();
      const hasLootColumn = await detectSessionJournalLootColumn();

      await assertSessionAccess(db, userId, sessionId);
      const [rows] = await db.promise().query(
        authorColumn
          ? `
            SELECT
              j.id,
              j.session_id,
              j.${authorColumn} AS user_id,
              u.login AS username,
              j.title,
              j.${textColumn} AS description,
              ${hasLootColumn ? 'j.loot' : 'NULL'} AS loot,
              j.created_at
            FROM session_journal j
            LEFT JOIN users u ON u.id = j.${authorColumn}
            WHERE j.session_id = ?
            ORDER BY j.created_at DESC, j.id DESC
            `
          : `
            SELECT
              j.id,
              j.session_id,
              NULL AS user_id,
              NULL AS username,
              j.title,
              j.${textColumn} AS description,
              ${hasLootColumn ? 'j.loot' : 'NULL'} AS loot,
              j.created_at
            FROM session_journal j
            WHERE j.session_id = ?
            ORDER BY j.created_at DESC, j.id DESC
            `,
        [sessionId]
      );
      res.json({ data: rows });
    })
  );

  router.post(
    '/sessions/:id/journal',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    validateBody(sessionJournalCreateBodySchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;
      const title = String(req.validated.title || '').trim();
      const description = String(req.validated.description || '').trim();
      const authorColumn = await detectSessionJournalAuthorColumn();
      const textColumn = await detectSessionJournalTextColumn();
      const hasLootColumn = await detectSessionJournalLootColumn();
      const loot =
        req.validated?.loot == null || String(req.validated.loot).trim().length === 0
          ? null
          : String(req.validated.loot).trim();

      await assertSessionAccess(db, userId, sessionId);
      if (!title || !description) {
        throw new ValidationError('Необходимо заполнить заголовок и описание');
      }

      const [result] = await db.promise().query(
        authorColumn
          ? `
            INSERT INTO session_journal (session_id, ${authorColumn}, title, ${textColumn}${hasLootColumn ? ', loot' : ''}, created_at)
            VALUES (?, ?, ?, ?${hasLootColumn ? ', ?' : ''}, NOW())
            `
          : `
            INSERT INTO session_journal (session_id, title, ${textColumn}${hasLootColumn ? ', loot' : ''}, created_at)
            VALUES (?, ?, ?${hasLootColumn ? ', ?' : ''}, NOW())
            `,
        authorColumn
          ? hasLootColumn
            ? [sessionId, userId, title, description, loot]
            : [sessionId, userId, title, description]
          : hasLootColumn
            ? [sessionId, title, description, loot]
            : [sessionId, title, description]
      );

      const [rows] = await db.promise().query(
        authorColumn
          ? `
            SELECT
              j.id,
              j.session_id,
              j.${authorColumn} AS user_id,
              u.login AS username,
              j.title,
              j.${textColumn} AS description,
              ${hasLootColumn ? 'j.loot' : 'NULL'} AS loot,
              j.created_at
            FROM session_journal j
            LEFT JOIN users u ON u.id = j.${authorColumn}
            WHERE j.id = ?
            `
          : `
            SELECT
              j.id,
              j.session_id,
              NULL AS user_id,
              NULL AS username,
              j.title,
              j.${textColumn} AS description,
              ${hasLootColumn ? 'j.loot' : 'NULL'} AS loot,
              j.created_at
            FROM session_journal j
            WHERE j.id = ?
            `,
        [result.insertId]
      );

      await runProjection(() =>
        projectionServices.journalProjectionService.syncSessionJournal(sessionId)
      );

      await sessionEventService.appendEvent({
        sessionId,
        actorUserId: userId,
        eventType: 'journal_entry_created',
        summary: `Создана запись журнала: ${title}`,
        payload: { title, description, loot },
        idempotencyKey: getIdempotencyKey(req),
      });

      res.status(201).json(rows[0]);
    })
  );

  router.put(
    '/sessions/:id/mode',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    validateBody(sessionModeChangeBodySchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;
      const { mode } = req.validated;
      await assertSessionMaster(db, userId, sessionId);
      await lifecycleService.updateMode({
        sessionId,
        actorUserId: userId,
        mode,
        idempotencyKey: getIdempotencyKey(req),
      });
      res.json({ message: 'Режим обновлен', mode });
    })
  );

  router.post(
    '/sessions/:id/stop',
    authenticateToken,
    requireMaster,
    validateParams(sessionPathIdParamSchema),
    validateBody(sessionStopBodySchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;
      const reason = req.validated.reason != null ? String(req.validated.reason) : '';

      await assertSessionMaster(db, userId, sessionId);

      const hasModeColumn = await lifecycleService._detectModeColumn();
      if (hasModeColumn) {
        await db.promise().query(
          `
          UPDATE sessions
          SET mode = 'lobby', is_active = 0, current_round = 1
          WHERE id = ?
          `,
          [sessionId]
        );
      } else {
        await db.promise().query(
          `
          UPDATE sessions
          SET is_active = 0, current_round = 1
          WHERE id = ?
          `,
          [sessionId]
        );
      }

      await db.promise().query(
        `
        UPDATE session_participants
        SET is_active = 0, is_ready = 0
        WHERE session_id = ?
        `,
        [sessionId]
      );

      await sessionEventService.appendEvent({
        sessionId,
        actorUserId: userId,
        eventType: 'session_stopped',
        summary: 'Мастер остановил сессию',
        payload: reason ? { reason } : {},
        idempotencyKey: getIdempotencyKey(req),
      });

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(sessionId)
      );

      res.json({ message: 'Сессия остановлена' });
    })
  );

  router.post(
    '/sessions/:id/actions',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    validateBody(sessionActionBodySchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;
      const { action_type, participant_id, requires_master_approval, payload } = req.validated;
      await assertSessionAccess(db, userId, sessionId);
      if (action_type === 'master_note') {
        await assertSessionMaster(db, userId, sessionId);
      }
      const result = await actionService.execute({
        sessionId,
        actorUserId: userId,
        participantId: participant_id ?? null,
        actionType: action_type,
        requiresMasterApproval: requires_master_approval === true,
        payload,
        idempotencyKey: getIdempotencyKey(req),
      });
      res.status(201).json(result);
    })
  );

  router.post(
    '/sessions/:id/quick-actions',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    validateBody(sessionQuickActionBodySchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;
      const { action_type, participant_id, payload } = req.validated;
      await assertSessionAccess(db, userId, sessionId);
      const result = await quickActionService.execute({
        sessionId,
        actorUserId: userId,
        participantId: participant_id ?? null,
        actionType: action_type,
        payload,
        idempotencyKey: getIdempotencyKey(req),
      });
      res.status(201).json(result);
    })
  );

  router.post(
    '/sessions/:id/dice/roll',
    authenticateToken,
    validateParams(sessionPathIdParamSchema),
    validateBody(sessionDiceRollBodySchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;
      const {
        formula,
        roll_context,
        advantage_state,
        source_type,
        participant_id,
        payload,
      } = req.validated;
      await assertSessionAccess(db, userId, sessionId);
      const result = await diceService.roll({
        sessionId,
        actorUserId: userId,
        participantId: participant_id ?? null,
        formula,
        rollContext: roll_context,
        advantageState: advantage_state,
        sourceType: source_type,
        payload,
        idempotencyKey: getIdempotencyKey(req),
      });
      res.status(201).json(result);
    })
  );

  router.post(
    '/sessions/:id/next-turn',
    authenticateToken,
    requireMaster,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;

      const session = await assertSessionMaster(db, userId, sessionId);

      const [participants] = await db.promise().query(
        `SELECT ${PARTICIPANT_ROW_COLS} FROM session_participants WHERE session_id = ? ORDER BY initiative DESC, created_at ASC`,
        [sessionId]
      );

      if (participants.length === 0) {
        throw new ValidationError('Нет участников в сессии');
      }

      const currentIndex = participants.findIndex((p) => p.is_active === 1);
      let nextIndex;

      if (currentIndex === -1 || currentIndex === participants.length - 1) {
        nextIndex = 0;
        const newRound = (session.current_round || 1) + 1;
        await db.promise().query('UPDATE sessions SET current_round = ? WHERE id = ?', [newRound, sessionId]);
        await db.promise().query('UPDATE session_participants SET is_active = 0 WHERE session_id = ?', [sessionId]);
      } else {
        nextIndex = currentIndex + 1;
        await db.promise().query('UPDATE session_participants SET is_active = 0 WHERE session_id = ?', [sessionId]);
      }

      await db.promise().query('UPDATE session_participants SET is_active = 1 WHERE id = ?', [
        participants[nextIndex].id,
      ]);

      await sessionEventService.appendEvent({
        sessionId,
        actorUserId: userId,
        participantId: participants[nextIndex].id,
        eventType: 'combat_next_turn',
        summary: 'Переход к следующему ходу',
        payload: {
          nextParticipantId: Number(participants[nextIndex].id),
        },
        idempotencyKey: getIdempotencyKey(req),
      });

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(sessionId)
      );

      res.json({ message: 'Следующий ход' });
    })
  );

  router.post(
    '/sessions/:id/combat/initiative/roll',
    authenticateToken,
    requireMaster,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;

      await assertSessionMaster(db, userId, sessionId);

      const [participants] = await db.promise().query(
        `
        SELECT id, role, character_id, initiative, dex_score, created_at
        FROM session_participants
        WHERE session_id = ?
        `,
        [sessionId]
      );

      // Подгружаем dex для игроков (если есть привязанный персонаж).
      const charIds = participants
        .map((p) => (p.character_id != null ? Number(p.character_id) : null))
        .filter((v) => typeof v === 'number' && v > 0);
      const uniqueCharIds = [...new Set(charIds)];
      /** @type {Map<number, number>} */
      const dexScoreByCharId = new Map();
      if (uniqueCharIds.length > 0) {
        const [charRows] = await db.promise().query(
          `
          SELECT id, ability_scores
          FROM characters
          WHERE id IN (?)
          `,
          [uniqueCharIds]
        );
        for (const row of charRows) {
          try {
            const raw = row.ability_scores;
            const parsed = typeof raw === 'string' ? JSON.parse(raw) : raw;
            const dex = Number(parsed?.dexterity ?? parsed?.dex ?? 0);
            if (Number.isFinite(dex) && dex > 0) {
              dexScoreByCharId.set(Number(row.id), dex);
            }
          } catch (_) {}
        }
      }

      const rollD20 = () => 1 + Math.floor(Math.random() * 20);
      const dexMod = (score) => Math.floor((Number(score) - 10) / 2);

      const updates = participants.map((p) => {
        const role = String(p.role || '').toLowerCase();
        const charId = p.character_id != null ? Number(p.character_id) : null;
        const dexScoreFromParticipant = Number(p.dex_score || 0);

        let total = rollD20();
        if (role === 'player' && charId != null) {
          const dexScore = dexScoreByCharId.get(charId);
          if (dexScore != null) {
            total += dexMod(dexScore);
          }
        } else {
          // Участник без привязки к листу: модификатор из dex_score в строке участника.
          if (Number.isFinite(dexScoreFromParticipant) && dexScoreFromParticipant > 0) {
            total += dexMod(dexScoreFromParticipant);
          }
        }
        return { id: Number(p.id), initiative: total };
      });

      for (const u of updates) {
        await db
          .promise()
          .query('UPDATE session_participants SET initiative = ? WHERE id = ? AND session_id = ?', [
            u.initiative,
            u.id,
            sessionId,
          ]);
      }

      // Сбрасываем раунд и активного участника по новой сортировке инициативы.
      const [sorted] = await db.promise().query(
        `
        SELECT id
        FROM session_participants
        WHERE session_id = ?
        ORDER BY initiative DESC, created_at ASC
        `,
        [sessionId]
      );
      await db.promise().query('UPDATE sessions SET current_round = 1 WHERE id = ?', [sessionId]);
      await db.promise().query('UPDATE session_participants SET is_active = 0 WHERE session_id = ?', [sessionId]);
      if (sorted.length > 0) {
        await db.promise().query('UPDATE session_participants SET is_active = 1 WHERE id = ?', [
          sorted[0].id,
        ]);
      }

      await sessionEventService.appendEvent({
        sessionId,
        actorUserId: userId,
        eventType: 'combat_initiative_rolled',
        summary: 'Мастер пересчитал инициативу',
        payload: { count: updates.length },
        idempotencyKey: getIdempotencyKey(req),
      });

      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSession(sessionId)
      );

      res.json({ message: 'Инициатива пересчитана' });
    })
  );
}

module.exports = { registerSessionActionRoutes };
