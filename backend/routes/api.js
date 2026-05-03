/**
 * Основной файл API для D&D Assistant приложения.
 * Регистрирует все маршруты и middleware для API.
 */
const express = require('express');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const rateLimit = require('express-rate-limit');

const { asyncHandler } = require('../middleware/async_handler');
const { apiErrorHandler } = require('../middleware/error_handler');
const {
  validateBody,
  validateParams,
  requireRefreshTokenPresent,
} = require('../middleware/validate');
const {
  HttpError,
  ValidationError,
  Forbidden,
  NotFound,
} = require('../middleware/http_errors');
const {
  registerBodySchema,
  loginBodySchema,
  refreshBodySchema,
  changePasswordBodySchema,
  forgotPasswordBodySchema,
  resetPasswordBodySchema,
  translateBodySchema,
  updateAvatarBodySchema,
  updateGameTabEntryBodySchema,
  updateUserRoleBodySchema,
  updateUserProfileBodySchema,
  friendRequestBodySchema,
  friendRequestCompositeIdParamSchema,
  numericUserIdParamSchema,
  sessionPathIdParamSchema,
  sessionParticipantPathParamSchema,
  createSessionBodySchema,
  updateSessionBodySchema,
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
  sessionParticipantCharacterBodySchema,
  numericCharacterIdParamSchema,
} = require('../schemas/joi_schemas');
const { registerHealthCheck } = require('./api_health');
const { registerFriendsRoutes } = require('./domain/friends_routes');
const { registerSessionListRoutes } = require('./domain/session_list_routes');
const { registerFirebaseRoutes } = require('./domain/firebase_routes');
const { registerSystemRoutes } = require('./domain/system_routes');
const { registerCharacterRoutes } = require('./domain/character_routes');
const { registerAuthUserRoutes } = require('./domain/auth_user_routes');
const { registerSessionActionRoutes } = require('./domain/session_action_routes');
const { createProjectionServices } = require('../services/projections/create_projection_services');
const { assertSessionMaster, assertSessionAccess } = require('./helpers/session_access');
const { joinSessionForUser } = require('./helpers/session_join');
const {
  SESSION_ROW_COLS,
  SESSION_LIST_SELECT_S,
  PARTICIPANT_ROW_COLS,
  PARTICIPANT_ROW_COLS_SP,
  CHARACTER_ROW_COLS,
} = require('./helpers/sql_fragments');

/**
 * Создает Express роутер с API эндпоинтами для D&D Assistant приложения
 * @param {object} db - Подключение к MySQL базе данных
 * @returns {express.Router} Express роутер с зарегистрированными маршрутами
 */
