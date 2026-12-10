/* ======================================================================
   Kraghoul Raider Pueblo Masterwork Catalog Furniture (12 bespoke krg_* pieces):
     - Culture: 'kraghoul' (st_kraghoul, SW Labyrinth Saddle at +2,450 m,
       hybrid Kimr megafauna-hunting gear + Fellgang salvaged Ancient plate,
       welcoming escaped Dalab refugees including mpfb_giant 2.0x Giants,
       herding on Sunstep Bench and brewing spiced melon beer 'melinbru').
     - Epigraphic Law: STRICT 0% phonetic writing — Kimr tapuat square-and-cross
       labyrinth meanders, Awrog/mammoth herd pictographs, and notched tallies.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('kraghoul', { name: 'Kraghoul Pueblo', pack: null,
  influences: 'Southwestern Kimr megafauna pueblos; Fellgang salvaged Ancient bulkhead craft; Dalab Giant refugee war-hearths; Sunstep Bench melon-beer brewing',
  materials: 'Doedicurus glyptodont rosette carapace, mammoth tusk ivory and ribs, SW-Labyrinth flaked obsidian, riveted salvaged Ancient tread-plate, chaos basalt, adobe, adzed larch, tusker rawhide, ground-sloth tallow, Sunstep melons',
  palette: {
    chaosStone: 0x625a50, chaosDark: 0x3e3832, adobe: 0xb0804e, adobeDark: 0x825a34,
    obsidian: 0x18191e,
    shellRosette: 0x8a785c, carapaceDark: 0x64543e,
    ivory: 0xe6dac0, boneOld: 0xc8ba9c, hornRoot: 0x4c3724,
    salvagePlate: 0x565c62, salvageDark: 0x34383d, rustPlate: 0x6e3b26,
    larch: 0x84603c, larchDark: 0x563c24,
    hide: 0x8e6b48, hideDark: 0x5a402a, buckskin: 0xc2a47a, woolDark: 0x4a3828, woolCream: 0xd8ccb4,
    ochreRed: 0x9e3a22, kaolin: 0xeae2ce, soot: 0x26201c,
    melonRind: 0x3c5c2e, melinbruGold: 0xe49226, barleyGrain: 0xd4a644, tallow: 0xe2ce96,
    flame: 0xffa83e, ember: 0xd86622
  } });
/* END PALETTE */

const KRG_FX = {
  tapuat: function (g, cx, cy, R, colA, colB) {
    g.save();
    g.lineCap = 'square';
    g.lineWidth = Math.max(1.8, R * 0.085);
    for (let k = 1; k <= 5; k++) {
      const rr = R * (0.18 + k * 0.14);
      g.strokeStyle = k % 2 ? colA : colB;
      g.beginPath();
      g.arc(cx, cy + R * 0.06, rr, -Math.PI * 0.42, Math.PI * 1.42);
      g.stroke();
    }
    g.strokeStyle = colA;
    g.beginPath();
    g.moveTo(cx, cy - R * 0.86); g.lineTo(cx, cy + R * 0.16);
    g.moveTo(cx - R * 0.30, cy + R * 0.06); g.lineTo(cx + R * 0.30, cy + R * 0.06);
    g.stroke();
    g.restore();
  },
  sawtooth: function (g, W, y0, bh, colA, colB) {
    const step = Math.max(14, bh * 1.2);
    for (let x = 0, i = 0; x < W + step; x += step, i++) {
      g.fillStyle = i % 2 ? colB : colA;
      g.beginPath();
      g.moveTo(x, y0); g.lineTo(x + step, y0); g.lineTo(x + step * 0.5, y0 + bh);
      g.closePath(); g.fill();
    }
  }
};

