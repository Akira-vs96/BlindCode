export type HitSoundId =
  | 'mech_thock'
  | 'blue_click'
  | 'typewriter'
  | 'soft_pop'
  | 'cyber_blip';

export type MissSoundId =
  | 'muted_thud'
  | 'arcade_buzz'
  | 'glass_tink'
  | 'low_beep'
  | 'double_knock';

export interface SoundPrefs {
  enabled: boolean;
  volume: number; // 0.1 .. 1.0
  hitSound: HitSoundId;
  missSound: MissSoundId;
}

export const HIT_SOUND_OPTIONS: Array<{ id: HitSoundId; label: string; desc: string }> = [
  { id: 'mech_thock', label: 'Creamy Thock', desc: 'Мягкая механика с глубоким откликом' },
  { id: 'blue_click', label: 'Clicky Blue', desc: 'Звонкий щелчок тактильного свитча' },
  { id: 'typewriter', label: 'Печатная машинка', desc: 'Классический отчётливый удар' },
  { id: 'soft_pop', label: 'Bubble Pop', desc: 'Тихий мягкий пузырьковый звук' },
  { id: 'cyber_blip', label: 'Cyber Synth', desc: 'Чистый короткий электронный импульс' },
];

export const MISS_SOUND_OPTIONS: Array<{ id: MissSoundId; label: string; desc: string }> = [
  { id: 'muted_thud', label: 'Глухой стук', desc: 'Мягкий низкий отклик без резкости' },
  { id: 'arcade_buzz', label: 'Ретро-зуммер', desc: 'Заметный пилообразный сигнал ошибки' },
  { id: 'glass_tink', label: 'Резкий дзинь', desc: 'Короткий высокий акцент опечатки' },
  { id: 'low_beep', label: 'Мягкий Beep', desc: 'Аккуратный тональный сигнал вниз' },
  { id: 'double_knock', label: 'Двойной стук', desc: 'Два быстрых глухих удара подряд' },
];

const SOUND_STORAGE_KEY = 'blindcode_sound_prefs_v1';

const DEFAULT_SOUND_PREFS: SoundPrefs = {
  enabled: true,
  volume: 0.65,
  hitSound: 'mech_thock',
  missSound: 'muted_thud',
};

let audioCtx: AudioContext | null = null;

function getCtx(): AudioContext | null {
  if (typeof window === 'undefined') return null;
  if (!audioCtx) {
    const AudioContextCtor =
      window.AudioContext ||
      (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
    if (!AudioContextCtor) return null;
    audioCtx = new AudioContextCtor();
  }
  if (audioCtx.state === 'suspended') {
    audioCtx.resume().catch(() => {});
  }
  return audioCtx;
}

export function loadSoundPrefs(): SoundPrefs {
  try {
    const raw = localStorage.getItem(SOUND_STORAGE_KEY);
    if (!raw) return DEFAULT_SOUND_PREFS;
    const parsed = JSON.parse(raw) as Partial<SoundPrefs>;
    return {
      enabled: typeof parsed.enabled === 'boolean' ? parsed.enabled : DEFAULT_SOUND_PREFS.enabled,
      volume:
        typeof parsed.volume === 'number' && parsed.volume >= 0.05 && parsed.volume <= 1
          ? parsed.volume
          : DEFAULT_SOUND_PREFS.volume,
      hitSound: HIT_SOUND_OPTIONS.some((o) => o.id === parsed.hitSound)
        ? (parsed.hitSound as HitSoundId)
        : DEFAULT_SOUND_PREFS.hitSound,
      missSound: MISS_SOUND_OPTIONS.some((o) => o.id === parsed.missSound)
        ? (parsed.missSound as MissSoundId)
        : DEFAULT_SOUND_PREFS.missSound,
    };
  } catch {
    return DEFAULT_SOUND_PREFS;
  }
}

export function saveSoundPrefs(prefs: SoundPrefs): void {
  try {
    localStorage.setItem(SOUND_STORAGE_KEY, JSON.stringify(prefs));
  } catch {
    // Ignore storage quota errors
  }
}

function playTone(
  ctx: AudioContext,
  type: OscillatorType,
  startFreq: number,
  endFreq: number,
  duration: number,
  peakGain: number,
  delay = 0
): void {
  const start = ctx.currentTime + delay;
  const osc = ctx.createOscillator();
  const gain = ctx.createGain();
  osc.type = type;
  osc.frequency.setValueAtTime(startFreq, start);
  osc.frequency.exponentialRampToValueAtTime(Math.max(20, endFreq), start + duration);
  gain.gain.setValueAtTime(Math.max(0.001, peakGain), start);
  gain.gain.exponentialRampToValueAtTime(0.0008, start + duration);
  osc.connect(gain);
  gain.connect(ctx.destination);
  osc.onended = () => {
    osc.disconnect();
    gain.disconnect();
  };
  osc.start(start);
  osc.stop(start + duration + 0.01);
}

export function playKeySound(
  type: 'hit' | 'miss' | 'finish',
  prefsOverride?: SoundPrefs
): void {
  const prefs = prefsOverride ?? loadSoundPrefs();
  if (!prefs.enabled) return;

  const ctx = getCtx();
  if (!ctx) return;

  const vol = prefs.volume;

  if (type === 'hit') {
    const jitter = Math.random() * 35;
    switch (prefs.hitSound) {
      case 'mech_thock':
        playTone(ctx, 'triangle', 320 + jitter, 110, 0.042, 0.1 * vol);
        break;
      case 'blue_click':
        playTone(ctx, 'square', 1100 + jitter, 420, 0.022, 0.045 * vol);
        playTone(ctx, 'triangle', 450, 180, 0.03, 0.06 * vol, 0.008);
        break;
      case 'typewriter':
        playTone(ctx, 'sawtooth', 760 + jitter, 220, 0.03, 0.055 * vol);
        playTone(ctx, 'triangle', 220, 90, 0.035, 0.08 * vol, 0.005);
        break;
      case 'soft_pop':
        playTone(ctx, 'sine', 420 + jitter, 640, 0.035, 0.08 * vol);
        break;
      case 'cyber_blip':
        playTone(ctx, 'sine', 780 + jitter, 520, 0.03, 0.065 * vol);
        break;
    }
    return;
  }

  if (type === 'miss') {
    switch (prefs.missSound) {
      case 'muted_thud':
        playTone(ctx, 'triangle', 140, 65, 0.085, 0.12 * vol);
        break;
      case 'arcade_buzz':
        playTone(ctx, 'sawtooth', 165, 82, 0.11, 0.09 * vol);
        break;
      case 'glass_tink':
        playTone(ctx, 'square', 920, 560, 0.06, 0.055 * vol);
        break;
      case 'low_beep':
        playTone(ctx, 'sine', 240, 150, 0.1, 0.1 * vol);
        break;
      case 'double_knock':
        playTone(ctx, 'triangle', 170, 80, 0.05, 0.11 * vol, 0);
        playTone(ctx, 'triangle', 150, 70, 0.055, 0.1 * vol, 0.06);
        break;
    }
    return;
  }

  // Finish chord
  playTone(ctx, 'sine', 523.25, 523.25, 0.14, 0.08 * vol, 0);
  playTone(ctx, 'sine', 659.25, 659.25, 0.16, 0.08 * vol, 0.08);
  playTone(ctx, 'sine', 783.99, 783.99, 0.24, 0.09 * vol, 0.16);
}
