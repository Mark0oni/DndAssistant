/**
 * Вспомогательная логика присоединения пользователя к сессии.
 * Доступ разрешается по invite-коду, активному приглашению или дружбе с мастером.
 */
async function joinSessionForUser({ db, session, userId, isFriendOf, Forbidden }) {
  if (Number(session.master_id) === Number(userId)) {
    throw new Forbidden('Нельзя присоединиться к своей сессии');
  }

  let allowed = session.allow_join_by_code === 1;
  if (!allowed) {
    const [invRows] = await db.promise().query(
      `SELECT 1 FROM session_invites WHERE session_id = ? AND user_id = ? AND status IN ('pending','accepted') LIMIT 1`,
      [session.id, userId]
    );
    allowed = invRows.length > 0;
  }
  if (!allowed) {
    allowed = await isFriendOf(session.master_id, userId);
  }
  if (!allowed) throw new Forbidden('Нет доступа к сессии');

  await db.promise().query(
    `
    INSERT INTO session_participants (session_id, user_id, role, created_at)
    VALUES (?, ?, 'player', NOW())
    ON DUPLICATE KEY UPDATE role = 'player'
    `,
    [session.id, userId]
  );

  await db.promise().query(
    `UPDATE session_invites SET status = 'accepted' WHERE session_id = ? AND user_id = ?`,
    [session.id, userId]
  );
}

module.exports = { joinSessionForUser };
