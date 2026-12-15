/* ======================================================================
   Ring Sea Islander Masterwork Furniture: Sikau East (Sumba / Kautoa) &
   Hikau West (Rumah / Batak / Toraja), common & court tiers + 17 bespoke
   sculpted pieces (1 kava tanoa + 16 East/West cultural pieces).
   Influences: Polynesian, Sumba, Toraja, Batak, Micronesian navigation.
   Materials: koa & ironwood, pandanus mats, tapa barkcloth, hinggi ikat,
   coir/sennit cordage, gourd, giant clam shell, nacre shell-money, brass
   mamuli, carved water-buffalo horn, Valapo bamboo-piston charcoal forge.
   HARD LAWS:
     - Grounded at y = 0, +Z front, Wall pieces flush to z = -d/2.
     - 0% English prose on decals (Sikau/Hikau geometric ikat, stick-chart,
       & shell-tally iconography only).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('islander', { name: 'Ring Sea Islanders', pack: 'ringsea-islander',
  influences: 'Polynesian, Sumba (Sikau East), Toraja & Batak (Hikau West), Micronesian drua stick-charts',
  materials: 'koa & ironwood, pandanus, tapa cloth, hinggi ikat, coir/sennit, gourd, giant clam shell, nacre shell-money, brass mamuli, buffalo horn, basalt lava stone',
  palette: {
    timberKoa: 0x7a4a2a, timberKoaDark: 0x4a2a14, timberKoaLight: 0x9a6a3a, ironwood: 0x382012,
    bambooGold: 0xb9964c, bambooGreen: 0x7f8e48,
    tapaBark: 0x8a5a32, tapaSand: 0xc49a5a, tapaWhite: 0xf0e8d4, clothSea: 0x2a7a7a, clothRedEarth: 0x9a3a2a, indigoIkat: 0x223854,
    pandanus: 0xb09050, pandanusPale: 0xc8b070,
    shellWhite: 0xe8e4d8, shellPearl: 0xdcdde6, nacrePink: 0xead8dc, coralPink: 0xd88a7a,
    brassMamuli: 0xc89e3c, brassDark: 0x8c6a22, buffaloHorn: 0x262220, hornTip: 0x564c42,
    stoneLava: 0x3a3634, basaltSmooth: 0x2c2a29, clayBrown: 0x8a5a3a, ropeCoir: 0xa08050,
    iron: 0x3a3630, saltWhite: 0xf2efe6, reefFish: 0xa8523e,
    flame: 0xffb04a, ember: 0xd9762c, gourdGreen: 0x8a9a50
  } });
/* END PALETTE */

const ISL_COMMON = {
  emblem: { field: 'tapaBark', edge: 'timberKoaDark', band: 'tapaSand', ink: 'tapaWhite' },
  wood: 'timberKoa', woodDark: 'timberKoaDark', woodLight: 'timberKoaLight', woodFam: 'wood',
  cloth: ['tapaBark', 'tapaSand', 'tapaWhite', 'clothSea'], clothFam: 'cloth',
  accent: 'shellWhite', accentFam: 'bone', metal: 'iron', metalFam: 'metal',
  clay: 'gourdGreen', clayFam: 'stone', stone: 'stoneLava', stoneFam: 'stone', rope: 'ropeCoir',
  flame: 'flame', ember: 'ember',
  legs: 'lashed', motif: 'wave', bedBase: 'woven', seat: 'woven', finial: 'none',
  hearth: 'stone', fire: 'pit', lamp: 'oil', rug: 'reed', screen: 'reed', store: 'gourds',
  shelfFill: 'bundles', rack: 'nets', art: 'mask', art2: 'panel', statue: 'idol', tapestry: 'moon',
  canopy: false, board: 'bark'
};
const ISL_COURT = Object.assign({}, ISL_COMMON, {
  cloth: ['tapaWhite', 'clothRedEarth', 'clothSea', 'tapaSand'],
  accent: 'shellPearl', accentFam: 'nacre', motif: 'wave', finial: 'disc', statue: 'idol', screen: 'carved', rug: 'woven', art: 'mask', art2: 'shield'
});
FK.set({ culture: 'islander', tier: 'common', S: ISL_COMMON, names: {
  bed: 'Lashed sleeping frame', bench: 'Lashed koa bench', chair: 'Woven-seat chair', stool: 'Lashed stool', table: 'Koa table',
  low_table: 'Low koa table', desk: 'Tally desk', chest: 'Koa chest', bookcase: 'Bundle shelves', wall_shelves: 'Gourd shelves',
  store: 'Gourds', hearth: 'Lava-stone hearth', fire: 'Fire pit', lamp: 'Coconut-oil lamp on a post', candle: 'Shell oil lamp',
  hanging: 'Hanging oil bowl', rug: 'Pandanus mat', screen: 'Pandanus screen', counter: 'Trade counter', workbench: 'Workbench',
  loom: 'Tapa beating frame', rack: 'Net rack', ladder: 'Ladder', board: 'Bark tally board', art: 'Carved mask', bowl: 'Gourd bowl',
  jug: 'Gourd and cups', books: 'Tally sticks' } });
FK.set({ culture: 'islander', tier: 'court', S: ISL_COURT, names: {
  bed: 'Chief\'s dais bed', throne: 'Chief\'s seat', divan: 'Chief\'s divan', table: 'Chief\'s feast table', low_table: 'Shell-inlaid low table',
  desk: 'Chief\'s tally desk', cabinet: 'Shell-inlaid cabinet', bookcase: 'Chief\'s shelves', hearth: 'Great lava hearth', fire: 'Iron fire-bowl',
  lamp: 'Shell-inlaid lamp post', candelabra: 'Shell oil lamps', hanging: 'Hanging oil bowl', carpet: 'Great woven mat', screen: 'Carved screen',
  tapestry: 'Moon tapa hanging', art: 'Great mask', statue: 'Tiki', jug: 'Shell-inlaid gourd', bowl: 'Shell-inlaid bowl' } });

/* Deterministic pure-canvas Sumba hinggi ikat & mamuli diamond painter (0 English!). */
function islFurn_paintHinggiIkat(bgCss, rustCss, creamCss, seaCss, brassCss) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    const bands = 5, bh = H / bands;
    for (let b = 0; b < bands; b++) {
      const y0 = b * bh;
      ctx.fillStyle = b % 2 === 0 ? rustCss : bgCss;
      ctx.fillRect(0, y0 + 2, W, bh - 4);
      ctx.strokeStyle = creamCss;
      ctx.lineWidth = Math.max(1.5, H * 0.012);
      ctx.beginPath();
      ctx.moveTo(0, y0 + 3); ctx.lineTo(W, y0 + 3);
      ctx.moveTo(0, y0 + bh - 3); ctx.lineTo(W, y0 + bh - 3);
      ctx.stroke();
      const cols = 4, cw = W / cols;
      for (let c = 0; c < cols; c++) {
        const cx = (c + 0.5) * cw, cy = y0 + bh * 0.5, rx = cw * 0.34, ry = bh * 0.32;
        ctx.strokeStyle = b % 2 === 0 ? creamCss : brassCss;
        ctx.lineWidth = Math.max(1.8, Math.min(W, H) * 0.018);
        ctx.beginPath();
        ctx.moveTo(cx, cy - ry); ctx.lineTo(cx + rx, cy); ctx.lineTo(cx, cy + ry); ctx.lineTo(cx - rx, cy);
        ctx.closePath();
        ctx.stroke();
        ctx.fillStyle = seaCss;
        ctx.beginPath();
        ctx.arc(cx, cy, Math.min(rx, ry) * 0.32, 0, Math.PI * 2);
        ctx.fill();
      }
    }
  };
}

