/* ======================================================================
   Lizardmen furniture: common and court tiers (kits/lizardmen/DESIGN.md; LORE.md 6.22).
   Archaic Shang/Zhou patinated cupro-tin cast bronze (leiwen squared thunder-spirals with one
   deliberate fracture — the Lie — and bilateral taotie masks), oxblood and mirror-black sap
   lacquer, Rift hexapod chitin and sorted bone, cured hide, bundled marsh-reed, polygonal
   grey-green basalt, and Mohenjo-daro baked brick. Zero iron/steel, zero woven cloth, zero
   Aztec jade or feathered serpents; odd counts (7, 11, 13) and 1.25x recursive caste steps.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('lizardmen', { name: 'Lizardmen', pack: null, influences: 'Shang and Zhou bronzes (leiwen, taotie, bianzhong); Mohenjo-daro brick and seals; exoskeletal bone and reed',
  materials: 'patinated cupro-tin bronze, oxblood and ebony lacquer, hexapod chitin and bone, cured hide, marsh reed, polygonal basalt, baked brick',
  palette: {
    /* canonical Shang-bronze, lacquer, reed, chitin, hide & basalt palette */
    lacquerOxblood: 0x7a1e1c, lacquerBlack: 0x1c1817, lacquerIrid: 0x263834,
    bronzeCast: 0x8f7242, bronzeDark: 0x594628, bronzeVerdigris: 0x3d826c, bronzePatina: 0x589c84,
    reedBundle: 0xb8a46a, reedDark: 0x7d6e42, reedPale: 0xcab982,
    hideCured: 0x745a40, hideDark: 0x4c3928, hideAmber: 0xa87834, chitinDark: 0x2e2822, chitinPlate: 0x4b4236,
    boneIvory: 0xe6dec6, boneAged: 0xc2b494, brickBaked: 0x9c5a3c, brickDark: 0x6e3c28,
    stoneBasalt: 0x3c403c, basaltLight: 0x585e58, stoneMud: 0x6a5a44, clayOlive: 0x7a7044,
    flame: 0xffb04a, ember: 0xd9762c, eggCream: 0xe8dcc0, sandWarm: 0xc8a870, sporeTeal: 0x5ec2b0,
    /* back-compat aliases so any external FPAL['lizardmen'] lookup stays valid without cloth/jade materials */
    timberSwamp: 0x4e5436, timberSwampDark: 0x34381f, timberDrift: 0x8a8468, timberDriftDark: 0x5e5a44, timberDriftLight: 0xa8a288,
    clothMoss: 0x6e6844, clothRust: 0x7a1e1c, clothOchre: 0xa88a48, clothBlack: 0x1c1817, clothSand: 0xb8a46a,
    scaleJade: 0x3d826c, scaleTurquoise: 0x589c84, scaleJadeDark: 0x285848, copper: 0x8f7242
  } });
/* END PALETTE */

