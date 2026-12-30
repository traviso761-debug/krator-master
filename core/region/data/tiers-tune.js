// ================================================================= CORE/REGION DATA — The Tiers (Coyote Kingdom) Tune [G data]
// Region 7 (`tiers`, `rmvp5il0uz1yf` / `rmucfm4y5yd6y`, Polity: `Coyote Kingdom` / `Tierhounds`).
// Grounded on `biomes/tiers/PLAN.md`, `biomes/tiers/NOTES.md`, and `tools/scale-model/model/src/60-settlements.js`:
// - `Coyote Canyon` (`soksvzt1h9`, px 1265, 500, pop. 5,400): Capital of the Coyote Kingdom in the stepped box canyon
//   above the Lake of the Tiers — bronze-smithies (`bronze`, `tools`), band-lichen purple `dye` & `saffron`-dyed `cloth`,
//   contour-carved wares, ostrich-feather craft, and terraced canyon gardens.
// - Lake, Riser & Resource Villages: `Yūt-Shōr / Lake of the Tiers Town` (`tiers.upper_lake`, 1,650), `Kū-Kē Knoll`
//   (`s7ci2atl8h`, 920), `Yūt-Hām Terrace Village` (`tiers.yut_terrace`, 680), `Hāk-Gèl Red-Step Copper Works`
//   (`tiers.red_step_copper`, 480), `Wūn-Mīr Coyote Salt Works` (`sd3o47efic`, 450).
// - The Hounds' Road & Outland Frontier: `Howl` (`tiers.howl`, px 1393, 283, pop. 460) and `The Gate` (`sthegate`,
//   px 1438, 326, pop. 1,150, Outlands Narrows toll-fort supplying `tin` & toll revenue to Coyote Canyon).
// - Tierhound Seasonal Stair Herders (`tiers.nomads.tread`, Station 4 `tierhound-herd`, 540) & Gorge Brigands
//   (`BF-21` Tsēk-Gèl Breach-Reivers).
var TIERS_TUNE = (function () {
  'use strict';
  const T = {};
  const D = 1 / 365;

  T.regionId = 'tiers';
  T.px = (px, py) => ({ x: (px - 1191) * 2000, z: (py - 1569) * 2000 });
  T.speed = 24;
  T.winding = 1.28;

  T.goods = {
    grain:        { unit: 'kg' },
    sweet_potato: { unit: 'kg' },
    fish:         { unit: 'kg' },
    fruit:        { unit: 'kg' },
    nut:          { unit: 'kg' }, // shelf-oak mast & pistachio/almond
    meat:         { unit: 'kg' },
    dairy:        { unit: 'kg' },
    cookingoil:   { unit: 'kg' }, // whorl-olive oil
    water:        { unit: 'l'  },
    fodder:       { unit: 'kg' }, // tiergrass & pagoda-bush fodder
    salt:         { unit: 'kg' },
    tea:          { unit: 'kg' },
    saffron:      { unit: 'kg' },
    dye:          { unit: 'kg' }, // band-lichen orchil purple & ledge-heath yellow
    lime:         { unit: 'kg' }, // step-moss travertine lime reagent
    wool:         { unit: 'kg' },
    fibre:        { unit: 'kg' }, // step-palm skirt cordage
    feathers:     { unit: 'kg' }, // bred Outland ostrich plumes
    hides:        { unit: 'kg' },
    cloth:        { unit: 'kg' },
    timber:       { unit: 'kg' }, // shelf-oak & whorl-pine timber
    charcoal:     { unit: 'kg' },
    copper:       { unit: 'kg' }, // Red Step copper bands
    tin:          { unit: 'kg' }, // tolled & bought at The Gate
    bronze:       { unit: 'kg' },
    tools:        { unit: 'kg' },
    pottery:      { unit: 'kg' },
    kerosene:     { unit: 'kg' },
    beasts:       { unit: 'ea' }  // pack-ostriches & mountain goats
  };

  T.diet = {
    coyote_capital: {
      grain: 145 * D, fish: 18 * D, fruit: 16 * D, nut: 10 * D, meat: 24 * D, cookingoil: 5 * D,
      salt: 6.5 * D, tea: 1.2 * D, tools: 1.0 * D, cloth: 1.4 * D, pottery: 1.3 * D, kerosene: 0.8 * D, water: 14
    },
    lake_town: {
      grain: 138 * D, fish: 34 * D, fruit: 14 * D, nut: 12 * D, salt: 6 * D, tea: 0.9 * D,
      tools: 0.85 * D, cloth: 1.1 * D, pottery: 1.1 * D, kerosene: 0.5 * D, water: 13
    },
    riser_village: {
      grain: 148 * D, sweet_potato: 24 * D, fish: 12 * D, meat: 18 * D, salt: 6 * D, tea: 0.8 * D,
      tools: 0.85 * D, cloth: 1.0 * D, pottery: 0.9 * D, water: 13
    },
    works_village: {
      grain: 162 * D, fish: 14 * D, meat: 22 * D, salt: 7 * D, tea: 0.9 * D,
      tools: 1.3 * D, cloth: 1.0 * D, pottery: 0.9 * D, water: 15
    },
    gate_fort: {
      grain: 160 * D, meat: 28 * D, salt: 7 * D, tea: 1.1 * D,
      tools: 1.1 * D, cloth: 1.1 * D, pottery: 0.8 * D, water: 14
    },
    stair_herders: {
      grain: 138 * D, meat: 68 * D, dairy: 64 * D, salt: 7.5 * D, tea: 0.9 * D,
      tools: 0.75 * D, cloth: 1.1 * D, water: 13
    }
  };

  T.places = [
    {
      id: 'soksvzt1h9', name: 'Coyote Canyon (Stepped Box-Canyon Capital of the Coyote Kingdom)',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'coyote_capital', role: 'city',
      px: 1265, py: 500, people: 5400, scale: 25,
      well: [1400000, 30], fodder: 32000,
      make: {
        grain: 440000, fruit: 120000, cookingoil: 38000,
        bronze: 76000, tools: 96000, cloth: 88000, pottery: 74000, dye: 24000, saffron: 2800
      },
      want: { grain: 1050, fish: 290, nut: 160, meat: 280, salt: 110, copper: 140, tin: 35, wool: 95, feathers: 18, kerosene: 14 }
    },
    {
      id: 'tiers.upper_lake', name: 'Yūt-Shōr (Lake of the Tiers North-Shore Town & Fishery)',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'lake_town', role: 'village',
      px: 1262, py: 512, people: 1650, scale: 25,
      well: [650000, 30], fodder: 18000,
      make: { fish: 185000, grain: 360000, nut: 68000, fibre: 36000, timber: 75000, saffron: 1400 },
      want: { tools: 12, cloth: 12, salt: 30, pottery: 10, bronze: 6, kerosene: 4 }
    },
    {
      id: 's7ci2atl8h', name: 'Kū-Kē Knoll (Lower Tiers Lake Tropical Breadbasket Village)',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'lake_town', role: 'hamlet',
      px: 1220, py: 564, people: 920, scale: 20,
      well: [420000, 30], fodder: 14000,
      make: { grain: 340000, fish: 115000, fruit: 95000, timber: 65000 },
      want: { tools: 7, cloth: 7, salt: 18, pottery: 6, bronze: 4 }
    },
    {
      id: 'tiers.yut_terrace', name: 'Yūt-Hām Terrace Village (Spring-Fed Tufa & Olive Riser Hamlet)',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'riser_village', role: 'hamlet',
      px: 1254, py: 542, people: 680, scale: 15,
      well: [280000, 30], fodder: 11000,
      make: { grain: 215000, sweet_potato: 68000, cookingoil: 26000, lime: 32000, saffron: 950 },
      want: { tools: 5, cloth: 5, salt: 14, pottery: 4, fish: 22 }
    },
    {
      id: 'tiers.red_step_copper', name: 'Hāk-Gèl Red-Step Copper Works (Red-Bed Adits & Whorl-Pine Kilns)',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'works_village', role: 'hamlet',
      px: 1258, py: 476, people: 480, scale: 15,
      well: [120000, 25], fodder: 8500,
      make: { copper: 85000, charcoal: 62000, timber: 58000 },
      want: { grain: 220, fish: 20, meat: 28, salt: 11, tools: 5, cloth: 4, pottery: 3 }
    },
    {
      id: 'sd3o47efic', name: 'Wūn-Mīr (Coyote Kingdom Floor-Margin Rock-Salt Works)',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'works_village', role: 'hamlet',
      px: 1190, py: 463, people: 450, scale: 15,
      well: [110000, 25], fodder: 8000,
      make: { salt: 420000 },
      want: { grain: 205, fish: 18, meat: 26, tools: 5, cloth: 4, pottery: 3 }
    },
    {
      id: 'tiers.howl', name: 'Howl (Hounds\' Road Gap-Foot Larder & Pack-Ostrich Station)',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'riser_village', role: 'hamlet',
      px: 1393, py: 283, people: 460, scale: 15,
      well: [240000, 30], fodder: 14000,
      make: { grain: 210000, sweet_potato: 45000, meat: 26000, feathers: 8500, beasts: 55 },
      want: { salt: 10, tools: 4, cloth: 4, pottery: 3, fish: 14 }
    },
    {
      id: 'sthegate', name: 'The Gate (Outland Narrows Long-Wall & Tierhound Frontier Toll Fort)',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'gate_fort', role: 'village',
      px: 1438, py: 326, people: 1150, scale: 25,
      well: [360000, 30], fodder: 16000,
      make: { tin: 28000, feathers: 12000, dye: 9000, grain: 85000, meat: 24000 }, // Outlands Narrows toll-in-kind & fort pens
      want: { grain: 290, salt: 24, tools: 10, cloth: 10, bronze: 12, pottery: 6 }
    },
    {
      id: 'sekx18xkrz', name: 'Gate Tarn Mires (Outland Gate Flank Tarn-Peat, Fowl & Bog-Ore Village)',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'riser_village', role: 'hamlet',
      px: 1544, py: 474, people: 900, scale: 20,
      well: [320000, 30], fodder: 16000,
      make: { grain: 245000, sweet_potato: 58000, fish: 65000, feathers: 14000, meat: 38000 },
      want: { salt: 18, tools: 7, cloth: 7, bronze: 5, pottery: 5 }
    },
    {
      id: 'sljo3qlbvn', name: 'Peak Coyote Plume-Camp (Seasonal Ostrich-Plume & Outland Fair Town)',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'riser_village', role: 'village',
      px: 1654, py: 701, people: 1400, scale: 25,
      well: [420000, 30], fodder: 24000,
      make: { grain: 310000, sweet_potato: 75000, meat: 84000, feathers: 28000, hides: 34000, wool: 36000 },
      want: { salt: 26, tools: 11, cloth: 11, bronze: 8, pottery: 8 }
    },
    {
      id: 'sq11korn5', name: 'N5 / Tīr-Bōrḍar (West-Tiers Steppe & Korona Border Village)',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'riser_village', role: 'hamlet',
      px: 1158, py: 472, people: 650, scale: 15,
      well: [220000, 25], fodder: 13000,
      make: { grain: 205000, sweet_potato: 44000, wool: 28000, meat: 36000, hides: 18000 },
      want: { salt: 14, tools: 5, cloth: 5, bronze: 4, pottery: 4 }
    },
    {
      id: 'tiers.nomads.tread', name: 'Chūng-Gèl Great-Tread Flock & Ostrich Stair-Herders',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'stair_herders', role: 'nomad', camp: true,
      px: 1310, py: 490, people: 540, scale: 15,
      well: [110000, 20], fodder: 16000,
      make: { wool: 48000, feathers: 11000, meat: 72000, dairy: 78000, hides: 26000, beasts: 88 },
      want: { grain: 210, salt: 12, tea: 2, tools: 4, cloth: 5 }
    },
    // Bulk Rural Tells, Gem-Alcove Villages & Sunrise/Sunset Ostrich Bands (`PROPOSAL-COYOTE-OUTLANDS.md` CK1–CK4: +6,820 -> 21,500)
    {
      id: 'prov.tr.tier_risers', parent: 'tiers.upper_lake', bulk: true,
      name: 'CK1–CK2 Tierhound Riser Hamlets & 27 Stair-Pasture Bands',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'riser_village', role: 'village',
      px: 1258, py: 510, people: 2420, scale: 300,
      well: [650000, 20], fodder: 28000,
      make: { grain: 520000, sweet_potato: 135000, fish: 95000, meat: 98000, wool: 64000, copper: 58000, timber: 95000, saffron: 2200 },
      want: { tools: 18, cloth: 20, salt: 28, bronze: 10, pottery: 16 }
    },
    {
      id: 'prov.tr.sunrise_outlands', parent: 'sekx18xkrz', bulk: true,
      name: 'CK3 North Outlands Hām-Hau Mud-Brick Tells & 22 Sunrise Ostrich Bands',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'stair_herders', role: 'nomad', camp: true,
      px: 1544, py: 470, people: 2200, scale: 300,
      well: [580000, 20], fodder: 28000,
      make: { grain: 440000, meat: 220000, dairy: 205000, feathers: 42000, wool: 76000, hides: 48000, tin: 34000, beasts: 180 },
      want: { tools: 16, cloth: 18, salt: 26, bronze: 10, pottery: 14, tea: 5 }
    },
    {
      id: 'prov.tr.sunset_gemhills', parent: 'sljo3qlbvn', bulk: true,
      name: 'CK4 South Outlands Kām-Hau Gem-Alcove Villages & 20 Sunset Herder Bands',
      region: 'tiers', faction: 'coyote_kingdom', kind: 'stair_herders', role: 'nomad', camp: true,
      px: 1648, py: 705, people: 2200, scale: 300,
      well: [580000, 20], fodder: 28000,
      make: { grain: 440000, meat: 220000, dairy: 205000, feathers: 46000, wool: 78000, hides: 52000, copper: 42000, dye: 18000, beasts: 180 },
      want: { tools: 16, cloth: 18, salt: 26, bronze: 10, pottery: 14, tea: 5 }
    }
  ];

  T.outlaws = [
    {
      id: 'BF-21', campId: 'tiers.bandits.breach',
      name: 'Tsēk-Gèl Breach-Reivers (Canyon-Step Smugglers & Exiled Hound Pack)',
      region: 'tiers', px: 1208, py: 592, people: 160, leader: 'Split-Ear Kū',
      targets: ['road.tr.salt.lake', 'road.tr.knoll.lake'],
      wants: ['salt', 'copper', 'grain', 'feathers', 'tools', 'cloth'],
      bountyIssuer: 'soksvzt1h9', bountyQuud: 490
    }
  ];

  T.factions = [
    { id: 'coyote_kingdom', name: 'The Coyote Kingdom of the Tiers (Tierhounds)' }
  ];

  T.routes = [
    // Staircase internal comparative-advantage roads
    { id: 'road.tr.lake.canyon', from: 'tiers.upper_lake', to: 'soksvzt1h9', carriers: 4, cap: 24000,
      outGoods: ['fish', 'grain', 'nut', 'fibre', 'timber', 'saffron'], inGoods: ['tools', 'cloth', 'pottery', 'bronze', 'salt', 'kerosene'] },
    { id: 'road.tr.terrace.lake', from: 'tiers.yut_terrace', to: 'tiers.upper_lake', carriers: 3, cap: 18000,
      outGoods: ['grain', 'sweet_potato', 'cookingoil', 'lime', 'saffron'], inGoods: ['fish', 'tools', 'cloth', 'pottery', 'salt'] },
    { id: 'road.tr.knoll.lake', from: 's7ci2atl8h', to: 'tiers.upper_lake', carriers: 3, cap: 20000,
      outGoods: ['grain', 'fish', 'fruit', 'timber'], inGoods: ['tools', 'cloth', 'pottery', 'salt', 'bronze'] },
    { id: 'road.tr.copper.canyon', from: 'tiers.red_step_copper', to: 'soksvzt1h9', carriers: 3, cap: 20000,
      outGoods: ['copper', 'charcoal', 'timber'], inGoods: ['grain', 'fish', 'meat', 'salt', 'tools', 'cloth', 'pottery'] },
    { id: 'road.tr.salt.lake', from: 'sd3o47efic', to: 'tiers.upper_lake', carriers: 3, cap: 22000,
      outGoods: ['salt'], inGoods: ['grain', 'fish', 'tools', 'cloth', 'pottery'] },
    { id: 'road.tr.salt.canyon', from: 'sd3o47efic', to: 'soksvzt1h9', carriers: 3, cap: 22000,
      outGoods: ['salt'], inGoods: ['grain', 'meat', 'tools', 'cloth', 'pottery'] },
    { id: 'road.tr.nomads.canyon', from: 'tiers.nomads.tread', to: 'soksvzt1h9', carriers: 3, cap: 18000,
      outGoods: ['wool', 'feathers', 'meat', 'dairy', 'hides', 'beasts'], inGoods: ['grain', 'salt', 'tea', 'tools', 'cloth'] },
    // The Hounds' Road (898 km over the 6.0 km Cut through Vitreous Hollow & Howl to The Gate, Gate Tarn Mires & Peak Coyote Plume-Camp)
    { id: 'road.tr.hounds.howl', from: 'soksvzt1h9', to: 'tiers.howl', carriers: 3, cap: 20000, kmOverride: 771,
      outGoods: ['tools', 'cloth', 'bronze', 'pottery', 'salt', 'fish'], inGoods: ['tin', 'feathers', 'dye', 'beasts'] },
    { id: 'road.tr.hounds.gate', from: 'tiers.howl', to: 'sthegate', carriers: 3, cap: 20000, kmOverride: 127,
      outGoods: ['grain', 'sweet_potato', 'tools', 'cloth', 'bronze', 'pottery', 'salt'], inGoods: ['tin', 'feathers', 'dye'] },
    { id: 'road.tr.mires.gate', from: 'sekx18xkrz', to: 'sthegate', carriers: 3, cap: 18000,
      outGoods: ['grain', 'sweet_potato', 'fish', 'feathers', 'meat'], inGoods: ['salt', 'tools', 'cloth', 'bronze', 'pottery'] },
    { id: 'road.tr.plumecamp.mires', from: 'sljo3qlbvn', to: 'sekx18xkrz', carriers: 3, cap: 18000,
      outGoods: ['feathers', 'hides', 'wool', 'meat', 'grain'], inGoods: ['salt', 'tools', 'cloth', 'bronze', 'pottery', 'fish'] },
    { id: 'road.tr.n5.salt', from: 'sq11korn5', to: 'sd3o47efic', carriers: 2, cap: 16000,
      outGoods: ['grain', 'sweet_potato', 'wool', 'meat', 'hides'], inGoods: ['salt', 'tools', 'cloth', 'pottery'] },
    // Equalized Tiers & Outlands Rural Tell / Herder Corridors
    { id: 'road.tr.prov_risers.lake', from: 'prov.tr.tier_risers', to: 'tiers.upper_lake', carriers: 3, cap: 20000,
      outGoods: ['grain', 'sweet_potato', 'wool', 'copper', 'timber', 'saffron'], inGoods: ['tools', 'cloth', 'salt', 'bronze', 'pottery'] },
    { id: 'road.tr.prov_risers.canyon', from: 'prov.tr.tier_risers', to: 'soksvzt1h9', carriers: 3, cap: 22000,
      outGoods: ['grain', 'sweet_potato', 'fish', 'meat', 'wool', 'copper'], inGoods: ['tools', 'cloth', 'pottery', 'bronze', 'salt'] },
    { id: 'road.tr.prov_sunrise.mires', from: 'prov.tr.sunrise_outlands', to: 'sekx18xkrz', carriers: 3, cap: 20000,
      outGoods: ['feathers', 'meat', 'dairy', 'wool', 'hides', 'tin', 'beasts'], inGoods: ['salt', 'tools', 'cloth', 'bronze', 'pottery'] },
    { id: 'road.tr.prov_sunrise.canyon', from: 'prov.tr.sunrise_outlands', to: 'soksvzt1h9', carriers: 3, cap: 22000,
      outGoods: ['tin', 'feathers', 'wool', 'hides', 'meat'], inGoods: ['tools', 'cloth', 'bronze', 'pottery', 'salt'] },
    { id: 'road.tr.prov_sunset.plume', from: 'prov.tr.sunset_gemhills', to: 'sljo3qlbvn', carriers: 3, cap: 20000,
      outGoods: ['feathers', 'wool', 'hides', 'meat', 'dairy', 'copper', 'dye'], inGoods: ['salt', 'tools', 'cloth', 'bronze', 'pottery'] },
    { id: 'road.tr.prov_sunset.canyon', from: 'prov.tr.sunset_gemhills', to: 'soksvzt1h9', carriers: 3, cap: 22000,
      outGoods: ['feathers', 'wool', 'hides', 'copper', 'dye', 'meat'], inGoods: ['tools', 'cloth', 'bronze', 'pottery', 'salt'] }
  ];

  T.valley = function (o) {
    o = o || {};
    const yr = 365;
    const days = o.days == null ? 400 : o.days;
    const scaleDef = o.scale == null ? 20 : o.scale;

    const rate = (perYr, crew, sc) => {
      const eff = Math.max(1, Math.round(crew / sc)) * sc;
      return perYr / (eff * yr * 12);
    };

    const S = [];
    const byId = {};
    const mfgSet = new Set(['tools', 'cloth', 'pottery', 'bronze', 'kerosene']);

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
        lDayEff = Math.min(rawLDay, Math.max(4000, Math.ceil(P.people * ((diet.water || 14) + 3) * 1.2)));
        const wc = Math.max(sc, Math.round(P.people * 0.06));
        works.push({
          id: P.id + '.well', kind: 'well', name: P.name + ' springs & step-moss pools',
          crew: wc, out: ['water'], rate: rate(lDayEff * yr, wc, sc), cap: lDayEff * storeEff,
          site: { kind: 'aquifer', amount: lDayEff * storeEff, regen: lDayEff }
        });
      }
      if (P.fodder) {
        fodEff = Math.min(P.fodder, Math.max(800, Math.ceil(P.people * 2.0)));
        const fc = Math.max(sc, Math.round(P.people * 0.08));
        works.push({
          id: P.id + '.fodder', kind: 'fodder-yard', name: P.name + ' tiergrass pens',
          crew: fc, out: ['fodder'], rate: rate(fodEff * yr, fc, sc), cap: fodEff * 15,
          site: { kind: 'reeds', amount: fodEff * 15, regen: fodEff }
        });
      }
      Object.keys(P.make || {}).forEach(g => {
        const perYr = P.make[g];
        const wc = Math.max(sc, Math.round(P.people * 0.1));
        works.push({
          id: P.id + '.' + g,
          kind: (g === 'grain' || g === 'sweet_potato' || g === 'fruit') ? 'riser-terraces' : 'tier-works',
          name: P.name + ' ' + g,
          crew: wc, out: [g], rate: rate(perYr, wc, sc), cap: Math.max(3000, Math.round(perYr * 1.2))
        });
      });

      const start = {};
      Object.keys(diet).forEach(g => {
        const bufDays = (P.role !== 'city' && mfgSet.has(g) && !(P.make && P.make[g])) ? (P.bulk ? 36 : 28) : days;
        start[g] = Math.ceil(P.people * diet[g] * bufDays);
      });
      if (P.id === 'soksvzt1h9') {
        ['grain', 'fish', 'nut', 'meat', 'salt'].forEach(g => {
          if (diet[g]) start[g] = Math.ceil(P.people * diet[g] * 90);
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
      const km = R.kmOverride || Math.max(10, Math.hypot(A.x - B.x, A.z - B.z) / 1000 * T.winding);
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
        want: 45, keep: 18,
        goods: { [R.from]: R.outGoods.slice(), [R.to]: R.inGoods.slice() },
        expect: exp
      };
    });

    return {
      seed: 20261229, scale: scaleDef, start: 0,
      goods: T.goods, factions: T.factions, relations: [],
      settlements: S, roads: roads, transfers: [],
      outlawBands: T.outlaws.slice()
    };
  };

  return T;
})();
if (typeof module !== 'undefined' && module.exports) module.exports = TIERS_TUNE;
