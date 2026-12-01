interface WpmChartProps {
  points: number[];
}

export function WpmChart({ points }: WpmChartProps) {
  if (points.length < 2) {
    return null;
  }

  const width = 460;
  const height = 110;
  const padX = 12;
  const padY = 14;
  const maxVal = Math.max(...points, 40);
  const minVal = 0;

  const coords = points.map((val, idx) => {
    const x = padX + (idx / Math.max(1, points.length - 1)) * (width - padX * 2);
    const y =
      height -
      padY -
      ((val - minVal) / Math.max(1, maxVal - minVal)) * (height - padY * 2);
    return { x, y, val };
  });

  const linePath = coords
    .map((p, i) => `${i === 0 ? 'M' : 'L'} ${p.x.toFixed(1)} ${p.y.toFixed(1)}`)
    .join(' ');

  const areaPath = `${linePath} L ${coords[coords.length - 1].x.toFixed(1)} ${(
    height - padY
  ).toFixed(1)} L ${coords[0].x.toFixed(1)} ${(height - padY).toFixed(1)} Z`;

  return (
    <div className="rounded-xl border border-slate-200 bg-slate-50/90 p-3 dark:border-slate-800/80 dark:bg-obsidian-950/70">
      <div className="mb-1.5 flex items-center justify-between text-xs text-slate-500 dark:text-slate-400">
        <span className="font-mono uppercase tracking-wider text-slate-500">WPM Telemetry</span>
        <span className="font-mono text-emerald-600 dark:text-emerald-400">
          Peak: {Math.round(maxVal)} WPM
        </span>
      </div>
      <svg viewBox={`0 0 ${width} ${height}`} className="h-24 w-full overflow-visible">
        <defs>
          <linearGradient id="wpmFill" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor="#10b981" stopOpacity="0.35" />
            <stop offset="100%" stopColor="#10b981" stopOpacity="0.0" />
          </linearGradient>
        </defs>
        <path d={areaPath} fill="url(#wpmFill)" />
        <path
          d={linePath}
          fill="none"
          stroke="#10b981"
          strokeWidth="2.5"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
        {coords.map((p, idx) => (
          <circle
            key={idx}
            cx={p.x}
            cy={p.y}
            r="2.5"
            className="fill-emerald-500 dark:fill-emerald-300"
          />
        ))}
      </svg>
    </div>
  );
}
