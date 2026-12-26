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

/* MC3: each town laid as the page lays it (targets/town/89zq-xl-plan.js through tools/xl_node.js), so Godot draws the page's
   lots: key (a modular lot's menu entry <key>~<tag>, kits/xanadu/mod-menu.json) and v per lot, the Orders' temples with their
   Order, and the page's ground as a height grid (godot/data/xanadu-lake/ground/<key>.f32, float32 metres over the lake's level,
   GROUND_N x GROUND_N at GROUND_CELL m, row-major in z) so every lot stands where the page stands it.
   The frame: Godot's is the page's turned half a turn about the vertical (x' = -x, z' = -z, ry' = ry + PI): the lake toward -Z,
   the slope toward +Z, as xanadu_lake_town.gd draws it; a turn, not a mirror, so the houses keep their hand. */
const XLN = require('./xl_node.js');
const GROUND_CELL = 10, GROUND_HALF = 2000,   /* 2000: the furthest lots stand 1.18 km out (Sēkrid-Rībhar), the open world's town cut eases out past them */
  GROUND_N = GROUND_HALF * 2 / GROUND_CELL + 1;
const GROUND_DIR = path.join(OUT_DIR, 'ground');
fs.mkdirSync(GROUND_DIR, { recursive: true });
const KIT_OF = k => (k === 'xa_timber_yard' ? 'xanadu-citadel' : /^xa_atl_/.test(k) ? 'xanadu-atitlan' : /^xa_temple_(town|chapel)$/.test(k) ? 'xanadu-temples' : 'xanadu');
const r3 = v => Math.round(v * 1000) / 1000;
function layTown(key) {
  const T = XLN.run(key), lots = [];
  for (const p of T.place) {
    const kit = KIT_OF(p.key), gk = p.gkey || p.key;
    recordKey(gk, kit);
    const L = { id: p.id, kit, key: gk, v: p.v | 0, x: r3(-p.x), z: r3(-p.z), ry: r3((p.ry || 0) + Math.PI), y: r3(p.o && p.o.y != null ? p.o.y : 0),
      w: r3(p.w), d: r3(p.d), h: r3(p.h == null ? 8 : p.h), kind: p.kind };
    if (p.wealth) L.wealth = p.wealth;
    if (p.quarter) L.quarter = p.quarter;
    if (p.mural) L.mural = p.mural;
    if (p.hid) L.hid = p.hid;
    /* a temple: the pack holds xa_temple_<tier>#0..7 with no Order's dress yet (the temple menu by Order is MC9's second half),\n       so the lot takes the entry of its Order's spoke (v = the Order's index) and says so: Godot draws one plan an Order, undressed */
    if (p.order) { L.order = p.order; L.seed = p.o.seed; L.v = XMODCITY.ORDERS.indexOf(p.order); L.order_dress = false; }
    if (p.approx) L.approx = true;
    /* an Atitlan house: its slope form and where its walls stop (godot/xsphere/xs_lake_plinths.gd stands a plinth only below that) */
    if (p.base != null) { L.base = r3(p.base); L.form = p.form; L.frame = p.frame; L.drop = p.drop; }
    /* a regular house or work in a terrace run (89zq xlTerraceLots): its run order, canonical downhill yaw, podium width and offset,
       so the run's bays share joints in one stepped retaining wall (xsphere/xs_lake_plinths.gd) */
    if (p.pod) { L.terrace = p.terrace; L.tord = p.tord; L.pw = r3(p.pod.w); L.pdu = r3(p.pod.du); }
    if (p.pry != null) L.pry = r3(p.pry + Math.PI);
    if (p.water) L.water = true;
    if (gk === 'xa_quay') L.y = 0;   /* its origin is its waterline (godot/xanadu/xa_shore.gd); the page sets its deck by it */
    if (p.ruin) L.ruin = true;
    if (p.key === 'xa_bridge' || p.key === 'xa_river_span') L.bridge = true;
    lots.push(L);
  }
  const buf = new Float32Array(GROUND_N * GROUND_N);
  for (let j = 0; j < GROUND_N; j++) for (let i = 0; i < GROUND_N; i++) {
    const gx = -GROUND_HALF + i * GROUND_CELL, gz = -GROUND_HALF + j * GROUND_CELL;
    buf[j * GROUND_N + i] = xlH(key, -gx, -gz);
  }
  fs.writeFileSync(path.join(GROUND_DIR, key + '.f32'), Buffer.from(buf.buffer));
  /* the town's ways (the shore road, the side roads up the slope, the lanes along each bench), in Godot's frame (a half-turn:
     -x, -z), preserving bends and sampling every 2.5 m so curved avenues and T-junctions stay smooth (EsTown.build_streets) */
  const ways = (T.ways || []).map(w => { const out = []; let last = null;
    w.pts.forEach((p, i) => {
      const q = [-p[0], -p[1]];
      let keep = (i === 0 || i === w.pts.length - 1 || !last || Math.hypot(q[0] - last[0], q[1] - last[1]) >= 2.5);
      if (!keep && i > 0 && i + 1 < w.pts.length) {
        const pn = [-w.pts[i + 1][0], -w.pts[i + 1][1]];
        const ax = q[0] - last[0], az = q[1] - last[1], bx = pn[0] - q[0], bz = pn[1] - q[1];
        const la = Math.hypot(ax, az), lb = Math.hypot(bx, bz);
        if (la > 0.1 && lb > 0.1 && (ax * bx + az * bz) / (la * lb) < 0.994) keep = true;
      }
      if (keep) { out.push([+q[0].toFixed(2), +q[1].toFixed(2)]); last = q; }
    });
    return { cls: w.cls, w: w.w, tag: w.tag || '', pts: out }; }).filter(w => w.pts.length >= 2);
  /* the page's frame in the world (89zp xlWorldFrame): world = the pin + Ry(rot)(page - centre), heights the page's + level;
     the lots and ways above are the page's turned a half-turn (-x, -z), so the open world's mount (godot/xsphere/xs_lake_mount.gd)
     turns them back first */
  const WF = xlWorldFrame(key);
  /* fit: the ground the page's was fitted to (tools/fit_lake_town.py --ground xs01: the open world's, which then lays the page's
     ground round the town, krator/xa_region_ground.gd's town cut; 'region': core/world's region, not the open world's) */
  const frame = { rot: WF.rot, centre: WF.centre, level: WF.y0, fit: (XL.FIT[key] && XL.FIT[key].ground) || 'region' };
  return { lots, ways, frame, temple: T.temple || null, census: { houses: T.census.houses, people: T.census.people, hh: T.census.hh },
    ground: { file: 'res://data/xanadu-lake/ground/' + key + '.f32', n: GROUND_N, cell: GROUND_CELL, half: GROUND_HALF } };
}

