#!/usr/bin/env node
/* Warden cliff-pueblo KPUEBLO reach & furnishing test on tools/ktest.js.
   Plans & furnishes 400 seeds per standing (1,200 cliff-pueblos):
     - every KPUEBLO check passes (terraces, reach, doors, cells, furniture);
     - every catalog key in WD_FURN exists in ['kimr', 'generic', 'generic-goods'];
     - overhang clears ladder poles (site.yB > P.bounds.h + 1.9);
     - T.neg negative. */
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
const WD = require(path.join(__dirname, '..', 'extra', '88p-wd-mod-record.js'));

const N = +process.argv[2] || 400;

let fjs = '';
for (const py of ['python', 'python3']) {
  try {
    fjs = cp.execFileSync(py, [
      '-c',
      'import sys; sys.path.insert(0, sys.argv[1]); import furniture_bundle; sys.stdout.buffer.write(furniture_bundle.bundle(["kimr","generic","generic-goods"], tex=False).encode("utf-8"))',
      path.join(ROOT, 'kits', 'catalog')
    ], { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) {}
}
const hasKey = k => fjs.indexOf("'" + k + "'") >= 0 || k.indexOf('generic_poor_') === 0;

for (const standing of WD.STANDINGS) {
  const bad = [];
  for (let i = 0; i < N; i++) {
    const H = WD.house({ standing, seed: 820013 * i + 23, cliffDrawn: i % 4 !== 0, id: `wdix-${standing}-${i}` });
    const built = WD.planOf(H), P = built.plan, St = built.site;
    const C = KPUEBLO.checkAll(P);
    const failed = Object.keys(C).filter(k => !C[k].ok);
    if ((failed.length || P.errors.length) && bad.length < 5) bad.push(`${H.id}: ${failed.concat(P.errors).join(',')}`);
    if (St.yB <= P.bounds.h + 1.9 && bad.length < 5) bad.push(`${H.id}: overhang ${St.yB} <= ${P.bounds.h + 1.9}`);
    if (!(P.furniture && P.furniture.length >= P.rooms.length) && bad.length < 5) bad.push(`${H.id}: sparse ${P.furniture && P.furniture.length}/${P.rooms.length}`);
    for (const fp of (P.furniture || [])) {
      if (!hasKey(fp.key) && bad.length < 5) bad.push(`missing ${fp.key}`);
    }
  }
  T.ok(`${standing}: all ${N} cliff-pueblos pass KPUEBLO reach/overhang/furnishing checks`, bad.length === 0, bad.join(' | '));
}

const B0 = WD.planOf(WD.house({ standing: 'alcove', seed: 77 })).plan;
const Bbad = JSON.parse(JSON.stringify(B0));
Object.defineProperty(Bbad, 'byId', { value: KPUEBLO.link(Bbad.cells), enumerable: false });
const fc = Bbad.cells.find(c => c.row === 0);
if (fc) fc.storeys = 9;
T.neg('front cliff cell taller than cell behind fails terrace check',
  p => KPUEBLO.check.terraces(p).ok,
  Bbad, B0
);

T.done();
