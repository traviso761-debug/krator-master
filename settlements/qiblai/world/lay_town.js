#!/usr/bin/env node
/* node settlements/qiblai/world/lay_town.js
   [G data] FULL CANONICAL QIBLAI ON THE DRAWN OPEN-WORLD GROUND (skm4jjo2vl, pop. ~8,500+, 1,608 m nested mandala).
   Runs core/city's real KCITY.squares generator + 89zq-qc-site.js block uses/pools + 89zr-qc-oil-site.js oilfield
   and Yuni's Mission directly onto godot/data/lower-lake-survey/qiblai-city-ground.{bin,json}.
   Outputs:
     godot/data/lower-lake-survey/qiblai-laid.json
     godot/data/lower-lake-survey/qiblai-cut-ground.{bin,json}
*/
'use strict';

const fs = require('fs');
const path = require('path');
const vm = require('vm');

const ROOT = path.resolve(__dirname, '..', '..', '..');
const SURVEY_DIR = path.join(ROOT, 'godot', 'data', 'lower-lake-survey');
const LAKE_KITS = path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits');
const LL_KITS = path.join(SURVEY_DIR, 'kits');
const FULL_KITS = path.join(ROOT, 'godot', 'data', 'kits');
const LL_KEYS = new Set([
  'qb_monastery', 'qb_monastery_half',
  'qb_gate_market_half',
  'qb_hall_decree', 'qb_guild_gold',
  'qb_court_house', 'qb_caravanserai', 'qb_hostel',
]);

/* Load core modules (same order as core/city/test-squares.js) */
global.window = global;
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
['core/rand/08-core-rand.js', 'core/space/20-core-space.js', 'core/tags/50-core-tags.js', 'core/tags/52-core-tags-vocab.js'].forEach(load);
fs.readdirSync(path.join(ROOT, 'core', 'city'))
  .filter(f => /^\d\d-city-.*\.js$/.test(f) && !/host/.test(f))
  .sort()
  .forEach(f => load('core/city/' + f));
KCITY.lib = { SL, plan: () => PLAN, tune: () => TUNE, KSPACE, Raster, OCC, obb, obbCorners, segDist, polySegDist, resample, clamp, inPoly, cg: () => CG };

/* Load authoritative kit prototype metadata */
function loadPack(dir, kid) {
  const p = path.join(dir, kid + '.glb.json');
  if (!fs.existsSync(p)) return {};
  return JSON.parse(fs.readFileSync(p, 'utf8')).prototypes || {};
}
const PACKS = {
  qiblai: loadPack(LAKE_KITS, 'qiblai'),
  xanadu: loadPack(LAKE_KITS, 'xanadu'),
  'xanadu-garden': loadPack(LAKE_KITS, 'xanadu-garden'),
  locus: loadPack(FULL_KITS, 'locus'),
  yuni: loadPack(FULL_KITS, 'yuni'),
  'highlands-rustic': loadPack(FULL_KITS, 'highlands-rustic'),
};
const LL_PACKS = {
  qiblai: loadPack(LL_KITS, 'qiblai'),
  'xanadu-temples': loadPack(LL_KITS, 'xanadu-temples'),
};
function findLLProto(kit, key, v) {
  const P = LL_PACKS[kit] || {};
  const want = key + '#' + (v | 0);
  if (P[want]) return { kit, key, v: v | 0, p: P[want] };
  if (P[key + '#0']) return { kit, key, v: 0, p: P[key + '#0'] };
  const alt = Object.keys(P).find(k => k.startsWith(key + '#'));
  if (alt) return { kit, key, v: +alt.split('#')[1] || 0, p: P[alt] };
  return findProto(kit, key, v);
}

function findProto(kit, key, v) {
  const P = PACKS[kit] || {};
  const want = key + '#' + (v | 0);
  if (P[want]) return { kit, key, v: v | 0, p: P[want] };
  if (P[key + '#0']) return { kit, key, v: 0, p: P[key + '#0'] };
  const alt = Object.keys(P).find(k => k.startsWith(key + '#'));
  if (alt) return { kit, key, v: +alt.split('#')[1] || 0, p: P[alt] };
  return null;
}

function variantList(kit, key) {
  const P = PACKS[kit] || {};
  return Object.keys(P)
    .filter(k => k.startsWith(key + '#'))
    .map(k => +k.split('#')[1] || 0)
    .sort((a, b) => a - b);
}

const qcHash = s => {
  let h = 2166136261;
  for (let i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619) >>> 0;
  return h >>> 0;
};

function dimsOf(key, v) {
  const kit = key.startsWith('xa_') ? 'xanadu' : 'qiblai';
  const hit = findProto(kit, key, v) || findProto(kit === 'xanadu' ? 'xanadu-garden' : 'xanadu', key, v);
  if (!hit) return null;
  const p = hit.p;
  return { key, v: hit.v, w: p.w || 10, d: p.d || 10, h: p.h || 8 };
}

/* Load surveyed full-footprint ground */
const G = JSON.parse(fs.readFileSync(path.join(SURVEY_DIR, 'qiblai-city-ground.json'), 'utf8'));
const GB = fs.readFileSync(path.join(SURVEY_DIR, 'qiblai-city-ground.bin'));
const DATUM = G.datum_m; // -780.48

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

const r3 = v => Math.round(v * 1000) / 1000;
const smooth = (a, b, x) => {
  const t = Math.max(0, Math.min(1, (x - a) / (b - a)));
  return t * t * (3 - 2 * t);
};

/* Shift Qiblai centre +100 m south inside the sampled grid so even the far NW corner (-804, -804)
   stays wholly south of Nahr ash-Shalālāt (xd.river.16) and east wall stays wholly west of Lake Qiblai. */
