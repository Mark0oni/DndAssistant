const crypto = require('crypto');

const MAX_INCOMING_LEN = 128;

/**
 * Задаёт `req.id` и отдаёт заголовок `X-Request-Id` (входящий заголовок — если разумный).
 * @type {import('express').RequestHandler}
 */
function requestIdMiddleware(req, res, next) {
  const incoming = req.headers['x-request-id'];
  let id;
  if (typeof incoming === 'string') {
    const t = incoming.trim();
    if (t.length > 0 && t.length <= MAX_INCOMING_LEN) id = t;
  }
  if (!id) {
    id = typeof crypto.randomUUID === 'function' ? crypto.randomUUID() : crypto.randomBytes(16).toString('hex');
  }
  req.id = id;
  res.setHeader('X-Request-Id', id);
  next();
}

module.exports = { requestIdMiddleware };
