/* ================================================================= PYLON: modular futuristic & industrial parts (88q)
   [draw]. Reusable Neo-Ancient profile frames, operable doorways, see-through hollow windows, geodesic/hex-lattice caps,
   surface conduit manifolds, overhead flanged pipe bridges, junction standpipes, pressurized capsule tanks, and cantilevered
   steel/orange canopies built on Pylon's 69p/69q primitives (pynFrame, pynDoorway, pynVault, pynHexPod, pynPortCluster,
   pynBand, pynPier). Zero pitched thatch/shingle/tile roofs and zero red adobe. */
const PYLMOD_DRAW = (function () {
  'use strict';

  function palette(H) {
    const S = H.style;
    return {
      white: vC(PYPAL.white[0]),
      cream: vC(PYPAL.cream[0]),
      ferrocrete: vC(PYPAL.formwork[0]),
      orange: vC(PYPAL.orange[0]),
      saffron: vC(PYPAL.saffron[0]),
      gunmetal: vC(PYPAL.gunmetal[0]),
      rust: vC(PYPAL.rust[0]),
      stone: vC(PYPAL.stoneGrey[0]),
      walnut: vC(PYPAL.walnut[0]),
      wallItem: S.wallTone === 'ferrocrete' ? 'pyConc' : 'vPlaster',
      wallC: S.wallTone === 'ferrocrete' ? vC(PYPAL.formwork[0]) : vC(PYPAL.white[0])
    };
  }

  /* Map locked profile ('tombstone', 'stadium', 'pointed_hex') to 69q PY_SHAPE keys */
  function shapeKey(profile) {
    if (profile === 'stadium') return 'stadium';
    if (profile === 'pointed_hex') return 'hex';
    return 'tomb';
  }

  /* Profile-locked doorway: wraps pynDoorway cleanly for tombstone, stadium (capsule-headed doorway), and pointed_hex */
  function profDoorway(profile, x, y, z, ry, w, h, col, opts) {
    opts = opts || {};
    const n = opts.n == null ? 1 : opts.n;
    const rim = opts.rim == null ? 0.18 : opts.rim;
    const cs = opts.cs || [opts.c || col.orange];
    const dShape = profile === 'pointed_hex' ? 'hex' : 'tomb';
    pynDoorway(dShape, x, y, z, ry, w, h, {
      n: n, rim: rim, cs: cs, c: cs[0], fc: opts.fc || col.walnut,
      metal: !!opts.metal, gate: !!opts.gate, out: opts.out == null ? 0.06 : opts.out
    });
    if (profile === 'stadium') {
      /* stadium capsule cheek bolsters at springline so doorway reads unmistakably in the stadium family */
      for (const s of [-1, 1]) {
        const p = loc(x, z, s * (w / 2 + rim * n * 0.55), 0.08, ry);
        pynStadium(p[0], y + 0.18, p[1], ry, rim * 1.35, Math.max(1.2, h - w / 2 - 0.25), 0.08, 0.12, 'P', cs[0]);
      }
    }
  }

  /* Profile-locked window: cuts hollow vnBody wall so interior rooms show through clear/lit glass, or uses pynFrame on solid */
  function profWindow(profile, x, y, z, ry, w, h, lit, col, opts) {
    opts = opts || {};
    const sh = shapeKey(profile);
    const rimC = opts.c || col.orange, n = opts.n == null ? 1 : opts.n, rim = opts.rim == null ? 0.16 : opts.rim;
    const F = typeof vnOnHollow === 'function' ? vnOnHollow(x, y, z, ry) : null;
    if (!F) {
      pynFrame(sh, x, y, z, ry, w, h, { n: n, rim: rim, c: rimC, fill: lit ? 'L' : 'G', out: 0.05 });
    } else {
      /* Cut rectangular daylight aperture in hollow wall + frame proud in exact locked profile */
      const yCut = profile === 'pointed_hex' ? y + w * 0.35 : (profile === 'stadium' ? y + Math.min(w, h) * 0.25 : y);
      const hCut = profile === 'pointed_hex' ? Math.max(0.55, h - w * 0.7) : Math.max(0.65, h - w * 0.45);
      vnHole(x, yCut, z, ry, w * 0.88, hCut, false);
      const wt = F.B.t, g = loc(x, z, 0, 0.04 - wt / 2, ry);
      vB(lit ? 'vWinLit' : 'pyPaneB', g[0], yCut, g[1], w * 0.9, hCut, 0.025, ry, null);
      /* outer stepped rims in the locked profile without opaque room card */
      for (let k = 0; k < n; k++) {
        const gOff = rim * (n - k), out = 0.05 * (k + 1), dp = 0.1 + 0.04 * k;
        if (sh === 'tomb') {
          for (const sx of [-1, 1]) {
            const p = loc(x, z, sx * (w / 2 + gOff / 2), out - dp / 2, ry);
            vB('vPlaster', p[0], y - gOff * 0.4, p[1], gOff, Math.max(0.4, h - w / 2) + gOff * 0.4, dp, ry, rimC);
          }
          const fp = loc(x, z, 0, out - dp / 2, ry);
          kput('pyHalf', [fp[0], y + Math.max(0.4, h - w / 2), fp[1]], vQ(ry, 0, 0), [w / 2 + gOff, w / 2 + gOff, dp], rimC);
          vB('vPlaster', fp[0], y - gOff * 0.5, fp[1], w + 2 * gOff, gOff * 0.6, dp + 0.04, ry, rimC);
        } else if (sh === 'stadium') {
          for (const sx of [-1, 1]) {
            const p = loc(x, z, sx * (w / 2 + gOff / 2), out - dp / 2, ry);
            vB('vPlaster', p[0], y + w * 0.25, p[1], gOff, Math.max(0.4, h - w * 0.5), dp, ry, rimC);
          }
          const fp = loc(x, z, 0, out - dp / 2, ry);
          kput('pyHalf', [fp[0], y + h - w / 2, fp[1]], vQ(ry, 0, 0), [w / 2 + gOff, w / 2 + gOff * 0.8, dp], rimC);
          kput('pyHalf', [fp[0], y + w / 2, fp[1]], vQ(ry, 0, Math.PI), [w / 2 + gOff, w / 2 + gOff * 0.8, dp], rimC);
        } else {
          for (const sx of [-1, 1]) {
            const p = loc(x, z, sx * (w / 2 + gOff / 2), out - dp / 2, ry);
            vB('vPlaster', p[0], y + w * 0.35, p[1], gOff, Math.max(0.4, h - w * 0.7), dp, ry, rimC);
          }
          const fp = loc(x, z, 0, out - dp / 2, ry);
          kput('vGablePl', [fp[0], y + h - w * 0.38, fp[1]], vQ(ry + Math.PI / 2, 0, 0), [dp, w * 0.4 + gOff * 0.6, w + 2 * gOff], rimC);
          kput('vGablePl', [fp[0], y + w * 0.38, fp[1]], vQ(ry + Math.PI / 2, 0, 0).multiply(qEuler(0, 0, Math.PI)), [dp, w * 0.4 + gOff * 0.6, w + 2 * gOff], rimC);
        }
      }
    }
    if (opts.grid !== false) {
      const gp = loc(x, z, 0, F ? 0.06 : 0.18, ry);
      vB('vIron', gp[0], y + h * 0.5, gp[1], w * 0.88, 0.045, 0.045, ry, col.gunmetal);
      vB('vIron', gp[0], y + h * 0.2, gp[1], 0.045, h * 0.6, 0.045, ry, col.gunmetal);
    }
  }

  /* Profile-locked vertical brise-soleil blade fin */
  function profFin(profile, x, y, z, ry, h, out, col, cOverride) {
    const c = cOverride || col.orange;
    const sh = shapeKey(profile);
    if (sh === 'stadium') pynStadium(x, y, z, ry, 0.40, h, out, out, 'P', c);
    else if (sh === 'hex') pynPointed(x, y, z, ry, 0.42, h, out, out, 'P', c, 0.24, true);
    else pynTomb(x, y, z, ry, 0.40, h, out, out, 'P', c);
  }

  /* Geodesic / hex-lattice cupola cap on flat roof */
  function hexLatticeCap(x, y, z, r, col, lit) {
    vPst('pyCyl', x, y, z, r + 0.14, 0.52, col.white);
    vPst('pyCyl', x, y + 0.52, z, r + 0.22, 0.14, col.orange);
    kput('vDomeP', [x, y + 0.66, z], null, [r, r * 0.72, r], col.white);
    /* 6 gunmetal geodesic meridian ribs + saffron oculus ring */
    for (let k = 0; k < 6; k++) {
      const a = k * Math.PI / 3;
      vBeam([x + Math.sin(a) * r, y + 0.66, z + Math.cos(a) * r], [x, y + 0.66 + r * 0.74, z], 0.055, col.gunmetal, 'vIron');
    }
    kput('pyRing', [x, y + 0.66 + r * 0.72, z], qEuler(Math.PI / 2, 0, 0), [r * 0.36, r * 0.36, r * 0.36], col.saffron);
    if (lit) vBall('vBulb', x, y + 0.62 + r * 0.72, z, 0.14);
  }

  /* Cantilevered steel & orange soffit industrial canopy */
  function steelCanopy(x, y, z, ry, w, d, col) {
    pynCanopy(x, y, z, ry, w, d, 0.28, col.orange);
    const f = loc(x, z, 0, d / 2, ry);
    vB('vIron', f[0], y, f[1], w + 0.14, 0.09, d + 0.08, ry, col.gunmetal);
    const nb = Math.max(2, Math.round(w / 3.4));
    for (let i = 0; i <= nb; i++) {
      const u = -w / 2 + 0.35 + i * (w - 0.7) / nb;
      const a = loc(x, z, u, 0.06, ry), b = loc(x, z, u, d - 0.15, ry);
      vBeam([a[0], y + 0.65, a[1]], [b[0], y + 0.06, b[1]], 0.05, col.gunmetal, 'vIron');
    }
  }

  /* Procedural industrial rigging: surface conduit manifolds, overhead pipe bridges, junction standpipes, capsule tanks */
  function drawIndustrialRig(H, x, y0, yRoof, zf, w, d, col) {
    const rig = H.slots.rig;
    if (!rig || rig === 'rigNone') return;
    const xSide = x + w / 2, zMid = zf - d * 0.38;

    if (rig === 'rigConduitManifold') {
      /* 3 parallel gunmetal surface conduits + orange manifold header + valve wheel */
      for (let i = 0; i < 3; i++) {
        const zz = zMid + (i - 1) * 0.24;
        vPst('vPipe', xSide + 0.09, y0, zz, 0.05, Math.max(2.2, yRoof - y0 - 0.3), col.gunmetal);
      }
      vB('vIron', xSide + 0.12, y0 + 1.35, zMid, 0.22, 0.42, 0.92, 0, col.orange);
      vB('vIron', xSide + 0.14, y0 + 2.35, zMid, 0.18, 0.14, 0.86, 0, col.gunmetal);
      kput('pyRingI', [xSide + 0.26, y0 + 1.56, zMid], vQ(Math.PI / 2, 0, 0), [0.22, 0.22, 0.22], col.rust);
    } else if (rig === 'rigPipeBridge') {
      /* Flanged standpipe + overhead pipe bridge truss to exterior bollard standpipe */
      const bx = xSide + 1.35;
      vPst('vPipe', xSide + 0.12, 0, zf - 0.55, 0.11, yRoof + 0.45, col.gunmetal);
      vPst('vPipe', bx, 0, zf - 0.55, 0.11, 3.35, col.gunmetal);
      vBeam([xSide + 0.12, 3.2, zf - 0.55], [bx, 3.2, zf - 0.55], 0.15, col.gunmetal, 'vPipe');
      vBeam([xSide + 0.12, 2.85, zf - 0.55], [bx, 2.85, zf - 0.55], 0.07, col.orange, 'vIron');
      for (const yy of [1.2, 2.5]) vPst('vPipe', bx, yy, zf - 0.55, 0.19, 0.1, col.orange);
    } else if (rig === 'rigJunctionStand') {
      /* Armoured junction boxes + flanged vertical standpipe on front-right corner */
      const sx = x + w / 2 - 0.45;
      vPst('vPipe', sx, 0, zf + 0.22, 0.12, Math.max(3.2, yRoof + 0.35), col.gunmetal);
      for (const yy of [1.25, 2.65]) vPst('vPipe', sx, yy, zf + 0.22, 0.2, 0.1, col.gunmetal);
      vB('vIron', sx - 0.48, y0 + 1.25, zf + 0.08, 0.48, 0.62, 0.2, 0, col.gunmetal);
      vB('vPlaster', sx - 0.48, y0 + 1.52, zf + 0.19, 0.34, 0.12, 0.04, 0, col.orange);
      vBeam([sx - 0.24, y0 + 1.55, zf + 0.14], [sx, y0 + 1.55, zf + 0.22], 0.05, col.gunmetal, 'vPipe');
    } else if (rig === 'rigCapsuleTank') {
      /* Pressurized capsule tank on rooftop ring cradle + downcomer pipe */
      const tx = x + w * 0.24, tz = zf - d * 0.55;
      for (const sx of [-0.55, 0.55]) vB('vIron', tx + sx, yRoof, tz, 0.14, 0.38, 1.15, 0, col.gunmetal);
      pynTank(tx, yRoof + 0.32, tz, 0.78, 1.55, H.wealth === 'poor' ? col.rust : col.white, H.wealth === 'poor' ? 'pyDomeR' : 'vDomeP');
      kput('vHoop', [tx, yRoof + 1.1, tz], qEuler(Math.PI / 2, 0, 0), [0.82, 0.82, 0.82], col.orange);
      vPst('vPipe', xSide + 0.1, y0, tz, 0.08, Math.max(1.5, yRoof - y0 + 0.7), col.gunmetal);
      vBeam([tx + 0.72, yRoof + 0.7, tz], [xSide + 0.1, yRoof + 0.7, tz], 0.09, col.gunmetal, 'vPipe');
    }
  }

  return {
    palette: palette,
    shapeKey: shapeKey,
    profDoorway: profDoorway,
    profWindow: profWindow,
    profFin: profFin,
    hexLatticeCap: hexLatticeCap,
    steelCanopy: steelCanopy,
    drawIndustrialRig: drawIndustrialRig
  };
})();