const LIZ_FX = {
  /* Squared leiwen spiral band with mirrored chirality and EXACTLY ONE deliberate break (the Lie) */
  leiwenBand: function (g, W, y0, bh, strokeCol, lieCol) {
    const cell = Math.max(18, bh * 0.86), nx = Math.max(2, Math.floor(W / cell)), xOff = (W - nx * cell) * 0.5;
    const lieIdx = Math.floor(nx * 0.62);
    g.lineCap = 'square';
    g.lineWidth = Math.max(1.6, cell * 0.09);
    for (let i = 0; i < nx; i++) {
      const cx = xOff + (i + 0.5) * cell, cy = y0 + bh * 0.5, chir = i < nx / 2 ? 1 : -1;
      let x = -cell * 0.38 * chir, y = -bh * 0.38, dir = 0, lenX = cell * 0.76, lenY = bh * 0.76;
      const gapX = cell * 0.19, gapY = bh * 0.19;
      for (let s = 0; s < 7; s++) {
        const horiz = dir % 2 === 0;
        const dx = horiz ? [1, 0, -1, 0][dir] * chir * lenX : 0;
        const dy = horiz ? 0 : [0, 1, 0, -1][dir] * lenY;
        if (!(i === lieIdx && s === 3)) {
          g.strokeStyle = (i === lieIdx && s === 4 && lieCol) ? lieCol : strokeCol;
          g.beginPath(); g.moveTo(cx + x, cy + y); g.lineTo(cx + x + dx, cy + y + dy); g.stroke();
        }
        x += dx; y += dy; dir = (dir + 1) % 4;
        if (s % 2 === 1) { lenX -= gapX; lenY -= gapY; }
        if (lenX < gapX * 0.8 || lenY < gapY * 0.8) break;
      }
    }
  },
  /* Bilateral Shang taotie bronze mask that dissolves into angular leiwen hooks + spiral-eye pupils */
  taotie: function (g, cx, cy, w, h, mainCol, eyeCol) {
    g.save();
    g.strokeStyle = mainCol;
    g.fillStyle = mainCol;
    g.lineCap = 'square';
    g.lineWidth = Math.max(2, Math.min(w, h) * 0.055);
    for (const sx of [-1, 1]) {
      /* Outer C-horn & jaw hook */
      g.beginPath();
      g.moveTo(cx + sx * w * 0.06, cy - h * 0.32);
      g.lineTo(cx + sx * w * 0.42, cy - h * 0.32);
      g.lineTo(cx + sx * w * 0.42, cy - h * 0.06);
      g.lineTo(cx + sx * w * 0.24, cy - h * 0.06);
      g.stroke();
      g.beginPath();
      g.moveTo(cx + sx * w * 0.10, cy + h * 0.14);
      g.lineTo(cx + sx * w * 0.38, cy + h * 0.14);
      g.lineTo(cx + sx * w * 0.38, cy + h * 0.34);
      g.lineTo(cx + sx * w * 0.16, cy + h * 0.34);
      g.stroke();
      /* Spiral pupil eye of caste rank */
      const ex = cx + sx * w * 0.20, ey = cy - h * 0.02, er = Math.min(w, h) * 0.13;
      g.strokeStyle = eyeCol || mainCol;
      g.beginPath();
      for (let k = 0; k <= 20; k++) {
        const t = k / 20, a = sx * t * Math.PI * 3.5, r = er * (1 - 0.82 * t);
        const px = ex + Math.cos(a) * r, py = ey + Math.sin(a) * r;
        if (k === 0) g.moveTo(px, py); else g.lineTo(px, py);
      }
      g.stroke();
      g.strokeStyle = mainCol;
    }
    /* Central nasal ridge */
    g.fillRect(cx - w * 0.035, cy - h * 0.36, w * 0.07, h * 0.72);
    g.restore();
  },
  /* Canonical 5 base glyphs: 0 serpent, 1 memory, 2 node, 3 Coil, 4 fracture (the Lie) */
  glyph: function (g, cx, cy, s, kind, col) {
    g.strokeStyle = col;
    g.lineWidth = Math.max(1.5, s * 0.14);
    g.lineCap = 'square';
    const k = ((kind % 5) + 5) % 5;
    g.beginPath();
    if (k === 0) {
      g.moveTo(cx - s * 0.35, cy - s * 0.38); g.lineTo(cx - s * 0.35, cy); g.lineTo(cx + s * 0.35, cy); g.lineTo(cx + s * 0.35, cy + s * 0.38);
    } else if (k === 1) {
      g.moveTo(cx - s * 0.38, cy - s * 0.22); g.lineTo(cx + s * 0.38, cy - s * 0.22);
      g.moveTo(cx - s * 0.38, cy + s * 0.22); g.lineTo(cx + s * 0.38, cy + s * 0.22);
    } else if (k === 2) {
      g.moveTo(cx, cy - s * 0.42); g.lineTo(cx, cy + s * 0.42);
      g.moveTo(cx - s * 0.42, cy); g.lineTo(cx + s * 0.42, cy);
    } else if (k === 3) {
      g.moveTo(cx - s * 0.36, cy + s * 0.36); g.lineTo(cx - s * 0.36, cy - s * 0.36);
      g.lineTo(cx + s * 0.36, cy - s * 0.36); g.lineTo(cx + s * 0.36, cy + s * 0.14); g.lineTo(cx + s * 0.04, cy + s * 0.14);
    } else {
      g.moveTo(cx - s * 0.40, cy); g.lineTo(cx - s * 0.08, cy);
      g.moveTo(cx + s * 0.12, cy); g.lineTo(cx + s * 0.40, cy);
      g.moveTo(cx, cy - s * 0.40); g.lineTo(cx, cy - s * 0.12);
    }
    g.stroke();
  }
};

const LIZ_COMMON = {
  emblem: { field: 'hideCured', edge: 'lacquerBlack', band: 'lacquerOxblood', ink: 'bronzeVerdigris', ink2: 'lacquerBlack' },
  wood: 'reedBundle', woodDark: 'reedDark', woodLight: 'reedPale', woodFam: 'reed',
  cloth: ['hideCured', 'reedBundle', 'lacquerOxblood', 'hideAmber'], clothFam: 'hide',
  accent: 'bronzeVerdigris', accentFam: 'bronze', metal: 'bronzeCast', metalFam: 'bronze',
  clay: 'brickBaked', clayFam: 'terracotta', stone: 'stoneBasalt', stoneFam: 'stone', rope: 'reedPale',
  flame: 'flame', ember: 'ember',
  legs: 'lashed', motif: 'step', bedBase: 'woven', seat: 'woven', finial: 'point',
  hearth: 'stone', fire: 'pit', lamp: 'oil', rug: 'reed', screen: 'reed', store: 'baskets',
  shelfFill: 'tablets', rack: 'spears', art: 'relief', art2: 'skull', statue: 'obelisk', tapestry: 'spiral',
  canopy: false, board: 'slate'
};
const LIZ_COURT = Object.assign({}, LIZ_COMMON, {
  wood: 'lacquerOxblood', woodDark: 'lacquerBlack', woodLight: 'bronzeCast', woodFam: 'lacquer',
  cloth: ['lacquerBlack', 'hideCured', 'lacquerOxblood', 'hideAmber'], clothFam: 'hide',
  accent: 'bronzePatina', accentFam: 'bronze', motif: 'step', finial: 'point', statue: 'obelisk', screen: 'carved', rug: 'reed'
});

