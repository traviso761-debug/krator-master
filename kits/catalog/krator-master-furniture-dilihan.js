/* ======================================================================
   Dilihan Province (Autonomous Veterans' Council — Iziz-by-Letter)
   Masterwork Catalog Furniture — 14 bespoke pieces:
     1. dil_zeer_evaporative_jar_stand         (FOOD role: 'cold')
     2. dil_oxblood_brick_jali_screen
     3. dil_veterans_sidkin_council_chair
     4. dil_aidol_clockwork_assay_bench
     5. dil_salpan_potash_sample_cabinet       (ITEM role: 'cabinet')
     6. dil_cut_hyperbamboo_melon_rack         (FOOD role: 'larder')
     7. dil_hyperbamboo_charpoy_daybed
     8. dil_oxblood_brick_chulha_hearth
     9. dil_council_bilingual_charter_table
    10. dil_veteran_campaign_bench
    11. dil_salpan_customs_weigh_counter
    12. dil_iziz_by_letter_scribe_desk
    13. dil_pierced_terracotta_jali_lamp
    14. dil_legion_standard_memorial_shrine
   Influences: 1/4 Jamtokku fired red/oxblood brick + 3/4 Iziz Vernacular
   (#F2ECE1 warm render & #e07a2a Imperial Orange), perforated terracotta
   jali screens, porous zeer cooling jars, Salpan Dellu #1 potash pans,
   seized Aidol Republican clockwork benches, and Cut hyperbamboo &
   quantized measuremelons.
   HARD LAWS:
     - Grounded at y = 0, +Z front, wall pieces flush to z = -d/2.
     - 0% English on decals (bilingual Izani monumental straight-stroke
       capitals with Roman interpuncts + rounded Jamtokku strokes).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('dilihan', { name: 'Dilihan Province', pack: null,
  influences: '1/4 Jamtokku fired oxblood brick + 3/4 Iziz Vernacular, perforated jali screens, evaporative zeer coolers, Salpan Dellu potash works, seized Aidol clockwork, Cut hyperbamboo',
  materials: 'fired oxblood & red Jamtokku brick, warm Iziz limewash (#F2ECE1), Imperial Orange (#e07a2a) render & textiles, seasoned teak, green Cut hyperbamboo, porous unglazed terracotta, calamine brass, crystalline potash salt',
  palette: {
    renderWarm: 0xf2ece1, renderShade: 0xd6cbb8, oxbloodBrick: 0x7d2c22, redBrick: 0xa2422e,
    izizOrange: 0xe07a2a, orangeDeep: 0xb85818, teak: 0x5f3a22, teakDark: 0x3e2414,
    hyperbamboo: 0x5c8244, bambooNode: 0x7a9c56, melonRind: 0x4c7838, melonGold: 0xe49434,
    terracottaZeer: 0xba5e3c, wetLinen: 0xe4decb, potashWhite: 0xeeeae0, slateDark: 0x30343a,
    brass: 0xd4a43e, copper: 0xc26838, steel: 0x788088, hempCord: 0xb69a68,
    emberGlow: 0xe86e24, lampGlow: 0xffc262
  } });
/* END PALETTE */

