// THE CITADEL'S ORNAMENT, DRAWN (2026-12-24): stained glass, stone inlay, tiled and painted pictures, carpets, as vector work in a browser's
// canvas; tools/make_art.py runs it and writes godot/citadel/data/art. Every picture is a function of (width, height) here: change it, run again.
//   gl_*  glass: colours with black leads            fl_*  inlay masks: red, green and blue are three stones laid into a fourth
//   pi_*  pictures in tile or paint: GOLD is one colour (#d9a520) and shines        rg_*  carpets
const TAU = Math.PI * 2, GOLD = '#d9a520';
const C = {cr: '#c4182c', sf: '#f27f14', go: '#f7c52a', gr: '#17964a', tq: '#12b3ad', bl: '#1c49c9', vi: '#7b2cbf', wh: '#fbf3e2', pk: '#f0559b', ink: '#07070c', nv: '#0d1c4f', mg: '#a3125f'};
const EIGHT = [C.cr, C.sf, C.go, C.gr, C.tq, C.bl, C.vi, C.wh];
function rng(s) { return () => { s = (Math.imul(s, 1664525) + 1013904223) >>> 0; return s / 4294967296; }; }
function hex(h) { return [1, 3, 5].map(i => parseInt(h.substr(i, 2), 16)); }
function mix(a, b, t) { const p = hex(a), q = hex(b); return '#' + p.map((v, i) => Math.round(v + (q[i] - v) * t).toString(16).padStart(2, '0')).join(''); }
function round_(t) { t = ((t % 1) + 1) % 1; const i = Math.floor(t * 8), f = t * 8 - i; return mix(EIGHT[i], EIGHT[(i + 1) % 8], f); }
function sym(g, n, f, off = 0) { for (let i = 0; i < n; i++) { g.save(); g.rotate(TAU * (i + off) / n); f(i); g.restore(); } }
function put(g, fill, lw, col) { if (fill) { g.fillStyle = fill; g.fill(); } if (lw) { g.lineWidth = lw; g.strokeStyle = col || C.ink; g.stroke(); } }
function circ(g, x, y, r) { g.beginPath(); g.arc(x, y, r, 0, TAU); }
function petal(g, r0, r1, w, k = 0.45) { const d = r1 - r0; g.beginPath(); g.moveTo(r0, 0); g.bezierCurveTo(r0 + d * k * 0.4, -w, r0 + d * (0.35 + k), -w, r1, 0); g.bezierCurveTo(r0 + d * (0.35 + k), w, r0 + d * k * 0.4, w, r0, 0); g.closePath(); }
function ogee(g, x, y0, w, h, foot = true) { g.beginPath(); g.moveTo(x - w, y0); g.lineTo(x - w, y0 - h * 0.45); g.bezierCurveTo(x - w * 1.02, y0 - h * 0.78, x - w * 0.12, y0 - h * 0.74, x, y0 - h); g.bezierCurveTo(x + w * 0.12, y0 - h * 0.74, x + w * 1.02, y0 - h * 0.78, x + w, y0 - h * 0.45); g.lineTo(x + w, y0); if (foot) g.closePath(); }
function star(g, n, r1, r2, turn = 0) { g.beginPath(); for (let i = 0; i < n * 2; i++) { const a = turn + TAU * i / (n * 2), r = i % 2 ? r2 : r1; g[i ? 'lineTo' : 'moveTo'](Math.cos(a) * r, Math.sin(a) * r); } g.closePath(); }
function poly(g, pts) { g.beginPath(); pts.forEach((p, i) => g[i ? 'lineTo' : 'moveTo'](p[0], p[1])); g.closePath(); }
function sector(g, r0, r1, a0, a1) { g.beginPath(); g.arc(0, 0, r1, a0, a1); g.arc(0, 0, r0, a1, a0, true); g.closePath(); }
function eye(g, x, y, r, cols, lw, lids = true) {      // an open eye, or an iris alone
  g.save(); g.translate(x, y);
  if (lids) { g.beginPath(); g.moveTo(-r * 1.9, 0); g.bezierCurveTo(-r * 0.8, -r * 1.35, r * 0.8, -r * 1.35, r * 1.9, 0); g.bezierCurveTo(r * 0.8, r * 1.35, -r * 0.8, r * 1.35, -r * 1.9, 0); g.closePath(); put(g, C.wh, lw); }
  circ(g, 0, 0, r * 0.92); put(g, cols[0], lw);
  sym(g, 24, i => { petal(g, r * 0.40, r * 0.90, r * 0.07); put(g, i % 2 ? cols[1] : cols[2], lw * 0.4); });
  circ(g, 0, 0, r * 0.42); put(g, C.ink, lw * 0.5); circ(g, r * 0.14, -r * 0.16, r * 0.10); put(g, C.wh);
  g.restore();
}
function steps(g, x, y, w, h, n, up = true) { g.beginPath(); g.moveTo(x - w, y); for (let i = 0; i < n; i++) { const a = w * (1 - i / n), b = y - h * (i + 1) / n * (up ? 1 : -1); g.lineTo(x - a, b); g.lineTo(x - w * (1 - (i + 1) / n), b); } for (let i = n - 1; i >= 0; i--) { const a = w * (1 - i / n), b = y - h * (i + 1) / n * (up ? 1 : -1); g.lineTo(x + w * (1 - (i + 1) / n), b); g.lineTo(x + a, b); g.lineTo(x + a, y - h * i / n * (up ? 1 : -1)); } g.closePath(); }
function chakana(g, x, y, r) { const q = r / 3; poly(g, [[-q, -3 * q], [q, -3 * q], [q, -2 * q], [2 * q, -2 * q], [2 * q, -q], [3 * q, -q], [3 * q, q], [2 * q, q], [2 * q, 2 * q], [q, 2 * q], [q, 3 * q], [-q, 3 * q], [-q, 2 * q], [-2 * q, 2 * q], [-2 * q, q], [-3 * q, q], [-3 * q, -q], [-2 * q, -q], [-2 * q, -2 * q], [-q, -2 * q]].map(p => [x + p[0], y + p[1]])); }
function waves(g, x0, x1, y, amp, len, n, gap, cols, lw) { for (let j = 0; j < n; j++) { g.beginPath(); for (let x = x0; x <= x1; x += 4) { const yy = y + j * gap + Math.sin(x / len * TAU + j * 0.5) * amp; g[x === x0 ? 'moveTo' : 'lineTo'](x, yy); } g.lineWidth = lw; g.strokeStyle = cols[j % cols.length]; g.stroke(); } }
// the pane's own unevenness, over everything that is not lead
function blown(g, w, h, seed, k = 0.30) {
  const s = document.createElement('canvas'); s.width = w / 10 | 0; s.height = h / 6 | 0; const q = s.getContext('2d'), r = rng(seed), d = q.createImageData(s.width, s.height);
  for (let i = 0; i < d.data.length; i += 4) { const v = 190 + r() * 65; d.data[i] = d.data[i + 1] = d.data[i + 2] = v; d.data[i + 3] = 255; } q.putImageData(d, 0, 0);
  g.save(); g.setTransform(1, 0, 0, 1, 0, 0); g.globalCompositeOperation = 'multiply'; g.globalAlpha = k * 2; g.imageSmoothingEnabled = true; g.imageSmoothingQuality = 'high'; g.drawImage(s, 0, 0, w, h); g.restore();
}
// a flower on its own: n petals in rings of colours
function bloom(g, x, y, r, n, cols, lw, turn = 0) { g.save(); g.translate(x, y); g.rotate(turn); cols.forEach((c, k) => { const q = 1 - k / (cols.length + 0.6); sym(g, n, () => { petal(g, r * 0.1, r * q, r * q * 1.5 / n * 1.25); put(g, c, lw); }, k * 0.5); }); circ(g, 0, 0, r * 0.17); put(g, C.go, lw); g.restore(); }
function vine(g, x0, y0, x1, y1, amp, turns, col, lw, each) { const n = turns * 24, dx = x1 - x0, dy = y1 - y0, L = Math.hypot(dx, dy), nx = -dy / L, ny = dx / L; g.beginPath(); for (let i = 0; i <= n; i++) { const t = i / n, s = Math.sin(t * turns * TAU) * amp; g[i ? 'lineTo' : 'moveTo'](x0 + dx * t + nx * s, y0 + dy * t + ny * s); } g.lineWidth = lw; g.strokeStyle = col; g.stroke(); for (let i = 0; i < turns * 2; i++) { const t = (i + 0.5) / (turns * 2), s = (i % 2 ? -1 : 1) * amp; each(x0 + dx * t + nx * s, y0 + dy * t + ny * s, i, i % 2 ? -1 : 1); } }
function fret(g, x, y, w, h, col, col2, n) {      // the stepped spiral of the Andes: n of them along w
  g.fillStyle = col2; g.fillRect(x, y, w, h); const s = w / n, u = h / 7; g.fillStyle = col;
  for (let i = 0; i < n; i++) { const X = x + i * s; const k = s / 8;
    [[0, 6, 8, 1], [0, 0, 1, 7], [1, 0, 5, 1], [5, 1, 1, 4], [2, 4, 3, 1], [2, 2, 1, 2], [6, 5, 1, 1], [7, 4, 1, 2]].forEach(q => g.fillRect(X + q[0] * k, y + q[1] * u, q[2] * k + 0.6, q[3] * u + 0.6)); }
}
const A = {};

