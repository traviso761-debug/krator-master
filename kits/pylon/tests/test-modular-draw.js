#!/usr/bin/env node
/* kits/pylon/tests/test-modular-draw.js: 3D draw, hollow interiors, and zero-pitched-roof verification for PYLMOD (dist/pylon.html).
   Places all 10 procedural frames, all 8 variants (v=0..7) per wealth, and industrial cross-kit detailMix grafts,
   verifying G.userData.xmod, zero reportErr, zero thatch/shingle/clay-tile items, and VHOLLOW.jobs on all 8 enclosed frames. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
const htmlPath = path.join(__dirname, '..', 'dist', 'pylon.html');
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
const scene = new THREE.Group();
const BANNED_ITEMS = ['vThatchB', 'vShingleB', 'vGableT', 'vGableS', 'vHipT', 'vHipS', 'vPyrT', 'vPyrSh', 'vConeT', 'vDarkB', 'vWinGlass'];

const cases = [
  ['pyl_mod_poor', { kind: 'capsule_tank_pod', v: 0 }],
  ['pyl_mod_poor', { kind: 'cantilever_pod_stack', v: 1 }],
  ['pyl_mod_poor', { kind: 'ring_portal_house', v: 2 }],
  ['pyl_mod_poor', { kind: 'hex_honeycomb', v: 3 }],
  ['pyl_mod_middle', { kind: 'folk_banded_box', v: 0 }],
  ['pyl_mod_middle', { kind: 'graded_vaults', v: 1 }],
  ['pyl_mod_middle', { kind: 'stepped_modernist_terrace', v: 2 }],
  ['pyl_mod_middle', { kind: 'crawler_workshop', v: 3 }],
  ['pyl_mod_rich', { kind: 'pill_fin_slab', v: 0 }],
  ['pyl_mod_rich', { kind: 'neo_ancient_villa', v: 1 }]
];
for (let v = 0; v < 8; v++) {
  for (const k of ['pyl_mod_poor', 'pyl_mod_middle', 'pyl_mod_rich']) {
    cases.push([k, { v, detailMix: { rate: 0.75, donors: { shell: 0.5, 'iziz-vernacular': 0.5 } } }]);
  }
}

const bannedFails = [], xmodFails = [], hollowFails = [];
for (const [key, o] of cases) {
  const sc0 = {};
  for (const n of BANNED_ITEMS) sc0[n] = (KIT.items[n] || []).length;
  const j0 = VHOLLOW.jobs.length;
  const G = VERN.place(scene, key, 0, 0, 0, o);
  if (!G || !G.userData || !G.userData.xmod) xmodFails.push(key + ':' + JSON.stringify(o));
  for (const bn of BANNED_ITEMS) {
    if (((KIT.items[bn] || []).length - sc0[bn]) > 0) bannedFails.push(key + '(' + JSON.stringify(o) + '): ' + bn);
  }
  const H = G && G.userData && G.userData.xmod;
  if (H && H.frame.hollow && VHOLLOW.jobs.length <= j0) {
    hollowFails.push(key + '(' + H.frame.kind + '): missing VHOLLOW job');
  }
}

T.ok('zero runtime reportErr calls across 34 PYLMOD placements', errs.length === 0, errs.slice(0, 4).join(' || '));
T.ok('every placement sets G.userData.xmod', xmodFails.length === 0, xmodFails.slice(0, 4).join(', '));
T.ok('zero pitched thatch/shingle or opaque dark-void items emitted', bannedFails.length === 0, bannedFails.slice(0, 4).join(', '));
T.ok('all enclosed PYLMOD frames register VHOLLOW interior jobs', hollowFails.length === 0, hollowFails.slice(0, 4).join(', '));
T.done();
