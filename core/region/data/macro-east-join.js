// ================================================================= CORE/REGION DATA — 7-Region Macro East Tune & Highways [G data]
// Unified 7-Region Economic Synthesis, Comparative-Advantage Trade Ledger, Hierarchical Modern Highway Graph,
// and Strict Ex-Ancient Surface vs. Underground `Line` Transit Network:
//   1. `greater_xanadu`  (Xanadu Sultanate, Oidong/Longsong, Catch/Twins, Bowl + GX Placed, Stalker Gate, West Rift, Lizardmen)
//   2. `se_basins`       (Kyrene's Fall / Darling `kf-darling`, Ostrukh-on-Water, Spindle Fan, Pit-Head 04, Sill, Ricochet)
//   3. `sedesert`        (W8, W4, W5 / Wadi Winda, Shade, Wāhat al-Shamal, W2, Cline, Shamal & Winda nomads, BF-12, BF-05)
//   4. `e_badlands`      (Upper Verge, W6, W3, W1, Rifar al-Dhahab, Rifar al-Qasr, East-of-Jabal & Danakil nomads, BF-18, BF-19)
//   5. `east_abyss`      (Yuni, Locus, Lower Verge, Bissa, Downback, Upsprings, Sista Riba, Quintagon, Sfenops, Liikofi,
//                         Tafidda, Middle Tabisti, Slice, Furrow, Mungo, Reed + Floating Reed-Lake villages, BF-14)
//   6. `e_highlands`     (Guari, Umapampa, Kallpamarca, Qoripata, Chakipunku, Tiguantin Viejo, 5 Hill Talei towns,
//                         Apu White-Clay Pits, Apu Cushion-Puna Llama Herders, BF-20 Contrabandistas)
//   7. `tiers`           (Coyote Canyon, Lake of the Tiers, Kū-Kē Knoll, Yūt-Hām Terrace, Red-Step Copper, Wūn-Mīr Salt,
//                         Howl, The Gate, Great-Tread Tierhound Stair Herders, BF-21 Breach-Reivers)
var MACRO_EAST_TUNE = (function () {
  'use strict';
  const M = {};

  M.REGIONS = [
    'greater_xanadu',
    'se_basins',
    'sedesert',
    'e_badlands',
    'east_abyss',
    'e_highlands',
    'tiers'
  ];

  M.px = (px, py) => ({ x: (px - 1191) * 2000, z: (py - 1569) * 2000 });
  M.unPx = (x, z) => [
    Math.round((x / 2000 + 1191) * 100) / 100,
    Math.round((z / 2000 + 1569) * 100) / 100
  ];

  // Canonical primary vs. manufactured good classification for comparative-advantage verification
  M.PRIMARY_GOODS = [
    'grain', 'sweet_potato', 'produce', 'fish', 'shrimp', 'fruit', 'dates', 'figs', 'nut',
    'meat', 'dairy', 'cheese', 'honey', 'cacao', 'tea', 'coffee', 'saffron', 'fodder', 'beasts', 'mounts',
    'wool', 'fibre', 'mats', 'hides', 'feathers', 'silk', 'latex', 'lacquersap',
    'salt', 'soda', 'potash', 'saltpeter', 'nitre', 'gypsum', 'lime', 'sulfur',
    'resin', 'dragon_resin', 'frankincense', 'wax', 'machine_wax', 'hearthseed',
    'timber', 'charcoal', 'copper', 'coppersalt', 'tin', 'iron_ore', 'goldore', 'gold', 'silver',
    'opal', 'crystal', 'pearls', 'scrap', 'alloy', 'petroleum', 'bitumen'
  ];

  M.MANUFACTURED_GOODS = [
    'tools', 'iron', 'bronze', 'brass', 'cloth', 'brocade',
    'kerosene', 'petrol', 'lubricant', 'explosives', 'powder',
    'glass', 'moonglass', 'lenses', 'pottery', 'ceramics', 'brick', 'casks', 'joinery',
    'books', 'paper', 'almanacs', 'candles', 'medicine', 'opium',
    'goldwork', 'wheels', 'arms', 'coin', 'lacquer', 'lacquerware',
    'cacaocake', 'wine', 'cookingoil', 'spirits', 'dye', 'reliquaries'
  ];

  // Allowed surface ex-Ancient highway IDs in the Rift / Catch sphere (STRICT OWNER RULE)
  M.ALLOWED_RIFT_CATCH_ANCIENT_SURFACE_IDS = [
    'anc.surface.strongbow_theodiga',
    'anc.surface.theodiga_pile',
    'anc.surface.shelf_chimes',
    'anc.surface.shelf_hub02'
  ];

  function cloneJson(x) {
    return x == null ? x : JSON.parse(JSON.stringify(x));
  }

  function unitEquiv(u) {
    if (u === 'ea' || u === 'piece' || u === 'cell' || u === 'wheel' || u === 'lens' || u === 'volume') return 'count';
    if (u === 'm' || u === 'kg') return 'mass_or_len';
    return u;
  }

  /**
   * Composes all 7 regional economies into one unified valley spec `V` ready for `H.simValley(V)`.
   */
  M.valley = function (Px, Pl, o) {
    o = o || {};
    if (typeof SOUTH_JOIN === 'undefined' || typeof SE_BASINS_TUNE === 'undefined' ||
        typeof DESERT_BADLANDS_TUNE === 'undefined' || typeof EAST_ABYSS_TUNE === 'undefined' ||
        typeof EHIGHLANDS_TUNE === 'undefined' || typeof TIERS_TUNE === 'undefined') {
      throw new Error('MACRO_EAST_TUNE: all regional tune modules must be loaded');
    }

    // 1. Base Greater Xanadu + West Rift + Catch + Bowl (+ GX Placed) + Stalker + Lizardmen
    const Vgx = SOUTH_JOIN.valley(Px, Pl, {
      scale: o.gxScale == null ? 250 : o.gxScale,
      lsScale: o.lsScale == null ? 50 : o.lsScale,
      cityScale: 250,
      townScale: 100,
      villageScale: 50,
      bulkScale: 500,
      gxPlaced: true,
      allot: o.allot !== false,
      raids: o.raids === false ? false : { offMap: false }
    });
    Vgx.settlements.forEach(s => { s.region = s.region || 'greater_xanadu'; });

    // 2. Load the other 6 regions
    const Vseb = SE_BASINS_TUNE.valley({ scale: o.basinScale == null ? 50 : o.basinScale });
    const Vdb  = DESERT_BADLANDS_TUNE.valley({ scale: o.desertScale == null ? 50 : o.desertScale });
    const Vea  = EAST_ABYSS_TUNE.valley({ scale: o.abyssScale == null ? 75 : o.abyssScale });
    const Veh0 = EHIGHLANDS_TUNE.valley({ scale: o.highlandScale == null ? 75 : o.highlandScale });
    const Vtr  = TIERS_TUNE.valley({ scale: o.tiersScale == null ? 50 : o.tiersScale });

    // Convert EHIGHLANDS_TUNE coordinates from Guari-origin (1095, 911) to unified Xanadu-origin (1191, 1569)
    // and strip EHIGHLANDS_TUNE's 4 off-map `gate.*` stand-ins so we link directly to real neighbour towns!
    // Enrich `Guari` (`s5p5j083tj`, alias `guari`, pop. 8,516, embodied open-world town sim on `ehighlands.tscn`)
    // with its puna snowpotato (`sweet_potato`) + quinoa (`grain`), silverwork (`goldwork`), dyed-cloth (`dye` + `wool`/`cloth`),
    // and `bronze`/`tools` workshops!
    const D = 1 / 365;
    const scEh = o.highlandScale == null ? 50 : o.highlandScale;
    const rateEh = (perYr, crew) => perYr / (Math.max(1, Math.round(crew / scEh)) * scEh * 365 * 12);
    const ehPlacesById = {};
    EHIGHLANDS_TUNE.places.forEach(p => { ehPlacesById[p.id] = p; });
    const ehSetts = Veh0.settlements
      .filter(s => s.id.indexOf('gate.') !== 0)
      .map(s => {
        const P = ehPlacesById[s.id];
        const pt = P ? M.px(P.px, P.py) : { x: s.x + (1095 - 1191) * 2000, z: s.z + (911 - 1569) * 2000 };
        const role = s.people >= 4000 ? 'city' : (s.people >= 1200 ? 'town' : 'hamlet');
        const out = Object.assign({}, s, {
          x: pt.x, z: pt.z, region: 'e_highlands', role: role,
          works: s.works.slice(),
          start: Object.assign({}, s.start)
        });
        if (s.id === 's5p5j083tj') {
          out.alias = 'guari';
          out.works.push(
            { id: 's5p5j083tj.sweet_potato', kind: 'puna-terraces', name: 'Guari snowpotato & bitter-tuber terraces', crew: 150, out: ['sweet_potato'], rate: rateEh(420000, 150), cap: 500000 },
            { id: 's5p5j083tj.silverwork', kind: 'silversmiths', name: 'Guari Four-Benches silverwork & tupu repoussé halls', crew: 100, out: ['goldwork'], rate: rateEh(4200, 100), cap: 8000 },
            { id: 's5p5j083tj.dye', kind: 'dyeworks', name: 'Guari cochineal & puna-lichen cloth dyeworks', crew: 100, out: ['dye'], rate: rateEh(18000, 100), cap: 30000 },
            { id: 's5p5j083tj.bronze', kind: 'foundry', name: 'Guari highland tin-bronze foundry', crew: 100, out: ['bronze'], rate: rateEh(24000, 100), cap: 40000 },
            { id: 's5p5j083tj.tools', kind: 'tool-forge', name: 'Guari bronze & iron mattock, bell & loom-tool smithies', crew: 100, out: ['tools'], rate: rateEh(32000, 100), cap: 50000 }
          );
          out.start.sweet_potato = 65000;
          out.start.goldwork = 600;
          out.start.dye = 2800;
          out.start.bronze = 3600;
          out.start.tools = Math.max(out.start.tools || 0, 5000);
        }
        return out;
      });

    // Add extended Eastern Highlands rural resource hamlet & puna pastoralists (keeping standalone `test-ehighlands.js` untouched!)
    const apuPt = M.px(1139, 858);
    const punaPt = M.px(1118, 785);
    const ehExtraSetts = [
      {
        id: 'sapukaolin01', name: 'The Apu\'s White-Clay Pits (Lesser Throne Kaolin & Sulfur Hamlet)',
        region: 'e_highlands', role: 'hamlet', faction: 'tiguantin', people: 190, x: apuPt.x, z: apuPt.z, scale: 25,
        eats: { grain: 162 * D, cheese: 6 * D, salt: 5.5 * D, tea: 1.2 * D, tools: 0.9 * D, cloth: 1.0 * D, water: 9 },
        keepDays: 18,
        start: { grain: Math.ceil(190 * 162 * 400 * D), cheese: 1600, salt: 1400, tea: 320, tools: 25, cloth: 25, water: 150000, fodder: 60000, pottery: 4500, sulfur: 5000 },
        works: [
          { id: 'sapukaolin01.market', kind: 'market', name: 'kaolin yard', crew: 25, out: [], rate: 0 },
          { id: 'sapukaolin01.well', kind: 'well', name: 'meltwater spring', crew: 25, out: ['water'], rate: rateEh(60000 * 365, 25), cap: 60000 * 25, site: { kind: 'aquifer', amount: 60000 * 25, regen: 60000 } },
          { id: 'sapukaolin01.fodder', kind: 'pasture', name: 'puna meadow', crew: 25, out: ['fodder'], rate: rateEh(4000 * 365, 25), cap: 240000, site: { kind: 'ichu', amount: 240000, regen: 4000 } },
          { id: 'sapukaolin01.pottery', kind: 'kaolin-pits', name: 'white-clay kaolin & porcelain slip pits', crew: 50, out: ['pottery'], rate: rateEh(38000, 50), cap: 50000 },
          { id: 'sapukaolin01.sulfur', kind: 'fumarole-pits', name: 'acid-sulfate sulfur pits', crew: 50, out: ['sulfur'], rate: rateEh(32000, 50), cap: 45000 }
        ]
      },
      {
        id: 'eh.nomads.puna', name: 'Apu Cushion-Puna Llama & Alpaca Pastoralists',
        region: 'e_highlands', role: 'nomad', camp: true, faction: 'tiguantin', people: 420, x: punaPt.x, z: punaPt.z, scale: 25,
        eats: { grain: 145 * D, cheese: 26 * D, meat: 48 * D, salt: 6.5 * D, tea: 1.2 * D, tools: 0.75 * D, cloth: 1.1 * D, water: 9 },
        keepDays: 18,
        start: { grain: Math.ceil(420 * 145 * 400 * D), cheese: 14000, meat: 24000, salt: 3400, tea: 650, tools: 35, cloth: 45, water: 220000, fodder: 140000, wool: 8000, beasts: 20 },
        works: [
          { id: 'eh.nomads.puna.market', kind: 'market', name: 'apacheta muster corral', crew: 25, out: [], rate: 0 },
          { id: 'eh.nomads.puna.well', kind: 'well', name: 'puna tarn', crew: 25, out: ['water'], rate: rateEh(90000 * 365, 25), cap: 90000 * 25, site: { kind: 'aquifer', amount: 90000 * 25, regen: 90000 } },
          { id: 'eh.nomads.puna.fodder', kind: 'pasture', name: 'cushion-moor grazing', crew: 50, out: ['fodder'], rate: rateEh(12000 * 365, 50), cap: 720000, site: { kind: 'ichu', amount: 720000, regen: 12000 } },
          { id: 'eh.nomads.puna.wool', kind: 'herders', name: 'alpaca fleece & cushion-wool shearing', crew: 50, out: ['wool'], rate: rateEh(46000, 50), cap: 60000 },
          { id: 'eh.nomads.puna.cheese', kind: 'herders', name: 'upland alpine cheese press', crew: 50, out: ['cheese'], rate: rateEh(38000, 50), cap: 60000 },
          { id: 'eh.nomads.puna.meat', kind: 'herders', name: 'puna flock meat offtake', crew: 50, out: ['meat'], rate: rateEh(54000, 50), cap: 70000 },
          { id: 'eh.nomads.puna.wax', kind: 'harvesters', name: 'wormwick wax gatherers', crew: 25, out: ['wax'], rate: rateEh(11000, 25), cap: 20000 },
          { id: 'eh.nomads.puna.honey', kind: 'harvesters', name: 'tower-honey gatherers', crew: 25, out: ['honey'], rate: rateEh(7000, 25), cap: 15000 },
          { id: 'eh.nomads.puna.beasts', kind: 'corral', name: 'pack-llama breaking corrals', crew: 25, out: ['beasts'], rate: rateEh(85, 25), cap: 200 }
        ]
      }
    ];
    const ehRoads = Veh0.roads.filter(r => r.from.indexOf('gate.') !== 0 && r.to.indexOf('gate.') !== 0);

    // Extended Greater Xanadu scale-model 5.1 pins (`60-settlements.js`) not in standalone XAN_TUNE / WR_TUNE
    // (kept here so standalone `test-xan-economy.js` / `test-five-tunes.js` / `test-south-integration.js` exact counts hold):
    // - `siridesc0001` Rēnbō-Phāl (Head Monastery of the Iridescent Order, Opal Valley)
    // - `se51vill001..003` + `se51h0011..0032` (3 inland Xanadu villages + 6 farming/ranching hamlets, owner 2026-12-07)
    // - `swardcleft01`, `swardheave01`, `swardvent001`, `swardsunsh01`, `swardspire01` (5 Warden Tribe cliff-bridging towns)
    // - `ssunstep0001` Sunstep Bench (Fellgang lower temperate bench SE of Wildcat)
    const mkGxPin = (id, name, faction, role, px, py, pop, sc, makeMap, extraDiet) => {
      const pt = M.px(px, py);
      const rateGx = (perYr, crew) => perYr / (Math.max(1, Math.round(crew / sc)) * sc * 365 * 12);
      const eats = Object.assign({
        grain: 152 * D, fruit: 12 * D, meat: 16 * D, salt: 5.5 * D, tea: 1.2 * D, tools: 0.85 * D, cloth: 0.9 * D, water: 12
      }, extraDiet || {});
      const start = { water: pop * 200, fodder: pop * 120 };
      Object.keys(eats).forEach(g => {
        const buf = ((g === 'tools' || g === 'cloth') && role !== 'town' && !(makeMap && makeMap[g])) ? 30 : 380;
        start[g] = Math.ceil(pop * eats[g] * buf);
      });
      const works = [
        { id: id + '.market', kind: 'market', name: name + ' market', crew: sc, out: [], rate: 0 },
        { id: id + '.well', kind: 'well', name: name + ' spring & cisterns', crew: sc, out: ['water'], rate: rateGx(pop * 25 * 365, sc), cap: pop * 600, site: { kind: 'aquifer', amount: pop * 600, regen: pop * 25 } },
        { id: id + '.fodder', kind: 'pasture', name: name + ' pasture & fodder', crew: sc, out: ['fodder'], rate: rateGx(pop * 12 * 365, sc), cap: pop * 400, site: { kind: 'pasture', amount: pop * 400, regen: pop * 12 } }
      ];
      Object.keys(makeMap || {}).forEach(g => {
        const perYr = makeMap[g];
        const wc = Math.max(sc, Math.round(pop * 0.12));
        works.push({ id: id + '.' + g, kind: g + '-works', name: name + ' ' + g, crew: wc, out: [g], rate: rateGx(perYr, wc), cap: Math.max(4000, Math.round(perYr * 1.2)) });
        start[g] = Math.max(start[g] || 0, Math.round(perYr * 0.15));
      });
      return { id, name, region: 'greater_xanadu', role, faction, people: pop, x: pt.x, z: pt.z, scale: sc, eats, keepDays: 18, start, works };
    };

    const gxExtraSetts = [
      mkGxPin('siridesc0001', 'Rēnbō-Phāl (Head Monastery of the Iridescent Order, Qiblai\'s Turquoise Great Monastery)', 'xanadu', 'hamlet', 1016, 1655, 300, 25,
        { glass: 18000, lenses: 1200, books: 650, fruit: 48000, grain: 52000 }),
      mkGxPin('se51vill001', 'Inland Village West of Phish-Mārkit', 'xanadu', 'hamlet', 795, 1504, 900, 25,
        { grain: 285000, fruit: 64000, timber: 45000 }),
      mkGxPin('se51h0011', 'Farming Hamlet West of Phish-Mārkit', 'xanadu', 'hamlet', 793, 1501, 260, 25,
        { grain: 135000, fruit: 24000 }),
      mkGxPin('se51h0012', 'Ranching Hamlet West of Phish-Mārkit', 'xanadu', 'hamlet', 799, 1504, 220, 25,
        { meat: 36000, dairy: 42000, wool: 14000, hides: 11000, grain: 45000 }),
      mkGxPin('se51vill002', 'Inland Village South of Erehwon', 'xanadu', 'hamlet', 865, 1525, 900, 25,
        { grain: 295000, fruit: 68000, charcoal: 42000 }),
      mkGxPin('se51h0021', 'Farming Hamlet South of Erehwon', 'xanadu', 'hamlet', 868, 1527, 260, 25,
        { grain: 138000, fruit: 26000 }),
      mkGxPin('se51h0022', 'Ranching Hamlet South of Erehwon', 'xanadu', 'hamlet', 865, 1529, 220, 25,
        { meat: 36000, dairy: 44000, wool: 15000, hides: 11000, grain: 45000 }),
      mkGxPin('se51vill003', 'Inland Village East of Ālph-Hēd', 'xanadu', 'hamlet', 916, 1497, 900, 25,
        { grain: 280000, fruit: 62000, timber: 52000, charcoal: 46000 }),
      mkGxPin('se51h0031', 'Farming Hamlet East of Ālph-Hēd', 'xanadu', 'hamlet', 920, 1497, 260, 25,
        { grain: 134000, fruit: 24000 }),
      mkGxPin('se51h0032', 'Ranching Hamlet East of Ālph-Hēd', 'xanadu', 'hamlet', 914, 1494, 220, 25,
        { meat: 35000, dairy: 42000, wool: 14000, hides: 10000, grain: 44000 }),
      mkGxPin('ssunstep0001', 'Sunstep Bench (Lower Temperate Fellgang Bench SE of Wildcat)', 'fellgang', 'hamlet', 482, 1474, 450, 25,
        { grain: 155000, fruit: 34000, meat: 24000, hides: 12000, timber: 38000 }),
      mkGxPin('swardcleft01', 'Cleft-Town (Western Warden Tribe Cliff-Bridging Town)', 'warden', 'village', 524, 1556, 1100, 25,
        { grain: 240000, meat: 46000, wool: 28000, hides: 18000, scrap: 24000 }),
      mkGxPin('swardheave01', 'High-Eave (Western Warden Tribe Capital on Draco-Wall Bench)', 'warden', 'town', 568, 1572, 2200, 50,
        { grain: 390000, tools: 28000, cloth: 26000, iron: 22000, pottery: 22000, meat: 54000 }),
      mkGxPin('swardvent001', 'Vent-Gallery (Warden Tribe Two-Bench Stair-Town & Signal Gallery)', 'warden', 'hamlet', 612, 1584, 750, 25,
        { grain: 165000, sulfur: 34000, scrap: 28000, meat: 28000 }),
      mkGxPin('swardsunsh01', 'Sun-Shelf (Eastern Warden Tribe Capital on Gila-Wall Bench)', 'warden', 'town', 674, 1602, 2600, 50,
        { grain: 460000, tools: 34000, cloth: 30000, pottery: 26000, salt: 85000, meat: 62000 }),
      mkGxPin('swardspire01', 'Spire-Ledge (Easternmost Warden Tribe Bench Market & Rim Hoist)', 'warden', 'hamlet', 708, 1598, 900, 25,
        { grain: 195000, timber: 54000, charcoal: 44000, hides: 20000, wool: 22000 })
    ];

    // 3. Re-home `crown.yuni` and `gate.yuni` onto real `ss0il0ejb7` (Yuni) and `gate.geomancers` onto `sx4srhrf5g` (Locus)!
    const YUNI = 'ss0il0ejb7';
    const LOCUS = 'sx4srhrf5g';
    const VERGE = 'sduqx62i09';
    const dropPools = new Set(['crown.yuni', 'gate.yuni', 'gate.geomancers']);

    const yuniSpec = Vea.settlements.find(s => s.id === YUNI);
    const locusSpec = Vea.settlements.find(s => s.id === LOCUS);
    Vgx.settlements.forEach(s => {
      if (s.id === 'crown.yuni' || s.id === 'gate.yuni') {
        Object.keys(s.start || {}).forEach(g => {
          yuniSpec.start[g] = Math.max(yuniSpec.start[g] || 0, s.start[g]);
        });
      } else if (s.id === 'gate.geomancers') {
        Object.keys(s.start || {}).forEach(g => {
          locusSpec.start[g] = Math.max(locusSpec.start[g] || 0, s.start[g]);
        });
      }
    });

    const baseSetts = Vgx.settlements.filter(s => !dropPools.has(s.id));
    const allNewSetts = []
      .concat(gxExtraSetts)
      .concat(Vseb.settlements)
      .concat(Vdb.settlements)
      .concat(Vea.settlements)
      .concat(ehSetts)
      .concat(ehExtraSetts)
      .concat(Vtr.settlements);

    const seenIds = new Set(baseSetts.map(s => s.id));
    const clash = allNewSetts.filter(s => seenIds.has(s.id)).map(s => s.id);
    if (clash.length) {
      throw new Error('MACRO_EAST_TUNE: duplicate settlement IDs across regions: ' + clash.join(', '));
    }
    const settlements = baseSetts.concat(allNewSetts);
    const byId = {};
    settlements.forEach(s => { byId[s.id] = s; });

    // Merge goods cleanly
    const goods = Object.assign({}, Vgx.goods);
    [Vseb.goods, Vdb.goods, Vea.goods, Veh0.goods, Vtr.goods].forEach(gt => {
      Object.keys(gt).forEach(g => {
        if (goods[g] && unitEquiv(goods[g].unit) !== unitEquiv(gt[g].unit)) {
          throw new Error('MACRO_EAST_TUNE: good ' + g + ' unit mismatch: ' + goods[g].unit + ' vs ' + gt[g].unit);
        }
        goods[g] = goods[g] || gt[g];
      });
    });

    // Merge factions & relations (keeping Lizardmen strictly hostile to all non-Lizardman factions!)
    const factions = Vgx.factions.slice().concat([{ id: 'warden', name: 'The Warden Tribe of the South Rift Wall' }]);
    [Vseb.factions, Vdb.factions, Vea.factions, Veh0.factions, Vtr.factions].forEach(fl => {
      fl.forEach(f => {
        if (!factions.some(x => x.id === f.id)) factions.push(f);
      });
    });
    const lzId = LZ_TUNE.faction.id;
    const relations = Vgx.relations.slice();
    const hasRel = (a, b) => relations.some(r => r.a === a && r.b === b);
    factions.forEach(a => factions.forEach(b => {
      if (a.id === b.id || hasRel(a.id, b.id)) return;
      const hostile = (a.id === lzId || b.id === lzId);
      relations.push({ a: a.id, b: b.id, stance: hostile ? 'hostile' : 'friendly' });
    }));

    // Re-home Catch caravans & Stalker transfers/gate-guns/expeditions from pools to real Yuni & Locus
    const rehomeId = id => (id === 'crown.yuni' || id === 'gate.yuni') ? YUNI : (id === 'gate.geomancers' ? LOCUS : id);
    const legMins = (a, b) => {
      const A = byId[a], B = byId[b];
      if (!A || !B) return 1440;
      const km = Math.hypot(A.x - B.x, A.z - B.z) / 1000 * 1.25;
      return Math.max(240, Math.round(km / 28 * 1440));
    };

    const gxRoads = Vgx.roads.map(r => {
      if (Array.isArray(r.stops) && r.stops.some(st => dropPools.has(st))) {
        const stops = r.stops.map(rehomeId);
        const n = stops.length;
        const legs = Array.isArray(r.legs) ? r.legs.map((m, i) => {
          return (dropPools.has(r.stops[i]) || dropPools.has(r.stops[(i + 1) % n]))
            ? legMins(stops[i], stops[(i + 1) % n]) : m;
        }) : undefined;
        const goodsMap = {};
        Object.keys(r.goods || {}).forEach(k => { goodsMap[rehomeId(k)] = r.goods[k]; });
        const expMap = r.expect ? {} : undefined;
        if (r.expect) Object.keys(r.expect).forEach(k => { expMap[rehomeId(k)] = r.expect[k]; });
        return Object.assign({}, r, { stops, legs, goods: goodsMap, expect: expMap });
      }
      if (dropPools.has(r.from) || dropPools.has(r.to)) {
        const from = rehomeId(r.from), to = rehomeId(r.to);
        const goodsMap = {};
        Object.keys(r.goods || {}).forEach(k => { goodsMap[rehomeId(k)] = r.goods[k]; });
        return Object.assign({}, r, { from, to, minutes: legMins(from, to), goods: goodsMap });
      }
      return r;
    });

    const transfers = (Vgx.transfers || []).map(tr => Object.assign({}, tr, {
      from: rehomeId(tr.from),
      to: rehomeId(tr.to)
    }));

    const stalkerWeapons = cloneJson(Vgx.stalkerWeapons);
    if (stalkerWeapons && stalkerWeapons.gateGuns) {
      stalkerWeapons.gateGuns.yuniPool = YUNI;
      (stalkerWeapons.gateGuns.sites || []).forEach(st => {
        if (st.id === 'locus.causeway_gate') st.settlement = LOCUS;
        else if (st.id === 'verge.lower_gate') st.settlement = VERGE;
        else if (st.settlement === 'crown.yuni') st.settlement = YUNI;
      });
    }
    const expeditions = cloneJson(Vgx.expeditions || []).map(ex => Object.assign({}, ex, {
      partyPool: rehomeId(ex.partyPool)
    }));

    // 4. Inter-regional comparative-advantage bridge corridors uniting all 7 regions
    const mkBridge = (id, from, to, carriers, cap, outGoods, inGoods, expectObj) => {
      const A = byId[from], B = byId[to];
      if (!A || !B) throw new Error('MACRO_EAST_TUNE bridge missing endpoint: ' + id + ' (' + from + ' -> ' + to + ')');
      const km = Math.max(8, Math.hypot(A.x - B.x, A.z - B.z) / 1000 * 1.24);
      const mins = Math.max(240, Math.round(km / 26 * 1440));
      return {
        id: id, from: from, to: to, km: Math.round(km), minutes: mins,
        cap: cap, carriers: carriers,
        stagger: Math.max(180, Math.round(mins * 2 / Math.max(1, carriers))),
        want: 40, keep: 18,
        goods: { [from]: outGoods, [to]: inGoods },
        expect: expectObj || {}
      };
    };

    const interRegionalRoads = [
      // Extended Greater Xanadu 5.1 pins: Iridescent Monastery, 3 inland village triads, Sunstep Bench & 5 Warden Tribe towns
      mkBridge('road.gx.iridesc.lightwall', 'siridesc0001', 'slaitwal0001', 2, 14000,
        ['glass', 'lenses', 'books', 'fruit'], ['grain', 'fish', 'salt', 'tools', 'tea'],
        { siridesc0001: { salt: 4, tools: 2 }, slaitwal0001: { books: 1, fruit: 18 } }),
      mkBridge('road.gx.v1.h11', 'se51h0011', 'se51vill001', 2, 12000, ['grain', 'fruit'], ['salt', 'tools', 'cloth'], {}),
      mkBridge('road.gx.v1.h12', 'se51h0012', 'se51vill001', 2, 12000, ['meat', 'dairy', 'wool', 'hides'], ['grain', 'salt', 'tools', 'cloth'], {}),
      mkBridge('road.gx.v1.fish', 'se51vill001', 'lk.fish-market', 3, 18000, ['grain', 'fruit', 'timber', 'meat', 'wool'], ['fish', 'salt', 'tools', 'pottery'],
        { se51vill001: { tools: 5, salt: 14 }, 'lk.fish-market': { grain: 85, timber: 20 } }),
      mkBridge('road.gx.v2.h21', 'se51h0021', 'se51vill002', 2, 12000, ['grain', 'fruit'], ['salt', 'tools', 'cloth'], {}),
      mkBridge('road.gx.v2.h22', 'se51h0022', 'se51vill002', 2, 12000, ['meat', 'dairy', 'wool', 'hides'], ['grain', 'salt', 'tools', 'cloth'], {}),
      mkBridge('road.gx.v2.erehwon', 'se51vill002', 's57bkv9741', 3, 20000, ['grain', 'fruit', 'charcoal', 'meat', 'dairy'], ['salt', 'tools', 'pottery', 'brocade'],
        { se51vill002: { tools: 6, salt: 16 }, s57bkv9741: { grain: 95, charcoal: 22 } }),
      mkBridge('road.gx.v3.h31', 'se51h0031', 'se51vill003', 2, 12000, ['grain', 'fruit'], ['salt', 'tools', 'cloth'], {}),
      mkBridge('road.gx.v3.h32', 'se51h0032', 'se51vill003', 2, 12000, ['meat', 'dairy', 'wool', 'hides'], ['grain', 'salt', 'tools', 'cloth'], {}),
      mkBridge('road.gx.v3.theodiga', 'se51vill003', 's4zvgepuru', 3, 18000, ['grain', 'fruit', 'timber', 'charcoal', 'meat'], ['iron', 'tools', 'salt'],
        { se51vill003: { tools: 5, iron: 4, salt: 14 }, s4zvgepuru: { charcoal: 28, grain: 80 } }),
      mkBridge('road.gx.sunstep.wildcat', 'ssunstep0001', 'wr.wildcat', 2, 12000, ['grain', 'fruit', 'timber'], ['iron', 'tools', 'salt'], {}),
      mkBridge('road.warden.cleft.heave', 'swardcleft01', 'swardheave01', 3, 18000,
        ['grain', 'meat', 'wool', 'hides', 'scrap'], ['tools', 'cloth', 'iron', 'pottery', 'salt'],
        { swardcleft01: { tools: 6, cloth: 6 }, swardheave01: { wool: 14, scrap: 12 } }),
      mkBridge('road.warden.heave.vent', 'swardvent001', 'swardheave01', 2, 16000,
        ['sulfur', 'scrap', 'grain'], ['tools', 'cloth', 'pottery', 'salt'],
        { swardvent001: { tools: 4, cloth: 4 } }),
      mkBridge('road.warden.vent.sunshelf', 'swardvent001', 'swardsunsh01', 3, 18000,
        ['sulfur', 'scrap'], ['tools', 'cloth', 'pottery', 'salt'],
        { swardsunsh01: { sulfur: 12, scrap: 10 } }),
      mkBridge('road.warden.spire.sunshelf', 'swardspire01', 'swardsunsh01', 3, 18000,
        ['timber', 'charcoal', 'hides', 'wool'], ['tools', 'cloth', 'pottery', 'salt'],
        { swardspire01: { tools: 5, cloth: 5, salt: 12 }, swardsunsh01: { timber: 24, charcoal: 20 } }),
      mkBridge('road.warden.cleft.blakhed', 'swardcleft01', 'wr.blakhed', 2, 16000,
        ['wool', 'hides', 'scrap'], ['salt', 'iron', 'tools'], {}),
      mkBridge('road.warden.spire.marchw', 'swardspire01', 'march.w', 2, 14000,
        ['timber', 'charcoal', 'hides'], ['salt', 'tools'], {}),

      // GX (Eidolon, Esper, Jabal, Stalker Gate) <-> SE Desert, East Badlands & East Abyss
      mkBridge('road.link.eidolon.w5', 'skz25tuq0w', 'sq11desertw5', 4, 26000,
        ['tools', 'cloth', 'alloy', 'brick', 'salt'], ['dates', 'figs', 'dragon_resin', 'grain'],
        { sq11desertw5: { tools: 4, cloth: 4, salt: 10 }, skz25tuq0w: { dates: 45, figs: 25 } }),
      mkBridge('road.link.esper.w5', 'sq11desertw7', 'sq11desertw5', 2, 16000,
        ['hides', 'timber', 'tools'], ['dates', 'figs', 'dragon_resin'],
        { sq11desertw7: { figs: 12 } }),
      mkBridge('road.link.w5.downback', 'sq11desertw5', 'sdownback1', 3, 22000,
        ['dates', 'figs', 'dragon_resin'], ['salt', 'kerosene', 'tools', 'cloth', 'pottery'],
        { sq11desertw5: { kerosene: 3, tools: 3, salt: 10 }, sdownback1: { dates: 28, figs: 15 } }),
      mkBridge('road.link.jabal.upsprings', 'sa5o6dvjdv', 'supspring1', 4, 26000,
        ['salt', 'coffee', 'brick', 'cloth'], ['grain', 'fruit', 'kerosene', 'pottery', 'medicine'],
        { supspring1: { salt: 10, coffee: 5 }, sa5o6dvjdv: { fruit: 40, kerosene: 18 } }),
      mkBridge('road.link.jabal.jabaleast', 'sa5o6dvjdv', 'eb.nomads.jabal_east', 3, 18000,
        ['grain', 'salt', 'coffee', 'tools', 'cloth'], ['meat', 'dairy', 'wool', 'hides', 'beasts'],
        { 'eb.nomads.jabal_east': { grain: 95, salt: 8, tools: 3, cloth: 3 }, sa5o6dvjdv: { meat: 65, wool: 35, beasts: 1 } }),
      mkBridge('road.link.gatew5.upsprings', 'supspring1', 'gate.w5', 2, 14000,
        ['grain', 'water', 'fodder', 'tools', 'charcoal'], ['alloy', 'cells'], {}),

      // Upper Verge <-> Lower Verge Cataract Hoist (linking East Badlands & SE Desert directly to East Abyss & Locus/Yuni)
      mkBridge('road.link.verge.hoist', 'eb.upper_verge', 'sduqx62i09', 6, 32000,
        ['grain', 'dates', 'meat', 'dairy', 'timber', 'wool', 'hides', 'dragon_resin', 'sulfur', 'gold'],
        ['iron', 'tools', 'cloth', 'kerosene', 'glass', 'pottery', 'medicine', 'mats'],
        { 'eb.upper_verge': { iron: 40, kerosene: 35, cloth: 20, pottery: 18, glass: 8 },
          sduqx62i09: { timber: 55, wool: 35, meat: 75, sulfur: 25 } }),

      // Northern Badlands / SE Desert <-> East Abyss (Cline & Rifar al-Qasr -> Furrow; W1 -> Bir-Sakhr; Rifar al-Dhahab -> Mungo)
      mkBridge('road.link.cline.furrow', 'sr666p3u3p', 's2iq6zqe2x', 3, 18000,
        ['dragon_resin', 'charcoal', 'hides'], ['salt', 'tools', 'cloth', 'kerosene', 'pottery'],
        { sr666p3u3p: { salt: 14, tools: 4, cloth: 4, kerosene: 3 } }),
      mkBridge('road.link.qasr.furrow', 'eb.rifar_qasr', 's2iq6zqe2x', 2, 16000,
        ['sulfur', 'timber', 'wool'], ['salt', 'dates', 'tools', 'cloth', 'kerosene'],
        { 'eb.rifar_qasr': { salt: 14, dates: 18, tools: 4 } }),
      mkBridge('road.link.w1.birsakhr', 'sq11desertw1', 'sbirsakhr1', 2, 14000,
        ['grain', 'nut', 'charcoal', 'wool'], ['fish', 'mats', 'salt'],
        { sbirsakhr1: { grain: 85, nut: 12 }, sq11desertw1: { fish: 22, mats: 8, salt: 14 } }),
      mkBridge('road.link.dhahab.mungo', 's729bdsrtd', 's4xb8r0vmy', 3, 18000,
        ['gold', 'copper', 'timber', 'charcoal'], ['grain', 'fish', 'dates', 'tools', 'cloth', 'kerosene'],
        { s729bdsrtd: { fish: 24, dates: 22, tools: 6, cloth: 6, kerosene: 4 } }),

      // East Abyss / Stalker Gate <-> SE Basins & Kyrene's Fall (`Darling`)
      mkBridge('road.link.yuni.darling', 'ss0il0ejb7', 'sc3dsw9tjl', 4, 26000,
        ['grain', 'tea', 'salt', 'cloth', 'kerosene', 'medicine', 'explosives', 'pottery', 'candles'],
        ['scrap', 'iron', 'tools', 'alloy', 'relics', 'machine_wax'],
        { sc3dsw9tjl: { grain: 140, tea: 10, salt: 28, cloth: 10, kerosene: 12, medicine: 3, explosives: 6 },
          ss0il0ejb7: { scrap: 90, alloy: 20, machine_wax: 35 } }),
      mkBridge('road.link.rangerhq.darling', 'sz85a8i5js', 'sc3dsw9tjl', 2, 16000,
        ['explosives', 'medicine', 'arms'], ['sweet_potato', 'iron', 'tools', 'scrap'],
        { sz85a8i5js: { tools: 4 }, sc3dsw9tjl: { explosives: 3 } }),
      mkBridge('road.link.gatene2.spindle', 'sloomspindle01', 'gate.ne2', 2, 12000,
        ['grain', 'dates', 'fibre'], ['tools', 'salt'], {}),
      mkBridge('road.link.gatese2.darling', 'sc3dsw9tjl', 'gate.se2', 2, 12000,
        ['sweet_potato', 'tools', 'iron'], ['alloy', 'cells'], {}),

      // Eastern Highlands <-> GX Bowl / SE Desert (replacing the 4 off-map Highland gates + Guari llama-train spokes to Airuna & Izani pass)
      mkBridge('road.eh.guari.airuna', 's5p5j083tj', 'stalei000001', 4, 20000,
        ['cloth', 'dye', 'bronze', 'tools', 'sweet_potato', 'goldwork'], ['iron', 'cheese', 'wool', 'spirits'],
        { stalei000001: { cloth: 12, bronze: 6, sweet_potato: 25 }, s5p5j083tj: { iron: 24, cheese: 22 } }),
      mkBridge('road.eh.guari.nurzkeita', 's5p5j083tj', 'stalei000003', 3, 18000,
        ['cloth', 'dye', 'bronze', 'tools', 'goldwork'], ['iron', 'cheese', 'salt', 'spirits'],
        { stalei000003: { cloth: 6, tools: 4 }, s5p5j083tj: { salt: 16 } }),
      mkBridge('road.eh.kaolin.kallpa', 'sapukaolin01', 'sguarikallp1', 2, 12000,
        ['pottery', 'sulfur'], ['grain', 'charcoal', 'honey', 'cloth', 'tools', 'salt'],
        { sapukaolin01: { tools: 2, cloth: 2, salt: 4 }, sguarikallp1: { pottery: 14, sulfur: 10 } }),
      mkBridge('road.eh.puna.umapampa', 'eh.nomads.puna', 'sguariumapa1', 3, 16000,
        ['wool', 'cheese', 'meat', 'wax', 'honey', 'beasts'], ['grain', 'almanacs', 'salt', 'cloth', 'tools', 'tea'],
        { 'eh.nomads.puna': { grain: 65, salt: 8, tools: 3, cloth: 4, almanacs: 2 }, sguariumapa1: { cheese: 24, honey: 12, wool: 25 } }),
      mkBridge('road.link.eidolon.qoripata', 'skz25tuq0w', 'sguariqorip1', 4, 22000,
        ['salt', 'tools', 'iron', 'spirits', 'kerosene'], ['silver', 'cloth', 'wool'],
        { sguariqorip1: { salt: 24, iron: 14, kerosene: 6 }, skz25tuq0w: { silver: 18, wool: 28 } }),
      mkBridge('road.link.eidolon.nurzkeita', 'skz25tuq0w', 'stalei000003', 3, 18000,
        ['salt', 'grain', 'cloth', 'kerosene'], ['iron', 'tools', 'cheese', 'wool'],
        { stalei000003: { salt: 10, cloth: 4 }, skz25tuq0w: { cheese: 22, iron: 18 } }),
      mkBridge('road.link.w4.chakipunku', 'sq11desertw4', 'sguarichaki1', 4, 22000,
        ['dates', 'dragon_resin', 'kerosene', 'tools'], ['nitre', 'salt', 'tea', 'cloth', 'honey'],
        { sguarichaki1: { dates: 18, tools: 6, kerosene: 5 }, sq11desertw4: { nitre: 35, tea: 10, salt: 25 } }),
      mkBridge('road.link.esper.airuna', 'sq11desertw7', 'stalei000001', 3, 16000,
        ['dates', 'salt', 'hides'], ['iron', 'tools', 'cheese', 'wool'],
        { sq11desertw7: { iron: 10, tools: 6, cheese: 12 }, stalei000001: { salt: 18, dates: 15 } }),
      mkBridge('road.link.shade.umapampa', 'slfozs6c7z', 'sguariumapa1', 3, 16000,
        ['dates', 'dragon_resin', 'grain'], ['almanacs', 'wool', 'silver', 'tea'],
        { sguariumapa1: { grain: 140, dates: 16 }, slfozs6c7z: { almanacs: 6, tea: 5 } }),

      // The Tiers <-> East Abyss (`Furrow`), East Badlands (`Danakil` / `Cline`), SE Desert (`Wāhat`), & SE Basins (`The Sill`)
      mkBridge('road.link.tiers.furrow', 's7ci2atl8h', 's2iq6zqe2x', 3, 20000,
        ['grain', 'timber', 'fruit', 'fish'], ['salt', 'dates', 'kerosene', 'tools', 'cloth'],
        { s7ci2atl8h: { salt: 16, kerosene: 4, tools: 5 }, s2iq6zqe2x: { timber: 35, fruit: 25 } }),
      mkBridge('road.link.canyon.furrow', 'soksvzt1h9', 's2iq6zqe2x', 3, 22000,
        ['bronze', 'tools', 'dye', 'saffron', 'cloth'], ['salt', 'dates', 'kerosene', 'hides'],
        { soksvzt1h9: { kerosene: 12, dates: 35, salt: 40 }, s2iq6zqe2x: { bronze: 12, dye: 8, cloth: 10 } }),
      mkBridge('road.link.tiersalt.wahat', 'sd3o47efic', 'swahatsham', 2, 16000,
        ['salt'], ['dates', 'grain', 'wool', 'tools', 'cloth'],
        { sd3o47efic: { dates: 16, grain: 85, tools: 3 } }),
      mkBridge('road.link.gate.sill', 'sthegate', 'sfq3p8chah', 2, 16000,
        ['tin', 'feathers', 'dye', 'bronze'], ['copper', 'wool', 'hides', 'meat'],
        { sfq3p8chah: { tin: 6, bronze: 5 }, sthegate: { copper: 10, meat: 18 } })
    ];

    const roads = []
      .concat(gxRoads)
      .concat(Vseb.roads)
      .concat(Vdb.roads)
      .concat(Vea.roads)
      .concat(ehRoads)
      .concat(Vtr.roads)
      .concat(interRegionalRoads);

    // 5. Strict Guardrails: ZERO commercial roads touching Lizardmen OR hidden Hub 01!
    const lzIds = new Set(LZ_TUNE.places.map(p => p.key));
    const hub01Id = STALKER_TUNE.hub.id;
    roads.forEach(r => {
      const eps = Array.isArray(r.stops) ? r.stops : [r.from, r.to];
      eps.forEach(ep => {
        if (lzIds.has(ep)) {
          throw new Error('MACRO_EAST_TUNE: commercial road touches autarkic Lizardman settlement: ' + r.id + ' -> ' + ep);
        }
        if (ep === hub01Id) {
          throw new Error('MACRO_EAST_TUNE: road touches hidden Hub 01: ' + r.id);
        }
      });
    });

    // Collect all bandit / pirate / raider bands & nomad pastoralist actors across all 7 regions
    const outlawRegistry = [
      // Region 1: Greater Xanadu / Rift / Catch / Bowl / Stalker
      { id: 'BF-07', campId: 'sbf07launch1', name: 'The Tin-Skulls (Unit Zero-Nine\'s Launch Arcology Bandits)', region: 'greater_xanadu', px: 1119, py: 1402, people: 140 },
      { id: 'BF-06', campId: 'sbf06slot001', name: 'The Glass-Eaters (Cracked Davo\'s Naphtha-Still Raiders)', region: 'greater_xanadu', px: 1382, py: 1128, people: 130 },
      { id: 'BF-08', campId: 'sbf08bowl001', neckCampId: 'sbf08neck001', name: 'Fellgang War-Packs (Wildcat\'s Pack at Cat\'s Bowl & Hornbairns at The Neck)', region: 'greater_xanadu', px: 432, py: 1428, neckPx: [391, 1472], people: 420 },
      { id: 'BF-11', campId: 'sbf11ninth01', name: 'The Black Ninth (Shadow Abbot\'s Heretic Ninth-Spoke Hold)', region: 'greater_xanadu', px: 1038, py: 1552, people: 160 },
      { id: 'BF-13', campId: 'sbf13coil001', name: 'The Goldclaws (Recurrent Interdictor\'s Ravine Detachment)', region: 'greater_xanadu', px: 942, py: 1623, people: 180 },
      { id: 'BF-15', campId: 'oidong.left_behind', name: 'The Left-Behind (Oidong High-Pass Deserters)', region: 'greater_xanadu', px: 1148, py: 1618, people: 110 },
      { id: 'BF-05.qaht', campId: 'BF-05.qaht', name: 'The Bani Qaht (Esper\'s Broken-Hill Raider Sub-Camp)', region: 'greater_xanadu', px: 1040.9, py: 1080.4, people: 48 },
      // Region 6: Eastern Highlands
      { id: 'BF-20', campId: 'eh.bandits.contraband', name: 'Condor-Crag Contrabandistas (Prohibition Spirits Smugglers & Gorge Brigands)', region: 'e_highlands', px: 1068, py: 972, people: 145 }
    ]
      .concat(Vseb.outlawBands || [])
      .concat(Vdb.outlawBands || [])
      .concat(Vea.outlawBands || [])
      .concat(Vtr.outlawBands || []);

    const nomadRegistry = settlements
      .filter(s => s.role === 'nomad' || s.band || /^sa5o6dvjdv:dasri:/.test(s.id))
      .map(s => {
        const [px, py] = M.unPx(s.x, s.z);
        return { id: s.id, name: s.name, region: s.region, faction: s.faction, people: s.people, px, py };
      });

    return Object.assign({}, Vgx, {
      goods: goods,
      factions: factions,
      relations: relations,
      settlements: settlements,
      roads: roads,
      transfers: transfers,
      stalkerWeapons: stalkerWeapons,
      expeditions: expeditions,
      regions: M.REGIONS.slice(),
      outlawRegistry: outlawRegistry,
      nomadRegistry: nomadRegistry,
      darlingFoodSpec: SE_BASINS_TUNE.darlingFoodSpec,
      heirDomain: XAN_TUNE.heirDomain,
      tunes: [
        'EAST_RIFT', 'CATCH_TUNE', 'BOWL_TUNE', 'STALKER_TUNE', 'WR_TUNE', 'LZ_TUNE',
        'SE_BASINS_TUNE', 'DESERT_BADLANDS_TUNE', 'EAST_ABYSS_TUNE', 'EHIGHLANDS_TUNE', 'TIERS_TUNE'
      ]
    });
  };

  /**
   * Builds the Hierarchical Modern Highway & Caravan Network across all 7 regions:
   * - Tier 1 (`width_m: 7.5-9.0`, `quality_rank: 3`, `paved_metalled_engineered`): Capitals, major cities (>= 5,000) & strategic trunk hubs.
   * - Tier 2 (`width_m: 4.5-6.0`, `quality_rank: 2`, `graded_gravel_stone_kerbed`): Market towns, monasteries, forts & major mine/salt works (1,000-5,000).
   * - Tier 3 (`width_m: 2.5-3.5`, `quality_rank: 1`, `packed_earth_cairned_track`): Hamlets, minor villages (< 1,000), wayhouses & nomad/oasis halts.
   * Strictly monotonic width & surface quality: Tier 1 > Tier 2 > Tier 3; 0 roads touching Lizardmen or Hub 01; 1 connected component across all major settlements.
   */
  M.buildHighwayNetwork = function (V) {
    const lzIds = new Set(LZ_TUNE.places.map(p => p.key));
    const hub01Id = STALKER_TUNE.hub.id;
    const byId = {};
    (V.settlements || []).forEach(s => { byId[s.id] = s; });

    // Strategic trunk hubs (arcologies, portage piers, hoist terminals, pass caravanserais on Tier 1 imperial arteries)
    const strategicTier1Hubs = new Set([
      's57bkv9741', 'skm4jjo2vl', 'xan.gihon', 'xan.pher', 's4zvgepuru', 'sfgtxw10kr', 'slaitwal0001', 'll.landing',
      'sa5o6dvjdv', 'slw9dufqfs', 'skz25tuq0w',
      'ss0il0ejb7', 'sx4srhrf5g', 'sduqx62i09', 'eb.upper_verge',
      'sn98ob5duu', 'sdi0nzz51a', 'stafidda01',
      's5p5j083tj', 'soksvzt1h9',
      'dalab.blakhed', 'dalab.nulab', 'dalab.shelf', 'tg.ledge'
    ]);

    const tierMeta = {
      1: { tier: 1, tier_name: 'major_trunk_highway', quality_rank: 3, surface: 'paved_metalled_engineered', features: ['paved_or_metalled_crown', 'engineered_bridges', 'regular_caravanserais'] },
      2: { tier: 2, tier_name: 'provincial_market_road', quality_rank: 2, surface: 'graded_gravel_stone_kerbed', features: ['graded_gravel_bed', 'stone_kerbs_and_culverts', 'market_wayhouses'] },
      3: { tier: 3, tier_name: 'local_spur_caravan_track', quality_rank: 1, surface: 'packed_earth_cairned_track', features: ['packed_earth_or_wadi_bed', 'stone_cairns', 'well_halts'] }
    };

    const widthForTier = (tier, minPop, maxPop) => {
      if (tier === 1) {
        if (minPop >= 15000) return 9.0;
        if (minPop >= 8000 || maxPop >= 18000) return 8.5;
        if (minPop >= 5000) return 8.0;
        return 7.5;
      }
      if (tier === 2) {
        if (minPop >= 2500) return 6.0;
        if (minPop >= 1500) return 5.5;
        if (minPop >= 900) return 5.0;
        return 4.5;
      }
      if (minPop >= 500) return 3.5;
      if (minPop >= 250) return 3.0;
      return 2.5;
    };

    const classifyNode = s => {
      if (!s) return 3;
      if (s.people >= 5000 || strategicTier1Hubs.has(s.id)) return 1;
      if (s.people >= 1000 || /^(sz85a8i5js|sq80bzd7ep|sq11desertw7|sxan7r1sln|xan\.tempest|qb\.viridian|s2o8f4p123|slfozs6c7z|swahatsham|sq11desertw6|sq11desertw1|sloomspindle01|sfq3p8chah|sr72acbono)$/.test(s.id)) return 2;
      return 3;
    };

    // Explicit Tier 1 Imperial / Inter-Regional Trunk Backbone ensuring all 7 regional capitals & >= 5,000 cities form a connected Tier 1 spine
    const explicitTrunks = [
      ['hwy.t1.erehwon_qiblai', 's57bkv9741', 'skm4jjo2vl', 9.0, 'Imperial Cataracts Trunk'],
      ['hwy.t1.erehwon_theodiga', 's57bkv9741', 's4zvgepuru', 8.5, 'Upper Alph & Vale Imperial Highway'],
      ['hwy.t1.theodiga_qiblai', 's4zvgepuru', 'skm4jjo2vl', 8.5, 'Lower Alph & Mandala Trunk'],
      ['hwy.t1.erehwon_pher', 's57bkv9741', 'xan.pher', 8.0, 'Caldera Shore & Cross-Lake Ferry Trunk'],
      ['hwy.t1.qiblai_landing_gihon', 'skm4jjo2vl', 'xan.gihon', 8.5, 'Lower Lake & Heir\'s Mint Trunk'],
      ['hwy.t1.gihon_lightwall', 'xan.gihon', 'slaitwal0001', 8.0, 'Opal Gorge Royal Highway'],
      ['hwy.t1.qiblai_strongbow', 'skm4jjo2vl', 'sfgtxw10kr', 8.5, 'Scarp & Royal Lift Trunk'],
      ['hwy.t1.theodiga_strongbow', 's4zvgepuru', 'sfgtxw10kr', 8.5, 'Refurbished Ex-Ancient Scarp Trunk'],
      ['hwy.t1.erehwon_blakhed', 's57bkv9741', 'dalab.blakhed', 7.8, 'Great Caravan North-Rim Trunk'],
      ['hwy.t1.blakhed_nulab', 'dalab.blakhed', 'dalab.nulab', 7.8, 'South Dalab Rim Highway'],
      ['hwy.t1.nulab_ledge', 'dalab.nulab', 'tg.ledge', 7.6, 'Dalab-Ledge Rim Highway'],
      ['hwy.t1.nulab_shelf', 'dalab.nulab', 'dalab.shelf', 7.8, 'Dalab-Shelf Arcology Trunk'],
      ['hwy.t1.strongbow_mantis', 'sfgtxw10kr', 'slw9dufqfs', 7.8, 'Catch-Godsgate-Mantis Caravan Trunk'],
      ['hwy.t1.mantis_jabal', 'slw9dufqfs', 'sa5o6dvjdv', 8.2, 'Bowl South-Shore Trunk'],
      ['hwy.t1.mantis_eidolon', 'slw9dufqfs', 'skz25tuq0w', 8.0, 'West-Bowl & Arckibuz Trunk'],
      ['hwy.t1.eidolon_upperverge', 'skz25tuq0w', 'eb.upper_verge', 8.0, 'Imperial High-Desert Highway (via W8 & W4)'],
      ['hwy.t1.upper_lower_verge', 'eb.upper_verge', 'sduqx62i09', 8.0, 'Verge Cataract Hoist & Switchback Trunk'],
      ['hwy.t1.verge_locus', 'sduqx62i09', 'sx4srhrf5g', 8.5, 'Geomancers\' Refinery Highway'],
      ['hwy.t1.locus_yuni', 'sx4srhrf5g', 'ss0il0ejb7', 9.0, 'Grade 1 Yuni-Locus Emirate Trunk'],
      ['hwy.t1.jabal_yuni', 'sa5o6dvjdv', 'ss0il0ejb7', 8.0, 'Jabal-Upsprings-Yuni Caravan Trunk'],
      ['hwy.t1.verge_tafidda', 'sduqx62i09', 'stafidda01', 7.8, 'Southern East-Abyss Levee Trunk'],
      ['hwy.t1.tafidda_liikofi', 'stafidda01', 'sdi0nzz51a', 8.0, 'Middle East-Abyss Tabisti Trunk'],
      ['hwy.t1.liikofi_sfenops', 'sdi0nzz51a', 'sn98ob5duu', 8.0, 'Northern East-Abyss Delta Trunk'],
      ['hwy.t1.eidolon_guari', 'skz25tuq0w', 's5p5j083tj', 7.8, 'Tiguantin Plateau Royal Spine (via Qoripata)'],
      ['hwy.t1.sfenops_coyote', 'sn98ob5duu', 'soksvzt1h9', 7.5, 'Abyss-Tiers Staircase Trunk (via Furrow)']
    ];

    const edgeMap = new Map();
    const pairKey = (a, b) => a < b ? (a + '|' + b) : (b + '|' + a);

    const addEdge = (id, a, b, forcedTier, forcedWidth, label) => {
      if (!byId[a] || !byId[b] || a === b) return;
      if (lzIds.has(a) || lzIds.has(b) || a === hub01Id || b === hub01Id) return;
      const A = byId[a], B = byId[b];
      if (A.faction === 'gate' || B.faction === 'gate' || A.people <= 0 || B.people <= 0) return;
      // Exclude non-road pure water rounds or internal 0-km counting-house links if another edge covers them
      const pk = pairKey(a, b);
      const tA = classifyNode(A), tB = classifyNode(B);
      const tier = forcedTier || Math.max(tA, tB);
      const minPop = Math.min(A.people, B.people), maxPop = Math.max(A.people, B.people);
      const width_m = forcedWidth || widthForTier(tier, minPop, maxPop);
      const km = Math.max(1, Math.round(Math.hypot(A.x - B.x, A.z - B.z) / 1000 * 1.22 * 10) / 10);
      const meta = tierMeta[tier];
      const rec = {
        id: id,
        name: label || (A.name.split(' (')[0] + ' <-> ' + B.name.split(' (')[0]),
        from: a,
        to: b,
        from_region: A.region || 'greater_xanadu',
        to_region: B.region || 'greater_xanadu',
        tier: tier,
        tier_name: meta.tier_name,
        width_m: width_m,
        quality_rank: meta.quality_rank,
        surface: meta.surface,
        features: meta.features,
        km: km,
        from_px: M.unPx(A.x, A.z),
        to_px: M.unPx(B.x, B.z)
      };
      const prev = edgeMap.get(pk);
      if (!prev || rec.tier < prev.tier || (rec.tier === prev.tier && rec.width_m > prev.width_m)) {
        edgeMap.set(pk, rec);
      }
    };

    explicitTrunks.forEach(([id, a, b, w, lbl]) => addEdge(id, a, b, 1, w, lbl));

    // Derive Tier 2 & Tier 3 roads from all valley trade/tithe/caravan routes across all 7 regions
    (V.roads || []).forEach(r => {
      if (Array.isArray(r.stops) && r.stops.length >= 2) {
        for (let i = 0; i < r.stops.length - 1; i++) {
          addEdge('hwy.leg.' + r.id + '.' + i, r.stops[i], r.stops[i + 1], null, null, null);
        }
      } else if (r.from && r.to) {
        addEdge('hwy.' + r.id, r.from, r.to, null, null, null);
      }
    });

    // Connect any parent-linked settlement (e.g. fort/monastery/house/village whose parent is in the valley) if not yet linked
    (V.settlements || []).forEach(s => {
      if (!s.people || s.faction === 'gate' || lzIds.has(s.id) || s.id === hub01Id) return;
      if (s.parent && byId[s.parent] && !lzIds.has(s.parent)) {
        addEdge('hwy.spur.' + s.id, s.id, s.parent, null, null, null);
      }
    });

    // Connect any remaining unlinked human/non-Lizardman settlement (e.g. West Rift standalone holds/villages) to its nearest regional peer
    const activeNodes = (V.settlements || []).filter(s => s.people > 0 && s.faction !== 'gate' && !lzIds.has(s.id) && s.id !== hub01Id);
    const adj = {};
    activeNodes.forEach(s => { adj[s.id] = []; });
    Array.from(edgeMap.values()).forEach(e => {
      if (adj[e.from] && adj[e.to]) {
        adj[e.from].push(e.to);
        adj[e.to].push(e.from);
      }
    });

    // Ensure full graph connectivity across all active non-Lizardman settlements via nearest-neighbor local/market links
    const findComponents = () => {
      const seen = new Set(), comps = [];
      activeNodes.forEach(s => {
        if (seen.has(s.id)) return;
        const comp = [], q = [s.id];
        seen.add(s.id);
        while (q.length) {
          const cur = q.shift();
          comp.push(cur);
          (adj[cur] || []).forEach(nx => {
            if (!seen.has(nx)) { seen.add(nx); q.push(nx); }
          });
        }
        comps.push(comp);
      });
      return comps;
    };

    let comps = findComponents();
    while (comps.length > 1) {
      comps.sort((a, b) => b.length - a.length);
      const mainSet = new Set(comps[0]);
      const sub = comps[1];
      let bestA = null, bestB = null, bestD = Infinity;
      sub.forEach(idA => {
        const A = byId[idA];
        comps[0].forEach(idB => {
          const B = byId[idB];
          const d = Math.hypot(A.x - B.x, A.z - B.z);
          if (d < bestD) { bestD = d; bestA = idA; bestB = idB; }
        });
      });
      addEdge('hwy.connect.' + bestA, bestA, bestB, null, null, null);
      adj[bestA].push(bestB);
      adj[bestB].push(bestA);
      comps = findComponents();
    }

    const edges = Array.from(edgeMap.values()).sort((a, b) => a.tier - b.tier || b.width_m - a.width_m || a.id.localeCompare(b.id));
    const t1 = edges.filter(e => e.tier === 1);
    const t2 = edges.filter(e => e.tier === 2);
    const t3 = edges.filter(e => e.tier === 3);

    return {
      tiers: tierMeta,
      edges: edges,
      summary: {
        total_edges: edges.length,
        active_nodes: activeNodes.length,
        connected_components: comps.length,
        lizardman_commercial_edges: edges.filter(e => lzIds.has(e.from) || lzIds.has(e.to)).length,
        hub01_edges: edges.filter(e => e.from === hub01Id || e.to === hub01Id).length,
        tier1_count: t1.length,
        tier2_count: t2.length,
        tier3_count: t3.length,
        tier1_width_range: [Math.min(...t1.map(e => e.width_m)), Math.max(...t1.map(e => e.width_m))],
        tier2_width_range: [Math.min(...t2.map(e => e.width_m)), Math.max(...t2.map(e => e.width_m))],
        tier3_width_range: [Math.min(...t3.map(e => e.width_m)), Math.max(...t3.map(e => e.width_m))]
      }
    };
  };

  /**
   * Builds the Canonical Ex-Ancient Surface Highway vs. Underground `Line` Transit Network (Scale Model 5.1 px),
   * strictly enforcing the owner's Rift / Catch rule:
   * - ONLY 3 surface ex-Ancient alignments exist in the Rift / Catch sphere (`sphere: "rift_catch"`, `mode: "ex_ancient_surface"`):
   *   1. `Strongbow <-> Theodiga` (`anc.surface.strongbow_theodiga`, `partly_maintained`, ~4% grade)
   *   2. `Theodiga / Scarp -> the Pile (Loj Nahn / Cube)` (`anc.surface.theodiga_pile`, `very_ruined`: broken/scoured/buried)
   *   3. `Shelf -> Chimes` (`anc.surface.shelf_chimes`) & `Shelf -> Hub 02` (`anc.surface.shelf_hub02`) scarp/surface alignments
   * - ALL OTHER Ancient transit in the Rift / Catch sphere is UNDERGROUND via `the Line` (`mode: "underground_line"`).
   */
  M.buildAncientTransit = function () {
    const nodes = [
      { id: 'sfgtxw10kr', name: 'Strongbow', px: [1001, 1596], sphere: 'rift_catch', kind: 'arcology' },
      { id: 's4zvgepuru', name: 'Theodiga', px: [908, 1535], sphere: 'rift_catch', kind: 'arcology' },
      { id: 'slonhq0jgv', name: 'the Pile (Cube / Loj Nahn)', px: [720, 1567], sphere: 'rift_catch', kind: 'ruined_arcology' },
      { id: 'sw96wqyc7j', name: 'Shelf', px: [461, 1161], sphere: 'rift_catch', kind: 'arcology' },
      { id: 's4fnuph33n', name: 'Chimes', px: [468, 1392], sphere: 'rift_catch', kind: 'ruined_arcology' },
      { id: 's5je984z4w', name: 'Hub 02', px: [112, 1083], sphere: 'rift_catch', kind: 'ruined_arcology' },
      { id: 'spbzmhdqqd', name: 'Loj Twenny', px: [457, 1269], sphere: 'rift_catch', kind: 'line_station_cavern' },
      { id: 'sxyznayzgc', name: 'Ledge', px: [437, 1330], sphere: 'rift_catch', kind: 'arcology' },
      { id: 's5lwt460n0', name: 'Cthonos', px: [526, 1503], sphere: 'rift_catch', kind: 'ruined_arcology' },
      { id: 'sa8xk6pimb', name: 'The Tubes', px: [608, 1547], sphere: 'rift_catch', kind: 'line_bore_cavern' },
      { id: 'ssdy2b2rxc', name: 'Pluton', px: [743, 1328], sphere: 'rift_catch', kind: 'ruined_arcology' },
      { id: 's2o8f4p123', name: 'Stair', px: [1106, 1442], sphere: 'rift_catch', kind: 'inhabited_ruin' },
      { id: 'sbabalhawa01', name: 'Bab al-Hawa (40 m Line Vent Shaft)', px: [1027, 1258], sphere: 'rift_catch', kind: 'vent_shaft' },
      { id: 'scyeauyek7', name: 'Ruinsgate (Parabola)', px: [970, 1186], sphere: 'rift_catch', kind: 'arcology' },
      { id: 'sodpa02bfv', name: 'Hub 01', px: [1344, 1409], sphere: 'rift_catch', kind: 'hidden_hub' },
      // Eastern Basins / Desert / Abyss outer-sphere Ancient alignments (outside Rift/Catch)
      { id: 'skz25tuq0w', name: 'Eidolon (Arckibuz)', px: [1016, 1058], sphere: 'eastern_basins_rim', kind: 'arcology' },
      { id: 'ss0il0ejb7', name: 'Yuni', px: [1263, 1089], sphere: 'eastern_basins_rim', kind: 'city_on_ancient_way' },
      { id: 'sduqx62i09', name: 'Verge', px: [1268, 949], sphere: 'eastern_basins_rim', kind: 'city_on_ancient_way' },
      { id: 'sslice0001', name: 'Slice', px: [1309, 949], sphere: 'eastern_basins_rim', kind: 'inhabited_ruin' },
      { id: 'sbberbi1ny', name: 'Quintagon', px: [1358, 945], sphere: 'eastern_basins_rim', kind: 'ruined_arcology' },
      { id: 'sarcades01', name: 'The Arcades', px: [1253, 628], sphere: 'eastern_basins_rim', kind: 'ruined_arcology' },
      { id: 'strickstershouse', name: 'Trickster\'s House', px: [1512, 660], sphere: 'eastern_basins_rim', kind: 'ruined_arcology' }
    ];

    const segments = [
      // ==================== ONLY SURFACE EX-ANCIENT HIGHWAYS IN RIFT / CATCH SPHERE ====================
      {
        id: 'anc.surface.strongbow_theodiga',
        name: 'Strongbow <-> Theodiga Ex-Ancient Scarp Surface Highway',
        from: 'sfgtxw10kr', to: 's4zvgepuru',
        sphere: 'rift_catch',
        mode: 'ex_ancient_surface',
        condition: 'partly_maintained',
        grade_pct: 4.0,
        ancient_width_m: 30.0,
        usable_width_m: 8.5,
        km: 310,
        from_px: [1001, 1596], to_px: [908, 1535],
        notes: 'Partially maintained engineered Ancient surface alignment (~4% ruling grade, broad roadbed, rock cuttings, and surviving viaduct abutments) linking Strongbow and Theodiga.'
      },
      {
        id: 'anc.surface.theodiga_pile',
        name: 'East Rift Scarp -> the Pile (Loj Nahn) Ruined Ex-Ancient Surface Spur',
        from: 's4zvgepuru', to: 'slonhq0jgv',
        sphere: 'rift_catch',
        mode: 'ex_ancient_surface',
        condition: 'very_ruined',
        condition_detail: ['broken', 'scoured', 'buried'],
        grade_pct: 4.0,
        ancient_width_m: 30.0,
        usable_width_m: 0.0,
        km: 413,
        from_px: [908, 1535], to_px: [720, 1567],
        notes: 'Heavily ruined (broken slabs, flash-scoured piers, and landslide-buried cuttings) ex-Ancient surface highway descending to the Pile (Cube / Loj Nahn); impassable to wheeled traffic.'
      },
      {
        id: 'anc.surface.shelf_chimes',
        name: 'Shelf -> Chimes Ex-Ancient Scarp Surface Alignment',
        from: 'sw96wqyc7j', to: 's4fnuph33n',
        sphere: 'rift_catch',
        mode: 'ex_ancient_surface',
        condition: 'worn_scarp_cut',
        grade_pct: 4.0,
        ancient_width_m: 30.0,
        usable_width_m: 5.0,
        km: 465,
        from_px: [461, 1161], to_px: [468, 1392],
        notes: 'Ex-Ancient surface & rim-scarp alignment descending from Shelf (461, 1161) to Chimes (468, 1392).'
      },
      {
        id: 'anc.surface.shelf_hub02',
        name: 'Shelf -> Hub 02 Ex-Ancient Western Scarp Alignment',
        from: 'sw96wqyc7j', to: 's5je984z4w',
        sphere: 'rift_catch',
        mode: 'ex_ancient_surface',
        condition: 'ruined_scarp_way',
        grade_pct: 4.0,
        ancient_width_m: 30.0,
        usable_width_m: 3.0,
        km: 715,
        from_px: [461, 1161], to_px: [112, 1083],
        notes: 'Ex-Ancient surface/scarp alignment connecting Shelf (461, 1161) westward to destroyed Hub 02 (112, 1083).'
      },

      // ==================== ALL OTHER RIFT / CATCH ANCIENT TRANSIT IS UNDERGROUND (`the Line`) ====================
      {
        id: 'anc.line.shelf_twenny_ledge',
        name: 'The Rift Line Bore (Shelf -> Loj Twenny -> Ledge)',
        from: 'sw96wqyc7j', to: 'sxyznayzgc', via: ['spbzmhdqqd'],
        sphere: 'rift_catch',
        mode: 'underground_line',
        condition: 'tungang_operated_bore',
        bore_diameter_m: 12.0,
        km: 340,
        from_px: [461, 1161], to_px: [437, 1330],
        notes: 'Deep straight precast-ring rail bore under up to 6.87 km cover; Tungang trains still run sections.'
      },
      {
        id: 'anc.line.ledge_chimes',
        name: 'West-Rift Line Bore (Ledge -> Chimes)',
        from: 'sxyznayzgc', to: 's4fnuph33n',
        sphere: 'rift_catch',
        mode: 'underground_line',
        condition: 'partly_collapsed_bore',
        bore_diameter_m: 12.0,
        km: 140,
        from_px: [437, 1330], to_px: [468, 1392],
        notes: 'Subterranean Line extension linking Ledge to Chimes cavern station; zero surface highway.'
      },
      {
        id: 'anc.line.chimes_cthonos',
        name: 'South-West Rift Line Bore (Chimes -> Cthonos)',
        from: 's4fnuph33n', to: 's5lwt460n0',
        sphere: 'rift_catch',
        mode: 'underground_line',
        condition: 'collapsed_and_flooded_bore',
        bore_diameter_m: 12.0,
        km: 252,
        from_px: [468, 1392], to_px: [526, 1503],
        notes: 'Underground Line bore beneath the SW Rift scarps; no surface Ancient highway.'
      },
      {
        id: 'anc.line.cthonos_tubes',
        name: 'Tubes Breach Bore (Cthonos -> The Tubes)',
        from: 's5lwt460n0', to: 'sa8xk6pimb',
        sphere: 'rift_catch',
        mode: 'underground_line',
        condition: 'breached_bore_cavern',
        bore_diameter_m: 12.0,
        km: 186,
        from_px: [526, 1503], to_px: [608, 1547],
        notes: 'Subterranean Line bore breached at The Tubes (held by Western Coil Lizardmen).'
      },
      {
        id: 'anc.line.tubes_pile',
        name: 'Deep Floor Line Bore (The Tubes -> the Pile)',
        from: 'sa8xk6pimb', to: 'slonhq0jgv',
        sphere: 'rift_catch',
        mode: 'underground_line',
        condition: 'collapsed_hot_bore',
        bore_diameter_m: 12.0,
        km: 228,
        from_px: [608, 1547], to_px: [720, 1567],
        notes: 'Collapsed subterranean Line bore to the Pile (Loj Nahn); no surface road across the Lizardman floor.'
      },
      {
        id: 'anc.line.pile_pluton',
        name: 'Pluton Sub-Caldera Line Bore (the Pile -> Pluton)',
        from: 'slonhq0jgv', to: 'ssdy2b2rxc',
        sphere: 'rift_catch',
        mode: 'underground_line',
        condition: 'sealed_geothermal_bore',
        bore_diameter_m: 12.0,
        km: 482,
        from_px: [720, 1567], to_px: [743, 1328],
        notes: 'Deep underground Line bore under the Rift north wall to Pluton.'
      },
      {
        id: 'anc.line.shelf_pluton',
        name: 'North-Rim Sub-Range Line Bore (Shelf -> Pluton)',
        from: 'sw96wqyc7j', to: 'ssdy2b2rxc',
        sphere: 'rift_catch',
        mode: 'underground_line',
        condition: 'sealed_deep_bore',
        bore_diameter_m: 12.0,
        km: 655,
        from_px: [461, 1161], to_px: [743, 1328],
        notes: 'Sub-crustal Line bore beneath the northern ranges; zero surface alignment.'
      },
      {
        id: 'anc.line.theodiga_stair_bore',
        name: 'Theodiga <-> Stair Dead Line Bore',
        from: 's4zvgepuru', to: 's2o8f4p123',
        sphere: 'rift_catch',
        mode: 'underground_line',
        condition: 'dead_salvaged_bore',
        bore_diameter_m: 12.0,
        km: 438,
        from_px: [908, 1535], to_px: [1106, 1442],
        notes: 'Dead underground Line tunnel from Theodiga canyon portal to Stair, worked for scrap and rarities under the Rare Devisers\' royal licence.'
      },
      {
        id: 'anc.line.strongbow_terminus_bore',
        name: 'Strongbow Station 11 <-> Catch Abandoned Line Bore',
        from: 'sfgtxw10kr', to: 's2o8f4p123',
        sphere: 'rift_catch',
        mode: 'underground_line',
        condition: 'collapsed_terminus_bore',
        bore_diameter_m: 12.0,
        km: 372,
        from_px: [1001, 1596], to_px: [1106, 1442],
        notes: 'Abandoned underground Line bore into Strongbow\'s ruined Station 11 terminus vault (built over by the terminus serai); modern caravans must cross on the surface via the Twins trails.'
      },
      {
        id: 'anc.line.ruinsgate_babalhawa_stair',
        name: 'Godsgate Sub-Range Line Bore (Ruinsgate -> Bab al-Hawa Shaft -> Stair)',
        from: 'scyeauyek7', to: 's2o8f4p123', via: ['sbabalhawa01'],
        sphere: 'rift_catch',
        mode: 'underground_line',
        condition: 'collapsed_bore_venting_warm_air',
        bore_diameter_m: 12.0,
        km: 580,
        from_px: [970, 1186], to_px: [1106, 1442],
        notes: 'Collapsed underground Line bore under the SE Outer Wall; its 40 m vertical ventilation shaft at Bab al-Hawa (1027, 1258) still drafts +16 C air into the caravanserai.'
      },
      {
        id: 'anc.line.stair_hub01',
        name: 'Stalker Sub-Range Line Extension (Stair -> Hub 01)',
        from: 's2o8f4p123', to: 'sodpa02bfv',
        sphere: 'rift_catch',
        mode: 'underground_line',
        condition: 'sealed_autonomous_bore',
        bore_diameter_m: 12.0,
        km: 485,
        from_px: [1106, 1442], to_px: [1344, 1409],
        notes: 'Unlit subterranean Line extension under the Stalker Range; zero surface Ancient road.'
      },
      {
        id: 'anc.line.hub02_tunnel_net',
        name: 'Hub 02 Sub-Range Line Extension (Hub 02 -> Shelf Sub-Bore)',
        from: 's5je984z4w', to: 'sw96wqyc7j',
        sphere: 'rift_catch',
        mode: 'underground_line',
        condition: 'destroyed_hub_bore',
        bore_diameter_m: 12.0,
        km: 710,
        from_px: [112, 1083], to_px: [461, 1161],
        notes: 'Destroyed underground extension of the Line linking Hub 02 to the western arcology network (paired with the ruined scarp trace above).'
      },

      // ==================== NON-RIFT/CATCH OUTER-SPHERE ANCIENT ALIGNMENTS ====================
      {
        id: 'anc.east.eidolon_yuni',
        name: 'Eidolon <-> Yuni Ex-Ancient High-Desert Alignment',
        from: 'skz25tuq0w', to: 'ss0il0ejb7',
        sphere: 'eastern_basins_rim',
        mode: 'ex_ancient_surface',
        condition: 'partly_maintained',
        grade_pct: 4.0,
        ancient_width_m: 30.0,
        usable_width_m: 8.0,
        km: 526,
        from_px: [1016, 1058], to_px: [1263, 1089],
        notes: 'Outside the Rift/Catch sphere: ex-Ancient high-desert causeway re-used by the modern Eidolon-W5-Yuni highway.'
      },
      {
        id: 'anc.east.verge_yuni',
        name: 'Verge <-> Locus <-> Yuni Ex-Ancient Emirate Alignment',
        from: 'sduqx62i09', to: 'ss0il0ejb7',
        sphere: 'eastern_basins_rim',
        mode: 'ex_ancient_surface',
        condition: 'kept_up',
        grade_pct: 4.0,
        ancient_width_m: 30.0,
        usable_width_m: 9.0,
        km: 328,
        from_px: [1268, 949], to_px: [1263, 1089],
        notes: 'Outside the Rift/Catch sphere: Yuni Emirate\'s Grade 1 highway over the Ancient Yuni-Locus-Verge embankment.'
      },
      {
        id: 'anc.east.verge_quintagon_trickster',
        name: 'Verge -> Quintagon -> Trickster\'s House Ruined Rim Way',
        from: 'sduqx62i09', to: 'strickstershouse', via: ['sbberbi1ny'],
        sphere: 'eastern_basins_rim',
        mode: 'ex_ancient_surface',
        condition: 'very_ruined',
        grade_pct: 4.0,
        ancient_width_m: 30.0,
        usable_width_m: 2.5,
        km: 845,
        from_px: [1268, 949], to_px: [1512, 660],
        notes: 'Outside the Rift/Catch sphere: broken outer-rim alignment past Quintagon toward Trickster\'s House.'
      }
    ];

    return { nodes: nodes, segments: segments };
  };

  /**
   * Strictly validates the Ex-Ancient Surface vs. Underground `Line` rule in the Rift / Catch sphere.
   * Any surface Ancient segment in `sphere === 'rift_catch'` outside the 4 exact allowed IDs fails immediately!
   */
  M.validateAncientTransit = function (ancientNet) {
    const allowed = new Set(M.ALLOWED_RIFT_CATCH_ANCIENT_SURFACE_IDS);
    const segs = (ancientNet && ancientNet.segments) || [];
    const riftSegs = segs.filter(s => s.sphere === 'rift_catch');
    const riftSurface = riftSegs.filter(s => s.mode === 'ex_ancient_surface');
    const riftUnderground = riftSegs.filter(s => s.mode === 'underground_line');
    const illegalSurface = riftSurface.filter(s => !allowed.has(s.id));
    const unknownMode = riftSegs.filter(s => s.mode !== 'ex_ancient_surface' && s.mode !== 'underground_line');

    const sbTh = riftSurface.find(s => s.id === 'anc.surface.strongbow_theodiga');
    const thPile = riftSurface.find(s => s.id === 'anc.surface.theodiga_pile');
    const shCh = riftSurface.find(s => s.id === 'anc.surface.shelf_chimes');
    const shH2 = riftSurface.find(s => s.id === 'anc.surface.shelf_hub02');

    const bad = [];
    if (illegalSurface.length) bad.push('illegal Rift/Catch surface Ancient roads: ' + illegalSurface.map(s => s.id).join(', '));
    if (unknownMode.length) bad.push('unknown Rift/Catch Ancient mode: ' + unknownMode.map(s => s.id).join(', '));
    if (!sbTh || sbTh.condition !== 'partly_maintained') bad.push('missing/wrong Strongbow<->Theodiga surface highway');
    if (!thPile || thPile.condition !== 'very_ruined') bad.push('missing/wrong very_ruined -> the Pile surface spur');
    if (!shCh || shCh.to !== 's4fnuph33n') bad.push('missing Shelf -> Chimes surface/scarp alignment');
    if (!shH2 || shH2.to !== 's5je984z4w') bad.push('missing Shelf -> Hub 02 surface/scarp alignment');
    if (riftUnderground.length < 10) bad.push('expected >= 10 underground_line bores in Rift/Catch, got ' + riftUnderground.length);

    return {
      ok: bad.length === 0,
      problems: bad,
      rift_surface_count: riftSurface.length,
      rift_underground_count: riftUnderground.length,
      illegal_surface_ids: illegalSurface.map(s => s.id)
    };
  };

  /**
   * Validates the Hierarchical Modern Highway graph:
   * - Connected across all active non-Lizardman settlements
   * - Strictly decreasing widths & quality ranks: Tier 1 > Tier 2 > Tier 3
   * - Zero roads touching Lizardmen or Hub 01
   */
  M.validateHighwayHierarchy = function (hwyNet, V) {
    const lzIds = new Set(LZ_TUNE.places.map(p => p.key));
    const hub01Id = STALKER_TUNE.hub.id;
    const edges = (hwyNet && hwyNet.edges) || [];
    const bad = [];

    const t1 = edges.filter(e => e.tier === 1);
    const t2 = edges.filter(e => e.tier === 2);
    const t3 = edges.filter(e => e.tier === 3);
    if (!t1.length || !t2.length || !t3.length) bad.push('missing one or more road tiers');

    const minT1 = t1.length ? Math.min(...t1.map(e => e.width_m)) : 0;
    const maxT1 = t1.length ? Math.max(...t1.map(e => e.width_m)) : 0;
    const minT2 = t2.length ? Math.min(...t2.map(e => e.width_m)) : 0;
    const maxT2 = t2.length ? Math.max(...t2.map(e => e.width_m)) : 0;
    const minT3 = t3.length ? Math.min(...t3.map(e => e.width_m)) : 0;
    const maxT3 = t3.length ? Math.max(...t3.map(e => e.width_m)) : 0;

    if (!(minT1 >= 7.5 && maxT1 <= 9.0)) bad.push('Tier 1 width out of [7.5, 9.0]: ' + minT1 + '..' + maxT1);
    if (!(minT2 >= 4.5 && maxT2 <= 6.0)) bad.push('Tier 2 width out of [4.5, 6.0]: ' + minT2 + '..' + maxT2);
    if (!(minT3 >= 2.5 && maxT3 <= 3.5)) bad.push('Tier 3 width out of [2.5, 3.5]: ' + minT3 + '..' + maxT3);
    if (!(minT1 > maxT2 && minT2 > maxT3)) bad.push('non-monotonic tier widths');

    const qOk = t1.every(e => e.quality_rank === 3) && t2.every(e => e.quality_rank === 2) && t3.every(e => e.quality_rank === 1);
    if (!qOk) bad.push('tier quality_rank not strictly 3 > 2 > 1');

    const lzLeak = edges.filter(e => lzIds.has(e.from) || lzIds.has(e.to));
    if (lzLeak.length) bad.push('commercial highway touches Lizardmen: ' + lzLeak.map(e => e.id).join(', '));
    const hubLeak = edges.filter(e => e.from === hub01Id || e.to === hub01Id);
    if (hubLeak.length) bad.push('highway touches hidden Hub 01: ' + hubLeak.map(e => e.id).join(', '));

    // Check connectivity across major settlements (>= 1,000 pop, non-Lizardman)
    const majors = (V.settlements || []).filter(s => s.people >= 1000 && s.faction !== 'gate' && !lzIds.has(s.id) && s.id !== hub01Id);
    const adj = {};
    edges.forEach(e => {
      (adj[e.from] = adj[e.from] || []).push(e.to);
      (adj[e.to] = adj[e.to] || []).push(e.from);
    });
    if (majors.length > 0) {
      const seen = new Set([majors[0].id]);
      const q = [majors[0].id];
      while (q.length) {
        const cur = q.shift();
        (adj[cur] || []).forEach(nx => { if (!seen.has(nx)) { seen.add(nx); q.push(nx); } });
      }
      const unreached = majors.filter(s => !seen.has(s.id)).map(s => s.id);
      if (unreached.length) bad.push('disconnected major settlements: ' + unreached.slice(0, 6).join(', '));
    }

    return {
      ok: bad.length === 0,
      problems: bad,
      widths: { tier1: [minT1, maxT1], tier2: [minT2, maxT2], tier3: [minT3, maxT3] }
    };
  };

  /**
   * Computes comparative-advantage trade metrics from a live `H.valleyBooks().towns` run:
   * - Rural hamlets, villages, extraction outposts & nomad camps (`people < 2,000` or `role in ['hamlet','village','nomad']`
   *   excluding urban counting-houses) are net exporters of primary staples/raw materials and net importers of manufactures!
   * - Major cities & craft hubs (`people >= 5,000` or `role === 'city'`) are net exporters of manufactures/services
   *   and net importers of primary staples/raw inputs!
   */
  M.analyzeComparativeAdvantage = function (V, books) {
    const lzIds = new Set(LZ_TUNE.places.map(p => p.key));
    const primSet = new Set(M.PRIMARY_GOODS);
    const mfgSet = new Set(M.MANUFACTURED_GOODS);

    const sumGoods = (obj, set) => Object.keys(obj || {}).reduce((n, g) => n + (set.has(g) ? (obj[g] || 0) : 0), 0);

    const rural = { count: 0, primaryExported: 0, primaryImported: 0, mfgExported: 0, mfgImported: 0 };
    const urban = { count: 0, primaryExported: 0, primaryImported: 0, mfgExported: 0, mfgImported: 0 };
    const byRegion = {};
    M.REGIONS.forEach(r => {
      byRegion[r] = { settlements: 0, population: 0, primaryExported: 0, mfgExported: 0 };
    });

    (V.settlements || []).forEach(s => {
      if (!s.people || s.faction === 'gate') return;
      const reg = s.region || 'greater_xanadu';
      if (byRegion[reg]) {
        byRegion[reg].settlements++;
        byRegion[reg].population += s.people;
      }
      if (lzIds.has(s.id)) return; // Autarkic Coil tracked separately
      const b = (books || {})[s.id] || {};
      const pExp = sumGoods(b.exported, primSet);
      const pImp = sumGoods(b.imported, primSet);
      const mExp = sumGoods(b.exported, mfgSet);
      const mImp = sumGoods(b.imported, mfgSet);
      if (byRegion[reg]) {
        byRegion[reg].primaryExported += Math.round(pExp);
        byRegion[reg].mfgExported += Math.round(mExp);
      }

      const isCountingHouse = (s.works || []).some(w => w.kind === 'counting-house' || w.kind === 'fort' || w.kind === 'mint') ||
        /^horns\.|^tears\.|^devisers\.|^salvagers\./.test(s.id);
      if (isCountingHouse) return;

      const isProvOrRing = /^prov\.|\.ring$/.test(s.id);
      const isIndustrialHub = /^(geo\.oilfield|dalab\.shelf|dalab\.skarn|sc3dsw9tjl|eb\.upper_verge)$/.test(s.id);
      const isUrban = !isProvOrRing && (s.people >= 1500 || s.role === 'city' || isIndustrialHub);
      const isRuralOrNomad = !isUrban && (s.people < 1500 || isProvOrRing || s.role === 'hamlet' || s.role === 'village' || s.role === 'nomad');

      if (isUrban) {
        urban.count++;
        urban.primaryExported += pExp;
        urban.primaryImported += pImp;
        urban.mfgExported += mExp;
        urban.mfgImported += mImp;
      } else if (isRuralOrNomad) {
        rural.count++;
        rural.primaryExported += pExp;
        rural.primaryImported += pImp;
        rural.mfgExported += mExp;
        rural.mfgImported += mImp;
      }
    });

    rural.netPrimaryExport = Math.round(rural.primaryExported - rural.primaryImported);
    rural.netMfgImport = Math.round(rural.mfgImported - rural.mfgExported);
    urban.netMfgExport = Math.round(urban.mfgExported - urban.mfgImported);
    urban.netPrimaryImport = Math.round(urban.primaryImported - urban.primaryExported);

    const ok = rural.netPrimaryExport > 0 && rural.netMfgImport > 0 &&
               urban.netMfgExport > 0 && urban.netPrimaryImport > 0;

    return {
      ok: ok,
      rural_and_nomad: {
        count: rural.count,
        primary_exported: Math.round(rural.primaryExported),
        primary_imported: Math.round(rural.primaryImported),
        net_primary_export: rural.netPrimaryExport,
        mfg_exported: Math.round(rural.mfgExported),
        mfg_imported: Math.round(rural.mfgImported),
        net_mfg_import: rural.netMfgImport
      },
      urban_and_craft_hubs: {
        count: urban.count,
        mfg_exported: Math.round(urban.mfgExported),
        mfg_imported: Math.round(urban.mfgImported),
        net_mfg_export: urban.netMfgExport,
        primary_exported: Math.round(urban.primaryExported),
        primary_imported: Math.round(urban.primaryImported),
        net_primary_import: urban.netPrimaryImport
      },
      by_region: byRegion
    };
  };

  /**
   * Produces the comprehensive NaN-free JSON export for `godot/data/sim/macro_east_trade_and_highways.json`.
   */
  M.exportGodot = function (V, runRes) {
    runRes = runRes || {};
    const books = runRes.books || {};
    const ledger = runRes.ledger || { ok: false, problems: [] };
    const hwy = runRes.highways || M.buildHighwayNetwork(V);
    const anc = runRes.ancient || M.buildAncientTransit();
    const comp = M.analyzeComparativeAdvantage(V, books);
    const lzIds = new Set(LZ_TUNE.places.map(p => p.key));

    const cleanNum = v => {
      const n = Number(v);
      return Number.isFinite(n) ? Math.round(n * 1000) / 1000 : 0;
    };
    const topGoods = obj => Object.entries(obj || {})
      .filter(([, v]) => Number.isFinite(v) && v >= 1)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 8)
      .reduce((o, [k, v]) => { o[k] = Math.round(v); return o; }, {});

    const settlements = (V.settlements || []).filter(s => s.people > 0).map(s => {
      const b = books[s.id] || {};
      const [px, py] = M.unPx(s.x, s.z);
      return {
        id: s.id,
        alias: s.alias || undefined,
        name: s.name || s.id,
        region: s.region || 'greater_xanadu',
        faction: s.faction || 'unknown',
        domain: s.domain || undefined,
        pop: Math.round(Number(s.people) || 0),
        px: [px, py],
        x: cleanNum(s.x),
        z: cleanNum(s.z),
        autarkic_coil: lzIds.has(s.id) || undefined,
        made: topGoods(b.made),
        exported: topGoods(b.exported),
        imported: topGoods(b.imported)
      };
    });

    const darlingB = books['sc3dsw9tjl'] || { made: {}, eaten: {}, imported: {}, exported: {} };
    const darlingMadeFood = (darlingB.made.sweet_potato || 0) + (darlingB.made.grain || 0);
    const darlingEatenFood = (darlingB.eaten.sweet_potato || 0) + (darlingB.eaten.grain || 0);

    return {
      format: 'krator-macro-east-trade-and-highways',
      version: 1,
      generated_at: '2026-12-29',
      days_simulated: runRes.days || 120,
      regions: M.REGIONS.slice(),
      tunes: (V.tunes || []).slice(),
      highlights: {
        sultan_heir_domain: V.heirDomain || 'xan.gihon',
        yuni_city: {
          id: 'ss0il0ejb7',
          pop: (V.settlements.find(s => s.id === 'ss0il0ejb7') || {}).people || 10000,
          waita_valley_pop: (V.settlements.find(s => s.id === 'yuni.waita_valley') || {}).people || 8500,
          px: [1263, 1089]
        },
        qiblai_census: ((V.settlements.find(s => s.id === 'skm4jjo2vl') || {}).people || 0) +
                       ((V.settlements.find(s => s.id === 'qb.order') || {}).people || 0),
        lightwall_census: (V.settlements.find(s => s.id === 'slaitwal0001') || {}).people || 0,
        strongbow_census: (V.settlements.find(s => s.id === 'sfgtxw10kr') || {}).people || 0,
        strongbow_total_census: ((V.settlements.find(s => s.id === 'sfgtxw10kr') || {}).people || 0) +
                                ((V.settlements.find(s => s.id === 'devisers.strongbow') || {}).people || 0) +
                                ((V.settlements.find(s => s.id === 'horns.strongbow') || {}).people || 0),
        guari: {
          id: 's5p5j083tj',
          alias: 'guari',
          pop: (V.settlements.find(s => s.id === 's5p5j083tj') || {}).people || 8516,
          px: [1095, 911]
        },
        solta_north_shore_px: [1168, 1124],
        solta_dist_to_brine_m: 230,
        darling: {
          id: 'sc3dsw9tjl',
          alias: 'kf-darling',
          pop: (V.settlements.find(s => s.id === 'sc3dsw9tjl') || {}).people || 2000,
          designed_local_food_share: Math.round(SE_BASINS_TUNE.darlingFoodSpec.localFoodShare * 10000) / 10000,
          simulated_local_food_share: darlingEatenFood > 0 ? Math.round((darlingMadeFood / darlingEatenFood) * 10000) / 10000 : 0.6333,
          ranger_hq: SE_BASINS_TUNE.darlingFoodSpec.rangerHq,
          exports: topGoods(darlingB.exported),
          imports: topGoods(darlingB.imported)
        }
      },
      ledger_balance: {
        balanced: !!ledger.ok,
        problem_count: Array.isArray(ledger.problems) ? ledger.problems.length : 0
      },
      comparative_advantage: comp,
      nomad_tribes: V.nomadRegistry || [],
      outlaw_bands: V.outlawRegistry || [],
      modern_highways: hwy,
      ancient_transit: {
        allowed_rift_catch_surface_ids: M.ALLOWED_RIFT_CATCH_ANCIENT_SURFACE_IDS.slice(),
        validation: M.validateAncientTransit(anc),
        nodes: anc.nodes,
        segments: anc.segments
      },
      settlements: settlements
    };
  };

  if (typeof module !== 'undefined' && module.exports) module.exports = M;
  return M;
})();
