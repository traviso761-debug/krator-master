// node core/groundcover/test-gcover.js — KGCOVER's contract (README.md): the cover keeps grass off streets, footprints,
// courts and water at every point of a grass cell, splits a lot into footprint, front court or path and yard, reads
// core/tags records, wears thin at the kerb, round-trips its export, and its host binding keeps the sward off denied
// ground. Every check has a negative: a faulty input it must fail, and the fixed one it must pass.
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../tools/ktest.js')(__filename);
const SRC = ['10-gcover-core.js', '20-gcover-city.js', '22-gcover-tags.js'].map(f => fs.readFileSync(path.join(__dirname, f), 'utf8'));
const HOST = fs.readFileSync(path.join(__dirname, '50-gcover-host.js'), 'utf8');
/* the data fragments in a bare context: no window, document, THREE or canvas */
const ctx = vm.createContext({ Map, Math, Uint8Array, Uint16Array, Float32Array, Array, Object, Error, String, Number, isFinite, JSON });
for (const s of SRC) vm.runInContext(s, ctx);
const K = ctx.KGCOVER;
T.ok('the data fragments load with no window, document, THREE or canvas', K && typeof K.fromCity === 'function' && typeof K.fromTags === 'function');

/* the test's own generator (not KRAND: the points must not depend on anything under test) */
const mul = s => () => { s |= 0; s = s + 0x6D2B79F5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };

/* ---------------------------------------------------------------- a small core/city plan by hand */
const OCC = { FREE: 0, STREET: 1, LOT: 2, HARD: 3, OUT: 4, RESERVE: 5, ALLEY: 6, GREEN: 7, VERGE: 8 };
function raster(half, cell) {
  const n = Math.ceil(2 * half / cell), R = { half, c: cell, n, occ: new Uint8Array(n * n).fill(OCC.OUT), own: new Int32Array(n * n).fill(-1) };
  R.idx = (x, z) => { const i = Math.floor((x + half) / cell), j = Math.floor((z + half) / cell); return (i < 0 || j < 0 || i >= n || j >= n) ? -1 : j * n + i; };
  R.cx = i => -half + (i + 0.5) * cell;
  R.each = fn => { for (let j = 0; j < n; j++) for (let i = 0; i < n; i++) fn(j * n + i, R.cx(i), R.cx(j)); };
  return R;
}
const obb = (c, u, hw, hd) => ({ c, u, hw, hd });
function city() {
  const R = raster(200, 2.5), plan = { ways: [], lots: [], greens: [], zone: [[-180, -180], [180, -180], [180, 180], [-180, 180]] };
  plan.ways.push({ id: 0, cls: 'main', w: 8, pts: [[-170, 0], [170, 0]] });
  plan.ways.push({ id: 1, cls: 'alley', w: 3, pts: [[60, -120], [60, 120]] });
  plan.ways.push({ id: 2, cls: 'side', w: 5, pts: [[-170, -60], [-40, -60], [-40, -130]] });
  const lot = (id, cls, x, side) => {
    const hd = 15, hw = 8, cz = side * (4 + 1 + hd), lo = obb([x, cz], [1, 0], hw, hd);
    const bz = cz - side * (hd - 5 - 3);   /* a 10 x 10 building, set back 3 m from the lot's street edge */
    return { id, cls, x, z: bz, w: 10, d: 10, lot: lo, bo: obb([x, bz], [1, 0], 5, 5), way: 0, side, died: null };
  };
  plan.lots.push(lot(0, 'poor', -110, 1), lot(1, 'shop', -80, 1), lot(2, 'civic', -50, 1), lot(3, 'middle', -110, -1), lot(4, 'tavern', 20, -1));
  const dead = lot(5, 'poor', 20, 1); dead.died = 7; plan.lots.push(dead);
  plan.greens.push({ id: 0, kind: 'park', poly: [[90, 10], [150, 10], [150, 60], [90, 60]] });
  plan.greens.push({ id: 1, kind: 'plaza', poly: [[90, -40], [130, -40], [130, -12], [90, -12]], art: { x: 110, z: -26 } });
  /* the raster: free in the zone, then the greens, a verge band, the lots and the streets, as core/city stamps them */
  R.each((k, x, z) => { if (Math.abs(x) < 180 && Math.abs(z) < 180) R.occ[k] = OCC.FREE; });
  const inPoly = (P, x, z) => K.inPoly(P, x, z);
  plan.greens.forEach(G => R.each((k, x, z) => { if (inPoly(G.poly, x, z) && R.occ[k] === OCC.FREE) { R.occ[k] = OCC.GREEN; R.own[k] = -2 - G.id; } }));
  R.each((k, x, z) => { if (x > -160 && x < -60 && z > -95 && z < -80 && R.occ[k] === OCC.FREE) R.occ[k] = OCC.VERGE; });
  plan.lots.forEach(L => { if (L.died != null) return; const P = K.obbCorners(L.lot); R.each((k, x, z) => { if (inPoly(P, x, z)) { R.occ[k] = L.cls === 'civic' ? OCC.HARD : OCC.LOT; R.own[k] = L.id; } }); });
  plan.ways.forEach(w => { for (let s = 1; s < w.pts.length; s++) R.each((k, x, z) => { if (K.segDist(x, z, w.pts[s - 1], w.pts[s]) <= w.w / 2) R.occ[k] = w.cls === 'alley' ? OCC.ALLEY : OCC.STREET; }); });
  return { R, plan };
}
const W = city();
const extra = { foot: [{ x: 0, z: 40, r: 3 }], water: [{ pts: [[-170, 120], [170, 120]], w: 4 }], orchard: [[[-170, 60], [-130, 60], [-130, 100], [-170, 100]]] };
const make = o => K.fromCity(Object.assign({ R: W.R, OCC, plan: W.plan, cell: 1, extra }, o || {}));
const C = make();
const S = K.stats(C);
T.ok('fromCity: every class it should make is there', ['open', 'yard', 'lawn', 'verge', 'orchard', 'court', 'street', 'foot', 'water'].every(n => S.area[n] > 0),
  JSON.stringify(S.area));

