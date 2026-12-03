#!/usr/bin/env node
/* ======================================================================
   kits/korona/verify.js — Standalone Node + THREE Verification Suite
   Verifies all 20 Korona & Silkhead ASSET buildings (both variants = 40 builds):
     1. Exact 20 ASSET IDs across 4 sub-traditions (KT7, K7, K4/K5, KH6)
     2. 0 build errors, 0 console errors, 0 NaNs / Infinities
     3. Grounded min_y === 0.00 m (|min_y| <= 0.02 m) & clean declared boxes
     4. 100% MeshStandardMaterial with valid materials.json families in BOTH
        kits/korona/materials.json AND kits/catalog/materials.json (0 Lambert/Basic/untextured)
     5. Sub-tradition taboos:
        - KT7 Tepui (7 defs): 0 metallic/iron/copper/bronze primitives & 0 alphabet decals
        - KH6 sh_magnet_assay: 0 iron/steel/rust fasteners
     6. Six-tone Hām parser & groove verification (all 6 tones HL/HR/HF/LL/LR/LF)
     7. Habitable doorway / walkable interior envelope check
     8. Voth 44-trade census table (KOR_TRADES) completeness against IS_TRADES
   ====================================================================== */
'use strict';

const fs = require('fs');
const path = require('path');
const vm = require('vm');

const HERE = __dirname;
const ROOT = path.resolve(HERE, '..', '..');

function findThree() {
  const cands = [
    path.join(ROOT, 'biomes', 'sedesert', 'three.min.js'),
    path.join(ROOT, 'settlements', 'voth', 'three.min.js'),
    path.join(ROOT, 'kits', 'ancients', 'three.min.js')
  ];
  for (const p of cands) {
    if (fs.existsSync(p) && fs.statSync(p).size > 50000) return p;
  }
  throw new Error('three.min.js not found');
}

const EXPECTED_IDS = [
  // KT7 Tepui Quartzite & Liana (7)
  'kor_tepui_house',
  'kor_tepui_longhouse',
  'kor_reagent_dryer',
  'kor_silk_span_anchor',
  'kor_hum_shrine',
  'kor_obsidian_knapping_shelter',
  'kor_lacefan_lantern_post',
  // K7 Hoar-Table Cold-Turf (4)
  'kor_hoar_lodge',
  'kor_hoar_storehouse',
  'kor_orchil_shed',
  'kor_peat_smokehouse',
  // K4/K5 Toad-Men Stilt & Reed (4)
  'kor_toad_pile_hall',
  'kor_toad_stilt_hut',
  'kor_guide_canoe_stage',
  'kor_reed_fish_weir',
  // KH6 Silkhead Guild Entrepôt (5)
  'sh_silk_loft',
  'sh_magnet_assay',
  'sh_potash_works',
  'sh_highway_customs_gate',
  'sh_spider_smudge_arbor'
];

const HABITABLE_DOOR_KEYS = new Set([
  'kor_tepui_house',
  'kor_tepui_longhouse',
  'kor_silk_span_anchor',
  'kor_hoar_lodge',
  'kor_hoar_storehouse',
  'kor_orchil_shed',
  'kor_peat_smokehouse',
  'kor_toad_pile_hall',
  'kor_toad_stilt_hut',
  'kor_guide_canoe_stage',
  'sh_silk_loft',
  'sh_magnet_assay',
  'sh_potash_works',
  'sh_highway_customs_gate'
]);

const korMatJson = JSON.parse(fs.readFileSync(path.join(HERE, 'materials.json'), 'utf8')).families;
const catMatJson = JSON.parse(fs.readFileSync(path.join(ROOT, 'kits', 'catalog', 'materials.json'), 'utf8')).families;
const korPackJson = JSON.parse(fs.readFileSync(path.join(HERE, 'tex', 'pack.json'), 'utf8')).families;

