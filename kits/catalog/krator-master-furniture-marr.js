/* ======================================================================
   Porta Marr (kits/marr) Masterwork Catalog Furniture — 16 bespoke pieces:
     1. marr_wrought_iron_tester_bed
     2. marr_azulejo_hooded_fogao_stove
     3. marr_verdigris_patio_brazier
     4. marr_cedar_ironwork_armoire_chest      (ITEM role: 'chest')
     5. marr_rrom_puncheon_larder_rack         (FOOD role: 'larder')
     6. marr_colonial_refectory_table
     7. marr_tooled_leather_sillon_chair
     8. marr_iron_scroll_gallery_bench
     9. marr_courtyard_azulejo_divan
    10. marr_cantina_rrom_azulejo_bar
    11. marr_greta_charta_hydrographic_desk
    12. marr_chandlers_compass_workstation
    13. marr_bruges_gable_archive_shelf
    14. marr_wrought_iron_lacework_screen
    15. marr_verdigris_farol_pedestal_lamp
    16. marr_sea_cathedral_azulejo_fountain_shrine
   Influences: Spanish Colonial mahogany & brass joinery, New Orleans
   wrought-iron gallery lacework, Barcelona cobalt-and-gold azulejos,
   Bruges stepped canal gables, Gilda de Navigadarz (Greta Charta de Rrin),
   oak rrom puncheons, and One Orange Bridge (#e07a2a + #F2ECE1 plaster).
   HARD LAWS:
     - Grounded at y = 0, +Z front, wall pieces flush to z = -d/2.
     - 0% English on decals (Izani monumental straight-stroke capitals
       with Roman interpuncts and Sun-Orb / compass-rose iconography).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('marr', { name: 'Marr', pack: null,
  influences: 'Spanish Colonial joinery, New Orleans wrought-iron lacework, Barcelona azulejos, Bruges stepped canal gables, Gilda de Navigadarz hydrography, One Orange Bridge',
  materials: 'warm limewash plaster (#F2ECE1), cobalt-and-gold azulejo tiles, dark mahogany & Spanish cedar, scrolled wrought iron, verdigris copper, burnished brass, Imperial Orange (#e07a2a) textiles & leather',
  palette: {
    plasterWarm: 0xf2ece1, plasterShade: 0xd8cfc0, limestone: 0xc8beaa,
    mahogany: 0x582e1c, mahoganyDark: 0x3b1d10, cedar: 0x7a482a, oakCask: 0x6a4628,
    azulejoCobalt: 0x1f4d82, azulejoAzure: 0x3c76ad, azulejoWhite: 0xf4f0e6,
    izizOrange: 0xe07a2a, orangeDamask: 0xc96220, oxbloodLeather: 0x68241a,
    wroughtIron: 0x2a2e33, brass: 0xd4a43e, copper: 0xc46838, verdigris: 0x4c8e7a,
    linenCream: 0xeee7d8, waterBlue: 0x3a7a8c, emberGlow: 0xe86e24, lampGlow: 0xffc466
  } });
/* END PALETTE */

/* Deterministic Izani straight-stroke epigraphic line + Roman interpuncts & Sun-Orb (0% English). */
function marrFurn_drawIzaniRow(ctx, x0, x1, yc, capH, colCss) {
  const sw = Math.max(1.6, capH * 0.14), step = capH * 0.92;
  const n = Math.max(3, Math.floor((x1 - x0) / Math.max(step, 4)));
  const sx = 0.5 * (x0 + x1 - Math.min(x1 - x0, n * step));
  const yt = yc - 0.5 * capH, yb = yc + 0.5 * capH;
  ctx.strokeStyle = colCss;
  ctx.fillStyle = colCss;
  ctx.lineWidth = sw;
  for (let i = 0; i < n; i++) {
    const gx0 = sx + i * step, gx1 = gx0 + capH * 0.54, gxm = 0.5 * (gx0 + gx1);
    if (i === n - 1) {
      ctx.beginPath(); ctx.arc(gxm, yc, capH * 0.34, 0, Math.PI * 2); ctx.stroke();
      ctx.beginPath(); ctx.arc(gxm, yc, Math.max(1.5, capH * 0.10), 0, Math.PI * 2); ctx.fill();
    } else if (i % 3 === 1) {
      ctx.beginPath(); ctx.arc(gxm, yc, Math.max(1.5, capH * 0.10), 0, Math.PI * 2); ctx.fill();
    } else {
      const k = (i * 5 + 3) % 5;
      ctx.beginPath();
      if (k === 0) { ctx.moveTo(gxm, yt); ctx.lineTo(gxm, yb); ctx.moveTo(gx0, yt); ctx.lineTo(gx1, yt); ctx.moveTo(gx0, yb); ctx.lineTo(gx1, yb); }
      else if (k === 1) { ctx.moveTo(gx0, yt); ctx.lineTo(gxm, yb); ctx.lineTo(gx1, yt); }
      else if (k === 2) { ctx.moveTo(gx0, yt); ctx.lineTo(gx1, yb); ctx.moveTo(gx1, yt); ctx.lineTo(gx0, yb); }
      else if (k === 3) { ctx.moveTo(gx0, yb); ctx.lineTo(gxm, yt); ctx.lineTo(gx1, yb); ctx.moveTo(gxm, yc); ctx.lineTo(gxm, yb); }
      else { ctx.moveTo(gxm, yt); ctx.lineTo(gxm, yb); ctx.moveTo(gx0, yt); ctx.lineTo(gx1, yt); }
      ctx.stroke();
    }
  }
}

