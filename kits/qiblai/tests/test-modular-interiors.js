#!/usr/bin/env node
/* kits/qiblai/tests/test-modular-interiors.js: Qiblai modular houses' interiors (Q-M1b / Q-M4; src/89q6a QMOD.interior).
   Over N seeds a wealth (default 2000), each house's kits/interiors set item is planned with the interiors core
   (kits/interiors/kit_bundle.py: src/, no build) and checked:
     - unique key per house (qb_mod_<wealth>@<seed>);
     - plans without an error and without a planner warning (every stair/ladder fits);
     - every street door on its body's outline and opening into a ground-storey room;
     - every planned room reached;
     - every house a residence by its planned rooms (cottage, or living/kitchen with bedroom);
     - every middle and rich house has a shrine room; every poor house carries a shrine niche;
     - a shop front opens into a shop; poor stable houses plan a stable;
     - roof steps planned cleanly (QMOD.setFit), doors on outline, under 10% shut.
   Negatives (fault and fix): door 2 m off outline, house with no bedroom, two houses sharing one key.
     node kits/qiblai/tests/test-modular-interiors.js [N] */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const Q = require(path.join(__dirname, '..', 'src', '89q6a-qb-mod-record.js'));
const N = +process.argv[2] || 2000;

let js = null;
for (const py of ['python3', 'python']) {
  try {
    js = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["qiblai"]).encode("utf-8"))', path.join(ROOT, 'kits', 'interiors')],
      { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* next name */ }
}
if (!js) { console.log('FAIL no python to seal the interiors bundle'); process.exit(1); }
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const IX = global.KratorInteriors, S = IX.sets;

/* fit hook matching the hollow walls' plan ('local.', seed 0) */
const fits = it => S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' }).buildings
  .every(B => !((B.report || {}).warnings || []).length && !((B.report || {}).unreached || []).length);
Q.setFit(fits);

function offOutline(b, d) {
  const xs = b.poly.map(p => p[0]), zs = b.poly.map(p => p[1]);
  const x0 = Math.min(...xs), x1 = Math.max(...xs), z0 = Math.min(...zs), z1 = Math.max(...zs), x = d.at[0], z = d.at[1];
  const inX = x >= x0 - 1e-6 && x <= x1 + 1e-6, inZ = z >= z0 - 1e-6 && z <= z1 + 1e-6;
  const ex = Math.min(Math.abs(x - x0), Math.abs(x - x1)), ez = Math.min(Math.abs(z - z0), Math.abs(z - z1));
  return inX && inZ ? Math.min(ex, ez) : inZ ? ex : inX ? ez : Math.hypot(ex, ez);
}
const doorsOnOutline = it => it.bodies.every(b => (b.doors || []).every(d => offOutline(b, d) < 0.01));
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
function doorsIntoRooms(inst) {
  return inst.buildings.every(B => {
    const y0 = Math.min(...B.rooms.map(R => R.y));
    return B.rooms.some(R => Math.abs(R.y - y0) < 1e-6 && (R.doors || []).some(d => d.to === 'street'));
  });
}

