/* ======================================================================
   Voth — Building Registry (28 keys / 32 build "looks")
   culture: 'voth'   |  key prefix: voth_bldg_
   Requires krator-asset-engine.js (ASSET/F/shade/TAU) loaded first.

   House rules for this file
   -------------------------
   * F.frustum's r is a HALF-WIDTH. A sides:4 block spans 2*rBottom across at
     its base, flat faces square to the frame, so a tier's FRONT face sits at
     local z = +rBottom and slopes in to +rTop at the top. F.pyrRoof covers
     exactly w by d at the eaves. Nothing below carries a sqrt(2) fudge.
   * The local frame is handed: F.box(...,ry2,...) puts the box's width axis
     along local (cos ry2, -sin ry2). To lay a box TANGENT to a circle
     parameterised (r*cos a, r*sin a) in (lx, lz) you need ry2 = -(a + PI/2).
     Using ry2 = a turns every ring segment radially — see the arena.
   * Every building is detailed on all four elevations. The catalog is orbited
     and walked around, so a facade-only building reads as unfinished.
   * Helper closures are re-declared inside each build on purpose: this file is
     concatenated with the other registries into one global scope, so there may
     be no top-level declarations of any kind.
   ====================================================================== */

ASSET({
  key: 'voth_bldg_townhouse', name: 'Townhouse', culture: 'voth', family: 'housing', types: ['dwelling-single', 'shop'],
  districts: ['poor', 'common', 'wealthy'], wealth: [0, 1],
  w: 20, d: 15, h: 23.5, variants: 4,
  /* a velothi tower and a one-storey hovel should not claim the same slot */
  variantDims: [
    { w: 17.5, d: 14, h: 20.5 },
    { w: 14.5, d: 15, h: 23.5 },
    { w: 17.5, d: 14, h: 18 },
    { w: 20, d: 12.5, h: 11.5 }
  ],
  build: function (F) {
    if (F.variant === 3) F.shift(-1.22, -0.32); /* centre the footprint on the origin (verify.py declared-size) */
    const stoneTones = [0x8c8579, 0x958e80, 0x8b8069];
    const roofTones = [0xb35a3a, 0xa04f32, 0xc36a42, 0x6b7a4a, 0x7a5a72, 0xc4813f];
    const plasterTones = [0x8b8069, 0x7e7460, 0x968b73];
    const doorC = 0x1c1a16, timber = 0x4a3a28, glow = 0xffcf87;
    const poor = F.wealth < 0.35, rich = F.wealth > 0.65;

    /* side: 0 = +z (front), 1 = -z, 2 = +x, 3 = -x */
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s, wallC, trim) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, doorC, 'wood');
      if (!trim) return;
      const t = shade(wallC, -0.24);
      F.box(cx + n[0] * 0.14, cy - 0.26, cz + n[1] * 0.14,
        flat ? ww + 0.6 : 0.85, 0.26, flat ? 0.85 : ww + 0.6, 0, t, 'stone');
    }
    function SH(cx, cy, cz, ww, wh, s) {
      const n = nrm(s), flat = n[1] !== 0, sc = F.pick([0x5a4028, 0x46603f, 0x6b4a2a]);
      for (let k = -1; k <= 1; k += 2) {
        F.box(cx + (flat ? k * (ww / 2 + 0.25) : n[0] * 0.16), cy,
          cz + (flat ? n[1] * 0.16 : k * (ww / 2 + 0.25)),
          flat ? 0.46 : 0.16, wh, flat ? 0.16 : 0.46, 0, sc, 'wood');
      }
    }
    /* a row of openings along one elevation of a block */
    function row(L, s, ys, n, spread, ww, wh, wallC, trim, shut) {
      const nn = nrm(s), flat = nn[1] !== 0;
      for (let i = 0; i < n; i++) {
        const u = n === 1 ? 0 : -spread + 2 * spread * (i / (n - 1));
        const cx = L.x + (flat ? u : nn[0] * (L.w / 2 + 0.06));
        const cz = L.z + (flat ? nn[1] * (L.d / 2 + 0.06) : u);
        W(cx, L.y + ys, cz, ww, wh, s, wallC, trim);
        if (shut) SH(cx, L.y + ys, cz, ww, wh, s);
      }
    }
    function chimney(cx, cz, base, h, wallC) {
      F.box(cx, base, cz, 0.85, h, 0.85, 0, shade(wallC, -0.22), 'stone');
      F.box(cx, base + h, cz, 1.15, 0.55, 1.15, 0, shade(wallC, -0.34), 'stone');
      F.cyl(cx, base + h + 0.55, cz, 0.24, 0.5, 0, 0x3a3128, 'stone');
    }
    function drainpipe(cx, cz, base, h, wallC) {
      F.rod(cx, base, cz, cx, base + h, cz, 0.13, shade(wallC, -0.3), 'metal');
      F.box(cx, base + h - 0.15, cz, 0.5, 0.45, 0.5, 0, shade(wallC, -0.3), 'metal');
    }

    if (F.variant === 0) {
      /* hlaalu: stacked flat-roofed blocks, shrinking, jogged, corniced, parapet cap */
      const c = F.pick(stoneTones), cornice = shade(c, -0.13);
      const lev = [];
      let jx = 0, jz = 0, y = 0, fw = 16, fd = 12;
      [8, 6.5, 4.6].forEach(function (fh) {
        jx += F.rr(-0.5, 0.5); jz += F.rr(-0.35, 0.35);
        F.box(jx, y, jz, fw, fh, fd, 0, c, 'stone');
        F.box(jx, y + fh - 0.28, jz, fw + 0.35, 0.35, fd + 0.35, 0, cornice, 'stone');
        lev.push({ x: jx, z: jz, y: y, w: fw, d: fd, h: fh });
        y += fh; fw *= 0.8; fd *= 0.8;
      });
      const L0 = lev[0], L1 = lev[1], L2 = lev[2];
      F.box(L2.x, y, L2.z, L2.w * 0.9, 0.7, L2.d * 0.9, 0, cornice, 'stone');
      /* stepped plinth */
      F.box(0, 0, 0, 16.9, 0.5, 12.9, 0, shade(c, -0.24), 'stone');
      F.box(0, 0.5, 0, 16.4, 0.28, 12.4, 0, shade(c, -0.1), 'stone');

      /* door: recessed surround, leaf, threshold, lamp bracket */
      const fz = L0.z + 6;
      F.box(L0.x, 0, fz + 0.12, 2.7, 3.5, 0.45, 0, shade(c, -0.2), 'stone');
      F.box(L0.x, 0, fz + 0.3, 1.6, 2.6, 0.28, 0, doorC, 'wood');
      F.box(L0.x, 3.5, fz + 0.16, 3.1, 0.35, 0.6, 0, cornice, 'stone');
      F.box(L0.x, 0, fz + 0.55, 2.3, 0.26, 0.8, 0, shade(c, -0.26), 'stone');
      F.rod(L0.x - 1.7, 3.3, fz + 0.2, L0.x - 1.7, 3.3, fz + 0.85, 0.07, 0x3a2f22, 'metal');
      F.ball(L0.x - 1.7, 3.05, fz + 0.85, 0.24, glow, 'glow');

      /* windows on every elevation, two storeys in the tall ground block */
      row(L0, 0, 1.3, 2, 4.6, 1.3, 1.7, c, true, rich);
      row(L0, 2, 1.5, 2, 3.2, 1.2, 1.6, c, true, false);
      row(L0, 3, 1.5, 2, 3.2, 1.2, 1.6, c, true, false);
      row(L0, 1, 1.5, 2, 3.6, 1.2, 1.6, c, false, false);
      row(L0, 0, 4.9, 3, 5.2, 1.2, 1.6, c, true, rich);
      row(L0, 2, 4.9, 2, 3.2, 1.1, 1.5, c, true, false);
      row(L0, 3, 4.9, 2, 3.2, 1.1, 1.5, c, true, false);
      row(L0, 1, 4.9, 2, 3.6, 1.1, 1.5, c, false, false);
      row(L1, 0, 1.6, 2, 3.4, 1.2, 1.6, c, true, false);
      row(L1, 2, 1.6, 1, 0, 1.1, 1.5, c, true, false);
      row(L1, 3, 1.6, 1, 0, 1.1, 1.5, c, true, false);
      row(L1, 1, 1.6, 1, 0, 1.1, 1.5, c, false, false);
      row(L2, 0, 1.3, 1, 0, 1.1, 1.5, c, true, false);
      row(L2, 1, 1.3, 1, 0, 1.0, 1.4, c, false, false);

      /* projecting first-floor balcony on brackets, front */
      const by = L0.y + L0.h - 0.1, bz = L0.z + L0.d / 2;
      F.box(L0.x, by, bz + 0.55, 6.4, 0.32, 1.5, 0, shade(c, -0.2), 'stone');
      [-2.5, 2.5].forEach(function (ox) {
        F.beam(L0.x + ox, by, bz + 0.05, L0.x + ox, by - 1.1, bz + 1.25, 0.32, 0.32, timber, 'wood');
      });
      F.box(L0.x, by + 0.32, bz + 1.2, 6.4, 0.75, 0.18, 0, timber, 'wood');
      [-3.1, 3.1].forEach(function (ox) {
        F.box(L0.x + ox, by + 0.32, bz + 0.55, 0.18, 0.75, 1.5, 0, timber, 'wood');
      });

      /* roof furniture + rainwater goods */
      chimney(L1.x + L1.w / 2 - 1.2, L1.z - L1.d / 2 + 1.2, L1.y + L1.h, 2.6, c);
      if (F.chance(0.6)) chimney(L0.x - L0.w / 2 + 1.3, L0.z - L0.d / 2 + 1.3, L0.y + L0.h, 2.2, c);
      F.box(L2.x - 1.4, y + 0.7, L2.z, 1.0, 0.7, 1.0, 0, shade(c, -0.28), 'stone');
      drainpipe(L0.x + L0.w / 2 + 0.2, L0.z + L0.d / 2 - 0.5, 0.5, L0.h - 0.4, c);
      if (poor) {
        /* a lean-to props against the flank and a laundry line across the back */
        F.box(L0.x - L0.w / 2 - 1.1, 0.5, L0.z - 2, 2.4, 2.6, 4.2, 0, shade(c, 0.04), 'plaster');
        F.box(L0.x - L0.w / 2 - 1.1, 3.1, L0.z - 2, 2.7, 0.3, 4.5, 0, shade(c, -0.2), 'stone');
        F.rod(L0.x - 5, 6.4, L0.z - L0.d / 2 - 0.1, L0.x + 5, 6.0, L0.z - L0.d / 2 - 0.1, 0.05, 0x6b5a3a, 'rope');
        [-3, 0, 3].forEach(function (ox) {
          F.box(L0.x + ox, 5.1, L0.z - L0.d / 2 - 0.12, 0.9, 1.1, 0.06, 0, F.pick([0x8d7a5e, 0x7a6a8a, 0x9a6a5a]), 'cloth');
        });
      }

    } else if (F.variant === 1) {
      /* velothi: tapering Dunmer tower, stacked octagonal drums, banded, domed */
      const c = F.pick(stoneTones), bandC = shade(c, -0.1);
      const ry = Math.PI / 8;              /* turn a FACE to the front, not an edge */
      const apo = Math.cos(Math.PI / 8);   /* face distance = r * apo */
      /* r at height t within a drum that runs r0 -> r1 over h */
      function faceAt(r0, r1, h, t) { return (r0 + (r1 - r0) * (t / h)) * apo; }
      /* window on one of the eight flats */
      function flat(r, y0, k, ww, wh, col) {
        const th = k * Math.PI / 4;
        F.box(Math.sin(th) * r, y0, Math.cos(th) * r, ww, wh, 0.35, th, col, 'wood');
        F.box(Math.sin(th) * (r - 0.05), y0 - 0.26, Math.cos(th) * (r - 0.05),
          ww + 0.55, 0.26, 0.8, th, shade(c, -0.26), 'stone');
      }

      F.frustum(0, 0, 0, 7.4, 7.1, 1.1, ry, shade(c, -0.24), 'stone', 8);
      F.frustum(0, 1.1, 0, 7.1, 5.9, 7.6, ry, c, 'stone', 8);
      F.frustum(0, 8.7, 0, 6.1, 5.9, 0.5, ry, bandC, 'stone', 8);
      F.frustum(0, 9.2, 0, 5.7, 4.6, 6.0, ry, shade(c, 0.03), 'stone', 8);
      F.frustum(0, 15.2, 0, 4.8, 4.6, 0.45, ry, bandC, 'stone', 8);
      F.frustum(0, 15.65, 0, 4.4, 3.5, 3.5, ry, shade(c, 0.05), 'stone', 8);
      if (F.chance(0.5)) {
        F.dome(0, 19.15, 0, 3.6, 3.0, 0, F.pick([0xb08d3c, 0x93886d]), 'dome');
        F.ball(0, 22.1, 0, 0.42, 0xd0a53c, 'metal');
      } else {
        F.cone(0, 19.15, 0, 3.6, 3.4, 0, F.pick(roofTones), 'roof');
        F.ball(0, 22.2, 0, 0.35, 0xd0a53c, 'metal');
      }

      /* entrance porch on the front flat */
      const g0 = faceAt(7.1, 5.9, 7.6, 0.6);
      F.box(0, 1.1, g0 - 0.4, 3.2, 3.9, 1.2, 0, shade(c, -0.18), 'stone');
      F.box(0, 1.1, g0 + 0.15, 1.7, 2.7, 0.3, 0, doorC, 'wood');
      F.box(0, 5.0, g0 - 0.35, 3.6, 0.4, 1.5, 0, bandC, 'stone');
      [-1, 1].forEach(function (s) {
        F.cyl(s * 1.9, 1.1, g0 + 0.35, 0.3, 3.9, 0, shade(c, -0.12), 'stone');
        F.box(s * 1.9, 5.0, g0 + 0.35, 0.8, 0.3, 0.8, 0, bandC, 'stone');
      });
      [0, 1].forEach(function (i) {
        F.box(0, i * 0.4, g0 + 0.62 + (1 - i) * 0.42, 3.4 - i * 0.35, 0.4, 0.46, 0, shade(c, -0.22), 'stone');
      });
      F.rod(-2.4, 4.4, g0 + 0.2, -2.4, 4.4, g0 + 0.95, 0.07, 0x3a2f22, 'metal');
      F.ball(-2.4, 4.1, g0 + 0.95, 0.25, glow, 'glow');

      /* slit windows right round both lower drums, wider ones on the cardinals */
      [1, 2, 3, 4, 5, 6, 7].forEach(function (k) {
        flat(faceAt(7.1, 5.9, 7.6, 4.2) + 0.05, 4.9, k, k % 2 ? 0.7 : 1.15, 1.7, doorC);
      });
      [0, 2, 4, 6].forEach(function (k) {
        flat(faceAt(5.7, 4.6, 6.0, 2.6) + 0.05, 11.2, k, 1.1, 1.6, doorC);
      });
      [1, 3, 5, 7].forEach(function (k) {
        flat(faceAt(4.4, 3.5, 3.5, 1.4) + 0.05, 16.8, k, 0.7, 1.3, doorC);
      });

      /* bracketed balcony over the door, on the second drum */
      const b0 = faceAt(5.7, 4.6, 6.0, 1.2);
      F.box(0, 10.4, b0 + 0.75, 5.0, 0.3, 1.7, 0, shade(c, -0.2), 'stone');
      [-1.8, 1.8].forEach(function (ox) {
        F.beam(ox, 10.4, b0 + 0.1, ox, 9.3, b0 + 1.45, 0.3, 0.3, timber, 'wood');
      });
      F.box(0, 10.7, b0 + 1.5, 5.0, 0.8, 0.16, 0, timber, 'wood');
      [-2.4, 2.4].forEach(function (ox) {
        F.box(ox, 10.7, b0 + 0.75, 0.16, 0.8, 1.7, 0, timber, 'wood');
      });

      /* external stair + landing up the left flank, and a back buttress */
      const sx = -faceAt(7.1, 5.9, 7.6, 3.0) - 0.4;
      if (typeof window !== 'undefined' && window.KWALK_REC) { const c = Math.cos(F.ry), s = Math.sin(F.ry), P = (x, y, z) => [F.x + x * c + z * s, F.z - x * s + z * c, F.y + y]; window.KWALK_REC.push({ kind: 'stair', a: P(sx, 0, -1.9), b: P(sx + 0.7, 4.0, 4.0), w: 1.6 }); }   /* a walk record (the Voth city's stairs are navigable) */
      for (let i = 0; i < 6; i++) {
        F.box(sx + 0.1 * i, i * 0.62, -1.4 + i * 0.95, 1.6, 0.62, 1.0, 0, shade(c, -0.16), 'stone');
      }
      F.box(sx + 0.7, 3.7, 4.0, 2.0, 0.3, 2.2, 0, shade(c, -0.16), 'stone');
      F.rod(sx + 0.1, 3.7, -1.4, sx + 0.7, 4.7, 4.6, 0.09, timber, 'metal');
      F.frustum(0, 0, -5.7, 1.3, 0.8, 6.5, 0, shade(c, -0.08), 'stone', 4);
      F.box(0, 6.5, -5.7, 2.0, 0.45, 2.0, 0, bandC, 'stone');
      if (poor) {
        F.box(-3.6, 0, -4.6, 0.55, 8, 0.55, 0, shade(c, -0.25), 'stone');
        F.box(-3.6, 8, -4.6, 0.75, 0.6, 0.75, 0, shade(c, -0.35), 'stone');
      }
      F.rod(2.6, 19.0, 2.6, 2.6, 23.4, 2.6, 0.08, timber, 'metal');
      F.box(2.6, 21.6, 2.9, 0.1, 1.5, 1.1, 0, F.pick([0xa8241c, 0x2f5a86, 0x6b3fa0]), 'cloth');

    } else if (F.variant === 2) {
      /* domed: corniced block, drum + dome, projecting bay on the front */
      const c = F.pick(stoneTones), cornice = shade(c, -0.13);
      const domeC = F.pick([0xb08d3c, 0x93886d]);
      const L = { x: 0, z: 0, y: 0, w: 16, d: 12, h: 9.5 };
      F.box(0, 0, 0, 16.9, 0.5, 12.9, 0, shade(c, -0.24), 'stone');
      F.box(0, 0.5, 0, 16, 9.5, 12, 0, c, 'stone');
      F.box(0, 4.6, 0, 16.3, 0.28, 12.3, 0, shade(c, -0.08), 'stone');
      F.box(0, 9.7, 0, 16.4, 0.4, 12.4, 0, cornice, 'stone');
      F.box(0, 10.1, 0, 15.4, 0.5, 11.4, 0, shade(c, -0.05), 'stone');
      F.cyl(0, 10.6, 0, 4.5, 3, 0, domeC, 'stone');
      F.dome(0, 13.6, 0, 4.5, 4.0, 0, domeC, 'dome');
      F.ball(0, 17.6, 0, 0.4, shade(domeC, 0.15), 'metal');
      /* the drum reads from every side: eight thin ribs and four lucarnes */
      for (let i = 0; i < 8; i++) {
        const a = i / 8 * TAU;
        F.box(Math.sin(a) * 4.5, 10.6, Math.cos(a) * 4.5, 0.3, 3, 0.3, a, shade(domeC, -0.2), 'stone');
      }
      [0, 2, 4, 6].forEach(function (i) {
        const a = i / 8 * TAU;
        F.box(Math.sin(a) * 4.45, 11.4, Math.cos(a) * 4.45, 1.0, 1.5, 0.3, a, 0x1c1a16, 'wood');
      });

      /* door, surround, steps, lamp */
      F.box(0, 0.5, 6.15, 2.7, 3.5, 0.45, 0, shade(c, -0.2), 'stone');
      F.box(0, 0.5, 6.35, 1.6, 2.6, 0.28, 0, doorC, 'wood');
      F.box(0, 4.0, 6.2, 3.1, 0.35, 0.6, 0, cornice, 'stone');
      [0, 1].forEach(function (i) {
        F.box(0, i * 0.26, 6.9 - i * 0.4, 2.8 - i * 0.4, 0.26, 0.8, 0, shade(c, -0.26), 'stone');
      });
      F.rod(-1.7, 3.8, 6.2, -1.7, 3.8, 6.85, 0.07, 0x3a2f22, 'metal');
      F.ball(-1.7, 3.55, 6.85, 0.24, glow, 'glow');

      /* projecting bay on the front flank, corbelled out */
      F.box(4.9, 3.6, 6.35, 3.2, 3.4, 1.5, 0, shade(c, 0.04), 'stone');
      F.box(4.9, 7.0, 6.35, 3.5, 0.35, 1.8, 0, cornice, 'stone');
      F.beam(4.9, 3.6, 6.0, 4.9, 2.2, 7.0, 0.5, 0.5, timber, 'wood');
      F.box(4.9, 4.2, 7.1, 1.9, 1.7, 0.25, 0, doorC, 'wood');
      [-1, 1].forEach(function (s) {
        F.box(4.9 + s * 1.6, 4.2, 6.35, 0.25, 1.7, 1.1, 0, doorC, 'wood');
      });

      /* windows all round */
      row(L, 0, 1.6, 2, 4.3, 1.3, 1.7, c, true, rich);
      row(L, 0, 6.0, 3, 5.4, 1.2, 1.6, c, true, false);
      row(L, 1, 1.6, 3, 5.0, 1.2, 1.6, c, true, false);
      row(L, 2, 1.6, 2, 3.2, 1.2, 1.6, c, true, false);
      row(L, 2, 6.0, 2, 3.2, 1.1, 1.5, c, true, false);
      row(L, 3, 1.6, 2, 3.2, 1.2, 1.6, c, true, poor);
      row(L, 3, 6.0, 2, 3.2, 1.1, 1.5, c, true, false);

      chimney(-6.4, -4.4, 10.1, 2.4, c);
      drainpipe(8.2, -5.3, 0.5, 9.4, c);
      [[-7.6, 7.6], [7.6, 7.6], [-7.6, -7.6], [7.6, -7.6]].forEach(function (p) {
        if (Math.abs(p[1]) > 6) return;
        F.box(p[0], 10.6, p[1], 0.9, 0.9, 0.9, 0, cornice, 'stone');
      });
      [[-7.3, 5.3], [7.3, 5.3], [-7.3, -5.3], [7.3, -5.3]].forEach(function (p) {
        F.box(p[0], 10.6, p[1], 0.95, 1.0, 0.95, 0, cornice, 'stone');
        F.ball(p[0], 11.85, p[1], 0.4, shade(domeC, -0.1), 'metal');
      });
      if (poor) F.box(-8.3, 0.5, -3, 0.6, 8.5, 0.6, 0, shade(c, -0.2), 'stone');

    } else {
      /* hovel: crude patched box, lean-to, props, stovepipe, yard clutter */
      const c = F.pick(plasterTones), trimC = shade(c, -0.18);
      const L = { x: 0, z: 0, y: 0, w: 14, d: 10, h: 7 };
      /* rubble plinth, deliberately uneven */
      for (let i = 0; i < 5; i++) {
        F.box(-5.6 + i * 2.8, 0, F.rr(-0.3, 0.3), 3.2, F.rr(0.3, 0.6), 10.8, 0, shade(c, -0.3), 'stone');
      }
      F.box(0, 0.4, 0, 14, 7, 10, 0, c, 'plaster');
      /* patches of bare stone where the plaster has come away */
      for (let i = 0; i < 4; i++) {
        const s = F.pick([0, 1, 2, 3]), n = nrm(s), flat = n[1] !== 0;
        F.box(n[0] * 7.05 + (flat ? F.rr(-5, 5) : 0), F.rr(1, 4.5), n[1] * 5.05 + (flat ? 0 : F.rr(-3.5, 3.5)),
          flat ? F.rr(1.6, 3) : 0.16, F.rr(1.2, 2.2), flat ? 0.16 : F.rr(1.6, 3), 0, shade(c, -0.22), 'stone');
      }
      F.box(0, 7.4, 0, 14.5, 0.5, 10.5, 0, trimC, 'stone');
      F.box(0, 7.9, 0, 12.6, 0.3, 8.8, 0, shade(c, -0.26), 'stone');

      /* lean-to on the right, sloped timber roof on props */
      F.box(7.8, 0.4, -1, 4.8, 4.6, 6, 0, shade(c, 0.03), 'plaster');
      F.box(7.8, 5.0, -1, 5.2, 0.35, 6.4, 0, trimC, 'stone');
      F.beam(5.8, 5.3, -4.2, 10.2, 4.3, -4.2, 0.35, 0.35, timber, 'wood');
      F.beam(5.8, 5.3, 2.2, 10.2, 4.3, 2.2, 0.35, 0.35, timber, 'wood');
      F.box(8.1, 4.6, -1, 5.2, 0.22, 6.6, 0.1, shade(timber, 0.12), 'wood');
      F.box(10.1, 0.4, -1, 1.2, 2.2, 0.25, 0, 0x201d18, 'wood');
      [-3.6, 1.6].forEach(function (pz) {
        F.rod(10.3, 0, pz, 10.1, 4.5, pz, 0.16, timber, 'wood');
      });

      /* door, shutters, openings on every face */
      F.box(-1.5, 0.4, 5.1, 2.2, 3.0, 0.4, 0, shade(c, -0.2), 'plaster');
      F.box(-1.5, 0.4, 5.3, 1.4, 2.2, 0.25, 0, 0x201d18, 'wood');
      F.box(-1.5, 3.6, 5.5, 2.8, 0.2, 1.4, 0.07, shade(timber, 0.1), 'wood');
      [-2.5, 0.2].forEach(function (px) {
        F.rod(-1.5 + px, 0.4, 6.1, -1.5 + px, 3.5, 6.1, 0.12, timber, 'wood');
      });
      row(L, 0, 1.6, 2, 5.2, 0.95, 1.2, c, true, true);
      row(L, 0, 4.9, 2, 4.0, 0.9, 1.1, c, false, false);
      row(L, 1, 1.9, 3, 4.6, 0.95, 1.2, c, true, false);
      row(L, 1, 5.0, 2, 3.4, 0.9, 1.1, c, false, false);
      row(L, 3, 1.9, 2, 2.8, 0.95, 1.2, c, true, true);
      row(L, 3, 5.0, 1, 0, 0.9, 1.1, c, false, false);

      /* stovepipe + roof junk */
      F.cyl(-5.2, 8.2, -3.2, 0.3, 2.6, 0, 0x3a3128, 'metal');
      F.cyl(-5.2, 10.8, -3.2, 0.44, 0.35, 0, 0x2a241e, 'metal');
      F.box(3.4, 8.2, 2.4, 2.2, 0.26, 1.8, 0.2, shade(timber, -0.1), 'wood');
      F.box(-3.0, 8.2, 3.0, 1.2, 0.5, 1.2, 0, shade(c, -0.3), 'stone');

      /* yard clutter so the base reads close-up */
      F.cyl(-6.9, 0, 3.4, 0.7, 1.5, 0, 0x5a4a34, 'wood');
      F.cyl(-6.9, 1.5, 3.4, 0.73, 0.12, 0, 0x3a3128, 'metal');
      F.box(-7.0, 0, 0.6, 1.3, 1.3, 1.3, 0.3, shade(timber, 0.1), 'wood');
      F.box(-6.4, 1.3, 0.9, 1.1, 1.0, 1.1, -0.2, shade(timber, 0.05), 'wood');
      F.box(5.6, 0, 5.4, 1.5, 1.1, 1.0, 0.12, shade(timber, 0.08), 'wood');
      F.rod(-7.9, 0, -2.4, -7.9, 2.6, -2.4, 0.16, timber, 'wood');
      F.rod(-7.9, 2.6, -2.4, -6.6, 2.4, 5.0, 0.05, 0x6b5a3a, 'rope');
      [-1.4, 0.6].forEach(function (t) {
        F.box(-7.2 + t * 0.7, 1.6, -0.2 + t * 2.4, 0.8, 1.0, 0.06, 0,
          F.pick([0x8d7a5e, 0x7a6a8a, 0x9a6a5a]), 'cloth');
      });
    }
  }
});

