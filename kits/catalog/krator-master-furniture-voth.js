/* ======================================================================
   Voth Masterwork Furniture: common, court, palace/canton & Shim dye tiers
   (harvested Voth street and tavern pieces stay in krator-master-furniture.js).
   Influences: Morrowind Dunmer (Hlaalu / Velothi / Indoril), Aztec, Ottoman.
   Materials: dark walnut, ash-glazed stone, slate glass, brass, wrought iron,
   crimson porphyry, volcanic basalt, black lacquer, obsidian, gilt bronze,
   emerald-green hammam tile, pale ash-marble, sedge reed, plum & Blitrit silk.
   HARD CULTURAL LAWS:
     - 0% arthropod chitin/carapace on furniture!
     - Redrawn 33-letter Vothic calligraphic script on decals (0 English prose!).
     - Wall hangings obey FURN_HEM >= 1.1 m floor clearance.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('voth', { name: 'Voth', pack: 'voth', influences: 'Morrowind Dunmer; Aztec; Ottoman',
  materials: 'dark walnut, ash-glazed stone, slate glass, brass, wrought iron; court: gilt, obsidian, crimson porphyry, emerald hammam tile, ash-marble, plum & Blitrit silk',
  palette: {
    clothVothPurple: 0x4b2a6e, clothVothMauve: 0x6a4a8f, clothBlitritDeep: 0x3b1760, clothBlitritBright: 0x7a3ca6,
    clothAsh: 0xd8cdb4, obsidian: 0x1a1a1e, obsidianLight: 0x2c2c34, lacquerBlack: 0x1e1a1a, ceramicAsh: 0x8a8a7a,
    porphyryDeep: 0x561b28, porphyryWarm: 0x722636, tileHammamGreen: 0x1f6e5c, tileHammamTeal: 0x2a8878,
    marbleAsh: 0xd8d3c6, marbleVein: 0xb5afa0, parchmentVoth: 0xe6dbc2, inkVoth: 0x231d1a,
    waterHammam: 0x3d948c, roastBrown: 0x7c4424, strawIce: 0xcfb978
  } });
/* END PALETTE */

const VOTH_COMMON = {
  emblem: { field: 'clothVothPurple', edge: 'clothVothMauve', band: 'clothVothMauve', ink: 'clothAsh' },
  wood: 'timberWalnut', woodDark: 'stoneEbony', woodLight: 'timberTeak', woodFam: 'wood',
  cloth: ['clothPlum', 'clothIndigo', 'clothTeal', 'clothMud'], clothFam: 'cloth',
  accent: 'brass', accentFam: 'metal', metal: 'iron', metalFam: 'metal',
  clay: 'stoneUmber', clayFam: 'ceramic', stone: 'stoneGraphite', stoneFam: 'stone', rope: 'clothKhaki',
  flame: 'flame', ember: 'ember', lampCol: 'glassSlate',
  legs: 'block', motif: 'step', bedBase: 'plank', seat: 'cushion', finial: 'point',
  hearth: 'stone', fire: 'bowl', lamp: 'lantern', rug: 'knotted', screen: 'carved', store: 'jars',
  shelfFill: 'scrolls', rack: 'weapons', art: 'mask', art2: 'relief', statue: 'idol', tapestry: 'diamond',
  canopy: false, board: 'slate'
};
const VOTH_COURT = Object.assign({}, VOTH_COMMON, {
  wood: 'lacquerBlack', woodDark: 'obsidian', woodLight: 'stoneGraphite', woodFam: 'lacquer',
  cloth: ['clothVothPurple', 'clothPlum', 'clothGold', 'clothAsh'],
  accent: 'gilt', accentFam: 'gold', stone: 'obsidianLight', stoneFam: 'obsidian',
  motif: 'step', finial: 'point', statue: 'idol', art: 'relief', art2: 'mask', screen: 'carved', rug: 'knotted'
});
FK.set({ culture: 'voth', tier: 'common', S: VOTH_COMMON, names: {
  bed: 'Walnut bed with a stepped head', bench: 'Canton bench', chair: 'Fretted chair', stool: 'Block stool', table: 'Walnut table',
  low_table: 'Low walnut table', desk: 'Scribe desk', chest: 'Brass-banded chest', bookcase: 'Scroll case', wall_shelves: 'Ash-glaze shelves',
  store: 'Ash-glazed jars', hearth: 'Ashlar hearth', fire: 'Brass fire-bowl', lamp: 'Slate-glass lantern', candle: 'Candle dish',
  hanging: 'Hanging lantern', rug: 'Knotted rug', screen: 'Fretted screen', counter: 'Shop counter', workbench: 'Workbench',
  loom: 'Weaver\'s loom', rack: 'Guard rack', ladder: 'Ladder', board: 'Slate board', art: 'Ancestor mask', bowl: 'Ash-glaze bowl',
  jug: 'Ash-glaze jug and cups', books: 'Scroll cases' } });
FK.set({ culture: 'voth', tier: 'court', S: VOTH_COURT, names: {
  bed: 'Dais bed with a gilt head', throne: 'Councillor\'s seat', divan: 'Great divan', table: 'Council table', low_table: 'Gilt tray table',
  desk: 'Magistrate\'s desk', cabinet: 'Lacquer cabinet', bookcase: 'Great scroll case', hearth: 'Obsidian hearth', fire: 'Gilt fire-bowl',
  lamp: 'Gilt lantern', candelabra: 'Gilt candelabra', hanging: 'Hanging gilt lantern', carpet: 'Great carpet', screen: 'Gilt fretted screen',
  tapestry: 'Diamond hanging', art: 'Stepped relief', statue: 'Ancestor idol', jug: 'Gilt ewer and cups', bowl: 'Gilt bowl' } });

/* ======================================================================
   Redrawn 33-letter Vothic Calligraphic Decal Helpers (0 English prose!)
   Draws round Georgian-curled vowels, lozenge consonant bowls, spiral
   ascenders, blade-cuts, raised gold breath-thorns (thon), and diamond
   full-stops (◆) from lore/tongues-of-krator.html commit 403e956c6.
   ====================================================================== */
function vothFurn_paintScript(g, W, H, bgCol, borderCol, inkCol, goldCol, lines) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  const pad = Math.max(3, Math.min(W, H) * 0.08);
  g.strokeStyle = borderCol;
  g.lineWidth = Math.max(1.5, Math.min(W, H) * 0.035);
  g.strokeRect(pad * 0.65, pad * 0.65, W - pad * 1.3, H - pad * 1.3);
  /* Corner stepped-diamond bosses */
  g.fillStyle = goldCol;
  const cr = Math.max(2.2, Math.min(W, H) * 0.045);
  for (const [cx, cy] of [[pad, pad], [W - pad, pad], [pad, H - pad], [W - pad, H - pad]]) {
    g.beginPath();
    g.moveTo(cx, cy - cr); g.lineTo(cx + cr, cy); g.lineTo(cx, cy + cr); g.lineTo(cx - cr, cy);
    g.closePath(); g.fill();
  }
  const nL = Math.max(1, lines || 2);
  const rowH = (H - pad * 2.6) / nL;
  g.lineCap = 'round';
  g.lineJoin = 'round';
  for (let r = 0; r < nL; r++) {
    const cy = pad * 1.3 + (r + 0.54) * rowH;
    const cellW = Math.max(8, rowH * 0.62);
    const nG = Math.max(3, Math.floor((W - pad * 3.0) / cellW));
    const xStart = (W - nG * cellW) * 0.5;
    for (let i = 0; i < nG; i++) {
      const gx = xStart + (i + 0.5) * cellW;
      const s = cellW * 0.34;
      const kind = (i * 5 + r * 3) % 6;
      g.strokeStyle = inkCol;
      g.lineWidth = Math.max(1.4, s * 0.28);
      g.beginPath();
      if (kind === 0) {
        /* Lozenge consonant bowl + spiral ascender + stem blade-cut (ch / d / b) */
        g.moveTo(gx + s * 0.5, cy - s * 0.3);
        g.lineTo(gx - s * 0.1, cy - s * 0.45);
        g.lineTo(gx - s * 0.75, cy + s * 0.1);
        g.lineTo(gx - s * 0.1, cy + s * 0.65);
        g.lineTo(gx + s * 0.55, cy + s * 0.45);
        g.moveTo(gx + s * 0.55, cy + s * 0.68);
        g.lineTo(gx + s * 0.55, cy - s * 0.95);
        g.quadraticCurveTo(gx + s * 0.55, cy - s * 1.35, gx + s * 0.92, cy - s * 1.18);
      } else if (kind === 1) {
        /* Round curling vowel (a / o / e) */
        g.arc(gx, cy + s * 0.12, s * 0.52, 0.2, Math.PI * 1.85);
        g.moveTo(gx + s * 0.48, cy - s * 0.28);
        g.quadraticCurveTo(gx + s * 0.85, cy - s * 0.68, gx + s * 0.62, cy - s * 0.85);
      } else if (kind === 2) {
        /* Joined tz / z crossbar sibilant */
        g.moveTo(gx - s * 0.68, cy - s * 0.38);
        g.lineTo(gx + s * 0.68, cy - s * 0.38);
        g.lineTo(gx - s * 0.38, cy + s * 0.62);
        g.lineTo(gx + s * 0.72, cy + s * 0.62);
        g.moveTo(gx - s * 0.25, cy + s * 0.12);
        g.lineTo(gx + s * 0.38, cy + s * 0.12);
      } else if (kind === 3) {
        /* Arching m / n with swept-horn foot */
        g.moveTo(gx - s * 0.65, cy + s * 0.62);
        g.lineTo(gx - s * 0.65, cy - s * 0.25);
        g.lineTo(gx - s * 0.05, cy - s * 0.45);
        g.lineTo(gx + s * 0.55, cy - s * 0.15);
        g.lineTo(gx + s * 0.55, cy + s * 0.62);
        g.quadraticCurveTo(gx + s * 0.72, cy + s * 0.82, gx + s * 0.95, cy + s * 0.68);
      } else if (kind === 4) {
        /* Long-s sh with descender curl */
        g.moveTo(gx + s * 0.45, cy - s * 0.95);
        g.quadraticCurveTo(gx - s * 0.15, cy - s * 1.25, gx - s * 0.05, cy - s * 0.45);
        g.lineTo(gx + s * 0.05, cy + s * 0.95);
        g.quadraticCurveTo(gx - s * 0.28, cy + s * 1.22, gx - s * 0.52, cy + s * 0.96);
        g.moveTo(gx - s * 0.48, cy - s * 0.12);
        g.lineTo(gx + s * 0.52, cy - s * 0.12);
      } else {
        /* Diamond full-stop ◆ */
        g.fillStyle = goldCol;
        g.beginPath();
        g.moveTo(gx, cy - s * 0.36); g.lineTo(gx + s * 0.28, cy);
        g.lineTo(gx, cy + s * 0.36); g.lineTo(gx - s * 0.28, cy);
        g.closePath(); g.fill();
        continue;
      }
      g.stroke();
      /* Raised gold breath-thorn (thon) on aspirates */
      if ((i + r) % 3 === 0) {
        g.strokeStyle = goldCol;
        g.lineWidth = Math.max(1.2, s * 0.22);
        g.beginPath();
        g.moveTo(gx + s * 0.12, cy - s * 0.78);
        g.lineTo(gx + s * 0.38, cy - s * 1.18);
        g.lineTo(gx + s * 0.58, cy - s * 0.88);
        g.stroke();
      }
    }
  }
}

