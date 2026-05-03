#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты services/projections/retry.js
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const { runProjectionWithRetry } = require('../../../services/projections/retry');

const silentLogger = {
  warn() {},
  error() {},
};

test('runProjectionWithRetry: успех с первой попытки', async () => {
  let calls = 0;
  const ok = await runProjectionWithRetry(
    async () => {
      calls += 1;
    },
    { attempts: 3, baseDelayMs: 1, logger: silentLogger }
  );
  assert.equal(ok, true);
  assert.equal(calls, 1);
});

test('runProjectionWithRetry: повтор после ошибки, затем успех', async () => {
  let calls = 0;
  const ok = await runProjectionWithRetry(
    async () => {
      calls += 1;
      if (calls < 2) throw new Error('transient');
    },
    { attempts: 4, baseDelayMs: 1, logger: silentLogger, tag: 't' }
  );
  assert.equal(ok, true);
  assert.equal(calls, 2);
});

test('runProjectionWithRetry: false после исчерпания попыток', async () => {
  let calls = 0;
  const ok = await runProjectionWithRetry(
    async () => {
      calls += 1;
      throw new Error('always');
    },
    { attempts: 2, baseDelayMs: 1, logger: silentLogger }
  );
  assert.equal(ok, false);
  assert.equal(calls, 2);
});
