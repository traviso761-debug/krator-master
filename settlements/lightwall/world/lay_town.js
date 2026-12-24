#!/usr/bin/env node
/* node settlements/lightwall/world/lay_town.js
   [G data] Full HTML Lāitwāl ("The Light Wall", slaitwal0001, pop. ~5,000) exported onto the
   drawn Xanadu sphere ground with a carved local Sinter Lake cove.

   Faithfully ports `settlements/lightwall/targets/town/89zl-lw-site.js` into:
     - godot/data/lightwall/town-ground.json
     - godot/data/lightwall/town-ground.bin   (int16 decimetres relative to datum_m = -112.0)
     - godot/data/lightwall/town-laid.json    (lots, wall_bands, ways, fields, boats, lamps, cove)

   Frame (metres; x east, z south, Godot -Z = north):
     - origin_sphere: [-217592.7, -50414.3]  (+160 m south of slaitwal0001 pin on the flat toe)
     - datum_m: -112.0 m
     - rot_rad: 0.0
     - Bench & fields: x in [-980, +980], z in [-268, +420]
     - 4-band Glazier Light Wall: z = -278, -287, -296, -305; y_rel = 16.0, 26.2, 36.4, 46.6
     - Harbor-front bank: z in [414, 468], |x| <= 520; outer Sinter Lake cove (`xd.laitwal.cove`) owned by `xa_region_ground`
*/
'use strict';

const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const ROOT = path.resolve(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
const KRAND = globalThis.KRAND;

const DRAWN_DIR = path.join(ROOT, 'godot', 'data', 'xanadu-drawn');
const OUT_DIR = path.join(ROOT, 'godot', 'data', 'lightwall');

const ORIGIN_SPHERE = [-217592.7, -50414.3];
const DATUM_M = -112.0;
const LAKE_Y_REL = -0.2;
const COVE_BED_REL = -5.5;
const SEED = 9450;

const X0 = -1120.0;
const X1 = 1120.0;
const Z0 = -440.0;
const Z1 = 480.0;
const STEP = 4.0;
const NX = Math.round((X1 - X0) / STEP) + 1;
const NZ = Math.round((Z1 - Z0) / STEP) + 1;

const sm = (e0, e1, x) => {
  if (Math.abs(e1 - e0) < 1e-9) return x >= e1 ? 1 : 0;
  const t = Math.max(0, Math.min(1, (x - e0) / (e1 - e0)));
  return t * t * (3 - 2 * t);
};
const lerp = (a, b, t) => a + (b - a) * t;
const U = (a, b, c) => KRAND.unit(KRAND.hash(SEED, a | 0, b | 0, c | 0));
const lwHash = (s) => {
  let h = 2166136261;
  for (let i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619) >>> 0;
  return h;
};

/* ---- 1. Sample drawn Xanadu sphere tiles ---- */
const IDX = JSON.parse(fs.readFileSync(path.join(DRAWN_DIR, 'index.json'), 'utf8'));
const T_SIZE = Number(IDX.tile.size);
const T_N = Number(IDX.tile.n);
const T_CELL = Number(IDX.tile.cell);
const H0 = Number(IDX.h_range[0]);
const H_SPAN = Number(IDX.h_range[1]) - H0;
const tileCache = new Map();

function sphereH(sx, sz) {
  const tx = Math.floor(sx / T_SIZE);
  const tz = Math.floor(sz / T_SIZE);
  const key = tx + ',' + tz;
  let arr = tileCache.get(key);
  if (!arr) {
    const p = path.join(DRAWN_DIR, 'tiles', `t_${tx}_${tz}_h.z`);
    const raw = zlib.inflateSync(fs.readFileSync(p));
    arr = new Uint16Array(raw.buffer, raw.byteOffset, raw.byteLength / 2);
    tileCache.set(key, arr);
  }
  const fx = (sx - tx * T_SIZE) / T_CELL;
  const fz = (sz - tz * T_SIZE) / T_CELL;
  const ix = Math.min(T_N - 2, Math.max(0, Math.floor(fx)));
  const iz = Math.min(T_N - 2, Math.max(0, Math.floor(fz)));
  const ax = fx - ix;
  const az = fz - iz;
  const g = (i, j) => H0 + H_SPAN * (arr[j * T_N + i] / 65535.0);
  return lerp(lerp(g(ix, iz), g(ix + 1, iz), ax), lerp(g(ix, iz + 1), g(ix + 1, iz + 1), ax), az);
}

/* ---- 2. Prototype catalog (strictly validated against packed GLB metadata) ---- */
const PACKS = {
  xanadu: JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits', 'xanadu.glb.json'), 'utf8')).prototypes,
  qiblai: JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits', 'qiblai.glb.json'), 'utf8')).prototypes,
  tungang: JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'lightwall', 'kits', 'tungang.glb.json'), 'utf8')).prototypes,
};

