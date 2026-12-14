#!/usr/bin/env node
/* The catalog's export form (krator-furniture-core.js, "THE EXPORT FORM"; GODOT-LOOK-PLAN.md section 13): the chamfered
   box on the box's own vertices and the grain's way a vertex, behind KF.setForm and off without it. Every piece of the
   generic set is batched three ways (as it is, chamfered, chamfered with grain) and compared. Each check has a negative.
   Then the open vessel shell lint: no cup, bowl, jar, kettle ... draws an F.lathe profile open at its rim (THE OPEN VESSEL SHELL).
     node kits/catalog/tests/test-form.js */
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
function run(form) {
  const g = { console: { log() {}, warn() {}, error() {} } };
  for (const k of Object.getOwnPropertyNames(globalThis)) if (!(k in g)) g[k] = globalThis[k];
  g.self = g; g.window = g; g.globalThis = g;
  g.document = { createElement: () => ({ width: 0, height: 0, style: {}, getContext: () => ctx2d, addEventListener() {} }) };
  vm.createContext(g);
  vm.runInContext(fs.readFileSync(path.join(CAT, 'three.min.js'), 'utf8'), g);
  const files = ['krator-furniture-core.js', 'krator-symbols.js', 'krator-furniture-kit.js', 'krator-master-furniture.js', 'krator-master-furniture-generic.js', 'krator-furniture-runtime.js'];
  const src = 'var scene = { add() {}, remove() {} };\n' + files.map(f => fs.readFileSync(AT(f), 'utf8')).join('\n;\n') + `
;(function () {
  const API = KF_API;
  if (${JSON.stringify(form)}) API.setForm(${JSON.stringify(form)});
  const keys = Object.keys(FURN_BY_KEY).sort().slice(0, 120), out = { keys: keys.length, verts: 0, tris: 0, grain: 0, grainUnit: 0, grainZero: 0, open: 0, errors: 0, pos: [] };
  const B = API.batch({ indexed: true });
  keys.forEach((k, i) => { const r = B.place(k, (i % 12) * 4, 0, Math.floor(i / 12) * 4, 0.3 * i); if (r && r.error) out.errors++; });
  for (const k in B.buckets) { const b = B.buckets[k]; out.verts += b.pos.n / 3; out.tris += b.idx.n / 3;
    if (out.pos.length < 3000) for (let i = 0; i < Math.min(b.pos.n, 600); i++) out.pos.push(b.pos.a[i]);
    if (b.grn) { out.grain += b.grn.n / 3; for (let i = 0; i < b.grn.n; i += 3) { const L = Math.hypot(b.grn.a[i], b.grn.a[i + 1], b.grn.a[i + 2]); if (Math.abs(L - 1) < 1e-4) out.grainUnit++; else if (L < 1e-6) out.grainZero++; } } }
  const grp = new THREE.Group(); B.flush(grp);
  out.attr = 0; grp.traverse(o => { if (o.isMesh && o.geometry.attributes.aGrain) out.attr++; });
  globalThis.__out = out;
})();`;
  vm.runInContext(src, g, { filename: 'catalog' });
  return g.__out;
}
const plain = run(null), ch = run({ chamfer: 0.008 }), both = run({ chamfer: 0.008, grain: true }), sel = run({ chamfer: 'none' });
T.ok('the generic set builds either way (' + plain.keys + ' pieces)', plain.keys > 50 && plain.errors === 0 && ch.errors === 0 && both.errors === 0, JSON.stringify([plain.errors, ch.errors, both.errors]));
T.ok('chamfered, the pieces have the same vertices and more triangles (' + plain.tris + ' to ' + ch.tris + ' on ' + plain.verts + ' vertices)', ch.verts === plain.verts && ch.tris > plain.tris * 1.2, ch.verts + ' ' + ch.tris);
T.ok('and the vertices have moved by no more than a bevel along each of two edges', (() => { let far = 0, moved = 0; for (let i = 0; i < plain.pos.length; i += 3) { const d = Math.hypot(ch.pos[i] - plain.pos[i], ch.pos[i + 1] - plain.pos[i + 1], ch.pos[i + 2] - plain.pos[i + 2]); if (d > 1e-7) moved++; if (d > 0.008 * Math.SQRT2 + 1e-5) far++; } return moved > 0 && far === 0; })());
T.neg('with no form set nothing is chamfered and no grain is written', r => r.tris === plain.tris && r.grain === 0 && r.attr === 0, ch, plain);
T.ok('with grain on every vertex of an indexed batch carries a way: a unit vector on a box or a beam, nothing on a turned part',
  both.grain === both.verts && both.grainUnit > 0 && both.grainZero > 0 && both.grainUnit + both.grainZero === both.grain && both.attr > 0, JSON.stringify([both.grain, both.verts, both.grainUnit, both.grainZero, both.attr]));
T.ok('negative: chamfer alone writes no grain', ch.grain === 0 && ch.attr === 0);
T.ok('negative: a chamfer that is not a number or a function chamfers nothing', sel.tris === plain.tris);

