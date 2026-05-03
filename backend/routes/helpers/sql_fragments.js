/** Набор колонок для таблицы sessions. */
const SESSION_ROW_COLS =
  'id, name, description, master_id, invite_code, allow_join_by_code, is_active, current_round, created_at';

/** Те же колонки sessions, но с префиксом `s.` для JOIN/list запросов. */
const SESSION_LIST_SELECT_S =
  "s.id, s.name, s.description, s.master_id, s.invite_code, s.allow_join_by_code, s.is_active, s.current_round, s.created_at, " +
  "(SELECT u.login FROM users u WHERE u.id = s.master_id) AS master_name, " +
  "(SELECT u.avatar_url FROM users u WHERE u.id = s.master_id) AS master_avatar_url";

const PARTICIPANT_ROW_COLS =
  'id, session_id, user_id, role, name, character_id, character_name, max_hp, current_hp, armor_class, initiative, is_active, is_ready, created_at';

const PARTICIPANT_ROW_COLS_SP = PARTICIPANT_ROW_COLS.split(', ')
  .map((c) => `sp.${c}`)
  .join(', ');

const FRIEND_ROW_COLS = 'user_id, friend_id, status, created_at';

/** Колонки персонажа в формате фактической схемы таблицы characters. */
const CHARACTER_ROW_COLS =
  'id, user_id, name, level, experience, race, character_class, background, alignment, ability_scores, inspiration, max_hp, current_hp, armor_class, speed, saving_throws, skills, expertise_skills, death_save_success, death_save_fail, hit_dice_type, hit_dice_used, conditions, attacks, equipment, currency, known_spells, spell_slots, spellcasting_ability, created_at';

module.exports = {
  SESSION_ROW_COLS,
  SESSION_LIST_SELECT_S,
  PARTICIPANT_ROW_COLS,
  PARTICIPANT_ROW_COLS_SP,
  FRIEND_ROW_COLS,
  CHARACTER_ROW_COLS,
};