function specOf(kit, key, reqV) {
  const tbl = PACKS[kit];
  if (!tbl) throw new Error('Unknown kit: ' + kit);
  const v = reqV == null ? 0 : reqV;
  const p = tbl[key + '#' + v] || tbl[key + '#0'];
  if (!p) throw new Error(`Missing prototype ${kit}:${key}#${v}`);
  return p;
}

/* ---- 3. Build town-ground.{json,bin} with 4-band scarp, Xanadui bench, East spur & local cove ---- */
const LW = {
  SHORE: 422.0,
  FOOT: -270.0,
  WALL: -278.0,
  Y0: 16.0,
  BAND_H: 10.2,
  BAND_SET: 9.0,
  BANDS: 4,
  HALF: [700, 600, 480, 340],
};

function targetBenchH(x, z) {
  // Smooth gentle slope from Stair Foot (+16.0 m at z=-268) down to shore (+1.2 m at z=+422)
  const t = Math.max(0, Math.min(1, (LW.SHORE - z) / (LW.SHORE - LW.FOOT)));
  let y = 1.2 + 14.8 * (0.55 * t + 0.45 * t * t) + 0.45 * Math.sin(x / 190.0) * t;
  // East spur for the Iridescent Order's Turquoise monastery
  const spur = sm(800, 865, x) * sm(50, 100, z) * (1 - sm(220, 275, z)) * (1 - sm(960, 1030, x));
  y += 10.5 * spur;
  return y;
}

function targetWallH(x, z) {
  // 4 stepped terrace benches behind z = -270 (facing south over town & cove)
  const d = LW.FOOT - z; // 0 at foot, 8 at band 0, 17 at band 1, 26 at band 2, 35 at band 3, 44+ behind
  if (d <= 0) return LW.Y0;
  if (d < 46) {
    // Smooth ramp under each band's floor level (stepped smoothly over 3 m risers)
    let h = LW.Y0;
    for (let k = 0; k < LW.BANDS; k++) {
      const start = k * LW.BAND_SET + 1.0;
      const rise = sm(start, start + 3.2, d);
      if (k === 0) h = LW.Y0;
      else h = lerp(h, LW.Y0 + k * LW.BAND_H, rise);
    }
    if (d > 34) h = lerp(h, LW.Y0 + LW.BANDS * LW.BAND_H + 2.0, sm(34, 46, d));
    return h;
  }
  return LW.Y0 + LW.BANDS * LW.BAND_H + 2.0;
}

