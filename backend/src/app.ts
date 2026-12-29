import express from 'express';
import cookieParser from 'cookie-parser';
import { env } from './config/env.js';
import { checkDatabaseHealth } from './db/pool.js';
import {
  helmetMiddleware,
  corsMiddleware,
  httpsRedirectMiddleware,
  generalRateLimiter,
  healthReadyRateLimiter,
  noStoreMiddleware,
} from './middleware/security.js';
import { authRouter } from './routes/auth.js';
import { snippetsRouter } from './routes/snippets.js';
import { runsRouter } from './routes/runs.js';
import { leaderboardRouter } from './routes/leaderboard.js';

export function createApp() {
  const app = express();

  if (env.TRUST_PROXY || env.isProd) {
    app.set('trust proxy', 1);
  }

  app.disable('x-powered-by');
  app.use(httpsRedirectMiddleware);
  app.use(helmetMiddleware);
  app.use(corsMiddleware);
  app.use(cookieParser());
  app.use(express.json({ limit: '16kb' }));
  app.use('/api', generalRateLimiter);

  // Lightweight liveness probe that does NOT query or wake Neon Postgres
  app.get('/api/health', (_req, res) => {
    res.setHeader('Cache-Control', 'no-store');
    res.status(200).json({
      status: 'ok',
      timestamp: new Date().toISOString(),
    });
  });

  // Readiness probe verifying PostgreSQL connectivity (rate-limited to avoid waking Neon)
  app.get('/api/health/ready', healthReadyRateLimiter, async (_req, res) => {
    res.setHeader('Cache-Control', 'no-store');
    const dbOk = await checkDatabaseHealth();
    res.status(dbOk ? 200 : 503).json({
      status: dbOk ? 'ok' : 'degraded',
      database: dbOk ? 'connected' : 'disconnected',
      timestamp: new Date().toISOString(),
    });
  });

  app.use('/api/auth', noStoreMiddleware, authRouter);
  app.use('/api/snippets', snippetsRouter);
  app.use('/api/runs', noStoreMiddleware, runsRouter);
  app.use('/api/leaderboard', leaderboardRouter);

  app.use((_req, res) => {
    res.status(404).json({ error: 'Not found' });
  });

  app.use(
    (
      err: Error,
      _req: express.Request,
      res: express.Response,
      _next: express.NextFunction
    ) => {
      if (err.message.startsWith('CORS policy')) {
        res.status(403).json({ error: 'Origin not allowed by CORS policy' });
        return;
      }
      console.error('Unhandled API error:', err);
      res.status(500).json({ error: 'Internal server error' });
    }
  );

  return app;
}
