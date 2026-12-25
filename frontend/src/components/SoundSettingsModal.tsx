import { useEffect } from 'react';
import { Volume2, VolumeX, Check, AlertCircle, X, Sliders } from 'lucide-react';
import {
  HIT_SOUND_OPTIONS,
  MISS_SOUND_OPTIONS,
  playKeySound,
  type HitSoundId,
  type MissSoundId,
  type SoundPrefs,
} from '../lib/sound';

interface SoundSettingsModalProps {
  prefs: SoundPrefs;
  onChange: (next: SoundPrefs) => void;
  onClose: () => void;
}

export function SoundSettingsModal({ prefs, onChange, onClose }: SoundSettingsModalProps) {
  function selectHitSound(hitSound: HitSoundId) {
    const next: SoundPrefs = { ...prefs, enabled: true, hitSound };
    onChange(next);
    playKeySound('hit', next);
  }

  function selectMissSound(missSound: MissSoundId) {
    const next: SoundPrefs = { ...prefs, enabled: true, missSound };
    onChange(next);
    playKeySound('miss', next);
  }

  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [onClose]);

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-label="Настройка звуков клавиатуры"
      onClick={onClose}
      className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/60 p-4 backdrop-blur-sm"
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="thin-scrollbar relative max-h-[90vh] w-full max-w-2xl overflow-y-auto rounded-2xl border border-slate-300 bg-white p-6 shadow-2xl dark:border-white/[0.08] dark:bg-[#0e131d]"
      >
        <button
          type="button"
          onClick={onClose}
          className="absolute right-4 top-4 rounded-lg p-1.5 text-slate-400 transition hover:bg-slate-100 hover:text-slate-700 dark:hover:bg-white/[0.06] dark:hover:text-slate-100"
          aria-label="Закрыть настройки звука"
        >
          <X className="h-5 w-5" />
        </button>

        <div className="mb-5 flex items-center gap-3">
          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-emerald-500/15 text-emerald-600 ring-1 ring-emerald-500/30 dark:text-emerald-400">
            <Sliders className="h-5 w-5" />
          </div>
          <div>
            <h2 className="text-lg font-bold text-slate-900 dark:text-white">
              Настройка звуков клавиатуры
            </h2>
            <p className="text-xs text-slate-500 dark:text-slate-400">
              Кликните по любому варианту, чтобы сразу услышать его и сохранить
            </p>
          </div>
        </div>

        {/* Enable & Volume */}
        <div className="mb-5 flex flex-wrap items-center justify-between gap-4 rounded-xl border border-slate-200 bg-slate-50 p-3.5 dark:border-slate-800 dark:bg-obsidian-950/70">
          <button
            type="button"
            onClick={() => onChange({ ...prefs, enabled: !prefs.enabled })}
            className={`flex items-center gap-2 rounded-xl px-3.5 py-2 text-xs font-semibold transition ${
              prefs.enabled
                ? 'bg-emerald-500 text-white dark:text-obsidian-950'
                : 'border border-slate-300 bg-white text-slate-600 dark:border-slate-700 dark:bg-obsidian-900 dark:text-slate-300'
            }`}
          >
            {prefs.enabled ? <Volume2 className="h-4 w-4" /> : <VolumeX className="h-4 w-4" />}
            {prefs.enabled ? 'Звук включён' : 'Звук выключен'}
          </button>

          <div className="flex flex-1 items-center gap-3 sm:max-w-xs">
            <span className="text-xs font-medium text-slate-600 dark:text-slate-300">
              Громкость:
            </span>
            <input
              type="range"
              min={0.1}
              max={1}
              step={0.05}
              value={prefs.volume}
              onChange={(e) => {
                const next = { ...prefs, volume: Number(e.target.value) };
                onChange(next);
              }}
              onMouseUp={() => playKeySound('hit', prefs)}
              onTouchEnd={() => playKeySound('hit', prefs)}
              className="h-1.5 flex-1 cursor-pointer accent-emerald-500"
            />
            <span className="w-9 text-right font-mono text-xs text-slate-600 dark:text-slate-300">
              {Math.round(prefs.volume * 100)}%
            </span>
          </div>
        </div>

        <div className="grid gap-5 sm:grid-cols-2">
          {/* Hit Sounds */}
          <div>
            <div className="mb-2.5 flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-emerald-600 dark:text-emerald-400">
              <Check className="h-4 w-4" />
              Правильное нажатие
            </div>
            <div className="space-y-2">
              {HIT_SOUND_OPTIONS.map((opt) => {
                const active = prefs.hitSound === opt.id;
                return (
                  <button
                    key={opt.id}
                    type="button"
                    onClick={() => selectHitSound(opt.id)}
                    className={`w-full rounded-xl border p-3 text-left transition ${
                      active
                        ? 'border-emerald-500 bg-emerald-500/10 ring-1 ring-emerald-500/40'
                        : 'border-slate-200 bg-slate-50/70 hover:border-slate-300 dark:border-slate-800 dark:bg-obsidian-950/60 dark:hover:border-slate-700'
                    }`}
                  >
                    <div className="flex items-center justify-between">
                      <span className="text-xs font-semibold text-slate-900 dark:text-white">
                        {opt.label}
                      </span>
                      {active && (
                        <span className="rounded bg-emerald-500/20 px-1.5 py-0.5 font-mono text-[10px] text-emerald-700 dark:text-emerald-300">
                          ACTIVE
                        </span>
                      )}
                    </div>
                    <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                      {opt.desc}
                    </p>
                  </button>
                );
              })}
            </div>
          </div>

          {/* Miss Sounds */}
          <div>
            <div className="mb-2.5 flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-rose-600 dark:text-rose-400">
              <AlertCircle className="h-4 w-4" />
              Опечатка / Ошибка
            </div>
            <div className="space-y-2">
              {MISS_SOUND_OPTIONS.map((opt) => {
                const active = prefs.missSound === opt.id;
                return (
                  <button
                    key={opt.id}
                    type="button"
                    onClick={() => selectMissSound(opt.id)}
                    className={`w-full rounded-xl border p-3 text-left transition ${
                      active
                        ? 'border-rose-500 bg-rose-500/10 ring-1 ring-rose-500/40'
                        : 'border-slate-200 bg-slate-50/70 hover:border-slate-300 dark:border-slate-800 dark:bg-obsidian-950/60 dark:hover:border-slate-700'
                    }`}
                  >
                    <div className="flex items-center justify-between">
                      <span className="text-xs font-semibold text-slate-900 dark:text-white">
                        {opt.label}
                      </span>
                      {active && (
                        <span className="rounded bg-rose-500/20 px-1.5 py-0.5 font-mono text-[10px] text-rose-700 dark:text-rose-300">
                          ACTIVE
                        </span>
                      )}
                    </div>
                    <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                      {opt.desc}
                    </p>
                  </button>
                );
              })}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
