/* ======================================================================
   Extraplanar & Ancient's Valley Anomalies Masterwork Catalog Furniture
   (14 bespoke ext_* pieces):
     - Culture: 'extraplanar' (Ophanim / Enochian Celestial Sanctums, Noh
       Porcelain Chorus Halls, The House / Babel non-Euclidean survey rooms,
       Stilled Ground, The Press, Lake That Falls, and LEY-1..5 nodes).
     - Material Grammar:
       1. Ophanim / Enochian Celestial Brass & Astrolabe Gold;
       2. Glazed & Matte Noh Porcelain / Alabaster with kintsugi-gold seams;
       3. Obsidian-Chrome Lacquer, Leaded Stained-Glass & 4D Tesseract Shards
          with cyan/amber LEY Cherenkov crystal cores.
     - Epigraphic Law: STRICT 0% human alphabets — strictly geometric
       celestial astrolabe rings, concentric target-oculi, wave-interference
       circles, and 4D hypercube projections.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('extraplanar', { name: 'Extraplanar & Valley Anomalies', pack: null,
  influences: 'Enochian Ophanim eyed chariot-wheels; glazed white Noh theatre masks and kintsugi gold; Gothic rose stained-glass; Navidson non-Euclidean architecture and 4D tesseract projections',
  materials: 'engraved celestial brass, astrolabe gold, glazed white Noh porcelain, carved alabaster, obsidian-chrome lacquer, leaded polychrome rose glass, dark lead, cyan and amber Cherenkov LEY crystals',
  palette: {
    brass: 0xd6a842, brassDark: 0x987226, goldKintsugi: 0xf2c84e,
    porcelain: 0xf2efe8, porcelainShade: 0xdad4c8, alabaster: 0xe6e0d2,
    obsidian: 0x14161c, obsidianChrome: 0x242832, leadGrey: 0x4c525a,
    roseCrimson: 0xc82c58, roseCobalt: 0x3874d4, roseViolet: 0x8e44c6,
    cherenkovCyan: 0x5ef2ff, coronaAmber: 0xffb638, starlightWhite: 0xf8fcff
  } });
/* END PALETTE */

const EXT_FX = {
  /* Geometric astrolabe rings + 4D hypercube Schlegel projection (0% human alphabets!) */
  astrolabeTesseract: function (g, W, H, bgCol, ringCol, cyanCol, porcCol) {
    g.fillStyle = bgCol;
    g.fillRect(0, 0, W, H);
    const cx = W * 0.5, cy = H * 0.5, R = Math.min(W, H) * 0.42;
    g.strokeStyle = ringCol;
    g.lineWidth = Math.max(1.5, R * 0.06);
    for (const mul of [1.0, 0.74, 0.32]) {
      g.beginPath(); g.arc(cx, cy, R * mul, 0, Math.PI * 2); g.stroke();
    }
    /* Wave-interference twin offset circles */
    g.lineWidth = Math.max(1.0, R * 0.03);
    for (const ox of [-R * 0.22, R * 0.22]) {
      g.beginPath(); g.arc(cx + ox, cy, R * 0.56, 0, Math.PI * 2); g.stroke();
    }
    /* 4D Schlegel hypercube projection */
    const so = R * 0.48, si = R * 0.21;
    g.strokeStyle = cyanCol;
    g.strokeRect(cx - so, cy - so, so * 2, so * 2);
    g.strokeRect(cx - si, cy - si, si * 2, si * 2);
    for (const sx of [-1, 1]) for (const sy of [-1, 1]) {
      g.beginPath(); g.moveTo(cx + sx * so, cy + sy * so); g.lineTo(cx + sx * si, cy + sy * si); g.stroke();
    }
    g.fillStyle = porcCol;
    g.beginPath(); g.arc(cx, cy, R * 0.08, 0, Math.PI * 2); g.fill();
  },
  roseWindow: function (g, W, H, leadCol, c1, c2, c3, c4) {
    g.fillStyle = leadCol;
    g.fillRect(0, 0, W, H);
    const cx = W * 0.5, cy = H * 0.5, R = Math.min(W, H) * 0.45;
    const cols = [c1, c2, c3, c4];
    for (let k = 0; k < 12; k++) {
      const a0 = (k * Math.PI) / 6, a1 = ((k + 1) * Math.PI) / 6;
      g.fillStyle = cols[k % 4];
      g.beginPath(); g.moveTo(cx, cy); g.arc(cx, cy, R, a0, a1); g.closePath(); g.fill();
      g.strokeStyle = leadCol; g.lineWidth = Math.max(2, R * 0.05); g.stroke();
    }
  }
};

