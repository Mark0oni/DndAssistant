const { Forbidden, NotFound } = require('../../middleware/http_errors');
const { SESSION_ROW_COLS, PARTICIPANT_ROW_COLS } = require('./sql_fragments');

/**
 * Проверяет, что сессия существует и пользователь является ее мастером.
 * @param {import('mysql2').Pool} db
 */
async function assertSessionMaster(db, userId, sessionId) {
  const session = await loadSessionRow(db, sessionId);
  if (Number(session.master_id) !== Number(userId)) {
    throw new Forbidden('Только владелец может выполнить действие');
  }
  return session;
}

/**
 * Загружает сессию по id или бросает NotFound.
 * @param {import('mysql2').Pool} db
 */
async function loadSessionRow(db, sessionId) {
  const [rows] = await db
    .promise()
    .query(`SELECT ${SESSION_ROW_COLS} FROM sessions WHERE id = ?`, [sessionId]);
  if (rows.length === 0) throw new NotFound('Сессия не найдена');
  return rows[0];
}

/**
 * Проверяет доступ к сессии: мастер всегда имеет доступ, иначе нужен статус участника.
 * @param {import('mysql2').Pool} db
 * @param {{ requireMaster?: boolean }} [opts]
 * @returns {Promise<{ session: object, isMaster: boolean }>}
 */
/**
 * Кто может смотреть список участников кампании (как GET /sessions/:id/participants):
 * мастер, любой строкой в participants, или инвайт / публичный код / друг мастера.
 */
async function assertLobbyOrParticipantReadAccess(db, sessionId, userId, isFriendOf) {
  const sid = Number(sessionId);
  const uid = Number(userId);

  const [sessionRows] = await db.promise().query(
    'SELECT master_id, allow_join_by_code FROM sessions WHERE id = ?',
    [sid]
  );
  if (sessionRows.length === 0) throw new NotFound('Сессия не найдена');

  const session = sessionRows[0];
  const isMaster = Number(session.master_id) === uid;

  const [participantRows] = await db.promise().query(
    `SELECT 1 FROM session_participants WHERE session_id = ? AND user_id = ?`,
    [sid, uid]
  );

  if (!isMaster && participantRows.length === 0) {
    let hasAccess = false;

    const [inviteRows] = await db.promise().query(
      `SELECT 1 FROM session_invites WHERE session_id = ? AND user_id = ? AND status IN ('pending', 'accepted') LIMIT 1`,
      [sid, uid]
    );

    if (inviteRows.length > 0) {
      hasAccess = true;
    } else if (session.allow_join_by_code === 1) {
      hasAccess = true;
    } else {
      hasAccess = await isFriendOf(session.master_id, uid);
    }

    if (!hasAccess) throw new Forbidden('Нет доступа к сессии');
  }
}

async function assertSessionAccess(db, userId, sessionId, opts = {}) {
  const { requireMaster = false } = opts;
  const session = await loadSessionRow(db, sessionId);
  const uid = Number(userId);
  const isMaster = Number(session.master_id) === uid;
  if (isMaster) return { session, isMaster: true };
  if (requireMaster) {
    throw new Forbidden('Только владелец может выполнить действие');
  }
  const [pRows] = await db
    .promise()
    .query(
      `SELECT ${PARTICIPANT_ROW_COLS} FROM session_participants WHERE session_id = ? AND user_id = ? LIMIT 1`,
      [sessionId, userId]
    );
  if (pRows.length === 0) throw new Forbidden('Нет доступа к сессии');
  return { session, isMaster: false, participant: pRows[0] };
}

module.exports = {
  assertSessionMaster,
  assertLobbyOrParticipantReadAccess,
  assertSessionAccess,
  loadSessionRow,
};
