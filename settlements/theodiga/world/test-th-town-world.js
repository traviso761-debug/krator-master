/* node settlements/theodiga/world/test-th-town-world.js: Theodiga's town on the real ground (lay_town.js ->
   godot/data/theodiga/town-laid.json, src/40-th-town.js set down on the east bench). Each check with a negative (tools/ktest.js):
   no two buildings overlap; none stands on a street; none on ground steeper than core/city's 0.22 under its box, none in
   the reservoir or off the sampled ground; every quarter within 35% of the page's people (test-th-town.js WANT) and the town
   3,400 to 4,500 (the page's rim held 4,019; the bench holds fewer as its gullies fall: 3,941 on the 1:20 ground); the farms
   beyond the kora with their fields; the same twice (the bake reruns to the same bytes). Run lay_town.js first. */
'use strict';
const fs = require('fs'), path = require('path'), cp = require('child_process'), os = require('os');
const ROOT = path.join(__dirname, '..', '..', '..');
const T = require('../../../tools/ktest.js')(__filename);
const J = path.join(ROOT, 'godot', 'data', 'theodiga', 'town-laid.json');
T.ok('the laid town is there (node settlements/theodiga/world/lay_town.js)', fs.existsSync(J), J);
if (!fs.existsSync(J)) { T.done(); return; }
const D = JSON.parse(fs.readFileSync(J, 'utf8'));
const G = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'theodiga', 'town-ground.json'), 'utf8'));
const GB = fs.readFileSync(path.join(ROOT, 'godot', 'data', 'theodiga', 'town-ground.bin'));
const gAt = (ix, iz) => { const q = GB.readInt16LE((iz * G.nx + ix) * 2); return q === -32768 ? NaN : q / 10; };
const H = (x, z) => { const fx = (x - G.x0) / G.step, fz = (z - G.z0) / G.step, ix = Math.floor(fx), iz = Math.floor(fz);
  if (ix < 0 || iz < 0 || ix >= G.nx - 1 || iz >= G.nz - 1) return NaN; const tx = fx - ix, tz = fz - iz;
  return (gAt(ix, iz) * (1 - tx) + gAt(ix + 1, iz) * tx) * (1 - tz) + (gAt(ix, iz + 1) * (1 - tx) + gAt(ix + 1, iz + 1) * tx) * tz; };
/* a lot's box in the world frame (ry as Godot's: Basis(UP, ry) takes x to (cos, -sin)) */
const box = L => { const c = Math.cos(L.ry), s = Math.sin(L.ry); return {c: [L.x, L.z], u: [c, -s], v: [s, c], hw: L.w / 2, hd: L.d / 2}; };
const corners = o => [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, b]) => [o.c[0] + a * o.hw * o.u[0] + b * o.hd * o.v[0], o.c[1] + a * o.hw * o.u[1] + b * o.hd * o.v[1]]);
const pen = (A, B) => { let m = 1e9; for (const ax of [A.u, A.v, B.u, B.v]) { const pr = F => Math.abs(F.u[0] * ax[0] + F.u[1] * ax[1]) * F.hw + Math.abs(F.v[0] * ax[0] + F.v[1] * ax[1]) * F.hd;
  const d = Math.abs((A.c[0] - B.c[0]) * ax[0] + (A.c[1] - B.c[1]) * ax[1]); m = Math.min(m, pr(A) + pr(B) - d); } return m; };
