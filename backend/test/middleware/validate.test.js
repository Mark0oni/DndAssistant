#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты middleware/validate.js
 */

const test = require('node:test');
const assert = require('node:assert/strict');
const Joi = require('joi');

const {
  validateBody,
  validateParams,
  requireRefreshTokenPresent,
} = require('../../middleware/validate');

test('validateBody: записывает req.validated при успехе', () => {
  const schema = Joi.object({ name: Joi.string().required() });
  const mw = validateBody(schema);
  const req = { body: { name: 'Ada' } };
  let nextErr;
  mw(req, {}, (e) => {
    nextErr = e;
  });
  assert.equal(nextErr, undefined);
  assert.deepEqual(req.validated, { name: 'Ada' });
});

test('validateBody: ValidationError при невалидном теле', () => {
  const schema = Joi.object({ age: Joi.number().integer().required() });
  const mw = validateBody(schema);
  const req = { body: {} };
  let nextErr;
  mw(req, {}, (e) => {
    nextErr = e;
  });
  assert.equal(nextErr?.statusCode, 400);
  assert.ok(Array.isArray(nextErr?.details));
});

test('validateParams: записывает req.validatedParams', () => {
  const schema = Joi.object({ id: Joi.number().integer().required() });
  const mw = validateParams(schema);
  const req = { params: { id: '42' } };
  let nextErr;
  mw(req, {}, (e) => {
    nextErr = e;
  });
  assert.equal(nextErr, undefined);
  assert.deepEqual(req.validatedParams, { id: 42 });
});

test('requireRefreshTokenPresent: 401 если токена нет', () => {
  let nextErr;
  requireRefreshTokenPresent({ body: {} }, {}, (e) => {
    nextErr = e;
  });
  assert.equal(nextErr?.statusCode, 401);
});

test('requireRefreshTokenPresent: ок если refreshToken непустой', () => {
  let nextErr;
  requireRefreshTokenPresent({ body: { refreshToken: 'x' } }, {}, (e) => {
    nextErr = e;
  });
  assert.equal(nextErr, undefined);
});
