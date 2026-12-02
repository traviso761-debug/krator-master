/* ======================================================================
   Geomancers furniture: the oil, geomechanics, survey, and Compass Hills
   guild of Locus, Yuni, and the anomaly ranges (LORE.md 6.9; biomes/compasshills).
   Strict cultural & material laws:
     - Emblem: brass flame on earth-brown disc with concentric brass rim (38-symbols.js).
     - Script: 27-letter Yuni Gate Capitals (A-Z + &, uppercase stencil only:
       GEOMECH., LABBO, ASSAY, NAPHTHA, CORE, COMPASS — zero Historian marks).
     - Compass Hills pieces (geo_compass_*): STRICTLY 0.00 FERROUS IRON/STEEL!
       Constructed exclusively of cork-oak, tin-bronze, copper, glazed porcelain,
       glass, magnetite sand/lodestone, and green nephrite jade.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('geomancer', { name: 'Geomancers', pack: null, influences: '19th/early-20th geological survey, petroleum refinery & assay instruments, Davy mine-safety lamps, Compass Hills non-ferrous porcelain-bronze-nephrite craft',
  materials: 'walnut, oak, cork-oak, brass, copper, tin-bronze, cast steel (non-Compass only), slate, banco plaster, glazed porcelain, nephrite jade, blown reagent glass, heavy canvas',
  palette: {
    earth: 0x5a3b26, earthDark: 0x3b2618, bancoMud: 0xb48354,
    timberWalnut: 0x543b26, timberOak: 0x866648, corkOak: 0xa68256,
    brass: 0xc99a3a, brassTag: 0xd8ad4c, gilt: 0xdfb84a,
    copper: 0xc26834, tinBronze: 0x9c7c46, bronzePatina: 0x5c8a78,
    ironDark: 0x2c2a28, steel: 0x585c5e, rust: 0x7a3e26, alloyBit: 0xc4c8c6,
    slate: 0x383c40, stoneSand: 0xc6a46c, stoneShale: 0x6c665c, stoneRedbed: 0xa45436,
    oilBlack: 0x1c1917, magnetite: 0x202226,
    porcelain: 0xf4f1e8, celadon: 0xc8d8c8, terracotta: 0xb6623c,
    nephrite: 0x387854, nephriteDeep: 0x245238,
    glassClear: 0xcde4ea, glassAmber: 0xd4882a, glassAcid: 0x6ca878,
    canvasTan: 0xb69c72, canvasEarth: 0x684830, clothGreen: 0x2e5842, linen: 0xe6dec8,
    leather: 0x6e4428, ropeHemp: 0xa89060, wickerTan: 0xb4945a,
    waxHoney: 0xdca238, flame: 0xffb648, whiteHot: 0xfff3cc
  } });
/* END PALETTE */

/* 128 px/m canvas painters (zero 0x hex literals; pure standard Canvas2D) */
function gmf_stencilPlate(g, W, H, line1, line2, bgCol, rimCol, inkCol) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  const p = Math.max(2, Math.min(W, H) * 0.08);
  g.strokeStyle = rimCol;
  g.lineWidth = Math.max(1.5, Math.min(W, H) * 0.055);
  g.strokeRect(p, p, W - p * 2, H - p * 2);
  g.fillStyle = rimCol;
  for (const sx of [p * 1.9, W - p * 1.9]) for (const sy of [p * 1.9, H - p * 1.9]) {
    g.beginPath(); g.arc(sx, sy, Math.max(1.4, Math.min(W, H) * 0.04), 0, Math.PI * 2); g.fill();
  }
  g.fillStyle = inkCol;
  g.textAlign = 'center';
  g.textBaseline = 'middle';
  const px1 = Math.max(8, Math.min(H * (line2 ? 0.34 : 0.46), W / Math.max(3.5, line1.length * 0.68)));
  g.font = 'bold ' + Math.round(px1) + 'px Georgia, serif';
  g.fillText(line1, W * 0.5, H * (line2 ? 0.38 : 0.52));
  if (line2) {
    const px2 = Math.max(6, Math.min(H * 0.24, W / Math.max(4, line2.length * 0.68)));
    g.font = 'bold ' + Math.round(px2) + 'px Georgia, serif';
    g.fillText(line2, W * 0.5, H * 0.72);
  }
}

function gmf_drawEmblem(g, cx, cy, R, brassCol, earthCol, hiCol) {
  if (typeof SYMBOLS !== 'undefined' && SYMBOLS && SYMBOLS.geomancer) {
    SYMBOLS.geomancer(g, cx, cy, R, brassCol, hiCol);
    return;
  }
  g.fillStyle = earthCol; g.beginPath(); g.arc(cx, cy, R * 0.88, 0, Math.PI * 2); g.fill();
  g.strokeStyle = brassCol; g.lineWidth = Math.max(2, R * 0.10); g.beginPath(); g.arc(cx, cy, R * 0.88, 0, Math.PI * 2); g.stroke();
  g.lineWidth = Math.max(1, R * 0.032); g.beginPath(); g.arc(cx, cy, R * 0.74, 0, Math.PI * 2); g.stroke();
  g.fillStyle = brassCol; g.beginPath(); g.moveTo(cx, cy - R * 0.64);
  g.bezierCurveTo(cx + R * 0.24, cy - R * 0.38, cx + R * 0.42, cy - R * 0.08, cx + R * 0.34, cy + R * 0.26);
  g.quadraticCurveTo(cx + R * 0.44, cy + R * 0.04, cx + R * 0.46, cy - R * 0.12);
  g.bezierCurveTo(cx + R * 0.56, cy + R * 0.14, cx + R * 0.38, cy + R * 0.52, cx, cy + R * 0.56);
  g.bezierCurveTo(cx - R * 0.38, cy + R * 0.52, cx - R * 0.56, cy + R * 0.14, cx - R * 0.46, cy - R * 0.12);
  g.quadraticCurveTo(cx - R * 0.44, cy + R * 0.04, cx - R * 0.34, cy + R * 0.26);
  g.bezierCurveTo(cx - R * 0.42, cy - R * 0.08, cx - R * 0.24, cy - R * 0.38, cx, cy - R * 0.64);
  g.closePath(); g.fill();
  g.fillStyle = hiCol; g.beginPath(); g.moveTo(cx, cy - R * 0.28);
  g.quadraticCurveTo(cx + R * 0.20, cy + R * 0.06, cx, cy + R * 0.42);
  g.quadraticCurveTo(cx - R * 0.20, cy + R * 0.06, cx, cy - R * 0.28);
  g.closePath(); g.fill();
}

function gmf_compassDial(g, W, H, bgCol, ringCol, inkCol, label) {
  const cx = W * 0.5, cy = H * 0.5, R = Math.min(W, H) * 0.46;
  g.fillStyle = bgCol; g.fillRect(0, 0, W, H);
  g.strokeStyle = ringCol; g.lineWidth = Math.max(2, R * 0.07);
  g.beginPath(); g.arc(cx, cy, R, 0, Math.PI * 2); g.stroke();
  g.lineWidth = Math.max(1, R * 0.03);
  g.beginPath(); g.arc(cx, cy, R * 0.80, 0, Math.PI * 2); g.stroke();
  g.strokeStyle = inkCol;
  for (let k = 0; k < 24; k++) {
    const a = (k / 24) * Math.PI * 2, r0 = (k % 6 === 0) ? R * 0.62 : (k % 2 === 0 ? R * 0.72 : R * 0.78);
    g.lineWidth = (k % 6 === 0) ? 2 : 1;
    g.beginPath(); g.moveTo(cx + Math.cos(a) * r0, cy + Math.sin(a) * r0); g.lineTo(cx + Math.cos(a) * R * 0.96, cy + Math.sin(a) * R * 0.96); g.stroke();
  }
  if (label) {
    g.fillStyle = inkCol; g.textAlign = 'center'; g.textBaseline = 'middle';
    g.font = 'bold ' + Math.max(7, Math.round(R * 0.22)) + 'px Georgia, serif';
    g.fillText(label, cx, cy - R * 0.34);
  }
}

/* ================================================================ COURT & SURVEY (8) */

