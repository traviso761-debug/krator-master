// ================================================================= CORE/REGION DATA — SE Basins & Kyrene's Fall Tune [G data]
// Region 2 (`se_basins`): Loom Chasms (`rmvraoas90co7`), The Slabfields (`rmvmidbasin101`), Siphon Pits (`rmvra9zogfm9t`),
// Kyrene's Fall (`The Hulk`) & Ricochet Peaks (`rmwvsvyf1iqzg`).
// Grounded on `openworld/se-basins/PLAN.md`, `openworld/se-basins/settlements.json`, `openworld/kyrene-fall/PLAN.md`,
// and `openworld/kyrene-fall/PLAN-DARLING.md`:
// - Darling (`sc3dsw9tjl` / `kf-darling`, pop. 2,000): grows ~2/3 (~63.3%) of its own staple food (`sweet_potato` + `grain`)
//   using semi-functional Ancient atmospheric water collection & hulk end-cap terrace irrigation, houses the multi-storey
//   Yuni Ranger HQ, exports recovered hull `scrap`, `iron`, `tools`, `alloy`, and `relics`, and imports ~1/3 food &
//   specialist supplies from Ostrukh-on-Water, Spindle Fan, and the Yuni Emirate caravan network.
// - Comparative-advantage trade between Darling, agricultural breadbaskets (`Ostrukh-on-Water`, `Spindle Fan`), extraction
//   camps (`Pit-Head 04` `machine_wax`, `The Leaner`, Ricochet claims, `Singing Gjar Quartz`), border fort (`The Sill`),
//   Slabfield nomads, and outlaw bands (`BF-16` The Halves / Ranjos, `BF-17` The Skippers).
var SE_BASINS_TUNE = (function () {
  'use strict';
  const T = {};
  const D = 1 / 365;

  T.regionId = 'se_basins';
  T.px = (px, py) => ({ x: (px - 1191) * 2000, z: (py - 1569) * 2000 });
  T.speed = 26;
  T.winding = 1.24;

  T.goods = {
    grain:        { unit: 'kg' },
    sweet_potato: { unit: 'kg' },
    fish:         { unit: 'kg' },
    meat:         { unit: 'kg' },
    dairy:        { unit: 'kg' },
    dates:        { unit: 'kg' },
    water:        { unit: 'l'  },
    fodder:       { unit: 'kg' },
    salt:         { unit: 'kg' },
    tea:          { unit: 'kg' },
    charcoal:     { unit: 'kg' },
    wool:         { unit: 'kg' },
    fibre:        { unit: 'kg' },
    hides:        { unit: 'kg' },
    cloth:        { unit: 'kg' },
    copper:       { unit: 'kg' },
    scrap:        { unit: 'kg' },
    iron:         { unit: 'kg' },
    alloy:        { unit: 'kg' },
    tools:        { unit: 'kg' },
    arms:         { unit: 'piece' },
    relics:       { unit: 'kg' },
    crystal:      { unit: 'kg' },
    glass:        { unit: 'kg' },
    sulfur:       { unit: 'kg' },
    machine_wax:  { unit: 'kg' },
    kerosene:     { unit: 'kg' },
    lubricant:    { unit: 'kg' },
    explosives:   { unit: 'kg' },
    medicine:     { unit: 'kg' },
    pottery:      { unit: 'kg' },
    almanacs:     { unit: 'ea' },
    candles:      { unit: 'kg' },
    beasts:       { unit: 'ea' }
  };

  // Darling staple food budget: 110 kg grain + 70 kg sweet_potato = 180 kg/person/yr (360,000 kg/yr for 2,000 people).
  // Darling local harvest: 140,000 kg sweet_potato + 88,000 kg grain = 228,000 kg/yr = 63.33% (~2/3) local food share!
  T.diet = {
    darling_hub: {
      grain: 110 * D, sweet_potato: 70 * D, meat: 16 * D, fish: 8 * D, salt: 6.5 * D, tea: 1.8 * D,
      tools: 1.1 * D, cloth: 1.2 * D, kerosene: 1.4 * D, medicine: 0.25 * D, charcoal: 16 * D, water: 15
    },
    basin_farm: {
      grain: 130 * D, sweet_potato: 45 * D, fish: 12 * D, salt: 6 * D, tea: 1.2 * D,
      tools: 0.9 * D, cloth: 1.0 * D, kerosene: 0.9 * D, pottery: 1.2 * D, water: 14
    },
    basin_camp: {
      grain: 155 * D, sweet_potato: 30 * D, salt: 7 * D, tea: 1.4 * D,
      tools: 1.5 * D, cloth: 0.9 * D, kerosene: 1.2 * D, medicine: 0.2 * D, water: 16
    },
    coyote_fort: {
      grain: 150 * D, meat: 28 * D, salt: 6.5 * D, tea: 1.0 * D,
      tools: 1.0 * D, cloth: 1.0 * D, kerosene: 0.6 * D, water: 13
    },
    monk_station: {
      grain: 145 * D, sweet_potato: 25 * D, salt: 5 * D, tea: 2.2 * D,
      tools: 0.6 * D, candles: 1.2 * D, cloth: 0.8 * D, water: 10
    },
    nomad_band: {
      grain: 140 * D, meat: 65 * D, dairy: 60 * D, salt: 7.5 * D, tea: 1.2 * D,
      tools: 0.8 * D, cloth: 1.1 * D, kerosene: 0.5 * D, water: 14
    },
    outlaw_camp: {
      grain: 155 * D, meat: 35 * D, salt: 6.5 * D, tea: 0.8 * D, tools: 0.9 * D, water: 14
    }
  };

  T.darlingFoodSpec = {
    id: 'sc3dsw9tjl',
    alias: 'kf-darling',
    people: 2000,
    stapleKgPerPersonYr: 180,
    totalStapleFoodKgYr: 360000,
    localSweetPotatoKgYr: 140000,
    localGrainKgYr: 88000,
    localFoodTotalKgYr: 228000,
    localFoodShare: 228000 / 360000, // 0.63333 (~2/3, within 60-67%)
    importedFoodKgYr: 132000,
    importedFoodShare: 132000 / 360000, // 0.36667 (~1/3)
    irrigation: 'semi-functional Ancient atmospheric water condensers & Kyrene hulk end-cap terrace rills',
    rangerHq: { id: 'darling.ranger_hq', name: 'Yuni Mid-Basin Multi-Storey Ranger HQ', garrison: 180 }
  };

  T.places = [
    {
      id: 'sc3dsw9tjl', alias: 'kf-darling', name: 'Darling (Kyrene\'s Fall Caravan Hub & Multi-Storey Yuni Ranger HQ)',
      region: 'se_basins', faction: 'yuni', kind: 'darling_hub', role: 'town',
      px: 1582, py: 1341, people: 2000, scale: 25,
      well: [420000, 30], fodder: 16000,
      make: {
        sweet_potato: 140000, // Ancient atmospheric condenser & end-cap terrace tubers
        grain: 88000,         // irrigated furrow-bench grain (together 228 t = 63.3% of Darling's 360 t staple food)
        scrap: 95000,         // Kyrene's Fall hull-rib & bulkhead recovery
        iron: 58000,          // hull-plate reverberatory smelting
        tools: 46000,         // Ranger & pioneer smithies (exported across SE Basins & countryside)
        alloy: 14000,         // sorted Ancient structural alloy
        relics: 180           // licensed Kyrene's Fall artifacts
      },
      extraWorks: [
        { id: 'darling.condensers', kind: 'ancient-condenser', name: 'the semi-functional Ancient atmospheric water condensers & catch-tanks', crew: 45 },
        { id: 'darling.ranger_hq', kind: 'ranger-hq', name: 'the multi-storey Yuni Mid-Basin Ranger HQ & salvage-licence court', crew: 180 }
      ],
      want: { grain: 390, fish: 45, salt: 40, tea: 14, charcoal: 95, cloth: 12, kerosene: 14, explosives: 8, medicine: 3, machine_wax: 25 }
    },
    {
      id: 'sostrukhyuni01', name: 'Ostrukh-on-Water (Lake Ostrukh Qanat & Terrace Breadbasket)',
      region: 'se_basins', faction: 'yuni', kind: 'basin_farm', role: 'village',
      px: 1516, py: 1471, people: 1450, scale: 25,
      well: [550000, 30], fodder: 22000,
      make: { grain: 465000, sweet_potato: 115000, fish: 74000, charcoal: 54000 },
      want: { tools: 12, iron: 14, cloth: 8, kerosene: 6, salt: 28, pottery: 6 }
    },
    {
      id: 'sloomspindle01', name: 'Spindle Fan (Weavers\' Cradle Piedmont Spring & Fibre Outpost)',
      region: 'se_basins', faction: 'yuni', kind: 'basin_farm', role: 'village',
      px: 1561, py: 1140, people: 300, scale: 15,
      well: [260000, 25], fodder: 14000,
      make: { grain: 115000, sweet_potato: 26000, fibre: 36000, dates: 28000 },
      want: { tools: 4, iron: 5, cloth: 4, kerosene: 3, salt: 10, pottery: 3 }
    },
    {
      id: 'sloomcradle01', name: 'Weavers\' Cradle Frontier Homesteads (Loess Leat Farms & Loom Rope Base)',
      region: 'se_basins', faction: 'yuni', kind: 'basin_farm', role: 'hamlet',
      px: 1555, py: 1142, people: 480, scale: 15,
      well: [220000, 25], fodder: 12000,
      make: { grain: 145000, sweet_potato: 32000, fibre: 28000 },
      want: { tools: 5, iron: 4, cloth: 4, kerosene: 2, salt: 10, pottery: 3 }
    },
    {
      id: 'seb.white_loom', name: 'White Loom Salt (Lake Nim Chasm Halite & Borax Pans)',
      region: 'se_basins', faction: 'yuni', kind: 'basin_camp', role: 'hamlet',
      px: 1697, py: 1176, people: 230, scale: 10,
      well: [55000, 20], fodder: 4200,
      make: { salt: 145000, sulfur: 18000 },
      want: { grain: 105, sweet_potato: 22, tools: 4, cloth: 2, kerosene: 2 }
    },
    {
      id: 'sk9e4psl4b', name: 'Pit-Head 04 (Siphon-Ropers\' Maar Winch Camp & Rim Gantries)',
      region: 'se_basins', faction: 'geomancer', kind: 'basin_camp', role: 'hamlet',
      px: 1687, py: 1555, people: 400, scale: 10,
      well: [90000, 25], fodder: 6500,
      make: { machine_wax: 68000, lubricant: 16000, sulfur: 28000 },
      want: { grain: 180, sweet_potato: 35, tools: 7, fibre: 14, cloth: 4, kerosene: 4, salt: 10 }
    },
    {
      id: 'sfq3p8chah', name: 'The Sill / Sam-Lok (Coyote Southern Border Fort & Rim Market)',
      region: 'se_basins', faction: 'coyote_kingdom', kind: 'coyote_fort', role: 'village',
      px: 1697, py: 1028, people: 650, scale: 20,
      well: [160000, 25], fodder: 11000,
      make: { grain: 115000, meat: 32000, wool: 28000, hides: 18000, copper: 24000 },
      want: { tools: 7, iron: 8, salt: 14, cloth: 5, kerosene: 3, tea: 3 }
    },
    {
      id: 'seb.scarppass', name: 'Scarp Pass Tollhouse (Slabfields-Ostrukh Col Post)',
      region: 'se_basins', faction: 'yuni', kind: 'basin_camp', role: 'hamlet',
      px: 1559, py: 1457, people: 140, scale: 10,
      well: [55000, 25], fodder: 4800,
      make: { charcoal: 26000, hides: 6000 },
      want: { grain: 65, sweet_potato: 14, tools: 2, cloth: 2, salt: 4, kerosene: 2 }
    },
    {
      id: 'seb.leaner', name: 'The Leaner Salvage Camp (Tilted Hull-Rib Cutters SE of Kyrene\'s Fall)',
      region: 'se_basins', faction: 'yuni', kind: 'basin_camp', role: 'hamlet',
      px: 1601, py: 1392, people: 210, scale: 10,
      well: [48000, 20], fodder: 3600,
      make: { scrap: 64000, alloy: 9500, relics: 90 },
      want: { grain: 98, sweet_potato: 20, tools: 5, cloth: 2, salt: 5, kerosene: 2 }
    },
    {
      id: 's57rejd9iv', name: 'Singing Gjar Quartz Hermitage (History Monks\' Rim Crystal Station)',
      region: 'se_basins', faction: 'order', kind: 'monk_station', role: 'hamlet',
      px: 1572, py: 1643, people: 95, scale: 10,
      well: [40000, 25], fodder: 2400,
      make: { crystal: 14000, almanacs: 1200 },
      want: { grain: 42, sweet_potato: 8, tea: 2, tools: 1, candles: 2, salt: 2 }
    },
    {
      id: 'seb.ricochet_pioneer', name: 'Yuni-Gate Pioneer Homestead (Ricochet Ring-Lake Terrace & Goat Claim)',
      region: 'se_basins', faction: 'yuni', kind: 'basin_farm', role: 'hamlet',
      px: 1205, py: 1482, people: 180, scale: 10,
      well: [65000, 25], fodder: 4500,
      make: { grain: 48000, sweet_potato: 22000, wool: 11000, meat: 12000 },
      want: { tools: 2, cloth: 2, salt: 4, kerosene: 1 }
    },
    {
      id: 'seb.bath_claim', name: 'East Hearth Bath Claim (Ricochet Thermal Sulfur & Borax Pans)',
      region: 'se_basins', faction: 'yuni', kind: 'basin_camp', role: 'hamlet',
      px: 1452, py: 1554, people: 130, scale: 10,
      well: [80000, 25], fodder: 3200,
      make: { sulfur: 36000, salt: 42000 },
      want: { grain: 58, sweet_potato: 12, tools: 3, cloth: 2, kerosene: 1 }
    },
    {
      id: 'seb.glass_claim', name: 'Glass-Pan Claim (Ricochet Impact Melt-Glass & Placer Claim)',
      region: 'se_basins', faction: 'yuni', kind: 'basin_camp', role: 'hamlet',
      px: 1158, py: 1522, people: 140, scale: 10,
      well: [44000, 20], fodder: 3000,
      make: { glass: 26000, crystal: 4500 },
      want: { grain: 64, sweet_potato: 12, tools: 3, cloth: 2, salt: 3 }
    },
    {
      id: 'seb.ice_refuge', name: 'Old Ice-Bowl Refuge (Erebus Chimney Cistern & Mule Halt)',
      region: 'se_basins', faction: 'yuni', kind: 'basin_camp', role: 'hamlet',
      px: 1382, py: 1527, people: 75, scale: 10,
      well: [90000, 30], fodder: 2800,
      make: { hides: 4200, wool: 4800 },
      want: { grain: 35, sweet_potato: 8, tools: 1, cloth: 1, salt: 2, kerosene: 1 }
    },
    // Nomad Pastoralists
    {
      id: 'seb.nomads.slab', name: 'Bani Lauh (Slabfield & Mid-Basin Steppe Camel Drovers)',
      region: 'se_basins', faction: 'yuni', kind: 'nomad_band', role: 'nomad', camp: true,
      px: 1535, py: 1315, people: 240, scale: 15,
      well: [65000, 20], fodder: 9500,
      make: { meat: 34000, dairy: 42000, wool: 19000, hides: 14000, beasts: 55 },
      want: { grain: 98, salt: 6, tea: 2, tools: 3, cloth: 3, kerosene: 1 }
    },
    // Bulk Rural & Pastoral Countryside Districts (`PROPOSAL-EAST-ABYSS-YUNI.md` Y4–Y6 rural columns: +7,050 -> 13,770)
    {
      id: 'prov.seb.ostrukh_basin', parent: 'sostrukhyuni01', bulk: true,
      name: 'Ostrukh & Siphon-Maar Terrace Farmsteads (Y6 Rural Qanat & Orchard Countryside)',
      region: 'se_basins', faction: 'yuni', kind: 'basin_farm', role: 'village',
      px: 1512, py: 1466, people: 3150, scale: 300,
      well: [950000, 20], fodder: 32000,
      make: { grain: 680000, sweet_potato: 220000, fish: 95000, charcoal: 85000, sulfur: 42000 },
      want: { tools: 28, iron: 22, cloth: 24, kerosene: 16, salt: 38, pottery: 18 }
    },
    {
      id: 'prov.seb.loom_country', parent: 'sloomspindle01', bulk: true,
      name: 'Weavers\' Cradle & Aina-Bruk Loess Homesteads (Y4 Chasm-Silk & Copper Countryside)',
      region: 'se_basins', faction: 'yuni', kind: 'basin_farm', role: 'village',
      px: 1558, py: 1147, people: 2250, scale: 300,
      well: [680000, 20], fodder: 24000,
      make: { grain: 460000, sweet_potato: 145000, fibre: 78000, copper: 48000, dates: 45000 },
      want: { tools: 22, iron: 18, cloth: 18, kerosene: 14, salt: 32, pottery: 14 }
    },
    {
      id: 'prov.seb.slabfields', parent: 'sc3dsw9tjl', bulk: true,
      name: 'Slabfields Maar-Spring Settlers & Drover Pastures (Y5 Mid-Basin Countryside)',
      region: 'se_basins', faction: 'yuni', kind: 'nomad_band', role: 'nomad', camp: true,
      px: 1576, py: 1347, people: 1650, scale: 300,
      well: [520000, 20], fodder: 22000,
      make: { grain: 265000, sweet_potato: 85000, meat: 145000, dairy: 135000, wool: 52000, hides: 34000, copper: 28000, beasts: 140 },
      want: { tools: 18, iron: 12, cloth: 16, kerosene: 10, salt: 24, tea: 6, medicine: 3 }
    }
  ];

  // Outlaw / Raider Factions in SE Basins (tracked as active outlaw records & raid actors, never given commercial roads)
  T.outlaws = [
    {
      id: 'BF-16', campId: 'seb.halves', name: 'The Halves (Ranjos & Bushis Severed-Stern Hulk Outlaws)',
      region: 'se_basins', px: 1722, py: 1374, people: 190, leader: 'Iron-Rib Ranjos',
      targets: ['road.seb.darling.leaner', 'road.seb.ostrukh.pit04'],
      wants: ['grain', 'water', 'tools', 'scrap', 'arms', 'kerosene'],
      bountyIssuer: 'sc3dsw9tjl', bountyQuud: 780
    },
    {
      id: 'BF-17', campId: 'seb.skippers.shore', gateCampId: 'seb.skippers.notch',
      name: 'The Skippers (East Hearth Bandit Shore Camp & Skipper\'s Notch Toll-Gate)',
      region: 'se_basins', px: 1452, py: 1554, notchPx: [1285, 1508], people: 150, leader: 'Crag-Skipper Vane',
      targets: ['road.seb.ostrukh.bath', 'road.seb.bath.ice'],
      wants: ['grain', 'glass', 'salt', 'tools', 'cloth'],
      bountyIssuer: 'sc3dsw9tjl', bountyQuud: 520
    }
  ];

  T.factions = [
    { id: 'yuni',           name: 'Yuni Emirate & Mid-Basin Ranger Command' },
    { id: 'geomancer',      name: 'The Geomancers of Locus (Siphon Pits Winch Guild)' },
    { id: 'coyote_kingdom', name: 'Coyote Kingdom (Sam-Lok Frontier Garrison)' },
    { id: 'order',          name: 'Order of Historians (Singing Gjar Station)' }
  ];

  T.routes = [
    // Primary SE Basin comparative-advantage arteries
    { id: 'road.seb.ostrukh.darling', from: 'sostrukhyuni01', to: 'sc3dsw9tjl', carriers: 4, cap: 26000,
      outGoods: ['grain', 'sweet_potato', 'fish', 'charcoal'], inGoods: ['tools', 'iron', 'cloth', 'kerosene', 'salt', 'medicine'] },
    { id: 'road.seb.ostrukh.scarp', from: 'sostrukhyuni01', to: 'seb.scarppass', carriers: 3, cap: 20000,
      outGoods: ['grain', 'sweet_potato', 'fish', 'charcoal'], inGoods: ['tools', 'iron', 'cloth', 'kerosene', 'salt'] },
    { id: 'road.seb.scarp.darling', from: 'seb.scarppass', to: 'sc3dsw9tjl', carriers: 4, cap: 24000,
      outGoods: ['grain', 'sweet_potato', 'fish', 'charcoal', 'hides'], inGoods: ['tools', 'iron', 'cloth', 'kerosene', 'salt', 'medicine'] },
    { id: 'road.seb.cradle.spindle', from: 'sloomcradle01', to: 'sloomspindle01', carriers: 2, cap: 14000,
      outGoods: ['grain', 'sweet_potato', 'fibre'], inGoods: ['tools', 'iron', 'salt', 'cloth', 'kerosene', 'pottery'] },
    { id: 'road.seb.whiteloom.spindle', from: 'seb.white_loom', to: 'sloomspindle01', carriers: 2, cap: 16000,
      outGoods: ['salt', 'sulfur'], inGoods: ['grain', 'sweet_potato', 'tools', 'cloth', 'kerosene'] },
    { id: 'road.seb.spindle.darling', from: 'sloomspindle01', to: 'sc3dsw9tjl', carriers: 3, cap: 20000,
      outGoods: ['grain', 'fibre', 'dates', 'salt'], inGoods: ['tools', 'iron', 'cloth', 'kerosene'] },
    { id: 'road.seb.spindle.sill', from: 'sloomspindle01', to: 'sfq3p8chah', carriers: 2, cap: 16000,
      outGoods: ['grain', 'dates', 'tools', 'iron', 'salt', 'cloth'], inGoods: ['wool', 'hides', 'copper', 'meat'] },
    { id: 'road.seb.darling.leaner', from: 'seb.leaner', to: 'sc3dsw9tjl', carriers: 3, cap: 18000,
      outGoods: ['scrap', 'alloy', 'relics'], inGoods: ['grain', 'sweet_potato', 'tools', 'cloth', 'salt', 'kerosene'] },
    { id: 'road.seb.ostrukh.pit04', from: 'sostrukhyuni01', to: 'sk9e4psl4b', carriers: 3, cap: 18000,
      outGoods: ['grain', 'sweet_potato', 'tools', 'fibre', 'cloth', 'salt', 'kerosene'], inGoods: ['machine_wax', 'lubricant', 'sulfur'] },
    { id: 'road.seb.pit04.darling', from: 'sk9e4psl4b', to: 'sc3dsw9tjl', carriers: 2, cap: 16000,
      outGoods: ['machine_wax', 'lubricant', 'sulfur'], inGoods: ['grain', 'tools', 'iron', 'kerosene', 'medicine'] },
    { id: 'road.seb.ostrukh.gjar', from: 'sostrukhyuni01', to: 's57rejd9iv', carriers: 2, cap: 10000,
      outGoods: ['grain', 'sweet_potato', 'tea', 'tools', 'candles', 'salt'], inGoods: ['crystal', 'almanacs'] },
    // Ricochet Peaks comparative-advantage chain into Ostrukh-on-Water (exact se-basins/settlements.json pins)
    { id: 'road.seb.ostrukh.bath', from: 'sostrukhyuni01', to: 'seb.bath_claim', carriers: 2, cap: 14000,
      outGoods: ['grain', 'sweet_potato', 'tools', 'cloth', 'kerosene'], inGoods: ['salt', 'sulfur', 'glass', 'crystal', 'wool', 'hides'] },
    { id: 'road.seb.bath.ice', from: 'seb.bath_claim', to: 'seb.ice_refuge', carriers: 2, cap: 10000,
      outGoods: ['grain', 'sweet_potato', 'tools', 'salt', 'cloth', 'kerosene'], inGoods: ['hides', 'wool'] },
    { id: 'road.seb.ice.pioneer', from: 'seb.ice_refuge', to: 'seb.ricochet_pioneer', carriers: 2, cap: 10000,
      outGoods: ['salt', 'tools', 'cloth', 'kerosene'], inGoods: ['grain', 'sweet_potato', 'wool', 'meat'] },
    { id: 'road.seb.pioneer.glass', from: 'seb.ricochet_pioneer', to: 'seb.glass_claim', carriers: 2, cap: 10000,
      outGoods: ['grain', 'sweet_potato', 'tools', 'cloth', 'salt'], inGoods: ['glass', 'crystal'] },
    // Slabfield nomad pastoralist & Y4–Y6 rural countryside exchange
    { id: 'road.seb.nomads.darling', from: 'seb.nomads.slab', to: 'sc3dsw9tjl', carriers: 2, cap: 14000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'beasts'], inGoods: ['grain', 'salt', 'tea', 'tools', 'cloth', 'kerosene'] },
    { id: 'road.seb.prov_ostrukh.town', from: 'prov.seb.ostrukh_basin', to: 'sostrukhyuni01', carriers: 3, cap: 24000,
      outGoods: ['grain', 'sweet_potato', 'fish', 'charcoal', 'sulfur'], inGoods: ['tools', 'iron', 'cloth', 'kerosene', 'salt', 'pottery'] },
    { id: 'road.seb.prov_ostrukh.darling', from: 'prov.seb.ostrukh_basin', to: 'sc3dsw9tjl', carriers: 3, cap: 24000,
      outGoods: ['grain', 'sweet_potato', 'fish', 'charcoal'], inGoods: ['tools', 'iron', 'cloth', 'kerosene', 'salt', 'medicine'] },
    { id: 'road.seb.prov_loom.spindle', from: 'prov.seb.loom_country', to: 'sloomspindle01', carriers: 3, cap: 20000,
      outGoods: ['grain', 'sweet_potato', 'fibre', 'copper', 'dates'], inGoods: ['tools', 'iron', 'cloth', 'kerosene', 'salt', 'pottery'] },
    { id: 'road.seb.prov_loom.darling', from: 'prov.seb.loom_country', to: 'sc3dsw9tjl', carriers: 2, cap: 20000,
      outGoods: ['grain', 'fibre', 'copper', 'dates'], inGoods: ['tools', 'iron', 'cloth', 'kerosene'] },
    { id: 'road.seb.prov_slab.darling', from: 'prov.seb.slabfields', to: 'sc3dsw9tjl', carriers: 3, cap: 22000,
      outGoods: ['meat', 'dairy', 'wool', 'hides', 'copper', 'beasts'], inGoods: ['tools', 'iron', 'cloth', 'kerosene', 'salt', 'tea', 'medicine'] }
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
          id: P.id + '.well', kind: 'well', name: P.name + ' wells & condensers',
          crew: wc, out: ['water'], rate: rate(lDayEff * yr, wc, sc), cap: lDayEff * storeEff,
          site: { kind: 'aquifer', amount: lDayEff * storeEff, regen: lDayEff }
        });
      }
      if (P.fodder) {
        fodEff = Math.min(P.fodder, Math.max(800, Math.ceil(P.people * 2.0)));
        const fc = Math.max(sc, Math.round(P.people * 0.08));
        works.push({
          id: P.id + '.fodder', kind: 'fodder-yard', name: P.name + ' fodder pens',
          crew: fc, out: ['fodder'], rate: rate(fodEff * yr, fc, sc), cap: fodEff * 15,
          site: { kind: 'reeds', amount: fodEff * 15, regen: fodEff }
        });
      }
      (P.extraWorks || []).forEach(ew => {
        works.push({ id: ew.id, kind: ew.kind, name: ew.name, crew: ew.crew, out: [], rate: 0 });
      });
      Object.keys(P.make || {}).forEach(g => {
        const perYr = P.make[g];
        const wc = Math.max(sc, Math.round(P.people * 0.1));
        works.push({
          id: P.id + '.' + g,
          kind: (g === 'grain' || g === 'sweet_potato') ? 'terraces' : (g === 'scrap' || g === 'alloy' || g === 'relics') ? 'salvage-works' : 'basin-works',
          name: P.name + ' ' + g,
          crew: wc, out: [g], rate: rate(perYr, wc, sc), cap: Math.max(4000, Math.round(perYr * 1.2))
        });
      });

      const start = {};
      const mfgSet = new Set(['tools', 'cloth', 'kerosene', 'pottery', 'medicine', 'candles']);
      Object.keys(diet).forEach(g => {
        // Villages start with modest finished-good buffers (~28-36 days) so they actively import manufactures from towns/cities
        const bufDays = (P.role !== 'town' && mfgSet.has(g) && !(P.make && P.make[g])) ? (P.bulk ? 36 : 28) : days;
        start[g] = Math.ceil(P.people * diet[g] * bufDays);
      });
      if (P.id === 'sc3dsw9tjl') {
        // Darling produces ~2/3 of its food locally and actively imports ~1/3 grain + basin/Yuni supplies (below road want=40)
        start.grain = Math.ceil(P.people * diet.grain * 24);
        start.fish = Math.ceil(P.people * diet.fish * 24);
        start.charcoal = Math.ceil(P.people * diet.charcoal * 24);
        start.salt = Math.ceil(P.people * diet.salt * 38);
        start.cloth = Math.ceil(P.people * diet.cloth * 38);
        start.kerosene = Math.ceil(P.people * diet.kerosene * 38);
        start.medicine = Math.ceil(P.people * diet.medicine * 38);
        start.tea = Math.ceil(P.people * diet.tea * 38);
        start.candles = 200;
      }
      if (P.well) start.water = lDayEff * (storeEff - 1);
      if (P.fodder) start.fodder = fodEff * 14;
      Object.keys(P.make || {}).forEach(g => {
        if (P.id === 'sc3dsw9tjl' && g === 'grain') return; // preserve Darling's 24-day grain trigger so ~1/3 grain imports flow immediately
        start[g] = Math.max(start[g] || 0, Math.round(P.make[g] * 0.14));
      });

      const spec = {
        id: P.id, alias: P.alias, parent: P.parent || undefined, bulk: !!P.bulk,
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
      outlawBands: T.outlaws.slice(), darlingFoodSpec: T.darlingFoodSpec
    };
  };

  return T;
})();
if (typeof module !== 'undefined' && module.exports) module.exports = SE_BASINS_TUNE;