/* Bilingual Dilihan plaque painter: upper Izani straight strokes + lower rounded Jamtokku loops (0% English). */
function dilFurn_paintBilingualTablet(bgCss, orangeCss, chalkCss, brassCss) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    ctx.strokeStyle = brassCss;
    ctx.lineWidth = Math.max(2, Math.min(W, H) * 0.05);
    ctx.strokeRect(4, 4, W - 8, H - 8);
    /* Upper register: monumental straight-stroke Izani capitals + interpuncts + Sun-Orb */
    const ch1 = Math.max(7, H * 0.19), y1 = H * 0.31, step1 = ch1 * 0.92;
    const n1 = Math.max(3, Math.floor((W * 0.76) / step1));
    const sx1 = 0.5 * (W - n1 * step1);
    ctx.strokeStyle = orangeCss; ctx.fillStyle = orangeCss; ctx.lineWidth = Math.max(1.6, ch1 * 0.14);
    for (let i = 0; i < n1; i++) {
      const x0 = sx1 + i * step1, x1 = x0 + ch1 * 0.54, xm = 0.5 * (x0 + x1);
      if (i === n1 - 1) {
        ctx.beginPath(); ctx.arc(xm, y1, ch1 * 0.34, 0, Math.PI * 2); ctx.stroke();
        ctx.beginPath(); ctx.arc(xm, y1, Math.max(1.4, ch1 * 0.10), 0, Math.PI * 2); ctx.fill();
      } else if (i % 3 === 1) {
        ctx.beginPath(); ctx.arc(xm, y1, Math.max(1.4, ch1 * 0.10), 0, Math.PI * 2); ctx.fill();
      } else {
        ctx.beginPath();
        if (i % 2 === 0) { ctx.moveTo(xm, y1 - ch1 * 0.5); ctx.lineTo(xm, y1 + ch1 * 0.5); ctx.moveTo(x0, y1 - ch1 * 0.5); ctx.lineTo(x1, y1 - ch1 * 0.5); }
        else { ctx.moveTo(x0, y1 - ch1 * 0.5); ctx.lineTo(xm, y1 + ch1 * 0.5); ctx.lineTo(x1, y1 - ch1 * 0.5); }
        ctx.stroke();
      }
    }
    /* Divider rule */
    ctx.strokeStyle = brassCss; ctx.lineWidth = 1.6;
    ctx.beginPath(); ctx.moveTo(W * 0.12, H * 0.52); ctx.lineTo(W * 0.88, H * 0.52); ctx.stroke();
    /* Lower register: rounded Jamtokku palm-leaf loops */
    const r2 = Math.max(3.5, H * 0.08), y2 = H * 0.72, step2 = r2 * 2.5;
    const n2 = Math.max(3, Math.floor((W * 0.74) / step2));
    const sx2 = 0.5 * (W - n2 * step2);
    ctx.strokeStyle = chalkCss; ctx.lineWidth = Math.max(1.5, r2 * 0.32);
    for (let j = 0; j < n2; j++) {
      const cx = sx2 + (j + 0.5) * step2;
      ctx.beginPath(); ctx.arc(cx, y2, r2, 0.3, Math.PI * 1.75); ctx.stroke();
    }
  };
}

/* 1. Evaporative Porous Zeer Cooling-Jar Stand (FOOD Role: 'cold') */
FURN({
  key: 'dil_zeer_evaporative_jar_stand', name: 'Dilihan Porous Zeer Evaporative Cooling-Jar Stand',
  culture: 'dilihan', tier: 'common', type: 'storage', role: 'cold',
  setting: 'both', rooms: ['kitchen', 'living', 'cottage', 'hall', 'tavern', 'store', 'dil_veteran_home', 'dil_salpan_mess'],
  anchor: 'floor', clearance: { front: 0.55 },
  materials: ['stone', 'timber', 'cloth', 'bronze'],
  w: 1.04, d: 0.56, h: 1.18, variants: 1,
  build: function (F) {
    const ox = F.col('oxbloodBrick'), tk = F.col('teak'), zr = F.col('terracottaZeer');
    /* Oxblood-brick drip catch tray & mortised four-leg teak jar cradle */
    F.box(0, 0, 0, 1.00, 0.10, 0.52, 0, ox, 'stone');
    for (const sx of [-0.44, 0.44]) {
      for (const sz of [-0.20, 0.20]) F.box(sx, 0.10, sz, 0.06, 0.62, 0.06, 0, tk, 'wood');
      F.box(sx, 0.38, 0, 0.05, 0.05, 0.44, 0, tk, 'wood');
    }
    F.box(0, 0.68, 0, 1.04, 0.05, 0.54, 0, tk, 'wood');
    /* Twin porous terracotta zeer amphorae nested in stand w/ damp evaporative linen bands & brass dippers */
    for (const jx of [-0.25, 0.25]) {
      F.lathe(jx, 0.36, 0, [[0.06, 0], [0.18, 0.22], [0.20, 0.42], [0.11, 0.64], [0.13, 0.72]], 0, zr, 'stone', { nu: 14 });
      F.cyl(jx, 0.73, 0, 0.195, 0.14, 0, F.col('wetLinen'), 'cloth');
      F.cyl(jx, 1.08, 0, 0.115, 0.03, 0, tk, 'wood');
      F.rod(jx + 0.04, 1.08, 0.02, jx + 0.10, 1.18, 0.08, 0.010, F.col('brass'), 'bronze');
    }
  }
});