/* Azulejo tile-frieze painter with cobalt geometric stars & Iziz orange rosettes (0% English). */
function marrFurn_paintAzulejoFrieze(whiteCss, cobaltCss, azureCss, orangeCss, brassCss) {
  return function (ctx, W, H) {
    ctx.fillStyle = whiteCss;
    ctx.fillRect(0, 0, W, H);
    const cell = Math.max(16, Math.min(H * 0.82, W / 5));
    const cols = Math.max(2, Math.round(W / cell));
    const cw = W / cols;
    for (let i = 0; i < cols; i++) {
      const cx = (i + 0.5) * cw, cy = H * 0.5, r = Math.min(cw, H) * 0.36;
      ctx.strokeStyle = cobaltCss;
      ctx.lineWidth = Math.max(1.5, r * 0.14);
      ctx.strokeRect(i * cw + 2, 2, cw - 4, H - 4);
      ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI * 2); ctx.stroke();
      ctx.fillStyle = i % 2 === 0 ? azureCss : orangeCss;
      ctx.beginPath();
      ctx.moveTo(cx, cy - r * 0.72); ctx.lineTo(cx + r * 0.72, cy);
      ctx.lineTo(cx, cy + r * 0.72); ctx.lineTo(cx - r * 0.72, cy);
      ctx.closePath(); ctx.fill();
      ctx.fillStyle = brassCss;
      ctx.beginPath(); ctx.arc(cx, cy, r * 0.20, 0, Math.PI * 2); ctx.fill();
    }
  };
}

/* Greta Charta de Rrin hydrographic Ring-Sea compass-rose & rhumb-line chart painter (0% English). */
function marrFurn_paintGretaCharta(bgCss, cobaltCss, orangeCss, brassCss, ironCss) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    ctx.strokeStyle = cobaltCss;
    ctx.lineWidth = 3;
    ctx.strokeRect(4, 4, W - 8, H - 8);
    const cx = W * 0.48, cy = H * 0.46, r = Math.min(W, H) * 0.30;
    ctx.strokeStyle = brassCss;
    ctx.lineWidth = 1.4;
    for (let k = 0; k < 16; k++) {
      const a = k * Math.PI / 8;
      ctx.beginPath(); ctx.moveTo(cx, cy); ctx.lineTo(cx + Math.cos(a) * W * 0.46, cy + Math.sin(a) * H * 0.42); ctx.stroke();
    }
    ctx.strokeStyle = cobaltCss;
    ctx.lineWidth = 2.4;
    ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI * 2); ctx.stroke();
    ctx.fillStyle = orangeCss;
    ctx.beginPath(); ctx.arc(cx, cy, r * 0.22, 0, Math.PI * 2); ctx.fill();
    marrFurn_drawIzaniRow(ctx, W * 0.14, W * 0.86, H * 0.86, Math.max(8, H * 0.11), ironCss);
  };
}

/* 1. Wrought-Iron & Turned Mahogany Colonial Tester Bed */
FURN({
  key: 'marr_wrought_iron_tester_bed', name: 'Porta Marr Wrought-Iron and Mahogany Tester Bed',
  culture: 'marr', tier: 'common', type: 'bed',
  setting: 'indoor', rooms: ['bedroom', 'dormitory', 'cottage'],
  anchor: 'wall', clearance: { front: 0.7, left: 0.45, right: 0.45 },
  materials: ['timber', 'metal', 'bronze', 'cloth'],
  w: 1.66, d: 2.12, h: 1.94, variants: 2, variantNames: ['orange-damask-quilt', 'cobalt-azulejo-quilt'],
  build: function (F) {
    const mah = F.col('mahogany'), dk = F.col('mahoganyDark'), iron = F.col('wroughtIron'), br = F.col('brass');
    const quilt = F.variant === 0 ? F.col('izizOrange') : F.col('azulejoCobalt');
    /* Four turned mahogany corner posts standing on brass ferrules, rear posts flush to z = -1.06 */
    for (const sx of [-0.77, 0.77]) {
      for (const sz of [-1.00, 1.00]) {
        F.cyl(sx, 0, sz, 0.044, 0.05, 0, br, 'bronze');
        F.lathe(sx, 0.05, sz, [[0.042, 0], [0.054, 0.22], [0.036, 0.48], [0.046, 0.92], [0.032, 1.82]], 0, mah, 'wood', { nu: 12 });
        F.ball(sx, 1.90, sz, 0.042, br, 'bronze');
      }
    }
    /* Tester canopy rails & sheer cream linen valence */
    F.box(0, 1.80, -1.00, 1.60, 0.06, 0.06, 0, dk, 'wood');
    F.box(0, 1.80, 1.00, 1.60, 0.06, 0.06, 0, dk, 'wood');
    for (const sx of [-0.77, 0.77]) {
      F.box(sx, 1.80, 0, 0.06, 0.06, 2.06, 0, dk, 'wood');
      F.box(sx, 1.68, 0, 0.025, 0.13, 1.96, 0, F.col('linenCream'), 'cloth');
    }
    F.box(0, 1.68, 1.00, 1.50, 0.13, 0.025, 0, F.col('linenCream'), 'cloth');
    /* Bed rails, mattress, coverlet & wrought-iron scroll headboard flush near z = -1.06 */
    F.box(0, 0.28, 0, 1.54, 0.14, 2.00, 0, mah, 'wood');
    F.pillow(0, 0.50, 0.02, 1.46, 0.20, 1.90, 0, F.col('linenCream'), 'cloth', { side: 0.55 });
    F.pillow(0, 0.58, 0.36, 1.48, 0.07, 1.16, 0, quilt, 'cloth', { side: 0.5 });
    F.bolster(0, 0.65, -0.74, 1.32, 0.085, 0, F.col('izizOrange'), 'cloth');
    F.box(0, 0.42, -1.02, 1.52, 0.54, 0.06, 0, dk, 'wood');
    for (const sx of [-0.46, 0, 0.46]) {
      F.tube([[sx - 0.16, 0.96, -1.01], [sx, 1.18, -1.01], [sx + 0.16, 0.96, -1.01]], 0.014, iron, 'metal', { seg: 8 });
    }
    F.rod(-0.74, 1.18, -1.01, 0.74, 1.18, -1.01, 0.016, iron, 'metal');
  }
});

