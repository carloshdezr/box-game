// Kit de piezas de las maquetas (marcos, botones, barras, íconos) dibujadas en SVG.
// Son las mismas piezas que se exportarán como PNG transparentes cuando Carlos apruebe el diseño.
const COLORS = {
  comun: ['#e8eef8', '#9aa6b8', '#2a303a'], raro: ['#8fd0ff', '#1f86ff', '#06214f'], epico: ['#e7a8ff', '#a02bff', '#2c0a55'],
  legendario: ['#fff0a8', '#ffb31f', '#4a2c02'], mitico: ['#ffb0a0', '#ff2b3c', '#520610'], oro: ['#ffe9a6', '#d9a032', '#3a2706'],
  acero: ['#aeb9cc', '#55617a', '#12161f'], verde: ['#b9ff9d', '#2fc04a', '#06381a'], azul: ['#9fd0ff', '#2d7bff', '#0a2352'],
  rojo: ['#ffb3a6', '#f23645', '#4d0a14'], naranja: ['#ffe0a0', '#ff8a1f', '#4e2203'], morado: ['#d9c2ff', '#7a4dff', '#1f0f52'],
};
let uid = 0;
const chamfer = (w, h, c, i = 0) => {
  const k = c - i * 0.41, a = i, r = w - i, b = h - i;
  return `M${a + k} ${a}H${r - k}L${r} ${a + k}V${b - k}L${r - k} ${b}H${a + k}L${a} ${b - k}V${a + k}Z`;
};

function frameSVG(w, h, o) {
  const [lt, md, dk] = COLORS[o.c] || COLORS.acero, n = 'f' + uid++, P = o.P || 26, cut = o.cut, t = o.t;
  const out = chamfer(w, h, cut), inn = chamfer(w, h, cut, t + 1.5), line = chamfer(w, h, cut, t / 2);
  const btn = o.kind === 'btn', off = o.kind === 'off';
  const body = btn
    ? `<stop offset="0" stop-color="${lt}"/><stop offset=".1" stop-color="${md}"/><stop offset=".55" stop-color="${md}"/><stop offset="1" stop-color="${dk}"/>`
    : `<stop offset="0" stop-color="${o.tint ? dk : '#1b202b'}"/><stop offset=".5" stop-color="#0b0e15"/><stop offset="1" stop-color="#05070b"/>`;
  return `<svg class="fr" style="left:${-P}px;top:${-P}px" width="${w + P * 2}" height="${h + P * 2}" viewBox="${-P} ${-P} ${w + P * 2} ${h + P * 2}">
  <defs><linearGradient id="${n}b" x2="0" y2="1">${body}</linearGradient>
  <linearGradient id="${n}l" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset=".14" stop-color="${lt}"/><stop offset=".5" stop-color="${md}"/><stop offset=".86" stop-color="${btn ? dk : md}"/><stop offset="1" stop-color="${btn ? '#000' : lt}"/></linearGradient>
  <linearGradient id="${n}g" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity="${btn ? 0.55 : 0.13}"/><stop offset="1" stop-color="#fff" stop-opacity="${btn ? 0.08 : 0}"/></linearGradient>
  <radialGradient id="${n}r" cx=".5" cy=".52" r=".62"><stop offset="0" stop-color="${md}" stop-opacity="${o.tint ? 0.5 : 0.1}"/><stop offset="1" stop-color="${md}" stop-opacity="0"/></radialGradient>
  <clipPath id="${n}c"><path d="${inn}"/></clipPath><filter id="${n}s" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="${o.sh || (o.glow > 1 ? 9 : 6)}"/></filter></defs>
  <path d="${out}" transform="translate(0 5)" fill="#000" opacity=".6" filter="url(#${n}s)"/>
  ${o.glow && !off ? `<path d="${out}" fill="none" stroke="${md}" stroke-width="${6 * o.glow}" opacity=".75" filter="url(#${n}s)"/>` : ''}
  <path d="${out}" fill="url(#${n}b)" opacity="${o.kind === 'glass' ? 0.86 : 1}"/>
  <g clip-path="url(#${n}c)">${btn ? '' : `<path d="${out}" fill="url(#${n}r)"/>`}
   <path d="M0 0H${w}V${h * (btn ? 0.46 : 0.3)}${btn ? `Q${w / 2} ${h * 0.6} 0 ${h * 0.46}` : `L0 ${h * 0.16}`}Z" fill="url(#${n}g)"/>
   ${btn ? `<path d="M0 ${h - t - 5}H${w}V${h}H0Z" fill="#000" opacity=".28"/>` : ''}</g>
  <path d="${line}" fill="none" stroke="#04060a" stroke-width="${t + 2.5}"/>
  <path d="${line}" fill="none" stroke="url(#${n}l)" stroke-width="${t}"/>
  <path d="${chamfer(w, h, cut, t + 1.5)}" fill="none" stroke="#fff" stroke-opacity="${btn ? 0.35 : 0.14}" stroke-width="1"/></svg>`;
}

