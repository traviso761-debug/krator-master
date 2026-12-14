#!/usr/bin/env node
/* kits/xanadu/tests/test-modular-interiors.js: the modular houses' interiors (M1b; PLAN-MODULAR-HOUSES.md; extra/88p XMOD.interior).
   Every house carries its own kits/interiors set item made from the record. Over N seeds a wealth (default 2000) the item is
   planned with the interiors core (kits/interiors/kit_bundle.py: src/, no build) and:
     - its key is unique per house (<def>@<seed>: the hollow drawer plans once per key);
     - it plans without an error and without a planner warning (a stair that fits neither as a stair nor as a ladder);
     - every body's street door stands on its outline, and opens into a ground-storey room;
     - every planned room is reached (the planner's own route check);
     - it is a residence by its planned rooms: a cottage, or a living room or kitchen with a bedroom;
     - a shop front opens into a shop; a balcony door is to:'balcony' on an upper storey, its deck before the door at the floor;
     - a trade's back door (B.0.0, on a house big enough to keep its stair clear of it) opens from a ground room, and a workshop in the programme is planned (MC2);
     - M4: a roof stair hut is a planned level reached by the planner's own stair or ladder (the record keeps the first spot the
       planner fits: XMOD.setFit, as the page sets it), its door on its own outline facing the deck; with no spot that fits it
       stands shut, unplanned (counted, and held under 10% of the huts).
   The furnished residence audit (a bed, a food and an item container per unit) needs the master catalog: the sets sheet's
   verify.py --sets runs it in a browser. Negatives, each a fault and its fix: a door 2 m off its outline, a house with no
   bedroom, two houses sharing one key. The town's options (every context frame, the small lot, a district's mix: N/10 seeds each;
   every trade at each wealth: N/40) run the same checks.
     node kits/xanadu/tests/test-modular-interiors.js [N] */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const X = require(path.join(__dirname, '..', 'extra', '88p-xa-mod-record.js'));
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
/* the page's fit hook (settlements/xanadu 89y): the item plans clean as the hollow walls plan it */
const fits = it => S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' }).buildings
  .every(B => !((B.report || {}).warnings || []).length && !((B.report || {}).unreached || []).length);
X.setFit(fits);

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

