#!/usr/bin/env node
/* kits/iziz-ancient/tests/test-modular-interiors.js: IZANC_MOD hollow lower-storey interiors planning test.
   Over N seeds per scale tier (default 2,000 -> 6,000 buildings):
     - seed-qualified key 'anc_mod_<scaleTier>@<seed>' is unique per building;
     - plans cleanly in KratorInteriors (['iziz', 'iziz-ancient']) with zero errors, zero stair warnings, zero unreached rooms;
     - every body's lobby door sits on its outline (< 0.01 m) and opens into a ground-level room;
     - every inhabited building ('rehab', 'reclaimed', 'intact') is a valid residence, while 'ruined' has interior === null;
     - T.neg negatives: door 2 m off outline, building with no bedroom, duplicate key. */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const KMH = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.KMODHOUSE = KMH;
require(path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'));
const ANC = require(path.join(__dirname, '..', 'src', '88p-anc-mod-record.js'));

const N = +process.argv[2] || 2000;

let js = null;
for (const py of ['python', 'python3']) {
  try {
    js = cp.execFileSync(py, [
      '-c',
      'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["iziz", "iziz-ancient"]).encode("utf-8"))',
      path.join(ROOT, 'kits', 'interiors')
    ], { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) {}
}
if (!js) { console.log('FAIL no python to bundle KratorInteriors'); process.exit(1); }
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const IX = global.KratorInteriors, S = IX.sets;

const fits = it => S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' }).buildings
  .every(B => !((B.report || {}).warnings || []).length && !((B.report || {}).unreached || []).length);
ANC.setFit(fits);

function offOutline(b, d) {
  const xs = b.poly.map(p => p[0]), zs = b.poly.map(p => p[1]);
  const x0 = Math.min(...xs), x1 = Math.max(...xs), z0 = Math.min(...zs), z1 = Math.max(...zs), x = d.at[0], z = d.at[1];
  const inX = x >= x0 - 1e-6 && x <= x1 + 1e-6, inZ = z >= z0 - 1e-6 && z <= z1 + 1e-6;
  const ex = Math.min(Math.abs(x - x0), Math.abs(x - x1)), ez = Math.min(Math.abs(z - z0), Math.abs(z - z1));
  return inX && inZ ? Math.min(ex, ez) : inZ ? ex : inX ? ez : Math.hypot(ex, ez);
}
const doorsOnOutline = it => it.bodies.every(b => (b.doors || []).every(d => offOutline(b, d) < 0.01));
const residentKinds = kinds => kinds.indexOf('cottage') >= 0 || ((kinds.indexOf('living') >= 0 || kinds.indexOf('kitchen') >= 0) && kinds.indexOf('bedroom') >= 0);

function plan(it) {
  const inst = S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
  const warn = [], unreached = [];
  for (const B of inst.buildings) {
    const R = B.report || {};
    (R.warnings || []).forEach(w => warn.push(B.id + ' ' + (w.msg || w)));
    (R.unreached || []).forEach(u => unreached.push(B.id + ' ' + (u.id || u)));
  }
  return { inst, warn, unreached, kinds: inst.rooms.map(R => R.kind) };
}

function doorsIntoRooms(inst) {
  return inst.buildings.every(B => {
    const y0 = Math.min(...B.rooms.map(R => R.y));
    return B.rooms.some(R => Math.abs(R.y - y0) < 1e-6 && (R.doors || []).some(d => d.to === 'street'));
  });
}

const keys = new Set();
for (const tier of ['low', 'midrise', 'sky_sm']) {
  const errs = [], warn = [], unr = [], off = [], noRoom = [], notRes = [], dup = [];
  for (let i = 0; i < N; i++) {
    const seed = (1000037 * i + 73) >>> 0;
    const H = ANC.house({ wealth: tier, seed, id: tier + '-' + i }), it = H.interior;
    if (!it) { errs.push(i + ': no interior'); continue; }
    if (it.key !== 'anc_mod_' + tier + '@' + H.seed) dup.push('bad key ' + it.key);
    if (keys.has(it.key)) dup.push(it.key);
    keys.add(it.key);
    let P;
    try { P = plan(it); } catch (e) { errs.push(i + ' (' + H.frame.kind + '): ' + e.message); continue; }
    if (P.warn.length) warn.push(i + ' (' + H.frame.kind + '): ' + P.warn[0]);
    if (P.unreached.length) unr.push(i + ': ' + P.unreached.join(','));
    if (!doorsOnOutline(it)) off.push(i + ' (' + H.frame.kind + ')');
    if (!doorsIntoRooms(P.inst)) noRoom.push(i + ' (' + H.frame.kind + ')');
    if (!residentKinds(P.kinds)) notRes.push(i + ' (' + H.frame.kind + '): ' + P.kinds.join(','));
  }
  T.ok(`${tier}: all ${N} buildings plan lower-storey rooms without error`, errs.length === 0, errs.slice(0, 3).join(' | '));
  T.ok(`${tier}: unique seed-qualified keys ('anc_mod_${tier}@<seed>')`, dup.length === 0, dup.slice(0, 3).join(', '));
  T.ok(`${tier}: zero planner warnings (every stair fits)`, warn.length === 0, warn.slice(0, 3).join(' | '));
  T.ok(`${tier}: every lobby door on its body outline`, off.length === 0, off.slice(0, 5).join(', '));
  T.ok(`${tier}: every lobby street door opens into a room`, noRoom.length === 0, noRoom.slice(0, 5).join(', '));
  T.ok(`${tier}: every room reached`, unr.length === 0, unr.slice(0, 3).join(' | '));
  T.ok(`${tier}: every inhabited building is a valid residence`, notRes.length === 0, notRes.slice(0, 3).join(' | '));
}

/* Ruined mode skips interiors cleanly */
const HRuin = ANC.house({ wealth: 'sky_sm', seed: 99, mode: 'ruined' });
T.ok('ruined mode has null interior', HRuin.interior === null);

/* Negatives */
const H0 = ANC.house({ wealth: 'midrise', seed: 53, id: 'neg' }), it0 = H0.interior;
const moved = JSON.parse(JSON.stringify(it0)); moved.bodies[0].doors[0].at[0] += 2; moved.bodies[0].doors[0].at[1] += 2;
T.neg('door 2 m off outline is caught', it => doorsOnOutline(it), moved, it0);
const noBed = JSON.parse(JSON.stringify(it0)); noBed.key += '-nobed';
noBed.bodies[0].program = noBed.bodies[0].program.map(L => L.map(k => k === 'bedroom' ? 'store' : k));
T.neg('building with no bedroom fails residence check', it => residentKinds(plan(it).kinds), noBed, it0);
const twin = ANC.house({ wealth: 'midrise', seed: 53, id: 'twin' }), other = ANC.house({ wealth: 'midrise', seed: 54, id: 'other' });
T.neg('duplicate interior keys caught', p => p[0].interior.key !== p[1].interior.key, [H0, twin], [H0, other]);

T.done();
