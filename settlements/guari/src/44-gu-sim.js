// Stage G7 Pure-Node Guari Capital Seasonal Double-Dark, Four-Benches Fair, Covert Spirits/Iron & Dual-LOD Sim
// Reference: settlements/guari/PLAN.md & core/simulation/PROPOSAL-GUARI-TALOVOLCI.md & Ruling #71 (alcohol prohibition in Guari).
(function (root) {
  'use strict';

  function build(S, opts) {
    opts = opts || {};
    var clock = { m: 0, h: 0, d: 0, t: 0 };
    S.init({
      seed: opts.seed != null ? opts.seed : 53,
      hour: function () { return clock.h; },
      day: function () { return clock.d; },
      t: function () { return clock.t; }
    });
    S.WAKE = true;
    S.LAG = 4;

    ['SLEEP', 'WORK', 'CRAFT', 'TRIAL', 'WORSHIP', 'VIGIL', 'EAT', 'BUY', 'DEPART'].forEach(function (a) {
      S.activity({ id: a, indoor: a === 'SLEEP' });
    });

    ['tiguantin', 'iziz', 'hill_talei', 'jimjam'].forEach(function (f) {
      S.faction({ id: f, name: f });
    });
    ['guari', 'qoripata', 'kallpamarca', 'chakipunku'].forEach(function (st) {
      S.settlement({ id: st, faction: 'tiguantin', name: st });
    });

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

    S.org({ id: 'gu_minters', faction: 'tiguantin' });
    S.org({ id: 'gu_weavers', faction: 'tiguantin' });
    S.org({ id: 'gu_caravanners', faction: 'tiguantin' });
    S.org({ id: 'talia_merchants', faction: 'iziz' });
    S.org({ id: 'talei_smugglers', faction: 'hill_talei' });

    S.nav.layer('pedestrian', {
      nodes: [
        { id: 0, x: 0, y: 0, z: 0 },
        { id: 1, x: 90, y: 0, z: 0 },
        { id: 2, x: 180, y: 0, z: 0 }
      ],
      edges: [
        { id: 0, a: 0, b: 1, kind: 'ground', len: 90, w: 8 },
        { id: 1, a: 1, b: 2, kind: 'ground', len: 90, w: 8 }
      ]
    });

    S.port({ id: 'port_south_qoripata', x: 0, z: 0, layer: 'pedestrian', kind: 'road' });
    S.port({ id: 'port_sw_furtxa', x: 180, z: 0, layer: 'pedestrian', kind: 'road' });

    // Capital places: Silver Assay Mint (shutters on Double Dark) vs Hatun Puna Textile Looms
    S.place({ id: 'gu_silver_mint', kind: 'gu_workshop', x: 0, z: 0, settlement: 'guari', district: 'Assay Mint', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'gu_minter_cancha', kind: 'gu_cancha', x: 0, z: 0, settlement: 'guari', district: 'Assay Mint', activities: { SLEEP: 16, VIGIL: 16 } });
    S.place({ id: 'gu_textile_looms', kind: 'gu_workshop', x: 90, z: 0, settlement: 'guari', district: 'Hatun Puna', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'gu_weaver_cancha', kind: 'gu_cancha', x: 90, z: 0, settlement: 'guari', district: 'Hatun Puna', activities: { SLEEP: 16 } });
    S.place({ id: 'gu_qollqa_wh', kind: 'warehouse', x: 90, z: 0, settlement: 'guari', district: 'Hatun Puna', activities: { WORK: 6, BUY: 12 } });
    S.place({ id: 'gu_huaca', kind: 'platform', x: 90, z: 0, settlement: 'guari', district: 'Four Benches Plaza', open: [5, 22], activities: { WORSHIP: 60, VIGIL: 60 } });
    S.place({ id: 'gu_tollhouse', kind: 'tollhouse', x: 180, z: 0, settlement: 'guari', district: 'South Gate', activities: { SLEEP: 12 } });
    S.place({ id: 'gu_caravan_camp', kind: 'gu_camp', x: 180, z: 0, settlement: 'guari', district: 'South Gate', closed: true, transient: true, activities: { SLEEP: 110 } });
    S.place({ id: 'gu_capital_market', kind: 'gu_pilgrim_market', x: 180, z: 0, settlement: 'guari', district: 'South Gate', closed: true, activities: { BUY: 45 } });

    S.place({ id: 'qp_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'qoripata', activities: { WORK: 2 } });
    S.place({ id: 'kp_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'kallpamarca', activities: { WORK: 2 } });
    S.place({ id: 'ck_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'chakipunku', activities: { WORK: 2 } });

    var GOODS = { chuno: {}, grain: {}, cloth: {}, silver: {}, charcoal: {}, honey: {}, salt: {}, contraband_iron: {}, contraband_spirits: {} };
    ['guari', 'qoripata', 'kallpamarca', 'chakipunku'].forEach(function (st) {
      S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['chuno', 'grain'] } }, { settlement: st });
    });

    S.store('gu_qollqa_wh', { kind: 'warehouse' });
    S.store('gu_capital_market', { kind: 'warehouse' });
    S.store('qp_wh', { kind: 'warehouse' });
    S.store('kp_wh', { kind: 'warehouse' });
    S.store('ck_wh', { kind: 'warehouse' });

    S.withEcon('guari', function () {
      S.produce('gu_qollqa_wh', 'chuno', 2400);
      S.produce('gu_qollqa_wh', 'grain', 1200);
    });
    S.withEcon('qoripata', function () {
      S.produce('qp_wh', 'chuno', 900);
      S.produce('qp_wh', 'silver', 180);
    });
    S.withEcon('kallpamarca', function () {
      S.produce('kp_wh', 'chuno', 800);
      S.produce('kp_wh', 'charcoal', 400);
    });
    S.withEcon('chakipunku', function () {
      S.produce('ck_wh', 'chuno', 600);
      S.produce('ck_wh', 'salt', 500);
    });

    S.recipe('gu_silver_mint', { out: ['silver'], rate: 2 });
    S.recipe('gu_textile_looms', { out: ['cloth'], rate: 2 });

    S.items({
      kinds: {
        chuno: { food: true, good: 'chuno', per: 1 },
        talian_salt_pack: { cat: 'good', good: 'salt' },
        qoripata_silver_bar: { cat: 'good', good: 'silver' },
        puna_charcoal_sack: { cat: 'good', good: 'charcoal' },
        apuhoney_jar: { cat: 'good', good: 'honey' },
        talei_smuggled_iron: { cat: 'artifact', good: 'contraband_iron' },
        izani_bootleg_brandy: { cat: 'artifact', good: 'contraband_spirits' }
      },
      free: ['VIGIL', 'WORSHIP']
    });
    S.shop('gu_qollqa_wh', ['chuno']);

    S.money({ currencies: { talent: { name: 'Talent', talent: 1 } } });
    S.account({ id: 'treasury:guari', owner: 'guari', kind: 'treasury', currency: 'talent', settlement: 'guari' });
    S.account({ id: 'treasury:qoripata', owner: 'qoripata', kind: 'treasury', currency: 'talent', settlement: 'qoripata' });
    S.account({ id: 'org:four_benches', owner: 'gu_minters', kind: 'guild', currency: 'talent', settlement: 'guari' });
    S.account({ id: 'player:factor', owner: 'player', kind: 'player', currency: 'talent', settlement: 'guari' });
    S.mint('treasury:qoripata', 2500, 'opening');
    S.mint('player:factor', 2200, 'opening');

    S.role({
      id: 'gu_minter', org: 'gu_minters', settlement: 'guari',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      scheds: {
        work: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']],
        double_dark: [[0, 'SLEEP'], [6, 'VIGIL'], [22, 'SLEEP']]
      },
      when: { 'double-dark': 'double_dark' }
    });
    S.role({
      id: 'gu_weaver', org: 'gu_weavers', settlement: 'guari',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      sched: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']]
    });
    S.role({ id: 'bench_trader', org: 'gu_caravanners', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'talia_trader', org: 'talia_merchants', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'talei_runner', org: 'talei_smugglers', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });

    S.actor({ id: 'minter1', role: 'gu_minter', home: 'gu_minter_cancha', work: 'gu_silver_mint' });
    S.actor({ id: 'minter2', role: 'gu_minter', home: 'gu_minter_cancha', work: 'gu_silver_mint' });
    S.actor({ id: 'weaver1', role: 'gu_weaver', home: 'gu_weaver_cancha', work: 'gu_textile_looms' });
    S.actor({ id: 'weaver2', role: 'gu_weaver', home: 'gu_weaver_cancha', work: 'gu_textile_looms' });
    S.actor({ id: 'factor', role: 'bench_trader', home: 'gu_tollhouse' });

    S.calendar({
      year: { yearD: 365, startDay: 0, solsticeDay: 350 },
      latitude: -17.2,
      cycles: {
        'double-dark': { periodD: 91, phase0: 0, spanD: 1 },
        'capital-fair': { periodD: 30, phase0: 8, spanD: 6 },
        'night-smuggle': { periodM: 1440, phase0: 1320, spanM: 240 }
      }
    });

    if (!opts.noObservance) {
      S.observance({
        id: 'gu.double-dark',
        window: 'double-dark',
        settlement: 'guari',
        district: 'Assay Mint',
        forbidActs: ['CRAFT', 'WORK'],
        closeKinds: ['gu_workshop'],
        holdRecipes: 'observance: double-dark',
        roleSched: 'double_dark',
        banners: 'double_dark',
        lamps: 0.15,
        priority: 100
      });
    }

    S.pilgrimage({
      id: 'gu.capital_fair',
      to: 'guari',
      faction: 'tiguantin',
      baseMult: opts.flatFair ? 0 : 0.12,
      leadDays: 0,
      windows: { 'capital-fair': 6.0 },
      stayNights: [2, 3],
      partySize: [4, 5],
      lodging: { hostelKinds: ['tollhouse'], overflowCamps: ['gu_caravan_camp'], tentCap: 5 },
      circuit: [{ act: 'WORSHIP', kinds: ['platform'], weight: 1.0 }],
      souvenirs: ['cloth'],
      souvenirRate: 0.25,
      offering: { acct: 'org:four_benches', currency: 'talent', perPersonDay: 2 },
      streams: [
        { id: 'qoripata_silver', fromSettlement: 'qoripata', basePerDay: 5, role: 'bench_trader' },
        { id: 'kallpamarca_charcoal', fromSettlement: 'kallpamarca', basePerDay: 4, role: 'bench_trader' },
        { id: 'talia_merch', fromPort: 'port_south_qoripata', faction: 'iziz', basePerDay: 5, role: 'talia_trader' },
        { id: 'talei_smuggle', fromPort: 'port_sw_furtxa', faction: 'hill_talei', basePerDay: 3, role: 'talei_runner' }
      ]
    });

    S.pilgrimMarket({
      id: 'gu.capital_market',
      pilgrimage: 'gu.capital_fair',
      settlement: 'guari',
      place: 'gu_capital_market',
      minPilgrims: 10,
      currency: 'talent',
      hostAcct: 'treasury:guari',
      treasuryTax: 0.10,
      pools: {
        qoripata_silver: [
          { id: 'silver_pack', cat: 'good', good: 'silver', item: 'qoripata_silver_bar', qty: [2, 4], price: 95, rarity: 1.0 }
        ],
        kallpamarca_charcoal: [
          { id: 'charcoal_sack', cat: 'good', good: 'charcoal', item: 'puna_charcoal_sack', qty: [4, 6], price: 18, rarity: 1.0 },
          { id: 'honey_jar', cat: 'good', good: 'honey', item: 'apuhoney_jar', qty: [2, 4], price: 32, rarity: 1.0 }
        ],
        talia_merch: [
          { id: 'salt_pack', cat: 'good', good: 'salt', item: 'talian_salt_pack', qty: [4, 6], price: 24, rarity: 1.0 },
          { id: 'bootleg_spirits', cat: 'artifact', good: 'contraband_spirits', item: 'izani_bootleg_brandy', qty: [1, 2], price: 140, rarity: 1.0, covert: true }
        ],
        talei_smuggle: [
          { id: 'talei_iron', cat: 'artifact', good: 'contraband_iron', item: 'talei_smuggled_iron', qty: [1, 3], price: 115, rarity: 1.0, covert: true }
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

  root.GU_SIM = { build: build, stepMinutes: stepMinutes };
})(typeof window !== 'undefined' ? window : globalThis);
