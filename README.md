# Service Desk — Система учёта оборудования

Комплексная информационная система для учёта оборудования, управления заявками на ремонт и контроля графика технического обслуживания (ТО).

## Архитектура проекта

* **`backend/`** — REST API на базе **FastAPI**, **SQLAlchemy** и **PostgreSQL** (аутентификация JWT, ролевая модель).
* **`web/`** — Веб-интерфейс администратора и диспетчера на **NiceGUI**.
* **`desktop/`** — Настольный клиент для инженеров на **PyQt6**.
* **`mobile/`** — Кроссплатформенный клиент (Android / Windows) на **Flutter**.
* **`db/`** — SQL-скрипты инициализации схемы (`init.sql`) и тестовых данных (`seed.sql`).

---

## Быстрый старт

### 1. Подготовка базы данных (PostgreSQL)
1. Создайте базу данных `service_desk` в PostgreSQL.
2. Выполните SQL-скрипты из папки `db/`:
   ```bash
   psql -U postgres -d service_desk -f db/init.sql
   psql -U postgres -d service_desk -f db/seed.sql
   ```
3. Создайте файл `.env` в корне проекта и укажите строку подключения и секретный ключ:
   ```env
   DATABASE_URL=postgresql://postgres:ваш_пароль@localhost:5432/service_desk
   SECRET_KEY=your-super-secret-key
   ```

### 2. Установка зависимостей Python
Из корневой папки проекта создайте виртуальное окружение и установите пакеты:
```bash
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```

### 3. Запуск Backend (обязательно первым)
Бэкенд должен быть запущен до старта любого из клиентских приложений:
```bash
uvicorn backend.main:app --host 0.0.0.0 --port 8000 --reload
```
Документация API (Swagger) будет доступна по адресу: `http://127.0.0`

---

## Запуск клиентских приложений

> **Тестовые учётные данные по умолчанию:**  
> Логин: `admin` | Пароль: `secret`

### Веб-клиент (NiceGUI)
В отдельном терминале из корня проекта:
```bash
python web/app.py
```
Откройте в браузере: `http://localhost:8081`

### Десктопный клиент (PyQt6)
В отдельном терминале из корня проекта:
```bash
python desktop/main.py
```

### Мобильный клиент (Flutter)
Перейдите в папку `mobile`, загрузите зависимости и запустите на нужном устройстве:
```bash
cd mobile
flutter pub get

# Запуск как приложение Windows
flutter run -d windows

# Запуск на эмуляторе Android (адрес сервера автоматически настраивается на 10.0.2.2:8000)
flutter run
```

#### Запуск автотестов мобильного клиента:
```bash
cd mobile
flutter test
```
