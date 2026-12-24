#!/usr/bin/env node
/* node settlements/kirstabal/world/lay_town.js
   [G data] FULL CANONICAL KIRSTABAL ON THE DRAWN OPEN-WORLD GROUND (sl758m2396, pop. ~3,000, 660 m Chiang Mai slate wall + Lake Qiblai harbour).
   Runs settlements/kirstabal/src/41-ks-town.js directly via test-ks-town.js, backed by real baked xanadu-lake/kits + lower-lake-survey/kits
   dimensions, tiles continuous slate walls and harbour stone mole (ZERO gaps!), omits out-of-grid 5 km Strongbow bridge spans and vacant
   construction stakes, and builds a smooth terraced cut ground (kirstabal-cut-ground.{bin,json}).
   Outputs:
     godot/data/lower-lake-survey/kirstabal-laid.json
     godot/data/lower-lake-survey/kirstabal-cut-ground.{bin,json}
*/
'use strict';

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..', '..');
const SURVEY_DIR = path.join(ROOT, 'godot', 'data', 'lower-lake-survey');
const LAKE_KITS = path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits');
const LL_KITS = path.join(SURVEY_DIR, 'kits');

const LL_KEYS = new Set([
  'xa_monastery_white', 'xa_harbour_warehouse', 'xa_serai',
  'xa_tea_factory', 'xa_latex_house',
  'xa_rich_a_badgir', 'xa_rich_c_badgir', 'xa_mid_a_badgir', 'xa_house_turk_a_badgir',
  'xa_poor_b_badgir', 'xa_mid_b_badgir', 'xa_house_turk_b_badgir',
]);

/* Load canonical Kirstabal modules */
const { K, dims: srcDims } = require(path.join(ROOT, 'settlements', 'kirstabal', 'test-ks-town.js'));

/* Load authoritative baked prototype packs */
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
  const cands = [key];
  if (key.endsWith('_badgir')) cands.push(key.replace(/_badgir$/, ''));
  for (const ck of cands) {
    for (const kid of PACK_ORDER) {
      const P = PACKS[kid];
      const want = ck + '#' + (v | 0);
      if (P[want]) return { kit: kid, key: ck, v: v | 0, p: P[want], ll: false };
      if (P[ck + '#0']) return { kit: kid, key: ck, v: 0, p: P[ck + '#0'], ll: false };
      const alt = Object.keys(P).find(k => k.startsWith(ck + '#'));
      if (alt) return { kit: kid, key: ck, v: +alt.split('#')[1] || 0, p: P[alt], ll: false };
    }
  }
  return null;
}

const r3 = v => Math.round(v * 1000) / 1000;
const smooth = (a, b, x) => {
  const t = Math.max(0, Math.min(1, (x - a) / (b - a)));
  return t * t * (3 - 2 * t);
};

/* Load sampled drawn shore-aligned ground (u NE along shore, v SE inland, -v NW into Lake Qiblai) */
const G = JSON.parse(fs.readFileSync(path.join(SURVEY_DIR, 'kirstabal-city-ground.json'), 'utf8'));
const GB = fs.readFileSync(path.join(SURVEY_DIR, 'kirstabal-city-ground.bin'));
const DATUM = G.datum_m; // -780.48

function gIdx(iu, iv) {
  const cu = Math.max(0, Math.min(G.nx - 1, iu));
  const cv = Math.max(0, Math.min(G.nz - 1, iv));
  const q = GB.readInt16LE((cv * G.nx + cu) * 2);
  return q === -32768 ? 0 : q * 0.1;
}
function Hraw(u, v) {
  const fu = (u - G.x0) / G.step;
  const fv = (v - G.z0) / G.step;
  const iu = Math.floor(fu), iv = Math.floor(fv);
  if (iu < 0 || iv < 0 || iu >= G.nx - 1 || iv >= G.nz - 1) return gIdx(iu, iv);
  const tu = fu - iu, tv = fv - iv;
  return (gIdx(iu, iv) * (1 - tu) + gIdx(iu + 1, iv) * tu) * (1 - tv) +
         (gIdx(iu, iv + 1) * (1 - tu) + gIdx(iu + 1, iv + 1) * tu) * tv;
}

