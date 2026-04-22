/**
 * Фрагменты OpenAPI для swagger-jsdoc (модуль Firebase).
 * В runtime не импортировать.
 */

/**
 * @swagger
 * /api/firebase/custom-token:
 *   post:
 *     summary: Получает Firebase custom token
 *     description: Возвращает custom token Firebase Auth для доступа к Firestore-чату.
 *     tags: [Firebase]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Токен
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 token: { type: string }
 */

module.exports = {};
