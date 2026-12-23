/* ==================== core/camp 53 (opt-in): the Glass-Eaters (BF-06), their sub-camp row and their HQ (plain data, [G data]) ==================== */
/* kits/yuni/PLAN-GLASS-EATERS.md G4; core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md BF-06. OPT-IN: sits in core/camp/outlaws/ (as
   core/camp/fellgang/) so no page changes bytes unless its build lists this file after 10-camp-cultures.js, 50-camp-outlaw.js
   and 52-camp-outlaw-hq.js. Registers at load:
     KCAMP.CULTURES.glass_eaters   a sub-camp of 12 to 30 (a raid camp by the Yuni-Stalker Gate road, a still-cart halt on the
                                   Locus road): Cracked Davo's lieutenant's tent, sleeping tents and lean-tos, the loot cache, a
                                   still cart (they boil naphtha on the road), the mount line, and a tribute cairn; every key
                                   pending with a box, drawn by kits/yuni 59k (KCAMP.glassEaters.PIECES: key -> def, the def's
                                   footprint the box). For KCAMP.outlawCamp (lookouts, a hidden site)
     KCAMP.glassEaters.hq(o)       KCAMP.outlawHQ with the band's programme: faction BF-06, prefix ge_, a canyon by default (the
                                   slot at the Stalker Gate), the fills (the yu_ge_* pieces and Davo's tower, kits/yuni 59k),
                                   the kit's slots (the kiln yard, the sulfur shed: fire and fumes kept from the beds), their
                                   goods (naphtha, kerosene, sulfur) and the magazine's containers, so the store rule checks
                                   what it holds (godot/krator/CARGO.md)
     KCAMP.glassEaters.PIECES, FILLS, KIT, GOODS, CONTAINERS, containers(rec)
   Numbers marked (guess) are first guesses, to be measured when the HQ is drawn on its ground. */
