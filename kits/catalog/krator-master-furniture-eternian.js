/* ======================================================================
   Eternian & Battered Isle Masterwork Catalog Furniture (48 pieces):
     - Eternal State ('eternian', 42 pieces): 24 upgraded core poor, common,
       court & frontier pieces + 18 regional/civic/guild pieces spanning the
       Withdrawn Court, Pneumatic Dispatch, Talking-Head Terminals, Anker
       Perpetual Horologium (Sun + Gas Giant + 6 Moons, 0 planets), Lux
       celadon potteries, Tone sparkling-wine & urushi lacquerworks, Mulberry
       block-printing, Hall of Names Censorate, Farside kelp/lime coast, and
       Farport Ma-Ge bonded treaty counters.
       HARD LAW: 100% closed horizontal eyelids on all Eternian ancestor
       masks/heads/medallions, 0% sun-rays!
     - Battered Isle ('battered_isle', 6 pieces): Anti-Sanctum Unpainted
       Exile furniture — chiselled-blank stone lintels, wide open-eyed wooden
       ship figureheads, forbidden Latin capitals paired with phonetic sa-ma,
       scoria basalt, drift-oak, and seamount cupronickel (0% Heirs gold!).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('eternian', { name: 'Eternians', pack: null,
  influences: 'Art Deco, Gothic, the Qing paper state, Song/Goryeo celadon, Edo urushi; the Ancients copied by hand',
  materials: 'dark timber, celadon glaze, lime white, bronze, urushi lacquer, alabaster, onyx, linen, mulberry paper, coral-lime, nacre',
  palette: {
    timber: 0x4a3426, timberLight: 0x6e5038, lime: 0xe8e2d4, celadon: 0x8fb8a0, celadonDark: 0x6a9a82, bronze: 0x9c7a3c,
    gold: 0xd8b24a, black: 0x141416, green: 0x3f8a5a, linen: 0xe6dfcf, paper: 0xf0e8d6, terracotta: 0xb06a44,
    lead: 0x6e7278, ember: 0xd9762c, flame: 0xffb04a, stone: 0xb8b0a0,
    reed: 0xb8a476, silt: 0x9a8a6e, block: 0xd4ccb8, alabaster: 0xefe7d6, alabasterLit: 0xffe6bc, onyx: 0x2c2a2e,
    gunmetal: 0x4a5058, silver: 0xc9ccd2,
    urushiBlack: 0x171416, urushiRed: 0xa62c22, vermilion: 0xc83828, cobalt: 0x1e4478, porcelain: 0xf2efe8,
    cyanGlow: 0x6ff2ff, kelpBrown: 0x4e4228, kelpOlive: 0x586232, coralLime: 0xf0ede4, nacreShell: 0xe8e4ee,
    mulberry: 0xf4ecda, wineBottle: 0x284c34, teak: 0x5c3c26
  } });

FURN_CULTURE('battered_isle', { name: 'Battered Isle (Unpainted Exiles)', pack: null,
  influences: 'Anti-Sanctum maritime exiles, basalt scoria sea-cliffs, wrecked Nine-Hull timbers, contraband Latin presses & cupronickel forges',
  materials: 'volcanic scoria, chiselled grey basalt, salted hull-teak, drift-oak, cupronickel, nickel-steel, wood-ash lye, coarse sailcloth',
  palette: {
    scoria: 0x2e2c30, scoriaDark: 0x1e1d20, basaltAsh: 0x6c6e72, chiselPale: 0x929498,
    hullTeak: 0x543c2a, driftOak: 0x765c44, tarTimber: 0x28221e,
    nickelSteel: 0xb4bcc2, cupronickel: 0x9ea89e, ironDark: 0x34383c, bronzeGong: 0x8e7444,
    sailcloth: 0xdcd4c0, pamphletPaper: 0xeae2ce, lyeWhite: 0xe8e8e2, inkBlack: 0x18181a,
    figOchre: 0xb87438, figRed: 0x9e3428, figIndigo: 0x284464, eyeWhite: 0xf4f2ec,
    kelpTar: 0x3e3a28, ember: 0xdc6e26, moltenNickel: 0xffa84c, terracotta: 0xa86240, rope: 0xa68e62
  } });
/* END PALETTE */

function etFurn_tryKscript(ctx, text, x, y, size, opts) {
  if (typeof ETSCRIPT !== 'undefined' && typeof KSCRIPT !== 'undefined' && typeof Path2D !== 'undefined') {
    try {
      KSCRIPT.draw(ctx, 'eternian', text, x, y, size, opts || {});
      return true;
    } catch (_e) { /* software canvas fallback below */ }
  }
  return false;
}

function etFurn_drawGlyphStrokeCol(ctx, cx, yTop, colH, nGlyphs, strokeCol, samaCol, seed) {
  const step = colH / Math.max(1, nGlyphs);
  ctx.strokeStyle = strokeCol;
  ctx.fillStyle = strokeCol;
  for (let i = 0; i < nGlyphs; i++) {
    const gy = yTop + (i + 0.5) * step;
    const r = Math.min(step * 0.34, 18);
    const pat = (seed * 7 + i * 13) % 6;
    ctx.lineWidth = Math.max(1.6, r * 0.24);
    ctx.beginPath();
    ctx.moveTo(cx - r * 0.85, gy - r * 0.55);
    ctx.lineTo(cx + r * 0.85, gy - r * 0.55);
    if (pat === 0 || pat === 3) {
      ctx.strokeRect(cx - r * 0.65, gy - r * 0.2, r * 1.3, r * 0.82);
      ctx.moveTo(cx, gy - r * 0.78); ctx.lineTo(cx, gy + r * 0.72);
    } else if (pat === 1 || pat === 4) {
      ctx.moveTo(cx, gy - r * 0.55); ctx.lineTo(cx - r * 0.75, gy + r * 0.68);
      ctx.moveTo(cx, gy - r * 0.2); ctx.lineTo(cx + r * 0.78, gy + r * 0.68);
      ctx.moveTo(cx - r * 0.5, gy + r * 0.15); ctx.lineTo(cx + r * 0.5, gy + r * 0.15);
    } else {
      ctx.arc(cx, gy + r * 0.12, r * 0.58, 0, Math.PI * 2);
      ctx.moveTo(cx - r * 0.72, gy + r * 0.12); ctx.lineTo(cx + r * 0.72, gy + r * 0.12);
    }
    ctx.stroke();
    if (samaCol && i % 2 === 1) {
      ctx.strokeStyle = samaCol;
      ctx.lineWidth = Math.max(1.2, r * 0.18);
      ctx.beginPath();
      ctx.moveTo(cx + r * 0.92, gy + r * 0.2);
      ctx.lineTo(cx + r * 1.25, gy + r * 0.45);
      ctx.lineTo(cx + r * 0.95, gy + r * 0.7);
      ctx.stroke();
      ctx.strokeStyle = strokeCol;
    }
  }
}

function etFurn_drawClosedEyeSeal(ctx, cx, cy, R, rimCol, faceCol, slitCol) {
  ctx.fillStyle = faceCol;
  ctx.beginPath(); ctx.arc(cx, cy, R, 0, Math.PI * 2); ctx.fill();
  ctx.strokeStyle = rimCol;
  ctx.lineWidth = Math.max(1.6, R * 0.14);
  ctx.beginPath(); ctx.arc(cx, cy, R * 0.92, 0, Math.PI * 2); ctx.stroke();
  /* closed horizontal eyelids + calm nose bridge: 0 open pupils, 0 sun-rays */
  ctx.strokeStyle = slitCol;
  ctx.lineWidth = Math.max(1.8, R * 0.15);
  for (const sx of [-1, 1]) {
    ctx.beginPath();
    ctx.moveTo(cx + sx * R * 0.16, cy - R * 0.08);
    ctx.lineTo(cx + sx * R * 0.62, cy - R * 0.08);
    ctx.stroke();
  }
  ctx.lineWidth = Math.max(1.3, R * 0.1);
  ctx.beginPath();
  ctx.moveTo(cx, cy - R * 0.34); ctx.lineTo(cx, cy + R * 0.28);
  ctx.moveTo(cx - R * 0.24, cy + R * 0.46); ctx.lineTo(cx + R * 0.24, cy + R * 0.46);
  ctx.stroke();
}

function etFurn_paintStatePlaque(text, bgCss, frameCss, inkCss, sealCss, seed) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    const pad = Math.max(3, Math.min(W, H) * 0.08);
    ctx.strokeStyle = frameCss;
    ctx.lineWidth = Math.max(2, Math.min(W, H) * 0.06);
    ctx.strokeRect(pad, pad, W - pad * 2, H - pad * 2);
    const vertical = H >= W * 1.15;
    if (vertical) {
      etFurn_drawClosedEyeSeal(ctx, W * 0.5, pad + Math.min(W * 0.28, H * 0.16), Math.min(W * 0.22, H * 0.11), frameCss, bgCss, inkCss);
      const y0 = pad + H * 0.26;
      if (!etFurn_tryKscript(ctx, text, W * 0.34, y0, Math.min(W * 0.32, (H - y0 - pad) * 0.42), { dir: 'ttb', color: inkCss })) {
        etFurn_drawGlyphStrokeCol(ctx, W * 0.5, y0, H - y0 - pad * 1.4, 3, inkCss, sealCss, seed);
      }
    } else {
      etFurn_drawClosedEyeSeal(ctx, pad + H * 0.36, H * 0.5, H * 0.26, frameCss, bgCss, inkCss);
      if (!etFurn_tryKscript(ctx, text, pad + H * 0.72, H * 0.24, H * 0.5, { color: inkCss })) {
        const cols = 3;
        for (let c = 0; c < cols; c++) {
          etFurn_drawGlyphStrokeCol(ctx, pad + H * 0.85 + c * ((W - pad * 2 - H * 0.8) / cols), pad * 1.5, H - pad * 3, 1, inkCss, null, seed + c);
        }
      }
    }
  };
}

function etFurn_paintBatteredBroadsheet(bgCss, inkCss, redCss, chartMode) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    const pad = Math.max(3, Math.min(W, H) * 0.07);
    ctx.strokeStyle = inkCss;
    ctx.lineWidth = Math.max(1.6, Math.min(W, H) * 0.03);
    ctx.strokeRect(pad, pad, W - pad * 2, H - pad * 2);
    if (chartMode) {
      /* Bathymetric seamount contour rings + 90-second tsunami drawdown rays + bold Latin stroke bars */
      const cx = W * 0.56, cy = H * 0.52;
      ctx.strokeStyle = redCss;
      for (let r = 1; r <= 3; r++) {
        ctx.beginPath(); ctx.arc(cx, cy, Math.min(W, H) * 0.11 * r, 0, Math.PI * 2); ctx.stroke();
      }
      ctx.strokeStyle = inkCss;
      ctx.beginPath();
      ctx.moveTo(pad * 1.5, H * 0.28); ctx.lineTo(W * 0.38, H * 0.34); ctx.lineTo(W * 0.32, H * 0.68); ctx.lineTo(pad * 1.5, H * 0.78);
      ctx.stroke();
      /* Latin 'IX' & 'XC' geometric block strokes (works identically with or without font engine) */
      const lx = pad * 1.8, ly = pad * 1.8, lh = H * 0.16;
      ctx.lineWidth = Math.max(2, lh * 0.16);
      ctx.beginPath();
      ctx.moveTo(lx, ly); ctx.lineTo(lx, ly + lh);
      ctx.moveTo(lx + lh * 0.4, ly); ctx.lineTo(lx + lh * 1.1, ly + lh);
      ctx.moveTo(lx + lh * 1.1, ly); ctx.lineTo(lx + lh * 0.4, ly + lh);
      ctx.stroke();
    } else {
      /* Contraband Latin capitals ('FREE') in geometric strokes + phonetic sa-ma column */
      ctx.strokeStyle = redCss;
      const yH = pad * 1.7, hL = H * 0.20, x0 = pad * 1.8, step = (W - pad * 3.6) / 4;
      ctx.lineWidth = Math.max(2.2, hL * 0.15);
      for (let k = 0; k < 4; k++) {
        const x = x0 + k * step;
        ctx.beginPath();
        ctx.moveTo(x, yH + hL); ctx.lineTo(x, yH); ctx.lineTo(x + step * 0.62, yH);
        ctx.moveTo(x, yH + hL * 0.5); ctx.lineTo(x + step * 0.5, yH + hL * 0.5);
        if (k >= 2) { ctx.moveTo(x, yH + hL); ctx.lineTo(x + step * 0.62, yH + hL); }
        if (k === 1) { ctx.moveTo(x + step * 0.58, yH); ctx.lineTo(x + step * 0.58, yH + hL * 0.5); ctx.lineTo(x + step * 0.64, yH + hL); }
        ctx.stroke();
      }
      etFurn_drawGlyphStrokeCol(ctx, W * 0.34, H * 0.44, H * 0.46, 3, inkCss, redCss, 11);
      etFurn_drawGlyphStrokeCol(ctx, W * 0.68, H * 0.44, H * 0.46, 3, inkCss, redCss, 23);
    }
  };
}

