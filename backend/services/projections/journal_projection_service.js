#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Сервис для проекций журнала сессии в Firestore.
 * Хранит структурированные события в SQL и дублирует их в журнал сессии.
 */

const readModelPaths = require('../firestore/read_model_paths');
const { getFirestoreAdminDb } = require('../firestore/admin');
const { deleteDocsByPath, setDocsByPath, toJsDate } = require('./utils');

class JournalProjectionService {
  constructor({ db, firestoreDb, paths } = {}) {
    this.db = db || null;
    this.firestoreDb = firestoreDb || null;
    this.paths = paths || readModelPaths;
    this._journalAuthorColumn = null;
    this._journalTextColumn = null;
    this._journalHasLootColumn = null;
    /** @type {Set<string>|null} */
    this._journalColumnsLower = null;
  }

  get firestore() {
    return this.firestoreDb || getFirestoreAdminDb();
  }

  async upsertJournalEntry({ sessionId, entryId, entry }) {
    const firestore = this.firestore;
    if (!firestore) return;
    await firestore.doc(this.paths.sessionJournalDocPath(sessionId, entryId)).set(
      {
        ...entry,
        entryId,
        updatedAt: new Date(),
      },
      { merge: true }
    );
  }

  async syncSessionJournal(sessionId) {
    const firestore = this.firestore;
    if (!this.db || !firestore) return;
    const authorColumn = await this._detectJournalAuthorColumn();
    const textColumn = await this._detectJournalTextColumn();
    const hasLootColumn = await this._detectJournalLootColumn();

    const [rows] = await this.db.promise().query(
      authorColumn
        ? `
          SELECT
            j.id,
            j.session_id,
            j.${authorColumn} AS author_id,
            j.title,
            j.${textColumn} AS journal_text,
            ${hasLootColumn ? 'j.loot' : 'NULL'} AS journal_loot,
            j.created_at,
            u.login AS username
          FROM session_journal j
          LEFT JOIN users u ON u.id = j.${authorColumn}
          WHERE j.session_id = ?
          ORDER BY j.created_at DESC, j.id DESC
          `
        : `
          SELECT
            j.id,
            j.session_id,
            NULL AS author_id,
            j.title,
            j.${textColumn} AS journal_text,
            ${hasLootColumn ? 'j.loot' : 'NULL'} AS journal_loot,
            j.created_at,
            NULL AS username
          FROM session_journal j
          WHERE j.session_id = ?
          ORDER BY j.created_at DESC, j.id DESC
          `,
      [sessionId]
    );

    const docs = rows.map((row) => ({
      // В журнале храним как обычные записи, так и структурированные события event:*.
      path: this.paths.sessionJournalDocPath(sessionId, row.id),
      data: {
        entryId: Number(row.id),
        authorId: row.author_id != null ? Number(row.author_id) : null,
        authorName: row.username || null,
        title: row.title || '',
        text: row.journal_text || '',
        eventType: extractEventType(row.title),
        eventPayload: extractEventPayload(row.journal_text),
        loot: row.journal_loot || null,
        createdAt: toJsDate(row.created_at, new Date()),
        updatedAt: new Date(),
      },
    }));

    const snapshot = await firestore.collection(this.paths.sessionJournalCollectionPath(sessionId)).get();
    const nextPaths = new Set(docs.map((doc) => doc.path));
    const stalePaths = snapshot.docs
      .map((doc) => doc.ref.path)
      .filter((path) => !nextPaths.has(path));

    await setDocsByPath(firestore, docs);
    await deleteDocsByPath(firestore, stalePaths);
  }

  async _getJournalColumnsLower() {
    if (this._journalColumnsLower) {
      return this._journalColumnsLower;
    }
    const [rows] = await this.db.promise().query('SHOW COLUMNS FROM session_journal');
    this._journalColumnsLower = new Set(
      rows.map((row) => String(row.Field ?? row.field ?? '').toLowerCase())
    );
    return this._journalColumnsLower;
  }

  async _detectJournalAuthorColumn() {
    if (this._journalAuthorColumn) {
      return this._journalAuthorColumn;
    }

    const names = await this._getJournalColumnsLower();
    if (names.has('created_by')) {
      this._journalAuthorColumn = 'created_by';
    } else if (names.has('user_id')) {
      this._journalAuthorColumn = 'user_id';
    } else {
      this._journalAuthorColumn = null;
    }
    return this._journalAuthorColumn;
  }

  async _detectJournalTextColumn() {
    if (this._journalTextColumn) {
      return this._journalTextColumn;
    }

    const names = await this._getJournalColumnsLower();
    if (names.has('content')) {
      this._journalTextColumn = 'content';
    } else if (names.has('description')) {
      this._journalTextColumn = 'description';
    } else {
      this._journalTextColumn = 'description';
    }

    return this._journalTextColumn;
  }

  async _detectJournalLootColumn() {
    if (typeof this._journalHasLootColumn === 'boolean') {
      return this._journalHasLootColumn;
    }

    const names = await this._getJournalColumnsLower();
    this._journalHasLootColumn = names.has('loot');
    return this._journalHasLootColumn;
  }
}

function extractEventType(title) {
  const text = String(title || '');
  if (!text.startsWith('event:')) return null;
  return text.slice('event:'.length).trim() || null;
}

function extractEventPayload(text) {
  const body = String(text || '');
  const markerIndex = body.indexOf('\n\n');
  if (markerIndex < 0) return null;
  const payloadRaw = body.slice(markerIndex + 2).trim();
  if (!payloadRaw) return null;
  try {
    return JSON.parse(payloadRaw);
  } catch (_) {
    return null;
  }
}

module.exports = { JournalProjectionService };
