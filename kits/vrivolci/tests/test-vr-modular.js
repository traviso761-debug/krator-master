#!/usr/bin/env node
// ktest unit tests for Free Giants / Vrivolci modular houses (`VRMOD` on `core/modhouse`).
'use strict';
require('../../../core/rand/08-core-rand.js');
require('../../../core/modhouse/10-core-modhouse.js');
const VRMOD = require('../src/53m-vr-mod-record.js');

let pass = 0, fail = 0;
function ok(cond, msg) {
  if (cond) { pass++; console.log('PASS ', msg); }
  else { fail++; console.error('FAIL ', msg); }
}

/* 1. Determinism, validation, budgets, and interior records */
for (const w of ['poor', 'middle', 'rich']) {
  const a = VRMOD.house({ wealth: w, seed: 5201, id: 'vr-' + w });
  const b = VRMOD.house({ wealth: w, seed: 5201, id: 'vr-' + w });
  ok(JSON.stringify(a) === JSON.stringify(b), 'VRMOD deterministic for wealth=' + w);
  const errs = VRMOD.validate(a);
  ok(errs.length === 0, 'VRMOD validate clean for wealth=' + w + ' (' + errs.join('; ') + ')');
  ok(a.tris <= VRMOD.CAP[w], 'VRMOD triangle budget respected for ' + w + ' (' + a.tris + ' <= ' + VRMOD.CAP[w] + ')');
  ok(a.interior && a.interior.culture === 'vrivolci' && a.interior.bodies.length === 1, 'VRMOD generates vrivolci interior item for ' + w);
}

/* 2. Hybrid Dalab/Shumari substrate + Gaulish thatch/slate & dual-scale distribution */
let dalabSubs = 0, ablaqSubs = 0, dualEntries = 0;
for (let s = 1; s <= 24; s++) {
  const hm = VRMOD.house({ wealth: s % 2 ? 'middle' : 'rich', seed: s * 131, id: 'm' + s });
  if (hm.slots['W0.substrate'] === 'sub-dalab') dalabSubs++;
  if (hm.slots['W0.substrate'] === 'sub-ablaq') ablaqSubs++;
  if (hm.slots['F.entry'] === 'entry-dual') dualEntries++;
}
ok(dalabSubs >= 5 && ablaqSubs >= 5 && dualEntries >= 18,
  'Hybrid distribution: Dalab=' + dalabSubs + ', Shumari-ablaq=' + ablaqSubs + ', dual-scale entries=' + dualEntries + '/24');

/* 3. Negative controls: spiralHand, cold God-light rejection, and 4.2 m Free Giant clearance */
{
  const hSp = VRMOD.house({ wealth: 'middle', seed: 801, id: 'neg-sp' });
  hSp.style.spiralHand = -1;
  ok(VRMOD.validate(hSp).some(e => /clockwise/.test(e)), 'Negative control: rejects mirror (-1) spiralHand');

  const hCold = VRMOD.house({ wealth: 'middle', seed: 802, id: 'neg-light' });
  hCold.style.warmLightOnly = false;
  ok(VRMOD.validate(hCold).some(e => /God-light/.test(e)), 'Negative control: rejects cold Dalab God-light');

  const hDoor = VRMOD.house({ wealth: 'rich', seed: 803, id: 'neg-door' });
  hDoor.frame.giantDoorH = 3.0;
  ok(VRMOD.validate(hDoor).some(e => /4\.2/.test(e)), 'Negative control: rejects 3.0 m door on 3.5 m Free Giant house');
}

/* 4. Slot edit delta */
{
  const h0 = VRMOD.house({ wealth: 'middle', seed: 909, id: 'edit-vr' });
  const h1 = VRMOD.edit(h0, { slot: 'R0.roof', part: 'slate-rille' });
  ok(h1.slots['R0.roof'] === 'slate-rille' && h1.slots['W0.substrate'] === h0.slots['W0.substrate'], 'VRMOD.edit updates roof without perturbing substrate');
}

console.log('test-vr-modular:', pass, 'passed,', fail, 'failed');
process.exit(fail ? 1 : 0);
