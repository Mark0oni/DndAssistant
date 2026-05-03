#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Тесты правил Firestore Regression.
 */
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const path = require('path');

const rulesPath = path.resolve(__dirname, '../../firestore.rules');
const rules = fs.readFileSync(rulesPath, 'utf8');

test('rules allow safe self-membership bootstrap only', () => {
  assert.match(rules, /function canUpdateConversationDoc\(\)/);
  assert.match(rules, /membersAfter\.hasAll\(membersBefore\)/);
  assert.match(rules, /myUid\(\) in membersAfter/);
  assert.match(rules, /idsAfter\.hasAll\(idsBefore\)/);
  assert.match(rules, /myUserId\(\) in idsAfter/);
  assert.match(rules, /allow update: if \(/);
  assert.match(rules, /canAccessConversation\(conversationId\)/);
  assert.match(rules, /request\.auth\.uid in \(request\.resource\.data\.memberUids is list \? request\.resource\.data\.memberUids : \[\]\)/);
  assert.match(rules, /\)\s*&& canUpdateConversationDoc\(\);/);
});

test('rules tighten read receipt update semantics', () => {
  assert.match(rules, /function canAppendOwnReadReceipt\(\)/);
  assert.match(rules, /next\.hasAll\(prev\)/);
  assert.match(rules, /next\.size\(\) <= prev\.size\(\) \+ 1/);
  assert.match(rules, /allow update: if canAccessConversation\(conversationId\)[\s\S]*canAppendOwnReadReceipt\(\);/);
});

test('rules continue forbidding conversation delete', () => {
  assert.match(rules, /allow delete: if false;/);
});