/* 2. 1/4 Jamtokku Fired Oxblood-Brick & Iziz Render Perforated Jali Screen */
FURN({
  key: 'dil_oxblood_brick_jali_screen', name: 'Oxblood-Brick and Lime-Render Jali Breeze Screen',
  culture: 'dilihan', tier: 'common', type: 'screen',
  setting: 'both', rooms: ['living', 'hall', 'bedroom', 'antechamber', 'court', 'dil_council_hall', 'dil_veteran_home'],
  anchor: 'floor', clearance: { front: 0.25, back: 0.25 },
  materials: ['stone'],
  w: 1.62, d: 0.26, h: 1.74, variants: 1,
  build: function (F) {
    const ren = F.col('renderWarm'), ox = F.col('oxbloodBrick'), org = F.col('izizOrange');
    F.box(0, 0, 0, 1.62, 0.34, 0.26, 0, ren, 'stone');
    for (const sx of [-0.73, 0.73]) F.box(sx, 0.34, 0, 0.16, 1.28, 0.24, 0, ren, 'stone');
    F.box(0, 1.62, 0, 1.66, 0.12, 0.28, 0, org, 'stone');
    /* Perforated 1/4 Jamtokku oxblood-brick diagonal lattice bars */
    for (let i = 0; i < 6; i++) {
      const x = -0.52 + i * 0.208;
      F.box(x, 0.34, 0, 0.05, 1.28, 0.12, 0, ox, 'stone');
    }
    for (let j = 0; j < 5; j++) {
      const y = 0.52 + j * 0.24;
      F.box(0, y, 0, 1.30, 0.05, 0.13, 0, F.col('redBrick'), 'stone');
    }
  }
});

/* 3. Veterans' Council Jamtokku Sid'kin Chair */
FURN({
  key: 'dil_veterans_sidkin_council_chair', name: "Veterans' Council Jamtokku Sid'kin Armchair",
  culture: 'dilihan', tier: 'court', type: 'chair',
  setting: 'indoor', rooms: ['hall', 'study', 'committee', 'audience', 'living', 'dil_council_hall'],
  anchor: 'floor', clearance: { front: 0.55 },
  materials: ['timber', 'wicker', 'cloth', 'bronze'],
  w: 0.68, d: 0.62, h: 1.12, variants: 1,
  build: function (F) {
    const tk = F.col('teak'), dk = F.col('teakDark'), br = F.col('brass');
    for (const sx of [-0.28, 0.28]) {
      F.lathe(sx, 0, 0.24, [[0.038, 0], [0.028, 0.20], [0.040, 0.44], [0.032, 0.66]], 0, dk, 'wood', { nu: 10 });
      F.lathe(sx, 0, -0.24, [[0.038, 0], [0.030, 0.44], [0.034, 1.06]], 0, dk, 'wood', { nu: 10 });
      F.box(sx, 0.64, 0, 0.065, 0.045, 0.54, 0, tk, 'wood');
      F.ball(sx, 1.09, -0.24, 0.032, br, 'bronze');
    }
    F.box(0, 0.42, 0, 0.58, 0.05, 0.52, 0, tk, 'wood');
    F.pillow(0, 0.485, 0.01, 0.52, 0.07, 0.46, 0, F.col('izizOrange'), 'cloth', { side: 0.5 });
    /* Carved Jamtokku arched crest rail + woven cane back + brass Sun-Orb medallion */
    F.box(0, 0.54, -0.24, 0.52, 0.46, 0.035, 0, F.col('hempCord'), 'wicker');
    F.box(0, 1.00, -0.24, 0.58, 0.10, 0.05, 0, tk, 'wood');
    F.box(0, 1.05, -0.21, 0.10, 0.10, 0.022, Math.PI / 4, br, 'bronze');
  }
});

