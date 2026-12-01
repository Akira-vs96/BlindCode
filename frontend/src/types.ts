export type Category = 'code' | 'ui' | 'db' | 'text';

export type Language =
  | 'python'
  | 'js'
  | 'ts'
  | 'php'
  | 'go'
  | 'java'
  | 'csharp'
  | 'rust'
  | 'react'
  | 'html'
  | 'css'
  | 'sql'
  | 'mysql'
  | 'mongodb'
  | 'redis'
  | 'text_en'
  | 'text_ru'
  | 'text_kz';

export type Difficulty = 'easy' | 'medium' | 'hard' | 'expert';
export type LengthTier = 'short' | 'medium' | 'long';
export type GameMode = 'standard' | 'blind' | 'sudden_death';

export interface User {
  id: string;
  username: string;
  createdAt: string;
}

export interface Snippet {
  id: string;
  slug: string;
  title: string;
  language: Language;
  category: Category;
  difficulty: Difficulty;
  lengthTier: LengthTier;
  moduleName?: string;
  stepOrder: number;
  topic: string;
  summary: string;
  keyConcepts: string[];
  content: string;
}

export interface TypingRun {
  id: string;
  language: Language;
  mode: GameMode;
  wpm: number;
  rawWpm: number;
  accuracy: number;
  durationMs: number;
  charsCorrect: number;
  charsIncorrect: number;
  snippetTitle: string;
  createdAt: string;
  source: 'cloud' | 'local';
}

export interface UserStats {
  totalRuns: number;
  bestWpm: number;
  avgWpm: number;
  avgAccuracy: number;
}

export interface RunSaveOutcome {
  isNewRecord: boolean;
  previousBestWpm: number | null;
}

export interface LeaderboardEntry {
  rank: number;
  id: string;
  username: string;
  language: Language;
  mode: GameMode;
  wpm: number;
  rawWpm: number;
  accuracy: number;
  durationMs: number;
  createdAt: string;
  isLocal: boolean;
}