function vothFurn_paintRingSeaMap(g, W, H, seaCol, landCol, porphCol, goldCol, inkCol) {
  /* Inlaid obsidian, turquoise-jade & gilt marquetry map of the Ring Sea, Voth cantons, Drum & Torus */
  g.fillStyle = landCol;
  g.fillRect(0, 0, W, H);
  const pad = Math.min(W, H) * 0.07;
  g.strokeStyle = goldCol;
  g.lineWidth = Math.max(2, Math.min(W, H) * 0.025);
  g.strokeRect(pad, pad, W - pad * 2, H - pad * 2);
  const cx = W * 0.52, cy = H * 0.48, R = Math.min(W, H) * 0.34;
  /* Ring Sea annular basin & central Throne island */
  g.fillStyle = seaCol;
  g.beginPath();
  g.ellipse(cx, cy, R * 1.18, R * 0.92, -0.12, 0, Math.PI * 2);
  g.fill();
  g.strokeStyle = goldCol;
  g.lineWidth = 1.6;
  g.stroke();
  /* Central volcanic island / Throne */
  g.fillStyle = porphCol;
  g.beginPath();
  g.ellipse(cx + R * 0.06, cy - R * 0.04, R * 0.34, R * 0.28, 0.2, 0, Math.PI * 2);
  g.fill();
  /* Rhumb lines & naval trade routes from Voth (SW shore) to Almua, Zeydanin, Hook, Drum & Torus */
  const vothX = cx - R * 0.88, vothY = cy + R * 0.46;
  g.strokeStyle = goldCol;
  g.lineWidth = 1.2;
  for (const [tx, ty] of [
    [cx - R * 1.28, cy + R * 0.05], [cx - R * 0.52, cy + R * 0.72],
    [cx - R * 0.18, cy + R * 0.22], [cx + R * 0.62, cy - R * 0.48],
    [cx - R * 0.72, cy - R * 0.55]
  ]) {
    g.beginPath(); g.moveTo(vothX, vothY); g.lineTo(tx, ty); g.stroke();
    g.fillStyle = goldCol;
    g.beginPath(); g.arc(tx, ty, 3.2, 0, Math.PI * 2); g.fill();
  }
  /* Voth capital diamond star */
  g.fillStyle = goldCol;
  g.beginPath();
  g.moveTo(vothX, vothY - 7); g.lineTo(vothX + 5.5, vothY);
  g.lineTo(vothX, vothY + 7); g.lineTo(vothX - 5.5, vothY);
  g.closePath(); g.fill();
  /* Vothic cartographic title cartouche at bottom right (0 English!) */
  vothFurn_paintScript(g, W * 0.36, H * 0.22, landCol, goldCol, inkCol, goldCol, 1);
}

/* ======================================================================
   Quality-Passed Existing Bespoke Voth Pieces (0% chitin!)
   ====================================================================== */
