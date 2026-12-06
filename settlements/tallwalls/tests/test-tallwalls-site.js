#!/usr/bin/env node
'use strict';

const fs = require('fs');
const path = require('path');
const vm = require('vm');

const ROOT = path.resolve(__dirname, '..', '..', '..');

function loadInCtx(ctx, rel) {
  const full = path.join(ROOT, ...rel.split('/'));
  vm.runInContext(fs.readFileSync(full, 'utf8'), ctx, { filename: rel });
}

const ctx = vm.createContext({
  console, Math, Object, Array, Number, String, Boolean, JSON, Date, Set, Map,
  Float32Array, Float64Array, Int32Array, Uint32Array, Uint16Array, Uint8Array, Int8Array
});
ctx.globalThis = ctx;
ctx.window = ctx;

loadInCtx(ctx, 'core/rand/08-core-rand.js');
loadInCtx(ctx, 'core/space/20-core-space.js');
loadInCtx(ctx, 'core/city/cavern/10-city-cavern.js');
loadInCtx(ctx, 'core/terrain/39-core-cavern.js');
loadInCtx(ctx, 'core/cavelight/10-core-cavelight.js');
loadInCtx(ctx, 'settlements/tallwalls/src/39t-tw-model.js');
loadInCtx(ctx, 'settlements/tallwalls/src/40-tw-ground.js');
loadInCtx(ctx, 'settlements/tallwalls/src/41-tw-city.js');
loadInCtx(ctx, 'settlements/tallwalls/src/42-tw-cavern.js');

let pass = 0, fail = 0;
function check(name, ok, detail) {
  if (ok) {
    pass++;
    console.log('PASS', name, '-', detail);
  } else {
    fail++;
    console.error('FAIL', name, '-', detail);
  }
}

const TW = ctx.TW;
const H = ctx.tallwallsH;
const C = ctx.TW_CITY.get();
const U = ctx.TW_CAVERN.get();

/* 1. Great Veil relief (~494 m drop) & Kipuka Vrinemeton crest (~522..526 m) */
const hBasin = H(0, -540);
const hLip = H(0, -392);
const hCrest = H(0, 56);
check(
  'great-veil-and-kipuka-relief',
  hBasin < -6.0 && hLip > 495 && hCrest > 518 && hCrest < 535,
  `Veil Basin bed=${hBasin.toFixed(1)} m, Cliff Prow=${hLip.toFixed(1)} m, Vrinemeton crest=${hCrest.toFixed(1)} m (+${Math.round(hCrest + TW.DATUM)} m ASL)`
);

/* 2. Cataract Switchback Road engineered grade <= 7.8% */
let maxSwGrade = 0;
for (let i = 1; i < TW.SWITCHBACK.length; i++) {
  const a = TW.SWITCHBACK[i - 1], b = TW.SWITCHBACK[i];
  const run = Math.hypot(b[0] - a[0], b[1] - a[1]);
  const g = Math.abs(b[2] - a[2]) / Math.max(1, run);
  if (g > maxSwGrade) maxSwGrade = g;
}
check(
  'switchback-grade',
  maxSwGrade > 0.05 && maxSwGrade <= 0.078,
  `max Cataract Switchback segment grade=${(maxSwGrade * 100).toFixed(2)}% (<= 7.8%)`
);

/* 3. Zero OBB overlaps among non-bridge surface lots */
const surfLots = C.lots.filter(b => b.key !== 'vr_rille_arch_bridge');
let overlaps = 0;
for (let i = 0; i < surfLots.length; i++) {
  for (let j = i + 1; j < surfLots.length; j++) {
    if (ctx.TW_CITY.obbOverlap(surfLots[i].obb, surfLots[j].obb, 0.2)) {
      overlaps++;
    }
  }
}
check('zero-surface-overlaps', overlaps === 0, `checked ${surfLots.length} surface lots, overlaps=${overlaps}`);

/* 4. Dual-scale wards + Captured Biogel & Genepriest Sanctuary on Vrinemeton & Undergate */
const allLots = C.lots.concat(U.lots);
const biogelLots = allLots.filter(b => b.key === 'vr_captured_biogel_sanctuary');
const giantLots = allLots.filter(b => !b.vacant && b.minDoorH >= 4.2);
const freedmanLots = allLots.filter(b => !b.vacant && b.scaleClass === 'freedman' && b.minDoorH >= 2.0);
check(
  'dual-scale-and-biogel-sanctuaries',
  biogelLots.length >= 2 && giantLots.length >= 45 && freedmanLots.length >= 40,
  `biogel sanctuaries=${biogelLots.length} (Vrinemeton + Undergate), Giant/dual lots=${giantLots.length}, freedman-only lots=${freedmanLots.length}`
);

/* 5. Undergate KCITY.cavern audit + KCAVERN chunks & fast meshAll + KCAVELIGHT warm lamps & skylight */
const tMesh0 = Date.now();
const caveChunks = U.sdc ? U.sdc.meshAll() : [];
const meshMs = Date.now() - tMesh0;
const caveTris = caveChunks.reduce((s, c) => s + (c && c.idx ? c.idx.length / 3 : 0), 0);
const coldCaveLights = ctx.KCAVELIGHT.all().filter(l => /^#00|^#2|^#3.*ff$/i.test(l.colour));
check(
  'undergate-cavern-audit',
  U.audit.ok && U.sdc && U.sdc.chunks.length >= 20 && caveTris >= 5000 && meshMs < 5000 && ctx.KCAVELIGHT.openings().length === 2 && coldCaveLights.length === 0,
  `KCITY.cavern audit ok=${U.audit.ok} (problems=${U.audit.problems.length}), KCAVERN chunks=${U.sdc ? U.sdc.chunks.length : 0}, tris=${Math.round(caveTris)}, meshMs=${meshMs} ms, warm lamps=${ctx.KCAVELIGHT.all().length}`
);

/* 6. Exact Greater Tallwalls 3,000 census across the 4 precincts */
const bySim = {};
let totalPop = 0;
for (const b of allLots) {
  if (b.vacant) continue;
  bySim[b.simId] = (bySim[b.simId] || 0) + (b.people || 0);
  totalPop += (b.people || 0);
}
check(
  'greater-tallwalls-3000-census',
  totalPop === 3000 &&
  bySim['stallwalls01'] === 1720 &&
  bySim['tallwalls.vrinemeton'] === 420 &&
  bySim['tallwalls.undergate'] === 360 &&
  bySim['tallwalls.veilbasin'] === 500,
  `total=${totalPop} (stallwalls01=${bySim['stallwalls01']}, vrinemeton=${bySim['tallwalls.vrinemeton']}, undergate=${bySim['tallwalls.undergate']}, veilbasin=${bySim['tallwalls.veilbasin']})`
);

console.log(`\nSummary: ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
