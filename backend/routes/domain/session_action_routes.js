/**
 * Маршруты операций с игровой сессией: CRUD, участники, ходы (под `/api`).
 * @param {import('express').Router} router
 * @param {Record<string, unknown>} deps
 */
function registerSessionActionRoutes(router, deps) {
  const {
    db,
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
    addNpcParticipantBodySchema,
    combatTurnBodySchema,
    NotFound,
    Forbidden,
    ValidationError,
  } = deps;

  router.post(
    '/sessions',
    authenticateToken,
    requireMaster,
    validateBody(createSessionBodySchema),
    asyncHandler(async (req, res) => {
      const masterId = req.user.userId;
      const { name, description, allowJoinByCode } = req.validated;

      const inviteCode = allowJoinByCode ? generateCode(10) : null;

      const [result] = await db.promise().query(
        `
        INSERT INTO sessions (name, description, master_id, invite_code, allow_join_by_code, is_active, created_at)
        VALUES (?, ?, ?, ?, ?, 1, NOW())
        `,
        [name, description ?? '', masterId, inviteCode, allowJoinByCode ? 1 : 0]
      );

      const sessionId = result.insertId;

      const [sessionRows] = await db.promise().query(
        `
        SELECT ${SESSION_LIST_SELECT_S},
               (SELECT COUNT(*) FROM session_participants sp WHERE sp.session_id = s.id) AS participants_count
        FROM sessions s WHERE s.id = ?
        `,
        [sessionId]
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
      const rows0 = await assertSessionMaster(db, masterId, sessionId);

      let inviteCode = rows0.invite_code;
      const prevAllow = rows0.allow_join_by_code === 1;
      const nextAllow =
        body.allowJoinByCode !== undefined ? !!body.allowJoinByCode : prevAllow;

      if (!prevAllow && nextAllow && (!inviteCode || inviteCode.length === 0)) inviteCode = generateCode(10);
      if (prevAllow && !nextAllow) inviteCode = null;

      const nextName = body.name !== undefined ? body.name : rows0.name;
      const nextDesc =
        body.description !== undefined ? body.description ?? '' : rows0.description ?? '';

      await db.promise().query(
        `
        UPDATE sessions
        SET name = ?, description = ?, allow_join_by_code = ?, invite_code = ?
        WHERE id = ?
        `,
        [nextName, nextDesc, nextAllow ? 1 : 0, inviteCode, sessionId]
      );

      const [updatedRows] = await db.promise().query(
        `
        SELECT ${SESSION_LIST_SELECT_S},
               (SELECT COUNT(*) FROM session_participants sp WHERE sp.session_id = s.id) AS participants_count
        FROM sessions s WHERE s.id = ?
        `,
        [sessionId]
      );

      res.json(updatedRows[0]);
    })
  );


  router.delete(
    '/sessions/:id',
    authenticateToken,
    requireMaster,
    validateParams(sessionPathIdParamSchema),
    asyncHandler(async (req, res) => {
      const masterId = req.user.userId;
      const sessionId = Number(req.validatedParams.id);
      await assertSessionMaster(db, masterId, sessionId);

      await db.promise().query('DELETE FROM session_invites WHERE session_id = ?', [sessionId]);
      await db.promise().query('DELETE FROM session_participants WHERE session_id = ?', [sessionId]);
      await db.promise().query('DELETE FROM sessions WHERE id = ?', [sessionId]);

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
      await assertSessionMaster(db, masterId, sessionId);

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
        `SELECT id FROM session_invites WHERE session_id = ? AND user_id = ? AND status = 'pending'`,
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

      if (partRows.length > 0) {
        await db.promise().query(
          'DELETE FROM session_participants WHERE session_id = ? AND user_id = ?',
          [sessionId, userId]
        );
      }

      const [invRows] = await db.promise().query(
        `SELECT status FROM session_invites WHERE session_id = ? AND user_id = ? AND status IN ('pending','accepted') LIMIT 1`,
        [sessionId, userId]
      );
      if (invRows.length > 0) {
        await db.promise().query(
          `UPDATE session_invites SET status = 'declined' WHERE session_id = ? AND user_id = ?`,
          [sessionId, userId]
        );
      }

      if (partRows.length === 0 && invRows.length === 0) {
        throw new NotFound('Вы не являетесь участником этой сессии');
      }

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
        `SELECT id FROM session_invites WHERE session_id = ? AND user_id = ? AND status = 'pending'`,
        [sessionId, userId]
      );
      if (invRows.length === 0) throw new NotFound('Приглашение не найдено');

      await db.promise().query(
        `UPDATE session_invites SET status = 'declined' WHERE session_id = ? AND user_id = ?`,
        [sessionId, userId]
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

      const [rows] = await db.promise().query(
        `
        SELECT 
          ${PARTICIPANT_ROW_COLS_SP},
          u.login AS username,
          u.avatar_url,
          c.name AS character_name_from_char,
          c.current_hp AS character_current_hp,
          c.max_hp AS character_max_hp,
          c.armor_class AS character_armor_class,
          c.level AS character_level,
          c.race AS character_race,
          c.\`class\` AS character_class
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
        return {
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
          character_level: r.character_level,
          character_race: r.character_race,
          character_class: r.character_class,
        };
      });

      res.json({ data });
    })
  );


  router.post(
    '/sessions/:id/participants',
    authenticateToken,
    requireMaster,
    validateParams(sessionPathIdParamSchema),
    validateBody(addNpcParticipantBodySchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const userId = req.user.userId;
      const { role, name, hp, ac, initiative } = req.validated;

      await assertSessionMaster(db, userId, sessionId);

      const hpVal = hp !== undefined ? hp : 10;
      const acVal = ac !== undefined ? ac : 10;
      const iniVal = initiative !== undefined ? initiative : 0;

      const [result] = await db.promise().query(
        `
        INSERT INTO session_participants 
        (session_id, user_id, role, character_name, current_hp, max_hp, armor_class, initiative, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())
        `,
        [sessionId, userId, role, name, hpVal, hpVal, acVal, iniVal]
      );

      const [newRow] = await db.promise().query(
        `SELECT ${PARTICIPANT_ROW_COLS} FROM session_participants WHERE id = ?`,
        [result.insertId]
      );
      const r = newRow[0];

      res.status(201).json({
        id: r.id,
        session_id: r.session_id,
        user_id: r.user_id,
        username: r.character_name,
        role: r.role,
        character_name: r.character_name,
        current_hp: r.current_hp,
        max_hp: r.max_hp,
        armor_class: r.armor_class,
        initiative: r.initiative || 0,
        is_active: r.is_active || 0,
        created_at: r.created_at,
      });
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

      const [updateResult] = await db.promise().query(
        'UPDATE session_participants SET current_hp = ? WHERE id = ? AND session_id = ?',
        [Number(hp), participantId, sessionId]
      );
      if (!updateResult || Number(updateResult.affectedRows || 0) === 0) {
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

      res.json({ message: 'Ход выполнен' });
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

      res.json({ message: 'Следующий ход' });
    })
  );
}

module.exports = { registerSessionActionRoutes };
