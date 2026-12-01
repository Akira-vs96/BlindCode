-- 009: Expand 7 UI/UX & Database tracks (+98 snippets: short, medium, long)
INSERT INTO snippets (
  slug, title, language, category, difficulty, length_tier,
  step_order, topic, summary, key_concepts, content
) VALUES
(
  'react-copy-button',
  'Кнопка Copy to Clipboard с таймером',
  'react',
  'ui',
  'easy',
  'medium',
  7,
  'navigator.clipboard и обратная связь UX',
  $sum$Копирует текст в буфер обмена и на 2 секунды меняет подпись кнопки на "Скопировано!", давая понятный отклик.$sum$,
  ARRAY['navigator.clipboard.writeText', 'setTimeout reset', 'copied state'],
  $snip$export function CopyBtn({ text }: { text: string }) {
  const [ok, setOk] = useState(false);
  return <button onClick={() => { navigator.clipboard.writeText(text); setOk(true); }}>{ok ? "OK" : "Copy"}</button>;
}$snip$
),
(
  'react-skeleton-card',
  'Компонент Skeleton загрузки карточки',
  'react',
  'ui',
  'easy',
  'short',
  8,
  'Loading Skeleton UI',
  $sum$Отображает анимированную заглушку с aria-busy="true", предотвращая прыжки интерфейса (layout shift) при загрузке.$sum$,
  ARRAY['animate-pulse', 'aria-busy="true"', 'rounded-xl'],
  $snip$export function CardSkeleton() {
  return (
    <div aria-busy="true" className="animate-pulse space-y-2 rounded-xl border p-4">
      <div className="h-4 w-1/3 rounded bg-slate-700/40" />
    </div>
  );
}$snip$
),
(
  'react-kbd-shortcut',
  'Компонент горячей клавиши <Kbd>',
  'react',
  'ui',
  'easy',
  'short',
  9,
  'UI-подсказки клавиатурных сокращений',
  $sum$Оформляет сочетания клавиш вроде Esc или Tab в аккуратный моноширинный бейдж <kbd>.$sum$,
  ARRAY['<kbd>', 'font-mono', 'children: React.ReactNode'],
  $snip$export function Kbd({ label }: { label: string }) {
  return <kbd className="rounded border px-1.5 py-0.5 font-mono text-xs">{label}</kbd>;
}$snip$
),
(
  'react-empty-state',
  'Паттерн EmptyState для пустых таблиц',
  'react',
  'ui',
  'easy',
  'short',
  10,
  'Дружелюбные пустые состояния UX',
  $sum$Показывает понятное сообщение и кнопку действия вместо пустой белой области, когда список записей пуст.$sum$,
  ARRAY['optional action button', 'text-center', 'UX empty state'],
  $snip$export function EmptyState({ title }: { title: string }) {
  return <div className="rounded-2xl border border-dashed p-6 text-center text-sm text-slate-500">{title}</div>;
}$snip$
),
(
  'react-use-local-storage',
  'Кастомный хук useLocalStorage<T>',
  'react',
  'ui',
  'medium',
  'medium',
  11,
  'Синхронизация React State с localStorage',
  $sum$Лениво читает стартовое состояние из localStorage и автоматически сохраняет каждое обновление в JSON.$sum$,
  ARRAY['lazy useState(() => ...)', 'JSON.parse / stringify', 'useEffect sync'],
  $snip$export function useLocalStorage<T>(key: string, initial: T): [T, (v: T) => void] {
  const [value, setValue] = useState<T>(() => {
    try {
      const raw = localStorage.getItem(key);
      return raw ? (JSON.parse(raw) as T) : initial;
    } catch {
      return initial;
    }
  });

  useEffect(() => {
    localStorage.setItem(key, JSON.stringify(value));
  }, [key, value]);

  return [value, setValue];
}$snip$
),
(
  'react-click-outside',
  'Хук useClickOutside для выпадающих меню',
  'react',
  'ui',
  'medium',
  'medium',
  12,
  'useRef + document mousedown listener',
  $sum$Закрывает кастомный выпадающий список или поповер при клике вне его DOM-узла и очищает слушатель при размонтировании.$sum$,
  ARRAY['RefObject<HTMLElement>', 'ref.current.contains(target)', 'mousedown'],
  $snip$export function useClickOutside(ref: React.RefObject<HTMLElement | null>, onClose: () => void) {
  useEffect(() => {
    function handlePointer(e: MouseEvent) {
      if (ref.current && !ref.current.contains(e.target as Node)) {
        onClose();
      }
    }
    document.addEventListener("mousedown", handlePointer);
    return () => document.removeEventListener("mousedown", handlePointer);
  }, [ref, onClose]);
}$snip$
),
(
  'react-tabs-aria',
  'Доступные вкладки с role="tablist"',
  'react',
  'ui',
  'medium',
  'long',
  13,
  'ARIA Tabs Pattern',
  $sum$Строит переключатель вкладок с корректными ролями role="tablist", role="tab" и состоянием aria-selected.$sum$,
  ARRAY['role="tablist"', 'role="tab"', 'aria-selected={active}'],
  $snip$export function TabBar<T extends string>({
  tabs,
  active,
  onChange,
}: {
  tabs: Array<{ id: T; label: string }>;
  active: T;
  onChange: (id: T) => void;
}) {
  return (
    <div role="tablist" className="flex gap-1 rounded-xl bg-slate-900 p-1">
      {tabs.map((tab) => (
        <button
          key={tab.id}
          role="tab"
          aria-selected={active === tab.id}
          onClick={() => onChange(tab.id)}
          className={active === tab.id ? "bg-emerald-500/20 text-emerald-300" : "text-slate-400"}
        >
          {tab.label}
        </button>
      ))}
    </div>
  );
}$snip$
),
(
  'react-reducer-timer',
  'Состояние игры через useReducer',
  'react',
  'ui',
  'medium',
  'long',
  14,
  'useReducer для предсказуемых переходов',
  $sum$Управляет переходами тренажёра (start, hit, miss, reset) через чистый редюсер, исключая рассинхрон нескольких useState.$sum$,
  ARRAY['useReducer', 'discriminated Action', 'pure reducer'],
  $snip$type Action = { type: "hit" } | { type: "miss" } | { type: "reset" };

function runReducer(state: { correct: number; misses: number; streak: number }, action: Action) {
  switch (action.type) {
    case "hit":
      return { ...state, correct: state.correct + 1, streak: state.streak + 1 };
    case "miss":
      return { ...state, misses: state.misses + 1, streak: 0 };
    case "reset":
      return { correct: 0, misses: 0, streak: 0 };
  }
}$snip$
),
(
  'react-toast-provider',
  'Контекст уведомлений ToastProvider',
  'react',
  'ui',
  'hard',
  'long',
  15,
  'createContext + auto-dismiss уведомления',
  $sum$Создаёт глобальную систему всплывающих уведомлений через React Context с автоматическим исчезновением через 3.5 секунды.$sum$,
  ARRAY['createContext', 'useContext', 'prev.filter()', 'aria-live="polite"'],
  $snip$interface Toast { id: string; text: string; tone: "ok" | "err"; }
const ToastCtx = createContext<(text: string, tone?: "ok" | "err") => void>(() => {});

export function ToastProvider({ children }: { children: React.ReactNode }) {
  const [items, setItems] = useState<Toast[]>([]);

  const push = useCallback((text: string, tone: "ok" | "err" = "ok") => {
    const id = crypto.randomUUID();
    setItems((prev) => [...prev, { id, text, tone }]);
    setTimeout(() => setItems((prev) => prev.filter((t) => t.id !== id)), 3500);
  }, []);

  return (
    <ToastCtx.Provider value={push}>
      {children}
      <div aria-live="polite" className="fixed bottom-4 right-4 z-50 space-y-2">
        {items.map((t) => (
          <div key={t.id} className="rounded-xl bg-slate-900 px-4 py-2 text-xs text-white shadow-lg">
            {t.text}
          </div>
        ))}
      </div>
    </ToastCtx.Provider>
  );
}$snip$
),
(
  'react-custom-dropdown',
  'Кастомный Select с поиском на React',
  'react',
  'ui',
  'hard',
  'long',
  16,
  'Custom Popover Select + Filter',
  $sum$Заменяет стандартный системный <select> красивым компонентом со строкой поиска, aria-expanded и закрытием по Escape.$sum$,
  ARRAY['aria-expanded', 'role="listbox"', 'toLowerCase().includes()', 'Escape close'],
  $snip$export function FilterDropdown({
  options,
  value,
  onChange,
}: {
  options: Array<{ value: string; label: string }>;
  value: string;
  onChange: (v: string) => void;
}) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState("");
  const visible = options.filter((o) => o.label.toLowerCase().includes(query.toLowerCase()));
  const selected = options.find((o) => o.value === value);

  return (
    <div className="relative">
      <button type="button" aria-expanded={open} onClick={() => setOpen((v) => !v)} className="rounded-xl border px-3 py-2 text-xs">
        {selected?.label ?? "Выбрать"}
      </button>
      {open && (
        <div role="listbox" className="absolute z-40 mt-2 w-64 rounded-2xl border bg-white p-2 shadow-xl dark:bg-slate-900">
          <input value={query} onChange={(e) => setQuery(e.target.value)} placeholder="Поиск..." className="mb-2 w-full rounded-lg border px-2.5 py-1.5 text-xs" />
          {visible.map((opt) => (
            <button key={opt.value} type="button" onClick={() => { onChange(opt.value); setOpen(false); }} className="block w-full rounded-lg px-2.5 py-1.5 text-left text-xs hover:bg-emerald-500/10">
              {opt.label}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}$snip$
),
(
  'react-intersection-infinite',
  'Бесконечная подгрузка (IntersectionObserver)',
  'react',
  'ui',
  'hard',
  'long',
  17,
  'IntersectionObserver + sentinel ref',
  $sum$Отслеживает появление невидимого маркера внизу списка и автоматически подгружает следующую страницу данных без кнопки "Ещё".$sum$,
  ARRAY['new IntersectionObserver', 'entry.isIntersecting', 'observer.disconnect()'],
  $snip$export function useInfiniteScroll(
  sentinelRef: React.RefObject<HTMLElement | null>,
  hasMore: boolean,
  onLoadMore: () => void
) {
  useEffect(() => {
    const el = sentinelRef.current;
    if (!el || !hasMore) return;

    const observer = new IntersectionObserver(
      (entries) => {
        if (entries[0]?.isIntersecting) {
          onLoadMore();
        }
      },
      { rootMargin: "180px" }
    );
    observer.observe(el);
    return () => observer.disconnect();
  }, [sentinelRef, hasMore, onLoadMore]);
}$snip$
),
(
  'react-error-boundary',
  'Class ErrorBoundary для изоляции сбоев UI',
  'react',
  'ui',
  'hard',
  'long',
  18,
  'getDerivedStateFromError и Fallback UI',
  $sum$Перехватывает ошибки рендера внутри дочернего дерева компонентов и показывает кнопку перезагрузки блока вместо белого экрана.$sum$,
  ARRAY['getDerivedStateFromError', 'componentDidCatch', 'fallback render'],
  $snip$export class PanelBoundary extends React.Component<
  { children: React.ReactNode },
  { hasError: boolean }
> {
  state = { hasError: false };

  static getDerivedStateFromError() {
    return { hasError: true };
  }

  componentDidCatch(error: Error) {
    console.error("UI Panel crashed:", error.message);
  }

  render() {
    if (this.state.hasError) {
      return (
        <div className="rounded-2xl border border-rose-500/30 p-6 text-center text-sm">
          Не удалось отрисовать блок.
          <button onClick={() => this.setState({ hasError: false })} className="ml-2 underline">Повторить</button>
        </div>
      );
    }
    return this.props.children;
  }
}$snip$
),
(
  'react-form-validation-hook',
  'Форма регистрации с мгновенной валидацией',
  'react',
  'ui',
  'expert',
  'long',
  19,
  'UX-валидация, aria-invalid и async submit',
  $sum$Проверяет длину логина и пароля перед отправкой, подсвечивает ошибки через aria-invalid и блокирует повторный сабмит во время загрузки.$sum$,
  ARRAY['aria-invalid', 'aria-describedby', 'submitting lock', 'try / finally'],
  $snip$export function RegisterForm({ onSubmit }: { onSubmit: (u: string, p: string) => Promise<void> }) {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);

  async function handleForm(e: React.FormEvent) {
    e.preventDefault();
    if (username.trim().length < 3) {
      setError("Никнейм должен содержать минимум 3 символа");
      return;
    }
    if (password.length < 8) {
      setError("Пароль должен быть не короче 8 символов");
      return;
    }
    setError(null);
    setPending(true);
    try {
      await onSubmit(username.trim(), password);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Ошибка отправки");
    } finally {
      setPending(false);
    }
  }

  return (
    <form onSubmit={handleForm} className="space-y-3">
      <input value={username} onChange={(e) => setUsername(e.target.value)} aria-invalid={Boolean(error)} />
      <input type="password" value={password} onChange={(e) => setPassword(e.target.value)} />
      {error && <p role="alert" className="text-xs text-rose-500">{error}</p>}
      <button type="submit" disabled={pending}>{pending ? "Отправка..." : "Создать"}</button>
    </form>
  );
}$snip$
),
(
  'react-keyboard-palette',
  'Командная палитра (Cmd+K / Ctrl+K)',
  'react',
  'ui',
  'expert',
  'long',
  20,
  'Global Hotkey + Arrow Navigation UX',
  $sum$Реализует быструю командную палитру в стиле VS Code: открывается по Ctrl+K / Cmd+K, фильтрует команды и поддерживает навигацию стрелками вверх/вниз.$sum$,
  ARRAY['e.metaKey || e.ctrlKey', 'ArrowDown / ArrowUp', 'autoFocus input', 'Enter select'],
  $snip$export function CommandPalette({ commands }: { commands: Array<{ id: string; title: string; run: () => void }> }) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState("");
  const [cursor, setCursor] = useState(0);

  const filtered = commands.filter((c) => c.title.toLowerCase().includes(query.toLowerCase()));

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") {
        e.preventDefault();
        setOpen((v) => !v);
      } else if (e.key === "Escape") {
        setOpen(false);
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, []);

  if (!open) return null;
  return (
    <div className="fixed inset-0 z-50 flex items-start justify-center bg-black/60 pt-24">
      <div className="w-full max-w-lg rounded-2xl border bg-slate-900 p-3 shadow-2xl">
        <input
          autoFocus
          value={query}
          onChange={(e) => { setQuery(e.target.value); setCursor(0); }}
          onKeyDown={(e) => {
            if (e.key === "ArrowDown") setCursor((i) => Math.min(filtered.length - 1, i + 1));
            if (e.key === "ArrowUp") setCursor((i) => Math.max(0, i - 1));
            if (e.key === "Enter" && filtered[cursor]) { filtered[cursor].run(); setOpen(false); }
          }}
          placeholder="Введите команду..."
          className="w-full rounded-xl bg-slate-950 px-3 py-2 text-sm text-white outline-none"
        />
      </div>
    </div>
  );
}$snip$
),
(
  'html-figure-code',
  'Блок кода с подписью <figure>',
  'html',
  'ui',
  'easy',
  'short',
  7,
  'Семантика <figure> и <figcaption>',
  $sum$Объединяет листинг кода (<pre><code>) с его текстовой подписью <figcaption> как единый смысловой фрагмент.$sum$,
  ARRAY['<figure>', '<figcaption>', '<pre><code>'],
  $snip$<figure class="code-sample">
  <figcaption>Пример подключения к PostgreSQL с SSL</figcaption>
  <pre><code>ssl: { rejectUnauthorized: true }</code></pre>
</figure>$snip$
),
(
  'html-breadcrumb-nav',
  'Хлебные крошки (Breadcrumbs) с ARIA',
  'html',
  'ui',
  'easy',
  'short',
  8,
  'Упорядоченный список <ol> + aria-current',
  $sum$Показывает путь навигации в упорядоченном списке <ol> с разделителями aria-hidden="true" и пометкой текущей страницы.$sum$,
  ARRAY['<nav aria-label="Breadcrumb">', '<ol>', 'aria-current="page"'],
  $snip$<nav aria-label="Breadcrumb">
  <ol class="crumbs">
    <li><a href="/">Главная</a></li>
    <li><a href="/tracks">Треки</a></li>
    <li aria-current="page">Python API</li>
  </ol>
</nav>$snip$
),
(
  'html-details-accordion',
  'Нативный аккордеон <details> / <summary>',
  'html',
  'ui',
  'easy',
  'short',
  9,
  'Раскрывающийся FAQ без JavaScript',
  $sum$Тег <details> создаёт доступный с клавиатуры раскрывающийся блок подсказок без единой строки JS.$sum$,
  ARRAY['<details>', '<summary>', 'native keyboard toggle'],
  $snip$<details class="hint-box">
  <summary>Почему гостевые рекорды не попадают в БД?</summary>
  <p>Они хранятся локально в localStorage вашего браузера и не отправляются на сервер.</p>
</details>$snip$
),
(
  'html-progress-meter',
  'Семантические индикаторы <progress> и <meter>',
  'html',
  'ui',
  'easy',
  'medium',
  10,
  '<progress> vs <meter>',
  $sum$Тег <progress> отображает ход выполнения урока, а <meter> показывает точность печати с оптимальным порогом.$sum$,
  ARRAY['<progress value max>', '<meter min max optimum>', '<label for>'],
  $snip$<div class="telemetry">
  <label for="run-progress">Прогресс урока</label>
  <progress id="run-progress" value="72" max="100">72%</progress>
  <label for="acc-meter">Точность</label>
  <meter id="acc-meter" min="0" max="100" low="85" high="95" optimum="99" value="98">98%</meter>
</div>$snip$
),
(
  'html-search-landmark',
  'Форма поиска с <search> Landmark',
  'html',
  'ui',
  'medium',
  'medium',
  11,
  'HTML5.3 тег <search> и inputmode',
  $sum$Оборачивает фильтр таблицы рекордов в современный семантический ориентир <search> для быстрой навигации.$sum$,
  ARRAY['<search>', '<input type="search">', 'aria-label'],
  $snip$<search aria-label="Фильтр сниппетов">
  <form action="/snippets" method="get" class="filter-bar">
    <label for="q" class="sr-only">Поиск по названию</label>
    <input id="q" name="q" type="search" placeholder="Например, FastAPI или Redis..." />
    <button type="submit">Найти</button>
  </form>
</search>$snip$
),
(
  'html-data-table',
  'Доступная таблица рекордов с scope',
  'html',
  'ui',
  'medium',
  'medium',
  12,
  '<caption>, <thead>, <th scope="col">',
  $sum$Атрибуты scope="col" и <caption> помогают программам экранного доступа правильно связывать ячейки скорости WPM с заголовками столбцов.$sum$,
  ARRAY['<caption>', '<thead> / <tbody>', '<th scope="col">'],
  $snip$<table>
  <caption>Лучшие результаты по языкам</caption>
  <thead>
    <tr>
      <th scope="col">Игрок</th>
      <th scope="col">Язык</th>
      <th scope="col">WPM</th>
      <th scope="col">Точность</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>cyber_dev</td>
      <td>Python</td>
      <td>114</td>
      <td>98.4%</td>
    </tr>
  </tbody>
</table>$snip$
),
(
  'html-picture-responsive',
  'Адаптивные изображения <picture> + WebP',
  'html',
  'ui',
  'medium',
  'medium',
  13,
  '<picture>, <source> и loading="lazy"',
  $sum$Отдаёт лёгкий формат AVIF/WebP современным браузерам, задаёт размеры width/height против сдвига макета и включает ленивую загрузку.$sum$,
  ARRAY['<picture>', '<source type="image/webp">', 'loading="lazy"', 'decoding="async"'],
  $snip$<picture>
  <source srcset="/assets/hero.avif" type="image/avif" />
  <source srcset="/assets/hero.webp" type="image/webp" />
  <img
    src="/assets/hero.png"
    alt="Интерфейс тренажёра слепой печати BlindCode"
    width="1200"
    height="675"
    loading="lazy"
    decoding="async"
  />
</picture>$snip$
),
(
  'html-fieldset-radio',
  'Группа радио-кнопок <fieldset> и <legend>',
  'html',
  'ui',
  'medium',
  'medium',
  14,
  'Выбор режима игры в форме',
  $sum$Объединяет переключатели режимов в <fieldset> с заголовком <legend> для корректной группировки с клавиатуры стрелками.$sum$,
  ARRAY['<fieldset>', '<legend>', '<input type="radio">'],
  $snip$<fieldset class="mode-group">
  <legend>Выберите режим тренировки</legend>
  <label><input type="radio" name="mode" value="standard" checked /> Standard</label>
  <label><input type="radio" name="mode" value="blind" /> Blind (скрытый ввод)</label>
  <label><input type="radio" name="mode" value="sudden_death" /> Sudden Death</label>
</fieldset>$snip$
),
(
  'html-accessible-tabs',
  'Разметка доступных вкладок с aria-controls',
  'html',
  'ui',
  'hard',
  'long',
  15,
  'ARIA Tablist + Tabpanel связка',
  $sum$Явно связывает каждую кнопку вкладки (role="tab") с её панелью (role="tabpanel") через aria-controls и aria-labelledby.$sum$,
  ARRAY['role="tablist"', 'aria-controls', 'role="tabpanel"', 'aria-labelledby'],
  $snip$<div class="tabs-wrapper">
  <div role="tablist" aria-label="Разделы приложения">
    <button id="tab-arena" role="tab" aria-selected="true" aria-controls="panel-arena">
      Тренажёр
    </button>
    <button id="tab-board" role="tab" aria-selected="false" aria-controls="panel-board" tabindex="-1">
      Таблица рекордов
    </button>
  </div>
  <section id="panel-arena" role="tabpanel" aria-labelledby="tab-arena">
    <p>Активное окно печати кода</p>
  </section>
  <section id="panel-board" role="tabpanel" aria-labelledby="tab-board" hidden>
    <p>Глобальный рейтинг игроков</p>
  </section>
</div>$snip$
),
(
  'html-validation-form',
  'Форма создания аккаунта с aria-describedby',
  'html',
  'ui',
  'hard',
  'long',
  16,
  'Доступная валидация и подсказки полей',
  $sum$Связывает поле пароля с текстом подсказки через aria-describedby и помечает ошибки атрибутом aria-invalid.$sum$,
  ARRAY['aria-describedby', 'aria-invalid', 'autocomplete="new-password"', 'pattern'],
  $snip$<form action="/api/auth/register" method="post" novalidate>
  <div class="field">
    <label for="reg-user">Никнейм</label>
    <input
      id="reg-user"
      name="username"
      type="text"
      autocomplete="username"
      pattern="[a-zA-Z0-9_-]{3,24}"
      aria-describedby="user-hint"
      required
    />
    <small id="user-hint">От 3 до 24 символов: латиница, цифры, _ и -</small>
  </div>
  <div class="field">
    <label for="reg-pass">Пароль</label>
    <input id="reg-pass" name="password" type="password" autocomplete="new-password" minlength="8" required />
  </div>
  <button type="submit">Создать аккаунт</button>
</form>$snip$
),
(
  'html-pricing-section',
  'Секция карточки урока с <dl> метриками',
  'html',
  'ui',
  'hard',
  'long',
  17,
  'Список определений <dl> <dt> <dd>',
  $sum$Использует список пар ключ-значение <dl> для семантического вывода телеметрии забега: WPM, точность и длительность.$sum$,
  ARRAY['<dl>', '<dt> термин', '<dd> значение', '<section aria-labelledby>'],
  $snip$<section aria-labelledby="summary-heading" class="run-summary">
  <h2 id="summary-heading">Результаты забега</h2>
  <dl class="metrics-grid">
    <div class="metric">
      <dt>Чистая скорость</dt>
      <dd>108 WPM</dd>
    </div>
    <div class="metric">
      <dt>Точность нажатий</dt>
      <dd>98.6%</dd>
    </div>
    <div class="metric">
      <dt>Затраченное время</dt>
      <dd>24.2 сек</dd>
    </div>
  </dl>
</section>$snip$
),
(
  'html-meta-head',
  'Полный <head> для SEO, Dark Mode и Preconnect',
  'html',
  'ui',
  'hard',
  'long',
  18,
  'Meta-теги, OpenGraph и Color Scheme',
  $sum$Настраивает адаптивный viewport, поддержку светлой и тёмной схемы, OpenGraph превью и preconnect к шрифтам.$sum$,
  ARRAY['meta name="color-scheme"', 'og:title', 'rel="preconnect"', 'viewport'],
  $snip$<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <meta name="color-scheme" content="dark light" />
  <meta name="description" content="BlindCode - тренажёр слепой печати на коде и тексте." />
  <meta property="og:title" content="BlindCode - Скорость кода и слепая печать" />
  <meta property="og:type" content="website" />
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <title>BlindCode</title>
</head>$snip$
),
(
  'html-card-grid-article',
  'Каталог треков на семантических <article>',
  'html',
  'ui',
  'expert',
  'long',
  19,
  'Список курсов с micro-badges и ARIA',
  $sum$Размечает сетку направлений обучения так, чтобы каждая карточка трека имела собственный заголовок, уровень и кнопку старта.$sum$,
  ARRAY['<section>', '<ul class="track-grid">', '<article>', 'aria-label'],
  $snip$<section aria-labelledby="tracks-title" class="tracks-section">
  <header class="section-head">
    <h2 id="tracks-title">Направления обучения</h2>
    <p>Выберите язык программирования, базу данных или раскладку текста.</p>
  </header>
  <ul class="track-grid">
    <li>
      <article class="track-card">
        <header>
          <h3>Python & FastAPI</h3>
          <span class="badge">20 уроков</span>
        </header>
        <p>От list comprehension и декораторов до асинхронных воркеров.</p>
        <footer>
          <a href="#arena?lang=python" aria-label="Начать трек Python">Начать практику</a>
        </footer>
      </article>
    </li>
  </ul>
</section>$snip$
),
(
  'html-full-app-shell',
  'Доступный App Shell (Header, Main, Footer)',
  'html',
  'ui',
  'expert',
  'long',
  20,
  'Полный каркас веб-приложения с Landmarks',
  $sum$Собирает каноническую структуру SPA-страницы: skip-link, липкий <header>, навигацию, основной <main> и информационный <footer>.$sum$,
  ARRAY['skip-link', '<header>', '<main id="main">', '<aside>', '<footer>'],
  $snip$<body>
  <a class="skip-link" href="#main-content">Перейти к основному содержимому</a>
  <header class="app-header">
    <a href="/" class="brand">BlindCode</a>
    <nav aria-label="Главная навигация">
      <a href="#arena" aria-current="page">Тренажёр</a>
      <a href="#leaderboard">Рекорды</a>
    </nav>
    <button type="button" aria-label="Переключить тему">Тема</button>
  </header>
  <main id="main-content" tabindex="-1">
    <section aria-label="Поле слепой печати"></section>
    <aside aria-label="Разбор синтаксиса"></aside>
  </main>
  <footer class="app-footer">
    <p>BlindCode - PostgreSQL / Neon SSL - HTTPS</p>
  </footer>
</body>$snip$
),
(
  'css-truncate-ellipsis',
  'Аккуратное обрезание текста в 2 строки',
  'css',
  'ui',
  'easy',
  'short',
  7,
  'line-clamp и text-overflow',
  $sum$Ограничивает длинный заголовок карточки двумя строками с многоточием, сохраняя ровную высоту карточек в сетке.$sum$,
  ARRAY['-webkit-line-clamp: 2', 'overflow: hidden', 'text-overflow: ellipsis'],
  $snip$.card-title {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}$snip$
),
(
  'css-sr-only',
  'Утилита .sr-only для доступности',
  'css',
  'ui',
  'easy',
  'short',
  8,
  'Visually Hidden Pattern',
  $sum$Визуально прячет элемент с экрана, оставляя его полностью читаемым для скринридеров.$sum$,
  ARRAY['clip-path: inset(50%)', 'position: absolute', '1px x 1px'],
  $snip$.sr-only {
  position: absolute;
  width: 1px;
  height: 1px;
  overflow: hidden;
  clip-path: inset(50%);
  white-space: nowrap;
}$snip$
),
(
  'css-custom-scrollbar',
  'Тонкий скроллбар для редактора кода',
  'css',
  'ui',
  'easy',
  'short',
  9,
  'scrollbar-width & ::-webkit-scrollbar',
  $sum$Делает полосу прокрутки длинных сниппетов аккуратной и неброской в светлой и тёмной темах.$sum$,
  ARRAY['scrollbar-width: thin', 'scrollbar-color', '::-webkit-scrollbar'],
  $snip$.code-scroll {
  scrollbar-width: thin;
  scrollbar-color: rgba(100, 116, 139, 0.4) transparent;
}
.code-scroll::-webkit-scrollbar {
  width: 6px;
  height: 6px;
}$snip$
),
(
  'css-aspect-card',
  'Соотношение сторон и object-fit: cover',
  'css',
  'ui',
  'easy',
  'short',
  10,
  'aspect-ratio: 16 / 9',
  $sum$Фиксирует пропорции медиа-контейнера без JavaScript и вписывает изображение без искажений.$sum$,
  ARRAY['aspect-ratio: 16 / 9', 'object-fit: cover', 'border-radius'],
  $snip$.preview-frame {
  aspect-ratio: 16 / 9;
  width: 100%;
  overflow: hidden;
  border-radius: 16px;
}
.preview-frame img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}$snip$
),
(
  'css-theme-tokens',
  'Дизайн-токены светлой и тёмной темы',
  'css',
  'ui',
  'medium',
  'medium',
  11,
  'CSS Variables :root и .dark',
  $sum$Определяет семантические переменные поверхности и текста для Light Mode по умолчанию и переопределяет их внутри класса .dark.$sum$,
  ARRAY['--surface', '--text-primary', '.dark { ... }', 'var(--surface)'],
  $snip$:root {
  --surface: #ffffff;
  --surface-muted: #f1f5f9;
  --text-primary: #0f172a;
  --border-subtle: #e2e8f0;
}

.dark {
  --surface: #0d1119;
  --surface-muted: #07090e;
  --text-primary: #f8fafc;
  --border-subtle: #1e293b;
}$snip$
),
(
  'css-dropdown-popover',
  'Стильный выпадающий список (Dropdown)',
  'css',
  'ui',
  'medium',
  'medium',
  12,
  'Glassmorphic Popover + Animation',
  $sum$Оформляет кастомный выпадающий список с полупрозрачным стеклом, мягкой тенью и плавным появлением сверху вниз.$sum$,
  ARRAY['backdrop-filter: blur(16px)', '@keyframes dropIn', 'box-shadow', 'transform-origin: top'],
  $snip$@keyframes dropIn {
  from { opacity: 0; transform: translateY(-6px) scale(0.98); }
  to { opacity: 1; transform: translateY(0) scale(1); }
}

.dropdown-menu {
  border-radius: 16px;
  border: 1px solid rgba(148, 163, 184, 0.25);
  backdrop-filter: blur(16px);
  box-shadow: 0 20px 45px -12px rgba(2, 6, 23, 0.45);
  transform-origin: top;
  animation: dropIn 150ms cubic-bezier(0.16, 1, 0.3, 1);
}$snip$
),
(
  'css-container-query',
  'Container Queries (@container) для карточек',
  'css',
  'ui',
  'medium',
  'medium',
  13,
  'Адаптивность от ширины родителя',
  $sum$Вместо ширины всего окна браузера перестраивает внутреннюю раскладку карточки статистики в зависимости от ширины её собственного контейнера.$sum$,
  ARRAY['container-type: inline-size', '@container (min-width: 380px)', 'flex-direction'],
  $snip$.stat-wrapper {
  container-type: inline-size;
}

.stat-card {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

@container (min-width: 380px) {
  .stat-card {
    flex-direction: row;
    align-items: center;
    justify-content: space-between;
  }
}$snip$
),
(
  'css-has-selector',
  'Умный селектор :has() для поля ввода',
  'css',
  'ui',
  'medium',
  'medium',
  14,
  'CSS Parent Selector :has()',
  $sum$Подсвечивает всю группу поля (иконку, рамку и label), когда вложенный <input> получает фокус или невалиден.$sum$,
  ARRAY['.field:has(input:focus)', '.field:has(input:invalid)', 'color-mix()'],
  $snip$.input-group {
  border: 1px solid #cbd5e1;
  border-radius: 12px;
  transition: border-color 150ms ease, box-shadow 150ms ease;
}

.input-group:has(input:focus) {
  border-color: #10b981;
  box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.18);
}$snip$
),
(
  'css-bento-grid',
  'Bento-сетка дашборда (CSS Grid Areas)',
  'css',
  'ui',
  'hard',
  'medium',
  15,
  'grid-template-areas для сложных макетов',
  $sum$Раскладывает редактор кода, телеметрию и таблицу лидеров в выразительную асимметричную Bento-сетку с адаптацией на мобильных.$sum$,
  ARRAY['grid-template-areas', 'grid-area', 'minmax(0, 1fr)', '@media (min-width: 1024px)'],
  $snip$.bento-layout {
  display: grid;
  gap: 1rem;
  grid-template-columns: 1fr;
  grid-template-areas:
    "hud"
    "editor"
    "guide";
}

@media (min-width: 1024px) {
  .bento-layout {
    grid-template-columns: minmax(0, 2fr) minmax(300px, 1fr);
    grid-template-areas:
      "hud hud"
      "editor guide";
  }
}

.bento-hud { grid-area: hud; }
.bento-editor { grid-area: editor; }
.bento-guide { grid-area: guide; }$snip$
),
(
  'css-segmented-control',
  'Сегментированный переключатель (Segmented UI)',
  'css',
  'ui',
  'hard',
  'long',
  16,
  'Индикатор активной вкладки + prefers-reduced-motion',
  $sum$Стилизует плотный переключатель режимов (Standard / Blind / Sudden Death) с мягкой тенью активной кнопки и уважением к prefers-reduced-motion.$sum$,
  ARRAY['inline-flex', 'gap: 4px', '[aria-checked="true"]', 'prefers-reduced-motion'],
  $snip$.segmented {
  display: inline-flex;
  gap: 4px;
  padding: 4px;
  border-radius: 14px;
  background: var(--surface-muted);
  border: 1px solid var(--border-subtle);
}

.segmented-btn {
  padding: 6px 12px;
  border-radius: 10px;
  font-size: 12px;
  font-weight: 600;
  transition: background-color 150ms ease, color 150ms ease, box-shadow 150ms ease;
}

.segmented-btn[aria-selected="true"] {
  background: var(--surface);
  color: #10b981;
  box-shadow: 0 2px 8px rgba(15, 23, 42, 0.08);
}$snip$
),
(
  'css-glow-card-border',
  'Градиентная рамка карточки через mask',
  'css',
  'ui',
  'hard',
  'long',
  17,
  '::before + mask-composite для border-gradient',
  $sum$Создаёт тонкую неоновую градиентную рамку вокруг скруглённой карточки с помощью псевдоэлемента ::before и CSS mask-composite.$sum$,
  ARRAY['::before', 'linear-gradient(135deg, ...)', 'mask-composite: exclude', 'pointer-events: none'],
  $snip$.glow-card {
  position: relative;
  border-radius: 20px;
  padding: 20px;
}

.glow-card::before {
  content: "";
  position: absolute;
  inset: 0;
  border-radius: inherit;
  padding: 1px;
  background: linear-gradient(135deg, rgba(16, 185, 129, 0.5), rgba(56, 189, 248, 0.3));
  -webkit-mask: linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0);
  -webkit-mask-composite: xor;
  mask-composite: exclude;
  pointer-events: none;
}$snip$
),
(
  'css-sticky-table-header',
  'Липкий заголовок таблицы рекордов',
  'css',
  'ui',
  'hard',
  'medium',
  18,
  'position: sticky для <thead> + zebra rows',
  $sum$Фиксирует шапку таблицы лидеров при прокрутке длинного списка игроков, сохраняя фон и нижнюю разделительную линию.$sum$,
  ARRAY['thead th { position: sticky }', 'border-collapse: separate', 'tabular-nums'],
  $snip$.table-scroll {
  max-height: 440px;
  overflow: auto;
  border-radius: 16px;
}

.leaderboard-table {
  width: 100%;
  border-collapse: separate;
  border-spacing: 0;
  font-variant-numeric: tabular-nums;
}

.leaderboard-table thead th {
  position: sticky;
  top: 0;
  z-index: 2;
  background: var(--surface-muted);
  border-bottom: 1px solid var(--border-subtle);
}$snip$
),
(
  'css-caret-and-code-theme',
  'Стилизация каретки и подсветка символов кода',
  'css',
  'ui',
  'expert',
  'long',
  19,
  'Анимация каретки и состояния символов',
  $sum$Определяет плавную пульсацию курсора печати, контрастные цвета верных/ошибочных символов и отключает анимации при reduced-motion.$sum$,
  ARRAY['@keyframes caretBlink', 'font-variant-ligatures', 'prefers-reduced-motion', 'box-shadow glow'],
  $snip$@keyframes caretBlink {
  0%, 49% { opacity: 1; }
  50%, 100% { opacity: 0.2; }
}

.code-editor-surface {
  font-family: "JetBrains Mono", ui-monospace, monospace;
  font-variant-ligatures: none;
  line-height: 1.75;
  tab-size: 2;
}

.typing-caret {
  position: absolute;
  width: 2px;
  background: #10b981;
  border-radius: 9999px;
  box-shadow: 0 0 10px rgba(16, 185, 129, 0.75);
  animation: caretBlink 1s ease-in-out infinite;
}

@media (prefers-reduced-motion: reduce) {
  .typing-caret { animation: none; }
}$snip$
),
(
  'css-modal-dialog-animation',
  'Анимация нативного <dialog> и ::backdrop',
  'css',
  'ui',
  'expert',
  'long',
  20,
  'dialog[open], @starting-style и ::backdrop',
  $sum$Плавно проявляет модальное окно и размытый фон ::backdrop при открытии с помощью современного CSS @starting-style.$sum$,
  ARRAY['dialog[open]', 'dialog::backdrop', '@starting-style', 'transition-behavior: allow-discrete'],
  $snip$dialog.settings-modal {
  opacity: 0;
  transform: translateY(10px) scale(0.97);
  transition: opacity 180ms ease, transform 180ms ease, display 180ms allow-discrete;
}

dialog.settings-modal[open] {
  opacity: 1;
  transform: translateY(0) scale(1);
}

@starting-style {
  dialog.settings-modal[open] {
    opacity: 0;
    transform: translateY(10px) scale(0.97);
  }
}

dialog.settings-modal::backdrop {
  background: rgba(2, 6, 23, 0.65);
  backdrop-filter: blur(4px);
}$snip$
),
(
  'pg-ilike-search',
  'Регистронезависимый поиск ILIKE',
  'sql',
  'db',
  'easy',
  'short',
  7,
  'PostgreSQL ILIKE и COALESCE',
  $sum$Ищет сниппеты по части названия или темы без учёта регистра с помощью специфичного для PostgreSQL оператора ILIKE.$sum$,
  ARRAY['ILIKE', 'OR', 'COALESCE()', 'ORDER BY step_order'],
  $snip$SELECT id, title, language, difficulty
FROM snippets
WHERE title ILIKE '%' || $1 || '%'
   OR topic ILIKE '%' || $1 || '%'
ORDER BY step_order ASC
LIMIT 20;$snip$
),
(
  'pg-array-any',
  'Поиск по массиву key_concepts (ANY)',
  'sql',
  'db',
  'easy',
  'short',
  8,
  'PostgreSQL Array Operators',
  $sum$Находит все сниппеты, в массиве key_concepts которых встречается нужный тег синтаксиса, используя оператор = ANY().$sum$,
  ARRAY['= ANY(key_concepts)', 'TEXT[] array', 'cardinality()'],
  $snip$SELECT slug, title, key_concepts
FROM snippets
WHERE 'async / await' = ANY(key_concepts)
  AND cardinality(key_concepts) >= 3;$snip$
),
(
  'pg-filter-count',
  'Условный подсчёт COUNT(*) FILTER',
  'sql',
  'db',
  'easy',
  'short',
  9,
  'PostgreSQL FILTER (WHERE ...)',
  $sum$Считает общее число уроков и отдельно количество сложных уроков за один проход по таблице без CASE WHEN.$sum$,
  ARRAY['COUNT(*) FILTER (WHERE ...)', 'GROUP BY language', 'PostgreSQL aggregate filter'],
  $snip$SELECT language,
       COUNT(*) AS total,
       COUNT(*) FILTER (WHERE difficulty IN ('hard', 'expert')) AS advanced_count
FROM snippets
GROUP BY language
ORDER BY language;$snip$
),
(
  'pg-upsert-best-only',
  'Перезапись только более быстрого рекорда',
  'sql',
  'db',
  'easy',
  'medium',
  10,
  'ON CONFLICT DO UPDATE WHERE',
  $sum$Хранит в таблице строго 1 лучший результат на (user_id, language) и обновляет строку только если новый WPM превосходит старый.$sum$,
  ARRAY['ON CONFLICT (user_id, language)', 'DO UPDATE SET', 'WHERE EXCLUDED.wpm > typing_runs.wpm'],
  $snip$INSERT INTO typing_runs (user_id, language, wpm, accuracy, duration_ms, chars_correct, chars_incorrect)
VALUES ($1, $2, $3, $4, $5, $6, $7)
ON CONFLICT (user_id, language) DO UPDATE SET
  wpm = EXCLUDED.wpm,
  accuracy = EXCLUDED.accuracy,
  created_at = NOW()
WHERE EXCLUDED.wpm > typing_runs.wpm
RETURNING id, language, wpm;$snip$
),
(
  'pg-jsonb-agg',
  'Сборка вложенного JSON через jsonb_agg',
  'sql',
  'db',
  'medium',
  'medium',
  11,
  'jsonb_build_object и jsonb_agg',
  $sum$Агрегирует все рекорды пользователя сразу в один готовый JSONB-массив прямо на стороне PostgreSQL.$sum$,
  ARRAY['jsonb_agg()', 'jsonb_build_object()', 'FILTER (WHERE ...)', 'COALESCE'],
  $snip$SELECT u.username,
       COALESCE(
         jsonb_agg(
           jsonb_build_object('language', r.language, 'wpm', r.wpm, 'accuracy', r.accuracy)
           ORDER BY r.wpm DESC
         ) FILTER (WHERE r.id IS NOT NULL),
         '[]'::jsonb
       ) AS records
FROM users u
LEFT JOIN typing_runs r ON r.user_id = u.id
GROUP BY u.id, u.username;$snip$
),
(
  'pg-generate-series',
  'Календарный отчёт через generate_series',
  'sql',
  'db',
  'medium',
  'medium',
  12,
  'generate_series для заполнения пропусков дат',
  $sum$Генерирует непрерывный ряд последних 7 дней и присоединяет к нему статистику, чтобы дни без активности отображались с нулём.$sum$,
  ARRAY['generate_series()', 'INTERVAL "6 days"', '::date cast', 'LEFT JOIN'],
  $snip$WITH days AS (
  SELECT generate_series(CURRENT_DATE - INTERVAL '6 days', CURRENT_DATE, INTERVAL '1 day')::date AS day
)
SELECT d.day,
       COUNT(r.id) AS records_updated
FROM days d
LEFT JOIN typing_runs r ON r.created_at::date = d.day
GROUP BY d.day
ORDER BY d.day ASC;$snip$
),
(
  'pg-gin-trgm-index',
  'GIN-индекс и поиск по массивам/тексту',
  'sql',
  'db',
  'medium',
  'short',
  13,
  'GIN Index в PostgreSQL',
  $sum$Создаёт GIN-индекс на колонке key_concepts (TEXT[]), чтобы поиск по операторам @> ("содержит") работал мгновенно.$sum$,
  ARRAY['USING GIN', 'ARRAY[...] @>', 'IF NOT EXISTS'],
  $snip$CREATE INDEX IF NOT EXISTS idx_snippets_concepts_gin
  ON snippets USING GIN (key_concepts);

SELECT title, language
FROM snippets
WHERE key_concepts @> ARRAY['async / await'];$snip$
),
(
  'pg-window-percent-rank',
  'Перцентиль игрока через PERCENT_RANK()',
  'sql',
  'db',
  'medium',
  'medium',
  14,
  'Оконная функция PERCENT_RANK',
  $sum$Показывает, какой процент участников игрок обогнал по скорости в выбранном языке программирования.$sum$,
  ARRAY['PERCENT_RANK() OVER', 'PARTITION BY language', 'ROUND(::numeric, 1)'],
  $snip$SELECT u.username,
       r.language,
       r.wpm,
       ROUND((PERCENT_RANK() OVER (PARTITION BY r.language ORDER BY r.wpm ASC) * 100)::numeric, 1) AS percentile
FROM typing_runs r
JOIN users u ON u.id = r.user_id
ORDER BY r.language, r.wpm DESC;$snip$
),
(
  'pg-multi-cte-analytics',
  'Многоступенчатая аналитика через CTE',
  'sql',
  'db',
  'hard',
  'long',
  15,
  'Несколько WITH CTE + агрегации',
  $sum$Первый CTE считает показатели каждого игрока, а второй вычисляет отклонение от среднего по языку — чистый способ разбивать сложные отчёты.$sum$,
  ARRAY['WITH a AS (...), b AS (...)', 'AVG() OVER (PARTITION BY)', 'COALESCE'],
  $snip$WITH lang_summary AS (
  SELECT language,
         COUNT(*) AS players_count,
         ROUND(AVG(wpm), 2) AS avg_wpm,
         MAX(wpm) AS max_wpm
  FROM typing_runs
  GROUP BY language
),
ranked_players AS (
  SELECT r.user_id,
         r.language,
         r.wpm,
         ROW_NUMBER() OVER (PARTITION BY r.language ORDER BY r.wpm DESC, r.accuracy DESC) AS pos
  FROM typing_runs r
)
SELECT l.language, l.players_count, l.avg_wpm, l.max_wpm, u.username AS champion
FROM lang_summary l
JOIN ranked_players rp ON rp.language = l.language AND rp.pos = 1
JOIN users u ON u.id = rp.user_id
ORDER BY l.max_wpm DESC;$snip$
),
(
  'pg-lateral-join',
  'Топ-3 урока на категорию через LATERAL',
  'sql',
  'db',
  'hard',
  'long',
  16,
  'CROSS JOIN LATERAL в PostgreSQL',
  $sum$Для каждой категории подзапрос LATERAL эффективно берёт ровно 3 самых сложных урока по индексу.$sum$,
  ARRAY['JOIN LATERAL (...)', 'ON true', 'correlated subquery LIMIT 3'],
  $snip$WITH categories AS (
  SELECT unnest(ARRAY['code', 'ui', 'db', 'text']) AS category
)
SELECT c.category,
       s.language,
       s.title,
       s.difficulty,
       s.length_tier,
       s.step_order
FROM categories c
CROSS JOIN LATERAL (
  SELECT language, title, difficulty, length_tier, step_order
  FROM snippets
  WHERE category = c.category
    AND length_tier IN ('medium', 'long')
  ORDER BY step_order DESC, title ASC
  LIMIT 3
) s
ORDER BY c.category ASC, s.step_order DESC;$snip$
),
(
  'pg-advisory-lock-migration',
  'Миграция с pg_advisory_lock и транзакцией',
  'sql',
  'db',
  'hard',
  'medium',
  17,
  'Безопасный конкурентный запуск миграций',
  $sum$Захватывает рекомендательную блокировку на уровне сессии перед изменением схемы, чтобы два параллельных контейнера не применили миграцию одновременно.$sum$,
  ARRAY['pg_advisory_lock()', 'pg_advisory_unlock()', 'BEGIN / COMMIT'],
  $snip$SELECT pg_advisory_lock(94218371);

BEGIN;
CREATE TABLE IF NOT EXISTS schema_migrations (
  version TEXT PRIMARY KEY,
  applied_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
ALTER TABLE snippets
  ADD COLUMN IF NOT EXISTS length_tier VARCHAR(16) NOT NULL DEFAULT 'medium';
INSERT INTO schema_migrations (version)
VALUES ('007_add_length_tier.sql')
ON CONFLICT (version) DO NOTHING;
COMMIT;

SELECT pg_advisory_unlock(94218371);$snip$
),
(
  'pg-fulltext-tsvector',
  'Полнотекстовый поиск tsvector + ts_rank',
  'sql',
  'db',
  'hard',
  'long',
  18,
  'to_tsvector / websearch_to_tsquery',
  $sum$Индексирует заголовки и описания сниппетов как текстовые векторы и ранжирует результаты поиска по релевантности через ts_rank.$sum$,
  ARRAY['to_tsvector()', 'websearch_to_tsquery()', '@@ operator', 'ts_rank()'],
  $snip$WITH search_query AS (
  SELECT websearch_to_tsquery('russian', $1) AS query
),
scored AS (
  SELECT s.id,
         s.title,
         s.language,
         s.difficulty,
         ts_rank(to_tsvector('russian', s.title || ' ' || s.summary), sq.query) AS rank
  FROM snippets s, search_query sq
  WHERE to_tsvector('russian', s.title || ' ' || s.summary) @@ sq.query
)
SELECT id, title, language, difficulty, ROUND(rank::numeric, 4) AS score
FROM scored
ORDER BY score DESC, title ASC
LIMIT 15;$snip$
),
(
  'pg-explain-analyze-tuning',
  'Профилирование запроса EXPLAIN ANALYZE',
  'sql',
  'db',
  'expert',
  'medium',
  19,
  'Анализ буферов и Index Only Scan',
  $sum$Создаёт покрывающий индекс INCLUDE (accuracy, mode) для лидерборда и проверяет реальное время и чтение буферов через EXPLAIN (ANALYZE, BUFFERS).$sum$,
  ARRAY['INCLUDE (accuracy, mode)', 'EXPLAIN (ANALYZE, BUFFERS)', 'Index Only Scan'],
  $snip$CREATE INDEX IF NOT EXISTS idx_runs_covering_board
  ON typing_runs (language, wpm DESC, accuracy DESC)
  INCLUDE (user_id, mode, duration_ms, created_at);

EXPLAIN (ANALYZE, BUFFERS)
SELECT r.user_id,
       u.username,
       r.wpm,
       r.accuracy,
       r.mode,
       r.created_at
FROM typing_runs r
JOIN users u ON u.id = r.user_id
WHERE r.language = 'python'
ORDER BY r.wpm DESC, r.accuracy DESC
LIMIT 25;$snip$
),
(
  'pg-partitioned-audit-table',
  'Партиционирование таблицы по дате (RANGE)',
  'sql',
  'db',
  'expert',
  'long',
  20,
  'Declarative Partitioning в PostgreSQL',
  $sum$Создаёт декларативно партиционированную таблицу логов по месяцам, чтобы старые партиции можно было мгновенно удалять через DROP TABLE без VACUUM.$sum$,
  ARRAY['PARTITION BY RANGE (created_at)', 'PARTITION OF ... FOR VALUES FROM', 'timestamptz'],
  $snip$CREATE TABLE IF NOT EXISTS audit_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY,
  actor_id UUID NOT NULL,
  action VARCHAR(64) NOT NULL,
  meta JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE IF NOT EXISTS audit_events_2026_12
  PARTITION OF audit_events
  FOR VALUES FROM ('2026-12-01 00:00:00+00') TO ('2027-01-01 00:00:00+00');

CREATE INDEX IF NOT EXISTS idx_audit_events_2026_12_actor
  ON audit_events_2026_12 (actor_id, created_at DESC);$snip$
),
(
  'mysql-coalesce-ifnull',
  'Обработка NULL через COALESCE и IFNULL',
  'mysql',
  'db',
  'easy',
  'short',
  7,
  'Безопасные значения по умолчанию',
  $sum$Заменяет NULL в расчётах среднего WPM и названия сниппета на аккуратные значения по умолчанию.$sum$,
  ARRAY['COALESCE()', 'IFNULL()', 'ROUND(AVG(), 2)'],
  $snip$SELECT u.username,
       COALESCE(ROUND(AVG(r.wpm), 2), 0) AS avg_wpm
FROM users u
LEFT JOIN typing_runs r ON r.user_id = u.id
GROUP BY u.id, u.username;$snip$
),
(
  'mysql-between-dates',
  'Фильтрация диапазона дат в MySQL',
  'mysql',
  'db',
  'easy',
  'short',
  8,
  'Индекс-дружелюбные диапазоны дат',
  $sum$Фильтрует записи по колонке created_at без вызова функций над самой колонкой, сохраняя работу B-Tree индекса.$sum$,
  ARRAY['>= AND <', 'CURDATE()', 'DATE_ADD()'],
  $snip$SELECT id, user_id, wpm
FROM typing_runs
WHERE created_at >= CURDATE()
  AND created_at < DATE_ADD(CURDATE(), INTERVAL 1 DAY)
ORDER BY wpm DESC;$snip$
),
(
  'mysql-count-distinct',
  'Подсчёт уникальных игроков COUNT(DISTINCT)',
  'mysql',
  'db',
  'easy',
  'short',
  9,
  'COUNT(DISTINCT user_id) по языкам',
  $sum$Считает, сколько уникальных пользователей поставили рекорд в каждом языке программирования.$sum$,
  ARRAY['COUNT(DISTINCT user_id)', 'MAX(wpm)', 'GROUP BY language'],
  $snip$SELECT language,
       COUNT(DISTINCT user_id) AS active_players,
       MAX(wpm) AS top_wpm
FROM typing_runs
GROUP BY language
ORDER BY active_players DESC;$snip$
),
(
  'mysql-case-tiers',
  'Классификация уровней через CASE WHEN',
  'mysql',
  'db',
  'easy',
  'short',
  10,
  'Условные выражения CASE WHEN',
  $sum$Присваивает ранг скорости печати (Master, Pro, Learner) прямо внутри SQL-выборки MySQL.$sum$,
  ARRAY['CASE WHEN ... THEN ... ELSE ... END', 'AS tier'],
  $snip$SELECT username,
       wpm,
       CASE
         WHEN wpm >= 110 THEN 'Master'
         WHEN wpm >= 75 THEN 'Pro'
         ELSE 'Learner'
       END AS speed_tier
FROM typing_runs
ORDER BY wpm DESC;$snip$
),
(
  'mysql-window-dense-rank',
  'Оконная функция DENSE_RANK() в MySQL 8',
  'mysql',
  'db',
  'medium',
  'short',
  11,
  'MySQL 8 Window Functions',
  $sum$Строит рейтинг игроков внутри каждого языка с помощью PARTITION BY language ORDER BY wpm DESC.$sum$,
  ARRAY['DENSE_RANK() OVER', 'PARTITION BY language', 'MySQL 8+'],
  $snip$SELECT user_id,
       language,
       wpm,
       DENSE_RANK() OVER (PARTITION BY language ORDER BY wpm DESC, accuracy DESC) AS lang_rank
FROM typing_runs
ORDER BY language, lang_rank;$snip$
),
(
  'mysql-json-extract',
  'Работа с JSON-полем в MySQL 8',
  'mysql',
  'db',
  'medium',
  'short',
  12,
  'JSON_EXTRACT (->>) и JSON_OBJECT',
  $sum$Извлекает вложенное поле из JSON-столбца метаданных оператором ->> без лишних кавычек и фильтрует по нему.$sum$,
  ARRAY['meta->>"$.theme"', 'JSON_OBJECT()', 'CAST AS UNSIGNED'],
  $snip$SELECT id,
       username,
       settings->>'$.theme' AS theme,
       settings->>'$.hitSound' AS hit_sound
FROM user_preferences
WHERE settings->>'$.theme' = 'light'
LIMIT 50;$snip$
),
(
  'mysql-cte-top-per-lang',
  'CTE: лучший результат по каждому языку',
  'mysql',
  'db',
  'medium',
  'medium',
  13,
  'WITH CTE + ROW_NUMBER() = 1',
  $sum$Поскольку в MySQL нет DISTINCT ON, стандартный способ получить ровно 1 чемпиона на каждый язык — CTE с ROW_NUMBER().$sum$,
  ARRAY['WITH ranked AS (...)', 'ROW_NUMBER() OVER', 'WHERE rn = 1'],
  $snip$WITH ranked AS (
  SELECT r.language,
         u.username,
         r.wpm,
         ROW_NUMBER() OVER (PARTITION BY r.language ORDER BY r.wpm DESC, r.accuracy DESC) AS rn
  FROM typing_runs r
  JOIN users u ON u.id = r.user_id
)
SELECT language, username, wpm
FROM ranked
WHERE rn = 1;$snip$
),
(
  'mysql-fulltext-match',
  'Полнотекстовый поиск MATCH() AGAINST()',
  'mysql',
  'db',
  'medium',
  'medium',
  14,
  'FULLTEXT Index в InnoDB',
  $sum$Ищет сниппеты по ключевым словам через индекс FULLTEXT в режиме NATURAL LANGUAGE MODE с сортировкой по релевантности.$sum$,
  ARRAY['FULLTEXT INDEX', 'MATCH(...) AGAINST(...)', 'NATURAL LANGUAGE MODE'],
  $snip$ALTER TABLE snippets
  ADD FULLTEXT INDEX ft_snippets_search (title, summary);

SELECT id, title, language,
       MATCH(title, summary) AGAINST('fastapi async retry' IN NATURAL LANGUAGE MODE) AS score
FROM snippets
WHERE MATCH(title, summary) AGAINST('fastapi async retry' IN NATURAL LANGUAGE MODE)
ORDER BY score DESC;$snip$
),
(
  'mysql-transaction-for-update',
  'Безопасная транзакция InnoDB FOR UPDATE',
  'mysql',
  'db',
  'hard',
  'long',
  15,
  'START TRANSACTION + Блокировка строки',
  $sum$Блокирует строку рекорда пользователя на время проверки, чтобы два одновременных запроса не перезаписали более быстрый результат медленным.$sum$,
  ARRAY['START TRANSACTION', 'SELECT ... FOR UPDATE', 'COMMIT'],
  $snip$START TRANSACTION;

SELECT id, wpm, accuracy, mode
FROM typing_runs
WHERE user_id = 42 AND language = 'python'
FOR UPDATE;

UPDATE typing_runs
SET wpm = 112.50,
    accuracy = 98.80,
    mode = 'blind',
    created_at = NOW()
WHERE user_id = 42
  AND language = 'python'
  AND (wpm < 112.50 OR (wpm = 112.50 AND accuracy < 98.80));

INSERT INTO audit_logs (user_id, action, details)
VALUES (42, 'record_updated', JSON_OBJECT('language', 'python', 'wpm', 112.50));

COMMIT;$snip$
),
(
  'mysql-generated-column',
  'Виртуальная индексируемая колонка JSON',
  'mysql',
  'db',
  'hard',
  'medium',
  16,
  'GENERATED ALWAYS AS + INDEX',
  $sum$Создаёт вычисляемую колонку из JSON-поля и вешает на неё обычный B-Tree индекс для мгновенного поиска в MySQL.$sum$,
  ARRAY['GENERATED ALWAYS AS', 'STORED / VIRTUAL', 'ADD INDEX'],
  $snip$ALTER TABLE snippets
  ADD COLUMN primary_tag VARCHAR(64)
    GENERATED ALWAYS AS (JSON_UNQUOTE(JSON_EXTRACT(meta, '$.primaryTag'))) STORED,
  ADD COLUMN word_count INT UNSIGNED
    GENERATED ALWAYS AS (CHAR_LENGTH(content)) STORED,
  ADD INDEX idx_snippets_primary_tag (primary_tag, difficulty);

SELECT id, title, language, difficulty, word_count
FROM snippets
WHERE primary_tag = 'middleware'
ORDER BY word_count ASC
LIMIT 20;$snip$
),
(
  'mysql-recursive-cte',
  'Рекурсивный CTE: генерация календаря дат',
  'mysql',
  'db',
  'hard',
  'long',
  17,
  'WITH RECURSIVE в MySQL 8',
  $sum$Строит ряд из последних 14 дат в MySQL 8 без вспомогательных таблиц и объединяет его с дневной активностью и максимальной скоростью.$sum$,
  ARRAY['WITH RECURSIVE', 'UNION ALL', 'DATE_ADD(day, INTERVAL 1 DAY)'],
  $snip$WITH RECURSIVE calendar_days AS (
  SELECT DATE_SUB(CURDATE(), INTERVAL 13 DAY) AS stat_day
  UNION ALL
  SELECT DATE_ADD(stat_day, INTERVAL 1 DAY)
  FROM calendar_days
  WHERE stat_day < CURDATE()
)
SELECT c.stat_day,
       COUNT(r.id) AS records_saved,
       COALESCE(ROUND(AVG(r.wpm), 1), 0) AS avg_wpm,
       COALESCE(MAX(r.wpm), 0) AS peak_wpm
FROM calendar_days c
LEFT JOIN typing_runs r ON DATE(r.created_at) = c.stat_day
GROUP BY c.stat_day
ORDER BY c.stat_day ASC;$snip$
),
(
  'mysql-batch-delete-chunk',
  'Хранимая процедура порционной очистки логов',
  'mysql',
  'db',
  'hard',
  'medium',
  18,
  'DELETE ... LIMIT 1000 в цикле REPEAT',
  $sum$Удаляет устаревшие записи порциями по 1000 строк в цикле REPEAT с помощью ROW_COUNT(), не блокируя всю таблицу в InnoDB.$sum$,
  ARRAY['CREATE PROCEDURE', 'REPEAT ... UNTIL', 'ROW_COUNT()', 'DELETE ... LIMIT 1000'],
  $snip$CREATE PROCEDURE purge_old_audit_logs(IN retention_days INT)
BEGIN
  DECLARE deleted_rows INT DEFAULT 1;
  REPEAT
    DELETE FROM audit_logs
    WHERE created_at < DATE_SUB(NOW(), INTERVAL retention_days DAY)
    ORDER BY id ASC
    LIMIT 1000;
    SET deleted_rows = ROW_COUNT();
    DO SLEEP(0.05);
  UNTIL deleted_rows = 0
  END REPEAT;
END;$snip$
),
(
  'mysql-best-record-schema',
  'Проектирование таблицы с UNIQUE (user_id, language)',
  'mysql',
  'db',
  'expert',
  'long',
  19,
  'InnoDB DDL + Composite Unique + Upsert',
  $sum$Определяет таблицу InnoDB с уникальным ключом на пару (user_id, language) и запросом обновления только при побитии рекорда через IF().$sum$,
  ARRAY['UNIQUE KEY uq_user_lang', 'ON DUPLICATE KEY UPDATE', 'IF(VALUES(wpm) > wpm, ...)'],
  $snip$CREATE TABLE IF NOT EXISTS user_language_records (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  language VARCHAR(24) NOT NULL,
  wpm DECIMAL(6,2) NOT NULL,
  accuracy DECIMAL(5,2) NOT NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_user_lang (user_id, language),
  KEY idx_lang_wpm (language, wpm DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO user_language_records (user_id, language, wpm, accuracy)
VALUES ('u-1', 'python', 98.50, 97.90)
ON DUPLICATE KEY UPDATE
  accuracy = IF(VALUES(wpm) > wpm, VALUES(accuracy), accuracy),
  wpm = GREATEST(wpm, VALUES(wpm));$snip$
),
(
  'mysql-deadlock-safe-report',
  'Аналитика по категориям и ранжирование игроков',
  'mysql',
  'db',
  'expert',
  'long',
  20,
  'Multi-CTE MySQL 8 Analytics',
  $sum$Вычисляет агрегаты по каждому треку и определяет лидера для каждой категории с помощью оконной функции RANK() OVER.$sum$,
  ARRAY['WITH track_stats AS', 'RANK() OVER', 'SUM() OVER', 'JOIN'],
  $snip$WITH track_stats AS (
  SELECT r.language,
         COUNT(*) AS players,
         ROUND(AVG(r.wpm), 1) AS avg_wpm,
         MAX(r.wpm) AS peak_wpm
  FROM typing_runs r
  GROUP BY r.language
),
champions AS (
  SELECT r.language,
         u.username,
         r.wpm,
         RANK() OVER (PARTITION BY r.language ORDER BY r.wpm DESC, r.accuracy DESC) AS rnk
  FROM typing_runs r
  JOIN users u ON u.id = r.user_id
)
SELECT ts.language, ts.players, ts.avg_wpm, ts.peak_wpm, c.username AS leader
FROM track_stats ts
JOIN champions c ON c.language = ts.language AND c.rnk = 1
ORDER BY ts.peak_wpm DESC;$snip$
),
(
  'mongo-count-documents',
  'Подсчёт документов countDocuments()',
  'mongodb',
  'db',
  'easy',
  'short',
  7,
  'countDocuments с фильтром',
  $sum$Быстро подсчитывает количество уроков определённого языка и сложности без извлечения самих документов.$sum$,
  ARRAY['countDocuments()', '$in operator', 'filter object'],
  $snip$const total = await db.collection("snippets").countDocuments({
  language: "python",
  difficulty: { $in: ["hard", "expert"] }
});$snip$
),
(
  'mongo-find-one-and-update',
  'Атомарный возврат через findOneAndUpdate',
  'mongodb',
  'db',
  'easy',
  'short',
  8,
  'findOneAndUpdate + returnDocument: after',
  $sum$Обновляет счётчик просмотров сниппета и сразу возвращает свежую версию документа за один запрос к базе.$sum$,
  ARRAY['findOneAndUpdate', '$inc', 'returnDocument: "after"'],
  $snip$const updated = await db.collection("snippets").findOneAndUpdate(
  { slug: "py-fastapi-endpoint" },
  { $inc: { completions: 1 } },
  { returnDocument: "after" }
);$snip$
),
(
  'mongo-elem-match',
  'Поиск в массивах ($all и $in)',
  'mongodb',
  'db',
  'easy',
  'short',
  9,
  'Фильтрация массивов в MongoDB',
  $sum$Находит сниппеты, у которых в массиве keyConcepts присутствуют одновременно оба указанных ключевых понятия.$sum$,
  ARRAY['$all array operator', 'projection', '.toArray()'],
  $snip$const matches = await db.collection("snippets")
  .find(
    { keyConcepts: { $all: ["async / await", "try / catch"] } },
    { projection: { title: 1, language: 1, _id: 0 } }
  )
  .toArray();$snip$
),
(
  'mongo-text-search',
  'Текстовый индекс и поиск $text',
  'mongodb',
  'db',
  'easy',
  'medium',
  10,
  'createIndex text + $meta: textScore',
  $sum$Создаёт текстовый индекс по полям title и summary и сортирует результаты по коэффициенту совпадения textScore.$sum$,
  ARRAY['"text" index', '$text: { $search }', '$meta: "textScore"'],
  $snip$await db.collection("snippets").createIndex({ title: "text", summary: "text" });

const docs = await db.collection("snippets")
  .find({ $text: { $search: "fastapi middleware" } })
  .sort({ score: { $meta: "textScore" } })
  .limit(10)
  .toArray();$snip$
),
(
  'mongo-upsert-best-record',
  'Один лучший рекорд на язык ($max Upsert)',
  'mongodb',
  'db',
  'medium',
  'medium',
  11,
  'Compound Unique Index + $max',
  $sum$Уникальный индекс (userId, language) гарантирует ровно 1 документ на язык, а оператор $max обновляет wpm только вверх.$sum$,
  ARRAY['unique: true compound index', '$max: { wpm }', 'upsert: true'],
  $snip$await db.collection("typingRuns").createIndex(
  { userId: 1, language: 1 },
  { unique: true }
);

await db.collection("typingRuns").updateOne(
  { userId, language: "python" },
  {
    $max: { wpm: newWpm },
    $setOnInsert: { createdAt: new Date() },
    $set: { updatedAt: new Date() }
  },
  { upsert: true }
);$snip$
),
(
  'mongo-facet-pagination',
  'Данные + общее число за 1 запрос ($facet)',
  'mongodb',
  'db',
  'medium',
  'medium',
  12,
  'Aggregation $facet для пагинации',
  $sum$Стадия $facet выполняет две ветки параллельно: считает total через $count и возвращает текущую страницу через $skip/$limit.$sum$,
  ARRAY['$facet', '$count: "total"', '$skip + $limit'],
  $snip$const [pageResult] = await db.collection("snippets").aggregate([
  { $match: { category: "code" } },
  {
    $facet: {
      items: [{ $sort: { stepOrder: 1 } }, { $skip: 0 }, { $limit: 20 }],
      meta: [{ $count: "total" }]
    }
  }
]).toArray();$snip$
),
(
  'mongo-bucket-histogram',
  'Гистограмма скоростей WPM ($bucket)',
  'mongodb',
  'db',
  'medium',
  'medium',
  13,
  'Аналитический оператор $bucket',
  $sum$Распределяет игроков по интервалам скорости (0–40, 40–80, 80–120, 120+) для построения графика распределения.$sum$,
  ARRAY['$bucket', 'boundaries: [0, 40, 80, 120]', 'default: "120+"'],
  $snip$const distribution = await db.collection("typingRuns").aggregate([
  {
    $bucket: {
      groupBy: "$wpm",
      boundaries: [0, 40, 80, 120],
      default: "120+",
      output: { count: { $sum: 1 }, avgAcc: { $avg: "$accuracy" } }
    }
  }
]).toArray();$snip$
),
(
  'mongo-partial-index',
  'Частичный индекс partialFilterExpression',
  'mongodb',
  'db',
  'medium',
  'short',
  14,
  'Экономия RAM под индексы в MongoDB',
  $sum$Индексирует только элитные результаты со скоростью от 80 WPM, уменьшая размер индекса в оперативной памяти.$sum$,
  ARRAY['partialFilterExpression', '$gte: 80', 'createIndex()'],
  $snip$await db.collection("typingRuns").createIndex(
  { language: 1, wpm: -1 },
  {
    name: "idx_elite_leaderboard",
    partialFilterExpression: { wpm: { $gte: 80 } }
  }
);$snip$
),
(
  'mongo-cursor-pagination',
  'Быстрая Keyset-пагинация по _id',
  'mongodb',
  'db',
  'hard',
  'long',
  15,
  'Seek Pagination без медленного $skip',
  $sum$Фильтрует документы по _id: { $lt: lastSeenId } вместо $skip, сохраняя стабильную производительность на больших коллекциях.$sum$,
  ARRAY['_id: { $lt: cursorId }', 'ObjectId', '.limit(limit + 1)', 'hasMore'],
  $snip$export async function fetchRunsCursor(db: Db, lastId: string | null, limit = 25) {
  const filter: Record<string, unknown> = {};
  if (lastId) {
    filter._id = { $lt: new ObjectId(lastId) };
  }
  const rows = await db.collection("typingRuns")
    .find(filter)
    .sort({ _id: -1 })
    .limit(limit + 1)
    .toArray();

  const hasMore = rows.length > limit;
  const items = rows.slice(0, limit);
  const nextCursor = hasMore && items.length > 0 ? items[items.length - 1]._id.toString() : null;
  return { items, nextCursor, hasMore };
}$snip$
),
(
  'mongo-pipeline-conditional-upsert',
  'Умный Pipeline Update (перезапись рекорда)',
  'mongodb',
  'db',
  'hard',
  'long',
  16,
  'Update with Aggregation Pipeline + $cond',
  $sum$Использует pipeline-обновление с $cond и $gt прямо внутри updateOne, чтобы перезаписать поля режима и точности только при побитии рекорда.$sum$,
  ARRAY['updateOne(filter, [pipeline])', '$cond', '$gt', '$ifNull'],
  $snip$await db.collection("typingRuns").updateOne(
  { userId, language },
  [
    {
      $set: {
        isImproved: { $gt: [newWpm, { $ifNull: ["$wpm", -1] }] },
        wpm: { $cond: [{ $gt: [newWpm, { $ifNull: ["$wpm", -1] }] }, newWpm, "$wpm"] },
        accuracy: { $cond: [{ $gt: [newWpm, { $ifNull: ["$wpm", -1] }] }, newAcc, "$accuracy"] },
        mode: { $cond: [{ $gt: [newWpm, { $ifNull: ["$wpm", -1] }] }, newMode, "$mode"] },
        updatedAt: "$$NOW"
      }
    }
  ],
  { upsert: true }
);$snip$
),
(
  'mongo-transaction-session',
  'ACID-транзакция MongoDB (withTransaction)',
  'mongodb',
  'db',
  'hard',
  'long',
  17,
  'ClientSession + withTransaction',
  $sum$Оборачивает обновление записи пользователя и списание баланса в распределённую транзакцию Replica Set с автоматическим откатом при ошибке.$sum$,
  ARRAY['client.startSession()', 'session.withTransaction()', 'session.endSession()'],
  $snip$const session = client.startSession();
try {
  await session.withTransaction(async () => {
    const wallet = await db.collection("wallets").findOneAndUpdate(
      { userId, balance: { $gte: cost } },
      { $inc: { balance: -cost } },
      { session, returnDocument: "after" }
    );
    if (!wallet) throw new Error("Insufficient balance");

    await db.collection("badges").insertOne(
      { userId, badgeId, unlockedAt: new Date() },
      { session }
    );
  });
} finally {
  await session.endSession();
}$snip$
),
(
  'mongo-change-stream',
  'Подписка на изменения через Change Streams',
  'mongodb',
  'db',
  'hard',
  'medium',
  18,
  'collection.watch() в реальном времени',
  $sum$Слушает события вставки и обновления в коллекции typingRuns и мгновенно обновляет кэш таблицы лидеров при новом рекорде.$sum$,
  ARRAY['collection.watch()', 'operationType', 'fullDocument: "updateLookup"'],
  $snip$const stream = db.collection("typingRuns").watch(
  [{ $match: { operationType: { $in: ["insert", "update"] } } }],
  { fullDocument: "updateLookup" }
);

for await (const change of stream) {
  const doc = change.fullDocument;
  if (doc) {
    await publishLeaderboardUpdate(doc.language, doc.wpm);
  }
}$snip$
),
(
  'mongo-schema-validation',
  'JSON Schema Validation на уровне коллекции',
  'mongodb',
  'db',
  'expert',
  'long',
  19,
  '$jsonSchema Validator в MongoDB',
  $sum$Защищает базу данных от мусорных документов прямо в движке MongoDB: проверяет типы, обязательные поля и диапазон точности 0..100.$sum$,
  ARRAY['validator: { $jsonSchema }', 'bsonType', 'minimum / maximum', 'validationLevel: "strict"'],
  $snip$await db.createCollection("typingRuns", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["userId", "language", "wpm", "accuracy", "createdAt"],
      properties: {
        userId: { bsonType: "string" },
        language: { bsonType: "string", maxLength: 24 },
        wpm: { bsonType: ["double", "int"], minimum: 0, maximum: 320 },
        accuracy: { bsonType: ["double", "int"], minimum: 0, maximum: 100 },
        createdAt: { bsonType: "date" }
      }
    }
  },
  validationLevel: "strict"
});$snip$
),
(
  'mongo-leaderboard-pipeline',
  'Сложный Pipeline лидерборда с $setWindowFields',
  'mongodb',
  'db',
  'expert',
  'long',
  20,
  '$setWindowFields + $lookup + $project',
  $sum$Выбирает топ-25 игроков по выбранному языку, присваивает точные места через оконную стадию $setWindowFields и присоединяет профили.$sum$,
  ARRAY['$setWindowFields', '$denseRank', '$lookup', '$unwind'],
  $snip$const leaderboard = await db.collection("typingRuns").aggregate([
  { $match: { language: "python" } },
  { $sort: { wpm: -1, accuracy: -1 } },
  { $limit: 25 },
  {
    $setWindowFields: {
      sortBy: { wpm: -1 },
      output: { rank: { $denseRank: {} } }
    }
  },
  {
    $lookup: {
      from: "users",
      localField: "userId",
      foreignField: "_id",
      as: "user"
    }
  },
  { $unwind: "$user" },
  { $project: { _id: 0, rank: 1, username: "$user.username", wpm: 1, accuracy: 1 } }
]).toArray();$snip$
),
(
  'redis-set-ops',
  'Уникальные онлайн-игроки через Redis Set',
  'redis',
  'db',
  'easy',
  'short',
  7,
  'SADD, SCARD и SISMEMBER',
  $sum$Хранит уникальные идентификаторы активных пользователей за сегодня и мгновенно считает их число командой SCARD.$sum$,
  ARRAY['SADD', 'SCARD', 'SISMEMBER', 'EXPIRE'],
  $snip$SADD online:2026-12-01 "user:42" "user:87"
SCARD online:2026-12-01
SISMEMBER online:2026-12-01 "user:42"
EXPIRE online:2026-12-01 86400$snip$
),
(
  'redis-mget-batch',
  'Пакетное чтение MGET вместо N запросов',
  'redis',
  'db',
  'easy',
  'short',
  8,
  'MSET / MGET оптимизация round-trip',
  $sum$Читает несколько ключей конфигурации за один сетевой запрос MGET, устраняя проблему N+1 при прогреве кэша.$sum$,
  ARRAY['MSET', 'MGET', 'single round-trip'],
  $snip$MSET cfg:theme "dark" cfg:sound "mech_thock" cfg:limit "25"
MGET cfg:theme cfg:sound cfg:limit$snip$
),
(
  'redis-incrby-counter',
  'Счётчики статистики INCRBY и DECR',
  'redis',
  'db',
  'easy',
  'short',
  9,
  'Атомарные целочисленные счётчики',
  $sum$Безопасно увеличивает счётчик завершённых забегов при параллельных запросах от тысяч пользователей без блокировок.$sum$,
  ARRAY['INCR', 'INCRBY', 'DECR', 'GET'],
  $snip$INCR stats:runs:total
INCRBY stats:chars:python 240
GET stats:runs:total$snip$
),
(
  'redis-scan-pattern',
  'Безопасный перебор ключей через SCAN',
  'redis',
  'db',
  'easy',
  'short',
  10,
  'SCAN вместо блокирующего KEYS *',
  $sum$В отличие от команды KEYS *, итератор SCAN не замораживает сервер Redis и безопасно находит ключи по шаблону.$sum$,
  ARRAY['SCAN cursor', 'MATCH session:*', 'COUNT 100'],
  $snip$SCAN 0 MATCH "session:*" COUNT 100
UNLINK session:expired:991$snip$
),
(
  'redis-pubsub-events',
  'Широковещательные события PUBLISH / SUBSCRIBE',
  'redis',
  'db',
  'medium',
  'short',
  11,
  'Redis Pub/Sub между инстансами API',
  $sum$Рассылает уведомление о новом рекорде всем запущенным репликам бэкенда для мгновенного обновления WebSocket-клиентов.$sum$,
  ARRAY['SUBSCRIBE channel', 'PUBLISH channel msg', 'PUBSUB CHANNELS'],
  $snip$SUBSCRIBE events:leaderboard
PUBLISH events:leaderboard '{"language":"python","username":"akira","wpm":118}'
PUBSUB NUMSUB events:leaderboard$snip$
),
(
  'redis-hyperloglog',
  'Подсчёт миллионов уников в 12 КБ (HyperLogLog)',
  'redis',
  'db',
  'medium',
  'short',
  12,
  'PFADD и PFCOUNT',
  $sum$Оценивает число уникальных посетителей с точностью ~99.2%, занимая максимум 12 килобайт памяти независимо от миллиона записей.$sum$,
  ARRAY['PFADD', 'PFCOUNT', 'PFMERGE'],
  $snip$PFADD visitors:2026-12-01 "ip:10.0.0.1" "ip:10.0.0.2" "ip:10.0.0.1"
PFCOUNT visitors:2026-12-01
PFMERGE visitors:week visitors:2026-12-01 visitors:2026-12-02$snip$
),
(
  'redis-sliding-window-zset',
  'Точный Sliding Window Rate Limiter на ZSET',
  'redis',
  'db',
  'medium',
  'short',
  13,
  'ZREMRANGEBYSCORE + ZADD + ZCARD',
  $sum$Удаляет из Sorted Set события старше 60 секунд, добавляет текущий запрос по timestamp и проверяет количество за окно.$sum$,
  ARRAY['ZREMRANGEBYSCORE', 'ZADD timestamp', 'ZCARD', 'EXPIRE'],
  $snip$MULTI
ZREMRANGEBYSCORE rl:user:42 0 1700000000
ZADD rl:user:42 1700000060 "req-uuid-1"
ZCARD rl:user:42
EXPIRE rl:user:42 60
EXEC$snip$
),
(
  'redis-session-hash-ttl',
  'Хранение сессии в Hash с полями и TTL',
  'redis',
  'db',
  'medium',
  'short',
  14,
  'HSET + HEXPIRE / EXPIRE',
  $sum$Хранит данные авторизованной сессии в одном Hash-ключе, позволяя обновлять last_seen без перезаписи всей структуры.$sum$,
  ARRAY['HSET', 'HGET', 'HMGET', 'EXPIRE 604800'],
  $snip$HSET sess:abc99 user_id "u-42" username "akira" ip "192.168.1.10"
HMGET sess:abc99 user_id username
EXPIRE sess:abc99 604800$snip$
),
(
  'redis-streams-consumer-group',
  'Надёжная обработка событий (Redis Streams)',
  'redis',
  'db',
  'hard',
  'medium',
  15,
  'XADD, XGROUP CREATE, XREADGROUP, XACK',
  $sum$В отличие от Pub/Sub, Redis Streams сохраняет сообщения на диске, распределяет их по Consumer Group и требует подтверждения XACK.$sum$,
  ARRAY['XADD stream *', 'XGROUP CREATE', 'XREADGROUP GROUP', 'XACK'],
  $snip$XADD stream:runs MAXLEN ~ 10000 * user_id "u-42" language "python" wpm "108.5" accuracy "98.2"
XGROUP CREATE stream:runs analytics-workers $ MKSTREAM
XREADGROUP GROUP analytics-workers worker-1 COUNT 10 BLOCK 2000 STREAMS stream:runs >
XACK stream:runs analytics-workers 1700000000000-0
XPENDING stream:runs analytics-workers - + 10$snip$
),
(
  'redis-lua-token-bucket',
  'Атомарный Token Bucket на Lua (EVAL)',
  'redis',
  'db',
  'hard',
  'long',
  16,
  'Серверный Lua-скрипт в Redis',
  $sum$Выполняет чтение остатка токенов, пополнение по прошедшему времени и списание за один неделимый шаг внутри Redis без гонок.$sum$,
  ARRAY['EVAL', 'redis.call("HMGET")', 'math.min()', 'EXPIRE'],
  $snip$EVAL "
local key = KEYS[1]
local cap = tonumber(ARGV[1])
local rate = tonumber(ARGV[2])
local now = tonumber(ARGV[3])
local data = redis.call('HMGET', key, 'tokens', 'ts')
local tokens = tonumber(data[1]) or cap
local ts = tonumber(data[2]) or now
tokens = math.min(cap, tokens + (now - ts) * rate)
if tokens < 1 then return 0 end
redis.call('HSET', key, 'tokens', tokens - 1, 'ts', now)
redis.call('EXPIRE', key, 120)
return 1
" 1 tb:ip:10.0.0.5 20 0.5 1700000100$snip$
),
(
  'redis-node-cache-aside',
  'Cache-Aside с защитой от Stampede (Node + Redis)',
  'redis',
  'db',
  'hard',
  'long',
  17,
  'ioredis + SET NX lock при промахе кэша',
  $sum$Если кэш истёк, только один запрос ставит короткую блокировку NX и идёт в PostgreSQL, защищая базу от лавины одинаковых запросов.$sum$,
  ARRAY['redis.get()', 'redis.set(..., "EX", 60)', 'NX lock', 'JSON.parse'],
  $snip$export async function getLeaderboardCached(redis: Redis, loadFromPg: () => Promise<unknown>) {
  const cacheKey = "lb:top:all";
  const hit = await redis.get(cacheKey);
  if (hit) return JSON.parse(hit);

  const lockKey = "lock:lb:top";
  const gotLock = await redis.set(lockKey, "1", "EX", 5, "NX");
  if (!gotLock) {
    await new Promise((r) => setTimeout(r, 80));
    const retryHit = await redis.get(cacheKey);
    if (retryHit) return JSON.parse(retryHit);
  }

  const fresh = await loadFromPg();
  await redis.set(cacheKey, JSON.stringify(fresh), "EX", 30);
  await redis.del(lockKey);
  return fresh;
}$snip$
),
(
  'redis-pipeline-batch',
  'Пакетный Pipeline в ioredis для скорости x10',
  'redis',
  'db',
  'hard',
  'long',
  18,
  'redis.pipeline() batching',
  $sum$Отправляет десятки команд ZADD и HSET одним сетевым пакетом через pipeline(), экономя время на ожидании каждого ответа.$sum$,
  ARRAY['redis.pipeline()', 'pipeline.zadd()', 'pipeline.expire()', 'await pipeline.exec()'],
  $snip$export async function syncTopRecords(
  redis: Redis,
  records: Array<{ username: string; language: string; wpm: number; accuracy: number }>
) {
  const pipe = redis.pipeline();
  for (const rec of records) {
    const zKey = `lb:${rec.language}`;
    const hKey = `best:${rec.username}:${rec.language}`;
    pipe.zadd(zKey, rec.wpm, rec.username);
    pipe.hset(hKey, { wpm: rec.wpm, accuracy: rec.accuracy });
    pipe.expire(zKey, 3600);
    pipe.expire(hKey, 3600);
  }
  return pipe.exec();
}$snip$
),
(
  'redis-best-record-lua',
  'Атомарная перезапись рекорда по языку в Redis',
  'redis',
  'db',
  'expert',
  'medium',
  19,
  'ZSCORE + ZADD + Hash update в Lua',
  $sum$Сравнивает новый WPM со старым прямо внутри Redis: обновляет Hash пользователя и глобальный Sorted Set только если рекорд побит.$sum$,
  ARRAY['ZSCORE', 'ZADD', 'HSET', 'atomic record replacement'],
  $snip$EVAL "
local zkey = KEYS[1]
local hkey = KEYS[2]
local user = ARGV[1]
local wpm = tonumber(ARGV[2])
local acc = ARGV[3]
local prev = tonumber(redis.call('ZSCORE', zkey, user))
if prev ~= nil and prev >= wpm then
  return 0
end
redis.call('ZADD', zkey, wpm, user)
redis.call('HSET', hkey, 'wpm', wpm, 'accuracy', acc)
return 1
" 2 lb:python best:u42:python "akira" 116.5 "98.9"$snip$
),
(
  'redis-sentinel-cluster-cfg',
  'Конфигурация отказоустойчивого Redis клиента',
  'redis',
  'db',
  'expert',
  'long',
  20,
  'ioredis TLS + Retry Strategy + Graceful Quit',
  $sum$Настраивает клиент Redis с TLS для продакшена, экспоненциальной стратегией переподключения, таймаутами команд и корректным закрытием.$sum$,
  ARRAY['tls: { rejectUnauthorized: true }', 'retryStrategy', 'maxRetriesPerRequest', 'redis.quit()'],
  $snip$import Redis from "ioredis";

export function createRedisClient(url: string) {
  const isTls = url.startsWith("rediss://");
  const client = new Redis(url, {
    tls: isTls ? { rejectUnauthorized: true } : undefined,
    connectTimeout: 5000,
    maxRetriesPerRequest: 3,
    enableReadyCheck: true,
    retryStrategy(times) {
      if (times > 10) return null;
      return Math.min(times * 150, 3000);
    },
  });

  client.on("error", (err) => console.error("Redis error:", err.message));
  return client;
}$snip$
)
ON CONFLICT (slug) DO UPDATE SET
  title = EXCLUDED.title,
  language = EXCLUDED.language,
  category = EXCLUDED.category,
  difficulty = EXCLUDED.difficulty,
  length_tier = EXCLUDED.length_tier,
  step_order = EXCLUDED.step_order,
  topic = EXCLUDED.topic,
  summary = EXCLUDED.summary,
  key_concepts = EXCLUDED.key_concepts,
  content = EXCLUDED.content;
