#!/usr/bin/env node
/**
 * Export all 20 Erehwon Lake Towns + Grēt-Āil (great-isle / Order of the Azure Dream)
 * into godot/data/xanadu-lake/towns.json for godot/xanadu_lake_town.tscn (R1).
 *
 *   node settlements/xanadu-lake/tools/export_godot_lake_towns.js
 */
'use strict';

const fs = require('fs');
const path = require('path');
const vm = require('vm');

const ROOT = path.resolve(__dirname, '..', '..', '..');
const OUT_DIR = path.join(ROOT, 'godot', 'data', 'xanadu-lake');
fs.mkdirSync(OUT_DIR, { recursive: true });

const tuneCode = fs.readFileSync(path.join(ROOT, 'core', 'region', 'data', 'xan-tune.js'), 'utf8');
const specsCode = fs.readFileSync(path.join(ROOT, 'settlements', 'xanadu-lake', 'targets', 'town', '89zl-xl-specs.js'), 'utf8');
const fitCode = fs.readFileSync(path.join(ROOT, 'settlements', 'xanadu-lake', 'targets', 'town', '89zm-xl-fit.js'), 'utf8');

const ctx = { XL: {}, Math, Number, String, Array, Object, Boolean };
vm.runInNewContext(tuneCode, ctx);
vm.runInNewContext(specsCode, ctx);
vm.runInNewContext(fitCode, ctx);

const tuneByKey = {};
for (const row of ctx.XAN_TUNE.lake) {
  tuneByKey[row.key] = { key: row.key, name: row.name, bearing: row.brg, px: [row.px, row.py], pop: row.people, trade: row.make, prov: row.prov };
}
const islandByKey = {};
for (const row of (ctx.XAN_TUNE.islands || [])) {
  islandByKey[row.key] = row;
}

const towns = [];
const allUsedXanadu = new Set();
const allUsedCitadel = new Set();

function recordKey(k) {
  if (k === 'xa_timber_yard') allUsedCitadel.add(k);
  else allUsedXanadu.add(k);
}

for (const key of Object.keys(ctx.XL.SPECS)) {
  const sp = ctx.XL.SPECS[key];
  const fit = ctx.XL.FIT[key] || {};
  const tn = tuneByKey[key] || { key, name: key, bearing: sp.bearing || 180, px: fit.px || [845, 1504], pop: 1800, trade: {}, prov: 'p1' };

  const landmarks = (sp.landmarks || []).map(l => {
    recordKey(l.key);
    return { id: l.id, key: l.key, at: l.at || 'shore', q: l.q || null };
  });
  const works = (sp.works || []).map(w => {
    recordKey(w.key);
    return { key: w.key, n: Number(w.n || 1), at: w.at || 'shore' };
  });

  towns.push({
    key,
    name: tn.name,
    subtitle: sp.notes ? String(sp.notes).split('.')[0] : `${tn.name} on Lake Erehwon`,
    px: tn.px,
    pop: tn.pop,
    prov: tn.prov,
    level_m: Number(fit.level || -520.0),
    bearing_deg: Number(fit.bearing !== undefined ? fit.bearing : (sp.bearing || 180)),
    shore: sp.shore || fit.coast || 'sand',
    rise_m: Number((sp.wall && sp.wall.rise) || 510),
    benches: Number((sp.wall && sp.wall.benches) || 2),
    prof: fit.prof || {
      d: [-800, -400, -150, -40, 0, 30, 120, 260, 440, 660, 900, 1300],
      y: [-60, -32, -14, -4, 0, 3.2, 12.0, 26.0, 44.0, 64.0, 92.0, 140.0],
    },
    craft: sp.craft || { dugouts: 30, launches: 2, barges: 1 },
    stalls: Number(sp.stalls || 10),
    wealth: sp.wealth || [0.55, 0.35, 0.10],
    ruins: sp.ruins || null,
    trade: tn.trade || {},
    quarters: sp.quarters || [],
    landmarks,
    works,
    layout: {
      half: Number((sp.layout && sp.layout.half) || 470),
      road: Number((sp.layout && sp.layout.road) || 26),
      rows: (sp.layout && sp.layout.rows) || [26, 92, 158, 224, 290],
      benches: (sp.layout && sp.layout.benches) || [[410, 520], [600, 710]],
      stream: (sp.layout && sp.layout.stream) || null,
    },
    is_monastery: false,
  });
}

