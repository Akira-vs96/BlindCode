-- 003: Expand BlindCode schema for 18 programming/UI/DB/text tracks & educational breakdowns
ALTER TABLE snippets DROP CONSTRAINT IF EXISTS snippets_language_check;
ALTER TABLE snippets DROP CONSTRAINT IF EXISTS snippets_difficulty_check;
ALTER TABLE snippets DROP CONSTRAINT IF EXISTS snippets_category_check;
ALTER TABLE typing_runs DROP CONSTRAINT IF EXISTS typing_runs_language_check;

ALTER TABLE snippets ALTER COLUMN language TYPE VARCHAR(24);
ALTER TABLE typing_runs ALTER COLUMN language TYPE VARCHAR(24);

UPDATE snippets SET language = 'text_en' WHERE language = 'text';
UPDATE typing_runs SET language = 'text_en' WHERE language = 'text';

ALTER TABLE snippets
  ADD COLUMN IF NOT EXISTS category VARCHAR(24) NOT NULL DEFAULT 'code',
  ADD COLUMN IF NOT EXISTS step_order SMALLINT NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS topic VARCHAR(100) NOT NULL DEFAULT '',
  ADD COLUMN IF NOT EXISTS summary TEXT NOT NULL DEFAULT '',
  ADD COLUMN IF NOT EXISTS key_concepts TEXT[] NOT NULL DEFAULT '{}';

ALTER TABLE snippets
  ADD CONSTRAINT snippets_language_check CHECK (
    language IN (
      'python', 'js', 'ts', 'php', 'go', 'java', 'csharp', 'rust',
      'react', 'html', 'css',
      'sql', 'mysql', 'mongodb', 'redis',
      'text_en', 'text_ru', 'text_kz'
    )
  ),
  ADD CONSTRAINT snippets_difficulty_check CHECK (
    difficulty IN ('easy', 'medium', 'hard', 'expert')
  ),
  ADD CONSTRAINT snippets_category_check CHECK (
    category IN ('code', 'ui', 'db', 'text')
  );

ALTER TABLE typing_runs
  ADD CONSTRAINT typing_runs_language_check CHECK (
    language IN (
      'python', 'js', 'ts', 'php', 'go', 'java', 'csharp', 'rust',
      'react', 'html', 'css',
      'sql', 'mysql', 'mongodb', 'redis',
      'text_en', 'text_ru', 'text_kz'
    )
  );

CREATE INDEX IF NOT EXISTS idx_snippets_category_lang_step
  ON snippets (category, language, step_order);

-- Enrich existing seeded snippets with categories, progression steps, and Russian learning explanations
UPDATE snippets SET
  category = 'code',
  step_order = 2,
  topic = 'Асинхронные таймеры и замыкания',
  summary = 'Функция debounce откладывает вызов переданного коллбэка до тех пор, пока пользователь не перестанет вызывать её в течение заданной задержки. Незаменима для поиска, автодополнения и resize-событий.',
  key_concepts = ARRAY['closure (замыкание)', '...args rest-параметры', 'clearTimeout', 'setTimeout']
WHERE slug = 'js-debounce-hook';

UPDATE snippets SET
  category = 'code',
  step_order = 4,
  topic = 'Устойчивые HTTP-запросы (API)',
  summary = 'Обёртка над fetch с автоматическими повторами при сетевых ошибках или неуспешных HTTP-статусах. Показывает базовый паттерн retry-цикла для клиентских интеграций.',
  key_concepts = ARRAY['async / await', 'res.ok проверка', 'try / catch', 'throw err']
WHERE slug = 'js-fetch-retry';

UPDATE snippets SET
  category = 'code',
  step_order = 5,
  topic = 'Структуры данных и кэш в памяти',
  summary = 'Компактный LRU-кэш на базе Map, который хранит порядок вставки ключей. При чтении элемент удаляется и вставляется заново в конец, обновляя его свежесть.',
  key_concepts = ARRAY['class constructor', 'new Map()', 'map.delete + set', 'O(1) lookup']
WHERE slug = 'js-lru-cache';

