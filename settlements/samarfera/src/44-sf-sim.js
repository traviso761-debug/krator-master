// Stage S4 Pure-Node Samarfera Summer Fair Transhumance, Flock Grazing & Summer Exchange Sim
(function (root) {
  'use strict';

  function build(S, opts) {
    opts = opts || {};
    var clock = { m: 0, h: 0, d: 0, t: 0 };
    S.init({
      seed: opts.seed != null ? opts.seed : 37,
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
    S.settlement({ id: 'samarfera', faction: 'hill_talei', name: 'Samarfera' });
    S.settlement({ id: 'airuna', faction: 'hill_talei', name: 'Airuna' });

    if (opts.guariClosed) {
      S.relation({ a: 'hill_talei', b: 'tiguantin', stance: 'hostile', trade: 'closed' });
      S.relation({ b: 'hill_talei', a: 'tiguantin', stance: 'hostile', trade: 'closed' });
    } else {
      S.relation({ a: 'hill_talei', b: 'tiguantin', stance: 'friendly' });
    }
    S.relation({ a: 'hill_talei', b: 'iziz', stance: 'friendly' });

    S.org({ id: 'sf_herders', faction: 'hill_talei' });
    S.org({ id: 'sf_smiths', faction: 'hill_talei' });
    S.org({ id: 'guari_smugglers', faction: 'tiguantin' });

    S.nav.layer('pedestrian', {
      nodes: [{ id: 0, x: 0, y: 0, z: 0 }, { id: 1, x: 80, y: 0, z: 0 }, { id: 2, x: 160, y: 0, z: 0 }],
      edges: [{ id: 0, a: 0, b: 1, kind: 'ground', len: 80, w: 6 }, { id: 1, a: 1, b: 2, kind: 'ground', len: 80, w: 6 }]
    });
    S.port({ id: 'port_north_nurzkeita', x: 160, z: 0, layer: 'pedestrian', kind: 'road' });

    S.place({ id: 'sf_forge', kind: 'forge', x: 0, z: 0, settlement: 'samarfera', district: 'Fair Ring', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'sf_smith_home', kind: 'ht_baserri', x: 0, z: 0, settlement: 'samarfera', district: 'Fair Ring', activities: { SLEEP: 16, VIGIL: 16 } });
    S.place({ id: 'sf_dairy', kind: 'ht_txabola', x: 80, z: 0, settlement: 'samarfera', district: 'Meadow Folds', open: [5, 22], activities: { WORK: 6, CRAFT: 6 } });
    S.place({ id: 'sf_council_hostel', kind: 'council', x: 80, z: 0, settlement: 'samarfera', district: 'Fairground', activities: { SLEEP: 12, WORSHIP: 40 } });
    S.place({ id: 'sf_wh', kind: 'warehouse', x: 80, z: 0, settlement: 'samarfera', district: 'Fairground', activities: { WORK: 4, BUY: 10 } });
    S.place({ id: 'sf_sanctuary', kind: 'shrine', x: 160, z: 0, settlement: 'samarfera', district: 'Fairground', open: [5, 22], activities: { WORSHIP: 50, VIGIL: 50 } });
    S.place({ id: 'sf_fair_camp', kind: 'fair_tent', x: 160, z: 0, settlement: 'samarfera', district: 'Fairground', closed: true, transient: true, activities: { SLEEP: 110 } });
    S.place({ id: 'sf_fair_mkt', kind: 'ht_pilgrim_market', x: 160, z: 0, settlement: 'samarfera', district: 'Fairground', closed: true, activities: { BUY: 40 } });

    S.place({ id: 'ai_home', kind: 'ht_baserri', x: 0, z: 0, settlement: 'airuna', activities: { SLEEP: 16 } });
    S.place({ id: 'ai_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'airuna', activities: { WORK: 2 } });

    var GOODS = { cheese: {}, grain: {}, wool: {}, iron: {}, contraband_iron: {} };
    ['samarfera', 'airuna'].forEach(function (st) {
      S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['cheese', 'grain'] } }, { settlement: st });
    });
    S.store('sf_wh', { kind: 'warehouse' });
    S.store('sf_fair_mkt', { kind: 'warehouse' });
    S.store('ai_wh', { kind: 'warehouse' });

    S.withEcon('samarfera', function () {
      S.produce('sf_wh', 'cheese', 1200);
      S.produce('sf_wh', 'grain', 1000);
      S.produce('sf_wh', 'wool', 500);
      S.produce('sf_wh', 'iron', 300);
    });
    S.withEcon('airuna', function () {
      S.produce('ai_wh', 'grain', 1200);
      S.produce('ai_wh', 'wool', 400);
    });

    S.recipe('sf_forge', { out: ['iron'], rate: 2 });
    S.recipe('sf_dairy', { out: ['cheese'], rate: 2 });

    S.items({
      kinds: {
        cheese: { food: true, good: 'cheese', per: 1 },
        crest_fleece_bale: { cat: 'good', good: 'wool' },
        summer_butter_keg: { cat: 'food', good: 'cheese' },
        smuggled_iron_bar: { cat: 'artifact', good: 'contraband_iron' }
      },
      free: ['VIGIL', 'WORSHIP']
    });
    S.shop('sf_wh', ['cheese']);

    S.money({ currencies: { talent: { name: 'Talent', talent: 1 } } });
    S.account({ id: 'treasury:samarfera', owner: 'samarfera', kind: 'treasury', currency: 'talent', settlement: 'samarfera' });
    S.account({ id: 'treasury:airuna', owner: 'airuna', kind: 'treasury', currency: 'talent', settlement: 'airuna' });
    S.account({ id: 'org:sf_herders', owner: 'sf_herders', kind: 'guild', currency: 'talent', settlement: 'samarfera' });
    S.account({ id: 'player:herder', owner: 'player', kind: 'player', currency: 'talent', settlement: 'samarfera' });
    S.mint('treasury:airuna', 1800, 'opening');
    S.mint('player:herder', 1500, 'opening');

    S.role({
      id: 'sf_smith', org: 'sf_smiths', settlement: 'samarfera',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      scheds: {
        work: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']],
        tally_vigil: [[0, 'SLEEP'], [6, 'VIGIL'], [22, 'SLEEP']]
      },
      when: { 'izani-tally-day': 'tally_vigil' }
    });
    S.role({
      id: 'sf_dairyer', org: 'sf_herders', settlement: 'samarfera',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      sched: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']]
    });
    S.role({ id: 'airuna_drover', org: 'sf_herders', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'guari_smuggler', org: 'guari_smugglers', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });

    S.actor({ id: 'smith1', role: 'sf_smith', home: 'sf_smith_home', work: 'sf_forge' });
    S.actor({ id: 'dairyer1', role: 'sf_dairyer', home: 'sf_council_hostel', work: 'sf_dairy' });
    S.actor({ id: 'herder', role: 'airuna_drover', home: 'sf_council_hostel' });

    S.calendar({
      year: { yearD: 365, startDay: 0, solsticeDay: 350 },
      latitude: -19.0,
      cycles: {
        'izani-tally-day': { periodD: 30, phase0: 0, spanD: 1 },
        'summer-fair': { periodD: 30, phase0: 9, spanD: 4 }
      }
    });

    if (!opts.noObservance) {
      S.observance({
        id: 'sf.izani-tally-hold',
        window: 'izani-tally-day',
        settlement: 'samarfera',
        district: 'Fair Ring',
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
      id: 'sf.summer_fair',
      to: 'samarfera',
      faction: 'hill_talei',
      baseMult: opts.flatFair ? 0 : 0.14,
      leadDays: 0,
      windows: { 'summer-fair': 5.5 },
      stayNights: [2, 3],
      partySize: [4, 5],
      lodging: { hostelKinds: ['council'], overflowCamps: ['sf_fair_camp'], tentCap: 5 },
      circuit: [{ act: 'WORSHIP', kinds: ['shrine'], weight: 1.0 }],
      souvenirs: ['wool'],
      souvenirRate: 0.25,
      offering: { acct: 'org:sf_herders', currency: 'talent', perPersonDay: 2 },
      streams: [
        { id: 'airuna_flocks', fromSettlement: 'airuna', basePerDay: 9, role: 'airuna_drover' },
        { id: 'guari_traders', fromPort: 'port_north_nurzkeita', faction: 'tiguantin', basePerDay: 3, role: 'guari_smuggler' }
      ]
    });

    S.pilgrimMarket({
      id: 'sf.summer_exchange',
      pilgrimage: 'sf.summer_fair',
      settlement: 'samarfera',
      place: 'sf_fair_mkt',
      minPilgrims: 10,
      currency: 'talent',
      hostAcct: 'treasury:samarfera',
      treasuryTax: 0.08,
      pools: {
        airuna_flocks: [
          { id: 'fleece_bale', cat: 'good', good: 'wool', item: 'crest_fleece_bale', qty: [4, 6], price: 18, rarity: 1.0 },
          { id: 'cheese_keg', cat: 'food', good: 'cheese', item: 'summer_butter_keg', qty: [3, 5], price: 22, rarity: 1.0 }
        ],
        guari_traders: [
          { id: 'smuggled_bar', cat: 'artifact', good: 'contraband_iron', item: 'smuggled_iron_bar', qty: [1, 2], price: 105, rarity: 1.0, covert: true }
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

  root.SF_SIM = { build: build, stepMinutes: stepMinutes };
})(typeof window !== 'undefined' ? window : globalThis);
