const {
  HttpError,
  ValidationError,
  Unauthorized,
  Forbidden,
  NotFound,
} = require('./http_errors');

/**
 * Центральный обработчик ошибок API (регистрировать последним на роутере).
 */
function apiErrorHandler(err, req, res, next) {
  if (res.headersSent) {
    return next(err);
  }

  const rid = req?.id ? `request_id=${req.id} ` : '';

  if (err instanceof ValidationError) {
    return res.status(400).json({
      error: err.message,
      ...(err.details ? { details: err.details } : {}),
    });
  }
  if (err instanceof Unauthorized) {
    return res.status(401).json({ error: err.message });
  }
  if (err instanceof Forbidden) {
    return res.status(403).json({ error: err.message });
  }
  if (err instanceof NotFound) {
    return res.status(404).json({ error: err.message });
  }
  if (err instanceof HttpError) {
    const status = err.statusCode || 500;
    if (status >= 500) {
      console.error(rid, err);
      return res.status(status).json({ error: err.message || 'Ошибка сервера' });
    }
    return res.status(status).json({ error: err.message });
  }

  console.error(rid, err);
  return res.status(500).json({ error: 'Ошибка сервера' });
}

module.exports = { apiErrorHandler };
