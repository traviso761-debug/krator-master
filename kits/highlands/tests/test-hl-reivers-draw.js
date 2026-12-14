#!/usr/bin/env node
/* kits/highlands/tests/test-hl-reivers-draw.js: the Red-Chalk Reivers' planner, code pieces and hold (kits/highlands/PLAN-REIVERS.md
   R2, R3, R5), headless. RVPLAN (88q) over 100 seeds a wealth and stage: every primitive valid, every primitive inside the
   house's lot (rotated extents), every opening the record makes cut, under the triangle caps. RVCODE (88s): every piece valid,
   stores filled to the CARGO rule. RVHOLD (88u) on KCAMP.outlawHQ: every stage a valid HQ with its beds and its census, the
   lie-up's census from the reivers row (core/camp/outlaws/54). T.neg: a primitive moved out of its lot, an uncut opening,
   a store short of a container, a hold that lost its vault. */
'use strict';
const fs = require('fs'), vm = require('vm'), path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), N = +process.argv[2] || 100;
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const NB = global.NBHULK = require(path.join(ROOT, 'kits', 'north-basin', 'src', '40-nb-hulk-record.js'));
const M = global.RVMOD = require(path.join(__dirname, '..', 'extra', '88p-hl-rv-mod-record.js'));
const PL = global.RVPLAN = require(path.join(__dirname, '..', 'extra', '88q-hl-rv-mod-plan.js'));
const RC = global.RVCODE = require(path.join(__dirname, '..', 'extra', '88s-hl-rv-code.js'));
global.KCAMP = {};
for (const f of ['10-camp-cultures.js', '20-camp-census.js', '30-camp-pitch.js', '50-camp-outlaw.js', '52-camp-outlaw-hq.js', 'outlaws/54-camp-reivers.js'])
  vm.runInThisContext(fs.readFileSync(path.join(ROOT, 'core', 'camp', f), 'utf8'), { filename: f });
const RH = require(path.join(__dirname, '..', 'extra', '88u-hl-rv-hold.js'));

/* the rotated extents of a primitive set (NBHULK.bounds is conservative) */
function tight(ps) { let x0 = 1e9, x1 = -1e9, z0 = 1e9, z1 = -1e9;
  for (const p of ps) { const rx = p.rx || 0, ry = p.ry || 0;
    for (const sx of [-.5, .5]) for (const sy of [0, 1]) for (const sz of [-.5, .5]) { const lx = sx * p.w, ly0 = sy * p.h, lz0 = sz * p.d;
      const lz = ly0 * Math.sin(rx) + lz0 * Math.cos(rx), X = p.x + lx * Math.cos(ry) + lz * Math.sin(ry), Z = p.z - lx * Math.sin(ry) + lz * Math.cos(ry);
      x0 = Math.min(x0, X); x1 = Math.max(x1, X); z0 = Math.min(z0, Z); z1 = Math.max(z1, Z); } }
  return { x0, x1, z0, z1 }; }
const inLot = R => { const B = tight(R.prims), L = R.lot; return B.x0 >= L.x0 - 1e-6 && B.x1 <= L.x1 + 1e-6 && B.z0 >= L.z0 - 1e-6 && B.z1 <= L.z1 + 1e-6; };
const uncut = (H, R) => M.openings(H).map(o => o.id).filter(id => R.cuts.indexOf(id) < 0);
const CAP = { poor: 1500, middle: 2600, rich: 3200 };

