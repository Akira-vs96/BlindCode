-- 004: Progressive Code & API (Python, JS, TS, PHP, Go, Java, C#, Rust) + UI/UX (React, HTML, CSS) tracks
INSERT INTO snippets (slug, title, language, category, difficulty, step_order, topic, summary, key_concepts, content) VALUES

-- ======================== PYTHON (6 lessons: easy -> expert) ========================
(
  'py-normalize-tags',
  'Нормализация тегов (List Comprehension)',
  'python', 'code', 'easy', 1,
  'Функции и генераторы списков',
  'Очищает список тегов от пробелов, приводит к нижнему регистру и отбирает уникальные значения через dict.fromkeys с сохранением порядка.',
  ARRAY['def fn() -> list[str]', 'list comprehension', 'strip().lower()', 'dict.fromkeys'],
  $snip$def normalize_tags(raw_tags: list[str]) -> list[str]:
    cleaned = [tag.strip().lower() for tag in raw_tags if tag.strip()]
    return list(dict.fromkeys(cleaned))$snip$
),
(
  'py-group-events',
  'Группировка событий по дате',
  'python', 'code', 'easy', 2,
  'Словари и defaultdict',
  'Группирует записи событий по полю date с помощью defaultdict(list). Помогает запомнить базовый паттерн агрегации данных без проверок if key in dict.',
  ARRAY['from collections import defaultdict', 'dict[str, list[dict]]', 'defaultdict(list)', '.append()'],
  $snip$from collections import defaultdict

def group_by_day(events: list[dict]) -> dict[str, list[dict]]:
    grouped: dict[str, list[dict]] = defaultdict(list)
    for event in events:
        grouped[event["date"]].append(event)
    return dict(grouped)$snip$
),
(
  'py-timing-decorator',
  'Декоратор замера времени функции',
  'python', 'code', 'medium', 3,
  'Декораторы и functools.wraps',
  'Универсальный декоратор измеряет время выполнения любой функции через time.perf_counter() и сохраняет её исходное имя с помощью @wraps.',
  ARRAY['@wraps(fn)', 'time.perf_counter()', '*args, **kwargs', 'f-strings'],
  $snip$import time
from functools import wraps

def measure_time(fn):
    @wraps(fn)
    def wrapper(*args, **kwargs):
        start = time.perf_counter()
        result = fn(*args, **kwargs)
        ms = (time.perf_counter() - start) * 1000
        print(f"{fn.__name__} took {ms:.2f}ms")
        return result
    return wrapper$snip$
),
(
  'py-pydantic-schema',
  'Валидация входного DTO (Pydantic)',
  'python', 'code', 'medium', 4,
  'Схемы данных и валидация API',
  'Модель Pydantic автоматически проверяет длину никнейма, диапазон точности 0..100 и отклоняет невалидные значения через field_validator.',
  ARRAY['class BaseModel', 'Field(ge=0, le=100)', '@field_validator', 'ValueError'],
  $snip$from pydantic import BaseModel, Field, field_validator

class RunPayload(BaseModel):
    language: str = Field(min_length=2, max_length=16)
    wpm: float = Field(ge=0, le=320)
    accuracy: float = Field(ge=0, le=100)

    @field_validator("language")
    @classmethod
    def lower_lang(cls, v: str) -> str:
        return v.strip().lower()$snip$
),
(
  'py-fastapi-endpoint',
  'REST API эндпоинт в FastAPI',
  'python', 'code', 'hard', 5,
  'FastAPI роутер и DI',
  'Асинхронный POST-эндпоинт принимает валидированный RunPayload, получает текущего пользователя через Depends и возвращает HTTP 201 Created.',
  ARRAY['@router.post', 'status_code=201', 'Depends(get_current_user)', 'HTTPException'],
  $snip$from fastapi import APIRouter, Depends, HTTPException

router = APIRouter(prefix="/runs", tags=["runs"])

@router.post("/", status_code=201)
async def create_run(payload: RunPayload, user=Depends(get_current_user)):
    if payload.wpm > 300:
        raise HTTPException(status_code=422, detail="Implausible WPM")
    return await repo.save_run(user.id, payload)$snip$
),
(
  'py-httpx-integration',
  'Асинхронная интеграция с внешним API',
  'python', 'code', 'expert', 6,
  'httpx AsyncClient и таймауты',
  'Клиент интеграции отправляет Bearer-токен с жёстким таймаутом 5 секунд, проверяет HTTP-статус через raise_for_status() и парсит JSON.',
  ARRAY['async with httpx.AsyncClient', 'timeout=5.0', 'Authorization Bearer', 'raise_for_status()'],
  $snip$import httpx

async def fetch_profile(token: str, user_id: str) -> dict:
    headers = {"Authorization": f"Bearer {token}"}
    async with httpx.AsyncClient(timeout=5.0) as client:
        res = await client.get(f"https://api.example.com/users/{user_id}", headers=headers)
        res.raise_for_status()
        return res.json()$snip$
),

-- ======================== JAVASCRIPT (steps 1, 3, 6 complementing 2, 4, 5) ========================
(
  'js-filter-map-users',
  'Фильтрация и трансформация массива',
  'js', 'code', 'easy', 1,
  'Методы массивов и стрелочные функции',
  'Чистая функция отбирает активных пользователей, сортирует по очкам по убыванию и возвращает топ-5 имён. База повседневного JS.',
  ARRAY['.filter()', '.sort((a, b) => ...)', '.slice(0, 5)', '.map()'],
  $snip$export function getTopHandles(users) {
  return users
    .filter((u) => u.active && u.score > 0)
    .sort((a, b) => b.score - a.score)
    .slice(0, 5)
    .map((u) => u.username);
}$snip$
),
(
  'js-promise-allsettled',
  'Параллельная загрузка с Promise.allSettled',
  'js', 'code', 'medium', 3,
  'Асинхронность и устойчивость к сбоям',
  'Загружает несколько источников одновременно: если один сервис упал, остальные данные всё равно возвращаются без падения всей страницы.',
  ARRAY['Promise.allSettled', 'status === "fulfilled"', 'async / await', 'r.value'],
  $snip$export async function loadDashboards(urls) {
  const results = await Promise.allSettled(
    urls.map((url) => fetch(url).then((r) => r.json()))
  );
  return results
    .filter((item) => item.status === "fulfilled")
    .map((item) => item.value);
}$snip$
),
(
  'js-token-refresh-client',
  'API-клиент с автообновлением токена',
  'js', 'code', 'expert', 6,
  'Интеграции и перехват 401',
  'Если защищённый запрос вернул 401 Unauthorized, клиент один раз обновляет сессию через /auth/refresh и прозрачно повторяет исходный запрос.',
  ARRAY['credentials: "include"', 'res.status === 401', 'retry on refresh', 'throw new Error'],
  $snip$export async function apiRequest(path, options = {}) {
  let res = await fetch(path, { ...options, credentials: "include" });
  if (res.status === 401) {
    const refreshed = await fetch("/api/auth/refresh", { method: "POST", credentials: "include" });
    if (!refreshed.ok) throw new Error("Session expired");
    res = await fetch(path, { ...options, credentials: "include" });
  }
  return res.json();
}$snip$
),

-- ======================== TYPESCRIPT (6 lessons: easy -> expert) ========================
(
  'ts-interface-price',
  'Типизированный расчёт скидки',
  'ts', 'code', 'easy', 1,
  'Интерфейсы и чистые функции',
  'Описывает интерфейс CartItem и гарантирует на уровне компилятора, что цена и количество имеют числовой тип, возвращая округлённый итог.',
  ARRAY['interface CartItem', 'readonly', ': number', '.reduce()'],
  $snip$interface CartItem {
  readonly price: number;
  qty: number;
}

export function calcTotal(items: CartItem[], discount = 0): number {
  const sum = items.reduce((acc, item) => acc + item.price * item.qty, 0);
  return Number((sum * (1 - discount)).toFixed(2));
}$snip$
),
(
  'ts-discriminated-union',
  'Discriminated Union и Type Guard',
  'ts', 'code', 'easy', 2,
  'Сужение типов (Type Narrowing)',
  'Паттерн состояния загрузки в TypeScript: по полю kind компилятор точно знает, доступно ли data или error, исключая чтение undefined.',
  ARRAY['type ApiState<T>', 'switch (state.kind)', 'discriminated union', 'exhaustive check'],
  $snip$type ApiState<T> =
  | { kind: "loading" }
  | { kind: "error"; message: string }
  | { kind: "ready"; data: T };

export function renderStatus(state: ApiState<string>): string {
  switch (state.kind) {
    case "loading": return "Loading...";
    case "error": return `Error: ${state.message}`;
    case "ready": return state.data;
  }
}$snip$
),
(
  'ts-generic-result',
  'Обобщённый Result<T, E>',
  'ts', 'code', 'medium', 3,
  'Generics и безопасный парсинг',
  'Generic-обёртка Result<T, E> позволяет возвращать ошибки как значения вместо исключений, сохраняя строгую типизацию JSON.parse.',
  ARRAY['<T, E = Error>', 'ok: true | false', 'try / catch', 'unknown error'],
  $snip$type Result<T, E = Error> =
  | { ok: true; value: T }
  | { ok: false; error: E };

export function safeJsonParse<T>(raw: string): Result<T> {
  try {
    return { ok: true, value: JSON.parse(raw) as T };
  } catch (err) {
    return { ok: false, error: err instanceof Error ? err : new Error("Parse failed") };
  }
}$snip$
),
(
  'ts-zod-dto',
  'Схема валидации Zod + z.infer',
  'ts', 'code', 'medium', 4,
  'Runtime-валидация и вывод типов',
  'Zod проверяет входящий JSON во время выполнения, а z.infer автоматически создаёт TypeScript-тип без дублирования интерфейсов.',
  ARRAY['z.object({})', 'z.infer<typeof ...>', '.safeParse()', '.trim().min()'],
  $snip$import { z } from "zod";

export const RegisterSchema = z.object({
  username: z.string().trim().min(3).max(24),
  password: z.string().min(8),
});

export type RegisterDto = z.infer<typeof RegisterSchema>;

export function parseRegister(body: unknown): RegisterDto | null {
  const res = RegisterSchema.safeParse(body);
  return res.success ? res.data : null;
}$snip$
),
(
  'ts-express-handler',
  'Типизированный Express-роутер',
  'ts', 'code', 'hard', 5,
  'Express REST API с типами',
  'Обработчик POST-запроса в Express с параметризованным Request, проверкой тела через Zod и корректными HTTP-статусами 400 и 201.',
  ARRAY['Request<{}, {}, RegisterDto>', 'Response', 'res.status(201).json', 'next(err)'],
  $snip$import type { Request, Response, NextFunction } from "express";

export async function createUser(req: Request, res: Response, next: NextFunction) {
  try {
    const dto = parseRegister(req.body);
    if (!dto) return res.status(400).json({ error: "Invalid payload" });
    const created = await userService.create(dto);
    return res.status(201).json({ user: created });
  } catch (err) {
    return next(err);
  }
}$snip$
),
(
  'ts-abort-fetch-client',
  'Typed Fetch с AbortController таймаутом',
  'ts', 'code', 'expert', 6,
  'Отмена запросов и защита от зависаний',
  'Обобщённый HTTP-клиент с автоматическим таймаутом через AbortController и очисткой таймера в блоке finally.',
  ARRAY['AbortController', 'signal: ctrl.signal', 'finally { clearTimeout }', 'Promise<T>'],
  $snip$export async function fetchWithTimeout<T>(url: string, timeoutMs = 4000): Promise<T> {
  const ctrl = new AbortController();
  const timer = setTimeout(() => ctrl.abort(), timeoutMs);
  try {
    const res = await fetch(url, { signal: ctrl.signal });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return (await res.json()) as T;
  } finally {
    clearTimeout(timer);
  }
}$snip$
),

-- ======================== PHP (steps 1, 3, 6 complementing 2, 4, 5) ========================
(
  'php-slugify-strict',
  'Строгая типизация и Slug-генератор',
  'php', 'code', 'easy', 1,
  'Strict Types и строковые функции PHP 8',
  'Включает declare(strict_types=1) и превращает заголовок статьи в чистый URL-slug с помощью preg_replace и trim.',
  ARRAY['declare(strict_types=1)', 'strtolower()', 'preg_replace()', ': string'],
  $snip$<?php
declare(strict_types=1);

function toSlug(string $title): string {
    $lower = strtolower(trim($title));
    $clean = preg_replace('/[^a-z0-9]+/', '-', $lower) ?? '';
    return trim($clean, '-');
}$snip$
),
(
  'php-json-response',
  'Хелпер безопасного JSON-ответа API',
  'php', 'code', 'medium', 3,
  'Заголовки HTTP и json_encode',
  'Выставляет HTTP-код ответа, заголовок Content-Type: application/json и кодирует массив с флагом JSON_THROW_ON_ERROR.',
  ARRAY['http_response_code()', 'header("Content-Type: ...")', 'json_encode()', 'JSON_THROW_ON_ERROR'],
  $snip$<?php
function sendJson(array $payload, int $status = 200): never {
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR);
    exit;
}$snip$
),
(
  'php-webhook-hmac',
  'Проверка HMAC-подписи вебхука',
  'php', 'code', 'expert', 6,
  'Криптография и защита интеграций',
  'Проверяет подпись входящего webhook-запроса с помощью hash_hmac("sha256") и hash_equals(), защищая сравнение от timing-атак.',
  ARRAY['hash_hmac("sha256", ...)', 'hash_equals()', 'timing-safe compare', 'bool'],
  $snip$<?php
function verifyWebhook(string $rawBody, string $headerSig, string $secret): bool {
    if ($headerSig === '') {
        return false;
    }
    $expected = 'sha256=' . hash_hmac('sha256', $rawBody, $secret);
    return hash_equals($expected, $headerSig);
}$snip$
),

