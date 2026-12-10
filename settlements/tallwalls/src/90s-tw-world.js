/* ================================================================= TALLWALLS 3D WORLD ASSEMBLY
   [draw] Builds Tallwalls' multi-tier Greenstep terrain (with Vrinemeton Skylight & Ramp cutouts + KGROUND 4-layer
   hex-tiled triplanar basalt/puna/gravel/cobble shader), the twin 494 m Great Veil waterfalls + slot rilles + Veil Basin
   plunge pool via core/water, the KCAVERN 3D Undergate Lava Tube + KCAVELIGHT sunbeam skylight shaft, concentric
   murus gallicus & trilithon rings, Cataract Switchback & Compound Stair, hero landmarks (with default-ON SVIX interiors,
   including the Captured Dalab Biogel Vat & Genepriest Hormone Sanctuaries), instanced wards, KCONS sites, and KratorFauna. */

/* 1. Camera far plane, dynamic near plane, and Greenstep 1,980 m mist-and-sun atmosphere */
camera.far = 38000;
camera.updateProjectionMatrix();
SKY.dens = 1.08;
SKY.hour = qs.get('hour') ? +qs.get('hour') : 10.2;
scene.fog.density = 0.00016;
skyApply();

FRAME_HOOKS.push(function twNearPlane() {
  const gx = camera.position.x, gz = camera.position.z;
  const gy = tallwallsH(gx, gz);
  const under = camera.position.y < gy - 4.0;
  const alt = under ? Math.max(1.5, camera.position.y - TW_CAVERN.FLOOR_Y) : Math.max(2.0, camera.position.y - gy);
  const nr = clamp(alt * 0.032, 0.15, 20.0);
  if (Math.abs(nr - camera.near) > camera.near * 0.15) {
    camera.near = nr;
    camera.updateProjectionMatrix();
  }
});

if (typeof groundM !== 'undefined' && groundM) {
  scene.remove(groundM);
}