/* THE OPEN VESSEL SHELL (pitfalls-and-wiring.md section 5, "An open F.lathe profile draws inside out"; HANDOFF E3.1): mkLathe
   faces point out, so a profile that stops at the rim (outside only) culls the inside: look into the cup and see through it.
   Every piece of every culture file is built, every variant (seed 1), with mkLathe recording its profile and the other
   primitives but the pillow stubbed out (no geometry: the census takes a few seconds, not the ~20 s of a real build; the profiles are the same either
   way). On a hollow vessel (key or name holds cup, bowl, vase, kettle, pot, jar, urn or goblet as a word) a profile whose
   last point is off the axis (r > 1e-4) AND at its top (it never folds back down the inside wall) is open, unless it is
   drawn double (o.double). The fix: close it (foot, outside, rim, inside, floor) or end it on the axis. */
function lathes() {
  const g = { console: { log() {}, warn() {}, error() {} } };
  for (const k of Object.getOwnPropertyNames(globalThis)) if (!(k in g)) g[k] = globalThis[k];
  g.self = g; g.window = g; g.globalThis = g;
  g.document = { createElement: () => ({ width: 0, height: 0, style: {}, getContext: () => ctx2d, addEventListener() {} }) };
  vm.createContext(g);
  vm.runInContext(fs.readFileSync(path.join(CAT, 'three.min.js'), 'utf8'), g);
  vm.runInContext('var scene = { add() {}, remove() {} };', g);
  const files = ['krator-furniture-core.js', 'krator-symbols.js', 'krator-furniture-kit.js', 'krator-master-furniture.js']
    .concat(fs.readdirSync(CAT).filter(f => f.startsWith('krator-master-furniture-') && f.endsWith('.js')).sort());
  for (const f of files) vm.runInContext(fs.readFileSync(AT(f), 'utf8'), g, { filename: f });   /* one script a file: a stack frame names its file */
  vm.runInContext(`(function () {
  /* mkPillow stays real: its return (the top, seamTop, seamBottom) is read by the cushions */
  for (const k of Object.keys(globalThis)) if (/^mk[A-Z]/.test(k) && typeof globalThis[k] === 'function' && k !== 'mkLathe' && k !== 'mkPillow')
    globalThis[k] = function () { return _add(new THREE.Object3D()); };
  const out = [], err = []; let cur = null;
  mkLathe = function (x, y, z, prof, ry, color, family, o) {
    if (cur) {
      const at = new Error().stack.split('\\n').slice(2, 8).map(s => (s.match(/([\\w.-]+\\.js):(\\d+):\\d+\\)?$/) || []).slice(1, 3).join(':'))
        .filter(s => s && !/^krator-furniture-(core|kit)\\.js/.test(s))[0] || '?';
      out.push({ key: cur.key, name: cur.name, prof: prof.map(p => [p[0], p[1]]), dbl: !!(o && o.double), at });
    }
    return _add(new THREE.Object3D());
  };
  /* the negative's pieces: a kettle stopping at its rim, the same kettle folded back down its inside wall, and drawn double */
  const kettle = [[0.065, 0], [0.105, 0.05], [0.085, 0.10], [0.035, 0.115]];
  const base = { culture: 'generic', type: 'vessel', rooms: ['kitchen'], materials: ['metal'], w: 0.2, d: 0.2, h: 0.12 };
  FURN(Object.assign({ key: 'zz_lint_open_kettle', name: 'Lint kettle, open', build: F => F.lathe(0, 0, 0, kettle, 0, F.col('brass'), 'metal') }, base));
  FURN(Object.assign({ key: 'zz_lint_folded_kettle', name: 'Lint kettle, folded', build: F => F.lathe(0, 0, 0, kettle.concat([[0.03, 0.115], [0.03, 0.02], [0, 0.02]]), 0, F.col('brass'), 'metal') }, base));
  FURN(Object.assign({ key: 'zz_lint_double_kettle', name: 'Lint kettle, double', build: F => F.lathe(0, 0, 0, kettle, 0, F.col('brass'), 'metal', { double: true }) }, base));
  for (const A of FURNS) for (let v = 0; v < (A.variants || 1); v++) {
    cur = { key: A.key, name: A.name || '' };
    try { const grp = buildFurn(A.key, 0, 0, 0, { variant: v, seed: 1 }); if (!grp || grp.userData.error) err.push(A.key); } catch (e) { err.push(A.key + ': ' + e.message); }
    INSTANCES.length = 0;
  }
  globalThis.__LATHE = { out, err, pieces: FURNS.length };
})();`, g, { filename: 'test-form-lathes' });
  return g.__LATHE;
}
const VESSEL = /(?:^|[^a-z])(?:cup|bowl|vase|kettle|pot|jar|urn|goblet|teapot|flowerpot|inkpot)s?(?![a-z])/i;
const openRim = p => { const last = p[p.length - 1]; return last[0] > 1e-4 && last[1] >= Math.max(...p.map(q => q[1])) - 1e-4; };
/* The open vessel profiles in the tree when the lint landed (2026-12-12): piece key -> how many distinct open profiles it
   draws (every variant, seed 1). Counted, not listed by line, so the catalog files can move under it. These are in
   kits/catalog's source rows, which this lint may not change: each wants its profile closed or ended on the axis (or the
   opening proved covered by a lid or a fill and the profile drawn o.double). A new open profile, or one more on a piece
   here, fails; a count that drops is printed so the baseline can shrink. The caravan tea table's copper kettle
   (krator-master-furniture-xanadu.js, xanadu_caravan_folding_tea_table) is the one in pitfalls section 5: its profile
   [[0.065,0],[0.105,0.05],[0.085,0.10],[0.035,0.115]] stopped at the lid hole; it ends [..., [0.035,0.115], [0,0.115]] now,
   shut (2026-12-12), and is off the list. */
