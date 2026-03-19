const swaggerJsdoc = require('swagger-jsdoc');

const options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'D&D Assistant API',
      version: '1.0.0',
      description: 'API для приложения D&D Assistant - управление пользователями, персонажами, сессиями и друзьями',
      contact: {
        name: 'API Support',
      },
    },
    tags: [
      {
        name: 'Auth',
        description: 'Аутентификация и авторизация',
      },
      {
        name: 'User',
        description: 'Управление профилем пользователя',
      },
      {
        name: 'Friends',
        description: 'Управление друзьями и заявками в друзья',
      },
      {
        name: 'Sessions',
        description: 'Управление игровыми сессиями, участниками и ходами',
      },
      {
        name: 'Characters',
        description: 'Управление персонажами',
      },
      {
        name: 'Translation',
        description: 'Перевод текста',
      },
    ],
    servers: [
      {
        url: `http://localhost:${process.env.PORT || 3000}`,
        description: 'Development server',
      },
    ],
    components: {
      securitySchemes: {
        bearerAuth: {
          type: 'http',
          scheme: 'bearer',
          bearerFormat: 'JWT',
          description: 'JWT токен доступа. Формат: Bearer {token}',
        },
      },
      schemas: {
        Error: {
          type: 'object',
          properties: {
            error: {
              type: 'string',
              description: 'Сообщение об ошибке',
            },
          },
        },
        User: {
          type: 'object',
          properties: {
            id: { type: 'integer' },
            login: { type: 'string' },
            real_name: { type: 'string', nullable: true },
            age: { type: 'integer', nullable: true },
            experience: { type: 'string' },
            preferred_role: { type: 'string', enum: ['Мастер', 'Игрок'] },
            roles: { type: 'string', description: 'JSON массив ролей' },
            avatar_url: { type: 'string', nullable: true },
            created_at: { type: 'string', format: 'date-time' },
          },
        },
        Session: {
          type: 'object',
          properties: {
            id: { type: 'integer' },
            name: { type: 'string' },
            description: { type: 'string', nullable: true },
            master_id: { type: 'integer' },
            invite_code: { type: 'string', nullable: true },
            allow_join_by_code: { type: 'integer', enum: [0, 1] },
            is_active: { type: 'integer', enum: [0, 1] },
            current_round: { type: 'integer' },
            participants_count: { type: 'integer' },
            created_at: { type: 'string', format: 'date-time' },
          },
        },
        Participant: {
          type: 'object',
          properties: {
            id: { type: 'integer' },
            session_id: { type: 'integer' },
            user_id: { type: 'integer' },
            username: { type: 'string' },
            avatar_url: { type: 'string', nullable: true },
            role: { type: 'string', enum: ['player', 'npc', 'monster'] },
            character_id: { type: 'integer', nullable: true },
            character_name: { type: 'string', nullable: true },
            current_hp: { type: 'integer', nullable: true },
            max_hp: { type: 'integer', nullable: true },
            armor_class: { type: 'integer', nullable: true },
            initiative: { type: 'integer' },
            is_active: { type: 'integer', enum: [0, 1] },
            created_at: { type: 'string', format: 'date-time' },
          },
        },
        Friend: {
          type: 'object',
          properties: {
            id: { type: 'integer' },
            username: { type: 'string' },
            role: { type: 'string' },
            experience: { type: 'string' },
            avatar_url: { type: 'string', nullable: true },
            real_name: { type: 'string', nullable: true },
            age: { type: 'integer', nullable: true },
            created_at: { type: 'string', format: 'date-time' },
          },
        },
        FriendRequest: {
          type: 'object',
          properties: {
            id: { type: 'string', description: 'Формат: user_id_friend_id' },
            requested_by_id: { type: 'integer', nullable: true },
            requested_to_id: { type: 'integer', nullable: true },
            username: { type: 'string' },
            status: { type: 'string', enum: ['pending', 'accepted', 'declined'] },
            avatar_url: { type: 'string', nullable: true },
          },
        },
        Character: {
          type: 'object',
          properties: {
            id: { type: 'integer' },
            user_id: { type: 'integer' },
            name: { type: 'string' },
            level: { type: 'integer' },
            experience: { type: 'integer' },
            race: { type: 'string' },
            character_class: { type: 'string' },
            background: { type: 'string' },
            alignment: { type: 'string' },
            ability_scores: { type: 'string', description: 'JSON объект' },
            inspiration: { type: 'integer', enum: [0, 1] },
            max_hp: { type: 'integer' },
            current_hp: { type: 'integer' },
            armor_class: { type: 'integer' },
            speed: { type: 'integer' },
            saving_throws: { type: 'string', description: 'JSON объект' },
            skills: { type: 'string', description: 'JSON объект' },
            expertise_skills: { type: 'string', description: 'JSON массив' },
            death_save_success: { type: 'integer' },
            death_save_fail: { type: 'integer' },
            hit_dice_type: { type: 'string' },
            hit_dice_used: { type: 'integer' },
            conditions: { type: 'string', description: 'JSON массив' },
            attacks: { type: 'string', description: 'JSON массив' },
            equipment: { type: 'string', description: 'JSON массив' },
            currency: { type: 'string', description: 'JSON объект' },
            known_spells: { type: 'string', description: 'JSON массив' },
            spell_slots: { type: 'string', description: 'JSON объект' },
            spellcasting_ability: { type: 'string', nullable: true },
          },
        },
      },
    },
    security: [
      {
        bearerAuth: [],
      },
    ],
  },
  apis: ['./routes/*.js'],
};

const swaggerSpec = swaggerJsdoc(options);

module.exports = swaggerSpec;

