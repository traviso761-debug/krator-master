/* node settlements/theodiga/world/test-th-villages.js: Theodiga's villages (lay_villages.js -> godot/data/theodiga/villages-laid.json;
   PLAN-PROVINCE.md 9a). Each check with a negative (tools/ktest.js): every key is in the pack its lot names; the houses keep the
   owner's 70/20/10 (scrap Xanadu, Qiblai, classic Xanadu as Atitlan) within 12 points; no two village buildings overlap and none
   overlaps the town's; every building but the landing stands above Lake Theodiga (+190.9 in the dam frame), the landing out over
   it; the dock village's wall houses step down in the kits' slope forms; each village's people are its census's and in its
   bounds (dock 120-150, bench 200-300); the same twice (the bake reruns to the same bytes). Run lay_villages.js first. */
'use strict';
const fs = require('fs'), path = require('path'), cp = require('child_process');
const ROOT = path.join(__dirname, '..', '..', '..');
const T = require('../../../tools/ktest.js')(__filename);
const J = path.join(ROOT, 'godot', 'data', 'theodiga', 'villages-laid.json');
T.ok('the laid villages are there (node settlements/theodiga/world/lay_villages.js)', fs.existsSync(J), J);
if (!fs.existsSync(J)) { T.done(); return; }
const D = JSON.parse(fs.readFileSync(J, 'utf8'));
const TOWN = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'theodiga', 'town-laid.json'), 'utf8'));
const LAKE = 190.9;
/* the packs' prototypes, by kit */
const PROTOS = {};
for (const kit of new Set(D.lots.map(L => L.kit))) {
  const f = path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits', kit + '.glb.json');
  PROTOS[kit] = fs.existsSync(f) ? JSON.parse(fs.readFileSync(f, 'utf8')).prototypes || {} : {};
}
const inPack = L => Object.keys(PROTOS[L.kit] || {}).some(k => k.startsWith(L.key + '#'));
const missing = lots => lots.filter(L => !inPack(L)).map(L => L.kit + ':' + L.key);
T.ok('every lot\'s key is in its kit\'s pack', missing(D.lots).length === 0, missing(D.lots).slice(0, 6).join(', '));
T.neg('  a key no pack holds is caught', lots => missing(lots).length === 0, [{kit: 'xanadu', key: 'xa_no_such_thing'}], [D.lots[0]]);
/* the mix */
const mix = lots => { const H = lots.filter(L => L.role === 'house'), n = H.length || 1, f = k => H.filter(L => L.kit === k).length / n;
  return {n: H.length, scrap: f('xanadu-scrap'), qb: f('qiblai'), atl: f('xanadu-atitlan')}; };
const mixOk = M => Math.abs(M.scrap - 0.7) < 0.12 && Math.abs(M.qb - 0.2) < 0.12 && Math.abs(M.atl - 0.1) < 0.12;
const M = mix(D.lots);
T.ok('the houses keep the owner\'s 70/20/10 (within 12 points)', M.n > 30 && mixOk(M), JSON.stringify(M));
T.neg('  all scrap fails the mix', mixOk, {scrap: 1, qb: 0, atl: 0}, {scrap: 0.7, qb: 0.2, atl: 0.1});
/* boxes */
const boxOf = L => L.box || {x: L.x, z: L.z, w: L.w, d: L.d, ry: L.ry};
const corners = b => { const c = Math.cos(b.ry || 0), s = Math.sin(b.ry || 0);
  return [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, e]) => [b.x + a * b.w / 2 * c + e * b.d / 2 * s, b.z - a * b.w / 2 * s + e * b.d / 2 * c]); };
const pen = (A, B) => { let m = Infinity; for (const P of [A, B]) for (let i = 0; i < 4; i++) { const e = [P[(i + 1) % 4][0] - P[i][0], P[(i + 1) % 4][1] - P[i][1]], l = Math.hypot(e[0], e[1]) || 1, ax = [-e[1] / l, e[0] / l];
  const pr = Q => Q.map(q => q[0] * ax[0] + q[1] * ax[1]), a = pr(A), b = pr(B); m = Math.min(m, Math.min(Math.max(...a), Math.max(...b)) - Math.max(Math.min(...a), Math.min(...b))); } return m; };
const clashes = (lots, others, self) => { const out = [], C = lots.map(L => corners(boxOf(L))), O = (others || []).map(L => corners(boxOf(L)));
  for (let i = 0; i < C.length; i++) for (let j = self ? i + 1 : 0; j < (self ? C.length : O.length); j++) if (pen(C[i], self ? C[j] : O[j]) > 0.3) out.push(lots[i].id + '/' + (self ? lots[j].id : others[j].id)); return out; };
