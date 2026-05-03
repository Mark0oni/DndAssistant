#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Утилиты для проекций в Firestore.
 */

function toJsDate(value, fallback = null) {
  if (!value) return fallback;
  if (value instanceof Date) return value;
  const parsed = new Date(value);
  return Number.isNaN(parsed.getTime()) ? fallback : parsed;
}

function sortKeyParts(parts) {
  return parts
    .filter((part) => part !== null && part !== undefined && String(part).length > 0)
    .map((part) => String(part))
    .join('|');
}

async function deleteDocsByPath(db, docPaths) {
  if (!db || !Array.isArray(docPaths) || docPaths.length === 0) {
    return;
  }
  const CHUNK_SIZE = 450;
  for (let i = 0; i < docPaths.length; i += CHUNK_SIZE) {
    const chunk = docPaths.slice(i, i + CHUNK_SIZE);
    const batch = db.batch();
    for (const docPath of chunk) {
      batch.delete(db.doc(docPath));
    }
    await batch.commit();
  }
}

async function setDocsByPath(db, docs) {
  if (!db || !Array.isArray(docs) || docs.length === 0) {
    return;
  }
  const CHUNK_SIZE = 450;
  for (let i = 0; i < docs.length; i += CHUNK_SIZE) {
    const chunk = docs.slice(i, i + CHUNK_SIZE);
    const batch = db.batch();
    for (const item of chunk) {
      batch.set(db.doc(item.path), item.data, { merge: true });
    }
    await batch.commit();
  }
}

module.exports = {
  toJsDate,
  sortKeyParts,
  deleteDocsByPath,
  setDocsByPath,
};
