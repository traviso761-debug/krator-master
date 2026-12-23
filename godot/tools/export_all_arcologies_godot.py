#!/usr/bin/env python3
"""Export all `kits/ancients` arcology targets and standalone settlement arcologies
into `godot/data/arcologies/{targets,settlements,tex,menagerie_manifest.json}` for
`res://arcology_menagerie.tscn`.

Features:
- Dynamically discovers all arcology targets from `kits/ancients/build.py` (`TARGET_OUT`)
  plus standalone settlement arcologies (`noahs-regret`, `floating-city`, `ledge`, `span`,
  `drum-city`, `torus-city`, `arcodiga-city`).
- Parallelized across Playwright Chromium workers using `NO_RENDER_INIT_JS` + `KSPIKE.gltf`.
- Extracts exact bounds (`aabb_min`, `aabb_max`, `span_m`, `height_m`, `ground_y`),
  natural `seating_mode`, up to 220 volumetric `box`/`cyl` structural colliders (`0` trimesh!),
  walkable deck spawn coordinates, and 5 curated camera presets per arcology.
- Builds shared `godot/data/arcologies/tex/` in `packFormat: 2` (`packVersion: 2`,
  `normalEncoding: "oct8"` hemi-octahedral normals + `mipVariance` roughness specular AA +
  concave cavity + Poisson height alpha) covering every library material across all exports.
"""
import argparse
import asyncio
import base64
import contextlib
import functools
import glob
import http.server
import importlib.util
import io
import json
import math
import os
import re
import shutil
import subprocess
import sys
import threading
import time

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, os.path.join(REPO, "tools"))
sys.path.insert(0, os.path.join(REPO, "tools", "textures"))

DEFAULT_CHROME = "/opt/ms-playwright/chromium-1255/chrome-linux64/chrome"
if not os.environ.get("KRATOR_CHROME") and os.path.isfile(DEFAULT_CHROME):
    os.environ["KRATOR_CHROME"] = DEFAULT_CHROME

OUT_ROOT = os.path.join(REPO, "godot", "data", "arcologies")
SPIKE_INJECT = [
    os.path.join(REPO, "godot", "tools", "vendor", "GLTFExporter.r128.js"),
    os.path.join(REPO, "godot", "tools", "spike_export.js"),
]

# Multi-building kit sheets and targets owned by dedicated single-arcology scenes
SKIP_ANCIENT_TARGETS = {
    "kit",
    "worn",
    "interiors",
    "alt-civic",
    "alt-domestic",
    "alt-towers",
    "iziz-style",
    "iziz-variants",
    "yuni-variants",
    "hosts",
    "kept",
    "guarded",
    "xpsites",
    # Owned by existing / Builder E1 scenes — never touch
    "arcpile",
    "strongbow",
    "strongbow-today",
    "theodiga-today",
}

SEATING_BY_ID = {
    # Canyon / dam / bridge spans
    "span": "canyon_span",
    "span-kit": "canyon_span",
    "canyon": "canyon_span",
    "stonebow": "canyon_span",
    "arcbeam": "canyon_span",
    "gatearc": "canyon_span",
    "veladiga": "canyon_span",
    "arcodiga": "canyon_span",
    "arcodiga-city": "canyon_span",
    "theodiga": "canyon_span",
    # Cliff / escarpment ledges
    "ledge": "cliff_ledge",
    "shelf": "cliff_ledge",
    "crescent": "cliff_ledge",
    "wing": "cliff_ledge",
    "arcoindian": "cliff_ledge",
    "arcoindian2": "cliff_ledge",
    "arcoindian3": "cliff_ledge",
    "slice": "cliff_ledge",
    "funicular": "cliff_ledge",
    # Sunken pits / terraced excavations / rings
    "drum": "sunken_pit",
    "drum-city": "sunken_pit",
    "ring": "sunken_pit",
    "torus-city": "sunken_pit",
    "podium": "sunken_pit",
    "parabola": "sunken_pit",
    "hub01": "sunken_pit",
    "hub02": "sunken_pit",
    # Ocean / pelagic / harbour floats
    "floating-city": "ocean_float",
    "tethis": "ocean_float",
    "plymouth": "ocean_float",
    "lighthouse": "ocean_float",
    # Grounded sea-wreck crater
    "noahs-regret": "crater_wreck",
    # Forested basins
    "forest": "forest_basin",
    "wheel": "forest_basin",
    "hill": "forest_basin",
}

# Explicit target overrides where a target page hosts multiple rows or a d=3 centerpiece at x=0
TARGET_PICK_OVERRIDES = {
    "arckibuz": {"sx": 0.0, "sz": 0.0, "half": 500.0},
    "arcodiga": {"sx": 0.0, "sz": 0.0, "half": 1350.0},
    "stonebow": {"sx": 0.0, "sz": 0.0, "half": 1150.0},
    "sanctum": {"sx": 0.0, "sz": 0.0, "half": 620.0},
    "dalab": {"sx": 0.0, "sz": 0.0, "half": 1950.0},
    "funicular": {"sx": 0.0, "sz": 0.0, "half": 980.0},
    "podium": {"sx": -1700.0, "sz": 0.0, "half": 680.0},
    "hexahedron": {"sx": -1500.0, "sz": 0.0, "half": 1280.0},
    "launch": {"sx": -1500.0, "sz": 0.0, "half": 960.0},
    "hub02": {"sx": -2600.0, "sz": 0.0, "half": 1580.0},
    "engines": {"sx": -200.0, "sz": -1400.0, "half": 3100.0},
    "span-kit": {"sx": -280.0, "sz": 1150.0, "half": 1450.0},
}

SETTLEMENT_SPECS = [
    {
        "id": "noahs-regret",
        "title": "Noah's Regret — Grounded Catamaran Arcology",
        "source": "settlements/noahs-regret",
        "page": "settlements/noahs-regret/dist/noahs-regret.html",
        "kind": "settlements",
        "sx": 20.0,
        "sz": 0.0,
        "y_shift": 0.0,
        "half": 420.0,
        "exclude_re": r"^(ground|sea)$",
    },
    {
        "id": "floating-city",
        "title": "The Floating City of Ria Sound — Sumeru & Pontoons",
        "source": "settlements/floating-city",
        "page": "settlements/floating-city/dist/floating-city.html",
        "kind": "settlements",
        "sx": 150.0,
        "sz": -350.0,
        "y_shift": 0.0,
        "half": 2050.0,
        "exclude_re": r"^(fc_ria_sound_ground|fc_farfield|fc_citizens|biome:|water:)",
    },
    {
        "id": "ledge",
        "title": "Ledge — 42-Layer Cantilevered Escarpment Arcology",
        "source": "settlements/ledge",
        "page": "settlements/ledge/dist/ledge.html",
        "kind": "settlements",
        "sx": 0.0,
        "sz": -100.0,
        "y_shift": 312.0,
        "half": 1150.0,
        "exclude_re": r"^(ground|ground far|water:|Dalab's road)",
    },
    {
        "id": "span",
        "title": "Span — Pan Riba Canyon Arcology & Dalab Fort",
        "source": "settlements/span",
        "page": "settlements/span/dist/span.html",
        "kind": "settlements",
        "sx": -350.0,
        "sz": -80.0,
        "y_shift": 0.0,
        "half": 1900.0,
        "exclude_re": r"^(ground|water:)",
        "max_single_span": 2600.0,
    },
    {
        "id": "drum-city",
        "title": "Drum (Drïm / Vinvolk) — Vothic Vassal Arcology & Landmarks",
        "source": "settlements/drum",
        "page": "settlements/drum/dist/drum.html",
        "kind": "settlements",
        "sx": 80.0,
        "sz": 80.0,
        "y_shift": 0.0,
        "half": 980.0,
        "exclude_re": r"^(drum_life_root|drum_swbay_flora_root|drum_stage4_furniture_root|drum_vernacular_root|water:|biome:)",
    },
    {
        "id": "torus-city",
        "title": "Torus (Tors / Rinkvolk) — Forest Ring Terraces & Landmarks",
        "source": "settlements/torus",
        "page": "settlements/torus/dist/torus.html",
        "kind": "settlements",
        "sx": 0.0,
        "sz": 0.0,
        "y_shift": 0.0,
        "half": 1350.0,
        "exclude_re": r"^(torus_river_water|torus_life_root|torus_flora_root|torus_hinterland_root|torus_stage4_furniture_root|torus_vernacular_root|water:|biome:)",
    },
    {
        "id": "arcodiga-city",
        "title": "Kōpa-Dīga (Arcodiga) — Dual-Polity Dam Superintendency",
        "source": "settlements/arcodiga",
        "page": "settlements/arcodiga/dist/arcodiga.html",
        "kind": "settlements",
        "sx": 220.0,
        "sz": 0.0,
        "y_shift": 0.0,
        "half": 1600.0,
        "exclude_re": r"^(adg_kopa_north_ground|adg_farfield|adg_charter_citizens|biome:|water:)",
    },
]

