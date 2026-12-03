// node settlements/battered-port/tests/test-bp-ground.js: Bè-tõ-pò's baked Godot ground (tools/bake_ground.py ->
// godot/data/battered-port/) against the site it was baked from (BP_SITE, src/40-bp-cinder-site.js, through tools/sample_site.js):
// the Kettle's floor is under the sea and its water reaches the open sea through the jaws' throat; the rim wards' lots' band
// stands on the +85 m tsunami floor; inside the town the ground is BP_SITE's within 0.5 m; no step over 2 m where the near ring
// meets the mid. Each check has a negative: a faulty ground it must catch, and the real one it must pass.
'use strict';
const T = require('../../../tools/ktest.js')(__filename);
const fs = require('fs'), path = require('path');
const {BP_SITE: S} = require('../tools/sample_site.js');
const ROOT = path.join(__dirname, '..', '..', '..');
const GD = path.join(ROOT, 'godot', 'data', 'battered-port');
const META = JSON.parse(fs.readFileSync(path.join(GD, 'ground.json'), 'utf8'));
const grid = s => { const b = fs.readFileSync(path.join(GD, s.file)); return {s, a: new Float32Array(b.buffer.slice(b.byteOffset, b.byteOffset + b.byteLength))}; };
const NEAR = grid(META.near), MID = grid(META.mid);
const SEA = META.sea.level;

function bil(G, x, z) {
  const s = G.s, n = s.n, fx = (x + s.half) / s.cell, fz = (z + s.half) / s.cell;
  const i = Math.max(0, Math.min(n - 2, Math.floor(fx))), j = Math.max(0, Math.min(n - 2, Math.floor(fz)));
  const tx = Math.max(0, Math.min(1, fx - i)), tz = Math.max(0, Math.min(1, fz - j));
  const a = G.a[j * n + i], b = G.a[j * n + i + 1], c = G.a[(j + 1) * n + i], d = G.a[(j + 1) * n + i + 1];
  return (a + (b - a) * tx) * (1 - tz) + (c + (d - c) * tx) * tz;
}
const node = (G, i, j) => G.a[j * G.s.n + i];
const coord = (G, i) => -G.s.half + i * G.s.cell;
const index = (G, v) => Math.round((v + G.s.half) / G.s.cell);
function copyWith(G, fn) { const a = G.a.slice(); const n = G.s.n; for (let j = 0; j < n; j++) for (let i = 0; i < n; i++) a[j * n + i] = fn(coord(G, i), coord(G, j), a[j * n + i]); return {s: G.s, a}; }

/* the water connected to the Kettle's centre (cells under SEA - 2 m, 4-connected): does it reach the near ring's south edge,
   past the jaws (the throat the only way out of the crater on that side)? */
function kettleOpen(G) {
  const n = G.s.n, K = S.KETTLE, seen = new Uint8Array(n * n), q = [];
  const k0 = index(G, K.z) * n + index(G, K.x);
  if (!(G.a[k0] < SEA - 2)) return false;
  seen[k0] = 1; q.push(k0);
  while (q.length) {
    const k = q.pop(), i = k % n, j = (k - i) / n;
    if (j === n - 1) return true;
    for (const [di, dj] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const ii = i + di, jj = j + dj;
      if (ii < 0 || jj < 0 || ii >= n || jj >= n) continue;
      const kk = jj * n + ii;
      if (!seen[kk] && G.a[kk] < SEA - 2) { seen[kk] = 1; q.push(kk); }
    }
  }
  return false;
}

/* the near nodes of the rim wards' lots' band: inside D1-D5, 12 m or more from every ward edge */
const RIM = S.DISTRICTS.slice(0, 5);
function edgeDist(x, z) { let e = 1e9; for (const D of RIM) { const P = D.poly; for (let k = 0; k < P.length; k++) { const a = P[k], b = P[(k + 1) % P.length], dx = b[0] - a[0], dz = b[1] - a[1], t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / (dx * dx + dz * dz))); e = Math.min(e, Math.hypot(a[0] + dx * t - x, a[1] + dz * t - z)); } } return e; }
const BAND = [];
for (let j = index(NEAR, -800); j <= index(NEAR, 100); j++) for (let i = index(NEAR, -700); i <= index(NEAR, 700); i++) {
  const x = coord(NEAR, i), z = coord(NEAR, j);
  if (RIM.some(D => S.inPoly(x, z, D.poly)) && edgeDist(x, z) >= 12) BAND.push([i, j]);
}
const bandMin = G => { let lo = 1e9; for (const [i, j] of BAND) lo = Math.min(lo, node(G, i, j)); return lo; };

/* points inside the town (D1-D6), a fixed scatter off the 4 m lattice (the golden ratio's steps), and the ground there against
   BP_SITE: at the grid's own nodes (the bake's values) and bilinear between them */
