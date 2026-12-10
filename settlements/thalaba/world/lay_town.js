#!/usr/bin/env node
/* node settlements/thalaba/world/lay_town.js [--out godot/data/thalaba/town-laid.json]
   [G data] THALABA ON THE DRAWN OPEN-WORLD GROUND (shvo49k0y2, xan.thalaba, pop. ~2,400, on the spring line Sipringz).
   Lays out Thalaba directly on godot/data/thalaba/town-ground.{json,bin} (north-aligned upland bench frame centered on
   shvo49k0y2: +x east across the Bench, -x west down the Pher/Qol caravan road, -z north up the spring riser toward
   Godshearth's spillway gorge & Gadz-Phol, +z south toward the caldera lip & Pher mule path, y metres relative to datum_m).
   Organised around a CENTRAL MARKET SQUARE on the level Bench with organic branching avenues, contour spring terraces,
   and four kit traditions (xanadu, xanadu-atitlan, thalaba, dalab):
     1. CENTRAL MARKET SQUARE (x ~ +12, z ~ +92, 1-3% natural grade) framed by The Rare Devisers' House (tb_devisers),
        Temple of the Decree (xa_temple), Public Bathhouse (xa_bath), Two Horns' Factor House & Store, Market Inns,
        Bazaar Arcades, Wayside Wheel Shrine, and 24 daily/expedition Market Stalls;
     2. SIPRINGZ & SITEPS WATERWORKS along the north riser foot: 7 dressed-stone spring basins, the Stepped Stone Baoli
        Tank, the gravity Leat of the Siteps, the axial Spring Rill Garden (xa_rill_hill), and 3 Chahar-Bagh Orchards;
     3. NORTH EXPEDITION ROAD & DOWNWIND SULFUR WORKS: climbing across the Solt Sitrim (xd.river.2) stone bridge to the
        Road Warden's Watchhouse (tb_watchhouse), with 3 Calcarone Sulfur Kilns (tb_calcarone) & Sulfur Works downwind NE;
     4. WEST CARAVAN MUSTER QUARTER (xa_muster, xa_smithy, xa_corral, xa_pens) & EAST BENCH GRANARIES, 3 PAVED CIRCULAR
        THRESHING FLOORS, and THE DALAB MISSION (5 dalab.glb buildings: Healers, Flesh-Shaper Reformation Clinic,
        Compound, Relief Granaries, and Highland Seed Bank);
     5. ~315 houses (~2,400 citizens) combining painted Atitlan mural houses (featuring Thalaba's sulfur-expedition &
        spring-terraces murals alongside Kubla Khan & naturalistic motifs) with slope-sunk/terraced Xanadu houses. */
'use strict';

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
const KRAND = globalThis.KRAND;
const _kmh = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const KMODHOUSE = (_kmh && _kmh.u) ? _kmh : globalThis.KMODHOUSE;
const XATMOD = require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88ob-xat-record.js'));
const SEED = 917403;

/* ---- 1. Load north-aligned drawn ground & Solt Sitrim river trace (xd.river.2) ---- */
const G = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'thalaba', 'town-ground.json'), 'utf8'));
const GB = fs.readFileSync(path.join(ROOT, 'godot', 'data', 'thalaba', 'town-ground.bin'));
const DRAWN_IDX = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'xanadu-drawn', 'index.json'), 'utf8'));

function gAt(ix, iz) {
  const cx = Math.max(0, Math.min(G.nx - 1, ix));
  const cz = Math.max(0, Math.min(G.nz - 1, iz));
  const q = GB.readInt16LE((cz * G.nx + cx) * 2);
  return q === -32768 ? 0 : q * 0.1;
}

function H(x, z) {
  const fx = (x - G.x0) / G.step;
  const fz = (z - G.z0) / G.step;
  const ix = Math.floor(fx), iz = Math.floor(fz);
  if (ix < 0 || iz < 0 || ix >= G.nx - 1 || iz >= G.nz - 1) return gAt(ix, iz);
  const tx = fx - ix, tz = fz - iz;
  return (gAt(ix, iz) * (1 - tx) + gAt(ix + 1, iz) * tx) * (1 - tz) +
         (gAt(ix, iz + 1) * (1 - tx) + gAt(ix + 1, iz + 1) * tx) * tz;
}

function grid10H(x, z) {
  const c = 10, x0 = Math.floor(x / c) * c, z0 = Math.floor(z / c) * c;
  const tx = (x - x0) / c, tz = (z - z0) / c;
  return (H(x0, z0) * (1 - tx) + H(x0 + c, z0) * tx) * (1 - tz) +
         (H(x0, z0 + c) * (1 - tx) + H(x0 + c, z0 + c) * tx) * tz;
}

function surfMax(x, z, ry, xs, zs) {
  const fx = Math.sin(ry), fz = Math.cos(ry), rx = Math.cos(ry), rz = -Math.sin(ry);
  let hi = -1e9;
  for (const lx of xs) {
    for (const lz of zs) {
      const qx = x + rx * lx + fx * lz, qz = z + rz * lx + fz * lz;
      const g = Math.max(H(qx, qz), grid10H(qx, qz));
      if (g > hi) hi = g;
    }
  }
  return hi;
}

function slopeAt(x, z, e) {
  const d = e == null ? 5 : e;
  return Math.hypot(H(x + d, z) - H(x - d, z), H(x, z + d) - H(x, z - d)) / (2 * d);
}

const RIVER_PTS = [];
for (const rv of (DRAWN_IDX.rivers || [])) {
  if (rv.id === 'xd.river.2') {
    for (const p of rv.pts) {
      const qx = p[0] - G.origin_sphere[0], qz = p[1] - G.origin_sphere[1];
      if (qx >= G.x0 - 80 && qx <= G.x1 + 80 && qz >= G.z0 - 80 && qz <= G.z1 + 80) {
        RIVER_PTS.push([+qx.toFixed(2), +qz.toFixed(2)]);
      }
    }
  }
}

function segDist(px, pz, ax, az, bx, bz) {
  const dx = bx - ax, dz = bz - az, l2raw = dx * dx + dz * dz, l2 = l2raw > 1e-9 ? l2raw : 1e-9;
  const t = Math.max(0, Math.min(1, ((px - ax) * dx + (pz - az) * dz) / l2));
  return Math.hypot(ax + dx * t - px, az + dz * t - pz);
}

function intersectPolylines(polyA, polyB) {
  let best = null;
  for (let i = 1; i < polyA.length; i++) {
    const a0 = polyA[i - 1], a1 = polyA[i];
    const dax = a1[0] - a0[0], daz = a1[1] - a0[1];
    for (let j = 1; j < polyB.length; j++) {
      const b0 = polyB[j - 1], b1 = polyB[j];
      const dbx = b1[0] - b0[0], dbz = b1[1] - b0[1];
      const den = dax * dbz - daz * dbx;
      if (Math.abs(den) > 1e-6) {
        const t = ((b0[0] - a0[0]) * dbz - (b0[1] - a0[1]) * dbx) / den;
        const u = ((b0[0] - a0[0]) * daz - (b0[1] - a0[1]) * dax) / den;
        if (t >= 0 && t <= 1 && u >= 0 && u <= 1) {
          const x = a0[0] + dax * t, z = a0[1] + daz * t;
          const ry = Math.atan2(dax, daz);
          return { x, z, ry };
        }
      }
      const mx = (a0[0] + a1[0]) * 0.5, mz = (a0[1] + a1[1]) * 0.5;
      const d = segDist(mx, mz, b0[0], b0[1], b1[0], b1[1]);
      if (!best || d < best.d) best = { d, x: mx, z: mz, ry: Math.atan2(dax, daz) };
    }
  }
  return best;
}

function riverDist(x, z) {
  let best = 1e9;
  for (let i = 1; i < RIVER_PTS.length; i++) {
    const d = segDist(x, z, RIVER_PTS[i - 1][0], RIVER_PTS[i - 1][1], RIVER_PTS[i][0], RIVER_PTS[i][1]);
    if (d < best) best = d;
  }
  return best;
}

/* ---- 2. Kit prototype dimensions & packed variants ---- */
const PACKS = {};
for (const kid of ['xanadu', 'xanadu-atitlan', 'thalaba', 'dalab']) {
  const p = path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits', kid + '.glb.json');
  PACKS[kid] = fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, 'utf8')).prototypes : {};
}

const KIT_OF = k => (
  /^tb_/.test(k) ? 'thalaba' :
  /^dalab_/.test(k) ? 'dalab' :
  /^xa_atl_/.test(k) ? 'xanadu-atitlan' : 'xanadu'
);