function etFurn_closedEyeMask(F, x, y, z, s, faceCol, faceFam, lidCol, crownCol, crownFam) {
  /* Faceted Art-Deco ancestor mask/bust: 100% closed horizontal eyelids, serene brow, 0 pupils, 0 sun-rays */
  F.box(x, y, z, 0.22 * s, 0.32 * s, 0.14 * s, 0, faceCol, faceFam);
  F.box(x, y + 0.04 * s, z + 0.055 * s, 0.18 * s, 0.24 * s, 0.05 * s, 0, F.shade(faceCol, 0.05), faceFam);
  F.box(x, y + 0.10 * s, z + 0.088 * s, 0.042 * s, 0.11 * s, 0.032 * s, 0, F.shade(faceCol, 0.09), faceFam);
  for (const ex of [-0.052 * s, 0.052 * s]) {
    F.box(x + ex, y + 0.185 * s, z + 0.084 * s, 0.062 * s, 0.012 * s, 0.014 * s, 0, lidCol, faceFam);
  }
  F.box(x, y + 0.055 * s, z + 0.084 * s, 0.068 * s, 0.010 * s, 0.012 * s, 0, lidCol, faceFam);
  if (crownCol) {
    F.box(x, y + 0.32 * s, z, 0.25 * s, 0.05 * s, 0.16 * s, 0, crownCol, crownFam || faceFam);
    F.box(x, y + 0.37 * s, z - 0.01 * s, 0.17 * s, 0.045 * s, 0.13 * s, 0, F.shade(crownCol, -0.08), crownFam || faceFam);
  }
}

/* ================================================================ UPGRADED CORE ETERNIAN PIECES (24) */

FURN({
  key: 'eternian_common_bed', name: 'Platform bed', culture: 'eternian', tier: 'common', type: 'bed', setting: 'indoor',
  rooms: ['bedroom'], anchor: 'wall', clearance: { front: 0.8, left: 0.4 },
  materials: ['timber', 'cloth', 'metal', 'ceramic'],
  w: 1.6, d: 2.1, h: 0.95, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), br = F.col('bronze');
    F.box(0, 0, 0.04, 1.54, 0.10, 1.98, 0, F.shade(tim, -0.14), 'wood');
    F.box(0, 0.10, 0.04, 1.50, 0.22, 1.94, 0, tim, 'wood');
    for (const sx of [-0.73, 0.73]) F.box(sx, 0.12, 0.99, 0.07, 0.20, 0.07, 0, br, 'metal');
    F.pillow(0, 0.40, 0.06, 1.42, 0.16, 1.88, 0, F.col('linen'), 'cloth', { side: 0.45, puff: 0.32 });
    F.pillow(0, 0.50, 0.38, 1.40, 0.06, 1.18, 0, F.col('celadon'), 'cloth', { side: 0.2, puff: 0.28 });
    F.bolster(0, 0.54, -0.70, 1.16, 0.095, 0, F.col('linen'), 'cloth');
    F.box(0, 0, -1.00, 1.58, 0.94, 0.08, 0, F.shade(tim, -0.08), 'wood');
    F.box(0, 0.48, -0.955, 0.46, 0.28, 0.02, 0, F.col('celadonDark'), 'ceramic');
    for (let i = 0; i < 3; i++) F.box(0, 0.62 + i * 0.10, -0.95, 1.32 - i * 0.32, 0.08, 0.025, 0, br, 'metal');
  }
});

FURN({
  key: 'eternian_common_table', name: 'Stepped table', culture: 'eternian', tier: 'common', type: 'table', setting: 'indoor',
  rooms: ['living', 'kitchen', 'hall', 'office'], anchor: 'floor', clearance: { front: 0.7, back: 0.7 },
  materials: ['timber', 'bronze', 'ceramic'],
  w: 1.4, d: 0.8, h: 0.76, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), br = F.col('bronze');
    F.box(0, 0.70, 0, 1.40, 0.06, 0.80, 0, tim, 'wood');
    F.box(0, 0.65, 0, 1.28, 0.05, 0.68, 0, F.shade(tim, -0.10), 'wood');
    for (const sx of [-0.58, 0.58]) {
      F.box(sx, 0.18, 0, 0.09, 0.47, 0.58, 0, F.shade(tim, -0.06), 'wood');
      F.box(sx, 0.09, 0, 0.12, 0.09, 0.66, 0, F.shade(tim, -0.11), 'wood');
      F.box(sx, 0, 0, 0.15, 0.09, 0.72, 0, F.shade(tim, -0.15), 'wood');
      F.box(sx, 0.38, 0.30, 0.06, 0.18, 0.02, 0, br, 'bronze');
    }
    F.box(0, 0.16, 0, 1.06, 0.055, 0.09, 0, tim, 'wood');
    F.box(0, 0.76, 0, 0.42, 0.008, 0.18, 0, F.col('celadon'), 'ceramic');
  }
});

FURN({
  key: 'eternian_common_bench', name: 'Timber bench', culture: 'eternian', tier: 'common', type: 'bench', setting: 'both',
  rooms: ['living', 'hall', 'kitchen', 'office', 'court'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'bronze'],
  w: 1.5, d: 0.42, h: 0.46, variants: 1,
  build: function (F) {
    const tim = F.col('timberLight'), br = F.col('bronze');
    F.box(0, 0.40, 0, 1.50, 0.06, 0.42, 0, tim, 'wood');
    F.box(0, 0.14, -0.17, 1.32, 0.24, 0.04, 0, F.shade(tim, -0.12), 'wood');
    for (const sx of [-0.62, 0.62]) {
      F.box(sx, 0.08, 0, 0.10, 0.32, 0.34, 0, F.shade(tim, -0.08), 'wood');
      F.box(sx, 0, 0, 0.14, 0.08, 0.39, 0, F.shade(tim, -0.15), 'wood');
      F.box(sx, 0.38, 0.19, 0.08, 0.04, 0.02, 0, br, 'bronze');
    }
  }
});

FURN({
  key: 'eternian_common_chest', name: 'Bronze-cornered chest', culture: 'eternian', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['bedroom', 'living', 'store'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'metal'],
  w: 1.0, d: 0.55, h: 0.6, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), brz = F.col('bronze');
    F.box(0, 0, 0, 0.94, 0.08, 0.50, 0, F.shade(tim, -0.16), 'wood');
    F.box(0, 0.08, 0, 0.98, 0.42, 0.53, 0, tim, 'wood');
    F.box(0, 0.50, 0, 1.00, 0.10, 0.55, 0, F.shade(tim, 0.05), 'wood');
    for (const sx of [-0.46, 0.46]) for (const sz of [-0.24, 0.24]) {
      F.box(sx, 0.08, sz, 0.065, 0.50, 0.065, 0, brz, 'metal');
    }
    F.box(0, 0.38, 0.27, 0.15, 0.14, 0.022, 0, brz, 'metal');
    F.cyl(0, 0.42, 0.285, 0.032, 0.015, 0, F.shade(brz, 0.12), 'metal', 10);
  }
});

FURN({
  key: 'eternian_common_stove', name: 'Celadon-tiled stove', culture: 'eternian', tier: 'common', type: 'stove', setting: 'indoor',
  rooms: ['living', 'kitchen', 'bedroom'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['ceramic', 'emissive', 'metal', 'stone', 'bronze'],
  w: 0.9, d: 0.7, h: 1.7, variants: 1,
  build: function (F) {
    const cel = F.col('celadon'), br = F.col('bronze');
    F.box(0, 0, 0, 0.90, 0.12, 0.70, 0, F.col('stone'), 'stone');
    F.box(0, 0.12, -0.02, 0.82, 0.98, 0.62, 0, cel, 'ceramic');
    F.box(0, 1.10, -0.04, 0.70, 0.36, 0.52, 0, F.shade(cel, -0.08), 'ceramic');
    F.box(0, 1.46, -0.06, 0.54, 0.18, 0.42, 0, F.col('celadonDark'), 'ceramic');
    F.box(0, 1.64, -0.06, 0.60, 0.06, 0.46, 0, br, 'bronze');
    F.box(0, 0.22, 0.295, 0.36, 0.32, 0.03, 0, F.col('gunmetal'), 'metal');
    F.box(0, 0.28, 0.312, 0.24, 0.15, 0.018, 0, F.col('ember'), 'glow');
    for (let i = 0; i < 4; i++) F.box(0, 0.60 + i * 0.12, 0.295, 0.80, 0.014, 0.02, 0, F.shade(cel, -0.22), 'ceramic');
    F.lamp(0, 0.34, 0.38, 0.75, 5);
  }
});

FURN({
  key: 'eternian_common_mask_shelf', name: 'Mask shelf of the household dead', culture: 'eternian', tier: 'common', type: 'shrine', setting: 'indoor',
  rooms: ['living', 'hall', 'antechamber'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'ceramic', 'terracotta', 'metal', 'emissive'],
  w: 1.1, d: 0.3, h: 1.6, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), br = F.col('bronze');
    F.box(0, 0, -0.01, 0.96, 0.88, 0.26, 0, F.shade(tim, -0.05), 'wood');
    for (const sx of [-0.22, 0.22]) F.box(sx, 0.44, 0.125, 0.04, 0.14, 0.018, 0, br, 'metal');
    F.box(0, 0.88, 0, 1.10, 0.06, 0.30, 0, tim, 'wood');
    F.box(0, 0.94, -0.12, 1.08, 0.58, 0.04, 0, F.shade(tim, -0.10), 'wood');
    for (let i = 0; i < 3; i++) F.box(0, 1.52 + i * 0.026, -0.10, 1.08 - i * 0.22, 0.026, 0.08, 0, br, 'metal');
    for (const sx of [-0.33, 0, 0.33]) {
      const isMid = sx === 0;
      etFurn_closedEyeMask(F, sx, 1.02, -0.04, isMid ? 0.95 : 0.84,
        isMid ? F.col('terracotta') : F.col('celadon'), isMid ? 'terracotta' : 'ceramic',
        F.col('black'), br, 'metal');
    }
    F.lathe(0, 0.94, 0.08, [[0.03, 0], [0.055, 0.025], [0.045, 0.05]], 0, br, 'metal', { nu: 14 });
    F.box(0, 0.99, 0.08, 0.026, 0.04, 0.026, 0, F.col('flame'), 'glow');
  }
});

FURN({
  key: 'eternian_common_register_desk', name: "Clerk's register desk", culture: 'eternian', tier: 'common', type: 'desk', setting: 'indoor',
  rooms: ['office', 'living', 'study'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'cloth', 'metal', 'ceramic'],
  w: 1.3, d: 0.7, h: 1.4, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), br = F.col('bronze');
    for (const sx of [-0.52, 0.52]) {
      F.box(sx, 0, 0, 0.24, 0.72, 0.64, 0, F.shade(tim, -0.06), 'wood');
      for (let d = 0; d < 3; d++) F.box(sx, 0.16 + d * 0.18, 0.325, 0.08, 0.025, 0.018, 0, br, 'metal');
    }
    F.box(0, 0.72, 0, 1.30, 0.05, 0.70, 0, tim, 'wood');
    F.box(0, 0.77, -0.25, 1.28, 0.58, 0.18, 0, F.shade(tim, -0.10), 'wood');
    F.box(0, 1.35, -0.25, 1.30, 0.05, 0.20, 0, br, 'metal');
    for (let i = 0; i < 5; i++) for (let j = 0; j < 2; j++) {
      F.box(-0.48 + i * 0.24, 0.84 + j * 0.24, -0.18, 0.17, 0.16, 0.12, 0, F.col((i + j) % 2 ? 'paper' : 'mulberry'), 'cloth');
    }
    F.box(0.16, 0.77, 0.08, 0.42, 0.025, 0.30, 0, F.col('paper'), 'cloth');
    F.box(-0.34, 0.77, 0.10, 0.09, 0.03, 0.12, 0, F.col('onyx'), 'metal');
    F.lathe(-0.48, 0.77, -0.02, [[0.03, 0], [0.04, 0.09], [0.035, 0.12]], 0, F.col('celadon'), 'ceramic', { nu: 12 });
  }
});

