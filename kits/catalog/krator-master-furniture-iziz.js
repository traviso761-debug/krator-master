/* ======================================================================
   Iziz furniture: common and court tiers (the harvested Iziz street set
   stays in krator-master-furniture.js).
   Influences: science fantasy, Roman, Art Deco. Hyper-mahogany with bronze,
   chevron and stepped inlay, turned legs, glass lamps lit by salvaged
   electrics, mosaic and sun-plates. Colours follow the Iziz pack
   (core/sockets/80-cultures.js: orange #e07a2a, teal #2f8f8a, cream #f3e2c0).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('iziz', { name: 'Iziz', pack: 'iziz', influences: 'science fantasy; Roman; Art Deco',
  materials: 'hyper-mahogany, bronze, glazed ceramic, salvaged glass and electrics; court: gilt, marble',
  palette: {
    clothCream: 0xf3e2c0, mahoganyRed: 0x6a2a1e, mahoganyDark: 0x44190f, mahoganyLight: 0x8a4030,
    ceramicTeal: 0x2f8f8a, ceramicCream: 0xe8dcc4, marbleWhite: 0xe8e4dc, marbleVein: 0xc8c0b0,
    /* the Iziz vernacular yard items (settlements/iziz/src/69c-vern-helpers.js, VPAL) */
    timberSawn: 0x9a6a42, timberSawnDark: 0x7a4e30, timberSawnLight: 0xa87a4e, timberGreyPost: 0x8a7a66, ironSoot: 0x2e2a26,
    steelCorrugate: 0x9a9488, sackingTan: 0xb8a080, sackingDark: 0xa89070, sackingPale: 0xc8b898, ropeFlax: 0xb8a888,
    leafVine: 0x3f7a34, leafBright: 0x4f9a3a, leafMoss: 0x2f6a2a, leafSpring: 0x6aa04a,
    clothApricot: 0xf2a24a, clothAmber: 0xd8893c, clothVermilion: 0xc9442a, clothSaffron: 0xe0a030, clothRust: 0xb8552a,
    /* the court finishes (2026-10-19): a hair off their plain twins, so they split into the court texture families below */
    courtMahogany: 0x6b2b1f, courtBrocade: 0x9b2c2c, courtClothGold: 0xd3ae36, courtClothTeal: 0x2e8e89, courtClothCream: 0xf2e1bf,
    courtGilt: 0xd8b13b, courtMarble: 0xe9e5dd,
    bandBrickRed: 0xa8322a, bandBrickYellow: 0xd9a33a, ancientCyan: 0x5fe8ff, ancientPanel: 0xe6e4dc, poolWater: 0x28787e, roastMeat: 0x6e3418
  } });
/* END PALETTE */
const IZIZ_COMMON = {
  emblem: { field: 'clothOrange', edge: 'clothTeal', band: 'clothCream', ink: 'clothCream', ink2: 'clothOrange' },
  wood: 'mahoganyRed', woodDark: 'mahoganyDark', woodLight: 'mahoganyLight', woodFam: 'mahogany',
  cloth: ['clothOrange', 'clothTeal', 'clothCream', 'clothCobalt'], clothFam: 'cloth',
  accent: 'bronze', accentFam: 'bronze', metal: 'bronzeDark', metalFam: 'bronze',
  clay: 'ceramicCream', clayFam: 'ceramic', stone: 'stoneGranite', stoneFam: 'stone', rope: 'timberFlax', tile: 'ceramicTeal',
  flame: 'flame', ember: 'amber', lampCol: 'electric',
  legs: 'turned', motif: 'chevron', bedBase: 'plank', seat: 'cushion', finial: 'disc',
  hearth: 'tile', fire: 'bowl', lamp: 'glass', rug: 'knotted', screen: 'lattice', store: 'jars',
  shelfFill: 'scrolls', rack: 'cloaks', art: 'sunplate', art2: 'mosaic', statue: 'figure', tapestry: 'sun',
  canopy: true, board: 'panel'
};
/* the court's finishes (the owner, 2026-10-19): the court tier draws its veneer, upholstery, gilding and hearth in palette keys
   of their own, which split into texture families (FAMILY_SPLITS, krator-furniture-core.js). A page that packs the court sets
   maps them (settlements/iziz/src/95i-iziz-interiors.js, COURT_TRI): marquetry, brocade, opus sectile in full colour, gold
   leaf and velvet as detail. Elsewhere the split only separates the batch's buckets; the colours are unchanged. */
FAMILY_SPLITS.push(
  [/^courtMahogany$/, ['mahogany', 'wood'], 'courtMarquetry'],
  [/^courtBrocade$/, ['cloth'], 'courtBrocade'],
  [/^courtCloth/, ['cloth'], 'courtVelvet'],
  [/^courtGilt$/, ['gold', 'metal'], 'courtGilt'],
  [/^courtMarble$/, ['ceramic', 'stone'], 'courtOpus']);
const IZIZ_COURT = Object.assign({}, IZIZ_COMMON, {
  wood: 'courtMahogany', tile: 'courtMarble',
  cloth: ['courtClothGold', 'courtBrocade', 'courtClothTeal', 'courtClothCream'],
  accent: 'courtGilt', accentFam: 'gold', stone: 'marbleWhite', stoneFam: 'stone',
  motif: 'step', finial: 'disc', statue: 'figure', art: 'mosaic', art2: 'sunplate', lamp: 'glass'
});
FK.set({ culture: 'iziz', tier: 'common', S: IZIZ_COMMON, names: {
  bed: 'Mahogany bed', bench: 'Deco bench', chair: 'Turned chair', stool: 'Turned stool', table: 'Mahogany table',
  low_table: 'Low mahogany table', desk: 'Clerk\'s desk', chest: 'Bronze-banded chest', bookcase: 'Scroll case', wall_shelves: 'Kitchen shelves',
  store: 'Cream-glaze jars', hearth: 'Teal-tiled range', fire: 'Bronze fire-bowl', lamp: 'Electric standard lamp', candle: 'Candle dish',
  hanging: 'Electric pendant', rug: 'Sun-medallion rug', screen: 'Lattice screen', counter: 'Shop counter', workbench: 'Workbench',
  loom: 'Loom', rack: 'Cloak rack', ladder: 'Ladder', board: 'Notice board', art: 'Sun plate', bowl: 'Cream bowl',
  jug: 'Cream jug and cups', books: 'Scroll cases' } });
FK.set({ culture: 'iziz', tier: 'court', S: IZIZ_COURT, names: {
  bed: 'Canopied mahogany bed', throne: 'Magistrate\'s chair', divan: 'Reception divan', table: 'Council table', low_table: 'Gilt tray table',
  desk: 'Magistrate\'s desk', cabinet: 'Gilt-inlaid cabinet', bookcase: 'Archive case', hearth: 'Marble hearth', fire: 'Gilt fire-bowl',
  lamp: 'Gilt electric lamp', candelabra: 'Gilt candelabra', hanging: 'Deco chandelier', carpet: 'Great sun carpet', screen: 'Gilt lattice screen',
  tapestry: 'Sun hanging', art: 'Mosaic panel', statue: 'Marble figure', jug: 'Gilt ewer and cups', bowl: 'Gilt bowl' } });

