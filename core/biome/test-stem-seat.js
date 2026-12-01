// node core/biome/test-stem-seat.js: a crown held by its stems seated on its wood at bake (BIO.SEAT, _seatStems in
// core/biome/20-core-kit.js, 2026-11-30), and the stem negative that has nothing to lift (BIO.guardNegatives).
// Stage 8's GPU verify failed 71 biome pages on "crowns held by their stems sit on their twigs": the audit's stem rule (2026-11-15,
// origin within .15 m of a structure) met kits that put a stem-held clump in its crown's volume or a share of its size off the wood
// (geyser's lodgepole needles a metre off the bole, abyssal-savannah's leaflets 1.3 m off their rods). The bake now seats each one in
// reach (.25 x size + .5, the reach the audit allowed a stem card before) on the nearest wood; one further off still fails. And 14 pages
// whose stem-held clumps all stand under 2 m listed a stem negative over none, which "failed" nothing (0 of 0).
require('../shader/06-core-khook.js');require('../shader/06b-core-kcolor.js');
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..');
const read = f => fs.readFileSync(path.join(ROOT, f), 'utf8');
const THREE = require(path.join(ROOT, 'kits', 'ancients', 'three.min.js'));

function page() {
  const ctx = { console, Math, THREE }; ctx.globalThis = ctx; vm.createContext(ctx);
  for (const f of ['core/rand/08-core-rand.js', 'core/space/20-core-space.js', 'core/biome/10-core-head.js', 'core/biome/20-core-kit.js', 'core/biome/30-core-foliage.js'])
    vm.runInContext(read(f) + (f.endsWith('10-core-head.js') ? '\nthis.BIO=BIO;' : ''), ctx, { filename: f });
  const BIO = ctx.BIO;
  BIO.init({ THREE, scene: new THREE.Scene(), seed: 3, err: () => {} });
  ctx.KMAT = { mode: 'lib', packed: (kit, slot) => slot === 'twig' ? { lib: 'card.spruce', plants: 9, anchor: 'center', stems: SPRIGS } : null,
    textures: () => ({ map: new THREE.Texture() }) };
  return BIO;
}
const SPRIGS = [{ cell: [0, 0, .33, .33], stem: [.02, .03], tip: [.3, .32], w: [-.1, .1] }];
const ground = () => 0, Q = new THREE.Quaternion();
/* a tree at (10, 10): a bole 0 to 8 m (r .4 to .3) and a bough out to (14, 8, 10) (r .2 to .1); stem-held clumps (size 1.5) at
   o.at ([x, y, z] each), and a bark bucket's quad standing at x 20 (o.bark: a clump o.bark m off it, 5 m up) */
