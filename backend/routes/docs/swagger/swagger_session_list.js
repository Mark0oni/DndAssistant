/**
 * Фрагменты OpenAPI для swagger-jsdoc (модуль списков сессий).
 * В runtime не импортировать.
 */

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
   */

module.exports = {};
