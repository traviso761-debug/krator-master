/* ==================== core/camp 59a (opt-in): BF-16 the Fourth Dynasty, their HQ in Torque's citadel (plain data, [G data]) ==================== */
/* core/camp/outlaws/PLAN-DAM-BASIN-EXILES.md section 2 (X0); core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md BF-16; LORE.md 6.19.
   OPT-IN: it sits in core/camp/outlaws/ so no page changes bytes unless its build lists this file after 10-camp-cultures.js,
   20-camp-census.js, 30-camp-pitch.js, 50-camp-outlaw.js and 52-camp-outlaw-hq.js. The Fourth Dynasty (they say "the Court of
   Torque"): Aurel Stele, a True Heir struck from the Heirs' roll for a human marriage, his household and the people the
   register lost, holding the first dynasty's citadel at Torque and robbing the White Pass trade by paper. Registers at load:
     KCAMP.CULTURES.fourth_dynasty_road   a road post of 10 to 24 on a White Pass or bed-road leg: the post captain's tent,
                                          sleeping tents, a toll table under an awning, a horse line. The keys are the kit's
                                          (kits/eternian/extra 88z, fdy_), boxed here at the kit's sizes
     KCAMP.fourthDynasty.CITADEL          the HQ's shell as plain data: the citadel's rooms (each a bay, at its place on the
                                          citadel's plan, x across the gate axis, z from the gate inward), what each holds
     KCAMP.fourthDynasty.bays(rec)        the rooms as o.shell bays for KCAMP.outlawHQ, each allotted what its slots need
     KCAMP.fourthDynasty.hq(o)            KCAMP.outlawHQ with the band's programme: faction BF-16, prefix fdy_, shell form,
                                          the band's own stages (end state 'enrolled': the Heir restored and the band made
                                          Torque's garrison), the chancery and the gift cairn as kit slots, paper and ink in
                                          the store, every good in its drawn containers. Two passes: the census is drawn
                                          first, then the rooms are allotted on it
     KCAMP.fourthDynasty.sub(o)           a road post pitched on flat ground (a kit's sheet)
     KCAMP.fourthDynasty.tithe(caravan, season, register) -> {take, coin, receipt, paid?}: the Tithe of Torque, a tenth in
                                          coin, and the receipt that enters it in the register; a caravan that has paid this
                                          season is waved through (paid: its first receipt) and pays nothing
     KCAMP.fourthDynasty.pass(caravanId, season) -> the Pass of the Court a caravan buys: a stable id
     KCAMP.fourthDynasty.honours(pass, caravanId, season) -> true when a road post lets that caravan by
     KCAMP.fourthDynasty.FILLS, KIT, STAGES, GOODS, DENSITY, CONTAINERS, SITE
   Numbers marked (guess) are first guesses, to be measured when the HQ is drawn on its ground. */