function groundAbs(lx, lz) {
  const nat = sphereH(ORIGIN_SPHERE[0] + lx, ORIGIN_SPHERE[1] + lz);
  const natRel = nat - DATUM_M;
  let y = natRel;

  // Xanadui bench & flanking fields (x in [-980, +980], z in [-270, +422])
  const wxBench = 1 - sm(965, 1075, Math.abs(lx));
  const wzBench = sm(-284, -268, lz) * (1 - sm(412, 430, lz));
  const wBench = wxBench * wzBench;
  if (wBench > 0.001) {
    y = lerp(y, targetBenchH(lx, lz), wBench);
  }

  // 4-band Glazier terrace shelf (x in [-760, +760], z in [-340, -268])
  const wxWall = 1 - sm(720, 840, Math.abs(lx));
  const wzWall = sm(-360, -318, lz) * (1 - sm(-272, -264, lz));
  const wWall = wxWall * wzWall;
  if (wWall > 0.001) {
    const wt = targetWallH(lx, lz);
    // Keep natural rising cliff behind z < -318 without cutting it away unnecessarily
    const backBlend = 1 - sm(-348, -316, lz);
    const desired = lerp(wt, Math.max(natRel, wt), backBlend * 0.7);
    y = lerp(y, desired, wWall);
  }

  // Harbor-front bank only across the central quay / lotus pond frontage (|x| <= 520, fading cleanly by 620).
  // The outer organic Sinter Lake cove (`xd.laitwal.cove`) is carved & drawn by `xa_region_ground`.
  const wxHarbor = 1 - sm(520, 620, Math.abs(lx));
  const wzHarbor = sm(414, 440, lz) * (1 - sm(458, 478, lz));
  const wHarbor = wxHarbor * wzHarbor;
  if (wHarbor > 0.001) {
    y = lerp(y, -2.8, wHarbor);
  }

  // Patch edge fade so boundaries match drawn sphere ground cleanly
  const edgeX = 1 - sm(X1 - 80, X1 - 8, Math.abs(lx));
  const edgeZ = sm(Z0 + 8, Z0 + 70, lz) * (1 - sm(Z1 - 55, Z1 - 8, lz));
  const edge = edgeX * edgeZ;
  return DATUM_M + lerp(natRel, y, edge);
}

const binBuf = Buffer.alloc(NX * NZ * 2);
const H_GRID = new Float32Array(NX * NZ);
for (let j = 0; j < NZ; j++) {
  const lz = Z0 + j * STEP;
  for (let i = 0; i < NX; i++) {
    const lx = X0 + i * STEP;
    const hRel = groundAbs(lx, lz) - DATUM_M;
    H_GRID[j * NX + i] = hRel;
    const q = Math.max(-32767, Math.min(32767, Math.round(hRel * 10.0)));
    binBuf.writeInt16LE(q, (j * NX + i) * 2);
  }
}

function H(x, z) {
  const fx = (x - X0) / STEP;
  const fz = (z - Z0) / STEP;
  const ix = Math.max(0, Math.min(NX - 2, Math.floor(fx)));
  const iz = Math.max(0, Math.min(NZ - 2, Math.floor(fz)));
  const tx = fx - ix;
  const tz = fz - iz;
  const k = iz * NX + ix;
  return lerp(lerp(H_GRID[k], H_GRID[k + 1], tx), lerp(H_GRID[k + NX], H_GRID[k + NX + 1], tx), tz);
}

/* ---- 4. Layout helpers & overlap guard ---- */
const lots = [];
const placedBoxes = [];

function rectAABB(x, z, w, d, ry) {
  const ca = Math.abs(Math.cos(ry));
  const sa = Math.abs(Math.sin(ry));
  return { x, z, hw: 0.5 * (w * ca + d * sa), hd: 0.5 * (w * sa + d * ca) };
}

function hitsBox(b, pad) {
  const p = pad == null ? 1.2 : pad;
  for (const o of placedBoxes) {
    if (Math.abs(b.x - o.x) < b.hw + o.hw + p && Math.abs(b.z - o.z) < b.hd + o.hd + p) return true;
  }
  return false;
}

function addLot(rec, checkOverlap, pad) {
  const sp = specOf(rec.kit, rec.key, rec.v);
  const w = rec.w != null ? rec.w : Number(sp.w);
  const d = rec.d != null ? rec.d : Number(sp.d);
  const h = rec.h != null ? rec.h : Number(sp.h);
  const ry = rec.ry || 0;
  const bb = rectAABB(rec.x, rec.z, w, d, ry);
  if (checkOverlap && hitsBox(bb, pad)) return false;
  const y = rec.y != null ? rec.y : H(rec.x, rec.z) + 0.12;
  const out = Object.assign({}, rec, {
    v: Number(sp.v),
    x: +rec.x.toFixed(2),
    y: +y.toFixed(2),
    z: +rec.z.toFixed(2),
    ry: +ry.toFixed(4),
    w: +w.toFixed(2),
    d: +d.toFixed(2),
    h: +h.toFixed(2),
  });
  lots.push(out);
  placedBoxes.push(bb);
  return true;
}