FK.set({ culture: 'lizardmen', tier: 'common', S: LIZ_COMMON, names: {
  bed: 'Bundled-reed sleeping frame', bench: 'Lashed cane bench', chair: 'Reed-and-bone seat', stool: 'Hexapod-bone stool', table: 'Lacquered reed table',
  low_table: 'Low allotment tray-table', desk: 'Oracle-bone incising desk', chest: 'Bronze-bound hide coffer', bookcase: 'Tablet and jar rack', wall_shelves: 'Reed basket shelves',
  store: 'Coiled reed baskets', hearth: 'Basalt ember hearth', fire: 'Geothermal fire pit', lamp: 'Bronze tallow lamp on a post', candle: 'Bronze oil cup',
  hanging: 'Suspended bronze oil bowl', rug: 'Plaited marsh-reed mat', screen: 'Split-cane reed screen', counter: 'Allotment tally counter', workbench: 'Maker\'s bone-and-reed bench',
  loom: 'Reed mat-weaving frame', rack: 'Harpoon and spear rack', ladder: 'Lashed cane ladder', board: 'Basalt 5-glyph slab', art: 'Leiwen bronze relief', bowl: 'Baked-clay allotment bowl',
  jug: 'Spouted bronze jue and cups', books: 'Incised plastron tablets' },
  override: {
    bed: { name: 'Heated basalt basking slab', w: 1.3, d: 2.0, h: 0.5, variants: 2, variantNames: ['bare basalt', 'with marsh-reed nest'], materials: ['stone', 'reed', 'hide', 'emissive'], build: function (F) {
      const st = F.col('stoneBasalt');
      F.box(0, 0, 0, 1.3, 0.3, 2.0, 0, st, 'stone');
      F.box(0, 0.3, 0, 1.22, 0.06, 1.92, 0, F.shade(st, 0.12), 'stone');
      for (let i = 0; i < 3; i++) F.box(-0.35 + i * 0.35, 0.1, 1.01, 0.2, 0.1, 0.02, 0, F.col('ember'), 'glow');
      if (F.variant === 1) {
        for (let i = 0; i < 11; i++) F.box(F.rr(-0.4, 0.4), 0.36, F.rr(-0.6, 0.6), F.rr(0.3, 0.6), 0.03, 0.08, F.rr(-1.2, 1.2), F.shade('reedPale', F.rr(-0.15, 0.1)), 'reed');
        F.pillow(0, 0.42, 0, 0.78, 0.09, 0.92, 0, F.col('hideCured'), 'hide', { round: 2.5, puff: 0.5 });
      }
      F.lamp(0, 0.2, 1.0, 0.4, 3);
    } }
  } });

FK.set({ culture: 'lizardmen', tier: 'court', S: LIZ_COURT, names: {
  bed: 'Interpreter\'s oxblood basking dais', throne: 'Taotie bronze-and-tusk seat', divan: 'Lacquer basking couch', table: 'Oxblood lacquer table', low_table: 'Low lacquer seal table',
  desk: 'Interpreter\'s glyph desk', cabinet: 'Verdigris-inlaid lacquer cabinet', bookcase: 'Archive stela shelves', hearth: 'Polygonal basalt hearth', fire: 'Shang bronze fire-basin',
  lamp: 'Verdigris bronze lamp stand', candelabra: 'Seven-branch bronze lamp', hanging: 'Suspended taotie bronze bowl', carpet: 'Bound reed-and-hide floor mat', screen: 'Carved leiwen lacquer screen',
  tapestry: 'Cured hide Coil hanging', art: 'Taotie bronze mask relief', statue: 'Twisted basalt Coil obelisk', jug: 'Verdigris bronze jue ewer', bowl: 'Oxblood lacquer offering bowl' } });

FURN({
  key: 'lizardmen_court_egg_cradle', name: 'Fermat-whorl clutch incubation cradle', culture: 'lizardmen', tier: 'court', type: 'shrine', setting: 'indoor',
  rooms: ['shrine', 'bedroom', 'court', 'hall'], anchor: 'floor', clearance: { front: 0.6, back: 0.4, left: 0.4, right: 0.4 },
  materials: ['stone', 'bone', 'bronze', 'emissive'],
  w: 1.16, d: 1.16, h: 0.74, variants: 1,
  build: function (F) {
    const st = F.col('stoneBasalt'), sand = F.col('sandWarm'), egg = F.col('eggCream');
    F.lathe(0, 0, 0, [[0.44, 0], [0.54, 0.18], [0.50, 0.34], [0.56, 0.44]], 0, st, 'stone', { nu: 14, lobes: { n: 7, amp: 0.03 } });
    F.cyl(0, 0.43, 0, 0.51, 0.03, 0, sand, 'stone');
    /* Odd count of 7 mottled leathery eggs arranged on a 137.5-deg phyllotaxis whorl */
    for (let i = 0; i < 7; i++) {
      const a = i * 2.39996, r = i === 0 ? 0 : 0.14 + i * 0.038;
      F.ell(Math.cos(a) * r, 0.54, Math.sin(a) * r, 0.075, 0.12, 0.075, a, F.shade(egg, F.rr(-0.06, 0.04)), 'bone');
    }
    /* Cast-bronze leiwen rim collar & geothermal ember vents */
    F.lathe(0, 0.35, 0, [[0.515, 0], [0.568, 0.06], [0.555, 0.09]], 0, F.col('bronzeVerdigris'), 'bronze', { nu: 14 });
    F.blob(0, 0.12, 0, 0.42, 0.04, 0, F.col('ember'), 'glow');
    F.lamp(0, 0.5, 0, 0.35, 3);
  }
});

/* ================================================================ 8 NEW DESIGN.MD §4–6 MASTERWORK PIECES */