-- ======================== GO (6 lessons: easy -> expert) ========================
(
  'go-struct-method',
  'Структура User и метод-ресивер',
  'go', 'code', 'easy', 1,
  'Struct и Value/Pointer Receivers',
  'Базовый тип struct в Go и метод DisplayName(), форматирующий строку через fmt.Sprintf.',
  ARRAY['type User struct', 'func (u User)', 'fmt.Sprintf', 'json:"..." tags'],
  $snip$package main

import "fmt"

type User struct {
    ID       int    `json:"id"`
    Username string `json:"username"`
}

func (u User) Label() string {
    return fmt.Sprintf("@%s (#%d)", u.Username, u.ID)
}$snip$
),
(
  'go-slice-filter',
  'Фильтрация слайса и возврат ошибки',
  'go', 'code', 'easy', 2,
  'Слайсы и идиоматичная обработка err',
  'Возвращает срез значений выше порога или ошибку errors.New при некорректном параметре — главный паттерн (val, err) в Go.',
  ARRAY['[]int', 'make([]int, 0)', 'append()', 'errors.New'],
  $snip$func FilterScores(scores []int, min int) ([]int, error) {
    if min < 0 {
        return nil, errors.New("min score cannot be negative")
    }
    out := make([]int, 0, len(scores))
    for _, s := range scores {
        if s >= min {
            out = append(out, s)
        }
    }
    return out, nil
}$snip$
),
(
  'go-json-decode',
  'Чтение и валидация JSON-тела запроса',
  'go', 'code', 'medium', 3,
  'encoding/json и DisallowUnknownFields',
  'Парсит JSON из потока io.Reader с защитой от неизвестных полей. Помогает быстро запомнить стандартный парсинг в Go-сервисах.',
  ARRAY['json.NewDecoder', 'DisallowUnknownFields()', '.Decode(&req)', 'err != nil'],
  $snip$type RunInput struct {
    Lang string  `json:"language"`
    WPM  float64 `json:"wpm"`
}

func DecodeRun(r io.Reader) (RunInput, error) {
    var input RunInput
    dec := json.NewDecoder(r)
    dec.DisallowUnknownFields()
    err := dec.Decode(&input)
    return input, err
}$snip$
),
(
  'go-http-middleware',
  'HTTP Middleware логирования времени',
  'go', 'code', 'medium', 4,
  'net/http Middleware паттерн',
  'Оборачивает http.Handler, замеряет длительность обработки запроса через time.Since и выводит метод, путь и время.',
  ARRAY['http.Handler', 'http.HandlerFunc', 'time.Now()', 'time.Since(start)'],
  $snip$func LoggingMiddleware(next http.Handler) http.Handler {
    return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
        start := time.Now()
        next.ServeHTTP(w, r)
        log.Printf("%s %s %v", r.Method, r.URL.Path, time.Since(start))
    })
}$snip$
),
(
  'go-rest-handler',
  'REST API хендлер на net/http',
  'go', 'code', 'hard', 5,
  'JSON REST обработчик в Go',
  'Проверяет HTTP-метод, выставляет Content-Type и статус 200 OK, сериализуя структуру ответа напрямую в ResponseWriter.',
  ARRAY['http.ResponseWriter', 'r.Method != http.MethodGet', 'w.WriteHeader', 'json.NewEncoder(w)'],
  $snip$func HealthHandler(w http.ResponseWriter, r *http.Request) {
    if r.Method != http.MethodGet {
        http.Error(w, "method not allowed", http.StatusMethodNotAllowed)
        return
    }
    w.Header().Set("Content-Type", "application/json")
    w.WriteHeader(http.StatusOK)
    _ = json.NewEncoder(w).Encode(map[string]string{"status": "ok"})
}$snip$
),
(
  'go-context-timeout',
  'Запрос к API с context.WithTimeout',
  'go', 'code', 'expert', 6,
  'Контексты и отмена сетевых вызовов',
  'Создаёт контекст с дедлайном 3 секунды, привязывает его к HTTP-запросу через http.NewRequestWithContext и закрывает тело ответа через defer.',
  ARRAY['context.WithTimeout', 'defer cancel()', 'http.NewRequestWithContext', 'defer resp.Body.Close()'],
  $snip$func FetchWithTimeout(parent context.Context, url string) (int, error) {
    ctx, cancel := context.WithTimeout(parent, 3*time.Second)
    defer cancel()
    req, err := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
    if err != nil {
        return 0, err
    }
    resp, err := http.DefaultClient.Do(req)
    if err != nil {
        return 0, err
    }
    defer resp.Body.Close()
    return resp.StatusCode, nil
}$snip$
),

