#!/usr/bin/env node
/* node settlements/kirstabal/world/lay_lower_villages.js
   [G data] The Lower Lake (Lake Qiblai) shoreline settlements from core/region/data/xan-tune.js (`T.lowerLake`:
   Sekrid, Phisharī, Kāko-Bāgh, Rīd, Shel-Hīru, Krimsan-Grōbh/Timbar, Shāh-Isṭabal, Rāis-Teras, Katal) plus
   Kirstabal's shore hamlet `Jāl` (`ll.hamlet.jal`), placed directly on the real drawn Lake Qiblai shoreline
   sampled by `godot/tools/lower_lake_villages_ground.gd`.

   Every settlement uses verified keys from `godot/data/xanadu-lake/kits/{xanadu,xanadu-garden}.glb` and
   `godot/data/kits/dasri.glb` (with `kits-manifest.json` dimension fallback when `.glb.json` packs are absent):
     - waterfront `xa_quay`, `xa_boatshed`, `xa_fish_racks`, and moored dugouts/launches/barges strictly in wet water (`mask == 1`)
     - trade-specific hero landmarks (`temple`, `cacao`, `fishery`, `reeds`, `timber`, `rice`, `cattle`, `hamlet`,
       `glyptodont` with a level `r=28.5m` cut pad for `XaKimrPueblo`, `stud` mixing Xanadu Crown + tight East Bowl
       Dasri + West/Inland Free Dasri & Royal Stud, and `lacquer` with a level `56x46m` cut pad for `XaLacquerPark`)
     - streets defined before lot placement with strict OBB-vs-way clearance (`overlapsWay`, `way_hits === 0`),
       open `gate`/`garden`/`corral` collider flags, street-facing lot orientations, and collision-free shore lamps
     - deterministic dry lots with strict `mask == 0`, zero overlap, and soft feathered shore-terraced cut grids
       (keeping `mask == 0` in Lake Qiblai, river channels, and near all 4 existing Lower Lake cities).

   Outputs:
     godot/data/lower-lake-survey/lower-villages-laid.json
     godot/data/lower-lake-survey/lower-villages-cut-ground.bin  (concatenated int16 decimetres, 131x131 per village)
*/
'use strict';

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..', '..');
const SURVEY_DIR = path.join(ROOT, 'godot', 'data', 'lower-lake-survey');
const LAKE_KITS = path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits');
const GLOBAL_KITS = path.join(ROOT, 'godot', 'data', 'kits');

const PACK_ORDER = ['xanadu', 'xanadu-garden', 'dasri'];
const PACKS = {};
let MANIFEST = null;
const manifestPath = path.join(GLOBAL_KITS, 'kits-manifest.json');
if (fs.existsSync(manifestPath)) {
  MANIFEST = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
}
for (const kid of PACK_ORDER) {
  const lakeP = path.join(LAKE_KITS, kid + '.glb.json');
  const globP = path.join(GLOBAL_KITS, kid + '.glb.json');
  if (fs.existsSync(lakeP)) {
    PACKS[kid] = JSON.parse(fs.readFileSync(lakeP, 'utf8')).prototypes || {};
  } else if (fs.existsSync(globP)) {
    PACKS[kid] = JSON.parse(fs.readFileSync(globP, 'utf8')).prototypes || {};
  } else if (MANIFEST && MANIFEST.kits && MANIFEST.kits[kid] && MANIFEST.kits[kid].pieces) {
    const out = {};
    const pieces = MANIFEST.kits[kid].pieces;
    for (const [k, info] of Object.entries(pieces)) {
      const nv = Math.max(1, info.variants == null ? 1 : (info.variants | 0));
      for (let vi = 0; vi < nv; vi++) {
        out[k + '#' + vi] = { w: info.w, d: info.d, h: info.h };
      }
    }
    PACKS[kid] = out;
  } else {
    PACKS[kid] = {};
  }
}

const GARDEN_KEYS = new Set(['xa_garden_gate', 'xa_baradari', 'xa_stepped_tank', 'xa_lily_pond', 'xa_screen_wall']);
const GATE_KEYS = new Set(['ds_jabal_bazaar_gate', 'xa_gate', 'xa_palace_gate']);
const STRADDLE_KEYS = new Set(['xa_garden_gate', 'ds_jabal_bazaar_gate', 'xa_gate', 'xa_palace_gate']);

function resolveProto(key, v) {
  const vi = v == null ? 0 : (v | 0);
  for (const kid of PACK_ORDER) {
    const P = PACKS[kid];
    const want = key + '#' + vi;
    if (P[want]) return { kit: kid, key, v: vi, p: P[want] };
    if (P[key + '#0']) return { kit: kid, key, v: 0, p: P[key + '#0'] };
    const alt = Object.keys(P).find(k => k.startsWith(key + '#'));
    if (alt) {
      const parsed = Number(alt.split('#')[1]);
      return { kit: kid, key, v: Number.isFinite(parsed) ? (parsed | 0) : 0, p: P[alt] };
    }
  }
  return null;
}

const r3 = v => Math.round(v * 1000) / 1000;
const smooth = (a, b, x) => {
  const t = Math.max(0, Math.min(1, (x - a) / (b - a)));
  return t * t * (3 - 2 * t);
};

function makeRand(seed) {
  let s = seed >>> 0;
  return () => {
    s = (Math.imul(s, 1664525) + 1013904223) >>> 0;
    return s / 4294967296;
  };
}

// Exact point-to-segment distance squared in XZ
function distPtSegSq(px, pz, ax, az, bx, bz) {
  const dx = bx - ax, dz = bz - az;
  const l2 = dx * dx + dz * dz;
  if (l2 < 1e-8) return (px - ax) * (px - ax) + (pz - az) * (pz - az);
  const t = Math.max(0, Math.min(1, ((px - ax) * dx + (pz - az) * dz) / l2));
  const qx = ax + t * dx, qz = az + t * dz;
  return (px - qx) * (px - qx) + (pz - qz) * (pz - qz);
}

