/* ======================================================================
   Tabisti masterwork furniture (18 pieces):
     Urban Tabisti of Liikofi, Shorai, and the East Abyss rim cities
     (kits/tabisti; LORE.md).
   Architectural & cultural laws:
     - Bukharan/Khivan carved elm ustun columns & kundal gilt-polychrome tables,
       indoor-only soluble white ganch gypsum niche cupboards, iridescent
       Zsolnay eosin-glaze & trencadis tilework, Andean chakana & tocapu silk
       textiles, abyss-lacquer (abysslac), tin-mirror repousse, salt-crystal
       ring braziers, and clean Geomancer-wired brass-and-Zsolnay electric
       sconces/pendant lamps & overhead breeze fans.
     - HARD LAW: 0 container/scrap salvage in Urban Tabisti; soluble white
       ganch strictly indoors; Tabist Tifinagh (Yaz) & chakana/tocapu script
       only — 0 English prose.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('tabisti', { name: 'Tabisti', pack: 'yuni',
  influences: 'Khivan/Bukharan carved elm ustun & ganch niches, Zsolnay eosin lusterware & trencadis mosaic, Tuareg/Kabyle Tifinagh, Andean chakana/tocapu weave',
  materials: 'carved elm, walnut, soluble white ganch gypsum, Zsolnay iridescent tile, trencadis ceramic, wrought brass, tin-mirror, halite crystal, abyss-lacquer, tocapu silk, palm wicker',
  palette: {
    elmCarved: 0x5c3c26, elmLight: 0x865b3c, walnutDeep: 0x3b2418,
    ganchWhite: 0xf7f4ed, ganchShadow: 0xdcd5c6, sandstoneWarm: 0xd2b48c, basaltPlinth: 0x46423e,
    zsolnayTeal: 0x1e8a88, zsolnayEmerald: 0x267e54, zsolnayCobalt: 0x244e98, zsolnayGold: 0xd8a634, zsolnayPlum: 0x6e2a62,
    brassWrought: 0xc29642, brassDark: 0x7e5e26, tinMirror: 0xd8dde0,
    abyssLacquer: 0x22161c, lacquerCrimson: 0x9e282c,
    silkCrimson: 0xa82e34, silkSaffron: 0xdfa42c, silkIndigo: 0x263c72, silkTeal: 0x207478, linenIvory: 0xf2ece0,
    crystalCyan: 0x7de8f2, crystalWhite: 0xf1f8fa, springWater: 0x38909e,
    electricWarm: 0xfff1c4, flameAmber: 0xffa838, emberGlow: 0xdc6222,
    clayCooler: 0xc47e58, wickerPalm: 0xb89a68, spiceSaffron: 0xe29822, spiceSumac: 0x8e2630, spiceSalt: 0xf6f3ee
  } });
/* END PALETTE */

function tbf_trencadisPaint(g, W, H, cols, groutCol, seed0) {
  g.fillStyle = groutCol;
  g.fillRect(0, 0, W, H);
  let st = ((seed0 || 29) * 2654435761) >>> 0;
  const rnd = () => { st = (Math.imul(st, 1664525) + 1013904223) >>> 0; return st / 4294967296; };
  const cell = Math.max(10, Math.min(22, Math.round(Math.min(W, H) * 0.16)));
  const nx = Math.max(3, Math.ceil(W / cell)), ny = Math.max(3, Math.ceil(H / cell));
  const pts = [];
  for (let j = 0; j <= ny; j++) {
    const row = [];
    for (let i = 0; i <= nx; i++) {
      const jx = (i === 0 || i === nx) ? 0 : (rnd() - 0.5) * cell * 0.58;
      const jy = (j === 0 || j === ny) ? 0 : (rnd() - 0.5) * cell * 0.58;
      row.push([i * W / nx + jx, j * H / ny + jy]);
    }
    pts.push(row);
  }
  const polyFill = (poly, c) => {
    let cx = 0, cy = 0;
    for (const p of poly) { cx += p[0]; cy += p[1]; }
    cx /= poly.length; cy /= poly.length;
    g.fillStyle = c;
    g.beginPath();
    for (let k = 0; k < poly.length; k++) {
      const x = cx + (poly[k][0] - cx) * 0.84, y = cy + (poly[k][1] - cy) * 0.84;
      if (k) g.lineTo(x, y); else g.moveTo(x, y);
    }
    g.closePath();
    g.fill();
  };
  for (let j = 0; j < ny; j++) {
    for (let i = 0; i < nx; i++) {
      const a = pts[j][i], b = pts[j][i + 1], c = pts[j + 1][i + 1], d = pts[j + 1][i];
      polyFill([a, b, c], cols[Math.floor(rnd() * cols.length) % cols.length]);
      polyFill([a, c, d], cols[Math.floor(rnd() * cols.length) % cols.length]);
    }
  }
}

/* Stepped Andean chakana cross + Tabist Tifinagh (Yaz) geometric painter (0 English) */
function tbf_chakanaYazPaint(g, W, H, bgCol, stepCol, goldCol, inkCol) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  const pad = Math.max(3, Math.min(W, H) * 0.08);
  g.strokeStyle = goldCol;
  g.lineWidth = Math.max(1.5, Math.min(W, H) * 0.035);
  g.strokeRect(pad, pad, W - pad * 2, H - pad * 2);
  const cx = W * 0.5, cy = H * 0.5, rx = Math.min(W, H) * 0.34;
  /* 3-step chakana cross */
  g.fillStyle = stepCol;
  g.fillRect(cx - rx * 0.36, cy - rx, rx * 0.72, rx * 2);
  g.fillRect(cx - rx, cy - rx * 0.36, rx * 2, rx * 0.72);
  g.fillRect(cx - rx * 0.68, cy - rx * 0.68, rx * 1.36, rx * 1.36);
  g.fillStyle = bgCol;
  g.beginPath(); g.arc(cx, cy, rx * 0.34, 0, Math.PI * 2); g.fill();
  /* Tifinagh Yaz glyph inside central ring */
  g.strokeStyle = inkCol;
  g.lineWidth = Math.max(2, rx * 0.11);
  g.lineCap = 'round';
  g.beginPath();
  g.moveTo(cx, cy - rx * 0.24); g.lineTo(cx, cy + rx * 0.24);
  g.moveTo(cx - rx * 0.20, cy - rx * 0.20);
  g.quadraticCurveTo(cx, cy - rx * 0.04, cx + rx * 0.20, cy - rx * 0.20);
  g.moveTo(cx - rx * 0.20, cy + rx * 0.20);
  g.quadraticCurveTo(cx, cy + rx * 0.04, cx + rx * 0.20, cy + rx * 0.20);
  g.stroke();
}

