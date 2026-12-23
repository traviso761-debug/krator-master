#!/usr/bin/env python3
"""Export the 5 dedicated Hero Native Godot 4.7.2 Arcology Scenes into
`godot/data/arcologies/{star_arcology,forbidden_city,arcoforte,cascade,metropolis}/`:
  1. `star_arcology`   (`kits/star-arcology/`)
  2. `forbidden_city`  (`kits/forbidden-city/`)
  3. `arcoforte`       (`kits/arcoforte/`)
  4. `cascade`         (`kits/cascade/` — site + republican, intact & ruined states + kinetic pivots)
  5. `metropolis`      (`kits/metropolis/` — 24-tower district: 16 archetypes + Ancients/wild + KSHELL tiers + open Spindle/Ledger storeys)

Each folder receives clean `.glb` file(s), `<slug>_site.json` structural/zone/water/collider metadata,
and a `packFormat: 2` (`oct8` hemisphere-octahedral normals + `mipVariance` specular AA) `tex/` pack.
"""
import argparse
import asyncio
import base64
import json
import os
import shutil
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, os.path.join(REPO, "tools"))
sys.path.insert(0, os.path.join(REPO, "tools", "textures"))

DEFAULT_CHROME = "/opt/ms-playwright/chromium-1255/chrome-linux64/chrome"
if "KRATOR_CHROME" not in os.environ and os.path.isfile(DEFAULT_CHROME):
    os.environ["KRATOR_CHROME"] = DEFAULT_CHROME

