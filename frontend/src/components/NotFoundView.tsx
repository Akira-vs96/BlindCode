interface NotFoundViewProps {
  onGoHome: () => void;
}

export function NotFoundView({ onGoHome }: NotFoundViewProps) {
  return (
    <div className="flex min-h-[60vh] items-center justify-center py-8">
      <div className="w-full max-w-md space-y-5 rounded-2xl border border-slate-300 bg-white p-8 text-center shadow-sm dark:border-white/[0.08] dark:bg-[#0e131d]/90">
        <p className="font-mono text-5xl font-bold tracking-tight text-emerald-600 tabular-nums dark:text-emerald-400">
          404
        </p>
        <div className="space-y-1.5">
          <h1 className="text-xl font-bold text-slate-900 dark:text-white">
            Страница не найдена
          </h1>
          <p className="text-xs leading-relaxed text-slate-600 dark:text-slate-400">
            Такого маршрута в BlindCode нет. Проверьте адрес или вернитесь в тренажёр слепой печати.
          </p>
        </div>
        <button
          type="button"
          onClick={onGoHome}
          className="inline-flex items-center justify-center rounded-xl bg-emerald-500 px-5 py-2.5 text-xs font-semibold text-white transition hover:bg-emerald-600 dark:text-obsidian-950 dark:hover:bg-emerald-400"
        >
          Вернуться в тренажёр
        </button>
      </div>
    </div>
  );
}
