/**
 * Фрагменты OpenAPI для swagger-jsdoc (модуль операций с сессией).
 * В runtime не импортировать.
 */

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

module.exports = {};