const Z_SHIFT = 100.0;
const ORIGIN_SPHERE = [+(G.origin_sphere[0]).toFixed(1), +(G.origin_sphere[1] + Z_SHIFT).toFixed(1)];
const PIN_LOCAL = [+(G.pin_local[0]).toFixed(1), +(G.pin_local[1] - Z_SHIFT).toFixed(1)];
const TRAIL1_END_LOCAL = [+(G.trail1_end_local[0]).toFixed(1), +(G.trail1_end_local[1] - Z_SHIFT).toFixed(1)];
const RIV16_LOCAL = (G.river16_local || []).map(p => [p[0], +(p[1] - Z_SHIFT).toFixed(1)]);

function Hloc(x, z) { return Hraw(x, z + Z_SHIFT); }

/* Canonical outer terrace datum: sits naturally on the drawn south-bank bench (median ~ +20 m above -780.48)
   with 6 concentric stepped terraces rising cleanly +2.0..+18.0 m to the Rainbow Temple Mountain. */
const OUTER_BASE = 24.0;
const QC_S = KCITY.squares.plan({
  id: 'qiblai',
  centre: [0, 0],
  base: OUTER_BASE,
  terrace: { rise: 2.0 },
});
const QC_B = {
  x0: Math.min(...QC_S.zone.map(p => p[0])),
  x1: Math.max(...QC_S.zone.map(p => p[0])),
  z0: Math.min(...QC_S.zone.map(p => p[1])),
  z1: Math.max(...QC_S.zone.map(p => p[1])),
};
const qcGround = KCITY.squares.ground(QC_S, (x, z) => OUTER_BASE);

/* Block uses from settlements/qiblai/targets/city/89zq-qc-site.js */
const QC_GARDEN = { 7: [2, 3, 4, 5, 6, 7], 6: [2, 3, 4, 5, 6], 5: [3] };
const QC_COURT = { 7: [1], 6: [1], 5: [1, 2, 4, 5], 4: [1, 2, 3, 4] };
const qcCentre = b => [(b.box[0] + b.box[2]) / 2, (b.box[1] + b.box[3]) / 2];
const qcRT = b => [Math.max(Math.abs(b.a), Math.abs(b.b)), Math.min(Math.abs(b.a), Math.abs(b.b))];
for (const b of QC_S.blocks) {
  if (b.kind !== 'lay' || b.use !== 'quarter' || b.half) continue;
  const [r, t] = qcRT(b);
  if ((QC_GARDEN[r] || []).includes(t)) b.use = 'garden';
  else if ((QC_COURT[r] || []).includes(t)) b.courtyard = true;
}
const QC_MED = { '1,-1': [0, 0], '1,1': [1, -Math.PI / 2], '-1,1': [2, Math.PI], '-1,-1': [3, Math.PI / 2] };
const QC_RMAX = QC_S.rings[QC_S.rings.length - 1].to;
for (const b of QC_S.blocks) {
  if (b.kind === 'lay' && !b.half && Math.abs(b.a) === QC_RMAX && Math.abs(b.b) === QC_RMAX) {
    b.use = 'meditation';
    b.med = QC_MED[Math.sign(b.a) + ',' + Math.sign(b.b)];
  }
}

/* Frontage-courts pools from 89zq-qc-site.js (100% present in xanadu-lake/kits) */
const QC_POOLS = {
  clergy: [['qb_college', 2], ['qb_granary', 1], ['qb_shrine', 1], ['qb_mod_middle', 2], ['qb_mod_rich', 1]],
  kora: [['qb_hostel', 3], ['qb_shop_row', 3], ['qb_guild_gold', 1], ['qb_guild_mason', 1], ['qb_guild_spice', 1], ['qb_guild_lodge', 1], ['qb_wheel_house', 1], ['qb_bath', 1]],
  rich: [['qb_mod_rich', 2], ['qb_row_rich', 2], ['qb_court_house', 1], ['xa_rich_a', 2], ['xa_rich_c', 2]],
  middle: [['qb_mod_middle', 3], ['qb_row_mid', 2], ['qb_corner_house', 1], ['xa_mid_a', 2], ['xa_mid_b', 1], ['xa_mid_c', 2], ['qb_bakery', 1], ['qb_butcher', 1], ['qb_weaver', 1], ['qb_brewhouse', 1], ['qb_shop_row', 1]],
  poor: [['qb_mod_poor', 4], ['qb_row_poor', 2], ['xa_poor_a', 2], ['xa_poor_b', 1], ['xa_poor_c', 2], ['qb_workshop', 1], ['qb_tannery', 1]],
};
const QC_SMALL = {
  clergy: [['qb_shrine', 1]],
  kora: [['qb_shrine', 1]],
  rich: [['qb_row_mid', 1]],
  middle: [['qb_row_poor', 1], ['qb_shrine', 1]],
  poor: [['qb_row_poor', 1], ['qb_shrine', 1]],
};
const QC_GAPS = { clergy: [8, 16], kora: [3, 7], rich: [10, 18], middle: [7, 13], poor: [6, 12] };
const QC_TUNE = {
  cell: 2.5, rasterHalf: 1000, maxSlope: 0.35, exact: true,
  width: { avenue: 12, main: 8, side: 5.5, alley: 3, highway: 10, lane: 4.5 },
  lot: { side: 1.6, setback: 1.4, rear: 3, inset: 1.0, step: 3 },
  classes: { middle: [['qb_row_mid', 0]], poor: [['qb_row_poor', 0]] },
  fallback: { middle: 'poor', poor: null },
};