/* ---- the planner */
const bad = [], out = [], unc = [], over = [], maxT = {};
for (const w of ['poor', 'middle', 'rich']) for (const st of M.STAGES) for (let i = 0; i < N; i++) {
  const H = M.house({ wealth: w, stage: st, role: M.ROLES[i % 3], seed: KMODHOUSE.seedFor(51201, ['poor', 'middle', 'rich'].indexOf(w), i) }), R = PL.plan(H);
  for (const p of R.prims) { const e = NB.valid(p); if (e && bad.length < 6) bad.push(w + ' ' + st + ' #' + i + ': ' + e); }
  if (!inLot(R) && out.length < 6) out.push(w + ' ' + st + ' #' + i);
  const U = uncut(H, R); if (U.length && unc.length < 6) unc.push(w + ' ' + st + ' #' + i + ': ' + U.join(','));
  maxT[w] = Math.max(maxT[w] || 0, R.tris); if (R.tris > CAP[w] && over.length < 6) over.push(w + ' ' + st + ' #' + i + ' ' + R.tris);
}
console.log('  most triangles: ' + JSON.stringify(maxT));
T.ok('every house primitive is valid (' + 15 * N + ' houses)', bad.length === 0, bad.join('\n'));
const H0 = M.house({ wealth: 'middle', stage: 'established', role: 'officer', seed: 11 }), R0 = PL.plan(H0);
T.neg('every house stands inside its lot (rotated extents)', inLot,
  Object.assign({}, R0, { prims: R0.prims.concat([NB.P.box('basalt', R0.lot.x1 + 1, 0, 0, 1, 1, 1, 0)]) }), R0);
T.ok('every house inside its lot over every seed', out.length === 0, out.join('\n'));
T.neg('every opening the record makes is cut by the planner', R => uncut(H0, R).length === 0, Object.assign({}, R0, { cuts: R0.cuts.slice(1) }), R0);
T.ok('every opening cut over every seed', unc.length === 0, unc.join('\n'));
T.ok('every house under its triangle cap ' + JSON.stringify(CAP), over.length === 0, over.join('\n'));

/* ---- the code's pieces and the camp gear */
const pb = [];
for (const k of RC.KINDS) { const R = RC.piece(k, 3, k === 'store' ? { goods: [{ good: 'water', kg: 2400 }, { good: 'grain', kg: 450 }, { good: 'silk', kg: 300 }] } : {});
  for (const p of R.prims) { const e = NB.valid(p); if (e) pb.push(k + ': ' + e); }
  if (!R.prims.length) pb.push(k + ': nothing drawn'); }
T.ok('every piece of the code (' + RC.KINDS.length + ' kinds) draws valid primitives', pb.length === 0, pb.slice(0, 4).join('\n'));
const full = c => Object.keys(c).every(g => !(c[g].kg > 0) || c[g].n >= Math.ceil(c[g].kg / c[g].cap - 1e-9));
const S0 = RC.piece('store', 3, { goods: [{ good: 'water', kg: 2400 }, { good: 'grain', kg: 450 }] }).counts;
T.neg('a store holds its goods in as many full-size containers as they fill (the CARGO rule)', full,
  Object.assign({}, S0, { water: Object.assign({}, S0.water, { n: S0.water.n - 1 }) }), S0);

/* ---- the hold, every stage, and the lie-up */
const hf = [], beds = [];
for (const st of M.STAGES) for (const seed of [7, 51401, 51405]) { const R = RH.hold({ id: 'bf04-hq-' + st, stage: st, seed });
  if (R.faults.length) hf.push(st + '@' + seed + ': ' + R.faults.slice(0, 2).join('; '));
  if (R.counts.beds < R.counts.bedsNeed) beds.push(st + '@' + seed + ' ' + R.counts.beds + '/' + R.counts.bedsNeed); }
T.ok('the hold is a valid outlaw HQ (KCAMP.outlawHQ.validate) at every stage and seed', hf.length === 0, hf.join('\n'));
T.ok('the hold sleeps its census at every stage', beds.length === 0, beds.join('\n'));
const Hd = RH.hold({ id: 'bf04-hq-established', stage: 'established', seed: 7 });
T.neg('a hold that lost its vault fails the HQ check', h => KCAMP.outlawHQ.validate(h.hq, { containers: h.containers }).length === 0,
  Object.assign({}, Hd, { hq: Object.assign({}, Hd.hq, { slots: Hd.hq.slots.filter(s => s.kind !== 'vault') }) }), Hd);
const lc = []; for (let s = 0; s < 60; s++) { const L = RH.lieUp({ id: 'bf04-sub-' + s, seed: s, world: s, visit: s % 3 });
  if (L.faults.length || L.census < 12 || L.census > 30) lc.push(s + ': ' + L.census + ' ' + L.faults.join('; ')); }
T.ok('a lie-up is 12 to 30 (the reivers row) and its tents sleep them, 60 seeds', lc.length === 0, lc.join('\n'));
T.done();
