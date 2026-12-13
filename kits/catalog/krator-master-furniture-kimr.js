/* ======================================================================
   Kimr furniture: the Ice Age megafauna pueblos of the Labyrinth (biomes/labyrinth/KIMR.md; LORE.md 6.24;
   kits/kimr/PLAN.md item 4). "Southwestern Pueblo meets Cimmerian": strict ZERO metal, ZERO glass, ZERO coal,
   ZERO script, ZERO Celtic knotwork or spirals. Every object is wrought from Labyrinth megafauna — Awrog (Great
   Aurochs) skulls and lyre horns, Mamth tusk ivory, ribs, vertebrae and shaggy wool, Twsgr wrinkled pachyderm
   rawhide, Glib glyptodont rosette carapaces, Lloth ground-sloth claws and vigil fat, Semr sabre-tooth canines —
   alongside chaos stone, hand-rounded adobe, peeled larch/poplar, flaked obsidian, coiled reed basketry, and
   Mimbres/Acoma black-and-ochre-on-kaolin pottery. Copper-Glacier turquoise (#3a9e94) and the single white strip
   of Hall material appear ONLY on the First Keepers' mask in the Mask House rack.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('kimr', { name: 'Kimr', pack: null, influences: 'Hopi, Zuni, Acoma and Mimbres Pueblo; Mezhyrich mammoth-bone Ice Age; Cimmerian megafauna',
  materials: 'adobe, chaos stone, peeled larch and poplar, mammoth bone, tusk ivory and fleece, aurochs horn, tusker rawhide, glyptodont shell, flaked obsidian, coiled reed, Mimbres kaolin-and-charcoal pottery, dung fuel',
  palette: {
    ochreRed: 0x9c3b23, ochreDark: 0x6e2616, ochreYellow: 0xd0a03c, kaolin: 0xece5d3, kaolinWarm: 0xdfd5be,
    char: 0x221c18, soot: 0x2d2723, adobe: 0xb48552, adobeDark: 0x8a623a, adobePale: 0xcba274,
    chaosStone: 0x8a7a66, chaosDark: 0x5e5244, metateGrey: 0x6e665c, obsidian: 0x18181c,
    hide: 0x8b6a48, hideDark: 0x5c432c, hidePale: 0xb49672, tuskerGrey: 0x6e6358, buckskin: 0xc4a67c,
    woolDark: 0x4a3828, woolDun: 0x7c6248, woolCream: 0xd6cab2,
    bone: 0xdcd0b8, boneOld: 0xbfb092, ivory: 0xe3d6b4, ivoryPale: 0xf0e7cd,
    hornRoot: 0x4a3524, hornMid: 0x7d6346, hornTip: 0xc7b48c,
    shell: 0x9a886c, shellRosette: 0x75644c, larch: 0x96734c, larchDark: 0x644a2e, reed: 0xc2a874, madderReed: 0x8e3a26,
    dung: 0x5a4630, tallow: 0xe2ce98, melonRind: 0x3b5832, melonSaffron: 0xe0893a, jerkyRed: 0x7c2c20,
    springWater: 0x2c4e52, turquoise: 0x3a9e94, hallWhite: 0xe4e8ea, flame: 0xffa83e, ember: 0xd86824
  } });
/* END PALETTE */

const KIMR_FX = {
  /* Classical 7-ring Hopi tapu'at square-and-cross labyrinth (never a spiral) crowned with a frontal lyre-horned Awrog head */
  tapuat: function (g, cx, cy, R, lineCol, hornCol) {
    g.save();
    g.strokeStyle = lineCol;
    g.lineCap = 'square';
    g.lineWidth = Math.max(1.6, R * 0.065);
    for (let k = 1; k <= 7; k++) {
      const r = R * (0.16 + k * 0.105);
      g.beginPath();
      const gap = 0.22 + (k % 2) * 0.14;
      g.arc(cx, cy + R * 0.08, r, -Math.PI / 2 + gap, Math.PI * 1.5 - gap);
      g.stroke();
    }
    g.beginPath();
    g.moveTo(cx, cy + R * 0.08 - R * 0.9); g.lineTo(cx, cy + R * 0.08);
    g.moveTo(cx - R * 0.28, cy + R * 0.08); g.lineTo(cx + R * 0.28, cy + R * 0.08);
    g.stroke();
    /* Lyre-horned Awrog head above the labyrinth entrance */
    const hy = cy - R * 0.84;
    g.fillStyle = hornCol || lineCol;
    g.beginPath();
    g.moveTo(cx - R * 0.11, hy - R * 0.08); g.lineTo(cx + R * 0.11, hy - R * 0.08);
    g.lineTo(cx + R * 0.07, hy + R * 0.14); g.lineTo(cx - R * 0.07, hy + R * 0.14);
    g.closePath(); g.fill();
    g.strokeStyle = hornCol || lineCol;
    g.lineWidth = Math.max(2, R * 0.08);
    for (const s of [-1, 1]) {
      g.beginPath();
      g.moveTo(cx + s * R * 0.09, hy - R * 0.05);
      g.quadraticCurveTo(cx + s * R * 0.42, hy - R * 0.08, cx + s * R * 0.46, hy - R * 0.34);
      g.quadraticCurveTo(cx + s * R * 0.40, hy - R * 0.50, cx + s * R * 0.28, hy - R * 0.46);
      g.stroke();
    }
    g.restore();
  },
  /* Stepped Pueblo cloud-and-mesa terrace band along horizontal strip [y0..y0+bh] */
  terraceBand: function (g, W, y0, bh, colA, colB) {
    const stepW = Math.max(16, bh * 1.35);
    for (let x = 0, idx = 0; x < W + stepW; x += stepW, idx++) {
      g.fillStyle = idx % 2 ? colB : colA;
      for (let s = 0; s < 3; s++) {
        const sw = stepW * (1 - s * 0.28), sh = bh * (0.34 + s * 0.30);
        g.fillRect(x + (stepW - sw) * 0.5, y0 + bh - sh, sw, sh);
      }
    }
  },
  /* Spread-fingered red-ochre mourner / birth handprint */
  handprint: function (g, cx, cy, sz, col, tilt) {
    g.save();
    g.translate(cx, cy);
    if (tilt) g.rotate(tilt);
    g.fillStyle = col;
    g.beginPath();
    g.ellipse(0, sz * 0.12, sz * 0.28, sz * 0.32, 0, 0, Math.PI * 2);
    g.fill();
    const angles = [-0.62, -0.28, 0, 0.26, 0.58];
    const lens = [0.42, 0.62, 0.68, 0.60, 0.46];
    for (let i = 0; i < 5; i++) {
      g.save();
      g.rotate(angles[i]);
      g.beginPath();
      g.ellipse(0, -sz * (0.24 + lens[i] * 0.45), sz * 0.068, sz * lens[i] * 0.45, 0, 0, Math.PI * 2);
      g.fill();
      g.restore();
    }
    g.restore();
  },
  /* Herd row of small Ice Age beasts walking east */
  herdRow: function (g, x0, x1, y, h, col) {
    g.strokeStyle = col;
    g.fillStyle = col;
    g.lineWidth = Math.max(1.5, h * 0.12);
    const step = Math.max(20, h * 1.7);
    for (let x = x0 + step * 0.4; x < x1 - step * 0.3; x += step) {
      g.fillRect(x - h * 0.35, y - h * 0.24, h * 0.68, h * 0.30);
      g.beginPath();
      g.moveTo(x - h * 0.30, y + h * 0.06); g.lineTo(x - h * 0.34, y + h * 0.42);
      g.moveTo(x + h * 0.26, y + h * 0.06); g.lineTo(x + h * 0.30, y + h * 0.42);
      g.moveTo(x + h * 0.33, y - h * 0.20); g.quadraticCurveTo(x + h * 0.56, y - h * 0.48, x + h * 0.44, y - h * 0.62);
      g.stroke();
    }
  },
  /* Sculpted 3D Awrog frontal skull + curved lyre F.tube horns; cy MUST be >= 1.50 m when mounted on poles/thrones */
  awrogSkull: function (F, cx, cy, cz, span) {
    const s = span / 1.56;
    F.ell(cx, cy, cz, 0.16 * s, 0.21 * s, 0.14 * s, 0, F.col('kaolin'), 'bone');
    F.ell(cx, cy - 0.15 * s, cz + 0.08 * s, 0.10 * s, 0.12 * s, 0.10 * s, 0, F.col('bone'), 'bone');
    for (const sx of [-1, 1]) {
      F.ell(sx * 0.11 * s + cx, cy + 0.04 * s, cz + 0.11 * s, 0.036 * s, 0.036 * s, 0.025 * s, 0, F.col('char'), 'bone');
      const pts = [
        [cx + sx * 0.13 * s, cy + 0.11 * s, cz + 0.01 * s],
        [cx + sx * 0.44 * s, cy + 0.18 * s, cz + 0.06 * s],
        [cx + sx * 0.72 * s, cy + 0.40 * s, cz + 0.09 * s],
        [cx + sx * 0.78 * s, cy + 0.62 * s, cz + 0.04 * s],
        [cx + sx * 0.62 * s, cy + 0.76 * s, cz - 0.02 * s]
      ];
      F.tube(pts, function (t) { return (0.062 - 0.048 * t) * s; }, F.col(s > 0.9 ? 'hornMid' : 'hornRoot'), 'bone', { seg: 8 });
      F.cone(cx + sx * 0.62 * s, cy + 0.74 * s, cz - 0.02 * s, 0.018 * s, 0.08 * s, 0, F.col('hornTip'), 'bone');
    }
  }
};

