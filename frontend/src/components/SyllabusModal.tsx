import { useEffect, useMemo, useState } from 'react';
import { X } from 'lucide-react';
import type { Difficulty, LengthTier, Snippet } from '../types';

interface SyllabusModalProps {
  open: boolean;
  onClose: () => void;
  trackLabel: string;
  trackDescription?: string;
  snippets: Snippet[];
  currentSlug: string;
  completedSlugs: Set<string>;
  onSelectLesson: (slug: string) => void;
}

const DIFF_LABELS: Record<Difficulty, { label: string; badgeClass: string }> = {
  easy: {
    label: 'Базовый',
    badgeClass:
      'border-emerald-300/70 bg-emerald-50 text-emerald-700 dark:border-emerald-500/30 dark:bg-emerald-500/10 dark:text-emerald-300',
  },
  medium: {
    label: 'Средний',
    badgeClass:
      'border-amber-300/70 bg-amber-50 text-amber-700 dark:border-amber-500/30 dark:bg-amber-500/10 dark:text-amber-300',
  },
  hard: {
    label: 'Сложный',
    badgeClass:
      'border-rose-300/70 bg-rose-50 text-rose-700 dark:border-rose-500/30 dark:bg-rose-500/10 dark:text-rose-300',
  },
  expert: {
    label: 'Эксперт',
    badgeClass:
      'border-purple-300/70 bg-purple-50 text-purple-700 dark:border-purple-500/30 dark:bg-purple-500/10 dark:text-purple-300',
  },
};

const LENGTH_LABELS: Record<LengthTier, string> = {
  short: 'Короткий',
  medium: 'Средний',
  long: 'Длинный',
};

interface ModuleBucket {
  name: string;
  items: Snippet[];
  completedCount: number;
}

