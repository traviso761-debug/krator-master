#!/usr/bin/env node
/* kits/xanadu/tests/test-modular-interiors.js: the modular houses' interiors (M1b; PLAN-MODULAR-HOUSES.md; extra/90a XMOD.interior).
   Every house carries its own kits/interiors set item made from the record. Over N seeds a wealth (default 2000) the item is
   planned with the interiors core (kits/interiors/kit_bundle.py: src/, no build) and:
     - its key is unique per house (<def>@<seed>: the hollow drawer plans once per key);
     - it plans without an error and without a planner warning (a stair that fits neither as a stair nor as a ladder);
     - every body's street door stands on its outline, and opens into a ground-storey room;
     - every planned room is reached (the planner's own route check);
     - it is a residence by its planned rooms: a cottage, or a living room or kitchen with a bedroom;
     - a shop front opens into a shop; a balcony door is to:'balcony' on an upper storey (for M4's walk).
   The furnished residence audit (a bed, a food and an item container per unit) needs the master catalog: the sets sheet's
   verify.py --sets runs it in a browser. Negatives, each a fault and its fix: a door 2 m off its outline, a house with no
   bedroom, two houses sharing one key.
     node kits/xanadu/tests/test-modular-interiors.js [N] */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const X = require(path.join(__dirname, '..', 'extra', '90a-xa-mod-record.js'));
const N = +process.argv[2] || 2000;

let js = null;
for (const py of ['python3', 'python']) {
  try {
    js = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["xanadu"]).encode("utf-8"))', path.join(ROOT, 'kits', 'interiors')],
      { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* the next name */ }
}
if (!js) { console.log('FAIL no python to seal the interiors bundle (kits/interiors/kit_bundle.py)'); process.exit(1); }
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const IX = global.KratorInteriors, S = IX.sets;

/* a point's distance off an axis-aligned rect body's outline */
function offOutline(b, d) {
  const xs = b.poly.map(p => p[0]), zs = b.poly.map(p => p[1]);
  const x0 = Math.min(...xs), x1 = Math.max(...xs), z0 = Math.min(...zs), z1 = Math.max(...zs), x = d.at[0], z = d.at[1];
  const inX = x >= x0 - 1e-6 && x <= x1 + 1e-6, inZ = z >= z0 - 1e-6 && z <= z1 + 1e-6;
  const ex = Math.min(Math.abs(x - x0), Math.abs(x - x1)), ez = Math.min(Math.abs(z - z0), Math.abs(z - z1));
  return inX && inZ ? Math.min(ex, ez) : inZ ? ex : inX ? ez : Math.hypot(ex, ez);
}
const doorsOnOutline = it => it.bodies.every(b => (b.doors || []).every(d => offOutline(b, d) < 0.01));
/* a residence by its planned rooms (the furnished audit is the sheet's) */
const residentKinds = kinds => kinds.indexOf('cottage') >= 0 || ((kinds.indexOf('living') >= 0 || kinds.indexOf('kitchen') >= 0) && kinds.indexOf('bedroom') >= 0);

function plan(it) {
  const inst = S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
  const warn = [], unreached = [], dropped = [];
  for (const B of inst.buildings) {
    const R = B.report || {};
    (R.warnings || []).forEach(w => warn.push(B.id + ' ' + (w.msg || w)));
    (R.unreached || []).forEach(u => unreached.push(B.id + ' ' + (u.id || u)));
    (R.dropped || []).forEach(d => dropped.push(B.id + ' ' + (d.kind || d.id || d)));
  }
  return { inst, warn, unreached, dropped, kinds: inst.rooms.map(R => R.kind) };
}
/* the street door of each body opens into one of its ground-storey rooms */
function doorsIntoRooms(inst) {
  return inst.buildings.every(B => {
    const y0 = Math.min(...B.rooms.map(R => R.y));
    return B.rooms.some(R => Math.abs(R.y - y0) < 1e-6 && (R.doors || []).some(d => d.to === 'street'));
  });
}

