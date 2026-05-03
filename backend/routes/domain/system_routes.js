const axios = require('axios');

/**
 * Системные маршруты API: presence, translate.
 * @param {import('express').Router} router
 * @param {{
 *   db: import('mysql2').Pool;
 *   projectionServices: object;
 *   authenticateToken: import('express').RequestHandler;
 *   asyncHandler: (fn: Function) => import('express').RequestHandler;
 *   validateBody: (schema: object) => import('express').RequestHandler;
 *   translateBodySchema: object;
 *   translateLimiter: import('express').RequestHandler;
 * }} deps
 */
function registerSystemRoutes(router, deps) {
  const {
    db,
    projectionServices,
    authenticateToken,
    asyncHandler,
    validateBody,
    translateBodySchema,
    translateLimiter,
  } = deps;

  router.post(
    '/presence/ping',
    authenticateToken,
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const sid = req.user?.sid;
      if (sid) {
        await db.promise().query(
          'UPDATE auth_sessions SET last_used_at = NOW() WHERE id = ? AND user_id = ? AND revoked_at IS NULL',
          [sid, userId]
        );
      }
      try {
        await projectionServices.friendProjectionService.syncUserAndFriends(userId);
      } catch (error) {
        console.error('[presence_projection]', error?.message || error);
      }
      res.json({ ok: true });
    })
  );

  router.post(
    '/translate',
    translateLimiter,
    authenticateToken,
    validateBody(translateBodySchema),
    asyncHandler(async (req, res) => {
      const { text, target } = req.validated;

      const yandexApiKey = process.env.YANDEX_TRANSLATE_API_KEY;
      if (!yandexApiKey) {
        return res.status(500).json({
          error: 'Сервис перевода не настроен. Обратитесь к администратору.',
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
              Authorization: `Api-Key ${yandexApiKey}`,
            },
            timeout: 10000,
          }
        );

        if (response.data && response.data.translations && response.data.translations.length > 0) {
          const translatedText = response.data.translations[0].text;
          return res.json({ translatedText });
        }
        throw new Error('Неожиданный формат ответа от Yandex Translate');
      } catch (apiError) {
        if (apiError.response) {
          const status = apiError.response.status;

          if (status === 401 || status === 403) {
            return res.status(500).json({
              error: 'Неверный API ключ Yandex Translate. Проверьте настройки.',
            });
          }

          if (status === 429) {
            return res.status(429).json({
              error: 'Превышен лимит запросов к сервису перевода. Попробуйте позже.',
            });
          }

          return res.status(500).json({
            error: 'Ошибка при обращении к сервису перевода',
          });
        }

        return res.status(500).json({
          error: 'Ошибка при переводе текста. Попробуйте позже.',
        });
      }
    })
  );
}

module.exports = { registerSystemRoutes };
