-- 013: Deep internals, architecture & production curriculum for UI & DB tracks (112 lessons, steps 21..36)
INSERT INTO snippets (
  slug, title, language, category, difficulty, length_tier,
  module_name, step_order, topic, summary, key_concepts, content
) VALUES
(
  'react-use-memo-callback',
  'Оптимизация рендеров: useMemo + React.memo',
  'react',
  'ui',
  'medium',
  'long',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'Referential Equality в React Reconciliation',
  $sum$Кэширует тяжёлую сортировку списка лидеров через useMemo и предотвращает лишние перерендеры дочерних строк таблицы с помощью React.memo.$sum$,
  ARRAY['useMemo(() => ...)', 'React.memo()', 'dependency array'],
  $snip$const LeaderboardRow = React.memo(function LeaderboardRow({ item }: { item: LeaderEntry }) {
  return <tr><td>{item.username}</td><td>{Math.round(item.wpm)}</td></tr>;
});

export function SortedBoard({ entries, minWpm }: { entries: LeaderEntry[]; minWpm: number }) {
  const top = useMemo(
    () => entries.filter((e) => e.wpm >= minWpm).sort((a, b) => b.wpm - a.wpm),
    [entries, minWpm]
  );
  return <table><tbody>{top.map((e) => <LeaderboardRow key={e.id} item={e} />)}</tbody></table>;
}$snip$
),
(
  'react-use-layout-effect',
  'Синхронные измерения DOM (useLayoutEffect)',
  'react',
  'ui',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'useLayoutEffect до отрисовки кадра (no flicker)',
  $sum$Измеряет высоту/позицию триггера до перерисовки экрана браузером, чтобы выпадающий поповер открывался вверх или вниз без мигания.$sum$,
  ARRAY['useLayoutEffect', 'getBoundingClientRect()', 'window.innerHeight'],
  $snip$export function useFlipDirection(ref: React.RefObject<HTMLElement | null>, open: boolean) {
  const [openUp, setOpenUp] = useState(false);

  useLayoutEffect(() => {
    if (!open || !ref.current) return;
    const rect = ref.current.getBoundingClientRect();
    setOpenUp(window.innerHeight - rect.bottom < 280);
  }, [open, ref]);

  return openUp;
}$snip$
),
(
  'react-use-sync-external-store',
  'Подписка на браузерное API (useSyncExternalStore)',
  'react',
  'ui',
  'hard',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Безопасная интеграция внешнего стора в React 18+',
  $sum$Подписывает компонент на состояние сети navigator.onLine без tearing-эффектов при конкурентном рендеринге React 18.$sum$,
  ARRAY['useSyncExternalStore', 'subscribe / getSnapshot', 'getServerSnapshot'],
  $snip$function subscribeOnline(cb: () => void) {
  window.addEventListener("online", cb);
  window.addEventListener("offline", cb);
  return () => {
    window.removeEventListener("online", cb);
    window.removeEventListener("offline", cb);
  };
}

export function useOnlineStatus(): boolean {
  return useSyncExternalStore(
    subscribeOnline,
    () => navigator.onLine,
    () => true
  );
}$snip$
),
(
  'react-use-transition-search',
  'Неблокирующий поиск с useTransition',
  'react',
  'ui',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Concurrent UI: срочный ввод vs фоновый фильтр',
  $sum$Разделяет срочное обновление строки ввода (input) и отложенную фильтрацию 600+ уроков через startTransition, сохраняя плавный ввод.$sum$,
  ARRAY['useTransition()', 'isPending', 'startTransition(() => ...)'],
  $snip$export function SmoothSearch({ items }: { items: Snippet[] }) {
  const [input, setInput] = useState("");
  const [query, setQuery] = useState("");
  const [isPending, startTransition] = useTransition();

  function onInput(val: string) {
    setInput(val);
    startTransition(() => setQuery(val));
  }

  return <input value={input} onChange={(e) => onInput(e.target.value)} data-pending={isPending} />;
}$snip$
),
(
  'react-use-deferred-value',
  'Отложенное значение useDeferredValue',
  'react',
  'ui',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'Плавный UI при тяжёлой отрисовке списков',
  $sum$Позволяет интерфейсу отставать на один фоновый кадр при быстром наборе текста фильтра, чтобы курсор ввода никогда не лагал.$sum$,
  ARRAY['useDeferredValue(query)', 'isStale = query !== deferred', 'opacity transition'],
  $snip$export function DeferredResults({ query, list }: { query: string; list: string[] }) {
  const deferred = useDeferredValue(query);
  const filtered = useMemo(
    () => list.filter((x) => x.toLowerCase().includes(deferred.toLowerCase())),
    [list, deferred]
  );
  return <ul className={query !== deferred ? "opacity-60" : ""}>{filtered.map((x) => <li key={x}>{x}</li>)}</ul>;
}$snip$
),
(
  'react-create-portal',
  'Модальный портал через createPortal',
  'react',
  'ui',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'Рендер вне родительского overflow: hidden',
  $sum$Монтирует тултип или модальное окно напрямую в document.body через createPortal, сохраняя всплытие React-событий и контекст.$sum$,
  ARRAY['createPortal(children, document.body)', 'react-dom', 'z-50 isolation'],
  $snip$import { createPortal } from "react-dom";

export function ModalPortal({ open, children }: { open: boolean; children: React.ReactNode }) {
  if (!open || typeof document === "undefined") return null;
  return createPortal(
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60">{children}</div>,
    document.body
  );
}$snip$
),
(
  'react-forward-ref-imperative',
  'Передача ref и useImperativeHandle',
  'react',
  'ui',
  'medium',
  'long',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'Контролируемый публичный API дочернего компонента',
  $sum$Предоставляет родителю только безопасные методы focusAndSelect() и clear() вместо полного доступа к внутреннему DOM-элементу.$sum$,
  ARRAY['forwardRef', 'useImperativeHandle', 'innerRef.current?.focus()'],
  $snip$export interface InputHandle { focusAndClear: () => void; }

export const SmartInput = forwardRef<InputHandle, { value: string; onChange: (v: string) => void }>(
  function SmartInput({ value, onChange }, ref) {
    const inputRef = useRef<HTMLInputElement>(null);
    useImperativeHandle(ref, () => ({
      focusAndClear() {
        onChange("");
        inputRef.current?.focus();
      },
    }));
    return <input ref={inputRef} value={value} onChange={(e) => onChange(e.target.value)} />;
  }
);$snip$
),
(
  'react-use-id-a11y',
  'Уникальные связки label/input через useId()',
  'react',
  'ui',
  'easy',
  'long',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'SSR-безопасная генерация ID в React 18+',
  $sum$Генерирует стабильные уникальные ID для связки <label htmlFor> и aria-describedby, исключая конфликты при нескольких полях на странице.$sum$,
  ARRAY['useId()', 'htmlFor={id}', 'aria-describedby'],
  $snip$export function FormField({ label, hint, value, onChange }: { label: string; hint: string; value: string; onChange: (v: string) => void }) {
  const id = useId();
  const hintId = id + "-hint";
  return (
    <div>
      <label htmlFor={id}>{label}</label>
      <input id={id} aria-describedby={hintId} value={value} onChange={(e) => onChange(e.target.value)} />
      <p id={hintId} className="text-xs text-slate-500">{hint}</p>
    </div>
  );
}$snip$
),
(
  'react-compound-components',
  'Паттерн Compound Components (Tabs.List / Panel)',
  'react',
  'ui',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'Гибкий декларативный API дизайн-системы',
  $sum$Связывает подкомпоненты Tabs.Trigger и Tabs.Content общим Context, избавляя от десятков пропсов вроде tabTitles или renderTabContent.$sum$,
  ARRAY['Context sharing', 'Object.assign / property attach', 'compound API'],
  $snip$const TabsCtx = createContext<{ active: string; setActive: (v: string) => void } | null>(null);

export function TabsRoot({ defaultTab, children }: { defaultTab: string; children: React.ReactNode }) {
  const [active, setActive] = useState(defaultTab);
  return <TabsCtx.Provider value={{ active, setActive }}>{children}</TabsCtx.Provider>;
}

export function TabTrigger({ id, children }: { id: string; children: React.ReactNode }) {
  const ctx = useContext(TabsCtx)!;
  return <button aria-selected={ctx.active === id} onClick={() => ctx.setActive(id)}>{children}</button>;
}

export function TabPanel({ id, children }: { id: string; children: React.ReactNode }) {
  const ctx = useContext(TabsCtx)!;
  return ctx.active === id ? <div>{children}</div> : null;
}$snip$
),
(
  'react-context-split',
  'Разделение StateContext и DispatchContext',
  'react',
  'ui',
  'medium',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'Избегаем лишних ререндеров кнопок действий',
  $sum$Выносит функцию dispatch в отдельный Context от state: кнопки, которые только отправляют действия, вообще не перерендериваются при смене состояния.$sum$,
  ARRAY['StateContext vs DispatchContext', 'stable dispatch', 'useReducer'],
  $snip$const StateCtx = createContext<{ count: number }>({ count: 0 });
const DispatchCtx = createContext<React.Dispatch<{ type: "inc" }>>(() => {});

export function CounterProvider({ children }: { children: React.ReactNode }) {
  const [state, dispatch] = useReducer((s: { count: number }) => ({ count: s.count + 1 }), { count: 0 });
  return (
    <DispatchCtx.Provider value={dispatch}>
      <StateCtx.Provider value={state}>{children}</StateCtx.Provider>
    </DispatchCtx.Provider>
  );
}$snip$
),
(
  'react-suspense-lazy',
  'Code Splitting через React.lazy + Suspense',
  'react',
  'ui',
  'easy',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'Уменьшение стартового бандла SPA',
  $sum$Выносит тяжёлую вкладку статистики или графиков в отдельный JS-чанк, который загружается только при переходе пользователя на вкладку.$sum$,
  ARRAY['React.lazy(() => import(...))', '<Suspense fallback={...}>', 'code splitting'],
  $snip$const LazySyllabusModal = React.lazy(() => import("./SyllabusModal"));

export function AppLazyWrapper({ open, onClose }: { open: boolean; onClose: () => void }) {
  if (!open) return null;
  return (
    <Suspense fallback={<div className="p-6 text-xs">Загрузка карты курса...</div>}>
      <LazySyllabusModal onClose={onClose} />
    </Suspense>
  );
}$snip$
),
(
  'react-virtual-list-math',
  'Виртуализация длинных списков (Windowing)',
  'react',
  'ui',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  'Рендер только видимых строк из 10 000 элементов',
  $sum$Вычисляет startIndex и endIndex по scrollTop контейнера и отрисовывает лишь ~15 видимых элементов с верхним отступом translateY.$sum$,
  ARRAY['scrollTop / rowHeight', 'overscan buffer', 'transform: translateY()'],
  $snip$export function VirtualList({ items, rowHeight = 44, height = 360 }: { items: string[]; rowHeight?: number; height?: number }) {
  const [scrollTop, setScrollTop] = useState(0);
  const start = Math.max(0, Math.floor(scrollTop / rowHeight) - 3);
  const visibleCount = Math.ceil(height / rowHeight) + 6;
  const slice = items.slice(start, start + visibleCount);

  return (
    <div onScroll={(e) => setScrollTop(e.currentTarget.scrollTop)} style={{ height }} className="overflow-y-auto">
      <div style={{ height: items.length * rowHeight, position: "relative" }}>
        <div style={{ transform: `translateY(${start * rowHeight}px)` }}>
          {slice.map((row, i) => <div key={start + i} style={{ height: rowHeight }}>{row}</div>)}
        </div>
      </div>
    </div>
  );
}$snip$
),
(
  'react-websocket-hook',
  'Хук useLiveFeed для WebSocket с cleanup',
  'react',
  'ui',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'Управление live-соединением в useEffect',
  $sum$Подключается к потоку обновлений, хранит статус соединения ("connecting" | "open" | "closed") и закрывает сокет при размонтировании компонента.$sum$,
  ARRAY['new WebSocket(url)', 'readyState', 'ws.close() cleanup'],
  $snip$export function useLiveFeed<T>(url: string) {
  const [status, setStatus] = useState<"connecting" | "open" | "closed">("connecting");
  const [lastEvent, setLastEvent] = useState<T | null>(null);

  useEffect(() => {
    const ws = new WebSocket(url);
    ws.onopen = () => setStatus("open");
    ws.onmessage = (e) => setLastEvent(JSON.parse(e.data) as T);
    ws.onclose = () => setStatus("closed");
    return () => ws.close();
  }, [url]);

  return { status, lastEvent };
}$snip$
),
(
  'react-testing-library-ui',
  'Тестирование UI в React Testing Library',
  'react',
  'ui',
  'medium',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'Тестирование поведения, а не внутренней реализации',
  $sum$Симулирует реальный клик пользователя с помощью userEvent, проверяет открытие кастомного списка и выбор опции по ARIA-ролям.$sum$,
  ARRAY['render()', 'screen.getByRole()', 'userEvent.click()', 'toHaveAttribute'],
  $snip$import { render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";

it("opens custom select and picks an option", async () => {
  const user = userEvent.setup();
  const onChange = vi.fn();
  render(<CustomSelect value="all" onChange={onChange} options={[{ value: "long", label: "Длинные" }]} ariaLabel="Длина" />);

  await user.click(screen.getByRole("button", { name: "Длина" }));
  await user.click(screen.getByRole("option", { name: /Длинные/i }));
  expect(onChange).toHaveBeenCalledWith("long");
});$snip$
),
(
  'react-accessible-roving-menu',
  'Клавиатурная навигация списка (Roving TabIndex)',
  'react',
  'ui',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'ArrowDown / ArrowUp / Home / End в меню',
  $sum$Позволяет пользователю перемещаться по опциям меню стрелками вверх/вниз и клавишами Home/End без использования мыши.$sum$,
  ARRAY['ArrowDown / ArrowUp', 'Home / End', 'activeIndex wrapping'],
  $snip$export function useListKeyNav(count: number, onSelect: (idx: number) => void) {
  const [active, setActive] = useState(0);

  function onKeyDown(e: React.KeyboardEvent) {
    if (e.key === "ArrowDown") {
      e.preventDefault();
      setActive((i) => (i + 1) % Math.max(1, count));
    } else if (e.key === "ArrowUp") {
      e.preventDefault();
      setActive((i) => (i - 1 + Math.max(1, count)) % Math.max(1, count));
    } else if (e.key === "Home") {
      e.preventDefault();
      setActive(0);
    } else if (e.key === "End") {
      e.preventDefault();
      setActive(Math.max(0, count - 1));
    } else if (e.key === "Enter" && count > 0) {
      e.preventDefault();
      onSelect(active);
    }
  }

  return { active, setActive, onKeyDown };
}$snip$
),
(
  'react-optimistic-reducer',
  'Комплексный Async Store с отменой и Optimistic Rollback',
  'react',
  'ui',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'Production Data Hook с AbortController и откатом',
  $sum$Объединяет кэш последнего валидного ответа, отмену устаревшего запроса через AbortController и безопасный откат при сбое сохранения.$sum$,
  ARRAY['AbortController', 'optimistic rollback', 'useCallback', 'error state recovery'],
  $snip$export function useSnippetCatalog(language: string) {
  const [items, setItems] = useState<Snippet[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const ctrl = new AbortController();
    setLoading(true);
    setError(null);
    fetch(`/api/snippets?language=${encodeURIComponent(language)}`, { signal: ctrl.signal })
      .then((res) => {
        if (!res.ok) throw new Error(`HTTP ${res.status}`);
        return res.json();
      })
      .then((data) => setItems(data.snippets))
      .catch((err) => {
        if (err.name !== "AbortError") setError(err.message);
      })
      .finally(() => setLoading(false));

    return () => ctrl.abort();
  }, [language]);

  return { items, loading, error };
}$snip$
),
(
  'html-datalist-suggest',
  'Нативное автодополнение <datalist>',
  'html',
  'ui',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  '<input list="..."> + <datalist>',
  $sum$Подключает встроенные подсказки браузера к обычному полю ввода без единой строки JavaScript.$sum$,
  ARRAY['<input list="tracks-list">', '<datalist id>', '<option value>'],
  $snip$<label for="track-pick">Быстрый выбор трека</label>
<input id="track-pick" list="tracks-list" placeholder="Python, Rust, Redis..." />
<datalist id="tracks-list">
  <option value="Python"></option>
  <option value="TypeScript"></option>
  <option value="PostgreSQL"></option>
</datalist>$snip$
),
(
  'html-output-calc',
  'Тег результата расчёта <output>',
  'html',
  'ui',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  '<output for="a b"> живой результат формы',
  $sum$Семантический тег <output> связывает вычисляемое значение (например, процент громкости) с ползунком <input type="range">.$sum$,
  ARRAY['<output for="vol">', '<input type="range">', 'oninput attribute'],
  $snip$<form oninput="volOut.value = vol.value + '%'">
  <label for="vol">Громкость звука</label>
  <input id="vol" name="vol" type="range" min="10" max="100" value="65" />
  <output name="volOut" for="vol">65%</output>
</form>$snip$
),
(
  'html-template-fragment',
  'Инертный DOM-шаблон <template>',
  'html',
  'ui',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Как <template> хранит разметку без рендера',
  $sum$Содержимое <template> парсится браузером один раз, но не отображается и не загружает ресурсы до клонирования через content.cloneNode(true).$sum$,
  ARRAY['<template id>', 'content.cloneNode(true)', 'inert DOM'],
  $snip$<template id="row-template">
  <tr class="record-row">
    <td class="lang"></td>
    <td class="wpm"></td>
    <td class="acc"></td>
  </tr>
</template>$snip$
),
(
  'html-inert-background',
  'Блокировка фона атрибутом inert',
  'html',
  'ui',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Нативный focus-trap через inert',
  $sum$Атрибут inert на <main> мгновенно отключает клики, выделение и переход по Tab ко всем элементам фона, пока открыто модальное окно.$sum$,
  ARRAY['inert attribute', 'role="dialog"', 'aria-modal="true"'],
  $snip$<main id="app-shell" inert>
  <button type="button">Недоступно, пока открыта модалка</button>
</main>
<div role="dialog" aria-modal="true" aria-labelledby="dlg-title">
  <h2 id="dlg-title">Настройки звуков</h2>
  <button type="button">Закрыть</button>
</div>$snip$
),
(
  'html-aria-expanded-menu',
  'Кнопка меню с aria-expanded и aria-haspopup',
  'html',
  'ui',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'ARIA-контракт кастомного выпадающего списка',
  $sum$Озвучивает скринридеру, что кнопка открывает выпадающий список (aria-haspopup="listbox") и в данный момент он открыт (aria-expanded="true").$sum$,
  ARRAY['aria-haspopup="listbox"', 'aria-expanded', 'role="listbox"', 'role="option"'],
  $snip$<div class="custom-select">
  <button type="button" aria-haspopup="listbox" aria-expanded="true" aria-controls="len-list">
    Длина: Длинные
  </button>
  <ul id="len-list" role="listbox" aria-label="Выбор длины">
    <li role="option" aria-selected="false">Короткие</li>
    <li role="option" aria-selected="true">Длинные</li>
  </ul>
</div>$snip$
),
(
  'html-aria-pressed-toggle',
  'Кнопка-переключатель с aria-pressed',
  'html',
  'ui',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'Toggle Button vs Checkbox в A11y',
  $sum$Атрибут aria-pressed="true/false" превращает обычную кнопку в понятный для вспомогательных технологий переключатель (например, Sound On/Off).$sum$,
  ARRAY['aria-pressed="true"', 'type="button"', 'aria-label'],
  $snip$<button type="button" aria-pressed="true" aria-label="Звук клавиш">
  Звук: Вкл
</button>
<button type="button" aria-pressed="false" aria-label="Скрытый режим Blind">
  Blind Mode: Выкл
</button>$snip$
),
(
  'html-inputmode-mobile',
  'Мобильные клавиатуры: inputmode и enterkeyhint',
  'html',
  'ui',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'UX-подсказки для виртуальных клавиатур',
  $sum$Подсказывает смартфонам показать цифровую клавиатуру (inputmode="numeric") или кнопку "Поиск" на Enter (enterkeyhint="search").$sum$,
  ARRAY['inputmode="numeric"', 'enterkeyhint="search"', 'spellcheck="false"'],
  $snip$<input type="search" inputmode="search" enterkeyhint="search" spellcheck="false" placeholder="Поиск урока..." />
<input type="text" inputmode="numeric" pattern="[0-9]*" placeholder="Целевой WPM (напр. 90)" />$snip$
),
(
  'html-inline-semantics',
  'Встроенная семантика: <abbr>, <kbd>, <time>, <mark>',
  'html',
  'ui',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'Богатая текстовая разметка вместо <span>',
  $sum$Расшифровывает аббревиатуру WPM через <abbr title>, выделяет клавишу через <kbd>, подсвечивает совпадение через <mark> и задаёт машинную дату в <time>.$sum$,
  ARRAY['<abbr title="">', '<kbd>', '<mark>', '<time datetime="">'],
  $snip$<p>
  Ваш рекорд <mark>116</mark> <abbr title="Words Per Minute">WPM</abbr>
  обновлён <time datetime="2026-12-01">1 декабря</time>. Нажмите <kbd>Esc</kbd> для сброса.
</p>$snip$
),
(
  'html-iframe-sandbox',
  'Безопасная изоляция <iframe sandbox>',
  'html',
  'ui',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'Песочница iframe и защита от XSS',
  $sum$Ограничивает встроенный превью-фрейм минимальными правами через sandbox="allow-scripts" (без allow-same-origin) и строгим title.$sum$,
  ARRAY['sandbox="allow-scripts"', 'referrerpolicy="no-referrer"', 'loading="lazy"'],
  $snip$<iframe
  src="https://preview.example.com/demo"
  title="Песочница превью CSS"
  sandbox="allow-scripts"
  referrerpolicy="no-referrer"
  loading="lazy"
></iframe>$snip$
),
(
  'html-security-links',
  'Безопасные внешние ссылки rel="noopener noreferrer"',
  'html',
  'ui',
  'easy',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'Защита от reverse tabnabbing',
  $sum$Отключает доступ новой вкладки к window.opener и скрывает исходный URL в Referer при переходе по внешней ссылке.$sum$,
  ARRAY['target="_blank"', 'rel="noopener noreferrer"', 'external link a11y'],
  $snip$<a href="https://github.com/Akira-vs96/BlindCode" target="_blank" rel="noopener noreferrer">
  Исходный код на GitHub (откроется в новой вкладке)
</a>$snip$
),
(
  'html-preload-resources',
  'Оптимизация загрузки: preload и preconnect',
  'html',
  'ui',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'Resource Hints для Core Web Vitals (LCP)',
  $sum$Заранее открывает TLS-соединение к CDN шрифтов (preconnect) и ставит критичный моноширинный шрифт в приоритет загрузки (preload).$sum$,
  ARRAY['rel="preconnect"', 'rel="preload"', 'as="font" crossorigin'],
  $snip$<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link rel="preload" href="/fonts/JetBrainsMono.woff2" as="font" type="font/woff2" crossorigin />
<link rel="modulepreload" href="/src/main.tsx" />$snip$
),
(
  'html-video-captions',
  'Доступное видео с субтитрами <track>',
  'html',
  'ui',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  '<video> + <track kind="captions" srclang>',
  $sum$Добавляет дорожки субтитров на русском и английском к обучающему видеоролику, делая контент доступным без звука.$sum$,
  ARRAY['<video controls preload="metadata">', '<track kind="captions">', 'srclang="ru"'],
  $snip$<video controls preload="metadata" poster="/assets/poster.webp" width="800">
  <source src="/assets/blindcode-demo.webm" type="video/webm" />
  <track kind="captions" src="/assets/sub-ru.vtt" srclang="ru" label="Русский" default />
  <track kind="captions" src="/assets/sub-en.vtt" srclang="en" label="English" />
</video>$snip$
),
(
  'html-aria-errormessage',
  'Связка ошибок формы aria-invalid + role="alert"',
  'html',
  'ui',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'Мгновенное объявление ошибок скринридерам',
  $sum$Связывает невалидное поле с конкретным блоком ошибки через aria-errormessage и role="alert", чтобы пользователь сразу услышал причину.$sum$,
  ARRAY['aria-invalid="true"', 'aria-errormessage="pwd-err"', 'role="alert"'],
  $snip$<div class="form-control">
  <label for="pwd">Пароль</label>
  <input
    id="pwd"
    type="password"
    aria-invalid="true"
    aria-errormessage="pwd-err"
    autocomplete="current-password"
  />
  <p id="pwd-err" role="alert" class="error-text">
    Пароль должен содержать минимум 8 символов.
  </p>
</div>$snip$
),
(
  'html-heading-hierarchy',
  'Иерархия заголовков h1..h3 и секционирование',
  'html',
  'ui',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'Правильный Document Outline без пропусков уровней',
  $sum$Строит строгую древовидную структуру заголовков (h1 -> h2 -> h3), по которой пользователи скринридеров и поисковики понимают разделы страницы.$sum$,
  ARRAY['single <h1>', '<section aria-labelledby>', 'no skipped heading levels'],
  $snip$<main>
  <h1>Тренажёр слепой печати BlindCode</h1>
  <section aria-labelledby="sec-code">
    <h2 id="sec-code">Направления программирования</h2>
    <article>
      <h3>Python: от функций до FastAPI</h3>
      <p>36 пошаговых уроков с разбором синтаксиса.</p>
    </article>
  </section>
</main>$snip$
),
(
  'html-svg-accessible-chart',
  'Доступный SVG-график скорости WPM',
  'html',
  'ui',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'role="img" + <title> + <desc> внутри SVG',
  $sum$Делает встроенный SVG-график понятным для незрячих пользователей с помощью role="img", aria-labelledby и описательных тегов <title>/<desc>.$sum$,
  ARRAY['role="img"', 'aria-labelledby="chart-title chart-desc"', '<title> & <desc>'],
  $snip$<svg viewBox="0 0 460 110" role="img" aria-labelledby="chart-title chart-desc">
  <title id="chart-title">График скорости WPM за забег</title>
  <desc id="chart-desc">Пиковая скорость составила 118 WPM на 18-й секунде.</desc>
  <path d="M 12 90 L 160 55 L 310 30 L 448 22" fill="none" stroke="#10b981" stroke-width="2.5" />
</svg>$snip$
),
(
  'html-manifest-pwa-head',
  'Конфигурация веб-приложения PWA + Favicon SVG',
  'html',
  'ui',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'Адаптивные theme-color, SVG-иконка и Web Manifest',
  $sum$Подключает векторный SVG favicon (автоматически меняющий цвет в тёмной теме), задаёт theme-color для верхней панели мобильного браузера и Web Manifest.$sum$,
  ARRAY['media="(prefers-color-scheme: dark)"', 'rel="manifest"', 'type="image/svg+xml"'],
  $snip$<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <meta name="theme-color" content="#f8fafc" media="(prefers-color-scheme: light)" />
  <meta name="theme-color" content="#07090e" media="(prefers-color-scheme: dark)" />
  <link rel="icon" href="/favicon.svg" type="image/svg+xml" />
  <link rel="manifest" href="/site.webmanifest" />
  <title>BlindCode - Тренажёр слепой печати</title>
</head>$snip$
),
(
  'css-box-sizing-reset',
  'Модель блока: box-sizing: border-box',
  'css',
  'ui',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'Почему border и padding не ломают ширину 100%',
  $sum$Глобальный сброс box-sizing: border-box включает padding и border внутрь заданной width/height, избавляя от случайного горизонтального скролла.$sum$,
  ARRAY['box-sizing: border-box', '*, *::before, *::after', 'inherit'],
  $snip$html {
  box-sizing: border-box;
}
*, *::before, *::after {
  box-sizing: inherit;
}$snip$
),
(
  'css-stacking-isolation',
  'Контекст наложения: isolation: isolate',
  'css',
  'ui',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'Управление z-index без войн за z-index: 99999',
  $sum$Свойство isolation: isolate создаёт новый локальный stacking context, поэтому внутренние z-index карточки никогда не конфликтуют с шапкой сайта.$sum$,
  ARRAY['isolation: isolate', 'stacking context', 'z-index containment'],
  $snip$.card-layer {
  position: relative;
  isolation: isolate;
}
.card-layer .backdrop-glow {
  position: absolute;
  inset: 0;
  z-index: -1;
}$snip$
),
(
  'css-cascade-layers',
  'Управление каскадом через @layer',
  'css',
  'ui',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'CSS Cascade Layers (@layer reset, base, components)',
  $sum$Явно задаёт порядок приоритета слоёв стилей независимо от специфичности селекторов и порядка подключения файлов.$sum$,
  ARRAY['@layer reset, components, utilities;', '@layer components { ... }', 'specificity control'],
  $snip$@layer reset, base, components, utilities;

@layer base {
  body { font-family: "Inter", sans-serif; }
}

@layer components {
  .btn { padding: 0.5rem 1rem; border-radius: 0.75rem; }
}$snip$
),
(
  'css-flex-min-width-fix',
  'Фикс переполнения Flexbox (min-width: 0)',
  'css',
  'ui',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Почему text-overflow: ellipsis не работает без min-width: 0',
  $sum$По умолчанию flex-элементы имеют min-width: auto и не сжимаются меньше содержимого; min-width: 0 разрешает аккуратное обрезание длинного текста.$sum$,
  ARRAY['min-width: 0', 'flex: 1 1 0%', 'overflow: hidden'],
  $snip$.flex-row-title {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}
.flex-row-title > .title-text {
  flex: 1 1 0%;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}$snip$
),
(
  'css-subgrid-cards',
  'Выравнивание карточек через CSS Subgrid',
  'css',
  'ui',
  'hard',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'grid-template-rows: subgrid',
  $sum$Заставляет заголовки, описания и футеры всех карточек в одном ряду сетки выравниваться по единым линиям независимо от длины текста.$sum$,
  ARRAY['grid-template-rows: subgrid', 'grid-row: span 3', 'aligned card rows'],
  $snip$.cards-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
  gap: 1rem;
}