FURN({
  key: 'iziz_common_console', name: 'Salvaged console desk', culture: 'iziz', tier: 'common', type: 'desk', setting: 'indoor',
  rooms: ['study', 'library', 'workshop', 'hall'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['hyperMahogany', 'metal', 'glass', 'emissive', 'bronze'],
  w: 1.4, d: 0.7, h: 1.1, variants: 1,
  build: function (F) {
    const wood = F.col('mahoganyRed'), alloy = F.col('stoneLinen');
    for (const s of [-1, 1]) F.box(s * 0.62, 0, 0, 0.1, 0.72, 0.6, 0, wood, 'mahogany');
    F.box(0, 0.72, 0, 1.4, 0.06, 0.7, 0, F.shade(wood, 0.08), 'mahogany');
    F.box(0, 0.78, -0.2, 1.2, 0.08, 0.26, 0, alloy, 'metal');                     /* the ancient slab */
    F.box(0, 0.86, -0.22, 1.1, 0.24, 0.04, 0, F.shade(alloy, -0.2), 'metal');
    F.box(0, 0.88, -0.195, 1.0, 0.2, 0.01, 0, F.col('electric'), 'glow');          /* its live face */
    F.box(0, 0.78, 0.12, 0.6, 0.02, 0.2, 0, F.shade(alloy, -0.1), 'metal');          /* key plate */
    for (let i = 0; i < 6; i++) F.box(-0.25 + i * 0.1, 0.8, 0.12, 0.06, 0.012, 0.06, 0, i % 2 ? F.col('bronze') : F.col('electricDark'), i % 2 ? 'bronze' : 'glow');
    F.cyl(0.5, 0.78, 0.1, 0.04, 0.06, 0, F.col('bronze'), 'bronze');
    F.lamp(0, 1.0, 0, 0.5, 4);
  }
});
FURN({
  key: 'iziz_court_wall_fountain', name: 'Deco wall fountain', culture: 'iziz', tier: 'court', type: 'fountain', setting: 'both',
  rooms: ['hall', 'court', 'antechamber', 'yard'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['stone', 'gold', 'glass', 'bronze'],
  w: 1.4, d: 0.9, h: 2.0, variants: 1,
  build: function (F) {
    const marble = F.col('marbleWhite'), gilt = F.col('gilt'), water = F.col('iceDark');
    F.box(0, 0, -0.4, 1.4, 2.0, 0.1, 0, marble, 'stone');
    for (let i = 0; i < 5; i++) F.box(-0.5 + i * 0.25, 1.1, -0.34, 0.12, 0.8 - Math.abs(i - 2) * 0.2, 0.02, 0, gilt, 'gold');   /* stepped sunburst */
    FK.disc(F, 0, 1.3, -0.33, -0.3, 0.12, gilt, 'gold');
    F.frustum(0, 0, 0.1, 0.28, 0.34, 0.3, 0, marble, 'stone', 12);                    /* the basin */
    F.cyl(0, 0.3, 0.1, 0.31, 0.02, 0, water, 'glass');
    F.frustum(0, 0.32, -0.05, 0.08, 0.2, 0.4, 0, F.shade(marble, -0.08), 'stone', 8);
    F.cyl(0, 0.72, -0.05, 0.22, 0.02, 0, water, 'glass');
    F.rod(0, 1.1, -0.3, 0, 0.74, -0.05, 0.015, F.shade(water, 0.3), 'glass');          /* the spout stream */
    F.box(0, 0.8, -0.32, 0.2, 0.3, 0.06, 0, F.col('bronze'), 'bronze');
  }
});

/* ======== Harvested from settlements/iziz/src/69c-vern-helpers.js (the vernacular yard items, as vendored into settlements/highlands) (8 pieces) ======== */
/* The Iziz Vernacular's yard kit: the barrels, water butts, crates, sacks, planters, drying lines and electric lamps
   every vernacular builder (Iziz, the Highlands) scatters round its houses. Electric lamps are rich and civic only. */
FURN({
  key: 'iziz_vern_barrel', name: 'Hooped barrel', culture: 'iziz', tier: 'common', type: 'storage', role: 'store', setting: 'both',
  rooms: ['yard', 'store', 'kitchen', 'tavern', 'shop', 'street'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['timber', 'metal'],
  source: 'settlements/iziz/src/69c-vern-helpers.js vnBarrel', w: 0.73, d: 0.73, h: 0.9, variants: 2,
  variantNames: ['Barrel', 'Large barrel'],
  variantDims: [{ w: 0.73, d: 0.73, h: 0.9 }, { w: 0.83, d: 0.83, h: 1.0 }],
  build: function (F) {
    const r = F.variant === 1 ? 0.4 : 0.35, h = F.variant === 1 ? 1.0 : 0.9, c = F.pick(['timberSawn', 'timberSawnDark', 'timberSawnLight']);
    F.frustum(0, 0, 0, r * 0.9, r, h, 0, c, 'wood', 10);
    for (const t of [0.25, 0.78]) F.cyl(0, h * t - 0.025, 0, r * (0.9 + 0.1 * t) + 0.012, 0.05, 0, F.col('ironSoot'), 'metal');
    F.cyl(0, h - 0.01, 0, r * 0.94, 0.01, 0, F.shade(c, -0.15), 'wood');
  }
});
FURN({
  key: 'iziz_vern_water_butt', name: 'Corrugated water butt', culture: 'iziz', tier: 'poor', type: 'vessel', setting: 'outdoor',
  rooms: ['yard', 'garden', 'street', 'kitchen'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['metal'],
  source: 'settlements/iziz/src/69c-vern-helpers.js vnWaterButt', w: 0.78, d: 0.78, h: 1.03, variants: 2,
  variantNames: ['Water butt', 'Large water butt'],
  variantDims: [{ w: 0.78, d: 0.78, h: 1.03 }, { w: 0.92, d: 0.92, h: 1.08 }],
  build: function (F) {
    const r = F.variant === 1 ? 0.45 : 0.38, h = F.variant === 1 ? 1.0 : 0.95;
    F.cyl(0, 0, 0, r, h, 0, F.col('steelCorrugate'), 'metal');
    for (const t of [0.3, 0.65]) F.cyl(0, h * t, 0, r + 0.01, 0.03, 0, F.shade('steelCorrugate', -0.15), 'metal');
    F.box(0, h, 0, r * 1.9, 0.08, r * 1.9, 0, F.col('ironSoot'), 'metal');
  }
});
FURN({
  key: 'iziz_vern_crate', name: 'Plank crate', culture: 'iziz', tier: 'common', type: 'storage', role: 'store', setting: 'both',
  rooms: ['yard', 'store', 'shop', 'market', 'dock', 'kitchen'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['timber'],
  source: 'settlements/iziz/src/69c-vern-helpers.js vnCrate', w: 0.8, d: 0.72, h: 0.64, variants: 3,
  variantNames: ['Small', 'Crate', 'Large'],
  variantDims: [{ w: 0.5, d: 0.45, h: 0.4 }, { w: 0.8, d: 0.72, h: 0.64 }, { w: 1.0, d: 0.9, h: 0.8 }],
  build: function (F) {
    const s = [0.5, 0.8, 1.0][F.variant] || 0.8, c = F.pick(['timberSawn', 'timberSawnDark', 'timberSawnLight', 'mahoganyLight']);
    F.box(0, 0, 0, s, s * 0.8, s * 0.9, 0, c, 'wood');
    for (const y of [0.04, s * 0.8 - 0.1]) F.box(0, y, 0, s + 0.01, 0.06, s * 0.9 + 0.01, 0, F.shade(c, -0.18), 'wood');
  }
});
FURN({
  key: 'iziz_vern_sacks', name: 'Heap of sacks', culture: 'iziz', tier: 'common', type: 'storage', role: 'store', setting: 'both',
  rooms: ['store', 'kitchen', 'yard', 'market', 'shop', 'dock'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['cloth'],
  source: 'settlements/iziz/src/69c-vern-helpers.js vnSacks', w: 2.04, d: 1.72, h: 1.09, variants: 2,
  variantNames: ['Three sacks', 'Five sacks'],
  variantDims: [{ w: 2.04, d: 1.72, h: 0.64 }, { w: 2.04, d: 1.72, h: 1.09 }],
  build: function (F) {
    const n = F.variant === 1 ? 5 : 3;
    for (let i = 0; i < n; i++) F.blob(F.rr(-0.6, 0.6), 0.32 + (i > 2 ? 0.45 : 0), F.rr(-0.5, 0.5), 0.39, 0.64, F.rr(0, F.TAU), F.pick(['sackingTan', 'sackingDark', 'sackingPale']), 'cloth');
  }
});
FURN({
  key: 'iziz_vern_planter', name: 'Plank planter box', culture: 'iziz', tier: 'common', type: 'planter', setting: 'both',
  rooms: ['garden', 'yard', 'court', 'street', 'plaza'], anchor: 'floor', clearance: {},
  materials: ['timber', 'foliage'],
  source: 'settlements/iziz/src/69c-vern-helpers.js vnPlanter', w: 4.0, d: 2.4, h: 1.04, variants: 2,
  variantNames: ['Court bed (4 x 2.4 m)', 'Window box (1.6 x 0.8 m)'],
  variantDims: [{ w: 4.0, d: 2.4, h: 1.04 }, { w: 1.6, d: 0.8, h: 1.04 }],
  build: function (F) {
    const w = F.variant === 1 ? 1.6 : 4.0, d = F.variant === 1 ? 0.8 : 2.4, c = F.pick(['timberSawn', 'timberSawnDark']);
    F.box(0, 0, 0, w, 0.55, d, 0, c, 'wood');
    F.box(0, 0.5, 0, w + 0.04, 0.06, d + 0.04, 0, F.shade(c, -0.12), 'wood');
    const rx = Math.min(0.5, w * 0.15), rz = Math.min(0.5, d * 0.2);
    for (let k = 0; k < Math.max(1, Math.round(w * d / 1.2)); k++) {
      const r = Math.min(F.rr(0.28, 0.5), rx, rz);
      F.blob(F.rr(-w * 0.35, w * 0.35), 0.62, F.rr(-d * 0.3, d * 0.3), r, Math.min(F.rr(0.44, 0.84), 0.84), F.rr(0, F.TAU), F.pick(['leafVine', 'leafBright', 'leafMoss', 'leafSpring']), 'plant');
    }
  }
});
FURN({
  key: 'iziz_vern_drying_rack', name: 'Drying line', culture: 'iziz', tier: 'poor', type: 'rack', setting: 'outdoor',
  rooms: ['yard', 'garden', 'street', 'roost'], anchor: 'floor', clearance: { front: 0.5, back: 0.5 },
  materials: ['timber', 'rope', 'cloth'],
  source: 'settlements/iziz/src/69c-vern-helpers.js vnDryingRack', w: 4.12, d: 0.12, h: 2.2, variants: 2,
  variantNames: ['2.6 m', '4 m'],
  variantDims: [{ w: 2.72, d: 0.12, h: 2.2 }, { w: 4.12, d: 0.12, h: 2.2 }],
  build: function (F) {
    const L = F.variant === 1 ? 4 : 2.6;
    for (const s of [-1, 1]) F.cyl(s * L / 2, 0, 0, 0.06, 2.2, 0, F.col('timberGreyPost'), 'wood');
    F.rod(-L / 2, 2.1, 0, L / 2, 2.1, 0, 0.015, F.col('ropeFlax'), 'rope');
    for (let k = 0; k < Math.round(L / 0.9); k++) {
      const x = -L / 2 + 0.5 + k * 0.9;
      if (x + 0.3 > L / 2) break;
      F.box(x, 1.03, 0, 0.6, 1.05, 0.02, 0, F.pick(['clothOrange', 'clothOrange', 'clothApricot', 'clothAmber', 'clothVermilion', 'clothSaffron', 'clothTeal', 'clothRust']), 'cloth');
    }
  }
});
FURN({
  key: 'iziz_vern_wall_lamp', name: 'Electric wall lamp', culture: 'iziz', tier: 'court', type: 'lamp', setting: 'both',
  rooms: ['street', 'yard', 'court', 'plaza', 'hall', 'antechamber'], anchor: 'wall', clearance: {},
  materials: ['metal', 'emissive'],
  source: 'settlements/iziz/src/69c-vern-helpers.js vnLamp', w: 0.32, d: 0.72, h: 0.36, variants: 1,
  build: function (F) {
    const I = F.col('ironSoot');
    F.shift(0, -0.36);
    F.box(0, 0.18, 0.01, 0.12, 0.17, 0.02, 0, I, 'metal');                         /* the wall plate */
    F.beam(0, 0.3, 0.02, 0, 0.32, 0.55, 0.05, 0.05, I, 'metal');
    F.box(0, 0.28, 0.55, 0.32, 0.06, 0.32, 0, I, 'metal');
    F.ball(0, 0.14, 0.55, 0.11, F.col('electric'), 'glow');
    F.lamp(0, 0.1, 0.6, 0.8, 8);
  }
});
FURN({
  key: 'iziz_vern_lamp_post', name: 'Electric lamp post', culture: 'iziz', tier: 'court', type: 'lamp', setting: 'outdoor',
  rooms: ['street', 'yard', 'plaza', 'court', 'garden'], anchor: 'floor', clearance: {},
  materials: ['metal', 'emissive'],
  source: 'settlements/iziz/src/69c-vern-helpers.js vnLampPost', w: 0.5, d: 0.5, h: 3.28, variants: 2,
  variantNames: ['Yard post (3.2 m)', 'Drill-ground post (3.8 m)'],
  variantDims: [{ w: 0.5, d: 0.5, h: 3.28 }, { w: 0.5, d: 0.5, h: 3.88 }],
  build: function (F) {
    const h = F.variant === 1 ? 3.8 : 3.2, I = F.col('ironSoot');
    F.cyl(0, 0, 0, 0.07, h, 0, I, 'metal');
    F.box(0, h, 0, 0.5, 0.08, 0.5, 0, I, 'metal');
    F.ball(0, h - 0.16, 0, 0.13, F.col('electric'), 'glow');
    F.lamp(0, h - 0.2, 0, 1.0, 10);
  }
});

/* training furniture (FK.ROLES.training, 2026-10): a melee and a ranged practice piece in this culture's style sheet, keyed iziz_training_<role> */
FK.set({ culture: 'iziz', tier: 'common', roles: 'training', prefix: 'iziz_training_', S: IZIZ_COMMON, names: {
  training_dummy: 'Mahogany drill post', archery_butt: 'Sandbag archery butt' } });

/* trades and households (2026-10-16, for the Iziz Vernacular's trade interiors: kits/interiors/sets/iziz.js, settlements/iziz):
   the FK.ROLES.trade pieces in Iziz's common style sheet, keyed iziz_trade_<role> (the training pair is the set above) */
FK.set({ culture: 'iziz', tier: 'common', roles: 'trade', prefix: 'iziz_trade_', S: IZIZ_COMMON, skip: ['training_dummy', 'archery_butt'], names: {
  forge: 'Brick forge with a salvage hood', anvil: 'Anvil on a mahogany block', trough: 'Quench trough', stall: 'Beast stall', hayrack: 'Fodder rack',
  display: 'Wares table', armour_stand: 'Armour stand', weapon_rack: 'Weapon rack', vat: 'Dye vat', still: 'Copper still',
  bin: 'Grain bin', larder: 'Larder', bunk: 'Hand\'s bunk', locker: 'Mahogany locker', lathe: 'Pole lathe', press: 'Screw press',
  kiln: 'Glaze kiln', grindstone: 'Grindstone', altar: 'Household sun altar', barrel: 'Barrel rack' } });

/* the trade rooms' own pieces (2026-10-16): a bakery's oven and a butcher's block, each in its own trade's room only (a
   kitchen or workshop listed here put an oven in every living room and a block in every workroom) */
FURN({
  key: 'iziz_bread_oven', name: 'Brick bread oven', culture: 'iziz', tier: 'common', type: 'stove', role: 'oven', setting: 'indoor',
  rooms: ['bakery'], anchor: 'wall', clearance: { front: 1.4 },
  materials: ['stone', 'ceramic', 'metal', 'emissive', 'timber'],
  w: 2.4, d: 1.8, h: 2.2, variants: 1,
  build: function (F) {
    const br = F.col('stoneGranite'), cl = F.col('ceramicCream'), soot = F.shade(br, -0.6), I = F.col('ironSoot');
    F.box(0, 0, -0.1, 2.4, 0.85, 1.6, 0, F.shade(br, 0.05), 'stone');                      /* the hearth plinth */
    F.frustum(0, 0.85, -0.05, 0.85, 0.58, 0.95, 0, cl, 'ceramic', 12);                     /* the dome, in Iziz cream clay */
    F.ball(0, 1.68, -0.05, 0.46, F.shade(cl, -0.08), 'ceramic');
    F.box(0, 0.9, 0.72, 0.84, 0.58, 0.16, 0, soot, 'stone');                               /* the mouth */
    F.box(0, 0.95, 0.74, 0.64, 0.36, 0.1, 0, F.col('amber'), 'glow');
    F.cyl(0.62, 1.4, -0.4, 0.09, 0.8, 0, I, 'metal');                                      /* a salvage-pipe flue */
    F.box(-0.95, 0.85, 0.35, 0.46, 0.05, 0.85, 0, F.col('mahoganyLight'), 'wood');         /* the peel rest and a peel */
    F.box(-0.95, 0.9, 0.2, 0.3, 0.03, 0.3, 0, F.col('mahoganyLight'), 'wood');
    F.lamp(0, 0.95, 0.75, 0.6, 4);
  }
});
FURN({
  key: 'iziz_butcher_block', name: 'Butcher\'s block and hook rail', culture: 'iziz', tier: 'common', type: 'workstation', role: 'block', setting: 'indoor',
  rooms: ['butcher'], anchor: 'floor', clearance: { front: 0.9 }, job: 'trading',
  materials: ['timber', 'metal'],
  w: 1.4, d: 0.9, h: 2.0, variants: 1,
  build: function (F) {
    const wd = F.col('mahoganyDark'), I = F.col('ironSoot');
    F.cyl(0, 0, 0.02, 0.42, 0.82, 0, F.shade(wd, 0.15), 'wood');                          /* the end-grain block */
    F.box(0, 0.82, 0.02, 0.5, 0.04, 0.3, 0, F.shade(wd, 0.3), 'wood');                    /* a cleaver board */
    for (const s of [-1, 1]) F.cyl(s * 0.66, 0, -0.38, 0.04, 2.0, 0, I, 'metal');           /* the rail's posts */
    F.beam(-0.66, 1.95, -0.38, 0.66, 1.95, -0.38, 0.04, 0.04, I, 'metal');                 /* the hook rail */
    for (let i = 0; i < 4; i++) F.box(-0.45 + i * 0.3, 1.7, -0.38, 0.03, 0.24, 0.03, 0, I, 'metal');
  }
});

/* ---------------- the court's books and pictures (the owner, 2026-10-19). Drawn here as plain blocks and a plain canvas;
   a page that binds the court sets (core/materials/patterns/court: books-a, books-b, painting-1..8) lays the spines on
   the shelves and a painting in the frame (settlements/iziz/src/95i-iziz-interiors.js, COURT_DECALS). */
FURN({
  key: 'iziz_court_library_shelves', name: 'Mahogany library shelves', culture: 'iziz', tier: 'court', type: 'shelf', setting: 'indoor',
  rooms: ['library', 'study', 'hall', 'antechamber', 'bedroom'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'gold', 'cloth'],
  w: 1.6, d: 0.42, h: 2.4, variants: 1,
  build: function (F) {
    const m = F.col('mahoganyRed'), d = F.col('mahoganyDark'), g = F.col('gilt');
    F.box(0, 0, -0.18, 1.6, 2.3, 0.06, 0, d, 'wood');                                    /* the back */
    for (const s of [-1, 1]) F.box(s * 0.77, 0, 0, 0.06, 2.3, 0.42, 0, m, 'wood');      /* the sides */
    F.box(0, 0, 0, 1.6, 0.1, 0.42, 0, d, 'wood');                                        /* the plinth */
    for (let k = 0; k < 5; k++) F.box(0, 0.1 + k * 0.52, 0, 1.48, 0.04, 0.4, 0, m, 'wood');   /* the shelves */
    for (let k = 0; k < 4; k++) F.box(0, 0.14 + k * 0.52, -0.02, 1.46, 0.4, 0.3, 0, F.col('mahoganyLight'), 'cloth');   /* the books (spines laid on by the page) */
    F.box(0, 2.24, 0, 1.6, 0.1, 0.42, 0, g, 'gold');                                     /* the gilt cornice */
  }
});

FURN({
  key: 'iziz_court_painting', name: 'Painting in a gilt frame', culture: 'iziz', tier: 'court', type: 'art', setting: 'indoor',
  rooms: ['hall', 'living', 'study', 'antechamber', 'library', 'bedroom', 'shrine'], anchor: 'wall', clearance: { front: 0.4 },
  materials: ['gold', 'cloth'],
  w: 1.3, d: 0.1, h: 2.4, variants: 1,
  build: function (F) {
    const g = F.col('gilt');
    F.box(0, 1.36, -0.03, 1.14, 0.88, 0.03, 0, F.col('clothCream'), 'cloth');             /* the canvas (painted by the page) */
    F.box(0, 1.28, -0.02, 1.3, 0.08, 0.06, 0, g, 'gold'); F.box(0, 2.24, -0.02, 1.3, 0.08, 0.06, 0, g, 'gold');
    for (const s of [-1, 1]) F.box(s * 0.61, 1.28, -0.02, 0.08, 1.04, 0.06, 0, g, 'gold');   /* the frame */
  }
});

/* ======== Dilihan & Vassal-Palace Provincial Pieces (13 non-colliding counterparts to izpalace pal_* pieces) ======== */
function izVassalRing(F, cx, cy, cz, R, r, ux, uy, uz, vx, vy, vz, col, fam, n) {
  n = n || 20; const pts = [];
  for (let i = 0; i <= n; i++) {
    const a = i / n * F.TAU, c = Math.cos(a) * R, s = Math.sin(a) * R;
    pts.push([cx + ux * c + vx * s, cy + uy * c + vy * s, cz + uz * c + vz * s]);
  }
  F.tube(pts, r, col, fam, { seg: 6 });
}

FURN({
  key: 'iziz_vassal_strongbox', name: 'Bronze-bound mahogany customs strongbox', culture: 'iziz', tier: 'court', type: 'storage', role: 'strongbox', setting: 'both',
  rooms: ['store', 'study', 'hall', 'shop'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['hyperMahogany', 'bronze', 'gold', 'ceramic'], w: 1.12, d: 0.62, h: 0.68, variants: 1,
  build: function (F) {
    /* stepped bronze plinth, hyper-mahogany carcase, bronze straps with rivets, and gilt sunburst lock escutcheon */
    for (const sx of [-0.46, 0.46]) for (const sz of [-0.22, 0.22]) F.box(sx, 0, sz, 0.14, 0.08, 0.14, 0, F.col('bronzeDark'), 'bronze');
    F.box(0, 0.08, -0.01, 1.06, 0.49, 0.58, 0, F.col('mahoganyRed'), 'mahogany');
    F.box(0, 0.57, -0.01, 1.10, 0.09, 0.60, 0, F.col('mahoganyDark'), 'mahogany');
    for (const sx of [-0.42, 0, 0.42]) {
      F.box(sx, 0.08, -0.01, 0.055, 0.59, 0.60, 0, F.col('bronze'), 'bronze');
      for (let r = 0; r < 4; r++) F.ball(sx, 0.15 + r * 0.12, 0.295, 0.014, F.col('courtGilt'), 'gold');
    }
    for (const sx of [-1, 1]) {
      izVassalRing(F, sx * 0.54, 0.34, 0, 0.06, 0.012, 0, 1, 0, 0, 0, 1, F.col('bronze'), 'bronze', 14);
    }
    F.box(0, 0.24, 0.285, 0.30, 0.24, 0.015, 0, F.col('ceramicTeal'), 'ceramic');
    const tl = F.css(F.col('ceramicTeal')), gl = F.css(F.col('courtGilt')), cr = F.css(F.col('clothCream'));
    F.decal(0, 0.25, 0.296, 0.28, 0.22, 0, 'iziz-vassal-strongbox-seal', function (g, W, H) {
      g.fillStyle = tl; g.fillRect(0, 0, W, H);
      g.strokeStyle = gl; g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      g.fillStyle = gl; g.beginPath(); g.arc(W * 0.5, H * 0.5, H * 0.26, 0, Math.PI * 2); g.fill();
      for (let k = 0; k < 8; k++) {
        const a = k * Math.PI / 4;
        g.beginPath(); g.moveTo(W * 0.5 + Math.cos(a) * H * 0.30, H * 0.5 + Math.sin(a) * H * 0.30);
        g.lineTo(W * 0.5 + Math.cos(a) * H * 0.42, H * 0.5 + Math.sin(a) * H * 0.42); g.stroke();
      }
      g.fillStyle = cr; g.fillRect(W * 0.47, H * 0.44, W * 0.06, H * 0.16);
    }, 'ceramic');
  }
});
FURN({
  key: 'iziz_vassal_bust_niche', name: 'Contact-marble lararium bust niche', culture: 'iziz', tier: 'court', type: 'shrine', setting: 'indoor',
  rooms: ['shrine', 'hall', 'antechamber', 'study'], anchor: 'wall', clearance: { front: 0.5 },
  materials: ['stone', 'gold', 'bronze', 'ceramic', 'emissive'], w: 0.88, d: 0.38, h: 1.92, variants: 1,
  build: function (F) {
    /* banded Dilihan red-and-yellow brick pedestal with white Cut-marble cornice */
    F.box(0, 0, -0.02, 0.86, 0.78, 0.34, 0, F.col('bandBrickRed'), 'stone');
    for (const sy of [0.22, 0.52]) F.box(0, sy, -0.01, 0.87, 0.05, 0.35, 0, F.col('bandBrickYellow'), 'stone');
    F.box(0, 0.78, 0, 0.88, 0.08, 0.38, 0, F.col('marbleWhite'), 'stone');
    F.box(0, 0.34, 0.16, 0.44, 0.14, 0.015, 0, F.col('courtGilt'), 'gold');
    /* teal-lined niche, fluted marble pilasters & stepped Art Deco pediment */
    F.box(0, 0.86, -0.15, 0.84, 0.86, 0.08, 0, F.col('marbleWhite'), 'stone');
    F.box(0, 0.88, -0.105, 0.54, 0.80, 0.02, 0, F.col('ceramicTeal'), 'ceramic');
    for (const sx of [-0.34, 0.34]) {
      F.box(sx, 0.86, -0.02, 0.14, 0.84, 0.28, 0, F.col('marbleWhite'), 'stone');
      for (const fx of [-0.03, 0.03]) F.box(sx + fx, 0.90, 0.125, 0.02, 0.74, 0.01, 0, F.col('marbleVein'), 'stone');
      F.box(sx, 1.70, -0.01, 0.16, 0.05, 0.30, 0, F.col('courtGilt'), 'gold');
    }
    F.box(0, 1.75, 0, 0.88, 0.07, 0.36, 0, F.col('marbleWhite'), 'stone');
    F.box(0, 1.82, -0.02, 0.62, 0.06, 0.30, 0, F.col('courtGilt'), 'gold');
    F.box(0, 1.88, -0.04, 0.36, 0.04, 0.24, 0, F.col('marbleWhite'), 'stone');
    /* sculpted Roman-Izani bust on turned bronze socle + pendant bulb */
    F.lathe(0, 0.86, 0.02, [[0.09, 0], [0.05, 0.05], [0.07, 0.10]], 0, F.col('bronze'), 'bronze', { nu: 12 });
    F.ell(0, 1.10, 0.02, 0.18, 0.12, 0.10, 0, F.col('marbleWhite'), 'stone');
    F.cyl(0, 1.20, 0.02, 0.048, 0.10, 0, F.col('marbleWhite'), 'stone');
    F.ell(0, 1.37, 0.025, 0.085, 0.11, 0.095, 0, F.col('marbleWhite'), 'stone');
    izVassalRing(F, 0, 1.43, 0.02, 0.09, 0.014, 1, 0, 0, 0, 0, 1, F.col('courtGilt'), 'gold', 14);
    F.ball(0, 1.64, 0.02, 0.032, F.col('clothApricot'), 'glow');
    F.lamp(0, 1.60, 0.12, 0.45, 4);
  }
});
FURN({
  key: 'iziz_vassal_map_table', name: 'Inlaid Crater and Cut-road map table', culture: 'iziz', tier: 'court', type: 'table', role: 'table', setting: 'indoor',
  rooms: ['library', 'study', 'hall'], anchor: 'floor', clearance: { front: 0.8, back: 0.8, left: 0.7, right: 0.7 },
  materials: ['hyperMahogany', 'stone', 'ceramic', 'gold', 'bronze'], w: 2.15, d: 1.36, h: 0.88, variants: 1,
  build: function (F) {
    /* fluted hyper-mahogany legs with bronze shoes, H-stretcher, and gilt-moulded apron */
    for (const sx of [-0.90, 0.90]) for (const sz of [-0.52, 0.52]) {
      F.cyl(sx, 0, sz, 0.065, 0.06, 0, F.col('bronze'), 'bronze');
      F.lathe(sx, 0.06, sz, [[0.075, 0], [0.05, 0.14], [0.072, 0.38], [0.055, 0.60], [0.08, 0.64]], 0, F.col('courtMahogany'), 'mahogany', { nu: 14, flute: { n: 8, amp: 0.04 } });
    }
    for (const sx of [-0.90, 0.90]) F.rod(sx, 0.20, -0.50, sx, 0.20, 0.50, 0.026, F.col('mahoganyDark'), 'mahogany');
    F.rod(-0.90, 0.20, 0, 0.90, 0.20, 0, 0.028, F.col('bronze'), 'bronze');
    F.box(0, 0.70, 0, 2.02, 0.09, 1.24, 0, F.col('mahoganyDark'), 'mahogany');
    F.box(0, 0.77, 0, 2.06, 0.02, 1.28, 0, F.col('courtGilt'), 'gold');
    F.box(0, 0.79, 0, 2.15, 0.06, 1.36, 0, F.col('courtMarble'), 'stone');
    /* opus-sectile relief map of the Ring Sea, Crater Rim, Iziz sun-star and Dilihan Cut road */
    izVassalRing(F, -0.10, 0.855, 0.02, 0.48, 0.022, 1, 0, 0, 0, 0, 1, F.col('marbleVein'), 'stone', 24);
    F.cyl(-0.10, 0.85, 0.02, 0.45, 0.016, 0, F.col('ceramicTeal'), 'ceramic');
    F.cyl(-0.10, 0.866, 0.02, 0.28, 0.012, 0, F.col('clothCream'), 'stone');
    F.beam(0.06, 0.87, -0.14, 0.56, 0.87, -0.48, 0.045, 0.016, F.col('bronze'), 'bronze');
    for (const [mx, mz, col] of [[-0.04, 0.06, 'courtGilt'], [0.34, -0.32, 'bronze'], [0.54, -0.46, 'courtGilt']]) {
      F.cone(mx, 0.872, mz, 0.032, 0.04, 0, F.col(col), col === 'courtGilt' ? 'gold' : 'bronze');
    }
    /* brass dividers and rolled map cylinder at table corner */
    F.rod(-0.82, 0.865, 0.42, -0.46, 0.865, 0.46, 0.024, F.col('ceramicCream'), 'stone');
  }
});
FURN({
  key: 'iziz_vassal_lectern', name: 'Art Deco sun-ray bronze lectern', culture: 'iziz', tier: 'court', type: 'desk', setting: 'indoor',
  rooms: ['library', 'study', 'hall', 'shrine'], anchor: 'floor', clearance: { front: 0.7, back: 0.7 },
  materials: ['stone', 'bronze', 'gold', 'cloth', 'hyperMahogany'], w: 0.72, d: 0.62, h: 1.34, variants: 1,
  build: function (F) {
    /* stepped white-marble & gilt plinth, fluted bronze shaft, sunburst medallion & open codex */
    F.box(0, 0, 0, 0.56, 0.07, 0.50, 0, F.col('marbleWhite'), 'stone');
    F.box(0, 0.07, 0, 0.44, 0.04, 0.40, 0, F.col('courtGilt'), 'gold');
    F.lathe(0, 0.11, 0, [[0.14, 0], [0.07, 0.14], [0.045, 0.82], [0.10, 0.96]], 0, F.col('bronze'), 'bronze', { nu: 14, flute: { n: 10, amp: 0.04 } });
    F.ell(0, 0.92, 0.07, 0.13, 0.13, 0.02, 0, F.col('courtGilt'), 'gold');
    for (let r = 0; r < 7; r++) {
      const a = (-30 + r * 240 / 6) * Math.PI / 180;
      F.beam(0, 0.92, 0.065, Math.cos(a) * 0.22, 0.92 + Math.sin(a) * 0.22, 0.065, 0.024, 0.012, F.col('courtGilt'), 'gold');
    }
    F.beam(0, 1.07, 0.22, 0, 1.29, -0.20, 0.68, 0.032, F.col('courtMahogany'), 'mahogany');
    F.box(0, 1.08, 0.22, 0.68, 0.035, 0.03, 0, F.col('bronze'), 'bronze');
    for (const sx of [-0.14, 0.14]) F.beam(sx, 1.11, 0.16, sx, 1.27, -0.14, 0.25, 0.026, F.col('clothCream'), 'cloth');
    F.beam(-0.04, 1.10, 0.22, -0.04, 0.98, 0.25, 0.05, 0.012, F.col('courtBrocade'), 'cloth');
  }
});
FURN({
  key: 'iziz_vassal_governor_throne', name: "Vassal Governor's dais throne and sun-orb", culture: 'iziz', tier: 'court', type: 'chair', role: 'throne', setting: 'indoor',
  rooms: ['hall', 'court'], anchor: 'wall', clearance: { front: 1.5 },
  materials: ['stone', 'hyperMahogany', 'gold', 'cloth', 'bronze', 'emissive', 'ceramic'], w: 2.35, d: 1.65, h: 2.68, variants: 1,
  build: function (F) {
    /* two-step Cut-marble dais with gilt nosings and crimson brocade runner */
    F.box(0, 0, 0, 2.34, 0.18, 1.64, 0, F.col('marbleWhite'), 'stone');
    F.box(0, 0.15, 0.80, 2.34, 0.03, 0.04, 0, F.col('courtGilt'), 'gold');
    F.box(0, 0.18, -0.12, 1.90, 0.18, 1.38, 0, F.col('marbleVein'), 'stone');
    F.box(0, 0.33, 0.55, 1.90, 0.03, 0.04, 0, F.col('courtGilt'), 'gold');
    F.box(0, 0.185, 0.68, 0.88, 0.015, 0.26, 0, F.col('courtBrocade'), 'cloth');
    F.box(0, 0.365, -0.05, 0.88, 0.015, 1.22, 0, F.col('courtBrocade'), 'cloth');
    /* corner bronze torchere standards on the dais */
    for (const sx of [-0.78, 0.78]) {
      F.lathe(sx, 0.36, 0.34, [[0.09, 0], [0.05, 0.08], [0.035, 0.62], [0.08, 0.72]], 0, F.col('bronze'), 'bronze', { nu: 12 });
      F.ball(sx, 1.15, 0.34, 0.065, F.col('clothApricot'), 'glow');
    }
    /* hyper-mahogany & gilt curule governor's chair with crimson velvet cushion and stepped Deco back */
    F.box(0, 0.36, -0.20, 1.12, 0.34, 0.78, 0, F.col('courtMahogany'), 'mahogany');
    F.box(0, 0.42, 0.195, 0.76, 0.18, 0.018, 0, F.col('ceramicTeal'), 'ceramic');
    F.pillow(0, 0.75, -0.20, 0.96, 0.11, 0.68, 0, F.col('courtBrocade'), 'cloth', { side: 0.45 });
    for (const sx of [-0.50, 0.50]) {
      F.box(sx, 0.70, -0.18, 0.11, 0.28, 0.76, 0, F.col('courtGilt'), 'gold');
      F.ball(sx, 1.00, 0.18, 0.055, F.col('courtGilt'), 'gold');
    }
    F.box(0, 0.36, -0.62, 1.18, 1.48, 0.10, 0, F.col('courtMahogany'), 'mahogany');
    const cr = F.css(F.col('courtBrocade')), gl = F.css(F.col('courtGilt')), tl = F.css(F.col('ceramicTeal'));
    F.decal(0, 0.88, -0.565, 0.86, 0.88, 0, 'iziz-vassal-throne-back', function (g, W, H) {
      g.fillStyle = cr; g.fillRect(0, 0, W, H);
      g.strokeStyle = gl; g.lineWidth = 4; g.strokeRect(6, 6, W - 12, H - 12);
      g.fillStyle = tl; g.beginPath(); g.arc(W * 0.5, H * 0.46, W * 0.24, 0, Math.PI * 2); g.fill();
      g.fillStyle = gl; g.beginPath(); g.arc(W * 0.5, H * 0.46, W * 0.15, 0, Math.PI * 2); g.fill();
    }, 'cloth');
    F.box(0, 1.84, -0.62, 1.24, 0.10, 0.14, 0, F.col('courtGilt'), 'gold');
    F.box(0, 1.94, -0.62, 0.84, 0.09, 0.14, 0, F.col('courtGilt'), 'gold');
    /* imperial vassal sun-orb standard behind the back */
    F.cyl(0, 0.36, -0.70, 0.045, 1.94, 0, F.col('bronze'), 'bronze');
    izVassalRing(F, 0, 2.34, -0.69, 0.24, 0.018, 1, 0, 0, 0, 1, 0, F.col('bronze'), 'bronze', 20);
    for (let r = 0; r < 10; r++) {
      const a = (-20 + r * 220 / 9) * Math.PI / 180;
      F.beam(0, 2.34, -0.71, Math.cos(a) * 0.32, 2.34 + Math.sin(a) * 0.32, -0.71, 0.028, 0.018, F.col('courtGilt'), 'gold');
    }
    F.ball(0, 2.34, -0.68, 0.13, F.col('clothApricot'), 'glow');
    F.lamp(0, 2.30, -0.45, 0.85, 7);
  }
});
FURN({
  key: 'iziz_vassal_house_altar', name: 'Marble altar of the House and bronze orb', culture: 'iziz', tier: 'court', type: 'altar', role: 'altar', setting: 'indoor',
  rooms: ['shrine', 'hall', 'living'], anchor: 'floor', clearance: { front: 1.0, back: 0.6 },
  materials: ['stone', 'bronze', 'gold', 'emissive', 'ceramic'], w: 1.24, d: 0.78, h: 1.46, variants: 1,
  build: function (F) {
    /* stepped Roman-Izani marble altar with pulvini bolsters, enamel sun-panel, bronze fire-bowl and House orb */
    F.box(0, 0, 0, 1.22, 0.10, 0.76, 0, F.col('marbleVein'), 'stone');
    F.box(0, 0.10, 0, 1.12, 0.05, 0.68, 0, F.col('courtGilt'), 'gold');
    F.box(0, 0.15, 0, 1.00, 0.68, 0.58, 0, F.col('marbleWhite'), 'stone');
    const tl = F.css(F.col('ceramicTeal')), gl = F.css(F.col('courtGilt'));
    F.decal(0, 0.28, 0.295, 0.64, 0.42, 0, 'iziz-vassal-altar-sun', function (g, W, H) {
      g.fillStyle = tl; g.fillRect(0, 0, W, H);
      g.strokeStyle = gl; g.lineWidth = 4; g.strokeRect(5, 5, W - 10, H - 10);
      g.fillStyle = gl; g.beginPath(); g.arc(W * 0.5, H * 0.5, H * 0.22, 0, Math.PI * 2); g.fill();
      for (let k = 0; k < 12; k++) {
        const a = k * Math.PI / 6;
        g.beginPath(); g.moveTo(W * 0.5 + Math.cos(a) * H * 0.26, H * 0.5 + Math.sin(a) * H * 0.26);
        g.lineTo(W * 0.5 + Math.cos(a) * H * 0.40, H * 0.5 + Math.sin(a) * H * 0.40); g.stroke();
      }
    }, 'ceramic');
    F.box(0, 0.83, 0, 1.14, 0.05, 0.70, 0, F.col('courtGilt'), 'gold');
    F.box(0, 0.88, 0, 1.24, 0.08, 0.78, 0, F.col('marbleWhite'), 'stone');
    for (const sx of [-0.50, 0.50]) {
      F.rod(sx, 1.01, -0.34, sx, 1.01, 0.34, 0.055, F.col('marbleVein'), 'stone');
      for (const sz of [-0.32, 0.32]) F.rod(sx, 1.01, sz - 0.015, sx, 1.01, sz + 0.015, 0.06, F.col('courtGilt'), 'gold');
    }
    F.lathe(-0.24, 0.96, 0.02, [[0.10, 0], [0.06, 0.05], [0.19, 0.14], [0.20, 0.18]], 0, F.col('bronze'), 'bronze', { nu: 14 });
    F.cyl(-0.24, 1.13, 0.02, 0.16, 0.02, 0, F.col('clothAmber'), 'glow');
    F.cone(-0.24, 1.15, 0.02, 0.10, 0.24, 0, F.col('clothSaffron'), 'glow');
    F.lathe(0.26, 0.96, -0.02, [[0.08, 0], [0.04, 0.08], [0.07, 0.16]], 0, F.col('bronze'), 'bronze', { nu: 12 });
    F.ball(0.26, 1.24, -0.02, 0.11, F.col('courtGilt'), 'gold');
    izVassalRing(F, 0.26, 1.24, -0.02, 0.14, 0.012, 1, 0, 0, 0, 1, 0, F.col('bronze'), 'bronze', 16);
    F.lamp(-0.24, 1.28, 0.08, 0.65, 5);
  }
});
FURN({
  key: 'iziz_vassal_impluvium_pool', name: 'Teal-tiled contact-marble bath impluvium', culture: 'iziz', tier: 'court', type: 'fountain', setting: 'both',
  rooms: ['bath', 'court', 'garden'], anchor: 'floor', clearance: { front: 0.8, back: 0.6, left: 0.6, right: 0.6 },
  materials: ['stone', 'ceramic', 'glass', 'bronze', 'gold', 'cloth'], w: 2.6, d: 2.0, h: 0.64, variants: 1,
  build: function (F) {
    /* Cut-marble kerb with teal ceramic coping, corner gilt acroteria, submerged steps, bronze lion-spout & folded bath linen */
    for (const sx of [-1.14, 1.14]) F.box(sx, 0, 0, 0.32, 0.50, 2.0, 0, F.col('marbleWhite'), 'stone');
    for (const sz of [-0.84, 0.84]) F.box(0, 0, sz, 1.96, 0.50, 0.32, 0, F.col('marbleWhite'), 'stone');
    for (const sx of [-1.14, 1.14]) F.box(sx, 0.50, 0, 0.34, 0.06, 2.0, 0, F.col('ceramicTeal'), 'ceramic');
    for (const sz of [-0.84, 0.84]) F.box(0, 0.50, sz, 2.6, 0.06, 0.34, 0, F.col('ceramicTeal'), 'ceramic');
    for (const sx of [-1.14, 1.14]) for (const sz of [-0.84, 0.84]) {
      F.box(sx, 0.56, sz, 0.24, 0.04, 0.24, 0, F.col('marbleVein'), 'stone');
      F.ball(sx, 0.615, sz, 0.025, F.col('courtGilt'), 'gold');
    }
    F.box(0, 0.14, 0.48, 1.84, 0.14, 0.30, 0, F.col('ceramicTeal'), 'ceramic');
    F.box(0, 0.28, 0.62, 1.84, 0.10, 0.16, 0, F.col('marbleVein'), 'stone');
    F.box(0, 0.38, 0, 1.94, 0.06, 1.34, 0, F.col('poolWater'), 'glass');
    F.lathe(0, 0.42, -0.84, [[0.08, 0], [0.055, 0.16], [0.07, 0.22]], 0, F.col('bronze'), 'bronze', { nu: 12 });
    F.rod(0, 0.58, -0.84, 0, 0.52, -0.62, 0.024, F.col('bronze'), 'bronze');
    F.pillow(1.12, 0.59, 0.18, 0.28, 0.06, 0.42, 0.08, F.col('clothCream'), 'cloth', { side: 0.4 });
  }
});
/* The governor's bath (2026-12-08, the owner: "yes, add Iziz bath pieces"): the 'bath' programme's tub, closet and basin, and a
   bench, so an Iziz or vassal bath (Pylon's palace first) furnishes with its own pieces, not the court's pool */
FURN({
  key: 'iziz_vassal_bath_tub', name: 'Contact-marble bath tub on bronze feet', culture: 'iziz', tier: 'court', type: 'vessel', role: 'bathtub', setting: 'indoor',
  rooms: ['bath'], anchor: 'floor', clearance: { front: 0.8, left: 0.4, right: 0.4 },
  materials: ['stone', 'ceramic', 'glass', 'bronze', 'gold', 'cloth'], w: 1.9, d: 1.0, h: 0.9, variants: 1,
  build: function (F) {
    /* a marble plinth, four turned bronze feet, the tub's marble walls with a teal-tiled rim and a gilt band, the water, a
       swan-neck bronze spout on the back rim, a teal-and-gilt chevron frieze on the front and a folded towel */
    const mw = F.col('marbleWhite'), mv = F.col('marbleVein'), tl = F.col('ceramicTeal'), br = F.col('bronze'), gl = F.col('courtGilt');
    F.box(0, 0, 0, 1.9, 0.06, 1.0, 0, mv, 'stone');
    for (const sx of [-0.74, 0.74]) for (const sz of [-0.32, 0.32])
      F.lathe(sx, 0.06, sz, [[0.09, 0], [0.055, 0.04], [0.05, 0.07], [0.085, 0.1]], 0, br, 'bronze', { nu: 12 });
    F.box(0, 0.16, 0, 1.8, 0.08, 0.92, 0, mw, 'stone');
    for (const sx of [-0.82, 0.82]) F.box(sx, 0.24, 0, 0.16, 0.46, 0.92, 0, mw, 'stone');
    for (const sz of [-0.4, 0.4]) F.box(0, 0.24, sz, 1.48, 0.46, 0.12, 0, mw, 'stone');
    for (const sx of [-0.82, 0.82]) F.box(sx, 0.7, 0, 0.2, 0.05, 0.96, 0, tl, 'ceramic');
    for (const sz of [-0.42, 0.42]) F.box(0, 0.7, sz, 1.44, 0.05, 0.16, 0, tl, 'ceramic');
    F.box(0, 0.62, 0.466, 1.8, 0.04, 0.012, 0, gl, 'gold');
    F.box(0, 0.56, 0, 1.46, 0.04, 0.66, 0, F.col('poolWater'), 'glass');
    F.lathe(0, 0.75, -0.42, [[0.06, 0], [0.04, 0.04], [0.035, 0.08]], 0, br, 'bronze', { nu: 12 });
    F.tube([[0, 0.82, -0.42], [0, 0.88, -0.36], [0, 0.8, -0.28]], 0.02, br, 'bronze', { seg: 8 });
    for (const sx of [-0.09, 0.09]) F.ball(sx, 0.81, -0.42, 0.025, gl, 'gold');
    const t = F.css(tl), g2 = F.css(gl);
    F.decal(0, 0.3, 0.467, 1.2, 0.26, 0, 'iziz-vassal-bath-tub-frieze', function (g, W, H) {
      g.fillStyle = t; g.fillRect(0, 0, W, H);
      g.strokeStyle = g2; g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      g.beginPath(); for (let k = 0; k <= 12; k++) { const x = 12 + k * (W - 24) / 12; g.lineTo(x, k % 2 ? H * 0.3 : H * 0.7); } g.stroke();
    }, 'ceramic');
    F.pillow(0.8, 0.75, 0.2, 0.22, 0.05, 0.34, 0, F.col('clothCream'), 'cloth', { side: 0.4 });
  }
});
FURN({
  key: 'iziz_vassal_bath_closet', name: 'Marble water closet and bronze cistern', culture: 'iziz', tier: 'court', type: 'vessel', role: 'toilet', setting: 'indoor',
  rooms: ['bath'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['stone', 'ceramic', 'bronze', 'gold', 'hyperMahogany'], w: 0.72, d: 0.74, h: 1.56, variants: 1,
  build: function (F) {
    /* a marble back plate flush to the wall, a teal tile band, a turned bronze cistern with its downpipe and pull chain, a
       turned glazed pedestal with a mahogany seat ring, and a sun-ray panel in the plate */
    const mw = F.col('marbleWhite'), tl = F.col('ceramicTeal'), br = F.col('bronze'), gl = F.col('courtGilt');
    F.box(0, 0, -0.32, 0.7, 1.32, 0.1, 0, mw, 'stone');
    F.box(0, 1.18, -0.255, 0.7, 0.06, 0.03, 0, tl, 'ceramic');
    F.lathe(0, 1.24, -0.15, [[0, 0], [0.12, 0.02], [0.14, 0.12], [0.12, 0.28], [0, 0.3]], 0, br, 'bronze', { nu: 14 });
    F.ball(0, 1.54, -0.15, 0.02, gl, 'gold');
    F.rod(0, 1.24, -0.15, 0, 0.46, -0.15, 0.022, br, 'bronze');
    F.rod(0.14, 1.3, -0.15, 0.14, 1.0, -0.15, 0.006, br, 'bronze');
    F.ball(0.14, 0.98, -0.15, 0.025, gl, 'gold');
    F.lathe(0, 0, 0.06, [[0.2, 0], [0.15, 0.08], [0.13, 0.28], [0.19, 0.38], [0.21, 0.42]], 0, F.col('ceramicCream'), 'ceramic', { nu: 16 });
    const ring = []; for (let k = 0; k <= 16; k++) { const a = k / 16 * Math.PI * 2; ring.push([Math.sin(a) * 0.17, 0.44, 0.06 + Math.cos(a) * 0.17]); }
    F.tube(ring, 0.03, F.col('mahoganyRed'), 'mahogany', { seg: 6 });
    const t = F.css(tl), g2 = F.css(gl);
    F.decal(0, 0.66, -0.265, 0.4, 0.36, 0, 'iziz-vassal-bath-closet-sun', function (g, W, H) {
      g.fillStyle = t; g.fillRect(0, 0, W, H);
      g.strokeStyle = g2; g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      g.fillStyle = g2; g.beginPath(); g.arc(W * 0.5, H * 0.5, H * 0.16, 0, Math.PI * 2); g.fill();
      for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; g.beginPath(); g.moveTo(W * 0.5 + Math.cos(a) * H * 0.22, H * 0.5 + Math.sin(a) * H * 0.22); g.lineTo(W * 0.5 + Math.cos(a) * H * 0.38, H * 0.5 + Math.sin(a) * H * 0.38); g.stroke(); }
    }, 'ceramic');
  }
});
FURN({
  key: 'iziz_vassal_bath_basin', name: 'Teal-glazed wash basin, bronze tap and gilt mirror', culture: 'iziz', tier: 'court', type: 'vessel', role: 'washbasin', setting: 'indoor',
  rooms: ['bath', 'bedroom'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['stone', 'ceramic', 'glass', 'bronze', 'gold', 'cloth'], w: 0.86, d: 0.62, h: 1.72, variants: 1,
  build: function (F) {
    /* a marble splash plate flush to the wall with a mosaic panel, a turned teal pedestal basin, the water, a bronze swan-neck
       tap, a gilt-framed mirror with a sun finial, a towel on a bronze rail */
    const mv = F.col('marbleVein'), tl = F.col('ceramicTeal'), br = F.col('bronze'), gl = F.col('courtGilt');
    F.box(0, 0, -0.27, 0.84, 1.3, 0.08, 0, mv, 'stone');
    F.lathe(0, 0, 0, [[0.17, 0], [0.12, 0.1], [0.09, 0.55], [0.14, 0.7], [0.28, 0.8], [0.3, 0.86], [0.25, 0.86], [0.2, 0.8], [0, 0.78]], 0, tl, 'ceramic', { nu: 18 });
    F.cyl(0, 0.82, 0, 0.23, 0.02, 0, F.col('poolWater'), 'glass');
    F.tube([[0, 0.98, -0.23], [0, 1.06, -0.12], [0, 0.96, -0.04]], 0.016, br, 'bronze', { seg: 8 });
    F.rod(-0.07, 1.0, -0.22, 0.07, 1.0, -0.22, 0.009, br, 'bronze');
    const t = F.css(tl), g2 = F.css(gl), c = F.css(F.col('ceramicCream'));
    F.decal(0, 0.9, -0.225, 0.6, 0.3, 0, 'iziz-vassal-bath-basin-mosaic', function (g, W, H) {
      g.fillStyle = c; g.fillRect(0, 0, W, H);
      const n = 8, s = W / n; for (let i = 0; i < n; i++) for (let j = 0; j * s < H; j++) { g.fillStyle = (i + j) % 2 ? t : c; g.fillRect(i * s + 1, j * s + 1, s - 2, s - 2); }
      g.strokeStyle = g2; g.lineWidth = 3; g.strokeRect(3, 3, W - 6, H - 6);
    }, 'ceramic');
    F.box(0, 1.14, -0.215, 0.38, 0.42, 0.02, 0, F.col('ancientPanel'), 'glass');
    F.tube([[-0.21, 1.12, -0.2], [0.21, 1.12, -0.2], [0.21, 1.58, -0.2], [-0.21, 1.58, -0.2], [-0.21, 1.12, -0.2]], 0.018, gl, 'gold', { seg: 6 });
    F.ball(0, 1.66, -0.2, 0.055, gl, 'gold');
    F.rod(0.38, 0.72, -0.25, 0.38, 0.72, 0.1, 0.01, br, 'bronze');
    F.box(0.38, 0.46, -0.06, 0.05, 0.26, 0.24, 0, F.col('clothCream'), 'cloth');
  }
});
FURN({
  key: 'iziz_vassal_bath_bench', name: 'Marble bath bench on turned legs', culture: 'iziz', tier: 'court', type: 'bench', setting: 'indoor',
  rooms: ['bath', 'court', 'antechamber'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['stone', 'ceramic', 'gold', 'cloth'], w: 1.5, d: 0.5, h: 0.52, variants: 1,
  build: function (F) {
    /* a marble slab on two turned marble legs, a teal meander on its front edge, gilt studs, a cream cushion */
    const mw = F.col('marbleWhite'), mv = F.col('marbleVein'), gl = F.col('courtGilt');
    for (const sx of [-0.56, 0.56]) F.lathe(sx, 0, 0, [[0.12, 0], [0.08, 0.06], [0.06, 0.2], [0.09, 0.34], [0.11, 0.4]], 0, mv, 'stone', { nu: 14 });
    F.box(0, 0.4, 0, 1.5, 0.08, 0.5, 0, mw, 'stone');
    for (const sx of [-0.7, 0.7]) F.ball(sx, 0.44, 0.25, 0.02, gl, 'gold');
    const t = F.css(F.col('ceramicTeal')), g2 = F.css(gl);
    F.decal(0, 0.41, 0.255, 1.2, 0.06, 0, 'iziz-vassal-bath-bench-meander', function (g, W, H) {
      g.fillStyle = t; g.fillRect(0, 0, W, H);
      g.strokeStyle = g2; g.lineWidth = 2; g.beginPath(); for (let x = 4; x < W - 8; x += 16) { g.moveTo(x, H - 3); g.lineTo(x, 3); g.lineTo(x + 10, 3); g.lineTo(x + 10, H - 6); g.lineTo(x + 5, H - 6); } g.stroke();
    }, 'ceramic');
    F.pillow(0, 0.48, 0, 1.2, 0.04, 0.38, 0, F.col('clothCream'), 'cloth', { side: 0.4 });
  }
});
FURN({
  key: 'iziz_vassal_heliograph', name: 'Lantern-dome bronze signal heliograph', culture: 'iziz', tier: 'court', type: 'tool', setting: 'both',
  rooms: ['study', 'rooftop', 'hall'], anchor: 'floor', clearance: { front: 0.8, back: 0.8 },
  materials: ['hyperMahogany', 'bronze', 'glass', 'gold'], w: 1.16, d: 1.16, h: 1.72, variants: 1,
  build: function (F) {
    /* braced hyper-mahogany surveyor tripod with brass shoes, azimuth degree ring, shuttered mirror & sighting vane */
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3;
      F.rod(Math.cos(a) * 0.50, 0.04, Math.sin(a) * 0.50, Math.cos(a) * 0.09, 1.14, Math.sin(a) * 0.09, 0.028, F.col('mahoganyRed'), 'mahogany');
      F.cone(Math.cos(a) * 0.51, 0, Math.sin(a) * 0.51, 0.032, 0.05, 0, F.col('bronze'), 'bronze');
      const a2 = (k + 1) * F.TAU / 3;
      F.rod(Math.cos(a) * 0.30, 0.52, Math.sin(a) * 0.30, Math.cos(a2) * 0.30, 0.52, Math.sin(a2) * 0.30, 0.014, F.col('bronze'), 'bronze');
    }
    F.lathe(0, 1.12, 0, [[0.14, 0], [0.16, 0.05], [0.11, 0.11]], 0, F.col('bronze'), 'bronze', { nu: 16 });
    izVassalRing(F, 0, 1.18, 0, 0.20, 0.012, 1, 0, 0, 0, 0, 1, F.col('courtGilt'), 'gold', 20);
    F.box(0, 1.23, 0, 0.52, 0.045, 0.16, 0, F.col('bronze'), 'bronze');
    for (const sx of [-0.17, 0.17]) {
      F.box(sx, 1.275, 0, 0.04, 0.24, 0.06, 0, F.col('bronze'), 'bronze');
      const yaw = 0.32 * (sx < 0 ? 1 : -1);
      F.ell(sx, 1.50, 0, 0.15, 0.15, 0.022, yaw, F.col('courtGilt'), 'gold');
      F.ell(sx, 1.50, 0.016, 0.13, 0.13, 0.015, yaw, F.col('marbleWhite'), 'glass');
    }
    /* keying telegraph lever & front sighting arm */
    F.rod(0, 1.26, 0.08, 0, 1.44, 0.32, 0.012, F.col('bronze'), 'bronze');
    F.cyl(0, 1.44, 0.32, 0.03, 0.02, Math.PI / 2, F.col('courtGilt'), 'gold');
  }
});
FURN({
  key: 'iziz_vassal_ancient_radio', name: "Salvagers' repaired Ancient relay console", culture: 'iziz', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['study', 'workshop', 'library'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['hyperMahogany', 'plastic', 'metal', 'bronze', 'emissive'], w: 1.48, d: 0.72, h: 1.58, variants: 1,
  build: function (F) {
    /* turned hyper-mahogany console desk fitted with Ancient polymer transceiver, CRT waveform decal, battery & whip aerial */
    for (const sx of [-0.66, 0.66]) for (const sz of [-0.28, 0.28]) {
      F.lathe(sx, 0, sz, [[0.055, 0], [0.04, 0.12], [0.052, 0.42], [0.045, 0.68], [0.06, 0.74]], 0, F.col('mahoganyDark'), 'mahogany', { nu: 12 });
    }
    F.box(0, 0.74, 0, 1.48, 0.06, 0.72, 0, F.col('mahoganyRed'), 'mahogany');
    F.box(-0.20, 0.80, -0.08, 0.88, 0.50, 0.42, 0, F.col('ancientPanel'), 'plastic');
    F.box(-0.20, 1.30, -0.10, 0.84, 0.05, 0.36, 0, F.col('bronze'), 'bronze');
    const cyn = F.css(F.col('ancientCyan')), drk = F.css(F.col('ironSoot')), org = F.css(F.col('clothApricot'));
    F.decal(-0.28, 0.94, 0.135, 0.50, 0.28, 0, 'iziz-ancient-radio-scope', function (g, W, H) {
      g.fillStyle = drk; g.fillRect(0, 0, W, H);
      g.strokeStyle = cyn; g.lineWidth = 2; g.strokeRect(4, 4, W - 8, H - 8);
      g.beginPath();
      for (let x = 8; x < W - 8; x += 3) {
        const u = x / W, y = H * 0.5 + Math.sin(u * 22) * Math.sin(u * Math.PI) * H * 0.32;
        if (x === 8) g.moveTo(x, y); else g.lineTo(x, y);
      }
      g.stroke();
      g.fillStyle = org; g.fillRect(W * 0.12, H * 0.14, W * 0.22, H * 0.08);
    }, 'glow');
    for (let d = 0; d < 4; d++) F.cyl(-0.52 + d * 0.16, 0.86, 0.14, 0.028, 0.025, Math.PI / 2, F.col('bronze'), 'bronze');
    /* salvaged battery pack, braided cable & whip aerial */
    F.box(0.46, 0.80, -0.06, 0.34, 0.34, 0.34, 0, F.col('ironSoot'), 'metal');
    F.tube([[0.29, 1.04, -0.06], [0.26, 1.16, 0.04], [0.18, 1.06, -0.04]], 0.012, F.col('bronze'), 'bronze', { seg: 6 });
    F.rod(0.52, 1.14, -0.16, 0.52, 1.56, -0.16, 0.013, F.col('bronze'), 'bronze');
    F.ball(0.52, 1.56, -0.16, 0.022, F.col('ancientCyan'), 'glow');
    F.lamp(-0.24, 1.08, 0.22, 0.55, 5);
  }
});
FURN({
  key: 'iziz_vassal_kitchen_cauldron', name: 'Bronze tripod kitchen cauldron', culture: 'iziz', tier: 'common', type: 'stove', setting: 'both',
  rooms: ['kitchen', 'yard', 'tavern'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'metal', 'bronze', 'emissive', 'food', 'timber'], w: 1.14, d: 1.14, h: 1.38, variants: 1,
  build: function (F) {
    /* granite fire-ring, crossed split billets, glowing embers, wrought-iron tripod & riveted bronze cauldron */
    izVassalRing(F, 0, 0.06, 0, 0.44, 0.055, 1, 0, 0, 0, 0, 1, F.col('stoneGranite'), 'stone', 16);
    for (let b = 0; b < 3; b++) {
      const a = b * 1.05;
      F.rod(Math.cos(a) * -0.26, 0.05, Math.sin(a) * -0.26, Math.cos(a) * 0.26, 0.11, Math.sin(a) * 0.26, 0.035, F.col('timberSawnDark'), 'wood');
    }
    F.cyl(0, 0.08, 0, 0.30, 0.04, 0, F.col('clothAmber'), 'glow');
    F.cone(0, 0.12, 0, 0.16, 0.24, 0, F.col('clothSaffron'), 'glow');
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3;
      F.rod(Math.cos(a) * 0.52, 0, Math.sin(a) * 0.52, 0, 1.35, 0, 0.024, F.col('ironSoot'), 'metal');
    }
    for (let c = 0; c < 4; c++) F.cyl(0, 0.92 + c * 0.10, 0, 0.026, 0.025, c % 2 ? 0 : Math.PI / 2, F.col('ironSoot'), 'metal');
    F.lathe(0, 0.42, 0, [[0.14, 0], [0.35, 0.15], [0.37, 0.36], [0.33, 0.45], [0.36, 0.48]], 0, F.col('bronze'), 'bronze', { nu: 18 });
    izVassalRing(F, 0, 0.89, 0, 0.35, 0.012, 1, 0, 0, 0, 1, 0, F.col('ironSoot'), 'metal', 16);
    F.cyl(0, 0.85, 0, 0.30, 0.03, 0, F.col('roastMeat'), 'food');
    F.rod(0.08, 0.86, 0.04, 0.32, 1.06, 0.18, 0.012, F.col('timberSawn'), 'wood');
    F.lamp(0, 0.24, 0, 0.65, 5);
  }
});
FURN({
  key: 'iziz_vassal_roasting_spit', name: 'Banded-brick hearth roasting spit', culture: 'iziz', tier: 'common', type: 'stove', setting: 'both',
  rooms: ['kitchen', 'yard', 'tavern'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['stone', 'metal', 'emissive', 'food', 'bronze'], w: 1.68, d: 0.84, h: 1.08, variants: 1,
  build: function (F) {
    /* Dilihan banded-brick fire trough, bronze drip pan, forked iron spit dogs, crank handle & glazed joint */
    F.box(0, 0, 0, 1.58, 0.22, 0.80, 0, F.col('bandBrickRed'), 'stone');
    F.box(0, 0.11, 0, 1.60, 0.045, 0.82, 0, F.col('bandBrickYellow'), 'stone');
    F.box(0, 0.22, 0, 1.24, 0.045, 0.48, 0, F.col('clothAmber'), 'glow');
    for (let f = -2; f <= 2; f++) F.cone(f * 0.22, 0.26, (f % 2) * 0.05, 0.065, 0.13, 0, F.col('clothSaffron'), 'glow');
    F.box(0, 0.27, 0, 0.76, 0.04, 0.32, 0, F.col('bronze'), 'bronze');
    for (const sx of [-0.68, 0.68]) {
      F.box(sx, 0.22, 0, 0.06, 0.78, 0.08, 0, F.col('ironSoot'), 'metal');
      F.beam(sx, 0.22, -0.26, sx, 0.38, 0, 0.05, 0.05, F.col('ironSoot'), 'metal');
      F.beam(sx, 0.22, 0.26, sx, 0.38, 0, 0.05, 0.05, F.col('ironSoot'), 'metal');
      F.ball(sx, 1.02, 0, 0.035, F.col('bronze'), 'bronze');
    }
    F.rod(-0.80, 0.78, 0, 0.78, 0.78, 0, 0.018, F.col('ironSoot'), 'metal');
    F.tube([[0.78, 0.78, 0], [0.82, 0.78, 0], [0.82, 0.62, 0], [0.82, 0.62, 0.16]], 0.015, F.col('ironSoot'), 'metal', { seg: 6 });
    F.lathe(0, 0.78, 0, [[0.10, -0.34], [0.21, -0.14], [0.19, 0.10], [0.11, 0.32]], Math.PI / 2, F.col('roastMeat'), 'food', { nu: 14, lobes: { n: 6, amp: 0.06 } });
    F.lamp(0, 0.36, 0, 0.55, 4);
  }
});
FURN({
  key: 'iziz_vassal_cell_grate', name: 'Iron brig cell grate and door frame', culture: 'iziz', tier: 'common', type: 'screen', setting: 'indoor',
  rooms: ['cell', 'guard', 'store'], anchor: 'floor', clearance: { front: 0.6, back: 0.6 },
  materials: ['stone', 'metal', 'bronze'], w: 1.84, d: 0.28, h: 2.16, variants: 1,
  build: function (F) {
    /* rusticated granite brig threshold & jambs, riveted iron transom bars, vertical bars, wicket gate & bronze padlock */
    F.box(0, 0, 0, 1.84, 0.14, 0.26, 0, F.col('stoneGranite'), 'stone');
    for (const sx of [-0.85, 0.85]) {
      for (let b = 0; b < 5; b++) F.box(sx, 0.14 + b * 0.38, 0, 0.14 - (b % 2) * 0.015, 0.36, 0.24, 0, F.col('stoneGranite'), 'stone');
    }
    F.box(0, 2.04, 0, 1.84, 0.12, 0.26, 0, F.col('stoneGranite'), 'stone');
    for (const hy of [0.22, 0.92, 1.32, 1.94]) {
      F.box(0, hy, 0, 1.58, 0.048, 0.06, 0, F.col('ironSoot'), 'metal');
      for (let r = -4; r <= 4; r++) F.ball(r * 0.17, hy + 0.024, 0.035, 0.012, F.col('bronzeDark'), 'bronze');
    }
    for (let b = -4; b <= 4; b++) F.rod(b * 0.17, 0.14, 0, b * 0.17, 2.04, 0, 0.018, F.col('ironSoot'), 'metal');
    /* hinged meal-pass wicket and heavy bronze lockbox */
    F.box(0.08, 0.96, 0.02, 0.36, 0.34, 0.03, 0, F.col('ironSoot'), 'metal');
    F.box(0.32, 1.02, 0.04, 0.16, 0.20, 0.06, 0, F.col('bronzeDark'), 'bronze');
    izVassalRing(F, 0.32, 0.98, 0.08, 0.04, 0.010, 1, 0, 0, 0, 1, 0, F.col('bronze'), 'bronze', 12);
  }
});
FURN({
  key: 'iziz_vassal_wall_manacles', name: 'Wrought-iron cell wall manacles', culture: 'iziz', tier: 'common', type: 'tool', setting: 'indoor', task: [],
  rooms: ['cell', 'guard'], anchor: 'wall', clearance: { front: 0.5 },
  materials: ['stone', 'metal', 'bronze'], w: 0.96, d: 0.24, h: 1.46, variants: 1,
  build: function (F) {
    /* dressed granite anchor stones, bolted iron wall bar, forged ring staples, linked chains & hinged wrist/ankle cuffs */
    F.box(0, 0, -0.06, 0.96, 0.18, 0.12, 0, F.col('stoneGranite'), 'stone');
    F.box(0, 0.18, -0.09, 0.92, 1.24, 0.06, 0, F.col('stoneGranite'), 'stone');
    F.box(0, 1.18, -0.05, 0.84, 0.12, 0.045, 0, F.col('ironSoot'), 'metal');
    for (const bx of [-0.36, 0, 0.36]) F.cyl(bx, 1.24, -0.02, 0.022, 0.03, Math.PI / 2, F.col('bronzeDark'), 'bronze');
    izVassalRing(F, 0, 0.26, -0.02, 0.055, 0.012, 1, 0, 0, 0, 1, 0, F.col('ironSoot'), 'metal', 12);
    for (const sx of [-0.30, 0.30]) {
      izVassalRing(F, sx, 1.22, -0.01, 0.05, 0.012, 1, 0, 0, 0, 1, 0, F.col('ironSoot'), 'metal', 12);
      for (let l = 0; l < 5; l++) {
        const ly = 1.10 - l * 0.14, lz = 0.01 + l * 0.014;
        if (l % 2 === 0) izVassalRing(F, sx, ly, lz, 0.038, 0.009, 1, 0, 0, 0, 1, 0, F.col('ironSoot'), 'metal', 10);
        else izVassalRing(F, sx, ly, lz, 0.038, 0.009, 0, 1, 0, 0, 0, 1, F.col('ironSoot'), 'metal', 10);
      }
      izVassalRing(F, sx, 0.40, 0.08, 0.068, 0.015, 1, 0, 0, 0, 1, 0, F.col('ironSoot'), 'metal', 14);
      F.box(sx + 0.07, 0.38, 0.08, 0.04, 0.05, 0.03, 0, F.col('bronzeDark'), 'bronze');
    }
  }
});