/* ---------------------------------------------------------------- 1. the guarantee: every point of a grass cell is clear */
const exact = K.cityExact(W.plan, { extra });
function violations(Cv, n) {
  const R = mul(20261129); let bad = 0, inGrass = 0;
  for (let q = 0; q < n; q++) {
    const x = -180 + 360 * R(), z = -180 + 360 * R();
    if (!K.grass(Cv, x, z)) continue;
    inGrass++; if (exact(x, z)) bad++;
  }
  return { bad, inGrass };
}
const V = violations(C, 200000);
T.ok('no random point in a grass cell stands on a street, footprint, court or water (the records, no grid)', V.bad === 0 && V.inGrass > 50000, JSON.stringify(V));
/* the faulty cover: each footprint eroded by one cell (the half-diagonal growth undone) */
function erodeFoot(Cv) {
  const D = Object.assign({}, Cv, { cls: Cv.cls.slice() }), n = Cv.nx;
  for (let k = 0; k < Cv.cls.length; k++) if (Cv.cls[k] === K.CLS.FOOT) {
    const nb = [k - 1, k + 1, k - n, k + n].some(q => q >= 0 && q < Cv.cls.length && K.GRASS[Cv.cls[q]]);
    if (nb) D.cls[k] = K.CLS.YARD;
  }
  return D;
}
T.neg('the guarantee check catches footprints stamped without their growth', Cv => violations(Cv, 200000).bad === 0, erodeFoot(C), C);

/* ---------------------------------------------------------------- 2. the lot split */
const at = (Cv, x, z) => K.name(Cv, x, z);
function lotSplit(Cv) {
  /* a north lot: z 5..35, its street to the south; its building z 8..18; the front strip z 5..8 (the kerb and the
     drip leave cell rows 5.5 and 6.5 of it). A south lot mirrors it: building z -18..-8, front strip z -8..-5 */
  return at(Cv, -80, 6) === 'court' && at(Cv, -80 + 6, 6) === 'court'        /* the shop's whole front strip paved */
    && at(Cv, -110, 6) === 'court' && at(Cv, -110 + 5, 6) === 'yard'          /* the house: a path, a front garden beside it */
    && at(Cv, -110, 30) === 'yard' && at(Cv, -110, 13) === 'foot'             /* its back yard, its footprint */
    && at(Cv, -110, -30) === 'yard' && at(Cv, -110 + 5, -6) === 'yard'        /* the south house: its back yard, its front garden */
    && at(Cv, 20, -6) === 'court'                                             /* the tavern's front court */
    && at(Cv, 20, 23) === 'open';                                             /* a dead lot is open ground again */
}
T.neg('the lot split: the court for shops and taverns, a path and a front garden for a house', lotSplit, make({ court: [] }), C);
T.ok('a civic lot (HARD on the raster) gets a yard behind it', at(C, -50, 30) === 'yard' && at(C, -50, 6) === 'court', at(C, -50, 30) + ' ' + at(C, -50, 6));

