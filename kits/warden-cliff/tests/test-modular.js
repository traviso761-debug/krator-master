#!/usr/bin/env node
/* Warden cliff-pueblo modular record test (PLAN-MODULAR-HOUSES.md) on tools/ktest.js.
   Checks 10,000 seeds per standing (30,000 cliff-pueblos across ledge, alcove, civic & world-riser mode):
     - every house keeps every rule;
     - glazed saffron-ochre tile (eaveTileG), 8-sided platform (foreOctagon), and chaitya shrine (dressChaitya)
       strictly restricted to civic tier (kiln-fuel realism);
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
const WD = require(path.join(__dirname, '..', 'extra', '88p-wd-mod-record.js'));

const N = +process.argv[2] || 10000;
const sound = H => WD.validate(H).length === 0;

for (const standing of WD.STANDINGS) {
  const bad = [], sigs = new Set(), eaves = {};
  let first = 0;
  for (let i = 0; i < N; i++) {
    const cliffDrawn = i % 5 !== 0;
    const H = WD.house({ standing, seed: 1000039 * i + 19, cliffDrawn, id: standing + '-' + i });
    const v = WD.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.join('; '));
    else if (v.length) bad.push(null);
    sigs.add(WD.signature(H));
    if (i === Math.min(N, 1000) - 1) first = sigs.size;
    eaves[H.slots['R.eave']] = (eaves[H.slots['R.eave']] || 0) + 1;
  }
  T.ok(`${standing}: all ${N} cliff-pueblos keep every rule`, bad.length === 0, bad.filter(Boolean).join(' | '));
  const N1 = Math.min(N, 1000);
  T.ok(`${standing}: variety (${first}/${N1} distinct)`, first > (standing === 'ledge' ? N1 * 0.03 : N1 * 0.15), `${first}/${N1}`);
  if (standing !== 'civic') {
    T.ok(`${standing}: zero glazed-ochre tile roofs (cedar shingles / overhang only)`, !eaves.eaveTileG, JSON.stringify(eaves));
  } else {
    T.ok('civic: rolls glazed-ochre tile roofs', eaves.eaveTileG > N * 0.5, JSON.stringify(eaves));
  }
}

const H0 = WD.house({ standing: 'alcove', seed: 612, id: 'wd:test:612' });
T.ok('deterministic in (standing, seed)', JSON.stringify(H0) === JSON.stringify(WD.house({ standing: 'alcove', seed: 612, id: 'wd:test:612' })));
T.ok('JSON round-trip clean', JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));

/* Negatives */
T.neg('glazed-ochre tile roof on a ledge dwelling is refused',
  sound,
  WD.edit(WD.house({ standing: 'ledge', seed: 13 }), { slot: 'R.eave', part: 'eaveTileG' }),
  WD.house({ standing: 'ledge', seed: 13 })
);
T.neg('8-sided civic platform on an everyday alcove dwelling is refused',
  sound,
  WD.edit(H0, { slot: 'F.fore', part: 'foreOctagon' }),
  H0
);

T.done();
