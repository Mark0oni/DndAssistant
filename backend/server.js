#!/usr/bin/env node
/* eslint-disable no-console */
/**
 * Точка входа сервера.
 */

const fs = require('fs');
const path = require('path');
const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');
const helmet = require('helmet');
const swaggerUi = require('swagger-ui-express');
require('dotenv').config();

const { createApiRouter } = require('./routes/api');
const { createProjectionServices } = require('./services/projections/create_projection_services');
const { drainProjectionOutbox } = require('./services/projections/outbox');
const swaggerSpec = require('./swagger');
const { requestIdMiddleware } = require('./middleware/request_id');
const { runMigrations } = require('./scripts/migrate');
const {
  parseCorsOrigins,
  isValidDocsApiMarkdownFilename,
} = require('./lib/server_config_utils');

const app = express();

app.use(requestIdMiddleware);

const trustProxyEnabled =
  process.env.TRUST_PROXY === '1' || process.env.TRUST_PROXY === 'true';
if (trustProxyEnabled) {
  app.set('trust proxy', 1);
}

// Стандартный CSP из Helmet может ломать Swagger UI (пустой экран),
// поэтому для API отключаем CSP глобально.
app.use(
  helmet({
    contentSecurityPolicy: false,
    // В некоторых браузерах Swagger UI не рендерится при включенных COOP/CORP.
    crossOriginOpenerPolicy: false,
    crossOriginResourcePolicy: false,
  })
);

const requireEnv = (name) => {
  const v = process.env[name];
  if (!v || String(v).trim().length === 0) {
    console.error(`Missing required env: ${name}`);
    process.exit(1);
  }
  return v;
};

// Базовые обязательные переменные окружения
requireEnv('DB_HOST');
requireEnv('DB_USER');
requireEnv('DB_NAME');
requireEnv('JWT_ACCESS_SECRET');
requireEnv('JWT_REFRESH_SECRET');

// В production не стартуем без обязательных внешних настроек.
if (process.env.NODE_ENV === 'production') {
  requireEnv('CORS_ORIGINS');
  requireEnv('YANDEX_TRANSLATE_API_KEY');
}

const corsOrigins = parseCorsOrigins(process.env.CORS_ORIGINS);
app.use(
  cors({
    origin: (origin, callback) => {
      // Небраузерные клиенты / curl / same-origin
      if (!origin) return callback(null, true);

      // В dev-режиме без списка origin разрешаем все.
      if (corsOrigins.length === 0) return callback(null, true);

      if (corsOrigins.includes(origin)) return callback(null, true);
      return callback(new Error('Not allowed by CORS'));
    },
  })
);
app.use(express.json({ limit: '2mb' }));
app.use(express.urlencoded({ extended: true, limit: '2mb' }));

const db = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASS,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  enableKeepAlive: true,
});

app.use('/api', createApiRouter(db));

const projectionServices = createProjectionServices({ db });
let projectionOutboxTimer = null;
const projectionOutboxIntervalMs = Number(process.env.PROJECTION_OUTBOX_INTERVAL_MS || 15000);

const runProjectionOutboxTick = async () => {
  try {
    const processed = await drainProjectionOutbox({
      db,
      projectionServices,
      limit: 50,
      logger: console,
    });
    if (processed > 0) {
      console.log(`[projection_outbox] processed=${processed}`);
    }
  } catch (error) {
    console.error('[projection_outbox_tick]', error?.message || error);
  }
};

// Текстовое описание REST (Markdown), отдельно от OpenAPI/Swagger.
const docsApiDir = path.join(__dirname, 'docs', 'api');
app.get('/docs/api', (req, res) => {
  if (!fs.existsSync(docsApiDir)) {
    return res.type('text/plain; charset=utf-8').send('Каталог docs/api не найден');
  }
  const names = fs
    .readdirSync(docsApiDir)
    .filter((f) => f.endsWith('.md') && f !== 'README.md')
    .sort();
  const indexMd = path.join(docsApiDir, 'README.md');
  const indexNote = fs.existsSync(indexMd)
    ? '<p>Содержание: см. также <a href="/docs/api/README.md">README.md</a>.</p>'
    : '';
  const lis = names
    .map(
      (f) =>
        `<li><a href="/docs/api/${encodeURIComponent(f)}">${f}</a></li>`
    )
    .join('\n');
  res.type('text/html; charset=utf-8').send(
    `<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"/><title>Описание API</title></head><body>` +
      `<h1>Описание REST API (не Swagger)</h1>` +
      `<p>Интерактивная спецификация OpenAPI: <a href="/api-docs">/api-docs</a> (в production по умолчанию отключена).</p>` +
      indexNote +
      `<ul>${lis}</ul></body></html>`
  );
});
app.get('/docs/api/:file', (req, res) => {
  const f = req.params.file;
  if (!isValidDocsApiMarkdownFilename(f)) {
    return res.status(400).type('text/plain; charset=utf-8').send('Недопустимое имя файла');
  }
  const abs = path.join(docsApiDir, f);
  if (!abs.startsWith(docsApiDir)) {
    return res.status(400).end();
  }
  if (!fs.existsSync(abs)) {
    return res.status(404).type('text/plain; charset=utf-8').send('Не найдено');
  }
  res.type('text/markdown; charset=utf-8');
  res.send(fs.readFileSync(abs, 'utf8'));
});

// В dev Swagger включен, в production выключен.
const isProduction = process.env.NODE_ENV === 'production';
if (!isProduction) {
  app.use(
    '/api-docs',
    swaggerUi.serve,
    swaggerUi.setup(swaggerSpec, {
      customCss: '.swagger-ui .topbar { display: none }',
      customSiteTitle: 'D&D Assistant API Documentation',
    })
  );
}

const PORT = process.env.PORT || 3000;

async function startServer() {
  try {
    await runMigrations();
  } catch (err) {
    console.error('Не удалось применить миграции БД:', err?.message || err);
    process.exit(1);
  }

  app.listen(PORT, () => {
    const nodeEnv = process.env.NODE_ENV || 'development';
    const dbHost = process.env.DB_HOST;
    const dbName = process.env.DB_NAME;
    const dbUser = process.env.DB_USER;

    console.log(`Сервер запущен на порту ${PORT}`);
    console.log(`Окружение: ${nodeEnv}`);
    console.log(`База данных: 
    host=${dbHost}
    name=${dbName}
    user=${dbUser}
  `);

    db.promise()
      .query('SELECT DATABASE() AS db_name, NOW() AS server_time')
      .then(([rows]) => {
        const info = rows && rows[0] ? rows[0] : {};
        console.log(`Подключение к БД: успешно (${info.db_name || dbName})`);
      })
      .catch((err) => {
        console.error('Подключение к БД: ошибка');
        console.error(String(err?.message || err));
      });

    if (!isProduction) {
      console.log(`Swagger UI: http://localhost:${PORT}/api-docs`);
    } else {
      console.log('Swagger UI отключен в production');
    }

    runProjectionOutboxTick();
    projectionOutboxTimer = setInterval(
      runProjectionOutboxTick,
      Math.max(5000, projectionOutboxIntervalMs)
    );
  });
}

startServer();

const stopProjectionOutboxWorker = () => {
  if (projectionOutboxTimer) {
    clearInterval(projectionOutboxTimer);
    projectionOutboxTimer = null;
  }
};

process.on('SIGINT', stopProjectionOutboxWorker);
process.on('SIGTERM', stopProjectionOutboxWorker);
