/* ======================================================================
   Lizardmen furniture: common and court tiers (kits/lizardmen/DESIGN.md; LORE.md 6.20).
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
    /* the one iron of the culture: Vale plunder kept unused and rusting (the plunder shelf only; DESIGN.md 4) */
    ironRust: 0x6e3a22, ironRustDeep: 0x4a2618, ironGrey: 0x56524c,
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

/* no banners (DESIGN.md 2.2): the banner role is skipped and its key is a wrapped stela below; the pennant cord is a bone tally cord */
FK.set({ culture: 'lizardmen', tier: 'common', S: LIZ_COMMON, skip: ['banner'], names: {
  bed: 'Bundled-reed sleeping frame', bench: 'Lashed cane bench', chair: 'Reed-and-bone seat', stool: 'Hexapod-bone stool', table: 'Lacquered reed table',
  low_table: 'Low allotment tray-table', desk: 'Oracle-bone incising desk', chest: 'Bronze-bound hide coffer', bookcase: 'Tablet and jar rack', wall_shelves: 'Reed basket shelves',
  store: 'Coiled reed baskets', hearth: 'Basalt ember hearth', fire: 'Geothermal fire pit', lamp: 'Bronze tallow lamp on a post', candle: 'Bronze oil cup',
  hanging: 'Suspended bronze oil bowl', rug: 'Plaited marsh-reed mat', screen: 'Split-cane reed screen', counter: 'Allotment tally counter', workbench: 'Maker\'s bone-and-reed bench',
  loom: 'Reed mat-weaving frame', rack: 'Harpoon and spear rack', ladder: 'Lashed cane ladder', board: 'Basalt 5-glyph slab', art: 'Leiwen bronze relief', bowl: 'Baked-clay allotment bowl',
  jug: 'Spouted bronze jue and cups', books: 'Incised plastron tablets' },
  override: {
    pennants: { name: 'Bone tally cord', materials: ['hide', 'bone', 'bronze'], build: function (F, S, o) {
      /* a hide cord along the wall's head on two bronze pegs, an odd count of glyph-cut bone tallies knotted on it: a record kept, not a signal */
      const W = F.span || o.w, D = o.d, H = o.h, zb = -D / 2;
      F.rod(-W / 2 + 0.02, H - 0.03, zb + 0.05, W / 2 - 0.02, H - 0.03, zb + 0.05, 0.007, F.col('hideDark'), 'hide');
      for (const s of [-1, 1]) F.rod(s * (W / 2 - 0.02), H - 0.03, zb, s * (W / 2 - 0.02), H - 0.03, zb + 0.07, 0.012, F.col('bronzeVerdigris'), 'bronze');
      let n = Math.max(3, Math.floor(W / 0.2)); if (n % 2 === 0) n -= 1;
      for (let i = 0; i < n; i++) {
        const x = -W / 2 + W * (i + 0.5) / n, L = 0.06 + (i % 3) * 0.05;
        F.rod(x, H - 0.03, zb + 0.05, x, H - 0.03 - L, zb + 0.05, 0.004, F.col('hideCured'), 'hide');
        F.box(x, H - 0.03 - L - 0.12, zb + 0.05, 0.06, 0.12, 0.02, 0, F.col(i % 2 ? 'boneAged' : 'boneIvory'), 'bone');
      }
    } },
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

FK.set({ culture: 'lizardmen', tier: 'court', S: LIZ_COURT, skip: ['banner'], names: {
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

/* ================================================================ THE RIFT WAR'S PIECES (settlements/marches/RIFT-WAR-PROPS-SCOPE.md 2.4, 2026-12-07)
   The armourer's corner, the plunder store, the bone hall's hide and bone, the medicine hut and the barracks' shields. Bronze,
   bone, reed, carapace (chitin), hide and lacquer only; the one iron in the culture is the plunder shelf's: Vale steel they cannot
   make or mend, kept unused and rusting (DESIGN.md 4, "a warehouse of plunder"). No signal of any kind. */

FURN({
  key: 'lizardmen_common_lamellae_drying_rack', name: "Armourer's lacquered-lamellae drying rack", culture: 'lizardmen', tier: 'common', type: 'rack', role: 'lamellae_rack', job: 'smithing', setting: 'both',
  rooms: ['smithy', 'workshop', 'armoury', 'barracks', 'yard'], anchor: 'floor', clearance: { front: 0.7, back: 0.5 },
  materials: ['lacquer', 'bone', 'bronze', 'hide', 'rope', 'stone', 'terracotta'], w: 1.72, d: 0.84, h: 1.86, variants: 1,
  build: function (F) {
    /* Two splayed A-trestles of oxblood-lacquered hexapod bone on basalt foot-stones, a bone ridge pole and three reed cords
       a face: wet lamellae (chitin, bronze and fresh black lacquer, 1.25x caste-stepped) hang from them in odd rows of 13 */
    for (const sx of [-0.78, 0.78]) {
      for (const sz of [-1, 1]) {
        F.box(sx, 0, sz * 0.33, 0.14, 0.06, 0.12, 0, F.col('stoneBasalt'), 'stone');
        F.rod(sx, 0.06, sz * 0.33, sx, 1.78, 0, 0.026, F.col('lacquerOxblood'), 'lacquer');
      }
      F.rod(sx, 0.62, -0.235, sx, 0.62, 0.235, 0.018, F.col('boneAged'), 'bone');
      F.ell(sx, 1.79, 0, 0.045, 0.05, 0.045, 0, F.col('bronzeVerdigris'), 'bronze');
    }
    F.rod(-0.84, 1.79, 0, 0.84, 1.79, 0, 0.022, F.col('boneIvory'), 'bone');
    const lam = ['chitinPlate', 'bronzeVerdigris', 'lacquerBlack', 'chitinDark', 'bronzeCast'];
    const lamFam = { chitinPlate: 'hide', chitinDark: 'hide', bronzeVerdigris: 'bronze', bronzeCast: 'bronze', lacquerBlack: 'lacquer' };
    for (const sz of [-1, 1]) {
      for (let r = 0; r < 3; r++) {
        const yc = 1.58 - r * 0.38, zc = sz * (0.33 * (1 - (yc - 0.06) / 1.72) + 0.03);
        F.rod(-0.78, yc, zc, 0.78, yc, zc, 0.005, F.col('reedPale'), 'rope');
        const sc = Math.pow(1.25, r + (sz > 0 ? 0 : 1)), lw = 0.040 * sc, lh = 0.075 * sc;
        const n = 13, step = 1.40 / n;
        for (let i = 0; i < n; i++) {
          const x = -0.70 + (i + 0.5) * step, k = lam[(i + r * 2 + (sz > 0 ? 0 : 3)) % lam.length];
          F.rod(x, yc - 0.004, zc, x, yc - 0.03, zc, 0.004, F.col('hideDark'), 'hide');
          F.box(x, yc - 0.03 - lh, zc, Math.min(lw, step * 0.82), lh, 0.02, 0, F.col(k), lamFam[k]);
          F.ball(x, yc - 0.03 - lh * 0.35, zc + sz * 0.012, 0.006, F.col('bronzeCast'), 'bronze');
        }
      }
    }
    /* The lacquer pot and its bone-handled brush, and a laced bundle of finished lamellae on the stretcher */
    F.lathe(0.40, 0, 0.02, [[0.10, 0], [0.13, 0.06], [0.12, 0.17], [0.09, 0.20], [0.10, 0.22]], 0, F.col('brickBaked'), 'terracotta', { nu: 14 });
    F.cyl(0.40, 0.19, 0.02, 0.088, 0.015, 0, F.col('lacquerOxblood'), 'lacquer');
    F.rod(0.40, 0.17, 0.02, 0.52, 0.42, -0.06, 0.008, F.col('boneIvory'), 'bone');
    F.box(-0.36, 0, 0.02, 0.38, 0.11, 0.16, 0.2, F.col('chitinPlate'), 'hide');
    for (const dx of [-0.10, 0.10]) F.box(-0.36 + dx * Math.cos(0.2), 0, 0.02 - dx * Math.sin(0.2), 0.03, 0.12, 0.17, 0.2, F.col('hideDark'), 'hide');
  }
});

FURN({
  key: 'lizardmen_common_plunder_shelf', name: 'Plunder shelf of unmended Vale steel, rusting in an order of their own', culture: 'lizardmen', tier: 'common', type: 'shelf', role: 'plunder_shelf', job: 'warehousing', setting: 'indoor',
  rooms: ['store', 'warehouse', 'armoury'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['terracotta', 'stone', 'lacquer', 'reed', 'bone', 'rope', 'rustSteel', 'hide'], w: 2.32, d: 0.62, h: 2.08, variants: 1,
  build: function (F) {
    const zb = -0.31;
    /* Baked-brick plinth, five bone uprights (odd) and four black-lacquer boards stepping back as they rise, a split-cane back */
    F.box(0, 0, zb + 0.29, 2.30, 0.12, 0.58, 0, F.col('brickBaked'), 'terracotta');
    F.box(0, 0.12, zb + 0.01, 2.26, 1.84, 0.02, 0, F.col('reedDark'), 'reed');
    for (let i = 0; i < 5; i++) F.rod(-1.10 + i * 0.55, 0.12, zb + 0.05, -1.10 + i * 0.55, 1.98, zb + 0.05, 0.022, F.col('boneAged'), 'bone');
    const boards = [[0.56, 0.56], [1.02, 0.46], [1.46, 0.38], [1.92, 0.30]];
    for (const b of boards) F.box(0, b[0], zb + 0.02 + b[1] / 2, 2.24, 0.04, b[1], 0, F.col('lacquerBlack'), 'lacquer');
    const rust = ['ironRust', 'ironRustDeep', 'ironGrey'];
    /* Bottom: seven long blades laid flat, longest to shortest along the board, the sixth out of its place (the Lie) */
    const lens = [1.00, 0.92, 0.84, 0.76, 0.68, 0.52, 0.60];
    for (let i = 0; i < 7; i++) {
      const z = zb + 0.10 + i * 0.065, L = lens[i], x0 = -0.94 + (i % 2) * 0.05, c = F.col(rust[i % 3]);
      const curve = i % 3 === 0 ? 0.05 : 0;
      F.beam(x0, 0.131, z, x0 + L * 0.5, 0.131, z + curve * 0.4, 0.02, 0.04, c, 'rust');
      F.beam(x0 + L * 0.5, 0.131, z + curve * 0.4, x0 + L, 0.131, z + curve, 0.02, 0.032, c, 'rust');
      F.box(x0 - 0.015, 0.12, z, 0.02, 0.03, 0.11, 0, F.col('ironRustDeep'), 'rust');
      F.rod(x0 - 0.025, 0.134, z, x0 - 0.14, 0.134, z, 0.013, F.col('hideDark'), 'hide');
    }
    /* Pairs of blades on the second board too: spearheads, axe heads, a sickle and a nest of wedge-heads */
    for (let i = 0; i < 5; i++) {
      const x = 0.12 + i * 0.19, z = zb + 0.16 + (i % 2) * 0.12;
      F.beam(x, 0.611, z, x + 0.17, 0.611, z, 0.02, 0.05, F.col(rust[(i + 1) % 3]), 'rust');
      F.beam(x + 0.17, 0.611, z, x + 0.24, 0.611, z, 0.02, 0.022, F.col('ironRustDeep'), 'rust');
    }
    for (let i = 0; i < 3; i++) {
      const x = -0.92 + i * 0.30;
      F.box(x, 0.60, zb + 0.24, 0.16, 0.09, 0.03, 0.3 * (i - 1), F.col(rust[i % 3]), 'rust');
      F.rod(x, 0.69, zb + 0.24, x, 0.77, zb + 0.24, 0.016, F.col('ironRustDeep'), 'rust');
    }
    F.tube([[0.80, 0.612, zb + 0.10], [0.90, 0.64, zb + 0.16], [0.94, 0.612, zb + 0.26], [0.88, 0.612, zb + 0.34]], 0.012, F.col('ironRust'), 'rust', { seg: 6 });
    /* Sabres and straight swords leaned against the cane back above the first board, hilts down, an odd count */
    for (let i = 0; i < 7; i++) {
      const x = -1.02 + i * 0.075, c = F.col(rust[i % 3]);
      F.rod(x, 0.61, zb + 0.20, x, 0.70, zb + 0.18, 0.012, F.col('hideDark'), 'hide');
      F.beam(x, 0.70, zb + 0.18, x + 0.01, 0.98, zb + 0.06, 0.02, 0.034, c, 'rust');
      F.box(x, 0.69, zb + 0.18, 0.06, 0.02, 0.02, 0, F.col('ironRustDeep'), 'rust');
    }
    /* Board three: spearheads in a fan, an odd count, and an iron cauldron they have no use for */
    for (let i = 0; i < 9; i++) {
      const a = -0.5 + i * 0.125, x = 0.52 + Math.sin(a) * 0.08;
      F.beam(x, 1.511, zb + 0.06, x + Math.sin(a) * 0.30, 1.511, zb + 0.06 + Math.cos(a) * 0.26, 0.02, 0.035, F.col(rust[i % 3]), 'rust');
    }
    F.lathe(-0.70, 1.50, zb + 0.18, [[0.08, 0], [0.13, 0.05], [0.14, 0.13], [0.12, 0.18], [0.13, 0.19]], 0, F.col('ironRustDeep'), 'rust', { nu: 14 });
    /* Third board: hammer and adze heads and spikes in odd heaps; top: a dented round helmet and an iron shield boss */
    for (let i = 0; i < 9; i++) {
      const x = -1.00 + (i % 3) * 0.10 + Math.floor(i / 3) * 0.72, z = zb + 0.10 + Math.floor(i / 3) * 0.08;
      F.box(x, 1.06, z, 0.08, 0.04, 0.05, 0.4 * i, F.col(rust[i % 3]), 'rust');
    }
    for (let i = 0; i < 11; i++) F.rod(0.30 + i * 0.05, 1.066, zb + 0.22, 0.30 + i * 0.05 + 0.02, 1.07, zb + 0.08, 0.006, F.col('ironRustDeep'), 'rust');
    F.dome(-0.60, 1.96, zb + 0.16, 0.12, 0.10, 0, F.col('ironRust'), 'rust');
    F.dome(0.50, 1.96, zb + 0.16, 0.09, 0.05, 0, F.col('ironGrey'), 'rust');
    F.dome(0.10, 1.50, zb + 0.20, 0.11, 0.08, 0, F.col('ironRustDeep'), 'rust');
    /* The order only they understand: a bone tally tag on a reed cord before each board's bay, glyph-cut */
    for (let b = 0; b < 3; b++) {
      const by = boards[b][0], fz = zb + 0.02 + boards[b][1];
      for (let i = 0; i < 4; i++) {
        const x = -0.825 + i * 0.55;
        F.rod(x, by - 0.005, fz + 0.012, x, by - 0.06, fz + 0.012, 0.004, F.col('reedPale'), 'rope');
        F.box(x, by - 0.14, fz + 0.012, 0.05, 0.08, 0.02, 0, F.col(i % 2 ? 'boneAged' : 'boneIvory'), 'bone');
      }
    }
  }
});

FURN({
  key: 'lizardmen_common_hide_stretching_frame', name: 'Bone hide-stretching frame with a laced hexapod hide', culture: 'lizardmen', tier: 'common', type: 'workstation', role: 'hide_frame', job: 'tanning', setting: 'both',
  rooms: ['workshop', 'yard', 'store'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['bone', 'lacquer', 'hide', 'rope', 'bronze', 'stone'], w: 1.62, d: 0.92, h: 2.12, variants: 2,
  variantNames: ['hexapod hide', 'saurian hide, scaled'],
  build: function (F) {
    const v = F.variant | 0;
    /* A rectangle of black-lacquered bone set in basalt sockets, braced back by two struts, the hide laced to it by reed cords */
    for (const sx of [-0.72, 0.72]) {
      F.cyl(sx, 0, 0, 0.07, 0.10, 0, F.col('stoneBasalt'), 'stone');
      F.rod(sx, 0.10, 0, sx, 2.06, 0, 0.032, F.col('lacquerBlack'), 'lacquer');
      F.cone(sx, 2.06, 0, 0.034, 0.06, 0, F.col('boneIvory'), 'bone');
      F.rod(sx, 1.50, -0.01, sx, 0.02, -0.44, 0.022, F.col('boneAged'), 'bone');
      F.box(sx, 0, -0.42, 0.10, 0.05, 0.08, 0, F.col('stoneBasalt'), 'stone');
    }
    for (const y of [0.34, 1.96]) F.rod(-0.74, y, 0, 0.74, y, 0, 0.026, F.col('lacquerOxblood'), 'lacquer');
    const hc = F.col(v ? 'hideDark' : 'hideCured');
    F.box(0, 0.56, 0, 1.06, 1.20, 0.02, 0, hc, 'hide');
    /* the six legs of the hide (a hexapod's) splay to the corners and the mid-sides; the neck runs up to the top bar */
    for (const p of [[-0.56, 0.62], [0.56, 0.62], [-0.58, 1.18], [0.58, 1.18], [-0.54, 1.72], [0.54, 1.72]]) F.ell(p[0], p[1], 0, 0.11, 0.07, 0.01, 0, F.shade(hc, -0.05), 'hide');
    F.ell(0, 1.80, 0, 0.16, 0.10, 0.01, 0, F.shade(hc, 0.04), 'hide');
    if (v === 1) for (let i = 0; i < 13; i++) F.box(-0.36 + (i % 5) * 0.18, 0.74 + Math.floor(i / 5) * 0.34, 0.014, 0.12, 0.10, 0.02, 0, F.col(i % 2 ? 'chitinPlate' : 'chitinDark'), 'hide');
    for (let i = 0; i < 7; i++) {
      const y = 0.64 + i * 0.18;
      for (const s of [-1, 1]) F.rod(s * 0.52, y, 0, s * 0.70, y + 0.03, 0, 0.005, F.col('reedPale'), 'rope');
    }
    for (let i = 0; i < 5; i++) {
      const x = -0.44 + i * 0.22;
      F.rod(x, 0.57, 0, x, 0.36, 0, 0.005, F.col('reedPale'), 'rope');
      if (i !== 2) F.rod(x, 1.75, 0, x, 1.94, 0, 0.005, F.col('reedPale'), 'rope');
    }
    /* The bronze half-moon fleshing knife on a bone peg, and the hide-lined bucket of brain-tan at the foot */
    F.rod(0.72, 1.22, 0.03, 0.72, 1.22, 0.12, 0.010, F.col('boneIvory'), 'bone');
    F.ell(0.72, 1.12, 0.12, 0.09, 0.05, 0.01, 0, F.col('bronzeVerdigris'), 'bronze');
    F.rod(0.72, 1.16, 0.12, 0.72, 1.22, 0.12, 0.012, F.col('boneAged'), 'bone');
    F.lathe(-0.32, 0, 0.28, [[0.13, 0], [0.15, 0.10], [0.15, 0.24], [0.16, 0.26]], 0, F.col('hideDark'), 'hide', { nu: 12 });
    F.cyl(-0.32, 0.22, 0.28, 0.135, 0.015, 0, F.col('clayOlive'), 'hide');
    F.box(0.30, 0, 0.30, 0.42, 0.18, 0.22, 0.15, F.col('stoneBasalt'), 'stone');
  }
});

FURN({
  key: 'lizardmen_common_bone_sorting_bin', name: 'Squared-spiral bone sorting bin with a bronze caste gauge', culture: 'lizardmen', tier: 'common', type: 'storage', role: 'bone_bin', job: 'butchery', setting: 'both',
  rooms: ['workshop', 'store', 'yard'], anchor: 'floor', clearance: { front: 0.8, left: 0.4, right: 0.4 }, surface: false,
  materials: ['stone', 'terracotta', 'bone', 'bronze'], w: 1.52, d: 1.52, h: 0.62, variants: 1,
  build: function (F) {
    /* A baked-brick tub on a basalt course, cut inside by a squared spiral (the leiwen in plan): the long bones lie in the
       outer arm, ribs in the second, vertebrae in the third, crania at the eye; dried and brown, sorted, never red */
    F.box(0, 0, 0, 1.52, 0.08, 1.52, 0, F.col('stoneBasalt'), 'stone');
    const T = 0.08, Hw = 0.38, y0 = 0.08;
    F.box(0, y0, -0.70, 1.48, Hw, T, 0, F.col('brickBaked'), 'terracotta');
    F.box(0, y0, 0.70, 1.48, Hw, T, 0, F.col('brickBaked'), 'terracotta');
    for (const sx of [-0.70, 0.70]) F.box(sx, y0, 0, T, Hw, 1.32, 0, F.col('brickBaked'), 'terracotta');
    F.box(0, y0, 0, 1.32, 0.03, 1.32, 0, F.col('brickDark'), 'terracotta');
    const t = 0.05, hp = 0.30, bc = F.col('brickDark');
    F.box(-0.18, y0, -0.33, 1.02, hp, t, 0, bc, 'terracotta');
    F.box(0.33, y0, 0, t, hp, 0.61, 0, bc, 'terracotta');
    F.box(0.0, y0, 0.33, 0.61, hp, t, 0, bc, 'terracotta');
    F.box(-0.33, y0, 0.165, t, hp, 0.28, 0, bc, 'terracotta');
    F.box(-0.165, y0, 0.0, 0.28, hp, t, 0, bc, 'terracotta');
    /* outer arm (back and left): long bones laid lengthwise, longest at the back */
    for (let i = 0; i < 7; i++) {
      const z = -0.58 + (i % 3) * 0.07, x0 = -0.60 + (i % 2) * 0.05;
      F.rod(x0, 0.14 + Math.floor(i / 3) * 0.042, z, x0 + 0.95 - i * 0.04, 0.14 + Math.floor(i / 3) * 0.042, z, 0.022, F.col(i % 2 ? 'boneAged' : 'boneIvory'), 'bone');
    }
    for (let i = 0; i < 9; i++) F.rod(-0.62 + (i % 3) * 0.07, 0.14 + Math.floor(i / 3) * 0.04, -0.24, -0.62 + (i % 3) * 0.07, 0.14 + Math.floor(i / 3) * 0.04, 0.56 - (i % 2) * 0.08, 0.020, F.col(i % 2 ? 'boneIvory' : 'boneAged'), 'bone');
    /* second arm (right and front): curved ribs nested in a row */
    for (let i = 0; i < 7; i++) {
      const z = -0.22 + i * 0.07;
      F.tube([[0.42, 0.13, z], [0.52, 0.40, z + 0.02], [0.63, 0.16, z + 0.03]], 0.014, F.col(i % 2 ? 'boneIvory' : 'boneAged'), 'bone', { seg: 6 });
    }
    /* third arm: vertebrae heaped in odd count */
    for (let i = 0; i < 15; i++) F.ell(-0.24 + (i % 5) * 0.12, 0.15 + Math.floor(i / 5) * 0.055, 0.48 + (i % 2) * 0.04, 0.045, 0.03, 0.04, 0.5 * i, F.col(i % 3 ? 'boneAged' : 'boneIvory'), 'bone');
    /* the eye: three crania */
    for (let i = 0; i < 3; i++) F.ell(0.06 + (i % 2) * 0.12, 0.19 + (i === 2 ? 0.11 : 0), 0.12 + (i % 2) * 0.06, 0.075, 0.065, 0.09, 0.6 * i, F.col('boneIvory'), 'bone');
    /* the bronze caste gauge across the rim: six notches, each 1.25x the last */
    F.box(0, y0 + Hw, 0.70, 1.30, 0.02, 0.05, 0, F.col('bronzeCast'), 'bronze');
    let g = 0.16;
    for (let c = 0; c < 6; c++) { F.box(-0.62 + g, y0 + Hw + 0.02, 0.70, 0.015, 0.03 + c * 0.01, 0.052, 0, F.col('bronzeVerdigris'), 'bronze'); g *= 1.25; }
  }
});

FURN({
  key: 'lizardmen_common_medicine_hut_slab', name: 'Medicine hut basking slab for the wounded, with a lacquer shelf', culture: 'lizardmen', tier: 'common', type: 'bed', role: 'medicine_slab', job: 'healing', setting: 'indoor',
  rooms: ['clinic', 'hospice'], anchor: 'wall', clearance: { front: 0.7, left: 0.4 },
  materials: ['stone', 'hide', 'lacquer', 'bone', 'bronze', 'reed', 'rope', 'emissive'], w: 2.24, d: 1.32, h: 1.92, variants: 1,
  build: function (F) {
    const zb = -0.66;
    /* the lacquer shelf on the wall: two bone uprights, three black-lacquer boards */
    for (const sx of [-1.04, 1.04]) F.rod(sx, 0, zb + 0.06, sx, 1.90, zb + 0.06, 0.026, F.col('boneAged'), 'bone');
    for (const y of [1.08, 1.42, 1.76]) F.box(0, y, zb + 0.15, 2.16, 0.035, 0.26, 0, F.col('lacquerBlack'), 'lacquer');
    F.box(0, 1.04, zb + 0.01, 2.16, 0.84, 0.02, 0, F.col('reedDark'), 'reed');
    /* the heated basalt slab: a battered course and a dressed top, ember vents in its face, a hide pad and a basalt head-block */
    F.box(0, 0, 0.18, 1.96, 0.30, 0.92, 0, F.col('stoneBasalt'), 'stone');
    F.box(0, 0.30, 0.18, 1.88, 0.10, 0.86, 0, F.col('basaltLight'), 'stone');
    for (let i = 0; i < 5; i++) F.box(-0.72 + i * 0.36, 0.08, 0.645, 0.18, 0.08, 0.02, 0, F.col('ember'), 'glow');
    F.pillow(0.10, 0.44, 0.18, 1.46, 0.07, 0.70, 0, F.col('hideCured'), 'hide', { round: 3, puff: 0.4 });
    F.box(-0.80, 0.40, 0.18, 0.22, 0.10, 0.40, 0, F.col('basaltLight'), 'stone');
    F.lamp(0, 0.20, 0.66, 0.35, 3);
    /* on the shelves: spore-broth jars in lacquer, a bronze cup, rolled hide dressings, bone splints in a reed tie, bronze lancets */
    for (let i = 0; i < 5; i++) {
      const x = -0.90 + i * 0.22, sh = i % 2 ? 'lacquerOxblood' : 'lacquerBlack';
      F.lathe(x, 1.115, zb + 0.15, [[0.04, 0], [0.065, 0.06], [0.055, 0.14], [0.03, 0.17], [0.035, 0.19]], 0, F.col(sh), 'lacquer', { nu: 12 });
    }
    F.lathe(0.40, 1.115, zb + 0.15, [[0.03, 0], [0.07, 0.05], [0.08, 0.09]], 0, F.col('bronzeVerdigris'), 'bronze', { nu: 12 });
    for (let i = 0; i < 3; i++) F.bolster(0.70 + i * 0.12, 1.50, zb + 0.15, 0.20, 0.04, Math.PI / 2, F.col(i % 2 ? 'hideAmber' : 'hideCured'), 'hide');
    for (let i = 0; i < 7; i++) F.rod(-0.86 + i * 0.03, 1.47, zb + 0.10, -0.86 + i * 0.03, 1.47, zb + 0.24, 0.008, F.col('boneIvory'), 'bone');
    F.rod(-0.86, 1.47, zb + 0.17, -0.68, 1.47, zb + 0.17, 0.012, F.col('reedPale'), 'rope');
    for (let i = 0; i < 3; i++) F.beam(-0.20 + i * 0.05, 1.47, zb + 0.10, -0.20 + i * 0.05, 1.47, zb + 0.22, 0.02, 0.02, F.col('bronzeCast'), 'bronze');
    for (let i = 0; i < 3; i++) F.ell(-0.40 + i * 0.40, 1.86, zb + 0.15, 0.07, 0.06, 0.07, 0, F.col('sporeTeal'), 'glow');
  }
});

FURN({
  key: 'lizardmen_common_caste_shield_wall', name: 'Caste shield wall: six lacquer shields, each 1.25x the last', culture: 'lizardmen', tier: 'common', type: 'weapon', role: 'shield_wall', setting: 'both',
  rooms: ['barracks', 'armoury', 'guard', 'hall'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['stone', 'lacquer', 'bone', 'bronze', 'hide'], w: 2.92, d: 0.42, h: 2.32, variants: 1,
  build: function (F) {
    const zb = -0.21;
    /* a basalt sill, two bone posts with bone spikes, two black-lacquer rails against the wall */
    F.box(0, 0, zb + 0.18, 2.88, 0.10, 0.36, 0, F.col('stoneBasalt'), 'stone');
    for (const sx of [-1.40, 1.40]) {
      F.rod(sx, 0.10, zb + 0.04, sx, 2.12, zb + 0.04, 0.03, F.col('boneAged'), 'bone');
      F.cone(sx, 2.12, zb + 0.04, 0.032, 0.18, 0, F.col('boneIvory'), 'bone');
    }
    for (const y of [0.90, 1.62]) F.box(0, y, zb + 0.025, 2.84, 0.06, 0.04, 0, F.col('lacquerBlack'), 'lacquer');
    /* six round shields in a 1.25x caste sequence: the three great ones on the sill, the three small over them */
    const D0 = 0.36, rows = [[3, 4, 5], [0, 1, 2]], zc = zb + 0.11;
    for (let r = 0; r < 2; r++) {
      const cs = rows[r], ds = cs.map(c => D0 * Math.pow(1.25, c)), tot = ds.reduce((a, b) => a + b, 0) + 0.06 * (cs.length - 1);
      let x = -tot / 2;
      for (let k = 0; k < cs.length; k++) {
        const c = cs[k], R = ds[k] / 2, cx = x + R, cy = r === 0 ? 0.12 + R : 1.30 + R;
        x += ds[k] + 0.06;
        const py = r === 0 ? 0.93 : 1.65;
        F.rod(cx, py, zb + 0.045, cx, py, zc - 0.03, 0.012, F.col('bronzeCast'), 'bronze');
        F.ell(cx, cy, zc, R * 0.97, R * 0.97, 0.03 + c * 0.004, 0, F.col('lacquerBlack'), 'lacquer');
        const ring = [];
        for (let i = 0; i <= 24; i++) { const a = i / 24 * F.TAU; ring.push([cx + Math.cos(a) * R * 0.96, cy + Math.sin(a) * R * 0.96, zc]); }
        F.tube(ring, 0.014 + c * 0.003, F.col('bronzeCast'), 'bronze', { seg: 6 });
        if (c >= 4) {
          const ring2 = [];
          for (let i = 0; i <= 24; i++) { const a = i / 24 * F.TAU; ring2.push([cx + Math.cos(a) * R * 0.62, cy + Math.sin(a) * R * 0.62, zc + 0.022]); }
          F.tube(ring2, 0.016, F.col('chitinPlate'), 'hide', { seg: 6 });
        }
        F.ell(cx, cy, zc + 0.03 + c * 0.003, R * 0.22, R * 0.22, 0.035, 0, F.col('bronzeVerdigris'), 'bronze');
        /* the spiral eye on the boss; the fifth caste's turns the other way (the Lie) */
        const sp = [], chir = c === 4 ? -1 : 1, er = R * 0.17, ez = zc + 0.03 + c * 0.003 + 0.036;
        for (let i = 0; i <= 18; i++) { const tt = i / 18, a = chir * tt * Math.PI * 3.5, rr = er * (1 - 0.8 * tt); sp.push([cx + Math.cos(a) * rr, cy + Math.sin(a) * rr, ez]); }
        F.tube(sp, 0.004 + c * 0.001, F.col('bronzeCast'), 'bronze', { seg: 5 });
      }
    }
  }
});

/* The two banner keys (FK's banner role) broke DESIGN.md 2.2's "no banners": since 2026-12-07 they are stelae under the same
   keys, so a room that placed them still does. Wrapped and turned stelae are texts whose meaning "changed retroactively",
   which the high castes refuse to read (DESIGN.md 2.4). They stand; nothing hangs. */
FURN({
  key: 'lizardmen_common_banner', name: 'Wrapped stela', culture: 'lizardmen', tier: 'common', type: 'monument', setting: 'indoor',
  rooms: ['hall', 'tavern', 'shrine', 'antechamber', 'barracks', 'market'], anchor: 'wall', clearance: {},
  materials: ['stone', 'reed', 'hide', 'rope'], w: 0.72, d: 0.48, h: 2.02, variants: 2,
  variantNames: ['wrapped in reed matting', 'wrapped in hide'],
  build: function (F) {
    const v = F.variant | 0;
    F.box(0, 0, 0, 0.70, 0.12, 0.48, 0, F.col('stoneBasalt'), 'stone');
    F.frustum(0, 0.12, 0, 0.22, 0.19, 1.70, Math.PI / 8, F.col('basaltLight'), 'stone', 8);
    F.cone(0, 1.82, 0, 0.19, 0.18, Math.PI / 8, F.col('basaltLight'), 'stone');
    /* the wrap: plaited marsh-reed matting or a sewn hide, from the foot nearly to the crown, bound by cords at odd intervals */
    const wc = F.col(v ? 'hideCured' : 'reedBundle'), wf = v ? 'hide' : 'reed';
    F.frustum(0, 0.20, 0, 0.235, 0.205, 1.40, 0, wc, wf, 12);
    for (let i = 0; i < 5; i++) {
      const y = 0.30 + i * 0.30, rr = 0.235 - (y - 0.20) / 1.40 * 0.030 + 0.010;
      F.lathe(0, y, 0, [[rr, 0], [rr, 0.03]], 0, F.col(v ? 'reedPale' : 'hideDark'), v ? 'rope' : 'hide', { nu: 12 });
    }
  }
});

FURN({
  key: 'lizardmen_court_banner', name: 'Turned stela, its face to the wall', culture: 'lizardmen', tier: 'court', type: 'monument', setting: 'indoor',
  rooms: ['hall', 'court', 'shrine', 'antechamber', 'library'], anchor: 'wall', clearance: {},
  materials: ['stone', 'bronze', 'reed', 'rope'], w: 0.84, d: 0.46, h: 2.42, variants: 2,
  variantNames: ['turned to the wall', 'turned, a reed mat over its crown'],
  build: function (F) {
    const v = F.variant | 0, zb = -0.23;
    /* a dressed basalt plinth, the stela on it turned so its glyph spiral faces the wall */
    F.box(0, 0, 0, 0.80, 0.16, 0.46, 0, F.col('stoneBasalt'), 'stone');
    F.box(0, 0.16, zb + 0.16, 0.60, 2.06, 0.22, 0, F.col('basaltLight'), 'stone');
    F.box(0, 2.22, zb + 0.16, 0.52, 0.14, 0.18, 0, F.col('basaltLight'), 'stone');
    const bk = F.css(F.col('basaltLight')), ink = F.css(F.col('stoneBasalt'));
    F.decal(0, 0.40, zb + 0.045, 0.50, 1.60, Math.PI, 'liz-turned-stela', function (g, W, H) {
      g.fillStyle = bk; g.fillRect(0, 0, W, H);
      for (let i = 0; i < 11; i++) LIZ_FX.glyph(g, W * (0.30 + 0.40 * (i % 2)), H * (0.08 + i * 0.08), W * 0.26, i * 3 + 1, ink);
    }, 'stone');
    /* the blank back it shows the room, crossed by one bronze leiwen collar */
    const pat = F.css(F.col('bronzePatina')), ox = F.css(F.col('lacquerOxblood'));
    F.box(0, 1.52, zb + 0.16, 0.62, 0.10, 0.24, 0, F.col('bronzeVerdigris'), 'bronze');
    F.decal(0, 1.53, zb + 0.282, 0.58, 0.08, 0, 'liz-turned-collar', function (g, W, H) {
      g.fillStyle = pat; g.fillRect(0, 0, W, H);
      LIZ_FX.leiwenBand(g, W, H * 0.1, H * 0.8, ox, pat);
    }, 'bronze');
    if (v === 1) {
      F.box(0, 1.86, zb + 0.16, 0.66, 0.52, 0.26, 0, F.col('reedBundle'), 'reed');
      F.box(0, 2.10, zb + 0.16, 0.68, 0.03, 0.27, 0, F.col('reedPale'), 'rope');
    }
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

/* ======================================================================
   Lizardmen Native Bath Suite (Wave C: zero iron/steel, zero woven cloth,
   zero Aztec jade; Mohenjo-daro brick, polygonal basalt, Shang bronze & lacquer)
   ====================================================================== */
FURN({
  key: 'lizardmen_bath_basalt_trough', name: 'Polygonal basalt thermal soaking trough with bronze taotie spout',
  culture: 'lizardmen', tier: 'court', type: 'vessel', role: 'bathtub', setting: 'indoor',
  rooms: ['bath'], anchor: 'floor', clearance: { front: 0.8, left: 0.4, right: 0.4 },
  materials: ['stone', 'terracotta', 'bronze', 'lacquer', 'hide'], w: 1.88, d: 0.98, h: 0.84, variants: 2,
  build: function (F) {
    const bs = F.col('stoneBasalt'), bl = F.col('basaltLight'), bk = F.col('brickBaked'), br = F.col('bronzePatina'), ox = F.col('lacquerOxblood');
    F.box(0, 0, 0, 1.88, 0.10, 0.98, 0, bk, 'stone');
    F.box(0, 0.10, 0, 1.76, 0.08, 0.88, 0, bs, 'stone');
    for (const sx of [-0.78, 0.78]) F.box(sx, 0.18, 0, 0.18, 0.46, 0.86, 0, bs, 'stone');
    for (const sz of [-0.36, 0.36]) F.box(0, 0.18, sz, 1.40, 0.46, 0.14, 0, bs, 'stone');
    for (const sx of [-0.79, 0.79]) F.box(sx, 0.64, 0, 0.20, 0.05, 0.90, 0, bl, 'stone');
    for (const sz of [-0.37, 0.37]) F.box(0, 0.64, sz, 1.40, 0.05, 0.16, 0, bl, 'stone');
    /* Seven cast-bronze leiwen studs along front face (odd count 7) */
    for (let k = 0; k < 7; k++) F.box(-0.54 + k * 0.18, 0.44, 0.44, 0.04, 0.04, 0.02, 0, br, 'bronze');
    F.box(0, 0.69, -0.37, 0.22, 0.12, 0.14, 0, br, 'bronze');
    F.tube([[0, 0.74, -0.30], [0, 0.76, -0.20], [0, 0.68, -0.14]], 0.026, F.col('bronzeCast'), 'bronze', { seg: 8 });
    F.box(0.78, 0.69, 0.14, 0.20, 0.03, 0.34, 0, F.col(F.variant ? 'hideCured' : 'lacquerOxblood'), F.variant ? 'hide' : 'lacquer');
  }
});
FURN({
  key: 'lizardmen_bath_brick_privy', name: 'Mohenjo-daro baked-brick water-sluice privy with oxblood lacquer seat',
  culture: 'lizardmen', tier: 'common', type: 'vessel', role: 'toilet', setting: 'indoor',
  rooms: ['bath'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['terracotta', 'stone', 'lacquer', 'bronze'], w: 0.70, d: 0.66, h: 0.98, variants: 1,
  build: function (F) {
    const bk = F.col('brickBaked'), bs = F.col('stoneBasalt'), ox = F.col('lacquerOxblood'), br = F.col('bronzePatina');
    F.box(0, 0, -0.29, 0.68, 0.96, 0.08, 0, bk, 'stone');
    F.box(0, 0, 0.02, 0.64, 0.40, 0.54, 0, bk, 'stone');
    F.box(0, 0.40, 0.02, 0.68, 0.05, 0.58, 0, bs, 'stone');
    F.lathe(0, 0.45, 0.04, [[0, 0], [0.18, 0], [0.19, 0.03], [0.13, 0.03], [0.12, 0.008], [0, 0.008]], 0, ox, 'lacquer', { nu: 14 });
    F.tube([[0, 0.78, -0.24], [0, 0.74, -0.14], [0, 0.54, -0.12]], 0.022, br, 'bronze', { seg: 8 });
  }
});
FURN({
  key: 'lizardmen_bath_bronze_basin', name: 'Cast-bronze leiwen tripod washbasin on basalt splash slab',
  culture: 'lizardmen', tier: 'court', type: 'vessel', role: 'washbasin', setting: 'indoor',
  rooms: ['bath', 'bedroom'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['stone', 'bronze', 'lacquer', 'bone'], w: 0.78, d: 0.58, h: 1.36, variants: 2,
  build: function (F) {
    const bs = F.col('stoneBasalt'), br = F.col('bronzeCast'), vp = F.col('bronzeVerdigris'), ox = F.col('lacquerOxblood');
    F.box(0, 0, -0.25, 0.74, 1.32, 0.08, 0, bs, 'stone');
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3 + 0.52, cx = Math.cos(a) * 0.20, cz = 0.04 + Math.sin(a) * 0.18;
      F.rod(cx, 0, cz, cx * 0.75, 0.74, 0.04 + Math.sin(a) * 0.13, 0.026, br, 'bronze');
    }
    F.lathe(0, 0.72, 0.04, [[0, 0], [0.13, 0], [0.23, 0.08], [0.25, 0.15], [0.22, 0.15], [0.19, 0.08], [0.10, 0.02], [0, 0.02]], 0, F.variant ? vp : br, 'bronze', { nu: 18 });
    F.box(0, 1.04, -0.205, 0.34, 0.24, 0.02, 0, ox, 'lacquer');
  }
});
FURN({
  key: 'lizardmen_bath_basking_slab', name: 'Dressed basalt bath basking bench with cured-hide roll',
  culture: 'lizardmen', tier: 'common', type: 'bench', setting: 'indoor',
  rooms: ['bath', 'antechamber'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['stone', 'terracotta', 'hide'], w: 1.44, d: 0.48, h: 0.48, variants: 1,
  build: function (F) {
    const bs = F.col('stoneBasalt'), bk = F.col('brickBaked'), hd = F.col('hideCured');
    for (const sx of [-0.54, 0.54]) F.box(sx, 0, 0, 0.20, 0.38, 0.42, 0, bk, 'stone');
    F.box(0, 0.38, 0, 1.44, 0.07, 0.48, 0, bs, 'stone');
    F.bolster(0.46, 0.48, 0, 0.34, 0.045, Math.PI * 0.5, hd, 'hide');
  }
});
