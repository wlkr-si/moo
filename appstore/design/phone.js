// Builds a framed phone around a 1206 x 2622 screen image. width is the whole device in canvas px.
function phone({ src, width, cx, top, rotate = 0, z = 2, dark = false, origin = '50% 30%' }) {
  const s = width / 1.072;              // screen width
  const b = 0.036 * s;                  // edge to screen
  const H = s * 2622 / 1206 + 2 * b;    // device height
  const r = 0.142 * s;                  // screen corner radius
  const shadow = dark
    ? `0 ${0.06 * s}px ${0.14 * s}px rgba(0,0,0,0.55), 0 ${0.012 * s}px ${0.03 * s}px rgba(0,0,0,0.45)`
    : `0 ${0.06 * s}px ${0.13 * s}px rgba(60,40,20,0.30), 0 ${0.012 * s}px ${0.03 * s}px rgba(60,40,20,0.22), 0 0 0 1px rgba(60,45,30,0.22)`;
  const el = document.createElement('div');
  el.className = 'phone';
  Object.assign(el.style, {
    left: (cx - width / 2) + 'px', top: top + 'px', width: width + 'px', height: H + 'px', zIndex: z,
    transform: `rotate(${rotate}deg)`, transformOrigin: origin,
  });
  const vars = { '--R': (r + b) + 'px', '--r': r + 'px', '--b': (b - 0.011 * s) + 'px', '--rim': 0.011 * s + 'px',
    '--iw': 0.31 * s + 'px', '--ih': 0.0915 * s + 'px', '--it': 0.027 * s + 'px', '--kw': 0.0075 * s + 'px', '--shadow': shadow };
  for (const [k, v] of Object.entries(vars)) el.style.setProperty(k, v);
  const key = (side, y, h) => `<div class="key ${side}" style="top:${y * H}px;height:${h * H}px"></div>`;
  el.innerHTML = key('l', 0.205, 0.034) + key('l', 0.262, 0.062) + key('l', 0.338, 0.062) + key('r', 0.285, 0.098) + key('r', 0.515, 0.052)
    + `<div class="body"><div class="bezel"><div class="screen"><img src="${src}"><div class="island"></div><div class="gloss"></div></div></div></div>`;
  return el;
}