const keys = new Set();
for (const wealth of ['poor', 'middle', 'rich']) {
  const errs = [], warn = [], unr = [], off = [], noRoom = [], notRes = [], noShrine = [], shops = [], stables = [], dup = [], stepErr = [];
  let rooms = 0, dropped = 0, nshop = 0, nstable = 0, nstep = 0, shut = 0;
  for (let i = 0; i < N; i++) {
    const H = Q.house({ wealth, seed: 1000003 * i + 17, id: wealth + '-' + i, ends: ['', 'l', 'r', 'lr'][i % 4] }), it = H.interior;
    if (!it) { errs.push(i + ': no interior'); continue; }
    if (keys.has(it.key)) dup.push(it.key); keys.add(it.key);
    let P;
    try { P = plan(it); } catch (e) { errs.push(i + ' (' + H.frame.kind + '): ' + e.message); continue; }
    rooms += P.inst.rooms.length; dropped += P.dropped.length;
    if (P.warn.length) warn.push(i + ' (' + H.frame.kind + ', ' + H.frame.storeys + 's): ' + P.warn[0]);
    if (P.unreached.length) unr.push(i + ': ' + P.unreached.join(', '));
    if (!doorsOnOutline(it)) off.push(i);
    if (!doorsIntoRooms(P.inst)) noRoom.push(i);
    if (!residentKinds(P.kinds)) notRes.push(i + ': ' + P.kinds.join(','));
    if (wealth === 'poor') { if (!it.shrineNiche) noShrine.push(i + ': no shrineNiche'); }
    else { if (P.kinds.indexOf('shrine') < 0) noShrine.push(i + ': ' + P.kinds.join(',')); }
    const dPart = H.slots['F.0.' + H.style.doorBay];
    if (dPart === 'shop' || dPart === 'shopWin') {
      nshop++;
      const R0 = P.inst.rooms.filter(R => (R.doors || []).some(d => d.to === 'street'));
      if (!R0.some(R => R.kind === 'shop')) shops.push(i + ': ' + R0.map(R => R.kind).join(','));
    }
    if (H.style.groundUse === 'stable') {
      nstable++;
      if (P.kinds.indexOf('stable') < 0) stables.push(i + ': ' + P.kinds.join(','));
    }
    if (it.steps && it.steps.length) {
      nstep++;
      const s0 = it.steps[0];
      if (s0.closed) shut++;
      else {
        const topR = P.inst.rooms.filter(R => Math.abs(R.y - s0.y) < .02);
        const on = offOutline({ poly: [[s0.cx - s0.w / 2, s0.cz - s0.d / 2], [s0.cx + s0.w / 2, s0.cz + s0.d / 2]] }, { at: s0.door });
        if (!topR.length) stepErr.push(i + ': no room at roof step');
        if (on > .01) stepErr.push(i + ': step door ' + on.toFixed(2) + ' m off outline');
        if (!it.roofDeck || Math.abs(it.roofDeck.y - s0.y) > 1e-6) stepErr.push(i + ': no roofDeck at step floor');
      }
    }
  }
  T.ok(wealth + ': every house plans without an error (' + N + ' seeds)', errs.length === 0, errs.slice(0, 3).join(' || '));
  T.ok(wealth + ': every interior key is unique (<def>@<seed>)', dup.length === 0, dup.slice(0, 3).join(', '));
  T.ok(wealth + ': no planner warning (every stair fits)', warn.length === 0, warn.slice(0, 3).join(' || ') + (warn.length > 3 ? ' ... ' + warn.length : ''));
  T.ok(wealth + ': every street door on its body\'s outline', off.length === 0, off.slice(0, 5).join(', '));
  T.ok(wealth + ': every street door opens into a ground-storey room', noRoom.length === 0, noRoom.slice(0, 5).join(', '));
  T.ok(wealth + ': every room reached', unr.length === 0, unr.slice(0, 3).join(' || '));
  T.ok(wealth + ': every house a residence by its planned rooms', notRes.length === 0, notRes.slice(0, 4).join(' || '));
  T.ok(wealth + ': every house has its shrine (room for middle/rich, niche for poor)', noShrine.length === 0, noShrine.slice(0, 4).join(' || '));
  if (nshop) T.ok(wealth + ': a shop front opens into a shop (' + nshop + ' houses)', shops.length === 0, shops.slice(0, 4).join(' || '));
  if (nstable) T.ok(wealth + ': poor stable houses plan a stable (' + nstable + ' houses)', stables.length === 0, stables.slice(0, 4).join(' || '));
  if (nstep) {
    T.ok(wealth + ': every roof step planned cleanly (' + nstep + ' steps, ' + shut + ' shut)', stepErr.length === 0, stepErr.slice(0, 4).join(' || '));
    T.ok(wealth + ': under 10% of roof steps stand shut', shut <= nstep * .1, shut + ' of ' + nstep);
  }
  console.log('  ' + wealth + ': ' + rooms + ' rooms planned (' + (rooms / N).toFixed(1) + ' a house), ' + dropped + ' dropped, ' + shut + '/' + nstep + ' steps shut');
}

/* negatives */
/* the slope forms (89q6a DROPS; settlements/theodiga/PLAN-PROVINCE.md 2d): the undercroft plans as its own store or byre, reached
   by its own door in the back wall, the house above as it was; a cellar plans no room */
{
  const bad = [], NS = Math.max(8, Math.round(N / 40));
  for (const wealth of ['poor', 'middle', 'rich']) for (const drop of ['cellar', 'one', 'one-tall', 'two', 'two-tall']) for (let i = 0; i < NS; i++) {
    const H = Q.house({ wealth, seed: 9001 * i + 7, id: 'slope', drop }), it = H.interior, p = plan(it);
    if (p.warn.length || p.unreached.length) bad.push(`${wealth}/${drop}#${i}: ${p.warn.concat(p.unreached).slice(0, 2).join('; ')}`);
    if (!doorsOnOutline(it)) bad.push(`${wealth}/${drop}#${i}: a door off its outline`);
    if (!residentKinds(p.kinds)) bad.push(`${wealth}/${drop}#${i}: not a residence`);
  }
  T.ok('every slope form plans clean: the undercroft reached by its own back door, the house above still a residence', bad.length === 0, bad.slice(0, 4).join(' | '));
}
const H0 = Q.house({ wealth: 'middle', seed: 17, id: 'neg' }), it0 = H0.interior;
const moved = JSON.parse(JSON.stringify(it0)); moved.bodies[0].doors[0].at[0] += 2; moved.bodies[0].doors[0].at[1] += 2;
T.neg('a door 2 m off its body\'s outline is caught', it => doorsOnOutline(it), moved, it0);
const noBed = JSON.parse(JSON.stringify(it0)); noBed.key += '-nobed'; noBed.bodies[0].program = noBed.bodies[0].program.map(L => L.map(k => k === 'bedroom' ? 'store' : k));
T.neg('a house with no bedroom is not a residence', it => residentKinds(plan(it).kinds), noBed, it0);
const twin = Q.house({ wealth: 'middle', seed: 17, id: 'twin' }), other = Q.house({ wealth: 'middle', seed: 18, id: 'other' });
T.neg('two houses sharing one key are caught', p => p[0].interior.key !== p[1].interior.key, [H0, twin], [H0, other]);
T.done();