function tbf_ganchCarvePaint(g, W, H, whiteCol, shadowCol, tealCol) {
  g.fillStyle = whiteCol;
  g.fillRect(0, 0, W, H);
  g.strokeStyle = shadowCol;
  g.lineWidth = Math.max(1.5, Math.min(W, H) * 0.03);
  g.strokeRect(W * 0.06, H * 0.06, W * 0.88, H * 0.88);
  const cx = W * 0.5, cy = H * 0.52, R = Math.min(W, H) * 0.34;
  /* 8-point Khivan ganch star medallion */
  for (let rot = 0; rot < 2; rot++) {
    g.save();
    g.translate(cx, cy);
    g.rotate(rot * Math.PI / 4);
    g.fillStyle = rot ? whiteCol : shadowCol;
    g.fillRect(-R * 0.72, -R * 0.72, R * 1.44, R * 1.44);
    g.restore();
  }
  g.fillStyle = tealCol;
  g.beginPath(); g.arc(cx, cy, R * 0.24, 0, Math.PI * 2); g.fill();
}

function tbf_ring(F, x, y, z, R, rTube, col, fam, segs) {
  const n = segs || 16, pts = [];
  for (let i = 0; i <= n; i++) {
    const a = (i / n) * F.TAU;
    pts.push([x + Math.cos(a) * R, y, z + Math.sin(a) * R]);
  }
  F.tube(pts, rTube, col, fam, { seg: 8 });
}

/* 1. tabisti_common_ustun_diwan */
FURN({
  key: 'tabisti_common_ustun_diwan', name: 'Carved elm ustun-baluster ayvan diwan with chakana cushions',
  culture: 'tabisti', tier: 'common', type: 'seating', role: 'divan', setting: 'both',
  rooms: ['living', 'hall', 'study', 'antechamber', 'courtyard', 'inn'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'cloth', 'ceramic', 'bronze'], w: 2.04, d: 0.88, h: 0.94, variants: 2,
  build: function (F) {
    /* Khivan bulb-base ustun legs & carved lattice apron */
    for (const sx of [-0.92, -0.31, 0.31, 0.92]) for (const sz of [-0.36, 0.36]) {
      F.lathe(sx, 0, sz, [[0.052, 0], [0.068, 0.06], [0.036, 0.14], [0.048, 0.24]], 0, F.col('elmCarved'), 'wood', { nu: 12 });
    }
    F.box(0, 0.22, 0, 2.00, 0.10, 0.84, 0, F.col('elmCarved'), 'wood');
    /* Zsolnay tile front frieze */
    const mos = [F.css(F.col('zsolnayTeal')), F.css(F.col('zsolnayCobalt')), F.css(F.col('zsolnayGold')), F.css(F.col('zsolnayEmerald'))];
    F.decal(0, 0.23, 0.425, 1.84, 0.08, 0, 'tb_diwan_frieze_' + F.variant, function (g, W, H) {
      tbf_trencadisPaint(g, W, H, mos, F.css(F.col('ganchWhite')), 17 + F.variant);
    }, 'ceramic');
    /* tufted mattress, chakana back pillows & brass-capped corner ustun posts */
    F.pillow(0, 0.38, 0.02, 1.92, 0.12, 0.78, 0, F.col(F.variant ? 'silkTeal' : 'silkCrimson'), 'cloth', { side: 0.45, puff: 0.45 });
    F.box(0, 0.32, -0.39, 1.96, 0.54, 0.06, 0, F.col('elmCarved'), 'wood');
    for (const sx of [-0.95, 0.95]) {
      F.lathe(sx, 0.32, -0.39, [[0.044, 0], [0.058, 0.12], [0.032, 0.46], [0.052, 0.56]], 0, F.col('elmLight'), 'wood', { nu: 12 });
      F.ball(sx, 0.90, -0.39, 0.038, F.col('brassWrought'), 'bronze');
      F.bolster(sx * 0.86, 0.50, 0.05, 0.64, 0.09, F.TAU / 4, F.col('silkSaffron'), 'cloth');
    }
    for (let i = 0; i < 3; i++) {
      F.pillow(-0.56 + i * 0.56, 0.60, -0.24, 0.48, 0.36, 0.16, 0, F.col(i === 1 ? 'silkIndigo' : 'silkSaffron'), 'cloth', { rx: -1.35, side: 0.35 });
    }
  }
});

/* 2. tabisti_common_kundal_low_table */
FURN({
  key: 'tabisti_common_kundal_low_table', name: 'Octagonal kundal gilt-relief and Zsolnay tea dastarkhan table',
  culture: 'tabisti', tier: 'common', type: 'table', role: 'table', setting: 'both',
  rooms: ['living', 'hall', 'study', 'bedroom', 'inn', 'tavern', 'cottage'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'ceramic', 'bronze', 'gold'], w: 1.06, d: 1.06, h: 0.66, variants: 2,
  build: function (F) {
    /* octagonal carved elm base with scalloped arches */
    for (let k = 0; k < 8; k++) {
      const a = (k / 8) * F.TAU + F.TAU / 16;
      F.lathe(Math.cos(a) * 0.40, 0, Math.sin(a) * 0.40, [[0.038, 0], [0.050, 0.08], [0.030, 0.28], [0.044, 0.38]], 0, F.col('elmCarved'), 'wood', { nu: 10 });
    }
    F.frustum(0, 0.14, 0, 0.42, 0.44, 0.24, 0, F.col('elmCarved'), 'wood', 8);
    F.frustum(0, 0.38, 0, 0.51, 0.52, 0.06, 0, F.col('walnutDeep'), 'wood', 8);
    /* inlaid Zsolnay eosin tile medallion & brass tea ewer */
    F.cyl(0, 0.44, 0, 0.36, 0.015, 0, F.col(F.variant ? 'zsolnayEmerald' : 'zsolnayTeal'), 'ceramic');
    tbf_ring(F, 0, 0.45, 0, 0.37, 0.012, F.col('zsolnayGold'), 'gold', 16);
    F.lathe(0.06, 0.455, -0.04, [[0.045, 0], [0.075, 0.06], [0.035, 0.14], [0.025, 0.18]], 0, F.col('brassWrought'), 'bronze', { nu: 12 });
  }
});

