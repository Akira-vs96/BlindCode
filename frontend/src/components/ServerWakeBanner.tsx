import { useEffect, useState } from 'react';
import { subscribeServerWaking } from '../lib/api';

export function ServerWakeBanner() {
  const [waking, setWaking] = useState(false);

  useEffect(() => {
    return subscribeServerWaking(setWaking);
  }, []);

  if (!waking) return null;

  return (
    <div
      role="status"
      aria-live="polite"
      className="fixed left-1/2 top-3 z-[90] max-w-[calc(100vw-1.5rem)] -translate-x-1/2 px-3"
    >
      <div className="flex items-center gap-2.5 rounded-full border border-emerald-500/35 bg-white/95 px-4 py-2 text-xs font-medium text-slate-900 shadow-lg backdrop-blur-md dark:bg-[#0e131d]/95 dark:text-slate-100">
        <span className="relative flex h-2 w-2 shrink-0">
          <span className="absolute inline-flex h-full w-full animate-ping rounded-full bg-emerald-500 opacity-75 motion-reduce:animate-none" />
          <span className="relative inline-flex h-2 w-2 rounded-full bg-emerald-500" />
        </span>
        <span className="truncate">
          Сервер просыпается после паузы — обычно это занимает 10–30 секунд
        </span>
      </div>
    </div>
  );
}