// ------------------------------------------------------------------ glass
A.gl_wheel = [1536, 1536, (g, W) => {
  const R = W / 2, L = W / 1024 * 5; g.fillStyle = C.ink; g.fillRect(0, 0, W, W); g.translate(R, R); const r = R * 0.985;
  circ(g, 0, 0, r); put(g, C.nv, L * 2);
  sym(g, 48, i => { circ(g, r * 0.945, 0, r * 0.046); put(g, round_(i / 48 + 0.02), L); circ(g, r * 0.945, 0, r * 0.018); put(g, C.wh, L * 0.6); });
  sym(g, 48, i => { sector(g, r * 0.862, r * 0.892, -TAU / 100, TAU / 100); put(g, i % 2 ? C.go : C.cr, L * 0.7); }, 0.5);
  sym(g, 32, i => { petal(g, r * 0.70, r * 0.865, r * 0.066, 0.2); put(g, round_(i / 32 + 0.5), L); petal(g, r * 0.735, r * 0.835, r * 0.032, 0.2); put(g, mix(round_(i / 32), C.wh, 0.45), L * 0.7); });
  sym(g, 8, i => { const c = EIGHT[i], b = c === C.wh ? C.pk : c;      // the eight houses, each an arch in an arch in an arch
    g.rotate(TAU / 4 + TAU / 16);
    for (let k = 0; k < 7; k++) { const q = 1 - k * 0.135; ogee(g, 0, -r * (0.255 + 0.025 * k), r * 0.222 * q * (1 - 0.04 * k), r * 0.455 * q); put(g, k % 2 ? mix(b, C.ink, 0.38) : mix(b, C.wh, 0.06 + 0.10 * k), L * 0.8); }
    g.save(); g.translate(0, -r * 0.415); const q = r * 0.052;
    if (i === 0) eye(g, 0, 0, q * 0.8, [C.go, C.cr, C.sf], L * 0.5);
    if (i === 1) { for (let k = 0; k < 4; k++) { g.beginPath(); g.moveTo(-q, q - k * q * 0.6); g.lineTo(q, q - k * q * 0.6); g.lineWidth = L * 1.6; g.strokeStyle = C.wh; g.stroke(); } }
    if (i === 2) { star(g, 12, q * 1.3, q * 0.6); put(g, C.wh, L * 0.5); }
    if (i === 3) { g.rotate(-TAU / 4); petal(g, -q * 1.3, q * 1.4, q * 0.75); put(g, C.wh, L * 0.5); }
    if (i === 4) { circ(g, 0, 0, q); put(g, C.pk, L * 0.5); circ(g, q * 0.2, -q * 0.2, q * 0.55); put(g, C.wh, L * 0.4); }
    if (i === 5) { circ(g, 0, 0, q); put(g, C.wh, L * 0.5); circ(g, q * 0.45, -q * 0.2, q * 0.85); put(g, C.bl, 0); }
    if (i === 6) { poly(g, [[-q * .3, -q * 1.3], [q * .7, -q * 1.3], [q * .1, -q * .2], [q * .8, -q * .2], [-q * .5, q * 1.4], [-q * .1, q * .2], [-q * .8, q * .2]]); put(g, C.go, L * 0.5); }
    if (i === 7) bloom(g, 0, 0, q * 1.3, 6, [C.wh, C.go], L * 0.4);
    g.restore(); });
  sym(g, 8, () => { g.beginPath(); g.rect(r * 0.2, -r * 0.016, r * 0.70, r * 0.032); put(g, C.go, L); [0.32, 0.5, 0.68].forEach(q => { circ(g, r * q, 0, r * 0.034); put(g, C.cr, L); circ(g, r * q, 0, r * 0.014); put(g, C.go, L * 0.5); }); });
  circ(g, 0, 0, r * 0.255); put(g, C.vi, L * 1.4);
  sym(g, 16, i => { petal(g, r * 0.07, r * 0.25, r * 0.045); put(g, i % 2 ? C.pk : C.wh, L); }); sym(g, 16, i => { petal(g, r * 0.05, r * 0.18, r * 0.03); put(g, i % 2 ? C.sf : C.go, L * 0.7); }, 0.5);
  eye(g, 0, 0, r * 0.085, [C.tq, C.go, C.bl], L * 0.8, false); blown(g, W, W, 7);
}];
function rose(cols, seed) { return (g, W) => {      // a sixteen-pointed star that unfolds
  const R = W / 2, L = W / 1024 * 6; g.fillStyle = C.ink; g.fillRect(0, 0, W, W); g.translate(R, R); const r = R * 0.98; circ(g, 0, 0, r); put(g, cols[3], L * 2);
  sym(g, 16, i => { circ(g, r * 0.90, 0, r * 0.075); put(g, cols[i % 2], L); circ(g, r * 0.90, 0, r * 0.03); put(g, C.wh, L * 0.6); }, 0.5);
  sym(g, 16, i => { petal(g, r * 0.35, r * 0.99, r * 0.13); put(g, cols[(i + 1) % 2 + 1], L); petal(g, r * 0.42, r * 0.88, r * 0.07); put(g, mix(cols[i % 2], C.wh, 0.3), L * 0.8); });
  star(g, 16, r * 0.60, r * 0.44, TAU / 32); put(g, cols[2], L); star(g, 8, r * 0.47, r * 0.33); put(g, cols[0], L); star(g, 8, r * 0.36, r * 0.25, TAU / 16); put(g, cols[1], L);
  sym(g, 8, i => { petal(g, r * 0.05, r * 0.27, r * 0.07); put(g, i % 2 ? C.wh : C.go, L * 0.8); }); circ(g, 0, 0, r * 0.075); put(g, cols[3], L); blown(g, W, W, seed); }; }
A.gl_rose_warm = [1024, 1024, rose([C.cr, C.sf, C.go, C.vi], 11)];
A.gl_rose_cool = [1024, 1024, rose([C.bl, C.tq, C.gr, C.nv], 12)];
A.gl_river = [512, 1024, (g, W, H) => {      // the river between two hills, a sun of petals over it
  const L = 5; g.fillStyle = C.bl; g.fillRect(0, 0, W, H); for (let k = 9; k > 0; k--) { circ(g, W / 2, H * 0.27, 26 + k * 34); put(g, k % 2 ? mix(C.sf, C.cr, k / 9) : mix(C.go, C.pk, k / 9), L); }
  g.save(); g.translate(W / 2, H * 0.27); sym(g, 16, i => { petal(g, 30, 118, 17); put(g, i % 2 ? C.go : C.wh, L); }); eye(g, 0, 0, 36, [C.cr, C.go, C.sf], 3, false); g.restore();
  for (let k = 0; k < 6; k++) { steps(g, W * 0.12, H * (0.66 + k * 0.035), W * (0.52 - k * 0.07), H * (0.24 - k * 0.032), 5); put(g, [C.vi, C.gr, C.go, C.tq, C.pk, C.wh][k], L); steps(g, W * 0.88, H * (0.70 + k * 0.035), W * (0.52 - k * 0.07), H * (0.24 - k * 0.032), 5); put(g, [C.mg, C.tq, C.sf, C.gr, C.go, C.wh][k], L); }
  for (let k = 0; k < 11; k++) { g.beginPath(); const w = 14 + k * 1.5; const X = t => W / 2 + Math.sin(t * 7.5) * (30 + 90 * t) + (k - 5) * (4 + 34 * t); for (let j = 0; j <= 50; j++) { const t = j / 50; g[j ? 'lineTo' : 'moveTo'](X(t), H * (0.50 + 0.5 * t)); } for (let j = 50; j >= 0; j--) { const t = j / 50; g.lineTo(X(t) + 4 + 34 * t, H * (0.50 + 0.5 * t)); } g.closePath(); put(g, [C.bl, C.tq, C.wh, C.tq, C.nv, C.tq][k % 6], L * 0.8); }
  blown(g, W, H, 21); }];