const steps = KCITY.squares.steps(QC_S).concat([{
  name: 'the blocks: frontage and courts',
  run() {
    const P = KCITY.lib.plan();
    P.courts = KCITY.squares.infill(QC_S, { step: 6, pools: QC_POOLS, small: QC_SMALL, gaps: QC_GAPS });
  },
}]);
const C = KCITY.create({
  name: 'qiblai',
  tune: QC_TUNE,
  seed: 33950,
  rand: 'krand',
  index: { order: 'insertion' },
  ground: { h: qcGround },
  kit: { dims: dimsOf },
  steps,
});
const QC_PLAN = C.run();

/* Collect canonical lots */
const lots = [];
const llLots = []; // lower-lake-survey/kits hollow override lots (equalized monasteries, exploded Temple Mountain, etc.)
const extraLots = []; // locus / yuni / highlands-rustic fallback-pack lots
function pushLakeLot(kit, key, x, z, ry, y, extra) {
  const useLL = kit === 'qiblai' && LL_KEYS.has(key);
  const hit = useLL ? findLLProto(kit, key, extra && extra.v != null ? extra.v : 0)
                    : findProto(kit, key, extra && extra.v != null ? extra.v : 0);
  if (!hit) {
    console.warn('MISSING lake proto:', kit, key);
    return null;
  }
  const rec = Object.assign({
    id: (extra && extra.id) || ('qb.lot.' + (lots.length + llLots.length)),
    kit: hit.kit,
    key: hit.key,
    v: hit.v,
    x: r3(x),
    y: r3(y),
    z: r3(z),
    ry: r3(ry),
    w: r3(hit.p.w || 10),
    d: r3(hit.p.d || 10),
    h: r3(hit.p.h || 8),
  }, extra || {});
  rec.kit = hit.kit;
  rec.v = hit.v;
  if (useLL) llLots.push(rec);
  else lots.push(rec);
  return rec;
}
function pushExtraLot(kit, key, x, z, ry, y, extra) {
  const hit = findProto(kit, key, extra && extra.v != null ? extra.v : 0);
  if (!hit) {
    console.warn('MISSING extra proto:', kit, key);
    return null;
  }
  const rec = Object.assign({
    id: (extra && extra.id) || ('qb.oil.' + extraLots.length),
    kit: hit.kit,
    key: hit.key,
    v: hit.v,
    x: r3(x),
    y: r3(y),
    z: r3(z),
    ry: r3(ry),
    w: r3(hit.p.w || 10),
    d: r3(hit.p.d || 10),
    h: r3(hit.p.h || 8),
  }, extra || {});
  extraLots.push(rec);
  return rec;
}

/* 1. Clear courtyard gardens & Ring-1 grand chapel blocks, then push infill lots */
const qcBlock = {};
for (const b of QC_S.blocks) qcBlock[b.id] = b;

const CHAPEL_PLAN = [
  { block: 'qiblai:blk:8:5', spoke: 0, key: 'crimson',   ry: 0 },
  { block: 'qiblai:blk:9:6', spoke: 1, key: 'saffron',   ry: -Math.PI / 2 },
  { block: 'qiblai:blk:9:8', spoke: 2, key: 'gold',      ry: -Math.PI / 2 },
  { block: 'qiblai:blk:8:9', spoke: 3, key: 'green',     ry: Math.PI },
  { block: 'qiblai:blk:6:9', spoke: 4, key: 'turquoise', ry: Math.PI },
  { block: 'qiblai:blk:5:8', spoke: 5, key: 'blue',      ry: Math.PI / 2 },
  { block: 'qiblai:blk:5:6', spoke: 6, key: 'violet',    ry: Math.PI / 2 },
  { block: 'qiblai:blk:6:5', spoke: 7, key: 'white',     ry: 0 },
];
const CHAPEL_BLOCKS = new Set(CHAPEL_PLAN.map(c => c.block));

const qcFoot = L => {
  const q = Math.abs(Math.sin(L.ry)) > 0.7;
  const hx = (q ? L.d : L.w) / 2, hz = (q ? L.w : L.d) / 2;
  return [L.x - hx, L.z - hz, L.x + hx, L.z + hz];
};
const qcHit = (A, B, m) => A[0] < B[2] + m && A[2] > B[0] - m && A[1] < B[3] + m && A[3] > B[1] - m;
const QC_COURT_S = { 4: 24, 5: 27, 6: 28, 7: 28 };
const inCourt = {}, byBlock = {};
for (const L of (QC_PLAN.courts ? QC_PLAN.courts.lots : [])) {
  (byBlock[L.court] = byBlock[L.court] || []).push(L);
}
for (const b of QC_S.blocks) {
  if (!b.courtyard) continue;
  const c = qcCentre(b), s = QC_COURT_S[qcRT(b)[0]] || 22;
  b.court = [c[0] - s, c[1] - s, c[0] + s, c[1] + s];
  for (const L of (byBlock[b.id] || [])) {
    if (qcHit(qcFoot(L), b.court, 2)) inCourt[L.id] = true;
  }
}
for (const L of (QC_PLAN.courts ? QC_PLAN.courts.lots : [])) {
  if (inCourt[L.id] || CHAPEL_BLOCKS.has(L.court)) continue;
  const kit = L.key.startsWith('xa_') ? 'xanadu' : 'qiblai';
  const useLL = kit === 'qiblai' && LL_KEYS.has(L.key);
  const srcP = useLL ? (LL_PACKS[kit] || {}) : (PACKS[kit] || {});
  const vs = Object.keys(srcP)
    .filter(k => k.startsWith(L.key + '#'))
    .map(k => +k.split('#')[1] || 0)
    .sort((a, b) => a - b);
  if (!vs.length) continue;
  const v = vs[qcHash(String(L.id) + L.key) % vs.length];
  pushLakeLot(kit, L.key, L.x, L.z, L.ry, L.y, { id: 'lot:' + L.id, v, kind: 'lot', cls: L.cls });
}