/* 2. Azulejo-Hooded Colonial Fogao Kitchen Range */
FURN({
  key: 'marr_azulejo_hooded_fogao_stove', name: 'Azulejo-Hooded Colonial Fogao Stove',
  culture: 'marr', tier: 'common', type: 'stove', role: 'hearth',
  setting: 'indoor', rooms: ['kitchen', 'living', 'cottage', 'bakery'],
  anchor: 'wall', clearance: { front: 0.85 },
  materials: ['stone', 'timber', 'metal', 'bronze', 'emissive'],
  w: 1.56, d: 0.82, h: 1.78, variants: 1,
  build: function (F) {
    const pl = F.col('plasterWarm'), iron = F.col('wroughtIron'), cop = F.col('copper');
    /* Masonry base flush to z = -0.41, arched firebox & glowing charcoal bed */
    F.box(0, 0, 0, 1.56, 0.84, 0.82, 0, pl, 'stone');
    F.box(0, 0.84, 0, 1.60, 0.05, 0.84, 0, F.col('limestone'), 'stone');
    F.box(0, 0.12, 0.34, 0.76, 0.54, 0.14, 0, iron, 'metal');
    F.pillow(0, 0.19, 0.32, 0.58, 0.08, 0.16, 0, F.col('emberGlow'), 'glow');
    for (const gx of [-0.22, -0.07, 0.07, 0.22]) F.rod(gx, 0.14, 0.40, gx, 0.38, 0.40, 0.011, iron, 'metal');
    /* Cast-iron hob rings + hammered copper cacao pot */
    for (const hx of [-0.42, 0.42]) F.cyl(hx, 0.89, 0.06, 0.18, 0.025, 0, iron, 'metal');
    F.lathe(-0.42, 0.915, 0.06, [[0.11, 0], [0.15, 0.10], [0.12, 0.22], [0.13, 0.26]], 0, cop, 'bronze', { nu: 14 });
    F.rod(-0.42, 1.06, 0.06, -0.42, 1.30, 0.06, 0.012, F.col('mahogany'), 'wood');
    /* Rear chimney breast & cantilevered wrought-iron-braced azulejo smoke hood */
    F.box(0, 0.89, -0.29, 1.48, 0.89, 0.24, 0, pl, 'stone');
    for (const sx of [-0.68, 0.68]) F.rod(sx, 0.89, -0.17, sx, 1.36, 0.30, 0.016, iron, 'metal');
    F.box(0, 1.34, -0.04, 1.52, 0.22, 0.74, 0, pl, 'stone');
    F.box(0, 1.56, -0.12, 1.20, 0.22, 0.58, 0, F.col('plasterShade'), 'stone');
    F.decal(0, 1.37, 0.332, 1.42, 0.16, 0, 'marr-fogao-azulejo', marrFurn_paintAzulejoFrieze(
      F.css(F.col('azulejoWhite')), F.css(F.col('azulejoCobalt')), F.css(F.col('azulejoAzure')),
      F.css(F.col('izizOrange')), F.css(F.col('brass'))
    ), 'stone');
  }
});

/* 3. Verdigris-Copper & Wrought-Iron Patio Brasero */
FURN({
  key: 'marr_verdigris_patio_brazier', name: 'Verdigris-Copper and Wrought-Iron Patio Brasero',
  culture: 'marr', tier: 'common', type: 'brazier',
  setting: 'both', rooms: ['living', 'hall', 'tavern', 'antechamber', 'court'],
  anchor: 'floor', clearance: { front: 0.45, back: 0.45, left: 0.45, right: 0.45 },
  materials: ['metal', 'bronze', 'emissive'],
  w: 0.82, d: 0.82, h: 0.64, variants: 1,
  build: function (F) {
    const iron = F.col('wroughtIron'), cop = F.col('copper'), verd = F.col('verdigris');
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3, ca = Math.cos(a), sa = Math.sin(a);
      F.tube([[ca * 0.36, 0.02, sa * 0.36], [ca * 0.24, 0.24, sa * 0.24], [ca * 0.30, 0.44, sa * 0.30]], 0.018, iron, 'metal', { seg: 8 });
      F.ball(ca * 0.36, 0.025, sa * 0.36, 0.028, F.col('brass'), 'bronze');
    }
    F.cyl(0, 0.22, 0, 0.23, 0.03, 0, iron, 'metal');
    F.lathe(0, 0.25, 0, [[0.14, 0], [0.32, 0.14], [0.38, 0.24], [0.34, 0.27]], 0, verd, 'bronze', { nu: 16 });
    F.cyl(0, 0.50, 0, 0.35, 0.025, 0, cop, 'bronze');
    F.pillow(0, 0.53, 0, 0.46, 0.07, 0.46, 0, F.col('emberGlow'), 'glow');
    F.cone(0, 0.55, 0, 0.08, 0.09, 0, F.col('lampGlow'), 'glow');
  }
});