/* 1. krg_melinbru_ferment_tun (FOOD role!) */
FURN({
  key: 'krg_melinbru_ferment_tun', name: 'Salvage-hooped larch melinbru melon-beer fermenting tun',
  culture: 'kraghoul', tier: 'common', type: 'storage', role: 'barrel', job: 'brewing', setting: 'both',
  rooms: ['kitchen', 'tavern', 'store', 'living', 'cottage', 'workshop', 'yard'], anchor: 'floor', clearance: { front: 0.65 },
  materials: ['stone', 'timber', 'metal', 'bone', 'food'],
  w: 1.12, d: 1.06, h: 1.14, variants: 1,
  build: function (F) {
    const cs = F.col('chaosStone'), lr = F.col('larch'), sv = F.col('salvagePlate'), iv = F.col('ivory');
    for (const sx of [-0.34, 0.34]) F.box(sx, 0, 0, 0.18, 0.16, 0.84, 0, cs, 'stone');
    F.lathe(-0.04, 0.14, -0.02, [[0.38, 0], [0.46, 0.34], [0.45, 0.72], [0.40, 0.92]], 0, lr, 'wood', { nu: 16 });
    for (const yh of [0.28, 0.58, 0.88]) {
      F.lathe(-0.04, yh, -0.02, [[0.46, 0], [0.475, 0.025], [0.46, 0.05]], 0, sv, 'metal', { nu: 16 });
    }
    F.cyl(-0.04, 1.02, -0.02, 0.36, 0.03, 0, F.col('melinbruGold'), 'food');
    /* Mammoth-bone spigot + striped Sunstep melons beside tun */
    F.rod(-0.04, 0.34, 0.42, -0.04, 0.32, 0.52, 0.026, iv, 'bone');
    for (const [mx, mz] of [[0.36, 0.32], [0.42, 0.08]]) {
      F.ell(mx, 0.14, mz, 0.12, 0.11, 0.13, 0.3, F.col('melonRind'), 'food');
    }
    F.tube([[-0.18, 1.04, 0], [-0.34, 1.12, 0.10], [-0.44, 1.10, 0.16]], 0.018, iv, 'bone', { seg: 6 });
  }
});

/* 2. krg_giant_refugee_hearth_seat */
FURN({
  key: 'krg_giant_refugee_hearth_seat', name: 'Dalab Giant refugee salvage-plate and mammoth-bone hearth throne',
  culture: 'kraghoul', tier: 'court', type: 'chair', setting: 'both',
  rooms: ['hall', 'living', 'tavern', 'barracks', 'cottage', 'court', 'yard'], anchor: 'floor', clearance: { front: 0.85 },
  materials: ['metal', 'bone', 'hide', 'rustSteel', 'obsidian'],
  w: 1.42, d: 1.18, h: 1.84, variants: 1,
  build: function (F) {
    const sv = F.col('salvagePlate'), rs = F.col('rustPlate'), iv = F.col('ivory'), bn = F.col('boneOld');
    /* Heavy 2.0x Giant-scaled salvaged bulkhead seat frame & mammoth-femur corner posts */
    for (const sx of [-0.58, 0.58]) for (const sz of [-0.46, 0.46]) {
      F.lathe(sx, 0, sz, [[0.09, 0], [0.068, 0.28], [0.085, 0.56]], 0, bn, 'bone', { nu: 10 });
    }
    F.box(0, 0.52, 0, 1.32, 0.10, 1.04, 0, sv, 'metal');
    F.pillow(0, 0.64, 0.04, 1.18, 0.14, 0.92, 0, F.col('woolDark'), 'hide', { side: 0.35, puff: 0.55 });
    for (const sx of [-0.58, 0.58]) {
      F.tube([[sx, 0.58, 0.44], [sx * 1.04, 0.88, 0.12], [sx * 0.96, 0.94, -0.44]], 0.055, iv, 'bone', { seg: 8 });
    }
    /* Riveted salvaged Ancient plate high backrest crowned at y = 1.62 with Awrog lyre horns */
    F.box(0, 0.62, -0.46, 1.24, 1.02, 0.09, 0, sv, 'metal');
    F.box(0, 1.12, -0.40, 1.04, 0.28, 0.04, 0, rs, 'rust');
    F.ell(0, 1.62, -0.40, 0.14, 0.16, 0.11, 0, F.col('kaolin'), 'bone');
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.12, 1.64, -0.40], [sx * 0.46, 1.72, -0.34], [sx * 0.58, 1.82, -0.38]], 0.038, iv, 'bone', { seg: 8 });
      F.cone(sx * 0.52, 0.96, 0.44, 0.032, 0.09, 0, F.col('obsidian'), 'obsidian');
    }
  }
});