ASSET({
  key: 'voth_bldg_clan_compound', name: 'Clan Compound', culture: 'voth', family: 'housing', types: ['dwelling-multi'],
  districts: ['estate', 'manor'], wealth: [0.7, 1],
  /* the four corner bastions deliberately oversail the curtain wall by ~3.7 m */
  w: 78, d: 68, h: 19, variants: 1,
  build: function (F) {
    const stoneTones = [0x8c8579, 0x958e80, 0x8b8069];
    const c = F.pick(stoneTones), coping = shade(c, -0.15), doorC = 0x1c1a16;
    const wallH = 4.6, wallT = 1.1;
    const hx = 35 - wallT / 2, hz = 30 - wallT / 2;

    F.box(0, 0, -hz, 70 - wallT * 2, wallH, wallT, 0, c, 'stone');
    F.box(0, wallH - 0.1, -hz, 70 - wallT * 2 + 0.3, 0.3, wallT + 0.3, 0, coping, 'stone');
    [-1, 1].forEach(function (s) {
      F.box(s * hx, 0, 0, wallT, wallH, 60 - wallT * 2, 0, c, 'stone');
      F.box(s * hx, wallH - 0.1, 0, wallT + 0.3, 0.3, 60 - wallT * 2 + 0.3, 0, coping, 'stone');
    });
    const gap = 16;
    [-1, 1].forEach(function (s) {
      const segW = (70 - wallT * 2 - gap) / 2;
      const cx = s * (gap / 2 + segW / 2);
      F.box(cx, 0, hz, segW, wallH, wallT, 0, c, 'stone');
      F.box(cx, wallH - 0.1, hz, segW + 0.3, 0.3, wallT + 0.3, 0, coping, 'stone');
    });
    /* pilaster buttresses right round the outside so the wall is not a blank ribbon */
    [-24, -12, 0, 12, 24].forEach(function (px) {
      [-1, 1].forEach(function (s) {
        if (s > 0 && Math.abs(px) < 12) return;
        F.box(px, 0, s * (hz + 0.75), 1.5, wallH - 0.5, 1.4, 0, shade(c, -0.07), 'stone');
      });
    });
    [-20, -8, 8, 20].forEach(function (pz) {
      [-1, 1].forEach(function (s) {
        F.box(s * (hx + 0.75), 0, pz, 1.4, wallH - 0.5, 1.5, 0, shade(c, -0.07), 'stone');
      });
    });

    /* gatehouse */
    F.box(0, 0, hz, gap + 4, 7.5, 4, 0, c, 'stone');
    F.box(0, 7.2, hz, gap + 4.3, 0.4, 4.3, 0, coping, 'stone');
    F.box(0, 7.6, hz, gap - 2, 0.9, 3.0, 0, shade(c, -0.05), 'stone');
    F.box(0, 0, hz + 1.6, 5, 4, 1.2, 0, doorC, 'wood');
    F.box(0, 4.0, hz + 1.55, 6.0, 0.4, 1.4, 0, coping, 'stone');
    [-1, 1].forEach(function (s) {
      F.box(s * 3.6, 0, hz + 1.6, 1.0, 4.6, 1.3, 0, shade(c, -0.1), 'stone');
      F.box(s * 6.4, 1.6, hz + 2.05, 1.2, 1.5, 0.25, 0, doorC, 'wood');
      F.rod(s * 5.2, 5.0, hz + 2.0, s * 5.2, 5.0, hz + 2.7, 0.08, 0x3a2f22, 'metal');
      F.ball(s * 5.2, 4.7, hz + 2.7, 0.26, 0xffcf87, 'glow');
      F.rod(s * 8.4, 7.6, hz, s * 8.4, 12.4, hz, 0.11, 0x5a4028, 'metal');
      F.box(s * 8.4, 9.6, hz + 0.35, 0.12, 2.4, 1.3, 0, 0xa8241c, 'cloth');
    });

    /* corner bastions */
    [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (p) {
      const tx = p[0] * hx, tz = p[1] * hz;
      F.frustum(tx, 0, tz, 4.2, 3.3, 14, 0, shade(c, -0.04), 'stone', 4);
      /* cornice now has to cover the real 6.6 m top, not the old sqrt(2)-narrow one */
      F.box(tx, 13.6, tz, 7.4, 0.5, 7.4, 0, coping, 'stone');
      F.box(tx, 14.1, tz, 6.6, 0.9, 6.6, 0, shade(c, -0.1), 'stone');
      [0, 1, 2, 3].forEach(function (s) {
        const n = s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0];
        const r = 4.2 + (3.3 - 4.2) * (7.5 / 14);
        F.box(tx + n[0] * (r + 0.05), 7.0, tz + n[1] * (r + 0.05),
          n[1] ? 1.0 : 0.3, 1.6, n[1] ? 0.3 : 1.0, 0, doorC, 'wood');
      });
      /* clan banner on every bastion */
      F.rod(tx, 15.0, tz, tx, 18.6, tz, 0.13, 0x3a2f22, 'metal');
      F.box(tx, 16.0, tz + 0.5, 0.1, 2.4, 1.4, 0, 0xa8241c, 'cloth');
    });

    /* inner ranges along the back wall */
    const backZ = -hz + 10;
    for (let i = 0; i < 3; i++) {
      if (!F.chance(0.85)) continue;
      const ix = -22 + i * 22 + F.rr(-3, 3);
      const iz = backZ + F.rr(-4, 6);
      const ic = F.pick(stoneTones);
      F.box(ix, 0, iz, 9, 6, 8, 0, ic, 'stone');
      F.box(ix, 5.75, iz, 9.3, 0.3, 8.3, 0, shade(ic, -0.13), 'stone');
      [-1, 1].forEach(function (s) {
        F.box(ix + s * 2.6, 1.4, iz + 4.05, 1.2, 1.6, 0.25, 0, doorC, 'wood');
        F.box(ix + s * 4.55, 1.4, iz, 0.25, 1.6, 1.2, 0, doorC, 'wood');
        F.box(ix + s * 2.6, 1.4, iz - 4.05, 1.1, 1.5, 0.25, 0, doorC, 'wood');
      });
      F.box(ix, 0, iz + 4.1, 1.6, 2.6, 0.35, 0, doorC, 'wood');
      if (F.chance(0.5)) {
        F.pyrRoof(ix, 6, iz, 9.5, 3, 8.5, 0, F.pick([0xb35a3a, 0x6b7a4a, 0xc4813f]), 'roof');
        F.box(ix - 3.2, 6.0, iz - 2.6, 0.8, 3.4, 0.8, 0, shade(ic, -0.25), 'stone');
      } else {
        F.frustum(ix, 6, iz, 3, 2.3, 3.5, 0, shade(ic, 0.04), 'stone', 8);
        F.dome(ix, 9.5, iz, 2.3, 2, 0, F.pick([0xb08d3c, 0x93886d]), 'dome');
        F.ball(ix, 11.6, iz, 0.3, 0xd0a53c, 'metal');
      }
    }
    /* courtyard: well head, paving strip, planting */
    F.cyl(0, 0, 6, 1.6, 0.9, 0, shade(c, -0.18), 'stone');
    F.cyl(0, 0.9, 6, 1.3, 0.2, 0, shade(c, -0.3), 'stone');
    [-1, 1].forEach(function (s) {
      F.rod(s * 1.4, 0.9, 6, s * 1.4, 3.2, 6, 0.12, 0x3a2f22, 'metal');
    });
    F.rod(-1.4, 3.2, 6, 1.4, 3.2, 6, 0.1, 0x3a2f22, 'metal');
    F.box(0, 0, 16, 7, 0.16, 14, 0, shade(c, -0.05), 'stone');
    for (let i = 0; i < 6; i++) {
      F.blob(F.rr(-25, 25), 0.6, F.rr(5, hz - 5), F.rr(0.6, 1.1), F.rr(1, 1.8), F.rnd() * TAU,
        F.pick([0x556b2f, 0x4a5e28]), 'leafy');
    }
  }
});

ASSET({
  key: 'voth_bldg_guild_hall', name: 'Guild Hall', culture: 'voth', family: 'guild', types: ['civic', 'industry'],
  districts: ['canton', 'guild-row'], wealth: [0.3, 0.8],
  w: 29.5, d: 20.5, h: 23, variants: 3,
  variantDims: [
    { w: 29.5, d: 20.5, h: 20.5 },  /* smithy: the lean-to shed genuinely oversails */
    { w: 16, d: 17.5, h: 22.5 },    /* alchemist: an octagonal tower, not a block */
    { w: 24, d: 20.5, h: 23 }
  ],
  build: function (F) {
    if (F.variant === 0) F.shift(1.45, -0.69); /* centre the footprint on the origin (verify.py declared-size) */
    const doorC = 0x1c1a16, timber = 0x4a3a28, glow = 0xffcf87;
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function windowRow(faceZ, y, count, halfW, wallC, trim) {
      for (let i = 0; i < count; i++) {
        const fx = count === 1 ? 0 : -halfW + (2 * halfW) * (i / (count - 1));
        F.box(fx, y, faceZ, 1.2, 1.5, 0.25, 0, doorC, 'wood');
        if (trim) F.box(fx, y - 0.26, faceZ + (faceZ > 0 ? 0.14 : -0.14), 1.8, 0.26, 0.85, 0, shade(wallC, -0.24), 'stone');
      }
    }
    function windowCol(faceX, y, count, halfD, wallC, trim) {
      for (let i = 0; i < count; i++) {
        const fz = count === 1 ? 0 : -halfD + (2 * halfD) * (i / (count - 1));
        F.box(faceX, y, fz, 0.25, 1.5, 1.2, 0, doorC, 'wood');
        if (trim) F.box(faceX + (faceX > 0 ? 0.14 : -0.14), y - 0.26, fz, 0.85, 0.26, 1.8, 0, shade(wallC, -0.24), 'stone');
      }
    }

    if (F.variant === 0) {
      /* Blacksmith: hlaalu massing, sooty, lean-to forge shed + tall flue */
      const c = 0x4a4642, cornice = shade(c, -0.13);
      F.box(0, 0, 0, 22.6, 0.55, 18.6, 0, shade(c, -0.26), 'stone');
      F.box(0, 0.55, 0, 22, 10, 18, 0, c, 'stone');
      F.box(0, 5.2, 0, 22.25, 0.26, 18.25, 0, shade(c, 0.06), 'stone');
      F.box(0, 10.2, 0, 22.35, 0.35, 18.35, 0, cornice, 'stone');
      F.box(0, 10.55, 0, 17, 6, 14, 0, shade(c, 0.03), 'stone');
      F.box(0, 16.2, 0, 17.35, 0.35, 14.35, 0, cornice, 'stone');
      F.box(0, 16.55, 0, 14.5, 0.7, 12.5, 0, cornice, 'stone');
      /* big forge doors */
      F.box(0, 0.55, 9.1, 4.2, 4.4, 0.5, 0, shade(c, -0.2), 'stone');
      [-1, 1].forEach(function (s) {
        F.box(s * 0.95, 0.55, 9.35, 1.7, 3.6, 0.28, 0, doorC, 'wood');
        F.box(s * 0.95, 2.4, 9.5, 1.8, 0.16, 0.12, 0, shade(0x8a7a5a, -0.2), 'metal');
      });
      F.box(0, 5.0, 9.15, 4.8, 0.4, 0.8, 0, cornice, 'stone');
      /* trade sign on a bracket */
      F.rod(-4.6, 6.6, 9.15, -4.6, 6.6, 11.0, 0.09, 0x3a2f22, 'metal');
      F.rod(-4.6, 6.6, 10.9, -4.6, 5.2, 10.9, 0.06, 0x3a2f22, 'metal');
      F.box(-4.6, 4.0, 10.9, 1.8, 1.3, 0.12, 0, 0x8a7a5a, 'metal');
      F.rod(4.6, 6.6, 9.15, 4.6, 6.6, 10.4, 0.08, 0x3a2f22, 'metal');
      F.ball(4.6, 6.1, 10.4, 0.3, glow, 'glow');
      windowRow(9.05, 5.0, 3, 7, c, true);
      windowRow(9.05, 12.6, 3, 6, c, true);
      windowRow(-9.05, 5.0, 4, 7.5, c, true);
      windowRow(-9.05, 12.6, 3, 6, c, false);
      windowCol(11.05, 5.0, 3, 6, c, true);
      windowCol(11.05, 12.6, 2, 4.5, c, false);
      windowCol(-11.05, 5.0, 2, 5, c, true);
      windowCol(-11.05, 12.6, 2, 4.5, c, false);
      /* lean-to forge shed on the left flank */
      F.box(-13.5, 0, -2, 5, 5.0, 8, 0, shade(c, 0.05), 'stone');
      F.box(-13.5, 5.0, -2, 5.3, 0.3, 8.3, 0, cornice, 'stone');
      F.box(-13.5, 5.3, -2, 4.4, 0.4, 7.4, 0, shade(c, -0.1), 'stone');
      F.box(-13.6, 0, 2.15, 2.6, 3.4, 0.3, 0, doorC, 'wood');
      F.box(-15.4, 1.6, 2.15, 1.1, 1.3, 0.25, 0, doorC, 'wood');
      F.box(-16.05, 1.6, -2, 0.25, 1.3, 1.1, 0, doorC, 'wood');
      F.box(-13.5, 5.6, -2, 0.9, 2.6, 0.9, 0, shade(c, -0.25), 'stone');
      /* flues, both stacks smoking-black */
      F.box(7, 0.55, -6, 1.2, 18.0, 1.2, 0, shade(c, -0.2), 'stone');
      F.box(7, 18.55, -6, 1.5, 0.7, 1.5, 0, shade(c, -0.3), 'metal');
      F.cyl(7, 19.25, -6, 0.45, 1.0, 0, 0x2a241e, 'metal');
      /* forge yard: anvil, quench trough, coal, billets */
      F.cyl(9.6, 0, 7.6, 0.55, 0.75, 0, timber, 'wood');
      F.box(9.6, 0.75, 7.6, 1.9, 0.55, 0.7, 0.3, 0x3a3630, 'metal');
      F.box(12.2, 0, 4.4, 1.6, 0.9, 2.6, 0, timber, 'wood');
      F.blob(12.2, 1.0, 1.0, 1.1, 0.9, 0.4, 0x22201d, 'stone');
      [0, 1, 2].forEach(function (i) {
        F.rod(-12.0 + i * 0.4, 0.2, 7.6, -10.4 + i * 0.5, 0.2, 9.4, 0.12, 0x5a5a5e, 'metal');
      });
      F.box(-9.0, 0, 9.4, 1.4, 1.1, 1.2, 0.2, timber, 'wood');

    } else if (F.variant === 1) {
      /* Alchemist: velothi tower, jade tint, dome cap, glassware on the balconies */
      const c = 0x3f6b56, bandC = shade(c, -0.1);
      const ry = Math.PI / 8, apo = Math.cos(Math.PI / 8);
      function faceAt(r0, r1, h, t) { return (r0 + (r1 - r0) * (t / h)) * apo; }
      function flat(r, y0, k, ww, wh, col) {
        const th = k * Math.PI / 4;
        F.box(Math.sin(th) * r, y0, Math.cos(th) * r, ww, wh, 0.3, th, col, 'glass');
        F.box(Math.sin(th) * (r - 0.05), y0 - 0.26, Math.cos(th) * (r - 0.05),
          ww + 0.55, 0.26, 0.8, th, shade(c, -0.26), 'stone');
      }
      F.frustum(0, 0, 0, 8.4, 8.1, 1.0, ry, shade(c, -0.24), 'stone', 8);
      F.frustum(0, 1.0, 0, 8.1, 6.9, 8.2, ry, c, 'stone', 8);
      F.frustum(0, 9.2, 0, 7.1, 6.9, 0.5, ry, bandC, 'stone', 8);
      F.frustum(0, 9.7, 0, 6.6, 5.4, 6.3, ry, shade(c, 0.04), 'stone', 8);
      F.frustum(0, 16.0, 0, 5.6, 5.4, 0.45, ry, bandC, 'stone', 8);
      F.dome(0, 16.45, 0, 5.2, 4.2, 0, shade(c, 0.06), 'dome');
      F.ball(0, 20.65, 0, 0.42, 0xd0a53c, 'metal');
      F.cone(0, 20.65, 0, 0.5, 1.4, 0, 0xd0a53c, 'metal');
      /* porch */
      const g0 = faceAt(8.1, 6.9, 8.2, 0.6);
      F.box(0, 1.0, g0 - 0.4, 3.4, 4.1, 1.2, 0, shade(c, -0.18), 'stone');
      F.box(0, 1.0, g0 + 0.2, 1.8, 2.8, 0.3, 0, doorC, 'wood');
      F.box(0, 5.1, g0 - 0.35, 3.9, 0.4, 1.6, 0, bandC, 'stone');
      [-1, 1].forEach(function (s) {
        F.cyl(s * 2.0, 1.0, g0 + 0.4, 0.32, 4.1, 0, shade(c, -0.12), 'stone');
        F.box(s * 2.0, 5.1, g0 + 0.4, 0.85, 0.32, 0.85, 0, bandC, 'stone');
        F.rod(s * 2.9, 4.6, g0 + 0.2, s * 2.9, 4.6, g0 + 0.95, 0.07, 0x3a2f22, 'metal');
        F.ball(s * 2.9, 4.3, g0 + 0.95, 0.26, 0x9fe8b0, 'glow');
      });
      [0, 1, 2].forEach(function (i) {
        F.box(0, i * 0.34, g0 + 0.85 + (2 - i) * 0.42, 3.6 - i * 0.3, 0.34, 0.48, 0, shade(c, -0.22), 'stone');
      });
      /* coloured glass all the way round, two tiers */
      [0, 1, 2, 3, 4, 5, 6, 7].forEach(function (k) {
        if (k === 0) return;
        flat(faceAt(8.1, 6.9, 8.2, 4.4) + 0.05, 4.8, k, k % 2 ? 0.8 : 1.3, 1.9, F.pick([0x8fd6b0, 0xc9a227, 0x6b3fa0]));
      });
      [0, 2, 4, 6].forEach(function (k) {
        flat(faceAt(6.6, 5.4, 6.3, 2.8) + 0.05, 11.6, k, 1.2, 1.7, F.pick([0x8fd6b0, 0xc9a227]));
      });
      /* herb balcony ring on the upper drum */
      const b0 = faceAt(6.6, 5.4, 6.3, 1.0);
      [0, 2, 4, 6].forEach(function (k) {
        const th = k * Math.PI / 4, sx = Math.sin(th), sz = Math.cos(th);
        F.box(sx * (b0 + 0.8), 10.6, sz * (b0 + 0.8), 4.4, 0.28, 1.6, th, shade(c, -0.2), 'stone');
        F.box(sx * (b0 + 1.5), 10.88, sz * (b0 + 1.5), 4.4, 0.7, 0.16, th, timber, 'wood');
        F.beam(sx * b0, 10.6, sz * b0, sx * (b0 + 1.4), 9.6, sz * (b0 + 1.4), 0.3, 0.3, timber, 'wood');
        F.box(sx * (b0 + 1.0), 10.88, sz * (b0 + 1.0), 1.1, 0.55, 0.55, th, 0x6b4a2a, 'wood');
        F.blob(sx * (b0 + 1.0), 11.7, sz * (b0 + 1.0), 0.55, 0.7, th, 0x556b2f, 'leafy');
      });
      /* chimney/condenser stack and a weather vane */
      F.cyl(-3.4, 16.0, -3.4, 0.5, 4.2, 0, shade(c, -0.22), 'stone');
      F.cyl(-3.4, 20.2, -3.4, 0.62, 0.4, 0, 0x2a241e, 'metal');
      F.rod(0, 20.9, 0, 0, 22.4, 0, 0.07, 0x3a2f22, 'metal');
      F.box(0.5, 21.6, 0, 1.2, 0.7, 0.08, 0, 0xd0a53c, 'metal');

    } else {
      /* Warrior: tallest, blockiest hlaalu massing, banners, shield boards */
      const c = F.pick([0x8c8579, 0x958e80]), cornice = shade(c, -0.13);
      F.box(0, 0, 0, 22.8, 0.6, 18.8, 0, shade(c, -0.26), 'stone');
      F.box(0, 0.6, 0, 22, 12, 18, 0, c, 'stone');
      F.box(0, 6.2, 0, 22.25, 0.26, 18.25, 0, shade(c, -0.06), 'stone');
      F.box(0, 12.2, 0, 22.35, 0.35, 18.35, 0, cornice, 'stone');
      F.box(0, 12.55, 0, 18, 6.5, 15, 0, shade(c, 0.03), 'stone');
      F.box(0, 19.05, 0, 18.35, 0.35, 15.35, 0, cornice, 'stone');
      F.box(0, 19.4, 0, 15, 0.8, 12.5, 0, cornice, 'stone');
      /* gate */
      F.box(0, 0.6, 9.1, 4.6, 5.0, 0.5, 0, shade(c, -0.2), 'stone');
      [-1, 1].forEach(function (s) {
        F.box(s * 1.05, 0.6, 9.35, 1.8, 3.9, 0.28, 0, doorC, 'wood');
      });
      F.box(0, 5.6, 9.15, 5.2, 0.45, 0.85, 0, cornice, 'stone');
      [0, 1].forEach(function (i) {
        F.box(0, i * 0.3, 9.7 + (1 - i) * 0.5, 5.4 - i * 0.6, 0.3, 0.9, 0, shade(c, -0.24), 'stone');
      });
      F.rod(-2.6, 0.6, 9.4, -2.6, 6.2, 9.4, 0.13, 0x5a4028, 'wood');
      F.rod(2.6, 0.6, 9.4, 2.6, 6.2, 9.4, 0.13, 0x5a4028, 'wood');
      [-1, 1].forEach(function (s) {
        F.box(s * 2.6, 3.6, 9.75, 0.1, 2.4, 1.2, 0, s < 0 ? 0xa8241c : 0x2f5a86, 'cloth');
        F.rod(s * 7.6, 6.6, 9.15, s * 7.6, 6.6, 10.0, 0.08, 0x3a2f22, 'metal');
        F.ball(s * 7.6, 6.15, 10.0, 0.28, glow, 'glow');
      });
      /* shield boards along the string course, all four sides */
      [-8, -4, 0, 4, 8].forEach(function (px) {
        F.cyl(px, 7.2, 9.2, 0.75, 0.2, 0, F.pick([0x8a7a5a, 0x7a4a3a, 0x4a5a6a]), 'metal');
        F.cyl(px, 7.2, -9.2, 0.7, 0.2, 0, F.pick([0x8a7a5a, 0x7a4a3a, 0x4a5a6a]), 'metal');
      });
      windowRow(9.05, 8.8, 3, 7, c, true);
      windowRow(9.05, 15.0, 3, 6, c, true);
      windowRow(-9.05, 3.2, 4, 8, c, true);
      windowRow(-9.05, 8.8, 4, 8, c, true);
      windowRow(-9.05, 15.0, 3, 6, c, false);
      windowCol(11.05, 3.2, 3, 6, c, true);
      windowCol(11.05, 8.8, 3, 6, c, true);
      windowCol(11.05, 15.0, 2, 5, c, false);
      windowCol(-11.05, 3.2, 3, 6, c, true);
      windowCol(-11.05, 8.8, 3, 6, c, true);
      windowCol(-11.05, 15.0, 2, 5, c, false);
      /* roof watch post + masts */
      F.box(-5.0, 20.2, -4.0, 2.6, 2.2, 2.6, 0, shade(c, 0.05), 'stone');
      F.box(-5.0, 22.4, -4.0, 3.0, 0.4, 3.0, 0, cornice, 'stone');
      [[-1, 1], [1, 1], [-1, -1], [1, -1]].forEach(function (p) {
        F.box(p[0] * 7.0, 20.2, p[1] * 5.8, 0.9, 1.1, 0.9, 0, cornice, 'stone');
      });
      /* external stair to a first-floor door on the right flank */
      if (typeof window !== 'undefined' && window.KWALK_REC) { const c = Math.cos(F.ry), s = Math.sin(F.ry), P = (x, y, z) => [F.x + x * c + z * s, F.z - x * s + z * c, F.y + y]; window.KWALK_REC.push({ kind: 'stair', a: P(11.4, 0.6, 6.05), b: P(11.4, 6.62, -3.0), w: 2.0 }); }   /* a walk record (the Voth city's stairs are navigable) */
      for (let i = 0; i < 7; i++) {
        F.box(11.4, 0.6 + i * 0.86, 5.4 - i * 1.25, 2.0, 0.86, 1.3, 0, shade(c, -0.14), 'stone');
      }
      F.box(11.05, 6.6, -3.6, 0.3, 2.6, 1.6, 0, doorC, 'wood');
    }
  }
});

