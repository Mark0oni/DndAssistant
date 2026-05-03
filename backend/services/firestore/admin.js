#!/usr/bin/env node
/* eslint-disable no-console */
/**
 * Сервис для работы с Firebase Admin SDK.
 */

const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

let cachedAdmin = null;

function loadServiceAccount() {
  const inlineJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
  if (inlineJson && String(inlineJson).trim().length > 0) {
    try {
      return JSON.parse(inlineJson);
    } catch (_) {
      return null;
    }
  }

  const configuredPath = process.env.FIREBASE_SERVICE_ACCOUNT_PATH;
  if (configuredPath && String(configuredPath).trim().length > 0) {
    try {
      const rawPath = String(configuredPath).trim();
      const resolved = path.isAbsolute(rawPath)
        ? rawPath
        : path.resolve(process.cwd(), rawPath);
      return JSON.parse(fs.readFileSync(resolved, 'utf8'));
    } catch (_) {
      return null;
    }
  }

  try {
    const fallback = path.resolve(process.cwd(), 'serviceAccountKey.json');
    if (fs.existsSync(fallback)) {
      return JSON.parse(fs.readFileSync(fallback, 'utf8'));
    }
  } catch (_) {}

  return null;
}

function getFirebaseAdmin() {
  if (cachedAdmin && cachedAdmin.apps && cachedAdmin.apps.length > 0) {
    return cachedAdmin;
  }

  const serviceAccount = loadServiceAccount();
  if (!serviceAccount) {
    return null;
  }

  try {
    // eslint-disable-next-line global-require
    const admin = require('firebase-admin');
    cachedAdmin = admin;
    if (admin.apps.length === 0) {
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
      });
    }
    return admin;
  } catch (_) {
    return null;
  }
}

function getFirestoreAdminDb() {
  const admin = getFirebaseAdmin();
  if (!admin) {
    return null;
  }
  return admin.firestore();
}

async function createCustomTokenForUser(db, userId) {
  const admin = getFirebaseAdmin();
  if (!admin) {
    return null;
  }
  const numericUserId = Number(userId);
  if (!db || !Number.isFinite(numericUserId) || numericUserId <= 0) {
    return null;
  }

  const firebaseUid = await ensureFirebaseUidForUser(db, numericUserId);
  if (!firebaseUid) return null;

  const legacyUid = `u_${numericUserId}`;
  return admin.auth().createCustomToken(firebaseUid, {
    userId: numericUserId,
    legacyUid,
  });
}

async function ensureFirebaseUidForUser(db, userId) {
  const numericUserId = Number(userId);
  if (!db || !Number.isFinite(numericUserId) || numericUserId <= 0) {
    return null;
  }

  const legacyUid = `u_${numericUserId}`;
  const current = await _readFirebaseUid(db, numericUserId);
  if (current == null) return null;

  if (!current) {
    const nextUid = _generateFirebaseUid();
    await db
      .promise()
      .query('UPDATE users SET firebase_uid = ? WHERE id = ? AND (firebase_uid IS NULL OR TRIM(firebase_uid) = \'\')', [
        nextUid,
        numericUserId,
      ]);
    return _readPersistedFirebaseUid(db, numericUserId);
  }

  // Автопромоут legacy uid -> уникальный uid с безопасной миграцией чатовых связей.
  if (current === legacyUid) {
    const nextUid = _generateFirebaseUid();
    await db
      .promise()
      .query('UPDATE users SET firebase_uid = ? WHERE id = ? AND firebase_uid = ?', [
        nextUid,
        numericUserId,
        legacyUid,
      ]);
    const persistedUid = await _readPersistedFirebaseUid(db, numericUserId);
    if (!persistedUid) return null;
    if (persistedUid !== legacyUid) {
      await migrateFirestoreIdentity({
        oldUid: legacyUid,
        newUid: persistedUid,
      });
    }
    return persistedUid;
  }

  return current;
}

async function _readFirebaseUid(db, numericUserId) {
  const [rows] = await db
    .promise()
    .query('SELECT firebase_uid FROM users WHERE id = ? LIMIT 1', [numericUserId]);
  if (!rows.length) return null;
  return String(rows[0].firebase_uid || '').trim();
}

async function _readPersistedFirebaseUid(db, numericUserId) {
  const persisted = await _readFirebaseUid(db, numericUserId);
  return persisted || null;
}

function _generateFirebaseUid() {
  return `fu_${crypto.randomUUID().replace(/-/g, '')}`;
}

async function migrateFirestoreIdentity({ oldUid, newUid }) {
  if (!oldUid || !newUid || oldUid === newUid) return;
  const firestore = getFirestoreAdminDb();
  if (!firestore) return;

  const oldUserRef = firestore.doc(`users/${oldUid}`);
  const newUserRef = firestore.doc(`users/${newUid}`);

  await _copyDocumentIfExists(oldUserRef, newUserRef);
  for (const subName of ['conversationPrefs', 'notifications', 'friend_cards', 'session_cards']) {
    await _copySubcollection(oldUserRef.collection(subName), newUserRef.collection(subName));
  }

  const convoSnap = await firestore
    .collection('conversations')
    .where('memberUids', 'array-contains', oldUid)
    .get();

  // Используем явный FieldValue, чтобы не тащить внешние зависимости по модулю.
  const admin = getFirebaseAdmin();
  const fv = admin ? admin.firestore.FieldValue : null;
  if (!fv) return;

  await _updateDocsInChunks(convoSnap.docs, (doc, batch) => {
    batch.update(doc.ref, {
      memberUids: fv.arrayRemove(oldUid),
    });
  });
  await _updateDocsInChunks(convoSnap.docs, (doc, batch) => {
    batch.update(doc.ref, {
      memberUids: fv.arrayUnion(newUid),
    });
  });

  const sessionSnap = await firestore
    .collection('sessions')
    .where('memberUids', 'array-contains', oldUid)
    .get();
  await _updateDocsInChunks(sessionSnap.docs, (doc, batch) => {
    batch.update(doc.ref, { memberUids: fv.arrayRemove(oldUid) });
  });
  await _updateDocsInChunks(sessionSnap.docs, (doc, batch) => {
    batch.update(doc.ref, { memberUids: fv.arrayUnion(newUid) });
  });

  const masterSnap = await firestore
    .collection('sessions')
    .where('masterUid', '==', oldUid)
    .get();
  await _updateDocsInChunks(masterSnap.docs, (doc, batch) => {
    batch.update(doc.ref, { masterUid: newUid });
  });
}

