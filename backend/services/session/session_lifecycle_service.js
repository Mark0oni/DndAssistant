#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Сервис жизненного цикла сессии и режимов.
 */
const { runProjectionWithRetry } = require('../projections/retry');

class SessionLifecycleService {
  constructor({ db, projectionServices, sessionEventService } = {}) {
    this.db = db;
    this.projectionServices = projectionServices;
    this.sessionEventService = sessionEventService;
    this._hasModeColumn = null;
  }

  async updateMode({ sessionId, actorUserId, mode, idempotencyKey = null }) {
    const hasModeColumn = await this._detectModeColumn();
    if (hasModeColumn) {
      await this.db.promise().query(
        `
        UPDATE sessions
        SET mode = ?
        WHERE id = ?
        `,
        [mode, sessionId]
      );
    }

    await this.sessionEventService.appendEvent({
      sessionId,
      actorUserId,
      eventType: 'session_mode_changed',
      summary: `Режим сессии изменен на ${mode}`,
      payload: { mode },
      idempotencyKey,
    });
    await this._syncProjection(sessionId);
  }

  async startSession({ sessionId, actorUserId, idempotencyKey = null }) {
    const hasModeColumn = await this._detectModeColumn();
    if (hasModeColumn) {
      await this.db.promise().query(
        `
        UPDATE sessions
        SET mode = 'active', is_active = 1, current_round = 1
        WHERE id = ?
        `,
        [sessionId]
      );
    } else {
      await this.db.promise().query(
        `
        UPDATE sessions
        SET is_active = 1, current_round = 1
        WHERE id = ?
        `,
        [sessionId]
      );
    }
    await this.sessionEventService.appendEvent({
      sessionId,
      actorUserId,
      eventType: 'session_started',
      summary: 'Мастер запустил сессию',
      payload: { state: 'active' },
      idempotencyKey,
    });
    await this._syncProjection(sessionId);
  }

  async finishSession({ sessionId, actorUserId, idempotencyKey = null }) {
    const hasModeColumn = await this._detectModeColumn();
    if (hasModeColumn) {
      await this.db.promise().query(
        `
        UPDATE sessions
        SET mode = 'ended', is_active = 0
        WHERE id = ?
        `,
        [sessionId]
      );
    } else {
      await this.db.promise().query(
        `
        UPDATE sessions
        SET is_active = 0
        WHERE id = ?
        `,
        [sessionId]
      );
    }
    await this.sessionEventService.appendEvent({
      sessionId,
      actorUserId,
      eventType: 'session_finished',
      summary: 'Сессия завершена мастером',
      payload: { state: 'ended' },
      idempotencyKey,
    });
    await this._syncProjection(sessionId);
  }

  async _syncProjection(sessionId) {
    await runProjectionWithRetry(
      () => this.projectionServices?.sessionProjectionService?.syncSession(sessionId),
      { tag: 'session_lifecycle_projection' }
    );
  }

  async _detectModeColumn() {
    if (typeof this._hasModeColumn === 'boolean') {
      return this._hasModeColumn;
    }
    const [rows] = await this.db.promise().query(
      `
      SELECT 1
      FROM information_schema.columns
      WHERE table_schema = DATABASE()
        AND table_name = 'sessions'
        AND column_name = 'mode'
      LIMIT 1
      `
    );
    this._hasModeColumn = rows.length > 0;
    return this._hasModeColumn;
  }
}

module.exports = { SessionLifecycleService };
