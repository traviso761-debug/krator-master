/* ======================================================================
   Hayrant Masterwork Catalog Furniture (22 pieces, culture: 'hayrant'):
     - 14 promoted & sculpted highland clan / Outer Wall vassal pieces from
       kits/hayrant/src/39-hy-furn.js (irori hearth, nephrite seismic chimes,
       willow inau + closed-eye ancestor shelf, cave-madder plaid loom,
       kaen-doki flame-rim jar, Mirabilis saltpeter vat, fur-larch & nephrite
       feast table, yak-fleece mat, cruck bunk, HV porcelain insulator rack,
       yukimi snow-lantern, nephrite wire-saw bench, Sutar-Pira 2-head
       cyber-syncretic totem post, kerf-bent formline chest).
     - 8 new regional pieces: Mirabilis pass transit scope, HV insulator
       kiln cradle, loess yaodong heated kang platform, Sheritu water-powered
       pit-saw frame, Utari clan-elder inau dais, Pu rat-baffle stilted grain
       ark, highland buckwheat mash tun, and Outer Wall pass customs barrier.
   HARD CULTURAL LAWS:
     - 100% closed horizontal eyelids on all Hayrant / Sutar-Pira ancestor
       masks and totem heads, 0% sun-rays!
     - 72-sign Eternal State logograms with ~utari small sa-ma coda marks!
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('hayrant', { name: 'Hayrant', pack: null,
  influences: 'Jomon / Ainu Utari highlands, Shanxi loess yaodong, Qiang / Tibetan stone-and-larch towers, Mirabilis HV porcelain & Sutar-Pira cyber-syncretism',
  materials: 'battered basalt, fur-larch, birch-tar timber, emerald nephrite jade, kaen terracotta, celadon & white HV porcelain, yak fleece, cave-madder plaid, shaved willow',
  palette: {
    basalt: 0x3a3e44, basaltDark: 0x282b30, loess: 0xc6ae82, lime: 0xe8e0ce,
    larch: 0x8a4e34, larchDark: 0x563020, tarwood: 0x2b2521, willowWhite: 0xede6d4,
    nephrite: 0x287e58, jadeBright: 0x38a272, celadon: 0x88b49c, kaenTerra: 0xb65a36, porcelain: 0xeeeae2,
    whalebone: 0xe8e1cf, bronze: 0x9c7a3c, gold: 0xd8b24a, iron: 0x3c3834, pewter: 0x9aa1a8,
    plaidRed: 0x94322a, plaidDark: 0x2a2426, yakFur: 0x584638, hempRope: 0xb69862, nitreWhite: 0xe6e4dc,
    mazeGold: 0xd8b24a, mazeCyan: 0x48dce8, cyberCyan: 0x4ef6ff, emberGlow: 0xff7224, lampGlow: 0xffbe62,
    buckwheat: 0x8e6840
  } });
/* END PALETTE */

function hyFurn_paintUtariBoard(text, bgCss, borderCss, inkCss, samaCss, seed) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    const pad = Math.max(3, Math.min(W, H) * 0.08);
    ctx.strokeStyle = borderCss;
    ctx.lineWidth = Math.max(2, Math.min(W, H) * 0.055);
    ctx.strokeRect(pad, pad, W - pad * 2, H - pad * 2);
    /* Closed-eye Sutar-Pira header roundel */
    const cx = W >= H ? pad + H * 0.34 : W * 0.5;
    const cy = W >= H ? H * 0.5 : pad + Math.min(W * 0.26, H * 0.16);
    const R = W >= H ? H * 0.24 : Math.min(W * 0.20, H * 0.11);
    ctx.strokeStyle = borderCss;
    ctx.lineWidth = Math.max(1.5, R * 0.16);
    ctx.beginPath(); ctx.arc(cx, cy, R, 0, Math.PI * 2); ctx.stroke();
    ctx.strokeStyle = inkCss;
    for (const sx of [-1, 1]) {
      ctx.beginPath(); ctx.moveTo(cx + sx * R * 0.16, cy - R * 0.06); ctx.lineTo(cx + sx * R * 0.62, cy - R * 0.06); ctx.stroke();
    }
    if (typeof ETSCRIPT !== 'undefined' && typeof KSCRIPT !== 'undefined' && typeof Path2D !== 'undefined') {
      try {
        if (W >= H) KSCRIPT.draw(ctx, 'eternian', text, pad + H * 0.68, H * 0.24, H * 0.48, { color: inkCss });
        else KSCRIPT.draw(ctx, 'eternian', text, W * 0.32, cy + R * 1.4, Math.min(W * 0.32, H * 0.24), { dir: 'ttb', color: inkCss });
        return;
      } catch (_e) { /* fallback to pure canvas below */ }
    }
    const n = 2;
    for (let i = 0; i < n; i++) {
      const gx = W >= H ? pad + H * 0.80 + i * ((W - pad * 2 - H * 0.75) / n) : W * 0.46;
      const gy = W >= H ? H * 0.50 : cy + R * 1.6 + (i + 0.5) * ((H - cy - R * 1.6 - pad) / n);
      const gr = Math.min(W, H) * 0.15;
      ctx.strokeStyle = inkCss;
      ctx.lineWidth = Math.max(1.8, gr * 0.22);
      ctx.beginPath();
      ctx.strokeRect(gx - gr * 0.65, gy - gr * 0.55, gr * 1.15, gr * 1.05);
      ctx.moveTo(gx - gr * 0.08, gy - gr * 0.72); ctx.lineTo(gx - gr * 0.08, gy + gr * 0.68);
      ctx.stroke();
      /* ~utari small half-height sa-ma coda consonant mark (-r / -k / -p) */
      ctx.strokeStyle = samaCss;
      ctx.lineWidth = Math.max(1.4, gr * 0.16);
      ctx.beginPath();
      ctx.moveTo(gx + gr * 0.68, gy + gr * 0.05 + (seed % 2) * 2);
      ctx.lineTo(gx + gr * 1.02, gy + gr * 0.28);
      ctx.lineTo(gx + gr * 0.72, gy + gr * 0.52);
      ctx.stroke();
    }
  };
}

