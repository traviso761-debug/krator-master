/* node settlements/viridian/world/test-vt-villages.js: Misṭ-Gārḍan's villages and grange (lay_villages.js ->
   godot/data/viridian/villages-laid.json and grange-laid.json). Each check with a negative (tools/ktest.js): every key is in the
   pack its lot names; the houses keep the owner's 70/20/10 within 12 points; no two buildings overlap and none overlaps the
   estate's; none stands on a lake, in the tea gardens or on a pad; the estate and its environs hold about 1,200 people (the
   owner, 2026-12-16) and each village its census's; the grange stands on its pad, its ground within its plinth's reach; every
   road ends on what it names, keeps off the water and every building; the same twice. Run lay_villages.js first. */
'use strict';
const fs = require('fs'), path = require('path'), cp = require('child_process');
const ROOT = path.join(__dirname, '..', '..', '..');
const T = require('../../../tools/ktest.js')(__filename);
const VK = require('../../theodiga/world/village_kit.js');
const DATA = path.join(ROOT, 'godot', 'data', 'viridian');
const J = path.join(DATA, 'villages-laid.json'), JG = path.join(DATA, 'grange-laid.json');
T.ok('the laid villages are there (node settlements/viridian/world/lay_villages.js)', fs.existsSync(J) && fs.existsSync(JG), J);
if (!fs.existsSync(J) || !fs.existsSync(JG)) { T.done(); return; }
const D = JSON.parse(fs.readFileSync(J, 'utf8')), GR = JSON.parse(fs.readFileSync(JG, 'utf8'));
const EST = JSON.parse(fs.readFileSync(path.join(DATA, 'estate-laid.json'), 'utf8'));
const G = VK.bake(DATA, 'estate-ground'), FE = JSON.parse(fs.readFileSync(path.join(DATA, 'estate-ground-features.json'), 'utf8'));
const LK = fs.readFileSync(path.join(DATA, 'estate-ground-lakes.bin')), LV = FE.lakes.map(k => +k.split('@')[1]);
const lakeNear = (x, z) => { if (!G.inside(x, z)) return 0; const i = Math.round((x - G.x0) / G.step), j = Math.round((z - G.z0) / G.step), l = LK[j * G.nx + i]; return l ? LV[l - 1] : 0; };
/* a lake's drawn water reaches past its cells over ground under its level (lay_villages.js LAKE_REACH) */
const LBOX = LV.map(() => [Infinity, Infinity, -Infinity, -Infinity]);
for (let j = 0; j < G.nz; j++) for (let i = 0; i < G.nx; i++) { const l = LK[j * G.nx + i]; if (!l) continue; const b = LBOX[l - 1], x = G.x0 + i * G.step, z = G.z0 + j * G.step;
  b[0] = Math.min(b[0], x); b[1] = Math.min(b[1], z); b[2] = Math.max(b[2], x); b[3] = Math.max(b[3], z); }
const underLake = (x, z, h) => LV.some((lv, k) => { const b = LBOX[k]; return h < lv + 0.5 && x > b[0] - 300 && x < b[2] + 300 && z > b[1] - 300 && z < b[3] + 300; });
const P = EST.frame.place, PC = Math.cos(P.rot), PS = Math.sin(P.rot);
const toPin = (x, z) => [P.cx + x * PC + z * PS, P.cz - x * PS + z * PC];
const toPlaced = (x, z) => { const dx = x - P.cx, dz = z - P.cz; return [dx * PC - dz * PS, dx * PS + dz * PC]; };