ASSET({
  key: 'voth_bldg_palace', name: 'Palace', culture: 'voth', family: 'civic', types: ['civic', 'dwelling-single'],
  districts: ['canton'], wealth: [1, 1], w: 60, d: 62, h: 58, variants: 1,
  build: function (F) {
    const gilt = 0xd0a53c, basalt = 0x2b2a28, stone = 0x9d9484, glow = 0xffcf87;
    const tiers = [
      { r0: 30, r1: 24, h: 14 },
      { r0: 24, r1: 19.2, h: 11 },
      { r0: 19.2, r1: 15.4, h: 9 },
      { r0: 15.4, r1: 12.3, h: 7 },
      { r0: 12.3, r1: 9.8, h: 6 }
    ];
    /* a sides:4 tier's face sits at z = r0 at its base and z = r1 at its top, so
       anything applied to it has to be built as a battered (sloping) member. */
    function batten(t, y0, side, off, u0, u1, ww, th, col, fam) {
      const z0 = t.r0 + (t.r1 - t.r0) * u0, z1 = t.r0 + (t.r1 - t.r0) * u1;
      const ya = y0 + t.h * u0, yb = y0 + t.h * u1;
      if (side === 0) F.beam(off, ya, z0, off, yb, z1, ww, th, col, fam);
      else if (side === 1) F.beam(off, ya, -z0, off, yb, -z1, ww, th, col, fam);
      else if (side === 2) F.beam(z0, ya, off, z1, yb, off, th, ww, col, fam);
      else F.beam(-z0, ya, off, -z1, yb, off, th, ww, col, fam);
    }

    let y = 0;
    tiers.forEach(function (t, i) {
      F.frustum(0, y, 0, t.r0, t.r1, t.h, 0, shade(stone, -i * 0.02), 'stone', 4);
      /* battered pilasters and dark niches, on all four elevations */
      if (i < 3) {
        const spread = t.r1 * 0.62, n = i === 0 ? 3 : 2;
        for (let s = 0; s < 4; s++) {
          for (let k = 0; k < n; k++) {
            const off = n === 1 ? 0 : -spread + 2 * spread * (k / (n - 1));
            batten(t, y, s, off, 0.06, 0.94, 2.0, 0.55, shade(stone, 0.05), 'stone');
            batten(t, y, s, off, 0.2, 0.78, 1.1, 0.9, basalt, 'stone');
          }
        }
      }
      y += t.h;
      /* gilt cornice: the tier top really is 2*r1 across, and it has to oversail
         the tier above (whose base is also 2*r1) far enough to carry the finials */
      F.box(0, y - 0.45, 0, t.r1 * 2 + 2.4, 0.6, t.r1 * 2 + 2.4, 0, gilt, 'metal');
      F.box(0, y - 0.95, 0, t.r1 * 2 + 1.4, 0.5, t.r1 * 2 + 1.4, 0, shade(stone, -0.18), 'stone');
      if (i < 3) {
        /* corner finials stand on the ledge just outside the tier above */
        [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (p) {
          F.cone(p[0] * (t.r1 + 0.6), y + 0.15, p[1] * (t.r1 + 0.6), 0.6, 2.4, 0, basalt, 'stone');
        });
      }
    });

    /* monumental gate: a projecting pylon on the bottom tier's front face, which
       now stands at z = 30, not the old sqrt(2)-shrunk 21.2 */
    const gz = tiers[0].r0;
    F.box(0, 0, gz - 4.6, 15, 12, 9.2, 0, shade(stone, 0.04), 'stone');
    F.box(0, 11.6, gz - 4.6, 15.8, 0.7, 10.0, 0, gilt, 'metal');
    F.box(0, 0, gz - 0.5, 8.4, 10, 1.4, 0, 0x1c1a16, 'stone');
    F.box(0, 10.0, gz - 0.45, 9.6, 0.7, 1.6, 0, gilt, 'metal');
    [-1, 1].forEach(function (s) {
      F.cyl(s * 5.6, 0, gz + 0.1, 0.85, 10.6, 0, basalt, 'stone');
      F.box(s * 5.6, 10.6, gz + 0.1, 2.2, 0.6, 2.2, 0, gilt, 'metal');
      F.cyl(s * 8.4, 0, gz + 0.8, 0.7, 2.6, 0, basalt, 'stone');
      F.ball(s * 8.4, 2.9, gz + 0.8, 0.55, glow, 'glow');
    });
    [0, 1, 2].forEach(function (i) {
      F.box(0, i * 0.4, gz + 0.5 + (2 - i) * 0.55, 16 - i * 1.6, 0.4, 0.7, 0, shade(stone, -0.18), 'stone');
    });

    /* crown: drum + gilt dome, 4 corner cupolas, spike finial */
    F.cyl(0, y, 0, 8, 3, 0, stone, 'stone');
    for (let i = 0; i < 12; i++) {
      const a = i / 12 * TAU;
      F.box(Math.sin(a) * 8, y, Math.cos(a) * 8, 0.45, 3, 0.45, a, shade(stone, -0.16), 'stone');
    }
    F.dome(0, y + 3, 0, 8, 6, 0, gilt, 'dome');
    F.ball(0, y + 9.3, 0, 0.35, gilt, 'metal');
    F.cone(0, y + 9.3, 0, 0.8, 1.8, 0, gilt, 'metal');
    [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (p) {
      const cx = p[0] * 11, cz = p[1] * 11;
      F.cyl(cx, y, cz, 1.6, 2, 0, shade(stone, -0.05), 'stone');
      F.dome(cx, y + 2, cz, 1.6, 1.6, 0, gilt, 'dome');
      F.ball(cx, y + 3.8, cz, 0.28, gilt, 'metal');
      F.rod(p[0] * 7.6, y, p[1] * 7.6, p[0] * 7.6, y + 6.5, p[1] * 7.6, 0.12, basalt, 'metal');
      F.box(p[0] * 7.6, y + 3.4, p[1] * 7.6 + 0.4, 0.1, 2.6, 1.4, 0, 0xa8241c, 'cloth');
    });
  }
});

ASSET({
  key: 'voth_bldg_temple', name: 'Temple', culture: 'voth', family: 'religious', types: ['religious'],
  districts: ['canton'], wealth: [1, 1], w: 58, d: 60, h: 59, variants: 1,
  build: function (F) {
    const gold = 0xc9a227, stone = 0x9a8f78;
    const redA = 0xa8241c, redB = 0x4a0e0a, glow = 0xffb066;
    const tiers = [
      { r0: 29, r1: 23, h: 13 },
      { r0: 23, r1: 18.4, h: 10.5 },
      { r0: 18.4, r1: 14.7, h: 8.5 },
      { r0: 14.7, r1: 11.8, h: 7 },
      { r0: 11.8, r1: 9.4, h: 6 }
    ];
    function batten(t, y0, side, off, u0, u1, ww, th, col, fam) {
      const z0 = t.r0 + (t.r1 - t.r0) * u0, z1 = t.r0 + (t.r1 - t.r0) * u1;
      const ya = y0 + t.h * u0, yb = y0 + t.h * u1;
      if (side === 0) F.beam(off, ya, z0, off, yb, z1, ww, th, col, fam);
      else if (side === 1) F.beam(off, ya, -z0, off, yb, -z1, ww, th, col, fam);
      else if (side === 2) F.beam(z0, ya, off, z1, yb, off, th, ww, col, fam);
      else F.beam(-z0, ya, off, -z1, yb, off, th, ww, col, fam);
    }

    let y = 0;
    tiers.forEach(function (t, i) {
      F.frustum(0, y, 0, t.r0, t.r1, t.h, 0, shade(stone, -i * 0.02), 'stone', 4);
      if (i < 3) {
        const spread = t.r1 * 0.6, n = i === 0 ? 3 : 2;
        for (let s = 0; s < 4; s++) {
          for (let k = 0; k < n; k++) {
            const off = n === 1 ? 0 : -spread + 2 * spread * (k / (n - 1));
            batten(t, y, s, off, 0.05, 0.95, 1.9, 0.5, shade(stone, 0.06), 'stone');
            batten(t, y, s, off, 0.22, 0.8, 1.0, 0.85, i % 2 ? redB : 0x2a0808, 'stone');
          }
        }
      }
      y += t.h;
      /* gold band across the real 2*r1 tier top, oversailing the tier above */
      F.box(0, y - 0.4, 0, t.r1 * 2 + 2.4, 0.5, t.r1 * 2 + 2.4, 0, gold, 'metal');
      F.box(0, y - 0.85, 0, t.r1 * 2 + 1.4, 0.45, t.r1 * 2 + 1.4, 0, shade(stone, -0.2), 'stone');
      if (i < 4) {
        [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (p, ci) {
          F.cone(p[0] * (t.r1 + 0.6), y + 0.1, p[1] * (t.r1 + 0.6), 0.65, 2.6, 0,
            (ci + i) % 2 === 0 ? redA : redB, 'roof');
        });
      }
    });

    /* the shrine gate: the bottom tier's face is at z = 29 */
    const gz = tiers[0].r0;
    F.box(0, 0, gz - 4.2, 13.5, 11, 8.4, 0, shade(stone, 0.04), 'stone');
    F.box(0, 10.6, gz - 4.2, 14.3, 0.6, 9.2, 0, gold, 'metal');
    F.box(0, 0, gz - 0.5, 7.6, 9.2, 1.4, 0, 0x2a0808, 'stone');
    F.box(0, 9.2, gz - 0.45, 8.8, 0.65, 1.6, 0, gold, 'metal');
    [-1, 1].forEach(function (s) {
      F.cyl(s * 5.1, 0, gz + 0.1, 0.8, 9.8, 0, shade(stone, -0.22), 'stone');
      F.box(s * 5.1, 9.8, gz + 0.1, 2.0, 0.55, 2.0, 0, gold, 'metal');
      F.cyl(s * 7.8, 0, gz + 0.7, 0.75, 2.2, 0, 0x2a0808, 'stone');
      F.blob(s * 7.8, 2.9, gz + 0.7, 0.7, 1.0, 0, glow, 'glow');
      F.rod(s * 6.4, 11.2, gz - 4.2, s * 6.4, 17.4, gz - 4.2, 0.14, 0x2a0808, 'metal');
      F.box(s * 6.4, 13.2, gz - 3.8, 0.1, 3.2, 1.5, 0, redA, 'cloth');
    });
    [0, 1, 2].forEach(function (i) {
      F.box(0, i * 0.38, gz + 0.5 + (2 - i) * 0.52, 14.5 - i * 1.5, 0.38, 0.66, 0, shade(stone, -0.2), 'stone');
    });

    /* 4 corner spires at roof level, gold tips */
    [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (p) {
      const cx = p[0] * 8, cz = p[1] * 8;
      F.frustum(cx, y, cz, 1.4, 0.7, 6, 0, stone, 'stone', 6);
      F.cone(cx, y + 6, cz, 0.7, 1.6, 0, gold, 'metal');
    });
    /* crown: ribbed gold dome */
    F.cyl(0, y, 0, 7, 3, 0, stone, 'stone');
    for (let i = 0; i < 12; i++) {
      const a = i / 12 * TAU;
      F.box(Math.sin(a) * 7, y, Math.cos(a) * 7, 0.4, 3, 0.4, a, shade(stone, -0.18), 'stone');
    }
    F.dome(0, y + 3, 0, 7, 8, 0, gold, 'dome');
    for (let i = 0; i < 6; i++) {
      const a = i / 6 * TAU;
      F.cone(Math.cos(a) * 5, y + 4, Math.sin(a) * 5, 1, 4.5, 0, shade(gold, -0.08), 'metal');
    }
    F.ball(0, y + 11.2, 0, 0.4, gold, 'metal');
    F.cone(0, y + 11.2, 0, 0.9, 2.2, 0, gold, 'metal');
  }
});

ASSET({
  key: 'voth_bldg_arena', name: 'Arena', culture: 'voth', family: 'civic', types: ['civic'],
  districts: ['canton'], wealth: [0.5, 1], w: 77, d: 77, h: 17, variants: 1,
  build: function (F) {
    const stone = 0x958c78, doorC = 0x1c1a16;
    /* the stands: a bowl, low at the sand and rising outwards (ASSET-PACK-NOTES.md idea 34; tools/check_sightlines.py).
       Until 2026-12-16 the four tiers stepped INWARDS as they rose (the innermost 22 m high), and from 287 of 297 places
       the ring in front hid the sand. Row k is a ring of solid blocks from the ground to its seat, 0.9 m deep and 0.45 m
       higher than the row in front (a 27 degree rake: every eye clears the row ahead), the first behind a 1.6 m podium
       wall. A block is tangent to its circle and as wide as the chord at the row's OUTER edge, so neighbours meet there and
       overlap inside it: no wedge gaps between blocks. */
    const R0 = 13.6, ROW_D = 0.9, ROW_RISE = 0.45, ROWS = 21, PODIUM = 1.6;
    const rowTop = function (k) { return PODIUM + k * ROW_RISE; };
    const ringOf = function (rIn, rOut, y, h, col, step) {
      const segs = Math.max(12, Math.ceil(2 * Math.PI * rOut / step));
      const rm = (rIn + rOut) / 2, w = 2 * rOut * Math.tan(Math.PI / segs);
      for (let i = 0; i < segs; i++) {
        const a = i / segs * TAU;
        F.box(Math.cos(a) * rm, y, Math.sin(a) * rm, w, h, rOut - rIn, -(a + Math.PI / 2), col, 'stone');
      }
    };
    for (let k = 0; k < ROWS; k++) {
      const r0 = R0 + k * ROW_D;
      ringOf(r0, r0 + ROW_D, 0, rowTop(k), stone, 3.2);
    }
    const rWall = R0 + ROWS * ROW_D, topY = rowTop(ROWS - 1), walkY = topY + ROW_RISE;
    /* walking in (2026-12-16): four stairs climb the outside of the wall, each starting beside an entry pavilion, to a
       promenade on the wall's top one row-step over the top row; eight aisles go down the rows with a half-step in each
       (0.225 m), and the rows themselves are 0.45 m steps. Every place is reached from the street (tools/check_sightlines.py
       walks it: 0.45 m steps, 1.7 m of headroom). */
    const STAIR_R0 = rWall + 1.53, STAIR_R1 = rWall + 3.1, ST_RISE = 0.2, ST_GO = 0.25;
    const stN = Math.ceil(walkY / ST_RISE), stRise = walkY / stN, stRm = (STAIR_R0 + STAIR_R1) / 2;
    const stDa = ST_GO / stRm, stA0 = 7.6 / 180 * Math.PI, stSpan = stN * stDa;
    const pavA = [0, 1, 2, 3].map(function (q) { return q / 4 * TAU + Math.PI / 2; });
    const stairs = pavA.map(function (a) { return [a + stA0, a + stA0 + stSpan]; });
    const angIn = function (a, lo, hi, pad) {
      const d = ((a - lo) % TAU + TAU) % TAU;
      return d >= -pad && d <= hi - lo + pad || d >= TAU - pad;
    };
    stairs.forEach(function (st) {
      for (let i = 0; i < stN; i++) {
        const a = st[0] + (i + 0.5) * stDa;
        F.box(Math.cos(a) * stRm, 0, Math.sin(a) * stRm, ST_GO * 1.04 * STAIR_R1 / stRm, stRise * (i + 1),
          STAIR_R1 - STAIR_R0, -(a + Math.PI / 2), stone, 'stone');
      }
    });
    /* the wall: solid to the promenade, a parapet round its outer edge, opened where each stair arrives */
    ringOf(rWall, rWall + 1.5, 0, walkY, stone, 3.2);
    {
      const pr0 = rWall + 1.2, pr1 = rWall + 1.5, segsP = Math.ceil(2 * Math.PI * pr1 / 1.6);
      const w = 2 * pr1 * Math.tan(Math.PI / segsP);
      for (let i = 0; i < segsP; i++) {
        const a = i / segsP * TAU;
        if (stairs.some(function (st) { return angIn(a, st[1] - 1.9 / stRm, st[1], 0.6 / pr1); })) continue;
        F.box(Math.cos(a) * (pr0 + pr1) / 2, walkY, Math.sin(a) * (pr0 + pr1) / 2, w, 1.1, pr1 - pr0, -(a + Math.PI / 2), stone, 'stone');
      }
    }
    /* the aisles: a half-step on the back of every row (and of the top row, up to the promenade), 1.2 m wide, under each
       stair's head and midway between */
    for (let q = 0; q < 8; q++) {
      const a = pavA[0] + stA0 + stSpan + q / 8 * TAU;
      for (let k = 1; k <= ROWS; k++) {
        const r0 = R0 + k * ROW_D;
        F.box(Math.cos(a) * (r0 - ROW_D / 4), 0, Math.sin(a) * (r0 - ROW_D / 4), 1.2, rowTop(k - 1) + ROW_RISE / 2,
          ROW_D / 2, -(a + Math.PI / 2), stone, 'stone');
      }
    }
    /* the arcade doors round the wall's foot (none where a stair climbs), and flags on the parapet */
    const segs = 13;
    for (let i = 0; i < segs; i++) {
      const a = i / segs * TAU;
      const boxW = (2 * Math.PI * (rWall + 1.5) / segs) * 0.92;
      if (i % 2 === 0 && !stairs.some(function (st) { return angIn(a, st[0], st[1], boxW * 0.21 / rWall + 0.02); })) {
        F.box(Math.cos(a) * (rWall + 1.6), 0, Math.sin(a) * (rWall + 1.6),
          boxW * 0.42, 3.4, 0.4, -(a + Math.PI / 2), doorC, 'stone');
      }
      if (i % 2 === 1) {
        const fr = rWall + 1.35;
        F.rod(Math.cos(a) * fr, walkY + 1.1, Math.sin(a) * fr,
          Math.cos(a) * fr, walkY + 6.3, Math.sin(a) * fr, 0.14, 0x3a2f22, 'metal');
        F.box(Math.cos(a) * fr, walkY + 2.7, Math.sin(a) * fr + 0.35,
          0.1, 3.0, 1.5, -(a + Math.PI / 2), F.pick([0xa8241c, 0x2f5a86, 0xc9a227]), 'cloth');
      }
    }
    /* sand, and the ring markings you can only see from above or from the stands */
    F.cyl(0, 0, 0, 13.5, 0.25, 0, 0x9a8f74, 'stone');
    F.cyl(0, 0.25, 0, 4.0, 0.08, 0, shade(0x9a8f74, -0.14), 'stone');
    for (let i = 0; i < 8; i++) {
      const a = i / 8 * TAU;
      F.box(Math.cos(a) * 9, 0.25, Math.sin(a) * 9, 3.4, 0.1, 0.5, -(a + Math.PI / 2),
        shade(0x9a8f74, -0.2), 'stone');
    }
    /* four entry pavilions on the cardinals, tangent to the ring */
    [0, 1, 2, 3].forEach(function (q) {
      const a = q / 4 * TAU + Math.PI / 2;
      const rx = Math.cos(a) * 35.5, rz = Math.sin(a) * 35.5;
      const rc = F.pick([0x8c8579, 0x958e80]);
      const ar = -(a + Math.PI / 2);
      F.box(rx, 0, rz, 8.5, 6.5, 5, ar, rc, 'stone');
      F.box(rx, 6.2, rz, 8.9, 0.35, 5.4, ar, shade(rc, -0.13), 'stone');
      F.pyrRoof(rx, 6.55, rz, 9.2, 2.2, 5.6, ar, 0xb35a3a, 'roof');
      F.box(Math.cos(a) * 37.8, 0, Math.sin(a) * 37.8, 3.2, 4.4, 0.4, ar, doorC, 'stone');
      [-1, 1].forEach(function (s) {
        const ox = Math.cos(a) * 37.5 - Math.sin(a) * s * 2.6;
        const oz = Math.sin(a) * 37.5 + Math.cos(a) * s * 2.6;
        F.cyl(ox, 0, oz, 0.45, 5.2, 0, shade(rc, -0.12), 'stone');
        F.ball(ox, 5.9, oz, 0.42, 0xffb066, 'glow');
      });
    });
  }
});

ASSET({
  key: 'voth_bldg_warehouse', name: 'Warehouse', culture: 'voth', family: 'industrial', types: ['industry', 'market'],
  districts: ['harbour', 'market'], wealth: [0.2, 0.6], w: 16, d: 13.5, h: 10, variants: 1,
  build: function (F) {
    const c = 0x7a7062, cornice = shade(c, -0.18), roofC = 0x5a5248;
    const dark = shade(c, -0.32), timber = 0x4a3a28, doorC = 0x201d18;
    const poor = F.wealth < 0.35;
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s, trim) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, doorC, 'wood');
      if (trim) {
        F.box(cx + n[0] * 0.14, cy - 0.24, cz + n[1] * 0.14,
          flat ? ww + 0.5 : 0.8, 0.24, flat ? 0.8 : ww + 0.5, 0, dark, 'stone');
        F.box(cx + n[0] * 0.08, cy + wh * 0.5, cz + n[1] * 0.08,
          flat ? ww : 0.36, 0.1, flat ? 0.36 : ww, 0, dark, 'metal');
      }
    }

    /* plinth, body, string course, eaves */
    F.box(0, 0, 0, 14.8, 0.6, 10.8, 0, dark, 'stone');
    F.box(0, 0.6, 0, 14, 6.2, 10, 0, c, 'stone');
    F.box(0, 3.7, 0, 14.25, 0.26, 10.25, 0, shade(c, 0.06), 'stone');
    F.box(0, 6.5, 0, 14.6, 0.38, 10.6, 0, cornice, 'stone');
    F.pyrRoof(0, 6.88, 0, 15.2, 2.9, 11.2, 0, roofC, 'roof');
    F.box(0, 9.2, 0, 1.5, 0.55, 1.5, 0, shade(roofC, -0.2), 'stone');

    /* pilaster buttresses so the flanks and the back are not blank */
    [-5.6, 5.6].forEach(function (px) {
      F.box(px, 0.6, 5.15, 1.0, 5.8, 0.45, 0, shade(c, -0.09), 'stone');
    });
    [-4.4, 0, 4.4].forEach(function (px) {
      F.box(px, 0.6, -5.15, 1.0, 5.8, 0.45, 0, shade(c, -0.09), 'stone');
    });
    [-3.0, 3.0].forEach(function (pz) {
      [-1, 1].forEach(function (s) {
        F.box(s * 7.15, 0.6, pz, 0.45, 5.8, 1.0, 0, shade(c, -0.09), 'stone');
      });
    });

    /* cargo doors */
    F.box(0, 0.6, 5.1, 5.4, 4.8, 0.5, 0, dark, 'stone');
    [-1, 1].forEach(function (s) {
      F.box(s * 1.2, 0.6, 5.38, 2.2, 4.0, 0.26, 0, doorC, 'wood');
      [1.2, 3.2].forEach(function (hy) {
        F.box(s * 1.2, hy, 5.54, 2.2, 0.16, 0.1, 0, 0x5a5a5e, 'metal');
      });
    });
    F.box(0, 5.4, 5.15, 6.0, 0.45, 0.9, 0, cornice, 'stone');
    /* awning on props over the doors */
    F.box(0, 5.0, 5.95, 5.8, 0.18, 1.7, 0, 0x6b4a2a, 'wood');
    [-2.5, 2.5].forEach(function (px) {
      F.rod(px, 0.6, 6.7, px, 5.0, 6.7, 0.13, timber, 'wood');
    });

    /* loading hatch + hoist beam through the roof slope */
    F.box(0, 6.9, 4.4, 2.6, 2.4, 0.4, 0, dark, 'stone');
    F.box(0, 6.9, 4.62, 2.0, 2.0, 0.24, 0, doorC, 'wood');
    F.beam(0, 7.6, 3.4, 0, 7.6, 6.5, 0.4, 0.55, timber, 'wood');
    F.ball(0, 7.4, 6.4, 0.32, 0x5a5a5e, 'metal');
    F.rod(0, 7.35, 6.4, 0, 3.4, 6.4, 0.05, 0x6b5a3a, 'rope');
    F.box(0, 2.3, 6.4, 1.1, 1.1, 1.1, 0.25, shade(timber, 0.12), 'wood');

    /* barred windows on the flanks and the back, shuttered on the weather side */
    [-2.6, 2.6].forEach(function (pz) {
      W(7.2, 4.6, pz, 1.1, 1.4, 2, true);
      W(-7.2, 4.6, pz, 1.1, 1.4, 3, true);
    });
    [-4.2, 0, 4.2].forEach(function (px) {
      W(px, 4.6, -5.1, 1.1, 1.4, 1, true);
    });
    [-1, 1].forEach(function (s) {
      F.box(-7.35, 4.6, s * 1.05 - 2.6, 0.14, 1.4, 0.5, 0, 0x5a4028, 'wood');
    });

    /* rainwater goods, guild plaque, roof vent */
    F.rod(7.05, 0.6, 5.0, 7.05, 6.5, 5.0, 0.13, dark, 'metal');
    F.box(7.05, 6.3, 5.0, 0.5, 0.45, 0.5, 0, dark, 'metal');
    F.box(0, 5.85, 5.18, 1.7, 0.85, 0.12, 0, poor ? 0x8a7a5a : 0xb08d3c, 'metal');
    F.box(-3.6, 8.0, 1.6, 1.0, 0.8, 1.0, 0, shade(roofC, -0.15), 'wood');

    /* quayside clutter: crates, barrels, bollards with a rope run */
    F.box(-6.6, 0, 5.9, 1.5, 1.4, 1.4, 0.22, shade(timber, 0.12), 'wood');
    F.box(-5.9, 1.4, 6.1, 1.2, 1.1, 1.2, -0.15, shade(timber, 0.05), 'wood');
    F.box(-7.4, 0, 3.9, 1.3, 1.2, 1.3, -0.3, shade(timber, 0.08), 'wood');
    [5.6, 7.0].forEach(function (px) {
      F.cyl(px, 0, -5.9, 0.62, 1.4, 0, 0x5a4a34, 'wood');
      F.cyl(px, 1.4, -5.9, 0.64, 0.1, 0, 0x3a3128, 'metal');
    });
    [-4.6, 4.6].forEach(function (px) {
      F.cyl(px, 0, 6.6, 0.32, 1.1, 0, timber, 'wood');
      F.ball(px, 1.15, 6.6, 0.34, shade(timber, -0.1), 'wood');
    });
    F.rod(-4.6, 1.0, 6.6, 4.6, 0.55, 6.6, 0.06, 0x6b5a3a, 'rope');
  }
});