/* ================================================================ POOR / EVERYDAY (7 keys) */

FURN({
  key: 'kimr_poor_hide_pallet', name: 'Mammoth-fleece and buckskin floor pallet', culture: 'kimr', tier: 'poor', type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'living', 'barracks', 'dormitory'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['reed', 'hide', 'bone'], w: 1.24, d: 2.04, h: 0.38, variants: 2, variantNames: ['shaggy mammoth fleece', 'painted tusker hide'],
  build: function (F) {
    const v = F.variant | 0;
    /* Woven marsh-reed floor mat bound at the corners with bone toggles */
    F.box(0, 0, 0, 1.22, 0.03, 2.00, 0, F.col('reed'), 'reed');
    for (const sx of [-0.55, 0.55]) for (const sz of [-0.94, 0.94]) {
      F.rod(sx - 0.04, 0.032, sz, sx + 0.04, 0.032, sz, 0.012, F.col('boneOld'), 'bone');
    }
    /* Stuffed buckskin mattress and shaggy mammoth-wool pelt */
    F.pillow(0, 0.095, 0.02, 1.14, 0.13, 1.88, 0, F.col('buckskin'), 'hide', { side: 0.45, puff: 0.45, round: 4 });
    F.pillow(0.02, 0.175, 0.18, 1.08, 0.09, 1.38, 0.02, F.col(v ? 'hide' : 'woolDark'), 'hide', { side: 0.25, puff: 0.65, round: 3.5 });
    /* Stepped-terrace woven mammoth-wool blanket band across the foot + painted footboard valance */
    F.box(0.02, 0.215, 0.56, 1.04, 0.022, 0.26, 0.02, F.col('kaolin'), 'hide');
    for (let s = 0; s < 5; s++) {
      const bx = -0.38 + s * 0.19;
      F.box(bx, 0.228, 0.56, 0.14, 0.016, 0.18, 0.02, F.col(s % 2 ? 'char' : 'ochreRed'), 'hide');
      F.box(bx, 0.238, 0.56, 0.08, 0.012, 0.10, 0.02, F.col('kaolin'), 'hide');
    }
    const kao = F.css(F.col('kaolin')), red = F.css(F.col('ochreRed')), chr = F.css(F.col('char'));
    F.decal(0, 0.04, 0.965, 0.96, 0.12, 0, 'kimr-pallet-band-' + v, function (g, W, H) {
      g.fillStyle = kao; g.fillRect(0, 0, W, H);
      KIMR_FX.terraceBand(g, W, H * 0.12, H * 0.76, red, chr);
    }, 'hide');
    /* Rolled fur bolster at the head */
    F.bolster(0, 0.24, -0.72, 0.92, 0.105, 0, F.col('woolCream'), 'hide');
    F.bolster(0, 0.24, -0.72, 0.92, 0.108, 0, F.col('ochreRed'), 'hide', { from: 0.42, to: 0.58, grow: 1.02 });
  }
});

FURN({
  key: 'kimr_poor_dung_hearth', name: 'Adobe corner hearth and dung-cake basket', culture: 'kimr', tier: 'poor', type: 'stove', role: 'hearth', setting: 'indoor',
  rooms: ['kitchen', 'living', 'cottage', 'hall'], anchor: 'wall', clearance: { front: 0.85 },
  materials: ['plaster', 'stone', 'wicker', 'bone', 'emissive', 'food'], w: 1.36, d: 0.92, h: 1.48, variants: 1,
  build: function (F) {
    /* Hand-rounded adobe hearth wall-backing, fender and curved smoke hood flush against z = -d/2 (-0.46) */
    F.box(0, 0, -0.42, 1.30, 1.42, 0.08, 0, F.col('adobeDark'), 'plaster');
    F.box(-0.16, 0, -0.02, 0.98, 0.22, 0.82, 0, F.col('chaosStone'), 'stone');
    F.box(-0.16, 0.22, -0.04, 0.94, 0.12, 0.78, 0, F.col('adobe'), 'plaster');
    F.frustum(-0.16, 0.34, -0.05, 0.39, 0.20, 0.82, 0, F.col('adobe'), 'plaster', 8);
    F.cyl(-0.16, 1.16, -0.14, 0.19, 0.30, 0, F.col('adobeDark'), 'plaster');
    /* Ochre birth handprints on the warm adobe hood */
    const adb = F.css(F.col('adobe')), red = F.css(F.col('ochreRed'));
    F.decal(-0.16, 0.52, 0.29, 0.52, 0.34, 0, 'kimr-hearth-hands', function (g, W, H) {
      g.fillStyle = adb; g.fillRect(0, 0, W, H);
      KIMR_FX.handprint(g, W * 0.32, H * 0.54, H * 0.44, red, -0.14);
      KIMR_FX.handprint(g, W * 0.70, H * 0.50, H * 0.38, red, 0.18);
    }, 'plaster');
    /* Glowing dung-cake firebed and three chaos-stone pot rests (ZERO coal, ZERO metal) */
    F.cyl(-0.16, 0.34, 0.08, 0.26, 0.03, 0, F.col('soot'), 'stone');
    for (let i = 0; i < 4; i++) {
      F.box(-0.24 + (i % 2) * 0.16, 0.37 + Math.floor(i / 2) * 0.045, 0.06 + (i % 2) * 0.05, 0.16, 0.04, 0.14, i * 0.4, F.col('dung'), 'food');
    }
    F.blob(-0.16, 0.41, 0.08, 0.17, 0.05, 0, F.col('ember'), 'glow');
    F.cone(-0.16, 0.43, 0.08, 0.10, 0.18, 0, F.col('flame'), 'glow');
    /* Coiled wicker fuel basket stacked with dried mammoth-dung cakes + scapula ash shovel */
    F.lathe(0.44, 0, 0.08, [[0.16, 0], [0.22, 0.14], [0.23, 0.32], [0.21, 0.38]], 0, F.col('reed'), 'wicker', { nu: 14, lobes: { n: 10, amp: 0.02 } });
    for (let k = 0; k < 5; k++) {
      F.cyl(0.44 + (k % 2 ? 0.02 : -0.02), 0.30 + k * 0.042, 0.08, 0.13, 0.038, 0, F.col('dung'), 'food');
    }
    F.rod(0.22, 0.04, 0.30, 0.28, 0.56, 0.20, 0.016, F.col('bone'), 'bone');
    F.ell(0.21, 0.10, 0.31, 0.07, 0.09, 0.018, 0.2, F.col('boneOld'), 'bone');
    F.lamp(-0.16, 0.54, 0.18, 0.7, 5);
  }
});

FURN({
  key: 'kimr_poor_mealing_metate', name: 'Chaos-stone slab metate and seed tray', culture: 'kimr', tier: 'poor', type: 'workstation', job: 'milling', setting: 'both',
  rooms: ['kitchen', 'living', 'cottage', 'workshop', 'yard'], anchor: 'floor', clearance: { front: 0.85 },
  materials: ['stone', 'reed', 'wicker', 'food', 'bone'], w: 1.06, d: 0.78, h: 0.42, variants: 1,
  build: function (F) {
    /* Kneeling reed mat and adobe-rimmed chaos-stone mealing bin */
    F.box(0, 0, 0.14, 0.96, 0.02, 0.46, 0, F.col('reed'), 'reed');
    F.box(-0.12, 0, -0.10, 0.68, 0.16, 0.50, 0, F.col('chaosDark'), 'stone');
    for (const sx of [-0.44, 0.20]) F.box(sx, 0.16, -0.10, 0.06, 0.16, 0.50, 0, F.col('chaosStone'), 'stone');
    F.box(-0.12, 0.16, -0.33, 0.68, 0.18, 0.05, 0, F.col('chaosStone'), 'stone');
    /* Sloped trough metate stone and two-handed basalt mano */
    F.beam(-0.12, 0.26, -0.26, -0.12, 0.16, 0.12, 0.52, 0.08, F.col('metateGrey'), 'stone');
    F.rod(-0.30, 0.27, -0.08, 0.06, 0.27, -0.08, 0.038, F.col('chaosDark'), 'stone');
    /* Coiled reed catch-tray heaped with ground yellow acorn/grass meal + horn scoop */
    F.lathe(0.32, 0.02, -0.08, [[0.12, 0], [0.19, 0.05], [0.20, 0.09]], 0, F.col('reed'), 'wicker', { nu: 14 });
    F.dome(0.32, 0.05, -0.08, 0.14, 0.08, 0, F.col('ochreYellow'), 'food');
    F.tube([[0.28, 0.13, -0.06], [0.36, 0.16, -0.02], [0.42, 0.21, 0.02]], 0.016, F.col('hornTip'), 'bone', { seg: 6 });
  }
});