const DIMS = {
  /* Atitlan slope/mural houses */
  xa_atl_poor: { w: 5, d: 8, h: 12, hh: 6 },
  xa_atl_middle: { w: 7, d: 9.5, h: 16, hh: 8 },
  xa_atl_rich: { w: 9, d: 11, h: 17, hh: 11 },
  /* Xanadu / Andean / Turkish vernacular houses & shops */
  xa_poor_a: { w: 18, d: 16, h: 8, hh: 8 },
  xa_poor_b: { w: 20, d: 14, h: 10.5, hh: 8 },
  xa_poor_c: { w: 14, d: 13, h: 6.5, hh: 6 },
  xa_andean_poor: { w: 16, d: 14, h: 10, hh: 7 },
  xa_andean_mid: { w: 20, d: 16, h: 20, hh: 9 },
  xa_andean_rich: { w: 26, d: 20, h: 32, hh: 13 },
  xa_mid_a: { w: 14, d: 14, h: 14, hh: 8 },
  xa_mid_b: { w: 19, d: 19, h: 8, hh: 9 },
  xa_mid_c: { w: 19, d: 16, h: 17, hh: 10 },
  xa_house_turk_a: { w: 22, d: 20, h: 12, hh: 9 },
  xa_house_turk_b: { w: 20, d: 18, h: 14, hh: 11 },
  xa_rich_a: { w: 26, d: 30, h: 19, hh: 14 },
  xa_rich_b: { w: 32, d: 26, h: 21, hh: 16 },
  xa_rich_c: { w: 32, d: 18, h: 15, hh: 13 },
  xa_shops: { w: 22, d: 16, h: 9, hh: 5 },
  xa_shop_turk_a: { w: 24, d: 18, h: 11, hh: 5 },
  xa_shop_turk_b: { w: 20, d: 18, h: 10, hh: 5 },
  xa_workshop: { w: 22, d: 18, h: 8, hh: 5 },
  /* Thalaba unique kit pieces (thalaba.glb) */
  tb_devisers: { w: 52, d: 42, h: 13 },
  tb_calcarone: { w: 12, d: 12, h: 4.5 },
  tb_watchhouse: { w: 14, d: 14, h: 8 },
  /* Dalab Mission compound pieces (dalab.glb) */
  dalab_healers: { w: 36, d: 28, h: 13 },
  dalab_reformation_clinic: { w: 36, d: 28, h: 14 },
  dalab_compound: { w: 20, d: 20, h: 7 },
  dalab_granaries: { w: 17, d: 14, h: 8 },
  dalab_seed_bank: { w: 18, d: 20, h: 11 },
  /* Xanadu civic, trade, water-garden & caravan pieces (xanadu.glb) */
  xa_temple: { w: 34, d: 32, h: 19 },
  xa_bath: { w: 34, d: 38, h: 17 },
  xa_teahouse: { w: 16, d: 16, h: 8 },
  xa_warehouse: { w: 30, d: 20, h: 11 },
  xa_muster: { w: 46, d: 38, h: 9 },
  xa_smithy: { w: 20, d: 16, h: 8 },
  xa_corral: { w: 20, d: 20, h: 1.4 },
  xa_pens: { w: 14, d: 14, h: 1.5 },
  xa_guild_farm: { w: 34, d: 26, h: 14 },
  xa_granary: { w: 16, d: 16, h: 8 },
  xa_rill_hill: { w: 28, d: 60, h: 14 },
  xa_garden: { w: 42, d: 36, h: 9 },
  xa_sulfur_works: { w: 28, d: 22, h: 6 },
  xa_bridge: { w: 13, d: 20, h: 3 },
  xa_wayside_shrine: { w: 6, d: 6, h: 4 },
  xa_stall: { w: 5, d: 4, h: 3 }
};

function clampVariant(kit, key, v) {
  const P = PACKS[kit] || {};
  let cnt = 0;
  while (P[key + '#' + cnt]) cnt++;
  if (cnt <= 0) return 0;
  return ((v | 0) % cnt + cnt) % cnt;
}

const r3 = v => Math.round(v * 1000) / 1000;

/* ---- 3. OBB collision, 5x5 Plinth-Aware Road Hit Test, & Keep-Out Zones ---- */
const placed = [];
const ways = [];
const greenZones = [];

function obbMake(x, z, ry, w, d, pad) {
  const p = pad == null ? 0 : pad;
  return { x, z, ry, u: [Math.cos(ry), -Math.sin(ry)], v: [Math.sin(ry), Math.cos(ry)], hw: w * 0.5 + p, hd: d * 0.5 + p };
}

function obbOverlap(A, B) {
  const dx = B.x - A.x, dz = B.z - A.z;
  for (const ax of [A.u, A.v, B.u, B.v]) {
    const proj = Math.abs(dx * ax[0] + dz * ax[1]);
    const ra = A.hw * Math.abs(A.u[0] * ax[0] + A.u[1] * ax[1]) + A.hd * Math.abs(A.v[0] * ax[0] + A.v[1] * ax[1]);
    const rb = B.hw * Math.abs(B.u[0] * ax[0] + B.u[1] * ax[1]) + B.hd * Math.abs(B.v[0] * ax[0] + B.v[1] * ax[1]);
    if (proj >= ra + rb) return false;
  }
  return true;
}

function boxCorners(x, z, ry, w, d) {
  const c = Math.cos(ry), s = Math.sin(ry), hw = w * 0.5, hd = d * 0.5;
  return [
    [x - hw * c - hd * s, z + hw * s - hd * c],
    [x + hw * c - hd * s, z - hw * s - hd * c],
    [x + hw * c + hd * s, z - hw * s + hd * c],
    [x - hw * c + hd * s, z + hw * s + hd * c]
  ];
}

function lotGroundRange(x, z, ry, w, d) {
  const cs = boxCorners(x, z, ry, w, d);
  cs.push([x, z]);
  let lo = 1e9, hi = -1e9;
  for (const [qx, qz] of cs) {
    const h = H(qx, qz);
    if (h < lo) lo = h;
    if (h > hi) hi = h;
  }
  return { lo, hi, span: hi - lo };
}

function hitsWay(x, z, ry, w, d, pad) {
  const p = pad == null ? 1.85 : pad;
  const c = Math.cos(ry), s = Math.sin(ry);
  const hw = w * 0.5 + p, hd = d * 0.5 + p;
  const rad = Math.hypot(hw, hd);
  const samplePts = [];
  for (const u of [-1, -0.5, 0, 0.5, 1]) {
    for (const v of [-1, -0.5, 0, 0.5, 1]) {
      samplePts.push([x + u * hw * c + v * hd * s, z - u * hw * s + v * hd * c]);
    }
  }
  for (const wy of ways) {
    const half = wy.w * 0.5 + 0.35;
    for (let i = 1; i < wy.pts.length; i++) {
      const a = wy.pts[i - 1], b = wy.pts[i];
      if (segDist(x, z, a[0], a[1], b[0], b[1]) > rad + half + 1.5) continue;
      for (const [qx, qz] of samplePts) {
        if (segDist(qx, qz, a[0], a[1], b[0], b[1]) < half) return wy.tag;
      }
      const mx = (a[0] + b[0]) * 0.5, mz = (a[1] + b[1]) * 0.5;
      const du = Math.abs((mx - x) * c - (mz - z) * s);
      const dv = Math.abs((mx - x) * s + (mz - z) * c);
      if (du < hw + half * 0.7 && dv < hd + half * 0.7) return wy.tag;
    }
  }
  return null;
}

function inGreenZone(x, z, w, d) {
  const r = Math.min(w, d) * 0.35;
  for (const gz of greenZones) {
    const nx = (x - gz.cx) / (gz.rx + r), nz = (z - gz.cz) / (gz.rz + r);
    if (gz.oval ? (nx * nx + nz * nz < 1.0) : (Math.abs(nx) < 1.0 && Math.abs(nz) < 1.0)) return true;
  }
  return false;
}

/* ---- 4. Central Market Square & Custom Sipringz / Siteps Waterworks + Threshing Floors ---- */
const MARKET_SQ = { cx: 12, cz: 92, rx: 58, rz: 44 };
greenZones.push({ cx: MARKET_SQ.cx, cz: MARKET_SQ.cz, rx: MARKET_SQ.rx - 4, rz: MARKET_SQ.rz - 4, oval: true });

/* Stepped Stone Baoli Tank (sunken ashlar water court fed by Sipringz) */
const BAOLI = {
  id: 'thalaba:water:baoli',
  name: 'the Stepped Stone Baoli of Sipringz',
  cx: -54, cz: -52,
  w: 22, d: 18,
  depth: 3.2,
  steps_side: 'south', /* walkable stone steps descend from south approach (+z) into the water court */
  y: r3(H(-54, -52))
};
greenZones.push({ cx: BAOLI.cx, cz: BAOLI.cz, rx: BAOLI.w * 0.5 + 5.0, rz: BAOLI.d * 0.5 + 5.5, oval: false });

