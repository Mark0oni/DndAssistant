#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Сервис событий онлайн-сессии.
 * Хранит структурированные события в SQL и дублирует их в журнал сессии.
 */
const { runProjectionWithRetry } = require('../projections/retry');

class SessionEventService {
  constructor({ db, projectionServices } = {}) {
    this.db = db;
    this.projectionServices = projectionServices;
    this._eventTableEnsured = false;
    this._journalAuthorColumn = null;
    this._journalTextColumn = null;
    /** @type {Set<string>|null} */
    this._journalColumnsLower = null;
  }

  async appendEvent({
    sessionId,
    actorUserId = null,
    participantId = null,
    eventType,
    summary,
    payload = {},
    idempotencyKey = null,
  }) {
    if (!this.db) {
      return { id: null, duplicate: false };
    }
    await this._ensureEventTable();
    if (idempotencyKey) {
      const [dupRows] = await this.db.promise().query(
        `
        SELECT id
        FROM session_events
        WHERE session_id = ? AND idempotency_key = ?
        LIMIT 1
        `,
        [sessionId, idempotencyKey]
      );
      if (dupRows.length > 0) {
        return { id: Number(dupRows[0].id), duplicate: true };
      }
    }

    const safeSummary = String(summary || '').trim() || 'Системное событие сессии';
    const safePayload = JSON.stringify(payload || {});
    const [insertResult] = await this.db.promise().query(
      `
      INSERT INTO session_events
      (session_id, actor_user_id, participant_id, event_type, summary, payload_json, idempotency_key, created_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, NOW())
      `,
      [
        sessionId,
        actorUserId == null ? null : Number(actorUserId),
        participantId == null ? null : Number(participantId),
        String(eventType),
        safeSummary,
        safePayload,
        idempotencyKey || null,
      ]
    );

    try {
      await this._insertJournalMirror({
        sessionId,
        actorUserId,
        eventType,
        summary: safeSummary,
        payload,
      });
    } catch (error) {
      console.error('[session_event_journal_mirror]', error?.message || error);
    }

    return { id: Number(insertResult.insertId || 0), duplicate: false };
  }

  async _insertJournalMirror({ sessionId, actorUserId, eventType, summary, payload }) {
    const payloadPreview = JSON.stringify(payload || {});
    const description = payloadPreview.length > 2500
      ? `${summary}\n\n${payloadPreview.slice(0, 2500)}...`
      : `${summary}\n\n${payloadPreview}`;
    await this._insertJournalMirrorWithDetectedColumns({
      sessionId,
      actorUserId,
      eventType,
      description,
    });
    await runProjectionWithRetry(
      () => this.projectionServices?.journalProjectionService?.syncSessionJournal(sessionId),
      { tag: 'session_event_projection' }
    );
  }

  async _insertJournalMirrorWithDetectedColumns({
    sessionId,
    actorUserId,
    eventType,
    description,
  }) {
    let authorColumn = await this._detectJournalAuthorColumn();
    let textColumn = await this._detectJournalTextColumn();
    if (!textColumn) return;
    try {
      await this._insertJournalRow({
        sessionId,
        actorUserId,
        eventType,
        description,
        authorColumn,
        textColumn,
      });
    } catch (error) {
      const code = error?.code ? String(error.code) : '';
      if (code !== 'ER_BAD_FIELD_ERROR') {
        throw error;
      }
      // На случай дрейфа схемы сбрасываем кэш колонок и пробуем один раз заново.
      this._journalColumnsLower = null;
      this._journalAuthorColumn = null;
      this._journalTextColumn = null;
      authorColumn = await this._detectJournalAuthorColumn();
      textColumn = await this._detectJournalTextColumn();
      if (!textColumn) return;
      await this._insertJournalRow({
        sessionId,
        actorUserId,
        eventType,
        description,
        authorColumn,
        textColumn,
      });
    }
  }

  async _insertJournalRow({
    sessionId,
    actorUserId,
    eventType,
    description,
    authorColumn,
    textColumn,
  }) {
    if (authorColumn) {
      await this.db.promise().query(
        `
        INSERT INTO session_journal (session_id, ${authorColumn}, title, ${textColumn}, created_at)
        VALUES (?, ?, ?, ?, NOW())
        `,
        [sessionId, actorUserId == null ? null : Number(actorUserId), `event:${eventType}`, description]
      );
      return;
    }
    await this.db.promise().query(
      `
      INSERT INTO session_journal (session_id, title, ${textColumn}, created_at)
      VALUES (?, ?, ?, NOW())
      `,
      [sessionId, `event:${eventType}`, description]
    );
  }

  async _ensureEventTable() {
    if (this._eventTableEnsured) return;
    await this.db.promise().query(
      `
      CREATE TABLE IF NOT EXISTS session_events (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
        session_id BIGINT UNSIGNED NOT NULL,
        actor_user_id BIGINT UNSIGNED NULL,
        participant_id BIGINT UNSIGNED NULL,
        event_type VARCHAR(64) NOT NULL,
        summary VARCHAR(512) NOT NULL,
        payload_json JSON NULL,
        idempotency_key VARCHAR(128) NULL,
        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        UNIQUE KEY uniq_session_idempotency (session_id, idempotency_key),
        INDEX idx_session_events_session_created (session_id, created_at)
      )
      `
    );
    this._eventTableEnsured = true;
  }

  async _ensureJournalColumnLayout() {
    if (this._journalColumnsLower) {
      return;
    }
    const [rows] = await this.db.promise().query('SHOW COLUMNS FROM session_journal');
    this._journalColumnsLower = new Set(
      rows.map((row) => String(row.Field ?? row.field ?? '').toLowerCase())
    );
    const cols = this._journalColumnsLower;
    if (cols.has('created_by')) {
      this._journalAuthorColumn = 'created_by';
    } else if (cols.has('user_id')) {
      this._journalAuthorColumn = 'user_id';
    } else {
      this._journalAuthorColumn = null;
    }
    if (cols.has('content')) {
      this._journalTextColumn = 'content';
    } else {
      this._journalTextColumn = 'description';
    }
  }

  async _detectJournalAuthorColumn() {
    await this._ensureJournalColumnLayout();
    return this._journalAuthorColumn;
  }

  async _detectJournalTextColumn() {
    await this._ensureJournalColumnLayout();
    return this._journalTextColumn;
  }
}

module.exports = { SessionEventService };
