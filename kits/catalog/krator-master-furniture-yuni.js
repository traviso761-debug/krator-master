/* ======================================================================
   Yuni masterwork furniture across all four registers:
     - yuni-court  (8 pieces): Gaudi parabolic/catenary/hyperboloid oak & walnut,
       polychrome trencadis mosaic, wrought brass & electric arc-globes
     - yuni-common (7 pieces): outback station & qanat town craft, Coolgardie
       evaporative safes, billy stoves, Gate-stencil shop counters, Stalker trophies
     - sahelian    (4 pieces): Djenne pilaster kists, Tiebele / bogolanfini
       hangings, nested pyrographed calabash racks, double tree-trunk mortars
     - yuni-poor   (5 pieces): Musgum fluted adobe grain urns, corrugated-tin
       salvage cots, punched oil-tin braziers, thatch benches, cork-hat pegboards
   Canonical script law:
     - 27-letter Yuni Gate Capitals (A-Z + &, uppercase serif/stencil only).
     - Zero Historian (circle/triangle) marks, zero lowercase English prose.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('yuni-court', { name: 'Yuni court', pack: 'yuni', palette: {
  ceramicWhite: 0xf6f3ea, springWater: 0x3b8ea0, glassMilk: 0xf4f0dc,
  velvetPlum: 0x58265c, bancoMud: 0xb67d4d
} });
FURN_CULTURE('yuni-common', { name: 'Yuni', pack: 'yuni', palette: {
  ironCast: 0x34302c, copper: 0xc26630, leatherTan: 0x7c4e2e, leatherDark: 0x4c2e1c,
  sackingBurlap: 0xa48e64, stalkerAlloy: 0xc6c9c4, stalkerLens: 0x4cc4e8,
  whiteHot: 0xfff3cc, ceramicCream: 0xf1ece0, springWater: 0x3c8a9a, coalBed: 0x26201c
} });
FURN_CULTURE('sahelian', { name: 'Sahelian', pack: 'yuni', palette: {
  brass: 0xb88c38, gourdWarm: 0xc68838, gourdDeep: 0x985e24,
  chalkWhite: 0xf3efe4, mudBlack: 0x231d19, lateriteRed: 0x9e3824, grainGold: 0xd2b05a
} });
FURN_CULTURE('yuni-poor', { name: 'Yuni poor', pack: 'yuni', palette: {
  tinGalv: 0x9aa0a2, rustTin: 0x7c4228, corkTan: 0xc29862, oilskin: 0x5c4c32,
  ropeCoir: 0x9a8252, coalBed: 0x26201c, flame: 0xff9c3c, timberPole: 0x7c5e40, reedDry: 0xb49c60
} });
/* END PALETTE */

/* 128 px/m canvas painters (zero 0x hex literals; pure standard Canvas2D) */
function ynf_trencadisPaint(g, W, H, cols, groutCol, seed0) {
  g.fillStyle = groutCol;
  g.fillRect(0, 0, W, H);
  let st = ((seed0 || 17) * 2654435761) >>> 0;
  const rnd = () => { st = (Math.imul(st, 1664525) + 1013904223) >>> 0; return st / 4294967296; };
  const cell = Math.max(10, Math.min(22, Math.round(Math.min(W, H) * 0.16)));
  const nx = Math.max(3, Math.ceil(W / cell)), ny = Math.max(3, Math.ceil(H / cell));
  const pts = [];
  for (let j = 0; j <= ny; j++) {
    const row = [];
    for (let i = 0; i <= nx; i++) {
      const jx = (i === 0 || i === nx) ? 0 : (rnd() - 0.5) * cell * 0.62;
      const jy = (j === 0 || j === ny) ? 0 : (rnd() - 0.5) * cell * 0.62;
      row.push([i * W / nx + jx, j * H / ny + jy]);
    }
    pts.push(row);
  }
  const shrink = (poly) => {
    let cx = 0, cy = 0;
    for (const p of poly) { cx += p[0]; cy += p[1]; }
    cx /= poly.length; cy /= poly.length;
    g.beginPath();
    for (let k = 0; k < poly.length; k++) {
      const x = cx + (poly[k][0] - cx) * 0.84, y = cy + (poly[k][1] - cy) * 0.84;
      if (k) g.lineTo(x, y); else g.moveTo(x, y);
    }
    g.closePath();
    g.fill();
  };
  for (let j = 0; j < ny; j++) {
    for (let i = 0; i < nx; i++) {
      const a = pts[j][i], b = pts[j][i + 1], c = pts[j + 1][i + 1], d = pts[j + 1][i];
      g.fillStyle = cols[Math.floor(rnd() * cols.length) % cols.length];
      if (rnd() < 0.5) {
        shrink([a, b, c]);
        g.fillStyle = cols[Math.floor(rnd() * cols.length) % cols.length];
        shrink([a, c, d]);
      } else {
        shrink([a, b, d]);
        g.fillStyle = cols[Math.floor(rnd() * cols.length) % cols.length];
        shrink([b, c, d]);
      }
    }
  }
}

function ynf_gateStencil(g, W, H, label, subLabel, bgCol, rimCol, inkCol) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  const pad = Math.max(2, Math.min(W, H) * 0.08);
  g.strokeStyle = rimCol;
  g.lineWidth = Math.max(1.5, Math.min(W, H) * 0.05);
  g.strokeRect(pad, pad, W - pad * 2, H - pad * 2);
  g.fillStyle = rimCol;
  for (const sx of [pad * 1.9, W - pad * 1.9]) {
    for (const sy of [pad * 1.9, H - pad * 1.9]) {
      g.beginPath(); g.arc(sx, sy, Math.max(1.5, Math.min(W, H) * 0.04), 0, Math.PI * 2); g.fill();
    }
  }
  g.fillStyle = inkCol;
  g.textAlign = 'center';
  g.textBaseline = 'middle';
  const mainPx = Math.max(8, Math.min(H * (subLabel ? 0.34 : 0.46), W / Math.max(3.5, label.length * 0.68)));
  g.font = 'bold ' + Math.round(mainPx) + 'px Georgia, serif';
  g.fillText(label, W * 0.5, H * (subLabel ? 0.39 : 0.52));
  if (subLabel) {
    const subPx = Math.max(6, Math.min(H * 0.24, W / Math.max(4, subLabel.length * 0.66)));
    g.font = 'bold ' + Math.round(subPx) + 'px Georgia, serif';
    g.fillText(subLabel, W * 0.5, H * 0.71);
  }
}

function ynf_tiebelePaint(g, W, H, redCol, blackCol, chalkCol, mudCol) {
  g.fillStyle = mudCol;
  g.fillRect(0, 0, W, H);
  const bands = 5, bh = H / bands;
  for (let b = 0; b < bands; b++) {
    const y0 = b * bh;
    g.fillStyle = (b % 2 === 0) ? redCol : blackCol;
    g.fillRect(0, y0 + bh * 0.06, W, bh * 0.88);
    g.strokeStyle = chalkCol;
    g.fillStyle = chalkCol;
    g.lineWidth = Math.max(1.5, bh * 0.07);
    g.beginPath();
    g.moveTo(0, y0 + bh * 0.06); g.lineTo(W, y0 + bh * 0.06);
    g.moveTo(0, y0 + bh * 0.94); g.lineTo(W, y0 + bh * 0.94);
    g.stroke();
    const step = Math.max(14, bh * 0.78);
    if (b % 2 === 0) {
      g.beginPath();
      for (let x = 0; x <= W + step; x += step) {
        g.moveTo(x, y0 + bh * 0.82);
        g.lineTo(x + step * 0.5, y0 + bh * 0.18);
        g.lineTo(x + step, y0 + bh * 0.82);
      }
      g.stroke();
      for (let x = step * 0.5; x < W; x += step) {
        g.beginPath(); g.arc(x, y0 + bh * 0.58, bh * 0.10, 0, Math.PI * 2); g.fill();
      }
    } else {
      for (let x = step * 0.5; x < W; x += step) {
        const cy = y0 + bh * 0.50, rx = step * 0.36, ry = bh * 0.30;
        g.beginPath();
        g.moveTo(x, cy - ry); g.lineTo(x + rx, cy); g.lineTo(x, cy + ry); g.lineTo(x - rx, cy);
        g.closePath(); g.stroke();
        g.beginPath();
        g.moveTo(x - rx * 0.45, cy); g.lineTo(x + rx * 0.45, cy);
        g.moveTo(x, cy - ry * 0.45); g.lineTo(x, cy + ry * 0.45);
        g.stroke();
      }
    }
  }
}

/* ================================================================ YUNI COURT (8) */

/* 1. Court Hyperboloid Throne */
FURN({
  key: 'yuni_court_hyperboloid_throne', name: 'Yuni court hyperboloid & trencadis throne', culture: 'yuni-court', tier: 'court',
  type: 'seating', role: 'throne', setting: 'indoor',
  rooms: ['hall', 'audience'], anchor: 'floor',
  clearance: { front: 0.9, left: 0.3, right: 0.3, back: 0.15 },
  materials: ['stone', 'ceramic', 'timber', 'bronze', 'cloth', 'gold'], w: 1.12, d: 0.94, h: 1.62, variants: 2,
  build: function (F) {
    const wood = F.col('timberWalnut'), teak = F.col('timberTeak'), brass = F.col('brass'), gilt = F.col('gilt');
    const cushion = F.variant ? F.col('clothCrimson') : F.col('velvetPlum');
    const mosCols = [F.css(F.col('stoneCobalt')), F.css(F.col('stoneTurquoise')), F.css(F.col('clothSaffron')), F.css(F.col('clothMadder')), F.css(F.col('stoneBone'))];
    const grout = F.css(F.col('ceramicWhite'));
    /* Stepped rectangular & octagonal stone & mosaic dais */
    F.box(0, 0, 0.01, 1.06, 0.10, 0.88, 0, F.col('stoneBone'), 'stone');
    F.frustum(0, 0.10, 0.01, 0.43, 0.41, 0.04, 0, F.col('stoneCobalt'), 'ceramic', 8);
    /* Ruled-hyperboloid waisted pedestal + crossed brass ruling struts */
    F.lathe(0, 0.14, 0, [[0.38, 0], [0.27, 0.10], [0.21, 0.18], [0.28, 0.28], [0.40, 0.34]], 0, wood, 'wood', { nu: 20 });
    for (let k = 0; k < 8; k++) {
      const a0 = (k / 8) * F.TAU, a1 = a0 + 1.05;
      F.rod(Math.cos(a0) * 0.39, 0.15, Math.sin(a0) * 0.35, Math.cos(a1) * 0.41, 0.47, Math.sin(a1) * 0.36, 0.012, brass, 'bronze');
    }
    /* Seat frame, plush velvet cushion & front bolster */
    F.box(0, 0.46, 0.03, 0.92, 0.06, 0.72, 0, teak, 'wood');
    F.pillow(0, 0.54, 0.05, 0.84, 0.12, 0.64, 0, cushion, 'cloth', { side: 0.35, puff: 0.65 });
    F.bolster(0, 0.62, -0.22, 0.76, 0.065, 0, F.col('clothSaffron'), 'cloth');
    /* Sweeping Gaudi catenary walnut armrests on turned hyperboloid balusters */
    for (const sx of [-1, 1]) {
      F.lathe(sx * 0.43, 0.48, 0.30, [[0.045, 0], [0.026, 0.12], [0.042, 0.24], [0.05, 0.27]], 0, wood, 'wood', { nu: 14 });
      const armPts = [];
      for (let i = 0; i <= 10; i++) {
        const t = i / 10, z = -0.34 + t * 0.68;
        const y = 0.82 - 0.09 * Math.sin(t * Math.PI) + (1 - t) * 0.06;
        const x = sx * (0.42 + 0.05 * Math.sin(t * Math.PI));
        armPts.push([x, y, z]);
      }
      F.tube(armPts, (t) => 0.034 - 0.008 * t, teak, 'wood', { seg: 10 });
      F.ball(sx * 0.42, 0.77, 0.35, 0.042, brass, 'bronze');
    }
    /* Tall parabolic arch backrest + proud trencadis panel + gilt hyperboloid finial */
    F.box(0, 0.50, -0.36, 0.78, 0.92, 0.05, 0, wood, 'wood');
    F.box(0, 1.42, -0.36, 0.52, 0.10, 0.05, 0, wood, 'wood');
    const archPts = [];
    for (let i = 0; i <= 16; i++) {
      const s = -1 + 2 * i / 16;
      archPts.push([s * 0.43, 0.52 + (1 - s * s) * 1.02, -0.355]);
    }
    F.tube(archPts, 0.036, wood, 'wood', { seg: 10 });
    const innerArch = [];
    for (let i = 0; i <= 14; i++) {
      const s = -1 + 2 * i / 14;
      innerArch.push([s * 0.37, 0.58 + (1 - s * s) * 0.90, -0.33]);
    }
    F.tube(innerArch, 0.016, brass, 'bronze', { seg: 8 });
    F.decal(0, 0.66, -0.333, 0.62, 0.74, 0, 'yn_throne_trenc_' + F.variant, (g, W, H) => {
      ynf_trencadisPaint(g, W, H, mosCols, grout, 31 + F.variant * 13);
    }, 'ceramic');
    F.lathe(0, 1.48, -0.355, [[0.045, 0], [0.022, 0.06], [0.048, 0.11], [0.01, 0.14]], 0, gilt, 'gold', { nu: 14 });
  }
});