/* 7 Dressed-Stone Spring Basins (Sipringz) breaking out along the riser foot */
const SPRINGS = [
  { id: 'sp_west_head',  name: 'West Head-Spring',       x: -214, z: -136, r: 3.6 },
  { id: 'sp_baoli_head', name: 'Baoli Springhead',       x:  -54, z: -116, r: 3.4 },
  { id: 'sp_rill_head',  name: 'Devisers\' Rill Spring', x:   12, z: -124, r: 3.8 },
  { id: 'sp_orchard_w',  name: 'Apricot Spring West',    x:   76, z: -116, r: 3.2 },
  { id: 'sp_orchard_c',  name: 'Apricot Spring Mid',     x:  142, z: -110, r: 3.4 },
  { id: 'sp_orchard_e',  name: 'Walnut Spring East',     x:  208, z: -102, r: 3.2 },
  { id: 'sp_east_bench', name: 'East Terrace Spring',    x:  266, z:  -94, r: 3.0 }
].map(sp => {
  const sy = r3(H(sp.x, sp.z));
  greenZones.push({ cx: sp.x, cz: sp.z, rx: sp.r + 4.5, rz: sp.r + 4.5, oval: true });
  return Object.assign({}, sp, { y: sy });
});

/* The Leat of the Siteps: east-to-west gravity irrigation channel contouring along the upper spring line
   north of the Chahar-Bagh orchards and turning south into the Stepped Stone Baoli Tank north intake
   (staying 100% east of the North Expedition Road and outside every orchard & building footprint!) */
const LEAT_RAW = [
  [266, -94],
  [208, -102],
  [142, -110],
  [76, -116],
  [12, -120],
  [-54, -116],
  [-54, -62] /* feeds directly into the Baoli Tank's north intake basin */
];
const LEAT_PTS = [];
{
  let curY = H(LEAT_RAW[0][0], LEAT_RAW[0][1]) + 0.32;
  for (let i = 0; i < LEAT_RAW.length; i++) {
    const a = LEAT_RAW[i];
    if (i > 0) {
      const prev = LEAT_RAW[i - 1];
      const segL = Math.hypot(a[0] - prev[0], a[1] - prev[1]);
      const n = Math.max(1, Math.ceil(segL / 8.0));
      for (let k = 1; k <= n; k++) {
        const t = k / n;
        const px = prev[0] + (a[0] - prev[0]) * t, pz = prev[1] + (a[1] - prev[1]) * t;
        const gy = H(px, pz) + 0.28;
        curY = Math.min(curY - 0.03, gy + 1.35);
        curY = Math.max(curY, gy - 0.35);
        LEAT_PTS.push([r3(px), r3(curY), r3(pz)]);
      }
    } else {
      LEAT_PTS.push([r3(a[0]), r3(curY), r3(a[1])]);
    }
  }
  for (const lp of LEAT_PTS) {
    greenZones.push({ cx: lp[0], cz: lp[2], rx: 3.4, rz: 3.4, oval: true });
  }
}

/* 3 Paved Circular Stone Threshing Floors on the breezy East Bench south of the Granaries */
const THRESHING_FLOORS = [
  { id: 'thresh_0', x: 228, z: 132, r: 9.2 },
  { id: 'thresh_1', x: 254, z: 136, r: 9.6 },
  { id: 'thresh_2', x: 280, z: 132, r: 9.2 }
].map(tf => {
  const gr = lotGroundRange(tf.x, tf.z, 0, tf.r * 2, tf.r * 2);
  greenZones.push({ cx: tf.x, cz: tf.z, rx: tf.r + 3.2, rz: tf.r + 3.2, oval: true });
  return Object.assign({}, tf, { y: r3(gr.hi + 0.14), lo: r3(gr.lo) });
});

/* Keep Dalab Mission inner green courtyard open */
greenZones.push({ cx: 388, cz: 96, rx: 24, rz: 14, oval: false });

function ovalPts(cx, cz, rx, rz, n) {
  const pts = [];
  for (let i = 0; i <= n; i++) {
    const a = (i / n) * Math.PI * 2;
    pts.push([r3(cx + Math.cos(a) * rx), r3(cz + Math.sin(a) * rz)]);
  }
  return pts;
}

function resampleWay(pts, step) {
  const out = [pts[0]];
  for (let i = 1; i < pts.length; i++) {
    const a = out[out.length - 1], b = pts[i];
    const L = Math.hypot(b[0] - a[0], b[1] - a[1]);
    const n = Math.max(1, Math.ceil(L / step));
    for (let k = 1; k <= n; k++) {
      const t = k / n;
      out.push([+(a[0] + (b[0] - a[0]) * t).toFixed(2), +(a[1] + (b[1] - a[1]) * t).toFixed(2)]);
    }
  }
  return out;
}

function addWay(cls, w, tag, rawPts, lit) {
  const pts = resampleWay(rawPts, 2.5);
  const rec = { cls, w, tag, pts };
  if (lit) rec.lit = true;
  ways.push(rec);
  return rec;
}

function ptOnOval(sq, deg) {
  const r = deg * Math.PI / 180;
  return [r3(sq.cx + Math.cos(r) * sq.rx), r3(sq.cz + Math.sin(r) * sq.rz)];
}

/* ---- 5. Build Primary Organic Street Skeleton Radiating From the Central Market Square ---- */
/* 5a. Central Market Square Oval Ring & Ceremonial North-South Walk */
addWay('main', 7.5, 'the Market Square ring', ovalPts(MARKET_SQ.cx, MARKET_SQ.cz, MARKET_SQ.rx, MARKET_SQ.rz, 36), true);
addWay('lane', 4.5, 'the Market Square central walk', [
  [MARKET_SQ.cx, MARKET_SQ.cz + MARKET_SQ.rz],
  [MARKET_SQ.cx, MARKET_SQ.cz - MARKET_SQ.rz]
], false);

/* 5b. West Pher & Qol Caravan Road (Market Square West Gate -> Caravan Muster Yard -> West Bench) */
addWay('avenue', 8.5, 'the West Pher Caravan Road', [
  [MARKET_SQ.cx - MARKET_SQ.rx, MARKET_SQ.cz],
  [-112, 96],
  [-195, 102],
  [-285, 108],
  [-385, 118],
  [-495, 132],
  [-610, 148]
], true);

/* 5c. East Bench & Dalab Mission Avenue (curving cleanly north of Temple of the Decree without any redundant loop) */
const sqNE = ptOnOval(MARKET_SQ, -32);
addWay('avenue', 7.5, 'the East Bench Avenue', [
  sqNE,
  [98, 44],
  [148, 86],
  [215, 92],
  [308, 96],
  [388, 96],
  [478, 98],
  [575, 104]
], true);

/* 5d. North Expedition & Sipringz Avenue (Market Square NW -> past Baoli Tank -> Riser Switchback -> Solt Sitrim Bridge -> Watchhouse) */
const sqNW = ptOnOval(MARKET_SQ, -146);
const expeditionWay = addWay('avenue', 7.5, 'the North Expedition Road', [
  sqNW,
  [-68, 42],
  [-86, -12],
  [-88, -68],
  [-102, -142],
  [-148, -222],
  [-172, -305],
  [-146, -392],
  [-128, -478],
  [-128, -540], /* crosses xd.river.2 Solt Sitrim cleanly on stone bridge */
  [-132, -605],
  [-142, -675]
], true);

/* Walkable Baoli & Spring-Line Promenade contouring along the foot of the Siteps riser */
addWay('side', 5.5, 'the Sipringz Terrace Walk', [
  [-86, -12],
  [-54, -28], /* direct south approach to the Stepped Stone Baoli Tank */
  [-14, -32],
  [48, -32],
  [124, -30],
  [202, -26],
  [272, -22],
  [308, 96]
], true);

/* Downwind Sulfur Works Spur (climbing NE from the Sipringz Terrace Walk to the 3 Calcarone Kilns) */
addWay('side', 5.2, 'the Sulfur Works Road', [
  [272, -22],
  [296, -86],
  [288, -158],
  [272, -205]
], false);

/* 5e. South Pher Mule Path (descending from Market Square South Gate toward the caldera lip) */
addWay('main', 6.5, 'the South Pher Mule Path', [
  [MARKET_SQ.cx, MARKET_SQ.cz + MARKET_SQ.rz],
  [16, 205],
  [8, 295],
  [-14, 385],
  [-38, 475]
], false);

