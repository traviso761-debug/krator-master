#!/usr/bin/env node
// ktest unit tests for Talovolci modular houses (`TVMOD` on `core/modhouse`).
'use strict';
const path = require('path');
require('../../../core/rand/08-core-rand.js');
require('../../../core/modhouse/10-core-modhouse.js');
const TVMOD = require('../src/53m-tv-mod-record.js');

let pass = 0, fail = 0;
function ok(cond, msg) {
  if (cond) { pass++; console.log('PASS ', msg); }
  else { fail++; console.error('FAIL ', msg); }
}

/* 1. Determinism & wealth tiers */
for (const w of ['poor', 'middle', 'rich']) {
  const a = TVMOD.house({ wealth: w, seed: 4201, id: 'tv-' + w });
  const b = TVMOD.house({ wealth: w, seed: 4201, id: 'tv-' + w });
  ok(JSON.stringify(a) === JSON.stringify(b), 'TVMOD deterministic for wealth=' + w);
  const errs = TVMOD.validate(a);
  ok(errs.length === 0, 'TVMOD validate clean for wealth=' + w + ' (' + errs.join('; ') + ')');
  ok(a.tris <= TVMOD.CAP[w], 'TVMOD triangle budget respected for ' + w + ' (' + a.tris + ' <= ' + TVMOD.CAP[w] + ')');
  ok(a.interior && a.interior.culture === 'talovolci' && a.interior.bodies.length === 1, 'TVMOD generates interior item for ' + w);
}

/* 2. Stratified architectural distribution across 60 seeded houses */
let poorRound = 0, richIzani = 0;
for (let s = 1; s <= 20; s++) {
  const hp = TVMOD.house({ wealth: 'poor', seed: s * 97, id: 'p' + s });
  const hr = TVMOD.house({ wealth: 'rich', seed: s * 97, id: 'r' + s });
  if (hp.frame.shape === 'round') poorRound++;
  if (hr.slots['W0.wall'] === 'wall-izani' || hr.slots['R0.roof'] === 'pantile-izani') richIzani++;
}
ok(poorRound >= 8 && richIzani >= 14, 'Stratification: poor favours Gaulish roundhouses (' + poorRound + '/20), rich favours Gallo-Izani ashlar/pantile (' + richIzani + '/20)');

/* 3. Negative controls on rules (clockwise spiral +1 & Cloud Giant >= 3.0 m doorH) */
{
  const hBad = TVMOD.house({ wealth: 'middle', seed: 777, id: 'neg-spiral' });
  hBad.style.spiralHand = -1;
  ok(TVMOD.validate(hBad).some(e => /clockwise/.test(e)), 'Negative control: rejects mirror (-1) spiralHand on modular house');
  const hDoor = TVMOD.house({ wealth: 'poor', seed: 778, id: 'neg-door' });
  hDoor.frame.doorH = 2.1;
  ok(TVMOD.validate(hDoor).some(e => /doorH/.test(e)), 'Negative control: rejects human-height 2.1 m doorH on Cloud Giant house');
}

/* 4. Slot edit delta preserves unaffected slots */
{
  const h0 = TVMOD.house({ wealth: 'rich', seed: 515, id: 'edit-test' });
  const h1 = TVMOD.edit(h0, { slot: 'R0.roof', part: 'slate-highland' });
  ok(h1.slots['R0.roof'] === 'slate-highland' && h1.slots['F.porch'] === h0.slots['F.porch'], 'TVMOD.edit updates target slot without perturbing sibling slots');
}

console.log('test-tv-modular:', pass, 'passed,', fail, 'failed');
process.exit(fail ? 1 : 0);
