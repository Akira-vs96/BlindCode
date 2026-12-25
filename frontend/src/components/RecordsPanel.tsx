import { Cloud, HardDrive, Trash2, Gauge, Target, Flame, Trophy } from 'lucide-react';
import { getTrackMeta } from '../lib/tracks';
import type { TypingRun, User, UserStats } from '../types';

interface RecordsPanelProps {
  user: User | null;
  stats: UserStats;
  runs: TypingRun[];
  onClearLocal: () => void;
  onOpenAuth: () => void;
  onStartTraining?: () => void;
}

export function RecordsPanel({
  user,
  stats,
  runs,
  onClearLocal,
  onOpenAuth,
  onStartTraining,
}: RecordsPanelProps) {
  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-slate-300 bg-white p-4 shadow-sm dark:border-white/[0.08] dark:bg-[#0e131d]/90">
        <div className="flex items-center gap-3">
          <div
            className={`flex h-10 w-10 items-center justify-center rounded-xl ring-1 ${
              user
                ? 'bg-emerald-500/15 text-emerald-700 ring-emerald-500/35 dark:text-emerald-400'
                : 'bg-sky-500/15 text-sky-700 ring-sky-500/35 dark:text-sky-400'
            }`}
          >
            {user ? <Cloud className="h-5 w-5" /> : <HardDrive className="h-5 w-5" />}
          </div>
          <div>
            <h2 className="text-base font-bold text-slate-900 dark:text-white">
              {user ? `Рекорды ${user.username}` : 'Локальные рекорды гостя'}
            </h2>
            <p className="text-xs text-slate-600 dark:text-slate-400">
              {user
                ? 'Хранится 1 лучший рекорд на каждый из 18 треков в вашем облачном профиле'
                : 'Хранится 1 лучший рекорд на трек локально в браузере'}
            </p>
          </div>
        </div>

        <div className="flex items-center gap-2">
          {!user && runs.length > 0 && (
            <button
              onClick={onClearLocal}
              className="flex items-center gap-1.5 rounded-xl border border-rose-500/30 bg-rose-500/10 px-3 py-2 text-xs font-medium text-rose-700 transition hover:bg-rose-500/20 dark:text-rose-300"
            >
              <Trash2 className="h-3.5 w-3.5" />
              Очистить локальные
            </button>
          )}
          {!user && (
            <button
              onClick={onOpenAuth}
              className="rounded-xl bg-emerald-500 px-3.5 py-2 text-xs font-semibold text-white transition hover:bg-emerald-600 dark:text-obsidian-950 dark:hover:bg-emerald-400"
            >
              Войти для глобального топа
            </button>
          )}
        </div>
      </div>

      <div className="grid grid-cols-2 gap-3 tabular-nums sm:grid-cols-4">
        <div className="rounded-2xl border border-slate-300 bg-white p-4 shadow-sm dark:border-white/[0.08] dark:bg-[#0e131d]/90">
          <div className="mb-1 flex items-center gap-1.5 text-xs text-slate-600 dark:text-slate-400">
            <Flame className="h-3.5 w-3.5 text-amber-500 dark:text-amber-400" />
            Лучший WPM
          </div>
          <div className="font-mono text-2xl font-bold text-emerald-700 dark:text-emerald-400">
            {Math.round(stats.bestWpm)}
          </div>
        </div>
        <div className="rounded-2xl border border-slate-300 bg-white p-4 shadow-sm dark:border-white/[0.08] dark:bg-[#0e131d]/90">
          <div className="mb-1 flex items-center gap-1.5 text-xs text-slate-600 dark:text-slate-400">
            <Gauge className="h-3.5 w-3.5 text-sky-600 dark:text-sky-400" />
            Средний WPM
          </div>
          <div className="font-mono text-2xl font-bold text-slate-900 dark:text-white">
            {Math.round(stats.avgWpm)}
          </div>
        </div>
        <div className="rounded-2xl border border-slate-300 bg-white p-4 shadow-sm dark:border-white/[0.08] dark:bg-[#0e131d]/90">
          <div className="mb-1 flex items-center gap-1.5 text-xs text-slate-600 dark:text-slate-400">
            <Target className="h-3.5 w-3.5 text-emerald-600 dark:text-emerald-400" />
            Средняя точность
          </div>
          <div className="font-mono text-2xl font-bold text-slate-900 dark:text-white">
            {stats.avgAccuracy.toFixed(1)}%
          </div>
        </div>
        <div className="rounded-2xl border border-slate-300 bg-white p-4 shadow-sm dark:border-white/[0.08] dark:bg-[#0e131d]/90">
          <div className="mb-1 flex items-center gap-1.5 text-xs text-slate-600 dark:text-slate-400">
            <Trophy className="h-3.5 w-3.5 text-purple-600 dark:text-purple-400" />
            Треков с рекордом
          </div>
          <div className="font-mono text-2xl font-bold text-slate-900 dark:text-white">
            {runs.length} <span className="text-sm font-normal text-slate-500 dark:text-slate-400">/ 18</span>
          </div>
        </div>
      </div>

      <div className="overflow-hidden rounded-2xl border border-slate-300 bg-white shadow-sm dark:border-white/[0.08] dark:bg-[#0e131d]/90">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead className="border-b border-slate-200 bg-slate-100 text-[11px] uppercase tracking-wider text-slate-600 dark:border-white/[0.07] dark:bg-white/[0.02] dark:text-slate-400">
              <tr>
                <th className="px-4 py-3">Язык / Направление</th>
                <th className="px-4 py-3">Сниппет рекорда</th>
                <th className="px-4 py-3">Режим</th>
                <th className="px-4 py-3 text-right">Рекорд WPM</th>
                <th className="px-4 py-3 text-right">Точность</th>
                <th className="px-4 py-3 text-right">Обновлён</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200/70 font-mono text-xs tabular-nums dark:divide-white/[0.06]">
              {runs.length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-4 py-10 text-center font-sans text-slate-500 dark:text-slate-400">
                    <p>Завершите забег на любом языке — ваш персональный рекорд появится здесь!</p>
                    {onStartTraining && (
                      <button
                        type="button"
                        onClick={onStartTraining}
                        className="mt-3 rounded-xl bg-emerald-500 px-4 py-2 text-xs font-semibold text-white transition hover:bg-emerald-600 dark:text-obsidian-950 dark:hover:bg-emerald-400"
                      >
                        Начать тренировку
                      </button>
                    )}
                  </td>
                </tr>
              ) : (
                runs.map((run) => (
                  <tr key={run.id} className="hover:bg-slate-50 dark:hover:bg-slate-800/30">
                    <td className="px-4 py-3 font-sans text-xs font-semibold text-slate-900 dark:text-white">
                      {getTrackMeta(run.language).label}
                    </td>
                    <td className="px-4 py-3 font-sans font-medium text-slate-600 dark:text-slate-300">
                      {run.snippetTitle}
                    </td>
                    <td className="px-4 py-3 text-slate-500 dark:text-slate-400">{run.mode}</td>
                    <td className="px-4 py-3 text-right font-bold text-emerald-600 dark:text-emerald-400">
                      {Math.round(run.wpm)}
                    </td>
                    <td className="px-4 py-3 text-right text-slate-700 dark:text-slate-200">
                      {run.accuracy.toFixed(1)}%
                    </td>
                    <td className="px-4 py-3 text-right text-slate-500">
                      {new Date(run.createdAt).toLocaleString('ru-RU', {
                        day: '2-digit',
                        month: '2-digit',
                        hour: '2-digit',
                        minute: '2-digit',
                      })}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