async function _copyDocumentIfExists(srcRef, dstRef) {
  const snap = await srcRef.get();
  if (!snap.exists) return;
  await dstRef.set(snap.data() || {}, { merge: true });
}

async function _copySubcollection(srcCol, dstCol) {
  const snap = await srcCol.get();
  if (snap.empty) return;
  await _updateDocsInChunks(snap.docs, (doc, batch) => {
    batch.set(dstCol.doc(doc.id), doc.data(), { merge: true });
  });
}

async function _updateDocsInChunks(docs, applyFn) {
  if (!docs || docs.length === 0) return;
  const firestore = docs[0].ref.firestore;
  const CHUNK = 450;
  for (let i = 0; i < docs.length; i += CHUNK) {
    const chunk = docs.slice(i, i + CHUNK);
    const batch = firestore.batch();
    chunk.forEach((doc) => applyFn(doc, batch));
    await batch.commit();
  }
}

async function clearLegacyChatDataForUserId(userId, options = {}) {
  const firestore = getFirestoreAdminDb();
  if (!firestore) return;

  const numericUserId = Number(userId);
  if (!Number.isFinite(numericUserId) || numericUserId <= 0) return;
  const userUid = `u_${numericUserId}`;
  const dryRun = options.dryRun !== false;
  const forceDeleteMixed = options.forceDeleteMixed === true;
  const stats = {
    dryRun,
    userDoc: `users/${userUid}`,
    deletedUserDoc: false,
    deletedUserScopedDocs: 0,
    scannedConversations: 0,
    deletedConversations: 0,
    skippedMixedConversations: 0,
  };

  // 1) Удаляем пользовательские read-модели/настройки по legacy uid.
  const userDocRef = firestore.doc(`users/${userUid}`);
  stats.deletedUserScopedDocs += await _deleteCollectionByQuery(
    userDocRef.collection('conversationPrefs').limit(500),
    { dryRun }
  );
  stats.deletedUserScopedDocs += await _deleteCollectionByQuery(
    userDocRef.collection('notifications').limit(500),
    { dryRun }
  );
  stats.deletedUserScopedDocs += await _deleteCollectionByQuery(
    userDocRef.collection('friend_cards').limit(500),
    { dryRun }
  );
  stats.deletedUserScopedDocs += await _deleteCollectionByQuery(
    userDocRef.collection('session_cards').limit(500),
    { dryRun }
  );
  if (!dryRun) {
    try {
      await userDocRef.delete();
      stats.deletedUserDoc = true;
    } catch (_) {}
  }

  // 2) Удаляем/чистим legacy conversations, где этот userId/uid присутствует.
  const convoIds = new Set();

  try {
    const byUid = await firestore
      .collection('conversations')
      .where('memberUids', 'array-contains', userUid)
      .get();
    byUid.docs.forEach((d) => convoIds.add(d.id));
  } catch (_) {}

  try {
    const byUserId = await firestore
      .collection('conversations')
      .where('memberUserIds', 'array-contains', numericUserId)
      .get();
    byUserId.docs.forEach((d) => convoIds.add(d.id));
  } catch (_) {}

  for (const conversationId of convoIds) {
    const convoRef = firestore.collection('conversations').doc(conversationId);
    stats.scannedConversations += 1;
    const convoSnap = await convoRef.get();
    const convoData = convoSnap.data() || {};
    const memberUids = Array.isArray(convoData.memberUids)
      ? convoData.memberUids.map((uid) => String(uid))
      : [];
    const hasModernUid = memberUids.some((uid) => uid.startsWith('fu_'));
    if (hasModernUid && !forceDeleteMixed) {
      stats.skippedMixedConversations += 1;
      continue;
    }
    await _deleteCollectionByQuery(convoRef.collection('messages').limit(500), {
      dryRun,
    });
    if (!dryRun) {
      try {
        await convoRef.delete();
        stats.deletedConversations += 1;
      } catch (_) {}
    }
  }
  return stats;
}

async function _deleteCollectionByQuery(initialQuery, options = {}) {
  const BATCH_SIZE = 500;
  const dryRun = options.dryRun === true;
  let deletedCount = 0;
  let query = initialQuery;
  while (true) {
    const snap = await query.get();
    if (snap.empty) break;
    deletedCount += snap.size;
    if (!dryRun) {
      const batch = snap.docs[0].ref.firestore.batch();
      snap.docs.forEach((doc) => batch.delete(doc.ref));
      await batch.commit();
    }
    if (snap.size < BATCH_SIZE) break;
    query = initialQuery;
  }
  return deletedCount;
}

module.exports = {
  loadServiceAccount,
  getFirebaseAdmin,
  getFirestoreAdminDb,
  createCustomTokenForUser,
  ensureFirebaseUidForUser,
  migrateFirestoreIdentity,
  clearLegacyChatDataForUserId,
};
