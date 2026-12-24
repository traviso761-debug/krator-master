#!/usr/bin/env node
/* The Lake Reavers' houses (LRMOD, 88p-hl-lr-mod-record.js): kits/highlands/PLAN-LAKE-REAVERS.md step L0, on tools/ktest.js.
   Every rule holds over 10,000 seeds a frame and over every stage; records are deterministic; each negative (a naust's
   kin, the hall at the waterline, the void opening: the plan's three) fails on its fault and passes on its fix. The naust
   and the other fixed pieces are tested in test-hl-lake-pirates-pieces.js; the oar-hall at the waterline is the cove's
   rule (core/camp/test-camp-pirate-cove.js). */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.resolve(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.HLFR_MOD = require(path.join(ROOT, 'kits', 'highlands', 'extra', '88p-hl-fr-mod-record.js'));
const L = require(path.join(ROOT, 'kits', 'highlands', 'extra', '88p-hl-lr-mod-record.js'));
const HM = global.HLFR_MOD;

const N = 10000;
for (const frame of Object.keys(L.FRAMES)) {
  let bad = 0, first = '', maxT = 0;
  const sigs = new Set();
  for (let i = 0; i < N; i++) {
    const X = L.house({ frame, seed: 60000 + i, stage: L.STAGES[i % L.STAGES.length] });
    const e = L.validate(X);
    if (e.length) { bad++; if (!first) first = 'seed ' + (60000 + i) + ': ' + e.join('; '); }
    if (i < 500) sigs.add(L.signature(X));
    if (X.tris > maxT) maxT = X.tris;
  }
  T.ok(frame + ': every rule holds over 10,000 seeds', bad === 0, bad ? bad + ' bad, ' + first : 'max tris ' + maxT);
  T.ok(frame + ': the seeds give many houses (500 seeds, over 100 signatures)', sigs.size > 100, sigs.size + ' signatures');
}
const a = JSON.stringify(L.house({ frame: 'oarhall', seed: 9 })); L.house({ frame: 'bothy', seed: 10 });
T.ok('the same seed gives the same house, whatever was drawn before', JSON.stringify(L.house({ frame: 'oarhall', seed: 9 })) === a);
T.ok('the oar-hall is always the Oar-King\'s, with six to eleven seasons', [1, 2, 3, 4, 5].every(s => { const X = L.house({ frame: 'oarhall', seed: s, rank: 'rower' }); return X.rank === 'oarking' && X.seasons >= 6 && X.seasons <= 11; }));

/* the negatives: each a fault and its fix */
const X = L.house({ frame: 'sodahouse', seed: 5 });
const door = HM.openings(X.base).find(o => o.kind === 'door');
const slotOf = id => Object.keys(X.base.slots).find(k => k === id);
const voided = Object.assign({}, X, { base: Object.assign({}, X.base, { slots: Object.assign({}, X.base.slots, { [slotOf(door.id)]: 'd_felt' }) }) });
T.neg('a felt-curtain doorway is caught as a void opening', x => L.RULES['no void openings: real doors and shuttered or paned windows'](x).length === 0, voided, X);
const bare = Object.assign({}, X, { lr: Object.assign({}, X.lr, { slots: Object.assign({}, X.lr.slots, { ['sheath.' + door.id]: undefined }) }) });
T.neg('a door with no bronze is caught', x => L.RULES['bronze on every door'](x).length === 0, bare, X);
const O = L.house({ frame: 'oarhall', seed: 5 });
const noRoof = Object.assign({}, O, { lr: Object.assign({}, O.lr, { slots: Object.assign({}, O.lr.slots, { roof: undefined }) }) });
T.neg('an oar-hall without its upturned hull is caught', x => L.RULES['the hull roof on the oar-hall, the deck on the stub tower, nowhere else'](x).length === 0, noRoof, O);
T.neg('an Oar-King in a bothy is caught', x => L.RULES['the rank fits the frame'](x).length === 0, Object.assign({}, X, { frame: 'bothy', rank: 'oarking' }), Object.assign({}, X, { frame: 'bothy', rank: 'rower' }));
T.neg('ward-disc strings that do not count the seasons are caught', x => L.RULES['a ward-disc string for every two seasons, a notch for each'](x).length === 0,
  Object.assign({}, O, { seasons: O.seasons + 3 }), O);
T.neg('a stub tower on a frame with no tower is caught', x => L.RULES['the frame is its kind'](x).length === 0,
  Object.assign({}, X, { frame: 'stubtower' }), L.house({ frame: 'stubtower', seed: 5 }));
T.done();
