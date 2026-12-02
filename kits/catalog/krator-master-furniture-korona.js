/* ======================================================================
   Korona & Silkhead masterwork furniture (18 pieces):
     - korona   (11 pieces): Tepui quartzite & cointree tribes (KT1-KT7),
       K7 Hoar-Table cold-turf lodges, and K4/K5 Toad-Men lake pile-halls.
       HARD LAW: 0 iron/copper/bronze/gold locally (stone, obsidian, cointree
       timber, liana, wild spider-silk, carnivore chitin & bioluminescent
       flora ONLY); 0 alphabetic letters — 6-tone Ham pitch-contour grooves
       with vowel-colour dots & nasal hooks only!
     - silkhead (7 pieces): Silkhead gorge entrepot & Xanadu-linked silk
       guild factor houses (biomes/korona/stations/silkhead; kits/spider-lake).
       Zero-iron magnetic discipline around lodestone assays: tin-bronze,
       nephrite jade, white dolomite, vermilion/black lacquer & gossamer silk.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('korona', { name: 'Korona', pack: null,
  influences: 'Roraima/Guiana tepui quartzite monoliths, Amazonian maloca & liana craft, Orkney/Hebridean Hoar-Table peat-and-turf lodges, Uros/stilt reed platforms',
  materials: 'tepui pink-buff quartzite, volcanic obsidian, cointree & ironwood timber, braided liana, Arachneapolita wild spider-silk, giant carnivore chitin, bioluminescent lacefan/monkeycup, peat, orchil lichen',
  palette: {
    quartzitePink: 0xd6b09c, quartziteBuff: 0xc8aa90, quartziteDark: 0x7a6458,
    obsidianBlack: 0x1a1c22, obsidianEdge: 0x343844,
    cointreeDark: 0x4c3020, cointreeMid: 0x744c32, cointreePale: 0xa47a54, lianaCord: 0x8e7246,
    wildSilkCream: 0xf3eee2, wildSilkGold: 0xe2c468, orchilViolet: 0x6c2c72, orchilCrimson: 0x9c2c54,
    rainbowCyan: 0x24a8b4, rainbowCoral: 0xd85a48, rainbowLime: 0x6ec24a,
    numbThornGreen: 0x3a6e44, pitcherRib: 0x823244, chitinAmber: 0x8e5628, hideToad: 0x5c6848,
    lacefanGlow: 0x5ef2e4, monkeycupGlow: 0xa478ff, emberPeat: 0xe06824, flameWarm: 0xffaa3c,
    peatDark: 0x362c24, reedLake: 0xb8a268, reedGreen: 0x7e8c4c
  } });
FURN_CULTURE('silkhead', { name: 'Silkhead', pack: 'xanadu',
  influences: 'Cliff-lip spider-silk gorge winch bourse, Song/Yuan sericulture & magnetic lodestone assay guild',
  materials: 'white dolomite, nephrite jade, natural black lodestone, zero-iron tin-bronze, red & black lacquer, rosewood, gossamer spider-silk, rattan wicker',
  palette: {
    dolomiteWhite: 0xefeae0, dolomiteGrey: 0x9c9890, lodestoneBlack: 0x1e2026,
    nephriteGreen: 0x2e8862, nephritePale: 0x78b898,
    lacquerCrimson: 0x9c2224, lacquerBlack: 0x1e1a1c, rosewood: 0x6a3a2a,
    bronzeGuild: 0xb88c3e, bronzeBright: 0xd4aa52, potashWhite: 0xf6f4ee,
    gossamerIvory: 0xf7f4ec, gossamerSaffron: 0xe49e2c, gossamerViolet: 0x683474,
    rattanWicker: 0xb89862, celadonVat: 0x8eb09a, emberFlue: 0xdf6a28
  } });
/* END PALETTE */

/* 6-tone Ham pitch-contour groove painter with vowel-colour dots & nasal hooks (0 alphabetic letters!) */
function krf_hamGroovePaint(g, W, H, bgCol, grooveCol, dotColA, dotColB, seed0) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  let st = ((seed0 || 37) * 2654435761) >>> 0;
  const rnd = () => { st = (Math.imul(st, 1664525) + 1013904223) >>> 0; return st / 4294967296; };
  const pad = Math.max(4, Math.min(W, H) * 0.09);
  g.strokeStyle = grooveCol;
  g.lineWidth = Math.max(1.5, Math.min(W, H) * 0.03);
  g.strokeRect(pad * 0.7, pad * 0.7, W - pad * 1.4, H - pad * 1.4);
  /* 6 tonal reference staves & carved pitch-contour curves */
  const nTones = 6;
  const yTop = pad * 1.6, yBot = H - pad * 1.6;
  g.lineWidth = 1;
  g.strokeStyle = dotColB;
  for (let t = 0; t < nTones; t++) {
    const y = yTop + (yBot - yTop) * (t / (nTones - 1));
    g.beginPath(); g.moveTo(pad * 1.3, y); g.lineTo(W - pad * 1.3, y); g.stroke();
  }
  g.strokeStyle = grooveCol;
  g.lineWidth = Math.max(2.5, Math.min(W, H) * 0.055);
  g.lineCap = 'round';
  for (let c = 0; c < 2; c++) {
    g.beginPath();
    const segs = 6;
    for (let s = 0; s <= segs; s++) {
      const u = s / segs;
      const x = pad * 1.4 + (W - pad * 2.8) * u;
      const tone = Math.floor(rnd() * nTones);
      const y = yTop + (yBot - yTop) * (tone / (nTones - 1));
      if (s === 0) g.moveTo(x, y); else g.lineTo(x, y);
    }
    /* nasal terminal hook */
    const xEnd = W - pad * 1.4, yEnd = yTop + (yBot - yTop) * 0.35;
    g.arc(xEnd - pad * 0.3, yEnd, pad * 0.35, 0, Math.PI * 1.25);
    g.stroke();
  }
  /* vowel-colour dots */
  for (let d = 0; d < 5; d++) {
    g.fillStyle = d % 2 ? dotColA : dotColB;
    const dx = pad * 1.8 + (W - pad * 3.6) * (d / 4);
    const dy = yTop + (yBot - yTop) * ((d * 2 + 1) % nTones) / (nTones - 1);
    g.beginPath(); g.arc(dx, dy, Math.max(2.2, Math.min(W, H) * 0.035), 0, Math.PI * 2); g.fill();
  }
}