const toUV = (x, z) => [KS_GROUND.u(x, z), KS_GROUND.v(x, z)];
function rotFromKS(ryKS) {
  const dx = Math.sin(ryKS), dz = Math.cos(ryKS);
  const du = dx * KS_GROUND.UX[0] + dz * KS_GROUND.UX[1];
  const dv = dx * KS_GROUND.VX[0] + dz * KS_GROUND.VX[1];
  return Math.atan2(du, dv);
}

const CUT_HALF = G.half; // 1000
const CUT_C0 = G.c0;     // 0
const CUT_C1 = G.c1;     // 440
const CUT_STEP = G.step; // 4
const CUT_N = G.nx;      // 501

const gardenUVs = K.gardens.map(g => {
  const hw = g.nu * 4, hh = g.nv * 4;
  return {
    id: g.id, u0: g.c[0] - hw, v0: g.c[1] - hh, u1: g.c[0] + hw, v1: g.c[1] + hh,
    y: 6.0 + Math.max(0, Math.min(1, (g.c[1] - 94) / 692)) * 22.0,
  };
});

const moatUV = K.moat ? K.moat.line.map(p => toUV(p[0], p[1])) : [];
function distToClosedPoly(u, v, poly) {
  let best = 1e9;
  for (let i = 0; i < poly.length; i++) {
    const a = poly[i], b = poly[(i + 1) % poly.length];
    const dx = b[0] - a[0], dz = b[1] - a[1], L2 = dx * dx + dz * dz;
    const t = L2 ? Math.max(0, Math.min(1, ((u - a[0]) * dx + (v - a[1]) * dz) / L2)) : 0;
    best = Math.min(best, Math.hypot(u - a[0] - dx * t, v - a[1] - dz * t));
  }
  return best;
}

function targetKirstabalH(u, v) {
  const nat = Hraw(u, v);
  // Dredge harbour basin cleanly north of v = -6 across u in [-420, +240]
  if (v < -6 && u >= -440 && u <= 260) {
    const dEdge = Math.min(smooth(-440, -360, u), 1 - smooth(180, 260, u));
    const depth = Math.min(nat, -3.5 - smooth(-10, -52, v) * 2.0);
    return nat + (depth - nat) * dEdge * smooth(-4, -14, v);
  }
  // Quay apron flat at +2.4 m across u in [-460, +240], v in [-6, +68]
  const dQuayU = Math.max(-460 - u, 0, u - 240);
  const dQuayV = Math.max(-6 - v, 0, v - 68);
  const wQuay = 1 - smooth(0, 32, Math.hypot(dQuayU, dQuayV));

  // Walled square + outside quarters gentle apron (+6 m near Lake Gate -> +28 m near Scarp Gate -> +34 m at monastery)
  const dSqU = Math.max(-560 - u, 0, u - 620);
  const dSqV = Math.max(80 - v, 0, v - 910);
  const wSq = (1 - smooth(0, 140, dSqU)) * (1 - smooth(0, 140, dSqV));
  const slopeY = 6.0 + Math.max(0, Math.min(1, (v - 94) / 790)) * 26.0;

  let h = nat;
  if (wSq > 0) h = h + (slopeY - h) * wSq;

  // Level each chahar-bagh garden square
  for (const g of gardenUVs) {
    const dg = Math.hypot(Math.max(g.u0 - u, 0, u - g.u1), Math.max(g.v0 - v, 0, v - g.v1));
    if (dg < 10) {
      const wg = 1 - smooth(0, 10, dg);
      h = h + (g.y - h) * wg;
    }
  }

  if (wQuay > 0) h = h + (2.4 - h) * wQuay;

  // Recess Chiang Mai moat gently (-2.8 m)
  if (moatUV.length) {
    const dm = distToClosedPoly(u, v, moatUV);
    if (dm < 11) {
      const wm = 1 - smooth(5.5, 11, dm);
      h = h - 2.8 * wm;
    }
  }

  const wEdge = 1 - smooth(CUT_HALF - 110, CUT_HALF - 10, Math.max(Math.abs(u - CUT_C0), Math.abs(v - CUT_C1)));
  return nat + (h - nat) * wEdge;
}

