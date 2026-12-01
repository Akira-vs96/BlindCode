import type { Snippet } from '../types';

export const FALLBACK_SNIPPETS: Snippet[] = [
  {
    id: '00000000-0000-0000-0000-000000000001',
    slug: 'js-debounce-hook',
    title: 'Debounce Utility',
    language: 'js',
    difficulty: 'easy',
    content: `export function debounce(fn, delay = 250) {\n  let timer = null;\n  return (...args) => {\n    clearTimeout(timer);\n    timer = setTimeout(() => fn(...args), delay);\n  };\n}`,
  },
  {
    id: '00000000-0000-0000-0000-000000000002',
    slug: 'php-rate-limiter',
    title: 'Token Bucket Guard',
    language: 'php',
    difficulty: 'easy',
    content: `<?php\nfunction checkLimit(array &$bucket, int $max = 60): bool {\n    $now = time();\n    $bucket = array_filter($bucket, fn($ts) => $now - $ts < 60);\n    if (count($bucket) >= $max) {\n        return false;\n    }\n    $bucket[] = $now;\n    return true;\n}`,
  },
  {
    id: '00000000-0000-0000-0000-000000000003',
    slug: 'pg-top-leaderboard',
    title: 'PostgreSQL Top WPM per User',
    language: 'sql',
    difficulty: 'easy',
    content: `SELECT DISTINCT ON (u.id)\n  u.username,\n  r.wpm,\n  r.accuracy,\n  r.created_at\nFROM typing_runs r\nJOIN users u ON u.id = r.user_id\nWHERE r.language = 'js'\nORDER BY u.id, r.wpm DESC, r.accuracy DESC;`,
  },
  {
    id: '00000000-0000-0000-0000-000000000004',
    slug: 'text-flow-state',
    title: 'Flow State & Muscle Memory',
    language: 'text',
    difficulty: 'easy',
    content: `Touch typing turns the keyboard into an invisible bridge between thought and execution. When your fingers stop searching for keys, your mind stays focused on architecture, clarity, and rhythm.`,
  },
];