/* 4. Aidol Seized Republican Clockwork Reverse-Engineering Bench */
FURN({
  key: 'dil_aidol_clockwork_assay_bench', name: 'Aidol Seized Clockwork Reverse-Engineering Bench',
  culture: 'dilihan', tier: 'common', type: 'workstation', job: 'smithing',
  setting: 'indoor', rooms: ['workshop', 'study', 'smithy', 'armoury', 'dil_aidol_workshop'],
  anchor: 'floor', clearance: { front: 0.8 },
  materials: ['timber', 'metal', 'bronze', 'stone'],
  w: 1.66, d: 0.78, h: 1.32, variants: 1,
  build: function (F) {
    const tk = F.col('teak'), dk = F.col('teakDark'), st = F.col('steel'), br = F.col('brass');
    for (const sx of [-0.74, 0.74]) {
      for (const sz of [-0.31, 0.31]) F.box(sx, 0, sz, 0.08, 0.80, 0.08, 0, dk, 'wood');
      F.box(sx, 0.20, 0, 0.07, 0.06, 0.66, 0, dk, 'wood');
    }
    F.box(0, 0.22, 0, 1.48, 0.04, 0.58, 0, tk, 'wood');
    F.box(0, 0.80, 0, 1.66, 0.06, 0.78, 0, tk, 'wood');
    /* Rear tool & gear pegboard + bench vice + disassembled Aidol Republican lockplates & brass escapement gears */
    F.box(0, 0.86, -0.34, 1.56, 0.46, 0.05, 0, dk, 'wood');
    F.decal(-0.42, 0.96, -0.312, 0.58, 0.26, 0, 'dil-aidol-spec-board', dilFurn_paintBilingualTablet(
      F.css(F.col('slateDark')), F.css(F.col('izizOrange')), F.css(F.col('renderWarm')), F.css(br)
    ), 'stone');
    F.box(-0.56, 0.86, 0.26, 0.16, 0.14, 0.18, 0, st, 'metal');
    F.rod(-0.56, 0.93, 0.35, -0.56, 0.93, 0.41, 0.014, st, 'metal');
    for (const gx of [0.06, 0.26, 0.46]) F.cyl(gx, 0.86, 0.04, 0.07, 0.022, 0, br, 'bronze');
    F.box(-0.18, 0.86, 0.08, 0.22, 0.025, 0.08, 0.18, st, 'metal');
  }
});

/* 5. Salpan Dellu Potash Assay & Veteran's Kit Cabinet (ITEM Role: 'cabinet') */
FURN({
  key: 'dil_salpan_potash_sample_cabinet', name: 'Salpan Dellu Potash Sample and Kit Cabinet',
  culture: 'dilihan', tier: 'common', type: 'storage', role: 'cabinet',
  setting: 'indoor', rooms: ['bedroom', 'study', 'store', 'living', 'cottage', 'workshop', 'dil_salpan_office', 'dil_veteran_home'],
  anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'bronze', 'stone'],
  w: 1.18, d: 0.50, h: 1.64, variants: 1,
  build: function (F) {
    const tk = F.col('teak'), dk = F.col('teakDark'), br = F.col('brass');
    /* Cabinet carcass flush to z = -0.25 */
    F.box(0, 0, 0, 1.16, 0.96, 0.50, 0, dk, 'wood');
    for (const sx of [-0.28, 0.28]) {
      F.box(sx, 0.08, 0.245, 0.50, 0.80, 0.025, 0, tk, 'wood');
      F.ball(sx * 0.32, 0.48, 0.265, 0.020, br, 'bronze');
    }
    /* Upper potash sample gallery & oxblood/salt specimen jars */
    for (const sx of [-0.54, 0.54]) F.box(sx, 0.96, -0.02, 0.06, 0.64, 0.46, 0, dk, 'wood');
    F.box(0, 0.96, -0.23, 1.14, 0.64, 0.04, 0, dk, 'wood');
    F.box(0, 1.28, -0.02, 1.14, 0.04, 0.44, 0, tk, 'wood');
    F.box(0, 1.60, 0, 1.18, 0.045, 0.50, 0, tk, 'wood');
    for (let i = 0; i < 4; i++) {
      const jx = -0.36 + i * 0.24;
      F.cyl(jx, 1.00, 0.0, 0.065, 0.22, 0, F.col('potashWhite'), 'stone');
      F.cyl(jx, 1.22, 0.0, 0.052, 0.03, 0, F.col('copper'), 'bronze');
      F.cyl(jx, 1.32, 0.0, 0.060, 0.20, 0, i % 2 === 0 ? F.col('terracottaZeer') : F.col('potashWhite'), 'stone');
    }
  }
});