/* every key names one interior: two houses that share a key must share their item (the same record under two towns' options) */
const keys = new Map();
/* a run: N seeds of one wealth under one set of the town's options (none: the default houses; PLAN-MODULAR-CITIES.md MC1-MC2) */
function run(wealth, opt, N) {
  const lab = wealth + (opt ? ' ' + JSON.stringify(opt) : ''), yards = [];
  let nyard = 0;
  const errs = [], warn = [], unr = [], off = [], noRoom = [], notRes = [], shops = [], balc = [], dup = [], huts = [];
  let rooms = 0, dropped = 0, nshop = 0, nbal = 0, nhut = 0, shut = 0;
  for (let i = 0; i < N; i++) {
    const H = X.house(Object.assign({ wealth, seed: 1000003 * i + 17, id: wealth + '-' + i }, opt)), it = H.interior;
    if (!it) { errs.push(i + ': no interior'); continue; }
    const js = JSON.stringify(it); if (keys.has(it.key) && keys.get(it.key) !== js) dup.push(it.key); keys.set(it.key, js);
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
    for (const b of it.balconies) { nbal++; if (b.to !== 'balcony' || !(b.level >= 1) || !(b.deck && b.deck[2] < b.at[1] && b.deck[3] > b.at[1] && b.at[0] > b.deck[0] && b.at[0] < b.deck[1])) balc.push(i + ' ' + b.slot); }
    if (H.frame.trade) { nyard++; const T0 = X.TRADES[H.frame.trade];
      const yd = it.bodies[0].doors.find(d => /\.yard$/.test(d.id || ''));
      if (H.slots['B.0.0'] && !yd) yards.push(i + ': a back door slot and no yard door in the plan');
      if (yd && !P.inst.rooms.some(R => (R.doors || []).some(d => d.to === 'street' && Math.hypot(d.at[0] - yd.at[0], d.at[1] - yd.at[1]) < (it.bodies[0].wall || .5) + .2))) yards.push(i + ': no room opens onto the yard');
      if (T0.work && [].concat(...it.bodies[0].program).indexOf('workshop') >= 0 && P.kinds.indexOf('workshop') < 0) yards.push(i + ' (' + H.frame.trade + '): no workshop: ' + P.kinds.join(',')); }
    if (it.roofStair) { nhut++; const h = it.hut;
      if (!h) huts.push(i + ': no hut'); else if (h.closed) shut++;
      else { const top = P.inst.rooms.filter(R => Math.abs(R.y - h.y) < .01), on = offOutline({ poly: [[h.cx - h.w / 2, h.cz - h.d / 2], [h.cx + h.w / 2, h.cz + h.d / 2]] }, { at: h.door });
        if (!top.length) huts.push(i + ' (' + h.spot + '): no room at the hut level');
        if (on > .01) huts.push(i + ' (' + h.spot + '): the hut door ' + on.toFixed(2) + ' m off its outline');
        if (!it.roofDeck || Math.abs(it.roofDeck.y - h.y) > 1e-6) huts.push(i + ': no roof deck at the hut floor'); } }
  }
  T.ok(lab + ': every house carries an interior that plans without an error (' + N + ' seeds)', errs.length === 0, errs.slice(0, 3).join(' || '));
  T.ok(lab + ': every interior key names one interior (<def>@<seed>[~options])', dup.length === 0, dup.slice(0, 3).join(', '));
  T.ok(lab + ': no planner warning (every stair fits)', warn.length === 0, warn.slice(0, 3).join(' || ') + (warn.length > 3 ? ' ... ' + warn.length : ''));
  T.ok(lab + ': every street door on its body\'s outline', off.length === 0, off.slice(0, 5).join(', '));
  T.ok(lab + ': every street door opens into a ground-storey room', noRoom.length === 0, noRoom.slice(0, 5).join(', ') + (noRoom.length > 5 ? ' ... ' + noRoom.length : ''));
  T.ok(lab + ': every room reached', unr.length === 0, unr.slice(0, 3).join(' || ') + (unr.length > 3 ? ' ... ' + unr.length : ''));
  T.ok(lab + ': every house a residence by its planned rooms', notRes.length === 0, notRes.slice(0, 4).join(' || ') + (notRes.length > 4 ? ' ... ' + notRes.length : ''));
  if (nshop) T.ok(lab + ': a shop front opens into a shop (' + nshop + ' houses)', shops.length === 0, shops.slice(0, 4).join(' || '));
  if (nbal) T.ok(lab + ': every balcony door to:\'balcony\' on an upper storey, its deck before it (' + nbal + ')', balc.length === 0, balc.slice(0, 4).join(', '));
  if (nhut) { T.ok(lab + ': every roof stair hut planned as a level reached by its stair, its door on its outline (' + nhut + ' huts, ' + shut + ' shut)', huts.length === 0, huts.slice(0, 4).join(' || '));
    T.ok(lab + ': under 10% of the huts stand shut (no spot the planner fits)', shut <= nhut * .1, shut + ' of ' + nhut); }
  if (nyard) T.ok(lab + ': its yard door opens from a room, a workshop in the programme is planned (' + nyard + ')', yards.length === 0, yards.slice(0, 4).join(' || '));
  console.log('  ' + lab + ': ' + rooms + ' rooms planned (' + (rooms / N).toFixed(1) + ' a house), ' + dropped + ' dropped by the planner');
}
for (const wealth of ['poor', 'middle', 'rich']) run(wealth, null, N);
const NO = Math.max(40, Math.round(N / 10));
for (const [w, opt] of [['poor', { frame: 'hut' }], ['poor', { frame: 'rowend' }], ['poor', { frame: 'ghat' }], ['middle', { frame: 'terrace' }],
  ['middle', { frame: 'rowend' }], ['middle', { frame: 'arcade' }], ['middle', { frame: 'ghat' }], ['rich', { frame: 'terrace' }],
  ['poor', { small: true }], ['middle', { mix: { frame: { terrace: 2, arcade: 1 }, part: { badgir: 5 } } }]]) run(w, opt, NO);
for (const w of ['poor', 'middle', 'rich']) for (const t of Object.keys(X.TRADES)) run(w, { trade: t }, Math.max(20, Math.round(N / 40)));
for (const w of ['poor', 'middle', 'rich']) for (const d of ['cellar', 'one', 'one-tall', 'two', 'two-tall']) run(w, { drop: d }, Math.max(20, Math.round(N / 40)));
run('poor', { small: true, trade: 'farmer' }, NO);
run('poor', { small: true, drop: 'two' }, Math.max(20, Math.round(N / 40)));

/* negatives: a fault and its fix */
const H0 = X.house({ wealth: 'middle', seed: 17, id: 'neg' }), it0 = H0.interior;
const moved = JSON.parse(JSON.stringify(it0)); moved.bodies[0].doors[0].at[0] += 2; moved.bodies[0].doors[0].at[1] += 2;
T.neg('a door 2 m off its body\'s outline is caught', it => doorsOnOutline(it), moved, it0);
const noBed = JSON.parse(JSON.stringify(it0)); noBed.key += '-nobed'; noBed.bodies[0].program = noBed.bodies[0].program.map(L => L.map(k => k === 'bedroom' ? 'store' : k));
T.neg('a house with no bedroom is not a residence', it => residentKinds(plan(it).kinds), noBed, it0);
const twin = X.house({ wealth: 'middle', seed: 17, id: 'twin' }), other = X.house({ wealth: 'middle', seed: 18, id: 'other' });
T.neg('two houses sharing one key are caught', p => p[0].interior.key !== p[1].interior.key, [H0, twin], [H0, other]);
T.done();