NO_RENDER_INIT_JS = r"""
(() => {
  const wrapWR = (fn) => {
    if (typeof fn !== 'function' || fn._wrappedNoRender) return fn;
    const W = function(...args) {
      const inst = new fn(...args);
      inst.render = function() {};
      inst.compile = function() {};
      return inst;
    };
    W.prototype = fn.prototype;
    W._wrappedNoRender = true;
    return W;
  };
  let _T = undefined;
  Object.defineProperty(window, 'THREE', {
    configurable: true,
    get() { return _T; },
    set(v) {
      _T = v;
      if (v && typeof v === 'object') {
        let _WR = wrapWR(v.WebGLRenderer);
        Object.defineProperty(v, 'WebGLRenderer', {
          configurable: true,
          enumerable: true,
          get() { return _WR; },
          set(fn) { _WR = wrapWR(fn); }
        });
      }
    }
  });
})();
"""

EXPORT_PAGE_JS = r"""async (cfg) => {
  const T = THREE;
  const sc = typeof scene !== 'undefined' ? scene : (window.KHOST && KHOST.scene);
  if (!sc) throw new Error('No Three.js scene found on page');
  sc.updateMatrixWorld(true);

  let sx = cfg.sx;
  let sz = cfg.sz;
  let half = cfg.half;
  let yShift = cfg.y_shift || 0.0;
  let pageTitle = (typeof TITLE === 'string' && TITLE) ? TITLE : (document.title || cfg.id);

  // Auto-discover (sx, sz, half) from ROWS & DECAYS on kits/ancients pages when not overridden
  if (sx == null && typeof ROWS === 'object' && ROWS) {
    const rKeys = Object.keys(ROWS);
    if (rKeys.length > 0) {
      const rk = rKeys[0];
      const R = ROWS[rk];
      const ds = R.ds || (typeof DECAYS !== 'undefined' ? DECAYS : [0, 1, 2]);
      let pickD = ds.includes(0) ? 0 : (ds.includes(3) ? 3 : ds[0]);
      if (typeof SITEX === 'function') {
        sx = SITEX(R, pickD);
      } else {
        sx = pickD === 0 ? -R.s : (pickD === 1 ? R.s : (pickD === 2 ? (R.t || 0) : 0));
      }
      sz = R.z || 0;
      half = Math.max(260, (R.r || 600) * 1.22);
    }
  }
  if (sx == null) sx = 0;
  if (sz == null) sz = 0;
  if (half == null) half = 1500;

  const exclRe = cfg.exclude_re ? new RegExp(cfg.exclude_re) : null;
  const maxSingleSpan = cfg.max_single_span || 4800.0;

  // Hide non-architectural sky, background ground planes, ShaderMaterials, and excluded crowd/flora roots
  for (const top of sc.children) {
    const tnm = top.name || '';
    if (top.userData && top.userData.probeSkip) {
      top.visible = false;
      continue;
    }
    if (exclRe && exclRe.test(tnm)) {
      top.visible = false;
      continue;
    }
    if (/^(sky|giant|groundM|fc_citizens|adg_charter_citizens)$/i.test(tnm)) {
      top.visible = false;
    }
  }

  sc.traverse(o => {
    if (!o) return;
    if (o.userData && o.userData.probeSkip) { o.visible = false; return; }
    if (!o.isMesh) return;
    if (o.isSkinnedMesh) { o.visible = false; return; }
    const chain = [];
    for (let p = o; p; p = p.parent) {
      if (p.visible === false) return;
      if (p.name) chain.push(p.name);
    }
    const nm = chain.join(' ');
    if (/\b(sky|giant|groundM|ix_)\b/i.test(nm)) { o.visible = false; return; }
    const m = Array.isArray(o.material) ? o.material[0] : o.material;
    if (m && (m.isShaderMaterial || m.isRawShaderMaterial)) { o.visible = false; return; }
    if (!o.isInstancedMesh && o.geometry && o.geometry.attributes && o.geometry.attributes.position) {
      if (!o.geometry.boundingBox) o.geometry.computeBoundingBox();
      const bb = o.geometry.boundingBox.clone().applyMatrix4(o.matrixWorld);
      const wx = bb.max.x - bb.min.x, wz = bb.max.z - bb.min.z, wy = bb.max.y - bb.min.y;
      if ((wx > maxSingleSpan || wz > maxSingleSpan) && wy < 280.0) { o.visible = false; return; }
      if ((wx > 2800 && wz > 2800) && wy < 35.0) { o.visible = false; return; }
    }
  });

  // Shift scene so the arcology is centered at local (0, 0, 0) datum
  sc.position.set(-sx, -yShift, -sz);
  sc.updateMatrix();
  sc.updateMatrixWorld(true);

  const box = [-half, -half, half, half];
  const inBox = (x, z) => x >= box[0] && z >= box[1] && x < box[2] && z < box[3];
  const shown = o => { for (let p = o; p; p = p.parent) if (p.visible === false) return false; return true; };
  const lodCopy = o => { for (let p = o; p; p = p.parent) if (p.userData && p.userData.lodCopy) return true; return false; };

  // Compute exact world AABB and extract volumetric Box / Cylinder structural colliders (0 trimesh!)
  const bmin = [1e9, 1e9, 1e9];
  const bmax = [-1e9, -1e9, -1e9];
  let anyVert = false;
  const expandPt = (x, y, z) => {
    if (!Number.isFinite(x) || !Number.isFinite(y) || !Number.isFinite(z)) return;
    if (x < bmin[0]) bmin[0] = x;
    if (y < bmin[1]) bmin[1] = y;
    if (z < bmin[2]) bmin[2] = z;
    if (x > bmax[0]) bmax[0] = x;
    if (y > bmax[1]) bmax[1] = y;
    if (z > bmax[2]) bmax[2] = z;
    anyVert = true;
  };

  const rawCols = [];
  const M = new T.Matrix4(), W = new T.Matrix4();
  const v = new T.Vector3(), q = new T.Quaternion(), s3 = new T.Vector3(), eul = new T.Euler();
  const a = new T.Vector3(), b = new T.Vector3(), c = new T.Vector3(), nrm = new T.Vector3();
  const nm3 = new T.Matrix3();

  const isFoliageOrDecor = (o) => {
    const m = Array.isArray(o.material) ? o.material[0] : o.material;
    const mname = ((m && m.name) || '') + ' ' + (o.name || '');
    if (m && (m.alphaTest > 0 || m.transparent)) return true;
    if (/\b(leaf|fol|shrub|tree|grass|vine|moss|fire|smoke|banner|flag|wire|cable|rope|rail|mullion|furn)\b/i.test(mname)) return true;
    return false;
  };

  const pushBoxCol = (cx, cy, cz, wx, wy, wz, ry, prio, walkable) => {
    if (wx < 1.6 || wz < 1.6 || wy < 0.25) return;
    if (!inBox(cx, cz)) return;
    rawCols.push({
      kind: 'box',
      pos: [+cx.toFixed(2), +cy.toFixed(2), +cz.toFixed(2)],
      size: [+wx.toFixed(2), +Math.max(0.4, wy).toFixed(2), +wz.toFixed(2)],
      ry: +ry.toFixed(4),
      prio,
      walkable: !!walkable,
      topY: +(cy + Math.max(0.4, wy) * 0.5).toFixed(2),
      area: wx * wz
    });
  };

  const pushCylCol = (cx, cy, cz, r, h, prio, walkable) => {
    if (r < 1.2 || h < 0.4) return;
    if (!inBox(cx, cz)) return;
    rawCols.push({
      kind: 'cyl',
      pos: [+cx.toFixed(2), +cy.toFixed(2), +cz.toFixed(2)],
      r: +r.toFixed(2),
      h: +h.toFixed(2),
      prio,
      walkable: !!walkable,
      topY: +(cy + h * 0.5).toFixed(2),
      area: Math.PI * r * r
    });
  };

  sc.traverse(o => {
    if (!o.isMesh || o.isSkinnedMesh || !shown(o) || lodCopy(o)) return;
    if (Array.isArray(o.material)) return;
    const g = o.geometry;
    if (!g || !g.attributes || !g.attributes.position) return;
    if (!g.boundingBox) g.computeBoundingBox();
    const gbb = g.boundingBox;
    const gSize = new T.Vector3();
    gbb.getSize(gSize);
    const gCenter = new T.Vector3();
    gbb.getCenter(gCenter);
    const skipCol = isFoliageOrDecor(o);
    const gType = g.type || '';
    const isCylGeo = /Cylinder/i.test(gType) || /\btube\b/i.test(o.name || '');

    if (o.isInstancedMesh) {
      for (let i = 0; i < o.count; i++) {
        o.getMatrixAt(i, M);
        W.multiplyMatrices(o.matrixWorld, M);
        v.setFromMatrixPosition(W);
        if (!inBox(v.x, v.z)) continue;
        W.decompose(v, q, s3);
        const wx = Math.abs(gSize.x * s3.x);
        const wy = Math.abs(gSize.y * s3.y);
        const wz = Math.abs(gSize.z * s3.z);
        const ctr = gCenter.clone().applyMatrix4(W);
        expandPt(ctr.x - wx * 0.5, ctr.y - wy * 0.5, ctr.z - wz * 0.5);
        expandPt(ctr.x + wx * 0.5, ctr.y + wy * 0.5, ctr.z + wz * 0.5);

        if (!skipCol && Math.max(wx, wz) >= 2.8 && wy >= 0.32) {
          // Only use yaw-only box/cyl when tilt is small
          const up = new T.Vector3(0, 1, 0).applyQuaternion(q);
          if (Math.abs(up.y) > 0.92) {
            if (isCylGeo && Math.abs(wx - wz) <= 0.22 * Math.max(wx, wz)) {
              pushCylCol(ctr.x, ctr.y, ctr.z, 0.25 * (wx + wz), wy, wx * wz * (wy < 8 ? 2.0 : 1.0), wy < 25.0);
            } else {
              eul.setFromQuaternion(q, 'YXZ');
              pushBoxCol(ctr.x, ctr.y, ctr.z, wx, wy, wz, eul.y, wx * wz * (wy < 8 ? 2.2 : 1.0), wy < 25.0);
            }
          }
        }
      }
      return;
    }

    const wbb = gbb.clone().applyMatrix4(o.matrixWorld);
    if (wbb.max.x < box[0] || wbb.min.x >= box[2] || wbb.max.z < box[1] || wbb.min.z >= box[3]) return;

    const P = g.attributes.position;
    const I = g.index;
    const nTri = (I ? I.count : P.count) / 3;
    const vi = k => I ? I.getX(k) : k;
    let mMinX = 1e9, mMinY = 1e9, mMinZ = 1e9, mMaxX = -1e9, mMaxY = -1e9, mMaxZ = -1e9;
    let keptTris = 0;

    for (let t = 0; t < nTri; t++) {
      a.fromBufferAttribute(P, vi(t * 3)).applyMatrix4(o.matrixWorld);
      b.fromBufferAttribute(P, vi(t * 3 + 1)).applyMatrix4(o.matrixWorld);
      c.fromBufferAttribute(P, vi(t * 3 + 2)).applyMatrix4(o.matrixWorld);
      const cx = (a.x + b.x + c.x) / 3, cz = (a.z + b.z + c.z) / 3;
      if (!inBox(cx, cz)) continue;
      keptTris++;
      for (const p of [a, b, c]) {
        expandPt(p.x, p.y, p.z);
        if (p.x < mMinX) mMinX = p.x; if (p.x > mMaxX) mMaxX = p.x;
        if (p.y < mMinY) mMinY = p.y; if (p.y > mMaxY) mMaxY = p.y;
        if (p.z < mMinZ) mMinZ = p.z; if (p.z > mMaxZ) mMaxZ = p.z;
      }
    }
    if (!keptTris || skipCol) return;

    const wx = mMaxX - mMinX, wy = mMaxY - mMinY, wz = mMaxZ - mMinZ;
    const cx = 0.5 * (mMinX + mMaxX), cy = 0.5 * (mMinY + mMaxY), cz = 0.5 * (mMinZ + mMaxZ);

    if (isCylGeo && Math.max(wx, wz) <= 260.0 && Math.abs(wx - wz) <= 0.2 * Math.max(wx, wz)) {
      pushCylCol(cx, cy, cz, 0.25 * (wx + wz), wy, wx * wz * 1.4, wy < 40.0);
    } else if (/BoxGeometry/i.test(gType) && Math.max(wx, wz) <= 320.0) {
      o.matrixWorld.decompose(v, q, s3);
      const up = new T.Vector3(0, 1, 0).applyQuaternion(q);
      if (Math.abs(up.y) > 0.92) {
        eul.setFromQuaternion(q, 'YXZ');
        const lwx = Math.abs(gSize.x * s3.x), lwy = Math.abs(gSize.y * s3.y), lwz = Math.abs(gSize.z * s3.z);
        const lctr = gCenter.clone().applyMatrix4(o.matrixWorld);
        pushBoxCol(lctr.x, lctr.y, lctr.z, lwx, lwy, lwz, eul.y, lwx * lwz * 1.6, true);
      } else {
        pushBoxCol(cx, cy, cz, wx, wy, wz, 0, wx * wz, wy < 25.0);
      }
    } else if (Math.max(wx, wz) <= 38.0 && wy >= 0.3) {
      pushBoxCol(cx, cy, cz, wx, wy, wz, 0, wx * wz * 1.2, wy < 18.0);
    } else {
      // Large or merged architectural mesh: extract walkable horizontal deck/terrace/bridge slabs
      // and structural pier/wall cells so hollow courtyards, rings, and arches stay open!
      const cell = Math.max(12.0, Math.min(48.0, Math.max(wx, wz) / 14.0));
      const yBand = 4.0;
      const deckBins = new Map();
      const wallBins = new Map();
      const ab = new T.Vector3(), ac = new T.Vector3();
      const step = Math.max(1, Math.floor(nTri / 25000));
      for (let t = 0; t < nTri; t += step) {
        a.fromBufferAttribute(P, vi(t * 3)).applyMatrix4(o.matrixWorld);
        b.fromBufferAttribute(P, vi(t * 3 + 1)).applyMatrix4(o.matrixWorld);
        c.fromBufferAttribute(P, vi(t * 3 + 2)).applyMatrix4(o.matrixWorld);
        const tcx = (a.x + b.x + c.x) / 3, tcy = (a.y + b.y + c.y) / 3, tcz = (a.z + b.z + c.z) / 3;
        if (!inBox(tcx, tcz)) continue;
        ab.subVectors(b, a); ac.subVectors(c, a);
        nrm.crossVectors(ab, ac);
        const area2 = nrm.length();
        if (area2 < 0.25) continue;
        nrm.multiplyScalar(1.0 / area2);
        const gx = Math.floor(tcx / cell), gz = Math.floor(tcz / cell);
        if (nrm.y > 0.65) {
          const gy = Math.round(tcy / yBand);
          const key = gy + ':' + gx + ':' + gz;
          let rec = deckBins.get(key);
          if (!rec) {
            rec = { minX: 1e9, maxX: -1e9, minY: 1e9, maxY: -1e9, minZ: 1e9, maxZ: -1e9, area: 0 };
            deckBins.set(key, rec);
          }
          rec.area += area2 * 0.5 * step;
          for (const p of [a, b, c]) {
            if (p.x < rec.minX) rec.minX = p.x; if (p.x > rec.maxX) rec.maxX = p.x;
            if (p.y < rec.minY) rec.minY = p.y; if (p.y > rec.maxY) rec.maxY = p.y;
            if (p.z < rec.minZ) rec.minZ = p.z; if (p.z > rec.maxZ) rec.maxZ = p.z;
          }
        } else if (Math.abs(nrm.y) < 0.38) {
          const gy = Math.floor(tcy / (cell * 0.75));
          const key = gy + ':' + gx + ':' + gz;
          let rec = wallBins.get(key);
          if (!rec) {
            rec = { minX: 1e9, maxX: -1e9, minY: 1e9, maxY: -1e9, minZ: 1e9, maxZ: -1e9, area: 0 };
            wallBins.set(key, rec);
          }
          rec.area += area2 * 0.5 * step;
          for (const p of [a, b, c]) {
            if (p.x < rec.minX) rec.minX = p.x; if (p.x > rec.maxX) rec.maxX = p.x;
            if (p.y < rec.minY) rec.minY = p.y; if (p.y > rec.maxY) rec.maxY = p.y;
            if (p.z < rec.minZ) rec.minZ = p.z; if (p.z > rec.maxZ) rec.maxZ = p.z;
          }
        }
      }
      for (const rec of deckBins.values()) {
        if (rec.area < 12.0) continue;
        const dwx = rec.maxX - rec.minX, dwz = rec.maxZ - rec.minZ;
        const dwy = Math.max(1.2, Math.min(4.0, rec.maxY - rec.minY + 1.0));
        pushBoxCol(
          0.5 * (rec.minX + rec.maxX),
          rec.maxY - dwy * 0.5,
          0.5 * (rec.minZ + rec.maxZ),
          dwx, dwy, dwz, 0, rec.area * 3.0, true
        );
      }
      for (const rec of wallBins.values()) {
        if (rec.area < 28.0) continue;
        const wwx = rec.maxX - rec.minX, wwz = rec.maxZ - rec.minZ, wwy = rec.maxY - rec.minY;
        if (wwy < 2.0) continue;
        pushBoxCol(
          0.5 * (rec.minX + rec.maxX),
          0.5 * (rec.minY + rec.maxY),
          0.5 * (rec.minZ + rec.maxZ),
          Math.max(1.8, wwx), wwy, Math.max(1.8, wwz), 0, rec.area * 0.8, false
        );
      }
    }
  });

  if (!anyVert) {
    bmin[0] = -50; bmin[1] = 0; bmin[2] = -50;
    bmax[0] = 50; bmax[1] = 50; bmax[2] = 50;
  }

  // Sort and deduplicate volumetric colliders up to 210 clean shapes
  rawCols.sort((u, w) => w.prio - u.prio);
  const keptCols = [];
  for (const cnd of rawCols) {
    if (keptCols.length >= 210) break;
    let dup = false;
    for (const ex of keptCols) {
      if (ex.kind !== cnd.kind) continue;
      const dx = Math.abs(ex.pos[0] - cnd.pos[0]);
      const dy = Math.abs(ex.pos[1] - cnd.pos[1]);
      const dz = Math.abs(ex.pos[2] - cnd.pos[2]);
      if (cnd.kind === 'box') {
        if (dx < 0.35 * ex.size[0] && dy < 0.45 * ex.size[1] && dz < 0.35 * ex.size[2] &&
            cnd.size[0] <= ex.size[0] * 1.08 && cnd.size[1] <= ex.size[1] * 1.15 && cnd.size[2] <= ex.size[2] * 1.08) {
          dup = true; break;
        }
      } else {
        if (Math.hypot(dx, dz) < 0.4 * ex.r && dy < 0.45 * ex.h && cnd.r <= ex.r * 1.08) {
          dup = true; break;
        }
      }
    }
    if (!dup) keptCols.push(cnd);
  }

  // Guarantee at least a clean plinth deck collider if sparse
  const spanX = Math.max(10.0, bmax[0] - bmin[0]);
  const spanZ = Math.max(10.0, bmax[2] - bmin[2]);
  const heightM = Math.max(5.0, bmax[1] - bmin[1]);
  const spanM = Math.max(spanX, spanZ);
  const ctrX = 0.5 * (bmin[0] + bmax[0]);
  const ctrZ = 0.5 * (bmin[2] + bmax[2]);
  const groundY = Math.abs(bmin[1]) < 45.0 ? +bmin[1].toFixed(2) : 0.0;

  if (keptCols.length < 4) {
    pushBoxCol(ctrX, groundY - 1.5, ctrZ, spanX * 0.65, 3.0, spanZ * 0.65, 0, 1e9, true);
    keptCols.push(rawCols[rawCols.length - 1]);
  }

  // Pick a wide walkable terrace / bridge / plaza collider for first-person spawn
  let bestSpawnCol = null;
  let bestSpawnScore = -1e9;
  for (const col of keptCols) {
    if (!col.walkable) continue;
    if (col.topY < groundY - 15.0 || col.topY > groundY + Math.max(60.0, heightM * 0.55)) continue;
    const distCtr = Math.hypot(col.pos[0] - ctrX, col.pos[2] - ctrZ);
    const score = Math.min(col.area, 2500.0) - distCtr * 0.8;
    if (score > bestSpawnScore) {
      bestSpawnScore = score;
      bestSpawnCol = col;
    }
  }
  const walkSpawn = bestSpawnCol
    ? [+bestSpawnCol.pos[0].toFixed(2), +(bestSpawnCol.topY + 0.45).toFixed(2), +bestSpawnCol.pos[2].toFixed(2)]
    : [+(ctrX).toFixed(2), +(groundY + 1.0).toFixed(2), +(bmax[2] * 0.55).toFixed(2)];

  const cleanCols = keptCols.map(c => {
    if (c.kind === 'cyl') return { kind: 'cyl', pos: c.pos, r: c.r, h: c.h };
    return { kind: 'box', pos: c.pos, size: c.size, ry: c.ry };
  });

  const gltf = await KSPIKE.gltf(box, { name: cfg.id, maxTextureSize: 1024 });

  return {
    gltf,
    title: pageTitle,
    picked: { sx, sz, y_shift: yShift, half },
    aabb_min: bmin.map(n => +n.toFixed(2)),
    aabb_max: bmax.map(n => +n.toFixed(2)),
    span_x: +spanX.toFixed(2),
    span_z: +spanZ.toFixed(2),
    span_m: +spanM.toFixed(2),
    height_m: +heightM.toFixed(2),
    ground_y: groundY,
    walk_spawn: walkSpawn,
    colliders: cleanCols,
  };
}"""


