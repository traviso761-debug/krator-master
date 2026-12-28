/* node settlements/theodiga/world/test-th-town-world.js: Theodiga's town on the real ground (lay_town.js ->
   godot/data/theodiga/town-laid.json, src/40-th-town.js set down on the east bench). Each check with a negative (tools/ktest.js):
   no two buildings overlap; none stands on a street; none on ground steeper than core/city's 0.22 under its box, none in
   the reservoir or off the sampled ground; every quarter within 35% of the page's people (test-th-town.js WANT) and the town
   3,400 to 4,500 (the page's rim held 4,019; the bench holds fewer as its gullies fall: 3,941 on the 1:20 ground); the farms
   beyond the kora with their fields; the terrace streets benched level, their walls standing, no building on a
   bench's cut; the leat falling joined to its head cistern over the ground, clear of the
   buildings and streets; the same twice (the bake reruns to the same bytes). Run lay_town.js first. */
'use strict';
const fs = require('fs'), path = require('path'), cp = require('child_process'), os = require('os');
const ROOT = path.join(__dirname, '..', '..', '..');
const T = require('../../../tools/ktest.js')(__filename);
const J = path.join(ROOT, 'godot', 'data', 'theodiga', 'town-laid.json');
T.ok('the laid town is there (node settlements/theodiga/world/lay_town.js)', fs.existsSync(J), J);
if (!fs.existsSync(J)) { T.done(); return; }
const D = JSON.parse(fs.readFileSync(J, 'utf8'));
/* the benches' cut ground beside the records (lay_town.js town-cut.bin) */
if (D.bench_cut) { const b = fs.readFileSync(path.join(path.dirname(J), D.bench_cut.file)); D.cutGrid = Array.from(new Float32Array(b.buffer.slice(b.byteOffset, b.byteOffset + b.length))); }
const G = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'theodiga', 'town-ground.json'), 'utf8'));
const GB = fs.readFileSync(path.join(ROOT, 'godot', 'data', 'theodiga', 'town-ground.bin'));
const gAt = (ix, iz) => { const q = GB.readInt16LE((iz * G.nx + ix) * 2); return q === -32768 ? NaN : q / 10; };
const H = (x, z) => { const fx = (x - G.x0) / G.step, fz = (z - G.z0) / G.step, ix = Math.floor(fx), iz = Math.floor(fz);
  if (ix < 0 || iz < 0 || ix >= G.nx - 1 || iz >= G.nz - 1) return NaN; const tx = fx - ix, tz = fz - iz;
  return (gAt(ix, iz) * (1 - tx) + gAt(ix + 1, iz) * tx) * (1 - tz) + (gAt(ix, iz + 1) * (1 - tx) + gAt(ix + 1, iz + 1) * tx) * tz; };
/* the ground Godot draws the town on: the cut ground (town-cut.bin) where it reaches, else the bake's */
const Hc = (x, z, X) => { const M = (X || D).bench_cut, g = (X || D).cutGrid; if (!M || !g) return H(x, z);
  const fx = (x - M.cx + M.ghalf) / M.cell, fz = (z - M.cz + M.ghalf) / M.cell, i = Math.floor(fx), j = Math.floor(fz);
  if (i < 0 || j < 0 || i >= M.n - 1 || j >= M.n - 1) return H(x, z); const tx = fx - i, tz = fz - j, n = M.n;
  return (g[j * n + i] * (1 - tx) + g[j * n + i + 1] * tx) * (1 - tz) + (g[(j + 1) * n + i] * (1 - tx) + g[(j + 1) * n + i + 1] * tx) * tz; };
/* a lot's box in the world frame (ry as Godot's: Basis(UP, ry) takes x to (cos, -sin)) */
const box = L0 => { const L = L0.box || L0, c = Math.cos(L.ry), s = Math.sin(L.ry); return {c: [L.x, L.z], u: [c, -s], v: [s, c], hw: L.w / 2, hd: L.d / 2}; };   /* the hill town's lots carry their footprint box (hill_town.js) */
/* the hill town's forms (PLAN-PROVINCE.md 2d): a slope house takes the drop from its street floor to its back's lowest ground up to
   its form's take (XSMOD.takes, XATMOD.takes; +0.3 m for the bake's 4 m cells), a fixed building its podium up to PODIUM */
