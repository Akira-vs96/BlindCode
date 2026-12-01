import { useEffect, useMemo, useRef, useState } from 'react';
import { Check, ChevronDown, Search, X } from 'lucide-react';

export interface SelectOption {
  value: string;
  label: string;
  sublabel?: string;
  badge?: string;
  badgeClass?: string;
}

export interface SelectGroup {
  label: string;
  options: SelectOption[];
}

interface CustomSelectProps {
  value: string;
  onChange: (value: string) => void;
  options?: SelectOption[];
  groups?: SelectGroup[];
  placeholder?: string;
  searchable?: boolean;
  searchPlaceholder?: string;
  ariaLabel?: string;
  className?: string;
  menuWidthClass?: string;
  align?: 'left' | 'right';
}

export function CustomSelect({
  value,
  onChange,
  options,
  groups,
  placeholder = 'Выбрать...',
  searchable = false,
  searchPlaceholder = 'Поиск...',
  ariaLabel,
  className = '',
  menuWidthClass = 'w-64',
  align = 'left',
}: CustomSelectProps) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState('');
  const rootRef = useRef<HTMLDivElement | null>(null);
  const searchInputRef = useRef<HTMLInputElement | null>(null);
  const activeItemRef = useRef<HTMLButtonElement | null>(null);

  const normalizedGroups: SelectGroup[] = useMemo(() => {
    if (groups && groups.length > 0) return groups;
    if (options && options.length > 0) return [{ label: '', options }];
    return [];
  }, [groups, options]);

  const flatOptions = useMemo(
    () => normalizedGroups.flatMap((g) => g.options),
    [normalizedGroups]
  );

  const selected = flatOptions.find((opt) => opt.value === value);

  const filteredGroups = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return normalizedGroups;
    return normalizedGroups
      .map((group) => ({
        ...group,
        options: group.options.filter(
          (opt) =>
            opt.label.toLowerCase().includes(q) ||
            (opt.sublabel?.toLowerCase().includes(q) ?? false) ||
            (opt.badge?.toLowerCase().includes(q) ?? false)
        ),
      }))
      .filter((g) => g.options.length > 0);
  }, [normalizedGroups, query]);

  useEffect(() => {
    if (!open) return;

    function handlePointerDown(e: MouseEvent) {
      if (rootRef.current && !rootRef.current.contains(e.target as Node)) {
        setOpen(false);
      }
    }

    function handleKeyDown(e: KeyboardEvent) {
      if (e.key === 'Escape') {
        e.stopPropagation();
        setOpen(false);
      }
    }

    document.addEventListener('mousedown', handlePointerDown);
    document.addEventListener('keydown', handleKeyDown, true);

    requestAnimationFrame(() => {
      if (searchable) {
        searchInputRef.current?.focus();
      }
      activeItemRef.current?.scrollIntoView({ block: 'nearest' });
    });

    return () => {
      document.removeEventListener('mousedown', handlePointerDown);
      document.removeEventListener('keydown', handleKeyDown, true);
    };
  }, [open, searchable]);

  function handleSelect(nextValue: string) {
    onChange(nextValue);
    setOpen(false);
    setQuery('');
  }

  return (
    <div ref={rootRef} className={`relative inline-block ${className}`}>
      <button
        type="button"
        aria-label={ariaLabel}
        aria-haspopup="listbox"
        aria-expanded={open}
        onClick={() => setOpen((prev) => !prev)}
        className={`group flex w-full items-center justify-between gap-2 rounded-xl border px-3 py-1.5 text-left text-xs font-medium transition ${
          open
            ? 'border-emerald-500/70 bg-white text-slate-900 ring-2 ring-emerald-500/20 dark:border-emerald-500/60 dark:bg-obsidian-950 dark:text-white'
            : 'border-slate-200 bg-slate-50 text-slate-800 hover:border-emerald-500/50 hover:bg-white dark:border-slate-700/80 dark:bg-obsidian-950 dark:text-slate-200 dark:hover:border-slate-600'
        }`}
      >
        <span className="flex min-w-0 items-center gap-2">
          <span className="truncate">{selected?.label ?? placeholder}</span>
          {selected?.badge && (
            <span
              className={`hidden shrink-0 rounded-md px-1.5 py-0.5 font-mono text-[10px] ring-1 sm:inline-block ${
                selected.badgeClass ??
                'bg-slate-200/70 text-slate-700 ring-slate-300 dark:bg-slate-800 dark:text-slate-300 dark:ring-slate-700'
              }`}
            >
              {selected.badge}
            </span>
          )}
        </span>
        <ChevronDown
          className={`h-3.5 w-3.5 shrink-0 text-slate-400 transition-transform duration-150 group-hover:text-emerald-500 ${
            open ? 'rotate-180 text-emerald-500' : ''
          }`}
        />
      </button>

      {open && (
        <div
          role="listbox"
          aria-label={ariaLabel}
          className={`absolute top-full z-40 mt-2 max-w-[calc(100vw-2rem)] overflow-hidden rounded-2xl border border-slate-200 bg-white/95 shadow-2xl shadow-slate-900/15 backdrop-blur-xl dark:border-slate-700/90 dark:bg-obsidian-900/95 dark:shadow-black/60 ${
            align === 'right' ? 'right-0' : 'left-0'
          } ${menuWidthClass}`}
        >
          {searchable && (
            <div className="border-b border-slate-200/80 p-2 dark:border-slate-800">
              <div className="relative flex items-center">
                <Search className="pointer-events-none absolute left-2.5 h-3.5 w-3.5 text-slate-400" />
                <input
                  ref={searchInputRef}
                  type="text"
                  value={query}
                  onChange={(e) => setQuery(e.target.value)}
                  placeholder={searchPlaceholder}
                  className="w-full rounded-xl border border-slate-200 bg-slate-50 py-1.5 pl-8 pr-7 text-xs text-slate-900 outline-none focus:border-emerald-500 dark:border-slate-700/80 dark:bg-obsidian-950 dark:text-white"
                />
                {query && (
                  <button
                    type="button"
                    onClick={() => setQuery('')}
                    aria-label="Очистить поиск"
                    className="absolute right-2 rounded p-0.5 text-slate-400 hover:text-slate-700 dark:hover:text-slate-200"
                  >
                    <X className="h-3 w-3" />
                  </button>
                )}
              </div>
            </div>
          )}

          <div className="max-h-72 overflow-y-auto p-1.5">
            {filteredGroups.length === 0 ? (
              <div className="px-3 py-6 text-center text-xs text-slate-500 dark:text-slate-400">
                Ничего не найдено
              </div>
            ) : (
              filteredGroups.map((group, gIdx) => (
                <div key={group.label || gIdx} className={gIdx > 0 ? 'mt-1.5 border-t border-slate-100 pt-1.5 dark:border-slate-800/80' : ''}>
                  {group.label && (
                    <div className="px-2.5 py-1 text-[10px] font-bold uppercase tracking-wider text-slate-400 dark:text-slate-500">
                      {group.label}
                    </div>
                  )}
                  <div className="space-y-0.5">
                    {group.options.map((opt) => {
                      const isSelected = opt.value === value;
                      return (
                        <button
                          key={opt.value}
                          ref={isSelected ? activeItemRef : undefined}
                          type="button"
                          role="option"
                          aria-selected={isSelected}
                          onClick={() => handleSelect(opt.value)}
                          className={`flex w-full items-center justify-between gap-2.5 rounded-xl px-2.5 py-2 text-left transition ${
                            isSelected
                              ? 'bg-emerald-500/15 text-emerald-800 dark:bg-emerald-500/20 dark:text-emerald-200'
                              : 'text-slate-700 hover:bg-slate-100 dark:text-slate-200 dark:hover:bg-slate-800/60'
                          }`}
                        >
                          <div className="min-w-0 flex-1">
                            <div className="truncate text-xs font-semibold">{opt.label}</div>
                            {opt.sublabel && (
                              <div className="truncate text-[10px] text-slate-500 dark:text-slate-400">
                                {opt.sublabel}
                              </div>
                            )}
                          </div>

                          <div className="flex shrink-0 items-center gap-1.5">
                            {opt.badge && (
                              <span
                                className={`rounded-md px-1.5 py-0.5 font-mono text-[10px] ring-1 ${
                                  opt.badgeClass ??
                                  'bg-slate-100 text-slate-600 ring-slate-200 dark:bg-obsidian-950 dark:text-slate-400 dark:ring-slate-800'
                                }`}
                              >
                                {opt.badge}
                              </span>
                            )}
                            {isSelected && (
                              <Check className="h-3.5 w-3.5 text-emerald-600 dark:text-emerald-400" />
                            )}
                          </div>
                        </button>
                      );
                    })}
                  </div>
                </div>
              ))
            )}
          </div>
        </div>
      )}
    </div>
  );
}
