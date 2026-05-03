const { SESSION_LIST_SELECT_S } = require('../helpers/sql_fragments');

/**
 * Списки сессий: `GET /sessions`, `GET /sessions/available`, `GET /sessions/invites`.
 * @param {import('express').Router} router
 * @param {{ db: import('mysql2').Pool; authenticateToken: import('express').RequestHandler; getUserRoles: (row: object) => object }} deps
 */
function registerSessionListRoutes(router, deps) {
  const { db, authenticateToken, getUserRoles } = deps;


  router.get('/sessions', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;

      const [meRows] = await db
        .promise()
        .query('SELECT preferred_role, roles FROM users WHERE id = ?', [userId]);
      if (meRows.length === 0) return res.status(404).json({ error: 'Пользователь не найден' });

      const { hasMaster: hasMasterRole, hasPlayer: hasPlayerRole } = getUserRoles(meRows[0]);

      const masterQuery = `
        SELECT ${SESSION_LIST_SELECT_S},
               (SELECT COUNT(*) FROM session_participants sp WHERE sp.session_id = s.id) AS participants_count,
               (SELECT COUNT(*) FROM session_participants spc WHERE spc.session_id = s.id AND spc.role = 'player') AS player_count,
               CAST(NULL AS CHAR) AS invite_status
        FROM sessions s
        WHERE s.master_id = ?
      `;

      const playerQuery = `
        SELECT ${SESSION_LIST_SELECT_S},
               (SELECT COUNT(*) FROM session_participants sp2 WHERE sp2.session_id = s.id) AS participants_count,
               (SELECT COUNT(*) FROM session_participants spc2 WHERE spc2.session_id = s.id AND spc2.role = 'player') AS player_count,
               (SELECT si.status FROM session_invites si WHERE si.session_id = s.id AND si.user_id = ? LIMIT 1) AS invite_status
        FROM sessions s
        WHERE s.id IN (
          SELECT session_id FROM session_participants WHERE user_id = ?
          UNION
          SELECT session_id FROM session_invites WHERE user_id = ? AND status IN ('pending', 'accepted')
        )
      `;

      let sql = '';
      const params = [];

      if (hasMasterRole && hasPlayerRole) {
        sql = `
          ${masterQuery}
          UNION
          ${playerQuery}
          ORDER BY created_at DESC
        `;
        params.push(userId, userId, userId, userId);
      } else if (hasMasterRole) {
        sql = `
          ${masterQuery}
          ORDER BY s.created_at DESC
        `;
        params.push(userId);
      } else {
        sql = `
          ${playerQuery}
          ORDER BY s.created_at DESC
        `;
        params.push(userId, userId, userId);
      }

      const [rows] = await db.promise().query(sql, params);
      res.json({ data: rows });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });


  router.get('/sessions/available', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;

      const [meRows] = await db
        .promise()
        .query('SELECT preferred_role, roles FROM users WHERE id = ?', [userId]);
      if (meRows.length === 0) return res.status(404).json({ error: 'Пользователь не найден' });

      const { hasPlayer: hasPlayerRole } = getUserRoles(meRows[0]);
      if (!hasPlayerRole) return res.json({ data: [] });

      const [rows] = await db.promise().query(
        `
        SELECT ${SESSION_LIST_SELECT_S},
               (SELECT COUNT(*) FROM session_participants sp2 WHERE sp2.session_id = s.id) AS participants_count,
               (SELECT COUNT(*) FROM session_participants spc3 WHERE spc3.session_id = s.id AND spc3.role = 'player') AS player_count
        FROM sessions s
        WHERE
          s.master_id != ?
          AND NOT EXISTS (
            SELECT 1 FROM session_participants sp
            WHERE sp.session_id = s.id AND sp.user_id = ?
          )
          AND NOT EXISTS (
            SELECT 1 FROM session_invites si
            WHERE si.session_id = s.id AND si.user_id = ? AND si.status IN ('pending','accepted','declined')
          )
          AND (
            s.allow_join_by_code = 1
          OR EXISTS (
            SELECT 1 FROM friends f
            WHERE f.user_id = s.master_id AND f.friend_id = ? AND f.status = 'accepted'
          )
          )
        ORDER BY s.created_at DESC
        `,
        [userId, userId, userId, userId]
      );

      res.json({ data: rows });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });


  router.get('/sessions/invites', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;

      const [rows] = await db.promise().query(
        `
        SELECT
          si.session_id,
          s.name AS session_name,
          u.login AS from_user,
          si.status,
          si.created_at
        FROM session_invites si
        JOIN sessions s ON s.id = si.session_id
        JOIN users u ON u.id = si.invited_by
        WHERE si.user_id = ? AND si.status = 'pending'
        ORDER BY si.created_at DESC
        `,
        [userId]
      );

      const data = rows.map((r) => ({
        session_id: r.session_id,
        session_name: r.session_name,
        from: r.from_user,
        status: r.status,
        created_at: r.created_at,
      }));

      res.json({ data });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });
}

module.exports = { registerSessionListRoutes };
