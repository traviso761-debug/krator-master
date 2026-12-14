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
/* the magazine: every container the store counts is drawn, at a size that holds its cap, inside the bunker, none overlapping;
   and core/camp's HQ counts the same containers (core/camp/outlaws/53 KCAMP.glassEaters.CONTAINERS) */
{ const M = G.MAGAZINE, L = M.layout(), B = M.bunker, n = {};
  L.forEach(it => { n[it.good] = (n[it.good] || 0) + 1; });
  T.ok('the magazine draws every container it counts', M.containers.every(c => n[c.good] === c.n) && L.length === M.containers.reduce((a, c) => a + c.n, 0), JSON.stringify(n));
  const vol = it => it.kind === 'jar' ? Math.PI * (it.w / 2) * (it.w / 2) * it.h : it.w * it.h * it.d;
  const cap = g => M.containers.find(c => c.good === g).cap_m3;
  T.ok('each drawn container holds its cap (m3)', L.every(it => vol(it) >= cap(it.good) - 1e-9), L.filter(it => vol(it) < cap(it.good)).slice(0, 3).map(it => it.good + ' ' + vol(it).toFixed(3)).join(', '));
  const inside = it => it.kind === 'cistern' || (it.x - it.w / 2 >= B.x0 + B.t - 1e-6 && it.x + it.w / 2 <= B.x1 - B.t + 1e-6 && it.z - it.d / 2 >= B.z0 + B.t - 1e-6 && it.z + it.d / 2 <= B.z1 - B.t + 1e-6 && it.y + it.h <= B.h);
  const clash = L => { for (let i = 0; i < L.length; i++) for (let j = i + 1; j < L.length; j++) { const a = L[i], b = L[j];
    if (Math.min(a.x + a.w / 2, b.x + b.w / 2) - Math.max(a.x - a.w / 2, b.x - b.w / 2) > 1e-3 && Math.min(a.z + a.d / 2, b.z + b.d / 2) - Math.max(a.z - a.d / 2, b.z - b.d / 2) > 1e-3 &&
      Math.min(a.y + a.h, b.y + b.h) - Math.max(a.y, b.y) > 1e-3) return i + '/' + j; } return null; };
  T.ok('every container stands inside the bunker (the cistern beside it)', L.every(inside), L.filter(it => !inside(it)).slice(0, 3).map(it => it.good + '@' + it.x + ',' + it.z).join(' '));
  const dx = B.door.x, inWay = it => it.kind !== 'cistern' && Math.abs(it.x - dx) < it.w / 2 + B.door.w / 2 && it.z + it.d / 2 > -1.0;
  T.ok('no container stands in the way in from the door', !L.some(inWay));
  const bad = L.map(it => Object.assign({}, it)); bad[1].x = bad[0].x;
  T.neg('two containers in one place are caught', L2 => clash(L2) === null, bad, L);
  const fs = require('fs'), vm = require('vm');
  global.window = global; vm.runInThisContext(fs.readFileSync(path.join(ROOT, 'core/camp/10-camp-cultures.js'), 'utf8'));
  vm.runInThisContext(fs.readFileSync(path.join(ROOT, 'core/camp/outlaws/53-camp-glass-eaters.js'), 'utf8'));
  T.ok('core/camp\'s HQ counts the same containers as the drawn magazine', JSON.stringify(KCAMP.glassEaters.CONTAINERS) === JSON.stringify(M.containers)); }
T.done();
