#!/usr/bin/env node
/* settlements/voth/catalog/tests/test-voth-colony-interiors.js: the Throne colony houses' interiors (VC2; PLAN-COLONY.md;
   mod/voth-colony-mod-record.js VCMOD.interior). Every house carries a kits/interiors set item made from its record. Over
   N seeds a wealth (default 600, with every zone, the forced frames and the four civic plans in every zone on top) the item is planned with the interiors core
   (kits/interiors/kit_bundle.py, no sets) and:
     - it plans without a planner warning (a stair that fits neither as a stair nor as a ladder) and every room is reached;
     - every body has a door, on its outline, opening into a ground-storey room ("every door leads into a room");
     - every planned door is a door the drawer draws: its id names a door slot of the record, and its point is VCMOD.openingAt's
       (the one measure the drawer reads), so the as-built pass finds no uncut door;
     - a dwelling is a residence by its planned rooms (a cottage, or a living room or kitchen with a bedroom); the lines plan
       their dormitories; a two-level body runs a stair or ladder between its levels;
     - an outside stair's upper door is a balcony door on the living storey, at the floor the stair reaches.
   Negatives, each a fault and its fix: a door 2 m off its outline, a body with no door, a house with no bedroom.
     node settlements/voth/catalog/tests/test-voth-colony-interiors.js [N] */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const M = require(path.join(__dirname, '..', 'mod', 'voth-colony-mod-record.js'));
const N = +process.argv[2] || 600;

let js = null;
for (const py of ['python3', 'python']) {
  try {
    js = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["-"]).encode("utf-8"))', path.join(ROOT, 'kits', 'interiors')],
      { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* the next name */ }
}
if (!js) { console.log('FAIL no python to seal the interiors bundle (kits/interiors/kit_bundle.py)'); process.exit(1); }
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const S = global.KratorInteriors.sets;
/* the page's fit hook: the item plans clean, as the hollow walls plan it (no warning, no room dropped, every room reached) */
M.setFit(it => S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' }).buildings
  .every(B => !((B.report || {}).warnings || []).length && !((B.report || {}).unreached || []).length && !((B.report || {}).dropped || []).length));

function offOutline(b, d) {
  const xs = b.poly.map(p => p[0]), zs = b.poly.map(p => p[1]);
  const x0 = Math.min(...xs), x1 = Math.max(...xs), z0 = Math.min(...zs), z1 = Math.max(...zs), x = d.at[0], z = d.at[1];
  const inX = x >= x0 - 1e-6 && x <= x1 + 1e-6, inZ = z >= z0 - 1e-6 && z <= z1 + 1e-6;
  const ex = Math.min(Math.abs(x - x0), Math.abs(x - x1)), ez = Math.min(Math.abs(z - z0), Math.abs(z - z1));
  return inX && inZ ? Math.min(ex, ez) : inZ ? ex : inX ? ez : Math.hypot(ex, ez);
}
const residentKinds = k => k.indexOf('cottage') >= 0 || ((k.indexOf('living') >= 0 || k.indexOf('kitchen') >= 0) && k.indexOf('bedroom') >= 0);

/* the item's own faults, without planning (the cheap checks the negatives exercise) */
function itemFaults(H, it) {
  const b = [];
  for (const B of it.bodies) {
    if (!(B.doors || []).length) b.push(B.id + ': no door');
    for (const d of B.doors || []) if (offOutline(B, d) > 0.01) b.push(B.id + ': door ' + d.id + ' ' + offOutline(B, d).toFixed(2) + ' m off the outline');
  }
  if (it.residence && !residentKinds(it.kinds)) b.push('a dwelling without a cottage, or a living room or kitchen and a bedroom');
  return b;
}
function planFaults(H, it) {
  const b = [], inst = S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
  const O = M.origin(H);
  for (const B of inst.buildings) {
    const R = B.report || {};
    (R.warnings || []).forEach(w => b.push(B.id + ' warns: ' + (w.msg || w)));
    (R.unreached || []).forEach(u => b.push(B.id + ' leaves ' + (u.id || u) + ' unreached'));
    const y0 = Math.min(...B.rooms.map(r => r.y));
    if (!B.rooms.some(r => Math.abs(r.y - y0) < 1e-6 && (r.doors || []).some(d => d.to === 'street'))) b.push(B.id + ': the street door opens into no ground room');
    if (B.levels.length > 1 && !(B.stairs || []).length) b.push(B.id + ': two levels and no stair or ladder');
    if (H.frame.kind === 'lines' && B.rooms.every(r => r.kind !== 'dormitory') && /house/.test(B.id)) b.push(B.id + ': lines without a dormitory');
  }
  const annexes = M.plan(H).ann;
  for (const B of it.bodies) for (const d of B.doors || []) {
    const slot = d.id.slice(H.id.length + 1);
    if (B.annex) {   /* a walled annex's door is VCMOD.annexDoor's, which the drawer draws too */
      const a = annexes.find(x => x.id === slot), q = a && M.annexDoor(H, a, O);
      if (!q) b.push(d.id + ': an annex door with no annex');
      else if (Math.hypot(q.at[0] - d.at[0], q.at[1] - d.at[1]) > 1e-6) b.push(d.id + ': planned off the annex door');
      continue;
    }
    const q = M.openingAt(H, slot, O);
    if (!q || !q.door) b.push(d.id + ': not a drawn door');
    else if (Math.hypot(q.at[0] - d.at[0], q.at[1] - d.at[1]) > 1e-6) b.push(d.id + ': planned off the drawn door');
  }
  for (const bc of it.balconies) {
    const q = M.openingAt(H, bc.slot, O);
    if (!q || !q.door || q.ground) b.push(bc.slot + ': a balcony door that is not a drawn living-storey door');
  }
  const planned = inst.rooms.map(r => r.kind);
  if (it.residence && !residentKinds(planned)) b.push('planned rooms ' + planned.join(',') + ' make no home');
  if (H.slots['access.0'] === 'st_outside' && H.frame.cells.some(c => c.lower > 0) && !it.balconies.length && H.style.state !== 'abandoned')
    b.push('an outside stair to a stone house with no door at its top');
  return { b, inst };
}

