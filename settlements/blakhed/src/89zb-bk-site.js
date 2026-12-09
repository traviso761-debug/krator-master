/* ================================================================= BLAKHED — SITE RECORDS, FIELDS & FLORA MASK
   [G data] Runs after every kit def is registered (Tungang/Fellgang + FGMOD on core/engine, Xanadu + XMOD and Dalab + DMOD
   in BK_VERN) and before 90-scene.js. Computes BK_PLAN, BK_RINGS, BK_VILLAGES, BK_TOLL, BK_FIELDS, bkBioMask, BK_FIELDS_FN,
   and BK_POP. Zero THREE, zero DOM, zero numeric || defaults. */

const BK = { SEED: 44120, people: 8500 };
terrainH = function (x, z) { return BK_GROUND.h(x, z); };
const bkD = (x, d) => x == null ? d : x;
function bkHash(s) {
  let h = 2166136261;
  for (let i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619) >>> 0;
  return h;
}

function bkDims(key) {
  if (typeof TG !== 'undefined' && TG.fg && TG.fg.BOX[key]) return TG.fg.dims(key);
  if (typeof BK_VERN !== 'undefined' && BK_VERN.VERN && BK_VERN.VERN.defs[key]) {
    const D = BK_VERN.VERN.defs[key];
    return { w: D.w, d: D.d, h: bkD(D.h, 8) };
  }
  return null;
}

let BK_PLAN = null, BK_RINGS = null, BK_ERR = null;
try {
  BK_PLAN = BK_TOWN.make({ dims: bkDims, seed: BK.SEED });
  if (BK_PLAN.err) BK_ERR = BK_PLAN.err;
} catch (e) {
  BK_ERR = String((e && e.stack) || e);
}
try {
  BK_RINGS = BK_RING.make({ dims: bkDims, world: 44160 });
} catch (e) {
  BK_ERR = (BK_ERR ? BK_ERR + '; ' : '') + String((e && e.stack) || e);
}
if (BK_ERR) reportErr('blakhed: the site did not lay: ' + BK_ERR);

const BK_VILLAGES = BK_RINGS ? BK_RINGS.steadings.concat([BK_RINGS.stairhead], BK_RINGS.hamlets) : [];
const BK_TOLL = BK_RINGS ? BK_RINGS.toll : [];

/* Irrigated in-field & hay meadows along the Blak Riba bench (120 x 40 m strips off roads, quarters, blocks & water) */
const BK_FIELDS = [];
function bkInPoly(P, x, z) {
  let c = false;
  for (let i = 0, j = P.length - 1; i < P.length; j = i++) {
    const a = P[i], b = P[j];
    if ((a[1] > z) !== (b[1] > z) && x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0]) c = !c;
  }
  return c;
}
{
  const T = BK_TOWN, F = T.frame, G = BK_GROUND, quarters = T.QUARTERS, B = T.BLOCKS;
  const zoneU = [-515, 495], zoneV = [-340, 490];
  for (let i = -28; i < 28; i++) {
    for (let j = -24; j < 40; j++) {
      const u = i * 124 + 62, v = j * 44 + 22;
      if (u > zoneU[0] - 40 && u < zoneU[1] + 40 && v > zoneV[0] - 30 && v < zoneV[1] + 30) continue;
      const [x, z] = F.W(u, v);
      if (Math.hypot(x, z) > 3200 || Math.abs(x) > 2900 || Math.abs(z) > 2900) continue;
      const n = G.river.near(x, z);
      if (n && n.d < n.w / 2 + 70) continue;
      if (!n || n.d > 900) continue;
      if (quarters.some(q => bkInPoly(q.poly, x, z)) || B.some(b => bkInPoly(b.poly, x, z))) continue;
      if (T.WAYS.some(w => T.lineD(x, z, w.pts) < bkD(T.WIDTH[w.cls], 5) / 2 + 26)) continue;
      if (G.pondAt(x, z, 30) || G.leatD(x, z) < 26) continue;
      const e = 8, gx = (G.h(x + e, z) - G.h(x - e, z)) / (2 * e), gz = (G.h(x, z + e) - G.h(x, z - e)) / (2 * e);
      if (gx * gx + gz * gz > 0.01) continue;
      const hh = bkHash('field:' + i + ':' + j) % 100;
      BK_FIELDS.push({
        id: 'bk.field.' + i + '.' + j,
        u: u,
        v: v,
        c: [x, z],
        poly: [F.W(u - 60, v - 20), F.W(u + 60, v - 20), F.W(u + 60, v + 20), F.W(u - 60, v + 20)],
        kind: hh < 38 ? 'crop' : hh < 58 ? 'tilled' : hh < 78 ? 'fallow' : 'meadow',
        crop: ['frostoat', 'redstem buckwheat', 'snow potato', 'helix bean', 'terrace lentil'][hh % 5]
      });
    }
  }
}

/* Spatial index & Rift Rim flora mask */
const bkSpace = (function () {
  const S = KCITY.lib.KSPACE.create({ cell: 40 });
  if (BK_PLAN) {
    for (const r of BK_PLAN.records) S.insert(r, r.x, r.z, Math.hypot(r.w, r.d) / 2 + 3);
  }
  for (const V of BK_VILLAGES) {
    for (const r of (V.records || [])) S.insert(r, r.x, r.z, Math.hypot(bkD(r.w, 10), bkD(r.d, 10)) / 2 + 3);
  }
  for (const t of BK_TOLL) S.insert(t, t.x, t.z, 28);
  for (const f of BK_FIELDS) S.insert(f, f.c[0], f.c[1], 66);
  return S;
})();