/* 2. Central Temple Mountain exploded onto 306x306 m plaza, 8 equalized Monasteries (v=spoke), 8 Ring-1 Grand Chapels, 4 Gate Markets */
const QC_LM = QC_S.landmark;
const templeMountainPlaza = { x: r3(QC_LM.x), z: r3(QC_LM.z), w: 306, d: 306, h: 0.2, y: r3(QC_LM.level - 0.08) };
const tmY = QC_LM.level + 0.2;
pushLakeLot('qiblai', 'qb_temple', QC_LM.x, QC_LM.z, 0, tmY, { id: 'tm:temple', kind: 'landmark', v: 0, base: QC_LM.level - 1.5 });
pushLakeLot('qiblai', 'qb_hall_decree', QC_LM.x - 100, QC_LM.z - 100, 0, tmY, { id: 'tm:hall_decree', kind: 'landmark', v: 0, base: QC_LM.level - 1.5 });
pushLakeLot('qiblai', 'qb_great_wheel', QC_LM.x + 100, QC_LM.z - 100, 0, tmY, { id: 'tm:great_wheel', kind: 'landmark', v: 0, base: QC_LM.level - 1.5 });
pushLakeLot('qiblai', 'qb_treasury', QC_LM.x - 100, QC_LM.z + 100, Math.PI, tmY, { id: 'tm:treasury', kind: 'landmark', v: 0, base: QC_LM.level - 1.5 });
pushLakeLot('qiblai', 'qb_chorten', QC_LM.x + 100, QC_LM.z + 100, 0, tmY, { id: 'tm:chorten_se', kind: 'chorten', v: 2, base: QC_LM.level - 1.5 });
for (const sx of [-1, 1]) {
  for (const sz of [-1, 1]) {
    pushLakeLot('qiblai', 'qb_chorten', QC_LM.x + sx * 142, QC_LM.z + sz * 142, 0, tmY, { id: `tm:chorten_${sx}_${sz}`, kind: 'chorten', v: 1, base: QC_LM.level - 1.5 });
  }
}

const QC_FACE = { w: Math.PI / 2, e: -Math.PI / 2, n: 0, s: Math.PI };
for (const M of QC_S.monasteries) {
  const bl = M.blocks.map(id => qcBlock[id]).filter(Boolean);
  if (bl.length === 1 && !bl[0].half) {
    const b = bl[0], c = qcCentre(b);
    pushLakeLot('qiblai', 'qb_monastery', c[0], c[1], c[1] < 0 ? 0 : Math.PI, b.level, { id: M.id, kind: 'monastery', spoke: M.spoke, v: M.spoke });
  } else {
    for (const b of bl) {
      const c = qcCentre(b);
      pushLakeLot('qiblai', 'qb_monastery_half', c[0], c[1], QC_FACE[b.half] || 0, b.level, { id: M.id + ':' + b.half, kind: 'monastery', spoke: M.spoke, v: M.spoke });
    }
  }
}
/* Monastery gross floor-area parity check (89q3 hr=[3.4,3.0]: whole 2-storey block vs 2x split half blocks) */
const wholeGross = 2 * (52 * 7 + 2 * 38 * 7 + 2 * 21 * 7) + 3 * (24 * 17) + (10 * 8); // 4 sides x 2 storeys + 3-storey dukhang + gate tower
const splitHalfGross = 2 * (56 * 6 + 2 * 26 * 6) + 2 * (22 * 12) + (8 * 7);          // back + 2 sides x 2 storeys + 2-storey dukhang + gate tower
const splitPairGross = 2 * splitHalfGross;
const monasteryAreas = {
  whole_gross_m2: wholeGross,
  split_half_gross_m2: splitHalfGross,
  split_pair_gross_m2: splitPairGross,
  ratio: r3(Math.max(wholeGross, splitPairGross) / Math.min(wholeGross, splitPairGross)),
};
if (monasteryAreas.ratio > 1.05) {
  throw new Error('Monastery area ratio exceeded 1.05: ' + JSON.stringify(monasteryAreas));
}

/* 8 Ring-1 Procedural Grand Chapels (G3/G4), verified inside block bounds */
const chapelsDoc = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'qiblai', 'chapels', 'chapels.json'), 'utf8'));
const grandChapels = [];
for (const cp of CHAPEL_PLAN) {
  const b = qcBlock[cp.block];
  const rec = (chapelsDoc.chapels || []).find(c => c.chapel && c.chapel.key === 'xa_temple_grand' && c.chapel.v === cp.spoke);
  if (!b || !rec) throw new Error('Missing block or chapel record for ' + JSON.stringify(cp));
  const c = qcCentre(b);
  const bw = b.box[2] - b.box[0], bd = b.box[3] - b.box[1];
  const lw = rec.chapel.lot.w, ld = rec.chapel.lot.d;
  const q = Math.abs(Math.sin(cp.ry)) > 0.7;
  const fx = q ? ld : lw, fz = q ? lw : ld;
  if (fx > bw - 4 || fz > bd - 4) {
    throw new Error(`Grand chapel ${rec.key} (${fx}x${fz}) exceeds block ${cp.block} (${bw}x${bd})`);
  }
  grandChapels.push({
    id: `qb:chapel:${cp.spoke}:${rec.key}`,
    spoke: cp.spoke,
    key: rec.key,
    name: rec.name,
    block_id: cp.block,
    x: r3(c[0]),
    y: r3(b.level - 0.08),
    z: r3(c[1]),
    ry: r3(cp.ry),
    w: lw,
    d: ld,
    h: r3(rec.chapel.top),
    floor_y: r3(rec.chapel.door[1]),
  });
}

