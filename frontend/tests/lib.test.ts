import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import {
  _resetWakeTrackerForTests,
  ApiError,
  request,
  subscribeServerWaking,
} from '../src/lib/api';
import {
  clearGuestRuns,
  computeGuestStats,
  loadGuestRuns,
  saveGuestRun,
} from '../src/lib/guestStorage';
import { getTrackMeta, inferLengthTier } from '../src/lib/tracks';

function createMemoryStorage() {
  const store = new Map<string, string>();
  return {
    getItem: (k: string) => store.get(k) ?? null,
    setItem: (k: string, v: string) => {
      store.set(k, v);
    },
    removeItem: (k: string) => {
      store.delete(k);
    },
    clear: () => {
      store.clear();
    },
  };
}

describe('api free-tier resilience', () => {
  beforeEach(() => {
    vi.useFakeTimers();
    _resetWakeTrackerForTests();
  });

  afterEach(() => {
    vi.useRealTimers();
    vi.unstubAllGlobals();
  });

  it('triggers server wake banner after 2.5s and clears on completion', async () => {
    const events: boolean[] = [];
    const unsub = subscribeServerWaking((w) => events.push(w));

    let resolveFetch!: (val: Response) => void;
    vi.stubGlobal(
      'fetch',
      vi.fn(
        () =>
          new Promise<Response>((resolve) => {
            resolveFetch = resolve;
          })
      )
    );

    const p = request<{ ok: boolean }>('/snippets', { method: 'GET' });
    await vi.advanceTimersByTimeAsync(2400);
    expect(events.at(-1)).toBe(false);

    await vi.advanceTimersByTimeAsync(200);
    expect(events.at(-1)).toBe(true);

    resolveFetch(new Response(JSON.stringify({ ok: true }), { status: 200 }));
    expect(await p).toEqual({ ok: true });
    expect(events.at(-1)).toBe(false);
    unsub();
  });

  it('retries transient 503 on GET and succeeds on second attempt', async () => {
    const fetchMock = vi
      .fn()
      .mockResolvedValueOnce(new Response('waking', { status: 503 }))
      .mockResolvedValueOnce(new Response(JSON.stringify({ snippets: [] }), { status: 200 }));
    vi.stubGlobal('fetch', fetchMock);

    const p = request<{ snippets: unknown[] }>('/snippets', { method: 'GET' });
    await vi.advanceTimersByTimeAsync(2000);
    expect(await p).toEqual({ snippets: [] });
    expect(fetchMock).toHaveBeenCalledTimes(2);
  });

  it('returns friendly Russian message on 429', async () => {
    vi.stubGlobal('fetch', vi.fn().mockResolvedValue(new Response('rate limited', { status: 429 })));
    await expect(request('/runs', { method: 'POST' })).rejects.toMatchObject({
      name: 'ApiError',
      status: 429,
    });
    try {
      await request('/runs', { method: 'POST' });
    } catch (e) {
      expect(e).toBeInstanceOf(ApiError);
      expect((e as Error).message).toContain('Слишком много запросов');
    }
  });
});

describe('guestStorage', () => {
  beforeEach(() => {
    vi.stubGlobal('localStorage', createMemoryStorage());
    clearGuestRuns();
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('keeps 1 best record per language and computes stats accurately', () => {
    const first = saveGuestRun({
      language: 'python',
      mode: 'standard',
      wpm: 50,
      rawWpm: 52,
      accuracy: 96,
      durationMs: 20_000,
      charsCorrect: 80,
      charsIncorrect: 3,
      snippetTitle: 'Test 1',
    });
    expect(first.isNewRecord).toBe(true);

    const worse = saveGuestRun({
      language: 'python',
      mode: 'standard',
      wpm: 40,
      rawWpm: 45,
      accuracy: 95,
      durationMs: 20_000,
      charsCorrect: 70,
      charsIncorrect: 4,
      snippetTitle: 'Test 2',
    });
    expect(worse.isNewRecord).toBe(false);

    const better = saveGuestRun({
      language: 'python',
      mode: 'blind',
      wpm: 72,
      rawWpm: 74,
      accuracy: 98,
      durationMs: 20_000,
      charsCorrect: 120,
      charsIncorrect: 2,
      snippetTitle: 'Test 3',
    });
    expect(better.isNewRecord).toBe(true);
    expect(better.previousBestWpm).toBe(50);

    const runs = loadGuestRuns();
    expect(runs).toHaveLength(1);
    expect(runs[0].wpm).toBe(72);

    const stats = computeGuestStats(runs);
    expect(stats.bestWpm).toBe(72);
    expect(stats.avgAccuracy).toBe(98);
  });
});

describe('tracks helpers', () => {
  it('resolves track metadata and infers snippet length tiers', () => {
    expect(getTrackMeta('python').label).toContain('Python');
    expect(inferLengthTier('a'.repeat(50))).toBe('short');
    expect(inferLengthTier('a'.repeat(250))).toBe('medium');
    expect(inferLengthTier('a'.repeat(600))).toBe('long');
    expect(inferLengthTier('short', 'long')).toBe('long');
  });
});
