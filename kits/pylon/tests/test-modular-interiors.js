#!/usr/bin/env node
/* kits/pylon/tests/test-modular-interiors.js: Pylon modular houses' hollow interiors (PYLMOD.interior).
   Over N seeds per wealth (default 2000), verifies every PYLMOD house's seed-qualified interior item
   (pyl_mod_<wealth>@<seed>) with KratorInteriors:
     - unique seed-qualified key per house;
     - cylindrical/hexagonal poor pods (capsule_tank_pod, hex_honeycomb) carry an explicit skip reason;
     - all 8 rectilinear/vaulted enclosed frames (cantilever_pod_stack, ring_portal_house, folk_banded_box,
       graded_vaults, stepped_modernist_terrace, crawler_workshop, pill_fin_slab, neo_ancient_villa) plan cleanly
       with zero warnings, zero unreached rooms, doors on outlines, and valid residential rooms. */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
require(path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'));
const P = require(path.join(__dirname, '..', 'extra', '88p-pyl-mod-record.js'));
const N = +process.argv[2] || 2000;

let js = null;
for (const py of ['python3', 'python']) {
  try {
    js = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["iziz", "pylon"]).encode("utf-8"))', path.join(ROOT, 'kits', 'interiors')],
      { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* try next */ }
}
if (!js) { console.log('FAIL no python to bundle KratorInteriors'); process.exit(1); }
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const IX = global.KratorInteriors, S = IX.sets;

const fits = it => !it.bodies || !it.bodies.length ||
  S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' }).buildings
    .every(B => !((B.report || {}).warnings || []).length && !((B.report || {}).unreached || []).length);
P.setFit(fits);

function offOutline(b, d) {
  const xs = b.poly.map(p => p[0]), zs = b.poly.map(p => p[1]);
  const x0 = Math.min(...xs), x1 = Math.max(...xs), z0 = Math.min(...zs), z1 = Math.max(...zs), x = d.at[0], z = d.at[1];
  const inX = x >= x0 - 1e-6 && x <= x1 + 1e-6, inZ = z >= z0 - 1e-6 && z <= z1 + 1e-6;
  const ex = Math.min(Math.abs(x - x0), Math.abs(x - x1)), ez = Math.min(Math.abs(z - z0), Math.abs(z - z1));
  return inX && inZ ? Math.min(ex, ez) : inZ ? ex : inX ? ez : Math.hypot(ex, ez);
}
const doorsOnOutline = it => it.bodies.every(b => (b.doors || []).every(d => offOutline(b, d) < 0.01));
const residentKinds = kinds => kinds.indexOf('cottage') >= 0 ||
  ((kinds.indexOf('living') >= 0 || kinds.indexOf('kitchen') >= 0 || kinds.indexOf('hall') >= 0) && kinds.indexOf('bedroom') >= 0);

function plan(it) {
  const inst = S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
  const warn = [], unreached = [];
  for (const B of inst.buildings) {
    const R = B.report || {};
    (R.warnings || []).forEach(w => warn.push(B.id + ' ' + (w.msg || w)));
    (R.unreached || []).forEach(u => unreached.push(B.id + ' ' + (u.id || u)));
  }
  return { inst, warn, unreached, kinds: inst.rooms.map(R => R.kind) };
}
function doorsIntoRooms(inst) {
  return inst.buildings.every(B => {
    const y0 = Math.min(...B.rooms.map(R => R.y));
    return B.rooms.some(R => Math.abs(R.y - y0) < 1e-6 && (R.doors || []).some(d => d.to === 'street'));
  });
}

const keys = new Set();
for (const wealth of ['poor', 'middle', 'rich']) {
  const errs = [], warn = [], unr = [], off = [], noRoom = [], notRes = [], dup = [];
  let rooms = 0, hollowCount = 0, skippedCount = 0;
  for (let i = 0; i < N; i++) {
    const H = P.house({ wealth, seed: 1000003 * i + 41, id: wealth + '-' + i }), it = H.interior;
    if (!it || it.key !== 'pyl_mod_' + wealth + '@' + H.seed) { errs.push(i + ': bad key'); continue; }
    if (keys.has(it.key)) dup.push(it.key); keys.add(it.key);
    if (!it.bodies.length) {
      if (!it.skip || wealth !== 'poor') errs.push(i + ': unexpected empty bodies without skip');
      skippedCount++;
      continue;
    }
    hollowCount++;
    let Pl;
    try { Pl = plan(it); } catch (e) { errs.push(i + ' (' + H.frame.kind + '): ' + e.message); continue; }
    rooms += Pl.inst.rooms.length;
    if (Pl.warn.length) warn.push(i + ' (' + H.frame.kind + '): ' + Pl.warn[0]);
    if (Pl.unreached.length) unr.push(i + ' (' + H.frame.kind + '): ' + Pl.unreached.join(','));
    if (!doorsOnOutline(it)) off.push(i + ' (' + H.frame.kind + ')');
    if (!doorsIntoRooms(Pl.inst)) noRoom.push(i + ' (' + H.frame.kind + ')');
    if (!residentKinds(Pl.kinds)) notRes.push(i + ' (' + H.frame.kind + '): ' + Pl.kinds.join(','));
  }
  T.ok(wealth + ': every house plans cleanly (' + N + ' seeds, ' + hollowCount + ' hollow, ' + skippedCount + ' pod-skip)', errs.length === 0, errs.slice(0, 3).join(' || '));
  T.ok(wealth + ': every interior key is seed-qualified & unique', dup.length === 0, dup.slice(0, 3).join(', '));
  T.ok(wealth + ': zero planner warnings on enclosed bodies', warn.length === 0, warn.slice(0, 3).join(' || '));
  T.ok(wealth + ': every door on its body outline', off.length === 0, off.slice(0, 4).join(', '));
  T.ok(wealth + ': every door opens into a ground-storey room', noRoom.length === 0, noRoom.slice(0, 4).join(', '));
  T.ok(wealth + ': every planned room reached', unr.length === 0, unr.slice(0, 3).join(' || '));
  T.ok(wealth + ': every enclosed house plans residential rooms', notRes.length === 0, notRes.slice(0, 3).join(' || '));
  console.log('  ' + wealth + ': ' + rooms + ' rooms planned across ' + hollowCount + ' enclosed houses');
}

/* Negatives */
const H0 = P.house({ wealth: 'middle', seed: 19, id: 'neg', kind: 'folk_banded_box' }), it0 = H0.interior;
const moved = JSON.parse(JSON.stringify(it0)); moved.bodies[0].doors[0].at[0] += 3; moved.bodies[0].doors[0].at[1] += 3;
T.neg('door 3 m off outline is caught', doorsOnOutline, moved, it0);
const noBed = JSON.parse(JSON.stringify(it0)); noBed.key += '-nobed';
noBed.bodies.forEach(b => { b.program = b.program.map(L => L.map(k => k === 'bedroom' ? 'store' : k)); });
T.neg('house with no bedroom is rejected as non-residential', it => residentKinds(plan(it).kinds), noBed, it0);

T.done();
