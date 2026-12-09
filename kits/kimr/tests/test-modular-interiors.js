#!/usr/bin/env node
/* Kimr modular pueblo interiors & KPUEBLO reach/furnishing test on tools/ktest.js.
   Plans & furnishes 400 seeds per standing (1,200 full pueblos):
     - every KPUEBLO check passes (terraces, reach, doors, cells, furniture: inside room, clear of hatch & door, zero overlap);
     - every catalog key placed exists in krator-master-furniture-kimr.js and is strictly culture === 'kimr' (zero metal);
     - specialized Mask House (mask) and pottery/mealing (pottery) chambers roll and furnish cleanly;
     - T.neg negatives. */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
require(path.join(ROOT, 'core', 'space', '20-core-space.js'));
global.KSPACE = globalThis.KSPACE;
for (const f of ['10-pueblo-plan.js', '20-pueblo-access.js', '30-pueblo-court.js', '40-pueblo-rooms.js']) {
  require(path.join(ROOT, 'core', 'pueblo', f));
}
global.KPUEBLO = globalThis.KPUEBLO;
const KM = require(path.join(__dirname, '..', 'extra', '88p-km-mod-record.js'));

const N = +process.argv[2] || 400;

/* Load krator-master-furniture-kimr.js through furniture_bundle(tex=False) with minimal THREE stub */
global.THREE = { Vector3: function () {}, Matrix4: function () {}, Color: function () {} };
let fjs = null;
for (const py of ['python', 'python3']) {
  try {
    fjs = cp.execFileSync(py, [
      '-c',
      'import sys; sys.path.insert(0, sys.argv[1]); import furniture_bundle; sys.stdout.buffer.write(furniture_bundle.bundle(["kimr"], tex=False).encode("utf-8"))',
      path.join(ROOT, 'kits', 'catalog')
    ], { encoding: 'utf8', maxBuffer: 32 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) {}
}
const FURN_BY_KEY = {};
if (fjs) {
  /* Parse keys directly if runtime touches full THREE */
  const re = /key:\s*'([^']+)'[\s\S]*?culture:\s*'([^']+)'/g;
  let m;
  while ((m = re.exec(fjs))) FURN_BY_KEY[m[1]] = m[2];
}
T.ok('loaded Kimr zero-metal catalog keys (22 expected)', Object.keys(FURN_BY_KEY).length >= 22, Object.keys(FURN_BY_KEY).length);

let maskCount = 0, potteryCount = 0, roundFurnCount = 0;
for (const standing of KM.STANDINGS) {
  const bad = [], badKey = [];
  for (let i = 0; i < N; i++) {
    const H = KM.house({ standing, seed: 710017 * i + 31, plinth: i % 4 !== 0, id: `ix-${standing}-${i}` });
    const built = KM.planOf(H), P = built.plan, St = built.site;
    const C = KPUEBLO.checkAll(P);
    const failed = Object.keys(C).filter(k => !C[k].ok);
    if ((failed.length || P.errors.length) && bad.length < 5) bad.push(`${H.id}: ${failed.concat(P.errors).join(',')}`);
    if (!(P.furniture && P.furniture.length >= P.rooms.length) && bad.length < 5) bad.push(`${H.id}: sparse furniture ${P.furniture && P.furniture.length}/${P.rooms.length}`);
    for (const fp of (P.furniture || []).concat(St.roundFurn || [])) {
      if (FURN_BY_KEY[fp.key] !== 'kimr' && badKey.length < 5) badKey.push(fp.key);
    }
    if (St.maskRoom) maskCount++;
    if (St.potteryRoom) potteryCount++;
    if (St.roundFurn && St.roundFurn.length >= 4) roundFurnCount++;
  }
  T.ok(`${standing}: all ${N} pueblos pass KPUEBLO reach/terrace/furniture checks with 100% zero-metal Kimr pieces`,
    !bad.length && !badKey.length, bad.concat(badKey).join(' | '));
}

T.ok('specialized Mask House and pottery/mealing chambers roll and furnish', maskCount > 100 && potteryCount > 100, `mask=${maskCount}, pottery=${potteryCount}`);
T.ok('sunken glyptodont-shell Rawnd furnishes cleanly', roundFurnCount > 200, roundFurnCount);

/* Negative: raised front room breaks KPUEBLO.check.terraces */
const B0 = KM.planOf(KM.house({ standing: 'haws', seed: 99 })).plan;
const Bbad = JSON.parse(JSON.stringify(B0));
Object.defineProperty(Bbad, 'byId', { value: KPUEBLO.link(Bbad.cells), enumerable: false });
const fc = Bbad.cells.find(c => c.row === 0);
if (fc) fc.storeys = 9;
T.neg('front cell taller than cell behind fails terrace invariant',
  p => KPUEBLO.check.terraces(p).ok,
  Bbad, B0
);

T.done();