const own = clashes(D.lots, null, true);
T.ok('no two village buildings overlap (0.3 m)', own.length === 0, own.slice(0, 6).join(', '));
T.neg('  a lot set on another is caught', lots => clashes(lots, null, true).length === 0, [D.lots[0], Object.assign({}, D.lots[0], {id: 'copy'})], [D.lots[0]]);
const near = TOWN.lots.filter(L => D.lots.some(V => Math.hypot(V.x - L.x, V.z - L.z) < 120));
const withTown = clashes(D.lots, near, false);
T.ok('no village building overlaps the town\'s', withTown.length === 0, withTown.slice(0, 6).join(', ') + ' (' + near.length + ' town lots within 120 m)');
T.neg('  a town lot laid as a village lot is caught', lots => clashes(lots, TOWN.lots.slice(0, 1), false).length === 0, [TOWN.lots[0]], [D.lots[0]]);
/* the lake */
const wet = lots => lots.filter(L => L.role !== 'landing' && L.ground.lo < LAKE + 1);
T.ok('every building but the landing stands above the lake', wet(D.lots).length === 0, wet(D.lots).map(L => L.id).join(', '));
T.neg('  a building on the lake\'s edge is caught', lots => wet(lots).length === 0, [Object.assign({}, D.lots[0], {ground: {lo: LAKE, hi: LAKE + 1}})], [D.lots[0]]);
const land = D.lots.filter(L => L.role === 'landing');
T.ok('the landings (the dock village\'s, the reed hamlet\'s) stand out over the water at the lake\'s level', land.length === 2 && land.every(L => L.fixed_y && Math.abs(L.y - LAKE) < 1 && L.ground.lo < LAKE - 1),
  land.map(L => L.key + ' y ' + L.y + ' bed ' + L.ground.lo).join(', '));
/* the wall houses' forms */
const wallH = D.lots.filter(L => L.terrace), deep = wallH.filter(L => /^(one|two)/.test(L.form || ''));
T.ok('the dock village\'s wall houses step down in the kits\' slope forms (their keys name the form)', wallH.length >= 6 && deep.length >= wallH.length / 2 && wallH.every(L => L.form === 'flat' || L.key.includes(L.form)),
  wallH.length + ' on the wall, ' + deep.length + ' with an undercroft');
/* the census */
const pops = {'th.village.dock': [120, 150], 'th.village.bench': [200, 300], 'th.village.notch': [80, 130], 'th.village.reed': [80, 130],
  'th.village.falls': [400, 500], 'th.village.dhom': [400, 500]};
const census = V => { const people = D.lots.filter(L => L.village === V.id).reduce((a, L) => a + (L.people || 0), 0), b = pops[V.id];
  return !!b && V.pop >= b[0] && V.pop <= b[1] && people >= V.pop * 0.8 && people <= V.pop * 1.25; };
for (const V of D.villages) T.ok(V.name + ': ' + V.pop + ' people in its bounds, its houses holding them', census(V), JSON.stringify(V.mix));
T.neg('  a village of 40 is caught', census, Object.assign({}, D.villages[0], {pop: 40}), D.villages[0]);
/* the roads (the owner, 2026-12-15: hooked up to each other and to the province's roads) */
const PG = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'theodiga', 'province-ground.json'), 'utf8'));
const PGB = fs.readFileSync(path.join(ROOT, 'godot', 'data', 'theodiga', 'province-ground.bin')), PGL = fs.readFileSync(path.join(ROOT, 'godot', 'data', 'theodiga', 'province-ground-lakes.bin'));
const PLV = PG.lakes.map(k => +k.split('@')[1]);
/* a road point awash: under its lake's level + 0.3 (the lake whose laguna covers its cell) */
const wetAt = (x, y, z) => { const i = Math.round((x - PG.x0) / PG.step), j = Math.round((z - PG.z0) / PG.step); if (i < 0 || j < 0 || i >= PG.nx || j >= PG.nz) return false;
  const l = PGL[j * PG.nx + i]; return !!l && y < PLV[l - 1] + 0.3; };
const roads = D.ways.filter(w => w.road);
const trailPts = PG.idx_trails.flatMap(t => t.pts.map(q => [q[0], q[1]]));
const nearAny = (p, list, r) => list.some(q => Math.hypot(q[0] - p[0], q[1] - p[1]) < r);
const villageEnds = id => { const V = D.villages.find(v => v.id === id), lanes = D.ways.filter(w => w.village === id && / lane$/.test(w.name));
  return [[V.green.x, V.green.z]].concat(lanes.map(w => [w.pts[w.pts.length - 1][0], w.pts[w.pts.length - 1][2]])); };
