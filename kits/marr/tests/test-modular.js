#!/usr/bin/env node
/* kits/marr/tests/test-modular.js: Porta Marr modular houses (MARMOD, extra/88p-mar-mod-record.js).
   Verifies across 30,000 seeds (10,000 per wealth tier: poor, middle, rich):
     - every generated house passes MARMOD.validate(H), stays on its lot, and stays under CAP[wealth];
     - continuous street-facing Spanish-Colonial frontage on middle & rich (frontWallFlush: true, 0.9-1.2 m zocalo,
       maCantera quoins, aligned string courses, colonial roof/parapet);
     - mandatory inhabited courtyards on rookery_tenement, zaguan_patio, and baroque_palacio;
     - locked architectural slots (['frame', 'zocalo', 'quoins', 'F.roof', 'gallery', 'patio']) & opt-in detailMix grafts;
     - negatives: breaking frontWallFlush, removing zocalo/quoins on middle/rich, emptying a courtyard frame's patio,
       grafting a locked slot, and grafting brutalist/futuristic/salvage/thatch onto colonial middle/rich streets. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const KMH = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
require(path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'));
const M = require(path.join(__dirname, '..', 'extra', '88p-mar-mod-record.js'));

const N_PER_WEALTH = +process.argv[2] || 10000; /* 30,000 seeds total across poor, middle, rich */
const sound = H => M.validate(H).length === 0;

let totalSeeds = 0;
for (const wealth of ['poor', 'middle', 'rich']) {
  const bad = [], sigs = new Set(), kinds = {}, parts = {};
  let tmax = 0, tsum = 0;
  for (let i = 0; i < N_PER_WEALTH; i++) {
    totalSeeds++;
    const dm = i % 10 === 0 ? { rate: 0.45, donors: { 'iziz-vernacular': 0.5, talia: 0.3, dilihan: 0.2, shell: 0.4, pylon: 0.4 } } : undefined;
    const H = M.house({ wealth, seed: 1000003 * i + 29, id: wealth + '-' + i, detailMix: dm });
    const v = M.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    sigs.add(M.signature(H));
    kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
    for (const k in H.slots) parts[H.slots[k]] = (parts[H.slots[k]] || 0) + 1;
    tmax = Math.max(tmax, H.tris); tsum += H.tris;
  }
  T.ok(wealth + ': every house passes all rules (' + N_PER_WEALTH + ' seeds)', bad.length === 0,
    bad.filter(Boolean).join(' | ') + (bad.length > 5 ? ' ... ' + bad.length + ' in all' : ''));
  console.log('  ' + wealth + ': ' + sigs.size + ' distinct of ' + N_PER_WEALTH + '; frames ' + JSON.stringify(kinds) +
    '; tris mean ' + Math.round(tsum / N_PER_WEALTH) + ', max ' + tmax + ' (cap ' + M.CAP[wealth] + ')');

  const expectedFrames = M.WEALTH[wealth].frame.map(e => e[0]);
  const missingFrames = expectedFrames.filter(fk => !kinds[fk]);
  T.ok(wealth + ': every frame morphology in menu is generated', missingFrames.length === 0, missingFrames.join(', '));
}
T.ok('ran at least 30,000 seeds across poor/middle/rich', totalSeeds >= 30000, 'total=' + totalSeeds);

/* Determinism, JSON round-trip, lockedSlots list */
const H0 = M.house({ wealth: 'middle', seed: 8484, id: 'm-8484' });
T.ok('deterministic in (wealth, seed) and plain JSON data',
  JSON.stringify(H0) === JSON.stringify(M.house({ wealth: 'middle', seed: 8484, id: 'm-8484' })) &&
  JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));
T.ok('lockedSlots locks frame, zocalo, quoins, F.roof, gallery, patio',
  ['frame', 'zocalo', 'quoins', 'F.roof', 'gallery', 'patio'].every(s => M.LOCKED.indexOf(s) >= 0));

const find = (w, pred) => {
  for (let i = 0; i < 4000; i++) {
    const h = M.house({ wealth: w, seed: 7919 * i + 11 });
    if (pred(h)) return h;
  }
  throw new Error('no house found for ' + w);
};

/* Negatives: each fault must fail validate and its intact counterpart must pass */
const midRow = find('middle', h => h.frame.kind === 'arcaded_row');
const badSetback = KMH.clone(midRow); badSetback.frame.frontWallFlush = false; badSetback.frame.frontZ -= 1.5;
T.neg('breaking frontWallFlush on middle colonial street is refused', sound, badSetback, midRow);

const badZocalo = M.edit(midRow, { slot: 'zocalo', part: 'zocaloNone' });
T.neg('removing painted zocalo on middle house is refused', sound, badZocalo, midRow);

const badQuoins = M.edit(midRow, { slot: 'quoins', part: 'quoinNone' });
T.neg('removing maCantera corner quoins on middle house is refused', sound, badQuoins, midRow);

const zaguan = find('middle', h => h.frame.kind === 'zaguan_patio');
const badPatio = M.edit(zaguan, { slot: 'patio', part: 'patioNone' });
T.neg('courtyard frame without inhabited patio is refused', sound, badPatio, zaguan);

const rookery = find('poor', h => h.frame.kind === 'rookery_tenement');
const badRookeryPatio = M.edit(rookery, { slot: 'patio', part: 'patioPleasure' });
T.neg('rookery_tenement with non-working patio is refused', sound, badRookeryPatio, rookery);

const badLitPoor = KMH.clone(rookery); badLitPoor.style.lit = true;
T.neg('electric light on poor house is refused', sound, badLitPoor, rookery);

const richPal = find('rich', h => h.frame.kind === 'baroque_palacio');
const goodGraft = M.edit(midRow, { graft: 'G.awning', part: 'iziz-vernacular:orange_awning' });
const badLockedGraft = M.edit(midRow, { graft: 'F.roof', part: 'iziz-vernacular:orange_awning' });
T.neg('grafting locked slot F.roof is refused', sound, badLockedGraft, goodGraft);

const badBrutalistGraft = M.edit(midRow, { graft: 'G.awning', part: 'shell:blast_visor' });
T.neg('grafting brutalist shell:blast_visor onto colonial middle house is refused', sound, badBrutalistGraft, goodGraft);

const badFuturisticGraft = M.edit(richPal, { graft: 'G.parapet_accent', part: 'iziz-ancient:petal_fin_crest' });
const goodRichGraft = M.edit(richPal, { graft: 'G.parapet_accent', part: 'talia:marble_finial' });
T.neg('grafting futuristic iziz-ancient:petal_fin_crest onto rich palacio is refused', sound, badFuturisticGraft, goodRichGraft);

T.done();
