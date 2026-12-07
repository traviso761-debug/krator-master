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

const ctx = vm.createContext({ console, Math, Object, Array, Number, String, Boolean, JSON, Date, Set, Map, Float32Array, Float64Array, Int32Array, Uint32Array });
ctx.globalThis = ctx;
ctx.window = ctx;

loadInCtx(ctx, 'core/rand/08-core-rand.js');
const simDir = path.join(ROOT, 'core', 'simulation');
for (const f of fs.readdirSync(simDir).sort()) {
  if (/^77-sim-.*\.js$/.test(f)) loadInCtx(ctx, 'core/simulation/' + f);
}
loadInCtx(ctx, 'core/region/00-region-core.js');
loadInCtx(ctx, 'core/region/50-region-valley.js');
loadInCtx(ctx, 'core/region/data/vrivolci-tune.js');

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

const T = ctx.VRIVOLCI_TUNE;
const C = T.census();

/* 1. Canonical census & chloroplast Giant diet ratio */
const censusValid = c =>
  c && c.polityTotal === 7750 &&
  c.greaterTallwalls === 3000 &&
  c.bySim['stallwalls01'] === 1720 &&
  c.bySim['tallwalls.vrinemeton'] === 420 &&
  c.bySim['tallwalls.undergate'] === 360 &&
  c.bySim['tallwalls.veilbasin'] === 500 &&
  c.giants >= 3000 && c.freedmen >= 4000;

check(
  'vrivolci-census',
  censusValid(C) && !censusValid({ polityTotal: 5000, greaterTallwalls: 3000, bySim: {} }) && !censusValid({ polityTotal: 7750, greaterTallwalls: 1800, bySim: {} }),
  `polity=${C.polityTotal}, Greater Tallwalls=${C.greaterTallwalls} (giants=${C.giants}, freedmen=${C.freedmen})`
);

const grainRatio = T.diet.giant.grain / T.diet.freedman.grain;
check(
  'chloroplast-giant-diet',
  grainRatio > 1.45 && grainRatio < 1.85 && T.sanctuaryEmbargo.includes('saltpeter') && T.sanctuaryEmbargo.includes('blades'),
  `Giant/freedman grain ratio=${grainRatio.toFixed(2)}x (chloroplast-moderated <2.6x), embargo=${T.sanctuaryEmbargo.join(',')}`
);

/* 2. Run 30 simulated days in H.simValley */
const H = { TUNE: { sim: {} } };
ctx.KREGION.use(H);
ctx.KREGION.install(H);
const spec = T.valley();
const S = H.simValley(spec);
for (let d = 0; d < 30; d++) H.valleyRun(1440, 60);
const books = H.valleyBooks();

const ug = books.towns['tallwalls.undergate'];
const tw = books.towns['stallwalls01'];
const vn = books.towns['tallwalls.vrinemeton'];
const vb = books.towns['tallwalls.veilbasin'];

check(
  'sim-30d-clean',
  S.problems.length === 0 && books && Object.keys(books.towns).length === 9,
  `problems=${S.problems.length}, settlements=${Object.keys(books.towns).length}`
);

check(
  'captured-biogel-hormone-vats',
  vn && (vn.made.biogel_hormone || 0) > 400 && T.sanctuaryEmbargo.includes('biogel_hormone') && (T.diet.giant.biogel_hormone || 0) > 0,
  `30d Vrinemeton Genepriest biogel_hormone=${Math.round(vn.made.biogel_hormone || 0)} kg (embargoed=${T.sanctuaryEmbargo.includes('biogel_hormone')})`
);

check(
  'undergate-saltpeter-and-blades',
  ug && (ug.made.saltpeter || 0) > 12000 && (ug.made.blades || 0) > 5,
  `30d Undergate made saltpeter=${Math.round(ug.made.saltpeter || 0)} kg, blades=${(ug.made.blades || 0).toFixed(1)}`
);

check(
  'tallwalls-salt-and-whiskey',
  tw && (tw.made.salt || 0) > 15000 && (tw.made.whiskey || 0) > 1000 && vb && (vb.made.grain || 0) > 15000,
  `30d Tallwalls salt=${Math.round(tw.made.salt || 0)} kg, whiskey=${Math.round(tw.made.whiskey || 0)} kg, Veil Basin rice=${Math.round(vb.made.grain || 0)} kg`
);

/* 3. Zero starvation across all 7 inhabited precincts over 30 days */
const inhabited = T.places.map(p => p.id);
const starvedAny = inhabited.filter(id => {
  const h = S.hungry[id] || {};
  return Object.values(h).some(v => v > 0);
});
check(
  'zero-hunger-30d',
  starvedAny.length === 0,
  starvedAny.length ? ('hungry: ' + starvedAny.join(',')) : 'all 7 Vrivolci & freedmen precincts 100% fed over 30 days'
);

console.log(`\nSummary: ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
