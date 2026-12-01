-- Seed curated real-world code & prose snippets for BlindCode
INSERT INTO snippets (slug, title, language, difficulty, content) VALUES
(
  'js-debounce-hook',
  'Debounce Utility',
  'js',
  'easy',
  E'export function debounce(fn, delay = 250) {\n  let timer = null;\n  return (...args) => {\n    clearTimeout(timer);\n    timer = setTimeout(() => fn(...args), delay);\n  };\n}'
),
(
  'js-fetch-retry',
  'Async Fetch with Retry',
  'js',
  'medium',
  E'async function fetchWithRetry(url, retries = 3) {\n  for (let attempt = 1; attempt <= retries; attempt++) {\n    try {\n      const res = await fetch(url);\n      if (!res.ok) throw new Error(`HTTP ${res.status}`);\n      return await res.json();\n    } catch (err) {\n      if (attempt === retries) throw err;\n    }\n  }\n}'
),
(
  'js-lru-cache',
  'Compact LRU Cache',
  'js',
  'hard',
  E'class LRUCache {\n  constructor(limit = 50) {\n    this.limit = limit;\n    this.map = new Map();\n  }\n  get(key) {\n    if (!this.map.has(key)) return null;\n    const val = this.map.get(key);\n    this.map.delete(key);\n    this.map.set(key, val);\n    return val;\n  }\n}'
),
(
  'php-rate-limiter',
  'Token Bucket Guard',
  'php',
  'easy',
  E'<?php\nfunction checkLimit(array &$bucket, int $max = 60): bool {\n    $now = time();\n    $bucket = array_filter($bucket, fn($ts) => $now - $ts < 60);\n    if (count($bucket) >= $max) {\n        return false;\n    }\n    $bucket[] = $now;\n    return true;\n}'
),
(
  'php-pdo-repository',
  'PDO Safe User Lookup',
  'php',
  'medium',
  E'<?php\nfinal class UserRepository {\n    public function __construct(private PDO $pdo) {}\n\n    public function findByHandle(string $handle): ?array {\n        $stmt = $this->pdo->prepare("SELECT id, username FROM users WHERE LOWER(username) = LOWER(:u)");\n        $stmt->execute([":u" => $handle]);\n        return $stmt->fetch(PDO::FETCH_ASSOC) ?: null;\n    }\n}'
),
(
  'php-middleware-pipeline',
  'Middleware Pipeline',
  'php',
  'hard',
  E'<?php\nfunction pipeline(array $layers, callable $core): callable {\n    return array_reduce(\n        array_reverse($layers),\n        fn(callable $next, callable $layer) => fn($req) => $layer($req, $next),\n        $core\n    );\n}'
),
(
  'pg-top-leaderboard',
  'PostgreSQL Top WPM per User',
  'sql',
  'easy',
  E'SELECT DISTINCT ON (u.id)\n  u.username,\n  r.wpm,\n  r.accuracy,\n  r.created_at\nFROM typing_runs r\nJOIN users u ON u.id = r.user_id\nWHERE r.language = ''js''\nORDER BY u.id, r.wpm DESC, r.accuracy DESC;'
),
(
  'pg-window-ranking',
  'PostgreSQL Window Rank Query',
  'sql',
  'medium',
  E'WITH best_runs AS (\n  SELECT user_id, MAX(wpm) AS peak_wpm, AVG(accuracy)::NUMERIC(5,2) AS avg_acc\n  FROM typing_runs\n  GROUP BY user_id\n)\nSELECT u.username, b.peak_wpm, b.avg_acc,\n       DENSE_RANK() OVER (ORDER BY b.peak_wpm DESC) AS rank\nFROM best_runs b\nJOIN users u ON u.id = b.user_id\nLIMIT 20;'
),
(
  'pg-upsert-metrics',
  'PostgreSQL JSONB & Upsert',
  'sql',
  'hard',
  E'INSERT INTO daily_stats (day, language, runs_count, meta)\nVALUES (CURRENT_DATE, ''php'', 1, jsonb_build_object(''peak_wpm'', 118))\nON CONFLICT (day, language)\nDO UPDATE SET\n  runs_count = daily_stats.runs_count + 1,\n  meta = jsonb_set(daily_stats.meta, ''{peak_wpm}'', to_jsonb(GREATEST((daily_stats.meta->>''peak_wpm'')::int, 118)));'
),
(
  'text-flow-state',
  'Flow State & Muscle Memory',
  'text',
  'easy',
  E'Touch typing turns the keyboard into an invisible bridge between thought and execution. When your fingers stop searching for keys, your mind stays focused on architecture, clarity, and rhythm.'
),
(
  'text-clean-systems',
  'Engineering Craft',
  'text',
  'medium',
  E'Reliable software rarely happens by accident. It is built through small, deliberate habits: parameterized queries, encrypted connections, reproducible containers, and interfaces that respect the user''s time.'
),
(
  'text-blind-sprint',
  'Speed vs Precision',
  'text',
  'hard',
  E'Raw velocity without accuracy creates friction, because every typo forces a context switch and a backspace penalty. True speed emerges when rhythm, posture, and precision lock into sync at ninety-eight percent accuracy.'
)
ON CONFLICT (slug) DO NOTHING;
