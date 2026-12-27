#!/usr/bin/env node
/* node settlements/pher/world/lay_town.js [--out godot/data/pher/town-laid.json]
   [G data] PHER ON THE DRAWN OPEN-WORLD GROUND (spher0north1, pop. ~6,000, seat of Province P7 North-Shor).
   Lays out Pher directly on godot/data/pher/town-ground.{json,bin} (right-handed shore-aligned frame at the -520.0 m
   waterline landing: +x ESE along shore toward Mauth, -x WNW toward Cocoa & Thalaba, +z SSW out into Lake Erehwon,
   -z NNE inland up the valley & spur plateau, y metres above lake level -520.0 m).
   Organised around TWO MAIN SQUARES joined by the Lamp-Lit Climbing Avenue (15% of the Sultan's oil licence, T.lit):
     1. THE LOWER MAIN SQUARE (North-Shore Fair Ground & Daily Bazaar, x ~ -8, z ~ -156, y ~ +5.5 m, 3.2% natural grade)
        behind the Three Harbour Quays, Customs House, Boat Slip, Strand Bridge over the Swit Sitrim (xd.river.9),
        Fair Warehouses, Cacao Roasting/Pressing Houses, Oil-Licence Generator, Tithe Granaries, and Caravanserai;
     2. THE UPPER MAIN SQUARE (Provincial Citadel & Temple Belvedere, x ~ -436, z ~ -476, y ~ +128 m, 4.0% plateau)
        anchored by the Temple of the Decree, Palace of the Sultan's Heir (xa_cit_vizier), Ceremonial Palace Gate,
        Walled Rill Garden, and Guard Barracks, continuing via the Upper Stream Bridge & Waystation toward Thalaba;
     3. Branching streets, contour terraces, and stepped alleys across six hillside & waterfront quarters (~760 houses,
        ~6,000 citizens), combining Atitlan painted mural houses (with Pher's harbour-sails & cacao-harvest murals,
        Kubla Khan themes, and naturalistic lake murals) with slope-sunk Xanadu/Andean/Turkish houses on shared terraces. */
'use strict';

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
const KRAND = globalThis.KRAND;
const _kmh = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const KMODHOUSE = (_kmh && _kmh.u) ? _kmh : globalThis.KMODHOUSE;
const XATMOD = require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88ob-xat-record.js'));
const SEED = 843912;

/* ---- 1. Load right-handed drawn ground & Swit Sitrim river trace (xd.river.9) ---- */
const G = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'pher', 'town-ground.json'), 'utf8'));
const GB = fs.readFileSync(path.join(ROOT, 'godot', 'data', 'pher', 'town-ground.bin'));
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

/* Coarse 10 m grid upper envelope so doors stay unburied on both 4 m town-ground and 10 m/16 m world chunks */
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

function shoreZ(x) {
  for (let z = -160; z <= 360; z += 1.5) {
    if (H(x, z) <= 0.05) return z;
  }
  return 360;
}

/* Transform drawn sphere coordinates into Pher's right-handed shore-aligned frame */
const bRad = G.open_bearing_deg * Math.PI / 180;
const EZ = [Math.sin(bRad), -Math.cos(bRad)];
const EX = [EZ[1], -EZ[0]];
function sphereToPher(sx, sz) {
  const dx = sx - G.landing_sphere[0], dz = sz - G.landing_sphere[1];
  return [dx * EX[0] + dz * EX[1], dx * EZ[0] + dz * EZ[1]];
}