/* 4. Spanish Cedar & Wrought-Iron Strapwork Bridal Arcon Chest (ITEM Role) */
FURN({
  key: 'marr_cedar_ironwork_armoire_chest', name: 'Spanish Cedar and Wrought-Iron Strapwork Sea-Chest',
  culture: 'marr', tier: 'common', type: 'storage', role: 'chest',
  setting: 'indoor', rooms: ['bedroom', 'dormitory', 'living', 'cottage', 'store', 'barracks'],
  anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'metal', 'bronze'],
  w: 1.22, d: 0.58, h: 0.72, variants: 2, variantNames: ['iron-bound-cedar', 'brass-bound-mahogany'],
  build: function (F) {
    const wd = F.variant === 0 ? F.col('cedar') : F.col('mahogany');
    const band = F.variant === 0 ? F.col('wroughtIron') : F.col('brass');
    const fam = F.variant === 0 ? 'metal' : 'bronze';
    for (const sx of [-0.52, 0.52]) {
      for (const sz of [-0.22, 0.22]) F.lathe(sx, 0, sz, [[0.035, 0], [0.055, 0.04], [0.042, 0.08]], 0, F.col('mahoganyDark'), 'wood', { nu: 10 });
    }
    /* Chest body flush to z = -0.29 */
    F.box(0, 0.08, 0, 1.18, 0.48, 0.58, 0, wd, 'wood');
    F.box(0, 0.56, 0, 1.22, 0.10, 0.58, 0, F.shade(wd, 0.06), 'wood');
    F.box(0, 0.66, 0, 1.14, 0.06, 0.50, 0, wd, 'wood');
    for (const sx of [-0.42, 0, 0.42]) {
      F.box(sx, 0.08, 0.005, 0.045, 0.59, 0.57, 0, band, fam);
    }
    F.box(0, 0.44, 0.285, 0.14, 0.16, 0.025, 0, F.col('brass'), 'bronze');
  }
});

/* 5. Coopered Rrom Puncheon & Azulejo Crock Larder Stillage (FOOD Role) */
FURN({
  key: 'marr_rrom_puncheon_larder_rack', name: 'Coopered Rrom Puncheon and Azulejo Crock Larder Rack',
  culture: 'marr', tier: 'common', type: 'storage', role: 'larder', job: 'brewing',
  setting: 'indoor', rooms: ['kitchen', 'living', 'cottage', 'store', 'tavern', 'shop'],
  anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'bronze', 'stone'],
  w: 1.38, d: 0.62, h: 1.48, variants: 1,
  build: function (F) {
    const oak = F.col('oakCask'), dk = F.col('mahoganyDark'), br = F.col('brass');
    /* Timber stillage frame flush to z = -0.31 */
    for (const sx of [-0.64, 0.64]) {
      for (const sz of [-0.28, 0.26]) F.box(sx, 0, sz, 0.07, 1.44, 0.06, 0, dk, 'wood');
      F.box(sx, 0.14, -0.01, 0.07, 0.08, 0.58, 0, dk, 'wood');
      F.box(sx, 0.96, -0.01, 0.07, 0.06, 0.58, 0, dk, 'wood');
    }
    F.box(0, 0.16, -0.01, 1.34, 0.06, 0.52, 0, oak, 'wood');
    F.box(0, 0.98, -0.01, 1.36, 0.045, 0.56, 0, oak, 'wood');
    F.box(0, 0.16, -0.295, 1.34, 1.28, 0.03, 0, dk, 'wood');
    /* Two horizontal bilged rrom puncheons on lower chocks */
    for (const cx of [-0.34, 0.34]) {
      F.bolster(cx, 0.44, 0.02, 0.52, 0.21, 0, oak, 'wood', { gather: 0.84 });
      F.rod(cx, 0.40, 0.26, cx, 0.40, 0.31, 0.016, br, 'bronze');
    }
    /* Three cobalt-azulejo & terracotta spice/cacao larder crocks on upper shelf */
    for (const [jx, col] of [[-0.40, F.col('azulejoCobalt')], [0, F.col('izizOrange')], [0.40, F.col('azulejoAzure')]]) {
      F.lathe(jx, 1.025, 0.0, [[0.09, 0], [0.14, 0.16], [0.12, 0.32], [0.08, 0.38], [0.10, 0.42]], 0, col, 'stone', { nu: 12 });
      F.cyl(jx, 1.44, 0.0, 0.085, 0.03, 0, dk, 'wood');
    }
  }
});

