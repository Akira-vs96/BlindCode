export type Language = 'js' | 'php' | 'sql' | 'text';
export type Difficulty = 'easy' | 'medium' | 'hard';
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
  difficulty: Difficulty;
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