function createApiRouter(db) {
  const router = express.Router();
  const projectionServices = createProjectionServices({ db });

  const trustProxyEnabled =
    process.env.TRUST_PROXY === '1' || process.env.TRUST_PROXY === 'true';
  const rateLimitShared = {
    standardHeaders: true,
    legacyHeaders: false,
    validate: { trustProxy: trustProxyEnabled },
  };

  registerHealthCheck(router, db);

  const authLimiter = rateLimit({
    ...rateLimitShared,
    windowMs: 15 * 60 * 1000,
    max: 50,
    message: { error: 'Слишком много попыток. Попробуйте позже.' },
  });

  const translateLimiter = rateLimit({
    ...rateLimitShared,
    windowMs: 60 * 1000,
    max: 30,
    message: { error: 'Превышен лимит запросов. Попробуйте позже.' },
  });

  const refreshLimiter = rateLimit({
    ...rateLimitShared,
    windowMs: 5 * 60 * 1000,
    max: 60,
    message: { error: 'Слишком много запросов. Попробуйте позже.' },
  });

  const sqlUserByLoginForAuth =
    'SELECT id, login, email, password_hash, real_name, age, experience, preferred_role, roles, avatar_url, created_at, game_tab_entry_completed FROM users WHERE login = ?';

  /**
   * Возвращает безопасное представление пользователя (без password_hash и др. внутренних полей).
   * ВАЖНО: любые новые поля добавлять осознанно (whitelist).
   */
  const sanitizeUser = (row) => {
    if (!row) return null;
    return {
      id: row.id,
      login: row.login,
      firebase_uid: row.firebase_uid ?? null,
      email: row.email ?? null,
      real_name: row.real_name ?? null,
      age: row.age ?? null,
      experience: row.experience ?? null,
      preferred_role: row.preferred_role ?? null,
      roles: row.roles ?? null,
      avatar_url: row.avatar_url ?? null,
      created_at: row.created_at ?? null,
      game_tab_entry_completed:
        row.game_tab_entry_completed == null
          ? true
          : row.game_tab_entry_completed === 1 ||
            row.game_tab_entry_completed === true,
    };
  };

  /**
   * Генерирует случайный код заданной длины для приглашений в сессии
   * @param {number} len - Длина генерируемого кода (по умолчанию 10)
   * @returns {string} Случайный код в base64url формате
   */
  const generateCode = (len = 10) => crypto.randomBytes(16).toString('base64url').slice(0, len);

  const hashRefreshToken = (token) =>
    crypto.createHash('sha256').update(String(token)).digest('hex');

  const generateSessionId = () => {
    if (typeof crypto.randomUUID === 'function') return crypto.randomUUID();
    return crypto.randomBytes(16).toString('hex');
  };

  const generateTokenId = () => {
    if (typeof crypto.randomUUID === 'function') return crypto.randomUUID();
    return crypto.randomBytes(16).toString('hex');
  };

  const verifyJwtAsync = (token, secret) =>
    new Promise((resolve, reject) => {
      jwt.verify(token, secret, (err, decoded) => {
        if (err) reject(err);
        else resolve(decoded);
      });
    });

  /**
   * Middleware для аутентификации запросов по JWT токену
   * Проверяет наличие и валидность access токена в заголовке Authorization
   * Добавляет информацию о пользователе в req.user
   */
  const authenticateToken = (req, res, next) => {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];
    if (!token) return res.status(401).json({ error: 'Токен не предоставлен' });

    jwt.verify(token, process.env.JWT_ACCESS_SECRET, (err, user) => {
      if (err) return res.status(403).json({ error: 'Неверный токен' });
      req.user = user;
      // Фоновое обновление активности сессии для многопользовательского входа.
      // Для старых токенов без sid обновление просто пропускается.
      const sid = user?.sid;
      if (sid) {
        db.promise()
          .query('UPDATE auth_sessions SET last_used_at = NOW() WHERE id = ? AND revoked_at IS NULL', [
            sid,
          ])
          .catch(() => {});
      }
      next();
    });
  };

  /**
   * Нормализует роли пользователя из preferred_role и поля roles (JSON/string/array)
   * @param {object} userRow - строка из таблицы users (должна содержать preferred_role и roles)
   * @returns {{ roles: string[], hasMaster: boolean, hasPlayer: boolean }}
   */
  const getUserRoles = (userRow) => {
    const preferred = userRow?.preferred_role ? String(userRow.preferred_role) : '';
    let roles = [];

    try {
      const raw = userRow?.roles;
      if (raw !== null && raw !== undefined) {
        if (typeof raw === 'string') {
          const parsed = JSON.parse(raw);
          roles = Array.isArray(parsed) ? parsed : [parsed];
        } else if (Array.isArray(raw)) {
          roles = raw;
        } else if (typeof raw === 'object') {
          roles = Object.values(raw);
        }
      }
    } catch (_) {
      roles = [];
    }

    roles = roles.map(r => String(r)).filter(r => r === 'Мастер' || r === 'Игрок');
    if (roles.length === 0 && preferred) roles = [preferred];

    return {
      roles,
      hasMaster: roles.includes('Мастер') || preferred === 'Мастер',
      hasPlayer: roles.includes('Игрок') || preferred === 'Игрок',
    };
  };

  /**
   * Middleware для проверки прав мастера (Dungeon Master)
   * Проверяет, что текущий пользователь имеет роль 'Мастер' в массиве roles или в preferred_role
   * Должен использоваться после authenticateToken
   */
  const requireMaster = async (req, res, next) => {
    try {
      const [rows] = await db
        .promise()
        .query('SELECT preferred_role, roles FROM users WHERE id = ?', [req.user.userId]);
      if (rows.length === 0) return res.status(404).json({ error: 'Пользователь не найден' });

      const { hasMaster } = getUserRoles(rows[0]);
      if (!hasMaster) return res.status(403).json({ error: 'Доступ только для мастера' });
      next();
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  };

  /**
   * Проверяет, являются ли два пользователя друзьями (статус 'accepted')
   * @param {number} userId - ID первого пользователя
   * @param {number} otherId - ID второго пользователя
   * @returns {Promise<boolean>} true если пользователи друзья, false иначе
   */
  const isFriendOf = async (userId, otherId) => {
    const [rows] = await db.promise().query(
      `SELECT 1 FROM friends WHERE user_id = ? AND friend_id = ? AND status = 'accepted' LIMIT 1`,
      [userId, otherId]
    );
    return rows.length > 0;
  };

  registerFriendsRoutes(router, {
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
  });

  registerSessionListRoutes(router, {
    db,
    projectionServices,
    authenticateToken,
    getUserRoles,
  });

  registerFirebaseRoutes(router, {
    db,
    projectionServices,
    authenticateToken,
    asyncHandler,
    ValidationError,
  });
  registerSystemRoutes(router, {
    db,
    projectionServices,
    authenticateToken,
    asyncHandler,
    validateBody,
    translateBodySchema,
    translateLimiter,
  });


  registerAuthUserRoutes(router, {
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
  });

  registerSessionActionRoutes(router, {
    db,
    projectionServices,
    readModelPaths: projectionServices.readModelPaths,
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
  });

  registerCharacterRoutes(router, {
    db,
    projectionServices,
    authenticateToken,
    asyncHandler,
    validateParams,
    validateBody,
    numericCharacterIdParamSchema,
    sessionParticipantPathParamSchema,
    sessionParticipantCharacterBodySchema,
    CHARACTER_ROW_COLS,
    PARTICIPANT_ROW_COLS,
    NotFound,
    Forbidden,
    ValidationError,
  });

  router.use(apiErrorHandler);

  return router;
}

module.exports = { createApiRouter };