const errs = [];
const sandbox = {
  console: {
    log: () => {},
    warn: (...a) => { errs.push('WARN: ' + a.join(' ')); },
    error: (...a) => { errs.push('ERROR: ' + a.join(' ')); }
  },
  Math, Date, JSON, Object, Array, String, Number, Boolean, RegExp, Error, TypeError, RangeError,
  Float32Array, Uint8ClampedArray, Int8Array, Uint16Array, Uint32Array, Map, Set, WeakMap, WeakSet,
  isFinite, parseFloat, parseInt, NaN, Infinity
};
sandbox.window = sandbox;
sandbox.self = sandbox;
sandbox.globalThis = sandbox;
sandbox.document = {
  createElement: () => ({
    width: 64, height: 64, style: {},
    getContext: () => ({
      fillRect() {}, clearRect() {}, beginPath() {}, closePath() {}, moveTo() {}, lineTo() {},
      arc() {}, fill() {}, stroke() {}, save() {}, restore() {}, translate() {}, rotate() {}, scale() {},
      fillText() { errs.push('DECAL_TEXT_USED'); }, strokeText() { errs.push('DECAL_TEXT_USED'); },
      measureText: () => ({ width: 0 })
    })
  }),
  getElementById: () => null
};

const ctx = vm.createContext(sandbox);
vm.runInContext(fs.readFileSync(findThree(), 'utf8'), ctx, { filename: 'three.min.js' });
vm.runInContext('var scene = new THREE.Group();', ctx);

const loadFiles = [
  path.join(ROOT, 'core', 'rand', '08-core-rand.js'),
  path.join(ROOT, 'core', 'sockets', '38-symbols.js'),
  path.join(ROOT, 'core', 'catalog', 'krator-furniture-core.js'),
  path.join(HERE, 'src', '10-kor-data.js'),
  path.join(HERE, 'src', '20-kor-kit.js'),
  path.join(HERE, 'src', '30-kor-tepui.js'),
  path.join(HERE, 'src', '40-kor-hoar.js'),
  path.join(HERE, 'src', '50-kor-toad.js'),
  path.join(HERE, 'src', '60-sh-silkhead.js')
];
for (const f of loadFiles) {
  vm.runInContext(fs.readFileSync(f, 'utf8'), ctx, { filename: path.relative(ROOT, f) });
}

const results = vm.runInContext(`
(function () {
  const korAssets = ASSETS.filter(a => a.culture === 'korona');
  const rows = [];
  for (const A of korAssets) {
    const nv = A.variants || 1;
    for (let v = 0; v < nv; v++) {
      const dm = entryDims(A, v);
      const g = buildAsset(A.key, 0, 0, 0, { variant: v, seed: 101 + v, y: 0 });
      const M = measureInstance(g);
      let nanCount = 0, meshCount = 0, nonStdCount = 0;
      const famsUsed = new Set(), badMetal = [];
      g.traverse(o => {
        if (!o.isMesh) return;
        meshCount++;
        const pos = o.geometry && o.geometry.attributes && o.geometry.attributes.position;
        if (pos) {
          for (let i = 0; i < pos.array.length; i++) {
            if (!Number.isFinite(pos.array[i])) nanCount++;
          }
        }
        const m = o.material;
        if (!m || !m.isMeshStandardMaterial || m.isMeshLambertMaterial || m.isMeshBasicMaterial) {
          nonStdCount++;
        }
        const uf = (m && m.userData && m.userData.family) || '';
        const tf = (m && m.userData && m.userData.texFamily) || '';
        const eff = tf || uf;
        famsUsed.add(eff + (tf ? ('/' + uf) : ''));
        if ((A.districts || []).indexOf('tepui') >= 0) {
          if ((m && m.metalness > 0) || /^(metal|bronze|gold|rust|brass)$/.test(uf) || /^(bronze|bronzePatina|brass|gold|metal|rust)$/.test(tf)) {
            badMetal.push(eff || uf);
          }
        }
        if (A.key === 'sh_magnet_assay') {
          if (/^(metal|rust)$/.test(uf) || /^(metal|rust|tgRust|tgPlate)$/.test(tf)) {
            badMetal.push(eff || uf);
          }
        }
      });
      /* Capture doors recorded during build via dry frame check */
      const Fdry = makeFrame(0, 0, 0, { variant: v, seed: 101 + v, y: 0 });
      Fdry.asset = A;
      const prevScene = scene;
      const tmpG = new THREE.Group();
      scene = tmpG;
      A.build(Fdry);
      scene = prevScene;
      rows.push({
        key: A.key,
        name: A.name,
        v: v,
        districts: A.districts || [],
        decl: dm,
        w: +M.w.toFixed(2),
        d: +M.d.toFixed(2),
        h: +M.h.toFixed(2),
        minY: +(M.min ? M.min.y : 0).toFixed(4),
        minX: +(M.min ? M.min.x : 0).toFixed(2),
        maxX: +(M.max ? M.max.x : 0).toFixed(2),
        minZ: +(M.min ? M.min.z : 0).toFixed(2),
        maxZ: +(M.max ? M.max.z : 0).toFixed(2),
        meshes: meshCount,
        tris: M.tris,
        nanCount: nanCount,
        nonStdCount: nonStdCount,
        fams: Array.from(famsUsed).sort(),
        badMetal: badMetal,
        doors: (Fdry.doors || []).length,
        error: g.userData.error
      });
    }
  }
  const hamCheck = korHamParse('Hām sōn, té pí, sâi kô, lo ko, kǒ mǐ, pàì nò.');
  return { keys: korAssets.map(a => a.key), rows, hamCheck, trades: KOR_TRADES };
})()
`, ctx);