/* 6. Cut Hyperbamboo & Quantized Measure-Melon Larder Rack (FOOD Role: 'larder') */
FURN({
  key: 'dil_cut_hyperbamboo_melon_rack', name: 'Cut Hyperbamboo and Measure-Melon Larder Rack',
  culture: 'dilihan', tier: 'common', type: 'storage', role: 'larder',
  setting: 'indoor', rooms: ['kitchen', 'store', 'shop', 'living', 'cottage', 'dil_cut_depot', 'dil_salpan_mess'],
  anchor: 'wall', clearance: { front: 0.55 },
  materials: ['bamboo', 'stone', 'rope'],
  w: 1.34, d: 0.52, h: 1.56, variants: 1,
  build: function (F) {
    const bam = F.col('hyperbamboo'), crd = F.col('hempCord');
    /* Four ringed Cut hyperbamboo corner culms flush near z = -0.26 */
    for (const sx of [-0.60, 0.60]) {
      for (const sz of [-0.22, 0.22]) {
        F.cyl(sx, 0, sz, 0.036, 1.54, 0, bam, 'bamboo');
      }
      for (const sy of [0.16, 0.68, 1.18]) {
        F.rod(sx, sy, -0.22, sx, sy, 0.22, 0.024, crd, 'rope');
      }
    }
    for (const sy of [0.16, 0.68, 1.18]) {
      for (const sz of [-0.16, 0, 0.16]) F.rod(-0.64, sy, sz, 0.64, sy, sz, 0.024, bam, 'bamboo');
    }
    /* Ribbed green-and-gold quantized Cut measure-melons on lower & middle tiers + terracotta crocks above */
    for (const mx of [-0.36, 0, 0.36]) {
      F.ell(mx, 0.32, 0, 0.14, 0.13, 0.14, 0, F.col('melonRind'), 'stone');
      F.ell(mx, 0.83, 0, 0.13, 0.12, 0.13, 0.4, F.col('melonGold'), 'stone');
    }
    for (const cx of [-0.30, 0.30]) {
      F.lathe(cx, 1.20, 0, [[0.08, 0], [0.12, 0.14], [0.09, 0.28]], 0, F.col('terracottaZeer'), 'stone', { nu: 12 });
    }
  }
});

/* 7. Hyperbamboo-Railed Veteran's Charpoy Daybed */
FURN({
  key: 'dil_hyperbamboo_charpoy_daybed', name: "Hyperbamboo-Railed Veteran's Charpoy Bed",
  culture: 'dilihan', tier: 'common', type: 'bed',
  setting: 'indoor', rooms: ['bedroom', 'dormitory', 'barracks', 'cottage', 'dil_veteran_home', 'dil_garrison_bunk'],
  anchor: 'wall', clearance: { front: 0.65 },
  materials: ['timber', 'bamboo', 'rope', 'cloth'],
  w: 1.98, d: 0.96, h: 0.86, variants: 1,
  build: function (F) {
    const tk = F.col('teak'), bam = F.col('hyperbamboo');
    for (const sx of [-0.90, 0.90]) {
      for (const sz of [-0.42, 0.42]) {
        F.lathe(sx, 0, sz, [[0.045, 0], [0.036, 0.20], [0.052, 0.38], [0.040, 0.56]], 0, tk, 'wood', { nu: 10 });
      }
    }
    for (const sz of [-0.42, 0.42]) F.rod(-0.92, 0.38, sz, 0.92, 0.38, sz, 0.034, bam, 'bamboo');
    for (const sx of [-0.90, 0.90]) F.rod(sx, 0.38, -0.44, sx, 0.38, 0.44, 0.034, bam, 'bamboo');
    F.box(0, 0.36, 0, 1.76, 0.035, 0.80, 0, F.col('hempCord'), 'rope');
    F.pillow(0, 0.44, 0.02, 1.72, 0.11, 0.76, 0, F.col('wetLinen'), 'cloth', { side: 0.55 });
    F.pillow(0.22, 0.50, 0.02, 1.18, 0.05, 0.74, 0, F.col('izizOrange'), 'cloth', { side: 0.5 });
    F.bolster(-0.68, 0.54, 0.02, 0.68, 0.085, F.TAU / 4, F.col('oxbloodBrick'), 'cloth');
    /* Rear wall headboard rail flush to z = -0.48 */
    F.box(0, 0.42, -0.45, 1.86, 0.42, 0.06, 0, tk, 'wood');
  }
});

