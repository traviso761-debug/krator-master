#!/usr/bin/env node
/* kits/qiblai/tests/test-cut.js: the block cutter (src/89q5s-qb-shells.js qnIxCut; tools/asbuilt/FIX-PLANS.md plan 1, M1).
   A building's mass is one instance of an InstancedMesh (the kit's qnCube through kbake) with a planned interior inside it; a
   door of the plan on an exterior wall must come out through the block. The test stands a 6 x 4 x 6 m block, the kit's door
   plate in front of its face and a far instance, plans one street door on the face, posed and turned, and checks: the block is
   hidden and redrawn with the doorway's rectangle cut out (a ray through the door is clear, rays beside, above and below are
   not), its area is the box's less the doorway, no face is flipped; the plate is hidden; the far instance is kept; a second
   call cuts nothing; a skipped door is left whole. Negatives (fault and fix): a block whose door is not cut is caught.
     node kits/qiblai/tests/test-cut.js */
'use strict';
const fs = require('fs'), path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
global.THREE = require(path.join(ROOT, 'kits', 'ancients', 'three.min.js'));
global.window = {};
const src = fs.readFileSync(path.join(__dirname, '..', 'src', '89q5s-qb-shells.js'), 'utf8');
const cutter = src.slice(src.indexOf('const QB_CUT='));

/* a fresh page: the cutter's own state, a scene with the block, the plate and a far instance, posed at (x, z) turned ry */
function page(x, z, ry) {
  global.scene = new THREE.Scene();
  const f = new Function('THREE', 'scene', 'window', cutter + ';return {qnIxCut, qnIxExcavate, QB_CUT};');
  const K = f(THREE, global.scene, global.window);
  const box = new THREE.BoxGeometry(1, 1, 1); box.translate(0, .5, 0);
  const im = new THREE.InstancedMesh(box, new THREE.MeshStandardMaterial(), 3), M = new THREE.Matrix4();
  const q = new THREE.Quaternion().setFromAxisAngle(new THREE.Vector3(0, 1, 0), ry), at = (u, y, v) => new THREE.Vector3(u, y, v).applyAxisAngle(new THREE.Vector3(0, 1, 0), ry).add(new THREE.Vector3(x, 0, z));
  M.compose(at(0, -.5, 0), q, new THREE.Vector3(6, 4, 6)); im.setMatrixAt(0, M);
  M.compose(at(0, 0, 3.05), q, new THREE.Vector3(1, 2.2, .1)); im.setMatrixAt(1, M);
  M.compose(at(10, 0, 0), q, new THREE.Vector3(1, 1, 1)); im.setMatrixAt(2, M);
  const chunk = new THREE.Group(); chunk.name = 'chunk:0,0'; chunk.add(im); global.scene.add(chunk);
  const g = new THREE.Group(); g.name = 'interior:t'; g.position.set(x, 0, z); g.rotation.y = ry; global.scene.add(g);
  const plan = {walls: [{kind: 'exterior', a: [-2.7, 2.7], b: [2.7, 2.7], out: [0, 1], y: 0, openings: [{u: 2.7, w: 1.1, y0: 0, y1: 2.2, door: 't.street.0'}]}]};
  return {K, im, chunk, g, T: {plan}, at};
}
const hidden = (im, i) => { const m = new THREE.Matrix4(); im.getMatrixAt(i, m); return m.elements[0] === 0 && m.elements[5] === 0; };
/* the first thing a ray from (u, y, 2) out along the door's normal meets in the cut mesh, in metres from the wall line, or null */
function ray(P, mesh, u, y) {
  if (!mesh) return null; P.g.updateMatrixWorld(true); mesh.updateMatrixWorld(true);
  const o = P.at(u, y, 2), d = P.at(0, 0, 1).sub(P.at(0, 0, 0)).normalize(), rc = new THREE.Raycaster(o, d, 0, 5);
  const side = mesh.material.side; mesh.material.side = THREE.DoubleSide; const h = rc.intersectObject(mesh); mesh.material.side = side;
  return h.length ? Math.round(h[0].distance * 1000) / 1000 : null;
}