function krf_silkheadWebPaint(g, W, H, bgCol, webCol, rimCol) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  const cx = W * 0.5, cy = H * 0.5, R = Math.min(W, H) * 0.40;
  g.strokeStyle = rimCol;
  g.lineWidth = Math.max(2, Math.min(W, H) * 0.04);
  g.strokeRect(W * 0.06, H * 0.06, W * 0.88, H * 0.88);
  g.strokeStyle = webCol;
  g.lineWidth = Math.max(1.5, R * 0.05);
  for (let k = 0; k < 8; k++) {
    const a = (k / 8) * Math.PI * 2;
    g.beginPath(); g.moveTo(cx, cy); g.lineTo(cx + Math.cos(a) * R, cy + Math.sin(a) * R); g.stroke();
  }
  for (const rf of [0.35, 0.68, 0.96]) {
    g.beginPath();
    for (let k = 0; k <= 8; k++) {
      const a = (k / 8) * Math.PI * 2;
      const x = cx + Math.cos(a) * R * rf, y = cy + Math.sin(a) * R * rf;
      if (k === 0) g.moveTo(x, y); else g.lineTo(x, y);
    }
    g.stroke();
  }
}

function krf_ring(F, x, y, z, R, rTube, col, fam, segs) {
  const n = segs || 14, pts = [];
  for (let i = 0; i <= n; i++) {
    const a = (i / n) * F.TAU;
    pts.push([x + Math.cos(a) * R, y, z + Math.sin(a) * R]);
  }
  F.tube(pts, rTube, col, fam, { seg: 7 });
}

/* ================================================================ KORONA TRIBAL (11 pieces — 0 metal, 0 letters) */

/* 1. korona_common_hum_contour_stele */
FURN({
  key: 'korona_common_hum_contour_stele', name: 'Tepui quartzite 6-tone Ham contour stele with wind-whistle slot',
  culture: 'korona', tier: 'common', type: 'shrine', role: 'shrine', setting: 'both', job: 'worship',
  rooms: ['shrine', 'temple', 'hall', 'living', 'cottage', 'yard'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['stone', 'cloth', 'rope'], w: 0.86, d: 0.70, h: 1.76, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 0.82, 0.16, 0.52, 0, F.col('quartziteDark'), 'stone');
    F.frustum(0, 0.16, 0, 0.34, 0.26, 1.46, 0, F.col('quartzitePink'), 'stone', 4);
    F.hipRoof(0, 1.62, 0, 0.54, 0.14, 0.34, 0, F.col('quartziteBuff'), 'stone');
    /* wind-resonating whistle aperture & 6-tone Ham contour grooves */
    F.ell(0, 1.44, 0, 0.08, 0.05, 0.18, 0, F.col('quartziteDark'), 'stone');
    const cBg = F.css(F.col('quartzitePink')), cGrv = F.css(F.col('quartziteDark')),
      cDotA = F.css(F.col('orchilViolet')), cDotB = F.css(F.col('rainbowCyan'));
    F.decal(0, 0.30, 0.175, 0.44, 0.98, 0, 'kor_hum_stele_' + F.variant, function (g, W, H) {
      krf_hamGroovePaint(g, W, H, cBg, cGrv, cDotA, cDotB, 41 + F.variant);
    }, 'stone');
    /* braided wild-silk offering sash tied round waist */
    krf_ring(F, 0, 0.72, 0, 0.29, 0.022, F.col(F.variant ? 'orchilViolet' : 'wildSilkGold'), 'cloth', 12);
    F.rod(0.18, 0.36, 0.22, 0.22, 0.72, 0.20, 0.016, F.col('wildSilkCream'), 'rope');
  }
});

