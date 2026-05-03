#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты services/firestore/read_model_paths.js
 */

const test = require('node:test');
const assert = require('node:assert/strict');

const paths = require('../../../services/firestore/read_model_paths');

test('uidForUserId и пути пользователя', () => {
  assert.equal(paths.uidForUserId(12), 'u_12');
  assert.equal(paths.userRootDocPath(5), 'users/u_5');
  assert.equal(paths.userRootDocPathByUid('firebaseUid'), 'users/firebaseUid');
});

test('friendCards и friendCard документы', () => {
  assert.equal(paths.friendCardsCollectionPath(1), 'users/u_1/friend_cards');
  assert.equal(
    paths.friendCardDocPath(1, 9),
    'users/u_1/friend_cards/u_9'
  );
  assert.equal(
    paths.friendCardsCollectionPathByUid('f'),
    'users/f/friend_cards'
  );
});

test('notifications', () => {
  assert.equal(
    paths.notificationDocPath(2, 'n1'),
    'users/u_2/notifications/n1'
  );
});

test('session_cards и session root', () => {
  assert.equal(paths.sessionCardDocPath(3, 99), 'users/u_3/session_cards/99');
  assert.equal(paths.sessionRootDocPath(7), 'sessions/7');
});

test('participants и journal', () => {
  assert.equal(
    paths.sessionParticipantDocPath(10, 'p42'),
    'sessions/10/participants/p42'
  );
  assert.equal(
    paths.sessionJournalDocPath(10, 'e1'),
    'sessions/10/journal/e1'
  );
});
