#!/usr/bin/env node
/* eslint-disable no-console */
/**
 * Пути к Firestore read-моделям.
 */

function uidForUserId(userId) {
  return `u_${Number(userId)}`;
}

function userRootDocPath(userId) {
  return `users/${uidForUserId(userId)}`;
}
function userRootDocPathByUid(userUid) {
  return `users/${String(userUid)}`;
}

function friendCardsCollectionPath(userId) {
  return `${userRootDocPath(userId)}/friend_cards`;
}
function friendCardsCollectionPathByUid(userUid) {
  return `${userRootDocPathByUid(userUid)}/friend_cards`;
}

function friendCardDocPath(userId, friendUserId) {
  return `${friendCardsCollectionPath(userId)}/${uidForUserId(friendUserId)}`;
}
function friendCardDocPathByUid(userUid, friendUserId) {
  return `${friendCardsCollectionPathByUid(userUid)}/${uidForUserId(friendUserId)}`;
}

function notificationsCollectionPath(userId) {
  return `${userRootDocPath(userId)}/notifications`;
}
function notificationsCollectionPathByUid(userUid) {
  return `${userRootDocPathByUid(userUid)}/notifications`;
}

function notificationDocPath(userId, notificationId) {
  return `${notificationsCollectionPath(userId)}/${String(notificationId)}`;
}
function notificationDocPathByUid(userUid, notificationId) {
  return `${notificationsCollectionPathByUid(userUid)}/${String(notificationId)}`;
}

function sessionCardsCollectionPath(userId) {
  return `${userRootDocPath(userId)}/session_cards`;
}
function sessionCardsCollectionPathByUid(userUid) {
  return `${userRootDocPathByUid(userUid)}/session_cards`;
}

function sessionCardDocPath(userId, sessionId) {
  return `${sessionCardsCollectionPath(userId)}/${String(sessionId)}`;
}
function sessionCardDocPathByUid(userUid, sessionId) {
  return `${sessionCardsCollectionPathByUid(userUid)}/${String(sessionId)}`;
}

function sessionRootDocPath(sessionId) {
  return `sessions/${String(sessionId)}`;
}

function sessionParticipantsCollectionPath(sessionId) {
  return `${sessionRootDocPath(sessionId)}/participants`;
}

function sessionParticipantDocPath(sessionId, participantId) {
  return `${sessionParticipantsCollectionPath(sessionId)}/${String(
    participantId
  )}`;
}

function sessionJournalCollectionPath(sessionId) {
  return `${sessionRootDocPath(sessionId)}/journal`;
}

function sessionJournalDocPath(sessionId, entryId) {
  return `${sessionJournalCollectionPath(sessionId)}/${String(entryId)}`;
}

module.exports = {
  uidForUserId,
  userRootDocPath,
  userRootDocPathByUid,
  friendCardsCollectionPath,
  friendCardsCollectionPathByUid,
  friendCardDocPath,
  friendCardDocPathByUid,
  notificationsCollectionPath,
  notificationsCollectionPathByUid,
  notificationDocPath,
  notificationDocPathByUid,
  sessionCardsCollectionPath,
  sessionCardsCollectionPathByUid,
  sessionCardDocPath,
  sessionCardDocPathByUid,
  sessionRootDocPath,
  sessionParticipantsCollectionPath,
  sessionParticipantDocPath,
  sessionJournalCollectionPath,
  sessionJournalDocPath,
};