class _QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


@contextlib.contextmanager
def serve_threaded(folder):
    httpd = http.server.ThreadingHTTPServer(
        ("127.0.0.1", 0), functools.partial(_QuietHandler, directory=folder)
    )
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    try:
        yield httpd.server_address[1]
    finally:
        httpd.shutdown()
        httpd.server_close()


def is_lfs_pointer(path):
    if not os.path.isfile(path):
        return False
    if os.path.getsize(path) > 400:
        return False
    with open(path, "rb") as fh:
        head = fh.read(80)
    return head.startswith(b"version https://git-lfs.github.com/spec/v1")


def ensure_lfs_pulled(rel_patterns):
    if not rel_patterns:
        return
    inc = ",".join(sorted(set(rel_patterns)))
    subprocess.run(["git", "lfs", "pull", f"--include={inc}"], cwd=REPO, check=False)


def discover_jobs(only_ids=None):
    # Dynamically read TARGET_OUT from kits/ancients/build.py without executing main()
    anc_build = os.path.join(REPO, "kits", "ancients", "build.py")
    with open(anc_build, encoding="utf-8") as fh:
        txt = fh.read()
    m = re.search(r"TARGET_OUT\s*=\s*\{(.*?)\n\}", txt, re.S)
    if not m:
        raise RuntimeError("Could not parse TARGET_OUT from kits/ancients/build.py")
    pairs = re.findall(r"'([^']+)'\s*:\s*'([^']+)'", m.group(1))

    jobs = []
    for t_name, html_name in sorted(pairs):
        if t_name in SKIP_ANCIENT_TARGETS:
            continue
        t_dir = os.path.join(REPO, "kits", "ancients", "targets", t_name)
        if not os.path.isdir(t_dir):
            continue
        # Reserve `span` ID for the full `settlements/span` canyon assembly; keep `targets/span` as `span-kit`
        arc_id = "span-kit" if t_name == "span" else t_name
        ov = TARGET_PICK_OVERRIDES.get(arc_id, {})
        jobs.append(
            {
                "id": arc_id,
                "target": t_name,
                "title": arc_id,
                "source": f"kits/ancients/targets/{t_name}",
                "page": f"kits/ancients/dist/{html_name}",
                "kind": "targets",
                "sx": ov.get("sx"),
                "sz": ov.get("sz"),
                "y_shift": ov.get("y_shift", 0.0),
                "half": ov.get("half"),
                "exclude_re": ov.get("exclude_re"),
            }
        )

    for s in SETTLEMENT_SPECS:
        jobs.append(dict(s))

    if only_ids:
        wanted = set(only_ids)
        jobs = [j for j in jobs if j["id"] in wanted]
    return jobs