-- ======================== JAVA (6 lessons: easy -> expert) ========================
(
  'java-record-dto',
  'Неизменяемый record с валидацией',
  'java', 'code', 'easy', 1,
  'Java 17+ Records и компактный конструктор',
  'Современный record автоматически генерирует геттеры, equals и hashCode, а компактный конструктор проверяет корректность полей.',
  ARRAY['public record', 'IllegalArgumentException', 'compact constructor', 'isBlank()'],
  $snip$public record RunResult(String username, double wpm, double accuracy) {
    public RunResult {
        if (username == null || username.isBlank()) {
            throw new IllegalArgumentException("Username required");
        }
        if (accuracy < 0 || accuracy > 100) {
            throw new IllegalArgumentException("Invalid accuracy");
        }
    }
}$snip$
),
(
  'java-stream-filter',
  'Фильтрация и сортировка через Stream API',
  'java', 'code', 'easy', 2,
  'Stream API и Comparator',
  'Отбирает лучшие попытки с точностью выше 95%, сортирует по убыванию WPM и возвращает имена игроков списком.',
  ARRAY['.stream()', '.filter()', 'Comparator.comparingDouble', '.toList()'],
  $snip$public List<String> topAccuratePlayers(List<RunResult> runs) {
    return runs.stream()
        .filter(r -> r.accuracy() >= 95.0)
        .sorted(Comparator.comparingDouble(RunResult::wpm).reversed())
        .map(RunResult::username)
        .limit(10)
        .toList();
}$snip$
),
(
  'java-optional-repo',
  'Безопасный поиск через Optional',
  'java', 'code', 'medium', 3,
  'Optional и исключение NullPointerException',
  'Сервисный метод ищет пользователя в репозитории и либо возвращает его, либо выбрасывает доменное исключение вместо возврата null.',
  ARRAY['Optional<User>', '.orElseThrow()', 'Supplier lambda', 'findByUsername'],
  $snip$public User requireUser(String handle) {
    return userRepository
        .findByUsernameIgnoreCase(handle.trim())
        .orElseThrow(() -> new NotFoundException("User not found: " + handle));
}$snip$
),
(
  'java-spring-advice',
  'Глобальный обработчик ошибок Spring',
  'java', 'code', 'medium', 4,
  '@RestControllerAdvice и единый формат ошибок',
  'Перехватывает исключения валидации по всему приложению и формирует аккуратный JSON-ответ со статусом 400 Bad Request.',
  ARRAY['@RestControllerAdvice', '@ExceptionHandler', 'ResponseEntity', 'Map.of()'],
  $snip$@RestControllerAdvice
public class GlobalErrorHandler {
    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>> handleBadRequest(IllegalArgumentException ex) {
        return ResponseEntity.badRequest().body(Map.of("error", ex.getMessage()));
    }
}$snip$
),
(
  'java-spring-post',
  'REST-контроллер на Spring Boot',
  'java', 'code', 'hard', 5,
  'Spring Web @PostMapping и @Valid',
  'Принимает JSON-тело с автоматической Bean Validation (@Valid), вызывает сервис и возвращает 201 Created.',
  ARRAY['@RestController', '@PostMapping', '@Valid @RequestBody', 'HttpStatus.CREATED'],
  $snip$@RestController
@RequestMapping("/api/runs")
public class RunController {
    @PostMapping
    public ResponseEntity<RunDto> submit(@Valid @RequestBody CreateRunRequest req) {
        RunDto saved = runService.save(req);
        return ResponseEntity.status(HttpStatus.CREATED).body(saved);
    }
}$snip$
),
(
  'java-httpclient-async',
  'Асинхронный HTTP-клиент Java 11+',
  'java', 'code', 'expert', 6,
  'java.net.http.HttpClient и CompletableFuture',
  'Отправляет неблокирующий GET-запрос с таймаутом 5 секунд и извлекает тело ответа через CompletableFuture.thenApply.',
  ARRAY['HttpClient.newHttpClient()', 'Duration.ofSeconds', 'sendAsync()', 'CompletableFuture'],
  $snip$public CompletableFuture<String> fetchStatusAsync(String url) {
    HttpRequest request = HttpRequest.newBuilder()
        .uri(URI.create(url))
        .timeout(Duration.ofSeconds(5))
        .GET()
        .build();
    return httpClient.sendAsync(request, HttpResponse.BodyHandlers.ofString())
        .thenApply(HttpResponse::body);
}$snip$
),

