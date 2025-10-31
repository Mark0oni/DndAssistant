const express = require('express');
const mysql = require('mysql2');
const bcrypt = require('bcryptjs');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

// Подключение к БД
const db = mysql.createConnection({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASS,
  database: process.env.DB_NAME
});

db.connect(err => {
  if (err) {
    console.error('ОШИБКА ПОДКЛЮЧЕНИЯ К MySQL:');
    console.error('Код ошибки:', err.code);
    console.error('Сообщение:', err.message);
    console.error('SQL State:', err.sqlState);
    process.exit(1);
  }
  console.log('MySQL подключён как', process.env.DB_USER + '@' + process.env.DB_HOST);
});

// === РЕГИСТРАЦИЯ ===
app.post('/api/register', async (req, res) => {
  const { login, password, real_name, age, experience, preferred_role } = req.body;

  // Валидация
  if (!login || !password || !experience || !preferred_role) {
    return res.status(400).json({ error: 'Заполните обязательные поля' });
  }

  if (password.length < 6) {
    return res.status(400).json({ error: 'Пароль должен быть ≥6 символов' });
  }

  try {
    // Проверка уникальности логина
    const [rows] = await db.promise().query('SELECT * FROM users WHERE login = ?', [login]);
    if (rows.length > 0) {
      return res.status(400).json({ error: 'Логин уже занят' });
    }

    // Хеширование пароля
    const salt = await bcrypt.genSalt(10);
    const password_hash = await bcrypt.hash(password, salt);

    // Сохранение
    const [result] = await db.promise().query(
      `INSERT INTO users (login, password_hash, real_name, age, experience, preferred_role)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [login, password_hash, real_name || null, age || null, experience, preferred_role]
    );

    res.status(201).json({
      message: 'Пользователь зарегистрирован',
      userId: result.insertId
    });

  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Ошибка сервера' });
  }
});

const PORT = process.env.PORT || 3000;

app.post('/api/login', async (req, res) => {
  const { login, password } = req.body;

  if (!login || !password) {
    return res.status(400).json({ error: 'Введите логин и пароль' });
  }

  try {
    const [rows] = await db.promise().query('SELECT * FROM users WHERE login = ?', [login]);
    if (rows.length === 0) {
      return res.status(400).json({ error: 'Неверный логин или пароль' });
    }

    const user = rows[0];
    const match = await bcrypt.compare(password, user.password_hash);
    if (!match) {
      return res.status(400).json({ error: 'Неверный логин или пароль' });
    }

    res.json({
      message: 'Успешный вход',
      user: {
        id: user.id,
        login: user.login,
        real_name: user.real_name,
        preferred_role: user.preferred_role,
      }
    });

  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Ошибка сервера' });
  }
});
app.listen(PORT, () => {
  console.log(`Сервер запущен: http://localhost:${PORT}`);
});