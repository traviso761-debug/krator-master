#!/usr/bin/env node
/* kits/xanadu/tests/test-modular.js: the modular houses' records (extra/88p-xa-mod-record.js; PLAN-MODULAR-HOUSES.md section 10).
   Over N seeds a wealth (default 10 000): every house the chooser makes keeps every rule, under its triangle cap, on its lot;
   the record is plain data (it survives JSON whole); an edit by slot id changes that slot alone; the same seed gives the same
   house; and the distinct houses are counted. Negatives, each a fault and its fix: a jharokha on the ground, an awning under a
   bay, a second front door, an eave on a roof court, a window family broken on one storey.
     node kits/xanadu/tests/test-modular.js [N]  */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const X = require(path.join(__dirname, '..', 'extra', '88p-xa-mod-record.js'));
const N = +process.argv[2] || 10000;

const sound = H => X.validate(H).length === 0;
for (const wealth of ['poor', 'middle', 'rich']) {
  const bad = [], sigs = new Set(), kinds = {}, parts = {};
  let tmax = 0, tsum = 0, first = 0;
  for (let i = 0; i < N; i++) {
    const H = X.house({ wealth, seed: 1000003 * i + 17, id: wealth + '-' + i });
    const v = X.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    sigs.add(X.signature(H)); if (i === Math.min(N, 1000) - 1) first = sigs.size; kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
    for (const k in H.slots) parts[H.slots[k]] = (parts[H.slots[k]] || 0) + 1;
    tmax = Math.max(tmax, H.tris); tsum += H.tris;
  }
  T.ok(wealth + ': every house keeps every rule (' + N + ' seeds)', bad.length === 0, bad.filter(Boolean).join(' | ') + (bad.length > 5 ? ' ... ' + bad.length + ' in all' : ''));
  console.log('  ' + wealth + ': ' + sigs.size + ' distinct of ' + N + '; frames ' + JSON.stringify(kinds) + '; tris mean ' + Math.round(tsum / N) + ', max ' + tmax + ' (cap ' + X.CAP[wealth] + ')');
  console.log('    parts: ' + Object.keys(parts).sort().map(k => k + ' ' + parts[k]).join(', '));
  /* a street draws hundreds of houses, not thousands: the poor menu is small and saturates over ten thousand seeds */
  const N1 = Math.min(N, 1000);
  T.ok(wealth + ': most houses differ (distinct > 75% of the first ' + N1 + ' seeds)', first > N1 * .75, first + ' of ' + N1);
  /* every part a wealth's menus offer turns up somewhere */
  const M = X.WEALTH[wealth], offered = new Set();
  for (const key of ['gwin', 'uwin', 'door', 'feature', 'roof', 'top', 'awn']) for (const e of M[key]) if (e[0] !== 'none') offered.add(e[0]);
  const missing = [...offered].filter(p => !parts[p]);
  T.ok(wealth + ': every part its menus offer is used', missing.length === 0, 'never used: ' + missing.join(', '));
}

const flatUp = h => Object.keys(h.slots).find(k => k.startsWith('F.1.') && X.PARTS[h.slots[k]].slot === 'window' && !X.PARTS[h.slots[k]].bay && !['covered', 'blank'].includes(h.slots[k]));
let S0 = 4242; while (!flatUp(X.house({ wealth: 'middle', seed: S0 }))) S0++;
const H = X.house({ wealth: 'middle', seed: S0, id: 'm-' + S0 });
T.ok('the same seed gives the same house', JSON.stringify(H) === JSON.stringify(X.house({ wealth: 'middle', seed: S0, id: 'm-' + S0 })));
T.ok('the record is plain data (it survives JSON whole)', JSON.stringify(JSON.parse(JSON.stringify(H))) === JSON.stringify(H));
const up = flatUp(H);
const E = X.edit(H, { slot: up, part: H.slots[up] === 'win' ? 'tib' : 'win' });
const changed = Object.keys(Object.assign({}, H.slots, E.slots)).filter(k => H.slots[k] !== E.slots[k]);
T.ok('an edit by slot id changes that slot alone', changed.length === 1 && changed[0] === up, changed.join(','));
T.ok('the edit leaves the original whole', H.slots[up] !== E.slots[up] && X.house({ wealth: 'middle', seed: S0, id: 'm-' + S0 }).slots[up] === H.slots[up]);

/* the negatives: each check must fail on the fault and pass on the fix (a sound house) */
const find = (w, pred) => { for (let i = 0; i < 5000; i++) { const h = X.house({ wealth: w, seed: 7919 * i + 3 }); if (pred(h)) return h; } throw new Error('no house for a negative'); };
const two = find('middle', h => h.frame.storeys > 1 && !X.PARTS[h.slots['F.0.' + h.style.doorBay]].rises);
const gb = Object.keys(two.slots).find(k => k.startsWith('F.0.') && X.PARTS[two.slots[k]].slot === 'window');
T.neg('a jharokha on the ground storey is refused', sound, X.edit(two, { slot: gb, part: 'jharokha' }), two);
const bayB = +gb.split('.')[2];
const under = X.edit(X.edit(two, { slot: 'F.1.' + bayB, part: 'jharokha' }), { slot: 'F.awn.' + bayB, part: 'cloth' });
T.neg('an awning under a bay is refused', h => X.RULES['no awning under a bay'](h).length === 0, under, X.edit(under, { slot: 'F.awn.' + bayB, part: null }));
T.neg('a second front door is refused', sound, X.edit(two, { slot: gb, part: 'door' }), two);
const court = find('middle', h => h.frame.kind === 'roofcourt');
T.neg('an eave on a roof court (a walked roof) is refused', sound, X.edit(court, { slot: 'F.roof', part: 'eave' }), court);
const fam = Object.keys(two.slots).find(k => /^F\.1\.\d+$/.test(k) && ['tib', 'win', 'jali', 'tibShut'].includes(two.slots[k]));
T.neg('a window family broken on one storey is refused', sound, X.edit(two, { slot: fam, part: two.slots[fam] === 'jali' ? 'win' : 'jali' }), two);
T.done();