/* 1. ext_ophanim_brass_wheel_chandelier (ceiling anchor: reaches y = h!) */
FURN({
  key: 'ext_ophanim_brass_wheel_chandelier', name: 'Ophanim eyed celestial-brass chariot-wheel chandelier',
  culture: 'extraplanar', tier: 'court', type: 'lamp', setting: 'indoor',
  rooms: ['hall', 'shrine', 'sanctuary', 'audience', 'study', 'court'], anchor: 'ceiling', clearance: {},
  materials: ['bronze', 'gold', 'ceramic', 'emissive'],
  w: 1.36, d: 1.36, h: 1.24, variants: 1,
  build: function (F) {
    const br = F.col('brass'), gd = F.col('goldKintsugi'), pc = F.col('porcelain'), cy = F.col('cherenkovCyan');
    /* Ceiling escutcheon plate reaching exact y = 1.24 + 3 taut suspension chains */
    F.cyl(0, 1.18, 0, 0.16, 0.06, 0, br, 'bronze');
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3;
      F.rod(Math.cos(a) * 0.12, 1.18, Math.sin(a) * 0.12, Math.cos(a) * 0.56, 0.54, Math.sin(a) * 0.56, 0.012, gd, 'gold');
    }
    /* Three intersecting eyed Ophanim brass rings around Cherenkov star-core */
    const rPts1 = [], rPts2 = [], rPts3 = [];
    for (let i = 0; i <= 24; i++) {
      const a = (i / 24) * F.TAU;
      rPts1.push([Math.cos(a) * 0.62, 0.52, Math.sin(a) * 0.62]);
      rPts2.push([Math.cos(a) * 0.48, 0.52 + Math.sin(a) * 0.34, Math.sin(a) * 0.34]);
      rPts3.push([Math.cos(a) * 0.34, 0.52 - Math.cos(a) * 0.34, Math.sin(a) * 0.48]);
    }
    F.tube(rPts1, 0.028, br, 'bronze', { seg: 8 });
    F.tube(rPts2, 0.022, gd, 'gold', { seg: 8 });
    F.tube(rPts3, 0.022, pc, 'ceramic', { seg: 8 });
    for (let e = 0; e < 8; e++) {
      const a = e * F.TAU / 8;
      F.ball(Math.cos(a) * 0.62, 0.52, Math.sin(a) * 0.62, 0.036, e % 2 ? cy : pc, e % 2 ? 'glow' : 'ceramic');
    }
    F.ball(0, 0.52, 0, 0.14, cy, 'glow');
    F.cone(0, 0.02, 0, 0.05, 0.18, 0, gd, 'gold');
    F.lamp(0, 0.48, 0, 0.95, 8);
  }
});

