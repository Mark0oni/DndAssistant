#!/usr/bin/env node
/* eslint-disable no-console */

/**
 * Сервис быстрых шаблонных действий.
 */
class SessionQuickActionService {
  constructor({ sessionEventService } = {}) {
    this.sessionEventService = sessionEventService;
  }

  async execute({
    sessionId,
    actorUserId,
    participantId = null,
    actionType,
    payload = {},
    idempotencyKey = null,
  }) {
    const summary = buildSummary(actionType);
    await this.sessionEventService.appendEvent({
      sessionId,
      actorUserId,
      participantId,
      eventType: 'quick_action',
      summary,
      payload: {
        actionType,
        ...payload,
      },
      idempotencyKey,
    });
    return { actionType, summary };
  }
}

function buildSummary(actionType) {
  const map = {
    attack: 'Быстрое действие: атака',
    damage_roll: 'Быстрое действие: бросок урона',
    skill_check: 'Быстрое действие: проверка навыка',
    saving_throw: 'Быстрое действие: спасбросок',
    initiative: 'Быстрое действие: инициатива',
    dodge: 'Быстрое действие: dodge',
    dash: 'Быстрое действие: dash',
    disengage: 'Быстрое действие: disengage',
    help: 'Быстрое действие: help',
    hide: 'Быстрое действие: hide',
    ready: 'Быстрое действие: ready',
    use_item: 'Быстрое действие: use item',
    cast_spell: 'Быстрое действие: cast spell',
    end_turn: 'Быстрое действие: end turn',
    death_save: 'Быстрое действие: death save',
    concentration_check: 'Быстрое действие: concentration check',
  };
  return map[actionType] || 'Быстрое действие выполнено';
}

module.exports = { SessionQuickActionService };