/* 6. Colonial Mahogany & Azulejo-Runner Refectory Table */
FURN({
  key: 'marr_colonial_refectory_table', name: 'Spanish Colonial Azulejo-Inlaid Refectory Table',
  culture: 'marr', tier: 'common', type: 'table',
  setting: 'indoor', rooms: ['hall', 'living', 'tavern', 'kitchen', 'cottage'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.65, left: 0.55, right: 0.55 },
  materials: ['timber', 'metal', 'stone', 'bronze'],
  w: 2.04, d: 0.96, h: 0.78, variants: 1,
  build: function (F) {
    const mah = F.col('mahogany'), dk = F.col('mahoganyDark'), iron = F.col('wroughtIron');
    for (const sx of [-0.78, 0.78]) {
      F.box(sx, 0, 0, 0.12, 0.06, 0.78, 0, dk, 'wood');
      for (const sz of [-0.26, 0.26]) {
        F.lathe(sx, 0.06, sz, [[0.055, 0], [0.042, 0.22], [0.064, 0.40], [0.046, 0.64]], 0, mah, 'wood', { nu: 12 });
      }
      F.tube([[sx, 0.18, 0], [sx * 0.52, 0.38, 0], [0, 0.24, 0]], 0.018, iron, 'metal', { seg: 8 });
    }
    F.rod(-0.78, 0.24, 0, 0.78, 0.24, 0, 0.020, iron, 'metal');
    F.box(0, 0.70, 0, 2.04, 0.08, 0.96, 0, mah, 'wood');
    /* Flush azulejo runner: white tile strip with cobalt edge bands (F.decal stands upright, so the flat runner is geometry) */
    F.box(0, 0.78, 0, 1.56, 0.008, 0.28, 0, F.col('azulejoWhite'), 'stone');
    for (const sz of [-0.11, 0.11]) F.box(0, 0.788, sz, 1.52, 0.003, 0.03, 0, F.col('azulejoCobalt'), 'stone');
  }
});

/* 7. Tooled Leather & Brass-Studded Sillon Fraileno Armchair */
FURN({
  key: 'marr_tooled_leather_sillon_chair', name: 'Brass-Studded Leather Sillon Fraileno Chair',
  culture: 'marr', tier: 'common', type: 'chair',
  setting: 'indoor', rooms: ['hall', 'living', 'study', 'tavern', 'bedroom', 'antechamber'],
  anchor: 'floor', clearance: { front: 0.55 },
  materials: ['timber', 'hide', 'bronze'],
  w: 0.64, d: 0.60, h: 0.98, variants: 2, variantNames: ['oxblood-leather', 'orange-saddle-leather'],
  build: function (F) {
    const mah = F.col('mahogany'), lea = F.variant === 0 ? F.col('oxbloodLeather') : F.col('izizOrange'), br = F.col('brass');
    for (const sx of [-0.26, 0.26]) {
      F.box(sx, 0, 0.22, 0.055, 0.64, 0.055, 0, mah, 'wood');
      F.box(sx, 0, -0.24, 0.055, 0.94, 0.055, 0, mah, 'wood');
      F.box(sx, 0.14, 0, 0.045, 0.05, 0.46, 0, mah, 'wood');
      F.box(sx, 0.62, -0.01, 0.07, 0.045, 0.52, 0, mah, 'wood');
      F.ball(sx, 0.96, -0.24, 0.032, br, 'bronze');
    }
    F.box(0, 0.18, 0.22, 0.48, 0.10, 0.035, 0, mah, 'wood');
    F.pillow(0, 0.46, 0.0, 0.52, 0.08, 0.48, 0, lea, 'hide', { side: 0.5 });
    F.pillow(0, 0.76, -0.23, 0.50, 0.26, 0.06, 0, lea, 'hide', { side: 0.5 });
  }
});

/* 8. New Orleans Wrought-Iron Lacework Gallery Settee Bench */
FURN({
  key: 'marr_iron_scroll_gallery_bench', name: 'Wrought-Iron Scrollwork Gallery Settee Bench',
  culture: 'marr', tier: 'common', type: 'bench',
  setting: 'both', rooms: ['hall', 'living', 'antechamber', 'tavern', 'court', 'barracks'],
  anchor: 'floor', clearance: { front: 0.55 },
  materials: ['metal', 'timber', 'cloth', 'bronze'],
  w: 1.62, d: 0.60, h: 0.90, variants: 1,
  build: function (F) {
    const iron = F.col('wroughtIron'), mah = F.col('mahogany');
    for (const sx of [-0.74, 0, 0.74]) {
      F.tube([[sx, 0, 0.24], [sx, 0.22, 0.18], [sx, 0.43, 0.22]], 0.020, iron, 'metal', { seg: 8 });
      F.tube([[sx, 0, -0.24], [sx, 0.22, -0.18], [sx, 0.86, -0.26]], 0.020, iron, 'metal', { seg: 8 });
    }
    F.rod(-0.76, 0.18, 0, 0.76, 0.18, 0, 0.016, iron, 'metal');
    F.box(0, 0.42, 0, 1.54, 0.045, 0.48, 0, mah, 'wood');
    F.pillow(0, 0.49, 0.02, 1.44, 0.06, 0.42, 0, F.col('izizOrange'), 'cloth', { side: 0.5 });
    F.rod(-0.76, 0.86, -0.26, 0.76, 0.86, -0.26, 0.018, iron, 'metal');
    for (const sx of [-0.48, 0, 0.48]) {
      F.tube([[sx - 0.18, 0.54, -0.25], [sx, 0.82, -0.26], [sx + 0.18, 0.54, -0.25]], 0.013, iron, 'metal', { seg: 8 });
    }
    for (const sx of [-0.74, 0.74]) {
      F.tube([[sx, 0.44, 0.22], [sx, 0.62, 0.16], [sx, 0.64, -0.24]], 0.018, iron, 'metal', { seg: 8 });
    }
  }
});