FURN({
  key: 'lizardmen_common_caste_trough', name: '1.25x caste-stepped lacquered sleeping trough', culture: 'lizardmen', tier: 'common', type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'barracks', 'dormitory', 'cottage', 'living'], anchor: 'floor', clearance: { front: 0.55 },
  materials: ['stone', 'lacquer', 'reed', 'hide', 'bronze'],
  w: 1.56, d: 3.96, h: 0.78, variants: 6,
  variantNames: ['Caste 1 Tender (1.30 m)', 'Caste 2 Maker (1.62 m)', 'Caste 3 Drover (2.03 m)', 'Caste 4 Line Warrior (2.54 m)', 'Caste 5 Interpreter (3.17 m)', 'Caste 6 Bulwark (3.96 m)'],
  variantDims: [
    { w: 0.68, d: 1.30, h: 0.38 },
    { w: 0.80, d: 1.62, h: 0.44 },
    { w: 0.95, d: 2.03, h: 0.51 },
    { w: 1.12, d: 2.54, h: 0.59 },
    { w: 1.32, d: 3.17, h: 0.68 },
    { w: 1.56, d: 3.96, h: 0.78 }
  ],
  build: function (F) {
    const v = Math.min(5, Math.max(0, F.variant | 0));
    const dims = [
      [0.68, 1.30, 0.38], [0.80, 1.62, 0.44], [0.95, 2.03, 0.51],
      [1.12, 2.54, 0.59], [1.32, 3.17, 0.68], [1.56, 3.96, 0.78]
    ][v];
    const W = dims[0], D = dims[1], H = dims[2];
    const lac = v >= 4 ? 'lacquerOxblood' : 'lacquerBlack';
    /* Battered basalt plinth + angled 105-deg trough cheeks with cast-bronze corner brackets */
    F.box(0, 0, 0, W * 0.94, H * 0.34, D * 0.96, 0, F.col('stoneBasalt'), 'stone');
    F.box(0, H * 0.34, 0, W * 0.90, H * 0.08, D * 0.92, 0, F.col(lac), 'lacquer');
    for (const sx of [-1, 1]) {
      F.beam(sx * W * 0.43, H * 0.38, 0, sx * W * 0.46, H * 0.86, 0, 0.04, D * 0.90, F.col(lac), 'lacquer');
      for (const sz of [-1, 1]) F.box(sx * W * 0.45, H * 0.40, sz * D * 0.44, 0.055, H * 0.42, 0.06, 0, F.col('bronzeVerdigris'), 'bronze');
    }
    /* Head & tail end-plates (notched at +z foot for the Lizardman's tail!) */
    F.box(0, H * 0.38, -D * 0.45, W * 0.90, H * 0.58, 0.05, 0, F.col(lac), 'lacquer');
    for (const sx of [-1, 1]) F.box(sx * W * 0.28, H * 0.38, D * 0.45, W * 0.30, H * 0.34, 0.045, 0, F.col(lac), 'lacquer');
    /* Plaited marsh-reed bed liner & cured hide bolster */
    F.pillow(0, H * 0.48, 0.02, W * 0.78, H * 0.14, D * 0.82, 0, F.col('reedBundle'), 'reed', { side: 0.4, puff: 0.35 });
    F.bolster(0, H * 0.60, -D * 0.32, W * 0.68, H * 0.11, 0, F.col('hideCured'), 'hide');
  }
});

FURN({
  key: 'lizardmen_common_nested_armour_stand', name: 'Six-caste 1.25x graduated Shang-bronze and chitin panoply row', culture: 'lizardmen', tier: 'common', type: 'rack', role: 'armour_stand', setting: 'indoor',
  rooms: ['barracks', 'armoury', 'hall', 'guard', 'dormitory'], anchor: 'wall', clearance: { front: 0.75 },
  materials: ['stone', 'bone', 'lacquer', 'bronze', 'hide'], w: 2.84, d: 0.60, h: 2.42, variants: 1,
  build: function (F) {
    /* Stepped Mohenjo-daro brick-and-basalt plinth & wall-flush oxblood rack frame holding 6 empty lamellar suits scaled by 1.25x per caste */
    F.box(0, 0, -0.02, 2.78, 0.12, 0.54, 0, F.col('stoneBasalt'), 'stone');
    for (const sx of [-1.34, 1.34]) F.box(sx, 0.12, -0.26, 0.08, 2.22, 0.07, 0, F.col('lacquerBlack'), 'lacquer');
    for (const y of [0.86, 2.26]) F.box(0, y, -0.26, 2.76, 0.07, 0.06, 0, F.col('lacquerOxblood'), 'lacquer');
    const xs = [-1.14, -0.78, -0.38, 0.06, 0.54, 1.04];
    let hCur = 0.72;
    for (let c = 0; c < 6; c++) {
      const x = xs[c], H = Math.min(2.20, hCur), wS = 0.15 + c * 0.040;
      /* Bone spine post & crossbar */
      F.rod(x, 0.12, -0.02, x, 0.12 + H, -0.02, 0.014 + c * 0.003, F.col('boneAged'), 'bone');
      F.rod(x - wS, 0.12 + H * 0.74, -0.02, x + wS, 0.12 + H * 0.74, -0.02, 0.012 + c * 0.002, F.col('lacquerOxblood'), 'lacquer');
      /* 3 tiers of chest-proportioned oxblood-lacquered chitin & verdigris Shang-bronze lamellar cuirass plates */
      for (let tier = 0; tier < 3; tier++) {
        const yt = 0.12 + H * (0.36 + tier * 0.13), wt = wS * (1.85 - tier * 0.16), dt = Math.min(0.36, 0.16 + c * 0.032);
        F.box(x, yt, 0.01, wt, H * 0.125, dt, 0, F.col(c >= 4 || tier === 1 ? 'bronzeVerdigris' : 'lacquerOxblood'), c >= 4 || tier === 1 ? 'bronze' : 'lacquer');
      }
      /* Cranial snout-crest helm on top of the post */
      F.cone(x, 0.12 + H * 0.88, 0.02, wS * 0.40, H * 0.15, 0, F.col(c % 2 ? 'bronzeCast' : 'chitinPlate'), c % 2 ? 'bronze' : 'hide');
      F.beam(x, 0.12 + H * 0.90, 0.03, x, 0.12 + H * 0.85, 0.09 + c * 0.015, wS * 0.28, 0.03, F.col('bronzeVerdigris'), 'bronze');
      hCur *= 1.25;
    }
  }
});

