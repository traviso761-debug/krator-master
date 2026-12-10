#!/usr/bin/env node
/* kits/highlands/tests/test-hl-frontier-draw.js: HLFRPLAN, the frontier planner (kits/highlands/PLAN-FRONTIER.md, step HF1), over
   N seeds a wealth (default 3,000): every primitive is well formed (NBHULK.valid), stands on the ground and inside the lot; every
   part the record uses has a planner entry; the planned triangles stay under the record's caps; the plan is the same for the same
   house. T.neg: a primitive pushed off the lot, and one with a NaN, are caught. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const NB = global.NBHULK = require(path.join(ROOT, 'kits', 'north-basin', 'src', '40-nb-hulk-record.js'));
const M = require(path.join(__dirname, '..', 'extra', '88p-hl-fr-mod-record.js'));
global.HLFR_MOD = M;
const PL = global.HLFRPLAN = require(path.join(__dirname, '..', 'extra', '88q-hl-fr-mod-plan.js'));
const CV = require(path.join(__dirname, '..', 'extra', '88s-hl-fr-civic.js'));

const N = +process.argv[2] || 3000;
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
const worst = { poor: 0, middle: 0, rich: 0 }, missing = new Set(), fails = [], frames = {};
for (const wealth of ['poor', 'middle', 'rich']) {
  for (let i = 0; i < N; i++) {
    const H = M.house({ wealth, seed: KMODHOUSE.seedFor(41201, ['poor', 'middle', 'rich'].indexOf(wealth), i) });
    frames[H.frame.kind] = 1;
    for (const k in H.slots) if (!PL.PARTS[H.slots[k]]) missing.add(H.slots[k]);
    const R = PL.plan(H);
    worst[wealth] = Math.max(worst[wealth], R.tris);
    if (R.tris > M.CAP[wealth]) fails.push(wealth + '#' + i + ' tris ' + R.tris);
    const hinged = Object.keys(H.slots).some(k => /^d_(plank|carved|basalt|barred|hatch)$/.test(H.slots[k]) && /^c\d+\.[NSEW]\.\d+$/.test(k));
    if (hinged && !R.leaves.length && fails.length < 20) fails.push(wealth + '#' + i + ' ' + H.frame.kind + ': no door leaf');
    const b = problems(H, R); if (b.length && fails.length < 20) fails.push(wealth + '#' + i + ' ' + H.frame.kind + ': ' + b.slice(0, 3).join('; '));
  }
}
/* HF3: the civic buildings, 25 seeds a kind */
const civFails = [];
for (const kind of CV.KINDS) for (let i = 0; i < 25; i++) {
  const C = CV.civic(kind, 41301 + i), R = CV.plan(C);
  if (R.tris > CV.CAP) civFails.push(kind + '#' + i + ' tris ' + R.tris);
  if (C.house && M.validate(C.house).length) civFails.push(kind + '#' + i + ': ' + M.validate(C.house)[0]);
  const b = problems(C.house, R); if (b.length) civFails.push(kind + '#' + i + ': ' + b.slice(0, 2).join('; '));
}
T.ok('the four civic buildings plan well formed, inside their lots, under the civic cap', civFails.length === 0, civFails.slice(0, 6).join('\n'));
T.ok('every part the record uses has a planner entry', missing.size === 0, [...missing].join(', '));
T.ok('every frame is planned', Object.keys(frames).length >= 6, Object.keys(frames).join(', '));
T.ok('every plan is well formed, on the ground, inside its lot, under its cap, with a leaf for each hinged door', fails.length === 0, fails.slice(0, 8).join('\n'));
const H0 = M.house({ wealth: 'middle', seed: 7 });
T.ok('the plan is the same for the same house', JSON.stringify(PL.plan(H0)) === JSON.stringify(PL.plan(M.house({ wealth: 'middle', seed: 7 }))));
const R0 = PL.plan(H0);
const off = JSON.parse(JSON.stringify(R0)); off.prims[0].x += 40;
T.neg('a primitive off the lot is caught', R => problems(H0, R).length === 0, off, R0);
const nan = JSON.parse(JSON.stringify(R0)); nan.prims[1].w = NaN;
T.neg('a primitive with a NaN is caught', R => problems(H0, R).length === 0, nan, R0);
console.log('max planned tris', JSON.stringify(worst));
T.done();
