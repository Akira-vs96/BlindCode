-- 015: Optimize leaderboard DISTINCT ON, user best-runs lookup, and snippet filters
CREATE INDEX IF NOT EXISTS idx_typing_runs_user_best
  ON typing_runs (user_id, wpm DESC, accuracy DESC, created_at ASC);

CREATE INDEX IF NOT EXISTS idx_snippets_filters
  ON snippets (language, difficulty, length_tier, step_order);
