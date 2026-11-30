// node core/biome/test-pack-guard.js: the pack guard (BIO.packUnsampled, core/biome/20-core-kit.js; Stage 8 B4, T29d) sees a library
// map wherever a live material takes it: on a material property or a ShaderMaterial uniform (as it did), in the uniforms a hook hands
// the shader in onBeforeCompile (the renderer keeps them: a ground's uDetail, KGROUND's uKG0..), in KGROUND's list of its layers
// (mat.userData.sampled, which also covers its texture array) and on a canvas composed from the pack's images (image.__ksrc: the
// verify harness's CANVAS_SRC_HOOK_JS, tools/harness.py). Until 2026-11-30 it saw only the first, and 214 pages failed on grounds,
// ground details and cut cards they draw. A family nothing takes still fails.
require('../shader/06-core-khook.js');require('../shader/06b-core-kcolor.js');
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..');
const read = f => fs.readFileSync(path.join(ROOT, f), 'utf8');
const THREE = require(path.join(ROOT, 'kits', 'ancients', 'three.min.js'));

const ctx = { console, Math, THREE }; ctx.globalThis = ctx; vm.createContext(ctx);
for (const f of ['core/shader/06-core-khook.js', 'core/rand/08-core-rand.js', 'core/space/20-core-space.js', 'core/biome/10-core-head.js',
  'core/biome/20-core-kit.js', 'core/terrain/43-core-ground.js'])
  vm.runInContext(read(f) + (f.endsWith('10-core-head.js') ? '\nthis.BIO=BIO;' : ''), ctx, { filename: f });
const BIO = ctx.BIO, KGROUND = ctx.KGROUND;
BIO.init({ THREE, scene: new THREE.Scene(), seed: 3, err: () => {} });

/* the pack as KMAT.packs holds it: a served file by its path, an inlined one as a data URL */
const URL = 'http://127.0.0.1:8000/biomes/kit/dist/', D = c => 'data:image/webp;base64,' + c;
const pack = () => ({ kit: { bark: { lib: 'bark.x', map: 'tex/kit.bark.albedo.webp' }, detail: { lib: 'ground.y', map: D('DDDD') },
  layer: { lib: 'ground.z', map: 'tex/kit.layer.albedo.webp' }, arr: { lib: 'ground.w', map: D('AAAA') }, bloom: { lib: 'leaf.bloom', map: D('BBBB') } } });
const tex = src => new THREE.Texture({ src });
const mesh = mt => new THREE.Mesh(new THREE.PlaneGeometry(1, 1), mt);
/* the renderer's half: r128 keeps the uniforms onBeforeCompile was handed (renderer.properties.get(material).uniforms) */
function renderer(meshes) { const P = new Map();
  for (const m of meshes) { const mt = m.material, sh = { uniforms: {}, vertexShader: '#include <common>\nvoid main() {\n#include <project_vertex>\n}',
    fragmentShader: '#include <common>\nvoid main() {\n#include <map_fragment>\n/*KGROUND*/\n#include <aomap_fragment>\n}' };
    if (mt.onBeforeCompile) mt.onBeforeCompile(sh, { capabilities: { isWebGL2: true } }); P.set(mt, { uniforms: sh.uniforms }); }
  return { properties: { get: mt => P.get(mt) || {} } }; }
function scene() {
  const bark = mesh(new THREE.MeshLambertMaterial({ map: tex(URL + 'tex/kit.bark.albedo.webp') }));
  const ground = mesh(new THREE.MeshStandardMaterial()), dt = tex(D('DDDD'));
  ground.material.onBeforeCompile = sh => { sh.uniforms.uDetail = { value: dt }; };   /* a host's own ground detail */
  const kg = mesh(new THREE.MeshStandardMaterial());
  KGROUND.hook(kg.material, { layers: [{ map: tex(URL + 'tex/kit.layer.albedo.webp'), k: 1, w: '1.0', name: 'layer' }] });
  const ka = mesh(new THREE.MeshStandardMaterial());   /* the layers in one texture array: no document here, so the array is a stand-in */
  KGROUND.hook(ka.material, { layers: [{ map: tex(D('AAAA')), k: 1, w: '1.0', name: 'arr' }], array: true });
  const cv = { width: 256, height: 256, __ksrc: [D('BBBB')] };   /* a cell cut from a sheet into a canvas */
  const card = mesh(new THREE.MeshLambertMaterial({ map: new THREE.CanvasTexture(cv) }));
  return [bark, ground, kg, ka, card]; }
