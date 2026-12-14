/* ==================== core/camp 58 (opt-in): the Ifrilen (BF-14), their lie-up row, their herd and their HQ (plain data, [G data]) ==================== */
/* kits/eastern-abyssal/PLAN-IFRILEN.md IF4; core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md BF-14; LORE.md 6.9. OPT-IN: it sits in
   core/camp/outlaws/ so no page changes bytes unless its build lists this file after 10-camp-cultures.js, 50-camp-beasts.js,
   50-camp-outlaw.js, 52-camp-outlaw-hq.js and core/camp/herd/57-camp-herd.js. The Ifrilen, the Red Frills: Tabisti lizard
   drovers turned robbers on the north East Abyss floor. They ride by night and lie up by day in wet shade; their boss, the
   Ostler, keeps Mungo's caravanserai court and never comes to the Clutch, which Sixth holds in his name. They breed their
   own mounts from stolen clutches: the HQ is built round the herd (KCAMP.herd). Registers at load:
     KCAMP.CULTURES.ifrilen      a day lie-up of 12 to 30 on a road leg: a sun-sail over hammocks, a wallow, a picket line
                                 of lizards, the take under a sail. The keys are the kit's (kits/eastern-abyssal 65-abyss-95),
                                 boxed here at the kit's sizes
     KCAMP.ifrilen.BEASTS        the beasts table (50-camp-beasts.js's shape, with the ledger's foot and breed): the riding
                                 lizard, its great breed and the pack lizard, from kits/fauna/krator-fauna-abyss.js
                                 (tests/test-camp-ifrilen.js checks them against the fauna records)
     KCAMP.ifrilen.herd(roles)   the band's herd ledger: a riding lizard and half a remount a rider, a pack lizard to six,
                                 the breeding stock and the young, and the Ostler's one great lizard
     KCAMP.ifrilen.hq(o)         KCAMP.outlawHQ with the band's programme: faction BF-14, prefix ifr_, open ground at the spur
                                 foot by Tafidda's lake (map px 1290, 898; guess), the herd (o.herd: the mounts slot and the
                                 feed in the store), the kit's slots (the clutch yard, the wallow, the breaking ring), no
                                 fence (Lacquer-Nails sells in Mungo's market), the stores in the drawn containers
     KCAMP.ifrilen.FILLS, KIT, ABSENT, CONTAINERS, SITE
   Numbers marked (guess) are first guesses, to be measured when the HQ is drawn on its ground. */