FURN({
  key: 'voth_common_ash_niche', name: 'Ancestor niche', culture: 'voth', tier: 'common', type: 'shrine', setting: 'indoor',
  rooms: ['hall', 'bedroom', 'shrine', 'antechamber'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['stone', 'ceramic', 'metal', 'emissive', 'plaster', 'gold'],
  w: 0.8, d: 0.4, h: 1.6, variants: 1,
  build: function (F) {
    const st = F.col('stoneGraphite'), ash = F.col('ceramicAsh'), dk = F.shade(st, -0.45);
    /* Stepped Velothi ashlar surround flush to z = -0.20 */
    F.box(0, 0, -0.09, 0.78, 1.54, 0.22, 0, st, 'stone');
    F.box(0, 1.50, -0.06, 0.8, 0.10, 0.28, 0, F.shade(st, 0.14), 'stone');
    for (const sx of [-0.33, 0.33]) {
      F.box(sx, 0.56, 0.03, 0.11, 0.90, 0.12, 0, F.shade(st, 0.08), 'stone');
    }
    F.box(0, 0.58, -0.02, 0.52, 0.76, 0.18, 0, dk, 'stone');
    for (let i = 0; i < 3; i++) {
      F.box(0, 1.24 + i * 0.06, 0.06, 0.50 - i * 0.12, 0.05, 0.10, 0, F.shade(st, 0.16), 'stone');
    }
    F.box(0, 0.52, 0.0, 0.8, 0.06, 0.4, 0, F.shade(st, 0.12), 'stone');
    /* Sculpted lathe-turned ash-glazed ancestor urn + brass lid finial */
    F.lathe(0, 0.58, 0.04, [
      [0.075, 0.0], [0.065, 0.04], [0.135, 0.16], [0.125, 0.26], [0.068, 0.33], [0.088, 0.36], [0.0, 0.36]
    ], 0, ash, 'ceramic', { nu: 16 });
    F.lathe(0, 0.94, 0.04, [[0.072, 0.0], [0.025, 0.05], [0.0, 0.07]], 0, F.col('brass'), 'metal', { nu: 12 });
    /* Vothic ancestor name-plaque decal on apron */
    const cBg = F.css(F.col('obsidian')), cGold = F.css(F.col('gilt')), cInk = F.css(F.col('clothAsh'));
    F.decal(0, 0.22, 0.025, 0.52, 0.20, 0, 'voth_ash_niche_epig', function (g, W, H) {
      vothFurn_paintScript(g, W, H, cBg, cGold, cInk, cGold, 1);
    }, 'stone');
    for (const s of [-1, 1]) {
      F.lathe(s * 0.24, 0.58, 0.12, [[0.032, 0], [0.022, 0.03], [0.018, 0.12], [0.0, 0.12]], 0, F.col('clothBone'), 'plaster', { nu: 10 });
      F.cone(s * 0.24, 0.70, 0.12, 0.012, 0.045, 0, F.col('flame'), 'glow');
    }
    F.lamp(0, 0.9, 0.15, 0.3, 3);
  }
});

FURN({
  key: 'voth_court_armour_stand', name: 'Ordinator armour stand', culture: 'voth', tier: 'court', type: 'rack', setting: 'indoor',
  rooms: ['hall', 'court', 'antechamber', 'barracks', 'armoury'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['lacquer', 'gold', 'cloth', 'obsidian'],
  w: 0.7, d: 0.6, h: 1.9, variants: 1,
  build: function (F) {
    const gilt = F.col('gilt'), lacq = F.col('lacquerBlack'), obs = F.col('obsidian'), purp = F.col('clothVothPurple');
    /* Stepped octagonal obsidian & lacquer stand base + turned upright */
    F.frustum(0, 0, 0, 0.30, 0.26, 0.07, 0, obs, 'obsidian', 8);
    F.lathe(0, 0.07, 0, [[0.18, 0], [0.055, 0.08], [0.042, 0.75], [0.05, 1.48], [0.0, 1.48]], 0, lacq, 'lacquer', { nu: 14 });
    F.beam(-0.28, 1.44, 0, 0.28, 1.44, 0, 0.06, 0.06, lacq, 'lacquer');
    /* Plum-silk Ordinator surcoat & tasset skirt */
    F.lathe(0, 0.38, 0, [[0.23, 0], [0.20, 0.32], [0.16, 0.62]], 0, purp, 'cloth', { nu: 14, double: true });
    /* Sculpted gilt-bronze laminar Ordinator cuirass (0% chitin!) */
    F.lathe(0, 0.98, 0, [
      [0.165, 0.0], [0.195, 0.16], [0.225, 0.34], [0.195, 0.48], [0.13, 0.52]
    ], 0, gilt, 'gold', { nu: 16 });
    for (const s of [-1, 1]) {
      /* Layered gilt laminar pauldrons */
      for (let k = 0; k < 3; k++) {
        F.ell(s * (0.24 + k * 0.025), 1.44 - k * 0.055, 0, 0.095, 0.055, 0.13, s * 0.15, F.shade(gilt, -k * 0.06), 'gold');
      }
    }
    /* Indoril-inspired gilt face-mask helm with high sagittal crest & Vothic diamond brow */
    F.ell(0, 1.69, 0.01, 0.115, 0.145, 0.13, 0, gilt, 'gold');
    F.box(0, 1.59, 0.115, 0.13, 0.17, 0.04, 0, F.shade(gilt, 0.14), 'gold');
    F.tube([[0, 1.78, 0.09], [0, 1.88, 0.0], [0, 1.76, -0.13]], 0.028, F.shade(gilt, 0.18), 'gold', { seg: 8 });
  }
});

/* training furniture (FK.ROLES.training, 2026-10): a melee and a ranged practice piece in this culture's style sheet, keyed voth_training_<role> */
FK.set({ culture: 'voth', tier: 'common', roles: 'training', prefix: 'voth_training_', S: VOTH_COMMON, names: {
  training_dummy: 'Cane-wrapped practice post', archery_butt: 'Reed-bundle archery butt' } });

/* trades and households (2026-10-09, for the Voth city plan's canton interiors): FK.ROLES.trade keyed voth_trade_<role> */
FK.set({ culture: 'voth', tier: 'common', roles: 'trade', prefix: 'voth_trade_', S: VOTH_COMMON, names: {
  forge: 'Ash-brick forge', anvil: 'Anvil on a walnut block', trough: 'Quench trough', stall: 'Draft-beast stall', hayrack: 'Fodder rack',
  display: 'Wares table', armour_stand: 'Armour stand', weapon_rack: 'Spear and blade rack', vat: 'Dye vat', still: 'Alembic still',
  bin: 'Grain bin', larder: 'Larder', bunk: 'Garrison bunk', locker: 'Walnut locker', lathe: 'Pole lathe', press: 'Screw press',
  kiln: 'Glaze kiln', grindstone: 'Grindstone', altar: 'Ancestor altar', barrel: 'Barrel rack' } });

FURN({
  key: 'voth_bread_oven', name: 'Ash-brick bread oven', culture: 'voth', tier: 'common', type: 'stove', role: 'oven', setting: 'indoor',
  rooms: ['kitchen', 'bakery'], anchor: 'wall', clearance: { front: 1.4 },
  materials: ['stone', 'ceramic', 'emissive', 'timber', 'metal'],
  w: 2.6, d: 1.9, h: 2.3, variants: 1,
  build: function (F) {
    const br = F.col('stoneGraphite'), ash = F.col('ceramicAsh'), soot = F.shade(br, -0.55);
    /* Stepped ash-brick hearth plinth flush to z = -0.95 */
    F.box(0, 0, -0.10, 2.56, 0.88, 1.70, 0, F.shade(br, 0.04), 'stone');
    F.box(0, 0.86, -0.06, 2.60, 0.07, 1.78, 0, F.shade(br, 0.14), 'stone');
    /* Archway fuel bay under plinth + lathe-turned ash-glazed beehive dome */
    F.box(0, 0.06, 0.68, 0.84, 0.56, 0.22, 0, soot, 'stone');
    F.lathe(0, 0.93, -0.06, [
      [0.88, 0.0], [0.86, 0.28], [0.76, 0.58], [0.56, 0.84], [0.28, 1.02], [0.0, 1.06]
    ], 0, ash, 'ceramic', { nu: 18 });
    /* Oven mouth hood, iron damper & glowing coal bed */
    F.box(0, 0.93, 0.72, 0.92, 0.60, 0.22, 0, soot, 'stone');
    F.box(0, 0.97, 0.76, 0.68, 0.36, 0.12, 0, F.col('ember'), 'glow');
    F.box(0, 1.53, 0.76, 1.08, 0.14, 0.22, 0, F.shade(br, 0.14), 'stone');
    F.lathe(0.48, 1.72, -0.48, [[0.15, 0.0], [0.13, 0.50], [0.17, 0.56]], 0, soot, 'stone', { nu: 12 });
    F.cone(0.48, 2.26, -0.48, 0.20, 0.04, 0, F.col('iron'), 'metal');
    /* Walnut baker's peel resting on side corbel */
    F.rod(-1.06, 0.96, -0.45, -1.06, 0.96, 0.72, 0.022, F.col('timberWalnut'), 'wood');
    F.box(-1.06, 0.945, 0.62, 0.30, 0.025, 0.36, 0, F.col('timberTeak'), 'wood');
    F.lamp(0, 1.05, 0.82, 0.6, 4);
  }
});

FURN({
  key: 'voth_cell_grate', name: 'Cell grate', culture: 'voth', tier: 'common', type: 'screen', setting: 'indoor',
  rooms: ['cell', 'jail', 'guard'], anchor: 'wall', clearance: {},
  materials: ['metal', 'stone', 'bronze'],
  w: 2.4, d: 0.25, h: 2.6, variants: 1,
  build: function (F) {
    const iron = F.col('iron'), st = F.col('stoneGraphite');
    F.box(0, 0, 0, 2.4, 0.14, 0.25, 0, st, 'stone');
    F.box(0, 2.46, 0, 2.4, 0.14, 0.25, 0, st, 'stone');
    for (const sx of [-1.14, 1.14]) F.box(sx, 0.14, 0, 0.12, 2.32, 0.24, 0, st, 'stone');
    for (let i = 0; i < 11; i++) {
      const bx = -1.0 + i * 0.20;
      F.rod(bx, 0.14, 0, bx, 2.46, 0, 0.022, iron, 'metal');
    }
    for (const y of [0.82, 1.68]) F.box(0, y, 0, 2.22, 0.055, 0.09, 0, F.shade(iron, -0.1), 'metal');
    /* Heavy warder lockbox stamped with brass Ordinator diamond */
    F.box(0.50, 1.12, 0.04, 0.16, 0.24, 0.09, 0, F.shade(iron, 0.15), 'metal');
    F.beam(0.46, 1.20, 0.095, 0.54, 1.28, 0.095, 0.08, 0.02, F.col('brass'), 'bronze');
  }
});

FURN({
  key: 'voth_sarcophagus', name: 'Ancestor sarcophagus', culture: 'voth', tier: 'common', type: 'tomb', setting: 'indoor',
  rooms: ['tomb', 'catacomb', 'shrine'], anchor: 'floor', clearance: { front: 0.8, left: 0.5, right: 0.5 },
  materials: ['stone', 'ceramic', 'gold', 'metal'],
  w: 1.3, d: 2.6, h: 1.25, variants: 2, variantNames: ['stepped', 'effigy'],
  build: function (F) {
    const st = F.col('stoneGraphite'), lid = F.shade(st, 0.12), ash = F.col('ceramicAsh');
    F.box(0, 0, 0, 1.30, 0.18, 2.60, 0, F.shade(st, -0.12), 'stone');
    F.box(0, 0.18, 0, 1.14, 0.70, 2.42, 0, st, 'stone');
    /* Carved Dunmer/Aztec stepped-fret pilasters along flanks */
    for (const sx of [-0.58, 0.58]) {
      for (const sz of [-0.95, 0, 0.95]) F.box(sx, 0.20, sz, 0.04, 0.66, 0.22, 0, F.shade(st, 0.16), 'stone');
    }
    const cBg = F.css(F.shade(st, -0.2)), cGold = F.css(F.col('gilt')), cInk = F.css(F.col('clothAsh'));
    F.decal(0, 0.30, 1.215, 0.84, 0.44, 0, 'voth_sarc_epig_' + F.variant, function (g, W, H) {
      vothFurn_paintScript(g, W, H, cBg, cGold, cInk, cGold, 2);
    }, 'stone');
    F.box(0, 0.88, 0, 1.24, 0.14, 2.54, 0, lid, 'stone');
    if (F.variant === 1) {
      /* Sculpted recumbent ancestor effigy with mask & crossed arms */
      F.ell(0, 1.08, -0.08, 0.24, 0.09, 0.82, 0, F.shade(lid, 0.08), 'stone');
      F.ell(0, 1.13, 0.86, 0.13, 0.11, 0.15, 0, F.col('gilt'), 'gold');
    } else {
      F.frustum(0, 1.02, 0, 0.52, 0.28, 0.16, 0, F.shade(lid, 0.06), 'stone', 4);
    }
    F.lathe(0.42, 1.02, 1.02, [[0.065, 0], [0.105, 0.10], [0.065, 0.20], [0.0, 0.22]], 0, ash, 'ceramic', { nu: 12 });
    F.ball(0.42, 1.24, 1.02, 0.02, F.col('brass'), 'metal');
  }
});

FURN({
  key: 'voth_ossuary_shelves', name: 'Ossuary niches', culture: 'voth', tier: 'common', type: 'shelf', setting: 'indoor',
  rooms: ['catacomb', 'tomb', 'shrine'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['stone', 'ceramic', 'bone', 'metal'],
  w: 2.4, d: 0.6, h: 2.4, variants: 1,
  build: function (F) {
    const st = F.col('stoneGraphite'), ash = F.col('ceramicAsh'), bone = F.col('clothBone');
    F.box(0, 0, -0.05, 2.40, 2.30, 0.50, 0, st, 'stone');
    F.box(0, 2.30, -0.02, 2.40, 0.10, 0.56, 0, F.shade(st, 0.14), 'stone');
    for (let r = 0; r < 3; r++) for (let c = 0; c < 4; c++) {
      const x = -0.88 + c * 0.585, y = 0.22 + r * 0.70;
      F.box(x, y - 0.04, 0.04, 0.50, 0.04, 0.48, 0, F.shade(st, 0.12), 'stone');
      F.box(x, y, 0.12, 0.44, 0.52, 0.16, 0, F.shade(st, -0.55), 'stone');
      if ((r + c) % 3) {
        F.lathe(x, y, 0.14, [[0.07, 0], [0.115, 0.12], [0.075, 0.24], [0.09, 0.27], [0.0, 0.27]], 0,
          F.shade(ash, ((r * 4 + c) % 3) * 0.05), 'ceramic', { nu: 12 });
        F.ball(x, y + 0.285, 0.14, 0.022, F.col('brass'), 'metal');
      } else {
        F.ell(x, y + 0.11, 0.15, 0.095, 0.11, 0.105, 0, bone, 'bone');
      }
    }
  }
});

FURN({
  key: 'voth_shrine_stele', name: 'Ash-saint stele', culture: 'voth', tier: 'common', type: 'shrine', role: 'yard shrine', setting: 'both',
  rooms: ['shrine', 'yard', 'court', 'garden', 'plaza', 'street'], anchor: 'floor', clearance: { front: 1.0 }, holds: 3,
  materials: ['stone', 'ceramic', 'gold', 'emissive'],
  w: 2.0, d: 1.4, h: 2.5, variants: 1,
  build: function (F) {
    const st = F.col('stoneGraphite'), lt = F.shade(st, 0.20), ash = F.col('ceramicAsh');
    F.box(0, 0, -0.04, 1.96, 0.16, 1.30, 0, F.shade(st, -0.10), 'stone');
    F.box(0, 0.16, -0.14, 1.48, 0.14, 0.88, 0, st, 'stone');
    F.frustum(0, 0.30, -0.22, 0.44, 0.36, 1.82, 0, lt, 'stone', 4);
    F.pyrRoof(0, 2.12, -0.22, 0.96, 0.32, 0.46, 0, F.shade(lt, 0.08), 'stone');
    F.ball(0, 2.45, -0.22, 0.04, F.col('gilt'), 'gold');
    F.box(0, 0.86, -0.04, 0.48, 0.78, 0.06, 0, F.shade(st, -0.48), 'stone');
    /* Sculpted saint bust + Vothic liturgical tablet */
    F.lathe(0, 0.88, -0.05, [[0.11, 0], [0.13, 0.22], [0.075, 0.44], [0.0, 0.46]], 0, F.shade(lt, 0.12), 'stone', { nu: 12 });
    F.ell(0, 1.44, -0.05, 0.075, 0.095, 0.08, 0, F.col('gilt'), 'gold');
    const cBg = F.css(F.col('obsidian')), cGold = F.css(F.col('gilt')), cInk = F.css(F.col('clothAsh'));
    F.decal(0, 1.72, 0.00, 0.62, 0.28, 0, 'voth_stele_epig', function (g, W, H) {
      vothFurn_paintScript(g, W, H, cBg, cGold, cInk, cGold, 2);
    }, 'stone');
    F.lathe(0, 0.30, 0.24, [[0.11, 0], [0.21, 0.12], [0.19, 0.20], [0.0, 0.16]], 0, ash, 'ceramic', { nu: 14 });
    F.ball(0, 0.50, 0.24, 0.065, F.col('ember'), 'glow');
    for (const s of [-1, 1]) F.box(s * 0.60, 0, 0.50, 0.42, 0.10, 0.32, 0, F.shade(st, -0.04), 'stone');
  }
});

FURN({
  key: 'voth_shrine_lantern', name: 'Lantern shrine', culture: 'voth', tier: 'common', type: 'shrine', role: 'yard shrine', setting: 'both',
  rooms: ['shrine', 'yard', 'court', 'garden', 'plaza', 'street'], anchor: 'floor', clearance: { front: 1.0 }, holds: 2,
  materials: ['stone', 'timber', 'cloth', 'emissive', 'roofTile', 'ceramic', 'plaster', 'gold'],
  w: 1.9, d: 1.9, h: 2.7, variants: 1,
  build: function (F) {
    const st = F.col('stoneGraphite'), wd = F.col('timberWalnut'), cl = F.col('clothVothPurple');
    F.box(0, 0, 0, 1.72, 0.12, 1.72, 0, F.shade(st, -0.08), 'stone');
    for (const x of [-0.72, 0.72]) for (const z of [-0.72, 0.72]) {
      F.lathe(x, 0.12, z, [[0.075, 0], [0.058, 0.18], [0.054, 1.86], [0.072, 2.0]], 0, wd, 'wood', { nu: 10 });
    }
    F.pyrRoof(0, 2.12, 0, 1.90, 0.50, 1.90, 0, F.col('lacquerBlack'), 'roof');
    F.ball(0, 2.65, 0, 0.055, F.col('gilt'), 'gold');
    F.lathe(0, 0.12, -0.30, [[0.17, 0], [0.12, 0.12], [0.11, 0.68], [0.18, 0.78]], 0, F.shade(st, 0.12), 'stone', { nu: 14 });
    F.box(0, 0.90, -0.30, 0.40, 0.36, 0.40, 0, F.shade(st, 0.20), 'stone');
    F.box(0, 0.96, -0.095, 0.22, 0.22, 0.02, 0, F.col('flame'), 'glow');
    F.pyrRoof(0, 1.26, -0.30, 0.56, 0.20, 0.56, 0, F.shade(st, 0.06), 'stone');
    F.box(0, 0.12, 0.38, 1.02, 0.04, 0.56, 0, cl, 'cloth');
    F.lathe(0.48, 0.12, -0.34, [[0.065, 0], [0.09, 0.09], [0.06, 0.16]], 0, F.col('ceramicAsh'), 'ceramic', { nu: 12 });
    F.rod(0.48, 0.28, -0.34, 0.48, 0.48, -0.34, 0.007, F.col('clothBone'), 'plaster');
  }
});

FURN({
  key: 'voth_shrine_urn', name: 'Ancestor urn shrine', culture: 'voth', tier: 'common', type: 'shrine', role: 'yard shrine', setting: 'both',
  rooms: ['shrine', 'yard', 'court', 'garden', 'plaza', 'street'], anchor: 'floor', clearance: { front: 1.0 }, holds: 3,
  materials: ['stone', 'ceramic', 'gold', 'metal', 'emissive'],
  w: 1.8, d: 1.8, h: 2.5, variants: 1,
  build: function (F) {
    const st = F.col('stoneGraphite'), ash = F.col('ceramicAsh');
    F.lathe(0, 0, 0, [[0.88, 0], [0.88, 0.14], [0.72, 0.14], [0.72, 0.28], [0.0, 0.28]], 0, F.shade(st, -0.06), 'stone', { nu: 20 });
    for (let i = 0; i < 3; i++) {
      const a = i / 3 * F.TAU + Math.PI / 6;
      F.lathe(Math.sin(a) * 0.56, 0.28, Math.cos(a) * 0.56, [[0.085, 0], [0.065, 0.12], [0.06, 1.42], [0.085, 1.55]], 0, F.shade(st, 0.18), 'stone', { nu: 12 });
    }
    F.lathe(0, 1.83, 0, [[0.72, 0], [0.74, 0.12], [0.68, 0.12], [0.56, 0.36], [0.28, 0.54], [0.0, 0.58]], 0, F.shade(ash, -0.10), 'stone', { nu: 20 });
    F.ball(0, 2.45, 0, 0.055, F.col('gilt'), 'gold');
    /* Great sculpted ash-glazed ancestor urn */
    F.lathe(0, 0.28, 0, [
      [0.16, 0.0], [0.14, 0.06], [0.31, 0.34], [0.28, 0.54], [0.14, 0.68], [0.17, 0.72], [0.0, 0.72]
    ], 0, ash, 'ceramic', { nu: 18 });
    F.lathe(0, 1.00, 0, [[0.12, 0], [0.04, 0.06], [0.0, 0.09]], 0, F.col('brass'), 'metal', { nu: 12 });
    for (const a of [0.4, 2.1, 4.0]) F.ball(Math.sin(a) * 0.42, 0.33, Math.cos(a) * 0.42, 0.04, F.col('flame'), 'glow');
  }
});

FURN({
  key: 'voth_planter', name: 'Ornamental planter', culture: 'voth', tier: 'common', type: 'planter', setting: 'both',
  rooms: ['hall', 'court', 'foyer', 'antechamber', 'library', 'atrium', 'reception', 'banquet', 'apartment', 'study'], anchor: 'floor', clearance: {}, wealth: [0.35, 1],
  materials: ['ceramic', 'foliage', 'stone'],
  w: 1.3, d: 1.3, h: 2.4, variants: 2,
  build: function (F) {
    const pot = F.variant ? F.col('stoneGraphite') : F.col('ceramicAsh');
    F.lathe(0, 0, 0, [
      [0.32, 0.0], [0.30, 0.08], [0.46, 0.56], [0.50, 0.72], [0.46, 0.80], [0.38, 0.80]
    ], 0, pot, 'ceramic', { nu: 16 });
    F.lathe(0, 0.34, 0, [[0.415, 0], [0.435, 0.09]], 0, F.col('clothVothPurple'), 'ceramic', { nu: 16 });
    F.cyl(0, 0.76, 0, 0.38, 0.04, 0, F.col('stoneUmber'), 'stone');
    for (let i = 0; i < 9; i++) {
      const a = i / 9 * F.TAU + F.rr(-0.15, 0.15), r = 0.34 + (i % 3) * 0.08, hTop = 1.45 + (i % 3) * 0.22;
      const ca = Math.cos(a), sa = Math.sin(a);
      F.tube([[ca * 0.06, 0.80, sa * 0.06], [ca * r * 0.65, hTop, sa * r * 0.65], [ca * r, hTop - 0.18, sa * r]],
        0.032, F.pick(['leafMadder', 'leaf', 'leafOchre']), 'leafy', { seg: 6 });
    }
    F.rod(0, 0.80, 0, 0.06, 2.12, 0.04, 0.022, F.col('leaf'), 'plant');
    F.ell(0.06, 2.22, 0.04, 0.09, 0.16, 0.09, 0, F.variant ? F.col('clothCrimson') : F.col('clothGold'), 'plant');
  }
});

/* ======================================================================
   26 NEW Voth Palace, Canton & Shim Blitrit Dye Masterwork Pieces
   (10 Common + 14 Court + 2 Shim/Voth Trade — strictly 0% Chitin!)
   ====================================================================== */

/* --- 10 COMMON PIECES (voth_common_*) --- */

/* 1. voth_common_bath_basin */
FURN({
  key: 'voth_common_bath_basin', name: 'Ash-stone guest bath basin and brass spout',
  culture: 'voth', tier: 'common', type: 'vessel', role: 'washbasin', setting: 'indoor',
  rooms: ['bath', 'bedroom', 'antechamber', 'hall', 'kitchen'], anchor: 'wall',
  clearance: { front: 0.7 }, materials: ['stone', 'ceramic', 'metal', 'glass', 'cloth'],
  w: 0.96, d: 0.78, h: 1.18, variants: 2,
  build: function (F) {
    const st = F.col('stoneGraphite'), ash = F.col('ceramicAsh'), br = F.col('brass');
    /* Stepped ashlar wall backplate flush to z = -0.39 */
    F.box(0, 0, -0.32, 0.88, 1.08, 0.14, 0, st, 'stone');
    F.box(0, 1.08, -0.30, 0.94, 0.10, 0.18, 0, F.shade(st, 0.14), 'stone');
    /* Fluted pedestal & deep ash-glazed basin */
    F.lathe(0, 0, 0.00, [
      [0.22, 0.0], [0.18, 0.08], [0.13, 0.42], [0.17, 0.62], [0.36, 0.74], [0.38, 0.84], [0.32, 0.84], [0.28, 0.72], [0.0, 0.70]
    ], 0, F.variant ? F.col('marbleAsh') : ash, 'ceramic', { nu: 16 });
    F.cyl(0, 0.76, 0.00, 0.30, 0.03, 0, F.col('waterHammam'), 'glass');
    /* Curved brass swan-neck tap & cross-valve */
    F.tube([[0, 0.96, -0.25], [0, 1.03, -0.08], [0, 0.92, 0.00]], 0.018, br, 'metal', { seg: 8 });
    F.rod(-0.07, 1.00, -0.22, 0.07, 1.00, -0.22, 0.009, br, 'metal');
    /* Side brass towel rail & folded plum/ash towel */
    F.rod(0.40, 0.76, -0.25, 0.40, 0.76, 0.14, 0.010, br, 'metal');
    F.box(0.40, 0.50, -0.02, 0.05, 0.26, 0.24, 0, F.col(F.variant ? 'clothVothPurple' : 'clothLinen'), 'cloth');
  }
});

/* 2. voth_common_cauldron */
FURN({
  key: 'voth_common_cauldron', name: 'Great tripod iron cauldron over hearth coals',
  culture: 'voth', tier: 'common', type: 'stove', role: 'cauldron', job: 'baking', setting: 'both',
  rooms: ['kitchen', 'butchery', 'tavern', 'yard', 'barracks'], anchor: 'floor',
  clearance: { front: 0.8, left: 0.4, right: 0.4 }, materials: ['stone', 'metal', 'emissive', 'timber', 'food'],
  w: 1.24, d: 1.24, h: 1.36, variants: 2,
  build: function (F) {
    const st = F.col('stoneGraphite'), ir = F.col('ironDark'), br = F.col('brass');
    /* Circular ash-brick fire curb & glowing ember mound */
    F.lathe(0, 0, 0, [[0.56, 0], [0.56, 0.14], [0.44, 0.14], [0.40, 0.04], [0.0, 0.04]], 0, st, 'stone', { nu: 18 });
    F.ell(0, 0.10, 0, 0.36, 0.07, 0.36, 0, F.col('coal'), 'glow');
    F.ell(0, 0.15, 0, 0.22, 0.05, 0.22, 0, F.col('flame'), 'glow');
    /* Three forged iron tripod legs meeting at overhead hook ring */
    for (let i = 0; i < 3; i++) {
      const a = i / 3 * F.TAU + 0.52, ca = Math.cos(a), sa = Math.sin(a);
      F.tube([[ca * 0.54, 0.0, sa * 0.54], [ca * 0.34, 0.72, sa * 0.34], [ca * 0.06, 1.32, sa * 0.06]], 0.024, ir, 'metal', { seg: 8 });
    }
    F.rod(0, 0.92, 0, 0, 1.32, 0, 0.014, ir, 'metal');
    /* Bellied cast-iron cauldron suspended over the coals */
    F.lathe(0, 0.34, 0, [
      [0.0, 0.0], [0.28, 0.04], [0.42, 0.24], [0.40, 0.46], [0.35, 0.54], [0.41, 0.58], [0.34, 0.58], [0.325, 0.48], [0.0, 0.48]
    ], 0, F.variant ? F.col('copper') : ir, 'metal', { nu: 18 });
    F.cyl(0, 0.84, 0, 0.33, 0.03, 0, F.col('roastBrown'), 'food');
    F.rod(0.08, 0.86, 0.04, 0.34, 1.12, 0.22, 0.016, F.col('timberWalnut'), 'wood');
    F.ball(0, 1.33, 0, 0.03, br, 'metal');
    F.lamp(0, 0.22, 0, 0.45, 3.5);
  }
});

/* 3. voth_common_copper */
FURN({
  key: 'voth_common_copper', name: 'Brick-set laundry boiling copper and firebox',
  culture: 'voth', tier: 'common', type: 'stove', role: 'vat', setting: 'indoor',
  rooms: ['workshop', 'kitchen', 'bath', 'store'], anchor: 'wall',
  clearance: { front: 0.9 }, materials: ['stone', 'metal', 'emissive', 'timber', 'cloth'],
  w: 1.32, d: 1.18, h: 1.48, variants: 2,
  build: function (F) {
    const st = F.col('stoneGraphite'), cop = F.col('copper'), ir = F.col('ironDark'), wd = F.col('timberWalnut');
    /* Ash-brick furnace housing flush to z = -0.59 */
    F.box(0, 0, -0.05, 1.28, 0.84, 1.08, 0, st, 'stone');
    F.box(0, 0.84, -0.04, 1.32, 0.08, 1.10, 0, F.shade(st, 0.12), 'stone');
    /* Iron firebox door & glowing grate at +z, rear soot flue */
    F.box(0, 0.16, 0.50, 0.44, 0.36, 0.04, 0, ir, 'metal');
    F.box(0, 0.08, 0.50, 0.36, 0.06, 0.03, 0, F.col('ember'), 'glow');
    F.cyl(-0.42, 0.92, -0.44, 0.10, 0.56, 0, ir, 'metal');
    /* Inset hammered copper laundry boiler rim & scalding linen load */
    F.lathe(0.06, 0.88, 0.02, [[0.44, 0.0], [0.47, 0.14], [0.42, 0.16], [0.38, 0.06], [0.0, 0.06]], 0, cop, 'metal', { nu: 18 });
    F.pillow(0.02, 0.99, 0.04, 0.52, 0.12, 0.46, 0.2, F.col('clothLinen'), 'cloth', { puff: 0.7 });
    /* Half-round walnut lid & wooden laundry dolly peg */
    F.cyl(-0.24, 1.04, -0.06, 0.24, 0.04, 0, wd, 'wood');
    F.rod(0.18, 0.96, 0.06, 0.32, 1.38, 0.18, 0.022, wd, 'wood');
    F.beam(0.20, 1.36, 0.18, 0.44, 1.36, 0.18, 0.04, 0.04, wd, 'wood');
    F.lamp(0, 0.20, 0.55, 0.35, 3);
  }
});

/* 4. voth_common_drum_stand */
FURN({
  key: 'voth_common_drum_stand', name: 'Musicians\' carved walnut stand and kettle-drums',
  culture: 'voth', tier: 'common', type: 'tool', role: 'drum', setting: 'both',
  rooms: ['hall', 'tavern', 'court', 'shrine', 'antechamber'], anchor: 'floor',
  clearance: { front: 0.75 }, materials: ['timber', 'hide', 'metal', 'rope'],
  w: 1.36, d: 0.78, h: 1.12, variants: 2,
  build: function (F) {
    const wd = F.col('timberWalnut'), tk = F.col('timberTeak'), hd = F.col('clothSand'), cop = F.col('copper');
    /* Tall Aztec huehuetl-style carved walnut standing drum on left (-x) */
    F.lathe(-0.34, 0, 0, [
      [0.24, 0.0], [0.19, 0.22], [0.25, 0.58], [0.27, 0.96], [0.24, 1.02], [0.0, 1.02]
    ], 0, wd, 'wood', { nu: 16 });
    F.cyl(-0.34, 1.02, 0, 0.255, 0.035, 0, hd, 'hide');
    for (let i = 0; i < 8; i++) {
      const a = i / 8 * F.TAU;
      F.rod(-0.34 + Math.cos(a) * 0.255, 0.62, Math.sin(a) * 0.255, -0.34 + Math.cos(a) * 0.255, 1.02, Math.sin(a) * 0.255, 0.008, F.col('clothKhaki'), 'rope');
    }
    /* Mortised X-trestle cradle & hammered copper naqqara kettle-drum on right (+x) */
    for (const sz of [-0.22, 0.22]) {
      F.beam(0.10, 0, sz, 0.58, 0.62, sz, 0.05, 0.05, tk, 'wood');
      F.beam(0.58, 0, sz, 0.10, 0.62, sz, 0.05, 0.05, tk, 'wood');
    }
    F.lathe(0.34, 0.36, 0, [[0.06, 0.0], [0.24, 0.16], [0.28, 0.42], [0.26, 0.46], [0.0, 0.46]], 0, cop, 'metal', { nu: 16 });
    F.cyl(0.34, 0.82, 0, 0.265, 0.03, 0, hd, 'hide');
    /* Pair of padded drumsticks */
    F.rod(0.20, 0.86, -0.10, 0.50, 0.89, 0.12, 0.010, tk, 'wood');
    F.ball(0.50, 0.89, 0.12, 0.024, hd, 'hide');
  }
});

/* 5. voth_common_drying_rack */
FURN({
  key: 'voth_common_drying_rack', name: 'Walnut A-frame laundry and cloth drying rack',
  culture: 'voth', tier: 'common', type: 'rack', role: 'rack', setting: 'both',
  rooms: ['workshop', 'store', 'yard', 'bath', 'bedroom'], anchor: 'floor',
  clearance: { front: 0.6, back: 0.5 }, materials: ['timber', 'cloth', 'metal'],
  w: 1.64, d: 0.76, h: 1.56, variants: 2,
  build: function (F) {
    const wd = F.col('timberWalnut'), br = F.col('brass');
    for (const sx of [-0.74, 0.74]) {
      F.beam(sx, 0, -0.32, sx, 1.52, 0, 0.05, 0.06, wd, 'wood');
      F.beam(sx, 0, 0.32, sx, 1.52, 0, 0.05, 0.06, wd, 'wood');
      F.beam(sx, 0.42, -0.22, sx, 0.42, 0.22, 0.04, 0.04, wd, 'wood');
      F.ball(sx, 1.53, 0, 0.025, br, 'metal');
    }
    for (const [ry, rz] of [[1.48, 0], [1.10, -0.09], [1.10, 0.09], [0.72, -0.18], [0.72, 0.18]]) {
      F.rod(-0.76, ry, rz, 0.76, ry, rz, 0.016, F.col('timberTeak'), 'wood');
    }
    /* Hung Voth purple, indigo & bleached ash-linen cloths */
    F.box(-0.36, 0.82, 0, 0.52, 0.66, 0.04, 0, F.col('clothVothPurple'), 'cloth');
    F.box(0.32, 0.88, 0, 0.54, 0.60, 0.04, 0, F.col('clothLinen'), 'cloth');
    F.box(-0.02, 0.48, 0.09, 0.48, 0.62, 0.035, 0, F.col(F.variant ? 'clothIndigo' : 'clothPlum'), 'cloth');
  }
});

/* 6. voth_common_ice_box */
FURN({
  key: 'voth_common_ice_box', name: 'Straw-packed walnut and pewter ice chest',
  culture: 'voth', tier: 'common', type: 'storage', role: 'larder', setting: 'indoor',
  rooms: ['store', 'kitchen', 'tavern'], anchor: 'wall',
  clearance: { front: 0.75 }, materials: ['timber', 'metal', 'cloth', 'glass', 'ceramic'],
  w: 1.42, d: 0.84, h: 1.06, variants: 2,
  build: function (F) {
    const wd = F.col('timberWalnut'), ir = F.col('ironDark'), pew = F.col('pewter');
    /* Insulated double-walled walnut chest flush to z = -0.42 */
    F.box(0, 0, -0.01, 1.38, 0.76, 0.82, 0, wd, 'wood');
    for (const sx of [-0.58, 0, 0.58]) F.box(sx, 0.02, -0.005, 0.05, 0.74, 0.83, 0, ir, 'metal');
    /* Pewter cold-well liner, packed golden straw & cut mountain ice blocks */
    F.box(0, 0.74, 0, 1.24, 0.08, 0.66, 0, pew, 'metal');
    F.box(0, 0.80, 0, 1.14, 0.05, 0.56, 0, F.col('strawIce'), 'cloth');
    F.box(-0.28, 0.82, 0.02, 0.38, 0.16, 0.34, 0.08, F.col('glassChalk'), 'glass');
    F.box(0.14, 0.82, -0.04, 0.32, 0.14, 0.30, -0.10, F.col('glassMist'), 'glass');
    F.lathe(0.44, 0.82, 0.06, [[0.08, 0], [0.10, 0.10], [0.07, 0.18], [0.0, 0.18]], 0, F.col('ceramicAsh'), 'ceramic', { nu: 12 });
    /* Propped heavy hinged lid flush to rear wall plane */
    F.box(0, 0.76, -0.37, 1.36, 0.28, 0.10, 0, wd, 'wood');
    F.box(0, 0.44, 0.405, 0.14, 0.16, 0.03, 0, F.col('brass'), 'metal');
  }
});

/* 7. voth_common_litter_rack */
FURN({
  key: 'voth_common_litter_rack', name: 'Bracketed walnut rack of litter-bearers\' poles',
  culture: 'voth', tier: 'common', type: 'rack', role: 'rack', setting: 'both',
  rooms: ['hall', 'store', 'barracks', 'antechamber', 'yard'], anchor: 'wall',
  clearance: { front: 0.65 }, materials: ['timber', 'metal', 'cloth'],
  w: 2.24, d: 0.56, h: 1.52, variants: 2,
  build: function (F) {
    const wd = F.col('timberWalnut'), br = F.col('brass');
    /* Floor sill & twin wall stanchions flush to z = -0.28 */
    F.box(0, 0, -0.14, 2.16, 0.08, 0.28, 0, wd, 'wood');
    for (const sx of [-0.82, 0.82]) {
      F.box(sx, 0.08, -0.22, 0.11, 1.42, 0.12, 0, wd, 'wood');
      for (const y of [0.46, 0.86, 1.26]) {
        F.box(sx, y, -0.04, 0.09, 0.07, 0.36, 0, F.col('timberTeak'), 'wood');
      }
    }
    /* Four long brass-ferruled walnut carrying poles & purple bearer slings */
    for (const [py, pz] of [[1.33, 0.02], [0.93, 0.02], [0.53, 0.02], [0.12, -0.06]]) {
      F.rod(-1.06, py, pz, 1.06, py, pz, 0.028, wd, 'wood');
      for (const ex of [-1.06, 1.06]) F.cyl(ex, py - 0.032, pz, 0.034, 0.065, 0, br, 'metal');
    }
    for (const sx of [-0.42, 0.42]) {
      F.tube([[sx - 0.12, 1.32, 0.05], [sx, 1.04, 0.14], [sx + 0.12, 1.32, 0.05]], 0.022, F.col('clothVothPurple'), 'cloth', { seg: 6 });
    }
  }
});

/* 8. voth_common_manacles */
FURN({
  key: 'voth_common_manacles', name: 'Basalt wall-anchor pier with iron manacles and chains',
  culture: 'voth', tier: 'common', type: 'rack', role: 'manacles', setting: 'indoor',
  rooms: ['cell', 'barracks', 'guard'], anchor: 'wall', hung: false,
  clearance: { front: 0.5 }, materials: ['stone', 'metal'],
  w: 1.08, d: 0.28, h: 1.58, variants: 2,
  build: function (F) {
    const st = F.col('stoneGraphite'), ir = F.col('ironDark');
    /* Floor shackle block & vertical basalt wall anchor flush to z = -0.14 */
    F.box(0, 0, -0.04, 0.96, 0.12, 0.20, 0, F.shade(st, -0.15), 'stone');
    F.box(0, 0.12, -0.09, 0.88, 1.44, 0.10, 0, st, 'stone');
    F.box(0, 1.34, -0.02, 0.98, 0.10, 0.08, 0, ir, 'metal');
    /* Twin hanging iron chains + forged wrist cuffs & floor ankle ring */
    for (const sx of [-0.32, 0.32]) {
      F.tube([[sx, 1.34, 0.03], [sx * 0.92, 0.96, 0.09], [sx * 0.88, 0.68, 0.07]], 0.016, ir, 'metal', { seg: 6 });
      F.lathe(sx * 0.88, 0.62, 0.07, [[0.058, 0], [0.058, 0.05], [0.042, 0.05]], 0, F.shade(ir, 0.18), 'metal', { nu: 12 });
    }
    F.tube([[-0.12, 0.12, 0.03], [0, 0.22, 0.08], [0.12, 0.12, 0.03]], 0.016, ir, 'metal', { seg: 6 });
  }
});

/* 9. voth_common_pit_grate */
FURN({
  key: 'voth_common_pit_grate', name: 'Oubliette basalt kerb and barred iron pit grate',
  culture: 'voth', tier: 'common', type: 'well', role: 'grate', setting: 'indoor',
  rooms: ['cell', 'guard', 'hall'], anchor: 'floor',
  clearance: { front: 0.6 }, materials: ['stone', 'obsidian', 'metal', 'bronze'],
  w: 1.84, d: 1.84, h: 0.42, variants: 2,
  build: function (F) {
    const st = F.col('stoneGraphite'), ir = F.col('ironDark'), pit = F.col('obsidian');
    /* Raised bevelled ashlar pit kerb around dark oubliette void */
    F.box(0, 0, 0, 1.82, 0.18, 1.82, 0, st, 'stone');
    F.box(0, 0.18, 0, 1.36, 0.03, 1.36, 0, pit, 'obsidian');
    for (const s of [-0.79, 0.79]) {
      F.box(0, 0.18, s, 1.80, 0.08, 0.22, 0, F.shade(st, 0.12), 'stone');
      F.box(s, 0.18, 0, 0.22, 0.08, 1.36, 0, F.shade(st, 0.12), 'stone');
    }
    /* Riveted 5x5 iron pit bars + hinged hatch ring & chain post */
    for (let i = -2; i <= 2; i++) {
      const p = i * 0.27;
      F.rod(-0.68, 0.22, p, 0.68, 0.22, p, 0.018, ir, 'metal');
      F.rod(p, 0.22, -0.68, p, 0.22, 0.68, 0.018, ir, 'metal');
    }
    F.tube([[-0.08, 0.25, 0.42], [0, 0.34, 0.48], [0.08, 0.25, 0.42]], 0.016, F.col('brass'), 'bronze', { seg: 8 });
    F.lathe(0.76, 0.26, 0.76, [[0.06, 0], [0.045, 0.12], [0.065, 0.15], [0.0, 0.16]], 0, ir, 'metal', { nu: 10 });
  }
});

/* 10. voth_common_spit */
FURN({
  key: 'voth_common_spit', name: 'Open ashlar roasting hearth and geared iron turnspit',
  culture: 'voth', tier: 'common', type: 'stove', role: 'hearth', job: 'butchery', setting: 'both',
  rooms: ['kitchen', 'tavern', 'hall', 'yard'], anchor: 'floor',
  clearance: { front: 0.9 }, materials: ['stone', 'metal', 'emissive', 'food', 'timber'],
  w: 1.92, d: 1.08, h: 1.24, variants: 2,
  build: function (F) {
    const st = F.col('stoneGraphite'), ir = F.col('ironDark'), br = F.col('brass');
    /* Ashlar hearth bed, glowing coal trough & brass fat-drip pan */
    F.box(0, 0, 0, 1.88, 0.20, 1.04, 0, st, 'stone');
    F.box(0, 0.20, -0.38, 1.84, 0.24, 0.22, 0, F.shade(st, 0.10), 'stone');
    F.box(0, 0.20, 0.02, 1.42, 0.06, 0.54, 0, F.col('coal'), 'glow');
    F.box(0, 0.26, 0.08, 0.96, 0.05, 0.34, 0, br, 'metal');
    /* Twin forged iron fire-dogs + geared turnspit skewer & roast haunch */
    for (const sx of [-0.76, 0.76]) {
      F.tube([[sx, 0.20, -0.24], [sx, 0.20, 0.32]], 0.024, ir, 'metal', { seg: 6 });
      F.tube([[sx, 0.20, 0.04], [sx, 0.96, 0.04], [sx * 1.04, 1.14, 0.10]], 0.024, ir, 'metal', { seg: 8 });
    }
    F.rod(-0.88, 0.82, 0.04, 0.90, 0.82, 0.04, 0.015, ir, 'metal');
    F.cyl(-0.82, 0.82, 0.04, 0.14, 0.025, Math.PI * 0.5, br, 'metal');
    F.rod(0.90, 0.82, 0.04, 0.90, 0.68, 0.22, 0.014, F.col('timberWalnut'), 'wood');
    F.ell(0, 0.82, 0.04, 0.36, 0.16, 0.18, 0, F.col('roastBrown'), 'food');
    F.lamp(0, 0.36, 0.10, 0.5, 4);
  }
});

/* --- 14 COURT PIECES (voth_court_*) --- */

/* 11. voth_court_armillary */
FURN({
  key: 'voth_court_armillary', name: 'Imperial gilt-bronze Ring-Sea and Wanderer armillary sphere',
  culture: 'voth', tier: 'court', type: 'monument', role: 'statue', job: 'scribing', setting: 'both',
  rooms: ['study', 'library', 'hall', 'court', 'shrine'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.4, right: 0.4 }, materials: ['obsidian', 'stone', 'gold', 'metal'],
  w: 1.28, d: 1.28, h: 2.08, variants: 2,
  build: function (F) {
    const obs = F.col('obsidian'), porph = F.col('porphyryDeep'), gilt = F.col('gilt');
    /* Octagonal obsidian & crimson-porphyry stepped plinth + 3 gilt scroll feet */
    F.frustum(0, 0, 0, 0.52, 0.46, 0.18, 0, obs, 'obsidian', 8);
    F.frustum(0, 0.18, 0, 0.40, 0.32, 0.52, 0, porph, 'stone', 8);
    F.lathe(0, 0.70, 0, [[0.34, 0], [0.16, 0.10], [0.09, 0.36], [0.14, 0.44]], 0, gilt, 'gold', { nu: 16 });
    const cy = 1.50;
    /* Horizontal azimuth ring + 3 nested tilted meridian/ecliptic rings */
    const addOrbitRing = (R, tiltX, tiltZ, th) => {
      const pts = [];
      for (let i = 0; i <= 24; i++) {
        const a = (i / 24) * F.TAU, x0 = Math.cos(a) * R, z0 = Math.sin(a) * R;
        const y1 = -z0 * Math.sin(tiltX), z1 = z0 * Math.cos(tiltX);
        const x2 = x0 * Math.cos(tiltZ) - y1 * Math.sin(tiltZ), y2 = x0 * Math.sin(tiltZ) + y1 * Math.cos(tiltZ);
        pts.push([x2, cy + y2, z1]);
      }
      F.tube(pts, th, gilt, 'gold', { seg: 8 });
    };
    addOrbitRing(0.56, 0, 0, 0.022);
    addOrbitRing(0.50, Math.PI * 0.5, 0, 0.020);
    addOrbitRing(0.44, 0.42, 0.28, 0.018);
    addOrbitRing(0.36, -0.48, -0.24, 0.015);
    /* Polar gnomon shaft & radiant central Sun-orb */
    F.rod(-0.34, cy - 0.42, -0.22, 0.34, cy + 0.42, 0.22, 0.012, F.col('pewter'), 'metal');
    F.ball(0, cy, 0, 0.085, gilt, 'gold');
  }
});

/* 12. voth_court_baldachin_bed */
FURN({
  key: 'voth_court_baldachin_bed', name: 'Four-poster gilt and obsidian state baldachin bed',
  culture: 'voth', tier: 'court', type: 'bed', role: 'bed', setting: 'indoor',
  rooms: ['bedroom'], anchor: 'wall',
  clearance: { front: 0.9, left: 0.6, right: 0.6 }, materials: ['obsidian', 'lacquer', 'gold', 'cloth'],
  w: 2.28, d: 2.56, h: 2.68, variants: 2,
  build: function (F) {
    const obs = F.col('obsidian'), lacq = F.col('lacquerBlack'), gilt = F.col('gilt'), purp = F.col('clothVothPurple');
    /* Stepped obsidian dais flush to z = -1.28 */
    F.box(0, 0, 0, 2.24, 0.20, 2.52, 0, obs, 'obsidian');
    F.box(0, 0.20, -0.02, 2.02, 0.32, 2.34, 0, lacq, 'lacquer');
    /* Stepped-fret gilt headboard flush to rear wall */
    F.box(0, 0.52, -1.16, 2.02, 1.08, 0.14, 0, lacq, 'lacquer');
    F.box(0, 1.60, -1.15, 1.56, 0.22, 0.16, 0, gilt, 'gold');
    F.beam(-0.22, 1.06, -1.07, 0.22, 1.50, -1.07, 0.32, 0.04, gilt, 'gold');
    /* Plush plum-silk mattress, gold coverlet & bolsters */
    F.pillow(0, 0.64, 0.04, 1.88, 0.24, 2.16, 0, purp, 'cloth', { side: 0.55, puff: 0.45 });
    F.pillow(0, 0.77, 0.36, 1.84, 0.08, 1.36, 0, F.col('clothGold'), 'cloth', { puff: 0.35 });
    F.bolster(-0.46, 0.84, -0.82, 0.78, 0.12, 0, F.col('clothAsh'), 'cloth');
    F.bolster(0.46, 0.84, -0.82, 0.78, 0.12, 0, F.col('clothAsh'), 'cloth');
    /* Four tall lathe-turned lacquer & gilt posts + full architectural tester baldachin */
    for (const sx of [-0.96, 0.96]) for (const sz of [-1.14, 1.12]) {
      F.lathe(sx, 0.20, sz, [
        [0.075, 0], [0.055, 0.35], [0.068, 0.95], [0.048, 1.75], [0.075, 2.12]
      ], 0, lacq, 'lacquer', { nu: 12 });
      F.cyl(sx, 1.12, sz, 0.072, 0.08, 0, gilt, 'gold');
      /* Tied-back corner plum silk curtains */
      F.tube([[sx, 2.30, sz], [sx * 0.96, 1.45, sz * 0.95], [sx, 0.55, sz]], 0.055, purp, 'cloth', { seg: 8 });
    }
    F.box(0, 2.32, -0.01, 2.14, 0.18, 2.42, 0, lacq, 'lacquer');
    F.box(0, 2.46, -0.01, 2.22, 0.08, 2.48, 0, gilt, 'gold');
    F.hipRoof(0, 2.54, -0.01, 2.08, 0.14, 2.36, 0, purp, 'cloth');
  }
});

/* 13. voth_court_bath_pool */
FURN({
  key: 'voth_court_bath_pool', name: 'Green-tile hammam plunge pool with marble steps',
  culture: 'voth', tier: 'court', type: 'vessel', role: 'bathtub', setting: 'indoor',
  rooms: ['bath', 'court'], anchor: 'floor',
  clearance: { front: 0.9, left: 0.5, right: 0.5 }, materials: ['ceramic', 'stone', 'glass', 'gold'],
  w: 2.48, d: 2.18, h: 0.68, variants: 2,
  build: function (F) {
    const grn = F.col('tileHammamGreen'), teal = F.col('tileHammamTeal'), mar = F.col('marbleAsh'), gilt = F.col('gilt');
    /* Emerald-tile kerb walls & pale marble coping around warm shimmering pool */
    F.box(0, 0, 0, 2.44, 0.12, 2.14, 0, teal, 'tile');
    for (const sz of [-0.94, 0.94]) {
      F.box(0, 0.12, sz, 2.44, 0.42, 0.26, 0, grn, 'tile');
      F.box(0, 0.54, sz, 2.48, 0.08, 0.30, 0, mar, 'stone');
    }
    for (const sx of [-1.09, 1.09]) {
      F.box(sx, 0.12, 0, 0.26, 0.42, 1.62, 0, grn, 'tile');
      F.box(sx, 0.54, 0, 0.30, 0.08, 1.62, 0, mar, 'stone');
    }
    /* Three submerged marble entry steps along +z inside + shimmering turquoise water */
    for (let s = 0; s < 3; s++) {
      F.box(0, 0.12 + s * 0.11, 0.36 + s * 0.16, 1.48, 0.11, 0.22, 0, F.shade(mar, -s * 0.04), 'stone');
    }
    F.box(0, 0.44, -0.06, 1.90, 0.04, 1.54, 0, F.col('waterHammam'), 'glass');
    for (const sx of [-1.09, 1.09]) for (const sz of [-0.94, 0.94]) {
      F.ball(sx, 0.65, sz, 0.045, gilt, 'gold');
    }
  }
});

/* 14. voth_court_bath_slab */
FURN({
  key: 'voth_court_bath_slab', name: 'Octagonal heated marble hammam slab (gobek tasi)',
  culture: 'voth', tier: 'court', type: 'bench', role: 'bench', setting: 'indoor',
  rooms: ['bath', 'antechamber'], anchor: 'floor',
  clearance: { front: 0.8, back: 0.6, left: 0.6, right: 0.6 }, materials: ['stone', 'ceramic', 'gold', 'cloth'],
  w: 2.16, d: 2.16, h: 0.64, variants: 2,
  build: function (F) {
    const mar = F.col('marbleAsh'), grn = F.col('tileHammamGreen'), gilt = F.col('gilt');
    /* Hypocaust emerald-tile octagonal base + gilt steam grilles + broad heated marble slab */
    F.frustum(0, 0, 0, 1.06, 1.02, 0.14, 0, F.col('marbleVein'), 'stone', 8);
    F.frustum(0, 0.14, 0, 0.98, 0.98, 0.30, 0, grn, 'tile', 8);
    for (let i = 0; i < 8; i++) {
      const a = i / 8 * F.TAU;
      F.box(Math.sin(a) * 0.93, 0.22, Math.cos(a) * 0.93, 0.28, 0.14, 0.04, a, gilt, 'gold');
    }
    F.frustum(0, 0.44, 0, 1.06, 1.04, 0.10, 0, mar, 'stone', 8);
    /* Two rolled plum-silk massage bolsters & gilt pouring bowl (tasa) */
    F.bolster(-0.38, 0.60, -0.44, 0.56, 0.075, 0.3, F.col('clothVothPurple'), 'cloth');
    F.bolster(0.38, 0.60, 0.44, 0.56, 0.075, -0.3, F.col('clothPlum'), 'cloth');
    F.lathe(0.08, 0.54, 0.0, [[0.06, 0], [0.11, 0.05], [0.095, 0.09], [0.0, 0.04]], 0, gilt, 'gold', { nu: 14 });
  }
});

/* 15. voth_court_judge_dais */
FURN({
  key: 'voth_court_judge_dais', name: 'Magistrate\'s obsidian dais and gilt judgment bench',
  culture: 'voth', tier: 'court', type: 'desk', role: 'desk', job: 'customs', setting: 'indoor',
  rooms: ['court', 'hall', 'audience', 'study'], anchor: 'wall',
  clearance: { front: 1.1 }, materials: ['obsidian', 'lacquer', 'gold', 'cloth', 'stone'],
  w: 2.68, d: 1.72, h: 1.88, variants: 2,
  build: function (F) {
    const obs = F.col('obsidian'), porph = F.col('porphyryDeep'), lacq = F.col('lacquerBlack'), gilt = F.col('gilt');
    /* Two-step obsidian & porphyry dais + law-reredos wall backdrop flush to z = -0.86 */
    F.box(0, 0, -0.02, 2.64, 0.18, 1.68, 0, obs, 'obsidian');
    F.box(0, 0.18, -0.10, 2.36, 0.18, 1.52, 0, porph, 'stone');
    F.box(0, 0.36, -0.79, 1.68, 1.38, 0.14, 0, lacq, 'lacquer');
    F.box(0, 1.74, -0.78, 1.76, 0.14, 0.16, 0, gilt, 'gold');
    /* High-backed judge's seat + imposing panelled front judgment bench */
    F.box(0, 0.36, -0.58, 0.88, 0.42, 0.44, 0, lacq, 'lacquer');
    F.pillow(0, 0.82, -0.52, 0.74, 0.12, 0.48, 0, F.col('clothVothPurple'), 'cloth', { puff: 0.5 });
    F.box(0, 0.36, 0.36, 2.16, 0.88, 0.58, 0, lacq, 'lacquer');
    F.box(0, 1.24, 0.36, 2.26, 0.08, 0.66, 0, gilt, 'gold');
    const cBg = F.css(obs), cGold = F.css(gilt), cInk = F.css(F.col('clothAsh'));
    F.decal(0, 0.50, 0.655, 1.68, 0.60, 0, 'voth_judge_dais_epig_' + F.variant, function (g, W, H) {
      vothFurn_paintScript(g, W, H, cBg, cGold, cInk, cGold, 2);
    }, 'gold');
    for (const sx of [-0.98, 0.98]) {
      F.lathe(sx, 1.32, 0.36, [[0.08, 0], [0.05, 0.14], [0.09, 0.24], [0.0, 0.28]], 0, gilt, 'gold', { nu: 12 });
    }
  }
});

/* 16. voth_court_lectern */
FURN({
  key: 'voth_court_lectern', name: 'Gilt-bronze Sun-wing and diamond reading lectern',
  culture: 'voth', tier: 'court', type: 'desk', role: 'desk', job: 'scribing', setting: 'indoor',
  rooms: ['library', 'study', 'shrine', 'hall', 'school', 'court'], anchor: 'floor',
  clearance: { front: 0.75 }, materials: ['obsidian', 'gold', 'lacquer', 'cloth'],
  w: 0.78, d: 0.72, h: 1.44, variants: 2,
  build: function (F) {
    const obs = F.col('obsidian'), gilt = F.col('gilt'), lacq = F.col('lacquerBlack');
    F.frustum(0, 0, 0, 0.32, 0.26, 0.12, 0, obs, 'obsidian', 8);
    for (let i = 0; i < 3; i++) {
      const a = i / 3 * F.TAU + Math.PI / 6;
      F.tube([[Math.sin(a) * 0.32, 0.04, Math.cos(a) * 0.32], [Math.sin(a) * 0.12, 0.28, Math.cos(a) * 0.12]], 0.028, gilt, 'gold', { seg: 8 });
    }
    F.lathe(0, 0.12, 0, [[0.14, 0], [0.055, 0.18], [0.048, 0.68], [0.085, 0.94], [0.055, 1.04]], 0, gilt, 'gold', { nu: 14 });
    /* Spread gilt solar wings cradling the sloped lacquer codex rest */
    for (const s of [-1, 1]) {
      F.tube([[0, 1.08, -0.02], [s * 0.26, 1.20, 0.0], [s * 0.36, 1.32, -0.04]], 0.022, gilt, 'gold', { seg: 8 });
    }
    F.beam(0, 1.14, 0.22, 0, 1.38, -0.18, 0.68, 0.04, lacq, 'lacquer');
    /* Open illuminated Vothic liturgical folio */
    const cParch = F.css(F.col('parchmentVoth')), cGold = F.css(gilt), cInk = F.css(F.col('inkVoth'));
    F.decal(0, 1.28, 0.16, 0.54, 0.14, 0, 'voth_lectern_folio_' + F.variant, function (g, W, H) {
      vothFurn_paintScript(g, W, H, cParch, cGold, cInk, cGold, 1);
    }, 'cloth');
  }
});

/* 17. voth_court_map_table */
FURN({
  key: 'voth_court_map_table', name: 'Obsidian and turquoise-inlaid Ring-Sea war-map table',
  culture: 'voth', tier: 'court', type: 'table', role: 'table', job: 'customs', setting: 'indoor',
  rooms: ['war_room', 'library', 'study', 'hall', 'court'], anchor: 'floor',
  clearance: { front: 0.9, back: 0.8, left: 0.6, right: 0.6 }, materials: ['obsidian', 'lacquer', 'gold', 'jade'],
  w: 2.44, d: 1.54, h: 0.96, variants: 2,
  build: function (F) {
    const obs = F.col('obsidian'), lacq = F.col('lacquerBlack'), gilt = F.col('gilt'), sea = F.col('tileHammamTeal');
    for (const sx of [-1.04, 1.04]) for (const sz of [-0.58, 0.58]) {
      F.lathe(sx, 0, sz, [[0.085, 0], [0.06, 0.18], [0.095, 0.44], [0.065, 0.76]], 0, obs, 'obsidian', { nu: 12 });
    }
    F.box(0, 0.18, 0, 2.12, 0.06, 1.20, 0, lacq, 'lacquer');
    F.box(0, 0.76, 0, 2.42, 0.12, 1.52, 0, lacq, 'lacquer');
    F.box(0, 0.85, 0, 2.44, 0.04, 1.54, 0, gilt, 'gold');
    /* Recessed Ring-Sea & Crater inlaid marquetry map decal + 3D fleet/legion pieces */
    F.box(0, 0.88, 0, 2.18, 0.015, 1.28, 0, sea, 'jade');
    const cSea = F.css(sea), cLand = F.css(obs), cPorph = F.css(F.col('porphyryWarm')),
      cGold = F.css(gilt), cInk = F.css(F.col('clothAsh'));
    F.decal(0, 0.896, 0.642, 1.86, 0.06, 0, 'voth_map_apron_' + F.variant, function (g, W, H) {
      vothFurn_paintScript(g, W, H, cLand, cGold, cInk, cGold, 1);
    }, 'gold');
    /* Sculpted Ring-Sea shoreline & central Throne volcano relief on tabletop */
    F.frustum(0.06, 0.895, -0.02, 0.24, 0.08, 0.045, 0.2, F.col('porphyryDeep'), 'obsidian', 8);
    for (const [mx, mz] of [[-0.64, 0.28], [-0.32, 0.40], [0.44, -0.26], [-0.52, -0.32]]) {
      F.cone(mx, 0.895, mz, 0.032, 0.06, 0, gilt, 'gold');
    }
    void vothFurn_paintRingSeaMap; void cSea; void cPorph;
  }
});

/* 18. voth_court_palanquin */
FURN({
  key: 'voth_court_palanquin', name: 'Parked gilt-and-purple state palanquin litter',
  culture: 'voth', tier: 'court', type: 'seating', role: 'throne', setting: 'both',
  rooms: ['hall', 'court', 'antechamber', 'yard'], anchor: 'floor',
  clearance: { front: 0.9, left: 0.7, right: 0.7 }, materials: ['lacquer', 'gold', 'cloth', 'obsidian'],
  w: 1.68, d: 3.16, h: 2.28, variants: 2,
  build: function (F) {
    const lacq = F.col('lacquerBlack'), gilt = F.col('gilt'), purp = F.col('clothVothPurple'), obs = F.col('obsidian');
    /* Four carved parking trestle blocks + twin 3.06 m carrying poles with gilt diamond spear-finials */
    for (const sx of [-0.66, 0.66]) {
      for (const sz of [-1.18, 1.18]) F.frustum(sx, 0, sz, 0.11, 0.07, 0.34, 0, obs, 'obsidian', 4);
      F.rod(sx, 0.36, -1.52, sx, 0.36, 1.52, 0.036, lacq, 'lacquer');
      for (const ez of [-1.52, 1.52]) F.ball(sx, 0.36, ez, 0.05, gilt, 'gold');
    }
    /* Enclosed octagonal-domed state cabin (0% chitin!) */
    F.box(0, 0.32, 0, 1.38, 0.14, 1.56, 0, lacq, 'lacquer');
    F.pillow(0, 0.56, -0.18, 1.14, 0.18, 0.96, 0, purp, 'cloth', { puff: 0.55 });
    for (const sx of [-0.62, 0.62]) for (const sz of [-0.70, 0.70]) {
      F.lathe(sx, 0.46, sz, [[0.048, 0], [0.036, 0.55], [0.052, 1.18]], 0, gilt, 'gold', { nu: 10 });
      F.tube([[sx, 1.62, sz], [sx * 1.04, 1.05, sz * 0.92], [sx, 0.48, sz]], 0.05, purp, 'cloth', { seg: 8 });
    }
    F.box(0, 0.46, -0.72, 1.28, 1.18, 0.06, 0, lacq, 'lacquer');
    F.box(0, 1.64, 0, 1.46, 0.10, 1.64, 0, gilt, 'gold');
    F.pyrRoof(0, 1.74, 0, 1.54, 0.40, 1.72, 0, purp, 'cloth');
    F.ball(0, 2.20, 0, 0.075, gilt, 'gold');
  }
});

/* 19. voth_court_staff_stand */
FURN({
  key: 'voth_court_staff_stand', name: 'Obsidian reliquary stand of the Golden Staff',
  culture: 'voth', tier: 'court', type: 'shrine', role: 'shrine', job: 'worship', setting: 'indoor',
  rooms: ['shrine', 'hall', 'court', 'audience'], anchor: 'floor',
  clearance: { front: 0.85 }, materials: ['obsidian', 'stone', 'gold', 'emissive'],
  w: 1.16, d: 0.88, h: 2.18, variants: 2,
  build: function (F) {
    const obs = F.col('obsidian'), porph = F.col('porphyryDeep'), gilt = F.col('gilt');
    F.box(0, 0, 0, 1.12, 0.16, 0.84, 0, obs, 'obsidian');
    F.box(0, 0.16, -0.04, 0.88, 0.44, 0.62, 0, porph, 'stone');
    const cBg = F.css(obs), cGold = F.css(gilt), cInk = F.css(F.col('clothAsh'));
    F.decal(0, 0.24, 0.275, 0.64, 0.26, 0, 'voth_staff_rel_epig', function (g, W, H) {
      vothFurn_paintScript(g, W, H, cBg, cGold, cInk, cGold, 1);
    }, 'gold');
    /* Twin curved gilt solar-horn cradle arms holding the vertical Golden Staff */
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.28, 0.60, 0], [sx * 0.36, 1.06, 0], [sx * 0.10, 1.38, 0]], 0.028, gilt, 'gold', { seg: 10 });
      F.lathe(sx * 0.34, 0.60, 0.18, [[0.06, 0], [0.04, 0.14], [0.07, 0.22]], 0, obs, 'obsidian', { nu: 10 });
      F.ball(sx * 0.34, 0.86, 0.18, 0.038, F.col('flame'), 'glow');
    }
    F.rod(0, 0.62, 0, 0, 1.88, 0, 0.022, gilt, 'gold');
    /* Radiant Sun-diamond crown head of the Golden Staff */
    F.tube((() => {
      const p = [];
      for (let i = 0; i <= 16; i++) { const a = i / 16 * F.TAU; p.push([Math.cos(a) * 0.16, 1.98 + Math.sin(a) * 0.16, 0]); }
      return p;
    })(), 0.018, gilt, 'gold', { seg: 8 });
    F.ball(0, 1.98, 0, 0.065, gilt, 'gold');
    F.lamp(0, 1.98, 0.12, 0.45, 4);
  }
});

