#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Создает сервисы для проекций в Firestore.
 */

const { getFirestoreAdminDb } = require('../firestore/admin');
const readModelPaths = require('../firestore/read_model_paths');
const { FriendProjectionService } = require('./friend_projection_service');
const { NotificationProjectionService } = require('./notification_projection_service');
const { SessionProjectionService } = require('./session_projection_service');
const { JournalProjectionService } = require('./journal_projection_service');

function createProjectionServices({ db } = {}) {
  const firestoreDb = getFirestoreAdminDb();
  const sharedDeps = {
    db: db || null,
    firestoreDb,
    paths: readModelPaths,
  };

  return {
    firestoreDb,
    readModelPaths,
    friendProjectionService: new FriendProjectionService(sharedDeps),
    notificationProjectionService: new NotificationProjectionService(sharedDeps),
    sessionProjectionService: new SessionProjectionService(sharedDeps),
    journalProjectionService: new JournalProjectionService(sharedDeps),
  };
}

module.exports = { createProjectionServices };