// Exact segment vs oriented bounding box (OBB) clearance check (in XZ, inflated by `margin`)
function segHitsObb(ax, az, bx, bz, cx, cz, hw, hd, ry, margin) {
  const ca = Math.cos(ry), sa = Math.sin(ry);
  // Inverse rotate endpoints into lot-local frame (where local +u = world (+ca, -sa), +v = world (+sa, +ca))
  const toLoc = (wx, wz) => {
    const dx = wx - cx, dz = wz - cz;
    return [dx * ca - dz * sa, dx * sa + dz * ca];
  };
  const [x0, z0] = toLoc(ax, az);
  const [x1, z1] = toLoc(bx, bz);
  const minX = -(hw + margin), maxX = hw + margin;
  const minZ = -(hd + margin), maxZ = hd + margin;
  // Liang-Barsky line-segment vs AABB intersection
  let t0 = 0.0, t1 = 1.0;
  const dx = x1 - x0, dz = z1 - z0;
  const clips = [
    [-dx, x0 - minX],
    [dx, maxX - x0],
    [-dz, z0 - minZ],
    [dz, maxZ - z0],
  ];
  for (const [p, q] of clips) {
    if (Math.abs(p) < 1e-9) {
      if (q < 0) return false;
    } else {
      const r = q / p;
      if (p < 0) {
        if (r > t1) return false;
        if (r > t0) t0 = r;
      } else {
        if (r < t0) return false;
        if (r < t1) t1 = r;
      }
    }
  }
  return t0 <= t1;
}

