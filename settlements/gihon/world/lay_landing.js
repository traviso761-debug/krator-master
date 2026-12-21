#!/usr/bin/env node
/* node settlements/gihon/world/lay_landing.js
   [G data] THE LANDING ON THE DRAWN LAKE QIBLAI OUTLET (slanding001, relocated to -227432.8, -55820.8).
   Runs adapted north/south bank zones derived from settlements/gihon/src/43-gh-landing.js (`GH_LANDING`), respecting:
     - real drawn xd.river.16 channel along local z = 0 (width ~36 m)
     - Lake Qiblai shoreline along x ~ +110..+180 (two 220 m stone piers extending +x into deep water at z = -55 and z = +55)
     - STRICT >= 50 m clearance from Qiblai's outer wall (qb_poly) for every dry lot and cut-ground mask!
   Outputs:
     godot/data/lower-lake-survey/landing-laid.json
     godot/data/lower-lake-survey/landing-cut-ground.{bin,json}
*/
'use strict';

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..', '..');
const SURVEY_DIR = path.join(ROOT, 'godot', 'data', 'lower-lake-survey');
const LAKE_KITS = path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits');
const LL_KITS = path.join(SURVEY_DIR, 'kits');

const LL_KEYS = new Set([
  'xa_customs_house', 'xa_serai', 'xa_harbour_warehouse',
  'xa_rich_a_badgir', 'xa_rich_c_badgir', 'xa_mid_a_badgir', 'xa_house_turk_a_badgir',
  'xa_poor_b_badgir', 'xa_mid_b_badgir', 'xa_house_turk_b_badgir',
]);

/* Load GH_LANDING / KCITY via test-gh-load.js */
const { dims: srcDims } = require(path.join(ROOT, 'settlements', 'gihon', 'test-gh-load.js'));

function loadPack(dir, kid) {
  const p = path.join(dir, kid + '.glb.json');
  return fs.existsSync(p) ? (JSON.parse(fs.readFileSync(p, 'utf8')).prototypes || {}) : {};
}
const PACK_ORDER = ['xanadu-citadel', 'xanadu-garden', 'xanadu', 'qiblai'];
const PACKS = {};
const LL_PACKS = {};
for (const kid of PACK_ORDER) {
  PACKS[kid] = loadPack(LAKE_KITS, kid);
  LL_PACKS[kid] = loadPack(LL_KITS, kid);
}

function resolveProto(key, v) {
  if (LL_KEYS.has(key)) {
    for (const kid of PACK_ORDER) {
      const P = LL_PACKS[kid] || {};
      const want = key + '#' + (v | 0);
      if (P[want]) return { kit: kid, key, v: v | 0, p: P[want], ll: true };
      if (P[key + '#0']) return { kit: kid, key, v: 0, p: P[key + '#0'], ll: true };
      const alt = Object.keys(P).find(k => k.startsWith(key + '#'));
      if (alt) return { kit: kid, key, v: +alt.split('#')[1] || 0, p: P[alt], ll: true };
    }
  }
  for (const kid of PACK_ORDER) {
    const P = PACKS[kid];
    const want = key + '#' + (v | 0);
    if (P[want]) return { kit: kid, key, v: v | 0, p: P[want], ll: false };
    if (P[key + '#0']) return { kit: kid, key, v: 0, p: P[key + '#0'], ll: false };
    const alt = Object.keys(P).find(k => k.startsWith(key + '#'));
    if (alt) return { kit: kid, key, v: +alt.split('#')[1] || 0, p: P[alt], ll: false };
  }
  return null;
}

const r3 = v => Math.round(v * 1000) / 1000;
const smooth = (a, b, x) => {
  const t = Math.max(0, Math.min(1, (x - a) / (b - a)));
  return t * t * (3 - 2 * t);
};

/* Load sampled drawn outlet ground & wet/river mask */
const G = JSON.parse(fs.readFileSync(path.join(SURVEY_DIR, 'landing-city-ground.json'), 'utf8'));
const GB = fs.readFileSync(path.join(SURVEY_DIR, 'landing-city-ground.bin'));
const GM = fs.readFileSync(path.join(SURVEY_DIR, 'landing-city-mask.bin'));
const DATUM = G.datum_m; // -780.48
const CUT_HALF = G.half; // 900
const CUT_C0 = G.c0;     // -150
const CUT_C1 = G.c1;     // -60
const CUT_STEP = G.step; // 4
const CUT_N = G.nx;      // 451
const QB_POLY = G.qiblai_wall_local;
const QB_PAD = 50.0;

