#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Повторная попытка проекций в Firestore.
 */

async function runProjectionWithRetry(job, options = {}) {
  const {
    attempts = 3,
    baseDelayMs = 120,
    tag = 'projection',
    logger = console,
  } = options;
  let lastError = null;
  for (let i = 1; i <= attempts; i += 1) {
    try {
      await job();
      return true;
    } catch (error) {
      lastError = error;
      const isLast = i === attempts;
      const prefix = `[${tag}]`;
      if (isLast) {
        logger.error(prefix, error?.message || error);
      } else {
        logger.warn(`${prefix} retry ${i}/${attempts - 1}`, error?.message || error);
        await _sleep(baseDelayMs * i);
      }
    }
  }
  return false;
}

function _sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

module.exports = {
  runProjectionWithRetry,
};