-- ======================== C# (6 lessons: easy -> expert) ========================
(
  'cs-record-switch',
  'Record и Pattern Matching в C#',
  'csharp', 'code', 'easy', 1,
  'Records и switch-выражения',
  'Оценивает уровень скорости печати с помощью лаконичного switch expression с реляционными шаблонами >=.',
  ARRAY['public record', 'switch expression', 'relational patterns >=', '=>'],
  $snip$public record ScoreCard(string Player, double Wpm, double Accuracy);

public static string ClassifyRank(double wpm) => wpm switch
{
    >= 120 => "Grandmaster",
    >= 85 => "Senior",
    >= 55 => "Middle",
    _ => "Starter"
};$snip$
),
(
  'cs-linq-query',
  'Агрегация и выборка через LINQ',
  'csharp', 'code', 'easy', 2,
  'LINQ цепочки Where / OrderBy / Select',
  'Фильтрует забеги по языку, сортирует по скорости и выбирает лучшие 5 записей без циклов foreach.',
  ARRAY['.Where()', '.OrderByDescending()', '.Take(5)', '.ToList()'],
  $snip$public static List<ScoreCard> TopByLang(IEnumerable<ScoreCard> runs, double minAcc)
{
    return runs
        .Where(r => r.Accuracy >= minAcc)
        .OrderByDescending(r => r.Wpm)
        .Take(5)
        .ToList();
}$snip$
),
(
  'cs-generic-cache',
  'Обобщённый кэш с GetOrCreateAsync',
  'csharp', 'code', 'medium', 3,
  'Generics и IMemoryCache',
  'Проверяет наличие данных в кэше памяти и при промахе асинхронно загружает их, сохраняя с TTL 5 минут.',
  ARRAY['Task<T>', 'Func<Task<T>>', 'TryGetValue', 'TimeSpan.FromMinutes'],
  $snip$public async Task<T> GetOrSetAsync<T>(string key, Func<Task<T>> factory)
{
    if (_cache.TryGetValue(key, out T? cached) && cached is not null)
        return cached;

    var fresh = await factory();
    _cache.Set(key, fresh, TimeSpan.FromMinutes(5));
    return fresh;
}$snip$
),
(
  'cs-bearer-check',
  'Проверка Bearer-заголовка в Middleware',
  'csharp', 'code', 'medium', 4,
  'ASP.NET Core HttpContext',
  'Извлекает заголовок Authorization, проверяет префикс Bearer и прерывает цепочку со статусом 401, если токен отсутствует.',
  ARRAY['HttpContext', 'TryGetValue', 'StartsWith("Bearer ")', 'Status401Unauthorized'],
  $snip$public static bool TryGetBearerToken(HttpContext ctx, out string token)
{
    token = string.Empty;
    if (!ctx.Request.Headers.TryGetValue("Authorization", out var header))
        return false;

    var raw = header.ToString();
    if (!raw.StartsWith("Bearer ", StringComparison.OrdinalIgnoreCase))
        return false;

    token = raw["Bearer ".Length..].Trim();
    return token.Length > 0;
}$snip$
),
(
  'cs-minimal-api',
  'ASP.NET Minimal API эндпоинт',
  'csharp', 'code', 'hard', 5,
  'Minimal API MapPost & Results',
  'Регистрирует POST-маршрут в ASP.NET Core с проверкой точности и возвратом типизированного ответа Results.Created.',
  ARRAY['app.MapPost', 'Results.BadRequest', 'Results.Created', 'async Task<IResult>'],
  $snip$app.MapPost("/api/runs", async (RunDto dto, IRunRepo repo, CancellationToken ct) =>
{
    if (dto.Accuracy is < 0 or > 100)
        return Results.BadRequest(new { error = "Invalid accuracy" });

    var created = await repo.InsertAsync(dto, ct);
    return Results.Created($"/api/runs/{created.Id}", created);
});$snip$
),
(
  'cs-httpclient-ct',
  'Внешний API вызов с CancellationToken',
  'csharp', 'code', 'expert', 6,
  'HttpClient.GetFromJsonAsync и отмена',
  'Делает типизированный JSON-запрос во внешний сервис с передачей CancellationToken и проверкой кода ответа.',
  ARRAY['GetFromJsonAsync<T>', 'CancellationToken', 'EnsureSuccessStatusCode()', 'HttpRequestMessage'],
  $snip$public async Task<UserProfile?> FetchProfileAsync(string id, CancellationToken ct)
{
    using var req = new HttpRequestMessage(HttpMethod.Get, $"/users/{id}");
    using var res = await _http.SendAsync(req, ct);
    res.EnsureSuccessStatusCode();
    return await res.Content.ReadFromJsonAsync<UserProfile>(cancellationToken: ct);
}$snip$
),

