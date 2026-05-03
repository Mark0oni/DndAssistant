#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты middleware/http_errors.js
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const {
  HttpError,
  ValidationError,
  Unauthorized,
  Forbidden,
  NotFound,
} = require('../../middleware/http_errors');

test('HttpError хранит statusCode и details', () => {
  const e = new HttpError('msg', 418, { details: { a: 1 } });
  assert.equal(e.statusCode, 418);
  assert.equal(e.message, 'msg');
  assert.deepEqual(e.details, { a: 1 });
  assert.ok(e instanceof Error);
});

test('ValidationError — 400 и details', () => {
  const e = new ValidationError('bad', [{ path: ['x'] }]);
  assert.equal(e.statusCode, 400);
  assert.deepEqual(e.details, [{ path: ['x'] }]);
});

test('Unauthorized — 401 по умолчанию', () => {
  const e = new Unauthorized();
  assert.equal(e.statusCode, 401);
});

test('Forbidden — 403', () => {
  assert.equal(new Forbidden().statusCode, 403);
});

test('NotFound — 404', () => {
  assert.equal(new NotFound().statusCode, 404);
});