function gIdx(ix, iz) {
  const cx = Math.max(0, Math.min(G.nx - 1, ix));
  const cz = Math.max(0, Math.min(G.nz - 1, iz));
  const q = GB.readInt16LE((cz * G.nx + cx) * 2);
  return q === -32768 ? 0 : q * 0.1;
}
function Hraw(x, z) {
  const fx = (x - G.x0) / G.step;
  const fz = (z - G.z0) / G.step;
  const ix = Math.floor(fx), iz = Math.floor(fz);
  if (ix < 0 || iz < 0 || ix >= G.nx - 1 || iz >= G.nz - 1) return gIdx(ix, iz);
  const tx = fx - ix, tz = fz - iz;
  return (gIdx(ix, iz) * (1 - tx) + gIdx(ix + 1, iz) * tx) * (1 - tz) +
         (gIdx(ix, iz + 1) * (1 - tx) + gIdx(ix + 1, iz + 1) * tx) * tz;
}
function maskAt(x, z) {
  const ix = Math.max(0, Math.min(G.mask_nx - 1, Math.round((x - G.x0) / G.mask_step)));
  const iz = Math.max(0, Math.min(G.mask_nz - 1, Math.round((z - G.z0) / G.mask_step)));
  return GM[iz * G.mask_nx + ix];
}

function ptInPoly(x, z, poly) {
  let c = false;
  for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    const a = poly[i], b = poly[j];
    if ((a[1] > z) !== (b[1] > z) && x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0]) c = !c;
  }
  return c;
}
function distToPoly(x, z, poly) {
  if (ptInPoly(x, z, poly)) return -1.0;
  let best = 1e9;
  for (let i = 0; i < poly.length; i++) {
    const a = poly[i], b = poly[(i + 1) % poly.length];
    const dx = b[0] - a[0], dz = b[1] - a[1], l2 = dx * dx + dz * dz || 1;
    const t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / l2));
    best = Math.min(best, Math.hypot(x - a[0] - t * dx, z - a[1] - t * dz));
  }
  return best;
}
function distToLine(x, z, pts) {
  let best = 1e9;
  for (let i = 1; i < pts.length; i++) {
    const a = pts[i - 1], b = pts[i];
    const dx = b[0] - a[0], dz = b[1] - a[1], l2 = dx * dx + dz * dz || 1;
    const t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / l2));
    best = Math.min(best, Math.hypot(x - a[0] - t * dx, z - a[1] - t * dz));
  }
  return best;
}
function isDrySafe(x, z, margin = 8.0) {
  if (x < G.x0 + 40 || x > G.x0 + 2 * CUT_HALF - 40 || z < G.z0 + 40 || z > G.z0 + 2 * CUT_HALF - 40) return false;
  if (distToPoly(x, z, QB_POLY) < QB_PAD + margin) return false;
  if (maskAt(x, z) !== 0) return false;
  // Check 4 corners at margin
  for (const [dx, dz] of [[-margin, 0], [margin, 0], [0, -margin], [0, margin]]) {
    if (maskAt(x + dx, z + dz) !== 0) return false;
  }
  if (distToLine(x, z, G.river16_local || []) < 26 + margin) return false;
  if (distToLine(x, z, G.river0_local || []) < 28 + margin) return false;
  return true;
}

/* Smooth cut ground keeping strictly mask=0 inside Qiblai's padded box (>= 50 m),
   inside xd.river.16 channel, and inside Lake Qiblai deep water! */
