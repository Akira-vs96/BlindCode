import express from 'express';
import cookieParser from 'cookie-parser';
import { env } from './config/env.js';
import { checkDatabaseHealth, pool } from './db/pool.js';
import { runMigrations } from './db/migrate.js';
import {
  helmetMiddleware,
  corsMiddleware,
  httpsRedirectMiddleware,
  generalRateLimiter,
} from './middleware/security.js';
import { authRouter } from './routes/auth.js';
import { snippetsRouter } from './routes/snippets.js';
import { runsRouter } from './routes/runs.js';
import { leaderboardRouter } from './routes/leaderboard.js';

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

app.get('/api/health', async (_req, res) => {
  const dbOk = await checkDatabaseHealth();
  res.status(dbOk ? 200 : 503).json({
    status: dbOk ? 'ok' : 'degraded',
    database: dbOk ? 'connected' : 'disconnected',
    timestamp: new Date().toISOString(),
  });
});

app.use('/api/auth', authRouter);
app.use('/api/snippets', snippetsRouter);
app.use('/api/runs', runsRouter);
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

async function bootstrap() {
  if (process.env.AUTO_MIGRATE === 'true') {
    await runMigrations();
  }

  const server = app.listen(env.PORT, '0.0.0.0', () => {
    console.log(`⚡ BlindCode API listening on port ${env.PORT} (${env.NODE_ENV})`);
  });

  const shutdown = (signal: string) => {
    console.log(`Received ${signal}, shutting down gracefully...`);
    server.close(() => {
      pool.end().finally(() => process.exit(0));
    });
  };

  process.on('SIGTERM', () => shutdown('SIGTERM'));
  process.on('SIGINT', () => shutdown('SIGINT'));
}

bootstrap().catch((err) => {
  console.error('❌ Failed to start BlindCode API:', err);
  process.exit(1);
});