/* 3. krg_obsidian_knapping_metate */
FURN({
  key: 'krg_obsidian_knapping_metate', name: 'SW-Labyrinth obsidian core knapping block and buckskin apron',
  culture: 'kraghoul', tier: 'common', type: 'workstation', job: 'knapping', setting: 'both',
  rooms: ['workshop', 'living', 'cottage', 'store', 'yard'], anchor: 'floor', clearance: { front: 0.75 },
  materials: ['hide', 'stone', 'obsidian', 'bone'],
  w: 1.16, d: 0.86, h: 0.54, variants: 1,
  build: function (F) {
    const bk = F.col('buckskin'), cs = F.col('chaosStone'), ob = F.col('obsidian'), iv = F.col('ivory');
    F.box(0, 0, 0, 1.12, 0.025, 0.82, 0, bk, 'hide');
    F.frustum(-0.18, 0.025, -0.06, 0.28, 0.24, 0.34, 0.2, cs, 'stone', 6);
    /* Fluted prismatic black obsidian blade-cores and mammoth-ivory pressure flakers */
    F.frustum(-0.18, 0.365, -0.06, 0.12, 0.05, 0.17, 0.4, ob, 'obsidian', 7);
    for (let i = 0; i < 4; i++) {
      F.box(0.24 + (i % 2) * 0.14, 0.03, -0.16 + i * 0.10, 0.14, 0.03, 0.05, i * 0.35, ob, 'obsidian');
    }
    F.tube([[0.12, 0.05, 0.18], [0.28, 0.08, 0.24], [0.40, 0.14, 0.20]], 0.022, iv, 'bone', { seg: 8 });
    F.ell(-0.38, 0.07, 0.22, 0.08, 0.06, 0.07, 0, F.col('chaosDark'), 'stone');
  }
});

/* 4. krg_carapace_and_scrap_weapon_rack */
FURN({
  key: 'krg_carapace_and_scrap_weapon_rack', name: 'Glyptodont-carapace pavise and obsidian macana weapon rack',
  culture: 'kraghoul', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['barracks', 'armoury', 'hall', 'living', 'guard', 'store'], anchor: 'wall', clearance: { front: 0.65 },
  materials: ['timber', 'metal', 'bone', 'obsidian'],
  w: 1.54, d: 0.46, h: 1.76, variants: 1,
  build: function (F) {
    const lr = F.col('larch'), sv = F.col('salvagePlate'), sh = F.col('shellRosette'), ob = F.col('obsidian');
    /* Back rack uprights flush to z = -0.23 */
    for (const sx of [-0.66, 0.66]) {
      F.box(sx, 0, 0, 0.10, 0.10, 0.42, 0, sv, 'metal');
      F.box(sx, 0.10, -0.17, 0.09, 1.62, 0.09, 0, lr, 'wood');
    }
    for (const sy of [0.38, 1.18, 1.62]) F.box(0, sy, -0.18, 1.48, 0.08, 0.07, 0, lr, 'wood');
    /* Central hung Doedicurus carapace shield + flanking obsidian-tooth macanas & Giant maul */
    F.ell(0, 1.12, 0.02, 0.28, 0.36, 0.09, 0, sh, 'bone');
    F.box(0, 1.16, 0.10, 0.42, 0.07, 0.03, 0, sv, 'metal');
    for (const sx of [-0.46, 0.46]) {
      F.rod(sx, 0.12, 0.06, sx, 1.54, -0.06, 0.022, lr, 'wood');
      for (let t = 0; t < 4; t++) F.box(sx, 0.88 + t * 0.15, 0.02, 0.09, 0.05, 0.02, 0, ob, 'obsidian');
    }
    F.box(0.46, 1.52, -0.06, 0.18, 0.16, 0.24, 0, sv, 'metal');
  }
});

/* 5. krg_mammoth_rib_bunk (bed!) */
FURN({
  key: 'krg_mammoth_rib_bunk', name: 'Mammoth-rib and salvaged bulkhead raider bunk',
  culture: 'kraghoul', tier: 'common', type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'living', 'barracks', 'dormitory'], anchor: 'wall', clearance: { front: 0.65 },
  materials: ['metal', 'timber', 'bone', 'hide'],
  w: 1.32, d: 2.06, h: 1.42, variants: 1,
  build: function (F) {
    const sv = F.col('salvagePlate'), lr = F.col('larch'), iv = F.col('ivory');
    /* Salvaged steel & larch bed box with back frame flush to z = -1.03 */
    F.box(0, 0, 0, 1.28, 0.30, 2.02, 0, lr, 'wood');
    F.box(0, 0.30, -0.97, 1.28, 0.72, 0.08, 0, sv, 'metal');
    /* Four arching mammoth ribs forming a protective sleeping vault */
    for (const sz of [-0.88, -0.28, 0.32, 0.88]) {
      F.tube([[-0.60, 0.30, sz], [-0.52, 1.08, sz], [0, 1.38, sz], [0.52, 1.08, sz], [0.60, 0.30, sz]], 0.034, iv, 'bone', { seg: 8 });
    }
    F.pillow(0, 0.38, 0.02, 1.18, 0.14, 1.88, 0, F.col('buckskin'), 'hide', { side: 0.4, puff: 0.4 });
    F.pillow(0, 0.46, 0.20, 1.12, 0.09, 1.36, 0, F.col('woolDark'), 'hide', { side: 0.3, puff: 0.55 });
    F.bolster(0, 0.50, -0.74, 1.02, 0.10, 0, F.col('woolCream'), 'hide');
  }
});

