-- 012: Deep internals, patterns & production curriculum for Code tracks (128 lessons, steps 21..36)
INSERT INTO snippets (
  slug, title, language, category, difficulty, length_tier,
  module_name, step_order, topic, summary, key_concepts, content
) VALUES
(
  'py-dunder-protocol',
  'Магические методы __iter__, __len__ и __eq__',
  'python',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'Протокол данных Python (Data Model)',
  $sum$Показывает, как операторы len(), == и цикл for работают под капотом через dunder-методы __len__, __eq__ и __iter__.$sum$,
  ARRAY['__iter__', '__len__', '__eq__', 'NotImplemented'],
  $snip$class Playlist:
    def __init__(self, tracks: list[str]) -> None:
        self._tracks = list(tracks)

    def __len__(self) -> int:
        return len(self._tracks)

    def __iter__(self):
        return iter(self._tracks)

    def __eq__(self, other: object) -> bool:
        if not isinstance(other, Playlist):
            return NotImplemented
        return self._tracks == other._tracks$snip$
),
(
  'py-descriptor-protocol',
  'Дескрипторы атрибутов (__get__ / __set__)',
  'python',
  'code',
  'hard',
  'long',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'Механизм работы @property и ORM-полей',
  $sum$Дескриптор перехватывает чтение и запись атрибута на уровне класса. Именно на этом механизме построены @property, @classmethod и поля Django/SQLAlchemy.$sum$,
  ARRAY['__set_name__', '__get__', '__set__', 'getattr / setattr'],
  $snip$class BoundedFloat:
    def __init__(self, min_val: float, max_val: float) -> None:
        self.min_val = min_val
        self.max_val = max_val

    def __set_name__(self, owner, name: str) -> None:
        self.private_name = f"_{name}"

    def __get__(self, instance, owner=None) -> float:
        if instance is None:
            return 0.0
        return getattr(instance, self.private_name)

    def __set__(self, instance, value: float) -> None:
        if not (self.min_val <= value <= self.max_val):
            raise ValueError(f"{value} out of range [{self.min_val}, {self.max_val}]")
        setattr(instance, self.private_name, float(value))$snip$
),
(
  'py-slots-memory',
  'Экономия RAM через __slots__ и weakref',
  'python',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Устройство памяти объектов в CPython',
  $sum$Отключает создание словаря __dict__ у каждого экземпляра через __slots__, уменьшая потребление памяти при миллионах объектов, и хранит слабую ссылку для кэша.$sum$,
  ARRAY['__slots__', 'weakref.WeakValueDictionary', 'no __dict__'],
  $snip$import weakref

class TokenNode:
    __slots__ = ("char", "index", "__weakref__")

    def __init__(self, char: str, index: int) -> None:
        self.char = char
        self.index = index

_node_cache: weakref.WeakValueDictionary[int, TokenNode] = weakref.WeakValueDictionary()$snip$
),
(
  'py-protocol-typing',
  'Структурная типизация (typing.Protocol)',
  'python',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Утиная типизация с проверкой mypy/pyright',
  $sum$Protocol позволяет описывать интерфейсы без наследования: любой класс, имеющий метод save_run(), автоматически подходит под RunStorage.$sum$,
  ARRAY['typing.Protocol', 'runtime_checkable', 'structural subtyping'],
  $snip$from typing import Protocol, runtime_checkable

@runtime_checkable
class RunStorage(Protocol):
    async def save_run(self, user_id: str, wpm: float) -> bool: ...

async def record_attempt(storage: RunStorage, user_id: str, wpm: float) -> bool:
    return await storage.save_run(user_id, wpm)$snip$
),
(
  'py-init-subclass',
  'Авторегистрация плагинов через __init_subclass__',
  'python',
  'code',
  'hard',
  'long',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'Альтернатива метаклассам в Python',
  $sum$Хук __init_subclass__ вызывается автоматически при объявлении каждого дочернего класса и регистрирует обработчик в общем реестре без метаклассов.$sum$,
  ARRAY['__init_subclass__', 'cls.registry', 'plugin registry'],
  $snip$class Exporter:
    registry: dict[str, type["Exporter"]] = {}

    def __init_subclass__(cls, fmt: str, **kwargs) -> None:
        super().__init_subclass__(**kwargs)
        Exporter.registry[fmt] = cls

    def export(self, rows: list[dict]) -> str:
        raise NotImplementedError

class CsvExporter(Exporter, fmt="csv"):
    def export(self, rows: list[dict]) -> str:
        return "\n".join(",".join(map(str, r.values())) for r in rows)$snip$
),
(
  'py-contextvars-trace',
  'Контекст запроса в asyncio (contextvars)',
  'python',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'Изоляция request_id между корутинами',
  $sum$ContextVar работает как thread-local, но для корутин asyncio: каждая задача видит собственный request_id, не смешивая логи параллельных запросов.$sum$,
  ARRAY['contextvars.ContextVar', '.set() / .reset(token)', 'try / finally'],
  $snip$from contextvars import ContextVar

request_id_var: ContextVar[str] = ContextVar("request_id", default="-")

async def handle_with_trace(req_id: str, handler):
    token = request_id_var.set(req_id)
    try:
        return await handler()
    finally:
        request_id_var.reset(token)$snip$
),
(
  'py-async-generator-stream',
  'Асинхронный генератор и async for',
  'python',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'Потоковая выгрузка без загрузки всей таблицы в RAM',
  $sum$Асинхронный генератор с yield отдаёт строки из курсора пачками по мере чтения, удерживая потребление памяти на уровне O(batch_size).$sum$,
  ARRAY['AsyncIterator[list[dict]]', 'async def + yield', 'async for'],
  $snip$from collections.abc import AsyncIterator

async def iter_batches(cursor, batch_size: int = 100) -> AsyncIterator[list[dict]]:
    while True:
        rows = await cursor.fetchmany(batch_size)
        if not rows:
            break
        yield rows$snip$
),
(
  'py-itertools-pipeline',
  'Ленивые потоки itertools (islice + groupby)',
  'python',
  'code',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'Ленивые итераторы без копирования списков',
  $sum$Обрабатывает отсортированный поток записей с помощью itertools.groupby и берёт срез первых N элементов через islice без создания промежуточных списков.$sum$,
  ARRAY['itertools.groupby', 'itertools.islice', 'lazy iterator'],
  $snip$from itertools import groupby, islice

def sample_by_lang(rows: list[dict], per_lang: int = 3) -> dict[str, list[dict]]:
    ordered = sorted(rows, key=lambda r: r["language"])
    return {
        lang: list(islice(group, per_lang))
        for lang, group in groupby(ordered, key=lambda r: r["language"])
    }$snip$
),
(
  'py-asyncio-taskgroup',
  'Структурная конкурентность asyncio.TaskGroup',
  'python',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'Python 3.11+ TaskGroup и ExceptionGroup',
  $sum$TaskGroup автоматически ждёт завершения всех задач и немедленно отменяет оставшиеся, если хотя бы одна задача выбросила исключение.$sum$,
  ARRAY['async with asyncio.TaskGroup()', 'tg.create_task()', 'except* ValueError'],
  $snip$import asyncio

async def load_user_workspace(user_id: str) -> dict:
    try:
        async with asyncio.TaskGroup() as tg:
            profile_t = tg.create_task(fetch_profile(user_id))
            records_t = tg.create_task(fetch_records(user_id))
            badges_t = tg.create_task(fetch_badges(user_id))
        return {
            "profile": profile_t.result(),
            "records": records_t.result(),
            "badges": badges_t.result(),
        }
    except* ValueError as eg:
        raise RuntimeError(f"Validation failed: {eg.exceptions}") from eg$snip$
),
(
  'py-custom-context-async',
  'Асинхронный контекстный менеджер (__aenter__/__aexit__)',
  'python',
  'code',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'Протокол async with для соединений и блокировок',
  $sum$Показывает, как устроены async with pool.acquire() и транзакции в asyncpg/httpx через методы __aenter__ и __aexit__.$sum$,
  ARRAY['__aenter__', '__aexit__', 'async with', 'exc_type / exc_val'],
  $snip$class AsyncTransaction:
    def __init__(self, conn) -> None:
        self.conn = conn

    async def __aenter__(self):
        await self.conn.execute("BEGIN")
        return self.conn

    async def __aexit__(self, exc_type, exc_val, exc_tb) -> bool:
        if exc_type is not None:
            await self.conn.execute("ROLLBACK")
            return False
        await self.conn.execute("COMMIT")
        return False$snip$
),
(
  'py-atomic-file-write',
  'Атомарная запись файла через tempfile + os.replace',
  'python',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'Защита от битых файлов при сбое питания',
  $sum$Записывает данные во временный файл рядом с целевым, сбрасывает буферы на диск (fsync) и атомарно подменяет файл через os.replace.$sum$,
  ARRAY['NamedTemporaryFile', 'os.fsync()', 'os.replace()', 'pathlib.Path'],
  $snip$import os
import tempfile
from pathlib import Path

def atomic_write_text(target: Path, content: str) -> None:
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile("w", dir=target.parent, delete=False, encoding="utf-8") as tmp:
        tmp.write(content)
        tmp.flush()
        os.fsync(tmp.fileno())
        tmp_path = Path(tmp.name)
    os.replace(tmp_path, target)$snip$
),
(
  'py-pytest-parametrize',
  'Табличные тесты и моки в pytest',
  'python',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  '@pytest.mark.parametrize и monkeypatch',
  $sum$Проверяет крайние случаи расчёта WPM на наборе входных данных и подменяет системные часы через monkeypatch для детерминированных тестов.$sum$,
  ARRAY['@pytest.mark.parametrize', 'pytest.approx()', 'monkeypatch.setattr'],
  $snip$import pytest

@pytest.mark.parametrize(
    "correct,duration_ms,expected_wpm",
    [(50, 60000, 10.0), (100, 12000, 100.0), (0, 5000, 0.0)],
)
def test_compute_wpm(correct: int, duration_ms: int, expected_wpm: float) -> None:
    minutes = duration_ms / 60_000
    wpm = (correct / 5) / minutes
    assert wpm == pytest.approx(expected_wpm, rel=1e-3)$snip$
),
(
  'py-pytest-async-fixture',
  'Асинхронная фикстура и TestClient для API',
  'python',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'pytest-asyncio + AsyncClient',
  $sum$Тестирует эндпоинт сохранения рекорда с подменой зависимости FastAPI (dependency_overrides) и проверкой HTTP-статусов 401 и 201.$sum$,
  ARRAY['dependency_overrides', 'httpx.ASGITransport', '@pytest.mark.asyncio'],
  $snip$import pytest
from httpx import ASGITransport, AsyncClient

@pytest.mark.asyncio
async def test_guest_cannot_write_db(app) -> None:
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as client:
        res = await client.post(
            "/api/runs",
            json={"language": "python", "durationMs": 10000, "charsCorrect": 80, "charsIncorrect": 2},
        )
    assert res.status_code == 401$snip$
),
(
  'py-structured-logging',
  'Структурированное JSON-логирование с фильтром',
  'python',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'logging.Formatter + ContextVar',
  $sum$Форматирует каждый лог в одну JSON-строку с request_id из ContextVar, уровнем и временем UTC для удобного поиска в Grafana/Loki.$sum$,
  ARRAY['logging.Formatter', 'json.dumps()', 'record.levelname', 'request_id_var.get()'],
  $snip$import json
import logging
from datetime import datetime, timezone

class JsonLogFormatter(logging.Formatter):
    def format(self, record: logging.LogRecord) -> str:
        payload = {
            "ts": datetime.now(timezone.utc).isoformat(),
            "level": record.levelname,
            "logger": record.name,
            "request_id": request_id_var.get(),
            "msg": record.getMessage(),
        }
        if record.exc_info:
            payload["exc"] = self.formatException(record.exc_info)
        return json.dumps(payload, ensure_ascii=False)$snip$
),
(
  'py-sqlite-wal-pool',
  'Надёжный SQLite WAL + Транзакция Upsert',
  'python',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'PRAGMA journal_mode=WAL и BEGIN IMMEDIATE',
  $sum$Включает режим Write-Ahead Logging (WAL) и busy_timeout в SQLite, позволяя параллельным чтениям не блокировать запись рекордов.$sum$,
  ARRAY['PRAGMA journal_mode=WAL', 'PRAGMA busy_timeout', 'ON CONFLICT DO UPDATE'],
  $snip$import sqlite3

def open_db(path: str) -> sqlite3.Connection:
    conn = sqlite3.connect(path, isolation_level=None)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA journal_mode=WAL")
    conn.execute("PRAGMA foreign_keys=ON")
    conn.execute("PRAGMA busy_timeout=5000")
    return conn

def upsert_record(conn: sqlite3.Connection, uid: str, lang: str, wpm: float) -> None:
    conn.execute(
        """
        INSERT INTO records (user_id, language, wpm) VALUES (?, ?, ?)
        ON CONFLICT (user_id, language) DO UPDATE SET wpm = excluded.wpm
        WHERE excluded.wpm > records.wpm
        """,
        (uid, lang, wpm),
    )$snip$
),
(
  'py-process-pool-cpu',
  'Обход GIL через ProcessPoolExecutor',
  'python',
  'code',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'GIL: asyncio (I/O) vs multiprocessing (CPU)',
  $sum$Переносит тяжёлые CPU-вычисления в отдельный пул процессов через loop.run_in_executor, чтобы не блокировать цикл событий asyncio и обойти GIL.$sum$,
  ARRAY['ProcessPoolExecutor', 'loop.run_in_executor()', 'GIL bypass', 'asyncio.gather'],
  $snip$import asyncio
from concurrent.futures import ProcessPoolExecutor

def heavy_hash_batch(items: list[bytes]) -> list[str]:
    import hashlib
    return [hashlib.scrypt(item, salt=b"blindcode", n=16384, r=8, p=1).hex() for item in items]

async def run_cpu_bound(batches: list[list[bytes]]) -> list[list[str]]:
    loop = asyncio.get_running_loop()
    with ProcessPoolExecutor(max_workers=4) as pool:
        tasks = [loop.run_in_executor(pool, heavy_hash_batch, batch) for batch in batches]
        return await asyncio.gather(*tasks)$snip$
),
(
  'js-event-loop-order',
  'Event Loop: Microtasks vs Macrotasks',
  'js',
  'code',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'Порядок очереди Event Loop в JS',
  $sum$Демонстрирует ключевой механизм JS: сначала синхронный стек, затем вся очередь микрозадач (queueMicrotask / Promise.then), и только потом макрозадача setTimeout.$sum$,
  ARRAY['queueMicrotask()', 'Promise.resolve().then', 'setTimeout(..., 0)'],
  $snip$export function traceEventLoop(log) {
  log("1: sync start");
  setTimeout(() => log("4: macrotask timeout"), 0);
  queueMicrotask(() => log("3: microtask"));
  Promise.resolve().then(() => log("3b: promise microtask"));
  log("2: sync end");
}$snip$
),
(
  'js-prototype-chain',
  'Цепочка прототипов и Object.create',
  'js',
  'code',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'Как работают классы JS под капотом',
  $sum$Создаёт объект с явным прототипом через Object.create() и проверяет наследование методов через Object.getPrototypeOf.$sum$,
  ARRAY['Object.create(proto)', 'Object.getPrototypeOf', 'prototype chain'],
  $snip$const runnerProto = {
  describe() {
    return `${this.language}: ${this.wpm} WPM`;
  },
};

export function createRunner(language, wpm) {
  const obj = Object.create(runnerProto);
  obj.language = language;
  obj.wpm = wpm;
  return obj;
}$snip$
),
(
  'js-proxy-reactive',
  'Реактивность и валидация через Proxy + Reflect',
  'js',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Ловушки get/set и Reflect.set',
  $sum$Оборачивает объект состояния в Proxy (как в Vue 3): перехватывает изменение любого поля, уведомляет подписчиков и передаёт операцию через Reflect.$sum$,
  ARRAY['new Proxy(target, handler)', 'Reflect.set()', 'onChange callback'],
  $snip$export function createReactiveState(initial, onChange) {
  return new Proxy(initial, {
    get(target, prop, receiver) {
      return Reflect.get(target, prop, receiver);
    },
    set(target, prop, value, receiver) {
      const prev = target[prop];
      const ok = Reflect.set(target, prop, value, receiver);
      if (ok && prev !== value) {
        onChange(prop, value, prev);
      }
      return ok;
    },
  });
}$snip$
),
(
  'js-symbol-iterator',
  'Итераторы и генераторы (Symbol.iterator)',
  'js',
  'code',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Генераторы function* и цикл for..of',
  $sum$Делает пользовательский диапазон чисел итерируемым с помощью метода [Symbol.iterator]() и ключевого слова yield, позволяя использовать for..of и spread [...range].$sum$,
  ARRAY['[Symbol.iterator]()', 'function* generator', 'yield'],
  $snip$export function makeRange(start, end, step = 1) {
  return {
    *[Symbol.iterator]() {
      for (let current = start; current <= end; current += step) {
        yield current;
      }
    },
  };
}$snip$
),
(
  'js-weakmap-private',
  'WeakMap: защита от утечек памяти в кэшах',
  'js',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'Сборка мусора (GC) и WeakMap',
  $sum$Связывает метаданные с DOM-узлом или объектом через WeakMap: как только сам объект удалён из кода, сборщик мусора автоматически освобождает запись в WeakMap.$sum$,
  ARRAY['new WeakMap()', 'GC safe cache', 'weak reference'],
  $snip$const metaCache = new WeakMap();

export function getOrComputeMeta(node, computeFn) {
  if (metaCache.has(node)) {
    return metaCache.get(node);
  }
  const computed = computeFn(node);
  metaCache.set(node, computed);
  return computed;
}$snip$
),
(
  'js-closures-this-bind',
  'Контекст this, call, apply и bind',
  'js',
  'code',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'Потеря контекста this и её решение',
  $sum$Показывает разницу между bind (возвращает новую привязанную функцию) и call (вызывает сразу с заданным this).$sum$,
  ARRAY['.bind(ctx)', '.call(ctx, ...args)', 'explicit this'],
  $snip$export function bindHandlers(ctx, methodNames) {
  const bound = {};
  for (const name of methodNames) {
    bound[name] = ctx[name].bind(ctx);
  }
  return bound;
}$snip$
),
(
  'js-structured-clone-freeze',
  'Глубокое клонирование и заморозка (deepFreeze)',
  'js',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'structuredClone() и Object.freeze()',
  $sum$Создаёт независимую глубокую копию объекта через нативный structuredClone и рекурсивно защищает её от мутаций через Object.freeze.$sum$,
  ARRAY['structuredClone()', 'Object.freeze()', 'Object.values()'],
  $snip$export function deepFreeze(obj) {
  if (obj === null || typeof obj !== "object") return obj;
  for (const val of Object.values(obj)) {
    deepFreeze(val);
  }
  return Object.freeze(obj);
}

export function cloneImmutable(data) {
  return deepFreeze(structuredClone(data));
}$snip$
),
(
  'js-error-cause-chain',
  'Цепочка причин ошибок (Error.cause)',
  'js',
  'code',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'ES2022 new Error(msg, { cause })',
  $sum$Оборачивает низкоуровневый сбой в понятную ошибку уровня сервиса, не теряя исходный стек и причину в свойстве error.cause.$sum$,
  ARRAY['new Error(msg, { cause })', 'error.cause', 'try / catch'],
  $snip$export async function loadConfig(url) {
  try {
    const res = await fetch(url);
    if (!res.ok) throw new Error("Bad status: " + res.status);
    return await res.json();
  } catch (err) {
    throw new Error("Failed to load app config", { cause: err });
  }
}$snip$
),
(
  'js-webcrypto-hmac',
  'Подпись HMAC-SHA256 в браузере (WebCrypto)',
  'js',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'crypto.subtle + TextEncoder + Uint8Array',
  $sum$Использует встроенный аппаратно-ускоренный Web Crypto API для генерации HMAC-SHA256 без сторонних библиотек.$sum$,
  ARRAY['crypto.subtle.importKey', 'crypto.subtle.sign', 'TextEncoder', 'Array.from(Uint8Array)'],
  $snip$export async function signWithWebCrypto(secret, message) {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey(
    "raw",
    enc.encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"]
  );
  const sigBuffer = await crypto.subtle.sign("HMAC", key, enc.encode(message));
  return Array.from(new Uint8Array(sigBuffer))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}$snip$
),
(
  'js-intl-formatting',
  'Локализация чисел и дат через Intl API',
  'js',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'Intl.NumberFormat и Intl.RelativeTimeFormat',
  $sum$Форматирует скорость, время и относительные даты ("5 минут назад") на русском, казахском и английском без тяжелых библиотек вроде moment.js.$sum$,
  ARRAY['Intl.NumberFormat', 'Intl.RelativeTimeFormat', 'locale formatting'],
  $snip$export function formatRelativeMinutes(minutesAgo, locale = "ru") {
  const rtf = new Intl.RelativeTimeFormat(locale, { numeric: "auto" });
  return rtf.format(-Math.round(minutesAgo), "minute");
}

export function formatScore(value, locale = "ru-RU") {
  return new Intl.NumberFormat(locale, { maximumFractionDigits: 1 }).format(value);
}$snip$
),
(
  'js-broadcast-channel',
  'Синхронизация вкладок (BroadcastChannel)',
  'js',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'Cross-tab state sync',
  $sum$Мгновенно синхронизирует смену темы или выход из аккаунта между всеми открытыми вкладками одного сайта через BroadcastChannel.$sum$,
  ARRAY['new BroadcastChannel()', 'channel.postMessage()', 'channel.close()'],
  $snip$export function createTabSync(channelName, onEvent) {
  const channel = new BroadcastChannel(channelName);
  channel.onmessage = (event) => onEvent(event.data);
  return {
    broadcast: (payload) => channel.postMessage(payload),
    destroy: () => channel.close(),
  };
}$snip$
),
(
  'js-async-generator-paginate',
  'Потоковый сбор всех страниц (for await..of)',
  'js',
  'code',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  'async function* и ленивая курсорная пагинация',
  $sum$Асинхронный генератор автоматически запрашивает следующую страницу API только тогда, когда цикл for await..of запрашивает очередной элемент.$sum$,
  ARRAY['async function*', 'yield* page.items', 'cursor loop'],
  $snip$export async function* iterateApiPages(fetchPage) {
  let cursor = null;
  do {
    const page = await fetchPage(cursor);
    for (const item of page.items) {
      yield item;
    }
    cursor = page.nextCursor;
  } while (cursor);
}$snip$
),
(
  'js-state-machine',
  'Конечный автомат (State Machine) сессии',
  'js',
  'code',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'Таблица переходов Finite State Machine',
  $sum$Запрещает невозможные переходы (например, завершить ещё не начатый забег), описывая все допустимые события в декларативной таблице.$sum$,
  ARRAY['TRANSITIONS table', 'state !== nextState', 'FSM pattern'],
  $snip$const TRANSITIONS = {
  idle: { START: "running" },
  running: { FINISH: "completed", FAIL: "failed", RESET: "idle" },
  completed: { RESET: "idle" },
  failed: { RESET: "idle" },
};

export function transitionState(current, event) {
  const next = TRANSITIONS[current]?.[event];
  if (!next) {
    throw new Error(`Invalid transition: ${current} -> ${event}`);
  }
  return next;
}$snip$
),
(
  'js-node-test-runner',
  'Встроенный тест-раннер Node.js (node:test)',
  'js',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'node:test + node:assert/strict',
  $sum$Пишет полноценные модульные тесты без Jest или Mocha, используя встроенные в Node.js 20 модули test() и assert/strict.$sum$,
  ARRAY['import test from "node:test"', 'assert.equal', 'assert.throws'],
  $snip$import test from "node:test";
import assert from "node:assert/strict";

test("clamp constrains out-of-bounds numbers", () => {
  assert.equal(clamp(150, 0, 100), 100);
  assert.equal(clamp(-5, 0, 100), 0);
  assert.equal(clamp(42, 0, 100), 42);
});$snip$
),
(
  'js-web-worker-bridge',
  'RPC-обёртка над Web Worker (off-main-thread)',
  'js',
  'code',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'Вынос тяжёлых задач из UI-потока',
  $sum$Связывает запросы к Web Worker с уникальным id через Map ожидающих Promise, чтобы интерфейс не тормозил при тяжёлых вычислениях.$sum$,
  ARRAY['new Worker()', 'pending Map<id, resolve/reject>', 'crypto.randomUUID()'],
  $snip$export function createWorkerBridge(workerUrl) {
  const worker = new Worker(workerUrl, { type: "module" });
  const pending = new Map();

  worker.onmessage = (event) => {
    const { id, result, error } = event.data;
    const entry = pending.get(id);
    if (!entry) return;
    pending.delete(id);
    if (error) entry.reject(new Error(error));
    else entry.resolve(result);
  };

  return {
    call(method, payload) {
      const id = crypto.randomUUID();
      return new Promise((resolve, reject) => {
        pending.set(id, { resolve, reject });
        worker.postMessage({ id, method, payload });
      });
    },
    terminate: () => worker.terminate(),
  };
}$snip$
),
(
  'js-abortable-batch-runner',
  'Координатор отмены задач (AbortSignal.any)',
  'js',
  'code',
  'expert',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'Комбинированный сигнал отмены и таймаута',
  $sum$Объединяет пользовательский AbortSignal и автоматический таймаут через AbortSignal.any(), корректно прерывая fetch и очищая ресурсы.$sum$,
  ARRAY['AbortSignal.timeout()', 'AbortSignal.any()', 'signal.throwIfAborted()'],
  $snip$export async function fetchWithCombinedAbort(url, userSignal, timeoutMs = 4000) {
  const timeoutSignal = AbortSignal.timeout(timeoutMs);
  const combined = userSignal
    ? AbortSignal.any([userSignal, timeoutSignal])
    : timeoutSignal;

  combined.throwIfAborted();
  const res = await fetch(url, { signal: combined });
  if (!res.ok) {
    throw new Error(`Request failed with HTTP ${res.status}`);
  }
  return res.json();
}$snip$
),
(
  'ts-conditional-type',
  'Условные типы и ключевое слово infer',
  'ts',
  'code',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'Conditional Types (T extends U ? X : Y)',
  $sum$Извлекает внутренний тип элемента из массива или Promise с помощью условного типа и оператора infer.$sum$,
  ARRAY['T extends Promise<infer U>', 'T extends Array<infer E>', 'type-level unwrap'],
  $snip$export type Unwrap<T> =
  T extends Promise<infer U>
    ? Unwrap<U>
    : T extends Array<infer E>
      ? E
      : T;$snip$
),
(
  'ts-mapped-modifiers',
  'Mapped Types (+readonly и -?)',
  'ts',
  'code',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'Преобразование всех полей объекта в системе типов',
  $sum$Рекурсивно проходит по ключам объекта [K in keyof T], делая все поля и вложенные структуры строго неизменяемыми.$sum$,
  ARRAY['[K in keyof T]', 'DeepReadonly<T>', 'recursive mapped type'],
  $snip$export type DeepReadonly<T> = {
  readonly [K in keyof T]: T[K] extends object ? DeepReadonly<T[K]> : T[K];
};$snip$
),
(
  'ts-template-literal-routes',
  'Template Literal Types для парсинга URL',
  'ts',
  'code',
  'hard',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Извлечение параметров маршрута на уровне типов',
  $sum$На этапе компиляции вычисляет параметры URL вроде "/users/:id/runs/:lang" и требует передать именно { id: string; lang: string }.$sum$,
  ARRAY['`${string}/:${infer Param}/${infer Rest}`', 'template literal types', 'ExtractParams<T>'],
  $snip$export type ExtractParams<Path extends string> =
  Path extends `${string}:${infer Param}/${infer Rest}`
    ? Param | ExtractParams<`/${Rest}`>
    : Path extends `${string}:${infer Last}`
      ? Last
      : never;

export type RouteArgs<P extends string> = Record<ExtractParams<P>, string>;$snip$
),
(
  'ts-branded-nominal-types',
  'Branded Types (номинальная типизация ID)',
  'ts',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Защита от перепутывания UserId и SnippetId',
  $sum$В TypeScript типы структурны, поэтому две строки взаимозаменяемы. Branded type с unique symbol запрещает передать SnippetId туда, где ждут UserId.$sum$,
  ARRAY['unique symbol', 'UserId & { readonly __brand }', 'nominal safety'],
  $snip$declare const brand: unique symbol;
export type Brand<T, Name extends string> = T & { readonly [brand]: Name };

export type UserId = Brand<string, "UserId">;
export type SnippetId = Brand<string, "SnippetId">;

export function asUserId(raw: string): UserId {
  return raw as UserId;
}$snip$
),
(
  'ts-function-overloads',
  'Перегрузка функций (Function Overloads)',
  'ts',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'Точные сигнатуры входа-выхода без потерь типов',
  $sum$Объявляет отдельные сигнатуры перегрузки для строки и массива строк, чтобы вызывающий код сразу получал точный возвращаемый тип.$sum$,
  ARRAY['overload signatures', 'implementation signature', 'Array.isArray()'],
  $snip$export function normalizeInput(val: string): string;
export function normalizeInput(val: string[]): string[];
export function normalizeInput(val: string | string[]): string | string[] {
  return Array.isArray(val) ? val.map((s) => s.trim()) : val.trim();
}$snip$
),
(
  'ts-variance-in-out',
  'Ковариантность и контрвариантность (in / out)',
  'ts',
  'code',
  'hard',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'Аннотации out T и in T в Generics',
  $sum$Явно указывает компилятору, используется ли параметр T только на вывод (out — ковариантно) или на ввод (in — контравариантно), ускоряя проверку типов.$sum$,
  ARRAY['interface Producer<out T>', 'interface Consumer<in T>', 'type variance'],
  $snip$export interface Producer<out T> {
  next(): T;
}

export interface Consumer<in T> {
  accept(value: T): void;
}

export interface Codec<in Input, out Output> {
  decode(raw: Input): Output;
}$snip$
),
(
  'ts-const-type-params',
  'Const Type Parameters (<const T>)',
  'ts',
  'code',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'TypeScript 5.0+ <const T> без "as const"',
  $sum$Модификатор const перед параметром типа заставляет компилятор выводить точные литералы массива без необходимости писать as const при каждом вызове.$sum$,
  ARRAY['<const T extends readonly string[]>', 'T[number]', 'literal inference'],
  $snip$export function defineTracks<const T extends readonly string[]>(tracks: T) {
  return tracks;
}

const TRACK_IDS = defineTracks(["python", "js", "rust"]);
export type TrackId = (typeof TRACK_IDS)[number];$snip$
),
(
  'ts-using-disposable',
  'Explicit Resource Management (using / Symbol.dispose)',
  'ts',
  'code',
  'hard',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'TS 5.2+ using и автоосвобождение ресурсов',
  $sum$Ключевое слово using гарантированно вызывает [Symbol.dispose]() при выходе из блока (как using в C# или with в Python), защищая от утечки соединений.$sum$,
  ARRAY['Symbol.dispose', 'Symbol.asyncDispose', 'Disposable interface'],
  $snip$export class DbLease implements Disposable {
  constructor(public readonly connId: string) {}

  [Symbol.dispose](): void {
    console.log(`Released connection ${this.connId}`);
  }
}

export function runWithLease(): string {
  using lease = new DbLease("pg-pool-1");
  return lease.connId;
}$snip$
),
(
  'ts-abstract-template-method',
  'Abstract класс и паттерн Template Method',
  'ts',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'abstract class + protected hooks',
  $sum$Базовый класс задаёт единый скелет алгоритма запуска, а наследники реализуют лишь защищённые абстрактные шаги validate() и execute().$sum$,
  ARRAY['abstract class', 'protected abstract', 'template method'],
  $snip$export abstract class BaseMigration {
  async apply(): Promise<void> {
    await this.beforeApply();
    await this.executeSql();
  }

  protected async beforeApply(): Promise<void> {}
  protected abstract executeSql(): Promise<void>;
}$snip$
),
(
  'ts-builder-type-state',
  'Type-State Builder (нельзя вызвать build() раньше срока)',
  'ts',
  'code',
  'expert',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'Compile-Time State Machine Builder',
  $sum$Generic-состояние HasUrl & HasMethod не позволяет вызвать .send() до тех пор, пока не заданы обязательные поля запроса — ошибка ловится ещё в IDE.$sum$,
  ARRAY['Builder<{ hasUrl: boolean }>', 'this: Builder<...>', 'compile-time check'],
  $snip$export class RequestBuilder<HasUrl extends boolean = false> {
  private url = "";
  private method = "GET";

  setUrl(url: string): RequestBuilder<true> {
    const next = new RequestBuilder<true>();
    next.url = url;
    next.method = this.method;
    return next;
  }

  build(this: RequestBuilder<true>): { url: string; method: string } {
    return { url: this.url, method: this.method };
  }
}$snip$
),
(
  'ts-assertion-function',
  'Assertion Functions (asserts val is T)',
  'ts',
  'code',
  'easy',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'asserts condition / asserts val is T',
  $sum$После вызова assertIsNonNull(user) TypeScript автоматически сужает тип переменной во всей оставшейся функции без лишних if.$sum$,
  ARRAY['asserts val is NonNullable<T>', 'throw new Error', 'control flow narrowing'],
  $snip$export function assertPresent<T>(
  val: T,
  message = "Expected value to be defined"
): asserts val is NonNullable<T> {
  if (val === null || val === undefined) {
    throw new Error(message);
  }
}$snip$
),
(
  'ts-async-mutex-lock',
  'Асинхронный Mutex на очереди Promise',
  'ts',
  'code',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  'Сериализация критических секций в Node.js',
  $sum$Гарантирует, что только одна асинхронная операция одновременно меняет общее состояние (например, обновление токена), выстраивая остальные в очередь.$sum$,
  ARRAY['Promise chaining queue', 'release()', 'try / finally'],
  $snip$export class AsyncMutex {
  private tail: Promise<void> = Promise.resolve();

  async runExclusive<T>(fn: () => Promise<T>): Promise<T> {
    let release!: () => void;
    const prev = this.tail;
    this.tail = new Promise<void>((res) => {
      release = res;
    });
    await prev;
    try {
      return await fn();
    } finally {
      release();
    }
  }
}$snip$
),
(
  'ts-vitest-mock-spy',
  'Модульный тест с Mock и SpyOn (Vitest)',
  'ts',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'describe / it / vi.fn() типобезопасные тесты',
  $sum$Изолирует бизнес-логику от базы данных с помощью типизированного мока vi.fn() и проверяет число вызовов и аргументы.$sum$,
  ARRAY['describe / it / expect', 'vi.fn()', 'toHaveBeenCalledWith'],
  $snip$import { describe, expect, it, vi } from "vitest";

describe("saveRun", () => {
  it("replaces weaker record only when WPM is higher", async () => {
    const repo = { upsertBest: vi.fn(async () => ({ isNewRecord: true })) };
    const result = await repo.upsertBest("u-1", "ts", 104);
    expect(repo.upsertBest).toHaveBeenCalledWith("u-1", "ts", 104);
    expect(result.isNewRecord).toBe(true);
  });
});$snip$
),
(
  'ts-zod-transform-pipe',
  'Zod Pipeline: санитизация и .refine()',
  'ts',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'Нормализация + кросс-полевая проверка Zod',
  $sum$Обрезает пробелы через .transform(), проверяет сложность пароля и сверяет совпадение password === confirmPassword в .refine().$sum$,
  ARRAY['.transform()', '.refine()', 'path: ["confirmPassword"]'],
  $snip$import { z } from "zod";

export const SignupSchema = z
  .object({
    username: z.string().trim().min(3).transform((s) => s.toLowerCase()),
    password: z.string().min(8),
    confirmPassword: z.string(),
  })
  .refine((d) => d.password === d.confirmPassword, {
    message: "Passwords do not match",
    path: ["confirmPassword"],
  });$snip$
),
(
  'ts-graceful-shutdown-node',
  'Graceful Shutdown HTTP + Pool в TypeScript',
  'ts',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'SIGTERM/SIGINT + Server.close + DB Pool.end',
  $sum$Перехватывает сигналы остановки контейнера (Docker/Render), дожидается текущих HTTP-ответов и корректно закрывает пул PostgreSQL.$sum$,
  ARRAY['process.on("SIGTERM")', 'server.close()', 'pool.end()', 'timeout fallback'],
  $snip$import type { Server } from "node:http";
import type { Pool } from "pg";

export function attachGracefulShutdown(server: Server, pool: Pool): void {
  let shuttingDown = false;
  const shutdown = (signal: string) => {
    if (shuttingDown) return;
    shuttingDown = true;
    console.log(`Received ${signal}, closing server...`);
    const forceTimer = setTimeout(() => process.exit(1), 10_000).unref();
    server.close(() => {
      pool.end().finally(() => {
        clearTimeout(forceTimer);
        process.exit(0);
      });
    });
  };
  process.on("SIGTERM", () => shutdown("SIGTERM"));
  process.on("SIGINT", () => shutdown("SIGINT"));
}$snip$
),
(
  'ts-circuit-breaker-generic',
  'Типизированный Circuit Breaker + Fallback',
  'ts',
  'code',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'States CLOSED / OPEN / HALF_OPEN в TS',
  $sum$Защищает приложение от зависания внешнего сервиса: при серии сбоев переходит в OPEN, затем проверяет восстановление одним пробным запросом (HALF_OPEN).$sum$,
  ARRAY['"CLOSED" | "OPEN" | "HALF_OPEN"', 'execute<T>()', 'resilience pattern'],
  $snip$type BreakerState = "CLOSED" | "OPEN" | "HALF_OPEN";

export class CircuitBreaker {
  private state: BreakerState = "CLOSED";
  private failures = 0;
  private nextAttemptAt = 0;

  constructor(private readonly maxFailures = 5, private readonly cooldownMs = 15_000) {}

  async execute<T>(fn: () => Promise<T>): Promise<T> {
    if (this.state === "OPEN") {
      if (Date.now() < this.nextAttemptAt) {
        throw new Error("Circuit breaker is OPEN");
      }
      this.state = "HALF_OPEN";
    }
    try {
      const result = await fn();
      this.failures = 0;
      this.state = "CLOSED";
      return result;
    } catch (err) {
      this.failures += 1;
      if (this.failures >= this.maxFailures || this.state === "HALF_OPEN") {
        this.state = "OPEN";
        this.nextAttemptAt = Date.now() + this.cooldownMs;
      }
      throw err;
    }
  }
}$snip$
),
(
  'php-magic-invoke-string',
  'Магические методы __invoke и __toString',
  'php',
  'code',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'Объект как вызываемая функция (Invokable)',
  $sum$Метод __invoke позволяет использовать объект как функцию (стандарт для Single-Action Controllers в Symfony и Laravel).$sum$,
  ARRAY['__invoke()', '__toString()', 'Stringable interface'],
  $snip$<?php
final class ScoreFormatter implements Stringable {
    public function __construct(private float $wpm) {}

    public function __invoke(int $precision = 0): string {
        return number_format($this->wpm, $precision) . ' WPM';
    }

    public function __toString(): string {
        return $this(1);
    }
}$snip$
),
(
  'php-generator-yield',
  'Генераторы (yield) для больших файлов',
  'php',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'Generator и память O(1) при чтении CSV/логов',
  $sum$Читает многогигабайтный файл построчно с помощью yield, расходуя единицы килобайт памяти вместо загрузки всего файла в массив.$sum$,
  ARRAY['Generator', 'yield $line', 'SplFileObject'],
  $snip$<?php
function readLinesLazy(string $path): Generator {
    $file = new SplFileObject($path, 'r');
    while (!$file->eof()) {
        $line = trim((string) $file->fgets());
        if ($line !== '') {
            yield $line;
        }
    }
}$snip$
),
(
  'php-attributes-reflection',
  'Атрибуты PHP 8 (#[Attribute]) и Reflection',
  'php',
  'code',
  'hard',
  'long',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Метапрограммирование через ReflectionClass',
  $sum$Объявляет собственный атрибут #[Route] и считывает метаданные маршрутов с методов контроллера через ReflectionMethod.$sum$,
  ARRAY['#[Attribute(Attribute::TARGET_METHOD)]', 'ReflectionClass', 'getAttributes()'],
  $snip$<?php
#[Attribute(Attribute::TARGET_METHOD)]
final class Route {
    public function __construct(public string $method, public string $path) {}
}

function collectRoutes(string $controllerClass): array {
    $ref = new ReflectionClass($controllerClass);
    $routes = [];
    foreach ($ref->getMethods() as $method) {
        foreach ($method->getAttributes(Route::class) as $attr) {
            $route = $attr->newInstance();
            $routes[] = [$route->method, $route->path, $method->getName()];
        }
    }
    return $routes;
}$snip$
),
(
  'php-weakmap-cache',
  'WeakMap кэширование объектов без утечек',
  'php',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'WeakMap в PHP 8 и сборщик мусора',
  $sum$Привязывает вычисленные данные к объекту-сущности через WeakMap: как только объект выходит из области видимости, PHP автоматически удаляет запись из кэша.$sum$,
  ARRAY['new WeakMap()', 'object key', 'GC automatic cleanup'],
  $snip$<?php
final class ObjectMetaCache {
    private WeakMap $map;

    public function __construct() {
        $this->map = new WeakMap();
    }

    public function remember(object $entity, callable $compute): mixed {
        return $this->map[$entity] ??= $compute($entity);
    }
}$snip$
),
(
  'php-fiber-concurrency',
  'Кооперативная многозадачность (PHP Fibers)',
  'php',
  'code',
  'hard',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'Fiber::suspend() и resume() (основа Revolt/Amp)',
  $sum$Показывает внутренний механизм PHP 8.1 Fibers: приостановка выполнения функции в середине стека и возврат управления в цикл событий.$sum$,
  ARRAY['new Fiber()', 'Fiber::suspend()', '$fiber->start()', '$fiber->resume()'],
  $snip$<?php
$fiber = new Fiber(function (string $url): string {
    $response = Fiber::suspend("fetching:$url");
    return strtoupper((string) $response);
});

$status = $fiber->start('https://api.blindcode.io/health');
$final = $fiber->resume('ok');$snip$
),
(
  'php-traits-conflict',
  'Трейты (Traits) и разрешение конфликтов',
  'php',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'Горизонтальное переиспользование кода (insteadof / as)',
  $sum$Подключает два трейта с одинаковым именем метода log() и явно выбирает приоритетный через оператор insteadof.$sum$,
  ARRAY['trait', 'insteadof', 'as alias'],
  $snip$<?php
trait FileLogger { public function log(string $m): string { return "file:$m"; } }
trait StdoutLogger { public function log(string $m): string { return "out:$m"; } }

final class AppService {
    use FileLogger, StdoutLogger {
        StdoutLogger::log insteadof FileLogger;
        FileLogger::log as logToFile;
    }
}$snip$
),
(
  'php-array-access-countable',
  'Интерфейсы ArrayAccess и Countable',
  'php',
  'code',
  'medium',
  'long',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'Как коллекции ведут себя как массивы',
  $sum$Реализация ArrayAccess, Countable и IteratorAggregate позволяет обращаться к объекту-коллекции через $bag["key"], count($bag) и foreach.$sum$,
  ARRAY['implements ArrayAccess, Countable', 'offsetExists', 'offsetGet'],
  $snip$<?php
final class ConfigBag implements ArrayAccess, Countable {
    public function __construct(private array $items = []) {}
    public function offsetExists(mixed $offset): bool { return array_key_exists($offset, $this->items); }
    public function offsetGet(mixed $offset): mixed { return $this->items[$offset] ?? null; }
    public function offsetSet(mixed $offset, mixed $value): void { $this->items[$offset] = $value; }
    public function offsetUnset(mixed $offset): void { unset($this->items[$offset]); }
    public function count(): int { return count($this->items); }
}$snip$
),
(
  'php-spl-autoload',
  'Как работает автозагрузка PSR-4 (spl_autoload)',
  'php',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'Механизм работы Composer Autoloader',
  $sum$Преобразует пространство имён вида App\Routes\RunController в путь к файлу на диске через spl_autoload_register.$sum$,
  ARRAY['spl_autoload_register', 'str_starts_with', 'str_replace("\", "/")'],
  $snip$<?php
spl_autoload_register(function (string $class): void {
    $prefix = 'App\\';
    if (!str_starts_with($class, $prefix)) {
        return;
    }
    $relative = substr($class, strlen($prefix));
    $file = __DIR__ . '/src/' . str_replace('\\', '/', $relative) . '.php';
    if (is_file($file)) {
        require $file;
    }
});$snip$
),
(
  'php-sodium-encryption',
  'Симметричное шифрование через ext-sodium',
  'php',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'AEAD-шифрование sodium_crypto_secretbox',
  $sum$Шифрует чувствительные данные со случайным nonce и проверкой целостности через встроенную библиотеку libsodium в PHP.$sum$,
  ARRAY['random_bytes(SODIUM_CRYPTO_SECRETBOX_NONCEBYTES)', 'sodium_crypto_secretbox', 'sodium_crypto_secretbox_open'],
  $snip$<?php
function encryptSecret(string $plaintext, string $key): string {
    $nonce = random_bytes(SODIUM_CRYPTO_SECRETBOX_NONCEBYTES);
    $cipher = sodium_crypto_secretbox($plaintext, $nonce, $key);
    return base64_encode($nonce . $cipher);
}

function decryptSecret(string $encoded, string $key): string {
    $raw = base64_decode($encoded, true);
    $nLen = SODIUM_CRYPTO_SECRETBOX_NONCEBYTES;
    $nonce = substr($raw, 0, $nLen);
    $cipher = substr($raw, $nLen);
    $plain = sodium_crypto_secretbox_open($cipher, $nonce, $key);
    if ($plain === false) throw new RuntimeException('Decryption failed');
    return $plain;
}$snip$
),
(
  'php-file-flock-atomic',
  'Блокировка файла flock() и атомарная запись',
  'php',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'LOCK_EX и rename() против гонок записи',
  $sum$Записывает кэш во временный файл с эксклюзивной блокировкой LOCK_EX и атомарно заменяет целевой файл через rename().$sum$,
  ARRAY['LOCK_EX', 'tempnam()', 'rename()', 'chmod()'],
  $snip$<?php
function atomicWriteFile(string $target, string $data): void {
    $dir = dirname($target);
    $tmp = tempnam($dir, 'tmp_');
    if ($tmp === false) throw new RuntimeException('Cannot create temp file');
    file_put_contents($tmp, $data, LOCK_EX);
    chmod($tmp, 0644);
    rename($tmp, $target);
}$snip$
),
(
  'php-psr14-dispatcher',
  'Шина событий EventDispatcher (PSR-14)',
  'php',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'Слабая связанность модулей через события',
  $sum$Регистрирует слушателей по имени класса события и останавливает цепочку, если событие реализует StoppableEventInterface.$sum$,
  ARRAY['$event::class', 'StoppableEventInterface', 'isPropagationStopped()'],
  $snip$<?php
final class SimpleDispatcher {
    private array $listeners = [];

    public function listen(string $eventClass, callable $fn): void {
        $this->listeners[$eventClass][] = $fn;
    }

    public function dispatch(object $event): object {
        foreach ($this->listeners[$event::class] ?? [] as $listener) {
            $listener($event);
        }
        return $event;
    }
}$snip$
),
(
  'php-datetime-immutable',
  'Часовые пояса и DateTimeImmutable',
  'php',
  'code',
  'easy',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  'Почему DateTimeImmutable лучше DateTime',
  $sum$DateTimeImmutable никогда не мутирует исходный объект при вызове ->modify(), исключая скрытые баги со сдвигом дат в расчётах.$sum$,
  ARRAY['DateTimeImmutable', 'DateTimeZone("UTC")', 'DateTimeInterface::ATOM'],
  $snip$<?php
function nextWeekUtc(string $isoDate): string {
    $dt = new DateTimeImmutable($isoDate, new DateTimeZone('UTC'));
    return $dt->modify('+7 days')->format(DateTimeInterface::ATOM);
}$snip$
),
(
  'php-phpunit-dataprovider',
  'Тестирование с DataProvider в PHPUnit 10+',
  'php',
  'code',
  'medium',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  '#[DataProvider] и assertSame',
  $sum$Прогоняет единый тест проверки slugify на наборе входных и ожидаемых строк через атрибут #[DataProvider] в современном PHPUnit.$sum$,
  ARRAY['#[DataProvider("slugCases")]', 'TestCase', '$this->assertSame()'],
  $snip$<?php
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

final class SlugTest extends TestCase {
    public static function slugCases(): array {
        return [
            ['Hello World!', 'hello-world'],
            ['  PHP 8.3 & PDO  ', 'php-8-3-pdo'],
        ];
    }

    #[DataProvider('slugCases')]
    public function testSlugify(string $input, string $expected): void {
        $this->assertSame($expected, toSlug($input));
    }
}$snip$
),
(
  'php-pdo-streaming',
  'Потоковый экспорт 1 млн строк из PDO',
  'php',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'Unbuffered Query + fputcsv() поток php://output',
  $sum$Читает строки из БД по одной через fetch() и сразу пишет CSV в выходной поток без накопления результатов в памяти PHP.$sum$,
  ARRAY['php://output', 'fputcsv()', 'while ($row = $stmt->fetch())', 'MEMORY O(1)'],
  $snip$<?php
function streamRunsCsv(PDO $pdo, string $language): void {
    $stmt = $pdo->prepare(
        'SELECT u.username, r.wpm, r.accuracy, r.created_at
         FROM typing_runs r JOIN users u ON u.id = r.user_id
         WHERE r.language = :lang ORDER BY r.wpm DESC'
    );
    $stmt->execute([':lang' => $language]);

    $out = fopen('php://output', 'wb');
    fputcsv($out, ['username', 'wpm', 'accuracy', 'created_at']);
    while ($row = $stmt->fetch(PDO::FETCH_NUM)) {
        fputcsv($out, $row);
    }
    fclose($out);
}$snip$
),
(
  'php-custom-serialize',
  'Контролируемая сериализация __serialize / __unserialize',
  'php',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'Безопасная сериализация и исключение секретов',
  $sum$Переопределяет __serialize(), чтобы при сохранении объекта в кэш или очередь автоматически исключать временные соединения и секреты.$sum$,
  ARRAY['__serialize(): array', '__unserialize(array $data)', 'allowed_classes => false'],
  $snip$<?php
final class SessionSnapshot {
    public function __construct(
        public readonly string $userId,
        public readonly string $username,
        private ?PDO $liveConnection = null,
    ) {}

    public function __serialize(): array {
        return ['userId' => $this->userId, 'username' => $this->username];
    }

    public function __unserialize(array $data): void {
        $this->userId = (string) $data['userId'];
        $this->username = (string) $data['username'];
        $this->liveConnection = null;
    }
}$snip$
),
(
  'php-http-kernel-pipeline',
  'Ядро HTTP-приложения с Middleware и Exceptions',
  'php',
  'code',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'Полный цикл Request -> Middleware -> Router -> Response',
  $sum$Собирает мини-фреймворк обработки запроса: перехватывает необработанные исключения в единый JSON, запускает стек middleware и возвращает HTTP-ответ.$sum$,
  ARRAY['try / catch Throwable', 'middleware stack', 'Response value object', 'http_response_code'],
  $snip$<?php
final class HttpKernel {
    public function __construct(
        private MiniRouter $router,
        private array $middlewares = [],
    ) {}

    public function handle(array $request): array {
        $core = fn(array $req) => $this->router->dispatch($req['method'], $req['path']);
        $pipeline = array_reduce(
            array_reverse($this->middlewares),
            fn(callable $next, callable $mw) => fn(array $req) => $mw($req, $next),
            $core
        );

        try {
            return ['status' => 200, 'body' => $pipeline($request)];
        } catch (InvalidArgumentException $e) {
            return ['status' => 400, 'body' => ['error' => $e->getMessage()]];
        } catch (Throwable) {
            return ['status' => 500, 'body' => ['error' => 'Internal server error']];
        }
    }
}$snip$
),
(
  'go-slice-internals-copy',
  'Устройство слайсов (len, cap и copy против алиасинга)',
  'go',
  'code',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'Backing Array и full-slice expression s[:n:n]',
  $sum$Показывает, как срез s[a:b] делит общий массив в памяти с оригиналом, и как copy() или s[:n:n] защищают от случайной перезаписи данных.$sum$,
  ARRAY['cap(s)', 's[:n:n] full slice', 'copy(dst, src)'],
  $snip$func CloneWindow(src []int, start, end int) []int {
    if start < 0 || end > len(src) || start > end {
        return nil
    }
    dst := make([]int, end-start)
    copy(dst, src[start:end])
    return dst
}$snip$
),
(
  'go-interfaces-implicit',
  'Неявные интерфейсы и io.Reader / io.Writer',
  'go',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'Duck Typing со строгой проверкой типов (io.TeeReader)',
  $sum$Оборачивает io.Writer для подсчёта записанных байт — любой тип с методом Write([]byte) автоматически удовлетворяет интерфейсу io.Writer.$sum$,
  ARRAY['io.Writer', 'io.Copy', 'var _ io.Writer = (*CountingWriter)(nil)'],
  $snip$type CountingWriter struct {
    Dst   io.Writer
    Bytes int64
}

var _ io.Writer = (*CountingWriter)(nil)

func (cw *CountingWriter) Write(p []byte) (int, error) {
    n, err := cw.Dst.Write(p)
    cw.Bytes += int64(n)
    return n, err
}$snip$
),
(
  'go-sync-pool-buffers',
  'Переиспользование памяти через sync.Pool',
  'go',
  'code',
  'hard',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Снижение нагрузки на GC (Zero-Allocation)',
  $sum$Возвращает bytes.Buffer в пул sync.Pool после сброса через Reset(), резко сокращая число аллокаций и пауз сборщика мусора под нагрузкой.$sum$,
  ARRAY['sync.Pool', 'buf.Reset()', 'defer pool.Put(buf)'],
  $snip$var bufPool = sync.Pool{
    New: func() any {
        return new(bytes.Buffer)
    },
}

func RenderLine(prefix, msg string) string {
    buf := bufPool.Get().(*bytes.Buffer)
    buf.Reset()
    defer bufPool.Put(buf)

    buf.WriteString(prefix)
    buf.WriteString(": ")
    buf.WriteString(msg)
    return buf.String()
}$snip$
),
(
  'go-sync-once-singleton',
  'Ленивая инициализация sync.OnceValue',
  'go',
  'code',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Go 1.21+ sync.OnceValue без гонок',
  $sum$Гарантирует однократное потокобезопасное вычисление регулярного выражения или конфига при первом обращении.$sum$,
  ARRAY['sync.OnceValue', 'regexp.MustCompile', 'thread-safe lazy init'],
  $snip$var getSlugRegex = sync.OnceValue(func() *regexp.Regexp {
    return regexp.MustCompile("[^a-z0-9]+")
})

func NormalizeSlug(s string) string {
    return strings.Trim(getSlugRegex().ReplaceAllString(strings.ToLower(s), "-"), "-")
}$snip$
),
(
  'go-atomic-counters',
  'Lock-free счётчики (sync/atomic.Int64)',
  'go',
  'code',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'Атомарные операции CPU без Mutex',
  $sum$Считает активные запросы и общее число попаданий через atomic.Int64 быстрее мьютексов и полностью безопасно для горутин.$sum$,
  ARRAY['atomic.Int64', '.Add(1)', '.Load()'],
  $snip$type Metrics struct {
    Active atomic.Int64
    Total  atomic.Int64
}

func (m *Metrics) Track(fn func()) {
    m.Active.Add(1)
    m.Total.Add(1)
    defer m.Active.Add(-1)
    fn()
}$snip$
),
(
  'go-context-typed-key',
  'Типобезопасный ключ context.WithValue',
  'go',
  'code',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'Приватный struct{} ключ в context',
  $sum$Использует неэкспортируемый тип ctxKey вместо обычной строки, исключая случайные коллизии ключей между разными пакетами.$sum$,
  ARRAY['type ctxKey struct{}', 'context.WithValue', 'ctx.Value(key).(string)'],
  $snip$type userKey struct{}

func WithUserID(ctx context.Context, userID string) context.Context {
    return context.WithValue(ctx, userKey{}, userID)
}

func UserIDFromContext(ctx context.Context) (string, bool) {
    id, ok := ctx.Value(userKey{}).(string)
    return id, ok && id != ""
}$snip$
),
(
  'go-reflect-struct-tags',
  'Чтение тегов структур через reflect',
  'go',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'Как работают json/sqlx теги через reflect.TypeOf',
  $sum$Инспектирует поля структуры во время выполнения, считывая имена полей из тега `db:"..."` с помощью пакета reflect.$sum$,
  ARRAY['reflect.TypeOf()', 't.NumField()', 'field.Tag.Get("db")'],
  $snip$func ExtractDbColumns(v any) []string {
    t := reflect.TypeOf(v)
    if t.Kind() == reflect.Ptr {
        t = t.Elem()
    }
    cols := make([]string, 0, t.NumField())
    for i := 0; i < t.NumField(); i++ {
        if tag := t.Field(i).Tag.Get("db"); tag != "" && tag != "-" {
            cols = append(cols, tag)
        }
    }
    return cols
}$snip$
),
(
  'go-io-pipe-streaming',
  'Потоковое кодирование JSON через io.Pipe',
  'go',
  'code',
  'hard',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'io.Pipe() для отправки потока без буфера в RAM',
  $sum$Соединяет json.NewEncoder и HTTP-запрос напрямую через io.Pipe: данные отправляются по сети сразу по мере генерации без выделения памяти под весь JSON.$sum$,
  ARRAY['io.Pipe()', 'pw.CloseWithError()', 'go func() encoder'],
  $snip$func StreamJSONBody(payload any) io.ReadCloser {
    pr, pw := io.Pipe()
    go func() {
        err := json.NewEncoder(pw).Encode(payload)
        _ = pw.CloseWithError(err)
    }()
    return pr
}$snip$
),
(
  'go-custom-json-marshaler',
  'Кастомный MarshalJSON / UnmarshalJSON',
  'go',
  'code',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'Интерфейсы json.Marshaler и json.Unmarshaler',
  $sum$Переопределяет сериализацию типа SecretString так, чтобы при любом логировании или маршалинге в JSON секрет заменялся на "[REDACTED]".$sum$,
  ARRAY['MarshalJSON() ([]byte, error)', 'json.Marshaler', 'redacted secret'],
  $snip$type SecretString string

func (s SecretString) MarshalJSON() ([]byte, error) {
    return json.Marshal("[REDACTED]")
}

func (s SecretString) String() string {
    return "[REDACTED]"
}$snip$
),
(
  'go-slog-structured',
  'Структурированные логи на log/slog (Go 1.21+)',
  'go',
  'code',
  'easy',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'slog.NewJSONHandler и атрибуты',
  $sum$Настраивает стандартный быстрый JSON-логгер slog с минимальным уровнем Info и структурированными парами ключ-значение.$sum$,
  ARRAY['slog.NewJSONHandler', 'slog.String()', 'slog.Float64()'],
  $snip$func NewLogger() *slog.Logger {
    handler := slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{Level: slog.LevelInfo})
    return slog.New(handler)
}

func LogRunSaved(log *slog.Logger, user, lang string, wpm float64) {
    log.Info("run_saved", slog.String("user", user), slog.String("lang", lang), slog.Float64("wpm", wpm))
}$snip$
),
(
  'go-roundtripper-auth',
  'Кастомный http.RoundTripper (авто-Bearer)',
  'go',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'Перехватчик исходящих запросов http.Client',
  $sum$Оборачивает стандартный http.RoundTripper, клонирует запрос через r.Clone(r.Context()) и автоматически подставляет Authorization Bearer в каждый вызов.$sum$,
  ARRAY['http.RoundTripper', 'r.Clone(r.Context())', 'Base.RoundTrip(clone)'],
  $snip$type BearerTransport struct {
    Token string
    Base  http.RoundTripper
}

func (t *BearerTransport) RoundTrip(req *http.Request) (*http.Response, error) {
    clone := req.Clone(req.Context())
    clone.Header.Set("Authorization", "Bearer "+t.Token)
    base := t.Base
    if base == nil {
        base = http.DefaultTransport
    }
    return base.RoundTrip(clone)
}$snip$
),
(
  'go-bufio-scanner-large',
  'Чтение длинных строк через bufio.Scanner',
  'go',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  'scanner.Buffer() и scanner.Err()',
  $sum$Увеличивает буфер bufio.Scanner до 1 МБ, чтобы безопасно читать длинные JSONL-строки и не забывает проверить scanner.Err() после цикла.$sum$,
  ARRAY['bufio.NewScanner', 'scanner.Buffer()', 'scanner.Err()'],
  $snip$func CountMatchingLines(r io.Reader, substr string) (int, error) {
    scanner := bufio.NewScanner(r)
    scanner.Buffer(make([]byte, 64*1024), 1024*1024)
    count := 0
    for scanner.Scan() {
        if strings.Contains(scanner.Text(), substr) {
            count++
        }
    }
    return count, scanner.Err()
}$snip$
),
(
  'go-table-driven-tests',
  'Табличные тесты + httptest.NewRecorder',
  'go',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'testing.T + t.Run + httptest',
  $sum$Проверяет HTTP-обработчик на нескольких сценариях (GET 200, POST 405) в памяти через httptest без открытия реального сетевого порта.$sum$,
  ARRAY['httptest.NewRequest', 'httptest.NewRecorder', 't.Run(tc.name)'],
  $snip$func TestHealthHandler(t *testing.T) {
    cases := []struct {
        name   string
        method string
        want   int
    }{
        {name: "get ok", method: http.MethodGet, want: http.StatusOK},
        {name: "post rejected", method: http.MethodPost, want: http.StatusMethodNotAllowed},
    }

    for _, tc := range cases {
        t.Run(tc.name, func(t *testing.T) {
            req := httptest.NewRequest(tc.method, "/api/health", nil)
            rec := httptest.NewRecorder()
            HealthHandler(rec, req)
            if rec.Code != tc.want {
                t.Fatalf("got %d, want %d", rec.Code, tc.want)
            }
        })
    }
}$snip$
),
(
  'go-singleflight-cache',
  'Защита БД от Cache Stampede (Singleflight)',
  'go',
  'code',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'Дедупликация параллельных запросов по ключу',
  $sum$Реализует паттерн singleflight: если 100 горутин одновременно просят один и тот же горячий ключ, в базу уходит ровно 1 запрос, а все остальные ждут его результат.$sum$,
  ARRAY['singleflight Group', 'sync.WaitGroup', 'shared call result'],
  $snip$type call struct {
    wg  sync.WaitGroup
    val any
    err error
}

type Group struct {
    mu sync.Mutex
    m  map[string]*call
}

func (g *Group) Do(key string, fn func() (any, error)) (any, error) {
    g.mu.Lock()
    if g.m == nil {
        g.m = make(map[string]*call)
    }
    if c, ok := g.m[key]; ok {
        g.mu.Unlock()
        c.wg.Wait()
        return c.val, c.err
    }
    c := new(call)
    c.wg.Add(1)
    g.m[key] = c
    g.mu.Unlock()

    c.val, c.err = fn()
    c.wg.Done()

    g.mu.Lock()
    delete(g.m, key)
    g.mu.Unlock()
    return c.val, c.err
}$snip$
),
(
  'go-embed-static-spa',
  'Встраивание SPA в бинарник через embed.FS',
  'go',
  'code',
  'medium',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  '//go:embed + fs.Sub + SPA Fallback',
  $sum$Компилирует собранный фронтенд внутрь одного Go-бинарника через embed.FS и отдаёт index.html на все неизвестные SPA-маршруты.$sum$,
  ARRAY['//go:embed dist/*', 'fs.Sub()', 'http.FileServer(http.FS())'],
  $snip$func SpaHandler(embedded fs.FS) http.Handler {
    dist, _ := fs.Sub(embedded, "dist")
    fileServer := http.FileServer(http.FS(dist))
    return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
        path := strings.TrimPrefix(r.URL.Path, "/")
        if path == "" {
            path = "index.html"
        }
        if _, err := fs.Stat(dist, path); err != nil {
            r.URL.Path = "/"
        }
        fileServer.ServeHTTP(w, r)
    })
}$snip$
),
(
  'go-circuit-breaker-prod',
  'Потокобезопасный Circuit Breaker на Go',
  'go',
  'code',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'State machine + Mutex + Cooldown timer',
  $sum$Предотвращает лавинообразные таймауты: после N подряд сбоев переводит вызовы в быстрый отказ ErrCircuitOpen на время восстановления.$sum$,
  ARRAY['ErrCircuitOpen', 'sync.Mutex', 'time.After cooldown', 'half-open probe'],
  $snip$var ErrCircuitOpen = errors.New("circuit breaker open")

type Breaker struct {
    mu        sync.Mutex
    failures  int
    threshold int
    cooldown  time.Duration
    openUntil time.Time
}

func (b *Breaker) Execute(fn func() error) error {
    b.mu.Lock()
    if time.Now().Before(b.openUntil) {
        b.mu.Unlock()
        return ErrCircuitOpen
    }
    b.mu.Unlock()

    err := fn()
    b.mu.Lock()
    defer b.mu.Unlock()
    if err != nil {
        b.failures++
        if b.failures >= b.threshold {
            b.openUntil = time.Now().Add(b.cooldown)
        }
        return err
    }
    b.failures = 0
    b.openUntil = time.Time{}
    return nil
}$snip$
),
(
  'java-equals-hashcode',
  'Контракт equals() и hashCode() в Java',
  'java',
  'code',
  'medium',
  'long',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'Почему HashMap и HashSet ломаются без hashCode',
  $sum$Показывает строгий контракт: если два объекта равны по equals(), их hashCode() обязан совпадать, иначе поиск в HashMap/HashSet не найдёт ключ.$sum$,
  ARRAY['@Override equals', '@Override hashCode', 'Objects.equals', 'Objects.hash'],
  $snip$public final class UserKey {
    private final String userId;
    private final String language;

    public UserKey(String userId, String language) {
        this.userId = userId;
        this.language = language;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof UserKey other)) return false;
        return Objects.equals(userId, other.userId) && Objects.equals(language, other.language);
    }

    @Override
    public int hashCode() {
        return Objects.hash(userId, language);
    }
}$snip$
),
(
  'java-generics-pecs',
  'Wildcards Generics и правило PECS',
  'java',
  'code',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'Producer Extends, Consumer Super (? extends / ? super)',
  $sum$Объясняет ковариантность и контравариантность дженериков: источник элементов пишется через ? extends T, а приёмник — через ? super T.$sum$,
  ARRAY['List<? extends T>', 'List<? super T>', 'PECS rule'],
  $snip$public static <T> void copyAll(List<? extends T> source, List<? super T> dest) {
    for (T item : source) {
        dest.add(item);
    }
}$snip$
),
(
  'java-reentrant-rwlock',
  'Блокировки ReentrantReadWriteLock',
  'java',
  'code',
  'hard',
  'long',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Множественное чтение vs эксклюзивная запись',
  $sum$Разрешает десяткам потоков читать таблицу лидеров одновременно через readLock(), блокируя читателей только на краткий миг обновления через writeLock().$sum$,
  ARRAY['ReentrantReadWriteLock', 'readLock().lock()', 'writeLock()', 'try / finally unlock()'],
  $snip$public final class ThreadSafeBoard {
    private final ReadWriteLock rw = new ReentrantReadWriteLock();
    private final Map<String, Double> scores = new HashMap<>();

    public double getScore(String key) {
        rw.readLock().lock();
        try {
            return scores.getOrDefault(key, 0.0);
        } finally {
            rw.readLock().unlock();
        }
    }

    public void updateIfHigher(String key, double wpm) {
        rw.writeLock().lock();
        try {
            scores.merge(key, wpm, Math::max);
        } finally {
            rw.writeLock().unlock();
        }
    }
}$snip$
),
(
  'java-dynamic-proxy',
  'Динамический Proxy (как работает Spring AOP)',
  'java',
  'code',
  'hard',
  'long',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Proxy.newProxyInstance и InvocationHandler',
  $sum$Оборачивает любой интерфейс на лету, замеряя длительность вызова каждого метода. Именно так под капотом устроены @Transactional и @Async в Spring.$sum$,
  ARRAY['Proxy.newProxyInstance', 'InvocationHandler', 'method.invoke(target, args)'],
  $snip$@SuppressWarnings("unchecked")
public static <T> T withTiming(T target, Class<T> iface) {
    return (T) Proxy.newProxyInstance(
        iface.getClassLoader(),
        new Class<?>[]{iface},
        (proxy, method, args) -> {
            long start = System.nanoTime();
            try {
                return method.invoke(target, args);
            } finally {
                long ms = (System.nanoTime() - start) / 1_000_000;
                System.out.println(method.getName() + " took " + ms + "ms");
            }
        }
    );
}$snip$
),
(
  'java-custom-annotation',
  'Аннотация @Retention(RUNTIME) и Reflection',
  'java',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  '@interface + getDeclaredMethods()',
  $sum$Создаёт собственную аннотацию @RateLimited(rpm = 60) и считывает её параметры во время выполнения через Reflection.$sum$,
  ARRAY['@Retention(RetentionPolicy.RUNTIME)', '@Target(ElementType.METHOD)', 'isAnnotationPresent()'],
  $snip$@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.METHOD)