def ensure_pages_ready(jobs):
    need_pull = []
    for j in jobs:
        p = os.path.join(REPO, j["page"])
        if is_lfs_pointer(p):
            need_pull.append(os.path.dirname(j["page"]).replace(os.sep, "/") + "/*")
    # Also check sidecar tex packs in kits/ancients/dist
    anc_dist = os.path.join(REPO, "kits", "ancients", "dist")
    if os.path.isdir(anc_dist):
        for fn in os.listdir(anc_dist):
            if fn.endswith(".js") and is_lfs_pointer(os.path.join(anc_dist, fn)):
                need_pull.append("kits/ancients/dist/*")
                break
    if need_pull:
        print(f"Pulling LFS built pages for {len(set(need_pull))} dist folders...", flush=True)
        ensure_lfs_pulled(need_pull)

    temp_built = []
    for j in jobs:
        p = os.path.join(REPO, j["page"])
        if not os.path.isfile(p) or is_lfs_pointer(p):
            if j["kind"] == "targets":
                t_name = j["target"]
                subprocess.run(
                    [sys.executable, os.path.join(REPO, "kits", "ancients", "build.py"), "--target", t_name],
                    cwd=REPO,
                    check=True,
                )
                for tmp in (
                    os.path.join(REPO, "kits", "ancients", f".syntax-{t_name}.js"),
                    os.path.join(REPO, "kits", "ancients", f"build-manifest-{t_name}.json"),
                ):
                    if os.path.isfile(tmp):
                        os.remove(tmp)
                temp_built.append(j["page"])
            else:
                s_dir = j["source"]
                subprocess.run(
                    [sys.executable, os.path.join(REPO, "tools", "build.py"), s_dir],
                    cwd=REPO,
                    check=True,
                )
                temp_built.append(j["page"])
    return temp_built