/* 2. Multi-tier textured Greenstep terrain with Skylight & Undergate Ramp cutouts + KDRAWN registration */
const TW_GROUND = (function () {
  const city = TW_CITY.get();

  const cobbleSpace = KSPACE.create({ cell: 32 });
  for (let wi = 0; wi < city.ways.length; wi++) {
    const w = city.ways[wi];
    const rad = (w.w == null ? 8 : w.w) * 0.65 + 3.0;
    for (let pi = 1; pi < w.pts.length; pi++) {
      const a = w.pts[pi - 1], b = w.pts[pi];
      const segL = Math.hypot(b[0] - a[0], b[1] - a[1]);
      const st = Math.max(1, Math.ceil(segL / 12));
      for (let s = 0; s <= st; s++) {
        const t = s / st;
        cobbleSpace.insert(
          { x: a[0] + (b[0] - a[0]) * t, z: a[1] + (b[1] - a[1]) * t, r: rad, hwy: w.cls === 'highway' },
          a[0] + (b[0] - a[0]) * t,
          a[1] + (b[1] - a[1]) * t,
          rad
        );
      }
    }
  }

  const mat = new THREE.MeshStandardMaterial({
    color: 0xffffff,
    roughness: 0.90,
    metalness: 0.02,
    vertexColors: true
  });

  const Lg = KMAT.mode === 'lib' ? KMAT.packed(KIT.pack, 'earth') : null;
  if (Lg) {
    const Tg = KMAT.textures(Lg, { aniso: TEXANISO });
    mat.map = Tg.map;
    mat.normalMap = Tg.normalMap;
    mat.roughnessMap = Tg.roughnessMap;
    if (mat.normalMap) {
      const ns = Lg.normalScale == null ? 0.85 : Lg.normalScale;
      mat.normalScale.set(ns, ns);
    }
    mat.userData.lib = Lg;
  }

  /* Columnar flood-basalt fluting on the 494 m Great Veil cliff + 4-layer KGROUND (<= 15 samplers on ANGLE/Arc) */
  if (typeof KHOOK !== 'undefined') {
    KHOOK.add(mat, 'tw-basalt-cliff', function (sh) {
      KHOOK.v(
        sh,
        '#include <common>',
        '#include <common>\nattribute vec4 aTwGL;\nvarying vec4 vTwGL;\nvarying vec3 vTwWP;\nvarying float vTwRock;',
        'tw-basalt-cliff'
      );
      KHOOK.v(
        sh,
        '#include <project_vertex>',
        'vTwGL = aTwGL;\nvTwWP = (modelMatrix * vec4(transformed, 1.0)).xyz;\nvTwRock = clamp(1.0 - abs(normalize(mat3(modelMatrix) * objectNormal).y), 0.0, 1.0);\n#include <project_vertex>',
        'tw-basalt-cliff'
      );
      const colFrag = [
        '/*KGROUND*/',
        '{',
        '  float rkW = smoothstep(0.32, 0.72, vTwRock);',
        '  float hexFlute = 0.84 + 0.16 * sin(vTwWP.x * 1.65 + sin(vTwWP.z * 0.9) * 1.1) * cos(vTwWP.z * 1.45);',
        '  float flowTier = smoothstep(0.86, 0.96, fract(vTwWP.y / 62.0));',
        '  vec3 colBas = diffuseColor.rgb * vec3(0.30, 0.33, 0.37) * hexFlute;',
        '  vec3 mossShelf = diffuseColor.rgb * vec3(0.42, 0.56, 0.34);',
        '  diffuseColor.rgb = mix(diffuseColor.rgb, mix(colBas, mossShelf, flowTier * 0.55), rkW * 0.82);',
        '}'
      ].join('\n');
      KHOOK.f(
        sh,
        '#include <common>',
        '#include <common>\nvarying vec4 vTwGL;\nvarying vec3 vTwWP;\nvarying float vTwRock;',
        'tw-basalt-cliff'
      );
      KHOOK.f(
        sh,
        'void main() {',
        '#undef r0\n#undef v0\n#undef m0\n#undef r1\n#undef v1\n#undef m1\n#undef r4\n#undef v4\n#undef m4\n#undef r5\n#undef v5\n#undef m5\n#undef r6\n#undef v6\n#undef m6\nvoid main() {',
        'tw-basalt-cliff'
      );
      KHOOK.f(
        sh,
        '#include <map_fragment>',
        '#include <map_fragment>\n' + colFrag,
        'tw-basalt-cliff'
      );
    }, { key: 'tw-basalt-cliff-v1' });

    if (typeof KGROUND !== 'undefined' && KMAT.mode === 'lib') {
      const lyStep = KGROUND.layer('shigh', 'ground.puna', { w: 'vTwGL.x', amt: 0.60, gain: 1.18, tint: 'diffuse', name: 'greenstep turf' });
      const lyGrav = KGROUND.layer('shigh', 'ground.gravel', { w: 'vTwGL.y', amt: 0.70, gain: 1.16, tint: 'diffuse', name: 'rille gravel' });
      const lyRock = KGROUND.layer('shigh', 'rock.basalt', { w: 'vTwGL.z', amt: 0.72, gain: 1.20, tint: 'diffuse', name: 'flood basalt' });
      const lyCob  = KGROUND.layer('vrivolci', 'cobble', { w: 'vTwGL.w', amt: 0.76, gain: 1.12, tint: 'diffuse', name: 'kipuka cobble' });
      KGROUND.hook(mat, {
        key: 'tallwalls',
        layers: [lyStep, lyGrav, lyRock, lyCob],
        tri: true,
        relief: { bump: 0.048, cavity: 0.50 }
      });
    }
  }

  const cMeadow = SRGB2LIN(new THREE.Color(0x556c3b));
  const cMoss   = SRGB2LIN(new THREE.Color(0x415b31));
  const cPaddy  = SRGB2LIN(new THREE.Color(0x687e44));
  const cGravel = SRGB2LIN(new THREE.Color(0x6d6c68));
  const cBasalt = SRGB2LIN(new THREE.Color(0x2e3138));
  const cUrban  = SRGB2LIN(new THREE.Color(0x7c776e));
  const cTmp = new THREE.Color();

  const scaleUV = Lg && Lg.scale ? Lg.scale[0] : 3.2;

  function inCutout(wx, wz) {
    if (Math.hypot(wx - TW.SKYLIGHT.x, wz - TW.SKYLIGHT.z) < TW.SKYLIGHT.r + 0.42) return true;
    if (Math.hypot(wx - 92.0, wz - 194.0) < 8.0) return true;
    return false;
  }

  function buildTerrainPatch(name, cx, cz, size, segs, holeBox, sinkM, cutOpenings) {
    const g = new THREE.PlaneGeometry(size, size, segs, segs);
    g.rotateX(-PI / 2);
    const P = g.attributes.position;
    const U = g.attributes.uv;
    const col = new Float32Array(P.count * 3);
    const gl = new Float32Array(P.count * 4);

    for (let i = 0; i < P.count; i++) {
      let wx = P.getX(i) + cx;
      let wz = P.getZ(i) + cz;
      if (cutOpenings) {
        const dxS = wx - TW.SKYLIGHT.x, dzS = wz - TW.SKYLIGHT.z;
        const dS = Math.hypot(dxS, dzS);
        if (dS > TW.SKYLIGHT.r - 4.2 && dS < TW.SKYLIGHT.r + 3.8 && dS > 1e-4) {
          const snapR = TW.SKYLIGHT.r + 0.55;
          wx = TW.SKYLIGHT.x + (dxS / dS) * snapR;
          wz = TW.SKYLIGHT.z + (dzS / dS) * snapR;
        }
        const dxR = wx - 92.0, dzR = wz - 194.0;
        const dR = Math.hypot(dxR, dzR);
        if (dR > 5.0 && dR < 11.2 && dR > 1e-4) {
          wx = 92.0 + (dxR / dR) * 8.2;
          wz = 194.0 + (dzR / dR) * 8.2;
        }
      }
      let wy = tallwallsH(wx, wz);
      if (holeBox && wx > holeBox[0] && wx < holeBox[2] && wz > holeBox[1] && wz < holeBox[3]) {
        wy -= sinkM;
      }
      P.setXYZ(i, wx, wy, wz);
      U.setXY(i, wx / scaleUV, wz / scaleUV);

      const sl = tallwallsSlope(wx, wz, size > 6000 ? 16 : 4);
      const tier = TW.tierAt(wx, wz);
      const wt = tallwallsWater(wx, wz);
      const n1 = KRAND.fbm(wx * 0.0045 + 1.9, wz * 0.0045 - 3.7, 0, 2, 9611);
      const n2 = KRAND.fbm(wx * 0.014 - 2.1, wz * 0.014 + 4.3, 0, 2, 9612);

      const rk = clamp(TW.smooth(0.36, 0.82, sl), 0, 1);
      let urb = (tier === 'vrinemeton' || tier === 'kipuka' || tier === 'brink') && rk < 0.35 ? 0.42 : 0;
      if (size <= 4000) {
        const hits = cobbleSpace.query(wx, wz, 18);
        for (let hi = 0; hi < hits.length; hi++) {
          if (Math.hypot(wx - hits[hi].x, wz - hits[hi].z) < hits[hi].r) {
            urb = Math.max(urb, hits[hi].hwy ? 0.55 : 0.92);
          }
        }
      }
      const gr = clamp((wt.wet ? 0.95 : 0) + (tier === 'switchback' ? 0.65 : 0), 0, 1) * (1 - rk * 0.7);
      const bn = clamp((1 - rk) * (1 - gr * 0.8) * (1 - urb * 0.85), 0, 1);

      cTmp.copy(cMeadow).lerp(cMoss, TW.smooth(0.35, 0.72, n1) * 0.75);
      if (tier === 'veilbasin') cTmp.lerp(cPaddy, TW.smooth(0.30, 0.75, n2) * 0.65);
      cTmp.lerp(cGravel, gr * 0.80);
      if (urb > 0.05) cTmp.lerp(cUrban, urb * 0.76);
      cTmp.lerp(cBasalt, rk * 0.90);

      col[i * 3] = cTmp.r;
      col[i * 3 + 1] = cTmp.g;
      col[i * 3 + 2] = cTmp.b;

      gl[i * 4] = bn;
      gl[i * 4 + 1] = gr;
      gl[i * 4 + 2] = rk;
      gl[i * 4 + 3] = urb * (1 - rk);
    }

    if ((cutOpenings || holeBox) && g.index) {
      const oldIdx = g.index.array;
      const newIdx = [];
      for (let t = 0; t < oldIdx.length; t += 3) {
        const i0 = oldIdx[t], i1 = oldIdx[t + 1], i2 = oldIdx[t + 2];
        const mx = (P.getX(i0) + P.getX(i1) + P.getX(i2)) / 3;
        const mz = (P.getZ(i0) + P.getZ(i1) + P.getZ(i2)) / 3;
        if (cutOpenings && inCutout(mx, mz)) continue;
        if (holeBox && mx > holeBox[0] + 40 && mx < holeBox[2] - 40 && mz > holeBox[1] + 40 && mz < holeBox[3] - 40) continue;
        newIdx.push(i0, i1, i2);
      }
      g.setIndex(P.count > 65535 ? new THREE.Uint32BufferAttribute(newIdx, 1) : new THREE.Uint16BufferAttribute(newIdx, 1));
    }

    g.setAttribute('color', new THREE.BufferAttribute(col, 3));
    g.setAttribute('aTwGL', new THREE.BufferAttribute(gl, 4));
    g.computeVertexNormals();
    g.computeBoundingSphere();

    const m = new THREE.Mesh(g, mat);
    m.name = name;
    m.receiveShadow = size <= 4000;
    m.userData.isGround = true;
    scene.add(m);
    return m;
  }

  /* High-res Kipuka + Great Veil + Switchback + Veil Basin core patch (1800x1800 m at 288x288 = 6.25 m grid!) */
  const coreCx = 120, coreCz = -260, coreSize = 1800, coreSegs = 288;
  const terrCore = buildTerrainPatch('terrain:core', coreCx, coreCz, coreSize, coreSegs, null, 0, true);
  const coreMargin = 55;
  const coreHole = [coreCx - coreSize * 0.5 + coreMargin, coreCz - coreSize * 0.5 + coreMargin, coreCx + coreSize * 0.5 - coreMargin, coreCz + coreSize * 0.5 - coreMargin];

  /* Inner Terrace II + Terrace III patch (4200x4200 m) */
  const inCx = 0, inCz = -220, inSize = 4200, inSegs = 220;
  const terrIn = buildTerrainPatch('terrain:inner', inCx, inCz, inSize, inSegs, coreHole, 24, false);
  const inMargin = 95;
  const inHole = [inCx - inSize * 0.5 + inMargin, inCz - inSize * 0.5 + inMargin, inCx + inSize * 0.5 - inMargin, inCz + inSize * 0.5 - inMargin];

  /* Mid Greenstep Staircase patch (12000x12000 m) */
  const midSize = 12000;
  const terrMid = buildTerrainPatch('terrain:mid', 0, -100, midSize, 128, inHole, 28, false);
  const midHole = [-midSize * 0.5 + 260, -100 - midSize * 0.5 + 260, midSize * 0.5 - 260, -100 + midSize * 0.5 - 260];

  /* Far volcanic terrace horizon (28000x28000 m) */
  const terrFar = buildTerrainPatch('terrain:far', 0, 0, 28000, 80, midHole, 55, false);

  function makeGridSampler(cx, cz, size, segs) {
    const x0 = cx - size * 0.5, z0 = cz - size * 0.5;
    const dx = size / segs, dz = size / segs;
    const hArr = new Float32Array((segs + 1) * (segs + 1));
    for (let j = 0; j <= segs; j++) {
      for (let i = 0; i <= segs; i++) {
        hArr[j * (segs + 1) + i] = tallwallsH(x0 + i * dx, z0 + j * dz);
      }
    }
    function triH(x, z) {
      const u = (x - x0) / dx, v = (z - z0) / dz;
      if (u < 0 || v < 0 || u > segs || v > segs) return null;
      const i = Math.min(segs - 1, Math.floor(u));
      const j = Math.min(segs - 1, Math.floor(v));
      const fx = u - i, fz = v - j;
      const stride = segs + 1;
      const h00 = hArr[j * stride + i], h10 = hArr[j * stride + i + 1];
      const h01 = hArr[(j + 1) * stride + i], h11 = hArr[(j + 1) * stride + i + 1];
      if (fx + fz <= 1) return h00 + fx * (h10 - h00) + fz * (h01 - h00);
      return h11 + (1 - fx) * (h01 - h11) + (1 - fz) * (h10 - h11);
    }
    return { x0: x0, z0: z0, dx: dx, dz: dz, nx: segs, nz: segs, h: hArr, triH: triH };
  }

  const coreGrid = makeGridSampler(coreCx, coreCz, coreSize, coreSegs);
  const innerGrid = makeGridSampler(inCx, inCz, inSize, inSegs);

  function meshH(x, z) {
    if (x > coreHole[0] && x < coreHole[2] && z > coreHole[1] && z < coreHole[3]) {
      const ch = coreGrid.triH(x, z);
      if (ch != null) return ch;
    }
    const ih = innerGrid.triH(x, z);
    return ih != null ? ih : tallwallsH(x, z);
  }

  if (typeof KDRAWN !== 'undefined') {
    KDRAWN.clear();
    KDRAWN.add(KDRAWN.fromObject(terrCore, { cell: 24 }));
    const innerSrc = KDRAWN.grid(innerGrid);
    KDRAWN.add({
      kind: 'grid',
      box: innerSrc.box,
      h: function (x, z) {
        if (x > coreHole[0] && x < coreHole[2] && z > coreHole[1] && z < coreHole[3]) return null;
        return innerSrc.h(x, z);
      }
    });
    KDRAWN.add({
      kind: 'cavern-floor',
      box: [-36, -64, 36, 8],
      h: function (x, z) {
        if (Math.hypot(x - TW.SKYLIGHT.x, z - TW.SKYLIGHT.z) < TW.SKYLIGHT.r + 0.4) return TW.SKYLIGHT.floorY;
        return null;
      }
    });
  }

  return { mat: mat, core: terrCore, inner: terrIn, mid: terrMid, far: terrFar, meshH: meshH };
})();

