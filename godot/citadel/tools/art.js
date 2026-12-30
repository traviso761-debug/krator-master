// THE CITADEL'S ORNAMENT, DRAWN IN LINES (2026-12-24; what is fine and dense is drawn by tools/make_fine.py): vector work in a browser's
// canvas; tools/make_art.py runs it and writes godot/citadel/data/art. Every picture is a function of (width, height) here: change it, run again.
//   gl_*  glass: colours with black leads            fl_*  inlay masks: red, green and blue are three stones laid into a fourth
//   pi_*  pictures in tile or paint: GOLD is one colour (#d9a520) and shines
const TAU = Math.PI * 2, GOLD = '#d9a520';
const C = {cr: '#c4182c', sf: '#f27f14', go: '#f7c52a', gr: '#17964a', tq: '#12b3ad', bl: '#1c49c9', vi: '#7b2cbf', wh: '#fbf3e2', pk: '#f0559b', ink: '#07070c', nv: '#0d1c4f', mg: '#a3125f'};
const EIGHT = [C.cr, C.sf, C.go, C.gr, C.tq, C.bl, C.vi, C.wh];
function rng(s) { return () => { s = (Math.imul(s, 1664525) + 1013904223) >>> 0; return s / 4294967296; }; }
function hex(h) { return [1, 3, 5].map(i => parseInt(h.substr(i, 2), 16)); }
function mix(a, b, t) { const p = hex(a), q = hex(b); return '#' + p.map((v, i) => Math.round(v + (q[i] - v) * t).toString(16).padStart(2, '0')).join(''); }
function sym(g, n, f, off = 0) { for (let i = 0; i < n; i++) { g.save(); g.rotate(TAU * (i + off) / n); f(i); g.restore(); } }
function put(g, fill, lw, col) { if (fill) { g.fillStyle = fill; g.fill(); } if (lw) { g.lineWidth = lw; g.strokeStyle = col || C.ink; g.stroke(); } }
function circ(g, x, y, r) { g.beginPath(); g.arc(x, y, r, 0, TAU); }
function petal(g, r0, r1, w, k = 0.45) { const d = r1 - r0; g.beginPath(); g.moveTo(r0, 0); g.bezierCurveTo(r0 + d * k * 0.4, -w, r0 + d * (0.35 + k), -w, r1, 0); g.bezierCurveTo(r0 + d * (0.35 + k), w, r0 + d * k * 0.4, w, r0, 0); g.closePath(); }
function star(g, n, r1, r2, turn = 0) { g.beginPath(); for (let i = 0; i < n * 2; i++) { const a = turn + TAU * i / (n * 2), r = i % 2 ? r2 : r1; g[i ? 'lineTo' : 'moveTo'](Math.cos(a) * r, Math.sin(a) * r); } g.closePath(); }
function poly(g, pts) { g.beginPath(); pts.forEach((p, i) => g[i ? 'lineTo' : 'moveTo'](p[0], p[1])); g.closePath(); }
function eye(g, x, y, r, cols, lw, lids = true) {      // an open eye, or an iris alone
  g.save(); g.translate(x, y);
  if (lids) { g.beginPath(); g.moveTo(-r * 1.9, 0); g.bezierCurveTo(-r * 0.8, -r * 1.35, r * 0.8, -r * 1.35, r * 1.9, 0); g.bezierCurveTo(r * 0.8, r * 1.35, -r * 0.8, r * 1.35, -r * 1.9, 0); g.closePath(); put(g, C.wh, lw); }
  circ(g, 0, 0, r * 0.92); put(g, cols[0], lw);
  sym(g, 24, i => { petal(g, r * 0.40, r * 0.90, r * 0.07); put(g, i % 2 ? cols[1] : cols[2], lw * 0.4); });
  circ(g, 0, 0, r * 0.42); put(g, C.ink, lw * 0.5); circ(g, r * 0.14, -r * 0.16, r * 0.10); put(g, C.wh);
  g.restore();
}
function chakana(g, x, y, r) { const q = r / 3; poly(g, [[-q, -3 * q], [q, -3 * q], [q, -2 * q], [2 * q, -2 * q], [2 * q, -q], [3 * q, -q], [3 * q, q], [2 * q, q], [2 * q, 2 * q], [q, 2 * q], [q, 3 * q], [-q, 3 * q], [-q, 2 * q], [-2 * q, 2 * q], [-2 * q, q], [-3 * q, q], [-3 * q, -q], [-2 * q, -q], [-2 * q, -2 * q], [-q, -2 * q]].map(p => [x + p[0], y + p[1]])); }
const A = {};

// ------------------------------------------------------------------ glass
// ------------------------------------------------------------------ inlay (red, green, blue: three stones; black: the fourth)
const K = ['#ff0000', '#00ff00', '#0000ff', '#000000'];
A.fl_rose = [1024, 1024, (g, W) => {      // a turning rose: every ring a step on from the last
  const R = W / 2; g.fillStyle = K[3]; g.fillRect(0, 0, W, W); g.translate(R, R); const n = 24; for (let k = 0; k < 11; k++) { const r1 = R * .97 * Math.pow(.80, k), r0 = r1 * .80; sym(g, n, i => { poly(g, [[r1, 0], [Math.cos(TAU / n * .5) * r0 * 1.12, Math.sin(TAU / n * .5) * r0 * 1.12], [Math.cos(TAU / n) * r1 * 0.80, Math.sin(TAU / n) * r1 * 0.80], [Math.cos(TAU / n * .5) * r0 * .86, Math.sin(TAU / n * .5) * r0 * .86]]); g.fillStyle = K[[0, 1, 0, 2][(i + k) % 4]]; g.fill(); }, k * .5); }
  circ(g, 0, 0, R * .085); g.fillStyle = K[3]; g.fill(); circ(g, 0, 0, R * .06); g.fillStyle = K[2]; g.fill(); g.lineWidth = R * .022; g.strokeStyle = K[0]; circ(g, 0, 0, R * .985); g.stroke(); }];