/* 5f. Branching Neighbourhood Streets & Contour Lanes (zero checkerboard grids, zero redundant mini-loops) */
const branchSpecs = [
  /* Spring Riser & Orchard Terraces */
  ['side', 5.0, 'branch west orchard terrace', [[-88, -68], [-152, -52], [-228, -44], [-298, -28]]],
  ['alley', 3.8, 'branch upper riser contour east', [[-102, -142], [-42, -156], [46, -158], [136, -150], [225, -138]]],
  ['alley', 3.8, 'branch upper riser contour west', [[-148, -222], [-228, -206], [-302, -184]]],
  ['side', 4.8, 'branch upper bench north', [[-146, -392], [-68, -402], [18, -404], [96, -398]]],

  /* West Bench & Caravan Neighbourhoods */
  ['side', 5.4, 'branch west north terrace', [[-112, 96], [-138, 26], [-212, 16], [-305, 22], [-392, 34]]],
  ['side', 5.2, 'branch west south lane', [[-195, 102], [-212, 174], [-298, 188], [-392, 196]]],
  ['alley', 3.8, 'branch muster south alley', [[-285, 108], [-338, 152]]],

  /* South Bench & Caldera Lip Neighbourhoods */
  ['side', 5.4, 'branch southwest bench street', [[16, 205], [-68, 212], [-154, 222], [-235, 236]]],
  ['side', 5.4, 'branch southeast bench street', [[16, 205], [104, 202], [196, 198], [285, 192]]],
  ['alley', 3.8, 'branch south mid contour', [[8, 295], [-76, 302], [-158, 312]]],
  ['alley', 3.8, 'branch south east contour', [[8, 295], [92, 288], [174, 280]]],

  /* East Bench & Dalab Mission Approaches */
  ['side', 5.2, 'branch east orchard lane', [[148, 86], [154, 22], [222, 18]]],
  ['alley', 3.8, 'branch dalab north lane', [[308, 96], [326, 24], [408, 20], [472, 34]]],
  ['alley', 3.8, 'branch dalab south lane', [[308, 96], [332, 174], [418, 178], [482, 162]]]
];
for (const [cls, w, tag, pts] of branchSpecs) addWay(cls, w, tag, pts, false);

/* ---- 6. Place All Canonical Landmarks, Dalab Mission, Water-Gardens, Kilns, & Bridge First ---- */
function placeLandmark(id, key, x, z, ry, kind, quarter, why, opts) {
  const op = opts || {};
  const D = DIMS[key];
  if (!D) throw new Error('Unknown kit key: ' + key);
  const kit = KIT_OF(key);
  const v = clampVariant(kit, key, op.v == null ? 0 : op.v);
  const gr = lotGroundRange(x, z, ry, D.w, D.d);
  let y = gr.hi;
  if (op.bridge) {
    const fxB = Math.sin(ry), fzB = Math.cos(ry);
    const hA = H(x - fxB * D.d * 0.5, z - fzB * D.d * 0.5);
    const hB = H(x + fxB * D.d * 0.5, z + fzB * D.d * 0.5);
    y = Math.max(gr.hi, hA, hB) + 0.18;
  } else {
    const cut = Math.min(op.maxCut != null ? op.maxCut : 2.2, gr.span * 0.45);
    y = gr.hi - cut;
  }
  const fx = Math.sin(ry), fz = Math.cos(ry);
  const pry = H(x + fx * D.d * 0.5, z + fz * D.d * 0.5) <= H(x - fx * D.d * 0.5, z - fz * D.d * 0.5) ? ry : ry + Math.PI;
  if (!op.bridge) {
    const hitRoad = hitsWay(x, z, ry, D.w, D.d, 1.85);
    if (hitRoad) {
      throw new Error(`Landmark hits road (${hitRoad}): ${id} at (${x}, ${z})`);
    }
  }
  const tightObb = obbMake(x, z, ry, D.w, D.d, 0.25);
  for (const Q of placed) {
    const qTight = obbMake(Q.x, Q.z, Q.ry, Q.w, Q.d, 0.25);
    if (obbOverlap(tightObb, qTight)) {
      throw new Error(`Landmark OBB overlap: ${id} (${x},${z}) vs ${Q.id} (${Q.x},${Q.z})`);
    }
  }
  const rec = {
    id, kit, key, v,
    x: r3(x), z: r3(z), ry: r3(ry), y: r3(y),
    w: D.w, d: D.d, h: D.h,
    kind: kind || 'civic',
    quarter: quarter || 'market',
    why,
    pry: r3(pry),
    obb: obbMake(x, z, ry, D.w, D.d, op.pad != null ? op.pad : 2.2)
  };
  if (op.bridge) rec.bridge = true;
  placed.push(rec);
  return rec;
}

/* A. Central Market Square Landmarks */
{
  /* North Head: The Rare Devisers' House (tb_devisers) facing south across the Market Square */
  placeLandmark('thalaba:civic:devisers', 'tb_devisers', 12, 14, 0, 'civic', 'market', 'The Rare Devisers\' House (guild hall & Godshearth expedition charter house)', { v: 0, pad: 2.8, maxCut: 1.6 });

  /* East Head: Temple of the Decree facing west across the Market Square */
  placeLandmark('thalaba:civic:temple', 'xa_temple', 98, 92, -Math.PI * 0.5, 'civic', 'market', 'the Temple of the Decree on the Market Square', { pad: 2.5, maxCut: 1.6 });

  /* North-West Spring-Fed Flank: Public Bathhouse */
  placeLandmark('thalaba:civic:bath', 'xa_bath', -46, 16, 0, 'civic', 'market', 'the Spring-Fed Public Bathhouse of Thalaba', { pad: 2.4 });

  /* South-West Trade Flank: Two Horns' Factor House & Store */
  placeLandmark('thalaba:civic:two_horns', 'xa_rich_c', -72, 136, Math.PI, 'civic', 'market', 'the Two Horns\' Factor House (horns.thalaba)', { pad: 2.2 });
  placeLandmark('thalaba:work:warehouse_horns', 'xa_warehouse', -112, 136, Math.PI, 'work', 'market', 'the Two Horns\' Expedition & Sulfur Store', { v: 0, pad: 2.0 });

  /* South & South-East Arc: Market Inns / Teahouses & Daily Bazaar Arcades */
  placeLandmark('thalaba:civic:inn_west', 'xa_teahouse', -24, 152, Math.PI, 'civic', 'market', 'the Gadz-Phol Expeditioners\' Inn & Teahouse', { v: 0, pad: 1.8 });
  placeLandmark('thalaba:civic:inn_east', 'xa_teahouse', 46, 152, Math.PI, 'civic', 'market', 'the Muleteers\' Teahouse on the South Gate', { v: 1, pad: 1.8 });
  placeLandmark('thalaba:civic:bazaar_ne', 'xa_shops', 58, 34, 0, 'civic', 'market', 'Market Square North-East Outfitter Arcade', { v: 0, pad: 1.6 });
  placeLandmark('thalaba:civic:bazaar_se', 'xa_shop_turk_a', 74, 154, Math.PI, 'civic', 'market', 'Market Square South-East Provisioners\' Row', { v: 0, pad: 1.6 });

  /* Wayside Wheel Shrine & 24 Market Stalls inside the Central Market Square oval */
  placeLandmark('thalaba:civic:shrine_market', 'xa_wayside_shrine', MARKET_SQ.cx + 12, MARKET_SQ.cz - 2, -Math.PI * 0.5, 'civic', 'market', 'Wayside Wheel Shrine of the Market Square', { pad: 1.2 });

  const stallXs = [-34, -25.5, -17, 10, 18.5, 27];
  const stallZs = [72, 84, 100, 112];
  for (let r = 0; r < stallZs.length; r++) {
    const sz = stallZs[r], sry = r % 2 === 0 ? 0 : Math.PI;
    for (let i = 0; i < stallXs.length; i++) {
      const sx = MARKET_SQ.cx + stallXs[i];
      const sv = KRAND.hash(SEED, 503, r, i) % 4;
      placed.push({
        id: `thalaba:stall:market:${r}:${i}`, kit: 'xanadu', key: 'xa_stall', v: sv,
        x: r3(sx), z: r3(sz), ry: r3(sry), y: r3(H(sx, sz) + 0.06),
        w: DIMS.xa_stall.w, d: DIMS.xa_stall.d, h: DIMS.xa_stall.h,
        kind: 'stall', quarter: 'market',
        why: r < 2 ? 'an expedition outfitter\'s stall' : 'a grain, fruit & sulfur market stall',
        obb: obbMake(sx, sz, sry, DIMS.xa_stall.w, DIMS.xa_stall.d, 0.4)
      });
    }
  }
}

