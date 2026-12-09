#!/usr/bin/env python3
"""3D Connected-Component Floating Geometry, Whole-Piece Levitation, Footprint-Leak & Hollow-Flush Gate (Checks 2 & 3).

    python3 tools/check_kit_floating.py                     # check all kits against tools/check_kit_floating_baseline.json
    python3 tools/check_kit_floating.py --list              # print all findings with piece & cluster coordinates
    python3 tools/check_kit_floating.py --write-baseline    # update baseline after shrinking findings
    python3 tools/check_kit_floating.py <kitId ...>         # audit specific kit(s) directly (prints full detail)
    python3 tools/check_kit_floating.py --include-low       # also report LOW (0.08–0.15 m) gaps alongside MED/HIGH (>= 0.15 m)
    python3 tools/check_kit_floating.py --json <out.json>   # write full structured per-kit/per-piece report JSON

Runs in pure Node + Three.js across worker threads (no GPU or browser required):
  - BUILD_ABORT      `proto(key, 0)` threw, grew `api.errors` (`reportErr`), or left unflushed `C.hollow` walls.
  - WHOLE_FLOAT      `pieceMinY > 0.15 m` unless piece/kit metadata declares `aerial: true` or `hanging: true`.
  - FOOTPRINT_LEAK   Opaque cluster XZ centroid lies `> max(w, d) * 1.5` outside declared `[w, d]` footprint.
  - FLOATING_HIGH    Ungrounded opaque connected cluster with `minGap >= 0.30 m` (and `minY > 0.15 m`).
  - FLOATING_MED     Ungrounded opaque connected cluster with `0.15 m <= minGap < 0.30 m` (and `minY > 0.15 m`).
"""
import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
if HERE not in sys.path:
    sys.path.insert(0, HERE)

import kit_pack
import ratchet

NAME = 'check_kit_floating'