ASSET({
  key: 'voth_bldg_customs_house', name: 'Customs House', culture: 'voth', family: 'civic', types: ['civic', 'market', 'infrastructure'],
  districts: ['harbour'], wealth: [0.6, 0.9], w: 21.5, d: 20, h: 15.5, variants: 1,
  build: function (F) {
    F.shift(0, -1.37); /* centre the footprint on the origin (verify.py declared-size) */
    const c = F.pick([0x8c8579, 0x958e80, 0x8b8069]), cornice = shade(c, -0.13);
    const doorC = 0x1c1a16, timber = 0x4a3a28, glow = 0xffcf87;
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s, trim, shut) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, doorC, 'wood');
      if (trim) {
        F.box(cx + n[0] * 0.14, cy - 0.26, cz + n[1] * 0.14,
          flat ? ww + 0.6 : 0.85, 0.26, flat ? 0.85 : ww + 0.6, 0, shade(c, -0.24), 'stone');
        F.box(cx + n[0] * 0.08, cy + wh, cz + n[1] * 0.08,
          flat ? ww + 0.6 : 0.7, 0.22, flat ? 0.7 : ww + 0.6, 0, shade(c, -0.24), 'stone');
      }
      if (shut) {
        for (let k = -1; k <= 1; k += 2) {
          F.box(cx + (flat ? k * (ww / 2 + 0.25) : n[0] * 0.16), cy,
            cz + (flat ? n[1] * 0.16 : k * (ww / 2 + 0.25)),
            flat ? 0.46 : 0.16, wh, flat ? 0.16 : 0.46, 0, 0x46603f, 'wood');
        }
      }
    }

    F.box(0, 0, 0, 20.8, 0.6, 16.8, 0, shade(c, -0.26), 'stone');
    F.box(0, 0.6, 0, 20, 8, 16, 0, c, 'stone');
    F.box(0, 4.2, 0, 20.3, 0.35, 16.3, 0, cornice, 'stone');
    F.box(0, 8.2, 0, 20.4, 0.4, 16.4, 0, cornice, 'stone');
    F.box(0, 8.6, 0, 19.2, 0.5, 15.2, 0, shade(c, -0.05), 'stone');
    /* quoins on all four corners */
    [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (p) {
      F.box(p[0] * 9.85, 0.6, p[1] * 7.85, 1.3, 7.6, 1.3, 0, shade(c, 0.07), 'stone');
    });

    /* pedimented entrance porch, off-centre to the left as before */
    F.box(-4, 0.6, 8.15, 4.6, 6.2, 0.5, 0, shade(c, -0.18), 'stone');
    F.box(-4, 0.6, 8.35, 1.8, 2.8, 0.3, 0, doorC, 'wood');
    F.pyrRoof(-4, 8.4, 9.2, 6.4, 1.7, 3.4, 0, cornice, 'roof');
    F.box(-4, 7.9, 9.2, 6.6, 0.5, 3.6, 0, cornice, 'stone');
    [-2.7, -5.3].forEach(function (px) {
      F.cyl(px, 0.6, 9.9, 0.4, 7.3, 0, shade(c, -0.1), 'stone');
      F.box(px, 0.3, 9.9, 1.1, 0.45, 1.1, 0, shade(c, -0.2), 'stone');
      F.box(px, 7.9, 9.9, 1.0, 0.35, 1.0, 0, cornice, 'stone');
    });
    [0, 1].forEach(function (i) {
      F.box(-4, i * 0.3, 10.9 - i * 0.45, 6.6 - i * 0.7, 0.3, 0.9, 0, shade(c, -0.24), 'stone');
    });
    F.rod(-7.6, 5.4, 8.25, -7.6, 5.4, 9.1, 0.08, 0x3a2f22, 'metal');
    F.ball(-7.6, 5.05, 9.1, 0.28, glow, 'glow');
    F.box(-0.2, 3.4, 8.25, 2.2, 1.5, 0.14, 0, 0xb08d3c, 'metal');

    /* lantern cupola */
    F.cyl(2, 8.6, 0, 1.9, 2.4, 0, shade(c, 0.03), 'stone');
    for (let i = 0; i < 6; i++) {
      const a = i / 6 * TAU;
      F.box(2 + Math.sin(a) * 1.9, 8.6, Math.cos(a) * 1.9, 0.3, 2.4, 0.3, a, shade(c, -0.16), 'stone');
    }
    F.cyl(2, 11.0, 0, 1.5, 1.4, 0, 0xffcf87, 'glass');
    F.cone(2, 12.4, 0, 1.6, 2.0, 0, shade(c, -0.18), 'roof');
    F.ball(2, 14.4, 0, 0.3, 0xd0a53c, 'metal');
    F.rod(2, 14.4, 0, 2, 15.6, 0, 0.06, 0x3a2f22, 'metal');

    /* windows on every elevation */
    [-6.8, 0.6, 6.8].forEach(function (px) {
      if (px < -3) return;
      W(px, 1.9, 8.05, 1.3, 1.7, 0, true, true);
    });
    [-6.8, -2.2, 2.2, 6.8].forEach(function (px) {
      W(px, 5.6, 8.05, 1.2, 1.6, 0, true, false);
      W(px, 1.9, -8.05, 1.2, 1.6, 1, true, false);
    });
    [-4.6, 4.6].forEach(function (pz) {
      W(10.05, 1.9, pz, 1.2, 1.6, 2, true, false);
      W(10.05, 5.6, pz, 1.1, 1.5, 2, true, false);
      W(-10.05, 1.9, pz, 1.2, 1.6, 3, true, false);
      W(-10.05, 5.6, pz, 1.1, 1.5, 3, false, false);
    });
    F.box(-10.05, 0.6, 4.6, 0.3, 2.6, 1.6, 0, doorC, 'wood');

    /* quayside: bollards with a rope run, notice board, flag mast */
    [-8.2, -2.4, 3.4].forEach(function (px) {
      F.cyl(px, 0, 9.6, 0.34, 1.2, 0, timber, 'wood');
      F.ball(px, 1.25, 9.6, 0.36, shade(timber, -0.1), 'wood');
    });
    F.rod(-8.2, 1.1, 9.6, -2.4, 0.7, 9.6, 0.06, 0x6b5a3a, 'rope');
    F.rod(-2.4, 0.7, 9.6, 3.4, 1.1, 9.6, 0.06, 0x6b5a3a, 'rope');
    F.rod(6.6, 0, 8.6, 6.6, 2.4, 8.6, 0.12, timber, 'wood');
    F.box(6.6, 1.6, 8.7, 1.6, 1.2, 0.12, 0.2, 0x6b4a2a, 'wood');
    F.rod(8.4, 8.6, -5.2, 8.4, 14.2, -5.2, 0.13, 0x3a2f22, 'metal');
    F.box(8.4, 11.4, -4.8, 0.1, 2.4, 1.4, 0, 0x2f5a86, 'cloth');
    F.box(-8.6, 8.6, -5.6, 1.0, 2.6, 1.0, 0, shade(c, -0.24), 'stone');
    F.box(-8.6, 11.2, -5.6, 1.3, 0.5, 1.3, 0, shade(c, -0.34), 'stone');
  }
});

ASSET({
  key: 'voth_bldg_house_of_healing', name: 'House of Healing', culture: 'voth', family: 'civic', types: ['civic'],
  districts: ['canton'], wealth: [0.6, 0.9], w: 57, d: 61, h: 23, variants: 1,
  build: function (F) {
    const c = F.pick([0x8c8579, 0x958e80]), cornice = shade(c, -0.13);
    const darkTone = shade(0x8a8f92, -0.18), doorC = 0x1c1a16;
    const half = 28, wallD = 8, wallH = 15, innerHalf = half - wallD;

    F.box(0, 0, -(half - wallD / 2), 56, wallH, wallD, 0, c, 'stone');
    F.box(0, wallH / 2 - 0.2, -(half - wallD / 2), 56.3, 0.3, wallD + 0.3, 0, cornice, 'stone');
    [-1, 1].forEach(function (s) {
      F.box(s * (half - wallD / 2), 0, 0, wallD, wallH, 56, 0, c, 'stone');
      F.box(s * (half - wallD / 2), wallH / 2 - 0.2, 0, wallD + 0.3, 0.3, 56.3, 0, cornice, 'stone');
    });
    const gap = 10, segW = (56 - gap) / 2;
    [-1, 1].forEach(function (s) {
      const cx = s * (gap / 2 + segW / 2);
      F.box(cx, 0, half - wallD / 2, segW, wallH, wallD, 0, c, 'stone');
      F.box(cx, wallH / 2 - 0.2, half - wallD / 2, segW + 0.3, 0.3, wallD + 0.3, 0, cornice, 'stone');
    });
    /* gated entrance: recessed opening, flanking columns, entry stair */
    F.box(0, 0, half - wallD / 2, gap + 2, wallH + 2, wallD * 0.6, 0, shade(c, -0.06), 'stone');
    F.box(0, 0, half - 1, gap - 3, 8, 1, 0, doorC, 'stone');
    F.cyl(-gap / 2 - 1.4, 0, half - 1, 0.4, 8.5, 0, shade(c, -0.1), 'stone');
    F.cyl(gap / 2 + 1.4, 0, half - 1, 0.4, 8.5, 0, shade(c, -0.1), 'stone');
    F.box(0, 8.6, half - 1, gap + 1, 0.5, 1.4, 0, cornice, 'stone');
    [-1, 1].forEach(function (s) {
      F.rod(s * (gap / 2 + 3.2), 9.6, half - 0.6, s * (gap / 2 + 3.2), 9.6, half + 0.4, 0.08, 0x3a2f22, 'metal');
      F.ball(s * (gap / 2 + 3.2), 9.25, half + 0.4, 0.3, 0xffcf87, 'glow');
    });
    for (let i = 0; i < 3; i++) {
      F.box(0, i * 0.35, half + 1 + i * 1.2, gap - 1, 0.35, 1.2, 0, shade(c, -0.05), 'stone');
    }
    F.box(0, wallH - 0.3, -(half - wallD / 2), 56.3, 0.5, wallD + 0.3, 0, darkTone, 'roof');

    /* the outer face was a blank 56 m ribbon on three sides — give it a real elevation */
    function outerRow(s, ys, wh) {
      /* s: 0 = +z front, 1 = -z back, 2 = +x, 3 = -x */
      const n = s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0];
      const flat = n[1] !== 0;
      for (let i = 0; i < 5; i++) {
        const u = -20 + i * 10;
        if (s === 0 && Math.abs(u) < 8) continue;
        const px = flat ? u : n[0] * (half + 0.05);
        const pz = flat ? n[1] * (half + 0.05) : u;
        F.box(px, ys, pz, flat ? 1.4 : 0.3, wh, flat ? 0.3 : 1.4, 0, doorC, 'wood');
        F.box(px + n[0] * 0.15, ys - 0.28, pz + n[1] * 0.15,
          flat ? 2.0 : 0.9, 0.28, flat ? 0.9 : 2.0, 0, shade(c, -0.24), 'stone');
      }
    }
    outerRow(0, 3.0, 2.0);
    outerRow(0, 9.5, 1.8);
    outerRow(1, 3.0, 2.0);
    outerRow(1, 9.5, 1.8);
    outerRow(2, 3.0, 2.0);
    outerRow(3, 3.0, 2.0);
    /* buttress pilasters between them, all four sides */
    [-25, -15, 15, 25].forEach(function (u) {
      [[0, 1], [0, -1], [1, 0], [-1, 0]].forEach(function (n) {
        const flat = n[1] !== 0;
        F.box(flat ? u : n[0] * (half + 0.4), 0, flat ? n[1] * (half + 0.4) : u,
          flat ? 1.6 : 0.8, wallH - 1.2, flat ? 0.8 : 1.6, 0, shade(c, 0.05), 'stone');
      });
    });

    /* covered cloister walkway along the inner face of each wall */
    F.box(0, 6, -(innerHalf - 1.5), 52, 3, 3, 0, darkTone, 'roof');
    F.box(0, 6, innerHalf - 1.5, 52, 3, 3, 0, darkTone, 'roof');
    [-1, 1].forEach(function (s) {
      F.box(s * (innerHalf - 1.5), 6, 0, 3, 3, 52, 0, darkTone, 'roof');
    });
    for (let i = 0; i < 5; i++) {
      const u = -16 + i * 8;
      [[0, 1], [0, -1], [1, 0], [-1, 0]].forEach(function (n) {
        const flat = n[1] !== 0;
        F.cyl(flat ? u : n[0] * (innerHalf - 1.5), 0, flat ? n[1] * (innerHalf - 1.5) : u,
          0.32, 6, 0, shade(c, -0.1), 'stone');
      });
    }
    /* corner turrets: a sides:4 frustum of half-width 3 is 6 m across and sits
       squarely on the 8 m thick wall head */
    [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (p) {
      const tx = p[0] * (half - wallD / 2), tz = p[1] * (half - wallD / 2);
      F.frustum(tx, wallH, tz, 3, 2.3, 5, 0, shade(c, -0.05), 'stone', 4);
      F.box(tx, wallH + 4.7, tz, 5.2, 0.4, 5.2, 0, cornice, 'stone');
      F.dome(tx, wallH + 5.1, tz, 2.3, 2.5, 0, darkTone, 'dome');
      F.ball(tx, wallH + 7.7, tz, 0.3, 0xd0a53c, 'metal');
      [[0, 1], [0, -1], [1, 0], [-1, 0]].forEach(function (n) {
        const flat = n[1] !== 0;
        F.box(tx + n[0] * 2.75, wallH + 1.6, tz + n[1] * 2.75,
          flat ? 0.9 : 0.25, 1.5, flat ? 0.25 : 0.9, 0, doorC, 'wood');
      });
    });
    /* courtyard planting and the healing-spring basin */
    F.cyl(0, 0, 0, 3.2, 0.6, 0, shade(c, -0.14), 'stone');
    F.cyl(0, 0.6, 0, 2.7, 0.14, 0, 0x4a6a78, 'glass');
    F.cyl(0, 0.6, 0, 0.6, 1.5, 0, shade(c, -0.22), 'stone');
    F.blob(0, 2.3, 0, 0.8, 0.9, 0, 0x4a6a78, 'glass');
    for (let i = 0; i < 6; i++) {
      F.blob(F.rr(-14, 14), 0.6, F.rr(-14, 14), F.rr(0.6, 1), F.rr(1, 1.6), F.rnd() * TAU,
        F.pick([0x556b2f, 0x4a5e28]), 'leafy');
    }
    [-1, 1].forEach(function (s) {
      F.box(s * 7, 0, 5, 2.4, 0.5, 0.7, 0, shade(c, -0.2), 'wood');
      F.box(s * 7, 0, -5, 2.4, 0.5, 0.7, 0, shade(c, -0.2), 'wood');
    });
  }
});

ASSET({
  key: 'voth_bldg_tavern', name: 'Tavern', culture: 'voth', family: 'civic', types: ['tavern', 'inn'],
  districts: ['common'], wealth: [0.3, 0.6], w: 22, d: 33, h: 20.5, variants: 1,
  build: function (F) {
    const c = F.pick([0x8c8579, 0x958e80, 0x8b8069]), cornice = shade(c, -0.13);
    const blue = 0x2f5a86, doorC = 0x1c1a16, timber = 0x4a3a28, glow = 0xffcf87;
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s, trim, shut) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, doorC, 'wood');
      if (trim) {
        F.box(cx + n[0] * 0.14, cy - 0.26, cz + n[1] * 0.14,
          flat ? ww + 0.6 : 0.85, 0.26, flat ? 0.85 : ww + 0.6, 0, shade(c, -0.24), 'stone');
      }
      if (shut) {
        for (let k = -1; k <= 1; k += 2) {
          F.box(cx + (flat ? k * (ww / 2 + 0.25) : n[0] * 0.16), cy,
            cz + (flat ? n[1] * 0.16 : k * (ww / 2 + 0.25)),
            flat ? 0.46 : 0.16, wh, flat ? 0.16 : 0.46, 0, 0x5a4028, 'wood');
        }
      }
    }

    F.box(0, 0, 0, 20.8, 0.55, 30.8, 0, shade(c, -0.26), 'stone');
    F.box(0, 0.55, 0, 20, 7, 30, 0, c, 'stone');
    F.box(0, 7.25, 0, 20.3, 0.3, 30.3, 0, cornice, 'stone');
    F.box(0, 7.55, 0, 17.2, 5, 26, 0, shade(c, 0.04), 'stone');
    F.box(0, 12.25, 0, 17.5, 0.3, 26.3, 0, cornice, 'stone');
    F.pyrRoof(0, 12.55, 0, 19, 7.5, 27, 0, blue, 'roof');
    F.box(0, 18.5, 0, 1.4, 0.6, 1.4, 0, shade(blue, -0.2), 'roof');
    F.box(6, 0.55, -10, 1.1, 15.5, 1.1, 0, shade(c, -0.2), 'stone');
    F.box(6, 16.05, -10, 1.4, 0.7, 1.4, 0, shade(c, -0.3), 'stone');
    F.cyl(6, 16.75, -10, 0.4, 0.6, 0, 0x3a3128, 'metal');
    F.box(-6.5, 12.55, 6, 0.9, 2.4, 0.9, 0, shade(c, -0.22), 'stone');
    F.box(-6.5, 14.95, 6, 1.2, 0.5, 1.2, 0, shade(c, -0.32), 'stone');

    /* door, sign, lanterns */
    F.box(0, 0.55, 15.1, 3.0, 3.6, 0.45, 0, shade(c, -0.2), 'stone');
    F.box(0, 0.55, 15.35, 2, 2.8, 0.28, 0, doorC, 'wood');
    F.box(0, 4.15, 15.2, 3.4, 0.4, 0.8, 0, cornice, 'stone');
    F.box(0, 5.1, 15.6, 6.4, 0.2, 1.9, 0, 0x6b4a2a, 'wood');
    [-2.7, 2.7].forEach(function (px) {
      F.rod(px, 0.55, 16.4, px, 5.1, 16.4, 0.13, timber, 'wood');
    });
    F.rod(3.2, 6.4, 15.2, 4.9, 6.4, 15.2, 0.09, 0x3a2f22, 'metal');
    F.rod(4.8, 6.4, 15.2, 4.8, 5.1, 15.2, 0.06, 0x3a2f22, 'metal');
    F.box(4.8, 3.6, 15.2, 1.4, 1.5, 0.14, 0, 0x6b4a2a, 'wood');
    [-4.4, 4.4].forEach(function (px) {
      F.rod(px, 4.6, 15.15, px, 4.6, 15.8, 0.07, 0x3a2f22, 'metal');
      F.ball(px, 4.3, 15.8, 0.28, glow, 'glow');
    });

    /* external stair to the first-floor room door on the right flank */
    if (typeof window !== 'undefined' && window.KWALK_REC) { const c = Math.cos(F.ry), s = Math.sin(F.ry), P = (x, y, z) => [F.x + x * c + z * s, F.z - x * s + z * c, F.y + y]; window.KWALK_REC.push({ kind: 'stair', a: P(10.4, 0.55, 6.75), b: P(10.2, 7.85, -3.0), w: 1.1 }); }   /* a walk record (the Voth city's stairs are navigable) */
    for (let i = 0; i < 6; i++) {
      F.box(10.4, 0.55 + i * 1.15, 6 - i * 1.4, 1.1, 0.35, 1.5, 0, shade(c, -0.1), 'wood');
      if (i % 2 === 0) F.rod(11.0, 0.9 + i * 1.15, 6 - i * 1.4, 11.0, 2.0 + i * 1.15, 6 - i * 1.4, 0.07, timber, 'metal');
    }
    F.rod(11.0, 2.0, 6, 11.0, 7.7, -1.6, 0.06, timber, 'metal');
    F.box(10.2, 7.55, -3, 1.9, 0.3, 2.4, 0, shade(c, -0.1), 'wood');
    F.box(10.15, 7.85, -3, 0.3, 2.4, 1.6, 0, doorC, 'wood');

    /* windows on all four elevations */
    [4.6, 8.8].forEach(function (fy) {
      [-6, 0, 6].forEach(function (fx) {
        W(fx, fy, 15.05, 1.2, 1.5, 0, true, fy < 6);
      });
    });
    [-4, 4].forEach(function (fx) {
      W(fx, 3.0, -15.05, 1.2, 1.5, 1, true, false);
      W(fx, 9.0, -15.05, 1.1, 1.4, 1, false, false);
    });
    [-10, -3, 4, 11].forEach(function (fz) {
      W(10.05, 3.0, fz, 1.2, 1.5, 2, true, false);
      W(-10.05, 3.0, fz, 1.2, 1.5, 3, true, false);
      W(-10.05, 9.0, fz, 1.1, 1.4, 3, true, false);
    });
    [-8, 0, 8].forEach(function (fz) {
      W(8.65, 9.0, fz, 1.1, 1.4, 2, false, false);
    });

    /* street furniture out front: bench, barrels, a brazier */
    F.box(-7.2, 0, 16.1, 3.2, 0.5, 0.8, 0, shade(c, -0.2), 'wood');
    F.box(-7.2, 0.5, 15.8, 3.2, 0.9, 0.2, 0, shade(c, -0.24), 'wood');
    [6.6, 8.0].forEach(function (px) {
      F.cyl(px, 0, 16.0, 0.6, 1.3, 0, 0x5a4a34, 'wood');
      F.cyl(px, 1.3, 16.0, 0.62, 0.1, 0, 0x3a3128, 'metal');
    });
    F.cyl(-2.6, 0, 16.4, 0.5, 0.9, 0, 0x3a3128, 'metal');
    F.blob(-2.6, 1.1, 16.4, 0.5, 0.6, 0, 0xffb066, 'glow');
  }
});

ASSET({
  key: 'voth_bldg_monastery_chapel', name: 'Monastery Chapel', culture: 'voth', family: 'religious', types: ['religious', 'funerary'],
  districts: ['monastery'], wealth: [0.5, 0.8], w: 37.5, d: 28.5, h: 32, variants: 1,
  build: function (F) {
    const stone = 0x958c78, cornice = shade(stone, -0.13);
    const crimson = shade(0x9c2d2d, -0.05), doorC = 0x1c1a16;
    const glassColors = [0xa8241c, 0xc9a227, 0x6b3fa0];

    F.box(0, 0, 0, 34.8, 0.6, 25.8, 0, shade(stone, -0.26), 'stone');
    F.box(0, 0.6, 0, 34, 17, 25, 0, stone, 'stone');
    F.box(0, 8.4, 0, 34.3, 0.3, 25.3, 0, shade(stone, 0.05), 'stone');
    F.box(0, 17.2, 0, 34.4, 0.4, 25.4, 0, cornice, 'stone');
    F.pyrRoof(0, 17.6, 0, 35, 8, 26, 0, crimson, 'roof');
    F.box(0, 24.2, 0, 1.6, 0.7, 1.6, 0, shade(crimson, -0.2), 'roof');
    /* corner stair turrets */
    [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (p) {
      const tx = p[0] * 15, tz = p[1] * 10.5;
      F.frustum(tx, 0, tz, 2.1, 1.7, 27, 0, shade(stone, -0.03), 'stone', 8);
      F.cone(tx, 27, tz, 1.9, 4.5, 0, crimson, 'roof');
      F.ball(tx, 31.5, tz, 0.3, 0xc9a227, 'metal');
      F.cyl(tx, 24, tz, 0.35, 0.5, 0, 0x2a2620, 'metal');
      [6, 12, 18].forEach(function (wy) {
        const r = 2.1 + (1.7 - 2.1) * (wy / 27);
        F.box(p[0] * (15 + (r + 0.05) * 0.7), wy, p[1] * (10.5 + (r + 0.05) * 0.7),
          0.6, 1.6, 0.6, p[0] * p[1] * 0.78, doorC, 'wood');
      });
    });
    /* west front: portal, tympanum, rose window */
    F.box(0, 0.6, 12.4, 6.4, 8.4, 0.8, 0, shade(stone, -0.1), 'stone');
    F.box(0, 0.6, 12.9, 4, 6, 0.5, 0, doorC, 'stone');
    F.dome(0, 6.8, 12.8, 2.3, 1.4, 0, shade(stone, -0.08), 'dome');
    F.box(0, 9.0, 12.5, 7.2, 0.5, 1.1, 0, cornice, 'stone');
    F.cyl(0, 11.4, 12.6, 2.6, 0.35, 0, shade(stone, -0.12), 'stone');
    F.cyl(0, 11.5, 12.7, 2.1, 0.35, 0, F.pick(glassColors), 'glass');
    for (let i = 0; i < 8; i++) {
      const a = i / 8 * TAU;
      F.box(Math.sin(a) * 1.4, 11.5, 12.75 + 0, 0.22, 0.35, 2.8, a, shade(stone, -0.12), 'stone');
    }
    [-1, 1].forEach(function (s) {
      F.cyl(s * 4.0, 0.6, 13.1, 0.42, 8.4, 0, shade(stone, -0.12), 'stone');
      F.box(s * 4.0, 9.0, 13.1, 1.1, 0.4, 1.1, 0, cornice, 'stone');
      F.rod(s * 5.6, 5.4, 12.5, s * 5.6, 5.4, 13.3, 0.08, 0x3a2f22, 'metal');
      F.ball(s * 5.6, 5.05, 13.3, 0.3, 0xffcf87, 'glow');
    });
    [0, 1, 2].forEach(function (i) {
      F.box(0, i * 0.3, 13.4 + (2 - i) * 0.5, 7.0 - i * 0.8, 0.3, 0.7, 0, shade(stone, -0.22), 'stone');
    });
    /* buttresses and clerestory glass on both flanks, plain lancets at the back */
    [-1, 1].forEach(function (s) {
      for (let i = 0; i < 4; i++) {
        const gz = -9 + i * 6;
        F.box(s * 17.05, 5.0, gz, 0.25, 3.4, 1.5, 0, F.pick(glassColors), 'glass');
        F.box(s * 17.05, 11.4, gz, 0.25, 2.6, 1.2, 0, F.pick(glassColors), 'glass');
      }
      for (let i = 0; i < 5; i++) {
        const bz = -11 + i * 5.5;
        F.box(s * 17.7, 0.6, bz, 1.4, 13.5, 1.5, 0, shade(stone, 0.05), 'stone');
        F.box(s * 17.7, 14.1, bz, 1.7, 0.4, 1.8, 0, cornice, 'stone');
      }
    });
    [-9, -3, 3, 9].forEach(function (px) {
      F.box(px, 5.0, -12.55, 1.3, 3.2, 0.25, 0, F.pick(glassColors), 'glass');
      F.box(px + 0, 4.7, -12.7, 1.9, 0.3, 0.7, 0, shade(stone, -0.24), 'stone');
    });
    F.box(0, 0.6, -12.55, 2.4, 3.2, 0.35, 0, doorC, 'wood');
  }
});

ASSET({
  key: 'voth_bldg_monastery_dorm', name: 'Monastery Dormitory', culture: 'voth', family: 'religious', types: ['religious', 'dwelling-multi'],
  districts: ['monastery'], wealth: [0.4, 0.6], w: 27.5, d: 27.5, h: 22.5, variants: 1,
  build: function (F) {
    const stone = 0x8f8977, cornice = shade(stone, -0.13), doorC = 0x1c1a16;
    F.box(0, 0, 0, 26.8, 0.55, 25.8, 0, shade(stone, -0.26), 'stone');
    F.box(0, 0.55, 0, 26, 10, 25, 0, stone, 'stone');
    F.box(0, 10.25, 0, 26.35, 0.35, 25.35, 0, cornice, 'stone');
    F.box(0, 10.6, 0, 26, 8, 25, 0, shade(stone, 0.02), 'stone');
    F.box(0, 18.4, 0, 26.35, 0.35, 25.35, 0, cornice, 'stone');
    F.pyrRoof(0, 18.75, 0, 27, 3, 26, 0, shade(0x9c2d2d, 0), 'roof');
    F.box(0, 20.8, 0, 1.3, 0.55, 1.3, 0, shade(0x9c2d2d, -0.2), 'roof');
    /* entrance pair with a shared hood */
    [-3, 3].forEach(function (px) {
      F.box(px, 0.55, 12.6, 2.4, 3.4, 0.5, 0, shade(stone, -0.18), 'stone');
      F.box(px, 0.55, 12.85, 1.6, 2.6, 0.28, 0, doorC, 'wood');
    });
    F.box(0, 4.0, 12.7, 9.0, 0.45, 1.1, 0, cornice, 'stone');
    [-5.4, 5.4].forEach(function (px) {
      F.rod(px, 3.2, 12.65, px, 3.2, 13.35, 0.08, 0x3a2f22, 'metal');
      F.ball(px, 2.9, 13.35, 0.28, 0xffcf87, 'glow');
    });
    [0, 1].forEach(function (i) {
      F.box(0, i * 0.3, 13.4 + (1 - i) * 0.45, 9.4 - i * 0.9, 0.3, 0.8, 0, shade(stone, -0.24), 'stone');
    });
    /* cell windows, both storeys, all four sides */
    [-1, 1].forEach(function (s) {
      [3.5, 13.5].forEach(function (fy) {
        for (let i = 0; i < 5; i++) {
          const fz = -10 + i * 5;
          F.box(s * 13.05, fy, fz, 0.25, 1.3, 1.1, 0, doorC, 'wood');
          F.box(s * 13.2, fy - 0.24, fz, 0.8, 0.24, 1.7, 0, shade(stone, -0.24), 'stone');
        }
      });
    });
    [-1, 1].forEach(function (s) {
      [3.5, 13.5].forEach(function (fy) {
        [-8.5, -3.5, 3.5, 8.5].forEach(function (px) {
          if (s > 0 && fy < 6 && Math.abs(px) < 6) return;
          F.box(px, fy, s * 12.55, 1.1, 1.3, 0.25, 0, doorC, 'wood');
          F.box(px, fy - 0.24, s * 12.7, 1.7, 0.24, 0.8, 0, shade(stone, -0.24), 'stone');
        });
      });
    });
    /* pilaster strips between the cells, and chimneys */
    [-10, 0, 10].forEach(function (u) {
      [[0, -1], [1, 0], [-1, 0]].forEach(function (n) {
        const flat = n[1] !== 0;
        F.box(flat ? u : n[0] * 13.3, 0.55, flat ? n[1] * 12.8 : u,
          flat ? 1.2 : 0.7, 17.6, flat ? 0.7 : 1.2, 0, shade(stone, 0.05), 'stone');
      });
    });
    [-8, 8].forEach(function (px) {
      F.box(px, 18.75, -8, 1.0, 3.0, 1.0, 0, shade(stone, -0.22), 'stone');
      F.box(px, 21.75, -8, 1.3, 0.5, 1.3, 0, shade(stone, -0.32), 'stone');
    });
    /* cloister bench and water trough along the front */
    F.box(-9.5, 0, 13.4, 4.0, 0.5, 0.9, 0, shade(stone, -0.2), 'wood');
    F.box(9.5, 0, 13.4, 2.6, 0.8, 1.2, 0, shade(stone, -0.16), 'stone');
    F.box(9.5, 0.8, 13.4, 2.2, 0.12, 0.85, 0, 0x4a6a78, 'glass');
  }
});

