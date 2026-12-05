// Moo's Lock Screen widgets, redrawn from MooWidgets/LockWidget.swift in the system's vibrant style.
// Sizes are in points; scale them with CSS. The side she fed on last is solid with its label knocked out.
const COW = 'M12 4.7C15.3 4.7 17.5 6.7 17.5 9.7L17.5 12.3C19.4 13.2 20.6 14.9 20.6 16.9C20.6 19.9 17 21.7 12 21.7C7 21.7 3.4 19.9 3.4 16.9C3.4 14.9 4.6 13.2 6.5 12.3L6.5 9.7C6.5 6.7 8.7 4.7 12 4.7ZM7 11.2C3.9 11.6 1.3 10.2 .5 7.4C2.5 6.3 5.3 6.7 7 8.4ZM17 8.4C18.7 6.7 21.5 6.3 23.5 7.4C22.7 10.2 20.1 11.6 17 11.2ZM8.3 6.2C7 5 6.6 3.3 7.3 1.8C8.9 2.4 10.2 3.6 10.8 5.2ZM13.2 5.2C13.8 3.6 15.1 2.4 16.7 1.8C17.4 3.3 17 5 15.7 6.2ZM8.25 10.3A1.15 1.15 0 1 0 10.55 10.3A1.15 1.15 0 1 0 8.25 10.3ZM13.45 10.3A1.15 1.15 0 1 0 15.75 10.3A1.15 1.15 0 1 0 13.45 10.3ZM8.1 17.2A1.1 1.5 0 1 0 10.3 17.2A1.1 1.5 0 1 0 8.1 17.2ZM13.7 17.2A1.1 1.5 0 1 0 15.9 17.2A1.1 1.5 0 1 0 13.7 17.2Z';
const HEART = 'M50 81.5C47.6 81.5 45.4 80 43 78C32.5 69.5 19.6 59.5 18.4 44C17.5 31.8 26.2 22.6 37.4 23C43.4 23.2 47.4 26 49.4 29.8C49.9 30.8 51.3 30.8 51.8 29.8C54.2 25.6 59.2 22.4 65.6 22.8C76.8 23.5 83.6 33.4 81.4 45.6C78.9 59.8 66.6 70 57 78C54.6 80 52.4 81.5 50 81.5Z';
let maskCount = 0;

function rectangularWidget({ side = 'left', ago = '2h 14m ago', ink = 'rgba(255,255,255,0.93)' } = {}) {
  const w = 158, h = 72, gap = 5, bw = (w - 2 - gap) / 2, top = 24, bh = 46;
  const sides = [['left', 'Left'], ['right', 'Right']];
  const name = side === 'left' ? 'Left' : 'Right';
  const buttons = sides.map(([key, label], i) => {
    const x = 1 + i * (bw + gap);
    const cx = x + bw / 2, cy = top + bh / 2;
    const text = `<text x="${cx}" y="${cy}" text-anchor="middle" dominant-baseline="central" font-family="Moo Rounded" font-weight="860" font-size="17">${label}</text>`;
    if (key === side) {
      const id = 'knock' + (maskCount++);
      return `<mask id="${id}"><rect x="${x}" y="${top}" width="${bw}" height="${bh}" rx="${bh / 2}" fill="#fff"/>${text.replace('<text', '<text fill="#000"')}</mask>
        <rect x="${x}" y="${top}" width="${bw}" height="${bh}" rx="${bh / 2}" fill="${ink}" mask="url(#${id})"/>`;
    }
    return `<rect x="${x + 0.9}" y="${top + 0.9}" width="${bw - 1.8}" height="${bh - 1.8}" rx="${(bh - 1.8) / 2}" fill="none" stroke="${ink}" stroke-width="1.8"/>${text.replace('<text', `<text fill="${ink}"`)}`;
  }).join('');
  return `<svg class="w-rect" viewBox="0 0 ${w} ${h}" width="${w}" height="${h}" xmlns="http://www.w3.org/2000/svg">
    <g fill="${ink}">
      <path d="${COW}" transform="translate(0 1) scale(0.72)"/>
      <text x="21" y="9.8" dominant-baseline="central" font-family="Moo Rounded" font-size="15"><tspan font-weight="700">${name}</tspan><tspan font-weight="600" fill-opacity="0.7"> · ${ago}</tspan></text>
    </g>${buttons}</svg>`;
}

function circularWidget({ side = 'left', top = '2h', bottom = '14m', ink = 'rgba(255,255,255,0.93)' } = {}) {
  const d = 70, r = d / 2, id = 'circ' + (maskCount++);
  const last = side === 'left' ? 0 : r;
  const other = side === 'left' ? r : 0;
  const letter = side === 'left' ? 'L' : 'R';
  return `<svg class="w-circ" viewBox="0 0 ${d} ${d}" width="${d}" height="${d}" xmlns="http://www.w3.org/2000/svg">
    <defs><clipPath id="${id}c"><circle cx="${r}" cy="${r}" r="${r}"/></clipPath>
    <mask id="${id}"><rect x="${last}" y="0" width="${r}" height="${d}" fill="#fff"/>
      <text x="${last + r / 2}" y="${r}" text-anchor="middle" dominant-baseline="central" font-family="Moo Rounded" font-weight="860" font-size="27" fill="#000">${letter}</text></mask></defs>
    <g clip-path="url(#${id}c)">
      <rect x="${other}" y="0" width="${r}" height="${d}" fill="${ink}" fill-opacity="0.13"/>
      <rect x="${last}" y="0" width="${r}" height="${d}" fill="${ink}" mask="url(#${id})"/>
      <text x="${other + r / 2}" y="${r - 7.5}" text-anchor="middle" dominant-baseline="central" font-family="Moo Rounded" font-weight="700" font-size="13" fill="${ink}">${top}</text>
      <text x="${other + r / 2}" y="${r + 7.5}" text-anchor="middle" dominant-baseline="central" font-family="Moo Rounded" font-weight="700" font-size="13" fill="${ink}">${bottom}</text>
    </g></svg>`;
}

function inlineWidget({ text = 'Left · 2h 14m', ink = 'rgba(255,255,255,0.93)' } = {}) {
  return `<span class="w-inline"><svg viewBox="0 0 24 24" width="1.05em" height="1.05em"><path fill="${ink}" d="${COW}"/></svg>${text}</span>`;
}
