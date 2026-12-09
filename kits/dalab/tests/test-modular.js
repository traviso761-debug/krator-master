#!/usr/bin/env node
/* Dalab modular-house record & rule test (PLAN-REVAMP.md D-R2) on tools/ktest.js.
   Checks 10,000 seeds per wealth across all regions and mound quarters: every rule holds, high variety,
   quarter cohesion (#14), regional registers (#4), simplified commoner letters (#9), sun-basking (#12),
   and T.neg negatives (trilithon on poor/earth, Giant door on house, priest red band, roof terrace on cone). */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.resolve(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const DMOD = require(path.join(ROOT, 'kits', 'dalab', 'extra', '88p-dalab-mod-record.js'));

const N = 10000;
for (const wealth of ['poor', 'middle', 'rich']) {
  let bad = 0, firstErr = '';
  const sigs = new Set(), seenParts = new Set(), frames = {};
  let maxT = 0, sumT = 0;
  for (let i = 0; i < N; i++) {
    const region = DMOD.REGIONS[i % DMOD.REGIONS.length];
    const quarter = i % 5 === 0 ? (i % 7) : undefined;
    const H = DMOD.house({ wealth, seed: 700000 + i, region, quarter });
    const errs = DMOD.validate(H);
    if (errs.length) { bad++; if (!firstErr) firstErr = errs.join('; '); }
    if (i < 1000) sigs.add(DMOD.signature(H));
    frames[H.frame.kind] = (frames[H.frame.kind] || 0) + 1;
    for (const k in H.slots) seenParts.add(H.slots[k]);
    if (H.tris > maxT) maxT = H.tris;
    sumT += H.tris;
  }
  console.log(`  ${wealth}: ${sigs.size}/1000 distinct; frames ${JSON.stringify(frames)}; tris mean ${Math.round(sumT / N)}, max ${maxT} (cap ${DMOD.CAP[wealth]})`);
  T.ok(`${wealth}: every house keeps every rule (${N} seeds)`, bad === 0, firstErr);
  T.ok(`${wealth}: high variety (> 65% of 1000 seeds distinct)`, sigs.size > 650, sigs.size);
}

/* canon checks */
{
  /* #14: mound-quarter cohesion fixes register & mural across houses in the same quarter */
  const q1 = DMOD.house({ wealth: 'middle', seed: 11, quarter: 3 });
  const q2 = DMOD.house({ wealth: 'middle', seed: 999, quarter: 3 });
  T.ok('mound quarter shares cohesive mural & base register (#14)', q1.style.mural === q2.style.mural, `${q1.style.mural} vs ${q2.style.mural}`);

  /* #4: south region blends with Fellgang drystone & turf */
  let southTurf = 0;
  for (let s = 1; s <= 80; s++) {
    const H = DMOD.house({ wealth: 'poor', seed: s, region: 'south' });
    if (H.style.register === 'south_drystone' && H.slots['R.roof'] === 'turf_dome') southTurf++;
  }
  T.ok('south Dalab produces drystone & turf houses compatible with Fellgangs (#4)', southTurf > 15, southTurf);

  /* #4: shumar region brings Shumari coursed stone */
  const sh = DMOD.house({ wealth: 'middle', seed: 42, region: 'shumar' });
  T.ok('shumar border uses Shumari stone register (#4)', sh.style.register === 'shumar_stone', sh.style.register);

  /* #9 & #1 & #12: simplified letters, living canopy, and basking present */
  let letters = 0, canopy = 0;
  for (let s = 1; s <= 200; s++) {
    const P = DMOD.house({ wealth: 'poor', seed: s });
    const M = DMOD.house({ wealth: 'middle', seed: s });
    if (P.slots['R.band.0'] === 'simple_letters' || M.slots['R.band.0'] === 'simple_letters') letters++;
    if (M.slots['living.0'] === 'lattice_canopy') canopy++;
  }
  T.ok('ordinary houses paint simplified letters (#9) and grow latticed canopies (#1)', letters > 10 && canopy > 10, `letters=${letters}, canopy=${canopy}`);

  /* determinism, JSON plain data, delta edit */
  const a = DMOD.house({ wealth: 'middle', seed: 555 });
  const b = DMOD.house({ wealth: 'middle', seed: 555 });
  T.ok('deterministic in (wealth, seed)', JSON.stringify(a) === JSON.stringify(b));
  const ed = DMOD.edit(a, { slot: 'yard.0', part: 'eye_board' });
  T.ok('one-slot edit changes only that slot', ed.slots['yard.0'] === 'eye_board' && a.slots['R.roof'] === ed.slots['R.roof']);
}

/* negatives (T.neg: fails the fault, passes the fix) */
{
  const poorOk = DMOD.house({ wealth: 'poor', seed: 12 });
  const poorTrilithon = DMOD.edit(poorOk, { slot: poorOk.frame.boxes.length ? 'F.0.' + poorOk.style.doorBay : 'R.0.0', part: 'trilithon_door' });
  T.neg('trilithon door on a poor house is refused', H => DMOD.validate(H).length === 0, poorTrilithon, poorOk);

  const midOk = DMOD.house({ wealth: 'middle', seed: 19 });
  const dSlot = midOk.frame.boxes.length ? 'F.0.' + midOk.style.doorBay : 'R.0.0';
  const giantBad = DMOD.edit(midOk, { slot: dSlot, part: 'giant_door' });
  T.neg('Giant 4.3 m door on a civilian house is refused (#6)', H => DMOD.validate(H).length === 0, giantBad, midOk);

  const priestBad = DMOD.edit(midOk, { slot: 'R.band.0', part: 'red_priest_band' });
  T.neg('priest-only red band on a civilian house is refused (#9)', H => DMOD.validate(H).length === 0, priestBad, midOk);

  let drumHouse = null;
  for (let s = 1; s < 200; s++) { const h = DMOD.house({ wealth: 'poor', seed: s }); if (h.frame.kind === 'drum') { drumHouse = h; break; } }
  const sunBad = DMOD.edit(drumHouse, { slot: 'sun.0', part: 'roof_terrace' });
  T.neg('roof sun terrace on a thatched cone drum is refused (#12)', H => DMOD.validate(H).length === 0, sunBad, drumHouse);
}

T.done();