/* 1. Court Strata Relief Table */
FURN({
  key: 'geo_court_strata_relief_table', name: 'Geomancer anticline strata relief survey table', culture: 'geomancer', tier: 'court',
  type: 'table', setting: 'indoor',
  rooms: ['hall', 'study', 'war_room', 'committee'], anchor: 'floor',
  clearance: { front: 0.8, left: 0.7, right: 0.7, back: 0.8 },
  materials: ['timber', 'bronze', 'stone', 'ceramic', 'gold'], w: 1.72, d: 1.18, h: 0.96, variants: 1,
  build: function (F) {
    const walnut = F.col('timberWalnut'), oak = F.col('timberOak'), brass = F.col('brass'), gilt = F.col('gilt');
    /* Turned heavy walnut survey legs & H-stretcher frame */
    for (const sx of [-0.74, 0.74]) for (const sz of [-0.48, 0.48]) {
      F.lathe(sx, 0, sz, [[0.045, 0], [0.058, 0.08], [0.038, 0.38], [0.052, 0.68], [0.055, 0.74]], 0, walnut, 'wood', { nu: 14 });
      F.cyl(sx, 0, sz, 0.050, 0.05, 0, brass, 'bronze');
    }
    for (const sx of [-0.74, 0.74]) F.rod(sx, 0.22, -0.48, sx, 0.22, 0.48, 0.025, oak, 'wood');
    F.rod(-0.74, 0.22, 0, 0.74, 0.22, 0, 0.028, oak, 'wood');
    /* Brass-bound walnut map coaming box */
    F.box(0, 0.72, 0, 1.68, 0.10, 1.14, 0, walnut, 'wood');
    for (const sx of [-0.83, 0.83]) for (const sz of [-0.56, 0.56]) {
      F.box(sx, 0.72, sz, 0.05, 0.11, 0.05, 0, brass, 'bronze');
    }
    F.decal(0, 0.735, 0.572, 0.62, 0.075, 0, 'gm_strata_plate', (g, W, H) => {
      gmf_stencilPlate(g, W, H, 'GEOMECH. SURVEY', '', F.css(brass), F.css(walnut), F.css(F.col('oilBlack')));
    }, 'bronze');
    /* Sculpted 3D stepped geological anticline strata relief + dark oil-trap lens + miniature gilt derrick pins */
    F.box(0, 0.80, 0, 1.54, 0.03, 1.00, 0, F.col('oilBlack'), 'stone');
    F.box(-0.04, 0.83, 0.01, 1.38, 0.032, 0.86, 0, F.col('stoneShale'), 'stone');
    F.box(0.02, 0.862, -0.02, 1.16, 0.032, 0.72, 0.04, F.col('stoneRedbed'), 'stone');
    F.box(-0.02, 0.894, 0.0, 0.88, 0.030, 0.52, -0.03, F.col('stoneSand'), 'stone');
    F.ell(0.04, 0.92, 0.0, 0.30, 0.025, 0.19, 0.08, F.col('porcelain'), 'ceramic');
    for (const [dx, dz] of [[-0.24, 0.06], [0.05, -0.02], [0.28, 0.08]]) {
      F.cone(dx, 0.91, dz, 0.024, 0.05, 0, gilt, 'gold');
    }
  }
});

/* 2. Court Brass Gnomon Plinth */
FURN({
  key: 'geo_court_brass_gnomon_plinth', name: 'Stepped basalt & turned-brass meridian gnomon plinth', culture: 'geomancer', tier: 'court',
  type: 'monument', setting: 'both',
  rooms: ['hall', 'study', 'antechamber', 'courtyard'], anchor: 'floor',
  clearance: { front: 0.55, left: 0.45, right: 0.45, back: 0.45 },
  materials: ['stone', 'plaster', 'bronze', 'ceramic', 'gold'], w: 0.84, d: 0.84, h: 1.54, variants: 1,
  build: function (F) {
    const brass = F.col('brass'), gilt = F.col('gilt'), shale = F.col('stoneShale'), banco = F.col('bancoMud');
    /* Stepped octagonal stone & banco survey monument */
    F.frustum(0, 0, 0, 0.41, 0.37, 0.14, 0, shale, 'stone', 8);
    F.frustum(0, 0.14, 0, 0.31, 0.25, 0.66, 0, banco, 'plaster', 8);
    F.frustum(0, 0.80, 0, 0.30, 0.33, 0.10, 0, shale, 'stone', 8);
    /* Front guild emblem plaque */
    F.decal(0, 0.34, 0.295, 0.28, 0.28, 0, 'gm_gnomon_emblem', (g, W, H) => {
      g.fillStyle = F.css(banco); g.fillRect(0, 0, W, H);
      gmf_drawEmblem(g, W * 0.5, H * 0.5, W * 0.44, F.css(brass), F.css(F.col('earth')), F.css(gilt));
    }, 'bronze');
    /* Horizontal porcelain & brass azimuth dial on plinth cap */
    F.cyl(0, 0.90, 0, 0.26, 0.03, 0, F.col('porcelain'), 'ceramic');
    F.decal(0, 0.905, 0.265, 0.24, 0.06, 0, 'gm_gnomon_tag', (g, W, H) => {
      gmf_stencilPlate(g, W, H, 'MERIDIAN', '', F.css(brass), F.css(shale), F.css(F.col('oilBlack')));
    }, 'bronze');
    /* Turned brass cradle + vertical meridian ring + polar gnomon rod + sun-sight bead (reaches y = 1.53) */
    F.lathe(0, 0.93, 0, [[0.11, 0], [0.05, 0.08], [0.08, 0.12]], 0, brass, 'bronze', { nu: 16 });
    const ring = [];
    for (let i = 0; i <= 24; i++) {
      const a = (i / 24) * F.TAU;
      ring.push([0, 1.27 + Math.sin(a) * 0.24, Math.cos(a) * 0.24]);
    }
    F.tube(ring, 0.018, brass, 'bronze', { seg: 10 });
    const eqRing = [];
    for (let i = 0; i <= 20; i++) {
      const a = (i / 20) * F.TAU;
      eqRing.push([Math.cos(a) * 0.22, 1.27 + Math.sin(a) * 0.08, Math.sin(a) * 0.20]);
    }
    F.tube(eqRing, 0.012, F.col('copper'), 'bronze', { seg: 8 });
    F.rod(0, 1.05, -0.21, 0, 1.49, 0.21, 0.010, gilt, 'gold');
    F.ball(0, 1.27, 0, 0.036, gilt, 'gold');
  }
});

/* 3. Common Drill Core Rack */
FURN({
  key: 'geo_common_drill_core_rack', name: 'Tiered oak sedimentary drill-core sample rack', culture: 'geomancer', tier: 'common',
  type: 'shelf', role: 'store', setting: 'indoor',
  rooms: ['study', 'workshop', 'store', 'library'], anchor: 'wall',
  clearance: { front: 0.7, left: 0.1, right: 0.1, back: 0 },
  materials: ['timber', 'stone', 'bronze', 'cloth'], w: 1.38, d: 0.48, h: 1.72, variants: 1,
  build: function (F) {
    const oak = F.col('timberOak'), walnut = F.col('timberWalnut'), brass = F.col('brass');
    const rockCols = [F.col('stoneSand'), F.col('stoneShale'), F.col('stoneRedbed'), F.col('oilBlack')];
    /* Heavy mortised stiles & back brace flush at z = -0.24 */
    for (const sx of [-0.63, 0.63]) {
      F.box(sx, 0, -0.21, 0.065, 1.70, 0.06, 0, walnut, 'wood');
      F.box(sx, 0, 0.16, 0.055, 1.54, 0.055, 0, walnut, 'wood');
    }
    F.box(0, 0.12, -0.22, 1.28, 1.54, 0.035, 0, walnut, 'wood');
    /* Four slanted core-box shelves filled with cylindrical rock drill-cores */
    for (let t = 0; t < 4; t++) {
      const sy = 0.24 + t * 0.34;
      F.beam(-0.62, sy + 0.05, -0.18, 0.62, sy + 0.05, -0.18, 0.04, 0.05, oak, 'wood');
      F.box(0, sy, 0.0, 1.20, 0.05, 0.38, 0, oak, 'wood');
      for (let c = 0; c < 4; c++) {
        const cx = -0.44 + c * 0.29;
        F.rod(cx, sy + 0.075, -0.15, cx, sy + 0.055, 0.16, 0.032, rockCols[(t + c) % 4], 'stone');
        F.rod(cx + 0.07, sy + 0.075, -0.15, cx + 0.07, sy + 0.055, 0.16, 0.032, rockCols[(t + c + 1) % 4], 'stone');
      }
      /* Brass depth-interval tag on shelf lip */
      F.box(-0.42 + t * 0.28, sy + 0.01, 0.195, 0.16, 0.035, 0.02, 0, brass, 'bronze');
    }
    /* Header board + CORE & STRATA Gate-stencil + rolled geological log sheet */
    F.box(0, 1.56, -0.02, 1.36, 0.14, 0.42, 0, walnut, 'wood');
    F.decal(0, 1.58, 0.192, 0.84, 0.10, 0, 'gm_core_header', (g, W, H) => {
      gmf_stencilPlate(g, W, H, 'CORE & STRATA', '', F.css(F.col('linen')), F.css(brass), F.css(F.col('oilBlack')));
    }, 'cloth');
  }
});

