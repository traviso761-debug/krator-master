#!/usr/bin/env node
/* kits/iziz-vernacular/tests/test-modular.js: IZMOD record engine tests (extra/88p-iz-mod-record.js).
   Tests 30,000 records across poor/middle/rich (10,000 per tier), determinism, JSON purity, order-free slot edits,
   no-poor-electric-light rule, hyperjungle rain overhang rule, cross-kit detailMix donor grafts, and negatives. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const KMH = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.KMODHOUSE = KMH;
require(path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'));
const IZ = require(path.join(__dirname, '..', 'extra', '88p-iz-mod-record.js'));

const N = +process.argv[2] || 10000;
const sound = H => IZ.validate(H).length === 0;

for (const wealth of ['poor', 'middle', 'rich']) {
  const bad = [], sigs = new Set(), kinds = {}, parts = {};
  let tmax = 0, tsum = 0, first = 0;
  for (let i = 0; i < N; i++) {
    const H = IZ.house({ wealth, seed: (1000003 * i + 29) >>> 0, id: wealth + '-' + i });
    const v = IZ.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    sigs.add(IZ.signature(H));
    if (i === Math.min(N, 500) - 1) first = sigs.size;
    kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
    for (const k in H.slots) parts[H.slots[k]] = (parts[H.slots[k]] || 0) + 1;
    tmax = Math.max(tmax, H.tris);
    tsum += H.tris;
  }
  T.ok(wealth + ': every house keeps every rule (' + N + ' seeds)', bad.length === 0,
    bad.filter(Boolean).join(' | ') + (bad.length > 5 ? ' ... ' + bad.length : ''));
  console.log('  ' + wealth + ': ' + sigs.size + ' distinct of ' + N + '; frames ' + JSON.stringify(kinds) +
    '; tris mean ' + Math.round(tsum / N) + ', max ' + tmax + ' (cap ' + IZ.CAP[wealth] + ')');

  /* every frame kind in the tier's menu appears */
  const expectedKinds = IZ.WEALTH[wealth].frame.map(e => e[0]);
  const missingKinds = expectedKinds.filter(k => !kinds[k]);
  T.ok(wealth + ': all frame archetypes appear (' + expectedKinds.join(', ') + ')',
    missingKinds.length === 0, 'missing: ' + missingKinds.join(', '));

  /* every part offered in the tier's menus appears */
  const M = IZ.WEALTH[wealth], offered = new Set();
  for (const key of ['gwin', 'uwin', 'door', 'feature', 'roof', 'cornice', 'awn', 'yard', 'emblem']) {
    for (const e of M[key]) if (e[0] !== 'none') offered.add(e[0]);
  }
  const missingParts = [...offered].filter(p => !parts[p]);
  T.ok(wealth + ': every menu part is exercised', missingParts.length === 0, 'never used: ' + missingParts.join(', '));
  T.ok(wealth + ': rich procedural diversity on first 500 seeds', first >= 30, first + ' distinct');
}

/* Determinism, JSON purity & order-free slot editing */
const H0 = IZ.house({ wealth: 'middle', seed: 918273, id: 'det-mid' });
T.ok('determinism: identical seed produces byte-identical record',
  JSON.stringify(H0) === JSON.stringify(IZ.house({ wealth: 'middle', seed: 918273, id: 'det-mid' })));
T.ok('JSON purity: record survives JSON round-trip whole',
  JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));

const winSlot = Object.keys(H0.slots).find(k => k.indexOf('F.0.') === 0 && IZ.PARTS[H0.slots[k]].slot === 'window');
const nextWin = H0.slots[winSlot] === 'win_shutter' ? 'win_glass' : 'win_shutter';
const H1 = IZ.edit(H0, { slot: winSlot, part: nextWin });
const diff = Object.keys(Object.assign({}, H0.slots, H1.slots)).filter(k => H0.slots[k] !== H1.slots[k]);
T.ok('order-free edit: changing one slot modifies only that slot', diff.length === 1 && diff[0] === winSlot, diff.join(','));
T.ok('edit immutability: original record stays untouched', H0.slots[winSlot] !== H1.slots[winSlot]);

/* Cross-kit detailMix donor grafting across 3,000 houses */
const dmix = { rate: 0.65, donors: { pylon: 0.4, talia: 0.3, shell: 0.3 } };
let graftBad = [], graftCount = 0, poorLightGrafts = 0;
const donorsSeen = new Set();
for (const wealth of ['poor', 'middle', 'rich']) {
  for (let i = 0; i < 1000; i++) {
    const H = IZ.house({ wealth, seed: (7717 * i + 53) >>> 0, detailMix: dmix });
    const v = IZ.validate(H);
    if (v.length && graftBad.length < 5) graftBad.push(wealth + '#' + i + ': ' + v.join('; '));
    for (const gk in (H.grafts || {})) {
      graftCount++;
      donorsSeen.add(H.grafts[gk].split(':')[0]);
      if (wealth === 'poor' && gk === 'G.fixture_light') poorLightGrafts++;
    }
  }
}
T.ok('cross-kit detailMix: 3,000 grafted houses pass all locked/donor/light rules',
  graftBad.length === 0 && graftCount > 1500 && poorLightGrafts === 0,
  graftBad.join(' | ') + ' (grafts=' + graftCount + ', poorLight=' + poorLightGrafts + ')');
T.ok('cross-kit detailMix: pylon, talia, and shell donors all participate',
  donorsSeen.has('pylon') && donorsSeen.has('talia') && donorsSeen.has('shell'),
  [...donorsSeen].join(','));

/* Negatives */
const poorH = IZ.house({ wealth: 'poor', seed: 404, id: 'neg-poor' });
const pWin = Object.keys(poorH.slots).find(k => k.indexOf('F.0.') === 0 && IZ.PARTS[poorH.slots[k]].slot === 'window');
T.neg('poor electric light window (win_lit) is refused', sound, IZ.edit(poorH, { slot: pWin, part: 'win_lit' }), poorH);

const shallowPoor = JSON.parse(JSON.stringify(poorH));
shallowPoor.frame.overhang = 0.35;
T.neg('poor overhang below 0.8 m is refused', sound, shallowPoor, poorH);

let midBayH = null;
for (let s = 1; s < 2000; s++) {
  const h = IZ.house({ wealth: 'middle', seed: s });
  if (h.frame.kind === 'townhouse') { midBayH = h; break; }
}
const mGroundWin = Object.keys(midBayH.slots).find(k => k.indexOf('F.0.') === 0 && IZ.PARTS[midBayH.slots[k]].slot === 'window');
T.neg('upper-only gallery_bay on ground storey is refused', sound, IZ.edit(midBayH, { slot: mGroundWin, part: 'gallery_bay' }), midBayH);

const bIdx = +mGroundWin.split('.')[2];
const withUpperBay = IZ.edit(midBayH, { slot: 'F.1.' + bIdx, part: 'gallery_bay' });
const awnUnderBay = IZ.edit(withUpperBay, { slot: 'F.awn.' + bIdx, part: 'awn_striped' });
T.neg('awning under projecting gallery_bay is refused', sound, awnUnderBay, IZ.edit(awnUnderBay, { slot: 'F.awn.' + bIdx, part: null }));

T.neg('grafting locked slot F.roof is refused', sound, IZ.edit(midBayH, { graft: 'F.roof', part: 'pylon:cantilever_hood' }), midBayH);
T.neg('self-grafting iziz-vernacular donor part onto IZMOD is refused', sound,
  IZ.edit(midBayH, { graft: 'G.awning', part: 'iziz-vernacular:orange_awning' }), midBayH);

T.done();
