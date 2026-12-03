// Stage Q4 Pure-Node Qoripata Silver-Smelting, Double-Dark Hold, Talia Caravan Fair & Covert Hill Talei Iron Sim
(function (root) {
  'use strict';

  function build(S, opts) {
    opts = opts || {};
    var clock = { m: 0, h: 0, d: 0, t: 0 };
    S.init({
      seed: opts.seed != null ? opts.seed : 41,
      hour: function () { return clock.h; },
      day: function () { return clock.d; },
      t: function () { return clock.t; }
    });
    S.WAKE = true;
    S.LAG = 4;

    ['SLEEP', 'WORK', 'CRAFT', 'TRIAL', 'WORSHIP', 'VIGIL', 'EAT', 'BUY', 'DEPART'].forEach(function (a) {
      S.activity({ id: a, indoor: a === 'SLEEP' });
    });

    ['tiguantin', 'iziz', 'hill_talei'].forEach(function (f) {
      S.faction({ id: f, name: f });
    });
    S.settlement({ id: 'qoripata', faction: 'tiguantin', name: 'Qoripata' });
    S.settlement({ id: 'guari', faction: 'tiguantin', name: 'Guari' });

    if (opts.izaniHostile) {
      S.relation({ a: 'tiguantin', b: 'iziz', stance: 'hostile', trade: 'closed' });
      S.relation({ b: 'tiguantin', a: 'iziz', stance: 'hostile', trade: 'closed' });
    } else {
      S.relation({ a: 'tiguantin', b: 'iziz', stance: 'friendly' });
    }
    if (opts.taleiClosed) {
      S.relation({ a: 'tiguantin', b: 'hill_talei', stance: 'hostile', trade: 'closed' });
      S.relation({ b: 'tiguantin', a: 'hill_talei', stance: 'hostile', trade: 'closed' });
    } else {
      S.relation({ a: 'tiguantin', b: 'hill_talei', stance: 'friendly' });
    }

    S.org({ id: 'qp_smelters', faction: 'tiguantin' });
    S.org({ id: 'qp_packers', faction: 'tiguantin' });
    S.org({ id: 'talia_merchants', faction: 'iziz' });
    S.org({ id: 'talei_iron_runners', faction: 'hill_talei' });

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

    S.port({ id: 'port_south_talia', x: 0, z: 0, layer: 'pedestrian', kind: 'road' });
    S.port({ id: 'port_west_nurzkeita', x: 160, z: 0, layer: 'pedestrian', kind: 'road' });

    // Qoripata places: Smelters Quarter vs Tollhouse Yard
    S.place({ id: 'qp_smelter_hearth', kind: 'qp_smelter_yard', x: 0, z: 0, settlement: 'qoripata', district: 'Smelters Quarter', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'qp_smelter_cancha', kind: 'gu_cancha', x: 0, z: 0, settlement: 'qoripata', district: 'Smelters Quarter', activities: { SLEEP: 16, VIGIL: 16 } });
    S.place({ id: 'qp_toll_packing', kind: 'gu_workshop', x: 80, z: 0, settlement: 'qoripata', district: 'Tollhouse Yard', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'qp_toll_home', kind: 'gu_cancha', x: 80, z: 0, settlement: 'qoripata', district: 'Tollhouse Yard', activities: { SLEEP: 16 } });
    S.place({ id: 'qp_qollqa_wh', kind: 'warehouse', x: 80, z: 0, settlement: 'qoripata', district: 'Tollhouse Yard', activities: { WORK: 4, BUY: 10 } });
    S.place({ id: 'qp_huaca', kind: 'qp_silver_huaca', x: 80, z: 0, settlement: 'qoripata', district: 'Guari Town', open: [5, 22], activities: { WORSHIP: 50, VIGIL: 50 } });
    S.place({ id: 'qp_caravan_hostel', kind: 'tollhouse', x: 160, z: 0, settlement: 'qoripata', district: 'Tollhouse Yard', activities: { SLEEP: 10 } });
    S.place({ id: 'qp_caravan_camp', kind: 'qp_camp', x: 160, z: 0, settlement: 'qoripata', district: 'Tollhouse Yard', closed: true, transient: true, activities: { SLEEP: 100 } });
    S.place({ id: 'qp_toll_market', kind: 'qp_pilgrim_market', x: 160, z: 0, settlement: 'qoripata', district: 'Tollhouse Yard', closed: true, activities: { BUY: 40 } });

    S.place({ id: 'gu_home', kind: 'gu_cancha', x: 0, z: 0, settlement: 'guari', activities: { SLEEP: 16 } });
    S.place({ id: 'gu_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'guari', activities: { WORK: 2 } });

    var GOODS = { chuno: {}, silver: {}, wool: {}, salt: {}, grain: {}, contraband_iron: {} };
    S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['chuno', 'grain'] } }, { settlement: 'qoripata' });
    S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['chuno', 'grain'] } }, { settlement: 'guari' });

    S.store('qp_qollqa_wh', { kind: 'warehouse' });
    S.store('qp_toll_market', { kind: 'warehouse' });
    S.store('gu_wh', { kind: 'warehouse' });

    S.withEcon('qoripata', function () {
      S.produce('qp_qollqa_wh', 'chuno', 1600);
      S.produce('qp_qollqa_wh', 'silver', 400);
      S.produce('qp_qollqa_wh', 'wool', 300);
    });
    S.withEcon('guari', function () {
      S.produce('gu_wh', 'chuno', 900);
      S.produce('gu_wh', 'wool', 300);
    });

    S.recipe('qp_smelter_hearth', { out: ['silver'], rate: 2 });
    S.recipe('qp_toll_packing', { out: ['wool'], rate: 2 });

    S.items({
      kinds: {
        chuno: { food: true, good: 'chuno', per: 1 },
        talian_salt_pack: { cat: 'good', good: 'salt' },
        izani_grain_bale: { cat: 'food', good: 'grain' },
        apu_sweat_plaque: { cat: 'artifact', good: 'silver' },
        hill_talei_iron_bar: { cat: 'artifact', good: 'contraband_iron' }
      },
      free: ['VIGIL', 'WORSHIP']
    });
    S.shop('qp_qollqa_wh', ['chuno']);

    S.money({ currencies: { talent: { name: 'Talent', talent: 1 } } });
    S.account({ id: 'treasury:qoripata', owner: 'qoripata', kind: 'treasury', currency: 'talent', settlement: 'qoripata' });
    S.account({ id: 'treasury:guari', owner: 'guari', kind: 'treasury', currency: 'talent', settlement: 'guari' });
    S.account({ id: 'org:silver_guild', owner: 'qp_smelters', kind: 'guild', currency: 'talent', settlement: 'qoripata' });
    S.account({ id: 'player:factor', owner: 'player', kind: 'player', currency: 'talent', settlement: 'qoripata' });
    S.mint('treasury:guari', 2000, 'opening');
    S.mint('player:factor', 1500, 'opening');

    S.role({
      id: 'qp_smelter', org: 'qp_smelters', settlement: 'qoripata',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      scheds: {
        work: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']],
        double_dark: [[0, 'SLEEP'], [6, 'VIGIL'], [22, 'SLEEP']]
      },
      when: { 'double-dark': 'double_dark' }
    });
    S.role({
      id: 'qp_packer', org: 'qp_packers', settlement: 'qoripata',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      sched: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']]
    });
    S.role({ id: 'caravan_talia', org: 'talia_merchants', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'caravan_guari', org: 'qp_packers', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'runner_talei', org: 'talei_iron_runners', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });

    S.actor({ id: 'smelter1', role: 'qp_smelter', home: 'qp_smelter_cancha', work: 'qp_smelter_hearth' });
    S.actor({ id: 'smelter2', role: 'qp_smelter', home: 'qp_smelter_cancha', work: 'qp_smelter_hearth' });
    S.actor({ id: 'packer1', role: 'qp_packer', home: 'qp_toll_home', work: 'qp_toll_packing' });
    S.actor({ id: 'packer2', role: 'qp_packer', home: 'qp_toll_home', work: 'qp_toll_packing' });
    S.actor({ id: 'factor', role: 'caravan_talia', home: 'qp_caravan_hostel' });

    S.calendar({
      year: { yearD: 365, startDay: 0, solsticeDay: 350 },
      latitude: -18.5,
      cycles: {
        'double-dark': { periodD: 91, phase0: 0, spanD: 1 },
        'talia-caravan': { periodD: 30, phase0: 8, spanD: 4 },
        'night-iron-run': { periodM: 1440, phase0: 1320, spanM: 180 }
      }
    });

    if (!opts.noObservance) {
      S.observance({
        id: 'qp.double-dark-hold',
        window: 'double-dark',
        settlement: 'qoripata',
        district: 'Smelters Quarter',
        forbidActs: ['CRAFT', 'WORK'],
        closeKinds: ['qp_smelter_yard'],
        holdRecipes: 'observance: double-dark',
        roleSched: 'double_dark',
        banners: 'double_dark',
        lamps: 0.15,
        priority: 100
      });
    }

    S.pilgrimage({
      id: 'qp.talia_caravan',
      to: 'qoripata',
      faction: 'tiguantin',
      baseMult: opts.flatCaravan ? 0 : 0.12,
      leadDays: 0,
      windows: { 'talia-caravan': 5.5 },
      stayNights: [2, 3],
      partySize: [4, 5],
      lodging: {
        hostelKinds: ['tollhouse'],
        overflowCamps: ['qp_caravan_camp'],
        tentCap: 5
      },
      circuit: [
        { act: 'WORSHIP', kinds: ['qp_silver_huaca'], weight: 1.0 }
      ],
      souvenirs: ['wool'],
      souvenirRate: 0.25,
      offering: { acct: 'org:silver_guild', currency: 'talent', perPersonDay: 2 },
      streams: [
        { id: 'talia_Merch', fromPort: 'port_south_talia', faction: 'iziz', basePerDay: 6, role: 'caravan_talia' },
        { id: 'guari_train', fromSettlement: 'guari', basePerDay: 4, role: 'caravan_guari' },
        { id: 'talei_smuggle', fromPort: 'port_west_nurzkeita', faction: 'hill_talei', basePerDay: 3, role: 'runner_talei' }
      ]
    });

    S.pilgrimMarket({
      id: 'qp.toll_exchange',
      pilgrimage: 'qp.talia_caravan',
      settlement: 'qoripata',
      place: 'qp_toll_market',
      minPilgrims: 10,
      currency: 'talent',
      hostAcct: 'treasury:qoripata',
      treasuryTax: 0.10,
      pools: {
        talia_Merch: [
          { id: 'salt_pack', cat: 'good', good: 'salt', item: 'talian_salt_pack', qty: [4, 6], price: 20, rarity: 1.0 },
          { id: 'grain_bale', cat: 'food', good: 'grain', item: 'izani_grain_bale', qty: [3, 5], price: 24, rarity: 1.0 }
        ],
        guari_train: [
          { id: 'silver_plaque', cat: 'artifact', good: 'silver', item: 'apu_sweat_plaque', qty: [1, 2], price: 85, rarity: 1.0 }
        ],
        talei_smuggle: [
          { id: 'talei_iron', cat: 'artifact', good: 'contraband_iron', item: 'hill_talei_iron_bar', qty: [1, 2], price: 120, rarity: 1.0, covert: true }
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

  root.QP_SIM = { build: build, stepMinutes: stepMinutes };
})(typeof window !== 'undefined' ? window : globalThis);