/* 2. Court Trencadis Fountain Basin */
FURN({
  key: 'yuni_court_trencadis_fountain_basin', name: 'Trencadis mosaic lobed fountain basin', culture: 'yuni-court', tier: 'court',
  type: 'fountain', setting: 'both',
  rooms: ['hall', 'courtyard', 'antechamber'], anchor: 'floor',
  clearance: { front: 0.6, left: 0.6, right: 0.6, back: 0.6 },
  materials: ['stone', 'ceramic', 'bronze', 'glass'], w: 1.56, d: 1.56, h: 1.28, variants: 2,
  build: function (F) {
    const rimCol = F.variant ? F.col('stoneCobalt') : F.col('stoneTurquoise');
    const mosCols = [F.css(F.col('stoneCobalt')), F.css(F.col('stoneTurquoise')), F.css(F.col('clothSaffron')), F.css(F.col('stoneMoss')), F.css(F.col('clothMadder'))];
    const grout = F.css(F.col('ceramicWhite'));
    /* 8-lobed Gaudi floor basin + glazed ceramic rolled lip */
    F.lathe(0, 0, 0, [[0.66, 0], [0.71, 0.10], [0.68, 0.28], [0.72, 0.38], [0.64, 0.42], [0.58, 0.34]], 0, F.col('stoneBone'), 'stone',
      { nu: 32, lobes: { n: 8, amp: 0.065 } });
    F.lathe(0, 0.36, 0, [[0.62, 0], [0.73, 0.04], [0.70, 0.08], [0.61, 0.06]], 0, rimCol, 'ceramic',
      { nu: 32, lobes: { n: 8, amp: 0.065 } });
    /* Four cardinal mosaic cartouche plinths with proud trencadis decals */
    for (let k = 0; k < 4; k++) {
      const a = k * Math.PI * 0.5, cx = Math.sin(a) * 0.68, cz = Math.cos(a) * 0.68;
      F.box(cx, 0.04, cz, 0.28, 0.28, 0.08, a, F.col('stoneBone'), 'stone');
      F.decal(Math.sin(a) * 0.722, 0.07, Math.cos(a) * 0.722, 0.22, 0.22, a, 'yn_fnt_med_' + (k % 2), (g, W, H) => {
        ynf_trencadisPaint(g, W, H, mosCols, grout, 71 + k * 19);
      }, 'ceramic');
    }
    /* Translucent qanat water sheet (stops at y = 0.36; central column starts above at y = 0.36) */
    F.lathe(0, 0.04, 0, [[0.56, 0], [0.58, 0.29], [0.001, 0.31]], 0, F.col('springWater'), 'glass', { nu: 24 });
    /* Central hyperboloid mosaic riser & upper scalloped catch-bowl */
    F.lathe(0, 0.32, 0, [[0.24, 0], [0.15, 0.22], [0.12, 0.40], [0.20, 0.56], [0.34, 0.64], [0.28, 0.68], [0.12, 0.62]], 0,
      F.col('ceramicWhite'), 'ceramic', { nu: 24, flute: { n: 8, amp: 0.06, sharp: 2 } });
    /* Four bronze frog/salamander spouts + parabolic water arcs */
    for (let k = 0; k < 4; k++) {
      const a = k * Math.PI * 0.5 + Math.PI * 0.25, sx = Math.cos(a), sz = Math.sin(a);
      F.ell(sx * 0.26, 0.99, sz * 0.26, 0.055, 0.035, 0.075, -a, F.col('brass'), 'bronze');
      const jet = [];
      for (let i = 0; i <= 8; i++) {
        const t = i / 8, r = 0.29 + t * 0.26, y = 0.99 + 0.08 * Math.sin(t * Math.PI) - t * t * 0.64;
        jet.push([sx * r, y, sz * r]);
      }
      F.tube(jet, 0.011, F.col('springWater'), 'glass', { seg: 6 });
    }
    /* Upper pineapple mosaic finial spout reaching y = 1.27 */
    F.lathe(0, 0.95, 0, [[0.10, 0], [0.13, 0.12], [0.08, 0.24], [0.03, 0.32]], 0, F.col('clothSaffron'), 'ceramic',
      { nu: 18, lobes: { n: 6, amp: 0.08 } });
  }
});

/* 3. Court Convocation Lectern */
FURN({
  key: 'yuni_court_convocation_lectern', name: 'Gaudi bone-column convocation lectern', culture: 'yuni-court', tier: 'court',
  type: 'desk', setting: 'indoor',
  rooms: ['hall', 'library', 'study', 'school'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.25, right: 0.25, back: 0.55 },
  materials: ['stone', 'timber', 'bronze', 'ceramic', 'cloth'], w: 0.86, d: 0.68, h: 1.32, variants: 1,
  build: function (F) {
    const walnut = F.col('timberWalnut'), teak = F.col('timberTeak'), brass = F.col('brass');
    const mosCols = [F.css(F.col('stoneCobalt')), F.css(F.col('stoneTurquoise')), F.css(F.col('clothSaffron')), F.css(F.col('stoneBone'))];
    /* Splayed stone & trencadis pedestal foot */
    F.box(0, 0, 0, 0.78, 0.07, 0.58, 0, F.col('stoneBone'), 'stone');
    F.box(0, 0.07, 0, 0.66, 0.05, 0.46, 0, walnut, 'wood');
    for (const sx of [-0.34, 0.34]) for (const sz of [-0.24, 0.24]) {
      F.dome(sx, 0.07, sz, 0.055, 0.04, 0, F.col('stoneTurquoise'), 'ceramic');
    }
    /* Branching Gaudi bone-like twin walnut stems + central brass tension rod */
    for (const sx of [-1, 1]) {
      const stem = [];
      for (let i = 0; i <= 12; i++) {
        const t = i / 12, y = 0.12 + t * 0.90;
        const x = sx * (0.22 - 0.10 * Math.sin(t * Math.PI) + 0.08 * t);
        const z = -0.04 + 0.08 * Math.sin(t * Math.PI);
        stem.push([x, y, z]);
      }
      F.tube(stem, (t) => 0.048 - 0.014 * Math.sin(t * Math.PI * 2), walnut, 'wood', { seg: 10 });
      F.rod(sx * 0.14, 0.54, 0.04, 0, 0.96, -0.02, 0.018, brass, 'bronze');
    }
    F.lathe(0, 0.12, -0.02, [[0.06, 0], [0.035, 0.38], [0.055, 0.52], [0.032, 0.84], [0.07, 0.90]], 0, brass, 'bronze', { nu: 14 });
    /* Sloped walnut desk cradle + brass book-stop lip + proud UNIV. Gate-stencil fascia */
    F.box(0, 0.98, 0.01, 0.76, 0.12, 0.42, 0, walnut, 'wood');
    F.beam(-0.41, 1.13, 0.01, 0.41, 1.13, 0.01, 0.12, 0.52, teak, 'wood');
    F.box(0, 1.07, 0.25, 0.82, 0.045, 0.04, 0, brass, 'bronze');
    /* Open convocation folio + silk ribbon */
    for (const sx of [-0.18, 0.18]) {
      F.box(sx, 1.16, 0.01, 0.31, 0.035, 0.38, 0, F.col('clothIvory'), 'cloth');
    }
    F.box(0, 1.18, 0.16, 0.04, 0.03, 0.18, 0, F.col('clothCrimson'), 'cloth');
    /* Proud 2 mm UNIV. brass Gate-stencil & trencadis front apron */
    F.box(0, 0.84, 0.21, 0.52, 0.22, 0.03, 0, walnut, 'wood');
    F.decal(0, 0.86, 0.227, 0.46, 0.18, 0, 'yn_lectern_univ', (g, W, H) => {
      ynf_gateStencil(g, W, H, 'UNIV.', 'EST. YUNI', F.css(F.col('brass')), F.css(F.col('timberWalnut')), F.css(F.col('stoneBlack')));
    }, 'bronze');
    F.decal(0, 0.62, 0.08, 0.24, 0.18, 0, 'yn_lectern_mos', (g, W, H) => {
      ynf_trencadisPaint(g, W, H, mosCols, F.css(F.col('ceramicWhite')), 43);
    }, 'ceramic');
    /* Twin curved brass page-light arms rising to y = 1.31 */
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.36, 1.14, -0.16], [sx * 0.40, 1.29, -0.10], [sx * 0.34, 1.30, 0.02]], 0.012, brass, 'bronze', { seg: 8 });
      F.dome(sx * 0.34, 1.26, 0.02, 0.045, 0.04, 0, F.col('ceramicWhite'), 'ceramic');
    }
  }
});

/* 4. Court Specimen Vitrines */
FURN({
  key: 'yuni_court_specimen_vitrines', name: 'Parabolic walnut & glass specimen vitrines', culture: 'yuni-court', tier: 'court',
  type: 'shelf', role: 'cabinet', setting: 'indoor',
  rooms: ['study', 'library', 'hall'], anchor: 'wall',
  clearance: { front: 0.75, left: 0.1, right: 0.1, back: 0 },
  materials: ['timber', 'bronze', 'glass', 'ceramic', 'stone', 'bone'], w: 1.54, d: 0.50, h: 2.08, variants: 1,
  build: function (F) {
    const walnut = F.col('timberWalnut'), teak = F.col('timberTeak'), brass = F.col('brass');
    const mosCols = [F.css(F.col('stoneCobalt')), F.css(F.col('stoneTurquoise')), F.css(F.col('clothSaffron')), F.css(F.col('stoneMoss'))];
    /* Flush back panel at z = -0.25 */
    F.box(0, 0.08, -0.23, 1.48, 1.90, 0.04, 0, walnut, 'wood');
    /* Turned walnut feet & lower cabinet carcass */
    for (const sx of [-0.68, -0.02, 0.68]) for (const sz of [-0.20, 0.18]) {
      F.lathe(sx, 0, sz, [[0.04, 0], [0.052, 0.04], [0.035, 0.08]], 0, walnut, 'wood', { nu: 12 });
    }
    F.box(0, 0.08, -0.01, 1.50, 0.56, 0.46, 0, walnut, 'wood');
    F.box(0, 0.64, 0.0, 1.54, 0.05, 0.49, 0, teak, 'wood');
    /* Lower cabinet doors with proud trencadis decals & brass pulls */
    for (const sx of [-0.36, 0.36]) {
      F.box(sx, 0.13, 0.22, 0.64, 0.45, 0.025, 0, teak, 'wood');
      F.decal(sx, 0.17, 0.235, 0.54, 0.36, 0, 'yn_vit_door_' + (sx < 0 ? 0 : 1), (g, W, H) => {
        ynf_trencadisPaint(g, W, H, mosCols, F.css(F.col('ceramicWhite')), sx < 0 ? 19 : 53);
      }, 'ceramic');
      F.cyl(sx + (sx < 0 ? 0.24 : -0.24), 0.33, 0.23, 0.018, 0.06, 0, brass, 'bronze');
    }
    /* Upper vitrine stiles, glass walls, shelves & twin parabolic Gaudi arches */
    for (const sx of [-0.73, 0, 0.73]) {
      F.box(sx, 0.69, 0.21, 0.05, 1.24, 0.05, 0, walnut, 'wood');
    }
    for (const sx of [-0.73, 0.73]) {
      F.box(sx, 0.69, -0.01, 0.03, 1.24, 0.42, 0, F.col('stoneSky'), 'glass');
    }
    for (const sx of [-0.365, 0.365]) {
      F.box(sx, 0.69, 0.22, 0.67, 1.20, 0.02, 0, F.col('stoneSky'), 'glass');
      const arch = [];
      for (let i = 0; i <= 12; i++) {
        const s = -1 + 2 * i / 12;
        arch.push([sx + s * 0.34, 1.48 + (1 - s * s) * 0.40, 0.23]);
      }
      F.tube(arch, 0.022, walnut, 'wood', { seg: 8 });
    }
    /* Shelves + geological geodes, ceramic specimen jars & mounted bone fossils */
    for (const sy of [1.06, 1.44]) {
      F.box(0, sy, -0.01, 1.42, 0.028, 0.40, 0, teak, 'wood');
    }
    for (let i = 0; i < 4; i++) {
      const x = -0.52 + i * 0.35;
      F.lathe(x, 0.69, 0.02, [[0.045, 0], [0.062, 0.10], [0.058, 0.24], [0.038, 0.28], [0.048, 0.31]], 0, F.col('ceramicWhite'), 'ceramic', { nu: 14 });
      F.blob(x * 0.9, 1.16, 0.0, 0.065, 0.13, i * 0.8, i % 2 ? F.col('stoneTurquoise') : F.col('stoneOchre'), 'stone');
      F.tube([[x - 0.06, 1.48, 0.02], [x, 1.62, -0.02], [x + 0.06, 1.54, 0.04]], 0.018, F.col('stoneBone'), 'bone', { seg: 8 });
    }
    /* Undulating cornice + AGRIC. & MECH. brass Gate-stencil frieze */
    F.box(0, 1.93, 0.0, 1.54, 0.11, 0.50, 0, walnut, 'wood');
    const crest = [];
    for (let i = 0; i <= 16; i++) {
      const s = -1 + 2 * i / 16;
      crest.push([s * 0.74, 2.04 + 0.035 * Math.cos(s * Math.PI * 2), 0.23]);
    }
    F.tube(crest, 0.022, brass, 'bronze', { seg: 8 });
    F.decal(0, 1.945, 0.252, 0.74, 0.08, 0, 'yn_vit_frieze', (g, W, H) => {
      ynf_gateStencil(g, W, H, 'AGRIC. & MECH.', '', F.css(brass), F.css(walnut), F.css(F.col('stoneBlack')));
    }, 'bronze');
  }
});