function tree(o) {
  const BIO = page();
  if (o.seat === false) BIO.SEAT = null;
  const tm = BIO.leafMat(new THREE.DataTexture(new Uint8Array(4), 1, 1, THREE.RGBAFormat), 'twig', {});
  BIO.libSwap('k', { twig: tm });
  BIO.def('rod', new THREE.CylinderGeometry(.5, .5, 1, 6), new THREE.MeshLambertMaterial());
  BIO.def('twig', BIO.geo.clump(), tm);
  BIO.owner = [10, 10];
  BIO.beam('rod', [10, 0, 10], [10, 8, 10], .4, .3, 0x553311); BIO.beam('rod', [10, 8, 10], [14, 8, 10], .2, .1, 0x553311);
  for (const p of o.at || []) BIO.put('twig', p, Q, [1.5, 1.5, 1.5], 0x336622);
  if (o.bark != null) {
    const K = BIO.bucket('bark', new THREE.MeshLambertMaterial());
    const V = [[20, 3, 9], [20, 3, 11], [20, 7, 11], [20, 3, 9], [20, 7, 11], [20, 7, 9]];
    for (const v of V) { K.pos.push(v[0], v[1], v[2]); K.nor.push(1, 0, 0); K.uv.push(0, 0); K.col.push(1, 1, 1); K.k.push(null); } K.tris += 2;
    BIO.put('twig', [20 + o.bark, 5, 10], Q, [1.5, 1.5, 1.5], 0x336622);
  }
  if (o.wide) {   /* a whole tree's bark grown once and instanced (nwbay's variants): a post 0 to 8 m and two boughs at 8 m out along the
                     diagonals to (+-6, 8, +-6), one instance at (30, 0, 30); its box is 12 x 12, its axis's radius 6 (the inscribed circle) */
    const P = [], quad = (a, b, c, d) => P.push(...a, ...b, ...c, ...a, ...c, ...d);
    quad([-.3, 0, 0], [.3, 0, 0], [.3, 8, 0], [-.3, 8, 0]);
    for (const s of [1, -1]) quad([-.2 * s, 8, .2 * s], [6 * s - .2 * s, 8, 6 * s + .2 * s], [6 * s + .2 * s, 8, 6 * s - .2 * s], [.2 * s, 8, -.2 * s]);
    const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3));
    BIO.def('vbark', g, new THREE.MeshLambertMaterial());
    BIO.put('vbark', [30, 0, 30], Q, 1, 0x553311);
    for (const p of o.wide) BIO.put('twig', [30 + p[0], p[1], 30 + p[2]], Q, [1.5, 1.5, 1.5], 0x336622);
  }
  BIO.owner = null;
  BIO.bake();
  return BIO;
}
const clumps = BIO => { const out = []; BIO.host.scene.traverse(m => { if (m.isInstancedMesh && m.name === 'biome:twig') { const M = new THREE.Matrix4(), P = new THREE.Vector3();
  for (let i = 0; i < m.count; i++) { m.getMatrixAt(i, M); P.setFromMatrixPosition(M); out.push([P.x, P.y, P.z]); } } }); return out; };
const held = cfg => { const A = tree(cfg).attachAudit({ ground }); return A.stemmed > 0 && A.stemFloat === 0; };

// 1. a clump 0.5 m above its bough (0.33 m off the rod's surface) is seated on the rod at bake; unseated, the audit fails it
T.neg('a stem-held clump 0.5 m above its bough: the audit holds it only once the bake seats it', held, { at: [[11, 8.5, 10]], seat: false }, { at: [[11, 8.5, 10]] });
{
  const B = tree({ at: [[11, 8.5, 10]] }), p = clumps(B)[0], rr = .2;   /* the bough's radius as the audit reads a rod: its thicker end's */
  T.ok('...onto the rod\'s surface, straight down to it (x and z kept, y at the bough\'s top)', B.lastBake.seated === 1 &&
    Math.abs(p[0] - 11) < 1e-3 && Math.abs(p[2] - 10) < 1e-3 && Math.abs(p[1] - (8 + rr)) < .02, { seated: B.lastBake.seated, p, want: 8 + rr });
}
// 2. on a bucket's bark (triangles): a clump 0.6 m off the quad lands on it
T.neg('a stem-held clump 0.6 m off a bark bucket\'s face: held once seated on its nearest point', held, { bark: .6, seat: false }, { bark: .6 });
{ const p = clumps(tree({ bark: .6 })).find(q => q[0] > 15); T.ok('...at that point (x 20, y and z kept)', p && Math.abs(p[0] - 20) < 1e-3 && Math.abs(p[1] - 5) < 1e-3 && Math.abs(p[2] - 10) < 1e-3, p); }
// 3. a real misplacement still fails: 2 m above the bough is past the reach (.25 x 1.5 + .5 = 0.875 m) and stays where the kit put it
T.neg('a stem-held clump 2 m off its bough (past the reach) is not seated and still fails; one 0.1 m off is held', held, { at: [[11, 10, 10]] }, { at: [[11, 8.1, 10]] });
{ const B = tree({ at: [[11, 10, 10]] }); T.ok('...and the bake moved nothing', B.lastBake.seated === 0 && Math.abs(clumps(B)[0][1] - 10) < 1e-6, clumps(B)); }
// 4. a clump the audit lets stand (under 2 m, by the bole) is left where it is: a shrub is not pulled onto a trunk
{ const B = tree({ at: [[10.9, 1.2, 10]] }), p = clumps(B)[0];
  T.ok('a stem-held clump 1.2 m up beside the bole is not moved (the audit does not judge it)', B.lastBake.seated === 0 && Math.abs(p[0] - 10.9) < 1e-6 && Math.abs(p[1] - 1.2) < 1e-6, p); }