FURN({
  key: 'eternian_poor_reed_mat', name: 'Reed sleeping mat', culture: 'eternian', tier: 'poor', type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'living'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['thatch', 'cloth'],
  w: 1.0, d: 1.9, h: 0.22, variants: 1,
  build: function (F) {
    const r = F.col('reed');
    F.box(0, 0, 0, 1.00, 0.045, 1.90, 0, r, 'thatch');
    for (let i = 0; i < 6; i++) F.box(0, 0.045, -0.78 + i * 0.31, 0.98, 0.008, 0.028, 0, F.shade(r, -0.18), 'thatch');
    F.pillow(0, 0.08, 0.24, 0.90, 0.06, 1.18, 0, F.col('linen'), 'cloth', { side: 0.25, puff: 0.3 });
    F.bolster(0, 0.13, -0.70, 0.62, 0.085, 0, F.shade(r, 0.06), 'thatch');
  }
});

FURN({
  key: 'eternian_poor_block_bench', name: 'Cast-block bench', culture: 'eternian', tier: 'poor', type: 'bench', setting: 'both',
  rooms: ['living', 'kitchen', 'court', 'yard'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['stone', 'timber'],
  w: 1.3, d: 0.4, h: 0.46, variants: 1,
  build: function (F) {
    const b = F.col('block'), tim = F.col('timberLight');
    for (const sx of [-0.48, 0.48]) {
      F.box(sx, 0, 0, 0.28, 0.40, 0.38, 0, b, 'stone');
      F.box(sx, 0.10, 0.185, 0.16, 0.18, 0.02, 0, F.shade(b, -0.12), 'stone');
    }
    F.box(0, 0.18, -0.16, 0.72, 0.16, 0.05, 0, F.shade(b, -0.08), 'stone');
    F.box(0, 0.40, 0, 1.30, 0.06, 0.40, 0, tim, 'wood');
  }
});

FURN({
  key: 'eternian_poor_hearth', name: 'Clay hearth', culture: 'eternian', tier: 'poor', type: 'stove', setting: 'indoor',
  rooms: ['living', 'kitchen'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['terracotta', 'emissive', 'stone', 'plaster'],
  w: 0.8, d: 0.6, h: 0.7, variants: 1,
  build: function (F) {
    const s = F.col('silt');
    F.box(0, 0, 0, 0.80, 0.48, 0.60, 0, s, 'plaster');
    F.box(0, 0.06, 0.285, 0.32, 0.26, 0.03, 0, F.col('onyx'), 'stone');
    F.box(0, 0.10, 0.298, 0.22, 0.12, 0.018, 0, F.col('ember'), 'glow');
    F.lathe(0, 0.48, 0.02, [[0.12, 0], [0.20, 0.09], [0.17, 0.19], [0.19, 0.22]], 0, F.col('terracotta'), 'terracotta', { nu: 16 });
    F.box(0, 0.48, -0.26, 0.80, 0.22, 0.07, 0, F.shade(s, -0.10), 'plaster');
  }
});

FURN({
  key: 'eternian_poor_mask_board', name: 'Clay mask board', culture: 'eternian', tier: 'poor', type: 'shrine', setting: 'indoor',
  rooms: ['living', 'hall'], anchor: 'wall', clearance: { front: 0.5 },
  materials: ['timber', 'terracotta', 'emissive'],
  w: 0.7, d: 0.2, h: 1.5, variants: 1,
  build: function (F) {
    const tim = F.col('timberLight'), tc = F.col('terracotta');
    F.box(0, 0, -0.06, 0.56, 0.94, 0.06, 0, F.shade(tim, -0.10), 'wood');
    F.box(0, 0.94, 0, 0.70, 0.045, 0.20, 0, tim, 'wood');
    F.box(0, 0.985, -0.07, 0.70, 0.515, 0.045, 0, F.shade(tim, -0.05), 'wood');
    etFurn_closedEyeMask(F, 0, 1.06, -0.01, 0.88, tc, 'terracotta', F.shade(tc, -0.45), null, null);
    F.lathe(0.22, 0.985, 0.03, [[0.025, 0], [0.04, 0.025], [0.035, 0.04]], 0, tc, 'terracotta', { nu: 12 });
    F.box(0.22, 1.025, 0.03, 0.022, 0.035, 0.022, 0, F.col('flame'), 'glow');
  }
});

FURN({
  key: 'eternian_court_alabaster_lamp', name: 'Alabaster standing lamp', culture: 'eternian', tier: 'court', type: 'lamp', setting: 'indoor',
  rooms: ['living', 'hall', 'bedroom', 'gallery', 'study'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['bronze', 'emissive', 'stone'],
  w: 0.5, d: 0.5, h: 1.9, variants: 1,
  build: function (F) {
    const br = F.col('bronze'), on = F.col('onyx');
    F.box(0, 0, 0, 0.46, 0.06, 0.46, 0, on, 'stone');
    F.box(0, 0.06, 0, 0.34, 0.06, 0.34, 0, br, 'bronze');
    F.lathe(0, 0.12, 0, [[0.09, 0], [0.045, 0.14], [0.036, 0.96], [0.075, 1.18]], 0, br, 'bronze', { nu: 16 });
    F.box(0, 1.30, 0, 0.34, 0.50, 0.34, 0, F.col('alabasterLit'), 'glow');
    for (const sx of [-0.175, 0.175]) for (const sz of [-0.175, 0.175]) {
      F.box(sx, 1.28, sz, 0.032, 0.54, 0.032, 0, br, 'bronze');
    }
    for (let i = 0; i < 3; i++) F.box(0, 1.80 + i * 0.033, 0, 0.38 - i * 0.10, 0.033, 0.38 - i * 0.10, 0, br, 'bronze');
    F.lamp(0, 1.55, 0, 0.85, 7);
  }
});

FURN({
  key: 'eternian_court_gallery_bench', name: 'Bronze gallery bench', culture: 'eternian', tier: 'court', type: 'bench', setting: 'both',
  rooms: ['gallery', 'hall', 'court', 'living'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['bronze', 'cloth', 'stone'],
  w: 1.8, d: 0.5, h: 0.5, variants: 1,
  build: function (F) {
    const br = F.col('bronze'), on = F.col('onyx');
    F.box(0, 0.38, 0, 1.80, 0.05, 0.50, 0, br, 'bronze');
    F.pillow(0, 0.46, 0, 1.70, 0.075, 0.44, 0, F.col('celadon'), 'cloth', { side: 0.4, puff: 0.36 });
    F.box(0, 0.12, -0.21, 1.56, 0.22, 0.04, 0, F.shade(br, -0.12), 'bronze');
    for (const sx of [-0.80, 0.80]) {
      F.box(sx, 0.08, 0, 0.10, 0.30, 0.44, 0, F.shade(br, -0.08), 'bronze');
      F.box(sx, 0, 0, 0.16, 0.08, 0.48, 0, on, 'stone');
    }
  }
});

FURN({
  key: 'eternian_court_ancestor_niche', name: 'Ancestor niche', culture: 'eternian', tier: 'court', type: 'shrine', setting: 'indoor',
  rooms: ['hall', 'gallery', 'living', 'antechamber'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['stone', 'bronze', 'gold', 'emissive'],
  w: 1.0, d: 0.5, h: 2.3, variants: 1,
  build: function (F) {
    const on = F.col('onyx'), br = F.col('bronze'), g = F.col('gold');
    F.box(0, 0, -0.02, 1.00, 0.88, 0.46, 0, on, 'stone');
    F.box(0, 0.88, -0.19, 1.00, 1.20, 0.10, 0, on, 'stone');
    for (const sx of [-0.44, 0.44]) F.box(sx, 0.88, -0.02, 0.12, 1.20, 0.44, 0, on, 'stone');
    for (let i = 0; i < 3; i++) F.box(0, 2.08 + i * 0.073, -0.02, 1.00 - i * 0.22, 0.073, 0.46 - i * 0.06, 0, br, 'bronze');
    F.box(0, 0.88, -0.04, 0.16, 0.14, 0.16, 0, F.shade(g, -0.12), 'gold');
    etFurn_closedEyeMask(F, 0, 1.02, -0.03, 1.35, g, 'gold', F.shade(g, -0.48), F.shade(g, -0.06), 'gold');
    F.lathe(0, 0.88, 0.14, [[0.04, 0], [0.065, 0.03], [0.055, 0.055]], 0, br, 'bronze', { nu: 14 });
    F.box(0, 0.935, 0.14, 0.03, 0.045, 0.03, 0, F.col('flame'), 'glow');
  }
});

FURN({
  key: 'eternian_court_canopy_bed', name: 'Canopy bed', culture: 'eternian', tier: 'court', type: 'bed', setting: 'indoor',
  rooms: ['bedroom'], anchor: 'wall', clearance: { front: 0.9, left: 0.5, right: 0.5 },
  materials: ['lacquer', 'cloth', 'bronze', 'jade'],
  w: 1.9, d: 2.3, h: 2.6, variants: 1,
  build: function (F) {
    const lac = F.col('urushiBlack'), br = F.col('bronze');
    F.box(0, 0, 0.04, 1.82, 0.38, 2.20, 0, lac, 'lacquer');
    F.pillow(0, 0.47, 0.06, 1.70, 0.18, 2.08, 0, F.col('linen'), 'cloth', { side: 0.45, puff: 0.34 });
    F.pillow(0, 0.58, 0.42, 1.68, 0.06, 1.28, 0, F.col('celadon'), 'cloth', { side: 0.25, puff: 0.3 });
    F.bolster(0, 0.64, -0.74, 1.28, 0.105, 0, F.col('urushiRed'), 'cloth');
    for (const sx of [-0.88, 0.88]) for (const sz of [-1.06, 1.08]) {
      F.box(sx, 0, sz, 0.085, 2.30, 0.085, 0, lac, 'lacquer');
    }
    F.box(0, 2.30, 0.01, 1.88, 0.11, 2.26, 0, lac, 'lacquer');
    for (let i = 0; i < 3; i++) F.box(0, 2.41 + i * 0.063, -1.06, 1.58 - i * 0.38, 0.063, 0.05, 0, br, 'bronze');
    F.box(0, 0.38, -1.08, 1.80, 1.72, 0.06, 0, lac, 'lacquer');
    F.box(0, 1.08, -1.04, 1.18, 0.52, 0.022, 0, F.col('celadon'), 'jade');
  }
});

FURN({
  key: 'eternian_court_visor_case', name: 'Visor case', culture: 'eternian', tier: 'court', type: 'storage', setting: 'indoor',
  rooms: ['bedroom', 'antechamber', 'study'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['stone', 'bronze', 'glass', 'gold', 'metal'],
  w: 0.9, d: 0.45, h: 1.8, variants: 1,
  build: function (F) {
    const on = F.col('onyx'), br = F.col('bronze');
    F.box(0, 0, 0, 0.90, 0.80, 0.45, 0, on, 'stone');
    F.box(0, 0.80, -0.18, 0.90, 0.92, 0.08, 0, on, 'stone');
    F.box(0, 0.80, 0.02, 0.84, 0.92, 0.36, 0, F.col('alabaster'), 'glass');
    for (const sx of [-0.43, 0.43]) F.box(sx, 0.80, 0.02, 0.035, 0.92, 0.39, 0, br, 'bronze');
    F.box(0, 1.72, 0.01, 0.90, 0.08, 0.43, 0, br, 'bronze');
    F.lathe(0, 0.82, 0.02, [[0.09, 0], [0.035, 0.08], [0.035, 0.28]], 0, br, 'bronze', { nu: 14 });
    etFurn_closedEyeMask(F, 0, 1.10, 0.01, 1.15, F.col('silver'), 'metal', F.col('black'), F.col('gold'), 'gold');
  }
});

FURN({
  key: 'eternian_common_archive_shelf', name: 'Register archive shelf', culture: 'eternian', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['archive', 'office', 'study', 'library'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'cloth', 'metal'],
  w: 1.6, d: 0.45, h: 2.4, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), br = F.col('bronze');
    for (const sx of [-0.77, 0.77]) F.box(sx, 0, 0, 0.06, 2.40, 0.45, 0, F.shade(tim, -0.08), 'wood');
    F.box(0, 0, -0.20, 1.60, 2.40, 0.04, 0, F.shade(tim, -0.12), 'wood');
    for (let i = 0; i < 6; i++) {
      F.box(0, 0.05 + i * 0.39, 0, 1.50, 0.04, 0.42, 0, tim, 'wood');
      for (let k = 0; k < 7; k++) {
        F.box(-0.60 + k * 0.20, 0.09 + i * 0.39, 0.02, 0.16, 0.26, 0.30, 0, F.col((k + i) % 3 ? 'paper' : 'cobalt'), 'cloth');
      }
      F.box(0, 0.32 + i * 0.39, 0.215, 0.13, 0.04, 0.015, 0, br, 'metal');
    }
  }
});

FURN({
  key: 'eternian_common_exam_desk', name: 'Examination cell desk', culture: 'eternian', tier: 'common', type: 'desk', setting: 'indoor',
  rooms: ['school', 'study', 'cell'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'cloth', 'metal', 'ceramic'],
  w: 1.0, d: 0.6, h: 0.9, variants: 1,
  build: function (F) {
    const tim = F.col('timberLight');
    F.box(0, 0.68, 0, 1.00, 0.045, 0.60, 0, tim, 'wood');
    F.box(0, 0.22, -0.27, 0.94, 0.68, 0.04, 0, F.shade(tim, -0.12), 'wood');
    for (const sx of [-0.45, 0.45]) F.box(sx, 0, 0, 0.08, 0.68, 0.56, 0, F.shade(tim, -0.09), 'wood');
    F.box(-0.04, 0.725, -0.02, 0.46, 0.012, 0.32, 0, F.col('paper'), 'cloth');
    F.box(0.32, 0.725, 0.08, 0.07, 0.035, 0.09, 0, F.col('onyx'), 'metal');
    F.lathe(-0.36, 0.725, -0.14, [[0.035, 0], [0.045, 0.08], [0.038, 0.13]], 0, F.col('celadon'), 'ceramic', { nu: 12 });
  }
});

FURN({
  key: 'eternian_common_tube_rack', name: "Tube clerk's capsule rack", culture: 'eternian', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['office', 'hall'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'bronze', 'cloth'],
  w: 1.4, d: 0.4, h: 1.8, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), br = F.col('bronze');
    F.box(0, 0, 0, 1.40, 0.78, 0.40, 0, tim, 'wood');
    F.box(0, 0.78, -0.15, 1.40, 1.02, 0.10, 0, F.shade(tim, -0.10), 'wood');
    F.box(0, 0.78, 0.04, 1.34, 0.035, 0.30, 0, br, 'bronze');
    for (let r = 0; r < 4; r++) for (let k = 0; k < 6; k++) {
      F.cyl(-0.55 + k * 0.22, 0.88 + r * 0.21, -0.03, 0.048, 0.16, 0, F.shade(br, (k + r) % 2 ? -0.10 : 0.06), 'bronze', 10);
    }
    F.decal(0, 1.58, -0.095, 0.46, 0.18, 0, 'et_tube_rack_lbl',
      etFurn_paintStatePlaque('office:letter', F.css(F.col('porcelain')), F.css(F.col('vermilion')), F.css(F.col('black')), F.css(F.col('vermilion')), 3), 'cloth');
  }
});

FURN({
  key: 'eternian_common_mask_bench', name: "Mask maker's bench", culture: 'eternian', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['workshop'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'terracotta', 'ceramic', 'metal'],
  w: 1.8, d: 0.7, h: 1.6, variants: 1,
  build: function (F) {
    const tim = F.col('timberLight'), tc = F.col('terracotta');
    F.box(0, 0.78, 0, 1.80, 0.06, 0.70, 0, tim, 'wood');
    for (const sx of [-0.82, 0.82]) F.box(sx, 0, 0, 0.10, 0.78, 0.62, 0, F.shade(tim, -0.10), 'wood');
    F.box(0, 0.24, 0, 1.56, 0.04, 0.48, 0, F.shade(tim, -0.08), 'wood');
    F.box(0, 0.84, -0.30, 1.80, 0.76, 0.045, 0, F.shade(tim, -0.08), 'wood');
    for (const sx of [-0.55, 0, 0.55]) {
      etFurn_closedEyeMask(F, sx, 1.04, -0.24, 0.95, sx === 0 ? F.col('celadon') : tc, sx === 0 ? 'ceramic' : 'terracotta', F.col('black'), null, null);
    }
    F.blob(-0.35, 0.88, 0.10, 0.14, 0.07, 0, tc, 'terracotta');
    F.box(0.45, 0.84, 0.12, 0.22, 0.03, 0.09, 0, F.col('gunmetal'), 'metal');
  }
});

FURN({
  key: 'eternian_common_weighing_scale', name: 'Customs weighing scale', culture: 'eternian', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['store', 'hall', 'office'], anchor: 'floor', clearance: { front: 1.0, back: 0.6 },
  materials: ['timber', 'bronze', 'metal'],
  w: 1.9, d: 0.8, h: 2.0, variants: 1,
  build: function (F) {
    const br = F.col('bronze');
    F.box(0, 0, 0, 1.62, 0.12, 0.80, 0, F.col('timber'), 'wood');
    F.lathe(0, 0.12, 0, [[0.11, 0], [0.06, 0.20], [0.048, 1.66], [0.08, 1.76]], 0, br, 'bronze', { nu: 14 });
    F.box(0, 1.88, 0, 1.48, 0.06, 0.08, 0, br, 'bronze');
    for (const sx of [-0.68, 0.68]) {
      F.rod(sx, 1.02, 0, sx, 1.88, 0, 0.009, F.col('gunmetal'), 'metal');
      F.lathe(sx, 0.96, 0, [[0.06, 0], [0.26, 0.03], [0.27, 0.07]], 0, br, 'bronze', { nu: 16 });
    }
    for (let i = 0; i < 3; i++) F.cyl(-0.68 + (i - 1) * 0.09, 1.03, 0, 0.04 - i * 0.006, 0.08 - i * 0.015, 0, F.col('gunmetal'), 'metal', 10);
  }
});

FURN({
  key: 'eternian_court_petition_stand', name: 'Petition stand', culture: 'eternian', tier: 'court', type: 'desk', setting: 'both',
  rooms: ['hall', 'court', 'antechamber'], anchor: 'floor', clearance: { front: 1.0 },
  materials: ['bronze', 'stone', 'cloth'],
  w: 0.9, d: 1.05, h: 1.25, variants: 1,
  build: function (F) {
    const br = F.col('bronze'), on = F.col('onyx');
    F.box(0, 0, -0.12, 0.72, 0.08, 0.52, 0, on, 'stone');
    for (let i = 0; i < 3; i++) F.box(0, 0.08 + i * 0.32, -0.12, 0.24 - i * 0.04, 0.32, 0.24 - i * 0.04, 0, br, 'bronze');
    F.box(0, 1.04, -0.10, 0.90, 0.055, 0.56, 0, br, 'bronze');
    F.box(0, 1.095, -0.08, 0.52, 0.015, 0.34, 0, F.col('paper'), 'cloth');
    F.box(0, 0, 0.34, 0.72, 0.12, 0.32, 0, on, 'stone');
    F.pillow(0, 0.15, 0.34, 0.62, 0.06, 0.24, 0, F.col('celadon'), 'cloth', { side: 0.3, puff: 0.35 });
  }
});

FURN({
  key: 'eternian_common_arms_rack', name: 'Glaive rack', culture: 'eternian', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['barracks', 'guardroom', 'store'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'bronze'],
  w: 2.2, d: 0.5, h: 2.5, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), br = F.col('bronze');
    F.box(0, 0, 0, 2.20, 0.14, 0.44, 0, F.shade(tim, -0.10), 'wood');
    for (const s of [-1.04, 1.04]) F.box(s, 0, -0.18, 0.10, 1.72, 0.09, 0, tim, 'wood');
    F.box(0, 1.56, -0.18, 2.20, 0.08, 0.11, 0, tim, 'wood');
    F.box(0, 1.60, -0.12, 0.38, 0.05, 0.02, 0, br, 'bronze');
    for (let g = 0; g < 7; g++) {
      const x = -0.90 + g * 0.30;
      F.rod(x, 0.12, 0.03, x, 2.06, -0.10, 0.02, F.shade(tim, g % 2 ? -0.06 : 0.04), 'wood');
      F.box(x, 2.06, -0.10, 0.09, 0.40, 0.02, 0, br, 'bronze');
      F.box(x + 0.05, 2.13, -0.10, 0.06, 0.10, 0.02, 0, F.shade(br, -0.12), 'bronze');
    }
  }
});