/* 9. Azulejo-Plinth Salon Banquette Divan */
FURN({
  key: 'marr_courtyard_azulejo_divan', name: 'Azulejo-Plinth Courtyard Salon Divan',
  culture: 'marr', tier: 'court', type: 'seating',
  setting: 'indoor', rooms: ['living', 'hall', 'antechamber', 'study', 'court'],
  anchor: 'wall', clearance: { front: 0.65 },
  materials: ['stone', 'cloth', 'timber'],
  w: 2.08, d: 0.76, h: 0.84, variants: 1,
  build: function (F) {
    /* Plastered & azulejo-faced masonry bench flush to z = -0.38 */
    F.box(0, 0, 0, 2.08, 0.34, 0.76, 0, F.col('plasterWarm'), 'stone');
    F.box(0, 0.34, -0.34, 2.08, 0.48, 0.08, 0, F.col('mahogany'), 'wood');
    F.decal(0, 0.07, 0.382, 1.92, 0.20, 0, 'marr-divan-azulejo', marrFurn_paintAzulejoFrieze(
      F.css(F.col('azulejoWhite')), F.css(F.col('azulejoCobalt')), F.css(F.col('azulejoAzure')),
      F.css(F.col('izizOrange')), F.css(F.col('brass'))
    ), 'stone');
    F.pillow(0, 0.40, 0.03, 1.98, 0.12, 0.64, 0, F.col('linenCream'), 'cloth', { side: 0.55 });
    for (const cx of [-0.62, 0, 0.62]) {
      F.pillow(cx, 0.60, -0.22, 0.58, 0.32, 0.14, 0, F.col('izizOrange'), 'cloth', { side: 0.5 });
    }
    for (const sx of [-0.90, 0.90]) F.bolster(sx, 0.52, 0.04, 0.56, 0.075, F.TAU / 4, F.col('azulejoCobalt'), 'cloth');
  }
});

/* 10. Harbour Cantina Azulejo & Rrom Tap Bar Counter */
FURN({
  key: 'marr_cantina_rrom_azulejo_bar', name: 'Harbour Cantina Azulejo and Rrom Tap Bar',
  culture: 'marr', tier: 'common', type: 'counter', job: 'brewing',
  setting: 'indoor', rooms: ['tavern', 'shop', 'kitchen', 'market'],
  anchor: 'floor', clearance: { front: 0.7, back: 0.55 },
  materials: ['stone', 'timber', 'bronze', 'metal'],
  w: 2.16, d: 0.78, h: 1.28, variants: 1,
  build: function (F) {
    const pl = F.col('plasterWarm'), mah = F.col('mahogany'), br = F.col('brass');
    F.box(0, 0, -0.02, 2.08, 0.94, 0.62, 0, pl, 'stone');
    F.box(0, 0.94, 0.02, 2.16, 0.06, 0.74, 0, mah, 'wood');
    F.decal(0, 0.28, 0.292, 1.94, 0.44, 0, 'marr-bar-azulejo', marrFurn_paintAzulejoFrieze(
      F.css(F.col('azulejoWhite')), F.css(F.col('azulejoCobalt')), F.css(F.col('azulejoAzure')),
      F.css(F.col('izizOrange')), F.css(br)
    ), 'stone');
    F.rod(-1.00, 0.16, 0.36, 1.00, 0.16, 0.36, 0.020, br, 'bronze');
    for (const sx of [-0.86, 0, 0.86]) F.rod(sx, 0.16, 0.28, sx, 0.16, 0.36, 0.015, br, 'bronze');
    /* Tapped rrom puncheon on mahogany cradle + copper drip tray */
    F.box(-0.48, 1.00, 0.06, 0.58, 0.02, 0.30, 0, F.col('copper'), 'bronze');
    F.box(0.54, 1.00, -0.06, 0.42, 0.07, 0.34, 0, F.col('mahoganyDark'), 'wood');
    F.bolster(0.54, 1.15, -0.06, 0.48, 0.14, F.TAU / 4, F.col('oakCask'), 'wood', { gather: 0.84 });
    F.rod(0.54, 1.11, 0.16, 0.54, 1.11, 0.24, 0.014, br, 'bronze');
  }
});

/* 11. Gilda de Navigadarz Greta Charta Hydrographic Desk */
FURN({
  key: 'marr_greta_charta_hydrographic_desk', name: 'Greta Charta Hydrographic Navigator Desk',
  culture: 'marr', tier: 'court', type: 'desk', job: 'scribing',
  setting: 'indoor', rooms: ['study', 'library', 'hall', 'school'],
  anchor: 'floor', clearance: { front: 0.75, back: 0.4 },
  materials: ['timber', 'bronze', 'cloth'],
  w: 1.64, d: 0.88, h: 0.98, variants: 1,
  build: function (F) {
    const mah = F.col('mahogany'), dk = F.col('mahoganyDark'), br = F.col('brass');
    /* Twin pedestal drawer banks + kneehole + chart-top */
    for (const sx of [-0.56, 0.56]) {
      F.box(sx, 0, 0, 0.46, 0.72, 0.80, 0, dk, 'wood');
      for (const dy of [0.16, 0.36, 0.56]) F.ball(sx, dy, 0.41, 0.018, br, 'bronze');
    }
    F.box(0, 0.72, 0, 1.64, 0.06, 0.88, 0, mah, 'wood');
    /* Rear hydrographic rutter pigeonhole gallery & unrolled Ring-Sea compass chart (0% English) */
    F.box(0, 0.78, -0.32, 1.58, 0.20, 0.22, 0, dk, 'wood');
    for (const px of [-0.52, -0.18, 0.18, 0.52]) F.box(px, 0.78, -0.31, 0.03, 0.18, 0.20, 0, mah, 'wood');
    F.box(-0.08, 0.78, 0.08, 0.96, 0.016, 0.54, 0, F.col('linenCream'), 'cloth');
    /* The chart lies flat, so its compass rose and rhumb lines are geometry (F.decal stands upright) */
    F.cyl(-0.08, 0.796, 0.08, 0.06, 0.004, 0, F.col('izizOrange'), 'cloth');
    for (let k = 0; k < 4; k++) {
      const a = k * Math.PI / 4, ex = Math.cos(a) * 0.42, ez = Math.sin(a) * 0.22;
      F.rod(-0.08 - ex, 0.799, 0.08 - ez, -0.08 + ex, 0.799, 0.08 + ez, 0.003, F.col('azulejoCobalt'), 'cloth');
    }
    /* Brass dividers & miniature armillary sphere */
    F.lathe(0.56, 0.78, 0.10, [[0.045, 0], [0.020, 0.04], [0.055, 0.11], [0.020, 0.16]], 0, br, 'bronze', { nu: 12 });
  }
});