// 5. BIO.SEAT null: the old placement (the same clump stays 0.5 m up)
{ const B = tree({ at: [[11, 8.5, 10]], seat: false }); T.ok('BIO.SEAT = null keeps the kit\'s placement', !B.lastBake.seated && Math.abs(clumps(B)[0][1] - 8.5) < 1e-6, clumps(B)); }
// 6. BIO.triNearest: the point BIO.triDist measures to
{ const BIO = page(), a = { x: 0, y: 0, z: 0 }, b = { x: 4, y: 0, z: 0 }, c = { x: 0, y: 0, z: 4 }, q = BIO.triNearest(1, 3, 1, a, b, c, {}), e = BIO.triNearest(6, 1, -2, a, b, c, {});   /* own outs: the default is one scratch */
  T.ok('triNearest: over the face, the foot of the drop; past a corner, the corner; triDist is the distance to it',
    Math.abs(q.x - 1) + Math.abs(q.y) + Math.abs(q.z - 1) < 1e-9 && e.x === 4 && e.y === 0 && e.z === 0 && Math.abs(BIO.triDist(1, 3, 1, a, b, c) - 3) < 1e-9, [q, e]); }

// 6b. a WIDE instance (a variant's whole bark, 2026-12-01: k-guilin's borrowed prism gums): a crown on a bough's tip past the circle its
// axis and radius cover is held by the bough's triangles and left where it is; one past that circle by no bough still fails and is not
// pulled in onto the circle
T.neg('a stem-held crown on a wide instance\'s bough tip past its inscribed circle is held (its triangles); one at a box corner with no bough is not',
  held, { wide: [[5.5, 8.05, -5.5]] }, { wide: [[5.5, 8.05, 5.5]] });
{ const B = tree({ wide: [[5.5, 8.05, 5.5], [6.3, 8, 0]] }), c = clumps(B);
  T.ok('...the bake moves neither: the tip\'s crown is on its wood, and the one 0.3 m past the circle with no bough near is not pulled onto the circle',
    B.lastBake.seated === 0 && Math.abs(c[0][0] - 35.5) < 1e-6 && Math.abs(c[1][0] - 36.3) < 1e-6 && Math.abs(c[1][1] - 8) < 1e-6, { seated: B.lastBake.seated, c }); }

// 7. the stem negative: listed (and failing as it must) where a stem-held clump stands 2 m up; not listed over nothing to lift
const stemNeg = B => B.guardNegatives({ ground }).find(n => /stem-held clump lifted/.test(n.name));
const stemCheck = B => B.guardChecks({ ground }).find(c => /stems sit on their twigs/.test(c.name));
{ const B = tree({ at: [[11, 8.1, 10]] }), n = stemNeg(B);
  T.ok('a page with a held stem clump lists the stem negative, and it fails as it must', n && n.failed === true, n); }
{ const B = tree({ at: [[10.9, 1.2, 10], [12, .8, 10]] }), n = stemNeg(B);
  T.ok('a page whose stem-held clumps all stand under 2 m lists neither the stem check nor its negative (nothing to lift; it was "0 of 0 miss", PASSED A BROKEN INPUT)',
    !n && !stemCheck(B), n);
  const A = B.attachAudit({ ground, offset: [0, 6, 0] });
  T.ok('...though lifted 6 m they count (the 6 m negative\'s own audit, which made the stem negative vacuous)', A.stemmed === 2, A.stemmed); }
T.neg('the stem negative fails on clumps lifted off their twig, not on clumps still held (the inside of a bole)', B => { const n = stemNeg(B); return !!n && n.failed === true; },
  tree({ at: [[10, 5, 10]] }), tree({ at: [[11, 8.1, 10]] }));
T.done();