FLOATING_AUDIT_RUNNER = r'''
const fs = require('fs');
const path = require('path');
const vm = require('vm');

const cfg = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));

function mk2D() {
  return {
    canvas: { width: 64, height: 64 }, fillStyle: '#000', strokeStyle: '#000', lineWidth: 1, globalAlpha: 1,
    globalCompositeOperation: 'source-over', font: '10px sans-serif', textAlign: 'left', textBaseline: 'alphabetic',
    fillRect() {}, clearRect() {}, strokeRect() {}, beginPath() {}, closePath() {}, moveTo() {}, lineTo() {},
    bezierCurveTo() {}, quadraticCurveTo() {}, arc() {}, arcTo() {}, ellipse() {}, rect() {}, fill() {}, stroke() {},
    clip() {}, save() {}, restore() {}, translate() {}, rotate() {}, scale() {}, setTransform() {}, transform() {},
    fillText() {}, strokeText() {}, measureText(s) { return { width: String(s || '').length * 6 }; },
    drawImage() {}, putImageData() {}, setLineDash() {},
    createLinearGradient() { return { addColorStop() {} }; },
    createRadialGradient() { return { addColorStop() {} }; },
    createPattern() { return {}; },
    createImageData(w, h) { const n = Math.max(4, (w | 0) * (h | 0) * 4); return { width: w | 0, height: h | 0, data: new Uint8ClampedArray(n) }; },
    getImageData(x, y, w, h) { const n = Math.max(4, (w | 0) * (h | 0) * 4); return { width: w | 0, height: h | 0, data: new Uint8ClampedArray(n) }; }
  };
}

class MockImage {
  constructor() { this.width = 16; this.height = 16; this.naturalWidth = 16; this.complete = true; this._src = ''; }
  set src(v) { this._src = v; if (typeof this.onload === 'function') this.onload(); }
  get src() { return this._src; }
  addEventListener() {}
  removeEventListener() {}
}

function makeSandbox() {
  const sb = {
    console: { log() {}, warn() {}, error() {} },
    Math, Date, JSON, Object, Array, String, Number, Boolean, RegExp, Error, TypeError, RangeError,
    Map, Set, WeakMap, WeakSet, Promise, Symbol, Proxy, Reflect, Buffer,
    ArrayBuffer, DataView, Int8Array, Uint8Array, Uint8ClampedArray, Int16Array, Uint16Array, Int32Array, Uint32Array, Float32Array, Float64Array,
    TextEncoder, TextDecoder,
    parseInt, parseFloat, isNaN, isFinite, encodeURIComponent, decodeURIComponent,
    setTimeout, clearTimeout, performance: { now: () => 0 },
    addEventListener() {}, removeEventListener() {},
    Image: MockImage, HTMLCanvasElement: function () {}, HTMLImageElement: MockImage,
    location: { search: '', hash: '', pathname: '/', href: 'http://localhost/' },
    navigator: { userAgent: 'node' },
    _KP_STRICT: true,
    document: {
      createElement(tag) {
        if (String(tag).toLowerCase() === 'canvas') return { width: 64, height: 64, style: {}, getContext: mk2D, toDataURL: () => 'data:image/png;base64,' };
        return { style: {}, appendChild() {}, setAttribute() {}, addEventListener() {}, classList: { add() {}, remove() {} } };
      },
      createElementNS(_ns, tag) { return this.createElement(tag); },
      getElementById() { return { style: {}, textContent: '', innerHTML: '', appendChild() {}, addEventListener() {}, classList: { add() {}, remove() {} } }; },
      querySelector() { return null; },
      querySelectorAll() { return []; },
      addEventListener() {},
      body: { appendChild() {}, style: {} },
      head: { appendChild() {} },
      documentElement: { style: {} }
    }
  };
  sb.globalThis = sb;
  sb.window = sb;
  sb.self = sb;
  vm.createContext(sb);
  for (const f of cfg.preload) {
    vm.runInContext(fs.readFileSync(f, 'utf8'), sb, { filename: path.basename(f) });
  }
  return sb;
}

// Decompose a BufferGeometry in its LOCAL space into topological connected components (5 mm weld).
// Cached on WeakMap(geometry) so InstancedMesh with 500 instances decomposes local topology only once!
const geoCompCache = new WeakMap();
function getLocalGeoComponents(geo) {
  let cached = geoCompCache.get(geo);
  if (cached) return cached;
  const pos = geo && geo.attributes && geo.attributes.position;
  if (!pos || pos.count < 3) {
    geoCompCache.set(geo, []);
    return [];
  }
  const pa = pos.array;
  const idx = geo.index ? geo.index.array : null;
  const nTri = idx ? Math.floor(idx.length / 3) : Math.floor(pos.count / 3);
  if (nTri <= 0) {
    geoCompCache.set(geo, []);
    return [];
  }
  const parent = new Int32Array(nTri);
  for (let i = 0; i < nTri; i++) parent[i] = i;
  const find = x => {
    while (parent[x] !== x) { parent[x] = parent[parent[x]]; x = parent[x]; }
    return x;
  };
  const unite = (a, b) => {
    const ra = find(a), rb = find(b);
    if (ra !== rb) parent[rb] = ra;
  };
  const vMap = new Map();
  for (let t = 0; t < nTri; t++) {
    const i0 = idx ? idx[t * 3] : t * 3;
    const i1 = idx ? idx[t * 3 + 1] : t * 3 + 1;
    const i2 = idx ? idx[t * 3 + 2] : t * 3 + 2;
    const vs = [i0, i1, i2];
    for (let k = 0; k < 3; k++) {
      const vi = vs[k] * 3;
      const vx = pa[vi], vy = pa[vi + 1], vz = pa[vi + 2];
      if (!Number.isFinite(vx) || !Number.isFinite(vy) || !Number.isFinite(vz)) continue;
      const key = Math.round(vx * 200) + ',' + Math.round(vy * 200) + ',' + Math.round(vz * 200);
      const prev = vMap.get(key);
      if (prev !== undefined) unite(t, prev);
      else vMap.set(key, t);
    }
  }
  const groups = new Map();
  for (let t = 0; t < nTri; t++) {
    const r = find(t);
    let arr = groups.get(r);
    if (!arr) { arr = []; groups.set(r, arr); }
    const i0 = (idx ? idx[t * 3] : t * 3) * 3;
    const i1 = (idx ? idx[t * 3 + 1] : t * 3 + 1) * 3;
    const i2 = (idx ? idx[t * 3 + 2] : t * 3 + 2) * 3;
    arr.push(
      pa[i0], pa[i0 + 1], pa[i0 + 2],
      pa[i1], pa[i1 + 1], pa[i1 + 2],
      pa[i2], pa[i2 + 1], pa[i2 + 2]
    );
  }
  const comps = [];
  for (const coords of groups.values()) {
    comps.push(new Float32Array(coords));
  }
  geoCompCache.set(geo, comps);
  return comps;
}

function isMeshTransparentOrFloatingOk(mesh, mat) {
  const ud = (mesh && mesh.userData) || {};
  if (ud.floatingOk) return true;
  const m = Array.isArray(mat) ? mat[0] : mat;
  if (!m) return false;
  const mud = m.userData || {};
  if (mud.floatingOk) return true;
  if (m.transparent === true) return true;
  if (m.opacity != null && m.opacity < 0.95) return true;
  const label = String((m.name || '') + ' ' + (mud.fam || '') + ' ' + (mesh.name || '')).toLowerCase();
  if (/\b(smoke|steam|vapor|plume|cloud|mist|fog|haze|glow_beam|light_cone|flame|fire|spark)\b/.test(label)) return true;
  return false;
}

function boxGap3D(a, b) {
  const dx = Math.max(0, a.minX - b.maxX, b.minX - a.maxX);
  const dy = Math.max(0, a.minY - b.maxY, b.minY - a.maxY);
  const dz = Math.max(0, a.minZ - b.maxZ, b.minZ - a.maxZ);
  return Math.hypot(dx, dy, dz);
}

function islandsTouchOrGap(A, B, tol) {
  if (A.minX - tol > B.maxX || B.minX - tol > A.maxX ||
      A.minY - tol > B.maxY || B.minY - tol > A.maxY ||
      A.minZ - tol > B.maxZ || B.minZ - tol > A.maxZ) {
    return false;
  }
  if (!A.triBoxes && !B.triBoxes) return true;
  if (A.triBoxes && !B.triBoxes) {
    const tb = A.triBoxes;
    for (let i = 0; i < tb.length; i += 6) {
      if (tb[i] - tol <= B.maxX && B.minX - tol <= tb[i + 3] &&
          tb[i + 1] - tol <= B.maxY && B.minY - tol <= tb[i + 4] &&
          tb[i + 2] - tol <= B.maxZ && B.minZ - tol <= tb[i + 5]) return true;
    }
    return false;
  }
  if (!A.triBoxes && B.triBoxes) return islandsTouchOrGap(B, A, tol);
  // Both have triBoxes: iterate smaller against larger's AABB filter
  const small = A.triBoxes.length <= B.triBoxes.length ? A : B;
  const big = small === A ? B : A;
  const sb = small.triBoxes, bb = big.triBoxes;
  for (let i = 0; i < sb.length; i += 6) {
    const sx0 = sb[i], sy0 = sb[i + 1], sz0 = sb[i + 2], sx1 = sb[i + 3], sy1 = sb[i + 4], sz1 = sb[i + 5];
    if (sx0 - tol > big.maxX || big.minX - tol > sx1 ||
        sy0 - tol > big.maxY || big.minY - tol > sy1 ||
        sz0 - tol > big.maxZ || big.minZ - tol > sz1) continue;
    for (let j = 0; j < bb.length; j += 6) {
      if (sx0 - tol <= bb[j + 3] && bb[j] - tol <= sx1 &&
          sy0 - tol <= bb[j + 4] && bb[j + 1] - tol <= sy1 &&
          sz0 - tol <= bb[j + 5] && bb[j + 2] - tol <= sz1) return true;
    }
  }
  return false;
}

function minIslandDistance(A, B) {
  const coarse = boxGap3D(A, B);
  if (!A.triBoxes && !B.triBoxes) return coarse;
  if (A.triBoxes && !B.triBoxes) {
    let best = Infinity;
    const tb = A.triBoxes;
    for (let i = 0; i < tb.length; i += 6) {
      const dx = Math.max(0, tb[i] - B.maxX, B.minX - tb[i + 3]);
      const dy = Math.max(0, tb[i + 1] - B.maxY, B.minY - tb[i + 4]);
      const dz = Math.max(0, tb[i + 2] - B.maxZ, B.minZ - tb[i + 5]);
      const d = Math.hypot(dx, dy, dz);
      if (d < best) best = d;
    }
    return best;
  }
  if (!A.triBoxes && B.triBoxes) return minIslandDistance(B, A);
  return coarse;
}

function auditPiece(THREE, kitId, kitSpec, key, pInfo, grp) {
  grp.updateMatrixWorld(true);
  const islands = [];
  const m4 = new THREE.Matrix4();

  const emitIslandFromLocal = (localTris, worldMat, transOk, tag) => {
    const e = worldMat.elements;
    const m00 = e[0], m01 = e[4], m02 = e[8], m03 = e[12];
    const m10 = e[1], m11 = e[5], m12 = e[9], m13 = e[13];
    const m20 = e[2], m21 = e[6], m22 = e[10], m23 = e[14];
    let minX = Infinity, minY = Infinity, minZ = Infinity;
    let maxX = -Infinity, maxY = -Infinity, maxZ = -Infinity;
    const nFloats = localTris.length;
    const nTri = nFloats / 9;
    const worldTris = new Float32Array(nFloats);
    for (let i = 0; i < nFloats; i += 3) {
      const lx = localTris[i], ly = localTris[i + 1], lz = localTris[i + 2];
      const wx = m00 * lx + m01 * ly + m02 * lz + m03;
      const wy = m10 * lx + m11 * ly + m12 * lz + m13;
      const wz = m20 * lx + m21 * ly + m22 * lz + m23;
      worldTris[i] = wx; worldTris[i + 1] = wy; worldTris[i + 2] = wz;
      if (wx < minX) minX = wx; if (wx > maxX) maxX = wx;
      if (wy < minY) minY = wy; if (wy > maxY) maxY = wy;
      if (wz < minZ) minZ = wz; if (wz > maxZ) maxZ = wz;
    }
    if (!Number.isFinite(minX)) return;
    const diag = Math.hypot(maxX - minX, maxY - minY, maxZ - minZ);
    let triBoxes = null;
    if (nTri > 12 && diag > 2.0) {
      triBoxes = new Float32Array(nTri * 6);
      for (let t = 0; t < nTri; t++) {
        const b = t * 9, o = t * 6;
        const ax = worldTris[b], ay = worldTris[b + 1], az = worldTris[b + 2];
        const bx = worldTris[b + 3], by = worldTris[b + 4], bz = worldTris[b + 5];
        const cx = worldTris[b + 6], cy = worldTris[b + 7], cz = worldTris[b + 8];
        triBoxes[o] = Math.min(ax, bx, cx);
        triBoxes[o + 1] = Math.min(ay, by, cy);
        triBoxes[o + 2] = Math.min(az, bz, cz);
        triBoxes[o + 3] = Math.max(ax, bx, cx);
        triBoxes[o + 4] = Math.max(ay, by, cy);
        triBoxes[o + 5] = Math.max(az, bz, cz);
      }
    }
    islands.push({
      id: islands.length,
      minX, minY, minZ, maxX, maxY, maxZ,
      tris: nTri,
      transOk,
      tag,
      triBoxes
    });
  };

  grp.traverse(obj => {
    if (obj.visible === false) return;
    if (!obj.isMesh || !obj.geometry) return;
    let p = obj.parent;
    while (p) { if (p.visible === false) return; p = p.parent; }
    const comps = getLocalGeoComponents(obj.geometry);
    if (!comps.length) return;
    const transOk = isMeshTransparentOrFloatingOk(obj, obj.material);
    const m0 = Array.isArray(obj.material) ? obj.material[0] : obj.material;
    const tag = String((obj.userData && obj.userData.kdef) || obj.name || (m0 && m0.userData && m0.userData.fam) || (m0 && m0.name) || 'mesh');
    if (obj.isInstancedMesh) {
      const cnt = obj.count != null ? obj.count : 0;
      for (let ii = 0; ii < cnt; ii++) {
        obj.getMatrixAt(ii, m4);
        m4.premultiply(obj.matrixWorld);
        for (const c of comps) emitIslandFromLocal(c, m4, transOk, tag);
      }
    } else {
      for (const c of comps) emitIslandFromLocal(c, obj.matrixWorld, transOk, tag);
    }
  });

  if (!islands.length) {
    return { pieceMinY: 0, pieceMaxY: 0, wholeFloat: false, leaks: [], floating: [] };
  }

  let pieceMinY = Infinity, pieceMaxY = -Infinity;
  let pieceMinZ = Infinity, pieceMaxZ = -Infinity, pieceMinX = Infinity, pieceMaxX = -Infinity;
  for (const isl of islands) {
    if (isl.transOk) continue;
    if (isl.minY < pieceMinY) pieceMinY = isl.minY;
    if (isl.maxY > pieceMaxY) pieceMaxY = isl.maxY;
    if (isl.minX < pieceMinX) pieceMinX = isl.minX;
    if (isl.maxX > pieceMaxX) pieceMaxX = isl.maxX;
    if (isl.minZ < pieceMinZ) pieceMinZ = isl.minZ;
    if (isl.maxZ > pieceMaxZ) pieceMaxZ = isl.maxZ;
  }
  if (!Number.isFinite(pieceMinY)) {
    for (const isl of islands) {
      if (isl.minY < pieceMinY) pieceMinY = isl.minY;
      if (isl.maxY > pieceMaxY) pieceMaxY = isl.maxY;
    }
  }

  const ud = (grp && grp.userData) || {};
  const pTags = (pInfo && pInfo.tags) || {};
  const isAerial = !!(ud.aerial || ud.hanging || pTags.aerial || pTags.hanging || (pInfo && (pInfo.aerial || pInfo.hanging)) || kitSpec.aerial);
  const isRockCut = !!(ud.rockCut || pTags.rockCut || (pInfo && pInfo.rockCut) || kitSpec.rock_cut);

  const wholeFloat = !isAerial && pieceMinY > 0.15;

  // Footprint leak check
  const declW = Math.max(+(pInfo && pInfo.w) || 6, +(pInfo && pInfo.fw) || 0);
  const declD = Math.max(+(pInfo && pInfo.d) || 6, +(pInfo && pInfo.fd) || 0);
  const leakMargin = Math.max(declW, declD) * 1.5;
  const leaks = [];
  for (const isl of islands) {
    if (isl.transOk) continue;
    const cx = 0.5 * (isl.minX + isl.maxX), cz = 0.5 * (isl.minZ + isl.maxZ);
    if (Math.abs(cx) > declW * 0.5 + leakMargin || Math.abs(cz) > declD * 0.5 + leakMargin) {
      leaks.push({
        cx: +cx.toFixed(2), cz: +cz.toFixed(2),
        minY: +isl.minY.toFixed(2), tris: isl.tris, tag: isl.tag
      });
    }
  }

  // Contact graph via 2.0 m spatial hash grid + Union-Find (zero Set memory overhead)
  const TOUCH_TOL = 0.08;
  const CELL = 2.0;
  const n = islands.length;
  const dsu = new Int32Array(n);
  for (let i = 0; i < n; i++) dsu[i] = i;
  const dsuFind = x => {
    while (dsu[x] !== x) { dsu[x] = dsu[dsu[x]]; x = dsu[x]; }
    return x;
  };
  const dsuUnite = (a, b) => {
    const ra = dsuFind(a), rb = dsuFind(b);
    if (ra !== rb) dsu[rb] = ra;
  };

  const grid = new Map();
  const bigIslands = [];
  for (let i = 0; i < n; i++) {
    const A = islands[i];
    const gx0 = Math.floor((A.minX - TOUCH_TOL) / CELL), gx1 = Math.floor((A.maxX + TOUCH_TOL) / CELL);
    const gy0 = Math.floor((A.minY - TOUCH_TOL) / CELL), gy1 = Math.floor((A.maxY + TOUCH_TOL) / CELL);
    const gz0 = Math.floor((A.minZ - TOUCH_TOL) / CELL), gz1 = Math.floor((A.maxZ + TOUCH_TOL) / CELL);
    const nCells = (gx1 - gx0 + 1) * (gy1 - gy0 + 1) * (gz1 - gz0 + 1);
    if (nCells > 1500) {
      bigIslands.push(i);
      continue;
    }
    for (let gx = gx0; gx <= gx1; gx++) {
      for (let gy = gy0; gy <= gy1; gy++) {
        for (let gz = gz0; gz <= gz1; gz++) {
          const gk = gx + ',' + gy + ',' + gz;
          let bucket = grid.get(gk);
          if (!bucket) { bucket = []; grid.set(gk, bucket); }
          bucket.push(i);
        }
      }
    }
  }

  const tryLink = (i, j) => {
    if (i === j || dsuFind(i) === dsuFind(j)) return;
    if (islandsTouchOrGap(islands[i], islands[j], TOUCH_TOL)) {
      dsuUnite(i, j);
    }
  };

  for (const bucket of grid.values()) {
    const bl = bucket.length;
    for (let a = 0; a < bl; a++) {
      const ia = bucket[a];
      for (let b = a + 1; b < bl; b++) tryLink(ia, bucket[b]);
    }
  }
  for (const bi of bigIslands) {
    for (let j = 0; j < n; j++) tryLink(bi, j);
  }

  const groundY = Math.max(0.15, pieceMinY + 0.15);
  const groundedRoots = new Set();
  for (let i = 0; i < n; i++) {
    const A = islands[i];
    let grounded = A.minY <= groundY;
    if (!grounded && isRockCut) {
      if (A.minZ <= pieceMinZ + 0.85 || A.maxZ >= pieceMaxZ - 0.85 ||
          A.minX <= pieceMinX + 0.85 || A.maxX >= pieceMaxX - 0.85 ||
          A.maxY >= pieceMaxY - 0.45) {
        grounded = true;
      }
    }
    if (grounded) groundedRoots.add(dsuFind(i));
  }

  // Group unreached islands by DSU root
  const reachedList = [];
  const floatGroups = new Map();
  for (let i = 0; i < n; i++) {
    const r = dsuFind(i);
    if (groundedRoots.has(r)) {
      if (!islands[i].transOk) reachedList.push(islands[i]);
    } else {
      let arr = floatGroups.get(r);
      if (!arr) { arr = []; floatGroups.set(r, arr); }
      arr.push(i);
    }
  }

  const floating = [];
  for (const comp of floatGroups.values()) {
    const allTrans = comp.every(idx => islands[idx].transOk);
    if (allTrans) continue;
    let cMinX = Infinity, cMinY = Infinity, cMinZ = Infinity;
    let cMaxX = -Infinity, cMaxY = -Infinity, cMaxZ = -Infinity;
    let cTris = 0;
    const tags = new Set();
    for (const idx of comp) {
      const A = islands[idx];
      if (A.minX < cMinX) cMinX = A.minX; if (A.maxX > cMaxX) cMaxX = A.maxX;
      if (A.minY < cMinY) cMinY = A.minY; if (A.maxY > cMaxY) cMaxY = A.maxY;
      if (A.minZ < cMinZ) cMinZ = A.minZ; if (A.maxZ > cMaxZ) cMaxZ = A.maxZ;
      cTris += A.tris;
      tags.add(A.tag);
    }
    if (cMinY <= 0.15) continue;
    let minGap = cMinY;
    for (const idx of comp) {
      const A = islands[idx];
      for (const R of reachedList) {
        const g = minIslandDistance(A, R);
        if (g < minGap) minGap = g;
      }
    }
    if (minGap >= 0.08) {
      const sev = minGap >= 0.30 ? 'HIGH' : (minGap >= 0.15 ? 'MED' : 'LOW');
      floating.push({
        sev,
        gap: +minGap.toFixed(3),
        minY: +cMinY.toFixed(2),
        size: [+(cMaxX - cMinX).toFixed(2), +(cMaxY - cMinY).toFixed(2), +(cMaxZ - cMinZ).toFixed(2)],
        center: [+(0.5 * (cMinX + cMaxX)).toFixed(2), +(0.5 * (cMinY + cMaxY)).toFixed(2), +(0.5 * (cMinZ + cMaxZ)).toFixed(2)],
        tris: cTris,
        tags: Array.from(tags).slice(0, 4)
      });
    }
  }
  floating.sort((a, b) => b.gap - a.gap);

  return {
    pieceMinY: +pieceMinY.toFixed(3),
    pieceMaxY: +pieceMaxY.toFixed(3),
    wholeFloat,
    leaks,
    floating
  };
}

const out = {};
for (const item of cfg.items) {
  const sb = makeSandbox();
  try {
    vm.runInContext(fs.readFileSync(item.bundleFile, 'utf8'), sb, { filename: item.id + '.bundle.js' });
  } catch (e) {
    out[item.id] = { ok: false, error: 'bundle load failed: ' + String((e && e.stack) || e) };
    continue;
  }
  const api = sb.KRATOR_KITS && sb.KRATOR_KITS.getLoaded && sb.KRATOR_KITS.getLoaded(item.id);
  if (!api || typeof api.dims !== 'function' || typeof api.proto !== 'function') {
    out[item.id] = { ok: false, error: 'KRATOR_KITS did not register ' + item.id };
    continue;
  }
  const dims = api.dims() || {};
  const keys = Object.keys(dims);
  const piecesOut = {};
  for (const key of keys) {
    const errs = Array.isArray(api.errors) ? api.errors : [];
    const e0 = errs.length;
    let grp = null;
    let buildErr = null;
    try {
      grp = api.proto(key, 0);
    } catch (e) {
      buildErr = String((e && e.stack) || e);
    }
    if (!buildErr && errs.length > e0) {
      buildErr = errs.slice(e0).join(' | ');
    }
    if (!buildErr && !grp) {
      buildErr = 'proto() returned null';
    }
    if (buildErr) {
      piecesOut[key] = { abort: buildErr.slice(0, 400) };
      continue;
    }
    piecesOut[key] = auditPiece(sb.THREE, item.id, item.spec || {}, key, dims[key] || {}, grp);
  }
  out[item.id] = { ok: true, pieceCount: keys.length, pieces: piecesOut };
}
process.stdout.write(JSON.stringify(out));
'''


