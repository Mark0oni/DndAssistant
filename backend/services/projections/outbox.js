#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Очередь проекций в Firestore.
 */

async function ensureProjectionOutboxTable(db) {
  if (!db) return;
  await db.promise().query(`
    CREATE TABLE IF NOT EXISTS projection_outbox (
      id BIGINT AUTO_INCREMENT PRIMARY KEY,
      task_type VARCHAR(64) NOT NULL,
      payload_json JSON NOT NULL,
      status VARCHAR(16) NOT NULL DEFAULT 'pending',
      attempts INT NOT NULL DEFAULT 0,
      available_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
      last_error TEXT NULL,
      created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
      INDEX idx_projection_outbox_status_available (status, available_at)
    )
  `);
}

async function enqueueProjectionTask(db, taskType, payload) {
  if (!db || !taskType) return;
  await ensureProjectionOutboxTable(db);
  await db.promise().query(
    `
    INSERT INTO projection_outbox (task_type, payload_json, status, attempts, available_at)
    VALUES (?, CAST(? AS JSON), 'pending', 0, NOW())
    `,
    [taskType, JSON.stringify(payload || {})]
  );
}

async function drainProjectionOutbox({
  db,
  projectionServices,
  limit = 20,
  logger = console,
} = {}) {
  if (!db || !projectionServices) return 0;
  await ensureProjectionOutboxTable(db);
  const [rows] = await db.promise().query(
    `
    SELECT id, task_type, payload_json, attempts
    FROM projection_outbox
    WHERE status = 'pending' AND available_at <= NOW()
    ORDER BY id ASC
    LIMIT ?
    `,
    [Math.max(1, Number(limit) || 20)]
  );
  let processed = 0;
  for (const row of rows) {
    const taskId = Number(row.id);
    const taskType = String(row.task_type || '');
    const attempts = Number(row.attempts || 0);
    const payload = _normalizePayload(row.payload_json);
    try {
      await _runTask(taskType, payload, projectionServices);
      await db.promise().query(
        `UPDATE projection_outbox SET status = 'done', updated_at = NOW() WHERE id = ?`,
        [taskId]
      );
      processed += 1;
    } catch (error) {
      const nextAttempts = attempts + 1;
      const delayMinutes = Math.min(60, Math.max(1, 2 ** Math.min(nextAttempts, 6)));
      const terminal = nextAttempts >= 8;
      await db.promise().query(
        `
        UPDATE projection_outbox
        SET attempts = ?, last_error = ?, status = ?, available_at = DATE_ADD(NOW(), INTERVAL ? MINUTE), updated_at = NOW()
        WHERE id = ?
        `,
        [
          nextAttempts,
          String(error?.message || error || 'projection task failed').slice(0, 2000),
          terminal ? 'failed' : 'pending',
          delayMinutes,
          taskId,
        ]
      );
      if (terminal) {
        logger.error('[projection_outbox_failed]', taskType, payload, error?.message || error);
      }
    }
  }
  return processed;
}

function _normalizePayload(raw) {
  if (!raw) return {};
  if (typeof raw === 'object') return raw;
  try {
    return JSON.parse(String(raw));
  } catch (_) {
    return {};
  }
}

async function _runTask(taskType, payload, projectionServices) {
  switch (taskType) {
    case 'user_reconcile': {
      const userId = Number(payload.userId);
      if (!Number.isFinite(userId) || userId <= 0) return;
      await projectionServices.friendProjectionService.syncFriendListForUser(userId);
      await projectionServices.notificationProjectionService.syncNotificationsForUser(userId);
      await projectionServices.sessionProjectionService.syncUserSessionCards(userId);
      return;
    }
    case 'relationship_reconcile': {
      const a = Number(payload.userIdA);
      const b = Number(payload.userIdB);
      if (!Number.isFinite(a) || !Number.isFinite(b) || a <= 0 || b <= 0) return;
      await projectionServices.friendProjectionService.syncRelationship(a, b);
      await projectionServices.notificationProjectionService.syncNotificationsForUser(a);
      await projectionServices.notificationProjectionService.syncNotificationsForUser(b);
      await projectionServices.sessionProjectionService.syncUserSessionCards(a);
      await projectionServices.sessionProjectionService.syncUserSessionCards(b);
      return;
    }
    default:
      return;
  }
}

module.exports = {
  ensureProjectionOutboxTable,
  enqueueProjectionTask,
  drainProjectionOutbox,
};
