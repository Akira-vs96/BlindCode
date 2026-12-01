const COMPLETED_LESSONS_KEY = 'blindcode_completed_lessons_v1';

export function loadCompletedLessons(): string[] {
  try {
    const raw = localStorage.getItem(COMPLETED_LESSONS_KEY);
    if (!raw) return [];
    const parsed: unknown = JSON.parse(raw);
    if (!Array.isArray(parsed)) return [];
    return parsed.filter((item): item is string => typeof item === 'string' && item.length > 0);
  } catch {
    return [];
  }
}

export function markLessonCompleted(slug: string): string[] {
  const existing = loadCompletedLessons();
  if (existing.includes(slug)) {
    return existing;
  }
  const updated = [...existing, slug];
  try {
    localStorage.setItem(COMPLETED_LESSONS_KEY, JSON.stringify(updated));
  } catch {
    // Ignore storage quota / private mode failures
  }
  return updated;
}

export function clearCompletedLessons(): void {
  try {
    localStorage.removeItem(COMPLETED_LESSONS_KEY);
  } catch {
    // Ignore storage failures
  }
}
