#!/usr/bin/env node
/* kits/shell/tests/test-modular.js: SHLMOD record engine tests (src/88p-shl-mod-record.js).
   Tests 30,000 records across poor/middle/rich (10,000 per tier), universal anti-flyer roof defenses,
   ~35% scavenged clamshell rib-shields on poor/middle, rich brutalist keeps + fluted clamshell valve vaults,
   no-poor-electric-light rule, cross-kit detailMix donor grafts, and T.neg negatives. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const KMH = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.KMODHOUSE = KMH;
require(path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'));
const SH = require(path.join(__dirname, '..', 'src', '88p-shl-mod-record.js'));

const N = +process.argv[2] || 10000;
const sound = H => SH.validate(H).length === 0;

for (const wealth of ['poor', 'middle', 'rich']) {
  const bad = [], sigs = new Set(), kinds = {}, parts = {};
  let tmax = 0, tsum = 0, clamCount = 0, afCount = 0;
  for (let i = 0; i < N; i++) {
    const H = SH.house({ wealth, seed: (1000003 * i + 67) >>> 0, id: wealth + '-' + i });
    const v = SH.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    sigs.add(SH.signature(H));
    kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
    for (const k in H.slots) parts[H.slots[k]] = (parts[H.slots[k]] || 0) + 1;
    if (SH.PARTS[H.slots['roof.antiflyer']] && SH.PARTS[H.slots['roof.antiflyer']].antiflyer) afCount++;
    if (wealth === 'rich') {
      if (H.slots['F.roof'] !== 'roof_clam_valve') clamCount++;
    } else {
      const cl = H.slots['clam.salvage'];
      if (cl && cl !== 'clam_none' && SH.PARTS[cl] && SH.PARTS[cl].clamshell) clamCount++;
    }
    tmax = Math.max(tmax, H.tris);
    tsum += H.tris;
  }

  T.ok(wealth + ': every house keeps every rule (' + N + ' seeds)', bad.length === 0,
    bad.filter(Boolean).join(' | ') + (bad.length > 5 ? ' ... ' + bad.length : ''));
  T.ok(wealth + ': 100% of houses carry anti-flyer roof defenses', afCount === N, afCount + '/' + N);

  const clamRate = clamCount / N;
  if (wealth === 'poor' || wealth === 'middle') {
    T.ok(wealth + ': scavenged clamshell rib-shields appear on ~35% of houses (31%..39%)',
      clamRate >= 0.31 && clamRate <= 0.39, (clamRate * 100).toFixed(1) + '%');
  } else {
    T.ok('rich: 100% brutalist slab/ziggurat/monitor roofs across bastion_keep, ziggurat_citadel & iron_baron_keep (no clamshell caps)',
      kinds.bastion_keep > 3000 && kinds.ziggurat_citadel > 2500 && kinds.iron_baron_keep > 2500 && clamCount === N,
      JSON.stringify(kinds));
  }

  const expectedKinds = SH.WEALTH[wealth].frame.map(e => e[0]);
  const missingKinds = expectedKinds.filter(k => !kinds[k]);
  T.ok(wealth + ': all frame archetypes appear (' + expectedKinds.join(', ') + ')',
    missingKinds.length === 0, 'missing: ' + missingKinds.join(', '));

  const M = SH.WEALTH[wealth], offered = new Set();
  for (const key of ['gwin', 'uwin', 'door', 'feature', 'roof', 'antiflyer', 'clam', 'awn', 'yard', 'emblem']) {
    for (const e of M[key]) if (e[0] !== 'none') offered.add(e[0]);
  }
  const missingParts = [...offered].filter(p => !parts[p]);
  T.ok(wealth + ': every menu part is exercised', missingParts.length === 0, 'never used: ' + missingParts.join(', '));
  console.log('  ' + wealth + ': ' + sigs.size + ' distinct of ' + N + '; clamshell=' + (clamRate * 100).toFixed(1) +
    '%; frames ' + JSON.stringify(kinds) + '; tris mean ' + Math.round(tsum / N) + ', max ' + tmax + ' (cap ' + SH.CAP[wealth] + ')');
}

/* Determinism, JSON purity & order-free slot editing */
const H0 = SH.house({ wealth: 'middle', seed: 551199, id: 'shl-det' });
T.ok('determinism: identical seed produces byte-identical record',
  JSON.stringify(H0) === JSON.stringify(SH.house({ wealth: 'middle', seed: 551199, id: 'shl-det' })));
