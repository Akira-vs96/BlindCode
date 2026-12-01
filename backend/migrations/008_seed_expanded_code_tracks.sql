-- 008: Expand 8 Code & API tracks (+112 snippets: short, medium, long)
INSERT INTO snippets (
  slug, title, language, category, difficulty, length_tier,
  step_order, topic, summary, key_concepts, content
) VALUES
(
  'py-chunk-list',
  'Разбиение списка на батчи',
  'python',
  'code',
  'easy',
  'short',
  7,
  'Генератор yield и срезы',
  $sum$Генератор chunks делит большой список на равные порции размером size, не загружая лишнюю память.$sum$,
  ARRAY['yield', 'range(0, len, size)', 'Iterator[list[T]]'],
  $snip$def chunks(items: list, size: int):
    for i in range(0, len(items), size):
        yield items[i:i + size]$snip$
),
(
  'py-env-flag',
  'Чтение boolean из os.getenv',
  'python',
  'code',
  'easy',
  'short',
  8,
  'Переменные окружения',
  $sum$Безопасно преобразует строковый флаг из окружения ("true", "1", "yes") в булево значение.$sum$,
  ARRAY['os.getenv', '.strip().lower()', 'in ("1", "true")'],
  $snip$import os

def env_bool(key: str, default: bool = False) -> bool:
    raw = os.getenv(key)
    if raw is None:
        return default
    return raw.strip().lower() in ("1", "true", "yes")$snip$
),
(
  'py-safe-get-nested',
  'Безопасное чтение вложенного dict',
  'python',
  'code',
  'easy',
  'short',
  9,
  'Навигация по JSON-словарям',
  $sum$Пошагово проходит по ключам словаря и возвращает default, если на любом уровне встретился пропуск.$sum$,
  ARRAY['isinstance(cur, dict)', '*keys: str', 'default=None'],
  $snip$def deep_get(data: dict, *keys: str, default=None):
    cur = data
    for key in keys:
        if not isinstance(cur, dict) or key not in cur:
            return default
        cur = cur[key]
    return cur$snip$
),
(
  'py-slug-counter',
  'Топ-N частых слов (Counter)',
  'python',
  'code',
  'easy',
  'medium',
  10,
  'collections.Counter',
  $sum$Подсчитывает частоту слов в тексте за линейное время O(n) с помощью стандартного класса Counter.$sum$,
  ARRAY['Counter', '.most_common(n)', '.split()'],
  $snip$from collections import Counter

def top_words(text: str, limit: int = 5) -> list[tuple[str, int]]:
    words = [w.strip(".,!?:;").lower() for w in text.split()]
    return Counter(w for w in words if w).most_common(limit)$snip$
),
(
  'py-lru-memo',
  'Кэширование вычислений lru_cache',
  'python',
  'code',
  'medium',
  'short',
  11,
  'functools.lru_cache и конфиг',
  $sum$Кэширует результаты дорогой чистой функции в памяти до 256 уникальных аргументов и сбрасывает кэш при необходимости.$sum$,
  ARRAY['@lru_cache(maxsize=256)', 'cache_clear()', 'tuple[str, ...]'],
  $snip$from functools import lru_cache

@lru_cache(maxsize=256)
def compile_pattern(prefix: str, flags: tuple[str, ...]) -> str:
    joined = "|".join(sorted(set(flags)))
    return f"^{prefix}:({joined})$"$snip$
),
(
  'py-context-timer',
  'Контекстный менеджер with Timer()',
  'python',
  'code',
  'medium',
  'medium',
  12,
  'contextmanager для профилирования',
  $sum$Позволяет оборачивать любой блок кода в with track_latency("db"): и измерять время даже при исключении.$sum$,
  ARRAY['@contextmanager', 'try / finally', 'perf_counter()'],
  $snip$import time
from contextlib import contextmanager

@contextmanager
def track_latency(label: str):
    started = time.perf_counter()
    try:
        yield
    finally:
        elapsed = (time.perf_counter() - started) * 1000
        print(f"[{label}] {elapsed:.1f} ms")$snip$
),
(
  'py-hmac-token',
  'Подпись и проверка токена HMAC',
  'python',
  'code',
  'medium',
  'medium',
  13,
  'Криптография hmac.compare_digest',
  $sum$Генерирует SHA-256 подпись строки и сравнивает её через compare_digest без утечки по времени.$sum$,
  ARRAY['hmac.new', 'hashlib.sha256', 'hmac.compare_digest'],
  $snip$import hashlib
import hmac

def sign_payload(payload: bytes, secret: bytes) -> str:
    return hmac.new(secret, payload, hashlib.sha256).hexdigest()

def verify_payload(payload: bytes, secret: bytes, sig: str) -> bool:
    expected = sign_payload(payload, secret)
    return hmac.compare_digest(expected, sig)$snip$
),
(
  'py-dataclass-config',
  'Замороженный dataclass конфига',
  'python',
  'code',
  'medium',
  'medium',
  14,
  '@dataclass(frozen=True, slots=True)',
  $sum$Описывает неизменяемый конфиг приложения с быстрым доступом к полям через slots и фабрикой from_env.$sum$,
  ARRAY['@dataclass(frozen=True)', 'slots=True', '@classmethod'],
  $snip$from dataclasses import dataclass
import os

@dataclass(frozen=True, slots=True)
class DbConfig:
    dsn: str
    pool_min: int = 2
    pool_max: int = 10

    @classmethod
    def from_env(cls) -> "DbConfig":
        return cls(dsn=os.environ["DATABASE_URL"])$snip$
),
(
  'py-async-semaphore',
  'Ограничитель параллелизма asyncio.Semaphore',
  'python',
  'code',
  'hard',
  'long',
  15,
  'Конкурентные задачи в asyncio',
  $sum$Запускает десятки асинхронных запросов через asyncio.gather, но ограничивает одновременные вызовы семафором (не более 5). Это защищает внешнее API от перегрузки.$sum$,
  ARRAY['asyncio.Semaphore(5)', 'async with sem', 'asyncio.gather(*tasks)'],
  $snip$import asyncio
import httpx

async def fetch_one(client: httpx.AsyncClient, sem: asyncio.Semaphore, url: str) -> dict:
    async with sem:
        response = await client.get(url)
        response.raise_for_status()
        return response.json()

async def fetch_batch(urls: list[str], concurrency: int = 5) -> list[dict]:
    sem = asyncio.Semaphore(concurrency)
    async with httpx.AsyncClient(timeout=8.0) as client:
        tasks = [fetch_one(client, sem, url) for url in urls]
        return await asyncio.gather(*tasks)$snip$
),
(
  'py-retry-backoff',
  'Экспоненциальный Backoff при сбоях API',
  'python',
  'code',
  'hard',
  'long',
  16,
  'Устойчивые интеграции и jitter',
  $sum$Повторяет неудачный асинхронный вызов с удвоением паузы (0.5s, 1s, 2s) и случайным jitter, чтобы не создавать шторм повторных запросов.$sum$,
  ARRAY['exponential backoff', 'random.uniform', 'asyncio.sleep', 'last_exc'],
  $snip$import asyncio
import random

async def retry_async(fn, attempts: int = 4, base_delay: float = 0.5):
    last_error: Exception | None = None
    for attempt in range(attempts):
        try:
            return await fn()
        except Exception as exc:
            last_error = exc
            if attempt == attempts - 1:
                break
            delay = base_delay * (2 ** attempt) + random.uniform(0, 0.25)
            await asyncio.sleep(delay)
    raise last_error$snip$
),
(
  'py-sliding-rate-limiter',
  'Класс Rate Limiter со скользящим окном',
  'python',
  'code',
  'hard',
  'long',
  17,
  'Защита API на deque',
  $sum$Хранит метки времени запросов каждого клиента в deque и удаляет устаревшие записи за O(1), ограничивая число обращений в заданное окно.$sum$,
  ARRAY['collections.deque', 'time.monotonic()', 'popleft()', 'sliding window'],
  $snip$import time
from collections import defaultdict, deque

class SlidingWindowLimiter:
    def __init__(self, max_requests: int, window_sec: float) -> None:
        self.max_requests = max_requests
        self.window_sec = window_sec
        self.buckets: dict[str, deque[float]] = defaultdict(deque)

    def allow(self, client_id: str) -> bool:
        now = time.monotonic()
        queue = self.buckets[client_id]
        while queue and now - queue[0] >= self.window_sec:
            queue.popleft()
        if len(queue) >= self.max_requests:
            return False
        queue.append(now)
        return True$snip$
),
(
  'py-fastapi-pagination',
  'Сервис курсорной пагинации FastAPI',
  'python',
  'code',
  'hard',
  'long',
  18,
  'FastAPI Query params и Page DTO',
  $sum$Реализует эндпоинт списка сниппетов с валидацией Query-параметров, расчётом next_cursor и структурированным JSON-ответом.$sum$,
  ARRAY['Query(ge=1, le=50)', 'has_more = len > limit', 'BaseModel generic'],
  $snip$from fastapi import APIRouter, Query
from pydantic import BaseModel

router = APIRouter(prefix="/api/snippets", tags=["snippets"])

class SnippetPage(BaseModel):
    items: list[dict]
    next_cursor: str | None
    has_more: bool

@router.get("/", response_model=SnippetPage)
async def list_snippets(
    language: str = Query(default="all", max_length=24),
    cursor: str | None = Query(default=None),
    limit: int = Query(default=20, ge=1, le=50),
):
    rows = await snippet_repo.fetch_page(language=language, cursor=cursor, limit=limit + 1)
    has_more = len(rows) > limit
    items = rows[:limit]
    next_cursor = items[-1]["id"] if has_more and items else None
    return SnippetPage(items=items, next_cursor=next_cursor, has_more=has_more)$snip$
),
(
  'py-circuit-breaker',
  'Паттерн Circuit Breaker для микросервисов',
  'python',
  'code',
  'expert',
  'long',
  19,
  'Защита от каскадных сбоев',
  $sum$Если внешний сервис падает 5 раз подряд, Circuit Breaker размыкает цепь на 30 секунд и мгновенно возвращает ошибку, давая сервису восстановиться.$sum$,
  ARRAY['OPEN / CLOSED state', 'failure_threshold', 'recovery_timeout', 'time.monotonic'],
  $snip$import time

class CircuitBreaker:
    def __init__(self, threshold: int = 5, reset_sec: float = 30.0) -> None:
        self.threshold = threshold
        self.reset_sec = reset_sec
        self.failures = 0
        self.opened_at: float | None = None

    def can_execute(self) -> bool:
        if self.opened_at is None:
            return True
        if time.monotonic() - self.opened_at >= self.reset_sec:
            self.opened_at = None
            self.failures = 0
            return True
        return False

    def record_success(self) -> None:
        self.failures = 0
        self.opened_at = None

    def record_failure(self) -> None:
        self.failures += 1
        if self.failures >= self.threshold:
            self.opened_at = time.monotonic()$snip$
),
(
  'py-webhook-worker',
  'Обработчик очереди Webhook-событий',
  'python',
  'code',
  'expert',
  'long',
  20,
  'Асинхронный воркер с очередью и дедупликацией',
  $sum$Читает события из asyncio.Queue, пропускает уже обработанные event_id (идемпотентность), подписывает запрос и логирует статус доставки.$sum$,
  ARRAY['asyncio.Queue', 'seen_ids set', 'task_done()', 'HMAC webhook'],
  $snip$import asyncio
import json
import httpx

class WebhookDispatcher:
    def __init__(self, secret: bytes, target_url: str) -> None:
        self.secret = secret
        self.target_url = target_url
        self.queue: asyncio.Queue[dict] = asyncio.Queue()
        self.processed_ids: set[str] = set()

    async def enqueue(self, event: dict) -> None:
        event_id = str(event["id"])
        if event_id not in self.processed_ids:
            await self.queue.put(event)

    async def run_worker(self) -> None:
        async with httpx.AsyncClient(timeout=5.0) as client:
            while True:
                event = await self.queue.get()
                try:
                    body = json.dumps(event).encode("utf-8")
                    sig = sign_payload(body, self.secret)
                    res = await client.post(
                        self.target_url,
                        content=body,
                        headers={"X-Signature": sig, "Content-Type": "application/json"},
                    )
                    res.raise_for_status()
                    self.processed_ids.add(str(event["id"]))
                finally:
                    self.queue.task_done()$snip$
),
(
  'js-clamp-range',
  'Ограничение числа в диапазоне clamp',
  'js',
  'code',
  'easy',
  'short',
  7,
  'Математические хелперы',
  $sum$Удерживает значение строго между min и max с помощью вложенных Math.min и Math.max.$sum$,
  ARRAY['Math.min', 'Math.max', 'pure function'],
  $snip$export function clamp(value, min, max) {
  return Math.min(Math.max(value, min), max);
}$snip$
),
(
  'js-group-by-key',
  'Группировка массива объектов по ключу',
  'js',
  'code',
  'easy',
  'short',
  8,
  'reduce и динамические ключи',
  $sum$Собирает массив записей в словарь, где ключ — значение выбранного свойства (например, language).$sum$,
  ARRAY['.reduce()', 'acc[group] ??= []', '.push(item)'],
  $snip$export function groupBy(items, getKey) {
  return items.reduce((acc, item) => {
    const key = getKey(item);
    (acc[key] ??= []).push(item);
    return acc;
  }, {});
}$snip$
),
(
  'js-pick-fields',
  'Выбор разрешённых полей объекта',
  'js',
  'code',
  'easy',
  'short',
  9,
  'Object.hasOwn и санитизация',
  $sum$Создаёт новый объект только из разрешённых ключей, отбрасывая лишние поля перед отправкой в API.$sum$,
  ARRAY['Object.hasOwn', 'for..of', 'allowlist'],
  $snip$export function pick(source, keys) {
  const out = {};
  for (const key of keys) {
    if (Object.hasOwn(source, key)) {
      out[key] = source[key];
    }
  }
  return out;
}$snip$
),
(
  'js-throttle-scroll',
  'Функция throttle для частых событий',
  'js',
  'code',
  'medium',
  'short',
  10,
  'Ограничение частоты вызовов',
  $sum$В отличие от debounce, throttle гарантирует вызов не чаще одного раза в limit миллисекунд — идеально для scroll и mousemove.$sum$,
  ARRAY['inThrottle flag', 'setTimeout', 'Date.now()'],
  $snip$export function throttle(fn, limitMs = 200) {
  let lastRun = 0;
  return (...args) => {
    const now = Date.now();
    if (now - lastRun >= limitMs) {
      lastRun = now;
      fn(...args);
    }
  };
}$snip$
),
(
  'js-deep-clone-json',
  'Безопасный парсинг с fallback',
  'js',
  'code',
  'medium',
  'short',
  11,
  'JSON.parse и localStorage',
  $sum$Читает JSON из localStorage и возвращает значение по умолчанию при повреждённых данных или недоступности хранилища.$sum$,
  ARRAY['localStorage.getItem', 'JSON.parse', 'try / catch'],
  $snip$export function readStorage(key, fallback) {
  try {
    const raw = localStorage.getItem(key);
    return raw ? JSON.parse(raw) : fallback;
  } catch {
    return fallback;
  }
}$snip$
),
(
  'js-query-string',
  'Сборка URLSearchParams без пустых полей',
  'js',
  'code',
  'medium',
  'medium',
  12,
  'URLSearchParams и фильтрация',
  $sum$Превращает объект фильтров в query-строку URL, автоматически пропуская undefined, null и пустые строки.$sum$,
  ARRAY['new URLSearchParams()', 'Object.entries()', 'params.set()'],
  $snip$export function buildQuery(filters) {
  const params = new URLSearchParams();
  for (const [k, v] of Object.entries(filters)) {
    if (v !== undefined && v !== null && v !== "") {
      params.set(k, String(v));
    }
  }
  const qs = params.toString();
  return qs ? "?" + qs : "";
}$snip$
),
(
  'js-memoize-fn',
  'Мемоизация чистых функций через Map',
  'js',
  'code',
  'medium',
  'medium',
  13,
  'Кэширование результатов в Map',
  $sum$Сохраняет вычисленный результат по ключу аргументов, ускоряя повторные вызовы с теми же параметрами.$sum$,
  ARRAY['new Map()', 'JSON.stringify(args)', 'cache.has()'],
  $snip$export function memoize(fn) {
  const cache = new Map();
  return (...args) => {
    const key = JSON.stringify(args);
    if (cache.has(key)) return cache.get(key);
    const val = fn(...args);
    cache.set(key, val);
    return val;
  };
}$snip$
),
(
  'js-event-bus',
  'Компактный EventBus (Pub/Sub)',
  'js',
  'code',
  'medium',
  'medium',
  14,
  'Паттерн Наблюдатель (Observer)',
  $sum$Позволяет модулям подписываться на события через on(), отписываться функцией-cleanup и рассылать уведомления через emit().$sum$,
  ARRAY['Map<string, Set>', 'unsubscribe fn', 'Set.delete()'],
  $snip$export function createEventBus() {
  const listeners = new Map();
  return {
    on(event, fn) {
      if (!listeners.has(event)) listeners.set(event, new Set());
      listeners.get(event).add(fn);
      return () => listeners.get(event)?.delete(fn);
    },
    emit(event, payload) {
      listeners.get(event)?.forEach((fn) => fn(payload));
    },
  };
}$snip$
),
(
  'js-async-pool',
  'Очередь параллельных задач Async Pool',
  'js',
  'code',
  'hard',
  'medium',
  15,
  'Контроль конкурентности в JS',
  $sum$Выполняет массив асинхронных задач с ограничением concurrency (например, по 4 одновременно), сохраняя исходный порядок результатов.$sum$,
  ARRAY['Promise.all', 'Array.from workers', 'shared cursor idx++'],
  $snip$export async function runWithLimit(items, limit, worker) {
  const results = new Array(items.length);
  let cursor = 0;

  async function next() {
    while (cursor < items.length) {
      const idx = cursor++;
      results[idx] = await worker(items[idx], idx);
    }
  }

  const workers = Array.from({ length: Math.min(limit, items.length) }, () => next());
  await Promise.all(workers);
  return results;
}$snip$
),
(
  'js-sse-stream-reader',
  'Чтение потокового ответа Fetch (Stream)',
  'js',
  'code',
  'hard',
  'long',
  16,
  'ReadableStream и TextDecoder',
  $sum$Читает ответ сервера по частям через getReader() и TextDecoder({ stream: true }), что нужно для AI-стриминга и логов в реальном времени.$sum$,
  ARRAY['res.body.getReader()', 'new TextDecoder()', 'while (true)', 'done / value'],
  $snip$export async function streamLines(url, onLine) {
  const res = await fetch(url);
  if (!res.ok || !res.body) throw new Error("Stream unavailable");
  const reader = res.body.getReader();
  const decoder = new TextDecoder();
  let buffer = "";

  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    buffer += decoder.decode(value, { stream: true });
    const parts = buffer.split("\n");
    buffer = parts.pop() ?? "";
    for (const line of parts) {
      if (line.trim()) onLine(line);
    }
  }
}$snip$
),
(
  'js-ttl-store',
  'Хранилище с автоочисткой по TTL',
  'js',
  'code',
  'hard',
  'long',
  17,
  'Кэш с временем жизни ключей',
  $sum$Класс TTLCache хранит пары ключ-значение с индивидуальным временем истечения и удаляет просроченные элементы при чтении.$sum$,
  ARRAY['class TTLCache', 'expiresAt = Date.now() + ttl', 'sweep()'],
  $snip$export class TTLCache {
  constructor(defaultTtlMs = 60000) {
    this.defaultTtlMs = defaultTtlMs;
    this.store = new Map();
  }

  set(key, value, ttlMs = this.defaultTtlMs) {
    this.store.set(key, { value, expiresAt: Date.now() + ttlMs });
  }

  get(key) {
    const entry = this.store.get(key);
    if (!entry) return null;
    if (Date.now() > entry.expiresAt) {
      this.store.delete(key);
      return null;
    }
    return entry.value;
  }
}$snip$
),
(
  'js-dedupe-inflight',
  'Дедупликация одновременных запросов',
  'js',
  'code',
  'hard',
  'long',
  18,
  'In-flight Promise Deduplication',
  $sum$Если три компонента одновременно запрашивают /api/me, функция отправляет на сервер ровно один сетевой запрос и делится одним Promise.$sum$,
  ARRAY['inflight Map', 'finally { inflight.delete }', 'shared Promise'],
  $snip$const inflight = new Map();

export function fetchDeduplicated(url, options = {}) {
  const key = (options.method || "GET") + ":" + url;
  if (inflight.has(key)) {
    return inflight.get(key);
  }
  const promise = fetch(url, options)
    .then((res) => {
      if (!res.ok) throw new Error("Request failed: " + res.status);
      return res.json();
    })
    .finally(() => {
      inflight.delete(key);
    });
  inflight.set(key, promise);
  return promise;
}$snip$
),
(
  'js-express-rate-middleware',
  'Middleware лимитера запросов Express',
  'js',
  'code',
  'expert',
  'long',
  19,
  'Безопасность HTTP и 429 Too Many Requests',
  $sum$Подсчитывает запросы по IP-адресу в фиксированном окне, выставляет заголовок Retry-After и возвращает статус 429 при превышении лимита.$sum$,
  ARRAY['req.ip', 'res.setHeader("Retry-After")', '429 status', 'next()'],
  $snip$export function createRateLimiter({ max = 60, windowMs = 60000 } = {}) {
  const hits = new Map();
  return function rateLimiter(req, res, next) {
    const key = req.ip || "unknown";
    const now = Date.now();
    const record = hits.get(key);

    if (!record || now > record.resetAt) {
      hits.set(key, { count: 1, resetAt: now + windowMs });
      return next();
    }

    record.count += 1;
    if (record.count > max) {
      const retrySec = Math.ceil((record.resetAt - now) / 1000);
      res.setHeader("Retry-After", String(retrySec));
      return res.status(429).json({ error: "Too many requests" });
    }
    return next();
  };
}$snip$
),
(
  'js-websocket-reconnect',
  'WebSocket клиент с переподключением',
  'js',
  'code',
  'expert',
  'long',
  20,
  'Real-time сокеты и Exponential Backoff',
  $sum$Подключается к WebSocket-серверу, рассылает входящие JSON-сообщения и автоматически переподключается с растущей задержкой при разрыве связи.$sum$,
  ARRAY['new WebSocket(url)', 'onclose reconnect', 'Math.min backoff', 'close()'],
  $snip$export function createReconnectingSocket(url, onMessage) {
  let ws = null;
  let retries = 0;
  let stopped = false;

  function connect() {
    if (stopped) return;
    ws = new WebSocket(url);
    ws.onopen = () => {
      retries = 0;
    };
    ws.onmessage = (event) => {
      onMessage(JSON.parse(event.data));
    };
    ws.onclose = () => {
      if (stopped) return;
      const delay = Math.min(1000 * 2 ** retries, 15000);
      retries += 1;
      setTimeout(connect, delay);
    };
  }

  connect();
  return {
    send: (data) => ws?.readyState === WebSocket.OPEN && ws.send(JSON.stringify(data)),
    close: () => { stopped = true; ws?.close(); },
  };
}$snip$
),
(
  'ts-non-nullable-filter',
  'Type Predicate для фильтрации null',
  'ts',
  'code',
  'easy',
  'short',
  7,
  'Type Predicates (x is T)',
  $sum$Предикат val is T подсказывает TypeScript, что после .filter(isDefined) в массиве не осталось null или undefined.$sum$,
  ARRAY['val is T', 'NonNullable', '.filter(isDefined)'],
  $snip$export function isDefined<T>(val: T | null | undefined): val is T {
  return val !== null && val !== undefined;
}$snip$
),
(
  'ts-readonly-tuple',
  'Strict Record и as const конфиг',
  'ts',
  'code',
  'easy',
  'short',
  8,
  'Record<K, V> и satisfies',
  $sum$Оператор satisfies проверяет структуру словаря по типу без потери точных строковых литералов ключей.$sum$,
  ARRAY['satisfies Record<...>', 'as const', 'keyof typeof'],
  $snip$export const ROLE_LABELS = {
  admin: "Administrator",
  player: "Player",
  guest: "Guest",
} as const satisfies Record<string, string>;

export type Role = keyof typeof ROLE_LABELS;$snip$
),
(
  'ts-assert-never',
  'Исчерпывающая проверка switch (never)',
  'ts',
  'code',
  'easy',
  'short',
  9,
  'Exhaustive Check через never',
  $sum$Если в union добавится новый вариант, компилятор сразу подсветит ошибку в assertNever, не давая забыть ветку switch.$sum$,
  ARRAY['value: never', 'throw new Error', 'exhaustive switch'],
  $snip$export function assertNever(value: never): never {
  throw new Error("Unexpected discriminated value: " + String(value));
}$snip$
),
(
  'ts-generic-omit-pick',
  'DTO проекции через Pick и Omit',
  'ts',
  'code',
  'easy',
  'medium',
  10,
  'Utility Types: Omit и Pick',
  $sum$Выводит безопасный публичный профиль пользователя без passwordHash, переиспользуя исходный интерфейс UserEntity.$sum$,
  ARRAY['Omit<T, K>', 'Pick<T, K>', 'Partial<T>'],
  $snip$export interface UserEntity {
  id: string;
  username: string;
  passwordHash: string;
  createdAt: string;
}

export type PublicUser = Omit<UserEntity, "passwordHash">;
export type UserPatch = Partial<Pick<UserEntity, "username">>;$snip$
),
(
  'ts-typed-env-loader',
  'Типизированный парсер env-переменных',
  'ts',
  'code',
  'easy',
  'short',
  11,
  'Fail-fast конфигурация',
  $sum$Гарантирует наличие обязательной переменной окружения при старте сервера, бросая понятную ошибку вместо скрытого undefined.$sum$,
  ARRAY['process.env[name]', 'throw new Error', 'return val'],
  $snip$export function requireEnv(name: string): string {
  const value = process.env[name]?.trim();
  if (!value) {
    throw new Error(`Missing required env variable: ${name}`);
  }
  return value;
}$snip$
),
(
  'ts-typed-event-emitter',
  'Строго типизированный EventEmitter',
  'ts',
  'code',
  'medium',
  'long',
  12,
  'Generics с картой событий K extends keyof Events',
  $sum$Связывает имя события с типом payload так, чтобы обработчик автоматически получал точный тип аргумента без приведений as.$sum$,
  ARRAY['K extends keyof Events', 'Map<keyof Events, Set>', 'off()'],
  $snip$export class TypedEmitter<Events extends Record<string, unknown>> {
  private map = new Map<keyof Events, Set<(arg: never) => void>>();

  on<K extends keyof Events>(event: K, fn: (payload: Events[K]) => void): () => void {
    const set = this.map.get(event) ?? new Set();
    set.add(fn as (arg: never) => void);
    this.map.set(event, set);
    return () => set.delete(fn as (arg: never) => void);
  }

  emit<K extends keyof Events>(event: K, payload: Events[K]): void {
    this.map.get(event)?.forEach((fn) => (fn as (arg: Events[K]) => void)(payload));
  }
}$snip$
),
(
  'ts-paginate-helper',
  'Generic-пагинация ответа API',
  'ts',
  'code',
  'medium',
  'medium',
  13,
  'Paginated<T> контракт',
  $sum$Формирует стандартный конверт ответа с элементами items, общим количеством total и вычислением hasNextPage.$sum$,
  ARRAY['interface Paginated<T>', 'Math.ceil', 'hasNextPage'],
  $snip$export interface Paginated<T> {
  items: T[];
  page: number;
  limit: number;
  total: number;
  hasNextPage: boolean;
}

export function makePage<T>(items: T[], total: number, page: number, limit: number): Paginated<T> {
  return {
    items,
    page,
    limit,
    total,
    hasNextPage: page * limit < total,
  };
}$snip$
),
(
  'ts-middleware-validate',
  'Универсальный Zod-валидатор для Express',
  'ts',
  'code',
  'medium',
  'long',
  14,
  'Middleware Factory + ZodSchema<T>',
  $sum$Фабрика middleware принимает любую схему Zod, парсит req.body, записывает очищенные данные обратно и передаёт ошибку при невалидном JSON.$sum$,
  ARRAY['z.ZodType<T>', 'schema.safeParse', 'RequestHandler'],
  $snip$import type { Request, Response, NextFunction } from "express";
import type { ZodType } from "zod";

export function validateBody<T>(schema: ZodType<T>) {
  return (req: Request, res: Response, next: NextFunction): void => {
    const parsed = schema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: parsed.error.issues[0]?.message ?? "Invalid body" });
      return;
    }
    req.body = parsed.data;
    next();
  };
}$snip$
),
(
  'ts-jwt-auth-middleware',
  'Middleware проверки JWT Cookie и Bearer',
  'ts',
  'code',
  'hard',
  'long',
  15,
  'Аутентификация и расширение Request',
  $sum$Извлекает токен из HttpOnly cookie или заголовка Authorization Bearer, верифицирует подпись и прикрепляет payload к запросу.$sum$,
  ARRAY['AuthenticatedRequest', 'startsWith("Bearer ")', '401 Unauthorized'],
  $snip$import type { Request, Response, NextFunction } from "express";

export interface AuthPayload {
  sub: string;
  username: string;
}

export interface AuthedRequest extends Request {
  user?: AuthPayload;
}

export function requireBearerOrCookie(verify: (t: string) => AuthPayload | null) {
  return (req: AuthedRequest, res: Response, next: NextFunction): void => {
    const cookieToken = req.cookies?.blindcode_session as string | undefined;
    const header = req.headers.authorization;
    const bearer = header?.startsWith("Bearer ") ? header.slice(7).trim() : undefined;
    const token = cookieToken || bearer;
    const payload = token ? verify(token) : null;
    if (!payload) {
      res.status(401).json({ error: "Authentication required" });
      return;
    }
    req.user = payload;
    next();
  };
}$snip$
),
(
  'ts-pg-repository',
  'Типизированный PostgreSQL репозиторий',
  'ts',
  'code',
  'hard',
  'long',
  16,
  'Parametric SQL + Upsert в TypeScript',
  $sum$Инкапсулирует SQL-запрос сохранения лучшего результата на язык с использованием параметризованных аргументов $1..$4 и маппингом строк.$sum$,
  ARRAY['Pool.query<Row>', 'ON CONFLICT DO UPDATE', 'parameterized SQL'],
  $snip$import type { Pool } from "pg";

export interface RunRow {
  id: string;
  language: string;
  wpm: string;
  accuracy: string;
  created_at: string;
}

export class RunRepository {
  constructor(private readonly pool: Pool) {}

  async upsertBestRun(userId: string, language: string, wpm: number, accuracy: number) {
    const { rows } = await this.pool.query<RunRow>(
      `INSERT INTO typing_runs (user_id, language, wpm, accuracy)
       VALUES ($1, $2, $3, $4)
       ON CONFLICT (user_id, language) DO UPDATE SET
         wpm = GREATEST(typing_runs.wpm, EXCLUDED.wpm),
         accuracy = EXCLUDED.accuracy,
         created_at = NOW()
       RETURNING id, language, wpm, accuracy, created_at`,
      [userId, language, wpm, accuracy]
    );
    return rows[0];
  }
}$snip$
),
(
  'ts-retry-http-client',
  'Typed API Client с Retry и Backoff',
  'ts',
  'code',
  'hard',
  'long',
  17,
  'HTTP-клиент для бэкенд-интеграций',
  $sum$Повторяет запрос только при сетевых сбоях и серверных ошибках 5xx, не тратя попытки впустую на 400/401/404.$sum$,
  ARRAY['res.status >= 500', 'AbortSignal.timeout', 'exponential delay'],
  $snip$export async function requestJson<T>(url: string, retries = 3): Promise<T> {
  let lastErr: unknown;
  for (let attempt = 0; attempt < retries; attempt++) {
    try {
      const res = await fetch(url, { signal: AbortSignal.timeout(5000) });
      if (res.status >= 400 && res.status < 500) {
        throw new Error(`Client error: ${res.status}`);
      }
      if (!res.ok) throw new Error(`Server error: ${res.status}`);
      return (await res.json()) as T;
    } catch (err) {
      lastErr = err;
      if (attempt === retries - 1) break;
      await new Promise((r) => setTimeout(r, 300 * 2 ** attempt));
    }
  }
  throw lastErr;
}$snip$
),
(
  'ts-di-container',
  'Лёгкий DI-контейнер сервисов',
  'ts',
  'code',
  'hard',
  'long',
  18,
  'Dependency Injection и Singleton кэш',
  $sum$Регистрирует фабрики сервисов по строковым токенам и лениво создаёт ровно один экземпляр каждого сервиса при первом обращении.$sum$,
  ARRAY['Map<string, Factory>', 'singleton cache', 'resolve<T>()'],
  $snip$type Factory<T> = () => T;

export class Container {
  private factories = new Map<string, Factory<unknown>>();
  private instances = new Map<string, unknown>();

  register<T>(token: string, factory: Factory<T>): void {
    this.factories.set(token, factory);
    this.instances.delete(token);
  }

  resolve<T>(token: string): T {
    if (this.instances.has(token)) {
      return this.instances.get(token) as T;
    }
    const factory = this.factories.get(token);
    if (!factory) throw new Error(`Service not registered: ${token}`);
    const created = factory() as T;
    this.instances.set(token, created);
    return created;
  }
}$snip$
),
(
  'ts-token-bucket',
  'Token Bucket Limiter на TypeScript',
  'ts',
  'code',
  'expert',
  'long',
  19,
  'Алгоритм Token Bucket',
  $sum$Непрерывно пополняет токены с заданной скоростью refillPerSec и допускает короткие всплески нагрузки до capacity.$sum$,
  ARRAY['Math.min(capacity, tokens + refill)', 'Date.now() delta', 'consume()'],
  $snip$interface BucketState {
  tokens: number;
  updatedAt: number;
}

export class TokenBucketLimiter {
  private readonly buckets = new Map<string, BucketState>();

  constructor(
    private readonly capacity: number,
    private readonly refillPerSec: number
  ) {}

  consume(key: string, cost = 1): boolean {
    const now = Date.now();
    const state = this.buckets.get(key) ?? { tokens: this.capacity, updatedAt: now };
    const elapsedSec = Math.max(0, (now - state.updatedAt) / 1000);
    const replenished = Math.min(this.capacity, state.tokens + elapsedSec * this.refillPerSec);

    if (replenished < cost) {
      this.buckets.set(key, { tokens: replenished, updatedAt: now });
      return false;
    }

    this.buckets.set(key, { tokens: replenished - cost, updatedAt: now });
    return true;
  }
}$snip$
),
(
  'ts-webhook-router',
  'Безопасный обработчик Webhook с подписью',
  'ts',
  'code',
  'expert',
  'long',
  20,
  'HMAC SHA-256 + timingSafeEqual в Node',
  $sum$Проверяет криптографическую подпись вебхука через timingSafeEqual, защищает от replay-атак по timestamp и передаёт событие в обработчик.$sum$,
  ARRAY['crypto.createHmac', 'crypto.timingSafeEqual', 'Buffer.from', 'replay window'],
  $snip$import crypto from "node:crypto";
import type { Request, Response } from "express";

export function verifySignedWebhook(secret: string, maxSkewSec = 300) {
  return async (req: Request, res: Response): Promise<void> => {
    const sig = req.header("x-signature") ?? "";
    const ts = Number(req.header("x-timestamp") ?? "0");
    const nowSec = Math.floor(Date.now() / 1000);

    if (!Number.isFinite(ts) || Math.abs(nowSec - ts) > maxSkewSec) {
      res.status(401).json({ error: "Stale webhook timestamp" });
      return;
    }

    const raw = JSON.stringify(req.body);
    const expected = crypto.createHmac("sha256", secret).update(`${ts}.${raw}`).digest("hex");
    const a = Buffer.from(sig);
    const b = Buffer.from(expected);

    if (a.length !== b.length || !crypto.timingSafeEqual(a, b)) {
      res.status(401).json({ error: "Invalid webhook signature" });
      return;
    }
    res.status(200).json({ received: true });
  };
}$snip$
),
(
  'php-mask-email',
  'Маскирование email для логов',
  'php',
  'code',
  'easy',
  'medium',
  7,
  'Безопасное логирование PII',
  $sum$Скрывает часть локального имени почты звёздочками, чтобы email не утекал целиком в логи и публичные ответы.$sum$,
  ARRAY['explode("@", ...)', 'substr()', 'str_repeat()'],
  $snip$<?php
function maskEmail(string $email): string {
    [$name, $domain] = explode('@', $email, 2);
    $visible = substr($name, 0, 2);
    return $visible . str_repeat('*', max(2, strlen($name) - 2)) . '@' . $domain;
}$snip$
),
(
  'php-enum-status',
  'Backed Enum и match() в PHP 8.1+',
  'php',
  'code',
  'easy',
  'medium',
  8,
  'Backed Enum и строгое выражение match',
  $sum$Использует типизированный enum и выражение match для сопоставления режима игры с читаемым названием без break.$sum$,
  ARRAY['enum GameMode: string', 'match ($this)', 'case Standard'],
  $snip$<?php
enum GameMode: string {
    case Standard = 'standard';
    case Blind = 'blind';
    case SuddenDeath = 'sudden_death';

    public function label(): string {
        return match ($this) {
            self::Standard => 'Classic',
            self::Blind => 'Blind Mode',
            self::SuddenDeath => 'Sudden Death',
        };
    }
}$snip$
),
(
  'php-safe-redirect',
  'Защита от Open Redirect',
  'php',
  'code',
  'easy',
  'short',
  9,
  'Безопасность редиректов',
  $sum$Разрешает редирект только на локальные пути приложения, начиная с одиночного /, блокируя внешние фишинговые ссылки.$sum$,
  ARRAY['str_starts_with', 'parse_url', 'Open Redirect guard'],
  $snip$<?php
function sanitizeRedirect(string $target): string {
    if (!str_starts_with($target, '/') || str_starts_with($target, '//')) {
        return '/';
    }
    return $target;
}$snip$
),
(
  'php-password-hasher',
  'Хэширование паролей Argon2id',
  'php',
  'code',
  'medium',
  'medium',
  10,
  'password_hash и password_verify',
  $sum$Хэширует пароль алгоритмом Argon2id и проверяет совпадение без хранения открытого текста или ручных солей.$sum$,
  ARRAY['PASSWORD_ARGON2ID', 'password_hash()', 'password_verify()'],
  $snip$<?php
final class PasswordService {
    public function hash(string $plain): string {
        return password_hash($plain, PASSWORD_ARGON2ID);
    }

    public function verify(string $plain, string $hash): bool {
        return password_verify($plain, $hash);
    }
}$snip$
),
(
  'php-dto-readonly',
  'Readonly класс DTO результата',
  'php',
  'code',
  'medium',
  'medium',
  11,
  'PHP 8.2 readonly class и валидация',
  $sum$Неизменяемый объект RunDto проверяет точность в конструкторе и гарантирует корректность данных до записи в базу.$sum$,
  ARRAY['readonly class', 'InvalidArgumentException', 'private/public properties'],
  $snip$<?php
readonly class RunDto {
    public function __construct(
        public string $language,
        public float $wpm,
        public float $accuracy,
    ) {
        if ($this->accuracy < 0 || $this->accuracy > 100) {
            throw new InvalidArgumentException('Accuracy must be 0..100');
        }
    }
}$snip$
),
(
  'php-csrf-token',
  'Генерация и проверка CSRF-токена',
  'php',
  'code',
  'medium',
  'medium',
  12,
  'random_bytes и hash_equals',
  $sum$Генерирует криптостойкий токен из 32 байт и проверяет его через hash_equals для защиты форм от CSRF-атак.$sum$,
  ARRAY['random_bytes(32)', 'bin2hex()', 'hash_equals()'],
  $snip$<?php
final class CsrfGuard {
    public static function issue(): string {
        $token = bin2hex(random_bytes(32));
        $_SESSION['csrf_token'] = $token;
        return $token;
    }

    public static function check(string $submitted): bool {
        $stored = $_SESSION['csrf_token'] ?? '';
        return $stored !== '' && hash_equals($stored, $submitted);
    }
}$snip$
),
(
  'php-paginate-sql',
  'Пагинация запросов в PDO',
  'php',
  'code',
  'medium',
  'medium',
  13,
  'PDO::PARAM_INT для LIMIT/OFFSET',
  $sum$Явно привязывает целочисленные параметры LIMIT и OFFSET через bindValue(..., PDO::PARAM_INT), чтобы PostgreSQL и MySQL не ругались на строковые кавычки.$sum$,
  ARRAY['bindValue()', 'PDO::PARAM_INT', 'fetchAll(PDO::FETCH_ASSOC)'],
  $snip$<?php
function fetchSnippetsPage(PDO $pdo, int $page, int $perPage = 20): array {
    $offset = max(0, ($page - 1) * $perPage);
    $stmt = $pdo->prepare('SELECT id, title, language FROM snippets ORDER BY step_order LIMIT :lim OFFSET :off');
    $stmt->bindValue(':lim', $perPage, PDO::PARAM_INT);
    $stmt->bindValue(':off', $offset, PDO::PARAM_INT);
    $stmt->execute();
    return $stmt->fetchAll(PDO::FETCH_ASSOC);
}$snip$
),
(
  'php-retry-curl',
  'HTTP-клиент на cURL с таймаутом',
  'php',
  'code',
  'medium',
  'long',
  14,
  'Интеграции через ext-curl',
  $sum$Выполняет GET-запрос с короткими таймаутами соединения и чтения, проверяет код ответа HTTP и декодирует JSON.$sum$,
  ARRAY['curl_init()', 'CURLOPT_TIMEOUT', 'CURLINFO_HTTP_CODE', 'json_decode'],
  $snip$<?php
function httpGetJson(string $url, int $timeoutSec = 5): array {
    $ch = curl_init($url);
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT => $timeoutSec,
        CURLOPT_CONNECTTIMEOUT => 2,
    ]);
    $body = curl_exec($ch);
    $code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);
    if ($body === false || $code >= 400) {
        throw new RuntimeException("HTTP error: {$code}");
    }
    return json_decode($body, true, 512, JSON_THROW_ON_ERROR);
}$snip$
),
(
  'php-pdo-upsert-best',
  'Репозиторий лучшего рекорда PostgreSQL',
  'php',
  'code',
  'hard',
  'long',
  15,
  'PDO + ON CONFLICT перезапись рекорда',
  $sum$Проверяет текущий рекорд пользователя по языку и обновляет единственную строку только если новый WPM выше старого — экономия места в БД.$sum$,
  ARRAY['ON CONFLICT (user_id, language)', 'DO UPDATE WHERE', 'PDO transaction'],
  $snip$<?php
final class RunRepository {
    public function __construct(private PDO $pdo) {}

    public function saveBestRecord(string $userId, string $lang, float $wpm, float $acc): array {
        $sql = <<<SQL
            INSERT INTO typing_runs (user_id, language, wpm, accuracy)
            VALUES (:uid, :lang, :wpm, :acc)
            ON CONFLICT (user_id, language) DO UPDATE SET
                wpm = EXCLUDED.wpm,
                accuracy = EXCLUDED.accuracy,
                created_at = NOW()
            WHERE EXCLUDED.wpm > typing_runs.wpm
               OR (EXCLUDED.wpm = typing_runs.wpm AND EXCLUDED.accuracy >= typing_runs.accuracy)
            RETURNING id, language, wpm, accuracy
        SQL;
        $stmt = $pdo->prepare($sql);
        $stmt->execute([':uid' => $userId, ':lang' => $lang, ':wpm' => $wpm, ':acc' => $acc]);
        return $stmt->fetch(PDO::FETCH_ASSOC) ?: [];
    }
}$snip$
),
(
  'php-jwt-hs256',
  'Компактный генератор JWT HS256',
  'php',
  'code',
  'hard',
  'long',
  16,
  'Base64URL и подпись JWT вручную',
  $sum$Собирает заголовок, полезную нагрузку с временем истечения exp и подписывает токен через HMAC-SHA256 в формате Base64URL.$sum$,
  ARRAY['base64url encode', 'strtr(+/, -_)', 'hash_hmac sha256'],
  $snip$<?php
function b64url(string $data): string {
    return rtrim(strtr(base64_encode($data), '+/', '-_'), '=');
}

function issueJwt(array $claims, string $secret, int $ttlSec = 3600): string {
    $header = b64url(json_encode(['alg' => 'HS256', 'typ' => 'JWT']));
    $claims['iat'] = time();
    $claims['exp'] = time() + $ttlSec;
    $payload = b64url(json_encode($claims, JSON_THROW_ON_ERROR));
    $signature = b64url(hash_hmac('sha256', "$header.$payload", $secret, true));
    return "$header.$payload.$signature";
}$snip$
),
(
  'php-router-dispatch',
  'Минималистичный HTTP-роутер на PHP',
  'php',
  'code',
  'hard',
  'long',
  17,
  'Маршрутизация и регулярные выражения',
  $sum$Сопоставляет HTTP-метод и URI с зарегистрированными маршрутами, извлекает параметры пути и возвращает 404 если маршрут не найден.$sum$,
  ARRAY['preg_match()', 'array_filter', 'callable handler'],
  $snip$<?php
final class MiniRouter {
    private array $routes = [];

    public function add(string $method, string $pattern, callable $handler): void {
        $regex = '#^' . preg_replace('/{(w+)}/', '(?P<$1>[^/]+)', $pattern) . '$#';
        $this->routes[] = [$method, $regex, $handler];
    }

    public function dispatch(string $method, string $path): mixed {
        foreach ($this->routes as [$m, $regex, $handler]) {
            if ($m === $method && preg_match($regex, $path, $matches)) {
                $params = array_filter($matches, 'is_string', ARRAY_FILTER_USE_KEY);
                return $handler($params);
            }
        }
        http_response_code(404);
        return ['error' => 'Not found'];
    }
}$snip$
),
(
  'php-transaction-transfer',
  'Транзакция перевода с ROLLBACK',
  'php',
  'code',
  'hard',
  'long',
  18,
  'ACID-транзакции и FOR UPDATE',
  $sum$Блокирует счёт отправителя через SELECT ... FOR UPDATE, проверяет баланс и откатывает всю операцию в catch при любой ошибке.$sum$,
  ARRAY['beginTransaction()', 'SELECT ... FOR UPDATE', 'rollBack()', 'commit()'],
  $snip$<?php
function transferCredits(PDO $pdo, string $fromId, string $toId, int $amount): void {
    if ($amount <= 0) throw new InvalidArgumentException('Positive amount required');
    $pdo->beginTransaction();
    try {
        $stmt = $pdo->prepare('SELECT balance FROM wallets WHERE user_id = :id FOR UPDATE');
        $stmt->execute([':id' => $fromId]);
        $balance = (int) $stmt->fetchColumn();
        if ($balance < $amount) throw new RuntimeException('Insufficient funds');

        $pdo->prepare('UPDATE wallets SET balance = balance - :a WHERE user_id = :id')
            ->execute([':a' => $amount, ':id' => $fromId]);
        $pdo->prepare('UPDATE wallets SET balance = balance + :a WHERE user_id = :id')
            ->execute([':a' => $amount, ':id' => $toId]);
        $pdo->commit();
    } catch (Throwable $e) {
        $pdo->rollBack();
        throw $e;
    }
}$snip$
),
(
  'php-cache-aside-redis',
  'Сервис кэширования Cache-Aside (Redis + DB)',
  'php',
  'code',
  'expert',
  'long',
  19,
  'Интеграция Redis и fallback в PostgreSQL',
  $sum$Сначала ищет таблицу лидеров в Redis; если ключа нет, загружает из БД и сохраняет сериализованный JSON с TTL 60 секунд.$sum$,
  ARRAY['Redis->get()', 'setex()', 'json_encode/decode', 'fallback closure'],
  $snip$<?php
final class LeaderboardCache {
    public function __construct(
        private Redis $redis,
        private PDO $pdo,
    ) {}

    public function getTop(string $language): array {
        $key = "leaderboard:top:{$language}";
        $cached = $this->redis->get($key);
        if (is_string($cached)) {
            return json_decode($cached, true, 512, JSON_THROW_ON_ERROR);
        }

        $stmt = $this->pdo->prepare(
            'SELECT u.username, r.wpm, r.accuracy
             FROM typing_runs r JOIN users u ON u.id = r.user_id
             WHERE r.language = :lang ORDER BY r.wpm DESC LIMIT 25'
        );
        $stmt->execute([':lang' => $language]);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
        $this->redis->setex($key, 60, json_encode($rows, JSON_THROW_ON_ERROR));
        return $rows;
    }
}$snip$
),
(
  'php-api-client-psr',
  'Полноценный API-клиент с Bearer и Retry',
  'php',
  'code',
  'expert',
  'long',
  20,
  'Production-интеграция с внешним REST API',
  $sum$Отправляет JSON POST-запрос с Bearer-авторизацией, повторяет попытку до 3 раз при временных сбоях 5xx и логирует ошибки.$sum$,
  ARRAY['curl_setopt_array', 'Authorization: Bearer', 'retry loop', 'usleep backoff'],
  $snip$<?php
final class ExternalApiClient {
    public function __construct(
        private string $baseUrl,
        private string $apiToken,
    ) {}

    public function postJson(string $path, array $data, int $retries = 3): array {
        $payload = json_encode($data, JSON_THROW_ON_ERROR);
        for ($i = 1; $i <= $retries; $i++) {
            $ch = curl_init(rtrim($this->baseUrl, '/') . $path);
            curl_setopt_array($ch, [
                CURLOPT_POST => true,
                CURLOPT_POSTFIELDS => $payload,
                CURLOPT_RETURNTRANSFER => true,
                CURLOPT_TIMEOUT => 5,
                CURLOPT_HTTPHEADER => [
                    'Content-Type: application/json',
                    'Authorization: Bearer ' . $this->apiToken,
                ],
            ]);
            $raw = curl_exec($ch);
            $code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
            curl_close($ch);

            if ($raw !== false && $code >= 200 && $code < 300) {
                return json_decode($raw, true, 512, JSON_THROW_ON_ERROR);
            }
            if ($code >= 400 && $code < 500) {
                throw new RuntimeException("Client error HTTP {$code}");
            }
            if ($i < $retries) {
                usleep(200_000 * $i);
            }
        }
        throw new RuntimeException('External API unavailable after retries');
    }
}$snip$
),
(
  'go-string-trim-unique',
  'Дедупликация слайса строк в Go',
  'go',
  'code',
  'easy',
  'medium',
  7,
  'Map как Set (map[string]struct{})',
  $sum$Удаляет повторяющиеся строки с сохранением порядка с помощью пустой структуры struct{} — она занимает 0 байт памяти.$sum$,
  ARRAY['map[string]struct{}', 'strings.TrimSpace', '_, ok := seen[s]'],
  $snip$func UniqueTags(tags []string) []string {
    seen := make(map[string]struct{}, len(tags))
    out := make([]string, 0, len(tags))
    for _, raw := range tags {
        tag := strings.TrimSpace(raw)
        if tag == "" {
            continue
        }
        if _, ok := seen[tag]; !ok {
            seen[tag] = struct{}{}
            out = append(out, tag)
        }
    }
    return out
}$snip$
),
(
  'go-env-default',
  'Чтение переменной окружения с fallback',
  'go',
  'code',
  'easy',
  'short',
  8,
  'os.LookupEnv и конфигурация',
  $sum$Читает переменную окружения через os.LookupEnv и возвращает значение по умолчанию, если она не задана или пустая.$sum$,
  ARRAY['os.LookupEnv', 'strings.TrimSpace', 'fallback string'],
  $snip$func GetEnv(key, fallback string) string {
    if val, ok := os.LookupEnv(key); ok && strings.TrimSpace(val) != "" {
        return val
    }
    return fallback
}$snip$
),
(
  'go-generic-contains',
  'Обобщённый хелпер Contains[T comparable]',
  'go',
  'code',
  'easy',
  'short',
  9,
  'Go Generics [T comparable]',
  $sum$Проверяет наличие элемента в срезе любого сравнимого типа с помощью дженериков Go 1.18+.$sum$,
  ARRAY['[T comparable]', 'for _, item := range', 'return true / false'],
  $snip$func Contains[T comparable](items []T, target T) bool {
    for _, item := range items {
        if item == target {
            return true
        }
    }
    return false
}$snip$
),
(
  'go-map-keys-sort',
  'Сортировка ключей map по алфавиту',
  'go',
  'code',
  'easy',
  'short',
  10,
  'slices.Sort и детерминизм map',
  $sum$Поскольку обход map в Go случайный, функция извлекает ключи в слайс и сортирует их через slices.Sort.$sum$,
  ARRAY['slices.Sort', 'make([]string, 0, len(m))', 'for k := range m'],
  $snip$func SortedKeys[V any](m map[string]V) []string {
    keys := make([]string, 0, len(m))
    for k := range m {
        keys = append(keys, k)
    }
    slices.Sort(keys)
    return keys
}$snip$
),
(
  'go-write-json-helper',
  'Хелпер writeJSON для HTTP ответов',
  'go',
  'code',
  'medium',
  'medium',
  11,
  'net/http + encoding/json',
  $sum$Стандартизирует все ответы API: выставляет заголовок JSON, код статуса и кодирует структуру в ResponseWriter.$sum$,
  ARRAY['w.Header().Set', 'w.WriteHeader(status)', 'json.NewEncoder(w)'],
  $snip$func writeJSON(w http.ResponseWriter, status int, payload any) {
    w.Header().Set("Content-Type", "application/json; charset=utf-8")
    w.WriteHeader(status)
    if err := json.NewEncoder(w).Encode(payload); err != nil {
        log.Printf("writeJSON error: %v", err)
    }
}$snip$
),
(
  'go-sync-mutex-cache',
  'Потокобезопасный кэш на sync.RWMutex',
  'go',
  'code',
  'medium',
  'medium',
  12,
  'sync.RWMutex и конкурентный доступ',
  $sum$Использует RLock для параллельного чтения и Lock для эксклюзивной записи, избегая гонок данных (data race) между горутинами.$sum$,
  ARRAY['sync.RWMutex', 'defer mu.RUnlock()', 'mu.Lock()'],
  $snip$type SafeStore[T any] struct {
    mu   sync.RWMutex
    data map[string]T
}

func (s *SafeStore[T]) Get(key string) (T, bool) {
    s.mu.RLock()
    defer s.mu.RUnlock()
    val, ok := s.data[key]
    return val, ok
}

func (s *SafeStore[T]) Set(key string, val T) {
    s.mu.Lock()
    defer s.mu.Unlock()
    s.data[key] = val
}$snip$
),
(
  'go-errors-is-as',
  'Оборачивание ошибок %w и errors.Is',
  'go',
  'code',
  'medium',
  'medium',
  13,
  'Error Wrapping в Go',
  $sum$Определяет доменную ошибку ErrNotFound, оборачивает её с контекстом через %w и сопоставляет на верхнем уровне через errors.Is.$sum$,
  ARRAY['errors.New', 'fmt.Errorf("%w")', 'errors.Is(err, ErrNotFound)'],
  $snip$var ErrNotFound = errors.New("record not found")

func LoadSnippet(id string) (string, error) {
    if id == "" {
        return "", fmt.Errorf("load snippet: %w", ErrNotFound)
    }
    return id, nil
}

func IsMissing(err error) bool {
    return errors.Is(err, ErrNotFound)
}$snip$
),
(
  'go-ticker-cleanup',
  'Фоновая очистка по time.Ticker',
  'go',
  'code',
  'medium',
  'medium',
  14,
  'select + ctx.Done() + time.NewTicker',
  $sum$Запускает периодическую задачу раз в минуту и корректно останавливает тикер при завершении контекста без утечек горутин.$sum$,
  ARRAY['time.NewTicker', 'defer ticker.Stop()', 'select { case <-ctx.Done(): }'],
  $snip$func StartCleanup(ctx context.Context, interval time.Duration, fn func()) {
    ticker := time.NewTicker(interval)
    defer ticker.Stop()
    for {
        select {
        case <-ctx.Done():
            return
        case <-ticker.C:
            fn()
        }
    }
}$snip$
),
(
  'go-worker-pool',
  'Worker Pool с каналами и WaitGroup',
  'go',
  'code',
  'hard',
  'long',
  15,
  'Конкурентные воркеры на горутинах',
  $sum$Поднимает N воркеров, которые читают задачи из канала jobs, обрабатывают их и складывают результаты в results с безопасным закрытием канала.$sum$,
  ARRAY['chan Job', 'sync.WaitGroup', 'go func()', 'close(results)'],
  $snip$func RunPool[T any, R any](ctx context.Context, workers int, items []T, fn func(T) R) []R {
    jobs := make(chan T, len(items))
    results := make(chan R, len(items))
    var wg sync.WaitGroup

    for i := 0; i < workers; i++ {
        wg.Add(1)
        go func() {
            defer wg.Done()
            for job := range jobs {
                if ctx.Err() != nil {
                    return
                }
                results <- fn(job)
            }
        }()
    }

    for _, item := range items {
        jobs <- item
    }
    close(jobs)
    wg.Wait()
    close(results)

    out := make([]R, 0, len(items))
    for r := range results {
        out = append(out, r)
    }
    return out
}$snip$
),
(
  'go-pg-best-run',
  'Upsert рекорда PostgreSQL через pgx',
  'go',
  'code',
  'hard',
  'long',
  16,
  'database/sql + ON CONFLICT DO UPDATE',
  $sum$Сохраняет только лучший результат пользователя на каждый язык с использованием параметризованных аргументов $1..$4 и QueryRowContext.$sum$,
  ARRAY['QueryRowContext', 'ON CONFLICT (user_id, language)', '.Scan()'],
  $snip$func SaveBestRun(ctx context.Context, db *sql.DB, userID, lang string, wpm, acc float64) (float64, error) {
    const query = `
        INSERT INTO typing_runs (user_id, language, wpm, accuracy)
        VALUES ($1, $2, $3, $4)
        ON CONFLICT (user_id, language) DO UPDATE SET
            wpm = EXCLUDED.wpm,
            accuracy = EXCLUDED.accuracy,
            created_at = NOW()
        WHERE EXCLUDED.wpm > typing_runs.wpm
        RETURNING wpm`

    var savedWpm float64
    err := db.QueryRowContext(ctx, query, userID, lang, wpm, acc).Scan(&savedWpm)
    if errors.Is(err, sql.ErrNoRows) {
        return wpm, nil
    }
    return savedWpm, err
}$snip$
),
(
  'go-rate-limiter-mw',
  'Middleware лимитера запросов в Go',
  'go',
  'code',
  'hard',
  'long',
  17,
  'HTTP Middleware + sync.Mutex',
  $sum$Ограничивает частоту запросов по IP-адресу в фиксированном минутном окне и возвращает HTTP 429 Too Many Requests.$sum$,
  ARRAY['http.StatusTooManyRequests', 'net.SplitHostPort', 'sync.Mutex'],
  $snip$type RateLimiter struct {
    mu     sync.Mutex
    counts map[string]int
    reset  time.Time
    limit  int
}

func (rl *RateLimiter) Middleware(next http.Handler) http.Handler {
    return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
        host, _, _ := net.SplitHostPort(r.RemoteAddr)
        rl.mu.Lock()
        if time.Now().After(rl.reset) {
            rl.counts = make(map[string]int)
            rl.reset = time.Now().Add(time.Minute)
        }
        rl.counts[host]++
        blocked := rl.counts[host] > rl.limit
        rl.mu.Unlock()

        if blocked {
            http.Error(w, "rate limit exceeded", http.StatusTooManyRequests)
            return
        }
        next.ServeHTTP(w, r)
    })
}$snip$
),
(
  'go-graceful-shutdown',
  'Graceful Shutdown HTTP-сервера Go',
  'go',
  'code',
  'hard',
  'long',
  18,
  'signal.NotifyContext и srv.Shutdown',
  $sum$Перехватывает SIGINT/SIGTERM, прекращает приём новых подключений и даёт активным запросам 10 секунд на безопасное завершение.$sum$,
  ARRAY['signal.NotifyContext', 'http.Server', 'srv.Shutdown(shutdownCtx)', 'ErrServerClosed'],
  $snip$func ServeGracefully(addr string, handler http.Handler) error {
    ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
    defer stop()

    srv := &http.Server{Addr: addr, Handler: handler, ReadHeaderTimeout: 5 * time.Second}
    go func() {
        if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
            log.Fatalf("server failed: %v", err)
        }
    }()

    <-ctx.Done()
    shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
    defer cancel()
    return srv.Shutdown(shutdownCtx)
}$snip$
),
(
  'go-retry-client',
  'Надёжный JSON-клиент с Retry и Backoff',
  'go',
  'code',
  'expert',
  'long',
  19,
  'Внешние интеграции и HTTP Retry',
  $sum$Отправляет JSON POST-запрос с Bearer-токеном и повторяет вызов при 5xx с экспоненциальной задержкой, уважая отмену context.$sum$,
  ARRAY['bytes.NewReader', 'http.Client{Timeout}', 'select ctx.Done() vs time.After', 'json.Unmarshal'],
  $snip$type ApiClient struct {
    http  *http.Client
    token string
}

func (c *ApiClient) PostJSON(ctx context.Context, url string, body any, out any) error {
    raw, err := json.Marshal(body)
    if err != nil {
        return err
    }
    for attempt := 0; attempt < 3; attempt++ {
        req, err := http.NewRequestWithContext(ctx, http.MethodPost, url, bytes.NewReader(raw))
        if err != nil {
            return err
        }
        req.Header.Set("Content-Type", "application/json")
        req.Header.Set("Authorization", "Bearer "+c.token)

        resp, err := c.http.Do(req)
        if err == nil && resp.StatusCode < 500 {
            defer resp.Body.Close()
            if resp.StatusCode >= 400 {
                return fmt.Errorf("client error: %d", resp.StatusCode)
            }
            return json.NewDecoder(resp.Body).Decode(out)
        }
        if resp != nil {
            resp.Body.Close()
        }
        select {
        case <-ctx.Done():
            return ctx.Err()
        case <-time.After(time.Duration(250*(1<<attempt)) * time.Millisecond):
        }
    }
    return errors.New("api unreachable after retries")
}$snip$
),
(
  'go-errgroup-fanout',
  'Параллельный Fan-Out с errgroup',
  'go',
  'code',
  'expert',
  'long',
  20,
  'golang.org/x/sync/errgroup',
  $sum$Загружает профиль, рекорды и уведомления параллельно; если хотя бы один запрос падает, errgroup немедленно отменяет остальные через общий контекст.$sum$,
  ARRAY['errgroup.WithContext', 'g.Go(func() error)', 'g.Wait()', 'fan-out aggregation'],
  $snip$type DashboardData struct {
    Profile     UserProfile
    Records     []TypingRun
    Leaderboard []LeaderEntry
}

func LoadDashboard(ctx context.Context, svc *Service, userID string) (DashboardData, error) {
    var out DashboardData
    g, gCtx := errgroup.WithContext(ctx)

    g.Go(func() error {
        p, err := svc.GetProfile(gCtx, userID)
        out.Profile = p
        return err
    })
    g.Go(func() error {
        r, err := svc.GetRecords(gCtx, userID)
        out.Records = r
        return err
    })
    g.Go(func() error {
        lb, err := svc.GetLeaderboard(gCtx)
        out.Leaderboard = lb
        return err
    })

    if err := g.Wait(); err != nil {
        return DashboardData{}, fmt.Errorf("load dashboard: %w", err)
    }
    return out, nil
}$snip$
),
(
  'java-string-slug',
  'Нормализация строки в Slug (Java)',
  'java',
  'code',
  'easy',
  'short',
  7,
  'String API и регулярные выражения',
  $sum$Приводит заголовок к нижнему регистру, заменяет небуквенные символы на дефисы и обрезает крайние разделители.$sum$,
  ARRAY['Locale.ROOT', 'replaceAll()', 'toLowerCase()'],
  $snip$public static String toSlug(String title) {
    String clean = title.trim().toLowerCase(Locale.ROOT)
        .replaceAll("[^a-z0-9]+", "-")
        .replaceAll("^-|-$", "");
    return clean;
}$snip$
),
(
  'java-map-grouping',
  'Группировка Stream Collectors.groupingBy',
  'java',
  'code',
  'easy',
  'short',
  8,
  'Collectors.groupingBy',
  $sum$Группирует список сниппетов по языку программирования одной строкой Stream API.$sum$,
  ARRAY['Collectors.groupingBy', 'Map<String, List<Snippet>>', 'method reference'],
  $snip$public Map<String, List<Snippet>> groupByLanguage(List<Snippet> items) {
    return items.stream()
        .collect(Collectors.groupingBy(Snippet::language));
}$snip$
),
(
  'java-require-non-blank',
  'Проверка входной строки Objects.requireNonNull',
  'java',
  'code',
  'easy',
  'medium',
  9,
  'Защитное программирование',
  $sum$Гарантирует, что обязательный параметр не равен null и не состоит из пробелов, выбрасывая понятное исключение.$sum$,
  ARRAY['Objects.requireNonNull', 'isBlank()', 'trim()'],
  $snip$public static String requireText(String value, String field) {
    Objects.requireNonNull(value, field + " must not be null");
    String trimmed = value.trim();
    if (trimmed.isEmpty()) {
        throw new IllegalArgumentException(field + " must not be blank");
    }
    return trimmed;
}$snip$
),
(
  'java-sealed-result',
  'Sealed Interface и Pattern Matching (Java 21)',
  'java',
  'code',
  'easy',
  'medium',
  10,
  'sealed interface + switch',
  $sum$Моделирует результат операции как sealed-иерархию Success/Failure и разбирает её в исчерпывающем switch.$sum$,
  ARRAY['sealed interface', 'permits', 'switch pattern matching'],
  $snip$public sealed interface Outcome permits Outcome.Ok, Outcome.Err {
    record Ok(double wpm) implements Outcome {}
    record Err(String message) implements Outcome {}
}

public static String formatOutcome(Outcome res) {
    return switch (res) {
        case Outcome.Ok(var wpm) -> "Saved: " + Math.round(wpm) + " WPM";
        case Outcome.Err(var msg) -> "Error: " + msg;
    };
}$snip$
),
(
  'java-concurrent-cache',
  'Потокобезопасный кэш ConcurrentHashMap',
  'java',
  'code',
  'medium',
  'medium',
  11,
  'ConcurrentHashMap.computeIfAbsent',
  $sum$Атомарно вычисляет и кэширует значение по ключу без ручных synchronized-блоков.$sum$,
  ARRAY['ConcurrentHashMap', 'computeIfAbsent', 'Function<String, T>'],
  $snip$public final class MemoryCache<T> {
    private final Map<String, T> map = new ConcurrentHashMap<>();

    public T getOrLoad(String key, Function<String, T> loader) {
        return map.computeIfAbsent(key, loader);
    }

    public void invalidate(String key) {
        map.remove(key);
    }
}$snip$
),
(
  'java-jdbc-prepared',
  'Безопасный JDBC-запрос с try-with-resources',
  'java',
  'code',
  'medium',
  'long',
  12,
  'JDBC PreparedStatement и автозакрытие',
  $sum$Выполняет параметризованный SQL-запрос с автоматическим закрытием Connection, PreparedStatement и ResultSet.$sum$,
  ARRAY['try-with-resources', 'PreparedStatement', 'setString()', 'ResultSet'],
  $snip$public Optional<Double> findBestWpm(DataSource ds, String userId, String lang) throws SQLException {
    String sql = "SELECT wpm FROM typing_runs WHERE user_id = ?::uuid AND language = ?";
    try (Connection conn = ds.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setString(1, userId);
        ps.setString(2, lang);
        try (ResultSet rs = ps.executeQuery()) {
            return rs.next() ? Optional.of(rs.getDouble("wpm")) : Optional.empty();
        }
    }
}$snip$
),
(
  'java-spring-service-tx',
  'Сервисный слой @Service и @Transactional',
  'java',
  'code',
  'medium',
  'long',
  13,
  'Spring Transactional Upsert',
  $sum$Обновляет персональный рекорд пользователя только если новая скорость превышает сохранённую, выполняя операцию в транзакции.$sum$,
  ARRAY['@Service', '@Transactional', 'record RunOutcome', 'repository'],
  $snip$@Service
public class RunService {
    private final RunRepository repo;

    public RunService(RunRepository repo) {
        this.repo = repo;
    }

    @Transactional
    public boolean saveIfRecord(UUID userId, String lang, double wpm, double acc) {
        var current = repo.findByUserIdAndLanguage(userId, lang);
        if (current.isPresent() && current.get().getWpm() >= wpm) {
            return false;
        }
        repo.upsertRecord(userId, lang, wpm, acc);
        return true;
    }
}$snip$
),
(
  'java-bean-validation',
  'DTO с аннотациями Jakarta Validation',
  'java',
  'code',
  'medium',
  'medium',
  14,
  '@NotBlank, @DecimalMin/@DecimalMax',
  $sum$Декларативно задаёт ограничения для входящего JSON-запроса, чтобы Spring автоматически возвращал 400 при нарушении правил.$sum$,
  ARRAY['@NotBlank', '@Size', '@DecimalMin', '@DecimalMax'],
  $snip$public record SubmitRunDto(
    @NotBlank @Size(max = 24) String language,
    @NotBlank String mode,
    @Min(1000) @Max(1800000) int durationMs,
    @Min(5) int charsCorrect,
    @Min(0) int charsIncorrect
) {}$snip$
),
(
  'java-spring-filter',
  'OncePerRequestFilter для Bearer-токена',
  'java',
  'code',
  'hard',
  'long',
  15,
  'Spring Security FilterChain',
  $sum$Фильтр извлекает JWT из заголовка Authorization, проверяет его через JwtService и помещает пользователя в SecurityContextHolder.$sum$,
  ARRAY['OncePerRequestFilter', 'SecurityContextHolder', 'filterChain.doFilter'],
  $snip$public class JwtAuthFilter extends OncePerRequestFilter {
    private final JwtService jwtService;

    public JwtAuthFilter(JwtService jwtService) {
        this.jwtService = jwtService;
    }

    @Override
    protected void doFilterInternal(
        HttpServletRequest req,
        HttpServletResponse res,
        FilterChain chain
    ) throws ServletException, IOException {
        String header = req.getHeader("Authorization");
        if (header != null && header.startsWith("Bearer ")) {
            String token = header.substring(7).trim();
            jwtService.parse(token).ifPresent(auth ->
                SecurityContextHolder.getContext().setAuthentication(auth)
            );
        }
        chain.doFilter(req, res);
    }
}$snip$
),
(
  'java-spring-leaderboard',
  'REST-контроллер таблицы лидеров',
  'java',
  'code',
  'hard',
  'long',
  16,
  '@GetMapping + @RequestParam + CacheControl',
  $sum$Принимает фильтры языка и режима, ограничивает размер выборки и возвращает JSON с коротким заголовком Cache-Control.$sum$,
  ARRAY['@GetMapping', '@RequestParam(defaultValue)', 'CacheControl.maxAge', 'ResponseEntity'],
  $snip$@RestController
@RequestMapping("/api/leaderboard")
public class LeaderboardController {
    private final LeaderboardService service;

    public LeaderboardController(LeaderboardService service) {
        this.service = service;
    }

    @GetMapping
    public ResponseEntity<List<LeaderEntry>> top(
        @RequestParam(defaultValue = "all") String language,
        @RequestParam(defaultValue = "all") String mode,
        @RequestParam(defaultValue = "25") @Min(1) @Max(50) int limit
    ) {
        List<LeaderEntry> entries = service.findTop(language, mode, limit);
        return ResponseEntity.ok()
            .cacheControl(CacheControl.maxAge(Duration.ofSeconds(15)))
            .body(entries);
    }
}$snip$
),
(
  'java-virtual-threads',
  'Пакетная загрузка на Virtual Threads (Java 21)',
  'java',
  'code',
  'hard',
  'long',
  17,
  'Executors.newVirtualThreadPerTaskExecutor',
  $sum$Запускает сотни лёгких виртуальных потоков в одном try-with-resources пуле, дожидаясь всех результатов без блокировки ОС-потоков.$sum$,
  ARRAY['newVirtualThreadPerTaskExecutor()', 'Future<T>', 'CompletableFuture'],
  $snip$public List<String> fetchAllParallel(List<String> urls) {
    try (var executor = Executors.newVirtualThreadPerTaskExecutor()) {
        List<Future<String>> futures = urls.stream()
            .map(url -> executor.submit(() -> fetchBody(url)))
            .toList();

        List<String> results = new ArrayList<>(futures.size());
        for (Future<String> f : futures) {
            results.add(f.get());
        }
        return results;
    } catch (Exception ex) {
        throw new IllegalStateException("Batch fetch failed", ex);
    }
}$snip$
),
(
  'java-hmac-verifier',
  'Проверка HMAC-SHA256 подписи на Java',
  'java',
  'code',
  'hard',
  'long',
  18,
  'javax.crypto.Mac + MessageDigest.isEqual',
  $sum$Вычисляет HMAC-SHA256 от сырого тела вебхука и сравнивает байты через MessageDigest.isEqual для защиты от timing-атак.$sum$,
  ARRAY['Mac.getInstance("HmacSHA256")', 'SecretKeySpec', 'MessageDigest.isEqual'],
  $snip$public static boolean verifyHmac(byte[] body, String secret, String sigHex) {
    try {
        Mac mac = Mac.getInstance("HmacSHA256");
        SecretKeySpec key = new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256");
        mac.init(key);
        byte[] digest = mac.doFinal(body);
        byte[] expectedHex = HexFormat.of().formatHex(digest).getBytes(StandardCharsets.UTF_8);
        byte[] provided = sigHex.getBytes(StandardCharsets.UTF_8);
        return MessageDigest.isEqual(expectedHex, provided);
    } catch (GeneralSecurityException e) {
        return false;
    }
}$snip$
),
(
  'java-retry-httpclient',
  'Resilient REST-клиент с Retry на Java',
  'java',
  'code',
  'expert',
  'long',
  19,
  'HttpClient + Retry Policy + Timeout',
  $sum$Выполняет POST JSON-запрос с Bearer-заголовком, автоматически повторяет при 5xx/сетевой ошибке с растущей паузой и парсит успешный ответ.$sum$,
  ARRAY['HttpRequest.BodyPublishers', 'statusCode() >= 500', 'Thread.sleep backoff'],
  $snip$public String postWithRetry(String url, String jsonBody, String token) throws IOException, InterruptedException {
    HttpRequest request = HttpRequest.newBuilder()
        .uri(URI.create(url))
        .timeout(Duration.ofSeconds(5))
        .header("Content-Type", "application/json")
        .header("Authorization", "Bearer " + token)
        .POST(HttpRequest.BodyPublishers.ofString(jsonBody))
        .build();

    IOException lastError = null;
    for (int attempt = 1; attempt <= 3; attempt++) {
        try {
            HttpResponse<String> res = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (res.statusCode() >= 200 && res.statusCode() < 300) {
                return res.body();
            }
            if (res.statusCode() < 500) {
                throw new IllegalStateException("Client rejected request: " + res.statusCode());
            }
        } catch (IOException ex) {
            lastError = ex;
        }
        if (attempt < 3) {
            Thread.sleep(250L * attempt);
        }
    }
    throw lastError != null ? lastError : new IOException("Upstream API failed");
}$snip$
),
(
  'java-spring-rate-limit',
  'Token Bucket Rate Limiter Interceptor',
  'java',
  'code',
  'expert',
  'long',
  20,
  'HandlerInterceptor + ConcurrentHashMap',
  $sum$Перехватывает входящие HTTP-запросы в Spring MVC, проверяет лимит для каждого IP и возвращает 429 с заголовком Retry-After.$sum$,
  ARRAY['HandlerInterceptor', 'ConcurrentHashMap.compute', 'SC_TOO_MANY_REQUESTS 429'],
  $snip$public class RateLimitInterceptor implements HandlerInterceptor {
    private static final int LIMIT_PER_MIN = 60;
    private final ConcurrentHashMap<String, Window> windows = new ConcurrentHashMap<>();

    private record Window(long minuteEpoch, AtomicInteger count) {}

    @Override
    public boolean preHandle(HttpServletRequest req, HttpServletResponse res, Object handler) throws IOException {
        String ip = req.getRemoteAddr();
        long currentMinute = Instant.now().getEpochSecond() / 60;
        Window win = windows.compute(ip, (k, prev) ->
            prev == null || prev.minuteEpoch() != currentMinute
                ? new Window(currentMinute, new AtomicInteger(1))
                : new Window(currentMinute, prev.count())
        );

        if (win.count().incrementAndGet() > LIMIT_PER_MIN) {
            res.setStatus(429);
            res.setHeader("Retry-After", "60");
            res.getWriter().write("{\"error\":\"Too many requests\"}");
            return false;
        }
        return true;
    }
}$snip$
),
(
  'cs-span-slug',
  'Очистка и Slug-форматирование в C#',
  'csharp',
  'code',
  'easy',
  'short',
  7,
  'Regex и строковые методы .NET',
  $sum$Превращает произвольный заголовок в безопасный URL-slug с помощью Regex.Replace и ToLowerInvariant.$sum$,
  ARRAY['ToLowerInvariant()', 'Regex.Replace', '.Trim("-")'],
  $snip$public static string ToSlug(string title)
{
    var lower = title.Trim().ToLowerInvariant();
    return Regex.Replace(lower, @"[^a-z0-9]+", "-").Trim('-');
}$snip$
),
(
  'cs-null-coalescing',
  'Null-coalescing и Guard Clauses',
  'csharp',
  'code',
  'easy',
  'short',
  8,
  'ArgumentException.ThrowIfNullOrWhiteSpace',
  $sum$Современный .NET 8 guard-метод проверяет строку одной строкой, сокращая шаблонный код валидации.$sum$,
  ARRAY['ThrowIfNullOrWhiteSpace', 'ArgumentOutOfRangeException', '??='],
  $snip$public static string NormalizeHandle(string? raw)
{
    ArgumentException.ThrowIfNullOrWhiteSpace(raw);
    return raw.Trim().ToLowerInvariant();
}$snip$
),
(
  'cs-group-by-linq',
  'Группировка и статистика в LINQ',
  'csharp',
  'code',
  'easy',
  'short',
  9,
  'LINQ GroupBy и проекция',
  $sum$Группирует попытки по языку и вычисляет максимальный WPM для каждого языка в одну LINQ-цепочку.$sum$,
  ARRAY['.GroupBy()', '.Max(x => x.Wpm)', '.ToDictionary()'],
  $snip$public static Dictionary<string, double> BestByLanguage(IEnumerable<ScoreCard> runs) =>
    runs.GroupBy(r => r.Language)
        .ToDictionary(g => g.Key, g => g.Max(x => x.Wpm));$snip$
),
(
  'cs-options-pattern',
  'Конфигурация через IOptions<T>',
  'csharp',
  'code',
  'easy',
  'short',
  10,
  'Strongly-Typed Settings в .NET',
  $sum$Описывает строго типизированный класс настроек JWT и базы данных с проверкой DataAnnotations.$sum$,
  ARRAY['sealed class', 'required string', 'IOptions<JwtOptions>'],
  $snip$public sealed class JwtOptions
{
    public const string SectionName = "Jwt";
    public required string Secret { get; init; }
    public int ExpiryDays { get; init; } = 7;
}$snip$
),
(
  'cs-channel-queue',
  'Фоновая очередь на System.Threading.Channels',
  'csharp',
  'code',
  'medium',
  'short',
  11,
  'Channel<T> + BackgroundService',
  $sum$Асинхронно читает события из ограниченного Channel<T> с использованием await foreach — стандарт для фоновых воркеров в .NET.$sum$,
  ARRAY['ChannelReader<T>', 'ReadAllAsync(ct)', 'await foreach'],
  $snip$public async Task ProcessQueueAsync(ChannelReader<RunEvent> reader, CancellationToken ct)
{
    await foreach (var item in reader.ReadAllAsync(ct))
    {
        await _analytics.TrackAsync(item, ct);
    }
}$snip$
),
(
  'cs-ef-upsert-record',
  'Сохранение лучшего рекорда на язык (C#)',
  'csharp',
  'code',
  'medium',
  'long',
  12,
  'Перезапись единственного рекорда',
  $sum$Ищет существующий рекорд пользователя по языку; если новый результат выше, обновляет текущую запись вместо создания новой строки.$sum$,
  ARRAY['FirstOrDefaultAsync', 'SaveChangesAsync', 'replace if better'],
  $snip$public async Task<bool> SaveBestAsync(Guid userId, string lang, double wpm, double acc, CancellationToken ct)
{
    var existing = await _db.TypingRuns
        .FirstOrDefaultAsync(r => r.UserId == userId && r.Language == lang, ct);

    if (existing is not null && existing.Wpm >= wpm)
        return false;

    if (existing is null)
        _db.TypingRuns.Add(new TypingRunEntity(userId, lang, wpm, acc));
    else
        existing.UpdateScore(wpm, acc);

    await _db.SaveChangesAsync(ct);
    return true;
}$snip$
),
(
  'cs-exception-handler',
  'Глобальный IExceptionHandler (.NET 8)',
  'csharp',
  'code',
  'medium',
  'long',
  13,
  'ProblemDetails и обработка исключений',
  $sum$Преобразует необработанные исключения в единый RFC-совместимый JSON ProblemDetails без утечки stack trace.$sum$,
  ARRAY['IExceptionHandler', 'ProblemDetails', 'ValueTask<bool>'],
  $snip$public sealed class ApiExceptionHandler : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(HttpContext ctx, Exception ex, CancellationToken ct)
    {
        ctx.Response.StatusCode = ex is ArgumentException ? 400 : 500;
        await ctx.Response.WriteAsJsonAsync(new ProblemDetails
        {
            Status = ctx.Response.StatusCode,
            Title = ex is ArgumentException ? "Validation error" : "Internal error",
        }, ct);
        return true;
    }
}$snip$
),
(
  'cs-hmac-timing-safe',
  'Проверка подписи Webhook через FixedTimeEquals',
  'csharp',
  'code',
  'medium',
  'long',
  14,
  'CryptographicOperations.FixedTimeEquals',
  $sum$Вычисляет HMACSHA256 от тела запроса и сравнивает хэши за константное время.$sum$,
  ARRAY['HMACSHA256.HashData', 'FixedTimeEquals', 'Encoding.UTF8'],
  $snip$public static bool VerifyWebhook(ReadOnlySpan<byte> body, string secret, string hexSig)
{
    var key = Encoding.UTF8.GetBytes(secret);
    var hash = HMACSHA256.HashData(key, body);
    var expected = Encoding.UTF8.GetBytes(Convert.ToHexString(hash).ToLowerInvariant());
    var actual = Encoding.UTF8.GetBytes(hexSig.Trim().ToLowerInvariant());
    return expected.Length == actual.Length && CryptographicOperations.FixedTimeEquals(expected, actual);
}$snip$
),
(
  'cs-minimal-endpoint-filter',
  'EndpointFilter валидации для Minimal API',
  'csharp',
  'code',
  'hard',
  'long',
  15,
  'IEndpointFilter и перехват аргументов',
  $sum$Перехватывает DTO перед выполнением Minimal API маршрута, проверяет диапазоны WPM и точности и возвращает 422 при аномалиях.$sum$,
  ARRAY['IEndpointFilter', 'EndpointFilterInvocationContext', 'Results.UnprocessableEntity'],
  $snip$public sealed class RunSanityFilter : IEndpointFilter
{
    public async ValueTask<object?> InvokeAsync(
        EndpointFilterInvocationContext ctx,
        EndpointFilterDelegate next)
    {
        var dto = ctx.Arguments.OfType<RunDto>().FirstOrDefault();
        if (dto is null)
            return Results.BadRequest(new { error = "Missing payload" });

        if (dto.Wpm > 320 || dto.Accuracy is < 0 or > 100)
            return Results.UnprocessableEntity(new { error = "Implausible typing metrics" });

        return await next(ctx);
    }
}$snip$
),
(
  'cs-dapper-npgsql',
  'Запрос лидерборда PostgreSQL через Dapper',
  'csharp',
  'code',
  'hard',
  'long',
  16,
  'Dapper + Npgsql + DISTINCT ON',
  $sum$Использует быстрый микро-ORM Dapper для выполнения параметризованного SQL-запроса PostgreSQL с окном DISTINCT ON.$sum$,
  ARRAY['NpgsqlConnection', 'QueryAsync<LeaderRow>', 'CommandDefinition', 'DISTINCT ON'],
  $snip$public async Task<IReadOnlyList<LeaderRow>> GetLeaderboardAsync(
    string language,
    int limit,
    CancellationToken ct)
{
    const string sql = """
        SELECT DISTINCT ON (r.user_id)
          u.username, r.language, r.mode, r.wpm, r.accuracy, r.created_at AS CreatedAt
        FROM typing_runs r
        JOIN users u ON u.id = r.user_id
        WHERE (@lang = 'all' OR r.language = @lang)
        ORDER BY r.user_id, r.wpm DESC, r.accuracy DESC
        LIMIT @limit
        """;

    await using var conn = new NpgsqlConnection(_connString);
    var rows = await conn.QueryAsync<LeaderRow>(
        new CommandDefinition(sql, new { lang = language, limit }, cancellationToken: ct));
    return rows.ToList();
}$snip$
),
(
  'cs-periodic-worker',
  'Фоновый воркер на PeriodicTimer',
  'csharp',
  'code',
  'hard',
  'long',
  17,
  'BackgroundService + PeriodicTimer',
  $sum$Современный паттерн фоновых задач в .NET: не смещает интервалы, корректно завершается по CancellationToken и логирует сбои.$sum$,
  ARRAY['BackgroundService', 'PeriodicTimer', 'WaitForNextTickAsync(ct)'],
  $snip$public sealed class CacheWarmupWorker : BackgroundService
{
    private readonly IServiceScopeFactory _scopes;
    private readonly ILogger<CacheWarmupWorker> _log;

    public CacheWarmupWorker(IServiceScopeFactory scopes, ILogger<CacheWarmupWorker> log)
    {
        _scopes = scopes;
        _log = log;
    }

    protected override async Task ExecuteAsync(CancellationToken ct)
    {
        using var timer = new PeriodicTimer(TimeSpan.FromMinutes(5));
        while (await timer.WaitForNextTickAsync(ct))
        {
            try
            {
                using var scope = _scopes.CreateScope();
                var cache = scope.ServiceProvider.GetRequiredService<ILeaderboardCache>();
                await cache.RefreshAsync(ct);
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                _log.LogWarning(ex, "Warmup tick failed");
            }
        }
    }
}$snip$
),
(
  'cs-typed-httpclient-polly',
  'Отказоустойчивый HttpClient с Retry в C#',
  'csharp',
  'code',
  'hard',
  'long',
  18,
  'Typed HttpClient и Retry-цикл',
  $sum$Выполняет внешний POST-запрос, повторяя его только при сетевых сбоях и HTTP 5xx, а на 4xx сразу выбрасывает исключение.$sum$,
  ARRAY['PostAsJsonAsync', 'HttpStatusCode', 'Task.Delay backoff', 'CancellationToken'],
  $snip$public async Task<TOut?> PostWithRetryAsync<TIn, TOut>(
    string url,
    TIn payload,
    CancellationToken ct)
{
    for (int attempt = 1; attempt <= 3; attempt++)
    {
        try
        {
            using var res = await _http.PostAsJsonAsync(url, payload, ct);
            if (res.IsSuccessStatusCode)
                return await res.Content.ReadFromJsonAsync<TOut>(cancellationToken: ct);

            if ((int)res.StatusCode < 500)
                throw new HttpRequestException($"Client error: {res.StatusCode}", null, res.StatusCode);
        }
        catch (HttpRequestException) when (attempt < 3)
        {
            await Task.Delay(TimeSpan.FromMilliseconds(250 * attempt), ct);
        }
    }
    throw new TimeoutException("External service failed after 3 attempts");
}$snip$
),
(
  'cs-rate-limiter-di',
  'Настройка FixedWindow Rate Limiter (.NET)',
  'csharp',
  'code',
  'expert',
  'long',
  19,
  'ASP.NET Core RateLimiting Middleware',
  $sum$Конфигурирует встроенный лимитер запросов на основе IP-адреса, возвращает статус 429 и отделяет строгий лимит для /api/auth.$sum$,
  ARRAY['AddRateLimiter', 'FixedWindowLimiter', 'Partition.GetFixedWindowLimiter', 'RejectionStatusCode = 429'],
  $snip$builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    options.AddPolicy("api-per-ip", httpContext =>
    {
        var ip = httpContext.Connection.RemoteIpAddress?.ToString() ?? "unknown";
        return RateLimitPartition.GetFixedWindowLimiter(
            partitionKey: ip,
            factory: _ => new FixedWindowRateLimiterOptions
            {
                PermitLimit = 60,
                Window = TimeSpan.FromMinutes(1),
                QueueLimit = 0,
            });
    });
});$snip$
),
(
  'cs-redis-lock-service',
  'Распределённая блокировка Redis в C#',
  'csharp',
  'code',
  'expert',
  'long',
  20,
  'StackExchange.Redis + Lua Unlock',
  $sum$Захватывает распределённую блокировку через StringSetAsync(..., When.NotExists) и безопасно снимает её Lua-скриптом по уникальному token.$sum$,
  ARRAY['IDatabase.StringSetAsync', 'When.NotExists', 'ScriptEvaluateAsync', 'IAsyncDisposable'],
  $snip$public sealed class RedisDistributedLock
{
    private const string UnlockLua =
        "if redis.call('GET', KEYS[1]) == ARGV[1] then return redis.call('DEL', KEYS[1]) else return 0 end";

    private readonly IDatabase _db;

    public RedisDistributedLock(IDatabase db) => _db = db;

    public async Task<string?> TryAcquireAsync(string key, TimeSpan ttl)
    {
        var token = Guid.NewGuid().ToString("N");
        bool acquired = await _db.StringSetAsync(key, token, ttl, When.NotExists);
        return acquired ? token : null;
    }

    public Task ReleaseAsync(string key, string token) =>
        _db.ScriptEvaluateAsync(UnlockLua, new RedisKey[] { key }, new RedisValue[] { token });
}$snip$
),
(
  'rust-enum-match',
  'Enum GameMode и match в Rust',
  'rust',
  'code',
  'easy',
  'medium',
  7,
  'Enum + FromStr / Display',
  $sum$Определяет строгий enum режимов игры и сопоставляет строковый ключ из JSON с помощью компиляторного match.$sum$,
  ARRAY['#[derive(Clone, Copy)]', 'match input', 'Option<GameMode>'],
  $snip$#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum GameMode {
    Standard,
    Blind,
    SuddenDeath,
}

