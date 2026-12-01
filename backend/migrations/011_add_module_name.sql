-- 011: Add curriculum module_name to organize each 36-lesson track into structured learning stages
ALTER TABLE snippets
  ADD COLUMN IF NOT EXISTS module_name VARCHAR(80) NOT NULL DEFAULT '';

CREATE INDEX IF NOT EXISTS idx_snippets_lang_module_step
  ON snippets (language, step_order);

-- Assign module names to existing lessons (steps 1..20) by category and step_order
UPDATE snippets
SET module_name = CASE
  WHEN category = 'code' AND step_order BETWEEN 1 AND 6 THEN 'Модуль 1 · Основы синтаксиса и функций'
  WHEN category = 'code' AND step_order BETWEEN 7 AND 12 THEN 'Модуль 2 · Структуры данных и утилиты'
  WHEN category = 'code' AND step_order BETWEEN 13 AND 16 THEN 'Модуль 3 · Безопасность, БД и валидация'
  WHEN category = 'code' AND step_order BETWEEN 17 AND 20 THEN 'Модуль 4 · Конкурентность и API-интеграции'

  WHEN category = 'ui' AND step_order BETWEEN 1 AND 6 THEN 'Модуль 1 · Базовая вёрстка и компоненты'
  WHEN category = 'ui' AND step_order BETWEEN 7 AND 12 THEN 'Модуль 2 · Семантика, состояния и стили'
  WHEN category = 'ui' AND step_order BETWEEN 13 AND 16 THEN 'Модуль 3 · Доступность (A11y) и паттерны'
  WHEN category = 'ui' AND step_order BETWEEN 17 AND 20 THEN 'Модуль 4 · Продвинутый UI/UX и анимации'

  WHEN category = 'db' AND step_order BETWEEN 1 AND 6 THEN 'Модуль 1 · Базовые запросы и моделирование'
  WHEN category = 'db' AND step_order BETWEEN 7 AND 12 THEN 'Модуль 2 · Агрегации, JSON и индексы'
  WHEN category = 'db' AND step_order BETWEEN 13 AND 16 THEN 'Модуль 3 · Оконные функции и оптимизация'
  WHEN category = 'db' AND step_order BETWEEN 17 AND 20 THEN 'Модуль 4 · Транзакции, блокировки и масштаб'

  WHEN category = 'text' AND step_order BETWEEN 1 AND 6 THEN 'Модуль 1 · Постановка рук и базовый ритм'
  WHEN category = 'text' AND step_order BETWEEN 7 AND 12 THEN 'Модуль 2 · Спринты и IT-лексика'
  WHEN category = 'text' AND step_order BETWEEN 13 AND 16 THEN 'Модуль 3 · Инженерные тексты и точность'
  WHEN category = 'text' AND step_order BETWEEN 17 AND 20 THEN 'Модуль 4 · Длинные марафоны выносливости'
  ELSE 'Модуль 1 · Основы'
END
WHERE module_name = '';
