/* ======================================================================
   Dasri furniture: the Yemeni-inspired salt-caravan sheikhdom of Jabal,
   Arfwai and the Catch/Bowl oases (kits/dasri; LORE.md 6.8, 3.1).
   Materials: dark basalt and buff sandstone plinths, warm fired red brick,
   crisp white qadad/juss lime-gypsum chevron and horned shurfat ornament,
   carved cedar, hammered brass/copper, woven sadu rugs, corded Solta
   pink-white halite slabs, and crimson mantis / dragon's-blood resin tears.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('dasri', { name: 'Dasri', pack: 'iziz', influences: "Yemeni Sana'a and Shibam Hadramawt; Socotra; salt-caravan oases",
  materials: 'fired brick, mudbrick, white qadad/juss gypsum, basalt, cedar, brass, copper, woven wool, halite, resin',
  palette: {
    brickRed: 0xa86044, brickDeep: 0x864832, bancoMud: 0xc69a6b, qadadWhite: 0xf8f5ee, jussWarm: 0xefe7d8,
    basaltDark: 0x4c4642, ashlarBuff: 0xd4bc96, cedarDark: 0x563824, cedarLight: 0x825a3c, timberPalm: 0x9c866a,
    brassHammered: 0xb88c46, copperEwer: 0xc26c38, ironDark: 0x383432, ropeCord: 0xb89c6c,
    rugCrimson: 0xa6382c, rugTeal: 0x285868, rugOchre: 0xb87c28, cushionIndigo: 0x24487a, linenCream: 0xf2ece0,
    halitePink: 0xf4e8e2, haliteWhite: 0xf6f3ec, resinCrimson: 0xb22824, resinAmber: 0xd48826,
    glassAmber: 0xd88c24, glassTeal: 0x249490, glassCobalt: 0x3268bc, ember: 0xd96824, flame: 0xffad42
  } });
/* END PALETTE */

function dasriChevronBand(g, W, H, y0, bh, colA, colB) {
  g.fillStyle = colA;
  g.fillRect(0, y0, W, bh);
  g.strokeStyle = colB;
  g.lineWidth = Math.max(1.5, bh * 0.14);
  const step = Math.max(12, bh * 0.9);
  g.beginPath();
  for (let x = -step; x <= W + step; x += step) {
    g.moveTo(x, y0 + bh * 0.82);
    g.lineTo(x + step * 0.5, y0 + bh * 0.18);
    g.lineTo(x + step, y0 + bh * 0.82);
  }
  g.stroke();
}

