// ================================================================= CORE/REGION DATA — Free Giants (Vrivolci) & Greenstep Tune
// [G data] Pure data & functions for core/region's valley host (core/region/50-region-valley.js, H.simValley), grounded in
// biomes/greenstep/PLAN.md, openworld/populations-gemini.json, openworld/RESOURCES-SETTLEMENTS.md & openworld/TRADE-GEMINI.md:
//   - Polity total: 7,750 people across Greenstep (rmw5sayxeskra / rmw5n1w1rx0u2):
//       * Greater Tallwalls = 3,000 people across 4 linked precincts at px (650, 1268):
//           - `stallwalls01`          Middle Craft, Freedmen's Courts & Brink Truce Ward (1,720 people)
//           - `tallwalls.vrinemeton`  Upper Citadel, Hall of the Unchained & Council of Torcs (420 people)
//           - `tallwalls.undergate`   Subterranean Da-Holwey Waterwheel Smithies & Guano Saltpeter Vaults (360 people)
//           - `tallwalls.veilbasin`   Terrace II Great Veil Plunge-Basin Paddy & Millipede Hamlet (500 people)
//       * Outer Greenstep holds & terrace farmsteads = 4,750 people:
//           - `vr.gatestep`           Gate-Step Gorge Watch & Mere Gardens at px (638, 1212) (650 people)
//           - `vr.cloudstep`          Cloud-Step Basalt-Bridge & Mosshorn Herders at px (662, 1304) (450 people)
//           - `prov.greenstep`        Loam-Step & Hollow-Way Terrace Farmsteads & Cork Groves (3,650 people)
//   - Chloroplast photosynthesis trait: green-skinned Vrivolci Giants (`3.2-3.8 m`) draw 1.65x human grain (instead of 2.6x
//     unmodified Giant intake) while keeping full protein, salt, tool, and blade demand.
//   - Canonical global exports: `saltpeter` (189.78 t/yr #1 on Krator from Da-Holwey veil-swift & millipede guano tubes),
//     `salt` (77.51 t/yr incl. 46.78 t to Amaro/Shumar), `silver` (98.22 kg/yr), `whiskey` (17.54 t/yr), `food` (43.11 t/yr),
//     and forged `blades`; canonical imports: `coal` (107.15 t/yr), `fireclay` (18.97 t/yr), `sugar` (11.51 t/yr).
//   - Strict sanctuary law (`T.sanctuaryEmbargo`): "No collar crosses the Gate-Step uncut" — zero slave trade, zero Dalab
//     biogel/relics, and strict embargo on `blades`, `saltpeter`, and `armour` toward Vothic Ordinators or Dalab hunters.
// Zero THREE, zero DOM, zero numeric `||` defaults.

