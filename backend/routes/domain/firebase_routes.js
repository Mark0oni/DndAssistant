const { createCustomTokenForUser } = require('../../services/firestore/admin');

/**
 * Маршруты интеграции Firebase под `/api`
 * @param {import('express').Router} router
 * @param {{
 *   authenticateToken: import('express').RequestHandler;
 *   asyncHandler: (fn: Function) => import('express').RequestHandler;
 *   ValidationError: typeof import('../../middleware/http_errors').ValidationError;
 * }} deps
 */
function registerFirebaseRoutes(router, deps) {
  const {
    db,
    authenticateToken,
    asyncHandler,
    ValidationError,
  } = deps;


  router.post(
    '/firebase/custom-token',
    authenticateToken,
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const token = await createCustomTokenForUser(db, userId);
      if (!token) {
        throw new ValidationError('Firebase Admin не настроен');
      }
      res.json({ token });
    })
  );
}

module.exports = { registerFirebaseRoutes };