const LOADF = f => require('vm').runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), {filename: f});
['core/rand/08-core-rand.js', 'core/modhouse/10-core-modhouse.js', 'kits/xanadu/extra/88s-xs-mod-record.js', 'kits/xanadu/extra/88p-xa-mod-record.js', 'kits/xanadu/extra/88ob-xat-record.js', 'kits/qiblai/src/89q6a-qb-mod-record.js'].forEach(LOADF);
const PODIUM = {civic: require('./hill_town.js').PODIUM_ROW.civic, work: require('./hill_town.js').PODIUM_ROW.fixed};   /* a terrace row's battered podium */
const WALL_LIM = require('./hill_town.js').WALL_MAX_FIXED + 1, COURSE_LIM = 12;
const baseMax = require('./hill_town.js').baseMax, BENCH_KEEP = require('./hill_town.js').BENCH_KEEP;   /* the terrace-stone base under a house's deepest undercroft */
const takeMax = L => { const w = (L.key.match(/_(poor|middle|rich)/) || [])[1], T = L.kit === 'xanadu-atitlan' ? XATMOD.takes(w) : L.kit === 'qiblai' ? QMOD.takes(w) : XSMOD.takes(w); return T[L.form] ? T[L.form].take[1] + baseMax(w) : NaN; };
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
  'every building stands on buildable ground (over the water; on the bench slope at most 0.30, on the hill its form takes the drop)': X => { let n = 0, first = '';
    for (const L of X.lots) { const B = box(L), pts = [B.c].concat(corners(B)), hill = L.form != null || L.podium != null;
      let bad = pts.some(p => { const h = H(p[0], p[1]); return !isFinite(h) || h < G.lake + 3 || (!hill && slopeAt(p[0], p[1]) > 0.30); });
      if (!bad && hill) { const lo = Math.min(...pts.map(p => H(p[0], p[1])));
        if (L.form != null) bad = !(L.y - lo <= takeMax(L) + 0.3); else bad = !(L.y - lo <= (PODIUM[L.kind] || 7) + 0.3); }
      if (bad) { n++; if (!first) first = L.id + ' ' + L.key; } } return [n === 0, n + ' on bad ground' + (first ? ' (' + first + ')' : '')]; },
  /* core/city seats a lot on its low ground (a plinth fills to the high side): y within the ground under its box, the cut ground
     where the benches' terraces are (a row's buildings stand on its terrace, cut level with the street) */
  'every lot stands at its ground (y between the lowest and highest ground under its box)': X => { let n = 0, w = 0;
    for (const L of X.lots) { const hs = [[L.x, L.z]].concat(corners(box(L))).map(p => Hc(p[0], p[1], X)), lo = Math.min(...hs), hi = Math.max(...hs);
      const e = L.y < lo ? lo - L.y : L.y > hi ? L.y - hi : 0; w = Math.max(w, e); if (e > 0.6) n++; } return [n === 0, n + ' off, worst ' + w.toFixed(2) + ' m']; },
  'every quarter within 35% of the page\'s people, the town 3,400 to 4,500': X => { const by = {}; let t = 0; for (const q of QUARTERS) by[q] = 0;
    for (const L of X.lots) { by[L.quarter] += L.people; t += L.people; }
    return [QUARTERS.every(q => Math.abs(by[q] - WANT[q]) <= WANT[q] * .35) && t >= 3400 && t <= 4500, QUARTERS.map(q => q + ' ' + by[q]).join(', ') + ' = ' + t]; },
  'the farms stand beyond the kora with their fields': X => { const farms = X.lots.filter(L => L.key === 'xa_scrap_farm'), fed = new Set(X.fields.map(f => f.farm));
    const out = farms.filter(L => L.quarter !== 'farms').length; return [farms.length >= 4 && out === 0 && fed.size >= farms.length * .6, farms.length + ' farms, ' + out + ' not in the farms, ' + fed.size + ' with fields']; },
  /* the leat (leat.js, PLAN-PROVINCE.md 2b): its water falls all the way, joined segment to segment, the ground under its channel
     out to the lining below its water (so it shows), and it ends at the head cistern, whose water is no higher than its own */
  'the leat falls joined to its head cistern, its water over the ground': X => { const W = X.water; if (!W || !W.leat.length) return [false, 'no leat'];
    let rise = 0, gap = 0, buried = 0, worst = -1e9; const S = W.leat, ends = s => { const c = Math.cos(s.yaw), n = -Math.sin(s.yaw), h = s.len / 2 - .3; return [[s.x - c * h, s.z - n * h], [s.x + c * h, s.z + n * h]]; };
    for (let i = 0; i < S.length; i++) { const s = S[i], c = Math.cos(s.yaw), n = -Math.sin(s.yaw);
      if (i && s.level > S[i - 1].level + 1e-6) rise++;
      if (i) gap = Math.max(gap, Math.hypot(ends(S[i - 1])[1][0] - ends(s)[0][0], ends(S[i - 1])[1][1] - ends(s)[0][1]));
      let m = -1e9; for (let t = -s.len / 2 + .3; t <= s.len / 2 - .3; t += 1) for (const q of [-s.w / 2 - .6, 0, s.w / 2 + .6]) m = Math.max(m, H(s.x + c * t + n * q, s.z + n * t - c * q));
      worst = Math.max(worst, m - s.level); if (m > s.level - .1) buried++; }
    const C = W.works.find(w => w.role === 'head cistern'), last = ends(S[S.length - 1])[1], far = C ? Math.hypot(C.x - last[0], C.z - last[1]) : 1e9;
    return [rise === 0 && gap < .5 && buried === 0 && C && far < C.hx + 14 && C.level <= S[S.length - 1].level,
      S.length + ' segments, ' + rise + ' rising, widest joint ' + gap.toFixed(2) + ' m, ' + buried + ' buried (worst ' + worst.toFixed(2) + ' m), cistern ' + far.toFixed(1) + ' m on']; },
  /* the terrace streets' benches (hill_town.js): one a terrace street, cut (its deck no higher than the ground at its downhill
     edge), walkable along (at most 0.15 a 2 m step), its uphill wall no taller than 6 m, 9 m with a level verge (APRON) at its foot,
     and with its buildings' terrace before it (pts [6], the owner 2026-12-19: fronts outward) WALL_MAX_FIXED and a metre; stepped
     (pts [7] the ledge, [8] the upper course's foot; the owner 2026-12-20: "break up the walls") no course over COURSE_LIM */
  'every terrace street is benched level into the slope, its wall standing': X => { const B = X.benches || [], rowsN = X.ways.filter(w => w.row).length;
    let built = 0, steep = 0, tall = 0, worst = 0;
    for (const b of B) { const P = b.pts; for (let i = 0; i < P.length; i++) { const q = P[i], dn = H(q[0] + q[3] * b.w / 2, q[1] + q[4] * b.w / 2);
      if (q[2] > dn + .05) built++; const hc = q.length > 8 ? Math.max(q[7] - q[2], q[8] > 0 ? q[5] - q[7] : 0) : q[5] - q[2];
      if (hc > (q.length > 8 ? COURSE_LIM : q.length > 6 ? WALL_LIM : b.apron ? 9 : 6)) tall++; worst = Math.max(worst, hc);
      if (i && Math.abs(q[2] - P[i - 1][2]) / (Math.hypot(q[0] - P[i - 1][0], q[1] - P[i - 1][1]) || 1) > .15) steep++; } }
    return [B.length === rowsN && rowsN > 5 && built === 0 && steep === 0 && tall === 0, B.length + ' benches of ' + rowsN + ' terrace streets, ' + built + ' built up, ' + steep + ' too steep along, ' + tall + ' walls over their limit (tallest course ' + worst.toFixed(1) + ')']; },
  /* no building stands in a bench's wall or past it (a row's buildings stand on its terrace, between the street and the wall's
     foot: the street's half width and the point's verge, pts [6]; the wall's batter and coping behind) */
  'no building on a bench cut or its wall': X => { let n = 0, first = '';
    for (const L of X.lots) { const K = corners(box(L)), Q = [];   /* its outline every metre, not its corners only */
      for (let e = 0; e < 4; e++) { const p = K[e], r = K[(e + 1) % 4], m = Math.ceil(Math.hypot(r[0] - p[0], r[1] - p[1])); for (let t = 0; t < m; t++) Q.push([p[0] + (r[0] - p[0]) * t / m, p[1] + (r[1] - p[1]) * t / m]); }
      for (const b of X.benches || []) { const P = b.pts; let hit = false;
      for (let i = 1; i < P.length && !hit; i++) { const qa = P[i - 1], qc = P[i], a = [qa[0], qa[1]], c = [qc[0], qc[1]], dx = c[0] - a[0], dz = c[1] - a[1], l2 = dx * dx + dz * dz || 1;
        const dn = [(qa[3] + qc[3]) / 2, (qa[4] + qc[4]) / 2];
        for (const q of Q) { const t = ((q[0] - a[0]) * dx + (q[1] - a[1]) * dz) / l2; if (t <= 0 || t >= 1) continue;
          const back = -((q[0] - a[0] - t * dx) * dn[0] + (q[1] - a[1] - t * dz) * dn[1]); if (back <= 0) continue;
          const ap = (qa.length > 6 ? qa[6] + (qc[6] - qa[6]) * t : (b.apron || 0) + BENCH_KEEP), foot = b.w / 2 + ap, ht = Math.max(qa[5] - qa[2], qc[5] - qc[2]);
          if (back > foot - .1 && back < foot + b.wall_t + ht * b.batter + .3) { hit = true; break; } } }
      if (hit) { n++; if (!first) first = L.id + ' on ' + b.row; break; } } }
    return [n === 0, n + ' in a bench wall' + (first ? ' (' + first + ')' : '')]; },
  /* the benches' cut ground (town-cut.bin), what Godot draws the town on and cuts the region's ground with: the bake's ground
     (within 2 cm) at every sampled node more than 6 m past a bench's verge (APRON) from its line (and past the walk along a top, lay_town.js TOP_WALK), and at least a metre under it on each bench's uphill
     half (the cut is there) */
  'the cut ground is the bake\'s but for the benches, cut on each': X => { const M = X.bench_cut; if (!M || !X.cutGrid) return [false, 'no cut ground'];
    const n = M.n, g = X.cutGrid, x0 = M.cx - M.ghalf, z0 = M.cz - M.ghalf, pts = (X.benches || []).flatMap(b => b.pts), R = 6 + (M.top_walk ? M.top_walk.w + 2 : 0) + Math.max(0, ...(X.benches || []).map(b => b.apron || 0), ...pts.map(q => q.length > 8 && q[8] > 0 ? q[8] + (q[5] - q[7]) / 8 + 1 : q.length > 6 ? q[6] + (q[5] - q[2]) / 8 + 1 : 0));
    const BIN = Math.ceil(R);   /* (the bins as wide as R: at 16 m a node 35 m from the nearest point read as far) */
    const bins = new Map(); for (const q of pts) { const k = Math.floor(q[0] / BIN) + ',' + Math.floor(q[1] / BIN); if (!bins.has(k)) bins.set(k, []); bins.get(k).push(q); }
    const near = (x, z) => { for (let a = -1; a <= 1; a++) for (let c = -1; c <= 1; c++) for (const q of bins.get((Math.floor(x / BIN) + a) + ',' + (Math.floor(z / BIN) + c)) || []) if (Math.hypot(q[0] - x, q[1] - z) < R) return true; return false; };
    let far = 0, off = 0, worst = 0;
    for (let j = 3; j < n; j += 17) for (let i = 5; i < n; i += 17) { const x = x0 + i * M.cell, z = z0 + j * M.cell; if (near(x, z)) continue; const h = H(x, z); if (!isFinite(h)) continue;
      far++; const e = Math.abs(g[j * n + i] - h); worst = Math.max(worst, e); if (e > .02) off++; }
    let cutN = 0, uncut = 0;
    for (const b of X.benches) for (let i = 1; i < b.pts.length - 1; i += 5) { const q = b.pts[i]; if (q[5] - q[2] < 1.5) continue; const x = q[0] - q[3] * (b.w / 2 - .3), z = q[1] - q[4] * (b.w / 2 - .3);
      const fi = Math.round((x - x0) / M.cell), fj = Math.round((z - z0) / M.cell); cutN++; if (!(g[fj * n + fi] < H(x, z) - .5)) uncut++; }
    return [far > 500 && off === 0 && cutN > 50 && uncut === 0, far + ' far nodes, ' + off + ' off the bake (worst ' + worst.toFixed(3) + ' m); ' + uncut + ' of ' + cutN + ' bench points uncut']; },
  /* the water's works stand clear of every building and street */
  'the leat and its cistern clear of the buildings and streets': X => { const W = X.water; if (!W) return [false, 'no water'];
    const P = W.leat.map(s => ({c: [s.x, s.z], u: [Math.cos(s.yaw), -Math.sin(s.yaw)], v: [Math.sin(s.yaw), Math.cos(s.yaw)], hw: s.len / 2, hd: s.w / 2 + .6}))
      .concat(W.works.map(w => ({c: [w.x, w.z], u: [Math.cos(w.yaw), -Math.sin(w.yaw)], v: [Math.sin(w.yaw), Math.cos(w.yaw)], hw: w.hx, hd: w.hz})));
    let lots = 0, st = 0; const B = X.lots.map(box);
    for (const p of P) { for (const b of B) if (Math.hypot(b.c[0] - p.c[0], b.c[1] - p.c[1]) < 60 && pen(p, b) > 0) { lots++; break; }
      const Q = corners(p); for (const w of X.ways) { let hit = false; for (let i = 1; i < w.pts.length && !hit; i++) { const a = [w.pts[i - 1][0], w.pts[i - 1][2]], b = [w.pts[i][0], w.pts[i][2]];
        if (Math.min(...Q.concat([p.c]).map(q => segD(q, a, b))) < w.w / 2) hit = true; } if (hit) { st++; break; } } }
    return [lots === 0 && st === 0, P.length + ' pieces, ' + lots + ' on a building, ' + st + ' on a street']; }};