/* 2. korona_common_rainbowfan_drying_frame */
FURN({
  key: 'korona_common_rainbowfan_drying_frame', name: 'Lashed cointree drying rack of iridescent rainbowfan fronds and baskets',
  culture: 'korona', tier: 'common', type: 'storage', role: 'store', setting: 'both', job: 'alchemy',
  rooms: ['workshop', 'kitchen', 'larder', 'storage', 'cottage', 'yard'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'rope', 'wicker', 'foliage'], w: 1.48, d: 0.64, h: 1.62, variants: 2,
  build: function (F) {
    for (const sx of [-0.64, 0.64]) {
      F.rod(sx, 0, -0.26, sx, 1.56, 0, 0.034, F.col('cointreeDark'), 'wood');
      F.rod(sx, 0, 0.26, sx, 1.56, 0, 0.034, F.col('cointreeDark'), 'wood');
      krf_ring(F, sx, 1.50, 0, 0.048, 0.014, F.col('lianaCord'), 'rope', 10);
    }
    F.rod(-0.70, 1.52, 0, 0.70, 1.52, 0, 0.028, F.col('cointreeMid'), 'wood');
    F.rod(-0.68, 0.96, 0, 0.68, 0.96, 0, 0.024, F.col('cointreeMid'), 'wood');
    /* hanging iridescent rainbowfan fronds & two lower coiled reagent baskets */
    const fanCols = ['rainbowCyan', 'rainbowCoral', 'rainbowLime'];
    for (let row = 0; row < 2; row++) {
      const yBar = row === 0 ? 1.52 : 0.96;
      for (let i = 0; i < 4; i++) {
        const fx = -0.42 + i * 0.28;
        F.rod(fx, yBar - 0.10, 0, fx, yBar, 0, 0.008, F.col('lianaCord'), 'rope');
        F.ell(fx, yBar - 0.22, 0, 0.11, 0.14, 0.02, 0.15 * (i - 1.5), F.col(fanCols[(i + row) % 3]), 'plant');
      }
    }
    for (const bx of [-0.28, 0.28]) {
      F.lathe(bx, 0, 0, [[0.14, 0], [0.20, 0.16], [0.19, 0.30]], 0, F.col('lianaCord'), 'wicker', { nu: 14 });
    }
  }
});

/* 3. korona_common_numbthorn_milking_bench */
FURN({
  key: 'korona_common_numbthorn_milking_bench', name: 'Cointree milking bench for draining Numb-Thorn carnivore pitchers (0 metal)',
  culture: 'korona', tier: 'common', type: 'workstation', role: 'workbench', setting: 'both', job: 'alchemy',
  rooms: ['workshop', 'shrine', 'yard', 'cottage'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'stone', 'bone', 'foliage', 'rope'], w: 1.36, d: 0.74, h: 0.92, variants: 2,
  build: function (F) {
    for (const sx of [-0.56, 0.56]) for (const sz of [-0.28, 0.28]) {
      F.cyl(sx, 0, sz, 0.040, 0.56, 0, F.col('cointreeDark'), 'wood');
    }
    F.box(0, 0.56, 0, 1.32, 0.06, 0.70, 0, F.col('cointreeMid'), 'wood');
    /* lashed upright cradle suspending a ribbed Numb-Thorn pitcher sac over a stone vial */
    for (const sx of [-0.42, -0.06]) F.cyl(sx, 0.62, 0, 0.022, 0.28, 0, F.col('cointreeDark'), 'wood');
    F.rod(-0.46, 0.88, 0, -0.02, 0.88, 0, 0.018, F.col('lianaCord'), 'rope');
    F.lathe(-0.24, 0.68, 0, [[0.03, 0], [0.095, 0.09], [0.085, 0.18], [0.11, 0.22]],
      0, F.col('pitcherRib'), 'plant', { nu: 14, lobes: { n: 6, amp: 0.08 } });
    F.lathe(-0.24, 0.62, 0, [[0.055, 0], [0.065, 0.05], [0.04, 0.07]], 0, F.col('quartzitePink'), 'stone', { nu: 12 });
    /* carnivore-chitin handling tongs & stoppered quartzite reagent flasks */
    F.tube([[0.08, 0.64, 0.14], [0.24, 0.67, 0.02], [0.40, 0.64, 0.10]], 0.014, F.col('chitinAmber'), 'bone', { seg: 7 });
    for (let v = 0; v < 3; v++) {
      F.lathe(0.14 + v * 0.16, 0.62, -0.14, [[0.04, 0], [0.06, 0.07], [0.03, 0.15]], 0, F.col('quartziteBuff'), 'stone', { nu: 10 });
    }
  }
});

/* 4. korona_common_obsidian_knapping_seat */
FURN({
  key: 'korona_common_obsidian_knapping_seat', name: 'Cointree root-stool with obsidian core boulder and chitin pressure-flakers',
  culture: 'korona', tier: 'common', type: 'chair', role: 'seat', setting: 'both', job: 'knapping',
  rooms: ['workshop', 'living', 'cottage', 'hall', 'yard'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'hide', 'obsidian', 'bone', 'wicker'], w: 0.94, d: 0.78, h: 0.68, variants: 2,
  build: function (F) {
    /* fluted cointree root stool with hide pad on left (-x) */
    F.lathe(-0.18, 0, 0.04, [[0.24, 0], [0.19, 0.18], [0.22, 0.40]], 0, F.col('cointreeDark'), 'wood',
      { nu: 14, flute: { n: 6, amp: 0.06, sharp: 2 } });
    F.pillow(-0.18, 0.45, 0.04, 0.42, 0.09, 0.42, 0, F.col('hideToad'), 'hide', { puff: 0.4 });
    /* faceted black volcanic obsidian core & tray of razor prismatic blades on right (+x) */
    F.frustum(0.26, 0, -0.06, 0.19, 0.13, 0.32, 0.4, F.col('obsidianBlack'), 'obsidian', 6);
    F.cone(0.26, 0.32, -0.06, 0.13, 0.14, 0.4, F.col('obsidianEdge'), 'obsidian');
    F.lathe(0.24, 0, 0.22, [[0.11, 0], [0.15, 0.06], [0.14, 0.10]], 0, F.col('lianaCord'), 'wicker', { nu: 12 });
    F.rod(0.18, 0.11, 0.18, 0.32, 0.14, 0.26, 0.015, F.col('chitinAmber'), 'bone');
  }
});