/* 20. voth_court_strongbox */
FURN({
  key: 'voth_court_strongbox', name: 'Iron-bound gilt treasury coffer with three locks',
  culture: 'voth', tier: 'court', type: 'storage', role: 'strongbox', job: 'customs', setting: 'indoor',
  rooms: ['store', 'study', 'bedroom', 'hall', 'magazine'], anchor: 'wall',
  clearance: { front: 0.7 }, materials: ['lacquer', 'obsidian', 'metal', 'gold'],
  w: 1.26, d: 0.72, h: 0.86, variants: 2,
  build: function (F) {
    const lacq = F.col('lacquerBlack'), ir = F.col('ironDark'), gilt = F.col('gilt'), obs = F.col('obsidian');
    for (const sx of [-0.52, 0.52]) for (const sz of [-0.26, 0.26]) {
      F.frustum(sx, 0, sz, 0.08, 0.06, 0.10, 0, obs, 'obsidian', 4);
    }
    /* Heavy iron-strapped black-lacquer treasury coffer flush to z = -0.36 */
    F.box(0, 0.10, 0, 1.20, 0.56, 0.68, 0, lacq, 'lacquer');
    F.hipRoof(0, 0.66, 0, 1.24, 0.18, 0.70, 0, lacq, 'lacquer');
    for (const sx of [-0.50, -0.25, 0, 0.25, 0.50]) {
      F.box(sx, 0.09, 0, 0.055, 0.59, 0.71, 0, ir, 'metal');
    }
    /* Three distinct gilded treasury hasp-locks across the +z front face */
    for (const lx of [-0.36, 0, 0.36]) {
      F.box(lx, 0.40, 0.35, 0.12, 0.22, 0.035, 0, gilt, 'gold');
      F.ball(lx, 0.46, 0.37, 0.022, ir, 'metal');
    }
  }
});