var VRIVOLCI_TUNE = (function () {
  'use strict';
  var T = {}, D = 1 / 365;

  /* ---- 1. FRAME & CLOCK ---- */
  T.ORIGIN = { px: 650, py: 1268 };
  T.px = function (px, py) {
    return { x: (px - T.ORIGIN.px) * 2000, z: (py - T.ORIGIN.py) * 2000 };
  };
  T.yearDay0 = 142;
  T.clockDay = function (yd) { return (yd - T.yearDay0 + 365) % 365; };

  /* ---- 2. GOODS TABLE ---- */
  T.goods = {
    grain:     { unit: 'kg', crops: ['rice', 'shore-wild-rice'], gloss: 'Terrace II bunded basalt-paddy wet rice' },
    produce:   { unit: 'kg', crops: ['giant-lotus', 'ashroot', 'fiddleheads', 'cloud-tamarillo'], gloss: 'giant lotus root, ashroot & tree-fern fiddleheads' },
    meat:      { unit: 'kg', gloss: 'smoked fern-boar, mosshorn & highland mutton' },
    wool:      { unit: 'kg', gloss: 'checked weld-woad-madder breacan wool' },
    dyes:      { unit: 'kg', gloss: 'valley woad, weld & rosette lichen dyes' },
    timber:    { unit: 'kg', gloss: 'rot-proof tier cedar, sprawl-oak cork & coilbark' },
    charcoal:  { unit: 'kg', gloss: 'Hollow-Way hardwood & cork-trim charcoal' },
    coal:      { unit: 'kg', note: 'imported (107.15 t/yr via Shim/Sethas smuggling & western saddle) for Undergate rille-forges' },
    fireclay:  { unit: 'kg', note: 'imported (18.97 t/yr) for crucible & trip-hammer hearth linings' },
    iron:      { unit: 'kg', gloss: 'Greenstep contact-skarn magnetite & bog-iron bloom' },
    tin:       { unit: 'kg', gloss: 'Greenstep granite-margin cassiterite tin (#1 global endowment)' },
    copper:    { unit: 'kg', gloss: 'skarn chalcopyrite copper for Freedman Torcs' },
    bronze:    { unit: 'kg', gloss: 'cast Torc-bronze & waterwheel bearing metal' },
    silver:    { unit: 'kg', gloss: 'skarn & rille-vein native silver (98.2 kg/yr exported)' },
    blades:    { unit: 'piece', gloss: 'Four-Arm waterwheel-forged Giant greatswords, polearms & freedman bolts' },
    armour:    { unit: 'piece', gloss: 'Thracian-Gaulish bronze/iron Giant laminar & freedman mail' },
    tools:     { unit: 'kg', gloss: 'basalt-quarry wedges, paddy mattocks & surgical excision instruments' },
    saltpeter: { unit: 'kg', gloss: 'Da-Holwey lava-tube veil-swift & millipede guano nitre (189.78 t/yr #1 global export)' },
    salt:      { unit: 'kg', gloss: 'Greenstep halite seep-pan salt (77.51 t/yr exported, 46.8 t to Shumar)' },
    whiskey:   { unit: 'kg', gloss: 'Da-Talwal charred-oak rice & ashroot single-pot whiskey (17.54 t/yr exported)' },
    tea:       { unit: 'kg', gloss: 'Terrace IV cloud-bench mist tea & rimdew tisane' },
    medicine:  { unit: 'kg', gloss: 'rimdew, camphor & Halls-marker excision salves' },
    biogel_hormone: { unit: 'kg', gloss: 'Giant growth & four-arm metabolic hormone brewed in captured Dalab stoneware biogel vats by Tallwalls sanctuary Genepriests' },
    sugar:     { unit: 'kg', note: 'imported cane/carob sweetener (11.51 t/yr)' }
  };

  /* Sanctuary embargo: never exported to Vothic Ordinators or Dalab hunter-priests */
  T.sanctuaryEmbargo = ['blades', 'armour', 'saltpeter', 'iron', 'bronze', 'tools', 'biogel_hormone'];

  /* ---- 3. CHLOROPLAST GIANT & FREEDMAN DIETS (kg/person/day) ---- */
  /* Green-skinned Vrivolci Giants carry Dalab's chloroplast photosynthesis modification: under Greenstep's 1,522 mm rain
     and Cfa/Cfb sun breaks they require ~1.65x human grain (230 kg/yr instead of 360 kg/yr unmodified Giant), plus rich
     lotus/ashroot produce, meat, salt, whiskey, wool, Giant biogel hormone from Tallwalls' Genepriest vats, and heavy four-arm tool/blade replacement. */
  T.diet = {
    giant: {
      grain: 230 * D, produce: 110 * D, meat: 34 * D, salt: 12.5 * D,
      whiskey: 5.2 * D, tea: 2.2 * D, wool: 3.4 * D, tools: 1.1 * D,
      blades: 0.06 * D, armour: 0.03 * D, medicine: 0.6 * D, biogel_hormone: 1.6 * D
    },
    freedman: {
      grain: 140 * D, produce: 78 * D, meat: 18 * D, salt: 5.8 * D,
      whiskey: 2.4 * D, tea: 1.8 * D, wool: 1.6 * D, tools: 0.45 * D,
      sugar: 1.4 * D, medicine: 0.45 * D
    },
    smith: {
      grain: 185 * D, produce: 92 * D, meat: 28 * D, salt: 9.0 * D,
      whiskey: 4.0 * D, tea: 2.0 * D, wool: 2.2 * D, tools: 0.95 * D,
      blades: 0.04 * D
    },
    rural: {
      grain: 155 * D, produce: 95 * D, meat: 16 * D, salt: 5.5 * D,
      whiskey: 1.8 * D, tea: 1.5 * D, wool: 1.4 * D, tools: 0.4 * D
    }
  };

  function blendDiet(giantShare, baseKey) {
    var g = T.diet.giant, b = T.diet[baseKey] || T.diet.freedman, out = {};
    var keys = Object.keys(T.goods);
    for (var i = 0; i < keys.length; i++) {
      var k = keys[i];
      var gv = g[k] == null ? 0 : g[k];
      var bv = b[k] == null ? 0 : b[k];
      var v = gv * giantShare + bv * (1 - giantShare);
      if (v > 0) out[k] = +v.toFixed(6);
    }
    return out;
  }
  T.blendDiet = blendDiet;

  /* ---- 4. GREENSTEP MONSOON & SANCTUARY CALENDAR ---- */
  T.calendar = {
    windows: {
      veil_flood:    [40, 125],   /* spring snowmelt off Terrace V shield swells the 430 m Great Veil curtains */
      lotus_paddy:   [95, 235],   /* Terrace II rice, giant-lotus & ashroot growing season */
      guano_harvest: [150, 275],  /* Da-Holwey dry-bench nitre scraping & leaching after veil-swift fledging */
      saddle_truce:  [115, 290],  /* snow-free NE saddle caravan window to Amaro / Shumar */
      torc_moot:     [260, 275],  /* autumn Council of Torcs & melting of cut collars in the Hall of the Unchained */
      whiskey_still: [255, 345]   /* post-harvest ashroot & rice pot-still distilling */
    }
  };

  /* ---- 5. PLACES & PRECINCTS (7,750 TOTAL VRIVOLCI POLITY; 3,000 GREATER TALLWALLS) ---- */
  T.places = [
    {
      id: 'stallwalls01',
      name: 'Tallwalls — Middle Craft, Freedmens Courts & Brink Truce Ward',
      px: 650, py: 1268,
      people: 1720,
      giantShare: 0.38,
      dalabiShare: 0.26,
      vothicShare: 0.28,
      outlanderShare: 0.08,
      dietKey: 'freedman',
      role: 'city'
    },
    {
      id: 'tallwalls.vrinemeton',
      parent: 'stallwalls01',
      name: 'Vrinemeton — Upper Citadel, Hall of the Unchained & Council of Torcs',
      px: 650, py: 1268.2,
      people: 420,
      giantShare: 0.62,
      dalabiShare: 0.18,
      vothicShare: 0.20,
      outlanderShare: 0.0,
      dietKey: 'giant',
      role: 'citadel'
    },
    {
      id: 'tallwalls.undergate',
      parent: 'stallwalls01',
      name: 'Da-Holwey Undergate — Four-Arm Waterfall Smithies & Guano Nitre Vaults',
      px: 649.8, py: 1268.1,
      people: 360,
      giantShare: 0.45,
      dalabiShare: 0.30,
      vothicShare: 0.25,
      outlanderShare: 0.0,
      dietKey: 'smith',
      role: 'cavern'
    },
    {
      id: 'tallwalls.veilbasin',
      parent: 'stallwalls01',
      name: 'Veil Basin — Terrace II Cataract Paddies & Tube Millipede Barns',
      px: 649.5, py: 1266.8,
      people: 500,
      giantShare: 0.36,
      dalabiShare: 0.34,
      vothicShare: 0.30,
      outlanderShare: 0.0,
      dietKey: 'rural',
      role: 'paddy'
    },
    {
      id: 'vr.gatestep',
      name: 'Da-Geytstep — Northern Gorge Watch-Towers & Mere Gardens',
      px: 638, py: 1212,
      people: 650,
      giantShare: 0.46,
      dalabiShare: 0.24,
      vothicShare: 0.30,
      outlanderShare: 0.0,
      dietKey: 'rural',
      role: 'fort'
    },
    {
      id: 'vr.cloudstep',
      name: 'Da-Klaudstep — Basalt Roof-Bridges, Mist-Tea & Mosshorn Herds',
      px: 662, py: 1304,
      people: 450,
      giantShare: 0.52,
      dalabiShare: 0.22,
      vothicShare: 0.26,
      outlanderShare: 0.0,
      dietKey: 'rural',
      role: 'highland'
    },
    {
      id: 'prov.greenstep',
      name: 'Greenstep Loam-Step & Hollow-Way Terrace Steadings',
      px: 644, py: 1242,
      people: 3650,
      giantShare: 0.40,
      dalabiShare: 0.30,
      vothicShare: 0.30,
      outlanderShare: 0.0,
      dietKey: 'rural',
      role: 'countryside',
      scale: 50
    }
  ];

  /* ---- 6. EXTERNAL SANCTUARY & CARAVAN GATEWAYS (TRADE-GEMINI.md) ---- */
  T.gateways = [
    {
      id: 'gate.shumar-saddle',
      name: 'NE Highland Saddle Highway to Amaro (Shumar, 371 km)',
      entry: 'stallwalls01',
      days: 8,
      carriers: 4,
      cap: 28000,
      in: ['coal', 'fireclay', 'sugar'],
      out: ['salt', 'whiskey', 'produce', 'blades'],
      targetOutYr: { salt: 46775, whiskey: 6874, produce: 14000, blades: 45 },
      closedWinter: [330, 45]
    },
    {
      id: 'gate.shim-smugglers',
      name: 'Lower Clodosriba & Lake of Shim Smuggler Barges (Roketstad & Iziz Nitre Trade)',
      entry: 'vr.gatestep',
      days: 10,
      carriers: 6,
      cap: 42000,
      in: ['coal', 'fireclay', 'sugar'],
      out: ['saltpeter', 'salt', 'silver', 'whiskey', 'produce'],
      targetOutYr: { saltpeter: 189780, salt: 30735, silver: 98, whiskey: 10666, produce: 29110 }
    }
  ];

  T.gatePool = {
    coal: 320000,
    fireclay: 65000,
    sugar: 45000
  };

  /* ---- 7. PURE CENSUS SUMMARY ---- */
  T.census = function () {
    var total = 0, greaterTallwalls = 0, giants = 0, dalabi = 0, vothic = 0, outlanders = 0;
    var bySim = {};
    for (var i = 0; i < T.places.length; i++) {
      var p = T.places[i];
      total += p.people;
      bySim[p.id] = p.people;
      if (p.id === 'stallwalls01' || p.parent === 'stallwalls01') {
        greaterTallwalls += p.people;
      }
      giants += Math.round(p.people * p.giantShare);
      dalabi += Math.round(p.people * p.dalabiShare);
      vothic += Math.round(p.people * p.vothicShare);
      outlanders += Math.round(p.people * p.outlanderShare);
    }
    return {
      polityTotal: total,
      greaterTallwalls: greaterTallwalls,
      giants: giants,
      freedmen: total - giants,
      dalabi: dalabi,
      vothic: vothic,
      outlanders: outlanders,
      bySim: bySim
    };
  };

  /* ---- 8. BUILD H.simValley(V) SPEC ---- */
  T.valley = function () {
    var S = [], R = [], byId = {};
    var KSeat = 10;

    function startStock(eats, people, extra) {
      var st = {};
      var keys = Object.keys(T.goods);
      for (var i = 0; i < keys.length; i++) {
        var g = keys[i];
        var daily = (eats[g] == null ? 0 : eats[g]) * people;
        if (daily > 0) st[g] = Math.ceil(daily * 45);
      }
      if (extra) {
        var ek = Object.keys(extra);
        for (var j = 0; j < ek.length; j++) {
          var k = ek[j];
          st[k] = (st[k] == null ? 0 : st[k]) + extra[k];
        }
      }
      return st;
    }

    for (var i = 0; i < T.places.length; i++) {
      var P = T.places[i];
      var pos = T.px(P.px, P.py);
      var eats = blendDiet(P.giantShare, P.dietKey);
      var works = [];
      var extra = {};

      if (P.id === 'stallwalls01') {
        extra = { coal: 18000, fireclay: 4500, salt: 24000, saltpeter: 28000, whiskey: 6000, grain: 35000, produce: 25000, wool: 4000, blades: 80 };
        works = [
          { id: 'tw.bazaar', kind: 'bazaar', name: 'Brink Truce Bazaar & Salt Weigh-Court', crew: 40, out: ['salt'], rate: 3.4 },
          { id: 'tw.dyeworks', kind: 'weaver', name: 'Madder, Weld & Valley-Woad Breacan Looms', crew: 60, out: ['wool'], rate: 0.032 },
          { id: 'tw.whiskey', kind: 'distillery', name: 'Da-Talwal Charred-Oak Rice & Ashroot Pot-Stills', crew: 50, out: ['whiskey'], rate: 1.45 },
          { id: 'tw.toolshop', kind: 'smithy', name: 'Freedmens Fine-Tool & Crossbow Bench', crew: 50, out: ['tools'], rate: 0.034 },
          { id: 'tw.saltpans', kind: 'salt-works', name: 'Terrace III Halite Seep-Pans', crew: 60, out: ['salt'], rate: 4.8 }
        ];
      } else if (P.id === 'tallwalls.vrinemeton') {
        extra = { bronze: 2500, medicine: 1400, biogel_hormone: 1800, blades: 60, armour: 40, grain: 12000 };
        works = [
          { id: 'tw.biogel-vats', kind: 'alchemy', name: 'Captured Dalab Biogel Vats & Sanctuary Genepriest Hormone Hall', crew: 40, out: ['biogel_hormone'], rate: 0.72 },
          { id: 'tw.torc-hearth', kind: 'foundry', name: 'Hall of the Unchained Collar-Melting & Torc Hearth', crew: 30, out: ['bronze'], rate: 0.086 },
          { id: 'tw.chirurgeons', kind: 'apothecaries', name: 'Sanctuary Subdermal-Marker Excision Surgery', crew: 30, out: ['medicine'], rate: 0.35 },
          { id: 'tw.armourers', kind: 'armoury', name: 'Four-Arm Laminar & Freedman Mail Hall', crew: 40, out: ['armour'], rate: 0.025 }
        ];
      } else if (P.id === 'tallwalls.undergate') {
        extra = { coal: 26000, fireclay: 6000, iron: 14000, saltpeter: 45000, silver: 120, blades: 95 };
        works = [
          { id: 'tw.nitre-tubes', kind: 'nitre-works', name: 'Da-Holwey Veil-Swift & Millipede Guano Saltpeter Vats', crew: 90, out: ['saltpeter'], rate: 8.2 },
          { id: 'tw.wheel-forges', kind: 'blade-works', name: 'Four-Arm 14 m Waterfall Trip-Hammer Smithies', crew: 80, out: ['blades'], rate: 0.055 },
          { id: 'tw.skarn-bloom', kind: 'smelter', name: 'Undergate Skarn Magnetite & Cassiterite Furnaces', crew: 50, out: ['iron'], rate: 0.059 },
          { id: 'tw.silver-vein', kind: 'mine', name: 'Rille-Wall Native Silver & Tin Adit', crew: 40, out: ['silver'], rate: 0.014 }
        ];
      } else if (P.id === 'tallwalls.veilbasin') {
        extra = { grain: 42000, produce: 32000, meat: 6000, timber: 8000 };
        works = [
          { id: 'tw.veil-paddies', kind: 'paddy', name: 'Veil Basin 70-Plot Wet Rice & Giant-Lotus Paddies', crew: 140, out: ['grain'], rate: 2.6 },
          { id: 'tw.lotus-ashroot', kind: 'garden', name: 'Spray-Mist Giant Lotus Root & Ashroot Terraces', crew: 80, out: ['produce'], rate: 2.8 },
          { id: 'tw.millipede-barn', kind: 'pasture', name: 'Lava-Tube Draught Millipede & Fern-Boar Pens', crew: 40, out: ['meat'], rate: 0.95 }
        ];
      } else if (P.id === 'vr.gatestep') {
        extra = { coal: 24000, fireclay: 5000, sugar: 4000, saltpeter: 22000, grain: 20000 };
        works = [
          { id: 'vr.gate-gardens', kind: 'garden', name: 'Gate-Mere Gardens & Barge Landing', crew: 120, out: ['produce'], rate: 2.1 },
          { id: 'vr.gate-rice', kind: 'paddy', name: 'Lower Clodosriba Floodplain Paddies', crew: 110, out: ['grain'], rate: 2.2 },
          { id: 'vr.gate-charcoal', kind: 'charcoal-works', name: 'Sprawl-Oak & Cork-Trim Kilns', crew: 40, out: ['charcoal'], rate: 0.19 }
        ];
      } else if (P.id === 'vr.cloudstep') {
        extra = { tea: 4500, wool: 3500, meat: 5000, medicine: 1500 };
        works = [
          { id: 'vr.cloud-tea', kind: 'tea-garden', name: 'Terrace IV Basalt-Bridge Mist-Tea & Rimdew Gardens', crew: 90, out: ['tea'], rate: 0.42 },
          { id: 'vr.mosshorn-herds', kind: 'pasture', name: 'Cloud-Step Tame Mosshorn & Highland Sheep Flocks', crew: 90, out: ['meat'], rate: 1.15 },
          { id: 'vr.cloud-wool', kind: 'wool-works', name: 'Cloud-Bench Highland Fleece Sheds', crew: 50, out: ['wool'], rate: 0.0316 }
        ];
      } else {
        extra = { grain: 140000, produce: 95000, meat: 24000, timber: 22000 };
        works = [
          { id: 'vr.loam-rice', kind: 'paddy', name: 'Loam-Step Terraced Wet-Rice Paddies', crew: 850, out: ['grain'], rate: 2.5 },
          { id: 'vr.loam-roots', kind: 'garden', name: 'Loam-Step Ashroot, Lotus & Tamarillo Plots', crew: 550, out: ['produce'], rate: 2.4 },
          { id: 'vr.loam-stock', kind: 'pasture', name: 'Greenstep Fern-Boar, Goat & Burden-Beast Pastures', crew: 300, out: ['meat'], rate: 1.05 },
          { id: 'vr.loam-cork', kind: 'forestry', name: 'Tier-Cedar & Stripped Cork-Oak Groves', crew: 150, out: ['timber'], rate: 1.6 }
        ];
      }

      var rec = {
        id: P.id,
        parent: P.parent,
        name: P.name,
        faction: 'vrivolci',
        people: P.people,
        scale: P.scale == null ? KSeat : P.scale,
        x: pos.x,
        z: pos.z,
        eats: eats,
        keepDays: 24,
        start: startStock(eats, P.people, extra),
        works: works
      };
      S.push(rec);
      byId[P.id] = rec;
    }

    /* Internal Greenstep & Greater Tallwalls roads (cataract stair, spiral tube ramp, rille bridges) */
    R.push(
      {
        id: 'stair.veilbasin-tallwalls',
        from: 'tallwalls.veilbasin',
        to: 'stallwalls01',
        minutes: 55,
        cap: 18000,
        carriers: 4,
        stagger: 14,
        want: 36,
        keep: 14,
        goods: {
          'tallwalls.veilbasin': ['grain', 'produce', 'meat', 'timber'],
          'stallwalls01': ['salt', 'tools', 'wool', 'whiskey', 'medicine', 'biogel_hormone', 'sugar']
        }
      },
      {
        id: 'ramp.undergate-tallwalls',
        from: 'tallwalls.undergate',
        to: 'stallwalls01',
        minutes: 30,
        cap: 22000,
        carriers: 4,
        stagger: 8,
        want: 40,
        keep: 12,
        goods: {
          'tallwalls.undergate': ['saltpeter', 'blades', 'iron', 'silver'],
          'stallwalls01': ['grain', 'produce', 'meat', 'salt', 'whiskey', 'tea', 'wool', 'coal', 'fireclay', 'tools', 'biogel_hormone']
        }
      },
      {
        id: 'avenue.vrinemeton-tallwalls',
        from: 'tallwalls.vrinemeton',
        to: 'stallwalls01',
        minutes: 25,
        cap: 14000,
        carriers: 3,
        stagger: 8,
        want: 36,
        keep: 14,
        goods: {
          'tallwalls.vrinemeton': ['biogel_hormone', 'medicine', 'armour', 'bronze'],
          'stallwalls01': ['grain', 'produce', 'meat', 'salt', 'whiskey', 'tea', 'wool', 'tools', 'blades']
        }
      },
      {
        id: 'road.loamstep-tallwalls',
        from: 'prov.greenstep',
        to: 'stallwalls01',
        minutes: 360,
        cap: 45000,
        carriers: 6,
        stagger: 60,
        want: 42,
        keep: 16,
        goods: {
          'prov.greenstep': ['grain', 'produce', 'meat', 'timber'],
          'stallwalls01': ['salt', 'tools', 'wool', 'whiskey', 'medicine', 'biogel_hormone']
        }
      },
      {
        id: 'road.cloudstep-tallwalls',
        from: 'vr.cloudstep',
        to: 'stallwalls01',
        minutes: 420,
        cap: 20000,
        carriers: 3,
        stagger: 140,
        want: 42,
        keep: 16,
        goods: {
          'vr.cloudstep': ['tea', 'meat', 'wool'],
          'stallwalls01': ['grain', 'produce', 'salt', 'tools', 'whiskey', 'sugar', 'biogel_hormone']
        }
      },
      {
        id: 'road.gatestep-tallwalls',
        from: 'vr.gatestep',
        to: 'stallwalls01',
        minutes: 720,
        cap: 38000,
        carriers: 6,
        stagger: 120,
        want: 45,
        keep: 14,
        goods: {
          'vr.gatestep': ['coal', 'fireclay', 'sugar', 'charcoal'],
          'stallwalls01': ['saltpeter', 'salt', 'silver', 'whiskey', 'tools', 'wool', 'tea', 'medicine', 'biogel_hormone']
        }
      }
    );

    /* External Caravan & Smuggler Gateways */
    var gateWantDays = 90;
    for (var gi = 0; gi < T.gateways.length; gi++) {
      var G = T.gateways[gi];
      var pool = {};
      for (var pi = 0; pi < G.in.length; pi++) {
        var gk = G.in[pi];
        if (T.gatePool[gk] != null) pool[gk] = T.gatePool[gk];
      }
      var entryS = byId[G.entry];
      S.push({
        id: G.id,
        name: G.name,
        faction: 'truce-factors',
        people: 0,
        x: entryS.x,
        z: entryS.z - 400000,
        scale: KSeat,
        eats: {},
        keepDays: 0,
        start: pool,
        works: [{ id: G.id + '.pool', kind: 'bazaar', name: G.name + ': caravan pool', crew: 0, out: [], rate: 0 }]
      });

      var expGate = {};
      var outKeys = Object.keys(G.targetOutYr || {});
      for (var oi = 0; oi < outKeys.length; oi++) {
        var ok = outKeys[oi];
        expGate[ok] = G.targetOutYr[ok] / gateWantDays;
      }
      var expEntry = G.id === 'gate.shumar-saddle'
        ? { coal: 120, fireclay: 25, sugar: 18 }
        : { coal: 240, fireclay: 45, sugar: 28 };

      var m = G.days * 1440;
      var rd = {
        id: 'trade.' + G.id,
        from: G.id,
        to: G.entry,
        minutes: m,
        carriers: G.carriers,
        stagger: Math.round(m / G.carriers),
        cap: G.cap,
        most: Math.round(G.cap * 0.65),
        keep: 14,
        want: gateWantDays,
        goods: { [G.id]: G.in.slice(), [G.entry]: G.out.slice() },
        expect: { [G.id]: expGate, [G.entry]: expEntry }
      };
      if (G.closedWinter) rd.closed = [{ legs: [0, 1], window: G.closedWinter }];
      R.push(rd);
    }

    var transfers = [
      {
        id: 'torc.moot.feast',
        from: 'stallwalls01',
        to: 'tallwalls.vrinemeton',
        goods: { whiskey: 450, meat: 600, grain: 1200 },
        season: 'torc_moot'
      }
    ];

    return {
      seed: 20261206,
      scale: KSeat,
      start: 0,
      calendar: T.calendar,
      goods: T.goods,
      food: { grain: 1.0, produce: 0.55, meat: 1.4 },
      factions: [
        { id: 'vrivolci', name: 'The Free Giants (Vrivolci) & Unchained Sanctuary of Tallwalls' },
        { id: 'truce-factors', name: 'Saddle & Lake-of-Shim Truce Factors (Shumari, Iron Republic & Iziz buyers)' }
      ],
      relations: [
        { a: 'vrivolci', b: 'truce-factors', stance: 'friendly' },
        { a: 'truce-factors', b: 'vrivolci', stance: 'friendly' }
      ],
      settlements: S,
      roads: R,
      transfers: transfers
    };
  };

  return T;
})();

if (typeof module !== 'undefined') module.exports = VRIVOLCI_TUNE;
