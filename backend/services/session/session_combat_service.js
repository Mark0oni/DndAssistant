#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Сервис боевого состояния сессии.
 */
const { runProjectionWithRetry } = require('../projections/retry');

class SessionCombatService {
  constructor({ db, projectionServices, sessionEventService } = {}) {
    this.db = db;
    this.projectionServices = projectionServices;
    this.sessionEventService = sessionEventService;
  }

  async setReady({ sessionId, userId, isReady, idempotencyKey = null }) {
    const [result] = await this.db.promise().query(
      'UPDATE session_participants SET is_ready = ? WHERE session_id = ? AND user_id = ?',
      [isReady ? 1 : 0, sessionId, userId]
    );
    if (!result || Number(result.affectedRows || 0) === 0) {
      return false;
    }
    await this.sessionEventService.appendEvent({
      sessionId,
      actorUserId: userId,
      eventType: 'participant_ready_changed',
      summary: isReady ? 'Участник готов к старту' : 'Участник снял готовность',
      payload: { isReady },
      idempotencyKey,
    });
    await this._syncProjection(sessionId);
    return true;
  }

  async updateHp({ sessionId, participantId, actorUserId, hp, idempotencyKey = null }) {
    const [updateResult] = await this.db.promise().query(
      'UPDATE session_participants SET current_hp = ? WHERE id = ? AND session_id = ?',
      [Number(hp), participantId, sessionId]
    );
    if (!updateResult || Number(updateResult.affectedRows || 0) === 0) {
      return false;
    }
    await this.sessionEventService.appendEvent({
      sessionId,
      actorUserId,
      participantId,
      eventType: 'participant_hp_changed',
      summary: `HP участника обновлен до ${Number(hp)}`,
      payload: { hp: Number(hp) },
      idempotencyKey,
    });
    await this._syncProjection(sessionId);
    return true;
  }

  async _syncProjection(sessionId) {
    await runProjectionWithRetry(
      () => this.projectionServices?.sessionProjectionService?.syncSession(sessionId),
      { tag: 'session_combat_projection' }
    );
  }
}

module.exports = { SessionCombatService };