A.gl_tree = [512, 1024, (g, W, H) => {      // a tree that bears a different fruit on every bough, two birds
  const L = 5; for (let y = 0; y < 12; y++) for (let x = -1; x < 7; x++) { const c = [C.nv, C.bl, mix(C.bl, C.vi, .5), C.vi][(x * 3 + y * 5) & 3]; poly(g, [[x * 85 + (y % 2) * 42, y * 88], [x * 85 + 42 + (y % 2) * 42, y * 88 - 60], [x * 85 + 85 + (y % 2) * 42, y * 88], [x * 85 + 42 + (y % 2) * 42, y * 88 + 60]]); put(g, c, 3); }
  g.beginPath(); g.moveTo(W * .40, H); g.bezierCurveTo(W * .47, H * .8, W * .44, H * .6, W * .48, H * .16); g.lineTo(W * .52, H * .16); g.bezierCurveTo(W * .56, H * .6, W * .53, H * .8, W * .60, H); g.closePath(); put(g, C.sf, L);
  for (let k = 0; k < 7; k++) for (const s of [-1, 1]) { const y = H * (0.80 - k * 0.095), w = W * (0.40 - k * 0.028); g.beginPath(); g.moveTo(W / 2, y); g.bezierCurveTo(W / 2 + s * w * .5, y + 26, W / 2 + s * w, y - 4, W / 2 + s * w, y - 58); g.lineWidth = 15; g.strokeStyle = C.ink; g.stroke(); g.lineWidth = 8; g.strokeStyle = C.go; g.stroke();
    for (let j = 0; j < 3; j++) { g.save(); g.translate(W / 2 + s * w * (0.36 + j * 0.24), y + 6 - j * 7); g.rotate((s > 0 ? -0.9 : -2.2) + j * 0.25 * s); petal(g, 4, 62, 16); put(g, j % 2 ? C.gr : C.tq, 4); g.restore(); }
    if (k % 2) bloom(g, W / 2 + s * w, y - 64, 30, 8, [round_(k / 7 + (s > 0 ? .4 : 0)), C.wh], 3.5); else { circ(g, W / 2 + s * w, y - 66, 24); put(g, round_(k / 7 + (s > 0 ? .5 : .1)), 4); circ(g, W / 2 + s * w - 7, y - 74, 7); put(g, C.wh); } }
  bloom(g, W / 2, H * 0.12, 66, 12, [C.cr, C.go, C.wh], 4);
  for (const s of [-1, 1]) { g.save(); g.translate(W / 2 + s * 118, H * 0.895); g.scale(s, 1); g.beginPath(); g.moveTo(-52, -34); g.bezierCurveTo(-20, -70, 40, -40, 60, 40); g.bezierCurveTo(30, 60, -30, 40, -34, -10); g.closePath(); put(g, C.tq, 4); for (let j = 0; j < 4; j++) { g.save(); g.translate(40, 20); g.rotate(0.55 + j * 0.28); petal(g, 0, 105 - j * 10, 13); put(g, [C.cr, C.go, C.pk, C.vi][j], 3.5); g.restore(); } eye(g, -34, -34, 8, [C.go, C.cr, C.sf], 2, false); g.restore(); }
  blown(g, W, H, 22); }];
A.gl_flame = [512, 1024, (g, W, H) => {      // a flame of eyes on a stepped altar
  const L = 5; for (let k = 0; k < 26; k++) { g.fillStyle = k % 2 ? mix(C.vi, C.nv, k / 26) : mix(C.mg, C.nv, k / 26); g.beginPath(); g.moveTo(W / 2, H * 0.52); const a = TAU * k / 26; g.arc(W / 2, H * .52, H, a, a + TAU / 26 + .002); g.closePath(); g.fill(); g.lineWidth = 3; g.strokeStyle = C.ink; g.stroke(); }
  for (let k = 0; k < 8; k++) { const q = 1 - k * 0.112; g.beginPath(); g.moveTo(W / 2, H * (0.77 - 0.71 * q)); g.bezierCurveTo(W / 2 + 60 * q, H * (0.77 - .42 * q), W / 2 + 235 * q, H * (0.77 - .30 * q), W / 2 + 120 * q, H * 0.77); g.lineTo(W / 2 - 120 * q, H * 0.77); g.bezierCurveTo(W / 2 - 235 * q, H * (0.77 - .30 * q), W / 2 - 20 * q, H * (0.77 - .36 * q), W / 2, H * (0.77 - 0.71 * q)); g.closePath(); put(g, [C.cr, C.sf, C.go, C.wh, C.tq, C.bl, C.vi, C.pk][k], L); }
  eye(g, W / 2, H * 0.62, 46, [C.go, C.cr, C.sf], 4); eye(g, W / 2, H * 0.47, 26, [C.tq, C.go, C.gr], 3); eye(g, W / 2, H * 0.385, 14, [C.pk, C.vi, C.cr], 2.4);
  for (let k = 0; k < 5; k++) { g.beginPath(); g.rect(W / 2 - 100 - k * 34, H * (0.77 + k * 0.046), 200 + k * 68, H * 0.046); put(g, k % 2 ? C.tq : C.go, L); for (let j = 0; j < 5 + k; j++) { chakana(g, W / 2 + (j - (4 + k) / 2) * 38, H * (0.793 + k * 0.046), 15); put(g, k % 2 ? C.wh : C.cr, 3); } } blown(g, W, H, 23); }];
A.gl_orosi = [512, 512, (g, W) => {      // the sashes' star and cross, for any window: repeats
  const S = W / 2, L = 7; g.fillStyle = C.ink; g.fillRect(0, 0, W, W); const cs = [C.cr, C.bl, C.go, C.gr, C.tq, C.pk, C.sf, C.vi];
  for (let y = -1; y < 3; y++) for (let x = -1; x < 3; x++) { g.save(); g.translate(x * S, y * S); const k = ((x + 4) % 2) * 2 + (y + 4) % 2; star(g, 8, S * .5, S * .36, TAU / 16 * 0); put(g, cs[k], L); star(g, 8, S * .30, S * .21); put(g, C.wh, L * .8); star(g, 8, S * .16, S * .11); put(g, cs[(k + 3) % 8], L * .6); g.restore();
    g.save(); g.translate((x + .5) * S, (y + .5) * S); poly(g, [[0, -S * .34], [S * .10, -S * .10], [S * .34, 0], [S * .10, S * .10], [0, S * .34], [-S * .10, S * .10], [-S * .34, 0], [-S * .10, -S * .10]]); put(g, cs[(k + 4) % 8], L); circ(g, 0, 0, S * .06); put(g, C.go, L * .6); g.restore(); } blown(g, W, W, 24, .15); }];

