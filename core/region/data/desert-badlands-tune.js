// ================================================================= CORE/REGION DATA — SE Desert & East Badlands Tune [G data]
// Region 3 (`sedesert`, `rmuqlrsc52nhl`) & Region 4 (`e_badlands`, `rmuqm20f95x4v`).
// Grounded on `core/simulation/PROPOSAL-JABAL-EAST-NOMADS.md`, `openworld/TRADE-SCOPE.md` §13, `biomes/sedesert/`,
// `biomes/ebadlands/`, and `tools/scale-model/model/src/60-settlements.js`:
// - SE Desert (`sedesert`): Imperial & Free Dasri highway oases (`W4` Rrivar Blaca, `W8` Bruk Green-Bench, `W5` Wadi Winda,
//   `Shade`, `Wāhat al-Shamal`, `W2` Bi'r al-Safa, `Cline`), pastoralist tribes (`Bani Shamal`, `Bani Winda`), and dune raiders
//   (`BF-12` Dust-Devils, `BF-05` Salt-Thirsters).
// - East Badlands (`e_badlands`): Cliff-hoist & painted-canyon settlements (`Upper Verge`, `W6` Bruk Lona, `W3` Bi'r al-Malaha,
//   `W1` Qasr al-Kawkab, `Rifar al-Dhahab`, `Rifar al-Qasr`), East-of-Jabal & Danakil sulfur nomads (`Ahl Sharq Jabal`,
//   `Bani Kibrit`), and canyon/rim brigands (`BF-18` Hoodoo Brigands, `BF-19` Rim-Screamers).
var DESERT_BADLANDS_TUNE = (function () {
  'use strict';
  const T = {};
  const D = 1 / 365;

  T.px = (px, py) => ({ x: (px - 1191) * 2000, z: (py - 1569) * 2000 });
  T.speed = 28;
  T.winding = 1.25;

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
    tea:          { unit: 'kg' },
    wool:         { unit: 'kg' },
    hides:        { unit: 'kg' },
    cloth:        { unit: 'kg' },
    timber:       { unit: 'kg' },
    charcoal:     { unit: 'kg' },
    dragon_resin: { unit: 'kg' },
    sulfur:       { unit: 'kg' },
    copper:       { unit: 'kg' },
    gold:         { unit: 'kg' },
    iron:         { unit: 'kg' },
    tools:        { unit: 'kg' },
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
    // ==================== REGION 3: SE DESERT (`sedesert`) ====================
    {
      id: 'sq11desertw8', name: 'W8 / Qaryat al-Khaḍrā\' (Bruk Green-Bench Upland Farming Town)',
      region: 'sedesert', faction: 'iziz', kind: 'oasis_town', role: 'village',
      px: 1172, py: 974, people: 1650, scale: 25,
      well: [520000, 30], fodder: 24000,
      make: { grain: 620000, fruit: 145000, cookingoil: 38000, wool: 26000, dates: 72000 },
      want: { tools: 14, cloth: 12, kerosene: 10, salt: 35, pottery: 10, glass: 4 }
    },
    {
      id: 'sq11desertw4', name: 'W4 / Al-Bayḍā\' (Rrivar Blaca Canyon Oasis Market)',
      region: 'sedesert', faction: 'iziz', kind: 'oasis_town', role: 'village',
      px: 1184, py: 935, people: 1450, scale: 25,
      well: [460000, 30], fodder: 22000,
      make: { grain: 390000, dates: 165000, dragon_resin: 34000, meat: 48000, dairy: 54000 },
      want: { tools: 12, cloth: 10, kerosene: 9, salt: 30, pottery: 8 }
    },
    {
      id: 'sq11desertw5', name: 'W5 / Wadi Winda (Walled Winda Riba Garden Oasis & Caravan Halt)',
      region: 'sedesert', faction: 'iziz', kind: 'canyon_village', role: 'hamlet',
      px: 1176, py: 1040, people: 450, scale: 15,
      well: [180000, 25], fodder: 11000,
      make: { dates: 110000, figs: 52000, grain: 115000, dragon_resin: 12000 },
      want: { salt: 12, tools: 4, cloth: 4, kerosene: 3, pottery: 3, meat: 24, dairy: 24 }
    },
    {
      id: 'slfozs6c7z', name: 'Shade / Al-Ẓill (Northern Spring-Head Oasis Town)',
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
      id: 'sq11desertw2', name: 'W2 / Bi\'r al-Safa (Spring-Line Desert Oasis Village)',
      region: 'sedesert', faction: 'dasri_free', kind: 'canyon_village', role: 'hamlet',
      px: 1190, py: 671, people: 620, scale: 15,
      well: [210000, 25], fodder: 12000,
      make: { grain: 145000, dates: 92000, wool: 18000, dairy: 28000 },
      want: { tools: 5, cloth: 5, kerosene: 4, salt: 14, pottery: 4 }
    },
    {
      id: 'sr666p3u3p', name: 'Cline / Al-Munḥadar (Abyss-Brow Desert Village)',
      region: 'sedesert', faction: 'dasri_free', kind: 'canyon_village', role: 'hamlet',
      px: 1225, py: 646, people: 740, scale: 20,
      well: [190000, 25], fodder: 12000,
      make: { grain: 130000, hides: 26000, dragon_resin: 22000, charcoal: 38000, dates: 48000 },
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

    // ==================== REGION 4: EAST BADLANDS (`e_badlands`) ====================
    {
      id: 'eb.upper_verge', name: 'Upper Verge / Al-Ḥāffa al-\'Ulyā (Cataract-Brow Hoist & Iziz Customs City; 8,000 w/ Lower Verge)',
      region: 'e_badlands', faction: 'iziz', kind: 'hoist_town', role: 'town',
      px: 1263, py: 946, people: 3200, scale: 25,
      well: [780000, 30], fodder: 32000,
      make: {
        tools: 48000,     // wheelwrights, hoist-smiths & farriers
        cloth: 34000,     // badland wool-looms & tent-cloth works
        casks: 6200,      // pinyon/cottonwood caravan cooperage
        pottery: 28000,   // painted-clay water jars
        kerosene: 26000,  // rim lamp-oil depot & blending works
        glass: 9000,      // lantern & hoist-gauge glass
        medicine: 2800
      },
      want: { grain: 1080, dates: 120, meat: 185, dairy: 170, timber: 110, charcoal: 80, wool: 70, hides: 50, salt: 64, tea: 18 }
    },
    {
      id: 'sq11desertw6', name: 'W6 / Wādī Lūna (Bruk Lona Cottonwood Canyon Farming Village)',
      region: 'e_badlands', faction: 'iziz', kind: 'canyon_village', role: 'hamlet',
      px: 1240, py: 960, people: 950, scale: 20,
      well: [380000, 30], fodder: 18000,
      make: { grain: 360000, fruit: 95000, timber: 85000, dates: 64000, charcoal: 34000 },
      want: { tools: 8, cloth: 8, kerosene: 6, salt: 20, pottery: 6, glass: 2 }
    },
    {
      id: 'sq11desertw3', name: 'W3 / Bi\'r al-Malaha (Mid-Badlands Sulfur-Flat & Wadi Oasis)',
      region: 'e_badlands', faction: 'dasri_free', kind: 'canyon_village', role: 'hamlet',
      px: 1243, py: 844, people: 680, scale: 15,
      well: [175000, 25], fodder: 11000,
      make: { sulfur: 58000, salt: 110000, grain: 115000, hides: 18000, wool: 16000 },
      want: { tools: 6, cloth: 6, kerosene: 4, pottery: 4, tea: 3 }
    },
    {
      id: 'sq11desertw1', name: 'W1 / Qasr al-Kawkab (West-Rim Scarp Ksar & Pinyon Market)',
      region: 'e_badlands', faction: 'dasri_free', kind: 'canyon_village', role: 'hamlet',
      px: 1270, py: 745, people: 820, scale: 20,
      well: [210000, 25], fodder: 13000,
      make: { grain: 145000, nut: 48000, wool: 24000, charcoal: 46000, hides: 20000 },
      want: { tools: 7, cloth: 7, kerosene: 5, salt: 18, pottery: 5, tea: 4 }
    },
    {
      id: 's729bdsrtd', name: 'Rifar al-Dhahab (East-Rim Gold-Placer & Ponderosa Canyon Town)',
      region: 'e_badlands', faction: 'dasri_east', kind: 'oasis_town', role: 'village',
      px: 1333, py: 886, people: 1150, scale: 25,
      well: [290000, 25], fodder: 15000,
      make: { gold: 42, copper: 38000, timber: 95000, grain: 185000, charcoal: 52000 },
      want: { tools: 11, cloth: 10, kerosene: 8, salt: 24, pottery: 7, tea: 6 }
    },
    {
      id: 'eb.rifar_qasr', name: 'Rifar al-Qasr (Northern Painted-Badlands Rim Fortress & Sulfur Post)',
      region: 'e_badlands', faction: 'dasri_east', kind: 'canyon_village', role: 'hamlet',
      px: 1319, py: 676, people: 760, scale: 20,
      well: [195000, 25], fodder: 12000,
      make: { sulfur: 44000, timber: 68000, grain: 135000, wool: 18000, hides: 16000 },
      want: { tools: 6, cloth: 6, kerosene: 5, salt: 16, pottery: 4, tea: 3 }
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
    }
  ];

  T.outlaws = [
    {
      id: 'BF-12', campId: 'sbf12winter1', summerCampId: 'sbf12summer1',
      name: 'The Dust-Devils (Old Woman Crow\'s Sky-Island & Dry-Range Highwaymen)',
      region: 'sedesert', px: 1103, py: 1061, summerPx: [1199, 995], people: 210, leader: 'Old Woman Crow',
      targets: ['road.db.w8.w5', 'road.db.w8.w4'],
      wants: ['grain', 'water', 'cloth', 'tools', 'kerosene', 'dates'],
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
    { id: 'dasri_free', name: 'Free Dasri Qabā\'il (Nomad Country)' },
    { id: 'dasri_east', name: 'East-of-Jabal & Rim Dasri Confederations' }
  ];

  T.routes = [
    // Southern imperial highway & hoist comparative-advantage spine
    { id: 'road.db.w6.verge', from: 'sq11desertw6', to: 'eb.upper_verge', carriers: 4, cap: 24000,
      outGoods: ['grain', 'fruit', 'timber', 'dates', 'charcoal'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'glass', 'casks', 'salt'] },
    { id: 'road.db.w4.w6', from: 'sq11desertw4', to: 'sq11desertw6', carriers: 4, cap: 24000,
      outGoods: ['grain', 'dates', 'dragon_resin', 'meat', 'dairy'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'salt'] },
    { id: 'road.db.w4.verge', from: 'sq11desertw4', to: 'eb.upper_verge', carriers: 4, cap: 24000,
      outGoods: ['grain', 'dates', 'dragon_resin', 'meat', 'dairy'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'glass', 'salt'] },
    { id: 'road.db.w8.w4', from: 'sq11desertw8', to: 'sq11desertw4', carriers: 4, cap: 24000,
      outGoods: ['grain', 'fruit', 'cookingoil', 'wool'], inGoods: ['tools', 'cloth', 'kerosene', 'salt', 'pottery', 'dates'] },
    { id: 'road.db.w8.w5', from: 'sq11desertw8', to: 'sq11desertw5', carriers: 3, cap: 18000,
      outGoods: ['grain', 'fruit', 'tools', 'cloth', 'kerosene', 'salt', 'pottery'], inGoods: ['dates', 'figs', 'dragon_resin'] },
    { id: 'road.db.winda.w5', from: 'sed.nomads.winda', to: 'sq11desertw5', carriers: 2, cap: 14000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'beasts'], inGoods: ['grain', 'dates', 'salt', 'tools', 'cloth', 'kerosene'] },
    { id: 'road.db.winda.w8', from: 'sed.nomads.winda', to: 'sq11desertw8', carriers: 2, cap: 14000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'beasts'], inGoods: ['grain', 'tools', 'cloth', 'salt', 'kerosene'] },
    // Mid & North Badlands / Desert oasis chain
    { id: 'road.db.w3.verge', from: 'sq11desertw3', to: 'eb.upper_verge', carriers: 3, cap: 20000,
      outGoods: ['sulfur', 'salt', 'hides', 'wool'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery', 'grain', 'tea'] },
    { id: 'road.db.w1.w3', from: 'sq11desertw1', to: 'sq11desertw3', carriers: 3, cap: 18000,
      outGoods: ['nut', 'charcoal', 'wool', 'hides'], inGoods: ['salt', 'tools', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.db.w2.w1', from: 'sq11desertw2', to: 'sq11desertw1', carriers: 2, cap: 16000,
      outGoods: ['dates', 'grain', 'dairy'], inGoods: ['tools', 'cloth', 'kerosene', 'salt', 'pottery'] },
    { id: 'road.db.wahat.w2', from: 'swahatsham', to: 'sq11desertw2', carriers: 2, cap: 16000,
      outGoods: ['salt', 'dates', 'wool'], inGoods: ['tools', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.db.shade.wahat', from: 'slfozs6c7z', to: 'swahatsham', carriers: 2, cap: 16000,
      outGoods: ['dragon_resin', 'dates', 'hides'], inGoods: ['salt', 'tools', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.db.w2.cline', from: 'sq11desertw2', to: 'sr666p3u3p', carriers: 2, cap: 14000,
      outGoods: ['dates', 'grain', 'salt', 'tools', 'cloth', 'kerosene'], inGoods: ['charcoal', 'dragon_resin', 'hides'] },
    { id: 'road.db.shamal.shade', from: 'sed.nomads.shamal', to: 'slfozs6c7z', carriers: 2, cap: 14000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'beasts', 'dragon_resin'], inGoods: ['grain', 'dates', 'salt', 'tools', 'cloth'] },
    { id: 'road.db.shamal.w4', from: 'sed.nomads.shamal', to: 'sq11desertw4', carriers: 2, cap: 16000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'beasts'], inGoods: ['grain', 'tools', 'cloth', 'kerosene', 'salt'] },
    // East Rim & Nomads
    { id: 'road.db.dhahab.verge', from: 's729bdsrtd', to: 'eb.upper_verge', carriers: 3, cap: 20000,
      outGoods: ['gold', 'copper', 'timber', 'charcoal'], inGoods: ['grain', 'tools', 'cloth', 'kerosene', 'pottery', 'salt'] },
    { id: 'road.db.qasr.dhahab', from: 'eb.rifar_qasr', to: 's729bdsrtd', carriers: 2, cap: 16000,
      outGoods: ['sulfur', 'wool', 'hides'], inGoods: ['tools', 'cloth', 'kerosene', 'salt', 'pottery'] },
    { id: 'road.db.jabaleast.verge', from: 'eb.nomads.jabal_east', to: 'eb.upper_verge', carriers: 3, cap: 18000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'beasts'], inGoods: ['grain', 'dates', 'salt', 'tools', 'cloth', 'kerosene'] },
    { id: 'road.db.danakil.cline', from: 'eb.nomads.danakil', to: 'sr666p3u3p', carriers: 2, cap: 14000,
      outGoods: ['sulfur', 'salt', 'meat', 'dairy', 'wool', 'beasts'], inGoods: ['grain', 'dates', 'tools', 'cloth'] }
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
      const sc = o.scale == null ? P.scale : Math.min(o.scale, P.scale * 2);
      const diet = Object.assign({}, T.diet[P.kind]);
      const works = [
        { id: P.id + '.market', kind: 'market', name: P.name + ' market', crew: Math.max(sc, Math.round(P.people * 0.08)), out: [], rate: 0 }
      ];
      if (P.well) {
        const [lDay, store] = P.well;
        const wc = Math.max(sc, Math.round(P.people * 0.06));
        works.push({
          id: P.id + '.well', kind: 'well', name: P.name + ' springs & cisterns',
          crew: wc, out: ['water'], rate: rate(lDay * yr, wc, sc), cap: lDay * store,
          site: { kind: 'aquifer', amount: lDay * store, regen: lDay }
        });
      }
      if (P.fodder) {
        const fc = Math.max(sc, Math.round(P.people * 0.08));
        works.push({
          id: P.id + '.fodder', kind: 'fodder-yard', name: P.name + ' fodder browse',
          crew: fc, out: ['fodder'], rate: rate(P.fodder * yr, fc, sc), cap: P.fodder * 60,
          site: { kind: 'reeds', amount: P.fodder * 60, regen: P.fodder }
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
        const bufDays = (P.role !== 'town' && mfgSet.has(g) && !(P.make && P.make[g])) ? 30 : days;
        start[g] = Math.ceil(P.people * diet[g] * bufDays);
      });
      if (P.id === 'eb.upper_verge') {
        start.grain = Math.ceil(P.people * diet.grain * 90);
        start.meat = Math.ceil(P.people * diet.meat * 90);
        start.dairy = Math.ceil(P.people * diet.dairy * 90);
      }
      if (P.well) start.water = P.well[0] * 10;
      if (P.fodder) start.fodder = P.fodder * 15;
      Object.keys(P.make || {}).forEach(g => {
        start[g] = Math.max(start[g] || 0, Math.round(P.make[g] * 0.18));
      });

      const spec = {
        id: P.id, name: P.name, region: P.region, role: P.role, camp: !!P.camp,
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
      outlawBands: T.outlaws.slice()
    };
  };

  return T;
})();
if (typeof module !== 'undefined' && module.exports) module.exports = DESERT_BADLANDS_TUNE;