/* 4. Court Starfish Bit Vault Case */
FURN({
  key: 'geo_court_starfish_bit_vault_case', name: 'Glazed vault case with Ancient Starfish rotary drill-bit', culture: 'geomancer', tier: 'court',
  type: 'shrine', setting: 'indoor',
  rooms: ['hall', 'study', 'antechamber'], anchor: 'wall',
  clearance: { front: 0.75, left: 0.15, right: 0.15, back: 0 },
  materials: ['timber', 'bronze', 'glass', 'metal', 'cloth', 'gold'], w: 0.96, d: 0.56, h: 1.58, variants: 1,
  build: function (F) {
    const walnut = F.col('timberWalnut'), brass = F.col('brass'), gilt = F.col('gilt'), alloy = F.col('alloyBit');
    /* Armored walnut & brass pedestal cabinet flush at z = -0.28 */
    F.box(0, 0, -0.01, 0.92, 0.68, 0.54, 0, walnut, 'wood');
    F.box(0, 0.68, 0, 0.96, 0.05, 0.56, 0, brass, 'bronze');
    F.decal(0, 0.26, 0.262, 0.58, 0.24, 0, 'gm_bit_vault_plate', (g, W, H) => {
      gmf_stencilPlate(g, W, H, 'STARFISH BIT', 'LABBO RELIC', F.css(brass), F.css(walnut), F.css(F.col('oilBlack')));
    }, 'bronze');
    /* Glazed brass-stanchion display hood (y = 0.73..1.50) + domed crown */
    for (const sx of [-0.42, 0.42]) for (const sz of [-0.23, 0.23]) {
      F.cyl(sx, 0.73, sz, 0.020, 0.74, 0, brass, 'bronze');
    }
    F.box(0, 0.73, -0.24, 0.84, 0.74, 0.03, 0, walnut, 'wood');
    F.box(0, 0.73, 0.23, 0.80, 0.72, 0.02, 0, F.col('glassClear'), 'glass');
    for (const sx of [-0.42, 0.42]) F.box(sx, 0.73, 0, 0.02, 0.72, 0.44, 0, F.col('glassClear'), 'glass');
    F.box(0, 1.47, 0, 0.92, 0.07, 0.52, 0, walnut, 'wood');
    F.dome(0, 1.54, 0, 0.14, 0.04, 0, brass, 'bronze');
    /* Green baize cushion & brass cradle holding the 5-armed Ancient Starfish cutter bit */
    F.pillow(0, 0.77, 0.01, 0.62, 0.07, 0.38, 0, F.col('clothGreen'), 'cloth', { side: 0.4, puff: 0.4 });
    F.lathe(0, 0.80, 0.01, [[0.11, 0], [0.08, 0.10], [0.14, 0.20], [0.17, 0.32], [0.10, 0.46], [0.12, 0.54]], 0, alloy, 'metal', { nu: 20 });
    for (let k = 0; k < 5; k++) {
      const a = (k / 5) * F.TAU, cx = Math.cos(a), cz = Math.sin(a);
      F.tube([[cx * 0.10, 1.12, 0.01 + cz * 0.10], [cx * 0.24, 1.00, 0.01 + cz * 0.20], [cx * 0.19, 0.88, 0.01 + cz * 0.16]],
        (t) => 0.052 - 0.018 * t, alloy, 'metal', { seg: 10 });
      F.ball(cx * 0.22, 0.94, 0.01 + cz * 0.18, 0.026, gilt, 'gold');
    }
  }
});

/* 5. Court Seismograph Drum Desk */
FURN({
  key: 'geo_court_seismograph_drum_desk', name: 'Smoked-paper drum seismograph & geomechanics desk', culture: 'geomancer', tier: 'court',
  type: 'desk', job: 'scribing', setting: 'indoor',
  rooms: ['study', 'signals', 'workshop', 'library'], anchor: 'floor',
  clearance: { front: 0.8, left: 0.25, right: 0.25, back: 0.25 },
  materials: ['timber', 'bronze', 'glass', 'cloth', 'stone'], w: 1.44, d: 0.78, h: 1.16, variants: 1,
  build: function (F) {
    const walnut = F.col('timberWalnut'), oak = F.col('timberOak'), brass = F.col('brass');
    /* Turned walnut legs, side drawer pedestal & slate-inlaid writing surface */
    for (const sx of [-0.66, 0.66]) for (const sz of [-0.33, 0.33]) {
      F.lathe(sx, 0, sz, [[0.036, 0], [0.045, 0.08], [0.030, 0.64], [0.042, 0.72]], 0, walnut, 'wood', { nu: 12 });
    }
    F.box(0, 0.68, 0, 1.40, 0.08, 0.74, 0, walnut, 'wood');
    F.box(0.44, 0.30, 0, 0.42, 0.38, 0.66, 0, oak, 'wood');
    for (const dy of [0.36, 0.52]) F.cyl(0.44, dy, 0.34, 0.018, 0.03, 0, brass, 'bronze');
    F.box(0.36, 0.76, 0.04, 0.56, 0.022, 0.54, 0, F.col('slate'), 'stone');
    /* Left bay: horizontal smoked-paper rotating seismograph drum + pendulum mass + stylus linkage + glass case */
    F.box(-0.28, 0.76, -0.02, 0.74, 0.035, 0.56, 0, brass, 'bronze');
    /* Horizontal drum via F.tube + seismic waveform decal on front */
    F.tube([[-0.50, 0.92, -0.02], [-0.14, 0.92, -0.02]], 0.105, F.col('oilBlack'), 'cloth', { seg: 20 });
    F.rod(-0.56, 0.92, -0.02, -0.08, 0.92, -0.02, 0.014, brass, 'bronze');
    F.decal(-0.32, 0.85, 0.088, 0.32, 0.14, 0, 'gm_seismo_trace', (g, W, H) => {
      g.fillStyle = F.css(F.col('oilBlack')); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(F.col('porcelain')); g.lineWidth = 1.6;
      for (let r = 0; r < 3; r++) {
        const y0 = H * (0.24 + r * 0.26);
        g.beginPath();
        for (let x = 0; x <= W; x += 2) {
          const t = x / W, env = (t > 0.32 && t < 0.78) ? Math.sin((t - 0.32) / 0.46 * Math.PI) : 0.06;
          const y = y0 + Math.sin(x * 0.55 + r * 2) * H * 0.13 * env;
          if (x) g.lineTo(x, y); else g.moveTo(x, y);
        }
        g.stroke();
      }
    }, 'cloth');
    /* Brass inertial pendulum pillar & stylus arm */
    F.lathe(0.0, 0.795, -0.12, [[0.055, 0], [0.03, 0.18], [0.065, 0.26], [0.025, 0.32]], 0, brass, 'bronze', { nu: 14 });
    F.tube([[0.0, 1.02, -0.12], [-0.10, 1.02, -0.02], [-0.24, 0.98, 0.06]], 0.007, brass, 'bronze', { seg: 6 });
    /* Clear protective glass vitrine hood reaching y = 1.15 */
    F.box(-0.28, 0.795, -0.02, 0.72, 0.35, 0.52, 0, F.col('glassClear'), 'glass');
    /* Open survey logbook on right writing pad */
    F.box(0.38, 0.782, 0.06, 0.34, 0.028, 0.26, -0.08, F.col('linen'), 'cloth');
  }
});