/* Deterministic pure-canvas Micronesian / Hikau swell-wave & star-compass chart painter (0 English!). */
function islFurn_paintStickChart(bgCss, caneCss, shellCss, seaCss) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    ctx.strokeStyle = seaCss;
    ctx.lineWidth = Math.max(2, Math.min(W, H) * 0.025);
    ctx.strokeRect(5, 5, W - 10, H - 10);
    ctx.strokeStyle = caneCss;
    ctx.lineWidth = Math.max(2, Math.min(W, H) * 0.022);
    for (const k of [-0.28, 0, 0.28]) {
      ctx.beginPath();
      ctx.moveTo(10, H * (0.5 + k));
      ctx.quadraticCurveTo(W * 0.5, H * (0.5 - k * 1.35), W - 10, H * (0.5 + k));
      ctx.stroke();
    }
    ctx.beginPath();
    ctx.moveTo(12, 12); ctx.lineTo(W - 12, H - 12);
    ctx.moveTo(W - 12, 12); ctx.lineTo(12, H - 12);
    ctx.stroke();
    for (const [ux, uy] of [[0.5, 0.5], [0.24, 0.30], [0.76, 0.32], [0.28, 0.72], [0.74, 0.70]]) {
      ctx.fillStyle = shellCss;
      ctx.beginPath();
      ctx.arc(W * ux, H * uy, Math.max(3.5, Math.min(W, H) * 0.042), 0, Math.PI * 2);
      ctx.fill();
    }
  };
}

/* Deterministic pandan woven chevron mat painter (0 English!). */
function islFurn_paintPandanWeave(baseCss, paleCss, barkCss) {
  return function (ctx, W, H) {
    ctx.fillStyle = baseCss;
    ctx.fillRect(0, 0, W, H);
    const step = Math.max(10, Math.round(Math.min(W, H) / 9));
    ctx.strokeStyle = paleCss;
    ctx.lineWidth = Math.max(2, step * 0.24);
    for (let y = step * 0.5; y < H; y += step) {
      ctx.beginPath();
      for (let x = 0; x <= W; x += step) {
        const dy = ((x / step) % 2 === 0) ? -step * 0.28 : step * 0.28;
        if (x === 0) ctx.moveTo(x, y + dy); else ctx.lineTo(x, y + dy);
      }
      ctx.stroke();
    }
    ctx.strokeStyle = barkCss;
    ctx.lineWidth = Math.max(3, step * 0.32);
    ctx.strokeRect(4, 4, W - 8, H - 8);
  };
}

/* ================================================================ 17 BESPOKE ISLANDER PIECES */

/* 1. Ceremonial Four-Legged Kava Tanoa Bowl (kept & enriched) */
FURN({
  key: 'islander_common_kava_bowl', name: 'Kava bowl', culture: 'islander', tier: 'common', type: 'vessel', setting: 'both',
  rooms: ['hall', 'court', 'tavern', 'yard', 'living', 'isl_uma_house', 'isl_kava_hall'], anchor: 'floor',
  clearance: { front: 0.5, back: 0.5, left: 0.5, right: 0.5 },
  materials: ['timber', 'rope', 'bone', 'nacre'],
  w: 0.72, d: 0.72, h: 0.34, variants: 2, variantNames: ['common-koa', 'nacre-rimmed'],
  build: function (F) {
    const wood = F.col('timberKoaDark');
    for (let i = 0; i < 4; i++) {
      const a = i * F.TAU / 4 + 0.4;
      F.lathe(Math.cos(a) * 0.23, 0, Math.sin(a) * 0.23, [[0.028, 0], [0.032, 0.08], [0.038, 0.15]], 0, wood, 'wood', { nu: 10 });
    }
    F.lathe(0, 0.12, 0, [[0.08, 0], [0.24, 0.05], [0.33, 0.15], [0.35, 0.19], [0.31, 0.19], [0.22, 0.09], [0.0, 0.07]], 0, wood, 'wood', { nu: 20 });
    if (F.variant === 1) {
      for (let k = 0; k < 12; k++) {
        const a = k * F.TAU / 12;
        F.box(Math.cos(a) * 0.33, 0.305, Math.sin(a) * 0.33, 0.022, 0.012, 0.022, a, F.col('shellPearl'), 'nacre');
      }
    }
    F.tube([[0.31, 0.23, 0], [0.35, 0.13, 0.06], [0.34, 0.05, 0.12]], 0.012, F.col('ropeCoir'), 'rope', { seg: 6 });
    F.ball(0.34, 0.04, 0.12, 0.032, F.col('shellWhite'), 'bone');
  }
});

/* 2. Sumba Carved Uma Ancestral Hearth-Rack (Sikau East) */
FURN({
  key: 'islander_uma_hearth_rack', name: 'Sumba Carved Uma Ancestral Hearth-Rack',
  culture: 'islander', tier: 'common', type: 'stove', role: 'hearth',
  setting: 'indoor', rooms: ['kitchen', 'cottage', 'living', 'hall', 'isl_uma_house', 'isl_rumah_longhouse'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.25, left: 0.25, right: 0.25 },
  materials: ['stone', 'timber', 'rope', 'terracotta', 'emissive', 'bamboo', 'reed'],
  w: 1.48, d: 1.18, h: 1.92, variants: 2, variantNames: ['sikau-four-post', 'smoked-grain-loft'],
  build: function (F) {
    /* Basalt kerb & packed ash-bed w/ 3 sacred hearth-stones (mata marapu) */
    F.box(0, 0, 0, 1.38, 0.12, 1.08, 0, F.col('stoneLava'), 'stone');
    F.box(0, 0.12, 0, 1.18, 0.04, 0.88, 0, F.shade('stoneLava', -0.25), 'stone');
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3 + 0.5;
      F.frustum(Math.cos(a) * 0.22, 0.14, Math.sin(a) * 0.20, 0.09, 0.065, 0.20, a, F.col('basaltSmooth'), 'stone', 6);
    }
    F.dome(0, 0.15, 0, 0.20, 0.09, 0, F.col('ember'), 'glow');
    F.lamp(0, 0.28, 0, 1.1, 3.6);
    /* Cooking pot seated on the three hearth stones */
    F.lathe(0, 0.26, 0, [[0.06, 0], [0.18, 0.08], [0.19, 0.18], [0.14, 0.24], [0.16, 0.27]], 0, F.col('clayBrown'), 'terracotta', { nu: 16 });
    /* Four carved koa posts rising to the suspended firewood & marapu seed-rack */
    for (const sx of [-0.58, 0.58]) {
      for (const sz of [-0.42, 0.42]) {
        F.lathe(sx, 0.12, sz, [[0.048, 0], [0.044, 0.72], [0.056, 0.80], [0.042, 0.88], [0.044, 1.72]], 0, F.col('timberKoaDark'), 'wood', { nu: 10 });
        F.cyl(sx, 1.24, sz, 0.056, 0.035, 0, F.col('ropeCoir'), 'rope');
      }
    }
    /* Lower drying hurdle (y=1.24) & upper ancestral seed-offering shelf (y=1.72) */
    for (const ryY of [1.24, 1.72]) {
      F.box(0, ryY, -0.42, 1.28, 0.05, 0.06, 0, F.col('timberKoa'), 'wood');
      F.box(0, ryY, 0.42, 1.28, 0.05, 0.06, 0, F.col('timberKoa'), 'wood');
      F.box(-0.58, ryY, 0, 0.06, 0.05, 0.92, 0, F.col('timberKoa'), 'wood');
      F.box(0.58, ryY, 0, 0.06, 0.05, 0.92, 0, F.col('timberKoa'), 'wood');
      for (let k = -4; k <= 4; k++) {
        F.rod(k * 0.12, ryY + 0.04, -0.40, k * 0.12, ryY + 0.04, 0.40, 0.016, F.col('bambooGold'), 'bamboo');
      }
    }
    /* Carved horn-scroll front lintel & gourd/seed bundles on upper loft */
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.44, 1.78, 0.44], [sx * 0.62, 1.84, 0.45], [sx * 0.70, 1.91, 0.44]], (t) => 0.026 * (1 - 0.55 * t), F.col('timberKoaLight'), 'wood', { seg: 7 });
    }
    F.ell(-0.24, 1.83, 0, 0.14, 0.08, 0.18, 0.2, F.col('pandanus'), 'reed');
    F.lathe(0.22, 1.77, 0.04, [[0.05, 0], [0.09, 0.06], [0.04, 0.13], [0.025, 0.16]], 0, F.col('gourdGreen'), 'wood', { nu: 12 });
  }
});