// ------------------------------------------------------------------ inlay (red, green, blue: three stones; black: the fourth)
const K = ['#ff0000', '#00ff00', '#0000ff', '#000000'];
A.fl_hall = [1536, 2112, (g, W, H) => {      // 32 by 44 m, the door at the top: a river that parts round the place where one stands
  const m = W / 32; g.fillStyle = K[3]; g.fillRect(0, 0, W, H);
  const cx = W / 2, isle = 29 * m; const half = y => { const d = (isle - y) / m, L = d > 0 ? 10 : 6.6; return 1.3 * m + (Math.abs(d) < L ? Math.pow(Math.cos(Math.min(1, Math.abs(d) / L) * TAU / 4), 1.5) * 4.6 * m : 0); };
  const N = 9; for (const s of [-1, 1]) for (let k = 0; k < N; k++) { g.beginPath(); const X = (y, q) => { const h = half(y), w = 1.65 * m; const base = h > 1.32 * m ? h - 1.3 * m : 0; return cx + s * (base + w * q) + Math.sin(y / m * 0.85) * 0.55 * m * (1 - Math.min(1, base / (2 * m)) * .6); };
    const q0 = k / N, q1 = (k + 1) / N; for (let y = 0; y <= H - 8.6 * m; y += 8) g[y ? 'lineTo' : 'moveTo'](X(y, q0), y); for (let y = H - 8.6 * m; y >= 0; y -= 8) g.lineTo(X(y, q1) + 1, y); g.closePath(); g.fillStyle = [K[1], K[1], K[2], K[1], K[3], K[1], K[0], K[1], K[2]][k]; g.fill(); }
  const bank = (y, s) => { const h = half(y), b0 = h > 1.32 * m ? h - 1.3 * m : 0; return cx + s * (b0 - .02 * m) + Math.sin(y / m * 0.85) * 0.55 * m * (1 - Math.min(1, b0 / (2 * m)) * .6); };      // the island is white: the wheel's light falls on it at noon
  g.beginPath(); const ya = isle - 9.7 * m, yb = H - 8.6 * m; for (let y = ya; y <= yb; y += 6) g[y === ya ? 'moveTo' : 'lineTo'](bank(y, -1), y); for (let y = yb; y >= ya; y -= 6) g.lineTo(bank(y, 1), y); g.closePath(); g.fillStyle = K[0]; g.fill();
  g.save(); g.translate(cx, isle); [[3.95, 3], [3.83, 0], [2.72, 2], [2.62, 0], [1.46, 3], [1.36, 0]].forEach(q => { circ(g, 0, 0, q[0] * m); g.fillStyle = K[q[1]]; g.fill(); });      // a circle round him thrice
  sym(g, 8, () => { petal(g, .52 * m, 1.22 * m, .15 * m); g.fillStyle = K[1]; g.fill(); }); sym(g, 32, i => { circ(g, 3.28 * m, 0, .055 * m); g.fillStyle = K[i % 4 ? 3 : 2]; g.fill(); }); g.restore();
  for (const s of [-1, 1]) { for (let y = 0; y < 5; y++) { const yy = (4.4 + y * 8.8) * m; for (let j = 0; j < 4; j++) { g.save(); g.translate(cx + s * 7.4 * m, yy + (j - 1.5) * 2.1 * m); if (Math.abs(yy + (j - 1.5) * 2.1 * m - isle) > 5 * m || true) { star(g, 8, 0.95 * m, .66 * m); g.fillStyle = K[0]; g.fill(); star(g, 8, .62 * m, .43 * m); g.fillStyle = K[3]; g.fill(); star(g, 8, .42 * m, .24 * m); g.fillStyle = K[2]; g.fill(); } g.restore(); } }
    fret2(g, cx + s * 9.35 * m, 0, .7 * m, H, s, m); for (let y = 0; y < 21; y++) for (let x = 0; x < 2; x++) { if ((x + y) % 2) { chakana(g, cx + s * (12 + x * 2.1) * m, (1.05 + y * 2.1) * m, .92 * m); g.fillStyle = K[0]; g.fill(); chakana(g, cx + s * (12 + x * 2.1) * m, (1.05 + y * 2.1) * m, .42 * m); g.fillStyle = K[1]; g.fill(); } else { circ(g, cx + s * (12 + x * 2.1) * m, (1.05 + y * 2.1) * m, .5 * m); g.fillStyle = K[2]; g.fill(); circ(g, cx + s * (12 + x * 2.1) * m, (1.05 + y * 2.1) * m, .34 * m); g.fillStyle = K[3]; g.fill(); } } }
}];
function fret2(g, x, y, w, h, s, m) { g.fillStyle = K[0]; g.fillRect(x - w / 2, y, w, h); const p = 1.4 * m; for (let i = 0; i * p < h; i++) { const Y = y + i * p; g.fillStyle = K[3]; const u = w / 8; [[1, 0, 6, .9], [1, .9, 1, 2.4], [2, 2.4, 3, .9], [4, 1.8, 1, 1.0], [6, .9, 1, 4.6], [1, 4.6, 6, .9], [1, 5.5, 1, .9]].forEach(q => g.fillRect(x - w / 2 + q[0] * u, Y + q[1] * p / 7, q[2] * u, q[3] * p / 7)); } }
A.fl_rose = [1024, 1024, (g, W) => {      // a turning rose: every ring a step on from the last
  const R = W / 2; g.fillStyle = K[3]; g.fillRect(0, 0, W, W); g.translate(R, R); const n = 24; for (let k = 0; k < 11; k++) { const r1 = R * .97 * Math.pow(.80, k), r0 = r1 * .80; sym(g, n, i => { poly(g, [[r1, 0], [Math.cos(TAU / n * .5) * r0 * 1.12, Math.sin(TAU / n * .5) * r0 * 1.12], [Math.cos(TAU / n) * r1 * 0.80, Math.sin(TAU / n) * r1 * 0.80], [Math.cos(TAU / n * .5) * r0 * .86, Math.sin(TAU / n * .5) * r0 * .86]]); g.fillStyle = K[[0, 1, 0, 2][(i + k) % 4]]; g.fill(); }, k * .5); }
  circ(g, 0, 0, R * .085); g.fillStyle = K[3]; g.fill(); circ(g, 0, 0, R * .06); g.fillStyle = K[2]; g.fill(); g.lineWidth = R * .022; g.strokeStyle = K[0]; circ(g, 0, 0, R * .985); g.stroke(); }];
A.fl_star = [512, 512, (g, W) => { const S = W / 2; g.fillStyle = K[3]; g.fillRect(0, 0, W, W); for (let y = -1; y < 3; y++) for (let x = -1; x < 3; x++) { g.save(); g.translate(x * S, y * S); star(g, 8, S * .46, S * .33); g.fillStyle = K[0]; g.fill(); star(g, 8, S * .36, S * .25); g.fillStyle = K[3]; g.fill(); star(g, 8, S * .22, S * .14); g.fillStyle = K[1]; g.fill(); g.restore(); g.save(); g.translate((x + .5) * S, (y + .5) * S); chakana(g, 0, 0, S * .17); g.fillStyle = K[2]; g.fill(); g.restore(); } }];
A.fl_wave = [512, 512, (g, W) => { g.fillStyle = K[3]; g.fillRect(0, 0, W, W); for (let j = -2; j < 18; j++) { g.beginPath(); for (let x = 0; x <= W; x += 4) { const y = j * 32 + Math.sin(x / W * TAU) * 26 + Math.sin(x / W * TAU * 2) * 8; g[x ? 'lineTo' : 'moveTo'](x, y); } g.lineWidth = 16; g.strokeStyle = K[0]; g.stroke(); } }];
A.fl_chak = [512, 512, (g, W) => { const S = W / 2; g.fillStyle = K[3]; g.fillRect(0, 0, W, W); for (let y = -1; y < 3; y++) for (let x = -1; x < 3; x++) for (const o of [0, .5]) { chakana(g, (x + o) * S, (y + o) * S, S * .33); g.fillStyle = o ? K[0] : K[1]; g.fill(); chakana(g, (x + o) * S, (y + o) * S, S * .21); g.fillStyle = K[3]; g.fill(); chakana(g, (x + o) * S, (y + o) * S, S * .11); g.fillStyle = o ? K[2] : K[0]; g.fill(); } }];

// ------------------------------------------------------------------ pictures in tile and in paint
A.pi_peacock = [2304, 1365, (g, W, H) => {      // the hollow behind the throne, wall to wall (12.66 m round by 7.5): a tail with an eye for every subject, risen out of the river
  const m = W / 12.66, ox = W / 2, oy = H - 2.35 * m, n = 44, GR = 1.150; g.fillStyle = '#070d2c'; g.fillRect(0, 0, W, H); g.save(); g.translate(ox, oy);
  for (let i = 0; i < 528; i++) { const a = TAU * i / 528; g.beginPath(); g.moveTo(Math.cos(a) * m * .8, Math.sin(a) * m * .8); g.lineTo(Math.cos(a) * 9.4 * m, Math.sin(a) * 9.4 * m); g.lineWidth = i % 4 ? 1.6 : 3.4; g.strokeStyle = i % 4 ? ['#0d5a63', '#11456f', '#0d5a63'][i % 4 - 1] : '#a47a18'; g.stroke(); }
  const ST = [C.cr, C.cr, C.cr, C.cr, C.sf, C.go, C.gr, C.tq, C.bl, C.vi, C.mg], at = t => { t = Math.max(0, Math.min(ST.length - 1.001, t)); const i = Math.floor(t); return mix(ST[i], ST[i + 1], t - i); };
  for (let k = 20; k >= 0; k--) { const r = .62 * m * Math.pow(GR, k), w = r * Math.tan(TAU / n / 2) * 1.10, main = at(k / 20 * (ST.length - 1)), opp = at((k / 20 * (ST.length - 1) + 4.6) % (ST.length - 1));
    for (let i = 0; i < n; i++) { const a = TAU * (i + (k % 2) * .5) / n; if (Math.sin(a) * r > 1.9 * m || Math.abs(Math.cos(a) * r) > W / 2 + w * 2 || Math.sin(a) * r < -oy - w * 2) continue; g.save(); g.rotate(a); g.translate(r, 0);
      for (const s of [-1, 1]) for (let j = 0; j < 9; j++) { g.beginPath(); g.moveTo(-w * (3.0 - j * .26), 0); g.quadraticCurveTo(-w * (1.9 - j * .24), s * w * .42, -w * (1.15 - j * .235), s * w * (1.0 - Math.abs(j - 5) * .02)); g.lineWidth = Math.max(1.4, w * .045); g.strokeStyle = j % 3 === 0 ? GOLD : mix(main, '#06302c', j % 3 === 1 ? .35 : .6); g.stroke(); }
      const el = (x, rx, ry, c, l) => { g.beginPath(); g.ellipse(w * x, 0, w * rx, w * ry, 0, 0, TAU); put(g, c, l ? Math.max(1.6, w * l) : 0, GOLD); };
      const heart = (x, q) => { g.beginPath(); g.moveTo(w * (x - q), 0); g.bezierCurveTo(w * (x - q * .55), w * q * .95, w * (x + q * .75), w * q * 1.05, w * (x + q * .9), w * q * .34); g.quadraticCurveTo(w * (x + q * .72), w * q * .10, w * (x + q * .42), 0); g.quadraticCurveTo(w * (x + q * .72), -w * q * .10, w * (x + q * .9), -w * q * .34); g.bezierCurveTo(w * (x + q * .75), -w * q * 1.05, w * (x - q * .55), -w * q * .95, w * (x - q), 0); g.closePath(); };
      el(.02, 1.20, .98, mix(main, '#041018', .45), .07); el(.05, 1.02, .82, main, 0); el(.08, .84, .67, '#fbf0d2', 0); el(.09, .78, .62, opp, .05); el(.12, .58, .46, C.tq, 0); heart(.12, .44); put(g, C.bl); heart(.16, .30); put(g, '#05050c'); circ(g, w * .26, -w * .13, w * .055); put(g, '#fff'); g.restore(); } }
  sym(g, 48, i => { petal(g, .20 * m, 1.02 * m, .055 * m); put(g, i % 2 ? GOLD : C.cr); }); circ(g, 0, 0, .34 * m); put(g, GOLD); circ(g, 0, 0, .25 * m); put(g, C.cr); g.restore();
  for (let k = 0; k < 9; k++) { g.beginPath(); for (let x = 0; x <= W; x += 6) { const y = H - (1.18 - k * .125) * m + Math.sin(x / W * TAU * 7 + k * .9) * .075 * m; g[x ? 'lineTo' : 'moveTo'](x, y); } g.lineTo(W, H); g.lineTo(0, H); g.closePath(); put(g, [C.bl, C.wh, C.tq, C.nv, C.tq, C.wh, C.bl, C.tq, C.nv][k], 3.4, GOLD); }
  fret(g, 0, 0, W, .30 * m, GOLD, C.nv, 34); }];