for (const [x, z, ry] of [[0, 0, 0], [37.5, -12, 0.7], [-80, 200, Math.PI]]) {
  const P = page(x, z, ry), r = P.K.qnIxCut(P.T, P.g), cut = P.chunk.children.find(c => c.userData.qbCut);
  const tag = ' (at ' + x + ', ' + z + ', turned ' + ry + ')';
  T.ok('one door, the plate hidden, the block cut' + tag, r.doors === 1 && r.hidden === 1 && r.cut === 1, JSON.stringify(r));
  T.ok('the block instance hidden, the plate hidden, the far one kept' + tag, hidden(P.im, 0) && hidden(P.im, 1) && !hidden(P.im, 2));
  T.ok('a ray through the doorway is clear' + tag, ray(P, cut, 0, 1) === null, 'met ' + ray(P, cut, 0, 1));
  T.ok('rays beside, above and below the doorway meet the face 1 m out' + tag,
    [[1, 1], [-1, 1], [0, 2.5], [0, -.3]].every(([u, y]) => Math.abs(ray(P, cut, u, y) - 1) < 1e-3));
  let area = 0, flipped = 0; const Pa = cut.geometry.attributes.position, Na = cut.geometry.attributes.normal, e1 = new THREE.Vector3(), e2 = new THREE.Vector3();
  for (let i = 0; i < Pa.count; i += 3) {
    const v = [0, 1, 2].map(j => new THREE.Vector3().fromBufferAttribute(Pa, i + j)), f = e1.subVectors(v[1], v[0]).cross(e2.subVectors(v[2], v[0]));
    area += f.length() / 2; if (f.dot(new THREE.Vector3().fromBufferAttribute(Na, i)) < 0) flipped++;
  }
  T.ok('the redrawn block is the box less the doorway' + tag, Math.abs(area - (6 * 6 * 2 + 6 * 4 * 4 - 1.1 * 2.2)) < 1e-3, 'area ' + area);
  T.ok('no face of the redrawn block is flipped' + tag, flipped === 0, flipped + ' flipped');
  const again = P.K.qnIxCut(P.T, P.g);
  T.ok('a second call cuts nothing' + tag, again.doors === 0 && again.cut === 0 && P.chunk.children.filter(c => c.userData.qbCut).length === 1);
}
{
  const P = page(0, 0, 0), r = P.K.qnIxCut(P.T, P.g, {skip: op => /\.street\./.test(String(op.door))});
  T.ok('a skipped door (a shut leaf into the rock) is left whole', r.doors === 0 && !hidden(P.im, 0) && !hidden(P.im, 1));
}
/* one block under two buildings (FE's Lip Range: four houses on one block): the second building's call cuts the first one's
   redrawn mesh again, so both doorways are open in the one mesh that is left */
{
  const P = page(0, 0, 0); P.K.qnIxCut(P.T, P.g);
  const g2 = new THREE.Group(); g2.name = 'interior:t2'; global.scene.add(g2);
  const T2 = {plan: {walls: [{kind: 'exterior', a: [2.7, -2.7], b: [-2.7, -2.7], out: [0, -1], y: 0, openings: [{u: 2.7, w: 1.1, y0: 0, y1: 2.2, door: 't2.street.0'}]}]}};
  const r = P.K.qnIxCut(T2, g2), cuts = P.chunk.children.filter(c => c.userData.qbCut), cut = cuts[0];
  const back = (u, y) => { cut.updateMatrixWorld(true); const rc = new THREE.Raycaster(new THREE.Vector3(u, y, -2), new THREE.Vector3(0, 0, -1), 0, 5);
    const side = cut.material.side; cut.material.side = THREE.DoubleSide; const h = rc.intersectObject(cut); cut.material.side = side; return h.length ? Math.round(h[0].distance * 1000) / 1000 : null; };
  T.ok('the second building cuts the first one\'s redrawn block', r.doors === 1 && r.cut === 1 && cuts.length === 1, JSON.stringify(r) + ', ' + cuts.length + ' cut meshes');
  T.ok('both doorways are open in the block left', ray(P, cut, 0, 1) === null && back(0, 1) === null && Math.abs(back(1, 1) - 1) < 1e-3, 'front ' + ray(P, cut, 0, 1) + ', back ' + back(0, 1) + ', beside ' + back(1, 1));
  let area = 0; const Pa = cut.geometry.attributes.position, e1 = new THREE.Vector3(), e2 = new THREE.Vector3();
  for (let i = 0; i < Pa.count; i += 3) { const v = [0, 1, 2].map(j => new THREE.Vector3().fromBufferAttribute(Pa, i + j)); area += e1.subVectors(v[1], v[0]).cross(e2.subVectors(v[2], v[0])).length() / 2; }
  T.ok('the block left is the box less both doorways', Math.abs(area - (6 * 6 * 2 + 6 * 4 * 4 - 2 * 1.1 * 2.2)) < 1e-3, 'area ' + area);
}
/* the count for the verify harness (globalThis.KDOORCUT.qiblai, plan 3 K1): a door cut clean is counted cut; a wall turned
   across the doorway (its faces not parallel to the door, which the cutter leaves) is counted uncut, with why */
{
  const P = page(0, 0, 0), K0 = Object.assign({}, P.K.QB_CUT.doors); P.K.qnIxCut(P.T, P.g); const K1 = P.K.QB_CUT.doors;
  T.ok('a door cut clean is counted planned and cut', K1.planned === K0.planned + 1 && K1.cut === K0.cut + 1 && K1.uncut === 0, JSON.stringify(K1));
  T.ok('the count is the one the harness reads', global.KDOORCUT && global.KDOORCUT.qiblai === K1);
  const Q = page(0, 0, 0), wall = new THREE.BoxGeometry(.1, 2, 1); wall.translate(0, 1, 3.6);
  const wm = new THREE.InstancedMesh(wall, new THREE.MeshStandardMaterial(), 1); wm.setMatrixAt(0, new THREE.Matrix4()); wm.name = 'cross wall'; Q.chunk.add(wm);
  const r = Q.K.qnIxCut(Q.T, Q.g), KQ = Q.K.QB_CUT.doors;
  T.ok('a wall across the doorway is counted uncut, named', r.uncut === 1 && KQ.uncut === 1 && /cross wall #0/.test(KQ.first[0].why), JSON.stringify(KQ));
}
/* the ground dug out of the shell (qnIxExcavate; plan 1, M3): a 40 m plane rising 0.2 m a metre to the east, 2 m over the floor at the shell's middle, through a 6 x 6 m
   shell whose floor is at 0, the building turned and placed; what stands over the shell above its floor goes, the rest stays */
function groundArea(scene, inShell) {
  let a = 0, over = 0; const e1 = new THREE.Vector3(), e2 = new THREE.Vector3();
  scene.traverse(m => { if (!m.isMesh || !m.userData.isGround) return; m.updateMatrixWorld(true); const g = m.geometry, P = g.attributes.position, I = g.index, n = (I ? I.count : P.count) / 3;
    for (let t = 0; t < n; t++) { const v = [0, 1, 2].map(j => new THREE.Vector3().fromBufferAttribute(P, I ? I.getX(t * 3 + j) : t * 3 + j).applyMatrix4(m.matrixWorld));
      const ar = e1.subVectors(v[1], v[0]).cross(e2.subVectors(v[2], v[0])).length() / 2; a += ar;
      const c = v[0].clone().add(v[1]).add(v[2]).divideScalar(3); if (ar > 1e-9 && inShell(c)) over += ar; } });
  return {a, over};
}
for (const [x, z, ry] of [[0, 0, 0], [13.3, -4.1, 0.45]]) {
  const P = page(x, z, ry), tag = ' (at ' + x + ', ' + z + ', turned ' + ry + ')';
  const geo = new THREE.PlaneGeometry(40, 40, 10, 10); geo.rotateX(-Math.PI / 2); const pp = geo.attributes.position;
  for (let i = 0; i < pp.count; i++) pp.setY(i, 2 + .2 * pp.getX(i)); geo.computeVertexNormals();
  const gm = new THREE.Mesh(geo, new THREE.MeshStandardMaterial()); gm.userData.isGround = true; gm.position.set(x + 1, 0, z - 2); gm.name = 'terrain'; global.scene.add(gm);
  P.T.shell = {x: 0, y: 0, z: 0, w: 6, d: 6, ry: 0};
  const loc = q => { const d = q.clone().sub(new THREE.Vector3(x, 0, z)).applyAxisAngle(new THREE.Vector3(0, 1, 0), -ry); return d; };
  const inShell = q => { const d = loc(q); return Math.abs(d.x) < 2.9 && Math.abs(d.z) < 2.9 && q.y > 0.05; };
  const before = groundArea(global.scene, inShell), r = P.K.qnIxExcavate(P.T, P.g, {name: 'test'}), after = groundArea(global.scene, inShell);
  T.ok('the ground in the shell over its floor was there' + tag, before.over > 5, JSON.stringify(before));
  T.ok('triangles dug and redrawn in one mesh' + tag, r.tris > 0 && r.meshes === 1, JSON.stringify(r));
  T.ok('no ground left in the shell over its floor' + tag, after.over < 1e-6, 'left ' + after.over);
  /* the plane's area less the part cut: the shell's plan 5 cm in (all of it over the floor here) on the plane's slope */
  const want = 5.9 * 5.9 * Math.sqrt(1 + .04);
  T.ok('the ground outside the shell is all still drawn' + tag, Math.abs(before.a - after.a - want) < 1e-3, before.a + ' -> ' + after.a + ', want ' + want + ' cut');
  const again = P.K.qnIxExcavate(P.T, P.g);
  T.ok('a second dig cuts nothing' + tag, again.tris === 0, JSON.stringify(again));
}
{ /* the floor across the slope: only the part over the floor goes (u over 1.1 m: the plane 0.2 (u - 1) over the floor's 0.02) */
  const P = page(0, 0, 0), geo = new THREE.PlaneGeometry(40, 40, 10, 10); geo.rotateX(-Math.PI / 2); const pp = geo.attributes.position;
  for (let i = 0; i < pp.count; i++) pp.setY(i, .2 * pp.getX(i)); geo.computeVertexNormals();
  const gm = new THREE.Mesh(geo, new THREE.MeshStandardMaterial()); gm.userData.isGround = true; gm.position.set(1, 0, -2); global.scene.add(gm);
  P.T.shell = {x: 0, y: 0, z: 0, w: 6, d: 6, ry: 0};
  const before = groundArea(global.scene, () => false); P.K.qnIxExcavate(P.T, P.g); const after = groundArea(global.scene, () => false), want = 1.85 * 5.9 * Math.sqrt(1.04);
  T.ok('a slope through the floor loses only what stands over it', Math.abs(before.a - after.a - want) < 1e-3, (before.a - after.a) + ' cut, want ' + want);
}
/* the check: a page whose block still stands at the door */
const uncut = P => { const cut = P.chunk.children.find(c => c.userData.qbCut); return hidden(P.im, 0) && cut && ray(P, cut, 0, 1) === null; };
T.neg('a block left whole at a planned door is caught', P => { if (!uncut(P)) throw new Error('the door runs into the block'); return true; },
  page(0, 0, 0), (() => { const P = page(0, 0, 0); P.K.qnIxCut(P.T, P.g); return P; })());
T.done();
