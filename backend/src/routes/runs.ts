import { Router } from 'express';
import { z } from 'zod';
import { pool } from '../db/pool.js';
import { requireAuth, type AuthenticatedRequest } from '../middleware/auth.js';
import { runSubmitRateLimiter } from '../middleware/security.js';
import { SUPPORTED_LANGUAGES } from '../config/tracks.js';
import { invalidateLeaderboardCache } from './leaderboard.js';

export const runsRouter = Router();

const submitRunSchema = z.object({
  snippetId: z.string().uuid().nullable().optional(),
  language: z.enum(SUPPORTED_LANGUAGES),
  mode: z.enum(['standard', 'blind', 'sudden_death']).default('standard'),
  durationMs: z.number().int().min(1000).max(1_800_000),
  charsCorrect: z.number().int().min(5).max(50_000),
  charsIncorrect: z.number().int().min(0).max(50_000),
});

export interface ComputedRunMetrics {
  computedWpm: number;
  computedRawWpm: number;
  computedAccuracy: number;
  plausible: boolean;
}

export function computeRunMetrics(input: {
  durationMs: number;
  charsCorrect: number;
  charsIncorrect: number;
}): ComputedRunMetrics {
  const totalTyped = input.charsCorrect + input.charsIncorrect;
  const minutes = input.durationMs / 60_000;
  const computedWpm = Number(((input.charsCorrect / 5) / minutes).toFixed(2));
  const computedRawWpm = Number(((totalTyped / 5) / minutes).toFixed(2));
  const computedAccuracy = Number(((input.charsCorrect / Math.max(1, totalTyped)) * 100).toFixed(2));
  const plausible = computedWpm <= 300 && computedRawWpm <= 380;
  return { computedWpm, computedRawWpm, computedAccuracy, plausible };
}

type RunRow = {
  id: string;
  language: string;
  mode: string;
  wpm: string;
  raw_wpm: string;
  accuracy: string;
  duration_ms: number;
  chars_correct: number;
  chars_incorrect: number;
  created_at: string;
};

const formatRun = (row: RunRow) => ({
  id: row.id,
  language: row.language,
  mode: row.mode,
  wpm: Number(row.wpm),
  rawWpm: Number(row.raw_wpm),
  accuracy: Number(row.accuracy),
  durationMs: row.duration_ms,
  charsCorrect: row.chars_correct,
  charsIncorrect: row.chars_incorrect,
  createdAt: row.created_at,
  source: 'cloud' as const,
});