def cleanup_temp_built(temp_built):
    for rel in temp_built:
        st = subprocess.run(
            ["git", "ls-files", "--error-unmatch", rel],
            cwd=REPO,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        abs_p = os.path.join(REPO, rel)
        if st.returncode == 0:
            subprocess.run(["git", "checkout", "--", rel], cwd=REPO, check=False)
        elif os.path.isfile(abs_p):
            os.remove(abs_p)


def build_cameras(arc_id, seating_mode, aabb_min, aabb_max, ground_y, walk_spawn):
    x0, y0, z0 = aabb_min
    x1, y1, z1 = aabb_max
    cx = 0.5 * (x0 + x1)
    cz = 0.5 * (z0 + z1)
    sx = max(20.0, x1 - x0)
    sz = max(20.0, z1 - z0)
    span = max(sx, sz)
    h = max(12.0, y1 - max(y0, ground_y))
    r = 0.5 * span
    r2 = lambda v: [round(float(v[0]), 2), round(float(v[1]), 2), round(float(v[2]), 2)]

    # 1. Overview
    ov_dist = max(120.0, r * 1.48 + h * 0.55)
    ov_eye = [cx + ov_dist * 0.74, ground_y + max(55.0, h * 0.78 + r * 0.22), cz + ov_dist * 0.82]
    ov_at = [cx, ground_y + h * 0.36, cz]

    # 2. Hero Approach
    ha_dist = max(75.0, r * 0.96 + h * 0.35)
    if seating_mode == "canyon_span":
        if sx >= sz:
            ha_eye = [cx + r * 0.22, ground_y + max(18.0, h * 0.32), cz + ha_dist]
        else:
            ha_eye = [cx + ha_dist, ground_y + max(18.0, h * 0.32), cz + r * 0.22]
    elif seating_mode == "cliff_ledge":
        ha_eye = [cx - ha_dist * 0.52, ground_y + h * 0.44, z1 + max(80.0, sz * 0.65)]
    else:
        ha_eye = [cx - ha_dist * 0.72, ground_y + max(22.0, h * 0.26), cz + ha_dist * 0.78]
    ha_at = [cx, ground_y + h * 0.40, cz]

    # 3. Interior / Courtyard / Span Deck
    if seating_mode == "canyon_span":
        ic_label = "Span Deck & Gorge Crossing"
        ic_eye = [cx - sx * 0.26, y1 + max(10.0, h * 0.08), cz + sz * 0.14]
        ic_at = [cx + sx * 0.18, ground_y + h * 0.35, cz]
    elif seating_mode == "sunken_pit":
        ic_label = "Sunken Basin & Inner Ring Court"
        ic_eye = [cx + r * 0.36, ground_y + max(20.0, h * 0.42), cz + r * 0.36]
        ic_at = [cx, ground_y + h * 0.16, cz]
    elif seating_mode in ("ocean_float", "crater_wreck"):
        ic_label = "Inner Harbour Basin & Promenade"
        ic_eye = [cx + r * 0.32, ground_y + max(16.0, h * 0.30), cz + r * 0.42]
        ic_at = [cx, ground_y + max(4.0, h * 0.18), cz]
    else:
        ic_label = "Terrace Courtyard & Atrium Gallery"
        ic_eye = [cx + r * 0.30, ground_y + max(18.0, h * 0.38), cz + r * 0.34]
        ic_at = [cx, ground_y + h * 0.30, cz]

    # 4. Crown / Roofline
    cr_eye = [cx - max(40.0, r * 0.48), y1 + max(18.0, h * 0.18), cz - max(40.0, r * 0.48)]
    cr_at = [cx, max(ground_y + 4.0, y1 - h * 0.16), cz]

    # 5. Ground Scale Entry
    wx, wy, wz = walk_spawn
    ge_eye = [wx + 12.0, wy + 2.4, wz + 18.0]
    ge_at = [cx, wy + min(28.0, h * 0.22), cz]

    return [
        {"label": "Overview", "eye": r2(ov_eye), "target": r2(ov_at)},
        {"label": "Hero Approach", "eye": r2(ha_eye), "target": r2(ha_at)},
        {"label": ic_label, "eye": r2(ic_eye), "target": r2(ic_at)},
        {"label": "Crown & Roofline", "eye": r2(cr_eye), "target": r2(cr_at)},
        {"label": "Ground Scale Entry", "eye": r2(ge_eye), "target": r2(ge_at)},
    ]


async def evaluate_big_async(pg, js, arg, chunk=4 << 20):
    n = await pg.evaluate(
        "async ([js, arg]) => { const f = (0, eval)(js); const r = await f(arg); window.__kbig = JSON.stringify(r); return window.__kbig.length; }",
        [js, arg],
    )
    parts = []
    for i in range(0, n, chunk):
        parts.append(await pg.evaluate("([i, k]) => window.__kbig.slice(i, i + k)", [i, chunk]))
    await pg.evaluate("() => { window.__kbig = null; }")
    return json.loads("".join(parts))


async def worker_loop(wid, queue, results, H, playwright, port, init_file, gl_args):
    browser = await H.launch_chromium(playwright, args=gl_args)
    try:
        while True:
            try:
                job = queue.get_nowait()
            except asyncio.QueueEmpty:
                break
            t0 = time.time()
            arc_id = job["id"]
            page_abs = os.path.join(REPO, job["page"])
            pg, errs, ready = await H.open_page(
                browser, page_abs, port, size="960x600", root=REPO, init=[init_file]
            )
            if not ready:
                await pg.close()
                raise RuntimeError(f"[{arc_id}] page never ready ({job['page']}): errs={errs[:3]}")
            try:
                await pg.wait_for_function("!window._texPending", timeout=120000)
            except Exception:
                pass
            await pg.evaluate("() => { window.requestAnimationFrame = () => 0; }")
            for f in SPIKE_INJECT:
                await pg.add_script_tag(path=f)
            res = await evaluate_big_async(pg, EXPORT_PAGE_JS, job)
            await pg.close()

            g = res["gltf"]
            raw = base64.b64decode(g["b64"])
            sub_dir = os.path.join(OUT_ROOT, job["kind"])
            os.makedirs(sub_dir, exist_ok=True)
            glb_rel = f"{job['kind']}/{arc_id}.glb"
            meta_rel = f"{job['kind']}/{arc_id}.meta.json"
            glb_abs = os.path.join(OUT_ROOT, job["kind"], f"{arc_id}.glb")
            meta_abs = os.path.join(OUT_ROOT, job["kind"], f"{arc_id}.meta.json")
            with open(glb_abs, "wb") as fh:
                fh.write(raw)

            seating = SEATING_BY_ID.get(arc_id, "mesa_plain")
            aabb_min = res["aabb_min"]
            aabb_max = res["aabb_max"]
            ground_y = res["ground_y"]
            walk_spawn = res["walk_spawn"]

            # Gorge axis for canyon_span: bridge spans across gorge_span_axis; river flows perpendicular
            if arc_id == "span":
                gorge_flow_axis = "x"
                rim_y = 0.0
                water_y = round(max(aabb_min[1] + 3.5, -176.5), 2)
            elif arc_id == "arcodiga-city":
                gorge_flow_axis = "z"
                rim_y = 185.0
                water_y = -2.0
            else:
                gorge_flow_axis = "z" if res["span_x"] >= res["span_z"] else "x"
                rim_y = round(min(aabb_max[1] * 0.82, ground_y + res["height_m"] * 0.72), 2)
                water_y = round(aabb_min[1] + 2.5, 2)

            if seating == "ocean_float":
                water_y = 0.0 if arc_id in ("floating-city", "tethis") else round(ground_y - 1.5, 2)
            elif seating == "crater_wreck":
                water_y = round(ground_y - 2.2, 2)
            elif seating == "cliff_ledge":
                water_y = -15.0 if arc_id == "ledge" else round(ground_y - 18.0, 2)

            title = job["title"] if job["kind"] == "settlements" else res["title"]
            cams = build_cameras(arc_id, seating, aabb_min, aabb_max, ground_y, walk_spawn)

            meta = {
                "format": "krator-arcology-meta",
                "version": 1,
                "id": arc_id,
                "title": title,
                "kind": job["kind"],
                "source": job["source"],
                "glb": glb_rel,
                "bytes": len(raw),
                "seating_mode": seating,
                "aabb_min": aabb_min,
                "aabb_max": aabb_max,
                "span_x": res["span_x"],
                "span_z": res["span_z"],
                "span_m": res["span_m"],
                "height_m": res["height_m"],
                "ground_y": ground_y,
                "rim_y": rim_y,
                "water_y": water_y,
                "gorge_flow_axis": gorge_flow_axis,
                "walk_spawn": walk_spawn,
                "cameras": cams,
                "colliders": res["colliders"],
                "collider_count": len(res["colliders"]),
                "stats": g["stats"],
                "picked": res["picked"],
            }
            with open(meta_abs, "w", encoding="utf-8", newline="\n") as fh:
                json.dump(meta, fh, indent=2)
                fh.write("\n")

            results.append((arc_id, glb_abs, meta_rel, meta))
            print(
                f"  [w{wid}] {arc_id:16s} ({seating:12s}): {len(raw) / 1e6:5.2f} MB, "
                f"span={res['span_m']:6.1f}m, h={res['height_m']:5.1f}m, "
                f"cols={len(res['colliders']):3d}, tris={g['stats'].get('triangles', 0):7.0f} "
                f"in {time.time() - t0:4.1f}s",
                flush=True,
            )
            queue.task_done()
    finally:
        await browser.close()


def _extract_lib_fam(ex):
    if not isinstance(ex, dict):
        return None, None
    raw_lib = ex.get("lib")
    raw_fam = ex.get("fam")
    if isinstance(raw_lib, dict):
        lib_s = raw_lib.get("lib") if isinstance(raw_lib.get("lib"), str) else None
        fam_s = raw_lib.get("fam") if isinstance(raw_lib.get("fam"), str) else (raw_fam if isinstance(raw_fam, str) else None)
        return lib_s, fam_s
    if isinstance(raw_lib, str) and raw_lib:
        return raw_lib, (raw_fam if isinstance(raw_fam, str) else None)
    return None, None


def _patch_glb_fams(glb_path, fam_remap):
    """Rewrite `materials[i].extras.fam` (and normalize dict `extras.lib`) inside a GLB."""
    with open(glb_path, "rb") as fh:
        raw = fh.read()
    jl = int.from_bytes(raw[12:16], "little")
    gjson = json.loads(raw[20 : 20 + jl].decode("utf-8"))
    changed = False
    for mat in gjson.get("materials", []):
        ex = mat.get("extras")
        lib_s, fam_s = _extract_lib_fam(ex)
        if lib_s:
            if ex.get("lib") != lib_s:
                ex["lib"] = lib_s
                changed = True
            key = (lib_s, fam_s)
            if key in fam_remap and ex.get("fam") != fam_remap[key]:
                ex["fam"] = fam_remap[key]
                changed = True
    if not changed:
        return
    bo = 20 + jl
    bin_chunk = raw[bo:]
    js_bytes = json.dumps(gjson, separators=(",", ":")).encode("utf-8")
    pad = (4 - (len(js_bytes) % 4)) % 4
    if pad:
        js_bytes += b" " * pad
    total = 12 + 8 + len(js_bytes) + len(bin_chunk)
    out = bytearray(12 + 8)
    out[0:4] = (0x46546C67).to_bytes(4, "little")
    out[4:8] = (2).to_bytes(4, "little")
    out[8:12] = total.to_bytes(4, "little")
    out[12:16] = len(js_bytes).to_bytes(4, "little")
    out[16:20] = (0x4E4F534A).to_bytes(4, "little")
    with open(glb_path, "wb") as fh:
        fh.write(bytes(out))
        fh.write(js_bytes)
        fh.write(bin_chunk)


def _decode_webp_float(path, mode, target_wh=None):
    im = Image.open(path).convert(mode)
    if target_wh and list(im.size) != list(target_wh):
        im = im.resize(tuple(target_wh), Image.Resampling.LANCZOS)
    return np.asarray(im, dtype=np.float64) / 255.0


def build_pack_format2_shared_tex(exported_items):
    """Collect all `(lib, fam)` pairs referenced across all exported GLBs, locate their source
    pack entries across the repo, pull any LFS pointer webps, and convert into a single shared
    `packFormat: 2` (`packVersion: 2`, `normalEncoding: "oct8"`, `mipVariance` specular AA)
    library in `godot/data/arcologies/tex/` (hardlinked to `targets/tex/` and `settlements/tex/`)."""
    import pack as TPACK

    t0 = time.time()
    # 1. Index all repo */tex/pack.json files (preferring kits/ancients/tex first)
    pack_paths = [os.path.join(REPO, "kits", "ancients", "tex", "pack.json")]
    for pat in ("kits/*/tex/pack.json", "settlements/*/tex/pack.json", "biomes/*/tex/pack.json"):
        for p in sorted(glob.glob(os.path.join(REPO, pat))):
            if p not in pack_paths:
                pack_paths.append(p)

    by_fam_lib = {}
    by_lib = {}
    for pp in pack_paths:
        if not os.path.isfile(pp):
            continue
        tdir = os.path.dirname(pp)
        with open(pp, encoding="utf-8") as fh:
            pj = json.load(fh)
        for fam, info in pj.get("families", {}).items():
            lib = info.get("lib")
            if not isinstance(lib, str) or not lib:
                continue
            by_fam_lib.setdefault((lib, fam), (tdir, fam, info))
            by_lib.setdefault(lib, (tdir, fam, info))

    # 2. Scan all exported GLBs for used (lib, fam)
    used_pairs = {}  # (lib, fam) -> set of glb_abs
    for _arc_id, glb_abs, _meta_rel, _meta in exported_items:
        with open(glb_abs, "rb") as fh:
            raw = fh.read(20)
            jl = int.from_bytes(raw[12:16], "little")
            jraw = fh.read(jl)
        gjson = json.loads(jraw.decode("utf-8"))
        for mat in gjson.get("materials", []):
            lib_s, fam_s = _extract_lib_fam(mat.get("extras"))
            if lib_s:
                used_pairs.setdefault((lib_s, fam_s), set()).add(glb_abs)

    # Resolve source pack entries and assign unique shared family names
    resolved = {}  # out_fam -> (src_tdir, src_info)
    pair_to_outfam = {}
    lfs_webps = []
    for (lib, fam) in sorted(used_pairs.keys(), key=lambda x: (x[0], x[1] or "")):
        hit = by_fam_lib.get((lib, fam)) or by_lib.get(lib)
        if not hit:
            print(f"  WARN: library set {lib!r} (fam={fam!r}) not found in any pack.json", flush=True)
            continue
        src_tdir, src_fam, src_info = hit
        base_fam = fam or src_fam
        out_fam = base_fam
        if out_fam in resolved and resolved[out_fam][1].get("lib") != lib:
            slug = re.sub(r"[^a-zA-Z0-9_]", "_", lib)
            out_fam = f"{base_fam}__{slug}"
        resolved[out_fam] = (src_tdir, src_info)
        pair_to_outfam[(lib, fam)] = out_fam
        for fn in src_info.get("files", {}).values():
            fp = os.path.join(src_tdir, fn)
            if is_lfs_pointer(fp):
                lfs_webps.append(os.path.relpath(fp, REPO).replace(os.sep, "/"))

    if lfs_webps:
        print(f"  Pulling {len(set(lfs_webps))} LFS texture webps for shared packFormat 2 bake...", flush=True)
        ensure_lfs_pulled(lfs_webps)

    # Patch any GLBs whose fam name had to be disambiguated
    for _arc_id, glb_abs, _meta_rel, _meta in exported_items:
        _patch_glb_fams(glb_abs, pair_to_outfam)

    # 3. Convert every resolved family into packFormat: 2 (`oct8` + `mipVariance` + `nrcMap`) in parallel
    import concurrent.futures

    dst_tex = os.path.join(OUT_ROOT, "tex")
    shutil.rmtree(dst_tex, ignore_errors=True)
    os.makedirs(dst_tex, exist_ok=True)

    def _fast_webp_u8(u8_arr, mode, lossless=False, quality=84):
        im = Image.fromarray(u8_arr, mode)
        buf = io.BytesIO()
        if lossless:
            # Bit-exact lossless RGBA WebP at method=2 (0.08s vs 55s at quality=100,method=6!)
            im.save(buf, "WEBP", lossless=True, quality=50, method=2)
        else:
            im.save(buf, "WEBP", quality=quality, method=3, alpha_quality=95, exact=(mode == "RGBA"))
        return buf.getvalue()

    def _bake_one_fam(item):
        out_fam, (src_tdir, src_info) = item
        files = src_info.get("files", {})
        card = bool(src_info.get("card", False))
        sz = src_info.get("size", 512)
        wh = [min(512, int(sz[0])), min(512, int(sz[1]))] if isinstance(sz, list) else [min(512, int(sz)), min(512, int(sz))]

        map_p = os.path.join(src_tdir, files["map"]) if "map" in files else None
        nrm_p = os.path.join(src_tdir, files["normalMap"]) if "normalMap" in files else None
        rgh_p = os.path.join(src_tdir, files["roughnessMap"]) if "roughnessMap" in files else None
        nrc_p = os.path.join(src_tdir, files["nrcMap"]) if "nrcMap" in files else None

        entry = dict(src_info)
        entry["size"] = wh if wh[0] != wh[1] else wh[0]
        entry["packVersion"] = 2
        entry["files"] = {}

        if nrc_p and os.path.isfile(nrc_p) and not is_lfs_pointer(nrc_p) and src_info.get("normalEncoding") == "oct8":
            alb_name = f"{out_fam}.albedo.webp"
            nrc_name = f"{out_fam}.nrc.webp"
            shutil.copy2(map_p, os.path.join(dst_tex, alb_name))
            shutil.copy2(nrc_p, os.path.join(dst_tex, nrc_name))
            entry["files"] = {"map": alb_name, "nrcMap": nrc_name}
            entry["normalEncoding"] = "oct8"
            return out_fam, entry

        if map_p and os.path.isfile(map_p) and not is_lfs_pointer(map_p):
            rgba = _decode_webp_float(map_p, "RGBA" if card else "RGB", wh)
            rgb = rgba[..., :3]
            alpha = rgba[..., 3] if card else None
        else:
            rgb = np.full((wh[1], wh[0], 3), 0.55, dtype=np.float64)
            alpha = np.ones((wh[1], wh[0]), dtype=np.float64) if card else None

        has_lit = (not card) and (nrm_p is not None and os.path.isfile(nrm_p) and not is_lfs_pointer(nrm_p))
        if has_lit:
            n_float = _decode_webp_float(nrm_p, "RGB", wh) * 2.0 - 1.0
            n_float /= np.maximum(np.linalg.norm(n_float, axis=2, keepdims=True), 1e-6)
            mip_var = TPACK.compute_mip_variance(n_float)
            cav_arr = TPACK.compute_cavity_from_normal(n_float)
            h_arr = TPACK.reconstruct_height_from_normal(n_float)
            if rgh_p and os.path.isfile(rgh_p) and not is_lfs_pointer(rgh_p):
                r_final = np.clip(_decode_webp_float(rgh_p, "L", wh), 0.0, 1.0)
            else:
                r_final = np.full(n_float.shape[:2], 0.82, dtype=np.float64)
            rg_u8, n_dec = TPACK.encode_normal_rg(n_float, "oct8")
            r_u8 = np.clip(np.rint(r_final * 255.0), 0, 255).astype(np.uint8)
            c_u8 = np.clip(np.rint(cav_arr * 255.0), 0, 255).astype(np.uint8)
            nrc_u8 = np.concatenate([rg_u8, r_u8[..., None], c_u8[..., None]], axis=-1)
            nrc_bytes = _fast_webp_u8(nrc_u8, "RGBA", lossless=True)
            alb_u8 = np.clip(np.rint(np.concatenate([rgb, h_arr[..., None]], axis=-1) * 255.0), 0, 255).astype(np.uint8)
            alb_bytes = _fast_webp_u8(alb_u8, "RGBA", lossless=False, quality=84)

            alb_name = f"{out_fam}.albedo.webp"
            nrc_name = f"{out_fam}.nrc.webp"
            with open(os.path.join(dst_tex, alb_name), "wb") as fh:
                fh.write(alb_bytes)
            with open(os.path.join(dst_tex, nrc_name), "wb") as fh:
                fh.write(nrc_bytes)

            entry["alphaMode"] = "height"
            entry["normalEncoding"] = "oct8"
            entry["heightSource"] = "normalPoisson"
            entry["mipVariance"] = mip_var
            entry["normalError"] = TPACK.normal_error_stats(n_float, n_dec)
            entry["files"] = {"map": alb_name, "nrcMap": nrc_name}
        else:
            alb_name = f"{out_fam}.albedo.webp"
            if card and alpha is not None:
                entry["alphaMode"] = "cutout"
                alb_u8 = np.clip(np.rint(np.concatenate([rgb, alpha[..., None]], axis=-1) * 255.0), 0, 255).astype(np.uint8)
                alb_bytes = _fast_webp_u8(alb_u8, "RGBA", lossless=False, quality=85)
            else:
                entry["alphaMode"] = "none"
                alb_u8 = np.clip(np.rint(rgb * 255.0), 0, 255).astype(np.uint8)
                alb_bytes = _fast_webp_u8(alb_u8, "RGB", lossless=False, quality=84)
            with open(os.path.join(dst_tex, alb_name), "wb") as fh:
                fh.write(alb_bytes)
            entry["files"] = {"map": alb_name}
        return out_fam, entry

    out_families = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
        for out_fam, entry in pool.map(_bake_one_fam, sorted(resolved.items())):
            out_families[out_fam] = entry

    pack_doc = {
        "what": "generated by godot/tools/export_all_arcologies_godot.py (packFormat 2 oct8 + mipVariance); do not edit",
        "build": "arcologies-menagerie",
        "packFormat": 2,
        "packVersion": 2,
        "normalEncoding": "oct8",
        "size": 512,
        "families": out_families,
    }
    with open(os.path.join(dst_tex, "pack.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(pack_doc, fh, indent=1, sort_keys=True)
        fh.write("\n")

    # Hardlink shared tex/ into targets/tex/ and settlements/tex/ so `KratorGltf.build(glb_path, 0.095)`
    # (`path.get_base_dir() + "/tex/pack.json"`) resolves automatically with zero duplicated blocks on disk!
    for sub in ("targets", "settlements"):
        sub_dir = os.path.join(OUT_ROOT, sub)
        if not os.path.isdir(sub_dir):
            continue
        sub_tex = os.path.join(sub_dir, "tex")
        shutil.rmtree(sub_tex, ignore_errors=True)
        os.makedirs(sub_tex, exist_ok=True)
        for fn in os.listdir(dst_tex):
            src_f = os.path.join(dst_tex, fn)
            dst_f = os.path.join(sub_tex, fn)
            try:
                os.link(src_f, dst_f)
            except OSError:
                shutil.copy2(src_f, dst_f)

    total_bytes = sum(os.path.getsize(os.path.join(dst_tex, fn)) for fn in os.listdir(dst_tex))
    print(
        f"Packed {len(out_families)} packFormat=2 (oct8 + mipVariance) families into "
        f"godot/data/arcologies/tex ({total_bytes / 1e6:.2f} MB) in {time.time() - t0:.1f}s",
        flush=True,
    )
    return len(out_families), total_bytes


async def amain(workers, only_ids, tex_only=False):
    import harness as H
    from playwright.async_api import async_playwright

    t_start = time.time()
    os.makedirs(os.path.join(OUT_ROOT, "targets"), exist_ok=True)
    os.makedirs(os.path.join(OUT_ROOT, "settlements"), exist_ok=True)

    results = []
    if not tex_only:
        jobs = discover_jobs(only_ids)
        print(f"Discovered {len(jobs)} arcology export jobs (workers={workers})...", flush=True)
        temp_built = ensure_pages_ready(jobs)
        init_file = "/tmp/_krator_arcologies_norender.js"
        with open(init_file, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(NO_RENDER_INIT_JS)

        gl_args = [
            "--use-gl=swiftshader",
            "--enable-webgl",
            "--ignore-gpu-blocklist",
            "--js-flags=--max-old-space-size=8192",
        ]
        try:
            async with async_playwright() as p:
                with serve_threaded(REPO) as port:
                    q = asyncio.Queue()
                    for j in jobs:
                        q.put_nowait(j)
                    n_w = max(1, min(workers, len(jobs)))
                    tasks = [
                        asyncio.create_task(worker_loop(i + 1, q, results, H, p, port, init_file, gl_args))
                        for i in range(n_w)
                    ]
                    await asyncio.gather(*tasks)
        finally:
            if os.path.isfile(init_file):
                os.remove(init_file)
            if temp_built:
                cleanup_temp_built(temp_built)

    # Sort results deterministically: primary arcologies & settlements sorted by id
    results.sort(key=lambda r: r[0])

    # Merge with any existing meta files on disk
    all_items_by_id = {arc_id: (arc_id, glb_abs, meta_rel, meta) for (arc_id, glb_abs, meta_rel, meta) in results}
    for sub in ("targets", "settlements"):
        sdir = os.path.join(OUT_ROOT, sub)
        if not os.path.isdir(sdir):
            continue
        for fn in sorted(os.listdir(sdir)):
            if not fn.endswith(".meta.json"):
                continue
            aid = fn[: -len(".meta.json")]
            if aid in all_items_by_id:
                continue
            m_abs = os.path.join(sdir, fn)
            g_abs = os.path.join(sdir, f"{aid}.glb")
            if os.path.isfile(g_abs):
                with open(m_abs, encoding="utf-8") as fh:
                    mdoc = json.load(fh)
                all_items_by_id[aid] = (aid, g_abs, f"{sub}/{fn}", mdoc)

    merged_items = [all_items_by_id[k] for k in sorted(all_items_by_id.keys())]
    tex_fams, tex_bytes = build_pack_format2_shared_tex(merged_items)

    entries = []
    aliases = {
        "torus": "ring",
        "torus-settlement": "torus-city",
        "drum-settlement": "drum-city",
        "arcodiga-settlement": "arcodiga-city",
        "kopadiga": "arcodiga-city",
        "forest-ring": "ring",
    }
    for arc_id, _glb_abs, meta_rel, meta in merged_items:
        entries.append(
            {
                "id": arc_id,
                "title": meta["title"],
                "kind": meta["kind"],
                "source": meta["source"],
                "glb": meta["glb"],
                "meta": meta_rel,
                "bytes": meta["bytes"],
                "seating_mode": meta["seating_mode"],
                "span_m": meta["span_m"],
                "height_m": meta["height_m"],
                "ground_y": meta["ground_y"],
                "collider_count": meta["collider_count"],
                "triangles": int(round(meta.get("stats", {}).get("triangles", 0))),
                "meshes": int(meta.get("stats", {}).get("meshes", 0)),
            }
        )

    manifest = {
        "format": "krator-arcology-menagerie",
        "version": 1,
        "packFormat": 2,
        "normalEncoding": "oct8",
        "bevel_m": 0.095,
        "count": len(entries),
        "tex_families": tex_fams,
        "tex_bytes": tex_bytes,
        "aliases": aliases,
        "arcologies": entries,
    }
    manifest_path = os.path.join(OUT_ROOT, "menagerie_manifest.json")
    with open(manifest_path, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(manifest, fh, indent=2)
        fh.write("\n")

    print(
        f"\nCompleted {len(entries)} arcologies -> godot/data/arcologies/menagerie_manifest.json "
        f"in {time.time() - t_start:.1f}s!",
        flush=True,
    )


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--workers", type=int, default=5, help="Parallel Playwright Chromium workers")
    ap.add_argument("--only", default="", help="Comma-separated arcology IDs to export")
    ap.add_argument("--tex-only", action="store_true", help="Rebuild shared packFormat 2 tex & manifest from exported GLBs")
    args = ap.parse_args()
    only_ids = [s.strip() for s in args.only.split(",") if s.strip()] if args.only else None
    asyncio.run(amain(args.workers, only_ids, tex_only=args.tex_only))


if __name__ == "__main__":
    main()