/* 8. 1/4 Jamtokku Oxblood-Brick & Iziz Render Twin-Pot Chulha Hearth */
FURN({
  key: 'dil_oxblood_brick_chulha_hearth', name: 'Oxblood-Brick and Render Twin-Pot Chulha Hearth',
  culture: 'dilihan', tier: 'common', type: 'stove', role: 'hearth',
  setting: 'indoor', rooms: ['kitchen', 'living', 'cottage', 'bakery', 'dil_veteran_home', 'dil_salpan_mess'],
  anchor: 'wall', clearance: { front: 0.8 },
  materials: ['stone', 'bronze', 'emissive'],
  w: 1.44, d: 0.78, h: 1.62, variants: 1,
  build: function (F) {
    const ren = F.col('renderWarm'), ox = F.col('oxbloodBrick'), cop = F.col('copper');
    /* Masonry stove body flush to z = -0.39 */
    F.box(0, 0, 0, 1.44, 0.74, 0.78, 0, ren, 'stone');
    F.box(0, 0.74, 0, 1.48, 0.08, 0.80, 0, ox, 'stone');
    F.box(0, 0.12, 0.33, 0.64, 0.44, 0.14, 0, ox, 'stone');
    F.pillow(0, 0.18, 0.32, 0.48, 0.07, 0.14, 0, F.col('emberGlow'), 'glow');
    /* Copper stew pot & terracotta steamer on hob + rear jali chimney breast */
    F.lathe(-0.34, 0.82, 0.04, [[0.12, 0], [0.16, 0.12], [0.13, 0.22]], 0, cop, 'bronze', { nu: 14 });
    F.lathe(0.34, 0.82, 0.04, [[0.11, 0], [0.15, 0.14], [0.10, 0.24]], 0, F.col('terracottaZeer'), 'stone', { nu: 14 });
    F.box(0, 0.82, -0.26, 1.36, 0.72, 0.26, 0, ren, 'stone');
    F.box(0, 1.54, -0.25, 1.42, 0.08, 0.28, 0, F.col('izizOrange'), 'stone');
    for (let i = 0; i < 5; i++) F.box(-0.44 + i * 0.22, 1.06, -0.125, 0.08, 0.28, 0.03, 0, ox, 'stone');
  }
});

/* 9. Veterans' Council Bilingual Charter Table */
FURN({
  key: 'dil_council_bilingual_charter_table', name: "Veterans' Council Bilingual Charter Table",
  culture: 'dilihan', tier: 'court', type: 'table',
  setting: 'indoor', rooms: ['hall', 'study', 'living', 'tavern', 'committee', 'dil_council_hall', 'dil_salpan_mess'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.65, left: 0.55, right: 0.55 },
  materials: ['timber', 'bronze', 'stone'],
  w: 2.12, d: 0.98, h: 0.78, variants: 1,
  build: function (F) {
    const tk = F.col('teak'), dk = F.col('teakDark'), br = F.col('brass');
    for (const sx of [-0.86, 0.86]) {
      for (const sz of [-0.36, 0.36]) {
        F.lathe(sx, 0, sz, [[0.052, 0], [0.042, 0.24], [0.058, 0.44], [0.046, 0.70]], 0, dk, 'wood', { nu: 12 });
      }
      F.box(sx, 0.18, 0, 0.06, 0.06, 0.72, 0, tk, 'wood');
    }
    F.box(0, 0.18, 0, 1.72, 0.06, 0.08, 0, tk, 'wood');
    F.box(0, 0.70, 0, 2.12, 0.08, 0.98, 0, tk, 'wood');
    for (const sx of [-1.02, 1.02]) for (const sz of [-0.45, 0.45]) F.box(sx, 0.72, sz, 0.08, 0.08, 0.08, 0, br, 'bronze');
    /* Flush slate charter inlay with orange rule (F.decal stands upright, so the flat inlay is geometry) */
    F.box(0, 0.78, 0, 1.42, 0.006, 0.34, 0, F.col('slateDark'), 'stone');
    for (const sz of [-0.12, 0.12]) F.box(0, 0.786, sz, 1.30, 0.003, 0.016, 0, F.col('izizOrange'), 'stone');
  }
});