/* 6. Common Charter Map Scroll Chest */
FURN({
  key: 'geo_common_charter_map_scroll_chest', name: 'Brass-bound concession charter & map-scroll chest', culture: 'geomancer', tier: 'common',
  type: 'storage', role: 'chest', setting: 'indoor',
  rooms: ['bedroom', 'study', 'cottage', 'store', 'hall'], anchor: 'wall',
  clearance: { front: 0.75, left: 0.1, right: 0.1, back: 0 },
  materials: ['timber', 'bronze', 'cloth', 'hide'], w: 1.28, d: 0.58, h: 0.94, variants: 1,
  build: function (F) {
    const oak = F.col('timberOak'), walnut = F.col('timberWalnut'), brass = F.col('brass'), hide = F.col('leather');
    /* Flush back chest at z = -0.29 with brass corner brackets */
    F.box(0, 0, -0.01, 1.24, 0.56, 0.56, 0, oak, 'wood');
    for (const sx of [-0.61, 0.61]) {
      F.box(sx, 0, 0.26, 0.045, 0.56, 0.045, 0, brass, 'bronze');
      F.tube([[sx, 0.32, 0.28], [sx + (sx < 0 ? 0.06 : -0.06), 0.26, 0.30], [sx, 0.32, 0.28]], 0.010, brass, 'bronze', { seg: 6 });
    }
    F.decal(0, 0.18, 0.272, 0.68, 0.20, 0, 'gm_charter_chest', (g, W, H) => {
      gmf_stencilPlate(g, W, H, 'SURVEY & OIL', 'CONCESSION MAPS', F.css(F.col('canvasTan')), F.css(brass), F.css(F.col('oilBlack')));
    }, 'cloth');
    /* Upper slanted pigeonhole map-scroll gallery (y = 0.56..0.93) */
    F.box(0, 0.56, -0.11, 1.24, 0.34, 0.36, 0, walnut, 'wood');
    for (let i = 0; i < 5; i++) {
      const mx = -0.44 + i * 0.22;
      F.rod(mx, 0.64, -0.22, mx, 0.88, 0.14, 0.036, i % 2 ? F.col('linen') : F.col('canvasTan'), 'cloth');
      F.cyl(mx, 0.85, 0.12, 0.040, 0.04, 0, i === 2 ? brass : hide, i === 2 ? 'bronze' : 'hide');
    }
  }
});

/* 7. Common Damped Hyperbaric Lamp */
FURN({
  key: 'geo_common_damped_hyperbaric_lamp', name: 'Tripod flame-damped brass hyperbaric safety lamp', culture: 'geomancer', tier: 'common',
  type: 'lamp', setting: 'both',
  rooms: ['hall', 'study', 'workshop', 'bedroom', 'cottage', 'living'], anchor: 'floor',
  clearance: { front: 0.3, left: 0.3, right: 0.3, back: 0.3 },
  materials: ['bronze', 'timber', 'glass', 'emissive'], w: 0.54, d: 0.54, h: 1.48, variants: 1,
  build: function (F) {
    const brass = F.col('brass'), copper = F.col('copper'), walnut = F.col('timberWalnut');
    /* Three splayed walnut-and-brass survey tripod legs meeting at y = 0.72 */
    for (let k = 0; k < 3; k++) {
      const a = (k / 3) * F.TAU + 0.5, rx = Math.cos(a) * 0.24, rz = Math.sin(a) * 0.24;
      F.rod(rx, 0, rz, 0, 0.72, 0, 0.022, walnut, 'wood');
      F.cyl(rx, 0, rz, 0.028, 0.05, 0, brass, 'bronze');
    }
    /* Turned brass riser stem + hyperbaric Davy oil-fount, thick glass chamber, copper flame-gauze bonnet & bail */
    F.lathe(0, 0.68, 0, [[0.065, 0], [0.032, 0.16], [0.095, 0.24], [0.115, 0.34], [0.095, 0.38]], 0, brass, 'bronze', { nu: 18 });
    /* Thick hyperbaric sight-glass cylinder (y = 1.06..1.24) + inner glowing mantle */
    F.lathe(0, 1.06, 0, [[0.088, 0], [0.092, 0.09], [0.088, 0.18]], 0, F.col('glassClear'), 'glass', { nu: 16 });
    F.lathe(0, 1.08, 0, [[0.025, 0], [0.042, 0.06], [0.028, 0.13]], 0, F.col('whiteHot'), 'glow', { nu: 12 });
    /* Perforated copper flame-arrestor gauze tower & brass guard struts + top suspension ring (reaches y = 1.47) */
    F.lathe(0, 1.24, 0, [[0.098, 0], [0.078, 0.14], [0.105, 0.17], [0.035, 0.21]], 0, copper, 'bronze', { nu: 18 });
    for (let k = 0; k < 4; k++) {
      const a = k * Math.PI * 0.5;
      F.rod(Math.cos(a) * 0.102, 1.04, Math.sin(a) * 0.102, Math.cos(a) * 0.095, 1.40, Math.sin(a) * 0.095, 0.007, brass, 'bronze');
    }
    F.tube([[-0.05, 1.43, 0], [0, 1.475, 0], [0.05, 1.43, 0]], 0.008, brass, 'bronze', { seg: 8 });
    F.lamp(0, 1.15, 0, 1.05, 8);
  }
});

/* 8. Court Flame-Disc Banner */
FURN({
  key: 'geo_court_flame_disc_banner', name: 'Geomancer brass-flame & earth-disc chapter banner', culture: 'geomancer', tier: 'court',
  type: 'banner', role: 'banner', setting: 'indoor',
  rooms: ['hall', 'audience', 'study', 'antechamber'], anchor: 'wall', hung: 'top',
  clearance: { front: 0, left: 0, right: 0, back: 0 },
  materials: ['bronze', 'cloth', 'rope', 'gold'], w: 1.06, d: 0.10, h: 1.32, variants: 2,
  build: function (F) {
    const brass = F.col('brass'), gilt = F.col('gilt'), earth = F.col('canvasEarth');
    /* Brass wall brackets flush at z = -0.05 & crossbar with rotary drill-cone finials (h = 1.32 -> hem >= 1.13 m) */
    for (const sx of [-0.40, 0.40]) F.box(sx, 1.23, -0.025, 0.05, 0.06, 0.05, 0, brass, 'bronze');
    F.rod(-0.50, 1.26, -0.005, 0.50, 1.26, -0.005, 0.020, brass, 'bronze');
    for (const sx of [-0.51, 0.51]) F.cone(sx, 1.24, -0.005, 0.028, 0.07, 0, gilt, 'gold');
    /* Heavy earth-dyed canvas cloth + proud Geomancer emblem & GEOMECH. stencil decal */
    F.box(0, 0.14, -0.015, 0.88, 1.10, 0.022, 0, earth, 'cloth');
    F.decal(0, 0.16, -0.002, 0.82, 1.04, 0, 'gm_flame_banner_' + F.variant, (g, W, H) => {
      g.fillStyle = F.css(earth); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(brass); g.lineWidth = Math.max(3, W * 0.03);
      g.strokeRect(W * 0.05, H * 0.04, W * 0.90, H * 0.92);
      gmf_drawEmblem(g, W * 0.5, H * 0.46, W * 0.34, F.css(brass), F.css(F.col('earthDark')), F.css(gilt));
      g.fillStyle = F.css(brass); g.textAlign = 'center'; g.textBaseline = 'middle';
      g.font = 'bold ' + Math.round(W * 0.11) + 'px Georgia, serif';
      g.fillText(F.variant ? 'LABBO & LOCUS' : 'GEOMECH.', W * 0.5, H * 0.84);
    }, 'cloth');
    /* Weighted brass-and-hemp fringe tassels along hem (y = 0..0.14) */
    for (let k = -4; k <= 4; k++) {
      const tx = k * 0.095;
      F.rod(tx, 0.02, -0.012, tx, 0.14, -0.012, 0.008, F.col('ropeHemp'), 'rope');
      F.ball(tx, 0.03, -0.012, 0.016, gilt, 'gold');
    }
  }
});

/* ================================================================ WORKS & ASSAY (6) */

