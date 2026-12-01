import { Database, HardDrive, Trash2, Gauge, Target, Flame, History } from 'lucide-react';
import { getTrackMeta } from '../lib/tracks';
import type { TypingRun, User, UserStats } from '../types';

interface RecordsPanelProps {
  user: User | null;
  stats: UserStats;
  runs: TypingRun[];
  onClearLocal: () => void;
  onOpenAuth: () => void;
}

export function RecordsPanel({
  user,
  stats,
  runs,
  onClearLocal,
  onOpenAuth,
}: RecordsPanelProps) {
  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-slate-800/80 bg-obsidian-900/70 p-4">
        <div className="flex items-center gap-3">
          <div
            className={`flex h-10 w-10 items-center justify-center rounded-xl ring-1 ${
              user
                ? 'bg-emerald-500/15 text-emerald-400 ring-emerald-500/30'
                : 'bg-sky-500/15 text-sky-400 ring-sky-500/30'
            }`}
          >
            {user ? <Database className="h-5 w-5" /> : <HardDrive className="h-5 w-5" />}
          </div>
          <div>
            <h2 className="text-base font-bold text-white">
              {user ? `Рекорды ${user.username}` : 'Локальные рекорды гостя'}
            </h2>
            <p className="text-xs text-slate-400">
              {user
                ? 'Синхронизировано с Neon PostgreSQL'
                : 'Хранятся только в вашем браузере (localStorage) · в БД не отправляются'}
            </p>
          </div>
        </div>

        <div className="flex items-center gap-2">
          {!user && runs.length > 0 && (
            <button
              onClick={onClearLocal}
              className="flex items-center gap-1.5 rounded-xl border border-rose-500/30 bg-rose-500/10 px-3 py-2 text-xs font-medium text-rose-300 transition hover:bg-rose-500/20"
            >
              <Trash2 className="h-3.5 w-3.5" />
              Очистить локальные
            </button>
          )}
          {!user && (
            <button
              onClick={onOpenAuth}
              className="rounded-xl bg-emerald-500 px-3.5 py-2 text-xs font-semibold text-obsidian-950 transition hover:bg-emerald-400"
            >
              Войти для глобального топа
            </button>
          )}
        </div>
      </div>

      <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        <div className="rounded-2xl border border-slate-800/80 bg-obsidian-900/60 p-4">
          <div className="mb-1 flex items-center gap-1.5 text-xs text-slate-400">
            <Flame className="h-3.5 w-3.5 text-amber-400" />
            Лучший WPM
          </div>
          <div className="font-mono text-2xl font-bold text-emerald-400">
            {Math.round(stats.bestWpm)}
          </div>
        </div>
        <div className="rounded-2xl border border-slate-800/80 bg-obsidian-900/60 p-4">
          <div className="mb-1 flex items-center gap-1.5 text-xs text-slate-400">
            <Gauge className="h-3.5 w-3.5 text-sky-400" />
            Средний WPM
          </div>
          <div className="font-mono text-2xl font-bold text-white">
            {Math.round(stats.avgWpm)}
          </div>
        </div>
        <div className="rounded-2xl border border-slate-800/80 bg-obsidian-900/60 p-4">
          <div className="mb-1 flex items-center gap-1.5 text-xs text-slate-400">
            <Target className="h-3.5 w-3.5 text-emerald-400" />
            Точность
          </div>
          <div className="font-mono text-2xl font-bold text-white">
            {stats.avgAccuracy.toFixed(1)}%
          </div>
        </div>
        <div className="rounded-2xl border border-slate-800/80 bg-obsidian-900/60 p-4">
          <div className="mb-1 flex items-center gap-1.5 text-xs text-slate-400">
            <History className="h-3.5 w-3.5 text-purple-400" />
            Забегов
          </div>
          <div className="font-mono text-2xl font-bold text-white">{stats.totalRuns}</div>
        </div>
      </div>

      <div className="overflow-hidden rounded-2xl border border-slate-800/80 bg-obsidian-900/60">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead className="border-b border-slate-800 bg-obsidian-950/80 text-[11px] uppercase tracking-wider text-slate-400">
              <tr>
                <th className="px-4 py-3">Сниппет</th>
                <th className="px-4 py-3">Язык</th>
                <th className="px-4 py-3">Режим</th>
                <th className="px-4 py-3 text-right">WPM</th>
                <th className="px-4 py-3 text-right">Точность</th>
                <th className="px-4 py-3 text-right">Дата</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-800/60 font-mono text-xs">
              {runs.length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-4 py-10 text-center font-sans text-slate-400">
                    Завершите свой первый забег в тренажёре — результат появится здесь!
                  </td>
                </tr>
              ) : (
                runs.map((run) => (
                  <tr key={run.id} className="hover:bg-slate-800/30">
                    <td className="px-4 py-3 font-sans font-medium text-slate-200">
                      {run.snippetTitle}
                    </td>
                    <td className="px-4 py-3 font-sans text-xs text-slate-300">
                      {getTrackMeta(run.language).label}
                    </td>
                    <td className="px-4 py-3 text-slate-400">{run.mode}</td>
                    <td className="px-4 py-3 text-right font-bold text-emerald-400">
                      {Math.round(run.wpm)}
                    </td>
                    <td className="px-4 py-3 text-right text-slate-200">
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