-- ======================== RUST (6 lessons: easy -> expert) ========================
(
  'rust-struct-impl',
  'Структура и блок impl в Rust',
  'rust', 'code', 'easy', 1,
  'Ownership, &self и методы',
  'Определяет структуру RunStats и метод accuracy(), который принимает неизменяемую ссылку &self без копирования данных.',
  ARRAY['pub struct', 'impl RunStats', '&self', 'as f64'],
  $snip$pub struct RunStats {
    pub correct: u32,
    pub incorrect: u32,
}

impl RunStats {
    pub fn accuracy(&self) -> f64 {
        let total = self.correct + self.incorrect;
        if total == 0 { return 100.0; }
        (self.correct as f64 / total as f64) * 100.0
    }
}$snip$
),
(
  'rust-option-result',
  'Обработка ошибок с Result и оператором ?',
  'rust', 'code', 'easy', 2,
  'Result<T, E> и оператор ?',
  'Парсит число из строки и проверяет диапазон WPM: оператор ? мгновенно возвращает Err при сбое парсинга без паники.',
  ARRAY['Result<u16, String>', '.parse::<u16>()', '.map_err()', 'operator ?'],
  $snip$pub fn parse_wpm(raw: &str) -> Result<u16, String> {
    let value: u16 = raw.trim().parse().map_err(|_| "Not a number".to_string())?;
    if value > 320 {
        return Err("WPM out of bounds".into());
    }
    Ok(value)
}$snip$
),
(
  'rust-iterators',
  'Цепочка итераторов filter_map',
  'rust', 'code', 'medium', 3,
  'Zero-cost Iterators',
  'Преобразует и фильтрует строки одним проходом через filter_map без промежуточных аллокаций памяти.',
  ARRAY['.iter()', '.filter_map()', '.collect::<Vec<_>>()', 'Option::Some'],
  $snip$pub fn parse_valid_wpms(items: &[&str]) -> Vec<u16> {
    items
        .iter()
        .filter_map(|raw| parse_wpm(raw).ok())
        .filter(|&wpm| wpm > 0)
        .collect()
}$snip$
),
(
  'rust-serde-dto',
  'Сериализация DTO через Serde',
  'rust', 'code', 'medium', 4,
  'Derive-макросы Serialize & Deserialize',
  'Макрос #[derive(Serialize, Deserialize)] автоматически генерирует быстрый JSON-парсер и сериализатор во время компиляции.',
  ARRAY['#[derive(Debug, Serialize, Deserialize)]', '#[serde(rename_all = "camelCase")]', 'Option<String>'],
  $snip$use serde::{Deserialize, Serialize};

#[derive(Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SubmitRunDto {
    pub language: String,
    pub chars_correct: u32,
    pub chars_incorrect: u32,
    pub snippet_id: Option<String>,
}$snip$
),
(
  'rust-axum-handler',
  'Асинхронный JSON-роут в Axum',
  'rust', 'code', 'hard', 5,
  'Axum Web Framework и StatusCode',
  'Экстрактор Json<SubmitRunDto> автоматически разбирает входящий JSON, а обработчик возвращает кортеж (StatusCode, Json).',
  ARRAY['async fn', 'Json(payload)', 'StatusCode::CREATED', 'impl IntoResponse'],
  $snip$use axum::{http::StatusCode, Json};

pub async fn submit_run(
    Json(payload): Json<SubmitRunDto>,
) -> (StatusCode, Json<serde_json::Value>) {
    let total = payload.chars_correct + payload.chars_incorrect;
    (StatusCode::CREATED, Json(serde_json::json!({ "total": total })))
}$snip$
),
(
  'rust-reqwest-client',
  'Async API-интеграция через reqwest',
  'rust', 'code', 'expert', 6,
  'reqwest::Client + tokio async',
  'Отправляет асинхронный HTTPS-запрос с Bearer-авторизацией, проверяет статус и десериализует JSON в структуру.',
  ARRAY['reqwest::Client', '.bearer_auth()', '.error_for_status()?', '.json::<T>().await'],
  $snip$pub async fn fetch_user(client: &reqwest::Client, url: &str, token: &str) -> Result<SubmitRunDto, reqwest::Error> {
    client
        .get(url)
        .bearer_auth(token)
        .send()
        .await?
        .error_for_status()?
        .json::<SubmitRunDto>()
        .await
}$snip$
),

