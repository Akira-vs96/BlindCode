-- 007: Add length_tier (short / medium / long) for Sprint, Standard, and Marathon typing modes
ALTER TABLE snippets
  ADD COLUMN IF NOT EXISTS length_tier VARCHAR(16) NOT NULL DEFAULT 'medium';

ALTER TABLE snippets DROP CONSTRAINT IF EXISTS snippets_length_tier_check;

ALTER TABLE snippets
  ADD CONSTRAINT snippets_length_tier_check CHECK (
    length_tier IN ('short', 'medium', 'long')
  );

UPDATE snippets
SET length_tier = CASE
  WHEN char_length(content) <= 210 THEN 'short'
  WHEN char_length(content) <= 430 THEN 'medium'
  ELSE 'long'
END;

CREATE INDEX IF NOT EXISTS idx_snippets_full_filter
  ON snippets (category, language, difficulty, length_tier, step_order);
