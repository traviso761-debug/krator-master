// ================================================================= CORE/REGION DATA — SE Desert & East Badlands Tune [G data]
// Region 3 (`sedesert`, `rmuqlrsc52nhl`) & Region 4 (`e_badlands`, `rmuqm20f95x4v`).
// Grounded on `lore/PLAN-DASRI-SPLIT.md` §4 & §4a, `kits/hullfall/PLAN.md` (`HLFIX`), `core/hamlet/ext/29v-hamlet-desert-villages.js`
// (`KHAMLET.DSV.VILLAGES`), `kits/dust-devils/PLAN.md`, `core/simulation/PROPOSAL-JABAL-EAST-NOMADS.md`, and `60-settlements.js`:
// - SE Desert (`sedesert`): Canonical `W1..W9` Free, Bowl & Izani-Dasri desert villages (`W1` Starfall, `W2` Horsewell,
//   `W3` Saltcross, `W4` Riceford, `W5` Windrock / Wadi Winda, `W6` Wagonhold, `W8` Mulberry, and **`W9` Hullfall** — the
//   700-person Station "Tooth" impact-crater scrap-industry village at `px 1204, 901`), plus `Shade`, `Wāhat al-Shamal`,
//   `Cline`, pastoralist tribes (`Bani Shamal`, `Bani Winda`), and dune raiders (`BF-12` Dust-Devils, `BF-05` Salt-Thirsters).
// - East Badlands (`e_badlands`): Cliff-hoist & high-badland summer-valley settlements (`Upper Verge`, `Rifar al-Dhahab`,
//   `Rīfar al-Qaṣr`, `Wādī al-Ṣakhr`, `Rīfar al-Milḥ`), East-of-Jabal & sulfur-flat nomads (`Ahl Sharq Jabal`, `Bani Kibrit`),
//   and canyon/rim brigands (`BF-18` Hoodoo Brigands, `BF-19` Rim-Screamers).
var DESERT_BADLANDS_TUNE = (function () {
  'use strict';
  const T = {};
  const D = 1 / 365;

  T.px = (px, py) => ({ x: (px - 1191) * 2000, z: (py - 1569) * 2000 });
  T.speed = 28;
  T.winding = 1.25;

  // Canonical `kits/hullfall` (`HLFIX`) Station "Tooth" crater village metadata (W9 Hullfall, px 1204, 901)
  T.hullfallSpec = {
    id: 'sq11desertw9',
    alias: 'hullfall',
    name: 'Hullfall',
    ownName: 'Ḥalfawl',
    freeName: 'Hałfawł',
    px: [1204, 901],
    people: 700,
    craterDiameterM: 1800,
    floorElevM: 1261,
    rimElevM: 1430,
    overhangCount: 16,
    sealedNorthCompartment: true,
    roadGapsDeg: [35, 205],
    roadLinks: ['sq11desertw3', 'sq11desertw4'],
    saltpeterSupplier: 'sq11desertw1',
    charcoalSuppliers: ['sq11desertw6', 'sr666p3u3p', 's729bdsrtd'],
    dustDevilsPeacePact: 'BF-12',
    cutPlateTonnesPerYr: 1643,
    finishedGoodsTonnesPerYr: 904
  };

  T.goods = {
    grain:        { unit: 'kg' },
    dates:        { unit: 'kg' },
    figs:         { unit: 'kg' },
    fruit:        { unit: 'kg' },
    nut:          { unit: 'kg' },
    meat:         { unit: 'kg' },
    dairy:        { unit: 'kg' },
    cookingoil:   { unit: 'kg' },
    water:        { unit: 'l'  },
    fodder:       { unit: 'kg' },
    salt:         { unit: 'kg' },
    saltpeter:    { unit: 'kg' },
    tea:          { unit: 'kg' },
    wool:         { unit: 'kg' },
    fibre:        { unit: 'kg' },
    silk:         { unit: 'kg' },
    dye:          { unit: 'kg' },
    hides:        { unit: 'kg' },
    cloth:        { unit: 'kg' },
    timber:       { unit: 'kg' },
    charcoal:     { unit: 'kg' },
    dragon_resin: { unit: 'kg' },
    sulfur:       { unit: 'kg' },
    copper:       { unit: 'kg' },
    gold:         { unit: 'kg' },
    scrap:        { unit: 'kg' },
    alloy:        { unit: 'kg' },
    iron:         { unit: 'kg' },
    tools:        { unit: 'kg' },
    arms:         { unit: 'piece' },
    casks:        { unit: 'ea' },
    glass:        { unit: 'kg' },
    pottery:      { unit: 'kg' },
    kerosene:     { unit: 'kg' },
    books:        { unit: 'volume' },
    medicine:     { unit: 'kg' },
    beasts:       { unit: 'ea' }
  };

  T.diet = {
    hoist_town: {
      grain: 145 * D, dates: 18 * D, meat: 28 * D, dairy: 24 * D, salt: 7 * D, tea: 1.8 * D,
      tools: 1.1 * D, cloth: 1.3 * D, kerosene: 1.3 * D, pottery: 1.4 * D, glass: 0.4 * D, medicine: 0.2 * D, water: 15
    },
    scrap_crater: {
      grain: 146 * D, dates: 20 * D, meat: 24 * D, dairy: 20 * D, salt: 7 * D, tea: 1.4 * D,
      charcoal: 180 * D, saltpeter: 65 * D,
      cloth: 1.2 * D, kerosene: 1.0 * D, pottery: 1.1 * D, water: 15
    },
    oasis_town: {
      grain: 140 * D, dates: 28 * D, fruit: 14 * D, meat: 24 * D, dairy: 26 * D, salt: 7 * D, tea: 1.5 * D,
      tools: 0.9 * D, cloth: 1.1 * D, kerosene: 0.9 * D, pottery: 1.2 * D, water: 15
    },
    canyon_village: {
      grain: 148 * D, dates: 20 * D, meat: 22 * D, dairy: 22 * D, salt: 7 * D, tea: 1.1 * D,
      tools: 0.85 * D, cloth: 1.0 * D, kerosene: 0.8 * D, pottery: 1.0 * D, water: 14
    },
    nomad_qabila: {
      grain: 142 * D, dates: 16 * D, meat: 72 * D, dairy: 68 * D, salt: 8 * D, tea: 1.2 * D,
      tools: 0.75 * D, cloth: 1.1 * D, kerosene: 0.5 * D, water: 15
    }
  };

  T.places = [
    // ==================== REGION 3: SE DESERT (`sedesert` — incl. canonical W1..W6, W8, W9 Hullfall) ====================
    {
      id: 'sq11desertw9', alias: 'hullfall',
      name: 'Hullfall / Ḥalfawl / Hałfawł (W9 — Station Tooth Crater Scrap-Industry Village)',
      region: 'sedesert', faction: 'dasri_free', kind: 'scrap_crater', role: 'town',
      px: 1204, py: 901, people: 700, scale: 25,
      well: [185000, 30], fodder: 10000,
      make: {
        alloy: 145000,    // non-rusting white Station hull-plate roofing sheet & shield faces
        scrap: 120000,    // cut hull ribs, bulkheads & sorted offcut plate
        tools: 68000,     // drawn hull-alloy wire, rivets & deep-well bracing
        iron: 54000,      // re-forged structural frame iron
        arms: 6400        // hull-steel blades, knives & arrowheads (incl. 30% Dust-Devils peace-pact supply)
      },
      want: { charcoal: 380, saltpeter: 140, grain: 280, dates: 45, meat: 50, dairy: 40, salt: 16, cloth: 8, pottery: 6, kerosene: 6, tea: 4 }
    },
    {
      id: 'sq11desertw8', alias: 'mulberry',
      name: 'Mulberry / Malberi (W8 — Izani-Dasri Silk, Rice, Granary & Horse-Stud Town)',
      region: 'sedesert', faction: 'iziz', kind: 'oasis_town', role: 'town',
      px: 1172, py: 974, people: 1800, scale: 25,
      well: [560000, 30], fodder: 26000,
      make: { grain: 680000, silk: 18000, fibre: 36000, dye: 16000, fruit: 125000, cookingoil: 34000, dates: 72000, beasts: 140 },
      want: { tools: 16, iron: 10, alloy: 12, cloth: 14, kerosene: 11, salt: 38, pottery: 11, glass: 4 }
    },
    {
      id: 'sq11desertw6', alias: 'wagonhold',
      name: 'Wagonhold / Guagonolda (W6 — Bruk Loña Last Wagon Stage, Two Serais & Toll Gate)',
      region: 'sedesert', faction: 'iziz', kind: 'canyon_village', role: 'village',
      px: 1240, py: 960, people: 1100, scale: 20,
      well: [410000, 30], fodder: 20000,
      make: { charcoal: 165000, timber: 110000, grain: 340000, fruit: 85000, dates: 58000, beasts: 85 },
      want: { tools: 10, alloy: 8, cloth: 9, kerosene: 7, salt: 22, pottery: 7, glass: 3 }
    },
    {
      id: 'sq11desertw4', alias: 'riceford',
      name: 'Riceford / Rraisforda (W4 — Rrivar Blaca Irrigated Rice Paddies & Izani Wagon Post)',
      region: 'sedesert', faction: 'iziz', kind: 'oasis_town', role: 'village',
      px: 1184, py: 935, people: 950, scale: 25,
      well: [420000, 30], fodder: 18000,
      make: { grain: 420000, dates: 145000, dragon_resin: 28000, meat: 44000, dairy: 48000 },
      want: { tools: 10, alloy: 10, iron: 6, cloth: 8, kerosene: 7, salt: 22, pottery: 7 }
    },
    {
      id: 'sq11desertw3', alias: 'saltcross',
      name: 'Saltcross / Sawłtk\'raas / Bi\'r al-Malāḥa (W3 — 48 km² Playa Winter Salt-Train Base)',
      region: 'sedesert', faction: 'dasri_free', kind: 'canyon_village', role: 'hamlet',
      px: 1243, py: 844, people: 480, scale: 15,
      well: [165000, 25], fodder: 11000,
      make: { salt: 185000, sulfur: 42000, grain: 110000, hides: 18000, wool: 16000 },
      want: { tools: 6, alloy: 6, arms: 2, cloth: 5, kerosene: 4, pottery: 4, tea: 3 }
    },
    {
      id: 'sq11desertw1', alias: 'starfall',
      name: 'Starfall / Staarfawł / Qaṣr al-Kawkab (W1 — Caliche Saltpeter, Horses & Meteoric Iron)',
      region: 'sedesert', faction: 'dasri_free', kind: 'canyon_village', role: 'hamlet',
      px: 1270, py: 745, people: 450, scale: 15,
      well: [175000, 25], fodder: 12000,
      make: { saltpeter: 155000, iron: 26000, charcoal: 68000, beasts: 90, grain: 115000, nut: 36000, wool: 20000 },
      want: { tools: 6, alloy: 5, arms: 2, cloth: 5, kerosene: 4, salt: 14, pottery: 4, tea: 3 }
    },
    {
      id: 'sq11desertw2', alias: 'horsewell',
      name: 'Horsewell / Hurswał / Bi\'r al-Ṣafā (W2 — Neutral Water-Truce Steppe Horse Springs)',
      region: 'sedesert', faction: 'dasri_free', kind: 'canyon_village', role: 'hamlet',
      px: 1190, py: 671, people: 450, scale: 15,
      well: [195000, 25], fodder: 13000,
      make: { beasts: 115, dairy: 44000, meat: 38000, wool: 22000, grain: 120000, dates: 76000 },
      want: { tools: 5, cloth: 5, kerosene: 4, salt: 12, pottery: 4 }
    },
    {
      id: 'sq11desertw5', alias: 'windrock',
      name: 'Windrock / Wadi Winda / Windruq (W5 — Walled Bowl Dasri Oasis & Dust-Devils Fence)',
      region: 'sedesert', faction: 'iziz', kind: 'canyon_village', role: 'hamlet', walled: true,
      px: 1172, py: 1042, people: 450, scale: 15,
      well: [180000, 25], fodder: 11000,
      make: { dates: 115000, figs: 54000, grain: 115000, dragon_resin: 14000, beasts: 65 },
      want: { salt: 12, tools: 4, cloth: 4, kerosene: 3, pottery: 3, meat: 24, dairy: 24 }
    },
    {
      id: 'slfozs6c7z', name: 'Shade / Al-Ẓill (Northern Canyon Khanate & Contraband Bazaar)',
      region: 'sedesert', faction: 'dasri_free', kind: 'oasis_town', role: 'village',
      px: 1085, py: 683, people: 920, scale: 20,
      well: [310000, 30], fodder: 16000,
      make: { dates: 150000, grain: 160000, dragon_resin: 28000, hides: 24000, fruit: 32000 },
      want: { tools: 8, cloth: 8, kerosene: 6, salt: 20, pottery: 6, tea: 5 }
    },
    {
      id: 'swahatsham', name: 'Wāhat al-Shamal (Northern Free Dasri Oasis Market Village)',
      region: 'sedesert', faction: 'dasri_free', kind: 'canyon_village', role: 'hamlet',
      px: 1165, py: 652, people: 850, scale: 20,
      well: [250000, 25], fodder: 14000,
      make: { dates: 140000, grain: 155000, salt: 95000, wool: 22000 },
      want: { tools: 7, cloth: 7, kerosene: 5, pottery: 5, tea: 4 }
    },
    {
      id: 'sr666p3u3p', name: 'Cline / Al-Munḥadar (Abyss-Brow Desert Village)',
      region: 'sedesert', faction: 'dasri_free', kind: 'canyon_village', role: 'hamlet',
      px: 1225, py: 646, people: 740, scale: 20,
      well: [190000, 25], fodder: 12000,
      make: { grain: 130000, hides: 26000, dragon_resin: 22000, charcoal: 56000, dates: 48000 },
      want: { tools: 6, cloth: 6, kerosene: 5, salt: 16, pottery: 4 }
    },
    {
      id: 'sed.nomads.shamal', name: 'Bani Shamal (High Red-Desert Camel & Strider Qabīla)',
      region: 'sedesert', faction: 'dasri_free', kind: 'nomad_qabila', role: 'nomad', camp: true,
      px: 1135, py: 735, people: 480, scale: 20,
      well: [110000, 20], fodder: 16000,
      make: { meat: 68000, dairy: 76000, wool: 34000, hides: 26000, beasts: 95, dragon_resin: 11000 },
      want: { grain: 175, dates: 20, salt: 12, tea: 3, tools: 4, cloth: 5, kerosene: 2 }
    },
    {
      id: 'sed.nomads.winda', name: 'Bani Winda (Red-Mesa & Winda Bench Transhumant Pastoralists)',
      region: 'sedesert', faction: 'dasri_free', kind: 'nomad_qabila', role: 'nomad', camp: true,
      px: 1145, py: 1015, people: 360, scale: 15,
      well: [90000, 20], fodder: 13000,
      make: { meat: 54000, dairy: 62000, wool: 28000, hides: 19000, beasts: 72 },
      want: { grain: 135, dates: 16, salt: 9, tea: 2, tools: 3, cloth: 4, kerosene: 2 }
    },
    // Bulk Rural & Confederate Nomad Countryside (`PROPOSAL-JABAL-EAST-NOMADS.md` §4.3 N1, N2 & VIIIb: +46,780 -> 56,510)
    {
      id: 'prov.sed.n1_steppe', parent: 'sq11desertw2', bulk: true,
      name: 'N1 Āl al-Ẓill & Banū Bālm Northern Canyon Hamlets & 195 Steppe Qabā\'il',
      region: 'sedesert', faction: 'dasri_free', kind: 'nomad_qabila', role: 'nomad', camp: true,
      px: 1184, py: 676, people: 16000, scale: 400,
      well: [4200000, 20], fodder: 180000,
      make: {
        grain: 2450000, dates: 340000, meat: 1480000, dairy: 1380000,
        wool: 280000, hides: 195000, saltpeter: 180000, dragon_resin: 45000, beasts: 680
      },
      want: { tools: 36, cloth: 42, kerosene: 24, salt: 65, pottery: 28, tea: 14 }
    },
    {
      id: 'prov.sed.n2_caliche', parent: 'sq11desertw3', bulk: true,
      name: 'N2 Banū Layl & Āl al-Milḥ Central Wadi Wells & 250 Chakipunku Salt-Train Qabā\'il',
      region: 'sedesert', faction: 'dasri_free', kind: 'nomad_qabila', role: 'nomad', camp: true,
      px: 1248, py: 838, people: 19200, scale: 400,
      well: [4800000, 20], fodder: 210000,
      make: {
        grain: 2900000, dates: 380000, meat: 1750000, dairy: 1640000,
        salt: 520000, saltpeter: 460000, sulfur: 110000, wool: 330000, hides: 240000, beasts: 840
      },
      want: { tools: 44, alloy: 28, arms: 12, cloth: 48, kerosene: 28, pottery: 30, tea: 16 }
    },
    {
      id: 'prov.sed.viiib_oases', parent: 'sq11desertw8', bulk: true,
      name: 'VIIIb-N Blaca–Mulberry Cfa Farmsteads, Cistern Posts & 60 Bowl-Dasri Bands',
      region: 'sedesert', faction: 'iziz', kind: 'oasis_town', role: 'village',
      px: 1177, py: 968, people: 7380, scale: 350,
      well: [2100000, 20], fodder: 85000,
      make: {
        grain: 1480000, dates: 280000, fruit: 240000, meat: 260000, dairy: 270000,
        fibre: 85000, silk: 24000, dye: 28000, charcoal: 140000
      },
      want: { tools: 32, alloy: 22, cloth: 34, kerosene: 22, salt: 55, pottery: 24, glass: 8 }
    },
    {
      id: 'prov.sed.bowl_bedouin', parent: 'sq11desertw5', bulk: true,
      name: 'VIIIb-S & Winda-Rim Western Bowl-Dasri Bands & Bruk-Cedra Hamlets',
      region: 'sedesert', faction: 'iziz', kind: 'nomad_qabila', role: 'nomad', camp: true,
      px: 1167, py: 1037, people: 4200, scale: 350,
      well: [1200000, 20], fodder: 55000,
      make: {
        grain: 680000, dates: 195000, figs: 68000, meat: 390000, dairy: 370000,
        wool: 110000, hides: 78000, dragon_resin: 36000, beasts: 220
      },
      want: { tools: 22, cloth: 24, kerosene: 16, salt: 38, pottery: 16, tea: 8 }
    },

    // ==================== REGION 4: EAST BADLANDS (`e_badlands` — Rim Hoist & N3/N4 High Badland Valleys) ====================
    {
      id: 'eb.upper_verge', name: 'Upper Verge / Al-Ḥāffa al-\'Ulyā (Cataract-Brow Hoist & Iziz Customs City; 8,000 w/ Lower Verge)',
      region: 'e_badlands', faction: 'iziz', kind: 'hoist_town', role: 'town',
      px: 1263, py: 946, people: 3200, scale: 25,
      well: [780000, 30], fodder: 32000,
      make: {
        tools: 95000,     // wheelwrights, hoist-smiths & farriers serving N1-N4 & VIIIb countryside
        cloth: 82000,     // badland wool-looms & striped tent-cloth works
        casks: 9500,      // pinyon/cottonwood caravan cooperage
        pottery: 64000,   // painted-clay water jars
        kerosene: 58000,  // rim lamp-oil depot & blending works
        glass: 18000,     // lantern & hoist-gauge glass
        medicine: 4200
      },
      want: { grain: 1650, dates: 220, meat: 380, dairy: 340, timber: 260, charcoal: 220, wool: 340, hides: 220, salt: 110, tea: 30 }
    },
    {
      id: 's729bdsrtd', name: 'Rifar al-Dhahab (East-Rim Gold-Placer & Ponderosa Canyon Town)',
      region: 'e_badlands', faction: 'dasri_east', kind: 'oasis_town', role: 'village',
      px: 1333, py: 886, people: 1150, scale: 25,
      well: [290000, 25], fodder: 15000,
      make: { gold: 42, copper: 38000, timber: 95000, grain: 185000, charcoal: 82000 },
      want: { tools: 11, cloth: 10, kerosene: 8, salt: 24, pottery: 7, tea: 6 }
    },
    {
      id: 'eb.rifar_qasr', name: 'Rīfar al-Qaṣr (Northern Painted-Badlands Rim Fortress & Sulfur Post)',
      region: 'e_badlands', faction: 'dasri_east', kind: 'canyon_village', role: 'hamlet',
      px: 1319, py: 676, people: 760, scale: 20,
      well: [195000, 25], fodder: 12000,
      make: { sulfur: 44000, timber: 68000, grain: 135000, wool: 18000, hides: 16000 },
      want: { tools: 6, cloth: 6, kerosene: 5, salt: 16, pottery: 4, tea: 3 }
    },
    {
      id: 'eb.wadi_sakhr', name: 'Wādī al-Ṣakhr (Banū Ṣakhr High-Badland Copper, Woad-Dye & Summer Maṣyaf Village)',
      region: 'e_badlands', faction: 'dasri_east', kind: 'canyon_village', role: 'hamlet',
      px: 1353, py: 732, people: 540, scale: 15,
      well: [155000, 25], fodder: 11000,
      make: { copper: 44000, dye: 19000, charcoal: 54000, wool: 24000, grain: 115000 },
      want: { tools: 5, cloth: 5, kerosene: 4, salt: 14, pottery: 4, tea: 3 }
    },
    {
      id: 'eb.rifar_milh', name: 'Rīfar al-Milḥ (High-Badland Gold-Placer, Pinyon & Timber Maṣyaf Hamlet)',
      region: 'e_badlands', faction: 'dasri_east', kind: 'canyon_village', role: 'hamlet',
      px: 1372, py: 773, people: 460, scale: 15,
      well: [140000, 25], fodder: 10000,
      make: { gold: 26, nut: 42000, timber: 72000, charcoal: 52000, grain: 105000 },
      want: { tools: 4, cloth: 4, kerosene: 3, salt: 12, pottery: 3, tea: 2 }
    },
    {
      id: 'eb.nomads.jabal_east', name: 'Ahl Sharq Jabal (East-of-Jabal Scarp & Badland Transhumant Tribes)',
      region: 'e_badlands', faction: 'dasri_east', kind: 'nomad_qabila', role: 'nomad', camp: true,
      px: 1295, py: 1045, people: 520, scale: 20,
      well: [120000, 20], fodder: 18000,
      make: { meat: 74000, dairy: 84000, wool: 38000, hides: 28000, beasts: 108 },
      want: { grain: 190, dates: 22, salt: 12, tea: 3, tools: 4, cloth: 5, kerosene: 2 }
    },
    {
      id: 'eb.nomads.danakil', name: 'Bani Kibrit (Northern Badland Sulfur-Flat & Sagebrush Drovers)',
      region: 'e_badlands', faction: 'dasri_free', kind: 'nomad_qabila', role: 'nomad', camp: true,
      px: 1238, py: 590, people: 340, scale: 15,
      well: [85000, 20], fodder: 12000,
      make: { sulfur: 32000, salt: 54000, meat: 48000, dairy: 52000, wool: 24000, beasts: 64 },
      want: { grain: 125, dates: 14, tea: 2, tools: 3, cloth: 4, kerosene: 1 }
    },
    // Bulk High-Badland Pastoral Confederations & Rim Farmsteads (`PROPOSAL-JABAL-EAST-NOMADS.md` §4.3 N3, N4 & Verge Rim: +35,050 -> 42,020)
    {
      id: 'prov.eb.n3_qasr_sakhr', parent: 'eb.rifar_qasr', bulk: true,
      name: 'N3 Banū Qaṣr & Banū Ṣakhr High-Badland Maṣyaf Confederations & 8 Kishlak Hamlets',
      region: 'e_badlands', faction: 'dasri_east', kind: 'nomad_qabila', role: 'nomad', camp: true,
      px: 1325, py: 684, people: 18250, scale: 400,
      well: [4600000, 20], fodder: 205000,
      make: {
        grain: 2780000, dates: 340000, meat: 1680000, dairy: 1560000,
        wool: 420000, hides: 260000, copper: 115000, dye: 48000, sulfur: 95000, timber: 180000, beasts: 760
      },
      want: { tools: 42, cloth: 46, kerosene: 28, salt: 68, pottery: 30, tea: 15 }
    },
    {
      id: 'prov.eb.n4_dhahab', parent: 's729bdsrtd', bulk: true,
      name: 'N4 Banū Dhahab Gold-Wash Hamlets & 235 High-Pasture Caravan Qabā\'il',
      region: 'e_badlands', faction: 'dasri_east', kind: 'nomad_qabila', role: 'nomad', camp: true,
      px: 1329, py: 891, people: 14800, scale: 400,
      well: [3800000, 20], fodder: 170000,
      make: {
        grain: 2260000, dates: 285000, meat: 1360000, dairy: 1280000,
        wool: 340000, hides: 215000, gold: 85, copper: 78000, timber: 165000, charcoal: 145000, beasts: 620
      },
      want: { tools: 38, cloth: 42, kerosene: 26, salt: 58, pottery: 26, tea: 14 }
    },
    {
      id: 'prov.eb.verge_bench', parent: 'eb.upper_verge', bulk: true,
      name: 'Upper Verge & Loña Rim Cistern Farmsteads & Hoist-Teamster Villages',
      region: 'e_badlands', faction: 'iziz', kind: 'canyon_village', role: 'village',
      px: 1258, py: 948, people: 2000, scale: 250,
      well: [560000, 20], fodder: 24000,
      make: { grain: 420000, dates: 85000, meat: 92000, dairy: 88000, charcoal: 120000, timber: 95000 },
      want: { tools: 18, cloth: 18, kerosene: 14, pottery: 14, glass: 6, salt: 24 }
    }
  ];

  T.outlaws = [
    {
      id: 'BF-12', campId: 'sbf12winter1', summerCampId: 'sbf12summer1',
      name: 'The Dust-Devils (Old Woman Crow & Laughs-at-Walls\' Free Dasri Raiders; peace pact w/ Hullfall)',
      region: 'sedesert', px: 1103, py: 1061, summerPx: [1199, 995], people: 210, leader: 'Old Woman Crow',
      spares: ['sq11desertw9', 'slfozs6c7z'],
      targets: ['road.db.w8.w5', 'road.db.w8.w4', 'road.db.w6.verge'],
      wants: ['beasts', 'arms', 'iron', 'cloth', 'grain', 'dates'],
      bountyIssuer: 'eb.upper_verge', bountyQuud: 640
    },
    {
      id: 'BF-05', campId: 'sbf05culv001',
      name: 'The Salt-Thirsters (Dry-Tongue\'s Storm-Culvert Dune Raiders)',
      region: 'sedesert', px: 1149, py: 1142, people: 165, leader: 'Dry-Tongue',
      targets: ['road.db.w8.w5', 'road.db.winda.w5'],
      wants: ['water', 'salt', 'grain', 'dates', 'beasts'],
      bountyIssuer: 'sa5o6dvjdv', bountyQuud: 580
    },
    {
      id: 'BF-18', campId: 'eb.bandits.hoodoo',
      name: 'Painted-Scarp Hoodoo Brigands (Badland Slot-Canyon Outlaws)',
      region: 'e_badlands', px: 1254, py: 805, people: 175, leader: 'Red-Chalk Tariq',
      targets: ['road.db.w3.verge', 'road.db.w1.w3'],
      wants: ['grain', 'sulfur', 'tools', 'cloth', 'kerosene'],
      bountyIssuer: 'eb.upper_verge', bountyQuud: 540
    },
    {
      id: 'BF-19', campId: 'eb.bandits.screamers',
      name: 'Outer-Rim Screamer Reivers (Feral Gorge Raider Pack)',
      region: 'e_badlands', px: 1352, py: 785, people: 140, leader: 'Shriek-Jaw',
      targets: ['road.db.dhahab.verge', 'road.db.qasr.dhahab'],
      wants: ['meat', 'grain', 'gold', 'tools', 'beasts'],
      bountyIssuer: 'eb.upper_verge', bountyQuud: 720
    }
  ];

  T.factions = [
    { id: 'iziz',       name: 'Empire of Iziz (Desert Highway Oases)' },
    { id: 'yuni',       name: 'Yuni Emirate (Upper Verge Hoist Authority)' },
    { id: 'dasri_free', name: 'Free Dasri Qabā\'il (Nomad Country & Hullfall Crater)' },
    { id: 'dasri_east', name: 'East-of-Jabal & Rim Dasri Confederations' }
  ];

  T.routes = [
    // Hullfall (W9, px 1204,901) crater-wall road gaps: 35 deg NE <-> Saltcross (W3), Starfall (W1 saltpeter) & Wagonhold (W6 charcoal), 205 deg SW <-> Riceford (W4)
    { id: 'road.db.w4.hullfall', from: 'sq11desertw4', to: 'sq11desertw9', carriers: 4, cap: 24000,
      outGoods: ['grain', 'dates', 'meat', 'dairy', 'cloth', 'pottery', 'kerosene'],
      inGoods: ['alloy', 'scrap', 'tools', 'iron', 'arms'] },
    { id: 'road.db.w3.hullfall', from: 'sq11desertw3', to: 'sq11desertw9', carriers: 4, cap: 24000,
      outGoods: ['salt', 'saltpeter', 'grain', 'tea'],
      inGoods: ['alloy', 'scrap', 'tools', 'iron', 'arms'] },
    { id: 'road.db.w1.hullfall', from: 'sq11desertw1', to: 'sq11desertw9', carriers: 4, cap: 22000,
      outGoods: ['saltpeter', 'charcoal', 'nut', 'grain'],
      inGoods: ['alloy', 'scrap', 'tools', 'arms'] },
    { id: 'road.db.w6.hullfall', from: 'sq11desertw6', to: 'sq11desertw9', carriers: 3, cap: 22000,
      outGoods: ['charcoal', 'grain', 'fruit', 'dates', 'cloth', 'kerosene'],
      inGoods: ['alloy', 'scrap', 'tools', 'iron', 'arms'] },

    // Southern imperial highway & hoist comparative-advantage spine (Mulberry W8 -> Riceford W4 -> Wagonhold W6 -> Upper Verge)
    { id: 'road.db.w6.verge', from: 'sq11desertw6', to: 'eb.upper_verge', carriers: 4, cap: 24000,
      outGoods: ['grain', 'fruit', 'timber', 'dates', 'charcoal', 'alloy', 'scrap'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'glass', 'casks', 'salt'] },
    { id: 'road.db.w4.w6', from: 'sq11desertw4', to: 'sq11desertw6', carriers: 4, cap: 24000,
      outGoods: ['grain', 'dates', 'dragon_resin', 'meat', 'dairy', 'alloy'], inGoods: ['charcoal', 'tools', 'cloth', 'kerosene', 'pottery', 'salt'] },
    { id: 'road.db.w4.verge', from: 'sq11desertw4', to: 'eb.upper_verge', carriers: 4, cap: 24000,
      outGoods: ['grain', 'dates', 'dragon_resin', 'meat', 'dairy'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'glass', 'salt'] },
    { id: 'road.db.w8.w4', from: 'sq11desertw8', to: 'sq11desertw4', carriers: 4, cap: 24000,
      outGoods: ['grain', 'silk', 'fibre', 'dye', 'fruit', 'cookingoil', 'beasts'], inGoods: ['tools', 'alloy', 'iron', 'cloth', 'kerosene', 'salt', 'pottery', 'dates'] },
    { id: 'road.db.w8.w5', from: 'sq11desertw8', to: 'sq11desertw5', carriers: 3, cap: 18000,
      outGoods: ['grain', 'fruit', 'tools', 'cloth', 'kerosene', 'salt', 'pottery'], inGoods: ['dates', 'figs', 'dragon_resin', 'beasts'] },
    { id: 'road.db.winda.w5', from: 'sed.nomads.winda', to: 'sq11desertw5', carriers: 2, cap: 14000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'beasts'], inGoods: ['grain', 'dates', 'salt', 'tools', 'cloth', 'kerosene'] },
    { id: 'road.db.winda.w8', from: 'sed.nomads.winda', to: 'sq11desertw8', carriers: 2, cap: 14000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'beasts'], inGoods: ['grain', 'tools', 'cloth', 'salt', 'kerosene'] },

    // Mid & North Free Dasri chain (Starfall W1 saltpeter -> Saltcross W3 -> Hullfall W9 & Upper Verge; Horsewell W2, Wāhat, Shade, Cline)
    { id: 'road.db.w3.verge', from: 'sq11desertw3', to: 'eb.upper_verge', carriers: 3, cap: 20000,
      outGoods: ['sulfur', 'salt', 'hides', 'wool', 'alloy'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'grain', 'tea'] },
    { id: 'road.db.w1.w3', from: 'sq11desertw1', to: 'sq11desertw3', carriers: 4, cap: 22000,
      outGoods: ['saltpeter', 'iron', 'charcoal', 'nut', 'wool', 'beasts'], inGoods: ['salt', 'alloy', 'tools', 'arms', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.db.w2.w1', from: 'sq11desertw2', to: 'sq11desertw1', carriers: 2, cap: 16000,
      outGoods: ['dates', 'grain', 'dairy', 'beasts'], inGoods: ['saltpeter', 'tools', 'cloth', 'kerosene', 'salt', 'pottery'] },
    { id: 'road.db.wahat.w2', from: 'swahatsham', to: 'sq11desertw2', carriers: 2, cap: 16000,
      outGoods: ['salt', 'dates', 'wool'], inGoods: ['beasts', 'tools', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.db.shade.wahat', from: 'slfozs6c7z', to: 'swahatsham', carriers: 2, cap: 16000,
      outGoods: ['dragon_resin', 'dates', 'hides'], inGoods: ['salt', 'tools', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.db.w2.cline', from: 'sq11desertw2', to: 'sr666p3u3p', carriers: 2, cap: 14000,
      outGoods: ['dates', 'grain', 'salt', 'tools', 'cloth', 'kerosene'], inGoods: ['charcoal', 'dragon_resin', 'hides'] },
    { id: 'road.db.shamal.shade', from: 'sed.nomads.shamal', to: 'slfozs6c7z', carriers: 2, cap: 14000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'beasts', 'dragon_resin'], inGoods: ['grain', 'dates', 'salt', 'tools', 'cloth'] },
    { id: 'road.db.shamal.w4', from: 'sed.nomads.shamal', to: 'sq11desertw4', carriers: 2, cap: 16000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'beasts'], inGoods: ['grain', 'tools', 'cloth', 'kerosene', 'salt'] },

    // East Badlands High Valleys & Rim (Rifar al-Dhahab, Rīfar al-Qaṣr, Wādī al-Ṣakhr, Rīfar al-Milḥ & Nomads)
    { id: 'road.db.dhahab.verge', from: 's729bdsrtd', to: 'eb.upper_verge', carriers: 3, cap: 20000,
      outGoods: ['gold', 'copper', 'timber', 'charcoal', 'dye'], inGoods: ['grain', 'tools', 'cloth', 'kerosene', 'pottery', 'salt'] },
    { id: 'road.db.qasr.dhahab', from: 'eb.rifar_qasr', to: 's729bdsrtd', carriers: 2, cap: 16000,
      outGoods: ['sulfur', 'wool', 'hides'], inGoods: ['tools', 'cloth', 'kerosene', 'salt', 'pottery'] },
    { id: 'road.db.sakhr.qasr', from: 'eb.wadi_sakhr', to: 'eb.rifar_qasr', carriers: 2, cap: 15000,
      outGoods: ['copper', 'dye', 'charcoal', 'wool'], inGoods: ['tools', 'cloth', 'kerosene', 'salt', 'pottery'] },
    { id: 'road.db.sakhr.milh', from: 'eb.wadi_sakhr', to: 'eb.rifar_milh', carriers: 2, cap: 14000,
      outGoods: ['copper', 'dye', 'wool'], inGoods: ['gold', 'nut', 'timber', 'tools', 'salt'] },
    { id: 'road.db.milh.dhahab', from: 'eb.rifar_milh', to: 's729bdsrtd', carriers: 2, cap: 15000,
      outGoods: ['gold', 'nut', 'timber', 'charcoal'], inGoods: ['grain', 'tools', 'cloth', 'kerosene', 'salt', 'pottery'] },
    { id: 'road.db.jabaleast.verge', from: 'eb.nomads.jabal_east', to: 'eb.upper_verge', carriers: 3, cap: 18000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'beasts'], inGoods: ['grain', 'dates', 'salt', 'tools', 'cloth', 'kerosene'] },
    { id: 'road.db.danakil.cline', from: 'eb.nomads.danakil', to: 'sr666p3u3p', carriers: 2, cap: 14000,
      outGoods: ['sulfur', 'salt', 'meat', 'dairy', 'wool', 'beasts'], inGoods: ['grain', 'dates', 'tools', 'cloth'] },

    // Equalized SE Desert & East Badlands Rural / Nomad Countryside Corridors (N1..N4 & VIIIb)
    { id: 'road.db.prov_n1.w2', from: 'prov.sed.n1_steppe', to: 'sq11desertw2', carriers: 3, cap: 24000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'saltpeter', 'beasts'], inGoods: ['dates', 'salt', 'tools', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.db.prov_n1.shade', from: 'prov.sed.n1_steppe', to: 'slfozs6c7z', carriers: 3, cap: 24000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'dragon_resin', 'beasts'], inGoods: ['dates', 'salt', 'tools', 'cloth', 'kerosene', 'tea'] },
    { id: 'road.db.prov_n1.verge', from: 'prov.sed.n1_steppe', to: 'eb.upper_verge', carriers: 4, cap: 28000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'saltpeter', 'beasts'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'salt', 'tea'] },
    { id: 'road.db.prov_n2.w3', from: 'prov.sed.n2_caliche', to: 'sq11desertw3', carriers: 3, cap: 24000,
      outGoods: ['salt', 'saltpeter', 'sulfur', 'meat', 'wool', 'hides'], inGoods: ['tools', 'alloy', 'arms', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.db.prov_n2.hullfall', from: 'prov.sed.n2_caliche', to: 'sq11desertw9', carriers: 3, cap: 24000,
      outGoods: ['saltpeter', 'salt', 'meat', 'dairy', 'grain'], inGoods: ['alloy', 'scrap', 'tools', 'iron', 'arms'] },
    { id: 'road.db.prov_n2.verge', from: 'prov.sed.n2_caliche', to: 'eb.upper_verge', carriers: 4, cap: 28000,
      outGoods: ['salt', 'saltpeter', 'sulfur', 'meat', 'dairy', 'wool', 'hides'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'tea'] },
    { id: 'road.db.prov_viiib.w8', from: 'prov.sed.viiib_oases', to: 'sq11desertw8', carriers: 3, cap: 24000,
      outGoods: ['grain', 'fruit', 'fibre', 'silk', 'dye', 'charcoal'], inGoods: ['tools', 'alloy', 'cloth', 'kerosene', 'salt', 'pottery'] },
    { id: 'road.db.prov_viiib.verge', from: 'prov.sed.viiib_oases', to: 'eb.upper_verge', carriers: 3, cap: 26000,
      outGoods: ['grain', 'dates', 'fruit', 'meat', 'dairy', 'charcoal'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'glass', 'salt'] },
    { id: 'road.db.prov_bowl.w5', from: 'prov.sed.bowl_bedouin', to: 'sq11desertw5', carriers: 3, cap: 20000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'dates', 'dragon_resin', 'beasts'], inGoods: ['salt', 'tools', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.db.prov_n3.qasr', from: 'prov.eb.n3_qasr_sakhr', to: 'eb.rifar_qasr', carriers: 3, cap: 24000,
      outGoods: ['wool', 'meat', 'dairy', 'hides', 'copper', 'dye', 'sulfur', 'timber'], inGoods: ['tools', 'cloth', 'kerosene', 'salt', 'pottery', 'tea'] },
    { id: 'road.db.prov_n3.verge', from: 'prov.eb.n3_qasr_sakhr', to: 'eb.upper_verge', carriers: 4, cap: 28000,
      outGoods: ['wool', 'meat', 'dairy', 'hides', 'copper', 'dye', 'timber', 'beasts'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'salt', 'tea'] },
    { id: 'road.db.prov_n4.dhahab', from: 'prov.eb.n4_dhahab', to: 's729bdsrtd', carriers: 3, cap: 24000,
      outGoods: ['wool', 'meat', 'dairy', 'hides', 'gold', 'copper', 'timber', 'charcoal'], inGoods: ['tools', 'cloth', 'kerosene', 'salt', 'pottery', 'tea'] },
    { id: 'road.db.prov_n4.verge', from: 'prov.eb.n4_dhahab', to: 'eb.upper_verge', carriers: 4, cap: 28000,
      outGoods: ['wool', 'meat', 'dairy', 'hides', 'gold', 'timber', 'charcoal', 'beasts'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'salt', 'tea'] },
    { id: 'road.db.prov_verge.verge', from: 'prov.eb.verge_bench', to: 'eb.upper_verge', carriers: 3, cap: 22000,
      outGoods: ['grain', 'dates', 'meat', 'dairy', 'charcoal', 'timber'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'glass', 'salt'] }
  ];

  T.valley = function (o) {
    o = o || {};
    const yr = 365;
    const days = o.days == null ? 400 : o.days;
    const scaleDef = o.scale == null ? 25 : o.scale;

    const rate = (perYr, crew, sc) => {
      const eff = Math.max(1, Math.round(crew / sc)) * sc;
      return perYr / (eff * yr * 12);
    };

    const S = [];
    const byId = {};
    const mfgSet = new Set(['tools', 'cloth', 'kerosene', 'pottery', 'glass', 'medicine', 'casks']);

    T.places.forEach(P => {
      const p = T.px(P.px, P.py);
      const sc = P.bulk ? (o.bulkScale == null ? P.scale : o.bulkScale) : (o.scale == null ? P.scale : Math.min(o.scale, P.scale * 2));
      const diet = Object.assign({}, T.diet[P.kind]);
      const works = [
        { id: P.id + '.market', kind: 'market', name: P.name + ' market', crew: Math.max(sc, Math.round(P.people * 0.08)), out: [], rate: 0 }
      ];
      let lDayEff = 0, storeEff = 15, fodEff = 0;
      if (P.well) {
        const [rawLDay, store] = P.well;
        storeEff = Math.min(store || 15, 15);
        lDayEff = Math.min(rawLDay, Math.max(4000, Math.ceil(P.people * ((diet.water || 15) + 3) * 1.2)));
        const wc = Math.max(sc, Math.round(P.people * 0.06));
        works.push({
          id: P.id + '.well', kind: 'well', name: P.name + ' springs & cisterns',
          crew: wc, out: ['water'], rate: rate(lDayEff * yr, wc, sc), cap: lDayEff * storeEff,
          site: { kind: 'aquifer', amount: lDayEff * storeEff, regen: lDayEff }
        });
      }
      if (P.fodder) {
        fodEff = Math.min(P.fodder, Math.max(800, Math.ceil(P.people * 2.0)));
        const fc = Math.max(sc, Math.round(P.people * 0.08));
        works.push({
          id: P.id + '.fodder', kind: 'fodder-yard', name: P.name + ' fodder browse',
          crew: fc, out: ['fodder'], rate: rate(fodEff * yr, fc, sc), cap: fodEff * 15,
          site: { kind: 'reeds', amount: fodEff * 15, regen: fodEff }
        });
      }
      Object.keys(P.make || {}).forEach(g => {
        const perYr = P.make[g];
        const wc = Math.max(sc, Math.round(P.people * 0.1));
        works.push({
          id: P.id + '.' + g,
          kind: (g === 'grain' || g === 'dates' || g === 'figs' || g === 'fruit') ? 'oasis-gardens' : 'desert-works',
          name: P.name + ' ' + g,
          crew: wc, out: [g], rate: rate(perYr, wc, sc), cap: Math.max(3000, Math.round(perYr * 1.2))
        });
      });

      const start = {};
      Object.keys(diet).forEach(g => {
        const bufDays = (P.role !== 'town' && mfgSet.has(g) && !(P.make && P.make[g])) ? (P.bulk ? 36 : 30) : days;
        start[g] = Math.ceil(P.people * diet[g] * bufDays);
      });
      if (P.id === 'eb.upper_verge') {
        start.grain = Math.ceil(P.people * diet.grain * 90);
        start.meat = Math.ceil(P.people * diet.meat * 90);
        start.dairy = Math.ceil(P.people * diet.dairy * 90);
      }
      if (P.id === 'sq11desertw9') {
        // Hullfall (`W9`, 700 smiths & haulers in the 1.8 km Station crater): starts under `want: 40` days on food,
        // `charcoal`, and `saltpeter` so caravans immediately haul cutting-lance `saltpeter` (from Starfall W1),
        // `charcoal` (from Wagonhold W6), and oasis food (from Riceford W4) into the crater and leave heavy with hull plate!
        ['grain', 'dates', 'meat', 'dairy', 'charcoal', 'saltpeter'].forEach(g => {
          start[g] = Math.ceil(P.people * diet[g] * 28);
        });
        ['salt', 'tea', 'cloth', 'kerosene', 'pottery'].forEach(g => {
          start[g] = Math.ceil(P.people * diet[g] * 32);
        });
      }
      if (P.well) start.water = lDayEff * (storeEff - 1);
      if (P.fodder) start.fodder = fodEff * 14;
      Object.keys(P.make || {}).forEach(g => {
        start[g] = Math.max(start[g] || 0, Math.round(P.make[g] * 0.18));
      });

      const spec = {
        id: P.id, alias: P.alias || undefined, parent: P.parent || undefined, bulk: !!P.bulk,
        name: P.name, region: P.region, role: P.role,
        camp: !!P.camp, walled: !!P.walled,
        faction: P.faction, people: P.people, x: p.x, z: p.z, scale: sc,
        eats: diet, keepDays: 18, start: start, works: works
      };
      S.push(spec);
      byId[P.id] = spec;
    });

    const roads = T.routes.map(R => {
      const A = byId[R.from], B = byId[R.to];
      const km = Math.max(10, Math.hypot(A.x - B.x, A.z - B.z) / 1000 * T.winding);
      const mins = Math.max(240, Math.round(km / T.speed * 1440));
      const pSrc = T.places.find(x => x.id === R.from);
      const pDst = T.places.find(x => x.id === R.to);
      const exp = {};
      if (pSrc && pSrc.want) exp[R.from] = Object.assign({}, pSrc.want);
      if (pDst && pDst.want) exp[R.to] = Object.assign({}, pDst.want);
      return {
        id: R.id, from: R.from, to: R.to, km: Math.round(km), minutes: mins,
        cap: R.cap, carriers: R.carriers,
        stagger: Math.max(180, Math.round(mins * 2 / Math.max(1, R.carriers))),
        want: 40, keep: 18,
        goods: { [R.from]: R.outGoods.slice(), [R.to]: R.inGoods.slice() },
        expect: exp
      };
    });

    const fIds = T.factions.map(f => f.id);
    const rels = [];
    fIds.forEach(a => fIds.forEach(b => { if (a !== b) rels.push({ a, b, stance: 'friendly' }); }));

    return {
      seed: 20261229, scale: scaleDef, start: 0,
      goods: T.goods, factions: T.factions, relations: rels,
      settlements: S, roads: roads, transfers: [],
      outlawBands: T.outlaws.slice(),
      hullfallSpec: T.hullfallSpec
    };
  };

  return T;
})();
if (typeof module !== 'undefined' && module.exports) module.exports = DESERT_BADLANDS_TUNE;
