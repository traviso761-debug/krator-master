#!/usr/bin/env node
/* Tin-Skulls shanty record test (kits/tin-skulls/PLAN.md, step T1) on tools/ktest.js.
   Over many seeds at each site and rank: every rule holds (menus, no black voids, glass rare, frame by site, salvage by site,
   the serial mark, a prime's front, cell span, doors a body passes, headroom, a household's rooms, the triangle cap); each
   site builds its own frames; variety; determinism; a one-slot edit; a pinned digest; and negatives, each a fault the rules
   catch and its fix they pass. */
'use strict';
const path = require('path'), crypto = require('crypto');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const TS = require(path.join(__dirname, '..', 'src', '88p-ts-mod-record.js'));

const N = +process.argv[2] || 3000;
const frames = {};
let hullInBasin = 0;
for (const site of TS.SITES) {
  for (const rank of TS.RANKS) {
    const broken = [], sigs = new Set();
    let rooms = 0;
    for (let i = 0; i < N; i++) {
      const H = TS.house({ rank, site, seed: 700001 * i + 17, id: `ts-${site}-${rank}-${i}` });
      const v = TS.validate(H);
      if (v.length && broken.length < 4) broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
      if (i < 500) sigs.add(TS.signature(H));
      const fk = site + '/' + H.frame.kind; frames[fk] = (frames[fk] || 0) + 1;
      rooms += H.interior.rooms.length;
      if (site === 'basin') for (const k in H.slots) if (TS.PARTS[H.slots[k]].hull) hullInBasin++;
    }
    console.log(`  ${site}/${rank}: ${sigs.size}/500 distinct; rooms ${(rooms / N).toFixed(2)} a shanty`);
    T.ok(`${site}/${rank}: every shanty keeps every rule (${N} seeds)`, broken.length === 0, broken.join(' | '));
    T.ok(`${site}/${rank}: varied (over 300 of 500 distinct)`, sigs.size > 300, `${sigs.size}/500`);
  }
}
console.log('  frames: ' + JSON.stringify(frames));
T.ok('each site builds its own frames', TS.FRAMES.every(k => frames['wreck/' + k] > 0) && !frames['rim/wingshade'] && !frames['basin/lean'] && !frames['basin/wingshade'],
  JSON.stringify(frames));
T.ok('no hull salvage in the SE basin (scarce there)', hullInBasin === 0, hullInBasin);

/* determinism, a one-slot edit, a pinned digest over the default records (an option added later must leave them alone) */
const A = TS.house({ rank: 'senior', site: 'wreck', seed: 4242 }), B = TS.house({ rank: 'senior', site: 'wreck', seed: 4242 });
T.ok('deterministic in (rank, site, seed)', JSON.stringify(A) === JSON.stringify(B));
const E = TS.edit(A, { slot: 'yard', part: 'waxPot' });
const changed = Object.keys(E.slots).filter(k => E.slots[k] !== A.slots[k]);
T.ok('a one-slot edit changes that slot only', changed.length <= 1 && E.slots.yard === 'waxPot', changed.join(','));
const h = crypto.createHash('sha1');
for (const site of TS.SITES) for (const rank of TS.RANKS) for (let i = 0; i < 200; i++) h.update(TS.signature(TS.house({ rank, site, seed: 31 * i + 5 })));
const digest = h.digest('hex').slice(0, 16);
console.log('  digest ' + digest);
T.ok('the default records match the pinned digest', digest === 'cfacb7b92dab8861', digest);
const S = TS.house({ rank: 'unit', site: 'rim', seed: 5, state: 'shattered' });
T.ok('a shattered shanty plans no rooms and carries no serial', S.interior.skip != null && S.slots.serial === 'serialNone' && !TS.validate(S).length, TS.validate(S).join('; '));

/* negatives: the fault fails the rules, the fix passes */
const ok0 = x => TS.validate(x).length === 0;
T.neg('an open hole for a door is a black void, refused', ok0, TS.edit(A, { slot: 'door.c0', part: 'openDoor' }), A);
T.neg('an uncovered vent is refused', ok0, TS.edit(A, { slot: 'vent.c0', part: 'openVent' }), A);
const unit = TS.house({ rank: 'unit', site: 'wreck', seed: 9 });
T.neg('a unit with an Ancient pane is refused (glass is a prime\'s)', ok0, TS.edit(unit, { slot: 'vent.c0', part: 'glazedPane' }), unit);
const basin = TS.house({ rank: 'senior', site: 'basin', seed: 11, frame: 'panel' });
T.neg('a hull roof in the SE basin is refused (salvage is scarce there)', ok0, TS.edit(basin, { slot: 'roof', part: 'flatHull' }), basin);
T.neg('a standing shanty without its serial fails', ok0, TS.edit(A, { slot: 'serial', part: 'serialNone' }), A);
const prime = TS.house({ rank: 'prime', site: 'wreck', seed: 12 });
T.neg('a prime without a plated front fails', ok0, TS.edit(prime, { slot: 'plating', part: 'plateTotem' }), prime);
const rib = TS.house({ rank: 'unit', site: 'rim', seed: 8, frame: 'ribtent' });
T.neg('a rib tent too low for its door fails', ok0, (() => { const x = JSON.parse(JSON.stringify(rib)); x.frame.vaultB = 1.6; return x; })(), rib);
const lean = TS.house({ rank: 'unit', site: 'wreck', seed: 21, frame: 'lean' });
T.neg('a lean-to with nothing to lean on fails', ok0, TS.edit(lean, { slot: 'backing', part: 'backNone' }), lean);
T.neg('a wreck slab on a panel shack fails (frame)', ok0, TS.edit(basin, { slot: 'roof', part: 'wreckSlab' }), basin);
T.done();