FURN({
  key: 'kimr_poor_sooty_cookpot', name: 'Corrugated sooty grey cookpot on three stones', culture: 'kimr', tier: 'poor', type: 'vessel', setting: 'both',
  rooms: ['kitchen', 'living', 'cottage', 'yard'], anchor: 'floor', clearance: { front: 0.45 },
  materials: ['terracotta', 'stone', 'bone', 'emissive', 'food'], w: 0.66, d: 0.66, h: 0.58, variants: 1,
  build: function (F) {
    /* Ash ring, glowing dung embers, and three fire-blackened chaos trivet stones */
    F.cyl(0, 0, 0, 0.28, 0.025, 0, F.col('soot'), 'stone');
    F.blob(0, 0.04, 0, 0.15, 0.04, 0, F.col('ember'), 'glow');
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3 + 0.35;
      F.ell(Math.cos(a) * 0.17, 0.09, Math.sin(a) * 0.17, 0.08, 0.09, 0.07, a, F.col('chaosDark'), 'stone');
    }
    /* Pinched corrugated grey-black Pueblo cookpot (F.lathe fluted) simmering saffron stew + bone ladle */
    F.lathe(0, 0.11, 0, [[0.09, 0], [0.21, 0.10], [0.23, 0.23], [0.17, 0.34], [0.19, 0.39]], 0, F.col('soot'), 'terracotta', { nu: 18, flute: { n: 14, amp: 0.03 } });
    F.cyl(0, 0.46, 0, 0.16, 0.02, 0, F.col('melonSaffron'), 'food');
    F.tube([[0.04, 0.47, 0], [0.14, 0.53, 0.06], [0.22, 0.56, 0.10]], 0.013, F.col('bone'), 'bone', { seg: 6 });
  }
});

FURN({
  key: 'kimr_poor_bone_stool', name: 'Mammoth-vertebra and rawhide stool', culture: 'kimr', tier: 'poor', type: 'chair', setting: 'both',
  rooms: ['living', 'kitchen', 'hall', 'cottage', 'bedroom', 'workshop', 'tavern', 'yard'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['bone', 'hide', 'rope'], w: 0.50, d: 0.50, h: 0.48, variants: 2, variantNames: ['laced tusker rawhide', 'mammoth-wool pad'],
  build: function (F) {
    const v = F.variant | 0;
    /* Sculpted mammoth thoracic vertebra centrum with neural-process flutes */
    F.lathe(0, 0, 0, [[0.19, 0], [0.15, 0.10], [0.13, 0.22], [0.16, 0.33], [0.20, 0.39]], 0, F.col('boneOld'), 'bone', { nu: 14, lobes: { n: 5, amp: 0.08 } });
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3 + 0.5;
      F.beam(Math.cos(a) * 0.11, 0.18, Math.sin(a) * 0.11, Math.cos(a) * 0.21, 0.04, Math.sin(a) * 0.21, 0.045, 0.035, F.col('bone'), 'bone');
    }
    /* Rawhide-laced seat cushion */
    F.pillow(0, 0.425, 0, 0.40, 0.08, 0.40, 0, F.col(v ? 'woolDun' : 'hide'), 'hide', { round: 2.2, puff: 0.6 });
    for (let i = 0; i < 8; i++) {
      const a = i * F.TAU / 8;
      F.rod(Math.cos(a) * 0.19, 0.39, Math.sin(a) * 0.19, Math.cos(a) * 0.16, 0.30, Math.sin(a) * 0.16, 0.006, F.col('hideDark'), 'rope');
    }
  }
});

FURN({
  key: 'kimr_poor_drying_rack', name: 'Larch and mammoth-rib jerky and hide rack', culture: 'kimr', tier: 'poor', type: 'rack', role: 'larder', job: 'tanning', setting: 'both',
  rooms: ['yard', 'store', 'kitchen', 'living', 'workshop'], anchor: 'floor', clearance: { front: 0.65, back: 0.5 },
  materials: ['timber', 'bone', 'hide', 'food', 'rope'], w: 1.84, d: 0.68, h: 1.88, variants: 1,
  build: function (F) {
    /* A-frame of peeled larch poles braced by curved mammoth ribs and sinew lashings */
    for (const sx of [-0.82, 0.82]) {
      F.beam(sx, 0, -0.28, sx, 1.82, 0, 0.055, 0.055, F.col('larch'), 'wood');
      F.beam(sx, 0, 0.28, sx, 1.82, 0, 0.055, 0.055, F.col('larchDark'), 'wood');
      F.cone(sx, 1.80, 0, 0.042, 0.08, 0, F.col('hornTip'), 'bone');
    }
    /* Arched mammoth-bone upper rail and larch lower rail */
    const ribPts = [];
    for (let i = 0; i <= 10; i++) {
      const t = i / 10;
      ribPts.push([-0.88 + 1.76 * t, 1.76 + 0.06 * Math.sin(Math.PI * t), 0]);
    }
    F.tube(ribPts, 0.032, F.col('bone'), 'bone', { seg: 8 });
    F.rod(-0.84, 1.18, 0, 0.84, 1.18, 0, 0.024, F.col('larch'), 'wood');
    /* Stretched painted tusker hide on left half, strips of dried red megafauna jerky on right */
    F.box(-0.38, 0.36, 0, 0.76, 1.32, 0.02, 0.03, F.col('hide'), 'hide');
    const hd = F.css(F.col('hide')), kao = F.css(F.col('kaolin')), red = F.css(F.col('ochreRed')), chr = F.css(F.col('char'));
    F.decal(-0.38, 0.44, 0.015, 0.68, 1.14, 0.03, 'kimr-drying-hide', function (g, W, H) {
      g.fillStyle = hd; g.fillRect(0, 0, W, H);
      KIMR_FX.terraceBand(g, W, H * 0.08, H * 0.14, kao, red);
      KIMR_FX.herdRow(g, W * 0.08, W * 0.92, H * 0.56, H * 0.16, chr);
      KIMR_FX.terraceBand(g, W, H * 0.78, H * 0.14, kao, chr);
    }, 'hide');
    for (let k = 0; k < 6; k++) {
      const x = 0.12 + k * 0.12, L = 0.38 + (k % 3) * 0.08;
      F.box(x, 1.76 - L, (k % 2 ? 0.02 : -0.02), 0.055, L, 0.022, 0, F.col(k % 2 ? 'jerkyRed' : 'ochreDark'), 'food');
    }
  }
});

