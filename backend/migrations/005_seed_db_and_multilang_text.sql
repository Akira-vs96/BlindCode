-- 005: Database tracks (PostgreSQL, MySQL, MongoDB, Redis) & Multilingual Text tracks (EN, RU, KZ)
INSERT INTO snippets (slug, title, language, category, difficulty, step_order, topic, summary, key_concepts, content) VALUES

-- ======================== POSTGRESQL (steps 1, 2, 6 complementing 3, 4, 5) ========================
(
  'pg-select-filter',
  'Выборка и сортировка строк (PostgreSQL)',
  'sql', 'db', 'easy', 1,
  'Базовый SELECT, WHERE и LIMIT',
  'Выбирает последние 20 точных попыток по Python, сортируя сперва по скорости WPM, а затем по дате создания.',
  ARRAY['SELECT ... FROM', 'WHERE ... AND', 'ORDER BY ... DESC', 'LIMIT 20'],
  $snip$SELECT id, user_id, wpm, accuracy, created_at
FROM typing_runs
WHERE language = 'python'
  AND accuracy >= 95.0
ORDER BY wpm DESC, created_at DESC
LIMIT 20;$snip$
),
(
  'pg-join-aggregate',
  'JOIN и статистика по пользователям',
  'sql', 'db', 'easy', 2,
  'LEFT JOIN, COUNT и ROUND(AVG())',
  'Объединяет таблицы users и typing_runs, считая число забегов и средний WPM для каждого игрока с помощью GROUP BY.',
  ARRAY['LEFT JOIN ... ON', 'COUNT(r.id)', 'ROUND(AVG(...), 2)', 'GROUP BY u.id'],
  $snip$SELECT u.username,
       COUNT(r.id) AS total_runs,
       COALESCE(ROUND(AVG(r.wpm), 2), 0) AS avg_wpm
FROM users u
LEFT JOIN typing_runs r ON r.user_id = u.id
GROUP BY u.id, u.username
ORDER BY total_runs DESC;$snip$
),
(
  'pg-partial-index-tx',
  'Транзакция и частичный индекс PostgreSQL',
  'sql', 'db', 'expert', 6,
  'ACID-транзакции и Partial Index',
  'Создаёт частичный индекс только для быстрых забегов (WPM >= 80), экономя место на диске и ускоряя запросы к лидерборду.',
  ARRAY['CREATE INDEX CONCURRENTLY', 'WHERE wpm >= 80', 'BEGIN / COMMIT', 'FOR UPDATE'],
  $snip$CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_runs_elite_wpm
  ON typing_runs (language, wpm DESC)
  WHERE wpm >= 80;

BEGIN;
SELECT id, wpm FROM typing_runs WHERE user_id = $1 FOR UPDATE;
COMMIT;$snip$
),