/* the packs */
const PROTOS = {};
const packOf = kit => { if (!PROTOS[kit]) { const f = [path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits', kit + '.glb.json'), path.join(ROOT, 'godot', 'data', 'kits', kit + '.glb.json')].find(fs.existsSync);
  PROTOS[kit] = f ? JSON.parse(fs.readFileSync(f, 'utf8')).prototypes || {} : {}; } return PROTOS[kit]; };
/* the villages draw from xanadu-lake's packs (xa_theodiga_town.gd), the grange from the estate's (data/kits) */
const inPack = (L, kit) => Object.keys(packOf(kit || L.kit)).some(k => k.startsWith(L.key + '#'));
const missing = lots => lots.filter(L => !inPack(L)).map(L => L.kit + ':' + L.key);
T.ok('every village lot\'s key is in its kit\'s pack', missing(D.lots).length === 0, missing(D.lots).slice(0, 6).join(', '));
T.neg('  a key no pack holds is caught', lots => missing(lots).length === 0, [{kit: 'xanadu', key: 'xa_no_such_thing'}], [D.lots[0]]);
T.ok('the grange is in the estate\'s pack (viridian)', GR.lots.length === 1 && inPack(GR.lots[0], 'viridian'), GR.lots.map(L => L.key).join(','));

/* the mix */
const mix = lots => { const H = lots.filter(L => L.role === 'house'), n = H.length || 1, f = k => H.filter(L => L.kit === k).length / n;
  return {n: H.length, scrap: f('xanadu-scrap'), qb: f('qiblai'), atl: f('xanadu-atitlan')}; };
const mixOk = M => Math.abs(M.scrap - 0.7) < 0.12 && Math.abs(M.qb - 0.2) < 0.12 && Math.abs(M.atl - 0.1) < 0.12;
const M = mix(D.lots);
T.ok('the houses keep the owner\'s 70/20/10 (within 12 points)', M.n > 30 && mixOk(M), JSON.stringify(M));
T.neg('  all scrap fails the mix', mixOk, {scrap: 1, qb: 0, atl: 0}, {scrap: 0.7, qb: 0.2, atl: 0.1});

/* boxes, all in the pin's frame */
const boxOf = L => L.box || {x: L.x, z: L.z, w: L.w, d: L.d, ry: L.ry};
const corners = b => { const c = Math.cos(b.ry || 0), s = Math.sin(b.ry || 0);
  return [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, e]) => [b.x + a * b.w / 2 * c + e * b.d / 2 * s, b.z - a * b.w / 2 * s + e * b.d / 2 * c]); };
const pen = (A, B) => { let m = Infinity; for (const Q of [A, B]) for (let i = 0; i < 4; i++) { const e = [Q[(i + 1) % 4][0] - Q[i][0], Q[(i + 1) % 4][1] - Q[i][1]], l = Math.hypot(e[0], e[1]) || 1, ax = [-e[1] / l, e[0] / l];
  const pr = X => X.map(q => q[0] * ax[0] + q[1] * ax[1]), a = pr(A), b = pr(B); m = Math.min(m, Math.min(Math.max(...a), Math.max(...b)) - Math.max(Math.min(...a), Math.min(...b))); } return m; };
const estBoxes = EST.lots.map(L => { const [x, z] = toPin(L.x, L.z); return {id: L.id, box: {x, z, w: L.w, d: L.d, ry: (L.ry || 0) + P.rot}}; })
  .concat(EST.pads.map(p => { const [x, z] = toPin((p.x0 + p.x1) / 2, (p.z0 + p.z1) / 2); return {id: p.id, box: {x, z, w: p.x1 - p.x0, d: p.z1 - p.z0, ry: P.rot}}; }));
const grangeBox = (() => { const L = GR.lots[0], [x, z] = toPin(L.x, L.z); return {id: L.id, box: {x, z, w: L.w, d: L.d, ry: P.rot}}; })();
const clashes = (lots, others, self) => { const out = [], C = lots.map(L => corners(boxOf(L))), O = (others || []).map(L => corners(boxOf(L)));
  for (let i = 0; i < C.length; i++) for (let j = self ? i + 1 : 0; j < (self ? C.length : O.length); j++) if (pen(C[i], self ? C[j] : O[j]) > 0.3) out.push(lots[i].id + '/' + (self ? lots[j].id : others[j].id)); return out; };
const all = D.lots.concat([grangeBox]);
const own = clashes(all, null, true);
T.ok('no two village buildings (the grange too) overlap (0.3 m)', own.length === 0, own.slice(0, 6).join(', '));
T.neg('  a lot set on another is caught', lots => clashes(lots, null, true).length === 0, [D.lots[0], Object.assign({}, D.lots[0], {id: 'copy'})], [D.lots[0]]);
const withEst = clashes(all, estBoxes, false);
T.ok('no village building overlaps the estate\'s lots or pads', withEst.length === 0, withEst.slice(0, 6).join(', '));
T.neg('  an estate lot laid as a village lot is caught', lots => clashes(lots, estBoxes, false).length === 0, [estBoxes[0]], [D.lots[0]]);