/* ---------------------------------------------------------------- 3. the greens and the verge */
T.ok('a park is lawn, a plaza court, its art a footprint, the verge verge', at(C, 120, 35) === 'lawn' && at(C, 100, -20) === 'court' && at(C, 110, -26) === 'foot' && at(C, -100, -88) === 'verge',
  [at(C, 120, 35), at(C, 100, -20), at(C, 110, -26), at(C, -100, -88)].join(' '));
T.ok('free ground in the zone is open; outside it none', at(C, 0, 80) === 'open' && at(C, 0, 195) === 'none');
const Cfree = make({ free: (x, z) => x > 0 ? 'none' : 'open' });
T.ok('o.free as a function decides what free ground is', at(Cfree, 20, 80) === 'none' && at(Cfree, -20, 80) === 'open');

/* ---------------------------------------------------------------- 4. the density and its wear */
function wearOK(Cv) {
  /* a yard cell beside its house's footprint (the foot reaches z 19.1) against the middle of the back yard */
  const mid = K.density(Cv, -110, 30), edge = K.density(Cv, -110, 19.6);
  return K.density(Cv, 0, 195) === null && K.density(Cv, 0, 0) === 0 && Math.abs(K.density(Cv, 120, 35) - 1) < 1e-9
    && Math.abs(mid - 0.7) < 1e-9 && edge > 0 && edge < 0.7 * mid;
}
const noWear = Object.assign({}, C, { dist: null });
T.neg('grass thins toward a denied cell (the wear), null outside the cover, 0 on a street', wearOK, noWear, C);
T.ok('a cover density override reads through', K.density(make({ density: { lawn: 0.4 } }), 120, 35) === 0.4);

/* ---------------------------------------------------------------- 5. export and load; determinism */
const same = (a, b) => a.length === b.length && a.every((v, i) => v === b[i]);
function roundTrip(rec) { try { const L = K.load(rec); return same(Array.from(L.cls), Array.from(C.cls)) && L.dist && same(Array.from(L.dist), Array.from(C.dist)); } catch (e) { return false; } }
const rec = JSON.parse(JSON.stringify(K.export(C)));
const broken = Object.assign({}, rec, { rle: rec.rle.slice(0, -2) });
T.neg('the export round-trips through JSON; a record missing a run is refused', roundTrip, broken, rec);
T.ok('the export is compact', rec.rle.length < C.cls.length / 4, rec.rle.length + ' numbers for ' + C.cls.length + ' cells');
T.ok('the cover is deterministic', same(Array.from(make().cls), Array.from(C.cls)));
T.ok('a class by name or code; an unknown name throws', K.code('yard') === 2 && K.code(3) === 3 && (() => { try { K.code('lava'); return false; } catch (e) { return true; } })());

/* ---------------------------------------------------------------- 6. core/tags records */
const recs = [
  { id: 'bld_1', 'class': 'building', at: [0, 0, 0], size: [10, 6, 5], ry: 0.5 },
  { id: 'bld_2', 'class': 'building', at: [30, 0, 0], r: 9 },
  { id: 'bld_3', 'class': 'building', at: [-30, 0, 30], r: 4, removed: true },
  { id: 'ftr_1', 'class': 'feature', kind: 'farm-plot', key: 'rk_orchard', at: [-30, 0, -30], r: 7, tags: { types: ['garden'] } },
  { id: 'ftr_2', 'class': 'feature', kind: 'farm-plot', key: 'rk_garden', at: [30, 0, -30], r: 6, tags: { types: ['garden'] } },
  { id: 'ftr_3', 'class': 'feature', at: [-30, 0, 30], r: 8, tags: { types: ['park'] } },
  { id: 'ftr_4', 'class': 'feature', at: [30, 0, 30], r: 6, tags: { types: ['plaza'] } },
  { id: 'flr_1', 'class': 'flora', at: [-10, 0, 20], r: 3 },
  { id: 'set_1', 'class': 'flora', set: true, count: 40, at: [0, 0, 0], r: 60 }];