-- ======================== REACT / UI (6 lessons: easy -> expert) ========================
(
  'react-badge-ui',
  'Типизированный UI-компонент Badge',
  'react', 'ui', 'easy', 1,
  'Props, варианты стилей и TSX',
  'Переиспользуемый UI-бейдж с набором цветовых вариантов (emerald, sky, rose). Базовый строительный блок дизайн-системы.',
  ARRAY['interface BadgeProps', 'Record<Tone, string>', 'React.ReactNode', 'Tailwind classes'],
  $snip$type Tone = "emerald" | "sky" | "rose";

const TONES: Record<Tone, string> = {
  emerald: "bg-emerald-500/15 text-emerald-300 border-emerald-500/30",
  sky: "bg-sky-500/15 text-sky-300 border-sky-500/30",
  rose: "bg-rose-500/15 text-rose-300 border-rose-500/30",
};

export function Badge({ tone = "emerald", children }: { tone?: Tone; children: React.ReactNode }) {
  return <span className={`rounded-lg border px-2.5 py-0.5 text-xs ${TONES[tone]}`}>{children}</span>;
}$snip$
),
(
  'react-search-input',
  'Управляемое поле поиска с очисткой',
  'react', 'ui', 'easy', 2,
  'Controlled Inputs и UX-детали',
  'Поле поиска с мгновенной кнопкой сброса (появляется только когда query не пустой) и доступным aria-label.',
  ARRAY['value + onChange', 'aria-label', 'conditional render &&', 'type="search"'],
  $snip$export function SearchBox({ value, onChange }: { value: string; onChange: (v: string) => void }) {
  return (
    <div className="relative flex items-center">
      <input
        type="search"
        value={value}
        onChange={(e) => onChange(e.target.value)}
        placeholder="Поиск сниппета..."
        className="w-full rounded-xl bg-slate-900 px-3.5 py-2 text-sm text-white"
      />
      {value && <button type="button" aria-label="Очистить" onClick={() => onChange("")}>x</button>}
    </div>
  );
}$snip$
),
(
  'react-use-debounce',
  'Кастомный хук useDebounce',
  'react', 'ui', 'medium', 3,
  'useState + useEffect cleanup',
  'Откладывает обновление значения, пока пользователь печатает, очищая старый таймер в функции возврата useEffect.',
  ARRAY['useState<T>', 'useEffect cleanup', 'setTimeout / clearTimeout', 'dependency array'],
  $snip$import { useEffect, useState } from "react";

export function useDebounce<T>(value: T, delay = 250): T {
  const [debounced, setDebounced] = useState(value);
  useEffect(() => {
    const id = setTimeout(() => setDebounced(value), delay);
    return () => clearTimeout(id);
  }, [value, delay]);
  return debounced;
}$snip$
),
(
  'react-escape-modal',
  'Доступное модальное окно с Escape',
  'react', 'ui', 'medium', 4,
  'Keyboard UX и role="dialog"',
  'Закрывает модальное окно по клавише Escape, блокирует всплытие клика внутри карточки и добавляет aria-modal="true".',
  ARRAY['window.addEventListener("keydown")', 'e.stopPropagation()', 'role="dialog"', 'aria-modal'],
  $snip$export function Modal({ open, onClose, children }: { open: boolean; onClose: () => void; children: React.ReactNode }) {
  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => { if (e.key === "Escape") onClose(); };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [open, onClose]);

  if (!open) return null;
  return (
    <div role="dialog" aria-modal="true" onClick={onClose} className="fixed inset-0 bg-black/70">
      <div onClick={(e) => e.stopPropagation()} className="rounded-2xl bg-slate-900 p-6">{children}</div>
    </div>
  );
}$snip$
),
(
  'react-async-fetch',
  'Загрузка данных с защитой от гонок',
  'react', 'ui', 'hard', 5,
  'AbortController в useEffect',
  'Отменяет устаревший fetch-запрос при быстром переключении фильтров, чтобы старый ответ не перезаписал свежие данные.',
  ARRAY['new AbortController()', 'controller.abort()', 'err.name !== "AbortError"', 'try / finally'],
  $snip$useEffect(() => {
  const ctrl = new AbortController();
  setLoading(true);
  fetch(`/api/snippets?language=${lang}`, { signal: ctrl.signal })
    .then((r) => r.json())
    .then((data) => setItems(data.snippets))
    .catch((err) => { if (err.name !== "AbortError") setError(err.message); })
    .finally(() => setLoading(false));
  return () => ctrl.abort();
}, [lang]);$snip$
),
(
  'react-optimistic-like',
  'Оптимистичное обновление UI с откатом',
  'react', 'ui', 'expert', 6,
  'Optimistic UI UX',
  'Мгновенно меняет интерфейс до ответа сервера, а в случае сетевой ошибки откатывает состояние к предыдущему значению.',
  ARRAY['optimistic update', 'rollback on catch', 'async handler', 'prev state'],
  $snip$async function toggleFavorite(id: string) {
  const prev = liked;
  setLiked(!prev);
  try {
    const res = await fetch(`/api/snippets/${id}/like`, { method: "POST" });
    if (!res.ok) throw new Error("Failed");
  } catch {
    setLiked(prev);
  }
}$snip$
),

