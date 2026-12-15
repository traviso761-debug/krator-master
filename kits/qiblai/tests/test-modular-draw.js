#!/usr/bin/env node
/* kits/qiblai/tests/test-modular-draw.js: Qiblai modular houses drawn headless (Q-M1 / Q-M2 / Q-M3; src/89q6a-89q6c).
   Seals XAK (kits/xanadu/kit_bundle.py scrap=True) with core/modhouse and Qiblai's helpers, matlib shim and 89q6a-89q6c,
   then builds qb_mod_poor, qb_mod_middle, qb_mod_rich at N variants (default 120 a wealth): nothing throws, everything drawn
   stays inside the def's w x d lot (within TOL = 0.15 m), and actual rendered triangles stay under the wealth cap.
     node kits/qiblai/tests/test-modular-draw.js [N] */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const KIT = path.join(__dirname, '..'), ROOT = path.join(KIT, '..', '..');
const XAK_DIR = path.join(ROOT, 'kits', 'xanadu');
const N = +process.argv[2] || 120, TOL = .15;
const QB_FILES = ['89q0-qb-helpers.js', '89q6a-qb-mod-record.js', '89q6b-qb-mod-parts.js', '89q6c-qb-mod-houses.js'];

let js = null;
for (const py of ['python3', 'python']) {
  try {
    const pyCode = [
      'import os, sys',
      'sys.path.insert(0, sys.argv[1])',
      'import kit_bundle',
      'f0 = kit_bundle.files',
      'qb_dir = sys.argv[2]',
      'root = os.path.dirname(os.path.dirname(qb_dir))',
      'extra = [os.path.join(root, "core", "modhouse", "10-core-modhouse.js")] + [os.path.join(qb_dir, "src", f) for f in ' + JSON.stringify(QB_FILES) + ']',
      /* the Xanadu scrap sealing carries core/modhouse already (its modular houses): append only what it lacks */
      'kit_bundle.files = lambda *a, **k: (lambda fs: fs + [e for e in extra if os.path.basename(e) not in {os.path.basename(f) for f in fs}])(f0(*a, **k))',
      'src, _ = kit_bundle.bundle(scrap=True)',
      /* headless shim for Qiblai matlib items (qAshB, qLacqB, qCubeA98, qCubeA96, qPlankB: the floors) that 89q0z defines on the full Qiblai page */
      'shim = "kdef(\'qAshB\',KIT.defs.vStone.geo,MAT.stone);kdef(\'qLacqB\',KIT.defs.vWood.geo,MAT.wood);kdef(\'qCubeA98\',QBAT98,MAT.stone);kdef(\'qCubeA96\',vnWedgeGeo(.96,.96),MAT.stone);kdef(\'qPlankB\',KIT.defs.vWood.geo,MAT.wood);"',
      'src = src.replace("function qnCube(", shim + "\\nfunction qnCube(", 1)',
      'src = src.replace("if (!/^xa_/.test(k)) return;", "if (!/^(xa|qb)_/.test(k)) return;", 1)',
      'sys.stdout.buffer.write(src.encode("utf-8"))'
    ].join('; ');
    js = cp.execFileSync(py, ['-c', pyCode, XAK_DIR, KIT],
      { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* try next python */ }
}
if (!js) { console.log('FAIL no python to seal the bundle'); process.exit(1); }

global.THREE = require(path.join(ROOT, 'kits', 'catalog', 'three.min.js'));
const ctx = () => new Proxy({}, { get: (t, k) => (k === 'createImageData' || k === 'getImageData')
  ? ((w, h) => ({ data: new Uint8ClampedArray(Math.max(4, (w | 0) * (h | 0) * 4)), width: w, height: h }))
  : (k === 'canvas' ? { width: 1, height: 1 } : () => ({ addColorStop() {} })) });
global.document = { createElement: () => ({ getContext: ctx, width: 0, height: 0, style: {} }), getElementById: () => null, body: { appendChild() {} } };
global.addEventListener = () => {};
global.requestAnimationFrame = () => {};
(0, eval)(js + ';global.XAK=XAK;');

const dims = XAK.dims(), m = new THREE.Matrix4(), b = new THREE.Box3();
const CAPS = { poor: 5000, middle: 12000, rich: 30000 };

function measure(key, v, D, po) {
  const e0 = XAK.errors.length, ce = console.error;
  console.error = () => {};
  let G;
  try { G = po ? XAK.proto(key, v, po) : XAK.proto(key, v); } finally { console.error = ce; }
  if (XAK.errors.length > e0) return { err: XAK.errors.slice(e0).join(' | ').slice(0, 400) };
  if (!G) return { err: 'XAK.proto returned null' };
  G.updateMatrixWorld(true);
  let H = G.userData.xmod; G.traverse(o => { if (!H && o.userData && o.userData.xmod) H = o.userData.xmod; });
  if (typeof D === 'function') D = D(H);
  let over = 0, tris = 0, worst = '', minY = Infinity, lowItem = '';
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
      if (b.min.y < minY) { minY = b.min.y; lowItem = (o.userData && o.userData.kdef) || o.name || 'mesh'; }
      const ov = Math.max(b.max.x - D.w / 2, -D.w / 2 - b.min.x, b.max.z - D.d / 2, -D.d / 2 - b.min.z);
      if (ov > over) { over = ov; worst = ((o.userData && o.userData.kdef) || o.name || 'mesh') + (process.env.QDBG ? ' ' + [b.min.x, b.min.y, b.min.z, b.max.x, b.max.y, b.max.z].map(q => q.toFixed(2)).join(',') + ' lot ' + D.w + 'x' + D.d : ''); }
    }
  });
  return { over, tris: Math.round(tris), worst, H, minY, lowItem };
}

