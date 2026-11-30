// node core/biome/test-export-hooks.js: the export names a material's hooks (42-core-export.js, hooksOf; Stage 8,
// 2026-11-24). Stage 8 put KHOOK layers (core/shader/06-core-khook.js) on the core's materials: the cloud shade, the LOD
// fade; the export called every one of them 'unnamed', and Godot's KHooks (godot/krator/khooks.gd) could resolve none.
// Now a KHOOK-hooked material exports its layers by name (a parameter dropped: 'atmos-cloudshade-0.4' is
// 'atmos-cloudshade'), the vocab record keeps the whole names in `hookLayers`, the biome core's own page-slot hooks are
// named by their marks (the M4 grounding 'ground-ao'), a raw onBeforeCompile with no kind or mark to name it stays
// 'unnamed', and an alpha-to-coverage card (B4) carries its cut-off as alphaCut. Each check has a negative.
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..');
const read = f => fs.readFileSync(path.join(ROOT, f), 'utf8');
const THREE = require(path.join(ROOT, 'kits', 'ancients', 'three.min.js'));

const ctx = { console, Math, THREE, btoa: s => Buffer.from(s, 'binary').toString('base64') };
ctx.globalThis = ctx; vm.createContext(ctx);
for (const f of ['core/shader/06-core-khook.js', 'core/biome/10-core-head.js', 'core/biome/20-core-kit.js', 'core/biome/42-core-export.js'])
  vm.runInContext(read(f) + (f.endsWith('10-core-head.js') ? '\nthis.BIO=BIO;' : ''), ctx, { filename: f });
const { BIO, KHOOK } = ctx;
const errs = [];
BIO.init({ THREE, scene: new THREE.Scene(), seed: 3, err: m => errs.push(m) });

const noop = () => {};
const lambert = () => new THREE.MeshLambertMaterial({ color: 0x667755 });
// 1. KHOOK layers only: the cloud shade (its porosity in the name) and the LOD fade
const layered = lambert(); KHOOK.add(layered, 'atmos-cloudshade-0.4', noop); KHOOK.add(layered, 'lodfade', noop);
// 2. a biome kind whose own hook is the page's slot, and a layer over it
const leaf = lambert(); leaf.userData.bio = { kind: 'leaf', key: 'k|leaf' }; leaf.onBeforeCompile = noop; KHOOK.add(leaf, 'atmos-cloudshade-1', noop);
// 3. a raw onBeforeCompile, no layer
const raw = lambert(); raw.onBeforeCompile = sh => sh;
// 4. a raw hook in the page's slot with a layer over it (assigned after the layer: it still goes under the layers)
const both = lambert(); KHOOK.add(both, 'kcavern-cut:aKCutB', noop); both.onBeforeCompile = sh => sh;
// 5. nothing
const plain = lambert();
// 6. an alpha-to-coverage card (BIO.setA2C: a 0.02 test, the cut-off in userData.a2cCut)
const a2c = lambert(); a2c.map = new THREE.Texture(); a2c.alphaToCoverage = true; a2c.alphaTest = .02; a2c.userData.a2cCut = .42;
a2c.userData.bio = { kind: 'leaf', key: 'k|a2c' };

const H = m => BIO._hooksOf(m, m.userData.bio ? m.userData.bio.kind : 'plain');
const old = m => {   /* the rule before 2026-11-24 */
  const k = m.userData.bio ? m.userData.bio.kind : 'plain', hooked = m.onBeforeCompile !== THREE.Material.prototype.onBeforeCompile;
  return { hook: ({ leaf: 1, anim: 1, 'anim-phase': 1, irid: 1, gloss: 1, far: 1, hang: 1 })[k] ? k : hooked ? 'unnamed' : null };
};
T.ok('a KHOOK-hooked material exports its layers by name, the porosity dropped', H(layered).hook === 'atmos-cloudshade+lodfade' && H(layered).hooked,
  JSON.stringify(H(layered)));
