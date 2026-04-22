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
  assertSessionAccess,
  loadSessionRow,
};