/* 5. korona_common_wildsilk_basket_couch */
FURN({
  key: 'korona_common_wildsilk_basket_couch', name: 'Woven liana and Arachneapolita wild-silk cradle couch',
  culture: 'korona', tier: 'common', type: 'bed', role: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'living', 'hall', 'dormitory', 'barracks'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'wicker', 'cloth', 'rope'], w: 1.94, d: 1.04, h: 0.78, variants: 2,
  build: function (F) {
    for (const sx of [-0.72, 0, 0.72]) F.box(sx, 0, 0, 0.10, 0.10, 0.92, 0, F.col('cointreeDark'), 'wood');
    /* boat-curved coiled liana basket shell */
    F.box(0, 0.10, 0, 1.84, 0.22, 0.94, 0, F.col('lianaCord'), 'wicker');
    const rim = [];
    for (let i = 0; i <= 16; i++) {
      const a = (i / 16) * F.TAU;
      const x = Math.cos(a) * 0.92, z = Math.sin(a) * 0.47;
      const lift = Math.pow(Math.abs(Math.cos(a)), 2) * 0.28;
      rim.push([x, 0.44 + lift, z]);
    }
    F.tube(rim, 0.055, F.col('cointreePale'), 'wicker', { seg: 10 });
    /* deep wild spider-silk floss mattress & orchil-dyed bolster */
    F.pillow(0, 0.38, 0, 1.68, 0.14, 0.80, 0, F.col('wildSilkCream'), 'cloth', { side: 0.45, puff: 0.45 });
    F.pillow(0.24, 0.46, 0, 1.04, 0.07, 0.74, 0, F.col(F.variant ? 'orchilViolet' : 'wildSilkGold'), 'cloth', { puff: 0.35 });
    F.bolster(-0.62, 0.52, 0, 0.70, 0.095, F.TAU / 4, F.col('orchilCrimson'), 'cloth');
    krf_ring(F, -0.88, 0.68, 0, 0.06, 0.015, F.col('wildSilkGold'), 'rope', 10);
  }
});

/* 6. korona_common_lacefan_glow_lantern */
FURN({
  key: 'korona_common_lacefan_glow_lantern', name: 'Braided-liana tripod lantern housing living bioluminescent lacefan (0 metal)',
  culture: 'korona', tier: 'common', type: 'lamp', role: 'lamp', setting: 'both',
  rooms: ['living', 'bedroom', 'cottage', 'hall', 'shrine', 'workshop'], anchor: 'floor', clearance: {},
  materials: ['timber', 'wicker', 'foliage', 'emissive'], w: 0.54, d: 0.54, h: 1.48, variants: 2,
  build: function (F) {
    for (let k = 0; k < 3; k++) {
      const a = (k / 3) * F.TAU + 0.4;
      F.tube([
        [Math.cos(a) * 0.24, 0, Math.sin(a) * 0.24],
        [Math.cos(a) * 0.10, 0.58, Math.sin(a) * 0.10],
        [Math.cos(a) * 0.16, 1.08, Math.sin(a) * 0.16],
        [0, 1.44, 0]
      ], 0.020, F.col('cointreeMid'), 'wood', { seg: 9 });
    }
    krf_ring(F, 0, 0.96, 0, 0.16, 0.016, F.col('lianaCord'), 'wicker', 14);
    krf_ring(F, 0, 1.24, 0, 0.15, 0.016, F.col('lianaCord'), 'wicker', 14);
    /* living mossy pot & glowing cyan/violet lacefan + monkeycup fronds */
    F.lathe(0, 0.92, 0, [[0.08, 0], [0.14, 0.08], [0.12, 0.14]], 0, F.col('numbThornGreen'), 'plant', { nu: 12 });
    F.lathe(0, 1.04, 0, [[0.03, 0], [0.13, 0.12], [0.10, 0.24], [0.02, 0.28]],
      0, F.col(F.variant ? 'monkeycupGlow' : 'lacefanGlow'), 'glow', { nu: 14, lobes: { n: 7, amp: 0.08 } });
    F.lamp(0, 1.16, 0, 0.85, 7);
  }
});

