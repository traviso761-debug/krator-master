#!/usr/bin/env node
/* kits/tungang/tests/test-fg-modular.js: Fellgang modular houses' records (opt/51m-fg-mod-record.js; F-M0).
     node kits/tungang/tests/test-fg-modular.js [N] */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const FG = require(path.join(__dirname, '..', 'opt', '51m-fg-mod-record.js'));
const N = +process.argv[2] || 10000;
const STANDINGS = ['small', 'common', 'welloff', 'hero'];

const sound = H => FG.validate(H).length === 0;
for (const standing of STANDINGS) {
  const bad = [], sigs = new Set(), kinds = {}, places = {};
  let tmax = 0, tsum = 0, first = 0;
  const plList = standing === 'hero' ? ['wildcat'] : FG.PLACES;
  for (let i = 0; i < N; i++) {
    const place = plList[i % plList.length];
    const fall = i % 2 === 0 ? -1 : 1;
    const H = FG.house({ wealth: standing, seed: 1000003 * i + 23, id: standing + '-' + i, place, fall });
    const v = FG.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    sigs.add(FG.signature(H)); if (i === Math.min(N, 1000) - 1) first = sigs.size;
    kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
    places[H.frame.place] = (places[H.frame.place] || 0) + 1;
    tmax = Math.max(tmax, H.tris); tsum += H.tris;
  }
  T.ok(standing + ': every house keeps every rule (' + N + ' seeds, all places)', bad.length === 0, bad.filter(Boolean).join(' | '));
  console.log('  ' + standing + ': ' + sigs.size + ' distinct of ' + N + '; frames ' + JSON.stringify(kinds) + '; tris mean ' + Math.round(tsum / N) + ', max ' + tmax + ' (cap ' + FG.CAP[standing] + ')');
  const N1 = Math.min(N, 1000);
  if (standing !== 'hero') T.ok(standing + ': high variety (distinct > 55% of first ' + N1 + ' seeds)', first > N1 * .55, first + ' of ' + N1);
}

/* canon checks: copper roofs in coppersmiths, upper storeys in welloff Blakhed, scrap-heavy chimes, hero ivory/skull */
let hasCopper = false, hasUpper = false, hasTrade = false, hasHero = false;
for (let i = 0; i < 200; i++) {
  if (FG.house({ wealth: 'common', seed: i + 1, place: 'coppersmiths' }).slots['R0.roof'] === 'copper') hasCopper = true;
  if (FG.house({ wealth: 'welloff', seed: i + 1, place: 'blakhed' }).frame.upper) hasUpper = true;
  if (FG.house({ wealth: 'common', seed: i + 1, place: 'blakhed' }).frame.trade) hasTrade = true;
  const hh = FG.house({ wealth: 'hero', seed: i + 1, place: 'wildcat' });
  if (hh.slots['P.parapet'] === 'paraSkull' && hh.slots['P.tdoor'] === 'tdoorIvory') hasHero = true;
}
T.ok('coppersmiths roof in copper', hasCopper);
T.ok('welloff Blakhed houses can have a full upper storey', hasUpper);
T.ok('Blakhed houses can have a trade end with hearth behind', hasTrade);
T.ok('Wildcat hero pueblo carries skull parapet crest and mammoth ivory T-door', hasHero);

/* Raider pueblo arc: Wildcat, Skalphorn & Kraghoul across line, L, U & rect shapes + Kraghoul basalt/bone/giantGate */
let pShapes = new Set(), hasBasalt = false, hasBoneViga = false, hasGiant = false;
for (let i = 0; i < 300; i++) {
  const town = FG.PUEBLO_TOWNS[i % FG.PUEBLO_TOWNS.length];
  const st = STANDINGS[i % STANDINGS.length];
  const hp = FG.house({ wealth: st, seed: 8117 * i + 5, place: town, town });
  if (FG.validate(hp).length) throw new Error('raider pueblo invalid: ' + FG.validate(hp).join(','));
  pShapes.add(hp.frame.pShape);
  if (hp.slots['P.facing'] === 'faceBasalt') hasBasalt = true;
  if (hp.slots['P.viga'] === 'vigaBone') hasBoneViga = true;
  if (hp.frame.giantGate) hasGiant = true;
}
T.ok('Raider pueblos span line, L, U, and rect shapes across Wildcat, Skalphorn & Kraghoul',
  ['line', 'L', 'U', 'rect'].every(s => pShapes.has(s)), [...pShapes].join(','));
T.ok('Kraghoul & Skalphorn roll basalt facing, mammoth-bone vigas, and Dalab Giant portals',
  hasBasalt && hasBoneViga && hasGiant, `basalt=${hasBasalt}, bone=${hasBoneViga}, giant=${hasGiant}`);

const H0 = FG.house({ wealth: 'common', seed: 412, place: 'blakhed', fall: -1, id: 'bk:h:0412' });
T.ok('deterministic in (wealth, seed, place, fall)', JSON.stringify(H0) === JSON.stringify(FG.house({ wealth: 'common', seed: 412, place: 'blakhed', fall: -1, id: 'bk:h:0412' })));
T.ok('record is plain data (JSON round-trip)', JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));
const E = FG.edit(H0, { slot: 'G.W', part: H0.slots['G.W'] === 'drystone' ? 'plateFaced' : 'drystone' });
const diff = Object.keys(Object.assign({}, H0.slots, E.slots)).filter(k => H0.slots[k] !== E.slots[k]);
T.ok('one-slot edit changes only that slot', diff.length === 1 && diff[0] === 'G.W');

/* negatives */
const find = (w, opts, pred) => { for (let i = 0; i < 5000; i++) { const h = FG.house(Object.assign({ wealth: w, seed: 7919 * i + 7 }, opts)); if (pred(h)) return h; } throw new Error('no house for negative'); };
const hut = find('small', { place: 'fowlers' }, h => h.frame.kind === 'hut');
T.neg('porch on a small hut is refused', sound, FG.edit(hut, { slot: 'F.front', part: 'porch' }), hut);
const lng = find('common', { place: 'drovers', fall: -1 }, h => h.frame.kind === 'long');
const badByre = JSON.parse(JSON.stringify(lng)); badByre.frame.byre = 'E';
T.neg('byre placed up-slope is refused', sound, badByre, lng);
const vil = find('common', { place: 'fowlers' }, h => h.frame.kind === 'house');
T.neg('raider skull crest on a village house is refused', sound, FG.edit(vil, { slot: 'R0.top', part: 'skull' }), vil);
T.neg('copper roof outside coppersmiths is refused', sound, FG.edit(vil, { slot: 'R0.roof', part: 'copper' }), vil);
T.done();