function circleSVG(s, c) {
  const [lt, md, dk] = COLORS[c], n = 'o' + uid++;
  return `<svg class="fr" style="left:-14px;top:-14px" width="${s + 28}" height="${s + 28}" viewBox="-14 -14 ${s + 28} ${s + 28}"><defs>
  <linearGradient id="${n}b" x2="0" y2="1"><stop offset="0" stop-color="${md}"/><stop offset=".6" stop-color="${dk}"/><stop offset="1" stop-color="#05060a"/></linearGradient>
  <linearGradient id="${n}l" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset=".25" stop-color="${lt}"/><stop offset=".6" stop-color="${md}"/><stop offset="1" stop-color="${dk}"/></linearGradient>
  <linearGradient id="${n}g" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".5"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
  <filter id="${n}s" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="5"/></filter></defs>
  <circle cx="${s / 2}" cy="${s / 2}" r="${s / 2}" fill="${md}" opacity=".55" filter="url(#${n}s)"/>
  <circle cx="${s / 2}" cy="${s / 2}" r="${s / 2 - 1}" fill="url(#${n}b)" stroke="#04060a" stroke-width="2"/>
  <circle cx="${s / 2}" cy="${s / 2}" r="${s / 2 - 4}" fill="none" stroke="url(#${n}l)" stroke-width="4"/>
  <ellipse cx="${s / 2}" cy="${s * 0.27}" rx="${s * 0.34}" ry="${s * 0.17}" fill="url(#${n}g)"/></svg>`;
}

// Barra inclinada con segmentos, marco metálico y brillo.
function barSVG(w, h, pct, c, flip, seg = 10) {
  const [lt, md, dk] = COLORS[c], n = 'b' + uid++, k = h * 0.55;
  const sk = (x0, x1) => `M${x0 + k} 0H${x1}L${x1 - k} ${h}H${x0}Z`;
  const fw = k + (w - k) * pct, lines = Array.from({ length: seg - 1 }, (_, i) => { const x = k + ((w - k) * (i + 1)) / seg; return `M${x} 0L${x - k} ${h}`; }).join('');
  return `<svg class="bar" width="${w + 12}" height="${h + 12}" viewBox="-6 -6 ${w + 12} ${h + 12}" style="${flip ? 'transform:scaleX(-1)' : ''}"><defs>
  <linearGradient id="${n}" x2="0" y2="1"><stop offset="0" stop-color="${lt}"/><stop offset=".3" stop-color="${md}"/><stop offset="1" stop-color="${dk}"/></linearGradient>
  <linearGradient id="${n}l" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset=".4" stop-color="#aab4c6"/><stop offset="1" stop-color="#3d4658"/></linearGradient>
  <clipPath id="${n}c"><path d="${sk(0, w)}"/></clipPath><filter id="${n}s" x="-10%" y="-60%" width="120%" height="220%"><feGaussianBlur stdDeviation="3.5"/></filter></defs>
  <path d="${sk(0, fw)}" fill="${md}" opacity=".7" filter="url(#${n}s)"/><path d="${sk(0, w)}" fill="#0a0c12" stroke="#04060a" stroke-width="7"/>
  <g clip-path="url(#${n}c)"><path d="${sk(0, fw)}" fill="url(#${n})"/><path d="M0 0H${fw}V${h * 0.38}H0Z" fill="#fff" opacity=".28"/>
  <path d="M${fw - 1} 0L${fw - 1 - k} ${h}" stroke="#fff" stroke-width="3"/><path d="${lines}" stroke="#05070b" stroke-opacity=".55" stroke-width="2"/></g>
  <path d="${sk(0, w)}" fill="none" stroke="url(#${n}l)" stroke-width="2.5"/></svg>`;
}