const clone = () => JSON.parse(JSON.stringify(D));
/* the owner's mix (2026-12-14, PLAN-PROVINCE.md 9a): the houses about 70% Scrap Xanadu, 20% Qiblai, 10% classic Xanadu (the Atitlan
   stone houses) by lot count, each within 4 points; every Qiblai house on its own slope form's take (the takes check above) */
CHECKS['the houses are about 70% scrap, 20% Qiblai, 10% classic Xanadu by lot count'] = X => { const H = X.lots.filter(L => L.kind === 'house'), n = H.length || 1,
  c = k => H.filter(L => L.kit === k).length / n, sh = [c('xanadu-scrap'), c('qiblai'), c('xanadu-atitlan')];
  return [Math.abs(sh[0] - .7) <= .04 && Math.abs(sh[1] - .2) <= .04 && Math.abs(sh[2] - .1) <= .04, sh.map(v => (100 * v).toFixed(1) + '%').join(' / ') + ' of ' + H.length + ' houses'];
};
/* the town laid compactly (the owner, 2026-12-17): no terrace street is cut and walled with nothing on it, and none stands above
   the highest built one (rows 7-17 had stood empty between the houses and the civic buildings on the shoulder) */
CHECKS['every terrace street has buildings on it'] = X => { const used = new Set();
  for (const L of X.lots) { if (L.terrace) used.add(String(L.terrace).split('.')[0]); if (L.row && L.row !== 'strip') used.add(L.row); }
  const rows = X.ways.filter(w => w.row).map(w => w.row), empty = rows.filter(r => !used.has(r));
  return [rows.length > 5 && empty.length === 0, rows.length + ' terrace streets, ' + (empty.length ? 'empty: ' + empty.join(' ') : 'none empty')]; };