for (const K of QC_S.markets) {
  for (const id of K.blocks) {
    const b = qcBlock[id];
    if (!b) continue;
    const c = qcCentre(b);
    pushLakeLot('qiblai', b.half ? 'qb_gate_market_half' : 'qb_gate_market', c[0], c[1], QC_FACE[b.half] || 0, b.level, { id: K.id + ':' + id, kind: 'market' });
  }
}

/* 3. Gardens (84 whole blocks + 72 enclosed courtyards) & 4 Corner Meditation Gardens */
const qcToCentre = b => Math.abs(b.a) > Math.abs(b.b) ? (b.a < 0 ? Math.PI / 2 : -Math.PI / 2) : (b.b < 0 ? 0 : Math.PI);
for (const b of QC_S.blocks) {
  if (b.use === 'garden') {
    const c = qcCentre(b);
    pushLakeLot('xanadu', 'xa_garden', c[0], c[1], qcToCentre(b), b.level, { id: 'garden:' + b.id, v: qcRT(b)[0] % 3, kind: 'garden' });
  } else if (b.use === 'meditation') {
    const c = qcCentre(b);
    pushLakeLot('qiblai', 'qb_meditation_garden', c[0], c[1], b.med[1], b.level, { id: 'meditation:' + b.id, kind: 'meditation' });
  }
  if (b.court) {
    const c = qcCentre(b);
    pushLakeLot('xanadu', 'xa_garden', c[0], c[1], qcToCentre(b), b.level, { id: 'court:' + b.id, v: qcRT(b)[0] % 3, kind: 'garden' });
  }
}

/* 4. CONTINUOUS NESTED WALLS across ALL 6 rings (qb_wall baked w = 30.0 m tiled at pitch <= 28.5 m => ZERO gaps!) */
const WALL_TILE_W = 30.0;
const WALL_PITCH = 28.5;
const retainingWalls = [];
let wallPieces = 0;
for (const W of QC_S.walls) {
  const outer = W.kind === 'outer';
  const yWall = W.yIn;
  for (const s of W.segs) {
    const dx = s.bx - s.ax, dz = s.bz - s.az;
    const L = Math.hypot(dx, dz);
    if (L < 2) continue;
    const mx0 = (s.ax + s.bx) / 2, mz0 = (s.az + s.bz) / 2;
    let nx = dz / L, nz = -dx / L;
    if (nx * (mx0 - QC_LM.x) + nz * (mz0 - QC_LM.z) < 0) { nx = -nx; nz = -nz; }
    const ry = Math.atan2(nx, nz);
    const nTiles = Math.max(1, Math.ceil(L / WALL_PITCH));
    for (let ti = 0; ti < nTiles; ti++) {
      const f = (ti + 0.5) / nTiles;
      const px = s.ax + dx * f, pz = s.az + dz * f;
      pushLakeLot('qiblai', 'qb_wall', px, pz, ry, yWall, {
        id: W.id + ':seg:' + wallPieces,
        kind: 'wall',
        base: Math.min(W.yOut, yWall) - 1.5,
      });
      wallPieces++;
    }
    retainingWalls.push({ ax: r3(s.ax), az: r3(s.az), bx: r3(s.bx), bz: r3(s.bz), y0: r3(W.yOut), y1: r3(yWall), w: outer ? 8.0 : 5.0 });
  }
  for (const g of W.gates) {
    pushLakeLot('qiblai', 'qb_wall_gate', g.x, g.z, g.ry, g.yIn, {
      id: g.id,
      kind: 'gate',
      gate: true,
      base: Math.min(g.yOut, g.yIn) - 1.5,
    });
    if (g.yIn - g.yOut > 0.8) {
      const outD = outer ? 9.5 : 8.5;
      const sx = g.x + Math.sin(g.ry) * outD;
      const sz = g.z + Math.cos(g.ry) * outD;
      pushLakeLot('qiblai', 'qb_terrace_stair', sx, sz, g.ry, g.yOut, {
        id: g.id + ':stair',
        kind: 'stair',
        walk_through: true,
        base: g.yOut - 1.0,
      });
    }
  }
  for (const t of W.towers) {
    if (t.kind === 'gate') continue;
    pushLakeLot('qiblai', 'qb_wall_corner', t.x, t.z, 0, W.yIn, {
      id: t.id,
      kind: 'tower',
      base: Math.min(W.yOut, W.yIn) - 1.5,
    });
  }
}

/* 5. Continuous Kora prayer-wheel arcades (qb_kora_arcade baked w = 24.4 m) & crossings chortens */
const QC_KORA = QC_S.ways.find(w => w.kind === 'kora');
if (QC_KORA) {
  const P = QC_KORA.pts, n = P.length, y = QC_KORA.level;
  for (let i = 0; i < n; i++) {
    const a = P[i], b = P[(i + 1) % n];
    const dx = b[0] - a[0], dz = b[1] - a[1], L = Math.hypot(dx, dz);
    const ux = dx / L, uz = dz / L;
    let ix = -uz, iz = ux;
    if (ix * (QC_LM.x - (a[0] + b[0]) / 2) + iz * (QC_LM.z - (a[1] + b[1]) / 2) < 0) { ix = -ix; iz = -iz; }
    const off = QC_KORA.w / 2 - 1.75;
    const ry = Math.atan2(-ix, -iz);
    const seg = 24.4;
    for (let s = 16; s + seg <= L - 16; s += seg + 0.8) {
      const m = s + seg / 2;
      if (Math.abs(m - L / 2) < seg / 2 + 16) continue;
      pushLakeLot('qiblai', 'qb_kora_arcade', a[0] + ux * m + ix * off, a[1] + uz * m + iz * off, ry, y, {
        id: 'kora:' + i + ':' + Math.round(m),
        kind: 'arcade',
      });
    }
  }
}
for (const c of QC_S.crossings) {
  if (!c.chorten) continue;
  const rObj = QC_S.rings[c.ring];
  pushLakeLot('qiblai', 'qb_chorten', c.x, c.z, 0, rObj ? rObj.level : OUTER_BASE, { id: c.id, kind: 'chorten' });
}