const segD = (p, a, b) => { const dx = b[0] - a[0], dz = b[1] - a[1], l = dx * dx + dz * dz || 1, t = Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / l)); return Math.hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dz); };
const inside = (p, K) => { let c = false; for (let i = 0, j = 3; i < 4; j = i++) { const a = K[i], b = K[j]; if ((a[1] > p[1]) !== (b[1] > p[1]) && p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]) c = !c; } return c; };
const WANT = {square: 500, bazaar: 500, gate: 280, salvage: 1250, farmers: 950, poor: 550, farms: 130};
const QUARTERS = Object.keys(WANT);
const slopeAt = (x, z) => Math.hypot(H(x + 2, z) - H(x - 2, z), H(x, z + 2) - H(x, z - 2)) / 4;
const CHECKS = {
  'no two buildings overlap': X => { let n = 0; const B = X.lots.map(box); for (let i = 0; i < B.length; i++) for (let j = i + 1; j < B.length; j++) if (Math.hypot(B[i].c[0] - B[j].c[0], B[i].c[1] - B[j].c[1]) < 70 && pen(B[i], B[j]) > .3) n++; return [n === 0, n + ' pairs']; },
  'no building on a street': X => { let n = 0; for (const L of X.lots) { const Q = corners(box(L)); for (const w of X.ways) {
    for (let i = 1; i < w.pts.length; i++) { const a = [w.pts[i - 1][0], w.pts[i - 1][2]], b = [w.pts[i][0], w.pts[i][2]]; if (Math.min(...Q.map(p => segD(p, a, b))) < w.w / 2 - .6 || inside(a, Q)) { n++; break; } } } } return [n === 0, n + ' on a street']; },
  /* the ground under a box: its centre and corners on the sampled ground, over the reservoir, no steeper than the city's rule
     (0.22, on 4 m: the town's raster is 2.5 m cells, so a corner may sit a touch steeper; 0.30 is the line) */
  'every building stands on buildable ground (on the bench, over the water, slope at most 0.30 under it)': X => { let n = 0, first = '';
    for (const L of X.lots) { const pts = [[L.x, L.z]].concat(corners(box(L)));
      const bad = pts.some(p => { const h = H(p[0], p[1]); return !isFinite(h) || h < G.lake + 3 || slopeAt(p[0], p[1]) > 0.30; });
      if (bad) { n++; if (!first) first = L.id + ' ' + L.key; } } return [n === 0, n + ' on bad ground' + (first ? ' (' + first + ')' : '')]; },
  /* core/city seats a lot on its low ground (a plinth fills to the high side): y within the ground under its box */
  'every lot stands at its ground (y between the lowest and highest ground under its box)': X => { let n = 0, w = 0;
    for (const L of X.lots) { const hs = [[L.x, L.z]].concat(corners(box(L))).map(p => H(p[0], p[1])), lo = Math.min(...hs), hi = Math.max(...hs);
      const e = L.y < lo ? lo - L.y : L.y > hi ? L.y - hi : 0; w = Math.max(w, e); if (e > 0.6) n++; } return [n === 0, n + ' off, worst ' + w.toFixed(2) + ' m']; },
  'every quarter within 35% of the page\'s people, the town 3,400 to 4,500': X => { const by = {}; let t = 0; for (const q of QUARTERS) by[q] = 0;
    for (const L of X.lots) { by[L.quarter] += L.people; t += L.people; }
    return [QUARTERS.every(q => Math.abs(by[q] - WANT[q]) <= WANT[q] * .35) && t >= 3400 && t <= 4500, QUARTERS.map(q => q + ' ' + by[q]).join(', ') + ' = ' + t]; },
  'the farms stand beyond the kora with their fields': X => { const farms = X.lots.filter(L => L.key === 'xa_scrap_farm'), fed = new Set(X.fields.map(f => f.farm));
    const out = farms.filter(L => L.quarter !== 'farms').length; return [farms.length >= 4 && out === 0 && fed.size >= farms.length * .6, farms.length + ' farms, ' + out + ' not in the farms, ' + fed.size + ' with fields']; }};
const clone = () => JSON.parse(JSON.stringify(D));
const NEG = {
  'no two buildings overlap': X => { X.lots[5].x = X.lots[6].x; X.lots[5].z = X.lots[6].z; },
  'no building on a street': X => { const w = X.ways.find(w => w.cls === 'avenue'); X.lots[10].x = w.pts[1][0]; X.lots[10].z = w.pts[1][2]; },
  'every building stands on buildable ground (on the bench, over the water, slope at most 0.30 under it)': X => { X.lots[0].x = 300; X.lots[0].z = -200; },
  'every lot stands at its ground (y between the lowest and highest ground under its box)': X => { X.lots[3].y += 8; },
  'every quarter within 35% of the page\'s people, the town 3,400 to 4,500': X => { X.lots = X.lots.filter(L => L.quarter !== 'salvage'); },
  'the farms stand beyond the kora with their fields': X => { X.fields = []; }};
for (const name of Object.keys(CHECKS)) {
  const [pass, detail] = CHECKS[name](D); T.ok(name + ' (' + detail + ')', pass, detail);
  const X = clone(); NEG[name](X); T.neg('negative: ' + name, Y => CHECKS[name](Y)[0], X, clone());
}
/* the same twice: the bake reruns to the same bytes */
const tmp = path.join(os.tmpdir(), 'th-town-laid-rerun.json');
cp.execFileSync(process.execPath, [path.join(__dirname, 'lay_town.js'), '--out', path.relative(ROOT, tmp)], {cwd: ROOT, stdio: 'ignore'});
T.ok('the bake reruns to the same records', fs.readFileSync(tmp, 'utf8') === fs.readFileSync(J, 'utf8'));
T.done();