.cards-grid > .card {
  display: grid;
  grid-row: span 3;
  grid-template-rows: subgrid;
  gap: 0.75rem;
}$snip$
),
(
  'css-logical-properties',
  'Логические свойства (margin-inline / padding-block)',
  'css',
  'ui',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'Поддержка LTR и RTL направлений из коробки',
  $sum$Заменяет физические отступы left/right/top/bottom на логические inline/block, автоматически адаптируя вёрстку под любые письменности.$sum$,
  ARRAY['margin-inline: auto', 'padding-block: 1rem', 'inline-size'],
  $snip$.page-container {
  max-inline-size: 72rem;
  margin-inline: auto;
  padding-inline: 1.5rem;
  padding-block: 2rem;
}$snip$
),
(
  'css-where-is-selectors',
  'Псевдоклассы :is() и :where() (нулевая специфичность)',
  'css',
  'ui',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'Упрощение длинных селекторов и контроль веса',
  $sum$Селектор :where(...) всегда имеет специфичность 0, позволяя задавать базовые стили, которые легко переопределяются любым классом.$sum$,
  ARRAY[':where(h1, h2, h3)', ':is(:hover, :focus-visible)', 'zero specificity'],
  $snip$:where(article, section) :where(h2, h3) {
  margin-block-end: 0.5rem;
  line-height: 1.25;
}

.nav-link:is(:hover, :focus-visible) {
  color: #10b981;
}$snip$
),
(
  'css-sticky-overflow-clip',
  'Почему position: sticky ломается + overflow: clip',
  'css',
  'ui',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'overflow-x: clip вместо hidden для sticky-элементов',
  $sum$overflow-x: hidden создаёт скролл-контейнер и отключает position: sticky; замена на overflow-x: clip обрезает лишнее, сохраняя липкую шапку.$sum$,
  ARRAY['overflow-x: clip', 'position: sticky', 'top: 0'],
  $snip$.page-wrapper {
  overflow-x: clip;
}

.sticky-toolbar {
  position: sticky;
  top: 4.25rem;
  z-index: 20;
}$snip$
),
(
  'css-scroll-snap-carousel',
  'Плавная карусель без JS (scroll-snap-type)',
  'css',
  'ui',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'Горизонтальный скролл с магнитной привязкой карточек',
  $sum$Примагничивает каждую карточку к началу контейнера при свайпе пальцем или тачпадом с помощью scroll-snap-type: x mandatory.$sum$,
  ARRAY['scroll-snap-type: x mandatory', 'scroll-snap-align: start', 'scroll-padding-inline'],
  $snip$.track-carousel {
  display: flex;
  gap: 0.75rem;
  overflow-x: auto;
  scroll-snap-type: x mandatory;
  scroll-padding-inline: 1rem;
}

.track-carousel > .slide {
  flex: 0 0 260px;
  scroll-snap-align: start;
}$snip$
),
(
  'css-accent-color-forms',
  'Нативные формы с accent-color и color-scheme',
  'css',
  'ui',
  'easy',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'Стилизация чекбоксов, радио и скроллбаров браузера',
  $sum$Перекрашивает стандартные ползунки, чекбоксы и системные скроллбары в фирменный изумрудный цвет и адаптирует их под тему.$sum$,
  ARRAY['accent-color: #10b981', 'color-scheme: light dark', 'caret-color'],
  $snip$:root {
  color-scheme: light;
  accent-color: #10b981;
}
.dark {
  color-scheme: dark;
}
input, textarea {
  caret-color: #10b981;
}$snip$
),
(
  'css-color-mix-tokens',
  'Динамические оттенки через color-mix()',
  'css',
  'ui',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'Нативное смешивание цветов в пространстве oklch/srgb',
  $sum$Вычисляет цвет ховера, прозрачного фона и границы автоматически от одного базового токена --accent через функцию color-mix().$sum$,
  ARRAY['color-mix(in srgb, ...)', '--accent', 'dynamic hover tint'],
  $snip$.badge-dynamic {
  --accent: #10b981;
  color: var(--accent);
  background: color-mix(in srgb, var(--accent) 14%, transparent);
  border: 1px solid color-mix(in srgb, var(--accent) 35%, transparent);
}$snip$
),
(
  'css-gpu-compositing',
  'Оптимизация 60 FPS: композитные свойства и contain',
  'css',
  'ui',
  'hard',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  'Почему нельзя анимировать width/top + contain: layout',
  $sum$Анимирует только GPU-композитные свойства (transform и opacity) и изолирует пересчёт макета внутри блока печати через contain: layout style.$sum$,
  ARRAY['contain: layout style', 'transform: scaleX()', 'opacity transition'],
  $snip$.progress-fill {
  transform-origin: left center;
  transition: transform 150ms cubic-bezier(0.2, 0.8, 0.2, 1);
  will-change: transform;
}

.typing-arena-box {
  contain: layout style;
}$snip$
),
(
  'css-view-transitions',
  'Плавные переходы View Transitions API',
  'css',
  'ui',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'view-transition-name и ::view-transition-old/new',
  $sum$Настраивает плавное перетекание активного индикатора вкладки и смену темы с помощью нативных псевдоэлементов View Transitions API.$sum$,
  ARRAY['view-transition-name', '::view-transition-old()', '::view-transition-new()'],
  $snip$.active-tab-pill {
  view-transition-name: nav-pill;
}

::view-transition-old(nav-pill),
::view-transition-new(nav-pill) {
  animation-duration: 220ms;
  animation-timing-function: cubic-bezier(0.22, 1, 0.36, 1);
}$snip$
),
(
  'css-clip-path-skeleton',
  'Фигурные вырезы через clip-path и SVG Mask',
  'css',
  'ui',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'clip-path: polygon() и линейные затухания mask-image',
  $sum$Добавляет мягкое затухание нижнего и верхнего края прокручиваемого списка с помощью mask-image без лишних градиентных div-ов.$sum$,
  ARRAY['mask-image: linear-gradient(...)', 'clip-path', 'scroll fade'],
  $snip$.scroll-fade {
  mask-image: linear-gradient(
    to bottom,
    transparent 0%,
    black 8%,
    black 92%,
    transparent 100%
  );
}$snip$
),
(
  'css-print-stylesheet',
  'Стилизация для печати и PDF (@media print)',
  'css',
  'ui',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  '@media print + break-inside: avoid',
  $sum$Скрывает навигацию и кнопки управления при сохранении отчёта рекордов в PDF и запрещает разрывать карточки статистики между страницами.$sum$,
  ARRAY['@media print', 'break-inside: avoid', 'display: none !important'],
  $snip$@media print {
  header, footer, .toolbar-actions {
    display: none !important;
  }
  body {
    background: #ffffff !important;
    color: #000000 !important;
  }
  .stat-card, tr {
    break-inside: avoid;
  }
}$snip$
),
(
  'css-complete-design-system',
  'Полная мини-система кнопок и фокуса (Light + Dark)',
  'css',
  'ui',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'Production CSS Architecture с переменными и состояниями',
  $sum$Объединяет дизайн-токены, hover/active/disabled состояния и контрастную рамку :focus-visible в единую адаптивную кнопку для обеих тем.$sum$,
  ARRAY[':where(.btn)', ':disabled', ':focus-visible', 'var(--btn-bg)'],
  $snip$:where(.btn) {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
  border-radius: 0.75rem;
  padding: 0.5rem 1rem;
  font-size: 0.75rem;
  font-weight: 600;
  cursor: pointer;
  transition: background-color 150ms ease, transform 120ms ease, box-shadow 150ms ease;
}

.btn-primary {
  background: var(--accent, #10b981);
  color: #07090e;
}

.btn-primary:hover:not(:disabled) {
  filter: brightness(1.08);
  transform: translateY(-1px);
}

.btn-primary:focus-visible {
  outline: 2px solid #10b981;
  outline-offset: 2px;
}

.btn-primary:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}$snip$
),
(
  'pg-domain-enum-types',
  'Пользовательские типы CREATE DOMAIN и ENUM',
  'sql',
  'db',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'Строгая типизация схемы на уровне PostgreSQL',
  $sum$Создаёт перечисляемый тип game_mode_type и домен accuracy_pct (0..100), переиспользуя правила проверки сразу в нескольких таблицах.$sum$,
  ARRAY['CREATE TYPE ... AS ENUM', 'CREATE DOMAIN', 'CHECK (VALUE BETWEEN 0 AND 100)'],
  $snip$CREATE TYPE game_mode_type AS ENUM ('standard', 'blind', 'sudden_death');

CREATE DOMAIN accuracy_pct AS NUMERIC(5,2)
  CHECK (VALUE >= 0 AND VALUE <= 100);$snip$
),
(
  'pg-mvcc-xmin-vacuum',
  'Как работает MVCC: xmin, xmax и Vacuum-аудит',
  'sql',
  'db',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'Версионность строк MVCC и мониторинг dead tuples',
  $sum$Запрос к pg_stat_user_tables показывает живые и "мертвые" (обновлённые) кортежи, помогая вовремя отследить bloat и работу Autovacuum.$sum$,
  ARRAY['pg_stat_user_tables', 'n_live_tup / n_dead_tup', 'last_autovacuum'],
  $snip$SELECT relname,
       n_live_tup,
       n_dead_tup,
       last_autovacuum,
       pg_size_pretty(pg_total_relation_size(relid)) AS total_size
FROM pg_stat_user_tables
ORDER BY n_dead_tup DESC;$snip$
),
(
  'pg-skip-locked-queue',
  'Надёжная очередь задач на FOR UPDATE SKIP LOCKED',
  'sql',
  'db',
  'hard',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Конкурентные воркеры на чистом PostgreSQL без Redis',
  $sum$Атомарно забирает следующую свободную задачу из таблицы jobs, пропуская уже заблокированные другими воркерами строки с помощью SKIP LOCKED.$sum$,
  ARRAY['FOR UPDATE SKIP LOCKED', 'WITH next_job AS (...)', 'UPDATE ... RETURNING'],
  $snip$WITH next_job AS (
  SELECT id
  FROM background_jobs
  WHERE status = 'pending' AND run_at <= NOW()
  ORDER BY run_at ASC
  FOR UPDATE SKIP LOCKED
  LIMIT 1
)
UPDATE background_jobs j
SET status = 'running', started_at = NOW()
FROM next_job
WHERE j.id = next_job.id
RETURNING j.id, j.payload;$snip$
),
(
  'pg-isolation-serializable',
  'Уровни изоляции: REPEATABLE READ и SERIALIZABLE',
  'sql',
  'db',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Защита от write skew и фантомного чтения',
  $sum$Открывает транзакцию с уровнем изоляции SERIALIZABLE, при котором PostgreSQL гарантирует эквивалентность последовательному выполнению.$sum$,
  ARRAY['BEGIN ISOLATION LEVEL SERIALIZABLE', 'write skew guard', 'COMMIT'],
  $snip$BEGIN ISOLATION LEVEL SERIALIZABLE;

SELECT COUNT(*) FROM leaderboard_seasons WHERE active = true;
UPDATE leaderboard_seasons SET active = false WHERE id = $1;

COMMIT;$snip$
),
(
  'pg-plpgsql-trigger-audit',
  'Триггер PL/pgSQL автоматического аудита updated_at',
  'sql',
  'db',
  'hard',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'CREATE FUNCTION RETURNS TRIGGER + BEFORE UPDATE',
  $sum$Автоматически обновляет колонку updated_at на сервере БД при любом UPDATE, даже если запрос пришёл в обход бэкенда.$sum$,
  ARRAY['LANGUAGE plpgsql', 'RETURNS TRIGGER', 'NEW.updated_at := NOW()', 'EXECUTE FUNCTION'],
  $snip$CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at := NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_runs_updated_at
  BEFORE UPDATE ON typing_runs
  FOR EACH ROW
  EXECUTE FUNCTION set_updated_at();$snip$
),
(
  'pg-materialized-view',
  'Materialized View + REFRESH CONCURRENTLY',
  'sql',
  'db',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'Кэширование тяжёлой аналитики внутри PostgreSQL',
  $sum$Сохраняет результат сложной агрегации на диск как материализованное представление и обновляет его без блокировки чтений через CONCURRENTLY.$sum$,
  ARRAY['CREATE MATERIALIZED VIEW', 'CREATE UNIQUE INDEX', 'REFRESH MATERIALIZED VIEW CONCURRENTLY'],
  $snip$CREATE MATERIALIZED VIEW IF NOT EXISTS mv_language_summary AS
SELECT language,
       COUNT(*) AS players,
       ROUND(AVG(wpm), 2) AS avg_wpm,
       MAX(wpm) AS top_wpm
FROM typing_runs
GROUP BY language;

CREATE UNIQUE INDEX IF NOT EXISTS idx_mv_lang_uniq ON mv_language_summary (language);
REFRESH MATERIALIZED VIEW CONCURRENTLY mv_language_summary;$snip$
),
(
  'pg-window-moving-avg',
  'Скользящее среднее (Window Frame ROWS BETWEEN)',
  'sql',
  'db',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'Рамки оконных функций (ROWS BETWEEN 4 PRECEDING AND CURRENT ROW)',
  $sum$Вычисляет сглаженный тренд скорости игрока по последним 5 дням с помощью явной рамки ROWS BETWEEN.$sum$,
  ARRAY['ROWS BETWEEN 4 PRECEDING AND CURRENT ROW', 'AVG() OVER', 'ORDER BY day'],
  $snip$SELECT day,
       avg_wpm,
       ROUND(
         AVG(avg_wpm) OVER (ORDER BY day ROWS BETWEEN 4 PRECEDING AND CURRENT ROW),
         2
       ) AS moving_avg_5d
FROM daily_user_metrics
WHERE user_id = $1
ORDER BY day ASC;$snip$
),
(
  'pg-recursive-tree',
  'Рекурсивный CTE (иерархия модулей и подтем)',
  'sql',
  'db',
  'hard',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'WITH RECURSIVE для обхода деревьев в SQL',
  $sum$Разворачивает произвольно вложенное дерево категорий и подтем с вычислением глубины level и пути path.$sum$,
  ARRAY['WITH RECURSIVE', 'UNION ALL', 'depth + 1', 'path || " -> "'],
  $snip$WITH RECURSIVE topic_tree AS (
  SELECT id, parent_id, title, 0 AS depth, title::text AS full_path
  FROM curriculum_nodes
  WHERE parent_id IS NULL
  UNION ALL
  SELECT c.id, c.parent_id, c.title, t.depth + 1, t.full_path || ' -> ' || c.title
  FROM curriculum_nodes c
  JOIN topic_tree t ON t.id = c.parent_id
)
SELECT depth, full_path FROM topic_tree ORDER BY full_path;$snip$
),
(
  'pg-rls-multi-tenant',
  'Row-Level Security (RLS) изоляция строк',
  'sql',
  'db',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'Политики безопасности на уровне строк в PostgreSQL',
  $sum$Запрещает пользователю читать или менять чужие приватные заметки даже при случайной ошибке в WHERE на бэкенде — проверку берёт на себя ядро PostgreSQL.$sum$,
  ARRAY['ENABLE ROW LEVEL SECURITY', 'CREATE POLICY', 'current_setting("app.user_id")'],
  $snip$ALTER TABLE user_notes ENABLE ROW LEVEL SECURITY;

CREATE POLICY notes_owner_policy ON user_notes
  USING (user_id = current_setting('app.current_user_id', true)::uuid)
  WITH CHECK (user_id = current_setting('app.current_user_id', true)::uuid);$snip$
),
(
  'pg-exclusion-constraint',
  'Exclusion Constraint: защита от пересечения слотов',
  'sql',
  'db',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'GiST + tsrange + EXCLUDE USING gist',
  $sum$Гарантирует на уровне движка PostgreSQL, что два турнира или бронирования для одного языка не пересекутся по интервалу времени tsrange.$sum$,
  ARRAY['btree_gist', 'EXCLUDE USING gist', 'tstzrange', '&& overlap'],
  $snip$CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE IF NOT EXISTS tournament_slots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  language VARCHAR(24) NOT NULL,
  period TSTZRANGE NOT NULL,
  EXCLUDE USING gist (language WITH =, period WITH &&)
);$snip$
),
(
  'pg-listen-notify',
  'События реального времени LISTEN / NOTIFY',
  'sql',
  'db',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'Встроенный Pub/Sub внутри PostgreSQL',
  $sum$Отправляет лёгкое уведомление pg_notify при обновлении рекорда, чтобы подключённые серверы Node.js обновили живой рейтинг без опроса БД.$sum$,
  ARRAY['LISTEN channel', 'pg_notify()', 'json_build_object()::text'],
  $snip$SELECT pg_notify(
  'leaderboard_updates',
  json_build_object('language', 'python', 'username', 'akira', 'wpm', 118)::text
);$snip$
),
(
  'pg-jsonb-path-query',
  'Сложные запросы JSONB (@> и jsonb_path_query)',
  'sql',
  'db',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  'SQL/JSON Path язык в PostgreSQL 12+',
  $sum$Ищет документы с помощью индексного оператора включения @> и извлекает элементы вложенных JSONB-массивов функцией jsonb_path_query_array.$sum$,
  ARRAY['meta @> ''{"ssl": true}''', 'jsonb_path_query_array', '->> text extract'],
  $snip$SELECT id,
       meta->>'client' AS client_name,
       jsonb_path_query_array(meta, '$.events[*] ? (@.wpm > 100)') AS fast_events
FROM telemetry_sessions
WHERE meta @> '{"verified": true}'::jsonb;$snip$
),
(
  'pg-merge-sql-standard',
  'Синхронизация таблиц через MERGE (PostgreSQL 15+)',
  'sql',
  'db',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'MERGE INTO ... WHEN MATCHED / NOT MATCHED',
  $sum$Стандартизированная команда MERGE за один проход обновляет существующие сниппеты, добавляет новые и удаляет архивные.$sum$,
  ARRAY['MERGE INTO', 'WHEN MATCHED AND ... THEN UPDATE', 'WHEN NOT MATCHED THEN INSERT'],
  $snip$MERGE INTO typing_runs AS target
USING (SELECT $1::uuid AS user_id, $2::varchar AS language, $3::numeric AS wpm) AS src
ON target.user_id = src.user_id AND target.language = src.language
WHEN MATCHED AND src.wpm > target.wpm THEN
  UPDATE SET wpm = src.wpm, created_at = NOW()
WHEN NOT MATCHED THEN
  INSERT (user_id, language, wpm, raw_wpm, accuracy, duration_ms, chars_correct, chars_incorrect)
  VALUES (src.user_id, src.language, src.wpm, src.wpm, 100, 15000, 100, 0);$snip$
),
(
  'pg-pg-stat-statements',
  'Аудит медленных запросов (pg_stat_statements)',
  'sql',
  'db',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'Поиск самых тяжёлых SQL-запросов в продакшене',
  $sum$Находит топ-10 запросов по суммарному и среднему времени выполнения (mean_exec_time), а также доле попаданий в shared_buffers кэш.$sum$,
  ARRAY['pg_stat_statements', 'mean_exec_time', 'shared_blks_hit'],
  $snip$SELECT calls,
       ROUND(mean_exec_time::numeric, 2) AS mean_ms,
       ROUND(total_exec_time::numeric, 2) AS total_ms,
       LEFT(query, 90) AS sql_preview
FROM pg_stat_statements
ORDER BY total_exec_time DESC
LIMIT 10;$snip$
),
(
  'pg-unlogged-copy-bulk',
  'Быстрая загрузка и UNLOGGED-таблицы',
  'sql',
  'db',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'Отключение WAL для временного кэша в PostgreSQL',
  $sum$Создаёт UNLOGGED-таблицу (пишет в память без WAL-журнала в разы быстрее, очищается при сбое) — отличный вариант для временных сессий или staging-загрузки.$sum$,
  ARRAY['CREATE UNLOGGED TABLE', 'TRUNCATE ... RESTART IDENTITY', 'fast staging'],
  $snip$CREATE UNLOGGED TABLE IF NOT EXISTS staging_imports (
  slug VARCHAR(64) PRIMARY KEY,
  language VARCHAR(24) NOT NULL,
  payload JSONB NOT NULL,
  loaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

TRUNCATE TABLE staging_imports;$snip$
),
(
  'pg-production-health-audit',
  'Диагностика блокировок и длинных транзакций',
  'sql',
  'db',
  'expert',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'pg_stat_activity + pg_blocking_pids()',
  $sum$Выявляет зависшие запросы, транзакции в состоянии "idle in transaction" (которые держат блокировки и мешают VACUUM) и строит граф блокирующих PID.$sum$,
  ARRAY['pg_stat_activity', 'pg_blocking_pids(pid)', 'idle in transaction', 'state_change'],
  $snip$SELECT pid,
       usename,
       state,
       NOW() - xact_start AS tx_duration,
       pg_blocking_pids(pid) AS blocked_by,
       LEFT(query, 100) AS current_query
FROM pg_stat_activity
WHERE state <> 'idle'
  AND pid <> pg_backend_pid()
ORDER BY xact_start ASC NULLS LAST;$snip$
),
(
  'mysql-charset-collation',
  'Кодировка utf8mb4 и Collation (unicode_ci vs bin)',
  'mysql',
  'db',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'Хранение эмодзи, казахских/русских букв и регистр',
  $sum$Показывает правильную настройку utf8mb4_0900_ai_ci в MySQL 8 для корректной сортировки кириллицы, казахского алфавита и 4-байтового UTF-8.$sum$,
  ARRAY['CHARACTER SET utf8mb4', 'utf8mb4_0900_ai_ci', 'case-insensitive compare'],
  $snip$CREATE TABLE IF NOT EXISTS tracks_i18n (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(24) NOT NULL UNIQUE,
  title VARCHAR(120) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;$snip$
),
(
  'mysql-foreign-keys-actions',
  'Каскады внешних ключей ON DELETE CASCADE / SET NULL',
  'mysql',
  'db',
  'easy',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'Ссылочная целостность InnoDB',
  $sum$Настраивает автоматическое удаление рекордов при удалении пользователя (CASCADE) и сохранение статистики без привязки к удалённому уроку (SET NULL).$sum$,
  ARRAY['FOREIGN KEY', 'ON DELETE CASCADE', 'ON DELETE SET NULL'],
  $snip$ALTER TABLE typing_runs
  ADD CONSTRAINT fk_runs_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  ADD CONSTRAINT fk_runs_snippet FOREIGN KEY (snippet_id) REFERENCES snippets(id) ON DELETE SET NULL;$snip$
),
(
  'mysql-skip-locked-nowait',
  'Очередь задач на FOR UPDATE SKIP LOCKED (MySQL 8)',
  'mysql',
  'db',
  'hard',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Конкурентная выборка воркерами в InnoDB',
  $sum$Блокирует и забирает первую свободную задачу без ожидания чужих транзакций (SKIP LOCKED), превращая таблицу MySQL в надёжную очередь.$sum$,
  ARRAY['FOR UPDATE SKIP LOCKED', 'FOR UPDATE NOWAIT', 'START TRANSACTION'],
  $snip$START TRANSACTION;

SELECT id, payload
FROM email_queue
WHERE status = 'queued'
ORDER BY created_at ASC
LIMIT 1
FOR UPDATE SKIP LOCKED;

UPDATE email_queue SET status = 'processing' WHERE id = @job_id;
COMMIT;$snip$
),
(
  'mysql-gap-locks-isolation',
  'REPEATABLE READ, Gap Locks и READ COMMITTED',
  'mysql',
  'db',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Как InnoDB предотвращает фантомы (Next-Key Locks)',
  $sum$Переключает уровень изоляции сессии на READ COMMITTED (чтобы отключить лишние gap-блокировки при массовых вставках) или проверяет текущий уровень.$sum$,
  ARRAY['SET TRANSACTION ISOLATION LEVEL', 'READ COMMITTED', '@@transaction_isolation'],
  $snip$SELECT @@transaction_isolation;

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT user_id, wpm FROM typing_runs WHERE language = 'mysql' ORDER BY wpm DESC LIMIT 10;
COMMIT;$snip$
),
(
  'mysql-trigger-audit',
  'Триггер аудита BEFORE UPDATE (OLD vs NEW)',
  'mysql',
  'db',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'Логирование побитых рекордов в InnoDB Trigger',
  $sum$Сравнивает старую (OLD.wpm) и новую (NEW.wpm) скорость прямо при обновлении строки и автоматически пишет событие в историю улучшений.$sum$,
  ARRAY['CREATE TRIGGER ... AFTER UPDATE', 'OLD.wpm', 'NEW.wpm', 'FOR EACH ROW'],
  $snip$CREATE TRIGGER trg_record_improved
AFTER UPDATE ON typing_runs
FOR EACH ROW
BEGIN
  IF NEW.wpm > OLD.wpm THEN
    INSERT INTO record_history (user_id, language, old_wpm, new_wpm)
    VALUES (NEW.user_id, NEW.language, OLD.wpm, NEW.wpm);
  END IF;
END;$snip$
),
(
  'mysql-json-table',
  'Разворот JSON-массива в строки (JSON_TABLE)',
  'mysql',
  'db',
  'hard',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'Реляционное представление JSON в MySQL 8',
  $sum$Превращает вложенный JSON-массив тегов внутри строки в виртуальную таблицу с помощью JSON_TABLE(), позволяя делать GROUP BY по каждому тегу.$sum$,
  ARRAY['JSON_TABLE()', 'COLUMNS(... PATH)', 'NESTED PATH "$[*]"'],
  $snip$SELECT jt.tag, COUNT(*) AS usage_count
FROM snippets s,
     JSON_TABLE(s.tags_json, '$[*]' COLUMNS (
       tag VARCHAR(48) PATH '$'
     )) AS jt
GROUP BY jt.tag
ORDER BY usage_count DESC;$snip$
),
(
  'mysql-invisible-index',
  'Безопасный тест удаления индекса (INVISIBLE)',
  'mysql',
  'db',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'ALTER INDEX ... INVISIBLE перед DROP INDEX',
  $sum$Скрывает индекс от оптимизатора без его физического удаления: если запросы не замедлились, индекс можно удалить; если замедлились — мгновенно вернуть VISIBLE.$sum$,
  ARRAY['ALTER TABLE ... ALTER INDEX', 'INVISIBLE / VISIBLE', 'zero-risk index drop'],
  $snip$ALTER TABLE typing_runs
  ALTER INDEX idx_legacy_lookup INVISIBLE;

-- Если за неделю метрики не ухудшились:
ALTER TABLE typing_runs
  DROP INDEX idx_legacy_lookup;$snip$
),
(
  'mysql-check-constraints',
  'Проверка доменов через CHECK (MySQL 8.0.16+)',
  'mysql',
  'db',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'Ограничения целостности в самом движке MySQL',
  $sum$Добавляет именованные ограничения CHECK для скорости WPM (0..320) и точности (0..100), которые в старых версиях MySQL 5.7 игнорировались.$sum$,
  ARRAY['CONSTRAINT chk_wpm_range CHECK', 'BETWEEN 0 AND 100', 'MySQL 8.0.16+'],
  $snip$ALTER TABLE typing_runs
  ADD CONSTRAINT chk_wpm_range CHECK (wpm >= 0 AND wpm <= 320),
  ADD CONSTRAINT chk_acc_range CHECK (accuracy BETWEEN 0 AND 100);$snip$
),
(
  'mysql-window-running-total',
  'Накопительный итог SUM() OVER в MySQL 8',
  'mysql',
  'db',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'Running Total по дням без самосоединений',
  $sum$Вычисляет накопительное количество новых регистраций по дням с помощью SUM(daily_users) OVER (ORDER BY day).$sum$,
  ARRAY['SUM() OVER (ORDER BY day)', 'ROWS UNBOUNDED PRECEDING', 'running total'],
  $snip$WITH daily AS (
  SELECT DATE(created_at) AS day, COUNT(*) AS new_users
  FROM users
  GROUP BY DATE(created_at)
)
SELECT day,
       new_users,
       SUM(new_users) OVER (ORDER BY day ROWS UNBOUNDED PRECEDING) AS cumulative_users
FROM daily
ORDER BY day ASC;$snip$
),
(
  'mysql-stored-function-wpm',
  'Детерминированная Stored Function (DETERMINISTIC)',
  'mysql',
  'db',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'CREATE FUNCTION DETERMINISTIC NO SQL',
  $sum$Создаёт переиспользуемую SQL-функцию расчёта WPM по символам и миллисекундам, помечая её DETERMINISTIC и NO SQL для оптимизатора и бинлога.$sum$,
  ARRAY['CREATE FUNCTION', 'DETERMINISTIC', 'NO SQL', 'RETURNS DECIMAL'],
  $snip$CREATE FUNCTION calc_wpm(chars_ok INT, duration_ms INT)
RETURNS DECIMAL(6,2)
DETERMINISTIC
NO SQL
BEGIN
  DECLARE mins DECIMAL(10,6);
  SET mins = GREATEST(duration_ms, 1000) / 60000.0;
  RETURN ROUND((chars_ok / 5.0) / mins, 2);
END;$snip$
),
(
  'mysql-event-scheduler',
  'Автоочистка по расписанию (MySQL Event Scheduler)',
  'mysql',
  'db',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'CREATE EVENT EVERY 1 DAY',
  $sum$Планирует ежедневную автоматическую очистку просроченных токенов сессий средствами самого сервера MySQL.$sum$,
  ARRAY['CREATE EVENT IF NOT EXISTS', 'ON SCHEDULE EVERY 1 DAY', 'ENABLE'],
  $snip$CREATE EVENT IF NOT EXISTS evt_purge_expired_sessions
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP + INTERVAL 1 HOUR
DO
  DELETE FROM user_sessions
  WHERE expires_at < NOW()
  LIMIT 5000;$snip$
),
(
  'mysql-partition-range',
  'Партиционирование логов по годам (RANGE)',
  'mysql',
  'db',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  'PARTITION BY RANGE (YEAR(created_at))',
  $sum$Разбивает таблицу логов на годовые партиции так, чтобы старый год можно было мгновенно отсоединить через DROP PARTITION без нагрузки на диск.$sum$,
  ARRAY['PARTITION BY RANGE', 'VALUES LESS THAN (2027)', 'PRIMARY KEY (id, created_at)'],
  $snip$CREATE TABLE IF NOT EXISTS api_audit_logs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  action VARCHAR(48) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (YEAR(created_at)) (
  PARTITION p2025 VALUES LESS THAN (2026),
  PARTITION p2026 VALUES LESS THAN (2027),
  PARTITION pmax  VALUES LESS THAN MAXVALUE
);$snip$
),
(
  'mysql-bulk-insert-ignore',
  'Массовый батч INSERT ... ON DUPLICATE KEY',
  'mysql',
  'db',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'Пакетная вставка словарей и сидов',
  $sum$Вставляет десятки уроков одним запросом INSERT VALUES (...), (...), обновляя изменившиеся описания без дублей.$sum$,
  ARRAY['multi-row INSERT', 'AS new_row alias (MySQL 8.0.19+)', 'ON DUPLICATE KEY UPDATE'],
  $snip$INSERT INTO snippets (slug, title, language, difficulty)
VALUES
  ('mysql-batch-1', 'Batch Row 1', 'mysql', 'easy'),
  ('mysql-batch-2', 'Batch Row 2', 'mysql', 'medium')
AS new_row
ON DUPLICATE KEY UPDATE
  title = new_row.title,
  difficulty = new_row.difficulty;$snip$
),
(
  'mysql-perf-schema-slow',
  'Анализ медленных запросов (performance_schema)',
  'mysql',
  'db',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'events_statements_summary_by_digest',
  $sum$Находит самые дорогие шаблоны запросов в MySQL 8 по суммарному времени ожидания и числу сканирований без индекса.$sum$,
  ARRAY['performance_schema', 'SUM_TIMER_WAIT', 'SUM_NO_INDEX_USED'],
  $snip$SELECT DIGEST_TEXT,
       COUNT_STAR AS exec_count,
       ROUND(AVG_TIMER_WAIT / 1e9, 2) AS avg_ms,
       SUM_NO_INDEX_USED AS full_scans
FROM performance_schema.events_statements_summary_by_digest
WHERE SCHEMA_NAME = 'blindcode'
ORDER BY SUM_TIMER_WAIT DESC
LIMIT 10;$snip$
),
(
  'mysql-innodb-lock-monitor',
  'Поиск блокировок транзакций (data_lock_waits)',
  'mysql',
  'db',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'performance_schema.data_lock_waits + innodb_trx',
  $sum$Показывает, какая активная транзакция (blocking_trx_id) задерживает другие потоки, сколько секунд она висит и какой запрос она выполняет.$sum$,
  ARRAY['information_schema.innodb_trx', 'data_lock_waits', 'blocking_trx_id'],
  $snip$SELECT r.trx_id AS waiting_trx,
       b.trx_id AS blocking_trx,
       TIMESTAMPDIFF(SECOND, b.trx_started, NOW()) AS blocking_sec,
       b.trx_query AS blocking_query
FROM performance_schema.data_lock_waits w
JOIN information_schema.innodb_trx b ON b.trx_id = w.BLOCKING_ENGINE_TRANSACTION_ID
JOIN information_schema.innodb_trx r ON r.trx_id = w.REQUESTING_ENGINE_TRANSACTION_ID;$snip$
),
(
  'mysql-explain-analyze-json',
  'Глубокое профилирование EXPLAIN ANALYZE в MySQL 8',
  'mysql',
  'db',
  'expert',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'Реальные тайминги итераторов InnoDB',
  $sum$В отличие от обычного EXPLAIN, EXPLAIN ANALYZE реально выполняет запрос и показывает точное время, стоимость и количество просмотренных строк на каждом узле плана.$sum$,
  ARRAY['EXPLAIN ANALYZE', 'Covering index lookup', 'actual time / rows'],
  $snip$CREATE INDEX idx_runs_covering_mysql
  ON typing_runs (language, wpm DESC, accuracy DESC, user_id);

EXPLAIN ANALYZE
SELECT user_id, wpm, accuracy
FROM typing_runs
WHERE language = 'mysql'
  AND wpm >= 70
ORDER BY wpm DESC, accuracy DESC
LIMIT 25;$snip$
),
(
  'mongo-esr-compound-index',
  'Правило индексов ESR (Equality, Sort, Range)',
  'mongodb',
  'db',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'Оптимальный порядок полей составного индекса MongoDB',
  $sum$Строит индекс по правилу ESR: сначала точное равенство (language: 1), затем сортировка (wpm: -1) и в конце диапазон (createdAt: -1).$sum$,
  ARRAY['ESR rule', 'Equality -> Sort -> Range', 'explain("executionStats")'],
  $snip$await db.collection("typingRuns").createIndex(
  { language: 1, wpm: -1, createdAt: -1 },
  { name: "idx_esr_board" }
);

const plan = await db.collection("typingRuns")
  .find({ language: "mongodb", createdAt: { $gte: weekAgo } })
  .sort({ wpm: -1 })
  .limit(25)
  .explain("executionStats");$snip$
),
(
  'mongo-covered-query',
  'Покрытый запрос Covered Query (totalDocsExamined: 0)',
  'mongodb',
  'db',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'Чтение целиком из индекса без обращения к документам',
  $sum$Исключает _id: 0 из проекции и запрашивает только поля из индекса — движок WiredTiger отдаёт ответ из RAM, не читая сами документы с диска.$sum$,
  ARRAY['projection { _id: 0 }', 'totalDocsExamined: 0', 'IXSCAN only'],
  $snip$const fastRows = await db.collection("typingRuns")
  .find(
    { language: "mongodb", wpm: { $gte: 80 } },
    { projection: { _id: 0, language: 1, wpm: 1 } }
  )
  .sort({ wpm: -1 })
  .toArray();$snip$
),
(
  'mongo-expr-field-compare',
  'Сравнение полей одного документа через $expr',
  'mongodb',
  'db',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Оператор $expr в find()',
  $sum$Находит забеги, где чистый WPM составляет более 95% от rawWpm, сравнивая два поля одного и того же документа.$sum$,
  ARRAY['$expr', '$gte', '$multiply'],
  $snip$const cleanRuns = await db.collection("typingRuns").find({
  $expr: {
    $gte: ["$wpm", { $multiply: ["$rawWpm", 0.95] }]
  }
}).toArray();$snip$
),
(
  'mongo-array-filters-update',
  'Точечное обновление массива через arrayFilters',
  'mongodb',
  'db',
  'hard',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  '$[elem] позиционный оператор с фильтром',
  $sum$Обновляет рекорд только для конкретного языка внутри вложенного массива records документа игрока, не перезаписывая остальные элементы массива.$sum$,
  ARRAY['records.$[elem].wpm', 'arrayFilters', '$set'],
  $snip$await db.collection("playerProfiles").updateOne(
  { userId },
  { $set: { "records.$[elem].wpm": 115, "records.$[elem].updatedAt": new Date() } },
  { arrayFilters: [{ "elem.language": "mongodb", "elem.wpm": { $lt: 115 } }] }
);$snip$
),
(
  'mongo-addtoset-pull',
  'Идемпотентные массивы: $addToSet и $pull',
  'mongodb',
  'db',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'Множества без дубликатов внутри документа',
  $sum$Добавляет пройденный slug урока в массив completedSlugs через $addToSet (не создавая дублей) или удаляет его через $pull.$sum$,
  ARRAY['$addToSet', '$pull', 'idempotent array update'],
  $snip$await db.collection("users").updateOne(
  { _id: userId },
  { $addToSet: { completedSlugs: "mongo-esr-compound-index" } }
);$snip$
),
(
  'mongo-optimistic-versioning',
  'Оптимистичная блокировка (version + 1)',
  'mongodb',
  'db',
  'medium',
  'medium',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'CAS (Compare-And-Swap) без распределённых транзакций',
  $sum$Проверяет текущую версию документа в фильтре updateOne и атомарно увеличивает version на 1 — если modifiedCount === 0, значит кто-то уже обновил документ.$sum$,
  ARRAY['filter { _id, version }', '$inc: { version: 1 }', 'modifiedCount === 0'],
  $snip$const res = await db.collection("users").updateOne(
  { _id: userId, version: expectedVersion },
  {
    $set: { bestWpm: newBest },
    $inc: { version: 1 }
  }
);
if (res.modifiedCount === 0) throw new Error("Concurrent modification conflict");$snip$
),
(
  'mongo-wildcard-index',
  'Wildcard-индекс ($**) для динамических метаданных',
  'mongodb',
  'db',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'Индексация произвольных ключей внутри meta.*',
  $sum$Создаёт wildcard-индекс на поддокумент meta.$**, ускоряя фильтрацию по любым динамическим пользовательским тегам.$sum$,
  ARRAY['"meta.$**": 1', 'wildcardProjection', 'createIndex'],
  $snip$await db.collection("telemetry").createIndex(
  { "meta.$**": 1 },
  { name: "idx_meta_wildcard" }
);$snip$
),
(
  'mongo-bson-types-decimal',
  'Точные BSON-типы: ObjectId и Decimal128',
  'mongodb',
  'db',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'Почему нельзя хранить деньги/точные метрики в IEEE-754 float',
  $sum$Использует BSON Decimal128 для точного хранения десятичных долей без погрешности двоичной плавающей запятой 0.1 + 0.2.$sum$,
  ARRAY['Decimal128.fromString()', 'new ObjectId()', 'exact precision'],
  $snip$import { Decimal128, ObjectId } from "mongodb";

const doc = {
  _id: new ObjectId(),
  wpm: Decimal128.fromString("108.45"),
  accuracy: Decimal128.fromString("99.12"),
};$snip$
),
(
  'mongo-graph-lookup',
  'Рекурсивный обход дерева через $graphLookup',
  'mongodb',
  'db',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'Аналог WITH RECURSIVE в MongoDB Aggregation',
  $sum$Рекурсивно собирает все зависимые уроки или категории от корневого узла до глубины 5 без множественных запросов с клиента.$sum$,
  ARRAY['$graphLookup', 'startWith', 'connectFromField / connectToField', 'maxDepth'],
  $snip$const tree = await db.collection("curriculum").aggregate([
  { $match: { slug: "root-code" } },
  {
    $graphLookup: {
      from: "curriculum",
      startWith: "$_id",
      connectFromField: "_id",
      connectToField: "parentId",
      as: "descendants",
      maxDepth: 5,
      depthField: "level"
    }
  }
]).toArray();$snip$
),
(
  'mongo-merge-materialized',
  'Материализация витрины статистики ($merge)',
  'mongodb',
  'db',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  '$merge в целевую коллекцию отчётов',
  $sum$Агрегирует лучшие скорости по каждому языку и инкрементально сливает результат в коллекцию dailyStats с помощью стадии $merge.$sum$,
  ARRAY['$group', '$merge: { into, on, whenMatched }', 'materialized view'],
  $snip$await db.collection("typingRuns").aggregate([
  { $group: { _id: "$language", peakWpm: { $max: "$wpm" }, players: { $sum: 1 } } },
  {
    $merge: {
      into: "languageSummary",
      on: "_id",
      whenMatched: "replace",
      whenNotMatched: "insert"
    }
  }
]).toArray();$snip$
),
(
  'mongo-timeseries-collection',
  'Временные ряды (Time Series Collection)',
  'mongodb',
  'db',
  'hard',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'timeseries + expireAfterSeconds для телеметрии',
  $sum$Создаёт сжатую Time Series коллекцию для хранения посекундного WPM-графика с автоматическим удалением старых данных через 30 дней.$sum$,
  ARRAY['timeseries: { timeField, metaField }', 'granularity: "seconds"', 'expireAfterSeconds'],
  $snip$await db.createCollection("wpmTelemetry", {
  timeseries: {
    timeField: "ts",
    metaField: "meta",
    granularity: "seconds"
  },
  expireAfterSeconds: 2592000
});$snip$
),
(
  'mongo-write-read-concern',
  'Гарантии записи и чтения (WriteConcern / ReadConcern)',
  'mongodb',
  'db',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  'w: "majority" + j: true против потери данных при фейловере',
  $sum$Требует подтверждения записи большинством узлов Replica Set и сброса в журнал (j: true) перед возвратом ответа 201 пользователю.$sum$,
  ARRAY['writeConcern: { w: "majority", j: true }', 'readConcern: { level: "majority" }'],
  $snip$await db.collection("typingRuns").insertOne(
  { userId, language: "mongodb", wpm: 102, createdAt: new Date() },
  { writeConcern: { w: "majority", j: true, wtimeoutMS: 3000 } }
);$snip$
),
(
  'mongo-unwind-preserve-empty',
  'Безопасный $unwind без потери пустых документов',
  'mongodb',
  'db',
  'medium',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'preserveNullAndEmptyArrays: true (аналог LEFT JOIN)',
  $sum$Разворачивает массив достижений игрока, но сохраняет пользователей без достижений, как LEFT JOIN в SQL.$sum$,
  ARRAY['$unwind', 'preserveNullAndEmptyArrays: true', '$ifNull'],
  $snip$const report = await db.collection("users").aggregate([
  { $lookup: { from: "typingRuns", localField: "_id", foreignField: "userId", as: "runs" } },
  { $unwind: { path: "$runs", preserveNullAndEmptyArrays: true } },
  { $project: { username: 1, wpm: { $ifNull: ["$runs.wpm", 0] } } }
]).toArray();$snip$
),
(
  'mongo-collation-case-insensitive',
  'Регистронезависимый уникальный индекс (Collation)',
  'mongodb',
  'db',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'collation: { locale: "en", strength: 2 }',
  $sum$Запрещает регистрацию "Akira" и "akira" как разных аккаунтов на уровне самого индекса MongoDB без приведения к lowercase в каждой строке.$sum$,
  ARRAY['collation', 'strength: 2', 'unique: true'],
  $snip$await db.collection("users").createIndex(
  { username: 1 },
  {
    unique: true,
    name: "uniq_username_ci",
    collation: { locale: "en", strength: 2 }
  }
);$snip$
),
(
  'mongo-capped-tail-logs',
  'Кольцевой буфер логов (Capped Collection)',
  'mongodb',
  'db',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'capped: true + фиксированный размер на диске',
  $sum$Создаёт коллекцию фиксированного объёма 10 МБ, которая автоматически перезаписывает самые старые логи новыми без ручного DELETE.$sum$,
  ARRAY['capped: true', 'size: 10485760', 'max: 5000'],
  $snip$await db.createCollection("liveEvents", {
  capped: true,
  size: 10 * 1024 * 1024,
  max: 5000
});$snip$
),
(
  'mongo-atlas-health-pool',
  'Настройка MongoClient Pool + Graceful Close',
  'mongodb',
  'db',
  'expert',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'Production MongoClient (TLS, maxPoolSize, ping)',
  $sum$Конфигурирует пул подключений MongoClient с таймаутами выбора сервера, TLS-валидацией, health-проверкой admin().ping() и закрытием по SIGTERM.$sum$,
  ARRAY['new MongoClient()', 'maxPoolSize', 'serverSelectionTimeoutMS', 'admin().ping()'],
  $snip$import { MongoClient } from "mongodb";

export async function connectMongo(uri: string) {
  const client = new MongoClient(uri, {
    maxPoolSize: 20,
    minPoolSize: 2,
    serverSelectionTimeoutMS: 5000,
    socketTimeoutMS: 15000,
    retryWrites: true,
    w: "majority",
  });

  await client.connect();
  await client.db("admin").command({ ping: 1 });
  return client;
}$snip$
),
(
  'redis-object-encoding',
  'Внутреннее кодирование (int / embstr / listpack)',
  'redis',
  'db',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  21,
  'OBJECT ENCODING и MEMORY USAGE',
  $sum$Показывает, как Redis автоматически выбирает компактные структуры в RAM (int для чисел, embstr до 44 байт, listpack для маленьких хэшей) и сколько байт занимает ключ.$sum$,
  ARRAY['OBJECT ENCODING', 'MEMORY USAGE', 'embstr vs raw'],
  $snip$SET counter:runs 42
OBJECT ENCODING counter:runs
SET short:label "blindcode"
OBJECT ENCODING short:label
MEMORY USAGE short:label$snip$
),
(
  'redis-bitmap-dau',
  'Трекинг DAU за копейки памяти (Bitmaps)',
  'redis',
  'db',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  22,
  'SETBIT, GETBIT, BITCOUNT и BITOP AND',
  $sum$Хранит активность 1 миллиона пользователей за день в 125 килобайтах памяти (1 бит на ID) и находит удержанных игроков за 2 дня через побитовое AND.$sum$,
  ARRAY['SETBIT key offset 1', 'BITCOUNT', 'BITOP AND'],
  $snip$SETBIT active:2026-12-01 42 1
SETBIT active:2026-12-02 42 1
BITCOUNT active:2026-12-01
BITOP AND active:retained active:2026-12-01 active:2026-12-02$snip$
),
(
  'redis-geospatial-search',
  'Геопоиск по координатам (GEOADD / GEOSEARCH)',
  'redis',
  'db',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  23,
  'Geohash внутри Sorted Set',
  $sum$Сохраняет координаты серверов/игроков через GEOADD и находит ближайших участников в радиусе 500 км командой GEOSEARCH.$sum$,
  ARRAY['GEOADD', 'GEOSEARCH ... BYRADIUS', 'WITHDIST', 'ASC'],
  $snip$GEOADD nodes:geo 76.8897 43.2389 "almaty" 71.4491 51.1694 "astana"
GEOSEARCH nodes:geo FROMLONLAT 76.9 43.25 BYRADIUS 1200 km ASC WITHDIST$snip$
),
(
  'redis-ring-buffer-list',
  'Кольцевой буфер последних событий (LPUSH + LTRIM)',
  'redis',
  'db',
  'easy',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  24,
  'Лента последних 50 рекордов в O(1)',
  $sum$Добавляет новый мировой рекорд в начало списка и обрезает хвост через LTRIM 0 49, удерживая размер ленты строго в 50 элементов.$sum$,
  ARRAY['LPUSH', 'LTRIM key 0 49', 'LRANGE key 0 9'],
  $snip$MULTI
LPUSH feed:recent '{"user":"akira","lang":"rust","wpm":112}'
LTRIM feed:recent 0 49
EXEC
LRANGE feed:recent 0 9$snip$
),
(
  'redis-zlex-autocomplete',
  'Автодополнение по префиксу (ZRANGEBYLEX)',
  'redis',
  'db',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  25,
  'Лексикографический поиск в Sorted Set (score = 0)',
  $sum$Когда все элементы ZSET имеют одинаковый score 0, Redis сортирует их по алфавиту, позволяя мгновенно искать ники по префиксу "[ak" .. "[ak\xff".$sum$,
  ARRAY['ZADD key 0 ...', 'ZRANGEBYLEX', 'BYLEX'],
  $snip$ZADD users:index 0 "akira" 0 "akira_dev" 0 "alex" 0 "arman"
ZRANGE key users:index "[ak" "[ak\xff" BYLEX LIMIT 0 10$snip$
),
(
  'redis-watch-optimistic',
  'Оптимистичная блокировка WATCH / MULTI / EXEC',
  'redis',
  'db',
  'hard',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  26,
  'Check-and-Set транзакции в Redis',
  $sum$Команда WATCH следит за ключом: если другой клиент изменил его между GET и EXEC, транзакция автоматически отменяется (возвращает nil), и её можно повторить.$sum$,
  ARRAY['WATCH key', 'MULTI / EXEC', 'UNWATCH', 'CAS retry'],
  $snip$WATCH best:u42:python
GET best:u42:python
MULTI
SET best:u42:python "118.4"
ZADD lb:python 118.4 "akira"
EXEC$snip$
),
(
  'redis-bitfield-counters',
  'Упакованные счётчики BITFIELD',
  'redis',
  'db',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  27,
  'Несколько счётчиков фиксированной битности в 1 ключе',
  $sum$Упаковывает статистику игрока (уровень, серия, счётчики) в компактные 16-битные целые внутри одного бинарного ключа без лишних ключей.$sum$,
  ARRAY['BITFIELD', 'INCRBY u16 #0 1', 'OVERFLOW SAT'],
  $snip$BITFIELD player:42:counters OVERFLOW SAT INCRBY u16 #0 1 INCRBY u16 #1 10
BITFIELD player:42:counters GET u16 #0 GET u16 #1$snip$
),
(
  'redis-eviction-memory-policy',
  'Политики вытеснения памяти (LFU / LRU) и Persistence',
  'redis',
  'db',
  'medium',
  'short',
  'Модуль 5 · Механизмы и внутреннее устройство',
  28,
  'maxmemory-policy, RDB snapshots и AOF appendonly',
  $sum$Конфигурирует лимит памяти Redis с политикой вытеснения allkeys-lfu (удаляет реже всего используемые ключи) и долговечностью AOF.$sum$,
  ARRAY['maxmemory 256mb', 'allkeys-lfu', 'appendonly yes', 'appendfsync everysec'],
  $snip$CONFIG SET maxmemory 268435456
CONFIG SET maxmemory-policy allkeys-lfu
CONFIG GET appendonly
INFO memory$snip$
),
(
  'redis-streams-xautoclaim',
  'Восстановление зависших задач (XAUTOCLAIM)',
  'redis',
  'db',
  'hard',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  29,
  'Перехват сообщений упавшего воркера в Redis Streams',
  $sum$Если воркер-1 упал и не подтвердил XACK за 30 секунд, воркер-2 забирает зависшие сообщения себе одной командой XAUTOCLAIM.$sum$,
  ARRAY['XAUTOCLAIM', 'min-idle-time 30000', 'XACK', 'PEL recovery'],
  $snip$XAUTOCLAIM stream:runs analytics-workers worker-2 30000 0-0 COUNT 10
XINFO GROUPS stream:runs$snip$
),
(
  'redis-keyspace-notifications',
  'События истечения TTL (Keyspace Notifications)',
  'redis',
  'db',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  30,
  'notify-keyspace-events Ex + PSUBSCRIBE',
  $sum$Включает уведомления об истечении ключей и подписывается на канал __keyevent@0__:expired для реакции на завершение таймеров/сессий.$sum$,
  ARRAY['notify-keyspace-events Ex', 'PSUBSCRIBE __keyevent@0__:expired', 'SETEX'],
  $snip$CONFIG SET notify-keyspace-events Ex
PSUBSCRIBE "__keyevent@0__:expired"$snip$
),
(
  'redis-hash-hexpire',
  'TTL на отдельные поля Hash (HEXPIRE Redis 7.4+)',
  'redis',
  'db',
  'medium',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  31,
  'Независимое время жизни для полей внутри HSET',
  $sum$Устанавливает время жизни 600 секунд только на поле otp_code внутри профиля пользователя, не удаляя весь Hash целиком.$sum$,
  ARRAY['HSET', 'HEXPIRE ... FIELDS 1', 'HTTL'],
  $snip$HSET user:42:tokens otp_code "839201" theme "dark"
HEXPIRE user:42:tokens 600 FIELDS 1 otp_code
HTTL user:42:tokens FIELDS 2 otp_code theme$snip$
),
(
  'redis-idempotency-key',
  'Идемпотентность POST API через SET NX EX',
  'redis',
  'db',
  'hard',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  32,
  'Защита от двойного списания/отправки при ретраях',
  $sum$Атомарно резервирует Idempotency-Key на 24 часа и сохраняет готовый JSON-ответ, возвращая кэшированный результат при повторной отправке того же запроса.$sum$,
  ARRAY['SET idem:key "pending" EX 86400 NX', 'cached response', 'idempotency middleware'],
  $snip$export async function withIdempotency(redis: Redis, key: string, runFn: () => Promise<unknown>) {
  const rKey = `idem:${key}`;
  const claimed = await redis.set(rKey, JSON.stringify({ state: "pending" }), "EX", 86400, "NX");
  if (!claimed) {
    const existing = await redis.get(rKey);
    return existing ? JSON.parse(existing) : { state: "pending" };
  }
  const result = await runFn();
  await redis.set(rKey, JSON.stringify({ state: "done", result }), "EX", 86400);
  return { state: "done", result };
}$snip$
),
(
  'redis-sliding-limiter-lua',
  'Точный Sliding Window Rate Limiter на Lua',
  'redis',
  'db',
  'expert',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  33,
  'ZREMRANGEBYSCORE + ZCARD + ZADD в одном Lua-скрипте',
  $sum$Выполняет скользящее окно лимита запросов атомарно внутри Redis: удаляет старые запросы, проверяет лимит и записывает новый только если лимит не превышен.$sum$,
  ARRAY['ZREMRANGEBYSCORE', 'ZCARD', 'ZADD', 'PEXPIRE'],
  $snip$EVAL "
local key = KEYS[1]
local now = tonumber(ARGV[1])
local window = tonumber(ARGV[2])
local limit = tonumber(ARGV[3])
local member = ARGV[4]
redis.call('ZREMRANGEBYSCORE', key, 0, now - window)
local count = redis.call('ZCARD', key)
if count >= limit then return 0 end
redis.call('ZADD', key, now, member)
redis.call('PEXPIRE', key, window)
return 1
" 1 rl:api:u42 1700000100000 60000 30 "req-991"$snip$
),
(
  'redis-slowlog-diagnostics',
  'Диагностика узких мест (SLOWLOG и LATENCY)',
  'redis',
  'db',
  'easy',
  'short',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  34,
  'SLOWLOG GET 10 и LATENCY DOCTOR',
  $sum$Инспектирует журнал медленных однопоточных команд (превысивших порог в микросекундах) и получает автоматический диагноз от LATENCY DOCTOR.$sum$,
  ARRAY['SLOWLOG GET 10', 'SLOWLOG LEN', 'LATENCY DOCTOR'],
  $snip$CONFIG SET slowlog-log-slower-than 5000
SLOWLOG GET 10
LATENCY DOCTOR$snip$
),
(
  'redis-resp-multi-pattern',
  'Устойчивый Pub/Sub слушатель с очисткой (ioredis)',
  'redis',
  'db',
  'hard',
  'medium',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  35,
  'Выделенное соединение subscriber.duplicate()',
  $sum$В Redis клиент в режиме SUBSCRIBE не может выполнять обычные команды GET/SET, поэтому создаётся отдельное соединение через redis.duplicate().$sum$,
  ARRAY['redis.duplicate()', 'sub.subscribe()', 'sub.on("message")', 'sub.quit()'],
  $snip$export async function attachLeaderboardBus(
  baseRedis: Redis,
  onRecord: (event: { language: string; username: string; wpm: number }) => void
) {
  const sub = baseRedis.duplicate();
  await sub.subscribe("events:leaderboard");
  sub.on("message", (_channel, message) => {
    try {
      onRecord(JSON.parse(message));
    } catch {
      // Ignore malformed payloads
    }
  });
  return () => sub.quit();
}$snip$
),
(
  'redis-complete-session-store',
  'Защищённый Session & Refresh Store на Redis',
  'redis',
  'db',
  'expert',
  'long',
  'Модуль 6 · Паттерны, тестирование и продакшен',
  36,
  'Ротация токенов, отзыв всех сессий (SADD) и Pipeline',
  $sum$Хранит активные refresh-токены с TTL, привязывает их к Set пользователя для мгновенного "Выйти со всех устройств" и удаляет использованный токен атомарно.$sum$,
  ARRAY['pipeline.set()', 'pipeline.sadd()', 'pipeline.del()', 'revokeAllSessions'],
  $snip$export class RedisSessionStore {
  constructor(private readonly redis: Redis) {}

  async create(userId: string, tokenId: string, ttlSec = 604800): Promise<void> {
    const pipe = this.redis.pipeline();
    pipe.set(`sess:${tokenId}`, userId, "EX", ttlSec);
    pipe.sadd(`user_sessions:${userId}`, tokenId);
    pipe.expire(`user_sessions:${userId}`, ttlSec);
    await pipe.exec();
  }

  async revokeAll(userId: string): Promise<void> {
    const setKey = `user_sessions:${userId}`;
    const ids = await this.redis.smembers(setKey);
    const pipe = this.redis.pipeline();
    for (const id of ids) pipe.del(`sess:${id}`);
    pipe.del(setKey);
    await pipe.exec();
  }
}$snip$
)
ON CONFLICT (slug) DO UPDATE SET
  title = EXCLUDED.title,
  language = EXCLUDED.language,
  category = EXCLUDED.category,
  difficulty = EXCLUDED.difficulty,
  length_tier = EXCLUDED.length_tier,
  module_name = EXCLUDED.module_name,
  step_order = EXCLUDED.step_order,
  topic = EXCLUDED.topic,
  summary = EXCLUDED.summary,
  key_concepts = EXCLUDED.key_concepts,
  content = EXCLUDED.content;
