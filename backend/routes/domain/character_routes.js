/**
 * Маршруты персонажей: синхронизация, чтение и привязка к участнику сессии.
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
 * }} deps
 */
function registerCharacterRoutes(router, deps) {
  const {
    db,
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
  } = deps;

  router.post('/characters/sync', authenticateToken, async (req, res) => {
    try {
      const userId = req.user.userId;
      const character = req.body;

      const [existing] = await db.promise().query('SELECT id FROM characters WHERE id = ? AND user_id = ?', [
        character.id,
        userId,
      ]);

      if (existing.length === 0) {
        await db.promise().query(
          `
          INSERT INTO characters (
            id, user_id, name, level, experience, race, character_class, background, alignment,
            ability_scores, inspiration, max_hp, current_hp, armor_class, speed, saving_throws, skills,
            expertise_skills, death_save_success, death_save_fail, hit_dice_type, hit_dice_used,
            conditions, attacks, equipment, currency, known_spells, spell_slots, spellcasting_ability
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
          `,
          [
            character.id,
            userId,
            character.name || '',
            character.level || 1,
            character.experience || 0,
            character.race || '',
            character.characterClass || '',
            character.background || '',
            character.alignment || '',
            typeof character.abilityScores === 'string'
              ? character.abilityScores
              : JSON.stringify(character.abilityScores || {}),
            character.inspiration ? 1 : 0,
            character.maxHp || 0,
            character.currentHp || 0,
            character.armorClass || 10,
            character.speed || 30,
            typeof character.savingThrows === 'string'
              ? character.savingThrows
              : JSON.stringify(character.savingThrows || {}),
            typeof character.skills === 'string' ? character.skills : JSON.stringify(character.skills || {}),
            typeof character.expertiseSkills === 'string'
              ? character.expertiseSkills
              : JSON.stringify(character.expertiseSkills || []),
            character.deathSaveSuccess || 0,
            character.deathSaveFail || 0,
            character.hitDiceType || '',
            character.hitDiceUsed || 0,
            typeof character.conditions === 'string'
              ? character.conditions
              : JSON.stringify(character.conditions || []),
            typeof character.attacks === 'string' ? character.attacks : JSON.stringify(character.attacks || []),
            typeof character.equipment === 'string'
              ? character.equipment
              : JSON.stringify(character.equipment || []),
            typeof character.currency === 'string' ? character.currency : JSON.stringify(character.currency || {}),
            typeof character.knownSpells === 'string'
              ? character.knownSpells
              : JSON.stringify(character.knownSpells || []),
            typeof character.spellSlots === 'string'
              ? character.spellSlots
              : JSON.stringify(character.spellSlots || {}),
            character.spellcastingAbility || null,
          ]
        );
      } else {
        await db.promise().query(
          `
          UPDATE characters SET
            name = ?, level = ?, experience = ?, race = ?, character_class = ?, background = ?, alignment = ?,
            ability_scores = ?, inspiration = ?, max_hp = ?, current_hp = ?, armor_class = ?, speed = ?,
            saving_throws = ?, skills = ?, expertise_skills = ?, death_save_success = ?, death_save_fail = ?,
            hit_dice_type = ?, hit_dice_used = ?, conditions = ?, attacks = ?, equipment = ?, currency = ?,
            known_spells = ?, spell_slots = ?, spellcasting_ability = ?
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
            typeof character.abilityScores === 'string'
              ? character.abilityScores
              : JSON.stringify(character.abilityScores || {}),
            character.inspiration ? 1 : 0,
            character.maxHp || 0,
            character.currentHp || 0,
            character.armorClass || 10,
            character.speed || 30,
            typeof character.savingThrows === 'string'
              ? character.savingThrows
              : JSON.stringify(character.savingThrows || {}),
            typeof character.skills === 'string' ? character.skills : JSON.stringify(character.skills || {}),
            typeof character.expertiseSkills === 'string'
              ? character.expertiseSkills
              : JSON.stringify(character.expertiseSkills || []),
            character.deathSaveSuccess || 0,
            character.deathSaveFail || 0,
            character.hitDiceType || '',
            character.hitDiceUsed || 0,
            typeof character.conditions === 'string'
              ? character.conditions
              : JSON.stringify(character.conditions || []),
            typeof character.attacks === 'string' ? character.attacks : JSON.stringify(character.attacks || []),
            typeof character.equipment === 'string'
              ? character.equipment
              : JSON.stringify(character.equipment || []),
            typeof character.currency === 'string' ? character.currency : JSON.stringify(character.currency || {}),
            typeof character.knownSpells === 'string'
              ? character.knownSpells
              : JSON.stringify(character.knownSpells || []),
            typeof character.spellSlots === 'string'
              ? character.spellSlots
              : JSON.stringify(character.spellSlots || {}),
            character.spellcastingAbility || null,
            character.id,
            userId,
          ]
        );
      }

      res.json({ success: true, message: 'Персонаж синхронизирован' });
    } catch (_) {
      res.status(500).json({ error: 'Ошибка сервера' });
    }
  });

  router.get(
    '/characters/:id',
    authenticateToken,
    validateParams(numericCharacterIdParamSchema),
    asyncHandler(async (req, res) => {
      const characterId = Number(req.validatedParams.id);
      const userId = req.user.userId;
      const [rows] = await db
        .promise()
        .query(`SELECT ${CHARACTER_ROW_COLS} FROM characters WHERE id = ? AND user_id = ?`, [
          characterId,
          userId,
        ]);

      if (rows.length === 0) throw new NotFound('Персонаж не найден');

      res.json(rows[0]);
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

      res.json({ message: 'Персонаж выбран', character_id: character.id });
    })
  );
}

module.exports = { registerCharacterRoutes };