const keys = new Set();
for (const wealth of ['poor', 'middle', 'rich']) {
  const errs = [], warn = [], unr = [], off = [], noRoom = [], notRes = [], shops = [], balc = [], dup = [];
  let rooms = 0, dropped = 0, nshop = 0, nbal = 0;
  for (let i = 0; i < N; i++) {
    const H = X.house({ wealth, seed: 1000003 * i + 17, id: wealth + '-' + i }), it = H.interior;
    if (!it) { errs.push(i + ': no interior'); continue; }
    if (keys.has(it.key)) dup.push(it.key); keys.add(it.key);
    let P;
    try { P = plan(it); } catch (e) { errs.push(i + ' (' + H.frame.kind + '): ' + e.message); continue; }
    rooms += P.inst.rooms.length; dropped += P.dropped.length;
    if (P.warn.length) warn.push(i + ' (' + H.frame.kind + ', ' + H.frame.storeys + ' storeys): ' + P.warn[0]);
    if (P.unreached.length) unr.push(i + ': ' + P.unreached.join(', '));
    if (!doorsOnOutline(it)) off.push(i);
    if (!doorsIntoRooms(P.inst)) noRoom.push(i + ' (' + H.frame.kind + ')');
    if (!residentKinds(P.kinds)) notRes.push(i + ' (' + H.frame.kind + '): ' + P.kinds.join(','));
    if (Object.values(H.slots).indexOf('shop') >= 0) { nshop++;
      const R0 = P.inst.rooms.filter(R => (R.doors || []).some(d => d.to === 'street'));
      if (!R0.some(R => R.kind === 'shop')) shops.push(i + ': ' + R0.map(R => R.kind).join(',')); }
    for (const b of it.balconies) { nbal++; if (b.to !== 'balcony' || !(b.level >= 1)) balc.push(i + ' ' + b.slot); }
  }
  T.ok(wealth + ': every house carries an interior that plans without an error (' + N + ' seeds)', errs.length === 0, errs.slice(0, 3).join(' || '));
  T.ok(wealth + ': every interior key is unique (<def>@<seed>)', dup.length === 0, dup.slice(0, 3).join(', '));
  T.ok(wealth + ': no planner warning (every stair fits)', warn.length === 0, warn.slice(0, 3).join(' || ') + (warn.length > 3 ? ' ... ' + warn.length : ''));
  T.ok(wealth + ': every street door on its body\'s outline', off.length === 0, off.slice(0, 5).join(', '));
  T.ok(wealth + ': every street door opens into a ground-storey room', noRoom.length === 0, noRoom.slice(0, 5).join(', ') + (noRoom.length > 5 ? ' ... ' + noRoom.length : ''));
  T.ok(wealth + ': every room reached', unr.length === 0, unr.slice(0, 3).join(' || ') + (unr.length > 3 ? ' ... ' + unr.length : ''));
  T.ok(wealth + ': every house a residence by its planned rooms', notRes.length === 0, notRes.slice(0, 4).join(' || ') + (notRes.length > 4 ? ' ... ' + notRes.length : ''));
  if (nshop) T.ok(wealth + ': a shop front opens into a shop (' + nshop + ' houses)', shops.length === 0, shops.slice(0, 4).join(' || '));
  if (nbal) T.ok(wealth + ': every balcony door to:\'balcony\' on an upper storey (' + nbal + ')', balc.length === 0, balc.slice(0, 4).join(', '));
  console.log('  ' + wealth + ': ' + rooms + ' rooms planned (' + (rooms / N).toFixed(1) + ' a house), ' + dropped + ' dropped by the planner');
}

/* negatives: a fault and its fix */
const H0 = X.house({ wealth: 'middle', seed: 17, id: 'neg' }), it0 = H0.interior;
const moved = JSON.parse(JSON.stringify(it0)); moved.bodies[0].doors[0].at[0] += 2; moved.bodies[0].doors[0].at[1] += 2;
T.neg('a door 2 m off its body\'s outline is caught', it => doorsOnOutline(it), moved, it0);
const noBed = JSON.parse(JSON.stringify(it0)); noBed.key += '-nobed'; noBed.bodies[0].program = noBed.bodies[0].program.map(L => L.map(k => k === 'bedroom' ? 'store' : k));
T.neg('a house with no bedroom is not a residence', it => residentKinds(plan(it).kinds), noBed, it0);
const twin = X.house({ wealth: 'middle', seed: 17, id: 'twin' }), other = X.house({ wealth: 'middle', seed: 18, id: 'other' });
T.neg('two houses sharing one key are caught', p => p[0].interior.key !== p[1].interior.key, [H0, twin], [H0, other]);
T.done();
