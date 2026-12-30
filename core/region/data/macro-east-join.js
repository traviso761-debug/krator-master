// ================================================================= CORE/REGION DATA — 7-Region Macro East Tune & Highways [G data]
// Unified 7-Region Economic Synthesis, Comparative-Advantage Trade Ledger, Hierarchical Modern Highway Graph,
// and Strict Ex-Ancient Surface vs. Underground `Line` Transit Network:
//   1. `greater_xanadu`  (Xanadu Sultanate, Oidong/Longsong, Catch/Twins, Bowl + GX Placed, Stalker Gate, West Rift, Lizardmen)
//   2. `se_basins`       (Kyrene's Fall / Darling `kf-darling`, Ostrukh-on-Water, Spindle Fan, Pit-Head 04, Sill, Ricochet)
//   3. `sedesert`        (W9 Hullfall, W8 Mulberry, W6 Wagonhold, W4 Riceford, W3 Saltcross, W1 Starfall, W2 Horsewell,
//                         W5 Windrock / Wadi Winda, Shade, Wāhat al-Shamal, Cline, Shamal & Winda nomads, BF-12, BF-05)
//   4. `e_badlands`      (Upper Verge, Rifar al-Dhahab, Rīfar al-Qaṣr, Wādī al-Ṣakhr, Rīfar al-Milḥ, East-of-Jabal & Danakil nomads, BF-18, BF-19)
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
    'grain', 'potato', 'sweet_potato', 'produce', 'fungus', 'fish', 'shrimp', 'eggs', 'fruit', 'dates', 'figs', 'nut',
    'meat', 'dairy', 'cheese', 'honey', 'herbs', 'cacao', 'tea', 'coffee', 'saffron', 'fodder', 'beasts', 'mounts',
    'wool', 'fibre', 'mats', 'hides', 'ivory', 'feathers', 'silk', 'latex', 'lacquersap',
    'salt', 'soda', 'potash', 'saltpeter', 'nitre', 'gypsum', 'lime', 'sulfur', 'ice', 'peat', 'slate', 'obsidian',
    'resin', 'dragon_resin', 'frankincense', 'wax', 'machine_wax', 'hearthseed',
    'timber', 'charcoal', 'copper', 'coppersalt', 'tin', 'iron_ore', 'goldore', 'gold', 'silver', 'rareearths',
    'opal', 'crystal', 'pearls', 'scrap', 'salvage', 'alloy', 'petroleum', 'bitumen'
  ];

  M.MANUFACTURED_GOODS = [
    'tools', 'iron', 'bronze', 'brass', 'cloth', 'brocade',
    'kerosene', 'petrol', 'lubricant', 'explosives', 'powder',
    'glass', 'moonglass', 'lenses', 'pottery', 'ceramics', 'brick', 'casks', 'joinery',
    'books', 'paper', 'almanacs', 'candles', 'medicine', 'opium',
    'inferior_biogel', 'genecraft', 'instruments',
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
   * Returns the complete set of autarkic Lizardman Coil settlement IDs (including planned sites such as Caiman & Draco).
   */
  M.lizardIdSet = function (V) {
    const set = new Set(LZ_TUNE.places.map(p => p.key));
    if (Array.isArray(LZ_TUNE.plannedPlaces)) {
      LZ_TUNE.plannedPlaces.forEach(p => set.add(p.key));
    }
    ((V && V.settlements) || []).forEach(s => {
      if (s && (s.faction === 'lizardmen' || /^lz\./.test(s.id))) set.add(s.id);
    });
    return set;
  };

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

    // 1. Base Greater Xanadu + West Rift + Catch + Bowl (+ GX Placed) + Stalker + Lizardmen (incl. planned Caiman, Draco, 6.5k Tubes, etc.)
    const Vgx = SOUTH_JOIN.valley(Px, Pl, {
      scale: o.gxScale == null ? 250 : o.gxScale,
      lsScale: o.lsScale == null ? 50 : o.lsScale,
      cityScale: 250,
      townScale: 100,
      villageScale: 50,
      bulkScale: 500,
      lzScale: o.lzScale == null ? 150 : o.lzScale,
      lzBulk: o.lzBulk == null ? 300 : o.lzBulk,
      bowlScale: o.bowlScale == null ? 100 : o.bowlScale,
      plannedSites: o.plannedSites !== false,
      gxPlaced: true,
      allot: o.allot !== false,
      raids: o.raids === false ? false : { offMap: false }
    });
    Vgx.settlements.forEach(s => { s.region = s.region || 'greater_xanadu'; });

    // Reconcile West-Rift Dalab, Tungang 50/50 Dual Arcologies, Fellgang & Kimr pins/populations to west_rift_sites.json
    // (carving Kouldmauf, Chimsfod, Silbabruk, Kopafol, Benchhold & Sautgeit out of wr.basin, and Skalphorn/Kraghoul/Sunstep
    // out of wr.fells, so zero people are double-counted while standalone test-wr-fellgangs.js / test-five-tunes.js stay untouched!)
    Vgx.settlements = Vgx.settlements.map(s => {
      if (s.id === 'dalab.shelf') {
        const p = M.px(461.43, 1160.39);
        return Object.assign({}, s, {
          alias: 'sw96wqyc7j',
          name: 'Shelf (Station #2 50/50 Dalab Surface Apron & L1-L2 Entrance Biogel Courts)',
          people: 3500, x: p.x, z: p.z
        });
      }
      if (s.id === 'dalab.ledge') {
        return Object.assign({}, s, {
          alias: 'sxyznayzgc',
          name: 'Ledge (Station #4 50/50 Dalab Shore/Head, L1-L2 Entrance Vats & Gene Bank)',
          people: 5000
        });
      }
      if (s.id === 'tg.fower') {
        const k = 5000 / 1500;
        const st = {};
        Object.keys(s.start || {}).forEach(g => { st[g] = Math.ceil(s.start[g] * k); });
        const wks = (s.works || []).map(w => w.rate > 0 ? Object.assign({}, w, { rate: w.rate * k }) : w);
        return Object.assign({}, s, {
          alias: 'loj.fower',
          name: 'Loj Fower (Tungang 50/50 Arcology Interior & 1.3 km Multi-Beast Cliff Lifts at Ledge)',
          people: 5000, start: st, works: wks
        });
      }
      if (s.id === 'wr.nulab') {
        return Object.assign({}, s, {
          alias: 'ssk1wsnjjd',
          name: 'Nulab (Dalab Great Lake Breadbasket, Copper Works & Two Horns Embassy)',
          people: 10000
        });
      }
      if (s.id === 'wr.basin') {
        return Object.assign({}, s, {
          name: 'Great Lake Basin Countryside (SD1-SD2 Mound-Hundred KHAMLET Villages)',
          people: 48400
        });
      }
      if (s.id === 'dalab.skarn') {
        const k = 475 / 400;
        const st = {};
        Object.keys(s.start || {}).forEach(g => { st[g] = Math.ceil(s.start[g] * k); });
        return Object.assign({}, s, {
          alias: 'sd3.skarnpit',
          name: 'Skarnpit (Dalab High Contact-Skarn Mining Hamlet & Giant Sledgeway)',
          people: 475, start: st
        });
      }
      if (s.id === 'wr.barricade') {
        const p = M.px(283, 1341);
        return Object.assign({}, s, {
          alias: 'fg.barricade',
          name: 'Barricade (Firebliss Pass-Wall Pueblo over Gate & Live River Culvert)',
          x: p.x, z: p.z
        });
      }
      if (s.id === 'wr.coppersmiths') {
        const p = M.px(320, 1248);
        return Object.assign({}, s, { alias: 'fg.coppersmiths', x: p.x, z: p.z });
      }
      if (s.id === 'wr.fells') {
        return Object.assign({}, s, { people: 1450 });
      }
      if (s.id === 'gate.kimr') {
        const p = M.px(383, 1478);
        return Object.assign({}, s, {
          alias: 'km.tawn-geid',
          name: 'Tawn Geid & Hall of Heroes Keeper Village',
          people: 500, x: p.x, z: p.z
        });
      }
      if (s.id === 'dalab.thalaba') {
        const scD = s.scale || 50;
        const rD = (perYr, crew) => perYr / (Math.max(1, Math.round(crew / scD)) * scD * 365 * 12);
        return Object.assign({}, s, {
          alias: 'thalaba_dalab',
          name: 'The Dalab Trade Mission & Bio-Hub at Thalaba (The Green Bench & House of the Radiating Eye)',
          start: Object.assign({}, s.start, {
            inferior_biogel: 2400, genecraft: 360, medicine: 900, herbs: 1800, wax: 1400, hearthseed: 18
          }),
          works: (s.works || []).concat([
            { id: 'dalab.thalaba.biogel', kind: 'biogel-vat-hall', name: 'Sulfur-Fed Vat-Biogel Fermentation Hall (8 celadon tuns)', crew: scD, out: ['inferior_biogel'], rate: rD(18000, scD), cap: 26000 },
            { id: 'dalab.thalaba.genecraft', kind: 'coldchain-pack', name: 'Dalab Cold-Chain Genecraft & Hormone Dispensary Line', crew: scD, out: ['genecraft'], rate: rD(2400, scD), cap: 4500 },
            { id: 'dalab.thalaba.medicine', kind: 'healers-hall', name: 'Healers\' Hall & Alpine Apothecary', crew: scD, out: ['medicine'], rate: rD(6500, scD), cap: 10000 },
            { id: 'dalab.thalaba.herbs', kind: 'gene-garden', name: '38 °C Heated Godshearth Thermosynthetic Gene-Garden', crew: scD, out: ['herbs'], rate: rD(14000, scD), cap: 20000 },
            { id: 'dalab.thalaba.wax', kind: 'hearth-wax-shed', name: 'Godshearth Hearth-Wax & Seed-Vault Sorting Shed', crew: scD, out: ['wax'], rate: rD(8000, scD), cap: 14000 },
            { id: 'dalab.thalaba.hearthseed', kind: 'seed-vault', name: 'Subterranean Highland Seed Bank & Jar #217 Nursery', crew: scD, out: ['hearthseed'], rate: rD(40, scD), cap: 160 }
          ])
        });
      }
      if (s.id === 'devisers.thalaba') {
        const scDv = s.scale || 50;
        const rDv = (perYr, crew) => perYr / (Math.max(1, Math.round(crew / scDv)) * scDv * 365 * 12);
        return Object.assign({}, s, {
          start: Object.assign({}, s.start, { instruments: 280, candles: 480 }),
          works: (s.works || []).concat([
            { id: 'devisers.thalaba.instruments', kind: 'devisers-bench', name: 'Rare Devisers\' Expedition Head brass & moonglass instrument hall', crew: scDv, out: ['instruments'], rate: rDv(1800, scDv), cap: 3600 },
            { id: 'devisers.thalaba.candles', kind: 'wax-works', name: 'Thalaba Devisers\' hearth-wax lamp & candle shop', crew: scDv, out: ['candles'], rate: rDv(3200, scDv), cap: 5400 }
          ])
        });
      }
      return s;
    });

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
            { id: 's5p5j083tj.dye', kind: 'dyeworks', name: 'Guari cochineal & puna-lichen cloth dyeworks', crew: 100, out: ['dye'], rate: rateEh(24000, 100), cap: 36000 },
            { id: 's5p5j083tj.mantles', kind: 'weavers', name: 'Guari Four-Benches cushion-wool mantle looms', crew: 150, out: ['cloth'], rate: rateEh(54000, 150), cap: 80000 },
            { id: 's5p5j083tj.bronze', kind: 'foundry', name: 'Guari highland tin-bronze foundry', crew: 100, out: ['bronze'], rate: rateEh(44000, 100), cap: 65000 },
            { id: 's5p5j083tj.tools', kind: 'tool-forge', name: 'Guari bronze & iron mattock, bell & loom-tool smithies', crew: 150, out: ['tools'], rate: rateEh(68000, 150), cap: 95000 }
          );
          out.start.sweet_potato = 65000;
          out.start.goldwork = 600;
          out.start.dye = 3600;
          out.start.bronze = 6500;
          out.start.cloth = Math.max(out.start.cloth || 0, 14000);
          out.start.tools = Math.max(out.start.tools || 0, 12000);
        }
        return out;
      });

    // Helper for Eastern Highlands bulk rural ayllus & Hill Talei steadings (`PROPOSAL-GUARI-TALOVOLCI.md` §1.3 T1–T4: +43,688 -> 68,000)
    const mkEhProv = (id, parent, name, faction, role, camp, px, py, pop, sc, makeMap, extraDiet) => {
      const pt = M.px(px, py);
      const rateP = (perYr, crew) => perYr / (Math.max(1, Math.round(crew / sc)) * sc * 365 * 12);
      const eats = Object.assign({
        grain: 156 * D, cheese: 12 * D, salt: 5.8 * D, tea: 1.2 * D, tools: 0.65 * D, cloth: 1.1 * D, water: 10
      }, extraDiet || {});
      const start = { water: pop * 18 * 14, fodder: pop * 2 * 14 };
      Object.keys(eats).forEach(g => {
        if (g === 'water') return;
        const isMfg = (g === 'tools' || g === 'cloth' || g === 'pottery' || g === 'spirits');
        const buf = (isMfg && !(makeMap && makeMap[g])) ? 36 : 390;
        start[g] = Math.ceil(pop * eats[g] * buf);
      });
      const works = [
        { id: id + '.market', kind: 'market', name: name + ' ayllu cancha', crew: sc, out: [], rate: 0 },
        { id: id + '.well', kind: 'well', name: name + ' contact springs & flush bogs', crew: sc, out: ['water'], rate: rateP(pop * 18 * 365, sc), cap: pop * 18 * 15, site: { kind: 'aquifer', amount: pop * 18 * 15, regen: pop * 18 } },
        { id: id + '.fodder', kind: 'pasture', name: name + ' ichu & cushion pastures', crew: sc, out: ['fodder'], rate: rateP(pop * 2 * 365, sc), cap: pop * 2 * 15, site: { kind: 'ichu', amount: pop * 2 * 15, regen: pop * 2 } }
      ];
      Object.keys(makeMap || {}).forEach(g => {
        const perYr = makeMap[g];
        const wc = Math.max(sc, Math.round(pop * 0.12));
        works.push({ id: id + '.' + g, kind: g === 'grain' ? 'terraces' : (g + '-works'), name: name + ' ' + g, crew: wc, out: [g], rate: rateP(perYr, wc), cap: Math.max(6000, Math.round(perYr * 1.2)) });
        start[g] = Math.max(start[g] || 0, Math.round(perYr * 0.16));
      });
      return { id, parent, bulk: true, name, region: 'e_highlands', role, camp: !!camp, faction, people: pop, x: pt.x, z: pt.z, scale: sc, eats, keepDays: 18, start, works };
    };

    // Add extended Eastern Highlands rural resource hamlet, puna pastoralists & T1-T4 / Hill Talei rural ayllus (keeping standalone `test-ehighlands.js` untouched!)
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
      },
      mkEhProv('prov.eh.t1_guari_benches', 's5p5j083tj', 'T1 Qollana Guari Wet-Bench & Iziz-Slope 39 Terrace Ayllus', 'tiguantin', 'village', false, 1099, 908, 13200, 400,
        { grain: 2850000, sweet_potato: 580000, wool: 185000, cheese: 220000, meat: 240000 }, { sweet_potato: 26 * D }),
      mkEhProv('prov.eh.t2_hatun_puna', 'sguariumapa1', 'T2 Hatun Puna 18 Cushion-Wool, Wormwick & Fumarole Ayllus', 'tiguantin', 'nomad', true, 1108, 833, 4800, 350,
        { grain: 880000, wool: 165000, cheese: 160000, meat: 280000, sulfur: 95000, wax: 38000, silver: 4500 }, { cheese: 24 * D, meat: 42 * D }),
      mkEhProv('prov.eh.t3_cloud_terraces', 'sguarikallp1', 'T3 Hanan Tiguantin 40 Northern Cloud-Terrace & Ragbark Ayllus', 'tiguantin', 'village', false, 1100, 838, 13800, 400,
        { grain: 2980000, charcoal: 460000, honey: 64000, tea: 82000, wool: 175000, cheese: 225000, iron_ore: 165000 }, {}),
      mkEhProv('prov.eh.t4_chaki_escarp', 'sguarichaki1', 'T4 Chaki Punku 9 Eastern Lee-Slope Nitre & Oasis Ayllus', 'tiguantin', 'village', false, 1165, 869, 2888, 300,
        { grain: 610000, nitre: 185000, wool: 58000, cheese: 52000, meat: 65000 }, {}),
      mkEhProv('prov.eh.talei_steadings', 'stalei000001', 'Hill Talei Rural Burdinola Bloomeries & Alpine Sheep-Walk Steadings', 'hill_talei', 'village', false, 1037, 1044, 9000, 350,
        { grain: 1850000, cheese: 260000, wool: 175000, iron_ore: 240000, charcoal: 210000, meat: 180000 }, { cheese: 20 * D })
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
      const start = { water: pop * 22 * 14, fodder: pop * 2 * 14 };
      Object.keys(eats).forEach(g => {
        if (g === 'water') return;
        const buf = ((g === 'tools' || g === 'cloth') && role !== 'town' && !(makeMap && makeMap[g])) ? 30 : 380;
        start[g] = Math.ceil(pop * eats[g] * buf);
      });
      const works = [
        { id: id + '.market', kind: 'market', name: name + ' market', crew: sc, out: [], rate: 0 },
        { id: id + '.well', kind: 'well', name: name + ' spring & cisterns', crew: sc, out: ['water'], rate: rateGx(pop * 22 * 365, sc), cap: pop * 22 * 15, site: { kind: 'aquifer', amount: pop * 22 * 15, regen: pop * 22 } },
        { id: id + '.fodder', kind: 'pasture', name: name + ' pasture & fodder', crew: sc, out: ['fodder'], rate: rateGx(pop * 2 * 365, sc), cap: pop * 2 * 15, site: { kind: 'pasture', amount: pop * 2 * 15, regen: pop * 2 } }
      ];
      Object.keys(makeMap || {}).forEach(g => {
        const perYr = makeMap[g];
        const wc = Math.max(sc, Math.round(pop * 0.12));
        works.push({ id: id + '.' + g, kind: g + '-works', name: name + ' ' + g, crew: wc, out: [g], rate: rateGx(perYr, wc), cap: Math.max(4000, Math.round(perYr * 1.2)) });
        start[g] = Math.max(start[g] || 0, Math.round(perYr * 0.15));
      });
      return { id, name, region: 'greater_xanadu', role, faction, people: pop, x: pt.x, z: pt.z, scale: sc, eats, keepDays: 18, start, works };
    };

    // Zero-metal Kimr pueblo constructor (`04-KIMR-PUEBLOS-AND-HALL-GODOT.md` §1.1: 0.00 metalness everywhere; obsidian/bone tools & sewn hides)
    const mkKimrPin = (id, name, role, px, py, pop, sc, makeMap) => {
      const pt = M.px(px, py);
      const rateKm = (perYr, crew) => perYr / (Math.max(1, Math.round(crew / sc)) * sc * 365 * 12);
      const eats = { grain: 138 * D, meat: 56 * D, fruit: 10 * D, salt: 5.5 * D, water: 10 };
      const start = { water: pop * 20 * 14, fodder: pop * 2 * 14 };
      Object.keys(eats).forEach(g => {
        if (g === 'water') return;
        start[g] = Math.ceil(pop * eats[g] * 380);
      });
      const works = [
        { id: id + '.kiva', kind: 'market', name: name + ' kiva court & plinth stores', crew: sc, out: [], rate: 0 },
        { id: id + '.well', kind: 'well', name: name + ' mesa cisterns', crew: sc, out: ['water'], rate: rateKm(pop * 20 * 365, sc), cap: pop * 20 * 15, site: { kind: 'aquifer', amount: pop * 20 * 15, regen: pop * 20 } },
        { id: id + '.fodder', kind: 'pasture', name: name + ' graben browse', crew: sc, out: ['fodder'], rate: rateKm(pop * 2 * 365, sc), cap: pop * 2 * 15, site: { kind: 'pasture', amount: pop * 2 * 15, regen: pop * 2 } }
      ];
      Object.keys(makeMap || {}).forEach(g => {
        const perYr = makeMap[g];
        const wc = Math.max(sc, Math.round(pop * 0.14));
        works.push({ id: id + '.' + g, kind: g + '-works', name: name + ' ' + g, crew: wc, out: [g], rate: rateKm(perYr, wc), cap: Math.max(3000, Math.round(perYr * 1.2)) });
        start[g] = Math.max(start[g] || 0, Math.round(perYr * 0.18));
      });
      return { id, name, region: 'greater_xanadu', role, faction: 'kimr', people: pop, x: pt.x, z: pt.z, scale: sc, eats, keepDays: 18, start, works };
    };

    const gxExtraSetts = [
      mkGxPin('siridesc0001', 'Rēnbō-Phāl (Head Monastery of the Iridescent Order, Qiblai\'s Turquoise Great Monastery)', 'xanadu', 'hamlet', 1016, 1655, 300, 25,
        { glass: 18000, lenses: 1200, books: 650, fruit: 48000, grain: 52000 }),
      mkGxPin('sxanwestroad01', 'Wesṭ-Rōḍ (West-Road Foothill Orchard Village & Caravan Halt)', 'xanadu', 'hamlet', 778, 1479, 400, 25,
        { fruit: 96000, grain: 125000, timber: 34000 }),
      mkGxPin('sxanrimfarm01', 'Rim-Phārm (Barāiṭ Ḍrāi Rim-Plain Farm Village)', 'xanadu', 'hamlet', 795, 1482, 240, 25,
        { grain: 142000, fruit: 24000 }),
      Object.assign(
        mkGxPin('slonhq0jgv', 'Loj Nahn / The Pile (Station #9 Cube Tungang Arcology Hold)', 'tungang', 'town', 720, 1567, 1000, 25,
          { bronze: 22000, tools: 26000, scrap: 38000, alloy: 16000, grain: 140000 }),
        { alias: 'tg.nahn' }
      ),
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
        { grain: 195000, timber: 54000, charcoal: 44000, hides: 20000, wool: 22000 }),

      // Planned Dalab & 50/50 Tungang Dual-Arcology Settlements (`02-NEW-DALAB-SETTLEMENTS-GODOT.md` & `west_rift_sites.json`)
      Object.assign(
        mkGxPin('tg.tuu', 'Loj Tuu (Tungang 50/50 Arcology Interior & Climbing Spiral Bores at Shelf)', 'tungang', 'town', 461.43, 1160.39, 3500, 50,
          { rareearths: 5200, tin: 18000, iron: 28000, scrap: 34000, tools: 22000, grain: 380000, meat: 75000 }),
        { parent: 'dalab.shelf' }
      ),
      mkGxPin('sd2.kouldmauf', 'Kouldmauf (West-Lake Kould Riba Grain-Barge & Drovers Salt Market Town)', 'dalab', 'town', 434, 1355, 3100, 50,
        { grain: 720000, fish: 95000, pottery: 46000, cloth: 26000, tools: 18000, meat: 68000 }),
      mkGxPin('sd2.chimsfod', 'Chimsfod (Chimes Riba Gorge-Head Ford, Copper & Gold Crucible Smelter Town)', 'dalab', 'town', 460, 1380, 2900, 50,
        { copper: 72000, gold: 2200, bronze: 22000, tools: 26000, grain: 540000, fish: 72000, meat: 62000 }),
      mkGxPin('sd2.silbabruk', 'Silbabruk (Big Silba Bruk Silver-Lead Cupellation, Mist-Tea & Orchard Town)', 'dalab', 'town', 462, 1366, 2400, 50,
        { silver: 5400, tea: 32000, fruit: 98000, pottery: 28000, cloth: 20000, grain: 450000, meat: 52000 }),
      mkGxPin('sd2.kopafol', 'Kopafol (SW Skarn-Foot Copper, Sulfur & Iron Roasting/Smelting Town)', 'dalab', 'town', 436, 1375, 2200, 50,
        { copper: 64000, iron: 52000, sulfur: 32000, tools: 26000, grain: 410000, meat: 48000 }),
      mkGxPin('sd2.benchhold', 'Benchhold (Warm +932 m Chimes Shelf Frontier Hub & Station-6 Salvage Base)', 'dalab', 'hamlet', 476, 1389, 900, 25,
        { grain: 230000, fruit: 52000, timber: 48000, scrap: 28000, meat: 24000 }),
      mkGxPin('nd3.borgeit', 'Borgeit (Rift-Line North Portal Customs & Rare-Earth / Crucible Transfer Fort)', 'dalab', 'hamlet', 457, 1165, 800, 25,
        { iron: 28000, timber: 38000, grain: 155000, meat: 22000 }),
      mkGxPin('nd3.salpita', 'Salpita (Crest Road Tunnel North-Approach Saltpeter & Iron Fort)', 'dalab', 'hamlet', 482, 1192, 700, 25,
        { saltpeter: 38000, iron: 26000, grain: 135000, meat: 20000 }),
      mkGxPin('sd1.sautgeit', 'Sautgeit (Crest Road Tunnel +5,580 m South-Portal Avalanche Guardhouse)', 'dalab', 'hamlet', 477, 1245, 100, 25,
        { grain: 24000, meat: 6000 }),

      // Planned Fellgang Western Raider Pueblos (`05-FELLGANG-VILLAGES-CAMPS-AND-PUEBLOS-GODOT.md` §2.2)
      mkGxPin('fg.skalphorn', 'Skalphorn (Central Kopa-Rim Fellgang-Kimr Raider Pueblo)', 'wildcat', 'hamlet', 405, 1471, 650, 25,
        { meat: 44000, hides: 20000, scrap: 18000, grain: 125000 }),
      Object.assign(
        mkGxPin('skraghoul001', 'Kraghoul (SW Labyrinth-Saddle Hybrid Pueblo & Dalab-Giant Exile Haven)', 'wildcat', 'hamlet', 372, 1514, 500, 25,
          { meat: 38000, hides: 18000, obsidian: 14000, wool: 16000, grain: 98000 }),
        { alias: 'fg.kraghoul' }
      ),

      // Planned Kimr Sanctuary Ring & 8 Pueblos (`04-KIMR-PUEBLOS-AND-HALL-GODOT.md` §2 — strictly 0.00 metalness)
      mkKimrPin('km.vigil', 'Causeway Vigil (Nine Vigil Lodges at the Hall of Heroes Way Out)', 'hamlet', 365, 1474, 250, 25,
        { grain: 48000, meat: 22000, hides: 8000, ivory: 3200 }),
      mkKimrPin('km.east-watch', 'East Watch (Hall of Heroes Gorge Lock & Sole External Barter Ground)', 'hamlet', 386, 1473, 150, 25,
        { grain: 28000, meat: 14000, hides: 6000, gold: 800 }),
      mkKimrPin('km.north-toe', 'North Toe (Hall of Heroes Spring Megafauna Herd-Counters)', 'hamlet', 370, 1466, 100, 25,
        { grain: 20000, meat: 12000, hides: 5000 }),
      mkKimrPin('km.k1', 'K1 Tawn Leig Geid (Gate-Lake Kimr Great House & 9 Knob Hamlets)', 'village', 318, 1466, 1900, 50,
        { grain: 310000, meat: 145000, hides: 36000, ivory: 12000, wool: 22000 }),
      mkKimrPin('km.k2', 'K2 Tawn Shwfl (Shovel-Tusker Kimr Great House & 7 Knob Hamlets)', 'village', 308, 1514, 1600, 50,
        { grain: 260000, meat: 125000, hides: 32000, ivory: 14000 }),
      mkKimrPin('km.k3', 'K3 Tawn Padyg (Sacred Aurochs Rite Kimr Great House & 8 Knob Hamlets)', 'village', 251, 1483, 1700, 50,
        { grain: 275000, meat: 140000, hides: 34000, ivory: 11000, wool: 18000 }),
      mkKimrPin('km.k4', 'K4 Tawn Ffair (Firebliss-Gorge Kimr Great House & 6 Knob Hamlets)', 'village', 279, 1415, 1400, 50,
        { grain: 225000, meat: 108000, hides: 26000, obsidian: 22000 }),
      mkKimrPin('km.k5', 'K5 Tawn Wo\'r (Northern Lake-N Kimr Lesser Pueblo & 5 Knob Hamlets)', 'hamlet', 237, 1418, 1100, 50,
        { grain: 180000, meat: 92000, hides: 24000, ivory: 9500, wool: 16000 }),
      mkKimrPin('km.k6', 'K6 Tawn Rog (Artificial Plinth Kimr Lesser Pueblo & 5 Knob Hamlets)', 'hamlet', 292, 1478, 1100, 50,
        { grain: 180000, meat: 90000, hides: 22000, ivory: 8000 }),
      mkKimrPin('km.k7', 'K7 Tawn Nob (Knob-Garden Kimr Lesser Pueblo Feeding Hall Keepers)', 'hamlet', 338, 1495, 1200, 50,
        { grain: 210000, meat: 98000, hides: 24000, fruit: 32000 }),
      mkKimrPin('km.k8', 'K8 Tawn Sawt (South-Lake Kimr Lesser Pueblo incl. Seasonal Tawn Teibl)', 'hamlet', 259, 1550, 1000, 50,
        { grain: 165000, meat: 84000, hides: 20000, ivory: 8500 })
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
    const settlements = baseSetts.concat(allNewSetts).map(s => {
      if (!(s.people > 0) || !Array.isArray(s.works)) return s;
      const wIdx = s.works.findIndex(w => Array.isArray(w.out) && w.out.length === 1 && w.out[0] === 'water' && !w.batch && w.cap > s.people * 450);
      if (wIdx < 0) return s;
      const sc = s.scale || Vgx.scale || 250;
      const lDay = Math.max(25000, Math.ceil(s.people * (((s.eats && s.eats.water) || 15) + 5) * 1.3));
      const oldW = s.works[wIdx];
      const eff = Math.max(1, Math.round((oldW.crew || sc) / sc)) * sc;
      const newW = Object.assign({}, oldW, {
        rate: (lDay * 365) / (eff * 365 * 12),
        cap: lDay * 15,
        site: oldW.site ? Object.assign({}, oldW.site, { amount: lDay * 15, regen: lDay }) : undefined
      });
      const newWorks = s.works.slice();
      newWorks[wIdx] = newW;
      const newStart = Object.assign({}, s.start, { water: Math.max((s.start && s.start.water) || 0, lDay * 14) });
      return Object.assign({}, s, { works: newWorks, start: newStart });
    });
    const byId = {};
    settlements.forEach(s => { byId[s.id] = s; });

    // Merge goods cleanly
    const goods = Object.assign({}, Vgx.goods, {
      inferior_biogel: { unit: 'kg', kg_m3: 1040 },
      genecraft: { unit: 'kg', kg_m3: 820 },
      instruments: { unit: 'kg', kg_m3: 1200 },
      medicine: { unit: 'kg', kg_m3: 650 },
      herbs: { unit: 'kg', kg_m3: 240 }
    });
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
    // Wire Thalaba's 8-Zone Dalab Bio-Hub (`dalab.thalaba`) & Rare Devisers' Hall (`devisers.thalaba`) special goods
    // (`inferior_biogel`, `genecraft`, `medicine`, `herbs`, `wax`, `hearthseed`, `instruments`, `candles`) into Thalaba -> Phēr -> Erehwon!
    const addRoadExpect = (rid, targetId, expAdd, fromId, extraGoods) => {
      const rd = gxRoads.find(x => x.id === rid);
      if (!rd) return;
      if (fromId && extraGoods && rd.goods && Array.isArray(rd.goods[fromId])) {
        extraGoods.forEach(g => { if (rd.goods[fromId].indexOf(g) < 0) rd.goods[fromId].push(g); });
      }
      rd.expect = Object.assign({}, rd.expect);
      rd.expect[targetId] = Object.assign({}, rd.expect[targetId], expAdd);
    };
    addRoadExpect('dalab.sell.thalaba', 'xan.thalaba',
      { inferior_biogel: 42, genecraft: 5.5, medicine: 15, herbs: 24, wax: 20, hearthseed: 0.10 });
    addRoadExpect('devisers.sell.thalaba', 'xan.thalaba',
      { instruments: 4.2, candles: 7.5 });
    addRoadExpect('road.pher-thalaba', 'xan.pher',
      { inferior_biogel: 36, genecraft: 4.8, medicine: 12, herbs: 16, wax: 18, instruments: 3.4, candles: 5.0 },
      'xan.thalaba', ['inferior_biogel', 'genecraft', 'medicine', 'herbs', 'wax', 'hearthseed', 'instruments', 'candles']);
    addRoadExpect('lake.cross', 's57bkv9741',
      { inferior_biogel: 28, genecraft: 3.8, medicine: 9, wax: 14, instruments: 2.5 },
      'xan.pher', ['inferior_biogel', 'genecraft', 'medicine', 'herbs', 'wax', 'hearthseed', 'instruments', 'candles']);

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
      // Extended Greater Xanadu 5.1 pins: Iridescent Monastery, West-Road & Rim-Farm (H6), Loj Nahn (The Pile), 3 inland triads, Sunstep & 5 Warden towns
      mkBridge('road.gx.iridesc.lightwall', 'siridesc0001', 'slaitwal0001', 2, 14000,
        ['glass', 'lenses', 'books', 'fruit'], ['grain', 'fish', 'salt', 'tools', 'tea'],
        { siridesc0001: { salt: 4, tools: 2 }, slaitwal0001: { books: 1, fruit: 18 } }),
      mkBridge('road.gx.westroad.rimfarm', 'sxanwestroad01', 'sxanrimfarm01', 2, 14000,
        ['fruit', 'timber', 'grain'], ['salt', 'tools', 'cloth'],
        { sxanwestroad01: { salt: 5, tools: 2 } }),
      mkBridge('road.gx.rimfarm.fish', 'sxanrimfarm01', 'lk.fish-market', 3, 18000,
        ['grain', 'fruit', 'timber'], ['fish', 'salt', 'tools', 'cloth', 'pottery'],
        { sxanrimfarm01: { salt: 8, tools: 4 }, 'lk.fish-market': { grain: 75, fruit: 25 } }),
      mkBridge('road.warden.spire.pile', 'swardspire01', 'slonhq0jgv', 2, 16000,
        ['grain', 'fruit', 'timber', 'charcoal', 'tea', 'salt'], ['bronze', 'tools', 'scrap', 'alloy'],
        { swardspire01: { bronze: 5, tools: 6 }, slonhq0jgv: { fruit: 14, charcoal: 16, salt: 10, tea: 2 } }),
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

      // Planned Dalab Mound-Hundred Towns, Chimes-Shelf Frontier, Bore Forts & 50/50 Loj Tuu Entrance Bazaar
      mkBridge('road.dalab.tuu.shelf', 'tg.tuu', 'dalab.shelf', 3, 20000,
        ['rareearths', 'tin', 'iron', 'scrap', 'tools'], ['grain', 'salt', 'cloth', 'pottery'],
        { 'dalab.shelf': { rareearths: 3, tin: 10, tools: 6 }, 'tg.tuu': { salt: 16, cloth: 6 } }),
      mkBridge('road.dalab.borgeit.shelf', 'nd3.borgeit', 'dalab.shelf', 2, 14000,
        ['iron', 'timber'], ['grain', 'salt', 'cloth', 'tools', 'pottery'],
        { 'nd3.borgeit': { salt: 8, tools: 3, cloth: 3 } }),
      mkBridge('road.dalab.salpita.shelf', 'nd3.salpita', 'dalab.shelf', 2, 14000,
        ['saltpeter', 'iron'], ['grain', 'salt', 'cloth', 'tools'],
        { 'nd3.salpita': { salt: 6, tools: 3, cloth: 3 }, 'dalab.shelf': { saltpeter: 14 } }),
      mkBridge('road.dalab.sautgeit.salpita', 'sd1.sautgeit', 'nd3.salpita', 1, 10000,
        ['meat'], ['grain', 'salt', 'tools', 'cloth'], {}),
      mkBridge('road.dalab.sautgeit.ledge', 'sd1.sautgeit', 'dalab.ledge', 1, 10000,
        ['meat'], ['grain', 'fish', 'salt', 'cloth', 'tools'], {}),
      mkBridge('road.dalab.drovers.kouldmauf', 'wr.drovers', 'sd2.kouldmauf', 3, 22000,
        ['salt', 'meat', 'hides', 'wool'], ['grain', 'pottery', 'fish', 'cloth', 'tools'],
        { 'sd2.kouldmauf': { salt: 35, wool: 10 }, 'wr.drovers': { grain: 45, pottery: 6 } }),
      mkBridge('road.dalab.kouldmauf.nulab', 'sd2.kouldmauf', 'wr.nulab', 4, 24000,
        ['grain', 'fish', 'pottery', 'salt'], ['iron', 'tools', 'tea', 'cloth'],
        { 'wr.nulab': { fish: 22, pottery: 14 }, 'sd2.kouldmauf': { iron: 10, tea: 5 } }),
      mkBridge('road.dalab.kouldmauf.ledge', 'sd2.kouldmauf', 'dalab.ledge', 3, 20000,
        ['grain', 'pottery', 'cloth'], ['bronze', 'tools', 'salt', 'fish'],
        { 'dalab.ledge': { pottery: 10, grain: 80 } }),
      mkBridge('road.dalab.skarn.kopafol', 'dalab.skarn', 'sd2.kopafol', 2, 16000,
        ['copper', 'iron'], ['grain', 'salt', 'cloth', 'tools'],
        { 'sd2.kopafol': { copper: 14, iron: 12 } }),
      mkBridge('road.dalab.kopafol.nulab', 'sd2.kopafol', 'wr.nulab', 4, 22000,
        ['copper', 'iron', 'sulfur', 'tools'], ['grain', 'salt', 'cloth', 'tea', 'pottery'],
        { 'wr.nulab': { copper: 24, sulfur: 12 }, 'sd2.kopafol': { salt: 16, cloth: 6, tea: 4 } }),
      mkBridge('road.dalab.silbabruk.nulab', 'sd2.silbabruk', 'wr.nulab', 3, 20000,
        ['silver', 'tea', 'fruit', 'pottery'], ['salt', 'iron', 'tools', 'cloth'],
        { 'wr.nulab': { silver: 4, fruit: 25 }, 'sd2.silbabruk': { salt: 16, tools: 6 } }),
      mkBridge('road.dalab.chimsfod.nulab', 'sd2.chimsfod', 'wr.nulab', 4, 24000,
        ['copper', 'gold', 'bronze', 'tools', 'fish'], ['grain', 'salt', 'cloth', 'tea', 'pottery'],
        { 'wr.nulab': { bronze: 8, copper: 20 }, 'sd2.chimsfod': { salt: 18, cloth: 8, pottery: 8 } }),
      mkBridge('road.dalab.silbabruk.chimsfod', 'sd2.silbabruk', 'sd2.chimsfod', 2, 16000,
        ['tea', 'fruit', 'silver', 'pottery'], ['bronze', 'tools', 'fish', 'salt'], {}),
      mkBridge('road.dalab.benchhold.chimsfod', 'sd2.benchhold', 'sd2.chimsfod', 2, 16000,
        ['fruit', 'timber', 'scrap', 'grain'], ['salt', 'tools', 'cloth', 'bronze', 'pottery'],
        { 'sd2.benchhold': { salt: 6, tools: 4, cloth: 3 }, 'sd2.chimsfod': { timber: 16, scrap: 10 } }),

      // Planned Fellgang Raider Arc & Kimr Labyrinth Pueblos (strictly zero-metal Kimr barter via East Watch!)
      mkBridge('road.fg.wildcat.skalphorn', 'fg.skalphorn', 'wr.wildcat', 2, 14000,
        ['meat', 'hides', 'scrap'], ['salt', 'tools', 'grain', 'obsidian'],
        { 'fg.skalphorn': { tools: 2, salt: 4 } }),
      mkBridge('road.fg.skalphorn.kraghoul', 'skraghoul001', 'fg.skalphorn', 2, 14000,
        ['obsidian', 'hides', 'wool', 'meat'], ['salt', 'tools', 'grain'],
        { skraghoul001: { tools: 2, salt: 3 } }),
      mkBridge('road.km.eastwatch.wildcat', 'km.east-watch', 'wr.wildcat', 2, 14000,
        ['ivory', 'hides', 'gold', 'wool'], ['salt', 'obsidian'],
        { 'wr.wildcat': { gold: 1, hides: 6 }, 'km.east-watch': { salt: 6 } }),
      mkBridge('road.km.eastwatch.tawngeid', 'km.east-watch', 'gate.kimr', 2, 14000,
        ['salt', 'obsidian'], ['ivory', 'meat', 'hides', 'grain'], {}),
      mkBridge('road.km.northtoe.tawngeid', 'km.north-toe', 'gate.kimr', 1, 10000,
        ['meat', 'hides'], ['grain', 'salt'], {}),
      mkBridge('road.km.vigil.tawngeid', 'km.vigil', 'gate.kimr', 2, 12000,
        ['ivory', 'hides'], ['grain', 'meat', 'salt'], {}),
      mkBridge('road.km.k7.tawngeid', 'km.k7', 'gate.kimr', 2, 14000,
        ['meat', 'grain', 'hides', 'fruit'], ['salt', 'obsidian'], {}),
      mkBridge('road.km.k1.vigil', 'km.k1', 'km.vigil', 2, 16000,
        ['ivory', 'hides', 'meat', 'wool'], ['salt', 'obsidian'], {}),
      mkBridge('road.km.k4.k1', 'km.k4', 'km.k1', 2, 14000,
        ['obsidian', 'hides'], ['salt', 'grain', 'ivory'], {}),
      mkBridge('road.km.k5.k4', 'km.k5', 'km.k4', 2, 12000,
        ['ivory', 'hides', 'wool'], ['salt', 'grain', 'obsidian'], {}),
      mkBridge('road.km.k6.k1', 'km.k6', 'km.k1', 2, 14000,
        ['meat', 'hides', 'ivory'], ['salt', 'obsidian'], {}),
      mkBridge('road.km.k3.k6', 'km.k3', 'km.k6', 2, 14000,
        ['meat', 'hides', 'ivory', 'wool'], ['salt', 'obsidian'], {}),
      mkBridge('road.km.k2.k7', 'km.k2', 'km.k7', 2, 14000,
        ['ivory', 'hides'], ['salt', 'grain', 'fruit'], {}),
      mkBridge('road.km.k8.k2', 'km.k8', 'km.k2', 2, 12000,
        ['ivory', 'meat', 'hides'], ['salt', 'obsidian'], {}),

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
        ['saltpeter', 'iron', 'grain', 'nut', 'charcoal', 'wool'], ['fish', 'mats', 'salt'],
        { sbirsakhr1: { grain: 85, nut: 12 }, sq11desertw1: { fish: 22, mats: 8, salt: 14 } }),
      mkBridge('road.link.hullfall.chakipunku', 'sq11desertw9', 'sguarichaki1', 3, 20000,
        ['alloy', 'scrap', 'tools', 'iron', 'arms'], ['nitre', 'salt', 'tea', 'cloth', 'honey'],
        { sguarichaki1: { tools: 8, alloy: 12, iron: 6 }, sq11desertw9: { salt: 10, tea: 3, cloth: 4 } }),
      mkBridge('road.link.w3.chakipunku', 'sq11desertw3', 'sguarichaki1', 3, 18000,
        ['salt', 'sulfur', 'hides'], ['tea', 'cloth', 'honey', 'grain'],
        { sq11desertw3: { tea: 3, cloth: 4 }, sguarichaki1: { salt: 35 } }),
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
      // Equalized Eastern Highlands T1–T4 Terrace Ayllus, Hill Talei Steadings & Autumn Chakipunku Salt-Fair Corridors
      mkBridge('road.eh.prov_t1.guari', 'prov.eh.t1_guari_benches', 's5p5j083tj', 4, 28000,
        ['grain', 'sweet_potato', 'wool', 'cheese', 'meat'], ['cloth', 'tools', 'bronze', 'salt', 'tea', 'almanacs'],
        { 'prov.eh.t1_guari_benches': { cloth: 38, tools: 26, bronze: 14, tea: 12 }, s5p5j083tj: { wool: 520, cheese: 260, meat: 220 } }),
      mkBridge('road.eh.prov_t2.umapampa', 'prov.eh.t2_hatun_puna', 'sguariumapa1', 3, 20000,
        ['wool', 'cheese', 'meat', 'sulfur', 'wax', 'silver'], ['grain', 'almanacs', 'salt', 'cloth', 'tools', 'tea'],
        { 'prov.eh.t2_hatun_puna': { cloth: 16, tools: 12, almanacs: 8 }, sguariumapa1: { wool: 220, cheese: 140, wax: 60 } }),
      mkBridge('road.eh.prov_t2.guari', 'prov.eh.t2_hatun_puna', 's5p5j083tj', 3, 22000,
        ['wool', 'cheese', 'meat', 'sulfur', 'wax', 'silver'], ['cloth', 'tools', 'bronze', 'salt', 'tea'],
        { 'prov.eh.t2_hatun_puna': { cloth: 18, tools: 14, bronze: 8 }, s5p5j083tj: { wool: 480, sulfur: 180, wax: 65, silver: 12 } }),
      mkBridge('road.eh.prov_t3.kallpa', 'prov.eh.t3_cloud_terraces', 'sguarikallp1', 3, 24000,
        ['grain', 'charcoal', 'honey', 'tea', 'wool', 'iron_ore'], ['salt', 'tools', 'cloth', 'almanacs'],
        { 'prov.eh.t3_cloud_terraces': { tools: 20, cloth: 22 }, sguarikallp1: { charcoal: 320, honey: 95, wool: 180 } }),
      mkBridge('road.eh.prov_t3.guari', 'prov.eh.t3_cloud_terraces', 's5p5j083tj', 4, 28000,
        ['grain', 'charcoal', 'honey', 'tea', 'wool', 'cheese'], ['cloth', 'tools', 'bronze', 'salt', 'almanacs'],
        { 'prov.eh.t3_cloud_terraces': { cloth: 38, tools: 26, bronze: 14 }, s5p5j083tj: { charcoal: 920, honey: 145, tea: 165, wool: 500 } }),
      mkBridge('road.eh.prov_t4.chaki', 'prov.eh.t4_chaki_escarp', 'sguarichaki1', 3, 20000,
        ['nitre', 'grain', 'wool', 'cheese', 'meat'], ['salt', 'tools', 'cloth', 'charcoal', 'tea'],
        { 'prov.eh.t4_chaki_escarp': { tools: 12, cloth: 12 }, sguarichaki1: { nitre: 260, wool: 90, cheese: 60 } }),
      mkBridge('road.eh.prov_t4.guari', 'prov.eh.t4_chaki_escarp', 's5p5j083tj', 3, 20000,
        ['nitre', 'wool', 'meat'], ['cloth', 'tools', 'bronze', 'tea'],
        { 'prov.eh.t4_chaki_escarp': { cloth: 14, tools: 10 }, s5p5j083tj: { nitre: 220 } }),
      mkBridge('road.eh.prov_talei.airuna', 'prov.eh.talei_steadings', 'stalei000001', 4, 24000,
        ['cheese', 'wool', 'iron_ore', 'charcoal', 'grain', 'meat'], ['tools', 'iron', 'salt', 'cloth', 'spirits'],
        { 'prov.eh.talei_steadings': { tools: 26, cloth: 22, iron: 16 }, stalei000001: { iron_ore: 420, charcoal: 220, wool: 180 } }),
      mkBridge('road.eh.prov_talei.eidolon', 'prov.eh.talei_steadings', 'skz25tuq0w', 4, 26000,
        ['cheese', 'wool', 'iron_ore', 'charcoal', 'meat'], ['salt', 'tools', 'cloth', 'kerosene', 'spirits'],
        { 'prov.eh.talei_steadings': { cloth: 26, tools: 22, kerosene: 12 }, skz25tuq0w: { cheese: 240, wool: 220, charcoal: 180 } }),
      mkBridge('road.link.n2.chakipunku', 'prov.sed.n2_caliche', 'sguarichaki1', 4, 26000,
        ['salt', 'saltpeter', 'hides', 'dates'], ['grain', 'tea', 'cloth', 'honey'],
        { sguarichaki1: { salt: 65, hides: 18 }, 'prov.sed.n2_caliche': { tea: 8, honey: 8 } }),
      mkBridge('road.link.bowl_bedouin.eidolon', 'prov.sed.bowl_bedouin', 'skz25tuq0w', 3, 22000,
        ['meat', 'dairy', 'wool', 'hides', 'dates', 'dragon_resin', 'beasts'], ['tools', 'cloth', 'salt', 'kerosene', 'pottery'],
        { 'prov.sed.bowl_bedouin': { tools: 14, cloth: 16, salt: 22 }, skz25tuq0w: { meat: 45, wool: 24, dates: 28 } }),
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
    const lzIds = M.lizardIdSet({ settlements });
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
      { id: 'BF-09', campId: 'cthonos.scalded', name: 'The Scalded Brotherhood (Half-Lung\'s Cthonos Fumarole Lava-Tube Outlaws)', region: 'greater_xanadu', px: 526, py: 1503, people: 85 },
      { id: 'BF-11', campId: 'sbf11ninth01', name: 'The Black Ninth (Shadow Abbot\'s Heretic Ninth-Spoke Monastery in the Dry Hollow)', region: 'greater_xanadu', px: 1038, py: 1552, people: 110 },
      { id: 'BF-13', campId: 'sbf13coil001', name: 'The Goldclaws (Recurrent Interdictor\'s Ravine Detachment)', region: 'greater_xanadu', px: 942, py: 1623, people: 180 },
      { id: 'BF-15', campId: 'godshearth.left_behind', name: 'The Left-Behind (Touchstone\'s Stranded Deviser Crew at Godshearth Cut End)', region: 'greater_xanadu', px: 836, py: 1368, people: 32 },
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
      hullfallSpec: DESERT_BADLANDS_TUNE.hullfallSpec,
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
    const lzIds = M.lizardIdSet(V);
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
      'wr.blakhed', 'wr.nulab', 'dalab.shelf', 'dalab.ledge'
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

    const yuniWayhouseSet = new Set([
      'gate.w5', 'gate.w4', 'gate.w3', 'gate.w2', 'gate.w1',
      'sz85a8i5js', 'gate.e1', 'gate.ne1', 'gate.ne2', 'gate.se1', 'gate.se2'
    ]);

    const classifyNode = s => {
      if (!s) return 3;
      if (s.bulk || /^prov\.(seb|sed|eb|ea|eh|tr)\./.test(s.id)) return 3;
      if (s.people >= 5000 || strategicTier1Hubs.has(s.id)) return 1;
      if (s.people >= 1000 || yuniWayhouseSet.has(s.id) || /^(sz85a8i5js|sq80bzd7ep|sq11desertw7|sq11desertw9|sq11desertw4|slonhq0jgv|sxan7r1sln|xan\.tempest|qb\.viridian|s2o8f4p123|slfozs6c7z|swahatsham|sq11desertw6|sq11desertw1|sloomspindle01|sloomcradle01|sostrukhyuni01|seb\.scarppass|sfq3p8chah|sr72acbono)$/.test(s.id)) return 2;
      return 3;
    };

    const edgeMap = new Map();
    const lockedPairs = new Set();
    const pairKey = (a, b) => a < b ? (a + '|' + b) : (b + '|' + a);

    const makeEdgeRec = (id, a, b, forcedTier, forcedWidth, label) => {
      if (!byId[a] || !byId[b] || a === b) return null;
      if (lzIds.has(a) || lzIds.has(b) || a === hub01Id || b === hub01Id) return null;
      const A = byId[a], B = byId[b];
      if (A.faction === 'gate' || B.faction === 'gate' || A.people <= 0 || B.people <= 0) return null;
      const tA = classifyNode(A), tB = classifyNode(B);
      const tier = forcedTier || Math.max(tA, tB);
      const minPop = Math.min(A.people, B.people), maxPop = Math.max(A.people, B.people);
      const width_m = forcedWidth || widthForTier(tier, minPop, maxPop);
      const km = Math.max(1, Math.round(Math.hypot(A.x - B.x, A.z - B.z) / 1000 * 1.22 * 10) / 10);
      const meta = tierMeta[tier];
      return {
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
    };

    const putEdge = (rec, lockIt) => {
      if (!rec) return;
      const pk = pairKey(rec.from, rec.to);
      const prev = edgeMap.get(pk);
      if (!prev || rec.tier < prev.tier || (rec.tier === prev.tier && rec.width_m > prev.width_m)) {
        edgeMap.set(pk, rec);
      }
      if (lockIt) lockedPairs.add(pk);
    };

    const addChain = (prefix, tier, width, label, stops) => {
      const valid = stops.filter(id => byId[id] && byId[id].people > 0 && byId[id].faction !== 'gate' && !lzIds.has(id) && id !== hub01Id);
      for (let i = 0; i < valid.length - 1; i++) {
        putEdge(makeEdgeRec(prefix + '.' + i, valid[i], valid[i + 1], tier, width, label), true);
      }
    };

    // 1. Explicit Tier 1 Imperial & Inter-Regional Trunk Chains (stepping sequentially through real waystations & towns!)
    addChain('hwy.t1.xan_spine', 1, 8.5, 'Upper & Lower Alph Imperial Highway',
      ['xan.pher', 's57bkv9741', 's4zvgepuru', 'skm4jjo2vl', 'll.landing', 'xan.gihon', 'slaitwal0001']);
    addChain('hwy.t1.theodiga_strongbow', 1, 8.5, 'Refurbished Ex-Ancient Scarp Trunk',
      ['s4zvgepuru', 'sfgtxw10kr']);
    addChain('hwy.t1.north_rim', 1, 7.8, 'Great Caravan Rim & Warden-Bench Trunk',
      ['s57bkv9741', 'march.w', 'se51vill001', 'swardspire01', 'swardsunsh01', 'swardvent001', 'swardheave01', 'swardcleft01', 'ssunstep0001', 'wr.blakhed', 'wr.nulab', 'dalab.ledge', 'sd1.sautgeit', 'nd3.salpita', 'dalab.shelf']);
    addChain('hwy.t1.catch_godsgate', 1, 7.8, 'Catch-Godsgate-Mantis Caravan Trunk',
      ['sfgtxw10kr', 'scatchlasso01', 's2o8f4p123', 'scatcharfwai01', 'scatchkolli01', 'godsgate.babalhawa', 'scyeauyek7', 'slw9dufqfs']);
    addChain('hwy.t1.bowl_south', 1, 8.2, 'Bowl South-Shore & Eidolon Trunk',
      ['skz25tuq0w', 'slw9dufqfs', 'sa5o6dvjdv', 'supspring1', 'ss0il0ejb7']);
    addChain('hwy.t1.yuni_emirate', 1, 8.8, 'Grade 1 Yuni-Locus-Verge Emirate Trunk',
      ['ss0il0ejb7', 'sdownback1', 'sx4srhrf5g', 'syuninrth1', 'sduqx62i09', 'eb.upper_verge']);
    addChain('hwy.t1.high_desert', 1, 8.0, 'Imperial High-Desert Oasis Highway',
      ['skz25tuq0w', 'sq11desertw7', 'sq11desertw8', 'sq11desertw4', 'sq11desertw6', 'eb.upper_verge']);
    addChain('hwy.t1.tiguantin', 1, 7.8, 'Tiguantin Plateau Royal Spine',
      ['skz25tuq0w', 'stalei000003', 'sguariqorip1', 's5p5j083tj']);
    addChain('hwy.t1.east_abyss_tiers', 1, 7.8, 'East-Abyss & Tiers Staircase Trunk',
      ['sduqx62i09', 'sr72acbono', 'stafidda01', 'sdi0nzz51a', 'sn98ob5duu', 's2iq6zqe2x', 's7ci2atl8h', 'tiers.yut_terrace', 'tiers.upper_lake', 'soksvzt1h9']);

    // 2. Explicit Tier 2 Regional & Mountain-Pass Waystation Chains
    // Yuni Mountain Highway over the Stalker Range following EVERY measured waystation (West Trunk -> Ranger HQ -> High Wayhouse fork -> NE Loom & SE Slabfield/Darling)
    addChain('hwy.t2.yuni_pass_west', 2, 5.5, 'Yuni-Vapora West Mountain Trunk (Wayhouses 5..1)',
      ['supspring1', 'gate.w5', 'gate.w4', 'gate.w3', 'gate.w2', 'gate.w1', 'sz85a8i5js', 'gate.e1']);
    addChain('hwy.t2.yuni_pass_se', 2, 5.2, 'Yuni-Kyrene South-East Pass Branch (Slabfield Wayhouse -> Darling -> Ostrukh)',
      ['gate.e1', 'gate.se1', 'gate.se2', 'seb.nomads.slab', 'sc3dsw9tjl', 'seb.scarppass', 'sostrukhyuni01']);
    addChain('hwy.t2.yuni_pass_ne', 2, 4.8, 'Yuni-Loom North-East Pass Branch (Loom Wayhouse -> Weavers\' Cradle)',
      ['gate.e1', 'gate.ne1', 'gate.ne2', 'sloomcradle01', 'sloomspindle01']);
    addChain('hwy.t2.guari_north', 2, 5.5, 'Guari-Viejo-Kallpamarca-Umapampa Puna Highway',
      ['s5p5j083tj', 'sguariviejo1', 'sguarikallp1', 'sguariumapa1']);
    addChain('hwy.t2.hounds_road', 2, 5.0, 'Hounds\' Road & Outland Frontier Way',
      ['soksvzt1h9', 'sekx18xkrz', 'sthegate', 'tiers.howl']);
    addChain('hwy.t2.outland_sill', 2, 4.8, 'Outland Flank & Sam-Lok Sill Road',
      ['sekx18xkrz', 'sljo3qlbvn', 'sfq3p8chah', 'sloomspindle01']);
    addChain('hwy.t2.dalab_basin', 2, 5.5, 'Dalab Great Lake Bailiwick Ring',
      ['dalab.ledge', 'sd2.kouldmauf', 'wr.nulab', 'sd2.kopafol']);
    addChain('hwy.t2.dalab_chimes', 2, 5.2, 'Silbabruk-Chimsfod-Benchhold Frontier Road',
      ['wr.nulab', 'sd2.silbabruk', 'sd2.chimsfod', 'sd2.benchhold']);
    addChain('hwy.t2.kimr_labyrinth', 2, 4.8, 'Labyrinth Great-House Pueblo Spine',
      ['gate.kimr', 'km.k7', 'km.k2', 'km.k8']);

    // Multi-day commercial trade contracts that skip intermediate wayhouses for fodder accounting; their physical roads ARE the chains above
    const skipTradeChords = new Set([
      'road.link.yuni.darling', 'road.link.rangerhq.darling', 'road.link.gate.sill',
      'caravan.great', 'caravan.geomancer', 'caravan.yuniguild', 'caravan.train',
      'order.gjar-longsong', 'road.seb.ostrukh.darling', 'road.seb.spindle.darling',
      'road.tr.hounds.howl', 'road.tr.plumecamp.mires', 'caravan.rangers.west', 'caravan.rangers.ne', 'caravan.rangers.se'
    ]);

    // Co-located district/ring/guildhouse sub-nodes (< 3 px from host) only take a single local spur to their host city
    const subNodeHost = {};
    (V.settlements || []).forEach(s => {
      if (!s.people || s.faction === 'gate' || lzIds.has(s.id) || s.id === hub01Id) return;
      if (/\.ring$|\.hamlet\.|^horns\.|^tears\.|^devisers\.|^salvagers\.|^qb\.order$|^yuni\.waita_valley$|^locus\.starfish_fields$|^mn\.estates$|\.goldanda$|\.geo$|^tg\.tuu$|^tg\.fower$|^wr\.travellers$|^dalab\.blakhed$|^prov\.(seb|sed|eb|ea|eh|tr)\./.test(s.id) || s.bulk) {
        let bestH = s.parent && byId[s.parent] ? s.parent : null;
        if (!bestH) {
          let bd = 12000;
          (V.settlements || []).forEach(o => {
            if (o.id === s.id || !o.people || o.faction === 'gate' || lzIds.has(o.id) || o.id === hub01Id) return;
            if (/\.ring$|\.hamlet\.|^horns\.|^tears\.|^devisers\.|^salvagers\./.test(o.id)) return;
            const d = Math.hypot(s.x - o.x, s.z - o.z);
            if (d < bd) { bd = d; bestH = o.id; }
          });
        }
        if (bestH) subNodeHost[s.id] = bestH;
      }
    });

    const candidates = [];
    (V.roads || []).forEach(r => {
      if (skipTradeChords.has(r.id)) return;
      if (Array.isArray(r.stops) && r.stops.length >= 2) {
        for (let i = 0; i < r.stops.length - 1; i++) {
          const rec = makeEdgeRec('hwy.leg.' + r.id + '.' + i, r.stops[i], r.stops[i + 1], null, null, null);
          if (rec) candidates.push(rec);
        }
      } else if (r.from && r.to) {
        const rec = makeEdgeRec('hwy.' + r.id, r.from, r.to, null, null, null);
        if (rec) candidates.push(rec);
      }
    });

    (V.settlements || []).forEach(s => {
      if (!s.people || s.faction === 'gate' || lzIds.has(s.id) || s.id === hub01Id) return;
      const host = subNodeHost[s.id] || (s.parent && byId[s.parent] && !lzIds.has(s.parent) ? s.parent : null);
      if (host) {
        const rec = makeEdgeRec('hwy.spur.' + s.id, s.id, host, 3, null, null);
        if (rec) candidates.push(rec);
      }
    });

    // Sort candidates shortest-first & highest-tier-first so local chains form before redundant long parallel chords
    candidates.sort((a, b) => a.km - b.km || a.tier - b.tier || a.id.localeCompare(b.id));

    // Helper: current graph shortest path distance between `u` and `v`
    const buildAdjDist = () => {
      const g = {};
      edgeMap.forEach(e => {
        (g[e.from] = g[e.from] || []).push([e.to, e.km]);
        (g[e.to] = g[e.to] || []).push([e.from, e.km]);
      });
      return g;
    };

    const graphPathKm = (g, src, dst, limitKm) => {
      if (!g[src] || !g[dst]) return Infinity;
      const dist = { [src]: 0 };
      const q = [src];
      while (q.length) {
        let bi = 0;
        for (let i = 1; i < q.length; i++) if (dist[q[i]] < dist[q[bi]]) bi = i;
        const u = q.splice(bi, 1)[0];
        const du = dist[u];
        if (u === dst) return du;
        if (du > limitKm) continue;
        const nbs = g[u] || [];
        for (let i = 0; i < nbs.length; i++) {
          const v = nbs[i][0], w = nbs[i][1];
          const nd = du + w;
          if (nd <= limitKm && (dist[v] === undefined || nd < dist[v])) {
            dist[v] = nd;
            q.push(v);
          }
        }
      }
      return Infinity;
    };

    const activeNodes = (V.settlements || []).filter(s => s.people > 0 && s.faction !== 'gate' && !lzIds.has(s.id) && s.id !== hub01Id);
    const mainNodes = activeNodes.filter(s => !subNodeHost[s.id]);

    // Consolidate parallel/nearly-touching edges: reject chords where an existing path or intermediate settlement lies right along the same corridor
    candidates.forEach(rec => {
      const pk = pairKey(rec.from, rec.to);
      if (edgeMap.has(pk)) {
        putEdge(rec, false);
        return;
      }
      // Sub-nodes only attach to their immediate host city (never launch long duplicate cross-country lines)
      if ((subNodeHost[rec.from] && subNodeHost[rec.from] !== rec.to) ||
          (subNodeHost[rec.to] && subNodeHost[rec.to] !== rec.from)) {
        return;
      }
      const A = byId[rec.from], B = byId[rec.to];
      const dAB = Math.hypot(A.x - B.x, A.z - B.z);
      if (dAB > 18000) {
        // 1. Check if another main settlement `W` sits inside the narrow lune/corridor between A and B (`d(A,W)+d(W,B) <= 1.24 * d(A,B)`)
        const ux = (B.x - A.x) / dAB, uz = (B.z - A.z) / dAB;
        let hasMidStop = false;
        for (let i = 0; i < mainNodes.length; i++) {
          const W = mainNodes[i];
          if (W.id === rec.from || W.id === rec.to) continue;
          const proj = (W.x - A.x) * ux + (W.z - A.z) * uz;
          if (proj <= 0.08 * dAB || proj >= 0.92 * dAB) continue;
          const perp = Math.abs((W.x - A.x) * (-uz) + (W.z - A.z) * ux);
          const dAW = Math.hypot(W.x - A.x, W.z - A.z);
          const dWB = Math.hypot(B.x - W.x, B.z - W.z);
          if (perp < Math.min(52000, 0.28 * dAB) && (dAW + dWB) <= 1.32 * dAB) {
            hasMidStop = true;
            // Route through W instead of laying a parallel bypass beside W!
            const r1 = makeEdgeRec(rec.id + '.a', rec.from, W.id, rec.tier, null, null);
            const r2 = makeEdgeRec(rec.id + '.b', W.id, rec.to, rec.tier, null, null);
            const gNow = buildAdjDist();
            if (r1 && graphPathKm(gNow, r1.from, r1.to, r1.km * 1.58) === Infinity) putEdge(r1, false);
            const gNow2 = buildAdjDist();
            if (r2 && graphPathKm(gNow2, r2.from, r2.to, r2.km * 1.58) === Infinity) putEdge(r2, false);
            break;
          }
        }
        if (hasMidStop) return;
      }
      // 2. Check existing graph stretch: if `u` and `v` are already connected within `<= 1.58x` road km, consolidate onto that trunk!
      const gNow = buildAdjDist();
      const existingKm = graphPathKm(gNow, rec.from, rec.to, rec.km * 1.58);
      if (existingKm <= rec.km * 1.58) return;

      putEdge(rec, false);
    });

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
      const sub = comps[1];
      let bestA = null, bestB = null, bestD = Infinity;
      sub.forEach(idA => {
        const A = byId[idA];
        comps[0].forEach(idB => {
          if (subNodeHost[idB]) return;
          const B = byId[idB];
          const d = Math.hypot(A.x - B.x, A.z - B.z);
          if (d < bestD) { bestD = d; bestA = idA; bestB = idB; }
        });
      });
      if (!bestB) {
        sub.forEach(idA => {
          const A = byId[idA];
          comps[0].forEach(idB => {
            const B = byId[idB];
            const d = Math.hypot(A.x - B.x, A.z - B.z);
            if (d < bestD) { bestD = d; bestA = idA; bestB = idB; }
          });
        });
      }
      putEdge(makeEdgeRec('hwy.connect.' + bestA, bestA, bestB, null, null, null), false);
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
    const lzIds = M.lizardIdSet(V);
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
    const lzIds = M.lizardIdSet(V);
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

      const isProvOrRing = /^prov\.|\.ring$|^km\./.test(s.id);
      const isIndustrialHub = /^(geo\.oilfield|dalab\.shelf|dalab\.skarn|sc3dsw9tjl|eb\.upper_verge|sq11desertw9|slonhq0jgv)$/.test(s.id);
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
   * Summarizes live simulated commodity volumes, top exporters/importers per good, active trade routes,
   * inter-regional trade corridors, and autarkic Lizardman Coil Allotment flows.
   */
  M.summarizeTradeRoutesAndGoods = function (V, S, books) {
    const byId = {};
    (V.settlements || []).forEach(s => { byId[s.id] = s; });
    const primSet = new Set(M.PRIMARY_GOODS);
    const mfgSet = new Set(M.MANUFACTURED_GOODS);
    const lzIds = M.lizardIdSet(V);

    const byGood = {};
    const routeSummaries = [];
    const corridorMap = {};

    const trRoutes = (typeof SIM !== 'undefined' && SIM.TRADE && SIM.TRADE.routes) ? SIM.TRADE.routes : {};

    (V.roads || []).forEach(rd => {
      const tr = trRoutes[rd.id];
      const landed = (tr && tr.landed) || {};
      const movedByGood = {};
      let totalMoved = 0;
      const regsTouched = new Set();
      const stops = Array.isArray(rd.stops) ? rd.stops : [rd.from, rd.to];
      stops.forEach(st => { if (byId[st]) regsTouched.add(byId[st].region || 'greater_xanadu'); });

      Object.keys(landed).forEach(leg => {
        const parts = leg.split('>');
        const sA = byId[parts[0]], sB = byId[parts[1]];
        const rA = (sA && sA.region) || 'greater_xanadu';
        const rB = (sB && sB.region) || 'greater_xanadu';
        const gObj = landed[leg] || {};
        Object.keys(gObj).forEach(g => {
          const amt = Math.round(Number(gObj[g]) || 0);
          if (amt <= 0 || g === 'water' || g === 'fodder') return;
          movedByGood[g] = (movedByGood[g] || 0) + amt;
          totalMoved += amt;
          if (!byGood[g]) {
            byGood[g] = {
              good: g,
              unit: (V.goods && V.goods[g] && V.goods[g].unit) || 'kg',
              category: mfgSet.has(g) ? 'manufactured' : (primSet.has(g) ? 'primary' : 'other'),
              route_landed: 0,
              active_routes: 0
            };
          }
          byGood[g].route_landed += amt;
          if (rA !== rB) {
            const ck = rA + ' -> ' + rB;
            if (!corridorMap[ck]) corridorMap[ck] = { from_region: rA, to_region: rB, total_volume: 0, goods: {} };
            corridorMap[ck].total_volume += amt;
            corridorMap[ck].goods[g] = (corridorMap[ck].goods[g] || 0) + amt;
          }
        });
      });

      Object.keys(movedByGood).forEach(g => {
        if (byGood[g]) byGood[g].active_routes++;
      });

      const topMoved = Object.entries(movedByGood)
        .sort((a, b) => b[1] - a[1])
        .slice(0, 8)
        .reduce((o, [k, v]) => { o[k] = v; return o; }, {});

      const epNames = stops.map(id => (byId[id] ? byId[id].name.split(' (')[0] : id));
      routeSummaries.push({
        id: rd.id,
        stops: stops,
        label: epNames.join(' -> '),
        regions: Array.from(regsTouched),
        inter_regional: regsTouched.size > 1,
        carriers: rd.carriers || 1,
        cap: rd.cap || 0,
        km: rd.km || 0,
        total_moved: totalMoved,
        goods_moved: topMoved
      });
    });

    // Attach top exporters & importers from settlement books (excluding autarkic Coil)
    Object.keys(V.goods || {}).forEach(g => {
      if (g === 'water' || g === 'fodder') return;
      const exList = [], imList = [];
      let totalExported = 0, totalMade = 0;
      (V.settlements || []).forEach(s => {
        if (!s.people || lzIds.has(s.id)) return;
        const b = (books || {})[s.id] || {};
        const mk = Math.round((b.made && b.made[g]) || 0);
        const ex = Math.round((b.exported && b.exported[g]) || 0);
        const im = Math.round((b.imported && b.imported[g]) || 0);
        if (mk > 0) totalMade += mk;
        if (ex > 0) { totalExported += ex; exList.push([s.id, s.name.split(' (')[0], s.region || 'greater_xanadu', ex]); }
        if (im > 0) imList.push([s.id, s.name.split(' (')[0], s.region || 'greater_xanadu', im]);
      });
      if (!totalExported && !(byGood[g] && byGood[g].route_landed > 0)) return;
      if (!byGood[g]) {
        byGood[g] = {
          good: g,
          unit: (V.goods && V.goods[g] && V.goods[g].unit) || 'kg',
          category: mfgSet.has(g) ? 'manufactured' : (primSet.has(g) ? 'primary' : 'other'),
          route_landed: 0,
          active_routes: 0
        };
      }
      exList.sort((a, b) => b[3] - a[3]);
      imList.sort((a, b) => b[3] - a[3]);
      byGood[g].total_made = totalMade;
      byGood[g].total_exported = totalExported;
      byGood[g].top_exporters = exList.slice(0, 4).map(x => ({ id: x[0], name: x[1], region: x[2], amount: x[3] }));
      byGood[g].top_importers = imList.slice(0, 4).map(x => ({ id: x[0], name: x[1], region: x[2], amount: x[3] }));
    });

    const goodsList = Object.values(byGood).sort((a, b) => (b.total_exported || b.route_landed) - (a.total_exported || a.route_landed));
    const activeRoutes = routeSummaries.filter(r => r.total_moved > 0).sort((a, b) => b.total_moved - a.total_moved);
    const interCorridors = Object.values(corridorMap)
      .map(c => ({
        from_region: c.from_region,
        to_region: c.to_region,
        total_volume: c.total_volume,
        top_goods: Object.entries(c.goods).sort((a, b) => b[1] - a[1]).slice(0, 8).reduce((o, [k, v]) => { o[k] = v; return o; }, {})
      }))
      .sort((a, b) => b.total_volume - a.total_volume);

    const allotLoads = (S && S.allot && Array.isArray(S.allot.loads)) ? S.allot.loads : [];
    const coilByGood = {};
    allotLoads.forEach(ld => {
      const g = ld.good || 'unknown';
      coilByGood[g] = Math.round((coilByGood[g] || 0) + (Number(ld.n || ld.amount || 0)));
    });

    return {
      total_commercial_routes_defined: routeSummaries.length,
      active_commercial_routes: activeRoutes.length,
      traded_commodity_count: goodsList.length,
      commodities: goodsList,
      inter_regional_corridors: interCorridors,
      top_routes: activeRoutes.slice(0, 60),
      all_active_routes: activeRoutes,
      lizardman_coil_allotment: {
        commercial_roads: 0,
        coin_used: 0,
        total_loads: allotLoads.length,
        goods_allotted: coilByGood
      }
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
    const tradeFlows = M.summarizeTradeRoutesAndGoods(V, runRes.S, books);
    const lzIds = M.lizardIdSet(V);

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
        },
        hullfall: {
          id: 'sq11desertw9',
          alias: 'hullfall',
          pop: (V.settlements.find(s => s.id === 'sq11desertw9') || {}).people || 700,
          px: [1204, 901],
          crater_diameter_m: DESERT_BADLANDS_TUNE.hullfallSpec.craterDiameterM,
          overhangs: DESERT_BADLANDS_TUNE.hullfallSpec.overhangCount,
          dust_devils_peace_pact: DESERT_BADLANDS_TUNE.hullfallSpec.dustDevilsPeacePact,
          saltpeter_supplier: DESERT_BADLANDS_TUNE.hullfallSpec.saltpeterSupplier,
          exports: topGoods((books['sq11desertw9'] || {}).exported),
          imports: topGoods((books['sq11desertw9'] || {}).imported)
        }
      },
      ledger_balance: {
        balanced: !!ledger.ok,
        problem_count: Array.isArray(ledger.problems) ? ledger.problems.length : 0
      },
      comparative_advantage: comp,
      trade_flows: tradeFlows,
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