/* 3. tabisti_common_ganch_niche_cupboard — HARD LAW: soluble white ganch strictly indoors! */
FURN({
  key: 'tabisti_common_ganch_niche_cupboard', name: 'Carved white ganch gypsum muqarnas niche-cupboard',
  culture: 'tabisti', tier: 'common', type: 'storage', role: 'cupboard', setting: 'indoor',
  rooms: ['living', 'bedroom', 'study', 'hall', 'kitchen', 'cottage'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['plaster', 'timber', 'ceramic', 'bronze'], w: 1.24, d: 0.44, h: 1.84, variants: 2,
  build: function (F) {
    /* indoor-only carved white ganch architectural wall frame */
    F.box(0, 0, -0.01, 1.22, 0.12, 0.42, 0, F.col('ganchShadow'), 'plaster');
    F.box(0, 0.12, -0.01, 1.20, 0.64, 0.40, 0, F.col('ganchWhite'), 'plaster');
    /* lower carved elm double cupboard doors with brass Yaz pulls */
    for (const sx of [-0.27, 0.27]) {
      F.box(sx, 0.18, 0.195, 0.48, 0.52, 0.03, 0, F.col('elmCarved'), 'wood');
      F.ball(sx * 0.28, 0.44, 0.22, 0.020, F.col('brassWrought'), 'bronze');
    }
    /* upper ganch display niches & carved medallion back-panel */
    F.box(0, 0.76, -0.14, 1.20, 0.96, 0.14, 0, F.col('ganchWhite'), 'plaster');
    for (const sx of [-0.54, 0.54]) F.box(sx, 0.76, -0.01, 0.12, 0.96, 0.40, 0, F.col('ganchWhite'), 'plaster');
    F.box(0, 1.24, 0.00, 0.96, 0.04, 0.36, 0, F.col('ganchShadow'), 'plaster');
    F.box(0, 1.72, -0.01, 1.24, 0.12, 0.42, 0, F.col('ganchWhite'), 'plaster');
    const cW = F.css(F.col('ganchWhite')), cS = F.css(F.col('ganchShadow')), cT = F.css(F.col('zsolnayTeal'));
    F.decal(0, 1.28, -0.065, 0.92, 0.42, 0, 'tb_ganch_star_' + F.variant, function (g, W, H) {
      tbf_ganchCarvePaint(g, W, H, cW, cS, cT);
    }, 'plaster');
    /* Zsolnay lusterware rosewater flask & bowl inside lower niche */
    F.lathe(-0.22, 0.78, 0.04, [[0.05, 0], [0.095, 0.10], [0.04, 0.24], [0.05, 0.30]], 0, F.col('zsolnayTeal'), 'ceramic', { nu: 14 });
    F.lathe(0.20, 0.78, 0.04, [[0.06, 0], [0.12, 0.07], [0.11, 0.13]], 0, F.col('zsolnayCobalt'), 'ceramic', { nu: 14 });
  }
});

/* 4. tabisti_common_chakana_bolster_bed */
FURN({
  key: 'tabisti_common_chakana_bolster_bed', name: 'Carved elm charpoy bedstead with chakana silk quilt and bolsters',
  culture: 'tabisti', tier: 'common', type: 'bed', role: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'inn', 'living', 'barracks'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'cloth', 'bronze'], w: 1.22, d: 2.02, h: 0.88, variants: 2,
  build: function (F) {
    for (const sx of [-0.54, 0.54]) for (const sz of [-0.92, 0.92]) {
      const hPost = sz < 0 ? 0.84 : 0.52;
      F.lathe(sx, 0, sz, [[0.055, 0], [0.068, 0.08], [0.038, 0.22], [0.046, hPost * 0.85], [0.028, hPost]], 0, F.col('elmCarved'), 'wood', { nu: 12 });
      F.ball(sx, hPost + 0.02, sz, 0.032, F.col('brassWrought'), 'bronze');
    }
    F.box(0, 0.24, 0, 1.16, 0.12, 1.94, 0, F.col('elmCarved'), 'wood');
    F.box(0, 0.36, -0.92, 1.12, 0.42, 0.05, 0, F.col('elmLight'), 'wood');
    const cBg = F.css(F.col('silkIndigo')), cSt = F.css(F.col('silkCrimson')),
      cGd = F.css(F.col('silkSaffron')), cInk = F.css(F.col('linenIvory'));
    F.decal(0, 0.40, -0.89, 0.98, 0.34, 0, 'tb_bed_headboard_' + F.variant, function (g, W, H) {
      tbf_chakanaYazPaint(g, W, H, cBg, cSt, cGd, cInk);
    }, 'cloth');
    F.pillow(0, 0.42, 0.02, 1.10, 0.14, 1.82, 0, F.col('linenIvory'), 'cloth', { side: 0.4, puff: 0.35 });
    F.pillow(0, 0.49, 0.22, 1.08, 0.08, 1.24, 0, F.col(F.variant ? 'silkTeal' : 'silkCrimson'), 'cloth', { puff: 0.4 });
    F.bolster(0, 0.54, -0.68, 0.96, 0.10, 0, F.col('silkSaffron'), 'cloth');
  }
});

