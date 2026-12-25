# BlindCode — Тренажёр слепой печати и скорости кода

**BlindCode** — интерактивный тренажёр слепой печати на реальных сниппетах кода, UI, БД и текста (**18 треков**, **648 уроков** на Python, JS/TS, PHP, Go, Java, C#, Rust, React, HTML, CSS, SQL, MySQL, MongoDB, Redis, EN/RU/KZ) с телеметрией WPM, точностью, серией попаданий, режимом **Blind** (скрытый ввод) и **Sudden Death** (до первой ошибки).

---

## Архитектура проекта

- **Frontend (`frontend/`)**: React 18 + TypeScript + Vite + Tailwind CSS, раздаётся через **Nginx** с reverse-proxy `/api/` на бэкенд.
- **Backend (`backend/`)**: Node.js 20 + Express + TypeScript, транзакционные SQL-миграции (`backend/migrations/`), REST API.
- **База данных**: **PostgreSQL 16** (локально в Docker) / **Neon PostgreSQL** (в продакшене с обязательным SSL/TLS).
- **Инфраструктура**: Multi-stage `Dockerfile` для фронта и бэка, `docker-compose.yml` с отдельным сервисом миграций `migrate` и Blueprint `render.yaml` для **Render**.

---

## Безопасность и режим гостя

1. **Гостевой режим без обязательной регистрации**:
   - Неавторизованный пользователь может играть во все режимы и видеть свои локальные рекорды (`localStorage`), а также видеть свой лучший локальный результат в общей таблице лидеров с бейджем `LOCAL`.
   - **Гостевые забеги никогда не отправляются на сервер и не попадают в PostgreSQL** (ограничение на уровне UI, middleware `requireAuth` на `POST /api/runs` и `user_id UUID NOT NULL` в БД).
2. **Защита бэкенда и БД**:
   - **HTTPS & HSTS**: `FORCE_HTTPS=true`, `trust proxy`, `helmet` (CSP, HSTS, `X-Frame-Options: DENY`, `nosniff`).
   - **Пароли и сессии**: хэширование `scrypt` с солью + `crypto.timingSafeEqual`, JWT в `HttpOnly` + `SameSite` + `Secure` (в prod) cookie.
   - **PostgreSQL & Anti-cheat**: параметризованные запросы (`$1, $2`), SSL/TLS (`rejectUnauthorized: true`) для Neon, валидация `zod`, rate limiting (`express-rate-limit`), серверный пересчёт WPM и отсев нереалистичных значений.

---

## Локальный запуск через Docker

1. Запустите весь стек (PostgreSQL + автоматические миграции + Backend + Frontend/Nginx):
   ```bash
   docker compose up -d --build
   ```
2. Откройте приложение в браузере:
   - Фронтенд (через Nginx): `http://localhost:8080`
   - Healthcheck API: `http://localhost:8080/api/health`
3. Остановка и очистка:
   ```bash
   docker compose down -v
   ```

---

## Деплой на Render + Neon PostgreSQL

1. Создайте проект и базу данных в **Neon** (`neon.tech`) и скопируйте строку подключения вида:
   ```text
   postgresql://<user>:<password>@<endpoint>.neon.tech/<dbname>?sslmode=require
   ```
2. Подключите репозиторий на **Render** через Blueprint (`render.yaml`) — Render создаст два Docker-сервиса:
   - `blindcode-api` (Backend + автоматические миграции при старте через `AUTO_MIGRATE=true`)
   - `blindcode-web` (Frontend + Nginx reverse proxy)
3. Задайте переменные окружения в Render:
   - В `blindcode-api`:
     - `DATABASE_URL` = строка подключения Neon (`?sslmode=require`)
     - `CORS_ORIGIN` = URL вашего фронтенда (например, `https://blindcode-web.onrender.com`)
   - В `blindcode-web`:
     - `API_UPSTREAM` = URL вашего бэкенда (например, `https://blindcode-api.onrender.com`)
4. После деплоя проверьте:
   - Liveness (не будит Neon): `https://<your-web>.onrender.com/api/health` → `{"status":"ok"}`
   - Readiness (проверка БД): `https://<your-web>.onrender.com/api/health/ready` → `{"status":"ok","database":"connected"}`

---

## Оптимизации под Free Tier (Render / Neon)

- **Лёгкий `/api/health`** не делает запрос к PostgreSQL, чтобы Render healthcheck не держал Neon активным 24/7.
- **Neon connection pooling & кэш:** пул ограничен (`max: 5`, `idleTimeoutMillis: 20_000`), статический эндпоинт `/api/snippets` кэшируется в памяти (10 мин) с `Cache-Control: public, max-age=600`, лидерборд — на 15 с с мгновенной инвалидацией при новом рекорде. Добавлены индексы (миграция `015_audit_indexes.sql`).
- **Устойчивый фронтенд:** при ответе API дольше 2.5 с показывается баннер пробуждения сервера; запросы `502`/`503`/`504` автоматически повторяются с задержкой; тяжёлые модалки и графики вынесены в lazy-чанки (`React.lazy` + `manualChunks`), добавлены `ErrorBoundary` и страница `404`.
- **Nginx & кэширование статики:** `proxy_read_timeout 65s` для холодных стартов Render, `gzip`, `Cache-Control: public, max-age=31536000, immutable` для `/assets/` и `no-cache` для `/index.html`.

---

## Проверки и тесты

### Backend
```bash
cd backend
npm run typecheck
npm test
npm run build
```

### Frontend
```bash
cd frontend
npm run lint
npm run typecheck
npm test
npm run build
```

---

## CI/CD (GitHub Actions + Render + Neon)

В репозитории настроен workflow [`.github/workflows/ci-cd.yml`](.github/workflows/ci-cd.yml), который запускается при каждом `push` в `main` и `pull_request`:

1. **`ci` (проверка качества и контейнеров)**:
   - Typecheck и сборка `backend/` и `frontend/`.
   - Поднятие тестового `postgres:16-alpine`, прогон миграций `dist/db/migrate.js` и smoke-тест API (`/api/health`, `/api/snippets`, отказ `401` для гостевого `POST /api/runs`).
   - Тестовая сборка Docker-образов `./backend` и `./frontend`.
2. **`deploy` (миграции Neon и деплой на Render)**:
   - Опциональные GitHub Secrets (`Settings → Secrets and variables → Actions`):
     - `NEON_DATABASE_URL` — если задан, миграции применяются к **Neon PostgreSQL** прямо из CI (дополнительно к `AUTO_MIGRATE=true` на старте `blindcode-api`).
     - `RENDER_API_DEPLOY_HOOK_URL` и `RENDER_WEB_DEPLOY_HOOK_URL` — если заданы, триггерят деплой на Render строго после зелёного `ci` (иначе Render Blueprint автоматически деплоит `main`).
