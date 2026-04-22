/**
 * Фрагменты OpenAPI для swagger-jsdoc (модуль персонажей и привязка к сессии).
 * В runtime не импортировать.
 */

/**
 * @swagger
 * /api/characters/sync:
 *   post:
 *     summary: Синхронизирует персонажа с сервером
 *     tags: [Characters]
 *     security:
 *       - bearerAuth: []
 *
 * /api/characters/{id}:
 *   get:
 *     summary: Получает персонажа по идентификатору
 *     tags: [Characters]
 *     security:
 *       - bearerAuth: []
 *
 * /api/sessions/{id}/participants/{participantId}/character:
 *   put:
 *     summary: Назначает персонажа участнику-игроку или снимает его
 *     tags: [Sessions]
 *     security:
 *       - bearerAuth: []
 */

module.exports = {};
