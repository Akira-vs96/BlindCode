import type {
  GameMode,
  Language,
  LeaderboardEntry,
  Snippet,
  TypingRun,
  User,
  UserStats,
} from '../types';

const API_BASE = (import.meta.env.VITE_API_URL as string | undefined)?.replace(/\/$/, '') || '/api';
const TRANSIENT_STATUSES = new Set([502, 503, 504]);
const WAKE_BANNER_DELAY_MS = 2500;

export class ApiError extends Error {
  status: number;
  isTransient: boolean;

  constructor(message: string, status: number, isTransient = false) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.isTransient = isTransient;
  }
}

let activeRequests = 0;
let waking = false;
let wakeTimer: ReturnType<typeof setTimeout> | null = null;
const wakeListeners = new Set<(isWaking: boolean) => void>();

function notifyWakeListeners() {
  wakeListeners.forEach((cb) => cb(waking));
}

function beginTrackedRequest() {
  activeRequests += 1;
  if (activeRequests === 1 && !waking && !wakeTimer) {
    wakeTimer = setTimeout(() => {
      wakeTimer = null;
      if (activeRequests > 0) {
        waking = true;
        notifyWakeListeners();
      }
    }, WAKE_BANNER_DELAY_MS);
  }
}

function endTrackedRequest() {
  activeRequests = Math.max(0, activeRequests - 1);
  if (activeRequests === 0) {
    if (wakeTimer) {
      clearTimeout(wakeTimer);
      wakeTimer = null;
    }
    if (waking) {
      waking = false;
      notifyWakeListeners();
    }
  }
}

export function subscribeServerWaking(listener: (isWaking: boolean) => void): () => void {
  wakeListeners.add(listener);
  listener(waking);
  return () => {
    wakeListeners.delete(listener);
  };
}

export function _resetWakeTrackerForTests() {
  activeRequests = 0;
  waking = false;
  if (wakeTimer) {
    clearTimeout(wakeTimer);
    wakeTimer = null;
  }
  notifyWakeListeners();
}

function sleep(ms: number) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

async function fetchWithRetry(url: string, options: RequestInit, path: string): Promise<Response> {
  const method = (options.method || 'GET').toUpperCase();
  const isIdempotent = method === 'GET' || method === 'HEAD';
  const isAuthBootstrap = path === '/auth/login' || path === '/auth/register';
  const maxRetries = isIdempotent ? 2 : isAuthBootstrap ? 1 : 0;

  let attempt = 0;
  while (true) {
    try {
      const res = await fetch(url, options);
      if (TRANSIENT_STATUSES.has(res.status) && attempt < maxRetries) {
        attempt += 1;
        await sleep(attempt === 1 ? 1500 : 3000);
        continue;
      }
      return res;
    } catch {
      if (isIdempotent && attempt < maxRetries) {
        attempt += 1;
        await sleep(attempt === 1 ? 1500 : 3000);
        continue;
      }
      throw new ApiError(
        'Не удалось связаться с сервером. Возможно, он просыпается после паузы.',
        0,
        true
      );
    }
  }
}

export async function request<T>(path: string, options: RequestInit = {}): Promise<T> {
  beginTrackedRequest();
  try {
    const res = await fetchWithRetry(
      `${API_BASE}${path}`,
      {
        ...options,
        credentials: 'include',
        headers: {
          'Content-Type': 'application/json',
          ...(options.headers ?? {}),
        },
      },
      path
    );

    if (!res.ok) {
      if (TRANSIENT_STATUSES.has(res.status)) {
        throw new ApiError(
          'Сервер просыпается после паузы. Повторите через несколько секунд.',
          res.status,
          true
        );
      }
      if (res.status === 429) {
        throw new ApiError(
          'Слишком много запросов. Подождите немного и попробуйте снова.',
          429,
          false
        );
      }
      const data = await res.json().catch(() => ({}));
      throw new ApiError(
        typeof data.error === 'string' ? data.error : `Ошибка запроса (${res.status})`,
        res.status,
        false
      );
    }

    return (await res.json().catch(() => ({}))) as T;
  } finally {
    endTrackedRequest();
  }
}

export const api = {
  getMe: () => request<{ user: User | null }>('/auth/me'),

  register: (username: string, password: string) =>
    request<{ user: User }>('/auth/register', {
      method: 'POST',
      body: JSON.stringify({ username, password }),
    }),

  login: (username: string, password: string) =>
    request<{ user: User }>('/auth/login', {
      method: 'POST',
      body: JSON.stringify({ username, password }),
    }),

  logout: () =>
    request<{ ok: boolean }>('/auth/logout', {
      method: 'POST',
    }),

  getSnippets: (language: Language | 'all' = 'all', difficulty: string = 'all') =>
    request<{ snippets: Snippet[] }>(
      `/snippets?language=${encodeURIComponent(language)}&difficulty=${encodeURIComponent(difficulty)}`
    ),

  submitRun: (payload: {
    snippetId: string | null;
    language: Language;
    mode: GameMode;
    durationMs: number;
    charsCorrect: number;
    charsIncorrect: number;
  }) =>
    request<{ run: TypingRun; isNewRecord: boolean; previousBestWpm: number | null }>('/runs', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  getMyRuns: () => request<{ stats: UserStats; runs: TypingRun[] }>('/runs/me'),

  getLeaderboard: (language: Language | 'all', mode: GameMode | 'all') =>
    request<{ entries: LeaderboardEntry[] }>(
      `/leaderboard?language=${encodeURIComponent(language)}&mode=${encodeURIComponent(mode)}&limit=25`
    ),
};
