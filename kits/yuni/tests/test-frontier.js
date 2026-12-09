#!/usr/bin/env node
/* kits/yuni/tests/test-frontier.js: the frontier homesteads' records (src/59f-yu-frontier-record.js; PLAN-FRONTIER.md F0).
     node kits/yuni/tests/test-frontier.js [N] */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const Y = require(path.join(__dirname, '..', 'src', '59f-yu-frontier-record.js'));
const N = +process.argv[2] || 10000;

const sound = H => Y.validate(H).length === 0;
const usedParts = {}, occs = {}, sites = {}, frames = {};
for (const wealth of ['poor', 'middle', 'rich', 'civic']) {
  const bad = [], sigs = new Set();
  let tmax = 0, tsum = 0, first = 0;
  for (let i = 0; i < N; i++) {
    const H = Y.house({ wealth, seed: 1000003 * i + 19, id: wealth + '-' + i });
    const v = Y.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    sigs.add(Y.signature(H)); if (i === Math.min(N, 1000) - 1) first = sigs.size;
    frames[H.frame.kind] = (frames[H.frame.kind] || 0) + 1;
    occs[H.frame.building || H.frame.occupant] = (occs[H.frame.building || H.frame.occupant] || 0) + 1;
    sites[H.frame.site] = (sites[H.frame.site] || 0) + 1;
    for (const k in H.slots) usedParts[H.slots[k]] = (usedParts[H.slots[k]] || 0) + 1;
    tmax = Math.max(tmax, H.tris); tsum += H.tris;
  }
  T.ok(wealth + ': every house keeps every rule (' + N + ' seeds)', bad.length === 0, bad.filter(Boolean).join(' | '));
  console.log('  ' + wealth + ': ' + sigs.size + ' distinct of ' + N + '; tris mean ' + Math.round(tsum / N) + ', max ' + tmax + ' (cap ' + Y.CAP[wealth] + ')');
  const N1 = Math.min(N, 1000);
  T.ok(wealth + ': high variety (distinct > 65% of first ' + N1 + ' seeds)', first > N1 * .65, first + ' of ' + N1);
}
console.log('  frames ' + JSON.stringify(frames) + '\n  occupants ' + JSON.stringify(occs) + '\n  sites ' + JSON.stringify(sites));
const never = Object.keys(Y.PARTS).filter(p => !usedParts[p]);
T.ok('every part in the catalogue is used by some house', never.length === 0, 'never used: ' + never.join(', '));
T.ok('every frame kind is drawn', ['longhouse', 'compound', 'dugout', 'corbel', 'claim', 'towerhouse', 'civic'].every(k => frames[k] > 0), JSON.stringify(frames));
T.ok('every occupant and civic building is drawn', Y.OCC.concat(Y.CIVIC).every(k => occs[k] > 0), JSON.stringify(occs));

/* options: occupant, site and civic building are honoured and change the interior key */
for (const occupant of Y.OCC) for (const site of ['basalt', 'loess', 'tuff']) {
  const H = Y.house({ wealth: 'poor', seed: 77, occupant, site });
  T.ok('poor ' + occupant + ' on ' + site + ' keeps the rules', sound(H), Y.validate(H).slice(0, 2).join('; '));
}
const kA = Y.house({ wealth: 'middle', seed: 4411, occupant: 'farmer', site: 'loess' }).interior.key;
const kB = Y.house({ wealth: 'middle', seed: 4411, occupant: 'roper', site: 'loess' }).interior.key;
T.ok('the interior key takes the occupant', kA !== kB, kA + ' / ' + kB);
const ab = Y.house({ wealth: 'poor', seed: 4411, abandoned: true });
T.ok('an abandoned house is failing', ab.style.wear === 'failing' && sound(ab));