/* 21. voth_court_sun_altar */
FURN({
  key: 'voth_court_sun_altar', name: 'Porphyry Altar of the Sun with gilt disc and fire-bowl',
  culture: 'voth', tier: 'court', type: 'altar', role: 'altar', job: 'worship', setting: 'both',
  rooms: ['shrine', 'hall', 'court', 'temple'], anchor: 'wall',
  clearance: { front: 1.1 }, materials: ['obsidian', 'stone', 'gold', 'emissive'],
  w: 1.96, d: 1.24, h: 2.24, variants: 2,
  build: function (F) {
    const obs = F.col('obsidian'), porph = F.col('porphyryDeep'), gilt = F.col('gilt');
    /* Stepped obsidian base, rear reredos stele & crimson porphyry altar block flush to z = -0.62 */
    F.box(0, 0, -0.01, 1.92, 0.18, 1.22, 0, obs, 'obsidian');
    F.box(0, 0.18, -0.55, 1.28, 1.88, 0.14, 0, obs, 'obsidian');
    F.box(0, 2.06, -0.54, 1.36, 0.14, 0.16, 0, gilt, 'gold');
    F.box(0, 0.18, -0.14, 1.64, 0.84, 0.84, 0, porph, 'stone');
    F.box(0, 1.02, -0.14, 1.74, 0.09, 0.90, 0, gilt, 'gold');
    const cBg = F.css(porph), cGold = F.css(gilt), cInk = F.css(F.col('clothAsh'));
    F.decal(0, 0.34, 0.285, 1.28, 0.50, 0, 'voth_sun_altar_epig_' + F.variant, function (g, W, H) {
      vothFurn_paintScript(g, W, H, cBg, cGold, cInk, cGold, 2);
    }, 'gold');
    /* Great gilt solar disc with 12 rays mounted in front of the reredos stele */
    F.box(0, 1.11, -0.40, 0.56, 0.24, 0.18, 0, obs, 'obsidian');
    F.ell(0, 1.66, -0.40, 0.40, 0.40, 0.05, 0, gilt, 'gold');
    for (let k = 0; k < 12; k++) {
      const a = k / 12 * F.TAU;
      F.rod(Math.cos(a) * 0.34, 1.66 + Math.sin(a) * 0.34, -0.38,
        Math.cos(a) * 0.52, 1.66 + Math.sin(a) * 0.52, -0.38, 0.016, gilt, 'gold');
    }
    /* Gilt fire-bowl standing before the porphyry block on the fore-step */
    F.lathe(0, 0.18, 0.38, [
      [0.14, 0], [0.07, 0.22], [0.20, 0.36], [0.22, 0.44], [0.0, 0.38]
    ], 0, gilt, 'gold', { nu: 16 });
    F.ell(0, 0.64, 0.38, 0.15, 0.06, 0.15, 0, F.col('flame'), 'glow');
    F.lamp(0, 0.78, 0.38, 0.65, 5);
  }
});

