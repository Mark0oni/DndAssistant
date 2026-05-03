#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты middleware/async_handler.js
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const { asyncHandler } = require('../../middleware/async_handler');

test('успешный async-обработчик вызывает next через цепочку без ошибки', async () => {
  let ran = false;
  const mw = asyncHandler(async (_req, _res, next) => {
    ran = true;
    next();
  });
  await new Promise((resolve, reject) => {
    mw({}, {}, (err) => {
      if (err) reject(err);
      else resolve();
    });
  });
  assert.equal(ran, true);
});

test('отклонение Promise передаётся в next(err)', async () => {
  const mw = asyncHandler(async () => {
    throw new Error('boom');
  });
  const err = await new Promise((resolve) => {
    mw({}, {}, resolve);
  });
  assert.ok(err instanceof Error);
  assert.equal(err.message, 'boom');
});
