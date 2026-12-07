/* ================================================================= MARR: modular facade & courtyard parts (88q)
   [draw]. Reusable Spanish-Colonial, New Orleans, Barcelona & Bruges assemblies built on Marr's 69m/69n primitives:
   painted zocalo splash-bands (gapped round doorways), maCantera quoins & Mixtilinear portals, maRejaWin, maSteppedGable,
   maEspadana, NOLA 1-3 tier maIronGallery lacework, Barcelona 45-degree xamfra miradors, and inhabited courtyards
   (maPatioPleasure, maPatioVegetable, maPatioWorking). Zero opaque glass or dark void plates (check_openings.js clean). */
const MARMOD_DRAW = (function () {
  'use strict';

  function palette(H) {
    const S = H.style;
    const washHex = S.wash === 'lime' ? MPAL.lime[0] : S.wash === 'coral' ? MPAL.coral[0] : S.wash === 'saffron' ? MPAL.saffron[0] : MPAL.ochre[0];
    const wash2Hex = S.wash === 'coral' ? MPAL.ochre[1] : MPAL.coral[1];
    const shutHex = S.shutter === 'green' ? 0x2d5a42 : S.shutter === 'turquoise' ? 0x368894 : S.shutter === 'ultramarine' ? 0x2f5678 : MPAL.wood[0];
    const ironHex = S.ironTone === 'carriageGreen' ? 0x223428 : MPAL.iron[0];
    const zocHex = H.slots.zocalo === 'zocaloOchre' ? 0xc4882e : H.slots.zocalo === 'zocaloBasalt' ? MPAL.canteraDark[0] : H.slots.zocalo === 'zocaloAzulejo' ? MPAL.azulejo[0] : 0x8e3324;
    return {
      wash: vC(washHex),
      wash2: vC(wash2Hex),
      shutter: vC(shutHex),
      iron: vC(ironHex),
      zocalo: vC(zocHex),
      zocaloItem: H.slots.zocalo === 'zocaloAzulejo' ? 'maAzulejo' : H.slots.zocalo === 'zocaloBasalt' ? 'maCantera' : 'vPlaster',
      cantera: vC(MPAL.cantera[0]),
      canteraDark: vC(MPAL.canteraDark[0]),
      orange: vC(MPAL.orange[0]),
      tile: vC(MPAL.tile[0]),
      azulejo: vC(MPAL.azulejo[0]),
      wood: vC(MPAL.wood[0]),
      brick: vC(0x9e4830)
    };
  }

  /* Painted 0.9-1.2 m Spanish-Colonial zocalo splash-band around a rectangular wing, gapped cleanly across doorways */
  function zocaloBand(x, y, z, w, d, zh, col, frontDoorGaps) {
    if (!(zh > 0.15)) return;
    const item = col.zocaloItem, c = col.zocalo, capC = col.cantera, th = 0.06, out = 0.025;
    const segsAlong = function (L, gaps) {
      let runs = [[-L / 2, L / 2]];
      for (let gi = 0; gi < (gaps || []).length; gi++) {
        const g0 = gaps[gi][0] - gaps[gi][1] / 2 - 0.14, g1 = gaps[gi][0] + gaps[gi][1] / 2 + 0.14;
        const next = [];
        for (let ri = 0; ri < runs.length; ri++) {
          const a = runs[ri][0], b = runs[ri][1];
          if (g1 <= a || g0 >= b) { next.push([a, b]); continue; }
          if (g0 > a + 0.08) next.push([a, g0]);
          if (g1 < b - 0.08) next.push([g1, b]);
        }
        runs = next;
      }
      return runs;
    };
    const fRuns = segsAlong(w, frontDoorGaps);
    for (let i = 0; i < fRuns.length; i++) {
      const a = fRuns[i][0], b = fRuns[i][1], m = (a + b) / 2, len = b - a;
      vB(item, x + m, y, z + d / 2 + out, len, zh, th, 0, c);
      vB('maCantera', x + m, y + zh, z + d / 2 + out + 0.01, len + 0.04, 0.08, 0.09, 0, capC);
    }
    vB(item, x, y, z - d / 2 - out, w + 0.06, zh, th, 0, c);
    vB('maCantera', x, y + zh, z - d / 2 - out - 0.01, w + 0.1, 0.08, 0.09, 0, capC);
    for (const sx of [-1, 1]) {
      vB(item, x + sx * (w / 2 + out), y, z, th, zh, d + 0.06, 0, c);
      vB('maCantera', x + sx * (w / 2 + out + 0.01), y + zh, z, 0.09, 0.08, d + 0.1, 0, capC);
    }
  }

  /* Spanish-Colonial belly-caged window (maRejaWin wrapper over maShutterWin / maArch) */
  function maRejaWin(x, y, z, ry, w, h, lit, col, fanArch) {
    if (fanArch) {
      maArch(x, y, z, ry, w, h, { fill: lit ? 'L' : 'G', band: col.cantera, shutters: col.shutter, reja: col.iron, bw: 0.13 });
    } else {
      maShutterWin(x, y, z, ry, w, h, lit, col.cantera, col.shutter, col.iron);
    }
  }

  /* Bruges/Havana stepped-and-scroll canal gable with cargo hoist beam */
  function maSteppedGable(x, y, z, ry, w, rise, steps, col) {
    maBrugesGable(x, y, z, ry, w, rise, steps, col.wash, col.cantera, true);
    /* scroll volute ear accents at base of stepped gable */
    for (const s of [-1, 1]) {
      const p = loc(x, z, s * (w / 2 - 0.15), -0.14, ry);
      kput('maDiscC', [p[0], y + 0.28, p[1]], vQ(ry, 0, 0), [0.24, 0.24, 0.36], col.cantera);
      kput('maUrn', [p[0], y + 0.54, p[1]], null, [0.22, 0.4, 0.22], col.orange);
    }
  }

  /* Multi-tier NOLA cast-iron lacework gallery: ground iron colonnade + 1 or 2 upper gallery decks aligned to Y0+HT */
  function nolaGallery(x, yGround, zFace, ry, len, depth, hs, col) {
    const y1 = yGround + hs[0], upperDecks = Math.max(1, hs.length - 1);
    maIronGallery(x, y1, zFace, ry, len, depth, hs[1], col.iron, col.wood, {
      storeys: upperDecks, h2: hs[2] == null ? hs[1] : hs[2], roof: true, tileC: col.tile, pots: true, y0: yGround
    });
  }

  /* Raised Creole brick-pier stoops & decorative white timber eave brackets */
  function creolePierBase(x, z, w, d, plinthH, col) {
    const nx = Math.max(3, Math.round(w / 2.4)), nz = Math.max(2, Math.round(d / 3.0));
    vB('vPlaster', x, -0.1, z, w - 0.5, plinthH, d - 0.5, 0, col.canteraDark);
    for (let ix = 0; ix <= nx; ix++) {
      for (let iz = 0; iz <= nz; iz++) {
        if (ix > 0 && ix < nx && iz > 0 && iz < nz) continue;
        const px = x - w / 2 + 0.24 + ix * (w - 0.48) / nx;
        const pz = z - d / 2 + 0.24 + iz * (d - 0.48) / nz;
        vB('vClayB', px, -0.1, pz, 0.44, plinthH + 0.1, 0.44, 0, col.brick);
      }
    }
    vB('vWood', x, plinthH - 0.12, z, w + 0.12, 0.12, d + 0.12, 0, col.wood);
  }

  function eaveBrackets(x, yEave, zFace, w, over, col) {
    const nb = Math.max(4, Math.round(w / 1.45));
    const ivory = vC(MPAL.lime[0]);
    for (let i = 0; i <= nb; i++) {
      const bx = x - w / 2 + 0.3 + i * (w - 0.6) / nb;
      vB('vWood', bx, yEave - 0.38, zFace + over * 0.45, 0.08, 0.36, over * 0.85, 0, ivory);
      vBq('vWood', bx, yEave - 0.24, zFace + over * 0.55, 0.07, 0.1, over * 0.78, vQ(0, -0.45, 0), ivory);
    }
  }

  /* Populate inhabited courtyard by slot choice */
  function drawCourtyard(patioId, cx, y, cz, w, d, lit) {
    if (patioId === 'patioPleasure') {
      maPatioPleasure(cx, y, cz, w, d, 0, { lamps: !!lit });
    } else if (patioId === 'patioVegetable') {
      maPatioVegetable(cx, y, cz, w, d, 0, { shed: w >= 7 && d >= 7 });
    } else if (patioId === 'patioWorking') {
      maPatioWorking(cx, y, cz, w, d, 0, {});
    }
  }

  /* Roofline assembly on a rectangular block (clay barrel-tile hip/gable, parapet, or Baroque maEspadana) */
  function drawRoof(H, x, yTop, z, w, d, col, opts) {
    opts = opts || {};
    const roofId = opts.roofId || H.slots['F.roof'];
    if (roofId === 'roofSteppedGable') {
      vnGableRoof(x, yTop, z, w, d, 2.75, 0, 'maGableTile', col.tile, 0.32, 'vGablePl', opts.wash || col.wash, 0.16);
      maSteppedGable(x, yTop, z + d / 2, 0, w, 2.95, w >= 7 ? 6 : 5, { wash: opts.wash || col.wash, cantera: col.cantera, orange: col.orange });
      return yTop + 2.95;
    }
    if (roofId === 'roofEspadana') {
      maParapet(x, yTop, z, w, d, 0, opts.wash || col.wash, col.cantera, 0.82, true);
      vnHipRoof('maHipTile', x, yTop + 0.16, z, w - 0.6, d - 0.6, 1.75, 0, col.tile, 0.1);
      if (opts.frontEspadana !== false) {
        const ew = Math.min(5.8, w * 0.44);
        maEspadana(x, yTop + 0.82, z + d / 2 - 0.24, 0, ew, 3.1, opts.wash || col.wash, col.cantera, 2);
      }
      return yTop + 0.92;
    }
    if (roofId === 'roofParapetTile') {
      maParapet(x, yTop, z, w, d, 0, opts.wash || col.wash, col.cantera, 0.78, H.wealth === 'rich');
      vnHipRoof('maHipTile', x, yTop + 0.15, z, w - 0.55, d - 0.55, 1.7, 0, col.tile, 0.1);
      return yTop + 0.88;
    }
    if (roofId === 'roofClayGable') {
      vnGableRoof(x, yTop, z, d, w, 1.95, Math.PI / 2, 'maGableTile', col.tile, 0.35, 'vGablePl', opts.wash || col.wash, 0.18);
      return yTop + 1.95;
    }
    vnHipRoof('maHipTile', x, yTop, z, w, d, 1.85, 0, col.tile, 0.32);
    return yTop + 1.85;
  }

  return {
    palette: palette,
    zocaloBand: zocaloBand,
    maRejaWin: maRejaWin,
    maSteppedGable: maSteppedGable,
    nolaGallery: nolaGallery,
    creolePierBase: creolePierBase,
    eaveBrackets: eaveBrackets,
    drawCourtyard: drawCourtyard,
    drawRoof: drawRoof
  };
})();