-- ======================== MYSQL (6 lessons: easy -> expert) ========================
(
  'mysql-basic-select',
  'Выборка активных курсов в MySQL',
  'mysql', 'db', 'easy', 1,
  'SELECT, LIKE и LIMIT/OFFSET',
  'Находит опубликованные уроки по ключевому слову и возвращает страницу из 10 записей.',
  ARRAY['SELECT ... FROM', 'WHERE published = 1', 'LIKE "%api%"', 'LIMIT 10 OFFSET 0'],
  $snip$SELECT id, title, difficulty, created_at
FROM lessons
WHERE published = 1
  AND title LIKE '%api%'
ORDER BY created_at DESC
LIMIT 10 OFFSET 0;$snip$
),
(
  'mysql-inner-join',
  'INNER JOIN заказов и покупателей',
  'mysql', 'db', 'easy', 2,
  'Связь таблиц по внешнему ключу',
  'Соединяет заказы с аккаунтами пользователей, выводя только оплаченные покупки за последние 7 дней с использованием DATE_SUB.',
  ARRAY['INNER JOIN ... ON', 'NOW()', 'DATE_SUB(NOW(), INTERVAL 7 DAY)', 'ORDER BY'],
  $snip$SELECT o.id AS order_id, u.email, o.total_amount
FROM orders o
INNER JOIN users u ON u.id = o.user_id
WHERE o.status = 'paid'
  AND o.created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
ORDER BY o.created_at DESC;$snip$
),
(
  'mysql-group-revenue',
  'Дневная выручка с GROUP BY и HAVING',
  'mysql', 'db', 'medium', 3,
  'Агрегация по дням и фильтр HAVING',
  'Группирует заказы по календарному дню через DATE() и оставляет только дни с выручкой от 1000 с помощью HAVING.',
  ARRAY['DATE(created_at)', 'SUM(total_amount)', 'GROUP BY day', 'HAVING revenue >= 1000'],
  $snip$SELECT DATE(created_at) AS day,
       COUNT(*) AS orders_count,
       SUM(total_amount) AS revenue
FROM orders
WHERE status = 'paid'
GROUP BY DATE(created_at)
HAVING revenue >= 1000
ORDER BY day DESC;$snip$
),
(
  'mysql-upsert-key',
  'Upsert через ON DUPLICATE KEY UPDATE',
  'mysql', 'db', 'medium', 4,
  'Атомарная вставка или обновление в MySQL',
  'Добавляет дневной счётчик заходов: если запись на эту дату уже есть, увеличивает счётчик с помощью VALUES() и GREATEST().',
  ARRAY['INSERT INTO ... VALUES', 'ON DUPLICATE KEY UPDATE', 'GREATEST()', 'VALUES(best_wpm)'],
  $snip$INSERT INTO user_daily_stats (user_id, stat_date, runs_count, best_wpm)
VALUES (?, CURDATE(), 1, ?)
ON DUPLICATE KEY UPDATE
  runs_count = runs_count + 1,
  best_wpm = GREATEST(best_wpm, VALUES(best_wpm));$snip$
),
(
  'mysql-explain-index',
  'Составной индекс и EXPLAIN анализатор',
  'mysql', 'db', 'hard', 5,
  'Оптимизация запросов в MySQL',
  'Создаёт составной индекс (user_id, status, created_at) строго в порядке равенства-затем-диапазона и проверяет план через EXPLAIN.',
  ARRAY['ALTER TABLE ADD INDEX', 'leftmost prefix rule', 'EXPLAIN SELECT', 'idx_user_status_date'],
  $snip$ALTER TABLE orders
  ADD INDEX idx_orders_user_status_date (user_id, status, created_at);

EXPLAIN
SELECT id, total_amount
FROM orders
WHERE user_id = 42 AND status = 'paid'
ORDER BY created_at DESC
LIMIT 20;$snip$
),
(
  'mysql-keyset-pagination',
  'Быстрая Keyset-пагинация (Seek Method)',
  'mysql', 'db', 'expert', 6,
  'Пагинация без тормозов OFFSET',
  'Вместо медленного OFFSET 50000 использует курсор (created_at, id), сохраняя стабильное время отклика O(log N) на миллионах строк.',
  ARRAY['keyset pagination', 'tuple comparison (a, b) < (?, ?)', 'ORDER BY created_at DESC, id DESC', 'LIMIT 25'],
  $snip$SELECT id, username, wpm, created_at
FROM typing_runs
WHERE language = ?
  AND (created_at, id) < (?, ?)
ORDER BY created_at DESC, id DESC
LIMIT 25;$snip$
),

