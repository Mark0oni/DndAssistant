<div align="center">

# 🐉 DnD Assistant

**Мобильный помощник для Dungeons & Dragons 5-й редакции**  
_Full-stack pet project: Flutter + Node.js + MySQL_

[![Flutter](https://img.shields.io/badge/Flutter-3.24-blue?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5-blue?logo=dart)](https://dart.dev)
[![Node.js](https://img.shields.io/badge/Node.js-20-green?logo=node.js)](https://nodejs.org)
[![MySQL](https://img.shields.io/badge/MySQL-8.0-blue?logo=mysql)](https://mysql.com)

</div>

---

## 🎯 **О проекте**

**DnD Assistant** - мобильное приложение для игроков и мастеров DnD, где я реализовал полный цикл разработки:  
от клиентского интерфейса и состояния приложения до backend API, базы данных, авторизации и документации.

### Что важно для работодателя

- Проект покрывает **реальный продуктовый сценарий**: мультипользовательские сессии, роли, синхронизация данных.
- Реализован **full-stack подход**: Flutter client + Express API + MySQL.
- Использованы практики, близкие к продакшену: JWT auth, secure storage, Swagger, env-конфигурация.

---

## ✨ **Ключевые возможности**

| Функция                                            | Статус |
| -------------------------------------------------- | ------ |
| Регистрация / Авторизация (JWT + refresh + logout) | Done   |
| Профиль пользователя (роль, пароль, аватар)        | Done   |
| Безопасность: `.env`, `bcryptjs`, access/refresh   | Done   |
| Система друзей (заявки, принятие, отклонение)      | Done   |
| Игровые сессии: создание, инвайты, подключение     | Done   |
| Управление участниками сессии                      | Done   |
| Combat flow: инициатива, порядок ходов, раунды, HP | Done   |
| Синхронизация персонажей с backend                 | Done   |
| Листы персонажей в мобильном приложении            | Done   |
| Оффлайн-доступ к правилам / справочнику            | Done   |
| Интеграция Open5e API                              | Done   |
| Swagger-документация API                           | Done   |
| Ролевая модель доступа (Player / Master)           | Done   |
| Разделение на frontend / backend / database        | Done   |

---

## 🛠 **Технологический стек и инструменты**

### **Frontend (Flutter)**

- **Flutter / Dart**
- **State management**: `provider`
- **Работа с API**: `http`
- **Локальное хранение**: `sqflite`, `shared_preferences`
- **Безопасное хранение токенов**: `flutter_secure_storage`
- **Конфигурация окружений**: `flutter_dotenv`

### **Backend**

- **Node.js / Express**
- **MySQL (`mysql2`)**
- **Аутентификация**: `jsonwebtoken`
- **Хеширование паролей**: `bcryptjs`
- **Документация API**: `swagger-jsdoc`, `swagger-ui-express`
- **Dev tooling**: `nodemon`, `husky`

### **Внешние API**

- [Open5e API](https://api.open5e.com/v1/) - монстры, заклинания, классы
- [Yandex Translate API](https://cloud.yandex.ru/docs/translate/) - перевод контента справочника

---

## 🧱 **Архитектура**

### **Frontend**

- Feature-based структура модулей: `auth`, `characters`, `sessions`, `reference`, `friends`
- Отдельный слой моделей/репозиториев/провайдеров
- Локальный storage для offline сценариев и быстрого доступа к данным

### **Backend**

- REST API на `Express`
- JWT middleware и проверка ролей для защищенных endpoint'ов
- API для auth, профиля, друзей, сессий, хода боя и синхронизации персонажей
- Интерактивная документация через Swagger UI (`/api-docs`)

---

## 🚀 **Быстрый запуск**

### **Backend**

```bash
cd backend
npm install
cp .env.example .env
npm run dev
```

Заполни `backend/.env`:

```env
DB_HOST=localhost
DB_USER=your_username
DB_PASS=your_password
DB_NAME=dnd_assistant
PORT=3000
```

Swagger UI:

```text
http://localhost:3000/api-docs
```

### **Flutter**

```bash
flutter pub get
cp .env.example .env.development
flutter run
```

Пример `.env.development`:

```env
API_BASE_URL=http://localhost:3000/api
```

Для эмулятора Android обычно используется:

```env
API_BASE_URL=http://10.0.2.2:3000/api
```

---

## 🔌 **API overview**

- **Auth**: `/api/register`, `/api/login`, `/api/refresh`, `/api/logout`
- **User**: `/api/user`, `/api/user/profile`, `/api/user/password`, `/api/user/avatar`, `/api/user/role`
- **Friends**: `/api/friends`, `/api/friends/requests/*`
- **Sessions**: `/api/sessions/*`, `/api/sessions/join`, `/api/sessions/:id/next-turn`
- **Characters**: `/api/characters/sync`, `/api/characters/:id`

Полный список endpoint'ов доступен в Swagger UI.

---

## 💼 **Почему этот проект релевантен для найма**

- Умею доводить задачу до рабочего результата: от идеи до запускаемого продукта.
- Пишу не только UI, но и backend-логику, API-контракты и хранение данных.
- Работаю с безопасностью: токены, хранение секретов, разграничение прав.
- Умею структурировать проект и поддерживать читаемую документацию.
- Готов к командной разработке: понятная архитектура, прозрачный запуск, roadmap.

---

## 🗺 **Roadmap**

- [ ] Улучшить AI-сценарии (генерация NPC/квестов с учетом контекста сессии)
- [ ] Расширить offline-first слой для справочника и персонажей
- [ ] Добавить интеграционные тесты ключевых backend-сценариев
- [ ] Настроить CI pipeline (`lint` / `test` / `build`)

---

## 👨‍💻 **Автор**

**Markoni**  
Flutter / Dart Developer (Junior)  
Открыт к стажировке и junior-позициям в mobile/full-stack разработке.