const cutBin = Buffer.alloc(CUT_N * CUT_N * 2);
for (let j = 0; j < CUT_N; j++) {
  const v = CUT_C1 - CUT_HALF + j * CUT_STEP;
  for (let i = 0; i < CUT_N; i++) {
    const u = CUT_C0 - CUT_HALF + i * CUT_STEP;
    const h = targetKirstabalH(u, v);
    cutBin.writeInt16LE(Math.max(-32767, Math.min(32767, Math.round(h * 10))), (j * CUT_N + i) * 2);
  }
}

function Hcut(u, v) {
  const fu = (u - (CUT_C0 - CUT_HALF)) / CUT_STEP;
  const fv = (v - (CUT_C1 - CUT_HALF)) / CUT_STEP;
  const iu = Math.max(0, Math.min(CUT_N - 2, Math.floor(fu)));
  const iv = Math.max(0, Math.min(CUT_N - 2, Math.floor(fv)));
  const tu = Math.max(0, Math.min(1, fu - iu)), tv = Math.max(0, Math.min(1, fv - iv));
  const a0 = cutBin.readInt16LE((iv * CUT_N + iu) * 2) * 0.1;
  const b0 = cutBin.readInt16LE((iv * CUT_N + iu + 1) * 2) * 0.1;
  const c0 = cutBin.readInt16LE(((iv + 1) * CUT_N + iu) * 2) * 0.1;
  const d0 = cutBin.readInt16LE(((iv + 1) * CUT_N + iu + 1) * 2) * 0.1;
  return (a0 + (b0 - a0) * tu) * (1 - tv) + (c0 + (d0 - c0) * tu) * tv;
}

const lots = [];
const llLots = [];
const gardenLots = [];
const boats = [];
const missing = new Set();

function pushLot(rawKey, rawV, u, v, ry, yOpt, extra) {
  const res = resolveProto(rawKey, rawV);
  if (!res) { missing.add(rawKey); return null; }
  const isGarden = !!(extra && extra.garden);
  const targetArr = isGarden ? gardenLots : (res.ll ? llLots : lots);
  const gy = Hcut(u, v);
  const y = yOpt != null ? yOpt : gy;
  const rec = Object.assign({
    id: (extra && extra.id) || ('ks.lot.' + (lots.length + llLots.length + gardenLots.length)),
    kit: res.kit,
    key: res.key,
    v: res.v,
    x: r3(u),
    y: r3(y),
    z: r3(v),
    ry: r3(ry),
    w: r3(res.p.w || 10),
    d: r3(res.p.d || 10),
    h: r3(res.p.h || 8),
    base: r3(Math.min(y, gy) - 1.2),
  }, extra || {});
  rec.kit = res.kit;
  rec.key = res.key;
  rec.v = res.v;
  targetArr.push(rec);
  return rec;
}

/* 1. Canonical walled square + landmarks + outside quarters (skip vacant construction stakes) */
let skippedVacant = 0;
for (const L of K.lots) {
  if (L.vacant) { skippedVacant++; continue; }
  const [u, v] = toUV(L.x, L.z);
  if (Math.abs(u) > CUT_HALF - 40 || v < 10 || v > CUT_C1 + CUT_HALF - 40) continue;
  pushLot(L.key, L.v, u, v, rotFromKS(L.ry), null, { id: L.id, kind: L.cls || 'lot' });
}