const names = r => r.map(e => e.build + '/' + e.fam).sort();

{
  const M = scene(), R = renderer(M);
  const now = BIO.packUnsampled({ packs: pack(), meshes: M, renderer: R });
  T.ok('every family a live material takes is sampled: by its map, in onBeforeCompile, by KGROUND (plain and array), on a composed canvas',
    now.length === 0, names(now));
  const blind = BIO.packUnsampled({ packs: pack(), meshes: M.map(m => { const c = mesh(m.material.clone()); c.material.onBeforeCompile = null;
    if (c.material.map && c.material.map.isCanvasTexture) c.material.map = new THREE.CanvasTexture({ width: 256, height: 256 }); return c; }) });
  T.ok('...the guard as it was (no renderer, no hook list, no canvas sources) names the four it could not see',
    names(blind).join() === 'kit/arr,kit/bloom,kit/detail,kit/layer', names(blind));
  T.ok('KGROUND.hook lists its layers\' maps on mat.userData.sampled, not enumerable (no export or clone carries them)',
    M[2].material.userData.sampled.length === 1 && Object.keys(M[2].material.userData).indexOf('sampled') < 0 &&
    !('sampled' in JSON.parse(JSON.stringify(M[2].material.userData))), Object.keys(M[2].material.userData));
  T.ok('...the array path lists them too (its texture keeps no source)', M[3].material.userData.sampled.length === 1 && !!M[3].material.userData.kgroundArray);
  const again = new THREE.MeshStandardMaterial(), L = { map: tex(D('EEEE')), k: 1, w: '1.0' };
  KGROUND.hook(again, { layers: [L] }); KGROUND.hook(again, { layers: [L], key: 'b' });
  T.ok('a second hook on the same material keeps the one list, no map twice', again.userData.sampled.length === 1, again.userData.sampled.length);
}

/* the negative: a family truly packed for nothing (no material, uniform, hook or canvas takes it) still fails, beside the ones it sees */
T.neg('a family nothing samples is still named, every other way of sampling in place',
  P => { const M = scene(); const r = BIO.packUnsampled({ packs: P, meshes: M, renderer: renderer(M) }); if (r.length) throw new Error(names(r).join()); return true; },
  Object.assign(pack(), { kit: Object.assign(pack().kit, { waste: { lib: 'rock.columns', map: 'tex/kit.waste.albedo.webp' } }) }), pack());
T.neg('a canvas composed from another image does not vouch for the family',
  src => { const M = scene(); M[4].material.map.image.__ksrc = [src]; const r = BIO.packUnsampled({ packs: pack(), meshes: M, renderer: renderer(M) });
    if (r.length) throw new Error(names(r).join()); return true; }, D('CCCC'), D('BBBB'));
{
  const r = BIO.guardNegatives({}).find(n => /nothing samples/.test(n.name));
  T.ok('guardNegatives\' made-up unsampled family fails as it must', r && r.failed === true, r);
}
{
  /* under the verify harness the guard is judged last of its universal asserts, after the views (tools/harness.py PACKED_JS) */
  const has = o => BIO.guardChecks(o || {}).some(c => /packed texture family/.test(c.name));
  const before = has(); ctx.window = ctx; ctx.__kpackLater = 1;
  const later = has(), now = has({ packNow: true });
  delete ctx.window; delete ctx.__kpackLater;
  T.ok('guardChecks leaves the pack guard to the harness (window.__kpackLater) and keeps it elsewhere or when asked (packNow)', before && !later && now, [before, later, now]);
}
T.done();
