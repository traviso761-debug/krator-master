#!/usr/bin/env node
/* Kimr modular pueblo record test (PLAN-MODULAR-HOUSES.md) on tools/ktest.js.
   Checks 10,000 seeds per standing (30,000 houses across lesser, haws, greidhaws & plinth-free mode):
     - every house keeps every rule;
     - Aurochs skull crest (aurochsCrest) strictly on greidhaws; lesser & haws roll deed-takings;
     - both raised chaos-rock plinth and plinth-free mesa-bench modes validate cleanly;
     - T.neg negatives. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
require(path.join(ROOT, 'core', 'space', '20-core-space.js'));
global.KSPACE = globalThis.KSPACE;
for (const f of ['10-pueblo-plan.js', '20-pueblo-access.js', '30-pueblo-court.js', '40-pueblo-rooms.js']) {
  require(path.join(ROOT, 'core', 'pueblo', f));
}
global.KPUEBLO = globalThis.KPUEBLO;
const KM = require(path.join(__dirname, '..', 'extra', '88p-km-mod-record.js'));

const N = +process.argv[2] || 10000;
const sound = H => KM.validate(H).length === 0;

for (const standing of KM.STANDINGS) {
  const bad = [], sigs = new Set(), kinds = {}, crests = {};
  let first = 0;
  for (let i = 0; i < N; i++) {
    const plinth = i % 5 !== 0;
    const H = KM.house({ standing, seed: 1000033 * i + 17, plinth, id: standing + '-' + i });
    const v = KM.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.join('; '));
    else if (v.length) bad.push(null);
    sigs.add(KM.signature(H));
    if (i === Math.min(N, 1000) - 1) first = sigs.size;
    kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
    crests[H.slots['C.crest']] = (crests[H.slots['C.crest']] || 0) + 1;
  }
  T.ok(`${standing}: all ${N} houses keep every rule (plinth & mesa-bench)`, bad.length === 0, bad.filter(Boolean).join(' | '));
  const N1 = Math.min(N, 1000);
  T.ok(`${standing}: variety (${first}/${N1} distinct signatures)`, first > (standing === 'greidhaws' ? N1 * 0.12 : N1 * 0.20), `${first}/${N1}`);
  if (standing !== 'greidhaws') {
    T.ok(`${standing}: zero Aurochs crests (deed-takings only)`, !crests.aurochsCrest, JSON.stringify(crests));
  } else {
    T.ok('greidhaws: carries Hawrog Aurochs skull crest', crests.aurochsCrest === N, JSON.stringify(crests));
  }
}

const H0 = KM.house({ standing: 'haws', seed: 517, plinth: true, id: 'km:test:517' });
T.ok('deterministic in (standing, seed, plinth)', JSON.stringify(H0) === JSON.stringify(KM.house({ standing: 'haws', seed: 517, plinth: true, id: 'km:test:517' })));
T.ok('JSON round-trip clean', JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));
const E1 = KM.edit(H0, { slot: 'R.parapet', part: H0.slots['R.parapet'] === 'paraRibs' ? 'paraTerrace' : 'paraRibs' });
const diff = Object.keys(Object.assign({}, H0.slots, E1.slots)).filter(k => H0.slots[k] !== E1.slots[k]);
T.ok('single-slot edit changes only that slot', diff.length === 1 && diff[0] === 'R.parapet');

/* Negatives */
T.neg('Aurochs crest on a lesser knob house is refused',
  sound,
  KM.edit(KM.house({ standing: 'lesser', seed: 11 }), { slot: 'C.crest', part: 'aurochsCrest' }),
  KM.house({ standing: 'lesser', seed: 11 })
);
T.neg('kaolin hero wash on a clan haws is refused',
  sound,
  KM.edit(H0, { slot: 'W.body', part: 'wallKaolin' }),
  H0
);
const benchH = KM.house({ standing: 'haws', seed: 29, plinth: false });
T.neg('ground outworks on a plinth-free mesa-bench block are refused',
  sound,
  KM.edit(benchH, { slot: 'S.outwork', part: 'outFull' }),
  benchH
);

T.done();
