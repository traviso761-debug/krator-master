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
  materials: 'fired brick, mudbrick, white qadad/juss gypsum, basalt, cedar, acacia, palm matting, brass, copper, woven sadu wool, goat hide, halite, resin',
  palette: {
    brickRed: 0xa86044, brickDeep: 0x864832, bancoMud: 0xc69a6b, qadadWhite: 0xf8f5ee, jussWarm: 0xefe7d8,
    basaltDark: 0x4c4642, ashlarBuff: 0xd4bc96, cedarDark: 0x563824, cedarLight: 0x825a3c, timberPalm: 0x9c866a,
    brassHammered: 0xb88c46, copperEwer: 0xc26c38, ironDark: 0x383432, ropeCord: 0xb89c6c,
    rugCrimson: 0xa6382c, rugTeal: 0x285868, rugOchre: 0xb87c28, cushionIndigo: 0x24487a, linenCream: 0xf2ece0,
    halitePink: 0xf4e8e2, haliteWhite: 0xf6f3ec, resinCrimson: 0xb22824, resinAmber: 0xd48826,
    glassAmber: 0xd88c24, glassTeal: 0x249490, glassCobalt: 0x3268bc, ember: 0xd96824, flame: 0xffad42,
    reed: 0xc8ae78, reedPale: 0xd9c496, reedDark: 0x9e8252,
    sackBurlap: 0xb6986e, sackPale: 0xd8cdb8, sackDark: 0x8c7250,
    woolDark: 0x2c2420, woolCream: 0xede4d2, woolDun: 0x765c44,
    ropeCoir: 0xa68654, ropeHemp: 0xc4ab7c,
    timberLarch: 0xb5a48c, timberLarchDark: 0x887966,
    acaciaHard: 0x6c462b, acaciaPale: 0xa67c52,
    leatherTan: 0x8e5630, leatherDark: 0x4e2e1b, leatherSlack: 0x784a2b,
    terracottaZir: 0xc47854, sootClay: 0x342c28, tin: 0xc2c4c0, springWater: 0x387882,
    saltCrystal: 0xfbfaf6, saltBlush: 0xf1dfd6, jussChalk: 0xf5f4ef,
    tamariskBark: 0x6a4434, scrubDry: 0x8f744c, hornPin: 0xd6c49e, gourdCup: 0xc89644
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


/* ---------------- Shared Sadu Wool & Khus Palm-Matting Canvas Painters + Sculpted Helpers ---------------- */

function dasriSaduPanel(g, W, H, cField, cDark, cCream, cAccent, cTeal) {
  g.fillStyle = cField;
  g.fillRect(0, 0, W, H);
  /* fine warp-faced horizontal rib texture */
  g.fillStyle = cDark;
  g.globalAlpha = 0.14;
  for (let y = 0; y < H; y += 4) g.fillRect(0, y, W, 1.5);
  g.globalAlpha = 1.0;
  /* top and bottom black-and-cream durus (comb-tooth) guard bands */
  const bh = Math.max(6, Math.round(H * 0.14));
  for (const y0 of [0, H - bh]) {
    g.fillStyle = cDark;
    g.fillRect(0, y0, W, bh);
    const tw = Math.max(6, Math.round(bh * 0.65));
    g.fillStyle = cCream;
    for (let x = 0; x < W; x += tw * 2) {
      g.fillRect(x, y0 + bh * 0.18, tw, bh * 0.64);
    }
  }
  /* inner ochre & teal stripe rules */
  const r1 = bh + Math.max(2, Math.round(H * 0.04));
  g.fillStyle = cAccent;
  g.fillRect(0, r1, W, Math.max(3, Math.round(H * 0.06)));
  g.fillRect(0, H - r1 - Math.max(3, Math.round(H * 0.06)), W, Math.max(3, Math.round(H * 0.06)));
  /* central row of stepped Sadu shajarah / ayn lozenges */
  const cy = H * 0.5, ry = Math.max(6, H * 0.20), step = Math.max(22, ry * 2.4);
  for (let x = step * 0.5; x < W; x += step) {
    g.fillStyle = cCream;
    g.beginPath();
    g.moveTo(x, cy - ry); g.lineTo(x + ry * 0.95, cy); g.lineTo(x, cy + ry); g.lineTo(x - ry * 0.95, cy);
    g.closePath(); g.fill();
    g.fillStyle = cTeal;
    g.beginPath();
    g.moveTo(x, cy - ry * 0.62); g.lineTo(x + ry * 0.58, cy); g.lineTo(x, cy + ry * 0.62); g.lineTo(x - ry * 0.58, cy);
    g.closePath(); g.fill();
    g.fillStyle = cDark;
    g.fillRect(x - 2, cy - 2, 4, 4);
  }
}

function dasriPalmMatPanel(g, W, H, cBase, cPale, cDark, cStitch) {
  g.fillStyle = cBase;
  g.fillRect(0, 0, W, H);
  /* horizontal stitched khus plaited palm-leaf strips with herringbone chevrons */
  const bands = Math.max(3, Math.round(H / 22));
  const bh = H / bands;
  const cw = Math.max(10, bh * 0.72);
  for (let b = 0; b < bands; b++) {
    const y0 = b * bh;
    g.strokeStyle = b % 2 ? cPale : cDark;
    g.lineWidth = Math.max(2, bh * 0.22);
    g.beginPath();
    for (let x = -cw; x <= W + cw; x += cw) {
      g.moveTo(x, y0 + bh * 0.82);
      g.lineTo(x + cw * 0.5, y0 + bh * 0.18);
      g.lineTo(x + cw, y0 + bh * 0.82);
    }
    g.stroke();
    g.strokeStyle = cPale;
    g.lineWidth = Math.max(1, bh * 0.11);
    g.beginPath();
    for (let x = -cw; x <= W + cw; x += cw) {
      g.moveTo(x + cw * 0.25, y0 + bh * 0.88);
      g.lineTo(x + cw * 0.75, y0 + bh * 0.24);
    }
    g.stroke();
    if (b > 0) {
      g.strokeStyle = cStitch;
      g.lineWidth = 1.6;
      g.beginPath();
      g.moveTo(0, y0); g.lineTo(W, y0);
      g.stroke();
    }
  }
}

function dasriWoolTassel(F, x, yTop, z, len, colCord, colTuft) {
  const cordH = len * 0.42, tuftH = len * 0.58;
  F.tube([[x, yTop, z], [x, yTop - cordH * 0.5, z + 0.004], [x, yTop - cordH, z]], 0.006, colCord, 'rope', { seg: 6 });
  F.ball(x, yTop - cordH, z, 0.014, colTuft, 'cloth');
  F.cone(x, yTop - len, z, 0.020, tuftH, 0, colTuft, 'cloth');
}

/* ======================================================================
   #4, #5, #6 — Dasri Caravan & Household Travel Loads (10 FURN pieces)
   ====================================================================== */

FURN({
  key: 'dasri_khurj_saddlebags', name: 'Sadu-woven twin khurj saddlebags', culture: 'dasri', tier: 'common', type: 'storage', role: 'chest', setting: 'both',
  rooms: ['store', 'bedroom', 'living', 'cottage', 'dormitory', 'stable', 'yard', 'antechamber'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['cloth', 'hide', 'timber', 'rope', 'bronze'], w: 0.96, d: 0.56, h: 0.58, variants: 1,
  build: function (F) {
    /* low cedar pack-saddle trestle bar keeping the woven saddlebags crisp and upright at min_y = 0 */
    for (const sz of [-0.18, 0.18]) {
      F.beam(-0.18, 0.02, sz, 0, 0.48, sz, 0.04, 0.04, F.col('acaciaHard'), 'wood');
      F.beam(0.18, 0.02, sz, 0, 0.48, sz, 0.04, 0.04, F.col('acaciaHard'), 'wood');
    }
    F.box(0, 0, 0, 0.42, 0.03, 0.44, 0, F.col('acaciaHard'), 'wood');
    F.rod(0, 0.47, -0.22, 0, 0.47, 0.22, 0.024, F.col('cedarDark'), 'wood');
    /* woven goat-hair bridge panel draped over the saddle tree */
    F.tube([[-0.30, 0.38, 0], [-0.14, 0.51, 0], [0, 0.54, 0], [0.14, 0.51, 0], [0.30, 0.38, 0]], 0.026, F.col('woolDark'), 'cloth', { seg: 8 });
    F.box(0, 0.49, 0, 0.34, 0.04, 0.42, 0, F.col('rugCrimson'), 'cloth');
    const cCr = F.css(F.col('rugCrimson')), cDk = F.css(F.col('woolDark')), cCm = F.css(F.col('woolCream')),
      cOc = F.css(F.col('rugOchre')), cTl = F.css(F.col('rugTeal'));
    /* twin stuffed khurj pannier bags on -X and +X with Sadu carpet decals, leather buckled flaps & wool tassels */
    for (const sx of [-1, 1]) {
      const bx = sx * 0.29;
      F.box(bx, 0.02, 0, 0.30, 0.42, 0.44, 0, F.col('woolDark'), 'cloth');
      F.pillow(bx, 0.23, 0, 0.32, 0.40, 0.46, 0, F.col('rugCrimson'), 'cloth', { side: 0.65, puff: 0.38, round: 5 });
      /* arched envelope flap over the bag top */
      F.pillow(bx + sx * 0.01, 0.42, 0, 0.33, 0.07, 0.47, 0, F.col('cushionIndigo'), 'cloth', { side: 0.45, puff: 0.35, round: 5 });
      /* Sadu woven outer face decal (+X / -X) */
      F.decal(bx + sx * 0.164, 0.06, 0, 0.40, 0.32, sx > 0 ? Math.PI / 2 : -Math.PI / 2, 'dasri-khurj-face', function (g, W, H) {
        dasriSaduPanel(g, W, H, cCr, cDk, cCm, cOc, cTl);
      }, 'cloth');
      /* twin oiled-leather buckle straps down the outer face */
      for (const sz of [-0.12, 0.12]) {
        F.tube([
          [bx - sx * 0.06, 0.46, sz],
          [bx + sx * 0.168, 0.43, sz],
          [bx + sx * 0.172, 0.26, sz],
          [bx + sx * 0.166, 0.12, sz]
        ], 0.011, F.col('leatherDark'), 'leather', { seg: 6 });
        F.box(bx + sx * 0.176, 0.23, sz, 0.012, 0.036, 0.032, 0, F.col('brassHammered'), 'bronze');
      }
      /* hanging crimson & ochre wool corner tassels */
      for (const sz of [-0.21, 0, 0.21]) {
        dasriWoolTassel(F, bx + sx * 0.155, 0.16, sz, 0.13, F.col('ropeCoir'), F.col(sz === 0 ? 'rugOchre' : 'rugCrimson'));
      }
    }
  }
});

FURN({
  key: 'dasri_qirba_waterskin_full', name: 'Full tanned goat-hide qirba waterskin', culture: 'dasri', tier: 'poor', wealth: [0, 0.8], type: 'vessel', role: 'store', setting: 'both',
  rooms: ['kitchen', 'store', 'living', 'cottage', 'dormitory', 'stable', 'yard', 'tavern'], anchor: 'floor', clearance: { front: 0.35 },
  materials: ['hide', 'reed', 'rope', 'timber'], w: 0.72, d: 0.48, h: 0.36, variants: 1,
  build: function (F) {
    /* coiled palm-leaf resting ring at y = 0 keeping the wet hide off hot dust */
    F.lathe(-0.02, 0, 0, [[0.18, 0], [0.22, 0.025], [0.20, 0.05], [0.15, 0.055]], 0, F.col('reed'), 'reed', { nu: 16 });
    /* plump distended oiled goat-hide body */
    F.ell(-0.02, 0.17, 0, 0.25, 0.135, 0.165, 0.06, F.col('leatherTan'), 'leather');
    F.ell(0.10, 0.18, 0.01, 0.15, 0.115, 0.13, -0.10, F.col('leatherTan'), 'leather');
    /* four tied-off leg stumps bound tightly with hemp cord */
    for (const [lx, lz, dx, dz] of [[-0.20, -0.12, -0.09, -0.06], [-0.20, 0.12, -0.09, 0.06], [0.14, -0.11, 0.08, -0.06], [0.14, 0.11, 0.08, 0.06]]) {
      F.tube([[lx, 0.14, lz], [lx + dx * 0.6, 0.12, lz + dz * 0.6], [lx + dx, 0.10, lz + dz]], function (t) { return 0.036 - 0.018 * t; }, F.col('leatherDark'), 'leather', { seg: 8 });
      F.cyl(lx + dx * 0.72, 0.095, lz + dz * 0.72, 0.024, 0.028, 0, F.col('ropeHemp'), 'rope');
    }
    /* gathered neck, whipped cord collar, and turned cedar spout plug */
    F.tube([[0.19, 0.20, 0], [0.26, 0.25, 0], [0.30, 0.30, 0]], function (t) { return 0.050 - 0.014 * t; }, F.col('leatherDark'), 'leather', { seg: 10 });
    F.tube([[0.25, 0.24, -0.038], [0.27, 0.26, 0.038], [0.28, 0.27, -0.035]], 0.009, F.col('ropeHemp'), 'rope', { seg: 6 });
    F.lathe(0.305, 0.28, 0, [[0.024, 0], [0.028, 0.035], [0.036, 0.055], [0.018, 0.072]], 0, F.col('cedarDark'), 'wood', { nu: 10 });
    /* braided palm-fibre carrying sling arched from rear leg tie to neck */
    F.tube([
      [-0.26, 0.12, 0.14],
      [-0.18, 0.24, 0.18],
      [-0.02, 0.32, 0.16],
      [0.14, 0.31, 0.11],
      [0.26, 0.25, 0.03]
    ], 0.011, F.col('ropeCoir'), 'rope', { seg: 6 });
  }
});

FURN({
  key: 'dasri_qirba_waterskin_empty', name: 'Empty deflated goat-hide qirba waterskin', culture: 'dasri', tier: 'poor', wealth: [0, 0.8], type: 'supply', setting: 'both',
  rooms: ['store', 'kitchen', 'cottage', 'stable', 'yard', 'workshop'], anchor: 'floor', clearance: { front: 0.3 },
  materials: ['hide', 'rope', 'timber'], w: 0.74, d: 0.48, h: 0.12, variants: 1,
  build: function (F) {
    /* slack collapsed goat-hide skin resting flat on y = 0 with soft longitudinal creases */
    F.pillow(-0.03, 0.028, 0, 0.52, 0.054, 0.34, 0.05, F.col('leatherSlack'), 'leather', { side: 0.35, puff: 0.22, round: 3.5 });
    F.pillow(0.04, 0.058, -0.02, 0.34, 0.030, 0.22, -0.08, F.col('leatherDark'), 'leather', { side: 0.25, puff: 0.25, round: 3 });
    /* flattened tied leg-tabs lying flat above y = 0 */
    for (const [lx, lz, dx, dz] of [[-0.24, -0.13, -0.09, -0.06], [-0.24, 0.14, -0.08, 0.06], [0.16, -0.12, 0.08, -0.06], [0.16, 0.13, 0.08, 0.05]]) {
      F.tube([[lx, 0.022, lz], [lx + dx * 0.6, 0.019, lz + dz * 0.6], [lx + dx, 0.016, lz + dz]], 0.015, F.col('leatherDark'), 'leather', { seg: 6 });
      F.cyl(lx + dx * 0.7, 0.002, lz + dz * 0.7, 0.020, 0.032, 0, F.col('ropeHemp'), 'rope');
    }
    /* open slack neck & turned wooden plug tied alongside by keeper cord */
    F.tube([[0.19, 0.028, 0], [0.26, 0.026, 0.01], [0.31, 0.024, 0.02]], 0.022, F.col('leatherDark'), 'leather', { seg: 8 });
    F.lathe(0.32, 0, 0.09, [[0.018, 0], [0.022, 0.035], [0.014, 0.055]], 0, F.col('cedarDark'), 'wood', { nu: 8 });
    F.tube([[0.28, 0.036, 0.02], [0.31, 0.040, 0.06], [0.32, 0.030, 0.09]], 0.006, F.col('ropeHemp'), 'rope', { seg: 6 });
    /* neatly coiled braided sling cord resting on top of the flat hide */
    const coil = [];
    for (let i = 0; i <= 26; i++) {
      const a = i * F.TAU / 10, r = 0.045 + 0.0028 * i;
      coil.push([-0.04 + Math.cos(a) * r, 0.078 + (i > 16 ? 0.018 : 0), 0.01 + Math.sin(a) * r * 0.85]);
    }
    F.tube(coil, 0.010, F.col('ropeCoir'), 'rope', { seg: 6 });
  }
});

FURN({
  key: 'dasri_packed_rug_roll', name: 'Bound sadu carpet travel roll', culture: 'dasri', tier: 'common', type: 'storage', role: 'chest', setting: 'both',
  rooms: ['store', 'bedroom', 'living', 'cottage', 'dormitory', 'antechamber', 'yard'], anchor: 'floor', clearance: { front: 0.35 },
  materials: ['cloth', 'hide', 'bronze', 'rope'], w: 1.56, d: 0.38, h: 0.38, variants: 1,
  build: function (F) {
    /* leather strap cradles at y = 0 supporting the tightly rolled Sadu carpet */
    for (const sx of [-0.48, 0, 0.48]) {
      const ring = [];
      for (let i = 0; i <= 16; i++) {
        const a = i * F.TAU / 16;
        ring.push([sx, 0.175 - Math.cos(a) * 0.162, Math.sin(a) * 0.162]);
      }
      F.tube(ring, 0.012, F.col('leatherDark'), 'leather', { seg: 6 });
      F.box(sx, 0.20, 0.168, 0.034, 0.042, 0.016, 0, F.col('brassHammered'), 'bronze');
    }
    /* concentric rolled carpet cylinder & spiral layer end-caps */
    F.rod(-0.70, 0.175, 0, 0.70, 0.175, 0, 0.152, F.col('rugCrimson'), 'cloth');
    for (const sx of [-0.48, 0, 0.48]) {
      F.rod(sx - 0.07, 0.175, 0, sx + 0.07, 0.175, 0, 0.156, F.col(sx === 0 ? 'cushionIndigo' : 'rugOchre'), 'cloth');
    }
    for (const ex of [-0.705, 0.705]) {
      F.rod(ex - 0.008, 0.175, 0, ex + 0.008, 0.175, 0, 0.132, F.col('woolDark'), 'cloth');
      F.rod(ex - 0.012, 0.175, 0, ex + 0.012, 0.175, 0, 0.092, F.col('woolCream'), 'cloth');
      F.rod(ex - 0.016, 0.175, 0, ex + 0.016, 0.175, 0, 0.048, F.col('rugTeal'), 'cloth');
      /* knotted warp fringe tufts around both ends */
      for (let k = 0; k < 8; k++) {
        const a = k * F.TAU / 8;
        const fy = 0.175 + Math.sin(a) * 0.135, fz = Math.cos(a) * 0.135;
        F.rod(ex, fy, fz, ex + (ex > 0 ? 0.055 : -0.055), Math.max(0.02, fy - 0.015), fz, 0.009, F.col('woolCream'), 'rope');
      }
    }
    /* loose outer Sadu carpet tail-edge hanging neatly down the +Z front with 128 px/m Sadu decal */
    F.box(0, 0.05, 0.154, 1.24, 0.22, 0.016, 0, F.col('rugCrimson'), 'cloth');
    const cCr = F.css(F.col('rugCrimson')), cDk = F.css(F.col('woolDark')), cCm = F.css(F.col('woolCream')),
      cOc = F.css(F.col('rugOchre')), cTl = F.css(F.col('rugTeal'));
    F.decal(0, 0.055, 0.165, 1.20, 0.21, 0, 'dasri-rug-roll-sadu', function (g, W, H) {
      dasriSaduPanel(g, W, H, cCr, cDk, cCm, cOc, cTl);
    }, 'cloth');
    /* longitudinal leather carrying handle joining the two outer straps */
    F.tube([[-0.48, 0.335, 0], [-0.22, 0.368, 0], [0.22, 0.368, 0], [0.48, 0.335, 0]], 0.011, F.col('leatherDark'), 'leather', { seg: 6 });
  }
});

FURN({
  key: 'dasri_packed_loom_bundle', name: 'Lashed horizontal ground-loom bundle', culture: 'dasri', tier: 'common', type: 'loom', job: 'weaving', setting: 'both',
  rooms: ['workshop', 'store', 'cottage', 'living', 'yard'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['timber', 'cloth', 'rope', 'bone'], w: 1.64, d: 0.46, h: 0.38, variants: 1,
  build: function (F) {
    /* two notched wooden travel chocks at y = 0 keeping the rolled warp clean */
    for (const sx of [-0.46, 0.46]) F.box(sx, 0, 0, 0.07, 0.04, 0.38, 0, F.col('acaciaHard'), 'wood');
    /* turned acacia cloth-beam & warp-beam with carved lathe end-knobs on both ends */
    for (const [bz, rBeam] of [[-0.09, 0.038], [0.09, 0.038]]) {
      F.rod(-0.74, 0.09, bz, 0.74, 0.09, bz, rBeam, F.col('cedarDark'), 'wood');
      for (const sx of [-1, 1]) {
        F.ball(sx * 0.77, 0.09, bz, 0.042, F.col('cedarLight'), 'wood');
      }
    }
    /* half-woven Sadu warp & bundled yarn roll nested above the twin beams */
    F.rod(-0.62, 0.19, 0, 0.62, 0.19, 0, 0.105, F.col('woolCream'), 'cloth');
    F.rod(-0.56, 0.19, 0, 0.12, 0.19, 0, 0.110, F.col('rugCrimson'), 'cloth');
    const cCr = F.css(F.col('rugCrimson')), cDk = F.css(F.col('woolDark')), cCm = F.css(F.col('woolCream')),
      cOc = F.css(F.col('rugOchre')), cTl = F.css(F.col('rugTeal'));
    F.box(-0.22, 0.08, 0.112, 0.66, 0.17, 0.014, 0, F.col('rugCrimson'), 'cloth');
    F.decal(-0.22, 0.085, 0.122, 0.64, 0.16, 0, 'dasri-loom-warp-sadu', function (g, W, H) {
      dasriSaduPanel(g, W, H, cCr, cDk, cCm, cOc, cTl);
    }, 'cloth');
    /* heddle-rod, shed-stick, tripod heddle poles & carved hardwood minshaz sword-beater strapped on top */
    F.rod(-0.68, 0.305, -0.05, 0.68, 0.305, -0.05, 0.020, F.col('acaciaPale'), 'wood');
    F.rod(-0.66, 0.31, 0.04, 0.66, 0.31, 0.04, 0.018, F.col('acaciaHard'), 'wood');
    F.box(0.04, 0.30, 0.0, 1.18, 0.022, 0.085, 0.03, F.col('cedarDark'), 'wood');
    /* curved gazelle-horn mishqa pin-beater tucked under the lashing */
    F.tube([[0.12, 0.33, 0.05], [0.24, 0.355, 0.07], [0.36, 0.34, 0.03]], function (t) { return 0.018 - 0.010 * t; }, F.col('hornPin'), 'bone', { seg: 8 });
    /* three figure-eight palm-rope lashings binding beams, warp & sword-beater */
    for (const lx of [-0.46, 0, 0.46]) {
      const lash = [];
      for (let i = 0; i <= 16; i++) {
        const a = i * F.TAU / 16;
        lash.push([lx, 0.19 + Math.sin(a) * 0.155, Math.cos(a) * 0.165]);
      }
      F.tube(lash, 0.011, F.col('ropeCoir'), 'rope', { seg: 6 });
    }
  }
});

FURN({
  key: 'dasri_packed_quern_stones', name: 'Cord-lashed rotary basalt quern stones', culture: 'dasri', tier: 'poor', wealth: [0, 0.8], type: 'workstation', job: 'milling', setting: 'both',
  rooms: ['kitchen', 'store', 'cottage', 'yard', 'workshop'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['stone', 'reed', 'rope', 'timber'], w: 0.56, d: 0.56, h: 0.34, variants: 1,
  build: function (F) {
    /* woven palm chaff-cushion ring at y = 0 */
    F.lathe(0, 0, 0, [[0.20, 0], [0.25, 0.015], [0.24, 0.028]], 0, F.col('reed'), 'reed', { nu: 18 });
    /* heavy vesicular basalt lower bedstone & reed separator pad */
    F.lathe(0, 0.025, 0, [[0.235, 0], [0.248, 0.045], [0.242, 0.095], [0.22, 0.105]], 0, F.col('basaltDark'), 'stone', { nu: 20, lobes: { n: 9, amp: 0.015 } });
    F.cyl(0, 0.128, 0, 0.232, 0.014, 0, F.col('reedPale'), 'reed');
    /* upper concave-hopper basalt runner stone with raised rim & central grain eye */
    F.lathe(0, 0.142, 0, [[0.228, 0], [0.242, 0.04], [0.236, 0.088], [0.195, 0.102], [0.065, 0.072]], 0, F.col('basaltDark'), 'stone', { nu: 20, lobes: { n: 11, amp: 0.014 } });
    F.cyl(0, 0.142, 0, 0.032, 0.115, 0, F.col('cedarDark'), 'wood');
    /* turned upright acacia peg handle mortised near the rim */
    F.lathe(0.165, 0.225, 0.04, [[0.022, 0], [0.018, 0.045], [0.025, 0.088], [0.016, 0.108]], 0, F.col('acaciaHard'), 'wood', { nu: 10 });
    /* cross-lashed twisted hemp travel ropes + carrying loop */
    for (const ang of [0, Math.PI / 2]) {
      const c = Math.cos(ang), s = Math.sin(ang);
      const pts = [];
      for (let i = 0; i <= 16; i++) {
        const a = i * F.TAU / 16, rr = 0.254, yy = 0.135 + Math.sin(a) * 0.120, hz = Math.cos(a) * rr;
        pts.push([hz * s, Math.max(0.012, yy), hz * c]);
      }
      F.tube(pts, 0.011, F.col('ropeHemp'), 'rope', { seg: 6 });
    }
    F.tube([[-0.08, 0.25, 0], [0, 0.305, 0], [0.08, 0.25, 0]], 0.012, F.col('ropeCoir'), 'rope', { seg: 6 });
  }
});

FURN({
  key: 'dasri_packed_pots_net', name: 'Nested copper and clay cookpots in cargo net', culture: 'dasri', tier: 'common', type: 'vessel', role: 'pots', setting: 'both',
  rooms: ['kitchen', 'store', 'cottage', 'yard', 'tavern'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['terracotta', 'metal', 'bronze', 'reed', 'rope'], w: 0.68, d: 0.64, h: 0.54, variants: 1,
  build: function (F) {
    /* coiled palm-straw dunnage ring at y = 0 */
    F.lathe(0, 0, 0, [[0.18, 0], [0.26, 0.03], [0.24, 0.06]], 0, F.col('reed'), 'reed', { nu: 16 });
    /* large wide-bellied blackened clay burma stew pot at the bottom */
    F.lathe(0, 0.03, 0, [[0.15, 0], [0.275, 0.10], [0.285, 0.20], [0.225, 0.27], [0.245, 0.30]], 0, F.col('sootClay'), 'terracotta', { nu: 18 });
    /* straw cushioning collar + nested tinned-copper qidr cauldron */
    F.lathe(0, 0.27, 0, [[0.23, 0], [0.25, 0.025], [0.21, 0.04]], 0, F.col('reedPale'), 'reed', { nu: 16 });
    F.lathe(0, 0.24, 0, [[0.14, 0], [0.21, 0.08], [0.20, 0.16], [0.22, 0.19]], 0, F.col('tin'), 'metal', { nu: 16, lobes: { n: 12, amp: 0.015 } });
    /* hammered copper lidded coffee pot / pan nested at the crown */
    F.lathe(-0.02, 0.38, 0.01, [[0.09, 0], [0.125, 0.05], [0.08, 0.10], [0.03, 0.13]], 0, F.col('copperEwer'), 'bronze', { nu: 14 });
    /* knotted diamond-mesh palm-rope cargo net enveloping the nested vessels */
    const nMer = 10;
    for (let k = 0; k < nMer; k++) {
      const a0 = k * F.TAU / nMer;
      const pts = [
        [Math.cos(a0) * 0.18, 0.015, Math.sin(a0) * 0.18],
        [Math.cos(a0 + 0.16) * 0.302, 0.16, Math.sin(a0 + 0.16) * 0.292],
        [Math.cos(a0) * 0.262, 0.31, Math.sin(a0) * 0.255],
        [Math.cos(a0 + 0.14) * 0.215, 0.42, Math.sin(a0 + 0.14) * 0.210],
        [Math.cos(a0) * 0.075, 0.505, Math.sin(a0) * 0.075]
      ];
      F.tube(pts, 0.008, F.col('ropeCoir'), 'rope', { seg: 5 });
    }
    for (const [ry, rr] of [[0.16, 0.30], [0.31, 0.26], [0.505, 0.08]]) {
      const loop = [];
      for (let i = 0; i <= 16; i++) { const a = i * F.TAU / 16; loop.push([Math.cos(a) * rr, ry, Math.sin(a) * rr * 0.97]); }
      F.tube(loop, 0.009, F.col('ropeHemp'), 'rope', { seg: 6 });
    }
  }
});

FURN({
  key: 'dasri_packed_travel_chest', name: 'Brass-studded acacia caravan travel chest', culture: 'dasri', tier: 'common', type: 'storage', role: 'chest', setting: 'both',
  rooms: ['bedroom', 'living', 'store', 'cottage', 'dormitory', 'antechamber', 'shop', 'yard'], anchor: 'wall', clearance: { front: 0.55 },
  materials: ['timber', 'bronze', 'metal', 'rope'], w: 1.04, d: 0.54, h: 0.58, variants: 1,
  build: function (F) {
    /* notched desert-acacia skid feet flush to back plane z = -0.27 */
    for (const sx of [-0.41, 0.41]) F.box(sx, 0, -0.01, 0.10, 0.06, 0.52, 0, F.col('cedarDark'), 'wood');
    /* mortised acacia carcase & overhanging hinged lid flush at z = -0.27 */
    F.box(0, 0.06, -0.01, 0.96, 0.42, 0.50, 0, F.col('acaciaHard'), 'wood');
    for (const sx of [-0.45, 0.45]) {
      F.box(sx, 0.06, -0.25, 0.06, 0.44, 0.04, 0, F.col('cedarDark'), 'wood');
      F.box(sx, 0.06, 0.23, 0.06, 0.42, 0.04, 0, F.col('cedarDark'), 'wood');
    }
    F.box(0, 0.48, -0.005, 1.00, 0.08, 0.53, 0, F.col('cedarDark'), 'wood');
    F.box(0, 0.56, -0.005, 0.94, 0.02, 0.48, 0, F.col('acaciaPale'), 'wood');
    /* forged iron corner straps & central hasp lockplate */
    for (const sx of [-0.36, 0.36]) {
      F.box(sx, 0.07, 0.246, 0.042, 0.41, 0.012, 0, F.col('ironDark'), 'metal');
      F.box(sx, 0.555, -0.005, 0.044, 0.026, 0.49, 0, F.col('ironDark'), 'metal');
    }
    F.box(0, 0.33, 0.248, 0.12, 0.18, 0.016, 0, F.col('ironDark'), 'metal');
    F.lathe(0, 0.30, 0.262, [[0.018, 0], [0.026, 0.03], [0.016, 0.055]], 0, F.col('brassHammered'), 'bronze', { nu: 10 });
    /* Yemeni/Hadrami brass-tack rosette front panel decal + 3D brass bosses */
    const cAc = F.css(F.col('acaciaHard')), cCd = F.css(F.col('cedarDark')), cBr = F.css(F.col('brassHammered')), cCr = F.css(F.col('rugCrimson'));
    F.decal(0, 0.10, 0.244, 0.64, 0.34, 0, 'dasri-travel-chest-front', function (g, W, H) {
      g.fillStyle = cAc; g.fillRect(0, 0, W, H);
      g.strokeStyle = cCd; g.lineWidth = 4; g.strokeRect(4, 4, W - 8, H - 8);
      g.fillStyle = cCr; g.fillRect(10, 10, W - 20, H - 20);
      g.fillStyle = cAc; g.fillRect(18, 18, W - 36, H - 36);
      g.fillStyle = cBr;
      for (const cx of [W * 0.24, W * 0.76]) {
        const cy = H * 0.5, R = H * 0.28;
        g.beginPath(); g.arc(cx, cy, R * 0.22, 0, Math.PI * 2); g.fill();
        for (let k = 0; k < 12; k++) {
          const a = k * Math.PI / 6;
          g.beginPath(); g.arc(cx + Math.cos(a) * R * 0.62, cy + Math.sin(a) * R * 0.62, 2.6, 0, Math.PI * 2); g.fill();
          g.beginPath(); g.arc(cx + Math.cos(a + 0.26) * R, cy + Math.sin(a + 0.26) * R, 2.2, 0, Math.PI * 2); g.fill();
        }
      }
    }, 'wood');
    for (let i = 0; i < 7; i++) F.ball(-0.39 + i * 0.13, 0.515, 0.262, 0.014, F.col('brassHammered'), 'bronze');
    /* heavy braided rope carrying beckets on -X and +X */
    for (const sx of [-1, 1]) {
      F.box(sx * 0.485, 0.32, -0.01, 0.024, 0.06, 0.18, 0, F.col('ironDark'), 'metal');
      F.tube([
        [sx * 0.495, 0.35, -0.07],
        [sx * 0.512, 0.24, -0.04],
        [sx * 0.512, 0.24, 0.02],
        [sx * 0.495, 0.35, 0.05]
      ], 0.013, F.col('ropeCoir'), 'rope', { seg: 6 });
    }
  }
});

FURN({
  key: 'dasri_packed_grain_sacks', name: 'Tied sadu-striped grain sacks', culture: 'dasri', tier: 'poor', wealth: [0, 0.85], type: 'storage', role: 'sacks', setting: 'both',
  rooms: ['store', 'kitchen', 'cottage', 'shop', 'market', 'yard', 'stable'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['cloth', 'rope'], w: 0.92, d: 0.62, h: 0.74, variants: 1,
  build: function (F) {
    /* two plump woven burlap & goat-hair grain sacks with Sadu stripe bands and tied ears */
    const specs = [
      { x: -0.20, z: -0.02, r: 0.23, h: 0.72, col: 'sackBurlap', bandA: 'rugCrimson', bandB: 'woolDark' },
      { x: 0.22, z: 0.03, r: 0.21, h: 0.62, col: 'sackPale', bandA: 'cushionIndigo', bandB: 'rugOchre' }
    ];
    for (const s of specs) {
      F.lathe(s.x, 0, s.z, [
        [s.r * 0.82, 0],
        [s.r * 1.02, s.h * 0.16],
        [s.r * 0.98, s.h * 0.42],
        [s.r * 0.80, s.h * 0.68],
        [s.r * 0.34, s.h * 0.84],
        [s.r * 0.50, s.h * 0.98]
      ], 0, F.col(s.col), 'cloth', { nu: 18, lobes: { n: 6, amp: 0.035 } });
      /* woven Sadu stripe bands around the belly */
      F.lathe(s.x, s.h * 0.32, s.z, [[s.r * 1.01, 0], [s.r * 0.99, s.h * 0.09]], 0, F.col(s.bandA), 'cloth', { nu: 18, lobes: { n: 6, amp: 0.035 } });
      F.lathe(s.x, s.h * 0.43, s.z, [[s.r * 0.98, 0], [s.r * 0.94, s.h * 0.05]], 0, F.col(s.bandB), 'cloth', { nu: 18, lobes: { n: 6, amp: 0.035 } });
      /* cord throat-tie & corner lug-ears */
      const tie = [];
      for (let i = 0; i <= 14; i++) {
        const a = i * F.TAU / 14;
        tie.push([s.x + Math.cos(a) * s.r * 0.36, s.h * 0.84, s.z + Math.sin(a) * s.r * 0.36]);
      }
      F.tube(tie, 0.011, F.col('ropeCoir'), 'rope', { seg: 6 });
      for (const ex of [-1, 1]) {
        F.cone(s.x + ex * s.r * 0.72, s.h * 0.56, s.z, 0.032, 0.07, 0, F.col(s.col), 'cloth');
      }
    }
  }
});

FURN({
  key: 'dasri_household_travel_load', name: 'Staged Dasri caravan household load', culture: 'dasri', tier: 'common', type: 'stack', role: 'store', setting: 'both',
  rooms: ['store', 'yard', 'stable', 'antechamber', 'market'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['reed', 'timber', 'bronze', 'metal', 'cloth', 'hide', 'stone', 'rope'], w: 1.58, d: 1.12, h: 0.96, variants: 1,
  build: function (F) {
    /* woven palm staging mat at y = 0 keeping the caravan household pile clean */
    F.box(0, 0, 0, 1.50, 0.022, 1.04, 0, F.col('reed'), 'reed');
    /* 1. Acacia travel chest on the back-left */
    F.box(-0.24, 0.022, -0.18, 0.92, 0.46, 0.50, 0.04, F.col('acaciaHard'), 'wood');
    F.box(-0.24, 0.482, -0.18, 0.96, 0.07, 0.52, 0.04, F.col('cedarDark'), 'wood');
    for (const sx of [-0.56, 0.08]) F.box(sx, 0.04, 0.07, 0.04, 0.48, 0.02, 0.04, F.col('ironDark'), 'metal');
    F.box(-0.24, 0.34, 0.08, 0.11, 0.14, 0.02, 0.04, F.col('brassHammered'), 'bronze');
    /* 2. Bound Sadu carpet roll perched diagonally across the chest top */
    F.rod(-0.68, 0.71, -0.22, 0.42, 0.71, -0.10, 0.145, F.col('rugCrimson'), 'cloth');
    for (const t of [0.22, 0.52, 0.80]) {
      const rx = -0.68 + 1.10 * t, rz = -0.22 + 0.12 * t;
      F.rod(rx - 0.03, 0.71, rz, rx + 0.03, 0.71, rz, 0.152, F.col('leatherDark'), 'leather');
    }
    F.tube([[-0.42, 0.86, -0.19], [-0.12, 0.93, -0.16], [0.16, 0.86, -0.13]], 0.012, F.col('ropeCoir'), 'rope', { seg: 6 });
    /* 3. Plump Sadu-striped grain sack standing on the right */
    F.lathe(0.46, 0.022, -0.10, [[0.19, 0], [0.23, 0.14], [0.22, 0.34], [0.17, 0.52], [0.08, 0.64], [0.12, 0.74]], 0, F.col('sackBurlap'), 'cloth', { nu: 16, lobes: { n: 6, amp: 0.03 } });
    F.lathe(0.46, 0.28, -0.10, [[0.228, 0], [0.215, 0.08]], 0, F.col('rugTeal'), 'cloth', { nu: 16 });
    /* 4. Lashed rotary basalt quern stones front-left */
    F.lathe(-0.36, 0.022, 0.27, [[0.19, 0], [0.205, 0.08], [0.195, 0.17], [0.16, 0.19]], 0, F.col('basaltDark'), 'stone', { nu: 16 });
    F.lathe(-0.24, 0.19, 0.29, [[0.018, 0], [0.022, 0.08]], 0, F.col('acaciaHard'), 'wood', { nu: 8 });
    F.tube([[-0.56, 0.11, 0.27], [-0.36, 0.22, 0.27], [-0.16, 0.11, 0.27]], 0.010, F.col('ropeHemp'), 'rope', { seg: 6 });
    /* 5. Full goat-hide qirba waterskin resting front-right */
    F.ell(0.24, 0.14, 0.28, 0.21, 0.11, 0.14, -0.22, F.col('leatherTan'), 'leather');
    F.tube([[0.40, 0.16, 0.24], [0.47, 0.22, 0.21]], 0.032, F.col('leatherDark'), 'leather', { seg: 8 });
    F.cyl(0.47, 0.22, 0.21, 0.020, 0.04, 0, F.col('cedarDark'), 'wood');
  }
});

/* ======================================================================
   #23–#31 — Solta's Salt & Gypsum Works (17 FURN pieces)
   ====================================================================== */

FURN({
  key: 'solta_salt_rake', name: 'Hardwood toothless salt-pan scraper rake', culture: 'dasri', tier: 'common', type: 'tool', job: 'salt', setting: 'both',
  rooms: ['yard', 'store', 'workshop', 'market'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['timber', 'rope', 'plaster'], w: 0.78, d: 1.84, h: 0.34, variants: 1,
  build: function (F) {
    /* zero ferrous iron: pegged salt-bleached hardwood A-prop rest at y = 0 + scraper head resting on pan floor */
    F.box(0, 0, -0.46, 0.42, 0.032, 0.07, 0, F.col('timberLarchDark'), 'wood');
    F.beam(-0.17, 0.024, -0.46, 0, 0.24, -0.46, 0.034, 0.034, F.col('timberLarchDark'), 'wood');
    F.beam(0.17, 0.024, -0.46, 0, 0.24, -0.46, 0.034, 0.034, F.col('timberLarchDark'), 'wood');
    /* long turned hardwood shaft sloping from tail (-Z) over A-prop down to the wide toothless scraper board (+Z) */
    F.tube([
      [0, 0.29, -0.88],
      [0, 0.24, -0.46],
      [0, 0.19, 0.16],
      [0, 0.16, 0.74]
    ], function (t) { return 0.021 + 0.004 * Math.sin(t * Math.PI); }, F.col('timberLarch'), 'wood', { seg: 10 });
    F.lathe(0, 0.27, -0.88, [[0.028, 0], [0.024, 0.05]], 0, F.col('acaciaHard'), 'wood', { nu: 10 });
    /* wide toothless beveled hardwood pusher/scraper blade resting at y = 0 at z = +0.76 */
    F.box(0, 0.015, 0.76, 0.74, 0.25, 0.042, 0, F.col('acaciaHard'), 'wood');
    F.box(0, 0.265, 0.76, 0.76, 0.038, 0.054, 0, F.col('timberLarchDark'), 'wood');
    /* salt-crust efflorescence along the lower scraping lip */
    F.box(0, 0, 0.772, 0.74, 0.032, 0.048, 0, F.col('saltCrystal'), 'plaster');
    /* twin diagonal hardwood knee-braces pegged with wooden treenails + palm-cord whipping */
    for (const sx of [-1, 1]) {
      F.beam(0, 0.19, 0.34, sx * 0.28, 0.17, 0.75, 0.032, 0.032, F.col('timberLarch'), 'wood');
      F.rod(sx * 0.28, 0.17, 0.72, sx * 0.28, 0.17, 0.80, 0.012, F.col('cedarDark'), 'wood');
    }
    F.rod(0, 0.16, 0.72, 0, 0.16, 0.80, 0.016, F.col('cedarDark'), 'wood');
    F.tube([[-0.03, 0.19, 0.32], [0.03, 0.19, 0.35], [-0.03, 0.19, 0.38]], 0.010, F.col('ropeCoir'), 'rope', { seg: 6 });
  }
});

FURN({
  key: 'solta_salt_shovel', name: 'Carved hardwood salt scoop shovel', culture: 'dasri', tier: 'common', type: 'tool', job: 'salt', setting: 'both',
  rooms: ['yard', 'store', 'workshop', 'market'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['timber', 'rope', 'plaster'], w: 0.44, d: 1.44, h: 0.32, variants: 1,
  build: function (F) {
    /* zero ferrous iron: carved one-piece & pegged hardwood grain/salt scoop resting on blade heel & wooden rest */
    F.box(0, 0, 0.47, 0.36, 0.028, 0.42, 0, F.col('acaciaHard'), 'wood');
    /* upturned flared hardwood side-cheeks & back shoulder of the scoop */
    for (const sx of [-1, 1]) {
      F.box(sx * 0.178, 0.028, 0.47, 0.028, 0.085, 0.40, 0, F.col('acaciaPale'), 'wood');
    }
    F.box(0, 0.028, 0.26, 0.38, 0.10, 0.034, 0, F.col('acaciaHard'), 'wood');
    /* carved socket spine & curved hardwood shaft rising to pegged wooden D-stirrup handle */
    F.tube([
      [0, 0.085, 0.30],
      [0, 0.135, -0.02],
      [0, 0.195, -0.34],
      [0, 0.245, -0.58]
    ], function (t) { return 0.026 - 0.006 * t; }, F.col('timberLarch'), 'wood', { seg: 10 });
    /* wooden D-yoke handle at -Z + low wooden block rest under shaft so min_y = 0 */
    for (const sx of [-1, 1]) {
      F.beam(0, 0.245, -0.56, sx * 0.075, 0.275, -0.68, 0.024, 0.024, F.col('acaciaHard'), 'wood');
    }
    F.rod(-0.085, 0.275, -0.68, 0.085, 0.275, -0.68, 0.019, F.col('cedarDark'), 'wood');
    F.box(0, 0, -0.54, 0.16, 0.028, 0.06, 0, F.col('timberLarchDark'), 'wood');
    F.box(0, 0.028, -0.54, 0.036, 0.21, 0.036, 0, F.col('timberLarchDark'), 'wood');
    F.tube([[-0.028, 0.155, -0.12], [0.028, 0.165, -0.15], [-0.028, 0.175, -0.18]], 0.009, F.col('ropeCoir'), 'rope', { seg: 6 });
    /* glistening white salt crystals inside the scoop bowl */
    F.pillow(0, 0.062, 0.48, 0.30, 0.068, 0.32, 0, F.col('saltCrystal'), 'plaster', { side: 0.2, puff: 0.55, round: 3 });
  }
});

FURN({
  key: 'solta_salt_basket', name: 'Woven palm-leaf khus salt carrier basket', culture: 'dasri', tier: 'poor', wealth: [0, 0.85], type: 'vessel', role: 'basket', job: 'salt', setting: 'both',
  rooms: ['store', 'yard', 'market', 'shop', 'kitchen', 'cottage'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['wicker', 'reed', 'rope', 'plaster', 'stone'], w: 0.64, d: 0.62, h: 0.52, variants: 1,
  build: function (F) {
    /* plaited palm-leaf khus carrier basket with reinforced base foot-ring at y = 0 */
    F.lathe(0, 0, 0, [
      [0.18, 0],
      [0.195, 0.03],
      [0.24, 0.14],
      [0.275, 0.28],
      [0.295, 0.36],
      [0.28, 0.38]
    ], 0, F.col('reed'), 'wicker', { nu: 20, flute: { n: 16, amp: 0.022 } });
    /* woven dark-palm chevron collar band just below rim */
    F.lathe(0, 0.27, 0, [[0.276, 0], [0.292, 0.06]], 0, F.col('reedDark'), 'reed', { nu: 20, lobes: { n: 12, amp: 0.018 } });
    /* braided rope-bound rim & twin arched palm-rope ear handles */
    const rim = [];
    for (let i = 0; i <= 20; i++) { const a = i * F.TAU / 20; rim.push([Math.cos(a) * 0.29, 0.375, Math.sin(a) * 0.29]); }
    F.tube(rim, 0.014, F.col('ropeCoir'), 'rope', { seg: 6 });
    for (const sx of [-1, 1]) {
      F.tube([
        [sx * 0.27, 0.36, -0.09],
        [sx * 0.305, 0.45, -0.04],
        [sx * 0.305, 0.45, 0.04],
        [sx * 0.27, 0.36, 0.09]
      ], 0.013, F.col('ropeCoir'), 'rope', { seg: 6 });
    }
    /* glistening conical heap of coarse white & blush-pink crystalline Solta salt */
    F.dome(0, 0.34, 0, 0.265, 0.15, 0, F.col('saltCrystal'), 'plaster');
    for (let k = 0; k < 7; k++) {
      const a = k * F.TAU / 7 + 0.3, rr = k === 6 ? 0 : 0.11;
      F.frustum(Math.cos(a) * rr, 0.43 + (k === 6 ? 0.03 : 0), Math.sin(a) * rr, 0.045, 0.022, 0.05, a, F.col(k % 3 === 0 ? 'halitePink' : 'haliteWhite'), 'stone', 5);
    }
  }
});

FURN({
  key: 'solta_salt_sack', name: 'Filled salt-crusted woven sack', culture: 'dasri', tier: 'poor', wealth: [0, 0.85], type: 'storage', role: 'sacks', job: 'salt', setting: 'both',
  rooms: ['store', 'yard', 'market', 'shop', 'kitchen', 'cottage'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['cloth', 'rope', 'plaster', 'stone'], w: 0.56, d: 0.52, h: 0.76, variants: 1,
  build: function (F) {
    /* heavy plump coarse-burlap salt sack slumped onto y = 0 */
    F.lathe(0, 0, 0, [
      [0.20, 0],
      [0.255, 0.12],
      [0.248, 0.32],
      [0.205, 0.52],
      [0.095, 0.63],
      [0.145, 0.74]
    ], 0, F.col('sackBurlap'), 'cloth', { nu: 18, lobes: { n: 5, amp: 0.04 } });
    /* white brine-evaporite salt crust ring around the damp bottom seam & neck */
    F.lathe(0, 0.002, 0, [[0.204, 0], [0.258, 0.08], [0.252, 0.14]], 0, F.col('saltCrystal'), 'plaster', { nu: 18, lobes: { n: 7, amp: 0.03 } });
    /* double palm-cord neck lashing + knot tails */
    for (const ty of [0.62, 0.642]) {
      const loop = [];
      for (let i = 0; i <= 14; i++) { const a = i * F.TAU / 14; loop.push([Math.cos(a) * 0.105, ty, Math.sin(a) * 0.105]); }
      F.tube(loop, 0.011, F.col('ropeCoir'), 'rope', { seg: 6 });
    }
    F.tube([[0.09, 0.63, 0.06], [0.14, 0.57, 0.12], [0.16, 0.50, 0.15]], 0.009, F.col('ropeHemp'), 'rope', { seg: 6 });
    /* white crystalline salt mound crowning the open sack cuff */
    F.dome(0, 0.69, 0, 0.11, 0.06, 0, F.col('haliteWhite'), 'stone');
  }
});

/* helper to draw one 1.10 x 0.60 x 0.68 m chevron palm-matted Solta camel-trade salt bale at (cx, y0, cz) */
function soltaMattedSaltBale(F, cx, y0, cz, keySuffix) {
  const W = 1.06, D = 0.56, H = 0.66;
  /* rounded woven palm-matting body + corner bolsters so silhouette reads as tightly wrapped matting, never a raw cube */
  F.box(cx, y0 + 0.01, cz, W, H - 0.02, D, 0, F.col('reed'), 'reed');
  F.pillow(cx, y0 + H * 0.5, cz, W + 0.02, H, D + 0.02, 0, F.col('reed'), 'reed', { side: 0.72, puff: 0.22, round: 6 });
  /* stitched end-seam glimpse of crystalline white halite inside */
  for (const sx of [-1, 1]) {
    F.box(cx + sx * (W * 0.5 + 0.006), y0 + H * 0.30, cz, 0.014, H * 0.36, D * 0.52, 0, F.col('haliteWhite'), 'stone');
  }
  /* 128 px/m plaited chevron khus palm-matting front & back decals */
  const cBs = F.css(F.col('reed')), cPl = F.css(F.col('reedPale')), cDk = F.css(F.col('reedDark')), cSt = F.css(F.col('cedarDark'));
  for (const sz of [-1, 1]) {
    F.decal(cx, y0 + 0.06, cz + sz * (D * 0.5 + 0.014), W - 0.10, H - 0.12, sz > 0 ? 0 : Math.PI, 'solta-bale-mat-' + keySuffix, function (g, pw, ph) {
      dasriPalmMatPanel(g, pw, ph, cBs, cPl, cDk, cSt);
    }, 'reed');
  }
  /* 3 transverse + 1 longitudinal heavy 3-ply palm-fibre rope lashings + corner carrying toggles */
  for (const lx of [-0.34, 0, 0.34]) {
    const pts = [
      [cx + lx, y0 + 0.012, cz - D * 0.5 - 0.012],
      [cx + lx, y0 + H + 0.010, cz - D * 0.5 - 0.008],
      [cx + lx, y0 + H + 0.014, cz],
      [cx + lx, y0 + H + 0.010, cz + D * 0.5 + 0.008],
      [cx + lx, y0 + 0.012, cz + D * 0.5 + 0.012],
      [cx + lx, y0 + 0.012, cz - D * 0.5 - 0.012]
    ];
    F.tube(pts, 0.013, F.col('ropeCoir'), 'rope', { seg: 6 });
  }
  const longPts = [
    [cx - W * 0.5 - 0.012, y0 + H * 0.5, cz - D * 0.5 - 0.014],
    [cx + W * 0.5 + 0.012, y0 + H * 0.5, cz - D * 0.5 - 0.014],
    [cx + W * 0.5 + 0.012, y0 + H * 0.5, cz + D * 0.5 + 0.014],
    [cx - W * 0.5 - 0.012, y0 + H * 0.5, cz + D * 0.5 + 0.014],
    [cx - W * 0.5 - 0.012, y0 + H * 0.5, cz - D * 0.5 - 0.014]
  ];
  F.tube(longPts, 0.013, F.col('ropeHemp'), 'rope', { seg: 6 });
}

FURN({
  key: 'solta_salt_bale_matted', name: 'Palm-matted camel-trade salt bale', culture: 'dasri', tier: 'common', type: 'storage', role: 'store', job: 'salt', setting: 'both',
  rooms: ['store', 'yard', 'market', 'shop', 'stable'], anchor: 'floor', clearance: { front: 0.45 },
  materials: ['reed', 'rope', 'stone', 'timber'], w: 1.10, d: 0.60, h: 0.70, variants: 1,
  build: function (F) {
    /* exact 1.10 x 0.60 x 0.70 m footprint matching so_works.gd Loading Yard bales */
    soltaMattedSaltBale(F, 0, 0, 0, 'single');
    /* carved acacia camel-driver's toggle peg tucked under the central top rope */
    F.lathe(0.08, 0.675, 0.02, [[0.016, 0], [0.012, 0.02]], 0, F.col('acaciaHard'), 'wood', { nu: 8 });
    F.rod(-0.08, 0.682, 0.06, 0.10, 0.682, -0.05, 0.014, F.col('acaciaHard'), 'wood');
  }
});

FURN({
  key: 'solta_salt_bale_stack', name: 'Three-tier yard pallet of matted salt bales', culture: 'dasri', tier: 'common', type: 'stack', role: 'store', job: 'salt', setting: 'both',
  rooms: ['store', 'yard', 'market', 'dock'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'reed', 'rope', 'stone'], w: 2.36, d: 1.38, h: 2.14, variants: 1,
  build: function (F) {
    /* salt-bleached palm-timber yard dunnage pallet keeping the 3-high stack dry at y = 0 */
    for (const sz of [-0.52, 0, 0.52]) F.box(0, 0, sz, 2.30, 0.07, 0.10, 0, F.col('timberLarchDark'), 'wood');
    for (let i = 0; i < 6; i++) F.box(-1.02 + i * 0.408, 0.07, 0, 0.28, 0.03, 1.30, 0, F.col('timberLarch'), 'plank');
    /* Tier 1: 4 matted bales (2 x 2) */
    for (const sx of [-0.57, 0.57]) for (const sz of [-0.33, 0.33]) {
      soltaMattedSaltBale(F, sx, 0.10, sz, 'stack');
    }
    /* Tier 2: 3 matted bales (2 back/front staggered + 1 centred) */
    for (const sx of [-0.56, 0.56]) soltaMattedSaltBale(F, sx, 0.77, -0.28, 'stack');
    soltaMattedSaltBale(F, 0, 0.77, 0.32, 'stack');
    /* Tier 3: 2 crowning matted bales */
    soltaMattedSaltBale(F, -0.32, 1.44, -0.02, 'stack');
    soltaMattedSaltBale(F, 0.52, 1.44, -0.22, 'stack');
  }
});

FURN({
  key: 'solta_salt_rick_cover', name: 'Stone-weighted palm-thatch salt rick cap', culture: 'dasri', tier: 'common', type: 'shelter', job: 'salt', setting: 'outdoor',
  rooms: ['yard', 'store'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['plaster', 'thatch', 'reed', 'rope', 'stone'], w: 2.84, d: 2.84, h: 1.72, variants: 1,
  build: function (F) {
    /* raked white salt-rick cone base skirt visible beneath the weather-cap eaves at y = 0 */
    F.lathe(0, 0, 0, [[1.26, 0], [1.18, 0.22], [0.92, 0.58], [0.40, 1.18]], 0, F.col('saltCrystal'), 'plaster', { nu: 22, lobes: { n: 9, amp: 0.025 } });
    /* three overlapping conical courses of woven palm-matting & reed thatch (~2.8 m span) */
    F.lathe(0, 0.22, 0, [[1.36, 0], [1.12, 0.32], [0.84, 0.68]], 0, F.col('reed'), 'thatch', { nu: 22, flute: { n: 18, amp: 0.025 } });
    F.lathe(0, 0.62, 0, [[1.02, 0], [0.72, 0.38], [0.42, 0.72]], 0, F.col('reedPale'), 'reed', { nu: 20, flute: { n: 16, amp: 0.025 } });
    F.lathe(0, 1.12, 0, [[0.58, 0], [0.24, 0.36], [0.06, 0.50]], 0, F.col('reedDark'), 'thatch', { nu: 18 });
    /* bound palm-fibre crown topknot */
    F.lathe(0, 1.54, 0, [[0.11, 0], [0.13, 0.08], [0.07, 0.16]], 0, F.col('ropeCoir'), 'rope', { nu: 14 });
    /* circumferential eave-rope hoop & 8 radial rope-slung rough halite anchor stones */
    const eaveLoop = [];
    for (let i = 0; i <= 24; i++) { const a = i * F.TAU / 24; eaveLoop.push([Math.cos(a) * 1.24, 0.36, Math.sin(a) * 1.24]); }
    F.tube(eaveLoop, 0.014, F.col('ropeCoir'), 'rope', { seg: 6 });
    for (let k = 0; k < 8; k++) {
      const a = k * F.TAU / 8 + 0.2, c = Math.cos(a), s = Math.sin(a);
      F.tube([
        [c * 0.20, 1.48, s * 0.20],
        [c * 0.88, 0.82, s * 0.88],
        [c * 1.25, 0.36, s * 1.25],
        [c * 1.33, 0.14, s * 1.33]
      ], 0.011, F.col('ropeCoir'), 'rope', { seg: 6 });
      F.frustum(c * 1.33, 0.02, s * 1.33, 0.085, 0.065, 0.14, a, F.col(k % 2 ? 'halitePink' : 'haliteWhite'), 'stone', 5);
    }
  }
});

FURN({
  key: 'solta_pond_sluice_gate', name: 'Salt-bleached timber pond-bund sluice gate', culture: 'dasri', tier: 'common', type: 'workstation', job: 'salt', setting: 'outdoor',
  rooms: ['yard'], anchor: 'floor', clearance: { front: 0.6, back: 0.6 },
  materials: ['timber', 'plaster', 'rope'], w: 1.42, d: 0.96, h: 1.48, variants: 1,
  build: function (F) {
    /* zero ferrous iron: heavy salt-bleached timber flume floor & bund wing-planks (fits 2.4 m bund crests) */
    F.box(0, 0, 0, 1.38, 0.09, 0.92, 0, F.col('timberLarchDark'), 'plank');
    /* white brine salt-crust tide-line on lower sill & side cheeks */
    F.box(0, 0.09, 0, 1.04, 0.025, 0.88, 0, F.col('saltCrystal'), 'plaster');
    for (const sx of [-1, 1]) {
      /* grooved vertical sluice cheek-posts & flared bund retaining wing-boards */
      F.box(sx * 0.44, 0.09, -0.06, 0.09, 1.18, 0.08, 0, F.col('timberLarch'), 'wood');
      F.box(sx * 0.44, 0.09, 0.06, 0.09, 1.18, 0.08, 0, F.col('timberLarch'), 'wood');
      F.box(sx * 0.455, 0.09, 0, 0.05, 0.24, 0.22, 0, F.col('saltCrystal'), 'plaster');
      F.box(sx * 0.59, 0.09, 0, 0.22, 0.68, 0.06, 0, F.col('timberLarchDark'), 'plank');
      /* mortised diagonal knee-braces fore and aft */
      F.beam(sx * 0.44, 0.78, 0.08, sx * 0.44, 0.09, 0.41, 0.065, 0.065, F.col('timberLarchDark'), 'wood');
      F.beam(sx * 0.44, 0.78, -0.08, sx * 0.44, 0.09, -0.41, 0.065, 0.065, F.col('timberLarchDark'), 'wood');
    }
    /* mortised top cross-head cap beam with guide slot & wooden locking pin */
    F.box(0, 1.24, 0, 1.12, 0.09, 0.22, 0, F.col('acaciaHard'), 'wood');
    /* removable horizontal plank weir gate seated in the side grooves */
    for (let p = 0; p < 4; p++) {
      F.box(0, 0.16 + p * 0.175, 0, 0.84, 0.165, 0.045, 0, F.col(p % 2 ? 'acaciaHard' : 'timberLarch'), 'plank');
    }
    F.box(0, 0.16, 0.025, 0.82, 0.12, 0.015, 0, F.col('saltCrystal'), 'plaster');
    /* vertical hardwood lift-stem with peg-holes, T-bar handle & lanyard pin */
    F.box(0, 0.18, 0, 0.075, 1.24, 0.075, 0, F.col('acaciaHard'), 'wood');
    F.rod(-0.24, 1.43, 0, 0.24, 1.43, 0, 0.026, F.col('cedarDark'), 'wood');
    for (const sx of [-0.24, 0.24]) F.ball(sx, 1.43, 0, 0.030, F.col('acaciaPale'), 'wood');
    F.rod(0, 1.345, -0.14, 0, 1.345, 0.15, 0.016, F.col('cedarDark'), 'wood');
    F.tube([[0.02, 1.345, 0.15], [0.14, 1.26, 0.16], [0.18, 1.28, 0.11]], 0.008, F.col('ropeCoir'), 'rope', { seg: 6 });
  }
});

FURN({
  key: 'solta_halite_block_rough', name: 'Rough-split banded rock-salt quarry block', culture: 'dasri', tier: 'poor', wealth: [0, 0.85], type: 'supply', job: 'quarrying', setting: 'both',
  rooms: ['yard', 'store', 'workshop', 'market'], anchor: 'floor', clearance: { front: 0.35 },
  materials: ['stone', 'plaster', 'timber'], w: 0.94, d: 0.84, h: 0.62, variants: 1,
  build: function (F) {
    /* stepped cubic cleavage mass of banded pink-and-white crystalline rock salt resting at y = 0 */
    F.frustum(-0.04, 0, 0, 0.36, 0.33, 0.24, 0.06, F.col('haliteWhite'), 'stone', 4);
    F.frustum(-0.02, 0.22, -0.01, 0.32, 0.28, 0.20, 0.04, F.col('halitePink'), 'stone', 4);
    /* warm ochre evaporite mineral bed seam & stepped upper cubic halite cleavage terraces */
    F.box(-0.03, 0.19, 0, 0.66, 0.045, 0.56, 0.05, F.col('ashlarBuff'), 'stone');
    F.box(-0.10, 0.40, -0.04, 0.44, 0.16, 0.38, 0.04, F.col('saltCrystal'), 'plaster');
    F.box(0.14, 0.38, 0.08, 0.28, 0.13, 0.26, -0.06, F.col('saltBlush'), 'stone');
    F.box(-0.14, 0.54, -0.05, 0.24, 0.075, 0.22, 0.08, F.col('haliteWhite'), 'stone');
    /* crystalline halite druse cluster & quarryman's hardwood splitting mallet at the foot */
    for (let c = 0; c < 5; c++) {
      const a = c * F.TAU / 5 + 0.3;
      F.frustum(-0.10 + Math.cos(a) * 0.09, 0.54, -0.04 + Math.sin(a) * 0.08, 0.042, 0.022, 0.075, a, F.col(c % 2 ? 'halitePink' : 'saltCrystal'), c % 2 ? 'stone' : 'plaster', 4);
    }
    for (let w = 0; w < 4; w++) {
      F.box(-0.22 + w * 0.14, 0.23, 0.27, 0.045, 0.035, 0.03, 0.05, F.col('brickRed'), 'stone');
    }
    F.frustum(0.34, 0, 0.21, 0.10, 0.07, 0.13, 0.4, F.col('halitePink'), 'stone', 4);
    F.frustum(-0.34, 0, 0.22, 0.085, 0.055, 0.10, -0.3, F.col('haliteWhite'), 'stone', 4);
    F.lathe(0.26, 0, -0.26, [[0.055, 0], [0.062, 0.08], [0.055, 0.16]], 0, F.col('acaciaHard'), 'wood', { nu: 12 });
    F.rod(0.26, 0.08, -0.26, -0.04, 0.05, -0.34, 0.016, F.col('timberLarch'), 'wood');
  }
});

FURN({
  key: 'solta_halite_block_squared', name: 'Dressed squared halite ashlar pallet', culture: 'dasri', tier: 'common', type: 'stack', role: 'store', job: 'salt', setting: 'both',
  rooms: ['store', 'yard', 'market', 'shop', 'dock'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['timber', 'stone', 'reed', 'rope'], w: 1.24, d: 0.88, h: 0.76, variants: 1,
  build: function (F) {
    /* seasoned acacia warehouse dunnage skids at y = 0 */
    for (const sz of [-0.30, 0.30]) F.box(0, 0, sz, 1.18, 0.07, 0.10, 0, F.col('acaciaHard'), 'wood');
    F.box(0, 0.07, 0, 1.14, 0.02, 0.76, 0, F.col('reed'), 'reed');
    /* Course 1: 4 dressed squared halite ashlar blocks */
    for (const sx of [-0.28, 0.28]) for (const sz of [-0.19, 0.19]) {
      F.box(sx, 0.09, sz, 0.52, 0.20, 0.34, 0, F.col((sx > 0) !== (sz > 0) ? 'halitePink' : 'haliteWhite'), 'stone');
    }
    F.box(0, 0.29, 0, 1.10, 0.018, 0.72, 0, F.col('reedPale'), 'reed');
    /* Course 2: 3 cross-laid dressed halite slabs */
    for (let i = 0; i < 3; i++) {
      const bx = -0.36 + i * 0.36;
      F.box(bx, 0.308, 0, 0.33, 0.20, 0.68, 0, F.col(i === 1 ? 'saltBlush' : 'haliteWhite'), 'stone');
    }
    F.box(0, 0.508, 0, 0.96, 0.016, 0.64, 0, F.col('reed'), 'reed');
    /* Course 3: 2 crowning halite ashlar blocks + twin palm-fibre binding cords */
    for (const sx of [-0.24, 0.24]) {
      F.box(sx, 0.524, 0, 0.44, 0.20, 0.56, 0, F.col(sx < 0 ? 'halitePink' : 'haliteWhite'), 'stone');
    }
    for (const lx of [-0.26, 0.26]) {
      F.tube([
        [lx, 0.07, -0.39], [lx, 0.735, -0.29], [lx, 0.74, 0.29], [lx, 0.07, 0.39]
      ], 0.012, F.col('ropeCoir'), 'rope', { seg: 6 });
    }
  }
});

FURN({
  key: 'solta_halite_drag_sledge', name: 'Hardwood quarry drag-sledge with halite blocks', culture: 'dasri', tier: 'common', type: 'workstation', job: 'quarrying', setting: 'outdoor',
  rooms: ['yard', 'store', 'workshop'], anchor: 'floor', clearance: { front: 0.7, back: 0.5 },
  materials: ['timber', 'stone', 'reed', 'rope'], w: 0.96, d: 1.64, h: 0.74, variants: 1,
  build: function (F) {
    /* heavy seasoned acacia quarry drag-sledge (~1.6 x 0.95 m) with upturned prow runners & zero iron */
    for (const sx of [-0.36, 0.36]) {
      /* flat runner sole resting on y = 0 + upturned curved horn prow at +Z */
      F.box(sx, 0, -0.18, 0.09, 0.11, 1.12, 0, F.col('acaciaHard'), 'wood');
      F.tube([
        [sx, 0.055, 0.36],
        [sx, 0.10, 0.50],
        [sx, 0.19, 0.61],
        [sx, 0.29, 0.67]
      ], 0.044, F.col('acaciaHard'), 'wood', { seg: 8 });
      /* side stake standards mortised into runner top */
      for (const sz of [-0.54, 0.14]) {
        F.lathe(sx, 0.11, sz, [[0.026, 0], [0.022, 0.42], [0.018, 0.48]], 0, F.col('cedarDark'), 'wood', { nu: 8 });
      }
    }
    /* four mortised cross-bunks with projecting wooden tenon pegs & deck slats */
    for (const bz of [-0.62, -0.24, 0.14, 0.48]) {
      const by = bz > 0.35 ? 0.12 : 0.11;
      F.box(0, by, bz, 0.88, 0.065, 0.10, 0, F.col('timberLarchDark'), 'wood');
    }
    for (const sx of [-0.20, 0, 0.20]) F.box(sx, 0.175, -0.18, 0.13, 0.025, 0.96, 0, F.col('timberLarch'), 'plank');
    F.box(0, 0.20, -0.18, 0.62, 0.018, 0.88, 0, F.col('reed'), 'reed');
    /* three dressed squared pink & white halite quarry blocks cross-lashed on the sledge bed */
    F.box(0, 0.218, -0.38, 0.58, 0.24, 0.38, 0, F.col('haliteWhite'), 'stone');
    F.box(0, 0.218, 0.04, 0.58, 0.24, 0.38, 0, F.col('halitePink'), 'stone');
    F.box(0, 0.458, -0.17, 0.52, 0.22, 0.44, 0.02, F.col('saltBlush'), 'stone');
    for (const lz of [-0.36, 0.02]) {
      F.tube([
        [-0.36, 0.14, lz], [-0.30, 0.47, lz], [0, 0.69, -0.17], [0.30, 0.47, lz], [0.36, 0.14, lz]
      ], 0.012, F.col('ropeCoir'), 'rope', { seg: 6 });
    }
    /* heavy braided haul-rope bridle looped from prow cross-bar onto ground in front (+Z) */
    F.rod(-0.38, 0.27, 0.65, 0.38, 0.27, 0.65, 0.024, F.col('cedarDark'), 'wood');
    F.tube([
      [-0.30, 0.27, 0.65],
      [-0.22, 0.11, 0.74],
      [0, 0.022, 0.79],
      [0.22, 0.11, 0.74],
      [0.30, 0.27, 0.65]
    ], 0.016, F.col('ropeCoir'), 'rope', { seg: 8 });
  }
});

FURN({
  key: 'solta_salt_beam_scale', name: 'Train of Jabal loading-yard salt balance scale', culture: 'dasri', tier: 'common', type: 'workstation', job: 'salt', setting: 'both',
  rooms: ['yard', 'store', 'market', 'shop', 'dock'], anchor: 'floor', clearance: { front: 0.9, back: 0.7 },
  materials: ['stone', 'timber', 'bronze', 'reed', 'rope', 'plaster'], w: 1.84, d: 1.04, h: 2.12, variants: 1,
  build: function (F) {
    /* twin dressed sandstone sill pads at y = 0 & tall mortised acacia A-frame standards (2.12 m high) */
    for (const sx of [-0.76, 0.76]) {
      F.box(sx, 0, 0, 0.24, 0.12, 0.88, 0, F.col('ashlarBuff'), 'stone');
      F.beam(sx, 0.12, -0.34, sx, 1.98, -0.04, 0.085, 0.085, F.col('acaciaHard'), 'wood');
      F.beam(sx, 0.12, 0.34, sx, 1.98, 0.04, 0.085, 0.085, F.col('acaciaHard'), 'wood');
      F.box(sx, 0.72, 0, 0.07, 0.07, 0.52, 0, F.col('cedarDark'), 'wood');
      F.box(sx, 1.48, 0, 0.07, 0.07, 0.28, 0, F.col('cedarDark'), 'wood');
    }
    /* carved head-lintel with white-juss & crimson chevron tally frieze */
    F.box(0, 1.96, 0, 1.76, 0.13, 0.18, 0, F.col('cedarDark'), 'wood');
    F.box(0, 2.09, 0, 1.80, 0.03, 0.22, 0, F.col('acaciaPale'), 'wood');
    const qW = F.css(F.col('qadadWhite')), brk = F.css(F.col('brickRed')), juss = F.css(F.col('jussWarm'));
    F.decal(0, 1.975, 0.094, 1.36, 0.10, 0, 'solta-beam-scale-frieze', function (g, W, H) {
      g.fillStyle = qW; g.fillRect(0, 0, W, H);
      dasriChevronBand(g, W, H, H * 0.14, H * 0.72, juss, brk);
    }, 'plaster');
    /* central bronze shears bracket, plumb-pointer needle & symmetric balance beam */
    F.box(0, 1.66, 0, 0.09, 0.31, 0.12, 0, F.col('brassHammered'), 'bronze');
    F.cone(0, 1.73, 0.065, 0.022, 0.18, 0, F.col('copperEwer'), 'bronze');
    F.beam(-0.62, 1.70, 0, 0.62, 1.73, 0, 0.06, 0.06, F.col('acaciaHard'), 'wood');
    for (const ex of [-0.60, 0, 0.60]) {
      F.box(ex, 1.675 + (ex > 0 ? 0.015 : ex < 0 ? -0.015 : 0), 0, 0.065, 0.08, 0.08, 0, F.col('brassHammered'), 'bronze');
    }
    /* Left (-X): 4-rope suspended timber cradle holding a chevron palm-matted salt bale */
    const lx = -0.48;
    for (const cx of [-0.24, 0.24]) for (const cz of [-0.36, 0.36]) {
      F.tube([[lx, 1.68, 0], [lx + cx, 0.46, cz]], 0.009, F.col('ropeCoir'), 'rope', { seg: 5 });
    }
    F.box(lx, 0.42, 0, 0.56, 0.045, 0.84, 0, F.col('timberLarchDark'), 'plank');
    F.pillow(lx, 0.69, 0, 0.50, 0.48, 0.78, 0, F.col('reed'), 'reed', { side: 0.70, puff: 0.22, round: 6 });
    const cBs = F.css(F.col('reed')), cPl = F.css(F.col('reedPale')), cDk = F.css(F.col('reedDark')), cSt = F.css(F.col('cedarDark'));
    F.decal(lx, 0.50, 0.398, 0.42, 0.38, 0, 'solta-scale-bale-front', function (g, W, H) {
      dasriPalmMatPanel(g, W, H, cBs, cPl, cDk, cSt);
    }, 'reed');
    for (const sz of [-0.22, 0.22]) {
      F.tube([
        [lx - 0.26, 0.46, sz], [lx - 0.25, 0.94, sz], [lx + 0.25, 0.94, sz], [lx + 0.26, 0.46, sz]
      ], 0.011, F.col('ropeCoir'), 'rope', { seg: 6 });
    }
    /* Right (+X): 4-rope suspended bronze-rimmed pan with carved basalt & bronze talent weights + spare weights below */
    const rx = 0.54;
    for (let k = 0; k < 4; k++) {
      const a = k * F.TAU / 4 + Math.PI / 4;
      F.tube([[rx, 1.71, 0], [rx + Math.cos(a) * 0.23, 0.62, Math.sin(a) * 0.23]], 0.008, F.col('ropeHemp'), 'rope', { seg: 5 });
    }
    F.lathe(rx, 0.58, 0, [[0.24, 0], [0.26, 0.03], [0.25, 0.055]], 0, F.col('brassHammered'), 'bronze', { nu: 18 });
    /* heavy carved basalt & bronze talent weights on the pan + spare weights on right sill */
    F.lathe(rx - 0.06, 0.61, -0.04, [[0.095, 0], [0.105, 0.11], [0.075, 0.18], [0.04, 0.20]], 0, F.col('basaltDark'), 'stone', { nu: 14 });
    F.tube([[rx - 0.09, 0.80, -0.04], [rx - 0.06, 0.84, -0.04], [rx - 0.03, 0.80, -0.04]], 0.008, F.col('brassHammered'), 'bronze', { seg: 6 });
    F.lathe(rx + 0.09, 0.61, 0.06, [[0.065, 0], [0.072, 0.09], [0.048, 0.14]], 0, F.col('copperEwer'), 'bronze', { nu: 12 });
    F.lathe(0.52, 0.0, 0.26, [[0.10, 0], [0.11, 0.13], [0.08, 0.20]], 0, F.col('basaltDark'), 'stone', { nu: 14 });
  }
});

FURN({
  key: 'solta_gypsum_brush_stack', name: 'Tied desert tamarisk kiln-brush stack', culture: 'dasri', tier: 'poor', wealth: [0, 0.85], type: 'stack', job: 'pottery', setting: 'outdoor',
  rooms: ['yard', 'workshop', 'store'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['stone', 'bark', 'timber', 'rope'], w: 1.56, d: 1.06, h: 1.08, variants: 1,
  build: function (F) {
    /* rough stone ground-skids at y = 0 keeping dry kiln brushwood clear of damp pan clay */
    for (const sx of [-0.46, 0.46]) F.box(sx, 0, 0, 0.14, 0.08, 0.88, 0, F.col('ashlarBuff'), 'stone');
    /* helper for one corded faggot bundle of gnarled tamarisk stems & dry desert scrub */
    function faggot(cx, cy, cz, rB) {
      F.rod(-0.66 + cx, cy, cz, 0.66 + cx, cy, cz, rB * 0.72, F.col('tamariskBark'), 'bark');
      for (let k = 0; k < 7; k++) {
        const a = k * F.TAU / 7 + cy * 3.1;
        const oy = Math.sin(a) * rB * 0.68, oz = Math.cos(a) * rB * 0.68;
        const tipSpread = (k % 2 ? 0.035 : -0.025);
        F.rod(-0.70 + cx, cy + oy, cz + oz, 0.70 + cx, cy + oy + tipSpread, cz + oz - tipSpread, 0.024, F.col(k % 2 ? 'scrubDry' : 'tamariskBark'), k % 2 ? 'wood' : 'bark');
      }
      for (const lx of [-0.34, 0.34]) {
        const tie = [];
        for (let i = 0; i <= 12; i++) { const a = i * F.TAU / 12; tie.push([cx + lx, cy + Math.sin(a) * rB * 0.96, cz + Math.cos(a) * rB * 0.96]); }
        F.tube(tie, 0.011, F.col('ropeCoir'), 'rope', { seg: 6 });
      }
    }
    /* pyramid of 6 corded tamarisk brushwood faggots (3 base, 2 mid, 1 crown) */
    for (const bz of [-0.28, 0, 0.28]) faggot(0, 0.22, bz, 0.14);
    for (const bz of [-0.15, 0.15]) faggot(0.02, 0.47, bz, 0.14);
    faggot(-0.02, 0.72, 0, 0.135);
    /* two-pronged wooden kiln-feeding fork leaning against the front of the brush stack */
    F.rod(0.42, 0.02, 0.46, 0.18, 1.04, 0.10, 0.018, F.col('acaciaHard'), 'wood');
    for (const sx of [-0.07, 0.07]) {
      F.tube([
        [0.37, 0.22, 0.39],
        [0.39 + sx, 0.11, 0.43],
        [0.41 + sx * 1.2, 0.02, 0.48]
      ], 0.011, F.col('acaciaPale'), 'wood', { seg: 6 });
    }
  }
});

FURN({
  key: 'solta_gypsum_plaster_sacks', name: 'Calcined white juss gypsum plaster sacks', culture: 'dasri', tier: 'common', type: 'storage', role: 'sacks', job: 'masonry', setting: 'both',
  rooms: ['workshop', 'store', 'yard', 'market', 'shop'], anchor: 'floor', clearance: { front: 0.45 },
  materials: ['timber', 'plaster', 'cloth', 'rope'], w: 1.12, d: 0.86, h: 0.82, variants: 1,
  build: function (F) {
    /* chalk-dusted plank floor board at y = 0 keeping calcined juss plaster dry */
    F.box(0, 0, 0, 1.04, 0.05, 0.78, 0, F.col('timberLarchDark'), 'plank');
    F.box(0.04, 0.05, 0.06, 0.88, 0.012, 0.62, 0, F.col('jussChalk'), 'plaster');
    /* two tall tied chalk-dusted burlap sacks standing at the back */
    for (const [sx, sz, sh, col] of [[-0.26, -0.14, 0.75, 'sackPale'], [0.22, -0.16, 0.71, 'jussWarm']]) {
      F.lathe(sx, 0.05, sz, [
        [0.19, 0], [0.23, 0.14], [0.22, 0.36], [0.17, 0.54], [0.08, 0.64], [0.12, sh]
      ], 0, F.col(col), 'cloth', { nu: 18, lobes: { n: 5, amp: 0.03 } });
      F.lathe(sx, 0.24, sz, [[0.226, 0], [0.215, 0.12]], 0, F.col('jussChalk'), 'plaster', { nu: 18 });
      const tie = [];
      for (let i = 0; i <= 12; i++) { const a = i * F.TAU / 12; tie.push([sx + Math.cos(a) * 0.09, 0.69, sz + Math.sin(a) * 0.09]); }
      F.tube(tie, 0.010, F.col('ropeHemp'), 'rope', { seg: 6 });
    }
    /* leaning tied sack front-left */
    F.pillow(-0.24, 0.22, 0.19, 0.42, 0.30, 0.34, 0.22, F.col('sackPale'), 'cloth', { side: 0.45, puff: 0.45, round: 4 });
    /* open rolled-cuff sack front-right brimming with pure chalk-white calcined juss gypsum powder + wooden scoop */
    F.lathe(0.24, 0.05, 0.17, [
      [0.18, 0], [0.22, 0.12], [0.215, 0.28], [0.235, 0.36], [0.21, 0.42]
    ], 0, F.col('sackBurlap'), 'cloth', { nu: 18 });
    F.dome(0.24, 0.39, 0.17, 0.195, 0.11, 0, F.col('qadadWhite'), 'plaster');
    F.beam(0.26, 0.48, 0.16, 0.36, 0.56, 0.24, 0.065, 0.025, F.col('acaciaHard'), 'wood');
  }
});

FURN({
  key: 'solta_gypsum_crushing_stone', name: 'Circular stone madar gypsum crushing mill', culture: 'dasri', tier: 'common', type: 'workstation', job: 'masonry', setting: 'both',
  rooms: ['workshop', 'yard'], anchor: 'floor', clearance: { front: 0.8, back: 0.8, left: 0.8, right: 0.8 },
  materials: ['stone', 'plaster', 'timber', 'rope'], w: 1.96, d: 1.96, h: 1.28, variants: 1,
  build: function (F) {
    /* circular dressed sandstone & basalt madar crushing pan (r = 0.88 m) resting on y = 0 */
    F.lathe(0, 0, 0, [
      [0.88, 0], [0.90, 0.14], [0.87, 0.36], [0.76, 0.38], [0.74, 0.24], [0.24, 0.24], [0.24, 0.46], [0.16, 0.48]
    ], 0, F.col('ashlarBuff'), 'stone', { nu: 24 });
    /* bed of calcined white baked gypsum lumps & crushed juss powder inside the annular trough */
    F.lathe(0, 0.235, 0, [[0.75, 0], [0.74, 0.045], [0.25, 0.05], [0.24, 0]], 0, F.col('qadadWhite'), 'plaster', { nu: 24 });
    for (let k = 0; k < 9; k++) {
      const a = k * F.TAU / 9 + 0.4, rr = 0.44 + (k % 3) * 0.09;
      F.frustum(Math.cos(a) * rr, 0.27, Math.sin(a) * rr, 0.055, 0.035, 0.055, a, F.col(k % 2 ? 'jussWarm' : 'qadadWhite'), 'plaster', 5);
    }
    /* central turned acacia king-post & mortised swivel collar */
    F.lathe(0, 0.46, 0, [[0.095, 0], [0.075, 0.22], [0.092, 0.34], [0.070, 0.68], [0.088, 0.76], [0.05, 0.80]], 0, F.col('acaciaHard'), 'wood', { nu: 14 });
    /* heavy vertical vesicular-basalt edge-runner millstone (R = 0.43 m) rolling in the trough at x = 0.48 */
    F.rod(0.36, 0.70, 0, 0.60, 0.70, 0, 0.43, F.col('basaltDark'), 'stone');
    F.rod(0.345, 0.70, 0, 0.615, 0.70, 0, 0.15, F.col('ashlarBuff'), 'stone');
    /* horizontal hardwood sweep-beam passing through the king-post & wheel axle out to harness loop */
    F.rod(-0.32, 0.70, 0, 0.94, 0.70, 0, 0.038, F.col('cedarDark'), 'wood');
    F.box(0, 0.64, 0, 0.20, 0.13, 0.16, 0, F.col('cedarDark'), 'wood');
    F.tube([[0.88, 0.70, -0.05], [0.96, 0.64, 0], [0.88, 0.70, 0.05]], 0.013, F.col('ropeCoir'), 'rope', { seg: 6 });
  }
});

FURN({
  key: 'solta_salt_handcart', name: 'Two-wheeled spoked wooden salt-yard handcart', culture: 'dasri', tier: 'common', type: 'workstation', job: 'salt', setting: 'outdoor',
  rooms: ['yard', 'market', 'store', 'dock'], anchor: 'floor', clearance: { front: 0.7, back: 0.5 },
  materials: ['timber', 'bronze', 'plaster', 'rope'], w: 1.12, d: 1.86, h: 0.98, variants: 1,
  build: function (F) {
    /* zero ferrous iron: twin 8-spoked hardwood wheels (R = 0.40 m, touching y = 0) with bronze hub bands */
    const wy = 0.40, wz = -0.18, R = 0.37;
    F.rod(-0.53, wy, wz, 0.53, wy, wz, 0.032, F.col('acaciaHard'), 'wood');
    for (const sx of [-0.47, 0.47]) {
      const rim = [];
      for (let i = 0; i <= 16; i++) {
        const a = i * F.TAU / 16;
        rim.push([sx, wy + Math.sin(a) * R, wz + Math.cos(a) * R]);
      }
      F.tube(rim, 0.030, F.col('acaciaHard'), 'wood', { seg: 8 });
      for (let k = 0; k < 4; k++) {
        const a = k * Math.PI / 4, rSp = R - 0.015;
        F.beam(sx, wy - Math.sin(a) * rSp, wz - Math.cos(a) * rSp, sx, wy + Math.sin(a) * rSp, wz + Math.cos(a) * rSp, 0.026, 0.026, F.col('timberLarch'), 'wood');
      }
      F.rod(sx - 0.05, wy, wz, sx + 0.05, wy, wz, 0.068, F.col('cedarDark'), 'wood');
      F.rod(sx - 0.055, wy, wz, sx - 0.035, wy, wz, 0.072, F.col('brassHammered'), 'bronze');
      F.rod(sx + 0.035, wy, wz, sx + 0.055, wy, wz, 0.072, F.col('brassHammered'), 'bronze');
    }
    /* flared planked salt-box bed & mortised corner standards */
    F.box(0, 0.42, -0.18, 0.78, 0.05, 1.06, 0, F.col('timberLarchDark'), 'plank');
    for (const sx of [-0.38, 0.38]) {
      F.box(sx, 0.47, -0.18, 0.04, 0.30, 1.06, 0, F.col('timberLarch'), 'plank');
      for (const sz of [-0.66, -0.18, 0.30]) F.box(sx * 1.03, 0.43, sz, 0.05, 0.36, 0.05, 0, F.col('acaciaHard'), 'wood');
    }
    for (const sz of [-0.69, 0.33]) F.box(0, 0.47, sz, 0.78, 0.28, 0.04, 0, F.col('timberLarch'), 'plank');
    /* twin curved pull-shafts extending to +Z cross-handle + front prop-legs resting on y = 0 */
    for (const sx of [-0.34, 0.34]) {
      F.tube([
        [sx, 0.44, 0.30],
        [sx * 0.92, 0.48, 0.60],
        [sx * 0.84, 0.56, 0.88]
      ], 0.026, F.col('acaciaHard'), 'wood', { seg: 8 });
      F.beam(sx * 0.94, 0.46, 0.52, sx * 0.94, 0, 0.56, 0.042, 0.042, F.col('acaciaHard'), 'wood');
    }
    F.rod(-0.32, 0.56, 0.88, 0.32, 0.56, 0.88, 0.022, F.col('cedarDark'), 'wood');
    F.tube([[-0.06, 0.56, 0.88], [0, 0.50, 0.91], [0.06, 0.56, 0.88]], 0.010, F.col('ropeCoir'), 'rope', { seg: 6 });
    /* glistening white salt crystal mound heaped inside the barrow + wooden scoop */
    F.pillow(0, 0.74, -0.18, 0.68, 0.28, 0.94, 0, F.col('saltCrystal'), 'plaster', { side: 0.35, puff: 0.65, round: 4 });
    F.dome(-0.04, 0.84, -0.20, 0.26, 0.12, 0, F.col('haliteWhite'), 'plaster');
    F.beam(0.14, 0.88, -0.02, 0.28, 0.95, 0.18, 0.09, 0.03, F.col('acaciaHard'), 'wood');
  }
});

FURN({
  key: 'solta_donkey_salt_panniers', name: 'Twin woven palm-matting donkey salt panniers', culture: 'dasri', tier: 'poor', wealth: [0, 0.85], type: 'storage', role: 'basket', job: 'salt', setting: 'both',
  rooms: ['stable', 'store', 'yard', 'market', 'cottage'], anchor: 'floor', clearance: { front: 0.45 },
  materials: ['wicker', 'reed', 'timber', 'cloth', 'rope', 'plaster'], w: 1.06, d: 0.64, h: 0.68, variants: 1,
  build: function (F) {
    /* central stuffed goat-hair saddle pad & arched acacia pack-yoke bridging the twin panniers */
    F.pillow(0, 0.46, 0, 0.40, 0.10, 0.52, 0, F.col('woolDun'), 'cloth', { side: 0.45, puff: 0.45, round: 4 });
    for (const sz of [-0.18, 0.18]) {
      F.tube([
        [-0.22, 0.44, sz], [-0.10, 0.61, sz], [0, 0.65, sz], [0.10, 0.61, sz], [0.22, 0.44, sz]
      ], 0.022, F.col('acaciaHard'), 'wood', { seg: 8 });
    }
    F.rod(0, 0.65, -0.22, 0, 0.65, 0.22, 0.020, F.col('cedarDark'), 'wood');
    /* twin deep flared plaited palm-leaf khus pannier baskets resting on y = 0 on -X and +X */
    for (const sx of [-1, 1]) {
      const bx = sx * 0.30;
      F.lathe(bx, 0, 0, [
        [0.15, 0],
        [0.19, 0.12],
        [0.21, 0.28],
        [0.22, 0.44],
        [0.205, 0.47]
      ], 0, F.col('reed'), 'wicker', { nu: 18, flute: { n: 14, amp: 0.022 } });
      F.lathe(bx, 0.34, 0, [[0.214, 0], [0.222, 0.07]], 0, F.col('reedDark'), 'reed', { nu: 18 });
      /* white crystalline salt mound brimming in each pannier */
      F.dome(bx, 0.43, 0, 0.185, 0.11, 0, F.col('saltCrystal'), 'plaster');
      /* braided palm-rope suspension slings tying each pannier to the wooden pack-yoke */
      for (const sz of [-0.14, 0.14]) {
        F.tube([
          [0, 0.64, sz],
          [bx * 0.65, 0.56, sz],
          [bx + sx * 0.20, 0.44, sz],
          [bx + sx * 0.21, 0.20, sz]
        ], 0.011, F.col('ropeCoir'), 'rope', { seg: 6 });
      }
    }
  }
});

/* ======================================================================
   #33, #34 — Esper's Houses, Khan & Serai (4 FURN pieces)
   ====================================================================== */

FURN({
  key: 'dasri_floor_bed_roll', name: 'Unrolled Dasri firash floor mattress and sadu quilt', culture: 'dasri', tier: 'poor', wealth: [0, 0.78], type: 'bed', role: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'living', 'dormitory', 'barracks'], anchor: 'floor', clearance: { front: 0.55 },
  materials: ['reed', 'cloth'], w: 0.96, d: 1.96, h: 0.30, variants: 1,
  build: function (F) {
    /* woven palm-leaf hasir sleeping mat on the floor at y = 0 (~0.95 x 1.95 m) */
    F.box(0, 0, 0, 0.94, 0.022, 1.94, 0, F.col('reed'), 'reed');
    for (const sx of [-0.45, 0.45]) F.box(sx, 0.022, 0, 0.035, 0.008, 1.92, 0, F.col('rugCrimson'), 'cloth');
    /* tufted cotton-stuffed cream firash floor mattress */
    F.pillow(0, 0.082, 0.02, 0.88, 0.12, 1.84, 0, F.col('linenCream'), 'cloth', { side: 0.55, puff: 0.32, round: 5 });
    /* warm crimson Sadu wool quilt covering lower two-thirds + turned-back sheet fold */
    F.pillow(0, 0.145, 0.28, 0.90, 0.075, 1.24, 0, F.col('rugCrimson'), 'cloth', { side: 0.45, puff: 0.38, round: 5 });
    F.pillow(0, 0.178, -0.26, 0.89, 0.045, 0.22, 0, F.col('woolCream'), 'cloth', { side: 0.40, puff: 0.35, round: 5 });
    /* 3D woven Sadu stripe bands across the quilt top + 128 px/m Sadu side-valance decals */
    for (const [bz, col] of [[0.02, 'woolDark'], [0.14, 'rugOchre'], [0.46, 'cushionIndigo'], [0.58, 'woolCream'], [0.70, 'woolDark']]) {
      F.box(0, 0.180, bz, 0.86, 0.012, 0.065, 0, F.col(col), 'cloth');
    }
    const cCr = F.css(F.col('rugCrimson')), cDk = F.css(F.col('woolDark')), cCm = F.css(F.col('woolCream')),
      cOc = F.css(F.col('rugOchre')), cTl = F.css(F.col('rugTeal'));
    for (const sx of [-1, 1]) {
      F.decal(sx * 0.454, 0.045, 0.28, 1.12, 0.11, sx > 0 ? Math.PI / 2 : -Math.PI / 2, 'dasri-firash-sadu-side', function (g, W, H) {
        dasriSaduPanel(g, W, H, cCr, cDk, cCm, cOc, cTl);
      }, 'cloth');
    }
    /* cylindrical Sadu bolster pillow at the head (-Z) with central indigo band */
    F.bolster(0, 0.21, -0.68, 0.76, 0.088, 0, F.col('rugTeal'), 'cloth');
    F.bolster(0, 0.21, -0.68, 0.76, 0.091, 0, F.col('rugOchre'), 'cloth', { from: 0.38, to: 0.62, grow: 1.02 });
  }
});

FURN({
  key: 'dasri_sleeping_mat_stack', name: 'Daytime stack of rolled hasir mats and sadu blankets', culture: 'dasri', tier: 'poor', wealth: [0, 0.78], type: 'storage', role: 'chest', setting: 'indoor',
  rooms: ['living', 'bedroom', 'cottage', 'hall', 'dormitory', 'antechamber'], anchor: 'wall', clearance: { front: 0.45 },
  materials: ['timber', 'reed', 'rope', 'cloth'], w: 1.14, d: 0.48, h: 0.76, variants: 1,
  build: function (F) {
    /* carved cedar wall-bench rack at y = 0 with back posts flush at z = -0.24 (-d/2) */
    for (const sx of [-0.48, 0.48]) {
      F.box(sx, 0, -0.01, 0.07, 0.08, 0.44, 0, F.col('cedarDark'), 'wood');
      F.box(sx, 0, -0.215, 0.07, 0.62, 0.05, 0, F.col('cedarDark'), 'wood');
    }
    F.box(0, 0.06, -0.01, 1.08, 0.03, 0.42, 0, F.col('acaciaHard'), 'plank');
    F.box(0, 0.42, -0.215, 1.04, 0.06, 0.04, 0, F.col('cedarLight'), 'wood');
    /* two tightly rolled palm-leaf hasir sleeping mats side-by-side on the lower rack */
    for (const mz of [-0.10, 0.09]) {
      F.rod(-0.52, 0.175, mz, 0.52, 0.175, mz, 0.085, F.col(mz < 0 ? 'reed' : 'reedPale'), 'reed');
      for (const ex of [-0.525, 0.525]) F.rod(ex - 0.008, 0.175, mz, ex + 0.008, 0.175, mz, 0.055, F.col('reedDark'), 'reed');
      for (const lx of [-0.30, 0.30]) {
        const tie = [];
        for (let i = 0; i <= 12; i++) { const a = i * F.TAU / 12; tie.push([lx, 0.175 + Math.sin(a) * 0.089, mz + Math.cos(a) * 0.089]); }
        F.tube(tie, 0.008, F.col('ropeCoir'), 'rope', { seg: 6 });
      }
    }
    /* three neatly folded thick Sadu wool blankets stacked above the rolled mats + front weave decal */
    const layers = [
      { y: 0.32, col: 'rugCrimson', w: 0.94, d: 0.38 },
      { y: 0.43, col: 'cushionIndigo', w: 0.90, d: 0.36 },
      { y: 0.53, col: 'rugOchre', w: 0.86, d: 0.34 }
    ];
    for (const L of layers) {
      F.pillow(0, L.y, 0.0, L.w, 0.11, L.d, 0, F.col(L.col), 'cloth', { side: 0.65, puff: 0.28, round: 5 });
    }
    const cCr = F.css(F.col('rugCrimson')), cDk = F.css(F.col('woolDark')), cCm = F.css(F.col('woolCream')),
      cOc = F.css(F.col('rugOchre')), cTl = F.css(F.col('rugTeal'));
    F.decal(0, 0.28, 0.194, 0.82, 0.28, 0, 'dasri-mat-stack-sadu', function (g, W, H) {
      dasriSaduPanel(g, W, H, cCr, cDk, cCm, cOc, cTl);
    }, 'cloth');
    /* pair of daytime bolsters resting on top of the folded quilts */
    for (const sx of [-0.22, 0.22]) {
      F.bolster(sx, 0.665, -0.01, 0.38, 0.082, 0, F.col(sx < 0 ? 'rugTeal' : 'woolCream'), 'cloth');
    }
  }
});

FURN({
  key: 'dasri_water_jar_stand', name: 'Turned mashrabiya lattice stand and porous zir water jar', culture: 'dasri', tier: 'common', wealth: [0, 0.92], type: 'vessel', role: 'store', setting: 'both',
  rooms: ['kitchen', 'living', 'cottage', 'hall', 'antechamber', 'tavern', 'court', 'yard'], anchor: 'wall', clearance: { front: 0.5 },
  materials: ['timber', 'terracotta', 'ceramic', 'bronze', 'food'], w: 0.64, d: 0.58, h: 1.18, variants: 1,
  build: function (F) {
    /* dark-wood mazira cooling stand: 4 turned corner posts, back posts & lattice screen flush at z = -0.29 (-d/2) */
    for (const sx of [-0.25, 0.25]) for (const sz of [-0.25, 0.23]) {
      F.lathe(sx, 0, sz, [
        [0.036, 0], [0.026, 0.08], [0.035, 0.22], [0.028, 0.44], [0.038, 0.62], [0.032, 0.72]
      ], 0, F.col('cedarDark'), 'wood', { nu: 10 });
    }
    /* back mashrabiya lattice frame flush at z = -0.27 so anchor:'wall' back-plane span passes cleanly */
    F.box(0, 0.14, -0.26, 0.52, 0.04, 0.04, 0, F.col('cedarDark'), 'wood');
    F.box(0, 0.66, -0.26, 0.52, 0.05, 0.04, 0, F.col('cedarDark'), 'wood');
    F.box(0, 0.96, -0.26, 0.50, 0.05, 0.04, 0, F.col('cedarDark'), 'wood');
    for (const sx of [-0.25, 0.25]) F.box(sx, 0.70, -0.26, 0.05, 0.30, 0.04, 0, F.col('cedarDark'), 'wood');
    for (let s = -2; s <= 2; s++) {
      F.lathe(s * 0.09, 0.18, -0.26, [[0.012, 0], [0.018, 0.16], [0.011, 0.32], [0.018, 0.48]], 0, F.col('cedarLight'), 'wood', { nu: 8 });
      F.lathe(s * 0.09, 0.71, -0.26, [[0.011, 0], [0.016, 0.12], [0.011, 0.25]], 0, F.col('cedarLight'), 'wood', { nu: 8 });
    }
    /* side rails, lower drip-bowl shelf & upper mortised ring-shelf */
    for (const sx of [-0.25, 0.25]) {
      F.box(sx, 0.14, -0.01, 0.04, 0.04, 0.48, 0, F.col('cedarDark'), 'wood');
      F.box(sx, 0.66, -0.01, 0.045, 0.055, 0.48, 0, F.col('cedarDark'), 'wood');
      for (let k = -1; k <= 1; k++) {
        F.lathe(sx, 0.18, k * 0.12, [[0.011, 0], [0.017, 0.24], [0.011, 0.48]], 0, F.col('cedarLight'), 'wood', { nu: 8 });
      }
    }
    F.box(0, 0.66, 0.23, 0.52, 0.055, 0.045, 0, F.col('cedarDark'), 'wood');
    F.box(0, 0.14, -0.01, 0.46, 0.03, 0.42, 0, F.col('acaciaHard'), 'plank');
    F.lathe(0, 0.66, -0.01, [[0.24, 0], [0.25, 0.055], [0.18, 0.055], [0.17, 0]], 0, F.col('cedarDark'), 'wood', { nu: 18 });
    /* glazed catch-dish on lower shelf holding cool filtered drip water */
    F.lathe(0, 0.17, -0.01, [[0.09, 0], [0.155, 0.05], [0.165, 0.085]], 0, F.col('rugTeal'), 'ceramic', { nu: 16 });
    F.cyl(0, 0.23, -0.01, 0.14, 0.016, 0, F.col('springWater'), 'ceramic');
    /* sweat-cooled porous unglazed terracotta zir amphora suspended in the ring-cradle (pointed base to collared mouth) */
    F.lathe(0, 0.34, -0.01, [
      [0.025, 0],
      [0.095, 0.10],
      [0.175, 0.26],
      [0.215, 0.44],
      [0.195, 0.58],
      [0.115, 0.69],
      [0.135, 0.76]
    ], 0, F.col('terracottaZir'), 'terracotta', { nu: 20, flute: { n: 16, amp: 0.015 } });
    /* turned cedar dust-lid with finial knob crowning the zir */
    F.lathe(0, 1.09, -0.01, [[0.142, 0], [0.125, 0.03], [0.035, 0.055], [0.024, 0.085]], 0, F.col('cedarDark'), 'wood', { nu: 14 });
    /* brass/gourd dipper cup hung by curved hook handle on the +X rail */
    F.tube([[0.25, 0.715, 0.08], [0.295, 0.73, 0.08], [0.30, 0.61, 0.08]], 0.008, F.col('brassHammered'), 'bronze', { seg: 6 });
    F.lathe(0.295, 0.53, 0.08, [[0.032, 0], [0.050, 0.045], [0.046, 0.085]], 0, F.col('gourdCup'), 'food', { nu: 12 });
  }
});

FURN({
  key: 'dasri_khan_bunk', name: 'Two-tier Dasri caravanserai rope-strung khan bunk', culture: 'dasri', tier: 'common', wealth: [0, 0.88], type: 'bed', role: 'bunk', setting: 'indoor',
  rooms: ['dormitory', 'barracks', 'bedroom'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'reed', 'rope', 'cloth', 'plaster'], w: 1.00, d: 2.00, h: 1.78, variants: 1,
  build: function (F) {
    /* EXACT 1.00 x 2.00 m footprint matching generic_trade_bunk in es_interiors.gd bunk_spots()!
       Four turned seasoned-acacia corner posts with baluster collars & carved finials */
    for (const sx of [-0.44, 0.44]) for (const sz of [-0.94, 0.94]) {
      F.lathe(sx, 0, sz, [
        [0.046, 0], [0.036, 0.14], [0.048, 0.34], [0.038, 0.76], [0.048, 1.22], [0.038, 1.64], [0.050, 1.71], [0.026, 1.77]
      ], 0, F.col('acaciaHard'), 'wood', { nu: 12 });
    }
    const qW = F.css(F.col('qadadWhite')), brk = F.css(F.col('brickRed')), juss = F.css(F.col('jussWarm'));
    const cCr = F.css(F.col('rugCrimson')), cDk = F.css(F.col('woolDark')), cCm = F.css(F.col('woolCream')),
      cOc = F.css(F.col('rugOchre')), cTl = F.css(F.col('rugTeal'));
    /* Lower (y = 0.30) and Upper (y = 1.18) berths: mortised rails, woven palm-rope sling, firash mattress, Sadu blanket & bolster */
    const berths = [
      { y: 0.30, quiltCol: 'rugCrimson', bolCol: 'rugTeal', tag: 'lo' },
      { y: 1.18, quiltCol: 'cushionIndigo', bolCol: 'rugOchre', tag: 'hi' }
    ];
    for (const B of berths) {
      /* mortised side & end rails + rope lashing cuffs */
      for (const sx of [-0.44, 0.44]) {
        F.box(sx, B.y, 0, 0.055, 0.075, 1.84, 0, F.col('cedarDark'), 'wood');
        for (let w = -3; w <= 3; w++) {
          F.box(sx, B.y - 0.004, w * 0.24, 0.064, 0.083, 0.035, 0, F.col('ropeCoir'), 'rope');
        }
      }
      for (const sz of [-0.94, 0.94]) F.box(0, B.y, sz, 0.84, 0.075, 0.055, 0, F.col('cedarDark'), 'wood');
      /* woven palm-rope charpoy/sling bed-webbing */
      F.box(0, B.y + 0.045, 0, 0.84, 0.024, 1.84, 0, F.col('reed'), 'reed');
      /* carved cedar headboard at -Z with white-juss & crimson chevron frieze decal */
      F.box(0, B.y + 0.075, -0.94, 0.84, 0.30, 0.04, 0, F.col('cedarDark'), 'wood');
      F.decal(0, B.y + 0.11, -0.916, 0.76, 0.20, 0, 'dasri-khan-bunk-head-' + B.tag, function (g, W, H) {
        g.fillStyle = qW; g.fillRect(0, 0, W, H);
        dasriChevronBand(g, W, H, H * 0.14, H * 0.72, juss, brk);
      }, 'plaster');
      /* stuffed cream cotton mattress, Sadu-striped wool blanket, side Sadu decals & head bolster */
      F.pillow(0, B.y + 0.115, 0.02, 0.82, 0.10, 1.80, 0, F.col('linenCream'), 'cloth', { side: 0.55, puff: 0.30, round: 5 });
      F.pillow(0, B.y + 0.168, 0.26, 0.84, 0.065, 1.24, 0, F.col(B.quiltCol), 'cloth', { side: 0.45, puff: 0.35, round: 5 });
      for (const [bz, sc] of [[0.0, 'woolCream'], [0.26, 'rugOchre'], [0.56, 'woolDark']]) {
        F.box(0, B.y + 0.198, bz, 0.80, 0.010, 0.07, 0, F.col(sc), 'cloth');
      }
      for (const sx of [-1, 1]) {
        F.decal(sx * 0.424, B.y + 0.09, 0.26, 1.08, 0.095, sx > 0 ? Math.PI / 2 : -Math.PI / 2, 'dasri-khan-bunk-side-' + B.tag, function (g, W, H) {
          dasriSaduPanel(g, W, H, B.tag === 'lo' ? cCr : cTl, cDk, cCm, cOc, cCr);
        }, 'cloth');
      }
      F.bolster(0, B.y + 0.22, -0.66, 0.72, 0.082, 0, F.col(B.bolCol), 'cloth');
    }
    /* upper safety side-rail on -X & mortised 3-rung climbing ladder integrated flush on +X front */
    F.box(-0.44, 1.44, -0.08, 0.04, 0.045, 1.36, 0, F.col('acaciaHard'), 'wood');
    for (const lz of [0.36, 0.82]) F.box(0.455, 0.04, lz, 0.042, 1.38, 0.045, 0, F.col('acaciaHard'), 'wood');
    for (const ry of [0.56, 0.82, 1.08]) F.rod(0.455, ry, 0.36, 0.455, ry, 0.82, 0.018, F.col('cedarDark'), 'wood');
  }
});

/* ======================================================================
   Catch & Bowl Oasis Infrastructure Furniture (3 pieces):
   Evaporative 3-zir oasis water stand, palm-midrib arish canopy daybed,
   and whitewashed qadad caravan munakh fodder manger.
   ====================================================================== */

FURN({
  key: 'dasri_oasis_zir_cooling_stand', name: 'Three-jar acacia evaporative zir water-cooling stand and drip trough',
  culture: 'dasri', tier: 'common', type: 'vessel', role: 'pots', setting: 'both',
  rooms: ['courtyard', 'yard', 'kitchen', 'larder', 'hall', 'inn'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'stone', 'terracotta', 'bronze', 'food'], w: 1.28, d: 0.62, h: 1.18, variants: 2,
  build: function (F) {
    /* basalt drip-catch trough at floor & mortised 6-leg carved acacia ring-bench */
    F.box(0, 0, 0, 1.18, 0.10, 0.48, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.08, 0, 1.08, 0.03, 0.38, 0, F.col('springWater'), 'stone');
    for (const sx of [-0.56, 0, 0.56]) for (const sz of [-0.24, 0.24]) {
      F.lathe(sx, 0, sz, [[0.038, 0], [0.030, 0.18], [0.042, 0.62], [0.036, 0.68]], 0, F.col('acaciaHard'), 'wood', { nu: 10 });
    }
    F.box(0, 0.64, 0, 1.24, 0.06, 0.56, 0, F.col('cedarDark'), 'wood');
    /* three porous conical-bottomed terracotta zir water amphorae with cedar lids & gourd dipper */
    for (let i = 0; i < 3; i++) {
      const x = -0.38 + i * 0.38;
      F.lathe(x, 0.30, 0, [
        [0.035, 0], [0.145, 0.24], [0.165, 0.46], [0.105, 0.68], [0.125, 0.78]
      ], 0, F.col(i === 1 ? 'bancoMud' : 'terracottaZir'), 'terracotta', { nu: 16 });
      F.lathe(x, 1.08, 0, [[0.13, 0], [0.11, 0.03], [0.03, 0.06], [0.02, 0.09]], 0, F.col('cedarDark'), 'wood', { nu: 12 });
    }
    F.tube([[0.58, 0.68, 0.12], [0.62, 0.70, 0.12], [0.62, 0.56, 0.12]], 0.008, F.col('brassHammered'), 'bronze', { seg: 6 });
    F.lathe(0.62, 0.48, 0.12, [[0.03, 0], [0.05, 0.04], [0.045, 0.08]], 0, F.col('gourdCup'), 'food', { nu: 12 });
  }
});

FURN({
  key: 'dasri_oasis_arish_daybed', name: 'Palm-midrib arish oasis shade daybed (kafas) with sadu cushions',
  culture: 'dasri', tier: 'common', type: 'bed', role: 'bed', setting: 'both',
  rooms: ['courtyard', 'yard', 'living', 'bedroom', 'cottage', 'inn'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'reed', 'rope', 'cloth'], w: 2.04, d: 1.06, h: 1.56, variants: 2,
  build: function (F) {
    /* four palm-timber corner posts carrying slatted jarid daybed & slanted arish sun-screen */
    for (const sx of [-0.94, 0.94]) for (const sz of [-0.46, 0.46]) {
      const hPost = sz < 0 ? 1.52 : 1.36;
      F.cyl(sx, 0, sz, 0.040, hPost, 0, F.col('acaciaHard'), 'wood');
    }
    F.box(0, 0.34, 0, 1.96, 0.08, 0.98, 0, F.col('timberPalm'), 'wood');
    /* breathable lattice of date-palm midrib staves */
    for (let s = 0; s < 15; s++) {
      const x = -0.84 + s * 0.12;
      F.rod(x, 0.42, -0.46, x, 0.42, 0.46, 0.014, F.col('reed'), 'reed');
      F.rod(x, 1.51, -0.48, x, 1.35, 0.48, 0.015, F.col('reedPale'), 'reed');
    }
    for (const sx of [-0.94, 0.94]) {
      F.beam(sx, 1.51, -0.48, sx, 1.35, 0.48, 0.05, 0.05, F.col('acaciaHard'), 'wood');
      F.box(sx, 0.42, 0, 0.05, 0.24, 0.92, 0, F.col('reedDark'), 'reed');
      F.box(sx, 0.34, 0, 0.07, 0.09, 0.07, 0, F.col('ropeCoir'), 'rope');
    }
    F.box(0, 0.42, -0.46, 1.92, 0.28, 0.05, 0, F.col('reedDark'), 'reed');
    /* sadu striped wool pad & head bolsters */
    F.pillow(0, 0.48, 0.02, 1.78, 0.10, 0.84, 0, F.col(F.variant ? 'rugTeal' : 'rugCrimson'), 'cloth', { side: 0.45, puff: 0.35 });
    F.bolster(-0.70, 0.58, 0.02, 0.74, 0.09, F.TAU / 4, F.col('rugOchre'), 'cloth');
    F.bolster(0.70, 0.58, 0.02, 0.74, 0.09, F.TAU / 4, F.col('cushionIndigo'), 'cloth');
  }
});

FURN({
  key: 'dasri_oasis_fodder_manger', name: 'Whitewashed qadad camel-and-mule oasis fodder manger with halite lick',
  culture: 'dasri', tier: 'common', type: 'vessel', role: 'trough', setting: 'outdoor', job: 'herding',
  rooms: ['stable', 'barn', 'yard', 'courtyard'], anchor: 'floor', clearance: { front: 1.0 },
  materials: ['stone', 'plaster', 'timber', 'reed', 'metal'], w: 2.12, d: 0.84, h: 1.08, variants: 2,
  build: function (F) {
    /* basalt footing & whitewashed qadad trough curb with chevron frieze */
    F.box(0, 0, 0, 2.08, 0.14, 0.80, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.14, 0, 2.06, 0.38, 0.76, 0, F.col('qadadWhite'), 'plaster');
    F.box(-0.18, 0.44, 0, 1.48, 0.09, 0.56, 0, F.col('scrubDry'), 'reed');
    /* pink Solta halite salt-lick block seated in right compartment */
    F.box(0.76, 0.48, 0, 0.28, 0.16, 0.34, 0.06, F.col('halitePink'), 'stone');
    const qW = F.css(F.col('qadadWhite')), brk = F.css(F.col('brickRed')), juss = F.css(F.col('jussWarm'));
    F.decal(0, 0.20, 0.385, 1.92, 0.22, 0, 'dasri_oasis_manger_chev', function (g, W, H) {
      g.fillStyle = qW; g.fillRect(0, 0, W, H);
      dasriChevronBand(g, W, H, H * 0.16, H * 0.68, juss, brk);
    }, 'plaster');
    /* overhead acacia V-crib hayrack stuffed with dried date-palm & alfalfa fodder */
    for (const sx of [-0.94, 0, 0.94]) {
      F.cyl(sx, 0.52, -0.26, 0.034, 0.54, 0, F.col('acaciaHard'), 'wood');
    }
    F.rod(-0.98, 1.04, -0.06, 0.98, 1.04, -0.06, 0.026, F.col('acaciaHard'), 'wood');
    F.rod(-0.98, 0.64, -0.24, 0.98, 0.64, -0.24, 0.022, F.col('acaciaHard'), 'wood');
    for (let r = 0; r < 11; r++) {
      const x = -0.85 + r * 0.17;
      F.rod(x, 0.64, -0.24, x, 1.04, -0.06, 0.013, F.col('acaciaPale'), 'wood');
    }
    F.ell(0, 0.86, -0.16, 0.78, 0.15, 0.14, 0, F.col('reed'), 'reed');
    /* forged iron camel-tether rings on front curb */
    for (const rx of [-0.68, 0.68]) {
      F.tube([[rx - 0.04, 0.36, 0.40], [rx, 0.30, 0.42], [rx + 0.04, 0.36, 0.40]], 0.010, F.col('ironDark'), 'metal', { seg: 6 });
    }
  }
});