/* B. Sipringz & Siteps Water-Gardens (Axial Spring Rill Garden & 3 Chahar-Bagh Apricot/Walnut Orchards) */
{
  placeLandmark('thalaba:civic:rill_hill', 'xa_rill_hill', 12, -74, 0, 'civic', 'springs', 'the Axial Spring Rill Garden descending from Devisers\' Spring', { pad: 2.2, maxCut: 3.2 });
  placeLandmark('thalaba:civic:orchard_w', 'xa_garden', -144, -92, 0, 'civic', 'springs', 'West Sipringz Apricot & Walnut Chahar-Bagh', { v: 0, pad: 2.0, maxCut: 2.4 });
  placeLandmark('thalaba:civic:orchard_c', 'xa_garden', 82, -68, 0, 'civic', 'springs', 'Middle Siteps Irrigated Orchard Garden', { v: 1, pad: 2.0, maxCut: 2.4 });
  placeLandmark('thalaba:civic:orchard_e', 'xa_garden', 158, -64, 0, 'civic', 'springs', 'East Siteps Apricot & Mulberry Chahar-Bagh', { v: 2, pad: 2.0, maxCut: 2.4 });
}

/* C. North Expedition Road: Solt Sitrim Stone Bridge & Road Warden's Watchhouse + Downwind Sulfur Kilns */
{
  const brSolt = intersectPolylines(expeditionWay.pts, RIVER_PTS);
  placeLandmark('thalaba:bridge:solt', 'xa_bridge', brSolt.x, brSolt.z, brSolt.ry, 'civic', 'springs', 'the Expedition Stone Bridge over the Solt Sitrim (xd.river.2)', { bridge: true, v: 1, pad: 1.0 });
  placeLandmark('thalaba:civic:watchhouse', 'tb_watchhouse', -104, -592, -Math.PI * 0.5, 'civic', 'springs', 'the Road Warden\'s Watchhouse on the Godshearth Expedition Road', { v: 0, pad: 2.2 });

  /* Downwind North-East Calcarone Sulfur Kilns & Refining Store */
  placeLandmark('thalaba:work:sulfur_works', 'xa_sulfur_works', 318, -154, -Math.PI * 0.5, 'work', 'sulfur', 'the Thalaba Sulfur Loaf Store & Refining Yard', { pad: 2.2 });
  for (let i = 0; i < 3; i++) {
    placeLandmark(`thalaba:work:calcarone:${i}`, 'tb_calcarone', 298 + i * 19, -188 - (i % 2) * 8, 0, 'work', 'sulfur', 'a domed Calcarone sulfur-smelting kiln', { v: i, pad: 1.8 });
  }
}

/* D. West Pher Caravan Road: Caravan Muster Yard, Farrier Smithy, Corral, Pens & West Inn */
{
  placeLandmark('thalaba:civic:muster', 'xa_muster', -224, 66, 0, 'civic', 'west', 'the Caravan Muster Yard on the West Pher Road', { pad: 2.6, maxCut: 1.8 });
  placeLandmark('thalaba:work:smithy_west', 'xa_smithy', -172, 74, 0, 'work', 'west', 'the Caravan Farrier & Wheelwright Smithy', { v: 0, pad: 1.8 });
  placeLandmark('thalaba:work:corral', 'xa_corral', -274, 70, 0, 'work', 'west', 'the Pack-Mule Muster Corral', { pad: 1.6 });
  placeLandmark('thalaba:work:pens_0', 'xa_pens', -302, 62, 0, 'work', 'west', 'Muleteers\' Stock Pens (North)', { v: 0, pad: 1.5 });
  placeLandmark('thalaba:work:pens_1', 'xa_pens', -302, 82, 0, 'work', 'west', 'Muleteers\' Stock Pens (South)', { v: 1, pad: 1.5 });
  placeLandmark('thalaba:civic:inn_caravan', 'xa_teahouse', -254, 134, Math.PI, 'civic', 'west', 'the West Road Drovers\' Teahouse', { v: 2, pad: 1.8 });
}

/* E. East Bench Road: Farm Guild, 3 Terrace Granaries, East Smithy, & The Dalab Mission Compound (5 dalab.glb buildings) */
{
  placeLandmark('thalaba:civic:farm_guild', 'xa_guild_farm', 192, 58, 0, 'civic', 'east', 'the Bench Husbandmen & Irrigators\' Guild', { pad: 2.2, maxCut: 1.5 });
  for (let i = 0; i < 3; i++) {
    placeLandmark(`thalaba:work:granary:${i}`, 'xa_granary', 236 + i * 21, 64, 0, 'work', 'east', 'an East Bench barley & buckwheat granary', { v: i, pad: 1.6 });
  }
  placeLandmark('thalaba:work:smithy_east', 'xa_smithy', 188, 122, Math.PI, 'work', 'east', 'the Ploughshare & Sickle Smithy beside the Threshing Floors', { v: 1, pad: 1.8 });

  /* The Dalab Mission Compound (x ~ 350..465, z ~ 45..145, level 1-3% East Bench) */
  placeLandmark('thalaba:dalab:healers', 'dalab_healers', 376, 58, 0, 'civic', 'dalab', 'the Dalab Mission Healers\' Hall', { v: 0, pad: 2.4, maxCut: 1.2 });
  placeLandmark('thalaba:dalab:clinic', 'dalab_reformation_clinic', 376, 134, Math.PI, 'civic', 'dalab', 'the Dalab Flesh-Shapers\' Reformation Clinic', { v: 0, pad: 2.4, maxCut: 1.2 });
  placeLandmark('thalaba:dalab:compound', 'dalab_compound', 428, 64, -Math.PI * 0.5, 'civic', 'dalab', 'the Dalab Mission Residence & Courtyard Hall', { v: 0, pad: 2.0, maxCut: 1.0 });
  placeLandmark('thalaba:dalab:seed_bank', 'dalab_seed_bank', 428, 128, -Math.PI * 0.5, 'civic', 'dalab', 'the Dalab Highland Seed Bank', { v: 0, pad: 2.0, maxCut: 1.0 });
  placeLandmark('thalaba:dalab:granaries', 'dalab_granaries', 460, 128, -Math.PI * 0.5, 'work', 'dalab', 'the Dalab Mission Relief Granaries', { v: 0, pad: 1.8, maxCut: 1.0 });
}

/* ---- 7. Pack Houses Along Lined Streets & Contour Terraces (~315 Houses, ~2,400 Citizens) ---- */
function quarterAt(x, z) {
  if (x > 315) return 'dalab';
  if (x > 240 && z < -60) return 'sulfur';
  if (z < -15) return 'springs';
  if (x < -125) return 'west';
  if (x > 125) return 'east';
  if (z > 165) return 'south';
  return 'market';
}

const QUARTER_MIX = {
  market:  { atl: 0.56, wealth: [0.18, 0.54, 0.28], shops: 0.28 },
  springs: { atl: 0.64, wealth: [0.16, 0.48, 0.36], shops: 0.10 }, /* rich spring-terrace villas overlooking the Bench */
  west:    { atl: 0.68, wealth: [0.54, 0.36, 0.10], shops: 0.14 },
  east:    { atl: 0.62, wealth: [0.38, 0.46, 0.16], shops: 0.12 },
  dalab:   { atl: 0.58, wealth: [0.34, 0.50, 0.16], shops: 0.08 },
  south:   { atl: 0.74, wealth: [0.58, 0.34, 0.08], shops: 0.08 },
  sulfur:  { atl: 0.78, wealth: [0.68, 0.26, 0.06], shops: 0.04 }
};

const FIXED_POOLS = {
  poor:   ['xa_poor_c', 'xa_andean_poor', 'xa_poor_a', 'xa_poor_b'],
  middle: ['xa_andean_mid', 'xa_mid_a', 'xa_house_turk_a', 'xa_mid_c', 'xa_mid_b'],
  rich:   ['xa_andean_rich', 'xa_house_turk_b', 'xa_rich_a', 'xa_rich_c'],
  shops:  ['xa_shops', 'xa_shop_turk_a', 'xa_shop_turk_b', 'xa_workshop']
};