/* 3. Brass-Inlaid Mamuli Heirloom Chest (Sikau / Kautoa) */
FURN({
  key: 'islander_mamuli_heirloom_chest', name: 'Brass-Inlaid Mamuli Heirloom Chest',
  culture: 'islander', tier: 'common', type: 'storage', role: 'chest',
  setting: 'indoor', rooms: ['bedroom', 'cottage', 'living', 'hall', 'study', 'isl_uma_house', 'isl_rumah_longhouse'],
  anchor: 'wall', clearance: { front: 0.55 },
  materials: ['timber', 'bronze', 'nacre', 'rope'],
  w: 1.18, d: 0.58, h: 0.72, variants: 2, variantNames: ['brass-mamuli', 'nacre-court'],
  build: function (F) {
    const bodyCol = F.variant === 0 ? F.col('timberKoaDark') : F.col('ironwood');
    /* Carved stepped bracket feet keeping chest above damp stilt-boards */
    for (const sx of [-0.48, 0.48]) {
      for (const sz of [-0.20, 0.20]) {
        F.frustum(sx, 0, sz, 0.07, 0.055, 0.12, 0, F.col('ironwood'), 'wood', 4);
      }
    }
    /* Chamfered ironwood coffer body + recessed front panel */
    F.box(0, 0.12, 0, 1.10, 0.44, 0.52, 0, bodyCol, 'wood');
    F.box(0, 0.16, 0.264, 0.94, 0.34, 0.02, 0, F.col('timberKoa'), 'wood');
    /* Pitched saddle-lid echoing Sumba/Toraja roof ridge */
    F.box(0, 0.56, 0, 1.16, 0.07, 0.56, 0, F.col('timberKoaLight'), 'wood');
    F.box(0, 0.63, 0, 1.06, 0.06, 0.42, 0, bodyCol, 'wood');
    F.rod(-0.56, 0.70, 0, 0.56, 0.70, 0, 0.022, F.col('brassMamuli'), 'bronze');
    /* Omega-shaped Sumba mamuli ear-pendant brass relief boss on front clasp */
    F.tube([
      [-0.04, 0.44, 0.278], [-0.11, 0.36, 0.278], [-0.09, 0.25, 0.278], [-0.025, 0.24, 0.278]
    ], 0.015, F.col('brassMamuli'), 'bronze', { seg: 7 });
    F.tube([
      [0.04, 0.44, 0.278], [0.11, 0.36, 0.278], [0.09, 0.25, 0.278], [0.025, 0.24, 0.278]
    ], 0.015, F.col('brassMamuli'), 'bronze', { seg: 7 });
    F.box(0, 0.48, 0.278, 0.12, 0.10, 0.022, 0, F.col('brassMamuli'), 'bronze');
    /* Flanking nacre shell-disc lozenges & braided coir side handles */
    for (const sx of [-0.32, 0.32]) {
      F.box(sx, 0.31, 0.276, 0.07, 0.07, 0.02, Math.PI / 4, F.col('shellPearl'), 'nacre');
    }
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.56, 0.38, -0.09], [sx * 0.60, 0.31, 0], [sx * 0.56, 0.38, 0.09]], 0.014, F.col('ropeCoir'), 'rope', { seg: 6 });
    }
  }
});

/* 4. Raised Pandan-Mat Sleeping Platform (Sikau & Hikau) */
FURN({
  key: 'islander_pandan_sleeping_platform', name: 'Raised Pandan-Mat Sleeping Platform',
  culture: 'islander', tier: 'common', type: 'bed', role: 'bed',
  setting: 'indoor', rooms: ['bedroom', 'cottage', 'dormitory', 'barracks', 'isl_uma_house', 'isl_rumah_longhouse'],
  anchor: 'floor', clearance: { front: 0.55, left: 0.35, right: 0.35 },
  materials: ['timber', 'bamboo', 'reed', 'cloth', 'rope'],
  w: 1.98, d: 1.24, h: 0.76, variants: 2, variantNames: ['pandan-hinggi', 'indigo-rumah'],
  build: function (F) {
    /* Six turned koa stilt-legs with coir lashing cuffs */
    for (const sx of [-0.88, 0, 0.88]) {
      for (const sz of [-0.50, 0.50]) {
        F.lathe(sx, 0, sz, [[0.048, 0], [0.042, 0.18], [0.054, 0.24], [0.044, 0.38]], 0, F.col('timberKoaDark'), 'wood', { nu: 10 });
        F.cyl(sx, 0.33, sz, 0.054, 0.032, 0, F.col('ropeCoir'), 'rope');
      }
    }
    /* Mortised perimeter rails & bamboo slat deck */
    F.box(0, 0.34, -0.50, 1.88, 0.08, 0.07, 0, F.col('timberKoa'), 'wood');
    F.box(0, 0.34, 0.50, 1.88, 0.08, 0.07, 0, F.col('timberKoa'), 'wood');
    F.box(-0.88, 0.34, 0, 0.07, 0.08, 1.06, 0, F.col('timberKoa'), 'wood');
    F.box(0.88, 0.34, 0, 0.07, 0.08, 1.06, 0, F.col('timberKoa'), 'wood');
    for (let i = -7; i <= 7; i++) {
      F.rod(i * 0.11, 0.41, -0.47, i * 0.11, 0.41, 0.47, 0.018, F.col('bambooGold'), 'bamboo');
    }
    /* Layered plaited pandanus sleeping mats + hinggi ikat foot-throw + wooden neck-rest / bolster */
    F.pillow(0, 0.46, 0, 1.80, 0.08, 1.00, 0, F.col('pandanus'), 'reed', { side: 0.65, puff: 0.22, round: 7 });
    F.pillow(0.32, 0.51, 0, 0.96, 0.045, 0.96, 0, F.variant === 0 ? F.col('clothRedEarth') : F.col('indigoIkat'), 'cloth', { side: 0.4, puff: 0.25, round: 7 });
    F.bolster(-0.68, 0.55, 0, 0.82, 0.085, Math.PI / 2, F.col('tapaWhite'), 'cloth');
    /* Carved low headboard rail at -X head end */
    F.box(-0.91, 0.42, 0, 0.05, 0.28, 1.06, 0, F.col('timberKoaDark'), 'wood');
    F.tube([[-0.91, 0.70, -0.52], [-0.91, 0.75, 0], [-0.91, 0.70, 0.52]], 0.022, F.col('timberKoaLight'), 'wood', { seg: 7 });
  }
});

/* 5. Vertical Hinggi Ikat Warp-Loom (Sikau / Hikau Weaver) */
FURN({
  key: 'islander_hinggi_ikat_loom', name: 'Vertical Hinggi Ikat Warp-Loom',
  culture: 'islander', tier: 'common', type: 'loom', role: 'loom', job: 'weaving',
  setting: 'both', rooms: ['workshop', 'living', 'cottage', 'hall', 'isl_uma_house', 'isl_weaver_loft'],
  anchor: 'wall', clearance: { front: 0.65 },
  materials: ['timber', 'bamboo', 'cloth', 'rope', 'bone'],
  w: 1.36, d: 0.68, h: 1.86, variants: 2, variantNames: ['rust-hinggi', 'indigo-lau'],
  build: function (F) {
    /* Heavy ironwood sole shoes & raked uprights */
    for (const sx of [-0.58, 0.58]) {
      F.box(sx, 0, 0, 0.12, 0.08, 0.62, 0, F.col('ironwood'), 'wood');
      F.beam(sx, 0.06, 0.12, sx, 1.80, -0.18, 0.08, 0.08, F.col('timberKoaDark'), 'wood');
      F.beam(sx, 0.08, -0.24, sx, 1.05, -0.06, 0.06, 0.06, F.col('timberKoa'), 'wood');
    }
    /* Warp beam (top), cloth beam (bottom), & bamboo shed/heddle rods */
    F.rod(-0.64, 1.72, -0.16, 0.64, 1.72, -0.16, 0.038, F.col('timberKoaLight'), 'wood');
    F.rod(-0.64, 0.42, 0.06, 0.64, 0.42, 0.06, 0.038, F.col('timberKoaLight'), 'wood');
    F.rod(-0.62, 1.16, -0.04, 0.62, 1.16, -0.04, 0.024, F.col('bambooGold'), 'bamboo');
    F.rod(-0.62, 0.94, 0.01, 0.62, 0.94, 0.01, 0.020, F.col('bambooGold'), 'bamboo');
    /* Tensioned warp sheet + woven hinggi ikat cloth panel proud by 2 mm */
    F.beam(0, 0.44, 0.055, 0, 1.70, -0.155, 0.92, 0.022, F.col('tapaSand'), 'cloth');
    const bg = F.css(F.variant === 0 ? F.col('indigoIkat') : F.col('timberKoaDark'));
    F.decal(0, 0.48, 0.052, 0.88, 0.64, 0, 'isl_hinggi_loom_v' + F.variant,
      islFurn_paintHinggiIkat(bg, F.css(F.col('clothRedEarth')), F.css(F.col('tapaWhite')), F.css(F.col('clothSea')), F.css(F.col('brassMamuli'))), 'cloth');
    /* Polished ironwood beater-sword resting across lower shed */
    F.box(0.06, 0.78, 0.04, 1.08, 0.06, 0.022, 0.05, F.col('ironwood'), 'wood');
    /* Wall batten flush to z = -d/2, the raked upright heads lashed back to it with coir */
    F.box(0, 1.70, -0.31, 1.28, 0.08, 0.06, 0, F.col('timberKoaDark'), 'wood');
    for (const sx of [-0.58, 0.58]) F.rod(sx, 1.78, -0.20, sx, 1.74, -0.29, 0.012, F.col('ropeCoir'), 'rope');
  }
});