export function SyllabusModal({
  open,
  onClose,
  trackLabel,
  trackDescription,
  snippets,
  currentSlug,
  completedSlugs,
  onSelectLesson,
}: SyllabusModalProps) {
  const [query, setQuery] = useState('');
  const [selectedModule, setSelectedModule] = useState<string>('all');

  useEffect(() => {
    if (!open) return;
    setQuery('');
    setSelectedModule('all');
  }, [open, trackLabel]);

  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        onClose();
      }
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [open, onClose]);

  const sortedSnippets = useMemo(
    () => [...snippets].sort((a, b) => a.stepOrder - b.stepOrder),
    [snippets],
  );

  const allModules = useMemo(() => {
    const map = new Map<string, Snippet[]>();
    for (const snip of sortedSnippets) {
      const mod = snip.moduleName?.trim() || 'Основные уроки';
      const list = map.get(mod) ?? [];
      list.push(snip);
      map.set(mod, list);
    }
    const buckets: ModuleBucket[] = [];
    for (const [name, items] of map.entries()) {
      buckets.push({
        name,
        items,
        completedCount: items.filter((it) => completedSlugs.has(it.slug)).length,
      });
    }
    return buckets;
  }, [sortedSnippets, completedSlugs]);

  const visibleModules = useMemo(() => {
    const q = query.trim().toLowerCase();
    return allModules
      .filter((m) => selectedModule === 'all' || m.name === selectedModule)
      .map((m) => {
        if (!q) return m;
        const filtered = m.items.filter(
          (s) =>
            s.title.toLowerCase().includes(q) ||
            s.topic.toLowerCase().includes(q) ||
            s.summary.toLowerCase().includes(q) ||
            s.keyConcepts.some((c) => c.toLowerCase().includes(q)),
        );
        return { ...m, items: filtered };
      })
      .filter((m) => m.items.length > 0);
  }, [allModules, selectedModule, query]);

  if (!open) return null;

  const totalCount = sortedSnippets.length;
  const completedCount = sortedSnippets.filter((s) => completedSlugs.has(s.slug)).length;
  const progressPct = totalCount > 0 ? Math.round((completedCount / totalCount) * 100) : 0;

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/60 p-3 backdrop-blur-sm sm:p-6"
      role="dialog"
      aria-modal="true"
      aria-label={`Карта курса ${trackLabel}`}
      onClick={onClose}
    >
      <div
        className="flex max-h-[90vh] w-full max-w-4xl flex-col overflow-hidden rounded-2xl border border-slate-300 bg-white shadow-2xl dark:border-white/[0.08] dark:bg-[#0e131d]"
        onClick={(e) => e.stopPropagation()}
      >
        {/* Header */}
        <div className="border-b border-slate-200 px-5 py-4 dark:border-white/[0.07] sm:px-6">
          <div className="flex items-start justify-between gap-4">
            <div>
              <div className="flex flex-wrap items-center gap-2">
                <span className="rounded-md bg-emerald-500/15 px-2 py-0.5 text-xs font-semibold text-emerald-700 dark:text-emerald-300">
                  Карта курса
                </span>
                <span className="text-xs text-slate-500 dark:text-slate-400">
                  {totalCount} уроков · {allModules.length} модулей
                </span>
              </div>
              <h2 className="mt-1 text-lg font-bold text-slate-900 dark:text-slate-100 sm:text-xl">
                {trackLabel}: от основ до внутренних механизмов
              </h2>
              {trackDescription && (
                <p className="mt-0.5 text-xs text-slate-600 dark:text-slate-400">
                  {trackDescription}
                </p>
              )}
            </div>
            <button
              type="button"
              onClick={onClose}
              aria-label="Закрыть карту курса"
              className="rounded-lg p-1.5 text-slate-400 transition hover:bg-slate-100 hover:text-slate-700 dark:hover:bg-white/[0.06] dark:hover:text-slate-200"
            >
              <X className="h-4 w-4" />
            </button>
          </div>

          {/* Progress Bar */}
          <div className="mt-3">
            <div className="mb-1 flex items-center justify-between text-xs">
              <span className="font-medium text-slate-700 dark:text-slate-300">
                Прогресс трека: {completedCount} / {totalCount}
              </span>
              <span className="font-mono font-semibold text-emerald-600 dark:text-emerald-400">
                {progressPct}%
              </span>
            </div>
            <div className="h-2 w-full overflow-hidden rounded-full bg-slate-200 dark:bg-slate-800">
              <div
                className="h-full rounded-full bg-emerald-500 transition-all duration-300"
                style={{ width: `${progressPct}%` }}
              />
            </div>
          </div>

          {/* Search & Module Filter */}
          <div className="mt-3 flex flex-col gap-2 sm:flex-row sm:items-center">
            <input
              type="text"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Поиск темы, механизма или ключевого слова..."
              className="w-full rounded-lg border border-slate-200 bg-slate-50 px-3 py-1.5 text-xs text-slate-800 placeholder:text-slate-400 focus:border-emerald-500 focus:outline-none dark:border-slate-700 dark:bg-slate-900 dark:text-slate-100 dark:placeholder:text-slate-500 sm:max-w-xs"
            />
            <div className="flex flex-wrap gap-1.5">
              <button
                type="button"
                onClick={() => setSelectedModule('all')}
                className={`rounded-md px-2.5 py-1 text-[11px] font-medium transition ${
                  selectedModule === 'all'
                    ? 'bg-emerald-600 text-white dark:bg-emerald-500 dark:text-slate-950'
                    : 'border border-slate-200 bg-slate-100 text-slate-600 hover:bg-slate-200 dark:border-slate-700 dark:bg-slate-800/80 dark:text-slate-300 dark:hover:bg-slate-800'
                }`}
              >
                Все модули
              </button>
              {allModules.map((mod, idx) => {
                const shortLabel = `М${idx + 1}`;
                const active = selectedModule === mod.name;
                return (
                  <button
                    key={mod.name}
                    type="button"
                    onClick={() => setSelectedModule(mod.name)}
                    title={mod.name}
                    className={`rounded-md px-2 py-1 text-[11px] font-medium transition ${
                      active
                        ? 'bg-emerald-600 text-white dark:bg-emerald-500 dark:text-slate-950'
                        : 'border border-slate-200 bg-slate-100 text-slate-600 hover:bg-slate-200 dark:border-slate-700 dark:bg-slate-800/80 dark:text-slate-300 dark:hover:bg-slate-800'
                    }`}
                  >
                    {shortLabel} ({mod.completedCount}/{mod.items.length})
                  </button>
                );
              })}
            </div>
          </div>
        </div>

        {/* Body */}
        <div className="thin-scrollbar flex-1 space-y-5 overflow-y-auto px-5 py-4 sm:px-6">
          {visibleModules.length === 0 ? (
            <div className="rounded-xl border border-dashed border-slate-300 p-8 text-center text-sm text-slate-500 dark:border-white/[0.1] dark:text-slate-400">
              По запросу «{query}» уроки не найдены.
            </div>
          ) : (
            visibleModules.map((mod) => (
              <section key={mod.name} className="space-y-2.5">
                <div className="sticky top-0 z-10 flex items-center justify-between rounded-lg border border-slate-200/80 bg-slate-100/95 px-3 py-2 backdrop-blur dark:border-white/[0.08] dark:bg-[#131926]/95">
                  <h3 className="text-xs font-bold tracking-wide text-slate-800 dark:text-slate-200 sm:text-sm">
                    {mod.name}
                  </h3>
                  <span className="font-mono text-xs text-slate-500 dark:text-slate-400">
                    {mod.completedCount} / {mod.items.length} пройдено
                  </span>
                </div>

                <div className="grid grid-cols-1 gap-2.5 md:grid-cols-2">
                  {mod.items.map((snip) => {
                    const isDone = completedSlugs.has(snip.slug);
                    const isCurrent = snip.slug === currentSlug;
                    const diffMeta = DIFF_LABELS[snip.difficulty];

                    return (
                      <button
                        key={snip.slug}
                        type="button"
                        onClick={() => {
                          onSelectLesson(snip.slug);
                          onClose();
                        }}
                        className={`group flex flex-col justify-between rounded-xl border p-3.5 text-left transition ${
                          isCurrent
                            ? 'border-emerald-500 bg-emerald-50/70 ring-1 ring-emerald-500/40 dark:border-emerald-500/70 dark:bg-emerald-500/10'
                            : isDone
                              ? 'border-emerald-300/70 bg-white hover:border-emerald-400 dark:border-emerald-500/30 dark:bg-slate-900/60 dark:hover:border-emerald-500/60'
                              : 'border-slate-200 bg-white hover:border-slate-400 hover:bg-slate-50 dark:border-slate-800 dark:bg-slate-900/50 dark:hover:border-slate-600 dark:hover:bg-slate-900'
                        }`}
                      >
                        <div>
                          <div className="flex items-start justify-between gap-2">
                            <div className="flex items-center gap-2">
                              <span className="rounded bg-slate-100 px-1.5 py-0.5 font-mono text-[11px] font-semibold text-slate-600 dark:bg-slate-800 dark:text-slate-300">
                                #{snip.stepOrder}
                              </span>
                              <span
                                className={`rounded border px-1.5 py-0.5 text-[10px] font-semibold ${diffMeta.badgeClass}`}
                              >
                                {diffMeta.label}
                              </span>
                              <span className="text-[10px] text-slate-500 dark:text-slate-400">
                                {LENGTH_LABELS[snip.lengthTier]} · {snip.content.length} симв.
                              </span>
                            </div>
                            <div className="flex shrink-0 items-center gap-1">
                              {isCurrent && (
                                <span className="rounded bg-emerald-600 px-1.5 py-0.5 text-[10px] font-semibold text-white dark:bg-emerald-500 dark:text-slate-950">
                                  Текущий
                                </span>
                              )}
                              {isDone && (
                                <span
                                  className="rounded bg-emerald-500/15 px-1.5 py-0.5 text-[10px] font-semibold text-emerald-700 dark:text-emerald-300"
                                  title="Урок пройден"
                                >
                                  ✓ Пройдено
                                </span>
                              )}
                            </div>
                          </div>

                          <div className="mt-2 text-sm font-semibold text-slate-900 group-hover:text-emerald-700 dark:text-slate-100 dark:group-hover:text-emerald-300">
                            {snip.title}
                          </div>
                          <div className="mt-0.5 text-[11px] font-medium text-sky-700 dark:text-sky-400">
                            {snip.topic}
                          </div>
                          <p className="mt-1 line-clamp-2 text-xs text-slate-600 dark:text-slate-400">
                            {snip.summary}
                          </p>
                        </div>

                        {snip.keyConcepts.length > 0 && (
                          <div className="mt-2.5 flex flex-wrap gap-1">
                            {snip.keyConcepts.slice(0, 4).map((concept) => (
                              <span
                                key={concept}
                                className="rounded bg-slate-100 px-1.5 py-0.5 font-mono text-[10px] text-slate-600 dark:bg-slate-800 dark:text-slate-300"
                              >
                                {concept}
                              </span>
                            ))}
                          </div>
                        )}
                      </button>
                    );
                  })}
                </div>
              </section>
            ))
          )}
        </div>
      </div>
    </div>
  );
}
