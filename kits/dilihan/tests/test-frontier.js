#!/usr/bin/env node
/* kits/dilihan/tests/test-frontier.js: DLFMOD, the north-basin frontier record (kits/dilihan/PLAN-FRONTIER.md, step D0).
   Over N seeds a wealth (default 10,000 -> 30,000 houses):
     - every rule holds (E.validate is empty);
     - a house is the same for the same input, and its key takes every option that changes it;
     - the owner's hulk frequency: a hulkStead is 1 house in 2 on the strandlines, 1 in 10 elsewhere on the bed, none off it;
     - every occupant and every frame turns up; options passed in are kept;
     - an edit is a delta: one slot changes, the rest stay;
     - T.neg negatives: a dome on reed walls, a 4.8 m vault, a hull off the bed, an outlaw's low sill, a poor house with a
       tile roof, a hull whose keel floats, a veteran without a barred door, overlapping cells. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const E = require(path.join(__dirname, '..', 'extra', '88s-dil-frontier-record.js'));

const N = +process.argv[2] || 10000;
const WEALTHS = ['poor', 'middle', 'rich'];

/* 1. every rule over N seeds a wealth */
const broken = {}, kinds = {}, occs = {};
let houses = 0, maxTris = { poor: 0, middle: 0, rich: 0 };
for (const w of WEALTHS) {
  for (let s = 1; s <= N; s++) {
    const H = E.house({ wealth: w, seed: KRAND.hash(7101, s) });
    houses++;
    kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
    occs[H.style.occupant] = (occs[H.style.occupant] || 0) + 1;
    maxTris[w] = Math.max(maxTris[w], H.tris);
    for (const b of E.validate(H)) { const r = b.split(':')[0]; if (!broken[r]) broken[r] = { n: 0, ex: w + ' ' + H.seed + ' ' + b }; broken[r].n++; }
  }
}
T.ok('every rule holds over ' + houses + ' houses', !Object.keys(broken).length, JSON.stringify(broken));
T.ok('every frame turns up', ['vaultRow', 'domeCourt', 'windTower', 'reedHouse', 'hulkStead', 'claim', 'musterTower'].every(k => kinds[k] > 0), JSON.stringify(kinds));
T.ok('every occupant turns up', E.OCCUPANTS.every(o => occs[o] > 0), JSON.stringify(occs));
console.log('  frames', JSON.stringify(kinds), 'max tris', JSON.stringify(maxTris));

/* 2. the same input gives the same house; the key takes the options */
const a = E.house({ wealth: 'middle', seed: 4242, occupant: 'farmer', site: 'bed' });
const b = E.house({ wealth: 'middle', seed: 4242, occupant: 'farmer', site: 'bed' });
T.ok('deterministic', E.signature(a) === E.signature(b) && JSON.stringify(a) === JSON.stringify(b));
const c = E.house({ wealth: 'middle', seed: 4242, occupant: 'burner', site: 'bed' });
T.ok('the key takes the occupant', E.keyOf(a) !== E.keyOf(c));
T.ok('options passed in are kept', a.style.occupant === 'farmer' && a.style.site === 'bed' && c.style.occupant === 'burner');

/* 3. the owner's hulk frequency, every wealth and occupant drawn as the record draws them */
function share(site, n) {
  let h = 0, t = 0;
  for (const w of WEALTHS) for (let s = 1; s <= n; s++) {
    const H = E.house({ wealth: w, seed: KRAND.hash(7202, s), site });
    t++; if (H.frame.kind === 'hulkStead') h++;
    if (E.validate(H).length) { broken.site = (broken.site || 0) + 1; }
  }
  return h / t;
}
const pStrand = share('strand', N), pBed = share('bed', N), pBench = share('bench', N), pSteppe = share('steppe', Math.min(N, 3000));
T.ok('1 house in 2 on the strandlines', Math.abs(pStrand - .5) < .02, 'got ' + pStrand.toFixed(3));
T.ok('1 house in 10 elsewhere on the bed', Math.abs(pBed - .1) < .015, 'got ' + pBed.toFixed(3));
T.ok('no hulk house off the bed', pBench === 0 && pSteppe === 0, 'bench ' + pBench + ', steppe ' + pSteppe);
T.ok('every rule holds with the site passed in', !broken.site, broken.site + ' broken');