/* 6. Kautoan Nacre Shell-Money Counting Table (Court / Trade) */
FURN({
  key: 'islander_kautoa_shell_money_table', name: 'Kautoan Nacre Shell-Money Counting Table',
  culture: 'islander', tier: 'court', type: 'desk', role: 'desk', job: 'customs',
  setting: 'indoor', rooms: ['study', 'hall', 'shop', 'isl_kava_hall', 'isl_chief_hall'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.35, left: 0.3, right: 0.3 },
  materials: ['timber', 'nacre', 'bronze', 'rope'],
  w: 1.44, d: 0.78, h: 0.82, variants: 2, variantNames: ['royal-mint', 'harbour-factor'],
  build: function (F) {
    for (const sx of [-0.62, 0.62]) {
      for (const sz of [-0.30, 0.30]) {
        F.lathe(sx, 0, sz, [[0.046, 0], [0.036, 0.22], [0.052, 0.38], [0.038, 0.56], [0.048, 0.72]], 0, F.col('ironwood'), 'wood', { nu: 12 });
      }
      F.box(sx, 0.20, 0, 0.05, 0.05, 0.56, 0, F.col('timberKoaDark'), 'wood');
    }
    F.box(0, 0.20, 0, 1.20, 0.05, 0.06, 0, F.col('timberKoaDark'), 'wood');
    /* Recessed counting board with raised brass & nacre fathom-notches */
    F.box(0, 0.72, 0, 1.42, 0.06, 0.76, 0, F.col('timberKoaDark'), 'wood');
    F.box(0, 0.78, -0.34, 1.42, 0.04, 0.06, 0, F.col('ironwood'), 'wood');
    F.box(-0.68, 0.78, 0, 0.06, 0.04, 0.74, 0, F.col('ironwood'), 'wood');
    F.box(0.68, 0.78, 0, 0.06, 0.04, 0.74, 0, F.col('ironwood'), 'wood');
    /* Nacre fathom-measure inlay strip along front edge */
    for (let k = -5; k <= 5; k++) {
      F.box(k * 0.11, 0.782, 0.31, 0.032, 0.012, 0.032, Math.PI / 4, k % 2 === 0 ? F.col('shellPearl') : F.col('brassMamuli'), k % 2 === 0 ? 'nacre' : 'bronze');
    }
    /* Strung coils of red/white shell-disc money & brass balance pan */
    for (const [cx, cz, col] of [[-0.36, -0.04, 'shellPearl'], [-0.08, 0.04, 'coralPink'], [0.28, -0.08, 'nacrePink']]) {
      F.tube([
        [cx - 0.10, 0.795, cz], [cx, 0.795, cz - 0.10], [cx + 0.10, 0.795, cz], [cx, 0.795, cz + 0.09], [cx - 0.08, 0.795, cz + 0.02]
      ], 0.018, F.col(col), 'nacre', { seg: 8 });
    }
    F.lathe(0.46, 0.78, 0.08, [[0.07, 0], [0.09, 0.025], [0.06, 0.03]], 0, F.col('brassMamuli'), 'bronze', { nu: 14 });
  }
});

/* 7. Hikau Horned-Gable Ancestor Shrine-Cabinet (Rumah / Toraja) */
FURN({
  key: 'islander_hikau_ancestor_shrine_cabinet', name: 'Hikau Horned-Gable Ancestor Shrine-Cabinet',
  culture: 'islander', tier: 'court', type: 'shrine', role: 'altar', job: 'worship',
  setting: 'indoor', rooms: ['shrine', 'hall', 'living', 'isl_rumah_longhouse', 'isl_uma_house', 'isl_chief_hall'],
  anchor: 'wall', clearance: { front: 0.65 },
  materials: ['timber', 'bone', 'nacre', 'bronze', 'cloth'],
  w: 1.12, d: 0.56, h: 1.96, variants: 2, variantNames: ['tongkonan-gable', 'kautoa-marapu'],
  build: function (F) {
    /* Four carved pile-legs lifting the ancestor house-relic off the floor */
    for (const sx of [-0.42, 0.42]) {
      for (const sz of [-0.20, 0.20]) {
        F.lathe(sx, 0, sz, [[0.048, 0], [0.040, 0.36], [0.058, 0.52], [0.044, 0.68]], 0, F.col('ironwood'), 'wood', { nu: 10 });
      }
    }
    /* Lower offering cupboard + carved tau-tau ancestor niche */
    F.box(0, 0.68, -0.02, 0.96, 0.44, 0.48, 0, F.col('timberKoaDark'), 'wood');
    F.box(0, 1.12, -0.04, 0.88, 0.50, 0.42, 0, F.col('ironwood'), 'wood');
    F.box(0, 1.16, 0.16, 0.56, 0.40, 0.04, 0, F.shade('ironwood', -0.35), 'wood');
    /* Seated ancestor figure (tau-tau) with shell eyes inside niche */
    F.lathe(0, 1.16, 0.11, [[0.075, 0], [0.065, 0.16], [0.045, 0.22], [0.058, 0.31], [0.02, 0.35]], 0, F.col('timberKoaLight'), 'wood', { nu: 12 });
    F.box(0, 1.48, 0.15, 0.08, 0.022, 0.02, 0, F.col('shellPearl'), 'nacre');
    /* Soaring Hikau saddle-backed tongkonan roof ridge + water-buffalo horns on front gable post */
    F.box(0, 1.62, -0.02, 1.04, 0.10, 0.50, 0, F.col('clothRedEarth'), 'wood');
    F.tube([[-0.55, 1.90, 0.02], [-0.20, 1.72, 0.02], [0.20, 1.72, 0.02], [0.55, 1.90, 0.02]], 0.048, F.col('timberKoaDark'), 'wood', { seg: 8 });
    for (const sx of [-1, 1]) {
      F.tube([[0, 1.56, 0.22], [sx * 0.18, 1.60, 0.25], [sx * 0.28, 1.74, 0.24]], (t) => 0.028 * (1 - 0.65 * t), F.col('buffaloHorn'), 'bone', { seg: 8 });
    }
    F.box(0, 0.90, 0.23, 0.10, 0.10, 0.02, Math.PI / 4, F.col('brassMamuli'), 'bronze');
  }
});