-- ======================== MONGODB (6 lessons: easy -> expert) ========================
(
  'mongo-find-projection',
  'Поиск документов с проекцией полей',
  'mongodb', 'db', 'easy', 1,
  'find(), фильтры и projection',
  'Ищет активных игроков с рейтингом от 1000 и возвращает только username и bestWpm, скрывая лишние поля.',
  ARRAY['db.users.find()', '$gte оператор', 'projection { field: 1 }', '.sort().limit()'],
  $snip$db.users.find(
  { active: true, rating: { $gte: 1000 } },
  { username: 1, bestWpm: 1, _id: 0 }
)
  .sort({ bestWpm: -1 })
  .limit(10);$snip$
),
(
  'mongo-update-inc',
  'Атомарное обновление через $set и $inc',
  'mongodb', 'db', 'easy', 2,
  'updateOne и атомарные модификаторы',
  'Увеличивает счётчик забегов на 1 с помощью $inc и обновляет дату последней активности через $set в одном атомарном вызове.',
  ARRAY['updateOne()', '$inc: { totalRuns: 1 }', '$set', '$max'],
  $snip$db.users.updateOne(
  { _id: userId },
  {
    $inc: { totalRuns: 1 },
    $max: { bestWpm: 108 },
    $set: { lastSeenAt: new Date() }
  }
);$snip$
),
(
  'mongo-ttl-index',
  'Уникальный и TTL-индекс в MongoDB',
  'mongodb', 'db', 'medium', 3,
  'createIndex: unique и expireAfterSeconds',
  'Создаёт уникальный индекс по email без учёта регистра и TTL-индекс для автоматического удаления устаревших сессий через 7 дней.',
  ARRAY['createIndex()', 'unique: true', 'expireAfterSeconds', 'background index'],
  $snip$db.users.createIndex(
  { email: 1 },
  { unique: true, name: "uniq_email" }
);

db.sessions.createIndex(
  { createdAt: 1 },
  { expireAfterSeconds: 604800 }
);$snip$
),
(
  'mongo-aggregate-group',
  'Aggregation Pipeline: $match и $group',
  'mongodb', 'db', 'medium', 4,
  'Агрегация статистики по языкам',
  'Фильтрует точные забеги на этапе $match, затем группирует их по полю language и вычисляет максимальный и средний WPM.',
  ARRAY['aggregate([])', '$match', '$group', '$avg & $max'],
  $snip$db.typingRuns.aggregate([
  { $match: { accuracy: { $gte: 95 } } },
  {
    $group: {
      _id: "$language",
      runsCount: { $sum: 1 },
      peakWpm: { $max: "$wpm" },
      avgWpm: { $avg: "$wpm" }
    }
  },
  { $sort: { peakWpm: -1 } }
]);$snip$
),
(
  'mongo-lookup-join',
  'Связь коллекций через $lookup и $unwind',
  'mongodb', 'db', 'hard', 5,
  'Аналог JOIN в MongoDB Aggregation',
  'Подтягивает данные профиля из коллекции users к каждому результату и разворачивает массив author в один объект.',
  ARRAY['$lookup', 'localField / foreignField', '$unwind', '$project'],
  $snip$db.typingRuns.aggregate([
  { $match: { language: "python" } },
  { $sort: { wpm: -1 } },
  { $limit: 10 },
  {
    $lookup: {
      from: "users",
      localField: "userId",
      foreignField: "_id",
      as: "player"
    }
  },
  { $unwind: "$player" },
  { $project: { wpm: 1, accuracy: 1, username: "$player.username" } }
]);$snip$
),
(
  'mongo-bulk-write',
  'Пакетный Upsert через bulkWrite',
  'mongodb', 'db', 'expert', 6,
  'Высокопроизводительные батчи',
  'Отправляет пачку операций updateOne с upsert: true за один сетевой round-trip в режиме ordered: false для максимальной скорости.',
  ARRAY['bulkWrite()', 'upsert: true', 'ordered: false', '$setOnInsert'],
  $snip$await db.collection("snippets").bulkWrite(
  items.map((item) => ({
    updateOne: {
      filter: { slug: item.slug },
      update: {
        $set: { title: item.title, content: item.content },
        $setOnInsert: { createdAt: new Date() }
      },
      upsert: true
    }
  })),
  { ordered: false }
);$snip$
),

