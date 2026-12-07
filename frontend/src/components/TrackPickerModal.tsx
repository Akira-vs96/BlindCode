import { useEffect, useMemo, useState } from 'react';
import { Check, Code2, Database, Globe, Layout, X } from 'lucide-react';
import { CATEGORIES, TRACKS } from '../lib/tracks';
import type { Category, Language, Snippet } from '../types';

interface TrackPickerModalProps {
  open: boolean;
  onClose: () => void;
  activeCategory: Category;
  activeLanguage: Language;
  snippets: Snippet[];
  completedSlugs: Set<string>;
  onSelectTrack: (category: Category, language: Language) => void;
}

function CategoryIcon({ category }: { category: Category }) {
  if (category === 'code') return <Code2 className="h-3.5 w-3.5" />;
  if (category === 'ui') return <Layout className="h-3.5 w-3.5" />;
  if (category === 'db') return <Database className="h-3.5 w-3.5" />;
  return <Globe className="h-3.5 w-3.5" />;
}

export function TrackPickerModal({
  open,
  onClose,
  activeCategory,
  activeLanguage,
  snippets,
  completedSlugs,
  onSelectTrack,
}: TrackPickerModalProps) {
  const [selectedCategory, setSelectedCategory] = useState<Category>(activeCategory);

  useEffect(() => {
    if (open) {
      setSelectedCategory(activeCategory);
    }
  }, [open, activeCategory]);

  useEffect(() => {
    if (!open) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        e.stopPropagation();
        onClose();
      }
    };
    window.addEventListener('keydown', onKeyDown, true);
    return () => window.removeEventListener('keydown', onKeyDown, true);
  }, [open, onClose]);

  const statsByLanguage = useMemo(() => {
    const map = new Map<string, { total: number; completed: number }>();
    for (const snip of snippets) {
      const current = map.get(snip.language) ?? { total: 0, completed: 0 };
      current.total += 1;
      if (completedSlugs.has(snip.slug)) {
        current.completed += 1;
      }
      map.set(snip.language, current);
    }
    return map;
  }, [snippets, completedSlugs]);

  const activeCategoryMeta = useMemo(
    () => CATEGORIES.find((c) => c.id === selectedCategory) ?? CATEGORIES[0],
    [selectedCategory],
  );

  const visibleTracks = useMemo(
    () => TRACKS.filter((t) => t.category === selectedCategory),
    [selectedCategory],
  );

  if (!open) return null;

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/60 p-3 backdrop-blur-sm sm:p-6"
      role="dialog"
      aria-modal="true"
      aria-label="Выбор языка и трека"
      onClick={onClose}
    >
      <div
        className="flex max-h-[88vh] w-full max-w-2xl flex-col overflow-hidden rounded-2xl border border-slate-300 bg-white shadow-2xl dark:border-white/[0.08] dark:bg-[#0e131d]"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="border-b border-slate-200 px-5 py-4 dark:border-white/[0.07] sm:px-6">
          <div className="flex items-start justify-between gap-4">
            <div>
              <h2 className="text-base font-bold text-slate-900 dark:text-slate-100 sm:text-lg">
                Выбор языка и трека
              </h2>
              <p className="mt-0.5 text-xs text-slate-600 dark:text-slate-400">
                18 направлений · от базового синтаксиса до продакшн-паттернов
              </p>
            </div>
            <button
              type="button"
              onClick={onClose}
              aria-label="Закрыть выбор трека"
              className="rounded-lg p-1.5 text-slate-500 transition hover:bg-slate-100 hover:text-slate-800 dark:text-slate-400 dark:hover:bg-white/[0.06] dark:hover:text-slate-200"
            >
              <X className="h-4 w-4" />
            </button>
          </div>

          <div className="mt-4 flex flex-wrap gap-1.5 rounded-xl bg-slate-200/80 p-1 ring-1 ring-slate-300/70 dark:bg-white/[0.04] dark:ring-0">
            {CATEGORIES.map((cat) => {
              const isSelected = cat.id === selectedCategory;
              return (
                <button
                  key={cat.id}
                  type="button"
                  onClick={() => setSelectedCategory(cat.id)}
                  className={`flex flex-1 items-center justify-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-semibold transition ${
                    isSelected
                      ? 'bg-white text-emerald-700 shadow-sm ring-1 ring-slate-300/80 dark:bg-emerald-500/15 dark:text-emerald-300 dark:ring-0'
                      : 'text-slate-700 hover:text-slate-950 dark:text-slate-400 dark:hover:text-slate-200'
                  }`}
                >
                  <CategoryIcon category={cat.id} />
                  <span className="whitespace-nowrap">{cat.label}</span>
                </button>
              );
            })}
          </div>

          <p className="mt-2.5 text-xs text-slate-600 dark:text-slate-400">
            {activeCategoryMeta.description}
          </p>
        </div>

        <div className="thin-scrollbar grid flex-1 grid-cols-1 gap-2.5 overflow-y-auto bg-slate-50/60 p-5 dark:bg-transparent sm:grid-cols-2 sm:px-6">
          {visibleTracks.map((track) => {
            const stats = statsByLanguage.get(track.id) ?? { total: 0, completed: 0 };
            const isActive = track.id === activeLanguage;
            const pct = stats.total > 0 ? Math.round((stats.completed / stats.total) * 100) : 0;

            return (
              <button
                key={track.id}
                type="button"
                onClick={() => {
                  onSelectTrack(selectedCategory, track.id);
                  onClose();
                }}
                className={`group flex flex-col justify-between rounded-xl border p-3.5 text-left transition ${
                  isActive
                    ? 'border-emerald-500 bg-emerald-50/80 shadow-sm ring-1 ring-emerald-500/30 dark:border-emerald-500/50 dark:bg-emerald-500/10'
                    : 'border-slate-300 bg-white shadow-sm hover:border-slate-400 hover:bg-slate-50 dark:border-white/[0.07] dark:bg-white/[0.02] dark:shadow-none dark:hover:border-white/[0.16] dark:hover:bg-white/[0.04]'
                }`}
              >
                <div>
                  <div className="flex items-center justify-between gap-2">
                    <span className="text-sm font-semibold text-slate-900 group-hover:text-emerald-700 dark:text-slate-100 dark:group-hover:text-emerald-300">
                      {track.label}
                    </span>
                    <div className="flex items-center gap-1.5">
                      <span className="font-mono text-[11px] tabular-nums text-slate-600 dark:text-slate-400">
                        {stats.completed}/{stats.total}
                      </span>
                      {isActive && (
                        <span className="flex h-4 w-4 items-center justify-center rounded-full bg-emerald-600 text-white dark:bg-emerald-500 dark:text-slate-950">
                          <Check className="h-2.5 w-2.5" />
                        </span>
                      )}
                    </div>
                  </div>
                  <p className="mt-1 line-clamp-2 text-xs leading-relaxed text-slate-600 dark:text-slate-400">
                    {track.hint}
                  </p>
                </div>

                <div className="mt-3 h-1 w-full overflow-hidden rounded-full bg-slate-200 dark:bg-white/[0.07]">
                  <div
                    className="h-full rounded-full bg-emerald-500 transition-all duration-300"
                    style={{ width: `${pct}%` }}
                  />
                </div>
              </button>
            );
          })}
        </div>
      </div>
    </div>
  );
}