/* 12. Ship-Chandler & Binnacle Compass Maker's Workstation */
FURN({
  key: 'marr_chandlers_compass_workstation', name: 'Ship-Chandler and Binnacle Compass Workstation',
  culture: 'marr', tier: 'common', type: 'workstation', job: 'lampmaking',
  setting: 'indoor', rooms: ['workshop', 'shop', 'store', 'study'],
  anchor: 'floor', clearance: { front: 0.75 },
  materials: ['timber', 'bronze', 'metal', 'rope'],
  w: 1.58, d: 0.76, h: 1.26, variants: 1,
  build: function (F) {
    const mah = F.col('mahogany'), dk = F.col('mahoganyDark'), br = F.col('brass'), verd = F.col('verdigris');
    for (const sx of [-0.70, 0.70]) {
      for (const sz of [-0.30, 0.30]) F.box(sx, 0, sz, 0.08, 0.78, 0.08, 0, dk, 'wood');
      F.box(sx, 0.18, 0, 0.07, 0.06, 0.64, 0, dk, 'wood');
    }
    F.box(0, 0.20, 0, 1.44, 0.04, 0.58, 0, mah, 'wood');
    F.box(0, 0.78, 0, 1.58, 0.06, 0.76, 0, mah, 'wood');
    /* Coiled mariner's hemp hawser under bench + rear tool rack + gimbaled brass binnacle hood */
    F.cyl(-0.36, 0.24, 0, 0.18, 0.14, 0, F.col('linenCream'), 'rope');
    F.box(0, 0.84, -0.33, 1.48, 0.42, 0.05, 0, dk, 'wood');
    F.lathe(-0.38, 0.84, 0.04, [[0.14, 0], [0.12, 0.16], [0.16, 0.26], [0.08, 0.34]], 0, br, 'bronze', { nu: 14 });
    F.lathe(0.32, 0.84, 0.06, [[0.11, 0], [0.13, 0.14], [0.09, 0.22]], 0, verd, 'bronze', { nu: 12 });
    F.rod(0.02, 0.85, 0.14, 0.22, 0.85, -0.06, 0.014, F.col('wroughtIron'), 'metal');
  }
});

/* 13. Stepped Bruges-Gable Hydrographic Archive Bookcase */
FURN({
  key: 'marr_bruges_gable_archive_shelf', name: 'Bruges-Gable Hydrographic Archive Bookcase',
  culture: 'marr', tier: 'common', type: 'shelf', role: 'bookcase',
  setting: 'indoor', rooms: ['library', 'study', 'shop', 'store', 'hall'],
  anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'cloth', 'bronze'],
  w: 1.36, d: 0.44, h: 2.06, variants: 1,
  build: function (F) {
    const mah = F.col('mahogany'), dk = F.col('mahoganyDark');
    /* Case body flush to z = -0.22 + stepped Bruges canal-gable crown */
    F.box(0, 0, -0.20, 1.32, 1.76, 0.04, 0, dk, 'wood');
    for (const sx of [-0.64, 0.64]) F.box(sx, 0, 0, 0.06, 1.76, 0.44, 0, mah, 'wood');
    for (const sy of [0.06, 0.50, 0.94, 1.36, 1.74]) F.box(0, sy, 0, 1.36, 0.045, 0.44, 0, mah, 'wood');
    F.box(0, 1.78, -0.04, 0.96, 0.10, 0.36, 0, dk, 'wood');
    F.box(0, 1.88, -0.04, 0.62, 0.10, 0.34, 0, mah, 'wood');
    F.box(0, 1.98, -0.04, 0.28, 0.08, 0.32, 0, dk, 'wood');
    /* Bound rutter folios & brass scroll cylinders */
    const cols = [F.col('izizOrange'), F.col('azulejoCobalt'), F.col('oxbloodLeather'), F.col('linenCream')];
    for (const [sy, hBk] of [[0.105, 0.34], [0.545, 0.32], [0.985, 0.31]]) {
      for (let i = 0; i < 9; i++) {
        F.box(-0.48 + i * 0.12, sy, 0.02, 0.095, hBk, 0.28, 0, cols[i % cols.length], 'cloth');
      }
    }
    for (const cx of [-0.34, 0, 0.34]) F.cyl(cx, 1.405, 0.02, 0.045, 0.28, 0, F.col('brass'), 'bronze');
  }
});

