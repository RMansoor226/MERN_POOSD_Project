import { memo, useId } from 'react';

// Decorative relief: evenly spaced horizontal lines draped over a gently rolling
// surface, so flat strokes read as a sheet with depth. Each line is lifted by the
// height of the surface beneath it. Drawn with currentColor so the theme sets the ink.
// Purely decorative (aria-hidden).

const W = 1600;
const H = 1000;
const GAP = 18;
const STEP = 10;

const hill = (x, y, cx, cy, sx, sy, amp) =>
  amp * Math.exp(-(((x - cx) ** 2) / (2 * sx * sx) + ((y - cy) ** 2) / (2 * sy * sy)));

// The steepest slope (amp / sy * 0.61) stays under 1 so neighboring lines bunch
// together on the far side of a rise but never cross.
function height(x, y) {
  return (
    hill(x, y, 1200, 620, 300, 180, 255) +
    hill(x, y, 360, 280, 320, 150, 165) +
    hill(x, y, 760, 1000, 380, 150, 120) +
    4 * Math.sin(x / 95 + y / 160)
  );
}

function line(y0) {
  let d = '';
  for (let x = -STEP; x <= W + STEP; x += STEP) {
    d += `${d ? 'L' : 'M'}${x} ${(y0 - height(x, y0)).toFixed(1)}`;
  }
  return d;
}

const LINES = Array.from({ length: Math.ceil((H + 420) / GAP) }, (_, i) => line(-80 + i * GAP));

function LineField({ className = '' }) {
  const inkId = `line-field-ink-${useId().replace(/:/g, '')}`;
  return (
    <svg
      className={`line-field ${className}`}
      viewBox={`0 0 ${W} ${H}`}
      preserveAspectRatio="xMidYMid slice"
      aria-hidden="true"
      focusable="false"
    >
      <defs>
        {/* ink shifts from the neutral engraving color into emerald toward the lower right */}
        <linearGradient id={inkId} gradientUnits="userSpaceOnUse" x1="0" y1="0" x2={W} y2={H}>
          <stop offset="0.25" className="line-field-ink-a" />
          <stop offset="0.9" className="line-field-ink-b" />
        </linearGradient>
      </defs>
      <g fill="none" stroke={`url(#${inkId})`}>
        {LINES.map((d, i) => (
          <path key={i} d={d} className={i % 5 === 0 ? 'line-field-major' : undefined} />
        ))}
      </g>
    </svg>
  );
}

export default memo(LineField);