const ICON = {
  corona: (c = 'mitico') => { const [l, m, d] = COLORS[c]; return `<svg viewBox="0 0 100 66"><path d="M8 58L2 16L27 34L50 3L73 34L98 16L92 58Z" fill="${m}" stroke="#12060a" stroke-width="5" stroke-linejoin="round"/><path d="M13 46L9 26L28 41L50 13L50 46Z" fill="${l}"/><path d="M50 13L72 41L91 26L87 46H50Z" fill="${l}" opacity=".55"/><path d="M12 53H88" stroke="${l}" stroke-width="5"/><path d="M50 27L56 37L50 46L44 37Z" fill="#fff"/></svg>`; },
  moneda: () => `<svg viewBox="0 0 64 64"><circle cx="32" cy="34" r="29" fill="#6b4206"/><circle cx="32" cy="31" r="29" fill="#ffb92e"/><circle cx="32" cy="31" r="22" fill="#ffd869" stroke="#c57d0a" stroke-width="3"/><path d="M32 17l4.6 9.6 10.4 1.3-7.7 7.1 2 10.4L32 40.3l-9.3 5.1 2-10.4-7.7-7.1 10.4-1.3z" fill="#c57d0a"/><path d="M12 22a22 22 0 0 1 20-13" stroke="#fff" stroke-width="4" fill="none" opacity=".8" stroke-linecap="round"/></svg>`,
  robux: () => `<svg viewBox="0 0 64 64"><path d="M32 4L56 18V46L32 60L8 46V18Z" fill="#1c8a38" stroke="#d6ffce" stroke-width="4"/><path d="M32 18L44 25V39L32 46L20 39V25Z" fill="#d6ffce"/></svg>`,
  x: () => `<svg viewBox="0 0 64 64"><path d="M18 18L46 46M46 18L18 46" stroke="#2a0509" stroke-width="15" stroke-linecap="round"/><path d="M18 18L46 46M46 18L18 46" stroke="#fff" stroke-width="9" stroke-linecap="round"/></svg>`,
  estrella: (c = '#ffd55a') => `<svg viewBox="0 0 64 64"><path d="M32 2Q35 27 62 32Q35 37 32 62Q29 37 2 32Q29 27 32 2Z" fill="${c}"/><path d="M32 16Q33 30 48 32Q33 34 32 48Q31 34 16 32Q31 30 32 16Z" fill="#fff"/></svg>`,
  pesado: () => `<svg viewBox="0 0 64 64"><path d="M32 1L38 18L54 8L48 25L63 30L48 37L56 55L38 46L32 63L26 46L8 55L16 37L1 30L16 25L10 8L26 18Z" fill="#ff7a12" stroke="#3a0f02" stroke-width="3" stroke-linejoin="round"/><path d="M32 16L36 26L46 22L42 31L50 35L41 38L44 48L35 42L32 51L28 42L19 48L22 38L14 35L22 31L18 22L28 26Z" fill="#fff2a6"/></svg>`,
  esquiva: () => `<svg viewBox="0 0 64 64" fill="none" stroke-linecap="round"><path d="M6 22H40Q52 22 52 13Q52 6 44 6Q38 6 38 12M4 34H54M12 46H42Q52 46 52 54Q52 60 45 60Q40 60 40 55" stroke="#06152e" stroke-width="10"/><path d="M6 22H40Q52 22 52 13Q52 6 44 6Q38 6 38 12M4 34H54M12 46H42Q52 46 52 54Q52 60 45 60Q40 60 40 55" stroke="#e6f6ff" stroke-width="5.5"/></svg>`,
  caja: (c) => crate(c), candado: () => `<svg viewBox="0 0 64 64"><path d="M18 30V20a14 14 0 0 1 28 0V30" fill="none" stroke="#aeb9cc" stroke-width="7"/><rect x="11" y="28" width="42" height="32" rx="6" fill="#7b879c" stroke="#1a1f29" stroke-width="3"/><circle cx="32" cy="42" r="5" fill="#1a1f29"/><path d="M32 44V52" stroke="#1a1f29" stroke-width="5"/></svg>`,
};