/* 22. voth_court_sun_throne */
FURN({
  key: 'voth_court_sun_throne', name: 'Throne of the Sun: octagonal gilt seat under baldachin and solar orb',
  culture: 'voth', tier: 'court', type: 'seating', role: 'throne', setting: 'indoor',
  rooms: ['audience', 'court', 'hall'], anchor: 'wall',
  clearance: { front: 1.3 }, materials: ['obsidian', 'stone', 'gold', 'lacquer', 'cloth'],
  w: 2.36, d: 2.16, h: 3.12, variants: 2,
  build: function (F) {
    const obs = F.col('obsidian'), porph = F.col('porphyryDeep'), gilt = F.col('gilt'), purp = F.col('clothVothPurple');
    /* Three-tier octagonal dais + imperial reredos wall panel flush to z = -1.08 */
    F.box(0, 0, 0, 2.32, 0.18, 2.16, 0, obs, 'obsidian');
    F.box(0, 0.18, -1.01, 1.56, 2.34, 0.14, 0, F.col('lacquerBlack'), 'lacquer');
    F.box(0, 0.26, -0.93, 1.38, 2.16, 0.04, 0, gilt, 'gold');
    F.frustum(0, 0.18, 0.0, 0.98, 0.92, 0.18, 0, porph, 'stone', 8);
    F.frustum(0, 0.36, -0.02, 0.78, 0.74, 0.16, 0, obs, 'obsidian', 8);
    /* Octagonal gilt throne seat, plum cushion & tall Sun-orb backplate */
    F.frustum(0, 0.52, -0.10, 0.52, 0.48, 0.44, 0, gilt, 'gold', 8);
    F.pillow(0, 0.99, -0.06, 0.74, 0.12, 0.66, 0, purp, 'cloth', { puff: 0.55 });
    for (const sx of [-0.42, 0.42]) F.box(sx, 0.96, -0.06, 0.10, 0.28, 0.66, 0, gilt, 'gold');
    F.box(0, 0.52, -0.52, 0.92, 1.56, 0.12, 0, F.col('lacquerBlack'), 'lacquer');
    F.box(0, 0.60, -0.45, 0.78, 1.42, 0.04, 0, gilt, 'gold');
    F.ball(0, 2.22, -0.46, 0.15, gilt, 'gold');
    /* Four slender gilt baldachin columns + octagonal canopy & crowning solar orb */
    for (const sx of [-0.82, 0.82]) for (const sz of [-0.78, 0.74]) {
      F.lathe(sx, 0.36, sz, [[0.075, 0], [0.052, 0.28], [0.048, 1.92], [0.08, 2.12]], 0, gilt, 'gold', { nu: 12 });
    }
    F.frustum(0, 2.48, 0.0, 0.98, 0.92, 0.16, 0, gilt, 'gold', 8);
    F.frustum(0, 2.64, 0.0, 0.92, 0.22, 0.34, 0, purp, 'cloth', 8);
    F.ball(0, 3.04, 0.0, 0.08, gilt, 'gold');
  }
});

