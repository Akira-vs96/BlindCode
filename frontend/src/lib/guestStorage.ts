import type { GameMode, Language, TypingRun, UserStats } from '../types';

const STORAGE_KEY = 'blindcode_guest_runs_v1';
const MAX_LOCAL_RUNS = 60;

export function loadGuestRuns(): TypingRun[] {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return [];
    const parsed = JSON.parse(raw);
    if (!Array.isArray(parsed)) return [];
    return (parsed as Array<Omit<TypingRun, 'language'> & { language: string }>).map((run) => ({
      ...run,
      language: (run.language === 'text' ? 'text_en' : run.language) as Language,
    }));
  } catch {
    return [];
  }
}

export function saveGuestRun(run: Omit<TypingRun, 'id' | 'createdAt' | 'source'>): TypingRun {
  const entry: TypingRun = {
    ...run,
    id: `local-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`,
    createdAt: new Date().toISOString(),
    source: 'local',
  };
  const existing = loadGuestRuns();
  const next = [entry, ...existing].slice(0, MAX_LOCAL_RUNS);
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(next));
  } catch {
    // Ignore storage quota errors
  }
  return entry;
}

export function clearGuestRuns(): void {
  try {
    localStorage.removeItem(STORAGE_KEY);
  } catch {
    // Ignore
  }
}

export function computeGuestStats(runs: TypingRun[]): UserStats {
  if (runs.length === 0) {
    return { totalRuns: 0, bestWpm: 0, avgWpm: 0, avgAccuracy: 0 };
  }
  const bestWpm = Math.max(...runs.map((r) => r.wpm));
  const avgWpm = Number((runs.reduce((acc, r) => acc + r.wpm, 0) / runs.length).toFixed(2));
  const avgAccuracy = Number(
    (runs.reduce((acc, r) => acc + r.accuracy, 0) / runs.length).toFixed(2)
  );
  return {
    totalRuns: runs.length,
    bestWpm,
    avgWpm,
    avgAccuracy,
  };
}

export function getBestGuestRun(
  runs: TypingRun[],
  language: Language | 'all',
  mode: GameMode | 'all'
): TypingRun | null {
  const filtered = runs.filter(
    (r) => (language === 'all' || r.language === language) && (mode === 'all' || r.mode === mode)
  );
  if (filtered.length === 0) return null;
  return filtered.reduce((best, curr) => {
    if (curr.wpm > best.wpm) return curr;
    if (curr.wpm === best.wpm && curr.accuracy > best.accuracy) return curr;
    return best;
  });
}