UPDATE snippets SET
  category = 'code',
  step_order = 2,
  topic = 'Rate Limiting (защита API)',
  summary = 'Простой фильтр скользящего окна: отбрасывает метки времени старше 60 секунд и отклоняет запрос, если лимит исчерпан. Защищает эндпоинты от спама и брутфорса.',
  key_concepts = ARRAY['array &$bucket по ссылке', 'array_filter fn($ts)', 'time()', 'strict bool']
WHERE slug = 'php-rate-limiter';

UPDATE snippets SET
  category = 'code',
  step_order = 4,
  topic = 'Безопасная работа с БД через PDO',
  summary = 'Репозиторий пользователя с подготовленным SQL-выражением PDO. Параметры передаются отдельно от запроса через :u, что полностью защищает от SQL-инъекций.',
  key_concepts = ARRAY['constructor property promotion', '$pdo->prepare()', 'LOWER(:u)', 'PDO::FETCH_ASSOC']
WHERE slug = 'php-pdo-repository';

UPDATE snippets SET
  category = 'code',
  step_order = 5,
  topic = 'Функциональный конвейер Middleware',
  summary = 'Собирает цепочку промежуточных обработчиков (авторизация, логи, CORS) вокруг основного ядра с помощью array_reduce и array_reverse.',
  key_concepts = ARRAY['array_reduce', 'array_reverse', 'callable $next', 'стрелочные fn()']
WHERE slug = 'php-middleware-pipeline';

UPDATE snippets SET
  category = 'db',
  step_order = 3,
  topic = 'Уникальный лидерборд PostgreSQL',
  summary = 'Оператор DISTINCT ON (u.id) в PostgreSQL выбирает ровно одну лучшую запись для каждого пользователя согласно ORDER BY, заменяя громоздкие подзапросы.',
  key_concepts = ARRAY['DISTINCT ON (u.id)', 'INNER JOIN', 'ORDER BY приоритет', 'фильтр WHERE']
WHERE slug = 'pg-top-leaderboard';

UPDATE snippets SET
  category = 'db',
  step_order = 4,
  topic = 'Оконные функции и CTE',
  summary = 'Общее табличное выражение (WITH best_runs) сначала агрегирует лучший WPM и среднюю точность, а оконная функция DENSE_RANK() строит рейтинг без пропусков мест.',
  key_concepts = ARRAY['WITH ... AS (CTE)', 'MAX() + AVG()::NUMERIC', 'DENSE_RANK() OVER', 'GROUP BY']
WHERE slug = 'pg-window-ranking';

UPDATE snippets SET
  category = 'db',
  step_order = 5,
  topic = 'Upsert и JSONB в PostgreSQL',
  summary = 'Атомарно обновляет счётчик дневной статистики и максимум WPM внутри JSONB-поля с помощью ON CONFLICT DO UPDATE и jsonb_set, не создавая гонок данных.',
  key_concepts = ARRAY['ON CONFLICT DO UPDATE', 'jsonb_build_object', 'jsonb_set', 'GREATEST()']
WHERE slug = 'pg-upsert-metrics';

UPDATE snippets SET
  category = 'text',
  step_order = 2,
  topic = 'Flow State & Touch Typing',
  summary = 'Английский абзац про мышечную память и состояние потока: тренирует частые биграммы и плавный переход от мыслей к коду.',
  key_concepts = ARRAY['touch typing', 'rhythm & flow', 'EN punctuation']
WHERE slug = 'text-flow-state';

UPDATE snippets SET
  category = 'text',
  step_order = 4,
  topic = 'Engineering Craft & Security',
  summary = 'Текст про инженерную культуру, параметризованные запросы и контейнеры — помогает набивать техническую лексику на английском.',
  key_concepts = ARRAY['colons & commas', 'technical vocabulary', 'apostrophe']
WHERE slug = 'text-clean-systems';

UPDATE snippets SET
  category = 'text',
  step_order = 5,
  topic = 'Speed vs Precision',
  summary = 'Упражнение на баланс скорости и точности: помогает удерживать 98%+ без лишних нажатий Backspace на длинных предложениях.',
  key_concepts = ARRAY['accuracy control', 'hyphenated words', 'endurance']
WHERE slug = 'text-blind-sprint';