/* 23. voth_court_trophy_stand */
FURN({
  key: 'voth_court_trophy_stand', name: 'Imperial trophy stand of captured arms and banner',
  culture: 'voth', tier: 'court', type: 'monument', role: 'rack', setting: 'both',
  rooms: ['hall', 'court', 'barracks', 'armoury', 'antechamber'], anchor: 'floor',
  clearance: { front: 0.7 }, materials: ['obsidian', 'lacquer', 'metal', 'gold', 'cloth'],
  w: 1.18, d: 0.84, h: 2.42, variants: 2,
  build: function (F) {
    const obs = F.col('obsidian'), lacq = F.col('lacquerBlack'), gilt = F.col('gilt'), st = F.col('steel');
    F.box(0, 0, 0, 0.86, 0.18, 0.76, 0, obs, 'obsidian');
    F.frustum(0, 0.18, 0, 0.32, 0.24, 0.24, 0, obs, 'obsidian', 4);
    F.rod(0, 0.42, 0, 0, 2.28, 0, 0.036, lacq, 'lacquer');
    F.beam(-0.52, 1.78, 0, 0.52, 1.78, 0, 0.06, 0.06, lacq, 'lacquer');
    /* Captured city banner hung below Vothic gilt diamond crown */
    F.box(0, 0.78, -0.04, 0.68, 0.98, 0.03, 0, F.col(F.variant ? 'clothTeal' : 'clothCrimson'), 'cloth');
    /* Crossed captured spears, dented round shield & plumed helm */
    F.rod(-0.48, 0.52, 0.06, 0.48, 2.08, 0.06, 0.015, st, 'metal');
    F.rod(0.48, 0.52, 0.08, -0.48, 2.08, 0.08, 0.015, st, 'metal');
    F.ell(0, 1.36, 0.12, 0.28, 0.28, 0.05, 0, st, 'metal');
    F.ball(0, 1.36, 0.17, 0.055, F.col('brass'), 'metal');
    F.ell(0, 1.98, 0.08, 0.11, 0.13, 0.12, 0, st, 'metal');
    /* Victorious gilt Voth diamond finial at apex */
    F.beam(-0.08, 2.28, 0, 0.08, 2.40, 0, 0.12, 0.03, gilt, 'gold');
  }
});

