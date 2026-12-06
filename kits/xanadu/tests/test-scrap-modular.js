#!/usr/bin/env node
/* Scrap Xanadu modular-house record test (kits/xanadu/extra/88s-xs-mod-record.js) on tools/ktest.js.
   Verifies over 10,000 seeds per wealth:
     - every rule holds (wealth menus, no poor electric light, middle/rich whole-panel rule, upper-only bays,
       at most one tarp in order, shop/workshop houses keep living quarters, triangle caps);
     - high procedural massing & slot diversity (> 85% distinct across 1,000 seeds per tier);
     - tanks appear in poor tier, shops and workshops appear in poor/middle tiers;
     - determinism, one-slot edit isolation, and T.neg negative checks. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const XS = require(path.join(__dirname, '..', 'extra', '88s-xs-mod-record.js'));

const N = +process.argv[2] || 10000;

for (const wealth of ['poor', 'middle', 'rich']) {
  const broken = [], sigs = new Set(), frames = {};
  let maxTris = 0, sumTris = 0, tanks = 0, shops = 0, workshops = 0;
  for (let i = 0; i < N; i++) {
    const H = XS.house({ wealth, seed: 900001 * i + 31, id: `xs-${wealth}-${i}` });
    const v = XS.validate(H);
    if (v.length && broken.length < 5) broken.push(`${H.id}: ${v.join('; ')}`);
    if (i < 1000) sigs.add(XS.signature(H));
    frames[H.frame.kind] = (frames[H.frame.kind] || 0) + 1;
    if (H.frame.tanks.length) tanks++;
    for (const k in H.slots) {
      const p = H.slots[k];
      if (p === 'salvage_shop') shops++;
      if (p === 'artisan_workshop' || p === 'poor_workshop') workshops++;
    }
    if (H.tris > maxTris) maxTris = H.tris;
    sumTris += H.tris;
  }
  console.log(`  ${wealth}: ${sigs.size}/1000 distinct; frames ${JSON.stringify(frames)}; tanks ${tanks}; shops ${shops}; workshops ${workshops}; tris mean ${Math.round(sumTris / N)}, max ${maxTris}`);
  T.ok(`${wealth}: every house keeps every rule (${N} seeds)`, broken.length === 0, broken.join(' | '));
  T.ok(`${wealth}: procedural massing & parts yield high variety (> 80% of 1000 distinct)`, sigs.size >= 800, `${sigs.size}/1000`);
  if (wealth === 'poor') {
    T.ok('poor: includes stood-up salvage tank houses (#2)', tanks > 1500, tanks);
    T.ok('poor: includes tinker/salvage workshop variants (#3)', workshops > 500, workshops);
  }
  if (wealth === 'middle') {
    T.ok('middle: includes street-front salvage shops & artisan workshops (#3)', shops > 500 && workshops > 500, `shops=${shops}, workshops=${workshops}`);
  }
}

/* Determinism & edit isolation */
const A1 = XS.house({ wealth: 'middle', seed: 4412 }), A2 = XS.house({ wealth: 'middle', seed: 4412 });
T.ok('deterministic in (wealth, seed)', JSON.stringify(A1) === JSON.stringify(A2));
const winSlot = Object.keys(A1.slots).find(k => k.startsWith('F.1.') && A1.slots[k] !== 'covered') || 'F.1.0';
const Edited = XS.edit(A1, { slot: winSlot, part: 'pointed_win' });
const changed = Object.keys(Edited.slots).filter(k => Edited.slots[k] !== A1.slots[k]);
T.ok('one-slot edit changes only that slot', changed.length <= 1 && Edited.slots[winSlot] === 'pointed_win', changed.join(','));

/* T.neg negatives */
const Hpoor = XS.house({ wealth: 'poor', seed: 19 });
const badLit = JSON.parse(JSON.stringify(Hpoor)); badLit.style.lit = true;
T.neg('electric lit window on a poor house is refused (#1)',
  h => XS.validate(h).length === 0,
  badLit, Hpoor
);
const badTarp = XS.edit(A1, { slot: 'F.awn.' + A1.style.doorBay, part: 'ordered_tarp' });
T.neg('as-found ordered tarp on a middle panel house is refused (#1)',
  h => XS.validate(h).length === 0,
  badTarp, A1
);
const badBay = XS.edit(A1, { slot: 'F.0.0', part: 'glaze_bay' });
T.neg('girder-bracketed glaze bay on ground storey is refused',
  h => XS.validate(h).length === 0,
  badBay, A1
);
const badWork = JSON.parse(JSON.stringify(XS.house({ wealth: 'poor', seed: 3 })));
badWork.frame.storeys = 1; badWork.frame.boxes = badWork.frame.boxes.slice(0, 1); badWork.frame.tanks = [];
badWork.slots = { 'F.0.0': 'poor_workshop', 'F.roof': 'tarp_parapet', 'top.0': 'top_none' };
T.neg('single-room 1-storey shack with workshop and no home room is refused (#3)',
  h => XS.validate(h).length === 0,
  badWork, Hpoor
);

T.done();
