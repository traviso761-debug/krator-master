#!/usr/bin/env node
/* Lizardmen modular-house interiors test (PLAN-MODULAR-HOUSES.md L-M1b) on tools/ktest.js.
   Plans 2,000 seeds per standing (6,000 houses across castes 1..6) through kits/interiors ('lizardmen'):
     - unique keys (<def>@<standing>.<seed>);
     - zero planner errors, zero warnings, zero unreached rooms;
     - every door sits on its room's polygon outline with swing: 'none' (open unvalved triangles, #8);
     - every house is a residence (lz_bask or lz_garrison present alongside any lz_work / lz_eye / lz_store);
     - T.neg negatives. */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const LMOD = require(path.join(__dirname, '..', 'extra', '88p-lz-mod-record.js'));

const N = +process.argv[2] || 2000;

let js = null;
for (const py of ['python', 'python3']) {
  try {
    js = cp.execFileSync(py, [
      '-c',
      'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["lizardmen"]).encode("utf-8"))',
      path.join(ROOT, 'kits', 'interiors')
    ], { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) {}
}
if (!js) { console.error('FAIL: could not bundle kits/interiors lizardmen'); process.exit(1); }
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const IX = global.KratorInteriors, S = IX.sets;

function polyEdgeDist(poly, pt) {
  let best = Infinity;
  for (let i = 0; i < poly.length; i++) {
    const a = poly[i], b = poly[(i + 1) % poly.length];
    const dx = b[0] - a[0], dz = b[1] - a[1], L2 = dx * dx + dz * dz || 1e-9;
    const t = Math.max(0, Math.min(1, ((pt[0] - a[0]) * dx + (pt[1] - a[1]) * dz) / L2));
    const d = Math.hypot(pt[0] - (a[0] + dx * t), pt[1] - (a[1] + dz * t));
    if (d < best) best = d;
  }
  return best;
}

const isRes = kinds => kinds.includes('lz_bask') || kinds.includes('lz_garrison') || kinds.includes('cottage');

const keys = new Set();
let dupKeys = 0;

for (const standing of ['outer', 'middle', 'inner']) {
  const errs = [], warns = [], unr = [], offDoor = [], badSwing = [], notRes = [];
  for (let i = 0; i < N; i++) {
    const caste = (i % 6) + 1;
    const site = standing === 'inner' && i % 4 === 0 ? 'basilisk' : 'gila';
    const H = LMOD.house({ caste, standing, seed: 620001 * i + 29, site });
    const it = H.interior;
    if (keys.has(it.key)) dupKeys++;
    keys.add(it.key);
    for (const r of (it.rooms || [])) {
      for (const d of (r.doors || [])) {
        if (polyEdgeDist(r.poly, d.at) > 0.03) offDoor.push(`${H.id}:${r.id}`);
        if (d.swing !== 'none') badSwing.push(`${H.id}:${r.id}`);
      }
    }
    let inst;
    try {
      inst = S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
    } catch (e) {
      errs.push(`${H.id} (${H.frame.kind}): ${e.message}`); continue;
    }
    for (const B of inst.buildings) {
      const R = B.report || {};
      if ((R.warnings || []).length && warns.length < 5) warns.push(`${H.id}: ${R.warnings[0].msg || R.warnings[0]}`);
      if ((R.unreached || []).length && unr.length < 5) unr.push(`${H.id}: ${R.unreached.join(',')}`);
    }
    const kinds = inst.rooms.map(r => r.kind);
    if (!isRes(kinds) && notRes.length < 5) notRes.push(`${H.id} (${H.frame.kind}): ${kinds.join(',')}`);
  }
  T.ok(`${standing}: all ${N} interiors plan cleanly, doors open-triangle on outline, reached & residence`,
    !errs.length && !warns.length && !unr.length && !offDoor.length && !badSwing.length && !notRes.length,
    [errs[0], warns[0], unr[0], offDoor[0], badSwing[0], notRes[0]].filter(Boolean).join(' | '));
}
T.ok('every house interior key is unique across 6,000 houses', dupKeys === 0, dupKeys);

/* T.neg negatives */
const H0 = LMOD.house({ caste: 2, standing: 'middle', seed: 91 });
const badIt = JSON.parse(JSON.stringify(H0.interior)); badIt.rooms[0].doors[0].at[1] += 2.0;
T.neg('door 2 m off outline is caught',
  it => polyEdgeDist(it.rooms[0].poly, it.rooms[0].doors[0].at) <= 0.03,
  badIt, H0.interior
);
T.neg('house with workroom only and no sleeping/basking hall is refused',
  kinds => isRes(kinds),
  ['lz_work', 'lz_store'], ['lz_work', 'lz_bask']
);

T.done();