ASSET({
  key: 'voth_bldg_monastery_hall', name: 'Monastery Assembly Hall', culture: 'voth', family: 'religious', types: ['religious', 'civic'],
  districts: ['monastery'], wealth: [0.5, 0.8],
  /* the cloister block used to sit off to one side at bx=-26, which put a third
     of the building outside its declared footprint. It is now attached behind
     the hall, on the centre line, and the declared depth covers it. */
  w: 33.5, d: 46.5, h: 38, variants: 1,
  build: function (F) {
    F.shift(0, 8.2); /* centre the footprint on the origin (verify.py declared-size) */
    const stone = 0x93897a, cornice = shade(stone, -0.13);
    const mutedRed = shade(0x9c2d2d, 0.08), doorC = 0x1c1a16;
    F.box(0, 0, 0, 30.8, 0.55, 25.8, 0, shade(stone, -0.26), 'stone');
    let y = 0.55;
    [10, 9.5, 9].forEach(function (fh, i) {
      F.box(0, y, 0, 30, fh, 25, 0, shade(stone, -i * 0.02), 'stone');
      F.box(0, y + fh - 0.28, 0, 30.35, 0.35, 25.35, 0, cornice, 'stone');
      y += fh;
    });
    F.pyrRoof(0, y, 0, 32, 3.5, 27, 0, shade(mutedRed, 0.08), 'roof');
    F.pyrRoof(0, y + 2, 0, 20, 6, 17, 0, mutedRed, 'roof');
    F.box(0, y + 7.6, 0, 1.6, 0.7, 1.6, 0, shade(mutedRed, -0.2), 'roof');
    /* entrance on the gable end, stone surround + double door + hood */
    F.box(0, 0.55, 12.6, 6.4, 8, 0.9, 0, shade(stone, -0.1), 'stone');
    [-1.6, 1.6].forEach(function (px) {
      F.box(px, 0.55, 13.05, 1.6, 3, 0.4, 0, doorC, 'wood');
    });
    F.box(0, 8.55, 12.7, 7.2, 0.5, 1.3, 0, cornice, 'stone');
    [-1, 1].forEach(function (s) {
      F.cyl(s * 4.0, 0.55, 13.15, 0.4, 8.0, 0, shade(stone, -0.12), 'stone');
      F.rod(s * 5.4, 5.2, 12.6, s * 5.4, 5.2, 13.4, 0.08, 0x3a2f22, 'metal');
      F.ball(s * 5.4, 4.85, 13.4, 0.3, 0xffcf87, 'glow');
      F.rod(s * 8.4, 0.55, 12.7, s * 8.4, 11.5, 12.7, 0.12, 0x3a2f22, 'metal');
      F.box(s * 8.4, 7.4, 13.1, 0.1, 3.2, 1.4, 0, 0xa8241c, 'cloth');
    });
    [0, 1, 2].forEach(function (i) {
      F.box(0, i * 0.3, 13.6 + (2 - i) * 0.5, 7.4 - i * 0.7, 0.3, 0.7, 0, shade(stone, -0.24), 'stone');
    });
    /* tall hall windows on both flanks and the back, three storeys of them */
    [-1, 1].forEach(function (s) {
      [2.5, 12, 21].forEach(function (fy) {
        [-9, 0, 9].forEach(function (fz) {
          F.box(s * 15.05, fy, fz, 0.25, 2.4, 1.2, 0, doorC, 'wood');
          F.box(s * 15.2, fy - 0.26, fz, 0.85, 0.26, 1.8, 0, shade(stone, -0.24), 'stone');
        });
      });
      for (let i = 0; i < 4; i++) {
        F.box(s * 15.7, 0.55, -10.5 + i * 7, 1.4, 19.0, 1.6, 0, shade(stone, 0.05), 'stone');
        F.box(s * 15.7, 19.55, -10.5 + i * 7, 1.7, 0.4, 1.9, 0, cornice, 'stone');
      }
    });
    [2.5, 12, 21].forEach(function (fy) {
      [-9, -3, 3, 9].forEach(function (px) {
        F.box(px, fy, -12.55, 1.2, 2.4, 0.25, 0, doorC, 'wood');
      });
    });
    F.box(0, 0.55, -12.6, 2.6, 3.2, 0.5, 0, doorC, 'wood');

    /* attached 2-storey cloister block, open arcade below, open to the sky.
       Behind the hall and on its centre line so the whole asset stays inside
       its declared box. */
    const bz = -21, r = 9, postN = 8;
    for (let i = 0; i < postN; i++) {
      const a = i / postN * TAU;
      const px = Math.cos(a) * r, pz = bz + Math.sin(a) * r;
      F.cyl(px, 0, pz, 0.35, 3.6, 0, shade(stone, -0.1), 'stone');
      const a2 = (i + 1) / postN * TAU;
      const qx = Math.cos(a2) * r, qz = bz + Math.sin(a2) * r;
      F.beam(px, 3.6, pz, qx, 3.6, qz, 0.4, 0.4, shade(stone, -0.1), 'stone');
    }
    const wallSegs = 8;
    for (let i = 0; i < wallSegs; i++) {
      const a = i / wallSegs * TAU;
      const wx = Math.cos(a) * (r + 0.5), wz = bz + Math.sin(a) * (r + 0.5);
      /* tangent, not radial: ry2 = -(a + PI/2) */
      F.box(wx, 3.6, wz, (2 * Math.PI * (r + 0.5) / wallSegs) * 0.95, 3.4, 1.3,
        -(a + Math.PI / 2), stone, 'stone');
      F.box(wx, 6.9, wz, (2 * Math.PI * (r + 0.5) / wallSegs) * 0.98, 0.35, 1.7,
        -(a + Math.PI / 2), cornice, 'stone');
    }
    for (let i = 0; i < 8; i++) {
      const a = (i + 0.5) / wallSegs * TAU;
      F.box(Math.cos(a) * (r + 0.6), 5, bz + Math.sin(a) * (r + 0.6), 0.9, 1.6, 0.25,
        -(a + Math.PI / 2), doorC, 'wood');
    }
    F.cyl(0, 0, bz, 1.5, 0.8, 0, shade(stone, -0.16), 'stone');
    F.cyl(0, 0.8, bz, 1.2, 0.14, 0, 0x4a6a78, 'glass');
    for (let i = 0; i < 4; i++) {
      F.blob(F.rr(-5, 5), 0.5, bz + F.rr(-5, 5), F.rr(0.6, 0.9), F.rr(1, 1.4), F.rnd() * TAU,
        0x556b2f, 'leafy');
    }
    /* short link range tying the cloister to the hall */
    F.box(0, 0.55, -14.6, 9, 5.5, 4.2, 0, shade(stone, 0.03), 'stone');
    F.box(0, 5.8, -14.6, 9.4, 0.35, 4.6, 0, cornice, 'stone');
    [-1, 1].forEach(function (s) {
      F.box(s * 4.6, 2.0, -14.6, 0.25, 1.6, 1.2, 0, doorC, 'wood');
    });
  }
});

/* ======================================================================
   The citizen simulation's buildings (owner, 2026-10-12, SIM-ROADMAP.md Q4): the watchhouse, the caravanserai, the
   coast-guard berth and the trades the production chains need (weaver, tannery, brewery, butcher, bakery). Each
   carries `ix`: the shell its interior is planned in (settlements/voth 41-vc-building-interiors.js), the main
   block { block: [x, z, w, d] } in the building's frame, its floor `y`, its height `h` and its `storeys`, so the
   planner never has to guess it from the model. The street door is mid-front (+z) on every one.
   ====================================================================== */

ASSET({
  key: 'voth_bldg_watchhouse', name: 'Watchhouse', culture: 'voth', family: 'defensive', types: ['civic', 'infrastructure'],
  districts: ['common', 'gate', 'market'], wealth: [0.3, 0.6], w: 15.6, d: 13.6, h: 17.2, variants: 1,
  ix: { block: [0, 0, 12, 10], y: 0.6, h: 7.4, storeys: 2 },
  build: function (F) {
    const c = F.pick([0x5e5a54, 0x66605a, 0x57534d]), trim = shade(c, -0.2), dark = shade(c, -0.34);
    const doorC = 0x1f1b16, timber = 0x4a3a28, iron = 0x3a3630, banner = 0x7a2028, glow = 0xffcf87;
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s, bars) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, doorC, 'wood');
      F.box(cx + n[0] * 0.14, cy - 0.22, cz + n[1] * 0.14, flat ? ww + 0.5 : 0.8, 0.22, flat ? 0.8 : ww + 0.5, 0, trim, 'stone');
      if (bars) for (let k = -1; k <= 1; k++) F.box(cx + n[0] * 0.2 + (flat ? k * ww * 0.3 : 0), cy, cz + n[1] * 0.2 + (flat ? 0 : k * ww * 0.3), flat ? 0.07 : 0.07, wh, 0.07, 0, iron, 'metal');
    }
    /* plinth, the guard hall and its upper storey, a battlemented parapet */
    F.box(0, 0, 0, 13, 0.6, 11, 0, dark, 'stone');
    F.box(0, 0.6, 0, 12, 3.9, 10, 0, c, 'stone');
    F.box(0, 4.3, 0, 12.4, 0.3, 10.4, 0, trim, 'stone');
    F.box(0, 4.6, 0, 12, 3.4, 10, 0, shade(c, 0.05), 'stone');
    F.box(0, 8.0, 0, 12.5, 0.35, 10.5, 0, trim, 'stone');
    for (let i = -5; i <= 5; i += 2) { F.box(i, 8.35, 5.0, 1.0, 0.9, 0.5, 0, c, 'stone'); F.box(i, 8.35, -5.0, 1.0, 0.9, 0.5, 0, c, 'stone'); }
    for (let i = -4; i <= 4; i += 2) { F.box(6.0, 8.35, i, 0.5, 0.9, 1.0, 0, c, 'stone'); F.box(-6.0, 8.35, i, 0.5, 0.9, 1.0, 0, c, 'stone'); }
    /* the lookout tower at the back corner: a square shaft, an open lantern stage under a pyramid roof */
    F.box(4.2, 8.35, -3.2, 3.6, 5.2, 3.6, 0, shade(c, -0.04), 'stone');
    F.box(4.2, 13.55, -3.2, 4.0, 0.3, 4.0, 0, trim, 'stone');
    [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (q) { F.box(4.2 + q[0] * 1.75, 13.85, -3.2 + q[1] * 1.75, 0.4, 1.9, 0.4, 0, timber, 'wood'); });
    F.pyrRoof(4.2, 15.75, -3.2, 4.6, 1.45, 4.6, 0, 0x4a3a2e, 'roof');
    F.ball(4.2, 14.5, -3.2, 0.42, glow, 'glow');
    W(4.2, 10.4, -1.35, 0.9, 1.4, 0, true); W(6.05, 10.4, -3.2, 0.9, 1.4, 2, true);
    /* the door under a stone hood, the watch's banners either side, lanterns */
    F.box(0, 0.6, 5.1, 2.6, 3.0, 0.4, 0, dark, 'stone');
    F.box(0, 0.6, 5.32, 1.8, 2.5, 0.22, 0, doorC, 'wood');
    F.box(0, 3.6, 5.3, 3.2, 0.35, 0.9, 0, trim, 'stone');
    [-2.6, 2.6].forEach(function (px) {
      F.box(px, 4.9, 5.12, 1.1, 2.6, 0.08, 0, banner, 'cloth');
      F.box(px, 7.5, 5.15, 1.3, 0.12, 0.25, 0, iron, 'metal');
      F.rod(px * 1.55, 3.4, 5.1, px * 1.55, 3.4, 5.7, 0.06, iron, 'metal'); F.ball(px * 1.55, 3.15, 5.7, 0.24, glow, 'glow');
    });
    /* barred windows below, shuttered above, on all four faces */
    [-3.6, 3.6].forEach(function (px) { W(px, 1.9, 5.05, 1.0, 1.3, 0, true); W(px, 5.7, 5.05, 1.1, 1.5, 0, false); });
    [-3.6, 0, 3.6].forEach(function (px) { W(px, 1.9, -5.05, 1.0, 1.3, 1, true); W(px, 5.7, -5.05, 1.1, 1.5, 1, false); });
    [-2.4, 2.4].forEach(function (pz) { W(6.05, 1.9, pz, 1.0, 1.3, 2, true); W(-6.05, 1.9, pz, 1.0, 1.3, 3, true); W(6.05, 5.7, pz, 1.1, 1.5, 2, false); W(-6.05, 5.7, pz, 1.1, 1.5, 3, false); });
    /* a weapon rack and a mounting block by the door, a water butt on the flank */
    F.box(-4.6, 0, 6.0, 2.2, 0.15, 0.5, 0, timber, 'wood'); F.box(-4.6, 1.5, 6.0, 2.2, 0.12, 0.3, 0, timber, 'wood');
    for (let k = 0; k < 5; k++) F.rod(-5.5 + k * 0.45, 0.1, 6.0, -5.5 + k * 0.45, 2.0, 6.0, 0.035, iron, 'metal');
    F.box(4.8, 0, 6.2, 1.4, 0.6, 1.0, 0, trim, 'stone');
    F.cyl(-6.9, 0, -2.5, 0.6, 1.2, 0, 0x5a4a34, 'wood'); F.cyl(-6.9, 1.2, -2.5, 0.62, 0.08, 0, iron, 'metal');
  }
});

ASSET({
  key: 'voth_bldg_caravanserai', name: 'Caravanserai', culture: 'voth', family: 'trade', types: ['inn', 'market', 'infrastructure'],
  districts: ['gate', 'market'], wealth: [0.3, 0.6], w: 42, d: 42, h: 12.6, variants: 1,
  ix: { block: [0, -14.5, 38, 10], y: 0.5, h: 7.4, storeys: 2 },
  build: function (F) {
    const c = F.pick([0xa08c6c, 0x9a8466, 0xa89474]), trim = shade(c, -0.16), dark = shade(c, -0.3);
    const doorC = 0x231c15, timber = 0x4a3a28, cloth = F.pick([0x8a2f2a, 0x2f5a86, 0xb08d3c]), roofC = 0x6a4a36;
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, doorC, 'wood');
      F.box(cx + n[0] * 0.14, cy - 0.2, cz + n[1] * 0.14, flat ? ww + 0.4 : 0.7, 0.2, flat ? 0.7 : ww + 0.4, 0, trim, 'stone');
    }
    /* the court's paving, then four ranges round it: the lodging range at the back (two storeys), stables either side,
       the gate range at the front */
    F.box(0, 0, 0, 42, 0.5, 42, 0, dark, 'stone');
    F.box(0, 0.5, 0, 22, 0.08, 18, 0, shade(c, 0.1), 'stone');
    F.box(0, 0.5, -14.5, 38, 7.4, 10, 0, c, 'stone');
    F.box(0, 4.0, -14.5, 38.4, 0.3, 10.4, 0, trim, 'stone');
    F.box(0, 7.9, -14.5, 38.6, 0.35, 10.6, 0, trim, 'stone');
    F.pyrRoof(0, 8.25, -14.5, 39, 3.4, 11, 0, roofC, 'roof');
    [-1, 1].forEach(function (s) {
      F.box(s * 15.5, 0.5, 2.5, 9, 4.6, 24, 0, shade(c, -0.04), 'stone');
      F.box(s * 15.5, 5.1, 2.5, 9.4, 0.3, 24.4, 0, trim, 'stone');
      F.pyrRoof(s * 15.5, 5.4, 2.5, 9.8, 2.2, 24.8, 0, roofC, 'roof');
      /* the stalls open to the court: posts, mangers, a feed rack */
      for (let k = -2; k <= 2; k++) {
        const pz = 2.5 + k * 4.6;
        F.box(s * 10.8, 0.5, pz + 2.3, 0.45, 4.4, 0.45, 0, timber, 'wood');
        F.box(s * 11.6, 0.5, pz, 1.2, 0.9, 3.0, 0, shade(timber, 0.1), 'wood');
        W(s * 20.05, 2.6, pz, 1.0, 1.0, s > 0 ? 2 : 3);
      }
    });
    F.box(0, 0.5, 18.5, 22, 5.6, 5, 0, shade(c, 0.03), 'stone');
    F.box(0, 6.1, 18.5, 22.4, 0.3, 5.4, 0, trim, 'stone');
    /* the great gate: an arch through the front range, iron-bound leaves standing open, a carved lintel */
    F.box(0, 0.5, 21.05, 6.4, 5.6, 0.3, 0, dark, 'stone');
    F.box(0, 0.5, 21.15, 4.6, 4.4, 0.25, 0, 0x14110d, 'wood');
    [-1, 1].forEach(function (s) { F.box(s * 3.0, 0.5, 22.0, 0.25, 4.2, 2.2, s * 0.35, doorC, 'wood'); F.box(s * 3.6, 0.5, 21.4, 1.0, 6.4, 1.0, 0, trim, 'stone'); });
    F.box(0, 6.4, 21.2, 7.6, 1.2, 0.9, 0, trim, 'stone');
    F.box(0, 6.6, 21.7, 3.4, 0.7, 0.12, 0, 0xb08d3c, 'metal');
    /* the lodging range's gallery over the court and its stair, its doors and windows round all four faces */
    F.box(0, 3.9, -8.9, 36, 0.3, 1.6, 0, timber, 'wood');
    for (let k = -4; k <= 4; k++) F.box(k * 4.2, 0.5, -8.2, 0.3, 3.4, 0.3, 0, timber, 'wood');
    for (let i = 0; i < 6; i++) F.box(-16.5 + i * 0.9, 0.5 + i * 0.6, -8.0, 0.9, 0.3, 1.4, 0, shade(timber, 0.1), 'wood');
    if (typeof window !== 'undefined' && window.KWALK_REC) { const c = Math.cos(F.ry), s = Math.sin(F.ry), P = (x, y, z) => [F.x + x * c + z * s, F.z - x * s + z * c, F.y + y]; window.KWALK_REC.push({ kind: 'stair', a: P(-16.95, 0.5, -8.0), b: P(-11.55, 3.8, -8.0), w: 1.4 }); }   /* a walk record (the Voth city's stairs are navigable) */
    [-14, -7, 0, 7, 14].forEach(function (px) { W(px, 0.5, -9.45, 1.4, 2.4, 0); W(px + 2.1, 4.4, -9.45, 1.2, 2.2, 0); W(px, 2.4, -19.55, 1.0, 1.3, 1); W(px, 5.4, -19.55, 1.0, 1.3, 1); });
    [-16.5, -12.5].forEach(function (pz) { W(19.05, 2.4, pz, 1.0, 1.3, 2); W(-19.05, 2.4, pz, 1.0, 1.3, 3); W(19.05, 5.4, pz, 1.0, 1.3, 2); W(-19.05, 5.4, pz, 1.0, 1.3, 3); });
    [-8, -4, 4, 8].forEach(function (px) { W(px, 2.4, 21.05, 1.0, 1.2, 0); W(px, 2.4, 15.95, 1.0, 1.2, 1); });
    /* the court: a well under a canopy, a drinking trough, bales and the caravan's goods */
    F.cyl(0, 0.5, 0, 1.3, 0.9, 0, trim, 'stone'); F.cyl(0, 1.4, 0, 1.35, 0.12, 0, dark, 'stone');
    [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (q) { F.rod(q[0] * 1.6, 0.5, q[1] * 1.6, q[0] * 1.6, 3.6, q[1] * 1.6, 0.09, timber, 'wood'); });
    F.box(0, 3.6, 0, 3.8, 0.15, 3.8, 0, cloth, 'cloth');
    F.box(-6, 0.5, 4, 3.6, 0.7, 1.0, 0, trim, 'stone');
    F.box(5.5, 0.5, 5.5, 1.4, 1.0, 1.0, 0.3, 0xc2a56a, 'cloth'); F.box(6.6, 0.5, 4.3, 1.4, 1.0, 1.0, -0.2, 0xc2a56a, 'cloth');
    F.box(-5.5, 0.5, -4.5, 1.3, 1.2, 1.3, 0.2, shade(timber, 0.15), 'wood'); F.box(-4.2, 0.5, -5.2, 1.0, 1.0, 1.0, -0.3, shade(timber, 0.05), 'wood');
  }
});

ASSET({
  key: 'voth_bldg_coastguard_berth', name: 'Coast-Guard Berth', culture: 'voth', family: 'defensive', types: ['infrastructure', 'civic'],
  districts: ['harbour'], wealth: [0.4, 0.7], w: 34, d: 44, h: 15.4, variants: 1,
  ix: { block: [-11, -12, 11, 18], y: 0.6, h: 7.4, storeys: 2 },
  build: function (F) {
    const c = F.pick([0x4c4a48, 0x55524e]), trim = shade(c, -0.2), dark = shade(c, -0.34), green = 0x2f5a3a, gold = 0xb08d3c;
    const doorC = 0x1c1915, timber = 0x3e3226, roofC = 0x2e3a30, iron = 0x3a3630, glow = 0xbfffc8;
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, doorC, 'wood');
      F.box(cx + n[0] * 0.14, cy - 0.2, cz + n[1] * 0.14, flat ? ww + 0.4 : 0.7, 0.2, flat ? 0.7 : ww + 0.4, 0, trim, 'stone');
    }
    /* the quay apron the berth stands on */
    F.box(0, 0, 0, 34, 0.6, 44, 0, dark, 'stone');
    /* the crew house: two storeys in the Ordinators' black, green and gold */
    F.box(-11, 0.6, -12, 11, 7.4, 18, 0, c, 'stone');
    F.box(-11, 4.2, -12, 11.3, 0.3, 18.3, 0, trim, 'stone');
    F.box(-11, 8.0, -12, 11.6, 0.35, 18.6, 0, gold, 'metal');
    F.pyrRoof(-11, 8.35, -12, 12, 3.2, 19, 0, roofC, 'roof');
    F.box(-11, 0.6, -2.85, 2.4, 3.0, 0.3, 0, dark, 'stone'); F.box(-11, 0.6, -2.7, 1.7, 2.6, 0.2, 0, doorC, 'wood');
    F.box(-11, 3.7, -2.75, 2.9, 0.3, 0.8, 0, gold, 'metal');
    [-14.5, -7.5].forEach(function (px) { W(px, 1.9, -2.95, 1.0, 1.4, 0); W(px, 5.4, -2.95, 1.0, 1.5, 0); W(px, 1.9, -21.05, 1.0, 1.4, 1); W(px, 5.4, -21.05, 1.0, 1.5, 1); });
    [-18, -12, -6].forEach(function (pz) { W(-16.55, 1.9, pz, 1.0, 1.4, 3); W(-16.55, 5.4, pz, 1.0, 1.5, 3); W(-5.45, 5.4, pz, 1.0, 1.5, 2); });
    /* the covered slip: a long open shed on piers over the water side (+z beyond the apron's front half), the
       flagship's cradle and capstan, the green banners of the Ordinators' fleet */
    const sx = 7.5, sz = 4, sw = 15, sl = 36;
    for (let k = 0; k <= 6; k++) {
      const pz = sz - sl / 2 + k * sl / 6;
      [-1, 1].forEach(function (s) { F.box(sx + s * sw / 2, 0.6, pz, 0.8, 8.0, 0.8, 0, trim, 'stone'); });
    }
    [-1, 1].forEach(function (s) { F.box(sx + s * sw / 2, 8.6, sz, 1.0, 0.6, sl + 1, 0, trim, 'stone'); });
    F.pyrRoof(sx, 9.2, sz, sw + 2, 3.2, sl + 2, 0, roofC, 'roof');
    F.box(sx, 0.1, sz + 2, sw - 2.4, 0.5, sl - 6, 0, 0x2a4048, 'stone');
    for (let k = -3; k <= 3; k++) F.box(sx, 0.6, sz + k * 4.4, 3.4, 0.8, 0.6, 0, timber, 'wood');
    F.cyl(sx - 4, 0.6, sz - sl / 2 + 2, 0.8, 1.3, 0, timber, 'wood'); F.cyl(sx - 4, 1.9, sz - sl / 2 + 2, 1.1, 0.2, 0, iron, 'metal');
    F.rod(sx - 4, 1.4, sz - sl / 2 + 2, sx, 1.0, sz - 8, 0.06, 0x6b5a3a, 'rope');
    [-1, 1].forEach(function (s) {
      F.box(sx + s * (sw / 2 + 0.45), 4.0, sz + sl / 2 - 1, 0.08, 4.2, 1.6, 0, green, 'cloth');
      F.ball(sx + s * (sw / 2 + 0.6), 7.4, sz + sl / 2, 0.3, glow, 'glow');
    });
    /* an armoury chest, oars racked against the crew house, bollards on the apron's edge */
    F.box(-4.6, 0.6, -6, 0.6, 2.6, 4.2, 0, timber, 'wood');
    for (let k = 0; k < 6; k++) F.rod(-4.3, 0.7, -7.8 + k * 0.7, -4.3, 3.6, -7.6 + k * 0.7, 0.05, 0x8a6a42, 'wood');
    F.box(-8, 0.6, 2, 1.6, 0.9, 1.0, 0, 0x5a4028, 'wood'); F.box(-8, 1.5, 2, 1.65, 0.1, 1.05, 0, iron, 'metal');
    [-14, -8, -2].forEach(function (px) { F.cyl(px, 0.6, 21, 0.35, 1.0, 0, iron, 'metal'); });
  }
});