/* 9. Works Fractional Test Still */
FURN({
  key: 'geo_works_fractional_test_still', name: 'Copper bubble-cap fractional petroleum test still', culture: 'geomancer', tier: 'common',
  type: 'workstation', job: 'oil', setting: 'indoor',
  rooms: ['workshop', 'smithy', 'kitchen'], anchor: 'floor',
  clearance: { front: 0.8, left: 0.25, right: 0.25, back: 0.25 },
  materials: ['timber', 'bronze', 'metal', 'glass', 'ceramic', 'emissive'], w: 1.34, d: 0.72, h: 1.58, variants: 1,
  build: function (F) {
    const oak = F.col('timberOak'), iron = F.col('ironDark'), copper = F.col('copper'), brass = F.col('brass');
    /* Heavy timber & angle-iron bench frame (y = 0..0.66) */
    for (const sx of [-0.60, 0.60]) for (const sz of [-0.30, 0.30]) {
      F.box(sx, 0, sz, 0.06, 0.64, 0.06, 0, oak, 'wood');
    }
    F.box(0, 0.62, 0, 1.30, 0.05, 0.68, 0, oak, 'wood');
    F.box(0, 0.16, 0, 1.22, 0.035, 0.58, 0, oak, 'wood');
    /* Left: iron firebox ring + glowing burner + riveted copper boiler & multi-tray bubble-cap column (reaches y = 1.55) */
    F.lathe(-0.36, 0.67, 0, [[0.18, 0], [0.18, 0.12], [0.22, 0.22], [0.21, 0.38], [0.11, 0.46]], 0, copper, 'bronze', { nu: 20 });
    F.box(-0.36, 0.69, 0.17, 0.10, 0.06, 0.03, 0, F.col('flame'), 'glow');
    /* Segmented fractional bubble-cap column */
    F.lathe(-0.36, 1.13, 0, [
      [0.09, 0], [0.105, 0.03], [0.082, 0.10], [0.105, 0.13], [0.082, 0.20],
      [0.105, 0.23], [0.082, 0.30], [0.105, 0.33], [0.065, 0.41]
    ], 0, brass, 'bronze', { nu: 18 });
    /* Overhead copper swan-neck vapor pipe descending into condenser tub on right */
    const lyne = [[-0.36, 1.53, 0], [-0.26, 1.57, 0], [0.06, 1.44, 0], [0.22, 1.22, 0]];
    F.tube(lyne, 0.024, copper, 'bronze', { seg: 10 });
    /* Iron-hooped condenser cooling tub + helical copper worm coil + 3 distillate receiver flasks */
    F.lathe(0.24, 0.67, -0.04, [[0.20, 0], [0.22, 0.48], [0.19, 0.48]], 0, iron, 'metal', { nu: 20 });
    const coil = [];
    for (let i = 0; i <= 16; i++) {
      const a = (i / 16) * F.TAU * 2, t = i / 16;
      coil.push([0.24 + Math.cos(a) * 0.12, 1.18 - t * 0.36, -0.04 + Math.sin(a) * 0.12]);
    }
    F.tube(coil, 0.012, copper, 'bronze', { seg: 8 });
    for (let f = 0; f < 3; f++) {
      const fx = 0.06 + f * 0.20;
      F.lathe(fx, 0.67, 0.22, [[0.045, 0], [0.065, 0.07], [0.025, 0.15], [0.030, 0.18]], 0, f === 0 ? F.col('glassClear') : F.col('glassAmber'), 'glass', { nu: 14 });
      F.cyl(fx, 0.85, 0.22, 0.018, 0.025, 0, F.col('porcelain'), 'ceramic');
    }
    F.lamp(-0.36, 0.72, 0.22, 0.65, 5);
  }
});

/* 10. Works Acid Carboy Cradle */
FURN({
  key: 'geo_works_acid_carboy_cradle', name: 'Twin trunnion cradle with wicker-armoured acid carboys', culture: 'geomancer', tier: 'common',
  type: 'vessel', role: 'store', job: 'alchemy', setting: 'both',
  rooms: ['workshop', 'store', 'kitchen'], anchor: 'floor',
  clearance: { front: 0.65, left: 0.2, right: 0.2, back: 0.2 },
  materials: ['timber', 'wicker', 'glass', 'ceramic', 'bronze'], w: 1.12, d: 0.62, h: 0.92, variants: 1,
  build: function (F) {
    const oak = F.col('timberOak'), walnut = F.col('timberWalnut'), wicker = F.col('wickerTan'), brass = F.col('brass');
    /* Mortised timber base runners & A-frame trunnion standards */
    for (const sz of [-0.25, 0.25]) F.box(0, 0, sz, 1.08, 0.06, 0.07, 0, walnut, 'wood');
    for (const sx of [-0.51, 0, 0.51]) {
      F.box(sx, 0, 0, 0.06, 0.06, 0.56, 0, walnut, 'wood');
      F.beam(sx, 0.06, -0.22, sx, 0.62, 0, 0.05, 0.05, oak, 'wood');
      F.beam(sx, 0.06, 0.22, sx, 0.62, 0, 0.05, 0.05, oak, 'wood');
    }
    /* Two bulbous blown-glass acid carboys in woven wicker hampers with porcelain stoppers */
    for (let i = 0; i < 2; i++) {
      const cx = i === 0 ? -0.255 : 0.255;
      F.rod(cx - 0.23, 0.54, 0, cx + 0.23, 0.54, 0, 0.018, brass, 'bronze');
      F.lathe(cx, 0.16, 0, [[0.14, 0], [0.21, 0.16], [0.20, 0.40], [0.15, 0.48]], 0, wicker, 'wicker', { nu: 20 });
      F.lathe(cx, 0.63, 0, [[0.14, 0], [0.065, 0.12], [0.048, 0.21], [0.060, 0.23]], 0, i === 0 ? F.col('glassAcid') : F.col('glassAmber'), 'glass', { nu: 16 });
      F.lathe(cx, 0.85, 0, [[0.038, 0], [0.045, 0.04], [0.025, 0.06]], 0, F.col('porcelain'), 'ceramic', { nu: 12 });
      F.decal(cx, 0.40, 0.212, 0.18, 0.08, 0, 'gm_acid_tag_' + i, (g, W, H) => {
        gmf_stencilPlate(g, W, H, i === 0 ? 'ACID' : 'REAG.', '', F.css(brass), F.css(walnut), F.css(F.col('oilBlack')));
      }, 'bronze');
    }
  }
});

/* 11. Works Viscometer Assay Bench */
FURN({
  key: 'geo_works_viscometer_assay_bench', name: 'Slate-topped Redwood viscometer & petroleum assay bench', culture: 'geomancer', tier: 'common',
  type: 'workstation', role: 'workbench', job: 'oil', setting: 'indoor',
  rooms: ['workshop', 'study', 'smithy'], anchor: 'wall',
  clearance: { front: 0.8, left: 0.15, right: 0.15, back: 0 },
  materials: ['timber', 'stone', 'bronze', 'glass', 'ceramic'], w: 1.62, d: 0.72, h: 1.46, variants: 1,
  build: function (F) {
    const oak = F.col('timberOak'), walnut = F.col('timberWalnut'), slate = F.col('slate'), brass = F.col('brass');
    /* Heavy oak legs, under-shelf, slate worktop & reagent backsplash flush at z = -0.36 */
    for (const sx of [-0.74, 0.74]) for (const sz of [-0.30, 0.30]) {
      F.box(sx, 0, sz, 0.07, 0.84, 0.07, 0, walnut, 'wood');
    }
    F.box(0, 0.22, -0.02, 1.46, 0.04, 0.58, 0, oak, 'wood');
    F.box(0, 0.78, 0, 1.56, 0.07, 0.68, 0, oak, 'wood');
    F.box(0, 0.85, 0, 1.60, 0.045, 0.70, 0, slate, 'stone');
    F.box(0, 0.895, -0.33, 1.58, 0.55, 0.055, 0, walnut, 'wood');
    F.box(0, 1.22, -0.22, 1.54, 0.035, 0.22, 0, oak, 'wood');
    F.decal(0, 1.30, -0.30, 0.76, 0.11, 0, 'gm_assay_header', (g, W, H) => {
      gmf_stencilPlate(g, W, H, 'ASSAY & LABBO', '', F.css(brass), F.css(walnut), F.css(F.col('oilBlack')));
    }, 'bronze');
    /* Left: turned brass Redwood viscometer bath on tripod + receiving flask */
    for (let k = 0; k < 3; k++) {
      const a = (k / 3) * F.TAU;
      F.rod(-0.44 + Math.cos(a) * 0.10, 0.895, 0.06 + Math.sin(a) * 0.10, -0.44 + Math.cos(a) * 0.07, 1.06, 0.06 + Math.sin(a) * 0.07, 0.008, brass, 'bronze');
    }
    F.lathe(-0.44, 1.06, 0.06, [[0.095, 0], [0.098, 0.18], [0.11, 0.20], [0.04, 0.24]], 0, brass, 'bronze', { nu: 16 });
    F.lathe(-0.44, 0.895, 0.06, [[0.04, 0], [0.05, 0.06], [0.022, 0.12]], 0, F.col('glassAmber'), 'glass', { nu: 12 });
    /* Center: brass titration burette stand + glass burette tubes */
    F.box(0.04, 0.895, 0.02, 0.20, 0.025, 0.16, 0, slate, 'stone');
    F.rod(0.04, 0.92, -0.02, 0.04, 1.44, -0.02, 0.010, brass, 'bronze');
    F.rod(-0.08, 1.24, 0.04, 0.16, 1.24, 0.04, 0.008, brass, 'bronze');
    for (const bx of [-0.05, 0.13]) {
      F.rod(bx, 1.02, 0.04, bx, 1.40, 0.04, 0.013, F.col('glassClear'), 'glass');
    }
    /* Upper shelf porcelain crucibles & amber crude-oil sample bottles */
    for (let i = 0; i < 5; i++) {
      const sx = -0.56 + i * 0.28;
      if (i % 2 === 0) F.lathe(sx, 1.255, -0.20, [[0.038, 0], [0.048, 0.09], [0.024, 0.15]], 0, F.col('glassAmber'), 'glass', { nu: 12 });
      else F.lathe(sx, 1.255, -0.20, [[0.035, 0], [0.052, 0.08], [0.048, 0.11]], 0, F.col('porcelain'), 'ceramic', { nu: 12 });
    }
  }
});

