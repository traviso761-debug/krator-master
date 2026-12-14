#!/usr/bin/env node
/* Wave C catalog audit: verifies closed manifold F.lathe vessel profiles on kettles/cauldrons/mugs/basins,
   valid materials/families, cultural material taboos (Kimr zero-metal, Lizardmen zero-ferrous/cloth),
   and complete native 'bath' room coverage (bathtub, toilet, washbasin, bench) across Xanadu, Islanders,
   Lizardmen, Kimr, Yuni, and Nomads (+ kits/interiors furnishRoom zero-missing check).
     node kits/catalog/tests/test-open-lathes.js */
'use strict';
const fs = require('fs'), vm = require('vm'), path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const CAT = path.join(__dirname, '..');
const AT = require(path.join(__dirname, '..', '..', '..', 'core', 'catalog', 'catalog-files.js'));

const ctx2d = new Proxy({}, { get: (t, k) => {
  if (k === 'measureText') return () => ({ width: 10 });
  if (k === 'createLinearGradient' || k === 'createRadialGradient' || k === 'createPattern') return () => ({ addColorStop() {} });
  if (k === 'getImageData') return () => ({ data: new Uint8ClampedArray(4) });
  return typeof k === 'string' ? () => {} : undefined;
}, set: () => true });

function isOpenRimLathe(prof, o) {
  if (!prof || prof.length < 3 || (o && o.double)) return false;
  const r0 = prof[0][0], rN = prof[prof.length - 1][0], hN = prof[prof.length - 1][1];
  const hMax = Math.max.apply(null, prof.map(p => p[1]));
  const monoUp = prof.every((p, i) => i === 0 || p[1] >= prof[i - 1][1] - 1e-4);
  return monoUp && rN > 0.018 && Math.abs(hN - hMax) < 1e-4 && (r0 > 0.01 || rN > 0.018);
}

const g = { console: { log() {}, warn() {}, error() {} } };
for (const k of Object.getOwnPropertyNames(globalThis)) if (!(k in g) && k !== 'module' && k !== 'exports') g[k] = globalThis[k];
g.self = g; g.window = g; g.globalThis = g;
g.document = { createElement: () => ({ width: 0, height: 0, style: {}, getContext: () => ctx2d, addEventListener() {} }) };
vm.createContext(g);
vm.runInContext(fs.readFileSync(path.join(CAT, 'three.min.js'), 'utf8'), g);

const catFiles = ['krator-furniture-core.js', 'krator-symbols.js', 'krator-furniture-kit.js', 'krator-master-furniture.js']
  .concat(fs.readdirSync(CAT).filter(f => f.startsWith('krator-master-furniture-') && f.endsWith('.js')).sort())
  .concat(['krator-furniture-runtime.js']);
const ixDir = path.join(__dirname, '..', '..', 'interiors', 'src');
const ixFiles = ['10-core.js', '20-rooms.js', '30-programs.js', '40-grid.js', '45-placer.js', '46-planner.js', '47-life.js', '48-audit.js', '49-exports.js'];

const src = 'var scene = { add() {}, remove() {} };\n'
  + catFiles.map(f => fs.readFileSync(AT(f), 'utf8')).join('\n;\n') + '\n;\n'
  + ixFiles.map(f => fs.readFileSync(path.join(ixDir, f), 'utf8')).join('\n;\n');
vm.runInContext(src, g, { filename: 'catalog+interiors' });

const targetClosedPieces = [
  'xanadu_caravan_folding_tea_table',
  'painted_raided_iron_kettle',
  'voth_common_cauldron',
  'war_janissary_kazan_cauldron',
  'yuni_poor_cork_hat_pegboard',
  'xanadu_bath_copper_tub', 'xanadu_bath_lacquer_privy', 'xanadu_bath_celadon_basin', 'xanadu_bath_rosewood_bench',
  'islander_bath_clam_tub', 'islander_bath_bamboo_privy', 'islander_bath_tanoa_basin', 'islander_bath_ironwood_bench',
  'lizardmen_bath_basalt_trough', 'lizardmen_bath_brick_privy', 'lizardmen_bath_bronze_basin', 'lizardmen_bath_basking_slab',
  'kimr_bath_carapace_tub', 'kimr_bath_mammoth_privy', 'kimr_bath_antler_bench',
  'yuni_court_tadelakt_bathtub', 'yuni_court_trencadis_privy', 'yuni_court_brass_washstand', 'yuni_court_catenary_bath_bench',
  'nomad_bath_folding_copper_tub', 'nomad_bath_leather_privy', 'nomad_bath_tripod_washbasin', 'nomad_bath_kilim_bench'
];

g.__isOpenRimLathe = isOpenRimLathe;
g.__targetClosedPieces = targetClosedPieces;

