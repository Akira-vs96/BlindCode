import { Router } from 'express';
import { z } from 'zod';
import { pool } from '../db/pool.js';
import {
  DUMMY_PASSWORD_HASH,
  hashPassword,
  verifyPassword,
  signAuthToken,
} from '../security/crypto.js';
import {
  optionalAuth,
  setAuthCookie,
  clearAuthCookie,
  type AuthenticatedRequest,
} from '../middleware/auth.js';
import { authRateLimiter } from '../middleware/security.js';

export const authRouter = Router();

const registerSchema = z.object({
  username: z
    .string()
    .trim()
    .min(3, 'Username must be at least 3 characters')
    .max(24, 'Username must be at most 24 characters')
    .regex(/^[a-zA-Z0-9_-]+$/, 'Only letters, numbers, underscores, and hyphens allowed'),
  password: z
    .string()
    .min(8, 'Password must be at least 8 characters')
    .max(128, 'Password is too long'),
});

const loginSchema = z.object({
  username: z.string().trim().min(1).max(24),
  password: z.string().min(1).max(128),
});

authRouter.post('/register', authRateLimiter, async (req, res, next) => {
  try {
    const parsed = registerSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: parsed.error.issues[0]?.message ?? 'Invalid input' });
      return;
    }

    const { username, password } = parsed.data;
    const existing = await pool.query(
      'SELECT id FROM users WHERE LOWER(username) = LOWER($1) LIMIT 1',
      [username]
    );

    if (existing.rowCount && existing.rowCount > 0) {
      res.status(409).json({ error: 'Username is already taken' });
      return;
    }

    const passwordHash = await hashPassword(password);
    let rows: Array<{ id: string; username: string; created_at: string }>;
    try {
      const insertRes = await pool.query<{ id: string; username: string; created_at: string }>(
        `INSERT INTO users (username, password_hash)
         VALUES ($1, $2)
         RETURNING id, username, created_at`,
        [username, passwordHash]
      );
      rows = insertRes.rows;
    } catch (insertErr) {
      if ((insertErr as { code?: string })?.code === '23505') {
        res.status(409).json({ error: 'Username is already taken' });
        return;
      }
      throw insertErr;
    }

    const user = rows[0];
    const token = signAuthToken({ sub: user.id, username: user.username });
    setAuthCookie(res, token);

    res.status(201).json({
      user: {
        id: user.id,
        username: user.username,
        createdAt: user.created_at,
      },
    });
  } catch (err) {
    next(err);
  }
});

authRouter.post('/login', authRateLimiter, async (req, res, next) => {
  try {
    const parsed = loginSchema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: 'Invalid username or password' });
      return;
    }

    const { username, password } = parsed.data;
    const { rows } = await pool.query<{
      id: string;
      username: string;
      password_hash: string;
      created_at: string;
    }>(
      `SELECT id, username, password_hash, created_at
       FROM users
       WHERE LOWER(username) = LOWER($1)
       LIMIT 1`,
      [username]
    );

    const user = rows[0];
    if (!user) {
      // Constant-time mitigation against username enumeration via response latency
      await verifyPassword(password, DUMMY_PASSWORD_HASH);
      res.status(401).json({ error: 'Invalid username or password' });
      return;
    }

    const valid = await verifyPassword(password, user.password_hash);
    if (!valid) {
      res.status(401).json({ error: 'Invalid username or password' });
      return;
    }

    const token = signAuthToken({ sub: user.id, username: user.username });
    setAuthCookie(res, token);

    res.json({
      user: {
        id: user.id,
        username: user.username,
        createdAt: user.created_at,
      },
    });
  } catch (err) {
    next(err);
  }
});

authRouter.post('/logout', (_req, res) => {
  clearAuthCookie(res);
  res.json({ ok: true });
});

authRouter.get('/me', optionalAuth, async (req: AuthenticatedRequest, res, next) => {
  try {
    if (!req.user) {
      res.json({ user: null });
      return;
    }

    const { rows } = await pool.query<{ id: string; username: string; created_at: string }>(
      'SELECT id, username, created_at FROM users WHERE id = $1 LIMIT 1',
      [req.user.sub]
    );

    if (!rows[0]) {
      clearAuthCookie(res);
      res.json({ user: null });
      return;
    }

    res.json({
      user: {
        id: rows[0].id,
        username: rows[0].username,
        createdAt: rows[0].created_at,
      },
    });
  } catch (err) {
    next(err);
  }
});