const towns = [];
const allUsedXanadu = new Set();
const allUsedTemples = new Set();
const allUsedCitadel = new Set();

function recordKey(k, kit) {
  if (kit === 'xanadu-temples') allUsedTemples.add(k);
  else if (k === 'xa_timber_yard') allUsedCitadel.add(k);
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

  const laid = layTown(key);
  towns.push({
    key,
    name: tn.name,
    lots: laid.lots,
    ways: laid.ways,
    frame: laid.frame,
    ground: laid.ground,
    temple: laid.temple,
    census: laid.census,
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
      /* in Godot's frame (half a turn from the page's): the stream's x and drift change sign */
      stream: (sp.layout && sp.layout.stream) ? Object.assign({}, sp.layout.stream, { x: -sp.layout.stream.x, drift: -(sp.layout.stream.drift == null ? 0 : sp.layout.stream.drift) }) : null,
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
  temple_keys: [...allUsedTemples].sort(),
  towns,
};

fs.writeFileSync(path.join(OUT_DIR, 'towns.json'), JSON.stringify(out, null, 2), 'utf8');
console.log(`Exported ${towns.length} towns -> ${path.join(OUT_DIR, 'towns.json')}`);
console.log('xanadu keys:', out.xanadu_keys.join(','));
console.log('citadel keys:', out.citadel_keys.join(','));
