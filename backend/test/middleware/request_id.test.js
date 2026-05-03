#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты middleware/request_id.js
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const { requestIdMiddleware } = require('../../middleware/request_id');

function run(reqOverrides = {}) {
  const req = { headers: {}, ...reqOverrides };
  const headers = {};
  const res = {
    setHeader(name, value) {
      headers[name] = value;
    },
  };
  let nextCalls = 0;
  requestIdMiddleware(req, res, () => {
    nextCalls += 1;
  });
  return { req, res, headers, nextCalls };
}

test('проставляет req.id и заголовок X-Request-Id', () => {
  const { req, headers, nextCalls } = run();
  assert.equal(nextCalls, 1);
  assert.equal(typeof req.id, 'string');
  assert.ok(req.id.length > 0);
  assert.equal(headers['X-Request-Id'], req.id);
});

test('принимает входящий x-request-id если длина <= 128', () => {
  const id = 'trace-abc';
  const { req, headers } = run({ headers: { 'x-request-id': `  ${id}  ` } });
  assert.equal(req.id, id);
  assert.equal(headers['X-Request-Id'], id);
});

test('игнорирует слишком длинный x-request-id и генерирует новый', () => {
  const long = 'x'.repeat(129);
  const { req } = run({ headers: { 'x-request-id': long } });
  assert.notEqual(req.id, long);
  assert.ok(req.id.length >= 16);
});

test('игнорирует нестроковый заголовок', () => {
  const { req } = run({ headers: { 'x-request-id': ['a', 'b'] } });
  assert.ok(typeof req.id === 'string' && req.id.length >= 16);
});