FURN({
  key: 'kimr_poor_olla_stand', name: 'Acoma stepped-terrace water ollas on bone rings', culture: 'kimr', tier: 'poor', type: 'storage', role: 'store', surface: false, setting: 'both',
  rooms: ['kitchen', 'store', 'living', 'cottage', 'hall', 'yard'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['ceramic', 'terracotta', 'bone', 'reed'], w: 1.04, d: 0.64, h: 0.82, variants: 1,
  build: function (F) {
    const spots = [[-0.26, 0.02, 1.0, 'kaolin'], [0.24, -0.04, 0.78, 'kaolinWarm']];
    for (let idx = 0; idx < spots.length; idx++) {
      const [x, z, sc, ck] = spots[idx];
      /* Braided yucca/reed pot-ring pad */
      const ring = [];
      for (let i = 0; i <= 14; i++) { const a = i * F.TAU / 14; ring.push([x + Math.cos(a) * 0.13 * sc, 0.025, z + Math.sin(a) * 0.13 * sc]); }
      F.tube(ring, 0.024 * sc, F.col('reed'), 'reed', { seg: 6 });
      /* Globular thin-walled Acoma olla with kaolin slip */
      F.lathe(x, 0.03, z, [
        [0.09 * sc, 0], [0.23 * sc, 0.16 * sc], [0.26 * sc, 0.34 * sc],
        [0.19 * sc, 0.52 * sc], [0.11 * sc, 0.64 * sc], [0.13 * sc, 0.70 * sc]
      ], 0, F.col(ck), 'ceramic', { nu: 20 });
      /* Stepped black-and-ochre collar band + glyptodont-osteoderm lid */
      F.lathe(x, 0.28 * sc, z, [[0.258 * sc, 0], [0.264 * sc, 0.09 * sc], [0.246 * sc, 0.16 * sc]], 0, F.col(idx ? 'ochreRed' : 'char'), 'ceramic', { nu: 20, lobes: { n: 8, amp: 0.018 } });
      F.dome(x, 0.72 * sc, z, 0.12 * sc, 0.05 * sc, 0, F.col('shell'), 'bone');
    }
    /* Horn water dipper resting across the taller olla */
    F.tube([[-0.26, 0.77, 0.02], [-0.12, 0.80, 0.10], [0.02, 0.76, 0.16]], 0.016, F.col('hornMid'), 'bone', { seg: 6 });
  }
});

/* ================================================================ COMMON / PUEBLO & RAWND (9 keys) */

FURN({
  key: 'kimr_common_dol_rafter_bar', name: 'Hanging rafter bar of painted dol Hirw ancestor dolls', culture: 'kimr', tier: 'common', type: 'art', setting: 'indoor',
  rooms: ['living', 'hall', 'shrine', 'cottage', 'bedroom', 'court'], anchor: 'ceiling', clearance: {},
  materials: ['timber', 'bone', 'hide', 'rope'], w: 1.44, d: 0.28, h: 0.82, variants: 1,
  build: function (F) {
    /* Peeled larch rafter bar suspended by yucca sinew cords from local y = h (ceiling) */
    for (const sx of [-0.56, 0.56]) F.rod(sx, 0.56, 0, sx, 0.82, 0, 0.010, F.col('reed'), 'rope');
    F.rod(-0.68, 0.56, 0, 0.68, 0.56, 0, 0.028, F.col('larch'), 'wood');
    for (const sx of [-0.69, 0.69]) F.cone(sx, 0.53, 0, 0.032, 0.06, 0, F.col('hornTip'), 'bone');
    /* Five distinct-crown carved poplar-root dol Hirw dolls (Hawrog horns, Dwsgr tusks, Hemr fangs, Helg antlers, Rainw brow-horn) */
    for (let i = 0; i < 5; i++) {
      const x = -0.52 + i * 0.26;
      F.rod(x, 0.42, 0, x, 0.56, 0, 0.006, F.col('hideDark'), 'rope');
      /* Blocky carved root torso in kaolin & ochre kilt */
      F.box(x, 0.10, 0, 0.09, 0.18, 0.06, 0, F.col(i % 2 ? 'ochreRed' : 'kaolin'), 'wood');
      /* Wool ruff & cylindrical case-mask head */
      F.cyl(x, 0.27, 0, 0.058, 0.035, 0, F.col('woolDark'), 'hide');
      F.cyl(x, 0.305, 0, 0.048, 0.10, 0, F.col('kaolin'), 'wood');
      F.box(x, 0.355, 0.048, 0.065, 0.018, 0.008, 0, F.col('char'), 'wood');
      /* Distinct crown silhouette per hero deed */
      if (i === 0) {
        for (const s of [-1, 1]) F.tube([[x + s * 0.04, 0.39, 0], [x + s * 0.10, 0.44, 0.01], [x + s * 0.08, 0.50, 0]], 0.010, F.col('hornTip'), 'bone', { seg: 6 });
      } else if (i === 1) {
        for (const s of [-1, 1]) F.tube([[x + s * 0.04, 0.34, 0.02], [x + s * 0.09, 0.38, 0.06], [x + s * 0.07, 0.44, 0.08]], 0.009, F.col('ivory'), 'bone', { seg: 6 });
      } else if (i === 2) {
        for (const s of [-1, 1]) F.cone(x + s * 0.03, 0.405, 0.02, 0.012, 0.07, 0, F.col('ivoryPale'), 'bone');
      } else if (i === 3) {
        for (const s of [-1, 1]) { F.rod(x + s * 0.03, 0.40, 0, x + s * 0.09, 0.49, 0, 0.008, F.col('bone'), 'bone'); F.rod(x + s * 0.06, 0.44, 0, x + s * 0.11, 0.47, 0.02, 0.006, F.col('bone'), 'bone'); }
      } else {
        F.cone(x, 0.405, 0.03, 0.016, 0.085, 0, F.col('hornRoot'), 'bone');
      }
    }
  }
});

FURN({
  key: 'kimr_common_shell_cistern', name: 'Inverted glyptodont-carapace water cistern', culture: 'kimr', tier: 'common', type: 'vessel', role: 'washbasin', setting: 'both',
  rooms: ['kitchen', 'store', 'living', 'yard', 'hall', 'bath', 'cottage'], anchor: 'floor', clearance: { front: 0.65 },
  materials: ['bone', 'stone'], w: 1.18, d: 1.06, h: 0.84, variants: 1,
  build: function (F) {
    /* Ring of chaos boulders cradling an inverted Glib glyptodont rosette shell */
    for (let i = 0; i < 8; i++) {
      const a = i * F.TAU / 8;
      F.ell(Math.cos(a) * 0.38, 0.12, Math.sin(a) * 0.34, 0.14, 0.12, 0.12, a, F.col(i % 2 ? 'chaosStone' : 'chaosDark'), 'stone');
    }
    /* Lobed rosette carapace bowl (double-sided lathe) */
    F.lathe(0, 0.10, 0, [[0.14, 0], [0.38, 0.12], [0.51, 0.34], [0.54, 0.56], [0.50, 0.64]], 0, F.col('shell'), 'bone', { nu: 20, double: true, lobes: { n: 12, amp: 0.035 } });
    for (let i = 0; i < 10; i++) {
      const a = i * F.TAU / 10;
      F.ell(Math.cos(a) * 0.49, 0.46, Math.sin(a) * 0.49, 0.065, 0.055, 0.03, -a, F.col('shellRosette'), 'bone');
    }
    /* Dark spring water surface & curved Aurochs-horn dipper */
    F.cyl(0, 0.55, 0, 0.46, 0.02, 0, F.col('springWater'), 'stone');
    F.tube([[0.18, 0.62, 0.22], [0.34, 0.72, 0.32], [0.48, 0.79, 0.36]], 0.022, F.col('hornMid'), 'bone', { seg: 7 });
  }
});

FURN({
  key: 'kimr_common_tusker_drum', name: 'Painted tusker-rawhide Rawnd dance drum', culture: 'kimr', tier: 'common', type: 'statue', setting: 'both',
  rooms: ['hall', 'shrine', 'court', 'living', 'yard'], anchor: 'floor', clearance: { front: 0.75 },
  materials: ['timber', 'hide', 'bone', 'rope'], w: 0.94, d: 0.94, h: 0.96, variants: 1,
  build: function (F) {
    /* Three mammoth-femur knuckle feet cradling a hollowed poplar-log resonator */
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3 + 0.4;
      F.beam(Math.cos(a) * 0.36, 0, Math.sin(a) * 0.36, Math.cos(a) * 0.26, 0.26, Math.sin(a) * 0.26, 0.07, 0.07, F.col('boneOld'), 'bone');
      F.ball(Math.cos(a) * 0.36, 0.05, Math.sin(a) * 0.36, 0.055, F.col('bone'), 'bone');
    }
    F.lathe(0, 0.14, 0, [[0.30, 0], [0.36, 0.22], [0.38, 0.52], [0.36, 0.70]], 0, F.col('larchDark'), 'wood', { nu: 18 });
    /* Taut Twsgr tusker-hide drumhead with zigzag rawhide tension lacing */
    F.lathe(0, 0.74, 0, [[0.375, 0], [0.385, 0.08], [0.36, 0.11], [0.0, 0.112]], 0, F.col('kaolinWarm'), 'hide', { nu: 18 });
    for (let i = 0; i < 12; i++) {
      const a0 = i * F.TAU / 12, a1 = (i + 0.5) * F.TAU / 12;
      F.rod(Math.cos(a0) * 0.38, 0.80, Math.sin(a0) * 0.38, Math.cos(a1) * 0.37, 0.28, Math.sin(a1) * 0.37, 0.008, F.col('hideDark'), 'rope');
    }
    /* Painted herd-row & ochre sun band on the drum belly + buckskin-headed bone beaters */
    F.rod(-0.22, 0.86, 0.06, 0.16, 0.92, 0.22, 0.016, F.col('bone'), 'bone');
    F.ball(0.16, 0.92, 0.22, 0.036, F.col('ochreRed'), 'hide');
    F.rod(0.20, 0.86, -0.10, -0.14, 0.91, -0.20, 0.016, F.col('bone'), 'bone');
    F.ball(-0.14, 0.91, -0.20, 0.036, F.col('buckskin'), 'hide');
  }
});

FURN({
  key: 'kimr_common_spear_shield_rack', name: 'Rack of crossbar megafauna spears and tapu\'at shields', culture: 'kimr', tier: 'common', type: 'weapon', setting: 'both',
  rooms: ['barracks', 'hall', 'living', 'guard', 'armoury', 'cottage'], anchor: 'wall', clearance: { front: 0.65 },
  materials: ['timber', 'bone', 'obsidian', 'hide', 'rope'], w: 1.76, d: 0.44, h: 2.32, variants: 1,
  build: function (F) {
    /* Mammoth-bone & larch wall stand */
    F.box(0, 0, -0.12, 1.70, 0.10, 0.18, 0, F.col('larchDark'), 'wood');
    for (const sx of [-0.76, 0.76]) F.beam(sx, 0.10, -0.10, sx, 2.02, -0.16, 0.065, 0.065, F.col('boneOld'), 'bone');
    F.rod(-0.82, 1.56, -0.14, 0.82, 1.56, -0.14, 0.028, F.col('larch'), 'wood');
    /* Five peeled-larch Rite-Hunt spears with flaked obsidian/ivory leaf heads & Aurochs-horn boar-stop crossbars */
    for (let i = 0; i < 5; i++) {
      const x = -0.60 + i * 0.30;
      F.rod(x, 0.08, -0.08, x, 2.02, -0.12, 0.018, F.col('larch'), 'wood');
      F.tube([[x - 0.11, 1.94, -0.12], [x, 1.90, -0.12], [x + 0.11, 1.94, -0.12]], 0.014, F.col('hornRoot'), 'bone', { seg: 6 });
      F.cone(x, 2.02, -0.12, 0.032, 0.28, 0, F.col(i % 2 ? 'ivory' : 'obsidian'), i % 2 ? 'bone' : 'obsidian');
    }
    /* Twin round Pueblo/glyptodont dome shields painted with 7-ring tapu'at labyrinth & Awrog head */
    const kao = F.css(F.col('kaolin')), red = F.css(F.col('ochreRed')), chr = F.css(F.col('char')), yel = F.css(F.col('ochreYellow'));
    for (const sx of [-0.42, 0.42]) {
      F.ell(sx, 0.78, 0.02, 0.36, 0.36, 0.07, 0, F.col('tuskerGrey'), 'hide');
      F.decal(sx, 0.48, 0.095, 0.60, 0.60, 0, 'kimr-shield-' + (sx < 0 ? 'l' : 'r'), function (g, W, H) {
        g.fillStyle = sx < 0 ? kao : yel;
        g.beginPath(); g.arc(W / 2, H / 2, W * 0.48, 0, Math.PI * 2); g.fill();
        g.strokeStyle = red; g.lineWidth = W * 0.045;
        g.beginPath(); g.arc(W / 2, H / 2, W * 0.45, 0, Math.PI * 2); g.stroke();
        KIMR_FX.tapuat(g, W / 2, H * 0.54, W * 0.34, chr, red);
      }, 'hide');
    }
  }
});