-- ======================== REDIS (6 lessons: easy -> expert) ========================
(
  'redis-cache-ttl',
  'Кэширование с TTL (SET EX и GET)',
  'redis', 'db', 'easy', 1,
  'Базовый Cache-Aside паттерн',
  'Сохраняет JSON-профиль пользователя в Redis на 300 секунд с помощью флага EX, чтобы не нагружать PostgreSQL повторными запросами.',
  ARRAY['SET key value EX 300', 'GET key', 'TTL key', 'DEL key'],
  $snip$SET user:42:profile '{"username":"akira","tier":"pro"}' EX 300
GET user:42:profile
TTL user:42:profile$snip$
),
(
  'redis-hash-profile',
  'Хранение объекта в Redis Hash (HSET)',
  'redis', 'db', 'easy', 2,
  'Структура Hash и HGETALL',
  'Записывает несколько полей статистики в один ключ Hash и атомарно увеличивает число забегов командой HINCRBY.',
  ARRAY['HSET key field val', 'HINCRBY', 'HGETALL', 'EXPIRE'],
  $snip$HSET stats:user:42 best_wpm 114 language "python" runs 12
HINCRBY stats:user:42 runs 1
HGETALL stats:user:42$snip$
),
(
  'redis-rate-limit',
  'Атомарный Rate Limiter через INCR',
  'redis', 'db', 'medium', 3,
  'Счётчик запросов в Redis',
  'Увеличивает счётчик IP-адреса на текущей минуте. Если значение равно 1, ставит время жизни 60 секунд (EXPIRE) через MULTI/EXEC.',
  ARRAY['MULTI / EXEC', 'INCR', 'EXPIRE ... 60', 'atomic counter'],
  $snip$MULTI
INCR ratelimit:ip:127.0.0.1:2345
EXPIRE ratelimit:ip:127.0.0.1:2345 60 NX
EXEC$snip$
),
(
  'redis-sorted-set',
  'Рейтинг реального времени (Sorted Set)',
  'redis', 'db', 'medium', 4,
  'ZADD и ZREVRANGE WITHSCORES',
  'Sorted Set в Redis автоматически сортирует игроков по баллам WPM за O(log N) и мгновенно выдаёт топ-10.',
  ARRAY['ZADD leaderboard', 'ZREVRANGE 0 9 WITHSCORES', 'ZREVRANK', 'ZSCORE'],
  $snip$ZADD leaderboard:js 118 "akira" 104 "dev_kz" 97 "py_ninja"
ZREVRANGE leaderboard:js 0 9 WITHSCORES
ZREVRANK leaderboard:js "akira"$snip$
),
(
  'redis-queue-worker',
  'Очередь фоновых задач (LPUSH / BRPOP)',
  'redis', 'db', 'hard', 5,
  'Блокирующая очередь на списках Redis',
  'Продюсер кладёт JSON-задачу в список через LPUSH, а воркер ждёт новую задачу с помощью BRPOP с таймаутом 5 секунд.',
  ARRAY['LPUSH queue', 'BRPOP queue 5', 'LLEN', 'worker queue'],
  $snip$LPUSH queue:emails '{"to":"dev@blindcode.io","tpl":"welcome"}'
BRPOP queue:emails 5
LLEN queue:emails$snip$
),
(
  'redis-distributed-lock',
  'Распределённая блокировка SET NX PX',
  'redis', 'db', 'expert', 6,
  'Атомарный Lock и безопасное снятие (Lua)',
  'Захватывает замок на 10 секунд только если ключ ещё не существует (NX), а снимает его Lua-скриптом только при совпадении owner-токена.',
  ARRAY['SET ... NX PX 10000', 'EVAL Lua script', 'redis.call("GET")', 'safe unlock'],
  $snip$SET lock:payout:991 "token_abc123" NX PX 10000
EVAL "if redis.call('GET', KEYS[1]) == ARGV[1] then return redis.call('DEL', KEYS[1]) else return 0 end" 1 lock:payout:991 "token_abc123"$snip$
),

-- ======================== TEXT ENGLISH (steps 1, 3, 6 complementing 2, 4, 5) ========================
(
  'text-en-warmup',
  'Home Row & Coding Rhythm',
  'text_en', 'text', 'easy', 1,
  'Базовая разминка на английской раскладке',
  'Короткий ритмичный текст без редких символов для разогрева пальцев на домашнем ряду клавиатуры.',
  ARRAY['home row', 'steady rhythm', 'short sentences'],
  $snip$Start slow, keep your wrists relaxed, and let each keystroke land with steady rhythm. Good speed always grows from calm, accurate habits.$snip$
),
(
  'text-en-api-craft',
  'Designing Predictable APIs',
  'text_en', 'text', 'medium', 3,
  'Технический английский: REST API и контракты',
  'Отработка технической терминологии, двоеточий, дефисов и длинных существительных, которые часто встречаются в документации.',
  ARRAY['API vocabulary', 'colons & commas', 'technical phrasing'],
  $snip$A well-designed API feels predictable from the first request: clear endpoints, strict input validation, meaningful status codes, and concise error messages that help developers fix bugs fast.$snip$
),
(
  'text-en-distributed',
  'Caching, Queues & Resilience',
  'text_en', 'text', 'expert', 6,
  'Архитектура высоконагруженных систем',
  'Продвинутый технический текст про кэширование, идемпотентность и graceful degradation для тренировки выносливости.',
  ARRAY['system architecture', 'idempotency', 'high endurance'],
  $snip$When traffic spikes unexpectedly, resilient backends protect the primary database with read-through caches, strict rate limits, idempotent retries, and bounded timeouts across every external integration.$snip$
),

