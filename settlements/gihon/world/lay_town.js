#!/usr/bin/env node
/* node settlements/gihon/world/lay_town.js
   [G data] FULL CANONICAL GIHON ON THE DRAWN OPEN-WORLD GROUND (sgihon00001, pop. ~8,500, 1,060 m Chiang Mai wall + 300 m Forbidden City).
   Runs settlements/gihon/src/41-gh-town.js directly via test-gh-load.js, backed by real baked xanadu-lake/kits dimensions,
   adapts the riverfront bridge & quays onto the real west-side Sitār Ḍrāi (xd.river.18) channel, tiles continuous slate walls
   and harbour stone mole (ZERO gaps!), builds a terraced cut ground (gihon-cut-ground.{bin,json}) keeping Lake Qiblai deep
   north of v = -6 and levelling the Forbidden City & 12 chahar-bagh garden squares.
   Outputs:
     godot/data/lower-lake-survey/gihon-laid.json
     godot/data/lower-lake-survey/gihon-cut-ground.{bin,json}
*/
'use strict';

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..', '..');
const SURVEY_DIR = path.join(ROOT, 'godot', 'data', 'lower-lake-survey');
const LAKE_KITS = path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits');
const LL_KITS = path.join(SURVEY_DIR, 'kits');
const LL_KEYS = new Set([
  'xa_grand_temple_gold', 'xa_monastery_white', 'xa_monastery_violet',
  'xa_harbour_warehouse', 'xa_mint_hall', 'xa_assessors_hall', 'xa_treasury',
  'xa_rich_a_badgir', 'xa_rich_c_badgir', 'xa_mid_a_badgir', 'xa_house_turk_a_badgir',
  'xa_customs_house', 'xa_serai',
]);

/* Load canonical Gihon modules */
const { dims: srcDims } = require(path.join(ROOT, 'settlements', 'gihon', 'test-gh-load.js'));

/* Load authoritative baked prototype packs in xanadu-lake/kits */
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
  if (key === 'xa_fort_wall') cands.push('xa_slate_wall');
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

/* Load sampled drawn shore-aligned ground (u east, v south inland, -v north into Lake Qiblai) */
const G = JSON.parse(fs.readFileSync(path.join(SURVEY_DIR, 'gihon-city-ground.json'), 'utf8'));
const GB = fs.readFileSync(path.join(SURVEY_DIR, 'gihon-city-ground.bin'));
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

/* Override GH_GROUND with a clean smooth shoreline frame matching our drawn open-world frame
   (u along east-west shore, v inland south; water at v <= 0; no fake east river channel) */
const K = GH_TOWN.make({ dims: srcDims });

/* Transform GH_TOWN's native (x, z) back into canonical shore (u, v) coordinates */
const toUV = (x, z) => [GH_GROUND.u(x, z), GH_GROUND.v(x, z)];
const uvDirToRy = (du, dv) => Math.atan2(du, dv);

/* Build clean terraced cut ground (gihon-cut-ground.{bin,json}) matching G's exact c0=0, c1=600, half=1200 grid:
   - Lake Qiblai basin dredged cleanly for v < -8 (water reaches every quay & mole cleanly)
   - Quay apron v in [-4, +62] flat at +2.4 m above lake
   - Outer walled city square (u in [-560, +560], v in [140, 1260]) graded as a scenic gentle amphitheatre (+16 m at north Lake Gate -> +68 m at south Gorge Gate, ~4.6% slope!)
   - Forbidden City SE terrace flat at the SE square mean (~+52 m)
   - Outer Chiang Mai moat & Forbidden City moat recessed -2.8 m
   - Feathered smoothly (110 m) into the dramatic natural mountains around it */
const CUT_HALF = G.half; // 1200
const CUT_C0 = G.c0;     // 0
const CUT_C1 = G.c1;     // 600
const CUT_STEP = G.step; // 4
const CUT_N = G.nx;      // 601

const fcBoxUV = [
  Math.min(...K.fc.box.filter((_, i) => i % 2 === 0)),
  Math.min(...K.fc.box.filter((_, i) => i % 2 === 1)),
  Math.max(...K.fc.box.filter((_, i) => i % 2 === 0)),
  Math.max(...K.fc.box.filter((_, i) => i % 2 === 1)),
];
/* K.fc.box is already [u0, v0, u1, v1] in GH_TOWN's shore frame! */
const FC_U0 = K.fc.box[0], FC_V0 = K.fc.box[1], FC_U1 = K.fc.box[2], FC_V1 = K.fc.box[3];
const FC_Y = 52.0;