function mandala(cols, seed) { return (g, W) => { const R = W / 2; g.fillStyle = cols[0]; g.fillRect(0, 0, W, W); g.translate(R, R); const r = rng(seed);
  for (const s of [0, 1, 2, 3]) { g.save(); g.rotate(TAU * s / 4 + TAU / 8); for (let k = 5; k > 0; k--) { circ(g, R * 1.41, 0, R * .11 * k); put(g, cols[(k + 1) % cols.length], 5, GOLD); } g.restore(); }
  const rings = 9; for (let k = 0; k < rings; k++) { const r1 = R * .975 * (1 - k / (rings + .6)), n = [32, 32, 24, 24, 16, 16, 12, 8, 8][k], r0 = r1 * (k > 6 ? .1 : .70); sym(g, n, i => { const w = r1 * Math.PI / n * .98; if (k % 3 === 1) { ogeeOut(g, r0, r1, w); } else petal(g, r0, r1, w, k % 2 ? .25 : .5); put(g, mix(cols[(k * 2 + 1) % cols.length], cols[(k * 2 + 2) % cols.length], (i % 2) * .8), 4, GOLD); const q = .55; petal(g, r0 + (r1 - r0) * .25, r1 - (r1 - r0) * .16, w * q); put(g, cols[(k * 2 + 3 + i % 2) % cols.length], 2.4, GOLD); circ(g, r1 - (r1 - r0) * .34, 0, w * .2); put(g, i % 2 ? C.wh : GOLD); }, k * .5); }
  eye(g, 0, 0, R * .075, [cols[2], GOLD, cols[4 % cols.length]], 3, false); }; }
function ogeeOut(g, r0, r1, w) { const d = r1 - r0; g.beginPath(); g.moveTo(r0, -w * .7); g.lineTo(r0 + d * .5, -w); g.bezierCurveTo(r0 + d * .8, -w, r0 + d * .78, -w * .1, r1, 0); g.bezierCurveTo(r0 + d * .78, w * .1, r0 + d * .8, w, r0 + d * .5, w); g.lineTo(r0, w * .7); g.closePath(); }
A.pi_mand_dawn = [1024, 1024, mandala([C.nv, C.cr, C.sf, C.pk, C.go, C.mg, C.vi], 3)];
A.pi_mand_deep = [1024, 1024, mandala([C.nv, C.tq, C.bl, C.wh, C.gr, C.vi, C.tq], 4)];
A.pi_mand_ink = [1024, 1024, mandala(['#0b0b0f', C.wh, '#0b0b0f', C.wh, '#16161c', C.wh], 5)];
A.pi_vase = [512, 1024, (g, W, H) => {      // a vase whose flowers have flowers
  g.fillStyle = '#f3e6c8'; g.fillRect(0, 0, W, H); const r = rng(5); vine(g, 40, H - 40, 40, 40, 14, 9, C.tq, 4, (x, y, i, s) => bloom(g, x, y, 11, 6, [round_(i / 18)], 1.5)); vine(g, W - 40, H - 40, W - 40, 40, -14, 9, C.tq, 4, (x, y, i) => bloom(g, x, y, 11, 6, [round_(i / 18 + .5)], 1.5));
  const stem = (x, y, b, c, rr, n) => { g.beginPath(); g.moveTo(W / 2 + b * .15, H * .70); g.bezierCurveTo(W / 2 + b * .2, H * .55, x - b * .1, y + 120, x, y); g.lineWidth = 6; g.strokeStyle = C.gr; g.stroke(); for (let j = 1; j < 5; j++) { const t = j / 5.5, px = W / 2 + b * .15 + (x - W / 2 - b * .15) * t * t, py = H * .70 + (y - H * .70) * t; g.save(); g.translate(px, py); g.rotate(-TAU / 4 + (j % 2 ? 1 : -1) * 1.0); petal(g, 0, 58, 13); put(g, j % 2 ? C.gr : C.tq, 2.5, GOLD); g.restore(); } bloom(g, x, y, rr, n, c, 2.4); };
  stem(W * .5, H * .16, 0, [C.cr, C.pk, C.go, C.wh], 88, 12); stem(W * .25, H * .28, -130, [C.bl, C.tq, C.wh], 62, 8); stem(W * .75, H * .28, 130, [C.vi, C.pk, C.wh], 62, 8); stem(W * .20, H * .46, -170, [C.sf, C.go, C.cr], 52, 10); stem(W * .80, H * .46, 170, [C.sf, C.cr, C.go], 52, 10); stem(W * .39, H * .40, -60, [C.mg, C.sf, C.wh], 44, 7); stem(W * .61, H * .40, 60, [C.tq, C.bl, C.go], 44, 7);
  g.beginPath(); g.moveTo(W * .42, H * .66); g.bezierCurveTo(W * .46, H * .71, W * .26, H * .72, W * .27, H * .80); g.bezierCurveTo(W * .28, H * .88, W * .43, H * .87, W * .42, H * .91); g.lineTo(W * .58, H * .91); g.bezierCurveTo(W * .57, H * .87, W * .72, H * .88, W * .73, H * .80); g.bezierCurveTo(W * .74, H * .72, W * .54, H * .71, W * .58, H * .66); g.closePath(); put(g, C.bl, 6, GOLD); g.save(); g.clip(); waves(g, 0, W, H * .74, 7, 64, 4, 18, [C.wh, C.tq], 6); eye(g, W / 2, H * .815, 30, [C.go, C.cr, C.sf], 2.5); g.restore(); steps(g, W / 2, H * .955, W * .22, H * .045, 3); put(g, C.cr, 4, GOLD); }];
A.pi_mount = [1024, 512, (g, W, H) => {      // the mountains, stepped, with the sun in them and the river out of them
  for (let k = 0; k < 14; k++) { circ(g, W / 2, H * .46, 760 - k * 52); put(g, round_(k / 14 + .55)); } sym2(g, W / 2, H * .46, 32, i => { petal(g, 58, 118, 10); put(g, i % 2 ? GOLD : C.wh); }); g.save(); g.translate(W / 2, H * .46); circ(g, 0, 0, 58); put(g, GOLD); eye(g, 0, 0, 38, [C.cr, C.go, C.sf], 2); g.restore();
  for (let j = 0; j < 4; j++) for (const s of [-1, 1]) for (let k = 0; k < 5; k++) { steps(g, W / 2 + s * (150 + j * 118), H * (.86 + j * .035), 150 - k * 28 - j * 6, H * (.50 - j * .065) - k * 34, 6); put(g, [C.nv, C.vi, C.tq, C.gr, C.wh][(k + j) % 5], 3, GOLD); }
  for (let k = 0; k < 7; k++) { g.beginPath(); for (let x = 0; x <= W; x += 6) { const y = H * (.83 + k * .028) + Math.sin(x / W * TAU * 6 + k) * 6; g[x ? 'lineTo' : 'moveTo'](x, y); } g.lineTo(W, H); g.lineTo(0, H); g.closePath(); put(g, [C.bl, C.wh, C.tq, C.bl, C.wh, C.tq, C.nv][k], 2.4, GOLD); } }];
