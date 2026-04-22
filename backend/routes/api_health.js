/**
 * Регистрирует `GET /api/health` и проверку схемы БД (кроме production).
 * @param {import('express').Router} router
 * @param {import('mysql2').Connection | import('mysql2').Pool} db
 */
function registerHealthCheck(router, db) {
  router.get('/health', async (req, res) => {
    const isProd = process.env.NODE_ENV === 'production';
    try {
      await db.promise().query('SELECT 1');

      if (isProd) {
        return res.json({ ok: true, dbOk: true });
      }

      const expectedTables = [
        'users',
        'refresh_tokens',
        'auth_sessions',
        'friends',
        'sessions',
        'session_participants',
        'session_invites',
        'characters',
        'session_turns',
        'session_messages',
        'session_journal',
      ];

      const dbName = process.env.DB_NAME;
      if (!dbName) {
        return res.status(500).json({
          ok: false,
          dbOk: true,
          error: 'DB_NAME is not configured',
        });
      }

      const [rows] = await db
        .promise()
        .query(
          `
          SELECT table_name
          FROM information_schema.tables
          WHERE table_schema = ?
          `,
          [dbName]
        );

      const existing = new Set(
        rows.map((r) => String(r.TABLE_NAME ?? r.table_name ?? '')).filter(Boolean)
      );
      const missingTables = expectedTables.filter((t) => !existing.has(t));

      return res.json({
        ok: missingTables.length === 0,
        dbOk: true,
        dbName,
        missingTables,
      });
    } catch (e) {
      if (isProd) {
        console.error('health check failed', e);
        return res.status(500).json({ ok: false, dbOk: false });
      }
      return res.status(500).json({
        ok: false,
        dbOk: false,
        error: e?.message ?? String(e),
      });
    }
  });
}

module.exports = { registerHealthCheck };