FURN({
  key: 'eternian_common_bunk', name: 'Two-tier bunk', culture: 'eternian', tier: 'common', type: 'bed', setting: 'indoor',
  rooms: ['barracks', 'dormitory'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'cloth'],
  w: 1.0, d: 2.1, h: 1.85, variants: 1,
  build: function (F) {
    const tim = F.col('timber');
    for (const sx of [-0.45, 0.45]) for (const sz of [-0.99, 0.99]) {
      F.box(sx, 0, sz, 0.08, 1.85, 0.08, 0, tim, 'wood');
    }
    for (const y of [0.30, 1.28]) {
      F.box(0, y, 0, 0.98, 0.06, 2.00, 0, F.shade(tim, -0.06), 'wood');
      F.pillow(0, y + 0.11, 0.02, 0.86, 0.10, 1.88, 0, F.col('linen'), 'cloth', { side: 0.4, puff: 0.3 });
      F.pillow(0, y + 0.17, 0.34, 0.84, 0.04, 1.12, 0, F.shade(F.col('linen'), -0.28), 'cloth', { side: 0.2, puff: 0.25 });
      F.bolster(0, y + 0.19, -0.74, 0.68, 0.075, 0, F.col('linen'), 'cloth');
    }
    F.box(0, 1.34, -0.99, 0.98, 0.32, 0.05, 0, tim, 'wood');
    for (let i = 0; i < 4; i++) F.box(0.45, 0.36 + i * 0.30, 1.02, 0.08, 0.04, 0.05, 0, tim, 'wood');
  }
});

/* ================================================================ NEW ETERNIAN / LUX / TONE / FARSIDE / FARPORT PIECES (18) */

FURN({
  key: 'et_court_withdrawn_screen', name: 'Onyx and Celadon Withdrawn Proxy Screen', culture: 'eternian', tier: 'court', type: 'screen', setting: 'indoor',
  rooms: ['hall', 'gallery', 'antechamber', 'sanctuary', 'office'], anchor: 'floor', clearance: { front: 0.7, back: 0.5 },
  materials: ['stone', 'lacquer', 'jade', 'bronze', 'gold', 'cloth'],
  w: 1.85, d: 0.42, h: 2.05, variants: 1,
  build: function (F) {
    const on = F.col('onyx'), lac = F.col('urushiBlack'), jade = F.col('celadon'), br = F.col('bronze'), g = F.col('gold');
    for (const sx of [-0.62, 0.62]) F.box(sx, 0, 0, 0.24, 0.09, 0.38, 0, on, 'stone');
    /* Central main panel + angled flanking wings */
    F.box(0, 0.09, -0.03, 0.74, 1.82, 0.06, 0, lac, 'lacquer');
    F.box(0, 0.24, -0.03, 0.58, 1.42, 0.08, 0, jade, 'jade');
    for (let i = 0; i < 3; i++) F.box(0, 1.91 + i * 0.045, -0.03, 0.78 - i * 0.20, 0.045, 0.09, 0, br, 'bronze');
    etFurn_closedEyeMask(F, 0, 1.06, 0.02, 0.92, g, 'gold', F.col('black'), br, 'bronze');
    F.decal(0, 0.34, 0.015, 0.22, 0.62, 0, 'et_withdrawn_heir_strip',
      etFurn_paintStatePlaque('heir:great', F.css(lac), F.css(g), F.css(g), F.css(g), 17), 'cloth');
    for (const sx of [-1, 1]) {
      const x = sx * 0.62, ry = sx * -0.28;
      F.box(x, 0.09, 0.05, 0.54, 1.68, 0.055, ry, lac, 'lacquer');
      F.box(x, 0.24, 0.05, 0.40, 1.28, 0.072, ry, F.col('celadonDark'), 'jade');
      F.box(x, 1.77, 0.05, 0.56, 0.06, 0.08, ry, br, 'bronze');
    }
  }
});