/* 3. Rivers, Twin 494 m Great Veil Curtain Waterfalls (`WATER.drawFall`) & Veil Basin Plunge Pool (`WATER.drawStill`) */
const TW_WATER = (function () {
  if (typeof WATER === 'undefined' || !WATER.flow || !WATER.drawFlow) return { flows: [], falls: [], still: null };
  WATER.surfaces.length = 0;
  if (WATER.drawn) WATER.drawn.length = 0;

  const flows = [];
  for (let i = 0; i < TW.RIVERS.length; i++) {
    const R = TW.RIVERS[i];
    const lift = R.leat ? 0.25 : 0.40;
    const pts = R.pts.map(p => [p[0], p[1], p[2] + lift]);
    const widths = R.pts.map(p => p[3]);
    const S = WATER.flow({
      name: R.name,
      pts: pts,
      width: widths,
      speed: R.leat ? 2.1 : 3.2,
      densify: 16,
      rapids: [0.008, 0.040]
    });
    flows.push(WATER.drawFlow(S, {
      THREE: THREE,
      scene: scene,
      shallow: R.leat ? 0x568278 : 0x4d7d74,
      deep: 0x163840,
      step: 10,
      across: R.leat ? 5 : 8,
      margin: R.leat ? 0.6 : 1.8,
      renderOrder: 1
    }));
  }

  /* Twin 494 m Great Veil Curtain Waterfalls */
  const falls = [];
  if (WATER.fall && WATER.drawFall) {
    for (let fi = 0; fi < TW.FALLS.length; fi++) {
      const F = TW.FALLS[fi];
      const hw = F.lipW * 0.5;
      const nx = -F.dir[1], nz = F.dir[0];
      const fSurf = WATER.fall({
        name: F.name,
        lip: [[F.lipX - nx * hw, F.lipZ - nz * hw, F.lipY], [F.lipX + nx * hw, F.lipZ + nz * hw, F.lipY]],
        dir: F.dir,
        speed: F.speed,
        drop: F.drop
      });
      falls.push(WATER.drawFall(fSurf, {
        THREE: THREE,
        scene: scene,
        rows: 64,
        cols: 12,
        margin: 2.0,
        plungeY: 6.08,
        spray: 'drop',
        renderOrder: 2
      }));
    }
  }

  /* Veil Basin Plunge Pool at y = +6.0 m */
  let still = null;
  if (WATER.still && WATER.drawStill) {
    const poolPoly = [];
    for (let k = 0; k < 32; k++) {
      const a = (k / 32) * TAU;
      poolPoly.push([Math.cos(a) * 232.0, -544.0 + Math.sin(a) * 90.0]);
    }
    const pool = WATER.still({
      name: 'Great Veil Plunge Basin',
      level: 6.0,
      poly: poolPoly
    });
    still = WATER.drawStill(pool, {
      THREE: THREE,
      scene: scene,
      color: 0x173d42,
      roughness: 0.08,
      metalness: 0.16,
      renderOrder: 1
    });
  }

  return { flows: flows, falls: falls, still: still };
})();

