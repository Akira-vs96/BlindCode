import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  AlertTriangle,
  BookOpen,
  Code2,
  Database,
  Eye,
  EyeOff,
  Flame,
  Gauge,
  Globe,
  HardDrive,
  Keyboard,
  Languages,
  Layout,
  RotateCcw,
  Shuffle,
  Skull,
  Sparkles,
  Target,
  Volume2,
  VolumeX,
  Zap,
  ArrowRight,
} from 'lucide-react';
import { playKeySound } from '../lib/sound';
import { CATEGORIES, DIFFICULTY_META, TRACKS, getTrackMeta } from '../lib/tracks';
import { WpmChart } from './WpmChart';
import type { Category, Difficulty, GameMode, Language, Snippet, User } from '../types';

interface TypingArenaProps {
  snippets: Snippet[];
  user: User | null;
  onRunComplete: (result: {
    snippetId: string | null;
    snippetTitle: string;
    language: Language;
    mode: GameMode;
    durationMs: number;
    charsCorrect: number;
    charsIncorrect: number;
    wpm: number;
    rawWpm: number;
    accuracy: number;
  }) => Promise<void> | void;
  onOpenAuth: () => void;
}

type RunStatus = 'idle' | 'running' | 'completed' | 'failed';

interface CharEntry {
  expected: string;
  typed: string;
  correct: boolean;
  autoIndented?: boolean;
}

const DIFFICULTIES: Array<{ value: Difficulty | 'all'; label: string }> = [
  { value: 'all', label: 'Все уровни' },
  { value: 'easy', label: 'Easy' },
  { value: 'medium', label: 'Medium' },
  { value: 'hard', label: 'Hard' },
  { value: 'expert', label: 'Expert' },
];

const MODES: Array<{ value: GameMode; label: string; desc: string }> = [
  { value: 'standard', label: 'Standard', desc: 'Классика с подсветкой' },
  { value: 'blind', label: 'Blind', desc: 'Ввод скрыт до финиша' },
  { value: 'sudden_death', label: 'Sudden Death', desc: 'До первой ошибки' },
];

function isLatinLetter(ch: string): boolean {
  return /^[a-zA-Z]$/.test(ch);
}

function isCyrillicLetter(ch: string): boolean {
  return /^[а-яА-ЯёЁәіңғүұқөһӘІҢҒҮҰҚӨҺ]$/.test(ch);
}

function CategoryIcon({ category }: { category: Category }) {
  if (category === 'code') return <Code2 className="h-3.5 w-3.5" />;
  if (category === 'ui') return <Layout className="h-3.5 w-3.5" />;
  if (category === 'db') return <Database className="h-3.5 w-3.5" />;
  return <Globe className="h-3.5 w-3.5" />;
}

