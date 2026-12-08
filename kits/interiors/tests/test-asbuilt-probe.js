/* kits/interiors/tests/test-asbuilt-probe.js: the as-built tool's own regression fixtures (tools/asbuilt/FIX-PLANS.md plan 3, N7).
   The probe (tools/asbuilt/probe.js) runs here in node on three.js r128 (kits/ancients/three.min.js) over small scenes built
   for each false reading the tool once made, so a change to the probe or an adapter that brings one back fails here, not
   on a 25-minute page:
     - a shut door leaf in a cut gap read as a wall ("not opened"): by name, and the kit's unnamed instanced leaf (KIT.defs vDoorLeaf);
     - a slab on the kit's shared unit box taken for a leaf (Erewhon's floors: 1,945 pieces "over a void");
     - furniture known only by its own userData.kind under an interior group (Voth's Palace batches indexed as walls);
     - the vassal palaces' unnamed instanced leaves (KIT.meshes vDoorLeaf.<style>, Talia's 80 doors "not opened");
     - a stair's planner id matched by its end against an instance's prefixed room ids (Iziz-lineage pages);
     - the index's memory: a merged mesh whose bounds span the region keeps only what is inside, and its arrays start at
       no more than 1<<20 triangles however many the mesh holds (Voth's index ran the browser out of memory three times).
   Run: node kits/interiors/tests/test-asbuilt-probe.js */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.resolve(__dirname, '../../..');

globalThis.window = globalThis;
vm.runInThisContext(fs.readFileSync(path.join(ROOT, 'kits/ancients/three.min.js'), 'utf8'), {filename: 'three.min.js'});
const THREE = globalThis.THREE;
const PROBE = fs.readFileSync(path.join(ROOT, 'tools/asbuilt/probe.js'), 'utf8');
const ADAPTER = f => fs.readFileSync(path.join(ROOT, 'tools/asbuilt/adapters', f), 'utf8');

