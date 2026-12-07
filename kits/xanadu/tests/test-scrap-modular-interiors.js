#!/usr/bin/env node
/* Scrap Xanadu modular-house interiors test on tools/ktest.js.
   Plans 2,000 houses per wealth (6,000 total) against kits/interiors ('xanadu-scrap' + 'xanadu'):
     - unique keys (<def>@<seed>);
     - zero planner warnings and zero unreached rooms;
     - every body/room street door sits on its polygon outline and opens into a ground room;
     - every house is a residence (cottage, xs_drum, or living/kitchen/hall + bedroom/xs_bunk);
     - every salvage_shop plans a 'shop' room and every workshop plans a 'workshop' room. */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const XS = require(path.join(__dirname, '..', 'extra', '88s-xs-mod-record.js'));

const N = +process.argv[2] || 2000;

let js = null;
for (const py of ['python', 'python3']) {
  try {
    js = cp.execFileSync(py, [
      '-c',
      'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["xanadu", "xanadu-scrap"]).encode("utf-8"))',
      path.join(ROOT, 'kits', 'interiors')
    ], { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) {}
}
if (!js) { console.error('FAIL: could not bundle kits/interiors'); process.exit(1); }
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const IX = global.KratorInteriors, S = IX.sets;

const fits = it => S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' }).buildings
  .every(B => !((B.report || {}).warnings || []).length && !((B.report || {}).unreached || []).length);
XS.setFit(fits);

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

const isRes = kinds =>
  kinds.includes('cottage') || kinds.includes('xs_drum') ||
  ((kinds.includes('living') || kinds.includes('kitchen') || kinds.includes('hall')) &&
   (kinds.includes('bedroom') || kinds.includes('xs_bunk')));

const keys = new Set();
let dupKeys = 0;

for (const wealth of ['poor', 'middle', 'rich']) {
  const errs = [], warns = [], unr = [], offDoor = [], notRes = [], badShop = [], badWork = [];
  let shops = 0, works = 0;
  for (let i = 0; i < N; i++) {
    const H = XS.house({ wealth, seed: 700001 * i + 23, id: `xs-${wealth}-${i}` });
    const it = H.interior;
    if (keys.has(it.key)) dupKeys++;
    keys.add(it.key);
    for (const b of (it.bodies || [])) {
      for (const d of (b.doors || [])) if (polyEdgeDist(b.poly, d.at) > 0.03) offDoor.push(`${H.id}:body`);
    }
    for (const r of (it.rooms || [])) {
      for (const d of (r.doors || [])) if (polyEdgeDist(r.poly, d.at) > 0.03) offDoor.push(`${H.id}:room`);
    }
    let inst;
    try {
      inst = S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
    } catch (e) {
      errs.push(`${H.id} (${H.frame.kind}): ${e.message}`); continue;
    }
    for (const B of inst.buildings) {
      const R = B.report || {};
      if ((R.warnings || []).length && warns.length < 5) warns.push(`${H.id} (${H.frame.kind}): ${R.warnings[0].msg || R.warnings[0]}`);
      if ((R.unreached || []).length && unr.length < 5) unr.push(`${H.id}: ${R.unreached.join(',')}`);
    }
    const kinds = inst.rooms.map(r => r.kind);
    if (!isRes(kinds) && notRes.length < 5) notRes.push(`${H.id} (${H.frame.kind}): ${kinds.join(',')}`);
    const vals = Object.values(H.slots);
    if (vals.includes('salvage_shop')) { shops++; if (!kinds.includes('shop')) badShop.push(H.id); }
    if (vals.includes('artisan_workshop') || vals.includes('poor_workshop')) { works++; if (!kinds.includes('workshop')) badWork.push(H.id); }
  }
  T.ok(`${wealth}: all ${N} interiors plan cleanly, doors on outline, reached & residence`,
    !errs.length && !warns.length && !unr.length && !offDoor.length && !notRes.length,
    [errs[0], warns[0], unr[0], offDoor[0], notRes[0]].filter(Boolean).join(' | '));
  if (wealth === 'poor') T.ok(`poor: every workshop house plans a workshop room (${works} checked)`, badWork.length === 0 && works > 50, badWork[0]);
  if (wealth === 'middle') {
    T.ok(`middle: every salvage_shop plans a shop room (${shops} checked)`, badShop.length === 0 && shops > 50, badShop[0]);
    T.ok(`middle: every artisan_workshop plans a workshop room (${works} checked)`, badWork.length === 0 && works > 50, badWork[0]);
  }
}
T.ok('every house interior key is unique across 6,000 houses', dupKeys === 0, dupKeys);

/* T.neg negatives */
const H0 = XS.house({ wealth: 'middle', seed: 77 });
const badIt = JSON.parse(JSON.stringify(H0.interior)); badIt.bodies[0].doors[0].at[1] += 2.0;
T.neg('door 2 m off outline is caught',
  it => polyEdgeDist(it.bodies[0].poly, it.bodies[0].doors[0].at) <= 0.03,
  badIt, H0.interior
);
T.neg('non-residence room list is caught',
  kinds => isRes(kinds),
  ['store', 'workshop'], ['workshop', 'cottage']
);

T.done();