FURN({
  key: 'lizardmen_common_ge_ji_rack', name: 'Seven-pole oxblood rib rack of bronze ge, ji and harpoons', culture: 'lizardmen', tier: 'common', type: 'weapon', setting: 'both',
  rooms: ['barracks', 'armoury', 'guard', 'hall', 'workshop'], anchor: 'wall', clearance: { front: 0.65 },
  materials: ['bone', 'lacquer', 'bronze', 'reed'], w: 1.88, d: 0.46, h: 2.18, variants: 1,
  build: function (F) {
    /* Pointed crossed hexapod-rib standards lacquered oxblood with bronze leiwen collars */
    F.box(0, 0, -0.04, 1.82, 0.10, 0.36, 0, F.col('stoneBasalt'), 'lacquer');
    for (const sx of [-0.82, 0.82]) {
      F.tube([[sx, 0.10, 0.10], [sx * 0.96, 1.05, -0.06], [sx * 0.86, 1.98, -0.14]], 0.032, F.col('boneIvory'), 'bone', { seg: 8 });
      F.tube([[sx, 0.10, -0.16], [sx * 0.98, 1.05, -0.02], [sx * 0.90, 1.96, 0.08]], 0.028, F.col('lacquerOxblood'), 'lacquer', { seg: 8 });
    }
    for (const y of [0.58, 1.44]) F.box(0, y, -0.05, 1.76, 0.05, 0.07, 0, F.col('lacquerOxblood'), 'lacquer');
    /* Odd count of 7 archaic Shang bronze polearms: ge dagger-axes, ji halberds & 3-barbed toggle harpoons */
    for (let i = 0; i < 7; i++) {
      const x = -0.69 + i * 0.23;
      F.rod(x, 0.10, -0.02, x, 1.88, -0.05, 0.015, F.col(i % 2 ? 'lacquerBlack' : 'lacquerOxblood'), 'lacquer');
      if (i % 3 === 0) {
        /* Ge bronze dagger-axe: horizontal yuan blade + nei tang */
        F.box(x + 0.06, 1.78, -0.05, 0.22, 0.045, 0.014, 0, F.col('bronzeVerdigris'), 'bronze');
        F.box(x, 1.72, -0.05, 0.035, 0.14, 0.02, 0, F.col('bronzeCast'), 'bronze');
      } else if (i % 3 === 1) {
        /* Ji halberd: ge cross-blade + terminal矛 mao spearhead */
        F.box(x - 0.06, 1.76, -0.05, 0.20, 0.04, 0.014, 0, F.col('bronzeCast'), 'bronze');
        F.cone(x, 1.88, -0.05, 0.026, 0.26, 0, F.col('bronzeVerdigris'), 'bronze');
      } else {
        /* 3-barbed Iguana bronze harpoon */
        F.cone(x, 1.88, -0.05, 0.022, 0.24, 0, F.col('bronzePatina'), 'bronze');
        for (let b = 0; b < 3; b++) F.beam(x, 1.92 + b * 0.055, -0.05, x + (b % 2 ? 0.045 : -0.045), 1.88 + b * 0.055, -0.05, 0.012, 0.012, F.col('bronzeVerdigris'), 'bronze');
      }
    }
  }
});