/* 8. Outrigger Drua Stick- & Star-Chart Table */
FURN({
  key: 'islander_drua_star_chart_table', name: 'Outrigger Drua Star-Chart Table',
  culture: 'islander', tier: 'common', type: 'table', job: 'shipwrighting',
  setting: 'both', rooms: ['study', 'hall', 'workshop', 'signals', 'isl_rumah_longhouse', 'isl_chief_hall'],
  anchor: 'floor', clearance: { front: 0.6, back: 0.6, left: 0.45, right: 0.45 },
  materials: ['timber', 'bamboo', 'rope', 'nacre', 'bone', 'reed'],
  w: 1.62, d: 0.96, h: 0.84, variants: 2, variantNames: ['swell-rebbelib', 'star-compass'],
  build: function (F) {
    /* Twin dugout-canoe-rib A-frame trestles lashed with sennit */
    for (const sx of [-0.62, 0.62]) {
      F.box(sx, 0, 0, 0.12, 0.06, 0.82, 0, F.col('timberKoaDark'), 'wood');
      F.tube([[sx, 0.06, -0.34], [sx, 0.42, -0.22], [sx, 0.72, -0.28]], 0.036, F.col('timberKoa'), 'wood', { seg: 8 });
      F.tube([[sx, 0.06, 0.34], [sx, 0.42, 0.22], [sx, 0.72, 0.28]], 0.036, F.col('timberKoa'), 'wood', { seg: 8 });
      F.rod(sx, 0.40, -0.24, sx, 0.40, 0.24, 0.022, F.col('bambooGold'), 'bamboo');
    }
    F.rod(-0.66, 0.38, 0, 0.66, 0.38, 0, 0.026, F.col('bambooGold'), 'bamboo');
    /* Koa chart tabletop + proud stick-chart decal + physical cane swell-ribs & cowrie nodes */
    F.box(0, 0.72, 0, 1.58, 0.055, 0.92, 0, F.col('timberKoaDark'), 'wood');
    F.decal(0, 0.777, 0, 1.38, 0.74, 0, 'isl_stick_chart_v' + F.variant,
      islFurn_paintStickChart(F.css(F.col('timberKoa')), F.css(F.col('pandanusPale')), F.css(F.col('shellWhite')), F.css(F.col('clothSea'))), 'wood');
    /*Note: F.decal faces +Z upright; wait — F.decal is a vertical plane! Remove horizontal decal & build 3D bamboo stick-chart directly on top! */
  }
});
/* Override build of islander_drua_star_chart_table cleanly with 100% 3D bamboo swell-cane & cowrie nodes on tabletop! */
FURN_BY_KEY['islander_drua_star_chart_table'].build = function (F) {
  for (const sx of [-0.62, 0.62]) {
    F.box(sx, 0, 0, 0.12, 0.06, 0.82, 0, F.col('timberKoaDark'), 'wood');
    F.tube([[sx, 0.06, -0.34], [sx, 0.42, -0.22], [sx, 0.72, -0.28]], 0.036, F.col('timberKoa'), 'wood', { seg: 8 });
    F.tube([[sx, 0.06, 0.34], [sx, 0.42, 0.22], [sx, 0.72, 0.28]], 0.036, F.col('timberKoa'), 'wood', { seg: 8 });
    F.rod(sx, 0.40, -0.24, sx, 0.40, 0.24, 0.022, F.col('bambooGold'), 'bamboo');
  }
  F.rod(-0.66, 0.38, 0, 0.66, 0.38, 0, 0.026, F.col('bambooGold'), 'bamboo');
  F.box(0, 0.72, 0, 1.58, 0.055, 0.92, 0, F.col('timberKoaDark'), 'wood');
  F.box(0, 0.775, 0, 1.44, 0.015, 0.78, 0, F.col('timberKoa'), 'wood');
  /* 3D Micronesian / Hikau bamboo stick-chart frame & curved ocean-swell ribs */
  F.rod(-0.58, 0.80, -0.30, 0.58, 0.80, -0.30, 0.010, F.col('bambooGold'), 'bamboo');
  F.rod(-0.58, 0.80, 0.30, 0.58, 0.80, 0.30, 0.010, F.col('bambooGold'), 'bamboo');
  F.rod(-0.58, 0.80, -0.30, -0.58, 0.80, 0.30, 0.010, F.col('bambooGold'), 'bamboo');
  F.rod(0.58, 0.80, -0.30, 0.58, 0.80, 0.30, 0.010, F.col('bambooGold'), 'bamboo');
  F.rod(-0.56, 0.805, -0.28, 0.56, 0.805, 0.28, 0.008, F.col('pandanusPale'), 'reed');
  F.rod(-0.56, 0.805, 0.28, 0.56, 0.805, -0.28, 0.008, F.col('pandanusPale'), 'reed');
  for (const s of [-1, 1]) {
    F.tube([[-0.54, 0.81, s * 0.24], [0, 0.81, s * 0.06], [0.54, 0.81, s * 0.24]], 0.009, F.col('bambooGold'), 'bamboo', { seg: 6 });
  }
  for (const [cx, cz] of [[0, 0], [-0.30, -0.15], [0.32, -0.14], [-0.26, 0.16], [0.28, 0.15]]) {
    F.ell(cx, 0.818, cz, 0.026, 0.014, 0.020, 0.3, F.col('shellPearl'), 'nacre');
  }
};

/* 9. Coconut-Oil Giant Clam-Shell Standing Lamp */
FURN({
  key: 'islander_clam_shell_standing_lamp', name: 'Coconut-Oil Clam-Shell Standing Lamp',
  culture: 'islander', tier: 'common', type: 'lamp', role: 'lamp',
  setting: 'both', rooms: ['hall', 'living', 'shrine', 'cottage', 'bedroom', 'isl_uma_house', 'isl_rumah_longhouse'],
  anchor: 'floor', clearance: { front: 0.35, back: 0.35, left: 0.35, right: 0.35 },
  materials: ['timber', 'bone', 'nacre', 'rope', 'emissive'],
  w: 0.54, d: 0.54, h: 1.48, variants: 2, variantNames: ['tridacna-koa', 'pearl-court'],
  build: function (F) {
    /* Three splayed root feet + fluted carved koa standard */
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3 + 0.5;
      F.tube([[0, 0.16, 0], [Math.cos(a) * 0.16, 0.06, Math.sin(a) * 0.16], [Math.cos(a) * 0.23, 0.02, Math.sin(a) * 0.23]], 0.028, F.col('timberKoaDark'), 'wood', { seg: 7 });
    }
    F.lathe(0, 0, 0, [
      [0.09, 0], [0.075, 0.18], [0.038, 0.52], [0.056, 0.72], [0.034, 1.04], [0.062, 1.24], [0.095, 1.30]
    ], 0, F.col('timberKoa'), 'wood', { nu: 14 });
    /* Fluted Tridacna giant clam-shell oil basin + glowing coconut-oil wick */
    F.lathe(0, 1.30, 0, [[0.05, 0], [0.19, 0.06], [0.23, 0.13], [0.19, 0.13], [0.06, 0.04], [0, 0.03]], 0,
      F.variant === 0 ? F.col('shellWhite') : F.col('shellPearl'), F.variant === 0 ? 'bone' : 'nacre',
      { nu: 20, lobes: { n: 7, amp: 0.10 } });
    F.ball(0, 1.38, 0.04, 0.036, F.col('flame'), 'glow');
    F.lamp(0, 1.45, 0.04, 0.95, 4.2);
  }
});

/* 10. Carved Tapa Barkcloth Beating Anvil-Bench */
FURN({
  key: 'islander_tapa_anvil_bench', name: 'Carved Tapa Beating Anvil-Bench',
  culture: 'islander', tier: 'common', type: 'workstation', role: 'workbench', job: 'weaving',
  setting: 'both', rooms: ['workshop', 'cottage', 'yard', 'isl_weaver_loft', 'isl_uma_house'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.45 },
  materials: ['timber', 'cloth', 'stone'],
  w: 1.72, d: 0.56, h: 0.58, variants: 2, variantNames: ['tutua-koa', 'patterned-tapa'],
  build: function (F) {
    /* Resonant hollowed koa log-anvil (tutua) resting on two notched lava-stone saddles */
    for (const sx of [-0.62, 0.62]) {
      F.frustum(sx, 0, 0, 0.16, 0.13, 0.22, 0, F.col('stoneLava'), 'stone', 4);
    }
    F.box(0, 0.20, 0, 1.62, 0.20, 0.34, 0, F.col('timberKoaDark'), 'wood');
    /* Acoustic resonant groove carved along underside/flanks */
    F.box(0, 0.22, 0, 1.24, 0.06, 0.36, 0, F.col('ironwood'), 'wood');
    /* Draped sheet of damp paper-mulberry tapa barkcloth over anvil & squared ironwood i'e mallet */
    F.box(-0.12, 0.40, 0, 0.68, 0.025, 0.36, 0, F.col('tapaWhite'), 'cloth');
    F.box(-0.12, 0.18, 0.185, 0.66, 0.23, 0.022, 0, F.variant === 0 ? F.col('tapaSand') : F.col('tapaBark'), 'cloth');
    F.box(0.42, 0.41, 0.02, 0.065, 0.065, 0.26, 0.35, F.col('ironwood'), 'wood');
    F.rod(0.42, 0.44, 0.14, 0.50, 0.44, 0.28, 0.018, F.col('timberKoaLight'), 'wood');
  }
});