function targetLandingH(x, z) {
  const nat = Hraw(x, z);
  const dQb = distToPoly(x, z, QB_POLY);
  if (dQb < 52) return nat; // STRICTLY untouched near Qiblai!
  const wQb = smooth(52, 84, dQb);

  // Protect real river channel (|z| < 26 for x < 160) and lake basin (x > 165)
  const dRiv = distToLine(x, z, G.river16_local || []);
  const wRiv = smooth(20, 42, dRiv);
  const wLake = 1 - smooth(130, 175, x);

  let h = nat;
  // North bank gentle bench: x in [-600, +115], z in [-440, -48] -> +2.4 m at quay rising smoothly to +16 m
  const dNx = Math.max(-600 - x, 0, x - 115);
  const dNz = Math.max(-440 - z, 0, z - (-48));
  const wNorth = (1 - smooth(0, 85, dNx)) * (1 - smooth(0, 32, dNz));
  if (wNorth > 0) {
    const ny = 2.4 + Math.max(0, (-60 - z)) * 0.036;
    h = h + (ny - h) * wNorth;
  }

  // South bank downstream quay wedge: x in [-620, -140], z in [+42, +230]
  const dSx = Math.max(-620 - x, 0, x - (-140));
  const dSz = Math.max(42 - z, 0, z - 230);
  const wSouth = (1 - smooth(0, 60, dSx)) * (1 - smooth(0, 28, dSz));
  if (wSouth > 0) {
    const sy = 2.4 + Math.max(0, (z - 58)) * 0.028;
    h = h + (sy - h) * wSouth;
  }

  // East portage head: x in [+88, +210], z in [+80, +420]
  const dPx = Math.max(88 - x, 0, x - 210);
  const dPz = Math.max(80 - z, 0, z - 420);
  const wPort = (1 - smooth(0, 36, dPx)) * (1 - smooth(0, 48, dPz));
  if (wPort > 0) {
    const py = 2.6 + Math.max(0, (z - 80)) * 0.008;
    h = h + (py - h) * wPort;
  }

  const wEdge = 1 - smooth(CUT_HALF - 110, CUT_HALF - 10, Math.max(Math.abs(x - CUT_C0), Math.abs(z - CUT_C1)));
  return nat + (h - nat) * wEdge * wQb * wRiv * wLake;
}

const cutBin = Buffer.alloc(CUT_N * CUT_N * 2);
for (let j = 0; j < CUT_N; j++) {
  const z = CUT_C1 - CUT_HALF + j * CUT_STEP;
  for (let i = 0; i < CUT_N; i++) {
    const x = CUT_C0 - CUT_HALF + i * CUT_STEP;
    const h = targetLandingH(x, z);
    cutBin.writeInt16LE(Math.max(-32767, Math.min(32767, Math.round(h * 10))), (j * CUT_N + i) * 2);
  }
}

function Hcut(x, z) {
  const fx = (x - (CUT_C0 - CUT_HALF)) / CUT_STEP;
  const fz = (z - (CUT_C1 - CUT_HALF)) / CUT_STEP;
  const ix = Math.max(0, Math.min(CUT_N - 2, Math.floor(fx)));
  const iz = Math.max(0, Math.min(CUT_N - 2, Math.floor(fz)));
  const tx = Math.max(0, Math.min(1, fx - ix)), tz = Math.max(0, Math.min(1, fz - iz));
  const a0 = cutBin.readInt16LE((iz * CUT_N + ix) * 2) * 0.1;
  const b0 = cutBin.readInt16LE((iz * CUT_N + ix + 1) * 2) * 0.1;
  const c0 = cutBin.readInt16LE(((iz + 1) * CUT_N + ix) * 2) * 0.1;
  const d0 = cutBin.readInt16LE(((iz + 1) * CUT_N + ix + 1) * 2) * 0.1;
  return (a0 + (b0 - a0) * tx) * (1 - tz) + (c0 + (d0 - c0) * tx) * tz;
}

const lots = [];
const llLots = [];
const boats = [];
const ways = [];
const lamps = [];
const missing = new Set();
const occupied = [];

function overlapsAny(x, z, w, d, ry) {
  const r = Math.hypot(w, d) * 0.48;
  for (const o of occupied) {
    if (Math.hypot(x - o.x, z - o.z) < r + o.r + 1.0) return true;
  }
  return false;
}

