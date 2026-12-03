// Stage A4 Pure-Node Seasonal Transhumance, Izani Iron-Tally Observance & Night-Smuggling Sim
// Reference: settlements/airuna/PLAN.md & biomes/ehighlands/PLAN-PLATEAU.md §4 (summer/winter pasture cycles,
// Izani 30-day Tally holding unregistered Forge Quarter bloomeries while pastoral dairying continues, Autumn Fair
// transhumance overflow into ai_fair_camp, and causal ai.fair_market guarding covert smuggled_iron_ingot).
(function (root) {
  'use strict';

  function build(S, opts) {
    opts = opts || {};
    var clock = { m: 0, h: 0, d: 0, t: 0 };
    S.init({
      seed: opts.seed != null ? opts.seed : 29,
      hour: function () { return clock.h; },
      day: function () { return clock.d; },
      t: function () { return clock.t; }
    });
    S.WAKE = true;
    S.LAG = 4;

    ['SLEEP', 'WORK', 'CRAFT', 'TRIAL', 'WORSHIP', 'VIGIL', 'EAT', 'BUY', 'DEPART'].forEach(function (a) {
      S.activity({ id: a, indoor: a === 'SLEEP' });
    });

    ['hill_talei', 'iziz', 'tiguantin'].forEach(function (f) {
      S.faction({ id: f, name: f });
    });

    ['airuna', 'samarfera', 'uintarfera', 'nurzkeita'].forEach(function (id) {
      S.settlement({ id: id, faction: 'hill_talei', name: id });
    });
    S.settlement({ id: 'guari', faction: 'tiguantin', name: 'Guari' });

    if (opts.izaniBlockade) {
      S.relation({ a: 'hill_talei', b: 'iziz', stance: 'hostile', trade: 'closed' });
      S.relation({ b: 'hill_talei', a: 'iziz', stance: 'hostile', trade: 'closed' });
    } else {
      S.relation({ a: 'hill_talei', b: 'iziz', stance: 'friendly' });
    }
    if (opts.guariClosed) {
      S.relation({ a: 'hill_talei', b: 'tiguantin', stance: 'hostile', trade: 'closed' });
      S.relation({ b: 'hill_talei', a: 'tiguantin', stance: 'hostile', trade: 'closed' });
    } else {
      S.relation({ a: 'hill_talei', b: 'tiguantin', stance: 'friendly' });
    }

    S.org({ id: 'ausari_smiths', faction: 'hill_talei' });
    S.org({ id: 'ausari_herders', faction: 'hill_talei' });
    S.org({ id: 'izani_tallymen', faction: 'iziz' });
    S.org({ id: 'guari_smugglers', faction: 'tiguantin' });

    S.nav.layer('pedestrian', {
      nodes: [
        { id: 0, x: 0, y: 0, z: 0 },
        { id: 1, x: 80, y: 0, z: 0 },
        { id: 2, x: 160, y: 0, z: 0 }
      ],
      edges: [
        { id: 0, a: 0, b: 1, kind: 'ground', len: 80, w: 6 },
        { id: 1, a: 1, b: 2, kind: 'ground', len: 80, w: 6 }
      ]
    });

    S.port({ id: 'port_west_talia', x: 0, z: 0, layer: 'pedestrian', kind: 'road' });
    S.port({ id: 'port_north_nurzkeita', x: 160, z: 0, layer: 'pedestrian', kind: 'road' });

    // Airuna places across Forge Quarter, Valley Farms & Autumn Fairground
    S.place({ id: 'ai_forge_row', kind: 'ht_burdinola', x: 0, z: 0, settlement: 'airuna', district: 'Forge Quarter', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'ai_smith_home', kind: 'ht_baserri_hall', x: 0, z: 0, settlement: 'airuna', district: 'Forge Quarter', activities: { SLEEP: 12, VIGIL: 12 } });
    S.place({ id: 'ai_dairy_farm', kind: 'ht_txabola', x: 80, z: 0, settlement: 'airuna', district: 'Valley Farms', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'ai_farm_home', kind: 'ht_baserri_hall', x: 80, z: 0, settlement: 'airuna', district: 'Valley Farms', activities: { SLEEP: 16 } });
    S.place({ id: 'ai_wh', kind: 'warehouse', x: 80, z: 0, settlement: 'airuna', district: 'Valley Farms', activities: { WORK: 4, BUY: 10 } });
    S.place({ id: 'ht_fair_hall', kind: 'ht_fair_hall', x: 160, z: 0, settlement: 'airuna', district: 'Fairground', activities: { SLEEP: 10, WORSHIP: 40 } });
    S.place({ id: 'ht_sanctuary', kind: 'ht_sanctuary', x: 160, z: 0, settlement: 'airuna', district: 'Fairground', open: [5, 22], activities: { WORSHIP: 50, VIGIL: 50 } });
    S.place({ id: 'ai_fair_camp', kind: 'ht_camp', x: 160, z: 0, settlement: 'airuna', district: 'Fairground', closed: true, transient: true, activities: { SLEEP: 120 } });
    S.place({ id: 'ai_fair_market', kind: 'ht_pilgrim_market', x: 160, z: 0, settlement: 'airuna', district: 'Fairground', closed: true, activities: { BUY: 40 } });

    // Satellite settlements
    S.place({ id: 'sm_home', kind: 'ht_txabola', x: 0, z: 0, settlement: 'samarfera', activities: { SLEEP: 16 } });
    S.place({ id: 'sm_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'samarfera', activities: { WORK: 2 } });
    S.place({ id: 'ui_home', kind: 'ht_txabola', x: 0, z: 0, settlement: 'uintarfera', activities: { SLEEP: 16 } });
    S.place({ id: 'ui_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'uintarfera', activities: { WORK: 2 } });
    S.place({ id: 'nk_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'nurzkeita', activities: { WORK: 2 } });
    S.place({ id: 'gu_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'guari', activities: { WORK: 2 } });

    var GOODS = {
      cheese: {}, grain: {}, iron: {}, contraband_iron: {},
      salt: {}, wool: {}, cochineal: {}
    };
    ['airuna', 'samarfera', 'uintarfera', 'nurzkeita', 'guari'].forEach(function (st) {
      S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['cheese', 'grain'] } }, { settlement: st });
    });

    S.store('ai_wh', { kind: 'warehouse' });
    S.store('ai_fair_market', { kind: 'warehouse' });
    S.store('sm_wh', { kind: 'warehouse' });
    S.store('ui_wh', { kind: 'warehouse' });
    S.store('nk_wh', { kind: 'warehouse' });
    S.store('gu_wh', { kind: 'warehouse' });

    S.withEcon('airuna', function () {
      S.produce('ai_wh', 'grain', 2000);
      S.produce('ai_wh', 'cheese', 900);
      S.produce('ai_wh', 'wool', 400);
    });
    S.withEcon('samarfera', function () {
      S.produce('sm_wh', 'cheese', 600);
      S.produce('sm_wh', 'wool', 300);
    });
    S.withEcon('uintarfera', function () {
      S.produce('ui_wh', 'grain', 600);
      S.produce('ui_wh', 'cheese', 400);
    });

    S.recipe('ai_forge_row', { out: ['iron'], rate: 2 });
    S.recipe('ai_dairy_farm', { out: ['cheese'], rate: 2 });

    S.items({
      kinds: {
        cheese: { food: true, good: 'cheese', per: 1 },
        ausari_cheese: { cat: 'food', good: 'cheese' },
        bloom_iron_bar: { cat: 'good', good: 'iron' },
        smuggled_iron_ingot: { cat: 'artifact', good: 'contraband_iron' },
        talian_salt_sack: { cat: 'good', good: 'salt' },
        guari_cochineal: { cat: 'reagent', good: 'cochineal' }
      },
      free: ['VIGIL', 'WORSHIP']
    });
    S.shop('ai_wh', ['cheese']);

    S.money({ currencies: { talent: { name: 'Talent', talent: 1 } } });
    S.account({ id: 'treasury:airuna', owner: 'airuna', kind: 'treasury', currency: 'talent', settlement: 'airuna' });
    S.account({ id: 'treasury:samarfera', owner: 'samarfera', kind: 'treasury', currency: 'talent', settlement: 'samarfera' });
    S.account({ id: 'treasury:uintarfera', owner: 'uintarfera', kind: 'treasury', currency: 'talent', settlement: 'uintarfera' });
    S.account({ id: 'org:sanctuary', owner: 'ausari_herders', kind: 'guild', currency: 'talent', settlement: 'airuna' });
    S.account({ id: 'player:trader', owner: 'player', kind: 'player', currency: 'talent', settlement: 'airuna' });
    S.mint('treasury:samarfera', 2000, 'opening');
    S.mint('treasury:uintarfera', 2000, 'opening');
    S.mint('player:trader', 1500, 'opening');

    S.role({
      id: 'ai_smith', org: 'ausari_smiths', settlement: 'airuna',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      scheds: {
        work: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']],
        tally: [[0, 'SLEEP'], [6, 'VIGIL'], [22, 'SLEEP']]
      },
      when: { 'izani-tally-day': 'tally' }
    });
    S.role({
      id: 'ai_dairyer', org: 'ausari_herders', settlement: 'airuna',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      sched: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']]
    });
    S.role({ id: 'fair_herder', org: 'ausari_herders', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'guari_smuggler', org: 'guari_smugglers', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'izani_factor', org: 'izani_tallymen', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });

    S.actor({ id: 'smith1', role: 'ai_smith', home: 'ai_smith_home', work: 'ai_forge_row' });
    S.actor({ id: 'smith2', role: 'ai_smith', home: 'ai_smith_home', work: 'ai_forge_row' });
    S.actor({ id: 'dairyer1', role: 'ai_dairyer', home: 'ai_farm_home', work: 'ai_dairy_farm' });
    S.actor({ id: 'dairyer2', role: 'ai_dairyer', home: 'ai_farm_home', work: 'ai_dairy_farm' });
    S.actor({ id: 'trader', role: 'izani_factor', home: 'ht_fair_hall' });

    S.calendar({
      year: { yearD: 365, startDay: 0, solsticeDay: 350 },
      latitude: -21.0,
      windows: {
        'summer-pasture': [140, 170],
        'autumn-fair': [240, 246],
        'winter-pasture': [330, 360]
      },
      cycles: {
        'izani-tally-day': { periodD: 30, phase0: 0, spanD: 1 },
        'night-smuggle': { periodM: 1440, phase0: 1320, spanM: 240 }
      }
    });

    if (!opts.noObservance) {
      // Unregistered iron bloomeries close in Forge Quarter on Izani Tally Day; pastoral Valley Farms keep running
      S.observance({
        id: 'ai.izani-tally',
        window: 'izani-tally-day',
        settlement: 'airuna',
        district: 'Forge Quarter',
        forbidActs: ['CRAFT', 'WORK'],
        closeKinds: ['ht_burdinola'],
        holdRecipes: 'observance: izani-tally-day',
        roleSched: 'tally',
        banners: 'izani_tally',
        lamps: 0.35,
        priority: 100
      });
    }

    S.pilgrimage({
      id: 'ai.autumn_fair',
      to: 'airuna',
      faction: 'hill_talei',
      baseMult: opts.flatFair ? 0 : 0.12,
      leadDays: 0,
      windows: { 'autumn-fair': 6.0 },
      stayNights: [2, 3],
      partySize: [4, 5],
      lodging: {
        hostelKinds: ['ht_fair_hall'],
        overflowCamps: ['ai_fair_camp'],
        tentCap: 5
      },
      circuit: [
        { act: 'WORSHIP', kinds: ['ht_sanctuary'], weight: 1.0 }
      ],
      souvenirs: ['wool'],
      souvenirRate: 0.25,
      offering: { acct: 'org:sanctuary', currency: 'talent', perPersonDay: 2 },
      streams: [
        { id: 'samarfera_herders', fromSettlement: 'samarfera', basePerDay: 5, role: 'fair_herder' },
        { id: 'uintarfera_flocks', fromSettlement: 'uintarfera', basePerDay: 4, role: 'fair_herder' },
        { id: 'guari_smugglers', fromPort: 'port_north_nurzkeita', faction: 'tiguantin', basePerDay: 3, role: 'guari_smuggler' },
        { id: 'izani_iron_factors', fromPort: 'port_west_talia', faction: 'iziz', basePerDay: 4, role: 'izani_factor' }
      ]
    });

    S.pilgrimMarket({
      id: 'ai.fair_market',
      pilgrimage: 'ai.autumn_fair',
      settlement: 'airuna',
      place: 'ai_fair_market',
      minPilgrims: 10,
      currency: 'talent',
      hostAcct: 'treasury:airuna',
      treasuryTax: 0.10,
      pools: {
        samarfera_herders: [
          { id: 'cheese_wheel', cat: 'food', good: 'cheese', item: 'ausari_cheese', qty: [4, 6], price: 18, rarity: 1.0 }
        ],
        uintarfera_flocks: [
          { id: 'bloom_bar', cat: 'good', good: 'iron', item: 'bloom_iron_bar', qty: [2, 4], price: 50, rarity: 1.0 }
        ],
        izani_iron_factors: [
          { id: 'salt_sack', cat: 'good', good: 'salt', item: 'talian_salt_sack', qty: [3, 5], price: 22, rarity: 1.0 }
        ],
        guari_smugglers: [
          { id: 'cochineal', cat: 'reagent', good: 'cochineal', item: 'guari_cochineal', qty: [2, 4], price: 40, rarity: 1.0 },
          { id: 'smuggled_iron', cat: 'artifact', good: 'contraband_iron', item: 'smuggled_iron_ingot', qty: [1, 2], price: 130, rarity: 1.0, covert: true }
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

  root.AI_SIM = { build: build, stepMinutes: stepMinutes };
})(typeof window !== 'undefined' ? window : globalThis);