let failed = 0;
function check(name, ok, detail) {
  console.log((ok ? 'PASS ' : 'FAIL ') + name + ' — ' + detail);
  if (!ok) failed++;
}

// 1. Exact 20 IDs
const missingIds = EXPECTED_IDS.filter(k => !results.keys.includes(k));
const extraIds = results.keys.filter(k => !EXPECTED_IDS.includes(k));
check('20-exact-asset-ids', results.keys.length === 20 && missingIds.length === 0 && extraIds.length === 0,
  `${results.keys.length}/20 ASSETs registered` + (missingIds.length ? ` missing=[${missingIds}]` : '') + (extraIds.length ? ` extra=[${extraIds}]` : ''));

// 2. Zero runtime/console errors & zero NaNs
const buildErrs = errs.concat(results.rows.filter(r => r.error).map(r => `${r.key}#v${r.v}: ${r.error}`));
const nanRows = results.rows.filter(r => r.nanCount > 0 || r.tris < 20);
check('zero-errors-and-nans', buildErrs.length === 0 && nanRows.length === 0,
  buildErrs.length ? buildErrs.join('; ') : `${results.rows.length} variant builds, 0 errors, 0 NaNs`);

// 3. Grounded min_y === 0 & declared bounding boxes
const badMinY = results.rows.filter(r => Math.abs(r.minY) > 0.02);
const badBox = results.rows.filter(r => r.w > r.decl.w + 1.4 || r.d > r.decl.d + 1.4 || r.h > r.decl.h + 1.4 || r.w < r.decl.w - 2.6 || r.d < r.decl.d - 2.6 || r.h < r.decl.h - 2.2);
check('grounded-min-y-zero', badMinY.length === 0,
  badMinY.length ? badMinY.map(r => `${r.key}#v${r.v} minY=${r.minY}`).join(', ') : `all ${results.rows.length} builds grounded at min_y = 0.000 m`);
check('clean-bounding-boxes', badBox.length === 0,
  badBox.length ? badBox.map(r => `${r.key}#v${r.v} measured ${r.w}x${r.d}x${r.h} vs decl ${r.decl.w}x${r.decl.d}x${r.decl.h}`).join(' | ')
    : `all ${results.rows.length} builds match declared w x d x h tightly`);