/* 5. Court Arc-Globe Chandelier */
FURN({
  key: 'yuni_court_arc_globe_chandelier', name: 'Catenary brass & trencadis electric arc chandelier', culture: 'yuni-court', tier: 'court',
  type: 'lamp', setting: 'indoor',
  rooms: ['hall', 'audience', 'library', 'study'], anchor: 'ceiling',
  clearance: { front: 0, left: 0, right: 0, back: 0 },
  materials: ['bronze', 'ceramic', 'glass', 'emissive'], w: 1.24, d: 1.24, h: 1.06, variants: 1,
  build: function (F) {
    const brass = F.col('brass'), copper = F.col('copper');
    /* Ceiling rose touching y = 1.06 with 0.36 m top span */
    F.lathe(0, 0.94, 0, [[0.06, 0], [0.11, 0.05], [0.18, 0.10], [0.18, 0.12]], 0, brass, 'bronze', { nu: 20 });
    /* Central drop spindle & 4 catenary suspension chains */
    F.lathe(0, 0.34, 0, [[0.05, 0], [0.03, 0.25], [0.055, 0.42], [0.032, 0.60]], 0, brass, 'bronze', { nu: 16 });
    for (let k = 0; k < 4; k++) {
      const a = k * Math.PI * 0.5, cx = Math.cos(a), cz = Math.sin(a);
      const rib = [];
      for (let i = 0; i <= 10; i++) {
        const t = i / 10, r = 0.14 + t * 0.28, y = 0.98 - t * 0.54 - 0.06 * Math.sin(t * Math.PI);
        rib.push([cx * r, y, cz * r]);
      }
      F.tube(rib, 0.013, copper, 'bronze', { seg: 8 });
    }
    /* Lobed trencadis ceramic corona ring */
    F.lathe(0, 0.36, 0, [[0.36, 0], [0.44, 0.04], [0.44, 0.10], [0.36, 0.13], [0.32, 0.06]], 0, F.col('stoneCobalt'), 'ceramic',
      { nu: 28, lobes: { n: 6, amp: 0.06 } });
    /* 6 scrolling swan-neck arms + milk-glass arc globes + central lower globe */
    for (let k = 0; k < 6; k++) {
      const a = (k / 6) * F.TAU + 0.26, cx = Math.cos(a), cz = Math.sin(a);
      const arm = [
        [cx * 0.38, 0.42, cz * 0.38],
        [cx * 0.50, 0.49, cz * 0.50],
        [cx * 0.56, 0.38, cz * 0.56],
        [cx * 0.54, 0.27, cz * 0.54]
      ];
      F.tube(arm, 0.014, brass, 'bronze', { seg: 8 });
      F.lathe(cx * 0.54, 0.23, cz * 0.54, [[0.075, 0], [0.055, 0.04], [0.025, 0.06]], 0, F.col('stoneTurquoise'), 'ceramic', { nu: 14 });
      F.ball(cx * 0.54, 0.16, cz * 0.54, 0.085, F.col('glassMilk'), 'glass');
      F.ball(cx * 0.54, 0.16, cz * 0.54, 0.045, F.col('whiteHot'), 'glow');
    }
    F.lathe(0, 0.20, 0, [[0.11, 0], [0.08, 0.08], [0.04, 0.14]], 0, F.col('clothSaffron'), 'ceramic', { nu: 16 });
    F.ball(0, 0.11, 0, 0.105, F.col('glassMilk'), 'glass');
    F.ball(0, 0.11, 0, 0.055, F.col('amber'), 'glow');
    F.lamp(0, 0.16, 0, 1.35, 11);
  }
});

/* 6. Court Mosaic Wardrobe */
FURN({
  key: 'yuni_court_mosaic_wardrobe', name: 'Casa Mila wave-cornice trencadis wardrobe', culture: 'yuni-court', tier: 'court',
  type: 'storage', role: 'wardrobe', setting: 'indoor',
  rooms: ['bedroom'], anchor: 'wall',
  clearance: { front: 0.85, left: 0.1, right: 0.1, back: 0 },
  materials: ['timber', 'ceramic', 'bronze'], w: 1.46, d: 0.62, h: 2.12, variants: 2,
  build: function (F) {
    const walnut = F.col('timberWalnut'), teak = F.col('timberTeak'), brass = F.col('brass');
    const mosCols = F.variant
      ? [F.css(F.col('clothMadder')), F.css(F.col('clothSaffron')), F.css(F.col('stoneBone')), F.css(F.col('stoneMoss'))]
      : [F.css(F.col('stoneCobalt')), F.css(F.col('stoneTurquoise')), F.css(F.col('stoneSky')), F.css(F.col('stoneBone'))];
    /* Flush back board at z = -0.31 */
    F.box(0, 0.10, -0.29, 1.40, 1.88, 0.04, 0, walnut, 'wood');
    /* Cabriole-turned corner feet & scalloped base apron */
    for (const sx of [-0.65, 0.65]) for (const sz of [-0.25, 0.24]) {
      F.lathe(sx, 0, sz, [[0.048, 0], [0.062, 0.05], [0.042, 0.12]], 0, walnut, 'wood', { nu: 14 });
    }
    F.box(0, 0.11, -0.01, 1.42, 1.84, 0.56, 0, walnut, 'wood');
    /* Rounded corner colonnettes */
    for (const sx of [-0.70, 0.70]) {
      F.lathe(sx, 0.11, 0.26, [[0.04, 0], [0.032, 0.92], [0.042, 1.84]], 0, teak, 'wood', { nu: 12 });
    }
    /* Twin parabolic-moulded doors + proud trencadis panels + sinuous wrought-brass handles */
    for (const sx of [-0.34, 0.34]) {
      F.box(sx, 0.20, 0.275, 0.60, 1.66, 0.03, 0, teak, 'wood');
      const dArch = [];
      for (let i = 0; i <= 12; i++) {
        const s = -1 + 2 * i / 12;
        dArch.push([sx + s * 0.26, 1.44 + (1 - s * s) * 0.36, 0.295]);
      }
      F.tube(dArch, 0.016, walnut, 'wood', { seg: 8 });
      F.decal(sx, 0.34, 0.292, 0.46, 1.12, 0, 'yn_ward_mos_' + F.variant + '_' + (sx < 0 ? 0 : 1), (g, W, H) => {
        ynf_trencadisPaint(g, W, H, mosCols, F.css(F.col('ceramicWhite')), (F.variant + 1) * 29 + (sx < 0 ? 3 : 11));
      }, 'ceramic');
      const hx = sx < 0 ? sx + 0.23 : sx - 0.23;
      F.tube([[hx, 0.92, 0.29], [hx + (sx < 0 ? -0.02 : 0.02), 1.04, 0.31], [hx, 1.16, 0.29]], 0.013, brass, 'bronze', { seg: 8 });
    }
    /* Undulating Casa Mila wave-crest cornice */
    F.box(0, 1.95, 0.0, 1.46, 0.09, 0.61, 0, teak, 'wood');
    const wave = [];
    for (let i = 0; i <= 20; i++) {
      const s = -1 + 2 * i / 20;
      wave.push([s * 0.71, 2.05 + 0.055 * Math.cos(s * Math.PI * 1.5), 0.28 - 0.03 * Math.abs(s)]);
    }
    F.tube(wave, 0.028, walnut, 'wood', { seg: 10 });
    F.lathe(0, 2.04, 0.26, [[0.05, 0], [0.03, 0.05], [0.01, 0.08]], 0, brass, 'bronze', { nu: 12 });
  }
});

/* 7. Court Parabolic Screen */
FURN({
  key: 'yuni_court_parabolic_screen', name: 'Three-fold parabolic silk & trencadis screen', culture: 'yuni-court', tier: 'court',
  type: 'screen', setting: 'indoor',
  rooms: ['bedroom', 'hall', 'study', 'living'], anchor: 'floor',
  clearance: { front: 0.35, left: 0.15, right: 0.15, back: 0.35 },
  materials: ['timber', 'cloth', 'ceramic', 'bronze'], w: 1.64, d: 0.36, h: 1.82, variants: 2,
  build: function (F) {
    const walnut = F.col('timberWalnut'), teak = F.col('timberTeak'), brass = F.col('brass');
    const silk = F.variant ? F.col('clothIndigo') : F.col('clothJade');
    const mosCols = [F.css(F.col('clothSaffron')), F.css(F.col('stoneTurquoise')), F.css(F.col('clothMadder')), F.css(F.col('stoneBone'))];
    const leaves = [
      { cx: -0.53, cz: 0.04, ry: 0.28 },
      { cx: 0.0,   cz: -0.04, ry: -0.28 },
      { cx: 0.53,  cz: 0.04, ry: 0.28 }
    ];
    for (let li = 0; li < 3; li++) {
      const L = leaves[li], cy = Math.cos(L.ry), sy = Math.sin(L.ry);
      const pt = (lx, lz) => [L.cx + lx * cy + lz * sy, L.cz - lx * sy + lz * cy];
      /* Brass-shod feet + lower wood kick-panel + silk body */
      for (const sx of [-0.24, 0.24]) {
        const [fx, fz] = pt(sx, 0);
        F.lathe(fx, 0, fz, [[0.028, 0], [0.022, 0.10], [0.026, 1.54]], 0, walnut, 'wood', { nu: 10 });
        F.cyl(fx, 0, fz, 0.032, 0.05, 0, brass, 'bronze');
      }
      F.box(L.cx, 0.10, L.cz, 0.48, 0.34, 0.035, L.ry, teak, 'wood');
      F.box(L.cx, 0.46, L.cz, 0.46, 1.06, 0.026, L.ry, silk, 'cloth');
      /* Parabolic arched crown in tube */
      const arch = [];
      for (let i = 0; i <= 12; i++) {
        const s = -1 + 2 * i / 12;
        const [ax, az] = pt(s * 0.24, 0);
        arch.push([ax, 1.50 + (1 - s * s) * 0.29, az]);
      }
      F.tube(arch, 0.022, walnut, 'wood', { seg: 8 });
      /* Proud trencadis lower frieze decals on both faces */
      for (const fzOff of [-0.02, 0.02]) {
        const [dx, dz] = pt(0, fzOff);
        F.decal(dx, 0.14, dz, 0.40, 0.26, L.ry + (fzOff < 0 ? Math.PI : 0), 'yn_scr_mos_' + F.variant + '_' + li, (g, W, H) => {
          ynf_trencadisPaint(g, W, H, mosCols, F.css(F.col('ceramicWhite')), 61 + li * 17 + F.variant * 7);
        }, 'ceramic');
      }
    }
    /* Brass hinge knuckles between leaves */
    for (const hx of [-0.265, 0.265]) {
      for (const hy of [0.32, 0.92, 1.42]) {
        F.cyl(hx, hy, 0, 0.018, 0.06, 0, brass, 'bronze');
      }
    }
  }
});

