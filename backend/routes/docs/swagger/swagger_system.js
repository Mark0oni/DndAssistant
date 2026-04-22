/**
 * Фрагменты OpenAPI для swagger-jsdoc (модуль system: presence, translate).
 * В runtime не импортировать.
 */

/**
 * @swagger
 * /api/presence/ping:
 *   post:
 *     summary: Обновляет метку активности пользователя
 *     tags: [User]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Активность обновлена
 *
 * /api/translate:
 *   post:
 *     summary: Переводит текст через Yandex Translate
 *     tags: [Translation]
 *     security:
 *       - bearerAuth: []
 */

module.exports = {};
