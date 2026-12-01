import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  EyeOff,
  Trophy,
  Terminal,
  History,
  LogIn,
  LogOut,
  ShieldCheck,
  User as UserIcon,
  Sun,
  Moon,
} from 'lucide-react';
import { api } from './lib/api';
import { FALLBACK_SNIPPETS } from './lib/fallbackSnippets';
import {
  clearGuestRuns,
  computeGuestStats,
  loadGuestRuns,
  saveGuestRun,
} from './lib/guestStorage';
import { applyTheme, loadTheme, type ThemeMode } from './lib/theme';
import { AuthModal } from './components/AuthModal';
import { LeaderboardPanel } from './components/LeaderboardPanel';
import { RecordsPanel } from './components/RecordsPanel';
import { TypingArena } from './components/TypingArena';
import type {
  GameMode,
  Language,
  RunSaveOutcome,
  Snippet,
  TypingRun,
  User,
  UserStats,
} from './types';

type Tab = 'arena' | 'leaderboard' | 'records';

const EMPTY_STATS: UserStats = {
  totalRuns: 0,
  bestWpm: 0,
  avgWpm: 0,
  avgAccuracy: 0,
};

export function App() {
  const [activeTab, setActiveTab] = useState<Tab>('arena');
  const [theme, setTheme] = useState<ThemeMode>(() => loadTheme());
  const [user, setUser] = useState<User | null>(null);
  const [snippets, setSnippets] = useState<Snippet[]>(FALLBACK_SNIPPETS);
  const [guestRuns, setGuestRuns] = useState<TypingRun[]>(() => loadGuestRuns());
  const [cloudRuns, setCloudRuns] = useState<TypingRun[]>([]);
  const [cloudStats, setCloudStats] = useState<UserStats>(EMPTY_STATS);
  const [authModalOpen, setAuthModalOpen] = useState(false);
  const [leaderboardRefreshKey, setLeaderboardRefreshKey] = useState(0);
  const [saveError, setSaveError] = useState<string | null>(null);

  const toggleTheme = () => {
    const next: ThemeMode = theme === 'dark' ? 'light' : 'dark';
    setTheme(next);
    applyTheme(next);
  };

  const loadCloudData = useCallback(async () => {
    try {
      const data = await api.getMyRuns();
      setCloudRuns(data.runs);
      setCloudStats(data.stats);
    } catch {
      // Ignore transient errors on initial load
    }
  }, []);

  useEffect(() => {
    api
      .getMe()
      .then((res) => setUser(res.user))
      .catch(() => setUser(null));

    api
      .getSnippets()
      .then((res) => {
        if (res.snippets.length > 0) {
          setSnippets(res.snippets);
        }
      })
      .catch(() => {
        // Fallback snippets remain active if API is temporarily unreachable
      });
  }, []);

  useEffect(() => {
    if (user) {
      void loadCloudData();
    } else {
      setCloudRuns([]);
      setCloudStats(EMPTY_STATS);
    }
  }, [user, loadCloudData]);

  const guestStats = useMemo(() => computeGuestStats(guestRuns), [guestRuns]);
  const displayedRuns = user ? cloudRuns : guestRuns;
  const displayedStats = user ? cloudStats : guestStats;

  async function handleRunComplete(result: {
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
  }): Promise<RunSaveOutcome> {
    setSaveError(null);

    if (!user) {
      // Guest runs stay strictly in localStorage (1 best record per language) and NEVER go to PostgreSQL
      const saved = saveGuestRun({
        language: result.language,
        mode: result.mode,
        wpm: result.wpm,
        rawWpm: result.rawWpm,
        accuracy: result.accuracy,
        durationMs: result.durationMs,
        charsCorrect: result.charsCorrect,
        charsIncorrect: result.charsIncorrect,
        snippetTitle: result.snippetTitle,
      });
      setGuestRuns(loadGuestRuns());
      return {
        isNewRecord: saved.isNewRecord,
        previousBestWpm: saved.previousBestWpm,
      };
    }

    const validSnippetId =
      result.snippetId && !result.snippetId.startsWith('00000000-') ? result.snippetId : null;

    try {
      const saved = await api.submitRun({
        snippetId: validSnippetId,
        language: result.language,
        mode: result.mode,
        durationMs: result.durationMs,
        charsCorrect: result.charsCorrect,
        charsIncorrect: result.charsIncorrect,
      });
      await loadCloudData();
      setLeaderboardRefreshKey((k) => k + 1);
      return {
        isNewRecord: saved.isNewRecord,
        previousBestWpm: saved.previousBestWpm,
      };
    } catch (err) {
      setSaveError(err instanceof Error ? err.message : 'Не удалось сохранить результат в БД');
      return { isNewRecord: false, previousBestWpm: null };
    }
  }

  async function handleLogout() {
    await api.logout().catch(() => {});
    setUser(null);
  }

  function handleClearLocal() {
    clearGuestRuns();
    setGuestRuns([]);
  }

  return (
    <div className="flex min-h-screen flex-col">
      {/* Top Navigation */}
      <header className="sticky top-0 z-30 border-b border-slate-200/90 bg-white/85 backdrop-blur-xl dark:border-slate-800/80 dark:bg-obsidian-950/80">
        <div className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-3 px-4 py-3 sm:px-6">
          <div className="flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-gradient-to-br from-emerald-500/20 to-sky-500/20 text-emerald-600 ring-1 ring-emerald-500/40 dark:text-emerald-400">
              <EyeOff className="h-5 w-5" />
            </div>
            <div>
              <div className="flex items-center gap-2">
                <span className="text-lg font-extrabold tracking-tight text-slate-900 dark:text-white">
                  Blind<span className="text-emerald-600 dark:text-emerald-400">Code</span>
                </span>
                <span className="hidden rounded-md bg-emerald-500/10 px-1.5 py-0.5 font-mono text-[10px] font-semibold tracking-wider text-emerald-700 ring-1 ring-emerald-500/25 dark:text-emerald-300 sm:inline-block">
                  SPEED · CODE · BLIND
                </span>
              </div>
              <p className="text-[11px] text-slate-500 dark:text-slate-400">
                Тренажёр слепой печати на реальном коде
              </p>
            </div>
          </div>

          <nav className="flex items-center gap-1 rounded-xl bg-slate-100 p-1 ring-1 ring-slate-200 dark:bg-obsidian-900 dark:ring-slate-800">
            <button
              type="button"
              onClick={() => setActiveTab('arena')}
              className={`flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-semibold transition ${
                activeTab === 'arena'
                  ? 'bg-white text-emerald-700 shadow-sm dark:bg-emerald-500/20 dark:text-emerald-300'
                  : 'text-slate-600 hover:text-slate-900 dark:text-slate-400 dark:hover:text-slate-200'
              }`}
            >
              <Terminal className="h-3.5 w-3.5" />
              Тренажёр
            </button>
            <button
              type="button"
              onClick={() => setActiveTab('leaderboard')}
              className={`flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-semibold transition ${
                activeTab === 'leaderboard'
                  ? 'bg-white text-emerald-700 shadow-sm dark:bg-emerald-500/20 dark:text-emerald-300'
                  : 'text-slate-600 hover:text-slate-900 dark:text-slate-400 dark:hover:text-slate-200'
              }`}
            >
              <Trophy className="h-3.5 w-3.5" />
              Таблица рекордов
            </button>
            <button
              type="button"
              onClick={() => setActiveTab('records')}
              className={`flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-semibold transition ${
                activeTab === 'records'
                  ? 'bg-white text-emerald-700 shadow-sm dark:bg-emerald-500/20 dark:text-emerald-300'
                  : 'text-slate-600 hover:text-slate-900 dark:text-slate-400 dark:hover:text-slate-200'
              }`}
            >
              <History className="h-3.5 w-3.5" />
              Мои рекорды
              {displayedRuns.length > 0 && (
                <span className="rounded-md bg-slate-200 px-1.5 py-0.5 font-mono text-[10px] text-slate-700 dark:bg-slate-800 dark:text-slate-300">
                  {displayedRuns.length}/18
                </span>
              )}
            </button>
          </nav>

          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={toggleTheme}
              title={theme === 'dark' ? 'Включить светлую тему' : 'Включить тёмную тему'}
              aria-label="Переключить тему"
              className="flex h-8 w-8 items-center justify-center rounded-xl border border-slate-200 bg-slate-100 text-slate-700 transition hover:border-slate-300 hover:text-slate-950 dark:border-slate-700/80 dark:bg-obsidian-900 dark:text-slate-300 dark:hover:border-slate-600 dark:hover:text-white"
            >
              {theme === 'dark' ? (
                <Sun className="h-4 w-4 text-amber-400" />
              ) : (
                <Moon className="h-4 w-4 text-slate-700" />
              )}
            </button>

            {user ? (
              <>
                <div className="flex items-center gap-2 rounded-xl border border-emerald-500/30 bg-emerald-500/10 px-3 py-1.5 text-xs font-semibold text-emerald-800 dark:text-emerald-200">
                  <UserIcon className="h-3.5 w-3.5 text-emerald-600 dark:text-emerald-400" />
                  {user.username}
                </div>
                <button
                  type="button"
                  onClick={handleLogout}
                  className="flex items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 py-1.5 text-xs font-medium text-slate-700 transition hover:border-slate-300 hover:text-slate-950 dark:border-slate-700/80 dark:bg-obsidian-900 dark:text-slate-300 dark:hover:border-slate-600 dark:hover:text-white"
                >
                  <LogOut className="h-3.5 w-3.5" />
                  Выйти
                </button>
              </>
            ) : (
              <>
                <span className="hidden rounded-xl border border-sky-500/30 bg-sky-500/10 px-2.5 py-1.5 text-[11px] font-medium text-sky-800 dark:text-sky-200 sm:inline-block">
                  Гость (Local)
                </span>
                <button
                  type="button"
                  onClick={() => setAuthModalOpen(true)}
                  className="flex items-center gap-1.5 rounded-xl bg-emerald-500 px-3.5 py-1.5 text-xs font-semibold text-white transition hover:bg-emerald-600 dark:text-obsidian-950 dark:hover:bg-emerald-400"
                >
                  <LogIn className="h-3.5 w-3.5" />
                  Войти / Регистрация
                </button>
              </>
            )}
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="mx-auto w-full max-w-6xl flex-1 px-4 py-6 sm:px-6 sm:py-8">
        {saveError && (
          <div className="mb-4 rounded-xl border border-rose-500/40 bg-rose-500/10 px-4 py-3 text-xs text-rose-700 dark:text-rose-300">
            {saveError}
          </div>
        )}

        {activeTab === 'arena' && (
          <TypingArena
            snippets={snippets}
            user={user}
            onRunComplete={handleRunComplete}
            onOpenAuth={() => setAuthModalOpen(true)}
          />
        )}

        {activeTab === 'leaderboard' && (
          <LeaderboardPanel
            user={user}
            guestRuns={guestRuns}
            refreshKey={leaderboardRefreshKey}
          />
        )}

        {activeTab === 'records' && (
          <RecordsPanel
            user={user}
            stats={displayedStats}
            runs={displayedRuns}
            onClearLocal={handleClearLocal}
            onOpenAuth={() => setAuthModalOpen(true)}
          />
        )}
      </main>

      {/* Footer */}
      <footer className="border-t border-slate-200/80 bg-white/70 py-4 dark:border-slate-800/70 dark:bg-obsidian-950/60">
        <div className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-2 px-4 text-[11px] text-slate-500 sm:px-6">
          <span className="flex items-center gap-1.5">
            <ShieldCheck className="h-3.5 w-3.5 text-emerald-600 dark:text-emerald-500/80" />
            BlindCode · PostgreSQL 16 / Neon SSL · 1 Best Record / Lang · Light & Dark · Docker
          </span>
          <span className="font-mono">
            Python · JS · TS · PHP · Go · Java · C# · Rust · React/HTML/CSS · PGSQL · MySQL · Mongo · Redis · EN/RU/KZ
          </span>
        </div>
      </footer>

      {authModalOpen && (
        <AuthModal
          onClose={() => setAuthModalOpen(false)}
          onSuccess={(loggedInUser) => {
            setUser(loggedInUser);
            setLeaderboardRefreshKey((k) => k + 1);
          }}
        />
      )}
    </div>
  );
}

export default App;
