import { Router } from 'express';
import { z } from 'zod';
import { pool } from '../db/pool.js';
import { SUPPORTED_LANGUAGES } from '../config/tracks.js';

export const leaderboardRouter = Router();

const LEADERBOARD_CACHE_TTL_MS = 15 * 1000;
const LEADERBOARD_CACHE_MAX_KEYS = 64;

type LeaderboardPayload = {
  entries: Array<{
    rank: number;
    id: string;
    username: string;
    language: string;
    mode: string;
    wpm: number;
    rawWpm: number;
    accuracy: number;
    durationMs: number;
    createdAt: string;
    isLocal: boolean;
  }>;
};

const leaderboardCache = new Map<string, { expiresAt: number; payload: LeaderboardPayload }>();

export function invalidateLeaderboardCache(): void {
  leaderboardCache.clear();
}

const leaderboardQuerySchema = z.object({
  language: z.enum(['all', ...SUPPORTED_LANGUAGES]).default('all'),
  mode: z.enum(['all', 'standard', 'blind', 'sudden_death']).default('all'),
  limit: z.coerce.number().int().min(1).max(50).default(25),
});

leaderboardRouter.get('/', async (req, res, next) => {
  try {
    const parsed = leaderboardQuerySchema.safeParse(req.query);
    if (!parsed.success) {
      res.status(400).json({ error: 'Invalid leaderboard filters' });
      return;
    }

    const { language, mode, limit } = parsed.data;
    const cacheKey = `${language}|${mode}|${limit}`;
    const now = Date.now();
    const cached = leaderboardCache.get(cacheKey);

    res.setHeader('Cache-Control', 'public, max-age=15, stale-while-revalidate=60');
    if (cached && cached.expiresAt > now) {
      res.json(cached.payload);
      return;
    }

    const conditions: string[] = [];
    const params: unknown[] = [];

    if (language !== 'all') {
      params.push(language);
      conditions.push(`r.language = $${params.length}`);
    }
    if (mode !== 'all') {
      params.push(mode);
      conditions.push(`r.mode = $${params.length}`);
    }

    const where = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
    params.push(limit);
    const limitParam = `$${params.length}`;

    // PostgreSQL DISTINCT ON picks each user's single best run for the selected filter
    const { rows } = await pool.query<{
      id: string;
      username: string;
      language: string;
      mode: string;
      wpm: string;
      raw_wpm: string;
      accuracy: string;
      duration_ms: number;
      created_at: string;
    }>(
      `WITH best_per_user AS (
         SELECT DISTINCT ON (r.user_id)
           r.id,
           u.username,
           r.language,
           r.mode,
           r.wpm,
           r.raw_wpm,
           r.accuracy,
           r.duration_ms,
           r.created_at
         FROM typing_runs r
         JOIN users u ON u.id = r.user_id
         ${where}
         ORDER BY r.user_id, r.wpm DESC, r.accuracy DESC, r.created_at ASC
       )
       SELECT *
       FROM best_per_user
       ORDER BY wpm DESC, accuracy DESC, created_at ASC
       LIMIT ${limitParam}`,
      params
    );

    const payload: LeaderboardPayload = {
      entries: rows.map((row, idx) => ({
        rank: idx + 1,
        id: row.id,
        username: row.username,
        language: row.language,
        mode: row.mode,
        wpm: Number(row.wpm),
        rawWpm: Number(row.raw_wpm),
        accuracy: Number(row.accuracy),
        durationMs: row.duration_ms,
        createdAt: row.created_at,
        isLocal: false,
      })),
    };

    if (leaderboardCache.size >= LEADERBOARD_CACHE_MAX_KEYS) {
      const oldestKey = leaderboardCache.keys().next().value;
      if (oldestKey) leaderboardCache.delete(oldestKey);
    }
    leaderboardCache.set(cacheKey, { expiresAt: now + LEADERBOARD_CACHE_TTL_MS, payload });

    res.json(payload);
  } catch (err) {
    next(err);
  }
});