/* 12. Works Blowout Valve Stand */
FURN({
  key: 'geo_works_blowout_valve_stand', name: 'Flanged steel & brass blowout-preventer valve stand', culture: 'geomancer', tier: 'common',
  type: 'workstation', job: 'oil', setting: 'both',
  rooms: ['workshop', 'store', 'smithy'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.45, right: 0.45, back: 0.45 },
  materials: ['timber', 'metal', 'rustSteel', 'bronze', 'ceramic'], w: 0.94, d: 0.78, h: 1.52, variants: 1,
  build: function (F) {
    const walnut = F.col('timberWalnut'), steel = F.col('steel'), iron = F.col('ironDark'), rust = F.col('rust'), brass = F.col('brass');
    /* Bolted hardwood rig-test skid */
    for (const sz of [-0.28, 0.28]) F.box(0, 0, sz, 0.88, 0.09, 0.12, 0, walnut, 'wood');
    F.box(0, 0.09, 0, 0.66, 0.05, 0.66, 0, walnut, 'wood');
    /* Vertical flanged blowout-preventer spool stack (single sculpted F.lathe, zero coaxial overlap!) */
    F.lathe(0, 0.14, 0, [
      [0.24, 0], [0.24, 0.05], [0.13, 0.06], [0.13, 0.34], [0.22, 0.35], [0.22, 0.42],
      [0.14, 0.43], [0.14, 0.78], [0.21, 0.79], [0.21, 0.85], [0.11, 0.86], [0.11, 1.12], [0.17, 1.13], [0.17, 1.18]
    ], 0, steel, 'metal', { nu: 20 });
    /* Opposing horizontal ram bonnets & spoked gate-valve handwheels spanning x = -0.45..+0.45 */
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.13, 0.74, 0], [sx * 0.34, 0.74, 0]], 0.085, iron, 'metal', { seg: 14 });
      F.rod(sx * 0.34, 0.74, 0, sx * 0.44, 0.74, 0, 0.022, brass, 'bronze');
      const wheel = [];
      for (let i = 0; i <= 16; i++) {
        const a = (i / 16) * F.TAU;
        wheel.push([sx * 0.44, 0.74 + Math.cos(a) * 0.19, Math.sin(a) * 0.19]);
      }
      F.tube(wheel, 0.016, sx < 0 ? rust : brass, sx < 0 ? 'rust' : 'bronze', { seg: 8 });
      for (let k = 0; k < 4; k++) {
        const a = (k / 4) * Math.PI;
        F.rod(sx * 0.44, 0.74 - Math.cos(a) * 0.18, -Math.sin(a) * 0.18, sx * 0.44, 0.74 + Math.cos(a) * 0.18, Math.sin(a) * 0.18, 0.010, brass, 'bronze');
      }
    }
    /* Copper bleed loop + top Bourdon pressure dial gauge reaching y = 1.51 */
    F.tube([[0.11, 1.12, 0.06], [0.24, 1.18, 0.14], [0.24, 0.38, 0.18], [0.14, 0.34, 0.12]], 0.016, F.col('copper'), 'bronze', { seg: 8 });
    F.rod(0, 1.32, 0, 0, 1.38, 0, 0.022, brass, 'bronze');
    F.cyl(0, 1.38, 0, 0.075, 0.13, 0, brass, 'bronze');
    F.decal(0, 1.39, 0.078, 0.12, 0.12, 0, 'gm_bop_gauge', (g, W, H) => {
      gmf_compassDial(g, W, H, F.css(F.col('porcelain')), F.css(brass), F.css(F.col('oilBlack')), 'BAR');
    }, 'ceramic');
  }
});

/* 13. Works Naphtha Drum Cradle */
FURN({
  key: 'geo_works_naphtha_drum_cradle', name: 'Twin horizontal steel naphtha drums on dispensing cradle', culture: 'geomancer', tier: 'common',
  type: 'storage', role: 'barrel', job: 'oil', setting: 'both',
  rooms: ['store', 'workshop', 'kitchen', 'shop'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.2, right: 0.2, back: 0.2 },
  materials: ['timber', 'metal', 'bronze', 'ceramic'], w: 1.36, d: 0.76, h: 0.98, variants: 2,
  build: function (F) {
    const oak = F.col('timberOak'), walnut = F.col('timberWalnut'), steel = F.variant ? F.col('ironDark') : F.col('steel'), brass = F.col('brass');
    /* Mortised timber saddle-chock rack */
    for (const sx of [-0.62, 0, 0.62]) {
      F.box(sx, 0, 0, 0.07, 0.38, 0.68, 0, walnut, 'wood');
    }
    for (const sz of [-0.26, 0.26]) F.box(0, 0.14, sz, 1.30, 0.06, 0.06, 0, oak, 'wood');
    /* Two horizontal ribbed naphtha drums (axis along z) + rolling hoops + brass spigots + NAPHTHA stencil heads */
    for (const dx of [-0.31, 0.31]) {
      F.tube([[dx, 0.64, -0.34], [dx, 0.64, 0.34]], 0.265, steel, 'metal', { seg: 22 });
      for (const rz of [-0.33, -0.11, 0.11, 0.33]) {
        const hoop = [];
        for (let i = 0; i <= 20; i++) {
          const a = (i / 20) * F.TAU;
          hoop.push([dx + Math.cos(a) * 0.278, 0.64 + Math.sin(a) * 0.278, rz]);
        }
        F.tube(hoop, 0.013, brass, 'bronze', { seg: 8 });
      }
      /* Drum end-caps + proud NAPHTHA stencil decal + brass dispensing cock + top vent bung (reaches y = 0.96) */
      F.box(dx, 0.45, 0.33, 0.36, 0.38, 0.025, 0, steel, 'metal');
      F.box(dx, 0.45, -0.33, 0.36, 0.38, 0.025, 0, steel, 'metal');
      F.decal(dx, 0.53, 0.345, 0.32, 0.22, 0, 'gm_naphtha_end_' + F.variant, (g, W, H) => {
        gmf_stencilPlate(g, W, H, 'NAPHTHA', 'LOCUS NO. 1', F.css(brass), F.css(steel), F.css(F.col('oilBlack')));
      }, 'bronze');
      F.tube([[dx, 0.48, 0.34], [dx, 0.48, 0.40], [dx, 0.41, 0.40]], 0.016, brass, 'bronze', { seg: 8 });
      F.cyl(dx, 0.905, -0.05, 0.028, 0.055, 0, brass, 'bronze');
    }
    /* Glazed ceramic drip-pan & measure pitcher under front spigots */
    F.box(0, 0, 0.26, 0.88, 0.07, 0.22, 0, F.col('terracotta'), 'ceramic');
    F.lathe(-0.31, 0.07, 0.28, [[0.055, 0], [0.068, 0.10], [0.052, 0.18]], 0, brass, 'bronze', { nu: 14 });
  }
});

