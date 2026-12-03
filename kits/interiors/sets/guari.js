/* ======================== Interior set: Guari of Tiguantin (kits/guari) ========================
   The interiors of the Principality of Tiguantin on the eastern highlands plateau (kits/guari/PLAN.md):
   drystone high-puna dwellings under ichu-thatch gables with club and owl-head ridge finials, the Four
   Benches' lime-plastered lineage halls, painted stepped huaca platform sanctums climbed by ramps,
   Qoripata huayra silver-smelting and sheet-silver smithies, cochineal/sulfur/woad weaving and dyeing
   houses, pyrographed gourd and royal white-kaolin workshops, carbonate lime-kiln sheds, tower-honey
   and chuno storehouses, Nutarana knot-runner relay tambos, and Talia-style Izani road tollhouses.
   Local frame: origin at plot centre on ground, +z front, metres.
   Furniture culture: guari (kits/catalog/krator-master-furniture-guari.js), chained to talia, dalab,
   iziz, generic and scrap.
   ====================================================================== */
(function (IX) {
  'use strict';
  if (!IX || !IX.sets || IX.sets.byName.guari) return;
  const SH = IX.sets.shape, rect = SH.rect;
  const POOR = 0.22, MID = 0.52, RICH = 0.82, CIVIC = 0.72;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'], CIV = ['civic'];
  const SEATS = IX.SEAT_TYPES, ITEM = IX.ITEM_ROLES, FOOD = IX.FOOD_ROLES, SURFACE = IX.SURFACE_GROUP;

  if (!IX.CULTURE_FAMILY.guari) IX.CULTURE_FAMILY.guari = ['talia', 'dalab', 'iziz', 'generic', 'scrap'];

  const guKind = function (k, spec, alias, w) {
    if (!IX.PROGRAMS[k]) { IX.PROGRAMS[k] = spec; IX.KIND_ALIAS[k] = alias; IX.KIND_WEIGHT[k] = w || 1.4; }
  };

  /* 1. High-puna drystone household cottage (satisfies residence rule: bed + hearth + chest/niche + food/water/chuno) */
  guKind('gu_puna_cottage', {
    require: [
      { need: 'sleeping dais', types: ['bed'], n: 1 },
      { need: 'hearth', types: ['stove', 'brazier'], n: 1 },
      { need: 'wall niche or chest', types: ['storage'], roles: ITEM, n: 1 },
      { need: 'chuno or water store', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }
    ],
    optional: [
      { types: ['workstation'], max: 1 },
      { types: ['loom'], max: 1 },
      { types: ['vessel', 'stack', 'storage'], max: 2 },
      { types: SEATS, max: 2 },
      { types: ['table'], max: 1 },
      SURFACE
    ],
    extra: 4.5
  }, ['cottage', 'living', 'bedroom', 'kitchen'], 1.4);

  /* 2. Four-Benches lineage hall & Curaca audience chamber */
  guKind('gu_bench_hall', {
    require: [
      { need: 'bench-throne', types: ['seating'], roles: ['throne'], n: 1 },
      { need: 'lineage benches', types: ['bench', 'seating'], n: 2 },
      { need: 'goblet stand or shrine', types: ['shrine', 'altar'], n: 1 }
    ],
    optional: [
      { types: ['table'], max: 2 },
      { types: ['bench', 'seating'], max: 4 },
      { types: ['storage'], max: 2 },
      { types: ['vessel'], max: 2 },
      { types: ['monument', 'statue', 'banner', 'art'], max: 2 },
      { types: ['brazier', 'lamp'], max: 2 },
      SURFACE
    ],
    extra: 5.5
  }, ['hall', 'audience', 'court', 'antechamber', 'living'], 2.0);

  /* 3. Painted huaca platform sanctum & Apu Double Dark shrine */
  guKind('gu_huaca_shrine', {
    require: [
      { need: 'offering altar', types: ['altar'], n: 1 },
      { need: 'sacred goblet stand', types: ['shrine'], n: 1 },
      { need: 'apu cairn', types: ['monument', 'statue'], n: 1 }
    ],
    optional: [
      { types: ['bench', 'seating'], max: 2 },
      { types: ['storage', 'vessel'], max: 2 },
      { types: ['brazier', 'lamp'], max: 2 },
      SURFACE
    ],
    extra: 6.0
  }, ['shrine', 'temple', 'hall', 'court', 'antechamber'], 1.8);

  /* 4. Qoripata huayra blowpipe silver smelter & sheet-silver smithy */
  guKind('gu_smelter', {
    require: [
      { need: 'huayra blowpipe furnace', types: ['stove'], roles: ['forge', 'hearth'], n: 1 },
      { need: 'anvil-stone', types: ['workstation'], roles: ['anvil', 'workbench'], n: 1 }
    ],
    optional: [
      { types: ['stove', 'workstation'], max: 2 },
      { types: ['vessel', 'storage', 'stack'], max: 2 },
      { types: SEATS, max: 1 },
      SURFACE
    ],
    extra: 5.5
  }, ['smithy', 'workshop', 'store', 'yard'], 1.7);

  /* 5. Cochineal, sulfur & woad backstrap-weaving and dyeing workshop */
  guKind('gu_weaver_shop', {
    require: [
      { need: 'weaving and dye vats', types: ['loom'], n: 1 },
      { need: 'cloth and yarn storage', types: ['storage', 'stack'], n: 1 }
    ],
    optional: [
      { types: ['loom', 'workstation'], max: 2 },
      { types: ['vessel', 'storage', 'stack'], max: 2 },
      { types: ['table', 'counter'], max: 1 },
      { types: SEATS, max: 2 },
      SURFACE
    ],
    extra: 5.0
  }, ['workshop', 'shop', 'living', 'store'], 1.6);

  /* 6. Pyrographed gourd & royal white-kaolin vessel workshop */
  guKind('gu_gourd_shop', {
    require: [
      { need: 'gourd pyrography bench', types: ['workstation'], roles: ['workbench'], n: 1 },
      { need: 'stone pigment mortar', types: ['workstation'], n: 1 }
    ],
    optional: [
      { types: ['storage', 'shelf', 'vessel'], max: 3 },
      { types: ['table', 'counter'], max: 1 },
      { types: SEATS, max: 1 },
      SURFACE
    ],
    extra: 5.0
  }, ['workshop', 'study', 'shop', 'store'], 1.5);

  /* 7. Carbonate lime-slaking & huaca mural pigment works */
  guKind('gu_lime_works', {
    require: [
      { need: 'slaked-lime trough', types: ['workstation'], n: 1 },
      { need: 'mineral stores', types: ['storage', 'stack', 'vessel'], n: 1 }
    ],
    optional: [
      { types: ['workstation'], max: 2 },
      { types: ['vessel', 'storage', 'stack'], max: 3 },
      SURFACE
    ],
    extra: 5.0
  }, ['workshop', 'store', 'yard'], 1.5);

  /* 8. Sealed stone tower-honey jar & freeze-dried chuno storehouse */
  guKind('gu_storehouse', {
    require: [
      { need: 'honey jar rack', types: ['storage'], roles: FOOD, n: 1 },
      { need: 'chuno mat', types: ['stack'], roles: FOOD, n: 1 }
    ],
    optional: [
      { types: ['vessel', 'storage', 'stack'], max: 4 },
      { types: ['workstation'], max: 1 },
      SURFACE
    ],
    extra: 4.0
  }, ['store', 'shop', 'kitchen', 'magazine'], 1.5);

  const L = [];
  const add = function (it) { it.culture = it.culture || 'guari'; L.push(it); return it; };
  const skip = function (key, name, types, why) { L.push({ key: key, name: name, culture: 'guari', types: types, skip: why }); };

  /* ---------------- DWELLINGS (Guari, Kallpamarca, Umapampa, Tiguantin Viejo) */
  add({ key: 'gu_house_poor', name: 'Guari drystone puna cottage', wealth: POOR, types: SF, lot: [10, 9],
    bodies: [{ id: 'cottage', poly: rect(6.6, 5.4), y: 0.2, wall: 0.35, roof: 'gable', pitch: 0.65,
      levels: [{ h: 2.8 }], doors: [{ at: [0, 2.7], w: 0.95 }], program: ['gu_puna_cottage'] }],
    note: 'one-room high-puna drystone cottage under an ichu-thatch gable with club finials' });

  add({ key: 'gu_house_mid', name: 'Guari two-room terrace house', wealth: MID, types: SF, lot: [13, 10],
    bodies: [{ id: 'house', poly: rect(9.6, 6.2), y: 0.25, wall: 0.36, roof: 'gable', pitch: 0.65,
      levels: [{ h: 3.0 }], doors: [{ at: [-1.6, 3.1], w: 1.05 }],
      program: ['living', 'bedroom'] }],
    note: 'hearth, batan grinder and urpu jar in the main room; sleeping platform and trapezoidal wall niche in the inner room' });

  add({ key: 'gu_house_courtyard', name: 'Guari sunken-corral household compound', wealth: MID, types: MF, units: 2, lot: [18, 16],
    bodies: [
      { id: 'north', poly: rect(12.4, 5.6, 0, -4.2), y: 0.25, wall: 0.36, roof: 'gable', pitch: 0.65,
        levels: [{ h: 3.0 }], doors: [{ at: [-2.4, -1.4], w: 1.0 }, { at: [2.4, -1.4], w: 1.0 }],
        program: ['gu_puna_cottage', 'bedroom'] },
      { id: 'west', poly: rect(5.4, 8.8, -5.2, 2.4), y: 0.2, wall: 0.34, roof: 'gable', pitch: 0.62,
        levels: [{ h: 2.9 }], doors: [{ at: [-2.5, 2.4], w: 1.0 }],
        program: ['gu_puna_cottage'] }
    ],
    note: 'two kin households sharing a sunken drystone llama corral and chuno-drying yard' });

  add({ key: 'gu_house_lord', name: 'Bench-lord plastered court house', wealth: RICH, types: SF, lot: [20, 18],
    bodies: [
      { id: 'hall', poly: rect(14.4, 7.6, 0, -3.4), y: 0.45, wall: 0.42, roof: 'gable', pitch: 0.68,
        levels: [{ h: 3.8 }], doors: [{ at: [0, 0.4], w: 1.5 }],
        program: ['gu_bench_hall', 'bedroom'] },
      { id: 'service', poly: rect(12.0, 5.4, 0, 4.6), y: 0.25, wall: 0.36, roof: 'gable', pitch: 0.62,
        levels: [{ h: 3.1 }], doors: [{ at: [-2.2, 1.9], w: 1.1 }, { at: [2.6, 1.9], w: 1.1 }],
        program: ['kitchen', 'gu_storehouse'] }
    ],
    note: 'lime-plastered bench-lord residence with fanged owl-warrior frieze hall and honey/kaolin stores' });

  /* ---------------- CIVIC, SACRED & FOUR-BENCHES HALLS */
  add({ key: 'gu_four_benches_hall', name: 'Hall of the Four Benches (Curacazgo seat)', wealth: RICH, types: CIV, lot: [28, 18],
    bodies: [{ id: 'great_hall', poly: rect(22.4, 11.2), y: 0.6, wall: 0.48, roof: 'gable', pitch: 0.68,
      levels: [{ h: 4.6 }], doors: [{ at: [-4.8, 5.6], w: 1.8 }, { at: [4.8, 5.6], w: 1.8 }],
      program: ['gu_bench_hall', 'audience', 'gu_storehouse'] }],
    note: 'great lime-plastered lineage hall on a battered carbonate-ashlar terrace climbed by a central ramp' });

  add({ key: 'gu_huaca_platform', name: 'Painted huaca platform and Double Dark sanctum', wealth: RICH, types: ['religious', 'civic'], lot: [36, 32],
    bodies: [{ id: 'sanctum', poly: rect(14.8, 9.2, 0, -4.0), y: 4.8, wall: 0.46, roof: 'gable', pitch: 0.72,
      levels: [{ h: 4.4 }], doors: [{ at: [0, 0.6], w: 1.8 }],
      program: ['gu_huaca_shrine', 'shrine'] }],
    note: 'gabled sanctum atop the stepped polychrome ashlar platform climbed by processional ramps; lower rubble fill is solid' });

  add({ key: 'gu_apu_shrine', name: 'High-puna Apu and Double Dark wayside shrine', wealth: CIVIC, types: ['religious'], lot: [12, 11],
    bodies: [{ id: 'shrine', poly: rect(7.6, 6.8), y: 0.35, wall: 0.4, roof: 'gable', pitch: 0.68,
      levels: [{ h: 3.6 }], doors: [{ at: [0, 3.4], w: 1.4 }],
      program: ['gu_huaca_shrine'] }] });

  add({ key: 'gu_knot_runner_tambo', name: 'Nutarana knot-runner relay tambo', wealth: CIVIC, types: ['infrastructure', 'civic'], lot: [16, 12],
    bodies: [{ id: 'tambo', poly: rect(12.2, 7.2), y: 0.25, wall: 0.38, roof: 'gable', pitch: 0.64,
      levels: [{ h: 3.2 }], doors: [{ at: [-2.8, 3.6], w: 1.2 }, { at: [2.8, 3.6], w: 1.2 }],
      program: ['dormitory', 'gu_storehouse', 'study'] }],
    note: 'mountain road post where Nutarana khipu runners hand over dyed syllable cord pouches and rest on pelt platforms' });

  add({ key: 'gu_izani_tollhouse', name: 'Talia-style lime-washed Izani road tollhouse', wealth: CIVIC, types: ['civic', 'market/shop'], lot: [15, 12],
    bodies: [{ id: 'tollhouse', poly: rect(11.4, 7.6), y: 0.3, wall: 0.4, roof: 'gable', pitch: 0.52,
      levels: [{ h: 3.4 }], doors: [{ at: [0, 3.8], w: 1.5 }],
      program: ['antechamber', 'study', 'gu_storehouse'] }],
    note: 'tribute tally post at Qoripata and Guari recording wormwick, cochineal cloaks and sulfur up, and salt down' });

  /* ---------------- CRAFTS, SMELTERS & TRADE STORES */
  add({ key: 'gu_silver_smelter', name: 'Qoripata huayra blowpipe silver smelter and smithy', wealth: MID, types: ['industry'], lot: [16, 13],
    bodies: [{ id: 'smelter', poly: rect(11.8, 8.2), y: 0.2, wall: 0.38, roof: 'gable', pitch: 0.62,
      levels: [{ h: 3.6 }], doors: [{ at: [-2.6, 4.1], w: 1.6 }, { at: [2.6, 4.1], w: 1.6 }],
      program: ['gu_smelter', 'smithy'] }],
    note: 'wind-fed huayra silver braziers and crystalline anvil-stones hammering the Apu\'s sweat into regalia plaques' });

  add({ key: 'gu_weaver_dye_house', name: 'Guari backstrap-weaving and cochineal dye house', wealth: MID, types: ['industry', 'market/shop'], lot: [15, 12],
    bodies: [{ id: 'weavery', poly: rect(11.2, 7.6), y: 0.2, wall: 0.36, roof: 'gable', pitch: 0.64,
      levels: [{ h: 3.2 }], doors: [{ at: [0, 3.8], w: 1.3 }],
      program: ['gu_weaver_shop', 'shop'] }] });

  add({ key: 'gu_gourd_kaolin_workshop', name: 'Pyrographed gourd and royal white-kaolin workshop', wealth: MID, types: ['industry'], lot: [14, 11],
    bodies: [{ id: 'workshop', poly: rect(10.4, 7.0), y: 0.2, wall: 0.36, roof: 'gable', pitch: 0.64,
      levels: [{ h: 3.2 }], doors: [{ at: [0, 3.5], w: 1.25 }],
      program: ['gu_gourd_shop', 'gu_storehouse'] }] });

  add({ key: 'gu_lime_kiln_shed', name: 'Carbonate lime-slaking and mural pigment shed', wealth: POOR, types: ['industry'], lot: [13, 10],
    bodies: [{ id: 'lime_shed', poly: rect(9.2, 6.4), y: 0.15, wall: 0.34, roof: 'gable', pitch: 0.6,
      levels: [{ h: 3.1 }], doors: [{ at: [0, 3.2], w: 1.4 }],
      program: ['gu_lime_works'] }] });

  add({ key: 'gu_honey_chuno_storehouse', name: 'Sealed stone tower-honey and chuno qollqa storehouse', wealth: MID, types: ['industry', 'market/shop'], lot: [16, 11],
    bodies: [{ id: 'qollqa', poly: rect(12.4, 6.8), y: 0.35, wall: 0.4, roof: 'gable', pitch: 0.66, windows: false,
      levels: [{ h: 3.2 }], doors: [{ at: [-3.0, 3.4], w: 1.2 }, { at: [3.0, 3.4], w: 1.2 }],
      program: ['gu_storehouse', 'store'] }] });

  add({ key: 'gu_chakipunku_salt_hall', name: 'Chakipunku autumn salt-fair barter hall', wealth: MID, types: ['market/shop'], lot: [20, 13],
    bodies: [{ id: 'fair_hall', poly: rect(15.6, 8.6), y: 0.25, wall: 0.38, roof: 'gable', pitch: 0.6,
      levels: [{ h: 3.6 }], doors: [{ at: [-3.8, 4.3], w: 1.7 }, { at: [3.8, 4.3], w: 1.7 }],
      program: ['shop', 'gu_storehouse', 'hall'] }] });

  skip('gu_llama_corral', 'Sunken drystone puna llama corral', ['farm'], 'open-sky sunken stone enclosure for pack and offering llamas');
  skip('gu_chuno_terrace', 'Open frost-puna chuno freeze-drying platform', ['farm'], 'unroofed night-frost stone terrace');
  skip('gu_apacheta_pass_shrine', 'Open mountain-pass apacheta cairn', ['religious'], 'unroofed trailside stone cairn on the road to the Apu\'s Pasture');

  /* Normalized [key, u, v, quarter_turns] interior layouts for Godot-native Guari settlement builders */
  IX.GUARI_HOUSE_LAYOUTS = {
    gu_house_poor: [
      ['guari_common_sleeping_platform', -0.58, -0.42, 0],
      ['guari_common_wall_niche', 0.0, -0.86, 0],
      ['guari_common_water_jar', 0.68, 0.46, 3],
      ['guari_common_stone_mortar', 0.56, -0.18, 3],
      ['guari_work_chuno_mat', -0.56, 0.44, 1]
    ],
    gu_house_mid: [
      ['guari_common_sleeping_platform', -0.62, -0.46, 0],
      ['guari_common_wall_niche', 0.0, -0.88, 0],
      ['guari_work_weaving_corner', 0.62, -0.42, 3],
      ['guari_common_stone_mortar', -0.56, 0.38, 1],
      ['guari_common_water_jar', 0.70, 0.52, 3],
      ['guari_trade_honey_jar_rack', 0.0, 0.78, 2]
    ],
    gu_four_benches_hall: [
      ['guari_court_bench_throne', 0.0, -0.76, 0],
      ['guari_court_lineage_bench', -0.68, -0.18, 1],
      ['guari_court_lineage_bench', 0.68, -0.18, 3],
      ['guari_court_lineage_bench', -0.68, 0.42, 1],
      ['guari_court_lineage_bench', 0.68, 0.42, 3],
      ['guari_sacred_goblet_stand', 0.0, -0.22, 0],
      ['guari_common_wall_niche', -0.54, -0.88, 0],
      ['guari_common_wall_niche', 0.54, -0.88, 0]
    ],
    gu_huaca_platform: [
      ['guari_sacred_offering_altar', 0.0, -0.62, 0],
      ['guari_sacred_goblet_stand', -0.44, -0.08, 0],
      ['guari_sacred_apu_cairn', 0.48, -0.08, 0],
      ['guari_court_lineage_bench', -0.66, 0.46, 1],
      ['guari_court_lineage_bench', 0.66, 0.46, 3]
    ]
  };

  IX.sets.add({ set: 'guari', title: 'Guari: Principality of Tiguantin (kits/guari)', culture: 'guari', items: L });
})(typeof KratorInteriors === 'undefined' ? null : KratorInteriors);
