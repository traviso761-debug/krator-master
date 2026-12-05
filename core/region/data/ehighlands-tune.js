// core/region/data/ehighlands-tune.js — EHIGHLANDS_TUNE [G data]:
// Unified Eastern Highlands regional economy uniting all 11 inhabited settlements across the Tiguantin Principality
// (Guari, Umapampa, Kallpamarca, Qoripata, Chakipunku, Tiguantin Viejo) and Hill Talei Confederation
// (Airuna, Furtxa, Samarfera, Nurzkeita, Uintarfera) plus the 4 plateau border gateways (Talia/Iziz, Dasri, Catch, Jimjam).
// Follows Ruling #71 (alcohol prohibition in Guari / Tiguantin driving contraband spirits smuggling), seasonal fairs
// (Double Dark, Double Bright, Izani 30-day iron Tally, Summer/Winter pasture & fair cycles), llama/mule provision
// legs, Qoripata & Nurzkeita customs tolls, and exact SIM.ledger mass conservation.
var EHIGHLANDS_TUNE = (function () {
  'use strict';
  const T = {};
  const D = 1 / 365;

  // Plateau metre frame centered on Guari's capital seat px (1095, 911) at 2 km/px
  T.ORIGIN_PX = [1095, 911];
  T.M_PER_PX = 2000;
  T.px = (px, py) => ({ x: (px - T.ORIGIN_PX[0]) * T.M_PER_PX, z: (py - T.ORIGIN_PX[1]) * T.M_PER_PX });
  T.winding = 1.28;   // Andean scarp & switchback winding factor over straight distance
  T.speedKmDay = 24;  // Loaded highland llama & mule train pace (~24 km/day)

  T.goods = {
    grain:     { unit: 'kg', weight: 1 },     // chuño, quinoa, frostoat, barley, cloud maize
    cheese:    { unit: 'kg', weight: 1 },     // upland alpine cheese & butter
    water:     { unit: 'l',  weight: 1 },     // spring, qanat, canal & tarn water
    fodder:    { unit: 'kg', weight: 1 },     // ichu puna hay & forage bales
    salt:      { unit: 'kg', weight: 1 },     // Chakipunku & Talia/Bowl pan-salt
    charcoal:  { unit: 'kg', weight: 1 },     // Kallpamarca & Burdinola kiln charcoal
    iron_ore:  { unit: 'kg', weight: 1 },     // Furtxa crest & Talei hematite ore
    iron:      { unit: 'kg', weight: 1 },     // wrought & bloomery iron bar
    tools:     { unit: 'kg', weight: 1 },     // mattocks, shares, adze blades & bells
    silver:    { unit: 'kg', weight: 1 },     // Qoripata cupelled silver & minted bullion
    wool:      { unit: 'kg', weight: 1 },     // alpaca, llama & Hill Talei merino fleece
    cloth:     { unit: 'kg', weight: 1 },     // Guari four-bench woven mantles & felt
    honey:     { unit: 'kg', weight: 1 },     // Kallpamarca wild-flower & rock honey
    tea:       { unit: 'kg', weight: 1 },     // Tiguantin Viejo cloud-terrace tea & coca/leaf
    nitre:     { unit: 'kg', weight: 1 },     // Chakipunku edge saltpeter beds
    almanacs:  { unit: 'ea', weight: 0.4 },   // Umapampa-Pettai Double-Bright astronomical blocks
    spirits:   { unit: 'l',  weight: 1 },     // Izani & Talei grape/apple distillate (prohibited in Tiguantin, Ruling #71)
  };

  T.diet = {
    guari_capital: { grain: 175 * D, cheese: 8 * D, salt: 6 * D, charcoal: 28 * D, tea: 2.2 * D, tools: 0.7 * D, cloth: 1.5 * D, honey: 1.0 * D, almanacs: 0.4 * D, water: 10 },
    guari_town:    { grain: 170 * D, cheese: 6 * D, salt: 6 * D, charcoal: 22 * D, tea: 1.8 * D, tools: 0.6 * D, cloth: 1.2 * D, honey: 0.6 * D, water: 9 },
    umapampa_holy: { grain: 165 * D, cheese: 10 * D, salt: 5.5 * D, charcoal: 26 * D, tea: 2.8 * D, tools: 0.5 * D, cloth: 1.4 * D, honey: 1.2 * D, water: 10 },
    viejo_forest:  { grain: 160 * D, cheese: 5 * D, salt: 5.5 * D, charcoal: 10 * D, tools: 0.6 * D, cloth: 1.1 * D, cookingoil: 0, water: 10 },
    talei_seat:    { grain: 162 * D, cheese: 16 * D, salt: 6 * D, charcoal: 16 * D, tea: 1.2 * D, tools: 0.8 * D, cloth: 1.1 * D, spirits: 2.5 * D, water: 10 },
    talei_village: { grain: 160 * D, cheese: 18 * D, salt: 6 * D, charcoal: 14 * D, tea: 1.0 * D, tools: 0.7 * D, cloth: 1.0 * D, spirits: 2.0 * D, water: 9 },
  };

  T.calendar = {
    year: { yearD: 365, startDay: 0, solsticeDay: 350 },
    windows: {
      double_dark:    [0, 1],
      double_bright:  [44, 52],
      summer_fair:    [135, 165],
      autumn_fair:    [238, 248],
      winter_fair:    [328, 358],
      pasture_muster: [110, 145],
    },
    cycles: {
      izani_tally: { periodD: 30, phase0: 0, spanD: 1 },
    },
  };

  T.places = [
    // ---- Six Tiguantin / Guari Towns ----
    {
      id: 's5p5j083tj', name: 'Guari (Capital of the Four Benches)', faction: 'tiguantin', kind: 'guari_capital',
      px: 1095, py: 911, elev_m: 3503, people: 8516, scale: 100, scene: 'res://guari.tscn',
      well: [1600000, 30], fodder: 60000,
      make: { grain: 2250000, wool: 110000, cloth: 62000 },
      want: { salt: 40, charcoal: 80, iron: 30, tools: 20, silver: 35, honey: 25, tea: 30, almanacs: 15, spirits: 8 },
    },
    {
      id: 'sguariumapa1', name: 'Umapampa (Sanctuary & Pettai Press)', faction: 'tiguantin', kind: 'umapampa_holy',
      px: 1104, py: 828, elev_m: 3751, people: 4500, scale: 50, scene: 'res://umapampa.tscn',
      well: [750000, 30], fodder: 32000,
      make: { grain: 540000, wool: 45000, almanacs: 42000 },
      want: { grain: 260, salt: 25, charcoal: 70, cloth: 15, honey: 15, tea: 20, tools: 12 },
    },
    {
      id: 'sguarikallp1', name: 'Kallpamarca (Northern Bench & Apu Gate)', faction: 'tiguantin', kind: 'guari_town',
      px: 1097, py: 832, elev_m: 3546, people: 2850, scale: 50, scene: 'res://kallpamarca.tscn',
      well: [600000, 30], fodder: 38000,
      make: { grain: 980000, charcoal: 340000, honey: 36000, wool: 42000 },
      want: { salt: 20, tools: 12, cloth: 12, tea: 10 },
    },
    {
      id: 'sguariqorip1', name: 'Qoripata (Silver Smelter & South Tollhouse)', faction: 'tiguantin', kind: 'guari_town',
      px: 1097, py: 919, elev_m: 3392, people: 2200, scale: 50, scene: 'res://qoripata.tscn',
      well: [480000, 30], fodder: 34000,
      make: { grain: 480000, silver: 26000, wool: 24000 },
      want: { salt: 18, charcoal: 40, iron: 12, tools: 10, cloth: 10, tea: 8 },
    },
    {
      id: 'sguarichaki1', name: 'Chakipunku (Eastern Nitre & Salt Gate)', faction: 'tiguantin', kind: 'guari_town',
      px: 1170, py: 867, elev_m: 2364, people: 1600, scale: 25, scene: 'res://chakipunku.tscn',
      well: [360000, 30], fodder: 24000,
      make: { grain: 360000, salt: 320000, nitre: 120000, wool: 18000 },
      want: { charcoal: 24, cloth: 10, tools: 8, tea: 8 },
    },
    {
      id: 'sguariviejo1', name: 'Tiguantin Viejo (Cloud Forest & Archive Dig)', faction: 'tiguantin', kind: 'viejo_forest',
      px: 1093, py: 860, elev_m: 2682, people: 1200, scale: 20, scene: 'res://tiguantin_viejo.tscn',
      well: [520000, 30], fodder: 22000,
      make: { grain: 310000, tea: 58000, charcoal: 42000 },
      want: { salt: 14, tools: 10, cloth: 10, almanacs: 6 },
    },

    // ---- Five Hill Talei / Ausari Settlements ----
    {
      id: 'stalei000001', name: 'Airuna (Hill Talei Upland Seat & Forge Quarter)', faction: 'hill_talei', kind: 'talei_seat',
      px: 1032, py: 1050, elev_m: 2660, people: 1600, scale: 25, scene: 'res://airuna.tscn',
      well: [450000, 30], fodder: 34000,
      make: { grain: 420000, cheese: 85000, wool: 28000, iron: 78000, tools: 48000 },
      want: { salt: 20, iron_ore: 80, charcoal: 30, cloth: 10, spirits: 14 },
    },
    {
      id: 'stalei000005', name: 'Furtxa (Crest Iron Works & Nuraghe)', faction: 'hill_talei', kind: 'talei_village',
      px: 1038, py: 1024, elev_m: 3652, people: 343, scale: 10, scene: 'res://furtxa.tscn',
      well: [160000, 30], fodder: 14000,
      make: { grain: 72000, iron_ore: 185000, iron: 64000, charcoal: 38000, wool: 8000 },
      want: { salt: 8, cheese: 10, tools: 6, spirits: 6 },
    },
    {
      id: 'stalei000002', name: 'Samarfera (Summer Fair Basin Village)', faction: 'hill_talei', kind: 'talei_village',
      px: 1094, py: 990, elev_m: 3350, people: 310, scale: 10, scene: 'res://samarfera.tscn',
      well: [180000, 30], fodder: 18000,
      make: { grain: 82000, cheese: 42000, wool: 22000, iron: 16000 },
      want: { salt: 8, tools: 5, cloth: 5 },
    },
    {
      id: 'stalei000003', name: 'Nurzkeita (North-Gate Pass Saddle)', faction: 'hill_talei', kind: 'talei_village',
      px: 1084, py: 954, elev_m: 2532, people: 297, scale: 10, scene: 'res://nurzkeita.tscn',
      well: [170000, 30], fodder: 18000,
      make: { grain: 78000, cheese: 26000, iron: 14000, charcoal: 18000 },
      want: { salt: 8, tools: 5, cloth: 5, spirits: 6 },
    },
    {
      id: 'stalei000004', name: 'Uintarfera (Lee-Steppe Winter Fair Village)', faction: 'hill_talei', kind: 'talei_village',
      px: 1080, py: 1052, elev_m: 2651, people: 286, scale: 10, scene: 'res://uintarfera.tscn',
      well: [170000, 30], fodder: 18000,
      make: { grain: 80000, cheese: 38000, wool: 24000, iron: 14000 },
      want: { salt: 8, tools: 5, cloth: 5 },
    },
  ];

  // Four plateau border gateways (off-map regional import/export anchors)
  T.gateways = [
    { id: 'gate.talia',  name: 'Talia & Iziz Lowland Gate', faction: 'iziz',      px: 1072, py: 936,
      in: ['salt', 'spirits'], out: ['iron', 'tools', 'silver', 'wool', 'cheese', 'cloth'],
      expect: { iron: 120, tools: 60, silver: 30, cloth: 45, wool: 50, cheese: 35 } },
    { id: 'gate.dasri',  name: 'Dasri & East Bowl Gate',    faction: 'dasri',     px: 1215, py: 895,
      in: ['salt'],            out: ['nitre', 'grain', 'honey', 'tea', 'cloth'],
      expect: { nitre: 180, grain: 220, honey: 25, tea: 40, cloth: 20 } },
    { id: 'gate.catch',  name: 'Catch & Esper Descent Gate', faction: 'catch',    px: 1025, py: 1110,
      in: ['salt', 'nitre'],   out: ['silver', 'cheese', 'honey', 'cloth'],
      expect: { silver: 15, cheese: 40, honey: 20, cloth: 20 } },
    { id: 'gate.jimjam', name: 'Jimjam & Historian Pilgrim Circuit', faction: 'jimjam', px: 1140, py: 790,
      in: ['grain', 'tea'],    out: ['almanacs', 'silver', 'tea'],
      expect: { almanacs: 75, silver: 12, tea: 25 } },
  ];

  T.factions = [
    { id: 'tiguantin',  name: 'Principality of Tiguantin (Guari)' },
    { id: 'hill_talei', name: 'Hill Talei (Ausari Confederation)' },
    { id: 'iziz',       name: 'Empire of Iziz (Talia & Plains Merchants)' },
    { id: 'dasri',      name: 'Dasri Caravans & Salt Trains' },
    { id: 'catch',      name: 'Catch-Bowl Gate Keepers' },
    { id: 'jimjam',     name: 'Jimjamite & Historian Pilgrims' },
  ];

  T.routes = [
    // Core Tiguantin interior spokes from Kallpamarca / Umapampa / Viejo / Qoripata / Chakipunku into Guari
    { id: 'road.gu.kallpa', from: 'sguarikallp1', to: 's5p5j083tj', carriers: 4, cap: 18000,
      outGoods: ['grain', 'charcoal', 'honey', 'wool'], inGoods: ['cloth', 'tools', 'salt', 'tea'] },
    { id: 'road.kallpa.umapampa', from: 'sguarikallp1', to: 'sguariumapa1', carriers: 4, cap: 16000,
      outGoods: ['grain', 'charcoal', 'honey'], inGoods: ['almanacs', 'wool'] },
    { id: 'road.gu.umapampa', from: 'sguariumapa1', to: 's5p5j083tj', carriers: 4, cap: 14000,
      outGoods: ['almanacs', 'wool'], inGoods: ['grain', 'cloth', 'salt', 'honey', 'tools', 'tea'] },
    { id: 'road.gu.qoripata', from: 'sguariqorip1', to: 's5p5j083tj', carriers: 4, cap: 16000,
      outGoods: ['silver', 'wool'], inGoods: ['grain', 'charcoal', 'salt', 'cloth', 'tea', 'tools'],
      cut: [{ at: 'sguariqorip1', to: 'sguariqorip1', share: 0.04, why: 'South Road toll share' }] },
    { id: 'road.gu.chaki', from: 'sguarichaki1', to: 's5p5j083tj', carriers: 4, cap: 16000,
      outGoods: ['salt', 'nitre'], inGoods: ['grain', 'charcoal', 'cloth', 'tea', 'tools'] },
    { id: 'road.gu.viejo', from: 'sguariviejo1', to: 's5p5j083tj', carriers: 3, cap: 12000,
      outGoods: ['tea', 'charcoal'], inGoods: ['salt', 'cloth', 'tools', 'almanacs'] },
    { id: 'road.kallpa.viejo', from: 'sguarikallp1', to: 'sguariviejo1', carriers: 2, cap: 10000,
      outGoods: ['grain', 'honey'], inGoods: ['tea'] },
    { id: 'road.umapampa.viejo', from: 'sguariumapa1', to: 'sguariviejo1', carriers: 2, cap: 10000,
      outGoods: ['almanacs'], inGoods: ['tea'] },

    // Hill Talei upland circuit (Furtxa <-> Airuna <-> Uintarfera <-> Samarfera <-> Nurzkeita)
    { id: 'road.fx.ai', from: 'stalei000005', to: 'stalei000001', carriers: 4, cap: 14000,
      outGoods: ['iron_ore', 'iron', 'charcoal'], inGoods: ['grain', 'cheese', 'salt', 'tools', 'spirits'] },
    { id: 'road.ui.ai', from: 'stalei000004', to: 'stalei000001', carriers: 3, cap: 12000,
      outGoods: ['cheese', 'wool', 'grain'], inGoods: ['tools', 'iron', 'salt', 'cloth'] },
    { id: 'road.sf.ai', from: 'stalei000002', to: 'stalei000001', carriers: 3, cap: 12000,
      outGoods: ['cheese', 'wool', 'iron'], inGoods: ['tools', 'grain', 'salt'] },
    { id: 'road.sf.ui', from: 'stalei000002', to: 'stalei000004', carriers: 2, cap: 10000,
      outGoods: ['cheese', 'wool'], inGoods: ['grain'] },
    { id: 'road.nk.sf', from: 'stalei000003', to: 'stalei000002', carriers: 3, cap: 12000,
      outGoods: ['salt', 'spirits', 'charcoal'], inGoods: ['iron', 'cheese', 'wool'] },
    { id: 'road.nk.ai', from: 'stalei000003', to: 'stalei000001', carriers: 3, cap: 14000,
      outGoods: ['salt', 'spirits'], inGoods: ['iron', 'tools', 'cheese', 'wool'] },

    // Cross-border plateau spine (Nurzkeita <-> Qoripata & Airuna <-> Guari stealth/trade)
    { id: 'road.nk.qp', from: 'stalei000003', to: 'sguariqorip1', carriers: 3, cap: 14000,
      outGoods: ['iron', 'tools', 'cheese', 'spirits'], inGoods: ['salt', 'silver', 'cloth', 'tea', 'charcoal'] },
    { id: 'road.gu.nk', from: 'sguariqorip1', to: 'sguarichaki1', carriers: 2, cap: 12000,
      outGoods: ['charcoal', 'silver'], inGoods: ['salt'] },

    // Four Gateway Conduits
    { id: 'trade.gate.talia.nk', from: 'gate.talia', to: 'stalei000003', carriers: 4, cap: 16000,
      outGoods: ['salt', 'spirits'], inGoods: ['iron', 'tools', 'cheese', 'wool'] },
    { id: 'trade.gate.talia.qp', from: 'gate.talia', to: 'sguariqorip1', carriers: 4, cap: 16000,
      outGoods: ['salt', 'spirits'], inGoods: ['silver', 'cloth', 'wool'] },
    { id: 'trade.gate.dasri.ck', from: 'gate.dasri', to: 'sguarichaki1', carriers: 4, cap: 18000,
      outGoods: ['salt'], inGoods: ['nitre', 'grain', 'honey', 'tea', 'cloth'] },
    { id: 'trade.gate.catch.ai', from: 'gate.catch', to: 'stalei000001', carriers: 3, cap: 14000,
      outGoods: ['salt'], inGoods: ['cheese', 'iron', 'tools', 'cloth'] },
    { id: 'trade.gate.jimjam.um', from: 'gate.jimjam', to: 'sguariumapa1', carriers: 3, cap: 12000,
      outGoods: ['grain', 'tea'], inGoods: ['almanacs', 'silver', 'wool'] },
  ];

  T.valley = function (o) {
    o = o || {};
    const yr = 365;
    const days = o.days == null ? 400 : o.days;
    const scaleDef = o.scale == null ? 50 : o.scale;
    const drySpring = o.drySpring || '';

    const rate = (perYr, crew, sScale) => {
      const effActors = Math.max(1, Math.round(crew / sScale)) * sScale;
      return perYr / (effActors * yr * 12);
    };

    const S = [];
    const byId = {};

    T.places.forEach(P => {
      const p = T.px(P.px, P.py);
      const sc = o.scale == null ? Math.max(25, P.scale) : o.scale;
      const diet = Object.assign({}, T.diet[P.kind]);
      const works = [];
      const crewMarket = Math.max(sc, Math.round(P.people * 0.08));
      works.push({ id: P.id + '.market', kind: 'market', name: P.name + ' market', crew: crewMarket, out: [], rate: 0 });

      if (P.well) {
        const [lDay, store] = P.well;
        const wCrew = Math.max(sc, Math.round(P.people * 0.08));
        const initAmt = drySpring && P.id === drySpring ? 0 : lDay * store;
        const regen = drySpring && P.id === drySpring ? 0 : lDay;
        works.push({
          id: P.id + '.well', kind: 'well', name: P.name + ' springs',
          crew: wCrew, out: ['water'], rate: rate(lDay * yr, wCrew, sc), cap: lDay * store,
          site: { kind: 'aquifer', amount: initAmt, regen: regen },
        });
      }
      if (P.fodder) {
        const fCrew = Math.max(sc, Math.round(P.people * 0.12));
        works.push({
          id: P.id + '.fodder', kind: 'pasture', name: P.name + ' ichu meadows',
          crew: fCrew, out: ['fodder'], rate: rate(P.fodder * yr, fCrew, sc), cap: P.fodder * 60,
          site: { kind: 'ichu', amount: P.fodder * 60, regen: P.fodder },
        });
      }
      Object.keys(P.make || {}).forEach(g => {
        const perYr = P.make[g];
        const wCrew = Math.max(sc, Math.round(P.people * 0.12));
        works.push({
          id: P.id + '.' + g, kind: g === 'grain' ? 'terraces' : 'workshop', name: g + ' works',
          crew: wCrew, out:[g], rate: rate(perYr, wCrew, sc), cap: Math.max(5000, Math.round(perYr * 1.15)),
        });
      });

      const start = {};
      Object.keys(diet).forEach(g => {
        if (diet[g] > 0) start[g] = Math.ceil(P.people * diet[g] * (g === 'grain' || g === 'water' ? days * 0.18 : 90));
      });
      if (P.well) start.water = drySpring && P.id === drySpring ? 0 : P.well[0] * 12;
      if (P.fodder) start.fodder = P.fodder * 20;
      Object.keys(P.make || {}).forEach(g => {
        start[g] = Math.max(start[g] || 0, Math.round(P.make[g] * 0.08));
      });

      // Avoid consuming goods with 0 diet entry
      delete diet.cookingoil;
      const spec = {
        id: P.id, name: P.name, faction: P.faction, people: P.people,
        x: p.x, z: p.z, scale: sc, eats: diet, keepDays: 20, start: start, works: works,
      };
      S.push(spec);
      byId[P.id] = spec;
    });

    T.gateways.forEach(G => {
      const p = T.px(G.px, G.py);
      const start = { grain: 2e6, water: 2e8, fodder: 2e7, salt: 1.5e6, spirits: 2e5, tea: 2e5 };
      const spec = {
        id: G.id, name: G.name, faction: G.faction, people: 0,
        x: p.x, z: p.z, scale: scaleDef, eats: {}, keepDays: 5, start: start,
        works: [{ id: G.id + '.gate', kind: 'gate', name: G.name, crew: scaleDef, out: [], rate: 0 }],
      };
      S.push(spec);
      byId[G.id] = spec;
    });

    const roads = T.routes.map(R => {
      const A = byId[R.from], B = byId[R.to];
      const km = Math.max(8, Math.hypot(A.x - B.x, A.z - B.z) / 1000 * T.winding);
      const mins = Math.max(180, Math.round(km / T.speedKmDay * 1440));
      const legDays = Math.max(1, Math.round(km / T.speedKmDay * 10) / 10);
      const stagger = Math.max(180, Math.round(mins * 2 / Math.max(1, R.carriers)));
      const exp = {};
      if (R.from.indexOf('gate.') === 0) {
        const gw = T.gateways.find(x => x.id === R.from);
        if (gw && gw.expect) exp[R.from] = Object.assign({}, gw.expect);
      }
      const pSrc = T.places.find(x => x.id === R.from);
      if (pSrc && pSrc.want) exp[R.from] = Object.assign({}, pSrc.want);
      const pDst = T.places.find(x => x.id === R.to);
      if (pDst && pDst.want) exp[R.to] = Object.assign({}, pDst.want);

      return {
        id: R.id,
        from: R.from,
        to: R.to,
        minutes: mins,
        km: Math.round(km),
        legDays: legDays,
        cap: R.cap,
        carriers: R.carriers,
        stagger: stagger,
        want: 35,
        keep: 20,
        goods: { [R.from]: R.outGoods.slice(), [R.to]: R.inGoods.slice() },
        expect: exp,
        provision: {
          beasts: Math.max(20, Math.round(R.cap / 160)),
          eat: { water: 24, fodder: 5 },
          loss: 0.25,
          maxDays: 10,
        },
        cut: R.cut || [],
      };
    });

    const fIds = T.factions.map(f => f.id);
    const rels = [];
    fIds.forEach(a => fIds.forEach(b => {
      if (a === b) return;
      let stance = 'friendly';
      if (o.taliaClosed && ((a === 'tiguantin' && b === 'iziz') || (b === 'tiguantin' && a === 'iziz') ||
          (a === 'hill_talei' && b === 'iziz') || (b === 'hill_talei' && a === 'iziz'))) {
        stance = 'hostile';
      }
      if (o.dasriClosed && ((a === 'tiguantin' && b === 'dasri') || (b === 'tiguantin' && a === 'dasri'))) {
        stance = 'hostile';
      }
      rels.push(stance === 'hostile' ? { a: a, b: b, stance: 'hostile', trade: 'closed' } : { a: a, b: b, stance: stance });
    }));

    return {
      seed: 20261202,
      scale: scaleDef,
      start: 0,
      calendar: T.calendar,
      goods: T.goods,
      factions: T.factions,
      relations: rels,
      settlements: S,
      roads: roads,
      transfers: [],
    };
  };

  return T;
})();
if (typeof module !== 'undefined' && module.exports) module.exports = EHIGHLANDS_TUNE;
