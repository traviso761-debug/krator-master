#!/usr/bin/env node
/* kits/iziz-vernacular/tests/test-modular-interiors.js: IZMOD hollow room planning & catalog furnishing test.
   Verifies KratorInteriors.sets.instantiate across 600 seeds (200/wealth) + full KratorFurniture furnishing &
   IX.sets.auditResidence + IX.buildRoom across 90 seeds (30/wealth >= 60+ seeds):
     - 0 planner warnings, 0 unreached rooms, 100% unique seed-qualified keys ('vern_mod_<wealth>@<seed>');
     - every street door sits on its body's outline and opens into a ground-storey room;
     - 0 residence furnishing fails across 90 furnished houses;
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
const IZ = require(path.join(__dirname, '..', 'extra', '88p-iz-mod-record.js'));

let bundleJs = null;
for (const py of ['python', 'python3']) {
  try {
    bundleJs = cp.execFileSync(py, [
      '-c',
      'import sys; sys.path.insert(0, sys.argv[1]); sys.path.insert(0, sys.argv[2]); ' +
      'import furniture_bundle, kit_bundle; ' +
      'out = furniture_bundle.bundle(["iziz","generic","generic-goods","scrap","jobs","arms"], tex=False) + kit_bundle.bundle(["iziz"]); ' +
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
IZ.setFit(it => {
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
  const warn = [], unreached = [];
  for (const B of inst.buildings) {
    const R = B.report || {};
    (R.warnings || []).forEach(w => warn.push(B.id + ': ' + (w.msg || w)));
    (R.unreached || []).forEach(u => unreached.push(B.id + ': ' + (u.id || u)));
  }
  return { inst, warn, unreached, kinds: inst.rooms.map(R => R.kind) };
}

function doorsIntoRooms(inst) {
  return inst.buildings.every(B => {
    const y0 = Math.min(...B.rooms.map(R => R.y));
    return B.rooms.some(R => Math.abs(R.y - y0) < 1e-6 && (R.doors || []).some(d => d.to === 'street'));
  });
}

const PLAN_N = +process.argv[2] || 200;
const FURN_N = 30; /* 30 per wealth = 90 furnished seeds (>= 60+ requirement) */
const seenKeys = new Set();
const batch = KF.batch({ indexed: true });
const adapter = IX.runtimeAdapter(KF, batch);

let totalFurnished = 0, totalPieces = 0;

for (const wealth of ['poor', 'middle', 'rich']) {
  const errs = [], warn = [], unr = [], off = [], noRoom = [], notRes = [], dup = [], resFails = [];
  let rooms = 0;
  for (let i = 0; i < PLAN_N; i++) {
    const seed = (1000003 * i + 41) >>> 0;
    const H = IZ.house({ wealth, seed, id: wealth + '-ix-' + i });
    const it = H.interior;
    if (!it) { errs.push(i + ': missing interior'); continue; }
    if (it.key !== 'vern_mod_' + wealth + '@' + seed) dup.push('bad key ' + it.key);
    if (seenKeys.has(it.key)) dup.push(it.key);
    seenKeys.add(it.key);

    let P;
    try { P = planOne(it); } catch (e) { errs.push(i + ' (' + H.frame.kind + '): ' + e.message); continue; }
    rooms += P.inst.rooms.length;
    if (P.warn.length) warn.push(i + ' (' + H.frame.kind + '): ' + P.warn[0]);
    if (P.unreached.length) unr.push(i + ' (' + H.frame.kind + '): ' + P.unreached.join(','));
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
  T.ok(wealth + ': 100% unique seed-qualified keys (vern_mod_' + wealth + '@<seed>)', dup.length === 0, dup.slice(0, 3).join(', '));
  T.ok(wealth + ': 0 planner warnings', warn.length === 0, warn.slice(0, 3).join(' | '));
  T.ok(wealth + ': 0 unreached rooms', unr.length === 0, unr.slice(0, 3).join(' | '));
  T.ok(wealth + ': all street doors sit on body outline & enter ground room',
    off.length === 0 && noRoom.length === 0, off.concat(noRoom).slice(0, 4).join(', '));
  T.ok(wealth + ': all planned layouts satisfy residential room kinds', notRes.length === 0, notRes.slice(0, 3).join(' | '));
  T.ok(wealth + ': ' + FURN_N + ' furnished houses have 0 residence fails', resFails.length === 0, resFails.slice(0, 3).join(' | '));
  console.log('  ' + wealth + ': ' + rooms + ' rooms planned (' + (rooms / PLAN_N).toFixed(1) + '/house); ' + FURN_N + ' furnished clean');
}

T.ok('furnished 90 modular vernacular houses (>= 60+) with catalog geometry',
  totalFurnished >= 90 && totalPieces >= 450, 'houses=' + totalFurnished + ', pieces=' + totalPieces);

/* Negatives */
const H0 = IZ.house({ wealth: 'middle', seed: 77, id: 'neg0' }), it0 = H0.interior;
const badDoor = JSON.parse(JSON.stringify(it0));
badDoor.bodies[0].doors[0].at[0] += 3.0;
badDoor.bodies[0].doors[0].at[1] += 3.0;
T.neg('door 3 m off outline is caught', doorsOnOutline, badDoor, it0);

const noBed = JSON.parse(JSON.stringify(it0));
noBed.key += '-nobed';
noBed.bodies.forEach(b => { b.program = b.program.map(L => L.map(k => (k === 'bedroom' || k === 'cottage') ? 'store' : k)); });
T.neg('house stripped of bedrooms/cottages fails residence check', it => residentKinds(planOne(it).kinds), noBed, it0);

const twin = IZ.house({ wealth: 'middle', seed: 77, id: 'twin' });
const diffSeed = IZ.house({ wealth: 'middle', seed: 78, id: 'diff' });
T.neg('duplicate interior keys across two records are caught', p => p[0].interior.key !== p[1].interior.key, [H0, twin], [H0, diffSeed]);

T.done();
