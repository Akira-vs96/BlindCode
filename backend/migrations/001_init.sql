-- BlindCode PostgreSQL Initial Schema (Neon & Docker PostgreSQL 16 compatible)
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  username VARCHAR(32) NOT NULL,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_users_username_lower
  ON users (LOWER(username));

CREATE TABLE IF NOT EXISTS snippets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug VARCHAR(64) NOT NULL UNIQUE,
  title VARCHAR(120) NOT NULL,
  language VARCHAR(16) NOT NULL CHECK (language IN ('js', 'php', 'sql', 'text')),
  difficulty VARCHAR(16) NOT NULL CHECK (difficulty IN ('easy', 'medium', 'hard')),
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_snippets_language_difficulty
  ON snippets (language, difficulty);

-- Only authenticated users can persist runs to PostgreSQL (user_id NOT NULL).
-- Guest runs stay strictly in browser localStorage and never hit this table.
CREATE TABLE IF NOT EXISTS typing_runs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  snippet_id UUID REFERENCES snippets(id) ON DELETE SET NULL,
  language VARCHAR(16) NOT NULL CHECK (language IN ('js', 'php', 'sql', 'text')),
  mode VARCHAR(24) NOT NULL DEFAULT 'standard' CHECK (mode IN ('standard', 'blind', 'sudden_death')),
  wpm NUMERIC(6, 2) NOT NULL CHECK (wpm >= 0 AND wpm <= 320),
  raw_wpm NUMERIC(6, 2) NOT NULL CHECK (raw_wpm >= 0 AND raw_wpm <= 400),
  accuracy NUMERIC(5, 2) NOT NULL CHECK (accuracy >= 0 AND accuracy <= 100),
  duration_ms INTEGER NOT NULL CHECK (duration_ms >= 1000 AND duration_ms <= 1800000),
  chars_correct INTEGER NOT NULL CHECK (chars_correct >= 0),
  chars_incorrect INTEGER NOT NULL CHECK (chars_incorrect >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_typing_runs_leaderboard
  ON typing_runs (language, mode, wpm DESC, accuracy DESC, created_at ASC);

CREATE INDEX IF NOT EXISTS idx_typing_runs_user_history
  ON typing_runs (user_id, created_at DESC);
