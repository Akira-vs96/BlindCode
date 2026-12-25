import { Router } from 'express';
import { z } from 'zod';
import { pool } from '../db/pool.js';
import {
  SUPPORTED_CATEGORIES,
  SUPPORTED_DIFFICULTIES,
  SUPPORTED_LANGUAGES,
  SUPPORTED_LENGTHS,
} from '../config/tracks.js';

export const snippetsRouter = Router();

const SNIPPETS_CACHE_TTL_MS = 10 * 60 * 1000;
const SNIPPETS_CACHE_MAX_KEYS = 64;

type SnippetRow = {
  id: string;
  slug: string;
  title: string;
  language: string;
  category: string;
  difficulty: string;
  lengthTier: string;
  moduleName: string;
  stepOrder: number;
  topic: string;
  summary: string;
  keyConcepts: string[];
  content: string;
};

const snippetsCache = new Map<string, { expiresAt: number; payload: { snippets: SnippetRow[] } }>();

const querySchema = z.object({
  category: z.enum(['all', ...SUPPORTED_CATEGORIES]).default('all'),
  language: z.enum(['all', ...SUPPORTED_LANGUAGES]).default('all'),
  difficulty: z.enum(['all', ...SUPPORTED_DIFFICULTIES]).default('all'),
  length: z.enum(['all', ...SUPPORTED_LENGTHS]).default('all'),
});

snippetsRouter.get('/', async (req, res, next) => {
  try {
    const parsed = querySchema.safeParse(req.query);
    if (!parsed.success) {
      res.status(400).json({ error: 'Invalid query parameters' });
      return;
    }

    const { category, language, difficulty, length } = parsed.data;
    const cacheKey = `${category}|${language}|${difficulty}|${length}`;
    const now = Date.now();
    const cached = snippetsCache.get(cacheKey);

    res.setHeader('Cache-Control', 'public, max-age=600, stale-while-revalidate=3600');
    if (cached && cached.expiresAt > now) {
      res.json(cached.payload);
      return;
    }

    const conditions: string[] = [];
    const params: unknown[] = [];

    if (category !== 'all') {
      params.push(category);
      conditions.push(`category = $${params.length}`);
    }
    if (language !== 'all') {
      params.push(language);
      conditions.push(`language = $${params.length}`);
    }
    if (difficulty !== 'all') {
      params.push(difficulty);
      conditions.push(`difficulty = $${params.length}`);
    }
    if (length !== 'all') {
      params.push(length);
      conditions.push(`length_tier = $${params.length}`);
    }

    const where = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
    const { rows } = await pool.query<SnippetRow>(
      `SELECT id, slug, title, language, category, difficulty,
              length_tier AS "lengthTier",
              module_name AS "moduleName",
              step_order AS "stepOrder", topic, summary, key_concepts AS "keyConcepts", content
       FROM snippets
       ${where}
       ORDER BY category, language, step_order ASC, title ASC`,
      params
    );

    const payload = { snippets: rows };
    if (snippetsCache.size >= SNIPPETS_CACHE_MAX_KEYS) {
      const oldestKey = snippetsCache.keys().next().value;
      if (oldestKey) snippetsCache.delete(oldestKey);
    }
    snippetsCache.set(cacheKey, { expiresAt: now + SNIPPETS_CACHE_TTL_MS, payload });

    res.json(payload);
  } catch (err) {
    next(err);
  }
});