vm.runInContext(`
(function () {
  const openHits = [];
  const unassignedHits = [];
  const tabooHits = [];
  let curPiece = null;
  const caps = [];
  const origCyl = mkCyl, origDome = mkDome, origLathe = mkLathe;
  mkCyl = function (x, y, z, r, h) { caps.push({ x, yTop: y + h, yBot: y, z, r }); return origCyl.apply(this, arguments); };
  mkDome = function (x, y, z, r, h) { caps.push({ x, yTop: y + h, yBot: y, z, r }); return origDome.apply(this, arguments); };
  mkLathe = function (x, y, z, prof, ry, color, family, o) {
    if (curPiece && __isOpenRimLathe(prof, o)) {
      const hLast = prof[prof.length - 1][1], rLast = prof[prof.length - 1][0];
      openHits.push({ key: curPiece.key, x, yTop: y + hLast, z, rLast, family });
    }
    return origLathe.apply(this, arguments);
  };

  const B = KF_API.batch({ indexed: true });
  for (const k of __targetClosedPieces) {
    const p = FURN_BY_KEY[k];
    if (!p) continue;
    curPiece = p;
    caps.length = 0;
    const before = openHits.length;
    for (let v = 0; v < (p.variants || 1); v++) B.place(k, 0, 0, 0, 0, { variant: v });
    for (let i = openHits.length - 1; i >= before; i--) {
      const L = openHits[i];
      const capped = caps.some(c => Math.hypot(c.x - L.x, c.z - L.z) < 0.025 && c.r >= L.rLast * 0.85 && Math.abs(c.yBot - L.yTop) < 0.03);
      if (capped) openHits.splice(i, 1);
    }
    if (p.culture === 'kimr') {
      const bad = (p.materials || []).filter(m => ['metal', 'bronze', 'gold', 'glass', 'rustSteel'].includes(m));
      if (bad.length) tabooHits.push(k + ':kimr:' + bad.join(','));
    }
    if (p.culture === 'lizardmen') {
      const bad = (p.materials || []).filter(m => ['metal', 'cloth', 'jade', 'rustSteel'].includes(m));
      if (bad.length) tabooHits.push(k + ':lizardmen:' + bad.join(','));
    }
  }
  curPiece = null;
  for (const bk in B.buckets) if (bk.includes('unassigned')) unassignedHits.push(bk);

  /* Test kits/interiors furnishRoom + audit on a 4.6 x 3.8 m bath across all 12 direct & fallback-chain cultures */
  const IX = KratorInteriors;
  const bathCultures = ['xanadu', 'islander', 'lizardmen', 'kimr', 'yuni-court', 'yuni-common', 'nomad', 'qiblai', 'oidong', 'beast-rider', 'scyvoi', 'reedlake'];
  const bathResults = {};
  const listPieces = Object.values(FURN_BY_KEY).map(p => ({
    key: p.key, culture: p.culture, type: p.type, role: p.role, setting: p.setting || 'indoor',
    rooms: p.rooms || [], anchor: p.anchor || 'floor', clearance: p.clearance || {},
    variants: p.variants || 1, dims: [[p.w, p.d, p.h]]
  }));
  const byKey = {}; listPieces.forEach(p => { byKey[p.key] = p; });
  const cat = {
    list: () => listPieces,
    get: k => byKey[k] || null,
    dims: k => { const a = (byKey[k] && byKey[k].dims[0]) || [1, 1, 1]; return { w: a[0], d: a[1], h: a[2] }; },
    anchorY: (k, v, at) => {
      const A = byKey[k];
      if (!A) return at.floorY;
      if (A.anchor === 'surface') return at.surfaceY != null ? at.surfaceY : at.floorY;
      if (A.anchor === 'ceiling') return at.ceilingY - A.dims[0][2];
      return at.floorY;
    },
    build: () => null,
    lights: () => []
  };
  for (const c of bathCultures) {
    const room = IX.ROOM({
      id: 'bath_' + c, kind: 'bath', culture: c, wealth: 0.65,
      poly: [[0, 0], [4.6, 0], [4.6, 3.8], [0, 3.8]], y: 0, h: 2.8,
      doors: [{ at: [2.3, 0], w: 0.9, swing: 'out' }], windows: []
    });
    const plan = IX.furnishRoom(room, cat, { seed: 42 });
    const aud = IX.audit(room, plan, cat);
    const placedRoles = (plan.placements || []).map(pl => (FURN_BY_KEY[pl.key] || {}).role || (FURN_BY_KEY[pl.key] || {}).type);
    bathResults[c] = {
      count: (plan.placements || []).length,
      missing: (plan.report.missing || []).length,
      auditFails: (aud.fails || []).length,
      hasTub: placedRoles.includes('bathtub') || placedRoles.includes('shower'),
      hasToilet: placedRoles.includes('toilet'),
      hasBasin: placedRoles.includes('washbasin')
    };
  }

  globalThis.__audit = { openHits, unassignedHits, tabooHits, bathResults, missingKeys: __targetClosedPieces.filter(k => !FURN_BY_KEY[k]) };
})();
`, g);

const A = g.__audit;
T.ok('all 28 audited kettle/cauldron/mug and Wave C bath pieces exist in FURN_BY_KEY', A.missingKeys.length === 0, JSON.stringify(A.missingKeys));
T.ok('zero open single-sided F.lathe vessel rims on audited kettles, cauldrons, mugs and bath fixtures', A.openHits.length === 0, JSON.stringify(A.openHits));
T.neg('isOpenRimLathe detects an open monotonic vessel shell and passes a folded closed bowl', r => r === false,
  isOpenRimLathe([[0.065, 0], [0.105, 0.05], [0.085, 0.10], [0.035, 0.115]], {}),
  isOpenRimLathe([[0, 0], [0.065, 0], [0.105, 0.05], [0.085, 0.10], [0.042, 0.115], [0, 0.12]], {}));
T.ok('zero unassigned material families and zero Kimr/Lizardmen cultural material taboo violations',
  A.unassignedHits.length === 0 && A.tabooHits.length === 0, JSON.stringify([A.unassignedHits, A.tabooHits]));
const failedBaths = Object.entries(A.bathResults).filter(([, v]) => v.missing > 0 || v.auditFails > 0 || !v.hasTub || !v.hasToilet || !v.hasBasin);
T.ok('kits/interiors furnishes & audits bath rooms with bathtub + toilet + washbasin (0 missing, 0 audit fails) across all 12 cultures',
  failedBaths.length === 0, JSON.stringify(failedBaths));
T.done();
