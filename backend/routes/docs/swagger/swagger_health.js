/**
 * Фрагменты OpenAPI для swagger-jsdoc (модуль health).
 * В runtime не импортировать.
 */

/**
 * @swagger
 * /api/health:
 *   get:
 *     summary: Проверка доступности API и БД
 *     description: В production возвращает только ok/dbOk. Вне production — список отсутствующих таблиц.
 *     tags: [Health]
 *     responses:
 *       200:
 *         description: Состояние сервиса
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 ok: { type: boolean }
 *                 dbOk: { type: boolean }
 *                 dbName: { type: string }
 *                 missingTables:
 *                   type: array
 *                   items: { type: string }
 *       500:
 *         description: Ошибка БД или конфигурации
 */

module.exports = {};