public @interface RateLimited {
    int rpm() default 60;
}

public static int readRateLimit(Class<?> clazz, String methodName) throws NoSuchMethodException {
    Method m = clazz.getDeclaredMethod(methodName);
    RateLimited ann = m.getAnnotation(RateLimited.class);
    return ann != null ? ann.rpm() : -1;
}$snip$
),
(
  'java-atomic-longadder',
  'Высоконагруженные счётчики LongAdder',
  'java',
  'code',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'LongAdder vs AtomicLong при высокой конкуренции',
  $sum$LongAdder распределяет счётчик по полосам (cells) на разных ядрах CPU, снижая contention при одновременных инкрементах из десятков потоков.$sum$,
  ARRAY['LongAdder', '.increment()', '.sum()'],
  $snip$public final class ApiCounters {
    private final LongAdder hits = new LongAdder();
    private final LongAdder errors = new LongAdder();

    public void record(boolean ok) {
        hits.increment();
        if (!ok) errors.increment();
    }

    public long totalHits() { return hits.sum(); }
}$snip$
),
(
  'java-blocking-queue',
  'Паттерн Producer-Consumer на BlockingQueue',
  'java',
  'code',
  'medium',
  'long',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'ArrayBlockingQueue и backpressure',
  $sum$Ограниченная очередь ArrayBlockingQueue автоматически усыпляет производителя, если воркеры не успевают обрабатывать события (backpressure).$sum$,
  ARRAY['BlockingQueue<T>', 'ArrayBlockingQueue', '.offer()', '.take()'],
  $snip$public final class EventWorker implements Runnable {
    private final BlockingQueue<String> queue = new ArrayBlockingQueue<>(1000);

    public boolean enqueue(String event) {
        return queue.offer(event);
    }

    @Override
    public void run() {
        while (!Thread.currentThread().isInterrupted()) {
            try {
                process(queue.take());
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }
    }
}$snip$
),
(
  'java-threadlocal-mdc',
  'Контекст трассировки в ThreadLocal / MDC',
  'java',
  'code',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'Почему важно вызывать ThreadLocal.remove()',
  $sum$Привязывает requestId к текущему потоку на время запроса и обязательно очищает его в блоке finally, чтобы пул потоков не унёс старый ID в чужой запрос.$sum$,
  ARRAY['ThreadLocal.withInitial', '.set()', 'finally { .remove() }'],
  $snip$public final class TraceContext {
    private static final ThreadLocal<String> REQ_ID = new ThreadLocal<>();

    public static void runWithId(String id, Runnable task) {
        REQ_ID.set(id);
        try {
            task.run();
        } finally {
            REQ_ID.remove();
        }
    }
}$snip$
),
(
  'java-completable-allof',
  'Агрегация вызовов CompletableFuture.allOf',
  'java',
  'code',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'Параллельное объединение Futures + exceptionally',
  $sum$Запускает независимые вызовы параллельно и собирает итоговый DTO после завершения всех задач с обработкой частичных сбоев.$sum$,
  ARRAY['CompletableFuture.allOf', '.orTimeout()', '.exceptionally()', '.join()'],
  $snip$public DashboardDto loadDashboard(String userId) {
    var profileF = CompletableFuture.supplyAsync(() -> fetchProfile(userId))
        .orTimeout(3, TimeUnit.SECONDS);
    var recordsF = CompletableFuture.supplyAsync(() -> fetchRecords(userId))
        .exceptionally(ex -> List.of());

    CompletableFuture.allOf(profileF, recordsF).join();
    return new DashboardDto(profileF.join(), recordsF.join());
}$snip$
),
(
  'java-nio-atomic-file',
  'Атомарная запись файла через NIO Files.move',
  'java',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'StandardCopyOption.ATOMIC_MOVE',
  $sum$Пишет файл во временный путь и перемещает его с флагами REPLACE_EXISTING и ATOMIC_MOVE, исключая чтение полузаписанных файлов.$sum$,
  ARRAY['Files.writeString()', 'Files.move()', 'ATOMIC_MOVE', 'REPLACE_EXISTING'],
  $snip$public static void atomicWrite(Path target, String content) throws IOException {
    Path tmp = Files.createTempFile(target.getParent(), "blindcode-", ".tmp");
    try {
        Files.writeString(tmp, content, StandardCharsets.UTF_8);
        Files.move(tmp, target, StandardCopyOption.REPLACE_EXISTING, StandardCopyOption.ATOMIC_MOVE);
    } finally {
        Files.deleteIfExists(tmp);
    }
}$snip$
),
(
  'java-jackson-polymorphism',
  'Полиморфный JSON в Jackson (@JsonTypeInfo)',
  'java',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'Сериализация иерархий событий в Jackson',
  $sum$Настраивает Jackson так, чтобы по полю "type" в JSON автоматически создавался нужный record-подтип события.$sum$,
  ARRAY['@JsonTypeInfo', '@JsonSubTypes', 'sealed interface'],
  $snip$@JsonTypeInfo(use = JsonTypeInfo.Id.NAME, property = "type")
@JsonSubTypes({
    @JsonSubTypes.Type(value = ApiEvent.RunSaved.class, name = "run_saved"),
    @JsonSubTypes.Type(value = ApiEvent.UserJoined.class, name = "user_joined")
})
public sealed interface ApiEvent {
    record RunSaved(String userId, double wpm) implements ApiEvent {}
    record UserJoined(String username) implements ApiEvent {}
}$snip$
),
(
  'java-junit5-mockito',
  'Юнит-тест сервиса на JUnit 5 + Mockito',
  'java',
  'code',
  'medium',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  '@ExtendWith(MockitoExtension.class) + verify',
  $sum$Проверяет, что сервис не вызывает upsertRecord() в базе данных, если новая попытка медленнее текущего рекорда пользователя.$sum$,
  ARRAY['@Mock / @InjectMocks', 'when(...).thenReturn()', 'verify(..., never())'],
  $snip$@ExtendWith(MockitoExtension.class)
class RunServiceTest {
    @Mock RunRepository repo;
    @InjectMocks RunService service;

    @Test
    void skipsDatabaseWriteWhenSlowerThanRecord() {
        UUID uid = UUID.randomUUID();
        when(repo.findBestWpm(uid, "java")).thenReturn(Optional.of(110.0));
        boolean saved = service.saveIfRecord(uid, "java", 85.0, 96.5);
        assertFalse(saved);
        verify(repo, never()).upsertRecord(any(), any(), anyDouble(), anyDouble());
    }
}$snip$
),
(
  'java-serviceloader-spi',
  'Плагинная архитектура через ServiceLoader',
  'java',
  'code',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'Стандартный SPI-механизм расширения в JVM',
  $sum$Находит и загружает все реализации интерфейса TrackValidator из classpath через стандартный ServiceLoader без ручного хардкода классов.$sum$,
  ARRAY['ServiceLoader.load()', 'stream()', 'Provider::get'],
  $snip$public List<TrackValidator> discoverValidators() {
    return ServiceLoader.load(TrackValidator.class)
        .stream()
        .map(ServiceLoader.Provider::get)
        .toList();
}$snip$
),
(
  'java-flyway-migration-check',
  'Программный запуск миграций PostgreSQL',
  'java',
  'code',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'Flyway.configure() + validateOnMigrate',
  $sum$Настраивает и запускает транзакционные SQL-миграции при старте Java-бэкенда с проверкой контрольных сумм ранее применённых файлов.$sum$,
  ARRAY['Flyway.configure()', '.dataSource()', '.validateOnMigrate(true)', '.migrate()'],
  $snip$public MigrateResult applyDatabaseMigrations(DataSource ds) {
    Flyway flyway = Flyway.configure()
        .dataSource(ds)
        .locations("classpath:db/migration")
        .baselineOnMigrate(true)
        .validateOnMigrate(true)
        .load();
    return flyway.migrate();
}$snip$
),
(
  'java-hikari-pool-config',
  'Конфигурация пула HikariCP для Neon SSL',
  'java',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'Тюнинг соединений PostgreSQL в продакшене',
  $sum$Настраивает пул HikariCP с SSL-шифрованием, коротким таймаутом подключения, проверкой жизни соединений и подготовленным кэшем.$sum$,
  ARRAY['HikariConfig', 'maximumPoolSize', 'connectionTimeout', 'sslmode=require'],
  $snip$public HikariDataSource createNeonDataSource(String jdbcUrl, String user, String pass) {
    HikariConfig cfg = new HikariConfig();
    cfg.setJdbcUrl(jdbcUrl);
    cfg.setUsername(user);
    cfg.setPassword(pass);
    cfg.setMaximumPoolSize(10);
    cfg.setMinimumIdle(2);
    cfg.setConnectionTimeout(10_000);
    cfg.setIdleTimeout(300_000);
    cfg.addDataSourceProperty("sslmode", "require");
    return new HikariDataSource(cfg);
}$snip$
),
(
  'java-structured-concurrency',
  'StructuredTaskScope (Java 21+ Preview/Loom)',
  'java',
  'code',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'ShutdownOnFailure для параллельных подзадач',
  $sum$Запускает параллельные задачи в рамках лексического блока try-with-resources: при падении одной подзадачи остальные автоматически отменяются.$sum$,
  ARRAY['StructuredTaskScope.ShutdownOnFailure', 'scope.fork()', 'scope.join().throwIfFailed()'],
  $snip$public ProfileBundle loadBundle(String userId) throws ExecutionException, InterruptedException {
    try (var scope = new StructuredTaskScope.ShutdownOnFailure()) {
        Subtask<User> userTask = scope.fork(() -> userRepo.findById(userId));
        Subtask<List<RunDto>> runsTask = scope.fork(() -> runRepo.findBestPerLang(userId));

        scope.join().throwIfFailed();
        return new ProfileBundle(userTask.get(), runsTask.get());
    }
}$snip$
),
(
  'cs-yield-return-lazy',
  'Ленивые итераторы через yield return',
  'csharp',
  'code',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'State Machine компилятора за IEnumerable<T>',
  $sum$Компилятор C# превращает метод с yield return в конечный автомат, который выдаёт элементы по одному по мере чтения foreach без аллокации списка.$sum$,
  ARRAY['yield return', 'yield break', 'IEnumerable<T> deferred'],
  $snip$public static IEnumerable<ReadOnlyMemory<T>> Batch<T>(T[] source, int size)
{
    for (int i = 0; i < source.Length; i += size)
    {
        int len = Math.Min(size, source.Length - i);
        yield return source.AsMemory(i, len);
    }
}$snip$
),
(
  'cs-span-zero-alloc',
  'Парсинг без аллокаций с ReadOnlySpan<char>',
  'csharp',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'Срезы памяти в стеке Span<T>',
  $sum$Разбирает пару "lang:wpm" напрямую на срезах памяти ReadOnlySpan<char> с помощью IndexOf и double.Parse — ноль новых строк в куче (GC-free).$sum$,
  ARRAY['ReadOnlySpan<char>', 'IndexOf(":")', 'Slice()', 'double.TryParse'],
  $snip$public static bool TryParseMetric(ReadOnlySpan<char> line, out string lang, out double wpm)
{
    int colon = line.IndexOf(':');
    if (colon <= 0)
    {
        lang = string.Empty;
        wpm = 0;
        return false;
    }
    lang = line[..colon].Trim().ToString();
    return double.TryParse(line[(colon + 1)..], out wpm);
}$snip$
),
(
  'cs-valuetask-hotpath',
  'Оптимизация горячих путей через ValueTask<T>',
  'csharp',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Избегаем аллокаций Task при кэш-хите',
  $sum$Возвращает готовое значение из кэша синхронно без выделения объекта Task в памяти и только при промахе уходит в реальный await.$sum$,
  ARRAY['ValueTask<T>', 'ValueTask.FromResult', 'hot-path allocation-free'],
  $snip$public ValueTask<Snippet?> GetCachedSnippetAsync(string slug, CancellationToken ct)
{
    if (_memory.TryGetValue(slug, out var cached))
        return ValueTask.FromResult<Snippet?>(cached);

    return new ValueTask<Snippet?>(LoadFromDbAsync(slug, ct));
}$snip$
),
(
  'cs-async-disposable',
  'Паттерн IDisposable и IAsyncDisposable (await using)',
  'csharp',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Детерминированное освобождение ресурсов',
  $sum$Реализует IAsyncDisposable для асинхронного сброса буферов и закрытия сетевого соединения в конце блока await using.$sum$,
  ARRAY['IAsyncDisposable', 'DisposeAsync()', 'await using'],
  $snip$public sealed class BufferedExporter : IAsyncDisposable
{
    private readonly StreamWriter _writer;

    public BufferedExporter(Stream stream) => _writer = new StreamWriter(stream);

    public Task WriteRowAsync(string line) => _writer.WriteLineAsync(line);

    public async ValueTask DisposeAsync()
    {
        await _writer.FlushAsync();
        await _writer.DisposeAsync();
    }
}$snip$
),
(
  'cs-events-delegates',
  'События (event EventHandler<T>) и подписки',
  'csharp',
  'code',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'Multicast Delegates и потокобезопасный вызов',
  $sum$Объявляет типизированное событие RecordBroken и безопасно вызывает подписчиков через оператор null-условия ?.Invoke.$sum$,
  ARRAY['event EventHandler<T>', 'EventArgs', '?.Invoke(this, args)'],
  $snip$public sealed class ScoreTracker
{
    public event EventHandler<double>? RecordBroken;

    public void NotifyIfRecord(double newWpm, double oldBest)
    {
        if (newWpm > oldBest)
            RecordBroken?.Invoke(this, newWpm);
    }
}$snip$
),
(
  'cs-asynclocal-context',
  'Трассировка запросов через AsyncLocal<T>',
  'csharp',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'ExecutionContext flow сквозь await',
  $sum$AsyncLocal<string> автоматически переносит CorrelationId через все цепочки await, даже если продолжение выполняется в другом потоке пула.$sum$,
  ARRAY['AsyncLocal<string?>', 'ExecutionContext', 'async flow'],
  $snip$public static class CorrelationContext
{
    private static readonly AsyncLocal<string?> _currentId = new();

    public static string? Current => _currentId.Value;

    public static async Task RunScopedAsync(string correlationId, Func<Task> action)
    {
        var previous = _currentId.Value;
        _currentId.Value = correlationId;
        try { await action(); }
        finally { _currentId.Value = previous; }
    }
}$snip$
),
(
  'cs-expression-trees',
  'Деревья выражений Expression<Func<T, bool>>',
  'csharp',
  'code',
  'hard',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'Как EF Core переводит C# лямбды в SQL',
  $sum$Объясняет разницу между Func<T, bool> (код в памяти) и Expression<Func<T, bool>> (AST-дерево, которое транслируется в SQL WHERE).$sum$,
  ARRAY['Expression<Func<T, bool>>', 'IQueryable<T>', 'LINQ to SQL AST'],
  $snip$public static IQueryable<TypingRun> FilterByTrack(
    IQueryable<TypingRun> query,
    string language,
    double minWpm)
{
    Expression<Func<TypingRun, bool>> predicate =
        r => r.Language == language && r.Wpm >= minWpm;

    return query.Where(predicate);
}$snip$
),
(
  'cs-frozen-dictionary',
  'Сверхбыстрый FrozenDictionary (.NET 8)',
  'csharp',
  'code',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'Оптимизированный Read-Only Lookup',
  $sum$FrozenDictionary тратит пару миллисекунд при старте на подбор идеальной хэш-таблицы, ускоряя миллионы последующих чтений метаданных языков.$sum$,
  ARRAY['ToFrozenDictionary()', 'System.Collections.Frozen', 'O(1) read-only'],
  $snip$public static readonly FrozenDictionary<string, string> TrackNames =
    new Dictionary<string, string>
    {
        ["python"] = "Python",
        ["csharp"] = "C# / .NET",
        ["sql"] = "PostgreSQL",
    }.ToFrozenDictionary(StringComparer.OrdinalIgnoreCase);$snip$
),
(
  'cs-semaphore-lock-async',
  'Асинхронная синхронизация (SemaphoreSlim)',
  'csharp',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'Почему нельзя использовать lock() вокруг await',
  $sum$Обычный lock в C# не работает с await; вместо него SemaphoreSlim(1, 1) асинхронно ждёт доступа через WaitAsync(ct) и освобождается в finally.$sum$,
  ARRAY['SemaphoreSlim(1, 1)', 'WaitAsync(ct)', 'try / finally Release()'],
  $snip$private readonly SemaphoreSlim _gate = new(1, 1);

public async Task<T> RunExclusiveAsync<T>(Func<Task<T>> action, CancellationToken ct)
{
    await _gate.WaitAsync(ct);
    try
    {
        return await action();
    }
    finally
    {
        _gate.Release();
    }
}$snip$
),
(
  'cs-delegating-handler',
  'HttpClient DelegatingHandler для логов и Auth',
  'csharp',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'Middleware для исходящих HttpClient-запросов',
  $sum$Перехватывает каждый исходящий HTTP-вызов, добавляет заголовок X-Correlation-Id и замеряет время ответа внешнего сервиса.$sum$,
  ARRAY['DelegatingHandler', 'SendAsync()', 'Stopwatch.GetTimestamp()'],
  $snip$public sealed class TelemetryHandler(ILogger<TelemetryHandler> log) : DelegatingHandler
{
    protected override async Task<HttpResponseMessage> SendAsync(
        HttpRequestMessage request,
        CancellationToken ct)
    {
        long start = Stopwatch.GetTimestamp();
        var response = await base.SendAsync(request, ct);
        var elapsed = Stopwatch.GetElapsedTime(start);
        log.LogInformation("{Method} {Uri} -> {Code} in {Ms}ms",
            request.Method, request.RequestUri, (int)response.StatusCode, elapsed.TotalMilliseconds);
        return response;
    }
}$snip$
),
(
  'cs-source-gen-json',
  'AOT JSON сериализация (JsonSerializerContext)',
  'csharp',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'Source Generators без Reflection в Native AOT',
  $sum$Генерирует код сериализации RunDto на этапе компиляции через [JsonSerializable], убирая reflection, ускоряя старт и снижая расход RAM.$sum$,
  ARRAY['[JsonSerializable]', 'JsonSerializerContext', 'JsonSourceGenerationOptions'],
  $snip$[JsonSourceGenerationOptions(PropertyNamingPolicy = JsonKnownNamingPolicy.CamelCase)]
[JsonSerializable(typeof(ScoreCard))]
[JsonSerializable(typeof(List<ScoreCard>))]
public partial class AppJsonContext : JsonSerializerContext
{
}$snip$
),
(
  'cs-xunit-theory-tests',
  'Параметризованные тесты xUnit ([Theory])',
  'csharp',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  '[Theory] + [InlineData] модульные тесты',
  $sum$Запускает единый тест вычисления точности и WPM для нескольких наборов данных без дублирования методов.$sum$,
  ARRAY['[Theory]', '[InlineData(...)]', 'Assert.Equal(expected, actual, 2)'],
  $snip$public class MetricsTests
{
    [Theory]
    [InlineData(100, 0, 12000, 100.0, 100.0)]
    [InlineData(90, 10, 15000, 72.0, 90.0)]
    public void ComputesWpmAndAccuracy(int ok, int err, int ms, double wantWpm, double wantAcc)
    {
        double wpm = (ok / 5.0) / (ms / 60_000.0);
        double acc = (ok / (double)(ok + err)) * 100.0;
        Assert.Equal(wantWpm, wpm, 2);
        Assert.Equal(wantAcc, acc, 2);
    }
}$snip$
),
(
  'cs-parallel-foreach-async',
  'Ограниченный параллелизм Parallel.ForEachAsync',
  'csharp',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'MaxDegreeOfParallelism в .NET 6+',
  $sum$Обрабатывает коллекцию URL параллельно, строго ограничивая число одновременных операций параметром MaxDegreeOfParallelism = 4.$sum$,
  ARRAY['Parallel.ForEachAsync', 'ParallelOptions', 'MaxDegreeOfParallelism'],
  $snip$public async Task WarmupUrlsAsync(IEnumerable<string> urls, CancellationToken ct)
{
    var options = new ParallelOptions { MaxDegreeOfParallelism = 4, CancellationToken = ct };
    await Parallel.ForEachAsync(urls, options, async (url, token) =>
    {
        using var res = await _http.GetAsync(url, token);
        res.EnsureSuccessStatusCode();
    });
}$snip$
),
(
  'cs-health-check-pg',
  'ASP.NET HealthCheck для PostgreSQL',
  'csharp',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'IHealthCheck + readiness probe для Docker/Render',
  $sum$Выполняет лёгкий запрос SELECT 1 к базе данных с коротким таймаутом и возвращает Healthy или Unhealthy для балансировщика Render.$sum$,
  ARRAY['IHealthCheck', 'HealthCheckResult.Healthy', 'HealthCheckResult.Unhealthy'],
  $snip$public sealed class PostgresHealthCheck(string connString) : IHealthCheck
{
    public async Task<HealthCheckResult> CheckHealthAsync(
        HealthCheckContext context,
        CancellationToken ct = default)
    {
        try
        {
            await using var conn = new NpgsqlConnection(connString);
            await conn.OpenAsync(ct);
            await using var cmd = new NpgsqlCommand("SELECT 1", conn);
            await cmd.ExecuteScalarAsync(ct);
            return HealthCheckResult.Healthy("PostgreSQL connected");
        }
        catch (Exception ex)
        {
            return HealthCheckResult.Unhealthy("PostgreSQL unreachable", ex);
        }
    }
}$snip$
),
(
  'cs-middleware-security-headers',
  'Middleware заголовков безопасности HTTPS',
  'csharp',
  'code',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'CSP, X-Frame-Options, nosniff в ASP.NET Core',
  $sum$Добавляет защитные HTTP-заголовки ко всем ответам сервера, предотвращая clickjacking, MIME-sniffing и утечку рефереров.$sum$,
  ARRAY['X-Frame-Options DENY', 'X-Content-Type-Options nosniff', 'Referrer-Policy'],
  $snip$app.Use(async (ctx, next) =>
{
    var h = ctx.Response.Headers;
    h["X-Frame-Options"] = "DENY";
    h["X-Content-Type-Options"] = "nosniff";
    h["Referrer-Policy"] = "strict-origin-when-cross-origin";
    h["Content-Security-Policy"] = "default-src 'self'; frame-ancestors 'none'";
    await next();
});$snip$
),
(
  'cs-circuit-breaker-resilience',
  'Пайплайн устойчивости Microsoft.Extensions.Resilience',
  'csharp',
  'code',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'Timeout + Retry + Circuit Breaker в .NET 8',
  $sum$Настраивает промышленный стек устойчивости для HttpClient: автоматические повторы с jitter, размыкатель цепи при 50% ошибок и строгий таймаут 5 сек.$sum$,
  ARRAY['AddResilienceHandler', 'RetryStrategyOptions', 'CircuitBreakerStrategyOptions', 'DelayBackoffType.Exponential'],
  $snip$builder.Services.AddHttpClient("ExternalApi", c => c.BaseAddress = new Uri("https://api.example.com"))
    .AddResilienceHandler("api-pipeline", pipeline =>
    {
        pipeline.AddTimeout(TimeSpan.FromSeconds(5));
        pipeline.AddRetry(new HttpRetryStrategyOptions
        {
            MaxRetryAttempts = 3,
            BackoffType = DelayBackoffType.Exponential,
            UseJitter = true,
        });
        pipeline.AddCircuitBreaker(new HttpCircuitBreakerStrategyOptions
        {
            SamplingDuration = TimeSpan.FromSeconds(30),
            FailureRatio = 0.5,
            MinimumThroughput = 10,
            BreakDuration = TimeSpan.FromSeconds(15),
        });
    });$snip$
),
(
  'rust-ownership-borrow',
  'Владение (Move) и заимствование (&T / &mut T)',
  'rust',
  'code',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'Правило одного &mut или множества &',
  $sum$Демонстрирует главное правило компилятора Rust (Borrow Checker): читать можно по множеству неизменяемых ссылок &, а менять — только по одной эксклюзивной &mut.$sum$,
  ARRAY['&mut Vec<String>', 'borrow checker', 'no aliasing + mutation'],
  $snip$pub fn normalize_in_place(items: &mut [String]) {
    for item in items.iter_mut() {
        *item = item.trim().to_lowercase();
    }
}$snip$
),
(
  'rust-lifetimes-explicit',
  'Явные времена жизни (Lifetimes <"a>)',
  'rust',
  'code',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'Гарантия отсутствия висячих ссылок (dangling pointers)',
  $sum$Аннотация <'a> связывает время жизни возвращаемого среза &str со входными ссылками, гарантируя на этапе компиляции, что ссылка не переживёт данные.$sum$,
  ARRAY['<''a>', '&''a str', 'zero-copy slice'],
  $snip$pub fn pick_longer<'a>(first: &'a str, second: &'a str) -> &'a str {
    if first.len() >= second.len() { first } else { second }
}$snip$
),
(
  'rust-cow-zero-copy',
  'Copy-on-Write (Cow<''a, str>) без аллокаций',
  'rust',
  'code',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'std::borrow::Cow для условного выделения памяти',
  $sum$Если строка уже чистая, Cow::Borrowed возвращает исходный срез без аллокации в куче; и только при необходимости замены выделяет новый String (Cow::Owned).$sum$,
  ARRAY['Cow<''a, str>', 'Cow::Borrowed', 'Cow::Owned'],
  $snip$use std::borrow::Cow;

pub fn sanitize_spaces<'a>(input: &'a str) -> Cow<'a, str> {
    if input.contains("\t") {
        Cow::Owned(input.replace("\t", "  "))
    } else {
        Cow::Borrowed(input)
    }
}$snip$
),
(
  'rust-rc-refcell',
  'Внутренняя мутабельность: Rc<RefCell<T>>',
  'rust',
  'code',
  'hard',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Interior Mutability с проверкой в runtime',
  $sum$Позволяет нескольким владельцам в одном потоке разделять состояние через счётчик ссылок Rc и безопасно изменять его через RefCell::borrow_mut().$sum$,
  ARRAY['Rc::new(RefCell::new())', 'Rc::clone()', '.borrow_mut()'],
  $snip$use std::cell::RefCell;
use std::rc::Rc;

#[derive(Clone)]
pub struct LocalLog {
    entries: Rc<RefCell<Vec<String>>>,
}

impl LocalLog {
    pub fn new() -> Self {
        Self { entries: Rc::new(RefCell::new(Vec::new())) }
    }
    pub fn push(&self, msg: impl Into<String>) {
        self.entries.borrow_mut().push(msg.into());
    }
}$snip$
),
(
  'rust-drop-raii',
  'Детерминированная очистка: трейт Drop (RAII)',
  'rust',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'Как Rust освобождает файлы, сокеты и блокировки',
  $sum$В Rust нет сборщика мусора: метод drop(&mut self) вызывается компилятором ровно в момент выхода переменной из области видимости (RAII).$sum$,
  ARRAY['impl Drop for ...', 'fn drop(&mut self)', 'RAII scope guard'],
  $snip$pub struct ScopeTimer {
    label: &'static str,
    started: std::time::Instant,
}

impl Drop for ScopeTimer {
    fn drop(&mut self) {
        println!("[{}] {:?}", self.label, self.started.elapsed());
    }
}$snip$
),
(
  'rust-dyn-vs-impl-trait',
  'Статический (impl Trait) vs Динамический (dyn Trait)',
  'rust',
  'code',
  'hard',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'Monomorphization vs Virtual Table (vtable)',
  $sum$Сравнивает инлайновый вызов через generic T: Formatter и динамическую диспетчеризацию Box<dyn Formatter> для хранения разных реализаций в одном Vec.$sum$,
  ARRAY['trait Formatter', 'Box<dyn Formatter>', 'T: Formatter static dispatch'],
  $snip$pub trait Scorer: Send + Sync {
    fn score(&self, wpm: f64) -> &'static str;
}

pub fn print_all(scorers: &[Box<dyn Scorer>], wpm: f64) {
    for s in scorers {
        println!("{}", s.score(wpm));
    }
}$snip$
),
(
  'rust-from-tryfrom',
  'Конвертации типов через From / TryFrom',
  'rust',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'Идиоматичное преобразование и валидация новых типов',
  $sum$Реализация TryFrom<&str> для нового типа Username гарантирует, что внутри программы невозможно создать невалидный никнейм.$sum$,
  ARRAY['impl TryFrom<&''_ str>', 'Newtype pattern', 'type Error'],
  $snip$pub struct Username(String);

impl TryFrom<&str> for Username {
    type Error = &'static str;

    fn try_from(raw: &str) -> Result<Self, Self::Error> {
        let trimmed = raw.trim();
        if trimmed.len() < 3 || trimmed.len() > 24 {
            return Err("Username must be 3..24 chars");
        }
        Ok(Self(trimmed.to_string()))
    }
}$snip$
),
(
  'rust-macro-rules',
  'Декларативные макросы macro_rules!',
  'rust',
  'code',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'Генерация кода на этапе компиляции',
  $sum$Создаёт удобный макрос string_map! для инициализации HashMap<String, String> без шаблонного кода insert() и .to_string().$sum$,
  ARRAY['macro_rules!', '$($key:expr => $val:expr),*', 'compile-time expansion'],
  $snip$#[macro_export]
macro_rules! string_map {
    ($($k:expr => $v:expr),* $(,)?) => {{
        let mut map = std::collections::HashMap::new();
        $( map.insert($k.to_string(), $v.to_string()); )*
        map
    }};
}$snip$
),
(
  'rust-atomic-ordering',
  'Lock-free AtomicU64 и Memory Ordering',
  'rust',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'std::sync::atomic::AtomicU64 + Ordering::Relaxed',
  $sum$Считает общее число запросов между всеми рабочими потоками Tokio без блокировок с помощью атомарной инструкции fetch_add.$sum$,
  ARRAY['AtomicU64', 'Ordering::Relaxed', 'fetch_add(1, ...)'],
  $snip$use std::sync::atomic::{AtomicU64, Ordering};

pub struct GlobalMetrics {
    pub requests: AtomicU64,
    pub errors: AtomicU64,
}

impl GlobalMetrics {
    pub fn hit(&self, ok: bool) {
        self.requests.fetch_add(1, Ordering::Relaxed);
        if !ok {
            self.errors.fetch_add(1, Ordering::Relaxed);
        }
    }
}$snip$
),
(
  'rust-tokio-broadcast',
  'Шина событий реального времени (tokio::broadcast)',
  'rust',
  'code',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'Multi-producer, multi-consumer (MPMC) канал',
  $sum$Рассылает обновления таблицы лидеров всем подключённым SSE/WebSocket-подписчикам через broadcast::channel.$sum$,
  ARRAY['broadcast::channel(64)', 'tx.send()', 'tx.subscribe()'],
  $snip$use tokio::sync::broadcast;

#[derive(Clone, Debug)]
pub struct LeaderEvent {
    pub username: String,
    pub wpm: f64,
}

pub fn create_board_bus() -> broadcast::Sender<LeaderEvent> {
    let (tx, _rx) = broadcast::channel(128);
    tx
}$snip$
),
(
  'rust-bufreader-streaming',
  'Потоковое чтение файла BufReader (Zero-Bloat)',
  'rust',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'std::io::BufReader + lines()',
  $sum$Читает большой лог-файл с буферизацией в 64 КБ построчно, переиспользуя один и тот же String через read_line() без лишних аллокаций.$sum$,
  ARRAY['BufReader::new', 'read_line(&mut buf)', 'buf.clear()'],
  $snip$use std::io::{self, BufRead, BufReader};

pub fn count_errors<R: io::Read>(reader: R) -> io::Result<usize> {
    let mut br = BufReader::new(reader);
    let mut line = String::new();
    let mut count = 0;
    while br.read_line(&mut line)? > 0 {
        if line.contains("ERROR") {
            count += 1;
        }
        line.clear();
    }
    Ok(count)
}$snip$
),
(
  'rust-unit-tests-cfg',
  'Встроенные тесты #[cfg(test)] и #[tokio::test]',
  'rust',
  'code',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  'Модульные тесты прямо рядом с кодом',
  $sum$Размещает тесты в модуле mod tests с условной компиляцией #[cfg(test)], благодаря чему тестовый код даже не попадает в release-бинарник.$sum$,
  ARRAY['#[cfg(test)]', '#[test]', 'assert_eq!', 'assert!(res.is_err())'],
  $snip$#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rejects_implausible_wpm() {
        assert_eq!(parse_wpm("105"), Ok(105));
        assert!(parse_wpm("450").is_err());
        assert!(parse_wpm("abc").is_err());
    }
}$snip$
),
(
  'rust-axum-error-intoresponse',
  'Единый JSON-ответ ошибок в Axum (IntoResponse)',
  'rust',
  'code',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'enum AppError + impl IntoResponse',
  $sum$Реализует трейт IntoResponse для enum AppError, позволяя использовать оператор ? прямо в обработчиках Axum для чистого кода.$sum$,
  ARRAY['impl IntoResponse for AppError', 'StatusCode', 'Json(json!({ "error" }))'],
  $snip$use axum::{http::StatusCode, response::{IntoResponse, Response}, Json};

pub enum AppError {
    BadRequest(String),
    Unauthorized,
    Internal,
}

impl IntoResponse for AppError {
    fn into_response(self) -> Response {
        let (status, msg) = match self {
            Self::BadRequest(m) => (StatusCode::BAD_REQUEST, m),
            Self::Unauthorized => (StatusCode::UNAUTHORIZED, "Authentication required".into()),
            Self::Internal => (StatusCode::INTERNAL_SERVER_ERROR, "Internal server error".into()),
        };
        (status, Json(serde_json::json!({ "error": msg }))).into_response()
    }
}$snip$
),
(
  'rust-tracing-structured',
  'Трассировка и спаны в Tokio (tracing crate)',
  'rust',
  'code',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  '#[tracing::instrument] для async функций',
  $sum$Макрос #[instrument(skip(pool))] автоматически создаёт асинхронный span с user_id и lang, не падая и не путаясь при переключении задач Tokio.$sum$,
  ARRAY['#[tracing::instrument(skip(pool))]', 'tracing::info!', 'structured fields'],
  $snip$#[tracing::instrument(skip(pool), fields(lang = %language))]
pub async fn save_record_traced(
    pool: &sqlx::PgPool,
    user_id: uuid::Uuid,
    language: &str,
    wpm: f64,
) -> Result<(), AppError> {
    tracing::info!(user = %user_id, wpm = wpm, "Evaluating new typing record");
    let _ = upsert_best_wpm(pool, user_id, language, wpm, 99.0)
        .await
        .map_err(|_| AppError::Internal)?;
    Ok(())
}$snip$
),
(
  'rust-pin-future-poll',
  'Как устроен Future под капотом (Pin + Poll)',
  'rust',
  'code',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'std::future::Future, Pin<&mut Self> и Waker',
  $sum$Раскрывает механику async/await в Rust: любой async-блок компилируется в структуру с методом poll(), который возвращает Poll::Ready или Poll::Pending.$sum$,
  ARRAY['impl Future for ...', 'Pin<&mut Self>', 'Context<''_>', 'Poll::Pending / Ready'],
  $snip$use std::future::Future;
use std::pin::Pin;
use std::task::{Context, Poll};

pub struct YieldOnce {
    yielded: bool,
}

impl Future for YieldOnce {
    type Output = ();

    fn poll(mut self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<Self::Output> {
        if self.yielded {
            Poll::Ready(())
        } else {
            self.yielded = true;
            cx.waker().wake_by_ref();
            Poll::Pending
        }
    }
}$snip$
),
(
  'rust-tower-timeout-layer',
  'Сборка production Tower Router в Axum',
  'rust',
  'code',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'Tower ServiceBuilder (Timeout, BodyLimit, Concurrency)',
  $sum$Оборачивает роутер Axum слоями защиты Tower: ограничение размера JSON до 16 КБ, таймаут обработки запроса 10 секунд и лимит одновременных запросов.$sum$,
  ARRAY['ServiceBuilder::new()', 'RequestBodyLimitLayer', 'TimeoutLayer', 'ConcurrencyLimitLayer'],
  $snip$use std::time::Duration;
use axum::{routing::{get, post}, Router};
use tower::ServiceBuilder;
use tower_http::limit::RequestBodyLimitLayer;
use tower_http::timeout::TimeoutLayer;

pub fn build_api_router(state: AppState) -> Router {
    let middleware = ServiceBuilder::new()
        .layer(RequestBodyLimitLayer::new(16 * 1024))
        .layer(TimeoutLayer::new(Duration::from_secs(10)));

    Router::new()
        .route("/api/health", get(health_check))
        .route("/api/runs", post(submit_run))
        .layer(middleware)
        .with_state(state)
}$snip$
)
ON CONFLICT (slug) DO UPDATE SET
  title = EXCLUDED.title,
  language = EXCLUDED.language,
  category = EXCLUDED.category,
  difficulty = EXCLUDED.difficulty,
  length_tier = EXCLUDED.length_tier,
  module_name = EXCLUDED.module_name,
  step_order = EXCLUDED.step_order,
  topic = EXCLUDED.topic,
  summary = EXCLUDED.summary,
  key_concepts = EXCLUDED.key_concepts,
  content = EXCLUDED.content;
