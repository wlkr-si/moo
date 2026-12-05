// The seven screenshots. Same type, margins and headline position on every one; the phones change for rhythm.
const SPOT_PATHS = [
  'M-6 -6H39C41 8 34 17 24 19C13 21 9 31 -6 30Z',            // top left corner
  'M106 106H64C62 95 69 88 79 87C89 86 93 77 106 77Z',        // bottom right corner
  'M-6 60C3 57 11 62 10 70C9 78 2 81 -6 79Z',                 // left edge
  'M106 -6V26C97 29 88 24 86 15C84.5 8 88 1 92 -6Z',          // top right corner
  'M106 40C97 37 89 43 90 51C91 59 98 63 106 61Z',            // right edge
];

const LIGHT = 'light', DARK = 'dark';
// [shape, x, y, scale]: a shape from SPOT_PATHS, scale px per icon unit, then moved by x, y. Corners bleed off the canvas.
const TL = (s) => [0, 0, 0, s];
const BR = (s) => [1, 1320 - 106 * s, 2868 - 106 * s, s];
const TR = (s) => [3, 1320 - 106 * s, 0, s];
const LEFT = (y, s) => [2, 0, y - 57 * s, s];
const RIGHT = (y, s) => [4, 1320 - 106 * s, y - 37 * s, s];
const SHOTS = {
  1: { theme: LIGHT, bg: '#FBF5EA', spot: '#2A211C', spots: [TL(6.5), TR(6), LEFT(1560, 11), BR(9)],
       title: 'Which side next?<br>Right on your<br>Lock Screen.',
       phones: [{ src: 'screens/lock.png', width: 1080, gap: 110 }], callout: true },
  2: { theme: LIGHT, bg: '#F8DE9B', spot: '#F3D07F', spots: [TL(13), RIGHT(1500, 16), BR(10)],
       title: 'Tap a side.<br>Moo remembers.',
       phones: [{ src: 'screens/day.png', width: 820, gap: 130, cx: 400, rotate: -5, z: 2 },
                { src: 'screens/day-after.png', width: 820, gap: 300, cx: 920, rotate: 4, z: 3 }] },
  3: { theme: LIGHT, bg: '#FAD6C1', spot: '#F5C6AB', spots: [TR(12), LEFT(1300, 16), BR(9)],
       title: 'Feed times ring<br>like an alarm.',
       phones: [{ src: 'screens/bell-light.png', width: 1040, gap: 170, rotate: -6 }] },
  4: { theme: DARK, bg: 'radial-gradient(70% 45% at 50% 62%, #3A2410 0%, #22170E 45%, #14100D 100%)', spot: '#1B1410', spots: [TL(13), BR(11), LEFT(1700, 14)],
       title: 'Made for<br><span class="glow">3 AM</span>.',
       phones: [{ src: 'screens/night.png', width: 1080, gap: 130, dark: true }] },
  5: { theme: LIGHT, bg: '#CFE3C2', spot: '#C1D9B1', spots: [TR(12), LEFT(1500, 16), BR(9)],
       title: 'Every feed,<br>day by day.',
       phones: [{ src: 'screens/history.png', width: 1040, gap: 170, rotate: 6 }] },
  6: { theme: DARK, bg: 'radial-gradient(75% 50% at 50% 66%, #4A2C12 0%, #2A190B 48%, #0E0906 100%)', spot: '#120C08', spots: [TL(13), RIGHT(1500, 16)],
       title: 'A night light<br>for the nursery.',
       phones: [{ src: 'screens/nightlight.png', width: 1080, gap: 130, dark: true }] },
  7: { theme: LIGHT, bg: '#FBF5EA', spot: '#2A211C', spots: [TL(6.5), TR(6), RIGHT(1350, 11), LEFT(2300, 11)],
       title: 'No account.<br>No ads.<br><em>No bull.</em>',
       phones: [{ src: 'screens/menu-dark.png', width: 880, gap: 210, cx: 868, rotate: 6, z: 2, dark: true },
                { src: 'screens/menu.png', width: 900, gap: 120, cx: 470, rotate: -4, z: 3 }] },
};

const params = new URLSearchParams(location.search);
const shot = SHOTS[params.get('shot') || '1'];
const width = Number(params.get('w') || 1320);
document.documentElement.style.zoom = width / 1320;

const canvas = document.getElementById('canvas');
canvas.classList.add(shot.theme);
canvas.innerHTML = `<div class="bg" style="background:${shot.bg}"></div>
  <svg class="spots" viewBox="0 0 1320 2868" width="1320" height="2868" style="left:0;top:0">
    ${shot.spots.map(([i, x, y, s]) => `<path d="${SPOT_PATHS[i]}" fill="${shot.spot}" transform="translate(${x} ${y}) scale(${s})"/>`).join('')}
  </svg>
  <h1>${shot.title}</h1>`;


document.fonts.ready.then(() => {
  const h1 = canvas.querySelector('h1');
  const bottom = h1.offsetTop + h1.offsetHeight;
  for (const p of shot.phones) {
    canvas.appendChild(phone({ ...p, cx: p.cx ?? 660, top: bottom + p.gap }));
  }
  if (shot.callout) {
    const card = document.createElement('div');
    card.className = 'callout';
    const scale = 4.4, pad = 60;
    Object.assign(card.style, { left: '64px', top: '1990px', padding: pad + 'px', transform: 'rotate(-3deg)' });
    card.innerHTML = rectangularWidget({ side: 'left', ago: '2h 14m ago' });
    const svg = card.querySelector('svg');
    svg.setAttribute('width', 158 * scale); svg.setAttribute('height', 72 * scale);
    canvas.appendChild(card);
  }
  document.body.dataset.ready = '1';
});
