class HttpError extends Error {
  /**
   * Базовая HTTP-ошибка приложения.
   * @param {string} message
   * @param {number} statusCode
   * @param {{ details?: unknown }} [options]
   */
  constructor(message, statusCode = 500, options = {}) {
    super(message);
    this.name = this.constructor.name;
    this.statusCode = statusCode;
    this.details = options.details;
    Error.captureStackTrace?.(this, this.constructor);
  }
}

class ValidationError extends HttpError {
  constructor(message, details) {
    super(message, 400, { details });
  }
}

class Unauthorized extends HttpError {
  constructor(message = 'Unauthorized') {
    super(message, 401);
  }
}

class Forbidden extends HttpError {
  constructor(message = 'Forbidden') {
    super(message, 403);
  }
}

class NotFound extends HttpError {
  constructor(message = 'Not found') {
    super(message, 404);
  }
}

module.exports = {
  HttpError,
  ValidationError,
  Unauthorized,
  Forbidden,
  NotFound,
};