FURN({
  key: 'et_court_pneumatic_pedestal', name: 'Pneumatic Capsule Dispatch Pedestal', culture: 'eternian', tier: 'court', type: 'workstation', job: 'scribing', setting: 'indoor',
  rooms: ['office', 'hall', 'archive', 'antechamber'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['stone', 'bronze', 'metal', 'ceramic', 'cloth'],
  w: 0.86, d: 0.78, h: 1.78, variants: 1,
  build: function (F) {
    const on = F.col('onyx'), br = F.col('bronze'), gm = F.col('gunmetal');
    F.box(0, 0, 0, 0.80, 0.12, 0.72, 0, on, 'stone');
    F.box(0, 0.12, -0.02, 0.64, 0.74, 0.54, 0, F.shade(on, 0.08), 'stone');
    F.box(0, 0.86, 0, 0.82, 0.07, 0.68, 0, br, 'bronze');
    /* Twin arched pneumatic riser pipes + rotary breech locks */
    for (const sx of [-0.22, 0.22]) {
      F.tube([[sx, 0.93, -0.14], [sx, 1.38, -0.14], [sx * 0.85, 1.62, -0.04], [sx * 0.7, 1.74, 0.10]], 0.052, br, 'bronze', { seg: 12 });
      F.lathe(sx, 0.93, 0.08, [[0.085, 0], [0.095, 0.16], [0.075, 0.28]], 0, gm, 'metal', { nu: 14 });
      F.lathe(sx, 0.94, 0.24, [[0.036, 0], [0.042, 0.14], [0.034, 0.18]], 0, F.col('celadon'), 'ceramic', { nu: 12 });
    }
    F.cyl(0, 1.24, -0.10, 0.09, 0.04, Math.PI / 2, F.col('porcelain'), 'ceramic', 14);
    F.decal(0, 0.30, 0.255, 0.38, 0.44, 0, 'et_pneumatic_plaque',
      etFurn_paintStatePlaque('office:letter', F.css(F.col('porcelain')), F.css(F.col('vermilion')), F.css(F.col('black')), F.css(F.col('vermilion')), 5), 'cloth');
  }
});

FURN({
  key: 'et_court_talking_head_niche', name: 'Talking-Head Ancestor Terminal Niche', culture: 'eternian', tier: 'court', type: 'shrine', setting: 'indoor',
  rooms: ['hall', 'office', 'sanctuary', 'antechamber', 'court'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['stone', 'bronze', 'emissive', 'metal', 'cloth'],
  w: 1.24, d: 0.58, h: 2.36, variants: 1,
  build: function (F) {
    const on = F.col('onyx'), br = F.col('bronze'), alb = F.col('alabaster'), cy = F.col('cyanGlow');
    F.box(0, 0, -0.02, 1.20, 0.92, 0.52, 0, on, 'stone');
    F.box(0, 0.92, -0.22, 1.20, 1.22, 0.10, 0, on, 'stone');
    for (const sx of [-0.52, 0.52]) F.box(sx, 0.92, -0.02, 0.14, 1.22, 0.50, 0, F.shade(on, 0.06), 'stone');
    for (let i = 0; i < 3; i++) F.box(0, 2.14 + i * 0.072, -0.02, 1.22 - i * 0.24, 0.072, 0.54 - i * 0.07, 0, br, 'bronze');
    /* Dorsal armored waveguide + faceted bronze/alabaster ancestor terminal head (eyes closed, cyan brow strip, jaw shutter) */
    F.tube([[0, 0.92, -0.14], [0, 1.35, -0.16], [0, 1.88, -0.14]], 0.048, F.col('gunmetal'), 'metal', { seg: 10 });
    F.lathe(0, 0.92, 0.02, [[0.18, 0], [0.13, 0.14], [0.11, 0.24]], 0, br, 'bronze', { nu: 14 });
    etFurn_closedEyeMask(F, 0, 1.16, 0.01, 1.65, alb, 'stone', F.col('onyx'), br, 'bronze');
    F.box(0, 1.54, 0.155, 0.28, 0.024, 0.018, 0, cy, 'glow');
    F.box(0, 1.20, 0.145, 0.16, 0.065, 0.035, 0, br, 'bronze');
    F.decal(0, 0.28, 0.245, 0.42, 0.48, 0, 'et_talking_head_law',
      etFurn_paintStatePlaque('law:word', F.css(F.col('porcelain')), F.css(F.col('vermilion')), F.css(F.col('black')), F.css(F.col('vermilion')), 9), 'cloth');
    F.lamp(0, 1.52, 0.24, 0.85, 6);
  }
});

FURN({
  key: 'et_court_anker_horologium', name: 'Anker Perpetual Horologium Cabinet', culture: 'eternian', tier: 'court', type: 'monument', setting: 'indoor',
  rooms: ['hall', 'office', 'study', 'gallery', 'school'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'bronze', 'gold', 'glass', 'metal', 'ceramic'],
  w: 1.18, d: 0.56, h: 2.28, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), br = F.col('bronze'), g = F.col('gold'), gm = F.col('gunmetal');
    F.box(0, 0, -0.01, 1.16, 0.20, 0.54, 0, F.shade(tim, -0.14), 'wood');
    F.box(0, 0.20, -0.02, 1.04, 0.96, 0.48, 0, tim, 'wood');
    F.box(0, 0.30, 0.215, 0.54, 0.72, 0.025, 0, F.col('alabaster'), 'glass');
    /* Pendulum & twin lead weights */
    F.rod(0, 0.44, 0.08, 0, 1.06, 0.08, 0.010, br, 'bronze');
    F.ell(0, 0.42, 0.08, 0.08, 0.08, 0.018, 0, g, 'gold');
    for (const sx of [-0.18, 0.18]) F.cyl(sx, 0.48, 0.04, 0.035, 0.22, 0, gm, 'metal', 10);
    /* Gallery of closed-eyed parading rank figures */
    F.box(0, 1.16, 0, 1.12, 0.26, 0.50, 0, F.shade(tim, -0.08), 'wood');
    for (let k = -2; k <= 2; k++) {
      F.box(k * 0.17, 1.20, 0.16, 0.065, 0.15, 0.055, 0, k === 0 ? g : F.col('celadon'), k === 0 ? 'gold' : 'ceramic');
    }
    /* Astronomical dial hood: tracks Sun + Gas Giant + 6 Moons ONLY (0 planets!) */
    F.box(0, 1.42, -0.02, 1.08, 0.70, 0.48, 0, tim, 'wood');
    F.ell(0, 1.77, 0.225, 0.28, 0.28, 0.016, 0, F.col('porcelain'), 'ceramic');
    F.ell(0, 1.77, 0.236, 0.20, 0.20, 0.014, 0, br, 'bronze');
    F.ball(0, 1.77, 0.252, 0.038, g, 'gold'); /* Sun */
    F.ball(0.14, 1.82, 0.252, 0.030, F.col('celadonDark'), 'ceramic'); /* Gas Giant */
    for (let m = 0; m < 6; m++) {
      const a = m * F.TAU / 6 + 0.3;
      F.ball(0.14 + Math.cos(a) * 0.064, 1.82 + Math.sin(a) * 0.064, 0.258, 0.011, F.col('silver'), 'metal'); /* 6 Moons */
    }
    for (let i = 0; i < 3; i++) F.box(0, 2.12 + i * 0.052, -0.02, 1.14 - i * 0.24, 0.052, 0.52 - i * 0.08, 0, br, 'bronze');
  }
});

FURN({
  key: 'et_trade_lux_potters_wheel', name: 'Lux Celadon Kick-Wheel Bench', culture: 'eternian', tier: 'common', type: 'workstation', job: 'pottery', setting: 'both',
  rooms: ['workshop', 'yard'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'stone', 'bronze', 'ceramic', 'cloth'],
  w: 1.38, d: 1.04, h: 0.96, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), st = F.col('stone'), cel = F.col('celadon');
    for (const sx of [-0.62, 0.62]) for (const sz of [-0.44, 0.44]) {
      F.box(sx, 0, sz, 0.09, 0.72, 0.09, 0, F.shade(tim, -0.10), 'wood');
    }
    F.box(0, 0.66, 0, 1.36, 0.07, 1.00, 0, tim, 'wood');
    F.box(0.46, 0.46, 0, 0.34, 0.06, 0.88, 0, F.shade(tim, 0.06), 'wood');
    /* Heavy stone kick-flywheel, bronze spindle, throwing head & freshly turned Lux celadon vase */
    F.lathe(-0.18, 0.12, 0, [[0.34, 0], [0.36, 0.09], [0.33, 0.12]], 0, st, 'stone', { nu: 20 });
    F.rod(-0.18, 0.04, 0, -0.18, 0.76, 0, 0.024, F.col('bronze'), 'bronze');
    F.cyl(-0.18, 0.73, 0, 0.22, 0.04, 0, F.col('bronze'), 'bronze', 18);
    F.lathe(-0.18, 0.77, 0, [[0.065, 0], [0.11, 0.08], [0.075, 0.15], [0.09, 0.19]], 0, cel, 'ceramic', { nu: 18 });
    F.lathe(0.32, 0.73, -0.22, [[0.10, 0], [0.14, 0.09], [0.13, 0.11]], 0, F.col('celadonDark'), 'ceramic', { nu: 14 });
    F.decal(0, 0.26, 0.505, 0.44, 0.34, 0, 'et_lux_wheel_sign',
      etFurn_paintStatePlaque('house:bowl', F.css(F.col('cobalt')), F.css(F.col('porcelain')), F.css(F.col('porcelain')), F.css(F.col('celadon')), 13), 'cloth');
  }
});

FURN({
  key: 'et_trade_celadon_sagger_rack', name: 'Lux Kiln Sagger and Celadon Glaze Rack', culture: 'eternian', tier: 'common', type: 'rack', job: 'pottery', setting: 'both',
  rooms: ['workshop', 'store', 'storage', 'yard'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'terracotta', 'ceramic', 'cloth'],
  w: 1.56, d: 0.54, h: 1.92, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), tc = F.col('terracotta'), cel = F.col('celadon');
    for (const sx of [-0.72, 0.72]) for (const sz of [-0.22, 0.22]) {
      F.box(sx, 0, sz, 0.075, 1.88, 0.075, 0, F.shade(tim, -0.08), 'wood');
    }
    F.box(0, 0.12, -0.24, 1.50, 1.72, 0.035, 0, F.shade(tim, -0.14), 'wood');
    for (let s = 0; s < 4; s++) {
      const sy = 0.14 + s * 0.44;
      F.box(0, sy, 0, 1.52, 0.045, 0.50, 0, tim, 'wood');
      for (let k = -2; k <= 2; k++) {
        const x = k * 0.27;
        if (s < 2) {
          F.lathe(x, sy + 0.045, 0, [[0.105, 0], [0.11, 0.14], [0.105, 0.24]], 0, F.shade(tc, (k + s) % 2 ? -0.08 : 0.04), 'terracotta', { nu: 14 });
        } else {
          F.lathe(x, sy + 0.045, 0, [[0.055, 0], [0.10, 0.07], [0.068, 0.18], [0.082, 0.23]], 0, k % 2 ? cel : F.col('celadonDark'), 'ceramic', { nu: 16 });
        }
      }
    }
    F.decal(0, 1.66, 0.26, 0.48, 0.24, 0, 'et_lux_sagger_banner',
      etFurn_paintStatePlaque('house:bowl', F.css(F.col('cobalt')), F.css(F.col('porcelain')), F.css(F.col('porcelain')), F.css(cel), 19), 'cloth');
  }
});