ASSET({
  key: 'voth_bldg_weaver', name: "Weaver's House", culture: 'voth', family: 'trade', types: ['shop', 'industry', 'dwelling-single'],
  districts: ['common', 'craft'], wealth: [0.25, 0.55], w: 15.2, d: 13.4, h: 11.6, variants: 1,
  ix: { block: [0, -0.5, 12, 10], y: 0.5, h: 7.2, storeys: 2 },
  build: function (F) {
    const c = F.pick([0xb0a088, 0xa89878, 0xbca88c]), trim = shade(c, -0.18), dark = shade(c, -0.32);
    const doorC = 0x231c15, timber = 0x4a3a28, roofC = 0x7a5038;
    const DYE = [0x7a2028, 0x2f5a86, 0xb08d3c, 0x3e6b3a, 0x6a3a6a, 0xc8a050];
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s, shut) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, doorC, 'wood');
      F.box(cx + n[0] * 0.14, cy - 0.2, cz + n[1] * 0.14, flat ? ww + 0.4 : 0.7, 0.2, flat ? 0.7 : ww + 0.4, 0, trim, 'stone');
      if (shut) for (let k = -1; k <= 1; k += 2) F.box(cx + (flat ? k * (ww / 2 + 0.22) : n[0] * 0.15), cy, cz + (flat ? n[1] * 0.15 : k * (ww / 2 + 0.22)), flat ? 0.4 : 0.12, wh, flat ? 0.12 : 0.4, 0, DYE[(k + 1) % DYE.length], 'wood');
    }
    F.box(0, 0, -0.5, 12.8, 0.5, 10.8, 0, dark, 'stone');
    F.box(0, 0.5, -0.5, 12, 3.8, 10, 0, c, 'stone');
    F.box(0, 4.3, -0.5, 12.3, 0.3, 10.3, 0, trim, 'stone');
    F.box(0, 4.6, -0.5, 12, 3.1, 10, 0, shade(c, 0.05), 'stone');
    F.box(0, 7.7, -0.5, 12.4, 0.3, 10.4, 0, trim, 'stone');
    F.pyrRoof(0, 8.0, -0.5, 13, 3.0, 11, 0, roofC, 'roof');
    /* the loom room's wide windows on the street, the door under a dyed awning, the guild's spindle sign */
    F.box(-1.5, 0.5, 4.6, 1.8, 2.7, 0.3, 0, doorC, 'wood');
    F.box(-1.5, 3.2, 4.65, 2.3, 0.3, 0.6, 0, trim, 'stone');
    F.box(1.5, 3.5, 5.3, 8.6, 0.12, 1.6, 0, DYE[1], 'cloth');
    [-2.8, 5.8].forEach(function (px) { F.rod(px, 0.5, 6.0, px, 3.5, 6.0, 0.08, timber, 'wood'); });
    W(2.8, 1.4, 4.55, 3.2, 1.8, 0, false);
    F.rod(-3.5, 4.0, 4.6, -3.5, 4.0, 5.6, 0.05, 0x3a2f22, 'metal'); F.cyl(-3.5, 3.0, 5.6, 0.18, 0.9, 0, 0x8a6a42, 'wood'); F.ball(-3.5, 3.45, 5.6, 0.32, DYE[2], 'cloth');
    [-3.6, 0, 3.6].forEach(function (px) { W(px, 5.4, 4.55, 1.1, 1.5, 0, true); W(px, 1.8, -5.55, 1.0, 1.3, 1, false); W(px, 5.4, -5.55, 1.1, 1.5, 1, true); });
    [-3, 2].forEach(function (pz) { W(6.05, 1.8, pz, 1.0, 1.3, 2, false); W(-6.05, 1.8, pz, 1.0, 1.3, 3, false); W(6.05, 5.4, pz, 1.1, 1.5, 2, true); W(-6.05, 5.4, pz, 1.1, 1.5, 3, true); });
    /* the drying yard on the flank: lines of dyed cloth between posts, a dye vat and a skein rack */
    [[6.9, -4.2], [6.9, 3.2]].forEach(function (p) { F.rod(p[0] + 0.3, 0.5, p[1], p[0] + 0.3, 3.4, p[1], 0.08, timber, 'wood'); });
    F.rod(7.2, 3.3, -4.2, 7.2, 3.3, 3.2, 0.03, 0x6b5a3a, 'rope');
    for (let k = 0; k < 6; k++) F.box(7.2, 1.7, -3.6 + k * 1.15, 0.05, 1.6, 0.95, 0, DYE[k % DYE.length], 'cloth');
    F.cyl(-6.9, 0.5, 2.6, 0.7, 0.9, 0, 0x5a4a34, 'wood'); F.cyl(-6.9, 1.35, 2.6, 0.62, 0.05, 0, DYE[0], 'cloth');
    F.box(-6.9, 0.5, -2.2, 0.4, 2.0, 2.4, 0, timber, 'wood');
    for (let k = 0; k < 4; k++) F.cyl(-6.75, 0.9 + k * 0.4, -2.2, 0.16, 0.3, 0, DYE[(k + 2) % DYE.length], 'cloth');
    /* the roof terrace's drying frame */
    F.box(0, 11.0, -0.5, 0.25, 0.25, 6, 0, timber, 'wood');
    for (let k = 0; k < 3; k++) F.box(0, 9.6, -2.3 + k * 1.8, 0.04, 1.3, 1.5, 0, DYE[(k + 3) % DYE.length], 'cloth');
  }
});

ASSET({
  key: 'voth_bldg_tannery', name: 'Tannery', culture: 'voth', family: 'industrial', types: ['industry'],
  districts: ['industry', 'shore'], wealth: [0.1, 0.4], w: 20, d: 15.4, h: 9.4, variants: 1,
  ix: { block: [-3, -1.5, 12, 11], y: 0.4, h: 5.2, storeys: 1 },
  build: function (F) {
    const c = F.pick([0x8a7a62, 0x80705a]), trim = shade(c, -0.18), dark = shade(c, -0.32);
    const doorC = 0x231c15, timber = 0x4a3a28, roofC = 0x5a5248, hide = 0x9a6a42, hide2 = 0x7a5232, liquor = 0x5a4a2a, lime = 0xd8d2c0;
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, doorC, 'wood');
      F.box(cx + n[0] * 0.14, cy - 0.2, cz + n[1] * 0.14, flat ? ww + 0.4 : 0.7, 0.2, flat ? 0.7 : ww + 0.4, 0, trim, 'stone');
    }
    F.box(0, 0, 0, 20, 0.4, 15.4, 0, dark, 'stone');
    /* the beam house: one tall storey, louvred vents along its ridge for the stench */
    F.box(-3, 0.4, -1.5, 12, 5.2, 11, 0, c, 'stone');
    F.box(-3, 5.6, -1.5, 12.4, 0.3, 11.4, 0, trim, 'stone');
    F.pyrRoof(-3, 5.9, -1.5, 13, 2.6, 12, 0, roofC, 'roof');
    for (let k = -1; k <= 1; k++) { F.box(-3 + k * 3.6, 7.6, -1.5, 1.6, 0.9, 1.6, 0, shade(roofC, -0.15), 'wood'); F.box(-3 + k * 3.6, 8.5, -1.5, 2.0, 0.15, 2.0, 0, shade(roofC, -0.25), 'wood'); }
    F.box(-3, 0.4, 4.05, 3.0, 3.4, 0.3, 0, dark, 'stone'); F.box(-3, 0.4, 4.2, 2.4, 3.0, 0.2, 0, doorC, 'wood');
    F.box(-3, 3.8, 4.15, 3.4, 0.3, 0.6, 0, trim, 'stone');
    [-7, 1].forEach(function (px) { W(px, 2.2, 4.05, 1.4, 1.2, 0); W(px, 2.2, -7.05, 1.4, 1.2, 1); });
    W(-3, 2.2, -7.05, 1.4, 1.2, 1);
    [-4.5, 1.5].forEach(function (pz) { W(-9.05, 2.2, pz, 1.4, 1.2, 3); W(3.05, 2.2, pz, 1.4, 1.2, 2); });
    /* the yard: lime pits, tan vats sunk in a stone kerb, hides stretched on frames, a bark pile */
    F.box(6.6, 0.4, -1, 6, 0.5, 13, 0, trim, 'stone');
    for (let r = 0; r < 2; r++) for (let k = 0; k < 3; k++) {
      const vx = 5.1 + r * 3.0, vz = -5.0 + k * 3.6;
      F.cyl(vx, 0.4, vz, 1.15, 0.7, 0, dark, 'stone');
      F.cyl(vx, 1.02, vz, 1.0, 0.04, 0, r ? liquor : lime, 'stone');
    }
    [[9.4, 4.9], [9.4, 6.5]].forEach(function (p, i) {
      F.rod(p[0] - 1.2, 0.4, p[1], p[0] - 1.2, 3.0, p[1], 0.08, timber, 'wood'); F.rod(p[0] + 0.2, 0.4, p[1], p[0] + 0.2, 3.0, p[1], 0.08, timber, 'wood');
      F.box(p[0] - 0.5, 1.0, p[1], 1.3, 1.8, 0.04, 0, i ? hide2 : hide, 'cloth');
    });
    F.blob(4.4, 0.4, 6.4, 1.3, 0.9, 0, 0x5a3a22, 'wood');
    F.box(-9.6, 0.4, 5.4, 0.8, 1.0, 1.6, 0, timber, 'wood'); F.box(-9.6, 1.4, 5.4, 0.8, 0.3, 1.6, 0, hide2, 'cloth');
    F.rod(-9.5, 0.4, -6.4, -9.5, 3.2, -6.4, 0.07, timber, 'wood'); F.rod(-9.5, 3.1, -6.4, -9.5, 3.1, 0.4, 0.03, 0x6b5a3a, 'rope');
    for (let k = 0; k < 3; k++) F.box(-9.5, 1.9, -5.3 + k * 2.1, 0.04, 1.2, 1.6, 0, k % 2 ? hide : hide2, 'cloth');
  }
});

ASSET({
  key: 'voth_bldg_brewery', name: 'Brewery', culture: 'voth', family: 'industrial', types: ['industry', 'tavern'],
  districts: ['common', 'industry'], wealth: [0.3, 0.6], w: 19.6, d: 15, h: 15.6, variants: 1,
  ix: { block: [0, -1, 16, 12], y: 0.5, h: 8.2, storeys: 2 },
  build: function (F) {
    const c = F.pick([0x9a8a70, 0x8e7e66, 0xa49276]), trim = shade(c, -0.16), dark = shade(c, -0.3);
    const doorC = 0x231c15, timber = 0x4a3a28, roofC = 0x6a4a36, copper = 0xa8683a, iron = 0x3a3630, glow = 0xffcf87;
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, doorC, 'wood');
      F.box(cx + n[0] * 0.14, cy - 0.2, cz + n[1] * 0.14, flat ? ww + 0.4 : 0.7, 0.2, flat ? 0.7 : ww + 0.4, 0, trim, 'stone');
    }
    F.box(0, 0, -1, 16.8, 0.5, 12.8, 0, dark, 'stone');
    F.box(0, 0.5, -1, 16, 4.4, 12, 0, c, 'stone');
    F.box(0, 4.9, -1, 16.3, 0.3, 12.3, 0, trim, 'stone');
    F.box(0, 5.2, -1, 16, 3.5, 12, 0, shade(c, 0.05), 'stone');
    F.box(0, 8.7, -1, 16.4, 0.35, 12.4, 0, trim, 'stone');
    F.pyrRoof(0, 9.05, -1, 17, 3.0, 13, 0, roofC, 'roof');
    /* the copper house rising through the roof at the back: its drum, its dome and the flue */
    F.cyl(4.5, 8.7, -4.2, 2.2, 3.2, 0, shade(c, -0.05), 'stone');
    F.dome(4.5, 11.9, -4.2, 2.3, 1.7, 0, copper, 'metal');
    F.cyl(4.5, 13.4, -4.2, 0.45, 2.2, 0, iron, 'metal');
    F.box(-5.5, 9.05, -5.0, 1.4, 5.0, 1.4, 0, dark, 'stone'); F.box(-5.5, 14.05, -5.0, 1.8, 0.4, 1.8, 0, trim, 'stone');
    /* the cart doors and the tap-room door, a hanging barrel sign */
    F.box(-3.5, 0.5, 5.05, 4.2, 4.0, 0.3, 0, dark, 'stone');
    [-1, 1].forEach(function (s) { F.box(-3.5 + s * 1.0, 0.5, 5.2, 1.9, 3.6, 0.2, 0, doorC, 'wood'); });
    F.box(3.5, 0.5, 5.05, 1.8, 2.8, 0.3, 0, doorC, 'wood'); F.box(3.5, 3.3, 5.1, 2.3, 0.3, 0.6, 0, trim, 'stone');
    F.rod(5.0, 4.4, 5.1, 5.0, 4.4, 6.0, 0.06, iron, 'metal');
    F.cyl(5.0, 3.2, 6.0, 0.42, 1.0, 0, 0x6a4a2a, 'wood'); F.cyl(5.0, 3.5, 6.0, 0.44, 0.08, 0, iron, 'metal');
    F.rod(2.0, 3.8, 5.1, 2.0, 3.8, 5.6, 0.05, iron, 'metal'); F.ball(2.0, 3.55, 5.6, 0.26, glow, 'glow');
    [-5.5, -1.5, 1.5, 5.5].forEach(function (px) { W(px, 6.0, 5.05, 1.1, 1.6, 0); W(px, 1.9, -7.05, 1.1, 1.4, 1); W(px, 6.0, -7.05, 1.1, 1.6, 1); });
    [-4.5, 0, 3.5].forEach(function (pz) { W(8.05, 1.9, pz, 1.1, 1.4, 2); W(-8.05, 1.9, pz, 1.1, 1.4, 3); W(8.05, 6.0, pz, 1.1, 1.6, 2); W(-8.05, 6.0, pz, 1.1, 1.6, 3); });
    /* the yard: barrels racked and stacked, sacks of grain, a malt kiln's hearth by the flank */
    for (let k = 0; k < 4; k++) { F.cyl(-9.0, 0.5, -4.5 + k * 1.5, 0.6, 1.2, 0, 0x5a4a34, 'wood'); F.cyl(-9.0, 1.1, -4.5 + k * 1.5, 0.62, 0.08, 0, iron, 'metal'); }
    for (let k = 0; k < 3; k++) { F.cyl(-9.0, 1.7, -3.75 + k * 1.5, 0.6, 1.2, 0, 0x5a4a34, 'wood'); }
    [[8.9, 5.6], [9.5, 6.4], [8.6, 6.6]].forEach(function (p) { F.blob(p[0], 0.5, p[1], 0.5, 0.7, 0, 0xc2a56a, 'cloth'); });
    F.box(9.3, 0.5, -5.2, 1.4, 1.2, 2.2, 0, dark, 'stone'); F.blob(9.3, 1.7, -5.2, 0.4, 0.4, 0, 0xffb066, 'glow');
  }
});

ASSET({
  key: 'voth_bldg_butcher', name: "Butcher's Shop", culture: 'voth', family: 'trade', types: ['shop', 'dwelling-single'],
  districts: ['common', 'market'], wealth: [0.25, 0.55], w: 12.4, d: 12.8, h: 11.2, variants: 1,
  ix: { block: [0, -1, 10, 9], y: 0.4, h: 7.0, storeys: 2 },
  build: function (F) {
    const c = F.pick([0xa89478, 0x9c8a70, 0xb09c80]), trim = shade(c, -0.18), dark = shade(c, -0.32);
    const doorC = 0x231c15, timber = 0x4a3a28, roofC = 0x7a5038, iron = 0x3a3630, meat = 0x8a2f2a, fat = 0xd8c8a8, tile = 0xd8d2c0;
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, doorC, 'wood');
      F.box(cx + n[0] * 0.14, cy - 0.2, cz + n[1] * 0.14, flat ? ww + 0.4 : 0.7, 0.2, flat ? 0.7 : ww + 0.4, 0, trim, 'stone');
    }
    F.box(0, 0, -1, 10.8, 0.4, 9.8, 0, dark, 'stone');
    F.box(0, 0.4, -1, 10, 3.7, 9, 0, c, 'stone');
    F.box(0, 4.1, -1, 10.3, 0.3, 9.3, 0, trim, 'stone');
    F.box(0, 4.4, -1, 10, 3.0, 9, 0, shade(c, 0.05), 'stone');
    F.box(0, 7.4, -1, 10.4, 0.3, 9.4, 0, trim, 'stone');
    F.pyrRoof(0, 7.7, -1, 11, 2.8, 10, 0, roofC, 'roof');
    F.box(3.2, 7.7, -3.5, 0.9, 2.6, 0.9, 0, dark, 'stone');
    /* the shop front: a wide opening with a tiled counter under an awning, meat on hooks from the awning rail */
    F.box(-1.0, 0.4, 3.55, 6.4, 3.0, 0.2, 0, 0x14110d, 'wood');
    F.box(-1.0, 0.4, 4.2, 6.2, 1.0, 1.1, 0, tile, 'stone');
    F.box(-1.0, 1.4, 4.2, 6.4, 0.1, 1.2, 0, shade(tile, -0.1), 'stone');
    F.box(-1.0, 3.5, 5.0, 7.0, 0.12, 2.4, 0, 0x8a2f2a, 'cloth');
    [-4.4, 2.4].forEach(function (px) { F.rod(px, 0.4, 6.1, px, 3.5, 6.1, 0.08, timber, 'wood'); });
    F.rod(-4.0, 3.2, 5.2, 2.0, 3.2, 5.2, 0.05, iron, 'metal');
    for (let k = 0; k < 5; k++) { F.rod(-3.4 + k * 1.2, 3.2, 5.2, -3.4 + k * 1.2, 2.8, 5.2, 0.02, iron, 'metal'); F.ell(-3.4 + k * 1.2, 2.45, 5.2, 0.28, 0.4, 0.2, 0, k % 2 ? meat : shade(meat, -0.1), 'cloth'); }
    F.box(3.9, 0.4, 3.55, 1.6, 2.7, 0.2, 0, doorC, 'wood'); F.box(3.9, 3.1, 3.6, 2.0, 0.3, 0.5, 0, trim, 'stone');
    [-3, 0, 3].forEach(function (px) { W(px, 5.2, 3.55, 1.0, 1.4, 0); W(px, 1.7, -5.55, 0.9, 1.1, 1); W(px, 5.2, -5.55, 1.0, 1.4, 1); });
    [-3.5, 1].forEach(function (pz) { W(5.05, 1.7, pz, 0.9, 1.1, 2); W(-5.05, 1.7, pz, 0.9, 1.1, 3); W(5.05, 5.2, pz, 1.0, 1.4, 2); W(-5.05, 5.2, pz, 1.0, 1.4, 3); });
    /* the yard behind: a chopping block, a salting trough, a smoke house */
    F.cyl(-3, 0.4, -7.2, 0.5, 0.9, 0, 0x6a4a2a, 'wood'); F.box(-3, 1.3, -7.2, 0.12, 0.3, 0.6, 0.6, iron, 'metal');
    F.box(0.5, 0.4, -7.3, 2.6, 0.7, 0.9, 0, timber, 'wood'); F.box(0.5, 1.1, -7.3, 2.4, 0.05, 0.7, 0, fat, 'stone');
    F.box(4.4, 0.4, -7.0, 1.8, 2.2, 1.8, 0, dark, 'stone'); F.pyrRoof(4.4, 2.6, -7.0, 2.2, 0.9, 2.2, 0, roofC, 'roof');
  }
});

ASSET({
  key: 'voth_bldg_bakery', name: 'Bakery', culture: 'voth', family: 'trade', types: ['shop', 'dwelling-single'],
  districts: ['common', 'market'], wealth: [0.25, 0.55], w: 15.4, d: 12.4, h: 11.8, variants: 1,
  ix: { block: [-1.5, -0.5, 11, 10], y: 0.4, h: 7.0, storeys: 2 },
  build: function (F) {
    const c = F.pick([0xc0ac8c, 0xb4a084, 0xc8b496]), trim = shade(c, -0.18), dark = shade(c, -0.32);
    const doorC = 0x231c15, timber = 0x4a3a28, roofC = 0x7a5038, iron = 0x3a3630, bread = 0xc08a48, glow = 0xffb066;
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, doorC, 'wood');
      F.box(cx + n[0] * 0.14, cy - 0.2, cz + n[1] * 0.14, flat ? ww + 0.4 : 0.7, 0.2, flat ? 0.7 : ww + 0.4, 0, trim, 'stone');
    }
    F.box(-1.5, 0, -0.5, 11.8, 0.4, 10.8, 0, dark, 'stone');
    F.box(-1.5, 0.4, -0.5, 11, 3.7, 10, 0, c, 'stone');
    F.box(-1.5, 4.1, -0.5, 11.3, 0.3, 10.3, 0, trim, 'stone');
    F.box(-1.5, 4.4, -0.5, 11, 3.0, 10, 0, shade(c, 0.05), 'stone');
    F.box(-1.5, 7.4, -0.5, 11.4, 0.3, 10.4, 0, trim, 'stone');
    F.pyrRoof(-1.5, 7.7, -0.5, 12, 2.8, 11, 0, roofC, 'roof');
    /* the oven house on the flank: a vaulted brick oven under its own dome, the flue rising past the eaves */
    F.box(6.0, 0.4, -1.5, 4.0, 3.2, 6.0, 0, shade(c, -0.08), 'stone');
    F.dome(6.0, 3.6, -1.5, 2.2, 1.6, 0, 0x8a5a3a, 'stone');
    F.box(6.0, 3.2, -4.0, 1.0, 7.4, 1.0, 0, dark, 'stone'); F.box(6.0, 10.6, -4.0, 1.4, 0.4, 1.4, 0, trim, 'stone');
    F.box(6.0, 0.9, 1.55, 1.2, 1.0, 0.2, 0, 0x1a1410, 'stone'); F.blob(6.0, 1.1, 1.5, 0.45, 0.4, 0, glow, 'glow');
    F.box(6.0, 0.4, 2.4, 2.2, 0.9, 1.2, 0, dark, 'stone');
    /* the shop window with its bread shelf and an awning, the door, a wheat-sheaf sign */
    F.box(-3.5, 0.4, 4.55, 4.4, 2.6, 0.2, 0, 0x14110d, 'wood');
    F.box(-3.5, 1.1, 4.85, 4.2, 0.1, 0.6, 0, timber, 'wood');
    for (let k = 0; k < 6; k++) F.ell(-5.2 + k * 0.68, 1.3, 4.85, 0.26, 0.14, 0.18, 0, k % 2 ? bread : shade(bread, -0.12), 'cloth');
    F.box(-3.5, 3.2, 5.6, 5.4, 0.12, 2.0, 0, 0xb08d3c, 'cloth');
    F.box(1.5, 0.4, 4.55, 1.6, 2.7, 0.2, 0, doorC, 'wood'); F.box(1.5, 3.1, 4.6, 2.0, 0.3, 0.5, 0, trim, 'stone');
    F.rod(3.1, 4.2, 4.6, 3.1, 4.2, 5.5, 0.05, iron, 'metal'); F.cyl(3.1, 3.3, 5.5, 0.35, 0.9, 0, 0xc8a050, 'cloth');
    [-5, -1.5, 2].forEach(function (px) { W(px, 5.2, 4.55, 1.0, 1.4, 0); W(px, 1.7, -5.55, 0.9, 1.1, 1); W(px, 5.2, -5.55, 1.0, 1.4, 1); });
    [-3, 2].forEach(function (pz) { W(-7.05, 1.7, pz, 0.9, 1.1, 3); W(-7.05, 5.2, pz, 1.0, 1.4, 3); W(4.05, 5.2, pz, 1.0, 1.4, 2); });
    /* a firewood stack and flour sacks by the oven, a cooling rack by the door */
    for (let k = 0; k < 3; k++) F.box(6.0, 0.4 + k * 0.35, -5.4, 3.4, 0.35, 0.9, 0, shade(timber, 0.05 * k), 'wood');
    [[8.5, 0.2], [8.6, 1.1]].forEach(function (p) { F.blob(p[0], 0.4, p[1], 0.45, 0.6, 0, 0xe0d8c8, 'cloth'); });
    F.box(3.0, 0.4, 6.0, 1.4, 1.2, 0.5, 0, timber, 'wood');
  }
});

