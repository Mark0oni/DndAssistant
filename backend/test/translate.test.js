#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты сервиса перевода текста. 
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const express = require('express');
const request = require('supertest');
const jwt = require('jsonwebtoken');
const axios = require('axios');

const { createApiRouter } = require('../routes/api');

function createMinimalDb() {
  return {
    promise() {
      return {
        async query() {
          return [[], []];
        },
      };
    },
  };
}

test.describe('POST /api/translate', () => {
  let app;
  let origPost;

  test.before(() => {
    process.env.JWT_ACCESS_SECRET = process.env.JWT_ACCESS_SECRET || 'test_translate_access';
    process.env.JWT_REFRESH_SECRET = process.env.JWT_REFRESH_SECRET || 'test_translate_refresh';
    process.env.YANDEX_TRANSLATE_API_KEY = 'test-yandex-key';

    origPost = axios.post;
    axios.post = async () => ({
      data: { translations: [{ text: 'Привет' }] },
    });

    const db = createMinimalDb();
    const router = createApiRouter(db);
    app = express();
    app.use(express.json());
    app.use('/api', router);
  });

  test.after(() => {
    axios.post = origPost;
  });

  test('returns 401 without Authorization', async () => {
    const res = await request(app)
      .post('/api/translate')
      .send({ text: 'Hello', target: 'ru' });
    assert.equal(res.status, 401);
  });

  test('returns 403 with invalid token', async () => {
    const res = await request(app)
      .post('/api/translate')
      .set('Authorization', 'Bearer invalid.token.here')
      .send({ text: 'Hello', target: 'ru' });
    assert.equal(res.status, 403);
  });

  test('returns 200 and translatedText with valid access JWT', async () => {
    const token = jwt.sign(
      { userId: 1, login: 'u1' },
      process.env.JWT_ACCESS_SECRET,
      { expiresIn: '15m' }
    );
    const res = await request(app)
      .post('/api/translate')
      .set('Authorization', `Bearer ${token}`)
      .send({ text: 'Hello', target: 'ru' });
    assert.equal(res.status, 200);
    assert.equal(res.body.translatedText, 'Привет');
  });
});