/* 8. Court Emeritus Ledger Safe */
FURN({
  key: 'yuni_court_emeritus_ledger_safe', name: 'Riveted iron & brass Emeritus ledger safe', culture: 'yuni-court', tier: 'court',
  type: 'storage', role: 'strongbox', setting: 'indoor',
  rooms: ['study', 'bedroom', 'store'], anchor: 'wall',
  clearance: { front: 0.8, left: 0.1, right: 0.1, back: 0 },
  materials: ['metal', 'bronze', 'gold', 'ceramic'], w: 0.92, d: 0.62, h: 1.18, variants: 1,
  build: function (F) {
    const iron = F.col('blackIron'), ironMid = F.col('iron'), brass = F.col('brass'), gilt = F.col('gilt');
    /* Cast-iron bun feet */
    for (const sx of [-0.38, 0.38]) for (const sz of [-0.23, 0.23]) {
      F.lathe(sx, 0, sz, [[0.045, 0], [0.065, 0.05], [0.048, 0.10]], 0, iron, 'metal', { nu: 14 });
    }
    /* Heavy riveted safe carcass flush at z = -0.31 */
    F.box(0, 0.10, -0.01, 0.88, 0.94, 0.60, 0, iron, 'metal');
    /* Brass corner angle straps & rivets */
    for (const sx of [-0.43, 0.43]) {
      F.box(sx, 0.10, 0.28, 0.04, 0.94, 0.04, 0, brass, 'bronze');
      for (let k = 0; k < 6; k++) F.ball(sx, 0.16 + k * 0.16, 0.30, 0.012, gilt, 'gold');
    }
    /* Recessed armored vault door + barrel hinges + 5-spoke combination wheel */
    F.box(0, 0.17, 0.285, 0.72, 0.80, 0.035, 0, ironMid, 'metal');
    for (const hy of [0.28, 0.84]) {
      F.lathe(0.37, hy, 0.295, [[0.024, 0], [0.024, 0.08], [0.014, 0.10]], 0, brass, 'bronze', { nu: 12 });
    }
    /* Spoked brass wheel & lever handle */
    F.tube((() => { const p = []; for (let i = 0; i <= 16; i++) { const a = (i / 16) * F.TAU; p.push([-0.08 + Math.cos(a) * 0.11, 0.56 + Math.sin(a) * 0.11, 0.325]); } return p; })(),
      0.012, brass, 'bronze', { seg: 8 });
    for (let k = 0; k < 5; k++) {
      const a = (k / 5) * F.TAU;
      F.rod(-0.08, 0.56, 0.315, -0.08 + Math.cos(a) * 0.11, 0.56 + Math.sin(a) * 0.11, 0.325, 0.008, gilt, 'gold');
    }
    F.ball(-0.08, 0.56, 0.32, 0.028, brass, 'bronze');
    F.rod(0.14, 0.58, 0.32, 0.14, 0.44, 0.33, 0.014, brass, 'bronze');
    /* Proud 2 mm EMERITUS Gate-stencil brass plaque */
    F.decal(0, 0.74, 0.305, 0.50, 0.15, 0, 'yn_safe_emeritus', (g, W, H) => {
      ynf_gateStencil(g, W, H, 'EMERITUS', 'UNIV. & ORD.', F.css(brass), F.css(iron), F.css(iron));
    }, 'bronze');
    /* Trencadis ceramic top slab + brass gallery rail reaching y = 1.17 */
    F.box(0, 1.04, -0.01, 0.90, 0.04, 0.60, 0, F.col('stoneCobalt'), 'ceramic');
    for (const sx of [-0.42, 0, 0.42]) F.cyl(sx, 1.08, -0.27, 0.014, 0.09, 0, brass, 'bronze');
    for (const sx of [-0.42, 0.42]) F.cyl(sx, 1.08, 0.25, 0.014, 0.09, 0, brass, 'bronze');
    F.tube([[-0.42, 1.16, 0.25], [-0.42, 1.16, -0.27], [0.42, 1.16, -0.27], [0.42, 1.16, 0.25]], 0.011, brass, 'bronze', { seg: 8 });
  }
});

/* ================================================================ YUNI COMMON (7) */

/* 9. Common Electric Wall Sconce */
FURN({
  key: 'yuni_common_electric_wall_sconce', name: 'Swan-neck brass & ceramic electric wall sconce', culture: 'yuni-common', tier: 'common',
  type: 'lamp', setting: 'both',
  rooms: ['hall', 'living', 'bedroom', 'tavern', 'shop', 'study'], anchor: 'wall', hung: 'eye',
  clearance: { front: 0.15, left: 0.05, right: 0.05, back: 0 },
  materials: ['timber', 'bronze', 'ceramic', 'emissive'], w: 0.34, d: 0.38, h: 0.52, variants: 2,
  build: function (F) {
    const brass = F.col('brass'), wood = F.col('timberChestnutDark');
    const bellCol = F.variant ? F.col('stoneCobalt') : F.col('ceramicCream');
    /* Chamfered chestnut wall back-plate flush at z = -0.19 */
    F.box(0, 0.06, -0.175, 0.22, 0.42, 0.03, 0, wood, 'wood');
    /* Twin porcelain knob-and-tube insulators & brass rotary switch */
    for (const sy of [0.39, 0.44]) F.cyl(-0.05, sy, -0.16, 0.016, 0.025, 0, F.col('ceramicCream'), 'ceramic');
    F.cyl(0, 0.12, -0.155, 0.022, 0.025, 0, brass, 'bronze');
    /* S-curve swan-neck brass conduit arm */
    const neck = [
      [0, 0.26, -0.16],
      [0, 0.42, -0.08],
      [0, 0.48, 0.04],
      [0, 0.36, 0.09]
    ];
    F.tube(neck, 0.014, brass, 'bronze', { seg: 8 });
    /* Fluted ceramic reflector bell + glowing filament bulb + wire guard */
    F.lathe(0, 0.20, 0.09, [[0.145, 0], [0.115, 0.06], [0.055, 0.13], [0.028, 0.17]], 0, bellCol, 'ceramic',
      { nu: 20, flute: { n: 10, amp: 0.05, sharp: 2 } });
    F.lathe(0, 0.09, 0.09, [[0.018, 0], [0.046, 0.05], [0.036, 0.11], [0.022, 0.14]], 0, F.col('whiteHot'), 'glow', { nu: 14 });
    for (let k = 0; k < 4; k++) {
      const a = k * Math.PI * 0.5, cx = Math.cos(a) * 0.075, cz = Math.sin(a) * 0.075;
      F.tube([[cx, 0.21, 0.09 + cz], [cx * 0.85, 0.06, 0.09 + cz * 0.85], [0, 0.02, 0.09]], 0.005, brass, 'bronze', { seg: 6 });
    }
    F.lamp(0, 0.14, 0.11, 0.9, 7);
  }
});

/* 10. Common Drip Cooler Safe */
FURN({
  key: 'yuni_common_drip_cooler_safe', name: 'Evaporative hessian & terracotta drip cooler safe', culture: 'yuni-common', tier: 'common',
  type: 'storage', role: 'larder', setting: 'indoor',
  rooms: ['kitchen', 'living', 'store', 'cottage'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.15, right: 0.15, back: 0.1 },
  materials: ['timber', 'ceramic', 'cloth', 'bronze', 'glass'], w: 0.88, d: 0.64, h: 1.56, variants: 1,
  build: function (F) {
    const chest = F.col('timberChestnut'), pine = F.col('timberPine'), clay = F.col('stoneClay'), burlap = F.col('sackingBurlap');
    /* Four turned legs standing in glazed ceramic ant-moat water bowls */
    for (const sx of [-0.36, 0.36]) for (const sz of [-0.24, 0.24]) {
      F.lathe(sx, 0, sz, [[0.065, 0], [0.078, 0.05], [0.068, 0.06]], 0, clay, 'ceramic', { nu: 14 });
      F.cyl(sx, 0.03, sz, 0.028, 0.24, 0, chest, 'wood');
    }
    /* Slatted cabinet frame & interior meat/cheese shelves */
    F.box(0, 0.26, 0, 0.82, 0.04, 0.58, 0, chest, 'wood');
    F.box(0, 1.24, 0, 0.84, 0.04, 0.60, 0, chest, 'wood');
    for (const sx of [-0.39, 0.39]) for (const sz of [-0.27, 0.27]) {
      F.box(sx, 0.30, sz, 0.045, 0.94, 0.045, 0, chest, 'wood');
    }
    for (const sy of [0.58, 0.90]) F.box(0, sy, 0, 0.74, 0.025, 0.50, 0, pine, 'wood');
    /* Breathable damp burlap curtain walls + framed front screen door + brass latch */
    F.box(0, 0.31, -0.26, 0.74, 0.92, 0.022, 0, burlap, 'cloth');
    for (const sx of [-0.38, 0.38]) F.box(sx, 0.31, 0, 0.022, 0.92, 0.50, 0, burlap, 'cloth');
    F.box(0, 0.31, 0.265, 0.72, 0.92, 0.025, 0, burlap, 'cloth');
    for (const sy of [0.33, 0.76, 1.19]) F.box(0, sy, 0.275, 0.74, 0.035, 0.022, 0, pine, 'wood');
    F.box(0.31, 0.74, 0.29, 0.05, 0.04, 0.025, 0, F.col('brass'), 'bronze');
    F.decal(0, 0.84, 0.28, 0.44, 0.14, 0, 'yn_cooler_stencil', (g, W, H) => {
      ynf_gateStencil(g, W, H, 'QANAT SAFE', '', F.css(burlap), F.css(chest), F.css(F.col('stoneBlack')));
    }, 'cloth');
    /* Upper porous terracotta water tray + water sheet + wicking canvas strips + refill jug */
    F.box(0, 1.28, 0, 0.80, 0.11, 0.56, 0, clay, 'ceramic');
    F.box(0, 1.37, 0, 0.72, 0.022, 0.48, 0, F.col('springWater'), 'glass');
    for (const sx of [-0.26, 0, 0.26]) {
      F.tube([[sx, 1.38, 0.22], [sx, 1.39, 0.28], [sx, 1.18, 0.28]], 0.014, F.col('clothIvory'), 'cloth', { seg: 6 });
    }
    F.lathe(0.18, 1.38, -0.06, [[0.055, 0], [0.082, 0.07], [0.045, 0.14], [0.055, 0.17]], 0, F.col('stoneClayLight'), 'ceramic', { nu: 14 });
  }
});