function sym2(g, x, y, n, f) { g.save(); g.translate(x, y); sym(g, n, f); g.restore(); }
A.pi_glypt = [1024, 512, (g, W, H) => {      // the armoured beasts in procession, each with a garden on its back
  g.fillStyle = '#e9c46a'; g.fillRect(0, 0, W, H); for (let k = 0; k < 40; k++) { bloom(g, (k * 137) % W, (k * 61) % (H * .5), 9, 5, [round_(k / 40)], 0); } g.fillStyle = C.gr; g.fillRect(0, H * .82, W, H * .18); fret(g, 0, H * .87, W, H * .10, C.wh, C.cr, 16);
  for (let q = 0; q < 2; q++) { g.save(); g.translate(W * (.25 + q * .5), H * .80); g.beginPath(); g.moveTo(-150, -20); g.bezierCurveTo(-190, -40, -210, -20, -212, 0); g.lineTo(-150, 0); g.closePath(); put(g, C.sf, 3, C.ink); g.beginPath(); g.ellipse(0, -52, 158, 116, 0, Math.PI, TAU); g.lineTo(158, -20); g.lineTo(-158, -20); g.closePath(); put(g, [C.tq, C.pk][q], 5, C.ink); g.save(); g.clip(); for (let y = 0; y < 8; y++) for (let x = -7; x < 8; x++) { bloom(g, x * 26 + (y % 2) * 13, -30 - y * 21, 13, 6, [round_((x + y * 2) / 15 + q * .3), C.wh], 1); } g.restore(); for (const x of [-100, -45, 50, 105]) { g.beginPath(); g.rect(x - 15, -22, 30, 26); put(g, C.sf, 3, C.ink); }
    g.beginPath(); g.ellipse(178, -46, 38, 28, .2, 0, TAU); put(g, C.sf, 3, C.ink); eye(g, 186, -54, 9, [C.go, C.cr, C.sf], 1.6); for (let j = -2; j <= 2; j++) { g.beginPath(); g.moveTo(j * 34, -150 + Math.abs(j) * 8); g.lineTo(j * 40, -212 + Math.abs(j) * 14); g.lineWidth = 6; g.strokeStyle = C.gr; g.stroke(); bloom(g, j * 40, -218 + Math.abs(j) * 14, 24, 8, [round_((j + 2) / 5), C.wh], 1.6); } g.restore(); } }];
A.pi_scale = [512, 512, (g, W) => {      // the feathers of a peacock's neck in enamel, gilt round each: four by eight, the upper lying over the lower
  const s = W / 4; g.fillStyle = C.nv; g.fillRect(0, 0, W, W);
  for (let r = 10; r >= -3; r--) for (let c = -1; c <= 4; c++) {
    const x = (c + 0.5 + (((r % 2) + 2) % 2) * 0.5) * s, y = r * s / 2, q = s * 0.5;
    g.beginPath(); g.moveTo(x - q, y - q * 0.9); g.lineTo(x - q, y); g.arc(x, y, q, Math.PI, 0, true); g.lineTo(x + q, y - q * 0.9); g.closePath();
    const f = g.createRadialGradient(x, y - q * 0.1, q * 0.1, x, y, q); f.addColorStop(0, '#0a1f8c'); f.addColorStop(0.55, '#1c49c9'); f.addColorStop(0.82, '#12a3b8'); f.addColorStop(1, '#17c0a0');
    g.fillStyle = f; g.fill(); g.lineWidth = s * 0.055; g.strokeStyle = GOLD; g.stroke();
    g.beginPath(); g.moveTo(x, y - q * 0.5); g.lineTo(x, y + q * 0.62); g.lineWidth = s * 0.022; g.stroke();
  }
}];
A.pi_net = [2048, 934, (g, W, H) => {      // the hall's vault between its ribs, seen from below: 19.3 m across by one bay of 8.8; the ribs' lines are cd_z_decree.gd's
  const w = 19.3, b = 8.8, m = W / w; const D = (x, z) => { let d = 9; for (const q of [-2, -1, 1, 2]) { const s = q * b / w; let r = (z - s * x) / b; r = Math.abs(r - Math.round(r)) * b / Math.sqrt(1 + s * s) - (Math.abs(q) === 2 ? .17 : .135); d = Math.min(d, r); } return d; };
  const im = g.createImageData(W, H), px = im.data, iv = hex('#fbf5e6'), gd = hex(GOLD); const blend = (a, c, t) => a.map((v, i) => v + (c[i] - v) * t); const line = (d, a, c) => Math.max(0, Math.min(1, (Math.min(d - a, c - d)) * m * 0.9 + .5));
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const X = x / m, Z = y / m, d = D(X, Z), e = Math.abs(X / w * 2 - 1); let c = iv.slice(); const deep = hex(mix(C.tq, C.bl, Math.max(0, Math.min(1, e * 2.2 - 1.0))));
    c = blend(c, hex(mix('#fbf5e6', C.tq, .16 + .30 * e * e)), Math.max(0, Math.min(1, 1 - d / .9))); c = blend(c, gd, line(d, .07, .13)); c = blend(c, deep, line(d, .19, .34)); c = blend(c, gd, line(d, .40, .435)); c = blend(c, hex(C.cr), line(d, .52, .56) * .85); c = blend(c, gd, line(d, .66, .685));
    const i = (y * W + x) * 4; px[i] = c[0]; px[i + 1] = c[1]; px[i + 2] = c[2]; px[i + 3] = 255; }
  g.putImageData(im, 0, 0); const pk = []; const st = .08; for (let Z = 0; Z < b; Z += st) for (let X = .2; X < w - .2; X += st) { const d = D(X, Z); if (d < .32) continue; let top = true; for (let a = 0; a < 12 && top; a++) for (const r of [st, st * 2.5, st * 5]) if (D(X + Math.cos(a * TAU / 12) * r, Z + Math.sin(a * TAU / 12) * r) > d + 1e-6) { top = false; break; } if (top && !pk.some(q => Math.hypot(q[0] - X, q[1] - Z) < .4)) pk.push([X, Z, d]); }
  for (const q of pk) for (const o of [-1, 0, 1]) { const r = Math.min(q[2] * .78, .72) * m, e = Math.abs(q[0] / w * 2 - 1); g.save(); g.translate(q[0] * m, (q[1] + o * b) * m); star(g, 8, r, r * .70); put(g, mix(C.bl, C.tq, 1 - e), m * .035, GOLD); star(g, 8, r * .74, r * .50, TAU / 16); put(g, '#fbf5e6', m * .02, GOLD); sym(g, 8, i => { petal(g, r * .08, r * .56, r * .11); put(g, i % 2 ? C.cr : GOLD); }); circ(g, 0, 0, r * .12); put(g, C.sf, m * .015, GOLD); g.restore(); } }];
