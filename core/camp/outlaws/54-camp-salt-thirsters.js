/* ==================== core/camp 54 (opt-in): the Salt-Thirsters (BF-05), their sub-camp rows and their HQ (plain data, [G data]) ==================== */
/* kits/salt-thirsters/PLAN.md S4; core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md BF-05; the contract core/camp/PLAN-OUTLAW-HQ.md.
   OPT-IN: sits in core/camp/outlaws/ (as 53, the Glass-Eaters) so no page changes bytes unless its build lists this file after
   10-camp-cultures.js, 20-camp-census.js, 30-camp-pitch.js, 50-camp-outlaw.js and 52-camp-outlaw-hq.js. Registers at load:
     KCAMP.CULTURES.saltthirster_solta   the debtors' sub-camp in the broken ground by the Solta works: kershef and salt-sack
                                         huts, lean-tos, water jars under a shade, the salt store, a donkey line, the drop cairn
     KCAMP.CULTURES.saltthirster_road    a highway sub-camp (Talia-Mantis-Verge; the default row for a bud): cart shacks, patched
                                         tents, lean-tos, a wagon-wreck barricade, water jars, a camel line, the drop cairn
     KCAMP.saltThirsters.CULVERT         the HQ's shell as plain data: the Ancient triple-barrel culvert (three barrels 5 m by 4 m,
                                         120 m long, its axis along x, the wash running west), its two roof breaks, its mouths,
                                         and its chambers (where each slot stands, as the kit's plan draws it)
     KCAMP.saltThirsters.bays(rec)       the chambers as o.shell bays for KCAMP.outlawHQ, each allotted exactly what its slot needs
                                         (quarters, stores, court, forge, cages, gate), so the smallest-fit assignment puts every
                                         slot in the chamber built for it; the mounts, the fence and the tribute go outside the
                                         west mouth
     KCAMP.saltThirsters.hq(o)           KCAMP.outlawHQ with the band's programme in the culvert: faction BF-05, prefix sth_,
                                         site.form 'shell', the store sized for a dry season (water and grain for 120 days, the
                                         stolen salt), the store's containers (the cistern, grain jars, salt sacks), the fills
                                         (kits/salt-thirsters STHFIX pieces and Dry-Tongue's bay). Two passes: the census is
                                         drawn once, then the chambers are allotted from its needs
     KCAMP.saltThirsters.sub(o)          a sub-camp on flat ground (a sheet): its census and KCAMP.pitch, for a kit to draw;
                                         on the map a host calls KCAMP.outlawCamp with the row and the road
   Numbers marked (guess) are first guesses, to be measured when the HQ is drawn on its ground. */