-- ======================== HTML5 / SEMANTICS (6 lessons: easy -> expert) ========================
(
  'html-article-card',
  'Семантическая карточка <article>',
  'html', 'ui', 'easy', 1,
  'Семантическая вёрстка HTML5',
  'Использует теги <article>, <header>, <time> и <footer> вместо бессмысленных div-ов — это улучшает SEO и работу скринридеров.',
  ARRAY['<article>', '<header>', '<time datetime="">', '<footer>'],
  $snip$<article class="lesson-card">
  <header>
    <span class="tag">Python</span>
    <h3>FastAPI Router</h3>
  </header>
  <p>Асинхронный POST-маршрут с валидацией данных.</p>
  <footer>
    <time datetime="2026-12-01">Урок 5 · Hard</time>
  </footer>
</article>$snip$
),
(
  'html-aria-nav',
  'Доступная навигация с aria-current',
  'html', 'ui', 'easy', 2,
  'Навигация и Accessibility (a11y)',
  'Оборачивает меню в <nav aria-label="..."> и помечает текущую активную вкладку атрибутом aria-current="page".',
  ARRAY['<nav aria-label="">', '<ul><li>', 'aria-current="page"', '<a href>'],
  $snip$<nav aria-label="Основная навигация">
  <ul class="nav-list">
    <li><a href="/" aria-current="page">Тренажёр</a></li>
    <li><a href="/leaderboard">Рекорды</a></li>
    <li><a href="/profile">Профиль</a></li>
  </ul>
</nav>$snip$
),
(
  'html-auth-form',
  'Форма входа с label и autocomplete',
  'html', 'ui', 'medium', 3,
  'Доступные формы и подсказки браузера',
  'Связывает <label for> с id поля и задаёт autocomplete="current-password", чтобы менеджеры паролей работали корректно.',
  ARRAY['<label for="">', 'autocomplete="username"', 'minlength="8"', 'required'],
  $snip$<form action="/api/auth/login" method="post">
  <label for="username">Никнейм</label>
  <input id="username" name="username" type="text" autocomplete="username" required />
  <label for="password">Пароль</label>
  <input id="password" name="password" type="password" autocomplete="current-password" minlength="8" required />
  <button type="submit">Войти</button>
</form>$snip$
),
(
  'html-native-dialog',
  'Нативное модальное окно <dialog>',
  'html', 'ui', 'medium', 4,
  'Нативный HTML5 элемент <dialog>',
  'Элемент <dialog> из коробки поддерживает фокус-трэп, закрытие по Escape и псевдоэлемент ::backdrop без сторонних библиотек.',
  ARRAY['<dialog>', 'aria-labelledby', 'method="dialog"', '<menu>'],
  $snip$<dialog id="settings-modal" aria-labelledby="modal-title">
  <form method="dialog">
    <h2 id="modal-title">Настройки тренажёра</h2>
    <p>Выберите раскладку и звуковую обратную связь.</p>
    <menu>
      <button value="cancel">Закрыть</button>
      <button value="save">Сохранить</button>
    </menu>
  </form>
</dialog>$snip$
),
(
  'html-live-toast',
  'Живое уведомление aria-live="polite"',
  'html', 'ui', 'hard', 5,
  'Live Regions для динамического UI',
  'Атрибут role="status" и aria-live="polite" заставляют скринридер озвучить новый рекорд игрока, не прерывая текущий фокус.',
  ARRAY['role="status"', 'aria-live="polite"', 'aria-atomic="true"', '<strong>'],
  $snip$<div role="status" aria-live="polite" aria-atomic="true" class="toast">
  <strong>Новый рекорд!</strong>
  <span>Скорость: 112 WPM · Точность: 98.5%</span>
</div>$snip$
),
(
  'html-skip-link-layout',
  'Каркас страницы со Skip-Link',
  'html', 'ui', 'expert', 6,
  'Архитектура доступного документа',
  'Ссылка skip-link позволяет пользователям клавиатуры сразу перепрыгнуть навигацию и попасть в основной блок <main>.',
  ARRAY['<a class="skip-link" href="#main">', '<main id="main">', '<section aria-label="">', 'tabindex="-1"'],
  $snip$<body>
  <a class="skip-link" href="#main-arena">Перейти к тренажёру</a>
  <header class="topbar">BlindCode</header>
  <main id="main-arena" tabindex="-1">
    <section aria-label="Панель печати"></section>
  </main>
</body>$snip$
),