// Add #21: Grēt-Āil (great-isle — Head Monastery of the Order of the Azure Dream)
const giTune = islandByKey['great-isle'] || { px: 846.075, py: 1508.493, people: 304 };
const giLandmarks = [
  { id: 'wharf', key: 'xa_harbour_quay', at: 'shore' },
  { id: 'ghat', key: 'xa_ghat', at: 'shore' },
  { id: 'boatshed', key: 'xa_boatshed', at: 'shore' },
  { id: 'monastery', key: 'xa_monastery', at: 'bench' },
  { id: 'temple', key: 'xa_temple', at: 'slope' },
];
const giWorks = [
  { key: 'xa_fish_racks', n: 6, at: 'shore' },
  { key: 'xa_boatshed', n: 2, at: 'shore' },
  { key: 'xa_wayside_shrine', n: 3, at: 'bench' },
  { key: 'xa_teahouse', n: 1, at: 'slope' },
];
for (const l of giLandmarks) recordKey(l.key);
for (const w of giWorks) recordKey(w.key);

towns.push({
  key: 'great-isle',
  name: 'Grēt-Āil',
  subtitle: 'Head Monastery of the Order of the Azure Dream · South-Shore Cove facing Erehwon',
  px: [846.075, 1508.493],
  pop: 900,
  monastery_pop: 300,
  village_pop: 600,
  cots: 256,
  prov: 'p1',
  level_m: -520.0,
  bearing_deg: 195.0,
  shore: 'cove',
  rise_m: 300,
  benches: 2,
  prof: {
    d: [-800, -400, -150, -40, 0, 28, 95, 185, 295, 430, 620, 950],
    y: [-70, -38, -16, -4.5, 0, 2.8, 12.0, 28.0, 52.0, 74.0, 122.0, 195.0],
  },
  craft: { dugouts: 36, launches: 2, barges: 2 },
  stalls: 4,
  wealth: [0.65, 0.25, 0.10],
  ruins: null,
  trade: giTune.trade || { fish: 45000 },
  quarters: [
    { id: 'wharf', role: 'harbour', share: 0.20, at: 'shore' },
    { id: 'villages', role: 'residential', share: 0.65, at: 'slope' },
    { id: 'hall', role: 'monastery', share: 0.15, at: 'bench' },
  ],
  landmarks: giLandmarks,
  works: giWorks,
  layout: {
    half: 420,
    road: 24,
    rows: [26, 86, 148, 212],
    benches: [[310, 420], [500, 620]],
    stream: null,
  },
  is_monastery: true,
});

// Add standard housing & workshop keys shared by the procedural builder
for (const hk of [
  'xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor',
  'xa_mid_a', 'xa_mid_b', 'xa_mid_c', 'xa_house_turk_a', 'xa_house_turk_b', 'xa_andean_mid',
  'xa_rich_a', 'xa_rich_b', 'xa_rich_c', 'xa_andean_rich',
  'xa_ruin_s', 'xa_ruin_m', 'xa_shops', 'xa_temple', 'xa_governor', 'xa_quay', 'xa_ghat',
]) {
  recordKey(hk);
}

const out = {
  format: 'krator-xanadu-lake-towns',
  version: 1,
  count: towns.length,
  lake_level_m: -520.0,
  xanadu_keys: [...allUsedXanadu].sort(),
  citadel_keys: [...allUsedCitadel].sort(),
  towns,
};

fs.writeFileSync(path.join(OUT_DIR, 'towns.json'), JSON.stringify(out, null, 2), 'utf8');
console.log(`Exported ${towns.length} towns -> ${path.join(OUT_DIR, 'towns.json')}`);
console.log('xanadu keys:', out.xanadu_keys.join(','));
console.log('citadel keys:', out.citadel_keys.join(','));