T.ok('JSON purity: record survives JSON round-trip whole',
  JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));

const winSlot = Object.keys(H0.slots).find(k => k.indexOf('F.0.') === 0 && SH.PARTS[H0.slots[k]].slot === 'window');
const altWin = H0.slots[winSlot] === 'win_barred' ? 'win_shutter' : 'win_barred';
const H1 = SH.edit(H0, { slot: winSlot, part: altWin });
const diff = Object.keys(Object.assign({}, H0.slots, H1.slots)).filter(k => H0.slots[k] !== H1.slots[k]);
T.ok('order-free edit: changing one slot modifies only that slot', diff.length === 1 && diff[0] === winSlot, diff.join(','));

/* Cross-kit detailMix donor grafting on Shell Enclave policy */
const enclaveMix = { rate: 0.60, donors: { pylon: 0.7, 'iziz-vernacular': 0.3 } };
let graftBad = [], graftCount = 0, poorLight = 0;
for (const wealth of ['poor', 'middle', 'rich']) {
  for (let i = 0; i < 1000; i++) {
    const H = SH.house({ wealth, seed: (9929 * i + 13) >>> 0, detailMix: enclaveMix });
    const v = SH.validate(H);
    if (v.length && graftBad.length < 5) graftBad.push(wealth + '#' + i + ': ' + v.join('; '));
    for (const gk in (H.grafts || {})) {
      graftCount++;
      if (wealth === 'poor' && gk === 'G.fixture_light') poorLight++;
    }
  }
}
T.ok('cross-kit detailMix: 3,000 grafted Shell houses pass all locked/anti-flyer/donor rules',
  graftBad.length === 0 && graftCount > 1200 && poorLight === 0,
  graftBad.join(' | ') + ' (grafts=' + graftCount + ')');

/* Negatives */
const poorH = SH.house({ wealth: 'poor', seed: 303, id: 'neg-shl-poor' });
T.neg('removing anti-flyer roof defense is refused', sound, SH.edit(poorH, { slot: 'roof.antiflyer', part: null }), poorH);

const unbattered = JSON.parse(JSON.stringify(poorH));
unbattered.frame.batterDeg = 4;
T.neg('wall batter below 10 deg is refused', sound, unbattered, poorH);

const pWin = Object.keys(poorH.slots).find(k => k.indexOf('F.0.') === 0 && SH.PARTS[poorH.slots[k]].slot === 'window');
T.neg('poor electric light window (win_lit) is refused', sound, SH.edit(poorH, { slot: pWin, part: 'win_lit' }), poorH);

let zigCitadel = null;
for (let s = 1; s < 2000; s++) {
  const h = SH.house({ wealth: 'rich', seed: s });
  if (h.frame.kind === 'ziggurat_citadel') { zigCitadel = h; break; }
}
T.neg('mismatched roof crown on ziggurat_citadel is refused', sound,
  SH.edit(zigCitadel, { slot: 'F.roof', part: 'roof_slab_deck' }), zigCitadel);

T.neg('grafting locked slot roof.antiflyer is refused', sound,
  SH.edit(H0, { graft: 'roof.antiflyer', part: 'pylon:cantilever_hood' }), H0);

T.neg('self-grafting shell donor part onto SHLMOD is refused', sound,
  SH.edit(H0, { graft: 'G.awning', part: 'shell:blast_visor' }), H0);

T.done();
