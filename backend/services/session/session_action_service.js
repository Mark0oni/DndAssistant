#!/usr/bin/env node
/* eslint-disable no-console */
/**
 * Сервис структурированных действий режима исследования/действий.
 */
class SessionActionService {
  constructor({ sessionEventService } = {}) {
    this.sessionEventService = sessionEventService;
  }

  async execute({
    sessionId,
    actorUserId,
    participantId = null,
    actionType,
    requiresMasterApproval = false,
    payload = {},
    idempotencyKey = null,
  }) {
    const summary = `Игровое действие: ${actionType}`;
    await this.sessionEventService.appendEvent({
      sessionId,
      actorUserId,
      participantId,
      eventType: 'session_action',
      summary,
      payload: {
        actionType,
        requiresMasterApproval,
        ...payload,
      },
      idempotencyKey,
    });
    return { actionType, requiresMasterApproval, summary };
  }
}

module.exports = { SessionActionService };