/* 11. Valapo Twin-Bamboo Charcoal-Bellows & Smith Tool Rack */
FURN({
  key: 'islander_valapo_bellows_tool_rack', name: 'Valapo Charcoal-Bellows and Smith Tool Rack',
  culture: 'islander', tier: 'common', type: 'workstation', role: 'forge', job: 'smithing',
  setting: 'both', rooms: ['smithy', 'workshop', 'isl_valapo_smithy'],
  anchor: 'wall', clearance: { front: 0.65 },
  materials: ['bamboo', 'timber', 'stone', 'metal', 'rope', 'terracotta'],
  w: 1.26, d: 0.68, h: 1.46, variants: 1,
  build: function (F) {
    /* Basalt hearth-back tuyere block & timber rack frame */
    F.box(0, 0, -0.10, 1.18, 0.24, 0.44, 0, F.col('stoneLava'), 'stone');
    /* Wall-side koa back frame flush to z = -d/2: two stiles and two rails behind the bellows */
    for (const sx of [-0.56, 0.56]) F.box(sx, 0.24, -0.315, 0.06, 0.92, 0.05, 0, F.col('timberKoaDark'), 'wood');
    for (const ry of [0.62, 1.10]) F.box(0, ry, -0.315, 1.06, 0.06, 0.05, 0, F.col('timberKoa'), 'wood');
    /* Twin vertical Austronesian giant-bamboo piston cylinders + feather-ringed plungers */
    for (const sx of [-0.22, 0.22]) {
      F.lathe(sx, 0.24, -0.12, [[0.105, 0], [0.102, 0.86], [0.112, 0.90]], 0, F.col('bambooGold'), 'bamboo', { nu: 14 });
      const lift = sx < 0 ? 0.28 : 0.10;
      F.rod(sx, 0.95, -0.12, sx, 1.18 + lift, -0.12, 0.018, F.col('timberKoaLight'), 'wood');
      F.box(sx, 1.18 + lift, -0.12, 0.24, 0.035, 0.04, 0, F.col('timberKoaDark'), 'wood');
      /* Converging bamboo blast-pipes feeding clay tuyere nozzle at +Z */
      F.rod(sx, 0.30, -0.02, 0, 0.22, 0.26, 0.026, F.col('bambooGreen'), 'bamboo');
    }
    F.frustum(0, 0.16, 0.26, 0.08, 0.055, 0.12, 0, F.col('clayBrown'), 'terracotta', 8);
    /* Side tool-rack holding Valapo forged bush-parang & iron tongs */
    F.box(0.50, 0.24, -0.12, 0.08, 0.92, 0.08, 0, F.col('timberKoaDark'), 'wood');
    F.box(0.42, 0.96, -0.12, 0.26, 0.06, 0.10, 0, F.col('timberKoa'), 'wood');
    F.rod(0.40, 0.38, -0.08, 0.40, 0.94, -0.08, 0.014, F.col('iron'), 'metal');
    F.box(0.48, 0.56, -0.06, 0.04, 0.38, 0.016, 0, F.col('iron'), 'metal');
  }
});

/* 12. Bamboo Kava Strainer- & Gourd-Stand */
FURN({
  key: 'islander_bamboo_kava_strainer_stand', name: 'Bamboo Kava Strainer and Gourd Stand',
  culture: 'islander', tier: 'common', type: 'vessel', role: 'store', job: 'brewing',
  setting: 'indoor', rooms: ['tavern', 'kitchen', 'hall', 'living', 'store', 'isl_kava_hall', 'isl_uma_house'],
  anchor: 'wall', clearance: { front: 0.45 },
  materials: ['bamboo', 'timber', 'reed', 'rope'],
  w: 0.96, d: 0.48, h: 1.38, variants: 2, variantNames: ['hibiscus-strainer', 'coconut-cup-rack'],
  build: function (F) {
    for (const sx of [-0.42, 0.42]) {
      for (const sz of [-0.18, 0.18]) {
        F.rod(sx, 0, sz, sx, 1.32, sz, 0.028, F.col('bambooGold'), 'bamboo');
      }
      F.rod(sx, 0.34, -0.18, sx, 0.34, 0.18, 0.020, F.col('bambooGreen'), 'bamboo');
      F.rod(sx, 0.88, -0.18, sx, 0.88, 0.18, 0.020, F.col('bambooGreen'), 'bamboo');
    }
    F.rod(-0.44, 0.34, -0.18, 0.44, 0.34, -0.18, 0.022, F.col('bambooGold'), 'bamboo');
    F.rod(-0.44, 0.34, 0.18, 0.44, 0.34, 0.18, 0.022, F.col('bambooGold'), 'bamboo');
    F.rod(-0.44, 1.26, 0, 0.44, 1.26, 0, 0.024, F.col('bambooGold'), 'bamboo');
    /* Three stoppered water/kava gourds on lower cradle */
    for (const gx of [-0.26, 0, 0.26]) {
      F.lathe(gx, 0.36, 0, [[0.06, 0], [0.11, 0.09], [0.055, 0.20], [0.08, 0.27], [0.03, 0.35]], 0, F.col('gourdGreen'), 'wood', { nu: 12 });
    }
    /* Hibiscus-bast (fau) strainer skeins & half-coconut bila cups hung from top rail */
    for (const hx of [-0.24, 0.02, 0.26]) {
      F.tube([[hx, 1.25, 0], [hx + 0.02, 1.06, 0.02], [hx - 0.01, 0.92, 0]], (t) => 0.026 * (1 - 0.35 * t), F.col('pandanusPale'), 'reed', { seg: 6 });
    }
    F.dome(-0.34, 0.90, 0, 0.065, 0.05, 0, F.col('ironwood'), 'wood');
    F.dome(0.34, 0.90, 0, 0.065, 0.05, 0, F.col('ironwood'), 'wood');
  }
});

/* 13. Sennit-Lashed War-Club, Spear & Steering-Paddle Rack */
FURN({
  key: 'islander_sennit_weapon_paddle_rack', name: 'Sennit Weapon and Steering-Paddle Rack',
  culture: 'islander', tier: 'common', type: 'weapon', role: 'weapon_rack',
  setting: 'indoor', rooms: ['barracks', 'guard', 'armoury', 'hall', 'isl_rumah_longhouse', 'isl_chief_hall'],
  anchor: 'wall', clearance: { front: 0.5 },
  materials: ['timber', 'bamboo', 'rope', 'bone', 'metal'],
  w: 1.34, d: 0.44, h: 1.88, variants: 2, variantNames: ['paddle-and-spears', 'sumba-parang-clubs'],
  build: function (F) {
    F.box(0, 0, -0.02, 1.28, 0.08, 0.38, 0, F.col('timberKoaDark'), 'wood');
    for (const sx of [-0.56, 0.56]) {
      F.beam(sx, 0.08, -0.14, sx, 1.62, -0.16, 0.07, 0.07, F.col('timberKoaDark'), 'wood');
      F.cyl(sx, 1.18, -0.15, 0.048, 0.04, 0, F.col('ropeCoir'), 'rope');
    }
    F.box(0, 1.18, -0.12, 1.24, 0.06, 0.12, 0, F.col('timberKoa'), 'wood');
    F.box(0, 0.52, -0.10, 1.24, 0.05, 0.14, 0, F.col('timberKoa'), 'wood');
    /* Two broad-bladed ocean steering paddles + two barbed reef-spears + notched ironwood war-club */
    for (const px of [-0.38, 0.38]) {
      F.rod(px, 0.08, -0.04, px, 1.78, -0.10, 0.018, F.col('timberKoaLight'), 'wood');
      F.box(px, 1.30, -0.09, 0.15, 0.46, 0.024, 0, F.col('ironwood'), 'wood');
    }
    for (const sx of [-0.14, 0.14]) {
      F.rod(sx, 0.08, -0.02, sx, 1.82, -0.08, 0.014, F.col('bambooGold'), 'bamboo');
      F.cone(sx, 1.80, -0.08, 0.024, 0.08, 0, F.variant === 0 ? F.col('shellWhite') : F.col('iron'), F.variant === 0 ? 'bone' : 'metal');
    }
    F.lathe(0, 0.08, 0.02, [[0.020, 0], [0.022, 0.72], [0.068, 0.96], [0.024, 1.12]], 0, F.col('ironwood'), 'wood', { nu: 8 });
  }
});