const MAT = new THREE.MeshStandardMaterial();
/* a box mesh over [x0,x1] x [y0,y1] x [z0,z1] */
function box(x0, x1, y0, y1, z0, z1, name) {
  const m = new THREE.Mesh(new THREE.BoxGeometry(x1 - x0, y1 - y0, z1 - z0), MAT);
  m.position.set((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2); m.name = name || 'wall'; return m;
}
/* the matrix that turns the unit box into [x0,x1] x [y0,y1] x [z0,z1] */
function boxMatrix(x0, x1, y0, y1, z0, z1) {
  return new THREE.Matrix4().compose(new THREE.Vector3((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), new THREE.Quaternion(),
    new THREE.Vector3(x1 - x0, y1 - y0, z1 - z0));
}

/* a 4 x 4 m room at y 0, 3 m high, walls 0.2 m thick outside it, a 1 m door gap in the +x wall (z 1.5 to 2.5, 2.2 m high);
   opt.leaf: a mesh to stand in the gap; opt.floor: a floor mesh in place of the box slab; opt.pieces: the room's pieces */
function room(opt) {
  opt = opt || {};
  const S = new THREE.Scene();
  S.add(opt.floor || box(-.2, 4.2, -.2, 0, -.2, 4.2, 'floor'));
  S.add(box(-.2, 4.2, 3, 3.2, -.2, 4.2, 'ceiling'));
  S.add(box(-.2, 0, 0, 3, -.2, 4.2), box(-.2, 4.2, 0, 3, -.2, 0), box(-.2, 4.2, 0, 3, 4, 4.2));
  S.add(box(4, 4.2, 0, 3, -.2, 1.5), box(4, 4.2, 0, 3, 2.5, 4.2), box(4, 4.2, 2.2, 3, 1.5, 2.5, 'lintel'));
  if (opt.leaf) S.add(opt.leaf);
  return S;
}

/* the probe on a scene: a fresh load each time (it keeps its KIT leaf table once read), one unit, one room */
function probe(S, opt) {
  opt = opt || {};
  globalThis.scene = S; globalThis.KIT = opt.KIT;
  delete globalThis.ASBUILT;
  globalThis.ASBUILT_ADAPTER = {
    name: 'fixture', units: () => [{id: 'u', rect: {x0: -2, x1: 6, z0: -2, z1: 6}, levels: [{y: 0, name: 'ground'}]}],
    rooms: () => opt.rooms || [{id: 'r', unit: 'u', y: 0, h: 3, box: [0, 4, 0, 4], drawn: true, area: 16, use: 'hall',
      doors: [{id: 'r>out', x: 4, z: 2, w: 1, to: 'outside', out: true}]}],
    pieces: () => opt.pieces || [], shouldFurnish: () => false, snapKeep: () => true,
    classify: opt.classify || ((o, f) => f.isGround ? 'ground' : 'arch')};
  if (opt.floorAt) globalThis.ASBUILT_ADAPTER.floorAt = opt.floorAt;
  vm.runInThisContext(PROBE, {filename: 'probe.js'});
  const AB = globalThis.ASBUILT; AB.begin();
  const prep = AB.prepare(false), U = AB.unit('u');
  return {index: prep.index, findings: U.rooms[0].findings, room: U.rooms[0]};
}
const doorFindings = R => R.findings.filter(f => f.kind === 'door');
const floorFindings = R => R.findings.filter(f => f.kind === 'piece' || (f.kind === 'height' && /floor/.test(f.sub)));

/* 0: the fixture's own sense: an open gap reads opened; a wall across it reads "not opened" */
{
  const R = probe(room());
  T.ok('an open doorway reads opened', doorFindings(R).length === 0, JSON.stringify(R.findings));
  const W = probe(room({leaf: box(4, 4.08, 0, 2.2, 1.5, 2.5, 'wall')}));
  T.ok('a wall drawn across the doorway reads not opened', doorFindings(W).some(f => f.sub === 'not opened'), JSON.stringify(W.findings));
}

/* 1: a shut leaf known by its name (core/door, core/engine 36o, post-apoc 35, Xanadu's kbake) is a closed door */
T.neg('a named door leaf in its gap is a closed door, not a wall (K5)',
  name => doorFindings(probe(room({leaf: box(4, 4.08, 0, 2.2, 1.5, 2.5, name)}))).length === 0,
  'panel', 'door leaves (oak)');

/* 2: the kit's unnamed instanced leaf, known by its KIT.defs geometry */
{
  const G = new THREE.BoxGeometry(1, 1, 1), leaf = () => {
    const I = new THREE.InstancedMesh(G, MAT, 1); I.setMatrixAt(0, boxMatrix(4, 4.08, 0, 2.2, 1.5, 2.5)); return I; };
  T.neg('an unnamed instanced KIT vDoorLeaf is a closed door (K5)',
    KIT => doorFindings(probe(room({leaf: leaf()}), {KIT})).length === 0,
    {defs: {}}, {defs: {'vDoorLeaf.plain': {geo: G}}});
}

/* 3: a slab drawn on the same unit box as the leaf is a floor: a geometry is a leaf's only when no other def shares it */
{
  const U = new THREE.BoxGeometry(1, 1, 1), floor = () => {
    const I = new THREE.InstancedMesh(U, MAT, 1); I.setMatrixAt(0, boxMatrix(-.2, 4.2, -.2, 0, -.2, 4.2)); I.name = 'slabs'; return I; };
  const chair = [{key: 'chair', x: 2, y: 0, z: 2}];
  T.neg('a slab on the leaf\'s shared unit box stays a floor (Erewhon\'s 1,945 over a void)',
    KIT => floorFindings(probe(room({floor: floor(), pieces: chair}), {KIT})).length === 0,
    {defs: {'vDoorLeaf.plain': {geo: U}}}, {defs: {'vDoorLeaf.plain': {geo: U}, 'slab.floor': {geo: U}}});
}

/* 4: the Ancients' leaves are matched by mesh (KIT.meshes anLeaf / anLeafG) */
{
  const L = box(4, 4.08, 0, 2.2, 1.5, 2.5, ''), S = room({leaf: L});
  T.neg('the Ancients\' anLeaf mesh is a closed door (K5)',
    KIT => doorFindings(probe(S, {KIT})).length === 0, {meshes: {}}, {meshes: {anLeaf: L}});
}

/* 3b: "shell inside" insets a turned room on its outline, not its bounding box (the Hill's sectors, 2026-12-08: all 8,546 rooms
   flagged by their own walls); a slab standing in the room is still caught */
{
  const turned = extra => { const S = new THREE.Scene(), G = new THREE.Group(), R = room();
    R.children.slice().forEach(c => G.add(c)); if (extra) G.add(extra);
    G.children.forEach(c => c.position.sub(new THREE.Vector3(2, 0, 2))); G.position.set(2, 0, 2); G.rotation.y = Math.PI / 4; S.add(G); return S; };
  const c = Math.cos(Math.PI / 4), poly = [[0, 0], [4, 0], [4, 4], [0, 4]].map(([x, z]) => { const dx = x - 2, dz = z - 2; return [2 + dx * c + dz * c, 2 - dx * c + dz * c]; });
  const rooms = [{id: 'r', unit: 'u', y: 0, h: 3, poly, drawn: true, area: 16, use: 'hall', doors: []}];
  const shell = S => probe(S, {rooms}).findings.filter(f => f.sub === 'shell inside');
  T.neg('a turned room\'s own walls are not "shell inside"; a slab across it is', S => shell(S).length === 0,
    turned(box(.5, 3.5, 1.4, 1.6, .5, 3.5, 'slab')), turned());
}

/* 3c: a floor that is not flat (the Hill's deck rising and drooping across a deep room): with the adapter's floorAt(room, x, z),
   the "shell inside" band follows the drawn deck and the deck is no shell; without it the deck reads as one */
{
  const deck = new THREE.Mesh(new THREE.BufferGeometry().setAttribute('position', new THREE.Float32BufferAttribute(
    [.4, .1, .4, .4, .1, 3.6, 3.6, .9, 3.6, .4, .1, .4, 3.6, .9, 3.6, 3.6, .9, .4], 3)), MAT);
  deck.name = 'deck';
  const S = room(); S.add(deck);
  T.neg('a sloped deck under the adapter\'s floorAt is no "shell inside"',
    floorAt => probe(S, {floorAt}).findings.filter(f => f.sub === 'shell inside').length === 0,
    null, (r, x, z) => .1 + .8 * (x - .4) / 3.2);
}

/* 4a: a kbake kit's leaf item on the kit's shared unit box (Dalab's and the Highlands' Vernacular copies, 2026-12-08: every street
   door "into a wall"): the geometry cannot say it, the item's own InstancedMesh (KIT.meshes.vDoorLeaf) does */
{
  const U = new THREE.BoxGeometry(1, 1, 1), I = new THREE.InstancedMesh(U, MAT, 1);
  I.setMatrixAt(0, boxMatrix(4, 4.08, 0, 2.2, 1.5, 2.5));
  const shared = {'vDoorLeaf': {geo: U}, 'vPlaster': {geo: U}};
  T.neg('a kit leaf on the shared unit box is a closed door, by its KIT.meshes item',
    KIT => doorFindings(probe(room({leaf: I}), {KIT})).length === 0,
    {defs: shared, meshes: {'vPlaster': I}}, {defs: shared, meshes: {'vDoorLeaf': I}});
}

/* 4b: N1: a dado band (userData.decor) run across a cut doorway is decoration barring it, not an uncut wall */
{
  const dado = decor => { const m = box(3.9, 3.96, .61, 1.05, -.2, 4.2, 'panels'); if (decor) m.userData.decor = true; return m; };
  T.neg('a dado across a doorway reads barred by decoration, not "not opened" (N1)',
    decor => { const S = room(); S.add(dado(decor)); const D = doorFindings(probe(S)); return D.length === 1 && D[0].sub === 'barred by decoration'; },
    false, true);
}

/* 5: Voth: furniture known only by its own userData.kind under an interior group (the tag flags read parent last) */
{
  globalThis.ASBUILT_ADAPTER = null; vm.runInThisContext(ADAPTER('voth.js'), {filename: 'voth.js'});
  const voth = globalThis.ASBUILT_ADAPTER;
  vm.runInThisContext(PROBE, {filename: 'probe.js'});
  const flags = globalThis.ASBUILT.flags;
  const G = new THREE.Group(); G.userData.kind = 'interior';
  const F = new THREE.Mesh(new THREE.BoxGeometry(1, 1, 1), MAT); F.userData.kind = 'furniture'; G.add(F);
  const byFlags = (o, f) => f.kind === 'furniture' ? null : f.kind === 'interior' ? 'shell' : 'arch';
  T.neg('Voth: a furniture batch under an interior group is not a wall',
    cls => cls(F, flags(F)) === null, byFlags, voth.classify.bind(voth));
  const W = new THREE.Mesh(new THREE.BoxGeometry(1, 1, 1), MAT); G.add(W);
  T.ok('Voth: the interior shell itself is still a shell', voth.classify(W, flags(W)) === 'shell');
}

/* 6: the vassal palaces: the kit's items are unnamed instanced meshes; a vDoorLeaf.<style> is a shut leaf, not a wall */
{
  const leaf = new THREE.InstancedMesh(new THREE.BoxGeometry(1, 1, 1), MAT, 4);
  const vassal = KIT => { globalThis.KIT = KIT; globalThis.ASBUILT_XA = null;
    vm.runInThisContext(ADAPTER('vassal-palace.js'), {filename: 'vassal-palace.js'}); return globalThis.ASBUILT_XA; };
  T.neg('vassal palace: an unnamed instanced vDoorLeaf is no wall',
    KIT => { leaf.name = ''; return vassal(KIT).classify(leaf, {}) === null; },
    {meshes: {'vWall.plain': leaf}}, {meshes: {'vDoorLeaf.plain': leaf}});
}

/* 7: the stair id-suffix match (xanadu.base.js, ASBUILT_IDEND): a planner id against an instance's prefixed ids */
{
  globalThis.ASBUILT_XA = {}; globalThis.ASBUILT_IDEND = null;
  vm.runInThisContext(ADAPTER('xanadu.base.js'), {filename: 'xanadu.base.js'});
  const idEnd = globalThis.ASBUILT_IDEND;
  const ids = ['iziz.pyl_governor_palace.0.hall.b1.r2', 'iziz.pyl_governor_palace.0.xhall.b1.r3', 'local.tower.b0.r1'];
  const exact = (L, x) => L.includes(x) ? x : null;
  T.neg('a stair\'s planner id finds the instance\'s room by its end',
    m => m(ids, 'local.hall.b1.r2') === 'iziz.pyl_governor_palace.0.hall.b1.r2', exact, idEnd);
  T.ok('the end is matched after a dot, never mid-word', idEnd(ids, 'local.hall.b1.r3') === null, String(idEnd(ids, 'local.hall.b1.r3')));
  T.ok('an exact id still matches itself', idEnd(ids, 'local.tower.b0.r1') === 'local.tower.b0.r1');
}

/* 8: the index's memory (Voth's cantons, run per unit): a merged mesh of 1.2 M triangles whose bounds span the region keeps
   only its triangles inside, the arrays start at no more than 1<<20; an instanced kit keeps only its instances in the region */
{
  const N = 1200000, P = new Float32Array(N * 9);
  for (let i = 0; i < N; i++) {
    const inside = i < 10, x = inside ? 1 + (i % 3) : 50 + (i % 1000) * .5, z = inside ? 1 : 50 + Math.floor(i / 1000) * .5, b = i * 9;
    P[b] = x; P[b + 1] = 5; P[b + 2] = z; P[b + 3] = x + .2; P[b + 4] = 5; P[b + 5] = z; P[b + 6] = x; P[b + 7] = 5; P[b + 8] = z + .2;
  }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(P, 3));
  const big = new THREE.Mesh(g, MAT); big.name = 'city merged';
  const I = new THREE.InstancedMesh(new THREE.BoxGeometry(.5, .5, .5), MAT, 20000); I.name = 'kit instanced';
  for (let q = 0; q < 20000; q++) I.setMatrixAt(q, new THREE.Matrix4().makeTranslation(q < 5 ? 1 + q * .6 : 80 + (q % 200), 8, q < 5 ? 3 : 80 + Math.floor(q / 200)));
  const S = room(); S.add(big, I);
  const t0 = Date.now(), R = probe(S), X = R.index;
  T.ok('a merged mesh spanning the region keeps only its triangles inside', X.tris < 1000, JSON.stringify(X));
  T.ok('the index starts no larger than 1<<20 triangles', X.cap <= (1 << 20), 'cap ' + X.cap + ' for a mesh of ' + N);
  T.ok('an instanced kit keeps only its instances in the region (5 of 20,000)', X.meshes >= 2 && X.tris >= 5 * 12, JSON.stringify(X) + ' in ' + (Date.now() - t0) + ' ms');
}

T.done();