-- ======================== CSS3 / UI DESIGN (6 lessons: easy -> expert) ========================
(
  'css-sticky-glass-header',
  'Липкая стеклянная шапка (Backdrop Blur)',
  'css', 'ui', 'easy', 1,
  'Flexbox и backdrop-filter',
  'Фиксирует шапку при прокрутке и создаёт полупрозрачный эффект матового стекла с нижней границей.',
  ARRAY['position: sticky', 'display: flex', 'backdrop-filter: blur()', 'justify-content'],
  $snip$.topbar {
  position: sticky;
  top: 0;
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: rgba(7, 9, 14, 0.8);
  backdrop-filter: blur(12px);
  border-bottom: 1px solid rgba(148, 163, 184, 0.15);
}$snip$
),
(
  'css-responsive-grid',
  'Адаптивная сетка без медиа-запросов',
  'css', 'ui', 'easy', 2,
  'CSS Grid auto-fit + minmax()',
  'Автоматически перестраивает колонки карточек под любую ширину экрана: от 1 колонки на телефоне до 3-4 на мониторе.',
  ARRAY['display: grid', 'repeat(auto-fit, ...)', 'minmax(240px, 1fr)', 'gap: 1rem'],
  $snip$.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
  gap: 1rem;
  align-items: stretch;
}$snip$
),
(
  'css-focus-ring',
  'Стиль карточки и :focus-visible',
  'css', 'ui', 'medium', 3,
  'Доступный фокус с клавиатуры',
  'Псевдокласс :focus-visible подсвечивает элемент красивым ореолом только при навигации с клавиатуры (Tab), не мешая кликам мышью.',
  ARRAY[':focus-visible', 'outline: 2px solid', 'outline-offset: 2px', 'border-radius'],
  $snip$.action-btn {
  border-radius: 12px;
  border: 1px solid #334155;
  transition: border-color 150ms ease, transform 150ms ease;
}

.action-btn:focus-visible {
  outline: 2px solid #10b981;
  outline-offset: 2px;
}$snip$
),
(
  'css-fluid-typography',
  'Плавная типографика через clamp()',
  'css', 'ui', 'medium', 4,
  'CSS-переменные и функция clamp()',
  'Задаёт адаптивный размер заголовка, который плавно растёт от 1.5rem до 2.75rem в зависимости от ширины экрана vw.',
  ARRAY[':root { --accent }', 'clamp(min, val, max)', 'var(--accent)', 'line-height'],
  $snip$:root {
  --bg-surface: #0d1119;
  --accent: #10b981;
}

.hero-title {
  font-size: clamp(1.5rem, 3vw, 2.75rem);
  line-height: 1.15;
  color: var(--accent);
}$snip$
),
(
  'css-micro-interaction',
  'Микро-взаимодействие кнопки при наведении',
  'css', 'ui', 'hard', 5,
  'Transform, Box-Shadow и Reduced Motion',
  'Даёт тактильный отклик при наведении и нажатии, а медиа-запрос prefers-reduced-motion отключает движение для чувствительных пользователей.',
  ARRAY[':hover / :active', 'translateY(-1px)', 'cubic-bezier()', '@media (prefers-reduced-motion)'],
  $snip$.primary-cta {
  transition: transform 160ms cubic-bezier(0.2, 0.8, 0.2, 1), box-shadow 160ms ease;
}
.primary-cta:hover {
  transform: translateY(-1px);
  box-shadow: 0 10px 24px -8px rgba(16, 185, 129, 0.45);
}
.primary-cta:active {
  transform: translateY(0);
}$snip$
),
(
  'css-skeleton-shimmer',
  'Анимация загрузки Skeleton Shimmer',
  'css', 'ui', 'expert', 6,
  '@keyframes и linear-gradient',
  'Создаёт плавный блик загрузки для карточек статистики, пока данные ещё приходят с сервера.',
  ARRAY['@keyframes shimmer', 'linear-gradient(90deg, ...)', 'background-size: 200%', 'animation: infinite'],
  $snip$@keyframes shimmer {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}

.skeleton {
  background: linear-gradient(90deg, #0f172a 25%, #1e293b 50%, #0f172a 75%);
  background-size: 200% 100%;
  animation: shimmer 1.4s infinite linear;
}$snip$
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