FURN({
  key: 'dasri_mafraj_diwan', name: 'Mafraj belvedere diwan and qamariya panel', culture: 'dasri', tier: 'court', type: 'seating', role: 'divan', setting: 'indoor',
  rooms: ['living', 'hall', 'study', 'antechamber', 'court'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['stone', 'plaster', 'timber', 'cloth', 'bronze', 'glass', 'ceramic'], w: 2.35, d: 1.08, h: 1.86, variants: 1,
  build: function (F) {
    /* carved cedar diwan bench with turned corner feet and recessed mashrabiya apron */
    for (const sx of [-1.08, -0.36, 0.36, 1.08]) for (const sz of [-0.42, 0.42]) {
      F.lathe(sx, 0, sz, [[0.048, 0], [0.036, 0.05], [0.052, 0.10], [0.044, 0.14]], 0, F.col('cedarDark'), 'wood', { nu: 10 });
    }
    F.box(0, 0.12, -0.01, 2.30, 0.12, 0.98, 0, F.col('cedarDark'), 'wood');
    for (let i = 0; i < 5; i++) F.box(-0.88 + i * 0.44, 0.14, 0.485, 0.32, 0.08, 0.015, 0, F.col('cedarLight'), 'wood');
    /* sadu carpet under-cloth and stuffed mattress */
    F.box(0, 0.24, 0.01, 2.32, 0.03, 1.00, 0, F.col('rugOchre'), 'cloth');
    F.pillow(0, 0.32, 0.02, 2.24, 0.13, 0.92, 0, F.col('rugCrimson'), 'cloth', { side: 0.55, puff: 0.35 });
    /* white qadad wall panel with horned shurfat crest and pierced qamariya stained-glass fanlight */
    F.box(0, 0, -0.49, 2.35, 1.76, 0.09, 0, F.col('qadadWhite'), 'plaster');
    F.box(0, 1.68, -0.45, 2.35, 0.08, 0.15, 0, F.col('jussWarm'), 'plaster');
    for (let m = 0; m < 7; m++) F.cone(-1.02 + m * 0.34, 1.76, -0.45, 0.055, 0.10, 0, F.col('qadadWhite'), 'plaster');
    const qW = F.css(F.col('qadadWhite')), brick = F.css(F.col('brickRed')), amb = F.css(F.col('glassAmber')),
      teal = F.css(F.col('glassTeal')), cob = F.css(F.col('glassCobalt')), juss = F.css(F.col('jussWarm'));
    F.decal(0, 0.86, -0.44, 2.18, 0.80, 0, 'dasri-qamariya-frieze', function (g, W, H) {
      g.fillStyle = qW; g.fillRect(0, 0, W, H);
      dasriChevronBand(g, W, H, H * 0.04, H * 0.14, juss, brick);
      dasriChevronBand(g, W, H, H * 0.82, H * 0.12, juss, brick);
      const cx = W * 0.5, cy = H * 0.62, R = H * 0.44;
      g.fillStyle = cob; g.beginPath(); g.arc(cx, cy, R, Math.PI, 0); g.closePath(); g.fill();
      g.fillStyle = amb; g.beginPath(); g.arc(cx, cy, R * 0.68, Math.PI, 0); g.closePath(); g.fill();
      g.fillStyle = teal; g.beginPath(); g.arc(cx, cy, R * 0.36, Math.PI, 0); g.closePath(); g.fill();
      g.strokeStyle = qW; g.lineWidth = Math.max(2, W * 0.012);
      for (let k = 0; k <= 6; k++) {
        const a = Math.PI + k * Math.PI / 6;
        g.beginPath(); g.moveTo(cx, cy); g.lineTo(cx + Math.cos(a) * R, cy + Math.sin(a) * R); g.stroke();
      }
      g.beginPath(); g.arc(cx, cy, R, Math.PI, 0); g.stroke();
      g.beginPath(); g.arc(cx, cy, R * 0.68, Math.PI, 0); g.stroke();
    }, 'plaster');
    F.ell(0, 1.24, -0.432, 0.40, 0.30, 0.015, 0, F.col('glassAmber'), 'glass');
    for (const sx of [-0.18, 0.18]) F.ell(sx, 1.22, -0.422, 0.12, 0.12, 0.015, 0, F.col(sx < 0 ? 'glassTeal' : 'glassCobalt'), 'glass');
    /* upright sadu back cushions and gathered bolsters */
    for (let i = 0; i < 4; i++) {
      const x = -0.78 + i * 0.52;
      F.pillow(x, 0.62, -0.31, 0.46, 0.44, 0.18, 0, F.col(i % 2 ? 'cushionIndigo' : 'rugCrimson'), 'cloth', { rx: -1.35, side: 0.35 });
    }
    for (const sx of [-0.96, 0.96]) {
      F.bolster(sx, 0.46, 0.05, 0.74, 0.105, F.TAU / 4, F.col('rugTeal'), 'cloth');
      F.bolster(sx, 0.46, 0.05, 0.74, 0.107, F.TAU / 4, F.col('rugOchre'), 'cloth', { from: 0.42, to: 0.58, grow: 1.02 });
    }
    /* hammered brass tray, copper qishr pot and porcelain finjan cups */
    F.lathe(0.08, 0.385, 0.16, [[0.19, 0], [0.22, 0.018], [0.20, 0.03]], 0, F.col('brassHammered'), 'bronze', { nu: 16, lobes: { n: 12, amp: 0.03 } });
    F.lathe(0.02, 0.405, 0.14, [[0.038, 0], [0.068, 0.055], [0.032, 0.13], [0.026, 0.18]], 0, F.col('copperEwer'), 'bronze', { nu: 12 });
    for (let c = 0; c < 3; c++) {
      const a = -0.5 + c * 0.95;
      F.frustum(0.08 + Math.cos(a) * 0.12, 0.405, 0.16 + Math.sin(a) * 0.11, 0.022, 0.03, 0.04, 0, F.col('linenCream'), 'ceramic', 10);
    }
  }
});

FURN({
  key: 'dasri_tannur_double_oven', name: 'Whitewashed qadad double tannur bread oven', culture: 'dasri', tier: 'common', type: 'stove', role: 'oven', setting: 'both', job: 'baking',
  rooms: ['kitchen', 'bakery', 'yard', 'cottage'], anchor: 'wall', clearance: { front: 1.1 },
  materials: ['stone', 'plaster', 'terracotta', 'emissive', 'timber', 'cloth', 'food', 'metal'], w: 1.92, d: 1.04, h: 1.24, variants: 1,
  build: function (F) {
    /* dark basalt plinth and lime-gypsum qadad oven bench */
    F.box(0, 0, -0.01, 1.90, 0.18, 1.00, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.18, -0.01, 1.92, 0.62, 1.00, 0, F.col('qadadWhite'), 'plaster');
    F.box(0, 0.80, -0.44, 1.92, 0.34, 0.14, 0, F.col('qadadWhite'), 'plaster');
    for (let m = 0; m < 6; m++) F.cone(-0.80 + m * 0.32, 1.14, -0.44, 0.055, 0.10, 0, F.col('qadadWhite'), 'plaster');
    const qW = F.css(F.col('qadadWhite')), brick = F.css(F.col('brickRed')), juss = F.css(F.col('jussWarm'));
    F.decal(0, 0.56, 0.495, 1.84, 0.20, 0, 'dasri-tannur-chevron', function (g, W, H) {
      g.fillStyle = qW; g.fillRect(0, 0, W, H);
      dasriChevronBand(g, W, H, H * 0.15, H * 0.70, juss, brick);
    }, 'plaster');
    /* twin beehive terracotta tannur mouths, glowing embers and arched draft ash-doors */
    for (const sx of [-0.48, 0.48]) {
      F.lathe(sx, 0.80, 0.04, [[0.37, 0], [0.34, 0.12], [0.27, 0.24], [0.29, 0.28]], 0, F.col('brickRed'), 'terracotta', { nu: 16, lobes: { n: 8, amp: 0.02 } });
      F.cyl(sx, 1.03, 0.04, 0.21, 0.04, 0, F.col('ember'), 'glow');
      F.cone(sx, 1.06, 0.04, 0.09, 0.14, 0, F.col('flame'), 'glow');
      F.box(sx, 0.20, 0.48, 0.28, 0.26, 0.04, 0, F.col('ironDark'), 'metal');
      F.box(sx, 0.22, 0.495, 0.20, 0.18, 0.02, 0, F.col('ember'), 'glow');
    }
    /* baker's makbaza bread-slapping cushion, stacked rashush flatbreads and cedar peel */
    F.pillow(0, 0.85, 0.24, 0.28, 0.08, 0.28, 0.2, F.col('rugCrimson'), 'cloth', { round: 2.2, puff: 0.65 });
    for (let b = 0; b < 3; b++) F.cyl(-0.04, 0.80 + b * 0.018, -0.18, 0.13, 0.015, 0, F.col('ashlarBuff'), 'food');
    F.beam(0.84, 0.82, 0.38, 0.84, 1.18, -0.32, 0.18, 0.026, F.col('cedarLight'), 'wood');
    F.lamp(0, 1.10, 0.16, 0.6, 5);
  }
});

FURN({
  key: 'dasri_qishr_brazier_hearth', name: 'Hammered copper qishr coffee brazier and jebena', culture: 'dasri', tier: 'common', type: 'brazier', setting: 'both',
  rooms: ['living', 'hall', 'tavern', 'yard', 'court'], anchor: 'floor', clearance: { front: 0.7, back: 0.7, left: 0.7, right: 0.7 },
  materials: ['bronze', 'stone', 'emissive', 'ceramic', 'timber'], w: 0.88, d: 0.88, h: 0.78, variants: 1,
  build: function (F) {
    /* octagonal sandstone hearth pad and scalloped brass under-tray */
    F.frustum(0, 0, 0, 0.39, 0.42, 0.09, 0, F.col('ashlarBuff'), 'stone', 8);
    F.lathe(0, 0.09, 0, [[0.38, 0], [0.42, 0.025], [0.40, 0.045]], 0, F.col('brassHammered'), 'bronze', { nu: 18, lobes: { n: 12, amp: 0.03 } });
    /* fluted copper manqal fire-bowl with ring handles */
    F.lathe(0, 0.13, 0, [[0.18, 0], [0.14, 0.06], [0.27, 0.16], [0.29, 0.28], [0.25, 0.33]], 0, F.col('brassHammered'), 'bronze', { nu: 18, flute: { n: 12, amp: 0.04 } });
    for (const sx of [-1, 1]) {
      const ring = [];
      for (let i = 0; i <= 12; i++) { const a = i * F.TAU / 12; ring.push([sx * 0.30, 0.34 + Math.sin(a) * 0.045, Math.cos(a) * 0.045]); }
      F.tube(ring, 0.010, F.col('copperEwer'), 'bronze', { seg: 6 });
    }
    F.cyl(0, 0.44, 0, 0.22, 0.03, 0, F.col('ember'), 'glow');
    F.cone(0.03, 0.47, -0.02, 0.07, 0.09, 0, F.col('flame'), 'glow');
    /* long-necked copper jebena with curved spout and handle */
    F.lathe(-0.04, 0.46, 0, [[0.055, 0], [0.115, 0.09], [0.048, 0.21], [0.038, 0.29], [0.048, 0.31]], 0, F.col('copperEwer'), 'bronze', { nu: 14 });
    F.tube([[0.04, 0.54, 0], [0.12, 0.61, 0], [0.15, 0.71, 0]], 0.011, F.col('copperEwer'), 'bronze', { seg: 6 });
    F.tube([[-0.11, 0.55, 0], [-0.17, 0.63, 0], [-0.09, 0.71, 0]], 0.010, F.col('copperEwer'), 'bronze', { seg: 6 });
    /* cedar spice mortar and porcelain finjan cups round the rim */
    F.lathe(-0.26, 0.135, 0.18, [[0.045, 0], [0.055, 0.08], [0.048, 0.11]], 0, F.col('cedarDark'), 'wood', { nu: 10 });
    for (let k = 0; k < 5; k++) {
      const a = -0.4 + k * 0.72;
      F.frustum(Math.cos(a) * 0.32, 0.135, Math.sin(a) * 0.32, 0.028, 0.038, 0.055, 0, F.col('qadadWhite'), 'ceramic', 10);
    }
    F.lamp(0, 0.52, 0, 0.45, 4);
  }
});

FURN({
  key: 'dasri_halite_tally_scale', name: 'Train of Jabal halite slab steelyard and split-tallies', culture: 'dasri', tier: 'common', type: 'workstation', setting: 'both', job: 'salt',
  rooms: ['shop', 'store', 'workshop', 'market', 'yard'], anchor: 'floor', clearance: { front: 0.9, back: 0.7 },
  materials: ['timber', 'bronze', 'stone', 'rope', 'metal', 'plaster'], w: 1.72, d: 0.94, h: 1.78, variants: 1,
  build: function (F) {
    /* dressed sandstone threshold base and spare Solta halite stack */
    F.box(0, 0, 0, 1.68, 0.14, 0.90, 0, F.col('ashlarBuff'), 'stone');
    for (const sx of [-0.68, 0.68]) {
      F.box(sx, 0.14, -0.06, 0.11, 1.54, 0.12, 0, F.col('cedarDark'), 'wood');
      F.beam(sx, 0.14, 0.24, sx, 0.54, -0.04, 0.07, 0.07, F.col('cedarLight'), 'wood');
      F.beam(sx, 0.14, -0.34, sx, 0.54, -0.08, 0.07, 0.07, F.col('cedarLight'), 'wood');
      F.box(sx, 1.46, -0.06, 0.14, 0.06, 0.16, 0, F.col('ironDark'), 'metal');
    }
    F.box(0, 1.66, -0.06, 1.58, 0.11, 0.18, 0, F.col('cedarDark'), 'wood');
    /* painted caravan tariff & notch board under the lintel */
    const qW = F.css(F.col('qadadWhite')), brk = F.css(F.col('brickDeep')), ced = F.css(F.col('cedarDark'));
    F.box(0.28, 1.32, -0.14, 0.62, 0.30, 0.03, 0, F.col('cedarLight'), 'wood');
    F.decal(0.28, 1.34, -0.12, 0.56, 0.26, 0, 'dasri-halite-tariff', function (g, W, H) {
      g.fillStyle = qW; g.fillRect(0, 0, W, H);
      g.strokeStyle = ced; g.lineWidth = 3; g.strokeRect(3, 3, W - 6, H - 6);
      dasriChevronBand(g, W, H, H * 0.08, H * 0.22, qW, brk);
      g.strokeStyle = brk; g.lineWidth = 2;
      for (let r = 0; r < 3; r++) {
        const y = H * (0.45 + r * 0.18);
        g.beginPath(); g.moveTo(W * 0.1, y); g.lineTo(W * 0.9, y); g.stroke();
        for (let t = 0; t < 6 - r; t++) { const x = W * (0.16 + t * 0.12); g.beginPath(); g.moveTo(x, y - 5); g.lineTo(x + 4, y + 5); g.stroke(); }
      }
    }, 'plaster');
    /* asymmetric brass steelyard, poise weight, 4-cord cradle and corded halite slabs */
    F.rod(0, 1.66, -0.04, 0, 1.47, -0.04, 0.016, F.col('ironDark'), 'metal');
    F.rod(-0.56, 1.44, -0.04, 0.56, 1.49, -0.04, 0.022, F.col('brassHammered'), 'bronze');
    F.lathe(0.40, 1.16, -0.04, [[0.03, 0], [0.072, 0.07], [0.068, 0.15], [0.022, 0.22]], 0, F.col('brassHammered'), 'bronze', { nu: 12 });
    F.rod(0.40, 1.38, -0.04, 0.40, 1.48, -0.04, 0.010, F.col('brassHammered'), 'bronze');
    for (const cx of [-0.62, -0.22]) for (const cz of [-0.22, 0.14]) {
      F.rod(-0.42, 1.44, -0.04, cx, 0.68, cz, 0.010, F.col('ropeCord'), 'rope');
    }
    F.box(-0.42, 0.64, -0.04, 0.48, 0.04, 0.42, 0, F.col('cedarLight'), 'wood');
    for (let s = 0; s < 3; s++) {
      F.box(-0.42, 0.68 + s * 0.08, -0.04, 0.40, 0.07, 0.24, 0, F.col(s % 2 ? 'haliteWhite' : 'halitePink'), 'stone');
      F.box(-0.42, 0.68 + s * 0.08, -0.04, 0.42, 0.074, 0.022, 0, F.col('ropeCord'), 'rope');
    }
    for (let s = 0; s < 2; s++) F.box(0.32, 0.14 + s * 0.08, 0.18, 0.42, 0.075, 0.26, 0.06, F.col(s ? 'halitePink' : 'haliteWhite'), 'stone');
    /* notched palm-wood split-tallies hung on a brass ring */
    for (let t = 0; t < 5; t++) F.rod(0.06 + t * 0.07, 0.92, 0.04, 0.06 + t * 0.07, 1.24, 0.04, 0.012, F.col('timberPalm'), 'wood');
  }
});

FURN({
  key: 'dasri_incense_sorting_table', name: 'Carved cedar mantis-resin and incense sorting table', culture: 'dasri', tier: 'common', type: 'workstation', setting: 'both', job: 'trading',
  rooms: ['shop', 'workshop', 'market', 'living'], anchor: 'floor', clearance: { front: 0.8, back: 0.7 },
  materials: ['timber', 'wicker', 'food', 'bronze'], w: 1.66, d: 0.88, h: 0.94, variants: 1,
  build: function (F) {
    /* fluted cedar legs, lower stretcher shelf with storage baskets, and carved apron */
    for (const sx of [-0.74, 0.74]) for (const sz of [-0.35, 0.35]) {
      F.lathe(sx, 0, sz, [[0.05, 0], [0.036, 0.10], [0.048, 0.36], [0.038, 0.62], [0.052, 0.72]], 0, F.col('cedarDark'), 'wood', { nu: 12, flute: { n: 8, amp: 0.05 } });
    }
    F.box(0, 0.20, 0, 1.50, 0.04, 0.68, 0, F.col('cedarLight'), 'wood');
    for (const bx of [-0.42, 0.18]) {
      F.lathe(bx, 0.24, 0, [[0.13, 0], [0.18, 0.12], [0.16, 0.24], [0.17, 0.28]], 0, F.col('timberPalm'), 'wicker', { nu: 14 });
    }
    F.box(0, 0.62, 0, 1.56, 0.10, 0.78, 0, F.col('cedarDark'), 'wood');
    const cD = F.css(F.col('cedarDark')), cL = F.css(F.col('cedarLight')), br = F.css(F.col('brassHammered'));
    F.decal(0, 0.63, 0.395, 1.48, 0.08, 0, 'dasri-cedar-apron', function (g, W, H) {
      g.fillStyle = cD; g.fillRect(0, 0, W, H);
      dasriChevronBand(g, W, H, H * 0.12, H * 0.76, cL, br);
    }, 'wood');
    F.box(0, 0.72, 0, 1.66, 0.05, 0.88, 0, F.col('cedarLight'), 'wood');
    for (const sz of [-0.42, 0.42]) F.box(0, 0.77, sz, 1.66, 0.03, 0.04, 0, F.col('cedarDark'), 'wood');
    /* three woven palm winnowing trays heaped with crimson mantis-resin, frankincense and pink salt */
    for (const [bx, col] of [[-0.48, 'resinCrimson'], [0, 'resinAmber'], [0.46, 'halitePink']]) {
      F.lathe(bx, 0.77, -0.03, [[0.14, 0], [0.22, 0.05], [0.24, 0.085]], 0, F.col('timberPalm'), 'wicker', { nu: 14 });
      F.dome(bx, 0.80, -0.03, 0.16, 0.07, 0, F.col(col), 'food');
      for (let r = 0; r < 6; r++) {
        const a = r * F.TAU / 6;
        F.ball(bx + Math.cos(a) * 0.09, 0.86, -0.03 + Math.sin(a) * 0.09, 0.036, F.col(col), 'food');
      }
    }
    /* brass apothecary balance and copper sorting scoop */
    F.lathe(0.68, 0.77, 0.22, [[0.045, 0], [0.02, 0.03], [0.014, 0.15]], 0, F.col('brassHammered'), 'bronze', { nu: 10 });
    F.rod(0.58, 0.92, 0.22, 0.78, 0.92, 0.22, 0.007, F.col('brassHammered'), 'bronze');
    F.rod(-0.68, 0.78, 0.24, -0.54, 0.81, 0.18, 0.018, F.col('copperEwer'), 'bronze');
  }
});

FURN({
  key: 'dasri_gypsum_cupboard', name: 'Carved juss gypsum and cedar wall cupboard', culture: 'dasri', tier: 'common', type: 'storage', role: 'cabinet', setting: 'indoor',
  rooms: ['living', 'bedroom', 'kitchen', 'hall', 'cottage'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['plaster', 'timber', 'bronze', 'ceramic', 'stone'], w: 1.28, d: 0.46, h: 1.96, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.01, 1.26, 0.10, 0.44, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.10, -0.01, 1.26, 1.64, 0.44, 0, F.col('qadadWhite'), 'plaster');
    F.box(0, 1.74, 0, 1.28, 0.10, 0.46, 0, F.col('jussWarm'), 'plaster');
    for (let m = 0; m < 5; m++) F.cone(-0.52 + m * 0.26, 1.84, 0, 0.06, 0.12, 0, F.col('qadadWhite'), 'plaster');
    /* carved cedar mashrabiya lower doors with brass ring pulls */
    const cD = F.css(F.col('cedarDark')), cL = F.css(F.col('cedarLight')), qW = F.css(F.col('qadadWhite')), brk = F.css(F.col('brickRed'));
    for (const sx of [-0.28, 0.28]) {
      F.box(sx, 0.16, 0.212, 0.50, 0.78, 0.024, 0, F.col('cedarDark'), 'wood');
      F.decal(sx, 0.20, 0.228, 0.42, 0.70, 0, 'dasri-cupboard-door', function (g, W, H) {
        g.fillStyle = cD; g.fillRect(0, 0, W, H);
        g.strokeStyle = cL; g.lineWidth = 3; g.strokeRect(6, 6, W - 12, H - 12);
        for (let r = 0; r < 5; r++) for (let c = 0; c < 3; c++) {
          g.strokeRect(W * (0.16 + c * 0.24), H * (0.10 + r * 0.16), W * 0.18, H * 0.11);
        }
      }, 'wood');
      const ring = [];
      for (let i = 0; i <= 12; i++) { const a = i * F.TAU / 12; ring.push([sx * 0.22 + Math.cos(a) * 0.025, 0.54 + Math.sin(a) * 0.025, 0.232]); }
      F.tube(ring, 0.006, F.col('brassHammered'), 'bronze', { seg: 6 });
    }
    /* upper display niche with chevron frieze and turned ceramic & brass vessels */
    F.box(0, 1.02, 0.02, 1.06, 0.58, 0.36, 0, F.col('cedarLight'), 'wood');
    F.decal(0, 1.62, 0.215, 1.16, 0.10, 0, 'dasri-cupboard-frieze', function (g, W, H) {
      g.fillStyle = qW; g.fillRect(0, 0, W, H);
      dasriChevronBand(g, W, H, H * 0.12, H * 0.76, qW, brk);
    }, 'plaster');
    for (let j = 0; j < 3; j++) {
      const x = -0.32 + j * 0.32;
      F.lathe(x, 1.06, 0.06, [[0.048, 0], [0.095, 0.11], [0.056, 0.24], [0.036, 0.32], [0.046, 0.35]], 0, F.col(j === 1 ? 'brassHammered' : 'rugTeal'), j === 1 ? 'bronze' : 'ceramic', { nu: 14, flute: j === 1 ? { n: 10, amp: 0.04 } : undefined });
    }
  }
});
