#!/usr/bin/env node
/* kits/dilihan/tests/test-frontier-draw.js: DLFPLAN, the frontier planner (kits/dilihan/PLAN-FRONTIER.md, step D1), over N seeds
   a wealth (default 3,000): every primitive is well formed (NBHULK.valid), stands on the ground and inside the lot; every part
   the record uses has a planner entry; the planned triangles stay under the record's caps; the plan is the same for the same
   house. T.neg: a primitive pushed off the lot, and one with a NaN, are caught. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const NB = global.NBHULK = require(path.join(ROOT, 'kits', 'north-basin', 'src', '40-nb-hulk-record.js'));
const E = global.DLFMOD = require(path.join(__dirname, '..', 'extra', '88s-dil-frontier-record.js'));
const PL = require(path.join(__dirname, '..', 'extra', '88t-dil-frontier-plan.js'));

const N = +process.argv[2] || 3000;
const CAP = { poor: 4000, middle: 8000, rich: 16000 };
function problems(H, R) {
  const bad = [], L = R.lot, eps = .35;
  for (const p of R.prims) {
    const v = NB.valid(p); if (v) { bad.push(v); continue; }
    if (p.y < -1e-6) bad.push(p.k + ' ' + p.m + ' below the ground');
    const hx = p.k === 'cyl' || p.k === 'dome' ? p.w / 2 : Math.abs(Math.cos(p.ry)) * p.w / 2 + Math.abs(Math.sin(p.ry)) * p.d / 2;
    const hz = p.k === 'cyl' || p.k === 'dome' ? p.d / 2 : Math.abs(Math.sin(p.ry)) * p.w / 2 + Math.abs(Math.cos(p.ry)) * p.d / 2;
    if (p.x - hx < L.x0 - eps || p.x + hx > L.x1 + eps || p.z - hz < L.z0 - eps || p.z + hz > L.z1 + eps) bad.push(p.k + ' ' + p.m + ' off the lot at ' + p.x + ', ' + p.z);
  }
  return bad;
}
const seen = {}, worst = { poor: 0, middle: 0, rich: 0 }, missing = new Set(), fails = [];
for (const wealth of ['poor', 'middle', 'rich']) {
  for (let i = 0; i < N; i++) {
    const H = E.house({ wealth, seed: KMODHOUSE.seedFor(39901, ['poor', 'middle', 'rich'].indexOf(wealth), i) });
    for (const k in H.slots) { seen[H.slots[k]] = 1; if (!PL.PARTS[H.slots[k]]) missing.add(H.slots[k]); }
    const R = PL.plan(H);
    worst[wealth] = Math.max(worst[wealth], R.tris);
    if (R.tris > CAP[wealth]) fails.push(wealth + '#' + i + ' tris ' + R.tris);
    const b = problems(H, R); if (b.length && fails.length < 20) fails.push(wealth + '#' + i + ' ' + H.frame.kind + ': ' + b.slice(0, 3).join('; '));
  }
}
/* Boatmurder's houses (D5): the Hull-Breakers' and the settlers' in a quarter they are taking */
for (const f of [{ faction: 'BF-01' }, { breakerShare: 0.6 }]) for (const wealth of ['poor', 'middle', 'rich']) for (let i = 0; i < N / 6; i++) {
  const H = E.house(Object.assign({ wealth, seed: KMODHOUSE.seedFor(39951, ['poor', 'middle', 'rich'].indexOf(wealth), i), site: i % 2 ? 'strand' : 'bed' }, f));
  for (const k in H.slots) { seen[H.slots[k]] = 1; if (!PL.PARTS[H.slots[k]]) missing.add(H.slots[k]); }
  const R = PL.plan(H); if (R.tris > CAP[wealth]) fails.push('boatmurder ' + wealth + '#' + i + ' tris ' + R.tris);
  const b = problems(H, R); if (b.length && fails.length < 20) fails.push('boatmurder ' + wealth + '#' + i + ': ' + b.slice(0, 3).join('; '));
}
for (const k of E.CIVIC) {
  const H = E.civic(k, 1), R = PL.plan(H);
  for (const s in H.slots) if (!PL.PARTS[H.slots[s]]) missing.add(H.slots[s]);
  const b = problems(H, R); if (b.length) fails.push('civic ' + k + ': ' + b.slice(0, 3).join('; '));
  if (R.tris > 22000) fails.push('civic ' + k + ' tris ' + R.tris);
}
T.ok('every part the record uses has a planner entry', missing.size === 0, [...missing].join(', '));
T.ok('every plan is well formed, on the ground, inside its lot and under its cap', fails.length === 0, fails.slice(0, 8).join('\n'));
const H0 = E.house({ wealth: 'middle', seed: 7 });
T.ok('the plan is the same for the same house', JSON.stringify(PL.plan(H0)) === JSON.stringify(PL.plan(E.house({ wealth: 'middle', seed: 7 }))));
const R0 = PL.plan(H0);
const off = JSON.parse(JSON.stringify(R0)); off.prims[0].x += 40;
T.neg('a primitive off the lot is caught', R => problems(H0, R).length === 0, off, R0);
const nan = JSON.parse(JSON.stringify(R0)); nan.prims[1].w = NaN;
T.neg('a primitive with a NaN is caught', R => problems(H0, R).length === 0, nan, R0);
console.log('max planned tris', JSON.stringify(worst));
T.done();