T.neg('negative: the old rule called those layers unnamed', r => r.hook === 'atmos-cloudshade+lodfade', old(layered), H(layered));
T.ok('a biome kind keeps its own name first, the layer after it', H(leaf).hook === 'leaf+atmos-cloudshade', H(leaf).hook);
T.ok('a raw onBeforeCompile with no layer stays unnamed', H(raw).hook === 'unnamed' && H(raw).hooked, H(raw).hook);
T.neg('negative: the same hook added through KHOOK is named, not unnamed', r => r.hook === 'unnamed',
  (() => { const m = lambert(); KHOOK.add(m, 'my-hook', noop); return H(m); })(), H(raw));
T.ok('a raw hook under a layer: unnamed and the layer, its parameter dropped', H(both).hook === 'unnamed+kcavern-cut', H(both).hook);
T.ok('no hook: null, not hooked', H(plain).hook === null && !H(plain).hooked, JSON.stringify(H(plain)));
// the M4 grounding (BIO._groundHook: a raw hook wrapping the one before it, marked userData.grHook) under the cloud shade
const grounded = lambert(); grounded.userData.bioSolid = true; KHOOK.add(grounded, 'atmos-cloudshade-0.6', noop);
grounded.userData.grHook = true; grounded.onBeforeCompile = sh => sh;
T.ok('the M4 grounding is named ground-ao, not unnamed', H(grounded).hook === 'ground-ao+atmos-cloudshade', H(grounded).hook);
T.neg('negative: the same raw hook without its mark is unnamed', r => r.hook === 'ground-ao+atmos-cloudshade',
  (() => { const m = lambert(); KHOOK.add(m, 'atmos-cloudshade-0.6', noop); m.onBeforeCompile = sh => sh; return H(m); })(), H(grounded));

// the records themselves: bake one item per material and export with the vocab (core/export's krator-world options)
BIO.kit('k');
const mats = { layered, leaf, raw, both, plain, a2c };
for (const n in mats) BIO.def(n, new THREE.BoxGeometry(1, 1, 1), mats[n], { label: n });
const api = { build() { let i = 0; for (const n in mats) BIO.put(n, [i++ * 3, 0, 0], null, 1, 0xffffff); } };
BIO.kitEnd(api); api.build();
BIO.bake();
const P = BIO.exportParts({ ids: true, vocab: true, textures: false });
const rec = n => { const it = P.items.find(x => x.name === n); return it && P.materials.find(m => m.id === it.material); };
T.ok('the vocab records carry the names, and `hookLayers` the whole KHOOK names', rec('layered').hook === 'atmos-cloudshade+lodfade' && rec('layered').hooked
  && JSON.stringify(rec('layered').hookLayers) === '["atmos-cloudshade-0.4","lodfade"]' && rec('raw').hook === 'unnamed' && rec('raw').hookLayers === undefined
  && rec('plain').hook === null && rec('leaf').hook === 'leaf+atmos-cloudshade',
  P.materials.map(m => m.id + ':' + m.hook).join(' '));
T.neg('negative: a record shape without the names (the old rule) fails the same check', r => r.hook === 'atmos-cloudshade+lodfade' && Array.isArray(r.hookLayers),
  Object.assign({}, rec('layered'), old(layered), { hookLayers: undefined }), rec('layered'));
T.ok('an alpha-to-coverage card exports its cut-off (alphaCut 0.42) beside the 0.02 test', rec('a2c').alphaToCoverage === true && rec('a2c').alphaCut === .42 && rec('a2c').alphaTest === .02,
  JSON.stringify({ a: rec('a2c').alphaTest, c: rec('a2c').alphaCut, on: rec('a2c').alphaToCoverage }));
T.neg('negative: a card without coverage carries no alphaCut', r => r.alphaCut === undefined && !r.alphaToCoverage, rec('a2c'), rec('plain'));
T.ok('the export ran clean', !errs.length, errs.join('; '));
T.done();
