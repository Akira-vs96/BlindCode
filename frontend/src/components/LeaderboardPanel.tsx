import { useCallback, useEffect, useRef, useState } from 'react';
import { Trophy, RefreshCw, Sparkles, Cloud, HardDrive } from 'lucide-react';
import { api } from '../lib/api';
import { getBestGuestRun } from '../lib/guestStorage';
import { CATEGORIES, TRACKS, getTrackMeta } from '../lib/tracks';
import { CustomSelect, type SelectGroup, type SelectOption } from './CustomSelect';
import type { GameMode, Language, LeaderboardEntry, TypingRun, User } from '../types';

interface LeaderboardPanelProps {
  user: User | null;
  guestRuns: TypingRun[];
  refreshKey: number;
}

const MODE_OPTIONS: Array<{ value: GameMode | 'all'; label: string }> = [
  { value: 'all', label: 'Все режимы' },
  { value: 'standard', label: 'Standard' },
  { value: 'blind', label: 'Blind' },
  { value: 'sudden_death', label: 'Sudden Death' },
];

export function LeaderboardPanel({ user, guestRuns, refreshKey }: LeaderboardPanelProps) {
  const [language, setLanguage] = useState<Language | 'all'>('all');
  const [mode, setMode] = useState<GameMode | 'all'>('all');
  const [entries, setEntries] = useState<LeaderboardEntry[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const requestIdRef = useRef(0);

  const fetchBoard = useCallback(async () => {
    const currentReqId = ++requestIdRef.current;
    setLoading(true);
    setError(null);
    try {
      const data = await api.getLeaderboard(language, mode);
      if (requestIdRef.current === currentReqId) {
        setEntries(data.entries);
      }
    } catch (err) {
      if (requestIdRef.current === currentReqId) {
        setError(err instanceof Error ? err.message : 'Не удалось загрузить таблицу рекордов');
        setEntries([]);
      }
    } finally {
      if (requestIdRef.current === currentReqId) {
        setLoading(false);
      }
    }
  }, [language, mode]);

  useEffect(() => {
    void fetchBoard();
  }, [fetchBoard, refreshKey]);

  // If playing as guest, virtually merge local best run into the leaderboard view (never sent to DB!)
  const mergedEntries: LeaderboardEntry[] = (() => {
    if (user) return entries;
    const bestLocal = getBestGuestRun(guestRuns, language, mode);
    if (!bestLocal) return entries;

    const guestEntry: LeaderboardEntry = {
      rank: 0,
      id: bestLocal.id,
      username: 'Вы (Гость · локально)',
      language: bestLocal.language,
      mode: bestLocal.mode,
      wpm: bestLocal.wpm,
      rawWpm: bestLocal.rawWpm,
      accuracy: bestLocal.accuracy,
      durationMs: bestLocal.durationMs,
      createdAt: bestLocal.createdAt,
      isLocal: true,
    };

    return [...entries, guestEntry]
      .sort((a, b) => (b.wpm !== a.wpm ? b.wpm - a.wpm : b.accuracy - a.accuracy))
      .map((item, idx) => ({ ...item, rank: idx + 1 }));
  })();

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-slate-300 bg-white p-4 shadow-sm dark:border-white/[0.08] dark:bg-[#0e131d]/90">
        <div className="flex items-center gap-3">
          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-amber-500/15 text-amber-600 ring-1 ring-amber-500/35 dark:text-amber-400">
            <Trophy className="h-5 w-5" />
          </div>
          <div>
            <h2 className="text-base font-bold text-slate-900 dark:text-white">Таблица рекордов</h2>
            <p className="text-xs text-slate-600 dark:text-slate-400">
              Облачный рейтинг игроков + ваш локальный рекорд в режиме гостя
            </p>
          </div>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <CustomSelect
            value={language}
            onChange={(val) => setLanguage(val as Language | 'all')}
            searchable
            searchPlaceholder="Поиск языка..."
            ariaLabel="Фильтр по языку"
            className="w-48"
            menuWidthClass="w-64"
            groups={[
              {
                label: '',
                options: [{ value: 'all', label: 'Все языки и треки', badge: '18' }],
              },
              ...CATEGORIES.map(
                (cat): SelectGroup => ({
                  label: cat.label,
                  options: TRACKS.filter((t) => t.category === cat.id).map((track) => ({
                    value: track.id,
                    label: track.label,
                    badge: track.shortLabel,
                  })),
                })
              ),
            ]}
          />

          <CustomSelect
            value={mode}
            onChange={(val) => setMode(val as GameMode | 'all')}
            ariaLabel="Фильтр по режиму"
            className="w-40"
            menuWidthClass="w-48"
            options={MODE_OPTIONS.map(
              (opt): SelectOption => ({
                value: opt.value,
                label: opt.label,
              })
            )}
          />

          <button
            onClick={fetchBoard}
            className="flex items-center gap-1.5 rounded-xl border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-slate-800 shadow-sm transition hover:border-slate-400 hover:bg-slate-50 dark:border-white/[0.08] dark:bg-white/[0.04] dark:text-slate-300 dark:shadow-none dark:hover:border-white/[0.16] dark:hover:text-white"
          >
            <RefreshCw className={`h-3.5 w-3.5 ${loading ? 'animate-spin' : ''}`} />
            Обновить
          </button>
        </div>
      </div>

      {!user && (
        <div className="flex items-center gap-2.5 rounded-xl border border-sky-500/35 bg-sky-500/10 px-4 py-3 text-xs text-sky-950 dark:border-sky-500/25 dark:text-sky-200">
          <HardDrive className="h-4 w-4 shrink-0 text-sky-700 dark:text-sky-400" />
          <span>
            Вы играете как <strong>Гость</strong>: ваш лучший результат виден в списке с меткой{' '}
            <strong>LOCAL</strong> и хранится только в этом браузере.
          </span>
        </div>
      )}

      {error && (
        <div className="rounded-xl border border-rose-500/40 bg-rose-500/10 px-4 py-3 text-xs text-rose-800 dark:border-rose-500/30 dark:text-rose-300">
          {error}
        </div>
      )}

      <div className="overflow-hidden rounded-2xl border border-slate-300 bg-white shadow-sm dark:border-white/[0.08] dark:bg-[#0e131d]/90">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead className="border-b border-slate-200 bg-slate-100 text-[11px] uppercase tracking-wider text-slate-600 dark:border-white/[0.07] dark:bg-white/[0.02] dark:text-slate-400">
              <tr>
                <th className="px-4 py-3">#</th>
                <th className="px-4 py-3">Игрок</th>
                <th className="px-4 py-3">Язык</th>
                <th className="px-4 py-3">Режим</th>
                <th className="px-4 py-3 text-right">WPM</th>
                <th className="px-4 py-3 text-right">Точность</th>
                <th className="px-4 py-3 text-right">Источник</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200/70 font-mono text-xs tabular-nums dark:divide-white/[0.06]">
              {loading && mergedEntries.length === 0 ? (
                Array.from({ length: 4 }).map((_, idx) => (
                  <tr key={idx} className="animate-pulse motion-reduce:animate-none">
                    <td className="px-4 py-3.5"><div className="h-4 w-6 rounded bg-slate-200 dark:bg-white/[0.08]" /></td>
                    <td className="px-4 py-3.5"><div className="h-4 w-28 rounded bg-slate-200 dark:bg-white/[0.08]" /></td>
                    <td className="px-4 py-3.5"><div className="h-4 w-20 rounded bg-slate-200 dark:bg-white/[0.08]" /></td>
                    <td className="px-4 py-3.5"><div className="h-4 w-16 rounded bg-slate-200 dark:bg-white/[0.08]" /></td>
                    <td className="px-4 py-3.5 text-right"><div className="ml-auto h-4 w-10 rounded bg-slate-200 dark:bg-white/[0.08]" /></td>
                    <td className="px-4 py-3.5 text-right"><div className="ml-auto h-4 w-12 rounded bg-slate-200 dark:bg-white/[0.08]" /></td>
                    <td className="px-4 py-3.5 text-right"><div className="ml-auto h-4 w-14 rounded bg-slate-200 dark:bg-white/[0.08]" /></td>
                  </tr>
                ))
              ) : mergedEntries.length === 0 ? (
                <tr>
                  <td colSpan={7} className="px-4 py-10 text-center font-sans text-slate-500 dark:text-slate-400">
                    <p>Пока нет рекордов для выбранного фильтра. Станьте первым!</p>
                    {(language !== 'all' || mode !== 'all') && (
                      <button
                        type="button"
                        onClick={() => {
                          setLanguage('all');
                          setMode('all');
                        }}
                        className="mt-3 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs font-medium text-slate-800 transition hover:bg-slate-50 dark:border-white/10 dark:bg-white/[0.04] dark:text-slate-200 dark:hover:bg-white/[0.08]"
                      >
                        Сбросить фильтры
                      </button>
                    )}
                  </td>
                </tr>
              ) : (
                mergedEntries.map((entry) => {
                  const isMe = user && entry.username === user.username && !entry.isLocal;
                  return (
                    <tr
                      key={entry.id}
                      className={`transition ${
                        entry.isLocal
                          ? 'bg-sky-500/10 hover:bg-sky-500/15'
                          : isMe
                            ? 'bg-emerald-500/10 hover:bg-emerald-500/15'
                            : 'hover:bg-slate-50 dark:hover:bg-slate-800/30'
                      }`}
                    >
                      <td className="px-4 py-3 font-bold">
                        {entry.rank === 1 ? (
                          <span className="text-amber-500 dark:text-amber-400">🥇 1</span>
                        ) : entry.rank === 2 ? (
                          <span className="text-slate-500 dark:text-slate-300">🥈 2</span>
                        ) : entry.rank === 3 ? (
                          <span className="text-orange-500 dark:text-orange-400">🥉 3</span>
                        ) : (
                          <span className="text-slate-500">{entry.rank}</span>
                        )}
                      </td>
                      <td className="px-4 py-3 font-sans font-semibold text-slate-900 dark:text-white">
                        <span className="flex items-center gap-2">
                          {entry.username}
                          {entry.isLocal && (
                            <span className="inline-flex items-center gap-1 rounded-md bg-sky-500/15 px-1.5 py-0.5 font-mono text-[10px] text-sky-700 ring-1 ring-sky-500/30 dark:bg-sky-500/20 dark:text-sky-300">
                              <Sparkles className="h-2.5 w-2.5" />
                              LOCAL
                            </span>
                          )}
                        </span>
                      </td>
                      <td className="px-4 py-3 font-sans text-xs font-medium text-slate-700 dark:text-slate-300">
                        {getTrackMeta(entry.language).label}
                      </td>
                      <td className="px-4 py-3 text-slate-500 dark:text-slate-400">{entry.mode}</td>
                      <td className="px-4 py-3 text-right text-sm font-bold text-emerald-600 dark:text-emerald-400">
                        {Math.round(entry.wpm)}
                      </td>
                      <td className="px-4 py-3 text-right text-slate-700 dark:text-slate-200">
                        {entry.accuracy.toFixed(1)}%
                      </td>
                      <td className="px-4 py-3 text-right">
                        {entry.isLocal ? (
                          <span className="inline-flex items-center gap-1 text-[11px] text-sky-600 dark:text-sky-300">
                            <HardDrive className="h-3 w-3" /> Браузер
                          </span>
                        ) : (
                          <span className="inline-flex items-center gap-1 text-[11px] text-emerald-600 dark:text-emerald-400/80">
                            <Cloud className="h-3 w-3" /> Облако
                          </span>
                        )}
                      </td>
                    </tr>
                  );
                })
              )}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
