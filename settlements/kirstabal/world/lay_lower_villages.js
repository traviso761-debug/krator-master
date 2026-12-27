#!/usr/bin/env node
/* node settlements/kirstabal/world/lay_lower_villages.js
   [G data] The 7 remaining Lower Lake (Lake Qiblai) fishing villages from core/region/data/xan-tune.js (`T.lowerLake`)
   plus Kirstabal's shore hamlet `Jāl` (`ll.hamlet.jal`), placed directly on the real drawn Lake Qiblai shoreline
   sampled by `godot/tools/lower_lake_villages_ground.gd`.

   Every village uses ONLY verified keys from `godot/data/xanadu-lake/kits/{xanadu,xanadu-garden}.glb`, with:
     - waterfront `xa_quay`, `xa_boatshed`, `xa_fish_racks`, and moored dugouts/launches strictly in wet water (`mask == 1`)
     - trade-specific hero landmarks (`temple`, `cacao`, `fishery`, `reeds`, `timber`, `rice`, `cattle`, `hamlet`)
     - paved shore road + 2-3 inland contour lanes + cross lanes + streetlamps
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

const PACK_ORDER = ['xanadu', 'xanadu-garden'];
const PACKS = {};
for (const kid of PACK_ORDER) {
  const p = path.join(LAKE_KITS, kid + '.glb.json');
  PACKS[kid] = fs.existsSync(p) ? (JSON.parse(fs.readFileSync(p, 'utf8')).prototypes || {}) : {};
}

function resolveProto(key, v = 0) {
  for (const kid of PACK_ORDER) {
    const P = PACKS[kid];
    const want = key + '#' + (v | 0);
    if (P[want]) return { kit: kid, key, v: v | 0, p: P[want] };
    if (P[key + '#0']) return { kit: kid, key, v: 0, p: P[key + '#0'] };
    const alt = Object.keys(P).find(k => k.startsWith(key + '#'));
    if (alt) return { kit: kid, key, v: +alt.split('#')[1] || 0, p: P[alt] };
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

// Trade-specific landmark blueprints (local x, z, ry; z <= 0 is Lake Qiblai, z > 0 rises inland)
const TRADE_PLANS = {
  temple: { // Sekrid (Red Monastery's village, 800)
    seed: 51101, targetLots: 38,
    landmarks: [
      ['xa_temple', 0, 0, 108, Math.PI],
      ['xa_wayside_shrine', 0, -48, 42, Math.PI],
      ['xa_boatshed', 0, -68, 22, Math.PI],
      ['xa_fish_racks', 0, -42, 24, Math.PI],
      ['xa_granary', 0, 56, 56, Math.PI],
      ['xa_teahouse', 0, 36, 40, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_shops'],
  },
  fishery: { // Phisharī (biggest village, 1,400)
    seed: 51102, targetLots: 62,
    landmarks: [
      ['xa_boatshed', 0, -82, 20, Math.PI],
      ['xa_boatshed', 1, 82, 20, Math.PI],
      ['xa_fish_racks', 0, -52, 22, Math.PI],
      ['xa_fish_racks', 0, 52, 22, Math.PI],
      ['xa_warehouse', 0, -58, 56, Math.PI],
      ['xa_warehouse', 0, 62, 56, Math.PI],
      ['xa_teahouse', 0, 0, 54, Math.PI],
      ['xa_shops', 0, -24, 54, Math.PI],
      ['xa_shop_turk_a', 0, 26, 54, Math.PI],
      ['xa_wayside_shrine', 0, 0, 96, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_mid_c', 'xa_house_turk_a', 'xa_shops'],
  },
  cacao: { // Kāko-Bāgh (cacao garden + fruit, 1,200)
    seed: 51103, targetLots: 50,
    landmarks: [
      ['xa_orchard_plot', 0, -76, 118, Math.PI],
      ['xa_orchard_plot', 0, 76, 118, Math.PI],
      ['xa_farm', 0, 0, 128, Math.PI],
      ['xa_boatshed', 0, -64, 22, Math.PI],
      ['xa_fish_racks', 0, 48, 22, Math.PI],
      ['xa_granary', 0, -34, 56, Math.PI],
      ['xa_warehouse', 0, 42, 58, Math.PI],
      ['xa_teahouse', 0, 0, 52, Math.PI],
      ['xa_wayside_shrine', 0, 0, 88, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_shops'],
  },
  reeds: { // Rīd (reeds & mats, 700)
    seed: 51104, targetLots: 34,
    landmarks: [
      ['xa_mat_shed', 0, -54, 48, Math.PI],
      ['xa_mat_shed', 0, 54, 48, Math.PI],
      ['xa_boatshed', 0, -70, 22, Math.PI],
      ['xa_fish_racks', 0, 46, 22, Math.PI],
      ['xa_warehouse', 0, 0, 76, Math.PI],
      ['xa_teahouse', 0, -24, 72, Math.PI],
      ['xa_wayside_shrine', 0, 24, 72, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_shops'],
  },
  timber: { // Timbar (timber & sawyers, 700)
    seed: 51105, targetLots: 34,
    landmarks: [
      ['xa_workshop', 0, -56, 56, Math.PI],
      ['xa_workshop', 0, 56, 56, Math.PI],
      ['xa_warehouse', 0, 0, 86, Math.PI],
      ['xa_boatshed', 0, -74, 22, Math.PI],
      ['xa_fish_racks', 0, 52, 22, Math.PI],
      ['xa_smithy', 0, -48, 92, Math.PI],
      ['xa_teahouse', 0, 42, 92, Math.PI],
      ['xa_wayside_shrine', 0, 0, 50, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_shops'],
  },
  rice: { // Rāis-Teras (rice terraces, 1,000)
    seed: 51106, targetLots: 44,
    landmarks: [
      ['xa_farm', 0, -64, 124, Math.PI],
      ['xa_farm', 0, 64, 124, Math.PI],
      ['xa_granary', 0, -34, 56, Math.PI],
      ['xa_watermill', 0, 42, 58, Math.PI],
      ['xa_boatshed', 0, -66, 22, Math.PI],
      ['xa_fish_racks', 0, 48, 22, Math.PI],
      ['xa_teahouse', 0, 0, 54, Math.PI],
      ['xa_wayside_shrine', 0, 0, 86, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_shops'],
  },
  cattle: { // Katal (cattle & dairy, 700)
    seed: 51107, targetLots: 34,
    landmarks: [
      ['xa_corral', 0, -66, 118, Math.PI],
      ['xa_corral', 0, 66, 118, Math.PI],
      ['xa_farmhouse', 0, 0, 120, Math.PI],
      ['xa_dairy', 0, -36, 56, Math.PI],
      ['xa_dairy', 0, 36, 56, Math.PI],
      ['xa_boatshed', 0, -66, 22, Math.PI],
      ['xa_fish_racks', 0, 48, 22, Math.PI],
      ['xa_wayside_shrine', 0, 0, 50, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b', 'xa_shops'],
  },
  hamlet: { // Jāl (Kirstabal's shore hamlet, 150)
    seed: 51108, targetLots: 16,
    landmarks: [
      ['xa_boatshed', 0, -34, 22, Math.PI],
      ['xa_fish_racks', 0, 32, 22, Math.PI],
      ['xa_wayside_shrine', 0, 0, 44, Math.PI],
    ],
    housingPool: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor'],
  },
};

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
let totalLots = 0, totalBoats = 0, totalWetHits = 0;

for (const vmeta of G.villages) {
  const plan = TRADE_PLANS[vmeta.trade] || TRADE_PLANS.hamlet;
  const rand = makeRand(plan.seed);
  const pick = arr => arr[Math.floor(rand() * arr.length)];
  const hOff = vmeta.h_offset;
  const mOff = vmeta.m_offset;

  function gIdx(ix, iz) {
    const cx = Math.max(0, Math.min(GN - 1, ix));
    const cz = Math.max(0, Math.min(GN - 1, iz));
    const q = HB.readInt16LE(hOff + (cz * GN + cx) * 2);
    return q === -32768 ? 0 : q * 0.1;
  }
  function Hraw(x, z) {
    const fx = (x + HALF) / STEP;
    const fz = (z + HALF) / STEP;
    const ix = Math.floor(fx), iz = Math.floor(fz);
    if (ix < 0 || iz < 0 || ix >= GN - 1 || iz >= GN - 1) return gIdx(ix, iz);
    const tx = fx - ix, tz = fz - iz;
    return (gIdx(ix, iz) * (1 - tx) + gIdx(ix + 1, iz) * tx) * (1 - tz) +
           (gIdx(ix, iz + 1) * (1 - tx) + gIdx(ix + 1, iz + 1) * tx) * tz;
  }
  function maskAt(x, z) {
    const ix = Math.max(0, Math.min(MN - 1, Math.round((x + HALF) / MSTEP)));
    const iz = Math.max(0, Math.min(MN - 1, Math.round((z + HALF) / MSTEP)));
    return MB[mOff + iz * MN + ix];
  }
  function isDrySafe(x, z, r = 9.0) {
    if (Math.abs(x) > HALF - 26 - r || z < 6 + r * 0.4 || z > HALF - 26 - r) return false;
    if (maskAt(x, z) !== 0) return false;
    for (const [dx, dz] of [[-r, 0], [r, 0], [0, -r], [0, r], [-r * 0.7, -r * 0.7], [r * 0.7, -r * 0.7], [-r * 0.7, r * 0.7], [r * 0.7, r * 0.7]]) {
      if (maskAt(x + dx, z + dz) !== 0) return false;
    }
    return true;
  }

  // Gentle shore-terraced cut grid preserving wet Lake Qiblai (z < 4) & river cells strictly untouched!
  const cutBin = Buffer.alloc(GN * GN * 2);
  const maxBenchX = vmeta.trade === 'hamlet' ? 95 : 145;
  const maxBenchZ = vmeta.trade === 'hamlet' ? 115 : 165;
  for (let j = 0; j < GN; j++) {
    const z = -HALF + j * STEP;
    for (let i = 0; i < GN; i++) {
      const x = -HALF + i * STEP;
      const nat = Hraw(x, z);
      const isWet = maskAt(x, z) !== 0;
      let h = nat;
      if (!isWet && z > 8) {
        const wZ = smooth(8, 28, z) * (1 - smooth(maxBenchZ, maxBenchZ + 55, z));
        const wX = 1 - smooth(maxBenchX, maxBenchX + 55, Math.abs(x));
        const wEdge = 1 - smooth(HALF - 55, HALF - 8, Math.max(Math.abs(x), Math.abs(z)));
        const target = 1.8 + Math.max(0, z - 14) * 0.045;
        h = nat + (target - nat) * wZ * wX * wEdge * 0.82;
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

  const lots = [];
  const boats = [];
  const ways = [];
  const lamps = [];
  const occupied = [];

  function overlaps(x, z, w, d) {
    const r = Math.hypot(w, d) * 0.44;
    for (const o of occupied) {
      if (Math.hypot(x - o.x, z - o.z) < r + o.r + 1.0) return true;
    }
    return false;
  }

  function pushLot(key, v, x, z, ry, yOpt, extra) {
    const res = resolveProto(key, v);
    if (!res) { globalMissing.add(key); return null; }
    const isWater = !!(extra && extra.water);
    const gy = Hcut(x, z);
    const y = yOpt != null ? yOpt : gy;
    const w = r3(res.p.w || 10), d = r3(res.p.d || 10), h = r3(res.p.h || 6);
    const rec = Object.assign({
      id: (extra && extra.id) || `ll.${vmeta.key}.${lots.length}`,
      kit: res.kit, key: res.key, v: res.v,
      x: r3(x), y: r3(y), z: r3(z), ry: r3(ry),
      w, d, h,
      base: r3(Math.min(y, gy) - (isWater ? 5.5 : 2.0)),
    }, extra || {});
    lots.push(rec);
    if (!isWater) occupied.push({ x, z, r: Math.hypot(w, d) * 0.44 });
    return rec;
  }

  // 1. Waterfront quay at shore edge (z = -6..-12, facing north -z out onto Lake Qiblai)
  pushLot('xa_quay', 0, 0, -4, Math.PI, 0, { id: `ll.${vmeta.key}.quay`, kind: 'quay', water: true, base: -6.0 });
  if (vmeta.trade === 'fishery') {
    pushLot('xa_quay', 0, -38, -4, Math.PI, 0, { id: `ll.${vmeta.key}.quay.w`, kind: 'quay', water: true, base: -6.0 });
    pushLot('xa_quay', 0, 38, -4, Math.PI, 0, { id: `ll.${vmeta.key}.quay.e`, kind: 'quay', water: true, base: -6.0 });
  }

  // 2. Moored boats strictly in wet water (mask == 1)
  // the launch lies off the quay's own boats, which stand out as far as the shore shelves (godot/xanadu/xa_shore.gd seat_quays)
  const launchZ = { temple: -38, rice: -42 }[vmeta.trade] || -32;
  const boatDefs = vmeta.trade === 'fishery'
    ? [['xa_launch', 0, -18, -32, 0.3], ['xa_lake_barge', 1, 22, -38, -0.2], ['xa_dugout', 0, -48, -26, 0.5], ['xa_dugout', 0, -36, -24, 0.1], ['xa_dugout', 0, 44, -26, -0.4]]
    : vmeta.trade === 'hamlet'
      ? [['xa_dugout', 0, -12, -26, 0.2], ['xa_dugout', 0, 12, -26, -0.2]]
      : [['xa_launch', 0, 0, launchZ, 0.0], ['xa_dugout', 0, -24, -26, 0.25], ['xa_dugout', 0, 26, -26, -0.25]];
  for (const [bk, bv, bx, bz, bry] of boatDefs) {
    if (maskAt(bx, bz) === 1) {
      const bres = resolveProto(bk, bv);
      if (bres) boats.push({ kit: bres.kit, key: bres.key, v: bres.v, x: r3(bx), y: 0.08, z: r3(bz), ry: r3(bry), w: r3(bres.p.w || 4), d: r3(bres.p.d || 10), h: r3(bres.p.h || 3) });
    }
  }

  // 3. Trade-specific landmarks (nudge inland slightly if too close to water/wet edge)
  for (let li = 0; li < plan.landmarks.length; li++) {
    const [key, v, tx, tz, ry] = plan.landmarks[li];
    const res = resolveProto(key, v);
    if (!res) { globalMissing.add(key); continue; }
    const pad = Math.min(18, Math.max(res.p.w || 10, res.p.d || 10) * 0.36);
    const isShorePiece = (key === 'xa_boatshed' || key === 'xa_fish_racks');
    let placedLm = false;
    for (let dz = 0; dz <= 60; dz += 10) {
      for (const dx of [0, -14, 14, -28, 28]) {
        const cx = tx + dx, cz = tz + dz;
        if (isShorePiece) {
          if (maskAt(cx, cz) !== 0) continue;
        } else {
          if (!isDrySafe(cx, cz, pad)) continue;
        }
        if (overlaps(cx, cz, res.p.w || 10, res.p.d || 10)) continue;
        pushLot(key, v, cx, cz, ry, null, { id: `ll.${vmeta.key}.lm.${li}`, kind: 'landmark' });
        placedLm = true;
        break;
      }
      if (placedLm) break;
    }
  }

  // 4. Streets (shore road + inland contour lanes + cross lanes)
  const wHalf = vmeta.trade === 'hamlet' ? 75 : 135;
  ways.push({ id: `ll.${vmeta.key}.shore`, cls: 'main', w: 6, pts: [[-wHalf, 34], [0, 34], [wHalf, 34]] });
  ways.push({ id: `ll.${vmeta.key}.mid`, cls: 'side', w: 5, pts: [[-wHalf + 15, 74], [0, 74], [wHalf - 15, 74]] });
  if (vmeta.trade !== 'hamlet') {
    ways.push({ id: `ll.${vmeta.key}.back`, cls: 'side', w: 4.5, pts: [[-wHalf + 30, 114], [0, 114], [wHalf - 30, 114]] });
    ways.push({ id: `ll.${vmeta.key}.spine`, cls: 'main', w: 5.5, pts: [[0, -2], [0, 34], [0, 74], [0, 114]] });
    ways.push({ id: `ll.${vmeta.key}.cw`, cls: 'side', w: 4, pts: [[-66, 34], [-66, 114]] });
    ways.push({ id: `ll.${vmeta.key}.ce`, cls: 'side', w: 4, pts: [[66, 34], [66, 114]] });
  } else {
    ways.push({ id: `ll.${vmeta.key}.spine`, cls: 'side', w: 4.5, pts: [[0, -2], [0, 34], [0, 74]] });
  }

  // 5. Housing rows along lanes
  const rows = vmeta.trade === 'hamlet'
    ? [[52, -62, 62, 22, Math.PI], [92, -52, 52, 22, 0]]
    : [
        [52, -124, 124, 21, Math.PI],
        [92, -120, 120, 21, 0],
        [136, -108, 108, 22, Math.PI],
        [168, -96, 96, 22, 0],
        [24, -120, 120, 24, 0],
      ];
  let housed = 0;
  for (const [rz, x0, x1, step, ry] of rows) {
    for (let x = x0; x <= x1; x += step) {
      if (housed >= plan.targetLots) break;
      if (Math.abs(x) < 12) continue; // keep spine road open
      const key = pick(plan.housingPool);
      const res = resolveProto(key, Math.floor(rand() * 2));
      if (!res) continue;
      const pad = Math.max(res.p.w || 10, res.p.d || 10) * 0.42;
      if (!isDrySafe(x, rz, pad)) continue;
      if (overlaps(x, rz, res.p.w || 10, res.p.d || 10)) continue;
      pushLot(key, Math.floor(rand() * 2), x, rz, ry, null, { id: `ll.${vmeta.key}.h.${housed}`, kind: 'lot' });
      housed++;
    }
  }

  // 6. Shore lamps
  for (let x = -wHalf + 20; x <= wHalf - 20; x += 38) {
    if (maskAt(x, 28) === 0) lamps.push({ x: r3(x), z: 28, ry: 0 });
  }

  let wetHits = 0;
  for (const L of lots) {
    if (L.water) continue;
    if (maskAt(L.x, L.z) === 1) wetHits++;
  }
  totalLots += lots.length;
  totalBoats += boats.length;
  totalWetHits += wetHits;

  const cutOff = cutBufs.reduce((a, b) => a + b.length, 0);
  cutBufs.push(cutBin);

  outVillages.push({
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
      centre: [0, vmeta.trade === 'hamlet' ? 50 : 75],
    },
    counts: { lots: lots.length, boats: boats.length, ways: ways.length, lamps: lamps.length, wet_hits: wetHits },
    lots, boats, ways, lamps,
  });
  console.log(`VILLAGE ${vmeta.key.padEnd(11)} trade=${vmeta.trade.padEnd(7)} lots=${String(lots.length).padStart(2)} boats=${boats.length} ways=${ways.length} lamps=${lamps.length} wet_hits=${wetHits} city_dist=${vmeta.city_dist_m}m`);
}

if (globalMissing.size > 0) {
  throw new Error('LOWER VILLAGES MISSING KEYS: ' + [...globalMissing].join(', '));
}
if (totalWetHits > 0) {
  throw new Error('LOWER VILLAGES WET HITS: ' + totalWetHits);
}

fs.writeFileSync(path.join(SURVEY_DIR, 'lower-villages-cut-ground.bin'), Buffer.concat(cutBufs));
fs.writeFileSync(path.join(SURVEY_DIR, 'lower-villages-laid.json'), JSON.stringify({
  format: 'krator-lower-lake-villages-laid',
  datum_m: G.datum_m,
  count: outVillages.length,
  total_lots: totalLots,
  total_boats: totalBoats,
  wet_hits: totalWetHits,
  villages: outVillages,
}) + '\n');
console.log(`LOWER VILLAGES TOTAL: count=${outVillages.length} lots=${totalLots} boats=${totalBoats} wet_hits=${totalWetHits} missing=[]`);
