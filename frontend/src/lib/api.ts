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

async function request<T>(path: string, options: RequestInit = {}): Promise<T> {
  const res = await fetch(`${API_BASE}${path}`, {
    ...options,
    credentials: 'include',
    headers: {
      'Content-Type': 'application/json',
      ...(options.headers ?? {}),
    },
  });

  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    throw new Error(typeof data.error === 'string' ? data.error : `Request failed (${res.status})`);
  }
  return data as T;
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
