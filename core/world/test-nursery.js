// core/world/test-nursery.js: the nursery's harvest (84-world-nursery.js) merges what a kit wrote into one triangle list per
// material. Since B4 (2026-11-23, core/biome BIO.INDEX_ITEMS on by default) an item's geometry is welded and indexed; read as
// a vertex list, a card or a trunk became shards (and its exported glTF a non-indexed mesh whose vertex count is no multiple
// of 3, which Godot refuses: Stage 8 step 24, world-pinnacle and world-oidong-highrift's places). Each check has a negative.
//   node core/world/test-nursery.js
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..');
const T = require(path.join(ROOT, 'tools', 'ktest.js'))(__filename);
const THREE = require(path.join(ROOT, 'kits', 'ancients', 'three.min.js'));
const SRC = fs.readFileSync(path.join(__dirname, '84-world-nursery.js'), 'utf8');
// the harvest, lifted by its own text: from its scratch vectors to its return
const a = SRC.indexOf('const _m=new THREE.Matrix4()'), b = SRC.indexOf('return{parts,tris,top:y1,radius:r};}', a);
T.ok('84 holds the harvest this test lifts', a >= 0 && b > a, [a, b]);
const HARVEST = SRC.slice(a, b + 'return{parts,tris,top:y1,radius:r};}'.length);
// the fault: the harvest before the fix, reading an item's vertex list as if it were the triangle list
const FIXED_LOOP = HARVEST.match(/const IX=geo\.index\?[^;]*;/), OLD = FIXED_LOOP ? HARVEST.replace(FIXED_LOOP[0], '')
  .replace('for(let q=0;q<nk;q++){const k=IX?IX[q]:q;', 'for(let k=0;k<nv;k++){') : null;
T.ok('the fault is the harvest with its index read taken out', !!OLD && OLD !== HARVEST && OLD.indexOf('IX') < 0);

const F32 = function () { this.a = new Float32Array(0); };
// one kit, one item: two instances of a welded, indexed plane (2 x 1 segments: 6 vertices, 4 triangles), no buckets
function kit(indexed) {
  let g = new THREE.PlaneGeometry(2, 1, 2, 1);
  if (!indexed) g = g.toNonIndexed();
  const mat = new THREE.MeshLambertMaterial();
  const m = new Float32Array(32), c = new Float32Array([1, 1, 1, 1, 1, 1]);
  new THREE.Matrix4().makeTranslation(10, 0, 0).toArray(m, 0);
  new THREE.Matrix4().makeRotationY(Math.PI / 2).setPosition(-5, 2, 3).toArray(m, 16);
  return { g, kit: { order: ['p'], defs: { p: { geo: g, mat, attrs: null } }, buckets: {},
    items: { p: { count: 2, m: { a: m }, c: { a: c }, n: { a: new Float32Array(6) }, c2: { a: new Float32Array(6) }, x: {}, k: [] } } }, m };
}
// the triangles the page draws, as corner positions: the kit's geometry expanded through its index, placed by each instance
function drawn(g, m) {
  const P = g.attributes.position, I = g.index, n = I ? I.count : P.count, out = [], M = new THREE.Matrix4(), v = new THREE.Vector3();
  for (let i = 0; i < 2; i++) { M.fromArray(m, i * 16); for (let q = 0; q < n; q++) { const k = I ? I.getX(q) : q; v.fromBufferAttribute(P, k).applyMatrix4(M); out.push(v.x, v.y, v.z); } }
  return out;
}
function run(src, indexed) {
  const K = kit(indexed), ctx = vm.createContext({ THREE, Math, BIO: { kits: { k: K.kit }, F32 }, ST: { skipped: {} },
    worldMat: m => { const w = new THREE.MeshLambertMaterial(); w.userData.kind = 'plain'; return w; } });
  vm.runInContext(src + '\nthis.harvest=harvest;', ctx, { filename: '84-harvest' });
  const H = ctx.harvest('k', 0, 0, false), g = H.parts[0].geo, P = g.attributes.position.array, W = drawn(K.g, K.m);
  let worst = 0; if (P.length === W.length) for (let i = 0; i < P.length; i++) worst = Math.max(worst, Math.abs(P[i] - W[i]));
  return { n: g.attributes.position.count, tris: H.tris, want: W.length / 3, worst, same: P.length === W.length && worst < 1e-5 };
}
const good = run(HARVEST, true);
T.ok('a welded item merges as its triangles: ' + good.n + ' corners (' + good.tris + ' triangles) for 2 x 4 triangles, every corner where the page draws it',
  good.same && good.n === 24 && good.tris === 8 && good.n % 3 === 0, JSON.stringify(good));
const soup = run(HARVEST, false);
T.ok('a triangle-soup item (INDEX_ITEMS off) merges as before', soup.same && soup.n === 24, JSON.stringify(soup));
T.neg('negative: the harvest reading the vertex list gives 12 corners for 8 triangles, not the drawn ones',
  src => run(src, true).same, OLD, HARVEST);
// THE NURSERY'S KEEP-CLEAR LIST (45-world-host.js nursery/world). Every prototype grows at the stage's origin. A floor
// patch's rocks were kept in the one list and blocked the next tree's boughs and crowns there (the Xanadu library's bare
// and floating crowns, 2026-12-07). Each grow now starts on an empty list, and world() hands the world's own list back.
{
  const HS = fs.readFileSync(path.join(__dirname, '45-world-host.js'), 'utf8');
  const i0 = HS.indexOf(' nursery(profile,origin){'), i1 = HS.indexOf(' fieldSource(', i0);
  T.ok('45 holds the nursery and world() this test lifts', i0 >= 0 && i1 > i0, [i0, i1]);
  const METHODS = HS.slice(i0, i1);
  const host = fixed => {
    const body = fixed ? METHODS : METHODS.replace(/\n\s*if\(!OBS\.held\)[^\n]*\},/, '},').replace(/\n\s*if\(OBS\.held\)[^\n]*\}\},/, '},');
    const ctx = vm.createContext({ BIO: { host: { obstacles: [] } } });
    vm.runInContext('var lx=0;const SRC={};const OBS={held:false,world:null};var H={' + body + '};', ctx);
    return ctx;
  };
  // a floor patch drops a rock at the origin, then a tree asks there; then the world asks for its own list
  const run = fixed => {
    const ctx = host(fixed), B = ctx.BIO, worldList = B.host.obstacles;
    worldList.push({ x: 900, z: 900, r: 4 });
    vm.runInContext('H.nursery({},[0,0])', ctx); B.host.obstacles.push({ x: 0, z: 0, r: 3 }); vm.runInContext('H.world()', ctx);
    vm.runInContext('H.nursery({},[0,0])', ctx);
    const treeSees = B.host.obstacles.filter(q => Math.hypot(q.x, q.z) < 10).length;
    vm.runInContext('H.world()', ctx);
    return { treeSees, worldBack: B.host.obstacles === worldList, worldLen: worldList.length };
  };
  const good = run(true);
  T.neg('a tree grows on an empty keep-clear list: the patch before it leaves no rock at the origin',
    r => r.treeSees === 0, run(false), good);
  T.ok('world() hands the world its own list back, untouched by the nursery', good.worldBack && good.worldLen === 1, JSON.stringify(good));
}
T.done();