(function () {
  'use strict';
  if (typeof KCAMP === 'undefined' || !KCAMP.CULTURES || !KCAMP.outlawHQ) throw new Error('core/camp/outlaws/54: load core/camp 10, 20, 30, 50 and 52 first');

  var KIND = function (k) {
    if (k === 'sth_tent_chief') return 'chief';
    if (k === 'sth_shack' || k === 'sth_leanto' || k === 'sth_hut') return 'sleep';
    if (k === 'sth_store') return 'council';
    if (k === 'sth_jars' || k === 'sth_barricade' || k === 'sth_tribute') return 'trade';
    if (k === 'sth_mount_line') return 'pen';
    return null;
  };
  var row = function (o) {
    return Object.assign({
      kind: KIND, households: {sth_tent_chief: 1}, household: [1, 3], chiefHousehold: [2, 4], sleepers: [2, 4],
      work: {sth_store: {role: 'quartermaster', n: 1}, sth_jars: {role: 'water-carrier', n: 1}, sth_mount_line: {role: 'horseboy', n: 1}},
      elderShare: 0.04, mountsPer: 0.3, wind: [1, 0], formation: 'ring', band: [12, 30], idle: [['raider', 0.75], ['scout', 0.25]]
    }, o);
  };
  /* the debtors at Solta (PLAN.md section 7): a lieutenant's sackhut, the debtors' huts and lean-tos, the stolen salt */
  KCAMP.CULTURES.saltthirster_solta = row({
    program: {tents: [{key: 'sth_tent_chief', n: 1}, {key: 'sth_hut', n: 4}, {key: 'sth_leanto', n: 4}, {key: 'sth_store', n: 1},
                      {key: 'sth_jars', n: 1}, {key: 'sth_tribute', n: 1}],
              pens: [{key: 'sth_mount_line', n: 1}]},
    pending: {
      sth_tent_chief: {w: 6.4, d: 4.6, h: 2.6, what: 'the lieutenant\'s two-cell sackhut'},
      sth_hut: {w: 3.8, d: 4.4, h: 2.6, what: 'a kershef and salt-sack hut'},
      sth_leanto: {w: 4.4, d: 4.0, h: 2.5, what: 'a lean-to of poles and fronds'},
      sth_store: {w: 3.6, d: 3.0, h: 1.6, what: 'the stolen salt on slab pallets under sacking'},
      sth_jars: {w: 3.4, d: 2.6, h: 2.2, what: 'water jars under a sack shade'},
      sth_tribute: {w: 2.2, d: 2.2, h: 2.6, what: 'the drop cairn and its cracked waterskin'},
      sth_mount_line: {w: 12, d: 5, h: 1.6, what: 'a picket line for the donkeys'}
    }
  });
  /* a highway camp (Talia-Mantis-Verge): the lieutenant's patched tent, cart shacks, lean-tos, the wagon-wreck barricade */
  KCAMP.CULTURES.saltthirster_road = row({
    program: {tents: [{key: 'sth_tent_chief', n: 1}, {key: 'sth_shack', n: 3}, {key: 'sth_leanto', n: 4}, {key: 'sth_store', n: 1},
                      {key: 'sth_jars', n: 1}, {key: 'sth_barricade', n: 1}, {key: 'sth_tribute', n: 1}],
              pens: [{key: 'sth_mount_line', n: 1}]},
    pending: {
      sth_tent_chief: {w: 7.6, d: 6.4, h: 3.4, what: 'the lieutenant\'s patched caravan tent on a low wall'},
      sth_shack: {w: 6.0, d: 4.4, h: 2.6, what: 'a cart shack under a wagon box'},
      sth_leanto: {w: 4.4, d: 4.0, h: 2.5, what: 'a lean-to of poles and canvas'},
      sth_store: {w: 3.6, d: 3.0, h: 1.6, what: 'the take: grain jars and salt sacks under sacking'},
      sth_jars: {w: 3.4, d: 2.6, h: 2.2, what: 'water jars under a sack shade'},
      sth_barricade: {w: 9, d: 3.4, h: 2.2, what: 'a barricade of wrecked wagons across the way in'},
      sth_tribute: {w: 2.2, d: 2.2, h: 2.6, what: 'the drop cairn and its cracked waterskin'},
      sth_mount_line: {w: 12, d: 5, h: 1.6, what: 'a picket line for the camels and donkeys'}
    }
  });

  /* ---- the culvert: the HQ's shell (kits/salt-thirsters/PLAN.md section 2). x along the barrels (the wash runs to -x), z across:
     barrels north (z -5.6), middle (0), south (+5.6); inner 5 m wide, 4 m high, walls 0.6 m. A chamber is [barrel, x0, x1]. */
  var B = {w: 5, h: 4, wall: 0.6, L: 120};
  var Z = {north: -(B.w + B.wall), middle: 0, south: B.w + B.wall};
  var CULVERT = {
    barrel: B, z: Z, x0: -B.L / 2, x1: B.L / 2,
    breaks: [{id: 'east-break', barrel: 'middle', x0: -37, x1: -27}, {id: 'west-break', barrel: 'south', x0: 43, x1: 55}],
    /* the breaks are named for the court's and the forge's ends of the camp; the court's break lies west of centre */
    dam: {barrel: 'north', x: -58, depth: 2, x1: -28},                    /* the cistern: the north barrel dammed at its west end */
    breaches: [{id: 'sluice', between: ['north', 'middle'], x: -32, w: 1.2, h: 2, door: 'grille'},   /* the cistern's one way in, by the court */
               {id: 'n-m', between: ['north', 'middle'], x: 12, w: 1.1, h: 1.9, door: 'hide'},
               {id: 'm-s', between: ['middle', 'south'], x: 8, w: 1.1, h: 1.9, door: 'hide'}],
    mouths: {west: {middle: 'door', north: 'dam', south: 'wall'}, east: {middle: 'gate', north: 'wall', south: 'door'}},
    chambers: {
      stores:   {slots: ['store'], at: [-30, Z.north], parts: [['north', -58, -2]]},
      court:    {slots: ['boss', 'vault'], at: [-31, Z.middle], parts: [['middle', -40, -22]]},
      forge:    {slots: ['forge'], at: [50, Z.south], parts: [['south', 44, 56]]},
      cages:    {slots: ['cages'], at: [-14, Z.south], parts: [['south', -22, -6]]},
      quarters: {slots: ['beds'], at: [5, Z.middle], parts: [['north', 0, 58], ['middle', -58, -42], ['middle', -20, 58], ['south', -58, -24], ['south', -4, 40]]},
      gate:     {slots: ['gate'], at: [B.L / 2, Z.middle], parts: [['middle', 56, 60]]}
    },
    /* a bay house partitions this much of a barrel's width; the rest is the passage */
    bayDepth: 3.5
  };
  /* a chamber's floor (m2): the barrels' width less the passage for the quarters, whole for the rest */
  var floorOf = function (c, name) {
    return c.parts.reduce(function (s, p) { return s + (p[2] - p[1]) * (name === 'quarters' ? CULVERT.bayDepth : B.w); }, 0);
  };
  Object.keys(CULVERT.chambers).forEach(function (k) { CULVERT.chambers[k].floor = floorOf(CULVERT.chambers[k], k); });

  /* the chambers as bays, each allotted exactly what its slots need (a first pass's needs) */
  var bays = function (rec) {
    var need = {}; rec.slots.forEach(function (s) { need[s.kind] = s.need.area; });
    return Object.keys(CULVERT.chambers).map(function (k) {
      var c = CULVERT.chambers[k], area = c.slots.reduce(function (s, q) { return s + (need[q] || 0); }, 0);
      return {id: k, area: area, h: B.h, openings: 1, at: {x: c.at[0], z: c.at[1]}, floor: c.floor};
    });
  };

  /* the HQ's fills: the kit's pieces (kits/salt-thirsters STHFIX, 88q), Dry-Tongue's household in his court's bay house */
  var FILLS = {
    boss: {fill: 'piece', key: 'sthf-court'},
    vault: {fill: 'piece', key: 'sthf-vault'},
    store: {fill: 'piece', key: 'sthf-stores'},
    cages: {fill: 'piece', key: 'sthf-cages'},
    fence: {fill: 'piece', key: 'sthf-market'},
    forge: {fill: 'piece', key: 'sthf-forge'},
    beds: {fill: 'piece', key: 'sth-culvert-raider'},     /* STHMOD bay houses along the quarters, as many as the beds need */
    mounts: {fill: 'piece', key: 'sthf-pen'},
    lookouts: {fill: 'piece', key: 'sthf-hide'},
    gate: {fill: 'piece', key: 'sthf-gate'},
    tribute: {fill: 'piece', key: 'sthf-cairn'}
  };
  var STORE_DAYS = 120;                                  /* water and grain for the dry months (guess) */
  var GOODS = {salt: 3000};                              /* the stolen Train salt (guess) */
  /* the store's containers (the sthf-stores piece and the culvert's cistern): the cistern behind the dam, 30 m of the north
     barrel 2 m deep; grain in jars of 0.07 m3; salt in the Train's 50 kg sacks */
  var cisternM3 = (CULVERT.dam.x1 - CULVERT.dam.x) * B.w * CULVERT.dam.depth;
  var CONTAINERS = [
    {good: 'water', cap_kg: cisternM3 * 1000, cap_m3: cisternM3, n: 1},
    {good: 'grain', cap_kg: 50, cap_m3: 0.07, n: 360},
    {good: 'salt', cap_kg: 50, cap_m3: 0.045, n: 80}
  ];
  var containers = function (id) { var C = {}; C[id + ':store'] = CONTAINERS; return C; };

  var hq = function (o) {
    o = o || {};
    var id = o.id == null ? 'sth-hq' : o.id;
    var site = Object.assign({form: 'shell', x: CULVERT.x0 - 12, z: 0, wind: [1, 0]}, o.site || {});
    var p = Object.assign({faction: 'BF-05', prefix: 'sth_', stage: 'established', fills: FILLS, goods: GOODS, storeDays: STORE_DAYS,
                           mountsPer: 0.3, containers: containers(id)}, o, {id: id, site: site});
    var first = KCAMP.outlawHQ(Object.assign({}, p, {site: Object.assign({}, site, {form: 'open'})}));
    p.census = {total: first.census.total, roles: first.census.roles};
    p.shell = bays(first);
    var rec = KCAMP.outlawHQ(p);
    rec.culvert = CULVERT;
    rec.bays = p.shell;
    return rec;
  };

  /* a sub-camp laid on flat ground (a kit's sheet): the row's census and its pitch, every key pending with its box unless the
     kit's dims answer */
  var sub = function (o) {
    o = o || {};
    var culture = o.culture || 'saltthirster_road', C = KCAMP.CULTURES[culture];
    var census = KCAMP.census({id: o.id, world: o.world, culture: culture, program: C.program});
    var camp = KCAMP.pitch({id: o.id, world: o.world, culture: culture, program: {tents: C.program.tents, pens: C.program.pens || []},
                            site: {x: o.x || 0, z: o.z || 0}, dims: KCAMP.dimsOf(culture, o.dims), ground: {ok: function () { return true; }},
                            way: o.way || [0, 1]});
    var empty = {}; (census.empty || []).forEach(function (q) { empty[q] = true; });
    camp.records = camp.records.filter(function (r) { return !empty[r.id]; });
    return {id: o.id, culture: culture, census: census, camp: camp};
  };

  KCAMP.saltThirsters = {hq: hq, sub: sub, bays: bays, CULVERT: CULVERT, FILLS: FILLS, GOODS: GOODS, CONTAINERS: CONTAINERS,
                         STORE_DAYS: STORE_DAYS, containers: containers};
})();
