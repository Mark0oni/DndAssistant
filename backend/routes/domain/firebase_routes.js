const fs = require('fs');
const path = require('path');

let cachedAdmin = null;

function loadServiceAccount() {
  const inlineJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
  if (inlineJson && String(inlineJson).trim().length > 0) {
    try {
      return JSON.parse(inlineJson);
    } catch (_) {
      return null;
    }
  }

  const configuredPath = process.env.FIREBASE_SERVICE_ACCOUNT_PATH;
  if (configuredPath && String(configuredPath).trim().length > 0) {
    try {
      const rawPath = String(configuredPath).trim();
      const resolved = path.isAbsolute(rawPath) ? rawPath : path.resolve(process.cwd(), rawPath);
      return JSON.parse(fs.readFileSync(resolved, 'utf8'));
    } catch (_) {
      return null;
    }
  }

  try {
    const fallback = path.resolve(process.cwd(), 'serviceAccountKey.json');
    if (fs.existsSync(fallback)) {
      return JSON.parse(fs.readFileSync(fallback, 'utf8'));
    }
  } catch (_) {}

  return null;
}

function getFirebaseAdmin() {
  if (cachedAdmin && cachedAdmin.apps && cachedAdmin.apps.length > 0) return cachedAdmin;
  const serviceAccount = loadServiceAccount();
  if (!serviceAccount) return null;
  try {
    // eslint-disable-next-line global-require
    const admin = require('firebase-admin');
    cachedAdmin = admin;
    if (admin.apps.length === 0) {
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
      });
    }
    return admin;
  } catch (_) {
    return null;
  }
}

/**
 * Маршруты интеграции Firebase под `/api`.
 * @param {import('express').Router} router
 * @param {{
 *   authenticateToken: import('express').RequestHandler;
 *   asyncHandler: (fn: Function) => import('express').RequestHandler;
 *   ValidationError: typeof import('../../middleware/http_errors').ValidationError;
 * }} deps
 */
function registerFirebaseRoutes(router, deps) {
  const {
    authenticateToken,
    asyncHandler,
    ValidationError,
  } = deps;


  router.post(
    '/firebase/custom-token',
    authenticateToken,
    asyncHandler(async (req, res) => {
      const admin = getFirebaseAdmin();
      if (!admin) {
        throw new ValidationError('Firebase Admin не настроен');
      }

      const userId = req.user.userId;
      const uid = `u_${userId}`;
      const token = await admin.auth().createCustomToken(uid, { userId });
      res.json({ token });
    })
  );
}

module.exports = { registerFirebaseRoutes };

