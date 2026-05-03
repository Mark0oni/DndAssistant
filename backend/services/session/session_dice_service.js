#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Сервис D&D бросков в контексте онлайн-сессии.
 */
class SessionDiceService {
  constructor({ sessionEventService } = {}) {
    this.sessionEventService = sessionEventService;
  }

  async roll({
    sessionId,
    actorUserId,
    participantId = null,
    formula,
    rollContext = 'generic',
    advantageState = 'normal',
    sourceType = 'manual',
    payload = {},
    idempotencyKey = null,
  }) {
    const normalized = String(formula || '1d20').trim().toLowerCase();
    const parsed = parseDiceFormula(normalized);
    const rollResult = executeRoll(parsed, advantageState);
    await this.sessionEventService.appendEvent({
      sessionId,
      actorUserId,
      participantId,
      eventType: 'dice_roll',
      summary: `Бросок ${normalized}: ${rollResult.total}`,
      payload: {
        formula: normalized,
        rollContext,
        advantageState,
        sourceType,
        result: rollResult,
        ...payload,
      },
      idempotencyKey,
    });
    return {
      formula: normalized,
      rollContext,
      advantageState,
      sourceType,
      result: rollResult,
    };
  }
}

function parseDiceFormula(formula) {
  const match = /^(\d{1,2})d(4|6|8|10|12|20|100)([+-]\d+)?$/.exec(formula);
  if (!match) {
    return { count: 1, sides: 20, modifier: 0, raw: '1d20' };
  }
  return {
    count: Number(match[1]),
    sides: Number(match[2]),
    modifier: Number(match[3] || 0),
    raw: formula,
  };
}

function executeRoll(parsed, advantageState) {
  const baseRolls = [];
  for (let i = 0; i < parsed.count; i += 1) {
    baseRolls.push(rollDie(parsed.sides));
  }
  let total = baseRolls.reduce((sum, roll) => sum + roll, 0) + parsed.modifier;
  let advantageRolls = null;
  if (parsed.count === 1 && parsed.sides === 20 && (advantageState === 'advantage' || advantageState === 'disadvantage')) {
    advantageRolls = [rollDie(20), rollDie(20)];
    const selected = advantageState === 'advantage'
      ? Math.max(advantageRolls[0], advantageRolls[1])
      : Math.min(advantageRolls[0], advantageRolls[1]);
    total = selected + parsed.modifier;
  }
  return {
    rolls: baseRolls,
    modifier: parsed.modifier,
    total,
    isCritical: parsed.sides === 20 && parsed.count === 1 && baseRolls[0] === 20,
    advantageRolls,
  };
}

function rollDie(sides) {
  return Math.floor(Math.random() * sides) + 1;
}

module.exports = { SessionDiceService };