function pushLot(rawKey, rawV, x, z, ry, yOpt, extra) {
  const res = resolveProto(rawKey, rawV);
  if (!res) { missing.add(rawKey); return null; }
  const isWater = !!(extra && extra.water);
  const gy = Hcut(x, z);
  const y = yOpt != null ? yOpt : gy;
  const w = r3(res.p.w || 10), d = r3(res.p.d || 10), h = r3(res.p.h || 8);
  const rec = Object.assign({
    id: (extra && extra.id) || ('gl.lot.' + (lots.length + llLots.length)),
    kit: res.kit,
    key: res.key,
    v: res.v,
    x: r3(x),
    y: r3(y),
    z: r3(z),
    ry: r3(ry),
    w, d, h,
    base: r3(Math.min(y, gy) - (isWater ? 5.5 : 1.5)),
  }, extra || {});
  rec.kit = res.kit;
  rec.key = res.key;
  rec.v = res.v;
  (res.ll ? llLots : lots).push(rec);
  if (!isWater) occupied.push({ x, z, r: Math.hypot(w, d) * 0.48 });
  return rec;
}

const QUAY_Y = 2.4;

/* ---- 1. TWO MONUMENTAL 220 m STONE PIERS + LIGHTHOUSES extending +x into Lake Qiblai ---- */
const PIERS = [
  { id: 'gl.pier.north', x0: 120, x1: 340, z: -55, ryFace: 0 },
  { id: 'gl.pier.south', x0: 140, x1: 360, z: 55, ryFace: Math.PI },
];
for (const p of PIERS) {
  const L = p.x1 - p.x0, n = Math.max(1, Math.ceil(L / 32.0));
  const ry = 0; // local +x along world +x: Math.atan2(0, 1) = 0
  for (let i = 0; i < n; i++) {
    const cx = p.x0 + L * (i + 0.5) / n;
    pushLot('xa_mole_run', 0, cx, p.z, ry, QUAY_Y, { id: p.id + '.' + i, kind: 'mole', water: true, base: -6.5 });
  }
  pushLot('xa_lighthouse', 0, p.x1 + 6, p.z, Math.PI * 0.5, QUAY_Y, { id: p.id + '.light', kind: 'lighthouse', water: true, base: -8.5 });
  // Two moored cargo barges on each pier's river face
  for (let i = 0; i < 2; i++) {
    const bz = p.z + (p.z < 0 ? 15 : -15);
    const bx = p.x0 + 65 + i * 75;
    const bres = resolveProto('xa_lake_barge', 1);
    if (bres) boats.push({ kit: bres.kit, key: bres.key, v: bres.v, x: r3(bx), y: 0.08, z: r3(bz), ry: Math.PI * 0.5, w: r3(bres.p.w || 6), d: r3(bres.p.d || 18), h: r3(bres.p.h || 4) });
  }
}
/* Moored ferry launch at the river mouth */
{
  const fres = resolveProto('xa_launch', 1);
  if (fres) boats.push({ kit: fres.kit, key: fres.key, v: fres.v, x: 40, y: 0.08, z: 0, ry: 0, w: r3(fres.p.w || 4), d: r3(fres.p.d || 10), h: r3(fres.p.h || 3) });
}

/* ---- 2. NORTH BANK (canonical core/city instance, river-facing +z toward xd.river.16) ---- */
const L_CORE = KCITY.lib;
const northRect = [[-560, -400], [90, -400], [90, -56], [-560, -56]];
const northCivic = [
  ['gl.north.watch', 'xa_watch', 0, 20, -108, 0],
  ['gl.north.temple', 'xa_temple', 0, -210, -205, 0],
  ['gl.north.serai', 'xa_serai', 0, -370, -195, 0],
];
for (const [id, key, v, x, z, ry] of northCivic) {
  if (isDrySafe(x, z, 18)) pushLot(key, v, x, z, ry, null, { id, kind: 'landmark' });
}
ways.push({ id: 'gl.north.quay', cls: 'avenue', w: 9, pts: [[-560, -68], [-280, -68], [0, -68], [120, -55]] });
ways.push({ id: 'gl.north.mid', cls: 'main', w: 7, pts: [[-540, -150], [-260, -150], [60, -148]] });
ways.push({ id: 'gl.north.back', cls: 'main', w: 6, pts: [[-520, -255], [-260, -255], [40, -255]] });
ways.push({ id: 'gl.north.road', cls: 'main', w: 7, pts: [[-145, -68], [-145, -150], [-145, -255], [-145, -385]] });
ways.push({ id: 'gl.north.cross_e', cls: 'side', w: 5, pts: [[20, -68], [20, -255]] });
ways.push({ id: 'gl.north.cross_w', cls: 'side', w: 5, pts: [[-295, -68], [-295, -255]] });