const H0 = Y.house({ wealth: 'middle', seed: 4411, id: 'yf-4411' });
T.ok('deterministic in (wealth, seed)', JSON.stringify(H0) === JSON.stringify(Y.house({ wealth: 'middle', seed: 4411, id: 'yf-4411' })));
T.ok('record is plain data (JSON round-trip)', JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));
T.ok('openings() lists a door a block', Y.openings(H0).filter(o => o.door).length >= H0.frame.blocks.length);
const wk = Object.keys(H0.slots).find(k => /\.[SNEW]\.0\.\d+$/.test(k) && Y.PARTS[H0.slots[k]].slot === 'window');
const E = Y.edit(H0, { slot: wk, part: H0.slots[wk] === 'shuttered' ? 'gut' : 'shuttered' });
const diff = Object.keys(Object.assign({}, H0.slots, E.slots)).filter(k => H0.slots[k] !== E.slots[k]);
T.ok('one-slot edit changes only that slot', diff.length === 1 && diff[0] === wk);

/* negatives: each fault refused, the same house without it kept */
const find = (w, pred, o) => { for (let i = 0; i < 20000; i++) { const h = Y.house(Object.assign({ wealth: w, seed: 7919 * i + 5 }, o || {})); if (pred(h)) return h; } throw new Error('no house for negative'); };
const basalt = find('poor', h => h.frame.kind === 'longhouse' && h.slots['c0.roof'] === 'sod');
T.neg('sod on a felt wall is refused', sound, Y.edit(Y.edit(basalt, { slot: 'c0.wall', part: 'felt' }), { slot: 'c0.roof', part: 'sod' }), basalt);
const wide = find('middle', h => h.frame.kind === 'longhouse' && h.frame.cells[0].wall === 'rubble' && Y.spanOf(h.frame.cells[0]) > 3.5);
const stretched = JSON.parse(JSON.stringify(wide)); stretched.frame.cells[0].z0 -= 1.2; stretched.frame.cells[0].z0 = Math.round(stretched.frame.cells[0].z0 * 100) / 100;
T.neg('a 4.8 m span is refused', sound, stretched, wide);
T.neg('a Gaudi wavy parapet on a farmhouse is refused', sound, Y.edit(basalt, { slot: 'dress.9', part: 'wavy' }), basalt);
const poorWin = Object.keys(basalt.slots).find(k => /\.[SNEW]\.0\.\d+$/.test(k) && Y.PARTS[basalt.slots[k]].slot === 'window');
T.neg('glass in a poor house is refused', sound, Y.edit(basalt, { slot: poorWin, part: 'glazed' }), basalt);
const twoBlocks = find('poor', h => h.frame.blocks.length >= 2 && Object.values(h.slots).indexOf('salvageDoor') < 0);
const dks = Object.keys(twoBlocks.slots).filter(k => Y.PARTS[twoBlocks.slots[k]].slot === 'door' && twoBlocks.slots[k] !== 'hurdle');
T.neg('two salvage doors on one house are refused', sound, Y.edit(Y.edit(twoBlocks, { slot: dks[0], part: 'salvageDoor' }), { slot: dks[1], part: 'salvageDoor' }), twoBlocks);
const outlaw = find('middle', h => h.frame.occupant === 'outlaw' && Object.keys(h.slots).some(k => /\.S\.0\.\d+$/.test(k) && h.slots[k] === 'slit'));
const ls = Object.keys(outlaw.slots).find(k => /\.S\.0\.\d+$/.test(k) && outlaw.slots[k] === 'slit');
T.neg('an outlaw house with a low street window is refused', sound, Y.edit(outlaw, { slot: ls, part: 'shuttered' }), outlaw);
const farmer = find('poor', h => h.frame.occupant === 'farmer');
const gk = Object.keys(farmer.slots).find(k => farmer.slots[k] === 'granary');
T.neg('a farm without a granary is refused', sound, Y.edit(farmer, { slot: gk, part: null }), farmer);
const flat = find('poor', h => h.frame.cells.some(c => h.slots[c.id + '.roof'] === 'mud' && h.slots[c.id + '.top.1'] === 'ladder'));
const fc = flat.frame.cells.find(c => flat.slots[c.id + '.roof'] === 'mud' && flat.slots[c.id + '.top.1'] === 'ladder');
T.neg('a used flat roof without its ladder is refused', sound, Y.edit(flat, { slot: fc.id + '.top.1', part: null }), flat);
const dung = Object.keys(basalt.slots).find(k => basalt.slots[k] === 'dungStack');
T.neg('a house without fuel is refused', sound, Y.edit(basalt, { slot: dung, part: null }), basalt);
T.done();