ASSET({
  key: 'voth_bldg_power_station', name: 'Power Station', culture: 'voth', family: 'industrial', types: ['industry', 'infrastructure'],
  districts: ['industry'], wealth: [0.3, 0.6], w: 46, d: 34, h: 27.5, variants: 1,
  /* owner, 2026-10-12: "make a larger power house": its turbine hall holds the census's stokers and engineers */
  ix: { block: [0, -2, 40, 22], y: 0.6, h: 10, storeys: 2 },
  build: function (F) {
    const c = F.pick([0x6e665c, 0x756c60, 0x665e55]), trim = shade(c, -0.18), dark = shade(c, -0.34);
    const doorC = 0x1c1915, iron = 0x3a3630, copper = 0xa8683a, roofC = 0x4e4a46, glass = 0x2a3a3a, glow = 0xffcf87;
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    function W(cx, cy, cz, ww, wh, s) {
      const n = nrm(s), flat = n[1] !== 0;
      F.box(cx, cy, cz, flat ? ww : 0.3, wh, flat ? 0.3 : ww, 0, glass, 'stone');
      F.box(cx + n[0] * 0.14, cy - 0.25, cz + n[1] * 0.14, flat ? ww + 0.5 : 0.8, 0.25, flat ? 0.8 : ww + 0.5, 0, trim, 'stone');
      F.box(cx + n[0] * 0.14, cy + wh, cz + n[1] * 0.14, flat ? ww + 0.5 : 0.8, 0.35, flat ? 0.8 : ww + 0.5, 0, trim, 'stone');
    }
    /* the plinth and the turbine hall: two storeys under a clerestory, pilasters between tall windows */
    F.box(0, 0, -4, 46, 0.6, 30, 0, dark, 'stone');
    F.box(0, 0.6, -2, 40, 10, 22, 0, c, 'stone');
    F.box(0, 5.3, -2, 40.3, 0.3, 22.3, 0, trim, 'stone');
    F.box(0, 10.6, -2, 40.6, 0.45, 22.6, 0, trim, 'stone');
    F.box(0, 11.05, -2, 30, 2.4, 6, 0, shade(c, 0.05), 'stone');
    for (let k = -6; k <= 6; k++) F.box(k * 2.2, 11.6, 1.02, 1.2, 1.3, 0.2, 0, glass, 'stone');
    F.pyrRoof(0, 11.05, -2, 41, 2.6, 23, 0, roofC, 'roof');
    F.pyrRoof(0, 13.45, -2, 31, 1.6, 7, 0, shade(roofC, -0.1), 'roof');
    for (let k = -4; k <= 4; k++) {
      F.box(k * 4.6, 0.6, 9.1, 0.8, 10, 0.4, 0, trim, 'stone'); F.box(k * 4.6, 0.6, -13.1, 0.8, 10, 0.4, 0, trim, 'stone');
      if (k < 4) { W(k * 4.6 + 2.3, 1.8, 9.05, 2.4, 2.8, 0); W(k * 4.6 + 2.3, 6.2, 9.05, 2.4, 3.6, 0); W(k * 4.6 + 2.3, 6.2, -13.05, 2.4, 3.6, 1); }
    }
    [-9, -4.5, 0, 4.5].forEach(function (pz) { W(20.05, 6.2, pz, 2.4, 3.6, 2); W(-20.05, 6.2, pz, 2.4, 3.6, 3); W(20.05, 1.8, pz, 2.4, 2.8, 2); });
    /* the great doors on the front, the loading dock and its crane rail */
    [-6, 6].forEach(function (px) {
      F.box(px, 0.6, 9.05, 5.2, 6.2, 0.35, 0, dark, 'stone'); F.box(px, 0.6, 9.25, 4.4, 5.6, 0.2, 0, doorC, 'wood');
      F.box(px, 6.8, 9.2, 5.8, 0.5, 0.8, 0, trim, 'stone');
    });
    F.box(0, 0, 11.5, 22, 1.3, 4.6, 0, dark, 'stone');
    F.box(0, 1.3, 13.5, 22, 0.15, 0.6, 0, iron, 'metal');
    [-10, 10].forEach(function (px) { F.box(px, 1.3, 11.5, 0.5, 6.5, 0.5, 0, iron, 'metal'); });
    F.box(0, 7.8, 11.5, 21, 0.5, 0.5, 0, iron, 'metal');
    F.box(-6, 7.8, 11.5, 1.2, 0.8, 1.0, 0, shade(iron, 0.1), 'metal'); F.rod(-6, 7.8, 11.5, -6, 3.0, 11.5, 0.05, 0x6b5a3a, 'rope');
    /* the boiler house behind, its two chimneys, the coal bunker */
    F.box(-11, 0.6, -16.5, 16, 13, 7, 0, shade(c, -0.06), 'stone');
    F.box(-11, 13.6, -16.5, 16.4, 0.4, 7.4, 0, trim, 'stone');
    [-15.5, -6.5].forEach(function (px) {
      F.cyl(px, 0.6, -18.2, 1.5, 26, 0, shade(c, -0.12), 'stone');
      F.cyl(px, 24.0, -18.2, 1.75, 0.8, 0, trim, 'stone'); F.cyl(px, 26.6, -18.2, 1.2, 0.3, 0, iron, 'metal');
    });
    [-16, -11, -6].forEach(function (px) { W(px, 6.5, -20.05, 1.8, 3.0, 1); });
    F.box(-11, 0.6, -20.6, 8, 2.4, 1.6, 0, iron, 'metal');
    /* the fumarole vent house and the copper steam mains into the hall */
    F.box(12, 0.6, -16.5, 9, 6, 7, 0, shade(c, 0.04), 'stone');
    F.pyrRoof(12, 6.6, -16.5, 9.6, 2.2, 7.6, 0, roofC, 'roof');
    [9.5, 14.5].forEach(function (px) { F.cyl(px, 0.6, -20.4, 0.55, 9.5, 0, copper, 'metal'); F.cyl(px, 10.1, -20.4, 0.75, 0.5, 0, shade(copper, -0.15), 'metal'); });
    F.box(12, 4.2, -13.2, 0.9, 0.9, 1.0, 0, copper, 'metal');
    /* the cooling tanks on the flank, the conduit masts out front with their copper insulators */
    [[-21, -4], [-21, 3]].forEach(function (p) { F.cyl(p[0], 0.6, p[1], 2.4, 5.5, 0, shade(iron, 0.15), 'metal'); F.cyl(p[0], 6.1, p[1], 2.5, 0.3, 0, iron, 'metal'); });
    [-18, 18].forEach(function (px) {
      F.box(px, 0, 12.5, 0.6, 9.5, 0.6, 0, iron, 'metal'); F.box(px, 9.2, 12.5, 4.2, 0.3, 0.4, 0, iron, 'metal');
      [-1.6, 0, 1.6].forEach(function (dx) { F.cyl(px + dx, 9.5, 12.5, 0.18, 0.6, 0, copper, 'metal'); });
    });
    [-3, 3].forEach(function (px) { F.rod(px, 6.6, 9.4, px, 6.6, 10.2, 0.06, iron, 'metal'); F.ball(px, 6.3, 10.2, 0.3, glow, 'glow'); });
  }
});

/* ======================================================================
   The rest day's worship (owner, 2026-10-12: "3 [services] with half [attending]; make 2 new unique temple models to
   accomodate the halls and place one on the west side and one on the southeast side at the pre-street phase ... Make
   a house size chapel that can go in the villages"). Each temple's hall is its `ix` block: about 3,500 m2 of floor, a
   congregation of some 1,400 standing (the Voth city's simulation, 2.5 m2 a worshipper).
   ====================================================================== */