/* 2. ext_noh_porcelain_mask_screen */
FURN({
  key: 'ext_noh_porcelain_mask_screen', name: 'Triptych Noh-porcelain and kintsugi-gold chorus mask screen',
  culture: 'extraplanar', tier: 'court', type: 'screen', setting: 'indoor',
  rooms: ['shrine', 'sanctuary', 'hall', 'study', 'audience'], anchor: 'floor', clearance: { front: 0.35, back: 0.35 },
  materials: ['obsidian', 'bronze', 'gold', 'ceramic'],
  w: 1.74, d: 0.48, h: 1.88, variants: 1,
  build: function (F) {
    const ob = F.col('obsidian'), br = F.col('brass'), gd = F.col('goldKintsugi'), pc = F.col('porcelain');
    const panels = [[-0.56, 0.05, 0.18], [0, -0.04, 0], [0.56, 0.05, -0.18]];
    for (let i = 0; i < 3; i++) {
      const lx = panels[i][0], lz = panels[i][1], ry = panels[i][2];
      F.box(lx, 0, lz, 0.22, 0.08, 0.36, ry, br, 'bronze');
      F.box(lx, 0.08, lz, 0.54, 1.74, 0.05, ry, ob, 'obsidian');
      F.box(lx, 0.12, lz, 0.48, 1.66, 0.06, ry, br, 'bronze');
      F.box(lx, 0.16, lz, 0.42, 1.58, 0.068, ry, ob, 'obsidian');
      /* Sculpted serene white Noh porcelain mask + diagonal kintsugi gold seam */
      F.ell(lx, 1.12, lz + 0.045, 0.13, 0.19, 0.06, ry, pc, 'ceramic');
      F.rod(lx - 0.07, 0.98, lz + 0.095, lx + 0.08, 1.26, lz + 0.095, 0.008, gd, 'gold');
    }
    F.cyl(0, 1.82, -0.04, 0.06, 0.06, 0, gd, 'gold');
  }
});

/* 3. ext_obsidian_lacquer_altar_table */
FURN({
  key: 'ext_obsidian_lacquer_altar_table', name: 'Obsidian-chrome and kintsugi-gold astrolabe altar table',
  culture: 'extraplanar', tier: 'court', type: 'table', setting: 'indoor',
  rooms: ['hall', 'shrine', 'sanctuary', 'study', 'audience', 'court'], anchor: 'floor', clearance: { front: 0.7, back: 0.7, left: 0.5, right: 0.5 },
  materials: ['obsidian', 'gold', 'bronze', 'cloth'],
  w: 1.84, d: 0.92, h: 0.84, variants: 1,
  build: function (F) {
    const ob = F.col('obsidian'), gd = F.col('goldKintsugi'), br = F.col('brass');
    for (const sx of [-0.74, 0.74]) {
      F.box(sx, 0, 0, 0.18, 0.08, 0.78, 0, br, 'bronze');
      F.frustum(sx, 0.08, 0, 0.14, 0.09, 0.66, 0, ob, 'obsidian', 4);
    }
    F.box(0, 0.28, 0, 1.36, 0.44, 0.08, 0, ob, 'obsidian');
    F.box(0, 0.74, 0, 1.82, 0.08, 0.90, 0, ob, 'obsidian');
    F.box(0, 0.755, 0, 1.84, 0.025, 0.92, 0, gd, 'gold');
    F.cyl(0, 0.82, 0, 0.28, 0.018, 0, gd, 'gold');
    const cOb = F.css(ob), cGd = F.css(gd), cCy = F.css(F.col('cherenkovCyan')), cPc = F.css(F.col('porcelain'));
    F.decal(0, 0.30, 0.044, 0.84, 0.40, 0, 'ext_altar_astrolabe_front', function (g, W, H) {
      EXT_FX.astrolabeTesseract(g, W, H, cOb, cGd, cCy, cPc);
    }, 'cloth');
  }
});