// Populate north bank streets deterministically with canonical Xanadu mix
let seed = 41960;
const rand = () => { seed = (seed * 1664525 + 1013904223) >>> 0; return seed / 4294967296; };
const pick = arr => arr[Math.floor(rand() * arr.length)];
const NORTH_FRONT = ['xa_shops', 'xa_shop_turk_a', 'xa_teahouse', 'xa_mid_a', 'xa_house_turk_a', 'xa_mid_b'];
const NORTH_BACK = ['xa_mid_a', 'xa_mid_b', 'xa_mid_c', 'xa_house_turk_a', 'xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_rich_a', 'xa_workshop'];

function fillRow(prefix, xs, z, ry, pool) {
  let n = 0;
  for (let i = 0; i < xs.length; i++) {
    const x = xs[i];
    const key = pick(pool);
    const res = resolveProto(key, 0);
    if (!res) continue;
    const w = res.p.w || 10, d = res.p.d || 10;
    const pad = Math.max(w, d) * 0.42;
    if (!isDrySafe(x, z, pad)) continue;
    if (overlapsAny(x, z, w, d, ry)) continue;
    pushLot(key, 0, x, z, ry, null, { id: prefix + '.' + (n++), kind: 'lot' });
  }
}
const range = (a, b, step) => { const r = []; for (let v = a; v <= b; v += step) r.push(v); return r; };

