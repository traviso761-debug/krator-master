#!/usr/bin/env node
/* settlements/voth/catalog/tests/test-voth-modular.js
   Node verification suite for VMOD (Imperial Voth) and VSMOD (Scrap Voth) on tools/ktest.js:
     - 30,000 records on VMOD (10,000 per wealth) + 30,000 records on VSMOD (10,000 per wealth);
     - determinism, one-slot edit isolation, and order-free draws under detailMix;
     - Hard Voth rules (roof_life + walkRec on flat roofs, hipRoof vs pyrRoof, rich-only porphyry/gold);
     - Scrap Voth rules (Dunmer body + homologous scrap, upper panels only over stone/basalt base);
     - opt-in detailMix grafts (Chichani & Scrap Voth on VMOD; Voth & Iziz-vernacular on VSMOD);
     - [G data] purity check on both record files;
     - T.neg fault/fix negative pairs. */
'use strict';
const fs = require('fs');
const path = require('path');
const T = require('../../../../tools/ktest.js')(__filename);

const ROOT = path.join(__dirname, '..', '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const KMH = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.KMODHOUSE = KMH;
require(path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'));

const VMOD = require(path.join(__dirname, '..', 'mod', 'voth-mod-record.js'));
const VSMOD = require(path.join(__dirname, '..', 'mod', 'voth-scrap-mod-record.js'));

const PER_TIER = 10000; /* 3 tiers x 10,000 = 30,000 records per engine (60,000 total) */
const TIERS = ['poor', 'middle', 'rich'];

/* 1. [G data] purity check on both record files */
for (const rel of ['mod/voth-mod-record.js', 'mod/voth-scrap-mod-record.js']) {
  const src = fs.readFileSync(path.join(__dirname, '..', rel), 'utf8');
  const noBrowser = !/\b(THREE|document\.|window\.|requestAnimationFrame|localStorage)\b/.test(src);
  const hasTag = src.indexOf('[G data]') >= 0;
  const noCRLF = src.indexOf('\r\n') < 0;
  T.ok(rel + ': pure [G data] record (no THREE/DOM, LF endings)', noBrowser && hasTag && noCRLF);
}

/* 2. 30,000 records on VMOD */
const vmodFrames = Object.create(null);
let vmodTotal = 0, vmodBroken = 0, vmodFlatChecked = 0;
for (const wealth of TIERS) {
  const sigs = new Set();
  const badSample = [];
  for (let i = 0; i < PER_TIER; i++) {
    const H = VMOD.house({ wealth, seed: (730001 * i + 17) >>> 0, id: 'v-' + wealth + '-' + i });
    vmodTotal++;
    vmodFrames[H.frame.kind] = (vmodFrames[H.frame.kind] || 0) + 1;
    if (H.frame.flatRoof) vmodFlatChecked++;
    const errs = VMOD.validate(H);
    if (errs.length) {
      vmodBroken++;
      if (badSample.length < 3) badSample.push(H.id + ': ' + errs.join('; '));
    }
    if (i < 1000) sigs.add(VMOD.signature(H) + '@' + H.need.w + 'x' + H.need.d);
  }
  T.ok('VMOD ' + wealth + ': 10,000 houses pass all rules', badSample.length === 0, badSample.join(' | '));
  T.ok('VMOD ' + wealth + ': high procedural massing & slot variety', sigs.size >= 450, sigs.size + '/1000');
}
const wantVmodKinds = [
  'shore_pile_shack', 'mudbrick_lean_to', 'tenement_stack',
  'hlaalu_stepped_block', 'velothi_tower_house', 'canal_bridge_house', 'canton_courtyard',
  'mournhold_domed_manor', 'hlaalu_pagoda_tower', 'velothi_palazzo'
];
T.ok('VMOD ran 30,000 records covering all 10 Imperial Voth frame kinds',
  vmodTotal === 30000 && vmodBroken === 0 && vmodFlatChecked > 12000 && wantVmodKinds.every(k => vmodFrames[k] > 1500),
  JSON.stringify(vmodFrames));

/* 3. 30,000 records on VSMOD */
const vsmodFrames = Object.create(null);
let vsmodTotal = 0, vsmodBroken = 0;
for (const wealth of TIERS) {
  const sigs = new Set();
  const badSample = [];
  for (let i = 0; i < PER_TIER; i++) {
    const H = VSMOD.house({ wealth, seed: (910003 * i + 29) >>> 0, id: 'vs-' + wealth + '-' + i });
    vsmodTotal++;
    vsmodFrames[H.frame.kind] = (vsmodFrames[H.frame.kind] || 0) + 1;
    const errs = VSMOD.validate(H);
    if (errs.length) {
      vsmodBroken++;
      if (badSample.length < 3) badSample.push(H.id + ': ' + errs.join('; '));
    }
    if (i < 1000) sigs.add(VSMOD.signature(H) + '@' + H.need.w + 'x' + H.need.d);
  }
  T.ok('VSMOD ' + wealth + ': 10,000 houses pass all Scrap Voth rules', badSample.length === 0, badSample.join(' | '));
  T.ok('VSMOD ' + wealth + ': high procedural massing & salvage variety', sigs.size >= 400, sigs.size + '/1000');
}
const wantVsmodKinds = [
  'tank_hovel_cluster', 'carapace_shack', 'container_cell_row',
  'tank_dome_velothi', 'hull_roof_hlaalu', 'girder_pile_canal',
  'redoran_carapace_manor', 'girder_buttress_palazzo'
];
T.ok('VSMOD ran 30,000 records covering all 8 Scrap Voth frame kinds',
  vsmodTotal === 30000 && vsmodBroken === 0 && wantVsmodKinds.every(k => vsmodFrames[k] > 2000),
  JSON.stringify(vsmodFrames));

/* 4. Determinism & one-slot edit isolation */
const vA = VMOD.house({ wealth: 'middle', seed: 8842 }), vB = VMOD.house({ wealth: 'middle', seed: 8842 });
T.ok('VMOD is deterministic in (wealth, seed)', JSON.stringify(vA) === JSON.stringify(vB));
const vEd = VMOD.edit(vA, { slot: 'F.win.0', part: 'velothi_pointed_slit' });
const vDiff = Object.keys(vEd.slots).filter(k => vEd.slots[k] !== vA.slots[k]);
T.ok('VMOD edit mutates only the named slot', vDiff.length <= 1 && vEd.slots['F.win.0'] === 'velothi_pointed_slit' && VMOD.validate(vEd).length === 0);

const sA = VSMOD.house({ wealth: 'middle', seed: 7731 }), sB = VSMOD.house({ wealth: 'middle', seed: 7731 });
T.ok('VSMOD is deterministic in (wealth, seed)', JSON.stringify(sA) === JSON.stringify(sB));
const sEd = VSMOD.edit(sA, { slot: 'F.win.0', part: 'shuttered_panel_win' });
const sDiff = Object.keys(sEd.slots).filter(k => sEd.slots[k] !== sA.slots[k]);
T.ok('VSMOD edit mutates only the named slot', sDiff.length <= 1 && sEd.slots['F.win.0'] === 'shuttered_panel_win' && VSMOD.validate(sEd).length === 0);

/* 5. Order-free draws & opt-in detailMix grafts (Chichani on VMOD, Hook Sun Canton on VSMOD) */
const polAncestry = KMH.PRESET_POLICIES.voth_ancestry_quarter;
const dmVmod = { rate: 0.55, donors: { chichani: 0.75, 'voth-scrap': 0.25 } };
let vOrderPreserved = 0, vGraftCount = 0, vGraftErrs = 0;
const vDonorsSeen = new Set();
for (let i = 0; i < 1000; i++) {
  const w = TIERS[i % 3];
  const pure = VMOD.house({ wealth: w, seed: i + 500 });
  const mixed = VMOD.house({ wealth: w, seed: i + 500, detailMix: dmVmod });
  if (JSON.stringify(pure.frame) === JSON.stringify(mixed.frame) &&
      JSON.stringify(pure.style) === JSON.stringify(mixed.style) &&
      JSON.stringify(pure.slots) === JSON.stringify(mixed.slots) &&
      Object.keys(pure.grafts).length === 0) {
    vOrderPreserved++;
  }
  for (const g of Object.values(mixed.grafts)) { vGraftCount++; vDonorsSeen.add(g.split(':')[0]); }
  vGraftErrs += VMOD.validate(mixed).length;
}
T.ok('VMOD detailMix is strictly order-free (never moves frame, style, or native slots) & validates cleanly',
  polAncestry.foundingKit === 'voth' && vOrderPreserved === 1000 && vGraftErrs === 0 && vGraftCount > 800 &&
  vDonorsSeen.has('chichani') && vDonorsSeen.has('voth-scrap'),
  'order=' + vOrderPreserved + ' grafts=' + vGraftCount);

const polHook = KMH.PRESET_POLICIES.hook_sun_canton;
let sOrderPreserved = 0, sGraftCount = 0, sGraftErrs = 0;
const sDonorsSeen = new Set();
for (let i = 0; i < 1000; i++) {
  const w = TIERS[i % 3];
  const pure = VSMOD.house({ wealth: w, seed: i + 1500 });
  const mixed = VSMOD.house({ wealth: w, seed: i + 1500, detailMix: { rate: 0.55, donors: polHook.detailMix.donors } });
  if (JSON.stringify(pure.frame) === JSON.stringify(mixed.frame) &&
      JSON.stringify(pure.style) === JSON.stringify(mixed.style) &&
      JSON.stringify(pure.slots) === JSON.stringify(mixed.slots) &&
      Object.keys(pure.grafts).length === 0) {
    sOrderPreserved++;
  }
  for (const g of Object.values(mixed.grafts)) { sGraftCount++; sDonorsSeen.add(g.split(':')[0]); }
  sGraftErrs += VSMOD.validate(mixed).length;
}
T.ok('VSMOD Hook Sun Canton detailMix is order-free & grafts voth + iziz-vernacular cleanly',
  polHook.foundingKit === 'voth-scrap' && sOrderPreserved === 1000 && sGraftErrs === 0 && sGraftCount > 800 &&
  sDonorsSeen.has('voth') && sDonorsSeen.has('iziz-vernacular'),
  'order=' + sOrderPreserved + ' grafts=' + sGraftCount);

/* 6. T.neg fault/fix negative checks */
let flatSample = null;
for (let s = 1; s < 500; s++) {
  const h = VMOD.house({ wealth: 'middle', seed: s });
  if (h.frame.flatRoof) { flatSample = h; break; }
}
const badNoRoofLife = VMOD.edit(flatSample, { slot: 'roof_life', part: 'pitched_none' });
T.neg('VMOD: flat-roofed house without roof_life is caught by validate',
  h => VMOD.validate(h).length === 0,
  badNoRoofLife, flatSample);

const badPyrOnRect = JSON.parse(JSON.stringify(flatSample));
badPyrOnRect.frame.roofShapes.push({ shape: 'pyrRoof', w: 8.4, d: 5.6 });
T.neg('VMOD: pyrRoof on a non-square plan is caught by validate',
  h => VMOD.validate(h).length === 0,
  badPyrOnRect, flatSample);

const badPoorPorph = VMOD.edit(VMOD.house({ wealth: 'poor', seed: 11 }), { style: 'porphyry', value: true });
T.neg('VMOD: porphyry trim on a poor house is caught by validate',
  h => VMOD.validate(h).length === 0,
  badPoorPorph, VMOD.house({ wealth: 'poor', seed: 11 }));

const goodVmodGraft = VMOD.edit(flatSample, { graft: 'G.door_trim', part: 'chichani:keyhole_fret_collar' });
const badLockedVmod = VMOD.edit(flatSample, { graft: 'F.roof', part: 'chichani:keyhole_fret_collar' });
T.neg('VMOD: grafting onto locked architectural slot F.roof is refused',
  h => VMOD.validate(h).length === 0,
  badLockedVmod, goodVmodGraft);

const badDisallowedDonor = VMOD.edit(flatSample, { graft: 'G.door_trim', part: 'marr:cantera_stoop' });
T.neg('VMOD: grafting a disallowed foreign donor (marr) is refused',
  h => VMOD.validate(h).length === 0,
  badDisallowedDonor, goodVmodGraft);

const goodScrapMid = VSMOD.house({ wealth: 'middle', seed: 25 });
const badGroundPanels = VSMOD.edit(goodScrapMid, { style: 'groundPanels', value: true });
T.neg('VSMOD: bare Ancient panel courses on ground-storey masonry are refused',
  h => VSMOD.validate(h).length === 0,
  badGroundPanels, goodScrapMid);

const badMidGold = VSMOD.edit(goodScrapMid, { style: 'goldTrim', value: true });
T.neg('VSMOD: civic gold trim on a middle Scrap Voth house is refused',
  h => VSMOD.validate(h).length === 0,
  badMidGold, goodScrapMid);

const goodScrapGraft = VSMOD.edit(goodScrapMid, { graft: 'G.awning', part: 'iziz-vernacular:orange_awning' });
const badScrapLocked = VSMOD.edit(goodScrapMid, { graft: 'homologous_scrap', part: 'iziz-vernacular:orange_awning' });
T.neg('VSMOD: grafting onto locked homologous_scrap slot is refused',
  h => VSMOD.validate(h).length === 0,
  badScrapLocked, goodScrapGraft);

T.done();