/* 11. Common Billy Stove Range */
FURN({
  key: 'yuni_common_billy_stove_range', name: 'Cast-iron & banco billy-pot stove range', culture: 'yuni-common', tier: 'common',
  type: 'stove', role: 'hearth', setting: 'indoor',
  rooms: ['kitchen', 'cottage', 'living'], anchor: 'wall',
  clearance: { front: 0.85, left: 0.2, right: 0.2, back: 0 },
  materials: ['plaster', 'metal', 'bronze', 'ceramic', 'emissive'], w: 1.24, d: 0.72, h: 1.68, variants: 1,
  build: function (F) {
    const iron = F.col('ironCast'), banco = F.col('plasterTan'), copper = F.col('copper'), brass = F.col('brass');
    /* Lime-plastered banco hearth base & tiled heat-shield backsplash flush at z = -0.36 */
    F.box(0, 0, -0.02, 1.22, 0.12, 0.68, 0, banco, 'plaster');
    F.box(0, 0.12, -0.33, 1.20, 1.34, 0.06, 0, banco, 'plaster');
    F.box(0, 0.78, -0.295, 1.08, 0.56, 0.02, 0, F.col('stoneCobalt'), 'ceramic');
    /* Cast-iron range body on short cabriole legs */
    for (const sx of [-0.48, 0.48]) for (const sz of [-0.20, 0.24]) {
      F.lathe(sx, 0.12, sz, [[0.035, 0], [0.048, 0.06], [0.038, 0.12]], 0, iron, 'metal', { nu: 10 });
    }
    F.box(0, 0.24, 0.02, 1.06, 0.54, 0.56, 0, iron, 'metal');
    F.box(0, 0.78, 0.02, 1.12, 0.04, 0.60, 0, F.shade('ironCast', 0.08), 'metal');
    /* Glowing firebox grate on left + latched oven door with EST. stencil on right */
    F.box(-0.26, 0.34, 0.30, 0.34, 0.28, 0.025, 0, F.col('coalBed'), 'metal');
    F.box(-0.26, 0.37, 0.308, 0.26, 0.12, 0.02, 0, F.col('ember'), 'glow');
    for (let k = -2; k <= 2; k++) F.box(-0.26 + k * 0.055, 0.36, 0.315, 0.016, 0.16, 0.02, 0, iron, 'metal');
    F.box(0.24, 0.31, 0.30, 0.44, 0.38, 0.03, 0, F.shade('ironCast', 0.06), 'metal');
    F.decal(0.24, 0.42, 0.317, 0.32, 0.16, 0, 'yn_stove_plate', (g, W, H) => {
      ynf_gateStencil(g, W, H, 'YUNI IRON', 'EST.', F.css(brass), F.css(iron), F.css(iron));
    }, 'bronze');
    F.rod(-0.54, 0.79, 0.35, 0.54, 0.79, 0.35, 0.012, brass, 'bronze');
    /* Sheet-iron flue pipe rising & elbowing into wall collar at y = 1.66 */
    F.lathe(0, 0.82, -0.14, [[0.095, 0], [0.085, 0.06], [0.082, 0.70], [0.092, 0.78]], 0, iron, 'metal', { nu: 16 });
    F.tube([[0, 1.56, -0.14], [0, 1.63, -0.22], [0, 1.63, -0.34]], 0.082, iron, 'metal', { seg: 12 });
    /* Two turned copper & tin billy-cans with wire bail handles on the hotplates */
    for (const [bx, bz, r, bh, col] of [[-0.26, 0.06, 0.10, 0.21, copper], [0.24, 0.08, 0.085, 0.17, brass]]) {
      F.lathe(bx, 0.82, bz, [[r * 0.92, 0], [r, bh * 0.5], [r * 0.96, bh], [r * 1.04, bh + 0.015], [0.01, bh + 0.035]], 0, col, 'bronze', { nu: 16 });
      const bail = [];
      for (let i = 0; i <= 8; i++) { const a = (i / 8) * Math.PI; bail.push([bx + Math.cos(a) * r * 1.05, 0.82 + bh + Math.sin(a) * 0.09, bz]); }
      F.tube(bail, 0.006, iron, 'metal', { seg: 6 });
    }
    F.lamp(-0.26, 0.42, 0.36, 0.75, 5);
  }
});

/* 12. Common Stencil Bale Counter */
FURN({
  key: 'yuni_common_stencil_bale_counter', name: 'Chestnut & baled-wool stencil shop counter', culture: 'yuni-common', tier: 'common',
  type: 'counter', setting: 'indoor',
  rooms: ['shop', 'tavern', 'market'], anchor: 'floor',
  clearance: { front: 0.85, left: 0.2, right: 0.2, back: 0.75 },
  materials: ['timber', 'cloth', 'rope', 'bronze', 'plaster'], w: 1.88, d: 0.74, h: 0.96, variants: 2,
  build: function (F) {
    const chest = F.col('timberChestnut'), dark = F.col('timberWalnut'), oak = F.col('timberOak'), brass = F.col('brass');
    /* Plastered adobe end piers & mortised chestnut frame */
    for (const sx of [-0.84, 0.84]) {
      F.box(sx, 0, 0, 0.14, 0.86, 0.66, 0, F.col('plasterTan'), 'plaster');
    }
    F.box(0, 0.04, 0, 1.56, 0.05, 0.60, 0, dark, 'wood');
    F.box(0, 0.58, 0.28, 1.62, 0.26, 0.04, 0, chest, 'wood');
    F.box(0, 0.86, 0, 1.86, 0.065, 0.72, 0, oak, 'wood');
    /* Proud 2 mm AGRIC. & MECH. Gate-stencil front fascia */
    const lbl = F.variant ? 'WOOL & GRAIN' : 'AGRIC. & MECH.';
    F.decal(0, 0.61, 0.302, 1.38, 0.20, 0, 'yn_cnt_stencil_' + F.variant, (g, W, H) => {
      ynf_gateStencil(g, W, H, lbl, 'YUNI CO-OP.', F.css(F.col('plasterBone')), F.css(dark), F.css(F.col('stoneBlack')));
    }, 'plaster');
    /* Three corded burlap/wool bales stowed in the open under-counter bays */
    const baleCols = [F.col('sackingBurlap'), F.col('clothIndigo'), F.col('clothMadder')];
    for (let i = 0; i < 3; i++) {
      const bx = -0.48 + i * 0.48;
      F.pillow(bx, 0.29, 0.02, 0.40, 0.38, 0.50, 0, baleCols[i], 'cloth', { side: 0.55, puff: 0.45 });
      for (const rx of [-0.11, 0.11]) {
        F.tube([[bx + rx, 0.10, -0.24], [bx + rx, 0.49, -0.24], [bx + rx, 0.49, 0.28], [bx + rx, 0.10, 0.28]], 0.008, F.col('ropeFlax'), 'rope', { seg: 6 });
      }
    }
    /* Brass balance scale & ledger on counter top (reaches y = 0.96) */
    F.lathe(-0.56, 0.925, -0.06, [[0.055, 0], [0.018, 0.03], [0.035, 0.035]], 0, brass, 'bronze', { nu: 12 });
    F.box(0.46, 0.925, -0.04, 0.30, 0.032, 0.24, 0.12, F.col('clothMadder'), 'cloth');
  }
});

/* 13. Common Qanat Water Filter */
FURN({
  key: 'yuni_common_qanat_water_filter', name: 'Two-tier porous terracotta qanat drip water filter', culture: 'yuni-common', tier: 'common',
  type: 'vessel', role: 'store', setting: 'both',
  rooms: ['kitchen', 'living', 'hall', 'cottage', 'courtyard'], anchor: 'floor',
  clearance: { front: 0.65, left: 0.2, right: 0.2, back: 0.2 },
  materials: ['timber', 'ceramic', 'bronze', 'glass'], w: 0.68, d: 0.68, h: 1.44, variants: 1,
  build: function (F) {
    const teak = F.col('timberTeak'), walnut = F.col('timberWalnut'), clay = F.col('stoneClay'), clayLt = F.col('stoneClayLight'), brass = F.col('brass');
    /* Mortised 4-post teak stand with lower drip-cup deck & upper ring cradle */
    for (const sx of [-0.26, 0.26]) for (const sz of [-0.26, 0.26]) {
      F.lathe(sx, 0, sz, [[0.034, 0], [0.026, 0.48], [0.032, 0.52], [0.025, 0.96], [0.034, 1.00]], 0, walnut, 'wood', { nu: 12 });
    }
    for (const sy of [0.16, 0.80]) {
      for (const sz of [-0.26, 0.26]) F.box(0, sy, sz, 0.56, 0.04, 0.04, 0, teak, 'wood');
      for (const sx of [-0.26, 0.26]) F.box(sx, sy, 0, 0.04, 0.04, 0.56, 0, teak, 'wood');
    }
    F.box(0, 0.18, 0, 0.48, 0.028, 0.48, 0, teak, 'wood');
    /* Lower filtered cistern jar (y = 0.21..0.76) + brass spigot + ceramic drinking cup */
    F.lathe(0, 0.21, 0, [[0.14, 0], [0.23, 0.16], [0.24, 0.36], [0.18, 0.50], [0.20, 0.55]], 0, clay, 'ceramic', { nu: 22 });
    F.tube([[0, 0.34, 0.22], [0, 0.34, 0.30], [0, 0.29, 0.31]], 0.013, brass, 'bronze', { seg: 8 });
    F.rod(-0.03, 0.37, 0.28, 0.03, 0.37, 0.28, 0.008, brass, 'bronze');
    F.lathe(0.14, 0.21, 0.18, [[0.038, 0], [0.046, 0.08], [0.048, 0.09]], 0, F.col('ceramicCream'), 'ceramic', { nu: 12 });
    /* Upper porous sand-drip amphora (y = 0.78..1.43, zero coaxial overlap with lower jar) */
    F.lathe(0, 0.78, 0, [[0.15, 0], [0.25, 0.18], [0.26, 0.38], [0.19, 0.50], [0.21, 0.54], [0.15, 0.58], [0.04, 0.63], [0.025, 0.65]], 0,
      clayLt, 'ceramic', { nu: 22 });
    F.decal(0, 0.80, 0.282, 0.28, 0.09, 0, 'yn_qanat_tag', (g, W, H) => {
      ynf_gateStencil(g, W, H, 'QANAT', '', F.css(brass), F.css(walnut), F.css(F.col('stoneBlack')));
    }, 'bronze');
    /* Glass sight-tube gauge along front right post */
    F.rod(0.21, 0.28, 0.21, 0.21, 0.70, 0.21, 0.012, F.col('springWater'), 'glass');
  }
});

/* 14. Common Drover Tack Rack */
FURN({
  key: 'yuni_common_drover_tack_rack', name: 'Outback drover saddle-tree & stockwhip tack rack', culture: 'yuni-common', tier: 'common',
  type: 'rack', setting: 'both',
  rooms: ['stable', 'barracks', 'antechamber', 'store', 'hall'], anchor: 'wall',
  clearance: { front: 0.7, left: 0.1, right: 0.1, back: 0 },
  materials: ['timber', 'hide', 'rope', 'bronze'], w: 1.32, d: 0.52, h: 1.64, variants: 1,
  build: function (F) {
    const chest = F.col('timberChestnut'), dark = F.col('timberWalnut'), hide = F.col('leatherTan'), hideDk = F.col('leatherDark'), brass = F.col('brass');
    /* Back stiles & peg-rails flush at z = -0.26, plus slatted boot bench at floor */
    for (const sx of [-0.58, 0.58]) {
      F.box(sx, 0, -0.235, 0.07, 1.62, 0.05, 0, dark, 'wood');
      F.box(sx, 0, 0.0, 0.06, 0.34, 0.46, 0, chest, 'wood');
      F.beam(sx, 0.34, 0.20, sx, 0.86, -0.22, 0.045, 0.045, chest, 'wood');
    }
    for (const sy of [0.36, 0.96, 1.48]) F.box(0, sy, -0.235, 1.26, 0.10, 0.045, 0, chest, 'wood');
    for (let k = -2; k <= 2; k++) F.box(0, 0.32, k * 0.085, 1.18, 0.025, 0.055, 0, chest, 'wood');
    /* Arched central saddle-tree horn & draped leather stock-saddle */
    F.beam(0, 0.94, -0.22, 0, 1.02, 0.20, 0.12, 0.08, dark, 'wood');
    F.pillow(0, 1.07, 0.0, 0.42, 0.12, 0.42, 0, hide, 'hide', { side: 0.3, puff: 0.8 });
    for (const sx of [-0.21, 0.21]) {
      F.box(sx, 0.74, 0.02, 0.03, 0.30, 0.28, 0, hideDk, 'hide');
      F.tube([[sx, 0.74, 0.02], [sx * 1.08, 0.62, 0.02], [sx * 0.92, 0.62, 0.02], [sx, 0.74, 0.02]], 0.008, brass, 'bronze', { seg: 6 });
    }
    /* Upper turned pegs + coiled kangaroo-hide stockwhip + hemp lariat + brass water canteen */
    for (const px of [-0.42, -0.16, 0.16, 0.42]) F.rod(px, 1.52, -0.22, px, 1.56, -0.08, 0.016, dark, 'wood');
    const whip = [];
    for (let i = 0; i <= 20; i++) {
      const a = (i / 20) * F.TAU * 2.0, r = 0.11 - i * 0.0015;
      whip.push([-0.42 + Math.cos(a) * r, 1.40 + Math.sin(a) * r * 1.25, -0.10 + (i % 2) * 0.01]);
    }
    F.tube(whip, 0.013, hideDk, 'hide', { seg: 8 });
    const ropeLoop = [];
    for (let i = 0; i <= 18; i++) {
      const a = (i / 18) * F.TAU * 1.8, r = 0.12;
      ropeLoop.push([0.42 + Math.cos(a) * r, 1.38 + Math.sin(a) * r * 1.2, -0.10]);
    }
    F.tube(ropeLoop, 0.014, F.col('ropeFlax'), 'rope', { seg: 8 });
    F.ell(0.16, 1.34, -0.11, 0.085, 0.095, 0.045, 0, brass, 'bronze');
  }
});