/* 5. tabisti_common_pierced_brass_lantern — Clean Geomancer-wired Zsolnay electric & brass lamp */
FURN({
  key: 'tabisti_common_pierced_brass_lantern', name: 'Geomancer-wired pierced brass and Zsolnay standard lamp',
  culture: 'tabisti', tier: 'common', type: 'lamp', role: 'lamp', setting: 'both',
  rooms: ['living', 'hall', 'bedroom', 'study', 'court', 'inn', 'shop', 'tavern'], anchor: 'floor', clearance: {},
  materials: ['bronze', 'ceramic', 'glass', 'emissive'], w: 0.48, d: 0.56, h: 1.68, variants: 2,
  build: function (F) {
    /* weighted Zsolnay-collared brass floor standard with clean braided brass conduit */
    F.lathe(0, 0, 0, [[0.21, 0], [0.22, 0.04], [0.14, 0.12], [0.06, 0.22]], 0, F.col('brassWrought'), 'bronze', { nu: 16 });
    F.lathe(0, 0.22, 0, [[0.07, 0], [0.09, 0.10], [0.05, 0.22]], 0, F.col('zsolnayTeal'), 'ceramic', { nu: 14 });
    F.cyl(0, 0.44, 0, 0.020, 0.96, 0, F.col('brassWrought'), 'bronze');
    /* shepherd's-crook wired gooseneck suspending pierced brass & eosin-glass lantern */
    F.tube([[0, 1.38, 0], [0, 1.62, 0.04], [0, 1.65, 0.13], [0, 1.52, 0.16]], 0.016, F.col('brassWrought'), 'bronze', { seg: 9 });
    F.lathe(0, 1.42, 0.16, [[0.14, 0], [0.09, 0.08], [0.03, 0.12]], 0, F.col('zsolnayEmerald'), 'ceramic', { nu: 14 });
    F.cyl(0, 1.40, 0.16, 0.085, 0.025, 0, F.col('crystalCyan'), 'glass');
    F.lathe(0, 1.22, 0.16, [[0.04, 0], [0.11, 0.09], [0.11, 0.18], [0.08, 0.21]], 0, F.col('electricWarm'), 'glow', { nu: 14 });
    tbf_ring(F, 0, 1.34, 0.16, 0.125, 0.010, F.col('brassDark'), 'bronze', 14);
    F.lamp(0, 1.32, 0.16, 0.85, 7);
  }
});