function pickHouseKey(rng, q, sl, rowIdx) {
  const M = QUARTER_MIX[q] || QUARTER_MIX.market;
  const rw = rng.next();
  const wCls = rw < M.wealth[0] ? 'poor' : (rw < M.wealth[0] + M.wealth[1] ? 'middle' : 'rich');
  const useAtl = sl > 0.36 ? (rng.next() < 0.90) : (rng.next() < (rowIdx === 0 ? M.atl : M.atl + 0.10));
  if (useAtl) {
    const k = wCls === 'poor' ? 'xa_atl_poor' : (wCls === 'middle' ? 'xa_atl_middle' : 'xa_atl_rich');
    return { key: k, wealth: wCls, atl: true };
  }
  if (rowIdx === 0 && sl <= 0.20 && rng.next() < M.shops) {
    const pool = FIXED_POOLS.shops;
    return { key: pool[Math.floor(rng.next() * pool.length)], wealth: 'middle', atl: false };
  }
  let pool = FIXED_POOLS[wCls];
  if (sl > 0.24 && wCls === 'rich') pool = ['xa_house_turk_b', 'xa_andean_mid'];
  if (sl > 0.28 && wCls === 'poor') pool = ['xa_poor_c', 'xa_andean_poor'];
  return { key: pool[Math.floor(rng.next() * pool.length)], wealth: wCls, atl: false };
}

function canStandHouse(x, z, ry, w, d, isAtl) {
  if (x < G.x0 + 40 || x > G.x1 - 40 || z < G.z0 + 40 || z > G.z1 - 40) return false;
  if (inGreenZone(x, z, w, d)) return false;
  /* Keep Solt Sitrim stream channel green & unobstructed */
  if (riverDist(x, z) < 24 + Math.max(w, d) * 0.5) return false;
  /* Keep downwind sulfur fumes buffer around Calcarone kilns */
  if (Math.hypot(x - 317, z + 190) < 38) return false;
  const gr = lotGroundRange(x, z, ry, w, d);
  const maxSpan = isAtl ? 9.2 : (Math.max(w, d) >= 24 ? 5.2 : 7.2);
  if (gr.span > maxSpan) return false;
  /* Full plinth + exterior stair clearance (2.35 m) on regular houses and 0.85 m on flush Atitlan houses */
  if (hitsWay(x, z, ry, w, d, isAtl ? 0.85 : 2.35)) return false;
  const ob = obbMake(x, z, ry, w, d, isAtl ? 0.04 : 0.55);
  for (const Q of placed) {
    if (obbOverlap(ob, Q.obb)) return false;
  }
  return true;
}

let houseSeq = 0;
let totalPeople = 0;
const TARGET_PEOPLE = 2420;

const streetOrder = ways.filter(w =>
  !/central walk|Sulfur Works Road/.test(w.tag)
).sort((a, b) => {
  const pri = w => (
    /Square ring/.test(w.tag) ? 0 :
    /Sipringz|southwest bench|southeast bench|east orchard|west north/.test(w.tag) ? 1 :
    /Avenue|Caravan|Mule Path/.test(w.tag) ? 2 : 3
  );
  return pri(a) - pri(b);
});

function pointOnWayAt(pts, cum, s) {
  if (s <= 0) return null;
  const tot = cum[cum.length - 1];
  if (s >= tot) return null;
  let lo = 0, hi = cum.length - 1;
  while (lo + 1 < hi) {
    const mid = (lo + hi) >> 1;
    if (cum[mid] <= s) lo = mid; else hi = mid;
  }
  const segLen = cum[hi] - cum[lo];
  const segSafe = segLen > 1e-6 ? segLen : 1;
  const t = (s - cum[lo]) / segSafe;
  const a = pts[lo], b = pts[hi];
  return {
    wx: a[0] + (b[0] - a[0]) * t,
    wz: a[1] + (b[1] - a[1]) * t,
    tx: (b[0] - a[0]) / segSafe,
    tz: (b[1] - a[1]) / segSafe
  };
}

for (let rowPass = 0; rowPass < 2; rowPass++) {
  for (let wi = 0; wi < streetOrder.length; wi++) {
    if (totalPeople >= TARGET_PEOPLE) break;
    const wy = streetOrder[wi];
    if (rowPass === 1 && /Square ring/.test(wy.tag)) continue;
    const rng = KRAND.stream(KRAND.child(SEED, `way:${wi}:r${rowPass}`));
    const pts = wy.pts;
    const cum = [0];
    for (let i = 1; i < pts.length; i++) {
      cum.push(cum[i - 1] + Math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]));
    }
    const totLen = cum[cum.length - 1];
    for (const side of [-1, 1]) {
      if (totalPeople >= TARGET_PEOPLE) break;
      const isSqRing = /Square ring/.test(wy.tag);
      let cursorEdge = 2.0;
      while (cursorEdge < totLen - 3.0) {
        if (totalPeople >= TARGET_PEOPLE) break;
        const probe = pointOnWayAt(pts, cum, cursorEdge + 3.0);
        if (!probe) break;
        /* Keep outer rural tails beyond the compact town core pastoral so village clusters organically around Market Square */
        if (probe.wx < -345 || probe.wx > 475 || probe.wz < -275 || probe.wz > 285) { cursorEdge += 8.0; continue; }
        const pnx = -probe.tz * side, pnz = probe.tx * side;
        if (isSqRing) {
          if ((probe.wx - MARKET_SQ.cx) * pnx + (probe.wz - MARKET_SQ.cz) * pnz < 0) break;
        }
        const q = quarterAt(probe.wx, probe.wz);
        const sl = slopeAt(probe.wx + pnx * 9, probe.wz + pnz * 9, 5);
        const pick = pickHouseKey(rng, q, sl, rowPass);
        const D = DIMS[pick.key];
        const gap = pick.atl ? (rng.next() < 0.15 ? 1.6 : 0.12) : (1.1 + rng.next() * 1.8);
        const centerS = cursorEdge + gap + D.w * 0.5;
        const at = pointOnWayAt(pts, cum, centerS);
        if (!at) break;
        const nx = -at.tz * side, nz = at.tx * side;
        const setback = rowPass === 0
          ? (wy.w * 0.5 + D.d * 0.5 + (pick.atl ? 1.45 : 3.35))
          : (wy.w * 0.5 + D.d * 0.5 + (pick.atl ? 12.6 : 17.5));
        const hx = at.wx + nx * setback, hz = at.wz + nz * setback;
        const hry = Math.atan2(-nx, -nz);

        if (canStandHouse(hx, hz, hry, D.w, D.d, pick.atl)) {
          const id = `thalaba:h:${houseSeq++}`;
          const kit = KIT_OF(pick.key);
          const v = Math.floor(rng.next() * 24);
          const gr = lotGroundRange(hx, hz, hry, D.w, D.d);
          placed.push({
            id, kit, key: pick.key, v,
            x: r3(hx), z: r3(hz), ry: r3(hry), y: r3(gr.hi),
            w: D.w, d: D.d, h: D.h,
            kind: 'house',
            wealth: pick.wealth,
            quarter: q,
            atl: pick.atl,
            obb: obbMake(hx, hz, hry, D.w, D.d, pick.atl ? 0.03 : 0.50)
          });
          totalPeople += (D.hh == null ? 6 : D.hh);
          cursorEdge = centerS + D.w * 0.5;
        } else {
          cursorEdge += 3.0;
        }
      }
    }
  }
}

/* ---- 8. Apply Slope-Sunk Forms, Neighbor-Aware Atitlan Frames, & Thalaba Murals ---- */
const FIXED_DROPS = { flat: 0, cellar: 1.5, one: 3.2, 'one-tall': 4.4, two: 6.0, 'two-tall': 7.2 };

const atlHouses = placed.filter(P => P.kind === 'house' && P.atl);
for (const P of atlHouses) {
  const edge = sd => {
    const f = [Math.sin(P.ry), Math.cos(P.ry)], r = [Math.cos(P.ry), -Math.sin(P.ry)], out = [];
    for (const a of [-0.4, 0, 0.4]) out.push(H(P.x + f[0] * sd * P.d * 0.5 + r[0] * a * P.w, P.z + f[1] * sd * P.d * 0.5 + r[1] * a * P.w));
    return out;
  };
  let F = edge(1), B = edge(-1);
  const mean = arr => arr.reduce((a, b) => a + b, 0) / arr.length;
  if (mean(F) > mean(B)) {
    P.ry = r3(P.ry + Math.PI);
    [F, B] = [B, F];
  }
  const fMax = surfMax(P.x, P.z, P.ry, [-P.w * 0.42, 0, P.w * 0.42], [P.d * 0.5 - 1.1, P.d * 0.5 - 0.3, P.d * 0.5 + 0.6]);
  const y = Math.max(Math.max(...B), fMax + 0.08);
  const drop = Math.max(0, y - Math.min(...F));
  const DT = XATMOD.takes(P.wealth || 'poor');
  let form = 'flat';
  for (const fk in DT) {
    if (drop < DT[fk].take[0] || DT[fk].drop < DT[form].drop) continue;
    if (fk !== 'cellar' && fk !== 'flat') {
      const pl = DT[fk].plinth == null ? 0.22 : DT[fk].plinth;
      if (y - DT[fk].drop + pl < fMax + 0.16) continue;
    }
    form = fk;
  }
  P.y = r3(y);
  P.drop = r3(drop);
  P.form = form;
  P.base = r3(y - DT[form].drop);
}

