// node core/biome/test-soot.js: the soot guard (BIO.sootItems, core/biome/20-core-kit.js; Stage 8 B4, T29d). It reads the colour an
// unmapped item draws with as the shader takes it: r128 multiplies the material's colour, the instance colour and the vertex colour
// untouched, and BIO.put and the buckets store the designer's sRGB converted to linear. Until 2026-11-30 it linearised the stored
// values a second time, and 81 pages failed on far impostors and leaves that draw at 5 to 20% albedo.
require('../shader/06-core-khook.js');require('../shader/06b-core-kcolor.js');
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..');
const read = f => fs.readFileSync(path.join(ROOT, f), 'utf8');
const THREE = require(path.join(ROOT, 'kits', 'ancients', 'three.min.js'));

const ctx = { console, Math, THREE }; ctx.globalThis = ctx; vm.createContext(ctx);
for (const f of ['core/rand/08-core-rand.js', 'core/space/20-core-space.js', 'core/biome/10-core-head.js', 'core/biome/20-core-kit.js', 'core/biome/30-core-foliage.js'])
  vm.runInContext(read(f) + (f.endsWith('10-core-head.js') ? '\nthis.BIO=BIO;' : ''), ctx, { filename: f });
const BIO = ctx.BIO;
BIO.init({ THREE, scene: new THREE.Scene(), seed: 3, err: () => {} });

const lin = hex => new THREE.Color(hex).convertSRGBToLinear();
const bio = (m, kind) => { m.userData.bio = { kind: kind || 'item', key: 'k' }; return m; };
/* an item as BIO.bake draws it: an InstancedMesh whose instance colours are BIO.put's (sRGB in, linear stored) */
const put = (...hex) => { const im = new THREE.InstancedMesh(new THREE.PlaneGeometry(1, 1), bio(new THREE.MeshLambertMaterial()), hex.length), a = [];
  hex.forEach(h => { const c = lin(h); a.push(c.r, c.g, c.b); }); im.instanceColor = new THREE.InstancedBufferAttribute(new Float32Array(a), 3); im.name = 'biome:put'; return im; };
/* a far impostor as the kits build it: BIO.farMat (white, vertex-coloured), its vertex colours the buckets' (linear) */
const far = hex => { const g = new THREE.PlaneGeometry(1, 1, 3, 3), n = g.attributes.position.count, c = lin(hex), a = new Float32Array(n * 3);
  for (let i = 0; i < n; i++) { a[i * 3] = c.r; a[i * 3 + 1] = c.g; a[i * 3 + 2] = c.b; } g.setAttribute('color', new THREE.BufferAttribute(a, 3));
  const m = new THREE.Mesh(g, BIO.farMat({})); m.name = 'biome:far'; return m; };
const clean = m => BIO.sootItems({ meshes: [m] }).length === 0;

/* the geyser Stills' sails, put with 0x161618, draw at 0.8% albedo: soot. A mid-dark crown, 0x2f4a26, draws at 5%: the old reading
   (6 in 10000) refused it */
T.neg('an item put with 0x161618 is soot; one put with a mid-dark green, 0x2f4a26, is not', clean, put(0x161618), put(0x2f4a26));
T.neg('a far impostor with vertex colours of 0x141a12 is soot; one of 0x3c5a34 (a conifer belt at range) is not', clean, far(0x141a12), far(0x3c5a34));
{
  const s = BIO.sootItems({ meshes: [put(0x2f4a26)] }), f = BIO.sootItems({ meshes: [far(0x141a12)] });
  const want = c => .2126 * c.r + .7152 * c.g + .0722 * c.b;
  T.ok('the reading is the linear luminance the shader multiplies (0x141a12 stored linear: ' + want(lin(0x141a12)).toFixed(4) + ')',
    s.length === 0 && f.length === 1 && Math.abs(f[0].lum - want(lin(0x141a12))) < 1e-4, JSON.stringify(f));
}
/* r128 takes the material's colour raw (no colour management): a material tinted 0x161618 draws at 8.6%, one of 0x040404 at 1.6% */
T.neg('a material colour is read as stored: 0x040404 is soot, 0x161618 is not', clean,
  new THREE.Mesh(new THREE.PlaneGeometry(1, 1), bio(new THREE.MeshLambertMaterial({ color: 0x040404 }))),
  new THREE.Mesh(new THREE.PlaneGeometry(1, 1), bio(new THREE.MeshLambertMaterial({ color: 0x161618 }))));