/* 6. krg_sunstep_barley_granary_bin (FOOD role!) */
FURN({
  key: 'krg_sunstep_barley_granary_bin', name: 'Adobe and carapace-lidded Sunstep barley granary bin',
  culture: 'kraghoul', tier: 'common', type: 'storage', role: 'bin', setting: 'indoor',
  rooms: ['store', 'kitchen', 'cottage', 'living', 'shop'], anchor: 'wall', clearance: { front: 0.65 },
  materials: ['stone', 'plaster', 'bone', 'food', 'hide'],
  w: 1.38, d: 0.74, h: 1.08, variants: 1,
  build: function (F) {
    const cs = F.col('chaosStone'), ad = F.col('adobe'), sh = F.col('shellRosette');
    /* Back wall flush to z = -0.37 */
    F.box(0, 0, 0, 1.36, 0.18, 0.72, 0, cs, 'stone');
    F.box(0, 0.18, -0.02, 1.32, 0.68, 0.68, 0, ad, 'plaster');
    F.box(-0.32, 0.84, 0, 0.54, 0.06, 0.56, 0, F.col('barleyGrain'), 'food');
    /* Hinged Doedicurus glyptodont carapace lid over right grain compartment */
    F.dome(0.32, 0.86, 0, 0.30, 0.20, 0, sh, 'bone');
    const cHd = F.css(F.col('buckskin')), cRd = F.css(F.col('ochreRed')), cOb = F.css(F.col('obsidian'));
    F.decal(0, 0.28, 0.33, 0.88, 0.44, 0, 'krg_granary_tapuat', function (g, W, H) {
      g.fillStyle = cHd; g.fillRect(0, 0, W, H);
      KRG_FX.sawtooth(g, W, 0, H * 0.18, cOb, cRd);
      KRG_FX.tapuat(g, W * 0.5, H * 0.58, H * 0.34, cOb, cRd);
    }, 'hide');
  }
});

/* 7. krg_salvage_plate_strongbox (ITEM role!) */
FURN({
  key: 'krg_salvage_plate_strongbox', name: 'Riveted Fellgang salvage-plate and rawhide strongbox',
  culture: 'kraghoul', tier: 'common', type: 'storage', role: 'strongbox', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'living', 'store', 'hall', 'dormitory', 'barracks'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['metal', 'rustSteel', 'hide', 'bone'],
  w: 1.08, d: 0.62, h: 0.64, variants: 1,
  build: function (F) {
    const sv = F.col('salvagePlate'), sd = F.col('salvageDark'), rs = F.col('rustPlate'), hd = F.col('hide');
    for (const sx of [-0.44, 0.44]) F.box(sx, 0, 0, 0.12, 0.08, 0.58, 0, sd, 'metal');
    F.box(0, 0.08, 0, 1.02, 0.44, 0.56, 0, sv, 'metal');
    F.box(0, 0.52, 0, 1.06, 0.10, 0.60, 0, rs, 'rust');
    for (const sx of [-0.32, 0.32]) F.box(sx, 0.08, 0, 0.07, 0.55, 0.61, 0, hd, 'hide');
    F.rod(-0.08, 0.46, 0.31, 0.08, 0.46, 0.31, 0.022, F.col('ivory'), 'bone');
  }
});