/* 15. Common Stalker Trophy Plaques */
FURN({
  key: 'yuni_common_stalker_trophy_plaques', name: 'Mounted Catch-Stalker optic & mandible trophy plaque', culture: 'yuni-common', tier: 'common',
  type: 'art', setting: 'indoor',
  rooms: ['tavern', 'hall', 'barracks', 'living'], anchor: 'wall',
  clearance: { front: 0, left: 0, right: 0, back: 0 },
  materials: ['timber', 'metal', 'bronze', 'glass', 'emissive'], w: 0.96, d: 0.32, h: 0.78, variants: 2,
  build: function (F) {
    const walnut = F.col('timberWalnut'), chest = F.col('timberChestnut'), alloy = F.col('stalkerAlloy'), iron = F.col('ironCast'), brass = F.col('brass');
    /* Heraldic shield back-board flush at z = -0.16 (h = 0.78 -> eye-hung hem >= 1.21 m) */
    F.box(0, 0.08, -0.14, 0.88, 0.62, 0.04, 0, walnut, 'wood');
    const shArch = [];
    for (let i = 0; i <= 12; i++) {
      const s = -1 + 2 * i / 12;
      shArch.push([s * 0.42, 0.68 + (1 - s * s) * 0.08, -0.135]);
    }
    F.tube(shArch, 0.024, walnut, 'wood', { seg: 8 });
    F.box(0, 0.12, -0.115, 0.78, 0.54, 0.025, 0, chest, 'wood');
    /* Crossed segmented Stalker alloy mandible-scythes */
    for (const sx of [-1, 1]) {
      const mand = [
        [-sx * 0.12, 0.24, -0.08],
        [sx * 0.22, 0.44, -0.02],
        [sx * 0.42, 0.62, 0.06],
        [sx * 0.34, 0.72, 0.11]
      ];
      F.tube(mand, (t) => 0.032 * (1 - t * 0.68), alloy, 'metal', { seg: 8 });
      F.tube([[sx * 0.10, 0.34, -0.07], [sx * 0.38, 0.18, 0.04], [sx * 0.44, 0.08, 0.08]], (t) => 0.026 * (1 - t * 0.65), iron, 'metal', { seg: 8 });
    }
    /* Salvaged Stalker armored turret head + multi-lens optic cluster */
    F.ell(0, 0.42, -0.01, 0.18, 0.14, 0.11, 0, alloy, 'metal');
    F.ell(0, 0.42, 0.03, 0.14, 0.12, 0.10, 0, iron, 'metal');
    F.ell(0, 0.42, 0.11, 0.055, 0.055, 0.025, 0, brass, 'bronze');
    F.ball(0, 0.42, 0.13, 0.038, F.col('stalkerLens'), F.variant ? 'glow' : 'glass');
    for (const [ox, oy] of [[-0.075, 0.47], [0.075, 0.47], [0, 0.33]]) {
      F.ball(ox, oy, 0.10, 0.022, F.col('stalkerLens'), 'glow');
    }
    /* Proud brass CATCH stencil trophy plate */
    F.decal(0, 0.13, -0.10, 0.46, 0.11, 0, 'yn_stalker_plaque_' + F.variant, (g, W, H) => {
      ynf_gateStencil(g, W, H, F.variant ? 'NORTH CATCH' : 'CATCH TROPHY', '', F.css(brass), F.css(walnut), F.css(F.col('stoneBlack')));
    }, 'bronze');
  }
});

/* ================================================================ SAHELIAN (4) */

/* 16. Sahelian Djenne Pilaster Chest */
FURN({
  key: 'yuni_sahelian_djenne_pilaster_chest', name: 'Djenne buttress-pilaster & zanko-finial cedar chest', culture: 'sahelian', tier: 'common',
  type: 'storage', role: 'chest', setting: 'indoor',
  rooms: ['bedroom', 'living', 'cottage', 'hall'], anchor: 'wall',
  clearance: { front: 0.75, left: 0.1, right: 0.1, back: 0 },
  materials: ['timber', 'bronze', 'plaster'], w: 1.34, d: 0.58, h: 0.86, variants: 2,
  build: function (F) {
    const sepia = F.col('timberSepia'), oak = F.col('timberOak'), teak = F.col('timberTeak'), brass = F.col('brass');
    /* Flush back chest body at z = -0.29 on carved block feet */
    for (const sx of [-0.58, 0.58]) for (const sz of [-0.22, 0.20]) {
      F.frustum(sx, 0, sz, 0.055, 0.045, 0.10, 0, sepia, 'wood', 4);
    }
    F.box(0, 0.10, -0.02, 1.26, 0.58, 0.54, 0, oak, 'wood');
    F.box(0, 0.68, -0.02, 1.30, 0.06, 0.56, 0, teak, 'wood');
    /* Four battered Djenne-style engaged pilasters rising to conical sarafar / zanko finials (y = 0.85) */
    for (const px of [-0.58, -0.20, 0.20, 0.58]) {
      F.frustum(px, 0.08, 0.24, 0.055, 0.038, 0.66, 0, sepia, 'wood', 4);
      F.cone(px, 0.74, 0.24, 0.042, 0.11, 0, F.variant ? F.col('plasterLaterite') : sepia, F.variant ? 'plaster' : 'wood');
      F.rod(px, 0.42, 0.24, px, 0.42, 0.285, 0.012, sepia, 'wood');
    }
    /* Central zanko mud-and-brass crest + studded brass lockplate + geometric front inlays */
    F.cone(0, 0.74, 0.0, 0.055, 0.11, 0, F.col('plasterClay'), 'plaster');
    F.box(0, 0.46, 0.255, 0.14, 0.20, 0.022, 0, brass, 'bronze');
    for (const bx of [-0.39, 0.39]) {
      F.decal(bx, 0.22, 0.252, 0.26, 0.36, 0, 'yn_djenne_chest_' + F.variant, (g, W, H) => {
        ynf_tiebelePaint(g, W, H, F.css(F.col('lateriteRed')), F.css(F.col('mudBlack')), F.css(F.col('chalkWhite')), F.css(F.col('plasterClay')));
      }, 'wood');
    }
  }
});

/* 17. Sahelian Tiebele Wall Hanging */
FURN({
  key: 'yuni_sahelian_tiebele_wall_hanging', name: 'Tiebele geometric bogolanfini mud-cloth wall hanging', culture: 'sahelian', tier: 'common',
  type: 'banner', role: 'tapestry', setting: 'indoor',
  rooms: ['hall', 'living', 'bedroom', 'cottage'], anchor: 'wall',
  clearance: { front: 0, left: 0, right: 0, back: 0 },
  materials: ['timber', 'cloth', 'rope', 'plaster'], w: 1.28, d: 0.12, h: 1.24, variants: 2,
  build: function (F) {
    const sepia = F.col('timberSepia'), bone = F.col('clothBone');
    /* Toron crossbar & wall pegs flush at z = -0.06 (h = 1.24 -> top-hung hem >= 1.21 m) */
    for (const sx of [-0.50, 0.50]) F.box(sx, 1.15, -0.035, 0.05, 0.07, 0.05, 0, sepia, 'wood');
    F.rod(-0.62, 1.19, -0.005, 0.62, 1.19, -0.005, 0.024, sepia, 'wood');
    for (const sx of [-0.62, 0.62]) F.cone(sx, 1.17, -0.005, 0.032, 0.06, 0, F.col('plasterLaterite'), 'plaster');
    /* Hanging cloth panel + proud Tiebele mud-cloth geometric decal */
    F.box(0, 0.14, -0.015, 1.12, 1.03, 0.022, 0, bone, 'cloth');
    for (let k = -4; k <= 4; k++) {
      F.rod(k * 0.12, 1.16, -0.005, k * 0.12, 1.21, -0.005, 0.008, F.col('thatchStraw'), 'rope');
    }
    F.decal(0, 0.16, -0.002, 1.06, 0.98, 0, 'yn_tiebele_hang_' + F.variant, (g, W, H) => {
      const c1 = F.variant ? F.css(F.col('clothIndigo')) : F.css(F.col('lateriteRed'));
      ynf_tiebelePaint(g, W, H, c1, F.css(F.col('mudBlack')), F.css(F.col('chalkWhite')), F.css(bone));
    }, 'cloth');
    /* Weighted terracotta/mud bead tassels along bottom hem (y = 0..0.14) */
    for (let k = -5; k <= 5; k++) {
      const tx = k * 0.10;
      F.rod(tx, 0.02, -0.012, tx, 0.14, -0.012, 0.008, F.col('thatchStraw'), 'rope');
      F.ball(tx, 0.035, -0.012, 0.018, F.col('plasterLaterite'), 'plaster');
    }
  }
});

/* 18. Sahelian Calabash Rack */
FURN({
  key: 'yuni_sahelian_calabash_rack', name: 'Toron-pegged Sahelian pyrographed calabash rack', culture: 'sahelian', tier: 'common',
  type: 'shelf', role: 'store', setting: 'indoor',
  rooms: ['kitchen', 'living', 'cottage', 'store'], anchor: 'wall',
  clearance: { front: 0.65, left: 0.1, right: 0.1, back: 0 },
  materials: ['timber', 'rope', 'food', 'plaster'], w: 1.16, d: 0.44, h: 1.62, variants: 1,
  build: function (F) {
    const sepia = F.col('timberSepia'), oak = F.col('timberOak'), gourd = F.col('gourdWarm'), gourdDk = F.col('gourdDeep');
    /* Ladder-stiles & back braces flush at z = -0.22 */
    for (const sx of [-0.52, 0.52]) {
      F.box(sx, 0, -0.195, 0.055, 1.60, 0.05, 0, sepia, 'wood');
      F.box(sx, 0, 0.16, 0.05, 1.54, 0.05, 0, sepia, 'wood');
    }
    F.box(0, 0.18, -0.20, 1.08, 1.32, 0.03, 0, oak, 'wood');
    for (const sy of [0.22, 0.68, 1.14, 1.52]) {
      F.box(0, sy, -0.02, 1.12, 0.035, 0.38, 0, oak, 'wood');
      for (const sx of [-0.52, 0.52]) {
        F.rod(sx - 0.04, sy + 0.02, 0.16, sx + 0.04, sy + 0.02, 0.21, 0.012, F.col('thatchStraw'), 'rope');
      }
    }
    /* Nested pyrographed hemispherical & bottle calabash gourds on three shelves */
    for (let i = 0; i < 3; i++) {
      const gx = -0.32 + i * 0.32;
      /* Bottom shelf: large grain calabashes, middle one filled with golden millet */
      F.lathe(gx, 0.255, 0.0, [[0.06, 0], [0.135, 0.08], [0.14, 0.18], [0.11, 0.23]], 0, i % 2 ? gourdDk : gourd, 'wood', { nu: 18 });
      if (i === 1) F.dome(gx, 0.44, 0.0, 0.105, 0.06, 0, F.col('grainGold'), 'food');
      else F.dome(gx, 0.47, 0.0, 0.115, 0.07, 0, gourd, 'wood');
      /* Mid shelf: stacked nested drinking bowls */
      F.lathe(gx, 0.715, 0.0, [[0.05, 0], [0.12, 0.07], [0.115, 0.15]], 0, gourd, 'wood', { nu: 16 });
      F.lathe(gx, 0.84, 0.0, [[0.04, 0], [0.092, 0.06], [0.088, 0.12]], 0, gourdDk, 'wood', { nu: 14 });
      /* Top shelf: long-necked bottle gourds + mud stoppers */
      F.lathe(gx, 1.175, 0.0, [[0.05, 0], [0.105, 0.09], [0.05, 0.19], [0.032, 0.28], [0.04, 0.32]], 0, i === 0 ? gourdDk : gourd, 'wood', { nu: 16 });
      F.cone(gx, 1.49, 0.0, 0.028, 0.05, 0, F.col('plasterLaterite'), 'plaster');
    }
  }
});