-- ======================== TEXT RUSSIAN (6 lessons: easy -> expert) ========================
(
  'text-ru-warmup',
  'Разминка: ритм и домашний ряд',
  'text_ru', 'text', 'easy', 1,
  'Базовая русская слепая печать',
  'Лёгкий текст с короткими словами и простыми запятыми, чтобы разогреть пальцы на русской раскладке и не смотреть на клавиши.',
  ARRAY['домашний ряд', 'ровный темп', 'запятые и точки'],
  $snip$Печатайте спокойно и ровно, не опускайте взгляд на клавиатуру. Каждое точное нажатие формирует уверенную мышечную память, а скорость придет сама.$snip$
),
(
  'text-ru-screen-focus',
  'Взгляд на экран, а не на клавиши',
  'text_ru', 'text', 'easy', 2,
  'Укрепление слепого метода',
  'Тренирует частые русские слоги и плавный возврат пальцев на исходную позицию (А-О-Л-Д).',
  ARRAY['возврат на А-О-Л-Д', 'мягкий ритм', 'минимум Backspace'],
  $snip$Когда глаза следят только за кодом на экране, мозг перестает тратить время на поиск букв. Сначала держите точность выше девяноста семи процентов, а потом ускоряйтесь.$snip$
),
(
  'text-ru-clean-code',
  'Чистые функции и понятные имена',
  'text_ru', 'text', 'medium', 3,
  'Инженерный русский язык',
  'Текст о принципах чистого кода: отрабатывает тире, двоеточия и длинные слова вроде "ответственность" и "читаемость".',
  ARRAY['двоеточие', 'короткое тире -', 'IT-термины'],
  $snip$Хорошая функция решает одну четкую задачу и не скрывает побочных эффектов. Понятные имена переменных экономят часы при отладке: код читается в десять раз чаще, чем пишется.$snip$
),
(
  'text-ru-rest-api',
  'Как проектировать надежный REST API',
  'text_ru', 'text', 'medium', 4,
  'Бэкенд, валидация и коды ответа',
  'Смешанный русско-технический текст (RU + латинские термины в кавычках или в потоке? здесь чистый RU + цифры), чтобы закрепить пунктуацию и беглость.',
  ARRAY['пунктуация', 'технический текст', 'равномерная скорость'],
  $snip$Надежный сервер всегда проверяет входящие данные на границе маршрута. Корректные статусы ответа, ограничение частоты запросов и понятный формат ошибок делают интеграцию простой и безопасной.$snip$
),
(
  'text-ru-db-indexes',
  'Индексы и оптимизация баз данных',
  'text_ru', 'text', 'hard', 5,
  'Работа с PostgreSQL, MySQL и транзакциями',
  'Упражнение с более сложными конструкциями предложений, запятыми и двоеточиями на тему индексов и планов выполнения запросов.',
  ARRAY['сложные предложения', 'знаки препинания', 'точность на скорости'],
  $snip$Без правильных индексов база данных вынуждена сканировать всю таблицу целиком, нагружая диск и память. Составные и частичные индексы сокращают время отклика с нескольких секунд до пары миллисекунд.$snip$
),
(
  'text-ru-architecture',
  'Отказоустойчивость и кэширование в продакшене',
  'text_ru', 'text', 'expert', 6,
  'Выносливость и архитектура систем',
  'Длинный связный абзац для тренировки выносливости пальцев и сохранения высокой точности на протяжённой дистанции.',
  ARRAY['длинная дистанция', 'выносливость', '98%+ точность'],
  $snip$Современные веб-сервисы строятся вокруг изоляции сбоев: кэш снимает нагрузку с основной базы, очереди сглаживают пики трафика, а таймауты не дают медленному внешнему сервису заблокировать всю систему.$snip$
),