def _run_batch(batch_specs):
    node = kit_pack.find_node()
    preload = [
        kit_pack.find_three(),
        os.path.join(ROOT, 'core', 'kits', '10-core-kits.js'),
    ]
    with tempfile.TemporaryDirectory(prefix='kit_float_') as td:
        items = []
        for spec in batch_specs:
            kid = spec['id']
            js, _ = kit_pack.bundle(kid)
            bf = os.path.join(td, kid + '.bundle.js')
            with open(bf, 'w', encoding='utf-8', newline='\n') as fh:
                fh.write(js)
            items.append({
                'id': kid,
                'bundleFile': bf,
                'spec': {
                    'aerial': bool(spec.get('aerial')),
                    'rock_cut': bool(spec.get('rock_cut')),
                },
            })
        cfg_p = os.path.join(td, 'cfg.json')
        run_p = os.path.join(td, 'runner.js')
        with open(cfg_p, 'w', encoding='utf-8', newline='\n') as fh:
            json.dump({'preload': preload, 'items': items}, fh)
        with open(run_p, 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(FLOATING_AUDIT_RUNNER)
        r = subprocess.run(
            [node, '--max-old-space-size=4096', run_p, cfg_p],
            capture_output=True, text=True, encoding='utf-8', errors='replace', timeout=300
        )
        if r.returncode != 0:
            raise RuntimeError(f'floating audit batch {[s["id"] for s in batch_specs]} failed:\n{r.stderr[-2000:] or r.stdout[-2000:]}')
        return json.loads(r.stdout)


def audit_kits(only_ids=None, workers=6):
    specs = [s for s in kit_pack.KITS if not only_ids or s['id'] in only_ids]
    batches = [specs[i:i + 3] for i in range(0, len(specs), 3)]
    merged = {}
    with ThreadPoolExecutor(max_workers=min(workers, max(1, len(batches)))) as ex:
        futs = {ex.submit(_run_batch, b): b for b in batches}
        for fut in as_completed(futs):
            merged.update(fut.result())
    return merged


def summarize_findings(raw_results, include_low=False):
    findings = {}
    detail = {}

    def add(key, msg, n=1):
        findings[key] = findings.get(key, 0) + n
        detail.setdefault(key, []).append(msg)

    for kid in sorted(raw_results):
        kres = raw_results[kid]
        if not kres.get('ok'):
            add(f'{kid}: BUNDLE_ERROR', kres.get('error', 'unknown'))
            continue
        for pkey, pres in sorted((kres.get('pieces') or {}).items()):
            if pres.get('abort'):
                add(f'{kid}: BUILD_ABORT', f'{pkey}: {pres["abort"]}')
                continue
            if pres.get('wholeFloat'):
                add(f'{kid}: WHOLE_FLOAT', f'{pkey}: pieceMinY={pres["pieceMinY"]}m .. {pres["pieceMaxY"]}m')
            if pres.get('leaks'):
                worst = pres['leaks'][0]
                add(f'{kid}: FOOTPRINT_LEAK', f'{pkey}: {len(pres["leaks"])} leaked island(s), e.g. ({worst["cx"]}, {worst["cz"]}) tag={worst["tag"]}')
            fl = pres.get('floating') or []
            high = [c for c in fl if c['sev'] == 'HIGH']
            med = [c for c in fl if c['sev'] == 'MED']
            low = [c for c in fl if c['sev'] == 'LOW']
            if high:
                w = high[0]
                add(f'{kid}: FLOATING_HIGH', f'{pkey}: {len(high)} HIGH cluster(s), maxGap={w["gap"]}m at {w["center"]} size={w["size"]} tags={w["tags"]}')
            elif med:
                w = med[0]
                add(f'{kid}: FLOATING_MED', f'{pkey}: {len(med)} MED cluster(s), maxGap={w["gap"]}m at {w["center"]} size={w["size"]} tags={w["tags"]}')
            elif include_low and low:
                w = low[0]
                add(f'{kid}: FLOATING_LOW', f'{pkey}: {len(low)} LOW cluster(s), maxGap={w["gap"]}m at {w["center"]} size={w["size"]} tags={w["tags"]}')
    return findings, detail


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('kits', nargs='*', help='Optional kit IDs to audit directly')
    ap.add_argument('--list', action='store_true', help='List all findings')
    ap.add_argument('--write-baseline', action='store_true', help='Write tools/check_kit_floating_baseline.json')
    ap.add_argument('--include-low', action='store_true', help='Include LOW (0.08-0.15 m) gaps')
    ap.add_argument('--json', metavar='PATH', help='Write full structured JSON report to PATH')
    ap.add_argument('--workers', type=int, default=6, help='Parallel Node worker processes (default 6)')
    args = ap.parse_args(argv)

    if args.kits:
        unknown = [k for k in args.kits if k not in kit_pack.KIT_BY_ID]
        if unknown:
            print('unknown kit id(s): ' + ', '.join(unknown), file=sys.stderr)
            return 2
        raw = audit_kits(set(args.kits), workers=args.workers)
        if args.json:
            with open(args.json, 'w', encoding='utf-8', newline='\n') as fh:
                json.dump(raw, fh, indent=2)
        findings, detail = summarize_findings(raw, include_low=args.include_low)
        for k in sorted(findings):
            print(f'FAIL  {k}  x{findings[k]}')
            for ln in detail.get(k, []):
                print('    ' + ln)
        if not findings:
            print(f'{NAME}: PASS (0 floating/abort/leak findings across {len(args.kits)} kit(s))')
            return 0
        print(f'{NAME}: {sum(findings.values())} piece finding(s) across {len(findings)} keys')
        return 1

    raw = audit_kits(None, workers=args.workers)
    if args.json:
        with open(args.json, 'w', encoding='utf-8', newline='\n') as fh:
            json.dump(raw, fh, indent=2)
    findings, detail = summarize_findings(raw, include_low=args.include_low)
    r_flags = []
    if args.list:
        r_flags.append('--list')
    if args.write_baseline:
        r_flags.append('--write-baseline')
    return ratchet.main(NAME, findings, r_flags, detail, what='piece')


if __name__ == '__main__':
    sys.exit(main())