/* 14. Woven Pandan Diamond-Chevron Partition Screen */
FURN({
  key: 'islander_pandan_partition_screen', name: 'Woven Pandan Partition Screen',
  culture: 'islander', tier: 'common', type: 'screen',
  setting: 'indoor', rooms: ['bedroom', 'living', 'hall', 'study', 'isl_uma_house', 'isl_rumah_longhouse'],
  anchor: 'floor', clearance: { front: 0.3, back: 0.3 },
  materials: ['timber', 'bamboo', 'reed', 'rope'],
  w: 1.56, d: 0.34, h: 1.74, variants: 2, variantNames: ['natural-pandan', 'dyed-chevron'],
  build: function (F) {
    /* Three hinged bamboo-and-koa leaves angled subtly in a self-standing zig-zag */
    const panels = [[-0.50, 0, 0.16], [0, 0, -0.16], [0.50, 0, 0.16]];
    for (let i = 0; i < 3; i++) {
      const [cx, cz, ry] = panels[i];
      F.box(cx, 0.08, cz, 0.50, 1.56, 0.04, ry, F.col('timberKoaDark'), 'wood');
      F.box(cx, 0, cz, 0.10, 0.08, 0.26, ry, F.col('timberKoaDark'), 'wood');
      F.decal(cx, 0.12, cz + Math.cos(ry) * 0.022, 0.42, 1.46, ry, 'isl_pandan_scr_v' + F.variant,
        islFurn_paintPandanWeave(
          F.css(F.col('pandanus')),
          F.css(F.variant === 0 ? F.col('pandanusPale') : F.col('clothSea')),
          F.css(F.col('tapaBark'))
        ), 'reed');
      F.rod(cx - Math.cos(ry) * 0.24, 1.66, cz + Math.sin(ry) * 0.24, cx + Math.cos(ry) * 0.24, 1.66, cz - Math.sin(ry) * 0.24, 0.020, F.col('bambooGold'), 'bamboo');
    }
  }
});

/* 15. Carved Water-Buffalo-Horn & Nacre Chief's Stool / Throne */
FURN({
  key: 'islander_buffalo_horn_chief_stool', name: 'Carved Buffalo-Horn Chief\'s Stool',
  culture: 'islander', tier: 'court', type: 'chair', role: 'throne',
  setting: 'indoor', rooms: ['hall', 'audience', 'living', 'isl_chief_hall', 'isl_rumah_longhouse', 'isl_uma_house'],
  anchor: 'floor', clearance: { front: 0.55, back: 0.25, left: 0.25, right: 0.25 },
  materials: ['timber', 'bone', 'nacre', 'bronze', 'cloth'],
  w: 0.78, d: 0.66, h: 1.08, variants: 2, variantNames: ['sikau-raja', 'hikau-datu'],
  build: function (F) {
    /* Hourglass-carved monolithic ironwood drum base w/ nacre band */
    F.lathe(0, 0, 0, [
      [0.28, 0], [0.26, 0.06], [0.16, 0.22], [0.29, 0.42], [0.31, 0.46]
    ], 0, F.col('ironwood'), 'wood', { nu: 16 });
    F.pillow(0, 0.48, 0.02, 0.56, 0.06, 0.48, 0, F.variant === 0 ? F.col('clothRedEarth') : F.col('indigoIkat'), 'cloth', { side: 0.5, puff: 0.3 });
    /* Sweeping water-buffalo horn armrests & tall carved ancestor crest back */
    for (const sx of [-1, 1]) {
      F.tube([
        [sx * 0.24, 0.46, -0.14], [sx * 0.34, 0.60, 0.04], [sx * 0.36, 0.72, 0.20]
      ], (t) => 0.034 * (1 - 0.55 * t), F.col('buffaloHorn'), 'bone', { seg: 8 });
    }
    F.box(0, 0.46, -0.24, 0.48, 0.56, 0.06, 0, F.col('timberKoaDark'), 'wood');
    F.tube([[-0.32, 1.06, -0.24], [0, 0.98, -0.24], [0.32, 1.06, -0.24]], 0.028, F.col('brassMamuli'), 'bronze', { seg: 8 });
    F.box(0, 0.78, -0.205, 0.14, 0.14, 0.02, Math.PI / 4, F.col('shellPearl'), 'nacre');
  }
});

/* 16. Lagoon Pearl-Sorter Tray Table */
FURN({
  key: 'islander_pearl_sorter_tray_table', name: 'Pearl-Sorter Tray Table',
  culture: 'islander', tier: 'common', type: 'workstation', job: 'trading',
  setting: 'both', rooms: ['shop', 'workshop', 'study', 'isl_chief_hall', 'isl_uma_house'],
  anchor: 'floor', clearance: { front: 0.6, back: 0.35 },
  materials: ['timber', 'nacre', 'bronze', 'cloth'],
  w: 1.24, d: 0.68, h: 0.80, variants: 2, variantNames: ['five-sieve-koa', 'indigo-velvet-grading'],
  build: function (F) {
    for (const sx of [-0.52, 0.52]) {
      for (const sz of [-0.26, 0.26]) {
        F.lathe(sx, 0, sz, [[0.040, 0], [0.034, 0.34], [0.042, 0.70]], 0, F.col('timberKoaDark'), 'wood', { nu: 10 });
      }
      F.box(sx, 0.22, 0, 0.045, 0.045, 0.50, 0, F.col('timberKoa'), 'wood');
    }
    F.box(0, 0.70, 0, 1.20, 0.05, 0.64, 0, F.col('timberKoa'), 'wood');
    /* Dark indigo cloth grading mat + 3 perforated brass pearl-sizing sieves + pearl clusters */
    F.box(-0.20, 0.75, 0, 0.64, 0.02, 0.46, 0, F.col('indigoIkat'), 'cloth');
    for (const [bx, bz, r] of [[-0.36, 0.04, 0.018], [-0.18, -0.06, 0.024], [-0.04, 0.05, 0.030]]) {
      F.ball(bx, 0.77 + r * 0.6, bz, r, F.col('shellPearl'), 'nacre');
    }
    for (let s = 0; s < 3; s++) {
      F.lathe(0.32, 0.75 + s * 0.032, -0.06 + s * 0.05, [[0.09, 0], [0.095, 0.028], [0.075, 0.028]], 0, F.col('brassMamuli'), 'bronze', { nu: 14 });
    }
  }
});

/* 17. Salted-Reef Fish & Octopus Bamboo Drying Rack */
FURN({
  key: 'islander_salted_reef_drying_rack', name: 'Salted-Reef Drying Rack',
  culture: 'islander', tier: 'common', type: 'rack', role: 'larder', job: 'fishing',
  setting: 'both', rooms: ['kitchen', 'store', 'yard', 'isl_uma_house', 'isl_rumah_longhouse'],
  anchor: 'floor', clearance: { front: 0.45 },
  materials: ['bamboo', 'rope', 'food', 'stone', 'timber'],
  w: 1.42, d: 0.58, h: 1.68, variants: 2, variantNames: ['reef-fish', 'octopus-and-salt'],
  build: function (F) {
    /* A-frame lashed golden bamboo drying stand + salt-pan trough underneath */
    for (const sx of [-0.62, 0.62]) {
      F.rod(sx, 0, -0.24, sx, 1.62, -0.02, 0.030, F.col('bambooGold'), 'bamboo');
      F.rod(sx, 0, 0.24, sx, 1.62, -0.02, 0.030, F.col('bambooGold'), 'bamboo');
      F.rod(sx, 0.52, -0.18, sx, 0.52, 0.18, 0.020, F.col('bambooGreen'), 'bamboo');
    }
    F.box(0, 0.04, 0, 1.08, 0.08, 0.36, 0, F.col('timberKoaDark'), 'wood');
    F.box(0, 0.12, 0, 0.98, 0.025, 0.28, 0, F.col('saltWhite'), 'stone');
    for (const ryY of [1.06, 1.54]) {
      F.rod(-0.68, ryY, -0.02, 0.68, ryY, -0.02, 0.024, F.col('bambooGold'), 'bamboo');
      for (let k = -2; k <= 2; k++) {
        const fx = k * 0.24;
        F.rod(fx, ryY - 0.08, -0.02, fx, ryY, -0.02, 0.008, F.col('ropeCoir'), 'rope');
        F.ell(fx, ryY - 0.22, -0.02, 0.055, 0.14, 0.022, 0.15 * k, F.col('reefFish'), 'food');
      }
    }
  }
});

/* training furniture (FK.ROLES.training, 2026-10): a melee and a ranged practice piece in this culture's style sheet, keyed islander_training_<role> */
FK.set({ culture: 'islander', tier: 'common', roles: 'training', prefix: 'islander_training_', S: ISL_COMMON, names: {
  training_dummy: 'Koa practice post', archery_butt: 'Woven-mat target' } });

