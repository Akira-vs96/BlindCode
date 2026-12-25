import { lazy, Suspense, useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  AlertTriangle,
  ArrowRight,
  BookOpen,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  Cloud,
  Code2,
  Database,
  Eye,
  EyeOff,
  Globe,
  HardDrive,
  Languages,
  Layout,
  RotateCcw,
  Shuffle,
  Skull,
  SlidersHorizontal,
  Sparkles,
  Trophy,
  Volume2,
  VolumeX,
} from 'lucide-react';
import {
  loadSoundPrefs,
  playKeySound,
  saveSoundPrefs,
  type SoundPrefs,
} from '../lib/sound';
import {
  loadCompletedLessons,
  markLessonCompleted,
} from '../lib/progressStorage';
import {
  DIFFICULTY_META,
  LENGTH_META,
  TRACKS,
  getTrackMeta,
  inferLengthTier,
} from '../lib/tracks';
const SoundSettingsModal = lazy(() =>
  import('./SoundSettingsModal').then((m) => ({ default: m.SoundSettingsModal }))
);
const SyllabusModal = lazy(() =>
  import('./SyllabusModal').then((m) => ({ default: m.SyllabusModal }))
);
const TrackPickerModal = lazy(() =>
  import('./TrackPickerModal').then((m) => ({ default: m.TrackPickerModal }))
);
const WpmChart = lazy(() =>
  import('./WpmChart').then((m) => ({ default: m.WpmChart }))
);
import type {
  Category,
  Difficulty,
  GameMode,
  Language,
  LengthTier,
  RunSaveOutcome,
  Snippet,
  User,
} from '../types';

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
  }) => Promise<RunSaveOutcome | void> | RunSaveOutcome | void;
  onOpenAuth: () => void;
  externalModalOpen?: boolean;
}

type RunStatus = 'idle' | 'running' | 'completed' | 'failed';

interface CharEntry {
  expected: string;
  typed: string;
  correct: boolean;
  autoIndented?: boolean;
}

const DIFFICULTY_PILLS: Array<{ value: Difficulty | 'all'; label: string }> = [
  { value: 'all', label: 'Все' },
  { value: 'easy', label: 'Easy' },
  { value: 'medium', label: 'Medium' },
  { value: 'hard', label: 'Hard' },
  { value: 'expert', label: 'Expert' },
];

const LENGTH_PILLS: Array<{ value: LengthTier | 'all'; label: string }> = [
  { value: 'all', label: 'Любая' },
  { value: 'short', label: 'Короткие' },
  { value: 'medium', label: 'Средние' },
  { value: 'long', label: 'Длинные' },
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
  if (category === 'code') return <Code2 className="h-3.5 w-3.5 text-emerald-600 dark:text-emerald-400" />;
  if (category === 'ui') return <Layout className="h-3.5 w-3.5 text-sky-600 dark:text-sky-400" />;
  if (category === 'db') return <Database className="h-3.5 w-3.5 text-amber-600 dark:text-amber-400" />;
  return <Globe className="h-3.5 w-3.5 text-purple-600 dark:text-purple-400" />;
}