for (const wealth of ['poor', 'middle', 'rich']) {
  const key = 'qb_mod_' + wealth, D = dims[key];
  T.ok(key + ' is a def of the sealed kit', !!D, Object.keys(dims).filter(k => k.startsWith('qb_mod')).join(','));
  if (!D) continue;
  const errs = [], off = [], heavy = [];
  let tmax = 0, tsum = 0, n = 0;
  for (let v = 0; v < N; v++) {
    const r = measure(key, v, D);
    if (r.err) { errs.push(v + ': ' + r.err); continue; }
    n++; tsum += r.tris; tmax = Math.max(tmax, r.tris);
    if (r.over > TOL) off.push(v + ' (' + (r.H && r.H.frame.kind) + '): ' + r.over.toFixed(2) + ' m past by ' + r.worst);
    if (r.tris > CAPS[wealth]) heavy.push(v + ': ' + r.tris);
  }
  T.ok(key + ': every house draws without an error (' + N + ' seeds)', errs.length === 0, errs.slice(0, 3).join(' || ') + (errs.length > 3 ? ' ... ' + errs.length : ''));
  T.ok(key + ': every house stays on its ' + D.w + ' x ' + D.d + ' m lot (within ' + TOL + ' m)', off.length === 0, off.slice(0, 4).join('; ') + (off.length > 4 ? ' ... ' + off.length : ''));
  T.ok(key + ': every house under its triangle cap (' + CAPS[wealth] + ')', heavy.length === 0, heavy.slice(0, 5).join('; ') + (heavy.length > 5 ? ' ... ' + heavy.length : ''));
  console.log('  ' + key + ': ' + n + ' drawn, tris mean ' + Math.round(tsum / Math.max(1, n)) + ', max ' + tmax);
}
/* the slope forms (89q6a DROPS; settlements/theodiga/PLAN-PROVINCE.md 2d), as the packer asks for them (a menu entry's drop through
   XAK.proto's o, kits/qiblai/mod-menu.json): drawn without an error, on the lot, the undercroft's footing on the terrace below */
{
  const errs = [], off = [], low = [], tris = [];
  for (const wealth of ['poor', 'middle', 'rich']) for (const drop of ['cellar', 'one', 'one-tall', 'two', 'two-tall']) for (let v = 0; v < 6; v++) {
    /* a slope form's lot is its own (89q6a UNDER_BACK: the undercroft door's stoop on it), deeper than the def's */
    const key = 'qb_mod_' + wealth, D = H => H ? { w: H.lot.w, d: H.lot.d } : dims[key], r = measure(key, v, D, { drop });
    if (r.err) { errs.push(key + '+' + drop + '#' + v + ': ' + r.err); continue; }
    const F = r.H && r.H.frame;
    if (!F || F.dropKind !== drop) { errs.push(key + '+' + drop + '#' + v + ': drawn as ' + (F && F.dropKind)); continue; }
    if (r.over > TOL) off.push(key + '+' + drop + '#' + v + ' ' + r.over.toFixed(2) + ' (' + r.worst + ')');
    if (Math.abs(r.minY - (F.yU - .3)) > .05) low.push(key + '+' + drop + '#' + v + ' foot at ' + r.minY.toFixed(2) + ' (' + r.lowItem + '), terrace ' + F.yU);
    tris.push(r.tris);
  }
  T.ok('every slope form draws without an error, the form the menu asked for', errs.length === 0, errs.slice(0, 3).join(' | '));
  T.ok('every slope form stays on its own lot (within ' + TOL + ' m)', off.length === 0, off.slice(0, process.env.QALL ? 99 : 4).join('; '));
  T.ok('every slope form\'s undercroft stands on the terrace below (its footing 0.3 m under the undercroft floor)', low.length === 0, low.slice(0, process.env.QALL ? 99 : 4).join('; '));
  console.log('  slope forms: ' + tris.length + ' drawn, tris max ' + Math.max(...tris));
}
T.done();
