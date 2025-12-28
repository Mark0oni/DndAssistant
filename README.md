<div align="center">

# 🐉 DnD Assistant

**Мобильный помощник для Dungeons & Dragons 5-й редакции**  
_Курсовой проект (7 семестр) → Диплом (8 семестр)_

[![Flutter](https://img.shields.io/badge/Flutter-3.24-blue?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5-blue?logo=dart)](https://dart.dev)
[![Node.js](https://img.shields.io/badge/Node.js-20-green?logo=node.js)](https://nodejs.org)
[![MySQL](https://img.shields.io/badge/MySQL-8.0-blue?logo=mysql)](https://mysql.com)

</div>

---

## 🎯 **Описание**

**DnD Assistant** — это **мобильное приложение на Flutter**, которое помогает:

- **Игрокам**: создавать и хранить листы персонажей, отслеживать прогресс.
- **Мастерам (DM)**: генерировать случайные события, управлять боями, хранить сессии.
- **Новичкам**: быстро войти в игру через туториалы и быстрый старт.

---

## ✨ **Ключевые возможности**

| Функция                             | Статус      |
| ----------------------------------- | ----------- |
| Регистрация / Авторизация           | Done        |
| Хранение данных в MySQL             | Done        |
| Безопасность: `.env` + `.gitignore` | Done        |
| API: Open5e (монстры, заклинания)   | In Progress |
| Листы персонажей                    | Planned     |
| Генерация NPC / историй (AI)        | Planned     |
| Оффлайн-доступ к правилам           | Planned     |

---

## 🛠 **Технологический стек**

### **Frontend (Flutter)**

- **Язык**: Dart
- **Фреймворк**: Flutter 3.24ы
- **Архитектура**: Clean + Stateful
- **Секреты**: `flutter_dotenv`
- **HTTP**: `http` + `ApiService`

### **Backend**

- **Язык**: Node.js (Express)
- **БД**: MySQL 8.0
- **Хеширование**: `bcryptjs`
- **CORS**: Разрешён для Flutter

### **API**

- [Open5e API](https://api.open5e.com/v1/) — монстры, заклинания, классы
- [Yandex Translate API](https://cloud.yandex.ru/docs/translate/) — автоматический перевод справочника на русский
