// ================================================================= CORE/REGION DATA — East Abyss & Yuni Emirate Tune [G data]
// Region 5 (`east_abyss`, `rmv8b6ktg4rwg` / `rmuqltx63f4do` + Yuni Valley `rmuvlpgkd7v7w`).
// Grounded on `core/simulation/PROPOSAL-EAST-ABYSS-YUNI.md`, `openworld/east-abyss/README.md`, `openworld/SITES.json`,
// and `tools/scale-model/model/src/60-settlements.js`:
// - Yuni Emirate & Locus Geomancers: `Yuni` (16,500), `Locus` (6,800), `Lower Verge` (7,200), `Bissa` (1,100),
//   `Sista Riba` (920), `Downback` (640), `Upsprings` (380, GX placed muster spring), `Quintagon Salvage` (220).
// - Autonomous Abyssal Urban Tabisti City-States & Floating Reed-Lake Villages: `Sfenops` (8,400), `Liikofi` (9,200),
//   `Tafidda` (6,500), `Middle Tabisti` (2,400), `Slice` (1,350), `Mungo` (1,950), `Furrow` (1,850), `Reed` (720) +
//   `Reed Upriver` (460), `Bir-Sakhr Reed` (580), `Braita Reed` (610), plus `The Arcades` uninhabited landmark.
// - Abyssal Trench Nomad Drovers (`Bani Ghawr`) & Lizard-Rider Outlaws (`BF-14` The Clutch / Ifrilen).
var EAST_ABYSS_TUNE = (function () {
  'use strict';
  const T = {};
  const D = 1 / 365;

  T.regionId = 'east_abyss';
  T.px = (px, py) => ({ x: (px - 1191) * 2000, z: (py - 1569) * 2000 });
  T.speed = 28;
  T.winding = 1.22;

  T.goods = {
    grain:      { unit: 'kg' },
    fruit:      { unit: 'kg' },
    dates:      { unit: 'kg' },
    fish:       { unit: 'kg' },
    meat:       { unit: 'kg' },
    dairy:      { unit: 'kg' },
    cookingoil: { unit: 'kg' },
    wine:       { unit: 'kg' },
    water:      { unit: 'l'  },
    fodder:     { unit: 'kg' },
    salt:       { unit: 'kg' },
    soda:       { unit: 'kg' },
    tea:        { unit: 'kg' },
    wool:       { unit: 'kg' },
    fibre:      { unit: 'kg' },
    hides:      { unit: 'kg' },
    mats:       { unit: 'kg' },
    cloth:      { unit: 'kg' },
    timber:     { unit: 'kg' },
    charcoal:   { unit: 'kg' },
    scrap:      { unit: 'kg' },
    alloy:      { unit: 'kg' },
    iron:       { unit: 'kg' },
    tools:      { unit: 'kg' },
    arms:       { unit: 'piece' },
    pottery:    { unit: 'kg' },
    glass:      { unit: 'kg' },
    medicine:   { unit: 'kg' },
    petroleum:  { unit: 'kg' },
    kerosene:   { unit: 'kg' },
    petrol:     { unit: 'kg' },
    lubricant:  { unit: 'kg' },
    bitumen:    { unit: 'kg' },
    explosives: { unit: 'kg' },
    powder:     { unit: 'kg' },
    coin:       { unit: 'qud' },
    relics:     { unit: 'kg' },
    books:      { unit: 'volume' },
    beasts:     { unit: 'ea' }
  };

  T.diet = {
    abyss_city: {
      grain: 145 * D, fish: 18 * D, fruit: 16 * D, meat: 22 * D, salt: 7 * D, tea: 1.8 * D,
      tools: 1.1 * D, cloth: 1.4 * D, kerosene: 1.5 * D, pottery: 1.5 * D, glass: 0.5 * D, medicine: 0.3 * D, mats: 0.8 * D, water: 17
    },
    abyss_town: {
      grain: 150 * D, fish: 16 * D, fruit: 12 * D, meat: 18 * D, salt: 7 * D, tea: 1.3 * D,
      tools: 0.9 * D, cloth: 1.1 * D, kerosene: 1.1 * D, pottery: 1.1 * D, mats: 0.7 * D, water: 16
    },
    reed_village: {
      grain: 135 * D, fish: 48 * D, salt: 6.5 * D, tea: 1.0 * D,
      tools: 0.8 * D, cloth: 1.0 * D, kerosene: 0.9 * D, pottery: 1.0 * D, water: 15
    },
    valley_village: {
      grain: 152 * D, fruit: 14 * D, meat: 16 * D, salt: 6.5 * D, tea: 1.1 * D,
      tools: 0.85 * D, cloth: 1.0 * D, kerosene: 0.9 * D, pottery: 1.0 * D, water: 15
    },
    oil_salvage_camp: {
      grain: 168 * D, meat: 20 * D, salt: 7.5 * D, tea: 1.3 * D,
      tools: 1.4 * D, cloth: 1.0 * D, kerosene: 1.2 * D, medicine: 0.25 * D, water: 18
    },
    trench_nomad: {
      grain: 140 * D, dates: 15 * D, meat: 68 * D, dairy: 64 * D, salt: 8 * D, tea: 1.1 * D,
      tools: 0.8 * D, cloth: 1.1 * D, kerosene: 0.6 * D, water: 16
    }
  };

  T.landmarks = [
    { id: 'sarcades01', name: 'The Arcades (Uninhabited Cliff Arcology Ruin)', px: 1253, py: 628, people: 0, economy: false }
  ];

  T.places = [
    // ---- Yuni Emirate (Yuni City 10,000 LORE canon + Waita Riba Valley breadbasket) & Locus Geomancers (2,650 LORE canon + rig camps) ----
    {
      id: 'ss0il0ejb7', name: 'Yuni (Capital of the Yuni Emirate, Grand Vault / Order of the Emmo & Caravan Gate City)',
      region: 'east_abyss', faction: 'yuni', kind: 'abyss_city', role: 'city',
      px: 1263, py: 1089, people: 10000, scale: 50,
      well: [2600000, 30], fodder: 65000,
      make: {
        grain: 420000, fruit: 210000, wine: 135000, cookingoil: 88000,
        cloth: 155000, tools: 145000, arms: 6800, pottery: 120000, medicine: 19000, books: 2200, coin: 48000
      },
      want: { grain: 2950, meat: 360, fish: 260, salt: 165, wool: 115, hides: 90, kerosene: 95, iron: 125, timber: 140, mats: 45 }
    },
    {
      id: 'yuni.waita_valley', name: 'Waita Riba Qanat & Date-Fan Farmsteads (Yuni Valley Rural Breadbasket)',
      region: 'east_abyss', faction: 'yuni', kind: 'valley_village', role: 'village',
      px: 1269, py: 1096, people: 8500, scale: 50,
      well: [2800000, 30], fodder: 75000,
      make: { grain: 2650000, fruit: 480000, meat: 240000, wool: 65000, hides: 48000 },
      want: { tools: 28, cloth: 32, kerosene: 24, pottery: 28, salt: 165, medicine: 6 }
    },
    {
      id: 'sx4srhrf5g', name: 'Locus (Seat of the Order of Geomancers, Starfish Vault & Master Refineries)',
      region: 'east_abyss', faction: 'geomancer', kind: 'abyss_city', role: 'city',
      px: 1267, py: 1043, people: 2650, scale: 25,
      well: [950000, 30], fodder: 28000,
      make: {
        kerosene: 215000, petrol: 88000, lubricant: 66000, bitumen: 92000, petroleum: 140000,
        explosives: 48000, powder: 32000, tools: 92000, glass: 36000
      },
      want: { grain: 1050, fish: 150, fruit: 130, meat: 170, salt: 65, cloth: 20, pottery: 18, iron: 85, scrap: 80 }
    },
    {
      id: 'locus.starfish_fields', name: 'Locus Oil-Dome & Bench Drilling Camps (lode:locus-oil Derricks)',
      region: 'east_abyss', faction: 'geomancer', kind: 'oil_salvage_camp', role: 'village',
      px: 1269, py: 1036, people: 2350, scale: 25,
      well: [680000, 25], fodder: 22000,
      make: { petroleum: 340000, bitumen: 65000, salt: 95000 },
      want: { grain: 1090, meat: 130, salt: 45, tools: 18, cloth: 12, pottery: 10, medicine: 4 }
    },
    {
      id: 'sduqx62i09', name: 'Lower Verge (Rrivar Blaca Cataract-Foot Customs, Hoist & Barge Entrepôt; 8,000 w/ Upper Verge)',
      region: 'east_abyss', faction: 'yuni', kind: 'abyss_city', role: 'city',
      px: 1268, py: 949, people: 4800, scale: 50,
      well: [1900000, 30], fodder: 42000,
      make: {
        grain: 420000, iron: 128000, tools: 92000, cloth: 62000, pottery: 54000, glass: 26000
      },
      want: { grain: 1100, fish: 260, scrap: 140, charcoal: 120, salt: 110, mats: 30, kerosene: 38, medicine: 7 }
    },
    {
      id: 'syuninrth1', name: 'Bissa (Locus Geomancer Bruk Lona Oil-and-Coal Patch)',
      region: 'east_abyss', faction: 'geomancer', kind: 'oil_salvage_camp', role: 'village',
      px: 1268, py: 994, people: 850, scale: 20,
      well: [220000, 25], fodder: 14000,
      make: { petroleum: 310000, bitumen: 85000, charcoal: 95000 },
      want: { grain: 400, meat: 48, salt: 20, tools: 7, cloth: 5, pottery: 5, medicine: 2 }
    },
    {
      id: 'sdownback1', name: 'Downback (Yuni-Locus Scarp-Wall Switchback Relay Village)',
      region: 'east_abyss', faction: 'yuni', kind: 'valley_village', role: 'hamlet',
      px: 1250, py: 1065, people: 420, scale: 15,
      well: [180000, 25], fodder: 16000,
      make: { grain: 155000, salt: 95000, fish: 34000, fruit: 26000 },
      want: { tools: 4, cloth: 4, kerosene: 3, pottery: 3, medicine: 1 }
    },
    {
      id: 'supspring1', name: 'Upsprings (Stalker-Gate Caravan Muster Spring & Gate-Gun Post)',
      region: 'east_abyss', faction: 'yuni', kind: 'valley_village', role: 'hamlet',
      px: 1280, py: 1106, people: 380, scale: 15,
      well: [340000, 30], fodder: 16000,
      make: { grain: 135000, fruit: 46000, meat: 18000 },
      want: { salt: 8, tools: 4, cloth: 4, kerosene: 3, pottery: 3, arms: 1 }
    },
    {
      id: 'sr72acbono', name: 'Sista Riba (Yuni-Tabisti River-Valley Farming & Orchard Village)',
      region: 'east_abyss', faction: 'yuni', kind: 'valley_village', role: 'hamlet',
      px: 1311, py: 982, people: 600, scale: 15,
      well: [310000, 30], fodder: 16000,
      make: { grain: 340000, fruit: 72000, fish: 42000, charcoal: 42000 },
      want: { salt: 14, tools: 5, cloth: 5, kerosene: 4, pottery: 4 }
    },
    {
      id: 'sbberbi1ny', name: 'Quintagon Salvage Camp (Licensed Arcology Structural-Alloy Cutters)',
      region: 'east_abyss', faction: 'geomancer', kind: 'oil_salvage_camp', role: 'hamlet',
      px: 1358, py: 945, people: 220, scale: 10,
      well: [65000, 20], fodder: 4500,
      make: { scrap: 92000, alloy: 18000, relics: 160 },
      want: { grain: 105, meat: 14, salt: 6, tools: 4, cloth: 3, kerosene: 2, explosives: 3 }
    },

    // ---- Autonomous Abyssal Urban Tabisti City-States & Trench Settlements ----
    {
      id: 'sn98ob5duu', name: 'Sfenops (Northern Independent Tabisti City-State)',
      region: 'east_abyss', faction: 'tabisti_sfenops', kind: 'abyss_city', role: 'city',
      px: 1282, py: 663, people: 8400, scale: 50,
      well: [2200000, 30], fodder: 44000,
      make: {
        grain: 920000, fruit: 180000, cookingoil: 64000,
        cloth: 78000, tools: 64000, pottery: 68000, glass: 18000, medicine: 7500
      },
      want: { grain: 950, fish: 360, mats: 40, salt: 155, meat: 240, kerosene: 42, iron: 45 }
    },
    {
      id: 'sdi0nzz51a', name: 'Liikofi (Southern Independent Tabisti Delta City-State)',
      region: 'east_abyss', faction: 'tabisti_liikofi', kind: 'abyss_city', role: 'city',
      px: 1316, py: 797, people: 9200, scale: 50,
      well: [2500000, 30], fodder: 48000,
      make: {
        grain: 980000, fruit: 210000,
        cloth: 92000, glass: 42000, tools: 72000, pottery: 74000, medicine: 9200
      },
      want: { grain: 1100, fish: 390, fibre: 60, mats: 45, salt: 175, meat: 260, kerosene: 48, alloy: 15 }
    },
    {
      id: 'stafidda01', name: 'Tafidda (Middle-Bench Independent Tabisti City-State)',
      region: 'east_abyss', faction: 'tabisti_tafidda', kind: 'abyss_city', role: 'city',
      px: 1293, py: 882, people: 6500, scale: 50,
      well: [1600000, 30], fodder: 36000,
      make: {
        grain: 690000, dates: 190000, wine: 85000,
        cloth: 56000, pottery: 58000, tools: 52000, salt: 165000
      },
      want: { grain: 820, fish: 290, meat: 210, mats: 32, kerosene: 34, glass: 12, medicine: 6 }
    },
    {
      id: 'smidtabis1', name: 'Middle Tabisti (Rifar al-Rih Delta Breadbasket Town)',
      region: 'east_abyss', faction: 'tabisti_liikofi', kind: 'abyss_town', role: 'village',
      px: 1311, py: 761, people: 2400, scale: 25,
      well: [780000, 30], fodder: 24000,
      make: { grain: 860000, fruit: 165000, fish: 125000, fibre: 68000 },
      want: { tools: 18, cloth: 18, kerosene: 14, pottery: 14, salt: 45, glass: 4 }
    },
    {
      id: 'sslice0001', name: 'Slice (Inhabited Cliff-Arcology Salvage & Orchard Town)',
      region: 'east_abyss', faction: 'tabisti_liikofi', kind: 'abyss_town', role: 'village',
      px: 1309, py: 949, people: 1350, scale: 25,
      well: [420000, 25], fodder: 15000,
      make: { scrap: 68000, alloy: 14000, glass: 22000, fruit: 92000, grain: 140000 },
      want: { grain: 220, fish: 45, salt: 26, cloth: 11, kerosene: 9, tools: 8, pottery: 8 }
    },
    {
      id: 's2iq6zqe2x', name: 'Furrow (Northern Trench-Floor Salt & Caravan Gateway Town)',
      region: 'east_abyss', faction: 'dasri_abyss', kind: 'abyss_town', role: 'village',
      px: 1276, py: 639, people: 1850, scale: 25,
      well: [480000, 25], fodder: 22000,
      make: { salt: 240000, dates: 145000, grain: 280000, hides: 28000, meat: 46000 },
      want: { tools: 14, cloth: 14, kerosene: 11, pottery: 11, fish: 65, mats: 8 }
    },
    {
      id: 's4xb8r0vmy', name: 'Mungo (East-Shore River-Mouth Market & Gold-Trail Town)',
      region: 'east_abyss', faction: 'dasri_abyss', kind: 'abyss_town', role: 'village',
      px: 1322, py: 828, people: 1950, scale: 25,
      well: [540000, 30], fodder: 22000,
      make: { grain: 520000, fish: 110000, dates: 120000, hides: 32000, meat: 48000 },
      want: { tools: 15, cloth: 15, kerosene: 12, pottery: 12, salt: 38, glass: 4 }
    },

    // ---- Floating Reed-Lake & Upriver Villages ----
    {
      id: 'sndrdffkyg', name: 'Reed (Northern Salt-Lake Floating & Shallows Reed Village)',
      region: 'east_abyss', faction: 'reed_lake', kind: 'reed_village', role: 'hamlet',
      px: 1280, py: 678, people: 720, scale: 15,
      well: [240000, 25], fodder: 14000,
      make: { fish: 165000, mats: 48000, grain: 72000 },
      want: { grain: 110, tools: 5, cloth: 6, kerosene: 4, pottery: 5, salt: 12 }
    },
    {
      id: 's7f7ct6r5p', name: 'Reed Upriver Fields (Fertile Fan Grain Village for Reed & Sfenops)',
      region: 'east_abyss', faction: 'reed_lake', kind: 'valley_village', role: 'hamlet',
      px: 1297, py: 683, people: 460, scale: 15,
      well: [210000, 25], fodder: 12000,
      make: { grain: 265000, fruit: 54000, meat: 18000 },
      want: { fish: 18, tools: 4, cloth: 4, kerosene: 3, pottery: 3, salt: 9 }
    },
    {
      id: 'sbirsakhr1', name: 'Bir-Sakhr Reed (Floating Reed-Lake Raft Village on -1,612 m Lake)',
      region: 'east_abyss', faction: 'reed_lake', kind: 'reed_village', role: 'hamlet',
      px: 1293, py: 727, people: 580, scale: 15,
      well: [190000, 25], fodder: 11000,
      make: { fish: 142000, mats: 42000, salt: 88000 },
      want: { grain: 215, tools: 4, cloth: 5, kerosene: 3, pottery: 4 }
    },
    {
      id: 'sbraitard1', name: 'Braita Reed (Floating Reed-Lake Raft Village on -2,339 m Lower Lake)',
      region: 'east_abyss', faction: 'reed_lake', kind: 'reed_village', role: 'hamlet',
      px: 1288, py: 969, people: 610, scale: 15,
      well: [210000, 25], fodder: 12000,
      make: { fish: 150000, mats: 44000, soda: 65000, salt: 92000 },
      want: { grain: 225, tools: 4, cloth: 5, kerosene: 4, pottery: 4 }
    },

    // ---- Abyssal Trench Nomad Drovers & Bulk Rural Countryside (`PROPOSAL-EAST-ABYSS-YUNI.md` Y1–Y3 & A1–A3: +17,320 -> 82,500) ----
    {
      id: 'ea.nomads.trench', name: 'Bani Ghawr (Abyssal Salt-Bench & Levee Camel Drovers)',
      region: 'east_abyss', faction: 'dasri_abyss', kind: 'trench_nomad', role: 'nomad', camp: true,
      px: 1298, py: 845, people: 390, scale: 15,
      well: [95000, 20], fodder: 14000,
      make: { meat: 58000, dairy: 64000, hides: 24000, wool: 22000, beasts: 78 },
      want: { grain: 145, dates: 16, salt: 9, tea: 2, tools: 3, cloth: 4, kerosene: 2 }
    },
    {
      id: 'prov.ea.yuni_sista_qanats', parent: 'sr72acbono', bulk: true,
      name: 'Y1–Y3 Sista, Braita, Bigga & Vapora Qanat Farmsteads (Yuni Emirate Rural Countryside)',
      region: 'east_abyss', faction: 'yuni', kind: 'valley_village', role: 'village',
      px: 1306, py: 986, people: 5820, scale: 350,
      well: [1650000, 20], fodder: 58000,
      make: { grain: 1380000, fruit: 260000, dates: 140000, meat: 185000, wool: 68000, charcoal: 125000 },
      want: { tools: 28, cloth: 32, kerosene: 24, pottery: 24, salt: 48, medicine: 6 }
    },
    {
      id: 'prov.ea.tabisti_deltas', parent: 'sdi0nzz51a', bulk: true,
      name: 'A1 & A3 Sarāb, Zulāl & Rīḥ Tabisti Floodplain Salt-Rice & Lac Villages',
      region: 'east_abyss', faction: 'tabisti_liikofi', kind: 'valley_village', role: 'village',
      px: 1314, py: 795, people: 7900, scale: 350,
      well: [2150000, 20], fodder: 72000,
      make: { grain: 1880000, fruit: 310000, fish: 260000, meat: 195000, fibre: 135000, timber: 160000 },
      want: { tools: 36, cloth: 42, kerosene: 32, pottery: 32, glass: 12, salt: 58, medicine: 8 }
    },
    {
      id: 'prov.ea.reed_marshes', parent: 's7f7ct6r5p', bulk: true,
      name: 'A2 Floating Mudhif Marsh-Isles & Qaṣr-Plume Upriver Steadings',
      region: 'east_abyss', faction: 'reed_lake', kind: 'reed_village', role: 'village',
      px: 1293, py: 685, people: 3600, scale: 300,
      well: [980000, 20], fodder: 36000,
      make: { grain: 640000, fish: 390000, mats: 135000, salt: 165000, soda: 85000 },
      want: { tools: 22, cloth: 24, kerosene: 18, pottery: 20 }
    }
  ];

  T.outlaws = [
    {
      id: 'BF-14', campId: 'sbf14clutch1',
      name: 'The Clutch / Ifrilen (The Ostler\'s Red-Frills Lizard-Riders)',
      region: 'east_abyss', px: 1289, py: 897, people: 230, leader: 'The Ostler',
      targets: ['road.ea.verge.tafidda', 'road.ea.tafidda.liikofi'],
      wants: ['meat', 'grain', 'salt', 'tools', 'cloth', 'arms', 'kerosene'],
      bountyIssuer: 'sduqx62i09', bountyQuud: 850
    }
  ];

  T.factions = [
    { id: 'yuni',            name: 'Yuni Emirate' },
    { id: 'geomancer',       name: 'Drilling Guild of the Geomancers (Locus)' },
    { id: 'tabisti_sfenops', name: 'Tabisti City-State of Sfenops' },
    { id: 'tabisti_liikofi', name: 'Tabisti City-State of Liikofi' },
    { id: 'tabisti_tafidda', name: 'Tabisti City-State of Tafidda' },
    { id: 'dasri_abyss',     name: 'Abyssal Dasri Caravan Towns (Furrow & Mungo)' },
    { id: 'reed_lake',       name: 'Independent Floating Reed-Lake Villages' }
  ];

  T.routes = [
    // Yuni Valley & Locus industrial corridor
    { id: 'road.ea.waita.yuni', from: 'yuni.waita_valley', to: 'ss0il0ejb7', carriers: 6, cap: 34000,
      outGoods: ['grain', 'fruit', 'meat', 'wool', 'hides'], inGoods: ['tools', 'cloth', 'pottery', 'kerosene', 'salt', 'medicine'] },
    { id: 'road.ea.starfish.locus', from: 'locus.starfish_fields', to: 'sx4srhrf5g', carriers: 5, cap: 30000,
      outGoods: ['petroleum', 'bitumen', 'salt'], inGoods: ['grain', 'meat', 'tools', 'cloth', 'pottery', 'medicine'] },
    { id: 'road.ea.yuni.downback', from: 'sdownback1', to: 'ss0il0ejb7', carriers: 3, cap: 20000,
      outGoods: ['grain', 'salt', 'fish', 'fruit'], inGoods: ['tools', 'cloth', 'pottery', 'medicine', 'kerosene'] },
    { id: 'road.ea.downback.locus', from: 'sdownback1', to: 'sx4srhrf5g', carriers: 3, cap: 20000,
      outGoods: ['grain', 'salt', 'fish'], inGoods: ['kerosene', 'tools', 'glass'] },
    { id: 'road.ea.yuni.locus', from: 'ss0il0ejb7', to: 'sx4srhrf5g', carriers: 6, cap: 32000,
      outGoods: ['grain', 'fruit', 'cloth', 'pottery', 'medicine', 'wine'], inGoods: ['kerosene', 'petrol', 'lubricant', 'explosives', 'powder', 'glass', 'tools'] },
    { id: 'road.ea.yuni.upsprings', from: 'supspring1', to: 'ss0il0ejb7', carriers: 2, cap: 16000,
      outGoods: ['grain', 'fruit', 'meat'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'salt', 'arms'] },
    { id: 'road.ea.bissa.locus', from: 'syuninrth1', to: 'sx4srhrf5g', carriers: 4, cap: 26000,
      outGoods: ['petroleum', 'bitumen', 'charcoal'], inGoods: ['grain', 'tools', 'cloth', 'pottery', 'medicine', 'salt'] },
    { id: 'road.ea.bissa.verge', from: 'syuninrth1', to: 'sduqx62i09', carriers: 4, cap: 24000,
      outGoods: ['charcoal', 'petroleum', 'kerosene'], inGoods: ['grain', 'iron', 'tools', 'cloth', 'pottery'] },
    { id: 'road.ea.locus.verge', from: 'sx4srhrf5g', to: 'sduqx62i09', carriers: 5, cap: 28000,
      outGoods: ['kerosene', 'lubricant', 'explosives', 'tools'], inGoods: ['iron', 'cloth', 'pottery', 'grain', 'fish', 'mats'] },
    { id: 'road.ea.quintagon.sista', from: 'sbberbi1ny', to: 'sr72acbono', carriers: 2, cap: 16000,
      outGoods: ['scrap', 'alloy', 'relics'], inGoods: ['grain', 'tools', 'cloth', 'kerosene', 'salt', 'explosives'] },
    { id: 'road.ea.sista.verge', from: 'sr72acbono', to: 'sduqx62i09', carriers: 3, cap: 22000,
      outGoods: ['grain', 'fruit', 'fish', 'charcoal', 'scrap', 'alloy'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'salt', 'explosives'] },
    { id: 'road.ea.braita.verge', from: 'sbraitard1', to: 'sduqx62i09', carriers: 3, cap: 18000,
      outGoods: ['fish', 'mats', 'salt', 'soda'], inGoods: ['grain', 'tools', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.ea.slice.verge', from: 'sslice0001', to: 'sduqx62i09', carriers: 3, cap: 18000,
      outGoods: ['scrap', 'alloy', 'glass', 'fruit'], inGoods: ['grain', 'cloth', 'kerosene', 'tools', 'pottery', 'salt'] },

    // Abyssal Levee Spine (Lower Verge <-> Tafidda <-> Mungo <-> Liikofi <-> Middle Tabisti <-> Bir-Sakhr <-> Reed <-> Sfenops <-> Furrow)
    { id: 'road.ea.verge.tafidda', from: 'sduqx62i09', to: 'stafidda01', carriers: 4, cap: 26000,
      outGoods: ['iron', 'tools', 'kerosene', 'glass', 'fish', 'mats'], inGoods: ['salt', 'dates', 'wine', 'cloth', 'pottery'] },
    { id: 'road.ea.tafidda.liikofi', from: 'stafidda01', to: 'sdi0nzz51a', carriers: 4, cap: 26000,
      outGoods: ['salt', 'dates', 'wine', 'kerosene'], inGoods: ['cloth', 'glass', 'medicine', 'tools', 'fish'] },
    { id: 'road.ea.mungo.liikofi', from: 's4xb8r0vmy', to: 'sdi0nzz51a', carriers: 3, cap: 22000,
      outGoods: ['grain', 'fish', 'dates', 'hides', 'meat'], inGoods: ['tools', 'cloth', 'glass', 'pottery', 'kerosene', 'salt'] },
    { id: 'road.ea.midtabis.liikofi', from: 'smidtabis1', to: 'sdi0nzz51a', carriers: 4, cap: 24000,
      outGoods: ['grain', 'fruit', 'fish', 'fibre'], inGoods: ['tools', 'cloth', 'glass', 'pottery', 'kerosene', 'salt'] },
    { id: 'road.ea.birsakhr.midtabis', from: 'sbirsakhr1', to: 'smidtabis1', carriers: 3, cap: 18000,
      outGoods: ['fish', 'mats', 'salt'], inGoods: ['grain', 'tools', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.ea.midtabis.sfenops', from: 'smidtabis1', to: 'sn98ob5duu', carriers: 4, cap: 24000,
      outGoods: ['grain', 'fruit', 'fish', 'fibre'], inGoods: ['tools', 'cloth', 'pottery', 'kerosene', 'medicine'] },
    { id: 'road.ea.reedup.reed', from: 's7f7ct6r5p', to: 'sndrdffkyg', carriers: 2, cap: 16000,
      outGoods: ['grain', 'fruit', 'meat'], inGoods: ['fish', 'tools', 'cloth', 'kerosene', 'pottery', 'salt'] },
    { id: 'road.ea.reed.sfenops', from: 'sndrdffkyg', to: 'sn98ob5duu', carriers: 3, cap: 20000,
      outGoods: ['fish', 'mats', 'grain'], inGoods: ['tools', 'cloth', 'pottery', 'kerosene', 'salt'] },
    { id: 'road.ea.furrow.sfenops', from: 's2iq6zqe2x', to: 'sn98ob5duu', carriers: 3, cap: 22000,
      outGoods: ['salt', 'dates', 'hides', 'meat'], inGoods: ['tools', 'cloth', 'pottery', 'kerosene', 'fish', 'mats'] },
    { id: 'road.ea.nomads.tafidda', from: 'ea.nomads.trench', to: 'stafidda01', carriers: 2, cap: 14000,
      outGoods: ['meat', 'dairy', 'hides', 'wool', 'beasts'], inGoods: ['grain', 'dates', 'salt', 'tools', 'cloth', 'kerosene'] },
    // Equalized East Abyss Rural Qanat, Delta & Floating-Marsh Corridors
    { id: 'road.ea.prov_sista.sista', from: 'prov.ea.yuni_sista_qanats', to: 'sr72acbono', carriers: 3, cap: 24000,
      outGoods: ['grain', 'fruit', 'dates', 'meat', 'wool', 'charcoal'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'salt'] },
    { id: 'road.ea.prov_sista.yuni', from: 'prov.ea.yuni_sista_qanats', to: 'ss0il0ejb7', carriers: 4, cap: 28000,
      outGoods: ['grain', 'fruit', 'meat', 'wool', 'charcoal'], inGoods: ['tools', 'cloth', 'pottery', 'kerosene', 'salt', 'medicine'] },
    { id: 'road.ea.prov_sista.verge', from: 'prov.ea.yuni_sista_qanats', to: 'sduqx62i09', carriers: 3, cap: 24000,
      outGoods: ['grain', 'fruit', 'meat', 'charcoal'], inGoods: ['tools', 'iron', 'cloth', 'kerosene', 'pottery', 'salt'] },
    { id: 'road.ea.prov_tabisti.liikofi', from: 'prov.ea.tabisti_deltas', to: 'sdi0nzz51a', carriers: 4, cap: 28000,
      outGoods: ['grain', 'fruit', 'fish', 'meat', 'fibre', 'timber'], inGoods: ['tools', 'cloth', 'glass', 'pottery', 'kerosene', 'salt', 'medicine'] },
    { id: 'road.ea.prov_tabisti.sfenops', from: 'prov.ea.tabisti_deltas', to: 'sn98ob5duu', carriers: 4, cap: 26000,
      outGoods: ['grain', 'fruit', 'fish', 'meat', 'fibre'], inGoods: ['tools', 'cloth', 'pottery', 'kerosene', 'salt', 'medicine'] },
    { id: 'road.ea.prov_reed.reedup', from: 'prov.ea.reed_marshes', to: 's7f7ct6r5p', carriers: 3, cap: 20000,
      outGoods: ['fish', 'mats', 'salt', 'soda'], inGoods: ['grain', 'fruit', 'tools', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.ea.prov_reed.sfenops', from: 'prov.ea.reed_marshes', to: 'sn98ob5duu', carriers: 3, cap: 24000,
      outGoods: ['fish', 'mats', 'salt', 'soda'], inGoods: ['tools', 'cloth', 'pottery', 'kerosene'] }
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
    const mfgSet = new Set(['tools', 'cloth', 'kerosene', 'pottery', 'glass', 'medicine']);

    T.places.forEach(P => {
      const p = T.px(P.px, P.py);
      const sc = P.bulk ? (o.bulkScale == null ? P.scale : o.bulkScale) : (o.scale == null ? P.scale : Math.min(o.scale, P.scale * 2));
      const diet = Object.assign({}, T.diet[P.kind]);
      const works = [
        { id: P.id + '.market', kind: 'market', name: P.name + ' bazaar', crew: Math.max(sc, Math.round(P.people * 0.08)), out: [], rate: 0 }
      ];
      let lDayEff = 0, storeEff = 15, fodEff = 0;
      if (P.well) {
        const [rawLDay, store] = P.well;
        storeEff = Math.min(store || 15, 15);
        lDayEff = Math.min(rawLDay, Math.max(5000, Math.ceil(P.people * ((diet.water || 15) + 3) * 1.2)));
        const wc = Math.max(sc, Math.round(P.people * 0.05));
        works.push({
          id: P.id + '.well', kind: 'well', name: P.name + ' wells & qanats',
          crew: wc, out: ['water'], rate: rate(lDayEff * yr, wc, sc), cap: lDayEff * storeEff,
          site: { kind: 'aquifer', amount: lDayEff * storeEff, regen: lDayEff }
        });
      }
      if (P.fodder) {
        fodEff = Math.min(P.fodder, Math.max(1000, Math.ceil(P.people * 2.0)));
        const fc = Math.max(sc, Math.round(P.people * 0.06));
        works.push({
          id: P.id + '.fodder', kind: 'fodder-yard', name: P.name + ' reed & fodder yards',
          crew: fc, out: ['fodder'], rate: rate(fodEff * yr, fc, sc), cap: fodEff * 15,
          site: { kind: 'reeds', amount: fodEff * 15, regen: fodEff }
        });
      }
      Object.keys(P.make || {}).forEach(g => {
        const perYr = P.make[g];
        const wc = Math.max(sc, Math.round(P.people * 0.08));
        works.push({
          id: P.id + '.' + g,
          kind: (g === 'grain' || g === 'fruit' || g === 'dates') ? 'abyss-fields' : 'abyss-works',
          name: P.name + ' ' + g,
          crew: wc, out: [g], rate: rate(perYr, wc, sc), cap: Math.max(5000, Math.round(perYr * 1.2))
        });
      });

      const start = {};
      Object.keys(diet).forEach(g => {
        const bufDays = (P.role !== 'city' && mfgSet.has(g) && !(P.make && P.make[g])) ? (P.bulk ? 36 : 28) : days;
        start[g] = Math.ceil(P.people * diet[g] * bufDays);
      });
      if (P.role === 'city') {
        // Cities start with lean primary-staple stocks where they rely on comparative-advantage hinterland imports
        ['grain', 'fish', 'meat', 'mats'].forEach(g => {
          if (diet[g] && ((P.make && P.make[g]) || 0) < P.people * diet[g] * yr) {
            start[g] = Math.ceil(P.people * diet[g] * 85);
          }
        });
      }
      if (P.well) start.water = lDayEff * (storeEff - 1);
      if (P.fodder) start.fodder = fodEff * 14;
      Object.keys(P.make || {}).forEach(g => {
        start[g] = Math.max(start[g] || 0, Math.round(P.make[g] * 0.16));
      });

      const spec = {
        id: P.id, parent: P.parent || undefined, bulk: !!P.bulk,
        name: P.name, region: P.region, role: P.role, camp: !!P.camp,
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
      landmarks: T.landmarks.slice(), outlawBands: T.outlaws.slice()
    };
  };

  return T;
})();
if (typeof module !== 'undefined' && module.exports) module.exports = EAST_ABYSS_TUNE;