/* 10. Garrison Hyperbamboo-Stretcher Campaign Bench */
FURN({
  key: 'dil_veteran_campaign_bench', name: 'Dilihan Veteran Campaign Bench',
  culture: 'dilihan', tier: 'common', type: 'bench',
  setting: 'both', rooms: ['hall', 'living', 'tavern', 'barracks', 'antechamber', 'dil_council_hall', 'dil_salpan_mess'],
  anchor: 'floor', clearance: { front: 0.5 },
  materials: ['timber', 'bamboo', 'bronze'],
  w: 1.64, d: 0.46, h: 0.48, variants: 1,
  build: function (F) {
    const tk = F.col('teak'), bam = F.col('hyperbamboo'), br = F.col('brass');
    for (const sx of [-0.68, 0.68]) {
      for (const sz of [-0.16, 0.16]) F.box(sx, 0, sz, 0.065, 0.43, 0.065, 0, tk, 'wood');
      F.rod(sx, 0.16, -0.16, sx, 0.16, 0.16, 0.024, bam, 'bamboo');
    }
    F.rod(-0.68, 0.16, 0, 0.68, 0.16, 0, 0.026, bam, 'bamboo');
    F.box(0, 0.43, 0, 1.64, 0.05, 0.46, 0, tk, 'wood');
    for (const sx of [-0.79, 0.79]) F.box(sx, 0.435, 0, 0.06, 0.055, 0.465, 0, br, 'bronze');
  }
});

/* 11. Salpan Dellu Potash Customs & Weigh Counter */
FURN({
  key: 'dil_salpan_customs_weigh_counter', name: 'Salpan Dellu Potash Customs Weigh Counter',
  culture: 'dilihan', tier: 'common', type: 'counter', job: 'salt',
  setting: 'indoor', rooms: ['shop', 'tavern', 'market', 'store', 'dil_salpan_office', 'dil_cut_depot'],
  anchor: 'floor', clearance: { front: 0.7, back: 0.55 },
  materials: ['stone', 'timber', 'bronze'],
  w: 1.96, d: 0.74, h: 1.24, variants: 1,
  build: function (F) {
    const ren = F.col('renderWarm'), ox = F.col('oxbloodBrick'), tk = F.col('teak'), br = F.col('brass');
    F.box(0, 0, 0, 1.88, 0.88, 0.62, 0, ren, 'stone');
    F.box(0, 0, 0, 1.92, 0.14, 0.66, 0, ox, 'stone');
    F.box(0, 0.88, 0.02, 1.96, 0.06, 0.74, 0, tk, 'wood');
    F.decal(0, 0.34, 0.312, 1.36, 0.36, 0, 'dil-counter-plaque', dilFurn_paintBilingualTablet(
      F.css(F.col('slateDark')), F.css(F.col('izizOrange')), F.css(ren), F.css(br)
    ), 'stone');
    /* Brass balance column + copper potash assay scoop & salt bowl on counter */
    F.lathe(-0.46, 0.94, 0, [[0.07, 0], [0.03, 0.24], [0.05, 0.30]], 0, br, 'bronze', { nu: 12 });
    F.rod(-0.64, 1.22, 0, -0.28, 1.22, 0, 0.012, br, 'bronze');
    F.cyl(0.42, 0.94, 0.04, 0.14, 0.08, 0, F.col('copper'), 'bronze');
    F.dome(0.42, 1.02, 0.04, 0.12, 0.06, 0, F.col('potashWhite'), 'stone');
  }
});

/* 12. Iziz-by-Letter Bilingual Chancery Scribe Desk */
FURN({
  key: 'dil_iziz_by_letter_scribe_desk', name: 'Iziz-by-Letter Bilingual Chancery Scribe Desk',
  culture: 'dilihan', tier: 'common', type: 'desk', job: 'scribing',
  setting: 'indoor', rooms: ['study', 'library', 'school', 'hall', 'dil_salpan_office', 'dil_council_hall'],
  anchor: 'floor', clearance: { front: 0.75 },
  materials: ['timber', 'bronze', 'cloth'],
  w: 1.44, d: 0.78, h: 0.94, variants: 1,
  build: function (F) {
    const tk = F.col('teak'), dk = F.col('teakDark'), br = F.col('brass');
    for (const sx of [-0.62, 0.62]) {
      for (const sz of [-0.30, 0.30]) F.box(sx, 0, sz, 0.07, 0.74, 0.07, 0, dk, 'wood');
      F.box(sx, 0.56, 0, 0.08, 0.18, 0.64, 0, dk, 'wood');
    }
    F.box(0, 0.58, 0, 1.28, 0.16, 0.66, 0, dk, 'wood');
    F.box(0, 0.74, 0, 1.44, 0.05, 0.78, 0, tk, 'wood');
    F.box(0, 0.79, -0.26, 1.36, 0.15, 0.22, 0, dk, 'wood');
    /* Bilingual rescript folio & brass Sun-Orb hand-seal; the rescript board stands on the riser's front face (F.decal is upright) */
    F.box(-0.08, 0.79, 0.08, 0.76, 0.015, 0.42, 0, F.col('wetLinen'), 'cloth');
    F.decal(-0.08, 0.805, -0.148, 0.70, 0.12, 0, 'dil-scribe-folio', dilFurn_paintBilingualTablet(
      F.css(F.col('wetLinen')), F.css(F.col('izizOrange')), F.css(F.col('oxbloodBrick')), F.css(br)
    ), 'cloth');
    F.lathe(0.46, 0.79, 0.10, [[0.035, 0], [0.022, 0.05], [0.030, 0.09]], 0, br, 'bronze', { nu: 10 });
  }
});