const OPEN_BASELINE = {
  coyote_common_hooded_hearth: 1, coyote_common_terracotta_jar_stand: 1, dalab_poor_ollas: 2, dasri_packed_pots_net: 5,
  dasri_water_jar_stand: 8, dasri_oasis_zir_cooling_stand: 4, dil_zeer_evaporative_jar_stand: 1, dil_oxblood_brick_chulha_hearth: 2,
  et_farside_octopus_pot_stack: 2, sk_sill_pan_salted_mullet_jar_rack: 1, glazier_common_tea_urn: 2, guari_sacred_goblet_stand: 5,
  guari_court_kaolin_vessels: 6, guari_common_engraved_gourds: 4, guari_trade_honey_jar_rack: 2, guari_common_water_jar: 2,
  guari_work_lime_kiln_set: 1, hayrant_kaen_jar: 1, hykkousoi_jar_lamp: 1, islander_common_kava_bowl: 1, iziz_court_urn: 1,
  jimjam_poor_water_jars: 1, jimjam_court_new_fire_bowl: 2, kimr_common_melyn_tub: 2, kimr_court_killhole_niche_shrine: 1,
  silkhead_court_lodestone_compass_stand: 1, krg_sloth_tallow_scrap_cresset: 1, oidong_quiet_vault_stele: 1,
  painted_raided_iron_kettle: 2, qiblai_common_seven_offering_bowls: 1, qiblai_common_apiary_skep_bench: 2,
  qiblai_common_ghat_ablution_urna: 3, shumari_millet_jar: 1, shumari_ash_cenotaph: 2, tabisti_common_trencadis_jar_cooler: 1,
  tabisti_work_tinmirror_repousse_bench: 1, tabisti_work_trencadis_glaze_wheel: 2, tabisti_work_abysslac_varnish_rack: 2,
  voth_shrine_urn: 1, xanadu_court_lamp_tree: 1, xanadu_common_cup_table: 2, xanadu_court_honey_altar: 5, xanadu_court_milk_altar: 3,
  xanadu_common_lens_grinding_wheel: 2, xanadu_trade_tea_tasting_table: 2,
  xanadu_guild_gilders_size_pot_stand: 5, yuni_common_billy_stove_range: 4, yuni_poor_musgum_grain_urn: 2,
};
function openVessels(recs) {   /* piece key -> [{prof, at}], one per distinct open profile */
  const by = {};
  for (const r of recs) {
    if (r.dbl || !openRim(r.prof) || !VESSEL.test(r.key.replace(/_/g, ' ') + ' ' + r.name)) continue;
    const s = JSON.stringify(r.prof), L = by[r.key] = by[r.key] || [];
    if (!L.some(x => x.s === s)) L.push({ s, at: r.at });
  }
  return by;
}
const overBaseline = (recs, base) => Object.entries(openVessels(recs)).filter(([k, L]) => L.length > (base[k] || 0));
const LA = lathes(), real = LA.out.filter(r => !r.key.startsWith('zz_lint_')), syn = k => LA.out.filter(r => r.key === k);
T.ok('the lathe census builds every piece with the primitives stubbed (' + LA.pieces + ' pieces, ' + real.length + ' lathes)', LA.err.length === 0 && LA.pieces > 3000 && real.length > 2000, LA.err.slice(0, 5).join('; '));
T.neg('a vessel lathe stopping at its rim is caught; folded back down the inside, or drawn double, it passes',
  recs => overBaseline(recs, {}).length === 0, syn('zz_lint_open_kettle'), syn('zz_lint_folded_kettle').concat(syn('zz_lint_double_kettle')));
const over = overBaseline(real, OPEN_BASELINE), found = openVessels(real);
T.ok('no hollow vessel draws an open F.lathe profile beyond the baseline (' + Object.values(found).reduce((s, L) => s + L.length, 0) + ' baselined on ' + Object.keys(found).length + ' pieces)',
  over.length === 0, over.map(([k, L]) => k + ' (' + L.length + ' open, baseline ' + (OPEN_BASELINE[k] || 0) + '): ' + L.map(x => x.at + ' ' + x.s).join(', ')).join('; '));
const shrink = Object.keys(OPEN_BASELINE).filter(k => (found[k] || []).length < OPEN_BASELINE[k]);
if (shrink.length) console.log('note  the open-vessel baseline can shrink: ' + shrink.map(k => k + ' ' + OPEN_BASELINE[k] + ' -> ' + (found[k] || []).length).join(', '));
T.done();