/* 8. krg_sloth_tallow_scrap_cresset */
FURN({
  key: 'krg_sloth_tallow_scrap_cresset', name: 'Salvaged tripod and glyptodont-cup sloth-tallow cresset',
  culture: 'kraghoul', tier: 'common', type: 'lamp', setting: 'both',
  rooms: ['hall', 'living', 'bedroom', 'cottage', 'kitchen', 'barracks', 'tavern', 'yard'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['metal', 'bone', 'food', 'emissive'],
  w: 0.58, d: 0.58, h: 1.62, variants: 1,
  build: function (F) {
    const sv = F.col('salvageDark'), sh = F.col('shellRosette');
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3;
      F.rod(Math.cos(a) * 0.25, 0, Math.sin(a) * 0.25, 0, 0.48, 0, 0.022, sv, 'metal');
    }
    F.cyl(0, 0.44, 0, 0.028, 0.92, 0, sv, 'metal');
    F.lathe(0, 1.34, 0, [[0.06, 0], [0.18, 0.08], [0.20, 0.16]], 0, sh, 'bone', { nu: 12 });
    F.cyl(0, 1.46, 0, 0.14, 0.03, 0, F.col('tallow'), 'food');
    F.cone(0, 1.49, 0, 0.055, 0.12, 0, F.col('flame'), 'glow');
    F.lamp(0, 1.54, 0, 0.75, 5);
  }
});

/* 9. krg_pelt_stretching_frame */
FURN({
  key: 'krg_pelt_stretching_frame', name: 'Peeled-larch rawhide and beast-pelt stretching frame',
  culture: 'kraghoul', tier: 'common', type: 'workstation', job: 'tanning', setting: 'both',
  rooms: ['workshop', 'store', 'living', 'yard'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'hide', 'rope', 'obsidian'],
  w: 1.48, d: 0.44, h: 1.78, variants: 1,
  build: function (F) {
    const lr = F.col('larch'), bk = F.col('buckskin'), hd = F.col('hide');
    /* Back cleats flush to z = -0.22 */
    for (const sx of [-0.64, 0.64]) {
      F.box(sx, 0, 0, 0.12, 0.08, 0.40, 0, lr, 'wood');
      F.rod(sx, 0.06, 0.12, sx, 1.74, -0.16, 0.042, lr, 'wood');
    }
    F.rod(-0.70, 1.66, -0.14, 0.70, 1.66, -0.14, 0.038, lr, 'wood');
    F.rod(-0.70, 0.24, 0.10, 0.70, 0.24, 0.10, 0.038, lr, 'wood');
    /* Stretched beast pelt laced taut inside frame + obsidian hide-scraper */
    F.beam(0, 0.34, 0.08, 0, 1.56, -0.12, 0.96, 0.025, bk, 'hide');
    for (const sx of [-0.54, 0.54]) for (let r = 0; r < 4; r++) {
      const y = 0.46 + r * 0.32, z = 0.06 - r * 0.045;
      F.rod(sx * 1.15, y, z, sx * 0.85, y, z, 0.008, hd, 'rope');
    }
    F.box(0.42, 0.08, 0.12, 0.12, 0.06, 0.08, 0.3, F.col('obsidian'), 'obsidian');
  }
});

/* 10. krg_feast_spit_cauldron (stove!) */
FURN({
  key: 'krg_feast_spit_cauldron', name: 'Chaos-basalt firepit and salvaged bulkhead feast cauldron',
  culture: 'kraghoul', tier: 'common', type: 'stove', role: 'hearth', setting: 'both',
  rooms: ['kitchen', 'living', 'cottage', 'hall', 'tavern', 'barracks', 'yard'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'metal', 'bone', 'food', 'emissive'],
  w: 1.42, d: 1.16, h: 1.38, variants: 1,
  build: function (F) {
    const cs = F.col('chaosStone'), sv = F.col('salvageDark'), iv = F.col('ivory');
    for (let i = 0; i < 10; i++) {
      const a = i * F.TAU / 10;
      F.ell(Math.cos(a) * 0.44, 0.10, Math.sin(a) * 0.44, 0.14, 0.10, 0.12, a, cs, 'stone');
    }
    F.cyl(0, 0.02, 0, 0.38, 0.05, 0, F.col('soot'), 'stone');
    F.blob(0, 0.12, 0, 0.24, 0.07, 0, F.col('ember'), 'glow');
    F.cone(0, 0.14, 0, 0.14, 0.22, 0, F.col('flame'), 'glow');
    /* Salvaged angle-iron A-frames and crossbar suspending riveted scrap cauldron */
    for (const sx of [-0.58, 0.58]) {
      F.rod(sx, 0, -0.44, sx, 1.32, 0, 0.028, sv, 'metal');
      F.rod(sx, 0, 0.44, sx, 1.32, 0, 0.028, sv, 'metal');
    }
    F.rod(-0.64, 1.32, 0, 0.64, 1.32, 0, 0.026, sv, 'metal');
    F.rod(0, 0.88, 0, 0, 1.32, 0, 0.014, sv, 'metal');
    F.lathe(0, 0.42, 0, [[0.18, 0], [0.30, 0.18], [0.28, 0.42], [0.31, 0.46]], 0, sv, 'metal', { nu: 14 });
    F.cyl(0, 0.82, 0, 0.25, 0.03, 0, F.col('melinbruGold'), 'food');
    F.tube([[0.06, 0.85, 0], [0.22, 0.96, 0.08]], 0.018, iv, 'bone', { seg: 6 });
    F.lamp(0, 0.36, 0, 0.8, 5);
  }
});