const RIVER_PTS = [];
for (const rv of (DRAWN_IDX.rivers || [])) {
  if (rv.id === 'xd.river.9') {
    for (const p of rv.pts) {
      const q = sphereToPher(p[0], p[1]);
      if (q[0] >= G.x0 - 80 && q[0] <= G.x1 + 80 && q[1] >= G.z0 - 80 && q[1] <= G.z1 + 80) {
        RIVER_PTS.push([+q[0].toFixed(2), +q[1].toFixed(2)]);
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
for (const kid of ['xanadu', 'xanadu-atitlan', 'xanadu-citadel', 'xanadu-temples']) {
  const p = path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits', kid + '.glb.json');
  PACKS[kid] = fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, 'utf8')).prototypes : {};
}

const KIT_OF = k => (k === 'xa_cit_vizier' || k === 'xa_timber_yard' ? 'xanadu-citadel' :
  /^xa_atl_/.test(k) ? 'xanadu-atitlan' :
  /^xa_temple_(town|chapel)$/.test(k) ? 'xanadu-temples' : 'xanadu');

const DIMS = {
  xa_atl_poor: { w: 5, d: 8, h: 12, hh: 6 },
  xa_atl_middle: { w: 7, d: 9.5, h: 16, hh: 8 },
  xa_atl_rich: { w: 9, d: 11, h: 17, hh: 11 },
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
  xa_harbour_quay: { w: 34, d: 14, h: 9 },
  xa_quay: { w: 34, d: 16, h: 8 },
  xa_ghat: { w: 24, d: 16, h: 4 },
  xa_boatshed: { w: 18, d: 20, h: 9 },
  xa_slipway: { w: 24, d: 32, h: 6 },
  xa_bridge: { w: 13, d: 20, h: 3 },
  xa_warehouse: { w: 30, d: 20, h: 11 },
  xa_customs_house: { w: 22, d: 18, h: 10 },
  xa_fermentary: { w: 20, d: 18, h: 7 },
  xa_fish_racks: { w: 16, d: 11, h: 3.6 },
  xa_generator: { w: 36, d: 24, h: 16 },
  xa_guild_farm: { w: 34, d: 26, h: 14 },
  xa_granary: { w: 16, d: 16, h: 8 },
  xa_caravanserai: { w: 54, d: 56, h: 17 },
  xa_corral: { w: 20, d: 20, h: 1.4 },
  xa_pens: { w: 14, d: 14, h: 1.5 },
  xa_temple_ortakoy: { w: 60, d: 44, h: 26 },
  xa_teahouse: { w: 16, d: 16, h: 8 },
  xa_bath: { w: 34, d: 38, h: 17 },
  xa_temple: { w: 34, d: 32, h: 19 },
  xa_vizier: { w: 44, d: 56, h: 20 },
  xa_cit_vizier: { w: 46, d: 94, h: 20 },
  xa_palace_gate: { w: 30, d: 22, h: 26 },
  xa_rill_garden: { w: 28, d: 44, h: 9 },
  xa_watch: { w: 26, d: 20, h: 20 },
  xa_barracks: { w: 36, d: 34, h: 11 },
  xa_barge: { w: 36, d: 14, h: 8 },
  xa_lighthouse: { w: 16, d: 16, h: 36 },
  xa_wayside_shrine: { w: 6, d: 6, h: 4 },
  xa_stall: { w: 5, d: 4, h: 3 },
  xa_orchard_plot: { w: 30, d: 24, h: 10 },
  xa_lake_barge: { w: 15, d: 20, h: 8 },
  xa_launch: { w: 5, d: 15, h: 7.5 },
  xa_dugout: { w: 2, d: 8, h: 1.6 }
};

function clampVariant(kit, key, v) {
  const P = PACKS[kit] || {};
  let cnt = 0;
  while (P[key + '#' + cnt]) cnt++;
  if (cnt <= 0) return 0;
  return ((v | 0) % cnt + cnt) % cnt;
}

const r3 = v => Math.round(v * 1000) / 1000;

/* ---- 3. OBB collision & keep-out spatial index ---- */
const placed = [];
const ways = [];
const greenZones = []; /* [{cx, cz, rx, rz}] oval/box plaza & park keep-outs */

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
  const p = pad == null ? 1.1 : pad;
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

/* ---- 4. Define the Two Main Squares ---- */
const LOWER_SQ = { cx: -8, cz: -158, rx: 56, rz: 44 };
const UPPER_SQ = { cx: -436, cz: -476, rx: 46, rz: 36 };
greenZones.push({ cx: LOWER_SQ.cx, cz: LOWER_SQ.cz, rx: LOWER_SQ.rx - 4, rz: LOWER_SQ.rz - 4, oval: true });
greenZones.push({ cx: UPPER_SQ.cx, cz: UPPER_SQ.cz, rx: UPPER_SQ.rx - 4, rz: UPPER_SQ.rz - 4, oval: true });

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

/* ---- 5. Build Primary Street Skeleton Connecting Both Main Squares, Harbour, & Thalaba Road ---- */
/* 5a. Lower Main Square Oval Ring & Crosswalk */
addWay('main', 7.5, 'the Lower Fair Square ring', ovalPts(LOWER_SQ.cx, LOWER_SQ.cz, LOWER_SQ.rx, LOWER_SQ.rz, 36), true);
addWay('lane', 4.5, 'the Lower Fair central walk', [
  [LOWER_SQ.cx, LOWER_SQ.cz + LOWER_SQ.rz],
  [LOWER_SQ.cx, LOWER_SQ.cz - LOWER_SQ.rz]
], false);

/* 5b. Upper Main Square Oval Ring & Crosswalk */
addWay('main', 7.5, 'the Upper Civic Square ring', ovalPts(UPPER_SQ.cx, UPPER_SQ.cz, UPPER_SQ.rx, UPPER_SQ.rz, 32), true);
addWay('lane', 4.5, 'the Upper Square ceremonial walk', [
  [UPPER_SQ.cx - UPPER_SQ.rx, UPPER_SQ.cz],
  [UPPER_SQ.cx + UPPER_SQ.rx, UPPER_SQ.cz]
], false);

/* 5c. Waterfront Strand Avenue (following the natural harbour cove shoreline + crossing Swit Sitrim on the Strand Bridge, curving behind Pilgrims' House) */
const strandPts = [];
for (let x = -595; x <= 212; x += 24) {
  let zs = shoreZ(x) - 24;
  /* Smooth cove indentation & bridge crossing at x ~ -215..-185 */
  if (x >= -330 && x <= -110) {
    zs = Math.min(zs, -66 - 18 * Math.exp(-Math.pow((x + 250) / 70, 2)));
  }
  /* Guarantee dry ground >= +2.0 m */
  while (H(x, zs) < 2.2 && zs > -165) zs -= 3;
  strandPts.push([x, +zs.toFixed(1)]);
}
strandPts.push([228, -56]);
addWay('main', 7.5, 'the Strand Avenue', strandPts, true);

/* 5d. Harbour Market Avenue: Quay Landing -> Lower Main Square South Gate */
addWay('avenue', 9.5, 'the Harbour Market Avenue', [
  [12, shoreZ(12) - 13],
  [4, -35],
  [-4, -76],
  [LOWER_SQ.cx, LOWER_SQ.cz + LOWER_SQ.rz]
], true);

/* Secondary Quay Connectors (Cargo Quay & Pilgrim/Ghat Quay routed cleanly outside Fair Warehouses & Cacao Houses) */
addWay('side', 6.0, 'the Cargo Quay approach', [
  [-56, shoreZ(-56) - 12],
  [-68, -48],
  [-72, -88],
  [LOWER_SQ.cx - LOWER_SQ.rx, LOWER_SQ.cz]
], true);
addWay('side', 6.0, 'the Pilgrim Quay & Cacao lane', [
  [84, shoreZ(84) - 13],
  [88, -58],
  [96, -128],
  [88, -168]
], false);

/* 5e. Valley Caravan Avenue: Lower Main Square North Gate -> Tithe Granaries -> North-Shore Caravanserai */
addWay('avenue', 8.5, 'the Valley Caravan Avenue', [
  [LOWER_SQ.cx, LOWER_SQ.cz - LOWER_SQ.rz],
  [-8, -244],
  [-10, -315],
  [-12, -354]
], true);
addWay('side', 5.5, 'the Caravanserai yard loop', [
  [-12, -354],
  [-76, -360],
  [-78, -422],
  [-66, -456],
  [38, -456],
  [42, -418],
  [36, -366],
  [-12, -354]
], false);

/* 5f. THE LAMP-LIT CLIMBING AVENUE (Lower Square & Generator -> 3 Contour Switchbacks -> Ceremonial Palace Gate -> Upper Square South Gate) */
const climbingWay = addWay('avenue', 8.0, 'the Lamp-Lit Climbing Avenue', [
  [LOWER_SQ.cx - LOWER_SQ.rx, LOWER_SQ.cz],
  [-82, -168],
  [-104, -245],
  [-116, -350],
  [-124, -448],
  [-148, -472],
  [-168, -445],
  [-172, -340],
  [-176, -230],
  [-198, -206],
  [-222, -232],
  [-234, -345],
  [-246, -458],
  [-272, -482],
  [-296, -450],
  [-312, -395],
  [-365, -392],
  [-422, -394],
  [UPPER_SQ.cx, -404],
  [UPPER_SQ.cx, UPPER_SQ.cz + UPPER_SQ.rz]
], true);

/* 5g. Upper Thalaba Road: Upper Square West Gate -> Upper Swit Sitrim Bridge -> Top-Turn Waystation Teahouse */
const thalabaWay = addWay('main', 7.5, 'the Thalaba Road', [
  [UPPER_SQ.cx - UPPER_SQ.rx, UPPER_SQ.cz],
  [-525, -488],
  [-585, -552],
  [-665, -622],
  [-765, -655],
  [-831, -673], /* crosses xd.river.9 cleanly on Upper Stream Bridge */
  [-895, -700],
  [-965, -722],
  [-1055, -760]
], false);

/* 5h. Branching Neighbourhood Streets & Contour Alleys (radiating off Lower Square, Climbing Avenue, Strand, & Upper Square) */
const branchSpecs = [
  /* Lower Valley & East Flank branches */
  ['side', 5.5, 'branch east valley lower', [[LOWER_SQ.cx + LOWER_SQ.rx, LOWER_SQ.cz], [88, -168], [116, -235], [122, -325]]],
  ['side', 5.2, 'branch east valley upper', [[-8, -244], [68, -244], [96, -320], [92, -415]]],
  ['alley', 3.8, 'branch granary east alley', [[-10, -322], [58, -328], [64, -395]]],
  ['side', 5.5, 'branch east cove terrace 1', [[88, -58], [152, -62], [228, -56], [308, -48], [385, -18]]],
  ['side', 5.0, 'branch east cove terrace 2', [[88, -168], [145, -142], [225, -122], [315, -104], [395, -82]]],
  ['alley', 3.8, 'branch pilgrims hill alley', [[228, -56], [248, -122], [262, -188], [340, -172]]],
  ['alley', 3.8, 'branch east headland lane', [[308, -48], [355, -104], [435, -88], [465, -32]]],

  /* Switchback cross-stairs & compact upper-valley contour behind Caravanserai */
  ['alley', 3.6, 'branch climbing stair south', [[-104, -245], [-176, -230]]],
  ['alley', 3.6, 'branch climbing stair mid', [[-116, -350], [-172, -340], [-234, -345]]],
  ['side', 4.8, 'branch north caravanserai terrace', [[-124, -448], [-86, -482], [-8, -486], [38, -456]]],

  /* Upper Main Square branching avenues & spur streets (routed cleanly around Heir's Palace, Temple, & Barracks) */
  ['side', 5.6, 'branch upper north avenue', [[-525, -488], [-554, -552], [-512, -636], [-452, -688]]],
  ['side', 5.2, 'branch upper northeast terrace', [[-365, -392], [-324, -458], [-324, -545], [-362, -622], [-452, -688]]],
  ['alley', 3.8, 'branch upper northwest lane', [[-554, -552], [-592, -595], [-626, -615]]],
  ['side', 5.5, 'branch upper south belvedere', [[-422, -394], [-458, -338], [-515, -298]]],
  ['alley', 3.8, 'branch upper southwest overlook', [[-525, -488], [-565, -420], [-555, -350]]],
  ['alley', 3.8, 'branch upper east ridge', [[-365, -392], [-318, -332], [-348, -280]]],

  /* Western Headland & Boat-Slip Quarter: single inland terrace lane to Two Horns' Factor House + Lighthouse spur */
  ['side', 5.0, 'branch two horns lane', [strandPts.find(p => p[0] >= -340), [-395, -56], [-455, -88], [-525, -76]]],
  ['alley', 3.8, 'branch lighthouse approach', [strandPts[0], [-618, 66]]]
];
for (const [cls, w, tag, pts] of branchSpecs) addWay(cls, w, tag, pts, false);

/* ---- 6. Place All 17 Major Landmarks First (Hard Keep-Outs, Level-Ground Seated, Overlap-Checked) ---- */
function placeLandmark(id, key, x, z, ry, kind, quarter, why, opts) {
  const op = opts || {};
  const D = DIMS[key];
  if (!D) throw new Error('Unknown kit key: ' + key);
  const kit = KIT_OF(key);
  const v = clampVariant(kit, key, op.v == null ? 0 : op.v);
  const gr = lotGroundRange(x, z, ry, D.w, D.d);
  let y = gr.hi;
  let water = !!op.water;
  if (water) {
    y = op.y != null ? op.y : 1.25;
  } else if (op.bridge) {
    const fx = Math.sin(ry), fz = Math.cos(ry);
    const hA = H(x - fx * D.d * 0.5, z - fz * D.d * 0.5);
    const hB = H(x + fx * D.d * 0.5, z + fz * D.d * 0.5);
    y = Math.max(gr.hi, hA, hB) + 0.16;
  } else if (op.gate) {
    /* Through-arch gatehouse: stone base slab is 0.6 m thick; seat off the downhill approach edge so threshold step <= 0.30 m */
    const fxG = Math.sin(ry), fzG = Math.cos(ry);
    const hLow = Math.min(H(x, z), H(x - fxG * 6.5, z - fzG * 6.5), H(x + fxG * 6.5, z + fzG * 6.5));
    y = hLow - 0.32;
  } else {
    /* Sink large civic/work buildings gently into cross-slope so downhill plinths stay low & dignified */
    const cut = Math.min(op.maxCut != null ? op.maxCut : 2.6, gr.span * 0.45);
    y = Math.max(1.6, gr.hi - cut);
  }
  /* Canonical downhill podium orientation pry for XsLakePlinths */
  const fx = Math.sin(ry), fz = Math.cos(ry);
  const pry = H(x + fx * D.d * 0.5, z + fz * D.d * 0.5) <= H(x - fx * D.d * 0.5, z - fz * D.d * 0.5) ? ry : ry + Math.PI;
  if (!water && !op.bridge && !op.gate) {
    const hitRoad = hitsWay(x, z, ry, D.w, D.d, 1.85);
    if (hitRoad) {
      throw new Error(`Landmark hits road (${hitRoad}): ${id} at (${x}, ${z})`);
    }
  }
  const tightObb = obbMake(x, z, ry, D.w, D.d, 0.25);
  for (const Q of placed) {
    if (Q.water && water && (Q.key === 'xa_barge' || key === 'xa_barge')) continue;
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
    quarter: quarter || 'harbour',
    why,
    pry: r3(pry),
    obb: obbMake(x, z, ry, D.w, D.d, op.pad != null ? op.pad : 2.2)
  };
  if (water) rec.water = true;
  if (op.bridge) rec.bridge = true;
  if (op.gate) rec.gate = true;
  placed.push(rec);
  return rec;
}

/* A. Harbour Cove, Strand Bridge, Boat Slip, & Headlands */
{
  const strandWay = ways.find(w => w.tag === 'the Strand Avenue');
  const zQ1 = shoreZ(-56), zQ2 = shoreZ(12), zQ3 = shoreZ(84), zGh = shoreZ(132);
  placeLandmark('pher:quay:cargo', 'xa_harbour_quay', -56, zQ1 - 2, 0, 'civic', 'harbour', 'the Cargo Quay (cross-lake run to Erehwon)', { water: true, y: 1.3 });
  placeLandmark('pher:quay:launches', 'xa_quay', 12, zQ2 - 2, 0, 'civic', 'harbour', 'the Market-Round Launches\' Landing', { water: true, y: 0, v: 0 });
  placeLandmark('pher:quay:pilgrims', 'xa_quay', 84, zQ3 - 2, 0, 'civic', 'harbour', 'the Pilgrim Launches\' Berth (to Gret-Ail)', { water: true, y: 0, v: 1 });
  placeLandmark('pher:ghat:main', 'xa_ghat', 132, zGh - 3, 0, 'civic', 'harbour', 'the Landing Ghat beside the dugout beach', { water: true, y: 1.2 });

  /* Fish-drying racks behind the gravel dugout beach (seaward of the Strand Avenue) */
  for (let i = 0; i < 3; i++) {
    const fx = 166 + i * 22, fz = shoreZ(fx) - 7.0;
    placeLandmark('pher:work:fishracks:' + i, 'xa_fish_racks', fx, fz, 0, 'work', 'harbour', 'fish-salting & drying racks (ph.fishing)', { v: i, pad: 1.4 });
  }

  /* Strand Bridge snapped to exact intersection of the Strand Avenue & Swit Sitrim (xd.river.9) */
  const brStrand = intersectPolylines(strandWay.pts, RIVER_PTS);
  placeLandmark('pher:bridge:strand', 'xa_bridge', brStrand.x, brStrand.z, brStrand.ry, 'civic', 'harbour', 'the Strand Bridge over the Swit Sitrim', { bridge: true, v: 1, pad: 1.0 });

  /* Boat Slip & Caulkers' Sheds on sheltered western cove shore */
  for (let i = 0; i < 2; i++) {
    const bx = -392 - i * 32, bz = shoreZ(bx) - 3;
    const sl = (shoreZ(bx + 12) - shoreZ(bx - 12)) / 24;
    const bry = Math.atan2(-sl, 1);
    placeLandmark('pher:work:boatshed:' + i, 'xa_boatshed', bx, bz, bry, 'work', 'headland', 'boat slip & caulkers\' shed (ph.slip)', { water: true, y: 1.25, v: i });
  }
  {
    const sx = -458, sz = shoreZ(sx) + 2;
    const sl = (shoreZ(sx + 12) - shoreZ(sx - 12)) / 24;
    placeLandmark('pher:work:slipway', 'xa_slipway', sx, sz, Math.atan2(-sl, 1), 'work', 'headland', 'the North-Shore hull repair slipway', { water: true, y: 0.9 });
  }

  /* Western Headland: Harbour Lighthouse, Watch Post, & Two Horns' Factor House */
  placeLandmark('pher:civic:lighthouse', 'xa_lighthouse', -632, 76, 0.35, 'civic', 'headland', 'the Harbour Lighthouse on the west headland', { pad: 3.0 });
  placeLandmark('pher:civic:watch_head', 'xa_watch', -582, 42, 0.35, 'civic', 'headland', 'the Headland Watch Post', { pad: 2.5 });
  placeLandmark('pher:civic:two_horns', 'xa_rich_b', -472, -62, 0.25, 'civic', 'headland', 'the Two Horns\' Factor House (horns.pher)', { pad: 2.5 });

  /* Eastern Cove: Strand Teahouse, Pilgrims' House of the Azure Dream (Ortakoy waterfront sea-quay!), Public Bath, Heir's Water-Stair & Royal Barge */
  placeLandmark('pher:civic:teahouse_strand', 'xa_teahouse', 152, -38, 0, 'civic', 'pilgrims', 'the Strand Teahouse', { pad: 2.0 });
  const zPH = shoreZ(266);
  placeLandmark('pher:civic:pilgrims_house', 'xa_temple_ortakoy', 266, zPH - 18, 0.04, 'civic', 'pilgrims', 'the Pilgrims\' House of the Azure Dream, facing Gret-Ail from its sea-quay', { pad: 2.6, maxCut: 3.4 });
  placeLandmark('pher:civic:bath', 'xa_bath', 188, -96, 0, 'civic', 'pilgrims', 'the Public Bath of Lower Pher', { pad: 2.5 });
  const zWS = shoreZ(344);
  placeLandmark('pher:civic:water_stair', 'xa_quay', 344, zWS - 2, -0.08, 'civic', 'pilgrims', 'the Heir\'s Water-Stair (royal court landing)', { water: true, y: 0, v: 2 });
  placeLandmark('pher:civic:heir_barge', 'xa_barge', 346, zWS + 26, Math.PI * 0.48, 'civic', 'pilgrims', 'the Royal Court Barge moored off the Water-Stair', { water: true, y: 0.05 });
}

/* B. Lower Main Square — North-Shore Fair Ground, Bazaar Rows, Warehouses, Cacao Houses, Generator, Granaries, & Caravanserai */
{
  placeLandmark('pher:civic:customs', 'xa_customs_house', 64, -44, 0.04, 'civic', 'harbour', 'the Harbour Master & Customs House', { pad: 2.0 });
  placeLandmark('pher:work:warehouse_fair', 'xa_warehouse', 32, -44, 0, 'work', 'fair', 'the North-Shore Fair Warehouse', { v: 0, pad: 2.0 });
  placeLandmark('pher:work:warehouse_horns', 'xa_warehouse', 32, -72, 0, 'work', 'fair', 'the Two Horns\' Waterfront Store', { v: 1, pad: 2.0 });

  /* Cacao Roasting & Pressing Houses (cacao cakes) on the east flank of the Lower Fair Square */
  placeLandmark('pher:work:cacao_0', 'xa_fermentary', 68, -126, -Math.PI * 0.5, 'work', 'fair', 'the Pher Cacao Roasting & Pressing House', { v: 0, pad: 1.8 });
  placeLandmark('pher:work:cacao_1', 'xa_fermentary', 68, -192, -Math.PI * 0.5, 'work', 'fair', 'the Cacao Cake Press & Drying Hall', { v: 1, pad: 1.8 });

  /* Oil-Licence Dynamo / Generator House on the west gate of the Lower Square (start of the Lit Climbing Avenue) */
  placeLandmark('pher:civic:generator', 'xa_generator', -94, -126, Math.PI * 0.45, 'civic', 'fair', 'the Oil-Licence Dynamo House (15% of T.lit)', { pad: 2.4 });

  /* Daily Bazaar Halls framing the Lower Fair Square */
  placeLandmark('pher:civic:bazaar_n_w', 'xa_shops', -36, -218, 0, 'civic', 'fair', 'Daily Bazaar North-West Hall', { v: 0, pad: 1.5 });
  placeLandmark('pher:civic:bazaar_n_e', 'xa_shops', 20, -218, 0, 'civic', 'fair', 'Daily Bazaar North-East Hall', { v: 1, pad: 1.5 });
  placeLandmark('pher:civic:bazaar_s_w', 'xa_shop_turk_a', -40, -101, Math.PI, 'civic', 'fair', 'Fair Square South-West Arcade', { v: 0, pad: 1.5 });
  placeLandmark('pher:civic:bazaar_s_e', 'xa_shop_turk_b', 28, -101, Math.PI, 'civic', 'fair', 'Fair Square South-East Coffeehouse', { v: 0, pad: 1.5 });
  placeLandmark('pher:civic:shrine_lower', 'xa_wayside_shrine', LOWER_SQ.cx + 12, LOWER_SQ.cz - 2, -Math.PI * 0.5, 'civic', 'fair', 'Wayside Shrine of the Lower Fair Square', { pad: 1.2 });

  /* Daily & 2-Day Weekly North-Shore Fair Stalls arranged in 4 neat aisles inside the Lower Square oval lawn */
  const stallXs = [-38, -30.5, -23, -15.5, 4, 11.5, 19, 26.5];
  const stallZs = [-180, -168, -148, -136];
  for (let r = 0; r < stallZs.length; r++) {
    const sz = stallZs[r], sry = r % 2 === 0 ? 0 : Math.PI;
    for (let i = 0; i < stallXs.length; i++) {
      const sx = LOWER_SQ.cx + stallXs[i];
      const sv = KRAND.hash(SEED, 701, r, i) % 4;
      placed.push({
        id: `pher:stall:lower:${r}:${i}`, kit: 'xanadu', key: 'xa_stall', v: sv,
        x: r3(sx), z: r3(sz), ry: r3(sry), y: r3(H(sx, sz) + 0.06),
        w: DIMS.xa_stall.w, d: DIMS.xa_stall.d, h: DIMS.xa_stall.h,
        kind: 'stall', quarter: 'fair',
        why: r < 2 ? 'a stall of the daily market' : 'a stall of the weekly North-Shore Fair',
        obb: obbMake(sx, sz, sry, DIMS.xa_stall.w, DIMS.xa_stall.d, 0.4)
      });
    }
  }

  /* Provincial Tithe Granaries & Grain Office (P7 North-Shor tithe) */
  placeLandmark('pher:civic:grain_office', 'xa_guild_farm', -40, -282, Math.PI * 0.5, 'civic', 'valley', 'the Provincial Grain Office (P7 North-Shor tithe)', { pad: 2.0 });
  for (let r = 0; r < 2; r++) {
    for (let c = 0; c < 3; c++) {
      const gx = 16 + c * 19, gz = -274 - r * 21;
      placeLandmark(`pher:work:granary:${r * 3 + c}`, 'xa_granary', gx, gz, Math.PI, 'work', 'valley', 'a provincial tithe granary', { v: (r + c) % 3, pad: 1.4 });
    }
  }

  /* North-Shore Caravanserai & Pack-Mule Yards on the level upper valley bench (y ~ +25.8 m, 0.5% cross-grade!) */
  placeLandmark('pher:civic:caravanserai', 'xa_caravanserai', -4, -405, 0, 'civic', 'valley', 'the North-Shore Caravanserai (terminus of the 105 km Thalaba road)', { pad: 2.6, maxCut: 1.4 });
  placeLandmark('pher:work:corral', 'xa_corral', -50, -390, Math.PI * 0.5, 'work', 'valley', 'the Caravanserai Pack-Mule Corral', { pad: 1.6 });
  placeLandmark('pher:work:pens', 'xa_pens', -50, -418, Math.PI * 0.5, 'work', 'valley', 'the Muleteers\' Stock Pens', { pad: 1.6 });
}

/* C. Upper Main Square — Provincial Citadel Seat of the Sultan's Heir (+126..+133 m Plateau) */
{
  /* North Axis: Solid Loggia Palace of the Sultan's Heir (xa_vizier) facing south across the Upper Square toward the Palace Gate & Lake Erehwon */
  placeLandmark('pher:civic:heir_palace', 'xa_vizier', UPPER_SQ.cx, UPPER_SQ.cz - UPPER_SQ.rz - 37, 0, 'civic', 'upper', 'the Palace of the Sultan\'s Heir, Governor of North-Shor', { pad: 3.0, maxCut: 2.0 });
  placeLandmark('pher:civic:rill_garden', 'xa_rill_garden', UPPER_SQ.cx + 42, UPPER_SQ.cz - UPPER_SQ.rz - 36, 0, 'civic', 'upper', 'the Heir\'s Walled Rill Garden', { pad: 2.0 });
  /* East Flank: Temple of the Decree facing west across the Upper Square */
  placeLandmark('pher:civic:temple_decree', 'xa_temple', UPPER_SQ.cx + UPPER_SQ.rx + 25, UPPER_SQ.cz, -Math.PI * 0.5, 'civic', 'upper', 'the Temple of the Decree on the Upper Square', { pad: 2.5 });
  /* South Axis: Ceremonial Palace Gate straddling the Lamp-Lit Climbing Avenue entrance with through-arch open along Z */
  placeLandmark('pher:civic:palace_gate', 'xa_palace_gate', UPPER_SQ.cx, UPPER_SQ.cz + UPPER_SQ.rz + 18, 0, 'civic', 'upper', 'the Ceremonial Palace Gate at the head of the Lit Avenue', { gate: true, pad: 2.4 });
  placeLandmark('pher:civic:watch_upper', 'xa_watch', UPPER_SQ.cx + 34, UPPER_SQ.cz + UPPER_SQ.rz + 18, 0, 'civic', 'upper', 'the Guard\'s Watch beside the Palace Gate', { pad: 2.0 });
  /* North-West Flank: Barracks of the Sultan's Own Guard (clear of the Thalaba Road West Gate & upper north avenue) */
  placeLandmark('pher:civic:barracks', 'xa_barracks', UPPER_SQ.cx - UPPER_SQ.rx - 26, UPPER_SQ.cz - 46, Math.PI * 0.5, 'civic', 'upper', 'the Barracks of the Sultan\'s Own Guard', { pad: 2.4 });
  placeLandmark('pher:civic:shrine_upper', 'xa_wayside_shrine', UPPER_SQ.cx - 12, UPPER_SQ.cz - 12, Math.PI * 0.5, 'civic', 'upper', 'Belvedere Stupa of the Upper Civic Square', { pad: 1.2 });

  /* Small royal-court refreshment stalls on the Upper Square terrace */
  for (let i = 0; i < 6; i++) {
    const sx = UPPER_SQ.cx - 18 + i * 7.2, sz = UPPER_SQ.cz + 14;
    placed.push({
      id: `pher:stall:upper:${i}`, kit: 'xanadu', key: 'xa_stall', v: (i + 1) % 4,
      x: r3(sx), z: r3(sz), ry: r3(Math.PI), y: r3(H(sx, sz) + 0.06),
      w: DIMS.xa_stall.w, d: DIMS.xa_stall.d, h: DIMS.xa_stall.h,
      kind: 'stall', quarter: 'upper', why: 'a silk & spice pavilion on the Upper Square',
      obb: obbMake(sx, sz, Math.PI, DIMS.xa_stall.w, DIMS.xa_stall.d, 0.4)
    });
  }

  /* D. Upper Thalaba Road Bridge (snapped to exact intersection with xd.river.9) & Top-Turn Waystation Teahouse */
  const brThalaba = intersectPolylines(thalabaWay.pts, RIVER_PTS);
  placeLandmark('pher:bridge:thalaba', 'xa_bridge', brThalaba.x, brThalaba.z, brThalaba.ry, 'civic', 'upper', 'the Thalaba Road Bridge over the upper Swit Sitrim', { bridge: true, v: 1, pad: 1.0 });
  placeLandmark('pher:civic:waystation_top', 'xa_teahouse', -958, -698, 0.32, 'civic', 'upper', 'the Top-Turn Waystation Teahouse on the Thalaba Road', { pad: 2.0 });
}

/* ---- 7. Pack Houses Along Every Lined Street & Contour Alley (~760 Houses, ~5,900-6,200 People) ---- */
/* Quarter definitions & wealth mixes */
function quarterAt(x, z) {
  if (x < -270 && z > -210) return 'headland';
  if (z < -330 && x < -230) return 'upper';
  if (x > 120) return 'pilgrims';
  if (x < -85 && z >= -510 && z <= -150) return 'switchbacks';
  if (z < -225) return 'valley';
  if (z > -85) return 'harbour';
  return 'fair';
}

const QUARTER_MIX = {
  harbour:     { atl: 0.72, wealth: [0.58, 0.35, 0.07], shops: 0.16 },
  fair:        { atl: 0.58, wealth: [0.22, 0.54, 0.24], shops: 0.28 },
  valley:      { atl: 0.68, wealth: [0.52, 0.38, 0.10], shops: 0.10 },
  switchbacks: { atl: 0.84, wealth: [0.46, 0.42, 0.12], shops: 0.06 },
  pilgrims:    { atl: 0.68, wealth: [0.40, 0.44, 0.16], shops: 0.12 },
  headland:    { atl: 0.76, wealth: [0.66, 0.28, 0.06], shops: 0.08 },
  upper:       { atl: 0.56, wealth: [0.18, 0.46, 0.36], shops: 0.14 }
};

const FIXED_POOLS = {
  poor:   ['xa_poor_c', 'xa_andean_poor', 'xa_poor_a', 'xa_poor_b'],
  middle: ['xa_andean_mid', 'xa_mid_a', 'xa_house_turk_a', 'xa_mid_c', 'xa_mid_b'],
  rich:   ['xa_andean_rich', 'xa_house_turk_b', 'xa_rich_a', 'xa_rich_c'],
  shops:  ['xa_shops', 'xa_shop_turk_a', 'xa_shop_turk_b', 'xa_workshop']
};

function pickHouseKey(rng, q, sl, rowIdx) {
  const M = QUARTER_MIX[q] || QUARTER_MIX.harbour;
  const rw = rng.next();
  const wCls = rw < M.wealth[0] ? 'poor' : (rw < M.wealth[0] + M.wealth[1] ? 'middle' : 'rich');
  /* Place bigger-footprint regular items on gentler ground (sl <= 0.36); steeper flanks take compact Atitlan houses */
  const useAtl = sl > 0.40 ? (rng.next() < 0.92) : (rng.next() < (rowIdx === 0 ? M.atl : M.atl + 0.10));
  if (useAtl) {
    const k = wCls === 'poor' ? 'xa_atl_poor' : (wCls === 'middle' ? 'xa_atl_middle' : 'xa_atl_rich');
    return { key: k, wealth: wCls, atl: true };
  }
  if (rowIdx === 0 && sl <= 0.22 && rng.next() < M.shops) {
    const pool = FIXED_POOLS.shops;
    return { key: pool[Math.floor(rng.next() * pool.length)], wealth: 'middle', atl: false };
  }
  let pool = FIXED_POOLS[wCls];
  if (sl > 0.26 && wCls === 'rich') pool = ['xa_house_turk_b', 'xa_andean_mid'];
  if (sl > 0.30 && wCls === 'poor') pool = ['xa_poor_c', 'xa_andean_poor'];
  return { key: pool[Math.floor(rng.next() * pool.length)], wealth: wCls, atl: false };
}

function canStandHouse(x, z, ry, w, d, isAtl) {
  if (x < G.x0 + 35 || x > G.x1 - 35 || z < G.z0 + 35 || z > G.z1 - 35) return false;
  if (inGreenZone(x, z, w, d)) return false;
  /* Keep Swit Sitrim river gorge green and clear */
  const rClear = z < -220 ? 34 : 19;
  if (riverDist(x, z) < rClear + Math.max(w, d) * 0.5) return false;
  /* Keep dry above beach & waterline */
  const gr = lotGroundRange(x, z, ry, w, d);
  if (gr.lo < 1.35) return false;
  /* Cap maximum cross-lot terrain drop so no building creates tall artificial cliffs */
  const maxSpan = isAtl ? 9.6 : (Math.max(w, d) >= 24 ? 5.6 : 7.6);
  if (gr.span > maxSpan) return false;
  /* Reserve full plinth + exterior stair clearance (2.35 m) on regular houses and 0.85 m on flush Atitlan houses */
  if (hitsWay(x, z, ry, w, d, isAtl ? 0.85 : 2.35)) return false;
  const ob = obbMake(x, z, ry, w, d, isAtl ? 0.04 : 0.55);
  for (const Q of placed) {
    if (Q.water && Q.key === 'xa_barge') continue;
    if (obbOverlap(ob, Q.obb)) return false;
  }
  return true;
}

let houseSeq = 0;
let totalPeople = 0;
const TARGET_PEOPLE = 6050;

/* Walk every street (prioritizing both Main Squares, primary avenues, and Upper Citadel branches before back-row infill) */
const streetOrder = ways.filter(w =>
  !/central walk|ceremonial walk|Thalaba Road|lighthouse approach/.test(w.tag)
).sort((a, b) => {
  const pri = w => (/Square ring/.test(w.tag) ? 0 : /Avenue|Strand|Quay|upper/.test(w.tag) ? 1 : 2);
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
    if (rowPass === 1 && /Square ring|yard loop/.test(wy.tag)) continue;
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
        if (probe.wx < -665 && probe.wz < -180) { cursorEdge += 8.0; continue; }
        const pnx = -probe.tz * side, pnz = probe.tx * side;
        if (isSqRing) {
          const sq = /Lower/.test(wy.tag) ? LOWER_SQ : UPPER_SQ;
          if ((probe.wx - sq.cx) * pnx + (probe.wz - sq.cz) * pnz < 0) break;
        }
        const q = quarterAt(probe.wx, probe.wz);
        const sl = slopeAt(probe.wx + pnx * 9, probe.wz + pnz * 9, 5);
        const pick = pickHouseKey(rng, q, sl, rowPass);
        const D = DIMS[pick.key];
        const gap = pick.atl ? (rng.next() < 0.14 ? 1.6 : 0.12) : (1.1 + rng.next() * 1.8);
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
          const id = `pher:h:${houseSeq++}`;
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

/* ---- 8. Apply Slope-Sunk Forms, Neighbor-Aware Atitlan Frames, & Pher Murals ---- */
const FIXED_DROPS = { flat: 0, cellar: 1.5, one: 3.2, 'one-tall': 4.4, two: 6.0, 'two-tall': 7.2 };

/* 8a. Atitlan houses: turn downhill, compute slope form + base, neighbor-aware row/end/endw/free, and Pher murals */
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

/* 8b. Regular Xanadu/Andean/Turkish houses: turn downhill, sink into bank, pick ~cellar/one/two undercroft form */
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

/* 8b2. Shared continuous stepped stone terraces for adjacent regular houses & works (XsLakePlinths terrace runs) */
function groupTerraces(list, wlist) {
  const cand = list.filter(P => (P.kind === 'house' || P.kind === 'work') && !P.atl && P.base == null && !P.water && !P.bridge && !P.gate);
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
      const ul = Math.max(1e-9, Math.hypot(um[0], um[1]));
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

/* 8c. Neighbor-aware Atitlan frame (row/end/endw/free) + Pher signature murals (harbour-sails, cacao-harvest, Kubla Khan, naturalistic) */
const solidLots = placed.filter(Q => !Q.water && Q.kind !== 'stall');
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
  ['harbour-sails', 10],
  ['cacao-harvest', 10],
  ['pleasure-dome', 3],
  ['sacred-alph', 3],
  ['volcano-lake', 3],
  ['flora-vine', 3],
  ['grain-sun', 3],
  ['herons-lotus', 3],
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
    let rv = KMODHOUSE.u(s, 'ph.mural', 0) * MURAL_TOT;
    let pick = MURAL_WEIGHTS[0][0];
    for (const e of MURAL_WEIGHTS) {
      rv -= e[1];
      if (rv <= 0) { pick = e[0]; break; }
    }
    P.mural = 'xatM_' + pick.replace(/-/g, '_');
  }
}

/* ---- 9. Prune Any Unlined Outer Branch Street Tails While Keeping 1-Component Street Connectivity ---- */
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
  if (!on.slice(1).some(Boolean)) {
    const cand = ways.filter((_, j) => j !== i);
    if (wayPartsCount(cand) <= baseComp) { ways.splice(i, 1); continue; }
  }
  const last = on.lastIndexOf(true);
  if (last >= 2 && last + 2 < wy.pts.length) {
    const old = wy.pts;
    wy.pts = old.slice(0, last + 2);
    if (wayPartsCount(ways) > baseComp) wy.pts = old;
  }
}

/* ---- 10. Oil-Licence Electric Streetlamps Along Lit Avenues & Both Main Squares ---- */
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
      const nx = -(b[1] - a[1]) / L, nz = (b[0] - a[0]) / L;
      const lx = px + nx * (wy.w * 0.5 + 0.65), lz = pz + nz * (wy.w * 0.5 + 0.65);
      const ly = H(lx, lz);
      if (ly > 1.2 && !hitsWay(lx, lz, 0, 0.5, 0.5, -0.2)) {
        lamps.push({ x: r3(lx), y: r3(ly), z: r3(lz), ry: r3(Math.atan2(-nx, -nz)) });
      }
      acc += 26.0;
    }
    acc -= L;
  }
}

