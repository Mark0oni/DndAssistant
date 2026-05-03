-- Базовая схема БД для backend и smoke-проверок

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  firebase_uid VARCHAR(191) NULL UNIQUE,
  login VARCHAR(64) NOT NULL UNIQUE,
  email VARCHAR(255) NULL UNIQUE,
  phone VARCHAR(20) NULL UNIQUE,
  phone_verified_at DATETIME NULL,
  password_hash VARCHAR(255) NOT NULL,
  real_name VARCHAR(128) NULL,
  age INT NULL,
  experience VARCHAR(64) NULL,
  preferred_role VARCHAR(32) NOT NULL DEFAULT 'Игрок',
  roles JSON NULL,
  avatar_url TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS refresh_tokens (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  token VARCHAR(255) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_refresh_tokens_token (token),
  CONSTRAINT fk_refresh_tokens_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS auth_sessions (
  id VARCHAR(64) PRIMARY KEY,
  user_id INT NOT NULL,
  refresh_token_hash CHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_used_at DATETIME NULL,
  rotated_at DATETIME NULL,
  revoked_at DATETIME NULL,
  user_agent TEXT NULL,
  ip VARCHAR(64) NULL,
  INDEX idx_auth_sessions_user (user_id),
  CONSTRAINT fk_auth_sessions_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS password_reset_tokens (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  token_hash CHAR(64) NOT NULL UNIQUE,
  expires_at DATETIME NOT NULL,
  used_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_password_reset_user (user_id),
  CONSTRAINT fk_password_reset_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS phone_otp_challenges (
  id INT AUTO_INCREMENT PRIMARY KEY,
  phone_e164 VARCHAR(20) NOT NULL,
  purpose ENUM('register', 'password_reset') NOT NULL,
  code_hash CHAR(64) NOT NULL,
  expires_at DATETIME NOT NULL,
  attempts INT NOT NULL DEFAULT 0,
  consumed_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_phone_otp_lookup (phone_e164, purpose, consumed_at, expires_at)
);

CREATE TABLE IF NOT EXISTS friends (
  user_id INT NOT NULL,
  friend_id INT NOT NULL,
  status ENUM('pending', 'accepted', 'declined') NOT NULL DEFAULT 'pending',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, friend_id),
  CONSTRAINT fk_friends_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_friends_friend FOREIGN KEY (friend_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS sessions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(128) NOT NULL,
  description TEXT NULL,
  master_id INT NOT NULL,
  mode ENUM('lobby', 'active', 'action', 'combat', 'quick_actions', 'paused', 'ended') NOT NULL DEFAULT 'lobby',
  invite_code VARCHAR(32) NULL UNIQUE,
  allow_join_by_code TINYINT(1) NOT NULL DEFAULT 0,
  max_players INT NOT NULL DEFAULT 5,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  current_round INT NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_sessions_master (master_id),
  CONSTRAINT fk_sessions_master FOREIGN KEY (master_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS characters (
  id INT PRIMARY KEY,
  user_id INT NOT NULL,
  name VARCHAR(128) NOT NULL DEFAULT '',
  level INT NOT NULL DEFAULT 1,
  experience INT NOT NULL DEFAULT 0,
  race VARCHAR(64) NOT NULL DEFAULT '',
  character_class VARCHAR(64) NOT NULL DEFAULT '',
  background VARCHAR(128) NOT NULL DEFAULT '',
  alignment VARCHAR(64) NOT NULL DEFAULT '',
  ability_scores JSON NULL,
  inspiration TINYINT(1) NOT NULL DEFAULT 0,
  max_hp INT NOT NULL DEFAULT 0,
  current_hp INT NOT NULL DEFAULT 0,
  armor_class INT NOT NULL DEFAULT 10,
  speed INT NOT NULL DEFAULT 30,
  saving_throws JSON NULL,
  skills JSON NULL,
  expertise_skills JSON NULL,
  death_save_success INT NOT NULL DEFAULT 0,
  death_save_fail INT NOT NULL DEFAULT 0,
  hit_dice_type VARCHAR(32) NOT NULL DEFAULT '',
  hit_dice_used INT NOT NULL DEFAULT 0,
  conditions JSON NULL,
  attacks JSON NULL,
  equipment JSON NULL,
  currency JSON NULL,
  known_spells JSON NULL,
  spell_slots JSON NULL,
  spellcasting_ability VARCHAR(32) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_characters_user (user_id),
  CONSTRAINT fk_characters_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS session_participants (
  id INT AUTO_INCREMENT PRIMARY KEY,
  session_id INT NOT NULL,
  user_id INT NOT NULL,
  role ENUM('player', 'npc', 'monster') NOT NULL DEFAULT 'player',
  name VARCHAR(128) NULL,
  character_id INT NULL,
  character_name VARCHAR(128) NULL,
  max_hp INT NULL,
  current_hp INT NULL,
  armor_class INT NULL,
  initiative INT NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 0,
  is_ready TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_session_participant_user (session_id, user_id),
  INDEX idx_session_participants_session (session_id),
  CONSTRAINT fk_session_participants_session FOREIGN KEY (session_id) REFERENCES sessions(id) ON DELETE CASCADE,
  CONSTRAINT fk_session_participants_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_session_participants_character FOREIGN KEY (character_id) REFERENCES characters(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS session_invites (
  id INT AUTO_INCREMENT PRIMARY KEY,
  session_id INT NOT NULL,
  user_id INT NOT NULL,
  invited_by INT NOT NULL,
  status ENUM('pending', 'accepted', 'declined') NOT NULL DEFAULT 'pending',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_session_invites (session_id, user_id),
  INDEX idx_session_invites_user (user_id),
  CONSTRAINT fk_session_invites_session FOREIGN KEY (session_id) REFERENCES sessions(id) ON DELETE CASCADE,
  CONSTRAINT fk_session_invites_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_session_invites_inviter FOREIGN KEY (invited_by) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS session_turns (
  id INT AUTO_INCREMENT PRIMARY KEY,
  session_id INT NOT NULL,
  participant_id INT NOT NULL,
  round_number INT NOT NULL,
  turn_order INT NOT NULL DEFAULT 1,
  action TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_session_turns_session (session_id),
  CONSTRAINT fk_session_turns_session FOREIGN KEY (session_id) REFERENCES sessions(id) ON DELETE CASCADE,
  CONSTRAINT fk_session_turns_participant FOREIGN KEY (participant_id) REFERENCES session_participants(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS session_messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  session_id INT NOT NULL,
  user_id INT NULL,
  message TEXT NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_session_messages_session (session_id),
  CONSTRAINT fk_session_messages_session FOREIGN KEY (session_id) REFERENCES sessions(id) ON DELETE CASCADE,
  CONSTRAINT fk_session_messages_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS session_journal (
  id INT AUTO_INCREMENT PRIMARY KEY,
  session_id INT NOT NULL,
  created_by INT NULL,
  title VARCHAR(255) NOT NULL,
  description TEXT NULL,
  loot TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_session_journal_session (session_id),
  CONSTRAINT fk_session_journal_session FOREIGN KEY (session_id) REFERENCES sessions(id) ON DELETE CASCADE,
  CONSTRAINT fk_session_journal_user FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS push_devices (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  token VARCHAR(255) NOT NULL UNIQUE,
  platform VARCHAR(32) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_seen_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  disabled_at DATETIME NULL,
  INDEX idx_push_devices_user (user_id),
  CONSTRAINT fk_push_devices_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS session_events (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  session_id BIGINT UNSIGNED NOT NULL,
  actor_user_id BIGINT UNSIGNED NULL,
  participant_id BIGINT UNSIGNED NULL,
  event_type VARCHAR(64) NOT NULL,
  summary VARCHAR(512) NOT NULL,
  payload_json JSON NULL,
  idempotency_key VARCHAR(128) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_session_idempotency (session_id, idempotency_key),
  INDEX idx_session_events_session_created (session_id, created_at)
);

CREATE TABLE IF NOT EXISTS projection_outbox (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  task_type VARCHAR(64) NOT NULL,
  payload_json JSON NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'pending',
  attempts INT NOT NULL DEFAULT 0,
  available_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_error TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_projection_outbox_status_available (status, available_at)
);

CREATE TABLE IF NOT EXISTS schema_migrations (
  id INT AUTO_INCREMENT PRIMARY KEY,
  filename VARCHAR(255) NOT NULL UNIQUE,
  applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