const PTS = [];
for (let k = 0; PTS.length < 3000 && k < 200000; k++) {
  const x = -700 + 1400 * ((k * 0.6180339887) % 1), z = -800 + 750 * ((k * 0.7548776662) % 1);
  if (S.townDist(x, z) === 0) PTS.push([x, z, S.bareGround(x, z)]);
}
const NODES = [];
for (let j = index(NEAR, -780); j <= index(NEAR, -60); j += 3) for (let i = index(NEAR, -660); i <= index(NEAR, 600); i += 3) {
  const x = coord(NEAR, i), z = coord(NEAR, j);
  if (S.townDist(x, z) === 0) NODES.push([i, j, S.bareGround(x, z)]);
}
const nodeErr = G => { let e = 0; for (const [i, j, h] of NODES) e = Math.max(e, Math.abs(node(G, i, j) - h)); return e; };
const bilErr = G => { const d = PTS.map(([x, z, h]) => Math.abs(bil(G, x, z) - h)).sort((a, b) => b - a); return [d[0], d.reduce((a, b) => a + b, 0) / d.length, d[Math.floor(d.length * 0.01)]]; };

/* the seam: the near ring against the mid ring along the near ring's last cell and the mid ring's hole (es_ground.gd) */
function seam(Nn, Mm) {
  let w = 0;
  for (const e of [NEAR.s.half - NEAR.s.cell, NEAR.s.half - MID.s.cell]) for (let t = -NEAR.s.half + 2; t < NEAR.s.half - 2; t += 4)
    for (const [x, z] of [[t, e], [t, -e], [e, t], [-e, t]]) w = Math.max(w, Math.abs(bil(Nn, x, z) - bil(Mm, x, z)));
  return w;
}

// ---------------------------------------------------------------------------------------------------------------- the checks
const kf = bil(NEAR, S.KETTLE.x, S.KETTLE.z);
T.ok('the Kettle\'s floor (' + kf.toFixed(1) + ' m) is under the sea (' + SEA + ' m), at BP_SITE\'s -28 m', kf < SEA - 20 && Math.abs(kf - S.KETTLE.depthM) < 0.5);
T.ok('the sea is the ground.json\'s still water at 0 m over the far ring', META.lakes.some(L => L.kind === 'sea' && L.level === SEA && L.box[2] >= 80000));
const thr = [300, 395, 500].map(z => bil(NEAR, 0, z));
T.ok('the throat is open water at z 300, 395, 500 (' + thr.map(v => v.toFixed(1)).join(', ') + ' m)', thr.every(v => v < SEA - 10));
const jaws = S.DIKES.filter(d => /_jaw$/.test(d.id)).map(d => bil(NEAR, (d.ax + d.bx) / 2, (d.az + d.bz) / 2));
T.ok('the twin jaws stand over the sea (' + jaws.map(v => v.toFixed(1)).join(', ') + ' m)', jaws.every(v => v > SEA + 15));
T.neg('the Kettle\'s water reaches the open sea through the throat (a dam across the throat is caught)', G => kettleOpen(G),
  copyWith(NEAR, (x, z, h) => (z > 380 && z < 420 && Math.abs(x) < 400 ? Math.max(h, 5) : h)), NEAR);
const bm = bandMin(NEAR);
T.neg('the rim wards\' lots\' band stands on the +85 m tsunami floor (' + BAND.length + ' nodes, the lowest ' + bm.toFixed(1) + ' m; a dip to 80 m is caught)',
  G => bandMin(G) >= S.TSUNAMI_FLOOR_M, copyWith(NEAR, (x, z, h) => (Math.abs(x - 100) < 6 && Math.abs(z + 420) < 6 ? 80 : h)), NEAR);
const [be, bmean, b99] = bilErr(NEAR);
T.neg('inside the town the ground is BP_SITE\'s within 0.5 m (' + NODES.length + ' nodes, worst ' + nodeErr(NEAR).toFixed(4) + ' m; ' +
  PTS.length + ' points between them, bilinear: worst ' + be.toFixed(2) + ' m, mean ' + bmean.toFixed(3) + ' m; a ward lifted 1 m is caught)',
  G => nodeErr(G) <= 0.5, copyWith(NEAR, (x, z, h) => (S.inPoly(x, z, S.DISTRICTS[1].poly) ? h + 1 : h)), NEAR);
/* between the nodes a 4 m grid cannot hold BP_SITE's own vertical steps (its rim bench's target switches at 25 m from a ward:
   up to 28 m within 25 cm, e.g. -128,-582 on the D1/D5 border): 99 % of the points between them within 0.5 m */
T.ok('99 % of the town\'s points between the nodes are BP_SITE\'s within 0.5 m (' + b99.toFixed(3) + ' m)', b99 <= 0.5);
const sm = seam(NEAR, MID);
T.neg('no step over 2 m where the near ring meets the mid (' + sm.toFixed(3) + ' m; a mid ring 3 m off is caught)',
  M2 => seam(NEAR, M2) <= 2.0, copyWith(MID, (x, z, h) => h + 3), MID);
T.done();
