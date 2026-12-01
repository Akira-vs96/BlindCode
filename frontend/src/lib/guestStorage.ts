import type { GameMode, Language, TypingRun, UserStats } from '../types';

const STORAGE_KEY = 'blindcode_guest_runs_v1';

function isBetterRun(candidate: TypingRun, current: TypingRun): boolean {
  if (candidate.wpm !== current.wpm) {
    return candidate.wpm > current.wpm;
  }
  return candidate.accuracy >= current.accuracy;
}

export function loadGuestRuns(): TypingRun[] {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return [];
    const parsed = JSON.parse(raw);
    if (!Array.isArray(parsed)) return [];

    // Keep strictly 1 best record per language even for older localStorage payloads
    const bestByLang = new Map<Language, TypingRun>();
    for (const item of parsed as Array<Omit<TypingRun, 'language'> & { language: string }>) {
      const lang = (item.language === 'text' ? 'text_en' : item.language) as Language;
      const normalized: TypingRun = { ...item, language: lang };
      const existing = bestByLang.get(lang);
      if (!existing || isBetterRun(normalized, existing)) {
        bestByLang.set(lang, normalized);
      }
    }

    return Array.from(bestByLang.values()).sort((a, b) =>
      b.wpm !== a.wpm ? b.wpm - a.wpm : b.accuracy - a.accuracy
    );
  } catch {
    return [];
  }
}

export function saveGuestRun(run: Omit<TypingRun, 'id' | 'createdAt' | 'source'>): {
  run: TypingRun;
  isNewRecord: boolean;
  previousBestWpm: number | null;
} {
  const existingAll = loadGuestRuns();
  const prevBest = existingAll.find((r) => r.language === run.language) ?? null;

  const candidate: TypingRun = {
    ...run,
    id: `local-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`,
    createdAt: new Date().toISOString(),
    source: 'local',
  };

  if (prevBest && !isBetterRun(candidate, prevBest)) {
    return {
      run: prevBest,
      isNewRecord: false,
      previousBestWpm: prevBest.wpm,
    };
  }

  const next = [candidate, ...existingAll.filter((r) => r.language !== run.language)].sort((a, b) =>
    b.wpm !== a.wpm ? b.wpm - a.wpm : b.accuracy - a.accuracy
  );

  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(next));
  } catch {
    // Ignore storage quota errors
  }

  return {
    run: candidate,
    isNewRecord: true,
    previousBestWpm: prevBest ? prevBest.wpm : null,
  };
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