/* ---- 5. The 4-band Glazier Light Wall (from 89zl-lw-site.js) ---- */
const LW_BANDS = [0, 1, 2, 3].map((k) => ({
  k,
  z: LW.WALL - k * LW.BAND_SET,
  y: LW.Y0 + k * LW.BAND_H,
  half: LW.HALF[k],
}));

const LW_SPECIAL = [
  [['gz-stair', 0], ['gz-glass-shop', -24], ['gz-glass-shop', 26], ['gz-adit', -92], ['gz-adit', 96],
   ['gz-adit', -214], ['gz-adit', 220], ['gz-adit', -338], ['gz-adit', 344], ['gz-adit', -462], ['gz-adit', 468],
   ['gz-dark-adit', -566], ['gz-dark-adit', 572], ['gz-dark-adit', -664]],
  [['gz-stair', 0], ['gz-register-room', -12.4], ['gz-tea-hall', 16], ['gz-wheel-walk', -31],
   ['gz-glass-shop', -70], ['gz-glass-shop', 74]],
  [['gz-stair', 0], ['gz-monks-house', 14], ['gz-wheel-walk', -15], ['gz-adit', 152],
   ['gz-vein-gallery', -206], ['gz-vein-gallery', 210]],
  [['gz-wheel-walk', 0], ['gz-adit', -150], ['gz-vein-gallery', -250], ['gz-vein-gallery', 254], ['gz-adit', 168]],
];

function lwMix(k, x) {
  const a = Math.abs(x);
  if (k === 0) return a < 300 ? [['gz-front', 0.6], ['gz-cell', 0.4]] : [['gz-cell', 0.8], ['gz-front', 0.2]];
  if (k === 1) return a < 220 ? [['gz-house', 0.45], ['gz-front', 0.45], ['gz-cell', 0.1]] : [['gz-front', 0.5], ['gz-cell', 0.5]];
  if (k === 2) return a < 200 ? [['gz-house', 0.35], ['gz-front', 0.45], ['gz-cell', 0.2]] : [['gz-cell', 0.6], ['gz-front', 0.4]];
  return [['gz-cell', 0.7], ['gz-front', 0.3]];
}

function lwPick(mix, u) {
  let t = u;
  for (const [k, w] of mix) {
    t -= w;
    if (t <= 0) return k;
  }
  return mix[mix.length - 1][0];
}

const wallBandsMeta = [];
let wallCount = 0;
for (const B of LW_BANDS) {
  const taken = [];
  const putWall = (key, x) => {
    const sp = specOf('tungang', key, 0);
    const W = Number(sp.w);
    taken.push([x - W / 2, x + W / 2]);
    addLot({
      id: `lw.wall.${B.k}.${wallCount++}`,
      kit: 'tungang',
      key,
      v: 0,
      x,
      y: B.y,
      z: B.z,
      ry: 0,
      kind: 'wall',
      wall_band: B.k,
    }, false);
  };
  for (const [key, x] of LW_SPECIAL[B.k]) putWall(key, x);
  let x = -B.half + 2;
  let n = 0;
  while (x < B.half - 2 && n < 400) {
    n++;
    const key = lwPick(lwMix(B.k, x), U(B.k, n, 11));
    const W = Number(specOf('tungang', key, 0).w);
    const c = x + W / 2;
    if (c + W / 2 > B.half - 2) break;
    const hit = taken.find((t) => c + W / 2 > t[0] - 2.5 && c - W / 2 < t[1] + 2.5);
    if (hit) {
      x = hit[1] + 2.5;
      continue;
    }
    putWall(key, c);
    x = c + W / 2 + 2.5 + 2.5 * U(B.k, n, 17);
  }
  wallBandsMeta.push({ k: B.k, z: B.z, y: B.y, h: LW.BAND_H, half: B.half });
}