/* 19. Sahelian Double Mortar & Pestle */
FURN({
  key: 'yuni_sahelian_mortar_pestle_double', name: 'Carved double tree-trunk millet mortar & pestles', culture: 'sahelian', tier: 'common',
  type: 'workstation', job: 'milling', setting: 'both',
  rooms: ['kitchen', 'cottage', 'living', 'workshop'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.35, right: 0.35, back: 0.75 },
  materials: ['timber', 'rope', 'food'], w: 0.92, d: 0.56, h: 1.18, variants: 1,
  build: function (F) {
    const sepia = F.col('timberSepia'), oak = F.col('timberOak'), teak = F.col('timberTeak');
    /* Carved hardwood base sled linking twin hourglass tree-trunk mortars */
    F.box(0, 0, 0, 0.84, 0.07, 0.44, 0, sepia, 'wood');
    for (const sx of [-0.23, 0.23]) {
      F.lathe(sx, 0.05, 0, [
        [0.21, 0], [0.19, 0.08], [0.12, 0.24], [0.13, 0.32], [0.22, 0.48], [0.23, 0.58], [0.17, 0.59], [0.15, 0.46]
      ], 0, oak, 'wood', { nu: 20 });
      /* Braided straw grip ring at waist */
      F.tube((() => { const p = []; for (let i = 0; i <= 16; i++) { const a = (i / 16) * F.TAU; p.push([sx + Math.cos(a) * 0.132, 0.31, Math.sin(a) * 0.132]); } return p; })(),
        0.014, F.col('thatchStraw'), 'rope', { seg: 6 });
      /* Mounded millet grain inside bowl */
      F.dome(sx, 0.52, 0, 0.155, 0.07, 0, F.col('grainGold'), 'food');
    }
    /* Two long double-bulb hardwood pounding pestles resting at opposing angles (to y = 1.16) */
    F.tube([[-0.23, 0.54, -0.02], [-0.28, 0.84, 0.04], [-0.33, 1.15, 0.10]],
      (t) => 0.036 - 0.015 * Math.sin(t * Math.PI), teak, 'wood', { seg: 10 });
    F.tube([[0.23, 0.54, 0.02], [0.28, 0.85, -0.04], [0.33, 1.16, -0.10]],
      (t) => 0.036 - 0.015 * Math.sin(t * Math.PI), sepia, 'wood', { seg: 10 });
  }
});

/* ================================================================ YUNI POOR (5) */

/* 20. Poor Musgum Grain Urn */
FURN({
  key: 'yuni_poor_musgum_grain_urn', name: 'Fluted Musgum adobe indoor grain urn', culture: 'yuni-poor', tier: 'poor',
  type: 'vessel', role: 'store', setting: 'both',
  rooms: ['cottage', 'kitchen', 'living', 'store'], anchor: 'floor',
  clearance: { front: 0.55, left: 0.2, right: 0.2, back: 0.2 },
  materials: ['plaster', 'stone', 'thatch', 'rope'], w: 0.78, d: 0.78, h: 1.36, variants: 2,
  build: function (F) {
    const clay = F.variant ? F.col('stoneClayLight') : F.col('stoneClay');
    /* Three laterite hearth-stone feet keeping grain dry above floor */
    for (let k = 0; k < 3; k++) {
      const a = (k / 3) * F.TAU + 0.3;
      F.ell(Math.cos(a) * 0.22, 0.07, Math.sin(a) * 0.22, 0.10, 0.07, 0.09, a, F.col('stoneLaterite'), 'stone');
    }
    /* Catenary-fluted Musgum adobe shell body */
    F.lathe(0, 0.09, 0, [
      [0.18, 0], [0.33, 0.16], [0.36, 0.42], [0.33, 0.72], [0.24, 0.94], [0.19, 1.04], [0.22, 1.09]
    ], 0, clay, 'plaster', { nu: 28, flute: { n: 14, amp: 0.055, sharp: 2 } });
    /* Coiled straw conical cap + coir rope binding reaching y = 1.35 */
    F.lathe(0, 1.15, 0, [[0.24, 0], [0.18, 0.07], [0.09, 0.15], [0.02, 0.20]], 0, F.col('thatchStraw'), 'thatch', { nu: 18 });
    F.tube((() => { const p = []; for (let i = 0; i <= 16; i++) { const a = (i / 16) * F.TAU; p.push([Math.cos(a) * 0.205, 1.13, Math.sin(a) * 0.205]); } return p; })(),
      0.014, F.col('ropeCoir'), 'rope', { seg: 6 });
  }
});

/* 21. Poor Corrugated Salvage Cot */
FURN({
  key: 'yuni_poor_corrugated_salvage_cot', name: 'Salvaged corrugated-tin & rope-webbing cot', culture: 'yuni-poor', tier: 'poor',
  type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'barracks'], anchor: 'floor',
  clearance: { front: 0.65, left: 0.35, right: 0.35, back: 0.1 },
  materials: ['timber', 'metal', 'rustSteel', 'rope', 'cloth', 'thatch'], w: 1.94, d: 0.92, h: 0.78, variants: 2,
  build: function (F) {
    const pole = F.col('timberPole'), dark = F.col('timberWalnut'), tin = F.col('tinGalv'), rust = F.col('rustTin');
    const quilt = F.variant ? F.col('clothMadder') : F.col('clothIndigo');
    /* Rough timber corner posts (headboard side at -x reaches y = 0.77) & side rails */
    for (const sz of [-0.41, 0.41]) {
      F.cyl(-0.92, 0, sz, 0.036, 0.77, 0, dark, 'wood');
      F.cyl(0.92, 0, sz, 0.036, 0.52, 0, dark, 'wood');
      F.rod(-0.92, 0.30, sz, 0.92, 0.30, sz, 0.028, pole, 'wood');
    }
    for (const sx of [-0.92, 0.92]) F.rod(sx, 0.30, -0.41, sx, 0.30, 0.41, 0.028, pole, 'wood');
    /* Salvaged corrugated galvanized-tin headboard & foot panel (rippled vertical tubes/slats) */
    for (let k = -4; k <= 4; k++) {
      const z = k * 0.088;
      F.cyl(-0.91 + (k % 2) * 0.016, 0.33, z, 0.024, 0.41, 0, k === 2 ? rust : tin, k === 2 ? 'rust' : 'metal');
      F.cyl(0.91 + (k % 2) * 0.014, 0.28, z, 0.022, 0.21, 0, k === -1 ? rust : tin, k === -1 ? 'rust' : 'metal');
    }
    /* Coir rope webbing + straw ticking mattress + patched quilt & cloth bolster */
    for (let i = -3; i <= 3; i++) F.rod(i * 0.24, 0.31, -0.40, i * 0.24, 0.31, 0.40, 0.009, F.col('ropeCoir'), 'rope');
    F.pillow(0, 0.38, 0, 1.76, 0.13, 0.78, 0, F.col('thatchStraw'), 'thatch', { side: 0.45, puff: 0.45 });
    F.pillow(0.18, 0.45, 0, 1.34, 0.07, 0.80, 0, quilt, 'cloth', { side: 0.25, puff: 0.5 });
    F.box(0.32, 0.485, 0.12, 0.26, 0.022, 0.22, 0.08, F.col('clothSaffron'), 'cloth');
    F.bolster(-0.68, 0.49, 0, 0.72, 0.085, Math.PI * 0.5, F.col('clothIvory'), 'cloth');
  }
});

/* 22. Poor Oil Tin Brazier */
FURN({
  key: 'yuni_poor_oil_tin_brazier', name: 'Punched kerosene-tin salvage charcoal brazier', culture: 'yuni-poor', tier: 'poor',
  type: 'brazier', setting: 'both',
  rooms: ['cottage', 'living', 'kitchen', 'tavern'], anchor: 'floor',
  clearance: { front: 0.45, left: 0.45, right: 0.45, back: 0.45 },
  materials: ['metal', 'rustSteel', 'stone', 'emissive'], w: 0.48, d: 0.48, h: 0.62, variants: 1,
  build: function (F) {
    const tin = F.col('tinGalv'), rust = F.col('rustTin'), coal = F.col('coalBed');
    /* Splayed strap-iron legs & cross-ring */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      F.beam(sx * 0.21, 0, sz * 0.21, sx * 0.15, 0.20, sz * 0.15, 0.028, 0.022, rust, 'rust');
    }
    F.box(0, 0.16, 0, 0.32, 0.025, 0.32, 0, rust, 'rust');
    /* Salvaged square 4-gallon kerosene tin body with rolled seam & punched vent decals */
    F.box(0, 0.18, 0, 0.34, 0.34, 0.34, 0, tin, 'metal');
    F.box(0, 0.51, 0, 0.36, 0.025, 0.36, 0, rust, 'rust');
    for (let k = 0; k < 4; k++) {
      const a = k * Math.PI * 0.5;
      F.decal(Math.sin(a) * 0.172, 0.22, Math.cos(a) * 0.172, 0.28, 0.26, a, 'yn_tin_vents', (g, W, H) => {
        g.fillStyle = F.css(tin); g.fillRect(0, 0, W, H);
        g.strokeStyle = F.css(rust); g.lineWidth = 2; g.strokeRect(3, 3, W - 6, H - 6);
        for (let r = 0; r < 3; r++) for (let c = 0; c < 4; c++) {
          const cx = W * (0.2 + c * 0.2), cy = H * (0.24 + r * 0.26), s = W * 0.055;
          g.fillStyle = r === 2 ? F.css(F.col('ember')) : F.css(coal);
          g.beginPath(); g.moveTo(cx, cy - s); g.lineTo(cx + s, cy); g.lineTo(cx, cy + s); g.lineTo(cx - s, cy); g.closePath(); g.fill();
        }
      }, 'metal');
    }
    /* Wire carry loops, charcoal bed & glowing embers reaching y = 0.60 */
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.18, 0.46, -0.06], [sx * 0.23, 0.42, 0], [sx * 0.18, 0.46, 0.06]], 0.007, rust, 'rust', { seg: 6 });
    }
    F.box(0, 0.48, 0, 0.30, 0.05, 0.30, 0, coal, 'stone');
    for (let i = 0; i < 5; i++) {
      const a = i * 1.25;
      F.blob(Math.cos(a) * 0.07, 0.55, Math.sin(a) * 0.07, 0.055, 0.07, a, i % 2 ? F.col('flame') : F.col('ember'), 'glow');
    }
    F.blob(0, 0.57, 0, 0.06, 0.07, 0, F.col('flame'), 'glow');
    F.lamp(0, 0.56, 0, 0.85, 6);
  }
});