function hyFurn_closedEyeHead(F, x, y, z, s, faceCol, faceFam, lidCol, diodeCol) {
  /* Sculpted highland / Sutar-Pira ancestor head: 100% closed horizontal eyelids, 0 open eyes, 0 sun-rays */
  F.box(x, y, z, 0.24 * s, 0.36 * s, 0.20 * s, 0, faceCol, faceFam);
  F.box(x, y + 0.12 * s, z + 0.105 * s, 0.048 * s, 0.12 * s, 0.032 * s, 0, F.shade(faceCol, 0.08), faceFam);
  for (const ex of [-0.056 * s, 0.056 * s]) {
    F.box(x + ex, y + 0.21 * s, z + 0.102 * s, 0.068 * s, 0.016 * s, 0.018 * s, 0, lidCol, 'wood');
  }
  F.box(x, y + 0.065 * s, z + 0.102 * s, 0.08 * s, 0.014 * s, 0.016 * s, 0, lidCol, 'wood');
  if (diodeCol) {
    F.box(x, y + 0.29 * s, z + 0.104 * s, 0.062 * s, 0.024 * s, 0.016 * s, 0, diodeCol, 'glow');
  }
}

/* ================================================================ PROMOTED & SCULPTED HAYRANT PIECES (14) */

FURN({
  key: 'hayrant_irori_hearth', name: 'Basalt and Larch Irori Hearth', culture: 'hayrant', tier: 'common', type: 'stove', role: 'hearth',
  setting: 'both', rooms: ['hall', 'kitchen', 'tavern', 'living'], anchor: 'floor', clearance: { front: 0.7, back: 0.7 },
  materials: ['stone', 'timber', 'metal', 'bronze', 'emissive'],
  w: 1.48, d: 1.48, h: 1.36, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 1.44, 0.16, 1.44, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.16, 0, 1.24, 0.10, 1.24, 0, F.col('larchDark'), 'wood');
    F.box(0, 0.26, 0, 0.92, 0.045, 0.92, 0, F.col('emberGlow'), 'glow');
    for (const sx of [-0.56, 0.56]) {
      F.box(sx, 0.26, 0, 0.095, 1.02, 0.095, 0, F.col('larch'), 'wood');
      F.beam(sx, 0.30, -0.32, sx, 0.62, 0, 0.06, 0.06, F.col('larchDark'), 'wood');
    }
    F.box(0, 1.28, 0, 1.32, 0.08, 0.12, 0, F.col('larchDark'), 'wood');
    F.rod(0, 0.68, 0, 0, 1.28, 0, 0.015, F.col('iron'), 'metal');
    F.box(0.04, 0.94, 0, 0.16, 0.045, 0.03, -0.25, F.col('bronze'), 'bronze'); /* jizaikagi fish hook */
    F.lathe(0, 0.42, 0, [[0.14, 0], [0.22, 0.10], [0.20, 0.22], [0.16, 0.25]], 0, F.col('iron'), 'metal', { nu: 16 });
    F.cyl(0, 0.67, 0, 0.18, 0.03, 0, F.col('bronze'), 'bronze', 16);
    F.lamp(0, 0.42, 0, 1.1, 8);
  }
});

