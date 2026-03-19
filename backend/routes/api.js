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
   * @swagger
   * /api/translate:
   *   post:
   *     summary: Переводит текст с английского на русский
   *     description: Переводит текст через Yandex Translate API. Не требует аутентификации.
   *     tags: [Translation]
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - text
   *             properties:
   *               text:
   *                 type: string
   *                 description: Текст для перевода
   *                 example: "Hello, world!"
   *               target:
   *                 type: string
   *                 default: ru
   *                 description: Целевой язык (поддерживается только 'ru')
   *     responses:
   *       200:
   *         description: Успешный перевод
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 translatedText:
   *                   type: string
   *                   example: "Привет, мир!"
   *       400:
   *         description: Ошибка валидации
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       429:
   *         description: Превышен лимит запросов
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       500:
   *         description: Ошибка сервера
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/user:
   *   get:
   *     summary: Получает информацию о текущем пользователе
   *     description: Возвращает данные аутентифицированного пользователя
   *     tags: [User]
   *     security:
   *       - bearerAuth: []
   *     responses:
   *       200:
   *         description: Данные пользователя
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/User'
   *       401:
   *         description: Токен не предоставлен
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       403:
   *         description: Неверный токен
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Пользователь не найден
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/user/avatar:
   *   put:
   *     summary: Обновляет аватар пользователя
   *     tags: [User]
   *     security:
   *       - bearerAuth: []
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - avatarUrl
   *             properties:
   *               avatarUrl:
   *                 type: string
   *                 description: URL или base64 строка аватара
   *     responses:
   *       200:
   *         description: Обновленные данные пользователя
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/User'
   *       400:
   *         description: URL аватара обязателен
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/user/role:
   *   put:
   *     summary: Обновляет роль пользователя
   *     description: Добавляет или удаляет роль для поддержки мультироли
   *     tags: [User]
   *     security:
   *       - bearerAuth: []
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - role
   *             properties:
   *               role:
   *                 type: string
   *                 enum: [Мастер, Игрок]
   *                 description: Роль для добавления/удаления
   *               add:
   *                 type: boolean
   *                 default: true
   *                 description: Если true, добавляет роль, если false - удаляет
   *     responses:
   *       200:
   *         description: Обновленные данные пользователя
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/User'
   *       400:
   *         description: Ошибка валидации
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/user/profile:
   *   put:
   *     summary: Обновляет профиль пользователя
   *     tags: [User]
   *     security:
   *       - bearerAuth: []
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - username
   *             properties:
   *               username:
   *                 type: string
   *                 description: Новый логин пользователя (максимум 50 символов)
   *               realName:
   *                 type: string
   *                 nullable: true
   *                 description: Реальное имя пользователя (максимум 100 символов)
   *               age:
   *                 type: integer
   *                 nullable: true
   *                 minimum: 1
   *                 maximum: 150
   *                 description: Возраст пользователя
   *               experience:
   *                 type: string
   *                 nullable: true
   *                 description: Опыт игры (максимум 50 символов)
   *     responses:
   *       200:
   *         description: Обновленные данные пользователя
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/User'
   *       400:
   *         description: Ошибка валидации
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   */
  router.put('/user/profile', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const { username, realName, age, experience } = req.body;
      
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

      const [existingUsers] = await db.promise().query(
        'SELECT id FROM users WHERE login = ? AND id != ?',
        [usernameStr, userId]
      );

      if (existingUsers.length > 0) {
        return res.status(400).json({ error: 'Этот логин уже занят' });
      }

      const updateFields = [];
      const updateValues = [];

      updateFields.push('login = ?');
      updateValues.push(usernameStr);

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
        updateFields.push('real_name = ?');
        updateValues.push(finalRealName);
      }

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
   * @swagger
   * /api/user/password:
   *   put:
   *     summary: Изменяет пароль пользователя
   *     tags: [User]
   *     security:
   *       - bearerAuth: []
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - oldPassword
   *               - newPassword
   *             properties:
   *               oldPassword:
   *                 type: string
   *                 description: Текущий пароль пользователя
   *               newPassword:
   *                 type: string
   *                 minLength: 6
   *                 description: Новый пароль пользователя (минимум 6 символов)
   *     responses:
   *       200:
   *         description: Пароль успешно изменен
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Пароль успешно изменен"
   *       400:
   *         description: Ошибка валидации
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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

      const [userRows] = await db.promise().query('SELECT * FROM users WHERE id = ?', [userId]);
      if (userRows.length === 0) return res.status(404).json({ error: 'Пользователь не найден' });

      const user = userRows[0];

      const match = await bcrypt.compare(oldPassword, user.password_hash);
      if (!match) {
        return res.status(400).json({ error: 'Неверный текущий пароль' });
      }

      const salt = await bcrypt.genSalt(10);
      const password_hash = await bcrypt.hash(newPassword, salt);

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
   * @swagger
   * /api/register:
   *   post:
   *     summary: Регистрирует нового пользователя
   *     tags: [Auth]
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - login
   *               - password
   *               - experience
   *               - preferred_role
   *             properties:
   *               login:
   *                 type: string
   *                 description: Уникальный логин пользователя
   *               password:
   *                 type: string
   *                 minLength: 6
   *                 description: Пароль пользователя (минимум 6 символов)
   *               real_name:
   *                 type: string
   *                 nullable: true
   *                 description: Реальное имя пользователя
   *               age:
   *                 type: integer
   *                 nullable: true
   *                 description: Возраст пользователя
   *               experience:
   *                 type: string
   *                 description: Уровень опыта игры
   *               preferred_role:
   *                 type: string
   *                 enum: [Игрок, Мастер]
   *                 description: Предпочитаемая роль
   *     responses:
   *       201:
   *         description: Пользователь успешно зарегистрирован
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Пользователь зарегистрирован"
   *                 userId:
   *                   type: integer
   *       400:
   *         description: Ошибка валидации
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/login:
   *   post:
   *     summary: Аутентифицирует пользователя
   *     description: Возвращает access и refresh токены для доступа к API
   *     tags: [Auth]
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - login
   *               - password
   *             properties:
   *               login:
   *                 type: string
   *                 description: Логин пользователя
   *               password:
   *                 type: string
   *                 description: Пароль пользователя
   *     responses:
   *       200:
   *         description: Успешный вход
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Успешный вход"
   *                 user:
   *                   type: object
   *                   properties:
   *                     id:
   *                       type: integer
   *                     login:
   *                       type: string
   *                     real_name:
   *                       type: string
   *                       nullable: true
   *                     preferred_role:
   *                       type: string
   *                 accessToken:
   *                   type: string
   *                   description: JWT токен для доступа (срок жизни 15 минут)
   *                 refreshToken:
   *                   type: string
   *                   description: JWT токен для обновления (срок жизни 30 дней)
   *       400:
   *         description: Неверный логин или пароль
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/refresh:
   *   post:
   *     summary: Обновляет access токен
   *     description: Использует refresh токен для получения нового access токена
   *     tags: [Auth]
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - refreshToken
   *             properties:
   *               refreshToken:
   *                 type: string
   *                 description: Refresh токен для обновления доступа
   *     responses:
   *       200:
   *         description: Новый access токен
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 accessToken:
   *                   type: string
   *       401:
   *         description: Токен не предоставлен
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       403:
   *         description: Недействительный или истекший токен
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/logout:
   *   post:
   *     summary: Выполняет выход пользователя
   *     description: Удаляет refresh токен из базы данных
   *     tags: [Auth]
   *     requestBody:
   *       required: false
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             properties:
   *               refreshToken:
   *                 type: string
   *                 description: Refresh токен для удаления (опционально)
   *     responses:
   *       200:
   *         description: Успешный выход
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Успешный выход"
   */
  router.post('/logout', async (req, res) => {
    const { refreshToken } = req.body;
    if (refreshToken) {
      await db.promise().query('DELETE FROM refresh_tokens WHERE token = ?', [refreshToken]);
    }
    res.json({ message: 'Успешный выход' });
  });

  /**
   * @swagger
   * /api/friends:
   *   get:
   *     summary: Получает список друзей
   *     description: Возвращает список друзей текущего пользователя (только со статусом 'accepted')
   *     tags: [Friends]
   *     security:
   *       - bearerAuth: []
   *     responses:
   *       200:
   *         description: Список друзей
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 data:
   *                   type: array
   *                   items:
   *                     $ref: '#/components/schemas/Friend'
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
   * @swagger
   * /api/friends/requests/incoming:
   *   get:
   *     summary: Получает список входящих заявок в друзья
   *     description: Включает заявки со статусами pending, accepted, declined
   *     tags: [Friends]
   *     security:
   *       - bearerAuth: []
   *     responses:
   *       200:
   *         description: Список входящих заявок
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 data:
   *                   type: array
   *                   items:
   *                     $ref: '#/components/schemas/FriendRequest'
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
   * @swagger
   * /api/friends/requests/outgoing:
   *   get:
   *     summary: Получает список исходящих заявок в друзья
   *     description: Включает заявки со статусами pending, accepted, declined
   *     tags: [Friends]
   *     security:
   *       - bearerAuth: []
   *     responses:
   *       200:
   *         description: Список исходящих заявок
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 data:
   *                   type: array
   *                   items:
   *                     $ref: '#/components/schemas/FriendRequest'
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
   * @swagger
   * /api/friends/requests:
   *   post:
   *     summary: Отправляет заявку в друзья
   *     description: Отправляет заявку в друзья пользователю по логину
   *     tags: [Friends]
   *     security:
   *       - bearerAuth: []
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - username
   *             properties:
   *               username:
   *                 type: string
   *                 description: Логин пользователя, которому отправляется заявка
   *     responses:
   *       200:
   *         description: Заявка отправлена
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Заявка отправлена"
   *       400:
   *         description: Ошибка валидации
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Пользователь не найден
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   */
  router.post('/friends/requests', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const { username } = req.body;

      if (!username || username.trim() === '') {
        return res.status(400).json({ error: 'Логин обязателен' });
      }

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
   * @swagger
   * /api/friends/requests/{id}/accept:
   *   post:
   *     summary: Принимает входящую заявку в друзья
   *     description: Обновляет статус заявки на 'accepted' и создает обратную запись о дружбе
   *     tags: [Friends]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: string
   *         description: ID заявки в формате "user_id_friend_id"
   *     responses:
   *       200:
   *         description: Заявка принята
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Заявка принята"
   *       400:
   *         description: Неверный формат ID
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Заявка не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   */
  router.post('/friends/requests/:id/accept', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const idParam = req.params.id;
      
      const parts = idParam.split('_');
      if (parts.length !== 2) {
        return res.status(400).json({ error: 'Неверный формат ID заявки' });
      }
      const requesterId = Number(parts[0]);
      const friendId = Number(parts[1]);

      const [requestRows] = await db.promise().query(
        'SELECT * FROM friends WHERE user_id = ? AND friend_id = ? AND status = ?',
        [requesterId, userId, 'pending']
      );

      if (requestRows.length === 0) {
        return res.status(404).json({ error: 'Заявка не найдена' });
      }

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

      res.json({ message: 'Заявка принята' });
    } catch (err) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * @swagger
   * /api/friends/requests/{id}/decline:
   *   post:
   *     summary: Отклоняет входящую заявку в друзья
   *     description: Обновляет статус заявки на 'declined'
   *     tags: [Friends]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: string
   *         description: ID заявки в формате "user_id_friend_id"
   *     responses:
   *       200:
   *         description: Заявка отклонена
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Заявка отклонена"
   *       400:
   *         description: Неверный формат ID
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Заявка не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   */
  router.post('/friends/requests/:id/decline', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const idParam = req.params.id;
      
      const parts = idParam.split('_');
      if (parts.length !== 2) {
        return res.status(400).json({ error: 'Неверный формат ID заявки' });
      }
      const requesterId = Number(parts[0]);
      const friendId = Number(parts[1]);

      const [requestRows] = await db.promise().query(
        'SELECT * FROM friends WHERE user_id = ? AND friend_id = ? AND status = ?',
        [requesterId, userId, 'pending']
      );

      if (requestRows.length === 0) {
        return res.status(404).json({ error: 'Заявка не найдена' });
      }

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
   * @swagger
   * /api/friends/requests/{id}:
   *   delete:
   *     summary: Удаляет заявку в друзья
   *     description: Можно отменить как входящую, так и исходящую заявку
   *     tags: [Friends]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: string
   *         description: ID заявки в формате "user_id_friend_id"
   *     responses:
   *       200:
   *         description: Заявка отменена
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Заявка отменена"
   *       400:
   *         description: Неверный формат ID
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       403:
   *         description: Нет доступа к этой заявке
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Заявка не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/friends/{id}:
   *   delete:
   *     summary: Удаляет друга из списка друзей
   *     tags: [Friends]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID друга для удаления
   *     responses:
   *       200:
   *         description: Друг удален
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Друг удален из списка друзей"
   *       400:
   *         description: Ошибка валидации
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Друг не найден
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/sessions:
   *   get:
   *     summary: Получает список сессий текущего пользователя
   *     description: Для мастера возвращает все сессии, где он является мастером. Для игрока возвращает все сессии, в которых он участвует.
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     responses:
   *       200:
   *         description: Список сессий
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 data:
   *                   type: array
   *                   items:
   *                     $ref: '#/components/schemas/Session'
   *       404:
   *         description: Пользователь не найден
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/sessions/available:
   *   get:
   *     summary: Получает список доступных сессий для игрока
   *     description: Доступны сессии с allow_join_by_code = 1 или сессии мастера-друга. Для мастера возвращает пустой массив.
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     responses:
   *       200:
   *         description: Список доступных сессий
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 data:
   *                   type: array
   *                   items:
   *                     $ref: '#/components/schemas/Session'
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
   * @swagger
   * /api/sessions/invites:
   *   get:
   *     summary: Получает список приглашений в сессии
   *     description: Возвращает только приглашения со статусом 'pending'
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     responses:
   *       200:
   *         description: Список приглашений
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 data:
   *                   type: array
   *                   items:
   *                     type: object
   *                     properties:
   *                       session_id:
   *                         type: integer
   *                       session_name:
   *                         type: string
   *                       from:
   *                         type: string
   *                       status:
   *                         type: string
   *                       created_at:
   *                         type: string
   *                         format: date-time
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
   * @swagger
   * /api/sessions:
   *   post:
   *     summary: Создает новую игровую сессию
   *     description: Только для мастера
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - name
   *             properties:
   *               name:
   *                 type: string
   *                 description: Название сессии
   *               description:
   *                 type: string
   *                 nullable: true
   *                 description: Описание сессии
   *               allowJoinByCode:
   *                 type: boolean
   *                 description: Разрешить вход по коду приглашения
   *     responses:
   *       201:
   *         description: Сессия создана
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Session'
   *       400:
   *         description: Ошибка валидации
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       403:
   *         description: Доступ только для мастера
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/sessions/{id}:
   *   put:
   *     summary: Обновляет информацию об игровой сессии
   *     description: Только для мастера, создавшего сессию
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             properties:
   *               name:
   *                 type: string
   *                 description: Новое название сессии
   *               description:
   *                 type: string
   *                 nullable: true
   *                 description: Новое описание сессии
   *               allowJoinByCode:
   *                 type: boolean
   *                 description: Новое значение разрешения входа по коду
   *     responses:
   *       200:
   *         description: Сессия обновлена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Session'
   *       403:
   *         description: Только владелец может изменять
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/sessions/{id}:
   *   delete:
   *     summary: Удаляет игровую сессию
   *     description: Удаляет приглашения, участников и саму сессию. Только для мастера, создавшего сессию.
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     responses:
   *       200:
   *         description: Сессия удалена
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Сессия удалена"
   *       403:
   *         description: Только владелец может удалять
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/sessions/{id}/invite:
   *   post:
   *     summary: Отправляет приглашение другу в игровую сессию
   *     description: Только для мастера. Можно приглашать только друзей со статусом 'accepted'.
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - friendId
   *             properties:
   *               friendId:
   *                 type: integer
   *                 description: ID друга для приглашения
   *     responses:
   *       200:
   *         description: Приглашение отправлено
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Приглашение отправлено"
   *       400:
   *         description: friendId обязателен
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       403:
   *         description: Ошибка доступа
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/sessions/join:
   *   post:
   *     summary: Присоединяет пользователя к сессии по коду приглашения
   *     description: Доступ разрешен если сессия разрешает вход по коду, есть активное приглашение, или пользователь друг мастера
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - inviteCode
   *             properties:
   *               inviteCode:
   *                 type: string
   *                 description: Код приглашения в сессию
   *     responses:
   *       200:
   *         description: Пользователь присоединился к сессии
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Вы присоединились к сессии"
   *       400:
   *         description: inviteCode обязателен
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       403:
   *         description: Нет доступа к сессии
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   */
  router.post('/sessions/join', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const inviteCode = String(req.body.inviteCode ?? '').trim();

      if (!inviteCode) return res.status(400).json({ error: 'inviteCode обязателен' });

      const [sRows] = await db.promise().query('SELECT * FROM sessions WHERE invite_code = ?', [inviteCode]);
      if (sRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });

      const session = sRows[0];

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
   * @swagger
   * /api/sessions/{id}/join:
   *   post:
   *     summary: Присоединяет пользователя к сессии по ID
   *     description: Доступ разрешен если сессия разрешает вход по коду, есть активное приглашение, или пользователь друг мастера
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     responses:
   *       200:
   *         description: Пользователь присоединился к сессии
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Вы присоединились к сессии"
   *       403:
   *         description: Нет доступа к сессии
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   */
  router.post('/sessions/:id/join', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const sessionId = Number(req.params.id);

      const [sRows] = await db.promise().query('SELECT * FROM sessions WHERE id = ?', [sessionId]);
      if (sRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });

      const session = sRows[0];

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
   * @swagger
   * /api/sessions/{id}/invites/accept:
   *   post:
   *     summary: Принимает приглашение в игровую сессию
   *     description: Обновляет статус приглашения на 'accepted' и добавляет пользователя в участники
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     responses:
   *       200:
   *         description: Приглашение принято
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Приглашение принято"
   *       403:
   *         description: Нельзя присоединиться к своей сессии
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Приглашение не найдено
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   */
  router.post('/sessions/:id/invites/accept', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const sessionId = Number(req.params.id);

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
   * @swagger
   * /api/sessions/{id}/leave:
   *   delete:
   *     summary: Покидает игровую сессию
   *     description: Удаляет пользователя из участников. Мастер не может покинуть сессию таким образом - он должен удалить сессию.
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     responses:
   *       200:
   *         description: Пользователь покинул сессию
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Вы покинули сессию"
   *       403:
   *         description: Мастер не может покинуть сессию
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия не найдена или пользователь не является участником
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
        return res.status(404).json({ error: 'Вы не являетесь участником этой сессии' });
      }

      res.json({ message: 'Вы покинули сессию' });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  /**
   * @swagger
   * /api/sessions/{id}/invites/decline:
   *   post:
   *     summary: Отклоняет приглашение в игровую сессию
   *     description: Обновляет статус приглашения на 'declined'
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     responses:
   *       200:
   *         description: Приглашение отклонено
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Приглашение отклонено"
   *       404:
   *         description: Приглашение не найдено
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/sessions/{id}/participants:
   *   get:
   *     summary: Получает список участников сессии
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     responses:
   *       200:
   *         description: Список участников
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 data:
   *                   type: array
   *                   items:
   *                     $ref: '#/components/schemas/Participant'
   *       403:
   *         description: Нет доступа к сессии
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   */
  router.get('/sessions/:id/participants', authenticateToken, async (req, res) => {
    try {
      const sessionId = Number(req.params.id);
      const userId = req.user.userId;

      const [sessionRows] = await db.promise().query('SELECT master_id, allow_join_by_code FROM sessions WHERE id = ?', [sessionId]);
      if (sessionRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });

      const session = sessionRows[0];
      const isMaster = session.master_id === userId;
      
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
        } else if (session.allow_join_by_code === 1) {
          hasAccess = true;
        } else {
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
          created_at: r.created_at,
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
   * @swagger
   * /api/sessions/{id}/participants:
   *   post:
   *     summary: Добавляет NPC или монстра в сессию
   *     description: Только для мастера
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - role
   *               - name
   *             properties:
   *               role:
   *                 type: string
   *                 enum: [npc, monster]
   *                 description: Роль участника
   *               name:
   *                 type: string
   *                 description: Имя персонажа
   *               hp:
   *                 type: integer
   *                 default: 10
   *                 description: Текущее HP
   *               ac:
   *                 type: integer
   *                 default: 10
   *                 description: Класс брони
   *               initiative:
   *                 type: integer
   *                 default: 0
   *                 description: Инициатива
   *     responses:
   *       201:
   *         description: Участник создан
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Participant'
   *       400:
   *         description: Неверные параметры
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       403:
   *         description: Только мастер может добавлять участников
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/sessions/{id}/participants/{participantId}:
   *   delete:
   *     summary: Удаляет участника из сессии
   *     description: Только для мастера
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *       - in: path
   *         name: participantId
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID участника
   *     responses:
   *       200:
   *         description: Участник удален
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Участник удален из сессии"
   *       403:
   *         description: Только мастер может удалять участников
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия или участник не найдены
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   */
  router.delete('/sessions/:id/participants/:participantId', authenticateToken, requireMaster, async (req, res) => {
    try {
      const masterId = req.user.userId;
      const sessionId = Number(req.params.id);
      const participantId = Number(req.params.participantId);

      const [sessionRows] = await db.promise().query('SELECT * FROM sessions WHERE id = ?', [sessionId]);
      if (sessionRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });
      if (sessionRows[0].master_id !== masterId) return res.status(403).json({ error: 'Только мастер может удалять участников' });

      const [participantRows] = await db.promise().query(
        'SELECT * FROM session_participants WHERE id = ? AND session_id = ?',
        [participantId, sessionId]
      );
      if (participantRows.length === 0) return res.status(404).json({ error: 'Участник не найден' });

      const participant = participantRows[0];
      
      if (participant.role === 'player' && participant.user_id === masterId) {
        return res.status(403).json({ error: 'Нельзя удалить мастера из сессии' });
      }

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
   * @swagger
   * /api/sessions/{id}/participants/{participantId}/hp:
   *   put:
   *     summary: Обновляет HP участника
   *     description: Только для мастера
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *       - in: path
   *         name: participantId
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID участника
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - hp
   *             properties:
   *               hp:
   *                 type: integer
   *                 description: Новое значение HP
   *     responses:
   *       200:
   *         description: HP обновлено
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "HP обновлено"
   *       403:
   *         description: Только мастер может обновлять HP
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/sessions/{id}/current-turn:
   *   get:
   *     summary: Получает текущий активный ход
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     responses:
   *       200:
   *         description: Текущий активный ход
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 data:
   *                   nullable: true
   *                   oneOf:
   *                     - $ref: '#/components/schemas/Participant'
   *                     - type: null
   *       403:
   *         description: Нет доступа к сессии
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/sessions/{id}/round:
   *   get:
   *     summary: Получает текущий раунд
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     responses:
   *       200:
   *         description: Текущий раунд
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 round:
   *                   type: integer
   *                   example: 1
   *       403:
   *         description: Нет доступа к сессии
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/sessions/{id}/turns:
   *   post:
   *     summary: Выполняет ход участника
   *     description: Игрок может делать ход только за себя, мастер может делать ход за любого участника
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - participant_id
   *             properties:
   *               participant_id:
   *                 type: integer
   *                 description: ID участника
   *               action:
   *                 type: string
   *                 description: Описание действия
   *     responses:
   *       200:
   *         description: Ход выполнен
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Ход выполнен"
   *       403:
   *         description: Ошибка доступа
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия или участник не найдены
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
      
      if (!isMaster && participant.user_id !== userId) {
        return res.status(403).json({ error: 'Вы можете делать ход только за себя' });
      }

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
   * @swagger
   * /api/sessions/{id}/next-turn:
   *   post:
   *     summary: Переходит к следующему ходу
   *     description: Только для мастера. Переключает активного участника по инициативе.
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *     responses:
   *       200:
   *         description: Следующий ход
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Следующий ход"
   *       400:
   *         description: Нет участников в сессии
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       403:
   *         description: Только мастер может управлять ходами
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Сессия не найдена
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   */
  router.post('/sessions/:id/next-turn', authenticateToken, requireMaster, async (req, res) => {
    try {
      const sessionId = Number(req.params.id);
      const userId = req.user.userId;

      const [sessionRows] = await db.promise().query('SELECT master_id, current_round FROM sessions WHERE id = ?', [sessionId]);
      if (sessionRows.length === 0) return res.status(404).json({ error: 'Сессия не найдена' });
      if (sessionRows[0].master_id !== userId) return res.status(403).json({ error: 'Только мастер может управлять ходами' });

      const [participants] = await db.promise().query(
        `SELECT * FROM session_participants WHERE session_id = ? ORDER BY initiative DESC, created_at ASC`,
        [sessionId]
      );

      if (participants.length === 0) {
        return res.status(400).json({ error: 'Нет участников в сессии' });
      }

      const currentIndex = participants.findIndex(p => p.is_active === 1);
      let nextIndex;

      if (currentIndex === -1 || currentIndex === participants.length - 1) {
        nextIndex = 0;
        const newRound = (sessionRows[0].current_round || 1) + 1;
        await db.promise().query('UPDATE sessions SET current_round = ? WHERE id = ?', [newRound, sessionId]);
        await db.promise().query('UPDATE session_participants SET is_active = 0 WHERE session_id = ?', [sessionId]);
      } else {
        nextIndex = currentIndex + 1;
        await db.promise().query('UPDATE session_participants SET is_active = 0 WHERE session_id = ?', [sessionId]);
      }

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
   * @swagger
   * /api/characters/sync:
   *   post:
   *     summary: Синхронизирует персонажа с сервером
   *     description: Создает или обновляет персонажа. Используется для синхронизации локальных персонажей с MySQL.
   *     tags: [Characters]
   *     security:
   *       - bearerAuth: []
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             required:
   *               - name
   *             properties:
   *               id:
   *                 type: integer
   *                 nullable: true
   *                 description: ID персонажа (если указан, обновляет существующего)
   *               name:
   *                 type: string
   *                 description: Имя персонажа
   *               level:
   *                 type: integer
   *                 default: 1
   *               experience:
   *                 type: integer
   *                 default: 0
   *               race:
   *                 type: string
   *                 default: "Человек"
   *               characterClass:
   *                 type: string
   *                 default: "Воин"
   *               maxHp:
   *                 type: integer
   *                 default: 10
   *               currentHp:
   *                 type: integer
   *               armorClass:
   *                 type: integer
   *                 default: 10
   *     responses:
   *       200:
   *         description: Персонаж синхронизирован
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 id:
   *                   type: integer
   *                 message:
   *                   type: string
   *                   example: "Персонаж обновлен"
   *       400:
   *         description: Неверные данные персонажа
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   */
  router.post('/characters/sync', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const character = req.body;

      if (!character || !character.name) {
        return res.status(400).json({ error: 'Неверные данные персонажа' });
      }

      let characterId = character.id;
      if (characterId) {
        const [existing] = await db.promise().query(
          `SELECT id FROM characters WHERE id = ? AND user_id = ?`,
          [characterId, userId]
        );

        if (existing.length === 0) {
          characterId = null;
        }
      }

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
        await db.promise().query(
          `UPDATE characters SET ? WHERE id = ? AND user_id = ?`,
          [characterData, characterId, userId]
        );
        res.json({ id: characterId, message: 'Персонаж обновлен' });
      } else {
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
   * @swagger
   * /api/characters/{id}:
   *   get:
   *     summary: Получает персонажа по ID
   *     description: Для просмотра персонажей других пользователей в сессиях
   *     tags: [Characters]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID персонажа
   *     responses:
   *       200:
   *         description: Данные персонажа
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Character'
   *       404:
   *         description: Персонаж не найден
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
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
   * @swagger
   * /api/sessions/{id}/participants/{participantId}/character:
   *   put:
   *     summary: Выбирает или удаляет персонажа для участника-игрока
   *     tags: [Sessions]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID сессии
   *       - in: path
   *         name: participantId
   *         required: true
   *         schema:
   *           type: integer
   *         description: ID участника
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             type: object
   *             properties:
   *               character_id:
   *                 type: integer
   *                 nullable: true
   *                 description: ID персонажа (должен существовать в MySQL) или null для удаления
   *     responses:
   *       200:
   *         description: Персонаж выбран или удален
   *         content:
   *           application/json:
   *             schema:
   *               type: object
   *               properties:
   *                 message:
   *                   type: string
   *                   example: "Персонаж выбран"
   *                 character_id:
   *                   type: integer
   *                   nullable: true
   *       403:
   *         description: Персонаж не найден или нет прав
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   *       404:
   *         description: Участник не найден
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/Error'
   */
  router.put('/sessions/:id/participants/:participantId/character', authenticateToken, async (req, res) => {
    try {
      const sessionId = Number(req.params.id);
      const participantId = Number(req.params.participantId);
      const userId = req.user.userId;
      const { character_id } = req.body;

      const [participantRows] = await db.promise().query(
        `SELECT * FROM session_participants WHERE id = ? AND session_id = ? AND user_id = ? AND role = 'player'`,
        [participantId, sessionId, userId]
      );
      
      if (participantRows.length === 0) {
        return res.status(404).json({ error: 'Участник не найден или у вас нет прав' });
      }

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

      const [characterRows] = await db.promise().query(
        `SELECT * FROM characters WHERE id = ? AND user_id = ?`,
        [character_id, userId]
      );

      if (characterRows.length === 0) {
        return res.status(403).json({ error: 'Персонаж не найден. Пожалуйста, сначала синхронизируйте персонажа с сервером через /api/characters/sync' });
      }

      const character = characterRows[0];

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
