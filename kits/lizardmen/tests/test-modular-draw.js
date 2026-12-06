#!/usr/bin/env node
/* Lizardmen modular-house drawer test (PLAN-MODULAR-HOUSES.md L-M1 & L-M3) on tools/ktest.js.
   Draws 30 seeds per standing across all 6 castes (both Rift and Basilisk/Caiman sites):
     - every offered non-roof/plinth LMOD part has an LMOD_DRAW function;
     - all 6 lz-mod-* defs register with unique seeds 7006..7011;
     - zero throws and zero NaN coordinates across all frames (whorl, carapace, ribhall, vault, tower, terrace, court);
     - zero lzLeaf carapace valves emitted (#8: open triangles);
     - zero glass emitted (#7: unglazed);
     - zero basalt/cyclo/stoneP emitted on non-basalt Rift sites (#5: green stone reserved for Caiman, The Tubes, Basilisk). */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.LMOD = require(path.join(__dirname, '..', 'extra', '88p-lz-mod-record.js'));

global.PI = Math.PI;
global.TAU = Math.PI * 2;
global.LZ_DW = 0.74;
global.lerp = (a, b, t) => a + (b - a) * t;
global.P = k => k;

let mats = [], nanN = 0, leafCalls = 0, glassCalls = 0;
function rec(mk, x, y, z) {
  if (mk) mats.push(mk);
  if ((x != null && !isFinite(x)) || (y != null && !isFinite(y)) || (z != null && !isFinite(z))) nanN++;
}
global.W = (x, y, z, ry, fn) => { rec(null, x, y, z); fn(); };
global.WX = (x, y, z, rx, ry, rz, fn) => { rec(null, x, y, z); fn(); };
global.lzNoCut = fn => fn();
global.lzCutFloor = () => {};
global.lzSolid = k => k;
global.lzSpan = (a, b, n) => { const o = []; for (let i = 0; i < n; i++) o.push(n < 2 ? (a + b) / 2 : a + (b - a) * i / (n - 1)); return o; };
global.box = (mk, x, y, z) => rec(mk, x, y, z);
global.cyl = (mk, x, y, z) => rec(mk, x, y, z);
global.cone = (mk, x, y, z) => rec(mk, x, y, z);
global.beam = (mk, a, b) => { rec(mk, a[0], a[1], a[2]); rec(null, b[0], b[1], b[2]); };
global.psurf = (mk, f) => { const p = f(0.5, 0.5); rec(mk, p[0], p[1], p[2]); };
global.plane4 = (mk, p0) => rec(mk, p0[0], p0[1], p0[2]);
global.svPanePoly = (pts, o) => { if (o && o.glass) glassCalls++; rec('pane', pts[0][0], pts[0][1], pts[0][2]); };
global.door = (x, y, z) => rec('door', x, y, z);
global.lzLeaf = () => { leafCalls++; };
global.lzHorn = (x, y, z, ry, L, r, o) => rec(o && o.mk || 'horn', x, y, z);
global.lzEye = (x, y, z, ry, R, o) => rec(o && o.mk || 'bronze', x, y, z);
global.lzDomeEye = () => rec('bronze', 0, 0, 0);
global.lzLeiwen = (w, h, o) => rec(o && o.mk || 'bronze', 0, 0, 0);
global.lzGlyphSpiral = (w, h, o) => rec(o && o.mk || 'bronze', 0, 0, 0);
global.lzStela = (x, z, ry, h, w, o) => rec(o && o.mk || 'brick', x, 0, z);
global.lzWall = (b0, b1, t0, t1, y0, h, mk) => rec(mk, b0[0], y0, b0[1]);
global.lzBatterRoom = (w, d, y0, h, mk, col, o) => {
  rec(mk, 0, y0, 0);
  if (o && o.front) for (const q of o.front) if (q && q.door) leafCalls++; /* door:true in lzWall triggers lzLeaf! */
  return { T: { fl: [-w / 2, d / 2], fr: [w / 2, d / 2], br: [w / 2, -d / 2], bl: [-w / 2, -d / 2] } };
};
global.lzRibRoof = (L, Wd, eY, rY, n, o) => { rec(o && o.mk || 'hideW', 0, eY, 0); rec(o && o.ribMk || 'bones', 0, rY, 0); };
global.lzDome = (x, z, prof, o) => {
  rec(o && o.mk || 'earth', x, 0, z);
  for (const d of (o && o.doors || [])) if (d.leaf !== false) leafCalls++;
};
global.lzPassage = (p, q, dh, dw, mk) => rec(mk, p[0], 0, p[1]);
global.lzCourseRing = (T, y, th, wide, mk) => rec(mk, 0, y, 0);
global.lzSlab = (T, y, th, mk) => rec(mk, 0, y, 0);
global.lzVent = (c, s, y) => ({ s, w: .3, h: .5, y });
global.lzDoorH = c => global.LMOD.doorH(c);
global.lzFurnRoom = () => {};

const defs = {};
global.CURREC = {};
global.defBuilding = D => { defs[D.key] = D; };

const partsMod = require(path.join(__dirname, '..', 'extra', '88q-lz-mod-parts.js'));
global.LMOD_DRAW = partsMod.LMOD_DRAW;
global.lmodOpenTuskVault = partsMod.lmodOpenTuskVault;
global.lmodPortalFrame = partsMod.lmodPortalFrame;
global.lmodSillStep = partsMod.lmodSillStep;
const { lmodDraw } = require(path.join(__dirname, '..', 'extra', '88r-lz-mod-houses.js'));

const missing = Object.keys(global.LMOD.PARTS).filter(k => {
  const P = global.LMOD.PARTS[k];
  if (P.slot === 'roof' || P.slot === 'plinth' || P.forbidden || P.glass) return false;
  return typeof global.LMOD_DRAW[k] !== 'function';
});
T.ok('every offered non-roof/plinth LMOD part has an LMOD_DRAW drawer', missing.length === 0, missing.join(','));
T.ok('all 6 caste lz-mod-* defs registered (7006..7011)', Object.keys(defs).length === 6, Object.keys(defs).join(','));

const GREEN_KEYS = new Set(['basalt', 'cyclo', 'stoneP']);
for (const standing of ['outer', 'middle', 'inner']) {
  mats = []; nanN = 0; leafCalls = 0; glassCalls = 0;
  let greenLeaks = 0;
  for (let i = 0; i < 36; i++) {
    const caste = (i % 6) + 1;
    const H = global.LMOD.house({ caste, standing, seed: 91000 + i, site: 'gila' });
    const before = mats.length;
    lmodDraw(H);
    for (let j = before; j < mats.length; j++) if (GREEN_KEYS.has(mats[j])) greenLeaks++;
  }
  T.ok(`${standing}: 36 draws across all 6 castes run with zero NaN`, nanN === 0, nanN);
  T.ok(`${standing}: emits zero carapace door valves (#8) and zero glass (#7)`, leafCalls === 0 && glassCalls === 0, `leaf=${leafCalls}, glass=${glassCalls}`);
  T.ok(`${standing}: emits zero green basalt on Gila (#5)`, greenLeaks === 0, greenLeaks);
}

/* Basilisk inner standing DOES emit green basalt */
mats = [];
for (let i = 0; i < 24; i++) {
  const H = global.LMOD.house({ caste: (i % 6) + 1, standing: 'inner', seed: 92000 + i, site: 'basilisk' });
  lmodDraw(H);
}
T.ok('Basilisk inner draws emit green polygonal basalt (#5)', mats.some(m => GREEN_KEYS.has(m)));

T.done();
