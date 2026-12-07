#!/usr/bin/env node
/* kits/xanadu/tests/test-modular-draw.js: the modular houses drawn (extra/88p-88r; PLAN-MODULAR-HOUSES.md section 10), headless.
   The kit is sealed as XAK with core/rand (kit_bundle.bundle(scrap=True), the bundle that carries it) and the opt-in files the
   houses need (core/modhouse, 88m for the rabsel, 88p-88r), then every wealth's def is built at N variants (each variant a seed): nothing
   throws, everything drawn stays on the lot (the def's w x d, within TOL), and the drawn triangles stay under the record's cap.
   Townsfolk are not drawn by these defs. Needs python3 (or python) to seal the bundle.
     node kits/xanadu/tests/test-modular-draw.js [N]      (default 120 a wealth) */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const KIT = path.join(__dirname, '..'), ROOT = path.join(KIT, '..', '..');
const N = +process.argv[2] || 120, TOL = .15;
const EXTRA = ['88m-xa-homes-shrines.js', '88p-xa-mod-record.js', '88q-xa-mod-parts.js', '88r-xa-mod-houses.js'];

let js = null;
for (const py of ['python3', 'python']) {
  try {
    const add = 'import os; f0 = kit_bundle.files; ex = [os.path.join(sys.argv[1], "..", "..", "core", "modhouse", "10-core-modhouse.js")] + [os.path.join(sys.argv[1], "extra", f) for f in ' + JSON.stringify(EXTRA) + ']; kit_bundle.files = lambda *a, **k: f0(*a, **k) + ex; ';
    js = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; ' + add + 'sys.stdout.buffer.write(kit_bundle.bundle(scrap=True)[0].encode("utf-8"))', KIT],
      { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* the next name */ }
}
if (!js) { console.log('FAIL no python to seal the bundle (kits/xanadu/kit_bundle.py)'); process.exit(1); }
global.THREE = require(path.join(ROOT, 'kits', 'catalog', 'three.min.js'));
const ctx = () => new Proxy({}, { get: (t, k) => (k === 'createImageData' || k === 'getImageData')
  ? ((w, h) => ({ data: new Uint8ClampedArray(Math.max(4, (w | 0) * (h | 0) * 4)), width: w, height: h }))
  : (k === 'canvas' ? { width: 1, height: 1 } : () => ({ addColorStop() {} })) });
global.document = { createElement: () => ({ getContext: ctx, width: 0, height: 0, style: {} }), getElementById: () => null, body: { appendChild() {} } };
global.addEventListener = () => {};
global.requestAnimationFrame = () => {};
(0, eval)(js + ';global.XAK=XAK;');

const dims = XAK.dims(), m = new THREE.Matrix4(), b = new THREE.Box3();
function measure(key, v, D) {
  const e0 = XAK.errors.length, ce = console.error;
  console.error = () => {};
  let G;
  try { G = XAK.proto(key, v); } finally { console.error = ce; }
  if (XAK.errors.length > e0) return { err: XAK.errors.slice(e0).join(' | ').slice(0, 400) };
  if (!G) return { err: 'XAK.proto returned null' };
  G.updateMatrixWorld(true);
  let over = 0, tris = 0, worst = '';
  G.traverse(o => {
    if (!o.geometry) return;
    if (!o.geometry.boundingBox) o.geometry.computeBoundingBox();
    const g = o.geometry, per = (g.index ? g.index.count : g.attributes.position.count) / 3;
    const n = o.isInstancedMesh ? o.count : 1;
    tris += per * n;
    for (let i = 0; i < n; i++) {
      if (o.isInstancedMesh) { o.getMatrixAt(i, m); m.premultiply(o.matrixWorld); } else m.copy(o.matrixWorld);
      b.copy(g.boundingBox).applyMatrix4(m);
      if (!isFinite(b.min.x)) continue;
      const ov = Math.max(b.max.x - D.w / 2, -D.w / 2 - b.min.x, b.max.z - D.d / 2, -D.d / 2 - b.min.z);
      if (ov > over) { over = ov; worst = (o.userData && o.userData.kdef) || o.name || 'mesh'; }
    }
  });
  return { over, tris: Math.round(tris), worst, H: G.userData.xmod };
}

for (const wealth of ['poor', 'middle', 'rich']) {
  const key = 'xa_mod_' + wealth, D = dims[key];
  T.ok(key + ' is a def of the sealed kit', !!D, Object.keys(dims).filter(k => k.startsWith('xa_mod')).join(','));
  if (!D) continue;
  const errs = [], off = [], heavy = [];
  let tmax = 0, tsum = 0, n = 0;
  for (let v = 0; v < N; v++) {
    const r = measure(key, v, D);
    if (r.err) { errs.push(v + ': ' + r.err); continue; }
    n++; tsum += r.tris; tmax = Math.max(tmax, r.tris);
    if (r.over > TOL) off.push(v + ' (' + (r.H && r.H.frame.kind) + '): ' + r.over.toFixed(2) + ' m past by ' + r.worst);
    if (r.H && r.tris > { poor: 5000, middle: 12000, rich: 30000 }[wealth]) heavy.push(v + ': ' + r.tris);
  }
  T.ok(key + ': every house draws without an error (' + N + ' seeds)', errs.length === 0, errs.slice(0, 3).join(' || ') + (errs.length > 3 ? ' ... ' + errs.length : ''));
  T.ok(key + ': every house stays on its ' + D.w + ' x ' + D.d + ' m lot (within ' + TOL + ' m)', off.length === 0, off.slice(0, 4).join('; ') + (off.length > 4 ? ' ... ' + off.length : ''));
  T.ok(key + ': every house under its triangle cap', heavy.length === 0, heavy.slice(0, 5).join('; ') + (heavy.length > 5 ? ' ... ' + heavy.length : ''));
  console.log('  ' + key + ': ' + n + ' drawn, tris mean ' + Math.round(tsum / Math.max(1, n)) + ', max ' + tmax);
}
T.done();