export function TypingArena({
  snippets,
  user,
  onRunComplete,
  onOpenAuth,
  externalModalOpen = false,
}: TypingArenaProps) {
  const [category, setCategory] = useState<Category>('code');
  const [language, setLanguage] = useState<Language>('python');
  const [difficulty, setDifficulty] = useState<Difficulty | 'all'>('all');
  const [lengthFilter, setLengthFilter] = useState<LengthTier | 'all'>('all');
  const [mode, setMode] = useState<GameMode>('standard');
  const [soundPrefs, setSoundPrefs] = useState<SoundPrefs>(() => loadSoundPrefs());
  const [soundModalOpen, setSoundModalOpen] = useState(false);
  const [syllabusOpen, setSyllabusOpen] = useState(false);
  const [trackPickerOpen, setTrackPickerOpen] = useState(false);
  const [filtersOpen, setFiltersOpen] = useState(false);
  const [completedSlugList, setCompletedSlugList] = useState<string[]>(() =>
    loadCompletedLessons(),
  );
  const [showGuide, setShowGuide] = useState(true);
  const [snippetIdx, setSnippetIdx] = useState(0);

  const [status, setStatus] = useState<RunStatus>('idle');
  const [focused, setFocused] = useState(false);
  const [cursor, setCursor] = useState(0);
  const [entries, setEntries] = useState<Array<CharEntry | null>>([]);
  const [charsCorrect, setCharsCorrect] = useState(0);
  const [charsIncorrect, setCharsIncorrect] = useState(0);
  const [streak, setStreak] = useState(0);
  const [startTime, setStartTime] = useState<number | null>(null);
  const [endTime, setEndTime] = useState<number | null>(null);
  const [nowTick, setNowTick] = useState<number>(Date.now());
  const [wpmHistory, setWpmHistory] = useState<number[]>([]);
  const [saving, setSaving] = useState(false);
  const [saveOutcome, setSaveOutcome] = useState<RunSaveOutcome | null>(null);
  const [layoutWarning, setLayoutWarning] = useState<string | null>(null);

  const textareaRef = useRef<HTMLTextAreaElement | null>(null);
  const caretRef = useRef<HTMLSpanElement | null>(null);
  const completedRef = useRef(false);

  const liveStatsRef = useRef({ charsCorrect: 0, startTime: null as number | null });
  liveStatsRef.current = { charsCorrect, startTime };

  const anyModalOpen = externalModalOpen || soundModalOpen || syllabusOpen || trackPickerOpen;
  const hasActiveFilters = difficulty !== 'all' || lengthFilter !== 'all';

  const updateSoundPrefs = (next: SoundPrefs) => {
    setSoundPrefs(next);
    saveSoundPrefs(next);
  };

  const filteredSnippets = useMemo(() => {
    const byLang = snippets
      .filter((s) => s.language === language)
      .sort((a, b) => (a.stepOrder ?? 1) - (b.stepOrder ?? 1));

    const byBoth = byLang.filter((s) => {
      const diffOk = difficulty === 'all' || s.difficulty === difficulty;
      const tier = inferLengthTier(s.content, s.lengthTier);
      const lenOk = lengthFilter === 'all' || tier === lengthFilter;
      return diffOk && lenOk;
    });

    if (byBoth.length > 0) return byBoth;

    const byLenOnly =
      lengthFilter === 'all'
        ? byLang
        : byLang.filter((s) => inferLengthTier(s.content, s.lengthTier) === lengthFilter);
    if (byLenOnly.length > 0) return byLenOnly;

    if (byLang.length > 0) return byLang;
    return snippets;
  }, [snippets, language, difficulty, lengthFilter]);

  const safeIdx = snippetIdx % Math.max(1, filteredSnippets.length);
  const currentSnippet = filteredSnippets[safeIdx];
  const target = currentSnippet?.content ?? '';
  const trackMeta = getTrackMeta(currentSnippet?.language ?? language);
  const diffMeta = DIFFICULTY_META[currentSnippet?.difficulty ?? 'easy'];
  const lengthTier = inferLengthTier(target, currentSnippet?.lengthTier);
  const lengthMeta = LENGTH_META[lengthTier];

  const completedSlugs = useMemo(() => new Set(completedSlugList), [completedSlugList]);

  const allTrackSnippets = useMemo(
    () =>
      snippets
        .filter((s) => s.language === language)
        .sort((a, b) => (a.stepOrder ?? 1) - (b.stepOrder ?? 1)),
    [snippets, language],
  );

  const trackCompletedCount = useMemo(
    () => allTrackSnippets.filter((s) => completedSlugs.has(s.slug)).length,
    [allTrackSnippets, completedSlugs],
  );

  const resetRun = useCallback(
    (refocus = true) => {
      setStatus('idle');
      setCursor(0);
      setEntries(new Array(target.length).fill(null));
      setCharsCorrect(0);
      setCharsIncorrect(0);
      setStreak(0);
      setStartTime(null);
      setEndTime(null);
      setWpmHistory([]);
      setSaving(false);
      setSaveOutcome(null);
      setLayoutWarning(null);
      completedRef.current = false;
      if (refocus) {
        requestAnimationFrame(() => textareaRef.current?.focus());
      }
    },
    [target.length],
  );

  useEffect(() => {
    resetRun(false);
  }, [currentSnippet?.id, mode, resetRun]);

  useEffect(() => {
    if (!anyModalOpen) {
      requestAnimationFrame(() => textareaRef.current?.focus());
    }
  }, [anyModalOpen, currentSnippet?.id]);

  useEffect(() => {
    if (status === 'running' && caretRef.current) {
      caretRef.current.scrollIntoView({ block: 'nearest', behavior: 'smooth' });
    }
  }, [cursor, status]);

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
        ((finalCorrect / Math.max(1, finalCorrect + finalIncorrect)) * 100).toFixed(2),
      );

      setEndTime(finishedAt);
      setStatus('completed');
      setWpmHistory((prev) => [...prev, Math.round(wpm)]);
      playKeySound('finish', soundPrefs);
      setCompletedSlugList(markLessonCompleted(currentSnippet.slug));

      setSaving(true);
      try {
        const outcome = await onRunComplete({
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
        if (outcome) {
          setSaveOutcome(outcome);
        }
      } finally {
        setSaving(false);
      }
    },
    [currentSnippet, mode, onRunComplete, soundPrefs],
  );

  const handleSelectTrack = useCallback((nextCategory: Category, nextLanguage: Language) => {
    setCategory(nextCategory);
    setLanguage(nextLanguage);
    setDifficulty('all');
    setLengthFilter('all');
    setSnippetIdx(0);
    // Keep category valid if user switches via modal
    if (!TRACKS.some((t) => t.id === nextLanguage && t.category === nextCategory)) {
      const meta = getTrackMeta(nextLanguage);
      setCategory(meta.category);
    }
  }, []);

  const handlePrevSnippet = useCallback(() => {
    if (filteredSnippets.length <= 1) {
      resetRun(true);
      return;
    }
    setSnippetIdx((prev) => (prev - 1 + filteredSnippets.length) % filteredSnippets.length);
  }, [filteredSnippets.length, resetRun]);

  const handleNextSnippet = useCallback(() => {
    if (filteredSnippets.length <= 1) {
      resetRun(true);
      return;
    }
    setSnippetIdx((prev) => (prev + 1) % filteredSnippets.length);
  }, [filteredSnippets.length, resetRun]);

  const handleRandomSnippet = useCallback(() => {
    if (filteredSnippets.length <= 1) {
      resetRun(true);
      return;
    }
    let next = Math.floor(Math.random() * filteredSnippets.length);
    if (next === safeIdx) {
      next = (safeIdx + 1) % filteredSnippets.length;
    }
    setSnippetIdx(next);
  }, [filteredSnippets.length, safeIdx, resetRun]);

  function handlePracticeBlindSame() {
    setMode('blind');
    resetRun(true);
  }

  const processTypingKey = useCallback(
    (
      key: string,
      opts: { ctrlKey: boolean; metaKey: boolean; altKey: boolean },
      preventDefault: () => void,
    ) => {
      if (key === 'Escape') {
        preventDefault();
        resetRun(true);
        return;
      }

      if (status === 'completed' || status === 'failed' || !target) {
        if (key === 'Enter' && (opts.ctrlKey || opts.metaKey)) {
          preventDefault();
          handleNextSnippet();
        }
        return;
      }

      if (opts.ctrlKey || opts.metaKey || opts.altKey) {
        return;
      }

      if (key === 'Backspace') {
        preventDefault();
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

      if (key === 'Tab') {
        preventDefault();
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
        setLayoutWarning(null);
        playKeySound('hit', soundPrefs);

        if (nextCursor >= target.length) {
          void finishRun(nextCorrect, charsIncorrect, now);
        }
        return;
      }

      const inputChar = key === 'Enter' ? '\n' : key.length === 1 ? key : null;
      if (inputChar === null) {
        return;
      }

      preventDefault();
      if (cursor >= target.length) return;

      const expectedChar = target[cursor];

      const wrongToCyrillic = isLatinLetter(expectedChar) && isCyrillicLetter(inputChar);
      const wrongToLatin = isCyrillicLetter(expectedChar) && isLatinLetter(inputChar);
      if (wrongToCyrillic || wrongToLatin) {
        const msg = wrongToCyrillic
          ? 'Переключите раскладку клавиатуры на EN (латиница)!'
          : 'Переключите раскладку клавиатуры на RU / KZ!';
        setLayoutWarning(msg);
        playKeySound('miss', soundPrefs);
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
        playKeySound('hit', soundPrefs);

        if (nextCursor >= target.length) {
          void finishRun(nextCorrect, charsIncorrect, activeStart);
        }
      } else {
        const nextIncorrect = charsIncorrect + 1;
        setEntries(nextEntries);
        setCharsIncorrect(nextIncorrect);
        setStreak(0);
        playKeySound('miss', soundPrefs);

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
    },
    [
      charsCorrect,
      charsIncorrect,
      cursor,
      entries,
      finishRun,
      handleNextSnippet,
      mode,
      resetRun,
      soundPrefs,
      startTime,
      status,
      streak,
      target,
    ],
  );

  // Zero-friction global keydown capture when editor isn't focused and no modal is open
  useEffect(() => {
    function handleWindowKeyDown(e: KeyboardEvent) {
      if (anyModalOpen) return;
      if (document.activeElement === textareaRef.current) return;

      const targetEl = e.target as HTMLElement | null;
      if (
        targetEl &&
        (targetEl.tagName === 'INPUT' ||
          targetEl.tagName === 'TEXTAREA' ||
          targetEl.tagName === 'SELECT' ||
          targetEl.isContentEditable)
      ) {
        return;
      }

      if (e.key === 'Escape') {
        e.preventDefault();
        resetRun(true);
        return;
      }

      if (
        document.activeElement?.tagName === 'BUTTON' &&
        (e.key === ' ' || e.key === 'Enter')
      ) {
        return;
      }

      const isCtrlEnter = e.key === 'Enter' && (e.ctrlKey || e.metaKey);
      const isTypingKey =
        !e.ctrlKey &&
        !e.metaKey &&
        !e.altKey &&
        (e.key.length === 1 || e.key === 'Enter' || e.key === 'Tab' || e.key === 'Backspace');

      if (!isTypingKey && !isCtrlEnter) return;

      textareaRef.current?.focus();
      processTypingKey(
        e.key,
        { ctrlKey: e.ctrlKey, metaKey: e.metaKey, altKey: e.altKey },
        () => e.preventDefault(),
      );
    }

    window.addEventListener('keydown', handleWindowKeyDown);
    return () => window.removeEventListener('keydown', handleWindowKeyDown);
  }, [anyModalOpen, processTypingKey, resetRun]);

  function handleTextareaKeyDown(e: React.KeyboardEvent<HTMLTextAreaElement>) {
    processTypingKey(
      e.key,
      { ctrlKey: e.ctrlKey, metaKey: e.metaKey, altKey: e.altKey },
      () => e.preventDefault(),
    );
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
  const isZenDimmed = status === 'running';

  return (
    <div className="space-y-4">
      {/* Zone A: Single Sleek Control Bar */}
      <div
        className={`space-y-2.5 transition-opacity duration-300 ${
          isZenDimmed ? 'opacity-35 hover:opacity-100 focus-within:opacity-100' : 'opacity-100'
        }`}
      >
        <div className="flex flex-wrap items-center justify-between gap-2 rounded-2xl border border-slate-300 bg-white px-2.5 py-2 shadow-sm backdrop-blur-md dark:border-white/[0.08] dark:bg-[#0e131d]/90">
          {/* Left: Track Trigger + Mode Switcher */}
          <div className="flex flex-wrap items-center gap-2">
            <button
              type="button"
              onClick={() => setTrackPickerOpen(true)}
              className="flex items-center gap-2 rounded-xl border border-slate-300 bg-slate-100 px-3 py-1.5 text-xs font-semibold text-slate-900 transition hover:border-emerald-600/60 hover:bg-white dark:border-white/[0.08] dark:bg-white/[0.04] dark:text-slate-100 dark:hover:border-emerald-500/40 dark:hover:bg-white/[0.07]"
              title="Выбрать язык или направление"
            >
              <CategoryIcon category={category} />
              <span>{trackMeta.label}</span>
              <ChevronDown className="h-3.5 w-3.5 text-slate-500 dark:text-slate-400" />
            </button>

            <div className="hidden h-5 w-px bg-slate-300 dark:bg-white/[0.08] sm:block" />

            <div className="flex items-center rounded-xl bg-slate-200/80 p-0.5 ring-1 ring-slate-300/70 dark:bg-white/[0.04] dark:ring-0">
              {MODES.map((item) => {
                const active = mode === item.value;
                return (
                  <button
                    key={item.value}
                    type="button"
                    title={item.desc}
                    onClick={() => setMode(item.value)}
                    className={`flex items-center gap-1.5 rounded-lg px-2.5 py-1.5 text-xs font-medium transition ${
                      active
                        ? item.value === 'sudden_death'
                          ? 'bg-white text-rose-700 shadow-sm ring-1 ring-slate-300/80 dark:bg-rose-500/20 dark:text-rose-300 dark:ring-0'
                          : item.value === 'blind'
                            ? 'bg-white text-purple-700 shadow-sm ring-1 ring-slate-300/80 dark:bg-purple-500/20 dark:text-purple-300 dark:ring-0'
                            : 'bg-white text-emerald-700 shadow-sm ring-1 ring-slate-300/80 dark:bg-emerald-500/15 dark:text-emerald-300 dark:ring-0'
                        : 'text-slate-700 hover:text-slate-950 dark:text-slate-400 dark:hover:text-slate-200'
                    }`}
                  >
                    {item.value === 'blind' && <EyeOff className="h-3.5 w-3.5" />}
                    {item.value === 'sudden_death' && <Skull className="h-3.5 w-3.5" />}
                    {item.value === 'standard' && <Eye className="h-3.5 w-3.5" />}
                    <span>{item.label}</span>
                  </button>
                );
              })}
            </div>
          </div>

          {/* Right: Filters, Course Map, Sound */}
          <div className="flex items-center gap-1.5">
            <button
              type="button"
              onClick={() => setFiltersOpen((v) => !v)}
              className={`relative flex items-center gap-1.5 rounded-xl px-2.5 py-1.5 text-xs font-medium transition ${
                filtersOpen || hasActiveFilters
                  ? 'bg-emerald-500/15 text-emerald-800 ring-1 ring-emerald-600/30 dark:bg-emerald-500/10 dark:text-emerald-300 dark:ring-0'
                  : 'text-slate-700 hover:bg-slate-100 hover:text-slate-950 dark:text-slate-400 dark:hover:bg-white/[0.05] dark:hover:text-slate-200'
              }`}
              title="Фильтр по сложности и длине"
            >
              <SlidersHorizontal className="h-3.5 w-3.5" />
              <span className="hidden sm:inline">Фильтры</span>
              {hasActiveFilters && (
                <span className="h-1.5 w-1.5 rounded-full bg-emerald-500" />
              )}
            </button>

            <button
              type="button"
              onClick={() => setSyllabusOpen(true)}
              className="flex items-center gap-1.5 rounded-xl px-2.5 py-1.5 text-xs font-medium text-slate-700 transition hover:bg-slate-100 hover:text-slate-950 dark:text-slate-400 dark:hover:bg-white/[0.05] dark:hover:text-slate-200"
              title="Открыть карту уроков"
            >
              <BookOpen className="h-3.5 w-3.5 text-emerald-600 dark:text-emerald-400" />
              <span className="hidden sm:inline">Курс</span>
              <span className="rounded-md bg-slate-200 px-1.5 py-0.5 font-mono text-[10px] tabular-nums text-slate-800 dark:bg-white/[0.06] dark:text-slate-300">
                {trackCompletedCount}/{allTrackSnippets.length}
              </span>
            </button>

            <button
              type="button"
              onClick={() => setSoundModalOpen(true)}
              className="flex h-8 w-8 items-center justify-center rounded-xl text-slate-700 transition hover:bg-slate-100 hover:text-slate-950 dark:text-slate-400 dark:hover:bg-white/[0.05] dark:hover:text-slate-200"
              title="Настройки звука клавиш"
              aria-label="Настройки звука"
            >
              {soundPrefs.enabled ? (
                <Volume2 className="h-4 w-4 text-emerald-600 dark:text-emerald-400" />
              ) : (
                <VolumeX className="h-4 w-4 text-slate-500 dark:text-slate-500" />
              )}
            </button>
          </div>
        </div>

        {/* Collapsible Inline Filter Strip */}
        {filtersOpen && (
          <div className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-slate-300 bg-white px-3.5 py-2.5 text-xs shadow-sm dark:border-white/[0.07] dark:bg-[#0e131d]/75">
            <div className="flex flex-wrap items-center gap-x-5 gap-y-2">
              <div className="flex flex-wrap items-center gap-1">
                <span className="mr-1.5 text-[11px] font-medium text-slate-600 dark:text-slate-400">
                  Уровень:
                </span>
                {DIFFICULTY_PILLS.map((opt) => (
                  <button
                    key={opt.value}
                    type="button"
                    onClick={() => {
                      setDifficulty(opt.value);
                      setSnippetIdx(0);
                    }}
                    className={`rounded-lg px-2.5 py-1 text-[11px] font-medium transition ${
                      difficulty === opt.value
                        ? 'bg-emerald-600/15 text-emerald-800 ring-1 ring-emerald-600/30 dark:bg-emerald-500/15 dark:text-emerald-300 dark:ring-0'
                        : 'text-slate-700 hover:bg-slate-100 hover:text-slate-950 dark:text-slate-400 dark:hover:bg-white/[0.05] dark:hover:text-slate-200'
                    }`}
                  >
                    {opt.label}
                  </button>
                ))}
              </div>

              <div className="flex flex-wrap items-center gap-1">
                <span className="mr-1.5 text-[11px] font-medium text-slate-600 dark:text-slate-400">
                  Длина:
                </span>
                {LENGTH_PILLS.map((opt) => (
                  <button
                    key={opt.value}
                    type="button"
                    onClick={() => {
                      setLengthFilter(opt.value);
                      setSnippetIdx(0);
                    }}
                    className={`rounded-lg px-2.5 py-1 text-[11px] font-medium transition ${
                      lengthFilter === opt.value
                        ? 'bg-emerald-600/15 text-emerald-800 ring-1 ring-emerald-600/30 dark:bg-emerald-500/15 dark:text-emerald-300 dark:ring-0'
                        : 'text-slate-700 hover:bg-slate-100 hover:text-slate-950 dark:text-slate-400 dark:hover:bg-white/[0.05] dark:hover:text-slate-200'
                    }`}
                  >
                    {opt.label}
                  </button>
                ))}
              </div>
            </div>

            {hasActiveFilters && (
              <button
                type="button"
                onClick={() => {
                  setDifficulty('all');
                  setLengthFilter('all');
                  setSnippetIdx(0);
                }}
                className="text-[11px] font-medium text-slate-600 underline-offset-2 hover:text-slate-950 hover:underline dark:text-slate-400 dark:hover:text-slate-200"
              >
                Сбросить
              </button>
            )}
          </div>
        )}
      </div>

      {/* Zone B: Hero Typing Workspace */}
      <div className="space-y-3 pt-1">
        {/* Typographic Telemetry & Lesson Pager */}
        <div className="flex flex-wrap items-baseline justify-between gap-3 px-1">
          <div className="flex flex-wrap items-baseline gap-x-5 gap-y-1.5 tabular-nums">
            <div className="flex items-baseline gap-1.5">
              <span className="font-mono text-2xl font-bold tracking-tight text-emerald-700 dark:text-emerald-400 sm:text-[28px]">
                {Math.round(liveMetrics.wpm)}
              </span>
              <span className="text-[11px] font-semibold uppercase tracking-wider text-slate-600 dark:text-slate-500">
                WPM
              </span>
            </div>

            <div className="flex items-baseline gap-1.5 text-sm">
              <span className="text-xs text-slate-600 dark:text-slate-500">Точность</span>
              <span className="font-mono font-semibold text-slate-950 dark:text-slate-200">
                {liveMetrics.accuracy.toFixed(1)}%
              </span>
              {charsIncorrect > 0 && (
                <span className="font-mono text-[11px] text-rose-600 dark:text-rose-400">
                  ({charsIncorrect} ош.)
                </span>
              )}
            </div>

            <div className="flex items-baseline gap-1.5 text-sm">
              <span className="text-xs text-slate-600 dark:text-slate-500">Серия</span>
              <span className="font-mono font-semibold text-amber-700 dark:text-amber-400">
                x{streak}
              </span>
            </div>

            <div className="flex items-baseline gap-1.5 text-sm">
              <span className="font-mono text-xs text-slate-700 dark:text-slate-400">
                {(elapsedMs / 1000).toFixed(1)}s
              </span>
            </div>
          </div>

          <div className="flex items-center gap-1">
            <button
              type="button"
              onClick={handlePrevSnippet}
              title="Предыдущий урок"
              aria-label="Предыдущий урок"
              className="flex h-7 w-7 items-center justify-center rounded-lg border border-slate-300/90 bg-white text-slate-700 shadow-sm transition hover:border-slate-400 hover:text-slate-950 dark:border-transparent dark:bg-transparent dark:text-slate-400 dark:shadow-none dark:hover:bg-white/[0.06] dark:hover:text-slate-100"
            >
              <ChevronLeft className="h-4 w-4" />
            </button>
            <button
              type="button"
              onClick={() => setSyllabusOpen(true)}
              className="rounded-lg border border-slate-300/90 bg-white px-2.5 py-1 font-mono text-xs tabular-nums text-slate-800 shadow-sm transition hover:border-slate-400 hover:text-slate-950 dark:border-transparent dark:bg-transparent dark:text-slate-300 dark:shadow-none dark:hover:bg-white/[0.06] dark:hover:text-white"
              title="Выбрать урок из карты курса"
            >
              Урок {safeIdx + 1} / {filteredSnippets.length}
            </button>
            <button
              type="button"
              onClick={handleNextSnippet}
              title="Следующий урок"
              aria-label="Следующий урок"
              className="flex h-7 w-7 items-center justify-center rounded-lg border border-slate-300/90 bg-white text-slate-700 shadow-sm transition hover:border-slate-400 hover:text-slate-950 dark:border-transparent dark:bg-transparent dark:text-slate-400 dark:shadow-none dark:hover:bg-white/[0.06] dark:hover:text-slate-100"
            >
              <ChevronRight className="h-4 w-4" />
            </button>
          </div>
        </div>

        {/* Wrong Keyboard Layout Alert */}
        {layoutWarning && (
          <div className="flex items-center gap-2.5 rounded-xl border border-amber-500/50 bg-amber-500/15 px-4 py-2.5 text-xs font-medium text-amber-950 dark:border-amber-500/40 dark:bg-amber-500/10 dark:text-amber-200">
            <Languages className="h-4 w-4 shrink-0 text-amber-700 dark:text-amber-400" />
            <span>{layoutWarning}</span>
          </div>
        )}

        {/* Code Editor Card — Unblurred, Crisp, Immediate */}
        <div
          onClick={() => textareaRef.current?.focus()}
          className={`relative cursor-text overflow-hidden rounded-2xl border bg-white transition-colors dark:bg-[#0e131d] dark:shadow-2xl dark:shadow-black/40 ${
            status === 'failed'
              ? 'border-rose-500 ring-2 ring-rose-500/15 dark:border-rose-500/60 dark:ring-0'
              : focused || status === 'running'
                ? 'border-emerald-500 shadow-md shadow-emerald-950/[0.06] ring-2 ring-emerald-500/15 dark:border-emerald-500/40 dark:ring-0'
                : 'border-slate-300 shadow-md shadow-slate-900/[0.06] dark:border-white/[0.08]'
          }`}
        >
          {/* Integrated Progress Line */}
          <div className="h-[3px] w-full bg-slate-200 dark:h-[2px] dark:bg-white/[0.04]">
            <div
              className="h-full bg-gradient-to-r from-emerald-500 to-teal-400 transition-all duration-150"
              style={{ width: `${liveMetrics.progress}%` }}
            />
          </div>

          {/* Minimal Editor Header */}
          <div className="flex flex-wrap items-center justify-between gap-2 border-b border-slate-200 bg-slate-50/95 px-5 py-3 dark:border-white/[0.06] dark:bg-transparent sm:px-6">
            <div className="flex flex-wrap items-center gap-2 text-xs">
              <span className="font-semibold text-slate-900 dark:text-slate-100">
                {currentSnippet?.title ?? 'Snippet'}
              </span>
              <span className="text-slate-400 dark:text-slate-600">·</span>
              <span className="font-mono text-[11px] text-slate-600 dark:text-slate-400">
                {diffMeta.short} · {lengthMeta.short} · {target.length} симв.
              </span>
            </div>

            <div className="flex items-center gap-2 text-xs">
              {mode === 'blind' && (
                <span className="rounded-md bg-purple-500/15 px-2 py-0.5 font-mono text-[10px] font-medium text-purple-800 dark:text-purple-300">
                  BLIND
                </span>
              )}
              {mode === 'sudden_death' && (
                <span className="rounded-md bg-rose-500/15 px-2 py-0.5 font-mono text-[10px] font-medium text-rose-800 dark:text-rose-300">
                  SUDDEN DEATH
                </span>
              )}
              {status === 'idle' && (
                <span className="flex items-center gap-1.5 text-[11px] font-medium text-emerald-700 dark:text-emerald-400">
                  <span className="h-1.5 w-1.5 animate-pulse rounded-full bg-emerald-600 dark:bg-emerald-500" />
                  Начните печатать ({trackMeta.script === 'latin' ? 'EN' : 'RU / KZ'})
                </span>
              )}
              {status === 'running' && (
                <span className="font-mono text-[11px] text-slate-500 dark:text-slate-500">
                  Esc — заново
                </span>
              )}
            </div>
          </div>

          <textarea
            ref={textareaRef}
            value=""
            onChange={() => {}}
            onKeyDown={handleTextareaKeyDown}
            onFocus={() => setFocused(true)}
            onBlur={() => setFocused(false)}
            spellCheck={false}
            autoComplete="off"
            autoCorrect="off"
            autoCapitalize="off"
            aria-label="Поле ввода тренажёра слепой печати"
            className="sr-only"
          />

          <div className="thin-scrollbar relative max-h-[420px] overflow-y-auto p-6 font-mono text-[16px] leading-8 sm:p-8 sm:text-[18px] sm:leading-9">
            <div className="overflow-x-auto select-none">
              {lines.map((line, lineIdx) => (
                <div key={lineIdx} className="flex">
                  <span className="mr-5 w-6 shrink-0 text-right text-xs leading-8 text-slate-400 dark:text-slate-600 sm:leading-9">
                    {lineIdx + 1}
                  </span>
                  <div className="whitespace-pre-wrap break-all">
                    {line.chars.map((ch, offset) => {
                      const globalIdx = line.startIdx + offset;
                      const entry = entries[globalIdx];
                      const isCurrent =
                        globalIdx === cursor && status !== 'completed' && status !== 'failed';
                      const isNewline = ch === '\n';

                      let charClass = 'text-slate-600 dark:text-slate-500';
                      let displayChar = isNewline ? '↵' : ch;

                      if (entry) {
                        if (isBlindMasked) {
                          charClass = 'text-purple-700 dark:text-purple-300/90';
                          if (!isNewline && ch !== ' ') {
                            displayChar = '•';
                          }
                        } else if (entry.correct) {
                          charClass = entry.autoIndented
                            ? 'text-emerald-700/45 dark:text-emerald-400/45'
                            : 'text-emerald-700 dark:text-emerald-400';
                        } else {
                          charClass =
                            'rounded bg-rose-500/20 text-rose-800 underline decoration-rose-600 dark:bg-rose-500/25 dark:text-rose-300 dark:decoration-rose-400';
                        }
                      } else if (isCurrent) {
                        charClass =
                          'rounded-[3px] bg-emerald-500/20 text-slate-950 dark:bg-emerald-500/15 dark:text-white';
                      }

                      return (
                        <span
                          key={globalIdx}
                          ref={isCurrent ? caretRef : undefined}
                          className={`relative inline-block ${
                            isNewline ? 'ml-0.5 text-xs opacity-60' : ''
                          } ${charClass}`}
                        >
                          {isCurrent && (
                            <span
                              className={`caret-pulse absolute -left-[1px] top-1.5 bottom-1.5 w-[2px] rounded-full bg-emerald-600 dark:bg-emerald-400 ${
                                focused ? 'shadow-[0_0_8px_#10b981]' : 'opacity-80'
                              }`}
                            />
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

        {/* Quiet Action Strip */}
        <div
          className={`flex flex-wrap items-center justify-center gap-1.5 text-xs transition-opacity duration-300 ${
            isZenDimmed ? 'opacity-35 hover:opacity-100' : 'opacity-100'
          }`}
        >
          <button
            type="button"
            onClick={() => resetRun(true)}
            className="flex items-center gap-1.5 rounded-xl border border-slate-300/90 bg-white px-3 py-1.5 font-medium text-slate-700 shadow-sm transition hover:border-slate-400 hover:bg-slate-50 hover:text-slate-950 dark:border-transparent dark:bg-transparent dark:text-slate-400 dark:shadow-none dark:hover:bg-white/[0.06] dark:hover:text-slate-100"
          >
            <RotateCcw className="h-3.5 w-3.5" />
            <span>Заново</span>
            <kbd className="hidden rounded border border-slate-300 bg-slate-100 px-1 py-0.5 font-mono text-[10px] text-slate-600 dark:border-white/[0.08] dark:bg-white/[0.04] dark:text-slate-400 sm:inline">
              Esc
            </kbd>
          </button>

          <button
            type="button"
            onClick={handleNextSnippet}
            className="flex items-center gap-1.5 rounded-xl border border-slate-300/90 bg-white px-3 py-1.5 font-medium text-slate-700 shadow-sm transition hover:border-slate-400 hover:bg-slate-50 hover:text-slate-950 dark:border-transparent dark:bg-transparent dark:text-slate-400 dark:shadow-none dark:hover:bg-white/[0.06] dark:hover:text-slate-100"
          >
            <span>Следующий</span>
            <ArrowRight className="h-3.5 w-3.5" />
          </button>

          <button
            type="button"
            onClick={handleRandomSnippet}
            className="flex items-center gap-1.5 rounded-xl border border-slate-300/90 bg-white px-3 py-1.5 font-medium text-slate-700 shadow-sm transition hover:border-slate-400 hover:bg-slate-50 hover:text-slate-950 dark:border-transparent dark:bg-transparent dark:text-slate-400 dark:shadow-none dark:hover:bg-white/[0.06] dark:hover:text-slate-100"
          >
            <Shuffle className="h-3.5 w-3.5" />
            <span>Случайный</span>
          </button>

          <span className="mx-1 h-4 w-px bg-slate-300 dark:bg-white/[0.08]" />

          <button
            type="button"
            onClick={() => setShowGuide((v) => !v)}
            className={`flex items-center gap-1.5 rounded-xl border px-3 py-1.5 font-medium transition ${
              showGuide
                ? 'border-sky-500/50 bg-sky-50 text-sky-800 shadow-sm dark:border-transparent dark:bg-sky-500/10 dark:text-sky-300 dark:shadow-none'
                : 'border-slate-300/90 bg-white text-slate-700 shadow-sm hover:border-slate-400 hover:bg-slate-50 hover:text-slate-950 dark:border-transparent dark:bg-transparent dark:text-slate-400 dark:shadow-none dark:hover:bg-white/[0.06] dark:hover:text-slate-100'
            }`}
          >
            <BookOpen className="h-3.5 w-3.5" />
            <span>Разбор кода</span>
          </button>
        </div>
      </div>

      {/* Zone C: Calm Collapsible Learning Card */}
      {showGuide && currentSnippet && status !== 'completed' && (
        <div
          className={`rounded-2xl border border-slate-300 bg-white px-5 py-4 shadow-sm transition-opacity duration-300 dark:border-white/[0.06] dark:bg-white/[0.02] dark:shadow-none ${
            isZenDimmed ? 'opacity-35 hover:opacity-100' : 'opacity-100'
          }`}
        >
          <div className="mb-1.5 flex flex-wrap items-center justify-between gap-2">
            <div className="flex items-center gap-2 text-xs">
              <span className="font-semibold text-slate-900 dark:text-slate-200">
                О чём этот код
              </span>
              {currentSnippet.topic && (
                <>
                  <span className="text-slate-400 dark:text-slate-600">·</span>
                  <span className="font-medium text-sky-700 dark:text-sky-400">
                    {currentSnippet.topic}
                  </span>
                </>
              )}
            </div>
            <button
              type="button"
              onClick={() => setShowGuide(false)}
              className="text-[11px] font-medium text-slate-500 transition hover:text-slate-900 dark:text-slate-500 dark:hover:text-slate-300"
            >
              Скрыть
            </button>
          </div>

          <p className="text-sm leading-relaxed text-slate-700 dark:text-slate-300">
            {currentSnippet.summary || trackMeta.hint}
          </p>

          {currentSnippet.keyConcepts && currentSnippet.keyConcepts.length > 0 && (
            <div className="mt-3 flex flex-wrap items-center gap-1.5">
              {currentSnippet.keyConcepts.map((concept) => (
                <span
                  key={concept}
                  className="rounded-lg border border-slate-300 bg-slate-100 px-2.5 py-1 font-mono text-[11px] text-emerald-800 dark:border-white/[0.07] dark:bg-white/[0.03] dark:text-emerald-300"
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
        <div className="flex flex-wrap items-center justify-between gap-4 rounded-2xl border border-rose-500/35 bg-rose-500/10 p-5">
          <div className="flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-rose-500/20 text-rose-600 dark:text-rose-400">
              <AlertTriangle className="h-5 w-5" />
            </div>
            <div>
              <h3 className="text-sm font-bold text-rose-900 dark:text-rose-200">
                Sudden Death — забег остановлен на первой ошибке
              </h3>
              <p className="mt-0.5 text-xs text-rose-700 dark:text-rose-300/80">
                Пройдено {liveMetrics.progress}% сниппета со скоростью{' '}
                {Math.round(liveMetrics.wpm)} WPM.
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={() => resetRun(true)}
            className="rounded-xl bg-rose-500 px-4 py-2 text-xs font-semibold text-white transition hover:bg-rose-400"
          >
            Попробовать снова (Esc)
          </button>
        </div>
      )}

      {/* Completed Summary */}
      {status === 'completed' && (
        <div className="space-y-4 rounded-2xl border border-emerald-500/45 bg-white p-5 shadow-lg dark:border-emerald-500/25 dark:bg-[#0e131d] sm:p-6">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h3 className="text-lg font-bold text-slate-900 dark:text-white">Забег завершён!</h3>
              <p className="text-xs text-slate-600 dark:text-slate-400">
                {trackMeta.label} · «{currentSnippet?.title}» · режим{' '}
                <span className="font-mono">{mode}</span>
              </p>
            </div>

            {user ? (
              <div className="inline-flex items-center gap-2 rounded-xl border border-emerald-500/35 bg-emerald-500/10 px-3 py-1.5 text-xs font-medium text-emerald-800 dark:text-emerald-300">
                <Cloud className="h-3.5 w-3.5" />
                {saving
                  ? 'Сохранение в облако...'
                  : saveOutcome?.isNewRecord
                    ? 'Новый рекорд сохранён в облаке'
                    : 'Лучший рекорд в облаке актуален'}
              </div>
            ) : (
              <div className="flex flex-wrap items-center gap-2">
                <span className="inline-flex items-center gap-1.5 rounded-xl border border-slate-300 bg-slate-100 px-3 py-1.5 text-xs text-slate-700 dark:border-white/[0.08] dark:bg-white/[0.03] dark:text-slate-300">
                  <HardDrive className="h-3.5 w-3.5 text-sky-600 dark:text-sky-400" />
                  Сохранено локально в браузере
                </span>
                <button
                  type="button"
                  onClick={onOpenAuth}
                  className="rounded-xl bg-emerald-600 px-3 py-1.5 text-xs font-semibold text-white transition hover:bg-emerald-700 dark:bg-emerald-500 dark:text-slate-950 dark:hover:bg-emerald-400"
                >
                  Войти для общего топа
                </button>
              </div>
            )}
          </div>

          {saveOutcome && (
            <div
              className={`flex items-center gap-2.5 rounded-xl border px-4 py-3 text-xs font-medium ${
                saveOutcome.isNewRecord
                  ? 'border-amber-500/45 bg-amber-500/10 text-amber-950 dark:text-amber-200'
                  : 'border-slate-300 bg-slate-50 text-slate-800 dark:border-white/[0.08] dark:bg-white/[0.02] dark:text-slate-300'
              }`}
            >
              <Trophy
                className={`h-4 w-4 shrink-0 ${
                  saveOutcome.isNewRecord
                    ? 'text-amber-600 dark:text-amber-400'
                    : 'text-slate-500 dark:text-slate-400'
                }`}
              />
              {saveOutcome.isNewRecord ? (
                <span>
                  <strong>Новый личный рекорд по {trackMeta.label}!</strong>{' '}
                  {saveOutcome.previousBestWpm !== null
                    ? `Предыдущий рекорд (${Math.round(saveOutcome.previousBestWpm)} WPM) улучшен до ${Math.round(liveMetrics.wpm)} WPM.`
                    : `Первый рекорд по этому треку: ${Math.round(liveMetrics.wpm)} WPM.`}
                </span>
              ) : (
                <span>
                  Ваш лучший рекорд по <strong>{trackMeta.label}</strong> (
                  <strong>{Math.round(saveOutcome.previousBestWpm ?? 0)} WPM</strong>) остался
                  прежним.
                </span>
              )}
            </div>
          )}

          <div className="grid grid-cols-2 gap-3 tabular-nums sm:grid-cols-4">
            <div className="rounded-xl border border-slate-200 bg-slate-50 p-3 dark:border-transparent dark:bg-white/[0.03]">
              <div className="text-[11px] uppercase tracking-wider text-slate-600 dark:text-slate-500">Чистый WPM</div>
              <div className="font-mono text-2xl font-bold text-emerald-700 dark:text-emerald-400">
                {Math.round(liveMetrics.wpm)}
              </div>
            </div>
            <div className="rounded-xl border border-slate-200 bg-slate-50 p-3 dark:border-transparent dark:bg-white/[0.03]">
              <div className="text-[11px] uppercase tracking-wider text-slate-600 dark:text-slate-500">Raw WPM</div>
              <div className="font-mono text-2xl font-bold text-slate-900 dark:text-slate-200">
                {Math.round(liveMetrics.rawWpm)}
              </div>
            </div>
            <div className="rounded-xl border border-slate-200 bg-slate-50 p-3 dark:border-transparent dark:bg-white/[0.03]">
              <div className="text-[11px] uppercase tracking-wider text-slate-600 dark:text-slate-500">Точность</div>
              <div className="font-mono text-2xl font-bold text-sky-700 dark:text-sky-300">
                {liveMetrics.accuracy.toFixed(1)}%
              </div>
            </div>
            <div className="rounded-xl border border-slate-200 bg-slate-50 p-3 dark:border-transparent dark:bg-white/[0.03]">
              <div className="text-[11px] uppercase tracking-wider text-slate-600 dark:text-slate-500">Время</div>
              <div className="font-mono text-2xl font-bold text-slate-900 dark:text-white">
                {(elapsedMs / 1000).toFixed(1)}s
              </div>
            </div>
          </div>

          {currentSnippet && (
            <div className="rounded-xl border border-sky-500/30 bg-sky-500/5 p-4">
              <div className="mb-1 flex items-center gap-2 text-xs font-bold uppercase tracking-wider text-sky-800 dark:text-sky-300">
                <Sparkles className="h-3.5 w-3.5" />
                Что вы только что закрепили: {currentSnippet.topic || currentSnippet.title}
              </div>
              <p className="text-sm text-slate-700 dark:text-slate-300">{currentSnippet.summary}</p>
              {currentSnippet.keyConcepts && currentSnippet.keyConcepts.length > 0 && (
                <div className="mt-2.5 flex flex-wrap gap-1.5">
                  {currentSnippet.keyConcepts.map((concept) => (
                    <span
                      key={concept}
                      className="rounded-md bg-white px-2 py-0.5 font-mono text-[11px] text-emerald-800 ring-1 ring-slate-300 dark:bg-white/[0.04] dark:text-emerald-300 dark:ring-white/[0.08]"
                    >
                      {concept}
                    </span>
                  ))}
                </div>
              )}
            </div>
          )}

          <Suspense fallback={<div className="h-24 rounded-xl bg-slate-100 dark:bg-white/[0.03]" />}>
            <WpmChart points={wpmHistory} />
          </Suspense>

          <div className="flex flex-wrap justify-end gap-2">
            <button
              type="button"
              onClick={() => resetRun(true)}
              className="flex items-center gap-1.5 rounded-xl border border-slate-300 bg-white px-4 py-2 text-xs font-medium text-slate-800 shadow-sm transition hover:border-slate-400 hover:bg-slate-50 dark:border-white/[0.1] dark:bg-white/[0.04] dark:text-slate-200 dark:shadow-none dark:hover:bg-white/[0.08]"
            >
              <RotateCcw className="h-3.5 w-3.5" />
              Повторить
            </button>
            {mode !== 'blind' && (
              <button
                type="button"
                onClick={handlePracticeBlindSame}
                className="flex items-center gap-1.5 rounded-xl border border-purple-500/45 bg-purple-500/10 px-4 py-2 text-xs font-semibold text-purple-900 transition hover:bg-purple-500/20 dark:text-purple-200"
              >
                <EyeOff className="h-3.5 w-3.5" />
                Закрепить вслепую (Blind)
              </button>
            )}
            <button
              type="button"
              onClick={handleNextSnippet}
              className="flex items-center gap-1.5 rounded-xl bg-emerald-600 px-4 py-2 text-xs font-semibold text-white transition hover:bg-emerald-700 dark:bg-emerald-500 dark:text-slate-950 dark:hover:bg-emerald-400"
            >
              Следующий урок
              <ArrowRight className="h-3.5 w-3.5" />
            </button>
          </div>
        </div>
      )}

      {soundModalOpen && (
        <Suspense fallback={null}>
          <SoundSettingsModal
            prefs={soundPrefs}
            onChange={updateSoundPrefs}
            onClose={() => setSoundModalOpen(false)}
          />
        </Suspense>
      )}

      {trackPickerOpen && (
        <Suspense fallback={null}>
          <TrackPickerModal
            open={trackPickerOpen}
            onClose={() => setTrackPickerOpen(false)}
            activeCategory={category}
            activeLanguage={language}
            snippets={snippets}
            completedSlugs={completedSlugs}
            onSelectTrack={handleSelectTrack}
          />
        </Suspense>
      )}

      {syllabusOpen && (
        <Suspense fallback={null}>
          <SyllabusModal
            open={syllabusOpen}
            onClose={() => setSyllabusOpen(false)}
            trackLabel={trackMeta.label}
            trackDescription={trackMeta.hint}
            snippets={allTrackSnippets}
            currentSlug={currentSnippet?.slug ?? ''}
            completedSlugs={completedSlugs}
            onSelectLesson={(slug) => {
              setDifficulty('all');
              setLengthFilter('all');
              const nextIdx = allTrackSnippets.findIndex((s) => s.slug === slug);
              setSnippetIdx(nextIdx >= 0 ? nextIdx : 0);
            }}
          />
        </Suspense>
      )}
    </div>
  );
}
