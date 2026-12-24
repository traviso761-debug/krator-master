/* ======================================================================
   Xanadu furniture: common and court tiers.
   Influences: Mughal, Yuan dynasty, Tibetan. Rosewood on cabriole legs with
   lozenge inlay, celadon and turquoise tile, lattice (jali) screens, saffron
   and maroon silks with gold bands; the middle class is rich enough for a
   little gold, the court is lacquer and gold throughout. Colours follow the
   Xanadu pack (core/sockets/80-cultures.js: saffron #e89a2a, maroon #7a1a24,
   gold #d8a838, turquoise #1f9aa8).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('xanadu', { name: 'Xanadu', pack: 'xanadu', influences: 'Mughal; Yuan dynasty; Tibetan',
  materials: 'rosewood, celadon, turquoise tile, brass and a little gold; court: red lacquer, gold, jade, marble',
  palette: {
    timberRose: 0x8a4a3a, timberRoseDark: 0x5a2e24, timberRoseLight: 0xa86a52, lacquerRed: 0x9a2020, lacquerBlack: 0x1e1a1a,
    clothSaffron: 0xe89a2a, clothMaroon: 0x7a1a24, clothGoldBand: 0xd8a838, clothTurquoise: 0x1f9aa8, clothIvory: 0xe8dcc0, clothJade: 0x2f8a6a,
    gold: 0xd4af37, goldDark: 0xb08a2a, brass: 0xb08432, jade: 0x3a8a6a, turquoiseStone: 0x2c9aa8, marbleWhite: 0xe8e4dc,
    clayCeladon: 0x9ab8a0, stoneSlate: 0x5a5e62, iron: 0x3a3630, flame: 0xffc861, ember: 0xd9762c, glassSaffron: 0xf0b050,
    /* the Order's house at Longsong (settlements/longsong FURNITURE.md, 2026-10-19): the skylight columns' paint, the chortens'
       lime, the glass of the relic cases, the archive's paper and ink, the map table's crater, the planters, the lead */
    columnRed: 0x9a2a1e, columnBlue: 0x2e5a9c, limeWhite: 0xf0ece0, glassClear: 0xc8dce0, paper: 0xe8dcb8, ink: 0x22201c,
    mapWater: 0x3e6e80, mapLand: 0x6a8a5a, mapOchre: 0xa08050, leaf: 0x4a7a3a, leafDark: 0x2e5a2a, soil: 0x4a3a2a,
    butter: 0xffd890, lead: 0x6a6e72, granite: 0x8a8680, specimen: 0xd8d0b0, bronzeOld: 0x7a6a3a,
    /* the grounds' and the depths' pieces (2026-10-20): the bath's and the fountain's water, the furnace's brick and soot, the seals' wax */
    water: 0x3a6672, brick: 0x8a4a36, soot: 0x2a2624, wax: 0x9a1a1a,
    /* Erewhon's citadel (2026-11-16): the court of Kubla Khan's pieces and the painted stand-ins of its hangings */
    lapis: 0x26449a, peacock: 0x1a6e8a, peacockGreen: 0x2a7a4a, emerald: 0x1e7a52, ruby: 0xa01a2a, pearl: 0xf0ece4,
    ice: 0xd8eef4, iceDeep: 0x8cc4d8, nightBlue: 0x1a2444, silkRose: 0xc85a6a, silkCream: 0xf2e6c8, cypress: 0x2a4a2a,
    marbleVein: 0xcfc8bc, brocade: 0xb88a2c, violet: 0x5a3a6a, umber: 0xa8724e,
    /* the Order of the Beacon's house (settlements/beacon FURNITURE.md, 2026-11-23): the Ancients' white metal, slate panels */
    ancientWhite: 0xd9dde0, slatePanel: 0x3e4246,
    /* Azure Dream, Theodiga, House of the Tempest, Iridescent Order & Viridian Thought (Wave 4, 2026-11-29) */
    azureBlue: 0x26549c, azureDeep: 0x182b5a, azureGlass: 0x3b74d8, tulReed: 0xc8b278, moonglass: 0xdfe9ee,
    viridianGreen: 0x3f7a44, viridianBand: 0x1f3f24, teaLiquor: 0x6ea85c, copperWarm: 0xb56838,
    fishSilver: 0xb6bcc2, netCord: 0x424a3e, honeyGold: 0xe29b24, milkCream: 0xf6f2e6,
    violetStorm: 0x64387a, hornDark: 0x2e2824, sinewTan: 0xc4a476, crucibleClay: 0x7e6e60,
    yakFelt: 0x342c28, sinterCream: 0xede6d6, sulfurYellow: 0xdfb828, basaltSlate: 0x444246,
    juniperTally: 0x9e744a, crudeAmber: 0x7c461c,
    /* the caravan stable (2026-12-05): the glyptodonts' hay and bedding */
    hay: 0xcbae5c, hayDark: 0x9c8446,
    /* the guild and merchant-house pieces and the Prismatic Orders' (settlements/xanadu/GUILDS-FITS-PROPS-SCOPE.md 4 and 8,
       2026-12-07): leather, saffron threads, raw latex and poppy pods, mosquito gauze, raw lacquer, felt pads, dun wool */
    leatherTan: 0x8a5a33, saffronThread: 0xb8321b, latexDark: 0x3e2617, linenGauze: 0xeeeadd, lacquerAmber: 0x9a5419,
    felt: 0x5e4a3d, woolDun: 0xa08a6b, poppyPod: 0x9c8861,
    /* the Rift war (RIFT-WAR-PROPS-SCOPE.md 3.4, 2026-12-07): taken Lizardman bronze and a Bulwark's horn */
    bronzeVerdigris: 0x3d826c, hornGrey: 0x6e665c,
    /* gold, from the lode to the leaf (GOLD-PROPS-SCOPE.md, 2026-12-07): Kold-Lod's mule-packed poplar, yak hide, dung cakes,
       quartz and country rock, the tally board's slate and chalk, tallow, the mill's raw fleece, the assay's bone ash and
       charcoal, the Mint's blue velvet, goldbeater's skin */
    timberMine: 0x75624a, timberMineDark: 0x4c3e30, yakHide: 0x4a382a, dungCake: 0x5b4a36, oreQuartz: 0xc8c0ae, oreGrey: 0x6d665c,
    slateBoard: 0x2e3234, chalk: 0xe8e4da, tallow: 0xe2d6ac, fleeceRaw: 0xd9ccaa, fleeceMuddy: 0xa8987a, boneAsh: 0xe4ded0,
    charcoal: 0x201e1c, velvetBlue: 0x1e2a5a, skinVellum: 0xd8c8a4
  } });
/* END PALETTE */
const XAN_COMMON = {
  emblem: { field: 'clothSaffron', edge: 'clothMaroon', band: 'clothGoldBand', ink: 'clothMaroon', ink2: 'clothGoldBand' },
  wood: 'timberRose', woodDark: 'timberRoseDark', woodLight: 'timberRoseLight', woodFam: 'wood',
  cloth: ['clothSaffron', 'clothMaroon', 'clothTurquoise', 'clothIvory'], clothFam: 'cloth',
  accent: 'goldDark', accentFam: 'gold', metal: 'brass', metalFam: 'metal',
  clay: 'clayCeladon', clayFam: 'ceramic', stone: 'stoneSlate', stoneFam: 'stone', rope: 'clothGoldBand', tile: 'turquoiseStone',
  flame: 'flame', ember: 'ember', lampCol: 'glassSaffron',
  legs: 'cabriole', motif: 'lozenge', bedBase: 'plank', seat: 'cushion', finial: 'knob',
  hearth: 'tile', fire: 'bowl', lamp: 'lantern', rug: 'knotted', screen: 'lattice', store: 'jars',
  shelfFill: 'books', rack: 'cloaks', art: 'panel', art2: 'plate', statue: 'vase', tapestry: 'wheel',
  canopy: true, board: 'panel'
};
const XAN_COURT = Object.assign({}, XAN_COMMON, {
  wood: 'lacquerRed', woodDark: 'lacquerBlack', woodLight: 'timberRoseLight', woodFam: 'lacquer',
  cloth: ['clothSaffron', 'clothMaroon', 'clothGoldBand', 'clothJade'],
  accent: 'gold', accentFam: 'gold', stone: 'marbleWhite', stoneFam: 'stone', clay: 'jade', clayFam: 'jade',
  motif: 'lozenge', finial: 'point', statue: 'guardian', screen: 'carved', art: 'panel', art2: 'mosaic'
});
FK.set({ culture: 'xanadu', tier: 'common', S: XAN_COMMON, names: {
  bed: 'Rosewood bed', bench: 'Rosewood bench', chair: 'Cabriole chair', stool: 'Rosewood stool', table: 'Rosewood table',
  low_table: 'Low rosewood table', desk: 'Scholar\'s desk', chest: 'Gold-cornered chest', bookcase: 'Scholar\'s bookcase', wall_shelves: 'Celadon shelves',
  store: 'Celadon jars', hearth: 'Turquoise-tiled stove', fire: 'Brass fire-bowl', lamp: 'Saffron lantern on a stand', candle: 'Butter lamp',
  hanging: 'Hanging saffron lantern', rug: 'Knotted rug', screen: 'Jali screen', counter: 'Shop counter', workbench: 'Workbench',
  loom: 'Loom', rack: 'Robe pegs', ladder: 'Ladder', board: 'Lesson board', art: 'Painted panel', bowl: 'Celadon bowl',
  jug: 'Celadon jug and cups', books: 'Bound books' } });
FK.set({ culture: 'xanadu', tier: 'court', S: XAN_COURT, names: {
  bed: 'Canopied lacquer bed', throne: 'Sultan\'s throne', divan: 'Audience divan', table: 'Lacquer banquet table', low_table: 'Gold tray table',
  desk: 'Vizier\'s lacquer desk', cabinet: 'Gold-inlaid lacquer cabinet', bookcase: 'Great bookcase', hearth: 'Marble hearth', fire: 'Gold fire-bowl',
  lamp: 'Gold lantern on a stand', candelabra: 'Gold candelabra', hanging: 'Hanging gold lantern', carpet: 'Great knotted carpet', screen: 'Carved lacquer screen',
  tapestry: 'Wheel hanging', art: 'Lacquer panel', statue: 'Guardian lion', jug: 'Gold ewer and cups', bowl: 'Jade bowl' } });

FURN({
  key: 'xanadu_common_prayer_wheels', name: 'Row of prayer wheels', culture: 'xanadu', tier: 'common', type: 'shrine', setting: 'both',
  rooms: ['shrine', 'hall', 'antechamber', 'street', 'temple'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'lacquer', 'metal', 'gold', 'cloth'],
  w: 1.8, d: 0.4, h: 1.3, variants: 1,
  build: function (F) {
    const wood = F.col('timberRoseDark'), lac = F.col('lacquerRed'), brass = F.col('brass'), gd = F.col('gold');
    /* moulded rosewood plinth, vermilion back-board & bracketed cornice contacting z = -d/2 */
    F.box(0, 0, -0.02, 1.78, 0.11, 0.34, 0, wood, 'wood');
    F.box(0, 0.11, -0.17, 1.74, 1.04, 0.05, 0, lac, 'lacquer');
    for (const sx of [-0.85, 0.85]) {
      F.lathe(sx, 0.11, -0.02, [[0.042, 0], [0.032, 0.14], [0.034, 0.90], [0.046, 1.04]], 0, wood, 'wood', { nu: 12 });
    }
    F.box(0, 1.15, -0.01, 1.80, 0.08, 0.36, 0, wood, 'wood');
    F.hipRoof(0, 1.23, -0.01, 1.78, 0.07, 0.38, 0, gd, 'gold');
    for (let b = 0; b < 6; b++) {
      F.box(-0.75 + b * 0.30, 1.11, 0.14, 0.06, 0.05, 0.07, 0, lac, 'lacquer');
    }
    F.decal(0, 0.24, -0.14, 1.56, 0.78, 0, 'xanadu_prayer_wheel_back', function (g, W, H) {
      xwFramePaint(g, W, H, F.css(gd), F.css(F.col('clothSaffron')), F.css(lac));
      for (let k = 0; k < 5; k++) xwWheel8(g, W * (0.1 + k * 0.2), H * 0.5, H * 0.22, F.css(gd), 2.2);
    }, 'cloth');
    /* five embossed brass & gilt lotus-collared prayer cylinders with governor weights */
    for (let i = 0; i < 5; i++) {
      const x = -0.68 + i * 0.34;
      F.cyl(x, 0.11, 0.01, 0.013, 1.04, 0, F.col('iron'), 'metal');
      F.lathe(x, 0.34, 0.01, [
        [0.08, 0], [0.132, 0.05], [0.126, 0.12], [0.134, 0.28], [0.126, 0.44], [0.132, 0.51], [0.075, 0.56]
      ], 0, brass, 'metal', { nu: 18, lobes: { n: 12, amp: 0.02 } });
      for (const gy of [0.47, 0.62, 0.77]) {
        xwRing(F, x, gy, 0.01, 0.134, 0.010, XW_X, XW_Z, gd, 'gold', 16, 6);
      }
      /* curved chain link & teardrop governor weight */
      const ka = 0.4 + i * 0.9, kx = x + Math.cos(ka) * 0.145, kz = 0.01 + Math.sin(ka) * 0.145;
      F.rod(x + Math.cos(ka) * 0.12, 0.56, 0.01 + Math.sin(ka) * 0.12, kx, 0.44, kz, 0.005, gd, 'gold');
      F.lathe(kx, 0.38, kz, [[0.018, 0], [0.024, 0.03], [0.008, 0.06]], 0, gd, 'gold', { nu: 10 });
    }
  }
});
FURN({
  key: 'xanadu_court_incense_burner', name: 'Gold incense burner', culture: 'xanadu', tier: 'court', type: 'vessel', setting: 'indoor',
  rooms: ['hall', 'court', 'shrine', 'bedroom'], anchor: 'surface', clearance: {},
  materials: ['gold', 'emissive', 'lacquer'],
  w: 0.3, d: 0.3, h: 0.4, variants: 1,
  build: function (F) {
    const gold = F.col('gold');
    for (let i = 0; i < 3; i++) { const a = i * F.TAU / 3; F.beam(Math.cos(a) * 0.1, 0, Math.sin(a) * 0.1, Math.cos(a) * 0.06, 0.08, Math.sin(a) * 0.06, 0.02, 0.02, gold, 'gold'); }
    F.frustum(0, 0.08, 0, 0.08, 0.14, 0.12, 0, gold, 'gold', 12);
    F.cyl(0, 0.2, 0, 0.145, 0.02, 0, F.shade(gold, -0.1), 'gold');
    F.dome(0, 0.22, 0, 0.13, 0.12, 0, F.shade(gold, 0.1), 'gold');
    for (let i = 0; i < 6; i++) { const a = i * F.TAU / 6; F.ball(Math.cos(a) * 0.09, 0.3, Math.sin(a) * 0.09, 0.015, F.col('lacquerBlack'), 'lacquer'); }
    F.ball(0, 0.36, 0, 0.03, F.col('ember'), 'glow');
    F.cyl(0, 0.34, 0, 0.012, 0.06, 0, F.shade(gold, 0.15), 'gold');
  }
});

/* training furniture (FK.ROLES.training, 2026-10): a melee and a ranged practice piece in this culture's style sheet, keyed xanadu_training_<role> */
FK.set({ culture: 'xanadu', tier: 'common', roles: 'training', prefix: 'xanadu_training_', S: XAN_COMMON, names: {
  training_dummy: 'Gilt practice post', archery_butt: 'Silk-ringed archery target' } });

/* trades and households (FK.ROLES.trade, the 2026-10-19 trades audit) in this culture's style sheet, keyed xanadu_trade_<role> */
FK.set({ culture: 'xanadu', tier: 'common', roles: 'trade', prefix: 'xanadu_trade_', S: XAN_COMMON, names: {
  forge: 'Gilded-hood forge', anvil: 'Anvil on a stone block', trough: 'Carved watering trough', stall: 'Horse stall', hayrack: 'Fodder rack', display: 'Silk-draped display steps', armour_stand: 'Lacquered armour on a stand', weapon_rack: 'Halberd and bow rack', vat: 'Dye vat', still: 'Rice-wine still', bin: 'Grain bins', larder: 'Lacquered larder', bunk: 'Soldier\'s bunk', locker: 'Lacquered locker', lathe: 'Foot-treadle lathe', press: 'Tea and oil press', kiln: 'Porcelain kiln', grindstone: 'Grindstone', altar: 'Household shrine altar', barrel: 'Wine cask cradle' } });
/* the works (FK.ROLES.works): baking, butchery, healing, scribing, shipwrighting, quarrying, customs and dairy pieces, keyed xanadu_works_<role>; skipped here: hull_stocks */
FK.set({ culture: 'xanadu', tier: 'common', roles: 'works', prefix: 'xanadu_works_', S: XAN_COMMON, skip: ['hull_stocks'], names: {
  bread_oven: 'Brick bread oven', butcher_block: 'Butcher\'s block', meat_rack: 'Hanging duck and ham rack', herb_bench: 'Physician\'s herb bench', sickbed: 'Physician\'s sickbed', scribe_desk: 'Scholar\'s writing desk', hull_stocks: 'Barge on its stocks', quarry_block: 'Stonecutter\'s bench', weigh_scale: 'Customs weigh-beam', tally_board: 'Abacus and tally board', churn: 'Butter churn', cheese_press: 'Cheese press' } });

/* ======================================================================
   The Order's house at Longsong (settlements/longsong FURNITURE.md, "Pieces the catalog lacks"; 2026-10-19).
   The Tibetan sacred set the Xanadu sheets lacked: the Assembly Hall's skylight columns and meditation rows, the
   founders' chortens and the altar, the archive's scroll racks, card cabinets and relic cases, the clocks and the
   astronomers' rings, the map table, the debating dais, the great tea copper, the butter-lamp racks, the planters.
   ====================================================================== */
FURN({
  key: 'xanadu_common_skylight_column', name: 'Skylight column', culture: 'xanadu', tier: 'common', type: 'monument', setting: 'indoor',
  rooms: ['assembly', 'hall', 'shrine'], anchor: 'floor', clearance: {},
  materials: ['stone', 'lacquer', 'gold', 'cloth'],
  w: 1.3, d: 1.3, h: 9, variants: 1,
  build: function (F) {
    /* a granite foot, the red lacquered shaft (octagonal) wrapped in a saffron banner at its head, the painted bracket
       capital (blue and gold) carrying the lantern well's beam */
    F.box(0, 0, 0, 1.1, 0.35, 1.1, 0, F.col('granite'), 'stone');
    F.cyl(0, 0.35, 0, 0.36, 7.4, 0, F.col('columnRed'), 'lacquer');
    for (const y of [0.35, 7.45]) F.cyl(0, y, 0, 0.4, 0.12, 0, F.col('gold'), 'gold');
    F.cyl(0, 5.9, 0, 0.42, 1.4, 0, F.col('clothSaffron'), 'cloth');
    F.cyl(0, 6.3, 0, 0.43, 0.14, 0, F.col('clothMaroon'), 'cloth');
    F.box(0, 7.57, 0, 0.9, 0.5, 0.9, 0, F.col('columnBlue'), 'lacquer');
    F.box(0, 8.07, 0, 1.3, 0.38, 0.5, 0, F.col('columnRed'), 'lacquer');
    F.box(0, 8.07, 0, 0.5, 0.38, 1.3, 0, F.col('columnRed'), 'lacquer');
    F.box(0, 8.45, 0, 1.3, 0.55, 1.3, 0, F.col('goldDark'), 'gold');
  }
});
FURN({
  key: 'xanadu_common_meditation_cushion', name: 'Row of meditation cushions', culture: 'xanadu', tier: 'common', type: 'seating', setting: 'indoor',
  rooms: ['assembly', 'shrine', 'hall', 'stillness'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['timber', 'cloth'],
  w: 3.2, d: 0.9, h: 0.5, variants: 3, variantDims: [{ w: 3.2, d: 0.9, h: 0.5 }, { w: 3.2, d: 0.9, h: 0.5 }, { w: 0.9, d: 0.9, h: 0.3 }],
  build: function (F) {
    /* a low wooden platform under a maroon felt, four square cushions on it; variant 1 has a low reading table in front;
       variant 2 is one cushion on its own square of felt (the Hall of Stillness) */
    if (F.variant === 2) { F.box(0, 0, 0, 0.9, 0.04, 0.9, 0, F.col('clothMaroon'), 'cloth');
      F.pillow(0, 0.14, 0, 0.66, 0.2, 0.66, 0, F.col('clothSaffron'), 'cloth', { side: 0.4, puff: 0.7, round: 3, pinch: 0.04 }); return; }
    F.box(0, 0, 0, 3.2, 0.16, 0.9, 0, F.col('timberRoseDark'), 'wood');
    F.box(0, 0.16, 0, 3.1, 0.03, 0.84, 0, F.col('clothMaroon'), 'cloth');
    for (let i = 0; i < 4; i++) F.pillow(-1.17 + i * 0.78, 0.25, -0.05, 0.62, 0.12, 0.62, 0, F.col(i % 2 ? 'clothSaffron' : 'clothMaroon'), 'cloth', { side: 0.4, puff: 0.6, round: 3, pinch: 0.04 });
    if (F.variant === 1) for (let i = 0; i < 4; i++) F.box(-1.17 + i * 0.78, 0.19, 0.36, 0.5, 0.3, 0.16, 0, F.col('lacquerRed'), 'wood');
  }
});
FURN({
  key: 'xanadu_common_relic_case', name: 'Relic case on a lacquer stand', culture: 'xanadu', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['shrine', 'founders', 'restoration', 'store', 'hall', 'library'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['lacquer', 'glass', 'gold', 'metal', 'cloth'],
  w: 0.9, d: 0.6, h: 1.55, variants: 2,
  build: function (F) {
    const lac = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold'), br = F.col('brass');
    /* four S-curved Yuan cabriole horse-hoof legs with cloud knee-brackets & stretcher frame */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      xwCabLeg(F, sx * 0.39, 0, sz * 0.24, 0.76, sx, sz, 0.038, bk, 'lacquer', br, 'metal');
    }
    F.box(0, 0.22, 0, 0.76, 0.035, 0.46, 0, bk, 'lacquer');
    F.box(0, 0.74, 0, 0.86, 0.11, 0.56, 0, lac, 'lacquer');
    F.box(0, 0.85, 0, 0.90, 0.05, 0.60, 0, bk, 'lacquer');
    F.decal(0, 0.755, 0.284, 0.76, 0.08, 0, 'xanadu_relic_apron', function (g, W, H) {
      xwFramePaint(g, W, H, F.css(gd), F.css(F.col('clothSaffron')), F.css(lac));
      xwWheel8(g, W * 0.5, H * 0.5, H * 0.34, F.css(gd), 1.8);
    }, 'cloth');
    /* glazed mullion vitrine & gilt-hipped pagoda cap */
    for (const sx of [-0.41, 0.41]) for (const sz of [-0.26, 0.26]) {
      F.cyl(sx, 0.90, sz, 0.018, 0.52, 0, gd, 'gold');
    }
    F.box(0, 0.91, 0, 0.80, 0.50, 0.50, 0, F.col('glassClear'), 'glass');
    F.box(0, 1.42, 0, 0.88, 0.05, 0.58, 0, lac, 'lacquer');
    F.hipRoof(0, 1.47, 0, 0.90, 0.08, 0.60, 0, gd, 'gold');
    /* saffron silk display cushion & sculpted relic inside */
    F.pillow(0, 0.94, 0, 0.44, 0.06, 0.30, 0, F.col('clothSaffron'), 'cloth', { side: 0.45, puff: 0.4 });
    if (F.variant === 1) {
      xwLotusBase(F, 0, 0.97, 0, 0.11, 0.09, gd, F.col('goldDark'));
      F.lathe(0, 1.06, 0, [[0.08, 0], [0.10, 0.08], [0.06, 0.16], [0.02, 0.24]], 0, gd, 'gold', { nu: 16 });
    } else {
      F.lathe(0, 0.97, 0, [[0.09, 0], [0.05, 0.06], [0.03, 0.14]], 0, br, 'metal', { nu: 14 });
      xwRing(F, 0, 1.16, 0, 0.11, 0.012, XW_X, XW_Y, gd, 'gold', 18, 6);
      xwRing(F, 0, 1.16, 0, 0.08, 0.009, XW_Z, XW_Y, br, 'metal', 16, 6);
    }
  }
});
FURN({
  key: 'xanadu_common_scroll_rack', name: 'Scroll rack', culture: 'xanadu', tier: 'common', type: 'shelf', setting: 'indoor',
  rooms: ['library', 'store', 'study', 'archive'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'lacquer', 'cloth', 'gold'],
  w: 1.6, d: 0.45, h: 2.1, variants: 2,
  build: function (F) {
    const wood = F.col('timberRoseDark'), lt = F.col('timberRose'), lac = F.col('lacquerRed'), gd = F.col('goldDark');
    const n = 5, m = 6;
    /* carved plinth with cloud-bracket feet, recessed lacquer back-panel & chamfered cornice */
    F.box(0, 0, -0.01, 1.58, 0.12, 0.43, 0, wood, 'wood');
    F.box(0, 0.12, -0.20, 1.56, 1.86, 0.04, 0, lac, 'lacquer');
    for (let i = 0; i <= n; i++) {
      F.box(0, 0.12 + i * 1.84 / n, 0, 1.58, 0.035, 0.43, 0, i === 0 || i === n ? wood : lt, 'wood');
    }
    for (let j = 0; j <= m; j++) {
      F.box(-0.77 + j * 1.54 / m, 0.12, 0, 0.032, 1.86, 0.42, 0, wood, 'wood');
    }
    F.box(0, 1.98, 0, 1.60, 0.07, 0.45, 0, wood, 'wood');
    F.hipRoof(0, 2.05, 0, 1.58, 0.05, 0.44, 0, gd, 'gold');
    /* rolled silk-wrapped pecha & charter scrolls with turned gilt end-knobs & hanging index tags */
    const tagCols = ['clothSaffron', 'clothMaroon', 'clothTurquoise'];
    for (let i = 0; i < n; i++) for (let j = 0; j < m; j++) {
      const x = -0.77 + (j + 0.5) * 1.54 / m, y = 0.16 + i * 1.84 / n;
      const k = (F.variant ? 2 : 1) + ((i * 5 + j) % 2);
      for (let s = 0; s < k; s++) {
        const sx = x - 0.05 + (s % 2) * 0.10, sy = y + 0.045 + Math.floor(s / 2) * 0.095;
        F.rod(sx, sy, -0.16, sx, sy, 0.19, 0.040, F.col('paper'), 'cloth');
        F.ball(sx, sy, 0.20, 0.022, gd, 'gold');
      }
      F.decal(x, y + 0.01, 0.218, 0.065, 0.09, 0, 'xanadu_scroll_tag_' + ((i + j) % 3), function (g, W, H) {
        xwFramePaint(g, W, H, F.css(gd), F.css(gd), F.css(F.col(tagCols[(i + j) % 3])));
        xwAksara(g, W * 0.22, H * 0.20, W * 0.52, (i + j) % 6, F.css(gd));
      }, 'cloth');
    }
  }
});
FURN({
  key: 'xanadu_court_card_cabinet', name: 'Catalogue cabinet of small drawers', culture: 'xanadu', tier: 'court', type: 'storage', setting: 'indoor',
  rooms: ['library', 'study', 'archive', 'store'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['lacquer', 'metal', 'gold', 'cloth'],
  w: 1.4, d: 0.55, h: 1.7, variants: 2,
  build: function (F) {
    const lac = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold'), br = F.col('brass');
    const rows = F.variant ? 8 : 6, cols = 5;
    /* 6 short cabriole legs under black-lacquer shoe rail & gilt-strapped red-lacquer carcass */
    for (const sx of [-0.62, 0, 0.62]) for (const sz of [-0.21, 0.21]) {
      xwCabLeg(F, sx, 0, sz, 0.16, sx === 0 ? 1 : Math.sign(sx), Math.sign(sz), 0.034, bk, 'lacquer', gd, 'gold');
    }
    F.box(0, 0.15, -0.01, 1.38, 0.05, 0.52, 0, bk, 'lacquer');
    F.box(0, 0.20, -0.02, 1.36, 1.38, 0.50, 0, lac, 'lacquer');
    for (const y of [0.22, 0.88, 1.54]) F.box(0, y, -0.02, 1.37, 0.03, 0.51, 0, gd, 'gold');
    F.box(0, 1.58, 0, 1.40, 0.07, 0.55, 0, bk, 'lacquer');
    F.hipRoof(0, 1.65, 0, 1.38, 0.05, 0.54, 0, gd, 'gold');
    for (let i = 0; i < rows; i++) for (let j = 0; j < cols; j++) {
      const x = -0.52 + j * 0.26, y = 0.24 + i * 1.32 / rows, dh = 1.32 / rows - 0.035;
      F.box(x, y, 0.235, 0.23, dh, 0.022, 0, F.shade(lac, 0.08), 'lacquer');
      xwArc(F, x, y + dh * 0.42, 0.252, 0.026, 0.006, Math.PI, F.TAU, XW_X, XW_Y, br, 'metal', 8, 5);
      F.decal(x, y + dh * 0.54, 0.249, 0.11, Math.max(0.032, dh * 0.34), 0, 'xanadu_card_lbl_' + ((i + j) % 4), function (g, W, H) {
        xwFramePaint(g, W, H, F.css(gd), F.css(lac), F.css(F.col('paper')));
        xwAksara(g, W * 0.28, H * 0.16, H * 0.62, (i + j) % 6, F.css(F.col('ink')));
      }, 'cloth');
    }
  }
});
FURN({
  key: 'xanadu_court_chorten', name: 'Reliquary chorten (gilt)', culture: 'xanadu', tier: 'court', type: 'tomb', setting: 'indoor',
  rooms: ['founders', 'shrine', 'hall'], anchor: 'floor', clearance: { front: 1.2 },
  materials: ['stone', 'gold', 'cloth'],
  w: 2.4, d: 2.4, h: 4.4, variants: 2,
  build: function (F) {
    /* the stepped throne, the bumpa (the dome where the relics lie, its niche facing out), the harmika, the thirteen
       rings, the parasol and the sun and moon; variant 1 is lime-washed with gilt fittings, variant 0 gilt all over */
    const body = F.col(F.variant ? 'limeWhite' : 'gold'), gold = F.col('gold'), fam = F.variant ? 'stone' : 'gold';
    F.box(0, 0, 0, 2.4, 0.3, 2.4, 0, F.col('granite'), 'stone');
    for (let i = 0; i < 3; i++) F.box(0, 0.3 + i * 0.25, 0, 2.0 - i * 0.28, 0.25, 2.0 - i * 0.28, 0, body, fam);
    F.cyl(0, 1.05, 0, 0.62, 0.12, 0, gold, 'gold');
    F.frustum(0, 1.17, 0, 0.6, 0.72, 0.35, 0, body, fam, 16);
    F.dome(0, 1.52, 0, 0.72, 0.85, 0, body, fam);
    F.box(0, 1.62, 0.6, 0.36, 0.5, 0.14, 0, F.col('lacquerBlack'), 'stone');
    F.box(0, 1.62, 0.66, 0.42, 0.04, 0.12, 0, gold, 'gold');
    F.box(0, 2.3, 0, 0.5, 0.32, 0.5, 0, body, fam);
    F.box(0, 2.62, 0, 0.62, 0.06, 0.62, 0, gold, 'gold');
    F.frustum(0, 2.68, 0, 0.26, 0.1, 1.1, 0, gold, 'gold', 13);
    F.cone(0, 3.78, 0, 0.32, 0.18, 0, gold, 'gold');
    F.cyl(0, 3.96, 0, 0.03, 0.2, 0, gold, 'gold');
    F.ball(0, 4.2, 0, 0.1, gold, 'gold');
    F.box(0, 1.17, 0.66, 0.5, 0.28, 0.04, 0, F.col('clothSaffron'), 'cloth');
  }
});
FURN({
  key: 'xanadu_court_altar', name: 'Altar of the Order', culture: 'xanadu', tier: 'court', type: 'altar', setting: 'indoor',
  rooms: ['shrine', 'founders', 'hall', 'assembly'], anchor: 'wall', clearance: { front: 1.2 },
  materials: ['lacquer', 'gold', 'emissive', 'cloth'],
  w: 2.4, d: 0.9, h: 2.0, variants: 1,
  build: function (F) {
    /* three lacquer tiers stepping back, butter lamps in a row on each, the Order's wheel (eight spokes) in gold on the
       back, a saffron cloth over the front */
    const lac = F.col('lacquerRed'), gold = F.col('gold');
    F.box(0, 0, 0, 2.4, 0.8, 0.9, 0, lac, 'lacquer');
    F.box(0, 0.8, -0.15, 2.0, 0.3, 0.6, 0, F.shade(lac, -0.1), 'lacquer');
    F.box(0, 1.1, -0.3, 1.6, 0.25, 0.3, 0, lac, 'lacquer');
    F.box(0, 0.25, 0.455, 2.2, 0.55, 0.01, 0, F.col('clothSaffron'), 'cloth');
    for (const [y, z, n, w] of [[0.8, 0.3, 9, 2.1], [1.1, 0.08, 7, 1.8], [1.35, -0.3, 5, 1.4]]) for (let i = 0; i < n; i++) {
      const x = -w / 2 + (i + 0.5) * w / n; F.cyl(x, y, z, 0.05, 0.07, 0, gold, 'gold'); F.ball(x, y + 0.1, z, 0.025, F.col('butter'), 'glow'); }
    const cy = 1.68, R = 0.28;
    for (let k = 0; k < 8; k++) { const a = k * F.TAU / 8; F.beam(0, cy, -0.4, Math.cos(a) * R, cy + Math.sin(a) * R, -0.4, 0.03, 0.03, gold, 'gold'); }
    for (let k = 0; k < 16; k++) { const a = k * F.TAU / 16, b = (k + 1) * F.TAU / 16;
      F.beam(Math.cos(a) * R, cy + Math.sin(a) * R, -0.4, Math.cos(b) * R, cy + Math.sin(b) * R, -0.4, 0.05, 0.05, gold, 'gold'); }
    F.lamp(0, 1.3, 0.2, 0.7, 6);
  }
});
FURN({
  key: 'xanadu_common_water_clock', name: 'Water clock', culture: 'xanadu', tier: 'common', type: 'monument', setting: 'indoor',
  rooms: ['hall', 'study', 'hours'], anchor: 'floor', clearance: { front: 1.0 },
  materials: ['stone', 'bronze', 'metal', 'timber'],
  w: 1.8, d: 1.2, h: 2.8, variants: 1,
  build: function (F) {
    /* four bronze vessels stepping down a stone stair, each dripping into the next; the last holds the float, whose rod
       reads the hours on the board behind it */
    const st = F.col('granite'), br = F.col('bronzeOld');
    for (let i = 0; i < 4; i++) F.box(-0.6 + i * 0.4, 0, 0, 0.4, 2.0 - i * 0.5, 1.0, 0, st, 'stone');
    for (let i = 0; i < 4; i++) { const x = -0.6 + i * 0.4, y = 2.0 - i * 0.5; F.frustum(x, y, 0, 0.14, 0.17, 0.32, 0, br, 'bronze', 14);
      if (i < 3) F.beam(x + 0.14, y + 0.28, 0, x + 0.3, y + 0.1, 0, 0.02, 0.02, F.col('brass'), 'metal'); }
    F.rod(0.6, 0.82, 0, 0.6, 1.9, 0, 0.012, F.col('brass'), 'metal');
    F.box(0.82, 0, -0.45, 0.08, 2.8, 0.3, 0, F.col('timberRoseDark'), 'wood');
    for (let k = 0; k < 12; k++) F.box(0.78, 0.6 + k * 0.18, -0.45, 0.02, 0.02, 0.22, 0, F.col('gold'), 'metal');
  }
});
FURN({
  key: 'xanadu_court_armillary', name: 'Armillary rings and gnomon', culture: 'xanadu', tier: 'court', type: 'statue', setting: 'both',
  rooms: ['study', 'hall', 'observatory', 'roof'], anchor: 'floor', clearance: { front: 0.8, back: 0.6, left: 0.6, right: 0.6 },
  materials: ['bronze', 'stone'],
  w: 1.6, d: 1.6, h: 2.3, variants: 1,
  build: function (F) {
    const br = F.col('bronzeOld'), cy = 1.4, R = 0.7, ring = (tilt, yaw) => {
      const P = []; for (let k = 0; k <= 32; k++) { const a = k * F.TAU / 32, x = Math.cos(a) * R, y = Math.sin(a) * R;
        const y2 = y * Math.cos(tilt), z2 = y * Math.sin(tilt); P.push([x * Math.cos(yaw) - z2 * Math.sin(yaw), cy + y2, x * Math.sin(yaw) + z2 * Math.cos(yaw)]); }
      F.tube(P, 0.025, br, 'bronze'); };
    F.box(0, 0, 0, 1.0, 0.3, 1.0, 0, F.col('granite'), 'stone');
    F.cyl(0, 0.3, 0, 0.12, 0.45, 0, br, 'bronze');
    ring(Math.PI / 2, 0); ring(0, 0); ring(Math.PI / 2, Math.PI / 2); ring(0.41, 0);
    F.rod(0, cy - R - 0.05, -0.2, 0, cy + R + 0.05, 0.2, 0.015, F.col('brass'), 'bronze');
    F.ball(0, cy, 0, 0.07, F.col('gold'), 'bronze');
  }
});
FURN({
  key: 'xanadu_court_map_table', name: 'Map table with the crater inlaid', culture: 'xanadu', tier: 'court', type: 'table', setting: 'indoor',
  rooms: ['study', 'library', 'hall', 'council'], anchor: 'floor', clearance: { front: 0.9, back: 0.9, left: 0.9, right: 0.9 },
  materials: ['lacquer', 'stone', 'gold'],
  w: 3.2, d: 2.2, h: 0.95, variants: 1,
  build: function (F) {
    /* the crater of Krator in coloured stone: the ochre rim, the ring sea, the green lands within, the central throne */
    const lac = F.col('lacquerBlack');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.box(sx * 1.45, 0, sz * 0.95, 0.14, 0.85, 0.14, 0, lac, 'lacquer');
    F.box(0, 0.75, 0, 2.9, 0.1, 1.9, 0, F.col('lacquerRed'), 'lacquer');
    F.box(0, 0.85, 0, 3.2, 0.06, 2.2, 0, lac, 'lacquer');
    F.box(0, 0.91, 0, 3.0, 0.02, 2.0, 0, F.col('mapOchre'), 'stone');
    F.cyl(0, 0.93, 0, 0.92, 0.008, 0, F.col('mapWater'), 'stone');
    F.cyl(0, 0.938, 0, 0.66, 0.008, 0, F.col('mapLand'), 'stone');
    F.cyl(0, 0.946, 0, 0.16, 0.004, 0, F.col('granite'), 'stone');
    for (let k = 0; k < 8; k++) { const a = k * F.TAU / 8; F.box(Math.cos(a) * 1.0, 0.93, Math.sin(a) * 0.95, 0.06, 0.012, 0.06, a, F.col('gold'), 'gold'); }
  }
});
FURN({
  key: 'xanadu_common_debate_dais', name: 'Debating dais and the questioner\'s stone', culture: 'xanadu', tier: 'common', type: 'monument', setting: 'both',
  rooms: ['court', 'hall', 'school'], anchor: 'floor', clearance: { front: 2.0 },
  materials: ['stone', 'cloth'],
  w: 3.0, d: 2.4, h: 1.2, variants: 1,
  build: function (F) {
    /* the examiner sits on the dais; the questioner stands at the stone in front of it and claps his point home */
    const st = F.col('granite');
    F.box(0, 0, -0.4, 3.0, 0.45, 1.6, 0, st, 'stone');
    F.box(0, 0.45, -0.6, 2.4, 0.25, 1.0, 0, F.shade(st, 0.08), 'stone');
    F.box(0, 0, 0.55, 1.4, 0.22, 0.3, 0, st, 'stone');
    F.pillow(0, 0.76, -0.6, 0.8, 0.12, 0.7, 0, F.col('clothMaroon'), 'cloth', { side: 0.4, puff: 0.5, round: 3 });
    F.box(0, 0.7, -1.15, 1.2, 0.5, 0.1, 0, F.col('clothSaffron'), 'cloth');
    F.box(0.9, 0, 1.0, 0.4, 0.62, 0.4, 0, F.shade(st, -0.12), 'stone');
  }
});
FURN({
  key: 'xanadu_common_tea_copper', name: 'Great tea copper on its hearth', culture: 'xanadu', tier: 'common', type: 'stove', setting: 'indoor',
  rooms: ['kitchen', 'hall'], anchor: 'floor', clearance: { front: 1.2 },
  materials: ['ceramic', 'metal', 'emissive', 'timber'],
  w: 1.6, d: 1.3, h: 1.9, variants: 1,
  build: function (F) {
    const tile = F.col('turquoiseStone'), cu = F.col('brass');
    F.box(0, 0, 0, 1.6, 0.7, 1.3, 0, tile, 'tile');
    F.box(0, 0.12, 0.62, 0.6, 0.36, 0.04, 0, F.col('lacquerBlack'), 'tile');
    F.ball(0, 0.25, 0.5, 0.14, F.col('ember'), 'glow');
    F.frustum(0, 0.7, 0, 0.5, 0.6, 0.6, 0, cu, 'metal', 18);
    F.dome(0, 1.3, 0, 0.6, 0.25, 0, F.shade(cu, 0.1), 'metal');
    F.cyl(0, 1.55, 0, 0.05, 0.12, 0, F.col('iron'), 'metal');
    F.box(-0.62, 0.7, -0.5, 0.2, 1.2, 0.2, 0, F.col('timberRoseDark'), 'wood');                   /* the churn's stave */
    F.cyl(-0.62, 0.7, -0.5, 0.11, 0.9, 0, F.col('timberRose'), 'wood');
    F.lamp(0, 0.4, 0.6, 0.5, 4);
  }
});
FURN({
  key: 'xanadu_common_specimen_jar', name: 'Specimen jar', culture: 'xanadu', tier: 'common', type: 'vessel', setting: 'indoor',
  rooms: ['restoration', 'store', 'library', 'study'], anchor: 'surface', clearance: {}, surface: false,
  materials: ['glass', 'metal', 'skin'],
  w: 0.24, d: 0.24, h: 0.4, variants: 2,
  build: function (F) {
    F.ell(0, 0.17, 0, 0.06, F.variant ? 0.1 : 0.07, 0.05, F.rr(0, 1), F.col('specimen'), 'skin');
    F.cyl(0, 0, 0, 0.11, 0.34, 0, F.col('glassClear'), 'glass');
    F.cyl(0, 0.34, 0, 0.115, 0.05, 0, F.col('lead'), 'metal');
    F.box(0, 0.12, 0.11, 0.08, 0.06, 0.005, 0, F.col('paper'), 'metal');
  }
});
FURN({
  key: 'xanadu_common_planter', name: 'Celadon planter', culture: 'xanadu', tier: 'common', type: 'planter', setting: 'both',
  rooms: ['hall', 'antechamber', 'court', 'shrine', 'study', 'garden', 'library'], anchor: 'floor', clearance: {},
  materials: ['ceramic', 'foliage', 'timber'],
  w: 0.8, d: 0.8, h: 1.3, variants: 2,
  build: function (F) {
    F.frustum(0, 0, 0, 0.24, 0.34, 0.5, 0, F.col('clayCeladon'), 'ceramic', 14);
    F.cyl(0, 0.46, 0, 0.36, 0.06, 0, F.col('turquoiseStone'), 'ceramic');
    F.cyl(0, 0.5, 0, 0.32, 0.02, 0, F.col('soil'), 'plant');
    if (F.variant) {
      for (let k = 0; k < 7; k++) {
        const a = k * F.TAU / 7 + F.rr(0, 0.35), r = 0.05 + 0.12 * (k % 3) / 2, hTop = 1.05 + 0.26 * ((k * 3) % 4) / 3;
        F.rod(Math.cos(a) * r * 0.4, 0.5, Math.sin(a) * r * 0.4, Math.cos(a) * r, hTop, Math.sin(a) * r, 0.014, F.col('leafDark'), 'plant');
        for (let t = 0; t < 3; t++) {
          const fy = 0.72 + t * (hTop - 0.68) / 2.2, fa = a + (t - 1) * 0.7;
          F.ell(Math.cos(a) * r + Math.cos(fa) * 0.09, fy, Math.sin(a) * r + Math.sin(fa) * 0.09, 0.13, 0.035, 0.055, fa, F.col(t % 2 ? 'leaf' : 'leafDark'), 'plant');
        }
      }
    } else {
      // Sculpted gnarled Oidong cloud-pine bonsai with woody trunk, forked limbs & flat needle pads (never a dummy sphere blob!)
      F.rod(0, 0.49, 0, 0.05, 0.74, -0.03, 0.042, F.col('timberRoseDark'), 'wood');
      const boughs = [[0.05, 0.72, -0.03, -0.18, 0.94, 0.10, 0.22], [0.05, 0.74, -0.03, 0.19, 1.04, -0.08, 0.20], [0.03, 0.68, -0.02, 0.02, 0.86, -0.20, 0.18], [0.04, 0.74, -0.03, -0.04, 1.18, 0.03, 0.21]];
      for (let b = 0; b < boughs.length; b++) {
        const q = boughs[b];
        F.rod(q[0], q[1], q[2], q[3], q[4], q[5], 0.022, F.col('timberRoseDark'), 'wood');
        F.ell(q[3], q[4] + 0.03, q[5], q[6], 0.065, q[6] * 0.88, b * 0.8, F.col(b % 2 ? 'leaf' : 'leafDark'), 'plant');
        F.ell(q[3] * 0.85, q[4] + 0.075, q[5] * 0.85, q[6] * 0.68, 0.05, q[6] * 0.65, b * 1.1, F.col('leaf'), 'plant');
      }
    }
  }
});
FURN({
  key: 'xanadu_common_ancient_clock', name: 'The Ancient clock under glass', culture: 'xanadu', tier: 'common', type: 'statue', setting: 'indoor',
  rooms: ['hall', 'hours', 'study'], anchor: 'floor', clearance: { front: 1.0 },
  materials: ['stone', 'metal', 'glass', 'emissive'],
  w: 1.1, d: 1.1, h: 2.2, variants: 1,
  build: function (F) {
    /* a dull grey case the Ancients made, its face still lit, still keeping a time no one has set, under a glass bell */
    F.box(0, 0, 0, 1.1, 0.9, 1.1, 0, F.col('granite'), 'stone');
    F.box(0, 0.9, 0, 0.6, 0.7, 0.3, 0, F.col('lead'), 'metal');
    F.box(0, 1.0, 0.152, 0.46, 0.46, 0.01, 0, F.col('lacquerBlack'), 'metal');
    F.box(0, 1.15, 0.16, 0.3, 0.1, 0.005, 0, F.col('clothTurquoise'), 'glow');
    F.cyl(0, 0.9, 0, 0.52, 0.9, 0, F.col('glassClear'), 'glass');
    F.dome(0, 1.8, 0, 0.52, 0.38, 0, F.col('glassClear'), 'glass');
  }
});
FURN({
  key: 'xanadu_common_anomaly_instrument', name: 'Instrument of the Eastern Watch', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['study', 'workshop', 'watch'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['metal', 'glass', 'timber', 'stone'],
  w: 1.0, d: 0.8, h: 1.8, variants: 3,
  build: function (F) {
    /* the needle that should not move (0), the chime (1), the slow pendulum (2): brass, glass and a stone foot */
    const br = F.col('brass');
    F.box(0, 0, 0, 1.0, 0.75, 0.8, 0, F.col('timberRoseDark'), 'wood');
    F.box(0, 0.75, 0, 0.7, 0.08, 0.6, 0, F.col('granite'), 'stone');
    if (F.variant === 0) { F.cyl(0, 0.83, 0, 0.22, 0.3, 0, F.col('glassClear'), 'glass'); F.beam(-0.17, 0.95, 0, 0.17, 0.95, 0.02, 0.012, 0.012, F.col('lacquerRed'), 'metal');
      F.cyl(0, 0.83, 0, 0.24, 0.02, 0, br, 'metal'); }
    else if (F.variant === 1) { F.beam(-0.35, 0.83, 0, -0.35, 1.75, 0, 0.04, 0.04, br, 'metal'); F.beam(0.35, 0.83, 0, 0.35, 1.75, 0, 0.04, 0.04, br, 'metal');
      F.beam(-0.37, 1.75, 0, 0.37, 1.75, 0, 0.05, 0.05, br, 'metal');
      for (let i = 0; i < 5; i++) F.cyl(-0.24 + i * 0.12, 1.75 - 0.25 - i * 0.07, 0, 0.018, 0.25 + i * 0.07, 0, F.shade(br, i * 0.04), 'metal'); }
    else { F.beam(0, 0.83, -0.25, 0, 1.8, -0.25, 0.06, 0.06, br, 'metal'); F.beam(0, 1.78, -0.25, 0, 1.78, 0, 0.04, 0.04, br, 'metal');
      F.rod(0, 1.76, 0, 0.05, 1.05, 0, 0.008, br, 'metal'); F.ball(0.05, 1.02, 0, 0.06, F.col('lead'), 'metal'); }
  }
});
FURN({
  key: 'xanadu_court_name_wall', name: 'The wall of names', culture: 'xanadu', tier: 'court', type: 'monument', setting: 'indoor',
  rooms: ['shrine', 'hall', 'chapel'], anchor: 'wall', clearance: { front: 1.2 },
  materials: ['stone', 'gold'],
  w: 3.2, d: 0.2, h: 2.6, variants: 1,
  build: function (F) {
    /* a carved slate panel in a granite frame: the names in gilt rows, the eruption's year over them */
    F.box(0, 0, -0.04, 3.2, 2.6, 0.12, 0, F.col('granite'), 'stone');
    F.box(0, 0.15, 0.02, 2.9, 2.25, 0.04, 0, F.col('stoneSlate'), 'stone');
    F.box(0, 2.15, 0.045, 1.0, 0.12, 0.01, 0, F.col('gold'), 'gold');
    for (let r = 0; r < 14; r++) for (let c = 0; c < 4; c++) F.box(-1.05 + c * 0.7, 0.3 + r * 0.13, 0.045, 0.32 + ((r * 5 + c * 3) % 4) * 0.06, 0.035, 0.008, 0, F.col('goldDark'), 'gold');
  }
});
FURN({
  key: 'xanadu_court_strongbox', name: 'Gold-cornered strongbox', culture: 'xanadu', tier: 'court', type: 'storage', role: 'strongbox', setting: 'indoor',
  rooms: ['study', 'store', 'bedroom', 'library', 'hall'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['lacquer', 'gold', 'metal', 'cloth'],
  w: 0.9, d: 0.55, h: 0.62, variants: 1,
  build: function (F) {
    const lac = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold'), ir = F.col('iron');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      xwCabLeg(F, sx * 0.39, 0, sz * 0.22, 0.14, sx, sz, 0.036, bk, 'lacquer', gd, 'gold');
    }
    F.box(0, 0.13, 0, 0.86, 0.36, 0.51, 0, lac, 'lacquer');
    F.box(0, 0.49, 0, 0.90, 0.06, 0.55, 0, bk, 'lacquer');
    F.hipRoof(0, 0.55, 0, 0.88, 0.07, 0.53, 0, lac, 'lacquer');
    for (const sx of [-0.41, 0.41]) for (const sz of [-0.24, 0.24]) F.box(sx, 0.13, sz, 0.07, 0.42, 0.07, 0, gd, 'gold');
    for (const bx of [-0.24, 0.24]) F.box(bx, 0.13, 0, 0.04, 0.43, 0.53, 0, ir, 'metal');
    F.decal(0, 0.19, 0.260, 0.36, 0.24, 0, 'xanadu_strongbox_wheel', function (g, W, H) {
      xwFramePaint(g, W, H, F.css(gd), F.css(F.col('clothSaffron')), F.css(lac));
      xwWheel8(g, W * 0.5, H * 0.5, H * 0.32, F.css(gd), 2.0);
    }, 'cloth');
    xwDisc(F, 0, 0.36, 0.266, 0.065, 0.018, gd, 'gold');
    xwArc(F, 0, 0.33, 0.276, 0.032, 0.008, Math.PI, F.TAU, XW_X, XW_Y, ir, 'metal', 8, 5);
  }
});
FURN({
  key: 'xanadu_common_butter_lamp_rack', name: 'Rack of butter lamps', culture: 'xanadu', tier: 'common', type: 'lamp', setting: 'indoor',
  rooms: ['shrine', 'hall', 'founders', 'antechamber'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'lacquer', 'gold', 'emissive'],
  w: 1.8, d: 0.45, h: 1.8, variants: 2,
  build: function (F) {
    const wood = F.col('timberRoseDark'), lac = F.col('lacquerRed'), gd = F.col('gold'), n = F.variant ? 4 : 3;
    F.box(0, 0, -0.19, 1.78, 1.76, 0.05, 0, lac, 'lacquer');
    F.hipRoof(0, 1.74, 0, 1.80, 0.06, 0.42, 0, gd, 'gold');
    for (const sx of [-0.85, 0.85]) F.box(sx, 0, -0.01, 0.07, 1.74, 0.40, 0, wood, 'wood');
    for (let i = 0; i < n; i++) {
      const y = 0.28 + i * 1.24 / n, z = 0.11 - i * 0.055, k = 8;
      F.box(0, y - 0.04, z - 0.04, 1.66, 0.045, 0.22, 0, wood, 'wood');
      F.box(0, y - 0.07, z + 0.06, 1.66, 0.03, 0.02, 0, gd, 'gold');
      for (let j = 0; j < k; j++) {
        const x = -0.72 + j * 1.44 / (k - 1);
        F.lathe(x, y + 0.005, z, [[0.032, 0], [0.018, 0.03], [0.046, 0.06], [0.042, 0.08]], 0, gd, 'gold', { nu: 12 });
        F.cone(x, y + 0.085, z, 0.018, 0.05, 0, F.col('butter'), 'glow');
      }
    }
    F.lamp(0, 1.0, 0.1, 0.6, 5);
  }
});
FURN({
  key: 'xanadu_court_council_table', name: 'The Council\'s round table', culture: 'xanadu', tier: 'court', type: 'table', setting: 'indoor',
  rooms: ['council', 'hall', 'study'], anchor: 'floor', clearance: { front: 1.0, back: 1.0, left: 1.0, right: 1.0 },
  materials: ['lacquer', 'gold'],
  w: 4.4, d: 4.4, h: 0.8, variants: 1,
  build: function (F) {
    /* red lacquer on a black drum, the Order's wheel inlaid in gold, eleven places marked round the rim and one left bare */
    F.cyl(0, 0, 0, 1.2, 0.68, 0, F.col('lacquerBlack'), 'lacquer');
    F.cyl(0, 0.68, 0, 2.2, 0.1, 0, F.col('lacquerRed'), 'lacquer');
    F.cyl(0, 0.78, 0, 0.5, 0.01, 0, F.col('gold'), 'gold');
    for (let k = 0; k < 8; k++) { const a = k * F.TAU / 8; F.beam(Math.cos(a) * 0.5, 0.785, Math.sin(a) * 0.5, Math.cos(a) * 1.3, 0.785, Math.sin(a) * 1.3, 0.04, 0.008, F.col('gold'), 'gold'); }
    for (let k = 0; k < 11; k++) { const a = k * F.TAU / 12; F.box(Math.cos(a) * 1.9, 0.78, Math.sin(a) * 1.9, 0.36, 0.01, 0.24, -a, F.col('goldDark'), 'gold'); }
  }
});
/* ======================================================================
   The Order's house at Longsong: the grounds' and the depths' pieces (settlements/longsong FURNITURE.md, "Pieces the
   catalog lacks"; 2026-10-20). The printing house's press and the paper mill's vats and racks, the courtyards' well,
   the quiet cells' lead cases, the unmaking furnace, the bath's pool and basin, the wall fountain, the closed vault's
   sealed crates.
   ====================================================================== */
FURN({
  key: 'xanadu_common_press', name: 'Printing press and woodblock table', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['printing', 'press', 'bindery'], anchor: 'floor', clearance: { front: 1.0, back: 0.6 },
  materials: ['timber', 'cloth'],
  w: 2.4, d: 1.2, h: 1.1, variants: 2, variantDims: [{ w: 2.4, d: 1.2, h: 1.1 }, { w: 2.4, d: 1.6, h: 1.1 }],
  build: function (F) {
    /* the Tibetan woodblock press: a long low table, the carved block clamped on it (inked black), the printer's roller
       and the dauber, a stack of printed leaves; variant 1 adds the block rack behind (the carved boards on edge) */
    const wood = F.col('timberRose'), dark = F.shade(wood, -0.2), oz = F.variant === 1 ? 0.25 : 0;
    F.box(0, 0.62, oz, 2.4, 0.08, 1.0, 0, wood, 'wood');
    for (const x of [-1.1, 1.1]) for (const z of [-0.42, 0.42]) F.box(x, 0, z + oz, 0.1, 0.62, 0.1, 0, dark, 'wood');
    F.box(-0.3, 0.7, oz, 0.9, 0.08, 0.36, 0, dark, 'wood');
    F.box(-0.3, 0.78, oz, 0.86, 0.006, 0.32, 0, F.col('ink'), 'wood');
    F.rod(0.4, 0.78, oz - 0.2, 0.4, 0.78, oz + 0.2, 0.05, F.shade(wood, 0.1), 'wood');
    F.ball(0.62, 0.78, oz + 0.3, 0.07, F.col('ink'), 'cloth');
    for (let i = 0; i < 6; i++) F.box(0.85, 0.7 + i * 0.012, oz - 0.15, 0.6, 0.008, 0.26, (i % 2) * 0.03, F.col('paper'), 'cloth');
    if (F.variant === 1) {
      F.box(0, 0, -0.62, 2.2, 1.1, 0.3, 0, dark, 'wood');
      for (let i = 0; i < 9; i++) F.box(-0.95 + i * 0.24, 0.12, -0.62, 0.05, 0.9, 0.26, 0, F.shade(wood, 0.05 - (i % 3) * 0.05), 'wood');
    }
  }
});
FURN({
  key: 'xanadu_common_paper_vat', name: 'Paper vat and moulds', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['paper', 'mill', 'bindery'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'stone', 'glass', 'cloth'],
  w: 2.3, d: 1.1, h: 1.1, variants: 1,
  build: function (F) {
    /* a stone-lined tub of pulp (the daphne bark beaten white), the floating mould on its edge, two more leaning, the
       couching board with a sheet on it */
    const stone = F.col('stoneSlate');
    F.box(0, 0, 0, 1.3, 0.8, 0.9, 0, stone, 'stone');
    F.box(0, 0.8, 0, 1.3, 0.06, 0.9, 0, F.shade(stone, 0.12), 'stone');
    F.box(0, 0.72, 0, 1.12, 0.06, 0.72, 0, F.col('marbleWhite'), 'glass');
    F.box(0.3, 0.86, 0.1, 0.5, 0.04, 0.36, 0.2, F.col('timberRoseLight'), 'wood');
    F.box(0.3, 0.9, 0.1, 0.42, 0.005, 0.3, 0.2, F.col('paper'), 'cloth');
    for (const x of [-0.95, -1.03]) F.box(x, 0, 0.3, 0.04, 0.95, 0.5, 0.25, F.col('timberRose'), 'wood');
    F.box(0.92, 0, -0.2, 0.5, 0.45, 0.5, 0, F.col('timberRoseDark'), 'wood');
    F.box(0.92, 0.45, -0.2, 0.42, 0.01, 0.42, 0, F.col('paper'), 'cloth');
  }
});
FURN({
  key: 'xanadu_common_drying_rack', name: 'Drying rack', culture: 'xanadu', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['paper', 'printing', 'laundry', 'drying'], anchor: 'floor', clearance: { front: 0.6, back: 0.6 },
  materials: ['timber', 'cloth', 'rope', 'foliage'],
  w: 2.0, d: 0.6, h: 1.9, variants: 3,
  build: function (F) {
    /* two A-legs and three rails; variant 0 sheets of paper pegged along them, 1 cloths drying (the robes' saffron and
       maroon, a white), 2 bundles of herbs hung head down */
    const wood = F.col('timberRose');
    for (const x of [-0.95, 0.95]) { F.beam(x, 0, -0.28, x, 1.85, 0, 0.06, 0.06, wood, 'wood'); F.beam(x, 0, 0.28, x, 1.85, 0, 0.06, 0.06, wood, 'wood'); }
    const ys = [0.75, 1.25, 1.75];
    for (const y of ys) F.rod(-0.95, y, 0, 0.95, y, 0, 0.022, F.shade(wood, 0.08), 'wood');
    if (F.variant === 0) for (const y of ys) for (let i = 0; i < 6; i++) F.box(-0.75 + i * 0.3, y - 0.36, 0, 0.26, 0.34, 0.006, 0, F.shade(F.col('paper'), (i % 3) * 0.03), 'cloth');
    if (F.variant === 1) { const c = F.cols(['clothSaffron', 'clothMaroon', 'clothIvory']);
      for (let r = 0; r < 3; r++) for (let i = 0; i < 2; i++) F.box(-0.45 + i * 0.9, ys[r] - 0.48, (r - 1) * 0.012, 0.82, 0.47, 0.008, 0, c[(r + i) % 3], 'cloth'); }
    if (F.variant === 2) for (const y of ys) for (let i = 0; i < 7; i++) { const x = -0.78 + i * 0.26; F.rod(x, y, 0, x, y - 0.12, 0, 0.008, F.col('clothGoldBand'), 'rope');
      F.cone(x, y - 0.42, 0, 0.07, 0.3, 0, F.shade(F.col('leaf'), (i % 3) * 0.06 - 0.06), 'plant'); }
  }
});
FURN({
  key: 'xanadu_common_well', name: 'Courtyard well', culture: 'xanadu', tier: 'common', type: 'well', setting: 'outdoor',
  rooms: ['court', 'garden', 'yard', 'street'], anchor: 'floor', clearance: { front: 1.0, back: 1.0, left: 0.8, right: 0.8 },
  materials: ['stone', 'glass', 'timber', 'lacquer', 'roofTile', 'rope', 'metal', 'cloth'],
  w: 2.0, d: 1.8, h: 2.6, variants: 1,
  build: function (F) {
    /* a whitewashed stone ring with a granite coping, two posts and a roofed crossbeam (a prayer flag tied to it), the
       windlass and its bucket */
    F.cyl(0, 0, 0, 0.8, 0.75, 0, F.col('limeWhite'), 'stone');
    F.cyl(0, 0.75, 0, 0.86, 0.1, 0, F.col('granite'), 'stone');
    F.cyl(0, 0.7, 0, 0.6, 0.06, 0, F.col('water'), 'glass');
    const wood = F.col('timberRoseDark');
    for (const x of [-0.85, 0.85]) F.box(x, 0, 0, 0.14, 2.2, 0.14, 0, wood, 'wood');
    F.rod(-0.85, 1.55, 0, 0.85, 1.55, 0, 0.06, F.col('timberRose'), 'wood');
    F.box(0, 2.2, 0, 2.0, 0.08, 0.7, 0, F.col('lacquerRed'), 'lacquer');
    F.pyrRoof(0, 2.28, 0, 2.1, 0.32, 0.8, 0, F.col('goldDark'), 'roof');
    F.rod(0, 1.55, 0, 0, 1.0, 0, 0.01, F.col('clothGoldBand'), 'rope');
    F.frustum(0, 0.82, 0, 0.12, 0.15, 0.22, 0, F.col('brass'), 'metal');
    F.box(0, 1.9, 0.38, 1.4, 0.18, 0.004, 0, F.col('clothSaffron'), 'cloth');
  }
});
FURN({
  key: 'xanadu_common_lead_case', name: 'Lead-lined case on its stone, with its bell', culture: 'xanadu', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['quiet cell', 'vault'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['stone', 'metal', 'bronze', 'cloth'],
  w: 1.0, d: 0.8, h: 1.6, variants: 1,
  build: function (F) {
    /* a granite block, the grey lead case on it, its lid strapped shut with three bands and sealed in red wax with the
       Order's tag, a small bronze bell on an iron bracket that rings if the lid is lifted */
    F.box(0, 0, 0, 0.95, 0.75, 0.75, 0, F.col('granite'), 'stone');
    F.box(0, 0.75, 0, 0.7, 0.42, 0.52, 0, F.col('lead'), 'metal');
    F.box(0, 1.17, 0, 0.74, 0.06, 0.56, 0, F.shade(F.col('lead'), 0.1), 'metal');
    for (const x of [-0.25, 0, 0.25]) F.box(x, 0.74, 0, 0.05, 0.5, 0.58, 0, F.col('iron'), 'metal');
    F.cyl(0, 0.92, 0.27, 0.05, 0.012, 0, F.col('wax'), 'cloth');
    F.box(0, 0.82, 0.275, 0.12, 0.08, 0.005, 0, F.col('paper'), 'cloth');
    F.beam(0.38, 1.23, 0, 0.38, 1.55, 0, 0.03, 0.03, F.col('iron'), 'metal');
    F.beam(0.38, 1.55, 0, 0.2, 1.55, 0, 0.03, 0.03, F.col('iron'), 'metal');
    F.dome(0.2, 1.38, 0, 0.08, 0.14, 0, F.col('bronzeOld'), 'bronze');
  }
});
FURN({
  key: 'xanadu_common_furnace', name: 'The unmaking furnace and its acid vats', culture: 'xanadu', tier: 'common', type: 'stove', setting: 'indoor',
  rooms: ['unmaking', 'vault'], anchor: 'wall', clearance: { front: 1.4 },
  materials: ['stone', 'metal', 'ceramic', 'emissive'],
  w: 2.6, d: 1.5, h: 2.6, variants: 1,
  build: function (F) {
    /* a brick kiln with a soot-black mouth and an iron door ajar on the glow, its flue rising to the wall; beside it two
       glazed acid vats with lids and a long iron rake */
    F.box(-0.3, 0, -0.05, 1.8, 1.6, 1.3, 0, F.col('brick'), 'stone');
    F.box(-0.3, 1.6, -0.15, 1.5, 0.3, 1.1, 0, F.shade(F.col('brick'), -0.12), 'stone');
    F.frustum(-0.3, 1.9, -0.3, 0.32, 0.22, 0.7, 0, F.col('soot'), 'stone', 8);
    F.box(-0.3, 0.35, 0.61, 0.7, 0.6, 0.02, 0, F.col('soot'), 'stone');
    F.box(-0.3, 0.4, 0.615, 0.56, 0.48, 0.02, 0, F.col('ember'), 'glow');
    F.box(0.22, 0.38, 0.65, 0.4, 0.52, 0.03, -0.35, F.col('iron'), 'metal');
    for (const z of [-0.3, 0.3]) { F.frustum(0.95, 0, z, 0.24, 0.3, 0.75, 0, F.col('clayCeladon'), 'ceramic', 12); F.cyl(0.95, 0.75, z, 0.31, 0.04, 0, F.shade(F.col('clayCeladon'), -0.15), 'ceramic'); }
    F.rod(0.5, 0.05, 0.62, 0.2, 1.4, 0.62, 0.02, F.col('iron'), 'metal');
    F.lamp(-0.3, 0.7, 0.95, 0.8, 6);
  }
});
FURN({
  key: 'xanadu_court_bath_pool', name: 'Sunken tiled pool', culture: 'xanadu', tier: 'court', type: 'fountain', setting: 'indoor',
  rooms: ['bath'], anchor: 'floor', clearance: { front: 1.2, back: 1.2, left: 1.2, right: 1.2 },
  materials: ['ceramic', 'stone', 'glass', 'gold'],
  w: 6.0, d: 4.0, h: 0.65, variants: 1,
  build: function (F) {
    /* the pool under the bath's dome: a turquoise-tiled rim at the floor, the water a hand below it, a step across one
       end, a gilt lotus spout at the other */
    const tile = F.col('turquoiseStone');
    for (const z of [-1.85, 1.85]) F.box(0, 0, z, 6.0, 0.3, 0.3, 0, tile, 'tile');
    for (const x of [-2.85, 2.85]) F.box(x, 0, 0, 0.3, 0.3, 3.4, 0, tile, 'tile');
    F.box(0, 0.22, 0, 5.4, 0.02, 3.4, 0, F.col('water'), 'glass');
    F.box(-2.45, 0.1, 0, 0.5, 0.12, 3.4, 0, F.col('marbleWhite'), 'stone');
    F.cone(2.85, 0.3, 0, 0.16, 0.22, 0, F.col('gold'), 'gold');
    F.ball(2.85, 0.56, 0, 0.09, F.col('gold'), 'gold');
  }
});
FURN({
  key: 'xanadu_common_bath_basin', name: 'Stone basin', culture: 'xanadu', tier: 'common', type: 'fountain', setting: 'indoor',
  rooms: ['bath', 'laundry', 'court', 'kitchen'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['stone', 'glass', 'metal'],
  w: 0.8, d: 0.8, h: 0.9, variants: 1,
  build: function (F) {
    /* a granite bowl on a squat pedestal, water in it, a brass dipper on its rim */
    F.frustum(0, 0, 0, 0.26, 0.2, 0.55, 0, F.col('granite'), 'stone', 10);
    F.frustum(0, 0.55, 0, 0.28, 0.4, 0.3, 0, F.col('granite'), 'stone', 14);
    F.cyl(0, 0.78, 0, 0.34, 0.02, 0, F.col('water'), 'glass');
    F.rod(0.2, 0.84, 0.1, 0.38, 0.88, 0.2, 0.012, F.col('brass'), 'metal');
    F.ball(0.2, 0.8, 0.1, 0.05, F.col('brass'), 'metal');
  }
});
FURN({
  key: 'xanadu_court_wall_fountain', name: 'Tiled wall fountain', culture: 'xanadu', tier: 'court', type: 'fountain', setting: 'indoor',
  rooms: ['bath', 'court', 'garden', 'hall'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['ceramic', 'stone', 'gold', 'glass'],
  w: 1.4, d: 0.6, h: 2.0, variants: 1,
  build: function (F) {
    /* a turquoise-tiled back under an ogee arch of white marble, a gilt spout, the thin fall of water into a half-round
       basin */
    F.box(0, 0, -0.25, 1.4, 1.8, 0.1, 0, F.col('turquoiseStone'), 'tile');
    F.box(0, 1.8, -0.25, 1.4, 0.2, 0.12, 0, F.col('marbleWhite'), 'stone');
    for (const x of [-0.62, 0.62]) F.box(x, 0, -0.18, 0.16, 1.8, 0.06, 0, F.col('marbleWhite'), 'stone');
    F.cone(0, 1.25, -0.12, 0.06, 0.18, 0, F.col('gold'), 'gold');
    F.beam(0, 1.22, -0.06, 0, 0.5, -0.02, 0.03, 0.01, F.col('water'), 'glass');
    F.frustum(0, 0, 0, 0.24, 0.3, 0.5, 0, F.col('marbleWhite'), 'stone', 16);
    F.cyl(0, 0.46, 0, 0.27, 0.02, 0, F.col('water'), 'glass');
  }
});
/* ------------------------------------------------------------------ the Order of the Flashing Eye's pieces (settlements/flashing-eye
   FURNITURE.md "Pieces the catalog lacks", 2026-11-23): the Eye Post's platform (the 60 cm heliograph, the fire basket), the
   Ember's hearth, the Book's lectern, the Mirror School's bench, the Order's crimson banner, the Rim Watch's veils. No oil on the
   mountain: every flame here is the Ember's. The signal mirror, the signal lectern, the hour drum and the reader's seat are the
   Order of the Beacon's (below), shared */
FURN({
  key: 'xanadu_eye_heliograph', name: 'The Eye Post\'s heliograph', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'both',
  rooms: ['signals', 'roof', 'watch'], anchor: 'floor', clearance: { front: 1.2 },
  materials: ['stone', 'bronze', 'metal', 'timber'],
  w: 1.5, d: 1.3, h: 1.6, variants: 1,
  build: function (F) {
    /* a 60 cm disc of polished speculum bronze in a yoke on a stone pier, a second mirror on an arm behind it to turn the sun
       when it stands at the sender's back, a sighting vane with its crosswire out in front, and a shutter of bronze slats on a
       frame before the disc, worked by a lever */
    const st = F.shade('stoneSlate', -0.1), bz = F.col('bronzeOld'), face = F.shade('lead', 0.45), br = F.col('brass'), ir = F.col('iron');
    F.box(0, 0, -0.05, 0.6, 0.7, 0.6, 0, st, 'stone');
    F.box(0, 0.7, -0.05, 0.7, 0.06, 0.7, 0, F.shade(st, 0.08), 'stone');
    F.box(0, 0.76, -0.05, 0.8, 0.05, 0.1, 0, bz, 'bronze');
    for (const s of [-1, 1]) F.box(s * 0.37, 0.76, -0.05, 0.05, 0.5, 0.08, 0, bz, 'bronze');
    F.rod(-0.37, 1.2, -0.06, 0.37, 1.2, -0.06, 0.025, bz, 'bronze');
    F.ell(0, 1.2, -0.075, 0.32, 0.32, 0.045, 0, bz, 'bronze');
    F.ell(0, 1.2, -0.035, 0.29, 0.29, 0.014, 0, face, 'metal');
    F.ell(0, 1.2, -0.13, 0.08, 0.08, 0.05, 0, bz, 'bronze');
    F.rod(-0.25, 0.72, -0.3, -0.5, 1.06, -0.5, 0.02, ir, 'metal');
    F.ell(-0.53, 1.12, -0.53, 0.15, 0.15, 0.025, -Math.PI / 4, bz, 'bronze');
    F.ell(-0.515, 1.12, -0.515, 0.13, 0.13, 0.01, -Math.PI / 4, face, 'metal');
    F.rod(0, 0.74, 0.25, 0, 0.74, 0.6, 0.015, br, 'metal');
    F.box(0, 0.74, 0.6, 0.03, 0.62, 0.03, 0, br, 'metal');
    F.box(0, 1.2, 0.6, 0.18, 0.012, 0.012, 0, F.col('ink'), 'metal');
    F.box(0, 1.11, 0.6, 0.012, 0.18, 0.012, 0, F.col('ink'), 'metal');
    for (const s of [-1, 1]) F.box(s * 0.38, 0.76, 0.2, 0.04, 0.86, 0.04, 0, F.col('timberRoseDark'), 'wood');
    for (let i = 0; i < 6; i++) F.box(0, 0.92 + i * 0.105, 0.2, 0.72, 0.035, 0.06, 0, bz, 'bronze');
    F.box(0, 1.58, 0.2, 0.8, 0.04, 0.04, 0, F.col('timberRoseDark'), 'wood');
    F.rod(0.4, 0.95, 0.2, 0.6, 1.42, 0.32, 0.018, ir, 'metal');
    F.ball(0.6, 1.44, 0.32, 0.035, ir, 'metal');
  }
});
FURN({
  key: 'xanadu_fire_basket', name: 'The fire basket and its shutter', culture: 'xanadu', tier: 'common', type: 'brazier', setting: 'both',
  rooms: ['signals', 'roof', 'watch'], anchor: 'floor', clearance: { front: 1.0 },
  materials: ['metal', 'timber', 'emissive', 'foliage'],
  w: 1.3, d: 1.2, h: 1.6, variants: 1,
  build: function (F) {
    /* the night's answer: an iron basket of bars on a tall tripod, the juniper burning in it (lit from the Ember), a screen of
       hinged iron slats before it that the watcher opens and shuts with a lever (the shutter), juniper piled beside it */
    const ir = F.col('iron'), cz = -0.1;
    for (let i = 0; i < 3; i++) { const a = i * F.TAU / 3 + 0.5; F.rod(Math.cos(a) * 0.42, 0, cz + Math.sin(a) * 0.42, Math.cos(a) * 0.2, 0.78, cz + Math.sin(a) * 0.2, 0.025, ir, 'metal'); }
    const ring = (y, r) => { const p = []; for (let i = 0; i <= 16; i++) { const a = i * F.TAU / 16; p.push([Math.cos(a) * r, y, cz + Math.sin(a) * r]); } F.tube(p, 0.018, ir, 'metal'); };
    ring(0.78, 0.22); ring(1.28, 0.36);
    for (let i = 0; i < 10; i++) { const a = i * F.TAU / 10; F.rod(Math.cos(a) * 0.22, 0.78, cz + Math.sin(a) * 0.22, Math.cos(a) * 0.36, 1.28, cz + Math.sin(a) * 0.36, 0.012, ir, 'metal'); }
    F.dome(0, 0.82, cz, 0.24, 0.16, 0, F.col('ember'), 'glow');
    F.cone(0, 0.92, cz, 0.16, 0.34, 0, F.col('flame'), 'glow');
    for (const s of [-1, 1]) F.box(s * 0.52, 0, 0.44, 0.05, 1.55, 0.05, 0, ir, 'metal');
    for (let i = 0; i < 7; i++) F.box(0, 0.68 + i * 0.12, 0.44, 0.98, 0.08, 0.02, 0, F.shade(ir, 0.12), 'metal');
    F.box(0, 1.52, 0.44, 1.1, 0.04, 0.04, 0, ir, 'metal');
    F.rod(0.55, 1.0, 0.44, 0.6, 1.48, 0.54, 0.02, ir, 'metal');
    F.ball(0.6, 1.5, 0.54, 0.035, ir, 'metal');
    for (let i = 0; i < 5; i++) F.rod(-0.58, 0.05 + i * 0.07, -0.5 + (i % 2) * 0.06, -0.28, 0.05 + i * 0.07, -0.34 + (i % 2) * 0.04, 0.045, F.col('timberRoseDark'), 'wood');
    for (const [x, z] of [[-0.5, -0.42], [-0.38, -0.36], [-0.44, -0.5]]) F.ball(x, 0.42, z, 0.09, F.col('leafDark'), 'leafy');
  }
});
FURN({
  key: 'xanadu_ember_hearth', name: 'The Ember\'s hearth', culture: 'xanadu', tier: 'court', type: 'altar', setting: 'indoor',
  rooms: ['shrine', 'temple', 'hall'], anchor: 'floor', clearance: { front: 1.4 },
  materials: ['stone', 'gold', 'metal', 'emissive'],
  w: 1.8, d: 1.6, h: 2.8, variants: 1,
  build: function (F) {
    /* the fire carried down from the vent once a year: a gilt bronze bowl on a stepped altar of basalt under a copper hood and
       its flue, the tongs leant on the altar, the brass lantern the fire is carried in standing on the lowest step */
    const ba = F.shade('stoneSlate', -0.3), cu = F.shade('ember', -0.35), ir = F.col('iron');
    F.box(0, 0, 0, 1.8, 0.25, 1.6, 0, ba, 'stone');
    F.box(0, 0.25, 0, 1.4, 0.3, 1.2, 0, F.shade(ba, 0.05), 'stone');
    F.box(0, 0.55, 0, 1.0, 0.3, 0.8, 0, ba, 'stone');
    F.frustum(0, 0.85, 0, 0.2, 0.42, 0.28, 0, F.col('gold'), 'gold', 16);
    F.cyl(0, 1.09, 0, 0.44, 0.04, 0, F.col('goldDark'), 'gold');
    F.dome(0, 1.08, 0, 0.36, 0.12, 0, F.col('ember'), 'glow');
    F.cone(0, 1.12, 0, 0.22, 0.45, 0, F.col('flame'), 'glow');
    for (const [x, z] of [[-0.44, -0.34], [0.44, -0.34], [0.44, 0.34], [-0.44, 0.34]]) F.rod(x, 0.85, z, x * 1.05, 1.88, z * 1.05, 0.018, ir, 'metal');
    F.frustum(0, 1.85, 0, 0.66, 0.2, 0.55, 0, cu, 'metal', 12);
    F.cyl(0, 2.4, 0, 0.18, 0.4, 0, cu, 'metal');
    for (const dz of [-0.03, 0.03]) F.rod(0.62, 0.55, 0.45 + dz, 0.78, 1.25, 0.42 + dz, 0.012, ir, 'metal');
    F.cyl(-0.65, 0.25, 0.48, 0.09, 0.22, 0, F.col('brass'), 'metal');
    F.cone(-0.65, 0.47, 0.48, 0.1, 0.1, 0, F.col('brass'), 'metal');
    F.ball(-0.65, 0.36, 0.575, 0.035, F.col('flame'), 'glow');
  }
});
FURN({
  key: 'xanadu_book_lectern', name: 'The Book of Breaths on its lectern', culture: 'xanadu', tier: 'common', type: 'desk', setting: 'indoor',
  rooms: ['library', 'shrine'], anchor: 'floor', clearance: { front: 1.0 },
  materials: ['lacquer', 'cloth', 'metal', 'bronze', 'ceramic', 'timber'],
  w: 1.5, d: 0.9, h: 1.4, variants: 1,
  build: function (F) {
    /* the great book of the vent's breaths, open and chained on a sloped crimson lectern; the water clock that times the
       entries on its stand at the left, a pot of brushes on a pedestal at the right */
    const lq = F.col('lacquerRed');
    F.box(0, 0, -0.1, 0.52, 0.06, 0.52, 0, F.col('lacquerBlack'), 'lacquer');
    F.box(0, 0.06, -0.1, 0.16, 0.94, 0.16, 0, lq, 'lacquer');
    F.beam(0, 1.0, -0.36, 0, 1.16, 0.14, 0.74, 0.05, lq, 'lacquer');
    F.beam(0, 1.04, -0.33, 0, 1.2, 0.11, 0.62, 0.05, F.col('paper'), 'cloth');
    F.box(0, 1.17, -0.11, 0.02, 0.02, 0.46, 0, F.col('clothMaroon'), 'cloth');
    F.tube([[0.3, 1.12, -0.1], [0.24, 0.86, -0.04], [0.08, 0.66, -0.1]], 0.01, F.col('iron'), 'metal');
    F.box(-0.55, 0, 0, 0.3, 0.72, 0.3, 0, F.col('timberRoseDark'), 'wood');
    F.frustum(-0.55, 0.72, 0, 0.1, 0.13, 0.2, 0, F.col('bronzeOld'), 'bronze', 12);
    F.rod(-0.55, 0.92, 0, -0.55, 1.02, 0, 0.02, F.col('bronzeOld'), 'bronze');
    F.frustum(-0.55, 1.02, 0, 0.08, 0.12, 0.16, 0, F.col('bronzeOld'), 'bronze', 12);
    F.cyl(0.55, 0, 0, 0.12, 0.76, 0, F.col('timberRose'), 'wood');
    F.cyl(0.55, 0.76, 0, 0.07, 0.14, 0, F.col('clayCeladon'), 'ceramic');
    for (const [dx, dz] of [[-0.03, -0.02], [0.03, 0.02], [0.02, -0.03], [-0.02, 0.03]]) F.rod(0.55 + dx, 0.8, dz, 0.55 + dx * 2.2, 1.06, dz * 2.2, 0.008, F.col('timberRoseLight'), 'wood');
  }
});
FURN({
  key: 'xanadu_mirror_bench', name: 'The mirror bench', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['workshop', 'school'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['timber', 'stone', 'metal', 'bronze', 'cloth', 'glass'],
  w: 2.0, d: 0.8, h: 1.4, variants: 1,
  build: function (F) {
    /* the Mirror School's bench: a grinding wheel on its axle with its crank, the silvering trough, speculum blanks laid in
       felt, rouge and pitch in their boxes, the tools hung on the board behind */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), ir = F.col('iron');
    for (const [x, z] of [[-0.92, -0.3], [0.92, -0.3], [0.92, 0.32], [-0.92, 0.32]]) F.box(x, 0, z, 0.07, 0.8, 0.07, 0, dk, 'wood');
    F.box(0, 0.8, 0, 2.0, 0.06, 0.76, 0, wd, 'wood');
    F.box(0, 0.8, -0.38, 2.0, 0.6, 0.04, 0, dk, 'wood');
    for (const s of [-1, 1]) F.box(-0.62 + s * 0.1, 0.86, 0, 0.04, 0.22, 0.3, 0, dk, 'wood');
    F.rod(-0.68, 1.06, 0, -0.56, 1.06, 0, 0.18, F.shade('stoneSlate', 0.15), 'stone');
    F.rod(-0.74, 1.06, 0, -0.4, 1.06, 0, 0.015, ir, 'metal');
    F.rod(-0.4, 1.06, 0, -0.4, 0.96, 0.08, 0.012, ir, 'metal');
    F.box(0.1, 0.86, 0.05, 0.6, 0.12, 0.35, 0, F.col('lead'), 'metal');
    F.box(0.1, 0.97, 0.05, 0.54, 0.01, 0.29, 0, F.shade('lead', 0.5), 'glass');
    F.box(0.64, 0.86, 0.12, 0.42, 0.03, 0.4, 0, F.col('clothMaroon'), 'cloth');
    F.cyl(0.56, 0.89, 0.06, 0.1, 0.02, 0, F.col('bronzeOld'), 'bronze');
    F.cyl(0.74, 0.89, 0.2, 0.08, 0.02, 0, F.col('bronzeOld'), 'bronze');
    F.box(0.82, 0.86, -0.22, 0.14, 0.08, 0.12, 0, F.col('wax'), 'wood');
    F.box(0.6, 0.86, -0.22, 0.14, 0.08, 0.12, 0, F.col('soot'), 'wood');
    for (let i = 0; i < 5; i++) F.rod(-0.2 + i * 0.22, 1.32, -0.34, -0.2 + i * 0.22, 1.02, -0.33, 0.01, i % 2 ? F.col('brass') : ir, 'metal');
  }
});
FURN({
  key: 'xanadu_crimson_banner', name: 'Banner of the Order of the Flashing Eye', culture: 'xanadu', tier: 'court', type: 'banner', setting: 'indoor',
  rooms: ['shrine', 'audience', 'chamber', 'lobby', 'hall'], anchor: 'wall', hung: 'top', clearance: { front: 0.6 },
  materials: ['timber', 'cloth', 'metal'],
  w: 1.1, d: 0.12, h: 1.9, variants: 1,
  build: function (F) {
    /* crimson silk hung from a red lacquer rod with gilt finials (the hem rule: hung from its top, its hem 1.1 m over the floor;
       the owner, 2026-11-16 and 11-17; redrawn from the floor stand it was at the 2026-11-24 merge, as the Beacon's banner was):
       the eight-spoked wheel in gold with an open eye at its hub, rayed in saffron, a gold border. Drawn from y 0 (the hem) to
       the rod, flat on the wall */
    const lq = F.col('lacquerRed'), g = F.col('gold'), gd = F.col('goldDark'), cr = F.shade('clothMaroon', 0.22), cy = 0.92, z = 0.0;
    F.box(0, 0.04, -0.03, 1.0, 1.74, 0.03, 0, F.col('clothGoldBand'), 'cloth');
    F.box(0, 0.12, -0.012, 0.88, 1.58, 0.01, 0, cr, 'cloth');
    for (let i = 0; i < 8; i++) { const a = i * Math.PI / 4; F.rod(0, cy, z, Math.cos(a) * 0.27, cy + Math.sin(a) * 0.27, z, 0.013, gd, 'cloth'); }
    const rim = []; for (let i = 0; i <= 24; i++) { const a = i * Math.PI / 12; rim.push([Math.cos(a) * 0.28, cy + Math.sin(a) * 0.28, z]); }
    F.tube(rim, 0.016, gd, 'cloth');
    for (let i = 0; i < 12; i++) { const a = i * Math.PI / 6 + Math.PI / 12; F.rod(Math.cos(a) * 0.33, cy + Math.sin(a) * 0.33, z, Math.cos(a) * 0.41, cy + Math.sin(a) * 0.41, z, 0.011, F.col('clothSaffron'), 'cloth'); }
    F.ell(0, cy, z + 0.005, 0.12, 0.06, 0.008, 0, F.col('clothIvory'), 'cloth');
    F.ell(0, cy, z + 0.012, 0.042, 0.042, 0.006, 0, F.col('ink'), 'cloth');
    F.box(0, 1.78, -0.03, 1.1, 0.06, 0.06, 0, lq, 'wood');
    for (const x of [-0.56, 0.56]) F.ball(x, 1.81, -0.03, 0.04, g, 'metal');
    F.box(0, 1.84, -0.05, 0.03, 0.06, 0.02, 0, F.col('iron'), 'metal');
  }
});
FURN({
  key: 'xanadu_veil_rack', name: 'Rack of the Rim Watch\'s veils', culture: 'xanadu', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['dormitory', 'store', 'lobby', 'guard', 'bedroom', 'watch'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'cloth', 'ceramic', 'glass'],
  w: 1.4, d: 0.45, h: 1.8, variants: 1,
  build: function (F) {
    /* the professed's crimson veils, worn on the rim against the fumes, hung on pegs along a board; the basin they are wet in
       before a watch on its stand at the right */
    const dk = F.col('timberRoseDark'), cr = F.shade('clothMaroon', 0.22);
    F.box(0, 0.9, -0.2, 1.4, 0.8, 0.05, 0, dk, 'wood');
    F.box(0, 1.55, -0.19, 1.4, 0.1, 0.07, 0, F.col('timberRose'), 'wood');
    for (let i = 0; i < 4; i++) { const x = -0.55 + i * 0.23;
      F.rod(x, 1.6, -0.15, x, 1.62, -0.05, 0.018, F.col('timberRoseLight'), 'wood');
      F.box(x, 0.95, -0.13, 0.2, 0.62, 0.02, 0, F.shade(cr, (i % 2) * 0.06), 'cloth');
      F.box(x, 1.5, -0.11, 0.22, 0.1, 0.06, 0, cr, 'cloth'); }
    F.box(0.5, 0, 0, 0.36, 0.7, 0.36, 0, dk, 'wood');
    F.frustum(0.5, 0.7, 0, 0.12, 0.17, 0.12, 0, F.col('clayCeladon'), 'ceramic', 12);
    F.cyl(0.5, 0.79, 0, 0.15, 0.01, 0, F.col('water'), 'glass');
  }
});
FURN({
  key: 'xanadu_common_relic_crate', name: 'Sealed relic crate', culture: 'xanadu', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['vault', 'archive'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'metal', 'cloth'],
  w: 1.2, d: 0.8, h: 0.8, variants: 3, variantDims: [{ w: 1.2, d: 0.8, h: 0.8 }, { w: 0.8, d: 0.6, h: 0.6 }, { w: 1.8, d: 0.9, h: 0.9 }],
  build: function (F) {
    /* a plank crate banded in iron, its lid nailed down and sealed in red wax across the seam, the register's tag (the
       designation) stencilled on its face; three sizes */
    const D = [{ w: 1.2, d: 0.8, h: 0.8 }, { w: 0.8, d: 0.6, h: 0.6 }, { w: 1.8, d: 0.9, h: 0.9 }][F.variant] || { w: 1.2, d: 0.8, h: 0.8 };
    const wood = F.shade(F.col('timberRose'), 0.08);
    F.box(0, 0, 0, D.w, D.h, D.d, 0, wood, 'wood');
    for (const k of [-0.36, 0.36]) F.box(k * D.w, 0, 0, 0.06, D.h + 0.01, D.d + 0.02, 0, F.col('iron'), 'metal');
    F.box(0, D.h * 0.45, 0, D.w + 0.02, 0.06, D.d + 0.02, 0, F.col('iron'), 'metal');
    F.cyl(0, D.h, D.d / 2 - 0.02, 0.06, 0.015, 0, F.col('wax'), 'cloth');
    F.box(0, D.h * 0.62, D.d / 2 + 0.006, D.w * 0.36, D.h * 0.16, 0.004, 0, F.col('paper'), 'cloth');
    F.box(0, D.h * 0.66, D.d / 2 + 0.009, D.w * 0.26, D.h * 0.05, 0.002, 0, F.col('ink'), 'cloth');
  }
});
/* ======================================================================
   Erewhon's citadel: the Sultan's court in the register of Kubla Khan (settlements/xanadu/citadel/FURNISHING.md, 2026-11-16;
   the owner: "the xanadu citadel desperately needs some fancy furniture"). The stately pleasure-dome in little (the state bed's
   baldachin, the throne's canopy, the gold model on the feast tables), the caves of ice (the sorbet table's grotto), the sinuous
   rills (the salsabil's rippled chute and its rill), the damsel with a dulcimer (the santur, the musicians' dais), Mount Abora
   and the gardens on the hangings; Tibetan massing, Mughal, Turkish and Persian detail (LORE 6.13), gold on everything the
   Sultan touches. The Sultan is carried and very fat: the Great Divan has its own steps, the hoist takes him from bath to bed.
   WALL HANGINGS HANG HIGH (the owner, 2026-11-16: "make sure wall hangings dont wind up near ground"): every hanging here is a
   wall piece that STANDS at the floor and draws its own cloth from its hem up (hem 1.1-1.5 m), never a top-hung cloth that a
   tall room drops toward the floor; settlements/xanadu/citadel/furnish_census.js fails any hanging whose lowest point is under
   1 m. The hangings' pictures are PAINTED STAND-INS (canvas decals) for the generated tapestries owed in
   core/materials/PROMPTS-NEEDED.md section 57; each decal key is its texture id, and each picture keeps the image's aspect
   (2:3, 3:2, 1:1), so a delivered image replaces the painting unstretched: kits/catalog/materials.json "decals" lists all ten,
   tools/textures/pack.py kits/catalog packs each once delivered, and core/catalog's F.decal shows it on Erewhon and the sheet.
   The rooms lists name the citadel's room kinds (xc_*, kits/interiors/sets/xanadu-citadel.js), which take ONLY the pieces
   that list them (no aliases): the curation of every room is the rooms lists here and the table at the end of this section.
   ====================================================================== */
/* the hangings' pictures, painted on a canvas until the generated tapestries arrive (PROMPTS-NEEDED section 57):
   0 the pleasure-dome above the river Alph, 1 the caves of ice, 2 the damsel with a dulcimer before Mount Abora,
   3 the gardens bright with sinuous rills. g a 2D context, w x h its pixels, P the palette (css strings) */
const XAN_KUBLA_NAMES = ['pleasure-dome', 'caves-of-ice', 'damsel-dulcimer', 'sinuous-rills'];
/* the texture ids: the hangings are 2:3 portrait panels (patterns/xanadu/hanging-*), the great tapestries 3:2 landscape (tapestry-*) */
const XAN_KUBLA_ID = (kind, v) => 'patterns/xanadu/' + kind + '-' + XAN_KUBLA_NAMES[v];
function xanKublaPaint(g, w, h, v, P) {
  const S = Math.min(w, h * 0.667), b = Math.max(4, Math.round(Math.min(w, h) * 0.07)), X = (f) => b * 1.6 + f * (w - b * 3.2), Y = (f) => b * 1.6 + f * (h - b * 3.2);
  g.fillStyle = P.gold; g.fillRect(0, 0, w, h);
  g.fillStyle = P.maroon; g.fillRect(b * 0.4, b * 0.4, w - b * 0.8, h - b * 0.8);
  g.fillStyle = P.gold; for (let i = 0; i < 12; i++) { g.beginPath(); g.arc(b * 0.9, b + i * (h - 2 * b) / 11, b * 0.28, 0, 6.283); g.arc(w - b * 0.9, b + i * (h - 2 * b) / 11, b * 0.28, 0, 6.283); g.fill(); }
  const field = [P.night, P.iceDeep, P.night, P.cream][v] || P.night;
  g.fillStyle = field; g.fillRect(b * 1.6, b * 1.6, w - b * 3.2, h - b * 3.2);
  const dome = (cx, cy, r, col) => { g.fillStyle = col; g.beginPath(); g.moveTo(cx - r, cy); g.quadraticCurveTo(cx - r, cy - r * 1.3, cx, cy - r * 1.7); g.quadraticCurveTo(cx + r, cy - r * 1.3, cx + r, cy); g.fill();
    g.fillRect(cx - r * 1.1, cy, r * 2.2, r * 0.9); g.fillStyle = P.gold; g.fillRect(cx - r * 1.1, cy - r * 0.05, r * 2.2, r * 0.12); g.fillRect(cx - r * 0.04, cy - r * 2.1, r * 0.08, r * 0.45); };
  const river = (y0, y1, wid, col) => { g.strokeStyle = col; g.lineWidth = wid; g.beginPath(); g.moveTo(X(0.5), y0);
    for (let k = 1; k <= 6; k++) { const t = k / 6; g.quadraticCurveTo(X(k % 2 ? 0.15 : 0.85), y0 + (y1 - y0) * (t - 1 / 12), X(0.5), y0 + (y1 - y0) * t); } g.stroke(); };
  const cypress = (cx, cy, s) => { g.fillStyle = P.cypress; g.beginPath(); g.moveTo(cx, cy - s * 2.4); g.quadraticCurveTo(cx + s * 0.5, cy - s, cx, cy); g.quadraticCurveTo(cx - s * 0.5, cy - s, cx, cy - s * 2.4); g.fill(); };
  if (v === 0) {        /* "a stately pleasure-dome decree": the dome on its terrace, walls and towers girdled round, the river below */
    g.fillStyle = P.gold; g.beginPath(); g.arc(X(0.8), Y(0.1), S * 0.05, 0, 6.283); g.fill();
    g.fillStyle = P.wash; g.fillRect(X(0.05), Y(0.48), X(0.95) - X(0.05), h * 0.05);
    for (const f of [0.05, 0.27, 0.73, 0.95]) g.fillRect(X(f) - S * 0.025, Y(0.36), S * 0.05, Y(0.53) - Y(0.36));
    dome(X(0.5), Y(0.42), S * 0.17, P.wash); dome(X(0.5), Y(0.4), S * 0.11, P.turq);
    river(Y(0.56), Y(0.96), Math.max(2, S * 0.05), P.turq);
    for (const f of [0.18, 0.82]) cypress(X(f), Y(0.7), S * 0.06);
    g.fillStyle = P.black; g.beginPath(); g.arc(X(0.5), Y(1), S * 0.12, 3.14, 6.283); g.fill();
  } else if (v === 1) { /* "a sunny pleasure-dome with caves of ice": the dome in sun over arches of ice, icicles hanging */
    g.fillStyle = P.gold; g.beginPath(); g.arc(X(0.5), Y(0.12), S * 0.09, 0, 6.283); g.fill();
    dome(X(0.5), Y(0.38), S * 0.14, P.wash);
    for (let i = 0; i < 3; i++) { const cx = X(0.2 + i * 0.3), r = S * 0.13; g.fillStyle = P.ice; g.beginPath(); g.arc(cx, Y(0.75), r, 3.14, 6.283); g.fill();
      g.fillStyle = P.night; g.beginPath(); g.arc(cx, Y(0.76), r * 0.62, 3.14, 6.283); g.fill();
      g.fillStyle = P.ice; for (let k = -2; k <= 2; k++) { g.beginPath(); g.moveTo(cx + k * r * 0.22 - r * 0.06, Y(0.76) - r * 0.6); g.lineTo(cx + k * r * 0.22 + r * 0.06, Y(0.76) - r * 0.6); g.lineTo(cx + k * r * 0.22, Y(0.76) - r * (0.2 + 0.1 * (k & 1))); g.fill(); } }
    g.fillStyle = P.ice; g.fillRect(X(0), Y(0.76), X(1) - X(0), Y(1) - Y(0.76));
  } else if (v === 2) { /* "a damsel with a dulcimer ... singing of Mount Abora": the mountain under the stars, the maid seated playing */
    g.fillStyle = P.gold; for (let i = 0; i < 14; i++) { g.beginPath(); g.arc(X(((i * 37) % 100) / 100), Y(((i * 53) % 40) / 100), Math.max(1, S * 0.008), 0, 6.283); g.fill(); }
    g.fillStyle = P.violet; g.beginPath(); g.moveTo(X(0), Y(0.7)); g.lineTo(X(0.42), Y(0.22)); g.lineTo(X(0.58), Y(0.34)); g.lineTo(X(1), Y(0.72)); g.lineTo(X(1), Y(1)); g.lineTo(X(0), Y(1)); g.fill();
    g.fillStyle = P.wash; g.beginPath(); g.moveTo(X(0.36), Y(0.29)); g.lineTo(X(0.42), Y(0.22)); g.lineTo(X(0.48), Y(0.27)); g.fill();
    g.fillStyle = P.saffron; g.beginPath(); g.ellipse(X(0.5), Y(0.82), S * 0.16, h * 0.08, 0, 0, 6.283); g.fill();
    g.fillStyle = P.rose; g.beginPath(); g.moveTo(X(0.43), Y(0.8)); g.lineTo(X(0.5), Y(0.56)); g.lineTo(X(0.57), Y(0.8)); g.fill();
    g.fillStyle = P.skin; g.beginPath(); g.arc(X(0.5), Y(0.53), S * 0.04, 0, 6.283); g.fill();
    g.fillStyle = P.gold; g.beginPath(); g.moveTo(X(0.36), Y(0.86)); g.lineTo(X(0.64), Y(0.86)); g.lineTo(X(0.6), Y(0.92)); g.lineTo(X(0.4), Y(0.92)); g.fill();
  } else {              /* "gardens bright with sinuous rills, where blossomed many an incense-bearing tree": the chahar bagh */
    g.fillStyle = P.green; for (const fx of [0, 0.55]) for (const fy of [0, 0.55]) g.fillRect(X(fx + 0.02), Y(fy + 0.02), X(0.43) - X(0), Y(0.43) - Y(0));
    g.strokeStyle = P.turq; g.lineWidth = Math.max(2, S * 0.035); g.beginPath(); g.moveTo(X(0.5), Y(0)); g.lineTo(X(0.5), Y(1)); g.moveTo(X(0), Y(0.5)); g.lineTo(X(1), Y(0.5)); g.stroke();
    g.fillStyle = P.turq; g.beginPath(); g.arc(X(0.5), Y(0.5), S * 0.07, 0, 6.283); g.fill();
    g.lineWidth = Math.max(1, S * 0.012); for (const fx of [0.22, 0.78]) for (const fy of [0.22, 0.78]) { g.beginPath(); g.moveTo(X(fx - 0.15), Y(fy));
      for (let k = 1; k <= 4; k++) g.quadraticCurveTo(X(fx - 0.15 + (k - 0.5) * 0.075), Y(fy + (k % 2 ? 0.06 : -0.06)), X(fx - 0.15 + k * 0.075), Y(fy)); g.stroke(); }
    for (const fx of [0.12, 0.32, 0.68, 0.88]) for (const fy of [0.14, 0.62]) cypress(X(fx), Y(fy + 0.2), S * 0.035);
    g.fillStyle = P.rose; for (let i = 0; i < 24; i++) { g.beginPath(); g.arc(X(((i * 29) % 100) / 100), Y(((i * 61) % 100) / 100), Math.max(1, S * 0.012), 0, 6.283); g.fill(); }
  }
}
const XAN_KUBLA_PAL = (F) => ({ gold: F.css(F.col('gold')), maroon: F.css(F.col('clothMaroon')), night: F.css(F.col('nightBlue')), iceDeep: F.css(F.col('iceDeep')),
  ice: F.css(F.col('ice')), cream: F.css(F.col('silkCream')), wash: F.css(F.col('pearl')), turq: F.css(F.col('clothTurquoise')), cypress: F.css(F.col('cypress')),
  black: F.css(F.col('lacquerBlack')), violet: F.css(F.col('violet')), saffron: F.css(F.col('clothSaffron')), rose: F.css(F.col('silkRose')), skin: F.css(F.col('umber')), green: F.css(F.col('peacockGreen')) });
/* THE DELIVERED PICTURES (2026-11-17): the owner's Codex panels, installed in the library and packed for the two Xanadu pages that
   draw the citadel as KMAT.pack('xanadu-pics') (settlements/xanadu/citadel/materials.json; family 'pic-' + the id's last part,
   its dots as dashes). A hanging's decal paints its picture when the page carries it, at the picture's own resolution (the canvas
   is grown to the image before the texture is made), and the painted stand-in where it does not (the catalog sheet, another world,
   node). A picture still decoding when the decal is first painted is drawn in when it lands, and the decal's texture told to
   upload again (the decal's material by its key in the engine's decal cache). A stop-gap for the engine's own image decals,
   owed in core/catalog (KNOWN_ISSUES). */
const XAN_PIC = {};
function xanPicFam(key) { return 'pic-' + String(key).split('/').pop().replace(/\./g, '-'); }
function xanPicDraw(g, img) {
  const c = g.canvas; if (!c) return;
  if (c.width !== img.naturalWidth || c.height !== img.naturalHeight) { c.width = img.naturalWidth; c.height = img.naturalHeight; }
  g.drawImage(img, 0, 0, c.width, c.height);
}
function xanPicPaint(g, w, h, key) {
  if (typeof KMAT === 'undefined' || !KMAT.packed || !g || !g.canvas) return false;
  const fam = xanPicFam(key), E = KMAT.packed('xanadu-pics', fam);
  if (!E || !E.map) return false;
  let P = XAN_PIC[fam];
  if (!P) {
    P = XAN_PIC[fam] = { img: new Image(), wait: [] };
    P.img.onload = function () {
      for (const q of P.wait) { xanPicDraw(q.g, P.img);
        const m = (typeof _texCache !== 'undefined') ? _texCache.get(q.key) : null; if (m && m.map) m.map.needsUpdate = true; }
      P.wait.length = 0;
    };
    P.img.src = E.map;
  }
  if (P.img.complete && P.img.naturalWidth) { xanPicDraw(g, P.img); return true; }
  P.wait.push({ g: g, key: key });
  return false;
}
/* a plain stand-in for a picture still owed: the border, a field and a gilt medallion */
function xanPicStandIn(g, w, h, P, field) {
  const b = Math.max(4, Math.round(Math.min(w, h) * 0.07));
  g.fillStyle = P.gold; g.fillRect(0, 0, w, h); g.fillStyle = P.maroon; g.fillRect(b * 0.4, b * 0.4, w - b * 0.8, h - b * 0.8);
  g.fillStyle = field; g.fillRect(b * 1.6, b * 1.6, w - b * 3.2, h - b * 3.2);
  g.fillStyle = P.gold; g.beginPath(); g.arc(w / 2, h / 2, Math.min(w, h) * 0.18, 0, 6.283); g.fill();
  g.fillStyle = P.turq; g.beginPath(); g.arc(w / 2, h / 2, Math.min(w, h) * 0.11, 0, 6.283); g.fill();
}
/* a hanging that stands on the floor and hangs its cloth from hem to rod: the rod's brackets carry it at the top (h), the cloth
   (cloth tall) clears the floor by h - cloth - 0.12. o: {w, cloth, design, fringe} */
function xanHangHigh(F, o) {
  const W = o.w, top = o.h, cloth = o.cloth, hem = top - 0.12 - cloth, zb = -o.d / 2;
  F.rod(-W / 2 + 0.06, top - 0.06, zb + 0.06, W / 2 - 0.06, top - 0.06, zb + 0.06, 0.025, F.col('gold'), 'gold');
  for (const s of [-1, 1]) { F.ball(s * (W / 2 - 0.05), top - 0.06, zb + 0.06, 0.045, F.col('gold'), 'gold'); F.box(s * (W / 2 - 0.15), top - 0.14, zb + 0.035, 0.05, 0.14, 0.07, 0, F.col('goldDark'), 'gold'); }
  F.box(0, hem, zb + 0.035, W, cloth, 0.02, 0, F.col('clothMaroon'), 'cloth');
  F.decal(0, hem + 0.05, zb + 0.06, W - 0.1, cloth - 0.1, 0, o.key, function (g, cw, ch) { if (!xanPicPaint(g, cw, ch, o.key)) o.paint(g, cw, ch); }, 'cloth');
  if (o.fringe !== false) for (let i = 0; i < Math.round(W / 0.08); i++) F.box(-W / 2 + 0.04 + i * 0.08, hem - 0.1, zb + 0.035, 0.012, 0.1, 0.012, 0, F.col('gold'), 'gold');
}
FURN({
  key: 'xanadu_court_kubla_hanging', name: 'Hanging of the pleasure-dome (four designs)', culture: 'xanadu', tier: 'court', type: 'banner', role: 'kubla_hanging', setting: 'indoor',
  rooms: ['xc_audience', 'xc_reception', 'xc_dining', 'xc_dayroom', 'xc_family', 'xc_bedchamber', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_music', 'xc_study', 'xc_chancery', 'xc_divan', 'xc_gifts', 'xc_hall', 'xc_loggia', 'xc_bath', 'xc_treasury'],
  anchor: 'wall', clearance: {}, materials: ['cloth', 'gold'],
  w: 1.6, d: 0.12, h: 3.7, variants: 4, variantNames: ['the pleasure-dome', 'the caves of ice', 'the damsel with a dulcimer', 'the sinuous rills'], task: [],
  build: function (F) {
    /* the picture 1.5 x 2.25 (2:3), the hem 1.23 m off the floor */
    const v = F.variant | 0, P = XAN_KUBLA_PAL(F);
    xanHangHigh(F, { w: 1.6, d: 0.12, h: 3.7, cloth: 2.35, key: XAN_KUBLA_ID('hanging', v), paint: function (g, cw, ch) { xanKublaPaint(g, cw, ch, v, P); } });
  }
});
FURN({
  key: 'xanadu_court_kubla_tapestry', name: 'Great tapestry of the pleasure-dome (four designs)', culture: 'xanadu', tier: 'court', type: 'banner', role: 'kubla_tapestry', setting: 'indoor',
  rooms: ['xc_audience', 'xc_reception', 'xc_dining', 'xc_dayroom', 'xc_bedchamber', 'xc_divan', 'xc_gifts', 'xc_hall', 'xc_loggia', 'xc_music', 'xc_bath'],
  anchor: 'wall', clearance: {}, materials: ['cloth', 'gold'],
  w: 4.0, d: 0.14, h: 4.35, variants: 4, variantNames: ['the pleasure-dome', 'the caves of ice', 'the damsel with a dulcimer', 'the sinuous rills'], task: [],
  build: function (F) {
    /* the picture 3.9 x 2.6 (3:2), the hem 1.53 m off the floor */
    const v = F.variant | 0, P = XAN_KUBLA_PAL(F);
    xanHangHigh(F, { w: 4.0, d: 0.14, h: 4.35, cloth: 2.7, key: XAN_KUBLA_ID('tapestry', v), paint: function (g, cw, ch) { xanKublaPaint(g, cw, ch, v, P); } });
  }
});
/* the sultans of the house, woven (the owner's Codex portraits, 2026-11-17): five designs, each placement drawing its own from the
   piece's seed, so a hall of them is not all one sultan */
const XAN_SULTANS = ['staff', 'triumphant', 'pensive', 'poet', 'sitar'];
FURN({
  key: 'xanadu_court_sultan_portrait', name: 'Woven portrait of a sultan of the house (five designs)', culture: 'xanadu', tier: 'court', type: 'banner', role: 'sultan_portrait', setting: 'indoor',
  rooms: ['xc_audience', 'xc_reception', 'xc_dining', 'xc_dayroom', 'xc_divan', 'xc_gifts', 'xc_hall', 'xc_loggia'],
  anchor: 'wall', clearance: {}, materials: ['cloth', 'gold'],
  w: 1.3, d: 0.12, h: 3.3, variants: 5, variantNames: ['with crescent staff', 'in triumph', 'pensive', 'writing poetry', 'playing a sitar'], task: [],
  build: function (F) {
    /* the picture 1.2 x 1.8 (2:3), the hem 1.28 m off the floor */
    const v = ((F.variant | 0) + Math.floor(F.rnd() * 5)) % 5, P = XAN_KUBLA_PAL(F);
    xanHangHigh(F, { w: 1.3, d: 0.12, h: 3.3, cloth: 1.9, key: 'patterns/xanadu/portrait-sultan-' + XAN_SULTANS[v], paint: function (g, cw, ch) { xanPicStandIn(g, cw, ch, P, P.cream); } });
  }
});
/* the envoys' gifts: hangings from far lands, hung where the gifts and the envoys are (the Hall and the Gallery of Gifts, the
   Vizier's study, the guest apartments), so they turn up now and then and not in every hall: easter eggs (the owner, 2026-11-17:
   "we can have an easter egg or two as well"), the Ancient Mariner, Butler's Erewhon, Caves of Qud and Kenshi told as Mughal
   miniatures (core/materials/PROMPTS-NEEDED.md section 58) */
const XAN_EASTER = ['mariner-albatross', 'mariner-spectre-ship', 'mariner-ice', 'erewhon-statues', 'erewhon-musical-banks', 'erewhon-machines',
  'salt-marsh-village', 'mutant-scholar', 'rust-spindle', 'shell-caravan', 'wanderer-bones'];
FURN({
  key: 'xanadu_court_envoy_hanging', name: 'An envoy\'s gift: a hanging from far lands (eleven designs)', culture: 'xanadu', tier: 'court', type: 'banner', role: 'envoy_hanging', setting: 'indoor',
  rooms: ['xc_gifts', 'xc_study', 'xc_guest'],
  anchor: 'wall', clearance: {}, materials: ['cloth', 'gold'],
  w: 1.6, d: 0.12, h: 3.7, variants: 11, task: [],
  build: function (F) {
    /* the picture 1.5 x 2.25 (2:3), the hem 1.23 m off the floor, as the Kubla Khan hangings */
    const v = ((F.variant | 0) + Math.floor(F.rnd() * 11)) % 11, P = XAN_KUBLA_PAL(F);
    xanHangHigh(F, { w: 1.6, d: 0.12, h: 3.7, cloth: 2.35, key: 'patterns/easter/' + XAN_EASTER[v], paint: function (g, cw, ch) { xanPicStandIn(g, cw, ch, P, P.night); } });
  }
});
FURN({
  key: 'xanadu_court_envoy_tapestry', name: 'An envoy\'s gift: travellers crossing the desert of ruins', culture: 'xanadu', tier: 'court', type: 'banner', role: 'envoy_tapestry', setting: 'indoor',
  rooms: ['xc_gifts', 'xc_reception'],
  anchor: 'wall', clearance: {}, materials: ['cloth', 'gold'],
  w: 4.0, d: 0.14, h: 3.9, variants: 1, task: [],
  build: function (F) {
    /* the owner's Kenshi reference as a Mughal panel (16:9): the picture 3.9 x 2.19, the hem 1.4 m off the floor */
    const P = XAN_KUBLA_PAL(F);
    xanHangHigh(F, { w: 4.0, d: 0.14, h: 3.9, cloth: 2.29, key: 'patterns/easter/desert-ruins', paint: function (g, cw, ch) { xanPicStandIn(g, cw, ch, P, P.cream); } });
  }
});
FURN({
  key: 'xanadu_court_suzani', name: 'Suzani of blossoms (embroidered hanging)', culture: 'xanadu', tier: 'court', type: 'banner', role: 'suzani', setting: 'indoor',
  rooms: ['xc_harem', 'xc_cage', 'xc_guest', 'xc_family', 'xc_dorm', 'xc_bedchamber', 'xc_dayroom', 'xc_wardrobe', 'xc_chancery', 'xc_study'],
  anchor: 'wall', clearance: {}, materials: ['cloth', 'gold'],
  w: 2.0, d: 0.1, h: 3.3, variants: 2, variantNames: ['ivory ground', 'madder ground'], task: [],
  build: function (F) {
    /* the Central Asian bride's embroidery: great roundels of blossom in madder, saffron and indigo on an ivory (or madder) ground,
       a vine border; the stand-in for patterns/common/suzani-roundels */
    const v = F.variant | 0, ground = F.css(F.col(v ? 'ruby' : 'silkCream')), red = F.css(F.col(v ? 'silkCream' : 'ruby')), sf = F.css(F.col('clothSaffron')), ind = F.css(F.col('lapis')), gr = F.css(F.col('peacockGreen'));
    xanHangHigh(F, { w: 2.0, d: 0.1, h: 3.3, cloth: 2.0, fringe: false, key: 'patterns/common/suzani-roundels' + (v ? '.b' : ''), paint: function (g, w, h) {
      g.fillStyle = ground; g.fillRect(0, 0, w, h); const b = w * 0.08;
      g.strokeStyle = gr; g.lineWidth = Math.max(1, w * 0.012); g.strokeRect(b * 0.5, b * 0.5, w - b, h - b);
      for (let i = 0; i < 14; i++) { g.fillStyle = i % 2 ? red : sf; g.beginPath(); g.arc(b * 0.5 + (i % 7) * (w - b) / 6, i < 7 ? b * 0.5 : h - b * 0.5, b * 0.3, 0, 6.283); g.fill(); }
      const rows = 3, cols = 2;
      for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) { const cx = b + (c + 0.5) * (w - 2 * b) / cols, cy = b + (r + 0.5) * (h - 2 * b) / rows, R = Math.min(w / cols, h / rows) * 0.36;
        g.fillStyle = red; g.beginPath(); g.arc(cx, cy, R, 0, 6.283); g.fill();
        g.fillStyle = sf; for (let k = 0; k < 8; k++) { const a = k * 0.785; g.beginPath(); g.arc(cx + Math.cos(a) * R * 0.66, cy + Math.sin(a) * R * 0.66, R * 0.2, 0, 6.283); g.fill(); }
        g.fillStyle = ind; g.beginPath(); g.arc(cx, cy, R * 0.38, 0, 6.283); g.fill(); g.fillStyle = sf; g.beginPath(); g.arc(cx, cy, R * 0.14, 0, 6.283); g.fill(); }
    } });
  }
});
/* ---- seats of state */
FURN({
  key: 'xanadu_court_peacock_throne', name: 'The Peacock Throne of Xanadu', culture: 'xanadu', tier: 'court', type: 'monument', role: 'state_throne', setting: 'indoor',
  rooms: ['xc_audience'], anchor: 'wall', clearance: { front: 2.2, left: 0.6, right: 0.6 },
  materials: ['stone', 'gold', 'cloth', 'jade', 'emissive'],
  w: 4.4, d: 3.4, h: 4.8, variants: 1, task: ['resting'],
  build: function (F) {
    /* three marble steps; the takht, a gilt couch broad enough for the Sultan with bolsters of saffron brocade; behind it the
       peacock's fan, gilt rods spread in an arc each ending in an enamelled eye (peacock blue, emerald, a ruby at the heart); four
       gilt columns carry a little pleasure-dome (white, a gold band, a gold finial) with pearls hung from its rim */
    const gold = F.col('gold'), mar = F.col('marbleWhite');
    for (let i = 0; i < 3; i++) F.box(0, i * 0.18, -0.2 + i * 0.25, 4.4 - i * 0.5, 0.18, 3.0 - i * 0.5, 0, F.shade(mar, -i * 0.03), 'stone');
    F.box(0, 0.54, -0.55, 3.2, 0.36, 1.7, 0, gold, 'gold');
    F.box(0, 0.9, -0.55, 3.0, 0.16, 1.55, 0, F.col('clothSaffron'), 'cloth');
    for (const s of [-1, 1]) { F.box(s * 1.55, 0.88, -0.55, 0.14, 0.52, 1.66, 0, gold, 'gold'); F.bolster(s * 1.2, 1.18, -0.4, 0.5, 0.14, Math.PI / 2, F.col('ruby'), 'cloth'); }
    F.bolster(0, 1.2, -1.2, 2.6, 0.2, 0, F.col('clothSaffron'), 'cloth');
    for (let k = 0; k < 15; k++) { const a = -1.25 + k * (2.5 / 14), x = Math.sin(a) * 1.5, y = 1.2 + Math.cos(a) * 1.5;
      F.rod(0, 1.3, -1.45, x, y, -1.5, 0.018, gold, 'gold'); F.ball(x, y, -1.5, 0.11, F.col(k % 2 ? 'emerald' : 'peacock'), 'jade'); F.ball(x, y, -1.42, 0.05, F.col('lapis'), 'jade'); }
    F.ball(0, 1.75, -1.42, 0.16, F.col('ruby'), 'jade');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) { F.cyl(sx * 1.75, 0.54, -0.55 + sz * 1.0, 0.08, 2.9, 0, gold, 'gold'); F.ball(sx * 1.75, 0.54, -0.55 + sz * 1.0, 0.12, gold, 'gold'); }
    F.box(0, 3.44, -0.55, 3.8, 0.18, 2.3, 0, gold, 'gold');
    F.box(0, 3.62, -0.55, 3.4, 0.12, 2.0, 0, F.col('pearl'), 'stone');
    F.dome(0, 3.74, -0.55, 0.95, 0.85, 0, F.col('pearl'), 'stone');
    F.cyl(0, 3.74, -0.55, 0.97, 0.08, 0, gold, 'gold');
    F.cone(0, 4.55, -0.55, 0.07, 0.25, 0, gold, 'gold');
    for (let i = 0; i < 18; i++) { const x = -1.8 + i * (3.6 / 17); for (const z of [0.6, -1.7]) F.rod(x, 3.44, z, x, 3.2, z, 0.006, F.col('pearl'), 'stone'); }
  }
});
FURN({
  key: 'xanadu_court_great_divan', name: 'The Great Divan (a reinforced gilt couch with its own steps)', culture: 'xanadu', tier: 'court', type: 'monument', role: 'great_divan', setting: 'indoor',
  rooms: ['xc_feast', 'xc_bedchamber', 'xc_dayroom', 'xc_loggia', 'xc_bath'], anchor: 'wall', clearance: { front: 1.2 },
  materials: ['lacquer', 'gold', 'cloth', 'stone'],
  w: 3.6, d: 2.0, h: 1.7, variants: 1, task: ['resting'],
  build: function (F) {
    /* a deep couch on eight squat gilt legs braced with iron, a quilted mattress of saffron and maroon brocade, a long bolster at
       the back and round ones at the ends, two broad marble steps in front of it; a gilt back-board cut in a cusped arch */
    const gold = F.col('gold');
    for (const x of [-1.6, -0.55, 0.55, 1.6]) for (const z of [-0.78, 0.35]) F.cyl(x, 0, z - 0.1, 0.11, 0.42, 0, gold, 'gold');
    F.box(0, 0.42, -0.25, 3.5, 0.2, 1.5, 0, F.col('lacquerRed'), 'lacquer');
    F.box(0, 0.62, -0.25, 3.4, 0.08, 1.45, 0, gold, 'gold');
    F.pillow(0, 0.8, -0.25, 3.3, 0.24, 1.4, 0, F.col('clothSaffron'), 'cloth', { side: 0.5, puff: 0.4, round: 6 });
    F.box(0, 0.6, -0.93, 3.46, 1.1, 0.12, 0, gold, 'gold');
    F.bolster(0, 1.05, -0.8, 3.0, 0.2, 0, F.col('clothMaroon'), 'cloth');
    for (const s of [-1, 1]) F.bolster(s * 1.5, 1.05, -0.25, 1.2, 0.17, Math.PI / 2, F.col('clothMaroon'), 'cloth');
    F.box(0, 0, 0.72, 2.0, 0.2, 0.56, 0, F.col('marbleWhite'), 'stone');
    F.box(0, 0.2, 0.62, 1.6, 0.18, 0.36, 0, F.col('marbleWhite'), 'stone');
  }
});
FURN({
  key: 'xanadu_court_masnad', name: 'Masnad: a carpeted platform with bolsters', culture: 'xanadu', tier: 'court', type: 'seating', role: 'masnad', setting: 'both',
  rooms: ['xc_audience', 'xc_reception', 'xc_feast', 'xc_dayroom', 'xc_family', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_music', 'xc_study', 'xc_divan', 'xc_gifts', 'xc_hall', 'xc_loggia', 'xc_bath', 'xc_court'],
  anchor: 'wall', clearance: { front: 0.9 }, materials: ['timber', 'cloth', 'gold'],
  w: 2.8, d: 1.1, h: 0.8, variants: 3, variantNames: ['saffron', 'turquoise', 'rose'], task: ['resting', 'socializing'],
  build: function (F) {
    /* the Mughal floor seat along a wall: a low platform under a knotted cover, a mattress, the gao takia (the big round back
       bolster) and two side cushions; three colours */
    const c = F.col(['clothSaffron', 'clothTurquoise', 'silkRose'][F.variant | 0] || 'clothSaffron');
    F.box(0, 0, 0, 2.8, 0.16, 1.1, 0, F.col('timberRoseDark'), 'wood');
    F.box(0, 0.16, 0, 2.8, 0.02, 1.1, 0, F.col('clothMaroon'), 'cloth');
    F.box(0, 0.15, 0.545, 2.82, 0.05, 0.03, 0, F.col('gold'), 'gold');
    F.pillow(0, 0.27, 0.05, 2.6, 0.16, 0.85, 0, c, 'cloth', { side: 0.5, puff: 0.4, round: 6 });
    F.bolster(0, 0.5, -0.34, 2.5, 0.2, 0, F.shade(c, -0.15), 'cloth');
    for (const s of [-1, 1]) F.pillow(s * 1.15, 0.5, -0.05, 0.4, 0.38, 0.5, 0, F.col('clothGoldBand'), 'cloth', { side: 0.4, puff: 0.6, round: 4 });
  }
});
FURN({
  key: 'xanadu_court_floor_cushions', name: 'Floor cushions and a bolster', culture: 'xanadu', tier: 'court', type: 'seating', role: 'cushions', setting: 'both',
  rooms: ['xc_feast', 'xc_dayroom', 'xc_family', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_music', 'xc_reception', 'xc_divan', 'xc_loggia', 'xc_court'],
  anchor: 'floor', clearance: {}, materials: ['cloth', 'gold'],
  w: 1.3, d: 0.9, h: 0.55, variants: 2, task: ['resting', 'socializing'],
  build: function (F) {
    /* two square cushions of brocade and a round bolster, gold tassels at the corners: drawn up to a low table at a feast */
    const a = F.col(F.variant ? 'clothTurquoise' : 'clothMaroon'), b = F.col(F.variant ? 'clothSaffron' : 'silkRose');
    F.pillow(-0.3, 0.09, 0.05, 0.65, 0.18, 0.65, 0.1, a, 'cloth', { side: 0.4, puff: 0.6, round: 4 });
    F.pillow(0.33, 0.09, 0.08, 0.6, 0.18, 0.6, -0.15, b, 'cloth', { side: 0.4, puff: 0.6, round: 4 });
    F.bolster(0, 0.32, -0.3, 1.1, 0.13, 0, F.col('clothGoldBand'), 'cloth');
    for (const x of [-0.6, 0.6]) F.ball(x, 0.32, -0.3, 0.03, F.col('gold'), 'gold');
  }
});
FURN({
  key: 'xanadu_court_dining_couch', name: 'Gilt dining couch and its tray tables', culture: 'xanadu', tier: 'court', type: 'seating', role: 'dining_couch', setting: 'indoor',
  rooms: ['xc_feast'], anchor: 'floor', clearance: { front: 0.9 }, materials: ['lacquer', 'gold', 'cloth', 'metal', 'jade'],
  w: 2.4, d: 1.5, h: 0.95, variants: 2, task: ['eating', 'resting'],
  build: function (F) {
    /* a low gilt couch with a curled head, a brocade cover and cushions, and in front of it two tray tables of beaten gold on
       folding lacquer stands, a ewer and a dish on each */
    const gold = F.col('gold');
    for (const x of [-1.05, 1.05]) for (const z of [-0.6, 0.0]) F.cyl(x, 0, z, 0.06, 0.3, 0, gold, 'gold');
    F.box(0, 0.3, -0.3, 2.3, 0.14, 0.75, 0, F.col('lacquerRed'), 'lacquer');
    F.pillow(0, 0.5, -0.3, 2.2, 0.14, 0.7, 0, F.col(F.variant ? 'clothTurquoise' : 'clothSaffron'), 'cloth', { side: 0.5, puff: 0.4, round: 6 });
    F.box(-1.1, 0.44, -0.3, 0.12, 0.5, 0.75, 0, gold, 'gold'); F.bolster(-0.9, 0.7, -0.3, 0.6, 0.13, Math.PI / 2, F.col('clothMaroon'), 'cloth');
    for (const x of [-0.6, 0.6]) {
      F.beam(x - 0.2, 0, 0.43, x + 0.2, 0.4, 0.43, 0.03, 0.03, F.col('lacquerBlack'), 'lacquer'); F.beam(x + 0.2, 0, 0.47, x - 0.2, 0.4, 0.47, 0.03, 0.03, F.col('lacquerBlack'), 'lacquer');
      F.cyl(x, 0.4, 0.45, 0.3, 0.03, 0, gold, 'gold'); F.cyl(x, 0.43, 0.45, 0.27, 0.01, 0, F.shade(gold, 0.15), 'gold');
      F.frustum(x - 0.1, 0.44, 0.4, 0.06, 0.03, 0.2, 0, gold, 'gold', 10); F.cyl(x + 0.1, 0.44, 0.5, 0.1, 0.03, 0, F.col('jade'), 'jade');
    }
  }
});
/* ---- tables and the caves of ice */
FURN({
  key: 'xanadu_court_sorbet_table', name: 'Sorbet table with the caves of ice', culture: 'xanadu', tier: 'court', type: 'table', role: 'sorbet_table', setting: 'indoor', surface: false,
  rooms: ['xc_feast'], anchor: 'floor', clearance: { front: 0.8, back: 0.8, left: 0.6, right: 0.6 }, materials: ['stone', 'glass', 'gold', 'ceramic'],
  w: 2.6, d: 1.2, h: 1.35, variants: 1, task: ['eating'],
  build: function (F) {
    /* a white marble slab on gilt lion feet; let into it four ice wells (snow from the mountains, packed in straw below) with the
       sorbets in jade and celadon cups, and at its heart a grotto carved of ice: a cave mouth under three frozen arches, icicles,
       a gilt dome set on its crown (the sunny dome on its caves of ice) */
    const gold = F.col('gold'), ice = F.col('ice');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) { F.cyl(sx * 1.1, 0, sz * 0.45, 0.08, 0.72, 0, gold, 'gold'); F.ball(sx * 1.1, 0.1, sz * 0.45, 0.1, gold, 'gold'); }
    F.box(0, 0.72, 0, 2.6, 0.1, 1.2, 0, F.col('marbleWhite'), 'stone');
    F.box(0, 0.7, 0, 2.62, 0.03, 1.22, 0, gold, 'gold');
    for (const x of [-0.95, -0.55, 0.55, 0.95]) { F.cyl(x, 0.79, 0, 0.17, 0.04, 0, F.col('iceDeep'), 'glass'); F.cyl(x, 0.82, 0, 0.13, 0.03, 0, ice, 'glass');
      F.frustum(x, 0.85, 0.02, 0.05, 0.07, 0.08, 0, F.col(x < 0 ? 'jade' : 'clayCeladon'), 'ceramic', 10); }
    F.frustum(0, 0.82, 0, 0.36, 0.22, 0.3, 0, ice, 'glass', 12);
    for (let i = 0; i < 3; i++) { const a = -0.5 + i * 0.5; F.box(Math.sin(a) * 0.3, 0.815, Math.cos(a) * 0.3, 0.16, 0.195 + i * 0.012, 0.06, a, F.col('nightBlue'), 'stone'); }
    for (let i = 0; i < 9; i++) { const a = i * 0.7; F.cone(Math.cos(a) * 0.26, 0.98, Math.sin(a) * 0.26, 0.025, -0.12, 0, ice, 'glass'); }
    F.cyl(0, 1.12, 0, 0.16, 0.06, 0, F.col('pearl'), 'stone'); F.dome(0, 1.18, 0, 0.15, 0.13, 0, gold, 'gold'); F.cone(0, 1.31, 0, 0.02, 0.05, 0, gold, 'gold');
  }
});
FURN({
  key: 'xanadu_court_dome_model', name: 'The sunny dome on its caves of ice (a gold model)', culture: 'xanadu', tier: 'court', type: 'statue', role: 'dome_model', setting: 'indoor',
  rooms: ['xc_feast', 'xc_dayroom', 'xc_audience', 'xc_reception', 'xc_harem', 'xc_bedchamber', 'xc_gifts', 'xc_treasury'], anchor: 'surface', clearance: {},
  materials: ['gold', 'glass', 'stone', 'jade'], w: 0.5, d: 0.5, h: 0.6, variants: 1, task: [],
  build: function (F) {
    /* the Sultan's toy: a crystal mound hollowed into ice caves, on it a ring of tiny gilt walls and towers, the dome of white
       jade and gold at its centre */
    F.frustum(0, 0, 0, 0.24, 0.16, 0.18, 0, F.col('ice'), 'glass', 12);
    for (let i = 0; i < 4; i++) { const a = i * 1.571; F.box(Math.sin(a) * 0.2, 0.0, Math.cos(a) * 0.2, 0.08, 0.1, 0.03, a, F.col('nightBlue'), 'stone'); }
    F.cyl(0, 0.18, 0, 0.17, 0.04, 0, F.col('gold'), 'gold');
    for (let i = 0; i < 8; i++) { const a = i * 0.785; F.cyl(Math.cos(a) * 0.15, 0.22, Math.sin(a) * 0.15, 0.015, 0.07, 0, F.col('gold'), 'gold'); }
    F.cyl(0, 0.22, 0, 0.08, 0.1, 0, F.col('pearl'), 'stone'); F.dome(0, 0.32, 0, 0.08, 0.12, 0, F.col('pearl'), 'jade'); F.cone(0, 0.44, 0, 0.012, 0.08, 0, F.col('gold'), 'gold');
  }
});
FURN({
  key: 'xanadu_court_nard_table', name: 'Nard board on a low table, with its cushions', culture: 'xanadu', tier: 'court', type: 'table', role: 'nard_table', setting: 'indoor', surface: false,
  rooms: ['xc_dayroom', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_family', 'xc_loggia'], anchor: 'floor', clearance: { front: 0.4, back: 0.4 },
  materials: ['lacquer', 'gold', 'cloth', 'bone', 'timber'], w: 1.1, d: 1.9, h: 0.45, variants: 1, task: ['socializing'],
  build: function (F) {
    /* the game of the princes in their cage: a low lacquer table with the open nard board (inlaid points of ivory and lapis),
       the gold and jade men, a cushion each side */
    F.box(0, 0, 0, 0.8, 0.3, 0.7, 0, F.col('lacquerBlack'), 'lacquer');
    F.box(0, 0.3, 0, 0.74, 0.05, 0.6, 0, F.col('timberRoseLight'), 'wood');
    for (let i = 0; i < 12; i++) { const x = -0.33 + (i % 6) * 0.055 + (i >= 6 ? 0.36 : 0); for (const z of [-1, 1]) F.box(x, 0.35, z * 0.17, 0.035, 0.004, 0.22, 0, F.col(i % 2 ? 'lapis' : 'pearl'), 'bone'); }
    for (let i = 0; i < 6; i++) F.cyl(-0.2 + i * 0.08, 0.35, (i % 2 ? 0.2 : -0.2), 0.02, 0.012, 0, F.col(i % 2 ? 'gold' : 'jade'), 'gold');
    for (const z of [-0.65, 0.65]) F.pillow(0, 0.1, z, 0.6, 0.2, 0.55, 0, F.col(z < 0 ? 'clothSaffron' : 'silkRose'), 'cloth', { side: 0.4, puff: 0.6, round: 4 });
  }
});
/* ---- light and scent */
FURN({
  key: 'xanadu_court_censer', name: 'Standing censer of pierced gold', culture: 'xanadu', tier: 'court', type: 'brazier', role: 'censer', setting: 'both',
  rooms: ['xc_audience', 'xc_reception', 'xc_feast', 'xc_dayroom', 'xc_bedchamber', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_music', 'xc_divan', 'xc_gifts', 'xc_hall', 'xc_loggia', 'xc_bath', 'xc_court', 'xc_study'],
  anchor: 'floor', clearance: { front: 0.3, back: 0.3, left: 0.3, right: 0.3 }, materials: ['gold', 'emissive', 'bronze'],
  w: 0.6, d: 0.6, h: 1.65, variants: 1, task: [],
  build: function (F) {
    /* "where blossomed many an incense-bearing tree": a tripod of lion legs, a tall stem, the bowl pierced in a jali of stars, a
       domed lid with a bird on it; the coals glow through the piercing */
    const gold = F.col('gold');
    for (let i = 0; i < 3; i++) { const a = i * F.TAU / 3; F.beam(Math.cos(a) * 0.26, 0, Math.sin(a) * 0.26, Math.cos(a) * 0.06, 0.45, Math.sin(a) * 0.06, 0.04, 0.04, gold, 'gold'); F.ball(Math.cos(a) * 0.26, 0.04, Math.sin(a) * 0.26, 0.05, gold, 'gold'); }
    F.cyl(0, 0.45, 0, 0.04, 0.6, 0, F.col('goldDark'), 'gold'); F.ball(0, 0.8, 0, 0.07, gold, 'gold');
    F.frustum(0, 1.05, 0, 0.12, 0.24, 0.22, 0, gold, 'gold', 16);
    F.cyl(0, 1.1, 0, 0.17, 0.12, 0, F.col('ember'), 'glow');
    F.dome(0, 1.27, 0, 0.24, 0.24, 0, F.shade(gold, 0.1), 'gold');
    for (let i = 0; i < 8; i++) { const a = i * 0.785; F.ball(Math.cos(a) * 0.2, 1.36, Math.sin(a) * 0.2, 0.03, F.col('ember'), 'glow'); }
    F.ball(0, 1.55, 0, 0.06, gold, 'gold'); F.cone(0.03, 1.58, 0, 0.03, 0.06, 0, gold, 'gold');
  }
});
FURN({
  key: 'xanadu_court_great_chandelier', name: 'Great chandelier of pierced lanterns', culture: 'xanadu', tier: 'court', type: 'lamp', role: 'chandelier', setting: 'indoor',
  rooms: ['xc_audience', 'xc_reception', 'xc_feast', 'xc_divan', 'xc_hall', 'xc_bath', 'xc_bedchamber', 'xc_gifts', 'xc_music', 'xc_loggia'], anchor: 'ceiling', clearance: {},
  materials: ['gold', 'glass', 'emissive', 'metal', 'cloth'], w: 2.4, d: 2.4, h: 2.2, variants: 1, task: [],
  build: function (F) {
    /* three chains to a gilt ring (a polycandelon) of twelve glass lamp cups, a lesser ring above, a pierced lantern at the centre
       on its own chain, tassels below */
    const gold = F.col('gold');
    for (let i = 0; i < 3; i++) { const a = i * F.TAU / 3; F.rod(0, 2.2, 0, Math.cos(a) * 1.1, 0.5, Math.sin(a) * 1.1, 0.01, F.col('goldDark'), 'gold'); }
    F.tube(Array.from({ length: 25 }, (_, k) => [Math.cos(k * F.TAU / 24) * 1.1, 0.5, Math.sin(k * F.TAU / 24) * 1.1]), 0.04, gold, 'gold');
    F.tube(Array.from({ length: 17 }, (_, k) => [Math.cos(k * F.TAU / 16) * 0.6, 1.0, Math.sin(k * F.TAU / 16) * 0.6]), 0.03, gold, 'gold');
    for (let i = 0; i < 12; i++) { const a = i * F.TAU / 12; F.frustum(Math.cos(a) * 1.1, 0.38, Math.sin(a) * 1.1, 0.04, 0.09, 0.14, 0, F.col('glassSaffron'), 'glass', 8); F.ball(Math.cos(a) * 1.1, 0.48, Math.sin(a) * 1.1, 0.03, F.col('flame'), 'glow'); }
    for (let i = 0; i < 6; i++) { const a = i * F.TAU / 6; F.ball(Math.cos(a) * 0.6, 1.06, Math.sin(a) * 0.6, 0.04, F.col('flame'), 'glow'); }
    F.rod(0, 2.12, 0, 0, 0.75, 0, 0.012, F.col('goldDark'), 'gold'); F.cyl(0, 2.1, 0, 0.3, 0.1, 0, F.col('gold'), 'gold');
    F.frustum(0, 0.35, 0, 0.12, 0.2, 0.25, 0, gold, 'gold', 8); F.cyl(0, 0.6, 0, 0.18, 0.06, 0, F.col('glassSaffron'), 'glow'); F.dome(0, 0.66, 0, 0.2, 0.12, 0, gold, 'gold');
    F.rod(0, 0.35, 0, 0, 0.05, 0, 0.02, F.col('clothSaffron'), 'cloth'); F.ball(0, 0.05, 0, 0.05, F.col('clothSaffron'), 'cloth');
    F.lamp(0, 0.6, 0, 1.0, 10);
  }
});
FURN({
  key: 'xanadu_court_lamp_tree', name: 'Lamp tree of oil cups', culture: 'xanadu', tier: 'court', type: 'lamp', role: 'lamp_tree', setting: 'indoor',
  rooms: ['xc_audience', 'xc_reception', 'xc_feast', 'xc_dayroom', 'xc_bedchamber', 'xc_harem', 'xc_divan', 'xc_gifts', 'xc_hall', 'xc_music', 'xc_study', 'xc_bath'], anchor: 'floor', clearance: {},
  materials: ['gold', 'emissive', 'jade'], w: 0.9, d: 0.9, h: 2.3, variants: 1, task: [],
  build: function (F) {
    /* a deepa stambha in gold: a stepped foot, a turned stem, three tiers of branches each holding oil cups, a peacock at its top */
    const gold = F.col('gold');
    F.cyl(0, 0, 0, 0.32, 0.08, 0, gold, 'gold'); F.cyl(0, 0.08, 0, 0.22, 0.08, 0, F.col('goldDark'), 'gold');
    F.lathe(0, 0.16, 0, [[0.07, 0], [0.05, 0.4], [0.08, 0.5], [0.04, 0.9], [0.07, 1.0], [0.035, 1.9]], 0, gold, 'gold');
    const tiers = [[0.4, 0.75, 8], [0.3, 1.35, 6], [0.2, 1.85, 5]];
    for (const [r, y, n] of tiers) for (let i = 0; i < n; i++) { const a = i * F.TAU / n + y; F.rod(0, y, 0, Math.cos(a) * r, y + 0.06, Math.sin(a) * r, 0.012, gold, 'gold');
      F.cyl(Math.cos(a) * r, y + 0.06, Math.sin(a) * r, 0.045, 0.03, 0, gold, 'gold'); F.cone(Math.cos(a) * r, y + 0.09, Math.sin(a) * r, 0.015, 0.05, 0, F.col('flame'), 'glow'); }
    F.ell(0, 2.12, 0, 0.06, 0.08, 0.1, 0, F.col('peacock'), 'jade'); F.cone(0, 2.18, 0.04, 0.03, 0.1, 0, F.col('gold'), 'gold');
    F.lamp(0, 1.4, 0, 0.5, 5);
  }
});
/* ---- beds */
FURN({
  key: 'xanadu_court_state_bed', name: 'The Sultan\'s bed under its dome', culture: 'xanadu', tier: 'court', type: 'bed', role: 'state_bed', setting: 'indoor',
  rooms: ['xc_bedchamber'], anchor: 'floor', clearance: { front: 1.2, left: 0.8, right: 0.8 }, materials: ['lacquer', 'gold', 'cloth', 'stone'],
  w: 3.6, d: 3.8, h: 4.4, variants: 1, task: ['sleeping'],
  build: function (F) {
    /* a dais of white marble, the bed of state on gilt feet (as wide as it is long), its quilts of saffron brocade under a cover of
       rose silk, a bank of bolsters; four twisted gilt posts carry a baldachin with a white dome and a gold finial, the curtains of
       pearl-white silk drawn back to the posts and tied with gold; the headboard at the back, to the wall */
    const gold = F.col('gold');
    F.box(0, 0, 0, 3.6, 0.22, 3.8, 0, F.col('marbleWhite'), 'stone');
    F.box(0, 0.22, 0, 3.2, 0.06, 3.4, 0, gold, 'gold');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.ball(sx * 1.35, 0.4, sz * 1.45, 0.14, gold, 'gold');
    F.box(0, 0.45, 0, 2.9, 0.3, 3.1, 0, F.col('lacquerRed'), 'lacquer');
    F.pillow(0, 0.88, 0.1, 2.8, 0.26, 2.8, 0, F.col('clothSaffron'), 'cloth', { side: 0.5, puff: 0.35, round: 8 });
    F.box(0, 0.9, 0.55, 2.84, 0.16, 1.9, 0, F.col('silkRose'), 'cloth');
    F.bolster(0, 1.15, -1.2, 2.6, 0.22, 0, F.col('clothMaroon'), 'cloth');
    for (const x of [-0.8, 0, 0.8]) F.pillow(x, 1.15, -0.85, 0.7, 0.2, 0.45, 0, F.col('clothGoldBand'), 'cloth', { side: 0.4, puff: 0.6, round: 4 });
    F.box(0, 0.75, -1.55, 3.0, 1.6, 0.14, 0, gold, 'gold');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) { F.cyl(sx * 1.6, 0.2, sz * 1.7, 0.09, 3.22, 0, gold, 'gold');
      F.box(sx * 1.45, 1.0, sz * 1.62, 0.28, 2.4, 0.05, 0, F.col('pearl'), 'cloth'); F.cyl(sx * 1.55, 1.6, sz * 1.65, 0.12, 0.08, 0, gold, 'gold'); }
    F.box(0, 3.42, 0, 3.5, 0.24, 3.7, 0, gold, 'gold');
    F.box(0, 3.3, 0, 3.6, 0.14, 3.8, 0, F.col('clothMaroon'), 'cloth');
    F.cyl(0, 3.66, 0, 1.0, 0.12, 0, F.col('pearl'), 'stone'); F.dome(0, 3.78, 0, 0.95, 0.5, 0, F.col('pearl'), 'stone');
    F.cyl(0, 3.78, 0, 0.97, 0.06, 0, gold, 'gold'); F.cone(0, 4.26, 0, 0.06, 0.14, 0, gold, 'gold');
  }
});
FURN({
  key: 'xanadu_court_harem_bed', name: 'Day-bed under a silk canopy', culture: 'xanadu', tier: 'court', type: 'bed', role: 'harem_bed', setting: 'indoor',
  rooms: ['xc_harem', 'xc_cage', 'xc_guest', 'xc_bath'], anchor: 'floor', clearance: { front: 0.8, left: 0.4 }, materials: ['lacquer', 'gold', 'cloth', 'glass'],
  w: 2.0, d: 2.4, h: 2.9, variants: 3, variantNames: ['rose', 'turquoise', 'saffron'], task: ['sleeping', 'resting'],
  build: function (F) {
    /* a low lacquer bed on gilt feet, quilts and a heap of cushions, a canopy of sheer silk falling from a gilt crown hung on four
       slender posts */
    const c = F.col(['silkRose', 'clothTurquoise', 'clothSaffron'][F.variant | 0] || 'silkRose'), gold = F.col('gold');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.cyl(sx * 0.9, 0, sz * 1.1, 0.06, 0.25, 0, gold, 'gold');
    F.box(0, 0.25, 0, 1.9, 0.18, 2.3, 0, F.col('lacquerBlack'), 'lacquer');
    F.pillow(0, 0.55, 0.05, 1.8, 0.2, 2.1, 0, c, 'cloth', { side: 0.5, puff: 0.4, round: 7 });
    F.bolster(0, 0.78, -0.9, 1.6, 0.16, 0, F.col('clothGoldBand'), 'cloth');
    for (const x of [-0.45, 0.45]) F.pillow(x, 0.78, -0.65, 0.6, 0.2, 0.4, 0.1, F.shade(c, -0.15), 'cloth', { side: 0.4, puff: 0.6, round: 4 });
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.cyl(sx * 0.95, 0.24, sz * 1.15, 0.03, 2.41, 0, gold, 'gold');
    F.box(0, 2.62, 0, 2.0, 0.1, 2.4, 0, gold, 'gold'); F.dome(0, 2.72, 0, 0.5, 0.18, 0, gold, 'gold');
    for (const sx of [-1, 1]) F.box(sx * 0.98, 0.5, 0, 0.02, 2.1, 2.3, 0, F.col('pearl'), 'glass');
  }
});
FURN({
  key: 'xanadu_court_pallet', name: 'Quilted pallet on a lacquer platform', culture: 'xanadu', tier: 'court', type: 'bed', role: 'pallet', setting: 'indoor',
  rooms: ['xc_dorm', 'xc_harem'], anchor: 'floor', clearance: { front: 0.5 }, materials: ['lacquer', 'cloth', 'gold'],
  w: 1.1, d: 2.2, h: 0.55, variants: 3, task: ['sleeping'],
  build: function (F) {
    /* the concubines' beds in their long rooms: a low red platform, a quilt of brocade, a bolster, a small gilt-cornered box at the foot */
    const c = F.col(['silkRose', 'clothSaffron', 'clothTurquoise'][F.variant | 0] || 'silkRose');
    F.box(0, 0, -0.1, 1.0, 0.14, 1.9, 0, F.col('lacquerRed'), 'lacquer');
    F.pillow(0, 0.22, -0.1, 0.95, 0.14, 1.85, 0, c, 'cloth', { side: 0.5, puff: 0.4, round: 7 });
    F.bolster(0, 0.36, -0.88, 0.85, 0.1, 0, F.col('clothGoldBand'), 'cloth');
    F.box(0, 0, 0.95, 0.7, 0.32, 0.28, 0, F.col('lacquerBlack'), 'lacquer');
    for (const x of [-0.33, 0.33]) F.box(x, 0, 0.95, 0.05, 0.33, 0.3, 0, F.col('gold'), 'gold');
  }
});
FURN({
  key: 'xanadu_court_hoist', name: 'The silk hoist and its gilt chair (bath to bed)', culture: 'xanadu', tier: 'court', type: 'monument', role: 'hoist', setting: 'indoor',
  rooms: ['xc_bedchamber', 'xc_bath'], anchor: 'wall', clearance: { front: 1.2 }, materials: ['lacquer', 'gold', 'rope', 'cloth'],
  w: 2.4, d: 1.6, h: 3.6, variants: 1, task: [],
  build: function (F) {
    /* a lacquered gantry against the wall, its beam carrying a gilt pulley block; silk ropes in saffron run down to a gilt chair
       slung beneath it (a cushioned seat with a back and arms) at the height of the bed, the windlass at the post */
    const lac = F.col('lacquerRed'), gold = F.col('gold');
    for (const x of [-1.1, 1.1]) { F.box(x, 0, -0.6, 0.18, 3.5, 0.18, 0, lac, 'lacquer'); F.box(x, 0, -0.54, 0.3, 0.2, 0.5, 0, gold, 'gold'); }
    F.box(0, 3.35, -0.6, 2.4, 0.22, 0.2, 0, lac, 'lacquer'); F.box(0, 3.3, -0.6, 2.44, 0.06, 0.24, 0, gold, 'gold');
    F.beam(0, 3.35, -0.6, 0, 3.35, 0.2, 0.16, 0.16, lac, 'lacquer');
    F.cyl(0, 3.0, 0.2, 0.14, 0.3, 0, gold, 'gold');
    for (const x of [-0.35, 0.35]) F.rod(x * 0.3, 3.0, 0.2, x, 1.55, 0.2, 0.015, F.col('clothSaffron'), 'rope');
    F.box(0, 0.9, 0.2, 0.9, 0.12, 0.8, 0, gold, 'gold'); F.pillow(0, 1.08, 0.2, 0.8, 0.14, 0.7, 0, F.col('clothSaffron'), 'cloth', { side: 0.4, puff: 0.5, round: 5 });
    F.box(0, 1.0, -0.2, 0.88, 0.7, 0.08, 0, gold, 'gold'); for (const x of [-0.45, 0.45]) F.box(x, 0.99, 0.2, 0.07, 0.41, 0.78, 0, gold, 'gold');
    F.rod(-0.45, 1.55, 0.2, 0.45, 1.55, 0.2, 0.03, gold, 'gold');
    F.cyl(1.1, 1.0, -0.35, 0.14, 0.12, 0, F.col('goldDark'), 'gold'); F.rod(1.1, 1.06, -0.35, 1.1, 1.06, -0.05, 0.02, F.col('lacquerBlack'), 'lacquer');
  }
});
/* ---- music: the damsel with a dulcimer */
FURN({
  key: 'xanadu_court_dulcimer', name: 'The damsel\'s dulcimer (a santur on its stand)', culture: 'xanadu', tier: 'court', type: 'workstation', role: 'dulcimer', setting: 'indoor',
  rooms: ['xc_music', 'xc_feast', 'xc_harem', 'xc_dayroom', 'xc_bedchamber'], anchor: 'floor', clearance: { front: 0.4 }, materials: ['timber', 'metal', 'gold', 'cloth', 'bone', 'lacquer'],
  w: 1.2, d: 1.3, h: 0.75, variants: 1, task: [],
  build: function (F) {
    /* "a damsel with a dulcimer": the trapezoid santur of walnut on a low lacquer stand, its courses of brass strings over ivory
       bridges, two slender hammers laid on it; the player's cushion behind */
    const wood = F.col('timberRose');
    for (const x of [-0.4, 0.4]) F.beam(x, 0, 0.1, x, 0.45, 0.1, 0.05, 0.3, F.col('lacquerRed'), 'lacquer');
    F.box(0, 0.45, 0.1, 0.95, 0.03, 0.4, 0, F.col('lacquerRed'), 'lacquer');
    F.box(0, 0.48, 0.1, 0.9, 0.08, 0.38, 0, wood, 'wood'); F.box(0, 0.485, 0.12, 0.6, 0.08, 0.3, 0, F.shade(wood, 0.12), 'wood');
    for (let i = 0; i < 12; i++) F.rod(-0.42 + i * 0.002, 0.565, -0.07 + i * 0.032, 0.42 - i * 0.002, 0.565, -0.07 + i * 0.032, 0.002, F.col('brass'), 'metal');
    for (const x of [-0.15, 0.2]) F.box(x, 0.565, 0.1, 0.02, 0.012, 0.36, 0, F.col('pearl'), 'bone');
    for (const s of [-1, 1]) F.rod(s * 0.08, 0.58, 0.0, s * 0.16, 0.58, 0.28, 0.006, F.col('gold'), 'gold');
    F.ball(0, 0.75, 0.0, 0.01, F.col('gold'), 'gold');
    F.pillow(0, 0.1, -0.4, 0.75, 0.2, 0.6, 0, F.col('silkRose'), 'cloth', { side: 0.4, puff: 0.6, round: 4 });
  }
});
FURN({
  key: 'xanadu_court_musicians_dais', name: 'Musicians\' dais with its instruments', culture: 'xanadu', tier: 'court', type: 'seating', role: 'musicians_dais', setting: 'indoor',
  rooms: ['xc_music', 'xc_feast'], anchor: 'wall', clearance: { front: 1.0 }, materials: ['timber', 'cloth', 'gold', 'metal', 'hide', 'bone', 'lacquer', 'rope'],
  w: 3.4, d: 2.2, h: 1.5, variants: 1, task: ['socializing'],
  build: function (F) {
    /* a low dais under a carpet; four cushions for the players, and their instruments set down between: the santur on its stand,
       the oud and the long-necked tanbur on their stands, the angular harp (chang), a pair of frame drums and a ney */
    const wood = F.col('timberRose'), gold = F.col('gold');
    F.box(0, 0, 0, 3.4, 0.3, 2.2, 0, F.col('timberRoseDark'), 'wood'); F.box(0, 0.3, 0, 3.3, 0.02, 2.1, 0, F.col('clothMaroon'), 'cloth');
    F.box(0, 0.295, 1.045, 3.32, 0.035, 0.03, 0, gold, 'gold');
    for (let i = 0; i < 4; i++) F.pillow(-1.2 + i * 0.8, 0.4, -0.45, 0.6, 0.16, 0.55, 0, F.col(['clothSaffron', 'silkRose', 'clothTurquoise', 'clothSaffron'][i]), 'cloth', { side: 0.4, puff: 0.6, round: 4 });
    F.box(-1.2, 0.32, 0.3, 0.7, 0.06, 0.3, 0, wood, 'wood');
    F.ell(-0.4, 0.62, 0.35, 0.2, 0.26, 0.09, 0, F.shade(wood, 0.1), 'wood'); F.beam(-0.4, 0.86, 0.35, -0.4, 1.28, 0.32, 0.06, 0.03, F.col('timberRoseDark'), 'wood');
    F.ell(0.4, 0.48, 0.35, 0.1, 0.12, 0.06, 0, wood, 'wood'); F.beam(0.4, 0.58, 0.35, 0.4, 1.45, 0.33, 0.03, 0.02, F.col('timberRoseDark'), 'wood');
    F.beam(1.05, 0.32, 0.2, 1.05, 1.3, 0.2, 0.06, 0.06, F.col('lacquerRed'), 'lacquer'); F.beam(1.05, 1.3, 0.2, 1.4, 0.5, 0.2, 0.05, 0.05, F.col('lacquerRed'), 'lacquer');
    for (let i = 0; i < 9; i++) F.rod(1.05, 0.45 + i * 0.09, 0.2, 1.08 + i * 0.033, 0.5 + i * 0.07, 0.2, 0.003, F.col('silkCream'), 'rope');
    for (const [x, y] of [[1.35, 0.32], [1.45, 0.384]]) { F.cyl(x, y, -0.75, 0.22, 0.06, 0.2, F.col('timberRoseLight'), 'wood'); F.cyl(x, y + 0.06, -0.75, 0.2, 0.004, 0, F.col('silkCream'), 'hide'); }
    F.rod(-1.5, 0.35, 0.65, -0.8, 0.35, 0.75, 0.015, F.col('paper'), 'wood');
  }
});
FURN({
  key: 'xanadu_court_instrument_rack', name: 'Rack of instruments', culture: 'xanadu', tier: 'court', type: 'rack', role: 'instrument_rack', setting: 'indoor',
  rooms: ['xc_music'], anchor: 'wall', clearance: { front: 0.6 }, materials: ['timber', 'lacquer', 'gold', 'rope'],
  w: 1.8, d: 0.35, h: 2.0, variants: 1, task: ['storage'],
  build: function (F) {
    /* a lacquer board with gilt pegs: two ouds and a rebab hung by their necks, ney flutes in a row, a sitar leaning at the end */
    const wood = F.col('timberRose');
    F.box(0, 0.2, -0.15, 1.8, 1.8, 0.05, 0, F.col('lacquerRed'), 'lacquer'); F.box(0, 1.92, -0.12, 1.84, 0.09, 0.09, 0, F.col('gold'), 'gold');
    for (const x of [-0.6, 0.0]) { F.rod(x, 1.75, -0.12, x, 1.75, -0.02, 0.012, F.col('gold'), 'gold'); F.ell(x, 0.9, -0.03, 0.2, 0.26, 0.08, 0, F.shade(wood, x * 0.2), 'wood'); F.beam(x, 1.15, -0.04, x, 1.72, -0.05, 0.06, 0.025, F.col('timberRoseDark'), 'wood'); }
    F.ell(0.32, 1.0, -0.04, 0.09, 0.16, 0.06, 0, wood, 'wood'); F.beam(0.32, 1.15, -0.05, 0.32, 1.7, -0.06, 0.03, 0.02, F.col('timberRoseDark'), 'wood');
    for (let i = 0; i < 5; i++) F.rod(0.47 + i * 0.04, 0.5, -0.08, 0.47 + i * 0.04, 1.35, -0.08, 0.012, F.col('silkCream'), 'wood');
    F.ell(0.76, 0.25, 0.02, 0.12, 0.18, 0.12, 0, F.shade(wood, -0.1), 'wood'); F.beam(0.76, 0.4, 0.02, 0.74, 1.9, -0.05, 0.05, 0.03, F.col('timberRoseDark'), 'wood');
  }
});
FURN({
  key: 'xanadu_court_lattice_box', name: 'The Sultan\'s lattice box (he watches unseen)', culture: 'xanadu', tier: 'court', type: 'seating', role: 'lattice_box', setting: 'indoor',
  rooms: ['xc_music', 'xc_feast', 'xc_dayroom'], anchor: 'wall', clearance: { front: 0.9 }, materials: ['lacquer', 'gold', 'cloth', 'stone'],
  w: 2.6, d: 2.0, h: 3.2, variants: 1, task: ['resting'],
  build: function (F) {
    /* a box of gilt jali three sides round a broad cushioned seat, its door a lattice leaf ajar, a little dome on its roof: the
       Sultan sits in it to hear the musicians and is not seen */
    const gold = F.col('gold'), lac = F.col('lacquerRed');
    F.box(0, 0, -0.1, 2.6, 0.25, 1.8, 0, F.col('marbleWhite'), 'stone');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.box(sx * 1.22, 0.25, -0.1 + sz * 0.82, 0.14, 2.45, 0.14, 0, lac, 'lacquer');
    for (const sx of [-1, 1]) { F.box(sx * 1.24, 0.35, -0.1, 0.04, 2.25, 1.5, 0, gold, 'gold'); for (let k = 0; k < 9; k++) F.box(sx * 1.25, 0.45 + k * 0.24, -0.1, 0.05, 0.03, 1.52, 0, F.col('lacquerBlack'), 'lacquer'); }
    F.box(0.35, 0.35, 0.72, 1.7, 2.25, 0.04, 0, gold, 'gold'); for (let k = 0; k < 9; k++) F.box(0.35, 0.45 + k * 0.24, 0.73, 1.72, 0.03, 0.05, 0, F.col('lacquerBlack'), 'lacquer');
    F.box(-0.85, 0.35, 0.82, 0.7, 2.25, 0.04, -0.3, gold, 'gold');
    F.box(0, 0.25, -0.5, 2.3, 0.3, 0.9, 0, lac, 'lacquer'); F.pillow(0, 0.65, -0.5, 2.2, 0.18, 0.85, 0, F.col('clothSaffron'), 'cloth', { side: 0.5, puff: 0.4, round: 6 });
    F.box(0, 2.7, -0.05, 2.6, 0.18, 1.9, 0, gold, 'gold'); F.dome(0, 2.88, -0.1, 0.55, 0.3, 0, F.col('pearl'), 'stone'); F.cone(0, 3.12, -0.1, 0.04, 0.08, 0, gold, 'gold');
  }
});
/* ---- water: the sinuous rills, the baths */
FURN({
  key: 'xanadu_court_salsabil', name: 'Salsabil: water rippling down a carved slab into its rill', culture: 'xanadu', tier: 'court', type: 'fountain', role: 'salsabil', setting: 'both',
  rooms: ['xc_dayroom', 'xc_dining', 'xc_harem', 'xc_bath', 'xc_audience', 'xc_reception', 'xc_court', 'xc_loggia', 'xc_family', 'xc_bedchamber'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['stone', 'glass', 'gold', 'ceramic'], w: 1.6, d: 2.6, h: 2.7, variants: 1, task: [],
  build: function (F) {
    /* "gardens bright with sinuous rills": in a cusped niche of white marble a slab carved in chevrons is tilted from a gilt spout,
       the water rippling down it (the chadar) into a cusped basin, and from the basin a narrow rill runs out across the floor in a
       meander to a small round pool with a jet */
    const mar = F.col('marbleWhite'), water = F.col('water');
    F.box(0, 0, -1.2, 1.6, 2.7, 0.2, 0, mar, 'stone');
    F.box(0, 0.1, -1.1, 1.2, 2.2, 0.02, 0, F.col('turquoiseStone'), 'tile');
    F.box(0, 2.35, -1.08, 1.3, 0.12, 0.08, 0, F.col('gold'), 'gold');
    F.cone(0, 1.95, -1.0, 0.06, -0.14, 0, F.col('gold'), 'gold');
    F.beam(0, 1.75, -1.02, 0, 0.42, -0.62, 0.8, 0.08, mar, 'stone');
    for (let i = 0; i < 9; i++) { const t = (i + 0.5) / 9; F.beam(-0.38, 1.75 - 1.33 * t + 0.05, -1.0 + 0.38 * t, 0.38, 1.75 - 1.33 * t + 0.02, -1.0 + 0.38 * t, 0.06, 0.05, F.shade(water, 0.15 * (i % 2)), 'glass'); }
    F.box(0, 0, -0.45, 1.3, 0.38, 0.5, 0, mar, 'stone'); F.box(0, 0.34, -0.45, 1.1, 0.02, 0.36, 0, water, 'glass');
    F.box(0, 0, 0.3, 0.3, 0.1, 1.0, 0, mar, 'stone'); F.box(0, 0.09, 0.3, 0.18, 0.012, 0.98, 0, water, 'glass');
    F.cyl(0, 0, 0.98, 0.32, 0.12, 0, mar, 'stone'); F.cyl(0, 0.11, 0.98, 0.26, 0.01, 0, water, 'glass');
    F.cone(0, 0.11, 0.98, 0.03, 0.35, 0, F.col('ice'), 'glass');
  }
});
FURN({
  key: 'xanadu_court_fountain_basin', name: 'Octagonal fountain basin with a jet', culture: 'xanadu', tier: 'court', type: 'fountain', role: 'fountain_basin', setting: 'both',
  rooms: ['xc_feast', 'xc_court', 'xc_bath', 'xc_dayroom', 'xc_hall', 'xc_harem', 'xc_audience', 'xc_reception'], anchor: 'floor', clearance: { front: 0.5, back: 0.5, left: 0.5, right: 0.5 },
  materials: ['stone', 'glass', 'gold'], w: 2.0, d: 2.0, h: 1.4, variants: 1, task: [],
  build: function (F) {
    /* an eight-lobed basin of white marble with a gold lip, a fluted pedestal bowl in it and a jet rising and falling back */
    const mar = F.col('marbleWhite');
    F.lathe(0, 0, 0, [[0.98, 0], [1.0, 0.36], [0.92, 0.42]], 0, mar, 'stone', { lobes: { n: 8, amp: 0.06 }, nu: 32 });
    F.cyl(0, 0.36, 0, 0.9, 0.02, 0, F.col('water'), 'glass');
    F.tube(Array.from({ length: 33 }, (_, k) => [Math.cos(k * F.TAU / 32) * 0.99, 0.42, Math.sin(k * F.TAU / 32) * 0.99]), 0.025, F.col('gold'), 'gold');
    F.lathe(0, 0.3, 0, [[0.12, 0], [0.08, 0.4], [0.35, 0.55], [0.38, 0.62]], 0, mar, 'stone', { flute: { n: 12, amp: 0.08 } });
    F.cyl(0, 0.88, 0, 0.32, 0.015, 0, F.col('water'), 'glass');
    F.cone(0, 0.9, 0, 0.03, 0.5, 0, F.col('ice'), 'glass');
  }
});
FURN({
  key: 'xanadu_court_hammam_slab', name: 'The hot stone (göbektashı) of the hammam', culture: 'xanadu', tier: 'court', type: 'fountain', role: 'hammam_slab', setting: 'indoor',
  rooms: ['xc_bath'], anchor: 'floor', clearance: { front: 0.7, back: 0.7, left: 0.7, right: 0.7 }, materials: ['stone', 'gold', 'cloth'],
  w: 3.4, d: 3.4, h: 0.6, variants: 1, task: ['resting'],
  build: function (F) {
    /* the octagonal platform of heated marble under the bath's dome, inlaid in a star of green and white stone, a folded peshtemal
       and a gilt bowl on it */
    F.cyl(0, 0, 0, 1.7, 0.5, Math.PI / 8, F.col('marbleWhite'), 'stone');
    F.cyl(0, 0.5, 0, 1.6, 0.012, Math.PI / 8, F.col('marbleVein'), 'stone');
    for (let i = 0; i < 8; i++) { const a = i * F.TAU / 8; F.beam(0, 0.512, 0, Math.cos(a) * 1.3, 0.512, Math.sin(a) * 1.3, 0.16, 0.006, F.col(i % 2 ? 'peacockGreen' : 'pearl'), 'stone'); }
    F.box(-0.8, 0.51, 0.4, 0.5, 0.05, 0.3, 0.3, F.col('ruby'), 'cloth'); F.frustum(0.7, 0.51, -0.5, 0.08, 0.12, 0.08, 0, F.col('gold'), 'gold', 12);
  }
});
FURN({
  key: 'xanadu_court_kurna', name: 'Kurna: a marble wall basin with gilt taps', culture: 'xanadu', tier: 'court', type: 'fountain', role: 'kurna', setting: 'indoor',
  rooms: ['xc_bath'], anchor: 'wall', clearance: { front: 0.8 }, materials: ['stone', 'gold', 'glass', 'ceramic'],
  w: 1.0, d: 0.6, h: 1.5, variants: 1, task: [],
  build: function (F) {
    /* a carved marble basin at knee height on the wall, two gilt taps (hot and cold) in a cusped marble back-plate, a gilt bowl
       for pouring */
    const mar = F.col('marbleWhite');
    F.box(0, 0, -0.27, 1.0, 1.5, 0.06, 0, mar, 'stone'); F.box(0, 1.3, -0.24, 0.8, 0.18, 0.05, 0, F.col('turquoiseStone'), 'tile');
    F.lathe(0, 0.15, 0.0, [[0.1, 0], [0.25, 0.32], [0.26, 0.4]], 0, mar, 'stone', { flute: { n: 10, amp: 0.06 } });
    F.cyl(0, 0.5, 0.0, 0.22, 0.01, 0, F.col('water'), 'glass');
    for (const x of [-0.15, 0.15]) { F.rod(x, 0.85, -0.24, x, 0.85, -0.14, 0.02, F.col('gold'), 'gold'); F.cone(x, 0.78, -0.13, 0.025, 0.07, 0, F.col('gold'), 'gold'); }
    F.frustum(0.3, 0.55, 0.1, 0.06, 0.09, 0.06, 0, F.col('gold'), 'gold', 12);
  }
});
FURN({
  key: 'xanadu_court_towel_rack', name: 'Rack of peshtemals and pattens', culture: 'xanadu', tier: 'court', type: 'rack', role: 'towel_rack', setting: 'indoor',
  rooms: ['xc_bath', 'xc_wardrobe'], anchor: 'wall', clearance: { front: 0.6 }, materials: ['timber', 'cloth', 'nacre', 'gold', 'lacquer'],
  w: 1.4, d: 0.4, h: 1.8, variants: 1, task: ['storage'],
  build: function (F) {
    /* two rails on a lacquer frame hung with striped bath cloths (peshtemals) in red, white and blue, and below on a shelf the
       tall wooden bath pattens (nalin) inlaid with mother-of-pearl */
    const lac = F.col('lacquerRed');
    for (const x of [-0.65, 0.65]) F.box(x, 0, -0.1, 0.06, 1.8, 0.06, 0, lac, 'lacquer');
    F.box(0, 0.2, -0.18, 1.36, 1.6, 0.04, 0, F.shade(lac, -0.15), 'lacquer');
    for (const y of [1.2, 1.7]) F.rod(-0.65, y, -0.1, 0.65, y, -0.1, 0.02, F.col('gold'), 'gold');
    const C = ['ruby', 'pearl', 'lapis', 'silkCream'];
    for (let i = 0; i < 4; i++) { const x = -0.45 + i * 0.3, y = i % 2 ? 1.7 : 1.2; F.box(x, y - 0.55, -0.1, 0.26, 0.55, 0.03, 0, F.col(C[i]), 'cloth'); for (let k = 0; k < 3; k++) F.box(x, y - 0.5 + k * 0.15, -0.08, 0.27, 0.03, 0.01, 0, F.col('ruby'), 'cloth'); }
    F.box(0, 0.2, 0.0, 1.3, 0.04, 0.3, 0, lac, 'lacquer');
    for (const x of [-0.4, -0.25, 0.25, 0.4]) { F.box(x, 0.24, 0.02, 0.1, 0.18, 0.24, 0, F.col('timberRose'), 'wood'); F.box(x, 0.36, 0.02, 0.104, 0.02, 0.244, 0, F.col('pearl'), 'nacre'); }
  }
});
/* ---- the Vizier's study, the treasury, the wardrobe */
FURN({
  key: 'xanadu_court_rehal', name: 'Book stand (rehal) with an open book', culture: 'xanadu', tier: 'court', type: 'desk', role: 'rehal', setting: 'indoor',
  rooms: ['xc_study', 'xc_chancery', 'xc_cage', 'xc_dayroom', 'xc_divan'], anchor: 'floor', clearance: { front: 0.7 }, materials: ['timber', 'gold', 'cloth', 'bone', 'lacquer'],
  w: 0.8, d: 1.3, h: 0.7, variants: 1, task: ['reading'],
  build: function (F) {
    /* the folding X-stand of walnut inlaid with ivory on a low gilt tray-table, an illuminated book open on it, a reading cushion */
    const wood = F.col('timberRose');
    F.box(0, 0, -0.25, 0.7, 0.3, 0.55, 0, F.col('lacquerBlack'), 'lacquer'); F.box(0, 0.3, -0.25, 0.72, 0.03, 0.57, 0, F.col('gold'), 'gold');
        F.beam(0, 0.33, -0.36, 0, 0.6, -0.16, 0.4, 0.02, wood, 'wood'); F.beam(0, 0.33, -0.14, 0, 0.6, -0.34, 0.38, 0.02, F.shade(wood, 0.1), 'wood');
    for (const s of [-1, 1]) F.beam(s * 0.1, 0.55, -0.26, s * 0.17, 0.58, -0.2, 0.15, 0.02, F.col('paper'), 'cloth');
    F.box(0, 0.6, -0.25, 0.02, 0.02, 0.02, 0, F.col('gold'), 'gold');
    F.pillow(0, 0.1, 0.35, 0.65, 0.2, 0.6, 0, F.col('clothTurquoise'), 'cloth', { side: 0.4, puff: 0.6, round: 4 });
  }
});
FURN({
  key: 'xanadu_court_astrolabe', name: 'Astrolabe and celestial globe on a stand', culture: 'xanadu', tier: 'court', type: 'statue', role: 'astrolabe', setting: 'indoor',
  rooms: ['xc_study', 'xc_dayroom', 'xc_cage', 'xc_divan', 'xc_gifts'], anchor: 'floor', clearance: { front: 0.5 }, materials: ['bronze', 'gold', 'timber', 'lacquer'],
  w: 0.8, d: 0.8, h: 1.6, variants: 1, task: [],
  build: function (F) {
    /* a lacquer tripod table with a brass celestial globe in its gilt meridian ring, a great astrolabe hung on a bracket beside it */
    F.cyl(0, 0, 0, 0.3, 0.05, 0, F.col('lacquerBlack'), 'lacquer'); F.cyl(0, 0.05, 0, 0.04, 0.85, 0, F.col('lacquerRed'), 'lacquer');
    F.cyl(0, 0.9, 0, 0.32, 0.04, 0, F.col('gold'), 'gold');
    F.ball(0, 1.22, 0, 0.26, F.col('bronzeOld'), 'bronze');
    F.tube(Array.from({ length: 25 }, (_, k) => [0, 1.22 + Math.cos(k * F.TAU / 24) * 0.3, Math.sin(k * F.TAU / 24) * 0.3]), 0.012, F.col('gold'), 'gold');
    F.rod(0.24, 0.94, 0.0, 0.24, 1.5, 0.0, 0.015, F.col('gold'), 'gold'); F.cyl(0.24, 1.18, 0.02, 0.14, 0.015, 0, F.col('brass'), 'bronze');
  }
});
FURN({
  key: 'xanadu_court_ledger_chest', name: 'Ledger chest of brass-faced drawers', culture: 'xanadu', tier: 'court', type: 'storage', role: 'cabinet', setting: 'indoor',
  rooms: ['xc_study', 'xc_chancery', 'xc_treasury', 'xc_divan'], anchor: 'wall', clearance: { front: 0.8 }, materials: ['timber', 'metal', 'gold', 'cloth'],
  w: 1.5, d: 0.6, h: 1.3, variants: 1, task: ['storage'],
  build: function (F) {
    /* the Treasury's ledgers: a rosewood chest of drawers, four ranks of brass-faced drawers with gilt pulls, a sloping top for the open ledger */
    const wood = F.col('timberRoseDark');
    F.box(0, 0, 0, 1.5, 1.1, 0.6, 0, wood, 'wood');
    for (let r = 0; r < 4; r++) for (let c = 0; c < 3; c++) { F.box(-0.48 + c * 0.48, 0.1 + r * 0.25, 0.3, 0.44, 0.21, 0.01, 0, F.col('brass'), 'metal'); F.ball(-0.48 + c * 0.48, 0.2 + r * 0.25, 0.32, 0.02, F.col('gold'), 'gold'); }
    F.beam(-0.7, 1.1, 0.25, 0.7, 1.1, 0.25, 0.04, 0.04, F.col('gold'), 'gold');
    F.beam(0, 1.12, 0.2, 0, 1.28, -0.2, 1.4, 0.04, wood, 'wood');
    F.box(0.1, 1.2, -0.02, 0.6, 0.03, 0.36, 0, F.col('paper'), 'cloth');
  }
});
FURN({
  key: 'xanadu_court_gift_display', name: 'Stepped stand of gifts', culture: 'xanadu', tier: 'court', type: 'stack', role: 'display', setting: 'indoor',
  rooms: ['xc_gifts', 'xc_treasury', 'xc_hall'], anchor: 'wall', clearance: { front: 0.8 }, materials: ['lacquer', 'gold', 'jade', 'ceramic', 'cloth'],
  w: 1.9, d: 0.8, h: 1.7, variants: 2, task: [],
  build: function (F) {
    /* the envoys' gifts shown on three stepped tiers under a saffron cloth: gold vessels, jade bowls, celadon and blue porcelain, a
       jewelled casket, a model ship of silver */
    const lac = F.col('lacquerRed'), gold = F.col('gold');
    for (let i = 0; i < 3; i++) { F.box(0, 0, 0.25 - i * 0.22, 1.9 - i * 0.04, 0.5 + i * 0.45, 0.3, 0, F.shade(lac, -i * 0.05), 'lacquer'); F.box(0, 0.5 + i * 0.45, 0.25 - i * 0.22, 1.88 - i * 0.04, 0.02, 0.3, 0, F.col('clothSaffron'), 'cloth'); }
    const items = F.variant ? ['jade', 'gold', 'clayCeladon', 'lapis', 'gold'] : ['gold', 'clayCeladon', 'jade', 'gold', 'pearl'];
    for (let i = 0; i < 3; i++) for (let k = 0; k < 4; k++) { const x = -0.7 + k * 0.47, y = 0.52 + i * 0.45, z = 0.25 - i * 0.22, c = F.col(items[(i + k) % items.length]);
      if ((i + k) % 3 === 0) F.lathe(x, y, z, [[0.06, 0], [0.12, 0.12], [0.05, 0.25], [0.07, 0.32]], 0, c, c === gold ? 'gold' : 'ceramic');
      else if ((i + k) % 3 === 1) F.frustum(x, y, z, 0.06, 0.13, 0.1, 0, c, 'jade', 12);
      else { F.box(x, y, z, 0.26, 0.14, 0.16, 0, F.col('lacquerBlack'), 'lacquer'); F.box(x, y + 0.14, z, 0.28, 0.04, 0.18, 0, gold, 'gold'); F.ball(x, y + 0.2, z, 0.025, F.col('ruby'), 'jade'); } }
  }
});
FURN({
  key: 'xanadu_court_dowry_chest', name: 'Gilt-banded chest of turquoise lacquer', culture: 'xanadu', tier: 'court', type: 'storage', role: 'chest', setting: 'indoor',
  rooms: ['xc_harem', 'xc_cage', 'xc_bedchamber', 'xc_guest', 'xc_dorm', 'xc_treasury', 'xc_wardrobe', 'xc_family'], anchor: 'floor', clearance: { front: 0.6 }, materials: ['lacquer', 'gold'],
  w: 1.2, d: 0.6, h: 0.75, variants: 2, task: ['storage'],
  build: function (F) {
    /* a domed chest of turquoise (or rose) lacquer painted with gold flowers, banded and cornered in gilt, a lock plate of gold */
    const c = F.col(F.variant ? 'silkRose' : 'clothTurquoise'), gold = F.col('gold');
    F.box(0, 0.05, 0, 1.2, 0.5, 0.6, 0, c, 'lacquer'); F.beam(-0.6, 0.6, 0, 0.6, 0.6, 0, 0.1, 0.56, F.shade(c, 0.05), 'lacquer');
    for (const s of [-1, 1]) F.box(s * 0.6, 0.54, 0, 0.03, 0.12, 0.58, 0, gold, 'gold');
    for (const x of [-0.56, -0.2, 0.2, 0.56]) F.box(x, 0.04, 0, 0.05, 0.53, 0.62, 0, gold, 'gold');
    F.box(0, 0.3, 0.305, 0.14, 0.16, 0.01, 0, gold, 'gold');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.ball(sx * 0.55, 0.05, sz * 0.25, 0.05, gold, 'gold');
    for (let i = 0; i < 6; i++) F.ball(-0.4 + (i % 3) * 0.4, 0.2 + (i > 2 ? 0.18 : 0), 0.305, 0.03, gold, 'gold');
  }
});
FURN({
  key: 'xanadu_court_birdcage', name: 'Gilt birdcage with a songbird', culture: 'xanadu', tier: 'court', type: 'statue', role: 'birdcage', setting: 'both',
  rooms: ['xc_dayroom', 'xc_harem', 'xc_cage', 'xc_court', 'xc_loggia', 'xc_family', 'xc_bedchamber'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['gold', 'lacquer', 'foliage', 'timber'], w: 0.6, d: 0.6, h: 2.0, variants: 1, task: [],
  build: function (F) {
    /* a lacquer stand with a hook, the domed cage of gilt wire hung from it, a nightingale on its perch */
    const gold = F.col('gold');
    F.cyl(0, 0, 0, 0.25, 0.04, 0, F.col('lacquerBlack'), 'lacquer'); F.cyl(-0.2, 0.04, 0, 0.025, 1.9, 0, F.col('lacquerRed'), 'lacquer');
    F.rod(-0.2, 1.92, 0, 0.05, 1.92, 0, 0.015, gold, 'gold'); F.rod(0.05, 1.92, 0, 0.05, 1.82, 0, 0.006, gold, 'gold');
    F.cyl(0.05, 1.1, 0, 0.18, 0.03, 0, gold, 'gold');
    for (let i = 0; i < 12; i++) { const a = i * F.TAU / 12; F.rod(0.05 + Math.cos(a) * 0.18, 1.13, Math.sin(a) * 0.18, 0.05 + Math.cos(a) * 0.14, 1.6, Math.sin(a) * 0.14, 0.004, gold, 'gold'); }
    F.dome(0.05, 1.6, 0, 0.14, 0.2, 0, gold, 'gold');
    F.rod(-0.08, 1.3, 0, 0.18, 1.3, 0, 0.006, F.col('timberRose'), 'wood'); F.ell(0.05, 1.36, 0, 0.035, 0.035, 0.06, 0, F.col('timberRoseLight'), 'plant');
  }
});
FURN({
  key: 'xanadu_court_palanquin', name: 'The Sultan\'s palanquin (four bearers)', culture: 'xanadu', tier: 'court', type: 'monument', role: 'palanquin', setting: 'indoor',
  rooms: ['xc_litter'], anchor: 'floor', clearance: { front: 0.6, back: 0.6, left: 0.6, right: 0.6 }, materials: ['lacquer', 'gold', 'cloth', 'timber', 'stone'],
  w: 4.4, d: 1.7, h: 2.5, variants: 1, task: [],
  build: function (F) {
    /* the gilt litter set down on its trestles: a broad cushioned seat walled in gilt jali, a little dome over it, two great poles
       running fore and aft for the four bearers */
    const gold = F.col('gold');
    for (const x of [-1.3, 1.3]) { F.box(x, 0, 0, 0.12, 0.6, 1.5, 0, F.col('timberRoseDark'), 'wood'); }
    for (const z of [-0.65, 0.65]) F.rod(-2.2, 0.68, z, 2.2, 0.68, z, 0.07, F.col('lacquerRed'), 'lacquer');
    for (const z of [-0.65, 0.65]) for (const x of [-2.2, 2.2]) F.ball(x, 0.68, z, 0.1, gold, 'gold');
    F.box(0, 0.6, 0, 1.8, 0.2, 1.4, 0, gold, 'gold');
    F.pillow(0, 0.9, 0, 1.6, 0.2, 1.2, 0, F.col('clothSaffron'), 'cloth', { side: 0.5, puff: 0.4, round: 6 });
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.cyl(sx * 0.85, 0.8, sz * 0.65, 0.05, 1.3, 0, gold, 'gold');
    for (const sz of [-1, 1]) F.box(0, 1.0, sz * 0.67, 1.6, 0.9, 0.03, 0, F.col('goldDark'), 'gold');
    F.box(0, 2.1, 0, 1.9, 0.1, 1.5, 0, gold, 'gold'); F.dome(0, 2.2, 0, 0.6, 0.28, 0, F.col('pearl'), 'stone'); F.cone(0, 2.42, 0, 0.04, 0.08, 0, gold, 'gold');
    F.box(0, 1.85, 0.7, 1.9, 0.24, 0.02, 0, F.col('clothMaroon'), 'cloth'); F.box(0, 1.85, -0.7, 1.9, 0.24, 0.02, 0, F.col('clothMaroon'), 'cloth');
  }
});
/* the citadel's room kinds (xc_*) take only the pieces that list them: the court set and the older pieces join here, by kind.
   A wall hanging that a tall room drops toward the floor (the court tapestry, banner and scroll, the painted hanging on its
   poles) is left out on purpose; the frieze (high) and the wall rug (hem 1.1 m) are in */
(function () {
  const XC = {
    xanadu_court_divan: ['xc_audience', 'xc_reception', 'xc_feast', 'xc_dayroom', 'xc_family', 'xc_harem', 'xc_guest', 'xc_gifts', 'xc_hall', 'xc_loggia', 'xc_bath', 'xc_divan', 'xc_court'],
    xanadu_court_low_table: ['xc_audience', 'xc_reception', 'xc_feast', 'xc_dayroom', 'xc_family', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_divan', 'xc_loggia', 'xc_music', 'xc_bedchamber'],
    xanadu_court_table: ['xc_feast', 'xc_family', 'xc_wardrobe'],
    xanadu_court_throne: ['xc_divan', 'xc_study', 'xc_reception', 'xc_dayroom'],
    xanadu_court_desk: ['xc_study', 'xc_chancery', 'xc_divan', 'xc_cage'],
    xanadu_court_cabinet: ['xc_treasury', 'xc_wardrobe', 'xc_study', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_bedchamber', 'xc_gifts', 'xc_chancery', 'xc_family'],
    xanadu_court_bookcase: ['xc_study', 'xc_chancery', 'xc_cage', 'xc_dayroom', 'xc_divan'],
    xanadu_court_hearth: ['xc_bedchamber', 'xc_dayroom', 'xc_harem', 'xc_guest', 'xc_family', 'xc_study'],
    xanadu_court_fire: ['xc_audience', 'xc_feast', 'xc_hall', 'xc_court', 'xc_loggia', 'xc_gifts', 'xc_reception'],
    xanadu_court_lamp: ['xc_audience', 'xc_reception', 'xc_feast', 'xc_dayroom', 'xc_family', 'xc_bedchamber', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_dorm', 'xc_music', 'xc_study', 'xc_chancery', 'xc_divan', 'xc_treasury', 'xc_gifts', 'xc_hall', 'xc_loggia', 'xc_bath', 'xc_wardrobe', 'xc_court', 'xc_litter'],
    xanadu_court_candelabra: ['xc_audience', 'xc_reception', 'xc_feast', 'xc_dayroom', 'xc_family', 'xc_bedchamber', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_study', 'xc_chancery', 'xc_divan', 'xc_music'],
    xanadu_court_hanging: ['xc_audience', 'xc_reception', 'xc_feast', 'xc_dayroom', 'xc_family', 'xc_bedchamber', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_dorm', 'xc_music', 'xc_study', 'xc_chancery', 'xc_divan', 'xc_treasury', 'xc_gifts', 'xc_hall', 'xc_loggia', 'xc_bath', 'xc_wardrobe', 'xc_litter'],
    xanadu_court_carpet: ['xc_audience', 'xc_reception', 'xc_feast', 'xc_dayroom', 'xc_family', 'xc_bedchamber', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_dorm', 'xc_music', 'xc_study', 'xc_chancery', 'xc_divan', 'xc_gifts', 'xc_hall', 'xc_loggia', 'xc_treasury'],
    xanadu_court_screen: ['xc_harem', 'xc_bedchamber', 'xc_guest', 'xc_bath', 'xc_dayroom', 'xc_cage', 'xc_dorm', 'xc_wardrobe', 'xc_family'],
    xanadu_court_frieze: ['xc_audience', 'xc_reception', 'xc_dining', 'xc_dayroom', 'xc_bedchamber', 'xc_divan', 'xc_gifts', 'xc_hall', 'xc_loggia', 'xc_bath', 'xc_music', 'xc_harem', 'xc_cage'],
    xanadu_court_wall_rug: ['xc_guest', 'xc_harem', 'xc_dorm', 'xc_study', 'xc_chancery', 'xc_family', 'xc_treasury', 'xc_cage', 'xc_music', 'xc_wardrobe'],
    xanadu_court_art: ['xc_audience', 'xc_reception', 'xc_dayroom', 'xc_family', 'xc_bedchamber', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_study', 'xc_chancery', 'xc_gifts', 'xc_hall', 'xc_treasury'],
    xanadu_court_statue: ['xc_audience', 'xc_hall', 'xc_gifts', 'xc_court', 'xc_loggia', 'xc_feast', 'xc_divan', 'xc_reception'],
    xanadu_court_jug: ['xc_feast', 'xc_dayroom', 'xc_family', 'xc_harem', 'xc_guest', 'xc_bedchamber', 'xc_reception', 'xc_cage', 'xc_divan', 'xc_loggia', 'xc_music'],
    xanadu_court_bowl: ['xc_feast', 'xc_dayroom', 'xc_family', 'xc_harem', 'xc_reception', 'xc_cage', 'xc_loggia', 'xc_gifts'],
    xanadu_court_incense_burner: ['xc_audience', 'xc_reception', 'xc_feast', 'xc_dayroom', 'xc_family', 'xc_bedchamber', 'xc_harem', 'xc_cage', 'xc_guest', 'xc_study', 'xc_divan', 'xc_music', 'xc_bath'],
    xanadu_court_map_table: ['xc_divan', 'xc_study'],
    xanadu_court_card_cabinet: ['xc_chancery', 'xc_treasury', 'xc_study'],
    xanadu_court_strongbox: ['xc_treasury', 'xc_study', 'xc_bedchamber', 'xc_guest', 'xc_wardrobe', 'xc_chancery', 'xc_gifts'],
    xanadu_court_bath_pool: ['xc_bath'],
    xanadu_court_wall_fountain: ['xc_bath', 'xc_court', 'xc_dayroom', 'xc_harem', 'xc_dining', 'xc_family', 'xc_hall', 'xc_cage'],
    xanadu_common_planter: ['xc_court', 'xc_hall', 'xc_loggia', 'xc_dayroom', 'xc_gifts', 'xc_feast', 'xc_harem', 'xc_bath'],
    xanadu_common_bench: ['xc_court', 'xc_hall', 'xc_litter'],
    xanadu_common_store: ['xc_family'],
    xanadu_common_chest: ['xc_dorm', 'xc_wardrobe', 'xc_litter'],
    xanadu_common_rack: ['xc_wardrobe', 'xc_bath', 'xc_litter'],
    xanadu_common_books: ['xc_study', 'xc_chancery', 'xc_cage'],
    xanadu_common_scroll_rack: ['xc_chancery', 'xc_study'],
    xanadu_common_desk: ['xc_chancery'],
    xanadu_works_scribe_desk: ['xc_chancery'],
    xanadu_common_chair: ['xc_chancery', 'xc_divan', 'xc_study'],
    xanadu_trade_armour_stand: ['xc_gifts'],
    xanadu_trade_display: ['xc_gifts', 'xc_treasury'],
    /* the vestibules and stairs, the guard's mess, the court temple, its priests' cells and its drum circuit */
    xanadu_common_table: ['xc_mess'], xanadu_common_lamp: ['xc_mess', 'xc_cell', 'xc_lobby'], xanadu_common_hanging: ['xc_mess', 'xc_lobby', 'xc_kora'],
    xanadu_common_hearth: ['xc_mess'], xanadu_common_jug: ['xc_mess'], xanadu_common_bowl: ['xc_mess'], xanadu_trade_weapon_rack: ['xc_mess'],
    xanadu_common_bed: ['xc_cell'], xanadu_common_rug: ['xc_cell', 'xc_kora', 'xc_temple'], xanadu_common_candle: ['xc_cell', 'xc_temple'],
    xanadu_court_altar: ['xc_temple'], xanadu_common_meditation_cushion: ['xc_temple'], xanadu_common_skylight_column: ['xc_temple'], xanadu_common_butter_lamp_rack: ['xc_temple', 'xc_kora', 'xc_cell'],
    xanadu_common_prayer_wheels: ['xc_kora', 'xc_temple'], xanadu_court_chorten: ['xc_temple']
  };
  /* more of the older pieces for the rooms above (pushed after the table so the table reads by key) */
  const MORE = { xanadu_common_bench: ['xc_mess', 'xc_lobby', 'xc_kora'], xanadu_common_store: ['xc_mess'], xanadu_common_rack: ['xc_mess', 'xc_cell'],
    xanadu_common_chest: ['xc_cell'], xanadu_common_desk: ['xc_cell'], xanadu_common_chair: ['xc_cell'], xanadu_common_scroll_rack: ['xc_cell'], xanadu_common_books: ['xc_cell'],
    xanadu_court_divan: ['xc_lobby'], xanadu_court_lamp: ['xc_lobby', 'xc_temple', 'xc_kora'], xanadu_court_hanging: ['xc_lobby', 'xc_temple'], xanadu_court_frieze: ['xc_lobby', 'xc_temple', 'xc_kora'],
    xanadu_court_wall_rug: ['xc_lobby', 'xc_temple', 'xc_cell'], xanadu_court_statue: ['xc_lobby', 'xc_temple'], xanadu_common_planter: ['xc_lobby', 'xc_temple', 'xc_kora'],
    xanadu_court_kubla_hanging: ['xc_lobby'], xanadu_court_censer: ['xc_lobby', 'xc_temple', 'xc_kora'], xanadu_court_lamp_tree: ['xc_temple'], xanadu_court_great_chandelier: ['xc_temple'],
    xanadu_court_carpet: ['xc_temple'], xanadu_court_suzani: ['xc_cell'] };
  for (const k in MORE) XC[k] = (XC[k] || []).concat(MORE[k]);
  for (const k in XC) { const A = FURN_BY_KEY[k]; if (!A) { console.error('xanadu citadel rooms: no piece ' + k); continue; } for (const r of XC[k]) if (A.rooms.indexOf(r) < 0) A.rooms.push(r); }
})();
/* ------------------------------------------------------------------ the Order of the Beacon's pieces (settlements/beacon
   FURNITURE.md "Pieces the catalog lacks", B8, 2026-11-23): the lamp's rooms (the switch room, the signal room, the generator
   house, the workshop), the Hall of Lights, the chapels. The hour drum, the reader's seat and the signal mirror are shared with
   the House of the Tempest's list. The lamp head itself is kits/ancients' (anc_beacon_lamp), not the catalog's */
FURN({
  key: 'xanadu_cable_drum', name: 'Drum of spare cable', culture: 'xanadu', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['workshop', 'store', 'signals'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'metal', 'cloth'],
  w: 1.25, d: 1.1, h: 1.15, variants: 1,
  build: function (F) {
    /* a timber reel stood on end on a low pallet: two flanges, the cable wound thick between them, its end tied off */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark');
    F.box(0, 0, 0, 1.1, 0.12, 1.1, 0, dk, 'wood');
    F.cyl(0, 0.12, 0, 0.52, 0.06, 0, wd, 'wood');
    F.cyl(0, 0.18, 0, 0.42, 0.86, 0, F.col('lacquerBlack'), 'cloth');
    F.cyl(0, 1.04, 0, 0.52, 0.06, 0, wd, 'wood');
    F.cyl(0, 1.1, 0, 0.12, 0.05, 0, F.col('iron'), 'metal');
    F.rod(0.42, 0.9, 0, 0.6, 0.4, 0.2, 0.025, F.col('lacquerBlack'), 'cloth');
  }
});
FURN({
  key: 'xanadu_common_hour_drum', name: 'Drum of the hours', culture: 'xanadu', tier: 'common', type: 'statue', setting: 'indoor',
  rooms: ['lobby', 'gallery', 'hall', 'chamber'], anchor: 'floor', clearance: { front: 1.0 },
  materials: ['timber', 'cloth', 'metal'],
  w: 1.4, d: 1.4, h: 1.9, variants: 1,
  build: function (F) {
    /* a big barrel drum on a red lacquer stand, its hide heads ringed with brass studs, the beater hung on the stand's post */
    const lq = F.col('lacquerRed'), br = F.col('brass');
    for (const [x, z] of [[-0.6, -0.6], [0.6, -0.6], [0.6, 0.6], [-0.6, 0.6]]) F.box(x, 0, z, 0.1, 0.75, 0.1, 0, lq, 'wood');
    F.box(0, 0.7, 0, 1.3, 0.08, 1.3, 0, lq, 'wood');
    F.cyl(0, 0.78, 0, 0.6, 0.95, 0, F.col('columnRed'), 'wood');
    F.cyl(0, 1.73, 0, 0.62, 0.04, 0, F.col('clothIvory'), 'cloth');
    for (let i = 0; i < 16; i++) { const a = i * Math.PI / 8; F.ball(Math.cos(a) * 0.61, 1.72, Math.sin(a) * 0.61, 0.025, br, 'metal'); }
    for (const y of [0.98, 1.52]) F.cyl(0, y, 0, 0.615, 0.05, 0, F.col('goldDark'), 'metal');
    F.box(0.66, 0.78, 0.66, 0.08, 1.1, 0.08, 0, lq, 'wood');
    F.rod(0.62, 1.8, 0.62, 0.3, 1.2, 0.62, 0.03, F.col('timberRoseLight'), 'wood');
  }
});
FURN({
  key: 'xanadu_common_reader_seat', name: 'Reader\'s raised seat and lectern', culture: 'xanadu', tier: 'common', type: 'seating', setting: 'indoor',
  rooms: ['hall', 'audience'], anchor: 'floor', clearance: { front: 1.2 },
  materials: ['timber', 'cloth'],
  w: 1.2, d: 1.75, h: 1.9, variants: 1,
  build: function (F) {
    /* the refectory reader's seat: a stepped dais, a cushioned seat with a low back, the book's lectern before it at his knee */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark');
    F.box(0, 0, 0, 1.2, 0.45, 1.3, 0, dk, 'wood');
    F.box(0, 0, 0.75, 0.8, 0.22, 0.2, 0, dk, 'wood');
    F.box(0, 0.45, -0.2, 0.7, 0.4, 0.6, 0, wd, 'wood');
    F.box(0, 0.85, -0.2, 0.68, 0.1, 0.58, 0, F.col('clothSaffron'), 'cloth');
    F.box(0, 0.45, -0.52, 0.72, 1.4, 0.08, 0, wd, 'wood');
    F.box(0, 0.45, 0.42, 0.12, 0.85, 0.12, 0, dk, 'wood');
    F.box(0, 1.3, 0.42, 0.55, 0.05, 0.4, 0, wd, 'wood');
    F.box(0, 1.35, 0.42, 0.4, 0.05, 0.28, 0, F.col('paper'), 'cloth');
  }
});
FURN({
  key: 'xanadu_common_signal_mirror', name: 'Signal mirror on its tripod', culture: 'xanadu', tier: 'common', type: 'board', setting: 'indoor',
  rooms: ['signals', 'study'], anchor: 'floor', clearance: { front: 1.0 },
  materials: ['timber', 'metal', 'glass'],
  w: 0.9, d: 1.25, h: 1.75, variants: 1,
  build: function (F) {
    /* a heliograph: a round-cornered mirror in a brass frame on a timber tripod, a sighting vane on a rod before it, and a
       shutter of brass slats that the signaller works with a lever */
    const br = F.col('brass'), wd = F.col('timberRoseDark');
    F.rod(0, 1.05, 0, -0.38, 0, -0.3, 0.025, wd, 'wood'); F.rod(0, 1.05, 0, 0.38, 0, -0.3, 0.025, wd, 'wood'); F.rod(0, 1.05, 0, 0, 0, 0.4, 0.025, wd, 'wood');
    F.box(0, 1.05, 0, 0.62, 0.62, 0.05, 0, br, 'metal');
    F.box(0, 1.09, 0.03, 0.54, 0.54, 0.01, 0, F.col('glassClear'), 'glass');
    for (let i = 0; i < 4; i++) F.box(0, 1.1 + i * 0.13, 0.12, 0.56, 0.035, 0.012, 0, br, 'metal');
    F.rod(0, 1.36, 0.06, 0, 1.36, 0.6, 0.012, br, 'metal');
    F.box(0, 1.3, 0.6, 0.02, 0.14, 0.02, 0, br, 'metal');
    F.rod(0.33, 1.2, 0.1, 0.45, 1.5, 0.1, 0.015, F.col('iron'), 'metal');
  }
});
FURN({
  key: 'xanadu_court_gold_banner', name: 'Banner of the Order of the Beacon', culture: 'xanadu', tier: 'court', type: 'banner', setting: 'indoor',
  rooms: ['shrine', 'audience', 'chamber', 'lobby', 'hall'], anchor: 'wall', hung: 'top', clearance: { front: 0.6 },
  materials: ['timber', 'cloth', 'metal'],
  w: 1.1, d: 0.12, h: 1.9, variants: 1,
  build: function (F) {
    /* gold silk hung from a red lacquer rod with gilt finials (the hem rule: hung from its top, its hem 1.1 m over the floor;
       the owner, 2026-11-16 and 11-17): the eight-spoked wheel in darker gold with a ray rising from its hub, a maroon border,
       a gold fringe at the hem. Drawn from y 0 (the hem) to the rod, flat on the wall */
    const lq = F.col('lacquerRed'), g = F.col('gold'), gd = F.col('goldDark');
    F.box(0, 0.04, -0.03, 1.0, 1.74, 0.03, 0, F.col('clothMaroon'), 'cloth');
    F.box(0, 0.12, -0.012, 0.88, 1.58, 0.01, 0, F.col('clothGoldBand'), 'cloth');
    F.box(0, 0, -0.012, 0.92, 0.06, 0.012, 0, gd, 'cloth');
    F.box(0, 0.98, -0.005, 0.5, 0.06, 0.01, 0, gd, 'cloth'); F.box(0, 0.73, -0.005, 0.06, 0.5, 0.01, 0, gd, 'cloth');
    F.box(0, 0.94, 0.0, 0.12, 0.14, 0.01, 0, F.col('clothSaffron'), 'cloth');
    F.box(0, 1.08, 0.0, 0.04, 0.6, 0.01, 0, F.col('clothIvory'), 'cloth');
    F.box(0, 1.78, -0.03, 1.1, 0.06, 0.06, 0, lq, 'wood');
    for (const x of [-0.56, 0.56]) F.ball(x, 1.81, -0.03, 0.04, g, 'metal');
    F.box(0, 1.84, -0.05, 0.03, 0.06, 0.02, 0, F.col('iron'), 'metal');
  }
});
FURN({
  key: 'xanadu_court_relic_lamp', name: 'The order\'s first lamp under its silk', culture: 'xanadu', tier: 'court', type: 'statue', setting: 'indoor',
  rooms: ['shrine'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['metal', 'cloth', 'glass'],
  w: 0.8, d: 0.8, h: 1.45, variants: 1,
  build: function (F) {
    /* a small dead Ancient lamp (white metal, its glass long dark) on a gilt stand, half under a saffron silk cover */
    const g = F.col('gold');
    F.frustum(0, 0, 0, 0.34, 0.22, 0.85, 0, g, 'metal', 12);
    F.box(0, 0.85, 0, 0.5, 0.05, 0.5, 0, F.col('goldDark'), 'metal');
    F.box(0, 0.9, 0, 0.36, 0.36, 0.46, 0, F.col('ancientWhite'), 'metal');
    F.box(0, 0.94, 0.235, 0.28, 0.28, 0.01, 0, F.col('slatePanel'), 'glass');
    F.box(0, 0.9, -0.08, 0.44, 0.44, 0.34, 0, F.col('clothSaffron'), 'cloth');
  }
});
FURN({
  key: 'xanadu_generator_set', name: 'Engine and dynamo of the lamp', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['workshop'], anchor: 'floor', clearance: { front: 1.2 },
  materials: ['timber', 'metal'],
  w: 2.8, d: 1.4, h: 3.0, variants: 1,
  build: function (F) {
    /* the Geomancers' engine set on an Ancient dynamo: a timber bed, the cast block, the flywheel (a heavy rim on spokes), the
       dynamo's white drum, the exhaust stack rising to the roof, the day tank on its frame */
    const ir = F.col('iron'), wd = F.col('timberRoseDark');
    F.box(0, 0, 0, 2.8, 0.25, 1.3, 0, wd, 'wood');
    F.box(-0.55, 0.25, 0, 1.0, 0.9, 0.8, 0, ir, 'metal');
    F.box(-0.55, 1.15, 0, 0.7, 0.25, 0.6, 0, F.shade(ir, 0.1), 'metal');
    const rim = []; for (let i = 0; i <= 20; i++) { const a = i * Math.PI / 10; rim.push([0.25, 0.95 + Math.sin(a) * 0.6, Math.cos(a) * 0.6]); }
    F.tube(rim, 0.07, ir, 'metal');
    for (let i = 0; i < 4; i++) { const a = i * Math.PI / 4; F.rod(0.25, 0.95 - Math.sin(a) * 0.58, -Math.cos(a) * 0.58, 0.25, 0.95 + Math.sin(a) * 0.58, Math.cos(a) * 0.58, 0.03, ir, 'metal'); }
    F.cyl(0.95, 0.25, 0, 0.42, 0.95, 0, F.col('ancientWhite'), 'metal');
    F.rod(-0.55, 1.4, 0, -0.55, 3.0, 0, 0.09, F.col('soot'), 'metal');
    F.box(1.1, 0.25, -0.45, 0.5, 1.1, 0.06, 0, wd, 'wood');
    F.cyl(1.1, 1.35, -0.45, 0.26, 0.55, 0, F.col('brass'), 'metal');
  }
});
FURN({
  key: 'xanadu_lamp_switchboard', name: 'The Ancient switchboard, refitted', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['workshop', 'signals'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['stone', 'metal', 'emissive'],
  w: 1.6, d: 0.45, h: 2.1, variants: 1,
  build: function (F) {
    /* a slate panel on iron legs: brass levers in a row, three dials, the shutter key on its cord, and the small lamp that
       burns while the engine runs */
    const sl = F.col('slatePanel'), br = F.col('brass');
    for (const x of [-0.7, 0.7]) F.box(x, 0, 0, 0.08, 0.6, 0.4, 0, F.col('iron'), 'metal');
    F.box(0, 0.6, -0.1, 1.6, 1.5, 0.12, 0, sl, 'stone');
    for (let i = 0; i < 6; i++) F.rod(-0.55 + i * 0.22, 1.0, -0.03, -0.55 + i * 0.22, 1.18, 0.12, 0.018, br, 'metal');
    for (let i = 0; i < 3; i++) { F.box(-0.45 + i * 0.45, 1.55, -0.035, 0.26, 0.26, 0.02, 0, F.col('clothIvory'), 'metal'); F.box(-0.45 + i * 0.45, 1.66, -0.022, 0.015, 0.1, 0.01, 0, F.col('ink'), 'metal'); }
    F.ball(0.62, 1.9, -0.02, 0.05, F.col('flame'), 'glow');
    F.rod(-0.7, 1.3, -0.02, -0.7, 0.85, 0.05, 0.008, F.col('ink'), 'metal'); F.box(-0.7, 0.8, 0.05, 0.05, 0.08, 0.02, 0, br, 'metal');
  }
});
FURN({
  key: 'xanadu_lens_bench', name: 'Lens bench', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['workshop', 'school'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['timber', 'cloth', 'glass', 'metal'],
  w: 1.6, d: 0.75, h: 1.4, variants: 1,
  build: function (F) {
    /* a padded cradle on a bench, a lens in it, the chamois and the rouge box beside, a brass gauge and a hooded lamp */
    const wd = F.col('timberRose');
    for (const [x, z] of [[-0.72, -0.3], [0.72, -0.3], [0.72, 0.3], [-0.72, 0.3]]) F.box(x, 0, z, 0.07, 0.82, 0.07, 0, F.col('timberRoseDark'), 'wood');
    F.box(0, 0.82, 0, 1.6, 0.06, 0.75, 0, wd, 'wood');
    F.box(-0.2, 0.88, 0, 0.6, 0.14, 0.45, 0, F.col('clothMaroon'), 'cloth');
    F.dome(-0.2, 0.98, 0, 0.2, 0.08, 0, F.col('glassClear'), 'glass');
    F.box(0.35, 0.88, 0.15, 0.25, 0.02, 0.2, 0, F.col('clothIvory'), 'cloth');
    F.box(0.4, 0.88, -0.15, 0.16, 0.08, 0.12, 0, F.col('wax'), 'wood');
    F.rod(0.6, 0.88, 0.05, 0.6, 1.08, 0.05, 0.012, F.col('brass'), 'metal');
    F.rod(-0.7, 0.88, -0.3, -0.7, 1.35, -0.3, 0.015, F.col('iron'), 'metal');
    F.cone(-0.55, 1.2, -0.25, 0.12, 0.14, 0, F.col('iron'), 'metal');
  }
});
FURN({
  key: 'xanadu_register_of_lights', name: 'The Register of Lights', culture: 'xanadu', tier: 'court', type: 'altar', setting: 'indoor',
  rooms: ['shrine'], anchor: 'wall', clearance: { front: 1.2 },
  materials: ['timber', 'metal', 'cloth', 'emissive'],
  w: 2.2, d: 0.9, h: 1.7, variants: 1,
  build: function (F) {
    /* a stepped shelf of small brass lamps, one for each light the order keeps, a name tablet under each: two burn (the
       Beacon, Strongbow's gate: the owner, 2026-11-23) and the rest are empty cups kept for the lamps still to be found */
    const lq = F.col('lacquerRed'), br = F.col('brass');
    for (let s = 0; s < 3; s++) F.box(0, 0, -0.3 + s * 0.3, 2.2, 1.4 - s * 0.4, 0.3, 0, s === 0 ? F.col('lacquerBlack') : lq, 'wood');
    let n = 0;
    for (let s = 0; s < 3; s++) for (let i = 0; i < 5; i++) { if (s === 0 && (i === 0 || i === 4)) continue;
      const x = -0.8 + i * 0.4, y = 1.4 - s * 0.4, z = -0.3 + s * 0.3;
      F.frustum(x, y, z, 0.05, 0.08, 0.1, 0, br, 'metal', 10);
      if (n < 2) F.ball(x, y + 0.14, z, 0.035, F.col('flame'), 'glow');
      F.box(x, y - 0.17, z + 0.155, 0.22, 0.1, 0.01, 0, F.col('paper'), 'cloth');
      n++; }
  }
});
FURN({
  key: 'xanadu_signal_lectern', name: 'The signal book on its lectern', culture: 'xanadu', tier: 'common', type: 'desk', setting: 'indoor',
  rooms: ['signals', 'school'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['timber', 'cloth', 'metal'],
  w: 1.2, d: 0.6, h: 2.2, variants: 1,
  build: function (F) {
    /* the signal book open on a lectern beside the shutter key, and above it on the wall the sound grid of the syllabary
       (a syllable is a row and a column of flashes: the owner's answer, 2026-11-23, the signal book is written in it) */
    const wd = F.col('timberRose'), ink = F.col('ink');
    F.box(-0.15, 0, 0, 0.14, 1.05, 0.14, 0, F.col('timberRoseDark'), 'wood');
    F.box(-0.15, 1.05, 0.02, 0.6, 0.06, 0.42, 0, wd, 'wood');
    F.box(-0.15, 1.11, 0.02, 0.5, 0.04, 0.34, 0, F.col('paper'), 'cloth');
    F.box(0.4, 0, 0, 0.3, 0.9, 0.3, 0, F.col('timberRoseDark'), 'wood');
    F.rod(0.4, 0.9, 0, 0.4, 1.1, 0.08, 0.02, F.col('brass'), 'metal');
    F.box(0, 1.35, -0.27, 1.2, 0.8, 0.04, 0, F.col('clothIvory'), 'cloth');
    for (let r = 0; r < 5; r++) for (let c = 0; c < 5; c++) F.box(-0.44 + c * 0.22, 1.43 + r * 0.14, -0.245, 0.12, 0.05, 0.005, 0, (r + c) % 2 ? ink : F.col('clothMaroon'), 'cloth');
  }
});

/* ======================================================================
   Wave 4 Xanadu Architectural, Turned-Work & Tocharian Sound-Grid Helpers
   (Draws exclusively through F.* and F.col / F.shade / F.css / F.TAU.)
   ====================================================================== */
const XW_X = [1, 0, 0], XW_Y = [0, 1, 0], XW_Z = [0, 0, 1];

function xwAt(F, x, z, ry, fn) {
  const X = F.x, Z = F.z, RY = F.ry;
  F.shift(x, z); F.ry = RY + ry;
  fn();
  F.x = X; F.z = Z; F.ry = RY;
}

function xwRing(F, cx, cy, cz, R, r, u, v, col, fam, n, seg) {
  n = n || 20;
  const pts = [];
  for (let i = 0; i <= n; i++) {
    const a = (i / n) * F.TAU, c = Math.cos(a) * R, s = Math.sin(a) * R;
    pts.push([cx + u[0] * c + v[0] * s, cy + u[1] * c + v[1] * s, cz + u[2] * c + v[2] * s]);
  }
  F.tube(pts, r, col, fam, { seg: seg || 6 });
}

function xwArc(F, cx, cy, cz, R, r, a0, a1, u, v, col, fam, n, seg) {
  n = n || 14;
  const pts = [];
  for (let i = 0; i <= n; i++) {
    const a = a0 + (i / n) * (a1 - a0), c = Math.cos(a) * R, s = Math.sin(a) * R;
    pts.push([cx + u[0] * c + v[0] * s, cy + u[1] * c + v[1] * s, cz + u[2] * c + v[2] * s]);
  }
  F.tube(pts, r, col, fam, { seg: seg || 6 });
}

function xwDisc(F, x, y, z, R, t, col, fam) {
  if (R < 0.09) F.rod(x, y, z - t / 2, x, y, z + t / 2, R, col, fam);
  else F.ell(x, y, z, R, R, Math.max(0.01, t / 2), 0, col, fam);
}

/* S-curved Yuan/Mughal cabriole horse-hoof leg from y0..y0+h at corner (x, z), sx/sz in {-1, +1} */
function xwCabLeg(F, x, y0, z, h, sx, sz, rTop, colW, famW, colFoot, famFoot) {
  const k = Math.min(0.055, h * 0.08);
  F.cyl(x, y0, z, rTop * 0.92, Math.min(0.04, h * 0.12), 0, colFoot, famFoot);
  const pts = [
    [x, y0 + 0.02, z],
    [x - sx * k * 0.35, y0 + h * 0.24, z - sz * k * 0.35],
    [x + sx * k * 0.85, y0 + h * 0.66, z + sz * k * 0.85],
    [x, y0 + h, z]
  ];
  F.tube(pts, function (t) { return rTop * (0.62 + 0.46 * t); }, colW, famW, { seg: 8 });
  /* carved cloud-scroll knee bracket under apron */
  if (h >= 0.32) {
    F.beam(x, y0 + h * 0.72, z, x - sx * Math.min(0.11, h * 0.16), y0 + h - 0.02, z, rTop * 1.1, rTop * 0.85, colW, famW);
    F.beam(x, y0 + h * 0.72, z, x, y0 + h - 0.02, z - sz * Math.min(0.11, h * 0.16), rTop * 0.85, rTop * 1.1, colW, famW);
  }
}

/* Double-lotus sculpted throne pedestal (standing at y, height h, base radius rB) */
function xwLotusBase(F, x, y, z, rB, h, colGold, colDark) {
  F.cyl(x, y, z, rB * 1.04, h * 0.14, 0, colDark, 'gold');
  F.lathe(x, y + h * 0.12, z, [
    [rB * 0.96, 0], [rB * 1.02, h * 0.20], [rB * 0.74, h * 0.42],
    [rB * 0.78, h * 0.50], [rB * 1.00, h * 0.76], [rB * 0.90, h * 0.88]
  ], 0, colGold, 'gold', { nu: 28, nv: 14, lobes: { n: 16, amp: 0.075 } });
  F.cyl(x, y + h * 0.50, z, rB * 0.82, h * 0.08, 0, colDark, 'gold');
  F.cyl(x, y + h * 0.92, z, rB * 0.92, h * 0.08, 0, colDark, 'gold');
}

/* Pagoda / baldachin canopy from y0..y0+h covering w x d (including upturned eave kicks, dougong & bells) */
function xwPagodaCanopy(F, x, y0, z, w, d, h, colArch, famArch, colRoof, famRoof, colGold, withBells) {
  const ew = w - 0.08, ed = d - 0.08, hArch = h * 0.24, hRoof = h * 0.52, yR = y0 + hArch;
  F.box(x, y0, z, ew * 0.90, hArch * 0.55, ed * 0.90, 0, colArch, famArch);
  F.box(x, y0 + hArch * 0.50, z, ew * 0.96, hArch * 0.50, ed * 0.96, 0, colGold, 'gold');
  /* dougong bracket blocks along eaves */
  const nx = Math.max(2, Math.round(ew / 0.45));
  for (let i = 0; i <= nx; i++) {
    const bx = x - ew * 0.44 + (i / nx) * ew * 0.88;
    for (const sz of [-1, 1]) F.box(bx, y0 + hArch * 0.22, z + sz * ed * 0.46, 0.07, hArch * 0.65, 0.09, 0, colArch, famArch);
  }
  F.hipRoof(x, yR, z, ew, hRoof, ed, 0, colRoof, famRoof);
  /* four upturned corner eave kicks + optional hanging bronze corner bells */
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
    const cx0 = x + sx * ew * 0.40, cz0 = z + sz * ed * 0.40;
    const cx1 = x + sx * (w * 0.49), cz1 = z + sz * (d * 0.49);
    F.beam(cx0, yR + 0.02, cz0, cx1, yR + hRoof * 0.34, cz1, 0.055, 0.04, colGold, 'gold');
    if (withBells) {
      const bx = x + sx * ew * 0.46, bz = z + sz * ed * 0.46;
      F.rod(bx, yR, bz, bx, yR - 0.07, bz, 0.005, colGold, 'gold');
      F.lathe(bx, yR - 0.14, bz, [[0.028, 0], [0.022, 0.04], [0.010, 0.07]], 0, colGold, 'gold', { nu: 12 });
    }
  }
  /* lotus stupa finial */
  const fh = Math.max(0.08, h - hArch - hRoof);
  F.lathe(x, yR + hRoof - 0.01, z, [
    [0.08, 0], [0.10, fh * 0.22], [0.045, fh * 0.48], [0.065, fh * 0.68], [0.012, fh]
  ], 0, colGold, 'gold', { nu: 16 });
}

/* Recessed geometric jali lattice panel centred at (x, z), bottom at y, width w, height h, frame depth d */
function xwJaliPanel(F, x, y, z, w, h, d, nx, ny, colFrame, famFrame, colBar, famBar) {
  const tf = Math.min(0.05, w * 0.1, h * 0.1);
  F.box(x, y, z, w, tf, d, 0, colFrame, famFrame);
  F.box(x, y + h - tf, z, w, tf, d, 0, colFrame, famFrame);
  for (const sx of [-1, 1]) F.box(x + sx * (w - tf) / 2, y + tf, z, tf, h - 2 * tf, d, 0, colFrame, famFrame);
  const iw = w - 2 * tf, ih = h - 2 * tf;
  for (let i = 1; i < nx; i++) F.rod(x - iw / 2 + (i / nx) * iw, y + tf, z, x - iw / 2 + (i / nx) * iw, y + h - tf, z, 0.008, colBar, famBar);
  for (let j = 1; j < ny; j++) F.rod(x - iw / 2, y + tf + (j / ny) * ih, z, x + iw / 2, y + tf + (j / ny) * ih, z, 0.008, colBar, famBar);
  /* central lozenge medallion */
  const rw = Math.min(iw * 0.28, 0.18), rh = Math.min(ih * 0.28, 0.18), cy = y + h / 2;
  F.beam(x - rw, cy, z, x, cy + rh, z, 0.02, d * 0.65, colBar, famBar);
  F.beam(x, cy + rh, z, x + rw, cy, z, 0.02, d * 0.65, colBar, famBar);
  F.beam(x + rw, cy, z, x, cy - rh, z, 0.02, d * 0.65, colBar, famBar);
  F.beam(x, cy - rh, z, x - rw, cy, z, 0.02, d * 0.65, colBar, famBar);
}

/* Bolted cast-metal pipe flange along 'x' or 'z' centred at (x, y, z) */
function xwFlange(F, x, y, z, axis, R, t, nBolts, colFlange, famFlange, colBolt, famBolt) {
  if (axis === 'x') F.rod(x - t / 2, y, z, x + t / 2, y, z, R, colFlange, famFlange);
  else F.rod(x, y, z - t / 2, x, y, z + t / 2, R, colFlange, famFlange);
  const rb = R * 0.78;
  for (let i = 0; i < nBolts; i++) {
    const a = (i / nBolts) * F.TAU, c = Math.cos(a) * rb, s = Math.sin(a) * rb;
    if (axis === 'x') F.rod(x - t * 0.72, y + s, z + c, x + t * 0.72, y + s, z + c, 0.012, colBolt, famBolt);
    else F.rod(x + c, y + s, z - t * 0.72, x + c, y + s, z + t * 0.72, 0.012, colBolt, famBolt);
  }
}

/* Detailed trapezoidal Xanadu dulcimer (santur/dalsimar) standing at (x, y, z) */
function xwDulcimer(F, x, y, z, scale, colCase, famCase, colSound, colGold, colSilver) {
  const s = scale || 1;
  F.frustum(x, y, z, 0.44 * s, 0.38 * s, 0.075 * s, 0, colCase, famCase, 4);
  F.box(x, y + 0.075 * s, z, 0.78 * s, 0.022 * s, 0.36 * s, 0, colSound, 'wood');
  /* carved rosette sound-holes & chess-piece bridges + 7 courses of silver strings */
  for (const sx of [-0.20 * s, 0.20 * s]) xwDisc(F, x + sx, y + 0.098 * s, z + 0.08 * s, 0.032 * s, 0.012, colGold, 'gold');
  for (let b = 0; b < 5; b++) {
    const bx = x - 0.18 * s + b * 0.09 * s, bz = z - 0.11 * s + (b % 2 ? 0.08 : -0.02) * s;
    F.lathe(bx, y + 0.095 * s, bz, [[0.014 * s, 0], [0.008 * s, 0.022 * s], [0.013 * s, 0.032 * s]], 0, colGold, 'gold', { nu: 10 });
  }
  for (let k = 0; k < 7; k++) {
    const sz = z - 0.13 * s + k * 0.043 * s, half = (0.37 - k * 0.012) * s;
    F.rod(x - half, y + 0.125 * s, sz, x + half, y + 0.125 * s, sz, 0.005, k % 2 ? colGold : colSilver, k % 2 ? 'gold' : 'metal');
    for (const side of [-1, 1]) F.rod(x + side * (half + 0.02 * s), y + 0.06 * s, sz, x + side * (half + 0.02 * s), y + 0.11 * s, sz, 0.006, colGold, 'gold');
  }
}

/* Double-reflexed Tocharian/Mongol horn-sinew composite bow in XY plane around (cx, cy, cz) */
function xwReflexBow(F, cx, cy, cz, halfSpan, archH, strung, colHorn, colSinew, colGrip, colGold, colStr) {
  const pts = [], n = 16;
  for (let i = 0; i <= n; i++) {
    const u = -1 + (2 * i) / n, au = Math.abs(u);
    /* gull-wing reflex: dip at grip, arch through mid-limb, upturned siyaha ears at tips */
    const dy = strung
      ? (0.12 * Math.cos(au * Math.PI * 1.35) + 0.10 * Math.pow(au, 3)) * archH * 2.4
      : (-0.18 * Math.cos(au * Math.PI * 1.15) + 0.24 * Math.pow(au, 2.6)) * archH * 2.4;
    pts.push([cx + u * halfSpan, cy + dy, cz]);
  }
  F.tube(pts, function (t) { const d = Math.abs(2 * t - 1); return 0.020 * (1 - 0.42 * d * d); }, colHorn, 'bone', { seg: 8 });
  /* sinew backing & wrapped red/gold grip + bone siyaha nock plates */
  const gy = cy + (strung ? 0.28 * archH : -0.40 * archH);
  F.rod(cx - 0.045, gy, cz, cx + 0.045, gy, cz, 0.024, colGrip, 'lacquer');
  for (const s of [-1, 1]) {
    const tip = pts[s < 0 ? 0 : n], prev = pts[s < 0 ? 2 : n - 2];
    F.beam(prev[0], prev[1], cz, tip[0] + s * 0.03, tip[1] + (strung ? -0.03 : 0.04), cz, 0.018, 0.022, colGold, 'bone');
  }
  if (strung) {
    const pL = pts[0], pR = pts[n];
    F.rod(pL[0], pL[1] - 0.015, cz, pR[0], pR[1] - 0.015, cz, 0.005, colStr, 'rope');
  }
}

/* ---- 2D Canvas Calligraphic & Decorative Painters for F.decal ---- */
function xwWheel8(g, cx, cy, r, col, lw) {
  g.save();
  g.strokeStyle = col; g.lineWidth = lw || Math.max(1.5, r * 0.11);
  g.beginPath(); g.arc(cx, cy, r, 0, Math.PI * 2); g.stroke();
  g.beginPath(); g.arc(cx, cy, r * 0.28, 0, Math.PI * 2); g.stroke();
  for (let k = 0; k < 8; k++) {
    const a = (k * Math.PI) / 4;
    g.beginPath();
    g.moveTo(cx + Math.cos(a) * r * 0.28, cy + Math.sin(a) * r * 0.28);
    g.lineTo(cx + Math.cos(a) * r * 1.08, cy + Math.sin(a) * r * 1.08);
    g.stroke();
  }
  g.restore();
}

/* Canonical Tocharian Sound-Grid Aksara stroke glyph on 2D canvas (zero Latin characters) */
function xwAksara(g, bx, by, s, idx, col) {
  g.save();
  g.strokeStyle = col; g.fillStyle = col;
  g.lineWidth = Math.max(1.4, s * 0.11); g.lineCap = 'round'; g.lineJoin = 'round';
  const m = idx % 8;
  g.beginPath();
  /* top head-bar + consonant root */
  g.moveTo(bx + s * 0.12, by + s * 0.24); g.lineTo(bx + s * 0.88, by + s * 0.24);
  if (m === 0) {
    g.moveTo(bx + s * 0.52, by + s * 0.16); g.lineTo(bx + s * 0.52, by + s * 0.84);
    g.moveTo(bx + s * 0.16, by + s * 0.52); g.quadraticCurveTo(bx + s * 0.52, by + s * 0.36, bx + s * 0.86, by + s * 0.56);
  } else if (m === 1) {
    g.moveTo(bx + s * 0.18, by + s * 0.84); g.lineTo(bx + s * 0.50, by + s * 0.24); g.lineTo(bx + s * 0.84, by + s * 0.84);
  } else if (m === 2) {
    g.moveTo(bx + s * 0.20, by + s * 0.24); g.lineTo(bx + s * 0.20, by + s * 0.82);
    g.quadraticCurveTo(bx + s * 0.84, by + s * 0.82, bx + s * 0.84, by + s * 0.52);
    g.quadraticCurveTo(bx + s * 0.84, by + s * 0.24, bx + s * 0.20, by + s * 0.24);
  } else if (m === 3) {
    g.moveTo(bx + s * 0.18, by + s * 0.24); g.quadraticCurveTo(bx + s * 0.50, by + s * 0.92, bx + s * 0.84, by + s * 0.24);
    g.moveTo(bx + s * 0.50, by + s * 0.58); g.lineTo(bx + s * 0.50, by + s * 0.86);
  } else if (m === 4) {
    g.moveTo(bx + s * 0.20, by + s * 0.24); g.lineTo(bx + s * 0.20, by + s * 0.68);
    g.quadraticCurveTo(bx + s * 0.50, by + s * 0.90, bx + s * 0.80, by + s * 0.68); g.lineTo(bx + s * 0.80, by + s * 0.24);
  } else if (m === 5) {
    g.moveTo(bx + s * 0.82, by + s * 0.24); g.lineTo(bx + s * 0.24, by + s * 0.24);
    g.lineTo(bx + s * 0.24, by + s * 0.82); g.lineTo(bx + s * 0.82, by + s * 0.82);
    g.moveTo(bx + s * 0.52, by + s * 0.82); g.lineTo(bx + s * 0.52, by + s * 0.48);
  } else if (m === 6) {
    g.moveTo(bx + s * 0.68, by + s * 0.20); g.quadraticCurveTo(bx + s * 0.22, by + s * 0.42, bx + s * 0.52, by + s * 0.58);
    g.quadraticCurveTo(bx + s * 0.80, by + s * 0.72, bx + s * 0.36, by + s * 0.88);
  } else {
    g.moveTo(bx + s * 0.16, by + s * 0.82); g.lineTo(bx + s * 0.48, by + s * 0.24); g.lineTo(bx + s * 0.82, by + s * 0.82);
    g.moveTo(bx + s * 0.28, by + s * 0.58); g.lineTo(bx + s * 0.70, by + s * 0.58);
  }
  /* vowel horn above head-bar */
  if (idx % 2 === 0) {
    g.moveTo(bx + s * 0.44, by + s * 0.22); g.quadraticCurveTo(bx + s * 0.52, by + s * 0.04, bx + s * 0.76, by + s * 0.12);
  } else {
    g.moveTo(bx + s * 0.36, by + s * 0.22); g.lineTo(bx + s * 0.22, by + s * 0.08);
  }
  g.stroke();
  if (idx % 3 === 0) { g.beginPath(); g.arc(bx + s * 0.64, by + s * 0.09, Math.max(1.2, s * 0.05), 0, Math.PI * 2); g.fill(); }
  g.restore();
}

function xwFramePaint(g, w, h, borderCol, trimCol, fieldCol) {
  const b = Math.max(3, Math.round(Math.min(w, h) * 0.08));
  g.fillStyle = borderCol; g.fillRect(0, 0, w, h);
  g.fillStyle = trimCol; g.fillRect(b * 0.55, b * 0.55, w - b * 1.1, h - b * 1.1);
  g.fillStyle = fieldCol; g.fillRect(b * 1.15, b * 1.15, w - b * 2.3, h - b * 2.3);
  return b * 1.25;
}

/* ======================================================================
   The Xanadu sphere's street and yard gaps (openworld/xanadu-sphere/handoffs/09-CONTENT-ASKS.md, 2026-12-05): a market
   stall, a tool rack, a mani wall and a prayer-flag pole for the pilgrim circuit, a grave stele. Script on them is the
   sound-grid aksara (xwAksara), never Latin.
   ====================================================================== */
FURN({
  key: 'xanadu_trade_market_stall', name: 'Awninged market stall', culture: 'xanadu', tier: 'common', type: 'counter', setting: 'outdoor',
  rooms: ['market', 'street', 'yard', 'court', 'square'], anchor: 'floor', clearance: { front: 1.2 }, job: 'trading',
  materials: ['timber', 'cloth', 'reed', 'ceramic', 'metal', 'food'],
  w: 2.4, d: 1.6, h: 2.6, variants: 1,
  build: function (F) {
    /* four turned posts carry a striped saffron and maroon awning sloping to the front; under it a trestle counter with its
       script-painted valance, spice cones and grain in reed baskets, cloth bolts, a brass hand scale; a low back bench of
       celadon jars */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), br = F.col('brass');
    const posts = [[-1.12, -0.72, 2.42], [1.12, -0.72, 2.42], [-1.12, 0.74, 2.12], [1.12, 0.74, 2.12]];
    for (const p of posts) {
      F.lathe(p[0], 0, p[1], [[0.06, 0], [0.05, 0.08], [0.042, 0.3], [0.04, p[2] - 0.12], [0.05, p[2]]], 0, wd, 'wood', { nu: 10 });
    }
    F.beam(-1.12, 2.42, -0.72, 1.12, 2.42, -0.72, 0.07, 0.07, dk, 'wood');
    F.beam(-1.12, 2.12, 0.74, 1.12, 2.12, 0.74, 0.07, 0.07, dk, 'wood');
    /* the awning: six strips edge to edge, a hand above the beams */
    const cols = [F.col('clothSaffron'), F.col('clothMaroon')];
    for (let i = 0; i < 6; i++) {
      const x = -1.0 + i * 0.4;
      F.beam(x, 2.49, -0.78, x, 2.19, 0.78, 0.4, 0.012, cols[i % 2], 'cloth');
    }
    /* the trestle counter: two X trestles, a plank top, the valance */
    for (const sx of [-0.85, 0.85]) {
      F.tube([[sx, 0.025, 0.12], [sx, 0.86, 0.58]], 0.025, dk, 'wood');
      F.tube([[sx, 0.025, 0.58], [sx, 0.86, 0.12]], 0.025, dk, 'wood');
    }
    F.box(0, 0.86, 0.35, 2.2, 0.06, 0.62, 0, wd, 'wood');
    F.box(0, 0.5, 0.67, 2.16, 0.34, 0.012, 0, F.col('clothSaffron'), 'cloth');
    F.decal(0, 0.53, 0.68, 1.6, 0.28, 0, 'xanadu_stall_valance', function (g, W, H) {
      g.fillStyle = F.css(F.col('clothSaffron')); g.fillRect(0, 0, W, H);
      g.fillStyle = F.css(F.col('clothMaroon')); g.fillRect(0, 0, W, H * 0.12); g.fillRect(0, H * 0.88, W, H * 0.12);
      const s = H * 0.62;
      for (let k = 0; k < 7; k++) xwAksara(g, W * 0.06 + k * (W * 0.13), H * 0.18, s, k + 2, F.css(F.col('clothMaroon')));
    }, 'cloth');
    /* goods: three reed baskets with spice cones, two cloth bolts, the scale */
    const spice = [F.col('clothSaffron'), F.col('ember'), F.col('umber')];
    for (let i = 0; i < 3; i++) {
      const x = -0.7 + i * 0.42;
      F.lathe(x, 0.92, 0.3, [[0.1, 0], [0.15, 0.04], [0.17, 0.12], [0.165, 0.14]], 0, F.col('tulReed'), 'reed', { nu: 14 });
      F.frustum(x, 1.03, 0.3, 0.15, 0.02, 0.13, 0, spice[i], 'food', 12);
    }
    F.rod(0.45, 0.99, 0.18, 0.95, 0.99, 0.18, 0.07, F.col('clothTurquoise'), 'cloth');
    F.rod(0.45, 0.99, 0.42, 0.95, 0.99, 0.42, 0.07, F.col('clothJade'), 'cloth');
    F.lathe(0.28, 0.92, 0.5, [[0.05, 0], [0.012, 0.02], [0.012, 0.34], [0.03, 0.36]], 0, br, 'metal', { nu: 8 });
    F.rod(0.14, 1.27, 0.5, 0.42, 1.27, 0.5, 0.008, br, 'metal');
    for (const px of [0.14, 0.42]) {
      F.rod(px, 1.27, 0.5, px, 1.1, 0.5, 0.003, br, 'metal');
      F.lathe(px, 1.08, 0.5, [[0.005, 0], [0.06, 0.012], [0.065, 0.02]], 0, br, 'metal', { nu: 12 });
    }
    /* the back bench and its jars */
    F.box(0, 0, -0.52, 2.1, 0.46, 0.42, 0, dk, 'wood');
    for (let i = 0; i < 4; i++) {
      F.lathe(-0.78 + i * 0.52, 0.46, -0.52, [[0.08, 0], [0.15, 0.1], [0.14, 0.26], [0.07, 0.34], [0.08, 0.38]], 0, F.col('clayCeladon'), 'ceramic', { nu: 14 });
    }
  }
});
/* ---- Erewhon's dressed street (Job C, 2026-12-17; HANDOFF-PACK-LESSONS-2026-12-16.md ideas 31, 32 and M1): pieces a street
   row shows or hides by the hour, the weather and the season (godot/xanadu/xa_furnish.gd STREET_ROWS). None carries goods:
   the goods on a stall are the sim's, drawn by godot/krator/item_catalog.gd */
function xwStallCanopy(cv) {
  return function (F) {
    /* four turned posts in stone feet and a striped awning sloping to the front, raised over a trestle while the market is
       open and taken down at its close; two colourways, each its own key */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), st = F.col('stoneSlate');
    const posts = [[-1.12, -0.72, 2.42], [1.12, -0.72, 2.42], [-1.12, 0.74, 2.12], [1.12, 0.74, 2.12]];
    for (const p of posts) {
      F.box(p[0], 0, p[1], 0.2, 0.12, 0.2, 0, st, 'stone');
      F.lathe(p[0], 0.12, p[1], [[0.05, 0], [0.042, 0.2], [0.04, p[2] - 0.24], [0.05, p[2] - 0.12]], 0, wd, 'wood', { nu: 10 });
    }
    F.beam(-1.12, 2.42, -0.72, 1.12, 2.42, -0.72, 0.07, 0.07, dk, 'wood');
    F.beam(-1.12, 2.12, 0.74, 1.12, 2.12, 0.74, 0.07, 0.07, dk, 'wood');
    for (const sx of [-1.12, 1.12]) F.beam(sx, 2.42, -0.72, sx, 2.12, 0.74, 0.05, 0.05, dk, 'wood');
    const cols = cv ? [F.col('lapis'), F.col('clothIvory')] : [F.col('clothSaffron'), F.col('clothMaroon')];
    for (let i = 0; i < 6; i++) {
      const x = -1.0 + i * 0.4;
      F.beam(x, 2.49, -0.78, x, 2.19, 0.78, 0.4, 0.012, cols[i % 2], 'cloth');
    }
    /* the scalloped front drop */
    for (let i = 0; i < 6; i++) F.box(-1.0 + i * 0.4, 1.99, 0.79, 0.36, 0.2, 0.01, 0, cols[(i + 1) % 2], 'cloth');
  };
}
FURN({
  key: 'xanadu_stall_canopy', name: 'Stall canopy', culture: 'xanadu', tier: 'common', type: 'shelter', setting: 'outdoor',
  rooms: ['market', 'street', 'yard', 'square'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'cloth', 'rope'],
  w: 2.4, d: 1.6, h: 2.5, variants: 1,
  build: xwStallCanopy(0)
});
FURN({
  key: 'xanadu_stall_canopy_lapis', name: 'Stall canopy (lapis and ivory)', culture: 'xanadu', tier: 'common', type: 'shelter', setting: 'outdoor',
  rooms: ['market', 'street', 'yard', 'square'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'cloth', 'rope'],
  w: 2.4, d: 1.6, h: 2.5, variants: 1,
  build: xwStallCanopy(1)
});
FURN({
  key: 'xanadu_goods_cover', name: 'Oilcloth over a stall\'s goods', culture: 'xanadu', tier: 'common', type: 'cover', setting: 'outdoor',
  rooms: ['market', 'street', 'square'], anchor: 'surface', clearance: {},
  materials: ['cloth', 'rope'],
  w: 1.9, d: 0.8, h: 0.42, variants: 1,
  build: function (F) {
    /* a waxed cloth thrown over a trestle's goods when it rains, tucked under at the ends and tied down with two cords */
    const cl = F.col('umber'), dk = F.col('timberRoseDark'), rope = F.col('clothIvory');
    F.box(0, 0.06, 0, 1.78, 0.3, 0.62, 0, cl, 'cloth');
    F.beam(-0.86, 0.36, 0, 0.86, 0.36, 0, 0.5, 0.05, cl, 'cloth');
    for (const s of [-1, 1]) F.beam(s * 0.89, 0.0, 0, s * 0.89, 0.34, 0, 0.6, 0.02, cl, 'cloth');
    for (const s of [-1, 1]) F.box(0, 0.0, s * 0.33, 1.82, 0.3, 0.02, 0, dk, 'cloth');
    for (const x of [-0.5, 0.5]) {
      F.tube([[x, 0.0, -0.36], [x, 0.38, -0.3], [x, 0.4, 0], [x, 0.38, 0.3], [x, 0.0, 0.36]], 0.012, rope, 'rope');
    }
  }
});
FURN({
  key: 'xanadu_lantern_post', name: 'Lantern post', culture: 'xanadu', tier: 'common', type: 'post', setting: 'outdoor',
  rooms: ['street', 'square', 'yard', 'court'], anchor: 'floor', clearance: {},
  materials: ['timber', 'stone', 'metal'],
  w: 0.9, d: 0.34, h: 2.9, variants: 1,
  build: function (F) {
    /* a rosewood post in a stone foot with an iron bracket arm; the lantern is hung on its hook at dusk and taken in at
       dawn (a separate piece, xaset_post_lantern), so nothing glows on the street by day */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), st = F.col('stoneSlate'), ir = F.col('iron'), br = F.col('brass');
    F.box(0, 0, 0, 0.34, 0.22, 0.34, 0, st, 'stone');
    F.lathe(0, 0.22, 0, [[0.09, 0], [0.075, 0.12], [0.065, 2.2], [0.08, 2.5], [0.06, 2.62]], 0, wd, 'wood', { nu: 12 });
    F.lathe(0, 2.84, 0, [[0.07, 0], [0.05, 0.04], [0.0, 0.1]], 0, br, 'metal', { nu: 10 });
    F.tube([[0, 2.62, 0], [0.62, 2.62, 0]], 0.022, ir, 'metal');
    F.tube([[0.06, 2.3, 0], [0.4, 2.6, 0]], 0.016, ir, 'metal');
    F.tube([[0.6, 2.62, 0], [0.6, 2.5, 0]], 0.01, ir, 'metal');
    F.box(0, 2.62, 0, 0.18, 0.06, 0.18, 0, dk, 'wood');
  }
});
function xwShopSign(sv) {
  return function (F) {
    /* a blade sign: an iron arm out from the wall (z 0 at the wall, out along +z), a painted board hung on two rings, the
       trade's emblem over its name in the Xanadu hand on both faces. Eight keys: the emblem is sv % 4 (0 tea, 1 grain, 2 fish,
       3 wares: pots and mats), the board's colour and lettering sv, so two shops of one trade in sight of each other differ */
    const ir = F.col('iron'), wd = F.col('timberRoseDark');
    F.box(0, 0.62, 0.02, 0.06, 0.3, 0.04, 0, ir, 'metal');
    F.tube([[0, 0.86, 0.02], [0, 0.86, 0.98]], 0.016, ir, 'metal');
    F.tube([[0, 0.66, 0.04], [0, 0.85, 0.5]], 0.012, ir, 'metal');
    for (const z of [0.3, 0.84]) F.tube([[0, 0.86, z], [0, 0.74, z]], 0.008, ir, 'metal');
    F.box(0, 0.24, 0.57, 0.05, 0.52, 0.68, 0, wd, 'wood');
    const v = sv % 4, bg = ['clothMaroon', 'clothSaffron', 'clothTurquoise', 'clothJade', 'lapis', 'umber', 'peacock', 'ruby'][sv];
    const paint = function (g, W, H) {
      g.fillStyle = F.css(F.col(bg)); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(F.col('gold')); g.lineWidth = Math.max(2, W * 0.03); g.strokeRect(W * 0.04, H * 0.04, W * 0.92, H * 0.92);
      const ink = F.css(F.col(sv === 1 || sv === 5 ? 'clothMaroon' : 'clothIvory'));
      g.fillStyle = ink; g.strokeStyle = ink; g.lineWidth = Math.max(2, W * 0.035);
      const cx = W * 0.5, cy = H * 0.36, r = H * 0.2;
      g.beginPath();
      if (v === 0) { g.arc(cx, cy, r, 0, Math.PI); g.moveTo(cx - r * 1.1, cy); g.lineTo(cx + r * 1.1, cy); g.moveTo(cx - r * 0.3, cy - r * 0.4); g.quadraticCurveTo(cx - r * 0.1, cy - r, cx + r * 0.2, cy - r * 0.5); }
      else if (v === 1) { for (const a of [-0.5, -0.17, 0.17, 0.5]) { g.moveTo(cx, cy + r); g.lineTo(cx + Math.sin(a) * r * 1.2, cy - r * Math.cos(a)); } g.moveTo(cx - r * 0.5, cy + r * 0.3); g.lineTo(cx + r * 0.5, cy + r * 0.3); }
      else if (v === 2) { g.ellipse(cx - r * 0.15, cy, r * 0.8, r * 0.4, 0, 0, Math.PI * 2); g.moveTo(cx + r * 0.6, cy); g.lineTo(cx + r * 1.1, cy - r * 0.4); g.lineTo(cx + r * 1.1, cy + r * 0.4); g.closePath(); }
      else { g.moveTo(cx - r * 0.5, cy - r); g.lineTo(cx + r * 0.5, cy - r); g.quadraticCurveTo(cx + r * 1.1, cy, cx + r * 0.5, cy + r); g.lineTo(cx - r * 0.5, cy + r); g.quadraticCurveTo(cx - r * 1.1, cy, cx - r * 0.5, cy - r); }
      g.stroke();
      const s = H * 0.24;
      for (let k = 0; k < 3; k++) xwAksara(g, W * 0.14 + k * W * 0.25, H * 0.64, s, sv * 3 + k + 1, ink);
    };
    for (const s of [-1, 1]) F.decal(s * 0.027, 0.26, 0.57, 0.62, 0.46, s * Math.PI / 2, 'xanadu_shop_sign_' + sv, paint, 'wood');
  };
}

FURN({
  key: 'xanadu_shop_sign_0', name: 'Hanging shop sign (tea, first board)', culture: 'xanadu', tier: 'common', type: 'sign', setting: 'outdoor',
  rooms: ['street', 'square', 'market'], anchor: 'wall', clearance: {},
  materials: ['timber', 'metal'],
  w: 0.08, d: 1.0, h: 0.9, variants: 1,
  build: xwShopSign(0)
});
FURN({
  key: 'xanadu_shop_sign_1', name: 'Hanging shop sign (grain, first board)', culture: 'xanadu', tier: 'common', type: 'sign', setting: 'outdoor',
  rooms: ['street', 'square', 'market'], anchor: 'wall', clearance: {},
  materials: ['timber', 'metal'],
  w: 0.08, d: 1.0, h: 0.9, variants: 1,
  build: xwShopSign(1)
});
FURN({
  key: 'xanadu_shop_sign_2', name: 'Hanging shop sign (fish, first board)', culture: 'xanadu', tier: 'common', type: 'sign', setting: 'outdoor',
  rooms: ['street', 'square', 'market'], anchor: 'wall', clearance: {},
  materials: ['timber', 'metal'],
  w: 0.08, d: 1.0, h: 0.9, variants: 1,
  build: xwShopSign(2)
});
FURN({
  key: 'xanadu_shop_sign_3', name: 'Hanging shop sign (wares, first board)', culture: 'xanadu', tier: 'common', type: 'sign', setting: 'outdoor',
  rooms: ['street', 'square', 'market'], anchor: 'wall', clearance: {},
  materials: ['timber', 'metal'],
  w: 0.08, d: 1.0, h: 0.9, variants: 1,
  build: xwShopSign(3)
});
FURN({
  key: 'xanadu_shop_sign_4', name: 'Hanging shop sign (tea, second board)', culture: 'xanadu', tier: 'common', type: 'sign', setting: 'outdoor',
  rooms: ['street', 'square', 'market'], anchor: 'wall', clearance: {},
  materials: ['timber', 'metal'],
  w: 0.08, d: 1.0, h: 0.9, variants: 1,
  build: xwShopSign(4)
});
FURN({
  key: 'xanadu_shop_sign_5', name: 'Hanging shop sign (grain, second board)', culture: 'xanadu', tier: 'common', type: 'sign', setting: 'outdoor',
  rooms: ['street', 'square', 'market'], anchor: 'wall', clearance: {},
  materials: ['timber', 'metal'],
  w: 0.08, d: 1.0, h: 0.9, variants: 1,
  build: xwShopSign(5)
});
FURN({
  key: 'xanadu_shop_sign_6', name: 'Hanging shop sign (fish, second board)', culture: 'xanadu', tier: 'common', type: 'sign', setting: 'outdoor',
  rooms: ['street', 'square', 'market'], anchor: 'wall', clearance: {},
  materials: ['timber', 'metal'],
  w: 0.08, d: 1.0, h: 0.9, variants: 1,
  build: xwShopSign(6)
});
FURN({
  key: 'xanadu_shop_sign_7', name: 'Hanging shop sign (wares, second board)', culture: 'xanadu', tier: 'common', type: 'sign', setting: 'outdoor',
  rooms: ['street', 'square', 'market'], anchor: 'wall', clearance: {},
  materials: ['timber', 'metal'],
  w: 0.08, d: 1.0, h: 0.9, variants: 1,
  build: xwShopSign(7)
});
FURN({
  key: 'xanadu_common_tool_rack', name: 'Rack of field and craft tools', culture: 'xanadu', tier: 'common', type: 'rack', setting: 'both',
  rooms: ['workshop', 'yard', 'store', 'smithy', 'barn', 'farm'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'metal', 'rope', 'reed'],
  w: 1.6, d: 0.4, h: 2.0, variants: 1,
  build: function (F) {
    /* two turned uprights against the wall with three pegged rails; hung on them a hoe, a rake, a scythe, a pitchfork, a
       mallet, an adze and a frame saw; a coil of rope; a reed basket of hand tools on the foot shelf */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), ir = F.col('iron'), lt = F.col('timberRoseLight');
    for (const sx of [-0.74, 0.74]) {
      F.lathe(sx, 0, -0.14, [[0.045, 0], [0.038, 0.1], [0.036, 1.86], [0.046, 1.96]], 0, dk, 'wood', { nu: 10 });
    }
    for (const ry of [0.62, 1.32, 1.82]) F.box(0, ry, -0.17, 1.5, 0.08, 0.04, 0, wd, 'wood');
    F.box(0, 0.16, -0.04, 1.5, 0.04, 0.3, 0, wd, 'wood');
    for (let i = 0; i < 7; i++) {
      const x = -0.6 + i * 0.2;
      F.rod(x, 1.86, -0.16, x, 1.86, -0.04, 0.012, lt, 'wood');
    }
    /* long tools leaning from the top pegs: hoe, rake, pitchfork */
    const shaft = (x, top) => F.rod(x, 0.2, -0.02, x, top, -0.1, 0.018, lt, 'wood');
    shaft(-0.6, 1.86);
    F.box(-0.6, 0.2, 0.0, 0.2, 0.12, 0.012, 0, ir, 'metal');
    shaft(-0.4, 1.86);
    F.box(-0.4, 0.2, 0.0, 0.34, 0.04, 0.03, 0, ir, 'metal');
    for (let t = 0; t < 7; t++) F.rod(-0.55 + t * 0.05, 0.2, 0.0, -0.55 + t * 0.05, 0.12, 0.03, 0.004, ir, 'metal');
    shaft(-0.2, 1.86);
    for (const tx of [-0.25, -0.2, -0.15]) F.tube([[tx, 0.42, 0.0], [tx, 0.24, 0.0], [tx * 1.02, 0.1, 0.03]], 0.006, ir, 'metal');
    /* the scythe on the middle rail: a curved snath, the blade sweeping below */
    F.tube([[0.05, 1.32, -0.12], [0.15, 1.05, -0.08], [0.18, 0.7, -0.06], [0.14, 0.4, -0.06]], 0.016, lt, 'wood');
    F.tube([[0.14, 0.42, -0.05], [0.3, 0.38, -0.04], [0.46, 0.42, -0.04], [0.56, 0.5, -0.05]], 0.012, F.col('fishSilver'), 'metal');
    /* mallet, adze, frame saw on the lower rail */
    F.rod(0.36, 1.3, -0.12, 0.36, 0.98, -0.06, 0.014, lt, 'wood');
    F.cyl(0.36, 0.9, -0.06, 0.05, 0.12, 0, dk, 'wood');
    F.rod(0.52, 1.3, -0.12, 0.52, 1.0, -0.06, 0.012, lt, 'wood');
    F.box(0.52, 0.96, -0.02, 0.04, 0.06, 0.12, 0, ir, 'metal');
    F.box(0.66, 0.66, -0.1, 0.03, 0.56, 0.02, 0, wd, 'wood');
    F.box(0.66, 0.7, -0.06, 0.012, 0.48, 0.05, 0, F.col('fishSilver'), 'metal');
    /* rope coil on the top-right peg, a reed basket below */
    xwRing(F, 0.6, 1.66, -0.08, 0.11, 0.018, XW_X, XW_Y, F.col('clothGoldBand'), 'rope', 18, 6);
    xwRing(F, 0.6, 1.66, -0.06, 0.09, 0.018, XW_X, XW_Y, F.col('clothGoldBand'), 'rope', 18, 6);
    F.lathe(0.3, 0.2, 0.0, [[0.1, 0], [0.16, 0.03], [0.17, 0.16], [0.165, 0.18]], 0, F.col('tulReed'), 'reed', { nu: 14 });
  }
});
FURN({
  key: 'xanadu_common_mani_wall', name: 'Mani wall of carved prayer stones', culture: 'xanadu', tier: 'common', type: 'shrine', setting: 'outdoor',
  rooms: ['street', 'shrine', 'yard', 'court', 'pass', 'square'], anchor: 'floor', clearance: { front: 0.9, back: 0.9 },
  materials: ['stone', 'plaster', 'gold', 'emissive', 'metal'],
  w: 3.2, d: 0.9, h: 1.4, variants: 1,
  build: function (F) {
    /* a dry-stone wall walked round on the pilgrim circuit: courses of rough slate, a lime coping, carved and painted
       mani stones leaning on both faces, a whitewashed stupa finial at each end, a butter-lamp niche at the middle */
    const sl = F.col('stoneSlate'), gr = F.col('granite'), lw = F.col('limeWhite');
    for (let c = 0; c < 3; c++) {
      const off = (c % 2) * 0.22;
      for (let i = 0; i < 6; i++) {
        const x = -1.32 + off + i * 0.52;
        if (x > 1.4) continue;
        F.box(x, c * 0.26, 0, 0.5, 0.25, 0.62 - c * 0.04, 0, c % 2 ? gr : sl, 'stone');
      }
    }
    F.box(0, 0.78, 0, 3.0, 0.08, 0.6, 0, lw, 'plaster');
    for (const sx of [-1.36, 1.36]) {
      F.lathe(sx, 0.86, 0, [[0.2, 0], [0.2, 0.08], [0.14, 0.12], [0.16, 0.26], [0.06, 0.3], [0.04, 0.46], [0.01, 0.52]], 0, lw, 'plaster', { nu: 14 });
      F.lathe(sx, 1.36, 0, [[0.02, 0], [0.03, 0.02], [0.0, 0.06]], 0, F.col('gold'), 'gold', { nu: 10 });
    }
    F.box(0, 0.32, 0.27, 0.36, 0.3, 0.06, 0, F.col('soot'), 'stone');
    F.lathe(0, 0.32, 0.29, [[0.03, 0], [0.05, 0.03], [0.045, 0.05]], 0, F.col('brass'), 'metal', { nu: 10 });
    F.ball(0, 0.4, 0.29, 0.012, F.col('flame'), 'glow');
    /* the mani stones: flat carved slabs leaning against both faces, each its line of script */
    for (const side of [1, -1]) {
      for (let i = 0; i < 5; i++) {
        const x = -1.04 + i * 0.52, z = side * 0.34, rot = side > 0 ? 0 : Math.PI;
        if (side > 0 && i === 2) continue;
        F.box(x, 0.0, z, 0.38, 0.52, 0.05, 0, sl, 'stone');
        F.decal(x, 0.08, z + side * 0.027, 0.32, 0.38, rot, 'xanadu_mani_stone_' + (i % 4), function (g, W, H) {
          g.fillStyle = F.css(F.shade(sl, -0.05)); g.fillRect(0, 0, W, H);
          const s = W * 0.4;
          for (let r = 0; r < 2; r++) {
            for (let k = 0; k < 2; k++) xwAksara(g, W * 0.08 + k * W * 0.44, H * 0.08 + r * H * 0.46, s, i * 3 + r * 2 + k, F.css(r ? F.col('clothSaffron') : lw));
          }
        }, 'stone');
      }
    }
  }
});
FURN({
  key: 'xanadu_common_darchor', name: 'Prayer-flag pole with its lines', culture: 'xanadu', tier: 'common', type: 'banner', setting: 'outdoor',
  rooms: ['street', 'pass', 'shrine', 'yard', 'court', 'square', 'roof'], anchor: 'floor', clearance: { front: 0.6, back: 0.6, left: 0.6, right: 0.6 },
  materials: ['timber', 'stone', 'cloth', 'gold', 'rope', 'plaster'],
  w: 3.0, d: 3.0, h: 5.25, variants: 1,
  build: function (F) {
    /* a turned pole on a stepped whitewashed plinth, a gilt finial, a long saffron banner bound up its top; four lines of
       flags in the five colours run down to stakes in the ground */
    const lw = F.col('limeWhite'), wd = F.col('timberRose');
    F.box(0, 0, 0, 0.9, 0.22, 0.9, 0, lw, 'plaster');
    F.box(0, 0.22, 0, 0.6, 0.2, 0.6, 0, lw, 'plaster');
    F.lathe(0, 0.42, 0, [[0.08, 0], [0.065, 0.2], [0.05, 4.2], [0.04, 4.5]], 0, wd, 'wood', { nu: 10 });
    F.lathe(0, 4.92, 0, [[0.07, 0], [0.09, 0.06], [0.05, 0.16], [0.07, 0.22], [0.0, 0.3]], 0, F.col('gold'), 'gold', { nu: 12 });
    F.box(0, 3.1, 0.06, 0.3, 1.7, 0.01, 0, F.col('clothSaffron'), 'cloth');
    F.decal(0, 3.25, 0.068, 0.24, 1.4, 0, 'xanadu_darchor_banner', function (g, W, H) {
      g.fillStyle = F.css(F.col('clothSaffron')); g.fillRect(0, 0, W, H);
      for (let k = 0; k < 6; k++) xwAksara(g, W * 0.1, H * 0.02 + k * H * 0.16, W * 0.8, k, F.css(F.col('clothMaroon')));
    }, 'cloth');
    const five = [F.col('lapis'), F.col('pearl'), F.col('ruby'), F.col('emerald'), F.col('sulfurYellow')];
    const top = [0, 4.8, 0], R = 1.42;
    for (let l = 0; l < 4; l++) {
      const a = Math.PI / 4 + l * Math.PI / 2, sx = Math.cos(a) * R, sz = Math.sin(a) * R;
      F.rod(top[0], top[1], top[2], sx, 0.3, sz, 0.004, F.col('clothGoldBand'), 'rope');
      F.lathe(sx, 0, sz, [[0.03, 0], [0.025, 0.3], [0.01, 0.34]], 0, F.col('timberRoseDark'), 'wood', { nu: 8 });
      for (let k = 1; k < 10; k++) {
        const t = k / 10, x = sx * t, z = sz * t, y = 4.8 + (0.3 - 4.8) * t;
        F.box(x, y - 0.2, z, 0.16, 0.18, 0.004, -a, five[(k + l) % 5], 'cloth');
      }
    }
  }
});
FURN({
  key: 'xanadu_common_grave_stele', name: 'Grave cairn with its stele', culture: 'xanadu', tier: 'common', type: 'tomb', setting: 'outdoor',
  rooms: ['yard', 'founders', 'street', 'graveyard', 'pass'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'cloth', 'metal', 'emissive', 'ceramic'],
  w: 1.2, d: 1.0, h: 1.5, variants: 2,
  build: function (F) {
    /* a low cairn of field stones over the grave, a slate stele set at its head carved with the wheel and a line of
       script, a white scarf laid over its shoulders, a butter lamp and an offering bowl at its foot */
    const sl = F.col('stoneSlate'), gr = F.col('granite');
    const st = [[-0.3, 0.1, 0.14], [0.05, 0.05, 0.16], [0.32, 0.12, 0.13], [-0.15, -0.2, 0.15], [0.2, -0.18, 0.14], [0, 0.25, 0.12], [-0.05, -0.02, 0.13]];
    for (let i = 0; i < st.length; i++) {
      const s = st[i];
      F.ell(s[0], s[2] * 0.6, s[1] + 0.1, s[2] * 1.2, s[2] * 0.6, s[2], i * 0.7, i % 2 ? gr : sl, 'stone');
    }
    F.box(0, 0, -0.38, 0.6, 1.3, 0.12, 0, sl, 'stone');
    F.box(0, 1.3, -0.38, 0.66, 0.06, 0.16, 0, F.shade(sl, 0.06), 'stone');
    F.lathe(0, 1.36, -0.38, [[0.06, 0], [0.04, 0.05], [0.0, 0.1]], 0, sl, 'stone', { nu: 12 });
    F.decal(0, 0.3, -0.318, 0.5, 0.92, 0, 'xanadu_grave_stele', function (g, W, H) {
      g.fillStyle = F.css(F.shade(sl, -0.04)); g.fillRect(0, 0, W, H);
      xwWheel8(g, W * 0.5, H * 0.2, W * 0.26, F.css(F.col('gold')), 2.4);
      for (let k = 0; k < 4; k++) xwAksara(g, W * 0.2, H * 0.4 + k * H * 0.145, W * 0.6, k + 1, F.css(F.col('limeWhite')));
    }, 'stone');
    F.tube([[-0.36, 0.7, -0.3], [-0.3, 1.32, -0.38], [0, 1.42, -0.38], [0.3, 1.32, -0.38], [0.36, 0.9, -0.3]], 0.03, F.col('pearl'), 'cloth');
    F.lathe(-0.2, 0, 0.36, [[0.04, 0], [0.06, 0.04], [0.055, 0.07]], 0, F.col('brass'), 'metal', { nu: 10 });
    F.ball(-0.2, 0.09, 0.36, 0.012, F.col('flame'), 'glow');
    F.lathe(0.2, 0, 0.36, [[0.05, 0], [0.09, 0.05], [0.1, 0.08]], 0, F.col('clayCeladon'), 'ceramic', { nu: 12 });
  }
});
FURN({
  key: 'xanadu_trade_glyptodont_stall', name: 'Pack-glyptodont stall: partition, manger and hay rack', culture: 'xanadu', tier: 'common',
  type: 'pen', role: 'stall', job: 'herding', setting: 'indoor',
  rooms: ['stable'], anchor: 'wall', clearance: { front: 1.5 },
  materials: ['timber', 'stone', 'thatch', 'glass', 'metal', 'rope'],
  w: 3.4, d: 5.0, h: 2.3, variants: 1,
  build: function (F) {
    /* sized for the Great Caravan's pack glyptodont (3.2 m long, 1.52 m across the shell, 1.65 m to its crown): one boarded
       partition on the stall's left (the next stall's, or the stable's screen, closes its right), stone-shod, on three turned
       posts with an open-barred top over the shell's height; a stone manger and a carved water basin against the wall, a
       slanted hay rack above them, an iron tie ring, the straw bedding, and the beast's name board in aksara on the front post */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), lt = F.col('timberRoseLight'), st = F.col('granite'),
      sd = F.col('stoneSlate'), hay = F.col('hay'), hd = F.col('hayDark'), ir = F.col('iron');
    const px = -1.6, z0 = -2.46, z1 = 1.08, zc = (z0 + z1) / 2, L = z1 - z0;
    F.box(px, 0, zc, 0.14, 0.1, L, 0, sd, 'stone');
    F.box(px, 0.08, zc, 0.08, 1.34, L - 0.1, 0, wd, 'wood');
    for (const z of [z0 + 0.04, zc, z1]) F.lathe(px, 0, z, [[0.075, 0], [0.065, 0.12], [0.058, 1.82], [0.07, 1.9], [0.05, 1.96]], 0, dk, 'wood', { nu: 10 });
    F.box(px, 1.4, zc, 0.12, 0.1, L, 0, dk, 'wood');
    F.box(px, 1.84, zc, 0.1, 0.08, L, 0, dk, 'wood');
    for (let i = 1; i < 12; i++) { const z = z0 + i * L / 12; F.rod(px, 1.5, z, px, 1.84, z, 0.018, lt, 'wood'); }
    /* the manger: a stone trough with its fodder, and the water basin beside it */
    F.box(-0.45, 0, -2.12, 2.2, 0.75, 0.68, 0, st, 'stone');
    F.box(-0.45, 0.66, -2.12, 2.0, 0.1, 0.5, 0, hay, 'thatch');
    F.lathe(1.12, 0, -1.92, [[0.3, 0], [0.34, 0.08], [0.34, 0.6], [0.3, 0.62], [0.26, 0.6]], 0, st, 'stone', { nu: 16 });
    F.cyl(1.12, 0.5, -1.92, 0.27, 0.04, 0, F.col('water'), 'glass');
    /* the hay rack: a slanted frame of bars over the manger, hay in it */
    for (let i = 0; i < 10; i++) { const x = -1.35 + i * 0.2; F.rod(x, 1.2, -2.0, x, 2.06, -2.42, 0.014, dk, 'wood'); }
    F.rod(-1.37, 1.2, -2.0, 0.47, 1.2, -2.0, 0.03, wd, 'wood');
    F.box(-0.45, 2.02, -2.44, 1.9, 0.08, 0.08, 0, wd, 'wood');
    F.ell(-0.45, 1.62, -2.3, 0.88, 0.32, 0.13, 0, hay, 'thatch');
    /* the iron tie ring on its wall plate */
    F.box(0.86, 1.12, -2.47, 0.22, 0.26, 0.04, 0, ir, 'metal');
    xwRing(F, 0.86, 1.18, -2.42, 0.07, 0.014, XW_X, XW_Y, ir, 'metal', 16, 6);
    /* straw bedding, a little heaped at its edges */
    F.box(0, 0, -0.1, 3.16, 0.05, 3.18, 0, hay, 'thatch');
    for (const [x, z] of [[-1.3, 1.1], [1.25, -1.1], [1.3, 0.9]]) F.ell(x, 0.08, z, 0.32, 0.08, 0.36, 0.4, hd, 'thatch');
    /* a brass bell hung from the top rail, and the name board on the front post */
    F.rod(px, 1.84, 0.82, px, 1.66, 0.82, 0.006, ir, 'metal');
    F.lathe(px, 1.52, 0.82, [[0.02, 0.14], [0.045, 0.1], [0.06, 0.02], [0.064, 0]], 0, F.col('brass'), 'metal', { nu: 12 });
    F.box(px + 0.16, 1.48, 1.15, 0.42, 0.3, 0.03, 0, wd, 'wood');
    F.decal(px + 0.16, 1.51, 1.167, 0.36, 0.24, 0, 'xanadu_glyptodont_stall_board', function (g, W, H) {
      g.fillStyle = F.css(F.shade(wd, 0.12)); g.fillRect(0, 0, W, H);
      for (let k = 0; k < 3; k++) xwAksara(g, W * 0.12 + k * W * 0.27, H * 0.22, W * 0.22, k + 5, F.css(F.col('limeWhite')));
    }, 'wood');
  }
});

/* ======================================================================
   Grēt-Āil, the Order of the Azure Dream (settlements/azure-dream FURNITURE.md, 21 pieces; Wave 4).
   ====================================================================== */
FURN({
  key: 'xanadu_common_dream_cot', name: 'Dream cot with tul mat and bolster', culture: 'xanadu', tier: 'common', type: 'bed', setting: 'indoor',
  rooms: ['dream turning', 'dormitory', 'bedroom', 'cells'], anchor: 'floor', clearance: { front: 0.4, left: 0.4, right: 0.4 },
  materials: ['timber', 'reed', 'cloth', 'lacquer', 'gold', 'metal'],
  w: 0.9, d: 2.0, h: 0.56, variants: 2,
  build: function (F) {
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), lt = F.col('timberRoseLight');
    const az = F.col('azureBlue'), dp = F.col('azureDeep'), gd = F.col('gold'), br = F.col('brass');
    /* four sculpted cabriole feet with brass sabots & cloud-scroll corner aprons */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      xwCabLeg(F, sx * 0.39, 0, sz * 0.91, 0.24, sx, sz, 0.036, dk, 'wood', br, 'metal');
    }
    /* molded rosewood bedstead rails with recessed turquoise/azure side panels */
    F.box(0, 0.18, 0, 0.84, 0.09, 1.92, 0, wd, 'wood');
    for (const sx of [-0.425, 0.425]) {
      F.box(sx, 0.19, 0, 0.016, 0.06, 1.72, 0, dk, 'wood');
      for (const z of [-0.52, 0, 0.52]) F.box(sx + (sx > 0 ? 0.008 : -0.008), 0.205, z, 0.012, 0.03, 0.28, 0, az, 'lacquer');
    }
    /* carved cloud-crest headboard (-z) and sound-grid syllable plaque footboard (+z) */
    F.box(0, 0.22, -0.95, 0.86, 0.28, 0.045, 0, dk, 'wood');
    F.box(0, 0.48, -0.95, 0.58, 0.06, 0.05, 0, wd, 'wood');
    xwJaliPanel(F, 0, 0.26, -0.945, 0.72, 0.20, 0.035, 5, 2, dk, 'wood', lt, 'wood');
    F.box(0, 0.20, 0.95, 0.86, 0.21, 0.045, 0, dk, 'wood');
    F.decal(0, 0.23, 0.976, 0.54, 0.15, 0, 'xanadu_w4_cot_plaque_' + F.variant, function (g, w, h) {
      const m = xwFramePaint(g, w, h, F.css(gd), F.css(dk), F.css(dp));
      xwWheel8(g, m + h * 0.34, h * 0.5, h * 0.24, F.css(gd), 2);
      for (let i = 0; i < 4; i++) xwAksara(g, m + h * 0.75 + i * (w - m * 2 - h * 0.8) / 4, h * 0.18, h * 0.62, i + F.variant * 3, F.css(gd));
    }, 'lacquer');
    /* woven tul-reed sleeping mat with bound selvedge & quilted azure dream-blanket */
    F.box(0, 0.27, 0, 0.80, 0.045, 1.84, 0, F.col('tulReed'), 'reed');
    for (let k = -4; k <= 4; k++) F.box(0, 0.312, k * 0.19, 0.78, 0.008, 0.02, 0, F.shade('tulReed', -0.16), 'reed');
    if (F.variant === 1) {
      /* rumpled waking cot: pushed-back azure quilt + waking wrist-cord */
      F.pillow(0, 0.39, 0.20, 0.76, 0.15, 1.30, 0.03, dp, 'cloth', { side: 0.45, puff: 0.62, round: 5 });
      F.pillow(0.02, 0.43, -0.34, 0.72, 0.10, 0.34, -0.05, az, 'cloth', { side: 0.4, puff: 0.55, round: 4 });
      xwRing(F, 0.26, 0.33, -0.56, 0.055, 0.008, XW_X, XW_Z, az, 'cloth', 14, 6);
    } else {
      /* neatly dressed turning cot with folded saffron-piped turn-back sheet & side-draped embroidered runner */
      F.pillow(0, 0.365, 0.18, 0.77, 0.11, 1.38, 0, dp, 'cloth', { side: 0.5, puff: 0.42, round: 6 });
      F.pillow(0, 0.39, -0.44, 0.76, 0.06, 0.26, 0, F.col('silkCream'), 'cloth', { side: 0.4, puff: 0.35, round: 6 });
      F.box(0, 0.415, 0.52, 0.78, 0.014, 0.30, 0, az, 'cloth');
      for (const sx of [-0.395, 0.395]) {
        F.decal(sx, 0.24, 0.52, 0.30, 0.18, sx > 0 ? Math.PI / 2 : -Math.PI / 2, 'xanadu_w4_cot_runner', function (g, w, h) {
          xwFramePaint(g, w, h, F.css(gd), F.css(az), F.css(dp));
          xwWheel8(g, w * 0.5, h * 0.5, h * 0.28, F.css(gd), 1.6);
        }, 'cloth');
      }
    }
    /* gathered silk head-bolster with gilt brocade end-bands & tassels */
    F.bolster(0, 0.425, -0.74, 0.72, 0.105, 0, F.col('silkCream'), 'cloth');
    F.bolster(0, 0.425, -0.74, 0.72, 0.108, 0, gd, 'gold', { from: 0.16, to: 0.24 });
    F.bolster(0, 0.425, -0.74, 0.72, 0.108, 0, gd, 'gold', { from: 0.76, to: 0.84 });
  }
});

FURN({
  key: 'xanadu_common_azure_lamp', name: 'Azure floor lamp in a pierced brass niche', culture: 'xanadu', tier: 'common', type: 'lamp', setting: 'indoor',
  rooms: ['dream nave', 'hall', 'shrine', 'kora'], anchor: 'floor', clearance: {},
  materials: ['stone', 'glass', 'metal', 'gold', 'emissive'],
  w: 0.52, d: 0.52, h: 0.36, variants: 1,
  build: function (F) {
    const st = F.col('stoneSlate'), dk = F.shade(st, -0.22), br = F.col('brass'), gd = F.col('gold');
    /* octagonal carved slate floor-basin with lotus-molded brass rim */
    F.frustum(0, 0, 0, 0.25, 0.23, 0.07, 0, st, 'stone', 8);
    F.frustum(0, 0.07, 0, 0.21, 0.19, 0.04, 0, dk, 'stone', 8);
    F.lathe(0, 0.10, 0, [[0.19, 0], [0.205, 0.025], [0.165, 0.05]], 0, br, 'metal', { nu: 20, lobes: { n: 12, amp: 0.05 } });
    /* fluted cobalt-azure glass lotus globe & inner vigil flame */
    F.lathe(0, 0.13, 0, [[0.11, 0], [0.155, 0.055], [0.145, 0.11], [0.095, 0.145]], 0, F.col('azureGlass'), 'glass', { nu: 20, flute: { n: 12, amp: 0.06, sharp: 2 } });
    F.ball(0, 0.19, 0, 0.048, F.col('flame'), 'glow');
    /* 8-rib pierced brass cage & scalloped lotus-dome baffle cap */
    for (let i = 0; i < 8; i++) {
      const a = (i / 8) * F.TAU, c = Math.cos(a), s = Math.sin(a);
      F.tube([[c * 0.175, 0.135, s * 0.175], [c * 0.185, 0.20, s * 0.185], [c * 0.135, 0.27, s * 0.135]], 0.008, br, 'metal', { seg: 6 });
    }
    xwRing(F, 0, 0.20, 0, 0.182, 0.007, XW_X, XW_Z, gd, 'gold', 20, 6);
    F.lathe(0, 0.265, 0, [[0.15, 0], [0.11, 0.045], [0.035, 0.075], [0.008, 0.092]], 0, gd, 'gold', { nu: 18, lobes: { n: 8, amp: 0.06 } });
    F.lamp(0, 0.22, 0, 0.35, 4);
  }
});

FURN({
  key: 'xanadu_common_keeper_lamp', name: 'Keeper\'s hooded downward lamp', culture: 'xanadu', tier: 'common', type: 'lamp', setting: 'both',
  rooms: ['keepers', 'porlock', 'waking booths', 'long sleep', 'hall'], anchor: 'floor', clearance: {},
  materials: ['timber', 'metal', 'glass', 'gold', 'emissive'],
  w: 0.42, d: 0.42, h: 0.62, variants: 2,
  build: function (F) {
    const br = F.col('brass'), gd = F.col('gold'), dk = F.col('timberRoseDark'), ir = F.col('iron');
    if (F.variant === 1) {
      /* scrolled wrought-iron swan-neck hook post on molded rosewood plinth + suspended hooded vigil lantern */
      F.frustum(0, 0, 0, 0.19, 0.16, 0.055, 0, dk, 'wood', 8);
      F.lathe(-0.11, 0.055, 0, [[0.045, 0], [0.025, 0.05], [0.018, 0.42]], 0, ir, 'metal', { nu: 12 });
      F.tube([[-0.11, 0.47, 0], [-0.09, 0.57, 0], [-0.01, 0.60, 0], [0.05, 0.55, 0], [0.05, 0.49, 0]], 0.012, ir, 'metal', { seg: 8 });
      xwRing(F, 0.05, 0.47, 0, 0.022, 0.005, XW_X, XW_Y, gd, 'gold', 12, 5);
      /* deep parabolic downward-throwing brass cowl + ribbed azure glass skirt */
      F.lathe(0.05, 0.31, 0, [[0.145, 0], [0.13, 0.05], [0.075, 0.11], [0.025, 0.145]], 0, br, 'metal', { nu: 20, double: true });
      F.lathe(0.05, 0.20, 0, [[0.068, 0], [0.088, 0.06], [0.078, 0.12]], 0, F.col('azureGlass'), 'glass', { nu: 16, flute: { n: 10, amp: 0.05 } });
      F.cyl(0.05, 0.185, 0, 0.076, 0.02, 0, gd, 'gold');
      F.ball(0.05, 0.25, 0, 0.032, F.col('flame'), 'glow');
      F.lamp(0.05, 0.22, 0, 0.35, 3.5);
    } else {
      /* turned baluster rosewood table-floor vigil lamp with double-tiered brass cowl & carry bail */
      F.lathe(0, 0, 0, [[0.175, 0], [0.165, 0.03], [0.09, 0.065], [0.032, 0.12], [0.048, 0.17], [0.028, 0.23], [0.105, 0.26]], 0, dk, 'wood', { nu: 20 });
      F.cyl(0, 0.255, 0, 0.112, 0.022, 0, gd, 'gold');
      F.lathe(0, 0.275, 0, [[0.085, 0], [0.105, 0.07], [0.088, 0.15]], 0, F.col('azureGlass'), 'glass', { nu: 18, flute: { n: 12, amp: 0.05 } });
      F.ball(0, 0.34, 0, 0.035, F.col('flame'), 'glow');
      F.lathe(0, 0.40, 0, [[0.185, 0], [0.155, 0.05], [0.085, 0.11], [0.025, 0.15]], 0, br, 'metal', { nu: 22, double: true, lobes: { n: 8, amp: 0.04 } });
      xwArc(F, 0, 0.53, 0, 0.065, 0.008, 0, Math.PI, XW_X, XW_Y, gd, 'gold', 12, 6);
      F.lamp(0, 0.28, 0, 0.35, 3.5);
    }
  }
});

FURN({
  key: 'xanadu_common_censer_stand', name: 'Tripod standing censer for lotus resin', culture: 'xanadu', tier: 'common', type: 'brazier', setting: 'indoor',
  rooms: ['dream nave', 'shrine', 'hall', 'temple'], anchor: 'floor', clearance: { front: 0.3, back: 0.3 },
  materials: ['bronze', 'metal', 'gold', 'stone', 'emissive'],
  w: 0.58, d: 0.58, h: 1.25, variants: 1,
  build: function (F) {
    const bz = F.col('bronzeOld'), br = F.col('brass'), gd = F.col('gold');
    /* triangular slate drip-pad + 3 lion-paw cabriole bronze legs meeting at a dragon-mask collar */
    F.frustum(0, 0, 0, 0.27, 0.25, 0.035, 0, F.col('stoneSlate'), 'stone', 6);
    for (let i = 0; i < 3; i++) {
      const a = (i / 3) * F.TAU + Math.PI / 6, c = Math.cos(a), s = Math.sin(a);
      F.ball(c * 0.23, 0.045, s * 0.23, 0.032, gd, 'gold');
      F.tube([
        [c * 0.23, 0.045, s * 0.23],
        [c * 0.25, 0.18, s * 0.25],
        [c * 0.14, 0.32, s * 0.14],
        [c * 0.05, 0.42, s * 0.05]
      ], function (t) { return 0.022 + 0.01 * t; }, bz, 'bronze', { seg: 8 });
      /* S-scroll stretcher to central ring */
      F.rod(c * 0.19, 0.18, s * 0.19, 0, 0.20, 0, 0.010, br, 'metal');
    }
    xwRing(F, 0, 0.20, 0, 0.07, 0.012, XW_X, XW_Z, gd, 'gold', 16, 6);
    /* turned lotus-knopped bronze stem */
    F.lathe(0, 0.38, 0, [
      [0.065, 0], [0.036, 0.08], [0.072, 0.16], [0.032, 0.24],
      [0.068, 0.32], [0.038, 0.40], [0.11, 0.46]
    ], 0, bz, 'bronze', { nu: 20 });
    F.cyl(0, 0.53, 0, 0.076, 0.03, 0, gd, 'gold');
    /* lobed lotus-petal censer bowl + glowing resin charcoal bed + pierced dome lid & S-ear handles */
    F.lathe(0, 0.82, 0, [[0.09, 0], [0.20, 0.08], [0.22, 0.16], [0.18, 0.19]], 0, bz, 'bronze', { nu: 24, lobes: { n: 12, amp: 0.06 } });
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.19, 0.90, 0], [sx * 0.26, 0.96, 0], [sx * 0.24, 1.03, 0], [sx * 0.17, 0.99, 0]], 0.012, gd, 'gold', { seg: 7 });
      xwRing(F, sx * 0.24, 0.88, 0, 0.028, 0.006, XW_Y, XW_Z, gd, 'gold', 12, 5);
    }
    F.cyl(0, 0.99, 0, 0.165, 0.028, 0, F.col('ember'), 'glow');
    F.lathe(0, 1.01, 0, [[0.185, 0], [0.17, 0.07], [0.10, 0.14], [0.035, 0.18], [0.05, 0.21], [0.008, 0.238]], 0, gd, 'gold', { nu: 20, flute: { n: 12, amp: 0.05 } });
    F.lamp(0, 1.02, 0, 0.30, 3.5);
  }
});

FURN({
  key: 'xanadu_common_turning_screen', name: 'Painted turning screen with sound-grid plaque', culture: 'xanadu', tier: 'common', type: 'screen', setting: 'indoor',
  rooms: ['dream turning', 'hall', 'dormitory'], anchor: 'floor', clearance: { front: 0.3, back: 0.3 },
  materials: ['timber', 'lacquer', 'gold', 'cloth', 'metal'],
  w: 1.8, d: 0.38, h: 1.22, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), az = F.col('azureBlue'), dp = F.col('azureDeep'), gd = F.col('gold');
    /* carved shoe-feet with brass scroll brackets & turned finial stiles */
    for (const sx of [-0.80, 0.80]) {
      F.box(sx, 0, 0, 0.10, 0.055, 0.36, 0, dk, 'wood');
      for (const sz of [-1, 1]) F.beam(sx, 0.055, sz * 0.15, sx, 0.24, sz * 0.04, 0.055, 0.045, wd, 'wood');
      F.box(sx, 0.055, 0, 0.075, 1.08, 0.075, 0, dk, 'wood');
      F.lathe(sx, 1.135, 0, [[0.045, 0], [0.03, 0.04], [0.042, 0.065], [0.01, 0.085]], 0, gd, 'gold', { nu: 12 });
    }
    /* lower carved dado apron + upper & middle lacquer rails + jali side transoms */
    F.box(0, 0.10, 0, 1.54, 0.06, 0.065, 0, dk, 'wood');
    F.box(0, 0.28, 0, 1.54, 0.05, 0.065, 0, dk, 'wood');
    F.box(0, 1.11, 0, 1.72, 0.065, 0.09, 0, dp, 'lacquer');
    F.box(0, 1.175, 0, 1.76, 0.035, 0.11, 0, gd, 'gold');
    xwJaliPanel(F, 0, 0.15, 0, 1.52, 0.13, 0.045, 9, 2, dk, 'wood', gd, 'gold');
    /* recessed tripartite painted silk & lacquer dream-wave panels + central 3x3 Tocharian sound-grid medallion */
    F.box(0, 0.33, 0, 1.52, 0.78, 0.035, 0, az, 'lacquer');
    for (const sx of [-0.46, 0.46]) F.box(sx, 0.33, 0, 0.045, 0.78, 0.055, 0, dk, 'wood');
    for (const sz of [-0.022, 0.022]) {
      const ry = sz > 0 ? 0 : Math.PI;
      F.decal(0, 0.35, sz, 0.86, 0.74, ry, 'xanadu_w4_turning_grid', function (g, w, h) {
        const m = xwFramePaint(g, w, h, F.css(gd), F.css(az), F.css(dp));
        g.strokeStyle = F.css(gd); g.lineWidth = 2;
        const gx0 = w * 0.20, gy0 = h * 0.14, gw = w * 0.60, gh = h * 0.72;
        g.strokeRect(gx0, gy0, gw, gh);
        for (let i = 1; i < 3; i++) {
          g.beginPath(); g.moveTo(gx0 + (i / 3) * gw, gy0); g.lineTo(gx0 + (i / 3) * gw, gy0 + gh); g.stroke();
          g.beginPath(); g.moveTo(gx0, gy0 + (i / 3) * gh); g.lineTo(gx0 + gw, gy0 + (i / 3) * gh); g.stroke();
        }
        for (let r = 0; r < 3; r++) for (let c = 0; c < 3; c++) {
          xwAksara(g, gx0 + (c + 0.12) * (gw / 3), gy0 + (r + 0.10) * (gh / 3), Math.min(gw, gh) * 0.25, r * 3 + c, F.css(gd));
        }
      }, 'cloth');
      for (const sx of [-0.61, 0.61]) {
        F.decal(sx, 0.35, sz, 0.26, 0.74, ry, 'xanadu_w4_turning_wing', function (g, w, h) {
          xwFramePaint(g, w, h, F.css(gd), F.css(dp), F.css(az));
          xwWheel8(g, w * 0.5, h * 0.28, w * 0.28, F.css(gd), 1.8);
          xwWheel8(g, w * 0.5, h * 0.72, w * 0.28, F.css(gd), 1.8);
        }, 'cloth');
      }
    }
  }
});

FURN({
  key: 'xanadu_common_tablet_rack', name: 'Rack of wax sleep-tablets and styluses', culture: 'xanadu', tier: 'common', type: 'shelf', setting: 'indoor',
  rooms: ['keepers', 'waking booths', 'study', 'scriptorium'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'lacquer', 'bone', 'metal', 'gold', 'cloth'],
  w: 1.2, d: 0.42, h: 1.55, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), lt = F.col('timberRoseLight');
    const az = F.col('azureBlue'), gd = F.col('gold'), br = F.col('brass');
    /* framed rosewood case flush against z = -0.21 with scalloped crest & carved base apron */
    F.box(0, 0, -0.18, 1.18, 1.48, 0.05, 0, dk, 'wood');
    F.box(0, 0, 0, 1.20, 0.10, 0.40, 0, dk, 'wood');
    for (const sx of [-0.57, 0.57]) {
      F.box(sx, 0.10, -0.01, 0.055, 1.36, 0.38, 0, dk, 'wood');
      F.box(sx, 0.12, 0.185, 0.04, 1.32, 0.015, 0, wd, 'wood');
    }
    F.box(0, 1.46, 0, 1.20, 0.06, 0.42, 0, az, 'lacquer');
    F.box(0, 1.52, -0.04, 0.86, 0.03, 0.30, 0, gd, 'gold');
    /* three pigeonholed tiers of framed diptych wax sleep-tablets with blue/maroon wax beds + top shelf of stylus cups & wax cakes */
    for (let s = 0; s < 3; s++) {
      const y = 0.10 + s * 0.38;
      if (s > 0) F.box(0, y, -0.01, 1.08, 0.035, 0.36, 0, wd, 'wood');
      /* vertical pigeonhole dividers + brass index strip */
      F.box(0, y + 0.01, 0.175, 1.08, 0.022, 0.012, 0, br, 'metal');
      for (let d = -2; d <= 2; d++) F.box(d * 0.21, y + 0.035, -0.02, 0.02, 0.34, 0.32, 0, dk, 'wood');
      for (let i = 0; i < 8; i++) {
        const x = -0.46 + i * 0.13 + ((i % 2) * 0.015), tilt = (i % 3 - 1) * 0.05;
        F.box(x, y + 0.04, 0.0, 0.032, 0.28, 0.25, tilt, lt, 'wood');
        F.box(x + 0.017, y + 0.065, 0.0, 0.012, 0.23, 0.20, tilt, i % 3 === 0 ? F.col('clothMaroon') : az, 'lacquer');
      }
    }
    /* top shelf (y = 1.24): turned brass & bone stylus pots, smoothing spatulas, wax warming lamp & stacked beeswax cakes */
    const yt = 1.22;
    F.box(0, yt, -0.01, 1.08, 0.035, 0.36, 0, wd, 'wood');
    for (const cx of [-0.36, 0.36]) {
      F.lathe(cx, yt + 0.035, 0.04, [[0.048, 0], [0.058, 0.06], [0.044, 0.13], [0.052, 0.15]], 0, cx < 0 ? br : F.col('pearl'), cx < 0 ? 'metal' : 'bone', { nu: 16 });
      for (let k = 0; k < 5; k++) {
        const a = (k / 5) * F.TAU;
        F.rod(cx + Math.cos(a) * 0.015, yt + 0.08, 0.04 + Math.sin(a) * 0.015, cx + Math.cos(a) * 0.038, yt + 0.22, 0.04 + Math.sin(a) * 0.038, 0.006, k % 2 ? F.col('pearl') : br, k % 2 ? 'bone' : 'metal');
      }
    }
    /* open hinged diptych wax tablet displayed on central lectern easel */
    for (const sx of [-0.09, 0.09]) {
      F.box(sx, yt + 0.04, 0.02, 0.17, 0.18, 0.022, sx > 0 ? -0.18 : 0.18, lt, 'wood');
      F.decal(sx, yt + 0.055, 0.035, 0.14, 0.15, sx > 0 ? -0.18 : 0.18, 'xanadu_w4_wax_tab', function (g, w, h) {
        g.fillStyle = F.css(F.col('azureDeep')); g.fillRect(0, 0, w, h);
        for (let r = 0; r < 3; r++) xwAksara(g, w * 0.18, h * (0.08 + r * 0.29), h * 0.26, r + 2, F.css(F.col('silkCream')));
      }, 'lacquer');
    }
  }
});

FURN({
  key: 'xanadu_common_waking_booth', name: 'Waking booth with lattice screen and scribe desk', culture: 'xanadu', tier: 'common', type: 'desk', setting: 'indoor',
  rooms: ['waking booths', 'study', 'scriptorium'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'lacquer', 'cloth', 'stone', 'ceramic', 'gold', 'metal'],
  w: 1.9, d: 1.6, h: 1.65, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), lt = F.col('timberRoseLight');
    const az = F.col('azureBlue'), dp = F.col('azureDeep'), gd = F.col('gold'), br = F.col('brass');
    /* 3-sided panelled rosewood booth enclosure with upper jali transom friezes & brass corner brackets */
    F.box(0, 0, -0.76, 1.88, 0.96, 0.055, 0, dk, 'wood');
    xwJaliPanel(F, 0, 0.96, -0.76, 1.88, 0.62, 0.055, 10, 3, dk, 'wood', lt, 'wood');
    F.box(0, 1.58, -0.76, 1.90, 0.07, 0.08, 0, az, 'lacquer');
    for (const s of [-1, 1]) {
      F.box(s * 0.91, 0, -0.02, 0.055, 0.96, 1.48, 0, dk, 'wood');
      xwAt(F, s * 0.91, -0.02, Math.PI / 2, function () {
        xwJaliPanel(F, 0, 0.96, 0, 1.48, 0.62, 0.055, 8, 3, dk, 'wood', lt, 'wood');
      });
      F.box(s * 0.91, 1.58, -0.02, 0.08, 0.07, 1.52, 0, az, 'lacquer');
    }
    /* central whisper-grille partition dividing the dreamer (-x) and recording scribe (+x) */
    F.box(0, 0, 0.02, 0.05, 0.68, 1.38, 0, dp, 'lacquer');
    xwAt(F, 0, 0.02, Math.PI / 2, function () {
      xwJaliPanel(F, 0, 0.68, 0, 1.38, 0.78, 0.048, 9, 4, az, 'lacquer', gd, 'gold');
    });
    F.box(0, 1.46, 0.02, 0.07, 0.06, 1.40, 0, gd, 'gold');
    /* knotted azure rug, plush saffron kneeling cushion, back bolster & silver waking cup */
    F.box(-0.46, 0, 0.04, 0.76, 0.022, 1.26, 0, dp, 'cloth');
    F.box(-0.46, 0.023, 0.04, 0.66, 0.010, 1.12, 0, az, 'cloth');
    F.pillow(-0.46, 0.11, -0.18, 0.60, 0.16, 0.58, 0, F.col('clothSaffron'), 'cloth', { side: 0.45, puff: 0.62, round: 4 });
    F.bolster(-0.46, 0.22, -0.44, 0.54, 0.085, 0, F.col('clothMaroon'), 'cloth');
    /* Scribe's half (+x): cabriole low writing table, maroon cushion, carved slate inkstone, brush rack, ledger & blue wrist-thread spool */
    for (const dx of [-0.30, 0.30]) for (const dz of [-0.38, 0.38]) {
      xwCabLeg(F, 0.46 + dx, 0, -0.10 + dz, 0.38, dx > 0 ? 1 : -1, dz > 0 ? 1 : -1, 0.028, dk, 'wood', br, 'metal');
    }
    F.box(0.46, 0.38, -0.10, 0.70, 0.05, 0.88, 0, wd, 'wood');
    F.pillow(0.46, 0.095, 0.54, 0.52, 0.15, 0.46, 0, F.col('clothMaroon'), 'cloth', { side: 0.45, puff: 0.58, round: 4 });
    /* open dream-register folio + inkstone, celadon water-dropper & wooden spool of blue thread */
    F.box(0.50, 0.43, 0.08, 0.34, 0.022, 0.42, 0.04, F.col('paper'), 'cloth');
    F.box(0.50, 0.453, 0.08, 0.28, 0.008, 0.36, 0.04, az, 'cloth');
    F.box(0.32, 0.43, -0.28, 0.18, 0.028, 0.24, 0, F.col('stoneSlate'), 'stone');
    F.ell(0.32, 0.46, -0.26, 0.055, 0.008, 0.075, 0, F.col('ink'), 'stone');
    F.lathe(0.62, 0.43, -0.32, [[0.032, 0], [0.052, 0.045], [0.022, 0.095], [0.030, 0.11]], 0, F.col('clayCeladon'), 'ceramic', { nu: 16 });
    F.lathe(0.24, 0.43, 0.18, [[0.048, 0], [0.034, 0.02], [0.034, 0.09], [0.048, 0.11]], 0, lt, 'wood', { nu: 16 });
    F.cyl(0.24, 0.45, 0.18, 0.044, 0.07, 0, az, 'cloth');
  }
});

FURN({
  key: 'xanadu_common_register_press', name: 'Register press of bound dream books', culture: 'xanadu', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['register', 'archive', 'library', 'study'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'lacquer', 'cloth', 'metal', 'gold'],
  w: 1.5, d: 0.58, h: 2.15, variants: 2,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), az = F.col('azureBlue'), dp = F.col('azureDeep');
    const gd = F.col('gold'), br = F.col('brass');
    /* bracketed plinth & molded archive press carcass flush to back wall + stepped cornice */
    for (const sx of [-0.66, 0.66]) F.box(sx, 0, 0, 0.16, 0.12, 0.54, 0, dk, 'wood');
    F.box(0, 0.04, 0, 1.46, 0.08, 0.52, 0, wd, 'wood');
    F.box(0, 0.12, -0.26, 1.46, 1.88, 0.04, 0, dk, 'wood');
    for (const sx of [-0.71, 0.71]) F.box(sx, 0.12, -0.01, 0.05, 1.88, 0.52, 0, dk, 'wood');
    F.box(0, 1.98, 0, 1.48, 0.08, 0.55, 0, dp, 'lacquer');
    F.box(0, 2.06, 0.01, 1.50, 0.06, 0.57, 0, az, 'lacquer');
    F.box(0, 2.12, 0.01, 1.44, 0.03, 0.54, 0, gd, 'gold');

    const drawDoor = function (dx, ryDoor) {
      xwAt(F, dx, 0.24, ryDoor, function () {
        F.box(0, 0.15, 0, 0.67, 1.80, 0.035, 0, az, 'lacquer');
        F.box(0, 0.19, 0.008, 0.57, 1.72, 0.025, 0, dp, 'lacquer');
        /* brass strap hinges & three gilt-framed year-range index cartouches */
        for (const hy of [0.32, 1.05, 1.78]) F.box(dx < 0 ? -0.28 : 0.28, hy, 0.022, 0.11, 0.035, 0.012, 0, br, 'metal');
        for (let r = 0; r < 3; r++) {
          F.decal(0, 0.36 + r * 0.52, 0.024, 0.44, 0.28, 0, 'xanadu_w4_reg_cart_' + r, function (g, w, h) {
            const m = xwFramePaint(g, w, h, F.css(gd), F.css(az), F.css(F.col('paper')));
            xwWheel8(g, m + h * 0.35, h * 0.5, h * 0.26, F.css(F.col('lacquerRed')), 2);
            for (let k = 0; k < 3; k++) xwAksara(g, m + h * 0.72 + k * (w - m * 2 - h * 0.75) / 3, h * 0.20, h * 0.56, r * 3 + k, F.css(F.col('ink')));
          }, 'cloth');
        }
      });
    };

    if (F.variant === 1) {
      drawDoor(-0.35, 0);
      /* right bay open: 4 shelves packed with silk-bound year-volumes & hanging bone index tags */
      F.box(0, 0.14, -0.01, 0.04, 1.84, 0.48, 0, dk, 'wood');
      for (let s = 0; s < 4; s++) {
        const y = 0.16 + s * 0.45;
        F.box(0.35, y, -0.02, 0.66, 0.035, 0.46, 0, wd, 'wood');
        for (let b = 0; b < 8; b++) {
          const bx = 0.06 + b * 0.078, bh = 0.33 + ((b + s) % 3) * 0.025;
          const bcol = F.col((b + s) % 3 === 0 ? 'clothSaffron' : (b % 2 ? 'azureDeep' : 'clothMaroon'));
          F.box(bx, y + 0.035, 0.01, 0.064, bh, 0.34, 0, bcol, 'cloth');
          F.box(bx, y + 0.035 + bh * 0.72, 0.182, 0.056, 0.035, 0.008, 0, gd, 'gold');
        }
      }
      /* right door swung slightly ajar within envelope */
      xwAt(F, 0.68, 0.24, 0, function () {
        F.box(-0.18, 0.15, 0.02, 0.38, 1.80, 0.032, -0.18, az, 'lacquer');
      });
    } else {
      drawDoor(-0.35, 0);
      drawDoor(0.35, 0);
      /* central pierced circular brass Chinese-style escutcheon lockplate & drop pin */
      xwDisc(F, 0, 1.05, 0.268, 0.11, 0.016, br, 'metal');
      F.rod(-0.08, 1.05, 0.28, 0.08, 1.05, 0.28, 0.010, gd, 'gold');
    }
  }
});

FURN({
  key: 'xanadu_common_robe_rack', name: 'Pegged rack of blue sleeping robes', culture: 'xanadu', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['robing', 'wardrobe', 'dormitory', 'bath'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'lacquer', 'cloth', 'reed', 'gold'],
  w: 1.6, d: 0.46, h: 1.85, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), lt = F.col('timberRoseLight');
    const az = F.col('azureBlue'), dp = F.col('azureDeep'), gd = F.col('gold');
    /* paneled wainscot backboard at z = -0.20 + top shelf with carved cloud corbels + slatted slipper bench below */
    F.box(0, 0, -0.20, 1.58, 1.82, 0.045, 0, dk, 'wood');
    for (let p = 0; p < 4; p++) F.box(-0.57 + p * 0.38, 0.36, -0.172, 0.32, 1.24, 0.018, 0, wd, 'wood');
    F.box(0, 1.66, -0.02, 1.60, 0.055, 0.38, 0, wd, 'wood');
    F.box(0, 1.715, -0.15, 1.60, 0.12, 0.12, 0, az, 'lacquer');
    for (const sx of [-0.72, 0, 0.72]) F.beam(sx, 1.48, -0.16, sx, 1.66, 0.12, 0.05, 0.045, dk, 'wood');
    /* folded fresh linen stacks on top shelf */
    for (const sx of [-0.46, 0.46]) {
      F.pillow(sx, 1.75, -0.02, 0.38, 0.07, 0.26, 0, F.col('silkCream'), 'cloth', { side: 0.5, puff: 0.3 });
      F.pillow(sx, 1.81, -0.02, 0.36, 0.06, 0.24, 0, az, 'cloth', { side: 0.5, puff: 0.3 });
    }
    /* slatted shoe rack at y = 0.14 with pairs of woven tul-reed sleeping sandals */
    for (const sx of [-0.74, 0.74]) F.box(sx, 0, 0.01, 0.055, 0.24, 0.40, 0, dk, 'wood');
    for (let sl = 0; sl < 4; sl++) F.rod(-0.74, 0.14, -0.12 + sl * 0.09, 0.74, 0.14, -0.12 + sl * 0.09, 0.014, wd, 'wood');
    /* 5 draped azure sleeping robes with crossed silk collars, wide sleeves & hanging sashes */
    for (let i = 0; i < 5; i++) {
      const x = -0.58 + i * 0.29, col = i % 2 ? az : dp;
      F.lathe(x, 1.56, -0.16, [[0.026, 0], [0.016, 0.06], [0.028, 0.11]], 0, lt, 'wood', { nu: 10 });
      F.rod(x, 1.56, -0.17, x, 1.58, 0.04, 0.016, lt, 'wood');
      /* sculpted flared robe body + overlapping V-collar + wide sleeves + gold-knotted waist sash */
      F.lathe(x, 0.38, -0.02, [[0.125, 0], [0.115, 0.45], [0.095, 0.92], [0.105, 1.12], [0.055, 1.18]], 0, col, 'cloth', { nu: 16, flute: { n: 7, amp: 0.09 } });
      for (const s of [-1, 1]) F.beam(x + s * 0.07, 1.52, 0.04, x + s * 0.135, 1.16, 0.02, 0.065, 0.08, col, 'cloth');
      F.beam(x - 0.04, 1.55, 0.05, x + 0.03, 1.38, 0.065, 0.035, 0.02, F.col('silkCream'), 'cloth');
      F.beam(x + 0.04, 1.55, 0.05, x - 0.02, 1.38, 0.068, 0.035, 0.02, F.col('silkCream'), 'cloth');
      F.cyl(x, 1.02, -0.02, 0.104, 0.045, 0, gd, 'gold');
      /* pair of woven reed sandals below each robe */
      for (const dx of [-0.048, 0.048]) {
        F.ell(x + dx, 0.165, 0.04, 0.038, 0.016, 0.105, dx * 0.5, F.col('tulReed'), 'reed');
        xwArc(F, x + dx, 0.175, 0.02, 0.036, 0.007, 0, Math.PI, XW_X, XW_Y, az, 'cloth', 8, 5);
      }
    }
  }
});

FURN({
  key: 'xanadu_common_cup_table', name: 'Dream-cup table with silver jug, honey, milk and lotus bowl', culture: 'xanadu', tier: 'common', type: 'table', setting: 'indoor', surface: false,
  rooms: ['cup house', 'fast hall', 'refectory', 'shrine'], anchor: 'floor', clearance: { front: 0.9, back: 0.6 },
  materials: ['timber', 'cloth', 'metal', 'ceramic', 'glass', 'lacquer', 'gold'],
  w: 2.0, d: 0.95, h: 1.15, variants: 1,
  build: function (F) {
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), gd = F.col('gold'), br = F.col('brass');
    /* Mughal-Yuan altar-table on 4 cabriole legs with pierced jali waist-apron & stretchers */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      xwCabLeg(F, sx * 0.88, 0, sz * 0.37, 0.78, sx, sz, 0.045, dk, 'wood', br, 'metal');
    }
    for (const sx of [-0.88, 0.88]) F.rod(sx, 0.22, -0.36, sx, 0.22, 0.36, 0.020, dk, 'wood');
    F.rod(-0.88, 0.22, 0, 0.88, 0.22, 0, 0.020, dk, 'wood');
    xwJaliPanel(F, 0, 0.64, 0.38, 1.70, 0.14, 0.035, 10, 2, dk, 'wood', gd, 'gold');
    xwJaliPanel(F, 0, 0.64, -0.38, 1.70, 0.14, 0.035, 10, 2, dk, 'wood', gd, 'gold');
    F.box(0, 0.78, 0, 1.98, 0.065, 0.92, 0, wd, 'wood');
    /* embroidered azure & gold table runner hanging over ends */
    F.box(0, 0.846, 0, 1.88, 0.014, 0.46, 0, F.col('azureBlue'), 'cloth');
    for (const sx of [-0.95, 0.95]) {
      F.decal(sx, 0.56, 0, 0.46, 0.28, sx > 0 ? Math.PI / 2 : -Math.PI / 2, 'xanadu_w4_cuprunner', function (g, w, h) {
        xwFramePaint(g, w, h, F.css(gd), F.css(F.col('lacquerRed')), F.css(F.col('azureBlue')));
        xwWheel8(g, w * 0.5, h * 0.5, h * 0.30, F.css(gd), 2);
      }, 'cloth');
    }
    /* 1. Fluted silver Persian-profile dream-ewer with curved spout & S-handle (-0.78) */
    F.lathe(-0.78, 0.86, -0.06, [
      [0.065, 0], [0.045, 0.03], [0.115, 0.11], [0.095, 0.19], [0.038, 0.24], [0.058, 0.28]
    ], 0, F.col('ancientWhite'), 'metal', { nu: 20, flute: { n: 14, amp: 0.04 } });
    F.dome(-0.78, 1.14, -0.06, 0.048, 0.035, 0, gd, 'gold');
    F.tube([[-0.69, 0.98, -0.06], [-0.61, 1.07, -0.06], [-0.58, 1.12, -0.06]], 0.011, F.col('ancientWhite'), 'metal', { seg: 7 });
    F.tube([[-0.85, 1.10, -0.06], [-0.91, 1.03, -0.06], [-0.87, 0.94, -0.06]], 0.010, gd, 'gold', { seg: 7 });
    /* 2. Glazed amber honey-baluster jar with red silk cloth tie & wooden dipper (-0.42) */
    F.lathe(-0.42, 0.86, -0.08, [[0.075, 0], [0.115, 0.09], [0.105, 0.17], [0.068, 0.21], [0.082, 0.23]], 0, F.col('honeyGold'), 'ceramic', { nu: 18 });
    F.dome(-0.42, 1.08, -0.08, 0.088, 0.04, 0, F.col('lacquerRed'), 'cloth');
    /* 3. Brass-hooped rosewood milk pail with creamy meniscus & silver ladle (-0.12) */
    F.lathe(-0.12, 0.86, -0.08, [[0.105, 0], [0.125, 0.18], [0.120, 0.22]], 0, F.col('timberRoseLight'), 'wood', { nu: 18, double: true });
    for (const hy of [0.90, 1.02]) F.cyl(-0.12, hy, -0.08, 0.124, 0.02, 0, br, 'metal');
    F.cyl(-0.12, 1.04, -0.08, 0.112, 0.016, 0, F.col('milkCream'), 'glass');
    F.rod(-0.09, 1.04, -0.08, 0.0, 1.14, 0.02, 0.008, F.col('ancientWhite'), 'metal');
    /* 4. Lobed celadon lotus-petal steeping bowl floating lotus blossoms (0.24, set back from the cup tray: it overlapped it) */
    F.lathe(0.24, 0.86, -0.12, [[0.09, 0], [0.18, 0.06], [0.20, 0.13]], 0, F.col('clayCeladon'), 'ceramic', { nu: 22, double: true, lobes: { n: 12, amp: 0.06 } });
    F.cyl(0.24, 0.96, -0.12, 0.175, 0.015, 0, F.col('azureGlass'), 'glass');
    for (const [lx, lz] of [[0.20, -0.14], [0.29, -0.09]]) F.dome(lx, 0.975, lz, 0.032, 0.022, 0, F.col('silkRose'), 'cloth');
    /* 5. Galleried red-lacquer tray holding 8 turned lapis-glazed sacrament cups (0.68) */
    F.box(0.68, 0.86, 0.20, 0.54, 0.022, 0.36, 0, F.col('lacquerRed'), 'lacquer');
    for (const sz of [-0.17, 0.17]) F.box(0.68, 0.88, 0.20 + sz, 0.54, 0.024, 0.02, 0, gd, 'gold');
    for (let r = 0; r < 2; r++) for (let c = 0; c < 4; c++) {
      const cx = 0.49 + c * 0.125, cz = 0.12 + r * 0.16;
      F.lathe(cx, 0.882, cz, [[0.022, 0], [0.038, 0.035], [0.042, 0.062]], 0, F.col('lapis'), 'ceramic', { nu: 14, double: true });
      F.cyl(cx, 0.935, cz, 0.036, 0.008, 0, F.col('milkCream'), 'glass');
    }
  }
});

FURN({
  key: 'xanadu_common_wave_wheel', name: 'Wave-turned prayer wheel on a mole post', culture: 'xanadu', tier: 'common', type: 'shrine', setting: 'outdoor',
  rooms: ['wave shrine', 'quay', 'jetty'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'timber', 'bronze', 'gold', 'lacquer', 'metal', 'cloth'],
  w: 1.55, d: 1.4, h: 2.7, variants: 1,
  build: function (F) {
    const st = F.col('granite'), dk = F.col('timberRoseDark'), wd = F.col('timberRose');
    const bz = F.col('bronzeOld'), gd = F.col('gold'), lq = F.col('lacquerRed');
    /* stepped granite mole-head pier block with iron mooring ring */
    F.box(-0.24, 0, 0, 1.00, 0.22, 1.24, 0, st, 'stone');
    F.box(-0.24, 0.22, 0, 0.86, 0.16, 1.08, 0, F.shade(st, -0.08), 'stone');
    xwRing(F, -0.68, 0.22, 0.42, 0.055, 0.012, XW_Y, XW_Z, F.col('iron'), 'metal', 14, 6);
    /* heavy timber gallows post with iron shoe, diagonal knee braces & cantilevered wheel brackets */
    F.box(-0.28, 0.38, 0, 0.20, 2.18, 0.20, 0, dk, 'wood');
    for (const sz of [-1, 1]) F.beam(-0.28, 0.38, sz * 0.42, -0.28, 0.92, sz * 0.08, 0.09, 0.09, dk, 'wood');
    for (const y of [1.04, 2.22]) {
      F.box(0.02, y, 0, 0.72, 0.11, 0.14, 0, dk, 'wood');
      F.beam(-0.22, y - 0.22, 0, 0.18, y, 0, 0.07, 0.09, wd, 'wood');
    }
    /* bronze spindle + fluted prayer drum with repoussé gilt rings, mantra decals & pagoda eave cap */
    const wx = 0.24;
    F.rod(wx, 0.62, 0, wx, 2.34, 0, 0.028, bz, 'bronze');
    F.lathe(wx, 1.22, 0, [
      [0.29, 0], [0.31, 0.06], [0.295, 0.42], [0.31, 0.46], [0.295, 0.82], [0.31, 0.88]
    ], 0, bz, 'bronze', { nu: 24, flute: { n: 18, amp: 0.025 } });
    for (const y of [1.22, 1.64, 2.06]) F.cyl(wx, y, 0, 0.318, 0.045, 0, gd, 'gold');
    for (let k = 0; k < 4; k++) {
      const a = (k / 4) * F.TAU;
      xwAt(F, wx + Math.sin(a) * 0.305, Math.cos(a) * 0.305, a, function () {
        F.decal(0, 1.30, 0, 0.26, 0.30, 0, 'xanadu_w4_wave_mantra', function (g, w, h) {
          xwFramePaint(g, w, h, F.css(gd), F.css(lq), F.css(F.col('azureDeep')));
          xwAksara(g, w * 0.18, h * 0.14, w * 0.64, 1, F.css(gd));
        }, 'cloth');
      });
    }
    xwPagodaCanopy(F, wx, 2.28, 0, 0.76, 0.76, 0.42, lq, 'lacquer', F.col('azureBlue'), 'lacquer', gd, true);
    /* wooden crown-and-pinion bevel gears at (0.24, 0.62, 0) driving 8-paddle lake swell wheel at x = +0.62 */
    F.cyl(wx, 0.62, 0, 0.14, 0.04, 0, bz, 'bronze');
    F.rod(wx, 0.60, 0, 0.66, 0.60, 0, 0.036, dk, 'wood');
    F.rod(0.24, 0.60, 0, 0.28, 0.60, 0, 0.13, bz, 'bronze');
    xwRing(F, 0.60, 0.62, 0, 0.48, 0.024, XW_Y, XW_Z, dk, 'wood', 20, 6);
    xwRing(F, 0.60, 0.62, 0, 0.24, 0.018, XW_Y, XW_Z, bz, 'bronze', 16, 6);
    for (let i = 0; i < 8; i++) {
      const a = (i / 8) * F.TAU, sy = Math.sin(a), cz = Math.cos(a);
      F.rod(0.60, 0.62, 0, 0.60, 0.62 + sy * 0.54, cz * 0.54, 0.016, wd, 'wood');
      F.beam(0.56, 0.62 + sy * 0.46, cz * 0.46, 0.72, 0.62 + sy * 0.56, cz * 0.56, 0.16, 0.03, F.col('timberRoseLight'), 'wood');
    }
  }
});

FURN({
  key: 'xanadu_court_lulling_dais', name: 'The Lulling dais and dulcimer on its stand', culture: 'xanadu', tier: 'court', type: 'seating', setting: 'indoor',
  rooms: ['lulling', 'music', 'shrine', 'hall'], anchor: 'floor', clearance: { front: 1.0 },
  materials: ['lacquer', 'gold', 'cloth', 'timber', 'metal', 'ceramic', 'glass', 'emissive'],
  w: 2.8, d: 1.9, h: 1.05, variants: 1,
  build: function (F) {
    const lq = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold'), gdd = F.col('goldDark');
    const az = F.col('azureBlue'), dp = F.col('azureDeep');
    /* two-tier stepped court dais with gilt lotus-molded risers & front mounting step */
    F.box(0, 0, -0.04, 2.78, 0.15, 1.80, 0, bk, 'lacquer');
    F.box(0, 0.12, -0.04, 2.80, 0.035, 1.82, 0, gd, 'gold');
    F.box(0, 0.15, -0.06, 2.58, 0.13, 1.64, 0, lq, 'lacquer');
    F.box(0, 0.25, -0.06, 2.62, 0.035, 1.68, 0, gd, 'gold');
    F.box(0, 0, 0.84, 1.10, 0.13, 0.20, 0, lq, 'lacquer');
    F.box(0, 0.11, 0.84, 1.12, 0.025, 0.22, 0, gd, 'gold');
    /* 3-sided pierced gilt & red-lacquer court balustrade around back & sides of dais (y = 0.28..0.68) */
    xwJaliPanel(F, 0, 0.285, -0.84, 2.48, 0.38, 0.05, 12, 2, lq, 'lacquer', gd, 'gold');
    for (const sx of [-1.24, 1.24]) {
      xwAt(F, sx, -0.14, Math.PI / 2, function () {
        xwJaliPanel(F, 0, 0.285, 0, 1.36, 0.38, 0.05, 7, 2, lq, 'lacquer', gd, 'gold');
      });
      for (const sz of [-0.84, 0.54]) {
        F.box(sx, 0.285, sz, 0.08, 0.42, 0.08, 0, lq, 'lacquer');
        F.lathe(sx, 0.705, sz, [[0.048, 0], [0.032, 0.04], [0.045, 0.08], [0.012, 0.11]], 0, gd, 'gold', { nu: 14 });
      }
    }
    /* rich knotted azure-and-gold court carpet across the dais platform */
    F.box(0, 0.286, -0.06, 2.34, 0.02, 1.44, 0, dp, 'cloth');
    F.box(0, 0.298, -0.06, 2.18, 0.012, 1.28, 0, az, 'cloth');
    /* musician's plush saffron silk throne-cushion + maroon & gold back/arm bolsters */
    F.pillow(0, 0.39, -0.40, 0.86, 0.16, 0.72, 0, F.col('clothSaffron'), 'cloth', { side: 0.45, puff: 0.62, round: 5 });
    F.bolster(0, 0.49, -0.68, 0.78, 0.10, 0, F.col('clothMaroon'), 'cloth');
    for (const sx of [-0.38, 0.38]) F.bolster(sx, 0.47, -0.38, 0.52, 0.075, Math.PI / 2, gd, 'gold');
    /* sculpted X-trestle lacquer & gold stand holding the concert santur/dalsimar + curved bamboo hammers */
    for (const sx of [-0.38, 0.38]) {
      F.beam(sx, 0.30, 0.06, sx, 0.78, 0.42, 0.045, 0.045, bk, 'lacquer');
      F.beam(sx, 0.30, 0.42, sx, 0.78, 0.06, 0.045, 0.045, bk, 'lacquer');
      xwDisc(F, sx, 0.54, 0.24, 0.04, 0.06, gd, 'gold');
    }
    F.rod(-0.40, 0.54, 0.24, 0.40, 0.54, 0.24, 0.018, gd, 'gold');
    xwDulcimer(F, 0, 0.78, 0.24, 1.05, lq, 'lacquer', F.col('timberRoseLight'), gd, F.col('ancientWhite'));
    for (const s of [-1, 1]) {
      F.tube([[0.48 + s * 0.04, 0.90, 0.16], [0.54 + s * 0.05, 0.92, 0.28], [0.58 + s * 0.06, 0.94, 0.38]], 0.006, gd, 'gold', { seg: 6 });
    }
    /* flanking gilt lotus-lamp standards & celadon incense burner on side stands */
    for (const sx of [-0.98, 0.98]) {
      F.lathe(sx, 0.30, 0.42, [
        [0.11, 0], [0.09, 0.05], [0.038, 0.18], [0.062, 0.30], [0.034, 0.44], [0.095, 0.52], [0.11, 0.56]
      ], 0, gd, 'gold', { nu: 20, lobes: { n: 10, amp: 0.05 } });
      F.lathe(sx, 0.86, 0.42, [[0.065, 0], [0.095, 0.07], [0.072, 0.14]], 0, F.col('azureGlass'), 'glass', { nu: 16 });
      F.ball(sx, 0.94, 0.42, 0.038, F.col('flame'), 'glow');
    }
    F.lathe(-0.82, 0.30, -0.34, [[0.07, 0], [0.11, 0.08], [0.08, 0.16]], 0, F.col('clayCeladon'), 'ceramic', { nu: 16 });
    F.lamp(0, 0.96, 0.42, 0.45, 4.5);
  }
});

FURN({
  key: 'xanadu_court_damsel_image', name: 'Gilt image of the Damsel with her dulcimer', culture: 'xanadu', tier: 'court', type: 'shrine', setting: 'indoor',
  rooms: ['damsel shrine', 'shrine', 'temple'], anchor: 'wall', clearance: { front: 1.2 },
  materials: ['lacquer', 'gold', 'stone', 'cloth', 'timber', 'metal', 'emissive'],
  w: 1.85, d: 1.35, h: 2.9, variants: 1,
  build: function (F) {
    const lq = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold'), gdd = F.col('goldDark');
    const mar = F.col('marbleWhite'), az = F.col('azureBlue'), dp = F.col('azureDeep');
    /* wall-anchored crimson & gilt shrine reredos screen at z = -0.64 (guarantees crisp wall contact!) */
    F.box(0, 0, -0.63, 1.80, 2.48, 0.06, 0, bk, 'lacquer');
    F.box(0, 0.72, -0.59, 1.66, 1.70, 0.03, 0, lq, 'lacquer');
    /* stepped white-marble & waisted Sumeru red-lacquer altar plinth */
    F.box(0, 0, -0.02, 1.82, 0.16, 1.26, 0, mar, 'stone');
    F.box(0, 0.16, -0.03, 1.68, 0.18, 1.14, 0, lq, 'lacquer');
    F.box(0, 0.34, -0.03, 1.54, 0.22, 1.02, 0, bk, 'lacquer');
    F.box(0, 0.56, -0.02, 1.76, 0.16, 1.22, 0, lq, 'lacquer');
    F.box(0, 0.69, -0.02, 1.80, 0.04, 1.26, 0, gd, 'gold');
    /* embroidered azure & gold silk altar-frontal hanging on +z face */
    F.decal(0, 0.14, 0.615, 1.34, 0.55, 0, 'xanadu_w4_damsel_frontal', function (g, w, h) {
      const m = xwFramePaint(g, w, h, F.css(gd), F.css(lq), F.css(dp));
      xwWheel8(g, w * 0.5, h * 0.48, h * 0.28, F.css(gd), 2.2);
      for (const sx of [0.20, 0.80]) xwAksara(g, w * sx - h * 0.18, h * 0.24, h * 0.48, sx < 0.5 ? 2 : 5, F.css(gd));
    }, 'cloth');
    /* sculpted 16-petal double-lotus gilt throne at (0, 0.73, -0.06) */
    xwLotusBase(F, 0, 0.73, -0.06, 0.48, 0.32, gd, gdd);
    /* articulated gilt sculpture of the Damsel seated cross-legged playing her dulcimer */
    F.ell(0, 1.12, -0.04, 0.36, 0.10, 0.28, 0, gd, 'gold');                          /* crossed knees & robe folds */
    F.lathe(0, 1.16, -0.08, [
      [0.24, 0], [0.17, 0.20], [0.21, 0.42], [0.11, 0.52]
    ], 0, gd, 'gold', { nu: 20, flute: { n: 10, amp: 0.04 } });                      /* waisted torso & silk shawl */
    for (const s of [-1, 1]) {
      /* upper & lower arms poised holding dulcimer hammers over the santur */
      F.tube([
        [s * 0.19, 1.56, -0.08], [s * 0.26, 1.40, 0.02], [s * 0.16, 1.32, 0.16]
      ], 0.042, gd, 'gold', { seg: 8 });
      F.rod(s * 0.16, 1.32, 0.16, s * 0.08, 1.29, 0.24, 0.007, gdd, 'gold');
      /* floating celestial silk scarf loops (piansha) */
      F.tube([
        [s * 0.20, 1.58, -0.10], [s * 0.38, 1.72, -0.14], [s * 0.42, 1.44, -0.08], [s * 0.34, 1.18, 0.02]
      ], 0.016, gdd, 'gold', { seg: 7 });
    }
    /* head, serenity bun, five-leaf bodhisattva crown & necklace */
    F.ell(0, 1.78, -0.08, 0.115, 0.135, 0.115, 0, gd, 'gold');
    xwRing(F, 0, 1.65, -0.07, 0.11, 0.014, XW_X, XW_Z, gdd, 'gold', 16, 6);
    F.lathe(0, 1.88, -0.08, [[0.115, 0], [0.13, 0.07], [0.06, 0.12], [0.02, 0.18]], 0, gd, 'gold', { nu: 16, lobes: { n: 5, amp: 0.12 } });
    /* detailed concert dulcimer resting across her knees */
    xwDulcimer(F, 0, 1.18, 0.19, 0.72, gdd, 'gold', F.col('timberRoseLight'), gd, F.col('ancientWhite'));
    /* pierced flaming mandorla back-aureole & radial sunburst head-halo */
    xwRing(F, 0, 1.56, -0.34, 0.56, 0.026, XW_X, XW_Y, gd, 'gold', 28, 7);
    xwRing(F, 0, 1.78, -0.28, 0.26, 0.018, XW_X, XW_Y, gdd, 'gold', 22, 6);
    for (let k = 0; k < 14; k++) {
      const a = -0.15 * Math.PI + (k / 13) * 1.30 * Math.PI;
      const r0 = 0.27, r1 = k % 2 === 0 ? 0.42 : 0.35;
      F.beam(Math.cos(a) * r0, 1.78 + Math.sin(a) * r0, -0.30, Math.cos(a) * r1, 1.78 + Math.sin(a) * r1, -0.30, 0.024, 0.02, gd, 'gold');
    }
    /* undying lotus butter-lamp & twin offering bowls on fore-ledge */
    F.lathe(0, 0.73, 0.44, [[0.07, 0], [0.04, 0.06], [0.085, 0.13], [0.075, 0.16]], 0, gd, 'gold', { nu: 16 });
    F.ball(0, 0.91, 0.44, 0.042, F.col('flame'), 'glow');
    for (const sx of [-0.36, 0.36]) F.lathe(sx, 0.73, 0.44, [[0.05, 0], [0.075, 0.06], [0.065, 0.09]], 0, gd, 'gold', { nu: 14 });
    /* 4 red-lacquer baldachin columns with gilt bases/capitals & upturned-eave pearl/gold pagoda canopy */
    for (const sx of [-0.79, 0.79]) for (const sz of [-0.52, 0.50]) {
      F.lathe(sx, 0.73, sz, [[0.075, 0], [0.055, 0.08]], 0, gd, 'gold', { nu: 14 });
      F.cyl(sx, 0.81, sz, 0.048, 1.56, 0, lq, 'lacquer');
      F.lathe(sx, 2.32, sz, [[0.05, 0], [0.08, 0.06]], 0, gd, 'gold', { nu: 14 });
    }
    xwPagodaCanopy(F, 0, 2.38, -0.01, 1.82, 1.28, 0.51, lq, 'lacquer', F.col('pearl'), 'stone', gd, true);
    F.lamp(0, 1.08, 0.46, 0.5, 5);
  }
});

FURN({
  key: 'xanadu_common_creel', name: 'Fish creel and stack of catch baskets', culture: 'xanadu', tier: 'common', type: 'storage', setting: 'both',
  rooms: ['quay', 'jetty', 'net loft', 'store'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['wicker', 'rope', 'food', 'timber', 'cloth'],
  w: 1.05, d: 0.82, h: 0.86, variants: 1,
  build: function (F) {
    const wk = F.col('tulReed'), dk = F.shade(wk, -0.20), lt = F.shade(wk, 0.10);
    /* (-x): sculpted waisted wicker fishermonk creel with hinged slot-lid, bone toggle & braided shoulder harness */
    F.lathe(-0.26, 0, 0.04, [
      [0.19, 0], [0.235, 0.14], [0.225, 0.32], [0.175, 0.46], [0.19, 0.50]
    ], 0, wk, 'wicker', { nu: 20, flute: { n: 16, amp: 0.04 } });
    for (const hy of [0.06, 0.24, 0.42]) F.cyl(-0.26, hy, 0.04, 0.232 - hy * 0.08, 0.024, 0, dk, 'wicker');
    F.dome(-0.26, 0.50, 0.04, 0.19, 0.055, 0, dk, 'wicker');
    F.box(-0.26, 0.545, 0.04, 0.12, 0.018, 0.035, 0, F.col('lacquerBlack'), 'wood'); /* fish drop-slot */
    F.tube([
      [-0.44, 0.44, 0.04], [-0.49, 0.26, 0.18], [-0.36, 0.06, 0.28], [-0.12, 0.04, 0.26], [-0.08, 0.42, 0.06]
    ], 0.015, F.col('azureBlue'), 'cloth', { seg: 7 });
    /* (+x): three nested/stacked flared bamboo-rim catch baskets brimming with silver lake trout */
    for (let i = 0; i < 3; i++) {
      const y = i * 0.235, rx = 0.23 + (i === 1 ? -0.02 : 0.01), rz = -0.03 + (i === 2 ? 0.02 : 0);
      F.lathe(rx, y, rz, [[0.19, 0], [0.24, 0.16], [0.255, 0.24]], 0, i % 2 ? dk : wk, 'wicker', { nu: 20, double: true, lobes: { n: 18, amp: 0.025 } });
      xwRing(F, rx, y + 0.24, rz, 0.255, 0.014, XW_X, XW_Z, lt, 'wicker', 20, 6);
      for (const s of [-1, 1]) xwArc(F, rx + s * 0.25, y + 0.24, rz, 0.045, 0.010, 0, Math.PI, XW_Z, XW_Y, dk, 'rope', 10, 5);
    }
    /* gleaming silver-bellied fish heaped on wet sedge leaves in top basket */
    F.pillow(0.24, 0.69, -0.01, 0.36, 0.05, 0.36, 0, F.col('viridianGreen'), 'cloth', { puff: 0.4 });
    for (let k = 0; k < 6; k++) {
      const a = k * 0.95, fx = 0.24 + Math.cos(a) * 0.08, fz = -0.01 + Math.sin(a) * 0.07;
      F.ell(fx, 0.745 + (k % 2) * 0.025, fz, 0.036, 0.042, 0.135, a * 0.6, F.shade('fishSilver', (k % 3 - 1) * 0.07), 'food');
      F.beam(fx, 0.745, fz - 0.12, fx + 0.02, 0.77, fz - 0.17, 0.05, 0.015, dk, 'food');
    }
  }
});

FURN({
  key: 'xanadu_common_dugout', name: 'Dugout canoe hauled out on chocks', culture: 'xanadu', tier: 'common', type: 'vessel', setting: 'outdoor',
  rooms: ['beach', 'boathouse', 'quay'], anchor: 'floor', clearance: { left: 0.5, right: 0.5 },
  materials: ['timber', 'lacquer', 'rope', 'wicker', 'metal', 'glass', 'emissive'],
  w: 1.15, d: 5.2, h: 0.92, variants: 2,
  build: function (F) {
    const hull = F.col('timberRoseDark'), wd = F.col('timberRose'), pad = F.col('timberRoseLight');
    const az = F.col('azureBlue'), rp = F.col('tulReed'), ir = F.col('iron'), br = F.col('brass');
    /* two heavy notched log beaching chocks with side wedges at z = -1.45, +1.45 */
    for (const zc of [-1.45, 1.45]) {
      F.box(0, 0, zc, 1.06, 0.13, 0.22, 0, wd, 'wood');
      for (const sx of [-0.38, 0.38]) F.beam(sx * 1.15, 0.12, zc, sx * 0.62, 0.26, zc, 0.14, 0.18, hull, 'wood');
    }
    /* sculpted tapered Atitlan/Gret-Ail dawn-redwood cayuco hull:
       keel spine, bilge strakes, flared tumblehome topsides, swept sheer gunwale tubes & raked bow/stern stems */
    const N = 14, zMax = 2.42;
    const beamAt = function (t) { const u = Math.abs(t); return 0.42 * Math.pow(Math.max(0.04, 1 - Math.pow(u, 2.35)), 0.58); };
    const sheerAt = function (t) { return 0.51 + 0.17 * Math.pow(Math.abs(t), 2.2); };
    const keelAt = function (t) { return 0.14 + 0.22 * Math.pow(Math.abs(t), 3.0); };

    const keelPts = [], gunL = [], gunR = [], chineL = [], chineR = [], blueL = [], blueR = [];
    for (let i = 0; i <= N; i++) {
      const t = -1 + (2 * i) / N, z = t * zMax, bm = beamAt(t), sh = sheerAt(t), kl = keelAt(t);
      keelPts.push([0, kl, z]);
      chineL.push([-bm * 0.72, kl + 0.09, z]); chineR.push([bm * 0.72, kl + 0.09, z]);
      gunL.push([-bm, sh, z]); gunR.push([bm, sh, z]);
      blueL.push([-bm * 1.02, sh - 0.055, z]); blueR.push([bm * 1.02, sh - 0.055, z]);
    }
    F.tube(keelPts, 0.055, hull, 'wood', { seg: 8 });
    F.tube(chineL, 0.05, hull, 'wood', { seg: 8 }); F.tube(chineR, 0.05, hull, 'wood', { seg: 8 });
    F.tube(gunL, 0.034, wd, 'wood', { seg: 8 }); F.tube(gunR, 0.034, wd, 'wood', { seg: 8 });
    F.tube(blueL, 0.018, az, 'lacquer', { seg: 6 }); F.tube(blueR, 0.018, az, 'lacquer', { seg: 6 });

    /* planked hull shell segments between stations + interior ribs & bilge duckboards */
    for (let i = 0; i < N; i++) {
      const t0 = -1 + (2 * i) / N, t1 = -1 + (2 * (i + 1)) / N, tm = (t0 + t1) / 2;
      const z0 = t0 * zMax, z1 = t1 * zMax, bm0 = beamAt(t0), bm1 = beamAt(t1);
      const sh0 = sheerAt(t0), sh1 = sheerAt(t1), kl0 = keelAt(t0), kl1 = keelAt(t1);
      for (const s of [-1, 1]) {
        /* upper sheer strake & lower bilge strake */
        F.beam(s * bm0 * 0.92, (sh0 + kl0) * 0.54, z0, s * bm1 * 0.92, (sh1 + kl1) * 0.54, z1, 0.045, (sh0 - kl0) * 0.68, hull, 'wood');
        F.beam(s * bm0 * 0.44, kl0 + 0.05, z0, s * bm1 * 0.44, kl1 + 0.05, z1, Math.max(0.05, (bm0 + bm1) * 0.48), 0.045, F.shade(hull, -0.12), 'wood');
      }
      if (Math.abs(tm) < 0.72) {
        F.box(0, (kl0 + kl1) * 0.5 + 0.035, (z0 + z1) / 2, (bm0 + bm1) * 0.65, 0.022, (z1 - z0) * 0.88, 0, wd, 'wood');
      }
    }
    /* curved interior frames (ribs), 3 thwarts, carved stem/stern posts & coiled painter rope */
    for (const zr of [-1.4, -0.7, 0, 0.7, 1.4]) {
      const t = zr / zMax, bm = beamAt(t), sh = sheerAt(t), kl = keelAt(t);
      F.tube([[-bm * 0.92, sh - 0.02, zr], [-bm * 0.68, kl + 0.08, zr], [0, kl + 0.04, zr], [bm * 0.68, kl + 0.08, zr], [bm * 0.92, sh - 0.02, zr]], 0.020, wd, 'wood', { seg: 6 });
    }
    for (const zt of [-1.05, 0.0, 1.05]) {
      const bm = beamAt(zt / zMax), sh = sheerAt(zt / zMax);
      F.box(0, sh - 0.09, zt, bm * 1.88, 0.035, 0.20, 0, pad, 'wood');
    }
    for (const s of [-1, 1]) F.beam(0, 0.34, s * 2.18, 0, 0.74, s * 2.50, 0.08, 0.11, az, 'lacquer');
    for (let c = 0; c < 3; c++) xwRing(F, 0, 0.56 + c * 0.018, 1.72, 0.13 - c * 0.025, 0.014, XW_X, XW_Z, rp, 'rope', 16, 6);
    /* two carved leaf-blade paddles resting diagonally across gunwales */
    for (const [x0, z0, x1, z1] of [[-0.48, -0.35, 0.46, 0.55], [-0.42, 0.25, 0.50, -0.60]]) {
      F.rod(x0, 0.57, z0, x1, 0.59, z1, 0.016, pad, 'wood');
      F.ell(x1 * 0.82, 0.59, z1 * 0.82, 0.075, 0.014, 0.22, Math.atan2(x1 - x0, z1 - z0), pad, 'wood');
    }
    if (F.variant === 1) {
      /* Gret-Ail night-lamp fishing rig: overhanging wrought-iron bow cresset arm & hooded azure lure-lantern */
      F.tube([[0, 0.56, 2.05], [0, 0.82, 2.32], [0, 0.88, 2.48], [0, 0.81, 2.52]], 0.016, ir, 'metal', { seg: 8 });
      F.lathe(0, 0.62, 2.52, [[0.065, 0], [0.085, 0.07], [0.068, 0.14]], 0, F.col('azureGlass'), 'glass', { nu: 14 });
      F.lathe(0, 0.75, 2.52, [[0.11, 0], [0.07, 0.05], [0.02, 0.08]], 0, br, 'metal', { nu: 14 });
      F.ball(0, 0.69, 2.52, 0.034, F.col('flame'), 'glow');
      F.lamp(0, 0.68, 2.52, 0.45, 5);
    } else {
      /* wicker fish-creel & bundled gill-net stowed in stern */
      F.lathe(0, 0.26, -1.52, [[0.15, 0], [0.19, 0.14], [0.16, 0.30]], 0, rp, 'wicker', { nu: 16 });
      F.pillow(0, 0.38, -0.52, 0.46, 0.16, 0.52, 0.1, F.col('netCord'), 'rope', { puff: 0.65 });
    }
  }
});

FURN({
  key: 'xanadu_common_fish_rack', name: 'Outdoor A-frame fish-drying rack', culture: 'xanadu', tier: 'common', type: 'rack', setting: 'outdoor',
  rooms: ['fish racks', 'beach', 'quay', 'yard'], anchor: 'floor', clearance: { front: 0.6, back: 0.6 },
  materials: ['timber', 'rope', 'food', 'wicker', 'stone'],
  w: 3.2, d: 1.1, h: 2.05, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), rp = F.col('tulReed');
    /* stone post-pads + 3 pegged timber A-frames with diagonal wind braces & lashing collars */
    for (const x of [-1.42, 0, 1.42]) {
      for (const sz of [-0.46, 0.46]) F.box(x, 0, sz, 0.16, 0.06, 0.16, 0, F.col('granite'), 'stone');
      F.beam(x, 0.06, -0.46, x, 1.98, 0, 0.075, 0.075, dk, 'wood');
      F.beam(x, 0.06, 0.46, x, 1.98, 0, 0.075, 0.075, dk, 'wood');
      F.box(x, 0.72, 0, 0.065, 0.06, 0.66, 0, wd, 'wood');
      F.cyl(x, 1.88, 0, 0.065, 0.06, 0, rp, 'rope');
      if (x !== 0) F.beam(x, 1.48, 0, x - Math.sign(x) * 0.42, 1.92, 0, 0.05, 0.05, wd, 'wood');
    }
    /* 5 horizontal drying poles across 3 tiers hung with 32 split-and-skewered silver lake fish */
    const bars = [[1.92, 0, 11], [1.44, -0.17, 10], [1.44, 0.17, 10], [0.96, -0.30, 9], [0.96, 0.30, 9]];
    for (let b = 0; b < bars.length; b++) {
      const y = bars[b][0], z = bars[b][1], n = bars[b][2];
      F.rod(-1.56, y, z, 1.56, y, z, 0.026, wd, 'wood');
      for (let i = 0; i < n; i++) {
        if (i * 2 === n - 1) continue;
        const fx = -1.30 + (i / (n - 1)) * 2.60, col = F.shade('fishSilver', ((i + b) % 3 - 1) * 0.08);
        F.rod(fx, y, z, fx, y - 0.07, z, 0.005, rp, 'rope');
        F.ell(fx, y - 0.21, z, 0.032, 0.14, 0.068, (i % 2 ? 0.18 : -0.18), col, 'food');
        F.beam(fx, y - 0.33, z, fx, y - 0.39, z + 0.03, 0.02, 0.06, F.shade(col, -0.18), 'food');
      }
    }
    /* salt-tub & wicker catch basket under the rack */
    F.lathe(-0.68, 0, 0.12, [[0.18, 0], [0.22, 0.22], [0.21, 0.28]], 0, wd, 'wood', { nu: 16, double: true });
    F.cyl(-0.68, 0.24, 0.12, 0.19, 0.025, 0, F.col('pearl'), 'food');
    F.lathe(0.72, 0, -0.10, [[0.17, 0], [0.23, 0.26]], 0, rp, 'wicker', { nu: 16, double: true });
  }
});

FURN({
  key: 'xanadu_common_net_rack', name: 'Outdoor pole-frame gill-net rack', culture: 'xanadu', tier: 'common', type: 'rack', setting: 'outdoor',
  rooms: ['net racks', 'net loft', 'beach', 'quay'], anchor: 'floor', clearance: { front: 0.7, back: 0.7 },
  materials: ['timber', 'cloth', 'rope', 'terracotta', 'stone'],
  w: 3.2, d: 0.95, h: 2.25, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), nt = F.col('netCord'), rp = F.col('tulReed');
    /* twin braced T-head net gallows posts on granite pads */
    for (const sx of [-1.46, 1.46]) {
      F.box(sx, 0, 0, 0.24, 0.08, 0.86, 0, F.col('granite'), 'stone');
      F.box(sx, 0.08, 0, 0.095, 2.12, 0.095, 0, dk, 'wood');
      F.box(sx, 2.08, 0, 0.12, 0.08, 0.56, 0, wd, 'wood');
      for (const sz of [-0.36, 0.36]) F.beam(sx, 0.08, sz, sx, 0.76, 0, 0.06, 0.06, dk, 'wood');
    }
    /* twin parallel drying rails carrying catenary-festooned gill-nets, cork floats & terracotta sinkers */
    for (const sz of [-0.18, 0.18]) {
      F.rod(-1.56, 2.14, sz, 1.56, 2.14, sz, 0.030, wd, 'wood');
      /* catenary headline rope with wooden bark floats */
      for (let b = 0; b < 5; b++) {
        const x0 = -1.35 + b * 0.54, x1 = x0 + 0.54, xm = (x0 + x1) / 2;
        F.tube([[x0, 2.14, sz], [xm, 1.96, sz + (b % 2 ? 0.03 : -0.03)], [x1, 2.14, sz]], 0.012, rp, 'rope', { seg: 6 });
        F.ell(x0, 2.16, sz, 0.035, 0.024, 0.024, 0, F.col('timberRoseLight'), 'wood');
        /* pleated hanging net curtain + painted mesh decal + baked clay ring-sinkers along footrope */
        F.decal(xm, 0.48, sz, 0.52, 1.62, 0, 'xanadu_w4_gillnet', function (g, w, h) {
          g.clearRect(0, 0, w, h);
          g.fillStyle = F.css(nt); g.globalAlpha = 0.78; g.fillRect(4, 0, w - 8, h);
          g.globalAlpha = 1; g.strokeStyle = F.css(F.shade(nt, -0.22)); g.lineWidth = 1.4;
          for (let d = -h; d < w + h; d += 18) {
            g.beginPath(); g.moveTo(d, 0); g.lineTo(d - h * 0.55, h); g.stroke();
            g.beginPath(); g.moveTo(d - h * 0.55, 0); g.lineTo(d, h); g.stroke();
          }
        }, 'cloth');
        for (const dx of [-0.16, 0.16]) F.lathe(xm + dx, 0.44, sz, [[0.026, 0], [0.032, 0.03], [0.022, 0.06]], 0, F.col('brick'), 'terracotta', { nu: 10 });
      }
    }
    /* heaped spare net bundle & wooden net-mending shuttle stool below */
    F.pillow(0.48, 0.16, 0.06, 0.62, 0.28, 0.48, 0.12, nt, 'cloth', { puff: 0.7 });
    F.box(-0.62, 0, 0.10, 0.42, 0.28, 0.28, -0.08, dk, 'wood');
  }
});

FURN({
  key: 'xanadu_common_paddle_rack', name: 'Paddle rack and jetty lamp post', culture: 'xanadu', tier: 'common', type: 'rack', setting: 'outdoor',
  rooms: ['jetty', 'beach', 'boathouse', 'quay'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'lacquer', 'metal', 'glass', 'rope', 'emissive'],
  w: 1.6, d: 0.75, h: 2.45, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), pd = F.col('timberRoseLight');
    const az = F.col('azureBlue'), ir = F.col('iron'), br = F.col('brass');
    /* notched A-frame canoe-paddle & boat-hook rack (-x = -0.24) */
    F.box(-0.24, 0, 0, 1.08, 0.08, 0.68, 0, dk, 'wood');
    for (const sx of [-0.72, 0.24]) {
      F.beam(sx, 0.08, -0.28, sx, 1.24, -0.08, 0.065, 0.065, dk, 'wood');
      F.beam(sx, 0.08, 0.28, sx, 1.24, 0.08, 0.065, 0.065, dk, 'wood');
      F.box(sx, 0.56, 0, 0.055, 0.05, 0.42, 0, wd, 'wood');
    }
    for (const sz of [-0.09, 0.09]) F.box(-0.24, 1.18, sz, 1.06, 0.06, 0.055, 0, az, 'lacquer');
    /* 7 carved leaf-blade paddles with T-grips & azure-painted blade tips + 1 brass-tipped boat hook */
    for (let i = 0; i < 7; i++) {
      const x = -0.64 + i * 0.135, z = (i % 2 ? 0.035 : -0.035), col = F.shade(pd, (i % 3 - 1) * 0.05);
      F.rod(x, 0.08, z, x, 1.48, z, 0.016, col, 'wood');
      F.rod(x - 0.045, 0.10, z, x + 0.045, 0.10, z, 0.015, dk, 'wood');
      F.ell(x, 1.72, z, 0.072, 0.26, 0.016, 0, col, 'wood');
      F.ell(x, 1.88, z, 0.052, 0.09, 0.018, 0, az, 'lacquer');
    }
    F.rod(0.20, 0.08, 0, 0.20, 1.86, 0, 0.016, wd, 'wood');
    F.cone(0.20, 1.86, 0, 0.022, 0.09, 0, br, 'metal');
    /* tall jetty beacon post (+x = +0.56) with coiled mooring hawser & hexagonal brass pagoda lantern */
    F.box(0.56, 0, 0, 0.30, 0.14, 0.30, 0, dk, 'wood');
    F.box(0.56, 0.14, 0, 0.10, 2.22, 0.10, 0, dk, 'wood');
    for (let c = 0; c < 3; c++) xwRing(F, 0.56, 0.16 + c * 0.022, 0, 0.14, 0.015, XW_X, XW_Z, F.col('tulReed'), 'rope', 16, 6);
    F.tube([[0.56, 2.12, 0], [0.50, 2.34, 0], [0.34, 2.38, 0], [0.28, 2.30, 0]], 0.018, ir, 'metal', { seg: 8 });
    F.lathe(0.28, 2.16, 0, [[0.135, 0], [0.08, 0.08], [0.02, 0.14]], 0, br, 'metal', { nu: 6 });
    F.lathe(0.28, 1.96, 0, [[0.065, 0], [0.088, 0.10], [0.082, 0.20]], 0, F.col('glassSaffron'), 'glass', { nu: 6 });
    F.lathe(0.28, 1.90, 0, [[0.02, 0], [0.075, 0.06]], 0, br, 'metal', { nu: 6 });
    F.ball(0.28, 2.05, 0, 0.036, F.col('flame'), 'glow');
    F.lamp(0.28, 2.04, 0, 0.45, 6);
  }
});

FURN({
  key: 'xanadu_common_rope_walk_post', name: 'Ropewalk T-post carrying twisted strands', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'outdoor',
  rooms: ['ropewalk', 'yard', 'workshop'], anchor: 'floor', clearance: { left: 0.5, right: 0.5 },
  materials: ['stone', 'timber', 'rope', 'metal'],
  w: 1.15, d: 1.2, h: 1.45, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), lt = F.col('timberRoseLight'), rp = F.col('tulReed');
    /* dressed granite socket plinth, mortised timber post with knee braces & raked T-crossbeam ("stake-head") */
    F.frustum(0, 0, 0, 0.28, 0.24, 0.16, 0, F.col('granite'), 'stone', 8);
    F.box(0, 0.16, 0, 0.13, 1.08, 0.13, 0, dk, 'wood');
    for (const sx of [-1, 1]) F.beam(0, 0.86, 0, sx * 0.34, 1.22, 0, 0.065, 0.065, dk, 'wood');
    F.box(0, 1.22, 0, 1.08, 0.09, 0.13, 0, wd, 'wood');
    /* 5 turned wooden separating pins, iron crank-hooks & 3-strand twisted reed cables converging to a wooden "top" cone */
    for (let i = 0; i < 5; i++) {
      const x = -0.44 + i * 0.22;
      F.lathe(x, 1.31, 0, [[0.018, 0], [0.014, 0.09], [0.022, 0.13]], 0, lt, 'wood', { nu: 10 });
      if (i !== 2) {
        const tx = x * 0.35;
        F.tube([[x, 1.35, -0.57], [x, 1.35, 0], [tx, 1.33, 0.42]], 0.014, F.shade(rp, (i % 2) * 0.08 - 0.04), 'rope', { seg: 7 });
      }
    }
    /* grooved wooden laying-top cone at z = +0.42 uniting the strands into a thick laid hawser + tar bucket & coil below */
    F.rod(0, 1.33, 0.34, 0, 1.33, 0.48, 0.055, lt, 'wood');
    F.rod(0, 1.33, 0.46, 0, 1.33, 0.58, 0.026, rp, 'rope');
    for (let c = 0; c < 4; c++) xwRing(F, 0.30, 0.022 + c * 0.028, 0.28, 0.17 - c * 0.015, 0.018, XW_X, XW_Z, F.shade(rp, -0.08), 'rope', 18, 6);
    F.lathe(-0.28, 0, -0.26, [[0.11, 0], [0.135, 0.22]], 0, dk, 'wood', { nu: 14, double: true });
    F.cyl(-0.28, 0.18, -0.26, 0.12, 0.02, 0, F.col('iron'), 'metal');
  }
});

FURN({
  key: 'xanadu_common_smoke_rack', name: 'Smokehouse tiered trays over a smoulder pit', culture: 'xanadu', tier: 'common', type: 'stove', setting: 'both',
  rooms: ['smokehouse', 'kitchen', 'workshop'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'timber', 'bamboo', 'metal', 'emissive', 'food'],
  w: 2.2, d: 1.3, h: 2.0, variants: 1,
  build: function (F) {
    const st = F.col('stoneSlate'), dk = F.col('timberRoseDark'), wd = F.col('timberRose'), bm = F.col('tulReed');
    /* coursed slate smoulder-pit kerb with iron air-damper slide, charred sawdust logs & glowing embers */
    F.box(0, 0, 0, 1.92, 0.22, 1.08, 0, st, 'stone');
    F.box(0, 0.18, 0, 1.56, 0.06, 0.76, 0, F.col('soot'), 'stone');
    F.box(0, 0.06, 0.545, 0.36, 0.12, 0.025, 0, F.col('iron'), 'metal');
    for (let k = -2; k <= 2; k++) {
      F.rod(k * 0.26, 0.24, -0.22, k * 0.22, 0.26, 0.24, 0.045, F.col('soot'), 'wood');
      F.ball(k * 0.24, 0.25, (k % 2) * 0.08, 0.058, F.col(k % 2 ? 'ember' : 'flame'), 'glow');
    }
    /* heavy 4-post smoke-frame with pegged ledger bearers & pitched smoke-baffle hood */
    for (const sx of [-1.02, 1.02]) for (const sz of [-0.58, 0.58]) F.box(sx, 0, sz, 0.09, 1.88, 0.09, 0, dk, 'wood');
    F.hipRoof(0, 1.86, 0, 2.18, 0.14, 1.28, 0, dk, 'wood');
    /* 3 removable slatted bamboo smoking hurdles loaded with golden-smoked split lake fish */
    for (const y of [0.80, 1.26, 1.70]) {
      for (const sx of [-1.02, 1.02]) F.box(sx, y - 0.04, 0, 0.06, 0.05, 1.22, 0, wd, 'wood');
      for (const sz of [-0.55, 0.55]) F.box(0, y, sz, 2.08, 0.045, 0.045, 0, bm, 'bamboo');
      for (const sx of [-1.02, 1.02]) F.box(sx, y, 0, 0.045, 0.045, 1.06, 0, bm, 'bamboo');
      for (let sl = -4; sl <= 4; sl++) F.rod(-1.0, y + 0.015, sl * 0.11, 1.0, y + 0.015, sl * 0.11, 0.009, bm, 'bamboo');
      for (let i = 0; i < 7; i++) {
        const fx = -0.78 + i * 0.26;
        for (const fz of [-0.24, 0.24]) {
          F.ell(fx, y + 0.048, fz, 0.072, 0.022, 0.18, (i % 2 ? 0.08 : -0.08), F.shade('honeyGold', -0.16 - (i % 3) * 0.05), 'food');
        }
      }
    }
    F.lamp(0, 0.38, 0, 0.4, 4);
  }
});

FURN({
  key: 'xanadu_common_hive_wall', name: 'Terrace bee wall with clay hive niches', culture: 'xanadu', tier: 'common', type: 'shelter', setting: 'outdoor',
  rooms: ['apiary', 'garden', 'orchard'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['plaster', 'stone', 'terracotta', 'reed', 'timber', 'ceramic', 'food'],
  w: 2.8, d: 0.95, h: 2.15, variants: 1,
  build: function (F) {
    const gr = F.col('granite'), sl = F.col('stoneSlate'), pl = F.col('limeWhite'), brk = F.col('brick');
    /* battered dry-stone plinth, limewashed cob bee-wall flush to z = -0.46, and overhanging slate drip-eave roof */
    F.box(0, 0, -0.04, 2.76, 0.28, 0.84, 0, gr, 'stone');
    F.box(0, 0.28, -0.06, 2.68, 1.66, 0.78, 0, pl, 'plaster');
    F.hipRoof(0, 1.92, 0.0, 2.80, 0.22, 0.92, 0, sl, 'stone');
    /* painted azure lotus-scroll frieze along top of bee wall */
    F.decal(0, 1.72, 0.335, 2.52, 0.16, 0, 'xanadu_w4_hive_frieze', function (g, w, h) {
      g.fillStyle = F.css(F.col('azureBlue')); g.fillRect(0, 0, w, h);
      for (let i = 0; i < 8; i++) xwWheel8(g, (i + 0.5) * (w / 8), h * 0.5, h * 0.34, F.css(F.col('gold')), 1.8);
    }, 'plaster');
    /* 6 arched masonry hive niches housing horizontal terracotta pipe-hives with coiled straw skep plugs & slate alighting ledges */
    for (const y of [0.46, 1.14]) for (let i = 0; i < 3; i++) {
      const x = -0.84 + i * 0.84;
      F.box(x, y - 0.04, 0.34, 0.64, 0.04, 0.18, 0, sl, 'stone');                       /* alighting board */
      F.box(x, y, 0.28, 0.56, 0.46, 0.12, 0, F.col('soot'), 'stone');                     /* recessed shadow niche */
      xwArc(F, x, y + 0.38, 0.335, 0.26, 0.032, 0, Math.PI, XW_X, XW_Y, brk, 'terracotta', 12, 6);
      F.rod(x, y + 0.22, -0.02, x, y + 0.22, 0.35, 0.19, brk, 'terracotta');              /* clay cylinder hive */
      F.rod(x, y + 0.22, 0.35, x, y + 0.22, 0.39, 0.165, F.col('tulReed'), 'reed');       /* woven straw face-plug */
      xwRing(F, x, y + 0.22, 0.392, 0.095, 0.012, XW_X, XW_Y, F.shade('tulReed', -0.2), 'reed', 14, 5);
      F.box(x, y + 0.14, 0.395, 0.07, 0.025, 0.02, 0, F.col('soot'), 'stone');            /* bee flight notch */
    }
    /* apiarist's celadon honey pot & hexagonal comb tray on low wooden bench at +x */
    F.box(0.92, 0, 0.38, 0.52, 0.24, 0.16, 0, F.col('timberRoseDark'), 'wood');
    F.lathe(0.82, 0.24, 0.38, [[0.06, 0], [0.09, 0.08], [0.065, 0.16]], 0, F.col('clayCeladon'), 'ceramic', { nu: 14 });
    F.frustum(1.04, 0.24, 0.38, 0.07, 0.06, 0.06, 0, F.col('honeyGold'), 'food', 6);
  }
});

/* ======================================================================
   Theodiga today: the Dome of the Decree and the Dam Galleries (settlements/theodiga FURNITURE.md, 9 pieces; Wave 4).
   ====================================================================== */
FURN({
  key: 'xanadu_common_penstock_valve', name: 'Bronze penstock valve wheel and pressure gauges', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['rising main', 'workshop'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['stone', 'bronze', 'metal', 'glass', 'timber', 'gold'],
  w: 1.5, d: 1.0, h: 1.85, variants: 1,
  build: function (F) {
    const bz = F.col('bronzeOld'), br = F.col('brass'), ir = F.col('iron'), gd = F.col('gold');
    /* dressed granite gallery wall-plate at z = -0.44 & curved saddle cradle piers */
    F.box(0, 0, -0.44, 1.46, 1.82, 0.10, 0, F.col('stoneSlate'), 'stone');
    F.box(0, 0, -0.06, 1.46, 0.36, 0.80, 0, F.col('granite'), 'stone');
    for (const sx of [-0.48, 0.48]) F.box(sx, 0.36, -0.10, 0.22, 0.28, 0.56, 0, F.col('granite'), 'stone');
    /* heavy horizontal cast-bronze penstock main (y = 0.78, z = -0.10) + bolted end/bonnet flanges & cast ribs */
    F.rod(-0.70, 0.78, -0.10, 0.70, 0.78, -0.10, 0.25, bz, 'bronze');
    for (const fx of [-0.66, -0.26, 0.26, 0.66]) xwFlange(F, fx, 0.78, -0.10, 'x', 0.32, 0.045, 10, ir, 'metal', br, 'metal');
    /* central globe-valve chamber, bolted top bonnet, twin rising-stem yoke pillars & brass acme screw */
    F.ell(0, 0.78, -0.10, 0.28, 0.32, 0.30, 0, bz, 'bronze');
    F.cyl(0, 1.06, -0.10, 0.24, 0.055, 0, ir, 'metal');
    F.lathe(0, 1.11, -0.10, [[0.16, 0], [0.11, 0.12], [0.075, 0.20]], 0, bz, 'bronze', { nu: 16 });
    /* horizontal bevel-gear actuator shaft projecting forward to spoked brass handwheel at z = +0.40 */
    F.lathe(0, 1.16, -0.10, [[0.11, 0], [0.11, 0.10]], 0, br, 'metal', { nu: 16 });
    F.rod(0, 1.20, -0.10, 0, 1.20, 0.41, 0.032, br, 'metal');
    xwRing(F, 0, 1.20, 0.40, 0.41, 0.026, XW_X, XW_Y, br, 'metal', 24, 7);
    xwRing(F, 0, 1.20, 0.40, 0.14, 0.018, XW_X, XW_Y, gd, 'gold', 16, 6);
    xwDisc(F, 0, 1.20, 0.40, 0.065, 0.05, bz, 'bronze');
    for (let k = 0; k < 6; k++) {
      const a = (k / 6) * F.TAU;
      F.rod(0, 1.20, 0.40, Math.cos(a) * 0.39, 1.20 + Math.sin(a) * 0.39, 0.40, 0.016, br, 'metal');
    }
    F.rod(0.29, 1.20 + 0.29, 0.40, 0.29, 1.20 + 0.29, 0.48, 0.020, F.col('timberRoseDark'), 'wood');
    /* twin pig-tail copper Bourdon siphon loops & graduated brass pressure-gauge dials at y = 1.62 */
    for (const sx of [-0.40, 0.40]) {
      F.tube([
        [sx, 1.02, -0.10], [sx, 1.32, -0.16], [sx + 0.05, 1.38, -0.22],
        [sx - 0.05, 1.44, -0.16], [sx, 1.50, -0.20]
      ], 0.012, F.col('copperWarm'), 'metal', { seg: 7 });
      F.rod(sx, 1.63, -0.26, sx, 1.63, -0.18, 0.145, br, 'metal');
      F.decal(sx, 1.51, -0.174, 0.24, 0.24, 0, 'xanadu_w4_gauge_' + (sx < 0 ? 0 : 1), function (g, w, h) {
        g.fillStyle = F.css(F.col('pearl')); g.beginPath(); g.arc(w / 2, h / 2, w * 0.46, 0, Math.PI * 2); g.fill();
        g.strokeStyle = F.css(F.col('ink')); g.lineWidth = 2; g.stroke();
        for (let t = 0; t <= 10; t++) {
          const a = (0.75 + (t / 10) * 1.5) * Math.PI;
          g.beginPath();
          g.moveTo(w / 2 + Math.cos(a) * w * 0.33, h / 2 + Math.sin(a) * h * 0.33);
          g.lineTo(w / 2 + Math.cos(a) * w * 0.43, h / 2 + Math.sin(a) * h * 0.43);
          g.stroke();
        }
        g.strokeStyle = F.css(F.col('lacquerRed')); g.lineWidth = 2.6;
        const na = sx < 0 ? 1.85 * Math.PI : 1.35 * Math.PI;
        g.beginPath(); g.moveTo(w / 2, h / 2); g.lineTo(w / 2 + Math.cos(na) * w * 0.34, h / 2 + Math.sin(na) * h * 0.34); g.stroke();
      }, 'glass');
    }
    /* bronze drain bleed-cock & drip funnel at right side of plinth */
    F.tube([[0.38, 0.56, 0.12], [0.38, 0.48, 0.24], [0.38, 0.40, 0.24]], 0.016, br, 'metal', { seg: 6 });
  }
});

FURN({
  key: 'xanadu_common_two_lock_door', name: 'Iron bulkhead door of the two locks', culture: 'xanadu', tier: 'common', type: 'monument', setting: 'indoor',
  rooms: ['gatehouse deep', 'vault', 'guard'], anchor: 'wall', clearance: { front: 1.2 },
  materials: ['stone', 'metal', 'bronze', 'gold', 'lacquer'],
  w: 1.8, d: 0.42, h: 2.55, variants: 1,
  build: function (F) {
    const gr = F.col('granite'), sl = F.col('stoneSlate'), ir = F.col('iron');
    const bz = F.col('bronzeOld'), gd = F.col('gold'), br = F.col('brass');
    /* rusticated dressed-granite bore portal jambs & stepped lintel flush to z = -0.20 */
    for (const sx of [-0.74, 0.74]) {
      F.box(sx, 0, -0.01, 0.30, 2.28, 0.38, 0, gr, 'stone');
      for (let b = 0; b < 5; b++) F.box(sx, 0.12 + b * 0.44, 0.185, 0.26, 0.18, 0.02, 0, sl, 'stone');
    }
    F.box(0, 2.26, 0, 1.78, 0.18, 0.40, 0, gr, 'stone');
    F.box(0, 2.44, 0.01, 1.80, 0.10, 0.42, 0, sl, 'stone');
    /* Order Decree wheel keystone medallion on lintel */
    xwDisc(F, 0, 2.35, 0.205, 0.11, 0.03, gd, 'gold');
    /* recessed studded wrought-iron bulkhead leaf with 5 riveted cross-battens & massive pintle hinges */
    F.box(0, 0, -0.08, 1.22, 2.26, 0.14, 0, ir, 'metal');
    for (const y of [0.22, 0.68, 1.14, 1.60, 2.04]) {
      F.box(0, y, 0.0, 1.20, 0.065, 0.035, 0, F.shade(ir, -0.18), 'metal');
      for (let r = -3; r <= 3; r++) F.ball(r * 0.16, y + 0.032, 0.022, 0.016, br, 'metal');
    }
    for (const hy of [0.34, 1.17, 1.96]) {
      F.cyl(-0.59, hy, 0.03, 0.032, 0.14, 0, bz, 'bronze');
      F.box(-0.34, hy + 0.04, 0.02, 0.48, 0.055, 0.025, 0, bz, 'bronze');
    }
    /* THE TWO INDEPENDENT LOCKS:
       Upper (+x): Warden's verdigris-bronze ward-chest & full-width iron shoot-bolt
       Lower (-x): Rare-Deviser / Custodian's gilt-brass ward-chest & counter-thrown gold shoot-bolt */
    F.box(0.24, 1.34, 0.04, 0.34, 0.24, 0.09, 0, bz, 'bronze');
    xwDisc(F, 0.24, 1.46, 0.09, 0.065, 0.02, br, 'metal');
    F.rod(-0.56, 1.46, 0.05, 0.68, 1.46, 0.05, 0.026, br, 'metal');
    F.box(-0.24, 0.84, 0.04, 0.34, 0.24, 0.09, 0, gd, 'gold');
    xwDisc(F, -0.24, 0.96, 0.09, 0.065, 0.02, F.col('lacquerRed'), 'lacquer');
    F.rod(-0.68, 0.96, 0.05, 0.56, 0.96, 0.05, 0.026, F.col('goldDark'), 'gold');
    /* twin heavy drop-ring pull handles */
    for (const sx of [-0.26, 0.26]) xwRing(F, sx, 1.21, 0.06, 0.065, 0.012, XW_X, XW_Y, br, 'metal', 16, 6);
  }
});

FURN({
  key: 'xanadu_court_dulcimer_shrine', name: 'Shrine of the Damsel\'s dulcimer under a gilt canopy', culture: 'xanadu', tier: 'court', type: 'shrine', setting: 'indoor',
  rooms: ['damsel shrine', 'shrine', 'sanctum'], anchor: 'floor', clearance: { front: 1.1 },
  materials: ['lacquer', 'gold', 'timber', 'cloth', 'stone', 'metal', 'emissive'],
  w: 2.2, d: 1.6, h: 2.85, variants: 1,
  build: function (F) {
    const lq = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold'), gdd = F.col('goldDark');
    /* stepped marble & waisted red-lacquer Sumeru altar plinth with gilt lotus mouldings */
    F.box(0, 0, 0, 2.18, 0.16, 1.58, 0, F.col('marbleWhite'), 'stone');
    F.box(0, 0.16, 0, 1.98, 0.16, 1.38, 0, bk, 'lacquer');
    F.box(0, 0.32, 0, 1.76, 0.30, 1.16, 0, lq, 'lacquer');
    F.box(0, 0.62, 0, 1.94, 0.18, 1.34, 0, lq, 'lacquer');
    F.box(0, 0.78, 0, 1.98, 0.04, 1.38, 0, gd, 'gold');
    /* brocade altar-frontal decals on +z and -z */
    for (const sz of [-0.675, 0.675]) {
      F.decal(0, 0.26, sz, 1.44, 0.50, sz > 0 ? 0 : Math.PI, 'xanadu_w4_dulc_altar', function (g, w, h) {
        xwFramePaint(g, w, h, F.css(gd), F.css(lq), F.css(F.col('clothMaroon')));
        xwWheel8(g, w * 0.5, h * 0.5, h * 0.30, F.css(gd), 2.2);
      }, 'cloth');
    }
    /* saffron silk cushion & carved lotus cradle supporting the Relic Dulcimer of Mount Abora */
    F.pillow(0, 0.86, -0.04, 1.24, 0.09, 0.68, 0, F.col('clothSaffron'), 'cloth', { side: 0.45, puff: 0.4 });
    xwLotusBase(F, 0, 0.88, -0.04, 0.38, 0.14, gd, gdd);
    xwDulcimer(F, 0, 1.02, -0.04, 1.18, gd, 'gold', F.col('timberRoseLight'), gdd, F.col('ancientWhite'));
    for (const s of [-1, 1]) F.rod(s * 0.24, 1.16, 0.16, s * 0.36, 1.18, 0.34, 0.007, gd, 'gold');
    /* row of 5 sculpted gold butter-lamps along front ledge */
    for (let i = 0; i < 5; i++) {
      const lx = -0.68 + i * 0.34;
      F.lathe(lx, 0.82, 0.50, [[0.045, 0], [0.025, 0.04], [0.055, 0.08], [0.048, 0.10]], 0, gd, 'gold', { nu: 14 });
      F.ball(lx, 0.935, 0.50, 0.026, F.col('butter'), 'glow');
    }
    /* 4 red-lacquer columns with gilt lotus bases/capitals, silk corner valances & upturned-eave gilt pagoda roof */
    for (const sx of [-0.94, 0.94]) for (const sz of [-0.62, 0.62]) {
      F.lathe(sx, 0.16, sz, [[0.085, 0], [0.062, 0.10]], 0, gd, 'gold', { nu: 14 });
      F.cyl(sx, 0.26, sz, 0.052, 1.98, 0, lq, 'lacquer');
      F.lathe(sx, 2.20, sz, [[0.055, 0], [0.09, 0.08]], 0, gd, 'gold', { nu: 14 });
    }
    xwPagodaCanopy(F, 0, 2.28, 0, 2.18, 1.58, 0.56, lq, 'lacquer', gd, 'gold', gd, true);
    F.lamp(0, 1.12, 0.45, 0.5, 5);
  }
});

FURN({
  key: 'xanadu_court_empty_seat', name: 'The Khan\'s empty seat under its canopy', culture: 'xanadu', tier: 'court', type: 'monument', setting: 'indoor',
  rooms: ['sanctum', 'audience', 'shrine'], anchor: 'wall', clearance: { front: 1.6 },
  materials: ['stone', 'gold', 'lacquer', 'cloth', 'jade'],
  w: 2.6, d: 2.1, h: 3.5, variants: 1,
  build: function (F) {
    const gd = F.col('gold'), gdd = F.col('goldDark'), mar = F.col('marbleWhite'), mv = F.col('marbleVein'), lq = F.col('lacquerRed');
    /* wall-flush crimson & gilt palace reredos screen at z = -1.00 */
    F.box(0, 0, -1.01, 2.48, 2.86, 0.06, 0, lq, 'lacquer');
    /* 3-step white-marble dais (backs flush to z = -1.02) with gilt nosings & crimson runner */
    for (let i = 0; i < 3; i++) {
      const sw = 2.56 - i * 0.28, sd = 2.04 - i * 0.24, zc = -1.02 + sd / 2, y = i * 0.16;
      F.box(0, y, zc, sw, 0.16, sd, 0, i % 2 ? mv : mar, 'stone');
      F.box(0, y + 0.13, zc + sd / 2 - 0.015, sw, 0.03, 0.04, 0, gd, 'gold');
      F.box(0, y, zc + sd / 2 + 0.005, 0.96, 0.16, 0.012, 0, F.col('clothMaroon'), 'cloth');
    }
    /* waisted gilt throne base, untouched ivory-silk cushion, dragon-scroll armrests & maroon barrier cord */
    F.box(0, 0.48, -0.36, 1.66, 0.12, 1.06, 0, gdd, 'gold');
    F.box(0, 0.60, -0.36, 1.54, 0.28, 0.96, 0, gd, 'gold');
    xwJaliPanel(F, 0, 0.62, 0.125, 1.42, 0.24, 0.03, 8, 2, gdd, 'gold', lq, 'lacquer');
    F.pillow(0, 0.95, -0.36, 1.42, 0.14, 0.88, 0, F.col('silkCream'), 'cloth', { side: 0.45, puff: 0.48, round: 5 });
    for (const sx of [-0.74, 0.74]) {
      F.box(sx, 0.88, -0.36, 0.13, 0.38, 0.96, 0, lq, 'lacquer');
      F.box(sx, 1.26, -0.34, 0.15, 0.06, 1.02, 0, gd, 'gold');
      F.lathe(sx, 1.26, 0.14, [[0.06, 0], [0.075, 0.06], [0.04, 0.12]], 0, F.col('jade'), 'jade', { nu: 14 });
    }
    /* sagging crimson silk exclusion cord & central jade seal tassel barring the empty seat */
    F.tube([[-0.74, 1.28, 0.14], [-0.36, 1.15, 0.16], [0, 1.10, 0.17], [0.36, 1.15, 0.16], [0.74, 1.28, 0.14]], 0.014, F.col('clothMaroon'), 'cloth', { seg: 7 });
    xwDisc(F, 0, 1.04, 0.17, 0.048, 0.02, F.col('jade'), 'jade');
    /* high stepped cloud-scroll throne screen with 8-spoked Decree sunburst */
    F.box(0, 0.88, -0.84, 1.66, 1.52, 0.10, 0, lq, 'lacquer');
    F.decal(0, 0.98, -0.785, 1.46, 1.32, 0, 'xanadu_w4_empty_throne_back', function (g, w, h) {
      xwFramePaint(g, w, h, F.css(gd), F.css(lq), F.css(F.col('nightBlue')));
      xwWheel8(g, w * 0.5, h * 0.44, w * 0.26, F.css(gd), 3);
      for (let i = 0; i < 5; i++) xwAksara(g, (i + 0.65) * (w / 6), h * 0.76, w * 0.11, i, F.css(gd));
    }, 'cloth');
    /* 4 gilt dragon columns supporting an octagonal coffered pleasure-dome baldachin */
    for (const sx of [-1.06, 1.06]) for (const sz of [-0.88, 0.58]) {
      F.lathe(sx, 0.48, sz, [[0.10, 0], [0.07, 0.12]], 0, gd, 'gold', { nu: 16 });
      F.cyl(sx, 0.60, sz, 0.058, 2.12, 0, gd, 'gold');
      F.lathe(sx, 2.68, sz, [[0.06, 0], [0.11, 0.08]], 0, gd, 'gold', { nu: 16 });
    }
    xwPagodaCanopy(F, 0, 2.76, -0.14, 2.48, 1.82, 0.72, lq, 'lacquer', gd, 'gold', gd, true);
  }
});

FURN({
  key: 'xanadu_court_great_wheel', name: 'The Great Wheel (three men high, water-turned)', culture: 'xanadu', tier: 'court', type: 'shrine', setting: 'indoor',
  rooms: ['wheel house', 'sanctum', 'shrine'], anchor: 'floor', clearance: { front: 1.4, back: 1.4, left: 1.4, right: 1.4 },
  materials: ['stone', 'bronze', 'gold', 'lacquer', 'cloth', 'jade'],
  w: 2.8, d: 2.8, h: 5.4, variants: 1,
  build: function (F) {
    const gd = F.col('gold'), gdd = F.col('goldDark'), bz = F.col('bronzeOld'), lq = F.col('lacquerRed');
    const tq = F.col('turquoiseStone'), gr = F.col('granite');
    /* octagonal carved granite tailrace well-curb exposing bronze Pelton turbine wheel & penstock jet nozzle */
    F.frustum(0, 0, 0, 1.38, 1.32, 0.34, 0, gr, 'stone', 8);
    F.frustum(0, 0.34, 0, 1.22, 1.14, 0.24, 0, F.col('stoneSlate'), 'stone', 8);
    /* Pelton impulse buckets inside tailrace slot + bronze penstock feed-nozzle on +z */
    xwRing(F, 0, 0.42, 0, 0.72, 0.035, XW_X, XW_Z, bz, 'bronze', 20, 6);
    for (let b = 0; b < 12; b++) {
      const a = (b / 12) * F.TAU;
      F.box(Math.cos(a) * 0.76, 0.38, Math.sin(a) * 0.76, 0.12, 0.12, 0.08, -a, bz, 'bronze');
    }
    F.rod(0.42, 0.42, 1.28, 0.18, 0.42, 0.82, 0.075, bz, 'bronze');
    xwLotusBase(F, 0, 0.58, 0, 0.98, 0.34, gd, gdd);
    /* massive vertical bronze king-shaft & 3.3 m fluted bronze-and-gold Great Prayer Drum */
    F.cyl(0, 0.55, 0, 0.13, 4.15, 0, bz, 'bronze');
    F.lathe(0, 0.92, 0, [
      [0.96, 0], [1.01, 0.10], [0.98, 0.80], [1.02, 0.86],
      [0.98, 1.62], [1.02, 1.68], [0.98, 2.44], [1.02, 2.50], [0.96, 3.24]
    ], 0, gd, 'gold', { nu: 32, flute: { n: 24, amp: 0.022 } });
    /* repoussé red-lacquer & turquoise cabochon rings + 8 vertical Tocharian mantra calligraphy panels around drum */
    for (const y of [0.92, 1.72, 2.52, 3.32, 4.08]) {
      F.cyl(0, y, 0, 1.035, 0.08, 0, lq, 'lacquer');
      for (let j = 0; j < 12; j++) {
        const a = (j / 12) * F.TAU;
        F.ball(Math.cos(a) * 1.045, y + 0.04, Math.sin(a) * 1.045, 0.028, j % 2 ? tq : gd, j % 2 ? 'jade' : 'gold');
      }
    }
    for (const tierY of [1.06, 1.86, 2.66, 3.44]) {
      for (let p = 0; p < 8; p++) {
        const a = (p / 8) * F.TAU;
        xwAt(F, Math.sin(a) * 1.015, Math.cos(a) * 1.015, a, function () {
          F.decal(0, tierY, 0, 0.58, 0.60, 0, 'xanadu_w4_gw_mantra_' + (p % 2), function (g, w, h) {
            xwFramePaint(g, w, h, F.css(gd), F.css(lq), F.css(F.col('nightBlue')));
            xwAksara(g, w * 0.16, h * 0.12, w * 0.68, p + 1, F.css(gd));
          }, 'cloth');
        });
      }
    }
    /* 8 red-lacquer octagonal pavilion columns with gilt lotus capitals & monumental upturned-eave pagoda canopy */
    for (let i = 0; i < 8; i++) {
      const a = (i / 8) * F.TAU + Math.PI / 8, rC = 1.24;
      const cx = Math.cos(a) * rC, cz = Math.sin(a) * rC;
      F.lathe(cx, 0.34, cz, [[0.10, 0], [0.075, 0.12]], 0, gd, 'gold', { nu: 12 });
      F.cyl(cx, 0.46, cz, 0.068, 4.02, 0, lq, 'lacquer');
      F.lathe(cx, 4.44, cz, [[0.07, 0], [0.11, 0.08]], 0, gd, 'gold', { nu: 12 });
    }
    xwPagodaCanopy(F, 0, 4.52, 0, 2.74, 2.74, 0.86, lq, 'lacquer', gd, 'gold', gd, true);
  }
});

FURN({
  key: 'xanadu_court_master_wheel', name: 'Master wheel of the Hall of the Song', culture: 'xanadu', tier: 'court', type: 'shrine', setting: 'indoor',
  rooms: ['sanctum', 'wheel house', 'shrine'], anchor: 'floor', clearance: { front: 1.1, back: 1.1, left: 1.1, right: 1.1 },
  materials: ['stone', 'gold', 'lacquer', 'metal', 'cloth', 'jade'],
  w: 1.85, d: 1.85, h: 3.1, variants: 1,
  build: function (F) {
    const gd = F.col('gold'), gdd = F.col('goldDark'), lq = F.col('lacquerRed'), br = F.col('brass');
    /* octagonal white-marble plinth + lotus pedestal */
    F.frustum(0, 0, 0, 0.90, 0.84, 0.24, 0, F.col('marbleWhite'), 'stone', 8);
    xwLotusBase(F, 0, 0.24, 0, 0.52, 0.22, gd, gdd);
    F.cyl(0, 0.44, 0, 0.055, 2.24, 0, br, 'metal');
    /* 4 waist-height turned lacquer capstan push-bars with gilt dragon-head finials + revolution strike-bell */
    F.lathe(0, 0.92, 0, [[0.14, 0], [0.16, 0.08], [0.14, 0.16]], 0, gd, 'gold', { nu: 16 });
    for (let i = 0; i < 4; i++) {
      const a = (i / 4) * F.TAU, c = Math.cos(a), s = Math.sin(a);
      F.rod(c * 0.14, 1.00, s * 0.14, c * 0.82, 1.00, s * 0.82, 0.026, lq, 'lacquer');
      F.lathe(c * 0.84, 0.96, s * 0.84, [[0.036, 0], [0.024, 0.08]], 0, gd, 'gold', { nu: 12 });
    }
    /* fluted gilt Master Wheel drum (y = 1.16..2.44) with turquoise bosses & sound-grid mantra panels */
    F.lathe(0, 1.16, 0, [
      [0.50, 0], [0.53, 0.06], [0.51, 0.60], [0.535, 0.64], [0.51, 1.20], [0.53, 1.26]
    ], 0, gd, 'gold', { nu: 28, flute: { n: 20, amp: 0.025 } });
    for (const y of [1.16, 1.78, 2.38]) {
      F.cyl(0, y, 0, 0.545, 0.05, 0, lq, 'lacquer');
      for (let j = 0; j < 8; j++) {
        const a = (j / 8) * F.TAU;
        F.ball(Math.cos(a) * 0.552, y + 0.025, Math.sin(a) * 0.552, 0.020, F.col('turquoiseStone'), 'jade');
      }
    }
    for (let p = 0; p < 6; p++) {
      const a = (p / 6) * F.TAU;
      xwAt(F, Math.sin(a) * 0.525, Math.cos(a) * 0.525, a, function () {
        F.decal(0, 1.25, 0, 0.36, 0.48, 0, 'xanadu_w4_mw_mantra', function (g, w, h) {
          xwFramePaint(g, w, h, F.css(gd), F.css(lq), F.css(F.col('clothMaroon')));
          xwAksara(g, w * 0.16, h * 0.16, w * 0.68, 3, F.css(gd));
        }, 'cloth');
      });
    }
    /* 4 corner lacquer columns + bronze tally-bell + octagonal gilt pagoda canopy */
    for (const sx of [-0.74, 0.74]) for (const sz of [-0.74, 0.74]) {
      F.lathe(sx, 0.24, sz, [[0.075, 0], [0.055, 0.08]], 0, gd, 'gold', { nu: 12 });
      F.cyl(sx, 0.32, sz, 0.048, 2.22, 0, lq, 'lacquer');
      F.lathe(sx, 2.50, sz, [[0.05, 0], [0.08, 0.06]], 0, gd, 'gold', { nu: 12 });
    }
    F.lathe(0.62, 1.98, 0.62, [[0.065, 0], [0.045, 0.08], [0.015, 0.12]], 0, br, 'metal', { nu: 14 });
    xwPagodaCanopy(F, 0, 2.56, 0, 1.80, 1.80, 0.53, lq, 'lacquer', gd, 'gold', gd, true);
  }
});

FURN({
  key: 'xanadu_court_honey_altar', name: 'Offering altar of honey jars and comb', culture: 'xanadu', tier: 'court', type: 'altar', setting: 'indoor',
  rooms: ['offering hall', 'shrine', 'sanctum'], anchor: 'floor', clearance: { front: 1.0 },
  materials: ['lacquer', 'gold', 'ceramic', 'metal', 'food', 'cloth', 'emissive'],
  w: 2.1, d: 0.95, h: 1.38, variants: 1,
  build: function (F) {
    const lq = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold'), br = F.col('brass');
    /* Mughal-Yuan court offering table on 4 cabriole legs with upturned scroll-ends & saffron brocade frontal */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      xwCabLeg(F, sx * 0.92, 0, sz * 0.38, 0.80, sx, sz, 0.048, lq, 'lacquer', gd, 'gold');
    }
    F.box(0, 0.66, 0, 1.90, 0.14, 0.80, 0, bk, 'lacquer');
    F.box(0, 0.80, 0, 2.04, 0.055, 0.90, 0, lq, 'lacquer');
    for (const sx of [-1.01, 1.01]) F.beam(sx * 0.94, 0.83, 0, sx * 1.03, 0.89, 0, 0.08, 0.90, gd, 'gold');
    F.decal(0, 0.24, 0.415, 1.48, 0.54, 0, 'xanadu_w4_honey_frontal', function (g, w, h) {
      xwFramePaint(g, w, h, F.css(gd), F.css(lq), F.css(F.col('clothSaffron')));
      xwWheel8(g, w * 0.5, h * 0.5, h * 0.30, F.css(F.col('lacquerRed')), 2.2);
    }, 'cloth');
    /* central lotus tazza holding stacked golden honeycomb slabs under a suspended pierced-brass bee-cloche */
    F.lathe(0, 0.855, 0, [[0.14, 0], [0.08, 0.05], [0.28, 0.10], [0.29, 0.13]], 0, gd, 'gold', { nu: 22, lobes: { n: 12, amp: 0.05 } });
    for (let c = 0; c < 3; c++) F.frustum((c - 1) * 0.06, 0.98 + c * 0.045, (c % 2) * 0.03, 0.18 - c * 0.025, 0.16 - c * 0.025, 0.045, c * 0.4, F.col('honeyGold'), 'food', 6);
    for (let i = 0; i < 3; i++) {
      const a = (i / 3) * F.TAU + Math.PI / 6;
      F.tube([[Math.cos(a) * 0.27, 0.97, Math.sin(a) * 0.27], [Math.cos(a) * 0.25, 1.18, Math.sin(a) * 0.25], [Math.cos(a) * 0.14, 1.28, Math.sin(a) * 0.14]], 0.010, br, 'metal', { seg: 6 });
    }
    F.lathe(0, 1.16, 0, [[0.23, 0], [0.18, 0.10], [0.06, 0.17], [0.015, 0.215]], 0, gd, 'gold', { nu: 20, flute: { n: 12, amp: 0.05 } });
    /* 4 celadon & turquoise-glazed baluster honey jars with silk-tied lids + 2 butter lamps */
    for (const [jx, colJ] of [[-0.76, 'clayCeladon'], [-0.46, 'turquoiseStone'], [0.46, 'turquoiseStone'], [0.76, 'clayCeladon']]) {
      F.lathe(jx, 0.855, -0.06, [[0.075, 0], [0.125, 0.13], [0.105, 0.24], [0.068, 0.29], [0.085, 0.32]], 0, F.col(colJ), 'ceramic', { nu: 18 });
      F.lathe(jx, 1.175, -0.06, [[0.09, 0], [0.06, 0.045], [0.02, 0.07]], 0, gd, 'gold', { nu: 14 });
    }
    for (const lx of [-0.62, 0.62]) {
      F.lathe(lx, 0.855, 0.26, [[0.045, 0], [0.06, 0.06]], 0, gd, 'gold', { nu: 12 });
      F.ball(lx, 0.93, 0.26, 0.025, F.col('butter'), 'glow');
    }
  }
});

FURN({
  key: 'xanadu_court_milk_altar', name: 'Offering altar of milk bowls and churn', culture: 'xanadu', tier: 'court', type: 'altar', setting: 'indoor',
  rooms: ['offering hall', 'shrine', 'sanctum'], anchor: 'floor', clearance: { front: 1.0 },
  materials: ['lacquer', 'gold', 'jade', 'timber', 'metal', 'glass', 'cloth'],
  w: 2.1, d: 0.95, h: 1.45, variants: 1,
  build: function (F) {
    const lq = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold'), br = F.col('brass');
    /* matching court offering altar on 4 cabriole legs with ivory-silk frontal */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      xwCabLeg(F, sx * 0.92, 0, sz * 0.38, 0.80, sx, sz, 0.048, lq, 'lacquer', gd, 'gold');
    }
    F.box(0, 0.66, 0, 1.90, 0.14, 0.80, 0, bk, 'lacquer');
    F.box(0, 0.80, 0, 2.04, 0.055, 0.90, 0, lq, 'lacquer');
    for (const sx of [-1.01, 1.01]) F.beam(sx * 0.94, 0.83, 0, sx * 1.03, 0.89, 0, 0.08, 0.90, gd, 'gold');
    F.decal(0, 0.24, 0.415, 1.48, 0.54, 0, 'xanadu_w4_milk_frontal', function (g, w, h) {
      xwFramePaint(g, w, h, F.css(gd), F.css(F.col('azureBlue')), F.css(F.col('silkCream')));
      xwWheel8(g, w * 0.5, h * 0.5, h * 0.30, F.css(gd), 2.2);
    }, 'cloth');
    /* 5 stemmed jade & gold lotus-chalices brimming with sacred white milk + silver ceremonial ewer */
    for (let i = 0; i < 5; i++) {
      const bx = -0.82 + i * 0.27, isJade = i % 2 === 1;
      F.lathe(bx, 0.855, 0.08, [
        [0.055, 0], [0.028, 0.035], [0.105, 0.085], [0.125, 0.135]
      ], 0, isJade ? F.col('jade') : gd, isJade ? 'jade' : 'gold', { nu: 18, double: true, lobes: { n: 10, amp: 0.05 } });
      F.cyl(bx, 0.975, 0.08, 0.112, 0.014, 0, F.col('milkCream'), 'glass');
    }
    F.lathe(-0.22, 0.855, -0.20, [[0.07, 0], [0.115, 0.11], [0.048, 0.24], [0.068, 0.29]], 0, F.col('ancientWhite'), 'metal', { nu: 18 });
    F.tube([[-0.13, 0.98, -0.20], [-0.04, 1.09, -0.20]], 0.012, gd, 'gold', { seg: 6 });
    /* tall Tibetan/Xanadu rosewood ritual milk-churn (+x = +0.68) bound with 3 repoussé brass hoops & dasher plunger */
    F.lathe(0.68, 0.855, -0.02, [[0.165, 0], [0.155, 0.20], [0.138, 0.40], [0.148, 0.43]], 0, F.col('timberRose'), 'wood', { nu: 20 });
    for (const [hy, hr] of [[0.90, 0.165], [1.06, 0.153], [1.22, 0.145]]) F.cyl(0.68, hy, -0.02, hr, 0.028, 0, gd, 'gold');
    F.lathe(0.68, 1.28, -0.02, [[0.145, 0], [0.05, 0.035]], 0, lq, 'lacquer', { nu: 16 });
    F.rod(0.68, 1.30, -0.02, 0.68, 1.445, -0.02, 0.018, F.col('timberRoseLight'), 'wood');
    F.rod(0.61, 1.43, -0.02, 0.75, 1.43, -0.02, 0.014, gd, 'gold');
  }
});

FURN({
  key: 'xanadu_court_reliquary_wall', name: 'Wall of glazed reliquary niches', culture: 'xanadu', tier: 'court', type: 'shrine', setting: 'indoor',
  rooms: ['ancestors hall', 'shrine', 'founders', 'treasury'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['lacquer', 'glass', 'gold', 'cloth', 'jade'],
  w: 2.8, d: 0.52, h: 2.55, variants: 1,
  build: function (F) {
    const lq = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold'), gdd = F.col('goldDark');
    /* full black-lacquer back-wall at z = -0.22 + molded plinth & overhanging bracketed temple cornice */
    F.box(0, 0, -0.22, 2.78, 2.48, 0.07, 0, bk, 'lacquer');
    F.box(0, 0, 0, 2.80, 0.22, 0.50, 0, bk, 'lacquer');
    F.box(0, 0.19, 0.01, 2.80, 0.035, 0.51, 0, gd, 'gold');
    for (let r = 0; r <= 3; r++) F.box(0, 0.22 + r * 0.70, -0.01, 2.76, 0.05, 0.46, 0, lq, 'lacquer');
    for (let c = 0; c <= 4; c++) F.box(-1.35 + c * 0.675, 0.22, -0.01, 0.055, 2.15, 0.46, 0, lq, 'lacquer');
    F.box(0, 2.37, 0, 2.78, 0.09, 0.50, 0, lq, 'lacquer');
    F.box(0, 2.46, 0.01, 2.80, 0.08, 0.52, 0, gd, 'gold');
    /* 12 arched glazed ancestor niches, each housing a sculpted gilt chorten-stupa or jade reliquary urn + name plaque */
    for (let r = 0; r < 3; r++) for (let c = 0; c < 4; c++) {
      const x = -1.0125 + c * 0.675, y = 0.27 + r * 0.70;
      /* brocade niche backcloth + trefoil gilt arch frame */
      F.box(x, y, -0.17, 0.56, 0.62, 0.015, 0, (r + c) % 2 ? F.col('clothMaroon') : F.col('nightBlue'), 'cloth');
      xwArc(F, x, y + 0.46, 0.21, 0.24, 0.014, 0, Math.PI, XW_X, XW_Y, gd, 'gold', 12, 5);
      /* silk lotus pad + sculpted chorten stupa (even) or jade-and-gold funerary urn (odd) */
      F.pillow(x, y + 0.035, -0.01, 0.34, 0.05, 0.28, 0, F.col('clothSaffron'), 'cloth', { puff: 0.35 });
      if ((r + c) % 2 === 0) {
        F.box(x, y + 0.06, -0.01, 0.20, 0.08, 0.20, 0, gdd, 'gold');
        F.lathe(x, y + 0.14, -0.01, [
          [0.09, 0], [0.115, 0.10], [0.095, 0.18], [0.045, 0.22],
          [0.06, 0.28], [0.035, 0.38], [0.01, 0.46]
        ], 0, gd, 'gold', { nu: 16 });
      } else {
        F.lathe(x, y + 0.06, -0.01, [
          [0.07, 0], [0.115, 0.12], [0.095, 0.24], [0.055, 0.30], [0.075, 0.34], [0.02, 0.42]
        ], 0, F.col('jade'), 'jade', { nu: 16 });
        F.cyl(x, y + 0.18, -0.01, 0.112, 0.025, 0, gd, 'gold');
      }
      /* clear glass casement pane & inscribed ancestor name-plate */
      F.box(x, y + 0.01, 0.20, 0.58, 0.62, 0.018, 0, F.col('glassClear'), 'glass');
      F.decal(x, y - 0.045, 0.226, 0.30, 0.045, 0, 'xanadu_w4_rel_tag', function (g, w, h) {
        g.fillStyle = F.css(gd); g.fillRect(0, 0, w, h);
        for (let k = 0; k < 4; k++) xwAksara(g, 6 + k * (w - 12) / 4, 2, h - 4, k + 1, F.css(F.col('lacquerBlack')));
      }, 'gold');
    }
  }
});

/* ======================================================================
   The House of the Tempest (settlements/strongwall/tempest FURNITURE.md, 14 pieces; Wave 4).
   ====================================================================== */
FURN({
  key: 'xanadu_arms_arrow_bin', name: 'Slatted bin of violet-fletched arrow sheaves', culture: 'xanadu', tier: 'common', type: 'weapon', setting: 'both',
  rooms: ['armoury', 'quiver house', 'guard', 'archery', 'towers'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'lacquer', 'metal', 'cloth', 'rope', 'gold'],
  w: 1.1, d: 0.65, h: 1.05, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), lt = F.col('timberRoseLight');
    const vl = F.col('violetStorm'), ir = F.col('iron'), br = F.col('brass'), gd = F.col('gold');
    /* iron-shod corner posts, raised floor grate & 3-rail slatted armoury bin with internal 2x3 dividers */
    for (const sx of [-0.50, 0.50]) for (const sz of [-0.28, 0.28]) {
      F.box(sx, 0, sz, 0.075, 0.68, 0.075, 0, dk, 'wood');
      F.box(sx, 0, sz, 0.085, 0.08, 0.085, 0, ir, 'metal');
      F.box(sx, 0.62, sz, 0.085, 0.06, 0.085, 0, br, 'metal');
    }
    F.box(0, 0.08, 0, 1.02, 0.04, 0.58, 0, dk, 'wood');
    for (const y of [0.20, 0.40, 0.60]) {
      for (const sz of [-0.29, 0.29]) F.box(0, y, sz, 1.06, 0.055, 0.03, 0, wd, 'wood');
      for (const sx of [-0.51, 0.51]) F.box(sx, y, 0, 0.03, 0.055, 0.58, 0, wd, 'wood');
    }
    F.box(0, 0.12, 0, 0.98, 0.52, 0.025, 0, dk, 'wood');
    for (const dx of [-0.17, 0.17]) F.box(dx, 0.12, 0, 0.025, 0.52, 0.54, 0, dk, 'wood');
    /* Violet Storm squadron plaque on front rail */
    F.decal(0, 0.36, 0.312, 0.32, 0.24, 0, 'xanadu_w4_arrowbin_badge', function (g, w, h) {
      xwFramePaint(g, w, h, F.css(gd), F.css(dk), F.css(vl));
      xwWheel8(g, w * 0.5, h * 0.5, h * 0.30, F.css(gd), 2);
    }, 'lacquer');
    /* 6 bound war-sheaves of fanned birch arrows with violet & white goose-feather fletchings (tips down) */
    for (let r = 0; r < 2; r++) for (let c = 0; c < 3; c++) {
      const cx = -0.33 + c * 0.33, cz = -0.14 + r * 0.28;
      xwRing(F, cx, 0.54, cz, 0.072, 0.012, XW_X, XW_Z, F.col('sinewTan'), 'rope', 14, 5);
      for (let a = 0; a < 9; a++) {
        const ang = (a / 9) * F.TAU, rad0 = 0.035, rad1 = 0.068 + (a % 2) * 0.015;
        const x0 = cx + Math.cos(ang) * rad0, z0 = cz + Math.sin(ang) * rad0;
        const x1 = cx + Math.cos(ang) * rad1, z1 = cz + Math.sin(ang) * rad1;
        const hTop = 0.98 + ((a + r + c) % 3) * 0.022;
        F.rod(x0, 0.12, z0, x1, hTop, z1, 0.006, lt, 'wood');
        F.cyl(x1, hTop - 0.13, z1, 0.016, 0.11, 0, (a + r + c) % 2 ? vl : F.col('pearl'), 'cloth');
      }
    }
  }
});

FURN({
  key: 'xanadu_arms_bow_form', name: 'Composite bow lashed to its curing form', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['bow loft', 'bowyers', 'workshop'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'lacquer', 'hide', 'rope', 'bone', 'ceramic', 'metal'],
  w: 1.5, d: 0.48, h: 1.25, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), lt = F.col('timberRoseLight');
    /* mortised twin-upright bowyer's curing stand with tool shelf at y = 0.24 */
    for (const sx of [-0.56, 0.56]) {
      F.box(sx, 0, 0, 0.10, 0.07, 0.44, 0, dk, 'wood');
      for (const sz of [-1, 1]) F.beam(sx, 0.07, sz * 0.19, sx, 0.30, sz * 0.05, 0.055, 0.05, wd, 'wood');
      F.box(sx, 0.07, 0, 0.08, 1.08, 0.08, 0, dk, 'wood');
    }
    F.box(0, 0.24, 0, 1.22, 0.04, 0.30, 0, wd, 'wood');
    F.box(0, 0.62, 0, 1.20, 0.06, 0.09, 0, dk, 'wood');
    /* glue pot, wooden mallet & raw water-buffalo horn strips on bottom shelf */
    F.lathe(-0.32, 0.28, 0, [[0.06, 0], [0.09, 0.08], [0.065, 0.15]], 0, F.col('clayCeladon'), 'ceramic', { nu: 14 });
    F.rod(0.08, 0.30, -0.06, 0.44, 0.31, 0.05, 0.016, F.col('hornDark'), 'bone');
    F.rod(0.10, 0.30, 0.06, 0.42, 0.31, -0.04, 0.016, F.col('hornDark'), 'bone');
    F.rod(-0.14, 0.31, 0.04, -0.02, 0.31, 0.04, 0.036, lt, 'wood');
    /* two reflexed wooden curing jigs (lower y = 0.54, upper y = 0.90) clamping C-reflexed horn-sinew composite bows */
    for (const [yo, zo] of [[0.54, -0.06], [0.90, 0.06]]) {
      const jigPts = [];
      for (let i = 0; i <= 14; i++) {
        const u = -0.68 + (i / 14) * 1.36;
        const arch = (-0.12 * Math.cos(Math.abs(u / 0.68) * Math.PI * 1.15) + 0.18 * Math.pow(Math.abs(u / 0.68), 2.4));
        jigPts.push([u, yo + arch, zo]);
      }
      F.tube(jigPts, 0.034, wd, 'wood', { seg: 8 });
      xwReflexBow(F, 0, yo + 0.055, zo, 0.68, 0.10, false, F.col('hornDark'), F.col('sinewTan'), F.col('lacquerRed'), lt, F.col('sinewTan'));
      /* 9 tourniquet cord lashings & hardwood tightening wedges along the form */
      for (let k = -4; k <= 4; k++) {
        const u = k * 0.145, au = Math.abs(u / 0.68);
        const yw = yo + (-0.12 * Math.cos(au * Math.PI * 1.15) + 0.18 * Math.pow(au, 2.4)) + 0.025;
        xwRing(F, u, yw, zo, 0.046, 0.008, XW_Y, XW_Z, F.col('sinewTan'), 'rope', 10, 5);
        F.box(u, yw + 0.032, zo, 0.035, 0.018, 0.06, 0, lt, 'wood');
      }
    }
  }
});

FURN({
  key: 'xanadu_arms_bow_rack', name: 'Wall rack of strung recurve bows and quivers', culture: 'xanadu', tier: 'common', type: 'weapon', setting: 'indoor',
  rooms: ['armoury', 'company hall', 'bow hall', 'blade room', 'bow loft'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'lacquer', 'bone', 'hide', 'cloth', 'metal', 'gold', 'rope'],
  w: 1.7, d: 0.38, h: 1.85, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), lt = F.col('timberRoseLight');
    const vl = F.col('violetStorm'), gd = F.col('gold'), br = F.col('brass');
    /* framed wainscot backboard flush to z = -0.17 + scalloped peg rails & Violet Storm crest frieze */
    F.box(0, 0.12, -0.16, 1.66, 1.68, 0.045, 0, dk, 'wood');
    for (const sx of [-0.79, 0.79]) F.box(sx, 0, -0.03, 0.075, 1.82, 0.28, 0, dk, 'wood');
    F.box(0, 1.74, -0.02, 1.70, 0.09, 0.30, 0, vl, 'lacquer');
    F.box(0, 1.82, -0.01, 1.68, 0.03, 0.31, 0, gd, 'gold');
    /* 3 horizontally racked double-reflexed Mongol/Tocharian bows above + 3 embossed hourglass cavalry quivers below */
    for (let i = 0; i < 3; i++) {
      const yBow = 1.18 + i * 0.22;
      for (const px of [-0.46, 0.46]) F.rod(px, yBow - 0.02, -0.14, px, yBow + 0.01, 0.08, 0.014, br, 'metal');
      xwReflexBow(F, 0, yBow, 0.03, 0.72, 0.08, true, F.col('hornDark'), F.col('sinewTan'), F.col('lacquerRed'), lt, F.col('sinewTan'));
    }
    for (let q = 0; q < 3; q++) {
      const qx = -0.50 + q * 0.50;
      /* violet silk suspension baldric straps from brass hooks */
      F.ball(qx, 0.98, -0.12, 0.018, br, 'metal');
      for (const s of [-1, 1]) F.rod(qx, 0.98, -0.12, qx + s * 0.06, 0.76, 0.02, 0.008, vl, 'cloth');
      /* sculpted Tibetan/Mongol waisted leather quiver with gilt throat & chape + fanned violet arrows + bowcase flap */
      F.lathe(qx, 0.20, 0.02, [
        [0.055, 0], [0.068, 0.14], [0.052, 0.32], [0.078, 0.54], [0.085, 0.58]
      ], 0, wd, 'hide', { nu: 16 });
      F.cyl(qx, 0.20, 0.02, 0.062, 0.04, 0, gd, 'gold');
      F.cyl(qx, 0.50, 0.02, 0.060, 0.03, 0, br, 'metal');
      F.cyl(qx, 0.74, 0.02, 0.086, 0.04, 0, gd, 'gold');
      for (let a = 0; a < 6; a++) {
        const ang = (a / 6) * F.TAU, ax = qx + Math.cos(ang) * 0.035, az = 0.02 + Math.sin(ang) * 0.035;
        F.rod(ax, 0.76, az, ax + Math.cos(ang) * 0.02, 0.94, az + Math.sin(ang) * 0.02, 0.005, lt, 'wood');
        F.cyl(ax + Math.cos(ang) * 0.015, 0.84, az + Math.sin(ang) * 0.015, 0.014, 0.09, 0, a % 2 ? vl : F.col('pearl'), 'cloth');
      }
    }
  }
});

FURN({
  key: 'xanadu_arms_fletching_bench', name: 'Fletcher\'s bench with feather box and glue brazier', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['bowyers', 'workshop'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'metal', 'ceramic', 'cloth', 'rope', 'emissive'],
  w: 1.8, d: 0.82, h: 1.18, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), lt = F.col('timberRoseLight');
    const vl = F.col('violetStorm'), ir = F.col('iron'), br = F.col('brass');
    /* mortised heavy bowyer's workbench with lower planked shelf & wooden bench-vise */
    for (const sx of [-0.80, 0.80]) {
      for (const sz of [-0.34, 0.34]) F.box(sx, 0, sz, 0.085, 0.78, 0.085, 0, dk, 'wood');
      F.box(sx, 0.22, 0, 0.065, 0.06, 0.68, 0, dk, 'wood');
    }
    F.box(0, 0.22, 0, 1.58, 0.035, 0.56, 0, wd, 'wood');
    F.box(0, 0.78, 0, 1.78, 0.07, 0.80, 0, wd, 'wood');
    F.box(0, 0.85, -0.37, 1.78, 0.09, 0.05, 0, dk, 'wood'); /* tool-stop lip */
    /* wooden front leg-vise & bundles of seasoned birch shafts on lower shelf */
    F.box(-0.56, 0.36, 0.37, 0.14, 0.48, 0.05, 0, dk, 'wood');
    F.rod(-0.56, 0.66, 0.34, -0.56, 0.66, 0.40, 0.022, lt, 'wood');
    for (const bz of [-0.14, 0.12]) {
      F.rod(-0.62, 0.335, bz, 0.32, 0.335, bz, 0.072, lt, 'wood');
      for (const bx of [-0.45, 0.15]) xwRing(F, bx, 0.335, bz, 0.076, 0.01, XW_Y, XW_Z, F.col('sinewTan'), 'rope', 12, 5);
    }
    /* (-x): compartmentalized hinged feather-sorting chest overflowing with violet & white goose pinions */
    F.box(-0.56, 0.85, -0.10, 0.48, 0.11, 0.34, 0, dk, 'wood');
    F.box(-0.56, 0.96, -0.27, 0.48, 0.21, 0.025, -0.15, wd, 'wood');
    for (let p = 0; p < 3; p++) {
      const px = -0.71 + p * 0.15;
      if (p < 2) F.box(px + 0.075, 0.86, -0.10, 0.02, 0.10, 0.30, 0, wd, 'wood');
      for (let f = 0; f < 4; f++) {
        F.ell(px, 0.96, -0.18 + f * 0.06, 0.045, 0.015, 0.09, 0.2 * (f - 1.5), p === 1 ? F.col('pearl') : vl, 'cloth');
      }
    }
    /* (centre): brass-indexed wooden fletching jig holding an arrow in progress + 6 finished arrows & drawknife */
    for (const jx of [-0.16, 0.18]) F.box(jx, 0.85, 0.04, 0.04, 0.15, 0.12, 0, dk, 'wood');
    F.rod(-0.22, 0.96, 0.04, 0.26, 0.96, 0.04, 0.007, lt, 'wood');
    F.box(0.14, 0.95, 0.04, 0.12, 0.04, 0.03, 0, br, 'metal');
    for (let i = 0; i < 6; i++) {
      const az = -0.26 + i * 0.045;
      F.rod(-0.18, 0.86, az, 0.34, 0.86, az, 0.006, lt, 'wood');
      F.rod(-0.18, 0.862, az, -0.10, 0.862, az, 0.013, i % 2 ? vl : F.col('pearl'), 'cloth');
    }
    /* (+x): 3-legged iron charcoal brazier warming a double-boiled celadon fish-glue pot + brush */
    F.lathe(0.58, 0.85, -0.06, [[0.11, 0], [0.145, 0.08], [0.135, 0.16]], 0, ir, 'metal', { nu: 16, double: true });
    F.cyl(0.58, 0.99, -0.06, 0.115, 0.025, 0, F.col('ember'), 'glow');
    F.lathe(0.58, 1.01, -0.06, [[0.065, 0], [0.095, 0.07], [0.075, 0.14]], 0, F.col('clayCeladon'), 'ceramic', { nu: 16 });
    F.rod(0.58, 1.08, -0.06, 0.65, 1.175, 0.0, 0.007, lt, 'wood');
    F.lamp(0.58, 1.02, -0.06, 0.25, 3);
  }
});

FURN({
  key: 'xanadu_arms_saddle_rack', name: 'Cavalry saddle rack with violet shabracks', culture: 'xanadu', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['stable', 'armoury', 'store'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'hide', 'cloth', 'metal', 'gold'],
  w: 1.8, d: 0.65, h: 1.75, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), vl = F.col('violetStorm');
    const gd = F.col('gold'), br = F.col('brass'), ir = F.col('iron');
    /* paneled timber tack-wall flush to z = -0.29 + end standards & blanket-drying rail below */
    F.box(0, 0, -0.28, 1.78, 1.72, 0.055, 0, dk, 'wood');
    for (const sx of [-0.84, 0.84]) {
      F.box(sx, 0, -0.04, 0.075, 1.74, 0.52, 0, dk, 'wood');
      F.beam(sx, 0.16, 0.20, sx, 0.58, -0.24, 0.055, 0.055, wd, 'wood');
    }
    F.rod(-0.84, 0.48, 0.06, 0.84, 0.48, 0.06, 0.026, wd, 'wood');
    /* two cantilevered peaked saddle-trees (-0.42, +0.42) each dressed with full Tempest warhorse tack */
    for (const sx of [-0.42, 0.42]) {
      F.beam(sx, 1.12, -0.26, sx, 1.16, 0.26, 0.12, 0.10, dk, 'wood');
      F.beam(sx, 0.88, -0.26, sx, 1.14, 0.10, 0.065, 0.065, dk, 'wood');
      /* quilted violet-silk shabrack saddle-cloth with embroidered gold border & corner tassels */
      for (const side of [-1, 1]) {
        F.box(sx + side * 0.23, 0.86, 0.01, 0.08, 0.34, 0.52, side * 0.05, vl, 'cloth');
        F.decal(sx + side * 0.275, 0.88, 0.01, 0.48, 0.30, side > 0 ? Math.PI / 2 : -Math.PI / 2, 'xanadu_w4_shabrack', function (g, w, h) {
          xwFramePaint(g, w, h, F.css(gd), F.css(F.col('lacquerRed')), F.css(vl));
          xwWheel8(g, w * 0.5, h * 0.5, h * 0.28, F.css(gd), 2);
        }, 'cloth');
      }
      /* sculpted padded leather seat, high gilt-bound Mongol pommel (+z) & cantle (-z) arches */
      F.pillow(sx, 1.24, 0.03, 0.38, 0.10, 0.40, 0, wd, 'hide', { puff: 0.5 });
      F.lathe(sx, 1.24, 0.21, [[0.15, 0], [0.13, 0.16], [0.06, 0.22]], 0, dk, 'hide', { nu: 12 });
      xwArc(F, sx, 1.28, 0.22, 0.14, 0.014, 0, Math.PI, XW_X, XW_Y, gd, 'gold', 12, 5);
      F.lathe(sx, 1.24, -0.13, [[0.16, 0], [0.14, 0.14], [0.07, 0.20]], 0, dk, 'hide', { nu: 12 });
      xwArc(F, sx, 1.28, -0.14, 0.15, 0.014, 0, Math.PI, XW_X, XW_Y, gd, 'gold', 12, 5);
      /* stirrup leathers & heavy cast-brass arch stirrups on both flanks */
      for (const side of [-1, 1]) {
        const stx = sx + side * 0.25;
        F.rod(stx, 1.18, 0.02, stx, 0.78, 0.02, 0.009, dk, 'hide');
        xwArc(F, stx, 0.71, 0.02, 0.055, 0.010, 0, Math.PI, XW_Z, XW_Y, br, 'metal', 10, 5);
        F.box(stx, 0.70, 0.02, 0.045, 0.015, 0.11, 0, br, 'metal');
      }
      /* iron bridle peg above with hung leather headstall, iron snaffle bit & reins + folded saddle-rug on lower rail */
      F.rod(sx, 1.62, -0.26, sx, 1.64, -0.10, 0.018, ir, 'metal');
      F.tube([[sx - 0.11, 1.62, -0.13], [sx - 0.13, 1.46, -0.13], [sx, 1.38, -0.12], [sx + 0.13, 1.46, -0.13], [sx + 0.11, 1.62, -0.13]], 0.012, dk, 'hide', { seg: 6 });
      F.rod(sx - 0.09, 1.47, -0.12, sx + 0.09, 1.47, -0.12, 0.008, ir, 'metal');
      F.pillow(sx, 0.34, 0.06, 0.48, 0.32, 0.12, 0, sx < 0 ? vl : F.col('clothSaffron'), 'cloth', { puff: 0.4 });
    }
  }
});

FURN({
  key: 'xanadu_common_alarm_gong', name: 'Great bronze alarm gong in its timber frame', culture: 'xanadu', tier: 'common', type: 'monument', setting: 'both',
  rooms: ['gatehouse', 'muster', 'watch', 'guard', 'court'], anchor: 'floor', clearance: { front: 1.0, back: 0.6 },
  materials: ['timber', 'lacquer', 'bronze', 'metal', 'gold', 'cloth', 'rope'],
  w: 1.55, d: 0.72, h: 2.05, variants: 1,
  build: function (F) {
    const lq = F.col('lacquerRed'), dk = F.col('timberRoseDark'), bz = F.col('bronzeOld');
    const br = F.col('brass'), gd = F.col('gold'), ir = F.col('iron');
    /* carved shoe-sills with cloud-scroll braces & red-lacquer columns */
    for (const sx of [-0.58, 0.58]) {
      F.box(sx, 0, 0, 0.14, 0.10, 0.68, 0, dk, 'wood');
      for (const sz of [-0.28, 0.28]) F.beam(sx, 0.10, sz, sx, 0.56, sz * 0.18, 0.07, 0.065, dk, 'wood');
      F.lathe(sx, 0.10, 0, [[0.08, 0], [0.062, 0.08]], 0, gd, 'gold', { nu: 12 });
      F.cyl(sx, 0.18, 0, 0.055, 1.48, 0, lq, 'lacquer');
    }
    /* pierced jali tie-beam, lower stretcher & upturned-eave pagoda roof hood */
    F.box(0, 0.18, 0, 1.12, 0.06, 0.08, 0, dk, 'wood');
    xwJaliPanel(F, 0, 1.46, 0, 1.12, 0.18, 0.08, 6, 2, lq, 'lacquer', gd, 'gold');
    xwPagodaCanopy(F, 0, 1.64, 0, 1.52, 0.68, 0.40, lq, 'lacquer', dk, 'wood', gd, true);
    /* twin iron chains suspending a concentric hammered-bronze war-gong (R = 0.45) with raised gilt boss & thunder-mantra ring */
    for (const sx of [-0.24, 0.24]) F.rod(sx, 1.46, 0, sx * 0.82, 1.24, 0, 0.011, ir, 'metal');
    F.rod(0, 0.88, -0.035, 0, 0.88, 0.035, 0.44, bz, 'bronze');
    xwRing(F, 0, 0.88, 0, 0.44, 0.038, XW_X, XW_Y, bz, 'bronze', 28, 7);
    xwRing(F, 0, 0.88, 0.036, 0.33, 0.014, XW_X, XW_Y, gd, 'gold', 24, 6);
    xwRing(F, 0, 0.88, -0.036, 0.33, 0.014, XW_X, XW_Y, gd, 'gold', 24, 6);
    F.ell(0, 0.88, 0, 0.13, 0.13, 0.075, 0, gd, 'gold');
    for (const sz of [-0.038, 0.038]) {
      F.decal(0, 0.64, sz, 0.48, 0.48, sz > 0 ? 0 : Math.PI, 'xanadu_w4_gong_face', function (g, w, h) {
        g.fillStyle = F.css(bz); g.fillRect(0, 0, w, h);
        g.strokeStyle = F.css(gd); g.lineWidth = 2; g.strokeRect(4, 4, w - 8, h - 8);
        for (let k = 0; k < 8; k++) {
          const a = (k / 8) * Math.PI * 2;
          xwAksara(g, w / 2 + Math.cos(a) * w * 0.32 - w * 0.07, h / 2 + Math.sin(a) * h * 0.32 - h * 0.07, w * 0.14, k, F.css(gd));
        }
      }, 'gold');
    }
    /* heavy padded crimson-leather striker mallet slung on silk cord from right post */
    F.tube([[0.58, 1.42, 0.06], [0.50, 1.08, 0.12], [0.42, 0.96, 0.14]], 0.008, F.col('tulReed'), 'rope', { seg: 6 });
    F.rod(0.50, 1.06, 0.12, 0.28, 0.86, 0.14, 0.018, dk, 'wood');
    F.ell(0.28, 0.86, 0.14, 0.065, 0.055, 0.055, 0, F.col('clothMaroon'), 'cloth');
  }
});

FURN({
  key: 'xanadu_common_beacon_basket', name: 'Iron beacon fire-basket on a stone pedestal', culture: 'xanadu', tier: 'common', type: 'brazier', setting: 'outdoor',
  rooms: ['beacon', 'watch', 'roof', 'towers'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'metal', 'timber', 'emissive'],
  w: 1.6, d: 1.15, h: 2.15, variants: 1,
  build: function (F) {
    const gr = F.col('granite'), sl = F.col('stoneSlate'), ir = F.col('iron'), wd = F.col('timberRoseDark');
    /* (-x = -0.28): battered coursed-granite watchtower beacon pier with slate drip-cap & iron corner straps */
    const bx = -0.28;
    F.box(bx, 0, 0, 0.96, 0.18, 0.96, 0, gr, 'stone');
    F.frustum(bx, 0.18, 0, 0.44, 0.36, 0.88, 0, gr, 'stone', 4);
    F.box(bx, 1.06, 0, 0.84, 0.10, 0.84, 0, sl, 'stone');
    /* wrought-iron cresset socket, 4 S-scroll gusset struts & 12-rib flared fire-basket with 3 riveted hoops */
    F.lathe(bx, 1.16, 0, [[0.14, 0], [0.065, 0.10], [0.065, 0.28], [0.18, 0.34]], 0, ir, 'metal', { nu: 14 });
    for (let i = 0; i < 4; i++) {
      const a = (i / 4) * F.TAU + Math.PI / 4;
      F.beam(bx + Math.cos(a) * 0.26, 1.16, Math.sin(a) * 0.26, bx + Math.cos(a) * 0.08, 1.42, Math.sin(a) * 0.08, 0.035, 0.035, ir, 'metal');
    }
    for (let r = 0; r < 12; r++) {
      const a = (r / 12) * F.TAU, c = Math.cos(a), s = Math.sin(a);
      F.tube([
        [bx + c * 0.18, 1.48, s * 0.18], [bx + c * 0.30, 1.70, s * 0.30],
        [bx + c * 0.38, 1.94, s * 0.38], [bx + c * 0.41, 2.02, s * 0.41]
      ], 0.015, ir, 'metal', { seg: 6 });
    }
    for (const [hy, hr] of [[1.52, 0.21], [1.74, 0.32], [1.96, 0.39]]) xwRing(F, bx, hy, 0, hr, 0.018, XW_X, XW_Z, ir, 'metal', 20, 6);
    /* stacked pitch-pine billets inside basket + glowing ember bed & sculpted multi-tongue flame plume */
    for (let k = 0; k < 5; k++) {
      const a = k * 0.62;
      F.rod(bx - Math.cos(a) * 0.22, 1.54 + k * 0.05, -Math.sin(a) * 0.22, bx + Math.cos(a) * 0.22, 1.62 + k * 0.05, Math.sin(a) * 0.22, 0.045, F.col('soot'), 'wood');
    }
    F.ell(bx, 1.60, 0, 0.24, 0.09, 0.24, 0, F.col('ember'), 'glow');
    F.lathe(bx, 1.62, 0, [[0.24, 0], [0.26, 0.14], [0.16, 0.34], [0.03, 0.50]], 0, F.col('flame'), 'glow', { nu: 16, lobes: { n: 5, amp: 0.18 } });
    /* (+x = +0.44): iron-staked fuel rack stacked with resinous pitch-pine logs + leaning iron fire-hook */
    for (const sz of [-0.36, 0.36]) for (const sx of [0.18, 0.70]) F.rod(sx, 0, sz, sx, 0.56, sz, 0.018, ir, 'metal');
    for (let row = 0; row < 3; row++) for (let col = 0; col < 3 - (row === 2 ? 1 : 0); col++) {
      const lx = 0.27 + col * 0.16 + (row === 2 ? 0.08 : 0), ly = 0.075 + row * 0.135;
      F.rod(lx, ly, -0.38, lx, ly, 0.38, 0.068, col % 2 ? wd : F.col('timberRose'), 'wood');
    }
    F.rod(0.14, 0.02, 0.42, -0.02, 1.12, 0.32, 0.015, ir, 'metal');
    F.lamp(bx, 1.88, 0, 0.75, 8);
  }
});

FURN({
  key: 'xanadu_common_mounting_block', name: 'Stepped granite cavalry mounting block', culture: 'xanadu', tier: 'common', type: 'bench', setting: 'outdoor',
  rooms: ['muster', 'maydan', 'stable', 'sally gate', 'court'], anchor: 'floor', clearance: { front: 0.7, left: 0.7 },
  materials: ['stone', 'metal', 'gold', 'rope'],
  w: 1.15, d: 0.85, h: 0.78, variants: 1,
  build: function (F) {
    const gr = F.col('granite'), sl = F.col('stoneSlate'), ir = F.col('iron'), gd = F.col('gold');
    /* 3-step monolithic ashlar cavalry block with overhanging chamfered slate treads & carved Violet-Wheel side relief */
    const steps = [[-0.37, 0.25], [0.0, 0.50], [0.37, 0.74]];
    for (let i = 0; i < 3; i++) {
      const sx = steps[i][0], sh = steps[i][1];
      F.box(sx, 0, 0, 0.38, sh, 0.78, 0, F.shade(gr, -i * 0.03), 'stone');
      F.box(sx, sh, 0, 0.40, 0.04, 0.82, 0, sl, 'stone');
    }
    for (const sz of [-0.395, 0.395]) {
      F.decal(0.18, 0.08, sz, 0.62, 0.38, sz > 0 ? 0 : Math.PI, 'xanadu_w4_mount_relief', function (g, w, h) {
        xwFramePaint(g, w, h, F.css(sl), F.css(gr), F.css(sl));
        xwWheel8(g, w * 0.5, h * 0.5, h * 0.32, F.css(gd), 2.2);
      }, 'stone');
    }
    /* wrought-iron boss & heavy mooring ring bolted into high end-face (+x) with knotted rawhide lead */
    xwDisc(F, 0.56, 0.46, 0, 0.065, 0.03, ir, 'metal');
    xwRing(F, 0.565, 0.40, 0, 0.055, 0.012, XW_Y, XW_Z, ir, 'metal', 14, 6);
    F.tube([[0.565, 0.35, 0], [0.55, 0.18, 0.06], [0.48, 0.03, 0.14]], 0.012, F.col('sinewTan'), 'rope', { seg: 6 });
  }
});

FURN({
  key: 'xanadu_court_oath_stone', name: 'The Oath Stone of the Tempest', culture: 'xanadu', tier: 'court', type: 'monument', setting: 'both',
  rooms: ['inner court', 'shrine', 'court'], anchor: 'floor', clearance: { front: 1.0, back: 0.6, left: 0.6, right: 0.6 },
  materials: ['stone', 'gold', 'cloth', 'emissive'],
  w: 1.1, d: 0.95, h: 1.18, variants: 1,
  build: function (F) {
    const gr = F.col('granite'), sl = F.col('stoneSlate'), gd = F.col('gold'), vl = F.col('violetStorm');
    /* two-stepped octagonal granite & lotus-carved altar plinth + 4 corner butter-lamps */
    F.box(0, 0, 0, 1.08, 0.12, 0.92, 0, gr, 'stone');
    F.box(0, 0.12, 0, 0.92, 0.10, 0.78, 0, F.shade(gr, -0.08), 'stone');
    for (const sx of [-0.42, 0.42]) for (const sz of [-0.34, 0.34]) {
      F.lathe(sx, 0.12, sz, [[0.04, 0], [0.055, 0.05]], 0, gd, 'gold', { nu: 12 });
      F.ball(sx, 0.185, sz, 0.022, F.col('butter'), 'glow');
    }
    /* tapered black-slate Oath Monolith with dark hand-polished palm hollow on crown & violet silk khatag sash */
    F.frustum(0, 0.22, 0, 0.38, 0.31, 0.90, 0, sl, 'stone', 4);
    F.ell(0, 1.125, 0, 0.26, 0.035, 0.24, 0, F.shade(sl, -0.28), 'stone');
    F.box(0, 0.94, 0, 0.66, 0.085, 0.66, 0, vl, 'cloth');
    F.box(0, 0.97, 0, 0.67, 0.025, 0.67, 0, gd, 'gold');
    /* 3D gilt lightning-struck 8-spoked Wheel on +z face + carved Tocharian oath inscription on -z/sides */
    xwRing(F, 0, 0.60, 0.355, 0.21, 0.018, XW_X, XW_Y, gd, 'gold', 24, 6);
    xwDisc(F, 0, 0.60, 0.355, 0.05, 0.025, gd, 'gold');
    for (let k = 0; k < 8; k++) {
      const a = (k / 8) * F.TAU;
      F.rod(0, 0.60, 0.355, Math.cos(a) * 0.20, 0.60 + Math.sin(a) * 0.20, 0.355, 0.012, gd, 'gold');
    }
    F.tube([[0.12, 0.84, 0.365], [-0.04, 0.64, 0.365], [0.06, 0.58, 0.365], [-0.14, 0.36, 0.365]], 0.015, F.col('flame'), 'gold', { seg: 6 });
    F.decal(0, 0.34, -0.358, 0.48, 0.50, Math.PI, 'xanadu_w4_oath_back', function (g, w, h) {
      xwFramePaint(g, w, h, F.css(gd), F.css(sl), F.css(sl));
      for (let r = 0; r < 3; r++) for (let c = 0; c < 3; c++) xwAksara(g, w * (0.12 + c * 0.26), h * (0.10 + r * 0.28), w * 0.22, r * 3 + c, F.css(gd));
    }, 'gold');
  }
});

FURN({
  key: 'xanadu_court_protector_pillar', name: 'Gonkhang pillar hung with old arms and silk scarves', culture: 'xanadu', tier: 'court', type: 'monument', setting: 'indoor',
  rooms: ['protectors', 'shrine', 'hall'], anchor: 'floor', clearance: { front: 0.6, back: 0.6, left: 0.6, right: 0.6 },
  materials: ['stone', 'lacquer', 'metal', 'cloth', 'gold', 'hide', 'bone', 'rope'],
  w: 1.25, d: 1.25, h: 3.4, variants: 1,
  build: function (F) {
    const lq = F.col('columnRed'), gd = F.col('gold'), gdd = F.col('goldDark'), ir = F.col('iron');
    const vl = F.col('violetStorm'), sf = F.col('clothSaffron');
    /* carved granite column-pad + lotus torus base + crimson temple pillar + multi-tier dougong bracket capital */
    F.box(0, 0, 0, 1.08, 0.18, 1.08, 0, F.col('granite'), 'stone');
    xwLotusBase(F, 0, 0.18, 0, 0.42, 0.22, gd, gdd);
    F.cyl(0, 0.40, 0, 0.31, 2.48, 0, lq, 'lacquer');
    F.box(0, 2.88, 0, 0.88, 0.16, 0.88, 0, lq, 'lacquer');
    F.box(0, 3.04, 0, 1.12, 0.18, 1.12, 0, gd, 'gold');
    F.box(0, 3.22, 0, 1.22, 0.18, 1.22, 0, lq, 'lacquer');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.box(sx * 0.44, 2.92, sz * 0.44, 0.16, 0.28, 0.16, 0, gd, 'gold');
    /* Tibetan gonkhang panoply lashed around mid-pillar:
       1. Laced black-lacquer & iron lamellar cuirass with shoulder pauldrons */
    F.lathe(0, 1.08, 0, [[0.40, 0], [0.38, 0.35], [0.41, 0.72]], 0, F.col('lacquerBlack'), 'hide', { nu: 20, flute: { n: 18, amp: 0.03 } });
    for (const y of [1.14, 1.32, 1.50, 1.68]) F.cyl(0, y, 0, 0.415, 0.038, 0, ir, 'metal');
    /* 2. Draped violet, saffron & ivory silk khatag offering scarves */
    F.cyl(0, 1.82, 0, 0.40, 0.16, 0, vl, 'cloth');
    F.cyl(0, 1.98, 0, 0.38, 0.12, 0, sf, 'cloth');
    for (const sx of [-0.28, 0.28]) F.tube([[sx, 1.96, 0.34], [sx * 1.15, 1.48, 0.42], [sx * 0.95, 0.92, 0.38]], 0.028, sx < 0 ? F.col('silkCream') : vl, 'cloth', { seg: 7 });
    /* 3. Fluted steel spangenhelm with gilt brow-band, cheek-plates & crimson yak-tail plume (+z, y = 2.20) */
    F.lathe(0, 2.18, 0.32, [[0.17, 0], [0.16, 0.14], [0.06, 0.24], [0.02, 0.28]], 0, ir, 'metal', { nu: 14, flute: { n: 8, amp: 0.04 } });
    F.cyl(0, 2.18, 0.32, 0.175, 0.03, 0, gd, 'gold');
    F.lathe(0, 2.46, 0.32, [[0.02, 0], [0.065, 0.10], [0.015, 0.20]], 0, F.col('clothMaroon'), 'cloth', { nu: 12 });
    /* 4. Bossed round iron cavalry targe shield & crossed curved shamshir sabres on +z; strung reflex bow on -z */
    xwDisc(F, 0, 1.46, 0.43, 0.27, 0.04, ir, 'metal');
    xwRing(F, 0, 1.46, 0.44, 0.26, 0.016, XW_X, XW_Y, gd, 'gold', 20, 6);
    F.ball(0, 1.46, 0.46, 0.06, gd, 'gold');
    for (const s of [-1, 1]) {
      F.tube([
        [s * 0.44, 1.02, 0.40], [s * 0.12, 1.44, 0.45], [-s * 0.22, 1.88, 0.42], [-s * 0.36, 2.12, 0.38]
      ], 0.016, F.col('ancientWhite'), 'metal', { seg: 7 });
      F.rod(-s * 0.30, 1.96, 0.40, -s * 0.16, 2.04, 0.40, 0.014, gd, 'gold');
    }
    xwAt(F, 0, -0.42, Math.PI, function () {
      xwReflexBow(F, 0, 1.56, 0, 0.52, 0.09, true, F.col('hornDark'), F.col('sinewTan'), lq, gd, F.col('sinewTan'));
    });
  }
});

FURN({
  key: 'xanadu_court_storm_banner', name: 'Banner of the Violet Storm on its lacquer stand', culture: 'xanadu', tier: 'court', type: 'banner', setting: 'indoor',
  rooms: ['shrine', 'banner hall', 'audience', 'war room'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['lacquer', 'gold', 'cloth', 'stone'],
  w: 1.1, d: 0.75, h: 2.75, variants: 1,
  build: function (F) {
    const lq = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold'), vl = F.col('violetStorm');
    /* stepped marble & carved red-lacquer cross-shoe stand with buttress brackets + brass-ringed mast & lightning-spear finial */
    F.box(0, 0, 0, 0.76, 0.09, 0.70, 0, F.col('marbleWhite'), 'stone');
    F.box(0, 0.09, 0, 0.54, 0.09, 0.50, 0, bk, 'lacquer');
    xwLotusBase(F, 0, 0.18, 0, 0.18, 0.14, gd, F.col('goldDark'));
    for (const sx of [-1, 1]) F.beam(sx * 0.24, 0.18, 0, sx * 0.05, 0.58, 0, 0.045, 0.05, lq, 'lacquer');
    F.cyl(0, 0.30, 0, 0.030, 2.24, 0, lq, 'lacquer');
    for (const y of [0.85, 1.65, 2.38]) F.cyl(0, y, 0, 0.038, 0.04, 0, gd, 'gold');
    F.lathe(0, 2.52, 0, [[0.05, 0], [0.025, 0.06], [0.055, 0.12], [0.008, 0.22]], 0, gd, 'gold', { nu: 14 });
    /* gilt dragon-end yardarm crossbar, corner silk tassels & rich double-sided Violet Storm silk banner decal */
    F.rod(-0.50, 2.38, 0.05, 0.50, 2.38, 0.05, 0.020, gd, 'gold');
    for (const sx of [-0.51, 0.51]) {
      F.lathe(sx, 2.35, 0.05, [[0.035, 0], [0.02, 0.06]], 0, gd, 'gold', { nu: 10 });
      F.rod(sx * 0.92, 2.36, 0.05, sx * 0.92, 1.92, 0.05, 0.008, gd, 'cloth');
      F.lathe(sx * 0.92, 1.80, 0.05, [[0.028, 0], [0.015, 0.12]], 0, F.col('clothSaffron'), 'cloth', { nu: 10 });
    }
    F.rod(-0.46, 0.62, 0.05, 0.46, 0.62, 0.05, 0.018, gd, 'gold'); /* weighted hem roller */
    F.decal(0, 0.63, 0.05, 0.88, 1.74, 0, 'xanadu_w4_storm_banner', function (g, w, h) {
      const m = xwFramePaint(g, w, h, F.css(gd), F.css(lq), F.css(vl));
      xwWheel8(g, w * 0.5, h * 0.45, w * 0.30, F.css(gd), 4);
      /* jagged golden thunderbolt striking diagonally through the Decree Wheel */
      g.fillStyle = F.css(F.col('flame'));
      g.beginPath();
      g.moveTo(w * 0.72, m + 12); g.lineTo(w * 0.44, h * 0.44); g.lineTo(w * 0.60, h * 0.44);
      g.lineTo(w * 0.26, h - m - 14); g.lineTo(w * 0.54, h * 0.52); g.lineTo(w * 0.38, h * 0.52);
      g.closePath(); g.fill();
      for (let i = 0; i < 3; i++) xwAksara(g, m + 12 + i * (w - 2 * m - 24) / 3, h * 0.80, w * 0.16, i + 4, F.css(gd));
    }, 'cloth');
  }
});

FURN({
  key: 'xanadu_training_horse_target', name: 'Mounted-archery track target on a post', culture: 'xanadu', tier: 'common', type: 'weapon', setting: 'outdoor',
  rooms: ['maydan', 'archery', 'yard'], anchor: 'floor', clearance: { front: 1.2 }, task: ['ranged-training'],
  materials: ['stone', 'timber', 'wicker', 'hide', 'cloth', 'metal'],
  w: 0.95, d: 0.85, h: 2.15, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), lt = F.col('timberRoseLight');
    /* dressed granite socket block, heavy braced gallows post & pitched rain-cap */
    F.box(0, 0, -0.04, 0.74, 0.18, 0.72, 0, F.col('granite'), 'stone');
    F.box(0, 0.18, -0.06, 0.13, 1.84, 0.13, 0, dk, 'wood');
    F.beam(0, 0.18, -0.36, 0, 1.16, -0.08, 0.08, 0.08, dk, 'wood');
    for (const sx of [-0.28, 0.28]) F.beam(sx, 0.18, -0.06, 0, 0.72, -0.06, 0.065, 0.065, dk, 'wood');
    F.hipRoof(0, 2.00, 0.02, 0.92, 0.14, 0.42, 0, wd, 'wood');
    /* thick coiled-straw boss set in pegged timber frame + painted hide target face + 3 feathered arrows in the gold! */
    F.box(0, 1.14, 0.03, 0.88, 0.86, 0.08, 0, wd, 'wood');
    F.rod(0, 1.57, 0.06, 0, 1.57, 0.16, 0.39, F.col('tulReed'), 'wicker');
    xwRing(F, 0, 1.57, 0.12, 0.395, 0.018, XW_X, XW_Y, dk, 'hide', 22, 6);
    F.decal(0, 1.18, 0.165, 0.78, 0.78, 0, 'xanadu_w4_horse_target', function (g, w, h) {
      xwFramePaint(g, w, h, F.css(dk), F.css(F.col('gold')), F.css(F.col('sinewTan')));
      const rings = [[0.42, 'violetStorm'], [0.31, 'silkCream'], [0.20, 'lacquerRed'], [0.09, 'gold']];
      for (let i = 0; i < rings.length; i++) {
        g.fillStyle = F.css(F.col(rings[i][1]));
        g.beginPath(); g.arc(w / 2, h / 2, w * rings[i][0], 0, Math.PI * 2); g.fill();
      }
      xwWheel8(g, w / 2, h / 2, w * 0.19, F.css(F.col('gold')), 2.2);
    }, 'cloth');
    for (const [ax, ay, dx, dy] of [[0.03, 1.59, 0.12, -0.05], [-0.07, 1.53, -0.09, -0.06], [0.11, 1.66, 0.15, 0.03]]) {
      F.rod(ax, ay, 0.15, ax + dx, ay + dy, 0.38, 0.007, lt, 'wood');
      F.rod(ax + dx * 0.72, ay + dy * 0.72, 0.31, ax + dx * 0.96, ay + dy * 0.96, 0.37, 0.014, F.col('violetStorm'), 'cloth');
    }
  }
});

FURN({
  key: 'xanadu_training_pell', name: 'Scarred sword-pell post in a sand kerb', culture: 'xanadu', tier: 'common', type: 'weapon', setting: 'outdoor',
  rooms: ['drill court', 'yard', 'maydan'], anchor: 'floor', clearance: { front: 1.0, back: 1.0, left: 1.0, right: 1.0 }, task: ['melee-training'],
  materials: ['stone', 'timber', 'rope', 'metal', 'hide'],
  w: 0.85, d: 0.85, h: 1.95, variants: 1,
  build: function (F) {
    const gr = F.col('granite'), dk = F.col('timberRoseDark'), wd = F.col('timberRose'), rp = F.col('tulReed');
    /* octagonal dressed-granite sand-pit kerb filled with raked golden-ochre footing sand */
    F.frustum(0, 0, 0, 0.42, 0.40, 0.14, 0, gr, 'stone', 8);
    F.cyl(0, 0.12, 0, 0.34, 0.03, 0, F.col('mapOchre'), 'stone');
    /* iron base-collar + turned anatomical hardwood pell (waist, chest, neck & helmeted head-knob) */
    F.cyl(0, 0.14, 0, 0.165, 0.08, 0, F.col('iron'), 'metal');
    F.lathe(0, 0.22, 0, [
      [0.145, 0], [0.145, 0.58], [0.125, 0.66], [0.155, 0.82],
      [0.155, 1.24], [0.095, 1.32], [0.135, 1.46], [0.125, 1.62], [0.04, 1.71]
    ], 0, wd, 'wood', { nu: 20 });
    /* coiled plaited-hemp striking bands & rawhide shoulder target pad + diagonal sword-cut scars */
    for (let c = 0; c < 7; c++) xwRing(F, 0, 0.90 + c * 0.032, 0, 0.158, 0.016, XW_X, XW_Z, rp, 'rope', 18, 6);
    for (let c = 0; c < 6; c++) xwRing(F, 0, 1.32 + c * 0.032, 0, 0.158, 0.016, XW_X, XW_Z, F.shade(rp, -0.10), 'rope', 18, 6);
    F.cyl(0, 1.68, 0, 0.138, 0.03, 0, F.col('iron'), 'metal');
    /* wooden practice shamshir leaning against the kerb */
    F.tube([[0.28, 0.14, 0.22], [0.20, 0.56, 0.18], [0.13, 0.96, 0.15]], 0.015, F.col('timberRoseLight'), 'wood', { seg: 6 });
    F.rod(0.11, 0.78, 0.11, 0.21, 0.76, 0.21, 0.012, dk, 'hide');
  }
});

FURN({
  key: 'xanadu_training_stance_stones', name: 'Stance stones worn with foot-hollows', culture: 'xanadu', tier: 'common', type: 'monument', setting: 'both',
  rooms: ['drill court', 'yard', 'school'], anchor: 'floor', clearance: { front: 0.4, back: 0.4 }, task: ['melee-training'],
  materials: ['stone', 'gold'],
  w: 2.8, d: 1.4, h: 0.16, variants: 1,
  build: function (F) {
    const gr = F.col('granite'), sl = F.col('stoneSlate'), gd = F.col('gold');
    /* mortared slate gravel-bed frame enclosing 6 heavy dressed granite Shaolin horse-stance slabs */
    F.box(0, 0, 0, 2.78, 0.05, 1.38, 0, F.shade(sl, -0.18), 'stone');
    for (const sz of [-0.66, 0.66]) F.box(0, 0, sz, 2.80, 0.11, 0.06, 0, gr, 'stone');
    for (const sx of [-1.37, 1.37]) F.box(sx, 0, 0, 0.06, 0.11, 1.26, 0, gr, 'stone');
    for (let r = 0; r < 2; r++) for (let c = 0; c < 3; c++) {
      const x = -0.88 + c * 0.88, z = -0.31 + r * 0.62;
      F.box(x, 0.05, z, 0.82, 0.085, 0.56, 0, F.shade(gr, ((r + c) % 2) * 0.05 - 0.02), 'stone');
      /* sculpted sole-and-heel foot depressions + gilt martial-form step-glyph diagram */
      for (const s of [-1, 1]) {
        const fx = x + s * 0.20, fz = z + (s * (r ? -1 : 1)) * 0.07, ang = s * 0.38;
        F.ell(fx, 0.132, fz - 0.03, 0.068, 0.018, 0.11, ang, F.shade(sl, -0.25), 'stone');
        F.ell(fx - s * 0.015, 0.132, fz + 0.08, 0.050, 0.016, 0.055, ang, F.shade(sl, -0.28), 'stone');
      }
      xwDisc(F, x, 0.138, z, 0.065, 0.012, gd, 'gold');
    }
  }
});

/* ======================================================================
   The Iridescent Order at Ōpal-Phōrḍ (5 pieces) & Erewhon Citadel additions (2 pieces; Wave 4).
   ====================================================================== */
FURN({
  key: 'xanadu_common_colour_chart_rack', name: 'Rack of silk colour charts of the divided light', culture: 'xanadu', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['colour library', 'library', 'study', 'lecture', 'school', 'hall'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'lacquer', 'cloth', 'gold', 'ceramic'],
  w: 1.9, d: 0.42, h: 2.05, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), tq = F.col('clothTurquoise'), gd = F.col('gold');
    const spec = ['ruby', 'ember', 'clothSaffron', 'viridianGreen', 'clothTurquoise', 'azureBlue', 'violetStorm', 'pearl'];
    /* wall-mounted rosewood & turquoise-lacquer lecture scroll gallery with lower pigment-jar shelf */
    F.box(0, 0.24, -0.18, 1.84, 1.72, 0.04, 0, dk, 'wood');
    for (const sx of [-0.90, 0.90]) {
      F.box(sx, 0, -0.02, 0.08, 0.10, 0.36, 0, dk, 'wood');
      F.beam(sx, 0.10, 0.14, sx, 0.36, -0.14, 0.06, 0.05, wd, 'wood');
      F.box(sx, 0.10, -0.13, 0.075, 1.88, 0.10, 0, dk, 'wood');
    }
    F.box(0, 1.92, -0.04, 1.90, 0.08, 0.28, 0, tq, 'lacquer');
    F.box(0, 2.00, -0.03, 1.88, 0.045, 0.30, 0, gd, 'gold');
    F.box(0, 0.26, -0.03, 1.74, 0.04, 0.28, 0, wd, 'wood');
    /* 8 hanging silk optical scrolls with painted spectral diagrams, gilt roller knobs & celadon pigment pots below */
    for (let i = 0; i < 8; i++) {
      const x = -0.77 + i * 0.22, scCol = F.col(spec[i]);
      F.rod(x - 0.095, 1.86, 0.02, x + 0.095, 1.86, 0.02, 0.012, gd, 'gold');
      F.rod(x - 0.10, 0.48, 0.02, x + 0.10, 0.48, 0.02, 0.016, wd, 'wood');
      for (const dx of [-0.102, 0.102]) F.ball(x + dx, 0.48, 0.02, 0.016, gd, 'gold');
      F.decal(x, 0.49, 0.022, 0.18, 1.36, 0, 'xanadu_w4_spec_scroll_' + i, function (g, w, h) {
        xwFramePaint(g, w, h, F.css(gd), F.css(scCol), F.css(F.col('silkCream')));
        g.fillStyle = F.css(scCol);
        g.fillRect(w * 0.18, h * 0.10, w * 0.64, h * 0.34);
        g.beginPath(); g.arc(w * 0.5, h * 0.60, w * 0.30, 0, Math.PI * 2); g.fill();
        g.strokeStyle = F.css(F.col('ink')); g.lineWidth = 1.5; g.stroke();
        xwAksara(g, w * 0.22, h * 0.77, w * 0.56, i, F.css(F.col('ink')));
      }, 'cloth');
      if (i % 2 === 0) {
        F.lathe(x + 0.11, 0.30, 0.01, [[0, 0], [0.038, 0], [0.052, 0.05], [0.038, 0.10], [0, 0.10]], 0, scCol, 'ceramic', { nu: 12 });
      }
    }
  }
});

FURN({
  key: 'xanadu_common_lens_grinding_wheel', name: 'Treadle prism and lens grinding wheel with grit jars', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['prism workshop', 'workshop', 'study', 'school'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'stone', 'metal', 'bronze', 'ceramic', 'glass', 'hide', 'gold'],
  w: 1.55, d: 0.85, h: 1.42, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), br = F.col('brass'), ir = F.col('iron');
    /* joined optician's bench frame with lower stretchers, spoked iron flywheel, hinged foot-treadle & leather drive-belt */
    for (const sx of [-0.70, 0.70]) {
      for (const sz of [-0.36, 0.36]) F.box(sx, 0, sz, 0.085, 0.80, 0.085, 0, dk, 'wood');
      F.box(sx, 0.18, 0, 0.07, 0.06, 0.68, 0, dk, 'wood');
    }
    F.box(0, 0.18, -0.34, 1.40, 0.06, 0.06, 0, dk, 'wood');
    F.box(0, 0.80, 0, 1.54, 0.065, 0.84, 0, wd, 'wood');
    /* spoked cast-iron flywheel under bench (x = 0.08, y = 0.42), wooden foot-treadle & pitman crank-rod */
    F.rod(0.08, 0.42, -0.28, 0.08, 0.42, 0.16, 0.020, ir, 'metal');
    xwRing(F, 0.08, 0.42, -0.04, 0.26, 0.022, XW_X, XW_Y, ir, 'metal', 20, 6);
    for (let s = 0; s < 6; s++) {
      const a = (s / 6) * F.TAU;
      F.rod(0.08, 0.42, -0.04, 0.08 + Math.cos(a) * 0.25, 0.42 + Math.sin(a) * 0.25, -0.04, 0.012, ir, 'metal');
    }
    F.beam(-0.52, 0.10, 0.30, 0.22, 0.20, 0.12, 0.14, 0.03, wd, 'wood');
    F.rod(0.18, 0.20, 0.10, 0.16, 0.42, 0.04, 0.012, ir, 'metal');
    F.tube([[0.08, 0.68, -0.04], [0.08, 1.04, -0.04], [0.16, 1.04, -0.04], [0.16, 0.68, -0.04]], 0.010, dk, 'hide', { seg: 5 });
    /* (-x = -0.40): horizontal bronze lapidary polishing pan in cedar splash-curb + brass swan-neck gravity water-drip */
    F.lathe(-0.40, 0.865, 0.02, [[0.25, 0], [0.26, 0.10]], 0, dk, 'wood', { nu: 20, double: true });
    F.cyl(-0.40, 0.88, 0.02, 0.21, 0.04, 0, F.col('bronzeOld'), 'bronze');
    F.rod(-0.40, 0.865, -0.30, -0.40, 1.36, -0.30, 0.018, br, 'metal');
    F.tube([[-0.40, 1.36, -0.30], [-0.40, 1.40, -0.14], [-0.40, 1.34, 0.02]], 0.013, br, 'metal', { seg: 7 });
    F.lathe(-0.40, 1.18, 0.02, [[0, 0], [0.02, 0], [0.075, 0.09], [0.085, 0.16], [0, 0.16]], 0, br, 'metal', { nu: 16 });
    /* (centre x = +0.12): pillow-block bearings & vertical wet fine-grit sandstone prism wheel */
    for (const bx of [0.02, 0.24]) F.box(bx, 0.865, -0.04, 0.045, 0.20, 0.12, 0, dk, 'wood');
    F.rod(0.08, 1.04, -0.04, 0.18, 1.04, -0.04, 0.19, F.col('granite'), 'stone');
    /* (+x = +0.50): 4 lidded celadon corundum-grit jars, brass goniometer & ground moonglass prisms */
    for (let i = 0; i < 4; i++) {
      const jx = 0.42 + (i % 2) * 0.17, jz = -0.24 + Math.floor(i / 2) * 0.18;
      F.lathe(jx, 0.865, jz, [[0, 0], [0.045, 0], [0.062, 0.06], [0.048, 0.12], [0, 0.12]], 0, F.col('clayCeladon'), 'ceramic', { nu: 14 });
      F.dome(jx, 0.985, jz, 0.048, 0.025, 0, F.col('gold'), 'gold');
    }
    F.frustum(0.48, 0.865, 0.20, 0.075, 0.075, 0.15, 0.35, F.col('moonglass'), 'glass', 3);
    F.ell(0.62, 0.89, 0.24, 0.055, 0.02, 0.055, 0, F.col('azureGlass'), 'glass');
  }
});

FURN({
  key: 'xanadu_court_prism_stand', name: 'Crystal-opal prism on a turquoise lacquer stand', culture: 'xanadu', tier: 'court', type: 'statue', setting: 'both',
  rooms: ['shrine bow', 'colour library', 'prism gallery', 'prior cell', 'prism workshop', 'shrine', 'study', 'hall', 'gallery', 'audience'], anchor: 'floor', clearance: { front: 0.6, back: 0.6, left: 0.6, right: 0.6 },
  materials: ['lacquer', 'gold', 'glass', 'stone', 'cloth'],
  w: 0.85, d: 0.85, h: 1.55, variants: 1,
  build: function (F) {
    const tq = F.col('clothTurquoise'), gd = F.col('gold'), gdd = F.col('goldDark'), bk = F.col('lacquerBlack');
    /* octagonal stepped white-marble & black-lacquer plinth + waisted turquoise-lacquer column with gilt jali facets */
    F.frustum(0, 0, 0, 0.41, 0.38, 0.12, 0, F.col('marbleWhite'), 'stone', 8);
    F.frustum(0, 0.12, 0, 0.35, 0.31, 0.08, 0, bk, 'lacquer', 8);
    F.lathe(0, 0.20, 0, [
      [0, 0], [0.29, 0], [0.22, 0.12], [0.18, 0.38], [0.23, 0.64], [0.30, 0.74], [0, 0.74]
    ], 0, tq, 'lacquer', { nu: 8 });
    for (let k = 0; k < 4; k++) {
      const a = (k / 4) * F.TAU;
      xwAt(F, Math.sin(a) * 0.195, Math.cos(a) * 0.195, a, function () {
        xwJaliPanel(F, 0, 0.34, 0, 0.16, 0.38, 0.025, 2, 3, gd, 'gold', gdd, 'gold');
      });
    }
    xwLotusBase(F, 0, 0.94, 0, 0.28, 0.14, gd, gdd);
    /* silk dispersion cloth pad + gimballed gilt-brass azimuth ring cradling the Great Crystal-Opal Prism */
    F.cyl(0, 1.08, 0, 0.22, 0.018, 0, F.col('nightBlue'), 'cloth');
    xwRing(F, 0, 1.30, 0, 0.21, 0.015, XW_X, XW_Y, gd, 'gold', 24, 6);
    for (const sx of [-0.21, 0.21]) F.rod(sx * 0.72, 1.08, 0, sx, 1.30, 0, 0.016, gd, 'gold');
    /* triangular moonglass prism + gilt end-caps & sunburst finial */
    F.frustum(0, 1.13, 0, 0.15, 0.15, 0.34, Math.PI / 6, F.col('moonglass'), 'glass', 3);
    for (const py of [1.12, 1.46]) F.frustum(0, py, 0, 0.158, 0.158, 0.025, Math.PI / 6, gd, 'gold', 3);
    F.ball(0, 1.525, 0, 0.024, gd, 'gold');
  }
});

FURN({
  key: 'xanadu_court_moonglass_screen', name: 'Folding screen of moonglass panes in turquoise lacquer', culture: 'xanadu', tier: 'court', type: 'screen', setting: 'indoor',
  rooms: ['prism gallery', 'gallery', 'shrine bow', 'hall', 'study', 'audience', 'bedroom'], anchor: 'floor', clearance: { front: 0.4, back: 0.4 },
  materials: ['lacquer', 'gold', 'glass', 'cloth'],
  w: 2.1, d: 0.44, h: 1.95, variants: 1,
  build: function (F) {
    const tq = F.col('clothTurquoise'), bk = F.col('lacquerBlack'), gd = F.col('gold'), mg = F.col('moonglass');
    /* 4-leaf zig-zag hinged palace screen built in each leaf's true rotated frame via xwAt! */
    for (let i = 0; i < 4; i++) {
      const lx = -0.75 + i * 0.50, lz = (i % 2 ? 0.07 : -0.07), lry = (i % 2 ? 0.28 : -0.28);
      xwAt(F, lx, lz, lry, function () {
        /* brass sabots, carved black-lacquer dado panel with spectral lotus decal, turquoise stiles & crest rail */
        for (const dx of [-0.23, 0.23]) {
          F.cyl(dx, 0, 0, 0.026, 0.06, 0, gd, 'gold');
          F.box(dx, 0.06, 0, 0.048, 1.84, 0.052, 0, tq, 'lacquer');
          F.ball(dx, 1.925, 0, 0.024, gd, 'gold');
        }
        F.box(0, 0.06, 0, 0.48, 0.34, 0.045, 0, bk, 'lacquer');
        for (const sz of [-0.025, 0.025]) {
          F.decal(0, 0.09, sz, 0.38, 0.28, sz > 0 ? 0 : Math.PI, 'xanadu_w4_mg_dado_' + (i % 2), function (g, w, h) {
            xwFramePaint(g, w, h, F.css(gd), F.css(tq), F.css(F.col('nightBlue')));
            xwWheel8(g, w * 0.5, h * 0.5, h * 0.30, F.css(gd), 1.8);
          }, 'cloth');
        }
        /* upper & lower jali lattice bands + 3 leaded translucent moonglass casements with gilt prism mullions */
        xwJaliPanel(F, 0, 0.40, 0, 0.44, 0.18, 0.042, 4, 2, tq, 'lacquer', gd, 'gold');
        xwJaliPanel(F, 0, 1.66, 0, 0.44, 0.20, 0.042, 4, 2, tq, 'lacquer', gd, 'gold');
        F.box(0, 1.86, 0, 0.50, 0.055, 0.058, 0, gd, 'gold');
        F.box(0, 0.58, 0, 0.42, 1.08, 0.022, 0, mg, 'glass');
        for (const my of [0.58, 0.94, 1.30, 1.66]) F.box(0, my, 0, 0.44, 0.032, 0.044, 0, gd, 'gold');
        for (const py of [0.76, 1.12, 1.48]) {
          xwRing(F, 0, py, 0, 0.11, 0.008, XW_X, XW_Y, gd, 'gold', 16, 5);
          xwDisc(F, 0, py, 0, 0.035, 0.035, F.col('azureGlass'), 'glass');
        }
      });
      /* brass leaf-hinges joining adjacent folding leaves */
      if (i < 3) {
        const hx = -0.50 + i * 0.50, hz = (i % 2 ? 0.13 : -0.13);
        for (const hy of [0.32, 1.08, 1.74]) F.cyl(hx, hy, hz, 0.016, 0.06, 0, gd, 'gold');
      }
    }
  }
});

FURN({
  key: 'xanadu_court_bow_banner', name: 'Banner of the Iridescent Order on its stand', culture: 'xanadu', tier: 'court', type: 'banner', setting: 'indoor',
  rooms: ['shrine bow', 'assembly', 'guest suite', 'hall', 'shrine', 'audience', 'gallery', 'study'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['lacquer', 'gold', 'cloth', 'glass', 'stone'],
  w: 1.1, d: 0.75, h: 2.75, variants: 1,
  build: function (F) {
    const tq = F.col('clothTurquoise'), bk = F.col('lacquerBlack'), gd = F.col('gold');
    const rays = ['ruby', 'ember', 'clothSaffron', 'viridianGreen', 'clothTurquoise', 'azureBlue', 'violetStorm', 'pearl'];
    /* stepped marble & turquoise-lacquer lotus stand + mast crowned with a crystal-opal prism finial */
    F.box(0, 0, 0, 0.76, 0.09, 0.70, 0, F.col('marbleWhite'), 'stone');
    F.box(0, 0.09, 0, 0.54, 0.09, 0.50, 0, bk, 'lacquer');
    xwLotusBase(F, 0, 0.18, 0, 0.18, 0.14, gd, F.col('goldDark'));
    for (const sx of [-1, 1]) F.beam(sx * 0.24, 0.18, 0, sx * 0.05, 0.58, 0, 0.045, 0.05, tq, 'lacquer');
    F.cyl(0, 0.30, 0, 0.030, 2.20, 0, tq, 'lacquer');
    for (const y of [0.85, 1.65, 2.38]) F.cyl(0, y, 0, 0.038, 0.04, 0, gd, 'gold');
    F.frustum(0, 2.50, 0, 0.068, 0.068, 0.22, Math.PI / 6, F.col('moonglass'), 'glass', 3);
    F.ball(0, 2.73, 0, 0.022, gd, 'gold');
    /* gilt crossbar, weighted bottom roller, tassels & painted Iridescent Order spectral-prism silk banner */
    F.rod(-0.50, 2.36, 0.05, 0.50, 2.36, 0.05, 0.020, gd, 'gold');
    F.rod(-0.46, 0.62, 0.05, 0.46, 0.62, 0.05, 0.018, gd, 'gold');
    for (const sx of [-0.47, 0.47]) F.lathe(sx, 1.82, 0.05, [[0.028, 0], [0.014, 0.52]], 0, gd, 'cloth', { nu: 10 });
    F.decal(0, 0.63, 0.05, 0.88, 1.72, 0, 'xanadu_w4_irid_banner', function (g, w, h) {
      const m = xwFramePaint(g, w, h, F.css(gd), F.css(tq), F.css(F.col('nightBlue')));
      /* white beam from top-left refracting through central triangle prism into 8 vivid spectral rays */
      g.strokeStyle = F.css(F.col('pearl')); g.lineWidth = 6;
      g.beginPath(); g.moveTo(m + 8, h * 0.16); g.lineTo(w * 0.48, h * 0.34); g.stroke();
      for (let i = 0; i < 8; i++) {
        g.fillStyle = F.css(F.col(rays[i]));
        const x0 = m + 10 + (i / 8) * (w - 2 * m - 20), x1 = m + 10 + ((i + 1) / 8) * (w - 2 * m - 20);
        g.beginPath(); g.moveTo(w * 0.5, h * 0.36); g.lineTo(x1, h - m - 8); g.lineTo(x0, h - m - 8); g.closePath(); g.fill();
      }
      g.fillStyle = F.css(F.col('pearl')); g.strokeStyle = F.css(gd); g.lineWidth = 3;
      g.beginPath(); g.moveTo(w * 0.5, h * 0.20); g.lineTo(w * 0.68, h * 0.44); g.lineTo(w * 0.32, h * 0.44); g.closePath(); g.fill(); g.stroke();
    }, 'cloth');
  }
});

FURN({
  key: 'xanadu_common_assay_furnace', name: 'Assay muffle furnace with scales and crucibles', culture: 'xanadu', tier: 'common', type: 'stove', setting: 'indoor',
  rooms: ['assay', 'workshop', 'mint'], anchor: 'wall', clearance: { front: 1.2 },
  materials: ['stone', 'terracotta', 'metal', 'ceramic', 'gold', 'emissive', 'timber', 'glass'],
  w: 2.1, d: 1.15, h: 2.25, variants: 1,
  build: function (F) {
    const brk = F.col('brick'), sl = F.col('stoneSlate'), ir = F.col('iron'), br = F.col('brass');
    const wd = F.col('timberRoseDark'), gd = F.col('gold'), cr = F.col('crucibleClay');
    /* (-x = -0.46): iron-strapped coursed-brick cupellation furnace flush to back wall z = -0.55 */
    const fx = -0.46;
    F.box(fx, 0, -0.03, 1.10, 0.16, 1.04, 0, F.col('granite'), 'stone');
    F.box(fx, 0.16, -0.04, 1.06, 1.16, 1.00, 0, brk, 'terracotta');
    /* wrought-iron corner angle-irons, tie-rods & slate working shelf at y = 0.72 */
    for (const sx of [-0.53, 0.53]) for (const sz of [-0.53, 0.45]) F.box(fx + sx, 0.16, sz, 0.04, 1.16, 0.04, 0, ir, 'metal');
    for (const ty of [0.34, 0.70, 1.24]) F.box(fx, ty, -0.04, 1.09, 0.04, 1.03, 0, ir, 'metal');
    F.box(fx, 0.70, 0.49, 0.88, 0.045, 0.14, 0, sl, 'stone');
    /* lower cast-iron ash/grate door + upper arched glowing muffle chamber holding 3 white bone-ash cupels w/ gold beads */
    F.box(fx, 0.22, 0.46, 0.42, 0.34, 0.03, 0, ir, 'metal');
    xwArc(F, fx, 0.98, 0.465, 0.22, 0.028, 0, Math.PI, XW_X, XW_Y, ir, 'metal', 12, 6);
    F.box(fx, 0.76, 0.43, 0.40, 0.24, 0.08, 0, F.col('flame'), 'glow');
    for (const cx of [-0.11, 0, 0.11]) {
      F.lathe(fx + cx, 0.77, 0.46, [[0.035, 0], [0.042, 0.035]], 0, F.col('pearl'), 'ceramic', { nu: 12 });
      F.ball(fx + cx, 0.81, 0.46, 0.016, gd, 'gold');
    }
    /* stepped brick smoke-hood, riveted octagonal iron flue pipe & damper handle */
    F.frustum(fx, 1.32, -0.02, 0.50, 0.26, 0.38, 0, F.shade(brk, -0.12), 'terracotta', 4);
    F.cyl(fx, 1.70, -0.14, 0.16, 0.54, 0, ir, 'metal');
    F.cyl(fx, 1.94, -0.14, 0.175, 0.04, 0, br, 'metal');
    F.rod(fx + 0.16, 1.84, -0.14, fx + 0.30, 1.84, -0.02, 0.012, ir, 'metal');
    /* (+x = +0.56): slate-topped assayer's bench with drawer, glazed precision assay balance, crucibles & iron tongs */
    const tx = 0.56;
    for (const sx of [-0.40, 0.40]) for (const sz of [-0.44, 0.42]) F.box(tx + sx, 0, sz, 0.08, 0.80, 0.08, 0, wd, 'wood');
    F.box(tx, 0.64, -0.01, 0.84, 0.16, 0.88, 0, wd, 'wood');
    F.ball(tx, 0.72, 0.445, 0.020, br, 'metal');
    F.box(tx, 0.80, -0.01, 0.92, 0.055, 1.00, 0, sl, 'stone');
    /* mahogany-framed glass draft-hood enclosing gilt bullion assay balance (-z half of bench) */
    F.box(tx + 0.04, 0.855, -0.18, 0.54, 0.03, 0.36, 0, wd, 'wood');
    F.box(tx + 0.04, 0.885, -0.18, 0.50, 0.44, 0.32, 0, F.col('glassClear'), 'glass');
    F.box(tx + 0.04, 1.325, -0.18, 0.54, 0.03, 0.36, 0, wd, 'wood');
    F.lathe(tx + 0.04, 0.885, -0.18, [[0.045, 0], [0.016, 0.06], [0.014, 0.34], [0.028, 0.38]], 0, gd, 'gold', { nu: 12 });
    F.rod(tx - 0.14, 1.24, -0.18, tx + 0.22, 1.24, -0.18, 0.008, gd, 'gold');
    for (const dx of [-0.16, 0.16]) {
      F.rod(tx + 0.04 + dx, 1.24, -0.18, tx + 0.04 + dx, 1.02, -0.18, 0.005, br, 'metal');
      F.lathe(tx + 0.04 + dx, 0.99, -0.18, [[0.055, 0], [0.065, 0.025]], 0, gd, 'gold', { nu: 14, double: true });
    }
    /* fireclay crucibles, nested brass weight block & long-jawed iron crucible tongs (+z half of bench) */
    for (let i = 0; i < 4; i++) {
      const cx = tx - 0.28 + (i % 2) * 0.14, cz = 0.14 + Math.floor(i / 2) * 0.15;
      F.lathe(cx, 0.855, cz, [[0.032, 0], [0.048, 0.06], [0.054, 0.10]], 0, cr, 'ceramic', { nu: 12, double: true });
    }
    F.box(tx + 0.16, 0.855, 0.22, 0.22, 0.04, 0.12, 0, wd, 'wood');
    for (let w = 0; w < 4; w++) F.cyl(tx + 0.09 + w * 0.046, 0.895, 0.22, 0.016 - w * 0.002, 0.03 - w * 0.004, 0, gd, 'gold');
    F.rod(0.08, 0.02, 0.44, 0.16, 1.12, 0.36, 0.012, ir, 'metal');
    F.rod(0.11, 0.02, 0.44, 0.14, 1.12, 0.38, 0.012, ir, 'metal');
    F.lamp(fx, 0.90, 0.68, 0.55, 5);
  }
});

FURN({
  key: 'xanadu_court_harem_lattice', name: 'Gilt mashrabiya window lattice', culture: 'xanadu', tier: 'court', type: 'screen', setting: 'indoor',
  rooms: ['harem apartment', 'cage', 'concubine dorm', 'bedroom', 'gallery'], anchor: 'wall', clearance: { front: 0.4 },
  materials: ['lacquer', 'gold', 'timber', 'jade'],
  w: 1.6, d: 0.26, h: 2.2, variants: 1,
  build: function (F) {
    const lq = F.col('lacquerRed'), gd = F.col('gold'), gdd = F.col('goldDark'), dk = F.col('timberRoseDark');
    /* wall-flush architectural casement frame at z = -0.10 + carved corbel sill & lotus-bracketed cornice */
    F.box(0, 0.08, -0.10, 1.58, 2.04, 0.05, 0, dk, 'wood');
    F.box(0, 0, 0, 1.60, 0.10, 0.24, 0, dk, 'wood');
    F.box(0, 0.10, 0.01, 1.56, 0.045, 0.25, 0, gd, 'gold');
    F.box(0, 2.02, 0, 1.58, 0.09, 0.24, 0, lq, 'lacquer');
    F.box(0, 2.11, 0.01, 1.60, 0.085, 0.26, 0, gd, 'gold');
    /* 4 red-lacquer mullions dividing 3 cusped Mughal-Yuan arched mashrabiya bays */
    for (const sx of [-0.75, -0.25, 0.25, 0.75]) {
      F.box(sx, 0.145, 0.01, 0.075, 1.875, 0.18, 0, lq, 'lacquer');
      F.lathe(sx, 1.94, 0.04, [[0.042, 0], [0.058, 0.06]], 0, gd, 'gold', { nu: 10 });
    }
    for (const bx of [-0.50, 0, 0.50]) {
      /* lower dado jali, tall turned-spindle mashrabiya grille, turquoise bosses & cusped gilt arch head */
      xwJaliPanel(F, bx, 0.145, 0.04, 0.43, 0.34, 0.045, 3, 2, lq, 'lacquer', gd, 'gold');
      xwJaliPanel(F, bx, 0.485, 0.04, 0.43, 1.24, 0.045, 4, 8, gdd, 'gold', gd, 'gold');
      xwArc(F, bx, 1.74, 0.055, 0.20, 0.022, 0, Math.PI, XW_X, XW_Y, gd, 'gold', 14, 6);
      F.ball(bx, 1.10, 0.068, 0.026, F.col('turquoiseStone'), 'jade');
    }
    /* central hinged peep-wicket frame at eye height */
    F.box(0, 0.92, 0.08, 0.24, 0.32, 0.03, 0, lq, 'lacquer');
  }
});

/* ======================================================================
   Mist-Gārdan, the Order of Viridian Thought (settlements/viridian PLAN.md section 8, 6 pieces; Wave 4).
   ====================================================================== */
FURN({
  key: 'xanadu_works_tea_rolling_table', name: 'Ribbed tea rolling table and leaf basket', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['rolling hall', 'workshop'], anchor: 'floor', clearance: { front: 0.9, back: 0.7 },
  materials: ['timber', 'lacquer', 'bamboo', 'foliage', 'metal'],
  w: 2.2, d: 1.1, h: 1.08, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), lt = F.col('timberRoseLight');
    const vg = F.col('viridianGreen'), br = F.col('brass'), ir = F.col('iron');
    /* braced 4-post rosewood frame with viridian-lacquer juice gutter & raised circular rolling pan */
    for (const sx of [-0.96, 0.96]) {
      for (const sz of [-0.44, 0.44]) F.box(sx, 0, sz, 0.095, 0.78, 0.095, 0, dk, 'wood');
      F.box(sx, 0.22, 0, 0.075, 0.065, 0.84, 0, dk, 'wood');
    }
    F.box(0, 0.22, -0.40, 1.92, 0.065, 0.07, 0, dk, 'wood');
    F.box(0, 0.78, 0, 2.18, 0.075, 1.08, 0, wd, 'wood');
    for (const sz of [-0.51, 0.51]) F.box(0, 0.855, sz, 2.18, 0.065, 0.05, 0, vg, 'lacquer');
    for (const sx of [-1.06, 1.06]) F.box(sx, 0.855, 0, 0.05, 0.065, 0.98, 0, vg, 'lacquer');
    /* 16 radial curved rolling-battens across the circular kneading bed (-x = -0.24) + eccentric brass rolling drum & crank */
    xwRing(F, -0.24, 0.87, 0, 0.44, 0.025, XW_X, XW_Z, dk, 'wood', 24, 6);
    for (let r = 0; r < 14; r++) {
      const a = (r / 14) * F.TAU;
      F.beam(-0.24 + Math.cos(a) * 0.08, 0.865, Math.sin(a) * 0.08, -0.24 + Math.cos(a + 0.35) * 0.41, 0.865, Math.sin(a + 0.35) * 0.41, 0.028, 0.022, lt, 'wood');
    }
    F.lathe(-0.24, 0.875, 0, [[0.21, 0], [0.22, 0.14], [0.18, 0.17]], 0, br, 'metal', { nu: 20, double: true });
    F.beam(-0.72, 1.04, 0, 0.24, 1.04, 0, 0.055, 0.045, ir, 'metal');
    F.rod(-0.24, 0.98, 0, -0.24, 1.075, 0, 0.024, br, 'metal');
    /* mounded emerald spring-flush tea leaves (+x = +0.56), discharge chute & flared woven bamboo leaf-basket below */
    F.pillow(0.56, 0.91, 0, 0.62, 0.13, 0.66, 0.1, F.col('leafDark'), 'plant', { puff: 0.68 });
    F.pillow(0.54, 0.96, 0.04, 0.42, 0.09, 0.44, -0.2, F.col('leaf'), 'plant', { puff: 0.65 });
    F.lathe(0.46, 0, 0.06, [[0.24, 0], [0.32, 0.28], [0.35, 0.44]], 0, F.col('tulReed'), 'bamboo', { nu: 22, double: true });
    xwRing(F, 0.46, 0.44, 0.06, 0.35, 0.018, XW_X, XW_Z, lt, 'bamboo', 22, 6);
    F.pillow(0.46, 0.42, 0.06, 0.56, 0.10, 0.56, 0, F.col('leaf'), 'plant', { puff: 0.55 });
  }
});

FURN({
  key: 'xanadu_works_withering_rack', name: 'Five-tier bamboo tea withering rack', culture: 'xanadu', tier: 'common', type: 'rack', setting: 'both',
  rooms: ['withering loft', 'drying', 'workshop', 'store'], anchor: 'floor', clearance: { front: 0.7, back: 0.7 },
  materials: ['timber', 'lacquer', 'bamboo', 'foliage', 'gold'],
  w: 2.4, d: 1.15, h: 2.15, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), vg = F.col('viridianGreen'), bm = F.col('tulReed'), gd = F.col('gold');
    /* 3-bay mortised timber rack with viridian-lacquer crown header, batch tally plaque & side X-braces */
    for (const sx of [-1.12, 0, 1.12]) {
      for (const sz of [-0.50, 0.50]) F.box(sx, 0, sz, 0.075, 2.04, 0.075, 0, dk, 'wood');
      if (sx !== 0) {
        F.beam(sx, 0.20, -0.46, sx, 1.05, 0.46, 0.04, 0.04, dk, 'wood');
        F.beam(sx, 0.20, 0.46, sx, 1.05, -0.46, 0.04, 0.04, dk, 'wood');
      }
    }
    F.box(0, 2.04, 0, 2.38, 0.08, 1.12, 0, vg, 'lacquer');
    F.box(0, 2.12, 0, 2.34, 0.03, 1.08, 0, gd, 'gold');
    /* 5 tiers x 2 bays = 10 circular woven-bamboo sieve trays resting on tilted runners, heaped with withering tea flush */
    for (let t = 0; t < 5; t++) {
      const y = 0.26 + t * 0.41;
      for (const sz of [-0.46, 0.46]) F.rod(-1.14, y, sz, 1.14, y, sz, 0.020, bm, 'bamboo');
      for (const bx of [-0.56, 0.56]) {
        F.lathe(bx, y + 0.015, 0, [[0.46, 0], [0.49, 0.055]], 0, bm, 'bamboo', { nu: 24, double: true });
        xwRing(F, bx, y + 0.07, 0, 0.49, 0.016, XW_X, XW_Z, F.shade(bm, -0.15), 'bamboo', 24, 6);
        const leafCol = F.col(t < 2 ? 'leaf' : (t < 4 ? 'viridianGreen' : 'leafDark'));
        F.pillow(bx, y + 0.055, 0, 0.80, 0.055, 0.80, t * 0.4, leafCol, 'plant', { round: 2, puff: 0.5 });
      }
    }
  }
});

FURN({
  key: 'xanadu_works_herb_still', name: 'Copper herb and camphor alembic still', culture: 'xanadu', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['still-room', 'apothecary', 'workshop'], anchor: 'wall', clearance: { front: 1.1 },
  materials: ['plaster', 'stone', 'terracotta', 'metal', 'timber', 'ceramic', 'emissive', 'glass', 'cloth'],
  w: 2.1, d: 1.1, h: 2.15, variants: 1,
  build: function (F) {
    const cu = F.col('copperWarm'), br = F.col('brass'), ir = F.col('iron'), dk = F.col('timberRoseDark');
    /* (-x = -0.48): coursed stone-and-limewash apothecary firebox flush to z = -0.52 with arched stoke door & glowing grate */
    const sx = -0.48;
    F.box(sx, 0, -0.03, 1.08, 0.16, 1.00, 0, F.col('granite'), 'stone');
    F.box(sx, 0.16, -0.04, 1.02, 0.74, 0.96, 0, F.col('limeWhite'), 'plaster');
    F.box(sx, 0.88, -0.04, 1.06, 0.05, 1.00, 0, F.col('brick'), 'terracotta');
    xwArc(F, sx, 0.22, 0.445, 0.21, 0.026, 0, Math.PI, XW_X, XW_Y, ir, 'metal', 12, 6);
    F.box(sx, 0.20, 0.42, 0.36, 0.24, 0.05, 0, F.col('ember'), 'glow');
    /* hammered copper bulbous cucurbit boiler, bolted brass collar & Moor's-head alembic dome peaking at y = 2.02 */
    F.lathe(sx, 0.93, -0.04, [
      [0.34, 0], [0.40, 0.18], [0.37, 0.40], [0.24, 0.52], [0.27, 0.56]
    ], 0, cu, 'metal', { nu: 24, flute: { n: 16, amp: 0.02 } });
    xwFlange(F, sx, 1.49, -0.04, 'y', 0.28, 0.035, 10, br, 'metal', ir, 'metal');
    F.cyl(sx, 1.47, -0.04, 0.285, 0.04, 0, br, 'metal');
    F.lathe(sx, 1.51, -0.04, [
      [0.25, 0], [0.32, 0.16], [0.26, 0.34], [0.10, 0.48], [0.05, 0.54]
    ], 0, cu, 'metal', { nu: 24 });
    /* sweeping tapered copper swan-neck lyne-arm curving into the condenser worm-tub (+x = +0.44) */
    F.tube([
      [sx, 2.02, -0.04], [sx + 0.16, 2.11, -0.03], [0.02, 1.94, -0.01], [0.44, 1.40, 0.02], [0.44, 1.14, 0.02]
    ], function (t) { return 0.052 - 0.024 * t; }, cu, 'metal', { seg: 10 });
    /* coopered rosewood condenser tub on braced stand with iron hoops, clear cooling water & visible submerged copper worm coil! */
    const tx = 0.44;
    for (const dx of [-0.28, 0.28]) for (const dz of [-0.28, 0.28]) F.box(tx + dx, 0, 0.02 + dz, 0.08, 0.34, 0.08, 0, dk, 'wood');
    F.box(tx, 0.28, 0.02, 0.68, 0.06, 0.68, 0, dk, 'wood');
    F.lathe(tx, 0.34, 0.02, [[0.32, 0], [0.36, 0.44], [0.37, 0.86]], 0, F.col('timberRose'), 'wood', { nu: 22, double: true });
    for (const hy of [0.44, 0.76, 1.08]) F.cyl(tx, hy, 0.02, 0.372, 0.03, 0, ir, 'metal');
    for (let c = 0; c < 3; c++) xwRing(F, tx, 0.56 + c * 0.18, 0.02, 0.21, 0.018, XW_X, XW_Z, cu, 'metal', 18, 6);
    F.cyl(tx, 1.14, 0.02, 0.345, 0.02, 0, F.col('water'), 'glass');
    /* distillate spout, glass Florentine essential-oil receiver flask on stool & celadon camphor jar */
    F.tube([[tx, 0.46, 0.35], [0.76, 0.44, 0.36], [0.84, 0.38, 0.36]], 0.016, cu, 'metal', { seg: 6 });
    F.box(0.84, 0, 0.36, 0.28, 0.12, 0.28, 0, dk, 'wood');
    F.lathe(0.84, 0.12, 0.36, [[0.075, 0], [0.125, 0.10], [0.042, 0.21], [0.055, 0.25]], 0, F.col('glassClear'), 'glass', { nu: 16 });
    F.lathe(0.86, 0, -0.28, [[0.085, 0], [0.135, 0.16], [0.08, 0.32], [0.095, 0.36]], 0, F.col('clayCeladon'), 'ceramic', { nu: 16 });
    F.dome(0.86, 0.36, -0.28, 0.095, 0.04, 0, F.col('clothMaroon'), 'cloth');
    F.lamp(sx, 0.32, 0.55, 0.35, 4);
  }
});

FURN({
  key: 'xanadu_common_apothecary_chest', name: 'Apothecary chest of drawers of simples', culture: 'xanadu', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['apothecary', 'dispensary', 'still-room', 'infirmary', 'shop'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'lacquer', 'metal', 'ceramic', 'cloth', 'gold'],
  w: 1.75, d: 0.56, h: 1.95, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), vg = F.col('viridianGreen');
    const gd = F.col('gold'), br = F.col('brass');
    /* cabriole-bracketed base, 36-drawer baiyaogui herb chest, waist counter & gallery shelf flush to z = -0.26 */
    for (const sx of [-0.78, 0.78]) F.box(sx, 0, 0, 0.16, 0.12, 0.54, 0, dk, 'wood');
    F.box(0, 0.05, 0, 1.70, 0.07, 0.50, 0, wd, 'wood');
    F.box(0, 0.12, -0.02, 1.70, 1.34, 0.48, 0, dk, 'wood');
    for (let r = 0; r < 6; r++) for (let c = 0; c < 6; c++) {
      const x = -0.675 + c * 0.27, y = 0.15 + r * 0.215;
      F.box(x, y, 0.225, 0.245, 0.19, 0.022, 0, wd, 'wood');
      /* white-and-gold Tocharian botanical drawer label + curved brass bail-pull */
      F.decal(x, y + 0.11, 0.239, 0.14, 0.055, 0, 'xanadu_w4_herb_lbl_' + ((r + c) % 4), function (g, w, h) {
        g.fillStyle = F.css(F.col('paper')); g.fillRect(0, 0, w, h);
        g.strokeStyle = F.css(vg); g.lineWidth = 2; g.strokeRect(1, 1, w - 2, h - 2);
        for (let k = 0; k < 2; k++) xwAksara(g, 6 + k * (w * 0.46), 2, h - 4, r + c + k, F.css(F.col('ink')));
      }, 'cloth');
      xwArc(F, x, y + 0.065, 0.245, 0.032, 0.006, Math.PI, F.TAU, XW_X, XW_Y, br, 'metal', 8, 5);
    }
    /* viridian-lacquer dispensing ledge (y = 1.46) + open porcelain-jar gallery & carved medical scroll cornice */
    F.box(0, 1.46, 0, 1.75, 0.055, 0.56, 0, vg, 'lacquer');
    F.box(0, 1.515, -0.23, 1.72, 0.42, 0.05, 0, dk, 'wood');
    for (const sx of [-0.84, 0, 0.84]) F.box(sx, 1.515, -0.02, 0.045, 0.36, 0.44, 0, dk, 'wood');
    F.box(0, 1.875, -0.01, 1.75, 0.07, 0.50, 0, vg, 'lacquer');
    /* brass mortar & pestle on left ledge + 5 lidded blue-and-white / celadon ginger jars */
    F.lathe(-0.66, 1.515, 0.06, [[0.048, 0], [0.068, 0.07], [0.075, 0.12]], 0, br, 'metal', { nu: 14, double: true });
    F.rod(-0.66, 1.56, 0.06, -0.61, 1.69, 0.09, 0.010, br, 'metal');
    for (let j = 0; j < 5; j++) {
      const jx = -0.38 + j * 0.26;
      if (Math.abs(jx) < 0.05) continue;
      F.lathe(jx, 1.515, -0.02, [[0.065, 0], [0.105, 0.12], [0.092, 0.22], [0.06, 0.26]], 0, j % 2 ? F.col('clayCeladon') : F.col('pearl'), 'ceramic', { nu: 16 });
      F.dome(jx, 1.775, -0.02, 0.068, 0.045, 0, j % 2 ? gd : F.col('lapis'), j % 2 ? 'gold' : 'ceramic');
    }
  }
});

FURN({
  key: 'xanadu_court_bitter_press', name: 'Double-locked cabinet of the Bitter Room', culture: 'xanadu', tier: 'court', type: 'storage', setting: 'indoor',
  rooms: ['still-room', 'apothecary', 'treasury', 'vault'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['lacquer', 'metal', 'gold', 'cloth'],
  w: 1.35, d: 0.62, h: 2.05, variants: 1,
  build: function (F) {
    const vb = F.col('viridianBand'), vg = F.col('viridianGreen'), lq = F.col('lacquerRed');
    const ir = F.col('iron'), gd = F.col('gold'), br = F.col('brass');
    /* armored dark-viridian alkaloid strong-press on bracketed black-lacquer plinth, flush to z = -0.29 */
    F.box(0, 0, 0, 1.34, 0.14, 0.60, 0, F.col('lacquerBlack'), 'lacquer');
    F.box(0, 0.14, -0.01, 1.28, 1.72, 0.56, 0, vb, 'lacquer');
    F.box(0, 1.86, 0, 1.34, 0.11, 0.61, 0, vg, 'lacquer');
    F.box(0, 1.97, 0.01, 1.35, 0.075, 0.62, 0, gd, 'gold');
    /* 4 studded wrought-iron strapping bands wrapping the entire press + recessed doors with botanical hazard cartouches */
    for (const y of [0.28, 0.78, 1.28, 1.72]) {
      F.box(0, y, -0.01, 1.31, 0.05, 0.58, 0, ir, 'metal');
      for (let s = -3; s <= 3; s++) F.ball(s * 0.18, y + 0.025, 0.285, 0.014, br, 'metal');
    }
    for (const sx of [-0.31, 0.31]) {
      F.box(sx, 0.18, 0.275, 0.56, 1.64, 0.025, 0, vg, 'lacquer');
      for (const [ry, rIdx] of [[0.40, sx < 0 ? 0 : 1], [1.36, sx < 0 ? 2 : 3]]) {
        F.decal(sx, ry, 0.292, 0.40, 0.32, 0, 'xanadu_w4_bitter_herb_' + rIdx, function (g, w, h) {
          xwFramePaint(g, w, h, F.css(gd), F.css(lq), F.css(vb));
          /* botanical hazard flower/mushroom roundel + Tocharian poison glyph */
          g.fillStyle = F.css(F.col(rIdx % 2 ? 'silkRose' : 'clothSaffron'));
          g.beginPath(); g.arc(w * 0.34, h * 0.5, h * 0.26, 0, Math.PI * 2); g.fill();
          xwAksara(g, w * 0.56, h * 0.22, h * 0.52, rIdx + 3, F.css(gd));
        }, 'cloth');
      }
    }
    /* central crimson-and-gold warning seal + TWO independent iron hasp-bars & heavy padlocks (Abbot's gold, Infirmarer's brass) */
    xwDisc(F, 0, 1.05, 0.295, 0.14, 0.022, lq, 'lacquer');
    xwRing(F, 0, 1.05, 0.302, 0.12, 0.010, XW_X, XW_Y, gd, 'gold', 18, 6);
    for (const [ly, pCol, pFam] of [[1.19, gd, 'gold'], [0.91, br, 'metal']]) {
      F.box(0, ly, 0.295, 0.48, 0.04, 0.025, 0, ir, 'metal');
      xwArc(F, 0, ly - 0.01, 0.305, 0.032, 0.008, 0, Math.PI, XW_X, XW_Y, ir, 'metal', 10, 5);
      F.box(0, ly - 0.09, 0.302, 0.085, 0.085, 0.035, 0, pCol, pFam);
    }
  }
});

FURN({
  key: 'xanadu_trade_tea_tasting_table', name: 'Tea tasting cupping table with bowls and spittoons', culture: 'xanadu', tier: 'common', type: 'table', setting: 'both', surface: false,
  rooms: ['tasting', 'shop', 'hall', 'market'], anchor: 'floor', clearance: { front: 0.9, back: 0.8 },
  materials: ['timber', 'lacquer', 'ceramic', 'metal', 'glass', 'bamboo', 'foliage', 'gold'],
  w: 2.6, d: 1.05, h: 1.05, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), vg = F.col('viridianGreen');
    const gd = F.col('gold'), br = F.col('brass'), cu = F.col('copperWarm');
    /* 6 cabriole legs with brass hoof-shoes, pierced viridian-lacquer jali waist-aprons & polished rosewood top */
    for (const sx of [-1.18, 0, 1.18]) for (const sz of [-0.43, 0.43]) {
      xwCabLeg(F, sx, 0, sz, 0.78, sx === 0 ? 1 : Math.sign(sx), Math.sign(sz), 0.042, dk, 'wood', br, 'metal');
    }
    xwJaliPanel(F, 0, 0.64, 0.44, 2.32, 0.14, 0.035, 14, 2, vg, 'lacquer', gd, 'gold');
    xwJaliPanel(F, 0, 0.64, -0.44, 2.32, 0.14, 0.035, 14, 2, vg, 'lacquer', gd, 'gold');
    F.box(0, 0.78, 0, 2.58, 0.065, 1.04, 0, wd, 'wood');
    /* 7 matched buyer cupping stations: bamboo dry-leaf scoop (-z), lidded porcelain gaiwan (mid), jade-white tasting bowl of green liquor (+z) */
    for (let i = 0; i < 7; i++) {
      const x = -1.04 + i * 0.28;
      /* bamboo dry-leaf scoop with emerald tea sample */
      F.box(x, 0.845, -0.24, 0.13, 0.022, 0.17, 0, F.col('tulReed'), 'bamboo');
      F.ell(x, 0.868, -0.24, 0.045, 0.016, 0.055, 0, F.col('leafDark'), 'plant');
      /* porcelain gaiwan steeping cup on saucer with tilted lid */
      xwDisc(F, x, 0.855, 0.0, 0.065, 0.015, F.col('clayCeladon'), 'ceramic');
      F.lathe(x, 0.86, 0.0, [[0.035, 0], [0.058, 0.055], [0.064, 0.08]], 0, F.col('pearl'), 'ceramic', { nu: 14, double: true });
      F.dome(x + 0.01, 0.94, 0.0, 0.058, 0.025, 0, F.col('pearl'), 'ceramic');
      /* cupping bowl brimming with translucent Viridian tea liquor + tasting spoon */
      F.lathe(x, 0.845, 0.24, [[0.036, 0], [0.062, 0.045], [0.068, 0.072]], 0, F.col('pearl'), 'ceramic', { nu: 14, double: true });
      F.cyl(x, 0.905, 0.24, 0.058, 0.010, 0, F.col('teaLiquor'), 'glass');
    }
    /* (+x = +1.00): hammered copper hot-water samovar kettle, brass sample balance & wooden 3-minute sandglass */
    F.lathe(1.02, 0.845, -0.14, [[0.085, 0], [0.125, 0.09], [0.105, 0.17], [0.05, 0.20]], 0, cu, 'metal', { nu: 18 });
    F.tube([[0.92, 0.94, -0.14], [0.85, 1.01, -0.14]], 0.012, cu, 'metal', { seg: 6 });
    F.lathe(0.98, 0.845, 0.22, [[0.04, 0], [0.012, 0.07], [0.04, 0.14]], 0, F.col('glassSaffron'), 'glass', { nu: 12 });
    /* two flared celadon trumpet-mouth tasting spittoons under the front of the table */
    for (const sx of [-0.60, 0.60]) {
      F.lathe(sx, 0, 0.30, [[0.105, 0], [0.155, 0.18], [0.085, 0.31], [0.155, 0.40]], 0, F.col('clayCeladon'), 'ceramic', { nu: 18, double: true });
    }
  }
});

/* ======================================================================
   Xanadu Caravaneers, Resident Serai Expats & Two-Horns Pass Guild (11 pieces):
   Corridor camp tea tables, chuba strong-chests, silk-bale racks, pass bell-tugs,
   expat samsarah counting-house desks & vitrines, and Sinter/Twins pass gear.
   ====================================================================== */

/* 1. xanadu_caravan_folding_tea_table */
FURN({
  key: 'xanadu_caravan_folding_tea_table', name: 'Folding rosewood caravan brick-tea table and copper kettle',
  culture: 'xanadu', tier: 'common', type: 'table', role: 'low_table', setting: 'both',
  rooms: ['living', 'cottage', 'hall', 'inn', 'dormitory', 'yard'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'lacquer', 'metal', 'ceramic', 'food'], w: 1.08, d: 0.68, h: 0.52, variants: 2,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), lac = F.col('lacquerRed'), br = F.col('brass');
    /* scissor-hinged folding X-legs with brass pivot pins & floor sledges */
    for (const sz of [-0.26, 0.26]) {
      F.box(0, 0, sz, 0.94, 0.035, 0.06, 0, dk, 'wood');
      F.beam(-0.42, 0.03, sz, 0.42, 0.36, sz, 0.04, 0.04, wd, 'wood');
      F.beam(0.42, 0.03, sz, -0.42, 0.36, sz, 0.04, 0.04, wd, 'wood');
      F.rod(0, 0.195, sz - 0.035, 0, 0.195, sz + 0.035, 0.018, br, 'metal');
    }
    F.rod(-0.42, 0.35, -0.26, -0.42, 0.35, 0.26, 0.020, dk, 'wood');
    F.rod(0.42, 0.35, -0.26, 0.42, 0.35, 0.26, 0.020, dk, 'wood');
    /* lipped lacquer tray-top with brass corner straps */
    F.box(0, 0.36, 0, 1.06, 0.045, 0.66, 0, lac, 'lacquer');
    for (const sx of [-0.51, 0.51]) F.box(sx, 0.405, 0, 0.03, 0.025, 0.66, 0, dk, 'wood');
    for (const sz of [-0.31, 0.31]) F.box(0, 0.405, sz, 1.06, 0.025, 0.03, 0, dk, 'wood');
    /* embossed Longsong compressed brick-tea wheel, silver tea-needle, copper kettle & celadon bowls */
    F.cyl(-0.28, 0.405, 0.04, 0.11, 0.032, 0, F.col('soil'), 'food');
    F.rod(-0.24, 0.44, -0.10, -0.06, 0.43, -0.18, 0.008, F.col('ancientWhite'), 'metal');
    F.lathe(0.24, 0.405, -0.06, [[0, 0], [0.065, 0], [0.105, 0.05], [0.085, 0.10], [0.042, 0.115], [0.044, 0.126], [0, 0.132]], 0, F.col('copperWarm'), 'metal', { nu: 16 });
    F.ball(0.24, 0.545, -0.06, 0.012, br, 'metal');
    F.tube([[0.32, 0.46, -0.06], [0.365, 0.49, -0.06], [0.385, 0.515, -0.06]], 0.010, F.col('copperWarm'), 'metal', { seg: 6 });
    F.tube([[0.155, 0.47, -0.06], [0.125, 0.505, -0.06], [0.165, 0.525, -0.06]], 0.008, br, 'metal', { seg: 6 });
    for (let c = 0; c < 3; c++) {
      /* a closed bowl: the foot, the outside up to the rim, the inside back down to its floor (an open profile is drawn inside out) */
      F.lathe(-0.02 + c * 0.15, 0.405, 0.14, [[0, 0], [0.028, 0], [0.048, 0.035], [0.052, 0.055], [0.047, 0.055], [0.043, 0.036], [0.024, 0.009], [0, 0.009]], 0, F.col('clayCeladon'), 'ceramic', { nu: 12 });
    }
  }
});

/* 2. xanadu_caravan_brazier_chuba_chest */
FURN({
  key: 'xanadu_caravan_brazier_chuba_chest', name: 'Rattan-bound caravan strong-chest with chuba cloak and hand-brazier',
  culture: 'xanadu', tier: 'common', type: 'storage', role: 'chest', setting: 'both',
  rooms: ['cottage', 'dormitory', 'bedroom', 'living', 'inn', 'storage'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'hide', 'wicker', 'cloth', 'metal', 'emissive'], w: 1.24, d: 0.66, h: 0.78, variants: 2,
  build: function (F) {
    const dk = F.col('timberRoseDark'), felt = F.col('yakFelt'), br = F.col('brass');
    /* damp-clearing sledge skids & oiled yak-hide / rosewood chest body */
    for (const sx of [-0.48, 0.48]) F.box(sx, 0, 0, 0.09, 0.08, 0.62, 0, dk, 'wood');
    F.box(0, 0.08, 0, 1.18, 0.46, 0.58, 0, felt, 'hide');
    F.box(0, 0.54, 0, 1.22, 0.07, 0.62, 0, dk, 'wood');
    /* woven rattan corner & belly bindings + brass cloud lock-plate & side rings */
    for (const bx of [-0.42, 0, 0.42]) F.box(bx, 0.08, 0, 0.055, 0.53, 0.60, 0, F.col('tulReed'), 'wicker');
    xwDisc(F, 0, 0.36, 0.305, 0.07, 0.018, br, 'metal');
    for (const sx of [-0.60, 0.60]) xwRing(F, sx, 0.34, 0, 0.05, 0.010, XW_Z, XW_Y, F.col('iron'), 'metal', 14, 6);
    /* folded maroon-and-saffron chuba coat & pierced brass hand-warmer brazier on lid */
    F.pillow(-0.24, 0.65, 0, 0.56, 0.10, 0.44, 0.08, F.col(F.variant ? 'clothSaffron' : 'clothMaroon'), 'cloth', { side: 0.45, puff: 0.4 });
    F.lathe(0.32, 0.61, 0.02, [[0.08, 0], [0.125, 0.06], [0.11, 0.13], [0.06, 0.16]], 0, br, 'metal', { nu: 14 });
    F.ell(0.32, 0.72, 0.02, 0.055, 0.025, 0.055, 0, F.col('ember'), 'glow');
  }
});

/* 3. xanadu_caravan_silk_bale_rack */
FURN({
  key: 'xanadu_caravan_silk_bale_rack', name: 'Caravan dunnage rack of corded silk cylinders and rattan tea-chests',
  culture: 'xanadu', tier: 'common', type: 'storage', role: 'crates', setting: 'both', job: 'trading',
  rooms: ['storage', 'shop', 'warehouse', 'cottage', 'hall', 'yard'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'cloth', 'wicker', 'rope', 'metal', 'lacquer'], w: 1.56, d: 0.78, h: 1.28, variants: 2,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), rd = F.col('tulReed');
    for (const sx of [-0.68, 0.68]) for (const sz of [-0.30, 0.30]) {
      F.cyl(sx, 0, sz, 0.038, 0.88, 0, dk, 'wood');
    }
    F.box(0, 0.18, 0, 1.50, 0.05, 0.70, 0, wd, 'wood');
    F.box(0, 0.74, 0, 1.50, 0.05, 0.68, 0, wd, 'wood');
    /* lower tier: two pewter-seamed rattan-bound Longsong brick-tea chests */
    for (const sx of [-0.36, 0.36]) {
      F.box(sx, 0.23, 0, 0.56, 0.44, 0.52, 0, F.col('lead'), 'metal');
      for (const ox of [-0.22, 0.22]) F.box(sx + ox, 0.225, 0, 0.04, 0.45, 0.54, 0, rd, 'wicker');
      F.decal(sx, 0.30, 0.265, 0.32, 0.26, 0, 'xanadu_tea_chest_seal', function (g, W, H) {
        xwFramePaint(g, W, H, F.css(F.col('lacquerRed')), F.css(F.col('gold')), F.css(F.col('paper')));
        xwAksara(g, W * 0.26, H * 0.20, W * 0.48, 2, F.css(F.col('lacquerRed')));
      }, 'cloth');
    }
    /* upper tier: three oilcloth-and-brocade silk-bolt cylinders corded in hemp + red-lacquer waybill tube */
    const cols = ['clothSaffron', 'clothTurquoise', 'clothMaroon'];
    for (let b = 0; b < 3; b++) {
      const z = -0.16 + (b % 2) * 0.26, y = 0.90 + (b === 1 ? 0.16 : 0);
      F.rod(-0.56, y, z, 0.56, y, z, 0.12, F.col(cols[(b + F.variant) % 3]), 'cloth');
      for (const rx of [-0.36, 0, 0.36]) xwRing(F, rx, y, z, 0.125, 0.012, XW_Z, XW_Y, rd, 'rope', 14, 6);
    }
    F.rod(-0.32, 0.83, 0.26, 0.28, 0.83, 0.26, 0.036, F.col('lacquerRed'), 'lacquer');
  }
});

/* 4. xanadu_caravan_bell_tug_standard */
FURN({
  key: 'xanadu_caravan_bell_tug_standard', name: 'Caravan pass standard with brass wind-bell cage and yak-tail tug',
  culture: 'xanadu', tier: 'common', type: 'banner', role: 'banner', setting: 'both',
  rooms: ['hall', 'yard', 'antechamber', 'shrine', 'gatehouse'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['stone', 'lacquer', 'gold', 'metal', 'hide', 'cloth'], w: 0.78, d: 0.72, h: 2.28, variants: 2,
  build: function (F) {
    const lq = F.col('lacquerRed'), gd = F.col('gold'), br = F.col('brass');
    F.frustum(0, 0, 0, 0.32, 0.24, 0.18, 0, F.col('granite'), 'stone', 8);
    xwLotusBase(F, 0, 0.18, 0, 0.15, 0.12, gd, F.col('goldDark'));
    F.cyl(0, 0.30, 0, 0.026, 1.78, 0, lq, 'lacquer');
    /* brass spherical wind-bell cage & clapper at crest */
    xwRing(F, 0, 2.08, 0, 0.13, 0.012, XW_X, XW_Y, br, 'metal', 18, 6);
    xwRing(F, 0, 2.08, 0, 0.13, 0.012, XW_Z, XW_Y, br, 'metal', 18, 6);
    F.lathe(0, 2.01, 0, [[0.055, 0], [0.042, 0.06], [0.015, 0.11]], 0, gd, 'gold', { nu: 12 });
    F.cone(0, 2.20, 0, 0.030, 0.08, 0, gd, 'gold');
    /* shaggy white & dark yak-tail tug plumes + 5-colour wind-horse streamer */
    for (const s of [-1, 1]) {
      F.tube([
        [s * 0.04, 1.92, 0], [s * 0.15, 1.74, 0.03], [s * 0.18, 1.48, -0.02]
      ], (t) => 0.024 + Math.sin(t * Math.PI) * 0.038, F.col(s < 0 ? 'milkCream' : 'yakFelt'), 'fur', { seg: 8 });
    }
    F.rod(-0.34, 1.84, 0.04, 0.34, 1.84, 0.04, 0.014, gd, 'gold');
    F.decal(0, 0.78, 0.045, 0.60, 1.04, 0, 'xanadu_caravan_pennant_' + F.variant, function (g, W, H) {
      xwFramePaint(g, W, H, F.css(gd), F.css(lq), F.css(F.col(F.variant ? 'clothTurquoise' : 'clothSaffron')));
      xwWheel8(g, W * 0.5, H * 0.38, W * 0.28, F.css(lq), 3.0);
      xwAksara(g, W * 0.30, H * 0.68, W * 0.38, 1 + F.variant, F.css(lq));
    }, 'cloth');
  }
});

/* 5. xanadu_expat_samsarah_counting_desk */
FURN({
  key: 'xanadu_expat_samsarah_counting_desk', name: 'Resident Serai Factor samsarah counting desk with suanpan and assay scale',
  culture: 'xanadu', tier: 'common', type: 'desk', role: 'desk', setting: 'indoor', job: 'trading',
  rooms: ['study', 'shop', 'hall', 'library', 'court'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'lacquer', 'gold', 'metal', 'stone', 'cloth'], w: 1.68, d: 0.86, h: 0.96, variants: 2,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), lac = F.col('lacquerRed'), gd = F.col('gold'), br = F.col('brass');
    for (const sx of [-0.74, 0.74]) for (const sz of [-0.34, 0.34]) {
      xwCabLeg(F, sx, 0, sz, 0.74, Math.sign(sx), Math.sign(sz), 0.040, dk, 'wood', br, 'metal');
    }
    xwJaliPanel(F, 0, 0.60, 0.35, 1.44, 0.14, 0.03, 10, 2, lac, 'lacquer', gd, 'gold');
    F.box(0, 0.74, 0, 1.66, 0.06, 0.84, 0, wd, 'wood');
    /* three-sided pierced factor's gallery rail along back & sides */
    xwJaliPanel(F, 0, 0.80, -0.38, 1.58, 0.15, 0.03, 12, 2, dk, 'wood', gd, 'gold');
    /* rosewood suanpan abacus, black basalt touchstone, bullion scale & vermilion seal-paste box */
    F.box(-0.38, 0.80, 0.08, 0.38, 0.025, 0.22, 0.08, dk, 'wood');
    for (let r = 0; r < 7; r++) F.rod(-0.52 + r * 0.046, 0.825, -0.01, -0.52 + r * 0.046, 0.825, 0.17, 0.006, gd, 'gold');
    F.box(0.06, 0.80, 0.12, 0.16, 0.025, 0.10, -0.1, F.col('basaltSlate'), 'stone');
    F.lathe(0.42, 0.80, -0.04, [[0.06, 0], [0.02, 0.12], [0.03, 0.16]], 0, br, 'metal', { nu: 12 });
    F.rod(0.28, 0.95, -0.04, 0.56, 0.95, -0.04, 0.007, gd, 'gold');
    F.box(-0.04, 0.80, -0.14, 0.34, 0.045, 0.24, 0, F.col('paper'), 'cloth');
    F.cyl(0.24, 0.80, 0.16, 0.042, 0.035, 0, lac, 'lacquer');
  }
});

/* 6. xanadu_expat_sample_vitrine_cabinet */
FURN({
  key: 'xanadu_expat_sample_vitrine_cabinet', name: 'Pagoda-crowned expat trade-sample vitrine (pearls, jade & crude assay)',
  culture: 'xanadu', tier: 'court', type: 'storage', role: 'cabinet', setting: 'indoor', job: 'trading',
  rooms: ['shop', 'study', 'hall', 'library', 'treasury'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['lacquer', 'timber', 'glass', 'gold', 'nacre', 'jade', 'cloth'], w: 1.38, d: 0.62, h: 1.88, variants: 2,
  build: function (F) {
    const lac = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold');
    for (const sx of [-0.58, 0.58]) for (const sz of [-0.21, 0.21]) {
      xwCabLeg(F, sx, 0, sz, 0.18, Math.sign(sx), Math.sign(sz), 0.036, bk, 'lacquer', gd, 'gold');
    }
    /* lower locked red-lacquer sample drawers */
    F.box(0, 0.18, -0.02, 1.30, 0.52, 0.54, 0, lac, 'lacquer');
    for (const sx of [-0.30, 0.30]) {
      F.box(sx, 0.24, 0.255, 0.52, 0.40, 0.02, 0, bk, 'lacquer');
      xwDisc(F, sx * 0.35, 0.44, 0.27, 0.04, 0.012, gd, 'gold');
    }
    /* glazed display case with two shelves of Ring Sea nacre pearls, Geomancer crude jars & jade */
    F.box(0, 0.70, -0.26, 1.28, 0.90, 0.04, 0, bk, 'lacquer');
    F.box(0, 0.72, 0.00, 1.24, 0.86, 0.44, 0, F.col('glassClear'), 'glass');
    F.box(0, 1.14, 0.00, 1.20, 0.03, 0.40, 0, F.col('timberRoseDark'), 'wood');
    /* crimson velvet Ring Sea pearl-sizing casket */
    F.box(-0.34, 0.74, 0.02, 0.28, 0.06, 0.20, 0.12, F.col('clothMaroon'), 'cloth');
    for (let p = 0; p < 4; p++) F.ball(-0.40 + p * 0.045, 0.81, 0.02, 0.018, F.col('pearl'), 'nacre');
    /* Geomancer crude-oil hydrometer cylinder & carved nephrite jade boulder */
    F.cyl(0.04, 0.74, 0.02, 0.055, 0.28, 0, F.col('crudeAmber'), 'glass');
    F.ell(0.36, 0.84, 0.02, 0.11, 0.09, 0.08, 0.3, F.col('jade'), 'jade');
    F.lathe(-0.24, 1.17, 0.0, [[0.06, 0], [0.10, 0.09], [0.05, 0.22]], 0, F.col('pearl'), 'nacre', { nu: 14 });
    F.lathe(0.24, 1.17, 0.0, [[0.07, 0], [0.11, 0.08], [0.09, 0.18]], 0, F.col('emerald'), 'jade', { nu: 14 });
    /* swept pagoda vitrine roof */
    xwPagodaCanopy(F, 0, 1.60, 0.02, 1.32, 0.50, 0.28, lac, 'lacquer', bk, 'lacquer', gd, false);
  }
});

/* 7. xanadu_expat_treaty_strongbox_plinth */
FURN({
  key: 'xanadu_expat_treaty_strongbox_plinth', name: 'Lotus marble plinth with diplomatic treaty strongbox and tiger paiza',
  culture: 'xanadu', tier: 'court', type: 'storage', role: 'strongbox', setting: 'indoor',
  rooms: ['court', 'study', 'hall', 'treasury', 'antechamber'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['stone', 'lacquer', 'gold', 'metal', 'cloth'], w: 1.04, d: 0.72, h: 1.12, variants: 1,
  build: function (F) {
    const lac = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold'), ir = F.col('iron');
    F.box(0, 0, 0, 1.02, 0.16, 0.70, 0, F.col('marbleWhite'), 'stone');
    F.box(0, 0.16, 0, 0.88, 0.28, 0.58, 0, F.col('marbleVein'), 'stone');
    xwLotusBase(F, 0, 0.44, 0, 0.34, 0.14, gd, F.col('goldDark'));
    /* triple-strapped iron & vermilion lacquer treaty chest */
    F.box(0, 0.58, 0, 0.86, 0.34, 0.54, 0, lac, 'lacquer');
    F.hipRoof(0, 0.92, 0, 0.88, 0.08, 0.56, 0, bk, 'lacquer');
    for (const bx of [-0.28, 0, 0.28]) F.box(bx, 0.58, 0, 0.045, 0.35, 0.56, 0, ir, 'metal');
    /* upright gilt diplomatic tiger-head paiza tablet on stand */
    F.lathe(0, 1.00, 0, [[0.07, 0], [0.05, 0.03], [0.09, 0.11]], 0, gd, 'gold', { nu: 14 });
    F.decal(0, 0.64, 0.285, 0.44, 0.22, 0, 'xanadu_treaty_paiza', function (g, W, H) {
      xwFramePaint(g, W, H, F.css(gd), F.css(F.col('clothSaffron')), F.css(lac));
      xwWheel8(g, W * 0.5, H * 0.5, H * 0.34, F.css(gd), 2.2);
    }, 'cloth');
  }
});

/* 8. xanadu_expat_charter_screen */
FURN({
  key: 'xanadu_expat_charter_screen', name: 'Three-panel gilt-lacquer concession charter and trade-route screen',
  culture: 'xanadu', tier: 'court', type: 'screen', role: 'screen', setting: 'indoor',
  rooms: ['hall', 'study', 'court', 'antechamber', 'living'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['timber', 'lacquer', 'gold', 'cloth'], w: 1.84, d: 0.54, h: 1.86, variants: 2,
  build: function (F) {
    const dk = F.col('timberRoseDark'), lac = F.col('lacquerRed'), gd = F.col('gold');
    const panels = [[-0.58, 0.06, 0.24], [0, -0.05, 0], [0.58, 0.06, -0.24]];
    for (let i = 0; i < 3; i++) {
      const [px, pz, ry] = panels[i];
      xwAt(F, px, pz, ry, function () {
        for (const sx of [-0.26, 0.26]) {
          F.box(sx, 0, 0, 0.08, 0.06, 0.32, 0, dk, 'wood');
          F.cyl(sx, 0.06, 0, 0.026, 1.74, 0, dk, 'wood');
          F.ball(sx, 1.82, 0, 0.028, gd, 'gold');
        }
        F.box(0, 0.14, 0, 0.54, 0.34, 0.035, 0, lac, 'lacquer');
        xwJaliPanel(F, 0, 1.48, 0, 0.54, 0.28, 0.035, 5, 2, dk, 'wood', gd, 'gold');
        F.box(0, 0.50, 0, 0.52, 0.96, 0.028, 0, lac, 'lacquer');
        F.decal(0, 0.54, 0.018, 0.44, 0.88, 0, 'xanadu_charter_panel_' + i + '_' + F.variant, function (g, W, H) {
          xwFramePaint(g, W, H, F.css(gd), F.css(lac), F.css(F.col(i === 1 ? 'azureDeep' : 'lacquerBlack')));
          xwWheel8(g, W * 0.5, H * 0.34, W * 0.28, F.css(gd), 2.5);
          xwAksara(g, W * 0.28, H * 0.64, W * 0.42, i + 1, F.css(gd));
        }, 'cloth');
      });
    }
  }
});

/* 9. twohorns_sinter_steam_kang */
FURN({
  key: 'twohorns_sinter_steam_kang', name: 'Two-Horns geothermal sinter-slab steam kang berth',
  culture: 'xanadu', tier: 'common', type: 'bed', role: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'dormitory', 'cottage', 'inn', 'barracks', 'living'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['stone', 'metal', 'hide', 'cloth', 'timber'], w: 2.06, d: 1.26, h: 0.76, variants: 2,
  build: function (F) {
    /* coursed basalt steam-flue box with pale travertine sinter cap & bronze vent grilles */
    F.box(0, 0, -0.01, 2.02, 0.38, 1.22, 0, F.col('basaltSlate'), 'stone');
    F.box(0, 0.38, 0, 2.06, 0.07, 1.26, 0, F.col('sinterCream'), 'stone');
    for (const vx of [-0.62, 0.62]) {
      xwRing(F, vx, 0.20, 0.605, 0.085, 0.014, XW_X, XW_Y, F.col('brass'), 'metal', 14, 6);
      F.rod(vx - 0.07, 0.20, 0.605, vx + 0.07, 0.20, 0.605, 0.008, F.col('brass'), 'metal');
    }
    /* tarred yak-felt pad, sulfur-yellow whiteout-striped wool blanket & juniper neck-bolster */
    F.box(0, 0.45, -0.02, 1.92, 0.05, 1.12, 0, F.col('yakFelt'), 'hide');
    F.pillow(0, 0.54, 0.04, 1.84, 0.11, 0.98, 0, F.col('slatePanel'), 'cloth', { side: 0.45, puff: 0.35 });
    for (const bz of [-0.14, 0.22]) {
      F.box(0, 0.595, bz, 1.80, 0.012, 0.09, 0, F.col('sulfurYellow'), 'cloth');
    }
    F.bolster(-0.68, 0.64, -0.02, 0.88, 0.095, F.TAU / 4, F.col('sulfurYellow'), 'cloth');
    F.box(0, 0.45, -0.58, 1.98, 0.28, 0.06, 0, F.col('juniperTally'), 'wood');
  }
});

/* 10. twohorns_split_tally_archive_rack */
FURN({
  key: 'twohorns_split_tally_archive_rack', name: 'Hall-of-Tally-Marks split-juniper archive rack with ibex horns',
  culture: 'xanadu', tier: 'common', type: 'rack', role: 'rack', setting: 'both', job: 'customs',
  rooms: ['study', 'archive', 'hall', 'gatehouse', 'shop', 'storage'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['stone', 'timber', 'metal', 'bone', 'lacquer'], w: 1.52, d: 0.48, h: 1.78, variants: 2,
  build: function (F) {
    F.box(0, 0, -0.02, 1.48, 0.16, 0.44, 0, F.col('basaltSlate'), 'stone');
    for (const sx of [-0.66, 0.66]) {
      F.box(sx, 0.16, -0.06, 0.10, 1.42, 0.32, 0, F.col('juniperTally'), 'wood');
    }
    F.box(0, 0.16, -0.20, 1.42, 1.40, 0.05, 0, F.col('basaltSlate'), 'stone');
    F.box(0, 1.54, -0.04, 1.50, 0.08, 0.38, 0, F.col('iron'), 'metal');
    /* three iron suspension bars hung with V-notched split juniper caravan tallies & red wax bullae */
    for (let row = 0; row < 3; row++) {
      const yBar = 0.56 + row * 0.42;
      F.rod(-0.64, yBar, 0.02, 0.64, yBar, 0.02, 0.014, F.col('iron'), 'metal');
      for (let t = 0; t < 8; t++) {
        const x = -0.52 + t * 0.148;
        F.box(x, yBar - 0.30, 0.02, 0.045, 0.28, 0.025, (t % 2 - 0.5) * 0.08, F.col('juniperTally'), 'wood');
        F.ball(x, yBar - 0.31, 0.03, 0.018, F.col('wax'), 'lacquer');
      }
    }
    /* crowning pair of swept annulated Two-Horns ibex horns */
    for (const s of [-1, 1]) {
      F.tube([
        [s * 0.06, 1.62, 0.02],
        [s * 0.26, 1.75, 0.06],
        [s * 0.48, 1.70, -0.02],
        [s * 0.58, 1.58, 0.08]
      ], (t) => 0.042 - 0.022 * t, F.col('hornDark'), 'bone', { seg: 9 });
    }
  }
});

/* 11. twohorns_sulfur_cresset_stove */
FURN({
  key: 'twohorns_sulfur_cresset_stove', name: 'Hexagonal basalt and iron pass-bothy sulfur cresset stove',
  culture: 'xanadu', tier: 'common', type: 'stove', role: 'hearth', setting: 'both',
  rooms: ['cottage', 'dormitory', 'hall', 'inn', 'kitchen', 'yard'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'metal', 'emissive'], w: 0.92, d: 0.88, h: 1.34, variants: 2,
  build: function (F) {
    /* hexagonal basalt hearth base & riveted cast-iron cresset fire-basket */
    F.frustum(0, 0, 0, 0.44, 0.38, 0.24, 0, F.col('basaltSlate'), 'stone', 6);
    F.lathe(0, 0.24, 0, [[0.28, 0], [0.34, 0.16], [0.36, 0.36], [0.30, 0.36]], 0, F.col('iron'), 'metal', { nu: 12 });
    for (let k = 0; k < 6; k++) {
      const a = (k / 6) * F.TAU;
      F.cyl(Math.cos(a) * 0.34, 0.26, Math.sin(a) * 0.34, 0.016, 0.62, 0, F.col('iron'), 'metal');
    }
    /* glowing sulfur-amber coal bed & snow-melting copper kettle suspended from trammel hood */
    F.ell(0, 0.58, 0, 0.26, 0.07, 0.26, 0, F.col('ember'), 'glow');
    F.cone(0, 0.62, 0, 0.13, 0.20, 0, F.col('sulfurYellow'), 'glow');
    F.frustum(0, 0.88, 0, 0.38, 0.14, 0.30, 0, F.col('iron'), 'metal', 6);
    F.cyl(0, 1.18, 0, 0.11, 0.16, 0, F.col('iron'), 'metal');
    F.lathe(0.02, 0.68, 0.02, [[0.08, 0], [0.12, 0.07], [0.09, 0.15]], 0, F.col('copperWarm'), 'metal', { nu: 14 });
  }
});

/* ======================================================================
   The guilds and merchant houses, and the Prismatic Orders (settlements/xanadu/GUILDS-FITS-PROPS-SCOPE.md sections 4 and 8,
   2026-12-07): the money changer's counter, the goldsmith's case, the spicers' sorting table and saffron screens, the dyers'
   skein rack, the lacquerers' drying cabinet, the Golden Tears' counting desk and armoury rack, the Rare Devisers' vitrine and
   licence register, the serai keeper's counter and tack wall; the Flashing Eye's bearing table, the Beacon's lens rack, the
   Iridescent Order's spectrum window, the Azure Dream's cot pair, the Tempest's arms rack, the White Lily's ward bed and latex
   trays. Script is the sound-grid aksara (xwAksara), never Latin.
   ====================================================================== */
/* a teardrop (the Golden Tears' mark), point up, its round at (cx, cy) */
function xgTear(g, cx, cy, r, col) {
  g.save(); g.fillStyle = col; g.beginPath();
  g.moveTo(cx, cy - r * 1.7);
  g.quadraticCurveTo(cx + r * 1.15, cy - r * 0.3, cx + r, cy);
  g.arc(cx, cy, r, 0, Math.PI);
  g.quadraticCurveTo(cx - r * 1.15, cy - r * 0.3, cx, cy - r * 1.7);
  g.fill(); g.restore();
}
/* the White Lily: three petals and a stem */
function xgLily(g, cx, cy, s, col, stemCol) {
  g.save();
  g.strokeStyle = stemCol; g.lineWidth = Math.max(1.5, s * 0.06);
  g.beginPath(); g.moveTo(cx, cy + s * 0.1); g.quadraticCurveTo(cx + s * 0.1, cy + s * 0.5, cx, cy + s * 0.8); g.stroke();
  g.fillStyle = col;
  for (const a of [-0.7, 0, 0.7]) {
    g.beginPath(); g.ellipse(cx + Math.sin(a) * s * 0.22, cy - Math.cos(a) * s * 0.18, s * 0.12, s * 0.3, a, 0, Math.PI * 2); g.fill();
  }
  g.restore();
}
/* a skein of dyed yarn hung over a pole at (x, yp, zc), L long */
function xgSkein(F, x, yp, zc, L, col) {
  const pts = [], top = yp + 0.048;
  for (let i = 0; i <= 18; i++) {
    const t = (i / 18) * F.TAU;
    pts.push([x + 0.01 * Math.sin(2 * t), top - L / 2 + (L / 2) * Math.cos(t), zc + 0.052 * Math.sin(t)]);
  }
  F.tube(pts, 0.022, col, 'cloth', { seg: 6 });
  F.ell(x, top - L + 0.02, zc, 0.03, 0.04, 0.03, 0, col, 'cloth');
}

FURN({
  key: 'xanadu_guild_money_changer_counter', name: 'Money changer\'s counter with brass grille, coin balance and rate board', culture: 'xanadu', tier: 'common',
  type: 'counter', role: 'counter', setting: 'indoor', job: 'trading',
  rooms: ['counting_house', 'shop', 'market', 'store'], anchor: 'floor', clearance: { front: 1.0, back: 0.7 },
  materials: ['timber', 'lacquer', 'metal', 'gold', 'stone'], w: 1.8, d: 0.8, h: 1.3, variants: 1,
  build: function (F) {
    /* a rosewood counter of three fielded panels between turned colonnettes; on its top a brass grille with a pass arch, the
       rate board hung on it, and behind it the changer's balance, coin stacks, a heaped tray, the touchstone and a counting frame */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), br = F.col('brass'), gd = F.col('gold'), ag = F.col('fishSilver'), bk = F.col('lacquerBlack');
    F.box(0, 0, -0.01, 1.76, 0.1, 0.74, 0, dk, 'wood');
    F.box(0, 0.1, -0.02, 1.66, 0.8, 0.66, 0, wd, 'wood');
    for (let i = 0; i < 3; i++) {
      const x = -0.54 + i * 0.54;
      F.box(x, 0.2, 0.32, 0.46, 0.6, 0.02, 0, dk, 'wood');
      F.box(x, 0.26, 0.335, 0.38, 0.48, 0.02, 0, i === 1 ? F.col('lacquerRed') : wd, i === 1 ? 'lacquer' : 'wood');
    }
    F.decal(0, 0.3, 0.347, 0.32, 0.4, 0, 'xanadu_guild_changer_front', function (g, W, H) {
      const b = xwFramePaint(g, W, H, F.css(gd), F.css(F.col('lacquerRed')), F.css(F.col('clothMaroon')));
      xwWheel8(g, W * 0.5, H * 0.3, W * 0.26, F.css(gd), 2.2);
      xwAksara(g, W * 0.3, H * 0.58, W * 0.4, 3, F.css(gd));
      g.fillStyle = F.css(gd); g.beginPath(); g.arc(W * 0.5, H - b * 1.6, W * 0.06, 0, Math.PI * 2); g.fill();
    }, 'lacquer');
    for (const x of [-0.81, -0.27, 0.27, 0.81]) {
      F.lathe(x, 0.1, 0.355, [[0.036, 0], [0.028, 0.06], [0.024, 0.3], [0.034, 0.4], [0.024, 0.5], [0.028, 0.76], [0.036, 0.8]], 0, dk, 'wood', { nu: 10 });
    }
    F.box(0, 0.9, 0, 1.8, 0.05, 0.8, 0, dk, 'wood');
    /* the drawers on the changer's side */
    for (const x of [-0.54, 0, 0.54]) {
      F.box(x, 0.56, -0.36, 0.46, 0.24, 0.02, 0, dk, 'wood');
      F.ball(x, 0.68, -0.38, 0.02, br, 'metal');
    }
    /* the grille: two turned posts, a top rail, bars, the pass arch */
    for (const x of [-0.86, 0.86]) F.lathe(x, 0.95, 0.33, [[0.032, 0], [0.026, 0.04], [0.018, 0.3], [0.03, 0.33], [0.0, 0.35]], 0, br, 'metal', { nu: 10 });
    F.rod(-0.86, 1.27, 0.33, 0.86, 1.27, 0.33, 0.01, br, 'metal');
    for (let x = -0.78; x <= 0.79; x += 0.08) {
      if (Math.abs(x) < 0.2) continue;
      F.rod(x, 0.95, 0.33, x, 1.27, 0.33, 0.005, br, 'metal');
    }
    xwArc(F, 0, 1.05, 0.33, 0.19, 0.01, 0, Math.PI, XW_X, XW_Y, br, 'metal', 14, 6);
    F.box(-0.5, 1.03, 0.355, 0.5, 0.2, 0.02, 0, bk, 'lacquer');
    F.decal(-0.5, 1.045, 0.367, 0.46, 0.17, 0, 'xanadu_guild_changer_rates', function (g, W, H) {
      g.fillStyle = F.css(bk); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(gd); g.lineWidth = 2; g.strokeRect(3, 3, W - 6, H - 6);
      for (let r = 0; r < 3; r++) {
        const y = H * 0.1 + r * H * 0.29, s = H * 0.24;
        g.fillStyle = F.css(r === 1 ? ag : gd); g.beginPath(); g.arc(W * 0.1, y + s * 0.5, s * 0.36, 0, Math.PI * 2); g.fill();
        for (let k = 0; k < 4; k++) xwAksara(g, W * 0.2 + k * W * 0.19, y, s, r * 4 + k + 1, F.css(F.col('clothSaffron')));
      }
    }, 'lacquer');
    /* the balance */
    F.lathe(0.38, 0.95, -0.08, [[0.07, 0], [0.06, 0.02], [0.015, 0.05], [0.012, 0.28], [0.02, 0.3]], 0, br, 'metal', { nu: 12 });
    F.rod(0.2, 1.25, -0.08, 0.56, 1.25, -0.08, 0.006, br, 'metal');
    for (const px of [0.22, 0.54]) {
      F.rod(px, 1.25, -0.08, px, 1.06, -0.08, 0.005, br, 'metal');
      F.lathe(px, 1.03, -0.08, [[0.004, 0], [0.05, 0.01], [0.056, 0.022]], 0, br, 'metal', { nu: 12 });
    }
    /* coin stacks, gold and silver */
    const st = [[-0.08, -0.2], [0.0, -0.12], [0.08, -0.24], [-0.16, -0.1], [0.14, -0.06]];
    for (let i = 0; i < st.length; i++) F.cyl(st[i][0], 0.95, st[i][1], 0.02, F.rr(0.02, 0.06), 0, i % 2 ? ag : gd, i % 2 ? 'metal' : 'gold');
    /* the heaped tray, the touchstone, the counting frame */
    F.lathe(-0.56, 0.95, -0.14, [[0.0, 0], [0.11, 0.004], [0.13, 0.02], [0.135, 0.03]], 0, br, 'metal', { nu: 16 });
    F.ell(-0.56, 0.965, -0.14, 0.1, 0.014, 0.1, 0, gd, 'gold');
    F.box(0.04, 0.95, 0.14, 0.14, 0.02, 0.08, 0.1, F.col('basaltSlate'), 'stone');
    F.box(-0.32, 0.95, 0.14, 0.34, 0.025, 0.16, 0, dk, 'wood');
    for (let r = 0; r < 7; r++) F.rod(-0.46 + r * 0.046, 0.985, 0.07, -0.46 + r * 0.046, 0.985, 0.21, 0.005, gd, 'gold');
  }
});

FURN({
  key: 'xanadu_guild_goldsmith_display_case', name: 'Goldsmith\'s glazed display case of torcs, bangles and gems', culture: 'xanadu', tier: 'court',
  type: 'storage', role: 'vitrine', setting: 'indoor', job: 'trading',
  rooms: ['shop', 'counting_house', 'hall', 'treasury'], anchor: 'floor', clearance: { front: 0.9, back: 0.5 },
  materials: ['lacquer', 'gold', 'glass', 'cloth', 'jade', 'nacre'], w: 1.5, d: 0.7, h: 1.27, variants: 1,
  build: function (F) {
    /* a red-lacquer carcase on cabriole legs with a jali apron, a gilt plaque between its drawers; on it a glass case with
       gilt corner posts over stepped velvet: a torc on its stand, bangles on a cone, a chain and pendant, rings on a roll,
       a goblet, a dish of gems; a black cornice with turned gilt finials */
    const lac = F.col('lacquerRed'), bk = F.col('lacquerBlack'), gd = F.col('gold'), gk = F.col('goldDark'), mr = F.col('clothMaroon');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) xwCabLeg(F, sx * 0.66, 0, sz * 0.27, 0.42, sx, sz, 0.036, bk, 'lacquer', gd, 'gold');
    xwJaliPanel(F, 0, 0.3, 0.3, 1.2, 0.12, 0.025, 10, 2, bk, 'lacquer', gd, 'gold');
    F.box(0, 0.42, 0, 1.44, 0.36, 0.62, 0, lac, 'lacquer');
    for (const sx of [-0.42, 0.42]) {
      F.box(sx, 0.47, 0.315, 0.5, 0.26, 0.02, 0, bk, 'lacquer');
      F.ball(sx, 0.6, 0.335, 0.02, gd, 'gold');
    }
    F.box(0, 0.48, 0.318, 0.3, 0.24, 0.02, 0, gd, 'gold');
    F.decal(0, 0.5, 0.331, 0.26, 0.2, 0, 'xanadu_guild_goldsmith_plaque', function (g, W, H) {
      g.fillStyle = F.css(gk); g.fillRect(0, 0, W, H);
      xwWheel8(g, W * 0.28, H * 0.5, H * 0.3, F.css(lac), 2.2);
      xwAksara(g, W * 0.52, H * 0.22, H * 0.56, 5, F.css(lac));
    }, 'gold');
    F.box(0, 0.78, 0, 1.48, 0.03, 0.66, 0, gd, 'gold');
    F.box(0, 0.815, 0, 1.36, 0.37, 0.56, 0, F.col('glassClear'), 'glass');
    for (const sx of [-0.69, 0.69]) for (const sz of [-0.29, 0.29]) F.rod(sx, 0.81, sz, sx, 1.19, sz, 0.014, gd, 'gold');
    F.box(0, 0.82, 0, 1.28, 0.03, 0.5, 0, mr, 'cloth');
    F.box(0, 0.85, -0.13, 1.2, 0.1, 0.18, 0, mr, 'cloth');
    /* the torc on its stand */
    F.lathe(-0.42, 0.95, -0.13, [[0.04, 0], [0.015, 0.02], [0.012, 0.12], [0.05, 0.15], [0.0, 0.19]], 0, F.col('jade'), 'jade', { nu: 14 });
    xwArc(F, -0.42, 1.08, -0.13, 0.062, 0.008, 0.5, F.TAU - 0.5, XW_X, XW_Z, gd, 'gold', 16, 6);
    /* bangles on a cone */
    F.frustum(0, 0.95, -0.13, 0.05, 0.02, 0.17, 0, bk, 'lacquer', 10);
    for (let i = 0; i < 3; i++) xwRing(F, 0, 0.985 + i * 0.04, -0.13, 0.046 - i * 0.008, 0.007, XW_X, XW_Z, i === 1 ? gk : gd, 'gold', 16, 5);
    /* the goblet */
    F.lathe(0.42, 0.95, -0.13, [[0.035, 0], [0.01, 0.02], [0.008, 0.08], [0.04, 0.12], [0.045, 0.17]], 0, gd, 'gold', { nu: 14 });
    /* a chain and its pendant on the front tier */
    const ch = [];
    for (let i = 0; i <= 10; i++) { const t = i / 10; ch.push([-0.22 + 0.44 * t, 0.855, 0.12 + 0.07 * Math.sin(t * Math.PI)]); }
    F.tube(ch, 0.005, gd, 'gold', { seg: 5 });
    F.ball(0, 0.87, 0.21, 0.02, F.col('ruby'), 'jade');
    /* rings on a velvet roll */
    F.rod(0.24, 0.87, 0.06, 0.46, 0.87, 0.06, 0.018, mr, 'cloth');
    for (const x of [0.28, 0.33, 0.38, 0.43]) xwRing(F, x, 0.87, 0.06, 0.022, 0.004, XW_Z, XW_Y, gd, 'gold', 12, 5);
    /* a dish of gems */
    F.lathe(-0.4, 0.85, 0.08, [[0.0, 0], [0.08, 0.005], [0.09, 0.02]], 0, gk, 'gold', { nu: 14 });
    const gems = ['ruby', 'emerald', 'lapis', 'pearl'];
    for (let i = 0; i < 4; i++) F.ball(-0.43 + (i % 2) * 0.06, 0.875, 0.06 + Math.floor(i / 2) * 0.05, 0.02, F.col(gems[i]), gems[i] === 'pearl' ? 'nacre' : 'jade');
    /* the cornice and its finials */
    F.box(0, 1.19, 0, 1.44, 0.03, 0.62, 0, bk, 'lacquer');
    F.box(0, 1.22, 0, 1.36, 0.02, 0.54, 0, gd, 'gold');
    for (const sx of [-0.66, 0.66]) for (const sz of [-0.25, 0.25]) F.lathe(sx, 1.22, sz, [[0.025, 0], [0.03, 0.012], [0.01, 0.035], [0.0, 0.05]], 0, gd, 'gold', { nu: 10 });
  }
});

FURN({
  key: 'xanadu_guild_spice_sorting_table', name: 'Spicers\' sorting table of graded heaps, scoops and sieve', culture: 'xanadu', tier: 'common',
  type: 'workstation', setting: 'indoor', job: 'trading',
  rooms: ['workshop', 'store', 'ds_spice_shop'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'food', 'ceramic', 'metal', 'cloth'], w: 1.6, d: 0.9, h: 1.08, variants: 1,
  build: function (F) {
    /* a rosewood table on turned legs and mortised stretchers, its lipped top cut by rails into four compartments of heaped
       spice (turmeric, saffron, chilli, cinnamon, each sorted to two grades), a back rail of hanging scoops and a sieve, the
       label board on its apron, and celadon jars on the shelf below */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), br = F.col('brass');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      F.lathe(sx * 0.72, 0, sz * 0.38, [[0.04, 0], [0.032, 0.05], [0.028, 0.2], [0.038, 0.32], [0.026, 0.44], [0.03, 0.74], [0.04, 0.78]], 0, dk, 'wood', { nu: 10 });
    }
    for (const sz of [-0.38, 0.38]) F.box(0, 0.12, sz, 1.4, 0.05, 0.04, 0, dk, 'wood');
    for (const sx of [-0.72, 0.72]) F.box(sx, 0.12, 0, 0.04, 0.05, 0.72, 0, dk, 'wood');
    F.box(0, 0.17, 0, 1.4, 0.03, 0.72, 0, wd, 'wood');
    for (const x of [-0.45, 0, 0.45]) {
      F.lathe(x, 0.2, 0, [[0.07, 0], [0.11, 0.06], [0.1, 0.18], [0.05, 0.24], [0.055, 0.27]], 0, F.col('clayCeladon'), 'ceramic', { nu: 14 });
      F.lathe(x, 0.47, 0, [[0.06, 0], [0.04, 0.03], [0.012, 0.05]], 0, wd, 'wood', { nu: 10 });
    }
    F.box(0, 0.78, 0, 1.6, 0.05, 0.9, 0, wd, 'wood');
    for (const sz of [-0.435, 0.435]) F.box(0, 0.83, sz, 1.6, 0.05, 0.03, 0, dk, 'wood');
    for (const sx of [-0.785, 0.785]) F.box(sx, 0.83, 0, 0.03, 0.05, 0.84, 0, dk, 'wood');
    for (const x of [-0.4, 0, 0.4]) F.box(x, 0.83, 0, 0.02, 0.035, 0.84, 0, dk, 'wood');
    const spice = ['clothSaffron', 'saffronThread', 'ember', 'umber'];
    for (let i = 0; i < 4; i++) {
      const x = -0.6 + i * 0.4, c = F.col(spice[i]);
      F.ell(x, 0.835, -0.15, 0.15, 0.05, 0.2, F.rr(-0.3, 0.3), c, 'food');
      F.ell(x + F.rr(-0.04, 0.04), 0.835, 0.22, 0.1, 0.035, 0.12, F.rr(0, 3), F.shade(c, 0.14), 'food');
    }
    F.lathe(0.12, 0.83, 0.05, [[0.0, 0], [0.04, 0.01], [0.05, 0.04]], 0, br, 'metal', { nu: 12 });
    F.rod(0.12, 0.86, 0.05, 0.12, 0.865, 0.16, 0.008, br, 'metal');
    /* the back rail and what hangs on it */
    for (const sx of [-0.72, 0.72]) F.lathe(sx, 0.83, -0.41, [[0.025, 0], [0.02, 0.05], [0.018, 0.2], [0.026, 0.24]], 0, dk, 'wood', { nu: 10 });
    F.rod(-0.72, 1.04, -0.41, 0.72, 1.04, -0.41, 0.014, dk, 'wood');
    xwRing(F, -0.3, 0.94, -0.4, 0.07, 0.01, XW_X, XW_Y, wd, 'wood', 16, 6);
    F.ell(-0.3, 0.94, -0.4, 0.064, 0.064, 0.01, 0, F.col('clothIvory'), 'cloth');
    F.rod(-0.3, 1.04, -0.41, -0.3, 1.01, -0.41, 0.005, br, 'metal');
    for (const x of [0.1, 0.3, 0.5]) {
      F.rod(x, 1.04, -0.41, x, 0.95, -0.41, 0.005, br, 'metal');
      F.lathe(x, 0.89, -0.41, [[0.0, 0], [0.03, 0.01], [0.035, 0.06]], 0, br, 'metal', { nu: 10 });
    }
    /* the label board on the apron */
    F.box(0, 0.66, 0.43, 1.4, 0.12, 0.02, 0, dk, 'wood');
    F.decal(0, 0.67, 0.443, 1.3, 0.1, 0, 'xanadu_guild_spice_labels', function (g, W, H) {
      g.fillStyle = F.css(dk); g.fillRect(0, 0, W, H);
      for (let i = 0; i < 4; i++) {
        g.fillStyle = F.css(F.col(spice[i])); g.fillRect(W * (0.02 + i * 0.25), H * 0.15, W * 0.04, H * 0.7);
        for (let k = 0; k < 2; k++) xwAksara(g, W * (0.08 + i * 0.25) + k * H * 0.8, H * 0.1, H * 0.8, i * 2 + k + 1, F.css(F.col('clothSaffron')));
      }
    }, 'wood');
  }
});

FURN({
  key: 'xanadu_guild_saffron_drying_screens', name: 'Saffron drying screens of silk sieves over an ember brazier', culture: 'xanadu', tier: 'common',
  type: 'rack', role: 'drying_rack', setting: 'both', job: 'farming',
  rooms: ['workshop', 'store', 'yard', 'xa_lake_store'], anchor: 'floor', clearance: { front: 0.8, back: 0.4 },
  materials: ['timber', 'cloth', 'food', 'metal', 'emissive'], w: 1.2, d: 0.8, h: 1.4, variants: 1,
  build: function (F) {
    /* four turned posts with cleats carry four framed silk sieves of drying stigmas, one over another, above a brass bowl of
       low embers; the crest board names the grade */
    const wd = F.col('timberRoseLight'), dk = F.col('timberRoseDark'), br = F.col('brass'), sf = F.col('saffronThread');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      F.lathe(sx * 0.54, 0, sz * 0.34, [[0.035, 0], [0.03, 0.06], [0.026, 0.6], [0.032, 0.7], [0.026, 0.8], [0.026, 1.3], [0.034, 1.34]], 0, dk, 'wood', { nu: 10 });
      F.lathe(sx * 0.54, 1.34, sz * 0.34, [[0.03, 0], [0.034, 0.02], [0.012, 0.05], [0.0, 0.06]], 0, dk, 'wood', { nu: 10 });
    }
    for (const sz of [-0.34, 0.34]) F.box(0, 0.06, sz, 1.04, 0.05, 0.04, 0, dk, 'wood');
    for (const sx of [-0.54, 0.54]) F.box(sx, 0.06, 0, 0.04, 0.05, 0.64, 0, dk, 'wood');
    for (const y of [0.5, 0.74, 0.98, 1.22]) {
      for (const sx of [-0.51, 0.51]) F.rod(sx, y - 0.01, -0.34, sx, y - 0.01, 0.34, 0.012, dk, 'wood');
      for (const sz of [-0.3, 0.3]) F.box(0, y, sz, 1.0, 0.035, 0.03, 0, wd, 'wood');
      for (const sx of [-0.485, 0.485]) F.box(sx, y, 0, 0.03, 0.035, 0.57, 0, wd, 'wood');
      F.box(0, y + 0.008, 0, 0.94, 0.02, 0.56, 0, F.col('clothIvory'), 'cloth');
      for (let i = 0; i < 6; i++) {
        F.ell(-0.3 + (i % 3) * 0.3 + F.rr(-0.04, 0.04), y + 0.03, -0.12 + Math.floor(i / 3) * 0.24 + F.rr(-0.03, 0.03), 0.09, 0.01, 0.07, F.rr(0, 3), sf, 'food');
      }
    }
    /* the brazier */
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3;
      F.rod(Math.cos(a) * 0.15, 0, Math.sin(a) * 0.15, Math.cos(a) * 0.1, 0.13, Math.sin(a) * 0.1, 0.008, br, 'metal');
    }
    F.lathe(0, 0.12, 0, [[0.05, 0], [0.14, 0.04], [0.17, 0.12], [0.16, 0.13]], 0, br, 'metal', { nu: 16 });
    F.ell(0, 0.22, 0, 0.13, 0.03, 0.13, 0, F.col('ember'), 'glow');
    /* the crest board */
    F.box(0, 1.25, 0.34, 1.04, 0.08, 0.02, 0, dk, 'wood');
    F.decal(0, 1.255, 0.353, 0.9, 0.07, 0, 'xanadu_guild_saffron_board', function (g, W, H) {
      g.fillStyle = F.css(dk); g.fillRect(0, 0, W, H);
      for (let k = 0; k < 9; k++) xwAksara(g, W * 0.03 + k * W * 0.108, H * 0.08, H * 0.84, k + 3, F.css(k === 4 ? sf : F.col('clothSaffron')));
    }, 'wood');
  }
});

FURN({
  key: 'xanadu_guild_dye_skein_rack', name: 'Dyers\' A-frame rack of dyed silk skeins over a drip trough', culture: 'xanadu', tier: 'common',
  type: 'rack', role: 'drying_rack', setting: 'both', job: 'dyeing',
  rooms: ['workshop', 'store', 'yard'], anchor: 'floor', clearance: { front: 0.8, back: 0.8 },
  materials: ['timber', 'cloth', 'glass'], w: 1.86, d: 0.74, h: 2.0, variants: 2, variantNames: ['indigo and madder', 'weld and saffron'],
  build: function (F) {
    /* two A-frames on feet carry a top pole and two lower poles hung with skeins of dyed silk in the vale's colours, each
       twisted off at its foot; a trough below catches the drip, the dyer's lot mark painted on its front */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark');
    for (const x of [-0.84, 0.84]) {
      F.beam(x, 0, -0.32, x, 1.95, -0.02, 0.06, 0.06, dk, 'wood');
      F.beam(x, 0, 0.32, x, 1.95, 0.02, 0.06, 0.06, dk, 'wood');
      F.box(x, 0.6, 0, 0.05, 0.06, 0.44, 0, dk, 'wood');
      F.box(x, 0, 0, 0.1, 0.06, 0.74, 0, dk, 'wood');
    }
    F.rod(-0.9, 1.9, 0, 0.9, 1.9, 0, 0.03, wd, 'wood');
    for (const z of [-0.12, 0.12]) F.rod(-0.88, 1.22, z, 0.88, 1.22, z, 0.022, wd, 'wood');
    const set = F.variant ? ['sulfurYellow', 'clothSaffron', 'emerald', 'saffronThread', 'clothTurquoise', 'umber', 'peacockGreen', 'clothGoldBand']
      : ['lapis', 'ruby', 'azureDeep', 'clothMaroon', 'violetStorm', 'clothTurquoise', 'silkRose', 'nightBlue'];
    for (let i = 0; i < 8; i++) xgSkein(F, -0.7 + i * 0.2, 1.9, 0, 0.5, F.col(set[i]));
    for (let i = 0; i < 6; i++) {
      xgSkein(F, -0.6 + i * 0.24, 1.22, 0.12, 0.42, F.col(set[(i + 3) % 8]));
      xgSkein(F, -0.48 + i * 0.2, 1.22, -0.12, 0.4, F.col(set[(i + 5) % 8]));
    }
    /* the drip trough */
    F.box(0, 0, 0, 1.5, 0.04, 0.36, 0, dk, 'wood');
    for (const z of [-0.17, 0.17]) F.box(0, 0.04, z, 1.5, 0.12, 0.02, 0, wd, 'wood');
    for (const x of [-0.74, 0.74]) F.box(x, 0.04, 0, 0.02, 0.12, 0.32, 0, wd, 'wood');
    F.box(0, 0.04, 0, 1.46, 0.07, 0.32, 0, F.col('water'), 'glass');
    F.box(0, 0.06, 0.185, 0.5, 0.08, 0.02, 0, dk, 'wood');
    F.decal(0, 0.065, 0.198, 0.46, 0.07, 0, 'xanadu_guild_dye_lot_' + F.variant, function (g, W, H) {
      g.fillStyle = F.css(dk); g.fillRect(0, 0, W, H);
      g.fillStyle = F.css(F.col(set[0])); g.fillRect(W * 0.03, H * 0.15, H * 0.7, H * 0.7);
      for (let k = 0; k < 5; k++) xwAksara(g, W * 0.2 + k * W * 0.155, H * 0.08, H * 0.84, k + 1 + F.variant * 3, F.css(F.col('clothSaffron')));
    }, 'wood');
  }
});

FURN({
  key: 'xanadu_guild_lacquer_drying_cabinet', name: 'Lacquerers\' damp curing cabinet with sliding doors and drying ware', culture: 'xanadu', tier: 'common',
  type: 'storage', role: 'drying_cabinet', setting: 'indoor', job: 'carpentry',
  rooms: ['workshop', 'store'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'lacquer', 'metal', 'glass', 'ceramic', 'gold'], w: 1.4, d: 0.6, h: 1.92, variants: 1,
  build: function (F) {
    /* a tall rosewood cabinet over a copper water pan that keeps the air damp for the lacquer to cure; four shelves of drying
       bowls, trays, a lidded box and pots of raw lacquer; one sliding door shut (its panel painted in gold with the wheel and a
       column of script), the other slid behind it */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), bk = F.col('lacquerBlack'), rd = F.col('lacquerRed'), am = F.col('lacquerAmber'), gd = F.col('gold');
    F.box(0, 0.1, -0.28, 1.36, 1.76, 0.04, 0, dk, 'wood');
    F.box(0, 0, -0.01, 1.4, 0.1, 0.58, 0, dk, 'wood');
    for (const sx of [-0.67, 0.67]) F.box(sx, 0.1, -0.01, 0.04, 1.76, 0.58, 0, wd, 'wood');
    F.box(0, 1.86, -0.01, 1.4, 0.04, 0.58, 0, dk, 'wood');
    F.box(0, 1.9, -0.01, 1.36, 0.02, 0.54, 0, wd, 'wood');
    for (const y of [0.5, 0.86, 1.22, 1.56]) F.box(0, y, -0.02, 1.3, 0.025, 0.5, 0, wd, 'wood');
    F.box(0, 0.1, -0.02, 1.2, 0.05, 0.44, 0, F.col('copperWarm'), 'metal');
    F.box(0, 0.12, -0.02, 1.16, 0.025, 0.4, 0, F.col('water'), 'glass');
    const cols = [rd, bk, am];
    for (let i = 0; i < 4; i++) F.lathe(-0.45 + i * 0.3, 0.525, -0.02, [[0.03, 0], [0.06, 0.01], [0.09, 0.05], [0.095, 0.07]], 0, cols[i % 3], 'lacquer', { nu: 16 });
    for (const x of [-0.3, 0.25]) for (let k = 0; k < 3; k++) F.box(x, 0.885 + k * 0.03, -0.02, 0.32, 0.02, 0.24, 0, cols[(k + 1) % 3], 'lacquer');
    F.box(0.2, 1.245, -0.02, 0.3, 0.12, 0.22, 0, bk, 'lacquer');
    F.box(0.2, 1.365, -0.02, 0.32, 0.03, 0.24, 0, rd, 'lacquer');
    F.box(0.2, 1.31, 0.09, 0.3, 0.02, 0.02, 0, gd, 'gold');
    for (const x of [-0.4, -0.2]) F.lathe(x, 1.245, -0.02, [[0.04, 0], [0.05, 0.03], [0.045, 0.07]], 0, am, 'lacquer', { nu: 12 });
    for (const x of [-0.35, 0.0, 0.35]) {
      F.lathe(x, 1.585, -0.04, [[0.05, 0], [0.07, 0.05], [0.06, 0.14], [0.04, 0.17], [0.045, 0.19]], 0, F.col('crucibleClay'), 'ceramic', { nu: 12 });
      F.cyl(x, 1.76, -0.04, 0.04, 0.02, 0, am, 'lacquer');
    }
    /* the track and the doors */
    F.box(0, 1.82, 0.27, 1.36, 0.04, 0.04, 0, dk, 'wood');
    F.box(0, 0.1, 0.27, 1.36, 0.03, 0.04, 0, dk, 'wood');
    F.box(-0.31, 0.13, 0.245, 0.64, 1.69, 0.02, 0, bk, 'lacquer');
    for (const sx of [-0.64, -0.02]) F.box(sx, 0.13, 0.272, 0.04, 1.69, 0.03, 0, dk, 'wood');
    for (const y of [0.13, 1.78]) F.box(-0.33, y, 0.272, 0.6, 0.04, 0.03, 0, dk, 'wood');
    F.box(-0.33, 0.17, 0.267, 0.58, 1.61, 0.02, 0, bk, 'lacquer');
    F.decal(-0.33, 0.36, 0.279, 0.46, 1.2, 0, 'xanadu_guild_lacquer_door', function (g, W, H) {
      g.fillStyle = F.css(bk); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(gd); g.lineWidth = 2;
      for (let k = 0; k < 4; k++) { g.beginPath(); g.arc(W * (0.2 + 0.2 * k), H * 0.12 + (k % 2) * 10, W * 0.12, Math.PI, 0); g.stroke(); }
      xwWheel8(g, W * 0.5, H * 0.34, W * 0.28, F.css(gd), 2.4);
      for (let k = 0; k < 4; k++) xwAksara(g, W * 0.32, H * 0.54 + k * H * 0.1, W * 0.36, k + 2, F.css(gd));
    }, 'lacquer');
    F.ball(-0.06, 0.95, 0.297, 0.02, gd, 'gold');
  }
});

FURN({
  key: 'xanadu_tears_counting_desk', name: 'Golden Tears counting desk with dust balance, tear weights and pokes', culture: 'xanadu', tier: 'common',
  type: 'desk', role: 'desk', setting: 'indoor', job: 'trading',
  rooms: ['counting_house', 'study', 'treasury', 'hall'], anchor: 'floor', clearance: { front: 0.9, back: 0.7 },
  materials: ['timber', 'lacquer', 'gold', 'metal', 'hide', 'rope', 'cloth', 'stone'], w: 1.7, d: 0.85, h: 1.15, variants: 1,
  build: function (F) {
    /* the house's desk on cabriole legs behind a jali apron, a galleried back rail, and the emblem plaque (three gold tears
       under the wheel) hung at its front; on its top the gold-dust balance, a tray of teardrop weights, two leather pokes of
       dust, a copper dish of nuggets, the open ledger, an inkstone, and the house's cast tears on a velvet pad */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), lac = F.col('lacquerRed'), gd = F.col('gold'), br = F.col('brass'), lt = F.col('leatherTan');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) xwCabLeg(F, sx * 0.76, 0, sz * 0.34, 0.7, sx, sz, 0.04, dk, 'wood', br, 'metal');
    xwJaliPanel(F, 0, 0.58, 0.36, 1.44, 0.12, 0.03, 10, 2, lac, 'lacquer', gd, 'gold');
    F.box(0, 0.7, 0, 1.7, 0.06, 0.85, 0, wd, 'wood');
    xwJaliPanel(F, 0, 0.76, -0.385, 1.6, 0.16, 0.03, 12, 2, dk, 'wood', gd, 'gold');
    for (const x of [-0.1, 0.1]) F.rod(x, 0.58, 0.385, x, 0.56, 0.385, 0.005, br, 'metal');
    F.box(0, 0.4, 0.38, 0.3, 0.16, 0.02, 0, F.col('clothMaroon'), 'lacquer');
    F.decal(0, 0.405, 0.393, 0.28, 0.15, 0, 'xanadu_tears_desk_emblem', function (g, W, H) {
      g.fillStyle = F.css(F.col('clothMaroon')); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(gd); g.lineWidth = 2; g.strokeRect(3, 3, W - 6, H - 6);
      xwWheel8(g, W * 0.5, H * 0.32, H * 0.18, F.css(gd), 1.8);
      for (let k = 0; k < 3; k++) xgTear(g, W * (0.3 + k * 0.2), H * 0.76, H * 0.09, F.css(gd));
    }, 'lacquer');
    /* the balance */
    F.lathe(0.48, 0.76, -0.18, [[0.08, 0], [0.07, 0.02], [0.016, 0.05], [0.013, 0.34], [0.024, 0.37]], 0, br, 'metal', { nu: 12 });
    F.rod(0.3, 1.12, -0.18, 0.66, 1.12, -0.18, 0.007, gd, 'gold');
    for (const px of [0.32, 0.64]) {
      F.rod(px, 1.12, -0.18, px, 0.9, -0.18, 0.005, br, 'metal');
      F.lathe(px, 0.88, -0.18, [[0.004, 0], [0.05, 0.01], [0.056, 0.022]], 0, br, 'metal', { nu: 12 });
    }
    /* teardrop weights on their tray */
    F.lathe(0.2, 0.76, -0.22, [[0.0, 0], [0.09, 0.004], [0.1, 0.018]], 0, br, 'metal', { nu: 14 });
    for (let i = 0; i < 4; i++) {
      const s = 1 - i * 0.18;
      F.lathe(0.15 + (i % 2) * 0.09, 0.765, -0.26 + Math.floor(i / 2) * 0.08, [[0, 0], [0.02 * s, 0.01 * s], [0.024 * s, 0.025 * s], [0.016 * s, 0.045 * s], [0.0, 0.065 * s]], 0, gd, 'gold', { nu: 10 });
    }
    /* two pokes of dust */
    for (const [x, z] of [[-0.62, -0.22], [-0.48, -0.3]]) {
      F.lathe(x, 0.76, z, [[0.0, 0], [0.07, 0.02], [0.085, 0.08], [0.05, 0.14], [0.025, 0.15], [0.035, 0.19]], 0, lt, 'hide', { nu: 12 });
      xwRing(F, x, 0.91, z, 0.028, 0.006, XW_X, XW_Z, F.col('sinewTan'), 'rope', 12, 5);
    }
    /* the nugget dish */
    F.lathe(-0.25, 0.76, -0.02, [[0.0, 0], [0.1, 0.006], [0.12, 0.03], [0.125, 0.035]], 0, F.col('copperWarm'), 'metal', { nu: 16 });
    for (let i = 0; i < 6; i++) F.ball(-0.25 + Math.cos(i * 1.05) * 0.06, 0.785, -0.02 + Math.sin(i * 1.05) * 0.06, 0.02, gd, 'gold');
    /* the ledger, an inkstone and a pen */
    F.box(0.0, 0.76, 0.2, 0.24, 0.02, 0.32, 0.06, F.col('paper'), 'cloth');
    F.box(0.25, 0.76, 0.2, 0.24, 0.02, 0.32, -0.06, F.col('paper'), 'cloth');
    F.box(-0.3, 0.76, 0.24, 0.12, 0.02, 0.16, 0, F.col('basaltSlate'), 'stone');
    F.rod(0.4, 0.785, 0.12, 0.52, 0.785, 0.3, 0.005, dk, 'wood');
    /* the house's cast tears on velvet */
    F.box(0.6, 0.76, 0.22, 0.24, 0.02, 0.2, 0, F.col('clothMaroon'), 'cloth');
    for (let i = 0; i < 5; i++) F.ell(0.53 + (i % 3) * 0.07, 0.8, 0.18 + Math.floor(i / 3) * 0.08, 0.035, 0.02, 0.025, i * 0.7, gd, 'gold');
  }
});

FURN({
  key: 'xanadu_tears_armoury_rack', name: 'Golden Tears escort armoury: lances, matchlocks, sabres, shields and gold pans', culture: 'xanadu', tier: 'common',
  type: 'weapon', role: 'weapon_rack', setting: 'indoor',
  rooms: ['armoury', 'guard', 'barracks', 'counting_house'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'lacquer', 'metal', 'gold', 'hide', 'cloth', 'rope'], w: 1.9, d: 0.5, h: 2.1, variants: 1,
  build: function (F) {
    /* a boarded back with the house's crest; lances in a cradle rail, two bought matchlocks with their match cord, sabres in
       black scabbards on pegs, two round leather shields with gilt bosses, the prospectors' gold pans and a pick, a powder horn */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), lac = F.col('lacquerRed'), ir = F.col('iron'), gd = F.col('gold'),
      br = F.col('brass'), lt = F.col('leatherTan'), bk = F.col('lacquerBlack');
    F.box(0, 0.06, -0.23, 1.86, 1.88, 0.04, 0, dk, 'wood');
    F.box(0, 0, -0.06, 1.9, 0.12, 0.38, 0, dk, 'wood');
    F.box(0, 1.94, -0.2, 1.9, 0.12, 0.1, 0, lac, 'lacquer');
    F.decal(0, 1.95, -0.147, 0.7, 0.1, 0, 'xanadu_tears_rack_crest', function (g, W, H) {
      g.fillStyle = F.css(lac); g.fillRect(0, 0, W, H);
      for (let k = 0; k < 3; k++) xgTear(g, W * (0.07 + k * 0.06), H * 0.62, H * 0.17, F.css(gd));
      for (let k = 0; k < 5; k++) xwAksara(g, W * 0.3 + k * W * 0.13, H * 0.08, H * 0.84, k + 4, F.css(gd));
    }, 'lacquer');
    F.box(-0.6, 1.36, -0.15, 0.62, 0.05, 0.12, 0, wd, 'wood');
    /* the lances */
    for (const x of [-0.85, -0.76, -0.67]) {
      F.rod(x, 0.12, 0.08, x, 1.98, -0.17, 0.016, wd, 'wood');
      F.cone(x, 1.98, -0.17, 0.022, 0.11, 0, ir, 'metal');
      F.ball(x, 1.95, -0.165, 0.026, F.col('clothMaroon'), 'cloth');
    }
    /* two matchlocks */
    for (const x of [-0.48, -0.34]) {
      F.beam(x, 0.12, 0.05, x, 0.95, -0.09, 0.05, 0.07, wd, 'wood');
      F.rod(x, 0.85, -0.08, x, 1.78, -0.18, 0.012, ir, 'metal');
      F.box(x + 0.03, 0.88, -0.07, 0.02, 0.08, 0.03, 0, br, 'metal');
      xwRing(F, x + 0.06, 1.0, -0.1, 0.04, 0.005, XW_Z, XW_Y, F.col('sinewTan'), 'rope', 12, 5);
    }
    /* sabres on pegs */
    for (const x of [-0.08, 0.08]) {
      F.rod(x, 1.56, -0.21, x, 1.56, -0.12, 0.01, dk, 'wood');
      F.tube([[x, 1.54, -0.14], [x + 0.03, 1.2, -0.14], [x + 0.08, 0.86, -0.14]], 0.018, bk, 'lacquer', { seg: 8 });
      F.box(x, 1.54, -0.14, 0.08, 0.02, 0.03, 0, br, 'metal');
      F.rod(x, 1.56, -0.14, x - 0.02, 1.7, -0.14, 0.013, lt, 'hide');
      F.ball(x - 0.02, 1.71, -0.14, 0.02, gd, 'gold');
    }
    /* the shields */
    for (const [x, y] of [[0.66, 1.3], [0.62, 0.76]]) {
      F.ell(x, y, -0.17, 0.22, 0.22, 0.035, 0, lt, 'hide');
      xwRing(F, x, y, -0.15, 0.215, 0.012, XW_X, XW_Y, br, 'metal', 24, 6);
      F.ell(x, y, -0.14, 0.06, 0.06, 0.03, 0, gd, 'gold');
    }
    /* gold pans and a pick */
    for (const [x, y] of [[0.3, 1.36], [0.3, 1.0]]) {
      F.ell(x, y, -0.19, 0.15, 0.15, 0.02, 0, br, 'metal');
      xwRing(F, x, y, -0.18, 0.15, 0.008, XW_X, XW_Y, br, 'metal', 20, 5);
    }
    F.rod(0.22, 0.12, 0.06, 0.3, 0.7, -0.14, 0.016, wd, 'wood');
    F.beam(0.18, 0.71, -0.14, 0.44, 0.69, -0.14, 0.035, 0.03, ir, 'metal');
    /* the powder horn */
    F.rod(-0.24, 1.2, -0.21, -0.24, 1.2, -0.14, 0.008, dk, 'wood');
    F.tube([[-0.24, 1.18, -0.15], [-0.22, 1.05, -0.15], [-0.17, 0.97, -0.15]], function (t) { return 0.035 - 0.025 * t; }, F.col('hornDark'), 'hide', { seg: 8 });
  }
});

FURN({
  key: 'xanadu_devisers_artifact_vitrine', name: 'Rare Devisers\' licensed-artifact vitrine of Ancient salvage', culture: 'xanadu', tier: 'court',
  type: 'storage', role: 'vitrine', setting: 'indoor', job: 'trading',
  rooms: ['counting_house', 'hall', 'library', 'shop'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'lacquer', 'glass', 'cloth', 'metal', 'ceramic', 'stone'], w: 1.3, d: 0.55, h: 2.04, variants: 1,
  build: function (F) {
    /* a rosewood cupboard and a tall glass case with Ancient white-metal corner mounts, velvet-backed; three tiers of licensed
       salvage from Godshearth and the dead bore, each tagged with its register number: a lens in its ring, a gear, a ribbed
       insulator, a dead circuit board, cable coils, a white helmet shell, a cracked screen, fittings; the house's crest above */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), aw = F.col('ancientWhite'), gl = F.col('glassClear'), mr = F.col('clothMaroon'),
      cu = F.col('copperWarm'), sp = F.col('slatePanel'), gd = F.col('gold');
    F.box(0, 0, 0, 1.3, 0.12, 0.55, 0, dk, 'wood');
    F.box(0, 0.12, -0.02, 1.24, 0.6, 0.5, 0, wd, 'wood');
    for (const sx of [-0.3, 0.3]) F.box(sx, 0.16, 0.235, 0.56, 0.52, 0.02, 0, dk, 'wood');
    F.box(0, 0.38, 0.245, 0.08, 0.12, 0.02, 0, F.col('brass'), 'metal');
    F.box(0, 0.72, -0.255, 1.26, 1.18, 0.04, 0, mr, 'cloth');
    F.box(0, 0.74, -0.02, 1.2, 1.12, 0.44, 0, gl, 'glass');
    for (const sx of [-0.61, 0.61]) for (const sz of [-0.22, 0.2]) F.rod(sx, 0.72, sz, sx, 1.88, sz, 0.016, aw, 'metal');
    F.box(0, 0.745, -0.02, 1.16, 0.02, 0.42, 0, mr, 'cloth');
    for (const y of [1.1, 1.48]) F.box(0, y, -0.03, 1.16, 0.02, 0.4, 0, dk, 'wood');
    /* tier 1: the lens, the gear, the insulator */
    F.box(-0.35, 0.765, -0.05, 0.16, 0.04, 0.08, 0, dk, 'wood');
    F.ell(-0.35, 0.9, -0.05, 0.1, 0.1, 0.022, 0, gl, 'glass');
    xwRing(F, -0.35, 0.9, -0.05, 0.1, 0.012, XW_X, XW_Y, aw, 'metal', 24, 6);
    F.box(0.0, 0.765, -0.1, 0.06, 0.06, 0.06, 0, dk, 'wood');
    xwRing(F, 0.0, 0.92, -0.1, 0.085, 0.014, XW_X, XW_Y, cu, 'metal', 24, 6);
    for (let k = 0; k < 16; k++) { const a = k * F.TAU / 16; F.rod(Math.cos(a) * 0.09, 0.92 + Math.sin(a) * 0.09, -0.1, Math.cos(a) * 0.115, 0.92 + Math.sin(a) * 0.115, -0.1, 0.008, cu, 'metal'); }
    F.lathe(0.35, 0.765, -0.05, [[0.04, 0], [0.07, 0.02], [0.04, 0.04], [0.07, 0.06], [0.04, 0.08], [0.07, 0.1], [0.03, 0.14]], 0, F.col('pearl'), 'ceramic', { nu: 16 });
    /* tier 2: the circuit board, the cable, a vial, the helmet shell */
    F.box(-0.32, 1.12, -0.14, 0.3, 0.22, 0.02, 0, sp, 'stone');
    for (let i = 0; i < 6; i++) F.box(-0.42 + (i % 3) * 0.1, 1.16 + Math.floor(i / 3) * 0.09, -0.125, 0.05, 0.04, 0.02, 0, i % 2 ? gd : cu, 'metal');
    for (let k = 0; k < 3; k++) xwRing(F, 0.02, 1.135 + k * 0.022, -0.04, 0.07 - k * 0.006, 0.01, XW_X, XW_Z, cu, 'metal', 16, 5);
    F.lathe(0.16, 1.12, 0.05, [[0.025, 0], [0.025, 0.16], [0.01, 0.18]], 0, gl, 'glass', { nu: 10 });
    F.dome(0.38, 1.12, -0.06, 0.12, 0.11, 0, aw, 'metal');
    /* tier 3: the cracked screen, fittings */
    F.box(-0.2, 1.5, -0.16, 0.44, 0.3, 0.03, 0, aw, 'metal');
    F.box(-0.2, 1.53, -0.14, 0.38, 0.24, 0.02, 0, sp, 'glass');
    for (const x of [0.2, 0.38]) F.lathe(x, 1.5, -0.04, [[0.03, 0], [0.03, 0.06], [0.05, 0.08], [0.02, 0.14], [0.03, 0.18]], 0, aw, 'metal', { nu: 12 });
    /* the register numbers on each tier's lip */
    [0.765, 1.12, 1.5].forEach(function (y, t) {
      F.box(0, y - 0.04, 0.165, 1.16, 0.04, 0.02, 0, dk, 'wood');
      F.decal(0, y - 0.037, 0.177, 1.1, 0.034, 0, 'xanadu_devisers_tags_' + t, function (g, W, H) {
        g.fillStyle = F.css(dk); g.fillRect(0, 0, W, H);
        for (let k = 0; k < 3; k++) {
          g.fillStyle = F.css(F.col('paper')); g.fillRect(W * (0.12 + k * 0.3), 1, W * 0.14, H - 2);
          for (let j = 0; j < 3; j++) xwAksara(g, W * (0.125 + k * 0.3) + j * H * 1.4, 1, H - 2, t * 9 + k * 3 + j, F.css(F.col('ink')));
        }
      }, 'wood');
    });
    /* the cornice and crest */
    F.box(0, 1.86, -0.03, 1.3, 0.06, 0.5, 0, dk, 'wood');
    F.box(0, 1.92, 0.1, 0.7, 0.12, 0.03, 0, F.col('lacquerRed'), 'lacquer');
    F.decal(0, 1.93, 0.118, 0.64, 0.1, 0, 'xanadu_devisers_crest', function (g, W, H) {
      g.fillStyle = F.css(F.col('lacquerRed')); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(gd); g.lineWidth = 2;
      g.beginPath(); g.arc(W * 0.1, H * 0.5, H * 0.36, 0, Math.PI * 2); g.stroke();
      for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; g.beginPath(); g.moveTo(W * 0.1, H * 0.5); g.lineTo(W * 0.1 + Math.cos(a) * H * 0.42, H * 0.5 + Math.sin(a) * H * 0.42); g.stroke(); }
      for (let k = 0; k < 6; k++) xwAksara(g, W * 0.22 + k * W * 0.125, H * 0.08, H * 0.84, k + 6, F.css(gd));
    }, 'lacquer');
    for (const sx of [-0.6, 0.6]) F.lathe(sx, 1.92, 0.15, [[0.03, 0], [0.035, 0.02], [0.01, 0.07], [0.0, 0.09]], 0, aw, 'metal', { nu: 10 });
  }
});

FURN({
  key: 'xanadu_devisers_licence_register', name: 'Rare Devisers\' royal licence register on its lectern', culture: 'xanadu', tier: 'common',
  type: 'desk', role: 'lectern', setting: 'indoor', job: 'customs',
  rooms: ['counting_house', 'study', 'library'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['timber', 'lacquer', 'cloth', 'hide', 'metal', 'gold', 'ceramic', 'rope'], w: 1.16, d: 0.76, h: 1.68, variants: 1,
  build: function (F) {
    /* a slant-topped lectern on turned legs, the great register open on it, old volumes on its shelf; its back posts carry the
       board of licences in force, and under its rail hang the bronze licence tallies; an inkpot and the seal box on the back ledge */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), lac = F.col('lacquerRed'), pp = F.col('paper'), lt = F.col('leatherTan'),
      br = F.col('brass'), gd = F.col('gold');
    for (const sx of [-0.52, 0.52]) {
      F.lathe(sx, 0, 0.3, [[0.04, 0], [0.03, 0.06], [0.026, 0.3], [0.036, 0.42], [0.026, 0.54], [0.03, 0.8], [0.038, 0.86]], 0, dk, 'wood', { nu: 10 });
      F.lathe(sx, 0, -0.32, [[0.04, 0], [0.032, 0.06], [0.028, 0.4], [0.036, 0.5], [0.028, 0.6], [0.028, 1.6], [0.04, 1.63], [0.0, 1.68]], 0, dk, 'wood', { nu: 10 });
      F.box(sx, 0.14, -0.01, 0.04, 0.05, 0.6, 0, dk, 'wood');
    }
    for (const z of [-0.32, 0.3]) F.box(0, 0.14, z, 1.0, 0.05, 0.04, 0, dk, 'wood');
    F.box(0, 0.19, -0.01, 1.0, 0.03, 0.6, 0, wd, 'wood');
    for (let i = 0; i < 3; i++) {
      F.box(-0.25 + i * 0.25, 0.22, -0.05, 0.2, 0.08 - i * 0.015, 0.3, 0.05 * i, i % 2 ? lt : F.col('clothMaroon'), i % 2 ? 'hide' : 'cloth');
      F.box(-0.25 + i * 0.25, 0.225, -0.04, 0.19, 0.06 - i * 0.015, 0.29, 0.05 * i, pp, 'cloth');
    }
    /* the slant top and the register */
    F.beam(0, 0.86, 0.32, 0, 1.0, -0.28, 1.12, 0.05, wd, 'wood');
    F.box(0, 0.84, 0.355, 1.12, 0.07, 0.03, 0, dk, 'wood');
    const n = [0, 0.919, 0.394];
    for (const sx of [-0.24, 0.24]) {
      F.beam(sx, 0.885 + 0.02 * n[1], 0.25 + 0.02 * n[2], sx, 0.98 + 0.02 * n[1], -0.17 + 0.02 * n[2], 0.47, 0.03, pp, 'cloth');
    }
    F.beam(0, 0.88, 0.27, 0, 0.985, -0.19, 1.0, 0.02, lt, 'hide');
    F.rod(-0.3, 0.935, 0.1, 0.3, 0.935, 0.1, 0.008, br, 'metal');
    /* the back ledge: inkpot and seal box */
    F.box(0, 1.0, -0.3, 1.0, 0.03, 0.1, 0, dk, 'wood');
    F.lathe(-0.36, 1.03, -0.3, [[0.03, 0], [0.04, 0.03], [0.02, 0.05], [0.025, 0.06]], 0, F.col('clayCeladon'), 'ceramic', { nu: 12 });
    F.box(0.36, 1.03, -0.3, 0.16, 0.06, 0.08, 0, lac, 'lacquer');
    F.box(0.36, 1.09, -0.3, 0.17, 0.02, 0.09, 0, gd, 'gold');
    /* the board of licences and the tallies */
    F.box(0, 1.08, -0.34, 1.0, 0.52, 0.03, 0, lac, 'lacquer');
    F.decal(0, 1.11, -0.322, 0.94, 0.26, 0, 'xanadu_devisers_licence_board', function (g, W, H) {
      g.fillStyle = F.css(F.col('lacquerBlack')); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(gd); g.lineWidth = 2; g.strokeRect(3, 3, W - 6, H - 6);
      xwWheel8(g, W * 0.07, H * 0.5, H * 0.3, F.css(gd), 2);
      for (let c = 0; c < 6; c++) for (let r = 0; r < 3; r++) xwAksara(g, W * (0.15 + c * 0.14), H * (0.08 + r * 0.29), H * 0.26, c * 3 + r, F.css(r ? F.col('paper') : gd));
    }, 'lacquer');
    F.rod(-0.48, 1.58, -0.3, 0.48, 1.58, -0.3, 0.008, dk, 'wood');
    for (let i = 0; i < 8; i++) {
      const x = -0.42 + i * 0.12;
      F.rod(x, 1.58, -0.3, x, 1.52, -0.3, 0.005, F.col('sinewTan'), 'rope');
      F.box(x, 1.43, -0.3, 0.06, 0.09, 0.02, 0, i % 2 ? br : F.col('goldDark'), i % 2 ? 'metal' : 'gold');
    }
  }
});

FURN({
  key: 'xanadu_serai_keeper_counter', name: 'Serai keeper\'s tiled counter with key board and lanterns', culture: 'xanadu', tier: 'common',
  type: 'counter', role: 'counter', setting: 'indoor', job: 'trading',
  rooms: ['tavern', 'shop', 'store'], anchor: 'floor', clearance: { front: 1.0, back: 0.6 },
  materials: ['stone', 'plaster', 'ceramic', 'timber', 'lacquer', 'metal', 'glass', 'emissive', 'cloth'], w: 2.0, d: 0.82, h: 2.1, variants: 1,
  build: function (F) {
    /* a lime-plastered counter on a slate kerb with a band of turquoise and celadon tiles, turned corner colonnettes and a
       rosewood top: the guest bell, an oil lamp, the guest book, a tally bundle, a kettle and cups; behind it two posts and a
       lintel carry the key board (room marks in aksara, iron keys on pegs, some out) and a lantern at each end */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), br = F.col('brass'), ir = F.col('iron'), lw = F.col('limeWhite');
    F.box(0, 0, 0.17, 1.96, 0.12, 0.46, 0, F.col('stoneSlate'), 'stone');
    F.box(0, 0.12, 0.17, 1.9, 0.8, 0.42, 0, lw, 'plaster');
    for (let i = 0; i < 12; i++) F.box(-0.825 + i * 0.15, 0.66, 0.39, 0.14, 0.14, 0.02, 0, F.col(i % 2 ? 'turquoiseStone' : 'clayCeladon'), 'ceramic');
    for (const x of [-0.96, 0.96]) F.lathe(x, 0.12, 0.37, [[0.035, 0], [0.028, 0.06], [0.024, 0.3], [0.034, 0.4], [0.024, 0.5], [0.028, 0.76], [0.036, 0.8]], 0, dk, 'wood', { nu: 10 });
    F.box(0, 0.92, 0.17, 2.0, 0.06, 0.48, 0, wd, 'wood');
    F.lathe(0.7, 0.98, 0.22, [[0.05, 0], [0.045, 0.02], [0.02, 0.06], [0.012, 0.09], [0.02, 0.1]], 0, br, 'metal', { nu: 12 });
    F.lathe(-0.78, 0.98, 0.1, [[0.05, 0], [0.06, 0.02], [0.03, 0.05], [0.015, 0.1], [0.035, 0.12]], 0, br, 'metal', { nu: 12 });
    F.ball(-0.78, 1.12, 0.1, 0.02, F.col('flame'), 'glow');
    F.box(-0.15, 0.98, 0.2, 0.24, 0.02, 0.3, 0.05, F.col('paper'), 'cloth');
    F.box(0.1, 0.98, 0.2, 0.24, 0.02, 0.3, -0.05, F.col('paper'), 'cloth');
    for (let i = 0; i < 5; i++) F.rod(0.35 + i * 0.012, 0.99, 0.08, 0.35 + i * 0.012, 0.99, 0.3, 0.006, F.col('juniperTally'), 'wood');
    F.lathe(-0.5, 0.98, 0.04, [[0.06, 0], [0.09, 0.05], [0.08, 0.12], [0.04, 0.15], [0.05, 0.17]], 0, F.col('copperWarm'), 'metal', { nu: 14 });
    for (const x of [-0.38, -0.3]) F.lathe(x, 0.98, 0.26, [[0.02, 0], [0.035, 0.04], [0.038, 0.05]], 0, F.col('clayCeladon'), 'ceramic', { nu: 10 });
    /* the posts, the lintel, the key board */
    for (const x of [-0.92, 0.92]) F.lathe(x, 0, -0.36, [[0.05, 0], [0.04, 0.08], [0.035, 1.0], [0.045, 1.08], [0.035, 1.16], [0.035, 1.96], [0.05, 2.02], [0.0, 2.08]], 0, dk, 'wood', { nu: 10 });
    F.box(0, 1.86, -0.36, 1.9, 0.1, 0.08, 0, dk, 'wood');
    F.box(0, 1.2, -0.37, 1.36, 0.55, 0.03, 0, F.col('lacquerRed'), 'lacquer');
    F.decal(0, 1.22, -0.352, 1.3, 0.51, 0, 'xanadu_serai_key_board', function (g, W, H) {
      g.fillStyle = F.css(F.col('lacquerRed')); g.fillRect(0, 0, W, H);
      for (let r = 0; r < 3; r++) for (let c = 0; c < 6; c++) {
        g.strokeStyle = F.css(F.col('gold')); g.lineWidth = 1.5;
        g.strokeRect(W * (0.01 + c * 0.165), H * (0.02 + r * 0.33), W * 0.15, H * 0.3);
        xwAksara(g, W * (0.035 + c * 0.165), H * (0.03 + r * 0.33), H * 0.14, r * 6 + c + 1, F.css(F.col('gold')));
      }
    }, 'lacquer');
    for (let r = 0; r < 3; r++) for (let c = 0; c < 6; c++) {
      const x = -0.65 + 0.0975 + c * 0.2145, y = 1.65 - r * 0.181 - 0.07;
      F.rod(x, y, -0.355, x, y, -0.31, 0.006, br, 'metal');
      if (F.chance(0.7)) {
        xwRing(F, x, y - 0.02, -0.315, 0.018, 0.004, XW_X, XW_Y, ir, 'metal', 10, 5);
        F.rod(x, y - 0.038, -0.315, x, y - 0.12, -0.315, 0.006, ir, 'metal');
      }
    }
    for (const x of [-0.8, 0.8]) {
      F.rod(x, 1.86, -0.3, x, 1.71, -0.3, 0.006, ir, 'metal');
      F.lathe(x, 1.5, -0.3, [[0.03, 0], [0.07, 0.04], [0.07, 0.14], [0.04, 0.19], [0.015, 0.21]], 0, F.col('glassSaffron'), 'glass', { nu: 12 });
      F.ball(x, 1.58, -0.3, 0.025, F.col('flame'), 'glow');
    }
  }
});

FURN({
  key: 'xanadu_serai_tack_wall', name: 'Caravan stable tack wall: riding saddles, a glyptodont pack saddle, bridles and blankets', culture: 'xanadu', tier: 'common',
  type: 'rack', role: 'tack_rack', setting: 'indoor', job: 'herding',
  rooms: ['stable'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['timber', 'hide', 'cloth', 'metal', 'rope', 'lacquer'], w: 2.4, d: 0.6, h: 2.2, variants: 1,
  build: function (F) {
    /* boarded wall with a top rail and name boards; two riding saddles (high lacquered pommel and cantle arches, leather seat,
       a knotted saddle cloth, stirrups) and a sawbuck pack saddle for the glyptodonts on braced pegs; bridles and halters on
       pegs, a rope coil, a strap of bells, felt blankets folded over a low rail, a bucket */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), lt = F.col('leatherTan'), br = F.col('brass'), lac = F.col('lacquerRed');
    for (let i = 0; i < 6; i++) F.box(-1.0 + i * 0.4, 0, -0.28, 0.39, 2.06, 0.04, 0, i % 2 ? dk : wd, 'wood');
    F.box(0, 2.06, -0.24, 2.4, 0.1, 0.12, 0, dk, 'wood');
    const saddles = [-0.8, 0.0, 0.8];
    saddles.forEach(function (x, si) {
      for (const sx of [-0.1, 0.1]) F.beam(x + sx, 1.24, -0.26, x + sx, 1.24, 0.12, 0.05, 0.05, dk, 'wood');
      F.beam(x, 0.84, -0.26, x, 1.21, 0.05, 0.05, 0.05, dk, 'wood');
      F.box(x, 1.82, -0.21, 0.4, 0.12, 0.02, 0, wd, 'wood');
      F.decal(x, 1.83, -0.198, 0.36, 0.1, 0, 'xanadu_serai_tack_name_' + si, function (g, W, H) {
        g.fillStyle = F.css(wd); g.fillRect(0, 0, W, H);
        for (let k = 0; k < 3; k++) xwAksara(g, W * 0.12 + k * W * 0.27, H * 0.08, H * 0.84, si * 3 + k + 2, F.css(F.col('limeWhite')));
      }, 'wood');
    });
    /* the two riding saddles */
    for (const x of [-0.8, 0.0]) {
      for (const sx of [-0.12, 0.12]) F.beam(x + sx, 1.29, -0.2, x + sx, 1.29, 0.12, 0.04, 0.03, wd, 'wood');
      xwArc(F, x, 1.28, 0.12, 0.13, 0.022, 0.15, Math.PI - 0.15, XW_X, XW_Y, lac, 'lacquer', 12, 6);
      xwArc(F, x, 1.3, -0.2, 0.15, 0.024, 0.1, Math.PI - 0.1, XW_X, XW_Y, lac, 'lacquer', 12, 6);
      F.pillow(x, 1.33, -0.04, 0.24, 0.05, 0.3, 0, lt, 'hide', { side: 0.4, puff: 0.6 });
      for (const sx of [-1, 1]) {
        F.box(x + sx * 0.16, 0.92, -0.04, 0.02, 0.36, 0.42, 0, F.col('clothMaroon'), 'cloth');
        F.rod(x + sx * 0.14, 1.27, 0.0, x + sx * 0.2, 0.86, 0.02, 0.008, lt, 'hide');
        xwRing(F, x + sx * 0.2, 0.82, 0.02, 0.04, 0.008, XW_Z, XW_Y, br, 'metal', 12, 5);
      }
    }
    /* the sawbuck pack saddle */
    for (const z of [0.06, -0.16]) {
      F.beam(0.6, 1.27, z, 0.86, 1.6, z, 0.04, 0.04, wd, 'wood');
      F.beam(1.0, 1.27, z, 0.74, 1.6, z, 0.04, 0.04, wd, 'wood');
    }
    for (const sx of [-0.2, 0.2]) F.beam(0.8 + sx, 1.3, -0.22, 0.8 + sx, 1.3, 0.14, 0.12, 0.03, lt, 'hide');
    xwRing(F, 0.8, 1.48, 0.12, 0.08, 0.012, XW_X, XW_Y, F.col('sinewTan'), 'rope', 14, 5);
    /* bridles, the rope coil, the bell strap */
    for (const x of [-0.4, 0.4]) {
      F.rod(x, 1.66, -0.26, x, 1.66, -0.18, 0.012, dk, 'wood');
      const loop = [];
      for (let i = 0; i <= 16; i++) { const t = i / 16 * F.TAU; loop.push([x + 0.09 * Math.sin(t), 1.47 + 0.19 * Math.cos(t), -0.19]); }
      F.tube(loop, 0.01, lt, 'hide', { seg: 5 });
      for (let k = 0; k < 3; k++) F.ball(x - 0.09 + k * 0.09, 1.34 + (k === 1 ? -0.04 : 0), -0.185, 0.02, br, 'metal');
    }
    xwRing(F, 1.04, 1.5, -0.22, 0.1, 0.018, XW_X, XW_Y, F.col('sinewTan'), 'rope', 18, 6);
    xwRing(F, 1.04, 1.5, -0.19, 0.08, 0.018, XW_X, XW_Y, F.col('sinewTan'), 'rope', 18, 6);
    F.box(-1.06, 0.9, -0.24, 0.05, 0.86, 0.02, 0, lt, 'hide');
    for (let k = 0; k < 4; k++) F.lathe(-1.06, 0.98 + k * 0.2, -0.2, [[0.035, 0], [0.03, 0.03], [0.012, 0.06], [0.015, 0.07]], 0, br, 'metal', { nu: 10 });
    /* the blanket rail and blankets */
    for (const x of [-0.6, 0.6]) F.beam(x, 0.5, -0.26, x, 0.5, -0.1, 0.04, 0.04, dk, 'wood');
    F.rod(-0.62, 0.52, -0.12, 0.62, 0.52, -0.12, 0.02, dk, 'wood');
    for (const x of [-0.3, 0.3]) {
      for (const dz of [-0.035, 0.035]) F.box(x, 0.18, -0.12 + dz, 0.5, 0.33, 0.02, 0, F.col('woolDun'), 'cloth');
      F.rod(x - 0.25, 0.53, -0.12, x + 0.25, 0.53, -0.12, 0.04, F.col('woolDun'), 'cloth');
    }
    F.lathe(0.95, 0, 0.1, [[0.12, 0], [0.13, 0.04], [0.15, 0.28], [0.155, 0.3]], 0, wd, 'wood', { nu: 14 });
    for (const y of [0.05, 0.24]) xwRing(F, 0.95, y, 0.1, 0.135 + y * 0.065, 0.01, XW_X, XW_Z, F.col('iron'), 'metal', 18, 5);
  }
});

FURN({
  key: 'xanadu_order_scout_bearing_table', name: 'Flashing Eye scouts\' plane table with the Rift skyline round its rim', culture: 'xanadu', tier: 'common',
  type: 'workstation', role: 'plane_table', setting: 'indoor',
  rooms: ['study', 'signals', 'war_room', 'watch'], anchor: 'floor', clearance: { front: 0.8, left: 0.4, right: 0.4 },
  materials: ['timber', 'lacquer', 'metal', 'rope'], w: 1.08, d: 1.08, h: 1.15, variants: 1,
  build: function (F) {
    /* a round plane table on a splayed tripod and brass head; round its rim the Rift's far skyline cut in crimson lacquer, so a
       bearing taken with the sighting rule reads against the peaks; brass bearing lines inlaid every twelfth of the circle, a
       wax pad for the bearings, a plumb bob on its cord, the Order's eye plaque hung at its front */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), br = F.col('brass'), cr = F.col('lacquerRed'), ir = F.col('iron');
    for (let k = 0; k < 3; k++) {
      const a = Math.PI / 2 + k * F.TAU / 3, c = Math.cos(a), s = Math.sin(a);
      F.tube([[c * 0.5, 0.02, s * 0.5], [c * 0.3, 0.5, s * 0.3], [c * 0.06, 0.92, s * 0.06]], 0.022, dk, 'wood', { seg: 8 });
      F.lathe(c * 0.5, 0, s * 0.5, [[0.026, 0], [0.024, 0.05]], 0, ir, 'metal', { nu: 8 });
    }
    F.lathe(0, 0.9, 0, [[0.08, 0], [0.09, 0.03], [0.06, 0.07], [0.07, 0.1]], 0, br, 'metal', { nu: 14 });
    F.cyl(0, 1.0, 0, 0.5, 0.035, 0, wd, 'wood');
    const N = 48, R = 0.515, sw = F.TAU * R / N;
    for (let i = 0; i < N; i++) {
      const a = i * F.TAU / N, hgt = 0.03 + 0.05 * Math.abs(Math.sin(i * 0.41)) + 0.035 * Math.abs(Math.sin(i * 1.73));
      F.box(Math.cos(a) * R, 0.99, Math.sin(a) * R, sw * 1.02, hgt, 0.02, -(a + Math.PI / 2), cr, 'lacquer');
    }
    for (let k = 0; k < 12; k++) { const a = k * F.TAU / 12; F.rod(Math.cos(a) * 0.05, 1.038, Math.sin(a) * 0.05, Math.cos(a) * 0.45, 1.038, Math.sin(a) * 0.45, 0.005, br, 'metal'); }
    /* the sighting rule */
    F.box(0, 1.035, 0, 0.62, 0.025, 0.05, 0.4, br, 'metal');
    for (const s of [-1, 1]) F.box(s * 0.29 * Math.cos(0.4), 1.06, -s * 0.29 * Math.sin(0.4), 0.04, 0.09, 0.02, 0.4, br, 'metal');
    F.lathe(0, 1.06, 0, [[0.02, 0], [0.012, 0.02], [0.0, 0.03]], 0, br, 'metal', { nu: 10 });
    F.box(0.22, 1.035, 0.2, 0.18, 0.02, 0.12, 0.3, F.col('wax'), 'lacquer');
    /* the plumb bob */
    const bx = Math.cos(Math.PI / 6) * 0.47, bz = Math.sin(Math.PI / 6) * 0.47;
    F.rod(bx, 1.0, bz, bx, 0.7, bz, 0.005, F.col('sinewTan'), 'rope');
    F.lathe(bx, 0.62, bz, [[0.0, 0], [0.025, 0.04], [0.02, 0.06], [0.005, 0.08]], 0, br, 'metal', { nu: 10 });
    /* the eye plaque */
    for (const x of [-0.1, 0.1]) F.rod(x, 1.0, 0.42, x, 0.97, 0.42, 0.005, br, 'metal');
    F.box(0, 0.8, 0.42, 0.26, 0.17, 0.02, 0, cr, 'lacquer');
    F.decal(0, 0.805, 0.432, 0.24, 0.16, 0, 'xanadu_order_crimson_eye', function (g, W, H) {
      g.fillStyle = F.css(cr); g.fillRect(0, 0, W, H);
      g.fillStyle = F.css(F.col('pearl')); g.beginPath(); g.ellipse(W * 0.5, H * 0.38, W * 0.3, H * 0.18, 0, 0, Math.PI * 2); g.fill();
      g.fillStyle = F.css(F.col('ink')); g.beginPath(); g.arc(W * 0.5, H * 0.38, H * 0.12, 0, Math.PI * 2); g.fill();
      g.strokeStyle = F.css(F.col('gold')); g.lineWidth = 1.6;
      for (let k = 0; k < 7; k++) { const a = -Math.PI * (0.15 + k * 0.117); g.beginPath(); g.moveTo(W * 0.5 + Math.cos(a) * W * 0.32, H * 0.38 + Math.sin(a) * H * 0.22); g.lineTo(W * 0.5 + Math.cos(a) * W * 0.44, H * 0.38 + Math.sin(a) * H * 0.34); g.stroke(); }
      for (let k = 0; k < 3; k++) xwAksara(g, W * 0.14 + k * W * 0.26, H * 0.64, H * 0.32, k + 1, F.css(F.col('gold')));
    }, 'lacquer');
  }
});

FURN({
  key: 'xanadu_order_beacon_lens_cleaning_rack', name: 'Order of the Beacon padded rack for the great lamp\'s lens segments', culture: 'xanadu', tier: 'common',
  type: 'rack', role: 'lens_rack', setting: 'indoor',
  rooms: ['workshop', 'store', 'lamp room'], anchor: 'floor', clearance: { front: 0.8, back: 0.8 },
  materials: ['timber', 'cloth', 'glass', 'metal', 'ceramic', 'hide', 'food'], w: 1.8, d: 0.9, h: 1.25, variants: 1,
  build: function (F) {
    /* two end frames, felt-padded sills and a top rail with felt-wrapped dividers hold four curved segments of the Ancient lens
       upright for polishing, each with its ridged prism face and white-metal edge bands; the shelf below has rouge pots, chamois
       and a soft brush; a brass calibration tag in aksara on the front post */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), fl = F.col('felt'), gl = F.col('moonglass'), aw = F.col('ancientWhite'), br = F.col('brass');
    for (const x of [-0.85, 0.85]) {
      for (const z of [-0.36, 0.36]) F.lathe(x, 0, z, [[0.035, 0], [0.03, 0.06], [0.026, 1.1], [0.034, 1.16], [0.0, 1.2]], 0, dk, 'wood', { nu: 10 });
      F.box(x, 1.08, 0, 0.05, 0.06, 0.78, 0, dk, 'wood');
      F.box(x, 0, 0, 0.08, 0.06, 0.86, 0, dk, 'wood');
    }
    for (const z of [-0.3, 0.3]) {
      F.box(0, 0.18, z, 1.66, 0.06, 0.06, 0, wd, 'wood');
      F.box(0, 0.04, z, 1.66, 0.04, 0.04, 0, dk, 'wood');
    }
    F.box(0, 0.08, 0, 1.6, 0.025, 0.56, 0, wd, 'wood');
    F.box(0, 1.1, 0, 1.66, 0.05, 0.05, 0, wd, 'wood');
    const sag = function (z) { return 0.06 * (1 - (z / 0.34) * (z / 0.34)); };
    for (const sx of [-0.55, -0.18, 0.19, 0.56]) {
      for (const z of [-0.3, 0.3]) F.box(sx + 0.03, 0.24, z, 0.12, 0.03, 0.1, 0, fl, 'cloth');
      for (const dx of [-0.05, 0.11]) F.rod(sx + dx, 1.1, 0, sx + dx, 0.96, 0, 0.012, fl, 'cloth');
      for (let j = 0; j < 6; j++) {
        const z = -0.34 + (j + 0.5) * 0.68 / 6, sl = -0.12 * z / (0.34 * 0.34);
        F.box(sx + sag(z), 0.255, z, 0.035, 0.7, 0.118, Math.atan(sl), gl, 'glass');
      }
      for (const y of [0.4, 0.55, 0.7, 0.85]) {
        const pts = []; for (let i = 0; i <= 8; i++) { const z = -0.32 + i * 0.08; pts.push([sx + sag(z) + 0.02, y, z]); }
        F.tube(pts, 0.006, gl, 'glass', { seg: 5 });
      }
      for (const y of [0.262, 0.948]) {
        const pts = []; for (let i = 0; i <= 8; i++) { const z = -0.34 + i * 0.085; pts.push([sx + sag(z), y, z]); }
        F.tube(pts, 0.014, aw, 'metal', { seg: 6 });
      }
    }
    /* the polishing things on the shelf */
    for (const x of [-0.5, -0.3]) {
      F.lathe(x, 0.105, 0.12, [[0.05, 0], [0.06, 0.06], [0.05, 0.1]], 0, F.col('crucibleClay'), 'ceramic', { nu: 12 });
      F.ell(x, 0.2, 0.12, 0.045, 0.012, 0.045, 0, F.col('ruby'), 'food');
    }
    F.box(0.25, 0.105, 0.12, 0.3, 0.03, 0.22, 0.2, F.col('leatherTan'), 'hide');
    F.rod(0.5, 0.125, -0.1, 0.7, 0.125, 0.0, 0.012, wd, 'wood');
    F.box(0.72, 0.105, 0.01, 0.07, 0.04, 0.08, 0.5, F.col('yakFelt'), 'hide');
    /* the calibration tag */
    F.box(0.85, 0.82, 0.4, 0.14, 0.1, 0.02, 0, br, 'metal');
    F.decal(0.85, 0.825, 0.412, 0.12, 0.09, 0, 'xanadu_order_beacon_tag', function (g, W, H) {
      g.fillStyle = F.css(br); g.fillRect(0, 0, W, H);
      for (let r = 0; r < 2; r++) for (let k = 0; k < 2; k++) xwAksara(g, W * 0.08 + k * W * 0.46, H * 0.06 + r * H * 0.47, H * 0.42, r * 2 + k + 5, F.css(F.col('ink')));
    }, 'metal');
  }
});

FURN({
  key: 'xanadu_order_spectrum_window_screen', name: 'Iridescent Order jali window glazed with prism chips', culture: 'xanadu', tier: 'court',
  type: 'screen', role: 'screen', setting: 'indoor',
  rooms: ['hall', 'antechamber', 'audience', 'living', 'prism gallery'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['glass', 'lacquer', 'stone', 'gold'], w: 1.4, d: 0.3, h: 2.3, variants: 1,
  build: function (F) {
    /* a blind window on a moonglass back: a peacock-lacquer dado, a marble sill, jambs and an ogee head; in the jali each opening
       holds a prism chip, the columns running through the divided light from ruby to violet, and a fan of chips in the arch; the
       lintel carries a band of script, a gilt finial over all */
    const pk = F.col('peacock'), gd = F.col('gold'), mb = F.col('marbleWhite');
    F.box(0, 0.1, -0.13, 1.2, 1.9, 0.04, 0, F.col('moonglass'), 'glass');
    F.box(0, 0, -0.1, 1.16, 0.55, 0.08, 0, pk, 'lacquer');
    F.box(0, 0.55, -0.05, 1.4, 0.06, 0.2, 0, mb, 'stone');
    for (const sx of [-0.64, 0.64]) F.box(sx, 0, -0.07, 0.12, 2.05, 0.16, 0, pk, 'lacquer');
    F.box(0, 2.05, -0.07, 1.4, 0.12, 0.16, 0, pk, 'lacquer');
    F.decal(0, 2.06, 0.013, 1.3, 0.1, 0, 'xanadu_order_spectrum_lintel', function (g, W, H) {
      g.fillStyle = F.css(pk); g.fillRect(0, 0, W, H);
      for (let k = 0; k < 11; k++) xwAksara(g, W * 0.02 + k * W * 0.09, H * 0.08, H * 0.84, k + 1, F.css(gd));
    }, 'lacquer');
    F.lathe(0, 2.17, -0.07, [[0.06, 0], [0.04, 0.04], [0.05, 0.07], [0.0, 0.13]], 0, gd, 'gold', { nu: 12 });
    xwJaliPanel(F, 0, 0.61, -0.07, 1.16, 1.1, 0.04, 7, 6, pk, 'lacquer', gd, 'gold');
    const spec = ['ruby', 'ember', 'sulfurYellow', 'emerald', 'clothTurquoise', 'lapis', 'violetStorm'];
    const iw = 1.06, ih = 1.0, cw = iw / 7, chh = ih / 6;
    for (let c = 0; c < 7; c++) for (let r = 0; r < 6; r++) {
      F.box(-iw / 2 + (c + 0.5) * cw, 0.66 + r * chh + chh * 0.15, -0.07, cw * 0.66, chh * 0.7, 0.02, 0, F.col(spec[c]), 'glass');
    }
    /* the ogee arch and its fan of chips */
    const arch = [];
    for (let i = 0; i <= 12; i++) { const t = i / 12, x = -0.56 + 1.12 * t, u = Math.abs(2 * t - 1); arch.push([x, 1.72 + 0.3 * (1 - u * u) * (1 - 0.35 * Math.sin(u * Math.PI)), -0.06]); }
    F.tube(arch, 0.03, pk, 'lacquer', { seg: 8 });
    for (let k = 0; k < 7; k++) {
      const a = Math.PI * (0.12 + k * 0.127), x = Math.cos(a) * 0.3, y = 1.75 + Math.sin(a) * 0.16;
      F.box(x, y, -0.07, 0.07, 0.07, 0.02, 0, F.col(spec[6 - k]), 'glass');
    }
  }
});

FURN({
  key: 'xanadu_order_dream_hall_cot_pair', name: 'Azure Dream hall: a pair of sleepers\' cots with a low screen between', culture: 'xanadu', tier: 'common',
  type: 'bed', role: 'cot_pair', setting: 'indoor',
  rooms: ['dormitory', 'waking booths', 'fast hall'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'reed', 'cloth', 'metal', 'emissive'], w: 1.8, d: 1.9, h: 1.0, variants: 1,
  build: function (F) {
    /* two low cots of the Hall of Dreaming (one turning of its 256), each a turned frame with reed webbing, a blue pallet, a
       folded blanket and a neck roll; between them a low azure screen painted with the night waves, the moon and a line of the
       Song, a butter lamp on its rail */
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), az = F.col('azureBlue'), ad = F.col('azureDeep');
    for (const cx of [-0.48, 0.48]) {
      for (const sx of [-0.36, 0.36]) for (const sz of [-0.88, 0.88]) F.lathe(cx + sx, 0, sz, [[0.035, 0], [0.03, 0.05], [0.026, 0.2], [0.034, 0.28], [0.03, 0.32]], 0, dk, 'wood', { nu: 10 });
      for (const sx of [-0.36, 0.36]) F.box(cx + sx, 0.26, 0, 0.05, 0.08, 1.84, 0, wd, 'wood');
      for (const sz of [-0.9, 0.9]) F.box(cx, 0.26, sz, 0.76, 0.08, 0.05, 0, wd, 'wood');
      F.box(cx, 0.29, 0, 0.66, 0.02, 1.74, 0, F.col('tulReed'), 'reed');
      F.pillow(cx, 0.37, 0.02, 0.68, 0.1, 1.7, 0, az, 'cloth', { side: 0.4, puff: 0.35 });
      F.box(cx, 0.41, 0.6, 0.62, 0.06, 0.4, 0, ad, 'cloth');
      F.bolster(cx, 0.46, -0.72, 0.44, 0.05, 0, F.col('pearl'), 'cloth');
    }
    for (const z of [-0.8, 0.8]) F.lathe(0, 0, z, [[0.03, 0], [0.025, 0.05], [0.022, 0.86], [0.03, 0.9]], 0, dk, 'wood', { nu: 10 });
    F.box(0, 0.25, 0, 0.04, 0.04, 1.56, 0, wd, 'wood');
    F.box(0, 0.88, 0, 0.05, 0.04, 1.64, 0, wd, 'wood');
    F.box(0, 0.29, 0, 0.02, 0.59, 1.5, 0, ad, 'cloth');
    const paint = function (g, W, H) {
      g.fillStyle = F.css(ad); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(F.col('azureGlass')); g.lineWidth = 2;
      for (let r = 0; r < 4; r++) { g.beginPath(); for (let x = 0; x <= W; x += 6) { const y = H * (0.55 + r * 0.11) + Math.sin(x * 0.08 + r) * 4; if (x) g.lineTo(x, y); else g.moveTo(x, y); } g.stroke(); }
      g.fillStyle = F.css(F.col('pearl')); g.beginPath(); g.arc(W * 0.8, H * 0.22, H * 0.12, 0, Math.PI * 2); g.fill();
      for (let k = 0; k < 7; k++) xwAksara(g, W * 0.06 + k * W * 0.09, H * 0.12, H * 0.2, k + 3, F.css(F.col('pearl')));
    };
    F.decal(0.012, 0.33, 0, 1.4, 0.5, Math.PI / 2, 'xanadu_order_dream_screen', paint, 'cloth');
    F.decal(-0.012, 0.33, 0, 1.4, 0.5, -Math.PI / 2, 'xanadu_order_dream_screen', paint, 'cloth');
    F.lathe(0, 0.92, 0.6, [[0.03, 0], [0.045, 0.02], [0.04, 0.04]], 0, F.col('brass'), 'metal', { nu: 10 });
    F.ball(0, 0.975, 0.6, 0.02, F.col('flame'), 'glow');
  }
});

FURN({
  key: 'xanadu_order_tempest_arms_rack', name: 'House of the Tempest rack of bows, dao and staves', culture: 'xanadu', tier: 'common',
  type: 'weapon', role: 'weapon_rack', setting: 'indoor',
  rooms: ['armoury', 'guard', 'barracks', 'muster'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['lacquer', 'timber', 'bone', 'cloth', 'metal', 'rope', 'hide'], w: 2.0, d: 0.45, h: 2.2, variants: 1,
  build: function (F) {
    /* the Order's arms for watch and pursuit, no firearm among them: a black-lacquered back under the violet storm crest; three
       strung horn recurves with violet-wrapped grips on pegs, three dao in black and violet scabbards, two wooden practice
       swords and three iron-shod staves leaning in a notched rail, a slatted box of violet-fletched arrows, a coil of spare string */
    const bk = F.col('lacquerBlack'), vi = F.col('violetStorm'), dk = F.col('timberRoseDark'), wd = F.col('timberRose'), hn = F.col('hornDark'),
      br = F.col('brass'), ir = F.col('iron');
    F.box(0, 0.08, -0.205, 1.96, 1.98, 0.04, 0, bk, 'lacquer');
    F.box(0, 0, -0.08, 2.0, 0.08, 0.29, 0, dk, 'wood');
    F.box(0, 2.06, -0.17, 2.0, 0.12, 0.1, 0, vi, 'lacquer');
    F.decal(0, 2.07, -0.117, 0.8, 0.1, 0, 'xanadu_order_tempest_crest', function (g, W, H) {
      g.fillStyle = F.css(vi); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(F.col('gold')); g.lineWidth = 2.4;
      g.beginPath(); g.moveTo(W * 0.04, H * 0.2); g.lineTo(W * 0.09, H * 0.55); g.lineTo(W * 0.06, H * 0.55); g.lineTo(W * 0.12, H * 0.9); g.stroke();
      xwWheel8(g, W * 0.92, H * 0.5, H * 0.32, F.css(F.col('gold')), 1.8);
      for (let k = 0; k < 6; k++) xwAksara(g, W * 0.2 + k * W * 0.11, H * 0.08, H * 0.84, k + 2, F.css(F.col('gold')));
    }, 'lacquer');
    /* the bows */
    for (const bx of [-0.82, -0.62, -0.42]) {
      const pts = [];
      for (let i = 0; i <= 16; i++) { const u = -1 + 2 * i / 16; pts.push([bx + 0.08 * (1 - u * u) - 0.045 * Math.pow(Math.abs(u), 5), 1.35 + u * 0.6, -0.16]); }
      F.tube(pts, function (t) { const d = Math.abs(2 * t - 1); return 0.018 * (1 - 0.45 * d * d); }, hn, 'bone', { seg: 8 });
      F.rod(bx - 0.045, 0.75, -0.16, bx - 0.045, 1.95, -0.16, 0.004, F.col('sinewTan'), 'rope');
      F.rod(bx + 0.08, 1.29, -0.16, bx + 0.08, 1.41, -0.16, 0.022, vi, 'cloth');
      for (const y of [1.0, 1.7]) F.rod(bx + 0.04, y, -0.205, bx + 0.04, y, -0.14, 0.01, dk, 'wood');
    }
    /* the dao */
    for (const x of [-0.12, 0.06, 0.24]) {
      F.rod(x, 1.64, -0.205, x, 1.64, -0.14, 0.01, dk, 'wood');
      F.tube([[x, 1.6, -0.15], [x + 0.02, 1.3, -0.15], [x + 0.07, 0.95, -0.15]], function (t) { return 0.026 - 0.006 * t; }, x > 0 ? vi : bk, 'lacquer', { seg: 8 });
      F.ell(x, 1.62, -0.15, 0.05, 0.012, 0.04, 0, br, 'metal');
      F.rod(x, 1.63, -0.15, x - 0.01, 1.82, -0.15, 0.014, vi, 'cloth');
      xwRing(F, x - 0.01, 1.84, -0.15, 0.016, 0.004, XW_X, XW_Y, br, 'metal', 10, 5);
    }
    /* practice swords and staves in their rail */
    F.box(0.75, 1.5, -0.16, 0.4, 0.05, 0.1, 0, wd, 'wood');
    for (const x of [0.48, 0.56]) {
      F.beam(x, 0.08, 0.02, x, 1.02, -0.15, 0.035, 0.02, F.col('timberRoseLight'), 'wood');
      F.ell(x, 0.32, -0.03, 0.035, 0.01, 0.035, 0, dk, 'wood');
    }
    for (const x of [0.66, 0.76, 0.86]) {
      F.rod(x, 0.08, 0.02, x, 2.0, -0.16, 0.017, wd, 'wood');
      F.rod(x, 0.08, 0.02, x, 0.2, 0.01, 0.019, ir, 'metal');
    }
    /* the arrow box */
    F.box(-0.55, 0.08, -0.06, 0.6, 0.35, 0.26, 0, bk, 'lacquer');
    for (const x of [-0.82, -0.28]) F.box(x, 0.08, 0.075, 0.04, 0.36, 0.02, 0, br, 'metal');
    for (let i = 0; i < 10; i++) {
      const x = -0.78 + (i % 5) * 0.11, z = -0.1 + Math.floor(i / 5) * 0.1;
      F.rod(x, 0.4, z, x, 0.95, z, 0.005, F.col('timberRoseLight'), 'wood');
      F.box(x, 0.86, z, 0.02, 0.08, 0.02, 0.6, vi, 'cloth');
    }
    xwRing(F, -0.15, 1.3, -0.18, 0.05, 0.006, XW_X, XW_Y, F.col('sinewTan'), 'rope', 14, 5);
    F.rod(-0.15, 1.36, -0.205, -0.15, 1.36, -0.16, 0.008, dk, 'wood');
  }
});

FURN({
  key: 'xanadu_order_lily_hospital_bed', name: 'White Lily ward bed with raised head and mosquito net on its hoop', culture: 'xanadu', tier: 'common',
  type: 'bed', role: 'ward_bed', setting: 'indoor', job: 'healing',
  rooms: ['qb_hospital', 'clinic', 'dormitory'], anchor: 'floor', clearance: { front: 0.6, left: 0.5, right: 0.5 },
  materials: ['timber', 'rope', 'cloth', 'metal'], w: 1.1, d: 2.1, h: 2.16, variants: 1,
  build: function (F) {
    /* a lime-white framed bed on turned legs and rope webbing, a linen pallet and sheet, its head raised on a propped backrest
       with a bolster; an iron swan-neck at the head holds a brass hoop, the gauze gathered from it and tied back either side and
       falling behind the head; the patient's chart with the White Lily hangs on the foot board */
    const lw = F.col('limeWhite'), gz = F.col('linenGauze'), ir = F.col('iron'), br = F.col('brass'), lt = F.col('timberRoseLight');
    for (const sx of [-0.46, 0.46]) {
      F.lathe(sx, 0, 0.98, [[0.04, 0], [0.032, 0.05], [0.028, 0.3], [0.036, 0.4], [0.04, 0.68]], 0, lw, 'wood', { nu: 10 });
      F.lathe(sx, 0, -0.98, [[0.04, 0], [0.032, 0.05], [0.028, 0.3], [0.036, 0.4], [0.03, 0.5], [0.03, 0.95], [0.04, 1.0]], 0, lw, 'wood', { nu: 10 });
      F.box(sx, 0.36, 0, 0.05, 0.1, 1.92, 0, lw, 'wood');
    }
    F.box(0, 0.36, 0.98, 0.88, 0.3, 0.04, 0, lw, 'wood');
    F.box(0, 0.36, -0.98, 0.88, 0.55, 0.04, 0, lw, 'wood');
    F.box(0, 0.42, 0, 0.84, 0.02, 1.9, 0, F.col('sinewTan'), 'rope');
    F.pillow(0, 0.49, 0.25, 0.84, 0.1, 1.38, 0, F.col('clothIvory'), 'cloth', { side: 0.4, puff: 0.35 });
    F.box(0, 0.53, 0.45, 0.86, 0.03, 0.9, 0, F.col('pearl'), 'cloth');
    /* the raised head: backrest, its prop, a pallet on it, the bolster */
    F.beam(0, 0.45, -0.42, 0, 0.86, -0.92, 0.82, 0.04, lt, 'wood');
    F.beam(0, 0.43, -0.9, 0, 0.66, -0.68, 0.6, 0.03, lt, 'wood');
    const nx = 0.774, nz = 0.633;
    F.beam(0, 0.45 + 0.05 * nx, -0.42 + 0.05 * nz, 0, 0.86 + 0.05 * nx, -0.92 + 0.05 * nz, 0.76, 0.06, F.col('clothIvory'), 'cloth');
    F.bolster(0, 0.98, -0.84, 0.6, 0.07, 0, F.col('pearl'), 'cloth');
    /* the swan-neck, the hoop and its gauze */
    F.tube([[0, 0.91, -0.99], [0, 1.6, -1.02], [0, 2.08, -0.88], [0, 2.12, -0.55]], 0.014, ir, 'metal', { seg: 8 });
    xwRing(F, 0, 2.05, -0.55, 0.4, 0.012, XW_X, XW_Z, br, 'metal', 28, 6);
    for (let k = 0; k < 4; k++) { const a = k * Math.PI / 2 + Math.PI / 4; F.rod(0, 2.12, -0.55, Math.cos(a) * 0.4, 2.05, -0.55 + Math.sin(a) * 0.4, 0.004, br, 'metal'); }
    for (const s of [-1, 1]) {
      F.tube([[s * 0.38, 2.04, -0.42], [s * 0.48, 1.5, -0.4], [s * 0.5, 1.0, -0.35], [s * 0.48, 0.62, -0.3]], function (t) { return 0.025 + 0.035 * Math.sin(t * Math.PI); }, gz, 'cloth', { seg: 8 });
      xwRing(F, s * 0.5, 1.0, -0.35, 0.06, 0.006, XW_X, XW_Z, F.col('sinewTan'), 'rope', 12, 5);
    }
    F.beam(0, 2.04, -0.93, 0, 0.92, -0.97, 0.78, 0.02, gz, 'cloth');
    /* the chart */
    F.box(0, 0.42, 1.01, 0.36, 0.22, 0.02, 0, F.col('paper'), 'cloth');
    F.decal(0, 0.43, 1.023, 0.34, 0.2, 0, 'xanadu_order_lily_chart', function (g, W, H) {
      g.fillStyle = F.css(F.col('paper')); g.fillRect(0, 0, W, H);
      xgLily(g, W * 0.15, H * 0.35, H * 0.6, F.css(F.col('pearl')), F.css(F.col('leaf')));
      g.strokeStyle = F.css(F.col('ink')); g.lineWidth = 1; g.strokeRect(2, 2, W - 4, H - 4);
      for (let r = 0; r < 3; r++) for (let k = 0; k < 4; k++) xwAksara(g, W * 0.32 + k * W * 0.16, H * 0.08 + r * H * 0.3, H * 0.26, r * 4 + k, F.css(F.col('ink')));
    }, 'cloth');
  }
});

FURN({
  key: 'xanadu_order_lily_latex_drying_trays', name: 'White Lily latex house stacked drying trays of raw opium cakes', culture: 'xanadu', tier: 'common',
  type: 'rack', role: 'drying_rack', setting: 'indoor', job: 'healing',
  rooms: ['workshop', 'store', 'xa_lake_store'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['timber', 'reed', 'food', 'stone'], w: 1.2, d: 0.7, h: 1.76, variants: 1,
  build: function (F) {
    /* a cedar frame of turned posts and cleats holding seven reed-bottomed trays of raw latex drying in the shade, the dark cakes
       turned daily, some wrapped in petals; on the top board a basket of scored poppy heads, and the slate of weights and dates */
    const dk = F.col('timberRoseDark'), wd = F.col('timberRoseLight'), lx = F.col('latexDark');
    for (const sx of [-0.56, 0.56]) for (const sz of [-0.31, 0.31]) {
      F.lathe(sx, 0, sz, [[0.035, 0], [0.03, 0.05], [0.026, 1.6], [0.034, 1.64], [0.0, 1.7]], 0, dk, 'wood', { nu: 10 });
    }
    for (let i = 0; i < 7; i++) {
      const y = 0.2 + i * 0.2;
      for (const sx of [-0.53, 0.53]) F.rod(sx, y - 0.012, -0.31, sx, y - 0.012, 0.31, 0.01, dk, 'wood');
      for (const sz of [-0.28, 0.28]) F.box(0, y, sz, 1.04, 0.04, 0.025, 0, wd, 'wood');
      for (const sx of [-0.505, 0.505]) F.box(sx, y, 0, 0.025, 0.04, 0.54, 0, wd, 'wood');
      F.box(0, y, 0, 0.98, 0.02, 0.53, 0, F.col('tulReed'), 'reed');
      for (let k = 0; k < 6; k++) {
        const x = -0.33 + (k % 3) * 0.33 + F.rr(-0.03, 0.03), z = -0.12 + Math.floor(k / 3) * 0.24;
        const wrap = F.chance(0.3);
        F.ell(x, y + 0.035, z, wrap ? 0.075 : 0.07, 0.018, wrap ? 0.065 : 0.06, F.rr(0, 3), wrap ? F.col('ruby') : lx, 'food');
      }
    }
    F.box(0, 1.6, 0, 1.08, 0.025, 0.6, 0, wd, 'wood');
    F.lathe(-0.25, 1.625, 0, [[0.1, 0], [0.15, 0.03], [0.16, 0.1]], 0, F.col('tulReed'), 'reed', { nu: 14 });
    for (let k = 0; k < 5; k++) {
      F.lathe(-0.25 + Math.cos(k * 1.26) * 0.08, 1.68, Math.sin(k * 1.26) * 0.08, [[0.0, 0], [0.02, 0.005], [0.025, 0.025], [0.012, 0.04], [0.018, 0.045]], 0, F.col('poppyPod'), 'food', { nu: 8 });
    }
    F.box(0, 1.53, 0.31, 0.6, 0.07, 0.02, 0, F.col('stoneSlate'), 'stone');
    F.decal(0, 1.535, 0.322, 0.56, 0.06, 0, 'xanadu_order_lily_latex_board', function (g, W, H) {
      g.fillStyle = F.css(F.col('stoneSlate')); g.fillRect(0, 0, W, H);
      xgLily(g, H * 0.6, H * 0.35, H * 0.6, F.css(F.col('limeWhite')), F.css(F.col('limeWhite')));
      for (let k = 0; k < 7; k++) xwAksara(g, W * 0.16 + k * W * 0.115, H * 0.08, H * 0.84, k + 1, F.css(F.col('limeWhite')));
    }, 'stone');
  }
});

/* ================================================================ THE RIFT WAR'S PIECES (settlements/marches/RIFT-WAR-PROPS-SCOPE.md 3.4, 2026-12-07)
   The frontier's war furniture: the Marches' posts, Strongwall's magazine and the House of the Tempest. Steel, bronze guns'
   shot, brass, lacquer and silk; no English; marks in the Sultanate's aksara and the eight-spoked wheel. Keyed xanadu_war_<name>. */

/* a coopered keg lying along z at (x, y, z): staves bellied, copper hoops (no iron near the powder), the head branded with the wheel */
function xwKeg(F, x, y, z, L, R, head) {
  const pts = [];
  for (let i = 0; i <= 8; i++) pts.push([x, y, z - L / 2 + L * i / 8]);
  F.tube(pts, function (t) { return R * (0.88 + 0.12 * Math.sin(t * Math.PI)); }, F.col('timberRose'), 'wood', { seg: 14 });
  for (const s of [-1, 1]) xwDisc(F, x, y, z + s * (L / 2 - 0.012), R * 0.86, 0.02, F.col('timberRoseLight'), 'wood');
  for (const t of [0.12, 0.34, 0.66, 0.88]) xwRing(F, x, y, z - L / 2 + L * t, R * (0.88 + 0.12 * Math.sin(t * Math.PI)) + 0.004, 0.007, XW_X, XW_Y, F.col('copperWarm'), 'metal', 18, 5);
  if (head) F.decal(x, y - R * 0.45, z + L / 2 - 0.001, R * 0.9, R * 0.9, 0, 'xanadu_war_keg_brand', function (g, W, H) {
    g.fillStyle = F.css(F.col('timberRoseLight')); g.fillRect(0, 0, W, H);
    xwWheel8(g, W / 2, H / 2, W * 0.32, F.css(F.col('soot')), W * 0.05);
  }, 'wood');
}

FURN({
  key: 'xanadu_war_powder_keg_rack', name: 'Magazine cradle of copper-hooped powder kegs', culture: 'xanadu', tier: 'common',
  type: 'rack', role: 'powder_rack', setting: 'indoor',
  rooms: ['magazine', 'armoury', 'store', 'guard'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'metal', 'hide', 'stone'], w: 1.62, d: 0.66, h: 1.06, variants: 1,
  build: function (F) {
    /* a two-tier rosewood cradle on a slate sill, six kegs lying head-out on shaped saddles; the copper scoop and a powder horn
       hang at the end post (no iron in a magazine) */
    const dk = F.col('timberRoseDark');
    F.box(0, 0, 0, 1.62, 0.05, 0.62, 0, F.col('stoneSlate'), 'stone');
    for (const x of [-0.78, 0.78]) {
      for (const z of [-0.26, 0.26]) F.box(x, 0.05, z, 0.06, 0.98, 0.06, 0, dk, 'wood');
      F.box(x, 1.0, 0, 0.08, 0.06, 0.62, 0, dk, 'wood');
    }
    for (const y of [0.10, 0.56]) for (const z of [-0.20, 0.20]) F.box(0, y, z, 1.50, 0.06, 0.06, 0, dk, 'wood');
    const R = 0.19, L = 0.56, xs = [-0.50, 0, 0.50];
    for (let t = 0; t < 2; t++) {
      const y = (t ? 0.62 : 0.16) + R;
      for (let i = 0; i < 3; i++) {
        for (const z of [-0.20, 0.20]) F.box(xs[i], y - R - 0.005, z, 0.30, 0.05, 0.06, 0, F.col('timberRose'), 'wood');
        xwKeg(F, xs[i], y + 0.01, 0, L, R, true);
      }
    }
    F.rod(0.81, 0.9, 0.29, 0.81, 0.9, 0.33, 0.008, dk, 'wood');
    F.tube([[0.83, 0.88, 0.33], [0.84, 0.70, 0.33], [0.86, 0.62, 0.33]], function (t) { return 0.03 - 0.02 * t; }, F.col('hornDark'), 'hide', { seg: 8 });
    F.lathe(-0.70, 0.05, 0.27, [[0.0, 0], [0.05, 0.005], [0.06, 0.05], [0.055, 0.06]], 0, F.col('copperWarm'), 'metal', { nu: 12 });
  }
});

FURN({
  key: 'xanadu_war_shot_pyramid', name: 'Square pyramid of 55 iron round-shot in a rosewood garland (about 150 kg)', culture: 'xanadu', tier: 'common',
  type: 'stack', role: 'shot_stack', setting: 'both',
  rooms: ['magazine', 'armoury', 'store', 'yard', 'guard'], anchor: 'floor', clearance: { front: 0.5 }, surface: false,
  materials: ['timber', 'metal'], w: 0.62, d: 0.62, h: 0.42, variants: 1,
  build: function (F) {
    /* the field gun's shot at its real size: 9 cm iron balls (2.7 kg each), five courses of 25, 16, 9, 4 and 1 on a garland
       board with a raised rim, so the stack is what it weighs */
    const r = 0.045, dk = F.col('timberRoseDark');
    F.box(0, 0, 0, 0.60, 0.04, 0.60, 0, F.col('timberRose'), 'wood');
    for (const s of [-1, 1]) {
      F.box(s * 0.285, 0.04, 0, 0.03, 0.03, 0.60, 0, dk, 'wood');
      F.box(0, 0.04, s * 0.285, 0.54, 0.03, 0.03, 0, dk, 'wood');
    }
    const ir = F.col('iron');
    for (let c = 0; c < 5; c++) {
      const n = 5 - c, y = 0.04 + r + c * r * Math.SQRT2;
      for (let i = 0; i < n; i++) for (let j = 0; j < n; j++)
        F.ball((i - (n - 1) / 2) * 2 * r, y, (j - (n - 1) / 2) * 2 * r, r, F.shade(ir, ((i * 7 + j * 3 + c) % 5) * 0.03 - 0.06), 'metal');
    }
  }
});

FURN({
  key: 'xanadu_war_hakim_cot', name: "Hakim's rope-strung cot for the wounded, with his basin stool", culture: 'xanadu', tier: 'common',
  type: 'bed', role: 'sickbed', job: 'healing', setting: 'indoor',
  rooms: ['clinic', 'barracks', 'guard'], anchor: 'floor', clearance: { front: 0.6, left: 0.4 },
  materials: ['timber', 'rope', 'cloth', 'metal', 'glass'], w: 1.46, d: 2.08, h: 0.92, variants: 1,
  build: function (F) {
    /* a charpai on turned legs, its bed strung in a diagonal weave, a linen sheet and bolster, a raised head-board for a man
       who cannot lie flat; beside it the hakim's stool with a brass basin, a lancet roll and a stoppered glass of tincture */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), cx = -0.24;
    for (const sx of [-0.43, 0.43]) for (const sz of [-0.96, 0.96]) F.lathe(cx + sx, 0, sz, [[0.035, 0], [0.045, 0.08], [0.03, 0.2], [0.04, 0.32], [0.032, 0.44]], 0, dk, 'wood', { nu: 10 });
    for (const sx of [-0.43, 0.43]) F.box(cx + sx, 0.40, 0, 0.06, 0.06, 2.0, 0, wd, 'wood');
    for (const sz of [-0.96, 0.96]) F.box(cx, 0.40, sz, 0.92, 0.06, 0.06, 0, wd, 'wood');
    for (let i = 0; i < 9; i++) {
      const t = -0.9 + i * 0.225;
      F.rod(cx - 0.40, 0.43, t, cx + 0.40, 0.43, t + 0.2, 0.006, F.col('sinewTan'), 'rope');
      F.rod(cx + 0.40, 0.43, t, cx - 0.40, 0.43, t + 0.2, 0.006, F.col('sinewTan'), 'rope');
    }
    F.pillow(cx, 0.47, 0.06, 0.80, 0.04, 1.70, 0, F.col('linenGauze'), 'cloth', { round: 4, puff: 0.3 });
    F.box(cx, 0.46, -0.93, 0.86, 0.42, 0.04, 0, wd, 'wood');
    F.bolster(cx, 0.56, -0.78, 0.70, 0.07, 0, F.col('clothIvory'), 'cloth');
    /* the stool and its things */
    const sx = 0.52;
    F.lathe(sx, 0, 0.3, [[0.17, 0], [0.12, 0.05], [0.10, 0.36], [0.17, 0.42]], 0, wd, 'wood', { nu: 12 });
    F.lathe(sx, 0.42, 0.3, [[0.04, 0], [0.12, 0.02], [0.15, 0.07], [0.16, 0.08]], 0, F.col('brass'), 'metal', { nu: 14 });
    F.cyl(sx, 0.43, 0.3, 0.11, 0.03, 0, F.col('water'), 'glass');
    F.bolster(sx, 0.44, 0.0, 0.18, 0.025, Math.PI / 2, F.col('leatherTan'), 'cloth');
    F.lathe(sx - 0.04, 0.42, 0.52, [[0.03, 0], [0.035, 0.06], [0.012, 0.11], [0.014, 0.14]], 0, F.col('glassClear'), 'glass', { nu: 10 });
  }
});

FURN({
  key: 'xanadu_war_march_map_table', name: "March post's sector table, the map turned to the Rift", culture: 'xanadu', tier: 'common',
  type: 'table', role: 'map_table', setting: 'indoor',
  rooms: ['war_room', 'guard', 'study', 'hall'], anchor: 'floor', clearance: { front: 0.9, back: 0.9, left: 0.6, right: 0.6 },
  materials: ['timber', 'lacquer', 'metal', 'cloth'], w: 2.04, d: 1.34, h: 1.22, variants: 1,
  build: function (F) {
    /* a rosewood trestle table, its top a painted sector map under a brass rim: the post's ridge, its watch towers, the Rift as
       a dark fissure across the far edge (the map is turned so the Rift lies where it lies from the post), the beacon line, the
       patrol paths dotted; brass pins and violet markers on it, a brass alidade and a ruler */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), br = F.col('brass');
    for (const sx of [-0.80, 0.80]) {
      F.box(sx, 0, 0, 0.12, 0.06, 1.10, 0, dk, 'wood');
      F.beam(sx, 0.06, -0.40, sx, 0.84, -0.10, 0.08, 0.07, wd, 'wood');
      F.beam(sx, 0.06, 0.40, sx, 0.84, 0.10, 0.08, 0.07, wd, 'wood');
      F.box(sx, 0.84, 0, 0.10, 0.06, 1.0, 0, dk, 'wood');
    }
    F.box(0, 0.40, 0, 1.56, 0.07, 0.08, 0, dk, 'wood');
    F.box(0, 0.90, 0, 2.0, 0.05, 1.30, 0, wd, 'wood');
    for (const s of [-1, 1]) {
      F.box(0, 0.95, s * 0.64, 2.0, 0.02, 0.02, 0, br, 'metal');
      F.box(s * 0.99, 0.95, 0, 0.02, 0.02, 1.26, 0, br, 'metal');
    }
    /* the map, inlaid flat in the top: ochre ground, the ridge's contours, a river, the Rift's dark fissure across the far (-z)
       edge, the red beacon line and its four towers, the post's brass wheel; violet patrol paths */
    const y0 = 0.95, ink = F.col('soot');
    F.box(0, y0, 0, 1.94, 0.004, 1.24, 0, F.col('mapOchre'), 'cloth');
    for (let k = 0; k < 4; k++) {
      let px = -0.95, pz = 0.48 - k * 0.2;
      for (let i = 1; i <= 8; i++) { const nx = -0.95 + i * 0.2375, nz = 0.48 - k * 0.2 + Math.sin(i * 0.9 + k) * 0.04; F.beam(px, y0 + 0.006, pz, nx, y0 + 0.006, nz, 0.004, 0.012, F.col(k % 2 ? 'mapLand' : 'clothGoldBand'), 'cloth'); px = nx; pz = nz; }
    }
    let rx = -0.95, rz = -0.47;
    for (let i = 1; i <= 12; i++) { const nx = -0.95 + i * 0.1583, nz = -0.47 - ((i * 37) % 7) * 0.012; F.beam(rx, y0 + 0.004, rz, nx, y0 + 0.004, nz, 0.006, 0.10, ink, 'cloth'); rx = nx; rz = nz; }
    F.tube([[-0.80, y0 + 0.007, 0.60], [-0.62, y0 + 0.007, 0.25], [-0.78, y0 + 0.007, -0.05], [-0.66, y0 + 0.007, -0.40]], 0.008, F.col('mapWater'), 'cloth', { seg: 4 });
    const tw = [[-0.88, -0.15], [-0.30, -0.10], [0.25, -0.18], [0.88, -0.12]];
    for (let i = 0; i < 3; i++) F.beam(tw[i][0], y0 + 0.008, tw[i][1], tw[i + 1][0], y0 + 0.008, tw[i + 1][1], 0.004, 0.012, F.col('lacquerRed'), 'lacquer');
    for (const t of tw) F.box(t[0], y0 + 0.004, t[1], 0.05, 0.03, 0.05, 0, F.col('timberRoseDark'), 'wood');
    for (const q of [[-0.40, -0.30], [0.50, -0.28]]) for (let i = 0; i < 6; i++) { const a = i / 6, b = (i + 0.5) / 6; F.beam(a * q[0], y0 + 0.007, 0.25 + a * (q[1] - 0.25), b * q[0], y0 + 0.007, 0.25 + b * (q[1] - 0.25), 0.004, 0.01, F.col('violetStorm'), 'cloth'); }
    xwRing(F, 0, y0 + 0.012, 0.25, 0.07, 0.006, XW_X, XW_Z, br, 'metal', 20, 5);
    for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; F.beam(0, y0 + 0.012, 0.25, Math.cos(a) * 0.07, y0 + 0.012, 0.25 + Math.sin(a) * 0.07, 0.006, 0.006, br, 'metal'); }
    /* the sector tablet clipped upright at the far rim: the post's wheel and its towers' names in aksara */
    F.box(0.70, 0.95, -0.62, 0.44, 0.03, 0.04, 0, br, 'metal');
    F.box(0.70, 0.98, -0.63, 0.40, 0.24, 0.02, 0, F.col('lacquerRed'), 'lacquer');
    F.decal(0.70, 0.99, -0.619, 0.36, 0.22, 0, 'xanadu_war_sector_tablet', function (g, W, H) {
      g.fillStyle = F.css(F.col('lacquerRed')); g.fillRect(0, 0, W, H);
      xwWheel8(g, W * 0.18, H * 0.5, H * 0.3, F.css(F.col('clothGoldBand')), 2);
      for (let k = 0; k < 4; k++) xwAksara(g, W * (0.38 + k * 0.15), H * 0.2, H * 0.6, k + 2, F.css(F.col('clothGoldBand')));
    }, 'lacquer');
    /* pins, markers, the alidade and the ruler */
    for (const p of [[-0.84, 0.10], [-0.30, 0.13], [0.24, 0.06], [0.84, 0.11]]) { F.rod(p[0], 0.954, -p[1] * 2.4, p[0], 1.0, -p[1] * 2.4, 0.004, br, 'metal'); F.ball(p[0], 1.0, -p[1] * 2.4, 0.012, br, 'metal'); }
    for (const p of [[-0.14, -0.10], [0.30, -0.18], [0.10, 0.05]]) F.cone(p[0], 0.956, p[1], 0.03, 0.06, 0, F.col('violetStorm'), 'lacquer');
    F.box(0.3, 0.956, 0.40, 0.40, 0.012, 0.04, 0.6, br, 'metal');
    F.rod(0.3, 0.968, 0.40, 0.3, 0.99, 0.40, 0.01, br, 'metal');
    F.box(-0.6, 0.956, 0.40, 0.50, 0.01, 0.05, -0.2, F.col('timberRoseLight'), 'wood');
  }
});

FURN({
  key: 'xanadu_war_trophy_wall', name: 'Trophy board of taken Lizardman bronze and a Bulwark\'s horn', culture: 'xanadu', tier: 'common',
  type: 'art', role: 'trophy_wall', setting: 'indoor',
  rooms: ['hall', 'war_room', 'guard', 'barracks', 'armoury'], anchor: 'wall', clearance: {},
  materials: ['timber', 'lacquer', 'bronze', 'bone', 'metal', 'cloth'], w: 1.84, d: 0.30, h: 1.24, variants: 1,
  build: function (F) {
    /* a lacquered board on the wall: at its heart the great horn of a Bulwark (the sixth caste), its root bound in violet silk;
       crossed under it two bronze ge dagger-axes, either side a bronze ji and three short bronze blades on brass pegs, each with
       a red tally slip; verdigris on all of it. The Sultanate keeps what it takes; the Lizardmen keep nothing of ours they can mend */
    const lac = F.col('lacquerBlack'), rd = F.col('lacquerRed'), br = F.col('brass'), bz = F.col('bronzeVerdigris'), bo = F.col('bronzeOld');
    F.box(0, 0, -0.13, 1.84, 1.24, 0.04, 0, lac, 'lacquer');
    for (const y of [0, 1.20]) F.box(0, y, -0.10, 1.84, 0.04, 0.03, 0, rd, 'lacquer');
    for (const x of [-0.905, 0.905]) F.box(x, 0, -0.10, 0.03, 1.24, 0.03, 0, rd, 'lacquer');
    /* the Bulwark's horn: a tapering curve from a thick root at the left */
    F.tube([[-0.55, 0.78, -0.02], [-0.25, 0.92, 0.04], [0.10, 0.96, 0.06], [0.40, 0.88, 0.05], [0.58, 0.72, 0.02]],
      function (t) { return 0.085 * (1 - 0.85 * t) + 0.008; }, F.col('hornGrey'), 'bone', { seg: 10 });
    xwRing(F, -0.50, 0.80, -0.01, 0.083, 0.012, XW_Y, XW_Z, F.col('violetStorm'), 'cloth', 14, 6);
    for (const x of [-0.52, 0.56]) F.rod(x, 0.75, -0.11, x, 0.75, -0.02, 0.01, br, 'metal');
    /* two ge crossed below it */
    for (const s of [-1, 1]) {
      F.rod(-s * 0.42, 0.10, -0.07, s * 0.42, 0.62, -0.07, 0.014, F.col('timberRoseDark'), 'wood');
      F.beam(s * 0.40, 0.60, -0.07, s * 0.40 + s * 0.20, 0.62, -0.07, 0.05, 0.012, bz, 'bronze');
    }
    /* a ji either side, upright */
    for (const s of [-1, 1]) {
      F.rod(s * 0.80, 0.06, -0.08, s * 0.80, 1.10, -0.08, 0.012, F.col('timberRoseDark'), 'wood');
      F.cone(s * 0.80, 1.06, -0.08, 0.02, 0.12, 0, bz, 'bronze');
      F.beam(s * 0.80, 0.98, -0.08, s * 0.80 - s * 0.16, 0.99, -0.08, 0.04, 0.012, bo, 'bronze');
    }
    /* three short bronze blades on pegs, and their tally slips */
    for (let i = 0; i < 3; i++) {
      const x = -0.24 + i * 0.24;
      F.rod(x, 0.40, -0.11, x, 0.40, -0.06, 0.008, br, 'metal');
      F.beam(x, 0.42, -0.06, x + 0.02, 0.72 - (i % 2) * 0.06, -0.06, 0.04, 0.012, i % 2 ? bo : bz, 'bronze');
      F.box(x, 0.36, -0.06, 0.06, 0.06, 0.012, 0, F.col('clothGoldBand'), 'bronze');
      F.box(x + 0.05, 0.28, -0.103, 0.04, 0.10, 0.006, 0, rd, 'cloth');
    }
  }
});

FURN({
  key: 'xanadu_war_barding_stand', name: "Cataphract's round lamellar barding on a horse-form stand", culture: 'xanadu', tier: 'common',
  type: 'rack', role: 'barding_stand', setting: 'indoor',
  rooms: ['stable', 'armoury', 'barracks', 'store'], anchor: 'floor', clearance: { left: 0.6, right: 0.6, front: 0.4, back: 0.4 },
  materials: ['timber', 'metal', 'lacquer', 'cloth', 'hide'], w: 1.02, d: 2.62, h: 2.06, variants: 1,
  build: function (F) {
    /* a rosewood horse-form (a barrel on four splayed legs, a neck post and a head board) carrying the round cataphract's
       barding: the crinet down the neck, the chanfron on the head, the peytral across the chest and the crupper over the
       quarters, all in lacquered steel lamellae laced with violet silk, a silk fringe at every hem */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark');
    for (const sx of [-0.26, 0.26]) for (const sz of [-0.70, 0.62]) F.rod(sx * 1.2, 0, sz * 1.1, sx * 0.6, 0.98, sz, 0.035, dk, 'wood');
    F.box(0, 0, 0, 0.16, 0.05, 1.8, 0, dk, 'wood');
    F.ell(0, 1.18, -0.04, 0.24, 0.24, 0.78, 0, wd, 'wood');
    F.beam(0, 1.18, 0.60, 0, 1.72, 0.92, 0.16, 0.20, wd, 'wood');
    F.beam(0, 1.70, 0.84, 0, 1.52, 1.22, 0.14, 0.20, wd, 'wood');
    /* the crupper and flanks: a lamellar shell over the barrel, rows of plates down each side */
    F.ell(0, 1.20, -0.06, 0.33, 0.30, 0.86, 0, F.col('iron'), 'metal');
    const pl = [F.col('iron'), F.col('lacquerBlack'), F.col('iron')];
    for (const s of [-1, 1]) {
      for (let r = 0; r < 4; r++) {
        const y = 1.12 - r * 0.13, xo = s * (0.33 - r * 0.005 + 0.012 + r * 0.004);
        for (let i = 0; i < 13; i++) {
          const z = -0.84 + i * 0.13;
          F.box(xo, y - 0.12, z, 0.02, 0.12, 0.11, 0, pl[(i + r) % 3], (i + r) % 3 === 1 ? 'lacquer' : 'metal');
        }
        F.box(s * (0.345 + r * 0.004), y - 0.005, -0.06, 0.02, 0.012, 1.68, 0, F.col('violetStorm'), 'cloth');
      }
      for (let i = 0; i < 17; i++) F.rod(s * 0.355, 0.60, -0.84 + i * 0.1, s * 0.355, 0.50, -0.84 + i * 0.1, 0.006, F.col('violet'), 'cloth');
    }
    /* the peytral across the chest */
    for (let i = 0; i < 7; i++) { const a = -0.9 + i * 0.3; F.box(Math.sin(a) * 0.30, 0.86, 0.72 + Math.cos(a) * 0.08, 0.11, 0.28, 0.02, a, pl[i % 3], i % 3 === 1 ? 'lacquer' : 'metal'); }
    /* the crinet down the neck and the chanfron on the head board */
    for (let i = 0; i < 5; i++) { const t = i / 4; F.box(0, 1.24 + t * 0.44, 0.66 + t * 0.22, 0.22, 0.10, 0.06, 0, pl[i % 3], i % 3 === 1 ? 'lacquer' : 'metal'); }
    F.beam(0, 1.70, 0.90, 0, 1.53, 1.25, 0.18, 0.04, F.col('iron'), 'metal');
    F.ball(0, 1.66, 0.93, 0.03, F.col('brass'), 'metal');
    F.cone(0, 1.74, 0.86, 0.025, 0.14, 0, F.col('brass'), 'metal');
  }
});

/* ======================================================================
   GOLD, FROM THE LODE TO THE LEAF (settlements/xanadu/GOLD-PROPS-SCOPE.md sections 2.3, 3.3, 4.3, 5.3, 6.3 and 7.3, with
   the owner's answers of 2026-12-07: no mercury anywhere, gilding is leaf laid on size). Kold-Lod's adit camp (the tally
   house, the searching house, the bunkhouse) and its mill camp stand above the tree line: every stick came up by mule, so
   the mine's pieces are lean poplar, mended and lashed, iron-shod, felt and yak hide, dung cakes for the stoves. Then the
   Golden Tears' gold room, Strongwall's assay court and strongroom, Gihon's Mint and treasury, the goldbeaters and the
   gilders. Each step of the Fifth has its scale, its seal and its ledger, rough chalk at the adit and gilt at the Mint.
   Marks are the Sultanate's aksara (xwAksara) and the eight-spoked wheel, never Latin. Keyed
   xanadu_{mine,mill,tears,assay,strongroom,mint,treasury,guild}_<name>.
   ====================================================================== */
/* a panel of the Sultanate's script on a ground: n aksara, after the wheel when wheel is set */
function xauScript(F, x, y, z, w, h, ry, key, ground, ink, n, seed, fam, wheel) {
  F.decal(x, y, z, w, h, ry, key, function (g, W, H) {
    g.fillStyle = F.css(ground); g.fillRect(0, 0, W, H);
    g.strokeStyle = F.css(ink); g.lineWidth = Math.max(1.5, Math.min(W, H) * 0.04); g.strokeRect(2, 2, W - 4, H - 4);
    let x0 = W * 0.06;
    if (wheel) { xwWheel8(g, x0 + H * 0.36, H * 0.5, H * 0.3, F.css(ink), Math.max(1.2, H * 0.05)); x0 += H * 0.82; }
    const s = Math.min(H * 0.66, (W - x0 - W * 0.05) / Math.max(1, n));
    for (let k = 0; k < n; k++) xwAksara(g, x0 + k * s, (H - s) / 2, s * 0.92, seed + k, F.css(ink));
  }, fam);
}
/* a mine leg: a squared pole from the floor to y1 at (x, z), s thick, on an iron shoe; mend: a splint lashed on with rawhide */
function xauLeg(F, x, z, y1, s, wood, iron, mend) {
  F.box(x, 0, z, s + 0.014, 0.05, s + 0.014, 0, iron, 'metal');
  F.box(x, 0.05, z, s, y1 - 0.05, s, 0, wood, 'wood');
  if (mend) {
    F.box(x + s / 2 + 0.01, y1 * 0.3, z, 0.02, y1 * 0.3, s * 0.8, 0, F.shade(wood, -0.12), 'wood');
    for (const t of [0.36, 0.54]) xwRing(F, x + 0.008, y1 * t, z, s * 0.8, 0.006, XW_X, XW_Z, F.col('sinewTan'), 'hide', 8, 4);
  }
}
/* a wicker ore basket standing at (x, y, z), its rim r at height h, heaped with quartz and dark country rock */
function xauOreBasket(F, x, y, z, r, h) {
  F.lathe(x, y, z, [[r * 0.7, 0], [r * 0.82, h * 0.15], [r * 0.98, h * 0.8], [r, h]], 0, F.col('tulReed'), 'wicker', { nu: 16, double: true });
  xwRing(F, x, y + h, z, r, 0.008, XW_X, XW_Z, F.col('timberMineDark'), 'wood', 16, 5);
  F.lathe(x, y + h * 0.7, z, [[r * 0.94, 0], [r * 0.7, h * 0.32], [r * 0.3, h * 0.48], [0, h * 0.52]], 0, F.col('oreGrey'), 'stone', { nu: 14 });
  for (let i = 0; i < 5; i++) {
    const a = i * 1.3;
    F.ball(x + Math.cos(a) * r * 0.45, y + h * 1.02 + (i % 2) * 0.02, z + Math.sin(a) * r * 0.45, r * 0.16, F.col(i % 2 ? 'oreQuartz' : 'oreGrey'), 'stone');
  }
}
/* an iron-banded chest w x h x d standing at (x, y, z): the body, a stepped lid, n straps over front and lid, corner irons */
function xauChest(F, x, y, z, w, h, d, wood, famW, iron, n) {
  F.box(x, y, z, w, h * 0.82, d, 0, wood, famW);
  F.box(x, y + h * 0.82, z, w + 0.02, h * 0.1, d + 0.02, 0, F.shade(wood, -0.08), famW);
  F.box(x, y + h * 0.92, z, w - 0.06, h * 0.08 - 0.004, d - 0.06, 0, F.shade(wood, -0.04), famW);
  for (let i = 0; i < n; i++) {
    const sx = x - w / 2 + w * (i + 0.5) / n;
    F.box(sx, y, z + d / 2, 0.04, h * 0.82, 0.02, 0, iron, 'metal');
    F.box(sx, y + h - 0.012, z, 0.04, 0.02, d - 0.07, 0, iron, 'metal');
  }
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.box(x + sx * (w / 2 - 0.02), y, z + sz * (d / 2 - 0.02), 0.06, h * 0.82, 0.06, 0, iron, 'metal');
}
/* a padlock hung on its hasp, s its scale, on a face at z */
function xauPadlock(F, x, y, z, s, col) {
  F.box(x, y + 0.03 * s, z - 0.004, 0.03 * s, 0.08 * s, 0.02, 0, col, 'metal');
  F.box(x, y, z + 0.012, 0.05 * s, 0.05 * s, 0.022, 0, col, 'metal');
  xwArc(F, x, y + 0.05 * s, z + 0.012, 0.017 * s, 0.005, 0, Math.PI, XW_X, XW_Y, col, 'metal', 8, 4);
}
/* an equal-arm balance hung from (x, y, z): the beam along x of half-span a, two pans on three cords each, drop below it */
function xauBalance(F, x, y, z, a, drop, rPan, beamCol, beamFam, panCol, panFam) {
  F.rod(x, y, z, x, y - 0.05, z, 0.004, beamCol, beamFam);
  F.rod(x - a, y - 0.05, z, x + a, y - 0.05, z, 0.006, beamCol, beamFam);
  F.cone(x, y - 0.05, z, 0.008, 0.05, 0, beamCol, beamFam);
  for (const s of [-1, 1]) {
    const px = x + s * a;
    for (let k = 0; k < 3; k++) { const t = k * F.TAU / 3; F.rod(px, y - 0.05, z, px + Math.cos(t) * rPan * 0.9, y - 0.05 - drop, z + Math.sin(t) * rPan * 0.9, 0.0025, beamCol, beamFam); }
    F.lathe(px, y - 0.07 - drop, z, [[0.004, 0], [rPan * 0.85, 0.008], [rPan, 0.02]], 0, panCol, panFam, { nu: 14, double: true });
  }
}
/* a clay lamp pinched to a spout (+x), its hook; lit: a flame at the spout */
function xauClayLamp(F, x, y, z, lit) {
  F.lathe(x, y, z, [[0.024, 0], [0.04, 0.012], [0.046, 0.026], [0.034, 0.036]], 0, F.col('crucibleClay'), 'terracotta', { nu: 12 });
  F.ell(x + 0.046, y + 0.027, z, 0.022, 0.01, 0.014, 0, F.col('crucibleClay'), 'terracotta');
  F.rod(x - 0.04, y + 0.03, z, x - 0.05, y + 0.1, z, 0.003, F.col('iron'), 'metal');
  F.lathe(x, y + 0.02, z, [[0.0, 0], [0.032, 0.002], [0.036, 0.012]], 0, F.col('tallow'), 'food', { nu: 10 });
  if (lit) F.ell(x + 0.06, y + 0.05, z, 0.008, 0.018, 0.008, 0, F.col('flame'), 'glow');
}
/* a sealed sample bag: a leather poke tied with cord, red wax over the knot, its lead tag on a thong */
function xauSampleBag(F, x, y, z, s, col) {
  F.lathe(x, y, z, [[0.0, 0], [0.06 * s, 0.006], [0.075 * s, 0.06 * s], [0.06 * s, 0.13 * s], [0.02 * s, 0.16 * s], [0.032 * s, 0.2 * s]], 0, col, 'hide', { nu: 12 });
  xwRing(F, x, y + 0.155 * s, z, 0.022 * s, 0.004, XW_X, XW_Z, F.col('sinewTan'), 'rope', 10, 4);
  F.ball(x, y + 0.16 * s, z + 0.022 * s, 0.012 * s, F.col('wax'), 'food');
  F.rod(x + 0.015 * s, y + 0.155 * s, z + 0.02 * s, x + 0.04 * s, y + 0.09 * s, z + 0.07 * s, 0.002, F.col('sinewTan'), 'rope');
  F.box(x + 0.04 * s, y + 0.06 * s, z + 0.074 * s, 0.03, 0.035, 0.02, 0, F.col('lead'), 'metal');
}
/* a trough mould: n bar cavities in a row along x in one iron block at (x, y, z); full: a cast bar in its first cavity */
function xauMould(F, x, y, z, n, full) {
  const ir = F.col('iron'), L = 0.13, W = 0.05, gap = 0.025, len = n * W + (n + 1) * gap;
  F.box(x, y, z, len, 0.025, L + 0.05, 0, ir, 'metal');
  for (let i = 0; i <= n; i++) F.box(x - len / 2 + gap / 2 + i * (W + gap), y + 0.025, z, gap, 0.025, L + 0.05, 0, ir, 'metal');
  for (const s of [-1, 1]) F.box(x, y + 0.025, z + s * (L / 2 + 0.0125), len, 0.025, 0.025, 0, ir, 'metal');
  F.box(x, y + 0.024, z, len - 0.01, 0.02, L, 0, F.col('soot'), 'metal');
  if (full) F.box(x - len / 2 + gap + W / 2, y + 0.03, z, W - 0.008, 0.02, L - 0.01, 0, F.col('gold'), 'gold');
}
/* a coin chest of the treasury (the coin_bag_strongchest's look) at (x, y, z), its number in aksara on a brass plate */
function xauCoinChest(F, x, y, z, w, h, d, idx) {
  xauChest(F, x, y, z, w, h, d, F.col('timberRoseDark'), 'wood', F.col('iron'), 2);
  F.box(x, y + h * 0.3, z + d / 2 + 0.006, 0.12, 0.1, 0.02, 0, F.col('brass'), 'metal');
  xauScript(F, x, y + h * 0.3 + 0.01, z + d / 2 + 0.0175, 0.1, 0.08, 0, 'xanadu_treasury_chest_no' + idx, F.col('brass'), F.col('soot'), 1, idx, 'metal', false);
  xauPadlock(F, x, y + h * 0.62, z + d / 2 + 0.01, 1, F.col('iron'));
}

/* ---------------------------------------------------------------- Kold-Lod's adit camp (2.3) */
FURN({
  key: 'xanadu_mine_tally_scale_bench', name: 'Kold-Lod tally house: ore bench, the great steelyard and the crews\' chalk board', culture: 'xanadu', tier: 'common',
  type: 'workstation', role: 'weigh_scale', setting: 'indoor', job: 'mining',
  rooms: ['mine_tally_house', 'counting_house', 'store', 'workshop'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['timber', 'metal', 'stone', 'wicker', 'hide', 'cloth'], w: 2.0, d: 0.9, h: 2.1, variants: 1,
  build: function (F) {
    /* the tally board on the back wall between two shod posts: slate, each crew's name in aksara down the left and its
       loads chalked in fives; a poplar bench, mended, iron at the corners; the steelyard hung from a gallows arm over a
       basket of ore on the bench, another heaped on the floor, the crews' split tally sticks, a felt pad, a stone proof weight */
    const wd = F.col('timberMine'), dk = F.col('timberMineDark'), ir = F.col('iron');
    for (const x of [-0.94, 0.94]) xauLeg(F, x, -0.42, 2.06, 0.06, dk, ir, false);
    F.box(0, 1.02, -0.43, 1.82, 0.98, 0.03, 0, F.col('slateBoard'), 'stone');
    F.box(0, 2.0, -0.42, 1.94, 0.06, 0.06, 0, dk, 'wood');
    F.box(0, 0.98, -0.4, 1.82, 0.04, 0.08, 0, dk, 'wood');
    F.decal(-0.12, 1.06, -0.413, 1.5, 0.9, 0, 'xanadu_mine_tally_board', function (g, W, H) {
      g.fillStyle = F.css(F.col('slateBoard')); g.fillRect(0, 0, W, H);
      const ch = F.css(F.col('chalk'));
      xwWheel8(g, W * 0.06, H * 0.1, H * 0.06, ch, 1.5);
      for (let k = 0; k < 4; k++) xwAksara(g, W * 0.12 + k * H * 0.11, H * 0.03, H * 0.1, k + 11, ch);
      g.strokeStyle = ch; g.lineWidth = 2;
      for (let r = 0; r < 6; r++) {
        const y = H * (0.2 + r * 0.13);
        g.beginPath(); g.moveTo(W * 0.02, y + H * 0.115); g.lineTo(W * 0.98, y + H * 0.115); g.stroke();
        xwAksara(g, W * 0.02, y, H * 0.1, r * 3 + 1, ch); xwAksara(g, W * 0.02 + H * 0.1, y, H * 0.1, r * 3 + 2, ch);
        const n = 7 + ((r * 5) % 9);
        for (let q = 0; q < n; q++) {
          const gx = W * 0.2 + q * W * 0.085;
          for (let s = 0; s < 4; s++) { g.beginPath(); g.moveTo(gx + s * W * 0.012, y + H * 0.015); g.lineTo(gx + s * W * 0.012, y + H * 0.1); g.stroke(); }
          if (q < n - 1 || r % 2) { g.beginPath(); g.moveTo(gx - W * 0.006, y + H * 0.09); g.lineTo(gx + W * 0.046, y + H * 0.025); g.stroke(); }
        }
      }
    }, 'stone');
    /* the bench */
    for (const x of [-0.86, 0.86]) for (const z of [-0.34, 0.1]) xauLeg(F, x, z, 0.62, 0.07, wd, ir, x < 0 && z > 0);
    for (const z of [-0.34, 0.1]) F.box(0, 0.16, z, 1.66, 0.06, 0.05, 0, dk, 'wood');
    for (const x of [-0.86, 0.86]) { F.box(x, 0.16, -0.12, 0.05, 0.06, 0.38, 0, dk, 'wood'); F.box(x + (x < 0 ? -0.045 : 0.045), 0.17, -0.12, 0.02, 0.04, 0.05, 0, wd, 'wood'); }
    F.box(0, 0.62, -0.12, 1.9, 0.07, 0.56, 0, wd, 'wood');
    for (const x of [-0.93, 0.93]) F.box(x, 0.6, -0.12, 0.03, 0.11, 0.6, 0, ir, 'metal');
    F.pillow(-0.5, 0.705, -0.14, 0.6, 0.03, 0.4, 0, F.col('yakFelt'), 'cloth', { puff: 0.3 });
    /* the gallows arm and the steelyard over the basket */
    F.box(0.5, 1.7, -0.405, 0.12, 0.24, 0.03, 0, dk, 'wood');
    F.beam(0.5, 1.86, -0.405, 0.5, 1.86, 0.12, 0.07, 0.07, dk, 'wood');
    F.beam(0.5, 1.72, -0.39, 0.5, 1.84, -0.05, 0.05, 0.05, dk, 'wood');
    F.rod(0.5, 1.83, 0.06, 0.5, 1.6, 0.06, 0.006, ir, 'metal');
    xwRing(F, 0.5, 1.6, 0.06, 0.018, 0.005, XW_X, XW_Y, ir, 'metal', 10, 4);
    F.rod(0.38, 1.58, 0.06, 0.98, 1.56, 0.06, 0.01, ir, 'metal');
    for (let k = 0; k < 8; k++) F.box(0.6 + k * 0.045, 1.575, 0.06, 0.006, 0.02, 0.024, 0, F.col('brass'), 'metal');
    F.rod(0.84, 1.565, 0.06, 0.84, 1.49, 0.06, 0.004, ir, 'metal');
    F.lathe(0.84, 1.4, 0.06, [[0.0, 0], [0.032, 0.006], [0.038, 0.045], [0.02, 0.085], [0.0, 0.09]], 0, ir, 'metal', { nu: 12 });
    F.rod(0.4, 1.575, 0.06, 0.4, 1.46, 0.06, 0.005, ir, 'metal');
    xauOreBasket(F, 0.4, 0.69, 0.06, 0.15, 0.26);
    for (let k = 0; k < 3; k++) { const a = k * F.TAU / 3 + 0.4; F.rod(0.4, 1.46, 0.06, 0.4 + Math.cos(a) * 0.14, 0.95, 0.06 + Math.sin(a) * 0.14, 0.003, ir, 'metal'); }
    xauOreBasket(F, -0.68, 0, 0.27, 0.16, 0.3);
    /* the split tally sticks, a bundle tied with rawhide, and the stone proof weight with its iron ring */
    for (let i = 0; i < 6; i++) F.rod(-0.3, 0.705 + (i % 2) * 0.016, 0.0 + i * 0.014, 0.08, 0.705 + (i % 2) * 0.016, 0.01 + i * 0.012, 0.008, F.col('juniperTally'), 'wood');
    for (const x of [-0.2, -0.02]) xwRing(F, x, 0.715, 0.04, 0.05, 0.005, XW_Y, XW_Z, F.col('sinewTan'), 'hide', 10, 4);
    F.lathe(0.0, 0.69, -0.26, [[0.06, 0], [0.065, 0.06], [0.04, 0.09], [0.0, 0.095]], 0, F.col('stoneSlate'), 'stone', { nu: 12 });
    xwArc(F, 0.0, 0.785, -0.26, 0.03, 0.006, 0, Math.PI, XW_X, XW_Y, ir, 'metal', 8, 4);
  }
});

FURN({
  key: 'xanadu_mine_searching_booth', name: 'Kold-Lod searching house: the searcher\'s booth, its bench and the row of felt coats', culture: 'xanadu', tier: 'common',
  type: 'workstation', role: 'search_booth', setting: 'indoor', job: 'mining',
  rooms: ['mine_searching_house', 'guard', 'store'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['timber', 'metal', 'hide', 'cloth', 'stone', 'gold', 'food', 'emissive', 'terracotta'], w: 2.2, d: 1.1, h: 2.2, variants: 1,
  build: function (F) {
    /* a plank wall; at its left the booth where the shift is searched (two partitions, a hide curtain drawn aside, a stone to
       stand on, a shelf with the tray for what was found), the header over it with the searcher's mark; at its right the
       hook rail with the miners' felt coats and the bench where they unlace their boots; the searcher's stool and his wand
       with the wheel finial */
    const wd = F.col('timberMine'), dk = F.col('timberMineDark'), ir = F.col('iron'), hd = F.col('yakHide');
    for (let i = 0; i < 11; i++) F.box(-1.0 + i * 0.2, 0, -0.53, 0.19, 2.1, 0.04, 0, F.shade(wd, ((i * 7) % 5) * 0.03 - 0.06), 'wood');
    F.box(0, 2.1, -0.5, 2.2, 0.08, 0.1, 0, dk, 'wood');
    F.box(0, 0, -0.5, 2.2, 0.08, 0.06, 0, dk, 'wood');
    /* the booth */
    for (const x of [-1.07, -0.25]) F.box(x, 0, -0.06, 0.04, 1.9, 0.9, 0, wd, 'wood');
    for (const x of [-1.07, -0.25]) for (const y of [0.5, 1.4]) F.box(x, y, -0.06, 0.05, 0.06, 0.9, 0, dk, 'wood');
    F.box(-0.66, 1.9, 0.36, 0.86, 0.2, 0.04, 0, dk, 'wood');
    xauScript(F, -0.66, 1.92, 0.382, 0.74, 0.16, 0, 'xanadu_mine_search_header', F.col('timberMineDark'), F.col('chalk'), 4, 21, 'wood', true);
    F.rod(-1.05, 1.86, 0.33, -0.27, 1.86, 0.33, 0.012, ir, 'metal');
    F.ell(-0.98, 1.0, 0.33, 0.06, 0.86, 0.05, 0, hd, 'hide');
    for (const x of [-1.0, -0.96]) xwRing(F, x, 1.86, 0.33, 0.02, 0.005, XW_Y, XW_Z, ir, 'metal', 8, 4);
    F.box(-0.66, 0, -0.1, 0.5, 0.08, 0.5, 0, F.col('stoneSlate'), 'stone');
    F.box(-0.66, 1.1, -0.42, 0.76, 0.04, 0.18, 0, dk, 'wood');
    F.lathe(-0.75, 1.14, -0.42, [[0.0, 0], [0.08, 0.004], [0.1, 0.02], [0.105, 0.026]], 0, F.col('brass'), 'metal', { nu: 14 });
    for (let i = 0; i < 4; i++) F.ball(-0.75 + Math.cos(i * 1.6) * 0.05, 1.16, -0.42 + Math.sin(i * 1.6) * 0.04, 0.014, F.col(i % 2 ? 'gold' : 'oreQuartz'), i % 2 ? 'gold' : 'stone');
    F.rod(-0.66, 1.75, -0.5, -0.66, 1.75, -0.38, 0.006, ir, 'metal');
    xauClayLamp(F, -0.66, 1.6, -0.38, true);
    /* the coats on their hooks, the bench and the boots */
    F.box(0.4, 1.66, -0.49, 1.3, 0.08, 0.04, 0, dk, 'wood');
    const coat = [F.col('yakFelt'), F.col('felt'), F.col('woolDun')];
    for (let k = 0; k < 5; k++) {
      const x = -0.15 + k * 0.26;
      F.rod(x, 1.7, -0.47, x, 1.72, -0.39, 0.007, ir, 'metal');
      F.rod(x, 1.72, -0.39, x, 1.78, -0.37, 0.006, ir, 'metal');
      if (k === 2) continue;
      const c = coat[k % 3];
      F.ell(x, 1.3, -0.4, 0.17, 0.4, 0.06, 0, c, 'cloth');
      F.ell(x, 1.66, -0.39, 0.09, 0.05, 0.05, 0, F.shade(c, -0.08), 'cloth');
      for (const s of [-1, 1]) F.tube([[x + s * 0.13, 1.6, -0.39], [x + s * 0.17, 1.3, -0.37], [x + s * 0.16, 1.02, -0.36]], 0.035, c, 'cloth', { seg: 8 });
      F.box(x, 1.12, -0.36, 0.3, 0.03, 0.03, 0, hd, 'hide');
    }
    for (const x of [0.06, 0.9]) xauLeg(F, x, -0.28, 0.42, 0.06, dk, ir, x > 0.5);
    F.box(0.48, 0.42, -0.28, 1.0, 0.05, 0.3, 0, wd, 'wood');
    for (const x of [0.25, 0.42, 0.7]) F.ell(x, 0.07, 0.05, 0.05, 0.07, 0.12, 0.2, hd, 'hide');
    /* the searcher's stool and his wand */
    F.lathe(-0.05, 0, 0.32, [[0.13, 0], [0.09, 0.04], [0.07, 0.38], [0.14, 0.44], [0.13, 0.46]], 0, wd, 'wood', { nu: 12 });
    F.pillow(-0.05, 0.47, 0.32, 0.22, 0.03, 0.22, 0, F.col('yakFelt'), 'cloth', { puff: 0.4 });
    F.rod(-0.2, 0.0, 0.42, -0.22, 1.16, 0.34, 0.012, dk, 'wood');
    F.lathe(-0.22, 1.16, 0.34, [[0.016, 0], [0.012, 0.02], [0.016, 0.03]], 0, F.col('brass'), 'metal', { nu: 10 });
    xwRing(F, -0.22, 1.24, 0.34, 0.045, 0.005, XW_X, XW_Y, F.col('brass'), 'metal', 16, 4);
    for (let k = 0; k < 4; k++) { const a = k * Math.PI / 4; F.rod(-0.22 - Math.cos(a) * 0.045, 1.24 - Math.sin(a) * 0.045, 0.34, -0.22 + Math.cos(a) * 0.045, 1.24 + Math.sin(a) * 0.045, 0.34, 0.003, F.col('brass'), 'metal'); }
  }
});

FURN({
  key: 'xanadu_mine_tool_rack', name: 'Kold-Lod tool rack: drill steels in graded slots, jacks on pegs, the sharpening block', culture: 'xanadu', tier: 'common',
  type: 'rack', role: 'tool_rack', setting: 'indoor', job: 'mining',
  rooms: ['mine_tally_house', 'mine_searching_house', 'workshop', 'store', 'smithy'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'metal', 'hide', 'rope', 'cloth'], w: 1.6, d: 0.5, h: 1.7, variants: 1,
  build: function (F) {
    /* two shod posts, three back boards; at the left a floor trough and a slotted rail holding nine octagonal drill steels in
       three lengths; at the right the single and double jacks hung head-up on pegs, rawhide at the neck, a shelf with the
       moil and the gads, a plug and its feathers on a cord; in front the log block with its iron sharpening anvil */
    const wd = F.col('timberMine'), dk = F.col('timberMineDark'), ir = F.col('iron'), ash = F.col('timberRoseLight');
    for (const x of [-0.76, 0.76]) xauLeg(F, x, -0.2, 1.66, 0.06, dk, ir, x > 0);
    for (const y of [0.3, 0.75, 1.2]) F.box(0, y, -0.235, 1.46, 0.18, 0.03, 0, F.shade(wd, (y * 13 % 3) * 0.03), 'wood');
    F.box(0, 1.62, -0.22, 1.6, 0.06, 0.06, 0, dk, 'wood');
    /* the steels */
    F.box(-0.38, 0, -0.1, 0.74, 0.04, 0.24, 0, dk, 'wood');
    for (const s of [-1, 1]) F.box(-0.38, 0.04, -0.1 + s * 0.11, 0.74, 0.08, 0.03, 0, wd, 'wood');
    F.box(-0.38, 1.02, -0.13, 0.74, 0.05, 0.2, 0, dk, 'wood');
    for (let i = 0; i <= 9; i++) F.box(-0.735 + i * 0.079, 1.07, -0.08, 0.016, 0.03, 0.1, 0, wd, 'wood');
    for (let i = 0; i < 9; i++) {
      const x = -0.695 + i * 0.079, L = [1.1, 1.28, 1.46][Math.floor(i / 3)] - 0.05;
      F.frustum(x, 0.05, -0.1, 0.014, 0.014, L, 0, ir, 'metal', 8);
      F.frustum(x, 0.05 + L, -0.1, 0.02, 0.016, 0.025, 0, F.shade(ir, 0.1), 'metal', 8);
    }
    /* the jacks */
    for (const x of [0.2, 0.3, 0.5, 0.64]) F.rod(x, 1.3 + (x > 0.4 ? 0.14 : 0), -0.22, x, 1.3 + (x > 0.4 ? 0.14 : 0), -0.14, 0.01, dk, 'wood');
    F.box(0.25, 1.315, -0.17, 0.13, 0.045, 0.045, 0, ir, 'metal');
    F.rod(0.25, 1.32, -0.17, 0.25, 0.98, -0.17, 0.014, ash, 'wood');
    xwRing(F, 0.25, 1.29, -0.17, 0.018, 0.005, XW_X, XW_Z, F.col('sinewTan'), 'hide', 8, 4);
    F.box(0.57, 1.455, -0.17, 0.19, 0.065, 0.065, 0, ir, 'metal');
    F.rod(0.57, 1.46, -0.17, 0.57, 0.66, -0.17, 0.017, ash, 'wood');
    xwRing(F, 0.57, 1.42, -0.17, 0.021, 0.005, XW_X, XW_Z, F.col('sinewTan'), 'hide', 8, 4);
    F.pillow(0.57, 0.8, -0.17, 0.05, 0.12, 0.05, 0, F.col('yakFelt'), 'cloth', { puff: 0.6 });
    /* the moil, the gads, the plug and feathers */
    F.box(0.38, 0.6, -0.16, 0.7, 0.03, 0.13, 0, wd, 'wood');
    for (const x of [0.06, 0.7]) F.beam(x, 0.48, -0.22, x, 0.6, -0.12, 0.03, 0.03, dk, 'wood');
    F.tube([[0.1, 0.645, -0.14], [0.3, 0.645, -0.14], [0.36, 0.645, -0.14]], function (t) { return 0.016 * (1 - 0.8 * Math.max(0, t - 0.7) / 0.3); }, ir, 'metal', { seg: 8 });
    for (const z of [-0.18, -0.12]) F.beam(0.42, 0.645, z, 0.62, 0.645, z, 0.03, 0.018, ir, 'metal');
    F.rod(0.05, 1.5, -0.22, 0.05, 1.5, -0.15, 0.008, dk, 'wood');
    F.rod(0.05, 1.5, -0.15, 0.05, 1.18, -0.15, 0.004, F.col('sinewTan'), 'rope');
    for (let k = 0; k < 3; k++) {
      const y = 1.38 - k * 0.07;
      F.beam(0.05, y, -0.15, 0.05, y - 0.07, -0.15, 0.022, 0.016, ir, 'metal');
      for (const s of [-1, 1]) F.beam(0.05 + s * 0.016, y, -0.15, 0.05 + s * 0.013, y - 0.06, -0.15, 0.008, 0.016, F.shade(ir, 0.08), 'metal');
    }
    /* the sharpening block */
    F.lathe(0.5, 0, 0.08, [[0.15, 0], [0.14, 0.05], [0.13, 0.4], [0.135, 0.42]], 0, F.col('timberMine'), 'wood', { nu: 14 });
    for (const y of [0.08, 0.36]) xwRing(F, 0.5, y, 0.08, 0.142, 0.007, XW_X, XW_Z, ir, 'metal', 16, 4);
    F.box(0.5, 0.42, 0.08, 0.2, 0.09, 0.12, 0, ir, 'metal');
    F.box(0.5, 0.51, 0.08, 0.24, 0.03, 0.1, 0, F.shade(ir, 0.1), 'metal');
  }
});

FURN({
  key: 'xanadu_mine_lamp_niche_shelf', name: 'Kold-Lod lamp shelf: clay tallow lamps and the tallow crock', culture: 'xanadu', tier: 'common',
  type: 'shelf', role: 'lamp_shelf', setting: 'indoor',
  rooms: ['mine_tally_house', 'mine_searching_house', 'mine_bunkhouse', 'store', 'barracks'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'metal', 'terracotta', 'ceramic', 'food', 'emissive', 'rope'], w: 0.9, d: 0.3, h: 1.6, variants: 1,
  build: function (F) {
    /* two poplar uprights on the wall, a back board, two shelves on braces and an eave over them; pinched clay lamps along
       both shelves (two lit), their hooks for the timber sets; the tallow crock and a bundle of wicks on the lower shelf;
       spare lamps hung on nails under the shelf */
    const wd = F.col('timberMine'), dk = F.col('timberMineDark'), ir = F.col('iron');
    for (const x of [-0.42, 0.42]) F.box(x, 0, -0.13, 0.05, 1.58, 0.04, 0, dk, 'wood');
    F.box(0, 0.82, -0.14, 0.8, 0.72, 0.02, 0, wd, 'wood');
    F.box(0, 0.1, -0.12, 0.8, 0.05, 0.03, 0, dk, 'wood');
    for (const y of [0.88, 1.22]) {
      F.box(0, y, -0.03, 0.88, 0.03, 0.24, 0, wd, 'wood');
      for (const x of [-0.36, 0.36]) F.beam(x, y - 0.16, -0.13, x, y, -0.02, 0.03, 0.03, dk, 'wood');
    }
    F.box(0, 1.54, -0.03, 0.9, 0.04, 0.26, 0, dk, 'wood');
    F.box(0, 1.5, 0.08, 0.9, 0.04, 0.03, 0, dk, 'wood');
    for (let i = 0; i < 4; i++) xauClayLamp(F, -0.3 + i * 0.19, 1.25, -0.02, i === 1);
    xauClayLamp(F, 0.1, 0.91, -0.02, true);
    xauClayLamp(F, 0.28, 0.91, -0.04, false);
    F.lathe(-0.22, 0.91, -0.03, [[0.06, 0], [0.085, 0.05], [0.08, 0.14], [0.06, 0.17], [0.065, 0.19]], 0, F.col('crucibleClay'), 'ceramic', { nu: 14 });
    F.lathe(-0.22, 1.08, -0.03, [[0.0, 0], [0.058, 0.004]], 0, F.col('tallow'), 'food', { nu: 12 });
    F.rod(-0.22, 1.09, -0.03, -0.17, 1.2, 0.02, 0.006, F.col('timberRoseLight'), 'wood');
    for (let i = 0; i < 5; i++) F.rod(-0.1, 0.915 + i * 0.006, 0.04, 0.04, 0.915 + i * 0.006, 0.05 + (i % 2) * 0.01, 0.004, F.col('linenGauze'), 'rope');
    for (const x of [-0.2, 0.2]) {
      F.rod(x, 0.86, 0.06, x, 0.86, 0.09, 0.004, ir, 'metal');
      F.rod(x, 0.86, 0.09, x, 0.76, 0.09, 0.003, ir, 'metal');
      xauClayLamp(F, x, 0.7, 0.09, false);
    }
    F.lamp(0, 1.0, 0.05, 0.35, 3);
  }
});

FURN({
  key: 'xanadu_mine_bunk_tier', name: 'Kold-Lod bunkhouse: three-high bunk in felt and yak hide, a dung-cake stove at its foot', culture: 'xanadu', tier: 'common',
  type: 'bed', role: 'bunk', setting: 'indoor',
  rooms: ['mine_bunkhouse', 'barracks', 'dormitory'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'metal', 'cloth', 'hide', 'terracotta', 'emissive', 'wicker'], w: 2.6, d: 0.95, h: 2.3, variants: 1,
  build: function (F) {
    /* four shod poles and three tiers of rails and slats, a felt pad, a yak-hide robe and a rolled felt bolster on each;
       a ladder pegged to the front; at the foot the stove box of mud on a frame, its iron plate, the fire door open on the
       dung-cake glow, the pipe up the corner, the kettle, and the basket of dried dung cakes */
    const wd = F.col('timberMine'), dk = F.col('timberMineDark'), ir = F.col('iron');
    const x0 = -1.25, x1 = 0.7, cx = (x0 + x1) / 2, L = x1 - x0;
    for (const x of [x0, x1]) for (const z of [-0.42, 0.42]) xauLeg(F, x, z, 2.25, 0.08, dk, ir, x === x0 && z > 0);
    const felt = [F.col('yakFelt'), F.col('felt'), F.col('woolDun')];
    [0.3, 1.05, 1.8].forEach(function (y, t) {
      for (const z of [-0.42, 0.42]) F.box(cx, y, z, L - 0.08, 0.08, 0.06, 0, wd, 'wood');
      for (const x of [x0, x1]) F.box(x, y, 0, 0.06, 0.08, 0.78, 0, wd, 'wood');
      for (let i = 0; i < 7; i++) F.box(x0 + 0.17 + i * 0.27, y + 0.06, 0, 0.1, 0.02, 0.78, 0, F.shade(wd, 0.06), 'wood');
      F.pillow(cx, y + 0.12, 0, L - 0.14, 0.08, 0.74, 0, felt[t], 'cloth', { puff: 0.3, round: 4 });
      F.pillow(cx + 0.25, y + 0.17, 0.04, L * 0.6, 0.04, 0.7, 0.04 * (t - 1), F.col('yakHide'), 'hide', { puff: 0.25, round: 3 });
      F.bolster(x0 + 0.16, y + 0.2, 0, 0.62, 0.06, Math.PI / 2, F.shade(felt[(t + 1) % 3], -0.05), 'cloth');
    });
    for (const x of [0.36, 0.62]) F.box(x, 0, 0.455, 0.04, 2.05, 0.03, 0, dk, 'wood');
    for (let k = 1; k <= 6; k++) F.rod(0.36, k * 0.3, 0.455, 0.62, k * 0.3, 0.455, 0.014, wd, 'wood');
    /* the stove */
    const sx = 1.03;
    for (const x of [sx - 0.22, sx + 0.22]) for (const z of [-0.26, 0.26]) F.box(x, 0, z, 0.05, 0.12, 0.05, 0, dk, 'wood');
    F.box(sx, 0.08, 0, 0.5, 0.54, 0.6, 0, F.col('crucibleClay'), 'terracotta');
    F.box(sx, 0.62, 0, 0.54, 0.03, 0.64, 0, ir, 'metal');
    F.box(sx, 0.16, 0.301, 0.2, 0.16, 0.02, 0, F.col('ember'), 'glow');
    for (const y of [0.15, 0.33]) F.box(sx, y, 0.305, 0.26, 0.02, 0.02, 0, ir, 'metal');
    for (const x of [sx - 0.12, sx + 0.12]) F.box(x, 0.15, 0.305, 0.02, 0.2, 0.02, 0, ir, 'metal');
    F.box(sx + 0.13, 0.16, 0.38, 0.02, 0.16, 0.14, 0, ir, 'metal');
    F.cyl(sx + 0.08, 0.65, -0.16, 0.06, 1.55, 0, ir, 'metal');
    xwRing(F, sx + 0.08, 1.9, -0.16, 0.066, 0.008, XW_X, XW_Z, ir, 'metal', 14, 4);
    F.lathe(sx - 0.1, 0.65, 0.1, [[0.07, 0], [0.09, 0.05], [0.085, 0.12], [0.04, 0.16], [0.045, 0.18]], 0, F.col('copperWarm'), 'metal', { nu: 14 });
    xwArc(F, sx - 0.1, 0.83, 0.1, 0.06, 0.005, 0, Math.PI, XW_X, XW_Y, F.col('iron'), 'metal', 8, 4);
    F.lathe(0.98, 0, 0.42, [[0.05, 0], [0.065, 0.03], [0.07, 0.15]], 0, F.col('tulReed'), 'wicker', { nu: 12, double: true });
    for (let k = 0; k < 4; k++) F.lathe(0.98 + (k % 2) * 0.01, 0.06 + k * 0.03, 0.42, [[0.0, 0], [0.058, 0.004], [0.06, 0.022], [0.0, 0.03]], k * 0.7, F.shade(F.col('dungCake'), (k % 2) * 0.06), 'terracotta', { nu: 10 });
  }
});

FURN({
  key: 'xanadu_mine_shrine_ore_offering', name: 'Kold-Lod face shrine: the first ore of a new face under butter lamps', culture: 'xanadu', tier: 'common',
  type: 'shrine', role: 'shrine', setting: 'both',
  rooms: ['mine_tally_house', 'mine_bunkhouse', 'mine_searching_house', 'shrine', 'yard'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['stone', 'metal', 'food', 'emissive', 'cloth', 'gold'], w: 0.8, d: 0.4, h: 1.55, variants: 1,
  build: function (F) {
    /* a cairn of dressed country rock, its top course a mani stone cut with aksara; a slab on it and an upright back slab
       painted with the wheel; a slate lintel with a white scarf over it; on the slab the first lumps of the new face, quartz
       showing gold, two brass butter lamps and a red-tipped dough offering */
    const gr = F.col('oreGrey'), sl = F.col('stoneSlate'), br = F.col('brass');
    const C = [[[-0.2, 0.36], [0.17, 0.3]], [[-0.16, 0.3], [0.19, 0.34]], [[0.0, 0.66]]];
    C.forEach(function (row, r) { for (const s of row) F.box(s[0], r * 0.22, -0.03, s[1] - 0.01, 0.21, 0.32 - r * 0.02, 0, F.shade(r % 2 ? sl : gr, ((r + s[0] * 10) % 3) * 0.03), 'stone'); });
    xauScript(F, 0, 0.47, 0.127, 0.6, 0.16, 0, 'xanadu_mine_mani_stone', F.col('stoneSlate'), F.col('limeWhite'), 6, 31, 'stone', false);
    F.box(0, 0.66, -0.02, 0.78, 0.06, 0.36, 0, sl, 'stone');
    F.box(0, 0.72, -0.18, 0.66, 0.68, 0.04, 0, sl, 'stone');
    F.decal(0, 0.76, -0.159, 0.58, 0.6, 0, 'xanadu_mine_face_shrine', function (g, W, H) {
      g.fillStyle = F.css(F.col('umber')); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(F.col('clothGoldBand')); g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      xwWheel8(g, W / 2, H * 0.42, W * 0.26, F.css(F.col('clothGoldBand')), 3);
      for (let k = 0; k < 4; k++) xwAksara(g, W * (0.14 + k * 0.19), H * 0.78, W * 0.15, k + 40, F.css(F.col('limeWhite')));
    }, 'stone');
    F.box(0, 1.4, -0.1, 0.8, 0.05, 0.24, 0, sl, 'stone');
    for (const x of [-0.31, 0.31]) F.box(x, 1.32, -0.16, 0.08, 0.08, 0.08, 0, gr, 'stone');
    F.tube([[-0.38, 1.44, 0.02], [-0.2, 1.43, 0.03], [0, 1.4, 0.035], [0.2, 1.43, 0.03], [0.34, 1.38, 0.03], [0.36, 1.2, 0.03]], 0.012, F.col('clothIvory'), 'cloth', { seg: 6 });
    for (const [x, z, r] of [[-0.22, -0.02, 0.05], [-0.12, 0.06, 0.04], [0.14, 0.02, 0.045]]) {
      F.ell(x, 0.72 + r * 0.6, z, r, r * 0.7, r * 0.85, x, F.col('oreQuartz'), 'stone');
      for (let k = 0; k < 3; k++) F.ball(x + Math.cos(k * 2.1) * r * 0.7, 0.72 + r * 0.8, z + Math.sin(k * 2.1) * r * 0.6, 0.007, F.col('gold'), 'gold');
    }
    for (const x of [-0.29, 0.28]) {
      F.lathe(x, 0.72, 0.09, [[0.025, 0], [0.012, 0.02], [0.01, 0.05], [0.035, 0.07], [0.038, 0.085]], 0, br, 'metal', { nu: 12 });
      F.lathe(x, 0.795, 0.09, [[0.0, 0], [0.033, 0.004]], 0, F.col('butter'), 'food', { nu: 10 });
      F.ell(x, 0.825, 0.09, 0.008, 0.02, 0.008, 0, F.col('flame'), 'glow');
    }
    F.lathe(0.02, 0.72, 0.08, [[0.04, 0], [0.03, 0.06], [0.012, 0.13], [0.0, 0.15]], 0, F.col('tallow'), 'food', { nu: 10 });
    F.ball(0.02, 0.86, 0.08, 0.012, F.col('lacquerRed'), 'food');
  }
});

/* ---------------------------------------------------------------- Kold-Lod's mill camp (3.3) */
FURN({
  key: 'xanadu_mill_blanket_strakes', name: 'Kold-Lod mill: the blanket strakes of raw fleece and their wash tub', culture: 'xanadu', tier: 'common',
  type: 'workstation', role: 'strakes', setting: 'both', job: 'mining',
  rooms: ['mill_floor', 'workshop', 'yard'], anchor: 'floor', clearance: { front: 0.6, left: 0.5, right: 0.5 },
  materials: ['timber', 'metal', 'cloth', 'glass'], w: 1.4, d: 3.0, h: 1.25, variants: 1,
  build: function (F) {
    /* the sloped table under the battery's pulp: a headbox spilling onto two lanes of raw fleece (the gold-catching
       blankets) held down by battens, on three trestles; the launder at its foot; in front the coopered wash tub where the
       blankets are rinsed of their gold, one fleece over its rim */
    const wd = F.col('timberMine'), dk = F.col('timberMineDark'), ir = F.col('iron'), wt = F.col('water');
    const yAt = function (z) { return 1.0 - 0.2 * (z + 1.4); };
    for (const z of [-1.3, -0.4, 0.5]) {
      const y = yAt(z) - 0.06;
      F.box(0, y - 0.06, z, 1.3, 0.06, 0.08, 0, dk, 'wood');
      for (const s of [-1, 1]) F.beam(s * 0.62, 0, z, s * 0.55, y - 0.06, z, 0.06, 0.06, dk, 'wood');
      F.box(0, 0.12, z, 1.1, 0.05, 0.05, 0, wd, 'wood');
    }
    F.beam(0, 1.0, -1.4, 0, 0.6, 0.6, 1.24, 0.04, wd, 'wood');
    for (const x of [-0.62, 0, 0.62]) F.beam(x, 1.05, -1.4, x, 0.65, 0.6, 0.04, x ? 0.12 : 0.06, dk, 'wood');
    for (const s of [-1, 1]) F.beam(s * 0.31, 1.03, -1.38, s * 0.31, 0.63, 0.58, 0.56, 0.02, s < 0 ? F.col('fleeceRaw') : F.col('fleeceMuddy'), 'cloth');
    for (const z of [-1.0, -0.4, 0.2]) F.box(0, yAt(z) + 0.035, z, 1.2, 0.025, 0.04, 0, dk, 'wood');
    F.box(0, 1.0, -1.45, 1.3, 0.2, 0.1, 0, wd, 'wood');
    F.box(0, 1.15, -1.45, 1.2, 0.02, 0.06, 0, wt, 'glass');
    for (let k = 0; k < 6; k++) F.beam(-0.5 + k * 0.2, 1.04, -1.39, -0.5 + k * 0.2, 0.96, -1.0, 0.05, 0.02, wt, 'glass');
    F.box(0, 0.4, 0.72, 1.3, 0.1, 0.18, 0, dk, 'wood');
    F.box(0, 0.47, 0.72, 1.22, 0.02, 0.12, 0, wt, 'glass');
    for (const x of [-0.55, 0.55]) F.box(x, 0, 0.72, 0.06, 0.4, 0.06, 0, dk, 'wood');
    /* the wash tub */
    F.lathe(0.32, 0, 1.13, [[0.3, 0], [0.32, 0.05], [0.34, 0.45], [0.335, 0.48]], 0, wd, 'wood', { nu: 20, double: true });
    for (const y of [0.08, 0.4]) xwRing(F, 0.32, y, 1.13, 0.335 + (y > 0.2 ? 0.006 : 0), 0.008, XW_X, XW_Z, ir, 'metal', 20, 4);
    F.lathe(0.32, 0.38, 1.13, [[0.0, 0], [0.32, 0.004]], 0, wt, 'glass', { nu: 18 });
    F.tube([[0.42, 0.39, 1.1], [0.6, 0.5, 1.1], [0.66, 0.44, 1.12], [0.68, 0.12, 1.14]], 0.04, F.col('fleeceMuddy'), 'cloth', { seg: 8 });
    F.rod(-0.4, 0, 1.2, -0.5, 1.0, 1.0, 0.015, wd, 'wood');
    F.beam(-0.4, 0.0, 1.2, -0.38, 0.2, 1.16, 0.14, 0.02, wd, 'wood');
  }
});

FURN({
  key: 'xanadu_mill_ore_bin_chute', name: 'Kold-Lod mill: ore bin with its sliding gate onto the chute', culture: 'xanadu', tier: 'common',
  type: 'storage', role: 'ore_bin', setting: 'both', job: 'mining',
  rooms: ['mill_floor', 'store', 'workshop', 'yard'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'metal', 'stone', 'hide'], w: 1.6, d: 1.4, h: 2.1, variants: 1,
  build: function (F) {
    /* a plank bin on four shod posts against the wall, its floor sloping to the front, heaped with broken ore; the iron gate
       in its guides drawn half up, the chute out and down to a yak-hide bucket under its lip; the bin's number chalked on its
       front; a shovel against it */
    const wd = F.col('timberMine'), dk = F.col('timberMineDark'), ir = F.col('iron');
    for (const x of [-0.74, 0.74]) for (const z of [-0.64, -0.06]) xauLeg(F, x, z, 2.05, 0.07, dk, ir, x > 0 && z < 0);
    F.box(0, 0.9, -0.68, 1.42, 1.12, 0.04, 0, wd, 'wood');
    for (const s of [-1, 1]) F.box(s * 0.74, 0.9, -0.36, 0.04, 1.12, 0.56, 0, wd, 'wood');
    F.box(0, 1.45, -0.06, 1.42, 0.57, 0.04, 0, wd, 'wood');
    F.beam(0, 1.42, -0.66, 0, 0.95, -0.08, 1.44, 0.05, dk, 'wood');
    for (const y of [0.92, 1.98]) for (const z of [-0.68, -0.06]) F.box(0, y, z, 1.5, 0.04, 0.05, 0, ir, 'metal');
    F.ell(0, 1.84, -0.36, 0.68, 0.18, 0.28, 0, F.col('oreGrey'), 'stone');
    for (let i = 0; i < 7; i++) F.ball(-0.5 + i * 0.17, 1.98 + (i % 3) * 0.02, -0.36 + ((i * 3) % 5 - 2) * 0.06, 0.05, F.col(i % 3 ? 'oreGrey' : 'oreQuartz'), 'stone');
    F.decal(0.4, 1.55, -0.038, 0.5, 0.32, 0, 'xanadu_mill_bin_mark', function (g, W, H) {
      g.fillStyle = F.css(F.col('timberMine')); g.fillRect(0, 0, W, H);
      const ch = F.css(F.col('chalk'));
      xwWheel8(g, H * 0.32, H * 0.36, H * 0.2, ch, 2);
      xwAksara(g, H * 0.66, H * 0.1, H * 0.5, 51, ch); xwAksara(g, H * 1.16, H * 0.1, H * 0.5, 52, ch);
      g.strokeStyle = ch; g.lineWidth = 2;
      for (let s = 0; s < 7; s++) { g.beginPath(); g.moveTo(W * 0.1 + s * W * 0.06, H * 0.7); g.lineTo(W * 0.1 + s * W * 0.06, H * 0.92); g.stroke(); }
    }, 'wood');
    /* the gate, the chute and the bucket */
    for (const x of [-0.19, 0.19]) F.box(x, 0.92, -0.04, 0.03, 0.55, 0.03, 0, ir, 'metal');
    F.box(0, 1.08, -0.025, 0.36, 0.32, 0.02, 0, ir, 'metal');
    xwArc(F, 0, 1.37, -0.01, 0.04, 0.007, 0, Math.PI, XW_X, XW_Y, ir, 'metal', 8, 4);
    F.beam(0, 0.95, -0.02, 0, 0.52, 0.6, 0.38, 0.03, dk, 'wood');
    for (const s of [-1, 1]) F.beam(s * 0.19, 1.03, -0.02, s * 0.19, 0.6, 0.6, 0.03, 0.14, wd, 'wood');
    for (const s of [-1, 1]) F.box(s * 0.18, 0, 0.56, 0.05, 0.53, 0.05, 0, dk, 'wood');
    for (let i = 0; i < 4; i++) F.ball(-0.08 + i * 0.05, 0.85 - i * 0.09, 0.08 + i * 0.12, 0.035, F.col('oreGrey'), 'stone');
    F.lathe(0, 0, 0.5, [[0.11, 0], [0.13, 0.04], [0.15, 0.34], [0.155, 0.36]], 0, F.col('yakHide'), 'hide', { nu: 14, double: true });
    xwArc(F, 0, 0.36, 0.5, 0.155, 0.007, 0, Math.PI, XW_X, XW_Y, ir, 'metal', 12, 4);
    F.rod(0.55, 0, 0.2, 0.6, 1.05, -0.04, 0.014, F.col('timberRoseLight'), 'wood');
    F.beam(0.55, 0.0, 0.2, 0.56, 0.25, 0.16, 0.2, 0.02, ir, 'metal');
  }
});

FURN({
  key: 'xanadu_mill_screen_rack', name: 'Kold-Lod mill: rack of spare punched-iron battery screens', culture: 'xanadu', tier: 'common',
  type: 'rack', role: 'rack', setting: 'indoor', job: 'mining',
  rooms: ['mill_floor', 'store', 'workshop', 'smithy'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'metal'], w: 1.5, d: 0.45, h: 1.6, variants: 1,
  build: function (F) {
    /* a two-tier rack of shod posts, its slotted sills holding the spare screens for the battery's mortar on edge (punched
       iron in iron frames), a top board with the punch, the hammer and a spare stamp shoe, a coil of binding wire on a peg */
    const wd = F.col('timberMine'), dk = F.col('timberMineDark'), ir = F.col('iron');
    for (const x of [-0.72, 0.72]) for (const z of [-0.19, 0.16]) xauLeg(F, x, z, 1.42, 0.05, dk, ir, false);
    for (const y of [0.5, 1.2]) F.box(0, y, -0.21, 1.44, 0.06, 0.03, 0, dk, 'wood');
    F.box(0, 0.05, -0.02, 1.44, 0.05, 0.36, 0, wd, 'wood');
    F.box(0, 0.75, -0.02, 1.44, 0.04, 0.36, 0, wd, 'wood');
    F.box(0, 1.42, -0.02, 1.5, 0.04, 0.38, 0, dk, 'wood');
    const screen = function (x, y, z, w, h) {
      F.box(x, y, z, w, 0.03, 0.02, 0, ir, 'metal');
      F.box(x, y + h - 0.03, z, w, 0.03, 0.02, 0, ir, 'metal');
      for (const s of [-1, 1]) F.box(x + s * (w / 2 - 0.015), y, z, 0.03, h, 0.02, 0, ir, 'metal');
      F.decal(x, y + 0.03, z, w - 0.06, h - 0.06, 0, 'xanadu_mill_battery_screen', function (g, W, H) {
        g.fillStyle = F.css(F.shade(F.col('iron'), 0.12)); g.fillRect(0, 0, W, H);
        g.fillStyle = F.css(F.col('soot'));
        for (let j = 0; j < H / 5; j++) for (let i = 0; i < W / 5; i++) { g.beginPath(); g.arc(2.5 + i * 5 + (j % 2) * 2.5, 2.5 + j * 5, 1.3, 0, Math.PI * 2); g.fill(); }
      }, 'metal');
    };
    for (let i = 0; i < 4; i++) {
      F.box(0, 0.1, -0.15 + i * 0.07 - 0.02, 1.3, 0.03, 0.015, 0, dk, 'wood');
      screen(((i % 2) * 2 - 1) * 0.02, 0.1, -0.15 + i * 0.07, 1.3, 0.55);
    }
    for (let i = 0; i < 3; i++) screen(-0.04 + i * 0.03, 0.79, -0.15 + i * 0.07, 1.2, 0.5);
    /* the top's tools and the wire */
    F.rod(-0.5, 1.48, 0.0, -0.3, 1.48, 0.04, 0.012, ir, 'metal');
    F.rod(-0.2, 1.48, 0.06, 0.1, 1.48, 0.02, 0.012, F.col('timberRoseLight'), 'wood');
    F.box(-0.23, 1.46, 0.065, 0.05, 0.05, 0.1, 0, ir, 'metal');
    F.lathe(0.42, 1.46, 0.0, [[0.09, 0], [0.09, 0.08], [0.05, 0.1], [0.04, 0.14]], 0, ir, 'metal', { nu: 14 });
    F.rod(0.69, 1.0, 0.16, 0.69, 1.0, 0.22, 0.008, dk, 'wood');
    for (let k = 0; k < 3; k++) xwRing(F, 0.69, 0.93, 0.21 - k * 0.008, 0.07 - k * 0.004, 0.003, XW_X, XW_Y, ir, 'metal', 14, 4);
  }
});

FURN({
  key: 'xanadu_mill_sample_shelf', name: 'Kold-Lod mill: shelf of sealed sample bags under lead tags', culture: 'xanadu', tier: 'common',
  type: 'shelf', role: 'shelf', setting: 'indoor', job: 'mining',
  rooms: ['mill_floor', 'mine_tally_house', 'store', 'counting_house'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'metal', 'hide', 'rope', 'food', 'cloth'], w: 1.2, d: 0.4, h: 1.8, variants: 1,
  build: function (F) {
    /* four shelves on shod uprights; on three of them the day's samples of pulp and concentrate, each a leather poke tied,
       its knot under red wax and a lead tag on a thong; a label board under each shelf with the batteries' days in aksara;
       on top the sample ledger, the seal and its wax */
    const wd = F.col('timberMine'), dk = F.col('timberMineDark'), ir = F.col('iron');
    for (const x of [-0.57, 0.57]) for (const z of [-0.17, 0.15]) xauLeg(F, x, z, 1.78, 0.05, dk, ir, false);
    F.box(0, 0.6, -0.185, 1.1, 1.2, 0.03, 0, wd, 'wood');
    const lc = [F.col('leatherTan'), F.col('yakHide'), F.col('woolDun')];
    [0.1, 0.55, 1.0, 1.45].forEach(function (y, r) {
      F.box(0, y, -0.01, 1.18, 0.03, 0.38, 0, wd, 'wood');
      if (r < 3) {
        for (let i = 0; i < 5; i++) xauSampleBag(F, -0.42 + i * 0.21, y + 0.03, -0.06 + (i % 2) * 0.05, 0.95 + ((i + r) % 3) * 0.12, lc[(i + r) % 3]);
        F.box(0, y - 0.07, 0.175, 1.1, 0.06, 0.02, 0, dk, 'wood');
        xauScript(F, 0, y - 0.065, 0.1865, 1.0, 0.05, 0, 'xanadu_mill_sample_label' + r, F.col('timberMineDark'), F.col('chalk'), 10, 60 + r * 10, 'wood', false);
      }
    });
    F.box(-0.2, 1.48, -0.04, 0.3, 0.04, 0.22, 0, F.col('clothMaroon'), 'cloth');
    F.box(-0.2, 1.52, -0.04, 0.28, 0.02, 0.2, 0, F.col('paper'), 'cloth');
    F.lathe(0.2, 1.48, -0.04, [[0.02, 0], [0.025, 0.05], [0.012, 0.06], [0.015, 0.1]], 0, F.col('bronzeOld'), 'metal', { nu: 10 });
    F.box(0.36, 1.48, -0.04, 0.08, 0.03, 0.05, 0, F.col('wax'), 'food');
  }
});

/* ---------------------------------------------------------------- the Golden Tears' placer camp: the gold room (4.3) */
FURN({
  key: 'xanadu_tears_gold_room_chest', name: 'Golden Tears gold-room strongchest: three locks for three keyholders, the clean-up balance above', culture: 'xanadu', tier: 'common',
  type: 'storage', role: 'strongbox', setting: 'indoor', job: 'trading',
  rooms: ['tears_gold_room', 'treasury', 'counting_house', 'strongroom'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'lacquer', 'metal', 'gold', 'rope'], w: 1.2, d: 0.75, h: 1.9, variants: 1,
  build: function (F) {
    /* an iron-banded chest on skids against the tent's back pole, four straps, three hasps and three padlocks (the captain's,
       the house's and the Sultan's man's), the house's plaque of three tears under the wheel; a shod pole behind it carrying a
       gallows arm and the small hanging balance for the day's clean-up */
    const wd = F.col('timberRoseDark'), ir = F.col('iron'), br = F.col('brass'), gd = F.col('gold'), lac = F.col('lacquerRed');
    for (const x of [-0.4, 0.4]) F.box(x, 0, -0.08, 0.1, 0.06, 0.58, 0, F.col('timberMineDark'), 'wood');
    xauChest(F, 0, 0.06, -0.08, 1.0, 0.62, 0.58, wd, 'wood', ir, 4);
    for (const x of [-0.24, 0, 0.24]) xauPadlock(F, x, 0.42, 0.22, 1.1, ir);
    F.box(0, 0.1, 0.215, 0.2, 0.17, 0.02, 0, lac, 'lacquer');
    F.decal(0, 0.11, 0.2265, 0.18, 0.15, 0, 'xanadu_tears_gold_room_plaque', function (g, W, H) {
      g.fillStyle = F.css(lac); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(gd); g.lineWidth = 2; g.strokeRect(3, 3, W - 6, H - 6);
      xwWheel8(g, W * 0.5, H * 0.32, H * 0.18, F.css(gd), 1.8);
      for (let k = 0; k < 3; k++) xgTear(g, W * (0.3 + k * 0.2), H * 0.78, H * 0.09, F.css(gd));
    }, 'lacquer');
    for (const s of [-1, 1]) xwArc(F, s * 0.51, 0.44, -0.08, 0.06, 0.009, 0, Math.PI, XW_Z, XW_Y, ir, 'metal', 10, 4);
    /* the pole, the arm and the balance */
    xauLeg(F, 0.54, -0.33, 1.86, 0.07, F.col('timberMineDark'), ir, false);
    F.beam(0.54, 1.78, -0.33, -0.08, 1.78, -0.12, 0.05, 0.05, F.col('timberRoseDark'), 'wood');
    F.beam(0.54, 1.5, -0.33, 0.3, 1.77, -0.25, 0.04, 0.04, F.col('timberRoseDark'), 'wood');
    F.rod(-0.06, 1.76, -0.12, -0.06, 1.64, -0.12, 0.003, F.col('sinewTan'), 'rope');
    xauBalance(F, -0.06, 1.64, -0.12, 0.17, 0.22, 0.075, br, 'metal', br, 'metal');
  }
});

FURN({
  key: 'xanadu_tears_claim_post_bundle', name: 'Golden Tears bundle of claim stakes under the house\'s tear badge', culture: 'xanadu', tier: 'common',
  type: 'stack', role: 'stakes', setting: 'both',
  rooms: ['tears_gold_room', 'store', 'yard'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['timber', 'lacquer', 'gold', 'rope'], w: 1.5, d: 0.55, h: 0.5, variants: 1,
  build: function (F) {
    /* squared stakes sharpened at one end, their heads painted the house's red with a gilt tear nailed on, laid in a crib of
       five, four and three on two dunnage blocks and lashed twice; the mallet that drives them lies on top */
    const wd = F.col('timberMine'), lac = F.col('lacquerRed'), gd = F.col('gold'), r = 0.033;
    for (const x of [-0.45, 0.45]) F.box(x, 0, 0, 0.09, 0.08, 0.5, 0, F.col('timberMineDark'), 'wood');
    const rows = [5, 4, 3];
    let top = 0;
    rows.forEach(function (n, k) {
      const y = 0.08 + r + k * r * 1.75;
      for (let i = 0; i < n; i++) {
        const z = (i - (n - 1) / 2) * r * 2.02, x0 = -0.66 + ((i + k) % 3) * 0.02;
        F.tube([[x0, y, z], [0.5, y, z], [0.6, y, z], [0.68, y, z]], function (t, j) { return j < 2 ? r : j === 2 ? r * 0.5 : 0.004; }, F.shade(wd, ((i * 3 + k) % 4) * 0.03), 'wood', { seg: 4 });
        F.tube([[x0 - 0.002, y, z], [x0 + 0.1, y, z]], r * 1.04, lac, 'lacquer', { seg: 4 });
        if (k === 2) F.ell(x0 + 0.05, y + r * 1.02, z, 0.018, 0.006, 0.024, 0, gd, 'gold');
      }
      top = y + r;
    });
    for (const x of [-0.25, 0.28]) {
      const pts = [];
      for (let i = 0; i <= 16; i++) { const a = i / 16 * F.TAU; pts.push([x, 0.08 + 0.13 + Math.sin(a) * 0.135, Math.cos(a) * 0.2]); }
      F.tube(pts, 0.008, F.col('sinewTan'), 'rope', { seg: 5 });
    }
    F.rod(-0.3, top + 0.03, 0.05, 0.15, top + 0.03, 0.0, 0.016, F.col('timberRoseLight'), 'wood');
    F.rod(0.15, top + 0.03, -0.07, 0.15, top + 0.03, 0.07, 0.05, F.col('timberMineDark'), 'wood');
  }
});

FURN({
  key: 'xanadu_tears_camp_weigh_stand', name: 'Golden Tears folding weigh stand for the daily clean-up', culture: 'xanadu', tier: 'common',
  type: 'table', role: 'weigh_stand', setting: 'both', job: 'trading',
  rooms: ['tears_gold_room', 'counting_house', 'yard'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'metal', 'hide', 'gold', 'lacquer', 'stone', 'rope'], w: 0.9, d: 0.6, h: 1.5, variants: 1,
  build: function (F) {
    /* crossed rosewood legs pinned at their middle, a rimmed tray with a leather top on brass hinges, its folding post at the
       back carrying the clean-up balance; on the tray the house's box of teardrop weights, the iron pan with the day's black
       sand and its gold, a horn spoon */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), br = F.col('brass'), gd = F.col('gold');
    for (const x of [-0.36, 0.36]) {
      F.beam(x, 0, -0.24, x, 0.77, 0.21, 0.04, 0.05, dk, 'wood');
      F.beam(x, 0, 0.21, x, 0.77, -0.24, 0.04, 0.05, dk, 'wood');
      F.rod(x - 0.03, 0.385, -0.015, x + 0.03, 0.385, -0.015, 0.012, br, 'metal');
    }
    for (const z of [-0.24, 0.21]) F.rod(-0.36, 0.03, z, 0.36, 0.03, z, 0.014, dk, 'wood');
    F.box(0, 0.77, 0, 0.86, 0.03, 0.56, 0, wd, 'wood');
    for (const s of [-1, 1]) { F.box(0, 0.8, s * 0.27, 0.86, 0.03, 0.02, 0, dk, 'wood'); F.box(s * 0.42, 0.8, 0, 0.02, 0.03, 0.52, 0, dk, 'wood'); }
    F.box(0, 0.8, 0, 0.8, 0.02, 0.5, 0, F.col('leatherTan'), 'hide');
    for (const x of [-0.12, 0.12]) F.box(x, 0.78, 0.0, 0.06, 0.02, 0.56, 0, br, 'metal');
    F.box(0, 0.82, -0.24, 0.05, 0.62, 0.04, 0, dk, 'wood');
    F.beam(0, 0.82, -0.12, 0, 1.0, -0.22, 0.03, 0.02, dk, 'wood');
    F.lathe(0, 1.44, -0.24, [[0.02, 0], [0.026, 0.02], [0.0, 0.04]], 0, br, 'metal', { nu: 10 });
    F.rod(0, 1.42, -0.24, 0, 1.42, -0.16, 0.005, br, 'metal');
    xauBalance(F, 0, 1.42, -0.15, 0.2, 0.37, 0.07, br, 'metal', br, 'metal');
    /* the weights' box, the pan, the spoon */
    F.box(0.25, 0.82, 0.12, 0.2, 0.07, 0.14, 0, F.col('lacquerRed'), 'lacquer');
    F.decal(0.25, 0.825, 0.191, 0.18, 0.06, 0, 'xanadu_tears_weights_box', function (g, W, H) {
      g.fillStyle = F.css(F.col('lacquerRed')); g.fillRect(0, 0, W, H);
      for (let k = 0; k < 3; k++) xgTear(g, W * (0.25 + k * 0.25), H * 0.62, H * 0.18, F.css(gd));
    }, 'lacquer');
    for (let i = 0; i < 3; i++) F.lathe(0.19 + i * 0.06, 0.89, 0.1, [[0, 0], [0.015, 0.008], [0.018, 0.02], [0.0, 0.045]], 0, gd, 'gold', { nu: 10 });
    F.lathe(-0.18, 0.82, 0.08, [[0.06, 0], [0.14, 0.04], [0.17, 0.06]], 0, F.col('iron'), 'metal', { nu: 18, double: true });
    F.lathe(-0.18, 0.825, 0.08, [[0.0, 0], [0.1, 0.028]], 0, F.col('soot'), 'stone', { nu: 16 });
    for (let i = 0; i < 7; i++) F.ball(-0.18 + Math.cos(i) * 0.04 * (1 + i % 2), 0.855, 0.08 + Math.sin(i) * 0.04, 0.005, gd, 'gold');
    F.tube([[-0.02, 0.83, 0.2], [0.06, 0.835, 0.17], [0.12, 0.84, 0.16]], function (t) { return 0.014 + 0.012 * t; }, F.col('hornDark'), 'hide', { seg: 6 });
  }
});

/* ---------------------------------------------------------------- Strongwall's assay court and strongroom (5.3) */
FURN({
  key: 'xanadu_assay_cupel_mould_bench', name: 'Strongwall assay court: bench where cupels are pressed from bone ash', culture: 'xanadu', tier: 'common',
  type: 'workstation', role: 'cupel_bench', setting: 'indoor', job: 'alchemy',
  rooms: ['assay_furnace_hall', 'assay', 'workshop'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'metal', 'plaster', 'ceramic', 'stone', 'lacquer'], w: 1.8, d: 0.75, h: 1.6, variants: 1,
  build: function (F) {
    /* a rosewood bench with a back board and two drying boards on iron brackets, rows of fresh cupels on them; on the bench the
       tray of sifted bone ash, the bowl where it is wetted, the iron cupel mould with its plunger and the mallet that strikes
       it, a sieve; the court's plaque in aksara over it */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), ir = F.col('iron'), ash = F.col('boneAsh');
    F.box(0, 0.8, -0.36, 1.76, 0.77, 0.03, 0, dk, 'wood');
    for (const x of [-0.82, 0.82]) for (const z of [-0.3, 0.2]) F.box(x, 0, z, 0.07, 0.78, 0.07, 0, dk, 'wood');
    for (const z of [-0.3, 0.2]) F.box(0, 0.12, z, 1.58, 0.05, 0.04, 0, dk, 'wood');
    F.box(0, 0.12, -0.05, 1.58, 0.03, 0.44, 0, wd, 'wood');
    F.box(0, 0.78, -0.05, 1.8, 0.06, 0.62, 0, wd, 'wood');
    for (const y of [1.08, 1.33]) {
      F.box(0, y, -0.28, 1.6, 0.025, 0.14, 0, F.col('timberRoseLight'), 'wood');
      for (const x of [-0.7, 0.7]) F.beam(x, y - 0.12, -0.345, x, y, -0.23, 0.02, 0.02, ir, 'metal');
      for (let i = 0; i < 12; i++) F.lathe(-0.66 + i * 0.12, y + 0.025, -0.28, [[0.018, 0], [0.024, 0.018], [0.014, 0.022]], 0, ash, 'plaster', { nu: 10 });
    }
    F.box(0, 1.46, -0.335, 0.5, 0.1, 0.02, 0, F.col('lacquerRed'), 'lacquer');
    xauScript(F, 0, 1.465, -0.3235, 0.46, 0.09, 0, 'xanadu_assay_court_plaque', F.col('lacquerRed'), F.col('clothGoldBand'), 5, 71, 'lacquer', true);
    /* the ash tray, the bowl, the mould, the sieve */
    F.box(-0.45, 0.84, 0.0, 0.5, 0.02, 0.34, 0, wd, 'wood');
    for (const s of [-1, 1]) { F.box(-0.45, 0.84, s * 0.16, 0.5, 0.05, 0.02, 0, dk, 'wood'); F.box(-0.45 + s * 0.24, 0.84, 0, 0.02, 0.05, 0.34, 0, dk, 'wood'); }
    F.lathe(-0.45, 0.86, 0, [[0.21, 0], [0.12, 0.05], [0.0, 0.06]], 0, ash, 'plaster', { nu: 16, lobes: { n: 3, amp: 0.25 } });
    F.lathe(0.0, 0.84, 0.05, [[0.04, 0], [0.1, 0.04], [0.12, 0.09], [0.125, 0.1]], 0, F.col('clayCeladon'), 'ceramic', { nu: 16, double: true });
    F.lathe(0.0, 0.88, 0.05, [[0.0, 0], [0.1, 0.03]], 0, F.shade(ash, -0.08), 'plaster', { nu: 14 });
    F.lathe(0.4, 0.84, 0.0, [[0.07, 0], [0.07, 0.07], [0.06, 0.08]], 0, ir, 'metal', { nu: 14 });
    F.rod(0.4, 0.92, 0.0, 0.4, 1.02, 0.0, 0.025, ir, 'metal');
    F.lathe(0.4, 1.02, 0.0, [[0.03, 0], [0.035, 0.02], [0.0, 0.03]], 0, F.shade(ir, 0.1), 'metal', { nu: 12 });
    F.rod(0.55, 0.87, 0.12, 0.75, 0.87, 0.2, 0.014, F.col('timberRoseLight'), 'wood');
    F.rod(0.52, 0.87, 0.06, 0.56, 0.87, 0.18, 0.04, dk, 'wood');
    for (let i = 0; i < 6; i++) F.lathe(0.22 + (i % 3) * 0.06, 0.84, -0.18 + Math.floor(i / 3) * 0.06, [[0.018, 0], [0.024, 0.018], [0.014, 0.022]], 0, ash, 'plaster', { nu: 10 });
    xwRing(F, -0.72, 0.86, 0.2, 0.09, 0.012, XW_X, XW_Z, dk, 'wood', 16, 5);
  }
});

/* a lidded bin of the assay court: a plank box w x hb x d with its lid stood open against the wall, filled */
function xauLidBin(F, w, hb, d, wood, fam, fill, fillFam, key, seed) {
  const ir = F.col('iron'), zc = 0.03, zb = zc - d / 2 + 0.01;
  F.box(0, 0, zc, w, 0.06, d - 0.04, 0, F.shade(wood, -0.1), fam);
  for (const s of [-1, 1]) { F.box(0, 0.06, zc + s * (d / 2 - 0.04), w, hb - 0.06, 0.04, 0, wood, fam); F.box(s * (w / 2 - 0.02), 0.06, zc, 0.04, hb - 0.06, d - 0.12, 0, wood, fam); }
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.box(sx * (w / 2 - 0.012), 0.04, zc + sz * (d / 2 - 0.035), 0.04, hb - 0.02, 0.05, 0, ir, 'metal');
  F.box(0, hb * 0.45, zc + d / 2 - 0.02, w + 0.01, 0.05, 0.02, 0, ir, 'metal');
  F.box(0, hb - 0.16, zc, w - 0.08, 0.08, d - 0.12, 0, fill, fillFam);
  F.lathe(0, hb - 0.08, zc, [[Math.min(w, d) * 0.42, 0], [Math.min(w, d) * 0.25, 0.06], [0, 0.09]], 0, fill, fillFam, { nu: 14, lobes: { n: 2, amp: 0.2 } });
  F.beam(0, hb + 0.01, zb, 0, hb + 0.01 + d - 0.06, zb - 0.05, w, 0.03, F.shade(wood, 0.05), fam);
  for (const s of [-1, 1]) F.box(s * w * 0.3, hb - 0.03, zb - 0.005, 0.06, 0.08, 0.02, 0, ir, 'metal');
  xauScript(F, 0, hb * 0.55, zc + d / 2 + 0.002, w * 0.6, 0.16, 0, key, wood, F.col('soot'), 3, seed, fam, true);
  F.lathe(w * 0.22, hb - 0.05, zc + 0.04, [[0.0, 0], [0.05, 0.01], [0.06, 0.04]], 0, F.col('copperWarm'), 'metal', { nu: 12, double: true });
  F.rod(w * 0.22 + 0.05, hb - 0.01, zc + 0.04, w * 0.22 + 0.2, hb + 0.06, zc + 0.08, 0.01, F.col('timberRoseLight'), 'wood');
}

FURN({
  key: 'xanadu_assay_bone_ash_bin', name: 'Strongwall assay court: lidded bin of sifted bone ash', culture: 'xanadu', tier: 'common',
  type: 'storage', role: 'ash_bin', setting: 'indoor',
  rooms: ['assay_furnace_hall', 'assay', 'workshop', 'store'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'plaster', 'metal', 'stone'], w: 0.8, d: 0.6, h: 1.2, variants: 1,
  build: function (F) {
    /* a lime-washed plank bin, iron at its corners, its lid stood open against the wall, full of white bone ash (calves'
       bones burnt and ground for the cupels), the copper scoop in it, the wheel and its name stencilled on the front */
    xauLidBin(F, 0.78, 0.62, 0.56, F.col('limeWhite'), 'plaster', F.col('boneAsh'), 'plaster', 'xanadu_assay_bone_ash_mark', 81);
  }
});

FURN({
  key: 'xanadu_assay_charcoal_bin', name: 'Strongwall assay court: lidded bin of charcoal for the furnaces', culture: 'xanadu', tier: 'common',
  type: 'storage', role: 'fuel_bin', setting: 'indoor',
  rooms: ['assay_furnace_hall', 'assay', 'workshop', 'store', 'smithy'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'metal', 'stone'], w: 1.0, d: 0.7, h: 1.4, variants: 1,
  build: function (F) {
    /* a larger bin of dark planks, iron-strapped, its lid open against the wall, heaped with charcoal brought up with the
       powder; a few lumps on the rim, the scoop */
    xauLidBin(F, 0.98, 0.72, 0.66, F.col('timberRoseDark'), 'wood', F.col('charcoal'), 'stone', 'xanadu_assay_charcoal_mark', 84);
    for (let i = 0; i < 8; i++) F.ball(-0.35 + i * 0.1, 0.74 + (i % 3) * 0.015, 0.03 + ((i * 5) % 7 - 3) * 0.05, 0.035, F.shade(F.col('charcoal'), (i % 3) * 0.04), 'stone');
  }
});

FURN({
  key: 'xanadu_assay_crucible_shelf', name: 'Strongwall assay court: stepped shelf of crucibles graded by size', culture: 'xanadu', tier: 'common',
  type: 'shelf', role: 'shelf', setting: 'indoor',
  rooms: ['assay_furnace_hall', 'assay', 'workshop', 'store'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'terracotta', 'metal', 'stone'], w: 1.3, d: 0.45, h: 1.65, variants: 1,
  build: function (F) {
    /* a back board and four shelves stepping back as they rise, on stepped side cheeks; three-cornered clay crucibles graded
       from the great melting pot to the smallest assay pot, a size mark in aksara on each shelf's edge; the crucible tongs
       on a peg at the side */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), cl = F.col('crucibleClay');
    F.box(0, 0, -0.21, 1.24, 1.62, 0.03, 0, dk, 'wood');
    const S = [[0.06, 0.42, 0.09, 0.2, 3], [0.5, 0.34, 0.065, 0.15, 4], [0.9, 0.27, 0.045, 0.11, 6], [1.28, 0.2, 0.03, 0.075, 8]];
    S.forEach(function (s, k) {
      const y = s[0], dd = s[1], zc = -0.195 + dd / 2;
      F.box(0, y, zc, 1.22, 0.03, dd, 0, wd, 'wood');
      for (const sx of [-1, 1]) F.box(sx * 0.63, k ? S[k - 1][0] : 0, zc, 0.04, y + 0.03 - (k ? S[k - 1][0] : 0), dd, 0, dk, 'wood');
      F.box(0, y - 0.04, zc + dd / 2 + 0.005, 1.18, 0.04, 0.02, 0, dk, 'wood');
      xauScript(F, -0.4, y - 0.035, zc + dd / 2 + 0.0165, 0.3, 0.03, 0, 'xanadu_assay_crucible_size' + k, F.col('timberRoseDark'), F.col('clothGoldBand'), 3, 90 + k * 3, 'wood', false);
      const n = s[4], r = s[2], h = s[3];
      for (let i = 0; i < n; i++) {
        const x = -0.52 + (i + 0.5) * 1.04 / n;
        F.lathe(x, y + 0.03, zc, [[r * 0.55, 0], [r * 0.7, h * 0.1], [r, h * 0.85], [r * 1.04, h]], i * 0.4, F.shade(cl, ((i + k) % 3) * 0.04 - 0.04), 'terracotta', { nu: 12, double: true, lobes: { n: 3, amp: 0.12 } });
      }
    });
    F.rod(0.6, 1.3, -0.19, 0.6, 1.3, -0.12, 0.008, dk, 'wood');
    for (const s of [-1, 1]) F.tube([[0.6, 1.3, -0.12], [0.6 + s * 0.02, 0.95, -0.12], [0.6 + s * 0.05, 0.85, -0.12], [0.6 + s * 0.03, 0.8, -0.12]], 0.008, F.col('iron'), 'metal', { seg: 6 });
  }
});

FURN({
  key: 'xanadu_assay_ingot_mould_rack', name: 'Strongwall assay court: iron rack of ingot moulds', culture: 'xanadu', tier: 'common',
  type: 'rack', role: 'rack', setting: 'indoor',
  rooms: ['assay_furnace_hall', 'assay', 'workshop', 'smithy', 'mint_workshop'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['metal', 'gold', 'timber', 'lacquer'], w: 1.4, d: 0.55, h: 1.3, variants: 1,
  build: function (F) {
    /* an iron rack of angle posts and bar shelves against the wall; three tiers of trough moulds, sooted black, one holding a
       bar just cast; the pouring ladle and a skimmer on hooks; the court's lacquer tag on its rail */
    const ir = F.col('iron');
    for (const x of [-0.68, 0.68]) for (const z of [-0.25, 0.22]) F.box(x, 0, z, 0.04, 1.28, 0.04, 0, ir, 'metal');
    for (const y of [0.1, 0.5, 0.9]) {
      for (const z of [-0.25, 0.22]) F.box(0, y, z, 1.36, 0.03, 0.03, 0, ir, 'metal');
      for (let i = 0; i < 7; i++) F.box(-0.6 + i * 0.2, y + 0.03, -0.015, 0.025, 0.015, 0.48, 0, ir, 'metal');
      for (let i = 0; i < 3; i++) xauMould(F, -0.44 + i * 0.44, y + 0.045, -0.02, 3, y > 0.8 && i === 1);
    }
    for (const y of [0.7, 1.26]) F.box(0, y, -0.26, 1.36, 0.03, 0.02, 0, ir, 'metal');
    F.box(0.4, 1.2, -0.245, 0.24, 0.06, 0.02, 0, F.col('lacquerRed'), 'lacquer');
    xauScript(F, 0.4, 1.205, -0.2335, 0.22, 0.05, 0, 'xanadu_assay_mould_tag', F.col('lacquerRed'), F.col('clothGoldBand'), 3, 97, 'lacquer', false);
    F.rod(-0.6, 1.2, -0.25, -0.6, 1.2, -0.18, 0.006, ir, 'metal');
    F.rod(-0.6, 1.2, -0.18, -0.6, 0.72, -0.18, 0.012, ir, 'metal');
    F.lathe(-0.6, 0.62, -0.18, [[0.0, 0], [0.05, 0.02], [0.06, 0.07], [0.058, 0.08]], 0, ir, 'metal', { nu: 12, double: true });
    F.rod(-0.45, 1.2, -0.25, -0.45, 1.2, -0.18, 0.006, ir, 'metal');
    F.rod(-0.45, 1.2, -0.18, -0.45, 0.8, -0.18, 0.008, ir, 'metal');
    F.lathe(-0.45, 0.77, -0.18, [[0.0, 0], [0.045, 0.01]], 0, ir, 'metal', { nu: 12, double: true });
  }
});

FURN({
  key: 'xanadu_assay_weighing_table', name: 'Strongwall weighing hall: the stone table, its balance and the tally boards behind', culture: 'xanadu', tier: 'common',
  type: 'workstation', role: 'weigh_table', job: 'trading', setting: 'indoor',
  rooms: ['assay_weighing_hall', 'counting_house', 'treasury'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['stone', 'metal', 'gold', 'lacquer', 'timber', 'cloth', 'food'], w: 1.95, d: 1.15, h: 2.0, variants: 1,
  build: function (F) {
    /* a granite slab on two moulded stone supports and a turned stone pier; the court's equal-arm balance in brass, the
       nested weights in their box, the morning's bars on a velvet pad, the ledger and the sealer's pot of red wax; behind it
       on two posts the lacquered tally boards, the court's columns of weights in aksara under the wheel */
    const gr = F.col('granite'), sl = F.col('stoneSlate'), br = F.col('brass'), gd = F.col('gold'), lac = F.col('lacquerRed'), dk = F.col('timberRoseDark');
    for (const x of [-0.89, 0.89]) F.box(x, 0, -0.545, 0.08, 1.98, 0.06, 0, dk, 'wood');
    F.box(0, 1.08, -0.56, 1.7, 0.86, 0.03, 0, lac, 'lacquer');
    F.box(0, 1.94, -0.55, 1.86, 0.06, 0.05, 0, dk, 'wood');
    F.decal(0, 1.1, -0.5435, 1.62, 0.82, 0, 'xanadu_assay_tally_boards', function (g, W, H) {
      g.fillStyle = F.css(lac); g.fillRect(0, 0, W, H);
      const ink = F.css(F.col('clothGoldBand'));
      g.strokeStyle = ink; g.lineWidth = 2; g.strokeRect(4, 4, W - 8, H - 8);
      xwWheel8(g, W / 2, H * 0.16, H * 0.1, ink, 2);
      for (let c = 0; c < 8; c++) {
        const cx = W * (0.03 + c * 0.115) + (c >= 4 ? W * 0.04 : 0);
        xwAksara(g, cx, H * 0.3, H * 0.09, c * 2 + 3, ink);
        for (let r = 0; r < 5; r++) {
          const y = H * (0.44 + r * 0.1);
          g.beginPath(); g.moveTo(cx, y + H * 0.07); g.lineTo(cx + W * 0.09, y + H * 0.07); g.stroke();
          for (let s = 0; s < 1 + ((c + r * 3) % 5); s++) { g.beginPath(); g.moveTo(cx + s * W * 0.012, y + H * 0.01); g.lineTo(cx + s * W * 0.012, y + H * 0.06); g.stroke(); }
        }
      }
    }, 'lacquer');
    for (const x of [-0.66, 0.66]) {
      F.box(x, 0, 0.02, 0.32, 0.08, 0.86, 0, sl, 'stone');
      F.box(x, 0.08, 0.02, 0.22, 0.6, 0.76, 0, sl, 'stone');
      F.box(x, 0.68, 0.02, 0.3, 0.1, 0.86, 0, sl, 'stone');
    }
    F.lathe(0, 0, 0.02, [[0.16, 0], [0.16, 0.06], [0.1, 0.1], [0.08, 0.4], [0.1, 0.66], [0.15, 0.72], [0.15, 0.78]], 0, sl, 'stone', { nu: 16 });
    F.box(0, 0.78, 0.02, 1.82, 0.08, 0.95, 0, gr, 'stone');
    /* the balance */
    F.box(0, 0.86, -0.25, 0.3, 0.04, 0.2, 0, dk, 'wood');
    F.lathe(0, 0.9, -0.25, [[0.04, 0], [0.018, 0.04], [0.016, 0.56], [0.03, 0.6]], 0, br, 'metal', { nu: 12 });
    xauBalance(F, 0, 1.5, -0.25, 0.32, 0.42, 0.1, gd, 'gold', br, 'metal');
    F.box(0.6, 0.86, -0.15, 0.36, 0.08, 0.24, 0, dk, 'wood');
    for (let i = 0; i < 6; i++) F.lathe(0.48 + (i % 3) * 0.12, 0.94, -0.2 + Math.floor(i / 3) * 0.1, [[0.0, 0], [0.04 - i * 0.004, 0.005], [0.038 - i * 0.004, 0.05 - i * 0.005], [0.0, 0.06 - i * 0.005]], 0, br, 'metal', { nu: 12 });
    F.box(-0.5, 0.86, 0.15, 0.4, 0.02, 0.3, 0, F.col('velvetBlue'), 'cloth');
    for (let i = 0; i < 6; i++) F.box(-0.61 + (i % 3) * 0.11, 0.88 + Math.floor(i / 3) * 0.022, 0.12 + (i % 2) * 0.03, 0.09, 0.02, 0.03, 0, gd, 'gold');
    F.box(0.25, 0.86, 0.22, 0.24, 0.02, 0.3, 0.08, F.col('paper'), 'cloth');
    F.box(0.49, 0.86, 0.22, 0.24, 0.02, 0.3, -0.08, F.col('paper'), 'cloth');
    F.lathe(-0.15, 0.86, 0.25, [[0.04, 0], [0.05, 0.04], [0.035, 0.07]], 0, br, 'metal', { nu: 12 });
    F.lathe(-0.15, 0.92, 0.25, [[0.0, 0], [0.034, 0.004]], 0, F.col('wax'), 'food', { nu: 10 });
  }
});

FURN({
  key: 'xanadu_strongroom_bullion_shelving', name: 'Strongwall strongroom: iron-strapped shelving for bar stacks and the Fifth\'s chests', culture: 'xanadu', tier: 'common',
  type: 'shelf', role: 'shelf', setting: 'indoor',
  rooms: ['strongroom', 'treasury', 'store'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'metal', 'gold', 'lacquer', 'cloth', 'food'], w: 2.0, d: 0.62, h: 2.0, variants: 1,
  build: function (F) {
    /* heavy rosewood uprights and shelves bound in iron, an iron grille at the back; on the two upper shelves the court's bars,
       1 kg each, stacked in crossed courses; on the floor shelf the two chests of the Fifth under the assay court's seals */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), ir = F.col('iron'), gd = F.col('gold');
    for (const x of [-0.95, 0, 0.95]) for (const z of [-0.27, 0.25]) F.box(x, 0, z, 0.08, 1.94, 0.08, 0, dk, 'wood');
    for (const y of [0.12, 0.75, 1.35]) {
      F.box(0, y, -0.01, 1.98, 0.05, 0.6, 0, wd, 'wood');
      F.box(0, y, 0.295, 1.98, 0.05, 0.015, 0, ir, 'metal');
    }
    F.box(0, 1.94, -0.01, 2.0, 0.06, 0.62, 0, dk, 'wood');
    for (const x of [-0.95, 0, 0.95]) F.box(x, 0, 0.297, 0.05, 1.98, 0.015, 0, ir, 'metal');
    for (let i = 0; i < 9; i++) F.rod(-0.9 + i * 0.225, 0.17, -0.3, -0.9 + i * 0.225, 1.94, -0.3, 0.008, ir, 'metal');
    for (const y of [0.45, 1.05, 1.65]) F.rod(-0.95, y, -0.3, 0.95, y, -0.3, 0.008, ir, 'metal');
    for (const x of [-0.95, 0, 0.95]) for (const y of [0.15, 0.78, 1.38]) F.ball(x, y + 0.01, 0.305, 0.012, ir, 'metal');
    for (const y of [0.8, 1.4]) for (const bx of [-0.62, -0.28, 0.3, 0.64]) {
      for (let c = 0; c < 3; c++) {
        const yy = y + c * 0.022;
        if (c % 2 === 0) { for (let i = 0; i < 6; i++) F.box(bx, yy, -0.1 + i * 0.034, 0.09, 0.02, 0.03, 0, F.shade(gd, ((i + c) % 3) * 0.03), 'gold'); }
        else { for (let i = 0; i < 3; i++) for (let j = 0; j < 2; j++) F.box(bx - 0.03 + i * 0.034, yy, -0.04 + j * 0.1, 0.03, 0.02, 0.09, 0, gd, 'gold'); }
      }
    }
    for (const x of [-0.47, 0.47]) {
      xauChest(F, x, 0.17, 0.0, 0.7, 0.42, 0.46, F.col('lacquerRed'), 'lacquer', ir, 3);
      F.beam(x, 0.59, 0.24, x, 0.3, 0.24, 0.04, 0.02, F.col('clothSaffron'), 'cloth');
      F.ball(x, 0.48, 0.255, 0.028, F.col('wax'), 'food');
      xauScript(F, x + 0.117, 0.3, 0.2315, 0.15, 0.08, 0, 'xanadu_strongroom_fifth_mark', F.col('lacquerRed'), F.col('clothGoldBand'), 2, 101, 'lacquer', true);
    }
  }
});

/* ---------------------------------------------------------------- Gihon: the Mint and the treasury (6.3) */
FURN({
  key: 'xanadu_mint_die_chest', name: 'Sultan\'s Mint: the locked die chest with its two keys', culture: 'xanadu', tier: 'court',
  type: 'storage', role: 'strongbox', setting: 'indoor',
  rooms: ['mint_workshop', 'strongroom', 'treasury', 'xa_assay'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['lacquer', 'gold', 'metal', 'timber'], w: 0.9, d: 0.62, h: 0.78, variants: 1,
  build: function (F) {
    /* a black lacquer chest on four gilt lotus feet, gilt corner mounts and straps, two padlocks (the mintmaster's and the
       assessor's), the wheel and the dies' names in gold on its front, ring handles at its ends */
    const lb = F.col('lacquerBlack'), gd = F.col('gold'), br = F.col('brass');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.lathe(sx * 0.36, 0, sz * 0.22, [[0.035, 0], [0.05, 0.03], [0.03, 0.06], [0.045, 0.08]], 0, gd, 'gold', { nu: 12, lobes: { n: 8, amp: 0.08 } });
    xauChest(F, 0, 0.08, 0, 0.84, 0.66, 0.54, lb, 'lacquer', gd, 4);
    F.box(0, 0.24, 0.275, 0.3, 0.2, 0.02, 0, F.col('lacquerRed'), 'lacquer');
    xauScript(F, 0, 0.25, 0.2865, 0.28, 0.18, 0, 'xanadu_mint_die_chest_face', F.col('lacquerRed'), gd, 2, 111, 'gold', true);
    for (const x of [-0.105, 0.105]) xauPadlock(F, x + (x < 0 ? -0.21 : 0.21), 0.5, 0.28, 1.2, br);
    for (const s of [-1, 1]) {
      F.box(s * 0.425, 0.4, 0, 0.02, 0.12, 0.12, 0, gd, 'gold');
      xwArc(F, s * 0.44, 0.44, 0, 0.055, 0.008, Math.PI, F.TAU, XW_Z, XW_Y, gd, 'gold', 10, 4);
    }
  }
});

FURN({
  key: 'xanadu_mint_pyx_cabinet', name: 'Sultan\'s Mint: the pyx cabinet, sealed until the trial', culture: 'xanadu', tier: 'court',
  type: 'storage', role: 'cabinet', setting: 'indoor',
  rooms: ['mint_workshop', 'assay_weighing_hall', 'treasury', 'counting_house'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['lacquer', 'gold', 'metal', 'cloth', 'food', 'timber'], w: 1.0, d: 0.5, h: 1.95, variants: 1,
  build: function (F) {
    /* a red lacquer cabinet on cabriole feet, a gilt cornice and the wheel crest; its two jali doors shut, the sealed pyx
       boxes in rows behind them on three shelves, a saffron tape across both doors under the assessors' wax */
    const lac = F.col('lacquerRed'), lb = F.col('lacquerBlack'), gd = F.col('gold'), br = F.col('brass');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) xwCabLeg(F, sx * 0.44, 0, sz * 0.2, 0.22, sx, sz, 0.035, lb, 'lacquer', gd, 'gold');
    F.box(0, 0.22, 0, 1.0, 0.06, 0.48, 0, lb, 'lacquer');
    F.box(0, 0.28, -0.22, 0.96, 1.42, 0.04, 0, lac, 'lacquer');
    for (const s of [-1, 1]) F.box(s * 0.48, 0.28, 0, 0.04, 1.42, 0.48, 0, lac, 'lacquer');
    F.box(0, 1.7, 0, 1.0, 0.06, 0.5, 0, lb, 'lacquer');
    F.box(0, 1.76, 0, 0.96, 0.05, 0.46, 0, gd, 'gold');
    F.box(0, 1.81, -0.2, 0.5, 0.12, 0.04, 0, lac, 'lacquer');
    xauScript(F, 0, 1.815, -0.1785, 0.46, 0.1, 0, 'xanadu_mint_pyx_crest', lac, gd, 4, 121, 'gold', true);
    [0.3, 0.76, 1.22].forEach(function (y, r) {
      F.box(0, y, -0.02, 0.92, 0.03, 0.4, 0, lb, 'lacquer');
      for (let i = 0; i < 4; i++) {
        const x = -0.33 + i * 0.22;
        F.lathe(x, y + 0.03, -0.04, [[0.06, 0], [0.06, 0.12], [0.064, 0.125], [0.064, 0.15], [0.0, 0.155]], 0, F.shade(br, (i + r) % 2 * 0.06), 'metal', { nu: 14 });
        F.ball(x, y + 0.11, 0.025, 0.014, F.col('wax'), 'food');
      }
    });
    for (const s of [-1, 1]) xwJaliPanel(F, s * 0.235, 0.29, 0.225, 0.45, 1.39, 0.03, 4, 9, lac, 'lacquer', gd, 'gold');
    F.box(0, 0.8, 0.245, 0.06, 0.6, 0.02, 0, F.col('clothSaffron'), 'cloth');
    F.ball(0, 1.1, 0.26, 0.03, F.col('wax'), 'food');
    for (const s of [-1, 1]) F.lathe(s * 0.04, 1.0, 0.25, [[0.012, 0], [0.012, 0.03]], 0, gd, 'gold', { nu: 8 });
  }
});

FURN({
  key: 'xanadu_mint_blank_sorting_table', name: 'Sultan\'s Mint: blank sorting table with the weighing board', culture: 'xanadu', tier: 'common',
  type: 'table', role: 'table', setting: 'indoor',
  rooms: ['mint_workshop', 'xa_assay', 'workshop'], anchor: 'floor', clearance: { front: 0.8, back: 0.6 },
  materials: ['timber', 'gold', 'metal', 'wicker', 'ceramic', 'cloth'], w: 1.8, d: 0.9, h: 1.2, variants: 1,
  build: function (F) {
    /* a rosewood table on turned legs: in the middle the weighing board with its three wells (light, true, heavy, marked in
       aksara on the card behind them) and the coin balance; heaps of fresh blanks and two trays; under the table at each end
       the baskets for the light and the heavy blanks, back to the melting pot */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), gd = F.col('gold'), br = F.col('brass');
    const coin = function (x, y, z) { F.lathe(x, y, z, [[0.0, 0], [0.011, 0], [0.011, 0.0018], [0.0, 0.0019]], 0, gd, 'gold', { nu: 10 }); };
    for (const sx of [-0.82, 0.82]) for (const sz of [-0.38, 0.38]) F.lathe(sx, 0, sz, [[0.03, 0], [0.04, 0.05], [0.026, 0.2], [0.036, 0.36], [0.026, 0.52], [0.034, 0.66], [0.034, 0.7]], 0, dk, 'wood', { nu: 12 });
    for (const s of [-1, 1]) { F.box(0, 0.62, s * 0.38, 1.6, 0.1, 0.03, 0, dk, 'wood'); F.box(s * 0.82, 0.62, 0, 0.03, 0.1, 0.7, 0, dk, 'wood'); }
    F.box(0, 0.72, 0, 1.8, 0.05, 0.9, 0, wd, 'wood');
    /* the weighing board */
    F.box(0, 0.77, 0.12, 0.62, 0.03, 0.3, 0, F.col('timberRoseLight'), 'wood');
    for (const x of [-0.2, 0, 0.2]) F.lathe(x, 0.8, 0.16, [[0.0, 0], [0.06, 0.004], [0.075, 0.02], [0.08, 0.024]], 0, F.col('clayCeladon'), 'ceramic', { nu: 16, double: true });
    for (let i = 0; i < 9; i++) coin(-0.2 + Math.floor(i / 3) * 0.2 + ((i % 3) - 1) * 0.022, 0.806 + (i % 2) * 0.002, 0.16 + ((i % 3) - 1) * 0.015);
    F.box(0, 0.8, -0.02, 0.6, 0.09, 0.02, 0, dk, 'wood');
    F.decal(0, 0.805, -0.0085, 0.58, 0.08, 0, 'xanadu_mint_weigh_card', function (g, W, H) {
      g.fillStyle = F.css(F.col('paper')); g.fillRect(0, 0, W, H);
      const ink = F.css(F.col('ink'));
      for (let k = 0; k < 3; k++) {
        const cx = W * (0.17 + k * 0.33);
        xwAksara(g, cx - H * 0.45, H * 0.1, H * 0.8, 130 + k, ink);
        g.strokeStyle = ink; g.lineWidth = 2; g.beginPath();
        const dir = k - 1;
        g.moveTo(cx + H * 0.5, H * 0.5 - dir * H * 0.3); g.lineTo(cx + H * 0.5, H * 0.5 + dir * H * 0.3);
        g.moveTo(cx + H * 0.35, H * 0.5 + dir * H * 0.15); g.lineTo(cx + H * 0.5, H * 0.5 + dir * H * 0.3); g.lineTo(cx + H * 0.65, H * 0.5 + dir * H * 0.15);
        if (!dir) { g.moveTo(cx + H * 0.3, H * 0.4); g.lineTo(cx + H * 0.7, H * 0.4); g.moveTo(cx + H * 0.3, H * 0.6); g.lineTo(cx + H * 0.7, H * 0.6); }
        g.stroke();
      }
    }, 'cloth');
    F.box(0.5, 0.77, -0.22, 0.24, 0.03, 0.16, 0, dk, 'wood');
    F.lathe(0.5, 0.8, -0.22, [[0.03, 0], [0.01, 0.03], [0.009, 0.3], [0.016, 0.32]], 0, br, 'metal', { nu: 10 });
    xauBalance(F, 0.5, 1.12, -0.22, 0.12, 0.2, 0.045, br, 'metal', br, 'metal');
    /* the heaps, the trays, the baskets */
    F.lathe(-0.55, 0.77, -0.18, [[0.16, 0], [0.11, 0.03], [0.04, 0.055], [0.0, 0.06]], 0, gd, 'gold', { nu: 16 });
    for (let i = 0; i < 8; i++) coin(-0.55 + Math.cos(i * 0.8) * 0.19, 0.771, -0.18 + Math.sin(i * 0.8) * 0.12);
    for (const x of [-0.6, 0.45]) {
      F.box(x, 0.77, 0.26, 0.36, 0.015, 0.22, 0, wd, 'wood');
      for (const s of [-1, 1]) { F.box(x, 0.77, 0.26 + s * 0.1, 0.36, 0.035, 0.02, 0, dk, 'wood'); F.box(x + s * 0.17, 0.77, 0.26, 0.02, 0.035, 0.22, 0, dk, 'wood'); }
      for (let i = 0; i < 10; i++) coin(x - 0.12 + (i % 5) * 0.06, 0.786, 0.21 + Math.floor(i / 5) * 0.08);
    }
    for (const x of [-0.55, 0.55]) {
      F.lathe(x, 0, 0.0, [[0.11, 0], [0.13, 0.03], [0.15, 0.24], [0.155, 0.26]], 0, F.col('tulReed'), 'wicker', { nu: 16, double: true });
      F.lathe(x, 0.15, 0.0, [[0.14, 0], [0.08, 0.03], [0.0, 0.04]], 0, gd, 'gold', { nu: 14 });
      F.box(x, 0.26, 0.15, 0.08, 0.05, 0.02, 0, F.col(x < 0 ? 'clothTurquoise' : 'clothMaroon'), 'cloth');
    }
  }
});

FURN({
  key: 'xanadu_treasury_coin_shelving', name: 'Gihon treasury: numbered shelving for the coin chests', culture: 'xanadu', tier: 'common',
  type: 'shelf', role: 'shelf', setting: 'indoor',
  rooms: ['strongroom', 'treasury', 'counting_house', 'store'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'metal', 'gold', 'stone'], w: 2.2, d: 0.62, h: 2.1, variants: 1,
  build: function (F) {
    /* three shelves of three bays in iron-bound rosewood on a stone sill, each bay's number on a brass plate under it; the
       coin chests in their places, one place empty with its wooden token standing in it */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), ir = F.col('iron'), br = F.col('brass');
    F.box(0, 0, 0, 2.2, 0.08, 0.62, 0, F.col('stoneSlate'), 'stone');
    F.box(0, 0.08, -0.29, 2.16, 1.96, 0.03, 0, dk, 'wood');
    for (const x of [-1.07, -0.36, 0.36, 1.07]) F.box(x, 0.08, 0, 0.06, 1.98, 0.58, 0, dk, 'wood');
    for (const x of [-1.07, 1.07]) F.box(x, 0.08, 0.29, 0.07, 1.98, 0.02, 0, ir, 'metal');
    F.box(0, 2.04, 0, 2.2, 0.06, 0.62, 0, dk, 'wood');
    let idx = 0;
    [0.08, 0.74, 1.4].forEach(function (y, r) {
      F.box(0, y, 0, 2.08, 0.05, 0.58, 0, wd, 'wood');
      F.box(0, y + 0.01, 0.29, 2.08, 0.03, 0.02, 0, ir, 'metal');
      for (let b = 0; b < 3; b++) {
        const x = (b - 1) * 0.715;
        idx++;
        F.box(x, y - 0.06, 0.29, 0.12, 0.06, 0.02, 0, br, 'metal');
        xauScript(F, x, y - 0.055, 0.3015, 0.1, 0.05, 0, 'xanadu_treasury_bay_no' + idx, br, F.col('soot'), 2, 140 + idx * 2, 'metal', false);
        if (idx === 5) {
          F.box(x, y + 0.05, 0.05, 0.12, 0.16, 0.03, 0, F.col('timberRoseLight'), 'wood');
          F.lathe(x, y + 0.21, 0.05, [[0.03, 0], [0.0, 0.03]], 0, F.col('timberRoseLight'), 'wood', { nu: 8 });
          continue;
        }
        xauCoinChest(F, x, y + 0.05, 0.02, 0.52, 0.36, 0.38, idx);
      }
    });
  }
});

/* ---------------------------------------------------------------- goldwork and gilding (7.3) */
FURN({
  key: 'xanadu_guild_goldbeaters_bench', name: 'Goldbeaters\' bench where the leaf is cut and booked', culture: 'xanadu', tier: 'common',
  type: 'workstation', role: 'workbench', setting: 'indoor',
  rooms: ['goldbeaters_shop', 'workshop', 'xa_prism_work', 'shop'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['timber', 'hide', 'gold', 'cloth', 'metal', 'lacquer'], w: 1.4, d: 0.75, h: 1.0, variants: 1,
  build: function (F) {
    /* a rosewood bench with a drawer, its apron carrying the guild's mark; on it the calfskin cushion inside its parchment
       draught screen, leaves of beaten gold lying on it, the cane cutting wagon, the books of finished leaf (red covers,
       tissue between), the packets of goldbeater's skin from the beating block, a knife and a pair of boxwood pincers */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), gd = F.col('gold'), vel = F.col('skinVellum');
    for (const sx of [-0.64, 0.64]) for (const sz of [-0.3, 0.3]) F.lathe(sx, 0, sz, [[0.03, 0], [0.036, 0.06], [0.024, 0.3], [0.03, 0.62], [0.03, 0.66]], 0, dk, 'wood', { nu: 12 });
    for (const s of [-1, 1]) F.box(0, 0.12, s * 0.3, 1.24, 0.04, 0.03, 0, dk, 'wood');
    F.box(0, 0.56, 0.3, 1.24, 0.1, 0.03, 0, dk, 'wood');
    F.box(0.3, 0.57, 0.317, 0.36, 0.08, 0.02, 0, wd, 'wood');
    F.ball(0.3, 0.61, 0.33, 0.012, F.col('brass'), 'metal');
    xauScript(F, -0.3, 0.575, 0.3175, 0.4, 0.07, 0, 'xanadu_goldbeaters_mark', F.col('timberRoseDark'), F.col('clothGoldBand'), 4, 151, 'wood', true);
    F.box(0, 0.66, 0, 1.4, 0.05, 0.72, 0, wd, 'wood');
    /* the cushion and its screen */
    F.box(-0.25, 0.71, 0.02, 0.4, 0.03, 0.28, 0, dk, 'wood');
    F.pillow(-0.25, 0.755, 0.02, 0.38, 0.03, 0.26, 0, F.col('leatherTan'), 'hide', { puff: 0.3 });
    F.box(-0.25, 0.74, -0.13, 0.42, 0.18, 0.02, 0, vel, 'hide');
    for (const s of [-1, 1]) F.box(-0.25 + s * 0.21, 0.74, -0.05, 0.02, 0.18, 0.16, 0, vel, 'hide');
    for (let i = 0; i < 3; i++) F.lathe(-0.33 + i * 0.09, 0.772, 0.02 + (i % 2) * 0.04, [[0.0, 0], [0.05, 0], [0.05, 0.0008], [0.0, 0.0009]], Math.PI / 4 + i * 0.1, gd, 'gold', { nu: 4 });
    F.box(-0.25, 0.775, 0.1, 0.14, 0.02, 0.05, 0, F.col('timberRoseLight'), 'wood');
    for (let k = 0; k < 4; k++) F.rod(-0.31 + k * 0.04, 0.785, 0.08, -0.31 + k * 0.04, 0.785, 0.12, 0.002, F.col('tulReed'), 'wood');
    F.rod(-0.32, 0.795, 0.1, -0.18, 0.795, 0.1, 0.008, F.col('timberRoseLight'), 'wood');
    /* the books of leaf */
    for (let k = 0; k < 6; k++) {
      const x = 0.12 + (k % 3) * 0.11, z = -0.12 + Math.floor(k / 3) * 0.13, n = 2 + (k % 3);
      for (let j = 0; j < n; j++) F.box(x, 0.71 + j * 0.022, z, 0.09, 0.02, 0.09, j * 0.05, j % 2 ? F.col('paper') : F.col('clothMaroon'), 'cloth');
    }
    /* the skins, the knife, the pincers */
    for (let j = 0; j < 3; j++) F.pillow(0.5, 0.72 + j * 0.03, 0.18, 0.12, 0.025, 0.12, j * 0.2, vel, 'hide', { puff: 0.4 });
    xwRing(F, 0.5, 0.765, 0.18, 0.07, 0.004, XW_X, XW_Z, F.col('clothMaroon'), 'cloth', 12, 4);
    F.rod(0.05, 0.72, 0.22, 0.17, 0.72, 0.24, 0.008, F.col('timberRoseLight'), 'wood');
    F.beam(0.17, 0.712, 0.24, 0.33, 0.712, 0.27, 0.02, 0.016, F.col('iron'), 'metal');
    for (const s of [-1, 1]) F.beam(0.08, 0.72, 0.03 + s * 0.006, 0.2, 0.72, 0.05 + s * 0.012, 0.01, 0.02, F.col('timberRoseLight'), 'wood');
  }
});

FURN({
  key: 'xanadu_guild_gold_thread_winding_frame', name: 'Gold thread winding frame for the drawloom\'s spools', culture: 'xanadu', tier: 'common',
  type: 'workstation', role: 'winding_frame', setting: 'indoor', job: 'weaving',
  rooms: ['goldbeaters_shop', 'workshop', 'shop'], anchor: 'floor', clearance: { front: 0.8, left: 0.4 },
  materials: ['timber', 'gold', 'cloth', 'metal', 'rope'], w: 1.5, d: 0.8, h: 1.35, variants: 1,
  build: function (F) {
    /* a trestle frame: at the left the creel, two bars of pins carrying the spools of drawn gold thread; in the middle the
       guide eye and the winding spindle with its whorl, a spool filling; at the right the hand wheel on its posts, a cord
       band round its rim to the whorl, its crank; the stool for the winder */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), gd = F.col('gold'), br = F.col('brass');
    const spool = function (x, y, z, axis, r) {
      if (axis === 'y') {
        F.lathe(x, y, z, [[0.006, 0], [r * 1.5, 0.0], [r * 1.5, 0.01], [r, 0.012], [r, 0.07], [r * 1.5, 0.072], [r * 1.5, 0.082], [0.006, 0.084]], 0, dk, 'wood', { nu: 12 });
        F.lathe(x, y + 0.013, z, [[r + 0.004, 0], [r + 0.008, 0.028], [r + 0.004, 0.056]], 0, gd, 'gold', { nu: 12 });
      } else {
        F.rod(x - 0.042, y, z, x + 0.042, y, z, r, dk, 'wood');
        for (const s of [-1, 1]) F.rod(x + s * 0.04, y, z, x + s * 0.044, y, z, r * 1.5, dk, 'wood');
        F.rod(x - 0.034, y, z, x + 0.034, y, z, r + 0.008, gd, 'gold');
      }
    };
    for (const x of [-0.65, 0.65]) F.box(x, 0, 0, 0.08, 0.06, 0.72, 0, dk, 'wood');
    F.box(0, 0.06, 0, 1.38, 0.06, 0.08, 0, dk, 'wood');
    /* the creel */
    for (const z of [-0.25, 0.25]) F.box(-0.5, 0.06, z, 0.06, 1.2, 0.06, 0, wd, 'wood');
    F.box(-0.5, 0.06, 0, 0.1, 0.06, 0.6, 0, dk, 'wood');
    for (const y of [0.62, 0.98]) {
      F.box(-0.5, y, 0, 0.08, 0.04, 0.56, 0, dk, 'wood');
      for (let i = 0; i < 4; i++) {
        const z = -0.18 + i * 0.12;
        F.rod(-0.5, y + 0.04, z, -0.5, y + 0.14, z, 0.004, br, 'metal');
        spool(-0.5, y + 0.045, z, 'y', 0.018);
        F.rod(-0.48, y + 0.09, z, 0.0, 0.93, 0.0, 0.0015, gd, 'gold');
      }
    }
    F.box(-0.5, 1.26, 0, 0.08, 0.05, 0.6, 0, dk, 'wood');
    /* the guide and the spindle */
    F.box(0.0, 0.12, -0.12, 0.06, 0.88, 0.06, 0, wd, 'wood');
    F.box(0.0, 0.12, 0.12, 0.06, 0.88, 0.06, 0, wd, 'wood');
    xwRing(F, 0.0, 1.05, -0.12, 0.015, 0.004, XW_X, XW_Y, br, 'metal', 10, 4);
    F.rod(0.0, 1.0, -0.12, 0.0, 1.05, -0.12, 0.005, br, 'metal');
    F.rod(0.0, 0.93, -0.2, 0.0, 0.93, 0.2, 0.006, F.col('iron'), 'metal');
    F.rod(0.0, 0.93, -0.16, 0.0, 0.93, -0.13, 0.03, dk, 'wood');
    spool(0.0, 0.93, 0.03, 'z', 0.02);
    /* the wheel */
    for (const z of [-0.1, 0.1]) F.box(0.45, 0.12, z, 0.06, 0.62, 0.05, 0, wd, 'wood');
    F.rod(0.45, 0.72, -0.14, 0.45, 0.72, 0.2, 0.012, F.col('iron'), 'metal');
    F.rod(0.45, 0.72, -0.03, 0.45, 0.72, 0.03, 0.05, dk, 'wood');
    xwRing(F, 0.45, 0.72, 0.0, 0.3, 0.018, XW_X, XW_Y, wd, 'wood', 28, 6);
    for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; F.rod(0.45 + Math.cos(a) * 0.05, 0.72 + Math.sin(a) * 0.05, 0, 0.45 + Math.cos(a) * 0.29, 0.72 + Math.sin(a) * 0.29, 0, 0.009, dk, 'wood'); }
    F.rod(0.45, 0.72, 0.2, 0.55, 0.72, 0.2, 0.012, F.col('iron'), 'metal');
    F.rod(0.55, 0.72, 0.2, 0.55, 0.72, 0.3, 0.016, wd, 'wood');
    F.rod(0.45, 1.02, 0.0, 0.0, 0.96, -0.145, 0.003, F.col('sinewTan'), 'rope');
    F.rod(0.45, 0.42, 0.0, 0.0, 0.9, -0.145, 0.003, F.col('sinewTan'), 'rope');
    /* the stool */
    F.lathe(0.2, 0, 0.3, [[0.1, 0], [0.07, 0.03], [0.05, 0.38], [0.11, 0.42], [0.1, 0.44]], 0, wd, 'wood', { nu: 12 });
    F.pillow(0.2, 0.455, 0.3, 0.2, 0.03, 0.2, 0, F.col('clothSaffron'), 'cloth', { puff: 0.4 });
  }
});

FURN({
  key: 'xanadu_guild_gilders_size_pot_stand', name: 'Gilders\' stand: size pots warm over a brazier, the brush rest', culture: 'xanadu', tier: 'common',
  type: 'workstation', role: 'size_stand', setting: 'indoor',
  rooms: ['goldbeaters_shop', 'workshop', 'shrine'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'metal', 'ceramic', 'emissive', 'stone', 'gold', 'hide', 'cloth', 'food', 'glass'], w: 0.6, d: 0.55, h: 1.05, variants: 1,
  build: function (F) {
    /* three bent rosewood legs to a top ring, a lower iron ring holding a small copper brazier of glowing charcoal; on the top
       tray the copper water bath with the pot of glue size in it, the pot of oil size (amber), a brush rest of two posts and
       a bar with the gilder's tips laid on it, a book of leaf */
    const wd = F.col('timberRose'), dk = F.col('timberRoseDark'), ir = F.col('iron'), cu = F.col('copperWarm');
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3 + Math.PI / 2, c = Math.cos(a), s = Math.sin(a);
      F.tube([[c * 0.25, 0, s * 0.23], [c * 0.22, 0.3, s * 0.2], [c * 0.19, 0.6, s * 0.17], [c * 0.2, 0.78, s * 0.18]], function (t) { return 0.022 - 0.006 * t; }, dk, 'wood', { seg: 8 });
      F.lathe(c * 0.25, 0, s * 0.23, [[0.026, 0], [0.024, 0.02]], 0, F.col('brass'), 'metal', { nu: 8 });
    }
    xwRing(F, 0, 0.3, 0, 0.21, 0.01, XW_X, XW_Z, ir, 'metal', 18, 5);
    F.lathe(0, 0.22, 0, [[0.04, 0], [0.15, 0.06], [0.18, 0.1], [0.185, 0.11]], 0, cu, 'metal', { nu: 16, double: true });
    F.lathe(0, 0.3, 0, [[0.15, 0], [0.1, 0.02], [0.0, 0.03]], 0, F.col('charcoal'), 'stone', { nu: 14 });
    for (let i = 0; i < 4; i++) F.ball(Math.cos(i * 1.6) * 0.06, 0.33, Math.sin(i * 1.6) * 0.06, 0.02, F.col('ember'), 'glow');
    F.lathe(0, 0.78, 0, [[0.0, 0], [0.22, 0.0], [0.23, 0.03], [0.22, 0.035]], 0, wd, 'wood', { nu: 20 });
    F.lathe(-0.08, 0.81, 0.02, [[0.08, 0], [0.1, 0.02], [0.1, 0.1], [0.105, 0.11]], 0, cu, 'metal', { nu: 16, double: true });
    F.lathe(-0.08, 0.83, 0.02, [[0.0, 0], [0.098, 0.06]], 0, F.col('water'), 'glass', { nu: 14 });
    F.lathe(-0.08, 0.83, 0.02, [[0.04, 0], [0.06, 0.05], [0.055, 0.12], [0.06, 0.13]], 0, F.col('clayCeladon'), 'ceramic', { nu: 14, double: true });
    F.lathe(-0.08, 0.93, 0.02, [[0.0, 0], [0.052, 0.004]], 0, F.col('tallow'), 'food', { nu: 12 });
    F.lathe(0.1, 0.81, -0.08, [[0.035, 0], [0.045, 0.04], [0.03, 0.08], [0.034, 0.09]], 0, F.col('crucibleClay'), 'ceramic', { nu: 12, double: true });
    F.lathe(0.1, 0.885, -0.08, [[0.0, 0], [0.03, 0.003]], 0, F.col('lacquerAmber'), 'food', { nu: 10 });
    for (const x of [0.04, 0.18]) F.rod(x, 0.81, 0.12, x, 0.9, 0.12, 0.007, dk, 'wood');
    F.rod(0.03, 0.9, 0.12, 0.19, 0.9, 0.12, 0.006, F.col('brass'), 'metal');
    for (let k = 0; k < 3; k++) {
      const z = 0.07 + k * 0.035;
      F.box(0.11, 0.905, z, 0.1, 0.02, 0.012, 0, F.col('paper'), 'cloth');
      F.beam(0.16, 0.915, z, 0.22, 0.915, z, 0.012, 0.03, F.col('hornGrey'), 'hide');
    }
    F.box(0.06, 0.81, -0.17, 0.1, 0.02, 0.08, 0.3, F.col('clothMaroon'), 'cloth');
    F.box(0.06, 0.83, -0.17, 0.09, 0.02, 0.07, 0.3, F.col('paper'), 'cloth');
  }
});

/* ======================================================================
   Xanadu Native Bath Suite (Wave C: bathtub, toilet, washbasin, bench)
   ====================================================================== */
FURN({
  key: 'xanadu_bath_copper_tub', name: 'Hammered copper lotus-rim bath tub on rosewood plinth',
  culture: 'xanadu', tier: 'court', type: 'vessel', role: 'bathtub', setting: 'indoor',
  rooms: ['bath'], anchor: 'floor', clearance: { front: 0.8, left: 0.4, right: 0.4 },
  materials: ['timber', 'lacquer', 'metal', 'glass', 'cloth'], w: 1.84, d: 0.96, h: 0.86, variants: 2,
  build: function (F) {
    const dk = F.col('timberRoseDark'), cu = F.col('copperWarm'), br = F.col('brass'), lac = F.col('lacquerRed');
    F.box(0, 0, 0, 1.84, 0.08, 0.96, 0, dk, 'wood');
    for (const sx of [-0.74, 0.74]) for (const sz of [-0.36, 0.36])
      F.lathe(sx, 0.08, sz, [[0, 0], [0.075, 0], [0.05, 0.04], [0.07, 0.08], [0, 0.08]], 0, br, 'metal', { nu: 12 });
    F.box(0, 0.16, 0, 1.72, 0.07, 0.86, 0, lac, 'lacquer');
    for (const sx of [-0.78, 0.78]) F.box(sx, 0.23, 0, 0.14, 0.46, 0.84, 0, cu, 'metal');
    for (const sz of [-0.36, 0.36]) F.box(0, 0.23, sz, 1.42, 0.46, 0.12, 0, cu, 'metal');
    for (const sx of [-0.80, 0.80]) F.box(sx, 0.69, 0, 0.18, 0.045, 0.88, 0, br, 'metal');
    for (const sz of [-0.38, 0.38]) F.box(0, 0.69, sz, 1.42, 0.045, 0.16, 0, br, 'metal');
    F.box(0, 0.56, 0, 1.40, 0.035, 0.60, 0, F.col('water'), 'glass');
    F.tube([[0, 0.735, -0.38], [0, 0.84, -0.32], [0, 0.77, -0.22]], 0.020, br, 'metal', { seg: 8 });
    const cLac = F.css(lac), cBr = F.css(br);
    F.decal(0, 0.44, 0.422, 1.12, 0.22, 0, 'xanadu-bath-tub-wheel', function (g, W, H) {
      g.fillStyle = cLac; g.fillRect(0, 0, W, H);
      g.strokeStyle = cBr; g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      g.beginPath(); g.arc(W * 0.5, H * 0.5, H * 0.28, 0, Math.PI * 2); g.stroke();
      for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; g.beginPath(); g.moveTo(W * 0.5, H * 0.5); g.lineTo(W * 0.5 + Math.cos(a) * H * 0.28, H * 0.5 + Math.sin(a) * H * 0.28); g.stroke(); }
    }, 'lacquer');
    F.pillow(0.76, 0.755, 0.16, 0.22, 0.05, 0.34, 0, F.col(F.variant ? 'clothSaffron' : 'clothMaroon'), 'cloth', { side: 0.4 });
  }
});
FURN({
  key: 'xanadu_bath_lacquer_privy', name: 'Lacquered rosewood privy box with celadon chute and brass lid',
  culture: 'xanadu', tier: 'common', type: 'vessel', role: 'toilet', setting: 'indoor',
  rooms: ['bath'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'lacquer', 'ceramic', 'metal'], w: 0.68, d: 0.66, h: 1.04, variants: 1,
  build: function (F) {
    const dk = F.col('timberRoseDark'), lac = F.col('lacquerRed'), cel = F.col('clayCeladon'), br = F.col('brass');
    F.box(0, 0, -0.29, 0.66, 1.02, 0.08, 0, dk, 'wood');
    F.box(0, 0, 0.02, 0.62, 0.42, 0.54, 0, lac, 'lacquer');
    F.box(0, 0.42, 0.02, 0.66, 0.04, 0.58, 0, dk, 'wood');
    F.lathe(0, 0.46, 0.04, [[0, 0], [0.18, 0], [0.19, 0.03], [0.14, 0.03], [0.13, 0.008], [0, 0.008]], 0, cel, 'ceramic', { nu: 16 });
    F.cyl(0, 0.66, -0.22, 0.18, 0.025, Math.PI * 0.5, dk, 'wood');
    F.ball(0, 0.90, -0.24, 0.022, br, 'metal');
  }
});
FURN({
  key: 'xanadu_bath_celadon_basin', name: 'Carved rosewood washstand with celadon lotus basin and copper ewer',
  culture: 'xanadu', tier: 'common', type: 'vessel', role: 'washbasin', setting: 'indoor',
  rooms: ['bath', 'bedroom'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'ceramic', 'metal', 'glass', 'cloth'], w: 0.84, d: 0.58, h: 1.44, variants: 2,
  build: function (F) {
    const dk = F.col('timberRoseDark'), wd = F.col('timberRose'), cel = F.col('clayCeladon'), cu = F.col('copperWarm'), br = F.col('brass');
    F.box(0, 0, -0.25, 0.80, 1.36, 0.08, 0, dk, 'wood');
    for (const sx of [-0.34, 0.34]) for (const sz of [-0.18, 0.22]) F.cyl(sx, 0, sz, 0.03, 0.74, 0, dk, 'wood');
    F.box(0, 0.74, 0.02, 0.80, 0.05, 0.50, 0, wd, 'wood');
    F.box(0, 0.24, 0.02, 0.72, 0.03, 0.42, 0, dk, 'wood');
    F.lathe(-0.08, 0.79, 0.03, [[0, 0], [0.12, 0], [0.21, 0.08], [0.22, 0.12], [0.195, 0.12], [0.17, 0.07], [0.10, 0.015], [0, 0.015]], 0, cel, 'ceramic', { nu: 18 });
    F.cyl(-0.08, 0.86, 0.03, 0.16, 0.015, 0, F.col('water'), 'glass');
    F.lathe(0.24, 0.79, -0.02, [[0, 0], [0.055, 0], [0.08, 0.08], [0.045, 0.18], [0.055, 0.22], [0, 0.225]], 0, cu, 'metal', { nu: 14 });
    F.cyl(0, 1.12, -0.205, 0.19, 0.018, 0, br, 'metal');
    F.rod(0.38, 0.68, -0.18, 0.38, 0.68, 0.20, 0.010, br, 'metal');
    F.box(0.38, 0.44, 0.02, 0.04, 0.24, 0.24, 0, F.col(F.variant ? 'silkCream' : 'clothSaffron'), 'cloth');
  }
});
FURN({
  key: 'xanadu_bath_rosewood_bench', name: 'Lacquered rosewood bath bench with saffron felt pad',
  culture: 'xanadu', tier: 'common', type: 'bench', setting: 'indoor',
  rooms: ['bath', 'antechamber'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'lacquer', 'cloth', 'metal'], w: 1.36, d: 0.46, h: 0.50, variants: 2,
  build: function (F) {
    const dk = F.col('timberRoseDark'), lac = F.col('lacquerRed'), br = F.col('brass');
    for (const sx of [-0.54, 0.54]) for (const sz of [-0.16, 0.16])
      F.lathe(sx, 0, sz, [[0, 0], [0.045, 0], [0.032, 0.18], [0.042, 0.38], [0, 0.38]], 0, dk, 'wood', { nu: 10 });
    F.box(0, 0.38, 0, 1.36, 0.06, 0.46, 0, lac, 'lacquer');
    for (const sx of [-0.64, 0.64]) F.ball(sx, 0.41, 0.23, 0.016, br, 'metal');
    F.pillow(0, 0.47, 0, 1.16, 0.05, 0.36, 0, F.col(F.variant ? 'clothMaroon' : 'clothSaffron'), 'cloth', { side: 0.4 });
  }
});