const regHouses = placed.filter(P => P.kind === 'house' && !P.atl);
for (const P of regHouses) {
  const edge = sd => {
    const f = [Math.sin(P.ry), Math.cos(P.ry)], r = [Math.cos(P.ry), -Math.sin(P.ry)], out = [];
    for (const a of [-0.4, 0, 0.4]) out.push(H(P.x + f[0] * sd * P.d * 0.5 + r[0] * a * P.w, P.z + f[1] * sd * P.d * 0.5 + r[1] * a * P.w));
    return out;
  };
  let F = edge(1), B = edge(-1);
  const mean = arr => arr.reduce((a, b) => a + b, 0) / arr.length;
  if (mean(F) > mean(B)) {
    P.ry = r3(P.ry + Math.PI);
    [F, B] = [B, F];
  }
  const gC = H(P.x, P.z), lo = Math.min(gC, ...F, ...B);
  const isAnd = /andean/.test(P.key);
  const fDoorMax = surfMax(P.x, P.z, P.ry, isAnd ? [-2.2, 0, 2.2, 3.8] : [-2.2, 0, 2.2], [P.d * 0.5 - 1.0, P.d * 0.5 - 0.2, P.d * 0.5 + 0.8]);
  const y = Math.max(fDoorMax + 0.22, gC - 1.5, lo, Math.min(Math.max(...B), Math.max(lo + 8.4, gC + 2.4)));
  const dropMin = Math.max(0, y - Math.min(...F));
  const dropDoor = Math.max(0, y - fDoorMax + 0.08);
  let form = 'flat', fDrop = 0;
  for (const fk in FIXED_DROPS) {
    const fd = FIXED_DROPS[fk];
    if (fk === 'cellar' ? dropMin >= fd : dropDoor >= fd) {
      if (fd >= fDrop) { form = fk; fDrop = fd; }
    }
  }
  const candKey = form === 'flat' ? P.key : `${P.key}~${form}`;
  if (form !== 'flat' && PACKS.xanadu[candKey + '#0']) {
    P.key = candKey;
    P.v = clampVariant('xanadu', candKey, P.v);
    P.form = form;
    P.base = r3(y - fDrop);
  } else {
    P.v = clampVariant('xanadu', P.key, P.v);
    P.form = 'flat';
  }
  P.y = r3(y);
  P.drop = r3(dropMin);
}

function groupTerraces(list, wlist) {
  const cand = list.filter(P => (P.kind === 'house' || P.kind === 'work') && !P.atl && P.base == null && !P.bridge);
  const pry = cand.map(P => {
    const fx = Math.sin(P.ry), fz = Math.cos(P.ry);
    return H(P.x + fx * P.d * 0.5, P.z + fz * P.d * 0.5) <= H(P.x - fx * P.d * 0.5, P.z - fz * P.d * 0.5) ? P.ry : P.ry + Math.PI;
  });
  const keep = cand.map(P => lotGroundRange(P.x, P.z, P.ry, P.w, P.d).lo < P.y - 0.25);
  const ax = r => ({ u: [Math.cos(r), -Math.sin(r)], v: [Math.sin(r), Math.cos(r)] });
  const Lt = cand.map(() => null), Rt = cand.map(() => null);
  for (let i = 0; i < cand.length; i++) {
    if (!keep[i]) continue;
    const A = cand[i], a = ax(pry[i]);
    for (let j = 0; j < cand.length; j++) {
      if (j === i || !keep[j]) continue;
      const B = cand[j];
      let dr = Math.abs(pry[i] - pry[j]) % (Math.PI * 2);
      if (Math.min(dr, Math.PI * 2 - dr) > 0.14) continue;
      const b = ax(pry[j]);
      const um = [(a.u[0] + b.u[0]) * 0.5, (a.u[1] + b.u[1]) * 0.5];
      const vm = [(a.v[0] + b.v[0]) * 0.5, (a.v[1] + b.v[1]) * 0.5];
      const ulRaw = Math.hypot(um[0], um[1]);
      const ul = ulRaw > 1e-9 ? ulRaw : 1e-9;
      um[0] /= ul; um[1] /= ul; vm[0] /= ul; vm[1] /= ul;
      const dx = B.x - A.x, dz = B.z - A.z;
      const du = dx * um[0] + dz * um[1], dv = dx * vm[0] + dz * vm[1];
      const dvE = Math.min(Math.abs(dv + (B.d - A.d) * 0.5), Math.abs(dv - (B.d - A.d) * 0.5));
      if (dvE > 3.0) continue;
      const g = Math.abs(du) - (A.w + B.w) * 0.5;
      if (g > 6.0 || g < -1.2) continue;
      const mx = (A.x + B.x) * 0.5, mz = (A.z + B.z) * 0.5;
      let crossesWay = false;
      for (const wy of wlist) {
        for (let k = 1; k < wy.pts.length; k++) {
          if (segDist(mx, mz, wy.pts[k - 1][0], wy.pts[k - 1][1], wy.pts[k][0], wy.pts[k][1]) < wy.w * 0.5 + 0.8) { crossesWay = true; break; }
        }
        if (crossesWay) break;
      }
      if (crossesWay) continue;
      const sc = Math.max(0, g) + dvE * 0.8;
      if (du > 0) { if (!Rt[i] || sc < Rt[i].s) Rt[i] = { j, s: sc }; }
      else { if (!Lt[i] || sc < Lt[i].s) Lt[i] = { j, s: sc }; }
    }
  }
  for (let i = 0; i < cand.length; i++) {
    if (Rt[i] && (!Lt[Rt[i].j] || Lt[Rt[i].j].j !== i)) Rt[i] = null;
    if (Lt[i] && (!Rt[Lt[i].j] || Rt[Lt[i].j].j !== i)) Lt[i] = null;
  }
  const seen = new Uint8Array(cand.length), runs = [];
  for (let i = 0; i < cand.length; i++) {
    if (seen[i] || !keep[i] || Lt[i] || !Rt[i]) continue;
    const ch = [];
    for (let c = i; c != null && !seen[c]; c = Rt[c] ? Rt[c].j : null) { seen[c] = 1; ch.push(c); }
    if (ch.length < 2) continue;
    const tid = 't' + runs.length;
    ch.forEach((ci, ord) => {
      cand[ci].terrace = tid;
      cand[ci].tord = ord;
      cand[ci].pry = r3(pry[ci]);
    });
    runs.push({ id: tid, n: ch.length });
  }
  cand.forEach((P, i) => { if (keep[i] && P.pry == null) P.pry = r3(pry[i]); });
  return runs;
}

/* Neighbor-aware Atitlan frames + Thalaba signature murals (sulfur-expedition, spring-terraces, Kubla Khan, grain-sun & naturalistic) */
const solidLots = placed.filter(Q => Q.kind !== 'stall');
function hasSideNb(P, sd) {
  const r = [Math.cos(P.ry), -Math.sin(P.ry)], f = [Math.sin(P.ry), Math.cos(P.ry)];
  return solidLots.some(Q => {
    if (Q === P) return false;
    const du = ((Q.x - P.x) * r[0] + (Q.z - P.z) * r[1]) * sd;
    if (du <= 0) return false;
    const c = Math.abs(Math.cos(Q.ry - P.ry)), sn = Math.abs(Math.sin(Q.ry - P.ry));
    const qw = Q.w * c + Q.d * sn, qd = Q.d * c + Q.w * sn;
    if (du - (P.w + qw) * 0.5 > 2.2) return false;
    const dv = Math.abs((Q.x - P.x) * f[0] + (Q.z - P.z) * f[1]);
    if ((P.d + qd) * 0.5 - dv < 3.0) return false;
    return Q.y >= P.y - 2.5;
  });
}

const MURAL_WEIGHTS = [
  ['sulfur-expedition', 11],
  ['spring-terraces', 11],
  ['grain-sun', 5],
  ['pleasure-dome', 3],
  ['sacred-alph', 3],
  ['flora-vine', 3],
  ['volcano-lake', 2],
  ['stepped-fret', 2],
  ['kaleido-star', 2]
];
const MURAL_TOT = MURAL_WEIGHTS.reduce((a, e) => a + e[1], 0);