/* 2. Harbour quays, lighthouse, boatsheds, slip, drydock, warehouses, monastery, gardens, moat bridges & boats */
const QUAY_Y = 2.4;
for (const E of K.extra) {
  const [u, v] = toUV(E.x, E.z);
  const ry = rotFromKS(E.ry);
  // Omit out-of-grid 5 km Keb Riwa bridge spans (only keep moatbridges inside grid)
  if (E.kind === 'bridge' && !String(E.id).includes('moatbridge')) continue;
  if (Math.abs(u) > CUT_HALF - 40 || v < CUT_C1 - CUT_HALF + 40 || v > CUT_C1 + CUT_HALF - 40) {
    if (E.kind !== 'boat') continue;
  }
  if (E.kind === 'quay') {
    pushLot(E.key, E.v, u, -4, Math.PI, QUAY_Y, { id: E.id, kind: 'quay', base: -2.0 });
  } else if (E.kind === 'lighthouse') {
    pushLot(E.key, E.v, u, v, ry, QUAY_Y, { id: E.id, kind: 'lighthouse', base: -4.5 });
  } else if (E.kind === 'boatshed' || E.kind === 'slip') {
    pushLot(E.key, E.v, u, Math.max(-8, v), Math.PI, QUAY_Y - 0.5, { id: E.id, kind: E.kind, base: -2.5 });
  } else if (E.kind === 'drydock') {
    pushLot(E.key, E.v, u, Math.max(-24, v), Math.PI, QUAY_Y, { id: E.id, kind: 'drydock', base: -4.5 });
  } else if (E.kind === 'warehouse') {
    pushLot(E.key, E.v, u, Math.max(24, v), Math.PI, null, { id: E.id, kind: 'warehouse' });
  } else if (E.kind === 'monastery') {
    pushLot(E.key, E.v, u, v, ry, null, { id: E.id, kind: 'monastery' });
  } else if (E.kind === 'boat') {
    const res = resolveProto(E.key, E.v);
    if (res && v < -10 && Math.abs(u) < CUT_HALF - 60 && v > CUT_C1 - CUT_HALF + 60) {
      boats.push({ kit: res.kit, key: res.key, v: res.v, x: r3(u), y: 0.08, z: r3(v), ry: r3(ry), w: r3(res.p.w || 6), d: r3(res.p.d || 14), h: r3(res.p.h || 4) });
    }
  } else if (E.kind === 'garden') {
    const gObj = gardenUVs.find(g => g.id === E.garden);
    pushLot(E.key, E.v, u, v, ry, gObj ? gObj.y : null, { id: E.id, kind: 'garden', garden: true });
  } else if (E.kind === 'gardenwall') {
    const gObj = gardenUVs.find(g => g.id === E.garden);
    pushLot(E.key, E.v, u, v, ry, gObj ? gObj.y : null, { id: E.id, kind: 'gardenwall', garden: true });
  } else if (E.kind === 'bridge' && String(E.id).includes('moatbridge')) {
    pushLot('xa_bridge', 0, u, v, ry, Hcut(u, v) + 0.1, { id: E.id, kind: 'bridge', bridge: true });
  }
}

/* Continuous harbour stone mole (xa_mole_run baked w = 34.0 m, tiled <= 32.0 m pitch, ry = atan2(-dv, du)) */
for (const m of (K.moles || [])) {
  const A = toUV(m.a[0], m.a[1]), B = toUV(m.b[0], m.b[1]);
  const du = B[0] - A[0], dv = B[1] - A[1], L = Math.hypot(du, dv);
  const n = Math.max(1, Math.ceil(L / 32.0));
  const ry = Math.atan2(-dv, du);
  for (let i = 0; i < n; i++) {
    const t = (i + 0.5) / n;
    pushLot('xa_mole_run', 0, A[0] + du * t, A[1] + dv * t, ry, QUAY_Y, { id: m.id + ':' + i, kind: 'mole', base: -5.5 });
  }
}