FURN({
  key: 'et_trade_tone_riddling_rack', name: 'Tone Pupitre Sparkling-Wine Riddling Rack', culture: 'eternian', tier: 'common', type: 'rack', job: 'brewing', setting: 'indoor',
  rooms: ['cellar', 'workshop', 'store', 'storage', 'tavern'], anchor: 'floor', clearance: { front: 0.7, back: 0.7 },
  materials: ['timber', 'glass', 'bronze', 'cloth'],
  w: 1.32, d: 1.06, h: 1.64, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), wb = F.col('wineBottle'), br = F.col('bronze');
    for (const sz of [-1, 1]) {
      F.beam(0, 0.04, sz * 0.38, 0, 1.56, sz * 0.05, 1.24, 0.055, F.shade(tim, sz < 0 ? -0.06 : 0), 'wood');
      for (let r = 0; r < 4; r++) {
        const t = (r + 0.6) / 4.4, y = 0.22 + t * 1.22, z = sz * (0.36 - t * 0.28);
        for (let c = -2; c <= 2; c++) {
          const x = c * 0.22;
          F.rod(x, y, z, x, y + 0.10, z + sz * 0.18, 0.042, wb, 'glass');
          F.rod(x, y - 0.03, z - sz * 0.06, x, y, z, 0.018, br, 'bronze');
        }
      }
    }
    F.box(0, 1.56, 0, 1.28, 0.07, 0.14, 0, br, 'bronze');
    F.rod(-0.56, 0.42, -0.26, -0.56, 0.42, 0.26, 0.018, br, 'bronze');
    F.rod(0.56, 0.42, -0.26, 0.56, 0.42, 0.26, 0.018, br, 'bronze');
    F.decal(0, 1.28, 0.26, 0.34, 0.26, 0, 'et_tone_wine_lbl',
      etFurn_paintStatePlaque('house:cup', F.css(F.col('cobalt')), F.css(F.col('porcelain')), F.css(F.col('porcelain')), F.css(F.col('gold')), 23), 'cloth');
  }
});

FURN({
  key: 'et_trade_urushi_drying_cabinet', name: 'Tone Damp-Bath Urushi Lacquer Cabinet', culture: 'eternian', tier: 'common', type: 'workstation', job: 'carpentry', setting: 'indoor',
  rooms: ['workshop', 'store'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'lacquer', 'bronze', 'ceramic'],
  w: 1.36, d: 0.62, h: 1.88, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), ub = F.col('urushiBlack'), ur = F.col('urushiRed'), br = F.col('bronze');
    F.box(0, 0, 0, 1.34, 0.14, 0.60, 0, F.shade(tim, -0.14), 'wood');
    F.box(0, 0.14, -0.02, 1.30, 1.62, 0.54, 0, tim, 'wood');
    F.box(0, 1.76, -0.01, 1.36, 0.10, 0.60, 0, F.shade(tim, -0.08), 'wood');
    /* Open front damp-chamber revealing curing black & vermilion urushi lacquerware + water trough */
    F.box(0, 0.20, 0.04, 1.12, 0.10, 0.40, 0, F.col('celadonDark'), 'ceramic');
    for (let s = 0; s < 3; s++) {
      const sy = 0.52 + s * 0.40;
      F.box(0, sy, 0.02, 1.18, 0.035, 0.46, 0, F.shade(tim, 0.06), 'wood');
      for (let k = -2; k <= 2; k++) {
        const col = (k + s) % 2 === 0 ? ur : ub;
        F.lathe(k * 0.21, sy + 0.035, 0.04, [[0.045, 0], [0.085, 0.055], [0.082, 0.09]], 0, col, 'lacquer', { nu: 14 });
      }
    }
    for (const sx of [-0.62, 0.62]) F.box(sx, 0.20, 0.26, 0.10, 1.52, 0.04, 0, ub, 'lacquer');
    F.cyl(0, 1.81, 0.295, 0.055, 0.025, Math.PI / 2, br, 'bronze', 12);
  }
});

FURN({
  key: 'et_trade_mulberry_block_press', name: 'Mulberry-Paper Woodblock Screw Press', culture: 'eternian', tier: 'common', type: 'workstation', job: 'scribing', setting: 'indoor',
  rooms: ['workshop', 'office', 'archive', 'school'], anchor: 'floor', clearance: { front: 0.9, back: 0.6 },
  materials: ['timber', 'bronze', 'cloth', 'stone'],
  w: 1.44, d: 0.88, h: 1.72, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), br = F.col('bronze'), mul = F.col('mulberry');
    for (const sx of [-0.60, 0.60]) for (const sz of [-0.36, 0.36]) {
      F.box(sx, 0, sz, 0.10, 0.76, 0.10, 0, F.shade(tim, -0.10), 'wood');
    }
    F.box(0, 0.76, 0, 1.42, 0.08, 0.86, 0, tim, 'wood');
    /* Press cheeks, head-beam, bronze acme screw & lever bar */
    for (const sx of [-0.36, 0.36]) F.box(sx, 0.84, -0.04, 0.11, 0.80, 0.14, 0, F.shade(tim, -0.06), 'wood');
    F.box(0, 1.58, -0.04, 0.92, 0.13, 0.18, 0, F.shade(tim, -0.12), 'wood');
    F.cyl(0, 1.08, -0.04, 0.048, 0.52, 0, br, 'bronze', 12);
    F.rod(-0.38, 1.28, 0.10, 0.38, 1.28, -0.18, 0.022, br, 'bronze');
    F.box(0, 1.02, -0.04, 0.54, 0.06, 0.42, 0, br, 'bronze');
    /* Inked pearwood 72-sign block + stacked mulberry paper reams */
    F.box(0, 0.84, -0.04, 0.52, 0.05, 0.38, 0, F.col('onyx'), 'stone');
    F.decal(0, 0.892, 0.14, 0.44, 0.26, 0, 'et_mulberry_sheet',
      etFurn_paintStatePlaque('book:true', F.css(mul), F.css(F.col('black')), F.css(F.col('black')), F.css(F.col('vermilion')), 29), 'cloth');
    F.box(0.50, 0.84, 0.12, 0.30, 0.14, 0.38, 0, mul, 'cloth');
  }
});