FURN({
  key: 'lizardmen_common_butcher_bone_bins', name: 'Bone-hall stock sorting bins and stretched hide frame', culture: 'lizardmen', tier: 'common', type: 'storage', role: 'bin', job: 'butchery', setting: 'both',
  rooms: ['workshop', 'store', 'yard'], anchor: 'wall', clearance: { front: 0.75 },
  materials: ['stone', 'terracotta', 'bone', 'hide', 'lacquer', 'rope'], w: 1.92, d: 0.74, h: 1.84, variants: 1,
  build: function (F) {
    /* Orderly baked-brick & basalt 3-compartment stock bins backed flush to z = -d/2 (-0.37), sorting dried brown bone by length and curvature (DESIGN.md §5: zero gore, clinical order) */
    F.box(0, 0, -0.04, 1.88, 0.56, 0.64, 0, F.col('brickBaked'), 'terracotta');
    for (let p = 0; p < 4; p++) F.box(-0.90 + p * 0.60, 0.56, -0.04, 0.06, 0.22, 0.64, 0, F.col('stoneBasalt'), 'stone');
    /* Bin 0: straight long bones; Bin 1: curved hexapod/saurian ribs; Bin 2: sorted crania & vertebrae */
    for (let k = 0; k < 6; k++) F.rod(-0.76 + (k % 3) * 0.14, 0.54, -0.18, -0.74 + (k % 3) * 0.14, 0.82, 0.18, 0.022, F.col(k % 2 ? 'boneAged' : 'boneIvory'), 'bone');
    for (let k = 0; k < 5; k++) {
      const x = -0.18 + k * 0.09;
      F.tube([[x, 0.56, -0.22], [x, 0.84, 0.00], [x, 0.66, 0.20]], 0.018, F.col('boneAged'), 'bone', { seg: 6 });
    }
    for (let k = 0; k < 4; k++) F.ell(0.46 + (k % 2) * 0.22, 0.64, -0.10 + Math.floor(k / 2) * 0.20, 0.08, 0.09, 0.09, 0.3 * k, F.col('boneIvory'), 'bone');
    /* Upper lacquered bone frame flush against z = -0.34 stretching a cured pale hide on taut reed cords */
    for (const sx of [-0.86, 0.86]) F.rod(sx, 0.56, -0.33, sx, 1.80, -0.33, 0.026, F.col('lacquerBlack'), 'lacquer');
    for (const y of [0.88, 1.78]) F.rod(-0.88, y, -0.33, 0.88, y, -0.33, 0.022, F.col('lacquerOxblood'), 'lacquer');
    F.box(0, 0.96, -0.33, 1.44, 0.74, 0.016, 0, F.col('hideCured'), 'hide');
    for (let i = 0; i < 7; i++) {
      const x = -0.66 + i * 0.22;
      F.rod(x, 1.70, -0.33, x, 1.78, -0.33, 0.005, F.col('reedPale'), 'rope');
      F.rod(x, 0.88, -0.33, x, 0.96, -0.33, 0.005, F.col('reedPale'), 'rope');
    }
  }
});

FURN({
  key: 'lizardmen_common_bronze_casting_moulds', name: 'Baked-brick piece-moulds and 9:1 cupro-tin bronze crucible', culture: 'lizardmen', tier: 'common', type: 'workstation', job: 'smithing', setting: 'both',
  rooms: ['smithy', 'workshop', 'yard'], anchor: 'floor', clearance: { front: 0.85 },
  materials: ['terracotta', 'stone', 'bronze', 'emissive', 'rope'], w: 1.68, d: 0.92, h: 0.98, variants: 1,
  build: function (F) {
    /* Mohenjo-daro baked-brick casting bench with recessed leiwen relief apron */
    F.box(0, 0, 0, 1.64, 0.64, 0.86, 0, F.col('brickBaked'), 'terracotta');
    F.box(0, 0.64, 0, 1.68, 0.06, 0.90, 0, F.col('stoneBasalt'), 'stone');
    const brk = F.css(F.col('brickDark')), vrd = F.css(F.col('bronzeVerdigris')), emb = F.css(F.col('ember'));
    F.decal(0, 0.28, 0.434, 1.32, 0.24, 0, 'liz-piece-mould', function (g, W, H) {
      g.fillStyle = brk; g.fillRect(0, 0, W, H);
      LIZ_FX.leiwenBand(g, W, H * 0.14, H * 0.72, vrd, emb);
    }, 'terracotta');
    /* Two-part ceramic piece-moulds bound in reed cord + open mould half showing recessed bronze ge-blade cavity */
    F.box(-0.46, 0.70, -0.06, 0.44, 0.18, 0.34, 0.08, F.col('brickDark'), 'terracotta');
    for (const dx of [-0.12, 0.12]) F.box(-0.46 + dx, 0.70, -0.06, 0.03, 0.19, 0.36, 0.08, F.col('reedPale'), 'rope');
    F.box(0.06, 0.70, -0.08, 0.42, 0.09, 0.32, -0.05, F.col('brickBaked'), 'terracotta');
    F.box(0.06, 0.79, -0.08, 0.28, 0.012, 0.07, -0.05, F.col('bronzeVerdigris'), 'bronze');
    F.box(0.02, 0.79, -0.08, 0.06, 0.012, 0.20, -0.05, F.col('bronzeVerdigris'), 'bronze');
    /* Thick-walled clay crucible glowing with molten bronze, bronze jaw-tongs & 3 verdigris oxhide ingots */
    F.lathe(0.54, 0.70, -0.04, [[0.08, 0], [0.15, 0.10], [0.14, 0.22], [0.11, 0.25]], 0, F.col('stoneBasalt'), 'stone', { nu: 14 });
    F.cyl(0.54, 0.93, -0.04, 0.095, 0.02, 0, F.col('flame'), 'glow');
    F.rod(0.28, 0.73, 0.24, 0.66, 0.78, 0.12, 0.012, F.col('bronzeCast'), 'bronze');
    for (let i = 0; i < 3; i++) {
      F.box(-0.52 + i * 0.26, 0.70 + (i === 1 ? 0.05 : 0), 0.24, 0.22, 0.048, 0.14, 0.05 * i, F.col(i % 2 ? 'bronzeVerdigris' : 'bronzeCast'), 'bronze');
    }
    F.lamp(0.54, 0.96, 0, 0.5, 4);
  }
});