// 4 shoreline lotus ponds
for (const [i, px] of [[0, -300], [1, -210], [2, 236], [3, 330]]) {
  addLot({
    id: `lw.pond.${i}`,
    kit: 'tungang',
    key: 'gz-lotus-pond',
    v: 0,
    x: px,
    y: LAKE_Y_REL + 0.15,
    z: 432.0,
    ry: 0,
    kind: 'pond',
    water: true,
  }, false);
}

/* ---- 6. Bench streets & Stair Foot plaza (from 89zl-lw-site.js) ---- */
const LW_ROWS = [400, 270, 140, 10, -120, -196];
const LW_COLS = [-940, -760, -570, -380, -190, 0, 190, 380, 570, 760, 940];
const LW_PLAZA = { x0: -84, x1: 84, z0: -268, z1: -204 };
const LW_W = { avenue: 12, main: 8, side: 6 };

const ways = [];
ways.push({ id: 'foot_street', cls: 'main', w: 7.5, pts: [[-700, -269], [700, -269]] });
ways.push({ id: 'shore', cls: 'main', w: LW_W.main, pts: [[-980, LW_ROWS[0]], [980, LW_ROWS[0]]] });
for (let r = 1; r < LW_ROWS.length - 1; r++) {
  ways.push({ id: 'terrace.' + r, cls: 'main', w: LW_W.main, pts: [[-940, LW_ROWS[r]], [940, LW_ROWS[r]]] });
}
ways.push({ id: 'top', cls: 'side', w: LW_W.side, pts: [[-380, LW_ROWS[5]], [380, LW_ROWS[5]]] });
ways.push({ id: 'bazaar', cls: 'avenue', w: LW_W.avenue, pts: [[0, LW.SHORE + 2], [0, LW_PLAZA.z1]] });
for (const cx of LW_COLS) {
  if (cx !== 0 && Math.abs(cx) < 940) {
    ways.push({ id: 'cross.' + cx, cls: 'side', w: LW_W.side, pts: [[cx, LW_ROWS[0]], [cx, Math.abs(cx) <= 380 ? LW_ROWS[5] : LW_ROWS[4]]] });
  }
}

/* ---- 7. Blocks & flanking agricultural fields ---- */
const blocks = [];
const fields = [];
for (let r = 0; r < LW_ROWS.length - 1; r++) {
  for (let c = 0; c < LW_COLS.length - 1; c++) {
    const xa = LW_COLS[c];
    const xb = LW_COLS[c + 1];
    const za = LW_ROWS[r + 1];
    const zb = LW_ROWS[r];
    if (r === LW_ROWS.length - 2 && (xa < -380 || xb > 380)) continue;
    const wOf = (x) => (x === 0 ? LW_W.avenue : Math.abs(x) >= 940 ? 0 : LW_W.side);
    const i0 = xa + wOf(xa) / 2 + 1;
    const i1 = xb - wOf(xb) / 2 - 1;
    const j0 = za + (r === LW_ROWS.length - 2 ? LW_W.side : LW_W.main) / 2 + 1;
    const j1 = zb - LW_W.main / 2 - 1;
    const centre = Math.max(Math.abs(xa), Math.abs(xb)) <= 380;
    const kind = !centre ? 'field' : (r === LW_ROWS.length - 2 || r === LW_ROWS.length - 3) ? 'rich' : r === 0 ? 'shore' : r === 1 ? 'poor' : 'middle';
    const b = { id: `block.${r}.${c}`, x0: i0, x1: i1, z0: j0, z1: j1, kind };
    blocks.push(b);
    if (kind === 'field') {
      // Leave far-SW corner clear so Sitār Ḍrāi (xd.river.18) exits the northwest cove bay cleanly
      if ((i0 + i1) / 2 < -760 && (j0 + j1) / 2 > 270) continue;
      // Striped field plots matching HTML overview (alternating crop/soil/grain bands)
      const nStrips = 6;
      const sh = (j1 - j0) / nStrips;
      for (let s = 0; s < nStrips; s++) {
        const cropIdx = (r + c + s) % 4;
        const crop = ['rice_green', 'grain_gold', 'tilled_earth', 'pasture'][cropIdx];
        fields.push({
          x0: +(i0 + 1.5).toFixed(2),
          x1: +(i1 - 1.5).toFixed(2),
          z0: +(j0 + s * sh + 0.8).toFixed(2),
          z1: +(j0 + (s + 1) * sh - 0.8).toFixed(2),
          crop,
        });
      }
    }
  }
}