// the thirty-six risers of the twin stairs, half of one (4.5 m, from its middle outward; the other half is its mirror): the eight colours from the foot to the
// head, and no two rows by one hand
A.pi_stair = [2048, 2736, (g, W, H) => {
  const n = 36, h = H / n, u = h / 76;
  const bands = [
    (y, a, b, c) => fret(g, 0, y, W, h, b, a, 16),
    (y, a, b, c) => { for (let x = -h; x < W + h; x += h * .8) { poly(g, [[x, y + h], [x + h * .4, y], [x + h * .8, y + h]]); put(g, b); poly(g, [[x + h * .2, y + h], [x + h * .4, y + h * .5], [x + h * .6, y + h]]); put(g, c); } },
    (y, a, b, c) => { [b, c, b].forEach((q, k) => { g.beginPath(); for (let x = 0; x <= W; x += 3) g[x ? 'lineTo' : 'moveTo'](x, y + h * (.28 + .22 * k) + Math.sin(x / (h * 1.3) * TAU) * h * .16); g.lineWidth = h * .11; g.strokeStyle = q; g.stroke(); }); },
    (y, a, b, c) => { for (let x = h * .5; x < W + h; x += h) { star(g, 8, h * .47, h * .29, TAU / 16); g.save(); g.translate(x, y + h / 2); star(g, 8, h * .47, h * .29, TAU / 16); put(g, b); star(g, 8, h * .24, h * .13); put(g, c); g.restore(); } },
    (y, a, b, c) => { for (let k = 2; k >= 0; k--) for (let x = (k % 2) * h * .3; x < W + h; x += h * .6) { circ(g, x, y + h * (.02 + k * .34), h * .33); put(g, k % 2 ? b : a, 2.2 * u, c); } },
    (y, a, b, c) => { for (let x = h * .6; x < W + h; x += h * 1.2) [[.58, .48, b], [.40, .33, a], [.24, .20, c]].forEach(q => { poly(g, [[x - h * q[0], y + h / 2], [x, y + h / 2 - h * q[1]], [x + h * q[0], y + h / 2], [x, y + h / 2 + h * q[1]]]); put(g, q[2]); }); },
    (y, a, b, c) => { for (let x = h; x < W + h; x += h * 2) eye(g, x, y + h / 2, h * .40, [c, b, a], 2 * u); },
    (y, a, b, c) => { const q = h / 4; for (let j = 0; j < 4; j++) for (let i = 0; i * q < W; i++) if ((i + j) % 2) { g.fillStyle = (i + j * 3) % 8 < 2 ? c : b; g.fillRect(i * q, y + j * q, q + .5, q + .5); } },
    (y, a, b, c) => { for (let x = h * .6, i = 0; x < W + h; x += h * 1.15, i++) { g.beginPath(); for (let t = 0; t < 30; t++) { const th = t * .42, r = h * .035 * Math.exp(th * .195); g[t ? 'lineTo' : 'moveTo'](x + Math.cos(th) * r * (i % 2 ? -1 : 1), y + h / 2 + Math.sin(th) * r); } g.lineWidth = h * .10; g.strokeStyle = i % 2 ? b : c; g.stroke(); } },
    (y, a, b, c) => { for (let x = 0; x < W + h; x += h * .5) { poly(g, [[x, y], [x + h * .5, y], [x + h * .25, y + h * .5]]); put(g, b); poly(g, [[x, y + h], [x + h * .5, y + h], [x + h * .25, y + h * .5]]); put(g, c); } },
    (y, a, b, c) => { for (let x = h * .55; x < W + h; x += h * 1.1) bloom(g, x, y + h / 2, h * .48, 8, [b, c, C.go], 1.4 * u); },
    (y, a, b, c) => { for (let x = h * .8, i = 0; x < W + h; x += h * 1.5, i++) { g.save(); g.translate(x, y + h / 2); if (i % 2) g.scale(1, -1); g.beginPath(); g.moveTo(-h * .5, 0); g.quadraticCurveTo(0, -h * .52, h * .42, 0); g.quadraticCurveTo(0, h * .52, -h * .5, 0); put(g, i % 2 ? b : c); poly(g, [[h * .34, 0], [h * .66, -h * .28], [h * .66, h * .28]]); put(g, i % 2 ? b : c); circ(g, -h * .26, -h * .05, h * .06); put(g, a); g.restore(); } },
    (y, a, b, c) => { for (let x = h * .6, i = 0; x < W + h; x += h * 1.1, i++) { chakana(g, x, y + h / 2, h * .44); put(g, i % 2 ? c : b); circ(g, x, y + h / 2, h * .11); put(g, a); } },
    (y, a, b, c) => { for (let x = -h, i = 0; x < W + h; x += h * .36, i++) { poly(g, [[x, y + h], [x + h * .18, y + h], [x + h * .74, y], [x + h * .56, y]]); put(g, i % 3 ? b : c); } },
    (y, a, b, c) => { for (let x = h * .62; x < W + h; x += h * 1.24) { [[.6, b], [.44, a], [.28, c]].forEach(q => { g.beginPath(); g.arc(x, y + h, h * q[0], Math.PI, TAU); put(g, q[1]); }); for (let i = 1; i < 8; i++) { const t = Math.PI * (1 + i / 8); g.beginPath(); g.moveTo(x + Math.cos(t) * h * .64, y + h + Math.sin(t) * h * .64); g.lineTo(x + Math.cos(t) * h * .92, y + h + Math.sin(t) * h * .92); g.lineWidth = h * .06; g.strokeStyle = c; g.stroke(); } } },
    (y, a, b, c) => { for (let x = h * .7, i = 0; x < W + h; x += h * 1.4, i++) { g.save(); g.translate(x, y + h * .5); g.beginPath(); g.moveTo(-h * .62, -h * .22); g.quadraticCurveTo(-h * .3, -h * .42, 0, h * .06); g.quadraticCurveTo(h * .3, -h * .42, h * .62, -h * .22); g.quadraticCurveTo(h * .26, -h * .06, h * .08, h * .34); g.lineTo(-h * .08, h * .34); g.quadraticCurveTo(-h * .26, -h * .06, -h * .62, -h * .22); put(g, i % 2 ? b : c); g.restore(); } },
    (y, a, b, c) => { const q = h / 4; for (let i = 0; i * q < W; i++) { const k = i % 8, t = k < 4 ? k + 1 : 8 - k; g.fillStyle = b; g.fillRect(i * q, y + h - t * q, q + .5, t * q); g.fillStyle = c; g.fillRect(i * q, y + h - t * q, q + .5, q * .5); } },
    (y, a, b, c) => { for (let x = h * .4, i = 0; x < W + h; x += h * .8, i++) { circ(g, x, y + h / 2, h * .34); put(g, null, h * .09, b); circ(g, x, y + h / 2, h * .13); put(g, i % 2 ? c : b); circ(g, x + h * .4, y + h * .16, h * .06); put(g, c); circ(g, x + h * .4, y + h * .84, h * .06); put(g, c); } }];
  for (let j = 0; j < n; j++) {
    const y = j * h, t = 1 - (j + .5) / n, base = t > .9 ? mix(C.vi, C.wh, .82) : round_(Math.min(t * .97, .875) - .0), flip = j % 3 === 1;
    const lite = mix(base, '#fff6e0', .74), deep = mix(base, '#06060c', .66), a = flip ? mix(base, '#06060c', .34) : base, b = flip ? base : (j % 4 === 2 ? mix(base, '#06060c', .40) : lite), c = flip ? lite : (j % 2 ? GOLD : deep);
    g.save(); g.beginPath(); g.rect(0, y, W, h); g.clip(); g.fillStyle = a; g.fillRect(0, y, W, h);
    bands[(j * 7 + 3) % 18](y, a, b, c);
    g.fillStyle = deep; g.fillRect(0, y, W, h * .035); g.fillRect(0, y + h * .965, W, h * .035); g.fillStyle = GOLD; g.fillRect(0, y + h * .035, W, h * .03); g.fillRect(0, y + h * .935, W, h * .03);
    g.restore();
  }
}];
// a tile for any glaze (its own colour is the glaze's): a star and a cross in low relief, a gilt seed in each star
A.pi_tile = [512, 512, (g, W) => {
  const S = W / 2; g.fillStyle = '#d8d8d8'; g.fillRect(0, 0, W, W);
  for (let y = -1; y < 3; y++) for (let x = -1; x < 3; x++) {
    const X = (x + (y & 1) * 0) * S + S / 2, Y = y * S + S / 2;
    g.save(); g.translate(X, Y); star(g, 8, S * .49, S * .375, TAU / 16); put(g, '#f2f2f2', 7, '#5c5c5c'); star(g, 8, S * .33, S * .25, TAU / 16); put(g, '#bdbdbd', 4, '#6e6e6e');
    star(g, 8, S * .17, S * .10, 0); put(g, GOLD, 3, '#5c5c5c'); g.restore();
    g.save(); g.translate(X + S / 2, Y + S / 2); g.rotate(TAU / 8); g.fillStyle = '#8f8f8f'; g.fillRect(-S * .05, -S * .15, S * .10, S * .30); g.fillRect(-S * .15, -S * .05, S * .30, S * .10); g.restore();
  } }];