/* 14. Works Siphon Wax Mould Table */
FURN({
  key: 'geo_works_siphon_wax_mould_table', name: 'Copper-siphon mineral paraffin wax moulding table', culture: 'geomancer', tier: 'common',
  type: 'workstation', job: 'lampmaking', setting: 'indoor',
  rooms: ['workshop', 'store'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.25, right: 0.25, back: 0.35 },
  materials: ['timber', 'bronze', 'ceramic', 'food'], w: 1.48, d: 0.76, h: 1.18, variants: 1,
  build: function (F) {
    const oak = F.col('timberOak'), walnut = F.col('timberWalnut'), copper = F.col('copper'), brass = F.col('brass'), wax = F.col('waxHoney');
    /* Mortised moulding bench with water-jacketed trough & lower wax-cake rack */
    for (const sx of [-0.68, 0.68]) for (const sz of [-0.32, 0.32]) {
      F.box(sx, 0, sz, 0.065, 0.78, 0.065, 0, walnut, 'wood');
    }
    F.box(0, 0.20, 0, 1.36, 0.04, 0.62, 0, oak, 'wood');
    F.box(0, 0.72, 0, 1.44, 0.10, 0.72, 0, oak, 'wood');
    /* Molded amber mineral-wax slabs stacked on lower shelf */
    for (let i = 0; i < 3; i++) {
      F.box(-0.38 + i * 0.38, 0.24, 0, 0.28, 0.08, 0.42, 0, wax, 'food');
    }
    /* Left: raised copper melting kettle; Center/Right: 2x5 cylindrical bronze candle moulds + siphon manifold */
    F.lathe(-0.46, 0.82, -0.02, [[0.16, 0], [0.19, 0.14], [0.18, 0.28], [0.12, 0.33], [0.04, 0.36]], 0, copper, 'bronze', { nu: 18 });
    F.tube([[-0.30, 1.06, -0.02], [-0.10, 1.08, -0.02], [0.52, 1.06, -0.02]], 0.018, copper, 'bronze', { seg: 8 });
    for (let c = 0; c < 5; c++) {
      const mx = -0.08 + c * 0.145;
      F.rod(mx, 0.96, -0.02, mx, 1.06, -0.02, 0.008, copper, 'bronze');
      for (const mz of [-0.14, 0.10]) {
        F.cyl(mx, 0.36, mz, 0.030, 0.36, 0, brass, 'bronze');
        F.cone(mx, 0.30, mz, 0.030, 0.06, Math.PI, brass, 'bronze');
        F.cyl(mx, 0.82, mz, 0.026, 0.10, 0, wax, 'food');
      }
    }
    /* Glazed ceramic wax-pouring ladle bowl */
    F.lathe(-0.46, 0.82, 0.22, [[0.045, 0], [0.068, 0.06], [0.062, 0.09]], 0, F.col('porcelain'), 'ceramic', { nu: 12 });
  }
});

/* ================================================================ COMPASS HILLS — STRICT 0.00 FERROUS IRON (3) */

/* 15. Compass Hills Ceramic Gimbal Table (0.00 iron/steel) */
FURN({
  key: 'geo_compass_ceramic_gimbal_table', name: 'Compass Hills non-ferrous porcelain & bronze gimbal table', culture: 'geomancer', tier: 'court',
  type: 'table', setting: 'indoor',
  rooms: ['study', 'hall', 'workshop', 'living'], anchor: 'floor',
  clearance: { front: 0.65, left: 0.65, right: 0.65, back: 0.65 },
  materials: ['timber', 'bronze', 'ceramic', 'jade', 'glass'], w: 1.08, d: 1.08, h: 0.92, variants: 1,
  build: function (F) {
    const cork = F.col('corkOak'), bronze = F.col('tinBronze'), copper = F.col('copper'), porc = F.col('porcelain'), jade = F.col('nephrite');
    /* Three curved cork-oak legs joined by a triangular bronze-pegged stretcher & nephrite plumb-bob */
    for (let k = 0; k < 3; k++) {
      const a = (k / 3) * F.TAU, cx = Math.cos(a), cz = Math.sin(a);
      const leg = [
        [cx * 0.48, 0.04, cz * 0.48],
        [cx * 0.40, 0.36, cz * 0.40],
        [cx * 0.44, 0.74, cz * 0.44]
      ];
      F.tube(leg, 0.038, cork, 'wood', { seg: 10 });
      F.lathe(cx * 0.48, 0, cz * 0.48, [[0.048, 0], [0.042, 0.06]], 0, bronze, 'bronze', { nu: 12 });
      F.rod(cx * 0.40, 0.30, cz * 0.40, 0, 0.30, 0, 0.020, cork, 'wood');
    }
    F.lathe(0, 0.16, 0, [[0.015, 0], [0.055, 0.08], [0.035, 0.15]], 0, jade, 'jade', { nu: 14 });
    /* Circular cork-oak & glazed-porcelain azimuth ring table top (y = 0.74..0.84) */
    F.lathe(0, 0.74, 0, [[0.51, 0], [0.53, 0.05], [0.51, 0.10], [0.36, 0.10], [0.36, 0.02]], 0, cork, 'wood', { nu: 28 });
    /* Concentric non-magnetic white-porcelain & tin-bronze Cardan gimbal rings + jade lodestone bowl */
    const outerGimbal = [], innerGimbal = [];
    for (let i = 0; i <= 24; i++) {
      const a = (i / 24) * F.TAU;
      outerGimbal.push([Math.cos(a) * 0.31, 0.79 + Math.sin(a) * 0.04, Math.sin(a) * 0.31]);
      innerGimbal.push([Math.cos(a) * 0.22, 0.79 - Math.cos(a) * 0.035, Math.sin(a) * 0.22]);
    }
    F.tube(outerGimbal, 0.018, porc, 'ceramic', { seg: 10 });
    F.tube(innerGimbal, 0.015, bronze, 'bronze', { seg: 10 });
    F.rod(-0.36, 0.79, 0, 0.36, 0.79, 0, 0.010, copper, 'bronze');
    F.lathe(0, 0.70, 0, [[0.08, 0], [0.15, 0.06], [0.16, 0.12], [0.13, 0.13]], 0, jade, 'jade', { nu: 18 });
    /* Beveled glass dust-dome reaching y = 0.91 + COMPASS bronze degree plate */
    F.dome(0, 0.82, 0, 0.33, 0.09, 0, F.col('glassClear'), 'glass');
    F.decal(0, 0.75, 0.532, 0.30, 0.075, 0, 'gm_compass_gimbal', (g, W, H) => {
      gmf_stencilPlate(g, W, H, 'COMPASS ZERO-FE', '', F.css(bronze), F.css(cork), F.css(F.col('earthDark')));
    }, 'bronze');
  }
});

/* 16. Compass Hills Nephrite Weight Cabinet (0.00 iron/steel) */
FURN({
  key: 'geo_compass_nephrite_weight_cabinet', name: 'Non-ferrous cork-oak & green nephrite weight cabinet', culture: 'geomancer', tier: 'court',
  type: 'storage', role: 'cabinet', setting: 'indoor',
  rooms: ['study', 'bedroom', 'store', 'shop'], anchor: 'wall',
  clearance: { front: 0.75, left: 0.1, right: 0.1, back: 0 },
  materials: ['timber', 'bronze', 'jade', 'ceramic', 'glass'], w: 1.22, d: 0.50, h: 1.78, variants: 1,
  build: function (F) {
    const cork = F.col('corkOak'), bronze = F.col('tinBronze'), jade = F.col('nephrite'), jadeDk = F.col('nephriteDeep'), porc = F.col('porcelain');
    /* Flush back cork-oak carcass at z = -0.25 with tin-bronze pegged joinery */
    F.box(0, 0.08, -0.23, 1.16, 1.60, 0.04, 0, cork, 'wood');
    for (const sx of [-0.54, 0.54]) for (const sz of [-0.20, 0.19]) {
      F.lathe(sx, 0, sz, [[0.042, 0], [0.052, 0.05], [0.038, 0.09]], 0, bronze, 'bronze', { nu: 12 });
    }
    F.box(0, 0.09, -0.01, 1.18, 0.66, 0.46, 0, cork, 'wood');
    /* Lower porcelain-inlaid doors with tin-bronze drop rings */
    for (const sx of [-0.28, 0.28]) {
      F.box(sx, 0.15, 0.22, 0.50, 0.54, 0.025, 0, cork, 'wood');
      F.box(sx, 0.22, 0.235, 0.36, 0.40, 0.018, 0, F.col('celadon'), 'ceramic');
      F.cyl(sx + (sx < 0 ? 0.19 : -0.19), 0.40, 0.24, 0.018, 0.04, 0, bronze, 'bronze');
    }
    /* Upper glazed assay cabinet housing calibrated nephrite jade bell-weights & tin-bronze balance */
    F.box(0, 0.75, 0, 1.22, 0.045, 0.50, 0, cork, 'wood');
    for (const sx of [-0.57, 0.57]) {
      F.box(sx, 0.795, 0, 0.05, 0.88, 0.46, 0, cork, 'wood');
    }
    F.box(0, 1.20, -0.02, 1.10, 0.03, 0.40, 0, porc, 'ceramic');
    F.box(0, 0.80, 0.22, 1.08, 0.86, 0.02, 0, F.col('glassClear'), 'glass');
    /* Lower shelf: graduated row of 6 sculpted green nephrite jade bell-weights */
    for (let i = 0; i < 6; i++) {
      const wx = -0.40 + i * 0.16, s = 0.65 + i * 0.11;
      F.lathe(wx, 0.795, 0.02, [[0.036 * s, 0], [0.040 * s, 0.09 * s], [0.022 * s, 0.13 * s], [0.028 * s, 0.16 * s]], 0,
        i % 2 ? jadeDk : jade, 'jade', { nu: 14 });
    }
    /* Upper shelf: non-ferrous tin-bronze precision assay balance beam & twin jade pans */
    F.lathe(0, 1.23, 0.0, [[0.055, 0], [0.018, 0.28], [0.028, 0.32]], 0, bronze, 'bronze', { nu: 12 });
    F.rod(-0.26, 1.53, 0.0, 0.26, 1.53, 0.0, 0.010, bronze, 'bronze');
    for (const sx of [-0.24, 0.24]) {
      F.rod(sx, 1.34, 0.0, sx, 1.53, 0.0, 0.005, bronze, 'bronze');
      F.lathe(sx, 1.31, 0.0, [[0.05, 0], [0.075, 0.03]], 0, jade, 'jade', { nu: 14 });
    }
    /* Stepped cork-oak & bronze crown reaching y = 1.77 */
    F.box(0, 1.675, 0, 1.22, 0.095, 0.50, 0, cork, 'wood');
    F.decal(0, 1.69, 0.252, 0.62, 0.068, 0, 'gm_nephrite_cab', (g, W, H) => {
      gmf_stencilPlate(g, W, H, 'COMPASS ASSAY', '', F.css(bronze), F.css(cork), F.css(F.col('earthDark')));
    }, 'bronze');
  }
});

