#!/usr/bin/env node
/* kits/dilihan/tests/test-modular.js: DILMOD dense-air (1.79 atm) monsoon kiln-brick modular houses test (30,000 seeds).
   Checks:
     - 10,000 seeds x 3 tiers = 30,000 houses keep every DILMOD & KMODHOUSE rule;
     - every canonical Dilihan massing frame per tier is rolled;
     - mandatory passive tropical cooling ('dogtrot', 'jali', 'impluvium', 'monitor_roof', 'malqaf') on 100% of houses;
     - kiln-fired brick bonds & >= 0.40 m laterite plinths on 100% of houses;
     - copper roofs, gilt & electric light strictly restricted to 'rich';
     - T.neg negatives for missing passive cooling, non-brick walls, low/non-laterite plinth, copper/lit on middle,
       grafting locked slots (F.roof, cooling, brick_bond), and brutalist Shell grafts. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const KMH = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.KMODHOUSE = KMH;
require(path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'));
const DIL = require(path.join(__dirname, '..', 'extra', '88p-dil-mod-record.js'));

const N = +process.argv[2] || 10000;
const sound = H => DIL.validate(H).length === 0;

const EXPECTED_FRAMES = {
  poor: ['dogtrot_cottage', 'jali_workyard'],
  middle: ['impluvium_courtyard', 'sleeping_veranda_house', 'windwell_tenement'],
  rich: ['peristyle_impluvium_villa', 'malqaf_factor_manor']
};

for (const wealth of ['poor', 'middle', 'rich']) {
  const bad = [], sigs = new Set(), kinds = {}, cools = {};
  let first = 0;
  for (let i = 0; i < N; i++) {
    const H = DIL.house({ wealth, seed: (1000033 * i + 41) >>> 0, id: wealth + '-' + i });
    const v = DIL.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    sigs.add(DIL.signature(H));
    if (i === Math.min(N, 1000) - 1) first = sigs.size;
    kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
    cools[H.style.cooling] = (cools[H.style.cooling] || 0) + 1;
  }
  T.ok(`${wealth}: all ${N} houses keep every rule`, bad.length === 0, bad.filter(Boolean).join(' | '));
  const missingKinds = EXPECTED_FRAMES[wealth].filter(k => !kinds[k]);
  T.ok(`${wealth}: rolls every Dilihan monsoon massing (${EXPECTED_FRAMES[wealth].join(', ')})`, missingKinds.length === 0, JSON.stringify(kinds));
  const N1 = Math.min(N, 1000);
  T.ok(`${wealth}: variety (${first}/${N1} distinct)`, first > (wealth === 'poor' ? N1 * 0.015 : N1 * 0.08), `${first}/${N1}`);
  T.ok(`${wealth}: 100% carry a canonical passive tropical cooling feature`, Object.keys(cools).every(c => DIL.VALID_COOL.indexOf(c) >= 0), JSON.stringify(cools));
}

/* Determinism, JSON purity & detailMix order-freedom */
const H0 = DIL.house({ wealth: 'middle', seed: 9817, id: 'dil-9817' });
T.ok('deterministic in (wealth, seed)', JSON.stringify(H0) === JSON.stringify(DIL.house({ wealth: 'middle', seed: 9817, id: 'dil-9817' })));
T.ok('plain JSON data round-trip', JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));

const dm = KMH.PRESET_POLICIES.dilihan_city.detailMix;
let orderFree = 0, graftHits = 0, graftValid = 0;
for (let i = 0; i < 600; i++) {
  const w = ['poor', 'middle', 'rich'][i % 3];
  const hp = DIL.house({ wealth: w, seed: i + 900 });
  const hg = DIL.house({ wealth: w, seed: i + 900, detailMix: dm });
  if (JSON.stringify(hp.frame) === JSON.stringify(hg.frame) && JSON.stringify(hp.slots) === JSON.stringify(hg.slots)) orderFree++;
  graftHits += Object.keys(hg.grafts).length;
  if (DIL.validate(hg).length === 0) graftValid++;
}
T.ok('PRESET_POLICIES.dilihan_city detailMix grafts are order-free and valid',
  orderFree === 600 && graftValid === 600 && graftHits > 50,
  `orderFree=${orderFree}, valid=${graftValid}, grafts=${graftHits}`);

/* Negatives: passive-cooling, kiln-brick/laterite, tier locks & locked-slot guardrails */
const HP = DIL.house({ wealth: 'poor', seed: 11 });
const HM = DIL.house({ wealth: 'middle', seed: 17 });
const HR = DIL.house({ wealth: 'rich', seed: 23 });

T.neg('house with passive cooling disabled (cooling: none) is refused', sound,
  DIL.edit(HM, { style: 'cooling', value: 'none' }), HM);
const strippedCool = DIL.edit(DIL.edit(HP, { slot: 'cool.0', part: null }), { slot: 'F.roof', part: 'roof_tile_hip' });
const noCoolAll = Object.assign({}, strippedCool, { slots: Object.assign({}, strippedCool.slots) });
for (const k of Object.keys(noCoolAll.slots)) {
  if (noCoolAll.slots[k] === 'win_brick_jali') noCoolAll.slots[k] = 'win_louver_hood';
}
T.neg('house with all passive-cooling slots removed is refused', sound, noCoolAll, HP);
T.neg('non-kiln-brick wall bond (whitewash) is refused', sound,
  DIL.edit(HM, { style: 'brick_bond', value: 'whitewash' }), HM);
T.neg('non-laterite plinth is refused', sound,
  DIL.edit(HP, { style: 'plinth', value: 'timber' }), HP);
T.neg('verdigris copper monitor roof on middle tier is refused', sound,
  DIL.edit(HM, { slot: 'F.roof', part: 'roof_copper_monitor' }), HM);
T.neg('electric light on poor tier is refused', sound,
  DIL.edit(HP, { style: 'lit', value: true }), HP);
T.neg('grafting locked slot cooling is refused', sound,
  DIL.edit(HR, { graft: 'cooling', part: 'iziz-vernacular:orange_awning' }), HR);
T.neg('grafting locked slot F.roof is refused', sound,
  DIL.edit(HR, { graft: 'F.roof', part: 'iziz-vernacular:orange_awning' }), HR);
T.neg('grafting brutalist Shell blast-visor onto Dilihan is refused', sound,
  DIL.edit(HR, { graft: 'G.awning', part: 'shell:blast_visor' }),
  DIL.edit(HR, { graft: 'G.awning', part: 'iziz-vernacular:orange_awning' }));

T.done();
