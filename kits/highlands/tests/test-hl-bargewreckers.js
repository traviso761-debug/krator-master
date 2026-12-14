#!/usr/bin/env node
/* The Bargewreckers' houses (BWMOD, 88p-hl-bw-mod-record.js): kits/highlands/PLAN-BARGEWRECKERS.md step D0, on tools/ktest.js.
   Every rule holds over 10,000 seeds a wealth and over every stage; a masked house's signature is its faces (two houses
   that hide different things look alike); records are deterministic; each negative fails on its fault and passes on its fix. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.resolve(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.HLFR_MOD = require(path.join(ROOT, 'kits', 'highlands', 'extra', '88p-hl-fr-mod-record.js'));
const B = require(path.join(ROOT, 'kits', 'highlands', 'extra', '88p-hl-bw-mod-record.js'));
const HM = global.HLFR_MOD;

const N = 10000;
for (const wealth of ['poor', 'middle', 'rich']) {
  let bad = 0, first = '', kins = {}, frames = {};
  for (let i = 0; i < N; i++) {
    const X = B.house({ wealth, seed: 70000 + i, stage: B.STAGES[i % B.STAGES.length] });
    const e = B.validate(X);
    if (e.length) { bad++; if (!first) first = 'seed ' + (70000 + i) + ': ' + e.join('; '); }
    kins[X.kin] = 1; frames[X.base.frame.kind] = 1;
  }
  T.ok(wealth + ': every rule holds over 10,000 seeds and every stage', bad === 0, bad ? bad + ' bad, ' + first : 'frames ' + Object.keys(frames).sort().join(' ') + ', kin ' + Object.keys(kins).sort().join(' '));
}
const a = JSON.stringify(B.house({ wealth: 'rich', seed: 3 })); B.house({ wealth: 'poor', seed: 4 });
T.ok('the same seed gives the same house, whatever was drawn before', JSON.stringify(B.house({ wealth: 'rich', seed: 3 })) === a);
const X = B.house({ wealth: 'middle', seed: 11 }), U = B.unmask(X);
T.ok('unmasking keeps the house and its hidden parts, and takes the faces off', !U.masked && U.stage === 'unmasked' && U.base === X.base && B.validate(U).length === 0 && B.signature(U) !== B.signature(X));
/* a masked house hiding a loft of arms looks like one hiding nothing but a net loft: same face, same signature */
const k0 = Object.keys(X.hid)[0], swap = Object.assign({}, X, { hid: Object.assign({}, X.hid, { [k0]: Object.assign({}, X.hid[k0], { part: 'zz_other' }) }) });
T.ok('masked, the signature reads the faces, not what they hide', B.signature(swap) === B.signature(X));

/* the negatives */
const door = HM.openings(X.base).find(o => o.kind === 'door');
T.neg('a hide-flap doorway is caught as a void opening', x => B.RULES['no void openings: real doors and shuttered or paned windows'](x).length === 0,
  Object.assign({}, X, { base: Object.assign({}, X.base, { slots: Object.assign({}, X.base.slots, { [door.id]: 'd_hide' }) }) }), X);
T.neg('a hidden part on the street face is caught', x => B.RULES['nothing hidden on the street face'](x).length === 0,
  Object.assign({}, X, { hid: Object.assign({}, X.hid, { [k0]: Object.assign({}, X.hid[k0], { side: 'S' }) }) }), X);
T.neg('a hidden part wearing the wrong face is caught', x => B.RULES['every hidden part wears its face'](x).length === 0,
  Object.assign({}, X, { hid: Object.assign({}, X.hid, { [k0]: Object.assign({}, X.hid[k0], { face: 'bw_none' }) }) }), X);
T.neg('an unmasked-stage house still masked is caught', x => B.RULES['an unmasked hamlet shows itself'](x).length === 0,
  Object.assign({}, X, { stage: 'unmasked', masked: true }), U);
T.neg('a house that is not a fisher\'s is caught', x => B.RULES['a real fisher underneath'](x).length === 0,
  Object.assign({}, X, { base: Object.assign({}, X.base, { style: Object.assign({}, X.base.style, { occupant: 'veteran' }) }) }), X);
T.neg('a poor house with a belfry is caught', x => B.RULES['the hidden parts suit the stage and the wealth'](x).length === 0,
  Object.assign({}, B.house({ wealth: 'poor', seed: 2 }), { hid: { 'hid.0': { part: 'bw_belfry', face: 'bw_chapelbell', side: 'N' }, 'hid.1': { part: 'bw_ballast', face: 'bw_netweights', side: 'E' } } }),
  Object.assign({}, B.house({ wealth: 'poor', seed: 2 }), { hid: { 'hid.0': { part: 'bw_signalflue', face: 'bw_plainflue', side: 'N' }, 'hid.1': { part: 'bw_ballast', face: 'bw_netweights', side: 'E' } } }));
T.done();