/* 6. Outside the walls: Caravanserai, Two Horns Muster Court (highlands-rustic), East Ghat Way & Ghats */
const ways = [];
for (const w of QC_S.ways) {
  ways.push({ id: w.id, cls: w.cls, w: w.w, kind: w.kind, closed: !!w.closed, pts: w.closed ? w.pts.concat([w.pts[0]]) : w.pts });
}

const csPos = [-60, QC_B.z1 + 115];
const csBase = Hloc(csPos[0], csPos[1]);
const boursePos = [48, QC_B.z1 + 115];
const bourseBase = Hloc(boursePos[0], boursePos[1]);

const ghatPos = [QC_B.x1 + 220, 0];
const ghatBase = Hloc(ghatPos[0], ghatPos[1]);
for (let gx = QC_B.x1 + 52, k = 0; gx < ghatPos[0] - 42; gx += 62, k++) {
  const s = k % 2 ? 1 : -1;
  pushLakeLot('qiblai', k % 3 === 2 ? 'qb_shrine' : 'qb_chorten', gx, s * 16, s > 0 ? Math.PI : 0, Hloc(gx, s * 16), { id: 'ghatway:' + k, kind: 'ghatway' });
}
pushLakeLot('qiblai', 'qb_ghats', ghatPos[0], ghatPos[1], Math.PI / 2, ghatBase, { id: 'ghats', kind: 'ghats' });
pushLakeLot('qiblai', 'qb_caravanserai', csPos[0], csPos[1], Math.PI / 2, csBase, { id: 'caravanserai', kind: 'caravanserai' });
pushExtraLot('xanadu', 'xa_muster', boursePos[0], boursePos[1], -Math.PI / 2, bourseBase, { id: 'qb.venue.mercenary_bourse', kind: 'venue' });

/* 7. Geomancers' Oilfield & Yuni's Mission (89zr-qc-oil-site.js), sited on the level west bench outside the West Gate
   (x in [-1190, -840], z in [-380, +380], natural h ~ +10..+32 m — level with the outer mandala, zero cliff!). */
const OIL_O = [-1020, 40];
const oilY = Math.max(18.0, Hloc(OIL_O[0], OIL_O[1]));
const N_PI = Math.PI;
const oilPadBoxes = [
  { x0: -1150, z0: -110, x1: -880, z1: 110, y: oilY },
  { x0: -1165, z0: 140, x1: -920, z1: 270, y: Math.max(20.0, Hloc(-1040, 200)) },
  { x0: -1160, z0: -320, x1: -900, z1: -140, y: Math.max(14.0, Hloc(-1020, -230)) },
];
const oilYAt = (x, z) => {
  for (const pb of oilPadBoxes) {
    if (x >= pb.x0 && x <= pb.x1 && z >= pb.z0 && z <= pb.z1) return pb.y;
  }
  return Hloc(x, z);
};
const addOil = (kit, key, dx, dz, ry, id) => {
  const x = OIL_O[0] + dx, z = OIL_O[1] + dz;
  pushExtraLot(kit, key, x, z, ry, oilYAt(x, z), { id: 'oil:' + id, kind: 'oil' });
};
addOil('locus', 'ind_refinery', 0, -20, N_PI / 2, 'refinery');
for (const [dx, dz] of [[54, -44], [80, -44], [54, -18], [80, -18]]) addOil('locus', 'ind_oil_tank', dx, dz, 0, 'tank_' + dx + '_' + dz);
for (const [dx, dz, ry] of [[32, -36, N_PI / 2], [32, -8, N_PI / 2]]) addOil('locus', 'prop_pipe_rack', dx, dz, ry, 'pipe_' + dz);
addOil('locus', 'ind_generator_house', -54, -36, N_PI / 2, 'generator');
for (const [dx, dz] of [[-52, 24], [-14, 34]]) addOil('locus', 'locus_warehouse', dx, dz, N_PI, 'wh_' + dx);
for (const [dx, dz] of [[-30, 0], [18, 28], [46, 26], [-78, -14]]) addOil('locus', 'prop_drum_stack', dx, dz, 0, 'drum_' + dx);
addOil('locus', 'civic_geomancer_chapterhouse', -96, 14, N_PI / 2, 'chapterhouse');
addOil('locus', 'trade_fuel_station', 96, -56, N_PI / 2, 'fuel_station');
const oilJ = (id, k, a) => ((qcHash(id + ':' + k) % 1000) / 1000 - 0.5) * 2 * a;
for (let i = 0; i < 12; i++) {
  const id = 'well' + i;
  addOil('locus', 'ind_pumpjack', -105 + (i % 3) * 64 + oilJ(id, 'x', 8), -122 + Math.floor(i / 3) * 52 - (i < 6 ? 190 : -210) + oilJ(id, 'z', 6), oilJ(id, 'r', N_PI), id);
}
for (let r = 0; r < 3; r++) {
  for (let c = 0; c < 8; c++) {
    const id = 'house' + r + '.' + c;
    const dx = -108 + c * 24 + oilJ(id, 'x', 2.0), dz = 135 + r * 28 + oilJ(id, 'z', 2.0);
    const key = (r === 2 && c >= 4) ? 'tent_pavilion' : ((r + c) % 3 === 0 ? 'stilt_mid' : 'stilt_poor');
    addOil('locus', key, dx, dz, N_PI, id);
  }
}
/* Yuni's Mission (north of oilfield yard on west flat) */
addOil('yuni', 'park_gatehouse', 64, -195, N_PI / 2, 'mission_gate');
addOil('yuni', 'civic_school', -34, -225, N_PI / 2, 'mission_school');
addOil('yuni', 'civic_bell_tower', 18, -260, 0, 'mission_bell');
addOil('yuni', 'civic_bathhouse', 26, -210, -N_PI / 2, 'mission_bath');
/* Prismarchy's council generator & tithe house (adjacent at West Gate power apron) */
const cgPos = [-868, 34];
pushExtraLot('locus', 'ind_generator_house', cgPos[0], cgPos[1], -N_PI / 2, Math.max(OUTER_BASE, Hloc(cgPos[0], cgPos[1])), { id: 'oil:council_gen', kind: 'oil' });
const tithePos = [-865, -24];
pushLakeLot('qiblai', 'qb_gate_temple', tithePos[0], tithePos[1], N_PI / 2, Hloc(tithePos[0], tithePos[1]), { id: 'oil:tithe', kind: 'oil' });