const townPts = TOWN.ways.flatMap(w => w.pts.map(q => [q[0], q[2]]));
/* a road's two ends: one on its village, the other on what it was laid to */
const endsOk = (R, W) => { const a = [W.pts[0][0], W.pts[0][2]], b = [W.pts[W.pts.length - 1][0], W.pts[W.pts.length - 1][2]];
  const tgt = R.to === 'trail' ? trailPts : R.to === 'town' ? townPts : R.to === 'village' ? villageEnds(R.what) : [R.at];
  return nearAny(a, villageEnds(R.village), 3) && nearAny(b, tgt, 3); };
const badEnds = D.roads.filter((R, i) => !endsOk(R, roads[i]));
T.ok('every village has a road, each from the village to what it joins', D.villages.every(V => D.roads.some(R => R.village === V.id)) && roads.length === D.roads.length && badEnds.length === 0,
  roads.length + ' roads; bad ends ' + badEnds.map(R => R.village + '->' + R.what).join(', '));
T.neg('  a road cut short of its end is caught', W => endsOk(D.roads[0], W), Object.assign({}, roads[0], {pts: roads[0].pts.slice(0, 2)}), roads[0]);
const wetRoad = W => W.pts.filter(p => wetAt(p[0], p[1], p[2])).length;
T.ok('no road runs through a lake\'s water', roads.every(W => wetRoad(W) === 0), roads.map(W => wetRoad(W)).join(','));
T.neg('  a road laid across the lake is caught', W => wetRoad(W) === 0, {pts: [[0, 184, -1500], [-50, 184, -1500]]}, roads[0]);
const allBoxes = D.lots.filter(L => L.role !== 'landing').map(L => corners(boxOf(L))).concat(TOWN.lots.map(L => corners(boxOf(L))));
const inBox = (p, Q) => { let c = false; for (let i = 0, j = 3; i < 4; j = i++) { const a = Q[i], b = Q[j]; if ((a[1] > p[1]) !== (b[1] > p[1]) && p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]) c = !c; } return c; };
const through = W => W.pts.slice(2, -2).filter(p => allBoxes.some(Q => inBox([p[0], p[2]], Q))).length;
T.ok('no road runs through a building (its ends aside)', roads.every(W => through(W) === 0), roads.map(W => through(W)).join(','));
T.neg('  a road laid through a house is caught', W => through(W) === 0, {pts: [0, 0, 0, 0, 0].map((_, k) => { const L = D.lots.find(l => l.role === 'house'); return [L.box.x + k - 2, 0, L.box.z]; })}, roads[0]);
/* the network: villages, the trails and the town as nodes, the roads as edges; every village reaches the trails */
const joined = rs => { const up = {}; const f = a => up[a] == null || up[a] === a ? a : (up[a] = f(up[a])); const join = (a, b) => { up[f(a)] = f(b); };
  join('town', 'trail');   /* the town stands on the Silt Road's head (trail.1) */
  for (const R of rs) join(R.village, R.to === 'trail' ? 'trail' : R.to === 'town' ? 'town' : R.to === 'village' ? R.what : 'point:' + R.what);
  /* the Notch's road ends at the Monks' gate on the west rim: over the Order's Bridge and along the crest to the town */
  for (const R of rs) if (/Monks/.test(R.what)) join('point:' + R.what, 'town');
  return D.villages.every(V => f(V.id) === f('trail')); };
T.ok('every village reaches the province\'s roads through the roads laid', joined(D.roads), D.roads.map(R => R.village.replace('th.village.', '') + '->' + R.to).join(' '));
T.neg('  without the reed hamlet\'s road it is cut off', joined, D.roads.filter(R => R.village !== 'th.village.reed'), D.roads);
T.ok('the counts are the villages\'', D.counts.people === D.villages.reduce((a, V) => a + V.pop, 0) && D.counts.lots === D.lots.length, JSON.stringify(D.counts));
/* the same twice */
const before = fs.readFileSync(J);
cp.execFileSync(process.execPath, [path.join(__dirname, 'lay_villages.js')], {cwd: ROOT, stdio: 'pipe'});
T.ok('the bake reruns to the same bytes', Buffer.compare(before, fs.readFileSync(J)) === 0);
T.done();