FURN({
  key: 'kimr_common_mural_panel', name: 'Rawnd kiva mural of masked Hirw procession and herd row', culture: 'kimr', tier: 'common', type: 'art', setting: 'indoor',
  rooms: ['hall', 'shrine', 'court', 'living', 'antechamber'], anchor: 'wall', clearance: { front: 0.4 },
  materials: ['plaster', 'timber', 'bone'], w: 1.92, d: 0.09, h: 1.12, variants: 1,
  build: function (F) {
    /* Hand-moulded adobe plaster slab framed by horn-pinned larch rails (y in 0..1.12 for clean eye-hung hem) */
    F.box(0, 0.02, -0.02, 1.90, 1.08, 0.04, 0, F.col('adobe'), 'plaster');
    for (const y of [0.02, 1.05]) F.rod(-0.95, y + 0.02, 0.005, 0.95, y + 0.02, 0.005, 0.024, F.col('larchDark'), 'wood');
    for (const sx of [-0.94, 0.94]) F.cone(sx, 1.04, 0.01, 0.028, 0.07, 0, F.col('hornTip'), 'bone');
    const kao = F.css(F.col('kaolin')), adb = F.css(F.col('adobePale')), red = F.css(F.col('ochreRed')),
      yel = F.css(F.col('ochreYellow')), chr = F.css(F.col('char'));
    F.decal(0, 0.08, 0.024, 1.80, 0.96, 0, 'kimr-rawnd-mural', function (g, W, H) {
      g.fillStyle = adb; g.fillRect(0, 0, W, H);
      KIMR_FX.terraceBand(g, W, 0, H * 0.13, kao, red);
      /* Four frontal stiff Pueblo-kiva masked Hirw heroes in procession */
      for (let i = 0; i < 4; i++) {
        const cx = W * (0.16 + i * 0.22), by = H * 0.24;
        /* Broad humped hide mantle & mammoth-wool kilt */
        g.fillStyle = i % 2 ? red : chr;
        g.beginPath();
        g.moveTo(cx - W * 0.07, by + H * 0.14); g.lineTo(cx + W * 0.07, by + H * 0.14);
        g.lineTo(cx + W * 0.055, by + H * 0.42); g.lineTo(cx - W * 0.055, by + H * 0.42);
        g.closePath(); g.fill();
        g.fillStyle = kao; g.fillRect(cx - W * 0.042, by + H * 0.42, W * 0.084, H * 0.12);
        /* Kaolin cylindrical case-mask with black eye-bars & distinct takings crown */
        g.fillStyle = kao; g.fillRect(cx - W * 0.032, by + H * 0.02, W * 0.064, H * 0.12);
        g.fillStyle = chr; g.fillRect(cx - W * 0.024, by + H * 0.055, W * 0.048, H * 0.022);
        g.strokeStyle = i === 0 ? red : yel; g.lineWidth = Math.max(2, W * 0.012);
        g.beginPath();
        if (i % 2 === 0) {
          g.moveTo(cx - W * 0.03, by + H * 0.02); g.quadraticCurveTo(cx - W * 0.08, by - H * 0.06, cx - W * 0.05, by - H * 0.10);
          g.moveTo(cx + W * 0.03, by + H * 0.02); g.quadraticCurveTo(cx + W * 0.08, by - H * 0.06, cx + W * 0.05, by - H * 0.10);
        } else {
          g.moveTo(cx, by + H * 0.02); g.lineTo(cx - W * 0.04, by - H * 0.09);
          g.moveTo(cx, by + H * 0.02); g.lineTo(cx + W * 0.04, by - H * 0.09);
        }
        g.stroke();
      }
      /* Herd row along the base */
      KIMR_FX.herdRow(g, W * 0.05, W * 0.95, H * 0.84, H * 0.13, chr);
      g.fillStyle = red; g.fillRect(0, H * 0.94, W, H * 0.06);
    }, 'plaster');
  }
});

FURN({
  key: 'kimr_common_sloth_fat_lamp', name: 'Carved stone pedestal lamp burning Lloth sloth fat', culture: 'kimr', tier: 'common', type: 'lamp', setting: 'indoor',
  rooms: ['living', 'bedroom', 'hall', 'shrine', 'cottage', 'court', 'antechamber'], anchor: 'floor', clearance: { front: 0.3 },
  materials: ['stone', 'bone', 'food', 'emissive'], w: 0.42, d: 0.42, h: 1.26, variants: 1,
  build: function (F) {
    /* Stepped chaos-stone pedestal with mammoth-bone shaft collars and fluted grease bowl */
    F.frustum(0, 0, 0, 0.19, 0.15, 0.16, 0, F.col('chaosDark'), 'stone', 8);
    F.lathe(0, 0.16, 0, [[0.075, 0], [0.055, 0.28], [0.072, 0.48], [0.052, 0.72], [0.085, 0.86]], 0, F.col('boneOld'), 'bone', { nu: 12 });
    /* Carved stone vigil-fat basin ringed by 3 curved Lloth ground-sloth claws */
    F.lathe(0, 1.00, 0, [[0.08, 0], [0.18, 0.07], [0.19, 0.14], [0.15, 0.16]], 0, F.col('chaosStone'), 'stone', { nu: 16, lobes: { n: 8, amp: 0.03 } });
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3;
      F.tube([
        [Math.cos(a) * 0.14, 1.04, Math.sin(a) * 0.14],
        [Math.cos(a) * 0.20, 1.13, Math.sin(a) * 0.20],
        [Math.cos(a) * 0.17, 1.22, Math.sin(a) * 0.17]
      ], function (t) { return 0.018 * (1 - 0.65 * t); }, F.col('ivory'), 'bone', { seg: 6 });
    }
    F.cyl(0, 1.13, 0, 0.14, 0.02, 0, F.col('tallow'), 'food');
    F.cone(0, 1.15, 0, 0.035, 0.10, 0, F.col('flame'), 'glow');
    F.lamp(0, 1.20, 0, 0.65, 5);
  }
});

FURN({
  key: 'kimr_common_coiled_baskets', name: 'Trio of madder-and-oat coiled reed storage baskets', culture: 'kimr', tier: 'common', type: 'storage', role: 'chest', setting: 'indoor',
  rooms: ['bedroom', 'store', 'living', 'cottage', 'hall', 'kitchen'], anchor: 'floor', clearance: { front: 0.55 },
  materials: ['wicker', 'reed', 'bone'], w: 1.12, d: 0.64, h: 0.68, variants: 1,
  build: function (F) {
    /* Three lidded coiled-reed baskets with stepped madder/charcoal bands & bone toggle clasps (serves residence ITEM chest role) */
    const specs = [[-0.28, -0.02, 0.24, 0.62, 'reed'], [0.24, -0.05, 0.20, 0.48, 'madderReed'], [0.04, 0.16, 0.15, 0.34, 'kaolinWarm']];
    for (const [x, z, r, h, bandCol] of specs) {
      F.lathe(x, 0, z, [
        [r * 0.72, 0], [r * 0.98, h * 0.28], [r * 1.04, h * 0.62], [r * 0.86, h * 0.88], [r * 0.80, h * 0.94]
      ], 0, F.col('reed'), 'wicker', { nu: 18, flute: { n: 16, amp: 0.018 } });
      F.lathe(x, h * 0.42, z, [[r * 1.03, 0], [r * 1.055, h * 0.12], [r * 1.01, h * 0.24]], 0, F.col(bandCol), 'wicker', { nu: 18 });
      F.dome(x, h * 0.92, z, r * 0.84, h * 0.10, 0, F.col('reed'), 'wicker');
      F.rod(x - 0.035, h + 0.01, z, x + 0.035, h + 0.01, z, 0.012, F.col('bone'), 'bone');
    }
  }
});

