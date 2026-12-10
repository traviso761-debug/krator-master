/* ======================================================================
   Warden Tribe Masterwork Catalog Furniture (16 bespoke wd_* pieces):
     - Culture: 'warden' (South Rim Cliff-Bridging Cities: Sun-Shelf,
       High-Eave, Cleft-Town, Spire-Ledge, Vent-Gallery — descended from
       the Hall of Heroes keepers).
     - Locked 3-Way Architectural & Material Synthesis:
       1. Indian rock-cut chaitya horseshoe cave portals & gavaksa blind-arch
          ochre-sandstone friezes;
       2. Mesa Verde ochre-sandstone cliff pueblos + circular kiva drums;
       3. De-Sinicized 8-sided (octagonal) covered platforms with iron-ochre
          wood-ash glazed tile or birch-tar cedar shingles, cave-madder red
          cedar columns, and verdigris hammered copper-bronze kalasha finials
          + bronze hoist sheaves traded from The Pile (Loj Nahn) Tungangs.
     - Epigraphic Law: STRICT 0% phonetic writing — Kimr tapuat square
       labyrinth meanders, geometric step-cloud / waterfall / kiva pictographs,
       and notched willow cliff-hoist tally bars only.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('warden', { name: 'Warden Tribe (South Rim)', pack: null,
  influences: 'Ajanta and Karle rock-cut chaitya portals; Mesa Verde cliff pueblos and Hall-of-Heroes circular kivas; octagonal ochre-glazed and birch-tarred cedar cliff pavilions',
  materials: 'stratified ochre sandstone, cave-madder stained cedar, low-fire iron-ochre wood-ash glazed tile, birch-tarred cedar shingle, verdigris hammered copper-bronze, Pile-traded cast bronze sheaves, jade bamboo, peeled willow, wallhemp cordage, mist-tea, saffron, moon-caps',
  palette: {
    sandstone: 0xc99660, sandstoneDark: 0x986d42, sandstonePale: 0xdec09a,
    adobe: 0xbe8954, adobeDark: 0x8e6038,
    cedarMadder: 0x923321, cedarDark: 0x5c2015, cedarWarm: 0xa84c30,
    ochreGlaze: 0xd69828, ochreDeep: 0xa66e18, birchTar: 0x26201c,
    verdigris: 0x4ca68b, bronzePatina: 0x3b846e, bronzeSheave: 0xbd883c,
    bambooJade: 0x8ba25a, bambooPale: 0xb6c082,
    reed: 0xc4a872, willowWeave: 0xb2925e, ropeHemp: 0xb89c68,
    saffronCloth: 0xe08e24, saffronCrimson: 0xb42c24, madderCloth: 0x9a3626, woadTeal: 0x2f6678, nettleCream: 0xe2d8c2,
    mistTea: 0x7ca85c, moonCap: 0xb8aa94, moonGlow: 0x7de6d6, figPurple: 0x562444, apricotGold: 0xdf922c, oliveOil: 0xb89e38,
    springWater: 0x386e74, charSoot: 0x28221e, flame: 0xffac42, ember: 0xdc6822
  } });
/* END PALETTE */

const WDN_FX = {
  /* Square-and-cross Kimr tapuat labyrinth meander (0% phonetic script) */
  tapuat: function (g, cx, cy, R, colA, colB) {
    g.save();
    g.lineCap = 'square';
    g.lineWidth = Math.max(1.6, R * 0.09);
    for (let k = 1; k <= 5; k++) {
      const rr = R * (0.18 + k * 0.145);
      g.strokeStyle = k % 2 ? colA : colB;
      g.strokeRect(cx - rr, cy - rr, rr * 2, rr * 2);
    }
    g.strokeStyle = colB;
    g.beginPath();
    g.moveTo(cx, cy - R * 0.92); g.lineTo(cx, cy + R * 0.24);
    g.moveTo(cx - R * 0.36, cy); g.lineTo(cx + R * 0.36, cy);
    g.stroke();
    g.restore();
  },
  /* Stepped Pueblo cloud-and-waterfall frieze along [y0..y0+bh] */
  stepCloudBand: function (g, W, y0, bh, colA, colB) {
    const stepW = Math.max(16, bh * 1.4);
    for (let x = 0, idx = 0; x < W + stepW; x += stepW, idx++) {
      g.fillStyle = idx % 2 ? colB : colA;
      for (let s = 0; s < 3; s++) {
        const sw = stepW * (1 - s * 0.28), sh = bh * (0.34 + s * 0.30);
        g.fillRect(x + (stepW - sw) * 0.5, y0 + bh - sh, sw, sh);
      }
    }
  },
  /* Notched willow cliff-hoist tally bar (geometric notches only, 0% letters) */
  tallyNotches: function (g, x0, x1, y0, bh, barCol, notchCol) {
    g.fillStyle = barCol;
    g.fillRect(x0, y0, x1 - x0, bh);
    g.fillStyle = notchCol;
    const step = Math.max(6, bh * 0.65);
    for (let x = x0 + step * 0.6, i = 0; x < x1 - step * 0.4; x += step, i++) {
      const nh = (i % 5 === 4) ? bh * 0.86 : bh * 0.56;
      g.fillRect(x, y0 + (bh - nh) * 0.5, Math.max(2, step * 0.34), nh);
    }
  }
};