const town = [[-60, -60], [60, -60], [60, 60], [-60, 60]], ways = [{ id: 0, pts: [[-60, 15], [60, 15]], w: 6 }];
const box2 = { x: 30, z: 0, hx: 4, hz: 3, ry: 0 };
const tagsO = ex => ({ records: { records: recs }, within: town, base: 'open', ways, exact: ex, extra: { court: [{ x: -45, z: -45, r: 4 }] } });
const CT = K.fromTags(tagsO([box2]));
T.ok('fromTags: a box record, a park, a plaza, an orchard, a garden, the street, outside', [
  [0, 0, 'foot'], [-30, 30, 'lawn'], [30, 30, 'court'], [-30, -30, 'orchard'], [30, -30, 'bare'], [0, 15, 'street'], [-10, 22, 'open'], [0, 80, 'none'], [-45, -45, 'court']
].every(q => at(CT, q[0], q[1]) === q[2]), [[0, 0], [-30, 30], [30, 30], [-30, -30], [30, -30], [0, 15], [-10, 22], [0, 80], [-45, -45]].map(q => at(CT, q[0], q[1])).join(' '));
T.ok('removed records, item sets and flora claim nothing', at(CT, -24, 30) === 'lawn' && at(CT, -10, 20) === 'open' && K.tagClaims(tagsO([])).length === 6);
/* the host's exact box holds bld_2's centre: its disc (r 9) gives way to the box, and the ground round the box is yard again */
T.neg('a record inside a host box takes the box, not its inspector disc', Cv => at(Cv, 30, 6.8) === 'open', K.fromTags(tagsO([])), CT);
const exT = K.tagsExact(tagsO([box2]));
function tagViol(Cv) { const R = mul(7); let bad = 0, g = 0; for (let q = 0; q < 100000; q++) { const x = -60 + 120 * R(), z = -60 + 120 * R(); if (!K.grass(Cv, x, z)) continue; g++; if (exT(x, z)) bad++; } return bad === 0 && g > 1000; }
T.neg('fromTags: no point in a grass cell on a footprint, a court or the street', tagViol, erodeFoot(CT), CT);

/* ---------------------------------------------------------------- 7. the host binding, on a stand-in for core/biome's sward */
function fakeBio() {
  const SW = { on: false, o: {}, cache: new Map(), grid: new Map(), gridN: 0, layers: null };
  const B = { SWARD: SW, SWARD_CELL: 4, host: { mask: () => 0, seed: 3 } };
  B.sward = o => { SW.o = o; SW.on = true; SW.layers = [{ name: 'near', tile: 8, step: 0.44 }]; return SW; };
  /* the real sward's gates in its order (30-core-foliage.js BIO.swardTile): density, skip, the host mask */
  B.swardTile = (L, tx, tz) => {
    const M = [];
    for (let x = tx * L.tile + 0.2; x < (tx + 1) * L.tile; x += L.step) for (let z = tz * L.tile + 0.2; z < (tz + 1) * L.tile; z += L.step) {
      const d = SW.o.density ? SW.o.density(x, z) : 0; if (!(d > 0.01)) continue;
      if (SW.o.skip && SW.o.skip(x, z)) continue; if (B.host.mask(x, z) <= 0) continue;
      M.push(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, x, 0, z, 1);
    }
    return { n: M.length / 16, m: M };
  };
  return B;
}
const hctx = vm.createContext({ Map, Math, Uint8Array, Uint16Array, Float32Array, Array, Object, Error, String, Number, isFinite, JSON });
for (const s of SRC) vm.runInContext(s, hctx);
vm.runInContext(HOST, hctx);
const KH = hctx.KGCOVER, CH = KH.fromCity({ R: W.R, OCC, plan: W.plan, cell: 1, extra }), BB = fakeBio();
KH.sward(CH, { BIO: BB, camera: {} });
T.ok('KGCOVER.sward starts the sward with the cover as its density and skip', BB.SWARD.on && BB.SWARD.o.skip(0, 0) === true && BB.SWARD.o.skip(120, 35) === false && BB.host.mask(120, 35) === 1 && BB.host.mask(0, 0) === 0);
const ex2 = KH.cityExact(W.plan, { extra });
const clean = KH.auditSward(CH, { BIO: BB, exact: ex2, tiles: 400 }), raw = KH.auditSward(CH, { BIO: BB, exact: ex2, tiles: 400, raw: true });
T.ok('the audit finds grass inside the cover', clean.inCover > 1000 && clean.tiles > 100, JSON.stringify({ n: clean.n, inCover: clean.inCover, tiles: clean.tiles }));
T.neg('the audit: no instance on denied ground; the same tiles with the cover switched off find some', r => r.bad === 0 && r.badExact === 0, raw, clean);
T.ok('the audit leaves the sward as it found it', BB.SWARD.o.skip(0, 0) === true && BB.host.mask(0, 0) === 0);
T.done();
