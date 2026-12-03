// Stage V4 Pure-Node Tiguantin Viejo Cloud-Forest Terraces, History Monks Dig, Double-Dark Hold & Archive Relief Sim
// Reference: settlements/tiguantin-viejo/PLAN.md & openworld/LEY-LINES-SCOPE.md (tube_lesser_06 Archive + buried circle).
(function (root) {
  'use strict';

  function build(S, opts) {
    opts = opts || {};
    var clock = { m: 0, h: 0, d: 0, t: 0 };
    S.init({
      seed: opts.seed != null ? opts.seed : 61,
      hour: function () { return clock.h; },
      day: function () { return clock.d; },
      t: function () { return clock.t; }
    });
    S.WAKE = true;
    S.LAG = 4;

    ['SLEEP', 'WORK', 'CRAFT', 'TRIAL', 'WORSHIP', 'VIGIL', 'EAT', 'BUY', 'DEPART'].forEach(function (a) {
      S.activity({ id: a, indoor: a === 'SLEEP' });
    });

    ['tiguantin', 'longsong', 'hill_talei'].forEach(function (f) {
      S.faction({ id: f, name: f });
    });
    S.settlement({ id: 'tiguantin_viejo', faction: 'tiguantin', name: 'Tiguantin Viejo' });
    S.settlement({ id: 'guari', faction: 'tiguantin', name: 'Guari' });
    S.settlement({ id: 'umapampa', faction: 'tiguantin', name: 'Umapampa' });

    if (opts.taleiClosed) {
      S.relation({ a: 'tiguantin', b: 'hill_talei', stance: 'hostile', trade: 'closed' });
      S.relation({ b: 'tiguantin', a: 'hill_talei', stance: 'hostile', trade: 'closed' });
    } else {
      S.relation({ a: 'tiguantin', b: 'hill_talei', stance: 'friendly' });
    }
    S.relation({ a: 'tiguantin', b: 'longsong', stance: 'friendly' });

    S.org({ id: 'tv_monk_excavators', faction: 'longsong' });
    S.org({ id: 'tv_terrace_planters', faction: 'tiguantin' });
    S.org({ id: 'guari_drovers', faction: 'tiguantin' });
    S.org({ id: 'talei_runners', faction: 'hill_talei' });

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

    S.port({ id: 'port_east_guari', x: 0, z: 0, layer: 'pedestrian', kind: 'road' });
    S.port({ id: 'port_south_talei', x: 160, z: 0, layer: 'pedestrian', kind: 'road' });

    // Archive Dig Winch Camp (shutters on Double Dark) vs Cloud-Forest Tea Terraces
    S.place({ id: 'tv_archive_dig', kind: 'tv_winch_camp', x: 0, z: 0, settlement: 'tiguantin_viejo', district: 'Skylight Dig', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'tv_digger_home', kind: 'gu_cancha', x: 0, z: 0, settlement: 'tiguantin_viejo', district: 'Skylight Dig', activities: { SLEEP: 16, VIGIL: 16 } });
    S.place({ id: 'tv_tea_terrace', kind: 'gu_workshop', x: 80, z: 0, settlement: 'tiguantin_viejo', district: 'Cloud Terraces', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'tv_planter_home', kind: 'gu_cancha', x: 80, z: 0, settlement: 'tiguantin_viejo', district: 'Cloud Terraces', activities: { SLEEP: 16 } });
    S.place({ id: 'tv_qollqa_wh', kind: 'warehouse', x: 80, z: 0, settlement: 'tiguantin_viejo', district: 'Cloud Terraces', activities: { WORK: 4, BUY: 10 } });
    S.place({ id: 'tv_shrine', kind: 'shrine', x: 80, z: 0, settlement: 'tiguantin_viejo', district: 'Plaza', open: [5, 22], activities: { WORSHIP: 40, VIGIL: 40 } });
    S.place({ id: 'tv_hall_monks', kind: 'hall', x: 160, z: 0, settlement: 'tiguantin_viejo', district: 'Skylight Dig', activities: { SLEEP: 12 } });
    S.place({ id: 'tv_dig_camp', kind: 'tv_camp', x: 160, z: 0, settlement: 'tiguantin_viejo', district: 'Skylight Dig', closed: true, transient: true, activities: { SLEEP: 90 } });
    S.place({ id: 'tv_monk_exchange', kind: 'tv_pilgrim_market', x: 160, z: 0, settlement: 'tiguantin_viejo', district: 'Skylight Dig', closed: true, activities: { BUY: 36 } });

    S.place({ id: 'gu_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'guari', activities: { WORK: 2 } });
    S.place({ id: 'um_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'umapampa', activities: { WORK: 2 } });

    var GOODS = { grain: {}, tea: {}, vellum: {}, oil: {}, timber: {}, relics: {}, contraband_spirits: {} };
    ['tiguantin_viejo', 'guari', 'umapampa'].forEach(function (st) {
      S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['grain'] } }, { settlement: st });
    });

    S.store('tv_qollqa_wh', { kind: 'warehouse' });
    S.store('tv_monk_exchange', { kind: 'warehouse' });
    S.store('gu_wh', { kind: 'warehouse' });
    S.store('um_wh', { kind: 'warehouse' });

    S.withEcon('tiguantin_viejo', function () {
      S.produce('tv_qollqa_wh', 'grain', 1400);
      S.produce('tv_qollqa_wh', 'timber', 360);
    });
    S.withEcon('guari', function () {
      S.produce('gu_wh', 'grain', 1200);
      S.produce('gu_wh', 'oil', 240);
    });
    S.withEcon('umapampa', function () {
      S.produce('um_wh', 'grain', 800);
      S.produce('um_wh', 'vellum', 180);
    });

    S.recipe('tv_archive_dig', { out: ['vellum'], rate: 2 });
    S.recipe('tv_tea_terrace', { out: ['tea'], rate: 2 });

    S.items({
      kinds: {
        grain: { food: true, good: 'grain', per: 1 },
        cloud_tea_cake: { cat: 'good', good: 'tea' },
        monk_lantern_oil: { cat: 'reagent', good: 'oil' },
        archive_vellum_roll: { cat: 'good', good: 'vellum' },
        vault_capacitor_shard: { cat: 'artifact', good: 'relics' },
        talei_applejack_flask: { cat: 'artifact', good: 'contraband_spirits' }
      },
      free: ['VIGIL', 'WORSHIP']
    });
    S.shop('tv_qollqa_wh', ['grain']);

    S.money({ currencies: { talent: { name: 'Talent', talent: 1 } } });
    S.account({ id: 'treasury:tiguantin_viejo', owner: 'tiguantin_viejo', kind: 'treasury', currency: 'talent', settlement: 'tiguantin_viejo' });
    S.account({ id: 'org:archive', owner: 'tv_monk_excavators', kind: 'guild', currency: 'talent', settlement: 'tiguantin_viejo' });
    S.account({ id: 'player:novice', owner: 'player', kind: 'player', currency: 'talent', settlement: 'tiguantin_viejo' });
    S.mint('player:novice', 1600, 'opening');

    S.role({
      id: 'tv_digger', org: 'tv_monk_excavators', settlement: 'tiguantin_viejo',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      scheds: {
        work: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']],
        double_dark: [[0, 'SLEEP'], [6, 'VIGIL'], [22, 'SLEEP']]
      },
      when: { 'double-dark': 'double_dark' }
    });
    S.role({
      id: 'tv_planter', org: 'tv_terrace_planters', settlement: 'tiguantin_viejo',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      sched: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']]
    });
    S.role({ id: 'guari_drover', org: 'guari_drovers', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'monk_scribe', org: 'tv_monk_excavators', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'talei_porter', org: 'talei_runners', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });

    S.actor({ id: 'digger1', role: 'tv_digger', home: 'tv_digger_home', work: 'tv_archive_dig' });
    S.actor({ id: 'digger2', role: 'tv_digger', home: 'tv_digger_home', work: 'tv_archive_dig' });
    S.actor({ id: 'planter1', role: 'tv_planter', home: 'tv_planter_home', work: 'tv_tea_terrace' });
    S.actor({ id: 'planter2', role: 'tv_planter', home: 'tv_planter_home', work: 'tv_tea_terrace' });
    S.actor({ id: 'novice', role: 'monk_scribe', home: 'tv_hall_monks' });

    S.calendar({
      year: { yearD: 365, startDay: 0, solsticeDay: 350 },
      latitude: -17.0,
      cycles: {
        'double-dark': { periodD: 91, phase0: 0, spanD: 1 },
        'archive-relief': { periodD: 30, phase0: 7, spanD: 6 },
        'night-smuggle': { periodM: 1440, phase0: 1320, spanM: 240 }
      }
    });

    if (!opts.noObservance) {
      S.observance({
        id: 'tv.double-dark',
        window: 'double-dark',
        settlement: 'tiguantin_viejo',
        district: 'Skylight Dig',
        forbidActs: ['CRAFT', 'WORK'],
        closeKinds: ['tv_winch_camp'],
        holdRecipes: 'observance: double-dark',
        roleSched: 'double_dark',
        banners: 'double_dark',
        lamps: 0.25,
        priority: 100
      });
    }

    S.pilgrimage({
      id: 'tv.archive_relief',
      to: 'tiguantin_viejo',
      faction: 'tiguantin',
      baseMult: opts.flatFair ? 0 : 0.12,
      leadDays: 0,
      windows: { 'archive-relief': 6.0 },
      stayNights: [2, 3],
      partySize: [4, 5],
      lodging: { hostelKinds: ['hall'], overflowCamps: ['tv_dig_camp'], tentCap: 5 },
      circuit: [{ act: 'WORSHIP', kinds: ['shrine'], weight: 1.0 }],
      souvenirs: ['tea'],
      souvenirRate: 0.25,
      offering: { acct: 'org:archive', currency: 'talent', perPersonDay: 2 },
      streams: [
        { id: 'guari_train', fromSettlement: 'guari', basePerDay: 5, role: 'guari_drover' },
        { id: 'umapampa_monks', fromSettlement: 'umapampa', basePerDay: 4, role: 'monk_scribe' },
        { id: 'talei_smuggle', fromPort: 'port_south_talei', faction: 'hill_talei', basePerDay: 3, role: 'talei_porter' }
      ]
    });

    S.pilgrimMarket({
      id: 'tv.monk_exchange',
      pilgrimage: 'tv.archive_relief',
      settlement: 'tiguantin_viejo',
      place: 'tv_monk_exchange',
      minPilgrims: 10,
      currency: 'talent',
      hostAcct: 'treasury:tiguantin_viejo',
      treasuryTax: 0.10,
      pools: {
        guari_train: [
          { id: 'lantern_oil', cat: 'reagent', good: 'oil', item: 'monk_lantern_oil', qty: [3, 5], price: 28, rarity: 1.0 }
        ],
        umapampa_monks: [
          { id: 'vellum_roll', cat: 'good', good: 'vellum', item: 'archive_vellum_roll', qty: [2, 4], price: 42, rarity: 1.0 },
          { id: 'vault_shard', cat: 'artifact', good: 'relics', item: 'vault_capacitor_shard', qty: [1, 2], price: 165, rarity: 1.0, covert: true }
        ],
        talei_smuggle: [
          { id: 'applejack', cat: 'artifact', good: 'contraband_spirits', item: 'talei_applejack_flask', qty: [1, 2], price: 110, rarity: 1.0, covert: true }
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

  root.TV_SIM = { build: build, stepMinutes: stepMinutes };
})(typeof window !== 'undefined' ? window : globalThis);