FURN({
  key: 'et_court_hall_of_names_vault', name: 'Hall of Names Sealed Dossier Vault', culture: 'eternian', tier: 'court', type: 'storage', setting: 'indoor',
  rooms: ['archive', 'office', 'study', 'sanctuary'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['metal', 'bronze', 'stone', 'lacquer', 'cloth'],
  w: 1.64, d: 0.52, h: 2.24, variants: 1,
  build: function (F) {
    const gm = F.col('gunmetal'), br = F.col('bronze'), on = F.col('onyx'), ur = F.col('urushiRed');
    F.box(0, 0, 0, 1.62, 0.14, 0.50, 0, on, 'stone');
    F.box(0, 0.14, -0.01, 1.58, 1.88, 0.48, 0, gm, 'metal');
    for (let r = 0; r < 6; r++) for (let c = 0; c < 4; c++) {
      const x = -0.54 + c * 0.36, y = 0.20 + r * 0.29;
      F.box(x, y, 0.235, 0.31, 0.24, 0.025, 0, br, 'bronze');
      F.cyl(x + 0.09, y + 0.12, 0.255, 0.022, 0.014, Math.PI / 2, ur, 'lacquer', 10);
    }
    for (let i = 0; i < 3; i++) F.box(0, 2.02 + i * 0.072, -0.01, 1.64 - i * 0.24, 0.072, 0.52 - i * 0.06, 0, br, 'bronze');
    F.decal(0, 1.76, 0.252, 0.52, 0.22, 0, 'et_hall_names_plaque',
      etFurn_paintStatePlaque('office:name', F.css(F.col('porcelain')), F.css(F.col('vermilion')), F.css(F.col('black')), F.css(F.col('vermilion')), 31), 'cloth');
  }
});

FURN({
  key: 'et_court_censorate_chair', name: 'Censorate High-Back Stepped Armchair', culture: 'eternian', tier: 'court', type: 'chair', setting: 'indoor',
  rooms: ['office', 'hall', 'study', 'court', 'sanctuary'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['lacquer', 'bronze', 'jade', 'cloth'],
  w: 0.78, d: 0.74, h: 1.34, variants: 1,
  build: function (F) {
    const lac = F.col('urushiBlack'), br = F.col('bronze'), jade = F.col('celadon');
    for (const sx of [-0.33, 0.33]) for (const sz of [-0.30, 0.30]) {
      F.box(sx, 0, sz, 0.075, 0.46, 0.075, 0, lac, 'lacquer');
    }
    F.box(0, 0.12, 0.28, 0.66, 0.045, 0.06, 0, br, 'bronze');
    F.box(0, 0.44, 0, 0.74, 0.06, 0.68, 0, lac, 'lacquer');
    F.pillow(0, 0.52, 0.02, 0.64, 0.075, 0.58, 0, jade, 'cloth', { side: 0.4, puff: 0.38 });
    for (const sx of [-0.34, 0.34]) {
      F.box(sx, 0.50, 0.02, 0.065, 0.22, 0.58, 0, lac, 'lacquer');
      F.box(sx, 0.70, 0.29, 0.075, 0.04, 0.08, 0, br, 'bronze');
    }
    F.box(0, 0.48, -0.31, 0.72, 0.74, 0.06, 0, lac, 'lacquer');
    for (let i = 0; i < 3; i++) F.box(0, 1.22 + i * 0.04, -0.31, 0.68 - i * 0.18, 0.04, 0.075, 0, br, 'bronze');
    etFurn_closedEyeMask(F, 0, 0.84, -0.27, 0.72, jade, 'jade', F.col('black'), br, 'bronze');
  }
});

FURN({
  key: 'et_common_door_mask_altar', name: 'Household Threshold Door-Mask Altar', culture: 'eternian', tier: 'common', type: 'altar', setting: 'both',
  rooms: ['antechamber', 'hall', 'living', 'shrine', 'court'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['plaster', 'timber', 'terracotta', 'ceramic', 'bronze', 'emissive', 'cloth'],
  w: 1.04, d: 0.44, h: 1.74, variants: 1,
  build: function (F) {
    const lime = F.col('lime'), tim = F.col('timber'), br = F.col('bronze');
    F.box(0, 0, -0.01, 1.00, 0.84, 0.40, 0, lime, 'plaster');
    F.box(0, 0.84, 0, 1.04, 0.06, 0.44, 0, tim, 'timber' in F ? 'wood' : 'wood');
    F.box(0, 0.90, -0.16, 0.98, 0.70, 0.08, 0, lime, 'plaster');
    for (const sx of [-0.44, 0.44]) F.box(sx, 0.90, -0.02, 0.09, 0.70, 0.34, 0, tim, 'wood');
    F.box(0, 1.60, -0.01, 1.04, 0.08, 0.42, 0, tim, 'wood');
    F.box(0, 1.68, -0.02, 0.76, 0.06, 0.34, 0, F.col('celadonDark'), 'ceramic');
    etFurn_closedEyeMask(F, 0, 1.04, -0.06, 1.15, F.col('terracotta'), 'terracotta', F.col('black'), F.col('celadon'), 'ceramic');
    F.lathe(0, 0.90, 0.10, [[0.045, 0], [0.075, 0.05], [0.06, 0.10]], 0, br, 'bronze', { nu: 14 });
    for (const sx of [-0.26, 0.26]) F.box(sx, 0.92, 0.12, 0.03, 0.045, 0.03, 0, F.col('flame'), 'glow');
    F.decal(0, 0.34, 0.195, 0.34, 0.36, 0, 'et_door_altar_home',
      etFurn_paintStatePlaque('home', F.css(F.col('porcelain')), F.css(br), F.css(F.col('black')), F.css(br), 37), 'cloth');
  }
});

FURN({
  key: 'et_common_tea_brazier', name: 'Octagonal Bronze and Celadon Tea Brazier', culture: 'eternian', tier: 'common', type: 'brazier', setting: 'both',
  rooms: ['living', 'hall', 'office', 'parlour', 'tavern', 'study'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'ceramic', 'bronze', 'metal', 'emissive'],
  w: 0.72, d: 0.72, h: 0.68, variants: 1,
  build: function (F) {
    const tim = F.col('timber'), cel = F.col('celadon'), br = F.col('bronze');
    F.frustum(0, 0, 0, 0.34, 0.30, 0.14, 0, tim, 'wood', 8);
    F.lathe(0, 0.14, 0, [[0.22, 0], [0.31, 0.12], [0.29, 0.26], [0.25, 0.30]], 0, cel, 'ceramic', { nu: 18 });
    F.cyl(0, 0.38, 0, 0.21, 0.05, 0, F.col('ember'), 'glow', 14);
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3;
      F.rod(Math.cos(a) * 0.16, 0.40, Math.sin(a) * 0.16, Math.cos(a) * 0.08, 0.47, Math.sin(a) * 0.08, 0.012, br, 'bronze');
    }
    F.lathe(0, 0.46, 0, [[0.09, 0], [0.145, 0.08], [0.12, 0.16], [0.06, 0.19]], 0, F.col('gunmetal'), 'metal', { nu: 16 });
    F.tube([[0.12, 0.54, 0], [0.20, 0.59, 0], [0.23, 0.63, 0]], 0.016, br, 'bronze', { seg: 8 });
    F.tube([[-0.09, 0.62, 0], [0, 0.68, 0], [0.09, 0.62, 0]], 0.012, br, 'bronze', { seg: 8 });
    F.lamp(0, 0.42, 0, 0.65, 5);
  }
});

FURN({
  key: 'et_farside_kelp_drying_frame', name: 'Farside Bull-Kelp and Soda-Wrack Drying Frame', culture: 'eternian', tier: 'poor', type: 'rack', job: 'salt', setting: 'outdoor',
  rooms: ['yard', 'court', 'workshop'], anchor: 'floor', clearance: { front: 0.8, back: 0.8 },
  materials: ['timber', 'stone', 'foliage', 'rope', 'cloth'],
  w: 2.08, d: 0.86, h: 1.86, variants: 1,
  build: function (F) {
    const wd = F.col('timberLight'), st = F.col('stone'), kb = F.col('kelpBrown'), ko = F.col('kelpOlive');
    for (const sx of [-0.92, 0.92]) {
      for (const sz of [-0.36, 0.36]) F.box(sx, 0, sz, 0.18, 0.14, 0.18, 0, st, 'stone');
      F.beam(sx, 0.12, -0.34, sx, 1.80, 0, 0.075, 0.075, wd, 'wood');
      F.beam(sx, 0.12, 0.34, sx, 1.80, 0, 0.075, 0.075, wd, 'wood');
    }
    F.rod(-1.02, 1.78, 0, 1.02, 1.78, 0, 0.042, wd, 'wood');
    F.rod(-0.98, 1.18, 0, 0.98, 1.18, 0, 0.032, wd, 'wood');
    for (let k = -4; k <= 4; k++) {
      const x = k * 0.19, col = k % 2 ? kb : ko;
      F.tube([[x, 1.78, 0], [x + 0.02, 1.32, 0.05], [x - 0.02, 0.82, -0.03], [x + 0.01, 0.36, 0.02]], 0.038, col, 'leafy', { seg: 8 });
    }
    F.cyl(0.86, 1.18, 0.14, 0.11, 0.08, Math.PI / 2, F.col('reed'), 'rope', 12);
    F.decal(-0.78, 1.24, 0.16, 0.24, 0.32, 0, 'et_farside_kelp_tally',
      etFurn_paintStatePlaque('salt', F.css(F.col('coralLime')), F.css(wd), F.css(F.col('black')), F.css(F.col('vermilion')), 41), 'cloth');
  }
});

FURN({
  key: 'et_farside_octopus_pot_stack', name: 'Farside Rope-Strung Octopus Trap Pot Stack', culture: 'eternian', tier: 'poor', type: 'stack', job: 'fishing', setting: 'both',
  rooms: ['yard', 'store', 'storage', 'workshop'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'terracotta', 'rope', 'bone'],
  w: 1.18, d: 0.88, h: 0.94, variants: 1,
  build: function (F) {
    const wd = F.col('timberLight'), tc = F.col('terracotta'), rp = F.col('reed');
    F.box(0, 0, 0, 1.14, 0.09, 0.84, 0, wd, 'wood');
    for (let r = 0; r < 2; r++) for (let c = -1; c <= 1; c++) {
      const x = c * 0.31, z = -0.18 + r * 0.36;
      F.lathe(x, 0.09, z, [[0.075, 0], [0.145, 0.18], [0.125, 0.36], [0.075, 0.46], [0.092, 0.50]], 0, F.shade(tc, (c + r) * 0.05), 'terracotta', { nu: 14 });
    }
    for (const c of [-0.16, 0.16]) {
      F.lathe(c, 0.56, 0, [[0.07, 0], [0.135, 0.16], [0.11, 0.32], [0.08, 0.38]], 0, F.shade(tc, 0.06), 'terracotta', { nu: 14 });
    }
    F.tube([[-0.42, 0.54, 0.22], [-0.10, 0.62, 0.28], [0.24, 0.58, 0.24], [0.46, 0.22, 0.32]], 0.024, rp, 'rope', { seg: 8 });
    for (let f = 0; f < 3; f++) F.ell(-0.34 + f * 0.28, 0.60, 0.26, 0.055, 0.04, 0.055, 0, F.col('coralLime'), 'shell');
  }
});

FURN({
  key: 'et_farside_corallime_trough', name: 'Farside Calcined Coral-Lime Slaking Trough', culture: 'eternian', tier: 'common', type: 'workstation', job: 'masonry', setting: 'both',
  rooms: ['workshop', 'yard'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'timber', 'plaster', 'wicker', 'metal'],
  w: 1.72, d: 0.92, h: 0.82, variants: 1,
  build: function (F) {
    const st = F.col('stone'), tim = F.col('timber'), cl = F.col('coralLime');
    F.box(-0.16, 0, 0, 1.32, 0.14, 0.86, 0, st, 'stone');
    for (const sz of [-0.37, 0.37]) F.box(-0.16, 0.14, sz, 1.30, 0.42, 0.09, 0, tim, 'wood');
    for (const sx of [-0.77, 0.45]) F.box(sx, 0.14, 0, 0.09, 0.42, 0.66, 0, tim, 'wood');
    F.box(-0.16, 0.14, 0, 1.12, 0.32, 0.64, 0, cl, 'plaster');
    /* Long-handled lime-slaking hoe resting across rim + wicker coral-rubble basket */
    F.rod(-0.74, 0.58, -0.24, 0.54, 0.76, 0.26, 0.022, F.col('timberLight'), 'wood');
    F.box(-0.68, 0.52, -0.22, 0.04, 0.16, 0.22, 0.35, F.col('gunmetal'), 'metal');
    F.lathe(0.66, 0, 0.08, [[0.14, 0], [0.20, 0.22], [0.22, 0.38]], 0, F.col('reed'), 'wicker', { nu: 14 });
    F.blob(0.66, 0.38, 0.08, 0.17, 0.09, 0, cl, 'stone');
  }
});

FURN({
  key: 'et_farport_mage_tally_desk', name: 'Farport Ma-Ge Quarantine and Bonded Tally Desk', culture: 'eternian', tier: 'common', type: 'desk', job: 'customs', setting: 'indoor',
  rooms: ['office', 'store', 'hall', 'guardroom'], anchor: 'floor', clearance: { front: 0.9, back: 0.8 },
  materials: ['timber', 'bronze', 'metal', 'cloth'],
  w: 1.56, d: 0.84, h: 1.22, variants: 1,
  build: function (F) {
    const tk = F.col('teak'), br = F.col('bronze'), gm = F.col('gunmetal');
    F.box(0, 0, 0, 1.52, 0.76, 0.80, 0, tk, 'wood');
    F.box(0, 0.76, 0, 1.56, 0.06, 0.84, 0, F.shade(tk, 0.08), 'wood');
    for (const sx of [-0.74, 0.74]) F.box(sx, 0.04, 0.39, 0.06, 0.72, 0.04, 0, br, 'bronze');
    /* Quarantine wicket grille + abacus + bonded ledger + Ma-Ge boundary placard */
    for (const sx of [-0.68, 0.68]) F.box(sx, 0.82, 0.24, 0.06, 0.38, 0.06, 0, br, 'bronze');
    F.box(0, 1.16, 0.24, 1.44, 0.06, 0.08, 0, br, 'bronze');
    for (let b = -4; b <= 4; b++) {
      if (Math.abs(b) <= 1) continue;
      F.rod(b * 0.13, 0.82, 0.24, b * 0.13, 1.16, 0.24, 0.009, gm, 'metal');
    }
    F.box(-0.34, 0.82, -0.06, 0.32, 0.025, 0.18, 0, br, 'bronze');
    F.box(0.24, 0.82, -0.06, 0.42, 0.04, 0.30, 0, F.col('cobalt'), 'cloth');
    F.decal(0, 0.28, 0.408, 0.56, 0.36, 0, 'et_farport_mage_sign',
      etFurn_paintStatePlaque('office:market', F.css(F.col('porcelain')), F.css(F.col('vermilion')), F.css(F.col('black')), F.css(F.col('vermilion')), 43), 'cloth');
  }
});

FURN({
  key: 'et_farport_nacre_chest', name: 'Farport Mother-of-Pearl Camphor Trade Chest', culture: 'eternian', tier: 'court', type: 'storage', setting: 'indoor',
  rooms: ['bedroom', 'living', 'hall', 'office', 'store'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['lacquer', 'nacre', 'bronze'],
  w: 1.24, d: 0.64, h: 0.76, variants: 1,
  build: function (F) {
    const lac = F.col('urushiBlack'), nac = F.col('nacreShell'), br = F.col('bronze');
    F.box(0, 0, 0, 1.18, 0.10, 0.56, 0, F.shade(lac, 0.06), 'lacquer');
    F.box(0, 0.10, 0, 1.20, 0.50, 0.58, 0, lac, 'lacquer');
    F.box(0, 0.60, 0, 1.24, 0.14, 0.62, 0, lac, 'lacquer');
    for (const sx of [-0.57, 0.57]) for (const sz of [-0.27, 0.27]) {
      F.box(sx, 0.10, sz, 0.065, 0.62, 0.065, 0, br, 'bronze');
    }
    /* Mother-of-pearl stepped Art-Deco inlays + brass campaign hasp */
    for (const sx of [-0.34, 0.34]) {
      F.box(sx, 0.24, 0.292, 0.22, 0.22, 0.015, 0, nac, 'nacre');
      F.box(sx, 0.29, 0.302, 0.12, 0.12, 0.012, 0, br, 'bronze');
      F.box(sx, 0.742, 0, 0.22, 0.014, 0.22, Math.PI / 4, nac, 'nacre');
    }
    F.box(0, 0.48, 0.302, 0.16, 0.16, 0.022, 0, br, 'bronze');
  }
});

/* ================================================================ BATTERED ISLE ANTI-SANCTUM PIECES (6) */

FURN({
  key: 'bp_bare_lintel_hearth', name: 'Battered Isle Chiselled-Lintel Scoria Hearth', culture: 'battered_isle', tier: 'common', type: 'stove', role: 'hearth', setting: 'indoor',
  rooms: ['living', 'kitchen', 'hall', 'tavern'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['stone', 'metal', 'emissive'],
  w: 1.36, d: 0.78, h: 1.84, variants: 1,
  build: function (F) {
    const sc = F.col('scoria'), ba = F.col('basaltAsh'), ch = F.col('chiselPale'), nk = F.col('cupronickel');
    F.box(0, 0, 0, 1.36, 0.14, 0.78, 0, F.col('scoriaDark'), 'stone');
    for (const sx of [-0.46, 0.46]) F.box(sx, 0.14, -0.04, 0.40, 0.86, 0.66, 0, sc, 'stone');
    F.box(0, 0.14, -0.28, 0.56, 0.86, 0.20, 0, F.col('scoriaDark'), 'stone');
    /* Bare basalt lintel with deliberately gouged-blank central boss (0 masks, 0 closed eyes!) */
    F.box(0, 1.00, -0.02, 1.34, 0.26, 0.70, 0, ba, 'stone');
    F.box(0, 1.04, 0.325, 0.42, 0.18, 0.03, 0, ch, 'stone');
    for (let g = -2; g <= 2; g++) F.box(g * 0.07, 1.06, 0.342, 0.022, 0.14, 0.012, 0.22, sc, 'stone');
    F.box(0, 1.26, -0.08, 1.06, 0.58, 0.56, 0, sc, 'stone');
    /* Iron grate, driftwood embers & cupronickel sea-kettle */
    F.box(0, 0.18, 0.06, 0.46, 0.12, 0.34, 0, F.col('ember'), 'glow');
    F.lathe(0.06, 0.34, 0.08, [[0.09, 0], [0.14, 0.09], [0.11, 0.18]], 0, nk, 'metal', { nu: 14 });
    F.rod(-0.26, 0.62, 0.08, 0.14, 0.62, 0.08, 0.016, F.col('ironDark'), 'metal');
    F.lamp(0, 0.32, 0.20, 0.9, 6);
  }
});

FURN({
  key: 'bp_free_latin_block_press', name: 'Battered Isle Free-Speech Latin and Sa-ma Hand Press', culture: 'battered_isle', tier: 'common', type: 'workstation', job: 'scribing', setting: 'indoor',
  rooms: ['workshop', 'office', 'study', 'hall'], anchor: 'floor', clearance: { front: 0.9, back: 0.6 },
  materials: ['timber', 'metal', 'cloth'],
  w: 1.48, d: 0.92, h: 1.68, variants: 1,
  build: function (F) {
    const ok = F.col('driftOak'), tk = F.col('hullTeak'), ir = F.col('ironDark'), nk = F.col('nickelSteel');
    for (const sx of [-0.62, 0.62]) for (const sz of [-0.38, 0.38]) {
      F.box(sx, 0, sz, 0.11, 0.76, 0.11, 0, tk, 'wood');
    }
    F.box(0, 0.76, 0, 1.46, 0.08, 0.90, 0, ok, 'wood');
    /* Cast nickel-iron Albion arch, pull-bar lever & platen */
    for (const sx of [-0.34, 0.34]) F.box(sx, 0.84, -0.06, 0.10, 0.76, 0.12, 0, ir, 'metal');
    F.box(0, 1.54, -0.06, 0.84, 0.14, 0.16, 0, ir, 'metal');
    F.cyl(0, 1.08, -0.06, 0.055, 0.46, 0, nk, 'metal', 12);
    F.rod(0, 1.26, -0.06, 0.56, 1.22, 0.34, 0.024, nk, 'metal');
    F.box(0, 1.02, -0.06, 0.52, 0.05, 0.40, 0, nk, 'metal');
    /* Contraband Latin + sa-ma broadsheets */
    F.decal(-0.02, 0.845, 0.18, 0.46, 0.30, 0, 'bp_latin_sheet_bed',
      etFurn_paintBatteredBroadsheet(F.css(F.col('pamphletPaper')), F.css(F.col('inkBlack')), F.css(F.col('figRed')), false), 'cloth');
    F.box(0.50, 0.84, 0.10, 0.32, 0.16, 0.42, 0, F.col('pamphletPaper'), 'cloth');
  }
});

FURN({
  key: 'bp_wash_face_lye_basin', name: 'Wash-Face Unmasking Lye and Scrubbing Basin', culture: 'battered_isle', tier: 'common', type: 'workstation', job: 'healing', setting: 'both',
  rooms: ['antechamber', 'hall', 'bath', 'court', 'sanctuary'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['timber', 'metal', 'plaster', 'terracotta', 'cloth'],
  w: 1.08, d: 0.74, h: 1.12, variants: 1,
  build: function (F) {
    const tk = F.col('hullTeak'), nk = F.col('cupronickel'), lye = F.col('lyeWhite');
    for (const sx of [-0.44, 0.44]) for (const sz of [-0.28, 0.28]) {
      F.box(sx, 0, sz, 0.09, 0.76, 0.09, 0, tk, 'wood');
    }
    F.box(0, 0.72, 0, 1.06, 0.07, 0.70, 0, F.col('driftOak'), 'wood');
    F.box(0, 0.79, -0.30, 1.04, 0.32, 0.05, 0, tk, 'wood');
    /* Hammered cupronickel washbasin filled with wood-ash lye water + scrubbing brushes */
    F.lathe(-0.10, 0.79, 0.02, [[0.18, 0], [0.27, 0.12], [0.29, 0.18]], 0, nk, 'metal', { nu: 18 });
    F.cyl(-0.10, 0.90, 0.02, 0.24, 0.03, 0, lye, 'plaster', 16);
    F.box(0.32, 0.79, 0.04, 0.16, 0.06, 0.10, 0.18, lye, 'plaster');
    F.box(0.32, 0.79, -0.14, 0.18, 0.05, 0.08, -0.2, F.col('driftOak'), 'wood');
    /* Discard bucket below holding a shattered/cloven terracotta State mask! */
    F.lathe(0.14, 0, 0.04, [[0.14, 0], [0.18, 0.28]], 0, tk, 'wood', { nu: 12 });
    F.box(0.10, 0.26, 0.02, 0.12, 0.14, 0.06, 0.35, F.col('terracotta'), 'terracotta');
    F.box(0.20, 0.25, 0.06, 0.11, 0.13, 0.06, -0.42, F.col('terracotta'), 'terracotta');
    F.pillow(-0.46, 0.92, -0.24, 0.18, 0.24, 0.06, 0, F.col('sailcloth'), 'cloth', { side: 0.2, puff: 0.3 });
  }
});

FURN({
  key: 'bp_open_eye_figurehead_totem', name: 'Open-Eyed Nine-Hull Ship Figurehead Post', culture: 'battered_isle', tier: 'court', type: 'shrine', setting: 'both',
  rooms: ['hall', 'court', 'tavern', 'yard', 'antechamber'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'timber', 'metal', 'bone', 'obsidian', 'rope', 'cloth'],
  w: 0.84, d: 0.82, h: 2.26, variants: 1,
  build: function (F) {
    const sc = F.col('scoria'), tk = F.col('hullTeak'), oc = F.col('figOchre'), nk = F.col('cupronickel');
    F.frustum(0, 0, 0, 0.40, 0.34, 0.24, 0, sc, 'stone', 8);
    F.cyl(0, 0.24, 0, 0.22, 0.14, 0, nk, 'metal', 14);
    F.beam(0, 0.36, -0.06, 0, 1.54, 0.06, 0.28, 0.28, tk, 'wood');
    /* Carved wooden ship figurehead bust with WIDE-OPEN staring white-shell & obsidian-pupil eyes! */
    F.box(0, 1.38, 0.08, 0.38, 0.44, 0.32, 0, oc, 'wood');
    F.box(0, 1.82, 0.06, 0.30, 0.36, 0.28, 0, F.shade(oc, 0.06), 'wood');
    F.box(0, 1.94, 0.21, 0.06, 0.12, 0.05, 0, F.shade(oc, 0.10), 'wood');
    for (const ex of [-0.075, 0.075]) {
      F.ell(ex, 2.02, 0.20, 0.042, 0.032, 0.022, 0, F.col('eyeWhite'), 'shell');
      F.ball(ex, 2.02, 0.218, 0.018, F.col('scoriaDark'), 'obsidian');
    }
    F.box(0, 2.18, 0.04, 0.34, 0.08, 0.30, 0, F.col('figIndigo'), 'wood');
    F.tube([[-0.24, 0.40, 0.18], [0, 0.46, 0.26], [0.24, 0.40, 0.18]], 0.034, F.col('rope'), 'rope', { seg: 8 });
    F.decal(0, 0.72, 0.215, 0.26, 0.34, 0, 'bp_figurehead_ix',
      etFurn_paintBatteredBroadsheet(F.css(F.col('sailcloth')), F.css(F.col('inkBlack')), F.css(F.col('figRed')), true), 'cloth');
  }
});

FURN({
  key: 'bp_nickel_crucible_anvil', name: 'Seamount Nickel-Steel Crucible and Horned Anvil', culture: 'battered_isle', tier: 'common', type: 'workstation', job: 'smithing', setting: 'both',
  rooms: ['workshop', 'yard'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'metal', 'stone', 'bronze', 'emissive'],
  w: 1.42, d: 0.84, h: 0.96, variants: 1,
  build: function (F) {
    const ok = F.col('driftOak'), nk = F.col('nickelSteel'), ir = F.col('ironDark'), sc = F.col('scoria');
    F.cyl(-0.18, 0, 0, 0.30, 0.56, 0, ok, 'wood', 14);
    F.cyl(-0.18, 0.44, 0, 0.312, 0.05, 0, ir, 'metal', 14);
    /* Double-horned marine cupronickel-steel anvil */
    F.box(-0.18, 0.56, 0, 0.36, 0.18, 0.24, 0, F.shade(nk, -0.10), 'metal');
    F.box(-0.18, 0.74, 0, 0.52, 0.16, 0.20, 0, nk, 'metal');
    F.tube([[-0.44, 0.82, 0], [-0.56, 0.83, 0], [-0.66, 0.84, 0]], t => 0.068 * (1 - 0.65 * t), nk, 'metal', { seg: 10 });
    F.tube([[0.08, 0.82, 0], [0.22, 0.83, 0], [0.34, 0.84, 0]], t => 0.062 * (1 - 0.60 * t), nk, 'metal', { seg: 10 });
    /* Scoria crucible stand with glowing molten nickel-bronze + tsunami-gong blank */
    F.cyl(0.44, 0, 0.04, 0.22, 0.26, 0, sc, 'stone', 12);
    F.lathe(0.44, 0.26, 0.04, [[0.11, 0], [0.16, 0.22], [0.15, 0.32]], 0, F.col('basaltAsh'), 'stone', { nu: 14 });
    F.cyl(0.44, 0.54, 0.04, 0.12, 0.05, 0, F.col('moltenNickel'), 'glow', 12);
    F.cyl(-0.54, 0.24, 0.28, 0.18, 0.035, Math.PI / 2.3, F.col('bronzeGong'), 'bronze', 16);
    F.lamp(0.44, 0.62, 0.04, 0.7, 5);
  }
});

FURN({
  key: 'bp_nine_hull_chart_table', name: 'Nine-Hull Seamount and Tsunami Drawdown Chart Table', culture: 'battered_isle', tier: 'court', type: 'table', setting: 'indoor',
  rooms: ['office', 'hall', 'study', 'guardroom'], anchor: 'floor', clearance: { front: 0.8, back: 0.8 },
  materials: ['timber', 'metal', 'bronze', 'cloth'],
  w: 1.76, d: 1.06, h: 1.16, variants: 1,
  build: function (F) {
    const tk = F.col('hullTeak'), ok = F.col('driftOak'), nk = F.col('cupronickel'), bg = F.col('bronzeGong');
    for (const sx of [-0.74, 0.74]) for (const sz of [-0.42, 0.42]) {
      F.box(sx, 0, sz, 0.10, 0.76, 0.10, 0, tk, 'wood');
    }
    F.box(0, 0.20, 0, 1.44, 0.06, 0.36, 0, tk, 'wood');
    F.box(0, 0.76, 0, 1.76, 0.08, 1.06, 0, ok, 'wood');
    for (const sx of [-0.85, 0.85]) F.box(sx, 0.77, 0, 0.05, 0.07, 1.04, 0, nk, 'metal');
    /* Upright rear drawdown index board + spread chart on tabletop + dividers & sounding leads */
    F.box(0, 0.84, -0.44, 1.32, 0.32, 0.05, 0, tk, 'wood');
    F.decal(0, 0.86, -0.408, 1.22, 0.28, 0, 'bp_seamount_chart_top',
      etFurn_paintBatteredBroadsheet(F.css(F.col('sailcloth')), F.css(F.col('inkBlack')), F.css(F.col('figRed')), true), 'cloth');
    F.box(-0.04, 0.84, 0.06, 1.26, 0.015, 0.72, 0, F.col('sailcloth'), 'cloth');
    for (const sx of [-0.62, 0.56]) F.cyl(sx, 0.855, -0.22, 0.045, 0.03, 0, nk, 'metal', 10);
    F.rod(0.46, 0.86, 0.14, 0.64, 0.86, 0.26, 0.012, bg, 'bronze');
  }
});