/* 11. krg_notch_watch_brazier */
FURN({
  key: 'krg_notch_watch_brazier', name: 'Perforated salvage-drum and mammoth-tusk saddle watch brazier',
  culture: 'kraghoul', tier: 'common', type: 'brazier', setting: 'both',
  rooms: ['hall', 'guard', 'barracks', 'living', 'tavern', 'yard'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['stone', 'metal', 'rustSteel', 'bone', 'emissive'],
  w: 0.84, d: 0.84, h: 1.06, variants: 1,
  build: function (F) {
    const cs = F.col('chaosDark'), sv = F.col('salvagePlate'), rs = F.col('rustPlate'), iv = F.col('ivory');
    F.frustum(0, 0, 0, 0.36, 0.30, 0.22, 0, cs, 'stone', 6);
    F.lathe(0, 0.22, 0, [[0.24, 0], [0.29, 0.28], [0.31, 0.58]], 0, rs, 'rust', { nu: 12 });
    F.cyl(0, 0.76, 0, 0.33, 0.06, 0, sv, 'metal');
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3;
      F.tube([[Math.cos(a) * 0.28, 0.72, Math.sin(a) * 0.28], [Math.cos(a) * 0.38, 0.94, Math.sin(a) * 0.38], [Math.cos(a) * 0.32, 1.04, Math.sin(a) * 0.32]], 0.026, iv, 'bone', { seg: 6 });
    }
    F.blob(0, 0.84, 0, 0.20, 0.06, 0, F.col('ember'), 'glow');
    F.cone(0, 0.86, 0, 0.11, 0.18, 0, F.col('flame'), 'glow');
    F.lamp(0, 0.96, 0, 0.8, 6);
  }
});

/* 12. krg_tapuat_shield_wall_hanging (wall art: h = 0.96 respects FURN_HEM = 1.1 m!) */
FURN({
  key: 'krg_tapuat_shield_wall_hanging', name: 'Tapuat-painted glyptodont carapace and crossed obsidian spears',
  culture: 'kraghoul', tier: 'court', type: 'art', setting: 'indoor',
  rooms: ['hall', 'living', 'bedroom', 'barracks', 'shrine', 'tavern'], anchor: 'wall', clearance: {},
  materials: ['timber', 'bone', 'obsidian', 'hide'],
  w: 1.04, d: 0.18, h: 0.96, variants: 1,
  build: function (F) {
    const lr = F.col('larch'), sh = F.col('shellRosette'), ob = F.col('obsidian');
    /* Back mounting batten flush to z = -0.09 */
    F.box(0, 0.34, -0.06, 0.64, 0.28, 0.06, 0, lr, 'wood');
    for (const sx of [-1, 1]) {
      F.rod(-sx * 0.46, 0.04, -0.02, sx * 0.46, 0.88, -0.02, 0.018, lr, 'wood');
      F.cone(sx * 0.46, 0.86, -0.02, 0.032, 0.09, 0, ob, 'obsidian');
    }
    F.ell(0, 0.48, 0.02, 0.30, 0.36, 0.06, 0, sh, 'bone');
    const cKa = F.css(F.col('kaolin')), cRd = F.css(F.col('ochreRed')), cOb = F.css(ob);
    F.decal(0, 0.24, 0.082, 0.42, 0.48, 0, 'krg_wall_shield_tapuat', function (g, W, H) {
      g.fillStyle = cKa; g.fillRect(0, 0, W, H);
      KRG_FX.tapuat(g, W * 0.5, H * 0.52, W * 0.40, cOb, cRd);
    }, 'hide');
  }
});
