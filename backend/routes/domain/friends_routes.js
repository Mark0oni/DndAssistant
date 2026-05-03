const { FRIEND_ROW_COLS } = require('../helpers/sql_fragments');
const { runProjectionWithRetry } = require('../../services/projections/retry');
const { enqueueProjectionTask, drainProjectionOutbox } = require('../../services/projections/outbox');

/**
 * Маршруты друзей и заявок в друзья под `/api`
 * @param {import('express').Router} router
 * @param {{
 *   db: import('mysql2').Pool;
 *   authenticateToken: import('express').RequestHandler;
 *   asyncHandler: (fn: Function) => import('express').RequestHandler;
 *   validateBody: (schema: object) => import('express').RequestHandler;
 *   validateParams: (schema: object) => import('express').RequestHandler;
 *   friendRequestBodySchema: object;
 *   friendRequestCompositeIdParamSchema: object;
 *   numericUserIdParamSchema: object;
 *   NotFound: typeof import('../../middleware/http_errors').NotFound;
 *   Forbidden: typeof import('../../middleware/http_errors').Forbidden;
 *   ValidationError: typeof import('../../middleware/http_errors').ValidationError;
 * }} deps
 */
function registerFriendsRoutes(router, deps) {
  const {
    db,
    projectionServices,
    authenticateToken,
    asyncHandler,
    validateBody,
    validateParams,
    friendRequestBodySchema,
    friendRequestCompositeIdParamSchema,
    numericUserIdParamSchema,
    NotFound,
    Forbidden,
    ValidationError,
  } = deps;

  const runProjection = async (job) => {
    return runProjectionWithRetry(job, { tag: 'friend_projection' });
  };
  
  const reconcileUserReadModels = async (userId) => {
    const okA = await runProjection(() =>
      projectionServices.friendProjectionService.syncFriendListForUser(userId)
    );
    const okB = await runProjection(() =>
      projectionServices.notificationProjectionService.syncNotificationsForUser(userId)
    );
    if (!(okA && okB)) {
      await enqueueProjectionTask(db, 'user_reconcile', { userId });
    }
    await drainProjectionOutbox({ db, projectionServices, limit: 10 });
  };

  const reconcileRelationshipReadModels = async (userIdA, userIdB) => {
    const okA = await runProjection(() =>
      projectionServices.friendProjectionService.syncRelationship(userIdA, userIdB)
    );
    const okB = await runProjection(() =>
      projectionServices.notificationProjectionService.syncNotificationsForUser(userIdA)
    );
    const okC = await runProjection(() =>
      projectionServices.notificationProjectionService.syncNotificationsForUser(userIdB)
    );
    const okD = await runProjection(() =>
      projectionServices.sessionProjectionService.syncUserSessionCards(userIdA)
    );
    const okE = await runProjection(() =>
      projectionServices.sessionProjectionService.syncUserSessionCards(userIdB)
    );
    if (!(okA && okB && okC && okD && okE)) {
      await enqueueProjectionTask(db, 'relationship_reconcile', { userIdA, userIdB });
    }
    await drainProjectionOutbox({ db, projectionServices, limit: 10 });
  };

  const parseCompositeRequestId = (idParam) => {
    const parts = String(idParam).split('_');
    return {
      requesterId: Number(parts[0]),
      friendId: Number(parts[1]),
    };
  };

  const assertPendingIncomingRequest = async (requesterId, userId) => {
    const [requestRows] = await db.promise().query(
      `SELECT ${FRIEND_ROW_COLS} FROM friends WHERE user_id = ? AND friend_id = ? AND status = ?`,
      [requesterId, userId, 'pending']
    );
    if (requestRows.length === 0) {
      throw new NotFound('Заявка не найдена');
    }
  };


  router.get('/friends', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      await reconcileUserReadModels(userId);
      const [rows] = await db.promise().query(
        `
        SELECT u.id,
               u.login AS username,
               u.firebase_uid AS firebase_uid,
               u.preferred_role AS role,
               u.experience,
               u.avatar_url,
               u.real_name,
               u.age,
               u.created_at,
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
        ORDER BY is_online DESC, u.login ASC
        `,
        [userId, userId]
      );
      res.json({ data: rows });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });


  router.get('/friends/requests/incoming', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      await reconcileUserReadModels(userId);
      const [rows] = await db.promise().query(
        `
        SELECT CONCAT(f.user_id, '_', f.friend_id) AS id, u.id AS requested_by_id, u.login AS username, f.status, u.avatar_url
        FROM friends f
        JOIN users u ON u.id = f.user_id
        WHERE f.friend_id = ? AND f.status IN ('pending', 'accepted', 'declined')
        ORDER BY f.user_id DESC
        `,
        [userId]
      );
      res.json({ data: rows });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });


  router.get('/friends/requests/outgoing', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      await reconcileUserReadModels(userId);
      const [rows] = await db.promise().query(
        `
        SELECT CONCAT(f.user_id, '_', f.friend_id) AS id, u.id AS requested_to_id, u.login AS username, f.status, u.avatar_url
        FROM friends f
        JOIN users u ON u.id = f.friend_id
        WHERE f.user_id = ? AND f.status IN ('pending', 'accepted', 'declined')
        ORDER BY f.user_id DESC
        `,
        [userId]
      );
      res.json({ data: rows });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });


  router.post(
    '/friends/requests',
    authenticateToken,
    validateBody(friendRequestBodySchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const { username } = req.validated;

      const [userRows] = await db.promise().query('SELECT id FROM users WHERE login = ?', [
        username.trim(),
      ]);

      if (userRows.length === 0) {
        throw new NotFound('Пользователь не найден');
      }

      const friendId = userRows[0].id;

      if (friendId === userId) {
        throw new ValidationError('Нельзя добавить самого себя в друзья');
      }

      const [existingRows] = await db.promise().query(
        `SELECT ${FRIEND_ROW_COLS} FROM friends WHERE user_id = ? AND friend_id = ?`,
        [userId, friendId]
      );

      if (existingRows.length > 0) {
        const existing = existingRows[0];
        if (existing.status === 'accepted') {
          await reconcileRelationshipReadModels(userId, friendId);
          throw new ValidationError('Пользователь уже в друзьях');
        }
        if (existing.status === 'pending') {
          await reconcileRelationshipReadModels(userId, friendId);
          throw new ValidationError('Заявка уже отправлена');
        }
      }

      await db.promise().query(
        `
        INSERT INTO friends (user_id, friend_id, status, created_at)
        VALUES (?, ?, 'pending', NOW())
        ON DUPLICATE KEY UPDATE status = 'pending', created_at = NOW()
        `,
        [userId, friendId]
      );

      await reconcileRelationshipReadModels(userId, friendId);

      res.json({ message: 'Заявка отправлена' });
    })
  );


  router.post(
    '/friends/requests/:id/accept',
    authenticateToken,
    validateParams(friendRequestCompositeIdParamSchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const idParam = req.validatedParams.id;

      const { requesterId } = parseCompositeRequestId(idParam);
      await assertPendingIncomingRequest(requesterId, userId);

      await db.promise().query(
        'UPDATE friends SET status = ? WHERE user_id = ? AND friend_id = ?',
        ['accepted', requesterId, userId]
      );

      await db.promise().query(
        `
        INSERT INTO friends (user_id, friend_id, status, created_at)
        VALUES (?, ?, 'accepted', NOW())
        ON DUPLICATE KEY UPDATE status = 'accepted'
        `,
        [userId, requesterId]
      );

      await reconcileRelationshipReadModels(userId, requesterId);

      res.json({ message: 'Заявка принята' });
    })
  );


  router.post(
    '/friends/requests/:id/decline',
    authenticateToken,
    validateParams(friendRequestCompositeIdParamSchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const idParam = req.validatedParams.id;

      const { requesterId } = parseCompositeRequestId(idParam);
      await assertPendingIncomingRequest(requesterId, userId);

      await db.promise().query(
        'UPDATE friends SET status = ? WHERE user_id = ? AND friend_id = ?',
        ['declined', requesterId, userId]
      );

      await reconcileRelationshipReadModels(userId, requesterId);

      res.json({ message: 'Заявка отклонена' });
    })
  );


  router.delete(
    '/friends/requests/:id',
    authenticateToken,
    validateParams(friendRequestCompositeIdParamSchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const idParam = req.validatedParams.id;

      const { requesterId, friendId } = parseCompositeRequestId(idParam);

      if (userId !== requesterId && userId !== friendId) {
        throw new Forbidden('Нет доступа к этой заявке');
      }

      const [requestRows] = await db.promise().query(
        `SELECT ${FRIEND_ROW_COLS} FROM friends WHERE user_id = ? AND friend_id = ?`,
        [requesterId, friendId]
      );

      if (requestRows.length === 0) {
        throw new NotFound('Заявка не найдена');
      }

      await db.promise().query('DELETE FROM friends WHERE user_id = ? AND friend_id = ?', [
        requesterId,
        friendId,
      ]);

      await reconcileRelationshipReadModels(requesterId, friendId);

      res.json({ message: 'Заявка отменена' });
    })
  );


  router.delete(
    '/friends/:id',
    authenticateToken,
    validateParams(numericUserIdParamSchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const friendId = parseInt(req.validatedParams.id, 10);

      if (friendId === userId) {
        throw new ValidationError('Нельзя удалить самого себя');
      }

      const [friendRows] = await db.promise().query(
        `SELECT ${FRIEND_ROW_COLS} FROM friends WHERE user_id = ? AND friend_id = ? AND status = ?`,
        [userId, friendId, 'accepted']
      );

      if (friendRows.length === 0) {
        throw new NotFound('Друг не найден в списке друзей');
      }

      await db.promise().query(
        'DELETE FROM friends WHERE (user_id = ? AND friend_id = ?) OR (user_id = ? AND friend_id = ?)',
        [userId, friendId, friendId, userId]
      );

      await reconcileRelationshipReadModels(userId, friendId);

      res.json({ message: 'Друг удален из списка друзей' });
    })
  );
}

module.exports = { registerFriendsRoutes };
