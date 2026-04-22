const Joi = require('joi');

/** Максимальное количество символов для перевода текста. */
const TRANSLATE_TEXT_MAX = 50_000;
const PASSWORD_LATIN_REGEX = /[A-Za-z]/;

/** Схема для регистрации пользователя. */
const registerBodySchema = Joi.object({
  login: Joi.string().trim().min(1).max(64).required().messages({
    'any.required': 'Заполните обязательные поля',
    'string.empty': 'Заполните обязательные поля',
  }),
  email: Joi.string().trim().email().max(255).required().messages({
    'any.required': 'Введите email',
    'string.empty': 'Введите email',
    'string.email': 'Введите корректный email',
  }),
  password: Joi.string().min(10).max(256).pattern(PASSWORD_LATIN_REGEX).required().messages({
    'any.required': 'Заполните обязательные поля',
    'string.min': 'Пароль должен быть ≥10 символов',
    'string.pattern.base': 'Пароль должен содержать латинские буквы',
  }),
  real_name: Joi.string().trim().max(200).allow(null).empty('').default(null),
  age: Joi.number().integer().min(13).max(120).allow(null).optional(),
  experience: Joi.string().trim().min(1).max(100).required().messages({
    'any.required': 'Заполните обязательные поля',
    'string.empty': 'Заполните обязательные поля',
  }),
  preferred_role: Joi.string().trim().min(1).max(50).required().messages({
    'any.required': 'Заполните обязательные поля',
    'string.empty': 'Заполните обязательные поля',
  }),
});

/** Схема для входа в систему. */
const loginBodySchema = Joi.object({
  login: Joi.string().trim().min(1).max(64).required().messages({
    'any.required': 'Введите логин и пароль',
    'string.empty': 'Введите логин и пароль',
  }),
  password: Joi.string().min(1).max(256).required().messages({
    'any.required': 'Введите логин и пароль',
    'string.empty': 'Введите логин и пароль',
  }),
});

/** Схема для обновления токена. */
const refreshBodySchema = Joi.object({
  refreshToken: Joi.string().trim().min(1).max(12_000).required(),
});

/** Схема для изменения пароля. */
const changePasswordBodySchema = Joi.object({
  oldPassword: Joi.string().min(1).max(256).required().messages({
    'any.required': 'Заполните все поля',
    'string.empty': 'Заполните все поля',
  }),
  newPassword: Joi.string().min(10).max(256).pattern(PASSWORD_LATIN_REGEX).required().messages({
    'any.required': 'Заполните все поля',
    'string.empty': 'Заполните все поля',
    'string.min': 'Новый пароль должен быть ≥10 символов',
    'string.pattern.base': 'Пароль должен содержать латинские буквы',
  }),
});

/** Схема для забытого пароля. */
const forgotPasswordBodySchema = Joi.object({
  email: Joi.string().trim().email().max(255).required().messages({
    'any.required': 'Введите email',
    'string.empty': 'Введите email',
    'string.email': 'Введите корректный email',
  }),
});

/** Схема для сброса пароля. */
const resetPasswordBodySchema = Joi.object({
  token: Joi.string().trim().min(16).max(512).required().messages({
    'any.required': 'Токен сброса обязателен',
    'string.empty': 'Токен сброса обязателен',
  }),
  newPassword: Joi.string().min(10).max(256).pattern(PASSWORD_LATIN_REGEX).required().messages({
    'any.required': 'Заполните все поля',
    'string.empty': 'Заполните все поля',
    'string.min': 'Новый пароль должен быть ≥10 символов',
    'string.pattern.base': 'Пароль должен содержать латинские буквы',
  }),
});

/** Схема для перевода текста. */
const translateBodySchema = Joi.object({
  text: Joi.string().trim().min(1).max(TRANSLATE_TEXT_MAX).required().messages({
    'any.required': 'Текст для перевода обязателен',
    'string.empty': 'Текст для перевода обязателен',
  }),
  target: Joi.string().valid('ru').default('ru').messages({
    'any.only': 'Поддерживается только перевод на русский (ru)',
  }),
});

/** URL или data URL / base64; должно оставаться под глобальным ограничением JSON body. */

/** Максимальное количество символов для URL аватара. */  
const AVATAR_URL_MAX = 1_500_000;

/** Схема для обновления аватара. */
const updateAvatarBodySchema = Joi.object({
  avatarUrl: Joi.string().min(1).max(AVATAR_URL_MAX).required().messages({
    'any.required': 'URL аватара обязателен',
    'string.empty': 'URL аватара обязателен',
  }),
});

/** Схема для обновления роли пользователя. */
const updateUserRoleBodySchema = Joi.object({
  role: Joi.string().valid('Мастер', 'Игрок').required().messages({
    'any.required': 'Роль должна быть "Мастер" или "Игрок"',
    'any.only': 'Роль должна быть "Мастер" или "Игрок"',
  }),
  add: Joi.boolean().default(true),
});

/** Схема для обновления профиля пользователя. */
const updateUserProfileBodySchema = Joi.object({
  username: Joi.string().trim().min(1).max(50).required().messages({
    'string.empty': 'Имя пользователя не может быть пустым',
    'any.required': 'Имя пользователя обязательно',
  }),
  email: Joi.string().trim().email().max(255).required().messages({
    'any.required': 'Введите email',
    'string.empty': 'Введите email',
    'string.email': 'Введите корректный email',
  }),
  realName: Joi.alternatives()
    .try(Joi.string().trim().max(100), Joi.valid(null, ''))
    .optional(),
  age: Joi.number()
    .integer()
    .min(13)
    .max(120)
    .allow(null)
    .empty('')
    .optional()
    .messages({
      'number.base': 'Возраст должен быть числом от 13 до 120 или пустым',
    }),
  experience: Joi.string().trim().max(50).allow('', null).optional(),
});

