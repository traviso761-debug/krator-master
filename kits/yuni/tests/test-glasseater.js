#!/usr/bin/env node
/* kits/yuni/tests/test-glasseater.js: the Glass-Eaters' house records (src/59i-yu-glasseater-record.js; PLAN-GLASS-EATERS.md G1).
     node kits/yuni/tests/test-glasseater.js [N] */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const Y = require(path.join(__dirname, '..', 'src', '59f-yu-frontier-record.js'));
global.YFMOD = Y;
const G = require(path.join(__dirname, '..', 'src', '59i-yu-glasseater-record.js'));
const N = +process.argv[2] || 10000;

const used = {}, kinds = {}, roles = {};
for (const wealth of ['poor', 'middle', 'rich']) {
  const bad = [], sigs = new Set();
  let tmax = 0, tsum = 0, first = 0;
  for (let i = 0; i < N; i++) {
    const H = G.house({ wealth, seed: 1000003 * i + 23, id: 'ge-' + wealth + '-' + i });
    const v = G.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    sigs.add(G.signature(H)); if (i === Math.min(N, 1000) - 1) first = sigs.size;
    kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1; roles[H.frame.role] = (roles[H.frame.role] || 0) + 1;
    for (const k in H.slots) used[H.slots[k]] = (used[H.slots[k]] || 0) + 1;
    tmax = Math.max(tmax, H.tris); tsum += H.tris;
  }
  T.ok(wealth + ': every house keeps every rule (' + N + ' seeds)', bad.length === 0, bad.filter(Boolean).join(' | '));
  console.log('  ' + wealth + ': ' + sigs.size + ' distinct of ' + N + '; tris mean ' + Math.round(tsum / N) + ', max ' + tmax + ' (cap ' + G.CAP[wealth] + ')');
  const N1 = Math.min(N, 1000);
  T.ok(wealth + ': high variety (distinct > 60% of first ' + N1 + ' seeds)', first > N1 * .6, first + ' of ' + N1);
}
console.log('  kinds ' + JSON.stringify(kinds) + '\n  roles ' + JSON.stringify(roles));
const never = Object.keys(G.GE_PARTS).filter(p => !used[p]);
T.ok('every Glass-Eater part is used by some house', never.length === 0, 'never used: ' + never.join(', '));
T.ok('every frame kind is drawn', G.KINDS.every(k => kinds[k] > 0), JSON.stringify(kinds));
T.ok('every role is drawn', G.ROLES.every(k => roles[k] > 0), JSON.stringify(roles));
T.ok('no house keeps a void vent', !used.vents, 'vents ' + used.vents);
T.ok('the frontier tier is untouched in its own draws', Y.validate(Y.house({ wealth: 'middle', seed: 4411 })).length === 0);

/* options and determinism */
for (const kind of G.KINDS) {
  const wealth = kind === 'towerhouse' ? 'middle' : 'poor', H = G.house({ wealth, seed: 77, kind });
  T.ok(wealth + ' ' + kind + ' on request keeps the rules', H.frame.kind === kind && G.validate(H).length === 0, H.frame.kind + ' ' + G.validate(H).slice(0, 2).join('; '));
}
const H0 = G.house({ wealth: 'rich', seed: 4411, id: 'ge-4411' });
T.ok('deterministic in (wealth, seed)', JSON.stringify(H0) === JSON.stringify(G.house({ wealth: 'rich', seed: 4411, id: 'ge-4411' })));
T.ok('record is plain data (JSON round-trip)', JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));
T.ok('the boss lives in a tower with the signal', H0.frame.role === 'boss' && H0.frame.kind === 'towerhouse' && Object.values(H0.slots).indexOf('signal') >= 0);
T.ok('the interior is the band\'s', H0.interior.set === 'glass-eaters' && /^yu_ge_rich_boss_towerhouse@/.test(H0.interior.key), H0.interior.key);
const ab = G.house({ wealth: 'poor', seed: 4411, abandoned: true });
T.ok('an abandoned house is failing and sound', ab.style.wear === 'failing' && G.validate(ab).length === 0);

/* each band rule catches its fault and passes its fix */
const findHouse = (wealth, pred) => { for (let i = 0; i < 4000; i++) { const H = G.house({ wealth, seed: 9001 + i * 7919 }); if (pred(H)) return H; } return null; };
const C = H => JSON.parse(JSON.stringify(H));
const rule = name => H => G.RULES[name](H).length === 0;
const keyOf = (H, p) => Object.keys(H.slots).find(k => H.slots[k] === p);
{ const H = findHouse('poor', h => keyOf(h, 'grate')), F = C(H); F.slots[keyOf(H, 'grate')] = 'vents';
  T.neg('a vent left as a hole is caught', rule('no void openings'), F, H); }
{ const H = findHouse('middle', h => keyOf(h, 'tin') && Object.keys(h.slots).some(k => /\.[NEW]\.0\.\d+$/.test(k) && h.slots[k] === 'blank')), F = C(H);
  F.slots[Object.keys(H.slots).find(k => /\.[NEW]\.0\.\d+$/.test(k) && H.slots[k] === 'blank')] = 'salvageDoor';
  T.neg('two stolen parts are caught', rule('one stolen part at most'), F, H); }
{ const H = findHouse('poor', h => Object.keys(h.slots).some(k => /\.[NEW]\.\d+\.\d+$/.test(k) && ['shuttered', 'gut'].indexOf(h.slots[k]) >= 0)), F = C(H);
  F.slots[Object.keys(H.slots).find(k => /\.[NEW]\.\d+\.\d+$/.test(k) && ['shuttered', 'gut'].indexOf(H.slots[k]) >= 0)] = 'smoked';
  T.neg('smoked glass on a raider\'s house is caught', rule('smoked glass only middle and rich, never on the front'), F, H); }
{ const H = findHouse('middle', h => keyOf(h, 'smoked') && Object.keys(h.slots).some(k => /\.S\.0\.\d+$/.test(k) && h.slots[k] === 'slit')), F = C(H);
  F.slots[Object.keys(H.slots).find(k => /\.S\.0\.\d+$/.test(k) && H.slots[k] === 'slit')] = 'smoked';
  T.neg('smoked glass on the front is caught', rule('smoked glass only middle and rich, never on the front'), F, H); }
{ const H = C(H0); delete H.slots[keyOf(H0, 'signal')];
  T.neg('a boss with no signal is caught', rule('the boss keeps a signal'), H, H0); }
{ const H = C(H0); H.slots[keyOf(H0, 'warnMark')] = 'cullet';
  T.neg('a house without the mark is caught', rule('the band\'s mark'), H, H0); }
{ const H = C(H0); H.slots[keyOf(H0, 'cullet')] = 'blueDoor';
  T.neg('Yuni dress is caught', rule('no Yuni dress'), H, H0); }
{ const H = findHouse('poor', h => h.frame.kind === 'cave'), F = C(H); F.slots[H.frame.cells[0].id + '.roof'] = 'earth';
  T.neg('a cave under loess earth is caught', rule('roof follows its wall'), F, H);
  const F2 = C(H); F2.slots[H.frame.cells[0].id + '.wall'] = 'rammed';
  T.neg('a cave walled in rammed loess is caught', rule('a cave is in rock'), F2, H); }
T.done();