/* 14. Wrought-Iron Lacework & Azulejo Three-Fold Reja Screen */
FURN({
  key: 'marr_wrought_iron_lacework_screen', name: 'Wrought-Iron Lacework and Azulejo Reja Screen',
  culture: 'marr', tier: 'common', type: 'screen',
  setting: 'indoor', rooms: ['living', 'bedroom', 'hall', 'antechamber', 'tavern'],
  anchor: 'floor', clearance: { front: 0.25, back: 0.25 },
  materials: ['timber', 'metal', 'stone'],
  w: 1.56, d: 0.28, h: 1.76, variants: 1,
  build: function (F) {
    const mah = F.col('mahogany'), iron = F.col('wroughtIron');
    for (const [px, pz, ry] of [[-0.50, 0.04, 0.18], [0, -0.04, 0], [0.50, 0.04, -0.18]]) {
      F.box(px, 0, pz, 0.50, 0.54, 0.045, ry, mah, 'wood');
      F.box(px, 0.12, pz + 0.024, 0.38, 0.32, 0.015, ry, F.col('azulejoCobalt'), 'stone');
      F.box(px, 1.68, pz, 0.50, 0.06, 0.045, ry, mah, 'wood');
      for (const dx of [-0.22, 0, 0.22]) {
        F.rod(px + dx * Math.cos(ry), 0.54, pz - dx * Math.sin(ry), px + dx * Math.cos(ry), 1.68, pz - dx * Math.sin(ry), 0.012, iron, 'metal');
      }
      F.tube([[px - 0.16, 0.88, pz], [px, 1.24, pz], [px + 0.16, 0.88, pz]], 0.011, iron, 'metal', { seg: 8 });
    }
  }
});

/* 15. Verdigris-Copper & Wrought-Iron Farol Pedestal Lantern (Court Electric/Lantern Tier) */
FURN({
  key: 'marr_verdigris_farol_pedestal_lamp', name: 'Verdigris-Copper and Wrought-Iron Farol Pedestal Lamp',
  culture: 'marr', tier: 'court', type: 'lamp',
  setting: 'both', rooms: ['hall', 'living', 'study', 'antechamber', 'library', 'tavern', 'bedroom'],
  anchor: 'floor', clearance: { front: 0.25 },
  materials: ['metal', 'bronze', 'emissive'],
  w: 0.52, d: 0.52, h: 1.82, variants: 1,
  build: function (F) {
    const iron = F.col('wroughtIron'), verd = F.col('verdigris'), br = F.col('brass');
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3;
      F.tube([[Math.cos(a) * 0.24, 0, Math.sin(a) * 0.24], [Math.cos(a) * 0.08, 0.26, Math.sin(a) * 0.08], [0, 0.42, 0]], 0.016, iron, 'metal', { seg: 8 });
    }
    F.lathe(0, 0.36, 0, [[0.045, 0], [0.028, 0.38], [0.042, 0.62], [0.026, 1.02]], 0, iron, 'metal', { nu: 10 });
    F.frustum(0, 1.38, 0, 0.10, 0.16, 0.24, 0, F.col('lampGlow'), 'glow', 6);
    F.frustum(0, 1.35, 0, 0.12, 0.11, 0.04, 0, br, 'bronze', 6);
    F.cone(0, 1.62, 0, 0.19, 0.16, 0, verd, 'bronze');
    F.ball(0, 1.79, 0, 0.028, br, 'bronze');
    F.lamp(0, 1.50, 0, 0.85, 7);
  }
});

/* 16. Baroque Sea-Cathedral Azulejo Wall Fountain-Shrine */
FURN({
  key: 'marr_sea_cathedral_azulejo_fountain_shrine', name: 'Katedral del Mar Azulejo Fountain-Shrine',
  culture: 'marr', tier: 'court', type: 'shrine',
  setting: 'both', rooms: ['shrine', 'hall', 'antechamber', 'court'],
  anchor: 'wall', clearance: { front: 0.75 },
  materials: ['stone', 'bronze', 'emissive'],
  w: 1.32, d: 0.68, h: 1.92, variants: 1,
  build: function (F) {
    const pl = F.col('plasterWarm'), lm = F.col('limestone'), br = F.col('brass');
    /* Stepped limestone & stucco reredos backplate flush to z = -0.34 */
    F.box(0, 0, -0.24, 1.32, 1.62, 0.20, 0, pl, 'stone');
    F.box(0, 1.62, -0.23, 1.18, 0.10, 0.22, 0, lm, 'stone');
    F.box(0, 1.72, -0.23, 0.84, 0.12, 0.22, 0, F.col('izizOrange'), 'stone');
    F.box(0, 1.84, -0.23, 0.44, 0.08, 0.22, 0, lm, 'stone');
    /* Scalloped basin & water pool projecting forward of reredos + copper dolphin spout + candles */
    F.lathe(0, 0, 0.02, [[0.18, 0], [0.14, 0.34], [0.28, 0.58], [0.30, 0.68]], 0, lm, 'stone', { nu: 14 });
    F.cyl(0, 0.65, 0.02, 0.25, 0.03, 0, F.col('waterBlue'), 'stone');
    F.rod(0, 0.96, -0.14, 0, 0.92, 0.02, 0.022, F.col('verdigris'), 'bronze');
    F.decal(0, 1.06, -0.136, 0.88, 0.50, 0, 'marr-shrine-azulejo', marrFurn_paintGretaCharta(
      F.css(F.col('azulejoWhite')), F.css(F.col('azulejoCobalt')), F.css(F.col('izizOrange')),
      F.css(br), F.css(F.col('azulejoCobalt'))
    ), 'stone');
    for (const sx of [-0.52, 0.52]) {
      F.cyl(sx, 0.68, -0.10, 0.045, 0.18, 0, br, 'bronze');
      F.cone(sx, 0.86, -0.10, 0.024, 0.055, 0, F.col('lampGlow'), 'glow');
    }
  }
});