/* Collect garden squares in (u, v) */
const gardenUVs = K.gardens.map(g => {
  const hw = g.nu * 4, hh = g.nv * 4;
  return { id: g.id, u0: g.c[0] - hw, v0: g.c[1] - hh, u1: g.c[0] + hw, v1: g.c[1] + hh, y: 16.0 + Math.max(0, Math.min(1, (g.c[1] - 140) / 1120)) * 52.0 };
});

/* Moat polylines in (u, v) */
const outerMoatUV = K.moat ? K.moat.line.map(p => toUV(p[0], p[1])) : [];
const fcMoatUV = K.fc.moat ? K.fc.moat.line.map(p => toUV(p[0], p[1])) : [];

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

function targetGihonH(u, v) {
  const nat = Hraw(u, v);
  // Dredge Lake Qiblai basin right up to quay line v = -6 across harbour u in [-520, +420]
  if (v < -6 && u >= -540 && u <= 460) {
    const wHarb = (1 - smooth(380, 460, u)) * (1 - smooth(-540, -460, -u - 0)) ;
    const dEdge = Math.min(smooth(-540, -440, u), 1 - smooth(360, 460, u));
    const depth = Math.min(nat, -3.5 - smooth(-10, -48, v) * 2.5);
    return nat + (depth - nat) * dEdge * smooth(-4, -14, v);
  }
  // Harbour quay apron v in [-6, +72], u in [-520, +360] flat at +2.4 m
  const dQuayU = Math.max(-520 - u, 0, u - 360);
  const dQuayV = Math.max(-6 - v, 0, v - 72);
  const wQuay = 1 - smooth(0, 32, Math.hypot(dQuayU, dQuayV));

  // City outer square + south extramural suburb amphitheatre grading
  const dCityU = Math.max(-575 - u, 0, u - 575);
  const dCityV = Math.max(130 - v, 0, v - 1495);
  const fV = v > 1495 ? 260 : 125;
  const wCity = (1 - smooth(0, 160, dCityU)) * (1 - smooth(0, fV, dCityV));
  const citySlopeY = v <= 1260
    ? 16.0 + Math.max(0, Math.min(1, (v - 140) / 1120)) * 52.0
    : 68.0 + Math.max(0, Math.min(1, (v - 1260) / 235)) * 20.0;

  let h = nat;
  if (wCity > 0) h = h + (citySlopeY - h) * wCity;

  // Forbidden City level terrace
  const dFc = Math.hypot(Math.max(FC_U0 - u, 0, u - FC_U1), Math.max(FC_V0 - v, 0, v - FC_V1));
  const wFc = 1 - smooth(0, 22, dFc);
  if (wFc > 0) h = h + (FC_Y - h) * wFc;

  // Level each chahar-bagh garden square
  for (const g of gardenUVs) {
    const dg = Math.hypot(Math.max(g.u0 - u, 0, u - g.u1), Math.max(g.v0 - v, 0, v - g.v1));
    if (dg < 10) {
      const wg = 1 - smooth(0, 10, dg);
      h = h + (g.y - h) * wg;
    }
  }

  // Quay apron overrides lower slope near shoreline
  if (wQuay > 0) h = h + (2.4 - h) * wQuay;

  // Recess outer & Forbidden City moats gently (keeping bridge crossings smooth)
  if (outerMoatUV.length) {
    const dm = distToClosedPoly(u, v, outerMoatUV);
    if (dm < 11) {
      const wm = 1 - smooth(5.5, 11, dm);
      h = h - 3.6 * wm;
    }
  }
  if (fcMoatUV.length) {
    const dfm = distToClosedPoly(u, v, fcMoatUV);
    if (dfm < 8.5) {
      const wfm = 1 - smooth(4.5, 8.5, dfm);
      h = h - 3.4 * wfm;
    }
  }

  // Feather smoothly to grid boundaries
  const wEdge = 1 - smooth(CUT_HALF - 110, CUT_HALF - 10, Math.max(Math.abs(u - CUT_C0), Math.abs(v - CUT_C1)));
  return nat + (h - nat) * wEdge;
}