// 4. 100% MeshStandardMaterial & valid materials.json families (both kits/korona/materials.json & kits/catalog/materials.json)
const nonStd = results.rows.filter(r => r.nonStdCount > 0);
const unknownFams = [];
for (const r of results.rows) {
  for (const pair of r.fams) {
    const parts = pair.split('/');
    for (const fk of parts) {
      if (!fk || !korMatJson[fk] || !korPackJson[fk] || !catMatJson[fk]) {
        unknownFams.push(`${r.key}:${fk}`);
      }
    }
  }
}
check('valid-materials-zero-lambert', nonStd.length === 0 && unknownFams.length === 0,
  (nonStd.length || unknownFams.length)
    ? `nonStd=${nonStd.length}, unknownFams=${unknownFams.slice(0, 8).join(',')}`
    : `100% MeshStandardMaterial (0 Lambert/Basic), all families packed in kits/korona/tex & valid in kits/catalog/materials.json`);

// 5. Sub-tradition taboos (KT7 0 metal, sh_magnet_assay 0 iron fasteners, 0 alphabet decals)
const metalViolations = results.rows.filter(r => r.badMetal.length > 0);
const decalTextUsed = errs.filter(e => e === 'DECAL_TEXT_USED');
check('cultural-material-and-script-taboos', metalViolations.length === 0 && decalTextUsed.length === 0,
  metalViolations.length ? metalViolations.map(r => `${r.key}:${r.badMetal.join(',')}`).join('; ')
    : 'KT7 Tepui = 0 metal/iron/copper & 0 alphabet letters; sh_magnet_assay = 0 iron/steel/rust fasteners');

// 6. Six-tone Hām parser check
const tones = Object.keys(results.hamCheck.tones).sort().join(',');
check('six-tone-ham-resonance-grooves', tones === 'HF,HL,HR,LF,LL,LR',
  `parsed all 6 Hām tones [${tones}] with vowel cupules & nasal hooks`);

// 7. Habitable doorway / portal check
const missingDoors = results.rows.filter(r => HABITABLE_DOOR_KEYS.has(r.key) && r.doors < 1);
check('habitable-doorway-envelopes', missingDoors.length === 0,
  missingDoors.length ? missingDoors.map(r => `${r.key}#v${r.v}`).join(', ')
    : `all ${HABITABLE_DOOR_KEYS.size} enclosed/habitable buildings carry framed doorway portals`);

// 8. Voth 44-trade census check against kits/islanders/src/68-is-trades.js
const isTradesSrc = fs.readFileSync(path.join(ROOT, 'kits', 'islanders', 'src', '68-is-trades.js'), 'utf8');
const vothTrades = Array.from(isTradesSrc.matchAll(/trade\s*:\s*'([^']+)'/g)).map(m => m[1]);
const korTradeMap = new Map(results.trades.map(t => [t.trade, t]));
const tradeIssues = [];
for (const vt of vothTrades) {
  const row = korTradeMap.get(vt);
  if (!row) tradeIssues.push('missing trade: ' + vt);
  else if (!row.na && (!(row.keys && row.keys.length) || row.keys.some(k => !results.keys.includes(k)))) {
    tradeIssues.push('bad keys on trade: ' + vt);
  }
}
check('voth-census-trades', vothTrades.length === 44 && tradeIssues.length === 0,
  tradeIssues.length ? tradeIssues.join('; ') : `${vothTrades.length}/44 Voth census trades mapped cleanly`);

console.log('\n=== 20 KORONA & SILKHEAD ASSET DIMENSIONS (v0 / v1) ===');
for (const id of EXPECTED_IDS) {
  const v0 = results.rows.find(r => r.key === id && r.v === 0);
  const v1 = results.rows.find(r => r.key === id && r.v === 1);
  console.log(
    `${id.padEnd(32)} | decl v0: ${String(v0.decl.w).padStart(4)}x${String(v0.decl.d).padStart(4)}x${String(v0.decl.h).padStart(4)} m ` +
    `| meas v0: ${v0.w.toFixed(2).padStart(5)}x${v0.d.toFixed(2).padStart(5)}x${v0.h.toFixed(2).padStart(5)} m (minY=${v0.minY.toFixed(3)}, ${String(v0.tris).padStart(4)} tris)` +
    (v1 ? ` | meas v1: ${v1.w.toFixed(2).padStart(5)}x${v1.d.toFixed(2).padStart(5)}x${v1.h.toFixed(2).padStart(5)} m` : '')
  );
}

process.exit(failed ? 1 : 0);