/* ---- 8. Landmarks (all verified in packed GLB metadata) ---- */
const MARKS = [
  ['xanadu', 'xa_customs_house', -66, -238, Math.PI / 2, 'customs', 0, { venue: 'customs_lock_house' }],
  ['xanadu', 'xa_rich_b', 66, -238, -Math.PI / 2, 'factor', 0, {}],
  ['xanadu', 'xa_warehouse', 58, -180, -Math.PI / 2, 'strongroom', 0, {}],
  ['xanadu', 'xa_shops', -30, -246, Math.PI / 2, 'bazaar', 0, {}],
  ['xanadu', 'xa_shops', 30, -246, Math.PI / 2, 'bazaar', 0, {}],
  ['xanadu', 'xa_shop_turk_a', -30, -222, Math.PI / 2, 'bazaar', 0, {}],
  ['xanadu', 'xa_shop_turk_b', 30, -222, Math.PI / 2, 'bazaar', 0, {}],
  ['xanadu', 'xa_teahouse', -58, -182, Math.PI / 2, 'bazaar', 0, {}],
  ['xanadu', 'xa_barracks', 150, -166, Math.PI, 'garrison', 0, {}],
  ['xanadu', 'xa_watch', -370, -150, Math.PI, 'garrison', 0, {}],
  ['xanadu', 'xa_watch', 370, -150, Math.PI, 'garrison', 0, {}],
  ['xanadu', 'xa_quay', -48, 424, 0, 'quay', 0, { water: true, y: LAKE_Y_REL + 1.25 }],
  ['xanadu', 'xa_quay', 48, 424, 0, 'quay', 0, { water: true, y: LAKE_Y_REL + 1.25 }],
  ['xanadu', 'xa_boatshed', -118, 424, 0, 'quay', 0, { water: true, y: LAKE_Y_REL + 1.15 }],
  ['xanadu', 'xa_boatshed', 118, 424, 0, 'quay', 0, { water: true, y: LAKE_Y_REL + 1.15 }],
  ['xanadu', 'xa_warehouse', -64, 408, 0, 'quay', 0, {}],
  ['xanadu', 'xa_warehouse', 64, 408, 0, 'quay', 0, {}],
  ['qiblai', 'qb_caravanserai', -850, 195, Math.PI / 2, 'caravanserai', 0, {}],
  ['xanadu', 'xa_corral', -850, 115, Math.PI / 2, 'caravanserai', 0, {}],
  ['qiblai', 'qb_monastery', 900, 150, -Math.PI / 2, 'monastery', 0, { spoke: 'turquoise' }],
];

MARKS.forEach(([kit, key, x, z, ry, kind, v, extra], idx) => {
  addLot(Object.assign({ id: `lw.mark.${idx}`, kit, key, v, x, z, ry, kind }, extra), false);
});

// Reserve plaza box so houses don't land inside Stair Foot plaza
placedBoxes.push({ x: 0, z: (LW_PLAZA.z0 + LW_PLAZA.z1) / 2, hw: (LW_PLAZA.x1 - LW_PLAZA.x0) / 2 + 2, hd: (LW_PLAZA.z1 - LW_PLAZA.z0) / 2 + 2 });

