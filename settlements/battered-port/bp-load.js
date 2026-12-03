// The loader shared by bake_bp.js, bake_bp_sim.js and test-bp-town.js (Guari's shape, settlements/guari/gu-load.js): core/rand,
// core/space, core/tags, core/world's WRELIEF and WMICRO v2, core/city sealed in one closure as build.py and
// tests/test-battered-port.js seal it, and Bè-tõ-pò's [G data] fragments (PORT.md): 28 BP_MIPVAR, 40 BP_SITE, 42 BP_TRADES,
// 42 BP_TUNE, 45 BP_CITY, 48 BP_EXILE. The ground is BP_SITE.bareGround, the closed form the Godot ground bake samples
// (tools/sample_site.js), so every lot stands on the ground Godot draws. 55-bp-hoists-fleet.js is [draw]: its fleet's
// records are read out of its source text (fleetSpec), never by running it. withSim() adds core/simulation and 60-bp-sim.js.
// The eternian kit's pieces: kits/kits-manifest.json (eternian) and godot/data/kits/eternian.glb.json when it is there.
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..');
global.window = global;
const rd = f => fs.readFileSync(path.join(ROOT, f), 'utf8');
const load = f => vm.runInThisContext(rd(f), {filename: f});
['core/rand/08-core-rand.js', 'core/space/20-core-space.js', 'core/tags/50-core-tags.js', 'core/tags/52-core-tags-vocab.js',
 'core/world/43-world-relief.js', 'core/world/43m-world-micro.js'].forEach(load);
/* core/city sealed as build.py seals it (the same files, the same order), KCITY.lib as the test exposes it */
{
  const files = ['10-city-core.js', '12-city-index.js', '15-city-ground.js', '20-city-plan.js', '25-city-site.js',
    '31-city-steps-b.js', '32-city-steps-c.js', '33-city-strategies.js', '40-city-kcity.js'];
  let body = '';
  for (const f of files) { body += rd('core/city/' + f) + '\n'; if (f === '10-city-core.js') body += 'globalThis.KCITY = KCITY;\n'; }
  vm.runInThisContext('var KCITY = (function(window){\n' + body +
    '\nKCITY.lib = { SL: SL, OCC: OCC, Raster: Raster, V: V, obb: obb, obbCorners: obbCorners, inPoly: inPoly, plan: function(){ return PLAN; } };\n' +
    'return KCITY;\n})(Object.create(window));\n', {filename: 'kcity-bundle.js'});
}
const BP = 'settlements/battered-port/src/';
['28-bp-mipvar.js', '40-bp-cinder-site.js', '42-bp-trades.js', '42-bp-tune.js', '45-bp-city-steps.js', '48-bp-exile-dress.js'].forEach(f => load(BP + f));
const G = vm.runInThisContext('({BP_MIPVAR, BP_SITE, BP_TRADES, BP_KIT_DIMS, BP_DISTRICT_POOLS, BP_TUNE, BP_CITY, BP_EXILE, KRAND, KSPACE, WMICRO})');

/* the fleet's records: 55-bp-hoists-fleet.js's fleetSpec literal (pure data inside a [draw] fragment), evaluated alone */
function fleetSpec() {
  const src = rd(BP + '55-bp-hoists-fleet.js');
  const m = src.match(/const fleetSpec = (\[[\s\S]*?\n  \]);/);
  if (!m) throw new Error('55-bp-hoists-fleet.js: fleetSpec not found');
  return vm.runInNewContext('(' + m[1] + ')');
}

/* the eternian kit: the manifest's boxes, and the Godot pack's prototypes (eternian.glb.json) when the pack is there */
const MAN = JSON.parse(rd('kits/kits-manifest.json').replace(/^﻿/, '')).kits;
const KITMAN = (MAN.eternian && MAN.eternian.pieces) || {};
const GLB_CANDIDATES = [path.join(ROOT, 'godot', 'data', 'kits', 'eternian.glb.json'),
  path.join(ROOT, '..', 'krator-integration-2', 'godot', 'data', 'kits', 'eternian.glb.json')];
function glbKeys() {
  for (const f of GLB_CANDIDATES) if (fs.existsSync(f)) {
    const j = JSON.parse(fs.readFileSync(f, 'utf8'));
    const keys = {};
    for (const p of Object.values(j.prototypes)) if (!keys[p.key]) keys[p.key] = {w: p.w, d: p.d, h: p.h, node: p.node};
    return {file: f, keys};
  }
  return null;
}

/* sim: core/simulation (the files build.py takes) and 60-bp-sim.js */
let simLoaded = false;
function withSim() {
  if (!simLoaded) {
    ['77-sim-0-core.js', '77-sim-1-world.js', '77-sim-2-places.js', '77-sim-3-actors.js', '77-sim-4-nav.js', '77-sim-5-motion.js',
     '77-sim-5r-routes.js', '77-sim-6-economy.js', '77-sim-6-items.js', '77-sim-6-needs.js', '77-sim-6-population.js',
     '77-sim-6-trade.js', '77-sim-7-stocks.js', '77-sim-8-export.js'].forEach(f => load('core/simulation/' + f));
    load(BP + '60-bp-sim.js');
    simLoaded = true;
  }
  return vm.runInThisContext('({SIM, BP_SIM, BP_SMUGGLER_ROUTES})');
}

module.exports = Object.assign({ROOT, rd, fleetSpec, KITMAN, glbKeys, withSim, plans: o => G.BP_CITY.buildPlans(Object.assign({fresh: true}, o || {}))}, G);

if (require.main === module) {
  const t0 = Date.now(), P = module.exports.plans();
  const by = {};
  for (const l of P.lots) by[l.district] = (by[l.district] ?? 0) + 1;
  console.log('Bè-tõ-pò in ' + (Date.now() - t0) + ' ms: ' + P.lots.length + ' lots (' + P.rimLots.length + ' rim, ' + P.coveLots.length +
    ' cove), ' + P.constructionLots.length + ' building sites; ' + JSON.stringify(by));
}
