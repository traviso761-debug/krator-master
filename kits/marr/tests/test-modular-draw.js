#!/usr/bin/env node
/* kits/marr/tests/test-modular-draw.js: 3D draw, hollow-body openings, and graft verification for MARMOD (dist/marr-kit.html).
   Places all 9 procedural frames (creole_cottage, shotgun_double, rookery_tenement, arcaded_row, zaguan_patio, xamfra_corner,
   bruges_canal_house, nola_gallery_mansion, baroque_palacio), all 8 variants (v=0..7) per wealth, and detailMix grafts,
   verifying G.userData.xmod, VHOLLOW.jobs, zero reportErr, zero banned dark-void/opaque items, and zero uncut walls. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
const htmlPath = path.join(__dirname, '..', 'dist', 'marr-kit.html');
const threePath = [
  path.join(ROOT, 'kits/port/three.min.js'),
  path.join(ROOT, 'settlements/iziz/three.min.js'),
  path.join(ROOT, 'host/WorldMenagerie/vendor/three/three.min.js')
].find(p => fs.existsSync(p));

const threeSrc = fs.readFileSync(threePath, 'utf8');
const html = fs.readFileSync(htmlPath, 'utf8');
const scripts = (html.match(/<script>([\s\S]*?)<\/script>/g) || []).map(s => s.replace(/^<script>|<\/script>$/g, ''));
const mainScript = scripts[scripts.length - 1];
const defsScript = mainScript.slice(0, mainScript.indexOf('const renderer='));

const noop = () => {};
const ctxProxy = new Proxy({
  getImageData: () => ({ data: new Uint8ClampedArray(4) }),
  createImageData: () => ({ data: new Uint8ClampedArray(4) }),
  measureText: () => ({ width: 0 }),
  createLinearGradient: () => ({ addColorStop: noop }),
  createRadialGradient: () => ({ addColorStop: noop })
}, { get: (t, p) => p in t ? t[p] : noop });
const makeEl = () => ({
  style: {}, classList: { add: noop, remove: noop, toggle: noop },
  appendChild: noop, removeChild: noop, setAttribute: noop, addEventListener: noop,
  getContext: () => ctxProxy, getBoundingClientRect: () => ({ left: 0, top: 0, width: 800, height: 600 }),
  innerHTML: '', textContent: '', value: ''
});

const errs = [];
const sb = {
  innerWidth: 1280, innerHeight: 800, addEventListener: noop, devicePixelRatio: 1,
  location: { search: '', protocol: 'http:' },
  document: { write: noop, getElementById: makeEl, createElement: makeEl, createElementNS: makeEl, querySelectorAll: () => [], querySelector: makeEl, body: makeEl(), addEventListener: noop },
  console: { log: noop, warn: noop, error: console.error },
  Math, Date, Array, Object, String, Number, Boolean, RegExp, Map, Set, WeakMap, WeakSet,
  Float32Array, Float64Array, Int32Array, Uint32Array, Uint16Array, Uint8Array, Uint8ClampedArray,
  Error, TypeError, ReferenceError, SyntaxError, JSON, parseInt, parseFloat, isNaN, isFinite, Infinity, NaN, undefined,
  URLSearchParams, URL,
  Image: class { constructor() { this.width = 64; this.height = 64; } set src(v) { this._src = v; if (this.onload) this.onload(); } get src() { return this._src || ''; } },
  requestAnimationFrame: noop, setTimeout: noop, clearTimeout: noop, performance: { now: () => 0 }
};
sb.window = sb; sb.self = sb; sb.top = sb; sb._errs = errs;
vm.createContext(sb);
vm.runInContext(threeSrc, sb);
for (let i = 0; i < scripts.length - 1; i++) {
  if (!scripts[i].includes('document.write')) vm.runInContext(scripts[i], sb);
}
vm.runInContext(defsScript + '\n;window.CITY=false;reportErr=function(c,e){globalThis._errs.push(c+":"+(e&&e.message||e));};globalThis._V=VERN;globalThis._K=KIT;globalThis._VH=VHOLLOW;globalThis._T=THREE;', sb);

const VERN = sb._V, KIT = sb._K, VHOLLOW = sb._VH, THREE = sb._T;
const scene = new THREE.Group(), euler = new THREE.Euler();
const VOID_ITEMS = ['vHole', 'vRoomB', 'maRoomB', 'maHalfD', 'maDiscD', 'vWinGlass', 'maHalfP', 'maHalfW'];
const GLASS_ITEMS = ['vWinClear', 'vWinLit', 'maHalfG', 'maHalfL', 'maDiscG', 'maDiscL'];
const WALL_ITEMS = ['vPlaster', 'vStone', 'vBrick', 'vStucco', 'vTapia', 'vCoral', 'vTileAz', 'vWood'];

function pointInBox(px, py, pz, box, pad) {
  const dy = py - box.p[1];
  if (Math.abs(dy) > box.s[1] * 0.5 - pad) return false;
  const dx = px - box.p[0], dz = pz - box.p[2];
  euler.setFromQuaternion(box.q, 'YXZ');
  const ry = euler.y, c = Math.cos(ry), s = Math.sin(ry);
  const lx = dx * c - dz * s, lz = dx * s + dz * c;
  const padX = box.s[0] < box.s[2] ? -0.04 : pad, padZ = box.s[2] < box.s[0] ? -0.04 : pad;
  return Math.abs(lx) < box.s[0] * 0.5 - padX && Math.abs(lz) < box.s[2] * 0.5 - padZ;
}

const cases = [
  ['mar_mod_poor', { kind: 'creole_cottage', v: 0 }],
  ['mar_mod_poor', { kind: 'shotgun_double', v: 1 }],
  ['mar_mod_poor', { kind: 'rookery_tenement', v: 2 }],
  ['mar_mod_middle', { kind: 'arcaded_row', v: 0 }],
  ['mar_mod_middle', { kind: 'zaguan_patio', v: 1 }],
  ['mar_mod_middle', { kind: 'xamfra_corner', v: 2 }],
  ['mar_mod_middle', { kind: 'bruges_canal_house', v: 3 }],
  ['mar_mod_rich', { kind: 'nola_gallery_mansion', v: 0 }],
  ['mar_mod_rich', { kind: 'baroque_palacio', v: 1 }]
];
for (let v = 0; v < 8; v++) {
  for (const k of ['mar_mod_poor', 'mar_mod_middle', 'mar_mod_rich']) {
    cases.push([k, { v, detailMix: { rate: 0.75, donors: { 'iziz-vernacular': 0.5, talia: 0.3, dilihan: 0.2 } } }]);
  }
}

const voidFails = [], wallFails = [], xmodFails = [], blindFails = [];
for (const [key, o] of cases) {
  const sc0 = {};
  for (const n of [...VOID_ITEMS, ...GLASS_ITEMS, ...WALL_ITEMS]) sc0[n] = (KIT.items[n] || []).length;
  const j0 = VHOLLOW.jobs.length;
  const G = VERN.place(scene, key, 0, 0, 0, o);
  if (!G || !G.userData || !G.userData.xmod) xmodFails.push(key + ':' + JSON.stringify(o));
  for (const vn of VOID_ITEMS) {
    if (((KIT.items[vn] || []).length - sc0[vn]) > 0) voidFails.push(key + '(' + JSON.stringify(o) + '): ' + vn);
  }
  if (VHOLLOW.jobs.length <= j0) blindFails.push(key + ': no VHOLLOW job');
  for (let ji = j0; ji < VHOLLOW.jobs.length; ji++) {
    if (!(VHOLLOW.jobs[ji].ops || []).length) blindFails.push(key + ': 0 ops on hollow job');
  }
  const wallSlabs = [];
  for (const wn of WALL_ITEMS) {
    const arr = KIT.items[wn] || [];
    for (let i = sc0[wn]; i < arr.length; i++) {
      const it = arr[i];
      if (wn !== 'vWood' && Math.min(it.s[0], it.s[2]) >= 0.18 && Math.max(it.s[0], it.s[2]) >= 0.45 && it.s[1] >= 0.8) {
        wallSlabs.push({ wn, box: it });
      }
    }
  }
  for (const gn of GLASS_ITEMS) {
    const arr = KIT.items[gn] || [];
    for (let i = sc0[gn]; i < arr.length; i++) {
      const g = arr[i];
      for (const ws of wallSlabs) {
        if (pointInBox(g.p[0], g.p[1], g.p[2], ws.box, 0.12)) {
          wallFails.push(key + '(' + JSON.stringify(o) + '): ' + ws.wn + ' encloses ' + gn);
        }
      }
    }
  }
}

T.ok('zero runtime reportErr calls across 33 MARMOD placements', errs.length === 0, errs.slice(0, 4).join(' || '));
T.ok('every placement sets G.userData.xmod', xmodFails.length === 0, xmodFails.slice(0, 4).join(', '));
T.ok('zero banned dark-void or opaque-glass items emitted', voidFails.length === 0, voidFails.slice(0, 4).join(', '));
T.ok('every hollow placement cuts window ops in VHOLLOW.jobs', blindFails.length === 0, blindFails.slice(0, 4).join(', '));
T.ok('zero uncut masonry/plaster wall slabs enclosing glass panes across all 9 frames & v0..7', wallFails.length === 0, wallFails.slice(0, 4).join(' || '));
T.done();