/* 7. korona_common_stormpod_roaster */
FURN({
  key: 'korona_common_stormpod_roaster', name: 'Tepui quartzite hearth and stone-slab stormpod roaster (0 metal)',
  culture: 'korona', tier: 'common', type: 'stove', role: 'hearth', setting: 'both',
  rooms: ['kitchen', 'cottage', 'living', 'hall', 'yard'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['stone', 'timber', 'food', 'emissive'], w: 1.18, d: 1.12, h: 0.88, variants: 2,
  build: function (F) {
    F.lathe(0, 0, 0, [[0.54, 0], [0.56, 0.18], [0.46, 0.26], [0.36, 0.14]], 0, F.col('quartzitePink'), 'stone', { nu: 16 });
    F.ell(0, 0.18, 0, 0.34, 0.06, 0.34, 0, F.col('emberPeat'), 'glow');
    /* three quartzite support piers carrying a heated flat quartzite roasting slab & split stormpods */
    for (let k = 0; k < 3; k++) {
      const a = (k / 3) * F.TAU + 0.2;
      F.box(Math.cos(a) * 0.34, 0.22, Math.sin(a) * 0.34, 0.12, 0.26, 0.12, a, F.col('quartziteDark'), 'stone');
    }
    F.cyl(0, 0.48, 0, 0.40, 0.045, 0, F.col('quartziteBuff'), 'stone');
    for (const sx of [-0.14, 0.14]) {
      F.ell(sx, 0.56, 0, 0.11, 0.055, 0.18, sx * 0.5, F.col('chitinAmber'), 'food');
      F.ell(sx, 0.59, 0, 0.07, 0.035, 0.12, sx * 0.5, F.col('wildSilkGold'), 'food');
    }
    /* greenwood turning fork leaning at side */
    F.rod(0.42, 0, 0.24, 0.18, 0.84, 0.08, 0.018, F.col('cointreeMid'), 'wood');
    F.lamp(0, 0.36, 0, 0.9, 7);
  }
});

/* 8. korona_common_orchil_lichen_vat */
FURN({
  key: 'korona_common_orchil_lichen_vat', name: 'Cointree and quartzite lidded orchil-lichen steeping chest-vat',
  culture: 'korona', tier: 'common', type: 'storage', role: 'chest', setting: 'both', job: 'dyeing',
  rooms: ['workshop', 'bedroom', 'cottage', 'living', 'storage', 'yard'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['stone', 'timber', 'cloth', 'rope', 'food'], w: 1.14, d: 0.78, h: 0.84, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 1.10, 0.12, 0.74, 0, F.col('quartziteDark'), 'stone');
    F.box(0, 0.12, 0, 1.08, 0.48, 0.70, 0, F.col('cointreeDark'), 'wood');
    for (const ry of [0.24, 0.48]) {
      F.box(0, ry, 0, 1.11, 0.035, 0.73, 0, F.col('lianaCord'), 'rope');
    }
    /* half covered by pegged cointree chest-lid, half open purple orchil bath with stirring paddle */
    F.box(-0.26, 0.60, 0, 0.54, 0.05, 0.72, 0, F.col('cointreeMid'), 'wood');
    F.ell(-0.26, 0.68, 0, 0.16, 0.05, 0.16, 0, F.col('orchilCrimson'), 'food');
    F.box(0.26, 0.56, 0, 0.46, 0.04, 0.60, 0, F.col('orchilViolet'), 'cloth');
    F.rod(0.20, 0.58, -0.06, 0.38, 0.82, 0.12, 0.018, F.col('cointreePale'), 'wood');
    const cBg = F.css(F.col('cointreeMid')), cGrv = F.css(F.col('quartzitePink')),
      cA = F.css(F.col('orchilViolet')), cB = F.css(F.col('wildSilkGold'));
    F.decal(0, 0.18, 0.356, 0.92, 0.32, 0, 'kor_orchil_chest_' + F.variant, function (g, W, H) {
      krf_hamGroovePaint(g, W, H, cBg, cGrv, cA, cB, 67);
    }, 'wood');
  }
});

/* 9. korona_common_toad_reed_spawning_mat */
FURN({
  key: 'korona_common_toad_reed_spawning_mat', name: 'Toad-Men buoyant lake-rush platform mat with rolled reed bolsters',
  culture: 'korona', tier: 'common', type: 'rug', role: 'rug', setting: 'both',
  rooms: ['living', 'bedroom', 'cottage', 'hall', 'shrine'], anchor: 'floor', clearance: {},
  materials: ['reed', 'wicker', 'cloth'], w: 1.86, d: 1.32, h: 0.12, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 1.82, 0.035, 1.28, 0, F.col('reedLake'), 'reed');
    F.box(0, 0.035, 0, 1.62, 0.015, 1.08, 0, F.col(F.variant ? 'reedGreen' : 'wildSilkCream'), 'wicker');
    /* bundled rush end-rolls along -x and +x */
    for (const sx of [-0.86, 0.86]) {
      F.rod(sx, 0.06, -0.60, sx, 0.06, 0.60, 0.052, F.col('reedGreen'), 'reed');
    }
    for (let b = -1; b <= 1; b++) {
      F.box(b * 0.42, 0.05, 0, 0.10, 0.008, 1.04, 0, F.col('orchilViolet'), 'cloth');
    }
  }
});