-- ======================== TEXT KAZAKH (6 lessons: easy -> expert) ========================
(
  'text-kz-warmup',
  'Бастапқы жаттығу: ырғақ пен дәлдік',
  'text_kz', 'text', 'easy', 1,
  'Қазақ пернетақтасындағы негізгі қатар',
  'Қазақ әліпбиінің ерекше әріптерін (ә, і, ң, ғ, ү, ұ, қ, ө) баяу әрі сенімді түрде сезінуге арналған жеңіл жаттығу.',
  ARRAY['ә, і, ң, ғ әріптері', 'тегіс ырғақ', 'пернетақтаға қарамау'],
  $snip$Сабырмен және асықпай жазыңыз. Пернетақтаға қарамай теру дағдысы күн сайынғы қысқа жаттығудан қалыптасады, ал дәлдік жылдамдықты өзі алып келеді.$snip$
),
(
  'text-kz-muscle-memory',
  'Бұлшықет жады және экранға назар',
  'text_kz', 'text', 'easy', 2,
  'Қазақша сөздер мен үтір-нүкте',
  'Жиі кездесетін қазақша сөздер мен үтір-нүктелерді дұрыс басуды бекітеді, көзді тек экранда ұстауға үйретеді.',
  ARRAY['ү, ұ, қ, ө әріптері', 'үтір мен нүкте', 'бұлшықет жады'],
  $snip$Саусақтар пернелердің орнын жаттап алғанда, ойыңыз әріп іздеуге бөлінбейді. Алдымен қатесіз жазуға мән беріңіз, содан кейін ғана қарқынды арттырған жөн.$snip$
),
(
  'text-kz-clean-code',
  'Таза код және функция құрылымы',
  'text_kz', 'text', 'medium', 3,
  'Бағдарламалау тақырыбындағы қазақша мәтін',
  'Таза код пен айнымалы атаулары туралы мәтін: қазақша терминдер мен тыныс белгілерін жылдам теруді жаттықтырады.',
  ARRAY['IT терминдер', 'қос нүкте :', 'ойды анық жеткізу'],
  $snip$Жақсы функция тек бір нақты міндетті орындауы тиіс. Айнымалыларға түсінікті атау беру кейінгі қолдауды жеңілдетеді: себебі кодты жазудан гөрі оқуға әлдеқайда көп уақыт кетеді.$snip$
),
(
  'text-kz-ui-ux',
  'Заманауи UI/UX және қолжетімді интерфейс',
  'text_kz', 'text', 'medium', 4,
  'Веб-дизайн және қолданушы тәжірибесі',
  'Интерфейс ыңғайлылығы мен пернетақтамен басқару туралы мәтін — ұзынырақ сөйлемдерде ырғақты сақтауға көмектеседі.',
  ARRAY['күрделі сөздер', 'сызықша -', 'жылдамдық балансы'],
  $snip$Ыңғайлы интерфейс қолданушыны артық әрекеттен қорғайды. Анық түймелер, түсінікті хабарламалар және пернетақтамен жылдам басқару мүмкіндігі кез келген қосымшаның сапасын арттырады.$snip$
),
(
  'text-kz-databases',
  'Дерекқорлар, индекстер және қауіпсіздік',
  'text_kz', 'text', 'hard', 5,
  'Деректерді қорғау және сұраныс жылдамдығы',
  'Дерекқор индекстері мен HTTPS шифрлау туралы күрделірек мәтін: қос нүкте, үтір және ұзын сөз тіркестерін жаттықтырады.',
  ARRAY['қауіпсіздік лексикасы', 'ұзын сөйлемдер', 'дәлдік бақылауы'],
  $snip$Дерекқорда дұрыс құрылған индекс миллиондаған жолдың ішінен қажетті жазбаны санаулы миллисекундта табады. Ал шифрланған байланыс пен тексерілген сұраныстар қолданушы деректерін сенімді сақтайды.$snip$
),
(
  'text-kz-architecture',
  'Жоғары жүктемелі жүйелер мен кэштеу',
  'text_kz', 'text', 'expert', 6,
  'Серверлік сәулет және төзімділік',
  'Кеңейтілген техникалық мәтін: қазақ пернетақтасында жоғары жылдамдық пен 98%+ дәлдікті ұзақ қашықтықта ұстауға арналған.',
  ARRAY['жоғары төзімділік', 'барлық қазақ әріптері', 'сарапшы деңгейі'],
  $snip$Тұрақты серверлік жүйе кенеттен өскен жүктемеге дайын болуы керек: кэш негізгі дерекқорды жеңілдетеді, кезектер сұраныстарды реттейді, ал қатаң шектеулер сыртқы іркілістерден қорғайды.$snip$
)

ON CONFLICT (slug) DO UPDATE SET
  title = EXCLUDED.title,
  language = EXCLUDED.language,
  category = EXCLUDED.category,
  difficulty = EXCLUDED.difficulty,
  step_order = EXCLUDED.step_order,
  topic = EXCLUDED.topic,
  summary = EXCLUDED.summary,
  key_concepts = EXCLUDED.key_concepts,
  content = EXCLUDED.content;
