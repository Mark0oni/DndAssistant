#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Контракт JSON-ответов центрального apiErrorHandler
 */

const test = require('node:test');
const assert = require('node:assert/strict');
const express = require('express');
const request = require('supertest');

const { apiErrorHandler } = require('../middleware/error_handler');
const {
  ValidationError,
  Unauthorized,
  Forbidden,
  NotFound,
  HttpError,
} = require('../middleware/http_errors');

function makeApp(routeFn) {
  const app = express();
  app.get('/probe', routeFn);
  app.use(apiErrorHandler);
  return app;
}

test('ValidationError даёт 400 и поле details', async () => {
  const app = makeApp((_req, _res, next) => next(new ValidationError('bad', { field: 'x' })));
  const res = await request(app).get('/probe').expect(400);
  assert.equal(res.body.error, 'bad');
  assert.deepEqual(res.body.details, { field: 'x' });
});

test('Unauthorized даёт 401', async () => {
  const app = makeApp((_req, _res, next) => next(new Unauthorized()));
  const res = await request(app).get('/probe').expect(401);
  assert.equal(typeof res.body.error, 'string');
});

test('Forbidden даёт 403', async () => {
  const app = makeApp((_req, _res, next) => next(new Forbidden('Нет')));
  const res = await request(app).get('/probe').expect(403);
  assert.equal(res.body.error, 'Нет');
});

test('NotFound даёт 404', async () => {
  const app = makeApp((_req, _res, next) => next(new NotFound('x')));
  const res = await request(app).get('/probe').expect(404);
  assert.equal(res.body.error, 'x');
});

test('HttpError 418 даёт 418', async () => {
  const app = makeApp((_req, _res, next) => next(new HttpError('нет', 418)));
  await request(app).get('/probe').expect(418);
});

test('неизвестная ошибка даёт 500', async () => {
  const app = makeApp((_req, _res, next) => next(new Error('внутреннее')));
  await request(app).get('/probe').expect(500);
});