/* ---- 9. Farmhouses centered in flanking field blocks (skip east monastery block) ---- */
let farmCount = 0;
for (const b of blocks) {
  if (b.kind !== 'field') continue;
  const fx = (b.x0 + b.x1) / 2;
  const fz = (b.z0 + b.z1) / 2;
  if (fx > 750 && fz > 50 && fz < 260) continue; // monastery spur
  if (fx < -750 && fz > 200) continue; // caravanserai block
  if (addLot({
    id: `lw.farm.${farmCount++}`,
    kit: 'xanadu',
    key: 'xa_farm',
    v: lwHash(b.id) % 3,
    x: fx,
    z: fz,
    ry: fz < 0 ? Math.PI : 0,
    kind: 'farm',
  }, true, 6.0)) {
    // OK
  }
}

/* ---- 10. Dense Xanadui built blocks (frontage + courtyard infill, zero overlap) ---- */
const POOLS = {
  rich: ['xa_rich_a', 'xa_rich_c', 'xa_house_turk_a', 'xa_house_turk_b', 'xa_andean_rich'],
  middle: ['xa_mid_a', 'xa_mid_b', 'xa_mid_c', 'xa_andean_mid', 'xa_shop_turk_a', 'xa_workshop'],
  poor: ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor', 'xa_workshop'],
  shore: ['xa_poor_a', 'xa_poor_c', 'xa_andean_poor', 'xa_warehouse', 'xa_workshop'],
};

let benchCount = 0;
for (const b of blocks) {
  if (b.kind === 'field') continue;
  const pool = POOLS[b.kind];
  const stepX = b.kind === 'rich' ? 24 : b.kind === 'middle' ? 20 : 18;
  const stepZ = b.kind === 'rich' ? 24 : b.kind === 'middle' ? 20 : 18;
  const inset = 9.0;
  let idx = 0;
  for (let z = b.z0 + inset; z <= b.z1 - inset; z += stepZ) {
    for (let x = b.x0 + inset; x <= b.x1 - inset; x += stepX) {
      idx++;
      // Keep breathing-room alleys/courtyards inside each block matching the HTML screenshot
      const jx = (U(b.x0, idx, 31) - 0.5) * 4.5;
      const jz = (U(b.z0, idx, 37) - 0.5) * 4.5;
      const px = x + jx;
      const pz = z + jz;
      const skipChance = b.kind === 'rich' ? 0.24 : b.kind === 'shore' ? 0.30 : 0.22;
      if (U(idx, px | 0, pz | 0) < skipChance) continue;
      // Avoid bazaar avenue & central plaza
      if (Math.abs(px) < 12.0) continue;
      if (px > LW_PLAZA.x0 - 4 && px < LW_PLAZA.x1 + 4 && pz > LW_PLAZA.z0 - 4 && pz < LW_PLAZA.z1 + 4) continue;
      const key = pool[Math.floor(U(b.z0 + idx, b.x0, 41) * pool.length)];
      const onEdgeZ = Math.abs(z - (b.z0 + inset)) < stepZ * 0.6 || Math.abs(z - (b.z1 - inset)) < stepZ * 0.6;
      const ry = onEdgeZ ? (z < (b.z0 + b.z1) / 2 ? Math.PI : 0) : (px < 0 ? Math.PI / 2 : -Math.PI / 2);
      const sp = specOf('xanadu', key, 0);
      const v = lwHash(b.id + ':' + idx) % 3;
      const cand = {
        id: `lw.lot.${benchCount}`,
        kit: 'xanadu',
        key,
        v,
        x: px,
        z: pz,
        ry,
        kind: 'lot',
        cls: b.kind,
        w: Number(sp.w),
        d: Number(sp.d),
        h: Number(sp.h),
      };
      if (addLot(cand, true, 2.0)) benchCount++;
    }
  }
}

