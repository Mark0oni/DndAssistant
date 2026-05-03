/**
 * Маршруты персонажей: синхронизация, чтение и привязка к участнику сессии
 * @param {import('express').Router} router
 * @param {{
 *   db: import('mysql2').Pool;
 *   authenticateToken: import('express').RequestHandler;
 *   asyncHandler: (fn: Function) => import('express').RequestHandler;
 *   validateParams: (schema: object) => import('express').RequestHandler;
 *   validateBody: (schema: object) => import('express').RequestHandler;
 *   numericCharacterIdParamSchema: object;
 *   sessionParticipantPathParamSchema: object;
 *   sessionParticipantCharacterBodySchema: object;
 *   CHARACTER_ROW_COLS: string;
 *   PARTICIPANT_ROW_COLS: string;
 *   NotFound: typeof import('../../middleware/http_errors').NotFound;
 *   Forbidden: typeof import('../../middleware/http_errors').Forbidden;
 *   ValidationError: typeof import('../../middleware/http_errors').ValidationError;
 * }} deps
 */
function registerCharacterRoutes(router, deps) {
  const { SessionEventService } = require('../../services/session/session_event_service');
  const { runProjectionWithRetry } = require('../../services/projections/retry');
  const {
    db,
    projectionServices,
    authenticateToken,
    asyncHandler,
    validateParams,
    validateBody,
    numericCharacterIdParamSchema,
    sessionParticipantPathParamSchema,
    sessionParticipantCharacterBodySchema,
    CHARACTER_ROW_COLS,
    PARTICIPANT_ROW_COLS,
    NotFound,
    Forbidden,
    ValidationError,
  } = deps;
  const sessionEventService = new SessionEventService({ db, projectionServices });

  const runProjection = async (job) => {
    await runProjectionWithRetry(job, { tag: 'character_projection' });
  };

  let _hasCharactersUpdatedAtColumn = null;
  const detectCharactersUpdatedAtColumn = async () => {
    if (typeof _hasCharactersUpdatedAtColumn === 'boolean') {
      return _hasCharactersUpdatedAtColumn;
    }
    const [rows] = await db.promise().query(
      `
      SELECT 1
      FROM information_schema.columns
      WHERE table_schema = DATABASE()
        AND table_name = 'characters'
        AND column_name = 'updated_at'
      LIMIT 1
      `
    );
    _hasCharactersUpdatedAtColumn = rows.length > 0;
    return _hasCharactersUpdatedAtColumn;
  };

  router.post(
    '/characters/sync',
    authenticateToken,
    asyncHandler(async (req, res) => {
      const userId = req.user.userId;
      const character = req.body ?? {};
      const hasUpdatedAt = await detectCharactersUpdatedAtColumn();

      const rawId = character.id;
      const characterId = typeof rawId === 'number' ? rawId : Number(rawId);
      if (!Number.isFinite(characterId) || characterId <= 0) {
        throw new ValidationError('Некорректный id персонажа');
      }

      const [existing] = await db
        .promise()
        .query('SELECT id FROM characters WHERE id = ? AND user_id = ? LIMIT 1', [
          characterId,
          userId,
        ]);

      const abilityScores =
        typeof character.abilityScores === 'string'
          ? character.abilityScores
          : JSON.stringify(character.abilityScores || {});
      const savingThrows =
        typeof character.savingThrows === 'string'
          ? character.savingThrows
          : JSON.stringify(character.savingThrows || {});
      const skills =
        typeof character.skills === 'string'
          ? character.skills
          : JSON.stringify(character.skills || {});
      const expertiseSkills =
        typeof character.expertiseSkills === 'string'
          ? character.expertiseSkills
          : JSON.stringify(character.expertiseSkills || []);
      const conditions =
        typeof character.conditions === 'string'
          ? character.conditions
          : JSON.stringify(character.conditions || []);
      const attacks =
        typeof character.attacks === 'string'
          ? character.attacks
          : JSON.stringify(character.attacks || []);
      const equipment =
        typeof character.equipment === 'string'
          ? character.equipment
          : JSON.stringify(character.equipment || []);
      const currency =
        typeof character.currency === 'string'
          ? character.currency
          : JSON.stringify(character.currency || {});
      const knownSpells =
        typeof character.knownSpells === 'string'
          ? character.knownSpells
          : JSON.stringify(character.knownSpells || []);
      const spellSlots =
        typeof character.spellSlots === 'string'
          ? character.spellSlots
          : JSON.stringify(character.spellSlots || {});

      /** Итоговый id в MySQL (может отличаться от локального при коллизии PRIMARY KEY). */
      let persistedCharacterId = characterId;

      if (existing.length === 0) {
        const insertValuesWithId = [
          characterId,
          userId,
          character.name || '',
          character.level || 1,
          character.experience || 0,
          character.race || '',
          character.characterClass || '',
          character.background || '',
          character.alignment || '',
          abilityScores,
          character.inspiration ? 1 : 0,
          character.maxHp || 0,
          character.currentHp || 0,
          character.armorClass || 10,
          character.speed || 30,
          savingThrows,
          skills,
          expertiseSkills,
          character.deathSaveSuccess || 0,
          character.deathSaveFail || 0,
          character.hitDiceType || '',
          character.hitDiceUsed || 0,
          conditions,
          attacks,
          equipment,
          currency,
          knownSpells,
          spellSlots,
          character.spellcastingAbility || null,
        ];
        try {
          await db.promise().query(
            `
          INSERT INTO characters (
            id, user_id, name, level, experience, race, character_class, background, alignment,
            ability_scores, inspiration, max_hp, current_hp, armor_class, speed, saving_throws, skills,
            expertise_skills, death_save_success, death_save_fail, hit_dice_type, hit_dice_used,
            conditions, attacks, equipment, currency, known_spells, spell_slots, spellcasting_ability
            ${hasUpdatedAt ? ', updated_at' : ''}
          ) VALUES (
            ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
            ${hasUpdatedAt ? ', NOW()' : ''}
          )
          `,
            insertValuesWithId
          );
        } catch (insertErr) {
          // Локальный SQLite id часто совпадает между разными пользователями; в MySQL id глобальный.
          if (insertErr && insertErr.code === 'ER_DUP_ENTRY') {
            const insertValuesAutoId = insertValuesWithId.slice(1);
            const [insertResult] = await db.promise().query(
              `
          INSERT INTO characters (
            user_id, name, level, experience, race, character_class, background, alignment,
            ability_scores, inspiration, max_hp, current_hp, armor_class, speed, saving_throws, skills,
            expertise_skills, death_save_success, death_save_fail, hit_dice_type, hit_dice_used,
            conditions, attacks, equipment, currency, known_spells, spell_slots, spellcasting_ability
            ${hasUpdatedAt ? ', updated_at' : ''}
          ) VALUES (
            ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
            ${hasUpdatedAt ? ', NOW()' : ''}
          )
          `,
              insertValuesAutoId
            );
            persistedCharacterId = Number(insertResult.insertId);
          } else {
            throw insertErr;
          }
        }
      } else {
        await db.promise().query(
          `
          UPDATE characters SET
            name = ?, level = ?, experience = ?, race = ?, character_class = ?, background = ?, alignment = ?,
            ability_scores = ?, inspiration = ?, max_hp = ?, current_hp = ?, armor_class = ?, speed = ?,
            saving_throws = ?, skills = ?, expertise_skills = ?, death_save_success = ?, death_save_fail = ?,
            hit_dice_type = ?, hit_dice_used = ?, conditions = ?, attacks = ?, equipment = ?, currency = ?,
            known_spells = ?, spell_slots = ?, spellcasting_ability = ?
            ${hasUpdatedAt ? ', updated_at = NOW()' : ''}
          WHERE id = ? AND user_id = ?
          `,
          [
            character.name || '',
            character.level || 1,
            character.experience || 0,
            character.race || '',
            character.characterClass || '',
            character.background || '',
            character.alignment || '',
            abilityScores,
            character.inspiration ? 1 : 0,
            character.maxHp || 0,
            character.currentHp || 0,
            character.armorClass || 10,
            character.speed || 30,
            savingThrows,
            skills,
            expertiseSkills,
            character.deathSaveSuccess || 0,
            character.deathSaveFail || 0,
            character.hitDiceType || '',
            character.hitDiceUsed || 0,
            conditions,
            attacks,
            equipment,
            currency,
            knownSpells,
            spellSlots,
            character.spellcastingAbility || null,
            characterId,
            userId,
          ]
        );
      }

      // Firestore/проекции не должны ломать выбор персонажа в лобби.
      try {
        await runProjection(() =>
          projectionServices.sessionProjectionService.syncSessionsForUser(userId)
        );
      } catch (_) {}

      // Клиент ожидает id персонажа (может отличаться при миграциях/импорте и коллизии id).
      res.json({
        id: Number(persistedCharacterId),
        success: true,
        message: 'Персонаж синхронизирован',
      });
    })
  );

  router.get(
    '/characters/:id',
    authenticateToken,
    validateParams(numericCharacterIdParamSchema),
    asyncHandler(async (req, res) => {
      const characterId = Number(req.validatedParams.id);
      const userId = req.user.userId;

      const [ownedRows] = await db
        .promise()
        .query(`SELECT ${CHARACTER_ROW_COLS} FROM characters WHERE id = ? AND user_id = ?`, [
          characterId,
          userId,
        ]);

      if (ownedRows.length > 0) {
        res.json(ownedRows[0]);
        return;
      }

      const characterColsJoined = CHARACTER_ROW_COLS.split(', ')
        .map((col) => `c.${col.trim()}`)
        .join(', ');

      const [sessionPeerRows] = await db.promise().query(
        `
        SELECT ${characterColsJoined}
        FROM characters c
        INNER JOIN session_participants sp ON sp.character_id = c.id
        INNER JOIN sessions s ON s.id = sp.session_id
        WHERE c.id = ?
          AND (
            s.master_id = ?
            OR EXISTS (
              SELECT 1 FROM session_participants v
              WHERE v.session_id = sp.session_id AND v.user_id = ?
            )
          )
        LIMIT 1
        `,
        [characterId, userId, userId]
      );

      if (sessionPeerRows.length === 0) throw new NotFound('Персонаж не найден');

      res.json(sessionPeerRows[0]);
    })
  );

  router.put(
    '/sessions/:id/participants/:participantId/character',
    authenticateToken,
    validateParams(sessionParticipantPathParamSchema),
    validateBody(sessionParticipantCharacterBodySchema),
    asyncHandler(async (req, res) => {
      const sessionId = Number(req.validatedParams.id);
      const participantId = Number(req.validatedParams.participantId);
      const userId = req.user.userId;
      const { character_id } = req.validated;

      const [participantRows] = await db.promise().query(
        `SELECT ${PARTICIPANT_ROW_COLS} FROM session_participants WHERE id = ? AND session_id = ? AND user_id = ? AND role = 'player'`,
        [participantId, sessionId, userId]
      );

      if (participantRows.length === 0) {
        throw new NotFound('Участник не найден или у вас нет прав');
      }

      if (character_id === null || character_id === undefined) {
        await db.promise().query(
          `
          UPDATE session_participants
          SET character_id = NULL,
              character_name = NULL,
              current_hp = NULL,
              max_hp = NULL,
              armor_class = NULL
          WHERE id = ?
          `,
          [participantId]
        );

        await runProjection(() =>
          projectionServices.sessionProjectionService.syncSession(sessionId)
        );
        await sessionEventService.appendEvent({
          sessionId,
          actorUserId: userId,
          participantId,
          eventType: 'participant_character_cleared',
          summary: 'Игрок снял выбранного персонажа',
          payload: {},
        });

        res.json({ message: 'Персонаж удален', character_id: null });
        return;
      }

      const [characterRows] = await db
        .promise()
        .query(`SELECT ${CHARACTER_ROW_COLS} FROM characters WHERE id = ? AND user_id = ?`, [character_id, userId]);

      if (characterRows.length === 0) {
        throw new Forbidden(
          'Персонаж не найден. Пожалуйста, сначала синхронизируйте персонажа с сервером через /api/characters/sync'
        );
      }

      const character = characterRows[0];

      await db.promise().query(
        `
        UPDATE session_participants
        SET character_id = ?,
            character_name = ?,
            current_hp = ?,
            max_hp = ?,
            armor_class = ?
        WHERE id = ?
        `,
        [
          character.id,
          character.name,
          character.current_hp ?? character.max_hp,
          character.max_hp,
          character.armor_class,
          participantId,
        ]
      );

      // Проекция и события не должны ломать пользовательский сценарий выбора персонажа.
      // Если что-то упало (Firestore/проекции) — сохраняем выбор и продолжаем.
      try {
        await runProjection(() =>
          projectionServices?.sessionProjectionService?.syncSession?.(sessionId)
        );
      } catch (_) {}
      try {
        await sessionEventService.appendEvent({
          sessionId,
          actorUserId: userId,
          participantId,
          eventType: 'participant_character_selected',
          summary: `Игрок выбрал персонажа ${character.name}`,
          payload: {
            characterId: Number(character.id),
            characterName: character.name,
          },
        });
      } catch (_) {}

      res.json({ message: 'Персонаж выбран', character_id: character.id });
    })
  );
}

module.exports = { registerCharacterRoutes };