(function () {
  'use strict';
  if (typeof KCAMP === 'undefined' || !KCAMP.CULTURES || !KCAMP.outlawHQ || typeof KCAMP.pitch !== 'function') {
    throw new Error('core/camp/outlaws/59a: load core/camp 10, 20, 30, 50-camp-outlaw and 52 first');
  }

  KCAMP.CULTURES.fourth_dynasty_road = {
    kind: function (k) {
      if (k === 'fdy_post_tent') return 'chief';
      if (k === 'fdy_bell_tent') return 'sleep';
      if (k === 'fdy_toll_table') return 'council';        /* the toll table, under its awning by the captain's tent */
      if (k === 'fdy_horse_line') return 'pen';
      return null;
    },
    households: {'fdy_post_tent': 1},
    household: [1, 2], chiefHousehold: [1, 2], sleepers: [3, 5],
    work: {'fdy_toll_table': {role: 'clerk', n: 1}, 'fdy_horse_line': {role: 'groom', n: 1}},
    elderShare: 0, mountsPer: 0.6, wind: [0, 1], formation: 'ring',
    band: [10, 24], idle: [['raider', 0.75], ['scout', 0.25]],
    program: {tents: [{key: 'fdy_post_tent', n: 1}, {key: 'fdy_bell_tent', n: 5}, {key: 'fdy_toll_table', n: 1}],
              pens: [{key: 'fdy_horse_line', n: 1}]},
    pending: {
      'fdy_post_tent': {w: 6, d: 5, h: 3.4, what: 'the post captain\'s wall tent, pale canvas, the Court\'s gold face on its pole'},
      'fdy_bell_tent': {w: 4.4, d: 4.4, h: 3.0, what: 'an army bell tent from the Yeti wall, four or five sleepers'},
      'fdy_toll_table': {w: 4, d: 3, h: 2.6, what: 'the toll table: a folding desk, a seal box and a strongbox under an awning'},
      'fdy_horse_line': {w: 14, d: 5, h: 1.6, what: 'a picket rope for eight horses between two posts'}
    }
  };

  /* ---- the band's stages: their own end state 'enrolled' (PLAN-DAM-BASIN-EXILES.md 2: the Heir's name written back on the
     roll, the band made the State's garrison at Torque); established is 80 to 100 (the plan's 90) */
  var STAGES = {foothold: [50, 70], established: [80, 100], surge: [110, 140], enrolled: [80, 100], shattered: [0, 0]};

  /* ---- the citadel: the first dynasty's keep at Torque, pale brick round an Ancient relic (LORE.md 6.19, "the ministries
     build new in pale brick round Ancient parts"). Its plan (guess, to be fitted to the knoll): a square court 44 m a side,
     the gate tower on the south face (z = 0), the hall of audience on the north range across the court, the sealed Ancient
     room behind the hall (the relic the keep was built round), ranges east and west, the granary and the cells by the gate.
     at = the room's centre (m); each room lists the slots it holds. The tollhouse at the caravan stop below the gate and the
     fence's stall beside it are laid outside (tribute and fence never go in a bay) */
  var CITADEL = {
    court: {w: 44, d: 44},
    rooms: {
      gatetower: {at: [0, 4], slots: ['gate'], h: 12},
      hall: {at: [0, 40], slots: ['boss'], h: 9},
      sealed: {at: [0, 50], slots: ['vault'], h: 4.2, ancient: true},
      chancery: {at: [-14, 40], slots: ['fdy_chancery'], h: 6},
      granary: {at: [16, 8], slots: ['store'], h: 6},
      cells: {at: [-16, 8], slots: ['cages'], h: 3.2},
      westrange: {at: [-20, 24], slots: ['beds'], h: 7, share: 0.5},
      eastrange: {at: [20, 24], slots: ['beds'], h: 7, share: 0.5}
    }
  };
  /* the rooms as bays, each allotted what its slots need (a first pass's needs); the ranges split the beds between them, and
     a range is cut into two bays when the beds outgrow one room (layShell puts a slot into one bay whole) */
  /* layShell puts each slot, biggest first (ties by id), into the smallest bay that holds it, ties by the bay's id: two slots
     of the same need would swap rooms. Each slot's room gets a slack of a thousandth of a square metre by its place in that
     order, so the earlier slot's room is the smaller and every slot lands in its own room */
  var rankOf = function (rec) {
    var R = {};
    rec.slots.filter(function (s) { return s.kind !== 'lookouts' && s.kind !== 'fence' && s.kind !== 'tribute'; })
      .sort(function (a, b) { return (b.required - a.required) || (b.need.area - a.need.area) || (a.id < b.id ? -1 : 1); })
      .forEach(function (s, i) { R[s.kind] = (i + 1) * 0.001; });
    return R;
  };
  var bays = function (rec) {
    var need = {}, R = rankOf(rec); rec.slots.forEach(function (s) { need[s.kind] = s.need.area + (R[s.kind] || 0); });
    var out = [];
    Object.keys(CITADEL.rooms).forEach(function (k) {
      var r = CITADEL.rooms[k];
      var area = r.slots.reduce(function (s, q) { return s + (need[q] || 0); }, 0);
      if (r.share != null) return;
      out.push({id: k, area: area, h: r.h, openings: 1, at: {x: r.at[0], z: r.at[1]}, ancient: !!r.ancient});
    });
    /* the beds: one bay holding them all, standing for both ranges (the drawer splits it on the plan's two ranges) */
    var ranges = Object.keys(CITADEL.rooms).filter(function (k) { return CITADEL.rooms[k].share != null; });
    out.push({id: 'ranges', area: need.beds || 0, h: CITADEL.rooms[ranges[0]].h, openings: ranges.length, at: {x: 0, z: 24}, rooms: ranges});
    return out;
  };

  /* the rooms' floors, at least (o.areas): each room is at least this big whatever the census needs, and no two are the same
     size, so layShell (the smallest bay that holds a slot) can never put two slots in each other's rooms */
  var AREAS = {boss: 64, vault: 18, store: 40, cages: 30, gate: 10};
  var FILLS = {
    boss: {fill: 'piece', key: 'fdy_audience_hall'},
    vault: {fill: 'piece', key: 'fdy_sealed_room'},      /* the Ancient room the Call opened (the cyan window is its lantern) */
    store: {fill: 'piece', key: 'fdy_granary'},
    cages: {fill: 'piece', key: 'fdy_cells'},
    fence: {fill: 'piece', key: 'fdy_fence_stall'},       /* the Court's broker at the caravan stop: passes, porcelain, salvage */
    forge: {fill: 'piece', key: 'fdy_farrier'},           /* a farrier's forge in the horse yard */
    beds: {fill: 'piece', key: 'fdy_range'},
    mounts: {fill: 'piece', key: 'fdy_horse_yard'},
    lookouts: {fill: 'piece', key: 'fdy_watch'},
    gate: {fill: 'piece', key: 'fdy_gate_tower'},
    tribute: {fill: 'piece', key: 'fdy_tollhouse'}       /* the Tithe of Torque, taken at the caravan stop under the gate */
  };
  /* the kit's own slots: the chancery (the Register of the Robbed, the seal press, the paper store: Lady Sallow's and Candidate
     Ruo's) and the cairn where the winter gifts are left for the Khaayken */
  var KIT = [
    {kind: 'fdy_chancery', need: {area: 60, clerks: 4}, fill: {fill: 'piece', key: 'fdy_chancery'}},
    {kind: 'fdy_gift_cairn', need: {area: 16}, fill: {fill: 'piece', key: 'fdy_gift_cairn'}}
  ];
  /* what the store keeps beside water and grain: the band's paper and ink (a season's receipts, passes and register), tea
     (guess) */
  var GOODS = {paper: 400, ink: 60, tea: 300};
  var DENSITY = {paper: 800, ink: 1000, tea: 350, coin: 8000};
  /* the store's containers (godot/krator/CARGO.md): the citadel's cistern under the court (guess: 12 m x 8 m x 3 m), grain
     in sacks (50 kg, 0.07 m3), paper in bound reams in chests (40 kg, 0.06 m3), ink in stoppered jars (10 kg, 0.011 m3), tea
     in bricks in baskets (20 kg, 0.06 m3); the vault's iron-bound coin chests (60 kg, 0.02 m3). Sized for a surge band of
     140 for the store's fourteen days (the test holds it) */
  var cisternM3 = 12 * 8 * 3;
  var CONTAINERS = {
    store: [{good: 'water', cap_kg: cisternM3 * 1000, cap_m3: cisternM3, n: 1}, {good: 'grain', cap_kg: 50, cap_m3: 0.07, n: 26},
            {good: 'paper', cap_kg: 40, cap_m3: 0.06, n: 12}, {good: 'ink', cap_kg: 10, cap_m3: 0.011, n: 7},
            {good: 'tea', cap_kg: 20, cap_m3: 0.06, n: 18}],
    vault: [{good: 'silver', cap_kg: 60, cap_m3: 0.03, n: 4}]
  };
  var containers = function (id) { var C = {}; C[id + ':store'] = CONTAINERS.store; C[id + ':vault'] = CONTAINERS.vault; return C; };
  /* Torque (scale model 5.1 pin 588, 469: "the graveyard of dynasties"; the pin reads -23 m, a sunk basin floor, so the
     citadel's knoll is still to find). The caravan stop is below the gate, to the south. The court runs from the gate (z 0) to the
     sealed room (z 54), so what the shell does not hold (the toll, the fence, the horse yard, the gift cairn, the farrier's
     forge) is laid round the road 36 m before the gate; the west wind (to +x, a guess) keeps those on the road's west and the
     farrier's fire downwind on its east, never inside the court */
  var SITE = {px: [588, 469], ground: -23, form: 'shell', wind: [1, 0]};

  var hq = function (o) {
    o = o || {};
    var id = o.id == null ? 'fdy-hq' : o.id;
    var site = Object.assign({form: 'shell', x: 0, z: -36, wind: SITE.wind}, o.site || {});
    var p = Object.assign({faction: 'BF-16', prefix: 'fdy_', stage: 'established', stages: STAGES, fills: FILLS, goods: GOODS,
                           density: DENSITY, mountsPer: 0.6, areas: AREAS, containers: containers(id)}, o, {id: id, site: site});
    p.kit = KIT.concat(o.kit || []);
    var first = KCAMP.outlawHQ(Object.assign({}, p, {site: Object.assign({}, site, {form: 'open'}), containers: null}));
    p.census = {total: first.census.total, roles: first.census.roles};
    p.shell = bays(first);
    var rec = KCAMP.outlawHQ(p);
    rec.citadel = CITADEL;
    rec.bays = p.shell;
    return rec;
  };

  var sub = function (o) {
    o = o || {};
    var culture = o.culture || 'fourth_dynasty_road', C = KCAMP.CULTURES[culture];
    var census = KCAMP.census({id: o.id, world: o.world, culture: culture, program: C.program});
    var camp = KCAMP.pitch({id: o.id, world: o.world, culture: culture, program: {tents: C.program.tents, pens: C.program.pens || []},
                            site: {x: o.x || 0, z: o.z || 0}, dims: KCAMP.dimsOf(culture, o.dims), ground: {ok: function () { return true; }},
                            way: o.way || [0, 1]});
    var empty = {}; (census.empty || []).forEach(function (q) { empty[q] = true; });
    camp.records = camp.records.filter(function (r) { return !empty[r.id]; });
    return {id: o.id, culture: culture, census: census, camp: camp};
  };

  /* ---- paper banditry (PLAN-DAM-BASIN-EXILES.md 2): the Tithe of Torque, the register, the Pass of the Court. Plain
     functions on plain records; a receipt and a pass are stable ids, never draws */
  var TITHE = 0.1;
  var receiptOf = function (caravanId, season) { return 'fdy-r:' + season + ':' + caravanId; };
  var tithe = function (caravan, season, register) {
    var reg = register || {}, seen = reg[season] && reg[season][caravan.id];
    if (seen) return {take: 0, coin: 0, receipt: seen, paid: seen};
    var coin = Math.round((caravan.value == null ? 0 : caravan.value) * TITHE);
    var receipt = receiptOf(caravan.id, season);
    if (register) { if (!reg[season]) reg[season] = {}; reg[season][caravan.id] = receipt; }
    return {take: TITHE, coin: coin, receipt: receipt};
  };
  var pass = function (caravanId, season) {
    return 'fdy-p:' + season + ':' + (KCAMP.seedOf(0, 'fdy-pass:' + season + ':' + caravanId) >>> 0).toString(36);
  };
  var honours = function (p, caravanId, season) { return p === pass(caravanId, season); };

  /* the band's tents (kits/tents dress 'fourth_dynasty'): registered on KCAMP.TENTS when the page has core/camp 50-camp-tents,
     so KCAMP.tentFor(role, {culture: 'fourth_dynasty'}) and KCAMP.tentProgram pitch its road camps; the Eternian row's forms */
  if (KCAMP.TENTS && KCAMP.TENTS.CULTURES && !KCAMP.TENTS.CULTURES.fourth_dynasty)
    KCAMP.TENTS.CULTURES.fourth_dynasty = {dress: 'fourth_dynasty', roles: {family: 'ridge-m', sleeping: 'ridge-s', chief: 'marquee-l',
      council: 'marquee-m', workshop: 'ridge-m', supply: 'ridge-l', trade: 'awning-m', guard: 'wedge-m', mess: 'roundend-m',
      stable: 'fly-l', latrine: 'screen-s'}, trades: {seer: 'bell-m'}};
  KCAMP.fourthDynasty = {hq: hq, sub: sub, bays: bays, tithe: tithe, pass: pass, honours: honours, receiptOf: receiptOf,
                         TITHE: TITHE, CITADEL: CITADEL, FILLS: FILLS, KIT: KIT, STAGES: STAGES, GOODS: GOODS, DENSITY: DENSITY,
                         CONTAINERS: CONTAINERS, containers: containers, SITE: SITE, AREAS: AREAS};
})();
