#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты правил Firestore Emulator.
 */

const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const path = require('path');

const hasEmulator = Boolean(process.env.FIRESTORE_EMULATOR_HOST);
const skipOptions = hasEmulator ? {} : { skip: 'FIRESTORE_EMULATOR_HOST is not set' };

const rulesPath = path.resolve(__dirname, '../../firestore.rules');
const rules = fs.readFileSync(rulesPath, 'utf8');

let testEnv = null;
let assertSucceeds;
let assertFails;
let doc;
let getDoc;
let setDoc;
let updateDoc;

test.before(async () => {
  if (!hasEmulator) return;
  ({ initializeTestEnvironment, assertSucceeds, assertFails } =
    require('@firebase/rules-unit-testing'));
  ({ doc, getDoc, setDoc, updateDoc } = require('firebase/firestore'));
  testEnv = await initializeTestEnvironment({
    projectId: 'dnd-assistant-rules-tests',
    firestore: { rules },
  });
});

test.after(async () => {
  if (!testEnv) return;
  await testEnv.cleanup();
});

test('dm2 owner can create and read own conversation', skipOptions, async () => {
  const uidA = 'fu_owner123';
  const uidB = 'fu_peer123';
  const conversationId = `dm2_${uidA}__${uidB}`;
  const db = testEnv.authenticatedContext(uidA, { userId: 5 }).firestore();
  const ref = doc(db, 'conversations', conversationId);
  await assertSucceeds(
    setDoc(ref, {
      type: 'dm',
      memberUids: [uidA, uidB, 'u_5', 'u_6'],
      memberUserIds: [5, 6],
      updatedAt: new Date(),
    })
  );
  await assertSucceeds(getDoc(ref));
});

test('non-member cannot read dm2 conversation', skipOptions, async () => {
  const ownerUid = 'fu_owner_read';
  const peerUid = 'fu_peer_read';
  const conversationId = `dm2_${ownerUid}__${peerUid}`;
  const ownerDb = testEnv.authenticatedContext(ownerUid, { userId: 11 }).firestore();
  await setDoc(doc(ownerDb, 'conversations', conversationId), {
    type: 'dm',
    memberUids: [ownerUid, peerUid, 'u_11', 'u_12'],
    memberUserIds: [11, 12],
    updatedAt: new Date(),
  });

  const outsiderDb = testEnv.authenticatedContext('fu_outsider', { userId: 99 }).firestore();
  await assertFails(getDoc(doc(outsiderDb, 'conversations', conversationId)));
});

test('read receipt requires userId claim', skipOptions, async () => {
  const uidA = 'fu_sender';
  const uidB = 'fu_reader';
  const conversationId = `dm2_${uidA}__${uidB}`;
  const senderDb = testEnv.authenticatedContext(uidA, { userId: 21 }).firestore();
  const convoRef = doc(senderDb, 'conversations', conversationId);
  await setDoc(convoRef, {
    type: 'dm',
    memberUids: [uidA, uidB, 'u_21', 'u_22'],
    memberUserIds: [21, 22],
    updatedAt: new Date(),
  });
  const msgRef = doc(senderDb, 'conversations', conversationId, 'messages', 'm1');
  await setDoc(msgRef, {
    senderUid: uidA,
    senderUserId: 21,
    kind: 'text',
    payload: { text: 'hi' },
    readByUserIds: [21],
    createdAt: new Date(),
  });

  const noClaimDb = testEnv.authenticatedContext(uidB, {}).firestore();
  await assertFails(updateDoc(doc(noClaimDb, 'conversations', conversationId, 'messages', 'm1'), {
    readByUserIds: [21, 22],
  }));

  const withClaimDb = testEnv.authenticatedContext(uidB, { userId: 22 }).firestore();
  await assertSucceeds(updateDoc(doc(withClaimDb, 'conversations', conversationId, 'messages', 'm1'), {
    readByUserIds: [21, 22],
  }));
});

test('conversationPrefs allows own path and denies foreign', skipOptions, async () => {
  const uid = 'fu_pref_owner';
  const db = testEnv.authenticatedContext(uid, { userId: 31 }).firestore();
  await assertSucceeds(
    setDoc(doc(db, 'users', uid, 'conversationPrefs', 'dm2_x__y'), {
      muted: true,
      updatedAt: new Date(),
    })
  );

  const otherDb = testEnv.authenticatedContext('fu_pref_other', { userId: 32 }).firestore();
  await assertFails(
    setDoc(doc(otherDb, 'users', uid, 'conversationPrefs', 'dm2_x__y'), {
      muted: false,
      updatedAt: new Date(),
    })
  );
});

test('rules source should be loaded', () => {
  assert.ok(rules.includes('match /conversations/{conversationId}'));
});