ways.push({ id: 'qb:way:ghat', cls: 'avenue', w: 12, kind: 'avenue', pts: [[QC_B.x1 + 12, 0], [ghatPos[0] - 20, 0]] });
ways.push({ id: 'qb:way:west_oil', cls: 'avenue', w: 12, kind: 'avenue', pts: [[-(QC_B.x1 + 12), 0], [-880, 0], [-940, 20], [OIL_O[0], OIL_O[1] - 20]] });
ways.push({ id: 'qb:way:south', cls: 'avenue', w: 12, kind: 'avenue', pts: [[0, QC_B.z1 + 12], [0, QC_B.z1 + 140]] });

/* 8. Bake stepped cut-ground (qiblai-cut-ground.{bin,json}) feathered outside outer wall & oilfield */
const CUT_HALF = 1200.0;
const CUT_STEP = 4.0;
const CUT_N = Math.round((2 * CUT_HALF) / CUT_STEP) + 1;
const cutBin = Buffer.alloc(CUT_N * CUT_N * 2);
const padList = [
  { x0: csPos[0] - 30, z0: csPos[1] - 30, x1: csPos[0] + 30, z1: csPos[1] + 30, y: csBase },
  { x0: boursePos[0] - 20, z0: boursePos[1] - 20, x1: boursePos[0] + 20, z1: boursePos[1] + 20, y: bourseBase },
  { x0: ghatPos[0] - 26, z0: ghatPos[1] - 30, x1: ghatPos[0] + 26, z1: ghatPos[1] + 30, y: ghatBase },
  { x0: cgPos[0] - 20, z0: cgPos[1] - 20, x1: cgPos[0] + 20, z1: cgPos[1] + 20, y: Hloc(cgPos[0], cgPos[1]) },
  { x0: tithePos[0] - 16, z0: tithePos[1] - 16, x1: tithePos[0] + 16, z1: tithePos[1] + 16, y: Math.max(Hloc(tithePos[0], tithePos[1]), OUTER_BASE + 1.5) },
  ...oilPadBoxes,
];
function targetCutH(x, z) {
  const nat = Hloc(x, z);
  const dSq = Math.max(Math.abs(x) - QC_B.x1, Math.abs(z) - QC_B.z1);
  if (dSq <= 0) {
    const lv = KCITY.squares.levelAt(QC_S, x, z);
    if (lv != null) return lv;
  }
  const feather = (z < -QC_B.z1 && Math.abs(x) <= QC_B.x1 + 80) ? 72 : 240;
  const wSq = 1 - smooth(0, feather, Math.max(0, dSq));
  let bestP = null, bestPD = 1e9;
  for (const pb of padList) {
    const dx = Math.max(pb.x0 - x, 0, x - pb.x1);
    const dz = Math.max(pb.z0 - z, 0, z - pb.z1);
    const d = Math.hypot(dx, dz);
    if (d < bestPD) { bestPD = d; bestP = pb; }
  }
  const wPad = bestP ? (1 - smooth(0, 32, bestPD)) : 0;
  let h = nat;
  if (wSq > 0) h = h + (OUTER_BASE + 2.0 - h) * wSq;
  if (wPad > 0 && bestP && wPad >= wSq) h = nat + (bestP.y - nat) * wPad;
  // Feather softly to grid edges so terrain seam is invisible
  const wEdge = 1 - smooth(CUT_HALF - 90, CUT_HALF - 10, Math.max(Math.abs(x), Math.abs(z)));
  return nat + (h - nat) * wEdge;
}
function Hcut(x, z) {
  const fx = (x + CUT_HALF) / CUT_STEP;
  const fz = (z + CUT_HALF) / CUT_STEP;
  const ix = Math.max(0, Math.min(CUT_N - 2, Math.floor(fx)));
  const iz = Math.max(0, Math.min(CUT_N - 2, Math.floor(fz)));
  const tx = Math.max(0, Math.min(1, fx - ix)), tz = Math.max(0, Math.min(1, fz - iz));
  const a0 = cutBin.readInt16LE((iz * CUT_N + ix) * 2) * 0.1;
  const b0 = cutBin.readInt16LE((iz * CUT_N + ix + 1) * 2) * 0.1;
  const c0 = cutBin.readInt16LE(((iz + 1) * CUT_N + ix) * 2) * 0.1;
  const d0 = cutBin.readInt16LE(((iz + 1) * CUT_N + ix + 1) * 2) * 0.1;
  return (a0 + (b0 - a0) * tx) * (1 - tz) + (c0 + (d0 - c0) * tx) * tz;
}
for (let j = 0; j < CUT_N; j++) {
  const z = -CUT_HALF + j * CUT_STEP;
  for (let i = 0; i < CUT_N; i++) {
    const x = -CUT_HALF + i * CUT_STEP;
    const h = targetCutH(x, z);
    const q = Math.max(-32767, Math.min(32767, Math.round(h * 10)));
    cutBin.writeInt16LE(q, (j * CUT_N + i) * 2);
  }
}