/* water and gardens */
const inPoly = (poly, x, z) => { let c = false; for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) { const [xi, zi] = poly[i], [xj, zj] = poly[j];
  if ((zi > z) !== (zj > z) && x < (xj - xi) * (z - zi) / (zj - zi) + xi) c = !c; } return c; };
const wetLots = lots => lots.filter(L => corners(boxOf(L)).some(([x, z]) => { const lv = lakeNear(x, z), h = G.h(x, z); return (lv && h < lv + 0.3) || underLake(x, z, h); }));
T.ok('no building stands in a lake or under a lake\'s level within its drawn reach (300 m)', wetLots(all).length === 0, wetLots(all).map(L => L.id).join(', ') + ' (' + FE.lakes.length + ' lakes in the window)');
const lakeCell = (() => { for (let j = 0; j < G.nz; j++) for (let i = 0; i < G.nx; i++) { const l = LK[j * G.nx + i]; if (l && G.h(G.x0 + i * G.step, G.z0 + j * G.step) < LV[l - 1] - 0.5) return [G.x0 + i * G.step, G.z0 + j * G.step]; } return null; })();
if (lakeCell) T.neg('  a lot on a lake\'s water is caught', lots => wetLots(lots).length === 0, [Object.assign({}, D.lots[0], {box: Object.assign({}, D.lots[0].box, {x: lakeCell[0], z: lakeCell[1]})})], [D.lots[0]]);
const gardenLots = lots => lots.filter(L => { const [u, v] = toPlaced(boxOf(L).x, boxOf(L).z); return (EST.terraces || []).some(t => inPoly(t.zone.poly, u, v)); });
T.ok('no building stands in the tea gardens', gardenLots(all).length === 0, gardenLots(all).map(L => L.id).join(', '));
const gz = EST.terraces[0].zone.poly, gc = toPin((gz[0][0] + gz[2][0]) / 2, (gz[0][1] + gz[2][1]) / 2);
T.neg('  a lot in a garden is caught', lots => gardenLots(lots).length === 0, [Object.assign({}, D.lots[0], {box: Object.assign({}, D.lots[0].box, {x: gc[0], z: gc[1]})})], [D.lots[0]]);

/* the census */
const pop = D.villages.reduce((a, v) => a + v.pop, 0), total = 440 + pop + GR.lots[0].people;
T.ok('the estate and its environs hold about 1,200 (1,080-1,320)', total >= 1080 && total <= 1320, '440 + ' + D.villages.map(v => v.name + ' ' + v.pop).join(' + ') + ' + the grange ' + GR.lots[0].people + ' = ' + total);
const byV = v => D.lots.filter(L => L.village === v.id && L.role === 'house').reduce((a, L) => a + L.people, 0);
const roofed = D.villages.map(v => v.name + ' ' + byV(v) + '/' + v.pop);
T.ok('every village roofs its census (within 6 %)', D.villages.every(v => Math.abs(byV(v) - v.pop) <= v.pop * 0.06), roofed.join(', '));
const want = {'vt.village.valley': [380, 470], 'vt.village.tearoad': [220, 300]};
T.ok('each village is the size it was asked to be (valley 380-470, tea road 220-300)', D.villages.length === 2 && D.villages.every(v => v.pop >= want[v.id][0] && v.pop <= want[v.id][1]), D.villages.map(v => v.id + ' ' + v.pop).join(', '));

/* the grange's pad */
const gp = GR.pads[0], gl = GR.lots[0];
const padOk = (p, L) => L.x - L.w / 2 >= p.x0 && L.x + L.w / 2 <= p.x1 && L.z - L.d / 2 >= p.z0 && L.z + L.d / 2 <= p.z1 && Math.abs(L.y - p.y) < 0.01;
T.ok('the grange stands on its pad, at its level', padOk(gp, gl), JSON.stringify(gp));
T.neg('  a grange off its pad is caught', L => padOk(gp, L), Object.assign({}, gl, {x: gl.x + 40}), gl);
const padDrop = p => { let lo = 1e9, hi = -1e9; for (let u = p.x0; u <= p.x1; u += 4) for (let v = p.z0; v <= p.z1; v += 4) { const [x, z] = toPin(u, v), h = G.h(x, z); lo = Math.min(lo, h - p.y); hi = Math.max(hi, h - p.y); } return {lo, hi}; };
const dr = padDrop(gp);
T.ok('the grange\'s pad is within 5 m of its ground (the plinth\'s terrace takes the rest)', dr.lo > -5 && dr.hi < 5, 'ground ' + dr.lo.toFixed(2) + '..' + dr.hi.toFixed(2) + ' m about the pad');