/* 24. voth_court_wall_fountain */
FURN({
  key: 'voth_court_wall_fountain', name: 'Gilt wall fountain with green-tile hammam basin',
  culture: 'voth', tier: 'court', type: 'fountain', role: 'toilet', setting: 'both',
  rooms: ['bath', 'court', 'hall', 'antechamber', 'foyer', 'garden'], anchor: 'wall',
  clearance: { front: 0.85 }, materials: ['obsidian', 'ceramic', 'stone', 'gold', 'glass'],
  w: 1.38, d: 0.98, h: 1.92, variants: 2,
  build: function (F) {
    const obs = F.col('obsidian'), grn = F.col('tileHammamGreen'), mar = F.col('marbleAsh'), gilt = F.col('gilt');
    /* Tall emerald-tile & obsidian wall backplate flush to z = -0.49 */
    F.box(0, 0, -0.40, 1.32, 1.74, 0.18, 0, obs, 'obsidian');
    F.box(0, 0.14, -0.32, 1.12, 1.48, 0.08, 0, grn, 'tile');
    F.box(0, 1.74, -0.39, 1.36, 0.12, 0.20, 0, gilt, 'gold');
    F.box(0, 1.86, -0.39, 0.96, 0.06, 0.20, 0, gilt, 'gold');
    /* Embossed gilt solar-mask spout & arcing water stream */
    F.ell(0, 1.24, -0.26, 0.16, 0.18, 0.06, 0, gilt, 'gold');
    F.tube([[0, 1.18, -0.20], [0, 1.14, -0.02], [0, 0.72, 0.04]], 0.020, F.col('waterHammam'), 'glass', { seg: 8 });
    /* Pedestal & green-glazed tile / marble basin */
    F.lathe(0, 0, 0.02, [
      [0.26, 0], [0.20, 0.14], [0.16, 0.44], [0.43, 0.62], [0.45, 0.76], [0.38, 0.76], [0.34, 0.62], [0.0, 0.60]
    ], 0, grn, 'tile', { nu: 16 });
    F.lathe(0, 0.74, 0.02, [[0.46, 0], [0.46, 0.04], [0.38, 0.04]], 0, mar, 'stone', { nu: 16 });
    F.cyl(0, 0.68, 0.02, 0.36, 0.03, 0, F.col('waterHammam'), 'glass');
  }
});

/* --- 2 SHIM & VOTH TRADE PIECES (voth_trade_*) --- */

/* 25. voth_trade_blitrit_vat */
FURN({
  key: 'voth_trade_blitrit_vat', name: 'Shim chinampa stone-and-copper Blitrit purple dye vat',
  culture: 'voth', tier: 'common', type: 'workstation', role: 'vat', job: 'dyeing', setting: 'both',
  rooms: ['workshop', 'store', 'yard'], anchor: 'floor',
  clearance: { front: 0.85, left: 0.5, right: 0.5 }, materials: ['stone', 'metal', 'timber', 'cloth'],
  w: 1.56, d: 1.56, h: 1.62, variants: 2,
  build: function (F) {
    const st = F.col('stoneGraphite'), cop = F.col('copper'), wd = F.col('timberWalnut'),
      blit = F.col('clothBlitritDeep'), blitHi = F.col('clothBlitritBright');
    /* Bunded basalt & copper steeping vat + rich violet-purple Blitrit dye bath (0% chitin!) */
    F.lathe(0, 0, 0, [
      [0.74, 0.0], [0.76, 0.68], [0.78, 0.78], [0.66, 0.78], [0.64, 0.64], [0.0, 0.64]
    ], 0, st, 'stone', { nu: 20 });
    F.lathe(0, 0.74, 0, [[0.785, 0], [0.785, 0.055], [0.65, 0.055]], 0, cop, 'metal', { nu: 20 });
    F.cyl(0, 0.68, 0, 0.64, 0.04, 0, blit, 'cloth');
    /* Overhead mortised walnut wringing gallows + dripping purple skeins & stirring paddle */
    for (const sx of [-0.68, 0.68]) {
      F.box(sx, 0.78, 0, 0.10, 0.80, 0.12, 0, wd, 'wood');
    }
    F.rod(-0.74, 1.52, 0, 0.74, 1.52, 0, 0.032, wd, 'wood');
    for (const sx of [-0.30, 0.0, 0.30]) {
      F.tube([[sx, 1.52, 0], [sx + 0.04, 1.12, 0.05], [sx, 0.72, 0]], 0.055, sx === 0 ? blitHi : blit, 'cloth', { seg: 8 });
    }
    F.rod(0.24, 0.70, 0.18, 0.56, 1.38, 0.42, 0.020, F.col('timberTeak'), 'wood');
  }
});

/* 26. voth_trade_reed_press */
FURN({
  key: 'voth_trade_reed_press', name: 'Lake-plain walnut screw press for sedge-reed paper and oil',
  culture: 'voth', tier: 'common', type: 'workstation', role: 'press', job: 'milling', setting: 'both',
  rooms: ['workshop', 'store', 'study', 'yard'], anchor: 'floor',
  clearance: { front: 0.9 }, materials: ['stone', 'timber', 'reed', 'metal', 'ceramic'],
  w: 1.48, d: 0.96, h: 1.84, variants: 2,
  build: function (F) {
    const st = F.col('stoneGraphite'), wd = F.col('timberWalnut'), tk = F.col('timberTeak'), br = F.col('brass');
    for (const sx of [-0.54, 0.54]) {
      F.box(sx, 0, 0, 0.24, 0.16, 0.82, 0, st, 'stone');
      F.box(sx, 0.16, 0, 0.14, 1.54, 0.18, 0, wd, 'wood');
    }
    F.box(0, 0.42, 0, 1.24, 0.14, 0.74, 0, wd, 'wood');
    F.box(0, 1.56, 0, 1.36, 0.18, 0.26, 0, wd, 'wood');
    /* Wet couched sedge-reed paper post + walnut platen + central turned screw & front lever */
    for (let i = 0; i < 5; i++) {
      F.box(0, 0.56 + i * 0.055, 0, 0.68, 0.04, 0.54, (i % 2) * 0.03, F.col(i % 2 ? 'clothSand' : 'clothLinen'), 'reed');
    }
    F.box(0, 0.84, 0, 0.74, 0.10, 0.58, 0, tk, 'wood');
    F.lathe(0, 0.94, 0, [[0.065, 0], [0.055, 0.86], [0.075, 0.90]], 0, tk, 'wood', { nu: 12, flute: { n: 6, amp: 0.12 } });
    F.rod(-0.42, 1.12, 0.04, 0.42, 1.12, 0.36, 0.024, tk, 'wood');
    F.cyl(0.42, 1.10, 0.36, 0.035, 0.05, 0, br, 'metal');
    /* Brass drain spout & ash-glazed catch jar */
    F.rod(0, 0.46, 0.36, 0, 0.42, 0.46, 0.020, br, 'metal');
    F.lathe(0, 0, 0.36, [[0.09, 0], [0.14, 0.16], [0.10, 0.32], [0.0, 0.32]], 0, F.col('ceramicAsh'), 'ceramic', { nu: 12 });
  }
});