/* 4. Undergate Lava Tube 3D Mesh (`KCAVERN.meshAll()`) & Subterranean Daylight/Forge Host (`KCAVELIGHT.host`) */
const TW_UNDER = (function () {
  const cav = TW_CAVERN.get();
  if (!cav || !cav.sdc || !MAT.basalt) return { mesh: null, tris: 0, lightHost: null };

  const chunks = cav.sdc.meshAll();
  const pos = [], nrm = [], uv = [], col = [], idx = [];
  const tl = TILE.basalt == null ? 1.8 : TILE.basalt;
  const cRock = SRGB2LIN(new THREE.Color(0x3a3d45));
  const cMoss = SRGB2LIN(new THREE.Color(0x4b6438));
  const cWarm = SRGB2LIN(new THREE.Color(0x685242));
  const cTmp = new THREE.Color();

  let vBase = 0;
  for (let ci = 0; ci < chunks.length; ci++) {
    const ch = chunks[ci];
    if (!ch || !ch.idx || !ch.idx.length) continue;
    const P = ch.pos, N = ch.nrm, O = ch.occ, I = ch.idx;
    const nv = P.length / 3;
    for (let i = 0; i < nv; i++) {
      const x = P[i * 3], y = P[i * 3 + 1], z = P[i * 3 + 2];
      const nx = N[i * 3], ny = N[i * 3 + 1], nz = N[i * 3 + 2];
      pos.push(x, y, z);
      nrm.push(nx, ny, nz);
      const ax = Math.abs(nx), ay = Math.abs(ny), az = Math.abs(nz);
      if (ay >= ax && ay >= az) uv.push(x / tl, z / tl);
      else if (ax > az) uv.push(z / tl, y / tl);
      else uv.push(x / tl, y / tl);

      const dSky = Math.hypot(x - TW.SKYLIGHT.x, z - TW.SKYLIGHT.z);
      const mossW = TW.smooth(38.0, 14.0, dSky) * clamp(ny * 0.7 + 0.3, 0, 1);
      const forgeW = TW.smooth(-40.0, -220.0, z) * 0.35;
      const occ = 0.38 + 0.62 * (O ? O[i] : 0.7);
      cTmp.copy(cRock).lerp(cMoss, mossW * 0.65).lerp(cWarm, forgeW);
      col.push(cTmp.r * occ, cTmp.g * occ, cTmp.b * occ);
    }
    for (let k = 0; k < I.length; k += 3) {
      const a0 = I[k] * 3, a1 = I[k + 1] * 3, a2 = I[k + 2] * 3;
      const mx = (P[a0] + P[a1] + P[a2]) / 3;
      const my = (P[a0 + 1] + P[a1 + 1] + P[a2 + 1]) / 3;
      const mz = (P[a0 + 2] + P[a1 + 2] + P[a2 + 2]) / 3;
      if (my > tallwallsH(mx, mz) - 2.4) continue;
      idx.push(vBase + I[k], vBase + I[k + 1], vBase + I[k + 2]);
    }
    vBase += nv;
  }

  let caveMesh = null;
  if (idx.length > 0) {
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    geo.setAttribute('normal', new THREE.Float32BufferAttribute(nrm, 3));
    geo.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
    geo.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
    geo.setIndex(new THREE.Uint32BufferAttribute(idx, 1));
    geo.computeBoundingSphere();
    caveMesh = new THREE.Mesh(geo, MAT.basalt);
    caveMesh.name = 'cavern:undergate';
    caveMesh.userData = { mk: 'basalt', isCavern: true };
    caveMesh.receiveShadow = true;
    caveMesh.castShadow = true;
    scene.add(caveMesh);
  }

  let lightHost = null;
  if (typeof KCAVELIGHT !== 'undefined' && KCAVELIGHT.host) {
    lightHost = KCAVELIGHT.host({
      THREE: THREE,
      scene: scene,
      renderer: renderer,
      camera: camera,
      sun: typeof sun !== 'undefined' ? sun : null,
      hemi: typeof hemi !== 'undefined' ? hemi : null,
      ground: tallwallsH,
      inVoid: (x, y, z) => cav.sdc.voidSD(x, y, z) < 0,
      sunDir: () => [LIGHTDIR.x, LIGHTDIR.y, LIGHTDIR.z],
      day: () => NIGHT && NIGHT.on ? 0 : 1,
      night: () => !!(NIGHT && NIGHT.on),
      pool: 14,
      spots: 4,
      world: 6501268
    });
    FRAME_HOOKS.push((dt, now) => lightHost.update(now / 1000));
  }

  return { mesh: caveMesh, tris: Math.round(idx.length / 3), lightHost: lightHost };
})();

/* 5. Prototype builder for instanced ward buildings, plinths, and KCONS construction sites */
const TW_PROTOS = {};
function twBucketToGeo(b) {
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(b.p, 3));
  g.setAttribute('normal', new THREE.Float32BufferAttribute(b.n, 3));
  g.setAttribute('uv', new THREE.Float32BufferAttribute(b.u, 2));
  g.setAttribute('color', new THREE.Float32BufferAttribute(b.c, 3));
  if (b.f) g.setAttribute('aFlut', new THREE.Float32BufferAttribute(b.f, 3));
  if (b.k) {
    for (let ki = 3; ki < b.k.length; ki += 4) b.k[ki] = 0;
    g.setAttribute('aCut', new THREE.Float32BufferAttribute(b.k, 4));
  }
  if (b.w) g.setAttribute('aFlk', new THREE.Float32BufferAttribute(b.w, 1));
  g.setIndex(b.p.length / 3 > 65535 ? new THREE.Uint32BufferAttribute(b.i, 1) : new THREE.Uint16BufferAttribute(b.i, 1));
  g.computeBoundingSphere();
  return g;
}

function twMakeUnitBoxGeo(mk, hex) {
  const uB = {}, keepT = GTARGET, keepTris = GSTAT.tris;
  GTARGET = uB;
  resetCM();
  try {
    svNoWalk(() => box(mk, 0, 0, 0, 1, 1, 1, hex));
  } finally {
    GTARGET = keepT;
    GSTAT.tris = keepTris;
    resetCM();
  }
  return uB[mk] ? twBucketToGeo(uB[mk]) : null;
}

function twGetProto(key, v) {
  const vk = key + '#' + (v | 0);
  if (TW_PROTOS[vk]) return TW_PROTOS[vk];
  if (!DEFS[key]) return null;
  const pB = {}, keepT = GTARGET, keepDry = PLACE_DRY, keepTris = GSTAT.tris;
  GTARGET = pB;
  PLACE_DRY = 1;
  resetCM();
  let rec = null;
  try {
    svNoWalk(() => {
      rec = place(key, 0, 0, 0, { v: v | 0, y: 0 });
    });
  } finally {
    PLACE_DRY = keepDry;
    GTARGET = keepT;
    GSTAT.tris = keepTris;
    resetCM();
  }
  const parts = [];
  let tris = 0;
  for (const mk in pB) {
    const b = pB[mk];
    if (!b.i.length || !MAT[mk]) continue;
    const geo = twBucketToGeo(b);
    const nt = b.i.length / 3;
    tris += nt;
    parts.push({ mk: mk, geo: geo, mat: MAT[mk], tris: nt });
  }
  const proto = { key: key, v: v | 0, parts: parts, tris: tris, rec: rec };
  TW_PROTOS[vk] = proto;
  return proto;
}

