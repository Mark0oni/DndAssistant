const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const { runProjectionWithRetry } = require('../../services/projections/retry');
const { enqueueProjectionTask, drainProjectionOutbox } = require('../../services/projections/outbox');

/**
 * Маршруты аутентификации, сброса пароля и профиля пользователя под `/api`
 * @param {import('express').Router} router
 * @param {Record<string, unknown>} deps
 */
function registerAuthUserRoutes(router, deps) {
  const {
    db,
    projectionServices,
    asyncHandler,
    validateBody,
    requireRefreshTokenPresent,
    authenticateToken,
    authLimiter,
    refreshLimiter,
    sanitizeUser,
    getUserRoles,
    verifyJwtAsync,
    hashRefreshToken,
    generateSessionId,
    generateTokenId,
    generateCode,
    sqlUserByLoginForAuth,
    registerBodySchema,
    loginBodySchema,
    refreshBodySchema,
    changePasswordBodySchema,
    forgotPasswordBodySchema,
    resetPasswordBodySchema,
    updateAvatarBodySchema,
    updateGameTabEntryBodySchema,
    updateUserRoleBodySchema,
    updateUserProfileBodySchema,
    NotFound,
    Forbidden,
    ValidationError,
  } = deps;

  const runProjection = async (job) => {
    return runProjectionWithRetry(job, { tag: 'auth_projection' });
  };
  
  const reconcileUserReadModels = async (userId) => {
    const okA = await runProjection(() =>
      projectionServices.friendProjectionService.syncFriendListForUser(userId)
    );
    const okB = await runProjection(() =>
      projectionServices.notificationProjectionService.syncNotificationsForUser(userId)
    );
    const okC = await runProjection(() =>
      projectionServices.sessionProjectionService.syncUserSessionCards(userId)
    );
    if (!(okA && okB && okC)) {
      await enqueueProjectionTask(db, 'user_reconcile', { userId });
    }
    await drainProjectionOutbox({ db, projectionServices, limit: 10 });
  };

  const issueSession = async (user, req) => {
    const sid = generateSessionId();
    const accessToken = jwt.sign(
      { userId: user.id, login: user.login, sid },
      process.env.JWT_ACCESS_SECRET,
      { expiresIn: '15m' }
    );
    const refreshToken = jwt.sign(
      { userId: user.id, sid, jti: generateTokenId() },
      process.env.JWT_REFRESH_SECRET,
      { expiresIn: '30d' }
    );
    const refreshTokenHash = hashRefreshToken(refreshToken);
    await db
      .promise()
      .query(
        'INSERT INTO auth_sessions (id, user_id, refresh_token_hash, created_at, user_agent, ip) VALUES (?, ?, ?, NOW(), ?, ?)',
        [sid, user.id, refreshTokenHash, req.headers['user-agent'] || null, req.ip || null]
      );
    return { accessToken, refreshToken };
  };


  router.get('/user', authenticateToken, async (req, res) => {
    try {
      const [rows] = await db.promise().query(
        'SELECT id, login, firebase_uid, email, real_name, age, experience, preferred_role, roles, avatar_url, created_at, game_tab_entry_completed FROM users WHERE id = ?',
        [req.user.userId]
      );
      if (rows.length === 0) return res.status(404).json({ error: 'Пользователь не найден' });
      res.json(sanitizeUser(rows[0]));
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });


  router.put(
    '/user/avatar',
    authenticateToken,
    validateBody(updateAvatarBodySchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const { avatarUrl } = req.validated;

      await db.promise().query(
        'UPDATE users SET avatar_url = ? WHERE id = ?',
        [avatarUrl, userId]
      );

      const [rows] = await db.promise().query(
        'SELECT id, login, email, real_name, age, experience, preferred_role, roles, avatar_url, created_at, game_tab_entry_completed FROM users WHERE id = ?',
        [userId]
      );
      if (rows.length === 0) throw new NotFound('Пользователь не найден');

      await runProjection(() =>
        projectionServices.friendProjectionService.syncUserAndFriends(userId)
      );
      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSessionsForUser(userId)
      );

      res.json(sanitizeUser(rows[0]));
    })
  );

  router.put(
    '/user/game-tab-entry',
    authenticateToken,
    validateBody(updateGameTabEntryBodySchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const { completed } = req.validated;
      await db.promise().query(
        'UPDATE users SET game_tab_entry_completed = ? WHERE id = ?',
        [completed ? 1 : 0, userId]
      );
      const [rows] = await db.promise().query(
        'SELECT id, login, firebase_uid, email, real_name, age, experience, preferred_role, roles, avatar_url, created_at, game_tab_entry_completed FROM users WHERE id = ?',
        [userId]
      );
      if (rows.length === 0) throw new NotFound('Пользователь не найден');
      await runProjection(() =>
        projectionServices.friendProjectionService.syncUserAndFriends(userId)
      );
      res.json(sanitizeUser(rows[0]));
    })
  );


  router.put(
    '/user/role',
    authenticateToken,
    validateBody(updateUserRoleBodySchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const { role, add } = req.validated;

      const [userRows] = await db.promise().query(
        'SELECT id, login, email, real_name, age, experience, preferred_role, roles, avatar_url, created_at, game_tab_entry_completed FROM users WHERE id = ?',
        [userId]
      );
      if (userRows.length === 0) throw new NotFound('Пользователь не найден');

      const user = userRows[0];

      let roles = getUserRoles(user).roles;
      if (roles.length === 0 && user.preferred_role) {
        roles = [String(user.preferred_role)];
      }

      if (add) {
        if (!roles.includes(role)) {
          roles.push(role);
        }
      } else {
        if (roles.length <= 1) {
          throw new ValidationError(
            'Нельзя убрать последнюю роль. У вас должна быть хотя бы одна роль.'
          );
        }
        roles = roles.filter((r) => r !== role);
      }

      const newPreferredRole = roles.includes(user.preferred_role)
        ? user.preferred_role
        : roles[0];

      const rolesJson = JSON.stringify(roles);
      await db.promise().query(
        'UPDATE users SET roles = ?, preferred_role = ? WHERE id = ?',
        [rolesJson, newPreferredRole, userId]
      );

      const [updatedRows] = await db.promise().query(
        'SELECT id, login, email, real_name, age, experience, preferred_role, roles, avatar_url, created_at, game_tab_entry_completed FROM users WHERE id = ?',
        [userId]
      );
      await runProjection(() =>
        projectionServices.friendProjectionService.syncUserAndFriends(userId)
      );
      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSessionsForUser(userId)
      );
      res.json(sanitizeUser(updatedRows[0]));
    })
  );


  router.put(
    '/user/profile',
    authenticateToken,
    validateBody(updateUserProfileBodySchema),
    asyncHandler(async (req, res) => {
      const userId = Number(req.user.userId);
      if (!Number.isFinite(userId) || userId <= 0) {
        throw new Forbidden('Недействительный токен');
      }
      const { username: usernameStr, email, realName, age, experience } = req.validated;
      const normalizedEmail = String(email).trim().toLowerCase();

      const [existingUsers] = await db.promise().query(
        'SELECT id FROM users WHERE login = ? AND id != ?',
        [usernameStr, userId]
      );

      if (existingUsers.length > 0) {
        throw new ValidationError('Этот логин уже занят');
      }

      const [emailTaken] = await db.promise().query(
        'SELECT id FROM users WHERE LOWER(TRIM(email)) = ? AND id != ?',
        [normalizedEmail, userId]
      );
      if (emailTaken.length > 0) {
        throw new ValidationError('Этот email уже зарегистрирован');
      }

      const updateFields = [];
      const updateValues = [];

      updateFields.push('login = ?');
      updateValues.push(usernameStr);
      updateFields.push('email = ?');
      updateValues.push(normalizedEmail);

      if (realName !== undefined) {
        let finalRealName = null;
        if (realName !== null && realName !== '') {
          const realNameStr = String(realName).trim();
          if (realNameStr.length > 0) {
            finalRealName = realNameStr;
          }
        }
        updateFields.push('real_name = ?');
        updateValues.push(finalRealName);
      }

      if (age !== undefined) {
        let finalAge = null;
        if (age !== null && age !== '') {
          finalAge = age;
        }
        updateFields.push('age = ?');
        updateValues.push(finalAge);
      }

      if (experience !== undefined) {
        const experienceStr =
          experience !== null && experience !== '' ? String(experience).trim() : null;
        updateFields.push('experience = ?');
        updateValues.push(experienceStr);
      }

      updateValues.push(userId);

      try {
        await db.promise().query(
          `UPDATE users SET ${updateFields.join(', ')} WHERE id = ?`,
          updateValues
        );
      } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
          throw new ValidationError('Этот логин или email уже занят');
        }
        if (err.code === 'ER_DATA_TOO_LONG' || err.code === 'WARN_DATA_TRUNCATED') {
          throw new ValidationError(
            'Одно из значений слишком длинное или не соответствует допустимым значениям'
          );
        }
        throw err;
      }

      const [rows] = await db.promise().query(
        'SELECT id, login, email, real_name, age, experience, preferred_role, roles, avatar_url, created_at, game_tab_entry_completed FROM users WHERE id = ?',
        [userId]
      );
      if (rows.length === 0) {
        throw new NotFound('Пользователь не найден');
      }

      const persistedEmail = String(rows[0].email ?? '')
        .trim()
        .toLowerCase();
      if (persistedEmail !== normalizedEmail) {
        throw new ValidationError(
          'Email не сохранился в базе. Проверьте, что в таблице users есть колонка email и что сервер обновлён до версии с поддержкой смены email в профиле.'
        );
      }

      await runProjection(() =>
        projectionServices.friendProjectionService.syncUserAndFriends(userId)
      );
      await runProjection(() =>
        projectionServices.sessionProjectionService.syncSessionsForUser(userId)
      );

      res.json(sanitizeUser(rows[0]));
    })
  );


  router.put(
    '/user/password',
    authenticateToken,
    validateBody(changePasswordBodySchema),
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const { oldPassword, newPassword } = req.validated;

      const [userRows] = await db.promise().query(
        'SELECT id, password_hash FROM users WHERE id = ?',
        [userId]
      );
      if (userRows.length === 0) throw new NotFound('Пользователь не найден');

      const user = userRows[0];

      const match = await bcrypt.compare(oldPassword, user.password_hash);
      if (!match) {
        throw new ValidationError('Неверный текущий пароль');
      }

      const sameAsCurrent = await bcrypt.compare(newPassword, user.password_hash);
      if (sameAsCurrent) {
        throw new ValidationError('Новый пароль должен отличаться от текущего');
      }

      const salt = await bcrypt.genSalt(10);
      const password_hash = await bcrypt.hash(newPassword, salt);

      await db.promise().query(
        'UPDATE users SET password_hash = ? WHERE id = ?',
        [password_hash, userId]
      );

      res.json({ message: 'Пароль успешно изменен' });
    })
  );

  router.get(
    '/auth/username-available',
    asyncHandler(async (req, res) => {
      const login = String(req.query.login ?? '').trim();
      if (!login) {
        throw new ValidationError('Укажите логин');
      }
      const [rows] = await db.promise().query('SELECT id FROM users WHERE login = ? LIMIT 1', [login]);
      return res.json({ available: rows.length === 0 });
    })
  );

  router.post(
    '/register',
    authLimiter,
    validateBody(registerBodySchema),
    asyncHandler(async (req, res) => {
      const { login, email, password, real_name, age, experience, preferred_role } =
        req.validated;
      const normalizedEmail = String(email).trim().toLowerCase();

      const [rows] = await db.promise().query('SELECT id FROM users WHERE login = ?', [login]);
      if (rows.length > 0) throw new ValidationError('Логин уже занят');
      const [emailRows] = await db
        .promise()
        .query('SELECT id FROM users WHERE LOWER(TRIM(email)) = ? LIMIT 1', [normalizedEmail]);
      if (emailRows.length > 0) throw new ValidationError('Email уже зарегистрирован');

      const salt = await bcrypt.genSalt(10);
      const password_hash = await bcrypt.hash(password, salt);
      const firebaseUid = `fu_${crypto.randomUUID().replace(/-/g, '')}`;

      const [result] = await db.promise().query(
        `INSERT INTO users (firebase_uid, login, email, password_hash, real_name, age, experience, preferred_role, game_tab_entry_completed)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, 0)`,
        [
          firebaseUid,
          login,
          normalizedEmail,
          password_hash,
          real_name || null,
          age ?? null,
          experience,
          preferred_role,
        ]
      );
      const createdUser = { id: result.insertId, login, real_name, preferred_role, email: normalizedEmail };
      const session = await issueSession(createdUser, req);

      await runProjection(() =>
        projectionServices.friendProjectionService.syncFriendListForUser(createdUser.id)
      );
      await runProjection(() =>
        projectionServices.notificationProjectionService.syncNotificationsForUser(createdUser.id)
      );
      await runProjection(() =>
        projectionServices.sessionProjectionService.syncUserSessionCards(createdUser.id)
      );
      await reconcileUserReadModels(createdUser.id);

      res.status(201).json({
        message: 'Пользователь зарегистрирован',
        userId: result.insertId,
        user: {
          id: createdUser.id,
          login: createdUser.login,
          real_name: createdUser.real_name,
          preferred_role: createdUser.preferred_role,
        },
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      });
    })
  );


  router.post(
    '/login',
    authLimiter,
    validateBody(loginBodySchema),
    asyncHandler(async (req, res) => {
      const { login, password } = req.validated;

      const [rows] = await db.promise().query(sqlUserByLoginForAuth, [login]);
      if (rows.length === 0) throw new ValidationError('Неверный логин или пароль');

      const user = rows[0];
      const match = await bcrypt.compare(password, user.password_hash);
      if (!match) throw new ValidationError('Неверный логин или пароль');
      const session = await issueSession(user, req);
      await reconcileUserReadModels(user.id);

      res.json({
        message: 'Успешный вход',
        user: {
          id: user.id,
          login: user.login,
          real_name: user.real_name,
          preferred_role: user.preferred_role,
        },
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      });
    })
  );

  const genericPasswordResetMessage =
    'Email подтвержден. Теперь можете задать новый пароль.';

  /**
   * Заглушка проверки email для восстановления: если email существует,
   * выдаётся одноразовый resetToken и клиент может показать форму нового пароля.
   */
  router.post(
    '/auth/forgot-password',
    authLimiter,
    validateBody(forgotPasswordBodySchema),
    asyncHandler(async (req, res) => {
      const email = String(req.validated.email).trim().toLowerCase();
      const [rows] = await db
        .promise()
        .query('SELECT id, login, email FROM users WHERE LOWER(TRIM(email)) = ? LIMIT 1', [email]);
      const payload = { message: 'Пользователь с таким email не найден', exists: false };

      if (rows.length === 0) {
        return res.json(payload);
      }

      const user = rows[0];
      const rawToken = generateCode(48);
      const tokenHash = hashRefreshToken(rawToken);
      const expiresAt = new Date(Date.now() + 60 * 60 * 1000);

      await db.promise().query('DELETE FROM password_reset_tokens WHERE user_id = ?', [user.id]);
      await db.promise().query(
        'INSERT INTO password_reset_tokens (user_id, token_hash, expires_at) VALUES (?, ?, ?)',
        [user.id, tokenHash, expiresAt]
      );
      payload.exists = true;
      payload.message = genericPasswordResetMessage;
      payload.resetToken = rawToken;
      return res.json(payload);
    })
  );

  /**
   * Установка нового пароля по одноразовому токену сброса.
   */
  router.post(
    '/auth/reset-password',
    authLimiter,
    validateBody(resetPasswordBodySchema),
    asyncHandler(async (req, res) => {
      const { token, newPassword } = req.validated;
      const tokenHash = hashRefreshToken(token);

      const [tokRows] = await db.promise().query(
        `SELECT id, user_id FROM password_reset_tokens
         WHERE token_hash = ? AND used_at IS NULL AND expires_at > NOW()`,
        [tokenHash]
      );

      if (tokRows.length === 0) {
        throw new ValidationError('Неверный или просроченный токен сброса');
      }

      const row = tokRows[0];
      const salt = await bcrypt.genSalt(10);
      const password_hash = await bcrypt.hash(newPassword, salt);

      await db.promise().query('UPDATE users SET password_hash = ? WHERE id = ?', [
        password_hash,
        row.user_id,
      ]);
      await db
        .promise()
        .query('UPDATE auth_sessions SET revoked_at = NOW() WHERE user_id = ? AND revoked_at IS NULL', [
          row.user_id,
        ]);
      await db.promise().query('DELETE FROM password_reset_tokens WHERE user_id = ?', [
        row.user_id,
      ]);

      res.json({ message: 'Пароль успешно обновлён' });
    })
  );


  router.post(
    '/refresh',
    refreshLimiter,
    requireRefreshTokenPresent,
    validateBody(refreshBodySchema),
    asyncHandler(async (req, res) => {
      const { refreshToken } = req.validated;

      let decoded;
      try {
        decoded = await verifyJwtAsync(refreshToken, process.env.JWT_REFRESH_SECRET);
      } catch {
        throw new Forbidden('Токен истёк');
      }

      const userId = decoded.userId;
      const sid = decoded.sid;
      if (!sid) throw new Forbidden('Недействительный токен');
      const refreshTokenHash = hashRefreshToken(refreshToken);

      const [sRows] = await db
        .promise()
        .query(
          'SELECT id, user_id, refresh_token_hash, revoked_at FROM auth_sessions WHERE id = ?',
          [sid]
        );
      if (sRows.length === 0) throw new Forbidden('Недействительный токен');
      const session = sRows[0];
      if (session.revoked_at) throw new Forbidden('Недействительный токен');
      if (Number(session.user_id) !== Number(userId)) {
        throw new Forbidden('Недействительный токен');
      }

      if (session.refresh_token_hash !== refreshTokenHash) {
        // Отзываем только эту сессию: параллельные refresh одного и того же токена
        // после ротации дают расхождение по хешу без компрометации всех устройств.
        await db
          .promise()
          .query('UPDATE auth_sessions SET revoked_at = NOW() WHERE id = ?', [sid]);
        throw new Forbidden('Недействительный токен');
      }

      await db
        .promise()
        .query(
          'UPDATE auth_sessions SET last_used_at = NOW(), user_agent = COALESCE(?, user_agent), ip = COALESCE(?, ip) WHERE id = ?',
          [req.headers['user-agent'] || null, req.ip || null, sid]
        );

      const [userRows] = await db.promise().query('SELECT login FROM users WHERE id = ?', [userId]);
      if (userRows.length === 0) throw new NotFound('Пользователь не найден');
      await reconcileUserReadModels(userId);

      const newAccessToken = jwt.sign(
        { userId, login: userRows[0].login, sid },
        process.env.JWT_ACCESS_SECRET,
        { expiresIn: '15m' }
      );

      const newRefreshToken = jwt.sign(
        { userId, sid, jti: generateTokenId() },
        process.env.JWT_REFRESH_SECRET,
        { expiresIn: '30d' }
      );

      const newRefreshTokenHash = hashRefreshToken(newRefreshToken);

      await db.promise().query(
        'UPDATE auth_sessions SET refresh_token_hash = ?, rotated_at = NOW() WHERE id = ?',
        [newRefreshTokenHash, sid]
      );

      res.json({ accessToken: newAccessToken, refreshToken: newRefreshToken });
    })
  );


  router.post('/logout', refreshLimiter, async (req, res) => {
    const { refreshToken } = req.body;
    if (refreshToken) {
      try {
        const decoded = await verifyJwtAsync(refreshToken, process.env.JWT_REFRESH_SECRET);
        const sid = decoded?.sid;
        const userId = decoded?.userId;
        if (sid && userId) {
          await db.promise().query(
            'UPDATE auth_sessions SET revoked_at = NOW() WHERE id = ? AND user_id = ?',
            [sid, userId]
          );
        }
      } catch (_) {}
    }
    res.json({ message: 'Успешный выход' });
  });


}

module.exports = { registerAuthUserRoutes };