/* 1. wd_chaitya_gavaksa_shrine_niche */
FURN({
  key: 'wd_chaitya_gavaksa_shrine_niche', name: 'Rock-cut chaitya horseshoe arch and gavaksa shrine niche',
  culture: 'warden', tier: 'court', type: 'shrine', job: 'worship', setting: 'indoor',
  rooms: ['shrine', 'hall', 'living', 'cottage', 'audience'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['stone', 'timber', 'ceramic', 'bronze', 'emissive'],
  w: 1.38, d: 0.62, h: 1.98, variants: 1,
  build: function (F) {
    const sd = F.col('sandstone'), sdd = F.col('sandstoneDark'), cd = F.col('cedarMadder');
    const vd = F.col('verdigris'), og = F.col('ochreGlaze');
    /* Stepped sandstone plinth and rock-cut back wall flush to z = -0.31 */
    F.box(0, 0, -0.01, 1.36, 0.22, 0.58, 0, sdd, 'stone');
    F.box(0, 0.22, -0.19, 1.32, 1.48, 0.24, 0, sd, 'stone');
    for (const sx of [-0.52, 0.52]) {
      F.lathe(sx, 0.22, 0.04, [[0.09, 0], [0.075, 0.18], [0.07, 0.96], [0.095, 1.12]], 0, cd, 'wood', { nu: 8 });
      /* Gavaksa blind-arch sandstone side reliefs */
      F.box(sx, 0.62, -0.05, 0.22, 0.54, 0.06, 0, sdd, 'stone');
    }
    /* Sculpted chaitya pointed horseshoe arch rib curving over central sanctum */
    const archPts = [];
    for (let i = 0; i <= 10; i++) {
      const a = -0.22 * Math.PI + (1.44 * Math.PI * i) / 10;
      archPts.push([Math.cos(a) * 0.42, 1.16 + Math.sin(a) * 0.42, 0.08]);
    }
    F.tube(archPts, 0.048, sd, 'stone', { seg: 10 });
    /* Swept ochre-glazed eave cap and verdigris kalasha finial within wall depth */
    F.hipRoof(0, 1.68, 0, 1.36, 0.16, 0.58, 0, og, 'ceramic');
    F.lathe(0, 1.84, 0, [[0.08, 0], [0.11, 0.05], [0.04, 0.11], [0.01, 0.14]], 0, vd, 'bronze', { nu: 12 });
    /* Cedar-incense brazier bowl and glowing votive flame inside niche */
    F.lathe(0, 0.22, 0.06, [[0.10, 0], [0.15, 0.10], [0.13, 0.16]], 0, vd, 'bronze', { nu: 12 });
    F.blob(0, 0.40, 0.06, 0.07, 0.04, 0, F.col('ember'), 'glow');
    F.cone(0, 0.42, 0.06, 0.04, 0.09, 0, F.col('flame'), 'glow');
    const cSd = F.css(F.col('sandstonePale')), cMd = F.css(cd), cVd = F.css(vd);
    F.decal(0, 0.56, -0.065, 0.54, 0.54, 0, 'wd_chaitya_tapuat', function (g, W, H) {
      g.fillStyle = cSd; g.fillRect(0, 0, W, H);
      WDN_FX.tapuat(g, W * 0.5, H * 0.52, Math.min(W, H) * 0.42, cMd, cVd);
    }, 'stone');
    F.lamp(0, 0.52, 0.14, 0.75, 5);
  }
});

/* 2. wd_octagon_council_bench */
FURN({
  key: 'wd_octagon_council_bench', name: 'Cave-madder cedar octagonal-faceted council bench',
  culture: 'warden', tier: 'common', type: 'bench', setting: 'both',
  rooms: ['hall', 'audience', 'living', 'cottage', 'tavern', 'yard'], anchor: 'floor', clearance: { front: 0.55 },
  materials: ['timber', 'stone', 'cloth', 'bronze'],
  w: 1.56, d: 0.56, h: 0.52, variants: 2, variantNames: ['saffron tapuat pad', 'woad-and-madder pad'],
  build: function (F) {
    const v = F.variant | 0;
    const cd = F.col('cedarMadder'), cdd = F.col('cedarDark'), sd = F.col('sandstone');
    for (const sx of [-0.62, 0, 0.62]) for (const sz of [-0.18, 0.18]) {
      F.lathe(sx, 0, sz, [[0.052, 0], [0.038, 0.16], [0.046, 0.36], [0.055, 0.42]], 0, cd, 'wood', { nu: 8 });
    }
    F.box(0, 0.16, 0, 1.36, 0.045, 0.32, 0, cdd, 'wood');
    F.box(0, 0.42, 0, 1.52, 0.055, 0.52, 0, cd, 'wood');
    F.box(0, 0.36, 0.22, 1.38, 0.055, 0.03, 0, sd, 'stone');
    F.pillow(0, 0.495, 0, 1.38, 0.05, 0.44, 0, F.col(v ? 'woadTeal' : 'saffronCloth'), 'cloth', { side: 0.45, puff: 0.3 });
    for (const sx of [-0.72, 0.72]) F.cyl(sx, 0.475, 0, 0.025, 0.02, 0, F.col('verdigris'), 'bronze');
  }
});

/* 3. wd_mist_tea_low_table */
FURN({
  key: 'wd_mist_tea_low_table', name: 'Octagonal madder-cedar mist-tea table and bamboo whisk set',
  culture: 'warden', tier: 'common', type: 'table', role: 'low_table', setting: 'indoor',
  rooms: ['hall', 'living', 'cottage', 'tavern', 'study'], anchor: 'floor', clearance: { front: 0.55, back: 0.55, left: 0.55, right: 0.55 },
  materials: ['timber', 'ceramic', 'bamboo', 'bronze', 'food'],
  w: 1.08, d: 1.08, h: 0.56, variants: 1,
  build: function (F) {
    const cd = F.col('cedarMadder'), cdd = F.col('cedarDark'), og = F.col('ochreGlaze');
    /* 8-sided grounded pedestal ring, 8 carved cedar legs standing at y = 0, and octagonal tabletop */
    F.frustum(0, 0.06, 0, 0.38, 0.38, 0.04, 0, cdd, 'wood', 8);
    for (let i = 0; i < 8; i++) {
      const a = (i + 0.5) * F.TAU / 8;
      F.box(Math.cos(a) * 0.38, 0, Math.sin(a) * 0.38, 0.06, 0.38, 0.06, -a, cd, 'wood');
    }
    F.frustum(0, 0.38, 0, 0.50, 0.52, 0.06, 0, cd, 'wood', 8);
    F.frustum(0, 0.435, 0, 0.38, 0.38, 0.015, 0, og, 'ceramic', 8);
    /* Octagonal ochre-glazed mist-tea pot, jade-bamboo whisk, and three teacups */
    F.lathe(-0.08, 0.45, -0.04, [[0.055, 0], [0.082, 0.05], [0.072, 0.09], [0.045, 0.11]], 0, og, 'ceramic', { nu: 8 });
    F.cyl(0.10, 0.45, -0.06, 0.028, 0.085, 0, F.col('bambooJade'), 'bamboo');
    for (let k = 0; k < 3; k++) {
      const a = k * 2.0 + 0.4, cx = Math.cos(a) * 0.21 + 0.04, cz = Math.sin(a) * 0.21 + 0.04;
      F.lathe(cx, 0.45, cz, [[0.026, 0], [0.040, 0.042], [0.038, 0.048]], 0, og, 'ceramic', { nu: 8 });
      F.cyl(cx, 0.485, cz, 0.032, 0.008, 0, F.col('mistTea'), 'food');
    }
    F.cyl(-0.08, 0.555, -0.04, 0.018, 0.015, 0, F.col('verdigris'), 'bronze');
  }
});

/* 4. wd_ochre_glazed_brazier */
FURN({
  key: 'wd_ochre_glazed_brazier', name: 'Octagonal iron-ochre wood-ash glazed drum brazier',
  culture: 'warden', tier: 'common', type: 'brazier', role: 'hearth', setting: 'both',
  rooms: ['hall', 'living', 'cottage', 'kitchen', 'shrine', 'tavern', 'yard'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'ceramic', 'bronze', 'stone', 'emissive'],
  w: 0.78, d: 0.78, h: 0.64, variants: 1,
  build: function (F) {
    const cd = F.col('cedarDark'), og = F.col('ochreGlaze'), vd = F.col('verdigris');
    for (let i = 0; i < 4; i++) {
      const a = i * F.TAU / 4 + Math.PI / 4;
      F.box(Math.cos(a) * 0.26, 0, Math.sin(a) * 0.26, 0.11, 0.12, 0.11, -a, cd, 'wood');
    }
    F.lathe(0, 0.10, 0, [[0.26, 0], [0.36, 0.16], [0.37, 0.34], [0.32, 0.44]], 0, og, 'ceramic', { nu: 8 });
    F.lathe(0, 0.50, 0, [[0.33, 0], [0.36, 0.06], [0.29, 0.08]], 0, vd, 'bronze', { nu: 8 });
    F.cyl(0, 0.52, 0, 0.26, 0.03, 0, F.col('charSoot'), 'stone');
    F.blob(0, 0.57, 0, 0.17, 0.05, 0, F.col('ember'), 'glow');
    F.cone(0, 0.58, 0, 0.09, 0.06, 0, F.col('flame'), 'glow');
    F.lamp(0, 0.62, 0, 0.75, 5);
  }
});

/* 5. wd_wallhemp_coil_rack */
FURN({
  key: 'wd_wallhemp_coil_rack', name: 'Wallhemp cliff-cable coil and Tungang bronze sheave rack',
  culture: 'warden', tier: 'common', type: 'rack', job: 'ropemaking', setting: 'both',
  rooms: ['workshop', 'store', 'hall', 'yard'], anchor: 'wall', clearance: { front: 0.65 },
  materials: ['timber', 'rope', 'bronze'],
  w: 1.44, d: 0.44, h: 1.66, variants: 1,
  build: function (F) {
    const cd = F.col('cedarMadder'), cdd = F.col('cedarDark'), rp = F.col('ropeHemp'), br = F.col('bronzeSheave');
    /* Back rail frame flush to z = -0.22 */
    for (const sx of [-0.62, 0.62]) {
      F.box(sx, 0, 0, 0.10, 0.08, 0.40, 0, cdd, 'wood');
      F.box(sx, 0.08, -0.16, 0.09, 1.56, 0.09, 0, cd, 'wood');
    }
    for (const sy of [0.52, 1.08, 1.52]) F.box(0, sy, -0.17, 1.38, 0.08, 0.07, 0, cd, 'wood');
    /* Hung coils of wallhemp cordage and grooved Pile-traded bronze hoist sheaves */
    for (const sx of [-0.38, 0, 0.38]) {
      F.rod(sx, 1.12, -0.16, sx, 1.16, 0.12, 0.022, cdd, 'wood');
      const coilPts = [];
      for (let i = 0; i <= 16; i++) {
        const a = (i / 16) * F.TAU;
        coilPts.push([sx + Math.cos(a) * 0.14, 0.98 + Math.sin(a) * 0.18, 0.03]);
      }
      F.tube(coilPts, 0.034, rp, 'rope', { seg: 8 });
      F.rod(sx, 0.56, -0.16, sx, 0.58, 0.10, 0.020, cdd, 'wood');
      F.lathe(sx, 0.46, 0.02, [[0.09, 0], [0.095, 0.03], [0.075, 0.05], [0.095, 0.07]], Math.PI * 0.5, br, 'bronze', { nu: 14 });
    }
  }
});

/* 6. wd_moon_cap_cave_cultivation_trough (FOOD role!) */
FURN({
  key: 'wd_moon_cap_cave_cultivation_trough', name: 'Rock-cut damp-earth cave moon-cap mushroom trough',
  culture: 'warden', tier: 'common', type: 'storage', role: 'store', job: 'fungiculture', setting: 'indoor',
  rooms: ['kitchen', 'store', 'workshop', 'cottage', 'living'], anchor: 'floor', clearance: { front: 0.65 },
  materials: ['stone', 'timber', 'food', 'emissive'],
  w: 1.48, d: 0.72, h: 0.74, variants: 1,
  build: function (F) {
    const sd = F.col('sandstoneDark'), cd = F.col('cedarMadder'), mc = F.col('moonCap'), mg = F.col('moonGlow');
    for (const sx of [-0.62, 0.62]) F.box(sx, 0, 0, 0.16, 0.24, 0.66, 0, sd, 'stone');
    F.box(0, 0.24, 0, 1.46, 0.26, 0.70, 0, cd, 'wood');
    F.box(0, 0.46, 0, 1.36, 0.05, 0.60, 0, F.col('charSoot'), 'food');
    /* Clusters of sculpted cave moon-caps with pale luminescent gill rims */
    const spots = [[-0.48, -0.12, 1.0], [-0.26, 0.10, 0.82], [-0.04, -0.06, 1.12], [0.22, 0.12, 0.90], [0.46, -0.08, 1.05], [0.10, -0.16, 0.75]];
    for (let i = 0; i < spots.length; i++) {
      const x = spots[i][0], z = spots[i][1], s = spots[i][2];
      F.cyl(x, 0.50, z, 0.022 * s, 0.12 * s, 0, mc, 'food');
      F.lathe(x, 0.60 + 0.02 * s, z, [[0.02, 0], [0.095 * s, 0.02], [0.08 * s, 0.065 * s], [0.015, 0.095 * s]], 0, mc, 'food', { nu: 12 });
      F.cyl(x, 0.61 + 0.02 * s, z, 0.092 * s, 0.010, 0, mg, 'glow');
    }
  }
});

/* 7. wd_saffron_drying_silk_frame */
FURN({
  key: 'wd_saffron_drying_silk_frame', name: 'Tiered jade-bamboo and mulberry-silk saffron drying rack',
  culture: 'warden', tier: 'common', type: 'workstation', job: 'farming', setting: 'both',
  rooms: ['workshop', 'kitchen', 'store', 'yard'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['bamboo', 'cloth', 'food', 'rope'],
  w: 1.32, d: 0.74, h: 1.46, variants: 1,
  build: function (F) {
    const bm = F.col('bambooJade'), bp = F.col('bambooPale'), sl = F.col('nettleCream'), sf = F.col('saffronCrimson');
    for (const sx of [-0.58, 0.58]) for (const sz of [-0.30, 0.30]) {
      F.cyl(sx, 0, sz, 0.028, 1.44, 0, bm, 'bamboo');
    }
    for (const sy of [0.38, 0.84, 1.28]) {
      F.box(0, sy, -0.30, 1.22, 0.035, 0.035, 0, bp, 'bamboo');
      F.box(0, sy, 0.30, 1.22, 0.035, 0.035, 0, bp, 'bamboo');
      F.box(-0.58, sy, 0, 0.035, 0.035, 0.64, 0, bp, 'bamboo');
      F.box(0.58, sy, 0, 0.035, 0.035, 0.64, 0, bp, 'bamboo');
      F.box(0, sy + 0.012, 0, 1.12, 0.014, 0.56, 0, sl, 'cloth');
      /* Crimson-and-gold Vale saffron stigma heaps spread across silk trays */
      for (const hx of [-0.34, 0, 0.34]) {
        F.dome(hx, sy + 0.024, (sy > 0.8 ? 0.04 : -0.04), 0.14, 0.055, 0, sf, 'food');
      }
    }
    for (const sx of [-0.58, 0.58]) F.cyl(sx, 0.83, 0.30, 0.036, 0.04, 0, F.col('ropeHemp'), 'rope');
  }
});

/* 8. wd_carved_cedar_sleeping_alcove_bed */
FURN({
  key: 'wd_carved_cedar_sleeping_alcove_bed', name: 'Cave-madder cedar and gavaksa-carved cliff alcove bed',
  culture: 'warden', tier: 'common', type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'living', 'dormitory', 'barracks'], anchor: 'wall', clearance: { front: 0.7, left: 0.35, right: 0.35 },
  materials: ['timber', 'stone', 'cloth', 'ceramic', 'bronze'],
  w: 1.46, d: 2.08, h: 1.88, variants: 2, variantNames: ['saffron cliff-quilt', 'woad-and-madder quilt'],
  build: function (F) {
    const v = F.variant | 0;
    const cd = F.col('cedarMadder'), cdd = F.col('cedarDark'), sd = F.col('sandstone'), og = F.col('ochreGlaze');
    /* Draught-tight cedar box base, back wall panel at z = -1.04, and 4 corner posts */
    F.box(0, 0, 0, 1.42, 0.34, 2.04, 0, cdd, 'wood');
    F.box(0, 0.34, -0.99, 1.42, 1.32, 0.08, 0, cd, 'wood');
    for (const sx of [-0.67, 0.67]) for (const sz of [-0.98, 0.98]) {
      F.box(sx, 0.34, sz, 0.08, 1.32, 0.08, 0, cd, 'wood');
    }
    /* Carved sandstone headboard frieze and swept ochre-tile canopy brow */
    F.box(0, 0.88, -0.94, 1.24, 0.36, 0.04, 0, sd, 'stone');
    F.hipRoof(0, 1.66, 0, 1.46, 0.20, 2.08, 0, og, 'ceramic');
    F.cyl(0, 1.84, 0, 0.04, 0.04, 0, F.col('verdigris'), 'bronze');
    /* Cairn-nettle mattress, saffron/woad quilt, and head bolster */
    F.pillow(0, 0.42, 0.02, 1.28, 0.16, 1.88, 0, F.col('nettleCream'), 'cloth', { side: 0.45, puff: 0.35 });
    F.pillow(0, 0.50, 0.22, 1.24, 0.09, 1.38, 0, F.col(v ? 'woadTeal' : 'saffronCloth'), 'cloth', { side: 0.35, puff: 0.4 });
    F.bolster(0, 0.54, -0.74, 1.12, 0.10, 0, F.col('madderCloth'), 'cloth');
  }
});

/* 9. wd_spring_cistern_dipper_stand */
FURN({
  key: 'wd_spring_cistern_dipper_stand', name: 'Bedding-plane spring-seep cistern basin and bamboo dipper',
  culture: 'warden', tier: 'common', type: 'vessel', setting: 'both',
  rooms: ['kitchen', 'living', 'hall', 'cottage', 'bath', 'yard'], anchor: 'wall', clearance: { front: 0.65 },
  materials: ['stone', 'bronze', 'glass', 'bamboo', 'timber'],
  w: 0.98, d: 0.64, h: 1.36, variants: 1,
  build: function (F) {
    const sd = F.col('sandstone'), sdd = F.col('sandstoneDark'), vd = F.col('verdigris'), cd = F.col('cedarMadder');
    /* Back seep-stone slab flush to z = -0.32 and carved octagonal catch-basin */
    F.box(0, 0, -0.25, 0.92, 1.34, 0.14, 0, sdd, 'stone');
    F.frustum(0, 0, 0.03, 0.24, 0.27, 0.72, 0, sd, 'stone', 8);
    F.frustum(0, 0.68, 0.03, 0.23, 0.23, 0.04, 0, F.col('springWater'), 'glass', 8);
    /* Verdigris bronze seep-lion/kalasha spout and racked jade-bamboo dipper */
    F.rod(0, 1.02, -0.18, 0, 0.96, 0.04, 0.032, vd, 'bronze');
    F.box(0, 1.24, -0.20, 0.86, 0.08, 0.18, 0, cd, 'wood');
    F.rod(0.24, 0.74, 0.10, -0.18, 0.84, 0.14, 0.014, F.col('bambooJade'), 'bamboo');
    F.cyl(0.25, 0.72, 0.10, 0.050, 0.08, 0, F.col('bambooPale'), 'bamboo');
  }
});

/* 10. wd_kiva_civic_hero_memorial_plaque (wall art: h = 0.92 respects FURN_HEM = 1.1 m!) */
FURN({
  key: 'wd_kiva_civic_hero_memorial_plaque', name: 'Hall-of-Heroes circular kiva civic memorial plaque',
  culture: 'warden', tier: 'court', type: 'art', setting: 'indoor',
  rooms: ['hall', 'shrine', 'audience', 'living', 'study'], anchor: 'wall', clearance: {},
  materials: ['stone', 'timber', 'bronze'],
  w: 0.92, d: 0.14, h: 0.92, variants: 1,
  build: function (F) {
    const cd = F.col('cedarMadder'), sd = F.col('sandstone'), vd = F.col('verdigris');
    /* Back mounting ring flush to z = -0.07, stepped XY frame inside d = 0.14 */
    F.box(0, 0.08, -0.04, 0.76, 0.76, 0.06, 0, cd, 'wood');
    F.box(0, 0.14, 0.00, 0.90, 0.64, 0.05, 0, sd, 'stone');
    F.box(0, 0.01, 0.00, 0.64, 0.90, 0.05, 0, sd, 'stone');
    const cSp = F.css(F.col('sandstonePale')), cMd = F.css(cd), cVd = F.css(vd), cOg = F.css(F.col('ochreGlaze'));
    F.decal(0, 0.14, 0.032, 0.64, 0.64, 0, 'wd_kiva_hero_plaque', function (g, W, H) {
      g.fillStyle = cSp; g.fillRect(0, 0, W, H);
      WDN_FX.stepCloudBand(g, W, H * 0.06, H * 0.16, cMd, cOg);
      WDN_FX.tapuat(g, W * 0.5, H * 0.56, W * 0.32, cMd, cVd);
      WDN_FX.tallyNotches(g, W * 0.12, W * 0.88, H * 0.84, H * 0.10, cMd, cSp);
    }, 'stone');
    for (const sx of [-0.36, 0.36]) for (const sy of [0.10, 0.82]) {
      F.ball(sx, sy, 0.04, 0.024, vd, 'bronze');
    }
  }
});

/* 11. wd_willow_hoist_pannier_chest (ITEM role!) */
FURN({
  key: 'wd_willow_hoist_pannier_chest', name: 'Peeled-willow and madder-cedar cliff-hoist pannier chest',
  culture: 'warden', tier: 'common', type: 'storage', role: 'chest', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'living', 'store', 'hall', 'dormitory'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['wicker', 'timber', 'bronze', 'rope'],
  w: 1.12, d: 0.64, h: 0.68, variants: 1,
  build: function (F) {
    const wl = F.col('willowWeave'), cd = F.col('cedarMadder'), vd = F.col('verdigris'), rp = F.col('ropeHemp');
    for (const sx of [-0.46, 0.46]) F.box(sx, 0, 0, 0.10, 0.08, 0.58, 0, cd, 'wood');
    F.box(0, 0.08, 0, 1.06, 0.48, 0.58, 0, wl, 'wicker');
    for (const sx of [-0.50, 0, 0.50]) F.box(sx, 0.08, 0, 0.06, 0.50, 0.60, 0, cd, 'wood');
    F.box(0, 0.56, 0, 1.10, 0.10, 0.62, 0, cd, 'wood');
    /* Bronze hoist hasp and wallhemp lifting beckets on both ends */
    F.box(0, 0.42, 0.30, 0.12, 0.18, 0.03, 0, vd, 'bronze');
    for (const sx of [-0.55, 0.55]) {
      F.tube([[sx, 0.38, -0.14], [sx * 1.03, 0.48, 0], [sx, 0.38, 0.14]], 0.018, rp, 'rope', { seg: 6 });
    }
  }
});

/* 12. wd_olive_oil_amphora_rack (FOOD role!) */
FURN({
  key: 'wd_olive_oil_amphora_rack', name: 'Bench whorl-olive oil and cliff-honey amphora cradle',
  culture: 'warden', tier: 'common', type: 'storage', role: 'larder', setting: 'indoor',
  rooms: ['kitchen', 'store', 'cottage', 'living', 'tavern', 'shop'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'terracotta', 'ceramic', 'food'],
  w: 1.34, d: 0.52, h: 1.18, variants: 1,
  build: function (F) {
    const cd = F.col('cedarMadder'), cdd = F.col('cedarDark'), ad = F.col('adobe'), og = F.col('ochreGlaze');
    /* Back framing flush to z = -0.26 */
    F.box(0, 0, -0.21, 1.30, 1.14, 0.08, 0, cdd, 'wood');
    for (const sx of [-0.61, 0.61]) F.box(sx, 0, 0, 0.08, 0.82, 0.48, 0, cd, 'wood');
    F.box(0, 0.24, 0.04, 1.26, 0.06, 0.38, 0, cd, 'wood');
    F.box(0, 0.68, 0.04, 1.26, 0.06, 0.38, 0, cd, 'wood');
    for (let i = 0; i < 4; i++) {
      const x = -0.42 + i * 0.28;
      F.lathe(x, 0.28, 0.04, [[0.065, 0], [0.125, 0.18], [0.13, 0.44], [0.065, 0.64], [0.085, 0.74]], 0, i % 2 ? og : ad, i % 2 ? 'ceramic' : 'terracotta', { nu: 14 });
      F.cyl(x, 1.02, 0.04, 0.062, 0.05, 0, F.col('oliveOil'), 'food');
    }
  }
});

/* 13. wd_bamboo_wind_screen */
FURN({
  key: 'wd_bamboo_wind_screen', name: 'Three-leaf jade-bamboo and tapuat-silk cliff draft screen',
  culture: 'warden', tier: 'common', type: 'screen', setting: 'indoor',
  rooms: ['hall', 'living', 'bedroom', 'study', 'tavern', 'shrine'], anchor: 'floor', clearance: { front: 0.3, back: 0.3 },
  materials: ['bamboo', 'timber', 'cloth', 'bronze'],
  w: 1.68, d: 0.34, h: 1.76, variants: 1,
  build: function (F) {
    const bm = F.col('bambooJade'), cd = F.col('cedarMadder'), sl = F.col('nettleCream');
    const leaves = [[-0.54, 0.06, 0.20], [0, -0.04, 0], [0.54, 0.06, -0.20]];
    const cSl = F.css(sl), cMd = F.css(cd), cOg = F.css(F.col('ochreGlaze'));
    for (let i = 0; i < 3; i++) {
      const lx = leaves[i][0], lz = leaves[i][1], ry = leaves[i][2];
      F.box(lx, 0.06, lz, 0.54, 1.66, 0.045, ry, cd, 'wood');
      F.box(lx, 0.14, lz, 0.44, 1.48, 0.052, ry, bm, 'bamboo');
      F.decal(lx, 0.46, lz + 0.032, 0.38, 0.88, ry, 'wd_screen_leaf_' + i, function (g, W, H) {
        g.fillStyle = cSl; g.fillRect(0, 0, W, H);
        WDN_FX.stepCloudBand(g, W, H * 0.08, H * 0.14, cMd, cOg);
        WDN_FX.tapuat(g, W * 0.5, H * 0.56, W * 0.36, cMd, cOg);
      }, 'cloth');
    }
    for (const sx of [-0.76, 0, 0.76]) F.box(sx, 0, 0, 0.10, 0.06, 0.32, 0, cd, 'wood');
    for (const hx of [-0.27, 0.27]) F.cyl(hx, 0.88, 0.01, 0.018, 0.12, 0, F.col('verdigris'), 'bronze');
  }
});

/* 14. wd_verdigris_kalasha_lamp_post */
FURN({
  key: 'wd_verdigris_kalasha_lamp_post', name: 'Octagonal ochre-roofed cedar and verdigris kalasha lamp post',
  culture: 'warden', tier: 'court', type: 'lamp', setting: 'both',
  rooms: ['hall', 'living', 'bedroom', 'shrine', 'study', 'cottage', 'tavern', 'yard'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['stone', 'timber', 'ceramic', 'bronze', 'emissive'],
  w: 0.62, d: 0.62, h: 1.92, variants: 1,
  build: function (F) {
    const sd = F.col('sandstone'), cd = F.col('cedarMadder'), og = F.col('ochreGlaze'), vd = F.col('verdigris');
    F.frustum(0, 0, 0, 0.28, 0.22, 0.22, 0, sd, 'stone', 8);
    F.lathe(0, 0.22, 0, [[0.085, 0], [0.062, 0.34], [0.058, 0.96], [0.095, 1.12]], 0, cd, 'wood', { nu: 8 });
    /* Octagonal pierced bronze lantern cage, ochre-glazed swept cap, and verdigris kalasha */
    F.frustum(0, 1.34, 0, 0.18, 0.20, 0.26, 0, vd, 'bronze', 8);
    F.cyl(0, 1.38, 0, 0.11, 0.18, 0, F.col('flame'), 'glow');
    F.frustum(0, 1.60, 0, 0.29, 0.08, 0.18, 0, og, 'ceramic', 8);
    F.lathe(0, 1.78, 0, [[0.045, 0], [0.065, 0.05], [0.02, 0.11], [0.006, 0.14]], 0, vd, 'bronze', { nu: 12 });
    F.lamp(0, 1.48, 0, 0.85, 6);
  }
});

/* 15. wd_fig_apricot_drying_tray */
FURN({
  key: 'wd_fig_apricot_drying_tray', name: 'Bench fig, apricot, and emmer sun-drying counter tray',
  culture: 'warden', tier: 'common', type: 'counter', setting: 'both',
  rooms: ['kitchen', 'shop', 'tavern', 'store', 'workshop', 'yard'], anchor: 'floor', clearance: { front: 0.75, back: 0.6 },
  materials: ['timber', 'wicker', 'bamboo', 'food'],
  w: 1.64, d: 0.76, h: 0.92, variants: 1,
  build: function (F) {
    const cd = F.col('cedarMadder'), wl = F.col('willowWeave'), bm = F.col('bambooJade');
    for (const sx of [-0.72, 0.72]) for (const sz of [-0.30, 0.30]) {
      F.box(sx, 0, sz, 0.08, 0.80, 0.08, 0, cd, 'wood');
    }
    F.box(0, 0.24, 0, 1.50, 0.04, 0.64, 0, bm, 'bamboo');
    F.box(0, 0.80, 0, 1.62, 0.06, 0.74, 0, cd, 'wood');
    for (let t = 0; t < 3; t++) {
      const tx = -0.50 + t * 0.50;
      F.box(tx, 0.86, 0, 0.44, 0.04, 0.62, 0, wl, 'wicker');
      const col = F.col(t === 0 ? 'figPurple' : (t === 1 ? 'apricotGold' : 'oliveOil'));
      for (let r = -1; r <= 1; r++) for (let c = -1; c <= 1; c++) {
        F.ell(tx + c * 0.11, 0.90, r * 0.16, 0.048, 0.028, 0.048, 0, col, 'food');
      }
    }
  }
});

/* 16. wd_ladders_and_grapnel_rack */
FURN({
  key: 'wd_ladders_and_grapnel_rack', name: 'Jade-bamboo cliff-scaling ladders and bronze grapnel rack',
  culture: 'warden', tier: 'common', type: 'ladder', setting: 'both',
  rooms: ['hall', 'workshop', 'store', 'barracks', 'guard', 'yard'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['bamboo', 'timber', 'bronze', 'rope'],
  w: 1.28, d: 0.38, h: 2.16, variants: 1,
  build: function (F) {
    const bm = F.col('bambooJade'), cd = F.col('cedarMadder'), vd = F.col('verdigris'), rp = F.col('ropeHemp');
    /* Back cleats flush to z = -0.19 */
    for (const sy of [0.36, 1.18, 1.88]) F.box(0, sy, -0.15, 1.22, 0.08, 0.08, 0, cd, 'wood');
    /* Twin jade-bamboo cliff scaling ladders racked side-by-side */
    for (const lx of [-0.34, 0.20]) {
      for (const sx of [-0.15, 0.15]) F.rod(lx + sx, 0, 0.10, lx + sx, 2.14, -0.10, 0.024, bm, 'bamboo');
      for (let r = 0; r < 6; r++) {
        const t = (r + 0.6) / 6.4, ry = t * 2.14, rz = 0.10 - t * 0.20;
        F.rod(lx - 0.15, ry, rz, lx + 0.15, ry, rz, 0.016, bm, 'bamboo');
      }
    }
    /* Three-prong bronze cliff grapnel and coiled belay cord on right peg */
    F.rod(0.50, 1.54, -0.15, 0.50, 1.54, 0.12, 0.020, cd, 'wood');
    F.rod(0.50, 1.18, 0.04, 0.50, 1.54, 0.04, 0.015, vd, 'bronze');
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3;
      F.tube([[0.50, 1.18, 0.04], [0.50 + Math.cos(a) * 0.10, 1.14, 0.04 + Math.sin(a) * 0.10], [0.50 + Math.cos(a) * 0.12, 1.24, 0.04 + Math.sin(a) * 0.12]], 0.012, vd, 'bronze', { seg: 6 });
    }
    F.cyl(0.50, 0.72, 0.02, 0.10, 0.08, Math.PI * 0.5, rp, 'rope');
  }
});