for (const P of atlHouses) {
  const nbW = hasSideNb(P, -1), nbE = hasSideNb(P, 1);
  P.frame = nbW && nbE ? 'row' : (nbW ? 'end' : (nbE ? 'endw' : 'free'));
  const tag = P.frame + (P.form === 'flat' ? '' : '+' + P.form);
  const fullKey = P.key + '~' + tag;
  P.key = PACKS['xanadu-atitlan'][fullKey + '#0'] ? fullKey : (P.key + '~' + P.frame);
  P.v = clampVariant('xanadu-atitlan', P.key, P.v);
  if (P.frame !== 'row') {
    const s = KRAND.child(SEED, 'mural:' + P.id);
    let rv = KMODHOUSE.u(s, 'tb.mural', 0) * MURAL_TOT;
    let pick = MURAL_WEIGHTS[0][0];
    for (const e of MURAL_WEIGHTS) {
      rv -= e[1];
      if (rv <= 0) { pick = e[0]; break; }
    }
    P.mural = 'xatM_' + pick.replace(/-/g, '_');
  }
}

/* ---- 9. Prune Any Unlined Outer Branch Street Tails While Keeping 1-Component Connectivity ---- */
function wayPartsCount(wlist) {
  const pts = [], par = wlist.map((_, i) => i);
  const find = i => par[i] === i ? i : (par[i] = find(par[i]));
  wlist.forEach((w, wi) => {
    for (let i = 0; i < w.pts.length; i++) pts.push([w.pts[i][0], w.pts[i][1], wi]);
  });
  for (let i = 0; i < pts.length; i++) {
    for (let j = i + 1; j < pts.length; j++) {
      if (find(pts[i][2]) === find(pts[j][2])) continue;
      if (Math.hypot(pts[i][0] - pts[j][0], pts[i][1] - pts[j][1]) < (wlist[pts[i][2]].w + wlist[pts[j][2]].w) * 0.5 + 4.0) {
        par[find(pts[j][2])] = find(pts[i][2]);
      }
    }
  }
  return new Set(wlist.map((_, i) => find(i))).size;
}

function isNearBuilding(x, z, dist) {
  for (const P of solidLots) {
    if (Math.hypot(P.x - x, P.z - z) - Math.hypot(P.w, P.d) * 0.5 < dist) return true;
  }
  return false;
}

const baseComp = wayPartsCount(ways);
for (let i = ways.length - 1; i >= 0; i--) {
  const wy = ways[i];
  if (!/^branch /.test(wy.tag)) continue;
  const on = wy.pts.map(p => isNearBuilding(p[0], p[1], 18.0));
  const last = on.lastIndexOf(true);
  let keptLen = 0;
  for (let k = 1; k <= last && k < wy.pts.length; k++) {
    keptLen += Math.hypot(wy.pts[k][0] - wy.pts[k - 1][0], wy.pts[k][1] - wy.pts[k - 1][1]);
  }
  if (!on.slice(1).some(Boolean) || keptLen < 36.0) {
    const cand = ways.filter((_, j) => j !== i);
    if (wayPartsCount(cand) <= baseComp) { ways.splice(i, 1); continue; }
  }
  if (last >= 2 && last + 2 < wy.pts.length) {
    const old = wy.pts;
    wy.pts = old.slice(0, last + 2);
    if (wayPartsCount(ways) > baseComp) wy.pts = old;
  }
}

/* ---- 10. Oil-Lantern / Devisers' Brass Streetlamps Along Market Square & Principal Avenues ---- */
const lamps = [];
for (const wy of ways) {
  if (!wy.lit) continue;
  let acc = 10.0;
  for (let i = 1; i < wy.pts.length; i++) {
    const a = wy.pts[i - 1], b = wy.pts[i];
    const L = Math.hypot(b[0] - a[0], b[1] - a[1]);
    if (L < 0.2) continue;
    while (acc <= L) {
      const t = acc / L;
      const px = a[0] + (b[0] - a[0]) * t, pz = a[1] + (b[1] - a[1]) * t;
      if (pz > -260 && px > -380 && px < 490) {
        const nx = -(b[1] - a[1]) / L, nz = (b[0] - a[0]) / L;
        const lx = px + nx * (wy.w * 0.5 + 0.65), lz = pz + nz * (wy.w * 0.5 + 0.65);
        const ly = H(lx, lz);
        if (!hitsWay(lx, lz, 0, 0.5, 0.5, -0.2)) {
          lamps.push({ x: r3(lx), y: r3(ly), z: r3(lz), ry: r3(Math.atan2(-nx, -nz)) });
        }
      }
      acc += 28.0;
    }
    acc -= L;
  }
}

/* ---- 11. Group Shared Terraces, Verify Zero Lot-in-Road Hits, & Write town-laid.json ---- */
const terraces = groupTerraces(placed, ways);

/* Final invariant check: ZERO land lots (including 1.65 m plinth apron on non-Atitlan lots) encroach on any road */
for (const P of placed) {
  if (P.bridge || P.kind === 'stall') continue;
  const checkPad = P.atl ? 0.55 : 1.65;
  const hit = hitsWay(P.x, P.z, P.ry, P.w, P.d, checkPad - 0.35);
  if (hit) {
    throw new Error(`Post-lay road encroachment (${hit}): ${P.id} (${P.key}) at (${P.x}, ${P.z})`);
  }
}

const cleanLots = placed.map(P => {
  const L = {
    id: P.id, kit: P.kit, key: P.key, v: P.v,
    x: P.x, z: P.z, ry: P.ry, y: P.y,
    w: P.w, d: P.d, h: P.h,
    kind: P.kind, quarter: P.quarter
  };
  if (P.wealth) L.wealth = P.wealth;
  if (P.why) L.why = P.why;
  if (P.mural) L.mural = P.mural;
  if (P.base != null) { L.base = P.base; L.form = P.form; L.drop = P.drop; }
  if (P.frame) L.frame = P.frame;
  if (P.pry != null) L.pry = P.pry;
  if (P.terrace) { L.terrace = P.terrace; L.tord = P.tord; }
  if (P.bridge) L.bridge = true;
  return L;
});

const houseLots = cleanLots.filter(L => L.kind === 'house');
const byQuarter = {}, byWealth = { poor: 0, middle: 0, rich: 0 }, byMural = {}, byKit = {};
for (const L of cleanLots) {
  byKit[L.kit] = (byKit[L.kit] == null ? 0 : byKit[L.kit]) + 1;
}
for (const L of houseLots) {
  byQuarter[L.quarter] = (byQuarter[L.quarter] == null ? 0 : byQuarter[L.quarter]) + 1;
  if (L.wealth) byWealth[L.wealth] = (byWealth[L.wealth] == null ? 0 : byWealth[L.wealth]) + 1;
  if (L.mural) byMural[L.mural] = (byMural[L.mural] == null ? 0 : byMural[L.mural]) + 1;
}

const doc = {
  format: 'krator-thalaba-town-laid',
  version: 1,
  from: 'settlements/thalaba/world/lay_town.js',
  id: 'shvo49k0y2',
  key: 'thalaba',
  name: 'Thalaba',
  subtitle: 'Spring-Line Market Town of the Rare Devisers & Gateway to Godshearth',
  frame: {
    origin_sphere: G.origin_sphere,
    origin_scene: G.origin_scene,
    drawn_pin_sphere: G.drawn_pin_sphere,
    rot_rad: G.rot_rad,
    datum_m: G.datum_m,
    pin_height_m: G.pin_height_m,
    fit: 'drawn'
  },
  squares: {
    market: MARKET_SQ
  },
  waterworks: {
    baoli: BAOLI,
    springs: SPRINGS,
    leat: LEAT_PTS,
    threshing_floors: THRESHING_FLOORS
  },
  river_pts: RIVER_PTS,
  lots: cleanLots,
  terraces,
  ways,
  lamps,
  census: {
    houses: houseLots.length,
    people: totalPeople,
    target_people: 2400,
    atitlan_houses: atlHouses.length,
    regular_houses: regHouses.length,
    terrace_runs: terraces.length,
    civic_landmarks: cleanLots.filter(L => L.kind === 'civic').length,
    works: cleanLots.filter(L => L.kind === 'work').length,
    stalls: cleanLots.filter(L => L.kind === 'stall').length,
    ways: ways.length,
    way_components: wayPartsCount(ways),
    lamps: lamps.length,
    springs: SPRINGS.length,
    threshing_floors: THRESHING_FLOORS.length,
    by_kit: byKit,
    by_quarter: byQuarter,
    by_wealth: byWealth,
    by_mural: byMural
  }
};

const args = process.argv.slice(2);
const outRel = args.includes('--out') ? args[args.indexOf('--out') + 1] : path.join('godot', 'data', 'thalaba', 'town-laid.json');
fs.writeFileSync(path.join(ROOT, outRel), JSON.stringify(doc, null, 1) + '\n', 'utf8');
console.log('thalaba lay_town:', JSON.stringify(doc.census, null, 2));