FURN({
  key: 'lizardmen_court_shang_ding_vessel', name: 'Monumental three-legged Shang taotie bronze ding cauldron', culture: 'lizardmen', tier: 'court', type: 'brazier', setting: 'both',
  rooms: ['hall', 'court', 'shrine', 'antechamber'], anchor: 'floor', clearance: { front: 0.7, back: 0.7, left: 0.7, right: 0.7 },
  materials: ['bronze', 'stone', 'emissive'], w: 1.24, d: 1.24, h: 1.46, variants: 1,
  build: function (F) {
    /* Polygonal basalt floor slab + 3 heavy fluted columnar Shang ding legs */
    F.frustum(0, 0, 0, 0.56, 0.52, 0.10, 0.2, F.col('stoneBasalt'), 'stone', 7);
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3 + Math.PI / 6;
      F.lathe(Math.cos(a) * 0.34, 0.10, Math.sin(a) * 0.34, [
        [0.085, 0], [0.068, 0.18], [0.082, 0.38], [0.105, 0.56]
      ], 0, F.col('bronzeCast'), 'bronze', { nu: 14, flute: { n: 6, amp: 0.05 } });
    }
    /* Deep hemispherical-to-flanged verdigris bronze cauldron with vertical cast flanges & whorl bosses */
    F.lathe(0, 0.56, 0, [
      [0.24, 0], [0.48, 0.14], [0.54, 0.36], [0.51, 0.56], [0.56, 0.64], [0.50, 0.66]
    ], 0, F.col('bronzeVerdigris'), 'bronze', { nu: 24, lobes: { n: 6, amp: 0.035 } });
    /* Bilateral taotie + fractured leiwen bronze relief plaques on front and back */
    const brz = F.css(F.col('bronzeDark')), pat = F.css(F.col('bronzePatina')), sp = F.css(F.col('sporeTeal'));
    for (const ry of [0, Math.PI]) {
      const s = ry === 0 ? 1 : -1;
      F.decal(0, 0.72, s * 0.535, 0.62, 0.34, ry, 'liz-ding-taotie', function (g, W, H) {
        g.fillStyle = brz; g.fillRect(0, 0, W, H);
        LIZ_FX.leiwenBand(g, W, 0, H * 0.24, pat, sp);
        LIZ_FX.taotie(g, W / 2, H * 0.62, W * 0.76, H * 0.68, pat, sp);
      }, 'bronze');
    }
    /* Twin upright loop ears on the rim + glowing spore-incense ember bed inside */
    for (const sx of [-0.46, 0.46]) {
      F.tube([[sx, 1.20, -0.10], [sx * 1.04, 1.42, -0.06], [sx * 1.04, 1.42, 0.06], [sx, 1.20, 0.10]], 0.028, F.col('bronzeCast'), 'bronze', { seg: 8 });
    }
    F.cyl(0, 1.18, 0, 0.44, 0.03, 0, F.col('ember'), 'glow');
    F.lamp(0, 1.30, 0, 0.75, 6);
  }
});

FURN({
  key: 'lizardmen_court_bianzhong_stand', name: 'Seven-bell clapperless bronze bianzhong rack', culture: 'lizardmen', tier: 'court', type: 'shrine', setting: 'both',
  rooms: ['hall', 'court', 'shrine', 'antechamber'], anchor: 'floor', clearance: { front: 0.8, back: 0.6 },
  materials: ['bone', 'lacquer', 'bronze', 'stone', 'rope'], w: 2.36, d: 0.72, h: 2.14, variants: 1,
  build: function (F) {
    /* Basalt foot-blocks, inward-leaning hexapod tusk standards, oxblood crossbeam w/ taotie end-caps, and 7 odd-count clapperless bells */
    for (const sx of [-0.98, 0.98]) {
      F.frustum(sx, 0, 0, 0.24, 0.18, 0.18, 0, F.col('stoneBasalt'), 'stone', 6);
      F.tube([[sx, 0.18, 0], [sx * 0.92, 1.12, 0], [sx * 0.82, 1.98, 0]], function (t) { return 0.055 * (1 - 0.35 * t); }, F.col('boneIvory'), 'bone', { seg: 8 });
    }
    F.box(0, 1.88, 0, 2.24, 0.10, 0.12, 0, F.col('lacquerOxblood'), 'lacquer');
    for (const sx of [-1.14, 1.14]) F.box(sx, 1.85, 0, 0.12, 0.18, 0.18, 0, F.col('bronzeVerdigris'), 'bronze');
    /* 7 graduated almond-section Yongzhong bronze bells (open hollow bottom, zero clappers: silence made visible) + wooden striker mallet on lower rest */
    for (let i = 0; i < 7; i++) {
      const x = -0.78 + i * 0.26, sc = 1.0 - i * 0.065, bh = 0.44 * sc, yt = 1.84;
      F.rod(x, yt - 0.12, 0, x, yt + 0.04, 0, 0.010, F.col('reedPale'), 'rope');
      F.lathe(x, yt - 0.12 - bh, 0, [
        [0.125 * sc, 0], [0.115 * sc, bh * 0.45], [0.092 * sc, bh * 0.88], [0.035 * sc, bh]
      ], 0, F.col(i % 2 ? 'bronzeCast' : 'bronzeVerdigris'), 'bronze', { nu: 14, double: true, lobes: { n: 2, amp: 0.22 } });
    }
    F.rod(-0.42, 0.36, 0.14, 0.42, 0.36, 0.14, 0.018, F.col('lacquerBlack'), 'lacquer');
    F.cyl(0.36, 0.32, 0.14, 0.04, 0.09, 0.4, F.col('bronzeCast'), 'bronze');
  }
});