// nought to nine brass pips let into a stone: how the place-stones of the court are numbered (three of these to a stone)
A.pi_pips = [2560, 512, (g, W, H) => {
  const S = 256, at = { 0: [], 1: [[0, 0]], 2: [[0, -1], [0, 1]], 3: [[0, -1.5], [0, 0], [0, 1.5]], 4: [[-1, -1], [1, -1], [-1, 1], [1, 1]], 5: [[-1, -1.4], [1, -1.4], [0, 0], [-1, 1.4], [1, 1.4]], 6: [[-1, -1.7], [1, -1.7], [-1, 0], [1, 0], [-1, 1.7], [1, 1.7]],
    7: [[-1, -1.7], [1, -1.7], [-1, 0], [1, 0], [-1, 1.7], [1, 1.7], [0, -.85]], 8: [[-1, -2.1], [1, -2.1], [-1, -.7], [1, -.7], [-1, .7], [1, .7], [-1, 2.1], [1, 2.1]], 9: [[-1, -2.1], [1, -2.1], [-1, -.7], [1, -.7], [-1, .7], [1, .7], [-1, 2.1], [1, 2.1], [0, 0]] };
  g.fillStyle = '#e6d9bf'; g.fillRect(0, 0, W, H);
  for (let n = 0; n < 10; n++) { const X = n * S + S / 2; g.strokeStyle = 'rgba(70,52,34,.55)'; g.lineWidth = 5; g.beginPath(); g.moveTo(n * S + 2, 40); g.lineTo(n * S + 2, H - 40); g.stroke();
    for (const [x, y] of at[n]) { circ(g, X + x * 46, H / 2 + y * 78, 27); put(g, '#3a2a18'); circ(g, X + x * 46, H / 2 + y * 78, 23); put(g, GOLD); } } }];
A.pi_band = [2048, 256, (g, W, H) => { fret(g, 0, 0, W, H * .22, GOLD, C.nv, 32); fret(g, 0, H * .78, W, H * .22, GOLD, C.nv, 32); g.fillStyle = C.tq; g.fillRect(0, H * .22, W, H * .56); for (let i = 0; i < 8; i++) { const x = (i + .5) * W / 8; for (let k = 6; k > 0; k--) { circ(g, x, H * .5, k * 11.4); put(g, [C.cr, C.wh, C.sf, C.nv, C.go, C.pk][(k + i) % 6], 2.5, GOLD); } for (const s of [-1, 1]) { g.save(); g.translate(x + s * W / 16, H * .5); chakana(g, 0, 0, 44); put(g, i % 2 ? C.vi : C.bl, 4, GOLD); chakana(g, 0, 0, 20); put(g, C.go, 2, GOLD); g.restore(); } } }];

// ------------------------------------------------------------------ carpets
function border(g, W, H, w, cols) { const n = cols.length; cols.forEach((c, i) => { const q = w * i / n; g.fillStyle = c; g.fillRect(q, q, W - 2 * q, H - 2 * q); }); }
A.rg_river = [1024, 1536, (g, W, H) => {      // a garden to unroll in winter: channels with fish, beds, a pool where they meet
  border(g, W, H, 120, [C.nv, C.cr, C.cr, C.cr, C.cr, C.nv]); const b = 62; for (let i = 0; i < 40; i++) { const x = 60 + (W - 120) * i / 39; for (const y of [60, H - 60]) bloom(g, x, y, 17, 6, [round_(i / 13), C.wh], 1); } for (let i = 1; i < 60; i++) { const y = 60 + (H - 120) * i / 60; for (const x of [60, W - 60]) bloom(g, x, y, 17, 6, [round_(i / 13), C.wh], 1); }
  const x0 = 120, y0 = 120, w = W - 240, h = H - 240; g.fillStyle = '#143d2c'; g.fillRect(x0, y0, w, h); const r = rng(9);
  for (let y = 0; y < 26; y++) for (let x = 0; x < 16; x++) { const px = x0 + (x + .5) * w / 16, py = y0 + (y + .5) * h / 26; if ((x + y) % 5 === 0) { g.save(); g.translate(px, py + 20); petal2(g, 58, 13); put(g, '#2f7d4a', 2, C.go); g.restore(); } else bloom(g, px + (r() - .5) * 10, py + (r() - .5) * 10, 10 + r() * 8, 5 + (r() * 4 | 0), [round_(r()), r() < .5 ? C.wh : C.go], 0); }
  const ch = (X, Y, L, hor) => { g.save(); g.translate(X, Y); if (hor) g.rotate(TAU / 4); g.fillStyle = C.go; g.fillRect(-41, 0, 82, L); g.fillStyle = C.bl; g.fillRect(-34, 0, 68, L); for (let k = 0; k < 3; k++) { g.beginPath(); for (let t = 0; t <= L; t += 6) { const xx = (k - 1) * 20 + Math.sin(t / 34 + k * 2) * 7; g[t ? 'lineTo' : 'moveTo'](xx, t); } g.lineWidth = 5; g.strokeStyle = [C.tq, C.wh, C.tq][k]; g.stroke(); } for (let t = 60; t < L - 30; t += 120) { g.save(); g.translate(Math.sin(t) * 12, t); g.rotate(TAU / 4 + Math.sin(t * 3) * .4); petal(g, -26, 22, 11); put(g, C.sf, 1.5, C.ink); poly(g, [[-22, 0], [-38, -11], [-38, 11]]); put(g, C.sf, 1.5, C.ink); g.restore(); } g.restore(); };
  ch(W / 2, y0, h, false); ch(W - x0, H * .5, w, true); ch(W - x0, H * .24, w, true); ch(W - x0, H * .76, w, true);
  g.save(); g.translate(W / 2, H / 2); star(g, 8, 178, 132, TAU / 16); put(g, C.go, 0); star(g, 8, 164, 120, TAU / 16); put(g, C.bl, 0); for (let k = 5; k > 0; k--) { circ(g, 0, 0, k * 20); put(g, k % 2 ? C.tq : C.wh); } bloom(g, 0, 0, 62, 8, [C.pk, C.wh], 2); g.restore(); }];
function petal2(g, h, w) { g.beginPath(); g.moveTo(0, 0); g.bezierCurveTo(-w * 1.6, -h * .2, -w, -h * .8, 0, -h); g.bezierCurveTo(w, -h * .8, w * 1.6, -h * .2, 0, 0); g.closePath(); }
A.rg_eye = [1024, 1536, (g, W, H) => {      // lozenge in lozenge in lozenge, and it looks at one
  border(g, W, H, 130, [C.ink, C.go, C.mg, C.mg, C.mg, C.go]); fret(g, 44, 44, W - 88, 44, C.wh, C.mg, 18); fret(g, 44, H - 88, W - 88, 44, C.wh, C.mg, 18); g.save(); g.translate(88, 88); g.rotate(TAU / 4); fret(g, 0, 0, H - 176, 44, C.wh, C.mg, 27); g.restore(); g.save(); g.translate(W - 88, H - 88); g.rotate(-TAU / 4); fret(g, 0, 0, H - 176, 44, C.wh, C.mg, 27); g.restore();
  g.save(); g.beginPath(); g.rect(130, 130, W - 260, H - 260); g.clip(); g.fillStyle = C.nv; g.fillRect(0, 0, W, H); const n = 20; for (let k = n; k > 0; k--) { steps(g, W / 2, H / 2 + 1, k * 40, k * 58, Math.max(2, k)); put(g, round_(k / 10 + .1)); steps(g, W / 2, H / 2 - 1, k * 40, k * 58, Math.max(2, k), false); put(g, round_(k / 10 + .1)); steps(g, W / 2, H / 2 + 1, k * 40 - 13, k * 58 - 18, Math.max(2, k)); put(g, k % 2 ? C.ink : C.wh); steps(g, W / 2, H / 2 - 1, k * 40 - 13, k * 58 - 18, Math.max(2, k), false); put(g, k % 2 ? C.ink : C.wh); } g.restore(); eye(g, W / 2, H / 2, 58, [C.go, C.cr, C.sf], 4); }];
A.rg_andes = [768, 1152, (g, W, H) => {      // stripes of the high valleys, a row of beasts and lozenges in every third
  let y = 0, i = 0; const r = rng(31), cs = [C.cr, C.sf, C.nv, C.pk, C.tq, C.go, C.vi, C.wh, C.gr]; while (y < H) { const big = i % 6 === 3, h = big ? 104 : [14, 30, 10, 22, 44][i % 5]; g.fillStyle = cs[(i * 5 + 2) % 9]; g.fillRect(0, y, W, h + 1); if (big) { const c = cs[(i * 5 + 5) % 9]; for (let x = 0; x < 9; x++) { const X = (x + .5) * W / 9; if (x % 2) { chakana(g, X, y + h / 2, 39); put(g, c); chakana(g, X, y + h / 2, 22); put(g, cs[(i + x) % 9]); chakana(g, X, y + h / 2, 9); put(g, C.wh); } else { for (let k = 4; k > 0; k--) { poly(g, [[X, y + h / 2 - k * 11], [X + k * 10, y + h / 2], [X, y + h / 2 + k * 11], [X - k * 10, y + h / 2]]); put(g, [C.wh, C.ink, C.go, C.cr][k - 1]); } } } } y += h; i++; } }];
window.ART = A;