(function () {
  'use strict';
  if (typeof KCAMP === 'undefined' || !KCAMP.CULTURES || !KCAMP.outlawHQ || typeof KCAMP.herd !== 'function') {
    throw new Error('core/camp/outlaws/58: load core/camp 10, 50-camp-beasts, 50-camp-outlaw, 52 and herd/57 first');
  }

  KCAMP.CULTURES.ifrilen = {
    kind: function (k) {
      if (k === 'ifr_lieup_sail') return 'chief';           /* the rider who leads the leg sleeps under the big sail */
      if (k === 'ifr_hammock') return 'sleep';
      if (k === 'ifr_take') return 'council';               /* the take, under its own sail by the leader */
      if (k === 'ifr_picket' || k === 'ifr_wallow') return 'pen';
      return null;
    },
    households: {'ifr_lieup_sail': 1},
    household: [1, 2], chiefHousehold: [1, 2], sleepers: [3, 4],
    work: {'ifr_take': {role: 'quartermaster', n: 1}, 'ifr_picket': {role: 'drover', n: 1}, 'ifr_wallow': {role: 'drover', n: 1}},
    elderShare: 0, mountsPer: 1.5, wind: [0.7071, 0.7071], formation: 'ring',
    band: [12, 30], idle: [['raider', 0.7], ['scout', 0.3]],
    program: {tents: [{key: 'ifr_lieup_sail', n: 1}, {key: 'ifr_hammock', n: 7}, {key: 'ifr_take', n: 1}],
              pens: [{key: 'ifr_picket', n: 2}, {key: 'ifr_wallow', n: 1}]},
    pending: {
      'ifr_lieup_sail': {w: 8, d: 6, h: 3.2, what: 'the leg leader\'s sun-sail on four poles, crimson-edged'},
      'ifr_hammock': {w: 4.2, d: 3.2, h: 2.4, what: 'a sail over two slung hammocks'},
      'ifr_take': {w: 4, d: 4, h: 2.4, what: 'the take, lashed bales under a sail'},
      'ifr_picket': {w: 16, d: 6, h: 1.4, what: 'a picket rail for eight riding lizards under a shade sail'},
      'ifr_wallow': {w: 10, d: 7, h: 0.6, what: 'a dug mud wallow, half-shaded'}
    }
  };

  /* ---- the beasts: kits/fauna/krator-fauna-abyss.js (riding-lizard, its 'great' breed, pack-lizard). Appetite: an
     ectotherm eats about a quarter of what a raptor of its mass eats (the Beast Riders' 0.055 kg a kg^0.75 of meat: guess),
     cut by the owner's low-gravity payoff (2/3, settlements/pinnacle-rock 15-pr-tune.js). The breeding numbers are the
     records' (a clutch of 14 eggs, broken in the fifth year, lives 35; the pack lizard 10 eggs, worked from its eighth year,
     lives 50); the survivals are guesses: a guarded hatchery yard loses half the clutch, then one young in ten a year */
  var BEASTS = {
    lowG: 2 / 3, clear: 0.8,
    appetite: {omnivore: 0.016, browse: 0.03},
    eats: {omnivore: 'fish', browse: 'fodder'},
    graze: [],
    rows: {
      'riding-lizard': {mass: 340, diet: 'omnivore', pack: 0, pace: 45, mount: true, foot: {l: 3.1, w: 1.65},
                        breed: {breakAge: 5, life: 35, litter: 14, survive: 0.5, yearly: 0.9, eggs: true}},
      'great-lizard': {mass: 2300, diet: 'omnivore', pack: 0, pace: 40, mount: true, foot: {l: 5.9, w: 3.1},
                       breed: {breakAge: 5, life: 35, litter: 14, survive: 0.5, yearly: 0.9, eggs: true}},
      'pack-lizard': {mass: 800, diet: 'browse', pack: 160, pace: 25, foot: {l: 4.7, w: 2.05},
                      breed: {breakAge: 8, life: 50, litter: 10, survive: 0.5, yearly: 0.9, eggs: true}}
    }
  };
  var DENSITY = {fish: 300, fodder: 150, 'salt-rice': 750, 'abyss-lac': 1100, kerosene: 800};   /* dried fish in baskets, reed fodder bales (guess) */
  var herd = function (roles) {
    var riders = roles.boss + roles.lieutenants + roles.raiders + roles.scouts;
    return KCAMP.herd(BEASTS, {kind: 'riding-lizard', riders: riders, remounts: 0.5, pack: {kind: 'pack-lizard', per: 6},
                               great: {kind: 'great-lizard', n: riders > 0 ? 1 : 0}, breedSpare: 3});   /* a spare: the surplus is sold, and stolen back */
  };

  /* ---- the HQ */
  var FILLS = {
    boss: {fill: 'piece', key: 'ifr_ostler_deck'},        /* the Ostler's deck, held by Sixth: he never comes */
    vault: {fill: 'piece', key: 'ifr_salt_vault'},
    store: {fill: 'piece', key: 'ifr_feed_rack'},          /* fish racks, rice sacks and fodder bales under sails */
    cages: {fill: 'piece', key: 'ifr_stilt_cage'},
    forge: {fill: 'piece', key: 'ifr_tack_shed'},
    beds: {fill: 'piece', key: 'ifr_hammock_deck'},
    mounts: {fill: 'piece', key: 'ifr_shade_line'},
    lookouts: {fill: 'piece', key: 'ifr_spur_post'},
    gate: {fill: 'piece', key: 'ifr_causeway_gate'},
    tribute: {fill: 'piece', key: 'ifr_toll_post'}
  };
  var ABSENT = {fence: 'Lacquer-Nails sells the take in Mungo\'s treaty market'};
  var KIT = function (H) {
    var hatch = H.hatchery ? H.hatchery.area : 0;
    return [
      {kind: 'ifr_clutch_yard', need: {area: Math.round(hatch * 1.5 + 20), clutches: H.clutches}, fill: {fill: 'piece', key: 'ifr_clutch_yard'}},
      {kind: 'ifr_wallow', need: {area: Math.round(H.pen.area * 0.3)}, fill: {fill: 'piece', key: 'ifr_wallow'}},
      {kind: 'ifr_breaking_ring', need: {area: 180}, fill: {fill: 'piece', key: 'ifr_breaking_ring'}}
    ];
  };
  /* the lacquer bench beside the forge: its fumes keep the beds further off than the fire alone (guess) */
  var HAZARDS = {forge: {kind: 'fire and lacquer fumes', gap: 30}};
  /* what the HQ holds, drawn as containers (godot/krator/CARGO.md): rice sacks (50 kg, 0.07 m3), dried-fish baskets (30 kg,
     0.1 m3), reed fodder bales (40 kg, 0.27 m3), and the vault's iron-bound chests (60 kg of silver, 0.03 m3). Sized for a
     surge band of 150 and its herd for the store's fourteen days (test-camp-ifrilen.js holds it) */
  var CONTAINERS = {
    store: [{good: 'salt-rice', cap_kg: 50, cap_m3: 0.07, n: 28}, {good: 'fish', cap_kg: 30, cap_m3: 0.1, n: 120},
            {good: 'fodder', cap_kg: 40, cap_m3: 0.27, n: 60}],
    vault: [{good: 'silver', cap_kg: 60, cap_m3: 0.03, n: 4}]
  };
  var containers = function (id) { var C = {}; C[id + ':store'] = CONTAINERS.store; C[id + ':vault'] = CONTAINERS.vault; return C; };
  /* the Clutch: the dry foot of the rock spur at Tafidda's lake (scale model 5.1, probed 2026-12-14: about -1,700 m, the spur
     +395 m at 1296, 904, the lake -2,100 m); fresh water where a river comes in (water 0: guess) */
  var SITE = {px: [1290, 898], ground: -1700, form: 'open', wind: [0.7071, 0.7071]};

  var hq = function (o) {
    o = o || {};
    var id = o.id == null ? 'ifr-hq' : o.id;
    var site = Object.assign({form: SITE.form, x: 0, z: 0, wind: SITE.wind}, o.site || {});
    var p = Object.assign({faction: 'BF-14', prefix: 'ifr_', fills: FILLS, hazards: HAZARDS, absent: ABSENT, water: 0, grain: 0.6,
                           density: DENSITY, containers: containers(id)}, o, {id: id, site: site});
    delete p.herd; delete p.kit;
    /* the herd hangs on the census: draw the census first (the same seed), then size the herd and the programme on it */
    var first = KCAMP.outlawHQ(Object.assign({}, p, {containers: null}));
    var H = herd(first.census.roles);
    p.census = {total: first.census.total, roles: first.census.roles};
    p.herd = H;
    p.kit = KIT(H).concat(o.kit || []);
    /* the band's own grain is salt-rice, not the default grain: the store keeps it under its own good */
    p.goods = Object.assign({}, o.goods || {});
    p.goods['salt-rice'] = first.census.total * 0.6 * (p.storeDays == null ? 14 : p.storeDays);
    p.grain = 0;
    var rec = KCAMP.outlawHQ(p);
    rec.herd = H;
    return rec;
  };

  KCAMP.ifrilen = {hq: hq, herd: herd, BEASTS: BEASTS, DENSITY: DENSITY, FILLS: FILLS, KIT: KIT, ABSENT: ABSENT, HAZARDS: HAZARDS,
                   CONTAINERS: CONTAINERS, containers: containers, SITE: SITE};
})();