FURN({
  key: 'kimr_common_melyn_tub', name: 'Melyn melon-beer fermenting crock and horn cups', culture: 'kimr', tier: 'common', type: 'vessel', role: 'store', surface: false, setting: 'both',
  rooms: ['kitchen', 'tavern', 'hall', 'living', 'store', 'cottage', 'yard'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['terracotta', 'food', 'bone', 'timber'], w: 1.02, d: 0.76, h: 0.80, variants: 1,
  build: function (F) {
    /* Wide-mouthed terracotta brewing vat foaming with saffron Melyn brw + whole ribbed wild Melyn melon beside it */
    F.lathe(-0.16, 0, 0, [[0.20, 0], [0.31, 0.18], [0.34, 0.44], [0.31, 0.66], [0.33, 0.72]], 0, F.col('adobeDark'), 'terracotta', { nu: 18, lobes: { n: 10, amp: 0.02 } });
    F.dome(-0.16, 0.66, 0, 0.29, 0.07, 0, F.col('melonSaffron'), 'food');
    F.rod(-0.32, 0.71, -0.06, 0.08, 0.79, 0.08, 0.020, F.col('larch'), 'wood');
    /* Giant ribbed Labyrinth wild melon + 3 etched Aurochs-horn drinking cups */
    F.lathe(0.30, 0, -0.08, [[0.08, 0], [0.19, 0.12], [0.19, 0.26], [0.06, 0.36]], 0, F.col('melonRind'), 'food', { nu: 14, lobes: { n: 10, amp: 0.06 } });
    for (let c = 0; c < 3; c++) {
      const x = 0.18 + (c - 1) * 0.12, z = 0.22 - (c % 2) * 0.06;
      F.tube([[x, 0, z], [x + 0.02, 0.09, z], [x + 0.05, 0.18, z + 0.02]], function (t) { return 0.020 + 0.022 * t; }, F.col('hornMid'), 'bone', { seg: 7 });
    }
  }
});

FURN({
  key: 'kimr_common_ladder_hatch_frame', name: 'Pueblo roof-hatch coping and horn-capped larch ladder', culture: 'kimr', tier: 'common', type: 'ladder', setting: 'indoor',
  rooms: ['living', 'hall', 'store', 'cottage', 'bedroom'], anchor: 'wall', clearance: { front: 0.65 },
  materials: ['timber', 'bone', 'hide', 'rope'], w: 0.86, d: 0.62, h: 2.38, variants: 1,
  build: function (F) {
    /* Wall-mounted larch hatch-chute jambs & top lintel flush against z = -d/2 (-0.31), floor landing curb, inclined ladder & Aurochs-horn pole caps */
    for (const sx of [-0.38, 0.38]) F.box(sx, 0, -0.28, 0.06, 2.30, 0.06, 0, F.col('larchDark'), 'wood');
    F.box(0, 2.22, -0.27, 0.82, 0.10, 0.08, 0, F.col('larchDark'), 'wood');
    F.box(0, 0, 0.04, 0.82, 0.06, 0.48, 0, F.col('larchDark'), 'wood');
    for (const sx of [-0.28, 0.28]) {
      F.beam(sx, 0.04, 0.20, sx, 2.18, -0.22, 0.055, 0.055, F.col('larch'), 'wood');
      F.tube([[sx, 2.16, -0.22], [sx + sx * 0.12, 2.28, -0.20], [sx + sx * 0.06, 2.37, -0.18]], function (t) { return 0.032 * (1 - 0.65 * t); }, F.col('hornTip'), 'bone', { seg: 6 });
    }
    for (let k = 0; k < 6; k++) {
      const t = (k + 0.8) / 6.8, y = 0.06 + t * 2.04, z = 0.20 - t * 0.40;
      F.rod(-0.32, y, z, 0.32, y, z, 0.020, F.col('larch'), 'wood');
      for (const sx of [-0.28, 0.28]) F.cyl(sx, y - 0.025, z, 0.036, 0.05, 0, F.col('buckskin'), 'rope');
    }
    /* Rolled painted hide hatch-flap tied near the top */
    F.bolster(0, 1.98, -0.24, 0.68, 0.055, 0, F.col('hide'), 'hide');
  }
});

/* ================================================================ COURT / HAWROG & HALL OF HEROES (6 keys) */

FURN({
  key: 'kimr_court_hawrog_skull_throne', name: 'Hawrog war-king throne of mammoth tusks and Awrog skull', culture: 'kimr', tier: 'court', type: 'chair', role: 'throne', setting: 'indoor',
  rooms: ['hall', 'court', 'shrine'], anchor: 'wall', clearance: { front: 1.1, left: 0.4, right: 0.4 },
  materials: ['bone', 'hide', 'stone', 'rope'], w: 1.68, d: 1.06, h: 2.38, variants: 1,
  build: function (F) {
    /* Chaos-stone dais, mammoth-femur throne frame, shaggy mammoth-fleece seat, and Awrog skull at y = 1.62 m (>> 1.5 m rule!) */
    F.box(0, 0, 0, 1.56, 0.14, 1.00, 0, F.col('chaosDark'), 'stone');
    for (const sx of [-0.56, 0.56]) {
      F.box(sx, 0.14, 0.02, 0.14, 0.38, 0.82, 0, F.col('boneOld'), 'bone');
      /* Curved split-tusk armrests */
      F.tube([[sx, 0.52, -0.34], [sx * 1.04, 0.74, 0.04], [sx * 0.96, 0.78, 0.40]], function (t) { return 0.052 - 0.018 * t; }, F.col('ivory'), 'bone', { seg: 8 });
      /* Tall mammoth-tusk back standards arching up to frame the skull */
      F.tube([[sx * 0.92, 0.14, -0.38], [sx * 0.98, 1.08, -0.42], [sx * 0.62, 1.72, -0.36]], function (t) { return 0.065 - 0.025 * t; }, F.col('ivory'), 'bone', { seg: 8 });
    }
    F.box(0, 0.44, 0.02, 1.18, 0.08, 0.80, 0, F.col('larchDark'), 'bone');
    F.pillow(0, 0.56, 0.04, 1.10, 0.14, 0.74, 0, F.col('woolDark'), 'hide', { side: 0.4, puff: 0.6 });
    /* Painted aurochs-hide back mantle with 7-ring tapu'at labyrinth */
    F.box(0, 0.54, -0.40, 1.02, 1.04, 0.03, 0, F.col('hide'), 'hide');
    const kao = F.css(F.col('kaolin')), red = F.css(F.col('ochreRed')), chr = F.css(F.col('char'));
    F.decal(0, 0.60, -0.38, 0.90, 0.90, 0, 'kimr-throne-hide', function (g, W, H) {
      g.fillStyle = kao; g.fillRect(0, 0, W, H);
      KIMR_FX.terraceBand(g, W, 0, H * 0.12, red, chr);
      KIMR_FX.tapuat(g, W / 2, H * 0.56, W * 0.34, chr, red);
    }, 'hide');
    /* Great Awrog frontal skull at y = 1.62 m (horns sweep to 2.36 m, 1.54 m span) */
    KIMR_FX.awrogSkull(F, 0, 1.62, -0.34, 1.54);
  }
});

FURN({
  key: 'kimr_court_mask_house_rack', name: 'Pibl y Hol rack of Hirw case-masks and First Keeper mask', culture: 'kimr', tier: 'court', type: 'rack', setting: 'indoor',
  rooms: ['shrine', 'hall', 'court', 'store'], anchor: 'wall', clearance: { front: 0.85 },
  materials: ['timber', 'bone', 'hide', 'jade', 'ceramic'], w: 1.96, d: 0.52, h: 2.16, variants: 1,
  build: function (F) {
    /* Two-tier peeled-larch & mammoth-bone gallery rack holding 5 distinct-silhouette Hirw helmet masks */
    for (const sx of [-0.88, 0.88]) {
      F.box(sx, 0, -0.04, 0.09, 2.08, 0.38, 0, F.col('larchDark'), 'wood');
      F.cone(sx, 2.08, -0.04, 0.045, 0.08, 0, F.col('hornTip'), 'bone');
    }
    for (const y of [0.18, 0.92, 1.54]) F.box(0, y, -0.04, 1.88, 0.05, 0.40, 0, F.col('larch'), 'wood');
    const kao = F.css(F.col('kaolin')), chr = F.css(F.col('char')), red = F.css(F.col('ochreRed')),
      trq = F.css(F.col('turquoise')), hw = F.css(F.col('hallWhite'));
    /* Upper row (y = 1.59 m >= 1.5 m!): left = Hawrog horn mask, centre = First Keeper mask (ONLY piece w/ turquoise + 1 white Hall strip!), right = Dwsgr tusk mask */
    const upper = [[-0.58, 'hawrog'], [0, 'firstkeeper'], [0.58, 'dwsgr']];
    for (const [x, kind] of upper) {
      F.cyl(x, 1.59, 0.02, 0.14, 0.06, 0, F.col(kind === 'firstkeeper' ? 'woolCream' : 'woolDark'), 'hide');
      F.cyl(x, 1.65, 0.02, 0.115, 0.28, 0, F.col('kaolin'), 'hide');
      F.decal(x, 1.67, 0.14, 0.18, 0.24, 0, 'kimr-mask-' + kind, function (g, W, H) {
        g.fillStyle = kao; g.fillRect(0, 0, W, H);
        if (kind === 'firstkeeper') {
          g.fillStyle = trq; g.fillRect(W * 0.14, H * 0.14, W * 0.72, H * 0.16);
          g.fillStyle = hw; g.fillRect(W * 0.18, H * 0.33, W * 0.64, H * 0.07); /* the ONE white Hall-metal strip */
        } else {
          g.fillStyle = red; g.fillRect(W * 0.25, H * 0.14, W * 0.50, H * 0.12);
        }
        g.fillStyle = chr;
        g.fillRect(W * 0.15, H * 0.46, W * 0.26, H * 0.10);
        g.fillRect(W * 0.59, H * 0.46, W * 0.26, H * 0.10);
        g.fillRect(W * 0.38, H * 0.72, W * 0.24, H * 0.14);
      }, 'hide');
      if (kind === 'firstkeeper') {
        /* Turquoise brow inlay + kaolin stepped cloud-board crown */
        F.box(x, 1.88, 0.135, 0.06, 0.04, 0.015, 0, F.col('turquoise'), 'jade');
        F.box(x, 1.93, 0.02, 0.22, 0.12, 0.03, 0, F.col('turquoise'), 'ceramic');
        F.box(x, 2.05, 0.02, 0.12, 0.08, 0.03, 0, F.col('kaolin'), 'ceramic');
      } else if (kind === 'hawrog') {
        for (const s of [-1, 1]) F.tube([[x + s * 0.10, 1.90, 0.02], [x + s * 0.24, 1.98, 0.05], [x + s * 0.20, 2.13, 0.02]], 0.020, F.col('hornMid'), 'bone', { seg: 6 });
      } else {
        for (const s of [-1, 1]) F.tube([[x + s * 0.10, 1.78, 0.06], [x + s * 0.22, 1.88, 0.14], [x + s * 0.18, 2.04, 0.16]], 0.018, F.col('ivory'), 'bone', { seg: 6 });
      }
    }
    /* Lower shelf (y = 0.97 m): Bogi two-trunk ogre mask & tied women's hide mask-bundles */
    F.cyl(-0.44, 0.97, 0.02, 0.12, 0.28, 0, F.col('char'), 'hide');
    for (const s of [-1, 1]) F.tube([[-0.44 + s * 0.04, 1.12, 0.12], [-0.44 + s * 0.07, 1.00, 0.20], [-0.44 + s * 0.05, 0.88, 0.18]], 0.022, F.col('ochreRed'), 'hide', { seg: 6 });
    F.bolster(0.32, 1.12, 0.02, 0.56, 0.13, 0.2, F.col('hide'), 'hide');
    for (let b = 0; b < 3; b++) F.bolster(-0.48 + b * 0.48, 0.34, 0.02, 0.44, 0.12, F.TAU / 4, F.col(b % 2 ? 'buckskin' : 'hideDark'), 'hide');
  }
});

FURN({
  key: 'kimr_court_killhole_niche_shrine', name: 'Hall of Heroes kill-hole Mimbres bowl and handprint niche', culture: 'kimr', tier: 'court', type: 'shrine', setting: 'indoor',
  rooms: ['shrine', 'hall', 'court', 'living', 'bedroom'], anchor: 'wall', clearance: { front: 0.85 },
  materials: ['stone', 'plaster', 'ceramic', 'bone', 'emissive'], w: 1.38, d: 0.56, h: 1.92, variants: 1,
  build: function (F) {
    /* Stepped adobe-and-chaos-stone memorial niche washed in kaolin with red-ochre mourner handprints */
    F.box(0, 0, -0.02, 1.36, 0.58, 0.50, 0, F.col('chaosStone'), 'stone');
    F.box(0, 0.58, -0.06, 1.28, 1.16, 0.42, 0, F.col('kaolin'), 'plaster');
    F.box(0, 1.74, -0.08, 1.02, 0.10, 0.36, 0, F.col('kaolinWarm'), 'plaster');
    F.box(0, 1.84, -0.10, 0.68, 0.08, 0.30, 0, F.col('ochreRed'), 'plaster');
    /* Recessed dark niche back painted with mourner handprints */
    const kao = F.css(F.col('kaolin')), red = F.css(F.col('ochreRed')), chr = F.css(F.col('char'));
    F.decal(0, 0.66, 0.155, 1.12, 0.98, 0, 'kimr-niche-hands', function (g, W, H) {
      g.fillStyle = kao; g.fillRect(0, 0, W, H);
      KIMR_FX.terraceBand(g, W, 0, H * 0.12, red, chr);
      const pts = [[0.18, 0.34, -0.2], [0.82, 0.32, 0.22], [0.16, 0.68, 0.12], [0.84, 0.70, -0.18], [0.50, 0.26, 0]];
      for (const [px, py, rot] of pts) KIMR_FX.handprint(g, W * px, H * py, H * 0.22, red, rot);
    }, 'plaster');
    /* Tilted Mimbres black-on-kaolin funeral bowl with ragged ceremonial centre kill-hole + ivory finger-bone reliquary */
    F.lathe(0, 0.60, 0.02, [[0.08, 0], [0.22, 0.07], [0.26, 0.14]], 0, F.col('kaolin'), 'ceramic', { nu: 20, double: true });
    F.decal(0, 0.78, 0.16, 0.44, 0.44, 0, 'kimr-mimbres-killhole', function (g, W, H) {
      g.fillStyle = kao;
      g.beginPath(); g.arc(W / 2, H / 2, W * 0.47, 0, Math.PI * 2); g.fill();
      g.strokeStyle = chr; g.lineWidth = W * 0.04;
      g.beginPath(); g.arc(W / 2, H / 2, W * 0.43, 0, Math.PI * 2); g.stroke();
      g.beginPath(); g.arc(W / 2, H / 2, W * 0.34, 0, Math.PI * 2); g.stroke();
      /* Running Elg figure broken at the centre by the jagged black kill-hole */
      g.fillStyle = chr;
      g.fillRect(W * 0.30, H * 0.42, W * 0.40, H * 0.16);
      g.beginPath(); g.arc(W / 2, H / 2, W * 0.09, 0, Math.PI * 2); g.fill();
    }, 'ceramic');
    /* Ivory reliquary box & twin stone sloth-fat vigil lamps */
    F.box(0, 0.58, 0.17, 0.22, 0.09, 0.12, 0, F.col('ivory'), 'bone');
    for (const sx of [-0.46, 0.46]) {
      F.lathe(sx, 0.58, 0.14, [[0.05, 0], [0.09, 0.05], [0.08, 0.08]], 0, F.col('chaosDark'), 'stone', { nu: 12 });
      F.cone(sx, 0.66, 0.14, 0.022, 0.07, 0, F.col('flame'), 'glow');
    }
    F.lamp(0, 0.80, 0.28, 0.6, 4);
  }
});

FURN({
  key: 'kimr_court_ivory_greatsword_stand', name: 'Tusk-and-obsidian bleid greatsword stand', culture: 'kimr', tier: 'court', type: 'weapon', setting: 'indoor',
  rooms: ['hall', 'court', 'barracks', 'armoury', 'shrine'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['bone', 'obsidian', 'stone', 'hide'], w: 1.56, d: 0.54, h: 1.38, variants: 1,
  build: function (F) {
    /* Chaos-stone base with crossed mammoth-jawbone cradles displaying two canonical 1.44 m split-tusk obsidian-toothed bleid greatswords */
    F.box(0, 0, 0, 1.36, 0.12, 0.48, 0, F.col('chaosDark'), 'stone');
    for (const sx of [-0.48, 0.48]) {
      F.tube([[sx, 0.12, -0.16], [sx * 1.04, 0.68, 0], [sx * 0.94, 1.18, -0.06]], 0.042, F.col('boneOld'), 'bone', { seg: 8 });
      F.tube([[sx, 0.12, 0.16], [sx * 1.02, 0.54, 0.04], [sx * 0.92, 0.92, 0.08]], 0.036, F.col('bone'), 'bone', { seg: 8 });
    }
    /* Upper & lower horizontal bleid greatswords: curved split mammoth tusk + 14 prismatic black obsidian shark-teeth along both edges + dire-wolf jaw pommel */
    for (const [yc, zc] of [[1.04, -0.02], [0.64, 0.05]]) {
      const blade = [];
      for (let i = 0; i <= 8; i++) {
        const t = i / 8;
        blade.push([-0.46 + 1.18 * t, yc + 0.05 * Math.sin(Math.PI * t), zc]);
      }
      F.tube(blade, function (t) { return 0.034 * (1 - 0.52 * t); }, F.col('ivory'), 'bone', { seg: 6 });
      /* Rawhide grip & dire-wolf jaw pommel */
      F.rod(-0.68, yc, zc, -0.44, yc, zc, 0.026, F.col('hideDark'), 'hide');
      F.ell(-0.71, yc, zc, 0.045, 0.055, 0.035, 0, F.col('bone'), 'bone');
      /* Obsidian micro-blades inset along upper & lower edges */
      for (let k = 0; k < 11; k++) {
        const t = (k + 0.5) / 11, bx = -0.42 + 1.08 * t, by = yc + 0.05 * Math.sin(Math.PI * t);
        F.box(bx, by + 0.026, zc, 0.055, 0.024, 0.012, 0, F.col('obsidian'), 'obsidian');
        F.box(bx, by - 0.050, zc, 0.055, 0.024, 0.012, 0, F.col('obsidian'), 'obsidian');
      }
    }
  }
});

FURN({
  key: 'kimr_court_tally_hide_frame', name: 'Spring Count stretched hide frame with strokes-of-five tallies', culture: 'kimr', tier: 'court', type: 'board', job: 'herding', setting: 'both',
  rooms: ['hall', 'court', 'study', 'store', 'shrine'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'hide', 'bone', 'rope'], w: 1.84, d: 0.16, h: 1.76, variants: 1,
  build: function (F) {
    /* Horn-capped peeled-larch frame flush against z = -d/2 (-0.08), lacing a stretched pale tusker hide painted with strokes-in-fives under beast signs (ZERO script!) */
    for (const sx of [-0.86, 0.86]) {
      F.rod(sx, 0, -0.04, sx, 1.66, -0.04, 0.034, F.col('larchDark'), 'wood');
      F.cone(sx, 1.66, -0.04, 0.038, 0.09, 0, F.col('hornTip'), 'bone');
    }
    for (const y of [0.16, 1.56]) F.rod(-0.90, y, -0.04, 0.90, y, -0.04, 0.028, F.col('larch'), 'wood');
    F.box(0, 0.24, -0.03, 1.52, 1.24, 0.018, 0, F.col('kaolinWarm'), 'hide');
    for (let i = 0; i < 8; i++) {
      const t = (i + 0.5) / 8;
      for (const sx of [-1, 1]) F.rod(sx * 0.76, 0.26 + t * 1.18, -0.03, sx * 0.86, 0.26 + t * 1.18, -0.03, 0.006, F.col('hideDark'), 'rope');
    }
    const kao = F.css(F.col('kaolinWarm')), chr = F.css(F.col('char')), red = F.css(F.col('ochreRed')), yel = F.css(F.col('ochreYellow'));
    F.decal(0, 0.26, -0.016, 1.48, 1.20, 0, 'kimr-count-tally-hide', function (g, W, H) {
      g.fillStyle = kao; g.fillRect(0, 0, W, H);
      KIMR_FX.terraceBand(g, W, 0, H * 0.10, red, chr);
      /* 4 horizontal beast-quota rows: pictographic horn/tusk/antler/shell sign on left + strokes-of-five tallies across */
      for (let r = 0; r < 4; r++) {
        const y = H * (0.22 + r * 0.19);
        g.strokeStyle = red; g.lineWidth = Math.max(2, H * 0.022);
        g.beginPath();
        if (r === 0) { g.arc(W * 0.10, y + H * 0.04, H * 0.06, Math.PI, 0); }
        else if (r === 1) { g.moveTo(W * 0.06, y + H * 0.08); g.quadraticCurveTo(W * 0.12, y - H * 0.02, W * 0.15, y + H * 0.06); }
        else if (r === 2) { g.moveTo(W * 0.10, y + H * 0.09); g.lineTo(W * 0.10, y - H * 0.02); g.moveTo(W * 0.06, y + H * 0.02); g.lineTo(W * 0.14, y + H * 0.02); }
        else { g.ellipse(W * 0.10, y + H * 0.04, H * 0.06, H * 0.04, 0, 0, Math.PI * 2); }
        g.stroke();
        g.strokeStyle = chr; g.lineWidth = Math.max(2, W * 0.008);
        const groups = 5 - (r % 2);
        for (let gp = 0; gp < groups; gp++) {
          const gx = W * (0.22 + gp * 0.15);
          for (let st = 0; st < 4; st++) {
            g.beginPath(); g.moveTo(gx + st * W * 0.022, y - H * 0.03); g.lineTo(gx + st * W * 0.022, y + H * 0.09); g.stroke();
          }
          g.strokeStyle = gp === groups - 1 ? yel : red;
          g.beginPath(); g.moveTo(gx - W * 0.008, y + H * 0.08); g.lineTo(gx + W * 0.076, y - H * 0.02); g.stroke();
          g.strokeStyle = chr;
        }
      }
    }, 'hide');
  }
});

FURN({
  key: 'kimr_court_funeral_bier', name: 'Go Awd mammoth-pole and tusker-hide funeral bier', culture: 'kimr', tier: 'court', type: 'tomb', setting: 'both',
  rooms: ['shrine', 'hall', 'court', 'antechamber'], anchor: 'floor', clearance: { front: 0.9, back: 0.9, left: 0.5, right: 0.5 },
  materials: ['bone', 'timber', 'hide', 'ceramic'], w: 1.28, d: 2.48, h: 0.92, variants: 1,
  build: function (F) {
    /* Four mammoth-femur trestle legs supporting twin 2.44 m carrying poles with Aurochs-horn finials */
    for (const sx of [-0.46, 0.46]) {
      for (const sz of [-0.74, 0.74]) {
        F.beam(sx * 1.08, 0, sz, sx, 0.52, sz, 0.075, 0.075, F.col('boneOld'), 'bone');
        F.ball(sx * 1.08, 0.05, sz, 0.055, F.col('bone'), 'bone');
      }
      F.rod(sx, 0.52, -1.16, sx, 0.52, 1.16, 0.036, F.col('larch'), 'wood');
      for (const sz of [-1, 1]) F.cone(sx, 0.50, sz * 1.18, 0.04, 0.08, 0, F.col('hornTip'), 'bone');
    }
    /* Laced tusker-hide litter bed, draped kaolin funeral pall with side decals, and inverted Mimbres kill-hole bowl at the head */
    F.box(0, 0.52, 0, 0.96, 0.04, 1.84, 0, F.col('hideDark'), 'hide');
    F.pillow(0, 0.64, 0.06, 0.84, 0.18, 1.66, 0, F.col('kaolin'), 'hide', { side: 0.35, puff: 0.65 });
    for (const sx of [-0.46, 0.46]) F.box(sx, 0.22, 0, 0.02, 0.32, 1.54, 0, F.col('kaolin'), 'hide');
    const kao = F.css(F.col('kaolin')), red = F.css(F.col('ochreRed')), chr = F.css(F.col('char'));
    for (const sx of [-1, 1]) {
      F.decal(sx * 0.476, 0.23, 0, 1.48, 0.30, sx > 0 ? Math.PI / 2 : -Math.PI / 2, 'kimr-bier-shroud', function (g, W, H) {
        g.fillStyle = kao; g.fillRect(0, 0, W, H);
        KIMR_FX.terraceBand(g, W, 0, H * 0.22, red, chr);
        KIMR_FX.tapuat(g, W / 2, H * 0.56, H * 0.34, red, chr);
        KIMR_FX.herdRow(g, W * 0.06, W * 0.36, H * 0.68, H * 0.28, chr);
        KIMR_FX.herdRow(g, W * 0.64, W * 0.94, H * 0.68, H * 0.28, chr);
      }, 'hide');
    }
    /* Inverted Mimbres kill-hole burial bowl placed over the head + pair of crossed ivory tusks at the foot */
    F.dome(0, 0.72, -0.56, 0.18, 0.12, 0, F.col('kaolinWarm'), 'ceramic');
    F.cyl(0, 0.83, -0.56, 0.032, 0.02, 0, F.col('char'), 'ceramic');
    for (const sx of [-1, 1]) F.tube([[sx * 0.32, 0.70, 0.62], [0, 0.78, 0.72], [-sx * 0.24, 0.86, 0.80]], 0.018, F.col('ivory'), 'bone', { seg: 6 });
  }
});

/* ======================================================================
   Kimr Native Bath Suite (Wave C: strict 0.00 metalness, zero glass,
   zero coal, zero script — glyptodont carapace, mammoth bone/ivory, adobe & hide)
   ====================================================================== */
FURN({
  key: 'kimr_bath_carapace_tub', name: 'Inverted Glib glyptodont carapace sweat-bath tub on mammoth-rib cradle',
  culture: 'kimr', tier: 'common', type: 'vessel', role: 'bathtub', setting: 'indoor',
  rooms: ['bath'], anchor: 'floor', clearance: { front: 0.8, left: 0.4, right: 0.4 },
  materials: ['bone', 'stone', 'plaster', 'hide', 'rope'], w: 1.66, d: 0.98, h: 0.78, variants: 2,
  build: function (F) {
    const bn = F.col('boneOld'), sh = F.col('shellRosette'), ad = F.col('adobe'), st = F.col('chaosStone'), hd = F.col('hideDark');
    F.box(0, 0, 0, 1.56, 0.08, 0.88, 0, ad, 'plaster');
    for (const sx of [-0.54, 0, 0.54]) {
      F.tube([[sx, 0.08, -0.40], [sx, 0.24, 0], [sx, 0.08, 0.40]], 0.036, bn, 'bone', { seg: 8 });
    }
    F.lathe(0, 0.16, 0, [[0, 0], [0.38, 0], [0.64, 0.18], [0.72, 0.48], [0.66, 0.49], [0.56, 0.22], [0.30, 0.06], [0, 0.06]], 0, sh, 'bone', { nu: 18, lobes: { n: 10, amp: 0.035 } });
    for (let k = 0; k < 5; k++) F.blob(-0.24 + k * 0.12, 0.26, (k % 2 ? 0.08 : -0.06), 0.075, 0.06, k * 0.7, st, 'stone');
    F.pillow(0.58, 0.68, 0.16, 0.24, 0.05, 0.32, 0.15, F.col(F.variant ? 'woolCream' : 'buckskin'), 'hide', { side: 0.45 });
    for (const sx of [-0.54, 0.54]) F.cyl(sx, 0.18, 0.36, 0.045, 0.04, 0, hd, 'hide');
  }
});
FURN({
  key: 'kimr_bath_mammoth_privy', name: 'Hand-rounded adobe and mammoth-pelvis privy seat with rawhide lid',
  culture: 'kimr', tier: 'common', type: 'vessel', role: 'toilet', setting: 'indoor',
  rooms: ['bath'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['plaster', 'bone', 'hide', 'ceramic'], w: 0.68, d: 0.64, h: 0.96, variants: 1,
  build: function (F) {
    const ad = F.col('adobe'), bn = F.col('bone'), hd = F.col('hide'), kl = F.col('kaolinWarm');
    F.box(0, 0, -0.28, 0.66, 0.94, 0.08, 0, ad, 'plaster');
    F.box(0, 0, 0.02, 0.62, 0.40, 0.52, 0, ad, 'plaster');
    F.lathe(0, 0.40, 0.03, [[0, 0], [0.22, 0], [0.24, 0.04], [0.15, 0.04], [0.14, 0.01], [0, 0.01]], 0, bn, 'bone', { nu: 16 });
    F.cyl(0, 0.64, -0.21, 0.19, 0.025, Math.PI * 0.5, hd, 'hide');
    F.lathe(0.22, 0.42, -0.14, [[0, 0], [0.05, 0], [0.07, 0.08], [0.06, 0.14], [0.05, 0.14], [0.045, 0.02], [0, 0.02]], 0, kl, 'ceramic', { nu: 12 });
  }
});
FURN({
  key: 'kimr_bath_antler_bench', name: 'Peeled larch and mammoth-wool sweat-house bench',
  culture: 'kimr', tier: 'common', type: 'bench', setting: 'indoor',
  rooms: ['bath', 'antechamber'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'bone', 'hide'], w: 1.34, d: 0.46, h: 0.48, variants: 2,
  build: function (F) {
    const lr = F.col('larch'), bn = F.col('boneOld'), wl = F.col(F.variant ? 'woolDark' : 'woolCream');
    for (const sx of [-0.52, 0.52]) for (const sz of [-0.16, 0.16]) F.rod(sx, 0, sz, sx, 0.38, sz, 0.036, bn, 'bone');
    F.box(0, 0.38, 0, 1.34, 0.055, 0.46, 0, lr, 'wood');
    F.pillow(0, 0.455, 0, 1.18, 0.05, 0.38, 0, wl, 'hide', { side: 0.45 });
  }
});