/* 6. tabisti_common_trencadis_jar_cooler */
FURN({
  key: 'tabisti_common_trencadis_jar_cooler', name: 'Evaporative clay water-jar stand with trencadis splash-back',
  culture: 'tabisti', tier: 'common', type: 'storage', role: 'pots', setting: 'both',
  rooms: ['kitchen', 'larder', 'living', 'courtyard', 'cottage', 'inn'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['stone', 'ceramic', 'terracotta', 'timber', 'bronze'], w: 1.04, d: 0.56, h: 1.28, variants: 2,
  build: function (F) {
    F.box(0, 0, -0.01, 1.02, 0.14, 0.52, 0, F.col('basaltPlinth'), 'stone');
    F.box(0, 0.14, -0.21, 1.00, 1.08, 0.10, 0, F.col('sandstoneWarm'), 'stone');
    F.hipRoof(0, 1.22, -0.21, 1.04, 0.06, 0.14, 0, F.col('zsolnayTeal'), 'ceramic');
    const mos = [F.css(F.col('zsolnayTeal')), F.css(F.col('zsolnayCobalt')), F.css(F.col('zsolnayGold')), F.css(F.col('zsolnayPlum'))];
    F.decal(0, 0.50, -0.155, 0.88, 0.66, 0, 'tb_cooler_trenc_' + F.variant, function (g, W, H) {
      tbf_trencadisPaint(g, W, H, mos, F.css(F.col('ganchWhite')), 43 + F.variant);
    }, 'ceramic');
    /* carved elm ring-bench cradling two porous evaporative amphorae */
    for (const sx of [-0.42, 0.42]) for (const sz of [-0.12, 0.20]) {
      F.cyl(sx, 0.14, sz, 0.030, 0.38, 0, F.col('elmCarved'), 'wood');
    }
    F.box(0, 0.48, 0.04, 0.94, 0.05, 0.40, 0, F.col('elmCarved'), 'wood');
    for (const sx of [-0.24, 0.24]) {
      F.lathe(sx, 0.30, 0.04, [[0.04, 0], [0.16, 0.18], [0.17, 0.36], [0.09, 0.50], [0.11, 0.56]], 0, F.col('clayCooler'), 'terracotta', { nu: 16 });
      F.cone(sx, 0.86, 0.04, 0.095, 0.07, 0, F.col('brassWrought'), 'bronze');
    }
  }
});

/* 7. tabisti_common_tifinagh_tapestry */
FURN({
  key: 'tabisti_common_tifinagh_tapestry', name: 'Silk and wool chakana-and-Tifinagh wall tapestry',
  culture: 'tabisti', tier: 'common', type: 'banner', role: 'tapestry', setting: 'indoor',
  rooms: ['living', 'hall', 'bedroom', 'study', 'court', 'antechamber'], anchor: 'wall', hung: 'top', clearance: {},
  materials: ['cloth', 'timber', 'bronze', 'rope'], w: 1.46, d: 0.12, h: 1.34, variants: 2,
  build: function (F) {
    F.rod(-0.70, 1.28, -0.02, 0.70, 1.28, -0.02, 0.024, F.col('elmCarved'), 'wood');
    for (const sx of [-0.71, 0.71]) {
      F.ball(sx, 1.28, -0.02, 0.032, F.col('brassWrought'), 'bronze');
      F.box(sx * 0.78, 0.18, -0.045, 0.05, 1.10, 0.03, 0, F.col('elmCarved'), 'wood');
    }
    F.box(0, 0.10, -0.025, 1.28, 1.16, 0.022, 0, F.col('silkCrimson'), 'cloth');
    const cBg = F.css(F.col(F.variant ? 'silkIndigo' : 'silkCrimson')), cSt = F.css(F.col('silkTeal')),
      cGd = F.css(F.col('silkSaffron')), cInk = F.css(F.col('linenIvory'));
    F.decal(0, 0.14, -0.010, 1.20, 1.08, 0, 'tb_tifinagh_tap_' + F.variant, function (g, W, H) {
      tbf_chakanaYazPaint(g, W, H, cBg, cSt, cGd, cInk);
    }, 'cloth');
    for (let f = 0; f < 9; f++) {
      F.cyl(-0.56 + f * 0.14, 0.01, -0.025, 0.009, 0.09, 0, F.col('silkSaffron'), 'rope');
    }
  }
});

/* 8. tabisti_court_shadirvan_room_basin */
FURN({
  key: 'tabisti_court_shadirvan_room_basin', name: 'Octagonal Zsolnay trencadis indoor shadirvan cooling basin',
  culture: 'tabisti', tier: 'court', type: 'fountain', role: 'fountain', setting: 'both',
  rooms: ['court', 'hall', 'courtyard', 'antechamber', 'living'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['stone', 'ceramic', 'bronze', 'glass'], w: 1.52, d: 1.52, h: 1.22, variants: 2,
  build: function (F) {
    /* 8-sided basalt & Zsolnay mosaic pool curb */
    F.frustum(0, 0, 0, 0.74, 0.75, 0.10, 0, F.col('basaltPlinth'), 'stone', 8);
    F.frustum(0, 0.10, 0, 0.72, 0.74, 0.28, 0, F.col('zsolnayTeal'), 'ceramic', 8);
    const mos = [F.css(F.col('zsolnayTeal')), F.css(F.col('zsolnayEmerald')), F.css(F.col('zsolnayGold')), F.css(F.col('zsolnayCobalt'))];
    for (let k = 0; k < 4; k++) {
      const a = k * F.TAU / 4;
      F.decal(Math.sin(a) * 0.695, 0.12, Math.cos(a) * 0.695, 0.46, 0.22, a, 'tb_shad_side_' + F.variant, function (g, W, H) {
        tbf_trencadisPaint(g, W, H, mos, F.css(F.col('ganchWhite')), 61 + F.variant);
      }, 'ceramic');
    }
    /* spring water sheet & tiered eosin-glaze lotus riser with wrought-brass Yaz finial */
    F.cyl(0, 0.33, 0, 0.62, 0.03, 0, F.col('springWater'), 'glass');
    F.lathe(0, 0.34, 0, [[0.18, 0], [0.11, 0.22], [0.28, 0.34], [0.24, 0.40], [0.08, 0.56], [0.16, 0.68], [0.05, 0.78]],
      0, F.col('zsolnayEmerald'), 'ceramic', { nu: 20, lobes: { n: 8, amp: 0.05 } });
    F.cyl(0, 1.12, 0, 0.018, 0.10, 0, F.col('brassWrought'), 'bronze');
    tbf_ring(F, 0, 1.16, 0, 0.045, 0.010, F.col('brassWrought'), 'bronze', 12);
  }
});

/* 9. tabisti_court_ahedman_throne_divan */
FURN({
  key: 'tabisti_court_ahedman_throne_divan', name: 'Ahedman high-canopy carved elm and Zsolnay court throne-divan',
  culture: 'tabisti', tier: 'court', type: 'seating', role: 'throne', setting: 'indoor',
  rooms: ['court', 'hall', 'antechamber'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['timber', 'ceramic', 'cloth', 'bronze', 'gold'], w: 1.78, d: 0.96, h: 1.92, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.01, 1.76, 0.12, 0.92, 0, F.col('walnutDeep'), 'wood');
    F.box(0, 0.12, -0.02, 1.66, 0.28, 0.84, 0, F.col('elmCarved'), 'wood');
    F.pillow(0, 0.47, 0.02, 1.50, 0.14, 0.74, 0, F.col('silkCrimson'), 'cloth', { side: 0.45, puff: 0.45 });
    for (const sx of [-0.62, 0.62]) F.bolster(sx, 0.58, 0.04, 0.64, 0.095, F.TAU / 4, F.col('silkSaffron'), 'cloth');
    /* four slender Khivan ustun canopy columns & scalloped crown arch */
    for (const sx of [-0.76, 0.76]) for (const sz of [-0.38, 0.36]) {
      F.lathe(sx, 0.40, sz, [[0.052, 0], [0.066, 0.10], [0.034, 0.58], [0.032, 1.22], [0.058, 1.36]], 0, F.col('elmCarved'), 'wood', { nu: 12 });
    }
    F.box(0, 0.40, -0.40, 1.54, 1.34, 0.06, 0, F.col('walnutDeep'), 'wood');
    const cBg = F.css(F.col('zsolnayCobalt')), cSt = F.css(F.col('zsolnayTeal')),
      cGd = F.css(F.col('zsolnayGold')), cInk = F.css(F.col('ganchWhite'));
    F.decal(0, 0.62, -0.365, 1.24, 0.94, 0, 'tb_ahedman_back', function (g, W, H) {
      tbf_chakanaYazPaint(g, W, H, cBg, cSt, cGd, cInk);
    }, 'ceramic');
    F.box(0, 1.74, -0.01, 1.74, 0.10, 0.88, 0, F.col('elmCarved'), 'wood');
    F.hipRoof(0, 1.84, -0.01, 1.66, 0.08, 0.82, 0, F.col('zsolnayGold'), 'gold');
    F.ball(0, 1.90, 0.38, 0.035, F.col('brassWrought'), 'bronze');
  }
});

/* 10. tabisti_court_kashi_book_lectern */
FURN({
  key: 'tabisti_court_kashi_book_lectern', name: 'Folding carved-walnut lawh book-lectern and kashi scribe desk',
  culture: 'tabisti', tier: 'court', type: 'desk', role: 'desk', setting: 'indoor',
  rooms: ['study', 'temple', 'hall', 'court', 'bedroom'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'ceramic', 'cloth', 'bronze'], w: 1.14, d: 0.68, h: 0.86, variants: 2,
  build: function (F) {
    for (const sx of [-0.48, 0.48]) for (const sz of [-0.26, 0.26]) {
      F.lathe(sx, 0, sz, [[0.042, 0], [0.052, 0.08], [0.032, 0.62], [0.044, 0.70]], 0, F.col('walnutDeep'), 'wood', { nu: 10 });
    }
    F.box(0, 0.68, 0, 1.10, 0.06, 0.64, 0, F.col('elmCarved'), 'wood');
    F.box(0, 0.56, 0, 1.00, 0.12, 0.54, 0, F.col('elmLight'), 'wood');
    const mos = [F.css(F.col('zsolnayCobalt')), F.css(F.col('zsolnayTeal')), F.css(F.col('zsolnayGold'))];
    F.decal(0, 0.57, 0.275, 0.92, 0.09, 0, 'tb_lectern_kashi', function (g, W, H) {
      tbf_trencadisPaint(g, W, H, mos, F.css(F.col('ganchWhite')), 73);
    }, 'ceramic');
    /* X-frame rahl / lawh folding lectern cradling open Tifinagh codex */
    F.beam(-0.18, 0.74, -0.02, 0.16, 0.85, -0.02, 0.04, 0.34, F.col('walnutDeep'), 'wood');
    F.beam(0.18, 0.74, -0.02, -0.16, 0.85, -0.02, 0.04, 0.34, F.col('walnutDeep'), 'wood');
    F.beam(-0.12, 0.84, -0.02, 0.0, 0.79, -0.02, 0.02, 0.28, F.col('linenIvory'), 'cloth');
    F.beam(0.12, 0.84, -0.02, 0.0, 0.79, -0.02, 0.02, 0.28, F.col('linenIvory'), 'cloth');
    F.lathe(0.36, 0.74, -0.12, [[0.035, 0], [0.045, 0.05], [0.028, 0.09]], 0, F.col('brassWrought'), 'bronze', { nu: 10 });
  }
});

/* 11. tabisti_sacred_crystal_ring_brazier */
FURN({
  key: 'tabisti_sacred_crystal_ring_brazier', name: 'Abyssal halite-crystal crown and tin-mirror ring brazier',
  culture: 'tabisti', tier: 'court', type: 'brazier', role: 'brazier', setting: 'both', job: 'worship',
  rooms: ['temple', 'shrine', 'court', 'hall'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['stone', 'bronze', 'metal', 'glass', 'emissive'], w: 0.94, d: 0.94, h: 1.18, variants: 2,
  build: function (F) {
    F.frustum(0, 0, 0, 0.42, 0.34, 0.18, 0, F.col('basaltPlinth'), 'stone', 8);
    F.lathe(0, 0.18, 0, [[0.30, 0], [0.16, 0.24], [0.36, 0.46], [0.40, 0.56], [0.34, 0.56]],
      0, F.col('brassWrought'), 'bronze', { nu: 18 });
    /* ring of angled tin-mirror reflector vanes */
    tbf_ring(F, 0, 0.84, 0, 0.38, 0.016, F.col('brassWrought'), 'bronze', 16);
    for (let k = 0; k < 6; k++) {
      const a = (k / 6) * F.TAU;
      F.rod(Math.cos(a) * 0.34, 0.72, Math.sin(a) * 0.34, Math.cos(a) * 0.38, 0.84, Math.sin(a) * 0.38, 0.010, F.col('brassDark'), 'bronze');
      F.box(Math.cos(a) * 0.38, 0.80, Math.sin(a) * 0.38, 0.10, 0.12, 0.015, -a + F.TAU / 4, F.col('tinMirror'), 'metal');
    }
    /* glowing oil firebed & pulsing cyan halite crystal spires */
    F.ell(0, 0.74, 0, 0.28, 0.05, 0.28, 0, F.col('emberGlow'), 'glow');
    for (let c = 0; c < 5; c++) {
      const a = c * 1.25, rr = c === 0 ? 0 : 0.11;
      const ch = c === 0 ? 0.38 : 0.24 + (c % 2) * 0.05;
      F.cone(Math.cos(a) * rr, 0.76, Math.sin(a) * rr, 0.055, ch, a, F.col(c === 0 ? 'crystalCyan' : 'crystalWhite'), c === 0 ? 'glow' : 'glass');
    }
    F.lamp(0, 0.96, 0, 0.9, 8);
  }
});

/* 12. tabisti_work_tinmirror_repousse_bench */
FURN({
  key: 'tabisti_work_tinmirror_repousse_bench', name: 'Tin-mirror repousse pitch-bowl and chasing workbench',
  culture: 'tabisti', tier: 'common', type: 'workstation', role: 'workbench', setting: 'both', job: 'smithing',
  rooms: ['workshop', 'smithy', 'shop', 'yard'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['timber', 'metal', 'bronze', 'lacquer'], w: 1.48, d: 0.76, h: 0.92, variants: 1,
  build: function (F) {
    for (const sx of [-0.64, 0.64]) for (const sz of [-0.30, 0.30]) {
      F.box(sx, 0, sz, 0.09, 0.74, 0.09, 0, F.col('elmCarved'), 'wood');
    }
    F.box(0, 0.22, 0, 1.36, 0.05, 0.62, 0, F.col('elmLight'), 'wood');
    F.box(0, 0.74, 0, 1.46, 0.07, 0.74, 0, F.col('elmCarved'), 'wood');
    /* hemispherical abyss-pitch chasing bowl holding bright tin-mirror disc */
    F.lathe(-0.28, 0.81, 0.02, [[0.14, 0], [0.19, 0.06], [0.17, 0.11]], 0, F.col('abyssLacquer'), 'lacquer', { nu: 16 });
    F.cyl(-0.28, 0.91, 0.02, 0.13, 0.012, 0, F.col('tinMirror'), 'metal');
    /* polished repousse mirror-shield & rack of brass chasing punches */
    F.cyl(0.26, 0.81, -0.02, 0.18, 0.020, 0, F.col('tinMirror'), 'metal');
    F.dome(0.26, 0.83, -0.02, 0.055, 0.035, 0, F.col('brassWrought'), 'bronze');
    F.box(-0.02, 0.81, -0.24, 0.42, 0.09, 0.10, 0, F.col('walnutDeep'), 'wood');
    for (let p = 0; p < 5; p++) {
      F.cyl(-0.16 + p * 0.07, 0.84, -0.24, 0.008, 0.08, 0, F.col('brassDark'), 'bronze');
    }
  }
});

/* 13. tabisti_work_trencadis_glaze_wheel */
FURN({
  key: 'tabisti_work_trencadis_glaze_wheel', name: 'Zsolnay lusterware kick-wheel and eosin glaze-jar bench',
  culture: 'tabisti', tier: 'common', type: 'workstation', role: 'wheel', setting: 'both', job: 'pottery',
  rooms: ['workshop', 'yard', 'shop'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['timber', 'stone', 'ceramic', 'terracotta'], w: 1.32, d: 0.86, h: 0.96, variants: 2,
  build: function (F) {
    for (const sx of [-0.56, 0.56]) for (const sz of [-0.34, 0.34]) {
      F.cyl(sx, 0, sz, 0.042, 0.72, 0, F.col('elmCarved'), 'wood');
    }
    F.box(0.24, 0.68, 0, 0.72, 0.06, 0.74, 0, F.col('elmLight'), 'wood');
    F.box(-0.36, 0.44, -0.28, 0.36, 0.06, 0.22, 0, F.col('elmCarved'), 'wood');
    /* lower heavy stone flywheel, iron/wood spindle & upper wheelhead with wet Zsolnay vase */
    F.cyl(-0.28, 0.08, 0.04, 0.30, 0.07, 0, F.col('basaltPlinth'), 'stone');
    F.cyl(-0.28, 0.15, 0.04, 0.024, 0.56, 0, F.col('walnutDeep'), 'wood');
    F.cyl(-0.28, 0.71, 0.04, 0.19, 0.03, 0, F.col('elmCarved'), 'wood');
    F.lathe(-0.28, 0.74, 0.04, [[0.06, 0], [0.11, 0.08], [0.05, 0.18], [0.07, 0.22]], 0, F.col('zsolnayTeal'), 'ceramic', { nu: 16 });
    /* three eosin glaze pots & mosaic shard tray */
    const glz = ['zsolnayEmerald', 'zsolnayCobalt', 'zsolnayGold'];
    for (let i = 0; i < 3; i++) {
      F.lathe(0.14 + i * 0.18, 0.74, -0.16, [[0.045, 0], [0.065, 0.06], [0.055, 0.12]], 0, F.col(glz[i]), 'ceramic', { nu: 12 });
    }
    F.box(0.28, 0.74, 0.14, 0.44, 0.05, 0.26, 0, F.col('clayCooler'), 'terracotta');
  }
});

/* 14. tabisti_work_abysslac_varnish_rack */
FURN({
  key: 'tabisti_work_abysslac_varnish_rack', name: 'Dust-screened abyss-lacquer curing rack and resin pots',
  culture: 'tabisti', tier: 'common', type: 'rack', role: 'rack', setting: 'indoor', job: 'alchemy',
  rooms: ['workshop', 'storage', 'shop'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'lacquer', 'cloth', 'ceramic'], w: 1.26, d: 0.48, h: 1.72, variants: 1,
  build: function (F) {
    for (const sx of [-0.56, 0.56]) for (const sz of [-0.19, 0.19]) {
      F.box(sx, 0, sz, 0.07, 1.68, 0.07, 0, F.col('walnutDeep'), 'wood');
    }
    /* dampened linen dust-curtain backing */
    F.box(0, 0.12, -0.21, 1.16, 1.52, 0.025, 0, F.col('linenIvory'), 'cloth');
    for (let s = 0; s < 4; s++) {
      const y = 0.22 + s * 0.42;
      F.box(0, y, 0, 1.18, 0.04, 0.42, 0, F.col('elmCarved'), 'wood');
      for (let b = 0; b < 3; b++) {
        const bx = -0.34 + b * 0.34;
        if (s < 3) {
          F.lathe(bx, y + 0.04, 0, [[0.06, 0], [0.11, 0.07], [0.10, 0.14]], 0,
            F.col((s + b) % 2 ? 'abyssLacquer' : 'lacquerCrimson'), 'lacquer', { nu: 14 });
        } else {
          F.lathe(bx, y + 0.04, 0, [[0.05, 0], [0.08, 0.08], [0.06, 0.18]], 0, F.col('zsolnayPlum'), 'ceramic', { nu: 12 });
        }
      }
    }
  }
});

/* 15. tabisti_trade_zsolnay_spice_counter */
FURN({
  key: 'tabisti_trade_zsolnay_spice_counter', name: 'Zsolnay trencadis bazaar counter with stepped spice-cone bins',
  culture: 'tabisti', tier: 'common', type: 'counter', role: 'counter', setting: 'both', job: 'trading',
  rooms: ['shop', 'market', 'kitchen', 'tavern', 'inn'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'stone', 'ceramic', 'food', 'bronze'], w: 1.82, d: 0.84, h: 1.08, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 1.78, 0.12, 0.80, 0, F.col('basaltPlinth'), 'stone');
    F.box(0, 0.12, 0, 1.76, 0.68, 0.76, 0, F.col('elmCarved'), 'wood');
    F.box(0, 0.80, 0, 1.82, 0.06, 0.84, 0, F.col('walnutDeep'), 'wood');
    const mos = [F.css(F.col('zsolnayTeal')), F.css(F.col('zsolnayCobalt')), F.css(F.col('zsolnayGold')), F.css(F.col('zsolnayEmerald'))];
    F.decal(0, 0.18, 0.385, 1.62, 0.54, 0, 'tb_spice_counter_' + F.variant, function (g, W, H) {
      tbf_trencadisPaint(g, W, H, mos, F.css(F.col('ganchWhite')), 91 + F.variant);
    }, 'ceramic');
    /* four glazed ceramic spice bowls heaped with conical saffron, sumac, salt & indigo mounds */
    const spCols = ['spiceSaffron', 'spiceSumac', 'spiceSalt', 'zsolnayEmerald'];
    for (let i = 0; i < 4; i++) {
      const x = -0.56 + i * 0.28;
      F.lathe(x, 0.86, 0.08, [[0.08, 0], [0.12, 0.05], [0.11, 0.09]], 0, F.col('zsolnayTeal'), 'ceramic', { nu: 14 });
      F.cone(x, 0.93, 0.08, 0.095, 0.12, 0, F.col(spCols[i]), 'food');
    }
    /* brass merchant balance on right */
    F.cyl(0.58, 0.86, -0.06, 0.014, 0.20, 0, F.col('brassWrought'), 'bronze');
    F.rod(0.44, 1.05, -0.06, 0.72, 1.05, -0.06, 0.009, F.col('brassWrought'), 'bronze');
  }
});

/* 16. tabisti_trade_silk_tocapu_bolt_rack */
FURN({
  key: 'tabisti_trade_silk_tocapu_bolt_rack', name: 'Stepped elm draper stand of rolled tocapu and abyss-dyed silk bolts',
  culture: 'tabisti', tier: 'common', type: 'rack', role: 'rack', setting: 'both', job: 'weaving',
  rooms: ['shop', 'market', 'workshop', 'storage', 'bedroom'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'cloth', 'bronze'], w: 1.34, d: 0.62, h: 1.54, variants: 2,
  build: function (F) {
    for (const sx of [-0.58, 0.58]) {
      F.box(sx, 0, 0, 0.08, 0.10, 0.58, 0, F.col('elmCarved'), 'wood');
      F.rod(sx, 0.08, 0.24, sx, 1.48, -0.18, 0.032, F.col('elmCarved'), 'wood');
      F.rod(sx, 0.08, -0.24, sx, 1.48, -0.18, 0.030, F.col('elmCarved'), 'wood');
      F.ball(sx, 1.50, -0.18, 0.034, F.col('brassWrought'), 'bronze');
    }
    const boltCols = ['silkCrimson', 'silkSaffron', 'silkTeal', 'silkIndigo'];
    for (let r = 0; r < 4; r++) {
      const t = r / 3;
      const y = 0.34 + t * 0.98, z = 0.16 - t * 0.30;
      F.rod(-0.62, y, z, 0.62, y, z, 0.020, F.col('elmLight'), 'wood');
      /* rolled silk bolt + draped swatch */
      F.rod(-0.48, y + 0.03, z, 0.48, y + 0.03, z, 0.065, F.col(boltCols[(r + F.variant) % 4]), 'cloth');
      F.box((r % 2 ? -0.16 : 0.16), y - 0.18, z + 0.05, 0.38, 0.22, 0.018, 0, F.col(boltCols[(r + 1) % 4]), 'cloth');
    }
  }
});

/* 17. tabisti_common_claustra_folding_screen */
FURN({
  key: 'tabisti_common_claustra_folding_screen', name: 'Three-leaf carved mashrabiya-claustra and silk folding screen',
  culture: 'tabisti', tier: 'common', type: 'screen', role: 'screen', setting: 'indoor',
  rooms: ['living', 'bedroom', 'study', 'hall', 'court', 'inn'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['timber', 'cloth', 'ceramic', 'bronze'], w: 1.56, d: 0.36, h: 1.76, variants: 2,
  build: function (F) {
    const leaves = [[-0.50, 0.05, 0.26], [0, -0.05, 0], [0.50, 0.05, -0.26]];
    const cBg = F.css(F.col('walnutDeep')), cSt = F.css(F.col('elmLight')),
      cGd = F.css(F.col('zsolnayGold')), cInk = F.css(F.col('zsolnayTeal'));
    for (let i = 0; i < 3; i++) {
      const [lx, lz, ry] = leaves[i];
      for (const sx of [-0.23, 0.23]) {
        const c = Math.cos(ry), s = Math.sin(ry);
        F.cyl(lx + sx * c, 0, lz - sx * s, 0.024, 1.72, 0, F.col('elmCarved'), 'wood');
        F.ball(lx + sx * c, 1.73, lz - sx * s, 0.026, F.col('brassWrought'), 'bronze');
      }
      F.box(lx, 0.10, lz, 0.48, 0.52, 0.035, ry, F.col('elmCarved'), 'wood');
      F.box(lx, 0.64, lz, 0.46, 1.02, 0.028, ry, F.col(F.variant ? 'silkTeal' : 'silkIndigo'), 'cloth');
      F.decal(lx, 0.68, lz + 0.018 * Math.cos(ry), 0.40, 0.92, ry, 'tb_screen_leaf_' + F.variant, function (g, W, H) {
        tbf_chakanaYazPaint(g, W, H, cBg, cSt, cGd, cInk);
      }, 'ceramic');
    }
  }
});

/* 18. tabisti_common_breeze_hammock_frame — Clean Geomancer-wired overhead brass breeze fan variant! */
FURN({
  key: 'tabisti_common_breeze_hammock_frame', name: 'Carved elm courtyard hammock-cradle with overhead brass breeze fan',
  culture: 'tabisti', tier: 'common', type: 'bed', role: 'bed', setting: 'both',
  rooms: ['bedroom', 'living', 'courtyard', 'cottage', 'inn'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'cloth', 'rope', 'bronze', 'ceramic'], w: 2.16, d: 0.96, h: 1.78, variants: 2,
  build: function (F) {
    /* arched elm & brass trestle frame */
    for (const sx of [-0.98, 0.98]) {
      F.box(sx, 0, 0, 0.12, 0.08, 0.88, 0, F.col('elmCarved'), 'wood');
      F.lathe(sx, 0.08, 0, [[0.055, 0], [0.068, 0.10], [0.040, 0.92], [0.052, 1.06]], 0, F.col('elmCarved'), 'wood', { nu: 12 });
      F.rod(sx, 0.08, -0.38, sx, 0.82, 0, 0.028, F.col('elmLight'), 'wood');
      F.rod(sx, 0.08, 0.38, sx, 0.82, 0, 0.028, F.col('elmLight'), 'wood');
    }
    /* overhead canopy rail & Geomancer-wired 4-blade brass cooling fan */
    for (const sx of [-0.98, 0.98]) F.cyl(sx, 1.14, 0, 0.028, 0.60, 0, F.col('elmLight'), 'wood');
    F.rod(-1.02, 1.72, 0, 1.02, 1.72, 0, 0.030, F.col('elmCarved'), 'wood');
    F.lathe(0, 1.50, 0, [[0.065, 0], [0.080, 0.08], [0.035, 0.22]], 0, F.col('zsolnayTeal'), 'ceramic', { nu: 14 });
    for (let b = 0; b < 4; b++) {
      const a = (b / 4) * F.TAU + 0.4;
      F.box(Math.cos(a) * 0.22, 1.51, Math.sin(a) * 0.22, 0.32, 0.012, 0.075, -a, F.col('brassWrought'), 'bronze');
    }
    /* catenary woven chakana hammock sling & bolster */
    const slingPts = [];
    for (let i = 0; i <= 12; i++) {
      const t = i / 12, x = -0.92 + t * 1.84;
      const y = 1.04 - Math.sin(t * Math.PI) * 0.52;
      slingPts.push([x, y, 0]);
    }
    for (const sz of [-0.26, 0, 0.26]) {
      F.tube(slingPts.map(p => [p[0], p[1], sz]), sz === 0 ? 0.14 : 0.09, F.col(F.variant ? 'silkTeal' : 'linenIvory'), 'cloth', { seg: 10 });
    }
    for (const sx of [-0.94, 0.94]) {
      F.rod(sx, 1.06, 0, sx * 0.78, 0.84, -0.24, 0.012, F.col('wickerPalm'), 'rope');
      F.rod(sx, 1.06, 0, sx * 0.78, 0.84, 0.24, 0.012, F.col('wickerPalm'), 'rope');
    }
    F.bolster(-0.46, 0.68, 0, 0.52, 0.085, F.TAU / 4, F.col('silkCrimson'), 'cloth');
  }
});