/* (2026-12-23: between the flights the top fell 4 to 5 m under the next street, a bank of bare rock over the wall) */
CHECKS['the walls carried up to the next street where it runs just behind'] = X => { let low = 0, n = 0;
  for (const b of X.benches) for (const q of b.pts) { const back = q[8] > 0 ? q[8] + (q[5] - q[7]) * b.batter + b.wall_t : b.w / 2 + (q[6] || 0) + (q[5] - q[2]) * b.batter + b.wall_t, x = q[0] - q[3] * back, z = q[1] - q[4] * back;
    let up = null, bd = b.w / 2 + 7; for (const c of X.benches) if (c !== b) for (const p of c.pts) if (p[2] > q[2] + 5 && p[2] < q[2] + 25) { const d = Math.hypot(p[0] - x, p[1] - z); if (d < bd) { bd = d; up = p[2]; } }
    if (up != null) { n++; if (q[5] < up - 1.2) low++; } }
  return [n > 700 && low === 0, low + ' of ' + n + ' low']; };
const NEG = {
  'the walls carried up to the next street where it runs just behind': X => { X.benches[3].pts[40][5] -= 4.5; },
  'every terrace street has buildings on it': X => { const w = X.ways.find(w => w.row), b = X.benches.find(b => b.row === w.row);
    X.ways.push(Object.assign({}, w, {row: 't99_0', pts: w.pts.map(p => [p[0] + 60, p[1] + 47, p[2]])})); X.benches.push(Object.assign({}, b, {row: 't99_0'})); },
  'the houses are about 70% scrap, 20% Qiblai, 10% classic Xanadu by lot count': X => { for (const L of X.lots) if (L.kit === 'qiblai' && L.kind === 'house') L.kit = 'xanadu-scrap'; },
  'no two buildings overlap': X => { const A = X.lots[5], B = X.lots[6]; A.x = B.x; A.z = B.z; if (A.box) Object.assign(A.box, {x: B.box ? B.box.x : B.x, z: B.box ? B.box.z : B.z}); },   /* move the footprint box too */
  'no building on a street': X => { const w = X.ways.find(w => w.cls === 'avenue'), L = X.lots[10]; L.x = w.pts[1][0]; L.z = w.pts[1][2]; if (L.box) Object.assign(L.box, {x: L.x, z: L.z}); },
  'every building stands on buildable ground (over the water; on the bench slope at most 0.30, on the hill its form takes the drop)': X => { const L = X.lots.find(q => q.form === 'two-tall' && !/_rich/.test(q.key)) || X.lots[0]; L.form = 'cellar'; },   /* (a rich house's 5 m base can take a cellar's shortfall) */
  'every lot stands at its ground (y between the lowest and highest ground under its box)': X => { X.lots[3].y += 8; },
  'every quarter within 35% of the page\'s people, the town 3,400 to 4,500': X => { X.lots = X.lots.filter(L => L.quarter !== 'salvage'); },
  'the farms stand beyond the kora with their fields': X => { X.fields = []; },
  'the leat falls joined to its head cistern, its water over the ground': X => { X.water.leat[40].level -= 3; },
  'every terrace street is benched level into the slope, its wall standing': X => { const q = X.benches[2].pts[5]; q[2] += 3; },
  'no building on a bench cut or its wall': X => { const b = X.benches[3], q = b.pts[Math.floor(b.pts.length / 2)], L = X.lots.find(l => l.box), off = b.w / 2 + (q.length > 6 ? q[6] : b.apron || 0) + 1.0;
    Object.assign(L.box, {x: q[0] - q[3] * off, z: q[1] - q[4] * off}); L.x = L.box.x; L.z = L.box.z; },
  'the cut ground is the bake\'s but for the benches, cut on each': X => { const M = X.bench_cut, g = X.cutGrid, j = 3 + 17 * 20; for (let i = 0; i < M.n; i++) g[j * M.n + i] += 1; },
  'the leat and its cistern clear of the buildings and streets': X => { const C = X.water.works[0], L = X.lots[0]; C.x = L.x; C.z = L.z; }};
for (const name of Object.keys(CHECKS)) {
  const [pass, detail] = CHECKS[name](D); T.ok(name + ' (' + detail + ')', pass, detail);
  const X = clone(); NEG[name](X); T.neg('negative: ' + name, Y => CHECKS[name](Y)[0], X, clone());
}
/* the same twice: the bake reruns to the same bytes */
const tmp = path.join(os.tmpdir(), 'th-town-laid-rerun.json');
cp.execFileSync(process.execPath, [path.join(__dirname, 'lay_town.js'), '--out', path.relative(ROOT, tmp)], {cwd: ROOT, stdio: 'ignore'});
T.ok('the bake reruns to the same records', fs.readFileSync(tmp, 'utf8') === fs.readFileSync(J, 'utf8'));
T.done();