A.fl_star = [512, 512, (g, W) => { const S = W / 2; g.fillStyle = K[3]; g.fillRect(0, 0, W, W); for (let y = -1; y < 3; y++) for (let x = -1; x < 3; x++) { g.save(); g.translate(x * S, y * S); star(g, 8, S * .46, S * .33); g.fillStyle = K[0]; g.fill(); star(g, 8, S * .36, S * .25); g.fillStyle = K[3]; g.fill(); star(g, 8, S * .22, S * .14); g.fillStyle = K[1]; g.fill(); g.restore(); g.save(); g.translate((x + .5) * S, (y + .5) * S); chakana(g, 0, 0, S * .17); g.fillStyle = K[2]; g.fill(); g.restore(); } }];
A.fl_wave = [512, 512, (g, W) => { g.fillStyle = K[3]; g.fillRect(0, 0, W, W); for (let j = -2; j < 18; j++) { g.beginPath(); for (let x = 0; x <= W; x += 4) { const y = j * 32 + Math.sin(x / W * TAU) * 26 + Math.sin(x / W * TAU * 2) * 8; g[x ? 'lineTo' : 'moveTo'](x, y); } g.lineWidth = 16; g.strokeStyle = K[0]; g.stroke(); } }];

// ------------------------------------------------------------------ pictures in tile and in paint
function mandala(cols, seed) { return (g, W) => { const R = W / 2; g.fillStyle = cols[0]; g.fillRect(0, 0, W, W); g.translate(R, R); const r = rng(seed);
  for (const s of [0, 1, 2, 3]) { g.save(); g.rotate(TAU * s / 4 + TAU / 8); for (let k = 5; k > 0; k--) { circ(g, R * 1.41, 0, R * .11 * k); put(g, cols[(k + 1) % cols.length], 5, GOLD); } g.restore(); }
  const rings = 9; for (let k = 0; k < rings; k++) { const r1 = R * .975 * (1 - k / (rings + .6)), n = [32, 32, 24, 24, 16, 16, 12, 8, 8][k], r0 = r1 * (k > 6 ? .1 : .70); sym(g, n, i => { const w = r1 * Math.PI / n * .98; if (k % 3 === 1) { ogeeOut(g, r0, r1, w); } else petal(g, r0, r1, w, k % 2 ? .25 : .5); put(g, mix(cols[(k * 2 + 1) % cols.length], cols[(k * 2 + 2) % cols.length], (i % 2) * .8), 4, GOLD); const q = .55; petal(g, r0 + (r1 - r0) * .25, r1 - (r1 - r0) * .16, w * q); put(g, cols[(k * 2 + 3 + i % 2) % cols.length], 2.4, GOLD); circ(g, r1 - (r1 - r0) * .34, 0, w * .2); put(g, i % 2 ? C.wh : GOLD); }, k * .5); }
  eye(g, 0, 0, R * .075, [cols[2], GOLD, cols[4 % cols.length]], 3, false); }; }
function ogeeOut(g, r0, r1, w) { const d = r1 - r0; g.beginPath(); g.moveTo(r0, -w * .7); g.lineTo(r0 + d * .5, -w); g.bezierCurveTo(r0 + d * .8, -w, r0 + d * .78, -w * .1, r1, 0); g.bezierCurveTo(r0 + d * .78, w * .1, r0 + d * .8, w, r0 + d * .5, w); g.lineTo(r0, w * .7); g.closePath(); }
A.pi_mand_ink = [1024, 1024, mandala(['#0b0b0f', C.wh, '#0b0b0f', C.wh, '#16161c', C.wh], 5)];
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

// ------------------------------------------------------------------ the household
A.gl_rosa = [1024, 1024, (g, W) => { const R = W / 2 * .985; g.fillStyle = '#000'; g.fillRect(0, 0, W, W); g.translate(W / 2, W / 2);      // a dulcimer's rose with the light coming through (cd_z_harem.gd _rose cuts the same)
  const d = g.createRadialGradient(0, 0, 0, 0, 0, R); d.addColorStop(0, '#fff6df'); d.addColorStop(1, '#ffe3ac'); circ(g, 0, 0, R); g.fillStyle = d; g.fill(); const l = w => { g.lineWidth = R * w; g.strokeStyle = '#000'; g.stroke(); };
  for (const [q, w] of [[.985, .05], [.72, .036], [.42, .036], [.17, .034]]) { circ(g, 0, 0, R * q); l(w); }
  sym(g, 24, () => { circ(g, R * .855, 0, R * .093); l(.030); circ(g, R * .855, 0, R * .034); g.fillStyle = '#000'; g.fill(); });
  sym(g, 12, () => { g.beginPath(); g.moveTo(R * .42, 0); g.quadraticCurveTo(R * .57, R * .150, R * .72, 0); g.quadraticCurveTo(R * .57, -R * .150, R * .42, 0); l(.030); g.beginPath(); g.moveTo(R * .42, 0); g.lineTo(R * .72, 0); l(.018); });
  for (let i = 0; i < 12; i++) { const a = TAU * i / 12, b = TAU * (i + 5) / 12; g.beginPath(); g.moveTo(Math.cos(a) * R * .42, Math.sin(a) * R * .42); g.lineTo(Math.cos(b) * R * .42, Math.sin(b) * R * .42); l(.026); } }];
window.ART = A;