/* 3. Continuous 660 m Slate Wall (xa_slate_wall baked w = 16.0 m tiled <= 15.2 m => ZERO gaps!) */
let wallTiles = 0;
if (K.wall) {
  for (const s of K.wall.segs) {
    const A = toUV(s.ax, s.az), B = toUV(s.bx, s.bz);
    const du = B[0] - A[0], dv = B[1] - A[1], L = Math.hypot(du, dv);
    if (L < 2) continue;
    const n = Math.max(1, Math.ceil(L / 15.2));
    const ry = Math.atan2(-dv, du);
    for (let i = 0; i < n; i++) {
      const t = (i + 0.5) / n;
      pushLot('xa_slate_wall', 0, A[0] + du * t, A[1] + dv * t, ry, null, { id: 'ks.owall.' + wallTiles++, kind: 'wall' });
    }
  }
  for (const c of K.wall.corners) {
    const [u, v] = toUV(c.x, c.z);
    pushLot('xa_slate_bastion', 0, u, v, 0, null, { id: 'ks.obast.' + c.id, kind: 'tower' });
  }
  for (const nd of K.wall.nodes) {
    const [u, v] = toUV(nd.x, nd.z);
    const ry = rotFromKS(nd.ry || 0);
    if (nd.kind === 'gate') {
      pushLot('xa_slate_gate', 0, u, v, ry, null, { id: 'ks.ogate.' + (nd.name || ''), kind: 'gate', gate: true });
    } else if (nd.kind === 'tower') {
      pushLot('xa_slate_tower', 0, u, v, ry, null, { id: 'ks.otow.' + wallTiles++, kind: 'tower' });
    }
  }
}

/* 4. Ways (clip Strongbow road inside grid) */
const ways = K.ways.map(w => ({
  id: w.id,
  cls: w.cls,
  w: w.w,
  pts: w.pts.map(p => toUV(p[0], p[1])).map(q => [r3(q[0]), r3(q[1])]),
}));

/* 5. Streetlamps along Lamp Way, Strongbow way & quay street */
const lamps = [];
for (let v = 130; v <= 760; v += 44) {
  for (const s of [-1, 1]) lamps.push({ x: r3(s * 6.5), z: r3(v), ry: s < 0 ? 0 : Math.PI });
}
for (let u = -320; u <= 320; u += 46) {
  if (Math.abs(u) < 20) continue;
  for (const s of [-1, 1]) lamps.push({ x: r3(u), z: r3(440 + s * 6.5), ry: s < 0 ? Math.PI / 2 : -Math.PI / 2 });
}
for (let u = -380; u <= 220; u += 48) {
  lamps.push({ x: r3(u), z: 42, ry: Math.PI });
}

if (missing.size > 0) {
  throw new Error('KIRSTABAL MISSING KEYS: ' + [...missing].join(', '));
}

/* Write cut-ground files */
fs.writeFileSync(path.join(SURVEY_DIR, 'kirstabal-cut-ground.bin'), cutBin);
fs.writeFileSync(path.join(SURVEY_DIR, 'kirstabal-cut-ground.json'), JSON.stringify({
  slug: 'kirstabal',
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
}, null, 2) + '\n');

const out = {
  slug: 'kirstabal',
  id: 'sl758m2396',
  name: 'Kirstabal',
  frame: {
    origin_sphere: G.origin_sphere,
    pin_sphere: G.pin_sphere,
    pin_local: G.pin_local,
    rot_rad: G.rot_rad,
    datum_m: DATUM,
    quay_y: QUAY_Y,
    centre: [0, 440],
  },
  counts: {
    lots: lots.length,
    ll_lots: llLots.length,
    garden_lots: gardenLots.length,
    boats: boats.length,
    walls: wallTiles,
    ways: ways.length,
    lamps: lamps.length,
    skipped_vacant: skippedVacant,
    missing: [...missing],
  },
  lots,
  ll_lots: llLots,
  garden_lots: gardenLots,
  boats,
  ways,
  lamps,
  moats: {
    outer: moatUV.map(p => [r3(p[0]), r3(p[1])]),
  },
};
fs.writeFileSync(path.join(SURVEY_DIR, 'kirstabal-laid.json'), JSON.stringify(out) + '\n');
console.log('KIRSTABAL LAID:', JSON.stringify(out.counts), 'origin_sphere=', G.origin_sphere);