/* ---- 11. Harbour Fleet: Moored Barges & Launches, Beached & Offshore Fishing Dugouts, & Active Vessel Routes ---- */
const boats = { moored: [], out: [], routes: [] };
{
  const rng = KRAND.stream(KRAND.child(SEED, 'pher:boats'));
  /* Moored cargo barges off Cargo Quay (-56) */
  for (let i = 0; i < 2; i++) {
    const bx = -66 + i * 20, bz = shoreZ(bx) + 16 + i * 5;
    boats.moored.push({ id: `barge:cargo:${i}`, kit: 'xanadu', key: 'xa_lake_barge', v: i % 2, x: r3(bx), z: r3(bz), y: 0.0, ry: r3(Math.PI * 0.5) });
  }
  /* Moored launches at Market-Round Landing (+12) and Pilgrim Berth (+84) */
  /* (dx, dz: clear of the quay's own three boats, at the berth godot/xanadu/xa_shore.gd slides it to) */
  for (const [lx, id, v, dx, dz] of [[0, 'launch:round:0', 0, -10, 0], [14, 'launch:round:1', 1, 0, 0.9], [26, 'launch:round:2', 0, 0, 0], [76, 'launch:pilgrim:0', 1, 0, 0], [92, 'launch:cross:0', 0, 0, 0]]) {
    boats.moored.push({ id, kit: 'xanadu', key: 'xa_launch', v, x: r3(lx + dx), z: r3(shoreZ(lx) + 12 + dz), y: 0.0, ry: r3(Math.PI * 0.5) });
  }
  /* Beached fishing dugouts along gravel beach east of Ghat (+148..+245) */
  for (let i = 0; i < 24; i++) {
    const dx = 148 + i * 4.1, dz = shoreZ(dx) - 1.2;
    boats.moored.push({ id: `dugout:beach:${i}`, kit: 'xanadu', key: 'xa_dugout', v: 2, x: r3(dx), z: r3(dz), y: r3(Math.max(0.05, H(dx, dz))), ry: r3((rng.next() - 0.5) * 0.28), beached: true });
  }
  /* Offshore fishing dugouts drifting on near caldera shelf */
  let nOut = 0, tries = 0;
  while (nOut < 26 && tries < 2000) {
    tries++;
    const ox = -680 + rng.next() * 1260, oz = 110 + rng.next() * 260;
    if (H(ox, oz) > -2.5) continue;
    if (boats.out.some(b => Math.hypot(b.x - ox, b.z - oz) < 48)) continue;
    boats.out.push({ id: `dugout:out:${nOut++}`, kit: 'xanadu', key: 'xa_dugout', v: 1, x: r3(ox), z: r3(oz), y: 0.0, ry: r3(rng.next() * Math.PI * 2) });
  }
  /* Moving harbour traffic loop for KratorWatercraftSpline (stays in deep water z >= +130..+340) */
  boats.routes.push({
    id: 'pher_harbour_circuit',
    closed: true,
    waypoints: [
      [-420, 185],
      [-80, 125],
      [95, 130],
      [380, 175],
      [440, 310],
      [-380, 320]
    ],
    vessels: [
      { id: 'ph_cross_barge', hull_id: 'jj_trough_lateen_barge_25t', speed_mps: 3.6, start_t: 0.08 },
      { id: 'ph_nw_round', hull_id: 'dalab_ledge_sail_barge', speed_mps: 3.9, start_t: 0.36 },
      { id: 'ph_pilgrim_launch', hull_id: 'dalab_ledge_sail_barge', speed_mps: 4.1, start_t: 0.64 },
      { id: 'ph_punt', hull_id: 'jj_kulam_lotus_punt', speed_mps: 2.5, start_t: 0.85 }
    ]
  });
}

