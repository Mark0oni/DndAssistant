const { ValidationError, Unauthorized } = require('./http_errors');

const defaultValidateOptions = {
  abortEarly: false,
  stripUnknown: true,
};

function formatJoiMessage(err) {
  return err.details.map((d) => d.message.replace(/"/g, '')).join('; ');
}

/**
 * Валидация `req.body` по схеме Joi.
 * @param {import('joi').ObjectSchema} schema
 * @returns {import('express').RequestHandler}
 */
function validateBody(schema) {
  return (req, res, next) => {
    const { error, value } = schema.validate(req.body, defaultValidateOptions);
    if (error) {
      return next(new ValidationError(formatJoiMessage(error), error.details));
    }
    req.validated = value;
    next();
  };
}

/**
 * Валидация `req.params` по схеме Joi.
 * @param {import('joi').ObjectSchema} schema
 * @returns {import('express').RequestHandler}
 */
function validateParams(schema) {
  return (req, res, next) => {
    const { error, value } = schema.validate(req.params, defaultValidateOptions);
    if (error) {
      return next(new ValidationError(formatJoiMessage(error), error.details));
    }
    req.validatedParams = value;
    next();
  };
}

/** Как раньше: 401, если refresh-токен не передан (до Joi). */
function requireRefreshTokenPresent(req, res, next) {
  const t = req.body?.refreshToken;
  if (t === undefined || t === null || t === '') {
    return next(new Unauthorized('Токен не предоставлен'));
  }
  next();
}

module.exports = {
  validateBody,
  validateParams,
  requireRefreshTokenPresent,
};
