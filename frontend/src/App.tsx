import { lazy, Suspense, useCallback, useEffect, useMemo, useState } from 'react';
import {
  EyeOff,
  Trophy,
  Terminal,
  History,
  LogIn,
  LogOut,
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
import { NotFoundView } from './components/NotFoundView';
import { ServerWakeBanner } from './components/ServerWakeBanner';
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

const AuthModal = lazy(() =>
  import('./components/AuthModal').then((m) => ({ default: m.AuthModal }))
);
const LeaderboardPanel = lazy(() =>
  import('./components/LeaderboardPanel').then((m) => ({ default: m.LeaderboardPanel }))
);
const RecordsPanel = lazy(() =>
  import('./components/RecordsPanel').then((m) => ({ default: m.RecordsPanel }))
);

type Tab = 'arena' | 'leaderboard' | 'records';
type RouteView = Tab | 'not_found';

const PATH_TO_VIEW: Record<string, RouteView> = {
  '/': 'arena',
  '/leaderboard': 'leaderboard',
  '/records': 'records',
};

const TAB_TO_PATH: Record<Tab, string> = {
  arena: '/',
  leaderboard: '/leaderboard',
  records: '/records',
};

function getRouteViewFromPath(pathname: string): RouteView {
  const normalized = pathname.length > 1 ? pathname.replace(/\/+$/, '') : pathname;
  return PATH_TO_VIEW[normalized] ?? 'not_found';
}

const EMPTY_STATS: UserStats = {
  totalRuns: 0,
  bestWpm: 0,
  avgWpm: 0,
  avgAccuracy: 0,
};

function PanelFallback() {
  return (
    <div className="space-y-4 animate-pulse motion-reduce:animate-none" aria-busy="true">
      <div className="h-20 rounded-2xl border border-slate-300/70 bg-white/70 dark:border-white/[0.06] dark:bg-white/[0.03]" />
      <div className="h-64 rounded-2xl border border-slate-300/70 bg-white/70 dark:border-white/[0.06] dark:bg-white/[0.03]" />
    </div>
  );
}

export function App() {
  const [routeView, setRouteView] = useState<RouteView>(() =>
    typeof window !== 'undefined' ? getRouteViewFromPath(window.location.pathname) : 'arena'
  );
  const activeTab: Tab | null = routeView === 'not_found' ? null : routeView;

  const [theme, setTheme] = useState<ThemeMode>(() => loadTheme());
  const [user, setUser] = useState<User | null>(null);
  const [snippets, setSnippets] = useState<Snippet[]>(FALLBACK_SNIPPETS);
  const [guestRuns, setGuestRuns] = useState<TypingRun[]>(() => loadGuestRuns());
  const [cloudRuns, setCloudRuns] = useState<TypingRun[]>([]);
  const [cloudStats, setCloudStats] = useState<UserStats>(EMPTY_STATS);
  const [authModalOpen, setAuthModalOpen] = useState(false);
  const [leaderboardRefreshKey, setLeaderboardRefreshKey] = useState(0);
  const [saveError, setSaveError] = useState<string | null>(null);

  const navigateTab = useCallback((tab: Tab) => {
    const nextPath = TAB_TO_PATH[tab];
    if (window.location.pathname !== nextPath) {
      window.history.pushState({}, '', nextPath);
    }
    setRouteView(tab);
  }, []);

  useEffect(() => {
    const onPopState = () => {
      setRouteView(getRouteViewFromPath(window.location.pathname));
    };
    window.addEventListener('popstate', onPopState);
    return () => window.removeEventListener('popstate', onPopState);
  }, []);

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
      <ServerWakeBanner />

      {/* Top Navigation */}
      <header className="sticky top-0 z-30 border-b border-slate-300/90 bg-white/95 shadow-[0_1px_3px_rgba(15,23,42,0.06)] backdrop-blur-xl dark:border-white/[0.07] dark:bg-[#080b11]/80 dark:shadow-none">
        <div className="mx-auto flex max-w-5xl flex-wrap items-center justify-between gap-3 px-4 py-2.5 sm:px-6">
          <button
            type="button"
            onClick={() => navigateTab('arena')}
            className="group flex items-center gap-2.5 text-left transition hover:opacity-90"
          >
            <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-emerald-500/15 text-emerald-700 ring-1 ring-emerald-500/35 dark:text-emerald-400">
              <EyeOff className="h-4 w-4" />
            </div>
            <span className="text-base font-bold tracking-tight text-slate-900 dark:text-white">
              Blind<span className="text-emerald-600 dark:text-emerald-400">Code</span>
            </span>
          </button>

          <nav className="flex items-center gap-1 rounded-xl bg-slate-200/80 p-1 ring-1 ring-slate-300/80 dark:bg-white/[0.04] dark:ring-white/[0.07]">
            <button
              type="button"
              onClick={() => navigateTab('arena')}
              className={`flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-semibold transition ${
                activeTab === 'arena'
                  ? 'bg-white text-emerald-700 shadow-sm ring-1 ring-slate-300/80 dark:bg-emerald-500/15 dark:text-emerald-300 dark:ring-0'
                  : 'text-slate-700 hover:text-slate-950 dark:text-slate-400 dark:hover:text-slate-200'
              }`}
            >
              <Terminal className="h-3.5 w-3.5" />
              Тренажёр
            </button>
            <button
              type="button"
              onClick={() => navigateTab('leaderboard')}
              className={`flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-semibold transition ${
                activeTab === 'leaderboard'
                  ? 'bg-white text-emerald-700 shadow-sm ring-1 ring-slate-300/80 dark:bg-emerald-500/15 dark:text-emerald-300 dark:ring-0'
                  : 'text-slate-700 hover:text-slate-950 dark:text-slate-400 dark:hover:text-slate-200'
              }`}
            >
              <Trophy className="h-3.5 w-3.5" />
              Топ
            </button>
            <button
              type="button"
              onClick={() => navigateTab('records')}
              className={`flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-semibold transition ${
                activeTab === 'records'
                  ? 'bg-white text-emerald-700 shadow-sm ring-1 ring-slate-300/80 dark:bg-emerald-500/15 dark:text-emerald-300 dark:ring-0'
                  : 'text-slate-700 hover:text-slate-950 dark:text-slate-400 dark:hover:text-slate-200'
              }`}
            >
              <History className="h-3.5 w-3.5" />
              Мои рекорды
              {displayedRuns.length > 0 && (
                <span className="rounded-md bg-slate-200 px-1.5 py-0.5 font-mono text-[10px] tabular-nums text-slate-800 dark:bg-white/[0.08] dark:text-slate-300">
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
              className="flex h-8 w-8 items-center justify-center rounded-xl border border-slate-300 bg-white text-slate-800 shadow-sm transition hover:border-slate-400 hover:bg-slate-50 dark:border-white/[0.08] dark:bg-white/[0.04] dark:text-slate-300 dark:shadow-none dark:hover:border-white/[0.16] dark:hover:text-white"
            >
              {theme === 'dark' ? (
                <Sun className="h-4 w-4 text-amber-400" />
              ) : (
                <Moon className="h-4 w-4 text-slate-700" />
              )}
            </button>

            {user ? (
              <>
                <div className="flex items-center gap-1.5 rounded-xl border border-emerald-500/40 bg-emerald-500/10 px-2.5 py-1.5 text-xs font-semibold text-emerald-800 dark:text-emerald-200">
                  <UserIcon className="h-3.5 w-3.5 text-emerald-600 dark:text-emerald-400" />
                  <span>{user.username}</span>
                </div>
                <button
                  type="button"
                  onClick={handleLogout}
                  title="Выйти"
                  aria-label="Выйти"
                  className="flex h-8 w-8 items-center justify-center rounded-xl border border-slate-300 bg-white text-slate-800 shadow-sm transition hover:border-slate-400 hover:bg-slate-50 dark:border-white/[0.08] dark:bg-white/[0.04] dark:text-slate-300 dark:shadow-none dark:hover:border-white/[0.16] dark:hover:text-white"
                >
                  <LogOut className="h-3.5 w-3.5" />
                </button>
              </>
            ) : (
              <button
                type="button"
                onClick={() => setAuthModalOpen(true)}
                className="flex items-center gap-1.5 rounded-xl border border-slate-300 bg-white px-3 py-1.5 text-xs font-medium text-slate-800 shadow-sm transition hover:border-slate-400 hover:bg-slate-50 dark:border-white/10 dark:bg-white/[0.04] dark:text-slate-200 dark:shadow-none dark:hover:bg-white/[0.08]"
              >
                <LogIn className="h-3.5 w-3.5 text-emerald-600 dark:text-emerald-400" />
                Войти
              </button>
            )}
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main
        className={`mx-auto w-full flex-1 px-4 py-6 sm:px-6 sm:py-8 ${
          activeTab === 'arena' ? 'max-w-4xl' : 'max-w-5xl'
        }`}
      >
        {saveError && (
          <div className="mb-4 rounded-xl border border-rose-500/40 bg-rose-500/10 px-4 py-3 text-xs text-rose-700 dark:text-rose-300">
            {saveError}
          </div>
        )}

        {routeView === 'arena' && (
          <TypingArena
            snippets={snippets}
            user={user}
            onRunComplete={handleRunComplete}
            onOpenAuth={() => setAuthModalOpen(true)}
            externalModalOpen={authModalOpen}
          />
        )}

        {routeView === 'leaderboard' && (
          <Suspense fallback={<PanelFallback />}>
            <LeaderboardPanel
              user={user}
              guestRuns={guestRuns}
              refreshKey={leaderboardRefreshKey}
            />
          </Suspense>
        )}

        {routeView === 'records' && (
          <Suspense fallback={<PanelFallback />}>
            <RecordsPanel
              user={user}
              stats={displayedStats}
              runs={displayedRuns}
              onClearLocal={handleClearLocal}
              onOpenAuth={() => setAuthModalOpen(true)}
              onStartTraining={() => navigateTab('arena')}
            />
          </Suspense>
        )}

        {routeView === 'not_found' && (
          <NotFoundView onGoHome={() => navigateTab('arena')} />
        )}
      </main>

      {/* Footer */}
      <footer className="border-t border-slate-300/80 bg-white/60 py-4 dark:border-white/[0.06] dark:bg-transparent">
        <div className="mx-auto flex max-w-5xl flex-wrap items-center justify-between gap-2 px-4 text-[11px] text-slate-600 dark:text-slate-500 sm:px-6">
          <span>BlindCode · 18 треков · 648 уроков</span>
          <span className="flex items-center gap-3 font-mono">
            <span>Tab — отступ</span>
            <span>Esc — заново</span>
            <span className="hidden sm:inline">Ctrl+Enter — далее</span>
          </span>
        </div>
      </footer>

      {authModalOpen && (
        <Suspense fallback={null}>
          <AuthModal
            onClose={() => setAuthModalOpen(false)}
            onSuccess={(loggedInUser) => {
              setUser(loggedInUser);
              setLeaderboardRefreshKey((k) => k + 1);
            }}
          />
        </Suspense>
      )}
    </div>
  );
}

export default App;
