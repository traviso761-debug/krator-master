// Stage Uf4 Pure-Node Uintarfera Lee-Valley Winter Sheltering, Izani Tally, Winter Fair & Dual-LOD SIM.ledger Sim
(function (root) {
  'use strict';

  function build(S, opts) {
    opts = opts || {};
    var clock = { m: 0, h: 0, d: 0, t: 0 };
    S.init({
      seed: opts.seed != null ? opts.seed : 47,
      hour: function () { return clock.h; },
      day: function () { return clock.d; },
      t: function () { return clock.t; }
    });
    S.WAKE = true;
    S.LAG = 4;

    ['SLEEP', 'WORK', 'CRAFT', 'TRIAL', 'WORSHIP', 'VIGIL', 'EAT', 'BUY', 'DEPART'].forEach(function (a) {
      S.activity({ id: a, indoor: a === 'SLEEP' });
    });

    ['hill_talei', 'iziz', 'tiguantin'].forEach(function (f) { S.faction({ id: f, name: f }); });
    S.settlement({ id: 'uintarfera', faction: 'hill_talei', name: 'Uintarfera' });
    S.settlement({ id: 'airuna', faction: 'hill_talei', name: 'Airuna' });

    if (opts.izaniBlockade) {
      S.relation({ a: 'hill_talei', b: 'iziz', stance: 'hostile', trade: 'closed' });
      S.relation({ b: 'hill_talei', a: 'iziz', stance: 'hostile', trade: 'closed' });
    } else {
      S.relation({ a: 'hill_talei', b: 'iziz', stance: 'friendly' });
    }
    S.relation({ a: 'hill_talei', b: 'tiguantin', stance: 'friendly' });

    S.org({ id: 'uf_flock_keepers', faction: 'hill_talei' });
    S.org({ id: 'uf_smiths', faction: 'hill_talei' });
    S.org({ id: 'izani_factors', faction: 'iziz' });

    S.nav.layer('pedestrian', {
      nodes: [{ id: 0, x: 0, y: 0, z: 0 }, { id: 1, x: 80, y: 0, z: 0 }, { id: 2, x: 160, y: 0, z: 0 }],
      edges: [{ id: 0, a: 0, b: 1, kind: 'ground', len: 80, w: 6 }, { id: 1, a: 1, b: 2, kind: 'ground', len: 80, w: 6 }]
    });
    S.port({ id: 'port_west_airuna', x: 0, z: 0, layer: 'pedestrian', kind: 'road' });
    S.port({ id: 'port_north_samarfera', x: 160, z: 0, layer: 'pedestrian', kind: 'road' });

    S.place({ id: 'uf_forge', kind: 'forge', x: 0, z: 0, settlement: 'uintarfera', district: 'Winter Ring', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'uf_smith_home', kind: 'ht_baserri', x: 0, z: 0, settlement: 'uintarfera', district: 'Winter Ring', activities: { SLEEP: 16, VIGIL: 16 } });
    S.place({ id: 'uf_fold_dairy', kind: 'ht_txabola', x: 80, z: 0, settlement: 'uintarfera', district: 'Stockyards', open: [5, 22], activities: { WORK: 6, CRAFT: 6 } });
    S.place({ id: 'uf_council_hostel', kind: 'council', x: 80, z: 0, settlement: 'uintarfera', district: 'Winter Fair', activities: { SLEEP: 12, WORSHIP: 40 } });
    S.place({ id: 'uf_wh', kind: 'warehouse', x: 80, z: 0, settlement: 'uintarfera', district: 'Winter Fair', activities: { WORK: 4, BUY: 10 } });
    S.place({ id: 'uf_shrine', kind: 'shrine', x: 160, z: 0, settlement: 'uintarfera', district: 'Winter Fair', open: [5, 22], activities: { WORSHIP: 50, VIGIL: 50 } });
    S.place({ id: 'uf_fair_camp', kind: 'fair_tent', x: 160, z: 0, settlement: 'uintarfera', district: 'Winter Fair', closed: true, transient: true, activities: { SLEEP: 110 } });
    S.place({ id: 'uf_fair_mkt', kind: 'ht_pilgrim_market', x: 160, z: 0, settlement: 'uintarfera', district: 'Winter Fair', closed: true, activities: { BUY: 40 } });

    S.place({ id: 'ai_home', kind: 'ht_baserri', x: 0, z: 0, settlement: 'airuna', activities: { SLEEP: 16 } });
    S.place({ id: 'ai_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'airuna', activities: { WORK: 2 } });

    var GOODS = { cheese: {}, grain: {}, wool: {}, iron: {}, salt: {}, contraband_iron: {} };
    ['uintarfera', 'airuna'].forEach(function (st) {
      S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['cheese', 'grain'] } }, { settlement: st });
    });
    S.store('uf_wh', { kind: 'warehouse' });
    S.store('uf_fair_mkt', { kind: 'warehouse' });
    S.store('ai_wh', { kind: 'warehouse' });

    S.withEcon('uintarfera', function () {
      S.produce('uf_wh', 'cheese', 1200);
      S.produce('uf_wh', 'grain', 1000);
      S.produce('uf_wh', 'wool', 600);
      S.produce('uf_wh', 'iron', 300);
    });
    S.withEcon('airuna', function () {
      S.produce('ai_wh', 'grain', 1200);
      S.produce('ai_wh', 'wool', 400);
    });

    S.recipe('uf_forge', { out: ['iron'], rate: 2 });
    S.recipe('uf_fold_dairy', { out: ['cheese'], rate: 2 });

    S.items({
      kinds: {
        cheese: { food: true, good: 'cheese', per: 1 },
        winter_hide_pack: { cat: 'good', good: 'wool' },
        salt_lick_block: { cat: 'good', good: 'salt' },
        smuggled_winter_bar: { cat: 'artifact', good: 'contraband_iron' }
      },
      free: ['VIGIL', 'WORSHIP']
    });
    S.shop('uf_wh', ['cheese']);

    S.money({ currencies: { talent: { name: 'Talent', talent: 1 } } });
    S.account({ id: 'treasury:uintarfera', owner: 'uintarfera', kind: 'treasury', currency: 'talent', settlement: 'uintarfera' });
    S.account({ id: 'treasury:airuna', owner: 'airuna', kind: 'treasury', currency: 'talent', settlement: 'airuna' });
    S.account({ id: 'org:uf_keepers', owner: 'uf_flock_keepers', kind: 'guild', currency: 'talent', settlement: 'uintarfera' });
    S.account({ id: 'player:herder', owner: 'player', kind: 'player', currency: 'talent', settlement: 'uintarfera' });
    S.mint('treasury:airuna', 1800, 'opening');
    S.mint('player:herder', 1500, 'opening');

    S.role({
      id: 'uf_smith', org: 'uf_smiths', settlement: 'uintarfera',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      scheds: {
        work: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']],
        tally_vigil: [[0, 'SLEEP'], [6, 'VIGIL'], [22, 'SLEEP']]
      },
      when: { 'izani-tally-day': 'tally_vigil' }
    });
    S.role({
      id: 'uf_shearer', org: 'uf_flock_keepers', settlement: 'uintarfera',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      sched: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']]
    });
    S.role({ id: 'airuna_drover', org: 'uf_flock_keepers', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'izani_salt_factor', org: 'izani_factors', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });

    S.actor({ id: 'smith1', role: 'uf_smith', home: 'uf_smith_home', work: 'uf_forge' });
    S.actor({ id: 'shearer1', role: 'uf_shearer', home: 'uf_council_hostel', work: 'uf_fold_dairy' });
    S.actor({ id: 'herder', role: 'airuna_drover', home: 'uf_council_hostel' });

    S.calendar({
      year: { yearD: 365, startDay: 0, solsticeDay: 350 },
      latitude: -19.5,
      cycles: {
        'izani-tally-day': { periodD: 30, phase0: 0, spanD: 1 },
        'winter-fair': { periodD: 30, phase0: 10, spanD: 4 }
      }
    });

    if (!opts.noObservance) {
      S.observance({
        id: 'uf.izani-tally-hold',
        window: 'izani-tally-day',
        settlement: 'uintarfera',
        district: 'Winter Ring',
        forbidActs: ['CRAFT', 'WORK'],
        closeKinds: ['forge'],
        holdRecipes: 'observance: izani-tally-day',
        roleSched: 'tally_vigil',
        banners: 'izani_tally',
        lamps: 0.25,
        priority: 100
      });
    }

    S.pilgrimage({
      id: 'uf.winter_fair',
      to: 'uintarfera',
      faction: 'hill_talei',
      baseMult: opts.flatFair ? 0 : 0.14,
      leadDays: 0,
      windows: { 'winter-fair': 5.5 },
      stayNights: [2, 3],
      partySize: [4, 5],
      lodging: { hostelKinds: ['council'], overflowCamps: ['uf_fair_camp'], tentCap: 5 },
      circuit: [{ act: 'WORSHIP', kinds: ['shrine'], weight: 1.0 }],
      souvenirs: ['wool'],
      souvenirRate: 0.25,
      offering: { acct: 'org:uf_keepers', currency: 'talent', perPersonDay: 2 },
      streams: [
        { id: 'airuna_herds', fromSettlement: 'airuna', basePerDay: 9, role: 'airuna_drover' },
        { id: 'izani_salt', fromPort: 'port_west_airuna', faction: 'iziz', basePerDay: 3, role: 'izani_salt_factor' }
      ]
    });

    S.pilgrimMarket({
      id: 'uf.winter_exchange',
      pilgrimage: 'uf.winter_fair',
      settlement: 'uintarfera',
      place: 'uf_fair_mkt',
      minPilgrims: 10,
      currency: 'talent',
      hostAcct: 'treasury:uintarfera',
      treasuryTax: 0.08,
      pools: {
        airuna_herds: [
          { id: 'hide_pack', cat: 'good', good: 'wool', item: 'winter_hide_pack', qty: [4, 6], price: 18, rarity: 1.0 },
          { id: 'smuggled_bar', cat: 'artifact', good: 'contraband_iron', item: 'smuggled_winter_bar', qty: [1, 2], price: 105, rarity: 1.0, covert: true }
        ],
        izani_salt: [
          { id: 'salt_lick', cat: 'good', good: 'salt', item: 'salt_lick_block', qty: [3, 5], price: 24, rarity: 1.0 }
        ]
      }
    });

    return { S: S, clock: clock };
  }

  function stepMinutes(W, mins, onMin) {
    var S = W.S, clock = W.clock, end = clock.m + mins;
    for (; clock.m < end; clock.m++) {
      clock.d = Math.floor(clock.m / 1440);
      clock.h = (clock.m % 1440 + 0.5) / 60;
      clock.t += 60;
      S.step();
      if (onMin) onMin(clock.m, clock.d, clock.h);
    }
  }

  root.UF_SIM = { build: build, stepMinutes: stepMinutes };
})(typeof window !== 'undefined' ? window : globalThis);