/* 6. Populate SITES with all Surface + Undergate Hero Landmarks before 92-world.js runs buildWorld() */
const TW_ALL_LOTS = TW_CITY.get().lots.concat(TW_CAVERN.get().lots);
const TW_HERO_LOTS = TW_ALL_LOTS.filter(b => b.hero && !b.vacant && DEFS[b.key]);
SITES.length = 0;
for (let i = 0; i < TW_HERO_LOTS.length; i++) {
  const b = TW_HERO_LOTS[i];
  SITES.push({
    key: b.key,
    x: b.x,
    z: b.z,
    ry: b.ry,
    o: {
      v: b.v | 0,
      y: b.y,
      drop: b.drop == null ? 0 : b.drop,
      span: b.span == null ? undefined : b.span,
      deckY: b.deckY == null ? undefined : b.deckY,
      bw: b.bw == null ? undefined : b.bw,
      name: b.why || undefined
    },
    _lot: b
  });
}

/* 7. Wrap buildWorld() to assemble murus rings, switchback, compound stair, Undergate floor, instanced wards, KCONS & Fauna */
const twPrevBuildWorld = buildWorld;
buildWorld = function () {
  const w = twPrevBuildWorld();
  if (!w || PLACE_DRY) return w;

  const city = TW_CITY.get();
  const cav = TW_CAVERN.get();
  const mH = TW_GROUND.meshH;

  /* 7a. Draped infrastructure: Concentric Murus Gallicus & Trilithon Rings, Skylight Rim, Switchback, Compound Stair & Undergate Floor */
  const infB = {}, prevT = GTARGET;
  GTARGET = infB;
  resetCM();

  /* Walkable & paved basalt floor + subterranean water flumes inside the Undergate Lava Tube */
  {
    const fy = cav.floorY;
    box('paving', 0, fy - 0.35, -28, 72, 0.35, 72, P('paving'));
    KWALK.floor({ rect: [-36, 36, -64, 8], y: fy, name: 'undergate-skylight-vault', tag: 'cavern' });
    const waysU = cav.plan.ways;
    for (let wi = 0; wi < waysU.length; wi++) {
      const wy = waysU[wi];
      for (let pi = 1; pi < wy.pts.length; pi++) {
        const a = wy.pts[pi - 1], b = wy.pts[pi];
        const dx = b[0] - a[0], dy = b[1] - a[1], dz = b[2] - a[2];
        const run = Math.hypot(dx, dz);
        if (run < 1) continue;
        const yaw = Math.atan2(dx, dz);
        const pitch = -Math.atan2(dy, run);
        const sl = Math.hypot(run, dy) + 1.5;
        WX((a[0] + b[0]) * 0.5, (a[1] + b[1]) * 0.5, (a[2] + b[2]) * 0.5, yaw, pitch, 0, () => {
          box('cobble', 0, -0.32, 0, wy.w * 0.86, 0.32, sl, P('cobble'));
        });
        KWALK.strip({ a: [a[0], a[2], a[1]], b: [b[0], b[2], b[1]], w: wy.w * 0.8, name: wy.id, tag: 'cavern' });
      }
    }
    /* Plunging subterranean rille water-columns feeding the 4 Undergate 12.4 m waterfall wheels! */
    const forgeLots = cav.lots.filter(b => b.key === 'vr_cavern_wheel_forge');
    for (let fi = 0; fi < forgeLots.length; fi++) {
      const fl = forgeLots[fi];
      const wx = fl.x + Math.cos(fl.ry) * 7.2, wz = fl.z - Math.sin(fl.ry) * 7.2;
      svNoWalk(() => {
        cyl('water', wx, fy + 0.5, wz, 0.85, 22.0, 0x6ea6b0, 10, 0.65, false);
        box('basalt', wx, fy - 0.4, wz, 4.6, 1.1, 14.2, P('basaltDark'), fl.ry);
      });
    }
  }

  svNoWalk(() => {
    /* Smooth 36-sided Vrinemeton Skylight Well basalt shaft liner, circular promenade ring & cedar-capped parapet */
    const rimY = TW.SKYLIGHT.topY + 0.12;
    sector('basalt', TW.SKYLIGHT.x, TW.SKYLIGHT.z, TW.SKYLIGHT.r - 0.12, TW.SKYLIGHT.r + 1.05, 0, TAU, 466.0, rimY + 0.06, P('basaltDark'), 36);
    sector('paving', TW.SKYLIGHT.x, TW.SKYLIGHT.z, TW.SKYLIGHT.r, TW.SKYLIGHT.r + 6.4, 0, TAU, rimY - 1.15, rimY + 0.14, P('paving'), 36);
    sector('basalt', TW.SKYLIGHT.x, TW.SKYLIGHT.z, TW.SKYLIGHT.r + 0.06, TW.SKYLIGHT.r + 1.16, 0, TAU, rimY + 0.14, rimY + 1.26, P('basaltDark'), 36);
    sector('cedar', TW.SKYLIGHT.x, TW.SKYLIGHT.z, TW.SKYLIGHT.r, TW.SKYLIGHT.r + 1.24, 0, TAU, rimY + 1.26, rimY + 1.48, P('cedarDark'), 36);
    for (let k = 0; k < 8; k++) {
      const am = (k / 8) * TAU;
      const br = TW.SKYLIGHT.r + 1.20;
      W(TW.SKYLIGHT.x + Math.cos(am) * br, rimY + 0.72, TW.SKYLIGHT.z + Math.sin(am) * br, PI * 0.5 - am, () => {
        vrSpiralBoss(0, 0, 0, 0, 0.24, { mk: 'bronze' });
      });
    }

    /* Concentric Hexagonal-Basalt Murus Gallicus & Megalithic Trilithon Rampart Rings I, II, III */
    for (let ri = 0; ri < TW.RINGS.length; ri++) {
      const Rg = TW.RINGS[ri];
      const nSeg = Math.round((TAU * Rg.r) / 14.0);
      for (let s = 0; s < nSeg; s++) {
        const ang = (s / nSeg) * TAU;
        const rx = TW.KIPUKA_CX + Math.sin(ang) * Rg.r;
        const rz = TW.KIPUKA_CZ - Math.cos(ang) * Rg.r;
        /* Leave clean openings at gatehouses, rilles, and Undergate ramp */
        if (Math.abs(rx) < 16.5 && (rz < -35 || rz > 125)) continue;
        if (Math.hypot(rx - 92, rz - 194) < 16) continue;
        let hitGate = false;
        for (let gi = 0; gi < Rg.gates.length; gi++) {
          const da = Math.atan2(Math.sin(ang - Rg.gates[gi]), Math.cos(ang - Rg.gates[gi]));
          if (Math.abs(da) * Rg.r < 15.5) hitGate = true;
        }
        if (hitGate) continue;
        const chord = (TAU * Rg.r) / nSeg + 0.45;
        const gy = mH(rx, rz);
        const yaw = -ang;
        W(rx, gy - 2.4, rz, yaw, () => {
          if (ri === 2) {
            /* Inner Vrinemeton Megalithic Trilithon Ring */
            box('rubble', 0, 0, 0, chord, 3.0, 3.2, P('rubble'));
            for (const ox of [-chord * 0.28, chord * 0.28]) {
              box('basalt', ox, 3.0, 0, 1.55, 5.2, 1.65, P('basaltDark'));
            }
            box('tuff', 0, 8.2, 0, chord + 0.2, 1.15, 2.15, P('tuff'));
            if (s % 3 === 0) vrSpiralBoss(0, 8.75, 1.12, 0, 0.34, { mk: 'gold' });
          } else {
            /* Outer & Middle Hexagonal-Basalt + Cedar-Laced Murus Gallicus Ramparts */
            box('rubble', 0, 0, 0, chord, 3.2, 4.6, P('rubble'));
            box('basalt', 0, 3.2, 0, chord, Rg.h - 1.6, 4.1, P('basalt'));
            box('cedar', 0, 3.2 + (Rg.h - 1.6) * 0.45, 0, chord + 0.05, 0.28, 4.25, P('cedarDark'));
            box('cedar', 0, 3.2 + (Rg.h - 1.6) * 0.85, 0, chord + 0.05, 0.28, 4.25, P('cedarDark'));
            box('paving', 0, 1.6 + Rg.h, 0, chord, 0.22, 4.1, P('paving'));
            if (s % 2 === 0) {
              box('cedar', 0, 1.82 + Rg.h, -1.85, chord * 0.65, 1.45, 0.32, P('cedarDark'));
            }
          }
        });
      }
    }

    /* Great Veil Compound Giant/Human Dual-Tread Stair-Chute */
    const cs = TW.COMPOUND_STAIR;
    for (let i = 1; i < cs.length; i++) {
      const a = cs[i - 1], b = cs[i];
      const dx = b[0] - a[0], dz = b[1] - a[1], segL = Math.hypot(dx, dz);
      const nF = Math.max(2, Math.ceil(segL / 6.0));
      const yaw = Math.atan2(dx, dz);
      for (let f = 0; f < nF; f++) {
        const u0 = f / nF, u1 = (f + 1) / nF, um = (u0 + u1) * 0.5;
        const sx = a[0] + dx * um, sz = a[1] + dz * um;
        const y0 = a[2] + (b[2] - a[2]) * u0, y1 = a[2] + (b[2] - a[2]) * u1;
        const ym = (y0 + y1) * 0.5, dy = y1 - y0, run = segL / nF;
        const pitch = -Math.atan2(dy, run), sl = Math.hypot(dy, run) + 0.4;
        const pierH = Math.min(8.5, Math.max(1.8, ym - mH(sx, sz) + 1.8));
        W(sx, ym - pierH, sz, yaw, () => box('basalt', 0, 0, 0, 6.8, pierH, run + 0.5, P('basaltDark')));
        WX(sx, ym, sz, yaw, pitch, 0, () => {
          box('basalt', 0, -0.5, 0, 6.6, 0.5, sl, P('basalt'));
          box('paving', 0, 0, 0, 3.2, 0.22, sl, P('paving'));
          box('travertine', -2.1, -0.02, 0, 1.25, 0.20, sl, P('travertine'));
          box('travertine', 2.1, -0.02, 0, 1.25, 0.20, sl, P('travertine'));
          box('cedar', -3.05, 0.18, 0, 0.36, 0.92, sl, P('cedarDark'));
          box('cedar', 3.05, 0.18, 0, 0.36, 0.92, sl, P('cedarDark'));
        });
      }
    }

    /* Cataract Switchback Road breastwalls & chasm-brink parapets + continuous vertex-welded avenue/paddy stone ribbons */
    const bridgeLots = city.lots.filter(b => b.key === 'vr_rille_arch_bridge');
    function onBridgeSpan(px, pz) {
      for (let bi = 0; bi < bridgeLots.length; bi++) {
        const br = bridgeLots[bi];
        const sp = (br.span == null ? 26.4 : br.span) * 0.48;
        const brRy = br.ry == null ? 0 : br.ry;
        const cB = Math.cos(brRy), sB = Math.sin(brRy);
        const dx = px - br.x, dz = pz - br.z;
        const lx = dx * cB - dz * sB, lz = dx * sB + dz * cB;
        if (Math.abs(lx) < sp && Math.abs(lz) < 9.5) return br;
      }
      return null;
    }

    function emitRoadRun(runPts, halfW) {
      if (runPts.length < 2) return;
      const n = runPts.length - 1;
      const normals = [];
      for (let i = 0; i <= n; i++) {
        const pPrev = runPts[Math.max(0, i - 1)], pNext = runPts[Math.min(n, i + 1)];
        const tx = pNext[0] - pPrev[0], tz = pNext[2] - pPrev[2];
        const tl0 = Math.hypot(tx, tz);
        const tl = tl0 > 1e-6 ? tl0 : 1;
        normals.push([-tz / tl, tx / tl]);
      }
      psurf('paving', (u, v) => {
        const fi = Math.min(n - 1e-6, u * n), idx0 = Math.floor(fi), fr = fi - idx0;
        const p0 = runPts[idx0], p1 = runPts[idx0 + 1];
        const n0 = normals[idx0], n1 = normals[idx0 + 1];
        const cx = p0[0] + (p1[0] - p0[0]) * fr;
        const cy = p0[1] + (p1[1] - p0[1]) * fr;
        const cz = p0[2] + (p1[2] - p0[2]) * fr;
        let nx = n0[0] + (n1[0] - n0[0]) * fr, nz = n0[1] + (n1[1] - n0[1]) * fr;
        const nl0 = Math.hypot(nx, nz);
        const nl = nl0 > 1e-6 ? nl0 : 1;
        nx /= nl; nz /= nl;
        /* Profile across v in [0..1]: 0=left skirt foot, 0.14=left kerb, 0.86=right kerb, 1=right skirt foot */
        const off = v < 0.14 ? -halfW - 0.28 : (v > 0.86 ? halfW + 0.28 : ((v - 0.5) / 0.36) * halfW);
        const dropY = (v < 0.14 || v > 0.86) ? -0.55 : 0.0;
        return [cx + nx * off, cy + dropY, cz + nz * off];
      }, n, 3, P('paving'), { up: true });
    }

    for (let wi = 0; wi < city.ways.length; wi++) {
      const wy = city.ways[wi];
      const ww = wy.w == null ? 8 : wy.w;
      if (wy.cls === 'highway') {
        for (let pi = 1; pi < wy.pts.length; pi++) {
          const a = wy.pts[pi - 1], b = wy.pts[pi];
          const dx = b[0] - a[0], dz = b[1] - a[1], segL = Math.hypot(dx, dz);
          if (segL < 1) continue;
          const steps = Math.max(1, Math.ceil(segL / 10.0));
          const yaw = Math.atan2(dx, dz);
          for (let s = 0; s < steps; s++) {
            const u0 = s / steps, u1 = (s + 1) / steps, um = (u0 + u1) * 0.5;
            const x0 = a[0] + dx * u0, z0 = a[1] + dz * u0;
            const x1 = a[0] + dx * u1, z1 = a[1] + dz * u1;
            const xm = (x0 + x1) * 0.5, zm = (z0 + z1) * 0.5;
            if (onBridgeSpan(xm, zm)) continue;
            const stepRun = segL / steps;
            const y0 = mH(x0, z0), y1 = mH(x1, z1), ym = Math.max((y0 + y1) * 0.5, mH(xm, zm)) + 0.08;
            const dy = y1 - y0, pitch = -Math.atan2(dy, stepRun), sl = Math.hypot(dy, stepRun) + 0.38;
            const wallBot = Math.min(y0, y1, mH(xm, zm - 4.5)) - 4.2;
            const wallH = clamp(ym - wallBot, 2.0, 26.0);
            W(xm, ym - wallH, zm, yaw, () => {
              box('rubble', 0, 0, 0, ww + 1.6, wallH, stepRun + 0.55, P('rubble'));
              box('cedar', 0, wallH - 0.9, 0, ww + 1.7, 0.26, stepRun + 0.58, P('cedarDark'));
            });
            WX(xm, ym, zm, yaw, pitch, 0, () => {
              box('basalt', 0, -0.4, 0, ww + 0.8, 0.4, sl, P('basalt'));
              box('cobble', 0, 0, 0, ww, 0.12, sl, P('cobble'));
              const brinkS = Math.cos(yaw) >= 0 ? -1 : 1;
              box('basalt', brinkS * (ww * 0.5 + 0.24), 0.08, 0, 0.48, 0.86, sl, P('basaltDark'));
            });
          }
        }
      } else {
        const halfW = ww * 0.36;
        let curRun = [];
        for (let pi = 1; pi < wy.pts.length; pi++) {
          const a = wy.pts[pi - 1], b = wy.pts[pi];
          const dx = b[0] - a[0], dz = b[1] - a[1], segL = Math.hypot(dx, dz);
          const steps = Math.max(1, Math.ceil(segL / 4.0));
          for (let s = (pi === 1 ? 0 : 1); s <= steps; s++) {
            const u = s / steps;
            const sx = a[0] + dx * u, sz = a[1] + dz * u;
            const inSky = Math.hypot(sx - TW.SKYLIGHT.x, sz - TW.SKYLIGHT.z) < TW.SKYLIGHT.r + 5.8;
            const brHit = onBridgeSpan(sx, sz);
            if (inSky || brHit) {
              if (curRun.length >= 2) emitRoadRun(curRun, halfW);
              curRun = [];
              continue;
            }
            /* Smooth road elevation across steep river-bank approaches near bridges */
            let ry = mH(sx, sz) + 0.14;
            for (let bi = 0; bi < bridgeLots.length; bi++) {
              const br = bridgeLots[bi];
              const dBr = Math.hypot(sx - br.x, sz - br.z);
              const sp = (br.span == null ? 26.4 : br.span) * 0.5;
              if (dBr < sp + 12.0) {
                const deckTop = br.y + (br.deckY == null ? 7.6 : br.deckY) + 0.36;
                const wBlend = 1.0 - TW.smooth(sp - 1.0, sp + 12.0, dBr);
                ry = Math.max(ry, ry + (deckTop - ry) * wBlend);
              }
            }
            curRun.push([sx, ry, sz]);
          }
        }
        if (curRun.length >= 2) emitRoadRun(curRun, halfW);
      }
    }

    /* Properly UV-tiled cyclopean rubble & tuff terrace plinths under sloped non-hero ward buildings (never protruding above b.y!) */
    for (let li = 0; li < TW_ALL_LOTS.length; li++) {
      const b = TW_ALL_LOTS[li];
      const d = DEFS[b.key];
      if (!d || b.vacant || b.underground || (b.hero && !b.vacant) || b.key === 'vr_rille_arch_bridge') continue;
      const cYaw = Math.cos(b.ry || 0), sYaw = Math.sin(b.ry || 0);
      const hw = d.w * 0.48, hd = d.d * 0.48;
      const mMin = Math.min(
        mH(b.x - cYaw * hw - sYaw * hd, b.z + sYaw * hw - cYaw * hd),
        mH(b.x + cYaw * hw - sYaw * hd, b.z - sYaw * hw - cYaw * hd),
        mH(b.x - cYaw * hw + sYaw * hd, b.z + sYaw * hw + cYaw * hd),
        mH(b.x + cYaw * hw + sYaw * hd, b.z - sYaw * hw + cYaw * hd)
      );
      const effDrop = Math.max(b.drop || 0, b.y - mMin);
      if (effDrop > 0.38) {
        const ph = Math.min(14.0, Math.max(0.85, effDrop + 0.80));
        W(b.x, b.y - ph, b.z, b.ry || 0, () => {
          box('rubble', 0, 0, 0, d.w + 0.42, ph - 0.16, d.d + 0.42, P('rubble'));
          box('tuff', 0, ph - 0.16, 0, d.w + 0.24, 0.12, d.d + 0.24, P('tuff'));
        });
      }
    }
  });

  GTARGET = prevT;
  const infraTris = Math.round(GSTAT.tris);
  flushBuckets(infB, w, true);

  /* 7b. Register non-hero & vacant lots in SVTAGS and instance ward buildings */
  const groups = {};
  let plinthCount = 0;
  const vacants = [];
  let instancedCount = 0;
  let instancedTris = 0;

  for (let i = 0; i < TW_ALL_LOTS.length; i++) {
    const b = TW_ALL_LOTS[i];
    const d = DEFS[b.key];
    if (!d) continue;

    if (!b.vacant && !b.underground && b.drop > 0.35) {
      plinthCount++;
    }

    if (b.hero && !b.vacant) continue;

    if (SVTAGS) {
      SVTAGS.add({
        'class': d.cls,
        kind: d.kind || d.key,
        key: d.key,
        name: b.why || d.name,
        at: [b.x, b.y, b.z],
        ry: b.ry,
        size: [d.w, d.d, d.h],
        tags: Object.assign({}, d.tags),
        note: b.vacant ? 'under construction' : b.district,
        frag: 'settlements/tallwalls'
      });
    }

    if (b.vacant) {
      vacants.push(b);
      continue;
    }

    const gk = (b.underground ? 'ug:' : 'surf:') + b.key + '#' + (b.v | 0);
    (groups[gk] || (groups[gk] = [])).push(b);
    instancedCount++;
  }

  const dummyM = new THREE.Matrix4();
  const dummyQ = new THREE.Quaternion();
  const dummyP = new THREE.Vector3();
  const dummyS = new THREE.Vector3(1, 1, 1);
  const dummyE = new THREE.Euler();
  const shadowMks = { basalt: 1, rubble: 1, daub: 1, thatch: 1, slate: 1 };

  for (const gk in groups) {
    const list = groups[gk];
    const b0 = list[0];
    const proto = twGetProto(b0.key, b0.v | 0);
    if (!proto) continue;
    for (let pi = 0; pi < proto.parts.length; pi++) {
      const pt = proto.parts[pi];
      const im = new THREE.InstancedMesh(pt.geo, pt.mat, list.length);
      im.frustumCulled = false;
      const shd = pt.mk !== 'glass' && pt.mk !== 'glow' && pt.mk !== 'water' && !(pt.mat.userData && pt.mat.userData.kglass);
      im.castShadow = !b0.underground && shd && !!shadowMks[pt.mk];
      im.receiveShadow = shd;
      im.userData = { mk: pt.mk, twInstanced: true, key: proto.key, v: proto.v, recs: list };
      for (let li = 0; li < list.length; li++) {
        const it = list[li];
        dummyQ.setFromEuler(dummyE.set(0, it.ry || 0, 0, 'YXZ'));
        dummyP.set(it.x, it.y, it.z);
        dummyM.compose(dummyP, dummyQ, dummyS);
        im.setMatrixAt(li, dummyM);
      }
      im.instanceMatrix.needsUpdate = true;
      w.add(im);
      instancedTris += pt.tris * list.length;
    }
  }

  /* 7c. Active construction sites (KCONS + KCITY.constructMesh) */
  const consMats = (typeof KCONS !== 'undefined' && KCONS.libMats) ? KCONS.libMats('construction') : null;
  let consBuilt = 0;
  if (typeof KCONS !== 'undefined' && KCONS.site) {
    for (let i = 0; i < vacants.length; i++) {
      const b = vacants[i];
      const d = DEFS[b.key];
      if (!d) continue;
      const prog = b.progress == null ? 0.5 : b.progress;
      const site = KCONS.site({ w: d.w, d: d.d, h: d.h, mats: consMats || undefined, bill: { stone: 7, timber: 5, lime: 2 } });
      site.set(prog);
      const grp = new THREE.Group();
      grp.position.set(b.x, b.y, b.z);
      grp.rotation.y = b.ry || 0;
      grp.add(site.group);
      const proto = twGetProto(b.key, b.v | 0);
      if (proto && proto.parts.length && typeof KCITY !== 'undefined' && KCITY.constructMesh) {
        const cm = KCITY.constructMesh(proto.parts);
        cm.set(prog);
        grp.add(cm.group);
      }
      w.add(grp);
      consBuilt++;
    }
  }

  /* 7d. Rigged Animated Fauna (`KratorFauna`: Veil-Basin & Undergate draught millipedes + Great Veil flyers) */
  let faunaPlaced = 0;
  if (typeof KratorFauna !== 'undefined' && KratorFauna.build) {
    const animList = [];
    const millipedes = [
      { x: 96, y: mH(96, -702), z: -702, ry: 0.4, v: 0 },
      { x: 64, y: mH(64, -726), z: -726, ry: 1.8, v: 1 },
      { x: 42, y: mH(42, -286), z: -286, ry: -1.5, v: 0 },
      { x: 24, y: cav.floorY, z: -72, ry: -0.6, v: 2 }
    ];
    for (let mi = 0; mi < millipedes.length; mi++) {
      const mp = millipedes[mi];
      const built = KratorFauna.build('draught-millipede', { variant: mp.v, scale: 0.92 });
      if (built) {
        built.position.set(mp.x, mp.y, mp.z);
        built.rotation.y = mp.ry;
        built.userData.probeSkip = true;
        w.add(built);
        animList.push({ inst: built, mode: 'walk', phase: mi * 1.7 });
        faunaPlaced++;
      }
    }
    const flyers = [
      { key: 'giant-archaeopteryx', cx: 145, cy: 365, cz: -468, r: 36, spd: 0.28, ph: 0.0 },
      { key: 'giant-archaeopteryx', cx: -145, cy: 350, cz: -468, r: 34, spd: -0.31, ph: 2.1 },
      { key: 'giant-archaeopteryx', cx: 0, cy: 505, cz: -28, r: 14, spd: 0.36, ph: 4.0 }
    ];
    for (let fi = 0; fi < flyers.length; fi++) {
      const fl = flyers[fi];
      if (!KratorFauna.entry(fl.key)) continue;
      const built = KratorFauna.build(fl.key, { pose: 'fly', scale: 0.85 });
      if (built) {
        built.position.set(fl.cx + fl.r, fl.cy, fl.cz);
        built.userData.probeSkip = true;
        w.add(built);
        animList.push({ inst: built, mode: 'fly', phase: fl.ph, orbit: fl });
        faunaPlaced++;
      }
    }
    if (animList.length > 0 && KratorFauna.animate) {
      FRAME_HOOKS.push((dt, now) => {
        const t = now / 1000;
        for (let ai = 0; ai < animList.length; ai++) {
          const a = animList[ai];
          KratorFauna.animate(a.inst, t, a.mode, { phase: a.phase });
          if (a.orbit) {
            const ang = t * a.orbit.spd + a.orbit.ph;
            a.inst.position.set(
              a.orbit.cx + Math.cos(ang) * a.orbit.r,
              a.orbit.cy + Math.sin(ang * 2.0) * 2.5,
              a.orbit.cz + Math.sin(ang) * a.orbit.r
            );
            a.inst.rotation.y = -ang + (a.orbit.spd > 0 ? 0 : PI);
          }
        }
      });
    }
  }

  /* 7e. Live regional economy snapshot & telemetry for verify.py */
  const simSnap = typeof TW_SIM !== 'undefined' ? TW_SIM.snapshot() : null;
  const biogelSites = TW_ALL_LOTS.filter(b => b.key === 'vr_captured_biogel_sanctuary');

  window._tallwalls = {
    settlement: TW.ID,
    name: TW.NAME,
    nativeNames: [TW.NATIVE_GAUL, TW.NATIVE_FOLK],
    px: TW.PX,
    datum: TW.DATUM,
    census: TW.CENSUS_TARGET,
    totalBuildings: TW_ALL_LOTS.length,
    surfaceBuildings: city.lots.length,
    undergateBuildings: cav.lots.length,
    heroCount: SITES.length,
    instancedCount: instancedCount,
    plinthCount: plinthCount,
    vacantCount: consBuilt,
    faunaCount: faunaPlaced,
    biogelSanctuaries: biogelSites.length,
    cavernAuditOk: cav.audit.ok,
    cavernTris: TW_UNDER.tris,
    cavelightOpenings: typeof KCAVELIGHT !== 'undefined' ? KCAVELIGHT.openings().length : 0,
    cavelightLamps: typeof KCAVELIGHT !== 'undefined' ? KCAVELIGHT.all().length : 0,
    groundLayers: TW_GROUND.mat.userData.kground || [],
    riversCount: typeof WATER !== 'undefined' ? WATER.surfaces.filter(s => s.kind === 'flow').length : 0,
    fallsCount: typeof WATER !== 'undefined' ? WATER.surfaces.filter(s => s.kind === 'fall').length : 0,
    stillCount: typeof WATER !== 'undefined' ? WATER.surfaces.filter(s => s.kind === 'still').length : 0,
    sim: simSnap,
    trisTotal: Math.round(infraTris + instancedTris + TW_UNDER.tris)
  };

  if (window._build) {
    window._build.tris = Math.round(GSTAT.tris + instancedTris + TW_UNDER.tris);
    window._build.instanced = instancedCount;
  }

  return w;
};
