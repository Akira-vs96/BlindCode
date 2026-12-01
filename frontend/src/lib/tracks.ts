import type { Category, Difficulty, Language, LengthTier } from '../types';

export interface CategoryMeta {
  id: Category;
  label: string;
  shortLabel: string;
  description: string;
}

export interface TrackMeta {
  id: Language;
  label: string;
  shortLabel: string;
  category: Category;
  script: 'latin' | 'cyrillic';
  hint: string;
}

export const CATEGORIES: CategoryMeta[] = [
  {
    id: 'code',
    label: 'Код & API',
    shortLabel: 'Код',
    description: 'От простых функций до REST API, валидации и интеграций',
  },
  {
    id: 'ui',
    label: 'UI / UX & Web',
    shortLabel: 'UI/UX',
    description: 'React-хуки, семантика HTML5, доступность и современный CSS',
  },
  {
    id: 'db',
    label: 'Базы данных',
    shortLabel: 'БД',
    description: 'PostgreSQL, MySQL, MongoDB агрегации и Redis кэш/блокировки',
  },
  {
    id: 'text',
    label: 'Текст (EN · RU · KZ)',
    shortLabel: 'Текст',
    description: 'Слепая печать на английском, русском и казахском языках',
  },
];

export const TRACKS: TrackMeta[] = [
  // Код & API
  { id: 'python', label: 'Python', shortLabel: 'PY', category: 'code', script: 'latin', hint: 'Функции, декораторы, Pydantic, FastAPI, httpx' },
  { id: 'js', label: 'JavaScript', shortLabel: 'JS', category: 'code', script: 'latin', hint: 'Массивы, debounce, fetch retry, LRU, refresh token' },
  { id: 'ts', label: 'TypeScript', shortLabel: 'TS', category: 'code', script: 'latin', hint: 'Interfaces, Unions, Generics, Zod, Express, AbortController' },
  { id: 'php', label: 'PHP 8', shortLabel: 'PHP', category: 'code', script: 'latin', hint: 'Strict types, rate-limit, PDO, middleware, HMAC' },
  { id: 'go', label: 'Go', shortLabel: 'GO', category: 'code', script: 'latin', hint: 'Structs, errors, JSON, middleware, net/http, context' },
  { id: 'java', label: 'Java', shortLabel: 'JAVA', category: 'code', script: 'latin', hint: 'Records, Streams, Optional, Spring Boot, HttpClient' },
  { id: 'csharp', label: 'C# / .NET', shortLabel: 'C#', category: 'code', script: 'latin', hint: 'Pattern matching, LINQ, Minimal API, CancellationToken' },
  { id: 'rust', label: 'Rust', shortLabel: 'RS', category: 'code', script: 'latin', hint: 'impl, Result ?, iterators, Serde, Axum, reqwest' },

  // UI / UX & Web
  { id: 'react', label: 'React / TSX', shortLabel: 'REACT', category: 'ui', script: 'latin', hint: 'UI-компоненты, useDebounce, Modal Escape, Optimistic UI' },
  { id: 'html', label: 'HTML5 & A11y', shortLabel: 'HTML', category: 'ui', script: 'latin', hint: 'Семантика, формы, aria-current, dialog, aria-live' },
  { id: 'css', label: 'CSS3 & Design', shortLabel: 'CSS', category: 'ui', script: 'latin', hint: 'Sticky blur, Grid, focus-visible, clamp(), keyframes' },

  // Базы данных
  { id: 'sql', label: 'PostgreSQL', shortLabel: 'PGSQL', category: 'db', script: 'latin', hint: 'DISTINCT ON, CTE, DENSE_RANK, JSONB Upsert, Partial Index' },
  { id: 'mysql', label: 'MySQL', shortLabel: 'MYSQL', category: 'db', script: 'latin', hint: 'JOIN, GROUP BY HAVING, ON DUPLICATE KEY, EXPLAIN, Keyset' },
  { id: 'mongodb', label: 'MongoDB', shortLabel: 'MONGO', category: 'db', script: 'latin', hint: 'find, $inc/$set, TTL index, $lookup, bulkWrite' },
  { id: 'redis', label: 'Redis', shortLabel: 'REDIS', category: 'db', script: 'latin', hint: 'SET EX, Hash, INCR rate-limit, Sorted Set, Lock Lua' },

  // Текст (EN / RU / KZ)
  { id: 'text_en', label: 'English (EN)', shortLabel: 'EN', category: 'text', script: 'latin', hint: 'Английская раскладка: от разминки до системного дизайна' },
  { id: 'text_ru', label: 'Русский (RU)', shortLabel: 'RU', category: 'text', script: 'cyrillic', hint: 'Русская раскладка: ритм, пунктуация и IT-лексика' },
  { id: 'text_kz', label: 'Қазақша (KZ)', shortLabel: 'KZ', category: 'text', script: 'cyrillic', hint: 'Казахская раскладка: ә, і, ң, ғ, ү, ұ, қ, ө, һ и IT-тексты' },
];

const TRACK_MAP = new Map<string, TrackMeta>(TRACKS.map((t) => [t.id, t]));

export function getTrackMeta(language: string): TrackMeta {
  const normalized = language === 'text' ? 'text_en' : language;
  return (
    TRACK_MAP.get(normalized) ?? {
      id: 'js',
      label: language.toUpperCase(),
      shortLabel: language.toUpperCase(),
      category: 'code',
      script: 'latin',
      hint: '',
    }
  );
}

export const DIFFICULTY_META: Record<
  Difficulty,
  { label: string; short: string; badgeClass: string }
> = {
  easy: {
    label: 'Easy · База',
    short: 'Easy',
    badgeClass:
      'bg-emerald-500/15 text-emerald-700 ring-emerald-500/30 dark:text-emerald-300',
  },
  medium: {
    label: 'Medium · Практика',
    short: 'Medium',
    badgeClass: 'bg-sky-500/15 text-sky-700 ring-sky-500/30 dark:text-sky-300',
  },
  hard: {
    label: 'Hard · API / Запросы',
    short: 'Hard',
    badgeClass: 'bg-amber-500/15 text-amber-700 ring-amber-500/30 dark:text-amber-300',
  },
  expert: {
    label: 'Expert · Интеграции',
    short: 'Expert',
    badgeClass: 'bg-purple-500/15 text-purple-700 ring-purple-500/30 dark:text-purple-300',
  },
};

export const LENGTH_META: Record<
  LengthTier,
  { label: string; short: string; badgeClass: string }
> = {
  short: {
    label: 'Короткий · Sprint',
    short: 'Короткий',
    badgeClass: 'bg-emerald-500/10 text-emerald-700 ring-emerald-500/25 dark:text-emerald-300',
  },
  medium: {
    label: 'Средний · Standard',
    short: 'Средний',
    badgeClass: 'bg-sky-500/10 text-sky-700 ring-sky-500/25 dark:text-sky-300',
  },
  long: {
    label: 'Длинный · Marathon',
    short: 'Длинный',
    badgeClass: 'bg-purple-500/10 text-purple-700 ring-purple-500/25 dark:text-purple-300',
  },
};

export function inferLengthTier(content: string, provided?: LengthTier): LengthTier {
  if (provided === 'short' || provided === 'medium' || provided === 'long') {
    return provided;
  }
  if (content.length <= 210) return 'short';
  if (content.length <= 430) return 'medium';
  return 'long';
}