// Authenticated users only — guest runs are strictly kept in localStorage and never stored in PostgreSQL
runsRouter.post('/', requireAuth, runSubmitRateLimiter, async (req: AuthenticatedRequest, res, next) => {
  try {
    const parsed = submitRunSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: parsed.error.issues[0]?.message ?? 'Invalid run payload' });
      return;
    }

    const { snippetId, language, mode, durationMs, charsCorrect, charsIncorrect } = parsed.data;
    const { computedWpm, computedRawWpm, computedAccuracy, plausible } = computeRunMetrics({
      durationMs,
      charsCorrect,
      charsIncorrect,
    });

    if (!plausible) {
      res.status(422).json({ error: 'Run rejected by anti-cheat sanity check (implausible WPM).' });
      return;
    }

    let verifiedSnippetId: string | null = null;
    if (snippetId) {
      const snippetRes = await pool.query<{ id: string; content: string; language: string }>(
        'SELECT id, content, language FROM snippets WHERE id = $1 LIMIT 1',
        [snippetId]
      );
      const snippet = snippetRes.rows[0];
      if (!snippet) {
        res.status(400).json({ error: 'Referenced snippet does not exist.' });
        return;
      }
      if (snippet.language !== language) {
        res.status(400).json({ error: 'Run language does not match referenced snippet.' });
        return;
      }
      if (
        charsCorrect > snippet.content.length * 2 + 50 ||
        charsCorrect + charsIncorrect > snippet.content.length * 4 + 100
      ) {
        res.status(422).json({ error: 'Character count exceeds snippet length.' });
        return;
      }
      verifiedSnippetId = snippet.id;
    }

    const userId = req.user!.sub;

    const existingRes = await pool.query<RunRow>(
      `SELECT id, language, mode, wpm, raw_wpm, accuracy, duration_ms, chars_correct, chars_incorrect, created_at
       FROM typing_runs
       WHERE user_id = $1 AND language = $2
       LIMIT 1`,
      [userId, language]
    );

    const existing = existingRes.rows[0];
    const previousBestWpm = existing ? Number(existing.wpm) : null;
    const isBetter =
      !existing ||
      computedWpm > Number(existing.wpm) ||
      (computedWpm === Number(existing.wpm) && computedAccuracy >= Number(existing.accuracy));

    if (!isBetter && existing) {
      res.status(200).json({
        run: formatRun(existing),
        isNewRecord: false,
        previousBestWpm,
      });
      return;
    }

    // Atomic conditional upsert prevents a slower concurrent run from overwriting a faster record
    const { rows } = await pool.query<RunRow>(
      `INSERT INTO typing_runs (
         user_id, snippet_id, language, mode,
         wpm, raw_wpm, accuracy, duration_ms,
         chars_correct, chars_incorrect
       )
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
       ON CONFLICT (user_id, language) DO UPDATE SET
         snippet_id = EXCLUDED.snippet_id,
         mode = EXCLUDED.mode,
         wpm = EXCLUDED.wpm,
         raw_wpm = EXCLUDED.raw_wpm,
         accuracy = EXCLUDED.accuracy,
         duration_ms = EXCLUDED.duration_ms,
         chars_correct = EXCLUDED.chars_correct,
         chars_incorrect = EXCLUDED.chars_incorrect,
         created_at = NOW()
       WHERE EXCLUDED.wpm > typing_runs.wpm
          OR (EXCLUDED.wpm = typing_runs.wpm AND EXCLUDED.accuracy >= typing_runs.accuracy)
       RETURNING id, language, mode, wpm, raw_wpm, accuracy, duration_ms, chars_correct, chars_incorrect, created_at`,
      [
        userId,
        verifiedSnippetId,
        language,
        mode,
        computedWpm,
        computedRawWpm,
        computedAccuracy,
        durationMs,
        charsCorrect,
        charsIncorrect,
      ]
    );

    if (rows.length === 0) {
      // Lost race against a faster concurrent run — fetch and return the winning record
      const currentBestRes = await pool.query<RunRow>(
        `SELECT id, language, mode, wpm, raw_wpm, accuracy, duration_ms, chars_correct, chars_incorrect, created_at
         FROM typing_runs
         WHERE user_id = $1 AND language = $2
         LIMIT 1`,
        [userId, language]
      );
      const currentBest = currentBestRes.rows[0];
      res.status(200).json({
        run: currentBest ? formatRun(currentBest) : null,
        isNewRecord: false,
        previousBestWpm: currentBest ? Number(currentBest.wpm) : previousBestWpm,
      });
      return;
    }

    invalidateLeaderboardCache();
    res.status(201).json({
      run: formatRun(rows[0]),
      isNewRecord: true,
      previousBestWpm,
    });
  } catch (err) {
    next(err);
  }
});

runsRouter.get('/me', requireAuth, async (req: AuthenticatedRequest, res, next) => {
  try {
    const userId = req.user!.sub;

    const [historyRes, statsRes] = await Promise.all([
      pool.query<RunRow & { snippet_title: string | null }>(
        `SELECT r.id, r.language, r.mode, r.wpm, r.raw_wpm, r.accuracy,
                r.duration_ms, r.chars_correct, r.chars_incorrect, r.created_at,
                s.title AS snippet_title
         FROM typing_runs r
         LEFT JOIN snippets s ON s.id = r.snippet_id
         WHERE r.user_id = $1
         ORDER BY r.wpm DESC, r.accuracy DESC, r.created_at DESC
         LIMIT 50`,
        [userId]
      ),
      pool.query<{
        total_runs: string;
        best_wpm: string | null;
        avg_wpm: string | null;
        avg_accuracy: string | null;
      }>(
        `SELECT
           COUNT(*)::text AS total_runs,
           MAX(wpm)::text AS best_wpm,
           ROUND(AVG(wpm), 2)::text AS avg_wpm,
           ROUND(AVG(accuracy), 2)::text AS avg_accuracy
         FROM typing_runs
         WHERE user_id = $1`,
        [userId]
      ),
    ]);

    const stats = statsRes.rows[0];
    res.json({
      stats: {
        totalRuns: Number(stats?.total_runs ?? 0),
        bestWpm: stats?.best_wpm ? Number(stats.best_wpm) : 0,
        avgWpm: stats?.avg_wpm ? Number(stats.avg_wpm) : 0,
        avgAccuracy: stats?.avg_accuracy ? Number(stats.avg_accuracy) : 0,
      },
      runs: historyRes.rows.map((row) => ({
        id: row.id,
        language: row.language,
        mode: row.mode,
        wpm: Number(row.wpm),
        rawWpm: Number(row.raw_wpm),
        accuracy: Number(row.accuracy),
        durationMs: row.duration_ms,
        charsCorrect: row.chars_correct,
        charsIncorrect: row.chars_incorrect,
        snippetTitle: row.snippet_title ?? 'Custom Snippet',
        createdAt: row.created_at,
        source: 'cloud',
      })),
    });
  } catch (err) {
    next(err);
  }
});
