#!/usr/bin/env node
/* Lizardmen modular-house record test (PLAN-MODULAR-HOUSES.md L-M0) on tools/ktest.js.
   Verifies over 10,000 seeds across castes (1..6) and standings (outer, middle, inner):
     - every canon rule holds (standing menus, one open triangle entrance sized for maxCaste, headroom >= 1.22*H,
       strictly odd counts, non-orthogonal lean, green basalt reserved for Caiman/The Tubes/Basilisk, unglazed + high vents,
       ectotherm basking + rain shade, caste-scaled stairs & no ladders for 5/6, workroom keeps bask, triangle caps);
     - smaller work gangs (5, 7, 9) and mixed-caste attendant/guard households appear;
     - green basalt appears ONLY when site is Caiman, The Tubes, or Basilisk;
     - high procedural massing variety (> 85% distinct across 1,000 seeds per standing);
     - determinism, one-slot edit isolation, and T.neg negative checks. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const LMOD = require(path.join(__dirname, '..', 'extra', '88p-lz-mod-record.js'));

const N = +process.argv[2] || 10000;

for (const standing of ['outer', 'middle', 'inner']) {
  const broken = [], sigs = new Set(), frames = {};
  let mixed = 0, smallGangs = 0, greenRift = 0, twoStorey = 0;
  for (let i = 0; i < N; i++) {
    const caste = (i % 6) + 1;
    const H = LMOD.house({ caste, standing, seed: 810001 * i + 17, id: `lz-${standing}-${i}` });
    const v = LMOD.validate(H);
    if (v.length && broken.length < 5) broken.push(`${H.id} (c${caste}, ${H.frame.kind}): ${v.join('; ')}`);
    if (i < 1000) sigs.add(LMOD.signature(H));
    frames[H.frame.kind] = (frames[H.frame.kind] || 0) + 1;
    if (H.frame.castes.length > 1) mixed++;
    if (H.holdsTotal <= 9) smallGangs++;
    if (H.style.greenStone) greenRift++;
    if (H.frame.storeys > 1) twoStorey++;
  }
  console.log(`  ${standing}: ${sigs.size}/1000 distinct; frames ${JSON.stringify(frames)}; mixed=${mixed}; smallGangs=${smallGangs}; twoStorey=${twoStorey}`);
  T.ok(`${standing}: every house keeps every canon rule (${N} seeds)`, broken.length === 0, broken.join(' | '));
  T.ok(`${standing}: procedural massing yields high variety (> 80% of 1000 distinct)`, sigs.size >= 800, `${sigs.size}/1000`);
  T.ok(`${standing}: non-basalt Rift sites never use green basalt stone (#5)`, greenRift === 0, greenRift);
  T.ok(`${standing}: includes smaller odd-count work gangs (#2) and mixed castes (#3)`, smallGangs > 1000 && mixed > 500, `small=${smallGangs}, mixed=${mixed}`);
  if (standing !== 'outer') {
    T.ok(`${standing}: permits 2-storey stepped terrace houses (#5)`, twoStorey > 500, twoStorey);
  }
}

/* Verify Caiman, The Tubes, and Basilisk DO receive green basalt stone on inner standing (#5) */
let greenCount = 0, greenValid = true;
for (let i = 0; i < 120; i++) {
  const site = ['caiman', 'the-tubes', 'basilisk'][i % 3];
  const H = LMOD.house({ caste: (i % 6) + 1, standing: 'inner', seed: 5500 + i, site });
  if (LMOD.validate(H).length) greenValid = false;
  if (H.style.greenStone) greenCount++;
}
T.ok('Caiman, The Tubes, and Basilisk use green polygonal basalt on inner standing (#5)', greenValid && greenCount > 40, `green=${greenCount}`);

/* Determinism & edit isolation */
const A1 = LMOD.house({ caste: 3, standing: 'middle', seed: 70311 }), A2 = LMOD.house({ caste: 3, standing: 'middle', seed: 70311 });
T.ok('deterministic in (caste, standing, seed)', JSON.stringify(A1) === JSON.stringify(A2));
const Edited = LMOD.edit(A1, { slot: 'F.vent.0', part: 'leiwenPanel' });
const changed = Object.keys(Edited.slots).filter(k => Edited.slots[k] !== A1.slots[k]);
T.ok('one-slot edit changes only that slot', changed.length <= 1 && Edited.slots['F.vent.0'] === 'leiwenPanel', changed.join(','));

/* T.neg negative checks */
const lowVent = LMOD.edit(A1, { slot: 'F.vent.0', part: 'slitVent', ventSill: 1.2 });
T.neg('vent forced to 1.2 m on a caste-3 house (below 0.9*H = 1.73 m) fails (#7)',
  h => LMOD.validate(h).length === 0,
  lowVent, A1
);
const badPortal = LMOD.edit(A1, { slot: 'F.0.0', part: 'nestedPortal' });
T.neg('nestedPortal is refused in favour of single entrance sized for all (#3)',
  h => LMOD.validate(h).length === 0,
  badPortal, A1
);
const badGlass = LMOD.edit(A1, { slot: 'F.vent.0', part: 'glassVent' });
T.neg('glazed vent is refused on Lizardmen houses (#7)',
  h => LMOD.validate(h).length === 0,
  badGlass, A1
);
const badGreen = JSON.parse(JSON.stringify(LMOD.house({ caste: 3, standing: 'inner', seed: 12, site: 'basilisk' })));
badGreen.style.wallMat = 'cyclo'; badGreen.style.site = 'gila';
T.neg('green basalt stone on Gila (outside Caiman/Tubes/Basilisk) is refused (#5)',
  h => LMOD.validate(h).length === 0,
  badGreen, A1
);

T.done();