function bkFieldAt(x, z) {
  for (const f of bkSpace.query(x, z, 1)) {
    if (f.poly && bkInPoly(f.poly, x, z)) return f;
  }
  return null;
}

function bkBioMask(x, z) {
  const G = BK_GROUND, n = G.river.near(x, z);
  if (n && n.d < n.w / 2 + 4) return 0;
  if (G.pondAt(x, z, 4) || G.leatD(x, z) < 3) return 0;
  const T = BK_TOWN;
  for (const w of T.WAYS) {
    if (T.lineD(x, z, w.pts) < bkD(T.WIDTH[w.cls], 5) / 2 + 2) return 0;
  }
  if (BK_RINGS && BK_RINGS.stair && T.lineD(x, z, BK_RINGS.stair.pts) < 3) return 0;
  for (const r of bkSpace.query(x, z, 1)) {
    if (r.poly) {
      if (bkInPoly(r.poly, x, z)) return 0;
      continue;
    }
    if (Math.hypot(x - r.x, z - r.z) < (r.w ? Math.hypot(r.w, r.d) / 2 + 2 : 26)) return 0;
  }
  if (T.QUARTERS.some(q => bkInPoly(q.poly, x, z))) return 0;
  if (Math.abs(x) < 1200 && Math.abs(z) < 1200 && T.BLOCKS.some(b => bkInPoly(b.poly, x, z))) return 0;
  return 1;
}

const bkCold = (x, z) => {
  const n = BK_GROUND.river.near(x, z), sh = n ? Math.max(0, 1 - n.d / 260) * 0.08 : 0;
  return Math.max(0, Math.min(1, 0.46 - sh + (terrainH(x, z) - 3653) * 0.00022));
};
const bkLip = BK_GROUND.river.along(BK_GROUND.river.sLip, 0);
const BK_FIELDS_FN = {
  wet: (x, z) => { const n = BK_GROUND.river.near(x, z); return Math.min(1, 0.54 + (n ? Math.max(0, 1 - n.d / 380) * 0.38 : 0)); },
  flow: (x, z) => { const n = BK_GROUND.river.near(x, z); return n ? Math.max(0, 1 - n.d / 140) : 0; },
  slope: (x, z) => { const e = 6, gx = (terrainH(x + e, z) - terrainH(x - e, z)) / (2 * e), gz = (terrainH(x, z + e) - terrainH(x, z - e)) / (2 * e); return Math.min(1, Math.hypot(gx, gz)); },
  rock: (x, z) => { const e = 6, gx = (terrainH(x + e, z) - terrainH(x - e, z)) / (2 * e), gz = (terrainH(x, z + e) - terrainH(x, z - e)) / (2 * e), s = Math.hypot(gx, gz); return Math.max(0, Math.min(1, (s - 0.25) * 2.5)); },
  cold: bkCold,
  barren: () => 0,
  fog: (x, z) => {
    const n = BK_GROUND.river.near(x, z), rMist = n ? Math.max(0, 1 - n.d / 550) * 0.22 : 0;
    const lipMist = Math.max(0, 1 - Math.hypot(x - bkLip.x, z - bkLip.z) / 4200) * 0.32;
    return Math.max(0.36, Math.min(0.75, 0.36 + rMist + lipMist));
  },
  snow: () => 0,
  farm: (x, z) => bkFieldAt(x, z) ? 1 : 0
};

const BK_POP = (function () {
  const P = { town: 0, stairhead: 0, steadings: 0, hamlets: 0, dalab: 0, tears: 0, toll: 0, travellers: 0 };
  if (BK_PLAN) {
    P.town = BK_PLAN.people.town;
    P.dalab = BK_PLAN.people.dalab;
    P.tears = BK_PLAN.people.tears;
    P.travellers = BK_PLAN.people.travellers;
  }
  for (const V of BK_VILLAGES) {
    const n = V.census && V.census.pop != null ? V.census.pop : 0;
    if (V.kind === 'steading') P.steadings += n;
    else if (V.kind === 'stairhead') P.stairhead += n;
    else P.hamlets += n;
  }
  for (const t of BK_TOLL) P.toll += bkD(t.people, 0);
  P.core = P.town + P.stairhead + P.steadings;
  P.five = P.core;
  return P;
})();

window._blakhedPlan = {
  err: BK_ERR,
  records: BK_PLAN ? BK_PLAN.records.length : 0,
  pieces: BK_PLAN ? BK_PLAN.pieces.length : 0,
  refused: BK_PLAN ? BK_PLAN.refused : [],
  camps: BK_PLAN && BK_PLAN.camps ? BK_PLAN.camps.length : 0,
  byQuarter: BK_PLAN ? BK_PLAN.records.reduce((a, r) => { a[r.quarter] = bkD(a[r.quarter], 0) + 1; return a; }, {}) : {},
  villages: BK_VILLAGES.map(V => ({
    id: V.id,
    kind: V.kind,
    focus: V.focus,
    records: (V.records || []).length,
    pop: V.census && V.census.pop != null ? V.census.pop : 0,
    error: V.error || null,
    drawn: !!V.drawn
  })),
  toll: BK_TOLL.length,
  fields: BK_FIELDS.length,
  people: BK_POP,
  ponds: BK_GROUND.ponds.length,
  pin: { model: +BK_GROUND.model(0, 0).toFixed(1), drawn: +terrainH(0, 0).toFixed(1), cell: BK_MODEL.cell },
  river: { pts: BK_GROUND.river.pts.length, sPin: Math.round(BK_GROUND.river.sPin), sLip: Math.round(BK_GROUND.river.sLip), moved: BK_GROUND.river.moved }
};