// Caja reforzada en tres cuartos: frente, costado, tapa, esquineras, asa y emblema.
function crate(c) {
  const T = { basica: ['#f2f6fc', '#8f9bb0', '#3a4252', '#232936', '#12151d', '#bcd4ff'], campeon: ['#fff1b0', '#dc9c22', '#6f4406', '#4a1022', '#230610', '#ffb52e'], leyenda: ['#ffd2c8', '#e8344a', '#62101c', '#2a0d3e', '#12051f', '#ff3b4d'] }[c];
  const [hi, me, lo, f1, f2, gl] = T, n = 'c' + uid++;
  const corner = (x, y, sx, sy) => `<path transform="translate(${x} ${y}) scale(${sx} ${sy})" d="M0 0H34L27 9H11V26L0 34Z" fill="url(#${n}m)" stroke="#05060a" stroke-width="2"/><circle cx="${x + 8 * sx}" cy="${y + 8 * sy}" r="2.6" fill="${lo}" stroke="${hi}" stroke-width="1"/>`;
  const emblem = c === 'basica' ? `<path d="M0 -26Q4 -4 26 0Q4 4 0 26Q-4 4 -26 0Q-4 -4 0 -26Z" fill="${hi}" stroke="${lo}" stroke-width="2"/>` : `<path d="M-27 17L-31 -12L-14 1L0 -21L14 1L31 -12L27 17Z" fill="${hi}" stroke="${lo}" stroke-width="3" stroke-linejoin="round"/><path d="M-23 10H23" stroke="${me}" stroke-width="4"/>`;
  return `<svg viewBox="0 0 260 220"><defs><linearGradient id="${n}m" x2="0" y2="1"><stop offset="0" stop-color="${hi}"/><stop offset=".45" stop-color="${me}"/><stop offset="1" stop-color="${lo}"/></linearGradient>
  <linearGradient id="${n}f" x2="1" y2="1"><stop offset="0" stop-color="${f1}"/><stop offset="1" stop-color="${f2}"/></linearGradient>
  <filter id="${n}s" x="-40%" y="-40%" width="180%" height="180%"><feGaussianBlur stdDeviation="13"/></filter></defs>
  <path d="M28 70L190 70L238 46V168L190 206H28Z" fill="${gl}" opacity=".65" filter="url(#${n}s)"/>
  <path d="M86 40Q88 12 112 12H156Q180 12 180 36" fill="none" stroke="#05060a" stroke-width="18" stroke-linecap="round"/><path d="M86 40Q88 12 112 12H156Q180 12 180 36" fill="none" stroke="url(#${n}m)" stroke-width="12" stroke-linecap="round"/>
  <path d="M26 72L74 40H236L190 72Z" fill="${f1}" stroke="#05060a" stroke-width="4" stroke-linejoin="round"/><path d="M34 70L78 43H228L188 70Z" fill="none" stroke="url(#${n}m)" stroke-width="5"/><path d="M60 66L90 47H140L112 66Z" fill="#fff" opacity=".12"/>
  <path d="M190 72L236 40V166L190 206Z" fill="${f2}" stroke="#05060a" stroke-width="4" stroke-linejoin="round"/><path d="M196 80L230 55V160L196 192Z" fill="none" stroke="url(#${n}m)" stroke-width="6" opacity=".85"/><path d="M199 130L229 106" stroke="${gl}" stroke-width="3"/>
  <path d="M26 72H190V206H26Z" fill="url(#${n}f)" stroke="#05060a" stroke-width="4"/><path d="M26 104H190" stroke="#05060a" stroke-width="5"/><path d="M28 100H188" stroke="url(#${n}m)" stroke-width="4"/>
  <path d="M52 110V202M164 110V202" stroke="#000" stroke-opacity=".4" stroke-width="3"/><path d="M33 79H183V199H33Z" fill="none" stroke="url(#${n}m)" stroke-width="7"/><path d="M41 108H175V191H41Z" fill="none" stroke="${gl}" stroke-opacity=".55" stroke-width="2"/>
  ${corner(26, 72, 1, 1)}${corner(190, 72, -1, 1)}${corner(26, 206, 1, -1)}${corner(190, 206, -1, -1)}
  <path d="M92 88H124V116H92Z" fill="url(#${n}m)" stroke="#05060a" stroke-width="3"/><circle cx="108" cy="101" r="4.5" fill="#05060a"/><g transform="translate(108 152)">${emblem}</g></svg>`;
}

// Energía detrás del objeto: textura hecha con tools/ui/energia_tarjeta.py, una por rareza.
const energy = (c) => (c === 'comun' ? '' : `<img class="en" src="img/e_${c}.png">`);

function build() {
  document.querySelectorAll('[data-e]').forEach((e) => e.insertAdjacentHTML('afterbegin', energy(e.dataset.e)));
  document.querySelectorAll('[data-i]').forEach((e) => { const [k, a] = e.dataset.i.split(':'); e.innerHTML = ICON[k](a); });
  document.querySelectorAll('[data-bar]').forEach((e) => { const [p, c, f, s] = e.dataset.bar.split(','); e.innerHTML = barSVG(e.clientWidth, e.clientHeight, +p, c, f === '1', +(s || 10)); });
  document.querySelectorAll('[data-o]').forEach((e) => e.insertAdjacentHTML('afterbegin', circleSVG(e.offsetWidth, e.dataset.o)));
  document.querySelectorAll('[data-f]').forEach((e) => {
    const [kind, c, cut = 14, t = 3, glow = 0, tint = 0] = e.dataset.f.split(',');
    e.insertAdjacentHTML('afterbegin', frameSVG(e.offsetWidth, e.offsetHeight, { kind, c, cut: +cut, t: +t, glow: +glow, tint: +tint }));
  });
}