(function () {
  'use strict';
  if (typeof KCAMP === 'undefined' || !KCAMP.CULTURES) throw new Error('core/camp/outlaws/53: load core/camp 10 first');

  KCAMP.CULTURES.glass_eaters = {
    kind: function (k) {
      if (k === 'ge_tent_chief') return 'chief';
      if (k === 'ge_tent' || k === 'ge_leanto') return 'sleep';
      if (k === 'ge_cache') return 'council';
      if (k === 'ge_still_cart') return 'trade';
      if (k === 'ge_mount_line') return 'pen';
      if (k === 'ge_tribute') return 'trade';
      return null;
    },
    households: {ge_tent_chief: 1},
    household: [1, 2], chiefHousehold: [2, 3], sleepers: [2, 3],
    work: {ge_cache: {role: 'quartermaster', n: 1}, ge_still_cart: {role: 'smith', n: 2}, ge_mount_line: {role: 'horseboy', n: 1}},
    elderShare: 0.02, mountsPer: 0.5, wind: [0.7071, 0.7071], formation: 'ring',
    band: [12, 30], idle: [['raider', 0.8], ['scout', 0.2]],
    program: {tents: [{key: 'ge_tent_chief', n: 1}, {key: 'ge_tent', n: 4}, {key: 'ge_leanto', n: 6}, {key: 'ge_cache', n: 1}, {key: 'ge_still_cart', n: 1}, {key: 'ge_tribute', n: 1}],
              pens: [{key: 'ge_mount_line', n: 1}]},
    pending: {
      ge_tent_chief: {w: 5, d: 4.5, h: 2.8, what: 'the lieutenant\'s tent, smoked-glass lamp on its pole'},
      ge_tent: {w: 3.5, d: 3, h: 2.2, what: 'a sleeping tent'},
      ge_leanto: {w: 3.2, d: 2.4, h: 1.8, what: 'a lean-to over bedrolls'},
      ge_cache: {w: 3, d: 3, h: 1.6, what: 'the loot cache under hides'},
      ge_still_cart: {w: 2.4, d: 4.5, h: 2.6, what: 'a still cart: a copper pot on a firebox, jars racked behind'},
      ge_tribute: {w: 2, d: 2, h: 2.4, what: 'a cairn and a cracked retort on a pole: the road\'s toll mark'},
      ge_mount_line: {w: 12, d: 6, h: 1.6, what: 'a picket line for the mounts'}
    }
  };

  /* the drawn pieces for the row's keys (kits/yuni 59k, the frontier page): each def's footprint is the key's pending box */
  var PIECES = {ge_tent_chief: 'yu_ge_camp_chief', ge_tent: 'yu_ge_camp_tent', ge_leanto: 'yu_ge_camp_leanto', ge_cache: 'yu_ge_camp_cache',
                ge_still_cart: 'yu_ge_camp_still', ge_tribute: 'yu_ge_camp_cairn', ge_mount_line: 'yu_ge_camp_mounts'};

  /* ---- the HQ */
  /* the required slots' fills: the kit's pieces (kits/yuni 59k), the boss in Davo's own tower (yu_ge_rich, its tower cell t0) */
  var FILLS = {
    boss: {fill: 'room', house: 'yu_ge_rich', room: 't0'},
    vault: {fill: 'piece', key: 'yu_ge_vault'},
    store: {fill: 'piece', key: 'yu_ge_magazine'},
    cages: {fill: 'piece', key: 'yu_ge_cages'},
    fence: {fill: 'piece', key: 'yu_ge_booth'},
    forge: {fill: 'piece', key: 'yu_ge_retort'},
    beds: {fill: 'piece', key: 'yu_ge_poor'},          /* the raiders' and apprentices' houses (yu_ge_poor, yu_ge_middle), as many as the beds need */
    mounts: {fill: 'piece', key: 'ge_mount_line'},
    lookouts: {fill: 'piece', key: 'ge_lookout'},
    gate: {fill: 'piece', key: 'yu_ge_gatewall'},
    tribute: {fill: 'piece', key: 'yu_ge_tribute'}
  };
  /* the kit's own slots: the kiln yard (fire), the sulfur shed (fumes; the works 40 m downwind of the beds, plan section 6, guess) */
  var KIT = [
    {kind: 'ge_kiln', need: {area: 70}, hazard: {kind: 'fire', gap: 25}, fill: {fill: 'piece', key: 'yu_ge_kiln'}},
    {kind: 'ge_sulfur', need: {area: 32}, hazard: {kind: 'fumes', gap: 40}, fill: {fill: 'piece', key: 'yu_ge_sulfur'}}
  ];
  /* the retort row keeps the magazine 25 m off (plan section 6, guess) */
  var HAZARDS = {forge: {kind: 'fire', gap: 25}};
  /* the store's own goods, kg (guess): a season's cut for the carts, and the sulfur for the retorts */
  var GOODS = {naphtha: 2000, kerosene: 400, sulfur: 1500};
  /* what the magazine holds, every container drawn inside the yu_ge_magazine piece (kits/yuni 59i GEMOD.MAGAZINE, whose list
     this must equal: kits/yuni/tests/test-glasseater.js checks it): clay jars of 0.09 m3 on straw for the fuels (a jar 0.6 m
     by 0.44 m), sulfur in hide sacks, the water in a cistern cut beside it, grain in sacks (guess) */
  var CONTAINERS = [
    {good: 'naphtha', cap_kg: 80, cap_m3: 0.08, n: 40},
    {good: 'kerosene', cap_kg: 80, cap_m3: 0.08, n: 8},
    {good: 'sulfur', cap_kg: 50, cap_m3: 0.05, n: 32},
    {good: 'water', cap_kg: 25000, cap_m3: 25, n: 1},
    {good: 'grain', cap_kg: 50, cap_m3: 0.07, n: 30}
  ];
  /* the containers by slot id, for KCAMP.outlawHQ's store rule (o.containers) */
  var containers = function (id) { var C = {}; C[id + ':store'] = CONTAINERS; return C; };

  var SIM_TEMPLATE = {campRow: 'glass_eaters', hq: 'KCAMP.glassEaters.hq', furnitureCulture: 'outlaw', roomCulture: 'outlaw-bf06'};

  var hq = function (o) {
    o = o || {};
    var id = o.id == null ? 'ge-hq' : o.id;
    var site = Object.assign({form: 'canyon', x: 0, z: 0, axis: [0, 1], length: 150, width: 40, wind: [0, -1]}, o.site || {});
    var p = Object.assign({faction: 'BF-06', prefix: 'ge_', culture: 'outlaw', roomCulture: 'outlaw-bf06', stage: 'established',
                           fills: FILLS, kit: KIT, hazards: HAZARDS, goods: GOODS, containers: containers(id)}, o, {id: id, site: site});
    return KCAMP.outlawHQ(p);
  };

  if (typeof SIM !== 'undefined' && SIM.OUTLAW_TEMPLATES && SIM.OUTLAW_TEMPLATES['BF-06']) {
    Object.assign(SIM.OUTLAW_TEMPLATES['BF-06'], SIM_TEMPLATE);
  }

  KCAMP.glassEaters = {hq: hq, PIECES: PIECES, FILLS: FILLS, KIT: KIT, HAZARDS: HAZARDS, GOODS: GOODS, CONTAINERS: CONTAINERS,
                       containers: containers, SIM_TEMPLATE: SIM_TEMPLATE, culture: 'outlaw', roomCulture: 'outlaw-bf06'};
})();
