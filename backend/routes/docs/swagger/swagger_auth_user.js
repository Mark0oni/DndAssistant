/**
 * Фрагменты OpenAPI для swagger-jsdoc (модуль auth и профиль пользователя).
 * В runtime не импортировать.
 */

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
   *               - email
   *             properties:
   *               username:
   *                 type: string
   *                 description: Новый логин пользователя (максимум 50 символов)
   *               email:
   *                 type: string
   *                 format: email
   *                 description: Email аккаунта (нормализуется до нижнего регистра)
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
   *                 minLength: 10
   *                 description: Новый пароль пользователя (минимум 10 символов)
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
   *                 minLength: 10
   *                 description: Пароль пользователя (минимум 10 символов)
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
   *                 description: Refresh токен для удаления (необязателен)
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

  /**
   * @swagger
   * /api/logout-all:
   *   post:
   *     summary: Выход со всех устройств
   *     description: Ревокает все refresh-сессии пользователя.
   *     tags: [Auth]
   *     security:
   *       - bearerAuth: []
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
   *                   example: "Успешный выход со всех устройств"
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
   */

  /**
   * @swagger
   * /api/auth-sessions:
   *   get:
   *     summary: Список активных устройств (refresh-сессий)
   *     tags: [Auth]
   *     security:
   *       - bearerAuth: []
   *     responses:
   *       200:
   *         description: Список активных сессий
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
   *                       id: { type: string }
   *                       created_at: { type: string }
   *                       last_used_at: { type: string, nullable: true }
   *                       rotated_at: { type: string, nullable: true }
   *                       user_agent: { type: string, nullable: true }
   *                       ip: { type: string, nullable: true }
   */

  /**
   * @swagger
   * /api/auth-sessions/{id}:
   *   delete:
   *     summary: Выйти с конкретного устройства (refresh-сессии)
   *     tags: [Auth]
   *     security:
   *       - bearerAuth: []
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: string
   *     responses:
   *       200:
   *         description: Сессия завершена
   */

module.exports = {};