/* 23. Poor Thatch Shade Bench */
FURN({
  key: 'yuni_poor_thatch_shade_bench', name: 'Forked-branch & bound-thatch shade bench', culture: 'yuni-poor', tier: 'poor',
  type: 'bench', setting: 'both',
  rooms: ['cottage', 'living', 'hall', 'tavern'], anchor: 'floor',
  clearance: { front: 0.65, left: 0.2, right: 0.2, back: 0.15 },
  materials: ['timber', 'thatch', 'rope'], w: 1.56, d: 0.56, h: 0.84, variants: 1,
  build: function (F) {
    const pole = F.col('timberPole'), dark = F.col('timberWalnut'), straw = F.col('thatchStraw'), reed = F.col('reedDry');
    /* Forked pole legs, diagonal cross-stretchers & canted backrest posts */
    for (const sx of [-0.68, 0, 0.68]) {
      F.rod(sx, 0, 0.21, sx, 0.45, 0.19, 0.032, dark, 'wood');
      F.rod(sx, 0, -0.19, sx, 0.45, -0.18, 0.032, dark, 'wood');
      F.rod(sx, 0.43, -0.18, sx, 0.83, -0.25, 0.028, pole, 'wood');
      F.rod(sx, 0.18, -0.18, sx, 0.18, 0.20, 0.022, pole, 'wood');
    }
    F.rod(-0.72, 0.18, 0, 0.72, 0.18, 0, 0.024, pole, 'wood');
    /* Bound reed-and-thatch seat rolls & woven thatch backrest bundle with coir lashings */
    for (let k = -2; k <= 2; k++) {
      F.bolster(0, 0.47, k * 0.085, 1.52, 0.048, 0, k % 2 ? reed : straw, 'thatch', { gather: 0.85 });
    }
    for (const sy of [0.62, 0.76]) {
      F.bolster(0, sy, -0.22 - (sy - 0.62) * 0.18, 1.50, 0.052, 0, straw, 'thatch', { gather: 0.85 });
    }
    for (const lx of [-0.68, -0.24, 0.24, 0.68]) {
      F.tube([[lx, 0.42, -0.22], [lx, 0.52, -0.22], [lx, 0.52, 0.23], [lx, 0.42, 0.23]], 0.010, F.col('ropeCoir'), 'rope', { seg: 6 });
    }
  }
});

/* 24. Poor Cork-Hat Pegboard */
FURN({
  key: 'yuni_poor_cork_hat_pegboard', name: 'Adzed plank pegboard with cork-brimmed drover hats', culture: 'yuni-poor', tier: 'poor',
  type: 'art', setting: 'indoor',
  rooms: ['cottage', 'living', 'bedroom', 'antechamber'], anchor: 'wall',
  clearance: { front: 0, left: 0, right: 0, back: 0 },
  materials: ['timber', 'cloth', 'rope', 'metal'], w: 0.98, d: 0.36, h: 0.68, variants: 2,
  build: function (F) {
    const dark = F.col('timberWalnut'), cork = F.col('corkTan'), coat = F.col('oilskin');
    /* Adzed plank peg-rail + vertical coat batten flush at z = -0.18 (h = 0.68 -> eye-hung hem >= 1.26 m) */
    F.box(0, 0.46, -0.16, 0.92, 0.18, 0.04, 0, dark, 'wood');
    F.box(0.02, 0.04, -0.165, 0.34, 0.46, 0.025, 0, coat, 'cloth');
    for (const px of [-0.32, 0.02, 0.34]) {
      F.rod(px, 0.53, -0.15, px, 0.57, 0.04, 0.016, F.col('timberPole'), 'wood');
    }
    /* Center peg: draped oilskin duster collar & tin billy-mug */
    F.tube([[-0.08, 0.54, -0.08], [-0.14, 0.28, -0.06], [-0.11, 0.03, -0.08]], 0.045, coat, 'cloth', { seg: 8 });
    F.tube([[0.12, 0.54, -0.08], [0.18, 0.28, -0.06], [0.15, 0.03, -0.08]], 0.045, coat, 'cloth', { seg: 8 });
    /* Left & right pegs: wide-brimmed Yuni bush felt hats with dangling corks on strings! */
    const hatCols = [F.col('plasterTan'), F.variant ? F.col('clothMadder') : F.col('clothIndigo')];
    for (let hi = 0; hi < 2; hi++) {
      const hx = hi === 0 ? -0.32 : 0.34, hy = 0.52;
      /* Tilted hat brim & pinched drover crown (centred at z = 0.01 -> back at -0.155, clear of -0.18) */
      F.lathe(hx, hy - 0.04, 0.01, [[0.165, 0], [0.14, 0.02], [0.09, 0.03], [0.085, 0.12], [0.05, 0.15], [0, 0.155]], 0, hatCols[hi], 'cloth', { nu: 18 });
      /* 6 dangling fly-chaser cork bobbles around brim */
      for (let k = 0; k < 6; k++) {
        const a = (k / 6) * F.TAU + 0.3, cx = hx + Math.cos(a) * 0.148, cz = 0.01 + Math.sin(a) * 0.11;
        F.rod(cx, hy - 0.04, cz, cx, hy - 0.13, cz, 0.004, F.col('ropeCoir'), 'rope');
        F.cyl(cx, hy - 0.16, cz, 0.012, 0.032, 0, cork, 'wood');
      }
    }
    /* Hanging tin pannikin mug on center-right peg (closed manifold lathe shell) */
    F.lathe(0.02, 0.40, 0.05, [[0, 0], [0.042, 0], [0.046, 0.09], [0.048, 0.10], [0.043, 0.10], [0.039, 0.012], [0, 0.012]], 0, F.col('tinGalv'), 'metal', { nu: 12 });
  }
});

/* ======================================================================
   Yuni Native Bath Suite (Wave C: yuni-court, shared by yuni-common/poor/order/geomancer)
   ====================================================================== */
FURN({
  key: 'yuni_court_tadelakt_bathtub', name: 'Sculpted tadelakt lime-plaster bath with trencadis mosaic apron and brass spout',
  culture: 'yuni-court', tier: 'court', type: 'vessel', role: 'bathtub', setting: 'indoor',
  rooms: ['bath'], anchor: 'floor', clearance: { front: 0.8, left: 0.4, right: 0.4 },
  materials: ['plaster', 'ceramic', 'metal', 'glass', 'cloth'], w: 1.82, d: 0.96, h: 0.86, variants: 2,
  build: function (F) {
    const pl = F.col('ceramicWhite'), tq = F.col('stoneTurquoise'), cb = F.col('stoneCobalt'), br = F.col('brass');
    F.box(0, 0, 0, 1.80, 0.12, 0.94, 0, F.col('bancoMud'), 'plaster');
    for (const sx of [-0.76, 0.76]) F.box(sx, 0.12, 0, 0.18, 0.50, 0.88, 0, pl, 'plaster');
    for (const sz of [-0.36, 0.36]) F.box(0, 0.12, sz, 1.44, 0.50, 0.14, 0, pl, 'plaster');
    for (const sx of [-0.77, 0.77]) F.box(sx, 0.62, 0, 0.20, 0.05, 0.92, 0, tq, 'ceramic');
    for (const sz of [-0.38, 0.38]) F.box(0, 0.62, sz, 1.44, 0.05, 0.16, 0, tq, 'ceramic');
    F.box(0, 0.52, 0, 1.38, 0.035, 0.58, 0, F.col('springWater'), 'glass');
    F.tube([[0, 0.67, -0.38], [0, 0.82, -0.30], [0, 0.74, -0.18]], 0.020, br, 'metal', { seg: 8 });
    const cPl = F.css(pl), cTq = F.css(tq), cCb = F.css(cb), cSf = F.css(F.col('clothSaffron'));
    F.decal(0, 0.37, 0.435, 1.18, 0.24, 0, 'yuni-bath-trencadis-wave', function (g, W, H) {
      g.fillStyle = cPl; g.fillRect(0, 0, W, H);
      const cols = [cTq, cCb, cSf];
      for (let i = 0; i < 18; i++) {
        g.fillStyle = cols[i % 3];
        g.beginPath(); g.arc(16 + i * ((W - 32) / 17), H * 0.5 + Math.sin(i * 0.7) * H * 0.22, 8, 0, Math.PI * 2); g.fill();
      }
    }, 'ceramic');
    F.pillow(0.74, 0.70, 0.16, 0.22, 0.05, 0.34, 0, F.col(F.variant ? 'clothIndigo' : 'clothIvory'), 'cloth', { side: 0.4 });
  }
});
FURN({
  key: 'yuni_court_trencadis_privy', name: 'Tadelakt and walnut water closet with brass qanat flush pipe',
  culture: 'yuni-court', tier: 'common', type: 'vessel', role: 'toilet', setting: 'indoor',
  rooms: ['bath'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['plaster', 'ceramic', 'timber', 'metal'], w: 0.68, d: 0.68, h: 1.38, variants: 1,
  build: function (F) {
    const pl = F.col('ceramicWhite'), wl = F.col('timberWalnut'), tq = F.col('stoneTurquoise'), br = F.col('brass');
    F.box(0, 0, -0.30, 0.66, 1.32, 0.08, 0, pl, 'plaster');
    F.lathe(0, 1.08, -0.16, [[0, 0], [0.12, 0], [0.14, 0.12], [0.12, 0.24], [0, 0.26]], 0, tq, 'ceramic', { nu: 14 });
    F.rod(0, 1.08, -0.16, 0, 0.44, -0.16, 0.020, br, 'metal');
    F.lathe(0, 0, 0.05, [[0, 0], [0.18, 0], [0.13, 0.14], [0.19, 0.38], [0.21, 0.42], [0.16, 0.42], [0.12, 0.24], [0, 0.24]], 0, pl, 'ceramic', { nu: 16 });
    const ring = []; for (let k = 0; k <= 16; k++) { const a = k / 16 * Math.PI * 2; ring.push([Math.sin(a) * 0.17, 0.44, 0.05 + Math.cos(a) * 0.17]); }
    F.tube(ring, 0.028, wl, 'wood', { seg: 6 });
  }
});
FURN({
  key: 'yuni_court_brass_washstand', name: 'Catenary walnut washstand with hammered brass hammam basin and mirror',
  culture: 'yuni-court', tier: 'court', type: 'vessel', role: 'washbasin', setting: 'indoor',
  rooms: ['bath', 'bedroom'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'metal', 'ceramic', 'glass', 'cloth'], w: 0.82, d: 0.58, h: 1.54, variants: 2,
  build: function (F) {
    const wl = F.col('timberWalnut'), br = F.col('brass'), tq = F.col('stoneTurquoise');
    F.box(0, 0, -0.25, 0.78, 1.44, 0.08, 0, F.col('ceramicWhite'), 'plaster');
    for (const sx of [-0.32, 0.32]) F.tube([[sx, 0, 0.20], [sx * 0.82, 0.38, 0.06], [sx, 0.76, 0.18]], 0.026, wl, 'wood', { seg: 8 });
    for (const sx of [-0.32, 0.32]) F.rod(sx, 0, -0.18, sx, 0.76, -0.18, 0.026, wl, 'wood');
    F.box(0, 0.76, 0.02, 0.78, 0.045, 0.48, 0, wl, 'wood');
    F.lathe(0, 0.805, 0.03, [[0, 0], [0.12, 0], [0.22, 0.08], [0.24, 0.13], [0.21, 0.13], [0.18, 0.07], [0.10, 0.015], [0, 0.015]], 0, br, 'metal', { nu: 18 });
    F.cyl(0, 0.87, 0.03, 0.17, 0.015, 0, F.col('springWater'), 'glass');
    F.tube([[0, 0.96, -0.21], [0, 1.05, -0.11], [0, 0.96, -0.02]], 0.016, br, 'metal', { seg: 8 });
    F.tube([[-0.18, 1.08, -0.20], [-0.14, 1.44, -0.20], [0, 1.52, -0.20], [0.14, 1.44, -0.20], [0.18, 1.08, -0.20], [-0.18, 1.08, -0.20]], 0.018, tq, 'ceramic', { seg: 6 });
    F.box(0.36, 0.50, 0.02, 0.04, 0.24, 0.22, 0, F.col(F.variant ? 'clothSaffron' : 'clothIndigo'), 'cloth');
  }
});
FURN({
  key: 'yuni_court_catenary_bath_bench', name: 'Parabolic-arch walnut and trencadis bath bench',
  culture: 'yuni-court', tier: 'common', type: 'bench', setting: 'indoor',
  rooms: ['bath', 'antechamber'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'ceramic', 'cloth'], w: 1.34, d: 0.46, h: 0.48, variants: 2,
  build: function (F) {
    const wl = F.col('timberWalnut'), tq = F.col('stoneTurquoise');
    for (const sx of [-0.50, 0.50]) F.tube([[sx, 0, -0.18], [sx * 0.86, 0.36, 0], [sx, 0, 0.18]], 0.032, wl, 'wood', { seg: 8 });
    F.box(0, 0.38, 0, 1.34, 0.05, 0.46, 0, wl, 'wood');
    F.box(0, 0.405, 0.232, 1.18, 0.025, 0.012, 0, tq, 'ceramic');
    F.pillow(0, 0.455, 0, 1.14, 0.045, 0.36, 0, F.col(F.variant ? 'clothJade' : 'clothIvory'), 'cloth', { side: 0.4 });
  }
});