// Trade-specific landmark blueprints (local x, z, ry; z <= 0 is Lake Qiblai, z > 0 rises inland)
const TRADE_PLANS = {
  temple: { // Sekrid (Red Monastery's village, 800)
    seed: 51101, targetLots: 38,
    landmarks: [
      ['xa_temple', 0, 0, 108, Math.PI],
      ['xa_wayside_shrine', 0, -48, 42, Math.PI],
      ['xa_boatshed', 0, -68, 17, Math.PI],
      ['xa_fish_racks', 0, -42, 20, Math.PI],
      ['xa_granary', 0, 56, 56, Math.PI],
      ['xa_teahouse', 0, 36, 48, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_shops'],
  },
  fishery: { // Phisharī (biggest fishing village, 1,400)
    seed: 51102, targetLots: 62,
    landmarks: [
      ['xa_boatshed', 0, -82, 17, Math.PI],
      ['xa_boatshed', 1, 82, 17, Math.PI],
      ['xa_fish_racks', 0, -52, 20, Math.PI],
      ['xa_fish_racks', 0, 52, 20, Math.PI],
      ['xa_warehouse', 0, -48, 54, Math.PI],
      ['xa_warehouse', 0, 48, 54, Math.PI],
      ['xa_teahouse', 0, -24, 54, Math.PI],
      ['xa_shops', 0, 24, 54, Math.PI],
      ['xa_shop_turk_a', 0, 96, 54, Math.PI],
      ['xa_wayside_shrine', 0, 20, 94, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_mid_c', 'xa_house_turk_a', 'xa_shops'],
  },
  cacao: { // Kāko-Bāgh (cacao garden + fruit, 1,200)
    seed: 51103, targetLots: 50,
    landmarks: [
      ['xa_orchard_plot', 0, -76, 134, Math.PI],
      ['xa_orchard_plot', 0, 76, 134, Math.PI],
      ['xa_farm', 0, 0, 140, Math.PI],
      ['xa_boatshed', 0, -64, 17, Math.PI],
      ['xa_fish_racks', 0, 48, 20, Math.PI],
      ['xa_granary', 0, -34, 54, Math.PI],
      ['xa_warehouse', 0, 42, 54, Math.PI],
      ['xa_teahouse', 0, 20, 92, Math.PI],
      ['xa_wayside_shrine', 0, -20, 92, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_shops'],
  },
  reeds: { // Rīd (reeds & mats, 700)
    seed: 51104, targetLots: 34,
    landmarks: [
      ['xa_mat_shed', 0, -48, 52, Math.PI],
      ['xa_mat_shed', 0, 48, 52, Math.PI],
      ['xa_boatshed', 0, -70, 17, Math.PI],
      ['xa_fish_racks', 0, 46, 20, Math.PI],
      ['xa_warehouse', 0, -34, 94, Math.PI],
      ['xa_teahouse', 0, 24, 52, Math.PI],
      ['xa_wayside_shrine', 0, 24, 92, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_shops'],
  },
  timber: { // Legacy Timbar (timber & sawyers, 700)
    seed: 51105, targetLots: 34,
    landmarks: [
      ['xa_workshop', 0, -44, 54, Math.PI],
      ['xa_workshop', 0, 44, 54, Math.PI],
      ['xa_warehouse', 0, -34, 94, Math.PI],
      ['xa_boatshed', 0, -74, 17, Math.PI],
      ['xa_fish_racks', 0, 52, 20, Math.PI],
      ['xa_smithy', 0, 38, 94, Math.PI],
      ['xa_teahouse', 0, 88, 54, Math.PI],
      ['xa_wayside_shrine', 0, -20, 50, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_shops'],
  },
  rice: { // Rāis-Teras (rice terraces, 1,000)
    seed: 51106, targetLots: 44,
    landmarks: [
      ['xa_farm', 0, -64, 136, Math.PI],
      ['xa_farm', 0, 64, 136, Math.PI],
      ['xa_granary', 0, -34, 54, Math.PI],
      ['xa_watermill', 0, 42, 54, Math.PI],
      ['xa_boatshed', 0, -66, 17, Math.PI],
      ['xa_fish_racks', 0, 48, 20, Math.PI],
      ['xa_teahouse', 0, 22, 92, Math.PI],
      ['xa_wayside_shrine', 0, -20, 92, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_shops'],
  },
  cattle: { // Katal (cattle & dairy, 700)
    seed: 51107, targetLots: 34,
    landmarks: [
      ['xa_corral', 0, -66, 134, Math.PI],
      ['xa_corral', 0, 66, 134, Math.PI],
      ['xa_farmhouse', 0, 0, 136, Math.PI],
      ['xa_dairy', 0, -36, 54, Math.PI],
      ['xa_dairy', 0, 36, 54, Math.PI],
      ['xa_boatshed', 0, -66, 17, Math.PI],
      ['xa_fish_racks', 0, 48, 20, Math.PI],
      ['xa_wayside_shrine', 0, -20, 90, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_shops'],
  },
  hamlet: { // Jāl (Kirstabal's shore hamlet, 150)
    seed: 51108, targetLots: 16,
    landmarks: [
      ['xa_boatshed', 0, -34, 17, Math.PI],
      ['xa_fish_racks', 0, 32, 20, Math.PI],
      ['xa_wayside_shrine', 0, -18, 48, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor'],
  },
  glyptodont: { // Shel-Hīru (Tawn Shel-Hirw: Kimr-descended glyptodont-herding pueblo, 700)
    seed: 51109, targetLots: 28,
    heroPueblo: { kind: 'kimr_xanadu_pueblo', x: 0, z: 98, ry: 0.0, r_out: 25.0, r_in: 14.5, clear_r: 36.0, pad_r: 28.5 },
    landmarks: [
      ['xa_boatshed', 0, -72, 17, Math.PI],
      ['xa_fish_racks', 0, 52, 20, Math.PI],
      ['xa_wayside_shrine', 0, -18, 48, Math.PI],
      ['xa_teahouse', 0, 34, 50, Math.PI],
      ['xa_warehouse', 0, -48, 52, Math.PI],
      ['xa_beast_stable', 0, -82, 72, Math.PI],
      ['xa_beast_stable', 1, 82, 72, Math.PI],
      ['xa_corral', 0, -82, 124, Math.PI],
      ['xa_corral', 1, 82, 124, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_shops'],
  },
  stud: { // Shāh-Isṭabal (mixed Xanadu Crown / East Bowl Dasri / West-Inland Free Dasri & Royal Stud, 2,000)
    seed: 51110, targetLots: 72,
    landmarks: [
      // Waterfront & Crown Forecourt Parade (strictly Xanadu; spine terminates cleanly at z=52 in front of xa_governor!)
      ['xa_boatshed', 0, -96, 17, Math.PI],
      ['xa_boatshed', 1, 96, 17, Math.PI],
      ['xa_fish_racks', 0, -64, 20, Math.PI],
      ['xa_governor', 0, 0, 70, Math.PI],
      ['xa_baradari', 0, -22, 46, Math.PI],
      ['xa_stepped_tank', 0, 22, 46, Math.PI],
      ['xa_temple', 0, -112, 58, Math.PI],
      ['xa_teahouse', 0, -58, 72, Math.PI],
      ['xa_smithy', 0, 56, 72, Math.PI],
      // East Bowl Dasri master-breeders' stone-tower quarter (ds_jabal_bazaar_gate straddles ce at x=84!)
      ['ds_jabal_bazaar_gate', 0, 84, 48, Math.PI],
      ['ds_jabal_rock_palace', 0, 114, 60, Math.PI],
      ['ds_jabal_caravanserai', 0, 114, 106, Math.PI],
      ['ds_jabal_mansion_stepped', 0, 146, 106, Math.PI],
      ['ds_jabal_spice_khan', 0, 66, 106, Math.PI],
      // West & Inland Royal Stud Complex + Free Dasri stockmen's quarter (all ds_vil_* kept on west/paddock side!)
      ['xa_beast_stable', 0, -16, 138, Math.PI],
      ['xa_beast_stable', 1, 18, 138, Math.PI],
      ['xa_beast_stable', 0, -16, 178, Math.PI],
      ['xa_corral', 0, -56, 138, Math.PI],
      ['xa_corral', 1, -56, 178, Math.PI],
      ['xa_corral', 0, 22, 178, Math.PI],
      ['ds_vil_oasis_qasr', 0, -112, 106, Math.PI],
      ['ds_vil_saqiya_well', 0, -64, 106, Math.PI],
      ['ds_vil_saqiya_well', 1, -98, 140, Math.PI],
      ['ds_vil_shade_loggia', 0, -124, 142, Math.PI],
      ['ds_vil_shade_loggia', 1, -98, 176, Math.PI],
    ],
    housingPool: ['xa_mid_a', 'xa_mid_b', 'xa_shops', 'xa_poor_a'],
    housingPoolWaterfront: ['xa_mid_a', 'xa_mid_b', 'xa_shops', 'xa_house_turk_a', 'xa_poor_b'],
    housingPoolEast: ['ds_jabal_house_mid', 'ds_jabal_house_rich', 'ds_jabal_corner_tower', 'ds_jabal_souq_row', 'ds_jabal_bakery', 'ds_jabal_house_poor'],
    housingPoolWest: ['ds_vil_compound', 'ds_vil_house_mid', 'ds_vil_house_elder', 'ds_vil_house_poor', 'xa_mid_b', 'xa_poor_a', 'xa_poor_b', 'xa_andean_poor'],
  },
  lacquer: { // Krimsan-Grōbh (Crimson Grove, formerly Timbar: Lower Lake lacquer center, elaborate temple & panel park, 2,200)
    seed: 51111, targetLots: 66,
    heroPark: { kind: 'lacquer_panel_park', x: 0, z: 96, ry: 0.0, w: 52.0, d: 42.0, clear_r: 36.0, pad_hw: 28.0, pad_hd: 23.0 },
    landmarks: [
      // Waterfront quays, boatsheds & fish racks (strictly north of shore road z=34)
      ['xa_boatshed', 0, -90, 17, Math.PI],
      ['xa_boatshed', 1, 90, 17, Math.PI],
      ['xa_fish_racks', 0, -60, 20, Math.PI],
      ['xa_fish_racks', 0, 60, 20, Math.PI],
      // Protected 3-Beat Axial Precinct: Lakeside Garden Gate -> Lacquer Panel Park -> Temple Precinct
      ['xa_garden_gate', 0, 0, 54, Math.PI],
      ['xa_baradari', 0, -40, 82, Math.PI],
      ['xa_baradari', 1, 40, 82, Math.PI],
      ['xa_stepped_tank', 0, -40, 108, Math.PI],
      ['xa_lily_pond', 0, 40, 108, Math.PI],
      // Elaborate Temple Precinct crowning the town axis south of temple_walk (z=132)
      ['xa_temple_palopo', 0, 0, 160, Math.PI],
      ['xa_stupa', 0, -40, 162, Math.PI],
      ['xa_stupa', 1, 40, 162, Math.PI],
      ['xa_lhakhang', 0, -77, 162, Math.PI],
      ['xa_wheel_house', 0, -22, 143, Math.PI],
      ['xa_wheel_house', 1, 22, 143, Math.PI],
      // West Lacquerers' Yard (asymmetric craft district: all 4 damp-curing works, turning shops & smithy)
      ['xa_lacquer_works', 0, -77, 54, Math.PI],
      ['xa_lacquer_works', 1, -77, 84, Math.PI],
      ['xa_lacquer_works', 0, -118, 56, Math.PI],
      ['xa_lacquer_works', 1, -118, 86, Math.PI],
      ['xa_workshop', 0, -118, 114, Math.PI],
      ['xa_workshop', 1, -77, 114, Math.PI],
      ['xa_smithy', 0, -118, 154, Math.PI],
      // East Guild Wharf & Lacquer Market Quarter (guild warehouses, trade shops, shrine & teahouses)
      ['xa_warehouse', 0, 77, 56, Math.PI],
      ['xa_warehouse', 1, 77, 106, Math.PI],
      ['xa_shops_palopo', 0, 118, 56, Math.PI],
      ['xa_shops_palopo', 1, 77, 152, Math.PI],
      ['xa_wayside_shrine', 0, 114, 106, Math.PI],
      ['xa_teahouse', 0, -36, 52, Math.PI],
      ['xa_teahouse', 1, 36, 52, Math.PI],
    ],
    housingPool: ['xa_mid_a', 'xa_mid_b', 'xa_mid_c', 'xa_mid_d', 'xa_rich_a', 'xa_rich_d', 'xa_andean_mid', 'xa_andean_poor', 'xa_poor_a', 'xa_poor_b', 'xa_house_turk_a', 'xa_shops'],
    housingPoolEast: ['xa_rich_a', 'xa_rich_d', 'xa_mid_a', 'xa_mid_b', 'xa_mid_c', 'xa_house_turk_a', 'xa_shops'],
    housingPoolWest: ['xa_mid_c', 'xa_mid_d', 'xa_andean_mid', 'xa_andean_poor', 'xa_poor_a', 'xa_poor_b', 'xa_shops'],
  },
};

function buildWaysFor(vmeta, isHamlet, isGlypt, isStud, isLacquer, isTown) {
  const ways = [];
  const wHalf = isHamlet ? 75 : (isTown ? 158 : 135);
  ways.push({ id: `ll.${vmeta.key}.shore`, cls: 'main', w: 6, pts: [[-wHalf, 34], [0, 34], [wHalf, 34]] });
  if (isGlypt) {
    // 12-vertex circular ring road (r = 39 m) orbiting XaKimrPueblo (0, 98), linked to shore, paddock tracks & south lane
    const ringPts = [];
    const rr = 39.0, cz = 98.0;
    for (let k = 0; k <= 12; k++) {
      const a = -Math.PI * 0.5 + (k * Math.PI * 2) / 12;
      ringPts.push([r3(Math.cos(a) * rr), r3(cz + Math.sin(a) * rr)]);
    }
    ways.push({ id: `ll.${vmeta.key}.spine`, cls: 'main', w: 5.5, pts: [[0, -2], [0, 34], [0, 68]] });
    ways.push({ id: `ll.${vmeta.key}.ring`, cls: 'main', w: 5.0, pts: ringPts });
    ways.push({ id: `ll.${vmeta.key}.rw`, cls: 'side', w: 4.5, pts: [[-118, 98], [-39, 98]] });
    ways.push({ id: `ll.${vmeta.key}.re`, cls: 'side', w: 4.5, pts: [[39, 98], [118, 98]] });
    ways.push({ id: `ll.${vmeta.key}.south_link`, cls: 'side', w: 4.5, pts: [[0, 137], [0, 152]] });
    ways.push({ id: `ll.${vmeta.key}.back`, cls: 'side', w: 4.5, pts: [[-116, 152], [0, 152], [116, 152]] });
  } else if (isLacquer) {
    // Protected 3-beat axis: shore -> spine through garden_gate -> Lacquer Park -> south ceremonial temple walk -> temple_walk
    ways.push({ id: `ll.${vmeta.key}.spine`, cls: 'main', w: 6.0, pts: [[0, -2], [0, 34], [0, 74]] });
    ways.push({ id: `ll.${vmeta.key}.park_to_temple`, cls: 'main', w: 6.0, pts: [[0, 117], [0, 138]] });
    ways.push({ id: `ll.${vmeta.key}.cw`, cls: 'main', w: 5.0, pts: [[-56, 34], [-56, 194]] });
    ways.push({ id: `ll.${vmeta.key}.ce`, cls: 'main', w: 5.0, pts: [[56, 34], [56, 194]] });
    ways.push({ id: `ll.${vmeta.key}.ow`, cls: 'side', w: 4.5, pts: [[-98, 34], [-98, 194]] });
    ways.push({ id: `ll.${vmeta.key}.oe`, cls: 'side', w: 4.5, pts: [[98, 34], [98, 194]] });
    ways.push({ id: `ll.${vmeta.key}.temple_walk`, cls: 'main', w: 5.5, pts: [[-138, 132], [0, 132], [138, 132]] });
    ways.push({ id: `ll.${vmeta.key}.back`, cls: 'side', w: 4.5, pts: [[-138, 194], [0, 194], [138, 194]] });
  } else if (isStud) {
    // Arrival spine terminates cleanly at Crown forecourt plaza (z = 52) in front of xa_governor (0, 70); flanking avenues carry transit!
    ways.push({ id: `ll.${vmeta.key}.spine`, cls: 'main', w: 6.0, pts: [[0, -2], [0, 34], [0, 52]] });
    ways.push({ id: `ll.${vmeta.key}.plaza_w`, cls: 'main', w: 5.0, pts: [[-36, 34], [-36, 158]] });
    ways.push({ id: `ll.${vmeta.key}.plaza_e`, cls: 'main', w: 5.0, pts: [[36, 34], [36, 158]] });
    ways.push({ id: `ll.${vmeta.key}.mid`, cls: 'main', w: 5.0, pts: [[-wHalf + 12, 88], [0, 88], [wHalf - 12, 88]] });
    ways.push({ id: `ll.${vmeta.key}.back`, cls: 'side', w: 5.0, pts: [[-wHalf + 18, 122], [0, 122], [wHalf - 18, 122]] });
    ways.push({ id: `ll.${vmeta.key}.paddock`, cls: 'side', w: 4.5, pts: [[-wHalf + 24, 158], [0, 158], [wHalf - 24, 158]] });
    ways.push({ id: `ll.${vmeta.key}.cw`, cls: 'side', w: 4.5, pts: [[-84, 34], [-84, 158]] });
    ways.push({ id: `ll.${vmeta.key}.ce`, cls: 'side', w: 4.5, pts: [[84, 34], [84, 158]] });
  } else if (!isHamlet) {
    ways.push({ id: `ll.${vmeta.key}.mid`, cls: 'side', w: 5, pts: [[-wHalf + 15, 74], [0, 74], [wHalf - 15, 74]] });
    ways.push({ id: `ll.${vmeta.key}.back`, cls: 'side', w: 4.5, pts: [[-wHalf + 30, 114], [0, 114], [wHalf - 30, 114]] });
    ways.push({ id: `ll.${vmeta.key}.spine`, cls: 'main', w: 5.5, pts: [[0, -2], [0, 34], [0, 74], [0, 114]] });
    ways.push({ id: `ll.${vmeta.key}.cw`, cls: 'side', w: 4, pts: [[-66, 34], [-66, 114]] });
    ways.push({ id: `ll.${vmeta.key}.ce`, cls: 'side', w: 4, pts: [[66, 34], [66, 114]] });
  } else {
    ways.push({ id: `ll.${vmeta.key}.mid`, cls: 'side', w: 5, pts: [[-wHalf + 15, 74], [0, 74], [wHalf - 15, 74]] });
    ways.push({ id: `ll.${vmeta.key}.spine`, cls: 'side', w: 4.5, pts: [[0, -2], [0, 34], [0, 74]] });
  }
  return { ways, wHalf };
}

function layoutVillage(vmeta, Hraw, maskAt, opts) {
  const cfg = opts || {};
  const HALF = cfg.half == null ? 260 : cfg.half;
  const STEP = cfg.step == null ? 4 : cfg.step;
  const GN = cfg.nx == null ? 131 : cfg.nx;
  const cutOff = cfg.cutOff == null ? 0 : cfg.cutOff;
  const missing = cfg.missing || new Set();

  const plan = TRADE_PLANS[vmeta.trade] || TRADE_PLANS.hamlet;
  const rand = makeRand(plan.seed);
  const pick = arr => arr[Math.floor(rand() * arr.length)];
  const isHamlet = vmeta.trade === 'hamlet';
  const isStud = vmeta.trade === 'stud';
  const isLacquer = vmeta.trade === 'lacquer';
  const isTown = isStud || isLacquer;
  const isGlypt = vmeta.trade === 'glyptodont';

  // Gentle shore-terraced cut grid preserving wet Lake Qiblai (z < 4) & river cells strictly untouched,
  // PLUS a 100% level flat pad under `heroPueblo` or `heroPark` so zero slope buries courtyard/basin floors!
  const cutBin = Buffer.alloc(GN * GN * 2);
  const maxBenchX = isHamlet ? 95 : (isTown ? 165 : 145);
  const maxBenchZ = isHamlet ? 115 : (isTown ? 195 : 165);
  const benchH = (x, z) => {
    const nat = Hraw(x, z);
    if (maskAt(x, z) !== 0 || z <= 8) return nat;
    const wZ = smooth(8, 28, z) * (1 - smooth(maxBenchZ, maxBenchZ + 55, z));
    const wX = 1 - smooth(maxBenchX, maxBenchX + 55, Math.abs(x));
    const wEdge = 1 - smooth(HALF - 55, HALF - 8, Math.max(Math.abs(x), Math.abs(z)));
    const target = 1.8 + Math.max(0, z - 14) * (isTown ? 0.038 : 0.045);
    return nat + (target - nat) * wZ * wX * wEdge * 0.82;
  };
  const puebloPadH = plan.heroPueblo ? benchH(plan.heroPueblo.x, plan.heroPueblo.z) : 0;
  const parkPadH = plan.heroPark ? benchH(plan.heroPark.x, plan.heroPark.z) : 0;

  for (let j = 0; j < GN; j++) {
    const z = -HALF + j * STEP;
    for (let i = 0; i < GN; i++) {
      const x = -HALF + i * STEP;
      let h = benchH(x, z);
      if (maskAt(x, z) === 0 && z > 8) {
        if (plan.heroPueblo) {
          const hp = plan.heroPueblo;
          const pr = hp.pad_r == null ? 28.5 : hp.pad_r;
          const d = Math.hypot(x - hp.x, z - hp.z);
          const pw = 1 - smooth(pr, pr + 10.5, d);
          if (pw > 0) h = h + (puebloPadH - h) * pw;
        }
        if (plan.heroPark) {
          const pk = plan.heroPark;
          const phw = pk.pad_hw == null ? 28.0 : pk.pad_hw;
          const phd = pk.pad_hd == null ? 23.0 : pk.pad_hd;
          const dx = Math.max(0, Math.abs(x - pk.x) - phw);
          const dz = Math.max(0, Math.abs(z - pk.z) - phd);
          const d = Math.hypot(dx, dz);
          const pw = 1 - smooth(0.0, 9.5, d);
          if (pw > 0) h = h + (parkPadH - h) * pw;
        }
      }
      cutBin.writeInt16LE(Math.max(-32767, Math.min(32767, Math.round(h * 10))), (j * GN + i) * 2);
    }
  }
  function Hcut(x, z) {
    const fx = Math.max(0, Math.min(GN - 1.001, (x + HALF) / STEP));
    const fz = Math.max(0, Math.min(GN - 1.001, (z + HALF) / STEP));
    const ix = Math.floor(fx), iz = Math.floor(fz);
    const tx = fx - ix, tz = fz - iz;
    const a = cutBin.readInt16LE((iz * GN + ix) * 2) * 0.1;
    const b = cutBin.readInt16LE((iz * GN + ix + 1) * 2) * 0.1;
    const c = cutBin.readInt16LE(((iz + 1) * GN + ix) * 2) * 0.1;
    const d = cutBin.readInt16LE(((iz + 1) * GN + ix + 1) * 2) * 0.1;
    return (a + (b - a) * tx) * (1 - tz) + (c + (d - c) * tx) * tz;
  }
  function isDrySafe(x, z, r) {
    const rad = r == null ? 9.0 : r;
    if (Math.abs(x) > HALF - 26 - rad || z < 6 + rad * 0.4 || z > HALF - 26 - rad) return false;
    if (maskAt(x, z) !== 0) return false;
    for (const [dx, dz] of [[-rad, 0], [rad, 0], [0, -rad], [0, rad], [-rad * 0.7, -rad * 0.7], [rad * 0.7, -rad * 0.7], [-rad * 0.7, rad * 0.7], [rad * 0.7, rad * 0.7]]) {
      if (maskAt(x + dx, z + dz) !== 0) return false;
    }
    return true;
  }

  // Build street network FIRST so every landmark, house & streetlamp obeys strict road clearance!
  const { ways, wHalf } = buildWaysFor(vmeta, isHamlet, isGlypt, isStud, isLacquer, isTown);

  function overlapsWay(x, z, w, d, ry, pad) {
    const marginExtra = pad == null ? 1.2 : pad;
    const hw = w * 0.5, hd = d * 0.5;
    for (const way of ways) {
      const margin = way.w * 0.5 + marginExtra;
      const pts = way.pts;
      for (let k = 1; k < pts.length; k++) {
        if (segHitsObb(pts[k - 1][0], pts[k - 1][1], pts[k][0], pts[k][1], x, z, hw, hd, ry, margin)) {
          return true;
        }
      }
    }
    return false;
  }

  const lots = [];
  const boats = [];
  const lamps = [];
  const occupied = [];

  // Reserve central hero plazas (Kimr pueblo or Public Lacquer-Panel Park) before placing any kit lots
  let heroPueblo = null;
  if (plan.heroPueblo) {
    const hp = plan.heroPueblo;
    occupied.push({ x: hp.x, z: hp.z, r: hp.clear_r });
    heroPueblo = {
      kind: hp.kind,
      x: r3(hp.x),
      y: r3(Hcut(hp.x, hp.z)),
      z: r3(hp.z),
      ry: r3(hp.ry),
      r_out: hp.r_out,
      r_in: hp.r_in,
      clear_r: hp.clear_r,
    };
  }
  let heroPark = null;
  if (plan.heroPark) {
    const pk = plan.heroPark;
    occupied.push({ x: pk.x, z: pk.z, hw: pk.w * 0.5 + 2.0, hd: pk.d * 0.5 + 2.0 });
    heroPark = {
      kind: pk.kind,
      x: r3(pk.x),
      y: r3(Hcut(pk.x, pk.z)),
      z: r3(pk.z),
      ry: r3(pk.ry),
      w: pk.w,
      d: pk.d,
      clear_r: pk.clear_r,
    };
  }

  function overlaps(x, z, w, d) {
    const r = Math.hypot(w, d) * 0.44;
    const hw = w * 0.5, hd = d * 0.5;
    for (const o of occupied) {
      if (o.hw != null && o.hd != null) {
        if (Math.abs(x - o.x) < hw + o.hw + 0.9 && Math.abs(z - o.z) < hd + o.hd + 0.9) return true;
      } else if (Math.hypot(x - o.x, z - o.z) < r + o.r + 0.9) {
        return true;
      }
    }
    return false;
  }

  function pushLot(key, v, x, z, ry, yOpt, extra) {
    const res = resolveProto(key, v);
    if (!res) { missing.add(key); return null; }
    const isWater = !!(extra && extra.water);
    const gy = Hcut(x, z);
    const y = yOpt != null ? yOpt : gy;
    const w = r3(res.p.w == null ? 10 : res.p.w);
    const d = r3(res.p.d == null ? 10 : res.p.d);
    const h = r3(res.p.h == null ? 6 : res.p.h);
    const flags = {};
    if (GARDEN_KEYS.has(res.key)) flags.garden = true;
    if (GATE_KEYS.has(res.key)) flags.gate = true;
    if (res.key === 'xa_corral') flags.corral = true;
    const rec = Object.assign({
      id: (extra && extra.id) || `ll.${vmeta.key}.${lots.length}`,
      kit: res.kit, key: res.key, v: res.v,
      x: r3(x), y: r3(y), z: r3(z), ry: r3(ry),
      w, d, h,
      base: r3(Math.min(y, gy) - (isWater ? 5.5 : 2.0)),
    }, flags, extra || {});
    lots.push(rec);
    if (!isWater) occupied.push({ x, z, r: Math.hypot(w, d) * 0.44 });
    return rec;
  }

  // 1. Waterfront quay at shore edge (z = -6..-12, facing north -z out onto Lake Qiblai)
  pushLot('xa_quay', 0, 0, -4, Math.PI, 0, { id: `ll.${vmeta.key}.quay`, kind: 'quay', water: true, base: -6.0 });
  if (vmeta.trade === 'fishery' || isTown) {
    const qx = isTown ? 42 : 38;
    pushLot('xa_quay', 0, -qx, -4, Math.PI, 0, { id: `ll.${vmeta.key}.quay.w`, kind: 'quay', water: true, base: -6.0 });
    pushLot('xa_quay', 0, qx, -4, Math.PI, 0, { id: `ll.${vmeta.key}.quay.e`, kind: 'quay', water: true, base: -6.0 });
  }

  // 2. Moored boats strictly in wet water (mask == 1)
  const launchZ = { temple: -38, rice: -42 }[vmeta.trade] || -32;
  const boatDefs = (vmeta.trade === 'fishery' || isTown)
    ? [['xa_launch', 0, -18, -32, 0.3], ['xa_lake_barge', 1, 22, -38, -0.2], ['xa_dugout', 0, -48, -26, 0.5], ['xa_dugout', 0, -36, -24, 0.1], ['xa_dugout', 0, 44, -26, -0.4]]
    : isHamlet
      ? [['xa_dugout', 0, -12, -26, 0.2], ['xa_dugout', 0, 12, -26, -0.2]]
      : [['xa_launch', 0, 0, launchZ, 0.0], ['xa_dugout', 0, -24, -26, 0.25], ['xa_dugout', 0, 26, -26, -0.25]];
  for (const [bk, bv, bx, bz, bry] of boatDefs) {
    if (maskAt(bx, bz) === 1) {
      const bres = resolveProto(bk, bv);
      if (bres) {
        boats.push({
          kit: bres.kit, key: bres.key, v: bres.v,
          x: r3(bx), y: 0.08, z: r3(bz), ry: r3(bry),
          w: r3(bres.p.w == null ? 4 : bres.p.w),
          d: r3(bres.p.d == null ? 10 : bres.p.d),
          h: r3(bres.p.h == null ? 3 : bres.p.h),
        });
      }
    }
  }

  // 3. Trade-specific landmarks (strictly dry, zero overlap, zero way collisions except straddling gates!)
  for (let li = 0; li < plan.landmarks.length; li++) {
    const [key, v, tx, tz, ry] = plan.landmarks[li];
    const res = resolveProto(key, v);
    if (!res) { missing.add(key); continue; }
    const pw = res.p.w == null ? 10 : res.p.w;
    const pd = res.p.d == null ? 10 : res.p.d;
    const pad = Math.min(18, Math.max(pw, pd) * 0.36);
    const isShorePiece = (key === 'xa_boatshed' || key === 'xa_fish_racks');
    const isStraddle = STRADDLE_KEYS.has(key);
    let placedLm = false;
    for (let dz = 0; dz <= 60; dz += 6) {
      for (const dx of [0, -10, 10, -20, 20, -30, 30]) {
        const cx = tx + dx, cz = tz + dz;
        if (isShorePiece) {
          if (maskAt(cx, cz) !== 0) continue;
        } else {
          if (!isDrySafe(cx, cz, pad)) continue;
        }
        if (overlaps(cx, cz, pw, pd)) continue;
        if (!isStraddle && overlapsWay(cx, cz, pw, pd, ry, 1.0)) continue;
        pushLot(key, v, cx, cz, ry, null, { id: `ll.${vmeta.key}.lm.${li}`, kind: 'landmark' });
        placedLm = true;
        break;
      }
      if (placedLm) break;
    }
  }

  // 4. Street-aligned housing rows (every row faces its nearest street, strictly obeys overlapsWay!)
  const rows = isHamlet
    ? [
        [52, -62, 62, 22, Math.PI],
        [92, -52, 52, 22, Math.PI],
      ]
    : isGlypt
      ? [
          [19, -126, 126, 22, 0],         // faces south toward shore road (z=34)
          [50, -124, 124, 21, Math.PI],   // faces north toward shore road (z=34)
          [82, -126, 126, 21, 0],         // faces south toward radial tracks (z=98)
          [116, -124, 124, 21, Math.PI],  // faces north toward radial tracks (z=98)
          [138, -118, 118, 20, 0],        // faces south toward back lane (z=152)
          [168, -112, 112, 20, Math.PI],  // faces north toward back lane (z=152)
        ]
      : isStud
        ? [
            // Dedicated tight East Bowl Dasri stone-tower rows (step 12-13 m, x = 52..156)
            [52, 52, 156, 13, Math.PI],
            [74, 52, 156, 12, 0],
            [106, 52, 156, 13, Math.PI],
            [138, 52, 156, 13, Math.PI],
            [176, 52, 156, 14, Math.PI],
            // Waterfront Xanadu row (strictly north of shore road z=34, Xanadu pool only!)
            [18, -152, 152, 20, 0, 'waterfront'],
            // West & Central rows facing their adjacent streets (`34`, `88`, `122`, `158`)
            [50, -166, 42, 17, Math.PI],
            [74, -166, -42, 17, 0],
            [106, -166, 42, 17, Math.PI],
            [140, -166, 42, 17, Math.PI],
            [176, -160, 42, 18, Math.PI],
            [202, -152, 148, 18, Math.PI],
          ]
        : isLacquer
          ? [
              [18, -156, 156, 18, 0],         // faces south toward shore road (z=34)
              [52, -176, 176, 14, Math.PI],   // faces north toward shore road (z=34)
              [84, -176, 176, 14, Math.PI],   // faces west/east craft & wharf lanes
              [114, -176, 176, 14, 0],        // faces south toward temple_walk (z=132)
              [150, -174, 174, 14, Math.PI],  // faces north toward temple_walk (z=132)
              [178, -168, 168, 14, 0],        // faces south toward back road (z=194)
              [212, -160, 160, 15, Math.PI],  // faces north toward back road (z=194)
            ]
          : [
              [18, -120, 120, 24, 0],
              [52, -124, 124, 21, Math.PI],
              [92, -120, 120, 21, Math.PI],
              [132, -108, 108, 22, Math.PI],
              [164, -96, 96, 22, Math.PI],
            ];

  let housed = 0;
  for (const rowSpec of rows) {
    const rz = rowSpec[0], x0 = rowSpec[1], x1 = rowSpec[2], step = rowSpec[3], ry = rowSpec[4], tag = rowSpec[5];
    for (let x = x0; x <= x1; x += step) {
      if (housed >= plan.targetLots) break;
      if (Math.abs(x) < 12 && rz < 140) continue; // keep central ceremonial axis open
      let pool = plan.housingPool;
      if (tag === 'waterfront' && plan.housingPoolWaterfront) {
        pool = plan.housingPoolWaterfront;
      } else if (isStud && rz <= 104 && Math.abs(x) <= 44) {
        pool = plan.housingPool; // keep central Crown corridor strictly Xanadu!
      } else if (plan.housingPoolEast && x >= (isStud ? 48 : 48)) {
        pool = plan.housingPoolEast;
      } else if (plan.housingPoolWest && x <= (isStud ? -18 : -48)) {
        pool = plan.housingPoolWest;
      }
      const key = pick(pool);
      const res = resolveProto(key, Math.floor(rand() * 2));
      if (!res) continue;
      const pw = res.p.w == null ? 10 : res.p.w;
      const pd = res.p.d == null ? 10 : res.p.d;
      const pad = Math.max(pw, pd) * 0.42;
      if (!isDrySafe(x, rz, pad)) continue;
      if (overlaps(x, rz, pw, pd)) continue;
      if (overlapsWay(x, rz, pw, pd, ry, 1.1)) continue;
      pushLot(key, Math.floor(rand() * 2), x, rz, ry, null, { id: `ll.${vmeta.key}.h.${housed}`, kind: 'lot' });
      housed++;
    }
  }

  // 5. Shore lamps along road verge (z = 30.2, strictly outside every lot footprint!)
  for (let x = -wHalf + 20; x <= wHalf - 20; x += 34) {
    if (Math.abs(x) < 7) continue;
    if (maskAt(x, 30.2) !== 0) continue;
    if (overlaps(x, 30.2, 1.6, 1.6)) continue;
    lamps.push({ x: r3(x), z: 30.2, ry: 0 });
  }

  let wetHits = 0;
  let wayHits = 0;
  let lampHits = 0;
  for (const L of lots) {
    if (L.water) continue;
    if (maskAt(L.x, L.z) === 1) wetHits++;
    if (!STRADDLE_KEYS.has(L.key) && overlapsWay(L.x, L.z, L.w, L.d, L.ry, 0.0)) wayHits++;
  }
  for (const lp of lamps) {
    for (const L of lots) {
      if (L.water) continue;
      if (Math.abs(lp.x - L.x) < L.w * 0.5 + 0.5 && Math.abs(lp.z - L.z) < L.d * 0.5 + 0.5) lampHits++;
    }
  }

  const out = {
    key: vmeta.key,
    id: vmeta.id,
    name: vmeta.name,
    pop: vmeta.pop,
    trade: vmeta.trade,
    frame: {
      origin_sphere: vmeta.origin_sphere,
      rot_rad: vmeta.rot_rad,
      datum_m: vmeta.datum_m,
      half: HALF,
      step: STEP,
      nx: GN,
      nz: GN,
      cut_offset: cutOff,
      city_dist_m: vmeta.city_dist_m,
      centre: [0, isHamlet ? 50 : (isTown ? 95 : 75)],
    },
    counts: { lots: lots.length, boats: boats.length, ways: ways.length, lamps: lamps.length, wet_hits: wetHits, way_hits: wayHits, lamp_hits: lampHits },
    lots, boats, ways, lamps,
  };
  if (heroPueblo) out.hero_pueblo = heroPueblo;
  if (heroPark) out.hero_park = heroPark;
  return { village: out, cutBin, wetHits, wayHits, lampHits };
}

function runCli() {
  const gPath = path.join(SURVEY_DIR, 'lower-villages-ground.json');
  const hPath = path.join(SURVEY_DIR, 'lower-villages-ground.bin');
  const mPath = path.join(SURVEY_DIR, 'lower-villages-mask.bin');
  const G = JSON.parse(fs.readFileSync(gPath, 'utf8'));
  const HB = fs.readFileSync(hPath);
  const MB = fs.readFileSync(mPath);

  const HALF = G.half; // 260
  const STEP = G.step; // 4
  const GN = G.nx;     // 131
  const MSTEP = G.mask_step; // 8
  const MN = G.mask_nx;      // 66

  const outVillages = [];
  const cutBufs = [];
  const globalMissing = new Set();
  let totalLots = 0, totalBoats = 0, totalWetHits = 0, totalWayHits = 0;

  for (const vmeta of G.villages) {
    const hOff = vmeta.h_offset;
    const mOff = vmeta.m_offset;
    const gIdx = (ix, iz) => {
      const cx = Math.max(0, Math.min(GN - 1, ix));
      const cz = Math.max(0, Math.min(GN - 1, iz));
      const q = HB.readInt16LE(hOff + (cz * GN + cx) * 2);
      return q === -32768 ? 0 : q * 0.1;
    };
    const Hraw = (x, z) => {
      const fx = (x + HALF) / STEP;
      const fz = (z + HALF) / STEP;
      const ix = Math.floor(fx), iz = Math.floor(fz);
      if (ix < 0 || iz < 0 || ix >= GN - 1 || iz >= GN - 1) return gIdx(ix, iz);
      const tx = fx - ix, tz = fz - iz;
      return (gIdx(ix, iz) * (1 - tx) + gIdx(ix + 1, iz) * tx) * (1 - tz) +
             (gIdx(ix, iz + 1) * (1 - tx) + gIdx(ix + 1, iz + 1) * tx) * tz;
    };
    const maskAt = (x, z) => {
      const ix = Math.max(0, Math.min(MN - 1, Math.round((x + HALF) / MSTEP)));
      const iz = Math.max(0, Math.min(MN - 1, Math.round((z + HALF) / MSTEP)));
      return MB[mOff + iz * MN + ix];
    };

    const cutOff = cutBufs.reduce((a, b) => a + b.length, 0);
    const res = layoutVillage(vmeta, Hraw, maskAt, { half: HALF, step: STEP, nx: GN, cutOff, missing: globalMissing });
    cutBufs.push(res.cutBin);
    outVillages.push(res.village);
    totalLots += res.village.counts.lots;
    totalBoats += res.village.counts.boats;
    totalWetHits += res.wetHits;
    totalWayHits += res.wayHits;
    console.log(`VILLAGE ${vmeta.key.padEnd(14)} trade=${vmeta.trade.padEnd(10)} lots=${String(res.village.counts.lots).padStart(2)} boats=${res.village.counts.boats} ways=${res.village.counts.ways} lamps=${res.village.counts.lamps} wet_hits=${res.wetHits} way_hits=${res.wayHits} city_dist=${vmeta.city_dist_m}m`);
  }

  if (globalMissing.size > 0) {
    throw new Error('LOWER VILLAGES MISSING KEYS: ' + [...globalMissing].join(', '));
  }
  if (totalWetHits > 0) {
    throw new Error('LOWER VILLAGES WET HITS: ' + totalWetHits);
  }
  if (totalWayHits > 0) {
    throw new Error('LOWER VILLAGES WAY HITS: ' + totalWayHits);
  }

  fs.writeFileSync(path.join(SURVEY_DIR, 'lower-villages-cut-ground.bin'), Buffer.concat(cutBufs));
  fs.writeFileSync(path.join(SURVEY_DIR, 'lower-villages-laid.json'), JSON.stringify({
    format: 'krator-lower-lake-villages-laid',
    datum_m: G.datum_m,
    count: outVillages.length,
    total_lots: totalLots,
    total_boats: totalBoats,
    wet_hits: totalWetHits,
    way_hits: totalWayHits,
    villages: outVillages,
  }) + '\n');
  console.log(`LOWER VILLAGES TOTAL: count=${outVillages.length} lots=${totalLots} boats=${totalBoats} wet_hits=${totalWetHits} way_hits=${totalWayHits} missing=[]`);
}

if (require.main === module) {
  runCli();
} else {
  module.exports = { TRADE_PLANS, PACK_ORDER, PACKS, GARDEN_KEYS, GATE_KEYS, STRADDLE_KEYS, resolveProto, layoutVillage };
}
