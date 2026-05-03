#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Unit-тесты для lib/server_config_utils.js (CORS и проверка имён docs/api).
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const {
  parseCorsOrigins,
  isValidDocsApiMarkdownFilename,
} = require('../lib/server_config_utils');

test('parseCorsOrigins: пустая строка и undefined дают []', () => {
  assert.deepEqual(parseCorsOrigins(''), []);
  assert.deepEqual(parseCorsOrigins(undefined), []);
});

test('parseCorsOrigins: один origin', () => {
  assert.deepEqual(parseCorsOrigins('https://app.example.com'), [
    'https://app.example.com',
  ]);
});

test('parseCorsOrigins: несколько через запятую, пробелы обрезаются', () => {
  assert.deepEqual(
    parseCorsOrigins(' https://a.test , https://b.test  ,'),
    ['https://a.test', 'https://b.test']
  );
});

test('parseCorsOrigins: пустые сегменты отбрасываются', () => {
  assert.deepEqual(parseCorsOrigins(',,'), []);
});

test('isValidDocsApiMarkdownFilename: допустимые имена', () => {
  assert.equal(isValidDocsApiMarkdownFilename('foo.md'), true);
  assert.equal(isValidDocsApiMarkdownFilename('API_v1.2.md'), true);
  assert.equal(isValidDocsApiMarkdownFilename('a-b_c.md'), true);
});

test('isValidDocsApiMarkdownFilename: отклоняет path traversal и странные символы', () => {
  assert.equal(isValidDocsApiMarkdownFilename('../etc.md'), false);
  assert.equal(isValidDocsApiMarkdownFilename('x/../y.md'), false);
  assert.equal(isValidDocsApiMarkdownFilename('file'), false);
  assert.equal(isValidDocsApiMarkdownFilename('file.txt'), false);
  assert.equal(isValidDocsApiMarkdownFilename('file .md'), false);
  assert.equal(isValidDocsApiMarkdownFilename('файл.md'), false);
});