/* the brightest instance answers for the item: one black row among lit ones is a choice, not soot */
T.ok('an item with one near-black instance among lit ones passes (the brightest instance answers)', clean(put(0x050505, 0x6a8a50)));
/* what the guard never reads: a map, an emissive, a material that is not lit, a mesh that is not a biome item */
{
  const mapped = put(0x101010); mapped.material.map = new THREE.Texture();
  const glow = put(0x101010); glow.material.emissive = new THREE.Color(0x200000);
  const basic = new THREE.Mesh(new THREE.PlaneGeometry(1, 1), bio(new THREE.MeshBasicMaterial({ color: 0x000000 })));
  const plain = new THREE.Mesh(new THREE.PlaneGeometry(1, 1), new THREE.MeshLambertMaterial({ color: 0x000000 }));
  T.ok('a mapped, an emissive, an unlit and a non-biome mesh are never soot', [mapped, glow, basic, plain].every(clean));
}
/* DECLARED DARK (the owner, 2026-11-30): an item or bucket defined {dark: why} is a note under the bar, not a failure; the same
   item undeclared fails, and a declaration excuses only its own item. Drawn through BIO.def / BIO.bucket and the bake, as a kit does */
function baked(o) {
  const c2 = { console, Math, THREE }; c2.globalThis = c2; vm.createContext(c2);
  for (const f of ['core/rand/08-core-rand.js', 'core/space/20-core-space.js', 'core/biome/10-core-head.js', 'core/biome/20-core-kit.js', 'core/biome/30-core-foliage.js'])
    vm.runInContext(read(f) + (f.endsWith('10-core-head.js') ? '\nthis.BIO=BIO;' : ''), c2, { filename: f });
  const B = c2.BIO, scene = new THREE.Scene(); B.init({ THREE, scene, seed: 3, err: () => {} });
  const mat = () => { const m = new THREE.MeshLambertMaterial(); m.userData.bio = { kind: 'item', key: 'k' }; return m; };
  B.def('snag', new THREE.PlaneGeometry(1, 1), mat(), o.snag ? { dark: o.snag } : {});
  B.def('pod', new THREE.PlaneGeometry(1, 1), mat(), {});
  B.bucket('farx', B.farMat({}), o.far ? { dark: o.far } : {});
  B.put('snag', [0, 0, 0], null, 1, 0x1e1b18);
  B.put('pod', [3, 0, 0], null, 1, o.podHex == null ? 0x6a5a40 : o.podHex);
  B.tri('farx', [0, 0, 5], [1, 0, 5], [0, 1, 5], 0x141a12);
  B.bake();
  const so = B.sootItems({}), gc = B.guardChecks({}).find(c => /under soot/.test(c.name));
  return { so, gc, names: so.map(e => e.name), dark: so.dark.map(e => e.name + ':' + e.dark) };
}
T.neg('a charred snag (put with 0x1e1b18) fails undeclared and passes declared {dark: "charred"}', r => r.gc.ok, baked({ far: 'charred' }), baked({ snag: 'charred', far: 'charred' }));
{
  const r = baked({ snag: 'charred', far: 'charred' });
  T.ok('the declared items are reported as a note, "declared dark: charred", not a failure',
    r.gc.ok === true && r.so.length === 0 && /declared dark: .*biome:snag \(charred\)/.test(r.gc.detail) && r.dark.length === 2, r.gc.detail);
}
T.neg('a far bucket declared dark is a note; the same bucket undeclared fails', r => r.gc.ok, baked({ snag: 'charred' }), baked({ snag: 'charred', far: 'charred' }));
T.neg('a declaration does not hide another item: a sooty pod beside the declared snag still fails', r => r.gc.ok && r.names.indexOf('biome:pod') < 0,
  baked({ snag: 'charred', far: 'charred', podHex: 0x101010 }), baked({ snag: 'charred', far: 'charred' }));
{
  const r = baked({ snag: 'charred', far: 'charred', podHex: 0x101010 });
  T.ok('...and the failure names only the undeclared pod, the note only the declared ones', r.names.join() === 'biome:pod' && r.dark.every(d => /snag|farx/.test(d)), JSON.stringify([r.names, r.dark]));
}
/* the page's own negative is a real near-black item under this reading, and still fails */
{
  const gn = BIO.guardNegatives({}), n = gn.find(x => /0x161618/.test(x.name));
  T.ok('guardNegatives\' made-up sail (put with 0x161618) still fails the guard', n && n.failed === true, JSON.stringify(n));
}
T.done();