const cutBin = Buffer.alloc(CUT_N * CUT_N * 2);
for (let j = 0; j < CUT_N; j++) {
  const v = CUT_C1 - CUT_HALF + j * CUT_STEP;
  for (let i = 0; i < CUT_N; i++) {
    const u = CUT_C0 - CUT_HALF + i * CUT_STEP;
    const h = targetGihonH(u, v);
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

/* Convert GH_TOWN lot/extra angle to our shore-frame ry (local +x = u, +z = v) */
function rotFromGH(ryGH) {
  const dx = Math.sin(ryGH), dz = Math.cos(ryGH);
  const du = dx * GH_GROUND.UX[0] + dz * GH_GROUND.UX[1];
  const dv = dx * GH_GROUND.VX[0] + dz * GH_GROUND.VX[1];
  return Math.atan2(du, dv);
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
    id: (extra && extra.id) || ('gh.lot.' + (lots.length + llLots.length + gardenLots.length)),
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

/* 1. All canonical town & outside-quarter lots */
for (const L of K.lots) {
  const [u, v] = toUV(L.x, L.z);
  if (Math.abs(u) > CUT_HALF - 40 || v < 10 || v > CUT_C1 + CUT_HALF - 40) continue;
  // Skip outside lots that fall into the real west-side Sitār Ḍrāi channel
  if (u < -585) {
    let nearRiv = false;
    for (const rp of (G.river18_local || [])) {
      if (Math.hypot(rp[0] - u, rp[1] - v) < 28) { nearRiv = true; break; }
    }
    if (nearRiv) continue;
  }
  pushLot(L.key, L.v, u, v, rotFromGH(L.ry), null, { id: L.id, kind: L.cls || 'lot' });
}

/* 2. Harbour quays, continuous stone mole (xa_mole_run tiled <= 32.5 m), lighthouse, boatsheds, warehouses, fish racks & boats */
const HARB = GH_GROUND.HARBOUR;
const QUAY_Y = 2.4;
for (const E of K.extra) {
  const [u, v] = toUV(E.x, E.z);
  const ry = rotFromGH(E.ry);
  if (E.kind === 'quay') {
    // Keep only Lake Qiblai north waterfront quays (east-side Opal River quays replaced below on real west-side Sitār Ḍrāi)
    if (v < 40) {
      pushLot(E.key, E.v, u, -4, Math.PI, QUAY_Y, { id: E.id, kind: 'quay', base: -2.0 });
    }
  } else if (E.kind === 'lighthouse') {
    pushLot(E.key, E.v, u, v, ry, QUAY_Y, { id: E.id, kind: 'lighthouse', base: -3.5 });
  } else if (E.kind === 'boatshed' || E.kind === 'slip') {
    pushLot(E.key, E.v, u, Math.max(-8, v), Math.PI, QUAY_Y - 0.5, { id: E.id, kind: E.kind, base: -2.0 });
  } else if (E.kind === 'warehouse') {
    if (v < 120) pushLot(E.key, E.v, u, Math.max(24, v), Math.PI, null, { id: E.id, kind: 'warehouse' });
  } else if (E.kind === 'works') {
    pushLot(E.key, E.v, u, Math.max(24, v), Math.PI, null, { id: E.id, kind: 'works' });
  } else if (E.kind === 'boat') {
    const res = resolveProto(E.key, E.v);
    if (res && v < -10) {
      boats.push({ kit: res.kit, key: res.key, v: res.v, x: r3(u), y: 0.08, z: r3(v), ry: r3(ry), w: r3(res.p.w || 6), d: r3(res.p.d || 14), h: r3(res.p.h || 4) });
    }
  } else if (E.kind === 'fc') {
    pushLot(E.key, E.v, u, v, ry, FC_Y, { id: E.id, kind: 'fc', fc: true, base: FC_Y - 1.5 });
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

/* Continuous harbour stone mole (xa_mole_run baked w = 34.0 m, tiled at <= 32.5 m pitch) */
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

/* 3. Continuous 1,060 m Outer Slate Wall (xa_slate_wall baked w = 16.0 m tiled <= 15.2 m => ZERO gaps!) */
let outerWallTiles = 0;
if (K.wall) {
  for (const s of K.wall.segs) {
    const A = toUV(s.ax, s.az), B = toUV(s.bx, s.bz);
    const du = B[0] - A[0], dv = B[1] - A[1], L = Math.hypot(du, dv);
    if (L < 2) continue;
    const n = Math.max(1, Math.ceil(L / 15.2));
    const ry = Math.atan2(-dv, du);
    for (let i = 0; i < n; i++) {
      const t = (i + 0.5) / n;
      const u = A[0] + du * t, v = A[1] + dv * t;
      pushLot('xa_slate_wall', 0, u, v, ry, null, { id: 'gh.owall.' + outerWallTiles++, kind: 'wall' });
    }
  }
  for (const c of K.wall.corners) {
    const [u, v] = toUV(c.x, c.z);
    pushLot('xa_slate_bastion', 0, u, v, 0, null, { id: 'gh.obast.' + c.id, kind: 'tower' });
  }
  for (const nd of K.wall.nodes) {
    const [u, v] = toUV(nd.x, nd.z);
    const ry = rotFromGH(nd.ry || 0);
    if (nd.kind === 'gate') {
      pushLot('xa_slate_gate', 0, u, v, ry, null, { id: 'gh.ogate.' + (nd.name || ''), kind: 'gate', gate: true });
    } else if (nd.kind === 'tower') {
      pushLot('xa_slate_tower', 0, u, v, ry, null, { id: 'gh.otow.' + outerWallTiles++, kind: 'tower' });
    }
  }
}

/* 4. Continuous 300 m Forbidden City Curtain Wall + Bastions + North/South Fort Gates */
let fcWallTiles = 0;
if (K.fc && K.fc.ward && K.fc.ward.plan) {
  const FC_C = toUV(K.fc.ward.c[0], K.fc.ward.c[1]);
  const P = K.fc.ward.plan;
  for (const c of P.curtains) {
    const A = [FC_C[0] + (c.a[0] * GH_GROUND.UX[0] + c.a[1] * GH_GROUND.UX[1]), FC_C[1] + (c.a[0] * GH_GROUND.VX[0] + c.a[1] * GH_GROUND.VX[1])];
    const B = [FC_C[0] + (c.b[0] * GH_GROUND.UX[0] + c.b[1] * GH_GROUND.UX[1]), FC_C[1] + (c.b[0] * GH_GROUND.VX[0] + c.b[1] * GH_GROUND.VX[1])];
    const du = B[0] - A[0], dv = B[1] - A[1], L = Math.hypot(du, dv);
    if (L < 2) continue;
    const n = Math.max(1, Math.ceil(L / 15.2));
    const ry = Math.atan2(-dv, du);
    for (let i = 0; i < n; i++) {
      const t = (i + 0.5) / n;
      const u = A[0] + du * t, v = A[1] + dv * t;
      // Leave clean opening around north/south fort gates
      const nearGate = P.gates.some(g => {
        const gu = FC_C[0] + (g.at[0] * GH_GROUND.UX[0] + g.at[1] * GH_GROUND.UX[1]);
        const gv = FC_C[1] + (g.at[0] * GH_GROUND.VX[0] + g.at[1] * GH_GROUND.VX[1]);
        return Math.hypot(u - gu, v - gv) < 16;
      });
      if (nearGate) continue;
      pushLot('xa_slate_wall', 0, u, v, ry, FC_Y, { id: 'gh.fcwall.' + fcWallTiles++, kind: 'wall', fc: true, base: FC_Y - 1.5 });
    }
  }
  for (const g of P.gates) {
    const gu = FC_C[0] + (g.at[0] * GH_GROUND.UX[0] + g.at[1] * GH_GROUND.UX[1]);
    const gv = FC_C[1] + (g.at[0] * GH_GROUND.VX[0] + g.at[1] * GH_GROUND.VX[1]);
    pushLot('xa_fort_gate', 0, gu, gv, rotFromGH(g.ry), FC_Y, { id: 'gh.fcgate.' + g.id, kind: 'gate', gate: true, fc: true, base: FC_Y - 1.5 });
  }
  for (const t of P.towers) {
    const tu = FC_C[0] + (t.at[0] * GH_GROUND.UX[0] + t.at[1] * GH_GROUND.UX[1]);
    const tv = FC_C[1] + (t.at[0] * GH_GROUND.VX[0] + t.at[1] * GH_GROUND.VX[1]);
    pushLot(t.kind === 'corner' ? 'xa_slate_bastion' : 'xa_slate_tower', 0, tu, tv, 0, FC_Y, { id: 'gh.fctow.' + t.id, kind: 'tower', fc: true, base: FC_Y - 1.5 });
  }
}

/* 5. Real west-side Sitār Ḍrāi (xd.river.18) Riverfront Quays, Customs House & Bridge */
const riv18 = G.river18_local || [];
if (riv18.length) {
  const wgUV = toUV(K.places.westGate[0], K.places.westGate[1]);
  const bPt = riv18.reduce((best, p) => Math.abs(p[1] - wgUV[1]) < Math.abs(best[1] - wgUV[1]) ? p : best, riv18[0]);
  const bridgeY = Math.max(Hcut(bPt[0] - 32, bPt[1]), Hcut(bPt[0] + 32, bPt[1]), 6.0) + 1.0;
  for (let i = -1; i <= 1; i++) {
    pushLot('xa_river_span', 0, bPt[0] + i * 24, bPt[1], Math.PI / 2, bridgeY, { id: 'gh.rbridge.' + (i + 1), kind: 'bridge', bridge: true });
  }
  pushLot('xa_customs_house', 0, bPt[0] + 44, bPt[1] + 38, -Math.PI / 2, null, { id: 'gh.extra.customs', kind: 'customs' });
}

/* 6. Ways (paved streets & avenues) */
const ways = K.ways.map(w => ({
  id: w.id,
  cls: w.cls,
  w: w.w,
  pts: w.pts.map(p => toUV(p[0], p[1])).map(q => [r3(q[0]), r3(q[1])]),
}));

/* 7. Electric avenue streetlamps along Lamp Way, Bullion Way & Quay Street */
const lamps = [];
for (let v = 175; v <= 1220; v += 46) {
  for (const s of [-1, 1]) lamps.push({ x: r3(s * 6.5), z: r3(v), ry: s < 0 ? 0 : Math.PI });
}
for (let u = -510; u <= 510; u += 46) {
  if (Math.abs(u) < 20) continue;
  for (const s of [-1, 1]) lamps.push({ x: r3(u), z: r3(700 + s * 6.5), ry: s < 0 ? Math.PI / 2 : -Math.PI / 2 });
}
for (let u = -420; u <= 300; u += 48) {
  lamps.push({ x: r3(u), z: 16, ry: Math.PI });
}

/* 8. Sultan's Mint stations + wharf crane placed inside the real Forbidden City Mint Hall & Assessors' Hall (floor y=+1.2 m!) */
const mintLot = lots.concat(llLots).find(l => l.id === 'gh.fc.mint');
const assLot = lots.concat(llLots).find(l => l.id === 'gh.fc.assessors');
const lotWorld = (L, lx, lz) => {
  const ca = Math.cos(L.ry || 0), sa = Math.sin(L.ry || 0);
  return [r3(L.x + lx * ca + lz * sa), r3(L.z - lx * sa + lz * ca)];
};
const heroStations = [];
if (mintLot) {
  const fy = r3(mintLot.y + 1.2);
  for (const [id, lx, lz, dry] of [
    ['xau_mint_rolling_mill', 3.5, -4.0, 0.0],
    ['xau_mint_blank_cutter', 7.5, -4.0, 0.0],
    ['gihon_qud_coin_press', 5.5, 3.5, 0.0],
    ['xau_mint_annealing_furnace', -7.5, 2.5, -Math.PI * 0.5],
    ['xau_mint_blanching_vats', -10.0, 5.5, 0.0],
  ]) {
    const [wx, wz] = lotWorld(mintLot, lx, lz);
    heroStations.push({ id, x: wx, z: wz, ry: r3((mintLot.ry || 0) + dry), y_ref: fy });
  }
}
if (assLot) {
  const [wx, wz] = lotWorld(assLot, 4.5, -2.0);
  heroStations.push({ id: 'gihon_fifth_bullion_scale', x: wx, z: wz, ry: r3(assLot.ry || 0), y_ref: r3(assLot.y + 1.2) });
}
heroStations.push({ id: 'gihon_opal_barge_wharf_crane', x: 7.0, z: -8.5, ry: Math.PI, y_ref: QUAY_Y });

fs.writeFileSync(path.join(SURVEY_DIR, 'gihon-cut-ground.bin'), cutBin);
fs.writeFileSync(path.join(SURVEY_DIR, 'gihon-cut-ground.json'), JSON.stringify({
  slug: 'gihon',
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
  slug: 'gihon',
  id: 'sgihon00001',
  name: 'Gihon',
  frame: {
    origin_sphere: G.origin_sphere,
    pin_sphere: G.pin_sphere,
    pin_local: G.pin_local,
    rot_rad: G.rot_rad,
    datum_m: DATUM,
    fc_box_uv: [FC_U0, FC_V0, FC_U1, FC_V1],
    fc_y: FC_Y,
    quay_y: QUAY_Y,
    centre: [0, 700],
  },
  counts: {
    lots: lots.length,
    ll_lots: llLots.length,
    garden_lots: gardenLots.length,
    boats: boats.length,
    outer_walls: outerWallTiles,
    fc_walls: fcWallTiles,
    ways: ways.length,
    lamps: lamps.length,
    missing: [...missing],
  },
  lots,
  ll_lots: llLots,
  garden_lots: gardenLots,
  boats,
  ways,
  lamps,
  moats: {
    outer: outerMoatUV.map(p => [r3(p[0]), r3(p[1])]),
    fc: fcMoatUV.map(p => [r3(p[0]), r3(p[1])]),
  },
  hero_stations: heroStations,
};
fs.writeFileSync(path.join(SURVEY_DIR, 'gihon-laid.json'), JSON.stringify(out) + '\n');
console.log('GIHON LAID:', JSON.stringify(out.counts), 'origin_sphere=', G.origin_sphere);