/* 10. korona_common_hoar_peat_stove */
FURN({
  key: 'korona_common_hoar_peat_stove', name: 'Hoar-Table quartzite-slab enclosed peat stove and turf stack (0 metal)',
  culture: 'korona', tier: 'common', type: 'stove', role: 'hearth', setting: 'indoor',
  rooms: ['cottage', 'living', 'kitchen', 'bedroom', 'hall'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['stone', 'thatch', 'emissive'], w: 1.16, d: 0.82, h: 1.46, variants: 2,
  build: function (F) {
    F.box(0, 0, -0.02, 1.14, 0.16, 0.78, 0, F.col('quartziteDark'), 'stone');
    F.box(-0.16, 0.16, -0.04, 0.76, 0.62, 0.68, 0, F.col('quartzitePink'), 'stone');
    F.box(-0.16, 0.78, -0.04, 0.82, 0.08, 0.72, 0, F.col('quartziteBuff'), 'stone');
    F.frustum(-0.16, 0.86, -0.14, 0.28, 0.18, 0.60, 0, F.col('quartziteDark'), 'stone', 4);
    /* glowing peat-coal mouth & stacked dry Hoar-Table peat turves on right */
    F.ell(-0.16, 0.34, 0.30, 0.18, 0.12, 0.06, 0, F.col('emberPeat'), 'glow');
    for (let t = 0; t < 4; t++) {
      F.box(0.38, 0.16 + t * 0.11, 0.02, 0.28, 0.09, 0.48, (t % 2) * 0.08, F.col('peatDark'), 'thatch');
    }
    F.lamp(-0.16, 0.42, 0.42, 0.85, 7);
  }
});

/* 11. korona_court_tepui_whistle_throne */
FURN({
  key: 'korona_court_tepui_whistle_throne', name: 'Tepui elder throne with five carved Ham resonance whistle-pipes (0 metal)',
  culture: 'korona', tier: 'court', type: 'seating', role: 'throne', setting: 'indoor',
  rooms: ['court', 'hall', 'shrine', 'temple'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['stone', 'timber', 'cloth', 'obsidian'], w: 1.54, d: 0.88, h: 1.86, variants: 2,
  build: function (F) {
    F.box(0, 0, -0.01, 1.52, 0.16, 0.86, 0, F.col('quartziteDark'), 'stone');
    F.box(0, 0.16, -0.02, 1.36, 0.28, 0.74, 0, F.col('cointreeDark'), 'wood');
    F.pillow(0, 0.49, 0.02, 1.18, 0.12, 0.64, 0, F.col('orchilViolet'), 'cloth', { side: 0.45, puff: 0.4 });
    for (const sx of [-0.62, 0.62]) {
      F.box(sx, 0.44, 0.0, 0.12, 0.28, 0.68, 0, F.col('quartzitePink'), 'stone');
      F.ell(sx, 0.74, 0.30, 0.055, 0.04, 0.055, 0, F.col('obsidianBlack'), 'obsidian');
    }
    /* carved quartzite back-stele & five graduated Ham wind-whistle stone pipes */
    F.box(0, 0.44, -0.35, 1.28, 0.94, 0.12, 0, F.col('quartzitePink'), 'stone');
    const cBg = F.css(F.col('quartziteBuff')), cGrv = F.css(F.col('quartziteDark')),
      cA = F.css(F.col('orchilViolet')), cB = F.css(F.col('rainbowCyan'));
    F.decal(0, 0.56, -0.285, 1.08, 0.74, 0, 'kor_whistle_throne_' + F.variant, function (g, W, H) {
      krf_hamGroovePaint(g, W, H, cBg, cGrv, cA, cB, 93 + F.variant);
    }, 'stone');
    for (let p = -2; p <= 2; p++) {
      const ph = 0.46 - Math.abs(p) * 0.07;
      F.lathe(p * 0.22, 1.38, -0.35, [[0.065, 0], [0.055, ph], [0.035, ph]], 0, F.col('quartziteBuff'), 'stone', { nu: 12 });
    }
  }
});

/* ================================================================ SILKHEAD GUILD (7 pieces — zero-iron tin-bronze, jade, dolomite & silk) */

/* 12. silkhead_court_gossamer_inspection_table */
FURN({
  key: 'silkhead_court_gossamer_inspection_table', name: 'Translucent dolomite and lacquer gossamer-silk grading table',
  culture: 'silkhead', tier: 'court', type: 'table', role: 'table', setting: 'indoor', job: 'weaving',
  rooms: ['workshop', 'shop', 'study', 'hall', 'court'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['lacquer', 'stone', 'cloth', 'bronze', 'jade'], w: 1.88, d: 0.92, h: 0.88, variants: 2,
  build: function (F) {
    for (const sx of [-0.82, 0.82]) for (const sz of [-0.36, 0.36]) {
      F.tube([
        [sx, 0, sz], [sx * 1.04, 0.38, sz * 1.04], [sx, 0.76, sz]
      ], 0.042, F.col('lacquerCrimson'), 'lacquer', { seg: 8 });
      F.cyl(sx, 0, sz, 0.048, 0.04, 0, F.col('bronzeGuild'), 'bronze');
    }
    F.box(0, 0.74, 0, 1.86, 0.08, 0.90, 0, F.col('lacquerBlack'), 'lacquer');
    /* polished white dolomite inspection slab, stretched gossamer sheet, bronze yard-rule & jade weights */
    F.box(0, 0.82, 0, 1.66, 0.025, 0.72, 0, F.col('dolomiteWhite'), 'stone');
    F.box(-0.08, 0.845, 0, 1.24, 0.008, 0.56, 0, F.col('gossamerIvory'), 'cloth');
    F.rod(-0.68, 0.86, 0.30, 0.52, 0.86, 0.30, 0.010, F.col('bronzeBright'), 'bronze');
    for (const [jx, jz] of [[-0.64, -0.22], [0.50, -0.22], [0.64, 0.14]]) {
      F.cyl(jx, 0.845, jz, 0.045, 0.032, 0, F.col('nephriteGreen'), 'jade');
    }
  }
});

/* 13. silkhead_court_lodestone_compass_stand */
FURN({
  key: 'silkhead_court_lodestone_compass_stand', name: 'Zero-iron dolomite binnacle with bronze bowl and natural lodestone spoon',
  culture: 'silkhead', tier: 'court', type: 'shrine', role: 'shrine', setting: 'indoor',
  rooms: ['study', 'hall', 'court', 'shop', 'gatehouse'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['stone', 'jade', 'bronze', 'obsidian'], w: 0.82, d: 0.82, h: 1.38, variants: 2,
  build: function (F) {
    F.frustum(0, 0, 0, 0.38, 0.30, 0.18, 0, F.col('dolomiteGrey'), 'stone', 8);
    F.lathe(0, 0.18, 0, [
      [0.24, 0], [0.14, 0.28], [0.16, 0.56], [0.12, 0.82], [0.32, 0.96], [0.36, 1.04]
    ], 0, F.col('dolomiteWhite'), 'stone', { nu: 20 });
    krf_ring(F, 0, 0.74, 0, 0.16, 0.018, F.col('nephriteGreen'), 'jade', 16);
    /* engraved tin-bronze azimuth plate & Si-Nan spoon-shaped black lodestone needle */
    F.cyl(0, 1.22, 0, 0.30, 0.03, 0, F.col('bronzeBright'), 'bronze');
    krf_ring(F, 0, 1.25, 0, 0.28, 0.014, F.col('bronzeGuild'), 'bronze', 20);
    F.ell(-0.03, 1.29, 0, 0.075, 0.045, 0.065, 0.3, F.col('lodestoneBlack'), 'obsidian');
    F.tube([[-0.01, 1.29, 0], [0.12, 1.33, 0.06], [0.20, 1.36, 0.10]], (t) => 0.028 - 0.016 * t, F.col('lodestoneBlack'), 'obsidian', { seg: 8 });
  }
});

/* 14. silkhead_common_silk_reeling_frame */
FURN({
  key: 'silkhead_common_silk_reeling_frame', name: 'Red-lacquer Silkhead treadle silk-reeling frame with bronze bearings',
  culture: 'silkhead', tier: 'common', type: 'loom', role: 'loom', setting: 'indoor', job: 'weaving',
  rooms: ['workshop', 'hall', 'living', 'cottage'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['lacquer', 'timber', 'bronze', 'ceramic', 'cloth', 'rope'], w: 1.44, d: 0.82, h: 1.66, variants: 2,
  build: function (F) {
    for (const sx of [-0.62, 0.62]) {
      F.box(sx, 0, 0, 0.10, 0.09, 0.68, 0, F.col('lacquerBlack'), 'lacquer');
      F.cyl(sx, 0.09, -0.06, 0.038, 1.50, 0, F.col('lacquerCrimson'), 'lacquer');
      F.rod(sx, 0.09, 0.28, sx, 0.98, -0.05, 0.026, F.col('rosewood'), 'wood');
    }
    /* celadon cocoon-steeping basin below & hexagonal gossamer reel above */
    F.lathe(0, 0.08, 0.12, [[0.22, 0], [0.30, 0.16], [0.28, 0.30]], 0, F.col('celadonVat'), 'ceramic', { nu: 16 });
    F.rod(-0.68, 1.36, -0.06, 0.68, 1.36, -0.06, 0.020, F.col('bronzeGuild'), 'bronze');
    for (const rx of [-0.36, 0.36]) {
      krf_ring(F, rx, 1.36, -0.06, 0.24, 0.018, F.col('lacquerCrimson'), 'lacquer', 6);
    }
    F.rod(-0.34, 1.36, -0.06, 0.34, 1.36, -0.06, 0.16, F.col('gossamerIvory'), 'cloth');
    for (let s = -1; s <= 1; s++) F.rod(s * 0.14, 0.36, 0.10, s * 0.14, 1.36, -0.06, 0.006, F.col('gossamerIvory'), 'rope');
  }
});

/* 15. silkhead_common_potash_evaporator_pan */
FURN({
  key: 'silkhead_common_potash_evaporator_pan', name: 'Dolomite degumming furnace and hammered tin-bronze potash evaporator pan',
  culture: 'silkhead', tier: 'common', type: 'stove', role: 'vat', setting: 'both', job: 'alchemy',
  rooms: ['workshop', 'kitchen', 'yard'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['stone', 'bronze', 'timber', 'emissive'], w: 1.52, d: 1.40, h: 0.94, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 1.48, 0.52, 0.90, 0, F.col('dolomiteGrey'), 'stone');
    F.ell(0, 0.22, 0.44, 0.18, 0.12, 0.06, 0, F.col('emberFlue'), 'glow');
    /* wide shallow hammered tin-bronze evaporating pan crusted with white potash */
    F.lathe(0, 0.50, 0, [[0.56, 0], [0.66, 0.12], [0.68, 0.24], [0.60, 0.24]], 0, F.col('bronzeGuild'), 'bronze', { nu: 20 });
    F.cyl(0, 0.70, 0, 0.58, 0.03, 0, F.col('potashWhite'), 'stone');
    F.rod(-0.34, 0.74, -0.10, 0.42, 0.90, 0.18, 0.020, F.col('rosewood'), 'wood');
    F.lamp(0, 0.30, 0.50, 0.75, 6);
  }
});

/* 16. silkhead_common_pack_winch_basket */
FURN({
  key: 'silkhead_common_pack_winch_basket', name: 'Rattan gorge-winch cargo basket with spider-silk slings and bronze swivel',
  culture: 'silkhead', tier: 'common', type: 'storage', role: 'basket', setting: 'both', job: 'warehousing',
  rooms: ['storage', 'warehouse', 'shop', 'bedroom', 'cottage', 'yard'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['wicker', 'timber', 'rope', 'bronze', 'cloth'], w: 1.04, d: 0.88, h: 1.16, variants: 2,
  build: function (F) {
    for (const sx of [-0.36, 0.36]) F.box(sx, 0, 0, 0.09, 0.08, 0.78, 0, F.col('rosewood'), 'wood');
    F.lathe(0, 0.08, 0, [[0.36, 0], [0.43, 0.32], [0.45, 0.64], [0.42, 0.66]], 0, F.col('rattanWicker'), 'wicker', { nu: 16 });
    /* bundled gossamer silk bales inside + 4-way spider-silk hoist sling & bronze swivel ring */
    F.pillow(-0.10, 0.74, 0, 0.44, 0.16, 0.48, 0.2, F.col('gossamerIvory'), 'cloth', { puff: 0.45 });
    F.pillow(0.14, 0.78, 0.04, 0.38, 0.14, 0.42, -0.2, F.col('gossamerSaffron'), 'cloth', { puff: 0.45 });
    for (let k = 0; k < 4; k++) {
      const a = (k / 4) * F.TAU + F.TAU / 8;
      F.rod(Math.cos(a) * 0.42, 0.72, Math.sin(a) * 0.42, 0, 1.08, 0, 0.014, F.col('gossamerIvory'), 'rope');
    }
    krf_ring(F, 0, 1.10, 0, 0.055, 0.015, F.col('bronzeBright'), 'bronze', 12);
  }
});

/* 17. silkhead_common_guild_tally_desk */
FURN({
  key: 'silkhead_common_guild_tally_desk', name: 'Silkhead factor tally desk with nephrite abacus and denier balance',
  culture: 'silkhead', tier: 'common', type: 'desk', role: 'desk', setting: 'indoor', job: 'customs',
  rooms: ['study', 'shop', 'gatehouse', 'hall', 'court'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['timber', 'lacquer', 'bronze', 'jade', 'cloth'], w: 1.56, d: 0.82, h: 0.94, variants: 2,
  build: function (F) {
    for (const sx of [-0.68, 0.68]) for (const sz of [-0.32, 0.32]) {
      F.lathe(sx, 0, sz, [[0.044, 0], [0.034, 0.34], [0.046, 0.72]], 0, F.col('rosewood'), 'wood', { nu: 10 });
    }
    F.box(0, 0.60, 0, 1.42, 0.12, 0.68, 0, F.col('lacquerCrimson'), 'lacquer');
    F.box(0, 0.72, 0, 1.54, 0.06, 0.80, 0, F.col('rosewood'), 'wood');
    const cBg = F.css(F.col('lacquerBlack')), cWeb = F.css(F.col('gossamerSaffron')), cRim = F.css(F.col('bronzeBright'));
    F.decal(0, 0.61, 0.345, 1.24, 0.10, 0, 'sh_desk_web', function (g, W, H) {
      krf_silkheadWebPaint(g, W, H, cBg, cWeb, cRim);
    }, 'lacquer');
    /* nephrite-bead abacus, precision tin-bronze silk-denier balance & tariff scroll */
    F.box(-0.36, 0.78, 0.06, 0.36, 0.025, 0.20, 0.06, F.col('lacquerBlack'), 'lacquer');
    F.box(-0.36, 0.805, 0.06, 0.30, 0.012, 0.14, 0.06, F.col('nephriteGreen'), 'jade');
    F.cyl(0.38, 0.78, -0.04, 0.014, 0.15, 0, F.col('bronzeBright'), 'bronze');
    F.rod(0.24, 0.92, -0.04, 0.52, 0.92, -0.04, 0.007, F.col('bronzeBright'), 'bronze');
    F.rod(-0.04, 0.81, -0.14, 0.22, 0.81, -0.14, 0.032, F.col('gossamerIvory'), 'cloth');
  }
});

/* 18. silkhead_court_factor_divan */
FURN({
  key: 'silkhead_court_factor_divan', name: 'Crimson-lacquer Silkhead factor divan with gossamer and orchil cushions',
  culture: 'silkhead', tier: 'court', type: 'seating', role: 'divan', setting: 'indoor',
  rooms: ['living', 'hall', 'study', 'court', 'bedroom'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['lacquer', 'cloth', 'bronze'], w: 2.04, d: 0.92, h: 1.14, variants: 2,
  build: function (F) {
    for (const sx of [-0.90, -0.30, 0.30, 0.90]) for (const sz of [-0.36, 0.36]) {
      F.lathe(sx, 0, sz, [[0.048, 0], [0.036, 0.12], [0.052, 0.24]], 0, F.col('lacquerBlack'), 'lacquer', { nu: 10 });
    }
    F.box(0, 0.22, 0, 2.00, 0.10, 0.86, 0, F.col('lacquerCrimson'), 'lacquer');
    F.pillow(0, 0.39, 0.02, 1.90, 0.14, 0.78, 0, F.col(F.variant ? 'gossamerSaffron' : 'gossamerViolet'), 'cloth', { side: 0.45, puff: 0.45 });
    for (const sx of [-0.82, 0.82]) {
      F.box(sx * 1.14, 0.32, 0, 0.06, 0.38, 0.82, 0, F.col('lacquerCrimson'), 'lacquer');
      F.bolster(sx * 0.92, 0.52, 0.04, 0.66, 0.095, F.TAU / 4, F.col('gossamerIvory'), 'cloth');
    }
    F.box(0, 0.32, -0.40, 2.00, 0.78, 0.06, 0, F.col('lacquerBlack'), 'lacquer');
    F.hipRoof(0, 1.10, -0.40, 2.04, 0.04, 0.10, 0, F.col('bronzeBright'), 'bronze');
    const cBg = F.css(F.col('lacquerCrimson')), cWeb = F.css(F.col('gossamerIvory')), cRim = F.css(F.col('bronzeBright'));
    F.decal(0, 0.52, -0.365, 1.56, 0.52, 0, 'sh_divan_web_' + F.variant, function (g, W, H) {
      krf_silkheadWebPaint(g, W, H, cBg, cWeb, cRim);
    }, 'lacquer');
  }
});