/** Схема для запроса в друзья. */
const friendRequestBodySchema = Joi.object({
  username: Joi.string().trim().min(1).max(64).required().messages({
    'string.empty': 'Логин обязателен',
    'any.required': 'Логин обязателен',
  }),
});

/** Схема для композитного ID заявки в друзья. */
const friendRequestCompositeIdParamSchema = Joi.object({
  id: Joi.string()
    .pattern(/^\d+_\d+$/)
    .required()
    .messages({ 'string.pattern.base': 'Неверный формат ID заявки' }),
});

/** Схема для числового ID друга. */
const numericUserIdParamSchema = Joi.object({
  id: Joi.string()
    .pattern(/^\d+$/)
    .required()
    .messages({ 'string.pattern.base': 'Неверный ID друга' }),
});

/** Схема для ID сессии. */
const sessionPathIdParamSchema = Joi.object({
  id: Joi.string()
    .pattern(/^\d+$/)
    .required()
    .messages({ 'string.pattern.base': 'Неверный ID сессии' }),
});

/** Схема для ID участника сессии. */
const sessionParticipantPathParamSchema = Joi.object({
  id: Joi.string().pattern(/^\d+$/).required().messages({ 'string.pattern.base': 'Неверный ID сессии' }),
  participantId: Joi.string()
    .pattern(/^\d+$/)
    .required()
    .messages({ 'string.pattern.base': 'Неверный ID участника' }),
});

/** Схема для создания сессии. */
const createSessionBodySchema = Joi.object({
  name: Joi.string().trim().min(1).max(255).required().messages({
    'string.empty': 'Введите название',
    'any.required': 'Введите название',
  }),
  description: Joi.string().allow('').max(10_000).default(''),
  allowJoinByCode: Joi.boolean().default(false),
});

/** Схема для обновления сессии. */
const updateSessionBodySchema = Joi.object({
  name: Joi.string().trim().min(1).max(255).optional(),
  description: Joi.alternatives().try(Joi.string().max(10_000), Joi.allow(null)).optional(),
  allowJoinByCode: Joi.boolean().optional(),
})
  .min(1)
  .messages({ 'object.min': 'Передайте хотя бы одно поле для обновления' });

/** Схема для присоединения к сессии по инвайт-коду. */
const sessionJoinInviteCodeBodySchema = Joi.object({
  inviteCode: Joi.string().trim().min(1).max(64).required().messages({
    'string.empty': 'inviteCode обязателен',
    'any.required': 'inviteCode обязателен',
  }),
});

/** Схема для приглашения друга в сессию. */
  const sessionInviteFriendBodySchema = Joi.object({
  friendId: Joi.number().integer().positive().required().messages({
    'any.required': 'friendId обязателен',
  }),
});

/** Схема для обновления HP участника сессии. */
const participantHpBodySchema = Joi.object({
  hp: Joi.number().required().messages({
    'any.required': 'Поле hp обязательно',
  }),
});

/** Схема для добавления NPC участника сессии. */
const addNpcParticipantBodySchema = Joi.object({
  role: Joi.string().valid('npc', 'monster').required(),
  name: Joi.string().trim().min(1).max(255).required(),
  hp: Joi.number().integer().min(0).optional(),
  ac: Joi.number().integer().min(0).optional(),
  initiative: Joi.number().integer().optional(),
});

/** Схема для хода боя. */
const combatTurnBodySchema = Joi.object({
  participant_id: Joi.number().integer().positive().required().messages({
    'any.required': 'participant_id обязателен',
  }),
  action: Joi.string().trim().max(10_000).allow('').default(''),
});

/** Схема для обновления персонажа участника сессии. */
const sessionParticipantCharacterBodySchema = Joi.object({
  character_id: Joi.number().integer().positive().allow(null).optional(),
}).default({});

/** Схема для числового ID персонажа. */
const numericCharacterIdParamSchema = Joi.object({
  id: Joi.string()
    .pattern(/^\d+$/)
    .required()
    .messages({ 'string.pattern.base': 'Неверный ID персонажа' }),
});

module.exports = {
  registerBodySchema,
  loginBodySchema,
  refreshBodySchema,
  changePasswordBodySchema,
  forgotPasswordBodySchema,
  resetPasswordBodySchema,
  translateBodySchema,
  updateAvatarBodySchema,
  updateUserRoleBodySchema,
  updateUserProfileBodySchema,
  friendRequestBodySchema,
  friendRequestCompositeIdParamSchema,
  numericUserIdParamSchema,
  sessionPathIdParamSchema,
  sessionParticipantPathParamSchema,
  createSessionBodySchema,
  updateSessionBodySchema,
  sessionJoinInviteCodeBodySchema,
  sessionInviteFriendBodySchema,
  participantHpBodySchema,
  addNpcParticipantBodySchema,
  combatTurnBodySchema,
  sessionParticipantCharacterBodySchema,
  numericCharacterIdParamSchema,
  TRANSLATE_TEXT_MAX,
};
