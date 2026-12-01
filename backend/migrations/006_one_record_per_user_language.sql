-- 006: Keep strictly 1 personal best record per (user_id, language) to save DB space
DELETE FROM typing_runs r
USING (
  SELECT id,
         ROW_NUMBER() OVER (
           PARTITION BY user_id, language
           ORDER BY wpm DESC, accuracy DESC, created_at ASC
         ) AS rn
  FROM typing_runs
) ranked
WHERE r.id = ranked.id AND ranked.rn > 1;

ALTER TABLE typing_runs
  DROP CONSTRAINT IF EXISTS uniq_typing_runs_user_language;

ALTER TABLE typing_runs
  ADD CONSTRAINT uniq_typing_runs_user_language UNIQUE (user_id, language);