const keys = new Map(), stats = { houses: 0, rooms: 0, dropped: 0, ladders: 0, stairs: 0, byKind: {} };
function run(wealth, opt, n) {
  const lab = wealth + (opt ? ' ' + JSON.stringify(opt) : ''), bad = [];
  const want = opt && opt.frame, o = Object.assign({}, opt || {});
  delete o.frame;
  for (let s = 1, got = 0, tries = 0; got < n && tries < n * 40; s++, tries++) {
    const H = M.house(Object.assign({ id: 'vc' + s, wealth, seed: s * 104729 + 17 }, o));
    if (want && H.frame.kind !== want) continue;
    got++;
    const it = M.interior(H);
    const f = itemFaults(H, it).concat(planFaults(H, it).b);
    const pf = S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
    stats.houses++;
    for (const B of pf.buildings) {
      stats.rooms += B.rooms.length; stats.dropped += ((B.report || {}).dropped || []).length;
      for (const st of B.stairs || []) stats[st.kind === 'ladder' ? 'ladders' : 'stairs']++;
    }
    stats.byKind[H.frame.kind] = (stats.byKind[H.frame.kind] || 0) + 1;
    const prev = keys.get(it.key);
    if (prev && prev !== JSON.stringify(it.bodies)) f.push('key ' + it.key + ' names two interiors');
    keys.set(it.key, JSON.stringify(it.bodies));
    if (f.length) bad.push('seed ' + s + ' (' + H.frame.kind + '): ' + f[0]);
  }
  T.ok(lab + ': every interior plans clean, every door is drawn and leads into a room (' + n + ' seeds)', bad.length === 0, bad.length + ' bad: ' + bad.slice(0, 3).join(' | '));
}

for (const w of ['poor', 'middle', 'rich']) run(w, null, N);
for (const z of M.ZONES) for (const w of ['poor', 'middle', 'rich']) run(w, { zone: z }, Math.max(20, N / 10 | 0));
for (const w of ['poor', 'middle', 'rich']) for (const k of Object.keys(M.FRAME_WEALTH)) if (M.FRAME_WEALTH[k].indexOf(w) >= 0) run(w, { frame: k }, Math.max(20, N / 10 | 0));
for (const cv of M.CIVIC) for (const z of M.ZONES) run('rich', { civic: cv, zone: z }, Math.max(20, N / 20 | 0));
for (const st of ['abandoned', 'working']) run('rich', { occupant: 'planter', state: st }, Math.max(20, N / 10 | 0));
console.log('  ' + stats.houses + ' houses, ' + stats.rooms + ' rooms planned, ' + stats.dropped + ' dropped, ' + stats.stairs + ' stairs, ' + stats.ladders + ' ladders; frames ' + JSON.stringify(stats.byKind));

/* negatives: each a fault the checks must catch, and its fix */
{
  const H = M.house({ id: 'neg', wealth: 'middle', seed: 991 }), it = M.interior(H), clean = x => itemFaults(H, x).length === 0;
  const moved = JSON.parse(JSON.stringify(it)); moved.bodies[0].doors[0].at[1] += 2;
  T.neg('a door 2 m off its outline is caught', clean, moved, it);
  const shut = JSON.parse(JSON.stringify(it)); shut.bodies[0].doors = [];
  T.neg('a body with no door is caught', clean, shut, it);
  const nobed = JSON.parse(JSON.stringify(it)); nobed.kinds = nobed.kinds.filter(k => k !== 'bedroom' && k !== 'cottage');
  T.neg('a house with no bedroom is caught', clean, nobed, it);
}
T.done();