ASSET({
  key: 'voth_bldg_temple_ash', name: 'Temple of the Ash Saints', culture: 'voth', family: 'religious', types: ['temple', 'civic'],
  districts: ['temple', 'common'], wealth: [0.4, 0.9], w: 76, d: 80, h: 46, variants: 1,
  /* a Velothi stepped temple: the great square hall under three receding tiers and a drummed dome, four fire pylons at
     its corners, a pillared portico and a broad stair up its plinth */
  ix: { block: [0, -2, 60, 58], y: 1.6, h: 12, storeys: 1 },
  build: function (F) {
    const c = F.pick([0x8a7f6c, 0x857a66, 0x91866f]), trim = shade(c, -0.16), dark = shade(c, -0.32), lt = shade(c, 0.12);
    const domeC = 0xa08a4a, doorC = 0x1c1915, fire = 0xffa040, glow = 0xffcf87, gilt = 0xc9a24a;
    /* the plinth and its stair */
    F.box(0, 0, -2, 70, 1.6, 68, 0, dark, 'stone');
    for (let i = 0; i < 6; i++) F.box(0, 0, 33.2 + i * 0.55, 30 - i * 0.6, 1.6 - i * 0.27, 0.6, 0, i % 2 ? trim : shade(trim, 0.04), 'stone');
    /* the hall: a tapered square block, buttressed, its band of tall windows */
    F.frustum(0, 1.6, -2, 30, 28.8, 13, 0, c, 'stone', 4);
    F.box(0, 14.4, -2, 59, 0.6, 59, 0, trim, 'stone');
    /* the hall's faces lean in from 30 m at its foot to 28.8 m at 13 m: a buttress stands proud of each face every 8 m,
       a tall window between them set into the face where it stands (r(y) = 30 - 1.2 y / 13 from the hall's centre) */
    const rAt = function (y) { return 30 - 1.2 * y / 13; }, hz = -2;
    [[0, 1], [0, -1], [1, 0], [-1, 0]].forEach(function (n) {
      const along = n[0] ? [0, 1] : [1, 0];
      for (let k = -3; k <= 3; k++) {
        const u = k * 8, rb = rAt(6) + 0.5, bx = n[0] * rb + along[0] * u, bz = hz + n[1] * rb + along[1] * u;
        F.box(bx, 1.6, bz, n[0] ? 1.4 : 1.6, 12.8, n[0] ? 1.6 : 1.4, 0, trim, 'stone');                      /* the buttress */
        if (k < 3) {
          const rw = rAt(8.6) + 0.05, wx = n[0] * rw + along[0] * (u + 4), wz = hz + n[1] * rw + along[1] * (u + 4);
          F.box(wx, 5.5, wz, n[0] ? 0.7 : 1.8, 6.2, n[0] ? 1.8 : 0.7, 0, 0x2a2622, 'stone');                   /* the window */
          F.box(wx + n[0] * 0.2, 11.7, wz + n[1] * 0.2, n[0] ? 0.8 : 2.4, 0.4, n[0] ? 2.4 : 0.8, 0, trim, 'stone');
        }
      }
    });
    /* three receding tiers and the drum */
    F.frustum(0, 15, -2, 24, 21, 5, 0, shade(c, 0.04), 'stone', 4);
    F.box(0, 20, -2, 43, 0.5, 43, 0, trim, 'stone');
    F.frustum(0, 20.5, -2, 18, 15.5, 4.5, 0, shade(c, 0.07), 'stone', 4);
    F.box(0, 25, -2, 31.5, 0.5, 31.5, 0, trim, 'stone');
    F.cyl(0, 25.5, -2, 11, 5, 0, lt, 'stone');
    for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2; F.box(Math.sin(a) * 10.9, 26.6, -2 + Math.cos(a) * 10.9, 1.1, 2.6, 0.3, -a, 0x2a2622, 'stone'); }
    F.cyl(0, 30.5, -2, 11.6, 0.6, 0, trim, 'stone');
    F.dome(0, 31.1, -2, 11.2, 11, 0, domeC, 'roof');
    F.cyl(0, 42, -2, 1.2, 1.6, 0, gilt, 'metal'); F.cone(0, 43.6, -2, 1.0, 2.4, 0, gilt, 'metal');
    /* the four fire pylons at the hall's corners */
    [[-29, 25], [29, 25], [-29, -29], [29, -29]].forEach(function (p) {
      F.frustum(p[0], 1.6, p[1], 2.6, 1.7, 22, 0, shade(c, -0.05), 'stone', 4);
      F.box(p[0], 23.6, p[1], 4.2, 0.5, 4.2, 0, trim, 'stone');
      F.frustum(p[0], 24.1, p[1], 1.6, 2.2, 1.0, 0, 0x3a3630, 'metal', 8);
      F.ball(p[0], 25.4, p[1], 1.1, fire, 'glow');
    });
    /* the portico: eight pillars, an entablature, the bronze doors */
    for (let i = 0; i < 8; i++) { const x = -15.75 + i * 4.5; F.cyl(x, 1.6, 31.5, 0.8, 10.4, 0, lt, 'stone'); F.box(x, 1.6, 31.5, 2.0, 0.6, 2.0, 0, trim, 'stone'); }
    F.box(0, 12, 30.2, 36, 1.4, 5.4, 0, trim, 'stone');
    F.pyrRoof(0, 13.4, 30.2, 36.4, 3.2, 5.8, 0, shade(domeC, -0.25), 'roof');
    F.box(0, 1.6, 27.3, 9, 9.5, 0.6, 0, dark, 'stone');
    F.box(0, 1.6, 27.65, 7.2, 8.6, 0.25, 0, 0x6b4a2a, 'metal');
    [-1, 1].forEach(function (s) { F.box(s * 7, 1.6, 27.4, 2.4, 6, 0.5, 0, doorC, 'wood'); F.rod(s * 6, 9, 33, s * 6, 7.8, 33, 0.05, 0x3a2f22, 'metal'); F.ball(s * 6, 7.5, 33, 0.35, glow, 'glow'); });
    /* the sacristy at the back */
    F.box(0, 1.6, -35, 22, 8, 6, 0, shade(c, -0.04), 'stone');
    F.box(0, 9.6, -35, 22.4, 0.5, 6.4, 0, trim, 'stone');
  }
});
ASSET({
  key: 'voth_bldg_temple_tide', name: 'Temple of the Tide Mother', culture: 'voth', family: 'religious', types: ['temple', 'civic'],
  districts: ['temple', 'common', 'harbor'], wealth: [0.4, 0.9], w: 82, d: 76, h: 40, variants: 1,
  /* a Hlaalu basilica: the long nave and its aisles under copper hip roofs and a clerestory, an apse at the head, a
     square bell-and-fire tower beside the front, a colonnaded forecourt with a basin */
  ix: { block: [0, -6, 64, 54], y: 1.2, h: 11, storeys: 1 },
  build: function (F) {
    const c = F.pick([0xb8ab90, 0xb0a286, 0xc0b398]), trim = shade(c, -0.2), dark = shade(c, -0.38), copper = 0x5f7a5c, wood = 0x5a3e2a, glass = 0x2a3a46, glow = 0xffcf87, gilt = 0xc9a24a;
    F.box(0, 0, -1.5, 76, 1.2, 75, 0, dark, 'stone');                                  /* the plinth, the forecourt on it */
    /* the aisles and the nave */
    F.box(0, 1.2, -6, 64, 9, 54, 0, c, 'stone');
    F.box(0, 10.2, -6, 64.6, 0.5, 54.6, 0, trim, 'stone');
    F.hipRoof(0, 10.7, -6, 66, 4.5, 56, 0, copper, 'roof');
    F.box(0, 12.2, -6, 24, 9, 54, 0, shade(c, 0.05), 'stone');                          /* the clerestory */
    for (let k = -6; k <= 6; k++) [-1, 1].forEach(function (s) { F.box(s * 12.05, 15, -6 + k * 4, 0.3, 3.6, 2.0, 0, glass, 'stone'); });
    F.box(0, 21.2, -6, 24.6, 0.5, 54.6, 0, trim, 'stone');
    F.hipRoof(0, 21.7, -6, 26, 6.5, 56, 0, shade(copper, 0.06), 'roof');
    for (let k = -6; k <= 6; k++) [-1, 1].forEach(function (s) {
      F.box(s * 32.2, 1.2, -6 + k * 4, 0.8, 9, 0.8, 0, trim, 'stone');
      if (k < 6) { F.box(s * 32.05, 3.2, -4 + k * 4, 0.3, 5.2, 1.8, 0, glass, 'stone'); F.box(s * 32.3, 8.4, -4 + k * 4, 0.6, 0.4, 2.4, 0, trim, 'stone'); }
    });
    /* the apse at the head */
    F.cyl(0, 1.2, -33, 14, 16, 0, shade(c, 0.03), 'stone');
    F.dome(0, 17.2, -33, 14.4, 7, 0, copper, 'roof');
    for (let i = 0; i < 9; i++) { const a = Math.PI + (i - 4) * 0.28; F.box(Math.sin(a) * 13.9, 4, -33 + Math.cos(a) * 13.9, 1.4, 6, 0.3, -a, glass, 'stone'); }
    /* the west front: a gabled screen with a rose window and three doors */
    F.box(0, 1.2, 21.2, 66, 12, 0.8, 0, shade(c, 0.06), 'stone');
    F.pyrRoof(0, 13.2, 21.2, 26, 9, 1.2, 0, shade(c, 0.06), 'stone');
    F.cyl(0, 13, 21.65, 3.2, 0.3, 0, trim, 'stone'); F.cyl(0, 13.1, 21.8, 2.6, 0.2, 0, glass, 'stone');
    [-14, 0, 14].forEach(function (x, i) { F.box(x, 1.2, 21.65, i === 1 ? 6 : 4, i === 1 ? 8 : 6, 0.3, 0, wood, 'wood'); F.box(x, i === 1 ? 9.2 : 7.2, 21.8, i === 1 ? 7 : 5, 0.6, 0.6, 0, trim, 'stone'); });
    /* the tower beside the front */
    F.box(36, 1.2, 14, 10, 28, 10, 0, shade(c, -0.03), 'stone');
    for (let y = 8; y < 28; y += 7) F.box(36, y, 14, 10.4, 0.4, 10.4, 0, trim, 'stone');
    [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(function (n) { F.box(36 + n[0] * 5.05, 23, 14 + n[1] * 5.05, n[0] ? 0.3 : 3, 3.5, n[0] ? 3 : 0.3, 0, 0x2a2622, 'stone'); });
    F.hipRoof(36, 29.2, 14, 11, 6, 11, 0, copper, 'roof');
    F.cone(36, 35.2, 14, 0.5, 3, 0, gilt, 'metal'); F.ball(36, 25, 14, 1.0, 0xffa040, 'glow');
    /* the forecourt: a colonnade on three sides, the basin */
    for (let i = 0; i <= 10; i++) { const x = -30 + i * 6; F.cyl(x, 1.2, 33.5, 0.45, 5, 0, shade(c, 0.1), 'stone'); }
    [-1, 1].forEach(function (s) { for (let i = 1; i < 3; i++) F.cyl(s * 30, 1.2, 33.5 - i * 5.5, 0.45, 5, 0, shade(c, 0.1), 'stone'); });
    F.box(0, 6.2, 33.5, 61, 0.7, 2.2, 0, trim, 'stone');
    F.cyl(0, 1.2, 27.5, 4, 0.7, 0, trim, 'stone'); F.cyl(0, 1.55, 27.5, 3.5, 0.4, 0, 0x3f5e60, 'water');
    F.cyl(0, 1.2, 27.5, 0.5, 2.6, 0, shade(c, 0.1), 'stone'); F.ball(0, 4.1, 27.5, 0.6, gilt, 'metal');
    [-1, 1].forEach(function (s) { F.rod(s * 5, 6.9, 33.5, s * 5, 5.6, 33.5, 0.05, 0x3a2f22, 'metal'); F.ball(s * 5, 5.3, 33.5, 0.35, glow, 'glow'); });
  }
});
ASSET({
  key: 'voth_bldg_village_chapel', name: 'Village chapel', culture: 'voth', family: 'religious', types: ['temple', 'dwelling-single'],
  districts: ['village', 'farm'], wealth: [0, 0.5], w: 14, d: 11, h: 9.5, variants: 1,
  /* a house-sized chapel for the villages: a plastered nave with a low dome, a bell cote over the door, a porch */
  ix: { block: [0, -0.5, 11, 8], y: 0.4, h: 4.6, storeys: 1 },
  build: function (F) {
    const c = F.pick([0xb8a88a, 0xc0b092, 0xae9e80]), trim = shade(c, -0.22), dark = shade(c, -0.36), domeC = 0x8f7a54, wood = 0x5a3e2a, glow = 0xffcf87;
    F.box(0, 0, -0.5, 12, 0.4, 9, 0, dark, 'stone');
    F.box(0, 0.4, -0.5, 11, 4.6, 8, 0, c, 'plaster');
    F.box(0, 5, -0.5, 11.3, 0.3, 8.3, 0, trim, 'stone');
    F.cyl(0, 5.3, -0.5, 3, 0.8, 0, shade(c, 0.05), 'plaster');
    F.dome(0, 6.1, -0.5, 3.1, 2.4, 0, domeC, 'roof');
    F.ball(0, 8.6, -0.5, 0.18, 0xc9a24a, 'metal');
    /* the bell cote over the door */
    F.box(0, 5.3, 3.3, 2.4, 2.2, 0.6, 0, shade(c, 0.05), 'plaster');
    F.box(0, 5.9, 3.3, 1.0, 1.1, 0.7, 0, 0x2a2622, 'stone');
    F.cyl(0, 6.1, 3.3, 0.32, 0.6, 0, 0x8a6a3a, 'metal');
    F.pyrRoof(0, 7.5, 3.3, 2.8, 0.9, 1.0, 0, domeC, 'roof');
    /* the porch and the door */
    F.box(0, 0.4, 3.55, 2.2, 3.0, 0.15, 0, wood, 'wood');
    F.box(0, 0.4, 4.6, 4, 0.2, 2.2, 0, trim, 'stone');
    [-1.6, 1.6].forEach(function (x) { F.box(x, 0.6, 5.4, 0.3, 2.8, 0.3, 0, wood, 'wood'); });
    F.box(0, 3.4, 4.6, 4.2, 0.25, 2.4, 0, wood, 'wood');
    F.ball(1.2, 2.9, 3.7, 0.12, glow, 'glow');
    /* windows down the flanks */
    [-3, 0, 3].forEach(function (z) { [-1, 1].forEach(function (s) { F.box(s * 5.55, 1.8, z - 0.5, 0.15, 1.8, 0.8, 0, 0x2a2622, 'stone'); F.box(s * 5.62, 3.7, z - 0.5, 0.2, 0.25, 1.1, 0, trim, 'stone'); }); });
  }
});
ASSET({
  key: 'voth_bldg_village_shrine', name: 'Village shrine', culture: 'voth', family: 'religious', types: ['temple'],
  districts: ['village', 'farm', 'poor', 'common'], wealth: [0, 0.6], w: 26, d: 22, h: 12, variants: 1,
  /* a village-sized shrine (owner, 2026-10-12: "a couple village size shrines" for the rest day's overflow): a walled
     precinct on a low platform, a pillared hall at its back under a hipped roof and a lantern cupola, the forecourt
     before it with a stele, an offering basin and two braziers, a gate in its front wall */
  ix: { block: [0, -4.5, 20.6, 10.6], y: 0.5, h: 5.4, storeys: 1 },
  build: function (F) {
    const c = F.pick([0xb4a284, 0xbcab8c, 0xa99878]), trim = shade(c, -0.22), dark = shade(c, -0.38), roofC = 0x7c5a3a, domeC = 0x8f7a54, wood = 0x5a3e2a, glow = 0xffcf87, gilt = 0xc9a24a, soot = 0x2a2622;
    F.box(0, 0, 0, 26, 0.5, 22, 0, dark, 'stone');                                        /* the platform */
    /* the hall */
    F.box(0, 0.5, -4.5, 22, 5.5, 12, 0, c, 'plaster');
    F.box(0, 0.5, -4.5, 22.4, 0.5, 12.4, 0, trim, 'stone');                               /* its plinth course */
    F.box(0, 6, -4.5, 22.6, 0.4, 12.6, 0, trim, 'stone');                                 /* the cornice */
    F.pyrRoof(0, 6.4, -4.5, 22.6, 2.6, 12.6, 0, roofC, 'roof');
    F.cyl(0, 8.1, -4.5, 1.5, 1.4, 0, shade(c, 0.05), 'plaster');                           /* the lantern cupola */
    [0, 1, 2, 3, 4, 5].forEach(function (i) { const a = i / 6 * TAU; F.box(Math.cos(a) * 1.5, 8.5, -4.5 + Math.sin(a) * 1.5, 0.35, 0.6, 0.12, -(a + TAU / 4), glow, 'glow'); });
    F.dome(0, 9.5, -4.5, 1.6, 1.4, 0, domeC, 'roof');
    F.ball(0, 11.1, -4.5, 0.22, gilt, 'metal');
    /* pilasters and windows on the flanks and the back */
    [-1, 1].forEach(function (s) {
      [-9, -4.5, 0].forEach(function (z) { F.box(s * 11.05, 0.5, z, 0.3, 5.5, 0.7, 0, trim, 'stone'); });
      [-6.75, -2.25].forEach(function (z) { F.box(s * 11.05, 2.2, z, 0.15, 2.0, 1.2, 0, soot, 'stone'); F.box(s * 11.12, 4.4, z, 0.2, 0.25, 1.6, 0, trim, 'stone'); });
    });
    [-8, -4, 0, 4, 8].forEach(function (x) { F.box(x, 0.5, -10.55, 0.7, 5.5, 0.3, 0, trim, 'stone'); });
    [-6, -2, 2, 6].forEach(function (x) { F.box(x, 2.2, -10.55, 1.2, 2.0, 0.15, 0, soot, 'stone'); F.box(x, 4.4, -10.62, 1.6, 0.25, 0.2, 0, trim, 'stone'); });
    /* the portico: four columns, a deep lintel, the door between */
    [-6, -2, 2, 6].forEach(function (x) { F.cyl(x, 0.5, 2.9, 0.38, 4.7, 0, shade(c, 0.08), 'stone'); F.box(x, 5.2, 2.9, 1.0, 0.25, 1.0, 0, trim, 'stone'); });
    F.box(0, 5.45, 2.2, 15, 0.55, 2.4, 0, trim, 'stone');
    F.box(0, 6.0, 2.2, 15.4, 0.3, 2.7, 0, dark, 'stone');
    F.box(0, 0.5, 1.58, 3.0, 3.8, 0.15, 0, wood, 'wood');
    F.box(0, 4.3, 1.58, 3.6, 0.5, 0.2, 0, trim, 'stone');
    [-1, 1].forEach(function (s) { F.ball(s * 2.2, 3.4, 1.8, 0.16, glow, 'glow'); });
    /* the forecourt's walls and its gate */
    [-1, 1].forEach(function (s) {
      F.box(s * 12.6, 0.5, 6.2, 0.6, 1.2, 9.2, 0, c, 'plaster'); F.box(s * 12.6, 1.7, 6.2, 0.8, 0.15, 9.4, 0, trim, 'stone');
      F.box(s * 8.25, 0.5, 10.6, 8.1, 1.2, 0.6, 0, c, 'plaster'); F.box(s * 8.25, 1.7, 10.6, 8.3, 0.15, 0.8, 0, trim, 'stone');
      F.box(s * 3.9, 0.5, 10.6, 0.9, 2.6, 0.9, 0, trim, 'stone');                       /* the gate posts, a lamp on each */
      F.box(s * 3.9, 3.1, 10.6, 1.1, 0.2, 1.1, 0, dark, 'stone');
      F.ball(s * 3.9, 3.55, 10.6, 0.3, glow, 'glow');
    });
    /* the stele, the offering basin, two braziers */
    F.box(0, 0.5, 6.0, 1.6, 0.4, 1.0, 0, dark, 'stone');
    F.box(0, 0.9, 6.0, 1.0, 2.6, 0.45, 0, shade(c, 0.12), 'stone');
    F.pyrRoof(0, 3.5, 6.0, 1.2, 0.5, 0.65, 0, trim, 'stone');
    F.box(0, 2.6, 6.24, 0.5, 0.5, 0.05, 0, gilt, 'metal');
    F.cyl(0, 0.5, 8.3, 1.0, 0.55, 0, trim, 'stone'); F.cyl(0, 1.0, 8.3, 0.8, 0.08, 0, 0x3f5e60, 'water');
    [-1, 1].forEach(function (s) {
      F.cyl(s * 5, 0.5, 6.5, 0.22, 1.3, 0, 0x3a2f22, 'metal'); F.cyl(s * 5, 1.8, 6.5, 0.5, 0.25, 0, 0x3a2f22, 'metal');
      F.ball(s * 5, 2.15, 6.5, 0.3, glow, 'glow');
    });
  }
});
ASSET({
  key: 'voth_bldg_shipwright', name: "Shipwright's Dock", culture: 'voth', family: 'industrial', types: ['workshop', 'shop', 'infrastructure'],
  districts: ['harbour', 'river port'], wealth: [0.2, 0.6], w: 30, d: 40, h: 14, variants: 1,
  /* the owner, 2026-10-13: "a shipwright's dock that constructs ships and also sells oars, kayaks". The yard on the
     shore (its back, -z, to the street), a slipway stepping down into the water (+z) with a hull on the stocks, the
     sheerlegs over it, a timber shed with a sawpit and a steam box, and the shop at the landward corner: oars and
     kayaks racked outside it for sale */
  ix: { block: [8.5, -14.5, 10, 9], y: 0.5, h: 4.4, storeys: 1 },
  build: function (F) {
    const c = F.pick([0x8a7a62, 0x92826a]), trim = shade(c, -0.22), dark = shade(c, -0.36), timber = 0x5c4630, plank = 0x7a5e3e, pale = 0xa48a62;
    const roofC = 0x6a4a32, doorC = 0x2a2018, rope = 0x8a7350, iron = 0x3a3630, glow = 0xffcf87;
    /* the yard: a stone-edged apron on the shore */
    F.box(0, 0, -9, 30, 0.5, 22, 0, dark, 'stone');
    F.box(0, 0.5, -19.7, 30, 0.4, 0.6, 0, trim, 'stone');
    /* the slipway: two timber ways stepping down into the water, the hull's cradle on them */
    for (let k = 0; k < 9; k++) {
      const z = 1 + k * 2.2, y = -0.25 * k;
      [-2.2, 2.2].forEach(function (x) { F.box(x, y - 0.4, z, 0.7, 0.9, 2.3, 0, timber, 'wood'); });
      F.box(0, y - 0.6, z, 6.4, 0.3, 2.0, 0, shade(timber, -0.15), 'wood');
    }
    /* the hull on the stocks: the keel, stem and sternpost, the frames, the lower strakes planked */
    const hz0 = -4, hz1 = 15, hy = 1.0;
    F.box(0, hy - 0.4, (hz0 + hz1) / 2, 0.5, 0.5, hz1 - hz0, 0, timber, 'wood');
    F.box(0, hy, hz1 + 0.3, 0.5, 5.0, 0.6, 0, timber, 'wood');
    F.box(0, hy, hz0 - 0.2, 0.5, 4.2, 0.6, 0, timber, 'wood');
    for (let k = 1; k < 9; k++) {
      const z = hz0 + k * (hz1 - hz0) / 9, beam = 2.6 * Math.sin(Math.PI * k / 9) + 0.6;
      [-1, 1].forEach(function (s) {
        F.rod(0, hy, z, s * beam * 0.8, hy + 1.2, z, 0.1, pale, 'wood');
        F.rod(s * beam * 0.8, hy + 1.2, z, s * beam, hy + 3.6, z, 0.1, pale, 'wood');
      });
      if (k > 1 && k < 8) [-1, 1].forEach(function (s) { F.box(s * beam * 0.62, hy + 0.7, z, 0.12, 1.2, (hz1 - hz0) / 9 + 0.1, 0, plank, 'wood'); });
    }
    [-1, 1].forEach(function (s) { for (let k = 0; k < 4; k++) F.box(s * 3.4, -0.3, hz0 + 2 + k * 4.5, 0.3, hy + 0.6, 0.3, 0, iron, 'metal'); });   /* the shores propping it */
    /* the sheerlegs over the slip, a block and tackle */
    F.rod(-5, 0.5, 2, 0, 13.4, 5, 0.18, timber, 'wood'); F.rod(5, 0.5, 2, 0, 13.4, 5, 0.18, timber, 'wood');
    F.rod(0, 13.4, 5, 0, 0.5, -6, 0.06, rope, 'rope'); F.rod(0, 13.4, 5, 0, 5.2, 5, 0.04, rope, 'rope');
    F.box(0, 4.6, 5, 0.5, 0.7, 0.4, 0, iron, 'metal');
    /* the timber shed: an open front, the sawpit, the steam box, a stack of planks */
    F.box(-9.5, 0.5, -13, 10, 0.2, 12, 0, shade(dark, 0.08), 'stone');
    [[-14.3, -18.8], [-4.7, -18.8], [-14.3, -7.2], [-4.7, -7.2]].forEach(function (p) { F.box(p[0], 0.5, p[1], 0.5, 5.4, 0.5, 0, timber, 'wood'); });
    F.box(-9.5, 0.5, -18.9, 9.6, 4.0, 0.25, 0, plank, 'wood');
    F.box(-14.4, 0.5, -13, 0.25, 4.0, 11.6, 0, plank, 'wood');
    F.pyrRoof(-9.5, 5.9, -13, 11, 2.0, 13, 0, roofC, 'roof');
    F.box(-9.5, 0.3, -11, 1.2, 0.3, 6, 0, doorC, 'wood');                                          /* the sawpit and its log */
    F.box(-9.5, 0.95, -11, 0.7, 0.7, 5.5, 0, timber, 'wood');
    F.box(-6.6, 0.7, -16.5, 1.2, 1.2, 4.4, 0, shade(timber, 0.1), 'wood'); F.cyl(-6.6, 1.9, -14.6, 0.25, 1.8, 0, iron, 'metal');
    F.ball(-6.6, 3.9, -14.6, 0.35, 0xd8d0c4, 'glow');
    for (let k = 0; k < 5; k++) F.box(-12.4, 0.7 + k * 0.28, -14, 2.6, 0.24, 6.5 - k * 0.4, 0, k % 2 ? plank : pale, 'wood');
    /* the shop: plastered, a door to the street, a sign, a window to the yard */
    F.box(8.5, 0.5, -14.5, 10, 4.4, 9, 0, c, 'plaster');
    F.box(8.5, 4.9, -14.5, 10.4, 0.3, 9.4, 0, trim, 'stone');
    F.pyrRoof(8.5, 5.2, -14.5, 10.6, 2.4, 9.6, 0, roofC, 'roof');
    F.box(8.5, 0.5, -19.05, 1.8, 2.8, 0.2, 0, doorC, 'wood'); F.box(8.5, 3.5, -19.1, 2.6, 0.35, 0.25, 0, trim, 'stone');
    F.box(8.5, 3.9, -19.25, 2.2, 0.8, 0.12, 0, plank, 'wood');
    F.ball(10.2, 3.2, -19.3, 0.16, glow, 'glow');
    [5.5, 11.5].forEach(function (x) { F.box(x, 2.0, -9.95, 1.4, 1.4, 0.15, 0, doorC, 'stone'); F.box(x, 2.0, -19.05, 1.2, 1.2, 0.15, 0, doorC, 'stone'); });
    [-12.5, -16.5].forEach(function (z) { F.box(13.55, 2.0, z, 0.15, 1.3, 1.3, 0, doorC, 'stone'); F.box(3.45, 2.0, z, 0.15, 1.3, 1.3, 0, doorC, 'stone'); });
    /* for sale: oars racked against the shop, kayaks on trestles */
    for (let k = 0; k < 8; k++) F.rod(13.9, 0.6, -18 + k * 0.9, 14.4, 4.2, -17.6 + k * 0.9, 0.06, pale, 'wood');
    [[9, -6.5], [9, -3.5]].forEach(function (p) {
      [-2.2, 2.2].forEach(function (dx) { F.box(p[0] + dx, 0.5, p[1], 0.3, 0.8, 1.2, 0, timber, 'wood'); });
      F.box(p[0], 1.3, p[1], 5.4, 0.45, 0.7, 0, 0x6e8a5a, 'wood'); F.box(p[0], 1.75, p[1], 1.0, 0.1, 0.5, 0, doorC, 'wood');
    });
    /* bollards and a capstan on the waterfront edge */
    [-13, 13].forEach(function (x) { F.cyl(x, 0.5, 1.5, 0.35, 1.0, 0, iron, 'metal'); });
    F.cyl(-8, 0.5, -2, 0.7, 1.1, 0, timber, 'wood'); F.cyl(-8, 1.6, -2, 0.95, 0.18, 0, iron, 'metal');
  }
});

/* ======================================================================
   The Ordinators' citadel (owner, 2026-10-15, from the Morrowind reference sheet: "Their citadel model, which they'll
   have in other cities, resembles 'citadel'"). The Fortress canton's garrison keeps one in each city it holds: a
   battered, stepped stone mass on a raised terrace, low domed wings either side, a tall slab keep flaring to a crowned
   top, a long straight stair up to the main door between two pylons. Dark grey-green stone, the order's green and gold
   on its banners. Its `ix` is the stepped mass: a guard hall, the training hall and the armoury on the ground storey,
   barracks above, the offices on top (TUNE.ix.byKey).
   ====================================================================== */
ASSET({
  key: 'voth_bldg_citadel', name: "Ordinators' Citadel", culture: 'voth', family: 'defensive', types: ['civic', 'infrastructure'],
  districts: ['canton', 'gate', 'common'], wealth: [0.5, 0.9], w: 51.2, d: 52.7, h: 63.8, variants: 1,
  ix: { block: [0, -8.7, 22, 22], y: 4.2, h: 12.6, storeys: 3 },
  build: function (F) {
    F.shift(0, 0.3); /* authored from z -26.6 to +26.0: centre the footprint on the origin */
    const c = F.pick([0x59604f, 0x5c6252, 0x555b4b]), trim = shade(c, -0.15), dark = shade(c, -0.3), lt = shade(c, 0.07);
    const GREEN = 0x1e6b3c, GOLD = 0xc9a227, doorC = 0x191814, slitC = 0x23241f, glow = 0xffcf87, gem = 0x7fe0d4;
    /* T: the terrace's top; BZ: the centre of the stepped mass and the keep; Y2: the keep's foot */
    const T = 4.2, BZ = -9, Y2 = T + 19.8;
    /* half-widths at height y: the stepped mass (13 at its foot, 11.6 at its cornice), its second step, the keep and its crown */
    const rAt = function (y) { return 13 - 1.4 * (y - T) / 13.5; };
    const r2At = function (y) { return 10.8 - (y - T - 14.1) / 5.2; };
    const kAt = function (y) { return y <= Y2 + 22 ? 6.4 - 1.4 * (y - Y2) / 22 : 5.4 + 2.0 * (y - Y2 - 22.5) / 10; };
    const XO = 2.6; /* the keep's slab: its half-width is its half-depth + XO */
    /* side: 0 = +z (front), 1 = -z, 2 = +x, 3 = -x */
    function nrm(s) { return s === 0 ? [0, 1] : s === 1 ? [0, -1] : s === 2 ? [1, 0] : [-1, 0]; }
    /* a pointed-arch opening on face s at (px, pz), sill y, w by h to the springing; `frame` adds jambs and a pointed hood */
    function arch(px, y, pz, ww, hh, s, fill, frame) {
      const n = nrm(s), flat = n[1] !== 0, peak = ww * 0.55;
      F.box(px, y, pz, flat ? ww : 0.5, hh, flat ? 0.5 : ww, 0, fill, 'stone');
      F.pyrRoof(px, y + hh, pz, flat ? ww : 0.5, peak, flat ? 0.5 : ww, 0, fill, 'stone');
      if (!frame) return;
      const ox = n[0] * 0.14, oz = n[1] * 0.14;
      [-1, 1].forEach(function (k) {
        const u = k * (ww / 2 + 0.2), jx = px + ox + (flat ? u : 0), jz = pz + oz + (flat ? 0 : u);
        F.box(jx, y, jz, flat ? 0.4 : 0.6, hh, flat ? 0.6 : 0.4, 0, trim, 'stone');
        F.beam(jx, y + hh, jz, px + ox, y + hh + peak + 0.3, pz + oz, flat ? 0.4 : 0.6, flat ? 0.6 : 0.4, trim, 'stone');
      });
    }
    /* a slit on the stepped mass, the second step or the keep: face s, offset u along the face, sill y, w by h; xo widens a
       side face out (the keep's slab) */
    function slit(at, s, u, y, ww, hh, xo) {
      const n = nrm(s), r = at(y + hh / 2) + 0.04, rx = r + (xo == null ? 0 : xo);
      arch(n[0] ? n[0] * rx : u, y, BZ + (n[1] ? n[1] * r : u), ww, hh, s, slitC, false);
    }
    /* an Ordinator banner on a front face: the order's green, gold edges and fringe, the order's sigil (a gold oval boss
       on green, an upright gold sword through it), hung from a gilt rod. Plain geometry, no painted map: the catalog's
       LOD merge and the city's batches keep colours, not canvas maps */
    function banner(px, y, pz, ww, hh) {
      const b = Math.min(0.14, ww * 0.08), r = ww * 0.3, cy = y + hh * 0.6;
      F.box(px, y, pz, ww, hh, 0.08, 0, GREEN, 'cloth');
      F.box(px, y + hh - b, pz + 0.05, ww, b, 0.04, 0, GOLD, 'cloth');
      F.box(px, y, pz + 0.05, ww, b * 1.6, 0.04, 0, GOLD, 'cloth');
      for (let i = 0; i < 7; i++) F.box(px - ww / 2 + ww * (i + 0.5) / 7, y - 0.25, pz, ww * 0.06, 0.25, 0.04, 0, GOLD, 'cloth');
      [-1, 1].forEach(function (k) { F.box(px + k * (ww / 2 - b / 2), y, pz + 0.05, b * 0.7, hh, 0.04, 0, GOLD, 'cloth'); });
      F.ell(px, cy, pz + 0.07, r, r * 1.3, 0.05, 0, GOLD, 'metal');
      F.ell(px, cy, pz + 0.1, r * 0.66, r * 0.9, 0.04, 0, GREEN, 'cloth');
      F.box(px, cy - r * 2.0, pz + 0.12, ww * 0.08, r * 3.9, 0.03, 0, GOLD, 'metal');
      F.box(px, cy + r * 1.42, pz + 0.12, r * 1.4, ww * 0.07, 0.03, 0, GOLD, 'metal');
      F.rod(px - ww / 2 - 0.2, y + hh + 0.05, pz, px + ww / 2 + 0.2, y + hh + 0.05, pz, 0.07, GOLD, 'metal');
      [-1, 1].forEach(function (k) { F.ball(px + k * (ww / 2 + 0.24), y + hh + 0.05, pz, 0.12, GOLD, 'metal'); });
    }

    /* the terrace: a dark plinth, the platform, its cornice and pilasters, a low parapet round it */
    F.box(0, 0, -8, 51.2, 0.8, 37.2, 0, dark, 'stone');
    F.box(0, 0.8, -8, 50, T - 1.2, 36, 0, shade(c, -0.08), 'stone');
    F.box(0, T - 0.4, -8, 50.6, 0.4, 36.6, 0, trim, 'stone');
    for (let x = -22; x <= 22; x += 6) if (Math.abs(x) > 5) F.box(x, 0.8, 10.1, 1.0, T - 1.2, 0.4, 0, trim, 'stone');
    for (let z = -24; z <= 8; z += 6) { F.box(25.1, 0.8, z, 0.4, T - 1.2, 1.0, 0, trim, 'stone'); F.box(-25.1, 0.8, z, 0.4, T - 1.2, 1.0, 0, trim, 'stone'); }
    for (let x = -21; x <= 21; x += 6) F.box(x, 0.8, -26.1, 1.0, T - 1.2, 0.4, 0, trim, 'stone');
    [-1, 1].forEach(function (s) {
      F.box(s * 14.5, T, 9.6, 21, 1.0, 0.6, 0, trim, 'stone');
      F.box(s * 24.7, T, -8, 0.6, 1.0, 36, 0, trim, 'stone');
    });
    F.box(0, T, -25.7, 50, 1.0, 0.6, 0, trim, 'stone');

    /* the long stair: twenty treads up the terrace's front, stepped side walls, pylons at its foot and at its head */
    for (let i = 0; i < 20; i++) F.box(0, 0, 23.65 - 0.7 * i, 6, 0.21 * (i + 1), 0.7, 0, i % 2 ? trim : shade(trim, 0.05), 'stone');
    [-1, 1].forEach(function (s) {
      for (let j = 0; j < 7; j++) {
        const zc = 23 - 2 * j, hh = (25 - zc) / 14 * T + 0.9;
        F.box(s * 3.5, 0, zc, 1.0, hh, 2.0, 0, c, 'stone');
        F.box(s * 3.5, hh, zc, 1.2, 0.2, 2.0, 0, trim, 'stone');
      }
      const fx = s * 4.6, fz = 24.8;
      F.box(fx, 0, fz, 2.6, 0.6, 2.6, 0, dark, 'stone');
      F.frustum(fx, 0.6, fz, 1.1, 0.8, 7.0, 0, lt, 'stone', 4);
      F.box(fx, 7.6, fz, 2.0, 0.5, 2.0, 0, trim, 'stone');
      F.pyrRoof(fx, 8.1, fz, 1.6, 1.4, 1.6, 0, trim, 'stone');
      banner(fx, 2.0, 26.0, 1.4, 4.8);
      F.rod(fx, 6.85, 25.6, fx, 6.85, 26.0, 0.05, GOLD, 'metal');
      const hx = s * 4.6, hz = 9.2;
      F.frustum(hx, T, hz, 0.9, 0.65, 8.5, 0, lt, 'stone', 4);
      F.box(hx, T + 8.5, hz, 1.7, 0.45, 1.7, 0, trim, 'stone');
      F.pyrRoof(hx, T + 8.95, hz, 1.4, 1.2, 1.4, 0, trim, 'stone');
      banner(hx, T + 3.2, 10.2, 1.2, 4.4);
    });

    /* the stepped mass: a dark plinth, the battered block, two string courses, the cornice, its corner buttresses */
    F.frustum(0, T, BZ, 13.8, 13.4, 1.2, 0, dark, 'stone', 4);
    F.frustum(0, T, BZ, 13, 11.6, 13.5, 0, c, 'stone', 4);
    [4.4, 8.8].forEach(function (dy) { const r = rAt(T + dy); F.frustum(0, T + dy, BZ, r + 0.3, r + 0.25, 0.35, 0, trim, 'stone', 4); });
    F.box(0, T + 13.5, BZ, 24.6, 0.6, 24.6, 0, trim, 'stone');
    [[1, 1], [1, -1], [-1, 1], [-1, -1]].forEach(function (q) {
      F.beam(q[0] * 13.3, T, BZ + q[1] * 13.3, q[0] * 11.9, T + 13.5, BZ + q[1] * 11.9, 1.3, 1.3, trim, 'stone');
    });
    /* its slits on every elevation, a door each side of the portal and one at the back */
    [1, 2, 3].forEach(function (s) {
      [-8, -3, 3, 8].forEach(function (u) { slit(rAt, s, u, T + 1.8, 0.8, 1.8); slit(rAt, s, u, T + 5.6, 0.8, 2.0); slit(rAt, s, u, T + 9.8, 0.8, 2.0); });
    });
    [-9.5, 9.5].forEach(function (u) { slit(rAt, 0, u, T + 5.6, 0.8, 2.0); slit(rAt, 0, u, T + 9.8, 0.8, 2.0); });
    [-2.2, 2.2].forEach(function (u) { slit(rAt, 0, u, T + 10.2, 0.7, 1.6); });
    [-1, 1].forEach(function (s) { arch(s * 8.5, T, BZ + rAt(T + 1.5), 2.2, 3.0, 0, doorC, true); });
    arch(0, T, BZ - rAt(T + 1.6), 2.4, 3.2, 1, doorC, true);

    /* the main portal: a projecting gate block, its pilasters and stepped cap, the pointed door, the order's boss over it,
       lamps and the two green-glass lights; tall banners either side hung from the cornice */
    F.box(0, T, 4.4, 8, 8.2, 2.8, 0, lt, 'stone');
    [-1, 1].forEach(function (s) { F.box(s * 4.4, T, 5.4, 0.9, 8.2, 0.9, 0, trim, 'stone'); F.ball(s * 4.4, T + 5.0, 5.95, 0.3, glow, 'glow'); });
    F.box(0, T + 8.2, 4.4, 9.4, 0.55, 3.4, 0, trim, 'stone');
    F.box(0, T + 8.75, 4.2, 6.4, 1.1, 2.6, 0, lt, 'stone');
    F.pyrRoof(0, T + 9.85, 4.2, 6.8, 1.3, 3.0, 0, trim, 'stone');
    arch(0, T, 5.85, 3.2, 4.0, 0, doorC, true);
    F.ell(0, T + 7.05, 5.85, 0.8, 0.9, 0.18, 0, GOLD, 'metal');
    F.ell(0, T + 7.05, 5.98, 0.5, 0.6, 0.12, 0, GREEN, 'stone');
    [-1, 1].forEach(function (s) {
      F.ball(s * 0.9, T + 6.55, 6.05, 0.16, gem, 'glow');
      banner(s * 6.0, T + 5.0, 4.35, 1.8, 7.4);
      F.rod(s * 6.0, T + 12.45, BZ + rAt(T + 12.45), s * 6.0, T + 12.45, 4.35, 0.07, GOLD, 'metal');
    });

    /* the second step, its slits, the order's oval shields on its front, the foot of the keep's rib */
    F.frustum(0, T + 14.1, BZ, 10.8, 9.8, 5.2, 0, shade(c, 0.04), 'stone', 4);
    F.box(0, T + 19.3, BZ, 20.4, 0.5, 20.4, 0, trim, 'stone');
    [1, 2, 3].forEach(function (s) { [-5, 0, 5].forEach(function (u) { slit(r2At, s, u, T + 15.2, 0.7, 1.7); }); });
    [-3, 3].forEach(function (u) { slit(r2At, 0, u, T + 15.2, 0.7, 1.7); });
    [-1, 1].forEach(function (s) {
      const z = BZ + r2At(T + 16.6);
      F.ell(s * 6.6, T + 16.6, z + 0.12, 0.9, 1.25, 0.3, 0, GOLD, 'metal');
      F.ell(s * 6.6, T + 16.6, z + 0.3, 0.6, 0.9, 0.2, 0, GREEN, 'stone');
    });
    F.beam(0, T + 14.1, BZ + 10.8 + 0.5, 0, T + 19.3, BZ + 9.8 + 0.5, 2.8, 1.2, shade(c, 0.06), 'stone');

    /* the keep: a tall battered slab with corner pilasters, a waist course, the crown flaring out over it, the cornice and
       parapet, the capstone block and its little dome; the rib up its front ends in a point under the crown's cornice */
    /* a slab, wider than deep: two square battered blocks XO either side of the middle, one front face between them */
    [-XO, XO].forEach(function (ox) {
      F.frustum(ox, Y2, BZ, 6.4, 5.0, 22, 0, lt, 'stone', 4);
      F.frustum(ox, Y2 + 22.5, BZ, 5.4, 7.4, 10, 0, c, 'stone', 4);
    });
    [[1, 1], [1, -1], [-1, 1], [-1, -1]].forEach(function (q) {
      F.beam(q[0] * (6.45 + XO), Y2, BZ + q[1] * 6.45, q[0] * (5.05 + XO), Y2 + 22, BZ + q[1] * 5.05, 1.0, 1.0, trim, 'stone');
    });
    F.box(0, Y2 + 22, BZ, 2 * (5 + XO) + 1.2, 0.5, 11.2, 0, trim, 'stone');
    F.box(0, Y2 + 32.5, BZ, 2 * (7.4 + XO) + 0.8, 0.7, 15.6, 0, trim, 'stone');
    F.box(0, Y2 + 33.2, BZ, 2 * (7.4 + XO) - 0.8, 0.6, 14, 0, shade(c, -0.06), 'stone');
    F.box(0, Y2 + 33.8, BZ, 5.2, 3.4, 5.2, 0, lt, 'stone');
    F.box(0, Y2 + 37.2, BZ, 5.8, 0.4, 5.8, 0, trim, 'stone');
    F.dome(0, Y2 + 37.6, BZ, 2.3, 1.7, 0, c, 'roof');
    F.cyl(0, Y2 + 39.2, BZ, 0.22, 0.6, 0, GOLD, 'metal');
    [-1, 1].forEach(function (k) { F.box(k * 2.61, Y2 + 34.6, BZ, 0.2, 1.8, 0.7, 0, slitC, 'stone'); F.box(0, Y2 + 34.6, BZ + k * 2.61, 0.7, 1.8, 0.2, 0, slitC, 'stone'); });
    F.beam(0, Y2 - 0.3, BZ + 6.4 + 0.5, 0, Y2 + 22, BZ + 5.0 + 0.5, 2.4, 1.4, shade(c, 0.06), 'stone');
    F.beam(0, Y2 + 22, BZ + 5.0 + 0.5, 0, Y2 + 29, BZ + kAt(Y2 + 29) + 0.5, 2.0, 1.4, shade(c, 0.06), 'stone');
    F.pyrRoof(0, Y2 + 29, BZ + kAt(Y2 + 29) + 0.5, 2.0, 2.4, 1.4, 0, trim, 'stone');
    [0, 1].forEach(function (s) {
      [Y2 + 3, Y2 + 8, Y2 + 13, Y2 + 18].forEach(function (y) { [-6.4, -3.4, 3.4, 6.4].forEach(function (u) { slit(kAt, s, u, y, 0.7, 1.8); }); });
      if (s) [-6.6, -2.6, 2.6, 6.6].forEach(function (u) { slit(kAt, s, u, Y2 + 25, 1.0, 3.2); });
    });
    [2, 3].forEach(function (s) {
      [Y2 + 3, Y2 + 8, Y2 + 13, Y2 + 18].forEach(function (y) { [-2.6, 2.6].forEach(function (u) { slit(kAt, s, u, y, 0.7, 1.8, XO); }); });
      [-2.6, 2.6].forEach(function (u) { slit(kAt, s, u, Y2 + 25, 1.0, 3.2, XO); });
    });
    [-1, 1].forEach(function (s) { banner(s * 4.6, Y2 + 24.6, BZ + kAt(Y2 + 32.5) + 0.15, 2.0, 7.0); });

    /* the low wings either side: a block on the terrace, its string course and cornice, two drummed domes, a pointed door
       on the front and on the outer side, slits all round */
    [-1, 1].forEach(function (s) {
      const wx = s * 18.6, wz = -7, os = s > 0 ? 2 : 3;
      F.box(wx, T, wz, 11.6, 0.8, 16.6, 0, dark, 'stone');
      F.box(wx, T, wz, 11, 7.4, 16, 0, c, 'stone');
      F.box(wx, T + 3.8, wz, 11.3, 0.3, 16.3, 0, trim, 'stone');
      F.box(wx, T + 7.4, wz, 11.8, 0.6, 16.8, 0, trim, 'stone');
      F.box(wx, T + 8.0, wz, 11, 0.6, 16, 0, shade(c, -0.05), 'stone');
      [wz + 3.6, wz - 4].forEach(function (dz) {
        F.cyl(wx, T + 8.6, dz, 3.6, 1.3, 0, lt, 'stone');
        for (let i = 0; i < 8; i++) { const a = (i + 0.5) / 8 * Math.PI * 2; F.box(wx + Math.sin(a) * 3.58, T + 8.85, dz + Math.cos(a) * 3.58, 0.55, 0.8, 0.12, -a, slitC, 'stone'); }
        F.cyl(wx, T + 9.9, dz, 3.85, 0.3, 0, trim, 'stone');
        F.dome(wx, T + 10.2, dz, 3.7, 3.0, 0, shade(c, 0.02), 'roof');
        F.cyl(wx, T + 13.1, dz, 0.5, 0.5, 0, trim, 'stone'); F.ball(wx, T + 13.85, dz, 0.3, GOLD, 'metal');
      });
      arch(wx, T, wz + 8.05, 2.4, 3.2, 0, doorC, true);
      [-3.4, 3.4].forEach(function (u) { arch(wx + u, T + 1.6, wz + 8.05, 0.8, 1.7, 0, slitC, false); arch(wx + u, T + 4.6, wz + 8.05, 0.8, 1.7, 0, slitC, false); });
      arch(wx + s * 5.55, T, wz, 2.2, 3.0, os, doorC, true);
      [-5.5, 5.5].forEach(function (u) { arch(wx + s * 5.55, T + 1.6, wz + u, 0.8, 1.7, os, slitC, false); });
      [-5.5, 0, 5.5].forEach(function (u) { arch(wx + s * 5.55, T + 4.6, wz + u, 0.8, 1.7, os, slitC, false); });
      [-3, 0, 3].forEach(function (u) { arch(wx + u, T + 1.6, wz - 8.05, 0.8, 1.7, 1, slitC, false); arch(wx + u, T + 4.6, wz - 8.05, 0.8, 1.7, 1, slitC, false); });
    });
  }
});
