#!/usr/bin/env node
/* Dalab hollow drum body & modular-house interiors test (PLAN-REVAMP.md D-R3).
   1. Checks dnDrumSegments: closed N-gon ring with no cuts, doorway at ry=0 clears every blocking chord below lintel
      while preserving lintel above y1, and straddling cuts across facet seams leave zero blocking wall.
   2. Plans 2,000 houses per wealth (6,000 total) through KratorInteriors.sets.instantiate:
      - unique key per house (dalab_mod_<wealth>@<seed>);
      - zero planner warnings and zero unreached rooms;
      - every street/yard door lies on its room or body outline;
      - every house is a residence by its planned rooms (cottage, or living/kitchen/hall + bedroom);
      - every house with shop_front plans a 'shop' room;
      - T.neg negatives (door 2 m off outline, house with no bedroom/cottage, duplicate key). */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const DMOD = require(path.join(ROOT, 'kits', 'dalab', 'extra', '88p-dalab-mod-record.js'));
const { dnDrumSegments } = require(path.join(ROOT, 'kits', 'dalab', 'extra', '88o-dalab-hollow-drum.js'));

/* 1. dnDrumSegments unit checks */
{
  const solid = dnDrumSegments(3.6, 2.8, { n: 16, t: .3 });
  T.ok('dnDrumSegments: uncut 16-facet drum emits 16 full-height wall facets', solid.length === 16 && solid.every(s => Math.abs(s.h - 2.8) < 1e-6));

  const cut0 = dnDrumSegments(3.6, 2.8, { n: 16, t: .3, cuts: [{ ry: 0, w: 1.05, y0: 0, y1: 2.05 }] });
  const doorwayBlocked = cut0.some(s => Math.abs(s.x) < 0.35 && s.z > 2.5 && s.y < 1.9);
  const hasLintel = cut0.some(s => Math.abs(s.x) < 0.35 && s.z > 2.5 && s.y >= 2.0);
  T.ok('dnDrumSegments: doorway at ry=0 clears threshold and keeps lintel overhead', !doorwayBlocked && hasLintel);

  const seamA = Math.PI / 16; /* exact seam between facet 0 and facet 1 */
  const cutSeam = dnDrumSegments(3.6, 2.8, { n: 16, t: .3, cuts: [{ ry: seamA, w: 1.2, y0: 0, y1: 2.0 }] });
  const sx = Math.sin(seamA) * 3.4, sz = Math.cos(seamA) * 3.4;
  const seamBlocked = cutSeam.some(s => Math.hypot(s.x - sx, s.z - sz) < 0.32 && s.y < 1.9);
  T.ok('dnDrumSegments: doorway straddling a facet seam clears both facets cleanly', !seamBlocked);
}

/* 2. Load KratorInteriors bundle */
let js = null;
for (const py of ['python3', 'python']) {
  try {
    js = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["dalab"]).encode("utf-8"))', path.join(ROOT, 'kits', 'interiors')],
      { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* next */ }
}
if (!js) { console.log('FAIL no python to seal kits/interiors'); process.exit(1); }
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const IX = global.KratorInteriors, S = IX.sets;

function distToPolyOutline(poly, pt) {
  let best = 1e9;
  for (let i = 0; i < poly.length; i++) {
    const a = poly[i], b = poly[(i + 1) % poly.length];
    const dx = b[0] - a[0], dz = b[1] - a[1], L2 = dx * dx + dz * dz || 1;
    const t = Math.max(0, Math.min(1, ((pt[0] - a[0]) * dx + (pt[1] - a[1]) * dz) / L2));
    const d = Math.hypot(pt[0] - (a[0] + dx * t), pt[1] - (a[1] + dz * t));
    if (d < best) best = d;
  }
  return best;
}

function checkItem(it) {
  const errs = [];
  for (const b of (it.bodies || [])) {
    for (const d of (b.doors || [])) {
      const dist = distToPolyOutline(b.poly, d.at);
      if (dist > 0.05) errs.push(`body ${b.id} door off outline by ${dist.toFixed(2)}`);
    }
  }
  for (const r of (it.rooms || [])) {
    for (const d of (r.doors || [])) {
      const dist = distToPolyOutline(r.poly, d.at);
      if (dist > 0.05) errs.push(`room ${r.id} door off outline by ${dist.toFixed(2)}`);
    }
  }
  const inst = S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
  const kinds = new Set();
  for (const B of inst.buildings) {
    const R = B.report || {};
    if ((R.warnings || []).length) errs.push('warnings: ' + R.warnings.join(','));
    if ((R.unreached || []).length) errs.push('unreached: ' + R.unreached.join(','));
  }
  for (const rm of (inst.rooms || [])) kinds.add(rm.kind);
  const res = kinds.has('cottage') || ((kinds.has('living') || kinds.has('kitchen') || kinds.has('hall')) && kinds.has('bedroom'));
  if (!res) errs.push('not a residence: ' + [...kinds].join(','));
  return { ok: errs.length === 0, errs, kinds };
}

const N = +process.argv[2] || 2000;
const keys = new Set();
let dupKeys = 0;

for (const wealth of ['poor', 'middle', 'rich']) {
  let bad = 0, firstErr = '', shopsChecked = 0, shopBad = 0;
  for (let i = 0; i < N; i++) {
    const region = DMOD.REGIONS[i % DMOD.REGIONS.length];
    const H = DMOD.house({ wealth, seed: 910000 + i, region });
    const it = H.interior;
    if (keys.has(it.key)) dupKeys++;
    keys.add(it.key);
    const c = checkItem(it);
    if (!c.ok) { bad++; if (!firstErr) firstErr = `${H.frame.kind}#${H.seed}: ${c.errs.join('; ')}`; }
    const hasShopSlot = Object.values(H.slots).some(id => DMOD.PARTS[id] && DMOD.PARTS[id].shop);
    if (hasShopSlot) { shopsChecked++; if (!c.kinds.has('shop')) shopBad++; }
  }
  T.ok(`${wealth}: all ${N} interiors plan cleanly, doors on outline, reached & residence`, bad === 0, firstErr);
  if (wealth !== 'rich') T.ok(`${wealth}: every shop_front house plans a shop room (${shopsChecked} checked)`, shopsChecked > 0 && shopBad === 0, `shops=${shopsChecked}, bad=${shopBad}`);
}
T.ok('every house interior key is unique across 6,000 houses', dupKeys === 0, dupKeys);

/* negatives */
{
  let good = null;
  for (let s = 1; s < 200; s++) { const it = DMOD.house({ wealth: 'middle', seed: s }).interior; if (it.bodies.length) { good = it; break; } }
  const offDoor = JSON.parse(JSON.stringify(good));
  offDoor.bodies[0].doors[0].at[1] += 2.0;
  T.neg('door 2 m off outline is caught', it => checkItem(it).ok, offDoor, good);

  const noBed = JSON.parse(JSON.stringify(DMOD.house({ wealth: 'rich', seed: 12 }).interior));
  noBed.key += '-nobed';
  noBed.bodies[0].levels = [{ h: 3.2 }];
  noBed.bodies[0].program = ['shop'];
  noBed.rooms = [];
  T.neg('house with neither cottage nor bedroom is refused', it => checkItem(it).ok, noBed, good);

  const hA = DMOD.house({ wealth: 'middle', seed: 44 }), hB = DMOD.house({ wealth: 'middle', seed: 44 }), hC = DMOD.house({ wealth: 'middle', seed: 45 });
  T.neg('two houses sharing one key are caught', p => p[0].interior.key !== p[1].interior.key, [hA, hB], [hA, hC]);
}

T.done();