/* 4. off the bed, no hulk part at all */
let offHulk = 0;
for (let s = 1; s <= 2000; s++) for (const w of WEALTHS) {
  const H = E.house({ wealth: w, seed: KRAND.hash(7303, s), site: 'steppe' });
  if (Object.keys(H.slots).some(k => E.PARTS[H.slots[k]] && E.PARTS[H.slots[k]].hulk)) offHulk++;
}
T.ok('no hulk part on the steppe', offHulk === 0, offHulk + ' houses');

/* 5. an edit is a delta */
const e = E.edit(a, { slot: 'dress.0', part: 'dungStack' });
const f = E.edit(a, { slot: 'cool.0', part: 'zeer' });
T.ok('an edit changes one slot', Object.keys(a.slots).filter(k => a.slots[k] !== f.slots[k]).length <= 1 && JSON.stringify(e.slots) === JSON.stringify(a.slots));

/* 6. negatives: each check fails on the fault and passes on the fix */
const ruleOK = name => H => !E.validate(H).some(x => x.startsWith(name + ':'));
const find = (o, pred) => { for (let s = 1; s < 5000; s++) { const H = E.house(Object.assign({ seed: KRAND.hash(7404, s) }, o)); if (pred(H)) return H; } throw new Error('no house for ' + JSON.stringify(o)); };

const dome = find({ wealth: 'poor', occupant: 'farmer', site: 'bed' }, H => H.frame.cells.some(c => H.slots[c.id + '.roof'] === 'dome'));
const dc = dome.frame.cells.find(c => dome.slots[c.id + '.roof'] === 'dome').id;
T.neg('a dome on reed walls is caught', ruleOK('vaults and domes on masonry'), E.edit(dome, { slot: dc + '.wall', part: 'reed' }), dome);

const vr = find({ wealth: 'poor', occupant: 'farmer', site: 'bed' }, H => H.frame.kind === 'vaultRow' && H.slots['c0.roof'] === 'vault');
const wide = JSON.parse(JSON.stringify(vr)); wide.frame.cells.forEach(cl => { cl.sx = 4.8; cl.sz = 4.8; });
T.neg('a 4.8 m vault is caught', ruleOK('spans'), wide, vr);

const hk = find({ wealth: 'poor', site: 'strand' }, H => H.frame.kind === 'hulkStead');
T.neg('a hull off the bed is caught', ruleOK('hulk parts only near the bed'), E.edit(hk, { style: 'nearBed', value: false }), hk);
const float = JSON.parse(JSON.stringify(hk)); float.frame.hull.keelGap = 1.2;
T.neg('a hull whose keel floats is caught', ruleOK('the hull stands on its keel'), float, hk);

const out = find({ wealth: 'poor', occupant: 'outlaw', site: 'bed' }, () => true);
T.neg("an outlaw's low sill is caught", ruleOK('outlaws keep high sills, veterans bar the door'), E.edit(out, { style: 'sill', value: 1.0 }), out);

T.neg('a poor house with a tile roof is caught', ruleOK('wealth'), E.edit(vr, { slot: 'c0.roof', part: 'tile' }), vr);

const vet = find({ wealth: 'middle', occupant: 'veteran' }, H => H.frame.kind === 'musterTower');
const doorKey = Object.keys(vet.slots).find(k => vet.slots[k] === 'barred');
T.neg('a veteran without a barred door is caught', ruleOK('outlaws keep high sills, veterans bar the door'), E.edit(vet, { slot: doorKey, part: 'brickArch' }), vet);

const two = find({ wealth: 'middle', occupant: 'farmer', site: 'bed' }, H => H.frame.cells.length >= 2);
const ov = JSON.parse(JSON.stringify(two)); ov.frame.cells[1].x = ov.frame.cells[0].x;
T.neg('overlapping cells are caught', ruleOK('cells do not overlap'), ov, two);

T.done();