/* 13. Pierced Terracotta Jali Pedestal Lamp */
FURN({
  key: 'dil_pierced_terracotta_jali_lamp', name: 'Pierced Terracotta Jali Pedestal Lamp',
  culture: 'dilihan', tier: 'common', type: 'lamp',
  setting: 'both', rooms: ['hall', 'living', 'study', 'bedroom', 'shrine', 'antechamber', 'dil_council_hall', 'dil_veteran_home'],
  anchor: 'floor', clearance: { front: 0.25 },
  materials: ['stone', 'timber', 'bronze', 'emissive'],
  w: 0.48, d: 0.48, h: 1.66, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 0.44, 0.12, 0.44, 0, F.col('oxbloodBrick'), 'stone');
    F.lathe(0, 0.12, 0, [[0.14, 0], [0.06, 0.18], [0.05, 0.96], [0.12, 1.06]], 0, F.col('teak'), 'wood', { nu: 12 });
    F.frustum(0, 1.18, 0, 0.15, 0.17, 0.30, 0, F.col('terracottaZeer'), 'stone', 8);
    F.cyl(0, 1.21, 0, 0.11, 0.24, 0, F.col('lampGlow'), 'glow');
    F.cone(0, 1.48, 0, 0.19, 0.15, 0, F.col('brass'), 'bronze');
    F.lamp(0, 1.34, 0, 0.75, 6);
  }
});

/* 14. Veterans' Council Legion Standard Memorial Shrine */
FURN({
  key: 'dil_legion_standard_memorial_shrine', name: "Veterans' Council Legion Standard Memorial Shrine",
  culture: 'dilihan', tier: 'court', type: 'shrine',
  setting: 'indoor', rooms: ['shrine', 'hall', 'antechamber', 'barracks', 'dil_council_hall'],
  anchor: 'wall', clearance: { front: 0.75 },
  materials: ['stone', 'bronze', 'cloth', 'emissive'],
  w: 1.38, d: 0.62, h: 1.96, variants: 1,
  build: function (F) {
    const ren = F.col('renderWarm'), ox = F.col('oxbloodBrick'), br = F.col('brass');
    /* Stepped render & oxblood-brick shrine backplate flush to z = -0.31 */
    F.box(0, 0, -0.02, 1.38, 0.68, 0.58, 0, ren, 'stone');
    F.box(0, 0.68, 0, 1.42, 0.06, 0.62, 0, ox, 'stone');
    F.box(0, 0.74, -0.21, 1.28, 1.10, 0.20, 0, ren, 'stone');
    F.box(0, 1.84, -0.19, 1.34, 0.12, 0.24, 0, F.col('izizOrange'), 'stone');
    /* Mounted bronze Sun-Orb vexillum standard & bilingual roll-of-honour tablet (0% English) */
    F.decal(0, 0.86, -0.106, 0.86, 0.42, 0, 'dil-memorial-roll', dilFurn_paintBilingualTablet(
      F.css(F.col('slateDark')), F.css(F.col('izizOrange')), F.css(ren), F.css(br)
    ), 'stone');
    F.rod(-0.32, 1.62, -0.06, 0.32, 1.62, -0.06, 0.016, br, 'bronze');
    F.box(0, 1.32, -0.06, 0.52, 0.30, 0.02, 0, F.col('izizOrange'), 'cloth');
    F.cyl(0, 1.72, -0.06, 0.075, 0.03, Math.PI / 2, br, 'bronze');
    for (const sx of [-0.46, 0.46]) {
      F.lathe(sx, 0.74, 0.08, [[0.06, 0], [0.03, 0.10], [0.07, 0.16]], 0, br, 'bronze', { nu: 10 });
      F.cone(sx, 0.90, 0.08, 0.03, 0.06, 0, F.col('lampGlow'), 'glow');
    }
  }
});
