const express = require('express');
const mysql = require('mysql2');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

// === НАСТРОЙКА БАЗЫ ДАННЫХ ===
const db = mysql.createConnection({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASS,
  database: process.env.DB_NAME
});

db.connect(err => {
  if (err) {
    console.error('MySQL error:', err);
    process.exit(1);
  }
  console.log('MySQL connected');
});

// === МАРШРУТЫ API ===
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) return res.status(401).json({ error: 'Токен не предоставлен' });

  jwt.verify(token, process.env.JWT_ACCESS_SECRET, (err, user) => {
    if (err) return res.status(403).json({ error: 'Неверный токен' });
    req.user = user;
    next();
  });
};

// ПОЛУЧЕНИЕ ДАННЫХ ПОЛЬЗОВАТЕЛЯ
app.get('/api/user', authenticateToken, async (req, res) => {
  try {
    const [rows] = await db.promise().query('SELECT * FROM users WHERE id = ?', [req.user.userId]);
    if (rows.length === 0) return res.status(404).json({ error: 'Пользователь не найден' });
    res.json(rows[0]);
  } catch (err) {
    res.status(500).json({ error: 'Ошибка сервера' });
  }
});

// РЕГИСТРАЦИЯ
app.post('/api/register', async (req, res) => {
  const { login, password, real_name, age, experience, preferred_role } = req.body;

  if (!login || !password || !experience || !preferred_role) {
    return res.status(400).json({ error: 'Заполните обязательные поля' });
  }

  if (password.length < 6) {
    return res.status(400).json({ error: 'Пароль должен быть ≥6 символов' });
  }

  try {
    const [rows] = await db.promise().query('SELECT * FROM users WHERE login = ?', [login]);
    if (rows.length > 0) {
      return res.status(400).json({ error: 'Логин уже занят' });
    }

    const salt = await bcrypt.genSalt(10);
    const password_hash = await bcrypt.hash(password, salt);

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

// ЛОГИН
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

    const accessToken = jwt.sign(
      { userId: user.id, login: user.login },
      process.env.JWT_ACCESS_SECRET,
      { expiresIn: '15m' }
    );

    const refreshToken = jwt.sign(
      { userId: user.id },
      process.env.JWT_REFRESH_SECRET,
      { expiresIn: '30d' }
    );

    await db.promise().query(
      'INSERT INTO refresh_tokens (user_id, token) VALUES (?, ?) ON DUPLICATE KEY UPDATE token = ?',
      [user.id, refreshToken, refreshToken]
    );

    res.json({
      message: 'Успешный вход',
      user: {
        id: user.id,
        login: user.login,
        real_name: user.real_name,
        preferred_role: user.preferred_role,
      },
      accessToken,
      refreshToken
    });

  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Ошибка сервера' });
  }
});

// ОБНОВЛЕНИЕ ТОКЕНА
app.post('/api/refresh', async (req, res) => {
  const { refreshToken } = req.body;
  if (!refreshToken) return res.status(401).json({ error: 'Токен не предоставлен' });

  try {
    const [rows] = await db.promise().query('SELECT * FROM refresh_tokens WHERE token = ?', [refreshToken]);
    if (rows.length === 0) return res.status(403).json({ error: 'Недействительный токен' });

    jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET, async (err, decoded) => {
      if (err) return res.status(403).json({ error: 'Токен истёк' });

      const userId = decoded.userId;
      const [userRows] = await db.promise().query('SELECT login FROM users WHERE id = ?', [userId]);
      const login = userRows[0].login;

      const newAccessToken = jwt.sign(
        { userId, login },
        process.env.JWT_ACCESS_SECRET,
        { expiresIn: '15m' }
      );

      res.json({ accessToken: newAccessToken });
    });
  } catch (err) {
    res.status(500).json({ error: 'Ошибка сервера' });
  }
});

// ВЫХОД
app.post('/api/logout', async (req, res) => {
  const { refreshToken } = req.body;
  if (refreshToken) {
    await db.promise().query('DELETE FROM refresh_tokens WHERE token = ?', [refreshToken]);
  }
  res.json({ message: 'Успешный выход' });
});

// === ЗАПУСК СЕРВЕРА ===
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Сервер запущен: http://localhost:${PORT}`);
});