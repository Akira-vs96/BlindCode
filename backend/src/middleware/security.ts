import type { Request, Response, NextFunction } from 'express';
import helmet from 'helmet';
import cors from 'cors';
import rateLimit from 'express-rate-limit';
import { env } from '../config/env.js';

export const helmetMiddleware = helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'none'"],
      frameAncestors: ["'none'"],
      baseUri: ["'none'"],
    },
  },
  hsts: env.isProd
    ? {
        maxAge: 31536000,
        includeSubDomains: true,
        preload: true,
      }
    : false,
  referrerPolicy: { policy: 'strict-origin-when-cross-origin' },
  xFrameOptions: { action: 'deny' },
});

export function isOriginAllowed(origin: string, allowedList: string[]): boolean {
  for (const pattern of allowedList) {
    if (!pattern.includes('*')) {
      if (origin === pattern) return true;
      continue;
    }
    const escaped = pattern
      .replace(/[.+?^${}()|[\]\\]/g, '\\$&')
      .replace(/\*/g, '[a-zA-Z0-9-]*');
    if (new RegExp(`^${escaped}$`).test(origin)) {
      return true;
    }
  }
  return false;
}

export const corsMiddleware = cors({
  origin(origin, callback) {
    // Allow non-browser healthchecks / server-to-server calls without Origin
    if (!origin) {
      return callback(null, true);
    }
    if (isOriginAllowed(origin, env.corsOrigins)) {
      return callback(null, true);
    }
    return callback(new Error('CORS policy: origin not allowed'));
  },
  credentials: true,
  methods: ['GET', 'POST', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  maxAge: 600,
});

export function httpsRedirectMiddleware(req: Request, res: Response, next: NextFunction): void {
  if (!env.FORCE_HTTPS) {
    next();
    return;
  }
  const proto = req.headers['x-forwarded-proto'];
  const isHttps = req.secure || proto === 'https';
  if (!isHttps && req.path !== '/api/health' && req.path !== '/api/health/ready') {
    const host = req.headers.host;
    if (host) {
      res.redirect(301, `https://${host}${req.originalUrl}`);
      return;
    }
  }
  next();
}

export function noStoreMiddleware(_req: Request, res: Response, next: NextFunction): void {
  res.setHeader('Cache-Control', 'no-store');
  next();
}

export const generalRateLimiter = rateLimit({
  windowMs: 60 * 1000,
  limit: 120,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  skip: (req) => req.path === '/health' || req.path === '/health/ready',
  message: { error: 'Too many requests. Please slow down.' },
});

export const authRateLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 20,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: { error: 'Too many authentication attempts. Try again in 15 minutes.' },
});

export const runSubmitRateLimiter = rateLimit({
  windowMs: 60 * 1000,
  limit: 25,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: { error: 'Rate limit exceeded for submitting typing runs.' },
});

export const healthReadyRateLimiter = rateLimit({
  windowMs: 60 * 1000,
  limit: 10,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: { error: 'Too many readiness checks. Please slow down.' },
});
