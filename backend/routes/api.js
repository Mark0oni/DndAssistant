const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const axios = require('axios');

/**
 * Создает Express роутер с API эндпоинтами для D&D Assistant приложения
 * @param {object} db - Подключение к MySQL базе данных
 * @returns {express.Router} Express роутер с зарегистрированными маршрутами
 */
function createApiRouter(db) {
  const router = express.Router();

  /**
   * Генерирует случайный код заданной длины для приглашений в сессии
   * @param {number} len - Длина генерируемого кода (по умолчанию 10)
   * @returns {string} Случайный код в base64url формате
   */
  const generateCode = (len = 10) => crypto.randomBytes(16).toString('base64url').slice(0, len);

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

  /**
   * POST /api/translate
   * Переводит текст с английского на русский (или другой целевой язык) через Yandex Translate API
   * Не требует аутентификации
   * @param {string} text - Текст для перевода (обязательно)
   * @param {string} target - Целевой язык (по умолчанию 'ru')
   * @returns {object} { translatedText: string }
   */
  router.post('/translate', async (req, res) => {
    try {
      const { text, target = 'ru' } = req.body;

      if (!text || typeof text !== 'string' || text.trim().length === 0) {
        return res.status(400).json({ error: 'Текст для перевода обязателен' });
      }

      if (target !== 'ru') {
        return res.status(400).json({ error: 'Поддерживается только перевод на русский (ru)' });
      }

      const yandexApiKey = process.env.YANDEX_TRANSLATE_API_KEY;
      if (!yandexApiKey) {
        return res.status(500).json({ 
          error: 'Сервис перевода не настроен. Обратитесь к администратору.' 
        });
      }

      try {
        const response = await axios.post(
          'https://translate.api.cloud.yandex.net/translate/v2/translate',
          {
            texts: [text],
            targetLanguageCode: target,
            sourceLanguageCode: 'en',
          },
          {
            headers: {
              'Content-Type': 'application/json',
              'Authorization': `Api-Key ${yandexApiKey}`,
            },
            timeout: 10000,
          }
        );

        if (response.data && response.data.translations && response.data.translations.length > 0) {
          const translatedText = response.data.translations[0].text;
          return res.json({ translatedText });
        } else {
          throw new Error('Неожиданный формат ответа от Yandex Translate');
        }
      } catch (apiError) {
        if (apiError.response) {
          const status = apiError.response.status;
          const data = apiError.response.data;
          
          if (status === 401 || status === 403) {
            return res.status(500).json({ 
              error: 'Неверный API ключ Yandex Translate. Проверьте настройки.' 
            });
          }
          
          if (status === 429) {
            return res.status(429).json({ 
              error: 'Превышен лимит запросов к сервису перевода. Попробуйте позже.' 
            });
          }
          
          return res.status(500).json({ 
            error: 'Ошибка при обращении к сервису перевода' 
          });
        }
        
        return res.status(500).json({ 
          error: 'Ошибка при переводе текста. Попробуйте позже.' 
        });
      }
    } catch (err) {
      return res.status(500).json({ 
        error: 'Ошибка при переводе текста. Попробуйте позже.' 
      });
    }
  });

  /**
   * GET /api/user
   * Получает информацию о текущем аутентифицированном пользователе
   * @requires authenticateToken
   * @returns {object} Данные пользователя (id, login, real_name, age, experience, preferred_role)
   */
  router.get('/user', authenticateToken, async (req, res) => {
    try {
      const [rows] = await db.promise().query('SELECT * FROM users WHERE id = ?', [req.user.userId]);
      if (rows.length === 0) return res.status(404).json({ error: 'Пользователь не найден' });
      res.json(rows[0]);
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * PUT /api/user/avatar
   * Обновляет аватар пользователя
   * @requires authenticateToken
   * @param {string} avatarUrl - URL или base64 строка аватара (обязательно)
   * @returns {object} Обновленные данные пользователя
   */
  router.put('/user/avatar', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const { avatarUrl } = req.body;

      if (!avatarUrl || typeof avatarUrl !== 'string') {
        return res.status(400).json({ error: 'URL аватара обязателен' });
      }

      await db.promise().query(
        'UPDATE users SET avatar_url = ? WHERE id = ?',
        [avatarUrl, userId]
      );

      const [rows] = await db.promise().query('SELECT * FROM users WHERE id = ?', [userId]);
      if (rows.length === 0) return res.status(404).json({ error: 'Пользователь не найден' });
      
      res.json(rows[0]);
    } catch (err) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * PUT /api/user/role
   * Обновляет роль пользователя (добавляет или удаляет роль для поддержки мультироли)
   * @requires authenticateToken
   * @param {string} role - Роль для добавления/удаления: 'Мастер' или 'Игрок' (обязательно)
   * @param {boolean} add - Если true, добавляет роль, если false - удаляет (по умолчанию true)
   * @returns {object} Обновленные данные пользователя
   */
  router.put('/user/role', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const { role, add = true } = req.body;

      if (!role || (role !== 'Мастер' && role !== 'Игрок')) {
        return res.status(400).json({ error: 'Роль должна быть "Мастер" или "Игрок"' });
      }

      const [userRows] = await db.promise().query('SELECT * FROM users WHERE id = ?', [userId]);
      if (userRows.length === 0) return res.status(404).json({ error: 'Пользователь не найден' });

      const user = userRows[0];
      
      let roles = [];
      if (user.roles !== null && user.roles !== undefined) {
        try {
          if (typeof user.roles === 'string') {
            const parsed = JSON.parse(user.roles);
            roles = Array.isArray(parsed) ? parsed : [parsed];
          } else if (Array.isArray(user.roles)) {
            roles = user.roles;
          } else if (typeof user.roles === 'object') {
            roles = Object.values(user.roles);
          } else {
            roles = user.preferred_role ? [user.preferred_role] : [];
          }
        } catch (_) {
          roles = user.preferred_role ? [user.preferred_role] : [];
        }
      } else {
        roles = user.preferred_role ? [user.preferred_role] : [];
      }
      
      roles = roles.map(r => String(r)).filter(r => r === 'Мастер' || r === 'Игрок');

      if (add) {
        if (!roles.includes(role)) {
          roles.push(role);
        }
      } else {
        if (roles.length <= 1) {
          return res.status(400).json({ 
            error: 'Нельзя убрать последнюю роль. У вас должна быть хотя бы одна роль.' 
          });
        }
        roles = roles.filter(r => r !== role);
      }

      const newPreferredRole = roles.includes(user.preferred_role) 
        ? user.preferred_role 
        : roles[0];

      const rolesJson = JSON.stringify(roles);
      await db.promise().query(
        'UPDATE users SET roles = ?, preferred_role = ? WHERE id = ?',
        [rolesJson, newPreferredRole, userId]
      );

      const [updatedRows] = await db.promise().query('SELECT * FROM users WHERE id = ?', [userId]);
      res.json(updatedRows[0]);
    } catch (err) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * PUT /api/user/profile
   * Обновляет профиль пользователя
   * @requires authenticateToken
   * @param {string} username - Новый логин пользователя (обязательно)
   * @param {string} realName - Реальное имя пользователя (опционально)
   * @param {number} age - Возраст пользователя (опционально)
   * @param {string} experience - Опыт игры (опционально)
   * @returns {object} Обновленные данные пользователя
   */
  router.put('/user/profile', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const { username, realName, age, experience } = req.body;
      
      // Валидация username
      if (!username) {
        return res.status(400).json({ error: 'Имя пользователя обязательно' });
      }

      const usernameStr = String(username).trim();
      if (usernameStr.length === 0) {
        return res.status(400).json({ error: 'Имя пользователя не может быть пустым' });
      }
      if (usernameStr.length > 50) {
        return res.status(400).json({ error: 'Имя пользователя слишком длинное (максимум 50 символов)' });
      }

      // Проверяем, что новый логин не занят другим пользователем
      const [existingUsers] = await db.promise().query(
        'SELECT id FROM users WHERE login = ? AND id != ?',
        [usernameStr, userId]
      );

      if (existingUsers.length > 0) {
        return res.status(400).json({ error: 'Этот логин уже занят' });
      }

      // Подготавливаем данные для обновления
      const updateFields = [];
      const updateValues = [];

      updateFields.push('login = ?');
      updateValues.push(usernameStr);

      // realName всегда обрабатывается (даже если undefined, чтобы можно было очистить поле)
      // Если поле не передано (undefined), не обновляем его
      // Если передано null или пустая строка, устанавливаем null (очищаем поле)
      if (realName !== undefined) {
        let finalRealName = null;
        if (realName !== null && realName !== '') {
          const realNameStr = String(realName).trim();
          if (realNameStr.length > 0) {
            if (realNameStr.length > 100) {
              return res.status(400).json({ error: 'Реальное имя слишком длинное (максимум 100 символов)' });
            }
            finalRealName = realNameStr;
          }
        }
        // Если finalRealName остался null, это означает очистку поля
        updateFields.push('real_name = ?');
        updateValues.push(finalRealName);
      }

      // age всегда обрабатывается (даже если undefined, чтобы можно было очистить поле)
      // Если поле не передано (undefined), не обновляем его
      // Если передано null или пустая строка, устанавливаем null (очищаем поле)
      if (age !== undefined) {
        let finalAge = null;
        if (age !== null && age !== '') {
          const ageNum = Number(age);
          if (!isNaN(ageNum) && ageNum >= 1 && ageNum <= 150) {
            finalAge = ageNum;
          } else if (!isNaN(ageNum)) {
            return res.status(400).json({ error: 'Возраст должен быть числом от 1 до 150 или пустым' });
          }
        }
        // Если finalAge остался null, это означает очистку поля
        updateFields.push('age = ?');
        updateValues.push(finalAge);
      }

      if (experience !== undefined) {
        const experienceStr = experience !== null ? String(experience).trim() : null;
        if (experienceStr !== null && experienceStr.length > 50) {
          return res.status(400).json({ error: 'Опыт слишком длинный (максимум 50 символов)' });
        }
        updateFields.push('experience = ?');
        updateValues.push(experienceStr);
      }

      updateValues.push(userId);

      await db.promise().query(
        `UPDATE users SET ${updateFields.join(', ')} WHERE id = ?`,
        updateValues
      );

      const [rows] = await db.promise().query('SELECT * FROM users WHERE id = ?', [userId]);
      if (rows.length === 0) {
        return res.status(404).json({ error: 'Пользователь не найден' });
      }
      
      const updatedUser = rows[0];
      
      res.json(updatedUser);
    } catch (err) {
      if (err.code === 'ER_DUP_ENTRY') {
        return res.status(400).json({ error: 'Этот логин уже занят' });
      }
      if (err.code === 'ER_DATA_TOO_LONG' || err.code === 'WARN_DATA_TRUNCATED') {
        return res.status(400).json({ 
          error: 'Одно из значений слишком длинное или не соответствует допустимым значениям' 
        });
      }
      
      res.status(500).json({ 
        error: 'Ошибка сервера',
        ...(process.env.NODE_ENV === 'development' && { details: err.message })
      });
    }
  });

  /**
   * PUT /api/user/password
   * Изменяет пароль пользователя
   * @requires authenticateToken
   * @param {string} oldPassword - Текущий пароль пользователя (обязательно)
   * @param {string} newPassword - Новый пароль пользователя, минимум 6 символов (обязательно)
   * @returns {object} Сообщение об успешной смене пароля
   */
  router.put('/user/password', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const { oldPassword, newPassword } = req.body;

      if (!oldPassword || !newPassword) {
        return res.status(400).json({ error: 'Заполните все поля' });
      }

      if (newPassword.length < 6) {
        return res.status(400).json({ error: 'Новый пароль должен быть ≥6 символов' });
      }

      // Получаем текущего пользователя
      const [userRows] = await db.promise().query('SELECT * FROM users WHERE id = ?', [userId]);
      if (userRows.length === 0) return res.status(404).json({ error: 'Пользователь не найден' });

      const user = userRows[0];

      // Проверяем старый пароль
      const match = await bcrypt.compare(oldPassword, user.password_hash);
      if (!match) {
        return res.status(400).json({ error: 'Неверный текущий пароль' });
      }

      // Хешируем новый пароль
      const salt = await bcrypt.genSalt(10);
      const password_hash = await bcrypt.hash(newPassword, salt);

      // Обновляем пароль
      await db.promise().query(
        'UPDATE users SET password_hash = ? WHERE id = ?',
        [password_hash, userId]
      );

      res.json({ message: 'Пароль успешно изменен' });
    } catch (err) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/register
   * Регистрирует нового пользователя в системе
   * @param {string} login - Уникальный логин пользователя (обязательно)
   * @param {string} password - Пароль пользователя, минимум 6 символов (обязательно)
   * @param {string} real_name - Реальное имя пользователя (опционально)
   * @param {number} age - Возраст пользователя (опционально)
   * @param {string} experience - Уровень опыта игры (обязательно)
   * @param {string} preferred_role - Предпочитаемая роль: 'Игрок' или 'Мастер' (обязательно)
   * @returns {object} Сообщение об успешной регистрации и userId
   */
  router.post('/register', async (req, res) => {
    const { login, password, real_name, age, experience, preferred_role } = req.body;

    if (!login || !password || !experience || !preferred_role) {
      return res.status(400).json({ error: 'Заполните обязательные поля' });
    }

    if (password.length < 6) {
      return res.status(400).json({ error: 'Пароль должен быть ≥6 символов' });
    }

    try {
      const [rows] = await db.promise().query('SELECT * FROM users WHERE login = ?', [login]);
      if (rows.length > 0) return res.status(400).json({ error: 'Логин уже занят' });

      const salt = await bcrypt.genSalt(10);
      const password_hash = await bcrypt.hash(password, salt);

      const [result] = await db.promise().query(
        `INSERT INTO users (login, password_hash, real_name, age, experience, preferred_role)
         VALUES (?, ?, ?, ?, ?, ?)`,
        [login, password_hash, real_name || null, age || null, experience, preferred_role]
      );

      res.status(201).json({ message: 'Пользователь зарегистрирован', userId: result.insertId });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/login
   * Аутентифицирует пользователя и возвращает токены доступа
   * @param {string} login - Логин пользователя (обязательно)
   * @param {string} password - Пароль пользователя (обязательно)
   * @returns {object} accessToken, refreshToken и данные пользователя
   * @returns {string} accessToken - JWT токен для доступа к защищенным эндпоинтам (срок жизни 15 минут)
   * @returns {string} refreshToken - JWT токен для обновления access токена (срок жизни 30 дней)
   */
  router.post('/login', async (req, res) => {
    const { login, password } = req.body;

    if (!login || !password) return res.status(400).json({ error: 'Введите логин и пароль' });

    try {
      const [rows] = await db.promise().query('SELECT * FROM users WHERE login = ?', [login]);
      if (rows.length === 0) return res.status(400).json({ error: 'Неверный логин или пароль' });

      const user = rows[0];
      const match = await bcrypt.compare(password, user.password_hash);
      if (!match) return res.status(400).json({ error: 'Неверный логин или пароль' });

      const accessToken = jwt.sign(
        { userId: user.id, login: user.login },
        process.env.JWT_ACCESS_SECRET,
        { expiresIn: '15m' }
      );

      const refreshToken = jwt.sign(
        { userId: user.id },
        process.env.JWT_REFRESH_SECRET,
        { expiresIn: '30d' }
      );

      await db.promise().query(
        'INSERT INTO refresh_tokens (user_id, token) VALUES (?, ?) ON DUPLICATE KEY UPDATE token = ?',
        [user.id, refreshToken, refreshToken]
      );

      res.json({
        message: 'Успешный вход',
        user: {
          id: user.id,
          login: user.login,
          real_name: user.real_name,
          preferred_role: user.preferred_role,
        },
        accessToken,
        refreshToken
      });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/refresh
   * Обновляет access токен используя refresh токен
   * @param {string} refreshToken - Refresh токен для обновления доступа (обязательно)
   * @returns {object} Новый accessToken
   */
  router.post('/refresh', async (req, res) => {
    const { refreshToken } = req.body;
    if (!refreshToken) return res.status(401).json({ error: 'Токен не предоставлен' });

    try {
      const [rows] = await db.promise().query('SELECT * FROM refresh_tokens WHERE token = ?', [refreshToken]);
      if (rows.length === 0) return res.status(403).json({ error: 'Недействительный токен' });

      jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET, async (err, decoded) => {
        if (err) return res.status(403).json({ error: 'Токен истёк' });

        const userId = decoded.userId;
        const [userRows] = await db.promise().query('SELECT login FROM users WHERE id = ?', [userId]);
        if (userRows.length === 0) return res.status(404).json({ error: 'Пользователь не найден' });

        const newAccessToken = jwt.sign(
          { userId, login: userRows[0].login },
          process.env.JWT_ACCESS_SECRET,
          { expiresIn: '15m' }
        );

        res.json({ accessToken: newAccessToken });
      });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/logout
   * Выполняет выход пользователя из системы
   * Удаляет refresh токен из базы данных
   * @param {string} refreshToken - Refresh токен для удаления (опционально)
   * @returns {object} Сообщение об успешном выходе
   */
  router.post('/logout', async (req, res) => {
    const { refreshToken } = req.body;
    if (refreshToken) {
      await db.promise().query('DELETE FROM refresh_tokens WHERE token = ?', [refreshToken]);
    }
    res.json({ message: 'Успешный выход' });
  });

  /**
   * GET /api/friends
   * Получает список друзей текущего пользователя (только со статусом 'accepted')
   * @requires authenticateToken
   * @returns {object} Массив друзей в поле data, каждый элемент содержит id и username
   */
  router.get('/friends', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const [rows] = await db.promise().query(
        `
        SELECT u.id, u.login AS username, u.preferred_role AS role, u.experience, u.avatar_url,
               u.real_name, u.age, u.created_at, u.roles
        FROM friends f
        JOIN users u ON u.id = f.friend_id
        WHERE f.user_id = ? AND f.status = 'accepted'
        ORDER BY u.login ASC
        `,
        [userId]
      );
      res.json({ data: rows });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * GET /api/friends/requests/incoming
   * Получает список входящих заявок в друзья для текущего пользователя
   * Включает заявки со статусами: pending, accepted, declined
   * @requires authenticateToken
   * @returns {object} Массив входящих заявок в поле data
   * @returns {number} data[].id - ID заявки
   * @returns {number} data[].requested_by_id - ID пользователя, отправившего заявку
   * @returns {string} data[].username - Логин пользователя, отправившего заявку
   * @returns {string} data[].status - Статус заявки (pending/accepted/declined)
   */
  router.get('/friends/requests/incoming', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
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

  /**
   * GET /api/friends/requests/outgoing
   * Получает список исходящих заявок в друзья от текущего пользователя
   * Включает заявки со статусами: pending, accepted, declined
   * @requires authenticateToken
   * @returns {object} Массив исходящих заявок в поле data
   * @returns {number} data[].id - ID заявки
   * @returns {number} data[].requested_to_id - ID пользователя, которому отправлена заявка
   * @returns {string} data[].username - Логин пользователя, которому отправлена заявка
   * @returns {string} data[].status - Статус заявки (pending/accepted/declined)
   */
  router.get('/friends/requests/outgoing', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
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

  /**
   * POST /api/friends/requests
   * Отправляет заявку в друзья пользователю по логину
   * @requires authenticateToken
   * @param {string} username - Логин пользователя, которому отправляется заявка (обязательно)
   * @returns {object} Сообщение об успешной отправке заявки
   * @throws {400} Если логин не указан, пользователь пытается добавить самого себя, пользователь уже в друзьях, или заявка уже отправлена
   * @throws {404} Если пользователь с указанным логином не найден
   */
  router.post('/friends/requests', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const { username } = req.body;

      if (!username || username.trim() === '') {
        return res.status(400).json({ error: 'Логин обязателен' });
      }

      // Находим пользователя по логину
      const [userRows] = await db.promise().query(
        'SELECT id FROM users WHERE login = ?',
        [username.trim()]
      );

      if (userRows.length === 0) {
        return res.status(404).json({ error: 'Пользователь не найден' });
      }

      const friendId = userRows[0].id;

      if (friendId === userId) {
        return res.status(400).json({ error: 'Нельзя добавить самого себя в друзья' });
      }

      // Проверяем, не существует ли уже заявка или дружба
      const [existingRows] = await db.promise().query(
        'SELECT * FROM friends WHERE user_id = ? AND friend_id = ?',
        [userId, friendId]
      );

      if (existingRows.length > 0) {
        const existing = existingRows[0];
        if (existing.status === 'accepted') {
          return res.status(400).json({ error: 'Пользователь уже в друзьях' });
        }
        if (existing.status === 'pending') {
          return res.status(400).json({ error: 'Заявка уже отправлена' });
        }
      }

      // Создаем или обновляем заявку
      await db.promise().query(
        `
        INSERT INTO friends (user_id, friend_id, status, created_at)
        VALUES (?, ?, 'pending', NOW())
        ON DUPLICATE KEY UPDATE status = 'pending', created_at = NOW()
        `,
        [userId, friendId]
      );

      res.json({ message: 'Заявка отправлена' });
    } catch (err) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/friends/requests/:id/accept
   * Принимает входящую заявку в друзья
   * Обновляет статус заявки на 'accepted' и создает обратную запись о дружбе
   * @requires authenticateToken
   * @param {number} id - ID заявки в друзья (в URL параметре)
   * @returns {object} Сообщение об успешном принятии заявки
   * @throws {404} Если заявка не найдена или адресована не текущему пользователю
   */
  router.post('/friends/requests/:id/accept', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const idParam = req.params.id; // Формат: "user_id_friend_id"
      
      // Парсим составной id
      const parts = idParam.split('_');
      if (parts.length !== 2) {
        return res.status(400).json({ error: 'Неверный формат ID заявки' });
      }
      const requesterId = Number(parts[0]);
      const friendId = Number(parts[1]);

      // Проверяем, что заявка существует и адресована текущему пользователю
      const [requestRows] = await db.promise().query(
        'SELECT * FROM friends WHERE user_id = ? AND friend_id = ? AND status = ?',
        [requesterId, userId, 'pending']
      );

      if (requestRows.length === 0) {
        return res.status(404).json({ error: 'Заявка не найдена' });
      }

      // Принимаем заявку (обновляем статус)
      await db.promise().query(
        'UPDATE friends SET status = ? WHERE user_id = ? AND friend_id = ?',
        ['accepted', requesterId, userId]
      );

      // Создаем обратную запись о дружбе
      await db.promise().query(
        `
        INSERT INTO friends (user_id, friend_id, status, created_at)
        VALUES (?, ?, 'accepted', NOW())
        ON DUPLICATE KEY UPDATE status = 'accepted'
        `,
        [userId, requesterId]
      );

      res.json({ message: 'Заявка принята' });
    } catch (err) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/friends/requests/:id/decline
   * Отклоняет входящую заявку в друзья
   * Обновляет статус заявки на 'declined'
   * @requires authenticateToken
   * @param {number} id - ID заявки в друзья (в URL параметре)
   * @returns {object} Сообщение об успешном отклонении заявки
   * @throws {404} Если заявка не найдена или адресована не текущему пользователю
   */
  router.post('/friends/requests/:id/decline', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const idParam = req.params.id; // Формат: "user_id_friend_id"
      
      // Парсим составной id
      const parts = idParam.split('_');
      if (parts.length !== 2) {
        return res.status(400).json({ error: 'Неверный формат ID заявки' });
      }
      const requesterId = Number(parts[0]);
      const friendId = Number(parts[1]);

      // Проверяем, что заявка существует и адресована текущему пользователю
      const [requestRows] = await db.promise().query(
        'SELECT * FROM friends WHERE user_id = ? AND friend_id = ? AND status = ?',
        [requesterId, userId, 'pending']
      );

      if (requestRows.length === 0) {
        return res.status(404).json({ error: 'Заявка не найдена' });
      }

      // Отклоняем заявку
      await db.promise().query(
        'UPDATE friends SET status = ? WHERE user_id = ? AND friend_id = ?',
        ['declined', requesterId, userId]
      );

      res.json({ message: 'Заявка отклонена' });
    } catch (err) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * DELETE /api/friends/requests/:id
   * Удаляет заявку в друзья (можно отменить как входящую, так и исходящую заявку)
   * @requires authenticateToken
   * @param {string} id - ID заявки в формате "user_id_friend_id"
   * @returns {object} Сообщение об успешном удалении заявки
   * @throws {400} Если формат ID неверный
   * @throws {404} Если заявка не найдена или пользователь не является участником заявки
   */
  router.delete('/friends/requests/:id', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const idParam = req.params.id;
      
      const parts = idParam.split('_');
      if (parts.length !== 2) {
        return res.status(400).json({ error: 'Неверный формат ID заявки' });
      }
      const requesterId = Number(parts[0]);
      const friendId = Number(parts[1]);

      if (userId !== requesterId && userId !== friendId) {
        return res.status(403).json({ error: 'Нет доступа к этой заявке' });
      }

      const [requestRows] = await db.promise().query(
        'SELECT * FROM friends WHERE user_id = ? AND friend_id = ?',
        [requesterId, friendId]
      );

      if (requestRows.length === 0) {
        return res.status(404).json({ error: 'Заявка не найдена' });
      }

      await db.promise().query(
        'DELETE FROM friends WHERE user_id = ? AND friend_id = ?',
        [requesterId, friendId]
      );

      res.json({ message: 'Заявка отменена' });
    } catch (err) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * DELETE /api/friends/:id
   * Удаляет друга из списка друзей
   * @requires authenticateToken
   * @param {string} id - ID друга (число) для удаления
   * @returns {object} Сообщение об успешном удалении
   * @throws {400} Если ID не указан или пользователь пытается удалить самого себя
   * @throws {404} Если друг не найден в списке друзей
   */
  router.delete('/friends/:id', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const friendId = parseInt(req.params.id, 10);

      if (isNaN(friendId)) {
        return res.status(400).json({ error: 'Неверный ID друга' });
      }

      if (friendId === userId) {
        return res.status(400).json({ error: 'Нельзя удалить самого себя' });
      }

      const [friendRows] = await db.promise().query(
        'SELECT * FROM friends WHERE user_id = ? AND friend_id = ? AND status = ?',
        [userId, friendId, 'accepted']
      );

      if (friendRows.length === 0) {
        return res.status(404).json({ error: 'Друг не найден в списке друзей' });
      }

      await db.promise().query(
        'DELETE FROM friends WHERE (user_id = ? AND friend_id = ?) OR (user_id = ? AND friend_id = ?)',
        [userId, friendId, friendId, userId]
      );

      res.json({ message: 'Друг удален из списка друзей' });
    } catch (err) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * GET /api/sessions
   * Получает список сессий текущего пользователя
   * Для мастера возвращает все сессии, где он является мастером
   * Для игрока возвращает все сессии, в которых он участвует
   * @requires authenticateToken
   * @returns {object} Массив сессий в поле data, каждая сессия содержит информацию о количестве участников
   */
  router.get('/sessions', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;

      const [meRows] = await db
        .promise()
        .query('SELECT preferred_role, roles FROM users WHERE id = ?', [userId]);
      if (meRows.length === 0) return res.status(404).json({ error: 'Пользователь не найден' });

      const { hasMaster: hasMasterRole, hasPlayer: hasPlayerRole } = getUserRoles(meRows[0]);

      const masterQuery = `
        SELECT s.*,
               (SELECT COUNT(*) FROM session_participants sp WHERE sp.session_id = s.id) AS participants_count
        FROM sessions s
        WHERE s.master_id = ?
      `;

      const playerQuery = `
        SELECT s.*,
               (SELECT COUNT(*) FROM session_participants sp2 WHERE sp2.session_id = s.id) AS participants_count
        FROM sessions s
        WHERE s.id IN (
          -- Сессии, в которых игрок уже участвует
          SELECT session_id FROM session_participants WHERE user_id = ?
          UNION
          -- Сессии, в которые игрок приглашен (pending или accepted)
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
        params.push(userId, userId, userId);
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
        params.push(userId, userId);
      }

      const [rows] = await db.promise().query(sql, params);
      res.json({ data: rows });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * GET /api/sessions/available
   * Получает список доступных сессий для игрока
   * Доступны сессии с allow_join_by_code = 1 или сессии мастера-друга
   * Для мастера возвращает пустой массив
   * @requires authenticateToken
   * @returns {object} Массив доступных сессий в поле data
   */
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
        SELECT s.*,
               (SELECT COUNT(*) FROM session_participants sp2 WHERE sp2.session_id = s.id) AS participants_count
        FROM sessions s
        WHERE
          s.master_id != ?
          -- Не показываем сессии, где пользователь уже участник
          AND NOT EXISTS (
            SELECT 1 FROM session_participants sp
            WHERE sp.session_id = s.id AND sp.user_id = ?
          )
          -- Не показываем сессии, где у пользователя уже есть/было приглашение
          -- (pending/accepted/declined), чтобы после "покинуть" сессия не оставалась в списке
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

  /**
   * GET /api/sessions/invites
   * Получает список приглашений в сессии для текущего пользователя
   * Возвращает только приглашения со статусом 'pending'
   * @requires authenticateToken
   * @returns {object} Массив приглашений в поле data
   * @returns {number} data[].session_id - ID сессии
   * @returns {string} data[].session_name - Название сессии
   * @returns {string} data[].from - Логин пользователя, отправившего приглашение
   * @returns {string} data[].status - Статус приглашения
   */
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

      const data = rows.map(r => ({
        session_id: r.session_id,
        session_name: r.session_name,
        from: r.from_user,
        status: r.status,
        created_at: r.created_at
      }));

      res.json({ data });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/sessions
   * Создает новую игровую сессию (только для мастера)
   * @requires authenticateToken, requireMaster
   * @param {string} name - Название сессии (обязательно)
   * @param {string} description - Описание сессии (опционально)
   * @param {boolean} allowJoinByCode - Разрешить вход по коду приглашения (опционально)
   * @returns {object} Созданная сессия с информацией о количестве участников
   * @throws {400} Если название не указано
   */
  router.post('/sessions', authenticateToken, requireMaster, async (req, res) => {
    try {
      const masterId = req.user.userId;
      const { name, description, allowJoinByCode } = req.body;

      if (!name || String(name).trim().length === 0) {
        return res.status(400).json({ error: 'Введите название' });
      }

      const inviteCode = allowJoinByCode ? generateCode(10) : null;

      const [result] = await db.promise().query(
        `
        INSERT INTO sessions (name, description, master_id, invite_code, allow_join_by_code, is_active, created_at)
        VALUES (?, ?, ?, ?, ?, 1, NOW())
        `,
        [String(name).trim(), (description ?? '').toString(), masterId, inviteCode, allowJoinByCode ? 1 : 0]
      );

      const sessionId = result.insertId;

      const [sessionRows] = await db.promise().query(
        `
        SELECT s.*,
               (SELECT COUNT(*) FROM session_participants sp WHERE sp.session_id = s.id) AS participants_count
        FROM sessions s WHERE s.id = ?
        `,
        [sessionId]
      );

      res.status(201).json(sessionRows[0]);
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * PUT /api/sessions/:id
   * Обновляет информацию об игровой сессии (только для мастера, создавшего сессию)
   * @requires authenticateToken, requireMaster
   * @param {number} id - ID сессии (в URL параметре)
   * @param {string} name - Новое название сессии (опционально)
   * @param {string} description - Новое описание сессии (опционально)
   * @param {boolean} allowJoinByCode - Новое значение разрешения входа по коду (опционально)
   * @returns {object} Обновленная сессия с информацией о количестве участников
   * @throws {403} Если текущий пользователь не является мастером сессии
   * @throws {404} Если сессия не найдена
   */
  router.put('/sessions/:id', authenticateToken, requireMaster, async (req, res) => {
    try {
      const masterId = req.user.userId;
      const sessionId = Number(req.params.id);
      const { name, description, allowJoinByCode } = req.body;

      const [rows] = await db.promise().query('SELECT * FROM sessions WHERE id = ?', [sessionId]);
      if (rows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });
      if (rows[0].master_id !== masterId) return res.status(403).json({ error: 'Только владелец может изменять' });

      let inviteCode = rows[0].invite_code;
      const prevAllow = rows[0].allow_join_by_code === 1;
      const nextAllow = !!allowJoinByCode;

      if (!prevAllow && nextAllow && (!inviteCode || inviteCode.length === 0)) inviteCode = generateCode(10);
      if (prevAllow && !nextAllow) inviteCode = null;

      await db.promise().query(
        `
        UPDATE sessions
        SET name = ?, description = ?, allow_join_by_code = ?, invite_code = ?
        WHERE id = ?
        `,
        [
          (name ?? rows[0].name).toString(),
          (description ?? rows[0].description ?? '').toString(),
          nextAllow ? 1 : 0,
          inviteCode,
          sessionId
        ]
      );

      const [updatedRows] = await db.promise().query(
        `
        SELECT s.*,
               (SELECT COUNT(*) FROM session_participants sp WHERE sp.session_id = s.id) AS participants_count
        FROM sessions s WHERE s.id = ?
        `,
        [sessionId]
      );

      res.json(updatedRows[0]);
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * DELETE /api/sessions/:id
   * Удаляет игровую сессию и все связанные данные (только для мастера, создавшего сессию)
   * Удаляет приглашения, участников и саму сессию
   * @requires authenticateToken, requireMaster
   * @param {number} id - ID сессии (в URL параметре)
   * @returns {object} Сообщение об успешном удалении сессии
   * @throws {403} Если текущий пользователь не является мастером сессии
   * @throws {404} Если сессия не найдена
   */
  router.delete('/sessions/:id', authenticateToken, requireMaster, async (req, res) => {
    try {
      const masterId = req.user.userId;
      const sessionId = Number(req.params.id);

      const [rows] = await db.promise().query('SELECT * FROM sessions WHERE id = ?', [sessionId]);
      if (rows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });
      if (rows[0].master_id !== masterId) return res.status(403).json({ error: 'Только владелец может удалять' });

      await db.promise().query('DELETE FROM session_invites WHERE session_id = ?', [sessionId]);
      await db.promise().query('DELETE FROM session_participants WHERE session_id = ?', [sessionId]);
      await db.promise().query('DELETE FROM sessions WHERE id = ?', [sessionId]);

      res.json({ message: 'Сессия удалена' });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/sessions/:id/invite
   * Отправляет приглашение другу в игровую сессию (только для мастера)
   * Можно приглашать только друзей со статусом 'accepted'
   * @requires authenticateToken, requireMaster
   * @param {number} id - ID сессии (в URL параметре)
   * @param {number} friendId - ID друга для приглашения (обязательно)
   * @returns {object} Сообщение об успешной отправке приглашения
   * @throws {400} Если friendId не указан
   * @throws {403} Если пользователь не является другом мастера или не является мастером сессии
   * @throws {404} Если сессия не найдена
   */
  router.post('/sessions/:id/invite', authenticateToken, requireMaster, async (req, res) => {
    try {
      const masterId = req.user.userId;
      const sessionId = Number(req.params.id);
      const friendId = Number(req.body.friendId);

      if (!friendId) return res.status(400).json({ error: 'friendId обязателен' });

      const [sRows] = await db.promise().query('SELECT * FROM sessions WHERE id = ?', [sessionId]);
      if (sRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });
      if (sRows[0].master_id !== masterId) return res.status(403).json({ error: 'Только владелец может приглашать' });

      const okFriend = await isFriendOf(masterId, friendId);
      if (!okFriend) return res.status(403).json({ error: 'Можно приглашать только друзей' });

      await db.promise().query(
        `
        INSERT INTO session_invites (session_id, user_id, invited_by, status, created_at)
        VALUES (?, ?, ?, 'pending', NOW())
        ON DUPLICATE KEY UPDATE status = 'pending'
        `,
        [sessionId, friendId, masterId]
      );

      res.json({ message: 'Приглашение отправлено' });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/sessions/join
   * Присоединяет текущего пользователя к сессии по коду приглашения
   * Доступ разрешен если: сессия разрешает вход по коду, есть активное приглашение, или пользователь друг мастера
   * @requires authenticateToken
   * @param {string} inviteCode - Код приглашения в сессию (обязательно)
   * @returns {object} Сообщение об успешном присоединении к сессии
   * @throws {400} Если inviteCode не указан
   * @throws {403} Если нет доступа к сессии
   * @throws {404} Если сессия не найдена
   */
  router.post('/sessions/join', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const inviteCode = String(req.body.inviteCode ?? '').trim();

      if (!inviteCode) return res.status(400).json({ error: 'inviteCode обязателен' });

      const [sRows] = await db.promise().query('SELECT * FROM sessions WHERE invite_code = ?', [inviteCode]);
      if (sRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });

      const session = sRows[0];

      // Запрещаем пользователю присоединяться к своей же сессии
      // (даже если у него мультироль "Мастер + Игрок").
      if (session.master_id === userId) {
        return res.status(403).json({ error: 'Нельзя присоединиться к своей сессии' });
      }

      let allowed = false;

      if (session.allow_join_by_code === 1) allowed = true;

      if (!allowed) {
        const [invRows] = await db.promise().query(
          `SELECT 1 FROM session_invites WHERE session_id = ? AND user_id = ? AND status IN ('pending','accepted') LIMIT 1`,
          [session.id, userId]
        );
        if (invRows.length > 0) allowed = true;
      }

      if (!allowed) {
        allowed = await isFriendOf(session.master_id, userId);
      }

      if (!allowed) return res.status(403).json({ error: 'Нет доступа к сессии' });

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

      res.json({ message: 'Вы присоединились к сессии' });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/sessions/:id/join
   * Присоединяет текущего пользователя к сессии по ID
   * Доступ разрешен если: сессия разрешает вход по коду, есть активное приглашение, или пользователь друг мастера
   * @requires authenticateToken
   * @param {number} id - ID сессии (в URL параметре)
   * @returns {object} Сообщение об успешном присоединении к сессии
   * @throws {403} Если нет доступа к сессии
   * @throws {404} Если сессия не найдена
   */
  router.post('/sessions/:id/join', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const sessionId = Number(req.params.id);

      const [sRows] = await db.promise().query('SELECT * FROM sessions WHERE id = ?', [sessionId]);
      if (sRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });

      const session = sRows[0];

      // Запрещаем пользователю присоединяться к своей же сессии
      // (даже если у него мультироль "Мастер + Игрок").
      if (session.master_id === userId) {
        return res.status(403).json({ error: 'Нельзя присоединиться к своей сессии' });
      }

      let allowed = false;

      if (session.allow_join_by_code === 1) allowed = true;

      if (!allowed) {
        const [invRows] = await db.promise().query(
          `SELECT 1 FROM session_invites WHERE session_id = ? AND user_id = ? AND status IN ('pending','accepted') LIMIT 1`,
          [sessionId, userId]
        );
        if (invRows.length > 0) allowed = true;
      }

      if (!allowed) {
        allowed = await isFriendOf(session.master_id, userId);
      }

      if (!allowed) return res.status(403).json({ error: 'Нет доступа к сессии' });

      await db.promise().query(
        `
        INSERT INTO session_participants (session_id, user_id, role, created_at)
        VALUES (?, ?, 'player', NOW())
        ON DUPLICATE KEY UPDATE role = 'player'
        `,
        [sessionId, userId]
      );

      await db.promise().query(
        `UPDATE session_invites SET status = 'accepted' WHERE session_id = ? AND user_id = ?`,
        [sessionId, userId]
      );

      res.json({ message: 'Вы присоединились к сессии' });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/sessions/:id/invites/accept
   * Принимает приглашение в игровую сессию
   * Обновляет статус приглашения на 'accepted' и добавляет пользователя в участники
   * @requires authenticateToken
   * @param {number} id - ID сессии (в URL параметре)
   * @returns {object} Сообщение об успешном принятии приглашения
   * @throws {404} Если приглашение не найдено или не в статусе 'pending'
   */
  router.post('/sessions/:id/invites/accept', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const sessionId = Number(req.params.id);

      // Подстраховка: пользователь не может "присоединиться" к собственной сессии.
      const [sRows] = await db.promise().query('SELECT master_id FROM sessions WHERE id = ?', [sessionId]);
      if (sRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });
      if (sRows[0].master_id === userId) {
        return res.status(403).json({ error: 'Нельзя присоединиться к своей сессии' });
      }

      const [invRows] = await db.promise().query(
        `SELECT * FROM session_invites WHERE session_id = ? AND user_id = ? AND status = 'pending'`,
        [sessionId, userId]
      );
      if (invRows.length === 0) return res.status(404).json({ error: 'Приглашение не найдено' });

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
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * DELETE /api/sessions/:id/leave
   * Покидает игровую сессию (удаляет пользователя из участников)
   * Мастер не может покинуть сессию таким образом - он должен удалить сессию
   * @requires authenticateToken
   * @param {number} id - ID сессии (в URL параметре)
   * @returns {object} Сообщение об успешном выходе из сессии
   * @throws {403} Если пользователь является мастером сессии
   * @throws {404} Если сессия не найдена или пользователь не является участником
   */
  router.delete('/sessions/:id/leave', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const sessionId = Number(req.params.id);

      const [sRows] = await db.promise().query('SELECT * FROM sessions WHERE id = ?', [sessionId]);
      if (sRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });

      const session = sRows[0];
      if (session.master_id === userId) {
        return res.status(403).json({ error: 'Мастер не может покинуть сессию. Используйте удаление сессии.' });
      }

      const [partRows] = await db.promise().query(
        'SELECT * FROM session_participants WHERE session_id = ? AND user_id = ?',
        [sessionId, userId]
      );

      // Если пользователь участник — удаляем из участников.
      if (partRows.length > 0) {
        await db.promise().query(
          'DELETE FROM session_participants WHERE session_id = ? AND user_id = ?',
          [sessionId, userId]
        );
      }

      // Если у пользователя было приглашение (pending/accepted) — помечаем как declined.
      // Это позволяет "покинуть" сессию даже если приглашение еще не было принято.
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
        return res.status(404).json({ error: 'Вы не являетесь участником этой сессии' });
      }

      res.json({ message: 'Вы покинули сессию' });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/sessions/:id/invites/decline
   * Отклоняет приглашение в игровую сессию
   * Обновляет статус приглашения на 'declined'
   * @requires authenticateToken
   * @param {number} id - ID сессии (в URL параметре)
   * @returns {object} Сообщение об успешном отклонении приглашения
   * @throws {404} Если приглашение не найдено или не в статусе 'pending'
   */
  router.post('/sessions/:id/invites/decline', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const sessionId = Number(req.params.id);

      const [invRows] = await db.promise().query(
        `SELECT * FROM session_invites WHERE session_id = ? AND user_id = ? AND status = 'pending'`,
        [sessionId, userId]
      );
      if (invRows.length === 0) return res.status(404).json({ error: 'Приглашение не найдено' });

      await db.promise().query(
        `UPDATE session_invites SET status = 'declined' WHERE session_id = ? AND user_id = ?`,
        [sessionId, userId]
      );

      res.json({ message: 'Приглашение отклонено' });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * GET /api/sessions/:id/participants
   * Получает список участников сессии
   * @requires authenticateToken
   * @param {number} id - ID сессии
   * @returns {object} Массив участников в поле data
   */
  router.get('/sessions/:id/participants', authenticateToken, async (req, res) => {
    try {
      const sessionId = Number(req.params.id);
      const userId = req.user.userId;

      // Проверка доступа
      const [sessionRows] = await db.promise().query('SELECT master_id, allow_join_by_code FROM sessions WHERE id = ?', [sessionId]);
      if (sessionRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });

      const session = sessionRows[0];
      const isMaster = session.master_id === userId;
      
      // Проверяем, есть ли игрок в участниках
      const [participantRows] = await db.promise().query(
        `SELECT 1 FROM session_participants WHERE session_id = ? AND user_id = ?`,
        [sessionId, userId]
      );
      
      // Если игрок не мастер и не в участниках, проверяем приглашения
      if (!isMaster && participantRows.length === 0) {
        let hasAccess = false;
        
        // Проверяем приглашения
        const [inviteRows] = await db.promise().query(
          `SELECT 1 FROM session_invites WHERE session_id = ? AND user_id = ? AND status IN ('pending', 'accepted') LIMIT 1`,
          [sessionId, userId]
        );
        
        if (inviteRows.length > 0) {
          hasAccess = true;
          await db.promise().query(
            `
            INSERT INTO session_participants (session_id, user_id, role, created_at)
            VALUES (?, ?, 'player', NOW())
            ON DUPLICATE KEY UPDATE role = 'player'
            `,
            [sessionId, userId]
          );
          // Обновляем статус приглашения на accepted
          await db.promise().query(
            `UPDATE session_invites SET status = 'accepted' WHERE session_id = ? AND user_id = ?`,
            [sessionId, userId]
          );
        } else if (session.allow_join_by_code === 1) {
          // Если сессия публичная, разрешаем доступ
          hasAccess = true;
        } else {
          // Проверяем, друг ли мастера
          hasAccess = await isFriendOf(session.master_id, userId);
        }
        
        if (!hasAccess) {
          return res.status(403).json({ error: 'Нет доступа к сессии' });
        }
      }

      const [rows] = await db.promise().query(
        `
        SELECT 
          sp.*,
          u.login AS username,
          u.avatar_url,
          c.name AS character_name_from_char,
          c.current_hp AS character_current_hp,
          c.max_hp AS character_max_hp,
          c.armor_class AS character_armor_class,
          c.level AS character_level,
          c.race AS character_race,
          c.character_class AS character_class
        FROM session_participants sp
        LEFT JOIN users u ON u.id = sp.user_id
        LEFT JOIN characters c ON c.id = sp.character_id
        WHERE sp.session_id = ?
        ORDER BY sp.initiative DESC, sp.created_at ASC
        `,
        [sessionId]
      );

      const data = rows.map(r => {
        // Для игроков с персонажем используем данные персонажа
        const isPlayerWithCharacter = r.role === 'player' && r.character_id != null;
        return {
          id: r.id,
          session_id: r.session_id,
          user_id: r.user_id,
          username: r.username || 'Unknown',
          avatar_url: r.avatar_url,
          role: r.role,
          character_id: r.character_id,
          character_name: isPlayerWithCharacter 
            ? r.character_name_from_char 
            : r.character_name, // Для NPC/монстров используем character_name
          current_hp: isPlayerWithCharacter 
            ? (r.character_current_hp ?? r.current_hp)
            : r.current_hp,
          max_hp: isPlayerWithCharacter 
            ? (r.character_max_hp ?? r.max_hp)
            : r.max_hp,
          armor_class: isPlayerWithCharacter 
            ? (r.character_armor_class ?? r.armor_class)
            : r.armor_class,
          initiative: r.initiative || 0,
          is_active: r.is_active || 0,
          created_at: r.created_at,
          // Дополнительные данные персонажа
          character_level: r.character_level,
          character_race: r.character_race,
          character_class: r.character_class
        };
      });

      res.json({ data });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/sessions/:id/participants
   * Добавляет NPC или монстра в сессию (только для мастера)
   * @requires authenticateToken, requireMaster
   * @param {number} id - ID сессии
   * @param {string} role - 'npc' или 'monster'
   * @param {string} name - Имя персонажа
   * @param {number} hp - Текущее HP
   * @param {number} ac - Класс брони
   * @param {number} initiative - Инициатива
   * @returns {object} Созданный участник
   */
  router.post('/sessions/:id/participants', authenticateToken, requireMaster, async (req, res) => {
    try {
      const sessionId = Number(req.params.id);
      const userId = req.user.userId;
      const { role, name, hp, ac, initiative } = req.body;

      const [sessionRows] = await db.promise().query('SELECT master_id FROM sessions WHERE id = ?', [sessionId]);
      if (sessionRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });
      if (sessionRows[0].master_id !== userId) return res.status(403).json({ error: 'Только мастер может добавлять участников' });

      if (!name || !role || !['npc', 'monster'].includes(role)) {
        return res.status(400).json({ error: 'Неверные параметры' });
      }

      const [result] = await db.promise().query(
        `
        INSERT INTO session_participants 
        (session_id, user_id, role, character_name, current_hp, max_hp, armor_class, initiative, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())
        `,
        [sessionId, userId, role, String(name), Number(hp) || 10, Number(hp) || 10, Number(ac) || 10, Number(initiative) || 0]
      );

      const [newRow] = await db.promise().query('SELECT * FROM session_participants WHERE id = ?', [result.insertId]);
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
        created_at: r.created_at
      });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * DELETE /api/sessions/:id/participants/:participantId
   * Удаляет участника из сессии (только для мастера)
   * @requires authenticateToken, requireMaster
   * @param {number} id - ID сессии (в URL параметре)
   * @param {number} participantId - ID участника (в URL параметре)
   * @returns {object} Сообщение об успешном удалении участника
   * @throws {403} Если текущий пользователь не является мастером сессии
   * @throws {404} Если сессия или участник не найдены
   */
  router.delete('/sessions/:id/participants/:participantId', authenticateToken, requireMaster, async (req, res) => {
    try {
      const masterId = req.user.userId;
      const sessionId = Number(req.params.id);
      const participantId = Number(req.params.participantId);

      // Проверяем, что сессия существует и пользователь является мастером
      const [sessionRows] = await db.promise().query('SELECT * FROM sessions WHERE id = ?', [sessionId]);
      if (sessionRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });
      if (sessionRows[0].master_id !== masterId) return res.status(403).json({ error: 'Только мастер может удалять участников' });

      // Проверяем, что участник существует
      const [participantRows] = await db.promise().query(
        'SELECT * FROM session_participants WHERE id = ? AND session_id = ?',
        [participantId, sessionId]
      );
      if (participantRows.length === 0) return res.status(404).json({ error: 'Участник не найден' });

      const participant = participantRows[0];
      
      // Не позволяем удалить мастера (только если это игрок, а не NPC/монстр)
      // NPC и монстры могут иметь user_id = masterId, но это нормально - их можно удалять
      if (participant.role === 'player' && participant.user_id === masterId) {
        return res.status(403).json({ error: 'Нельзя удалить мастера из сессии' });
      }

      // Удаляем участника
      await db.promise().query(
        'DELETE FROM session_participants WHERE id = ? AND session_id = ?',
        [participantId, sessionId]
      );

      res.json({ message: 'Участник удален из сессии' });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * PUT /api/sessions/:id/participants/:participantId/hp
   * Обновляет HP участника (только для мастера)
   * @requires authenticateToken, requireMaster
   */
  router.put('/sessions/:id/participants/:participantId/hp', authenticateToken, requireMaster, async (req, res) => {
    try {
      const sessionId = Number(req.params.id);
      const participantId = Number(req.params.participantId);
      const userId = req.user.userId;
      const { hp } = req.body;

      const [sessionRows] = await db.promise().query('SELECT master_id FROM sessions WHERE id = ?', [sessionId]);
      if (sessionRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });
      if (sessionRows[0].master_id !== userId) return res.status(403).json({ error: 'Только мастер может обновлять HP' });

      await db.promise().query(
        'UPDATE session_participants SET current_hp = ? WHERE id = ? AND session_id = ?',
        [Number(hp), participantId, sessionId]
      );

      res.json({ message: 'HP обновлено' });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * GET /api/sessions/:id/current-turn
   * Получает текущий активный ход
   * @requires authenticateToken
   */
  router.get('/sessions/:id/current-turn', authenticateToken, async (req, res) => {
    try {
      const sessionId = Number(req.params.id);
      const userId = req.user.userId;

      const [sessionRows] = await db.promise().query('SELECT master_id FROM sessions WHERE id = ?', [sessionId]);
      if (sessionRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });

      const [participantRows] = await db.promise().query(
        `SELECT 1 FROM session_participants WHERE session_id = ? AND user_id = ?`,
        [sessionId, userId]
      );
      const isMaster = sessionRows[0].master_id === userId;
      if (!isMaster && participantRows.length === 0) {
        return res.status(403).json({ error: 'Нет доступа к сессии' });
      }

      const [rows] = await db.promise().query(
        `
        SELECT 
          sp.*,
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
          character_name: isPlayerWithCharacter 
            ? r.character_name_from_char 
            : r.character_name,
          current_hp: isPlayerWithCharacter 
            ? (r.character_current_hp ?? r.current_hp)
            : r.current_hp,
          max_hp: isPlayerWithCharacter 
            ? (r.character_max_hp ?? r.max_hp)
            : r.max_hp,
          armor_class: isPlayerWithCharacter 
            ? (r.character_armor_class ?? r.armor_class)
            : r.armor_class,
          initiative: r.initiative || 0,
          is_active: r.is_active || 0,
          created_at: r.created_at
        }
      });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * GET /api/sessions/:id/round
   * Получает текущий раунд
   * @requires authenticateToken
   */
  router.get('/sessions/:id/round', authenticateToken, async (req, res) => {
    try {
      const sessionId = Number(req.params.id);
      const userId = req.user.userId;

      const [sessionRows] = await db.promise().query('SELECT master_id, current_round FROM sessions WHERE id = ?', [sessionId]);
      if (sessionRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });

      const [participantRows] = await db.promise().query(
        `SELECT 1 FROM session_participants WHERE session_id = ? AND user_id = ?`,
        [sessionId, userId]
      );
      const isMaster = sessionRows[0].master_id === userId;
      if (!isMaster && participantRows.length === 0) {
        return res.status(403).json({ error: 'Нет доступа к сессии' });
      }

      res.json({ round: sessionRows[0].current_round || 1 });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/sessions/:id/turns
   * Выполняет ход участника
   * @requires authenticateToken
   */
  router.post('/sessions/:id/turns', authenticateToken, async (req, res) => {
    try {
      const sessionId = Number(req.params.id);
      const userId = req.user.userId;
      const { participant_id, action } = req.body;

      const [sessionRows] = await db.promise().query('SELECT master_id, current_round FROM sessions WHERE id = ?', [sessionId]);
      if (sessionRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });

      const [participantRows] = await db.promise().query(
        `SELECT * FROM session_participants WHERE id = ? AND session_id = ?`,
        [participant_id, sessionId]
      );
      if (participantRows.length === 0) return res.status(404).json({ error: 'Участник не найден' });

      const participant = participantRows[0];
      const isMaster = sessionRows[0].master_id === userId;
      
      // Игрок может делать ход только за себя
      if (!isMaster && participant.user_id !== userId) {
        return res.status(403).json({ error: 'Вы можете делать ход только за себя' });
      }

      // Сохраняем ход
      await db.promise().query(
        `
        INSERT INTO session_turns (session_id, participant_id, round_number, turn_order, action, created_at)
        VALUES (?, ?, ?, 1, ?, NOW())
        `,
        [sessionId, participant_id, sessionRows[0].current_round || 1, action || '']
      );

      res.json({ message: 'Ход выполнен' });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/sessions/:id/next-turn
   * Переходит к следующему ходу (только для мастера)
   * @requires authenticateToken, requireMaster
   */
  router.post('/sessions/:id/next-turn', authenticateToken, requireMaster, async (req, res) => {
    try {
      const sessionId = Number(req.params.id);
      const userId = req.user.userId;

      const [sessionRows] = await db.promise().query('SELECT master_id, current_round FROM sessions WHERE id = ?', [sessionId]);
      if (sessionRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });
      if (sessionRows[0].master_id !== userId) return res.status(403).json({ error: 'Только мастер может управлять ходами' });

      // Получаем всех участников, отсортированных по инициативе
      const [participants] = await db.promise().query(
        `SELECT * FROM session_participants WHERE session_id = ? ORDER BY initiative DESC, created_at ASC`,
        [sessionId]
      );

      if (participants.length === 0) {
        return res.status(400).json({ error: 'Нет участников в сессии' });
      }

      // Находим текущего активного участника
      const currentIndex = participants.findIndex(p => p.is_active === 1);
      let nextIndex;

      if (currentIndex === -1 || currentIndex === participants.length - 1) {
        // Начинаем новый раунд
        nextIndex = 0;
        const newRound = (sessionRows[0].current_round || 1) + 1;
        await db.promise().query('UPDATE sessions SET current_round = ? WHERE id = ?', [newRound, sessionId]);
        await db.promise().query('UPDATE session_participants SET is_active = 0 WHERE session_id = ?', [sessionId]);
      } else {
        nextIndex = currentIndex + 1;
        await db.promise().query('UPDATE session_participants SET is_active = 0 WHERE session_id = ?', [sessionId]);
      }

      // Активируем следующего участника
      await db.promise().query(
        'UPDATE session_participants SET is_active = 1 WHERE id = ?',
        [participants[nextIndex].id]
      );

      res.json({ message: 'Следующий ход' });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * POST /api/characters/sync
   * Синхронизирует персонажа с сервером (создает или обновляет)
   * Используется для синхронизации локальных персонажей с MySQL
   * @requires authenticateToken
   * @body {object} character - Полные данные персонажа
   */
  router.post('/characters/sync', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const character = req.body;

      if (!character || !character.name) {
        return res.status(400).json({ error: 'Неверные данные персонажа' });
      }

      // Проверяем, существует ли персонаж с таким ID у этого пользователя
      let characterId = character.id;
      if (characterId) {
        const [existing] = await db.promise().query(
          `SELECT id FROM characters WHERE id = ? AND user_id = ?`,
          [characterId, userId]
        );

        if (existing.length === 0) {
          // Персонаж с таким ID не найден - создаем новый
          characterId = null;
        }
      }

      // Подготавливаем данные для вставки/обновления
      const characterData = {
        user_id: userId,
        name: character.name,
        level: character.level || 1,
        experience: character.experience || 0,
        race: character.race || 'Человек',
        character_class: character.characterClass || 'Воин',
        background: character.background || '—',
        alignment: character.alignment || '—',
        ability_scores: typeof character.abilityScores === 'string' 
          ? character.abilityScores 
          : JSON.stringify(character.abilityScores || {"str":10,"dex":10,"con":10,"int":10,"wis":10,"cha":10}),
        inspiration: character.inspiration ? 1 : 0,
        max_hp: character.maxHp || 10,
        current_hp: character.currentHp ?? character.maxHp ?? 10,
        armor_class: character.armorClass || 10,
        speed: character.speed || 30,
        saving_throws: typeof character.savingThrows === 'string'
          ? character.savingThrows
          : JSON.stringify(character.savingThrows || {}),
        skills: typeof character.skills === 'string'
          ? character.skills
          : JSON.stringify(character.skills || {}),
        expertise_skills: typeof character.expertiseSkills === 'string'
          ? character.expertiseSkills
          : JSON.stringify(character.expertiseSkills || {}),
        death_save_success: character.deathSaveSuccess || 0,
        death_save_fail: character.deathSaveFail || 0,
        hit_dice_type: character.hitDiceType || 'd8',
        hit_dice_used: character.hitDiceUsed || 0,
        conditions: typeof character.conditions === 'string'
          ? character.conditions
          : JSON.stringify(character.conditions || []),
        attacks: typeof character.attacks === 'string'
          ? character.attacks
          : JSON.stringify(character.attacks || []),
        equipment: typeof character.equipment === 'string'
          ? character.equipment
          : JSON.stringify(character.equipment || []),
        currency: typeof character.currency === 'string'
          ? character.currency
          : JSON.stringify(character.currency || {"cp":0,"sp":0,"ep":0,"gp":0,"pp":0}),
        known_spells: typeof character.knownSpells === 'string'
          ? character.knownSpells
          : JSON.stringify(character.knownSpells || []),
        spell_slots: typeof character.spellSlots === 'string'
          ? character.spellSlots
          : JSON.stringify(character.spellSlots || {}),
        spellcasting_ability: character.spellcastingAbility || null,
      };

      if (characterId) {
        // Обновляем существующего персонажа
        await db.promise().query(
          `UPDATE characters SET ? WHERE id = ? AND user_id = ?`,
          [characterData, characterId, userId]
        );
        res.json({ id: characterId, message: 'Персонаж обновлен' });
      } else {
        // Создаем нового персонажа
        const [result] = await db.promise().query(
          `INSERT INTO characters SET ?`,
          [characterData]
        );
        characterId = result.insertId;
        res.json({ id: characterId, message: 'Персонаж создан' });
      }
    } catch (error) {
      res.status(500).json({ error: 'Ошибка синхронизации персонажа' });
    }
  });

  /**
   * GET /api/characters/:id
   * Получает персонажа по ID (для просмотра персонажей других пользователей в сессиях)
   * @requires authenticateToken
   * @returns {object} Данные персонажа
   */
  router.get('/characters/:id', authenticateToken, async (req, res) => {
    try {
      const characterId = Number(req.params.id);
      const [rows] = await db.promise().query(
        `SELECT * FROM characters WHERE id = ?`,
        [characterId]
      );

      if (rows.length === 0) {
        return res.status(404).json({ error: 'Персонаж не найден' });
      }

      const character = rows[0];
      res.json(character);
    } catch (error) {
      res.status(500).json({ error: 'Ошибка получения персонажа' });
    }
  });

  /**
   * PUT /api/sessions/:id/participants/:participantId/character
   * Выбирает или удаляет персонажа для участника-игрока
   * @requires authenticateToken
   * @body {number|null} character_id - ID персонажа (должен существовать в MySQL) или null для удаления
   */
  router.put('/sessions/:id/participants/:participantId/character', authenticateToken, async (req, res) => {
    try {
      const sessionId = Number(req.params.id);
      const participantId = Number(req.params.participantId);
      const userId = req.user.userId;
      const { character_id } = req.body;

      // Проверяем, что участник существует и принадлежит текущему пользователю
      const [participantRows] = await db.promise().query(
        `SELECT * FROM session_participants WHERE id = ? AND session_id = ? AND user_id = ? AND role = 'player'`,
        [participantId, sessionId, userId]
      );
      
      if (participantRows.length === 0) {
        return res.status(404).json({ error: 'Участник не найден или у вас нет прав' });
      }

      // Если character_id = null, удаляем персонажа
      if (character_id === null || character_id === undefined) {
        await db.promise().query(
          `
          UPDATE session_participants 
          SET character_id = NULL,
              character_name = NULL,
              current_hp = NULL,
              max_hp = NULL,
              armor_class = NULL
          WHERE id = ?
          `,
          [participantId]
        );

        res.json({ message: 'Персонаж удален', character_id: null });
        return;
      }

      // Проверяем, что персонаж принадлежит пользователю и существует в MySQL
      const [characterRows] = await db.promise().query(
        `SELECT * FROM characters WHERE id = ? AND user_id = ?`,
        [character_id, userId]
      );

      if (characterRows.length === 0) {
        return res.status(403).json({ error: 'Персонаж не найден. Пожалуйста, сначала синхронизируйте персонажа с сервером через /api/characters/sync' });
      }

      const character = characterRows[0];

      // Обновляем участника с данными персонажа
      await db.promise().query(
        `
        UPDATE session_participants 
        SET character_id = ?, 
            character_name = ?,
            current_hp = ?,
            max_hp = ?,
            armor_class = ?
        WHERE id = ?
        `,
        [
          character.id,
          character.name,
          character.current_hp ?? character.max_hp,
          character.max_hp,
          character.armor_class,
          participantId
        ]
      );

      res.json({ message: 'Персонаж выбран', character_id: character.id });
    } catch (error) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  return router;
}

module.exports = { createApiRouter };