// North quay street north side (faces river +z, ry=0)
fillRow('gl.n.q', range(-535, 65, 22), -94, 0, NORTH_FRONT);
// North mid street south/north sides
fillRow('gl.n.ms', range(-525, 55, 20), -128, 0, NORTH_BACK);
fillRow('gl.n.mn', range(-525, 55, 20), -174, Math.PI, NORTH_BACK);
// North back street
fillRow('gl.n.bs', range(-510, 35, 20), -232, 0, NORTH_BACK);
fillRow('gl.n.bn', range(-510, 35, 20), -280, Math.PI, NORTH_BACK);
// North upper lanes
fillRow('gl.n.u1', range(-460, -20, 22), -320, 0, ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_mid_b']);
fillRow('gl.n.u2', range(-380, -80, 22), -360, 0, ['xa_poor_a', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a']);

/* ---- 3. SOUTH BANK DOWNSTREAM QUAY STRIP (x in [-620, -140], >= 50 m clear of Qiblai wall!) ---- */
const southCivic = [
  ['gl.south.office', 'xa_customs_house', 0, -210, 66, Math.PI],
  ['gl.south.shed.a', 'xa_harbour_warehouse', 0, -255, 74, Math.PI],
  ['gl.south.shed.b', 'xa_harbour_warehouse', 1, -315, 74, Math.PI],
  ['gl.south.shed.c', 'xa_harbour_warehouse', 2, -375, 74, Math.PI],
  ['gl.south.granary', 'xa_granary', 0, -430, 74, Math.PI],
  ['gl.south.watch', 'xa_watch', 0, -560, 72, Math.PI],
];
for (const [id, key, v, x, z, ry] of southCivic) {
  if (isDrySafe(x, z, 14)) pushLot(key, v, x, z, ry, null, { id, kind: 'landmark' });
}
ways.push({ id: 'gl.south.quay', cls: 'avenue', w: 9, pts: [[-600, 52], [-420, 52], [-220, 52], [-140, 52]] });
ways.push({ id: 'gl.south.back', cls: 'main', w: 6, pts: [[-580, 128], [-420, 128], [-320, 128]] });

fillRow('gl.s.q', range(-535, -455, 22), 92, Math.PI, ['xa_shops', 'xa_shop_turk_a', 'xa_teahouse', 'xa_warehouse', 'xa_workshop']);
fillRow('gl.s.b1', range(-565, -285, 21), 108, Math.PI, ['xa_mid_a', 'xa_mid_b', 'xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_workshop', 'xa_smithy']);
fillRow('gl.s.b2', range(-565, -340, 21), 152, 0, ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a', 'xa_house_turk_a']);
fillRow('gl.s.b3', range(-560, -430, 22), 186, 0, ['xa_poor_a', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a']);

/* ---- 4. EAST PORTAGE HEAD (east of Qiblai's east wall buffer, root of south pier) ---- */
const portageCivic = [
  ['gl.south.yard.a', 'xa_corral', 0, 155, 165, Math.PI * 0.5],
  ['gl.south.yard.b', 'xa_corral', 0, 165, 225, Math.PI * 0.5],
  ['gl.south.pier_office', 'xa_warehouse', 0, 130, 108, -Math.PI * 0.5],
];
for (const [id, key, v, x, z, ry] of portageCivic) {
  if (isDrySafe(x, z, 10)) pushLot(key, v, x, z, ry, null, { id, kind: 'landmark' });
}
ways.push({ id: 'gl.portage.head', cls: 'avenue', w: 9, pts: [[140, 55], [130, 140], [140, 260], [180, 390]] });
fillRow('gl.p.e1', range(148, 220, 24), 285, Math.PI, ['xa_poor_a', 'xa_poor_c', 'xa_andean_poor', 'xa_shops', 'xa_teahouse']);
fillRow('gl.p.e2', range(160, 260, 22), 340, Math.PI, ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a']);
fillRow('gl.p.e3', range(175, 290, 22), 395, 0, ['xa_poor_a', 'xa_poor_c', 'xa_andean_poor', 'xa_mid_a']);

/* ---- 5. Streetlamps along both quay streets & portage head ---- */
for (let x = -540; x <= 90; x += 48) lamps.push({ x: r3(x), z: -76, ry: 0 });
for (let x = -560; x <= -150; x += 48) lamps.push({ x: r3(x), z: 60, ry: Math.PI });
for (let z = 75; z <= 360; z += 55) lamps.push({ x: 122, z: r3(z), ry: Math.PI * 0.5 });

/* ---- 6. Strict Node assertions: 0 missing keys, every dry lot >= 50 m outside Qiblai wall & dry ---- */
if (missing.size > 0) {
  throw new Error('LANDING MISSING KEYS: ' + [...missing].join(', '));
}
let qiblaiHits = 0, wetHits = 0;
for (const L of lots.concat(llLots)) {
  if (L.water) continue;
  const dq = distToPoly(L.x, L.z, QB_POLY);
  if (dq < QB_PAD - 0.1) qiblaiHits++;
  if (maskAt(L.x, L.z) === 1) wetHits++;
}
if (qiblaiHits > 0 || wetHits > 0) {
  throw new Error(`LANDING CLEARANCE FAIL: qiblaiHits=${qiblaiHits}, wetHits=${wetHits}`);
}

fs.writeFileSync(path.join(SURVEY_DIR, 'landing-cut-ground.bin'), cutBin);
fs.writeFileSync(path.join(SURVEY_DIR, 'landing-cut-ground.json'), JSON.stringify({
  slug: 'landing',
  datum_m: DATUM,
  nx: CUT_N,
  nz: CUT_N,
  x0: CUT_C0 - CUT_HALF,
  z0: CUT_C1 - CUT_HALF,
  c0: CUT_C0,
  c1: CUT_C1,
  step: CUT_STEP,
  half: CUT_HALF,
  origin_sphere: G.origin_sphere,
  pin_local: G.pin_local,
  rot_rad: G.rot_rad,
  qiblai_wall_local: QB_POLY,
}, null, 2) + '\n');

const out = {
  slug: 'landing',
  id: 'slanding001',
  name: 'The Landing',
  frame: {
    origin_sphere: G.origin_sphere,
    old_pin_sphere: G.old_pin_sphere,
    pin_local: G.pin_local,
    rot_rad: G.rot_rad,
    datum_m: DATUM,
    quay_y: QUAY_Y,
    centre: [-150, -60],
    qiblai_wall_local: QB_POLY,
  },
  counts: {
    lots: lots.length,
    ll_lots: llLots.length,
    boats: boats.length,
    piers: PIERS.length,
    ways: ways.length,
    lamps: lamps.length,
    qiblai_hits: qiblaiHits,
    wet_hits: wetHits,
    missing: [...missing],
  },
  lots,
  ll_lots: llLots,
  boats,
  ways,
  lamps,
  piers: PIERS,
};
fs.writeFileSync(path.join(SURVEY_DIR, 'landing-laid.json'), JSON.stringify(out) + '\n');
console.log('LANDING LAID:', JSON.stringify(out.counts), 'origin_sphere=', G.origin_sphere);