/* the roads */
const roads = D.ways.filter(w => w.road);
T.ok('every village has its roads (valley: the estate; tea road: the estate, the drawn road down to Qiblai, the valley; the grange: its path)', D.roads.filter(r => r.village === 'vt.village.valley').length === 1 && D.roads.filter(r => r.village === 'vt.village.tearoad').length === 3 && D.roads.some(r => r.to === 'trail') && GR.ways.length === 1,
  D.roads.map(r => r.village + '->' + r.what + ' ' + r.len + ' m').join(', '));
const awash = ways => ways.filter(w => w.pts.some(q => { const lv = lakeNear(q[0], q[2]); return (lv && q[1] < lv + 0.3) || underLake(q[0], q[2], q[1]); }));
T.ok('no road runs through a lake or its drawn reach', awash(roads).length === 0, awash(roads).map(w => w.name).join(', '));
if (lakeCell) T.neg('  a road through a lake is caught', w => awash(w).length === 0, [{name: 'x', pts: [[lakeCell[0], -1e3, lakeCell[1]]]}], roads.slice(0, 1));
const hits = ways => { const out = []; const B = all.map(L => ({id: L.id, c: corners(Object.assign({}, boxOf(L), {w: boxOf(L).w - 1, d: boxOf(L).d - 1}))})).concat(estBoxes.filter(e => !/^terrace/.test(e.id)).map(e => ({id: e.id, c: corners(Object.assign({}, e.box, {w: e.box.w - 1, d: e.box.d - 1}))})));
  for (const w of ways) for (const q of w.pts) for (const b of B) if (inPoly(b.c, q[0], q[2])) { out.push(w.name + ' in ' + b.id); break; } return out; };
T.ok('no road runs through a building', hits(roads).length === 0, hits(roads).slice(0, 6).join(', '));
T.neg('  a road through a building is caught', w => hits(w).length === 0, [{name: 'x', pts: [[D.lots[0].x, 0, D.lots[0].z]]}], roads.slice(0, 1));
const estPts = EST.ways.flatMap(w => w.pts.map(q => toPin(q[0], q[2])));
const endsOn = r => { const w = roads.find(x => x.village === r.village && Math.hypot(x.pts.at(-1)[0] - r.at[0], x.pts.at(-1)[2] - r.at[1]) < 0.5); if (!w) return false;
  if (r.to === 'estate') return estPts.some(q => Math.hypot(q[0] - r.at[0], q[1] - r.at[1]) < 1);
  if (r.to === 'village') return D.ways.some(x => x.village !== r.village && x.pts.some(q => Math.hypot(q[0] - r.at[0], q[2] - r.at[1]) < 1)) || D.villages.some(v => v.green && Math.hypot(v.green.x - r.at[0], v.green.z - r.at[1]) < 1);
  return (FE.idx_trails || []).some(t => t.pts.some(q => Math.hypot(q[0] - r.at[0], q[1] - r.at[1]) < 1)); };
const vroads = D.roads.filter(r => r.village !== 'vt.grange');
T.ok('every road ends on what it names (the estate\'s road, the drawn road, the other village\'s lanes or road)', vroads.every(endsOn), vroads.map(r => r.village + '->' + r.to + ' ' + endsOn(r)).join(', '));
T.neg('  a road ending in the open is caught', endsOn, Object.assign({}, vroads[0], {at: [9999, 9999]}), vroads[0]);

/* the same twice */
const before = fs.readFileSync(J), beforeG = fs.readFileSync(JG);
cp.execFileSync(process.execPath, [path.join(__dirname, 'lay_villages.js')], {stdio: 'ignore'});
T.ok('the same bytes twice', Buffer.compare(before, fs.readFileSync(J)) === 0 && Buffer.compare(beforeG, fs.readFileSync(JG)) === 0);
T.done();