/* trades and households (FK.ROLES.trade, the 2026-10-19 trades audit) in this culture's style sheet, keyed islander_trade_<role> */
FK.set({ culture: 'islander', tier: 'common', roles: 'trade', prefix: 'islander_trade_', S: ISL_COMMON, names: {
  forge: 'Lava-stone forge', anvil: 'Basalt anvil on a stump', trough: 'Dugout trough', stall: 'Beast stall of lashed posts', hayrack: 'Fodder rack', display: 'Lashed display steps', armour_stand: 'Shell-and-wicker armour post', weapon_rack: 'Spear and club rack', vat: 'Dye vat', still: 'Coconut-toddy still', bin: 'Woven grain bins', larder: 'Hanging larder', bunk: 'Lashed bunk', locker: 'Woven locker', lathe: 'Pump-drill lathe', press: 'Coconut-oil press', kiln: 'Earth-oven kiln', grindstone: 'Coral grindstone', altar: 'Tiki shrine altar', barrel: 'Gourd and cask cradle' } });
/* the works (FK.ROLES.works): baking, butchery, healing, scribing, shipwrighting, quarrying, customs and dairy pieces, keyed islander_works_<role> */
FK.set({ culture: 'islander', tier: 'common', roles: 'works', prefix: 'islander_works_', S: ISL_COMMON, names: {
  bread_oven: 'Earth oven (umu)', butcher_block: 'Butcher\'s block', meat_rack: 'Smoking rack', herb_bench: 'Healer\'s herb bench', sickbed: 'Healer\'s sleeping-mat frame', scribe_desk: 'Tally-stick desk', hull_stocks: 'Canoe hull on its stocks', quarry_block: 'Coral-cutter\'s bench', weigh_scale: 'Harbour weigh-beam', tally_board: 'Bark tally board', churn: 'Coconut-cream churn', cheese_press: 'Cheese press' } });

/* ======================================================================
   Ring Sea Islanders Native Bath Suite (Wave C: bathtub, toilet, washbasin, bench)
   ====================================================================== */
FURN({
  key: 'islander_bath_clam_tub', name: 'Giant fluted clam-shell soaking basin on lashed ironwood cradle',
  culture: 'islander', tier: 'common', type: 'vessel', role: 'bathtub', setting: 'indoor',
  rooms: ['bath'], anchor: 'floor', clearance: { front: 0.8, left: 0.4, right: 0.4 },
  materials: ['timber', 'nacre', 'rope', 'bamboo', 'cloth'], w: 1.64, d: 0.94, h: 0.78, variants: 2,
  build: function (F) {
    const iw = F.col('ironwood'), sh = F.col('shellWhite'), pr = F.col('shellPearl'), rp = F.col('ropeCoir'), bm = F.col('bambooGold');
    for (const sx of [-0.56, 0.56]) {
      F.beam(sx, 0, -0.36, sx, 0.34, 0.36, 0.07, 0.07, iw, 'wood');
      F.beam(sx, 0, 0.36, sx, 0.34, -0.36, 0.07, 0.07, iw, 'wood');
      F.cyl(sx, 0.16, 0, 0.06, 0.05, 0, rp, 'rope');
    }
    F.rod(-0.62, 0.24, 0, 0.62, 0.24, 0, 0.035, iw, 'wood');
    F.lathe(0, 0.24, 0, [[0, 0], [0.34, 0], [0.58, 0.18], [0.68, 0.42], [0.62, 0.44], [0.52, 0.22], [0.28, 0.05], [0, 0.05]], 0, sh, 'stone', { nu: 20, lobes: { n: 9, amp: 0.05 } });
    F.cyl(0, 0.50, 0, 0.48, 0.025, 0, pr, 'stone');
    F.rod(0, 0.0, -0.40, 0, 0.74, -0.40, 0.032, bm, 'wood');
    F.rod(0, 0.72, -0.40, 0, 0.66, -0.18, 0.024, bm, 'wood');
    F.pillow(0.56, 0.68, 0.18, 0.22, 0.05, 0.30, 0.2, F.col(F.variant ? 'clothSea' : 'indigoIkat'), 'cloth', { side: 0.4 });
  }
});
FURN({
  key: 'islander_bath_bamboo_privy', name: 'Lashed ironwood and woven pandanus privy seat with tapa screen',
  culture: 'islander', tier: 'common', type: 'vessel', role: 'toilet', setting: 'indoor',
  rooms: ['bath'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'bamboo', 'reed', 'rope'], w: 0.66, d: 0.64, h: 1.08, variants: 1,
  build: function (F) {
    const iw = F.col('ironwood'), bm = F.col('bambooGold'), pd = F.col('pandanus'), rp = F.col('ropeCoir');
    F.box(0, 0, -0.28, 0.64, 1.06, 0.06, 0, pd, 'reed');
    for (const sx of [-0.28, 0.28]) F.rod(sx, 0, -0.28, sx, 1.08, -0.28, 0.028, bm, 'wood');
    F.box(0, 0, 0.02, 0.58, 0.40, 0.52, 0, pd, 'reed');
    F.box(0, 0.40, 0.02, 0.62, 0.045, 0.56, 0, iw, 'wood');
    F.lathe(0, 0.445, 0.03, [[0, 0], [0.17, 0], [0.18, 0.025], [0.13, 0.025], [0.12, 0.006], [0, 0.006]], 0, iw, 'wood', { nu: 14 });
    for (const sx of [-0.28, 0.28]) F.cyl(sx, 0.38, 0.26, 0.038, 0.04, 0, rp, 'rope');
  }
});
FURN({
  key: 'islander_bath_tanoa_basin', name: 'Four-legged carved koa tanoa washbasin and bamboo dipper',
  culture: 'islander', tier: 'common', type: 'vessel', role: 'washbasin', setting: 'indoor',
  rooms: ['bath', 'bedroom'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'bamboo', 'rope', 'cloth', 'bronze'], w: 0.78, d: 0.58, h: 1.38, variants: 2,
  build: function (F) {
    const koa = F.col('timberKoa'), dk = F.col('timberKoaDark'), bm = F.col('bambooGold'), br = F.col('brassMamuli');
    F.box(0, 0, -0.25, 0.74, 1.32, 0.06, 0, F.col('pandanusPale'), 'reed');
    for (const sx of [-0.28, 0.28]) for (const sz of [-0.16, 0.20]) F.rod(sx, 0, sz, sx * 0.88, 0.74, sz * 0.9, 0.028, dk, 'wood');
    F.box(0, 0.72, 0.02, 0.72, 0.04, 0.46, 0, dk, 'wood');
    F.lathe(-0.06, 0.76, 0.03, [[0, 0], [0.11, 0], [0.22, 0.08], [0.24, 0.13], [0.21, 0.13], [0.18, 0.07], [0.09, 0.015], [0, 0.015]], 0, koa, 'wood', { nu: 18 });
    F.rod(0.14, 0.88, 0.06, 0.30, 0.94, 0.14, 0.014, bm, 'wood');
    F.lathe(0, 1.12, -0.21, [[0, 0], [0.11, 0], [0.12, 0.02], [0, 0.025]], Math.PI * 0.5, br, 'bronze', { nu: 12 });
    F.box(0.32, 0.50, 0.04, 0.04, 0.22, 0.22, 0, F.col(F.variant ? 'tapaWhite' : 'indigoIkat'), 'cloth');
  }
});
FURN({
  key: 'islander_bath_ironwood_bench', name: 'Carved koa and woven pandanus bath bench',
  culture: 'islander', tier: 'common', type: 'bench', setting: 'indoor',
  rooms: ['bath', 'antechamber'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'reed', 'rope'], w: 1.32, d: 0.44, h: 0.46, variants: 1,
  build: function (F) {
    const dk = F.col('timberKoaDark'), pd = F.col('pandanus'), rp = F.col('ropeCoir');
    for (const sx of [-0.52, 0.52]) for (const sz of [-0.16, 0.16]) F.rod(sx, 0, sz, sx, 0.40, sz, 0.032, dk, 'wood');
    F.box(0, 0.38, 0, 1.32, 0.045, 0.44, 0, dk, 'wood');
    F.box(0, 0.425, 0, 1.22, 0.025, 0.38, 0, pd, 'reed');
    for (const sx of [-0.52, 0.52]) F.cyl(sx, 0.35, 0, 0.045, 0.03, 0, rp, 'rope');
  }
});