/* 17. Compass Hills Flux Sand Tray (0.00 iron/steel) */
FURN({
  key: 'geo_compass_flux_sand_tray', name: 'Porcelain & copper magnetite-sand dipole flux tray', culture: 'geomancer', tier: 'common',
  type: 'workstation', setting: 'indoor',
  rooms: ['study', 'workshop', 'school'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.45, right: 0.45, back: 0.65 },
  materials: ['timber', 'bronze', 'ceramic', 'jade', 'stone'], w: 1.32, d: 0.86, h: 0.94, variants: 1,
  build: function (F) {
    const cork = F.col('corkOak'), copper = F.col('copper'), bronze = F.col('tinBronze'), porc = F.col('porcelain'), jade = F.col('nephrite');
    /* Cork-oak trestle legs & lower instrument shelf */
    for (const sx of [-0.58, 0.58]) for (const sz of [-0.36, 0.36]) {
      F.lathe(sx, 0, sz, [[0.04, 0], [0.032, 0.72], [0.044, 0.78]], 0, cork, 'wood', { nu: 12 });
    }
    F.box(0, 0.22, 0, 1.18, 0.035, 0.68, 0, cork, 'wood');
    F.lathe(-0.34, 0.255, 0, [[0.075, 0], [0.095, 0.12], [0.065, 0.22], [0.072, 0.25]], 0, porc, 'ceramic', { nu: 16 });
    /* Hammered-copper rimmed cork-oak table & recessed white-porcelain flux tray */
    F.box(0, 0.76, 0, 1.30, 0.08, 0.84, 0, cork, 'wood');
    for (const sz of [-0.41, 0.41]) F.rod(-0.64, 0.85, sz, 0.64, 0.85, sz, 0.016, copper, 'bronze');
    for (const sx of [-0.64, 0.64]) F.rod(sx, 0.85, -0.41, sx, 0.85, 0.41, 0.016, copper, 'bronze');
    F.box(0, 0.83, 0, 1.14, 0.03, 0.68, 0, porc, 'ceramic');
    /* Carved nephrite cradle & black lodestone dipole core + raised magnetite field-line ridges + front flux diagram plaque */
    F.lathe(0, 0.86, 0, [[0.11, 0], [0.09, 0.04], [0.07, 0.05]], 0, jade, 'jade', { nu: 16 });
    F.box(0, 0.89, 0, 0.14, 0.045, 0.07, 0, F.col('magnetite'), 'stone');
    for (const sz of [-1, 1]) {
      for (let k = 1; k <= 3; k++) {
        const loop = [];
        for (let i = 0; i <= 14; i++) {
          const a = (i / 14) * Math.PI;
          loop.push([Math.cos(a) * (0.12 + k * 0.12), 0.866, sz * Math.sin(a) * (0.06 + k * 0.075)]);
        }
        F.tube(loop, 0.006, F.col('magnetite'), 'stone', { seg: 6 });
      }
    }
    /* Non-magnetic bronze sand-smoothing rake resting on rim */
    F.rod(0.46, 0.87, -0.26, 0.46, 0.87, 0.26, 0.009, bronze, 'bronze');
    F.decal(0, 0.77, 0.422, 0.56, 0.065, 0, 'gm_flux_tray_plate', (g, W, H) => {
      gmf_stencilPlate(g, W, H, 'FLUX & ANOMALY', '', F.css(copper), F.css(cork), F.css(F.col('earthDark')));
    }, 'bronze');
  }
});

/* ================================================================ FIELD CAMP (1) */

/* 18. Common Field Cot and Kitbag */
FURN({
  key: 'geo_common_field_cot_and_kitbag', name: 'Folding survey camp cot & stencilled kitbag', culture: 'geomancer', tier: 'common',
  type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'dormitory', 'barracks', 'cottage'], anchor: 'floor',
  clearance: { front: 0.65, left: 0.35, right: 0.35, back: 0.15 },
  materials: ['timber', 'bronze', 'cloth', 'hide', 'rope'], w: 1.96, d: 0.88, h: 0.68, variants: 2,
  build: function (F) {
    const oak = F.col('timberOak'), brass = F.col('brass'), canvas = F.col('canvasTan'), hide = F.col('leather');
    const blanket = F.variant ? F.col('canvasEarth') : F.col('clothGreen');
    /* Three pairs of scissor X-legs with brass pivot pins & hardwood side poles */
    for (const sx of [-0.78, 0, 0.78]) {
      F.beam(sx, 0, -0.36, sx, 0.44, 0.36, 0.036, 0.036, oak, 'wood');
      F.beam(sx, 0, 0.36, sx, 0.44, -0.36, 0.036, 0.036, oak, 'wood');
      F.cyl(sx, 0.21, 0, 0.016, 0.04, 0, brass, 'bronze');
    }
    for (const sz of [-0.39, 0.39]) F.rod(-0.94, 0.44, sz, 0.94, 0.44, sz, 0.026, oak, 'wood');
    for (const sx of [-0.92, 0.92]) for (const sz of [-0.39, 0.39]) {
      F.box(sx, 0.42, sz, 0.09, 0.05, 0.09, 0, hide, 'hide');
    }
    /* Stretched canvas deck + folded survey blanket + leather-strapped pillow bolster (reaches y = 0.66) */
    F.pillow(0, 0.46, 0, 1.82, 0.06, 0.76, 0, canvas, 'cloth', { side: 0.3, puff: 0.3 });
    F.pillow(0.20, 0.51, 0, 1.32, 0.07, 0.74, 0, blanket, 'cloth', { side: 0.35, puff: 0.45 });
    F.bolster(-0.68, 0.56, 0, 0.68, 0.095, Math.PI * 0.5, F.col('linen'), 'cloth');
    /* Stuffed stencilled canvas kitbag & leather map-case stowed under the cot */
    F.bolster(0.14, 0.14, 0.08, 0.76, 0.13, 0.12, canvas, 'cloth', { gather: 0.55 });
    for (const bx of [-0.06, 0.34]) {
      F.tube([[bx, 0.02, -0.05], [bx, 0.27, -0.05], [bx, 0.27, 0.22], [bx, 0.02, 0.22]], 0.010, hide, 'hide', { seg: 6 });
    }
    F.rod(-0.56, 0.06, -0.10, -0.10, 0.06, -0.14, 0.045, hide, 'hide');
    F.rod(0.46, 0.14, 0.22, 0.56, 0.18, 0.24, 0.010, F.col('ropeHemp'), 'rope');
    F.decal(0.14, 0.09, 0.215, 0.34, 0.10, 0.12, 'gm_kitbag_stencil', (g, W, H) => {
      gmf_stencilPlate(g, W, H, 'GEOMECH.', '', F.css(canvas), F.css(hide), F.css(F.col('oilBlack')));
    }, 'cloth');
  }
});