FURN({
  key: 'hayrant_seismic_chime_rack', name: 'Nephrite Seismic Chime Rack', culture: 'hayrant', tier: 'court', type: 'shrine', job: 'worship',
  setting: 'both', rooms: ['shrine', 'hall', 'office', 'yard', 'sanctuary'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['stone', 'timber', 'jade', 'bronze', 'rope'],
  w: 1.38, d: 0.46, h: 1.72, variants: 1,
  build: function (F) {
    for (const sx of [-0.55, 0.55]) {
      F.box(sx, 0, 0, 0.20, 0.13, 0.42, 0, F.col('basalt'), 'stone');
      F.box(sx, 0.13, 0, 0.09, 1.48, 0.095, 0, F.col('larch'), 'wood');
    }
    F.box(0, 1.61, 0, 1.34, 0.10, 0.14, 0, F.col('bronze'), 'bronze');
    F.box(0, 0.28, 0, 1.02, 0.06, 0.08, 0, F.col('larchDark'), 'wood');
    for (let i = -2; i <= 2; i++) {
      const x = i * 0.21, hSlab = 0.66 - Math.abs(i) * 0.075, yTop = 1.49;
      F.rod(x, yTop, 0, x, 1.61, 0, 0.009, F.col('hempRope'), 'rope');
      /* L-shaped / chiming nephrite lithophone slabs */
      F.box(x, yTop - hSlab, 0, 0.13, hSlab, 0.036, 0, i % 2 === 0 ? F.col('nephrite') : F.col('jadeBright'), 'jade');
    }
  }
});

FURN({
  key: 'hayrant_inau_ancestor_shelf', name: 'Ancestor Mask and Willow Inau Shrine', culture: 'hayrant', tier: 'common', type: 'shrine',
  setting: 'indoor', rooms: ['hall', 'shrine', 'bedroom', 'living'], anchor: 'wall', clearance: { front: 0.6 },
  variants: 2, variantNames: ['bronze-court', 'kaen-clan'],
  materials: ['stone', 'timber', 'bronze', 'terracotta', 'ceramic', 'cloth'],
  w: 1.16, d: 0.52, h: 1.56,
  build: function (F) {
    F.box(0, 0, 0, 1.12, 0.14, 0.48, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.14, -0.02, 1.04, 0.64, 0.44, 0, F.col('larchDark'), 'wood');
    F.box(0, 0.78, 0, 1.16, 0.07, 0.50, 0, F.col('larch'), 'wood');
    F.box(0, 0.85, -0.18, 0.64, 0.70, 0.09, 0, F.col('basalt'), 'stone');
    hyFurn_closedEyeHead(F, 0, 0.94, -0.06, 1.0,
      F.variant === 0 ? F.col('bronze') : F.col('kaenTerra'),
      F.variant === 0 ? 'bronze' : 'terracotta', F.col('tarwood'), null);
    F.box(0, 1.32, -0.06, 0.28, 0.06, 0.18, 0, F.col('celadon'), 'ceramic');
    for (const sx of [-0.39, 0.39]) {
      F.lathe(sx, 0.85, 0.04, [[0.04, 0], [0.055, 0.05], [0.048, 0.09]], 0, F.col('kaenTerra'), 'terracotta', { nu: 12 });
      F.rod(sx, 0.94, 0.04, sx, 1.44, 0.04, 0.016, F.col('willowWhite'), 'wood');
      F.cone(sx, 1.24, 0.04, 0.078, 0.22, 0, F.col('willowWhite'), 'cloth', 10);
    }
    F.lathe(0, 0.85, 0.14, [[0.05, 0], [0.085, 0.06], [0.08, 0.09]], 0, F.col('celadon'), 'ceramic', { nu: 14 });
  }
});

FURN({
  key: 'hayrant_plaid_loom', name: 'Cave-Madder Highland Plaid Loom', culture: 'hayrant', tier: 'common', type: 'loom', job: 'weaving',
  setting: 'indoor', rooms: ['workshop', 'hall', 'living'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'timber', 'cloth', 'jade', 'rope'],
  w: 1.36, d: 0.68, h: 1.84, variants: 1,
  build: function (F) {
    for (const sx of [-0.56, 0.56]) {
      F.box(sx, 0, 0.04, 0.14, 0.11, 0.56, 0, F.col('basalt'), 'stone');
      F.beam(sx, 0.11, 0.22, sx, 1.75, -0.14, 0.085, 0.085, F.col('larch'), 'wood');
      F.beam(sx, 0.11, -0.18, sx, 1.12, -0.14, 0.065, 0.065, F.col('larchDark'), 'wood');
    }
    F.box(0, 1.75, -0.14, 1.32, 0.09, 0.12, 0, F.col('larchDark'), 'wood');
    F.box(0, 0.84, -0.02, 0.96, 0.88, 0.030, 0, F.col('plaidRed'), 'cloth');
    for (const sy of [1.02, 1.36]) F.box(0, sy, 0.014, 0.96, 0.12, 0.016, 0, F.col('plaidDark'), 'cloth');
    for (let i = -2; i <= 2; i++) {
      F.rod(i * 0.19, 0.40, 0.06, i * 0.19, 0.84, 0.01, 0.008, F.col('hempRope'), 'rope');
      F.box(i * 0.19, 0.24, 0.06, 0.078, 0.16, 0.052, 0, F.col('nephrite'), 'jade');
    }
  }
});

FURN({
  key: 'hayrant_kaen_jar', name: 'Kaen-Doki Highland Grain and Beer Jar', culture: 'hayrant', tier: 'common', type: 'vessel',
  setting: 'both', rooms: ['kitchen', 'storage', 'store', 'hall', 'shop', 'tavern'], anchor: 'floor', clearance: { front: 0.4 },
  variants: 2, variantNames: ['cord-marked', 'celadon-rim'],
  materials: ['stone', 'terracotta', 'ceramic', 'timber'],
  w: 0.66, d: 0.66, h: 0.94,
  build: function (F) {
    const rc = F.variant === 0 ? F.col('kaenTerra') : F.col('celadon');
    const rf = F.variant === 0 ? 'terracotta' : 'ceramic';
    F.cyl(0, 0, 0, 0.26, 0.10, 0, F.col('basaltDark'), 'stone', 14);
    F.lathe(0, 0.10, 0, [[0.14, 0], [0.22, 0.24], [0.28, 0.48], [0.25, 0.64], [0.29, 0.72]], 0, F.col('kaenTerra'), 'terracotta', { nu: 18 });
    for (let i = 0; i < 4; i++) {
      const a = i * F.TAU / 4;
      F.box(Math.cos(a) * 0.25, 0.78, Math.sin(a) * 0.25, 0.08, 0.16, 0.12, a, rc, rf);
    }
    F.cyl(0, 0.80, 0, 0.20, 0.045, 0, F.col('larchDark'), 'wood', 14);
  }
});

FURN({
  key: 'hayrant_saltpeter_vat', name: 'Mirabilis Saltpeter Leaching Vat', culture: 'hayrant', tier: 'common', type: 'workstation', job: 'alchemy',
  setting: 'both', rooms: ['workshop', 'yard'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['stone', 'timber', 'metal', 'bronze'],
  w: 1.32, d: 1.32, h: 1.06, variants: 1,
  build: function (F) {
    F.cyl(0, 0, 0, 0.61, 0.22, 0, F.col('basalt'), 'stone', 16);
    F.lathe(0, 0.22, 0, [[0.52, 0], [0.55, 0.34], [0.57, 0.68]], 0, F.col('tarwood'), 'wood', { nu: 18 });
    F.cyl(0, 0.44, 0, 0.568, 0.048, 0, F.col('iron'), 'metal', 18);
    F.cyl(0, 0.74, 0, 0.578, 0.048, 0, F.col('iron'), 'metal', 18);
    F.cyl(0, 0.86, 0, 0.50, 0.08, 0, F.col('nitreWhite'), 'stone', 16);
    F.blob(0, 0.96, 0, 0.34, 0.10, 0, F.col('nitreWhite'), 'stone');
    F.rod(0, 0.32, 0.52, 0, 0.32, 0.65, 0.030, F.col('bronze'), 'bronze');
  }
});

FURN({
  key: 'hayrant_larch_feast_table', name: 'Fur-Larch and Nephrite Feast Table', culture: 'hayrant', tier: 'common', type: 'table',
  setting: 'both', rooms: ['hall', 'parlour', 'tavern', 'office', 'living'], anchor: 'floor', clearance: { front: 0.6, back: 0.6 },
  materials: ['stone', 'timber', 'jade', 'ceramic'],
  w: 1.6, d: 0.78, h: 0.54, variants: 1,
  build: function (F) {
    for (const sx of [-0.60, 0.60]) {
      F.box(sx, 0, 0, 0.18, 0.40, 0.64, 0, F.col('basalt'), 'stone');
    }
    F.box(0, 0.18, 0, 1.12, 0.07, 0.12, 0, F.col('larchDark'), 'wood');
    F.box(0, 0.40, 0, 1.56, 0.09, 0.76, 0, F.col('larch'), 'wood');
    F.box(0, 0.49, 0, 0.98, 0.022, 0.22, 0, F.col('nephrite'), 'jade');
    for (const sx of [-0.48, 0.48]) {
      F.lathe(sx, 0.49, 0, [[0.05, 0], [0.09, 0.035], [0.085, 0.05]], 0, F.col('celadon'), 'ceramic', { nu: 14 });
    }
  }
});

FURN({
  key: 'hayrant_yak_pelt_mat', name: 'Yak-Fleece and Madder-Plaid Mat', culture: 'hayrant', tier: 'poor', type: 'seating',
  setting: 'indoor', rooms: ['hall', 'bedroom', 'parlour', 'living'], anchor: 'floor', clearance: { front: 0.4 },
  variants: 2, variantNames: ['yak-fleece', 'madder-plaid'],
  materials: ['cloth', 'hide'],
  w: 0.92, d: 0.76, h: 0.14,
  build: function (F) {
    F.box(0, 0, 0, 0.90, 0.038, 0.74, 0, F.col('plaidRed'), 'cloth');
    F.pillow(0, 0.088, 0, 0.80, 0.098, 0.64, 0, F.variant === 0 ? F.col('yakFur') : F.col('loess'), 'hide', { side: 0.35, puff: 0.4 });
  }
});

FURN({
  key: 'hayrant_larch_cruck_bed', name: 'Larch Cruck and Yak-Pelt Bunk', culture: 'hayrant', tier: 'common', type: 'bed',
  setting: 'indoor', rooms: ['bedroom', 'hall', 'living'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'hide', 'cloth', 'jade'],
  w: 1.16, d: 1.94, h: 0.88, variants: 1,
  build: function (F) {
    for (const sx of [-0.50, 0.50]) for (const sz of [-0.88, 0.88]) {
      F.box(sx, 0, sz, 0.10, 0.36, 0.10, 0, F.col('larchDark'), 'wood');
    }
    F.box(0, 0.36, 0.02, 1.12, 0.08, 1.86, 0, F.col('larch'), 'wood');
    F.pillow(0, 0.51, 0.04, 1.00, 0.14, 1.74, 0, F.col('yakFur'), 'hide', { side: 0.4, puff: 0.35 });
    F.bolster(0, 0.63, -0.68, 0.84, 0.098, 0, F.col('plaidRed'), 'cloth');
    F.box(0, 0, -0.92, 1.12, 0.88, 0.075, 0, F.col('larchDark'), 'wood');
    F.box(0, 0.60, -0.875, 0.22, 0.20, 0.028, 0, F.col('nephrite'), 'jade');
    F.box(0, 0.70, -0.858, 0.16, 0.014, 0.014, 0, F.col('tarwood'), 'wood'); /* closed-eye medallion bar */
  }
});

FURN({
  key: 'hayrant_insulator_rack', name: 'High-Voltage Porcelain Insulator Rack', culture: 'hayrant', tier: 'common', type: 'rack', job: 'pottery',
  setting: 'both', rooms: ['workshop', 'storage', 'store', 'yard'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'ceramic'],
  w: 1.34, d: 0.54, h: 1.62, variants: 1,
  build: function (F) {
    for (const sx of [-0.58, 0.58]) for (const sz of [-0.21, 0.21]) {
      F.box(sx, 0, sz, 0.08, 1.58, 0.08, 0, F.col('larchDark'), 'wood');
    }
    F.box(0, 0.14, -0.23, 1.24, 1.40, 0.035, 0, F.col('larchDark'), 'wood');
    for (const sy of [0.28, 0.80, 1.32]) {
      F.box(0, sy, 0, 1.30, 0.055, 0.48, 0, F.col('larch'), 'wood');
      for (let i = -2; i <= 2; i++) {
        const c = (i + Math.round(sy * 3)) % 2 === 0 ? F.col('porcelain') : F.col('celadon');
        F.lathe(i * 0.23, sy + 0.055, 0, [[0.078, 0], [0.045, 0.06], [0.074, 0.11], [0.042, 0.17], [0.066, 0.23]], 0, c, 'ceramic', { nu: 14 });
      }
    }
  }
});

FURN({
  key: 'hayrant_jade_lantern_post', name: 'Basalt and Nephrite Snow-Lantern', culture: 'hayrant', tier: 'common', type: 'lamp',
  setting: 'outdoor', rooms: ['street', 'yard', 'shrine'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['stone', 'jade', 'ceramic', 'emissive'],
  w: 0.64, d: 0.64, h: 1.66, variants: 1,
  build: function (F) {
    F.cyl(0, 0, 0, 0.29, 0.16, 0, F.col('basaltDark'), 'stone', 14);
    F.lathe(0, 0.16, 0, [[0.14, 0], [0.10, 0.44], [0.12, 0.88]], 0, F.col('basalt'), 'stone', { nu: 14 });
    F.cyl(0, 1.04, 0, 0.23, 0.08, 0, F.col('basaltDark'), 'stone', 14);
    F.cyl(0, 1.12, 0, 0.15, 0.26, 0, F.col('jadeBright'), 'jade', 8);
    F.cyl(0, 1.16, 0, 0.095, 0.18, 0, F.col('lampGlow'), 'glow', 10);
    F.cone(0, 1.38, 0, 0.31, 0.28, 0, F.col('celadon'), 'ceramic', 8);
    F.lamp(0, 1.24, 0, 1.2, 10);
  }
});

FURN({
  key: 'hayrant_nephrite_saw_bench', name: 'Nephrite Pendulum Wire-Saw Bench', culture: 'hayrant', tier: 'common', type: 'workstation', job: 'masonry',
  setting: 'both', rooms: ['workshop', 'yard'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'timber', 'jade', 'bronze'],
  w: 1.54, d: 0.88, h: 1.48, variants: 1,
  build: function (F) {
    for (const sx of [-0.64, 0.64]) for (const sz of [-0.34, 0.34]) {
      F.box(sx, 0, sz, 0.11, 0.66, 0.11, 0, F.col('larchDark'), 'wood');
    }
    F.box(0, 0.66, 0, 1.48, 0.10, 0.80, 0, F.col('basalt'), 'stone');
    F.box(-0.06, 0.76, 0, 0.62, 0.32, 0.44, 0, F.col('nephrite'), 'jade');
    F.box(0.34, 0.76, 0.03, 0.16, 0.26, 0.38, 0.06, F.col('jadeBright'), 'jade');
    for (const sx of [-0.64, 0.64]) F.box(sx, 0.76, -0.30, 0.09, 0.65, 0.09, 0, F.col('larch'), 'wood');
    F.box(0, 1.41, -0.30, 1.42, 0.07, 0.10, 0, F.col('larchDark'), 'wood');
    F.rod(-0.50, 0.94, 0, 0.50, 0.94, 0, 0.010, F.col('bronze'), 'bronze');
    for (const sx of [-0.48, 0.48]) F.rod(sx, 0.94, 0, sx * 0.85, 1.41, -0.30, 0.012, F.col('larch'), 'wood');
  }
});

FURN({
  key: 'hayrant_head_totem_post', name: 'Cyber-Syncretic Two-Head Ancestor Totem Post', culture: 'hayrant', tier: 'court', type: 'shrine',
  setting: 'both', rooms: ['hall', 'shrine', 'office', 'parlour', 'tavern', 'workshop', 'sanctuary'], anchor: 'floor', clearance: { front: 0.7 },
  variants: 2, variantNames: ['bronze-celadon', 'nephrite-kaen'],
  materials: ['stone', 'metal', 'cloth', 'timber', 'bronze', 'jade', 'ceramic', 'terracotta', 'gold', 'emissive'],
  w: 0.74, d: 0.64, h: 2.24,
  build: function (F) {
    const mHead1 = F.variant === 0 ? F.col('bronze') : F.col('nephrite');
    const mFam1 = F.variant === 0 ? 'bronze' : 'jade';
    const mHead2 = F.variant === 0 ? F.col('celadon') : F.col('kaenTerra');
    const mFam2 = F.variant === 0 ? 'ceramic' : 'terracotta';
    F.cyl(0, 0, 0, 0.31, 0.12, 0, F.col('basaltDark'), 'stone', 8);
    F.cyl(0, 0.12, 0, 0.25, 0.11, 0, F.col('pewter'), 'metal', 12);
    F.cyl(0, 0.23, 0, 0.21, 0.09, 0, F.col('mazeGold'), 'cloth', 12);
    F.cyl(0, 0.32, 0, 0.145, 1.66, 0, F.col('tarwood'), 'wood', 12);
    F.rod(0, 0.23, -0.19, 0, 1.98, -0.19, 0.024, F.col('bronze'), 'bronze');
    for (const sx of [-0.27, 0.27]) {
      F.box(sx, 0.54, 0, 0.22, 0.28, 0.032, 0, F.col('tarwood'), 'wood');
      F.box(sx, 0.57, 0.028, 0.15, 0.18, 0.016, 0, F.col('mazeGold'), 'cloth');
      F.box(sx, 0.64, 0.046, 0.10, 0.024, 0.012, 0, F.col('cyberCyan'), 'glow');
    }
    hyFurn_closedEyeHead(F, 0, 0.44, 0.08, 1.05, mHead1, mFam1, F.col('tarwood'), F.col('cyberCyan'));
    for (const sx of [-0.15, 0.15]) F.cyl(sx, 0.64, 0.08, 0.026, 0.04, 0, F.col('gold'), 'gold', 10);
    F.cyl(0, 0.92, 0, 0.19, 0.07, 0, F.col('celadon'), 'ceramic', 14);
    F.box(0, 0.99, -0.02, 0.64, 0.055, 0.09, 0, F.col('bronze'), 'bronze');
    for (const sx of [-0.25, 0.25]) {
      F.lathe(sx, 1.045, -0.02, [[0.06, 0], [0.038, 0.05], [0.055, 0.10], [0.048, 0.14]], 0, F.col('celadon'), 'ceramic', { nu: 12 });
    }
    for (const sx of [-0.26, 0.26]) {
      F.box(sx, 1.34, 0, 0.20, 0.26, 0.032, 0, F.col('tarwood'), 'wood');
      F.box(sx, 1.37, 0.028, 0.13, 0.15, 0.016, 0, F.col('mazeCyan'), 'cloth');
    }
    hyFurn_closedEyeHead(F, 0, 1.22, 0.08, 0.98, mHead2, mFam2, F.col('tarwood'), F.col('cyberCyan'));
    F.cyl(0, 1.98, 0, 0.19, 0.07, 0, F.col('bronze'), 'bronze', 14);
    F.cyl(0, 2.05, 0, 0.125, 0.12, 0, F.col('cyberCyan'), 'glow', 12);
    F.cyl(0, 2.17, 0, 0.175, 0.07, 0, F.col('celadon'), 'ceramic', 14);
    F.lamp(0, 2.11, 0.06, 0.95, 7);
  }
});

FURN({
  key: 'hayrant_formline_chest', name: 'Kerf-Bent Fur-Larch Formline Clan Chest', culture: 'hayrant', tier: 'common', type: 'storage', role: 'chest',
  setting: 'indoor', rooms: ['bedroom', 'hall', 'storage', 'store', 'parlour', 'office'], anchor: 'wall', clearance: { front: 0.6 },
  variants: 2, variantNames: ['madder-nephrite', 'celadon-bronze'],
  materials: ['timber', 'cloth', 'jade', 'ceramic', 'bronze'],
  w: 1.22, d: 0.62, h: 0.68,
  build: function (F) {
    for (const sx of [-0.48, 0.48]) F.box(sx, 0, 0, 0.13, 0.08, 0.56, 0, F.col('tarwood'), 'wood');
    F.box(0, 0.08, 0, 1.14, 0.46, 0.56, 0, F.col('larch'), 'wood');
    F.box(0, 0.54, 0, 1.20, 0.13, 0.60, 0, F.col('larchDark'), 'wood');
    F.box(0, 0.16, 0.282, 0.90, 0.30, 0.016, 0, F.col('tarwood'), 'wood');
    for (const sx of [-0.24, 0.24]) {
      F.box(sx, 0.21, 0.298, 0.28, 0.20, 0.016, 0, F.col('plaidRed'), 'cloth');
      F.box(sx, 0.24, 0.314, 0.18, 0.12, 0.014, 0, F.variant === 0 ? F.col('nephrite') : F.col('celadon'), F.variant === 0 ? 'jade' : 'ceramic');
      F.box(sx, 0.29, 0.330, 0.12, 0.018, 0.012, 0, F.col('bronze'), 'bronze'); /* sleeping closed-eye formline */
    }
    F.box(0, 0.47, 0.302, 0.11, 0.13, 0.022, 0, F.col('bronze'), 'bronze');
    for (const sx of [-0.48, 0.48]) for (const sy of [0.16, 0.44]) {
      F.box(sx, sy, 0.286, 0.055, 0.055, 0.018, 0, F.col('jadeBright'), 'jade');
    }
  }
});

/* ================================================================ NEW HAYRANT PIECES (8) */

FURN({
  key: 'hy_mirabilis_transit_scope', name: 'Mirabilis Brass and Nephrite Pass Transit Scope', culture: 'hayrant', tier: 'court', type: 'workstation', job: 'scribing',
  setting: 'both', rooms: ['office', 'study', 'yard', 'guardroom'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'metal', 'bronze', 'jade', 'glass', 'cloth'],
  w: 0.94, d: 0.92, h: 1.66, variants: 1,
  build: function (F) {
    const lr = F.col('larch'), br = F.col('bronze'), jd = F.col('nephrite');
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3 + 0.2;
      const bx = Math.cos(a) * 0.40, bz = Math.sin(a) * 0.40;
      F.rod(bx, 0, bz, bx * 0.22, 1.08, bz * 0.22, 0.032, lr, 'wood');
      F.cone(bx, 0, bz, 0.036, 0.09, 0, F.col('iron'), 'metal', 8);
    }
    F.cyl(0, 1.06, 0, 0.16, 0.06, 0, br, 'bronze', 18);
    for (const sx of [-0.11, 0.11]) F.box(sx, 1.12, 0, 0.04, 0.30, 0.08, 0, br, 'bronze');
    F.cyl(0.14, 1.36, 0, 0.09, 0.025, 0, br, 'bronze', 16);
    F.tube([[0, 1.38, -0.34], [0, 1.44, 0], [0, 1.50, 0.34]], t => 0.042 + 0.024 * t, br, 'bronze', { seg: 14 });
    F.cyl(0, 1.50, 0.35, 0.062, 0.02, Math.PI / 2, F.col('cyberCyan'), 'glass', 14);
    F.box(0, 1.16, 0, 0.12, 0.05, 0.12, 0, jd, 'jade');
    F.decal(0, 0.56, 0.22, 0.28, 0.22, 0, 'hy_transit_utari',
      hyFurn_paintUtariBoard('road:measure~utari', F.css(F.col('porcelain')), F.css(br), F.css(F.col('tarwood')), F.css(F.col('plaidRed')), 7), 'cloth');
  }
});

FURN({
  key: 'hy_hv_insulator_kiln_cradle', name: 'Mirabilis High-Voltage Insulator Firing Cradle', culture: 'hayrant', tier: 'common', type: 'workstation', job: 'pottery',
  setting: 'both', rooms: ['workshop', 'yard', 'storage'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'terracotta', 'ceramic', 'metal', 'cloth'],
  w: 1.48, d: 0.88, h: 1.18, variants: 1,
  build: function (F) {
    const ba = F.col('basalt'), tc = F.col('kaenTerra'), cel = F.col('celadon'), pc = F.col('porcelain');
    F.box(0, 0, 0, 1.44, 0.18, 0.84, 0, ba, 'stone');
    for (const sx of [-0.52, 0.52]) F.cyl(sx, 0.02, 0.41, 0.08, 0.04, Math.PI / 2, F.col('iron'), 'metal', 12);
    F.box(0, 0.18, 0, 1.36, 0.12, 0.76, 0, tc, 'terracotta');
    for (let r = 0; r < 2; r++) for (let c = -1; c <= 1; c++) {
      const x = c * 0.38, z = -0.18 + r * 0.36;
      const col = (c + r) % 2 === 0 ? cel : pc;
      F.rod(x, 0.30, z, x, 1.14, z, 0.022, F.col('iron'), 'metal');
      F.lathe(x, 0.34, z, [
        [0.12, 0], [0.06, 0.11], [0.115, 0.22], [0.055, 0.34], [0.11, 0.46], [0.052, 0.58], [0.10, 0.72], [0.065, 0.80]
      ], 0, col, 'ceramic', { nu: 16 });
    }
    F.decal(0, 0.04, 0.425, 0.46, 0.18, 0, 'hy_kiln_cradle_lbl',
      hyFurn_paintUtariBoard('house:bowl~utari', F.css(pc), F.css(tc), F.css(F.col('tarwood')), F.css(tc), 11), 'cloth');
  }
});

FURN({
  key: 'hy_yaodong_kang_platform', name: 'Loess Yaodong Heated Kang Sleeping Platform', culture: 'hayrant', tier: 'common', type: 'bed',
  setting: 'indoor', rooms: ['bedroom', 'living', 'hall'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['plaster', 'stone', 'timber', 'hide', 'cloth', 'jade', 'emissive'],
  w: 1.92, d: 1.44, h: 0.86, variants: 1,
  build: function (F) {
    const ls = F.col('loess'), lr = F.col('larch');
    F.box(0, 0, -0.02, 1.88, 0.44, 1.38, 0, ls, 'plaster');
    F.box(0, 0, -0.68, 1.90, 0.86, 0.08, 0, F.shade(ls, -0.08), 'plaster');
    F.box(0, 0.40, 0.65, 1.92, 0.08, 0.08, 0, lr, 'wood');
    F.box(-0.56, 0.08, 0.675, 0.26, 0.22, 0.03, 0, F.col('basaltDark'), 'stone');
    F.box(-0.56, 0.12, 0.692, 0.16, 0.10, 0.015, 0, F.col('emberGlow'), 'glow');
    F.pillow(0.32, 0.50, 0.04, 1.12, 0.12, 1.18, 0, F.col('yakFur'), 'hide', { side: 0.35, puff: 0.32 });
    F.bolster(0.32, 0.60, -0.44, 0.88, 0.095, 0, F.col('plaidRed'), 'cloth');
    /* Low kang tea-table over the warm flue */
    F.box(-0.52, 0.44, -0.04, 0.58, 0.24, 0.46, 0, F.col('larchDark'), 'wood');
    F.box(-0.52, 0.68, -0.04, 0.36, 0.02, 0.18, 0, F.col('nephrite'), 'jade');
  }
});

FURN({
  key: 'hy_sheritu_saw_frame', name: 'Sheritu Water-Powered Larch Pit-Saw Frame', culture: 'hayrant', tier: 'common', type: 'workstation', job: 'carpentry',
  setting: 'both', rooms: ['workshop', 'yard'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'metal', 'bronze', 'stone'],
  w: 1.84, d: 0.96, h: 1.78, variants: 1,
  build: function (F) {
    const lr = F.col('larch'), ld = F.col('larchDark'), ir = F.col('iron'), br = F.col('bronze');
    for (const sx of [-0.76, 0.76]) {
      F.box(sx, 0, 0, 0.18, 0.14, 0.88, 0, F.col('basalt'), 'stone');
      for (const sz of [-0.34, 0.34]) F.box(sx, 0.14, sz, 0.10, 0.64, 0.10, 0, ld, 'wood');
    }
    F.box(0, 0.72, 0, 1.80, 0.10, 0.76, 0, ld, 'wood');
    /* Squared fur-larch cant log on carriage + vertical reciprocating sash-saw frame */
    F.box(0.06, 0.82, 0, 1.56, 0.28, 0.30, 0, lr, 'wood');
    for (const sz of [-0.38, 0.38]) F.box(-0.14, 0.76, sz, 0.10, 0.98, 0.10, 0, ld, 'wood');
    F.box(-0.14, 1.68, 0, 0.14, 0.10, 0.90, 0, ld, 'wood');
    for (const sz of [-0.24, 0.24]) F.rod(-0.14, 0.56, sz, -0.14, 1.62, sz, 0.018, ir, 'metal');
    for (let b = -1; b <= 1; b++) F.box(-0.14, 0.62, b * 0.08, 0.09, 0.96, 0.012, 0, F.col('pewter'), 'metal');
    F.cyl(-0.14, 0.36, 0, 0.18, 0.06, Math.PI / 2, br, 'bronze', 16);
  }
});

FURN({
  key: 'hy_utari_elder_dais', name: 'Utari Clan-Elder Inau and Yak-Pelt Dais', culture: 'hayrant', tier: 'court', type: 'chair',
  setting: 'indoor', rooms: ['hall', 'office', 'parlour', 'sanctuary', 'court'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['stone', 'timber', 'hide', 'cloth', 'jade', 'bronze'],
  w: 1.28, d: 0.92, h: 1.54, variants: 1,
  build: function (F) {
    const ba = F.col('basaltDark'), tw = F.col('tarwood'), lr = F.col('larch'), jd = F.col('nephrite');
    F.box(0, 0, 0, 1.26, 0.18, 0.90, 0, ba, 'stone');
    F.box(0, 0.18, -0.06, 0.96, 0.30, 0.72, 0, tw, 'wood');
    F.pillow(0, 0.53, -0.04, 0.86, 0.11, 0.64, 0, F.col('yakFur'), 'hide', { side: 0.4, puff: 0.38 });
    for (const sx of [-0.46, 0.46]) F.box(sx, 0.48, -0.04, 0.09, 0.26, 0.66, 0, lr, 'wood');
    F.box(0, 0.48, -0.40, 1.00, 0.98, 0.08, 0, tw, 'wood');
    hyFurn_closedEyeHead(F, 0, 1.08, -0.34, 0.90, jd, 'jade', tw, null);
    F.box(0, 1.42, -0.38, 0.64, 0.10, 0.10, 0, F.col('bronze'), 'bronze');
    for (const sx of [-0.56, 0.56]) {
      F.rod(sx, 0.18, -0.28, sx, 1.38, -0.28, 0.018, F.col('willowWhite'), 'wood');
      F.cone(sx, 1.14, -0.28, 0.08, 0.24, 0, F.col('willowWhite'), 'cloth', 10);
    }
    F.decal(0, 0.68, -0.352, 0.46, 0.32, 0, 'hy_elder_dais_utari',
      hyFurn_paintUtariBoard('official:great~utari', F.css(F.col('plaidRed')), F.css(F.col('bronze')), F.css(F.col('willowWhite')), F.css(F.col('gold')), 17), 'cloth');
  }
});

FURN({
  key: 'hy_pu_stilted_grain_chest', name: 'Pu Rat-Baffle Stilted Clan Grain Ark', culture: 'hayrant', tier: 'common', type: 'storage',
  setting: 'both', rooms: ['storage', 'store', 'kitchen', 'yard'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['stone', 'timber', 'bronze', 'cloth'],
  w: 1.36, d: 0.84, h: 1.48, variants: 1,
  build: function (F) {
    const lr = F.col('larch'), ld = F.col('larchDark'), ba = F.col('basalt');
    for (const sx of [-0.50, 0.50]) for (const sz of [-0.26, 0.26]) {
      F.cyl(sx, 0, sz, 0.065, 0.46, 0, ld, 'wood', 10);
      /* Iconic mushroom-cap stone rat-baffle collar! */
      F.lathe(sx, 0.44, sz, [[0.065, 0], [0.16, 0.04], [0.15, 0.09], [0.06, 0.11]], 0, ba, 'stone', { nu: 14 });
    }
    F.box(0, 0.55, 0, 1.28, 0.64, 0.74, 0, lr, 'wood');
    F.hipRoof(0, 1.19, 0, 1.36, 0.29, 0.84, 0, ld, 'wood');
    F.box(0, 0.72, 0.375, 0.32, 0.36, 0.025, 0, ld, 'wood');
    F.box(0.11, 0.86, 0.395, 0.055, 0.08, 0.025, 0, F.col('bronze'), 'bronze');
    F.decal(-0.38, 0.74, 0.376, 0.32, 0.28, 0, 'hy_pu_ark_mushroom',
      hyFurn_paintUtariBoard('house:mushroom', F.css(F.col('porcelain')), F.css(ld), F.css(F.col('tarwood')), F.css(F.col('plaidRed')), 21), 'cloth');
  }
});

FURN({
  key: 'hy_buckwheat_mash_tun', name: 'Highland Buckwheat and Millet Beer Mash Tun', culture: 'hayrant', tier: 'common', type: 'workstation', job: 'brewing',
  setting: 'both', rooms: ['workshop', 'kitchen', 'tavern', 'cellar'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['stone', 'timber', 'metal', 'bronze', 'food', 'terracotta'],
  w: 1.26, d: 1.18, h: 1.28, variants: 1,
  build: function (F) {
    const lr = F.col('larch'), ir = F.col('iron'), br = F.col('bronze');
    for (const sx of [-0.36, 0.36]) F.box(sx, 0, 0, 0.18, 0.14, 1.02, 0, F.col('basalt'), 'stone');
    F.lathe(0, 0.14, 0, [[0.46, 0], [0.52, 0.42], [0.49, 0.84]], 0, lr, 'wood', { nu: 18 });
    F.cyl(0, 0.34, 0, 0.524, 0.045, 0, ir, 'metal', 18);
    F.cyl(0, 0.76, 0, 0.512, 0.045, 0, ir, 'metal', 18);
    F.cyl(0, 0.90, 0, 0.44, 0.06, 0, F.col('buckwheat'), 'food', 16);
    /* Long larch mash-oar & bronze spigot + Kaen tasting cup */
    F.rod(-0.44, 0.96, -0.28, 0.48, 1.26, 0.32, 0.022, F.col('larchDark'), 'wood');
    F.rod(0, 0.28, 0.48, 0, 0.28, 0.59, 0.026, br, 'bronze');
    F.lathe(0, 0, 0.52, [[0.06, 0], [0.09, 0.12], [0.08, 0.18]], 0, F.col('kaenTerra'), 'terracotta', { nu: 12 });
  }
});

FURN({
  key: 'hy_pass_customs_barrier', name: 'Outer Wall Pass Customs Toll Barrier and Tally Box', culture: 'hayrant', tier: 'common', type: 'stall', job: 'customs',
  setting: 'outdoor', rooms: ['yard', 'street', 'guardroom'], anchor: 'floor', clearance: { front: 0.9, back: 0.9 },
  materials: ['stone', 'timber', 'metal', 'bronze', 'cloth'],
  w: 2.24, d: 0.78, h: 1.42, variants: 1,
  build: function (F) {
    const ba = F.col('basalt'), lr = F.col('larch'), td = F.col('tarwood'), rd = F.col('plaidRed');
    F.box(-0.68, 0, 0, 0.52, 0.26, 0.68, 0, ba, 'stone');
    for (const sz of [-0.14, 0.14]) F.box(-0.68, 0.26, sz, 0.14, 0.94, 0.10, 0, td, 'wood');
    /* Counterweighted red-and-black striped larch pass barrier arm + toll warden's post */
    F.box(-0.96, 0.88, 0, 0.32, 0.28, 0.26, 0, F.col('iron'), 'metal');
    for (let s = 0; s < 5; s++) {
      F.box(-0.42 + s * 0.34, 0.96, 0, 0.34, 0.09, 0.09, 0, s % 2 === 0 ? rd : td, 'wood');
    }
    F.box(0.86, 0, 0, 0.36, 0.96, 0.44, 0, ba, 'stone');
    F.lathe(0.86, 1.18, 0, [[0.09, 0], [0.06, 0.12], [0.02, 0.16]], 0, F.col('bronze'), 'bronze', { nu: 14 });
    F.box(0.86, 0.96, 0, 0.28, 0.44, 0.06, 0, lr, 'wood');
    F.decal(-0.68, 0.36, 0.348, 0.44, 0.42, 0, 'hy_pass_barrier_sign',
      hyFurn_paintUtariBoard('office:gate~utari', F.css(F.col('porcelain')), F.css(rd), F.css(td), F.css(rd), 29), 'cloth');
  }
});
