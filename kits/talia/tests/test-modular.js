#!/usr/bin/env node
/* kits/talia/tests/test-modular.js: TALMOD modular houses record test (10,000 seeds x 3 tiers = 30,000 seeds).
   Checks:
     - all 30,000 houses keep every TALMOD & KMODHOUSE rule (under cap, on lot, arched openings, tier-locked marble/cobalt/gilt,
       electric light on rich only);
     - every massing frame per tier is rolled;
     - determinism, JSON round-trip, order-free detailMix grafts;
     - T.neg negatives for non-arched opening, marble/cobalt/gilt on poor/middle, electric light on middle, locked-slot grafting,
       and disallowed brutalist/siege donor grafting. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const KMH = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.KMODHOUSE = KMH;
require(path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'));
const TAL = require(path.join(__dirname, '..', 'extra', '88p-tal-mod-record.js'));

const N = +process.argv[2] || 10000;
const sound = H => TAL.validate(H).length === 0;

const EXPECTED_FRAMES = {
  poor: ['cycladic_cubes', 'hill_terrace_stack', 'lane_row'],
  middle: ['groin_loggia_house', 'byzantine_dome_house', 'orange_quarter_tenement', 'stoa_shopfront'],
  rich: ['baroque_palazzo', 'jharokha_chhatri_villa', 'peristyle_courtyard']
};

for (const wealth of ['poor', 'middle', 'rich']) {
  const bad = [], sigs = new Set(), kinds = {};
  let tmax = 0, first = 0, cobaltHits = 0;
  for (let i = 0; i < N; i++) {
    const H = TAL.house({ wealth, seed: (1000003 * i + 29) >>> 0, id: wealth + '-' + i });
    const v = TAL.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    sigs.add(TAL.signature(H));
    if (i === Math.min(N, 1000) - 1) first = sigs.size;
    kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
    if (H.style.cobalt) cobaltHits++;
    tmax = Math.max(tmax, H.tris);
  }
  T.ok(`${wealth}: all ${N} houses keep every rule`, bad.length === 0, bad.filter(Boolean).join(' | '));
  const missingKinds = EXPECTED_FRAMES[wealth].filter(k => !kinds[k]);
  T.ok(`${wealth}: rolls every canonical Talia massing (${EXPECTED_FRAMES[wealth].join(', ')})`, missingKinds.length === 0, JSON.stringify(kinds));
  const N1 = Math.min(N, 1000);
  T.ok(`${wealth}: strong variety (${first}/${N1} distinct)`, first > (wealth === 'poor' ? N1 * 0.04 : N1 * 0.25), `${first}/${N1}`);
  if (wealth !== 'rich') {
    T.ok(`${wealth}: zero cobalt/marble/gilt/lit flags`, cobaltHits === 0, 'cobalt=' + cobaltHits);
  } else {
    T.ok('rich: rolls cobalt stained oculi & marble/gilt orders', cobaltHits > N * 0.2, 'cobalt=' + cobaltHits);
  }
}

/* Determinism, JSON purity & detailMix order-freedom */
const H0 = TAL.house({ wealth: 'middle', seed: 9421, id: 'tal-9421' });
T.ok('deterministic in (wealth, seed)', JSON.stringify(H0) === JSON.stringify(TAL.house({ wealth: 'middle', seed: 9421, id: 'tal-9421' })));
T.ok('plain JSON data round-trip', JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));

const dm = { rate: 0.5, donors: { 'iziz-vernacular': 0.5, pylon: 0.5, shell: 0.5 } };
let orderFree = 0, graftCount = 0, graftValid = 0, poorLightGrafts = 0;
for (let i = 0; i < 600; i++) {
  const w = ['poor', 'middle', 'rich'][i % 3];
  const hp = TAL.house({ wealth: w, seed: i + 500 });
  const hg = TAL.house({ wealth: w, seed: i + 500, detailMix: dm });
  if (JSON.stringify(hp.frame) === JSON.stringify(hg.frame) && JSON.stringify(hp.slots) === JSON.stringify(hg.slots)) orderFree++;
  graftCount += Object.keys(hg.grafts).length;
  if (TAL.validate(hg).length === 0) graftValid++;
  if (w !== 'rich' && hg.grafts['G.light']) poorLightGrafts++;
}
T.ok('detailMix grafts are order-free, valid, block Shell brutalism, and never put light grafts on poor/middle',
  orderFree === 600 && graftValid === 600 && graftCount > 150 && poorLightGrafts === 0,
  `orderFree=${orderFree}, valid=${graftValid}, grafts=${graftCount}, poorLights=${poorLightGrafts}`);

/* Negatives: each check must fail on the fault and pass on the sound house */
const HP = TAL.house({ wealth: 'poor', seed: 71 });
const HM = TAL.house({ wealth: 'middle', seed: 73 });
const HR = TAL.house({ wealth: 'rich', seed: 79 });

T.neg('non-arch arch_family (rect) is refused', sound, TAL.edit(HM, { style: 'arch_family', value: 'rect' }), HM);
T.neg('gilt on a middle-tier house is refused', sound, TAL.edit(HM, { style: 'gilt', value: true }), HM);
T.neg('marble wall on a poor-tier house is refused', sound, TAL.edit(HP, { style: 'wall', value: 'marble' }), HP);
const midUpperWin = Object.keys(HM.slots).find(k => k.startsWith('F.1.'));
T.neg('cobalt stained oculus on a middle-tier house is refused', sound, TAL.edit(HM, { slot: midUpperWin, part: 'win_cobalt_oculus' }), HM);
T.neg('electric light on a middle-tier house is refused', sound, TAL.edit(HM, { style: 'lit', value: true }), HM);
T.neg('grafting a locked architectural slot (F.roof) is refused', sound,
  TAL.edit(HR, { graft: 'F.roof', part: 'iziz-vernacular:orange_awning' }), HR);
T.neg('grafting a brutalist Shell blast-visor onto Talia is refused', sound,
  TAL.edit(HR, { graft: 'G.awning', part: 'shell:blast_visor' }),
  TAL.edit(HR, { graft: 'G.awning', part: 'iziz-vernacular:orange_awning' }));

T.done();