/* Re-seat every lot's y cleanly on the final stepped ground */
function reseat(arr) {
  for (const L of arr) {
    if (L.id && String(L.id).startsWith('tm:')) {
      // Flush on top of templeMountainPlaza: y = (QC_LM.level - 0.08) + 0.20 = QC_LM.level + 0.12
      L.y = r3(QC_LM.level + 0.12);
      L.base = r3(QC_LM.level - 1.5);
      continue;
    }
    if (L.kind === 'lot' || L.kind === 'monastery' || L.kind === 'market' || L.kind === 'garden' || L.kind === 'meditation' || L.kind === 'arcade' || L.kind === 'chorten' || L.kind === 'landmark') {
      const lv = KCITY.squares.levelAt(QC_S, L.x, L.z);
      if (lv != null) {
        L.y = r3(lv - 0.08);
        L.base = r3(lv - 1.5);
        continue;
      }
    }
    const gy = Hcut(L.x, L.z);
    if (L.kind === 'wall' || L.kind === 'gate' || L.kind === 'tower') {
      L.y = r3(Math.max(L.y, gy) - 0.08);
      L.base = r3(Math.min(L.base != null ? L.base : gy - 1.5, gy - 1.5));
    } else if (L.kind === 'stair') {
      L.y = r3(L.y);
      L.base = r3(Math.min(L.y, gy) - 0.8);
    } else {
      L.y = r3(gy - 0.08);
      L.base = r3(gy - 1.4);
    }
  }
}
reseat(lots);
reseat(llLots);
reseat(extraLots);

/* 9. Electric avenue streetlamps (T.lit along all 4 cardinal avenues & Kora) */
const lamps = [];
for (const dir of [[0, -1], [1, 0], [0, 1], [-1, 0]]) {
  for (let d = 178; d <= 786; d += 44) {
    for (const s of [-1, 1]) {
      const lx = dir[0] * d - dir[1] * s * 13.5;
      const lz = dir[1] * d + dir[0] * s * 13.5;
      const ry = Math.atan2(-dir[1] * -s, dir[0] * -s);
      lamps.push({ x: r3(lx), z: r3(lz), ry: r3(ry) });
    }
  }
}

/* 10. Hero stations & ceremonial props */
const heroStations = [
  { id: 'qiblai_oilfield_pump_and_still', x: OIL_O[0] + 38, z: OIL_O[1] - 6, ry: Math.PI / 2 },
  { id: 'xg_prayer_wheel_lathe_rig', x: 185, z: -232, ry: 0 },
  { id: 'xg_spice_quern_rig', x: 34, z: 760, ry: Math.PI },
  { id: 'tempest_archery_butts_and_target_wheel', x: 196, z: -196, ry: Math.PI * 0.75 },
  { id: 'lily_opium_cake_press', x: 36, z: -220, ry: Math.PI },
];

fs.writeFileSync(path.join(SURVEY_DIR, 'qiblai-cut-ground.bin'), cutBin);
fs.writeFileSync(path.join(SURVEY_DIR, 'qiblai-cut-ground.json'), JSON.stringify({
  slug: 'qiblai',
  datum_m: DATUM,
  nx: CUT_N,
  nz: CUT_N,
  x0: -CUT_HALF,
  z0: -CUT_HALF,
  step: CUT_STEP,
  half: CUT_HALF,
  outer_base: OUTER_BASE,
  origin_sphere: ORIGIN_SPHERE,
  pin_local: PIN_LOCAL,
  rot_rad: 0.0,
}, null, 2) + '\n');

const out = {
  slug: 'qiblai',
  id: 'skm4jjo2vl',
  name: 'Qiblai',
  frame: {
    origin_sphere: ORIGIN_SPHERE,
    pin_sphere: G.pin_sphere,
    pin_local: PIN_LOCAL,
    rot_rad: 0.0,
    datum_m: DATUM,
    north_gate: [0, -(QC_S.walls[QC_S.walls.length - 1].centre)],
    north_gate_portal: [0, -(QC_S.walls[QC_S.walls.length - 1].centre + 10)],
    trail1_end_local: TRAIL1_END_LOCAL,
    outer_half: QC_B.x1,
    outer_base: OUTER_BASE,
  },
  counts: {
    lake_lots: lots.length,
    ll_lots: llLots.length,
    extra_lots: extraLots.length,
    grand_chapels: grandChapels.length,
    walls: wallPieces,
    ways: ways.length,
    lamps: lamps.length,
    retaining_walls: retainingWalls.length,
  },
  lots,
  ll_lots: llLots,
  extra_lots: extraLots,
  grand_chapels: grandChapels,
  temple_mountain_plaza: templeMountainPlaza,
  monastery_areas: monasteryAreas,
  ways,
  lamps,
  retaining_walls: retainingWalls,
  hero_stations: heroStations,
  oil_pads: padList,
};
fs.writeFileSync(path.join(SURVEY_DIR, 'qiblai-laid.json'), JSON.stringify(out) + '\n');
console.log('QIBLAI LAID:', JSON.stringify(out.counts), 'origin_sphere=', ORIGIN_SPHERE, 'outer_half=', QC_B.x1);