/* ---- 12. Group Shared Terraces, Clean Serializable Lots & Summary Stats ---- */
const terraces = groupTerraces(placed, ways);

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
  if (P.water) L.water = true;
  if (P.bridge) L.bridge = true;
  if (P.gate) L.gate = true;
  return L;
});

const houseLots = cleanLots.filter(L => L.kind === 'house');
const byQuarter = {}, byWealth = { poor: 0, middle: 0, rich: 0 }, byMural = {};
for (const L of houseLots) {
  byQuarter[L.quarter] = (byQuarter[L.quarter] == null ? 0 : byQuarter[L.quarter]) + 1;
  if (L.wealth) byWealth[L.wealth] = (byWealth[L.wealth] == null ? 0 : byWealth[L.wealth]) + 1;
  if (L.mural) byMural[L.mural] = (byMural[L.mural] == null ? 0 : byMural[L.mural]) + 1;
}

const doc = {
  format: 'krator-pher-town-laid',
  version: 1,
  from: 'settlements/pher/world/lay_town.js',
  id: 'spher0north1',
  key: 'pher',
  name: 'Phēr',
  subtitle: 'The North Shore\'s Great Fair & Seat of the Sultan\'s Heir (Province P7)',
  frame: {
    landing_sphere: G.landing_sphere,
    landing_scene: G.landing_scene,
    drawn_pin_sphere: G.drawn_pin_sphere,
    open_bearing_deg: G.open_bearing_deg,
    rot_rad: G.rot_rad,
    lake_level_m: G.lake_level_m,
    fit: 'drawn'
  },
  squares: {
    lower: LOWER_SQ,
    upper: UPPER_SQ
  },
  river_pts: RIVER_PTS,
  lots: cleanLots,
  terraces,
  ways,
  lamps,
  boats,
  census: {
    houses: houseLots.length,
    people: totalPeople,
    target_people: 6000,
    atitlan_houses: atlHouses.length,
    regular_houses: regHouses.length,
    terrace_runs: terraces.length,
    civic_landmarks: cleanLots.filter(L => L.kind === 'civic').length,
    works: cleanLots.filter(L => L.kind === 'work').length,
    stalls: cleanLots.filter(L => L.kind === 'stall').length,
    ways: ways.length,
    way_components: wayPartsCount(ways),
    lamps: lamps.length,
    by_quarter: byQuarter,
    by_wealth: byWealth,
    by_mural: byMural
  }
};

const args = process.argv.slice(2);
const outRel = args.includes('--out') ? args[args.indexOf('--out') + 1] : path.join('godot', 'data', 'pher', 'town-laid.json');
fs.writeFileSync(path.join(ROOT, outRel), JSON.stringify(doc, null, 1) + '\n', 'utf8');
console.log('pher lay_town:', JSON.stringify(doc.census, null, 2));