/* 4. ext_alabaster_lotus_pedestal */
FURN({
  key: 'ext_alabaster_lotus_pedestal', name: 'Fluted alabaster lotus and celestial-brass oculus pedestal',
  culture: 'extraplanar', tier: 'court', type: 'statue', setting: 'both',
  rooms: ['shrine', 'sanctuary', 'hall', 'audience', 'study', 'court'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['stone', 'bronze', 'gold', 'emissive'],
  w: 0.74, d: 0.74, h: 1.54, variants: 1,
  build: function (F) {
    const al = F.col('alabaster'), br = F.col('brass'), gd = F.col('goldKintsugi'), cy = F.col('cherenkovCyan');
    F.frustum(0, 0, 0, 0.34, 0.28, 0.18, 0, al, 'stone', 8);
    F.lathe(0, 0.18, 0, [[0.24, 0], [0.14, 0.24], [0.13, 0.68], [0.28, 0.88], [0.22, 0.96]], 0, al, 'stone', { nu: 16, flute: { n: 12, amp: 0.04 } });
    /* Brass-tethered astrolabe oculus physically mounted on gold spindle above lotus cup */
    F.cyl(0, 1.14, 0, 0.026, 0.22, 0, gd, 'gold');
    const ring = [];
    for (let i = 0; i <= 20; i++) {
      const a = (i / 20) * F.TAU;
      ring.push([Math.cos(a) * 0.18, 1.34 + Math.sin(a) * 0.18, 0]);
    }
    F.tube(ring, 0.018, br, 'bronze', { seg: 8 });
    F.ball(0, 1.34, 0, 0.075, cy, 'glow');
  }
});

/* 5. ext_stained_glass_rose_lectern */
FURN({
  key: 'ext_stained_glass_rose_lectern', name: 'Backlit leaded rose-window stained-glass astrolabe lectern',
  culture: 'extraplanar', tier: 'court', type: 'shrine', job: 'worship', setting: 'indoor',
  rooms: ['shrine', 'sanctuary', 'hall', 'study', 'library'], anchor: 'floor', clearance: { front: 0.75 },
  materials: ['obsidian', 'bronze', 'gold', 'glass', 'cloth', 'emissive'],
  w: 0.88, d: 0.68, h: 1.44, variants: 1,
  build: function (F) {
    const ob = F.col('obsidian'), br = F.col('brass'), gd = F.col('goldKintsugi');
    F.box(0, 0, 0, 0.64, 0.12, 0.56, 0, ob, 'obsidian');
    F.lathe(0, 0.12, 0, [[0.18, 0], [0.09, 0.38], [0.12, 0.86]], 0, br, 'bronze', { nu: 12 });
    F.beam(0, 0.96, 0.22, 0, 1.32, -0.22, 0.82, 0.06, ob, 'obsidian');
    F.cyl(0, 1.14, 0, 0.26, 0.08, 0, F.col('coronaAmber'), 'glow');
    F.cyl(0, 1.22, 0, 0.30, 0.03, 0, F.col('roseCrimson'), 'glass');
    const cLd = F.css(F.col('leadGrey')), c1 = F.css(F.col('roseCrimson')), c2 = F.css(F.col('roseCobalt')), c3 = F.css(F.col('coronaAmber')), c4 = F.css(F.col('roseViolet'));
    F.decal(0, 0.42, 0.12, 0.42, 0.42, 0, 'ext_rose_lectern_front', function (g, W, H) {
      EXT_FX.roseWindow(g, W, H, cLd, c1, c2, c3, c4);
    }, 'cloth');
    F.cyl(0, 1.36, -0.18, 0.06, 0.08, 0, gd, 'gold');
  }
});

/* 6. ext_vesper_cracked_bell_stand */
FURN({
  key: 'ext_vesper_cracked_bell_stand', name: 'Kintsugi-seamed Noh-porcelain and brass Vesper bell gantry',
  culture: 'extraplanar', tier: 'court', type: 'monument', setting: 'both',
  rooms: ['shrine', 'sanctuary', 'hall', 'court', 'yard'], anchor: 'floor', clearance: { front: 0.65 },
  materials: ['obsidian', 'bronze', 'gold', 'ceramic', 'emissive'],
  w: 1.32, d: 0.82, h: 1.96, variants: 1,
  build: function (F) {
    const ob = F.col('obsidian'), br = F.col('brass'), gd = F.col('goldKintsugi'), pc = F.col('porcelain');
    for (const sx of [-0.52, 0.52]) {
      F.box(sx, 0, 0, 0.22, 0.14, 0.76, 0, ob, 'obsidian');
      F.box(sx, 0.14, 0, 0.11, 1.66, 0.14, 0, ob, 'obsidian');
    }
    F.box(0, 1.78, 0, 1.28, 0.14, 0.22, 0, br, 'bronze');
    F.cyl(0, 1.92, 0, 0.09, 0.04, 0, gd, 'gold');
    /* Suspended kintsugi-veined white porcelain Vesper bell */
    F.rod(0, 1.48, 0, 0, 1.78, 0, 0.025, gd, 'gold');
    F.lathe(0, 0.68, 0, [[0.34, 0], [0.31, 0.22], [0.24, 0.56], [0.12, 0.80]], 0, pc, 'ceramic', { nu: 18 });
    F.rod(-0.18, 0.72, 0.28, 0.08, 1.32, 0.22, 0.012, gd, 'gold');
    F.ball(0, 0.64, 0, 0.065, F.col('cherenkovCyan'), 'glow');
  }
});

/* 7. ext_starlight_mirror_vitrine (ITEM role!) */
FURN({
  key: 'ext_starlight_mirror_vitrine', name: 'Celestial-brass and obsidian starlight relic vitrine',
  culture: 'extraplanar', tier: 'court', type: 'storage', role: 'cabinet', setting: 'indoor',
  rooms: ['study', 'shrine', 'sanctuary', 'hall', 'store', 'lab'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['obsidian', 'bronze', 'gold', 'glass', 'emissive'],
  w: 1.26, d: 0.54, h: 2.04, variants: 1,
  build: function (F) {
    const ob = F.col('obsidian'), br = F.col('brass'), gd = F.col('goldKintsugi'), cy = F.col('cherenkovCyan');
    /* Back mirror bulkhead flush to z = -0.27 */
    F.box(0, 0, 0, 1.24, 0.26, 0.52, 0, ob, 'obsidian');
    F.box(0, 0.26, -0.22, 1.20, 1.62, 0.08, 0, ob, 'obsidian');
    for (const sx of [-0.57, 0.57]) for (const sz of [-0.21, 0.21]) {
      F.box(sx, 0.26, sz, 0.06, 1.62, 0.06, 0, br, 'bronze');
    }
    F.box(0, 0.82, 0, 1.14, 0.03, 0.44, 0, gd, 'gold');
    F.box(0, 1.36, 0, 1.14, 0.03, 0.44, 0, gd, 'gold');
    F.box(0, 0.28, 0.22, 1.12, 1.58, 0.025, 0, F.col('starlightWhite'), 'glass');
    F.box(0, 1.88, 0, 1.26, 0.16, 0.54, 0, br, 'bronze');
    /* Astrolabe spheres and Cherenkov crystal relics on shelves */
    for (const sx of [-0.30, 0.30]) {
      F.ball(sx, 0.96, 0, 0.09, sx < 0 ? cy : F.col('coronaAmber'), 'glow');
      F.frustum(sx, 1.39, 0, 0.08, 0.02, 0.26, 0, cy, 'glow', 6);
    }
  }
});

/* 8. ext_chained_lantern_brazier (brazier!) */
FURN({
  key: 'ext_chained_lantern_brazier', name: 'Obsidian tripod and chained celestial-brass corona brazier',
  culture: 'extraplanar', tier: 'common', type: 'brazier', setting: 'both',
  rooms: ['shrine', 'sanctuary', 'hall', 'study', 'court', 'antechamber', 'yard'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['obsidian', 'bronze', 'gold', 'emissive'],
  w: 0.86, d: 0.86, h: 1.28, variants: 1,
  build: function (F) {
    const ob = F.col('obsidian'), br = F.col('brass'), gd = F.col('goldKintsugi'), am = F.col('coronaAmber');
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3;
      F.rod(Math.cos(a) * 0.38, 0, Math.sin(a) * 0.38, Math.cos(a) * 0.24, 1.22, Math.sin(a) * 0.24, 0.032, ob, 'obsidian');
      F.rod(Math.cos(a) * 0.24, 1.20, Math.sin(a) * 0.24, Math.cos(a) * 0.16, 0.68, Math.sin(a) * 0.16, 0.012, gd, 'gold');
    }
    F.cyl(0, 1.18, 0, 0.26, 0.05, 0, br, 'bronze');
    F.lathe(0, 0.54, 0, [[0.08, 0], [0.24, 0.12], [0.22, 0.22]], 0, br, 'bronze', { nu: 14 });
    F.ball(0, 0.78, 0, 0.12, am, 'glow');
    F.lamp(0, 0.84, 0, 0.85, 6);
  }
});

/* 9. ext_house_impossible_measure_desk */
FURN({
  key: 'ext_house_impossible_measure_desk', name: 'Babel-House spatial-drift survey desk and plumb reel',
  culture: 'extraplanar', tier: 'common', type: 'desk', job: 'scribing', setting: 'indoor',
  rooms: ['study', 'hall', 'office', 'lab', 'signals'], anchor: 'floor', clearance: { front: 0.85 },
  materials: ['obsidian', 'metal', 'bronze', 'gold', 'cloth'],
  w: 1.56, d: 0.84, h: 1.12, variants: 1,
  build: function (F) {
    const ob = F.col('obsidian'), ld = F.col('leadGrey'), br = F.col('brass'), gd = F.col('goldKintsugi');
    /* Cantilevered offset corridor-block pedestals and modesty panel */
    F.box(-0.52, 0, 0, 0.38, 0.74, 0.76, 0, ob, 'obsidian');
    F.box(0.52, 0, -0.06, 0.34, 0.74, 0.64, 0, ld, 'metal');
    F.box(0, 0.20, -0.26, 0.74, 0.54, 0.06, 0, ob, 'obsidian');
    F.box(0, 0.74, 0, 1.54, 0.06, 0.82, 0, ob, 'obsidian');
    /* Upper survey instrument gallery, brass measuring-tape reel & plumb A-frame */
    F.box(0, 0.80, -0.28, 1.46, 0.28, 0.20, 0, ld, 'metal');
    F.cyl(-0.48, 0.94, -0.14, 0.10, 0.08, Math.PI * 0.5, br, 'bronze');
    F.rod(0.42, 0.80, -0.14, 0.52, 1.10, -0.14, 0.014, br, 'bronze');
    F.rod(0.62, 0.80, -0.14, 0.52, 1.10, -0.14, 0.014, br, 'bronze');
    F.ball(0.52, 0.90, -0.14, 0.028, gd, 'gold');
    const cOb = F.css(ob), cBr = F.css(br), cCy = F.css(F.col('cherenkovCyan')), cPc = F.css(F.col('porcelain'));
    F.decal(0, 0.82, -0.175, 0.68, 0.24, 0, 'ext_babel_survey_chart', function (g, W, H) {
      EXT_FX.astrolabeTesseract(g, W, H, cPc, cOb, cBr, cCy);
    }, 'cloth');
  }
});

/* 10. ext_house_looping_corridor_wardrobe (ITEM role!) */
FURN({
  key: 'ext_house_looping_corridor_wardrobe', name: 'Babel-House nested-corridor perspective threshold wardrobe',
  culture: 'extraplanar', tier: 'common', type: 'storage', role: 'wardrobe', setting: 'indoor',
  rooms: ['study', 'hall', 'antechamber', 'store', 'bedroom'], anchor: 'wall', clearance: { front: 0.75 },
  materials: ['obsidian', 'metal', 'bronze', 'gold'],
  w: 1.32, d: 0.62, h: 2.12, variants: 1,
  build: function (F) {
    const ob = F.col('obsidian'), ld = F.col('leadGrey'), br = F.col('brass'), gd = F.col('goldKintsugi');
    /* Main obsidian-and-lead armoire flush to z = -0.31 */
    F.box(0, 0, 0, 1.30, 2.00, 0.60, 0, ob, 'obsidian');
    F.box(0, 2.00, 0, 1.32, 0.12, 0.62, 0, ld, 'metal');
    /* Nested concentric recessed corridor doorframe reliefs on +Z front */
    for (let k = 0; k < 4; k++) {
      const s = 1 - k * 0.20;
      F.box(0, 0.12 + k * 0.10, 0.295 + k * 0.004, 1.06 * s, 1.72 * s, 0.012, 0, k % 2 ? ld : ob, k % 2 ? 'metal' : 'obsidian');
    }
    for (const sx of [-0.08, 0.08]) F.cyl(sx, 0.96, 0.305, 0.022, 0.14, 0, gd, 'gold');
    for (const sx of [-0.62, 0.62]) for (const sy of [0.36, 1.68]) {
      F.box(sx, sy, 0.28, 0.08, 0.10, 0.06, 0, br, 'bronze');
    }
  }
});

/* 11. ext_stilled_hourglass_plinth */
FURN({
  key: 'ext_stilled_hourglass_plinth', name: 'Stilled-Ground frozen-stream alabaster and brass hourglass plinth',
  culture: 'extraplanar', tier: 'court', type: 'monument', setting: 'indoor',
  rooms: ['study', 'shrine', 'sanctuary', 'hall', 'lab'], anchor: 'floor', clearance: { front: 0.55 },
  materials: ['stone', 'bronze', 'gold', 'glass', 'emissive'],
  w: 0.72, d: 0.72, h: 1.68, variants: 1,
  build: function (F) {
    const al = F.col('alabaster'), br = F.col('brass'), gd = F.col('goldKintsugi'), am = F.col('coronaAmber');
    F.box(0, 0, 0, 0.68, 0.56, 0.68, 0, al, 'stone');
    F.box(0, 0.56, 0, 0.62, 0.06, 0.62, 0, br, 'bronze');
    for (let k = 0; k < 4; k++) {
      const a = k * F.TAU / 4 + Math.PI / 4;
      F.rod(Math.cos(a) * 0.24, 0.62, Math.sin(a) * 0.24, Math.cos(a) * 0.24, 1.58, Math.sin(a) * 0.24, 0.022, br, 'bronze');
    }
    F.box(0, 1.58, 0, 0.62, 0.10, 0.62, 0, br, 'bronze');
    /* Twin glass hourglass bulbs + frozen amber crystal stream on central gold needle */
    F.lathe(0, 0.62, 0, [[0.20, 0], [0.18, 0.22], [0.035, 0.48], [0.18, 0.74], [0.20, 0.96]], 0, F.col('starlightWhite'), 'glass', { nu: 16 });
    F.cyl(0, 0.64, 0, 0.014, 0.92, 0, gd, 'gold');
    F.cone(0, 0.64, 0, 0.14, 0.18, 0, am, 'glow');
    F.ball(0, 1.10, 0, 0.045, am, 'glow');
  }
});

/* 12. ext_tesseract_shard_reliquary */
FURN({
  key: 'ext_tesseract_shard_reliquary', name: '4D obsidian-chrome hypercube and LEY-crystal reliquary altar',
  culture: 'extraplanar', tier: 'court', type: 'altar', setting: 'indoor',
  rooms: ['shrine', 'sanctuary', 'hall', 'audience', 'vault'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['ceramic', 'obsidian', 'gold', 'emissive'],
  w: 1.18, d: 1.18, h: 1.72, variants: 1,
  build: function (F) {
    const pc = F.col('porcelain'), ob = F.col('obsidian'), gd = F.col('goldKintsugi'), cy = F.col('cherenkovCyan');
    F.frustum(0, 0, 0, 0.56, 0.48, 0.28, 0, ob, 'obsidian', 8);
    F.frustum(0, 0.28, 0, 0.42, 0.34, 0.54, 0, pc, 'ceramic', 8);
    F.cyl(0, 0.82, 0, 0.04, 0.36, 0, gd, 'gold');
    /* 4D Schlegel hypercube cage mounted at y = 1.34 around luminous Cherenkov core */
    const yc = 1.34, so = 0.28, si = 0.12;
    for (const sx of [-1, 1]) for (const sy of [-1, 1]) {
      F.rod(sx * so, yc + sy * so, -so, sx * so, yc + sy * so, so, 0.016, ob, 'obsidian');
      F.rod(sx * so, yc - so, sy * so, sx * so, yc + so, sy * so, 0.016, ob, 'obsidian');
      F.rod(-so, yc + sx * so, sy * so, so, yc + sx * so, sy * so, 0.016, ob, 'obsidian');
      for (const sz of [-1, 1]) {
        F.rod(sx * so, yc + sy * so, sz * so, sx * si, yc + sy * si, sz * si, 0.010, gd, 'gold');
      }
    }
    F.box(0, yc - si, 0, si * 2, si * 2, si * 2, 0, cy, 'glow');
    F.lamp(0, yc, 0, 0.9, 6);
  }
});

/* 13. ext_porcelain_rib_throne */
FURN({
  key: 'ext_porcelain_rib_throne', name: 'Sculpted Noh-porcelain exo-rib and sunburst-astrolabe throne',
  culture: 'extraplanar', tier: 'court', type: 'chair', setting: 'indoor',
  rooms: ['hall', 'audience', 'shrine', 'sanctuary', 'study', 'court'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['obsidian', 'ceramic', 'gold', 'bronze'],
  w: 1.16, d: 0.96, h: 1.94, variants: 1,
  build: function (F) {
    const ob = F.col('obsidian'), pc = F.col('porcelain'), gd = F.col('goldKintsugi'), br = F.col('brass');
    F.box(0, 0, 0, 1.08, 0.16, 0.92, 0, ob, 'obsidian');
    F.box(0, 0.16, 0, 0.88, 0.34, 0.78, 0, pc, 'ceramic');
    F.box(0, 0.50, 0.02, 0.92, 0.06, 0.80, 0, ob, 'obsidian');
    /* Curved white Noh-porcelain exo-ribs flanking spine + celestial-brass sunburst halo */
    F.box(0, 0.50, -0.36, 0.22, 1.24, 0.09, 0, pc, 'ceramic');
    for (let r = 0; r < 5; r++) {
      const y = 0.64 + r * 0.20, sp = 0.44 - r * 0.03;
      for (const sx of [-1, 1]) {
        F.tube([[0, y, -0.36], [sx * sp, y + 0.04, -0.22], [sx * (sp + 0.04), y + 0.02, 0.08]], 0.026, pc, 'ceramic', { seg: 8 });
      }
    }
    const halo = [];
    for (let i = 0; i <= 20; i++) {
      const a = (i / 20) * F.TAU;
      halo.push([Math.cos(a) * 0.32, 1.60 + Math.sin(a) * 0.32, -0.36]);
    }
    F.tube(halo, 0.020, gd, 'gold', { seg: 8 });
    F.cyl(0, 1.56, -0.38, 0.12, 0.04, Math.PI * 0.5, br, 'bronze');
  }
});

/* 14. ext_ley_wafer_capacitor_rack */
FURN({
  key: 'ext_ley_wafer_capacitor_rack', name: 'Obsidian-chrome and celestial-brass LEY crystal wafer rack',
  culture: 'extraplanar', tier: 'common', type: 'shelf', setting: 'indoor',
  rooms: ['lab', 'study', 'workshop', 'store', 'sanctuary', 'hall'], anchor: 'wall', clearance: { front: 0.65 },
  materials: ['obsidian', 'bronze', 'gold', 'emissive'],
  w: 1.42, d: 0.48, h: 1.86, variants: 1,
  build: function (F) {
    const ob = F.col('obsidian'), br = F.col('brass'), gd = F.col('goldKintsugi'), cy = F.col('cherenkovCyan'), am = F.col('coronaAmber');
    /* Back busbar frame flush to z = -0.24 */
    F.box(0, 0, 0, 1.40, 0.14, 0.46, 0, ob, 'obsidian');
    F.box(0, 0.14, -0.20, 1.36, 1.62, 0.08, 0, ob, 'obsidian');
    for (const sx of [-0.64, 0.64]) F.box(sx, 0.14, 0, 0.08, 1.62, 0.44, 0, br, 'bronze');
    for (const sy of [0.64, 1.18, 1.72]) {
      F.box(0, sy, 0, 1.32, 0.05, 0.42, 0, br, 'bronze');
      F.rod(-0.62, sy + 0.06, -0.14, 0.62, sy + 0.06, -0.14, 0.016, gd, 'gold');
    }
    /* Slotted glowing cyan and amber LEY-1..5 Cherenkov crystal wafers */
    for (const sy of [0.18, 0.70, 1.24]) {
      for (let i = 0; i < 6; i++) {
        const x = -0.45 + i * 0.18;
        F.box(x, sy, 0.02, 0.035, 0.38, 0.30, 0, (i + Math.round(sy * 3)) % 3 === 0 ? am : cy, 'glow');
      }
    }
  }
});