ARCO_ROOT = os.path.join(REPO, "godot", "data", "arcologies")
SPIKE_INJECT = [
    os.path.join(REPO, "godot", "tools", "vendor", "GLTFExporter.r128.js"),
    os.path.join(REPO, "godot", "tools", "spike_export.js"),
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

# ---------------------------------------------------------------------------
# 1. STAR ARCOLOGY (`kits/star-arcology`)
# ---------------------------------------------------------------------------
PREP_STAR_ARCOLOGY_JS = r"""async () => {
  const P = SA.STAGE.plan;
  // Re-draw Grand Star with two open portals on its south chevron flanks so the player can walk into the Grand Star Atrium!
  if (SA.STAGE.groups.grand) {
    scene.remove(SA.STAGE.groups.grand);
  }
  const grand = P.stars[0];
  const gPts = SA.outline(grand, 0, false);
  const grandDoors = [];
  for (const ei of [0, gPts.length - 1]) {
    const a = gPts[ei], b = gPts[(ei + 1) % gPts.length];
    const N = SA.edgeOut(gPts, ei);
    const t = ei === 0 ? 0.24 : 0.76;
    grandDoors.push({
      x: a[0] + (b[0] - a[0]) * t,
      z: a[1] + (b[1] - a[1]) * t,
      n: N,
      w: 5.6,
      h: 6.4,
      y: grand.base
    });
  }
  const Bg = SA.builder();
  SA.drawStar(grand, Bg, P.seed, grandDoors);
  const gNew = Bg.finish('sa.grand', 'The Grand Star');
  // Hide shut door leaves on the Grand Star so the portals are physically open thresholds
  gNew.traverse(o => {
    if (o && o.isMesh && (o.userData && o.userData.door || /door/i.test(o.name || ''))) {
      o.visible = false;
    }
  });
  scene.add(gNew);
  SA.STAGE.groups.grand = gNew;

  if (SA.STAGE.groups.flora) SA.STAGE.groups.flora.visible = false;
  scene.updateMatrixWorld(true);
  scene.traverse(o => {
    if (!o || !o.isMesh) return;
    const nm = (o.name || '') + ' ' + ((o.parent && o.parent.name) || '');
    if (/\b(sky|giant|sa\.ground)\b/i.test(nm)) { o.visible = false; return; }
    const m = Array.isArray(o.material) ? o.material[0] : o.material;
    if (m && (m.isShaderMaterial || m.isRawShaderMaterial)) { o.visible = false; return; }
    if (!o.isInstancedMesh && o.geometry) {
      if (!o.geometry.boundingBox) o.geometry.computeBoundingBox();
      const bb = o.geometry.boundingBox.clone().applyMatrix4(o.matrixWorld);
      if ((bb.max.x - bb.min.x > 2200 || bb.max.z - bb.min.z > 2200) && (bb.max.y - bb.min.y < 220)) {
        o.visible = false;
      }
    }
  });

  const trees = [];
  (P.beds || []).forEach(b => {
    (b.trees || []).forEach(t => {
      trees.push({ x: +t.x.toFixed(2), y: +t.y.toFixed(2), z: +t.z.toFixed(2), scale: +t.scale.toFixed(2) });
    });
  });

  const stars = P.stars.map(st => ({
    id: st.id,
    name: st.name,
    kind: st.kind,
    cx: +st.cx.toFixed(2),
    cz: +st.cz.toFixed(2),
    n: st.n,
    rot: +st.rot.toFixed(4),
    base: +st.base.toFixed(2),
    height: +st.height.toFixed(2),
    footprint: SA.footprint(st).map(p => [+p[0].toFixed(2), +p[1].toFixed(2)]),
    tiers: st.tiers.map(t => ({
      id: t.id,
      k: t.k,
      R: +t.R.toFixed(2),
      r: +t.r.toFixed(2),
      rot: +t.rot.toFixed(4),
      y0: +t.y0.toFixed(2),
      y1: +t.y1.toFixed(2),
      topY: +(t.ring ? t.ring.y : (t.crown ? t.crown.y : t.y1)).toFixed(2),
      ringS: t.ring ? +t.ring.s.toFixed(3) : 0.0,
      pts: SA.outline(st, t.k, false).map(p => [+p[0].toFixed(2), +p[1].toFixed(2)])
    }))
  }));

  const siteMeta = {
    format: 'krator-hero-arcology-site',
    slug: 'star_arcology',
    seed: P.seed,
    plinths: P.plinths.map(pl => ({
      id: pl.id, n: pl.n, R: pl.R, r: pl.r, rot: +pl.rot.toFixed(4),
      y0: pl.y0, y1: pl.y1,
      pts: pl.pts.map(p => [+p[0].toFixed(2), +p[1].toFixed(2)])
    })),
    fort: {
      y0: P.fort.y0, y1: P.fort.y1, t: P.fort.t, gateHalf: P.fort.gateHalf,
      segments: (P.fort.segments || []).map(s => ({
        a: [+s.a[0].toFixed(2), +s.a[1].toFixed(2)],
        b: [+s.b[0].toFixed(2), +s.b[1].toFixed(2)],
        t: P.fort.t, y0: P.fort.y0, y1: P.fort.y1
      })),
      turrets: P.fort.turrets.map(t => ({ id: t.id, x: +t.x.toFixed(2), z: +t.z.toFixed(2), r: t.r, h: +t.h.toFixed(2) }))
    },
    gate: P.gate,
    portal: P.portal,
    grandDoors: grandDoors.map(d => ({ x: +d.x.toFixed(2), z: +d.z.toFixed(2), w: d.w, h: d.h, y: d.y })),
    stairs: P.stairs,
    pools: P.pools,
    axes: P.axes,
    lamps: (P.lamps || []).map(l => ({ x: l.x, z: l.z, y0: l.y0, h: l.h })),
    stars,
    trees,
    slots: SA.settlementSlots(P),
  };

  scene.traverse(o => {
    if (!o || !o.isMesh || !o.material || typeof KMAT === 'undefined') return;
    const ms = Array.isArray(o.material) ? o.material : [o.material];
    ms.forEach(m => {
      if (!m || (m.userData && m.userData.lib)) return;
      const nm = m.name || '';
      const fam = nm.startsWith('sa.') ? nm.slice(3) : '';
      if (!fam) return;
      const pk = KMAT.packed('star-arcology', fam);
      if (pk && pk.lib) m.userData = Object.assign({}, m.userData, { lib: pk.lib, fam });
    });
  });

  scene.updateMatrixWorld(true);
  const gltf = await KSPIKE.gltf([-760, -760, 760, 760], { name: 'star_arcology', maxTextureSize: 1024 });
  return { gltfs: { 'star_arcology.glb': gltf }, siteMeta };
}"""

# ---------------------------------------------------------------------------
# 2. FORBIDDEN CITY (`kits/forbidden-city`)
# ---------------------------------------------------------------------------
PREP_FORBIDDEN_CITY_JS = r"""async () => {
  const P = FC.STAGE.plan;
  if (FC.STAGE.groups.flora) FC.STAGE.groups.flora.visible = false;
  scene.updateMatrixWorld(true);
  scene.traverse(o => {
    if (!o || !o.isMesh) return;
    const nm = (o.name || '') + ' ' + ((o.parent && o.parent.name) || '');
    if (/\b(sky|giant|fc\.ground)\b/i.test(nm)) { o.visible = false; return; }
    const m = Array.isArray(o.material) ? o.material[0] : o.material;
    if (m && (m.isShaderMaterial || m.isRawShaderMaterial)) { o.visible = false; return; }
    if (!o.isInstancedMesh && o.geometry) {
      if (!o.geometry.boundingBox) o.geometry.computeBoundingBox();
      const bb = o.geometry.boundingBox.clone().applyMatrix4(o.matrixWorld);
      if ((bb.max.x - bb.min.x > 2600 || bb.max.z - bb.min.z > 2600) && (bb.max.y - bb.min.y < 120)) {
        o.visible = false;
      }
    }
  });

  const siteMeta = {
    format: 'krator-hero-arcology-site',
    slug: 'forbidden_city',
    seed: P.seed,
    dim: FC.DIM,
    sanctum: { RP: P.sanctum.RP, YP: P.sanctum.YP, apothem: P.sanctum.apothem, top: P.sanctum.top },
    waters: (P.waters || []).map(w => ({
      id: w.id,
      name: w.name,
      level: +w.level.toFixed(2),
      outer: w.outer.map(p => [+p[0].toFixed(2), +p[1].toFixed(2)]),
      hole: w.hole.map(p => [+p[0].toFixed(2), +p[1].toFixed(2)])
    })),
    courts: (P.points || []).map(pt => ({
      id: pt.court.id,
      code: pt.code,
      name: pt.name,
      fn: pt.fn,
      side: pt.side,
      cx: +pt.court.c[0].toFixed(2),
      cz: +pt.court.c[1].toFixed(2),
      R: +pt.court.R.toFixed(2),
      pts: pt.court.pts.map(p => [+p[0].toFixed(2), +p[1].toFixed(2)])
    })),
    islands: (P.islands || []).map(is => ({
      id: is.id,
      name: is.name,
      fn: is.fn,
      cx: +is.c[0].toFixed(2),
      cz: +is.c[1].toFixed(2),
      R: +is.R.toFixed(2),
      y: +is.y.toFixed(2),
      pts: is.pts ? is.pts.map(p => [+p[0].toFixed(2), +p[1].toFixed(2)]) : []
    })),
    bridges: (P.bridges || []).map(b => ({
      id: b.id,
      name: b.name,
      a: [+b.a[0].toFixed(2), +b.a[1].toFixed(2)],
      b: [+b.b[0].toFixed(2), +b.b[1].toFixed(2)],
      w: +b.w.toFixed(2),
      y0: +b.y0.toFixed(2)
    })),
    gates: (P.gates || []).map(g => ({
      id: g.id,
      name: g.name,
      kind: g.kind,
      x: +g.x.toFixed(2),
      z: +g.z.toFixed(2),
      y0: +g.y0.toFixed(2),
      rot: +(g.rot == null ? 0 : g.rot).toFixed(4),
      w: +g.w.toFixed(2),
      d: +g.d.toFixed(2),
      wall: +g.wall.toFixed(2),
      rise: +g.rise.toFixed(2),
      archW: +(g.archW || 10).toFixed(2),
      archH: +(g.archH || 11).toFixed(2)
    })),
    walls: (P.walls || []).map(w => ({
      id: w.id,
      a: [+w.a[0].toFixed(2), +w.a[1].toFixed(2)],
      b: [+w.b[0].toFixed(2), +w.b[1].toFixed(2)],
      t: +w.t.toFixed(2),
      h: +w.h.toFixed(2),
      y0: +(w.y0 == null ? FC.DIM.Y.plat : w.y0).toFixed(2)
    })),
    turrets: (P.turrets || []).map(t => ({
      id: t.id, x: +t.x.toFixed(2), z: +t.z.toFixed(2), r: +t.r.toFixed(2), h: +t.h.toFixed(2)
    })),
    terraces: (P.terraces || []).map(t => ({
      id: t.id, cx: +t.c[0].toFixed(2), cz: +t.c[1].toFixed(2), R: +t.R.toFixed(2), y0: +t.y0.toFixed(2), y1: +t.y1.toFixed(2)
    })),
    stairs: (P.stairs || []).map(s => ({
      id: s.id,
      a: [+s.a[0].toFixed(2), +s.a[1].toFixed(2), +s.a[2].toFixed(2)],
      b: [+s.b[0].toFixed(2), +s.b[1].toFixed(2), +s.b[2].toFixed(2)],
      w: +s.w.toFixed(2)
    })),
    stars: (P.stars || []).map(st => ({
      id: st.id,
      name: st.name,
      kind: st.kind,
      era: st.era,
      fn: st.fn,
      cx: +st.cx.toFixed(2),
      cz: +st.cz.toFixed(2),
      base: +st.base.toFixed(2),
      height: +st.height.toFixed(2),
      R0: +st.tiers[0].R.toFixed(2),
      r0: +st.tiers[0].r.toFixed(2),
      footprint: SA.footprint(st).map(p => [+p[0].toFixed(2), +p[1].toFixed(2)])
    })),
    ranges: (P.ranges || []).map(r => ({
      id: r.id,
      name: r.name,
      cx: +((r.rect[0][0] + r.rect[2][0]) * 0.5).toFixed(2),
      cz: +((r.rect[0][1] + r.rect[2][1]) * 0.5).toFixed(2),
      y0: +r.y0.toFixed(2),
      len: +r.len.toFixed(2),
      depth: +r.depth.toFixed(2),
      h: +r.h.toFixed(2),
      rot: +Math.atan2(-(r.rect[1][1] - r.rect[0][1]), r.rect[1][0] - r.rect[0][0]).toFixed(4)
    })),
    lamps: (P.lamps || []).map(l => ({ x: +l.x.toFixed(2), y: +l.y.toFixed(2), z: +l.z.toFixed(2), h: +l.h.toFixed(2) })),
    trees: (P.trees || []).map(t => ({ x: +t.x.toFixed(2), y: +t.y.toFixed(2), z: +t.z.toFixed(2), scale: +(t.scale || 1.0).toFixed(2) })),
    hexOuter: (P.hexOuter || []).map(p => [+p[0].toFixed(2), +p[1].toFixed(2)]),
  };

  scene.updateMatrixWorld(true);
  const gltf = await KSPIKE.gltf([-1120, -1120, 1120, 1120], { name: 'forbidden_city', maxTextureSize: 1024 });
  return { gltfs: { 'forbidden_city.glb': gltf }, siteMeta };
}"""

# ---------------------------------------------------------------------------
# 3. ARCOFORTE (`kits/arcoforte`)
# ---------------------------------------------------------------------------
PREP_ARCOFORTE_JS = r"""async () => {
  // Bind Arcoforte's architectural materials onto kits/ancients library families so KratorKmat upgrades them to library.gdshader!
  if (typeof KMAT !== 'undefined' && typeof MAT !== 'undefined') {
    KMAT.bindMat('ancients', MAT, {
      tile: { afShell: 16, afConc: 16, afSoffit: 16, afPave: 16, afBronze: 8, afTimber: 8 },
      alias: {
        afShell: 'white',
        afConc: 'concrete',
        afSoffit: 'concrete',
        afPave: 'paving',
        afBronze: 'verdigris',
        afTimber: 'timber'
      }
    });
  }
  while (window._texPending > 0) {
    await new Promise(r => setTimeout(r, 30));
  }

  // Materialize ALL 12 furnished interior zones (`af:unit:<id>`) at cutaway level 0 so rooms are open from above and tagged with `af_zone`!
  const built = AF_INT_HOST.built;
  const zoneRecords = [];
  built.units.forEach(u => {
    AF_INT_HOST.showUnit({ id: u.id }, 0);
    zoneRecords.push({
      id: u.id,
      name: u.name,
      zone: u.zone,
      sector: u.sector,
      kept: !!u.kept,
      x: +u.x.toFixed(2),
      z: +u.z.toFixed(2),
      w: +(u.w == null ? (u.r * 2) : u.w).toFixed(2),
      d: +(u.d == null ? (u.r * 2) : u.d).toFixed(2),
      r: u.r == null ? null : +u.r.toFixed(2),
      storeys: u.storeys.map(st => ({
        id: st.id,
        level: st.level,
        name: st.levelName,
        sector: st.sector,
        y: +st.y.toFixed(2),
        h: +st.h.toFixed(2),
        rooms: st.rooms.length
      }))
    });
  });

  const intRoot = scene.getObjectByName('arcoforte:interiors');
  if (intRoot) {
    intRoot.children.forEach(ug => {
      const uid = (ug.name || '').replace(/^af:unit:/, '');
      ug.visible = true;
      ug.children.forEach((sg, sIdx) => {
        sg.visible = (sIdx === 0);
        sg.traverse(m => {
          if (!m || !m.isMesh) return;
          m.userData = Object.assign({}, m.userData, { af_zone: uid, af_storey: sIdx });
          if (m.material && !m.material.userData?.lib && /^af:walls:/.test(m.name || '')) {
            m.material.userData = Object.assign({}, m.material.userData, { lib: 'concrete.ancient', fam: 'concrete' });
          }
        });
      });
    });
  }

  scene.updateMatrixWorld(true);
  scene.traverse(o => {
    if (!o || !o.isMesh) return;
    const nm = (o.name || '') + ' ' + ((o.parent && o.parent.name) || '');
    if (/\b(sky|giant)\b/i.test(nm) || o.name === 'ground' || o.name === 'sea') { o.visible = false; return; }
    const m = Array.isArray(o.material) ? o.material[0] : o.material;
    if (m && (m.isShaderMaterial || m.isRawShaderMaterial)) { o.visible = false; return; }
  });

  // Sample exact ARCOFORTE.groundAt(AF_PLAN, x, z) coastal sea-cliff & park valley heightfield (161x161, 8 m cell = [-640..640])
  const gridN = 161, cellM = 8.0, halfM = (gridN - 1) * cellM * 0.5;
  const hGrid = [];
  for (let j = 0; j < gridN; j++) {
    const z = -halfM + j * cellM;
    for (let i = 0; i < gridN; i++) {
      const x = -halfM + i * cellM;
      hGrid.push(+ARCOFORTE.groundAt(AF_PLAN, x, z).toFixed(2));
    }
  }

  const P = AF_PLAN;
  const WREC = ARCOFORTE.waterRecords(P, WATER, null);
  const siteMeta = {
    format: 'krator-hero-arcology-site',
    slug: 'arcoforte',
    seed: P.seed,
    state: P.state,
    dim: P.dim,
    groundGrid: { n: gridN, cell: cellM, half: halfM, h: hGrid },
    zones: zoneRecords,
    harbour: {
      box: P.hull.harbourBox,
      dockBox: P.hull.dockBox,
      marinaBox: P.hull.marinaBox,
      decks: (P.harbour && P.harbour.decks || []).map(d => ({
        id: d.id, x: +(d.x || 0).toFixed(2), z: +(d.z || -290).toFixed(2),
        y: +(d.y || 5.5).toFixed(2), w: +(d.w || 148).toFixed(2), d: +(d.d || 84).toFixed(2)
      })),
      vessels: (P.harbour && P.harbour.vessels || []).map(v => ({
        id: v.id, kind: v.kind, x: +v.x.toFixed(2), z: +v.z.toFixed(2), yaw: +(v.yaw || 0).toFixed(3), len: +(v.len || 18).toFixed(1)
      }))
    },
    rotunda: {
      x: +P.dim.ROT_X.toFixed(2),
      z: +P.dim.ROT_Z.toFixed(2),
      r: +(P.rotunda && P.rotunda.r || 44).toFixed(2),
      y0: +(P.rotunda && P.rotunda.y0 || 70).toFixed(2),
      y1: +(P.rotunda && P.rotunda.y1 || 222).toFixed(2)
    },
    towers: (P.towers || []).map(t => ({
      id: t.id, x: +t.x.toFixed(2), z: +t.z.toFixed(2),
      w: +(t.w || 32).toFixed(2), d: +(t.d || 28).toFixed(2),
      y0: +(t.y0 || 28).toFixed(2), y1: +(t.y1 || 260).toFixed(2)
    })),
    bastions: (P.bastions || []).map(b => ({
      id: b.id, x: +(b.cx == null ? (b.x || 0) : b.cx).toFixed(2), z: +(b.cz == null ? (b.z || 0) : b.cz).toFixed(2),
      y0: +(b.y0 || 84).toFixed(2), y1: +(b.y1 || 144).toFixed(2),
      w: +(b.w || 54).toFixed(2), d: +(b.d || 44).toFixed(2), yaw: +(b.yaw || 0).toFixed(4)
    })),
    skyCrown: {
      y0: 258.0,
      y1: 300.0,
      heliport: P.skyCrown && P.skyCrown.heliport ? {
        x: +(P.skyCrown.heliport.x || 0).toFixed(2),
        z: +(P.skyCrown.heliport.z || -248).toFixed(2),
        y: +(P.skyCrown.heliport.y || 276).toFixed(2),
        r: +(P.skyCrown.heliport.r || 26).toFixed(2)
      } : { x: 0, z: -248, y: 276, r: 26 }
    },
    waters: {
      seaLevel: 0.0,
      seaNorthMaxZ: -152.0,
      still: (WREC.still || []).map(s => ({ name: s.name, bounds: s.bounds, level: s.level })),
      flow: (WREC.flow || []).map(f => ({ name: f.name, width: f.width, pts: f.pts }))
    },
    area: AF_INT_HOST.area,
  };

  // Export exterior architecture & vessels in `arcoforte.glb` and all 12 interior zones in `arcoforte_interiors.glb`
  if (intRoot) intRoot.visible = false;
  scene.updateMatrixWorld(true);
  const gltfExt = await KSPIKE.gltf([-460, -440, 460, 540], { name: 'arcoforte', maxTextureSize: 1024 });

  // Now isolate only `arcoforte:interiors` for `arcoforte_interiors.glb`
  const visKeep = [];
  scene.children.forEach(c => {
    visKeep.push([c, c.visible]);
    c.visible = (c === intRoot);
  });
  if (intRoot) intRoot.visible = true;
  scene.updateMatrixWorld(true);
  const gltfInt = await KSPIKE.gltf([-460, -440, 460, 540], { name: 'arcoforte_interiors', maxTextureSize: 1024 });
  visKeep.forEach(([c, v]) => { c.visible = v; });

  return {
    gltfs: {
      'arcoforte.glb': gltfExt,
      'arcoforte_interiors.glb': gltfInt
    },
    siteMeta
  };
}"""

# ---------------------------------------------------------------------------
# 4. CASCADE ARCOLOGY (`kits/cascade`)
# ---------------------------------------------------------------------------
PREP_CASCADE_JS = r"""async () => {
  scene.updateMatrixWorld(true);
  // Hide sky, giant, ShaderMaterial water, ground patches, and biome card flora
  scene.traverse(o => {
    if (!o || !o.isMesh) return;
    const nm = (o.name || '') + ' ' + ((o.parent && o.parent.name) || '');
    if (/\b(sky|giant|av\.flora)\b/i.test(nm) || o.name === 'ground') { o.visible = false; return; }
    const m = Array.isArray(o.material) ? o.material[0] : o.material;
    if (m && (m.isShaderMaterial || m.isRawShaderMaterial)) { o.visible = false; return; }
  });
  const floraGrp = AV.STAGE.siteGroup && AV.STAGE.siteGroup.getObjectByName('av.flora');
  if (floraGrp) floraGrp.visible = false;

  const avAlias = { slab: 'concrete', partWall: 'white' };
  scene.traverse(o => {
    if (!o || !o.isMesh || !o.material || typeof KMAT === 'undefined') return;
    const ms = Array.isArray(o.material) ? o.material : [o.material];
    ms.forEach(m => {
      if (!m || (m.userData && m.userData.lib)) return;
      const nm = m.name || '';
      const raw = nm.startsWith('av.') ? nm.slice(3) : '';
      const fam = avAlias[raw] || raw;
      if (!fam) return;
      const pk = KMAT.packed('cascade', fam);
      if (pk && pk.lib) m.userData = Object.assign({}, m.userData, { lib: pk.lib, fam });
    });
  });

  const sRef = AV.SITES.refurbished;
  const sInt = AV.SITES.intact;
  const sRui = AV.SITES.ruined;
  const pRef = sRef.plan, pInt = sInt.plan, pRui = sRui.plan;
  const HH = pRef.hydroHall;

  // Locate kineticGroup on `sRef.hero` (the Group holding the waterwheels, bevel gears, line-shafts, dynamos & trip-hammers!)
  let kineticGrp = null;
  sRef.hero.children.forEach(ch => {
    if (ch.isGroup && ch.children.length >= 10 && ch.children.some(sub => sub.isGroup && sub.children.length > 0)) {
      kineticGrp = ch;
    }
  });

  // Reset every kinetic sub-group to local (0, 0, 0) & zero rotation during kinetic export so each mesh is centered on its true axle pivot!
  const kineticSpecs = [];
  if (kineticGrp) {
    kineticGrp.children.forEach((kg, idx) => {
      const inner = kg.children[0];
      const kid = (inner && inner.name) ? inner.name : ('av.kinetic.' + idx);
      const px = +kg.position.x.toFixed(3), py = +kg.position.y.toFixed(3), pz = +kg.position.z.toFixed(3);
      const ry = +kg.rotation.y.toFixed(4);
      let kind = 'spin_x', axis = 'x', rate = 1.2, phase = 0.0, sgn = px < 0 ? -1 : 1;
      if (/wheel/i.test(kid) && Math.abs(pz) < 40) {
        const wh = HH.wheels.find(w => w.id === kid);
        kind = 'waterwheel';
        axis = 'x';
        rate = wh ? -((wh.rpm / 7.5) * 0.85) : -1.45;
      } else if (/paddle|rep\.wheel/i.test(kid) || Math.abs(ry) > 0.01) {
        kind = 'paddlewheel';
        axis = 'z';
        rate = 0.85;
      } else if (/gears/i.test(kid)) {
        kind = 'bevel_gear';
        axis = 'y';
        rate = (idx % 2 === 0 ? 1.35 : -1.35);
      } else if (/shaft/i.test(kid)) {
        const ls = HH.lineShafts.find(l => l.id === kid);
        kind = 'lineshaft';
        axis = (ls && ls.axis === 'z') ? 'z' : 'x';
        rate = axis === 'z' ? (px < 0 ? 2.1 : -2.1) : 2.0;
      } else if (/rotor/i.test(kid)) {
        kind = 'dynamo_rotor';
        axis = 'x';
        rate = (idx % 2 === 0 ? 4.8 : -4.8);
      } else if (/\.cam$/i.test(kid)) {
        kind = 'hammer_cam';
        axis = 'z';
        rate = sgn * 1.9;
      } else if (/\.helve$/i.test(kid)) {
        const th = HH.tripHammers.find(t => kid.indexOf(t.id) === 0);
        kind = 'trip_hammer';
        axis = 'hammer_z';
        rate = 1.9;
        phase = th ? +th.phase.toFixed(4) : 0.0;
      }
      kineticSpecs.push({ id: kid, kind, axis, pivot: [px, py, pz], yaw: ry, rate: +rate.toFixed(4), phase, sgn });
      kg.userData._savedPos = kg.position.clone();
      kg.userData._savedRot = kg.rotation.clone();
      kg.traverse(m => {
        if (m && m.isMesh) {
          m.userData = Object.assign({}, m.userData, { av_kinetic: kid });
        }
      });
    });
  }

  function setOnlyVisible(targets) {
    const keep = new Set(targets.filter(Boolean));
    [AV.STAGE.siteGroup, sRef.hero, sRef.hallProps, sInt.hero, sInt.hallProps, sRui.hero].forEach(g => {
      if (g) g.visible = keep.has(g);
    });
  }

  // 1) Site (Elevated Headrace Aqueduct Viaduct, Sluice Locks, 4 Barges, Twin Circular Gardens)
  setOnlyVisible([AV.STAGE.siteGroup]);
  scene.position.set(0, 0, 0);
  scene.updateMatrixWorld(true);
  const gltfSite = await KSPIKE.gltf([-520, -520, 520, 520], { name: 'cascade_site', maxTextureSize: 1024 });

  // 2) Republican Refurbished Static Hero + Hall Props (kineticGrp hidden so kinetic pieces aren't double-baked!)
  if (kineticGrp) kineticGrp.visible = false;
  setOnlyVisible([sRef.hero, sRef.hallProps]);
  scene.position.set(0, 0, 0);
  scene.updateMatrixWorld(true);
  const gltfRep = await KSPIKE.gltf([-240, -240, 240, 240], { name: 'cascade_republican', maxTextureSize: 1024 });

  // 3) Kinetic Machinery GLB (each piece centered at local (0,0,0) so Godot pivots cleanly around `pivot`!)
  let gltfKin = null;
  if (kineticGrp) {
    setOnlyVisible([sRef.hero]);
    sRef.hero.children.forEach(ch => { ch.visible = (ch === kineticGrp); });
    kineticGrp.visible = true;
    kineticGrp.children.forEach(kg => {
      kg.position.set(0, 0, 0);
      kg.rotation.set(0, 0, 0);
    });
    scene.updateMatrixWorld(true);
    gltfKin = await KSPIKE.gltf([-120, -120, 120, 120], { name: 'cascade_kinetic', maxTextureSize: 1024 });
    // Restore hero children visibility
    sRef.hero.children.forEach(ch => { ch.visible = true; });
    kineticGrp.children.forEach(kg => {
      if (kg.userData._savedPos) kg.position.copy(kg.userData._savedPos);
      if (kg.userData._savedRot) kg.rotation.copy(kg.userData._savedRot);
    });
  }

  // 4) Ancient Intact Hero + Hall Props (shifted from (-900, 0, -700) to (0, 0, 0))
  setOnlyVisible([sInt.hero, sInt.hallProps]);
  scene.position.set(-sInt.x, 0, -sInt.z);
  scene.updateMatrixWorld(true);
  const gltfInt = await KSPIKE.gltf([-240, -240, 240, 240], { name: 'cascade_intact', maxTextureSize: 1024 });

  // 5) Post-Cataclysm Ruined Hero + KRUBBLE Mounds (shifted from (+900, 0, -700) to (0, 0, 0))
  setOnlyVisible([sRui.hero]);
  scene.position.set(-sRui.x, 0, -sRui.z);
  scene.updateMatrixWorld(true);
  const gltfRui = await KSPIKE.gltf([-260, -260, 260, 260], { name: 'cascade_ruined', maxTextureSize: 1024 });
  scene.position.set(0, 0, 0);

  // Sample site ground heightfield (161x161, 8 m cell = [-640..640])
  const gridN = 161, cellM = 8.0, halfM = (gridN - 1) * cellM * 0.5;
  const hGrid = [];
  for (let j = 0; j < gridN; j++) {
    const z = -halfM + j * cellM;
    for (let i = 0; i < gridN; i++) {
      const x = -halfM + i * cellM;
      hGrid.push(+AV.groundH(x, z).toFixed(2));
    }
  }

  const sp = AV.sitePlan(19690);
  const siteMeta = {
    format: 'krator-hero-arcology-site',
    slug: 'cascade',
    seed: 19690,
    dim: pRef.dim,
    groundGrid: { n: gridN, cell: cellM, half: halfM, h: hGrid },
    canals: AV.CANAL_LINES,
    cataracts: (HH.cataracts || []).map(c => ({
      id: c.id, name: c.name, lip: c.lip, dir: c.dir, drop: c.drop, speed: c.speed
    })),
    kinetic: kineticSpecs,
    towers: pRef.towers.map(t => ({ id: t.id, ring: t.ring, x: +t.x.toFixed(2), z: +t.z.toFixed(2), r: +t.r.toFixed(2), y1: +t.y1.toFixed(2) })),
    apses: pRef.apses.map(a => ({
      id: a.id, k: a.k, face: a.face, th: +a.th.toFixed(4),
      rMouth: +a.rMouth.toFixed(2), rBack: +a.rBack.toFixed(2), hw: +a.hw.toFixed(2), crownY: +a.crownY.toFixed(2),
      canal: !!a.canal, aqueduct: !!a.aqueduct
    })),
    decks: pRef.decks.map(d => ({ k: d.k, id: d.id, name: d.name, y: +d.y.toFixed(2), h: +d.h.toFixed(2), categories: d.categories })),
    barges: (sp.barges || []).map(b => ({ id: b.id, cargo: b.cargo, x: +b.x.toFixed(2), z: +b.z.toFixed(2), yaw: +(b.yaw || 0).toFixed(3) })),
    sluices: (sp.sluices || []).map(s => ({ id: s.id, name: s.name, x: +s.x.toFixed(2), y: +(s.y || 0).toFixed(2), z: +s.z.toFixed(2), w: +(s.w || 24).toFixed(2), d: +(s.d || 18).toFixed(2), h: +(s.h || 14).toFixed(2) })),
    trees: (sp.trees || []).slice(0, 180).map(t => ({ x: +t.x.toFixed(2), y: +t.y.toFixed(2), z: +t.z.toFixed(2), scale: +(t.scale || 1.0).toFixed(2) })),
    debris: (pRui.debris || []).map(d => ({ id: d.id, x: +d.x.toFixed(2), z: +d.z.toFixed(2), rx: +d.rx.toFixed(2), rz: +d.rz.toFixed(2), h: +d.h.toFixed(2) })),
  };

  const gltfs = {
    'cascade_site.glb': gltfSite,
    'cascade_republican.glb': gltfRep,
    'cascade_intact.glb': gltfInt,
    'cascade_ruined.glb': gltfRui,
  };
  if (gltfKin) gltfs['cascade_kinetic.glb'] = gltfKin;
  return { gltfs, siteMeta };
}"""

# ---------------------------------------------------------------------------
# 5. METROPOLIS (`kits/metropolis`)
# ---------------------------------------------------------------------------
PREP_METROPOLIS_JS = r"""async () => {
  while (!MPS.ready) {
    MPS.boot();
    if (!MPS.ready) await new Promise(r => setTimeout(r, 40));
  }
  mpClear();

  // Assemble a walkable 24-tower Ancient Metropolis District:
  //   - All 16 canonical Ancient tower archetypes (`spindle`, `ledger` + 14 `MP.DESIGN_KEYS`)
  //   - + 4 Ancients / overgrown wild ruin towers (`spindle.crown.wild`, `ledger.gutted.wild`, + 2 `MP.ANCIENT_KEYS`)
  //   - + 4 outer skyline `KSHELL`-tier perimeter towers (`lite` shell geometry + `KSHELL.record` tier metadata)
  const design16 = ['spindle', 'ledger'].concat(MP.DESIGN_KEYS);
  const ancKeys = (MP.ANCIENT_KEYS || []).slice(0, 2);

  // Curated non-overlapping 24-lot canyon street & plaza grid (central Grand Canyon Plaza around [-35..35, -35..35])
  const lotCoords = [
    // Inner Ring framing Central Canyon Plaza (4 hero landmarks, Spindle & Ledger facing the central skybridge!)
    [-105, -95, 0],          // 0: spindle.intact (audited open storeys L0 Lobby, L8 Flat, L22 Office!)
    [110, -95, 0],           // 1: ledger.intact  (audited open storeys L6 Office, L11 Council!)
    [-105, 105, 0],          // 2: organ.intact
    [110, 105, Math.PI],     // 3: cupola.intact
    // Mid Avenue Ring (12 remaining archetypes of the 16!)
    [-265, -95, 0],          // 4: wedge.intact
    [265, -95, Math.PI / 2], // 5: yoke.intact
    [-265, 105, 0],          // 6: reed.intact
    [265, 105, 0],           // 7: telescope.intact
    [-105, -265, 0],         // 8: stalk.intact
    [110, -265, 0],          // 9: swell.intact
    [-105, 275, 0],          // 10: terrace.intact
    [110, 275, Math.PI],     // 11: crescent.intact
    [-265, -265, 0],         // 12: terrarium.intact
    [265, -265, 0],          // 13: arcades.intact
    [-265, 275, 0],          // 14: pods.intact
    [265, 275, 0],           // 15: spiral.intact
    // Outer Avenue Quarter (4 Ancients & Wild Ruin Towers: #16..#19)
    [-435, -95, 0],          // 16: spindle.crown.wild
    [435, -95, Math.PI / 2], // 17: ledger.gutted.wild
    [-435, 115, 0],          // 18: ancient[0].intact
    [435, 115, Math.PI],     // 19: ancient[1].intact
    // Skyline KSHELL Range-Tier Ring (4 KSHELL tier towers: #20..#23)
    [-435, -310, 0],         // 20: KSHELL tier spindle.intact
    [435, -310, 0],          // 21: KSHELL tier ledger.intact
    [-435, 320, Math.PI / 2],// 22: KSHELL tier spindle.gutted
    [435, 320, 0],           // 23: KSHELL tier ledger.gutted
  ];

  const towerSpecs = [];
  for (let i = 0; i < 16; i++) {
    const fam = design16[i];
    towerSpecs.push({ idx: i, fam, look: 'intact', key: fam + '.intact', tier: 'hero', x: lotCoords[i][0], z: lotCoords[i][1], yaw: lotCoords[i][2] });
  }
  towerSpecs.push({ idx: 16, fam: 'spindle', look: 'crown.wild', key: 'spindle.crown.wild', tier: 'hero_wild', x: lotCoords[16][0], z: lotCoords[16][1], yaw: lotCoords[16][2] });
  towerSpecs.push({ idx: 17, fam: 'ledger', look: 'gutted.wild', key: 'ledger.gutted.wild', tier: 'hero_wild', x: lotCoords[17][0], z: lotCoords[17][1], yaw: lotCoords[17][2] });
  ancKeys.forEach((ak, ai) => {
    const c = lotCoords[18 + ai];
    towerSpecs.push({ idx: 18 + ai, fam: ak, look: 'intact', key: ak + '.intact', tier: 'hero_ancient', x: c[0], z: c[1], yaw: c[2] });
  });
  // Fill if ancKeys had fewer than 2
  while (towerSpecs.length < 20) {
    const ci = towerSpecs.length, c = lotCoords[ci];
    towerSpecs.push({ idx: ci, fam: 'swell', look: 'intact', key: 'swell.intact', tier: 'hero', x: c[0], z: c[1], yaw: c[2] });
  }
  const kshellKeys = [
    ['spindle', 'intact'],
    ['ledger', 'intact'],
    ['spindle', 'gutted'],
    ['ledger', 'gutted']
  ];
  kshellKeys.forEach(([fam, look], ki) => {
    const ci = 20 + ki, c = lotCoords[ci];
    towerSpecs.push({ idx: ci, fam, look, key: fam + '.' + look, tier: 'kshell', x: c[0], z: c[1], yaw: c[2] });
  });

  const placedTowers = [];
  towerSpecs.forEach(ts => {
    const F = MP.FAMILY[ts.fam] || MP.DESIGNS[ts.fam] || MP.ANCIENTS[ts.fam];
    const isShellTier = ts.tier === 'kshell';
    let grp = null;
    if (isShellTier) {
      // Lite shell-tier geometry + KSHELL.record metadata (clean PBR without custom raymarch ShaderMaterial)
      const H = MP.hero(ts.fam, ts.look, true);
      grp = new THREE.Group();
      H.children.forEach(m => {
        let c = m.clone();
        if (m.isInstancedMesh) {
          c = new THREE.InstancedMesh(m.geometry, m.material, m.count);
          c.instanceMatrix = m.instanceMatrix;
          c.instanceColor = m.instanceColor;
        }
        c.userData = Object.assign({}, c.userData, { mp_tier: 'kshell', mp_tower: ts.id || ('mp.d.' + ts.idx) });
        grp.add(c);
      });
      grp.position.set(ts.x, 0, ts.z);
      grp.rotation.y = ts.yaw;
      scene.add(grp);
      MPS.live.push(grp);
    } else {
      grp = mpHero(ts.key, ts.x, ts.z, ts.yaw, false);
    }
    let shellRec = null;
    if (F && !F.design && typeof KSHELL !== 'undefined') {
      try { shellRec = KSHELL.record(F, { texel: 0.25 }); } catch (_e) { shellRec = null; }
    }
    const w = F && F.footprint ? (F.footprint.w || (F.footprint.r * 2) || 64) : 64;
    const d = F && F.footprint ? (F.footprint.d || (F.footprint.r * 2) || 64) : 64;
    const h = F && F.height ? (F.height.tip || 160) : 160;
    const round = !!(F && F.core && F.core.kind === 'round');
    placedTowers.push({
      idx: ts.idx,
      id: 'mp.tower.' + ts.idx + '.' + ts.fam,
      fam: ts.fam,
      look: ts.look,
      key: ts.key,
      tier: ts.tier,
      name: F ? F.name : ts.fam,
      x: ts.x,
      z: ts.z,
      yaw: +ts.yaw.toFixed(4),
      w: +w.toFixed(2),
      d: +d.toFixed(2),
      r: round ? +(w * 0.5).toFixed(2) : null,
      h: +h.toFixed(2),
      round,
      portals: (F && F.portals) ? F.portals.map(a => +a.toFixed(4)) : [],
      kshellFrame: shellRec ? shellRec.frame : null
    });
  });

  // Open 4 audited furnished interior storeys on The Spindle (-105, -95) & The Ledger (110, -95)!
  MP.LIVE = 8;
  const openSpecs = [
    ['spindle', 0, -105, -95, 0],
    ['spindle', 8, -105, -95, 0],
    ['ledger', 6, 110, -95, 0],
    ['ledger', 11, 110, -95, 0],
  ];
  const openStoreysMeta = [];
  openSpecs.forEach(([fam, k, ox, oz, oyaw]) => {
    MP.openStorey(fam, k, ox, oz, oyaw);
    const F = MP.FAMILY[fam];
    const L = F.levels[k];
    const entry = MP.open.find(o => o.key === fam && o.k === k);
    openStoreysMeta.push({
      fam,
      storey: k,
      use: L.use || 'office',
      x: ox,
      z: oz,
      yaw: oyaw,
      y: +L.y.toFixed(2),
      h: +L.h.toFixed(2),
      w: +(F.footprint.w || F.footprint.r * 2).toFixed(2),
      d: +(F.footprint.d || F.footprint.r * 2).toFixed(2),
      round: F.core.kind === 'round',
      rooms: entry && entry.g ? entry.g.userData.rooms : 0,
      pieces: entry && entry.g ? entry.g.userData.pieces : 0
    });
  });

  const mpAlias = { panel: 'white', slab: 'concrete' };
  scene.updateMatrixWorld(true);
  scene.traverse(o => {
    if (!o || !o.isMesh) return;
    const nm = (o.name || '') + ' ' + ((o.parent && o.parent.name) || '');
    if (/\b(sky|giant|mpImp)\b/i.test(nm) || o.name === 'ground') { o.visible = false; return; }
    const m = Array.isArray(o.material) ? o.material[0] : o.material;
    if (m && (m.isShaderMaterial || m.isRawShaderMaterial)) { o.visible = false; return; }
    if (o.material && typeof KMAT !== 'undefined') {
      const ms = Array.isArray(o.material) ? o.material : [o.material];
      ms.forEach(mat => {
        if (!mat || (mat.userData && mat.userData.lib)) return;
        const mnm = mat.name || '';
        const raw = (mat.userData && mat.userData.fam) || (mnm.startsWith('mp.') ? mnm.slice(3) : '');
        const fam = mpAlias[raw] || raw;
        if (!fam) return;
        const pk = KMAT.packed('metropolis', fam);
        if (pk && pk.lib) mat.userData = Object.assign({}, mat.userData, { lib: pk.lib, fam });
      });
    }
    if (!o.isInstancedMesh && o.geometry) {
      if (!o.geometry.boundingBox) o.geometry.computeBoundingBox();
      const bb = o.geometry.boundingBox.clone().applyMatrix4(o.matrixWorld);
      if ((bb.max.x - bb.min.x > 1600 || bb.max.z - bb.min.z > 1600) && (bb.max.y - bb.min.y < 8.0)) {
        o.visible = false;
      }
    }
  });

  const siteMeta = {
    format: 'krator-hero-arcology-site',
    slug: 'metropolis',
    towerCount: placedTowers.length,
    archetypeCount: 16,
    towers: placedTowers,
    openStoreys: openStoreysMeta,
  };

  scene.updateMatrixWorld(true);
  const gltf = await KSPIKE.gltf([-620, -520, 620, 520], { name: 'metropolis', maxTextureSize: 1024 });
  return { gltfs: { 'metropolis.glb': gltf }, siteMeta };
}"""


JOBS = [
    {
        "slug": "star_arcology",
        "page": "kits/star-arcology/dist/star-arcology.html",
        "query": "?noshadow=1",
        "prep_js": PREP_STAR_ARCOLOGY_JS,
        "mat_sources": ["kits/star-arcology/materials.json"],
    },
    {
        "slug": "forbidden_city",
        "page": "kits/forbidden-city/dist/forbidden-city.html",
        "query": "?noshadow=1",
        "prep_js": PREP_FORBIDDEN_CITY_JS,
        "mat_sources": ["kits/forbidden-city/materials.json", "kits/star-arcology/materials.json", "kits/ancients/materials.json"],
    },
    {
        "slug": "arcoforte",
        "page": "kits/arcoforte/dist/arcoforte.html",
        "query": "?noTerrain=1",
        "prep_js": PREP_ARCOFORTE_JS,
        "mat_sources": ["kits/ancients/materials.json"],
    },
    {
        "slug": "cascade",
        "page": "kits/cascade/dist/cascade.html",
        "query": "?noshadow=1",
        "prep_js": PREP_CASCADE_JS,
        "mat_sources": ["kits/cascade/materials.json", "kits/ancients/materials.json"],
    },
    {
        "slug": "metropolis",
        "page": "kits/metropolis/dist/metropolis.html",
        "query": "?nobake=1&noshell=1&noshadow=1",
        "prep_js": PREP_METROPOLIS_JS,
        "mat_sources": ["kits/metropolis/materials.json", "kits/ancients/materials.json"],
    },
]


async def evaluate_big_async(pg, js, arg=None, chunk=4 << 20):
    n = await pg.evaluate(
        "async ([js, arg]) => { const f = (0, eval)(js); const r = await f(arg); window.__kbig = JSON.stringify(r); return window.__kbig.length; }",
        [js, arg],
    )
    parts = []
    for i in range(0, n, chunk):
        parts.append(await pg.evaluate("([i, k]) => window.__kbig.slice(i, i + k)", [i, chunk]))
    await pg.evaluate("() => { window.__kbig = null; }")
    return json.loads("".join(parts))


def _pack_one_fam_worker(args):
    import pack as tpack

    fam, fc, size = args
    return fam, tpack.process(fam, fc, size, pack_format=2, normal_enc="oct8")


def pack_tex_v2_for_glbs(out_dir, glb_paths, mat_source_rels):
    from concurrent.futures import ProcessPoolExecutor

    used_libs = set()
    used_fams = set()
    for gp in glb_paths:
        with open(gp, "rb") as fh:
            raw = fh.read()
        jl = int.from_bytes(raw[12:16], "little")
        gjson = json.loads(raw[20 : 20 + jl].decode("utf-8"))
        for mat in gjson.get("materials", []):
            ex = mat.get("extras", {})
            if isinstance(ex, dict):
                if ex.get("lib"):
                    used_libs.add(str(ex["lib"]))
                if ex.get("fam"):
                    used_fams.add(str(ex["fam"]))

    merged_fams = {}
    build_name = "hero-arcology"
    size = 512
    for idx, rel in enumerate(mat_source_rels):
        p = os.path.join(REPO, rel)
        if not os.path.isfile(p):
            continue
        cfg = json.load(open(p, encoding="utf-8"))
        if idx == 0:
            build_name = cfg.get("build", build_name)
            size = int(cfg.get("size", 512))
        for fam, fc in cfg.get("families", {}).items():
            if fam not in merged_fams:
                merged_fams[fam] = fc

    dst_tex = os.path.join(out_dir, "tex")
    os.makedirs(dst_tex, exist_ok=True)
    kept_fams = {}
    all_files = {}
    todo = [
        (fam, merged_fams[fam], size)
        for fam in sorted(merged_fams.keys())
        if merged_fams[fam].get("lib") in used_libs or fam in used_fams
    ]
    if todo:
        with ProcessPoolExecutor(max_workers=min(4, len(todo))) as pool:
            for fam, (entry, files) in pool.map(_pack_one_fam_worker, todo):
                kept_fams[fam] = entry
                all_files.update(files)

    for fn in list(os.listdir(dst_tex)):
        if fn.endswith(".webp") and fn not in all_files:
            os.remove(os.path.join(dst_tex, fn))
    for fn, data in all_files.items():
        with open(os.path.join(dst_tex, fn), "wb") as wf:
            wf.write(data)

    pj_out = {
        "what": "generated by godot/tools/export_hero_arcologies_godot.py (packFormat 2 oct8 + mipVariance); do not edit",
        "build": build_name,
        "size": size,
        "packVersion": 2,
        "normalEncoding": "oct8",
        "families": kept_fams,
    }
    with open(os.path.join(dst_tex, "pack.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(pj_out, f, indent=1, sort_keys=True)
        f.write("\n")
    return len(kept_fams), len(all_files)


async def export_one(browser, port, init_file, job):
    import harness as H

    t0 = time.time()
    slug = job["slug"]
    out_dir = os.path.join(ARCO_ROOT, slug)
    shutil.rmtree(out_dir, ignore_errors=True)
    os.makedirs(out_dir, exist_ok=True)

    page_abs = os.path.join(REPO, job["page"])
    if not os.path.isfile(page_abs) or os.path.getsize(page_abs) < 1000:
        raise RuntimeError(f"{job['page']} missing or LFS pointer; run git lfs pull --include='{job['page']}'")

    pg, errs, ready = await H.open_page(
        browser, page_abs, port, size="960x600", root=REPO, query=job.get("query", ""), init=[init_file]
    )
    if not ready and slug != "metropolis":
        raise RuntimeError(f"{slug} page not ready: errs={errs[:4]}")
    await pg.wait_for_function("!window._texPending", timeout=180000)
    for f in SPIKE_INJECT:
        await pg.add_script_tag(path=f)
    res = await evaluate_big_async(pg, job["prep_js"], None)
    await pg.evaluate("() => { window.requestAnimationFrame = () => 0; }")
    await pg.close()

    glb_paths = []
    glb_summary = {}
    for fname, g in res["gltfs"].items():
        raw = base64.b64decode(g["b64"])
        gp = os.path.join(out_dir, fname)
        with open(gp, "wb") as wf:
            wf.write(raw)
        glb_paths.append(gp)
        glb_summary[fname] = {"bytes": len(raw), "stats": g["stats"]}

    n_fams, n_files = pack_tex_v2_for_glbs(out_dir, glb_paths, job["mat_sources"])
    site_meta = res["siteMeta"]
    site_meta["glbs"] = glb_summary
    site_meta["tex_pack_version"] = 2
    site_meta["tex_normal_encoding"] = "oct8"
    site_meta["tex_families"] = n_fams
    meta_path = os.path.join(out_dir, f"{slug}_site.json")
    with open(meta_path, "w", encoding="utf-8", newline="\n") as mf:
        json.dump(site_meta, mf, indent=2, allow_nan=False)
        mf.write("\n")

    tot_mb = sum(v["bytes"] for v in glb_summary.values()) / 1e6
    print(
        f"[{slug}] exported {len(glb_paths)} GLB(s) ({tot_mb:.2f} MB), "
        f"packFormat 2 oct8 tex ({n_fams} families, {n_files} maps) in {time.time() - t0:.1f}s ({len(errs)} errs)"
    )
    for fn, info in glb_summary.items():
        print(f"    {fn}: {info['bytes'] / 1e6:.2f} MB  stats={info['stats']}")


async def amain(selected):
    import harness as H
    from playwright.async_api import async_playwright

    os.makedirs(ARCO_ROOT, exist_ok=True)
    init_file = os.path.join(ARCO_ROOT, f"_hero_norender_{os.getpid()}.js")
    with open(init_file, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(NO_RENDER_INIT_JS)

    jobs = [j for j in JOBS if not selected or j["slug"] in selected]
    gl_args = ["--use-gl=swiftshader", "--enable-webgl", "--ignore-gpu-blocklist"]
    try:
        async with async_playwright() as p:
            browser = await H.launch_chromium(p, args=gl_args)
            with H.serve(REPO) as port:
                for job in jobs:
                    await export_one(browser, port, init_file, job)
            await browser.close()
    finally:
        if os.path.exists(init_file):
            os.remove(init_file)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("slugs", nargs="*", help="optional subset of slugs to export")
    args = ap.parse_args()
    asyncio.run(amain(set(args.slugs)))


if __name__ == "__main__":
    main()
