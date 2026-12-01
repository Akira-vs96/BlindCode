export const SUPPORTED_LANGUAGES = [
  'python',
  'js',
  'ts',
  'php',
  'go',
  'java',
  'csharp',
  'rust',
  'react',
  'html',
  'css',
  'sql',
  'mysql',
  'mongodb',
  'redis',
  'text_en',
  'text_ru',
  'text_kz',
] as const;

export type SupportedLanguage = (typeof SUPPORTED_LANGUAGES)[number];

export const SUPPORTED_CATEGORIES = ['code', 'ui', 'db', 'text'] as const;
export type SupportedCategory = (typeof SUPPORTED_CATEGORIES)[number];

export const SUPPORTED_DIFFICULTIES = ['easy', 'medium', 'hard', 'expert'] as const;
export type SupportedDifficulty = (typeof SUPPORTED_DIFFICULTIES)[number];
