/**
 * Фрагменты OpenAPI для swagger-jsdoc (модуль друзей).
 * В runtime не импортировать.
 */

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

module.exports = {};
