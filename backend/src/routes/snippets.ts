import { Router } from 'express';
import { z } from 'zod';
import { pool } from '../db/pool.js';

export const snippetsRouter = Router();

const querySchema = z.object({
  language: z.enum(['all', 'js', 'php', 'sql', 'text']).default('all'),
  difficulty: z.enum(['all', 'easy', 'medium', 'hard']).default('all'),
});

snippetsRouter.get('/', async (req, res, next) => {
  try {
    const parsed = querySchema.safeParse(req.query);
    if (!parsed.success) {
      res.status(400).json({ error: 'Invalid query parameters' });
      return;
    }

    const { language, difficulty } = parsed.data;
    const conditions: string[] = [];
    const params: unknown[] = [];

    if (language !== 'all') {
      params.push(language);
      conditions.push(`language = $${params.length}`);
    }
    if (difficulty !== 'all') {
      params.push(difficulty);
      conditions.push(`difficulty = $${params.length}`);
    }

    const where = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
    const { rows } = await pool.query<{
      id: string;
      slug: string;
      title: string;
      language: string;
      difficulty: string;
      content: string;
    }>(
      `SELECT id, slug, title, language, difficulty, content
       FROM snippets
       ${where}
       ORDER BY language, difficulty, title`,
      params
    );

    res.json({ snippets: rows });
  } catch (err) {
    next(err);
  }
});