FURN({
  key: 'lizardmen_court_village_model_plinth', name: "Seer's Hall recursive carved stone model of the spiral village", culture: 'lizardmen', tier: 'court', type: 'monument', setting: 'indoor',
  rooms: ['shrine', 'study', 'court', 'hall'], anchor: 'floor', clearance: { front: 0.8, back: 0.8, left: 0.8, right: 0.8 },
  materials: ['stone', 'bronze', 'lacquer'], w: 1.48, d: 1.48, h: 1.24, variants: 1,
  build: function (F) {
    /* Twisted 7-sided basalt pedestal supporting a rhombic table carved with the squared-spiral village — containing the Seer's Hall and a 1/1.25 miniature copy of itself! */
    for (let k = 0; k < 5; k++) {
      const w = 0.92 - k * 0.07;
      F.box(0, k * 0.15, 0, w, 0.155, w, k * 0.09, F.col(k % 2 ? 'basaltLight' : 'stoneBasalt'), 'stone');
    }
    F.box(0, 0.75, 0, 1.40, 0.09, 1.40, 0.12, F.col('stoneBasalt'), 'stone');
    /* Leiwen bronze rim plaque on all 4 faces */
    const bsl = F.css(F.col('stoneBasalt')), pat = F.css(F.col('bronzePatina')), ox = F.css(F.col('lacquerOxblood'));
    F.decal(0, 0.755, 0.705, 1.32, 0.08, 0.12, 'liz-model-rim', function (g, W, H) {
      g.fillStyle = bsl; g.fillRect(0, 0, W, H);
      LIZ_FX.leiwenBand(g, W, H * 0.10, H * 0.80, pat, ox);
    }, 'bronze');
    /* 13 miniature buildings winding along a squared Fermat/leiwen spiral into the central Reliquary & recursive Seer's Hall */
    for (let i = 0; i < 13; i++) {
      const t = i / 12, a = i * 1.18, r = 0.54 * (1 - 0.78 * t), sc = Math.pow(0.8, t * 2);
      const bx = Math.cos(a) * r, bz = Math.sin(a) * r, bh = (0.12 + (i % 3) * 0.05) * sc;
      F.frustum(bx, 0.84, bz, 0.075 * sc, 0.052 * sc, bh, a, F.col(i === 9 ? 'lacquerOxblood' : 'basaltLight'), i === 9 ? 'lacquer' : 'stone', 6);
    }
    /* Central miniature Reliquary & nested 1/1.25 Droste bronze ring-sphere at the heart */
    F.frustum(0, 0.84, 0, 0.13, 0.09, 0.24, 0.26, F.col('bronzeVerdigris'), 'bronze', 7);
    F.ball(0, 1.15, 0, 0.065, F.col('bronzeCast'), 'bronze');
    F.ball(0, 1.15, 0, 0.032, F.col('lacquerOxblood'), 'lacquer');
  }
});

/* training furniture (FK.ROLES.training, 2026-10): a melee and a ranged practice piece in this culture's style sheet, keyed lizardmen_training_<role> */
FK.set({ culture: 'lizardmen', tier: 'common', roles: 'training', prefix: 'lizardmen_training_', S: LIZ_COMMON, names: {
  training_dummy: 'Basalt-and-reed practice post', archery_butt: 'Chitin-and-hide target' } });

/* trades and households (FK.ROLES.trade, the 2026-10-19 trades audit) in this culture's style sheet, keyed lizardmen_trade_<role> */
FK.set({ culture: 'lizardmen', tier: 'common', roles: 'trade', prefix: 'lizardmen_trade_', S: LIZ_COMMON, names: {
  forge: 'Bronze-casting hearth', anvil: 'Bronze stake on a basalt block', trough: 'Baked-brick watering trough', stall: 'Hexapod and lizard pen', hayrack: 'Marsh-reed fodder rack', display: 'Lacquer allotment steps', armour_stand: 'Chitin lamellar on a post', weapon_rack: 'Bronze spear and ge rack', vat: 'Lacquer-and-spore pit-vat', still: 'Spore-broth alembic', bin: 'Baked-brick yam bins', larder: 'Hanging dried-fish larder', bunk: 'Stepped basking bunk', locker: 'Lacquered reed coffer', lathe: 'Bone-carver\'s bow lathe', press: 'Lakecake reed press', kiln: 'Mohenjo-daro brick kiln', grindstone: 'Basalt whetstone', altar: 'Coil basalt altar', barrel: 'Fermenting jar cradle' } });
/* the works (FK.ROLES.works): baking, butchery, healing, scribing, shipwrighting, quarrying, customs and dairy pieces, keyed lizardmen_works_<role> */
FK.set({ culture: 'lizardmen', tier: 'common', roles: 'works', prefix: 'lizardmen_works_', S: LIZ_COMMON, names: {
  bread_oven: 'Baked-brick yam oven', butcher_block: 'Bone-hall cleaving block', meat_rack: 'Curing rack', herb_bench: 'Spore-healer\'s bench', sickbed: 'Heated hospice slab', scribe_desk: 'Oracle-bone carver\'s desk', hull_stocks: 'Eleven-rib reed barge on stocks', quarry_block: 'Polygonal basalt-cutter\'s bench', weigh_scale: 'Allotment bronze balance', tally_board: 'Squared-spiral tally slab', churn: 'Spore-mash churn', cheese_press: 'Lakecake slab press' } });