export function TypingArena({
  snippets,
  user,
  onRunComplete,
  onOpenAuth,
}: TypingArenaProps) {
  const [category, setCategory] = useState<Category>('code');
  const [language, setLanguage] = useState<Language>('python');
  const [difficulty, setDifficulty] = useState<Difficulty | 'all'>('all');
  const [mode, setMode] = useState<GameMode>('standard');
  const [soundEnabled, setSoundEnabled] = useState(true);
  const [showGuide, setShowGuide] = useState(true);
  const [snippetIdx, setSnippetIdx] = useState(0);

  const [status, setStatus] = useState<RunStatus>('idle');
  const [focused, setFocused] = useState(false);
  const [cursor, setCursor] = useState(0);
  const [entries, setEntries] = useState<Array<CharEntry | null>>([]);
  const [charsCorrect, setCharsCorrect] = useState(0);
  const [charsIncorrect, setCharsIncorrect] = useState(0);
  const [streak, setStreak] = useState(0);
  const [maxStreak, setMaxStreak] = useState(0);
  const [startTime, setStartTime] = useState<number | null>(null);
  const [endTime, setEndTime] = useState<number | null>(null);
  const [nowTick, setNowTick] = useState<number>(Date.now());
  const [wpmHistory, setWpmHistory] = useState<number[]>([]);
  const [saving, setSaving] = useState(false);
  const [layoutWarning, setLayoutWarning] = useState<string | null>(null);

  const textareaRef = useRef<HTMLTextAreaElement | null>(null);
  const completedRef = useRef(false);

  const liveStatsRef = useRef({ charsCorrect: 0, startTime: null as number | null });
  liveStatsRef.current = { charsCorrect, startTime };

  const categoryTracks = useMemo(
    () => TRACKS.filter((t) => t.category === category),
    [category]
  );

  const snippetCountByLang = useMemo(() => {
    const counts = new Map<string, number>();
    for (const s of snippets) {
      counts.set(s.language, (counts.get(s.language) ?? 0) + 1);
    }
    return counts;
  }, [snippets]);

  const filteredSnippets = useMemo(() => {
    const byLang = snippets
      .filter((s) => s.language === language)
      .sort((a, b) => (a.stepOrder ?? 1) - (b.stepOrder ?? 1));
    const byDiff =
      difficulty === 'all' ? byLang : byLang.filter((s) => s.difficulty === difficulty);
    if (byDiff.length > 0) return byDiff;
    if (byLang.length > 0) return byLang;
    return snippets;
  }, [snippets, language, difficulty]);

  const safeIdx = snippetIdx % Math.max(1, filteredSnippets.length);
  const currentSnippet = filteredSnippets[safeIdx];
  const target = currentSnippet?.content ?? '';
  const trackMeta = getTrackMeta(currentSnippet?.language ?? language);
  const diffMeta = DIFFICULTY_META[currentSnippet?.difficulty ?? 'easy'];

  const resetRun = useCallback(
    (refocus = true) => {
      setStatus('idle');
      setCursor(0);
      setEntries(new Array(target.length).fill(null));
      setCharsCorrect(0);
      setCharsIncorrect(0);
      setStreak(0);
      setMaxStreak(0);
      setStartTime(null);
      setEndTime(null);
      setWpmHistory([]);
      setSaving(false);
      setLayoutWarning(null);
      completedRef.current = false;
      if (refocus) {
        requestAnimationFrame(() => textareaRef.current?.focus());
      }
    },
    [target.length]
  );

  useEffect(() => {
    resetRun(false);
  }, [currentSnippet?.id, mode, resetRun]);

  useEffect(() => {
    if (status !== 'running') return;
    const tickTimer = setInterval(() => {
      const now = Date.now();
      setNowTick(now);
      const { charsCorrect: cc, startTime: st } = liveStatsRef.current;
      if (st) {
        const mins = Math.max(0.015, (now - st) / 60_000);
        const currentWpm = Math.round((cc / 5) / mins);
        setWpmHistory((prev) => [...prev.slice(-59), currentWpm]);
      }
    }, 1000);
    return () => clearInterval(tickTimer);
  }, [status]);

  const elapsedMs = useMemo(() => {
    if (!startTime) return 0;
    const end = endTime ?? nowTick;
    return Math.max(0, end - startTime);
  }, [startTime, endTime, nowTick]);

  const liveMetrics = useMemo(() => {
    const totalTyped = charsCorrect + charsIncorrect;
    const minutes = Math.max(1000, elapsedMs) / 60_000;
    const wpm = startTime ? Number(((charsCorrect / 5) / minutes).toFixed(1)) : 0;
    const rawWpm = startTime ? Number(((totalTyped / 5) / minutes).toFixed(1)) : 0;
    const accuracy =
      totalTyped > 0 ? Number(((charsCorrect / totalTyped) * 100).toFixed(1)) : 100;
    const progress =
      target.length > 0 ? Math.min(100, Math.round((cursor / target.length) * 100)) : 0;
    return { wpm, rawWpm, accuracy, progress };
  }, [charsCorrect, charsIncorrect, elapsedMs, startTime, cursor, target.length]);

  const finishRun = useCallback(
    async (finalCorrect: number, finalIncorrect: number, startedAt: number) => {
      if (completedRef.current || !currentSnippet) return;
      completedRef.current = true;

      const finishedAt = Date.now();
      const durationMs = Math.max(1000, finishedAt - startedAt);
      const minutes = durationMs / 60_000;
      const wpm = Number(((finalCorrect / 5) / minutes).toFixed(2));
      const rawWpm = Number((((finalCorrect + finalIncorrect) / 5) / minutes).toFixed(2));
      const accuracy = Number(
        ((finalCorrect / Math.max(1, finalCorrect + finalIncorrect)) * 100).toFixed(2)
      );

      setEndTime(finishedAt);
      setStatus('completed');
      setWpmHistory((prev) => [...prev, Math.round(wpm)]);
      if (soundEnabled) playKeySound('finish');

      setSaving(true);
      try {
        await onRunComplete({
          snippetId: currentSnippet.id,
          snippetTitle: currentSnippet.title,
          language: currentSnippet.language,
          mode,
          durationMs,
          charsCorrect: finalCorrect,
          charsIncorrect: finalIncorrect,
          wpm,
          rawWpm,
          accuracy,
        });
      } finally {
        setSaving(false);
      }
    },
    [currentSnippet, mode, onRunComplete, soundEnabled]
  );

  function handleSelectCategory(nextCat: Category) {
    setCategory(nextCat);
    const firstTrack = TRACKS.find((t) => t.category === nextCat);
    if (firstTrack) {
      setLanguage(firstTrack.id);
    }
    setDifficulty('all');
    setSnippetIdx(0);
  }

  function handleNextSnippet() {
    if (filteredSnippets.length <= 1) {
      resetRun(true);
      return;
    }
    setSnippetIdx((prev) => (prev + 1) % filteredSnippets.length);
  }

  function handleRandomSnippet() {
    if (filteredSnippets.length <= 1) {
      resetRun(true);
      return;
    }
    let next = Math.floor(Math.random() * filteredSnippets.length);
    if (next === safeIdx) {
      next = (safeIdx + 1) % filteredSnippets.length;
    }
    setSnippetIdx(next);
  }

  function handlePracticeBlindSame() {
    setMode('blind');
    resetRun(true);
  }

  function handleKeyDown(e: React.KeyboardEvent<HTMLTextAreaElement>) {
    if (e.key === 'Escape') {
      e.preventDefault();
      resetRun(true);
      return;
    }

    if (status === 'completed' || status === 'failed' || !target) {
      if (e.key === 'Enter' && (e.ctrlKey || e.metaKey)) {
        e.preventDefault();
        handleNextSnippet();
      }
      return;
    }

    if (e.ctrlKey || e.metaKey || e.altKey) {
      return;
    }

    if (e.key === 'Backspace') {
      e.preventDefault();
      if (status !== 'running' || cursor <= 0) return;

      const nextEntries = [...entries];
      let nextCursor = cursor - 1;
      while (nextCursor > 0 && nextEntries[nextCursor]?.autoIndented) {
        nextEntries[nextCursor] = null;
        nextCursor--;
      }
      nextEntries[nextCursor] = null;
      setEntries(nextEntries);
      setCursor(nextCursor);
      return;
    }

    if (e.key === 'Tab') {
      e.preventDefault();
      if (target[cursor] !== ' ') return;

      const now = startTime ?? Date.now();
      if (!startTime) {
        setStartTime(now);
        setNowTick(now);
        setStatus('running');
      }

      const nextEntries = [...entries];
      let nextCursor = cursor;
      let addedCorrect = 0;
      for (let i = 0; i < 4 && nextCursor < target.length && target[nextCursor] === ' '; i++) {
        nextEntries[nextCursor] = { expected: ' ', typed: ' ', correct: true };
        nextCursor++;
        addedCorrect++;
      }

      const nextCorrect = charsCorrect + addedCorrect;
      const nextStreak = streak + addedCorrect;
      setEntries(nextEntries);
      setCursor(nextCursor);
      setCharsCorrect(nextCorrect);
      setStreak(nextStreak);
      setMaxStreak((prev) => Math.max(prev, nextStreak));
      setLayoutWarning(null);
      if (soundEnabled) playKeySound('hit');

      if (nextCursor >= target.length) {
        void finishRun(nextCorrect, charsIncorrect, now);
      }
      return;
    }

    const inputChar = e.key === 'Enter' ? '\n' : e.key.length === 1 ? e.key : null;
    if (inputChar === null) {
      return;
    }

    e.preventDefault();
    if (cursor >= target.length) return;

    const expectedChar = target[cursor];

    // Detect wrong keyboard layout (e.g., typing Russian/Kazakh on Python or Latin on RU/KZ text)
    const wrongToCyrillic = isLatinLetter(expectedChar) && isCyrillicLetter(inputChar);
    const wrongToLatin = isCyrillicLetter(expectedChar) && isLatinLetter(inputChar);
    if (wrongToCyrillic || wrongToLatin) {
      const msg = wrongToCyrillic
        ? 'Переключите раскладку клавиатуры на EN (латиница)!'
        : 'Переключите раскладку клавиатуры на RU / KZ!';
      setLayoutWarning(msg);
      if (soundEnabled) playKeySound('miss');
      // Don't start timer or fail Sudden Death before user even begins on the first character
      if (cursor === 0) {
        return;
      }
    } else {
      setLayoutWarning(null);
    }

    const activeStart = startTime ?? Date.now();
    if (!startTime) {
      setStartTime(activeStart);
      setNowTick(activeStart);
      setStatus('running');
    }

    const isMatch = inputChar === expectedChar;
    const nextEntries = [...entries];
    nextEntries[cursor] = {
      expected: expectedChar,
      typed: inputChar,
      correct: isMatch,
    };

    if (isMatch) {
      let nextCursor = cursor + 1;
      if (inputChar === '\n') {
        while (nextCursor < target.length && target[nextCursor] === ' ') {
          nextEntries[nextCursor] = {
            expected: ' ',
            typed: ' ',
            correct: true,
            autoIndented: true,
          };
          nextCursor++;
        }
      }

      const nextCorrect = charsCorrect + 1;
      const nextStreak = streak + 1;
      setEntries(nextEntries);
      setCursor(nextCursor);
      setCharsCorrect(nextCorrect);
      setStreak(nextStreak);
      setMaxStreak((prev) => Math.max(prev, nextStreak));
      if (soundEnabled) playKeySound('hit');

      if (nextCursor >= target.length) {
        void finishRun(nextCorrect, charsIncorrect, activeStart);
      }
    } else {
      const nextIncorrect = charsIncorrect + 1;
      setEntries(nextEntries);
      setCharsIncorrect(nextIncorrect);
      setStreak(0);
      if (soundEnabled) playKeySound('miss');

      if (mode === 'sudden_death') {
        setEndTime(Date.now());
        setStatus('failed');
        return;
      }

      const nextCursor = cursor + 1;
      setCursor(nextCursor);
      if (nextCursor >= target.length) {
        void finishRun(charsCorrect, nextIncorrect, activeStart);
      }
    }
  }

  const lines = useMemo(() => {
    const result: Array<{ startIdx: number; chars: string[] }> = [];
    let currentLine: string[] = [];
    let lineStart = 0;

    for (let i = 0; i < target.length; i++) {
      const ch = target[i];
      currentLine.push(ch);
      if (ch === '\n') {
        result.push({ startIdx: lineStart, chars: currentLine });
        currentLine = [];
        lineStart = i + 1;
      }
    }
    if (currentLine.length > 0 || result.length === 0) {
      result.push({ startIdx: lineStart, chars: currentLine });
    }
    return result;
  }, [target]);

  const isBlindMasked = mode === 'blind' && status !== 'completed';

  return (
    <div className="space-y-4">
      {/* Category & Mode Toolbar */}
      <div className="space-y-3 rounded-2xl border border-slate-800/80 bg-obsidian-900/75 p-3.5 backdrop-blur-md">
        <div className="flex flex-wrap items-center justify-between gap-2.5">
          {/* Categories */}
          <div className="flex flex-wrap items-center gap-1 rounded-xl bg-obsidian-950 p-1">
            {CATEGORIES.map((cat) => (
              <button
                key={cat.id}
                type="button"
                title={cat.description}
                onClick={() => handleSelectCategory(cat.id)}
                className={`flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-semibold transition ${
                  category === cat.id
                    ? 'bg-emerald-500/20 text-emerald-300 ring-1 ring-emerald-500/40'
                    : 'text-slate-400 hover:text-slate-200'
                }`}
              >
                <CategoryIcon category={cat.id} />
                {cat.label}
              </button>
            ))}
          </div>

          {/* Modes & Action Buttons */}
          <div className="flex flex-wrap items-center gap-2">
            <div className="flex items-center rounded-xl bg-obsidian-950 p-1">
              {MODES.map((item) => (
                <button
                  key={item.value}
                  type="button"
                  title={item.desc}
                  onClick={() => setMode(item.value)}
                  className={`flex items-center gap-1.5 rounded-lg px-2.5 py-1.5 text-xs font-medium transition ${
                    mode === item.value
                      ? item.value === 'sudden_death'
                        ? 'bg-rose-500/20 text-rose-300 ring-1 ring-rose-500/40'
                        : item.value === 'blind'
                          ? 'bg-purple-500/20 text-purple-300 ring-1 ring-purple-500/40'
                          : 'bg-emerald-500/20 text-emerald-300 ring-1 ring-emerald-500/40'
                      : 'text-slate-400 hover:text-slate-200'
                  }`}
                >
                  {item.value === 'blind' && <EyeOff className="h-3.5 w-3.5" />}
                  {item.value === 'sudden_death' && <Skull className="h-3.5 w-3.5" />}
                  {item.value === 'standard' && <Eye className="h-3.5 w-3.5" />}
                  {item.label}
                </button>
              ))}
            </div>

            <button
              type="button"
              onClick={() => setShowGuide((v) => !v)}
              className={`flex items-center gap-1.5 rounded-xl border px-2.5 py-2 text-xs font-medium transition ${
                showGuide
                  ? 'border-sky-500/40 bg-sky-500/15 text-sky-300'
                  : 'border-slate-700/80 bg-obsidian-950 text-slate-400 hover:text-white'
              }`}
              title="Показать / скрыть разбор кода"
            >
              <BookOpen className="h-3.5 w-3.5" />
              <span className="hidden sm:inline">Разбор</span>
            </button>

            <button
              type="button"
              onClick={() => setSoundEnabled((v) => !v)}
              className="rounded-xl border border-slate-700/80 bg-obsidian-950 p-2 text-slate-300 transition hover:border-slate-600 hover:text-white"
              title={soundEnabled ? 'Выключить звук клавиш' : 'Включить звук клавиш'}
              aria-label="Переключить звук"
            >
              {soundEnabled ? (
                <Volume2 className="h-4 w-4 text-emerald-400" />
              ) : (
                <VolumeX className="h-4 w-4" />
              )}
            </button>

            <button
              type="button"
              onClick={() => resetRun(true)}
              className="flex items-center gap-1.5 rounded-xl border border-slate-700/80 bg-obsidian-950 px-2.5 py-2 text-xs font-medium text-slate-300 transition hover:border-slate-600 hover:text-white"
              title="Сбросить (Esc)"
            >
              <RotateCcw className="h-3.5 w-3.5" />
            </button>

            <button
              type="button"
              onClick={handleRandomSnippet}
              className="rounded-xl border border-slate-700/80 bg-obsidian-950 p-2 text-slate-300 transition hover:border-slate-600 hover:text-white"
              title="Случайный урок"
              aria-label="Случайный урок"
            >
              <Shuffle className="h-3.5 w-3.5" />
            </button>
          </div>
        </div>

        {/* Language Pills + Difficulty + Progressive Lesson Selector */}
        <div className="flex flex-wrap items-center justify-between gap-2.5 border-t border-slate-800/70 pt-3">
          <div className="flex flex-wrap items-center gap-1.5">
            {categoryTracks.map((track) => {
              const count = snippetCountByLang.get(track.id) ?? 0;
              const active = language === track.id;
              return (
                <button
                  key={track.id}
                  type="button"
                  title={track.hint}
                  onClick={() => {
                    setLanguage(track.id);
                    setSnippetIdx(0);
                  }}
                  className={`flex items-center gap-1.5 rounded-xl px-3 py-1.5 text-xs font-semibold transition ${
                    active
                      ? 'bg-emerald-500 text-obsidian-950 shadow-sm shadow-emerald-500/30'
                      : 'border border-slate-800 bg-obsidian-950/90 text-slate-300 hover:border-slate-700 hover:text-white'
                  }`}
                >
                  <span>{track.label}</span>
                  {count > 0 && (
                    <span
                      className={`rounded px-1 py-0.2 font-mono text-[10px] ${
                        active ? 'bg-obsidian-950/20 text-obsidian-950' : 'bg-slate-800 text-slate-400'
                      }`}
                    >
                      {count}
                    </span>
                  )}
                </button>
              );
            })}
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <select
              value={difficulty}
              onChange={(e) => {
                setDifficulty(e.target.value as Difficulty | 'all');
                setSnippetIdx(0);
              }}
              aria-label="Уровень сложности"
              className="rounded-xl border border-slate-700/80 bg-obsidian-950 px-2.5 py-1.5 text-xs font-medium text-slate-200 outline-none focus:border-emerald-500"
            >
              {DIFFICULTIES.map((d) => (
                <option key={d.value} value={d.value}>
                  {d.label}
                </option>
              ))}
            </select>

            <select
              value={safeIdx}
              onChange={(e) => setSnippetIdx(Number(e.target.value))}
              aria-label="Выбор урока"
              className="max-w-[260px] rounded-xl border border-slate-700/80 bg-obsidian-950 px-2.5 py-1.5 text-xs font-medium text-slate-200 outline-none focus:border-emerald-500"
            >
              {filteredSnippets.map((snip, idx) => (
                <option key={snip.id} value={idx}>
                  Шаг {snip.stepOrder ?? idx + 1}: {snip.title} ({snip.difficulty})
                </option>
              ))}
            </select>

            <button
              type="button"
              onClick={handleNextSnippet}
              className="flex items-center gap-1 rounded-xl bg-emerald-500/15 px-3 py-1.5 text-xs font-semibold text-emerald-300 ring-1 ring-emerald-500/30 transition hover:bg-emerald-500/25"
            >
              Следующий
              <ArrowRight className="h-3.5 w-3.5" />
            </button>
          </div>
        </div>
      </div>

      {/* Live Telemetry HUD */}
      <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        <div className="rounded-2xl border border-slate-800/80 bg-obsidian-900/60 p-3.5">
          <div className="flex items-center justify-between text-xs text-slate-400">
            <span className="flex items-center gap-1.5">
              <Gauge className="h-3.5 w-3.5 text-emerald-400" />
              WPM
            </span>
            <span className="font-mono text-[10px] text-slate-500">
              RAW {Math.round(liveMetrics.rawWpm)}
            </span>
          </div>
          <div className="mt-1 font-mono text-2xl font-bold text-emerald-400">
            {Math.round(liveMetrics.wpm)}
          </div>
        </div>

        <div className="rounded-2xl border border-slate-800/80 bg-obsidian-900/60 p-3.5">
          <div className="flex items-center justify-between text-xs text-slate-400">
            <span className="flex items-center gap-1.5">
              <Target className="h-3.5 w-3.5 text-sky-400" />
              Точность
            </span>
            <span className="font-mono text-[10px] text-rose-400">
              {charsIncorrect > 0 ? `${charsIncorrect} ош.` : 'чисто'}
            </span>
          </div>
          <div className="mt-1 font-mono text-2xl font-bold text-white">
            {liveMetrics.accuracy.toFixed(1)}%
          </div>
        </div>

        <div className="rounded-2xl border border-slate-800/80 bg-obsidian-900/60 p-3.5">
          <div className="flex items-center justify-between text-xs text-slate-400">
            <span className="flex items-center gap-1.5">
              <Flame className="h-3.5 w-3.5 text-amber-400" />
              Серия
            </span>
            <span className="font-mono text-[10px] text-slate-500">MAX x{maxStreak}</span>
          </div>
          <div className="mt-1 font-mono text-2xl font-bold text-amber-300">x{streak}</div>
        </div>

        <div className="rounded-2xl border border-slate-800/80 bg-obsidian-900/60 p-3.5">
          <div className="flex items-center justify-between text-xs text-slate-400">
            <span className="flex items-center gap-1.5">
              <Zap className="h-3.5 w-3.5 text-purple-400" />
              Прогресс
            </span>
            <span className="font-mono text-[10px] text-slate-500">
              {(elapsedMs / 1000).toFixed(1)}s
            </span>
          </div>
          <div className="mt-1 flex items-center gap-2.5">
            <span className="font-mono text-2xl font-bold text-white">
              {liveMetrics.progress}%
            </span>
            <div className="h-2 flex-1 overflow-hidden rounded-full bg-obsidian-950">
              <div
                className="h-full rounded-full bg-gradient-to-r from-emerald-500 to-sky-400 transition-all duration-150"
                style={{ width: `${liveMetrics.progress}%` }}
              />
            </div>
          </div>
        </div>
      </div>

      {/* Wrong Keyboard Layout Alert */}
      {layoutWarning && (
        <div className="flex items-center gap-2.5 rounded-xl border border-amber-500/40 bg-amber-500/10 px-4 py-2.5 text-xs font-medium text-amber-200">
          <Languages className="h-4 w-4 shrink-0 text-amber-400" />
          <span>{layoutWarning}</span>
        </div>
      )}

      {/* Interactive Code / Text Editor Surface */}
      <div
        onClick={() => textareaRef.current?.focus()}
        className={`code-grid-bg relative cursor-text overflow-hidden rounded-2xl border bg-obsidian-900/85 shadow-2xl transition ${
          status === 'failed'
            ? 'border-rose-500/60 shadow-rose-950/30'
            : focused
              ? 'border-emerald-500/50 shadow-emerald-950/20'
              : 'border-slate-800'
        }`}
      >
        <div className="flex flex-wrap items-center justify-between gap-2 border-b border-slate-800/80 bg-obsidian-950/80 px-4 py-2.5">
          <div className="flex flex-wrap items-center gap-2.5">
            <div className="flex items-center gap-1.5">
              <span className="h-2.5 w-2.5 rounded-full bg-rose-500/70" />
              <span className="h-2.5 w-2.5 rounded-full bg-amber-500/70" />
              <span className="h-2.5 w-2.5 rounded-full bg-emerald-500/70" />
            </div>
            <span className="font-mono text-xs font-semibold text-white">
              {currentSnippet?.title ?? 'Snippet'}
            </span>
            <span className="rounded-md bg-slate-800 px-2 py-0.5 font-mono text-[10px] text-slate-300">
              {trackMeta.label}
            </span>
            <span
              className={`rounded-md px-2 py-0.5 font-mono text-[10px] ring-1 ${diffMeta.badgeClass}`}
            >
              {diffMeta.label}
            </span>
          </div>

          <div className="flex items-center gap-2 font-mono text-[11px] text-slate-500">
            {mode === 'blind' && (
              <span className="rounded-md bg-purple-500/15 px-2 py-0.5 text-purple-300">
                BLIND MASK ON
              </span>
            )}
            {mode === 'sudden_death' && (
              <span className="rounded-md bg-rose-500/15 px-2 py-0.5 text-rose-300">
                NO MISTAKES
              </span>
            )}
            <span className="hidden md:inline">Tab — отступ · Esc — сброс</span>
          </div>
        </div>

        <textarea
          ref={textareaRef}
          value=""
          onChange={() => {}}
          onKeyDown={handleKeyDown}
          onFocus={() => setFocused(true)}
          onBlur={() => setFocused(false)}
          spellCheck={false}
          autoComplete="off"
          autoCorrect="off"
          autoCapitalize="off"
          aria-label="Поле ввода тренажёра слепой печати"
          className="sr-only"
        />

        <div className="relative p-5 font-mono text-[15px] leading-7 sm:p-7 sm:text-base sm:leading-8">
          {!focused && status !== 'completed' && status !== 'failed' && (
            <div className="pointer-events-none absolute inset-0 z-10 flex items-center justify-center bg-obsidian-950/55 backdrop-blur-[2px]">
              <div className="flex items-center gap-2.5 rounded-xl border border-emerald-500/40 bg-obsidian-900/95 px-4 py-2.5 text-sm font-medium text-emerald-300 shadow-lg">
                <Keyboard className="h-4 w-4" />
                Кликните сюда и начните печатать ({trackMeta.script === 'latin' ? 'EN' : 'RU / KZ'})
              </div>
            </div>
          )}

          <div className="overflow-x-auto select-none">
            {lines.map((line, lineIdx) => (
              <div key={lineIdx} className="flex">
                <span className="mr-5 w-6 shrink-0 text-right text-xs leading-7 text-slate-600 sm:leading-8">
                  {lineIdx + 1}
                </span>
                <div className="whitespace-pre-wrap break-all">
                  {line.chars.map((ch, offset) => {
                    const globalIdx = line.startIdx + offset;
                    const entry = entries[globalIdx];
                    const isCurrent = globalIdx === cursor && status !== 'completed';
                    const isNewline = ch === '\n';

                    let charClass = 'text-slate-500';
                    let displayChar = isNewline ? '↵' : ch;

                    if (entry) {
                      if (isBlindMasked) {
                        charClass = 'text-purple-300/90';
                        if (!isNewline && ch !== ' ') {
                          displayChar = '•';
                        }
                      } else if (entry.correct) {
                        charClass = entry.autoIndented
                          ? 'text-emerald-500/50'
                          : 'text-emerald-300';
                      } else {
                        charClass =
                          'rounded bg-rose-500/25 text-rose-300 underline decoration-rose-400';
                      }
                    } else if (isCurrent) {
                      charClass = 'text-white';
                    }

                    return (
                      <span
                        key={globalIdx}
                        className={`relative inline-block ${
                          isNewline ? 'ml-0.5 text-xs opacity-60' : ''
                        } ${charClass}`}
                      >
                        {isCurrent && focused && (
                          <span className="caret-pulse absolute -left-[1px] top-1 bottom-1 w-[2px] rounded-full bg-emerald-400 shadow-[0_0_8px_#10b981]" />
                        )}
                        {displayChar}
                      </span>
                    );
                  })}
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Educational Code Breakdown Card */}
      {showGuide && currentSnippet && status !== 'completed' && (
        <div className="rounded-2xl border border-slate-800/80 bg-obsidian-900/70 p-4 sm:p-5">
          <div className="mb-2 flex flex-wrap items-center justify-between gap-2">
            <div className="flex items-center gap-2">
              <BookOpen className="h-4 w-4 text-sky-400" />
              <span className="text-xs font-bold uppercase tracking-wider text-sky-300">
                Что делает этот код · {currentSnippet.topic || currentSnippet.title}
              </span>
            </div>
            <span className="font-mono text-[11px] text-slate-400">
              Урок {safeIdx + 1} из {filteredSnippets.length}
            </span>
          </div>

          <p className="text-sm leading-relaxed text-slate-300">
            {currentSnippet.summary || trackMeta.hint}
          </p>

          {currentSnippet.keyConcepts && currentSnippet.keyConcepts.length > 0 && (
            <div className="mt-3 flex flex-wrap items-center gap-1.5">
              <span className="mr-1 text-[11px] font-medium text-slate-500">
                Запомнить синтаксис:
              </span>
              {currentSnippet.keyConcepts.map((concept) => (
                <span
                  key={concept}
                  className="rounded-lg border border-slate-700/80 bg-obsidian-950 px-2.5 py-1 font-mono text-[11px] text-emerald-300"
                >
                  {concept}
                </span>
              ))}
            </div>
          )}
        </div>
      )}

      {/* Sudden Death Failure Banner */}
      {status === 'failed' && (
        <div className="flex flex-wrap items-center justify-between gap-4 rounded-2xl border border-rose-500/40 bg-rose-500/10 p-5">
          <div className="flex items-center gap-3">
            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-rose-500/20 text-rose-400">
              <AlertTriangle className="h-6 w-6" />
            </div>
            <div>
              <h3 className="text-base font-bold text-rose-200">
                Sudden Death — забег остановлен на первой ошибке!
              </h3>
              <p className="text-xs text-rose-300/80">
                Пройдено {liveMetrics.progress}% сниппета со скоростью{' '}
                {Math.round(liveMetrics.wpm)} WPM. Нажмите Esc или «Сброс», чтобы попробовать снова.
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={() => resetRun(true)}
            className="rounded-xl bg-rose-500 px-4 py-2 text-xs font-semibold text-white transition hover:bg-rose-400"
          >
            Попробовать снова
          </button>
        </div>
      )}

      {/* Completed Summary, Learning Recap & Next Steps */}
      {status === 'completed' && (
        <div className="space-y-4 rounded-2xl border border-emerald-500/35 bg-obsidian-900/90 p-5 shadow-xl shadow-emerald-950/20">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h3 className="text-lg font-bold text-white">Забег завершён!</h3>
              <p className="text-xs text-slate-400">
                {trackMeta.label} · «{currentSnippet?.title}» · режим{' '}
                <span className="font-mono">{mode}</span>
              </p>
            </div>

            {user ? (
              <div className="inline-flex items-center gap-2 rounded-xl border border-emerald-500/30 bg-emerald-500/10 px-3 py-1.5 text-xs font-medium text-emerald-300">
                <Database className="h-3.5 w-3.5" />
                {saving
                  ? 'Сохранение в Neon PostgreSQL...'
                  : 'Сохранено в глобальный рейтинг (Neon PostgreSQL)'}
              </div>
            ) : (
              <div className="flex flex-wrap items-center gap-2">
                <span className="inline-flex items-center gap-1.5 rounded-xl border border-sky-500/30 bg-sky-500/10 px-3 py-1.5 text-xs text-sky-200">
                  <HardDrive className="h-3.5 w-3.5 text-sky-400" />
                  Сохранено локально в браузере · не отправляется в БД
                </span>
                <button
                  type="button"
                  onClick={onOpenAuth}
                  className="rounded-xl bg-emerald-500 px-3 py-1.5 text-xs font-semibold text-obsidian-950 transition hover:bg-emerald-400"
                >
                  Войти для глобального топа
                </button>
              </div>
            )}
          </div>

          <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
            <div className="rounded-xl bg-obsidian-950/80 p-3">
              <div className="text-[11px] uppercase tracking-wider text-slate-500">Чистый WPM</div>
              <div className="font-mono text-2xl font-bold text-emerald-400">
                {Math.round(liveMetrics.wpm)}
              </div>
            </div>
            <div className="rounded-xl bg-obsidian-950/80 p-3">
              <div className="text-[11px] uppercase tracking-wider text-slate-500">Raw WPM</div>
              <div className="font-mono text-2xl font-bold text-slate-200">
                {Math.round(liveMetrics.rawWpm)}
              </div>
            </div>
            <div className="rounded-xl bg-obsidian-950/80 p-3">
              <div className="text-[11px] uppercase tracking-wider text-slate-500">Точность</div>
              <div className="font-mono text-2xl font-bold text-sky-300">
                {liveMetrics.accuracy.toFixed(1)}%
              </div>
            </div>
            <div className="rounded-xl bg-obsidian-950/80 p-3">
              <div className="text-[11px] uppercase tracking-wider text-slate-500">Время</div>
              <div className="font-mono text-2xl font-bold text-white">
                {(elapsedMs / 1000).toFixed(1)}s
              </div>
            </div>
          </div>

          {currentSnippet && (
            <div className="rounded-xl border border-sky-500/25 bg-sky-500/5 p-4">
              <div className="mb-1 flex items-center gap-2 text-xs font-bold uppercase tracking-wider text-sky-300">
                <Sparkles className="h-3.5 w-3.5" />
                Что вы только что закрепили: {currentSnippet.topic || currentSnippet.title}
              </div>
              <p className="text-sm text-slate-300">{currentSnippet.summary}</p>
              {currentSnippet.keyConcepts && currentSnippet.keyConcepts.length > 0 && (
                <div className="mt-2.5 flex flex-wrap gap-1.5">
                  {currentSnippet.keyConcepts.map((concept) => (
                    <span
                      key={concept}
                      className="rounded-md bg-obsidian-950 px-2 py-0.5 font-mono text-[11px] text-emerald-300 ring-1 ring-slate-800"
                    >
                      {concept}
                    </span>
                  ))}
                </div>
              )}
            </div>
          )}

          <WpmChart points={wpmHistory} />

          <div className="flex flex-wrap justify-end gap-2">
            <button
              type="button"
              onClick={() => resetRun(true)}
              className="flex items-center gap-1.5 rounded-xl border border-slate-700 bg-obsidian-950 px-4 py-2 text-xs font-medium text-slate-200 transition hover:border-slate-500"
            >
              <RotateCcw className="h-3.5 w-3.5" />
              Повторить
            </button>
            {mode !== 'blind' && (
              <button
                type="button"
                onClick={handlePracticeBlindSame}
                className="flex items-center gap-1.5 rounded-xl border border-purple-500/40 bg-purple-500/15 px-4 py-2 text-xs font-semibold text-purple-200 transition hover:bg-purple-500/25"
              >
                <EyeOff className="h-3.5 w-3.5" />
                Закрепить вслепую (Blind)
              </button>
            )}
            <button
              type="button"
              onClick={handleNextSnippet}
              className="flex items-center gap-1.5 rounded-xl bg-emerald-500 px-4 py-2 text-xs font-semibold text-obsidian-950 transition hover:bg-emerald-400"
            >
              Следующий урок
              <ArrowRight className="h-3.5 w-3.5" />
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