impl GameMode {
    pub fn from_str(s: &str) -> Option<Self> {
        match s {
            "standard" => Some(Self::Standard),
            "blind" => Some(Self::Blind),
            "sudden_death" => Some(Self::SuddenDeath),
            _ => None,
        }
    }
}$snip$
),
(
  'rust-slice-dedup',
  'Уникальные теги через HashSet',
  'rust',
  'code',
  'easy',
  'medium',
  8,
  'HashSet<&str> и ссылки без лишних копий',
  $sum$Фильтрует дубликаты тегов с помощью HashSet, сохраняя исходный порядок элементов.$sum$,
  ARRAY['std::collections::HashSet', 'seen.insert()', 'Vec<String>'],
  $snip$use std::collections::HashSet;

pub fn unique_tags(tags: &[&str]) -> Vec<String> {
    let mut seen = HashSet::new();
    tags.iter()
        .map(|s| s.trim().to_lowercase())
        .filter(|s| !s.is_empty() && seen.insert(s.clone()))
        .collect()
}$snip$
),
(
  'rust-wpm-calc',
  'Расчёт WPM и точности в Rust',
  'rust',
  'code',
  'easy',
  'medium',
  9,
  'Арифметика f64 и max(1)',
  $sum$Безопасно вычисляет чистый WPM и процент точности, избегая деления на ноль через .max(1).$sum$,
  ARRAY['.max(1)', 'as f64', '(f64, f64) tuple'],
  $snip$pub fn compute_metrics(correct: u32, incorrect: u32, duration_ms: u64) -> (f64, f64) {
    let minutes = (duration_ms.max(1000) as f64) / 60_000.0;
    let total = (correct + incorrect).max(1) as f64;
    let wpm = (correct as f64 / 5.0) / minutes;
    let accuracy = (correct as f64 / total) * 100.0;
    (wpm, accuracy)
}$snip$
),
(
  'rust-clamp-generic',
  'Generic-функция с трейт-ограничением Ord',
  'rust',
  'code',
  'easy',
  'short',
  10,
  'Generics и Trait Bounds',
  $sum$Работает с любым упорядоченным типом (T: Ord), возвращая лучший из двух результатов без копирования при передаче по значению.$sum$,
  ARRAY['<T: PartialOrd>', 'if a >= b', 'trait bounds'],
  $snip$pub fn pick_higher<T: PartialOrd>(current: T, candidate: T) -> T {
    if candidate >= current { candidate } else { current }
}$snip$
),
(
  'rust-thiserror-enum',
  'Типизированные ошибки API через thiserror',
  'rust',
  'code',
  'medium',
  'medium',
  11,
  'Декларативные ошибки в Rust',
  $sum$Описывает перечень ошибок сервиса с читаемыми сообщениями через макрос #[error(...)] и автоматической конвертацией #[from].$sum$,
  ARRAY['#[derive(thiserror::Error)]', '#[error("...")]', '#[from]'],
  $snip$#[derive(Debug, thiserror::Error)]
pub enum ApiError {
    #[error("authentication required")]
    Unauthorized,
    #[error("invalid payload: {0}")]
    Validation(String),
    #[error("database error: {0}")]
    Database(#[from] sqlx::Error),
}$snip$
),
(
  'rust-rwlock-cache',
  'Потокобезопасный кэш Arc<RwLock<HashMap>>',
  'rust',
  'code',
  'medium',
  'medium',
  12,
  'Shared State с RwLock',
  $sum$Разделяет кэш между асинхронными задачами с помощью Arc и tokio::sync::RwLock, позволяя множественные параллельные чтения.$sum$,
  ARRAY['Arc<RwLock<HashMap>>', '.read().await', '.write().await'],
  $snip$use std::collections::HashMap;
use std::sync::Arc;
use tokio::sync::RwLock;

#[derive(Clone, Default)]
pub struct SharedCache {
    inner: Arc<RwLock<HashMap<String, String>>>,
}

impl SharedCache {
    pub async fn get(&self, key: &str) -> Option<String> {
        self.inner.read().await.get(key).cloned()
    }

    pub async fn set(&self, key: String, val: String) {
        self.inner.write().await.insert(key, val);
    }
}$snip$
),
(
  'rust-sqlx-upsert',
  'Асинхронный Upsert рекорда через sqlx',
  'rust',
  'code',
  'medium',
  'long',
  13,
  'sqlx::query_scalar + PostgreSQL',
  $sum$Выполняет параметризованный PostgreSQL-запрос на сохранение лучшего WPM на язык с защитой WHERE EXCLUDED.wpm > typing_runs.wpm.$sum$,
  ARRAY['sqlx::PgPool', 'ON CONFLICT (user_id, language)', '.fetch_optional(&pool).await?'],
  $snip$pub async fn upsert_best_wpm(
    pool: &sqlx::PgPool,
    user_id: uuid::Uuid,
    lang: &str,
    wpm: f64,
    acc: f64,
) -> Result<Option<f64>, sqlx::Error> {
    sqlx::query_scalar::<_, f64>(
        "INSERT INTO typing_runs (user_id, language, wpm, accuracy)
         VALUES ($1, $2, $3, $4)
         ON CONFLICT (user_id, language) DO UPDATE SET
           wpm = EXCLUDED.wpm, accuracy = EXCLUDED.accuracy, created_at = NOW()
         WHERE EXCLUDED.wpm > typing_runs.wpm
         RETURNING wpm"
    )
    .bind(user_id).bind(lang).bind(wpm).bind(acc)
    .fetch_optional(pool)
    .await
}$snip$
),
(
  'rust-axum-state-route',
  'Axum Handler с State<AppState> и Query',
  'rust',
  'code',
  'medium',
  'long',
  14,
  'Axum Extractors (State + Query)',
  $sum$Извлекает общее состояние пула БД через State и параметры фильтрации через Query<Filter>, возвращая список сниппетов.$sum$,
  ARRAY['State(state)', 'Query(params)', 'Result<Json<T>, StatusCode>'],
  $snip$#[derive(serde::Deserialize)]
pub struct SnippetFilter {
    pub language: Option<String>,
}

pub async fn list_snippets(
    axum::extract::State(pool): axum::extract::State<sqlx::PgPool>,
    axum::extract::Query(filter): axum::extract::Query<SnippetFilter>,
) -> Result<axum::Json<Vec<String>>, axum::http::StatusCode> {
    let lang = filter.language.unwrap_or_else(|| "all".into());
    let rows = fetch_titles(&pool, &lang).await.map_err(|_| axum::http::StatusCode::INTERNAL_SERVER_ERROR)?;
    Ok(axum::Json(rows))
}$snip$
),
(
  'rust-hmac-verify',
  'Проверка HMAC-SHA256 подписи на Rust',
  'rust',
  'code',
  'hard',
  'medium',
  15,
  'hmac + sha2 + constant-time verify',
  $sum$Проверяет подпись входящего вебхука методом mac.verify_slice(), который внутри использует сравнение за константное время.$sum$,
  ARRAY['Hmac::<Sha256>::new_from_slice', 'mac.update(body)', 'verify_slice()'],
  $snip$use hmac::{Hmac, Mac};
use sha2::Sha256;

type HmacSha256 = Hmac<Sha256>;

pub fn verify_webhook_sig(secret: &[u8], body: &[u8], hex_sig: &str) -> bool {
    let Ok(sig_bytes) = hex::decode(hex_sig.trim()) else {
        return false;
    };
    let Ok(mut mac) = HmacSha256::new_from_slice(secret) else {
        return false;
    };
    mac.update(body);
    mac.verify_slice(&sig_bytes).is_ok()
}$snip$
),
(
  'rust-axum-middleware',
  'Auth Middleware на Axum (from_fn)',
  'rust',
  'code',
  'hard',
  'long',
  16,
  'axum::middleware::Next и Extensions',
  $sum$Проверяет Bearer-токен из заголовков, вставляет проверенный UserClaims в extensions запроса и передаёт управление дальше.$sum$,
  ARRAY['axum::middleware::Next', 'req.extensions_mut().insert()', 'StatusCode::UNAUTHORIZED'],
  $snip$use axum::{body::Body, http::{Request, StatusCode}, middleware::Next, response::Response};

pub async fn require_auth(
    mut req: Request<Body>,
    next: Next,
) -> Result<Response, StatusCode> {
    let auth = req
        .headers()
        .get(axum::http::header::AUTHORIZATION)
        .and_then(|v| v.to_str().ok())
        .and_then(|s| s.strip_prefix("Bearer "));

    let Some(token) = auth else {
        return Err(StatusCode::UNAUTHORIZED);
    };
    let claims = verify_jwt(token).ok_or(StatusCode::UNAUTHORIZED)?;
    req.extensions_mut().insert(claims);
    Ok(next.run(req).await)
}$snip$
),
(
  'rust-tokio-semaphore',
  'Ограниченный параллелизм с tokio::Semaphore',
  'rust',
  'code',
  'hard',
  'long',
  17,
  'JoinSet + Semaphore',
  $sum$Загружает список URL асинхронно, ограничивая число одновременных HTTP-соединений семафором и собирая результаты через JoinSet.$sum$,
  ARRAY['Arc<Semaphore>', 'acquire_owned().await', 'tokio::task::JoinSet'],
  $snip$use std::sync::Arc;
use tokio::sync::Semaphore;
use tokio::task::JoinSet;

pub async fn fetch_many(urls: Vec<String>, limit: usize) -> Vec<Result<String, String>> {
    let sem = Arc::new(Semaphore::new(limit));
    let mut set = JoinSet::new();

    for url in urls {
        let permit = sem.clone().acquire_owned().await.unwrap();
        set.spawn(async move {
            let _guard = permit;
            reqwest::get(&url)
                .await
                .map_err(|e| e.to_string())?
                .text()
                .await
                .map_err(|e| e.to_string())
        });
    }

    let mut out = Vec::new();
    while let Some(res) = set.join_next().await {
        if let Ok(item) = res { out.push(item); }
    }
    out
}$snip$
),
(
  'rust-sliding-limiter',
  'Потокобезопасный Rate Limiter на VecDeque',
  'rust',
  'code',
  'hard',
  'long',
  18,
  'Mutex<HashMap<String, VecDeque<Instant>>>',
  $sum$Очищает устаревшие временные метки из начала очереди VecDeque и отклоняет запрос, если за последнее окно достигнут лимит.$sum$,
  ARRAY['std::time::Instant', 'VecDeque::pop_front', 'Duration::from_secs'],
  $snip$use std::collections::{HashMap, VecDeque};
use std::sync::Mutex;
use std::time::{Duration, Instant};

pub struct RateLimiter {
    max: usize,
    window: Duration,
    buckets: Mutex<HashMap<String, VecDeque<Instant>>>,
}

impl RateLimiter {
    pub fn allow(&self, key: &str) -> bool {
        let now = Instant::now();
        let mut map = self.buckets.lock().unwrap();
        let q = map.entry(key.to_string()).or_default();
        while let Some(&front) = q.front() {
            if now.duration_since(front) >= self.window { q.pop_front(); } else { break; }
        }
        if q.len() >= self.max { return false; }
        q.push_back(now);
        true
    }
}$snip$
),
(
  'rust-retry-backoff',
  'Async Retry с экспоненциальным Backoff',
  'rust',
  'code',
  'expert',
  'long',
  19,
  'Устойчивый сетевой вызов в Tokio',
  $sum$Повторяет HTTP POST-вызов при временных 5xx сбоях с удвоением задержки через tokio::time::sleep и немедленно выходит на 4xx.$sum$,
  ARRAY['tokio::time::sleep', 'StatusCode::is_server_error', 'Exponential backoff'],
  $snip$use std::time::Duration;

pub async fn post_with_retry<T: serde::Serialize>(
    client: &reqwest::Client,
    url: &str,
    payload: &T,
) -> Result<String, String> {
    let mut last_err = String::from("unknown error");
    for attempt in 0..3u32 {
        match client.post(url).json(payload).send().await {
            Ok(res) if res.status().is_success() => {
                return res.text().await.map_err(|e| e.to_string());
            }
            Ok(res) if res.status().is_client_error() => {
                return Err(format!("client error: {}", res.status()));
            }
            Ok(res) => last_err = format!("server error: {}", res.status()),
            Err(err) => last_err = err.to_string(),
        }
        if attempt < 2 {
            tokio::time::sleep(Duration::from_millis(250 * 2u64.pow(attempt))).await;
        }
    }
    Err(last_err)
}$snip$
),
(
  'rust-graceful-axum',
  'Запуск и Graceful Shutdown сервера Axum',
  'rust',
  'code',
  'expert',
  'long',
  20,
  'TcpListener + with_graceful_shutdown',
  $sum$Поднимает Axum-сервер на TcpListener и корректно завершает текущие соединения по Ctrl+C или SIGTERM.$sum$,
  ARRAY['tokio::net::TcpListener', 'axum::serve', 'with_graceful_shutdown', 'tokio::signal::ctrl_c'],
  $snip$use axum::{routing::get, Router};
use tokio::net::TcpListener;

pub async fn start_server(addr: &str) -> Result<(), std::io::Error> {
    let app = Router::new()
        .route("/api/health", get(|| async { "ok" }));

    let listener = TcpListener::bind(addr).await?;
    println!("Listening on {}", addr);

    axum::serve(listener, app)
        .with_graceful_shutdown(async {
            let _ = tokio::signal::ctrl_c().await;
            println!("Shutting down gracefully...");
        })
        .await
}$snip$
)
ON CONFLICT (slug) DO UPDATE SET
  title = EXCLUDED.title,
  language = EXCLUDED.language,
  category = EXCLUDED.category,
  difficulty = EXCLUDED.difficulty,
  length_tier = EXCLUDED.length_tier,
  step_order = EXCLUDED.step_order,
  topic = EXCLUDED.topic,
  summary = EXCLUDED.summary,
  key_concepts = EXCLUDED.key_concepts,
  content = EXCLUDED.content;