/* ---- 11. Moored cove boats & streetlamps ---- */
const boats = [];
const boatDefs = [
  ['xa_barge', -75, 452, Math.PI * 0.45],
  ['xa_barge', 75, 455, -Math.PI * 0.42],
  ['xa_skiff', -160, 446, 0.25],
  ['xa_skiff', -135, 456, -0.15],
  ['xa_skiff', 142, 448, 0.1],
  ['xa_skiff', 175, 458, -0.3],
  ['xa_skiff', 0, 468, Math.PI * 0.5],
];
for (let i = 0; i < boatDefs.length; i++) {
  const [bk, bx, bz, bry] = boatDefs[i];
  const tb = PACKS.xanadu;
  const keyUse = tb[bk + '#0'] ? bk : (tb['xa_boat#0'] ? 'xa_boat' : null);
  if (!keyUse) continue;
  const sp = specOf('xanadu', keyUse, 0);
  boats.push({ id: `lw.boat.${i}`, kit: 'xanadu', key: keyUse, v: 0, x: bx, y: LAKE_Y_REL + 0.04, z: bz, ry: bry, w: Number(sp.w), d: Number(sp.d), h: Number(sp.h) });
}

const lamps = [];
for (let z = -200; z <= 410; z += 36) {
  lamps.push({ x: -7.5, z, ry: Math.PI / 2 });
  lamps.push({ x: 7.5, z, ry: -Math.PI / 2 });
}
for (let x = -340; x <= 340; x += 68) {
  if (Math.abs(x) < 18) continue;
  lamps.push({ x, z: 405.5, ry: Math.PI });
  lamps.push({ x, z: -263.0, ry: 0 });
}

/* ---- 12. Write outputs (UTF-8 LF) ---- */
fs.mkdirSync(OUT_DIR, { recursive: true });
const gMeta = {
  format: 'krator-lightwall-ground',
  version: 1,
  id: 'slaitwal0001',
  origin_sphere: ORIGIN_SPHERE,
  rot_rad: 0.0,
  datum_m: DATUM_M,
  lake_y_rel: LAKE_Y_REL,
  x0: X0,
  x1: X1,
  z0: Z0,
  z1: Z1,
  nx: NX,
  nz: NZ,
  step: STEP,
  edge_fade: 70.0,
};

const doc = {
  format: 'krator-lightwall-town-laid',
  version: 1,
  from: 'settlements/lightwall/world/lay_town.js',
  source: 'settlements/lightwall/targets/town/89zl-lw-site.js',
  id: 'slaitwal0001',
  key: 'lightwall',
  name: 'Lāitwāl',
  subtitle: 'The Light Wall — Glazier Moonglass Hold & Xanadui Bench Town (pop. 5,000)',
  frame: {
    origin_sphere: ORIGIN_SPHERE,
    rot_rad: 0.0,
    datum_m: DATUM_M,
    lake_y_rel: LAKE_Y_REL,
    centre_local: [0.0, DATUM_M + 8.0, 20.0],
    mount_r: 6500.0,
    drop_r: 11500.0,
  },
  cove: {
    id: 'xd.laitwal.cove',
    center_local: [0.0, 655.0],
    a: 960.0,
    b: 225.0,
    water_y_rel: LAKE_Y_REL,
    depth: 5.5,
    seed: 2.4,
  },
  wall_bands: wallBandsMeta,
  plaza: LW_PLAZA,
  fields,
  ways,
  lots,
  boats,
  lamps,
};

fs.writeFileSync(path.join(OUT_DIR, 'town-ground.bin'), binBuf);
fs.writeFileSync(path.join(OUT_DIR, 'town-ground.json'), JSON.stringify(gMeta, null, 2) + '\n', 'utf8');
fs.writeFileSync(path.join(OUT_DIR, 'town-laid.json'), JSON.stringify(doc, null, 1) + '\n', 'utf8');

console.log(`Exported Lāitwāl -> ${OUT_DIR}`);
console.log(`  ground: ${NX}x${NZ} @ ${STEP} m (datum ${DATUM_M} m, cove y_rel ${LAKE_Y_REL} m)`);
console.log(`  lots: ${lots.length} (wall=${wallCount}, ponds=4, marks=${MARKS.length}, farms=${farmCount}, bench=${benchCount})`);
console.log(`  ways: ${ways.length}, fields: ${fields.length}, boats: ${boats.length}, lamps: ${lamps.length}`);
