#!/usr/bin/env node
/* kits/shell/tests/test-modular-interiors.js: SHLMOD & fixed Shell enclave hollow interiors + catalog furnishing test.
   Verifies KratorInteriors.sets.instantiate across 600 modular seeds + 90 furnished modular residences (30/wealth >= 60+)
   AND all 4 enclosed fixed Shell enclave halls (shl_clamshell_tier, shl_blast_furnace, shl_peon_lockup, shl_flyer_battery):
     - 0 planner warnings, 0 unreached rooms, 0 dropped rooms, 0 residence fails;
     - 100% unique seed-qualified keys ('shl_mod_<wealth>@<seed>');
     - T.neg negatives. */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');

require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.THREE = require(path.join(ROOT, 'kits', 'catalog', 'three.min.js'));
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
require(path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'));
const SH = require(path.join(__dirname, '..', 'src', '88p-shl-mod-record.js'));

let bundleJs = null;
for (const py of ['python', 'python3']) {
  try {
    bundleJs = cp.execFileSync(py, [
      '-c',
      'import sys; sys.path.insert(0, sys.argv[1]); sys.path.insert(0, sys.argv[2]); ' +
      'import furniture_bundle, kit_bundle; ' +
      'out = furniture_bundle.bundle(["iziz","post-apoc","generic","generic-goods","scrap","jobs","arms"], tex=False) + kit_bundle.bundle(["iziz","post-apoc"]); ' +
      'sys.stdout.buffer.write(out.encode("utf-8"))',
      path.join(ROOT, 'kits', 'catalog'),
      path.join(ROOT, 'kits', 'interiors')
    ], { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) {}
}
if (!bundleJs) { console.log('FAIL: could not bundle KratorFurniture + KratorInteriors'); process.exit(1); }
(0, eval)(bundleJs + ';global.KratorFurniture=KratorFurniture;global.KratorInteriors=KratorInteriors;');

const IX = global.KratorInteriors, S = IX.sets, KF = global.KratorFurniture;
SH.setFit(it => {
  const inst = S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'fit.' });
  return inst.buildings.every(B => {
    const rep = B.report || {};
    return !(rep.warnings || []).length && !(rep.unreached || []).length && !(rep.dropped || []).length;
  });
});

function offOutline(b, d) {
  const xs = b.poly.map(p => p[0]), zs = b.poly.map(p => p[1]);
  const x0 = Math.min(...xs), x1 = Math.max(...xs), z0 = Math.min(...zs), z1 = Math.max(...zs), x = d.at[0], z = d.at[1];
  const inX = x >= x0 - 1e-6 && x <= x1 + 1e-6, inZ = z >= z0 - 1e-6 && z <= z1 + 1e-6;
  const ex = Math.min(Math.abs(x - x0), Math.abs(x - x1)), ez = Math.min(Math.abs(z - z0), Math.abs(z - z1));
  return inX && inZ ? Math.min(ex, ez) : inZ ? ex : inX ? ez : Math.hypot(ex, ez);
}
const doorsOnOutline = it => it.bodies.every(b => (b.doors || []).every(d => offOutline(b, d) < 0.01));
const residentKinds = kinds => kinds.indexOf('cottage') >= 0 || ((kinds.indexOf('living') >= 0 || kinds.indexOf('kitchen') >= 0) && kinds.indexOf('bedroom') >= 0);

function planOne(it) {
  const inst = S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
  const warn = [], unreached = [], dropped = [];
  for (const B of inst.buildings) {
    const R = B.report || {};
    (R.warnings || []).forEach(w => warn.push(B.id + ': ' + (w.msg || w)));
    (R.unreached || []).forEach(u => unreached.push(B.id + ': ' + (u.id || u)));
    (R.dropped || []).forEach(d => dropped.push(B.id + ': ' + (d.kinds || [d.kind]).join('+')));
  }
  return { inst, warn, unreached, dropped, kinds: inst.rooms.map(R => R.kind) };
}

function doorsIntoRooms(inst) {
  return inst.buildings.every(B => {
    const y0 = Math.min(...B.rooms.map(R => R.y));
    return B.rooms.some(R => Math.abs(R.y - y0) < 1e-6 && (R.doors || []).some(d => d.to === 'street'));
  });
}

const PLAN_N = +process.argv[2] || 200;
const FURN_N = 30; /* 30 per wealth = 90 furnished seeds (>= 60+) */
const seenKeys = new Set();
const batch = KF.batch({ indexed: true });
const adapter = IX.runtimeAdapter(KF, batch);
let totalFurnished = 0, totalPieces = 0;

for (const wealth of ['poor', 'middle', 'rich']) {
  const errs = [], warn = [], unr = [], drop = [], off = [], noRoom = [], notRes = [], dup = [], resFails = [];
  let rooms = 0;
  for (let i = 0; i < PLAN_N; i++) {
    const seed = (1000003 * i + 83) >>> 0;
    const H = SH.house({ wealth, seed, id: wealth + '-shl-' + i });
    const it = H.interior;
    if (!it) { errs.push(i + ': missing interior'); continue; }
    if (it.key !== 'shl_mod_' + wealth + '@' + seed) dup.push('bad key ' + it.key);
    if (seenKeys.has(it.key)) dup.push(it.key);
    seenKeys.add(it.key);

    let P;
    try { P = planOne(it); } catch (e) { errs.push(i + ' (' + H.frame.kind + '): ' + e.message); continue; }
    rooms += P.inst.rooms.length;
    if (P.warn.length) warn.push(i + ' (' + H.frame.kind + '): ' + P.warn[0]);
    if (P.unreached.length) unr.push(i + ' (' + H.frame.kind + '): ' + P.unreached.join(','));
    if (P.dropped.length) drop.push(i + ' (' + H.frame.kind + '): ' + P.dropped.join(','));
    if (!doorsOnOutline(it)) off.push(i + ' (' + H.frame.kind + ')');
    if (!doorsIntoRooms(P.inst)) noRoom.push(i + ' (' + H.frame.kind + ')');
    if (!residentKinds(P.kinds)) notRes.push(i + ' (' + H.frame.kind + '): ' + P.kinds.join(','));

    if (i < FURN_N) {
      let plans = {}, res = { fails: [] }, fseed = 0;
      for (let att = 0; att < 3; att++) {
        plans = {};
        P.inst.rooms.forEach(R => { plans[R.id] = IX.furnishRoom(R, adapter, { seed: fseed }); });
        res = S.auditResidence(P.inst, plans);
        if (!res.fails.length) break;
        fseed += 101;
      }
      if (res.fails.length) resFails.push(H.id + ' (' + H.frame.kind + '): ' + res.fails.join('; '));
      P.inst.rooms.forEach(R => {
        const pl = plans[R.id];
        IX.buildRoom(pl, adapter, R);
        totalPieces += pl.placements.length;
      });
      totalFurnished++;
    }
  }

  T.ok(wealth + ': ' + PLAN_N + ' interiors plan with 0 errors', errs.length === 0, errs.slice(0, 3).join(' | '));
  T.ok(wealth + ': 100% unique seed-qualified keys (shl_mod_' + wealth + '@<seed>)', dup.length === 0, dup.slice(0, 3).join(', '));
  T.ok(wealth + ': 0 planner warnings & 0 dropped rooms', warn.length === 0 && drop.length === 0, warn.concat(drop).slice(0, 3).join(' | '));
  T.ok(wealth + ': 0 unreached rooms', unr.length === 0, unr.slice(0, 3).join(' | '));
  T.ok(wealth + ': all street doors sit on body outline & enter ground room',
    off.length === 0 && noRoom.length === 0, off.concat(noRoom).slice(0, 4).join(', '));
  T.ok(wealth + ': all planned layouts satisfy residential room kinds', notRes.length === 0, notRes.slice(0, 3).join(' | '));
  T.ok(wealth + ': ' + FURN_N + ' furnished houses have 0 residence fails', resFails.length === 0, resFails.slice(0, 3).join(' | '));
  console.log('  ' + wealth + ': ' + rooms + ' rooms planned (' + (rooms / PLAN_N).toFixed(1) + '/house); ' + FURN_N + ' furnished clean');
}

/* Also verify the 4 enclosed fixed Shell enclave halls (70w-shl-fixed.js) plan & furnish cleanly */
const rPoly = (w, d, cx, cz) => [[cx - w / 2, cz - d / 2], [cx + w / 2, cz - d / 2], [cx + w / 2, cz + d / 2], [cx - w / 2, cz + d / 2]];
const fixedItems = [
  { key: 'shl_clamshell_tier@0', culture: 'iziz', wealth: 0.65, types: ['military', 'civic'], lot: [26, 22], residence: false, rooms: [],
    bodies: [{ id: 'hall', poly: rPoly(16, 12.4, 0, -0.4), y: 0.85, levels: [{ h: 4.6 }], wall: 0.36, slab: 0.25, roof: 'flat', doors: [{ at: [0, 5.8], w: 1.65 }], program: [['iz_vassal_hall', 'izwork_smith']] }] },
  { key: 'shl_blast_furnace@0', culture: 'iziz', wealth: 0.45, types: ['industry'], lot: [22, 20], residence: false, rooms: [],
    bodies: [{ id: 'casthouse', poly: rPoly(8.8, 10.6, 4.2, -0.6), y: 0.65, levels: [{ h: 4.0 }], wall: 0.30, slab: 0.25, roof: 'flat', doors: [{ at: [3.4, 4.7], w: 1.2 }], program: [['izwork_smith']] }] },
  { key: 'shl_peon_lockup@0', culture: 'iziz', wealth: 0.35, types: ['military', 'civic'], lot: [20, 18], residence: false, rooms: [],
    bodies: [{ id: 'lockup', poly: rPoly(11.6, 8.8, 0, -2.4), y: 0.60, levels: [{ h: 3.8 }], wall: 0.34, slab: 0.25, roof: 'flat', doors: [{ at: [0, 2.0], w: 1.25 }], program: [['iz_vassal_lockup', 'store']] }] },
  { key: 'shl_flyer_battery@0', culture: 'iziz', wealth: 0.65, types: ['military'], lot: [16, 16], residence: false, rooms: [],
    bodies: [{ id: 'magazine', poly: rPoly(9.2, 9.2, 0, 0), y: 0.80, levels: [{ h: 4.4 }], wall: 0.36, slab: 0.25, roof: 'flat', doors: [{ at: [0, 4.6], w: 1.25 }], program: [['iz_vassal_signals']] }] }
];
const fixedBad = [];
for (const fit of fixedItems) {
  const P = planOne(fit);
  if (P.warn.length || P.unreached.length || P.dropped.length || !doorsOnOutline(fit)) {
    fixedBad.push(fit.key + ': ' + P.warn.concat(P.unreached, P.dropped).join(','));
  }
  P.inst.rooms.forEach(R => {
    const pl = IX.furnishRoom(R, adapter, { seed: 0 });
    if ((pl.missing || []).length) fixedBad.push(fit.key + ' missing ' + JSON.stringify(pl.missing));
    IX.buildRoom(pl, adapter, R);
  });
}
T.ok('fixed Shell enclave halls (clamshell_tier, blast_furnace, peon_lockup, flyer_battery) plan & furnish cleanly',
  fixedBad.length === 0, fixedBad.join(' | '));

T.ok('furnished 90 modular Shell houses (>= 60+) with catalog geometry',
  totalFurnished >= 90 && totalPieces >= 450, 'houses=' + totalFurnished + ', pieces=' + totalPieces);

/* Negatives */
const H0 = SH.house({ wealth: 'middle', seed: 91, id: 'shl-neg0' }), it0 = H0.interior;
const badDoor = JSON.parse(JSON.stringify(it0));
badDoor.bodies[0].doors[0].at[0] += 3.0;
badDoor.bodies[0].doors[0].at[1] += 3.0;
T.neg('door 3 m off outline is caught', doorsOnOutline, badDoor, it0);

const noBed = JSON.parse(JSON.stringify(it0));
noBed.key += '-nobed';
noBed.bodies.forEach(b => { b.program = b.program.map(L => L.map(k => (k === 'bedroom' || k === 'cottage') ? 'store' : k)); });
T.neg('house stripped of bedrooms/cottages fails residence check', it => residentKinds(planOne(it).kinds), noBed, it0);

const twin = SH.house({ wealth: 'middle', seed: 91, id: 'twin' });
const diffSeed = SH.house({ wealth: 'middle', seed: 92, id: 'diff' });
T.neg('duplicate interior keys across two records are caught', p => p[0].interior.key !== p[1].interior.key, [H0, twin], [H0, diffSeed]);

T.done();
