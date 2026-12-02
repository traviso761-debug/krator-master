// Stage U4 Pure-Node Seasonal, Liturgical Observance, Regional Pilgrim & Eastern Fair Market Simulation
// Reference: settlements/umapampa/PLAN.md §4 (double-bright 91 d, rust-cinder-approach 251 d x 14 d, double-dark 91 d,
// day-outside 365 d, companion-hour, district-scoped Umapampa-Pettai shuttering, 5 eastern/highland pilgrim streams,
// core/camp SE Maidan overflow, and causally stocked um.eastern_fairs SIM.pilgrimMarket).
(function (root) {
  'use strict';

  function build(S, opts) {
    opts = opts || {};
    var clock = { m: 0, h: 0, d: 0, t: 0 };
    S.init({
      seed: opts.seed != null ? opts.seed : 17,
      hour: function () { return clock.h; },
      day: function () { return clock.d; },
      t: function () { return clock.t; }
    });
    S.WAKE = true;
    S.LAG = 4;

    ['SLEEP', 'WORK', 'CRAFT', 'TRIAL', 'WORSHIP', 'VIGIL', 'EAT', 'BUY', 'DEPART'].forEach(function (a) {
      S.activity({ id: a, indoor: a === 'SLEEP' });
    });

    ['tiguantin', 'jimjam', 'izani', 'dasri', 'geomancer'].forEach(function (f) {
      S.faction({ id: f, name: f });
    });
    S.settlement({ id: 'umapampa', faction: 'tiguantin', name: 'Umapampa' });
    S.settlement({ id: 'kallpamarca', faction: 'tiguantin', name: 'Kallpamarca' });
    S.settlement({ id: 'chakipunku', faction: 'dasri', name: 'Chakipunku' });

    if (opts.dasriHostile) {
      S.relation({ a: 'tiguantin', b: 'dasri', stance: 'hostile', trade: 'closed' });
      S.relation({ b: 'tiguantin', a: 'dasri', stance: 'hostile', trade: 'closed' });
    } else {
      S.relation({ a: 'tiguantin', b: 'dasri', stance: 'friendly' });
    }
    if (opts.izaniHostile) {
      S.relation({ a: 'tiguantin', b: 'izani', stance: 'hostile', trade: 'closed' });
      S.relation({ b: 'tiguantin', a: 'izani', stance: 'hostile', trade: 'closed' });
    } else {
      S.relation({ a: 'tiguantin', b: 'izani', stance: 'friendly' });
    }
    S.relation({ a: 'tiguantin', b: 'geomancer', stance: 'friendly' });
    S.relation({ a: 'tiguantin', b: 'jimjam', stance: 'friendly' });

    S.org({ id: 'um_guari', faction: 'tiguantin' });
    S.org({ id: 'um_pettai', faction: 'jimjam' });
    S.org({ id: 'izani_scholars', faction: 'izani' });
    S.org({ id: 'dasri_caravan', faction: 'dasri' });
    S.org({ id: 'yuni_savants', faction: 'geomancer' });
    S.org({ id: 'jj_circuit', faction: 'jimjam' });

    S.nav.layer('pedestrian', {
      nodes: [
        { id: 0, x: 0, y: 0, z: 0 },
        { id: 1, x: 70, y: 0, z: 0 },
        { id: 2, x: 140, y: 0, z: 0 },
        { id: 3, x: 210, y: 0, z: 0 }
      ],
      edges: [
        { id: 0, a: 0, b: 1, kind: 'ground', len: 70, w: 6 },
        { id: 1, a: 1, b: 2, kind: 'ground', len: 70, w: 6 },
        { id: 2, a: 2, b: 3, kind: 'ground', len: 70, w: 6 }
      ]
    });

    S.port({ id: 'port_south_talia', x: 0, z: 0, layer: 'pedestrian', kind: 'road' });
    S.port({ id: 'port_east_chakipunku', x: 210, z: 0, layer: 'pedestrian', kind: 'road' });

    // Urban Places across Umapampa's districts
    S.place({ id: 'um_guari_cancha', kind: 'gu_cancha', x: 0, z: 0, settlement: 'umapampa', district: 'Guari Core', activities: { SLEEP: 16, REST: 16 } });
    S.place({ id: 'um_guari_loom', kind: 'gu_workshop', x: 70, z: 0, settlement: 'umapampa', district: 'Guari Core', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'um_guari_qollqa', kind: 'warehouse', x: 70, z: 0, settlement: 'umapampa', district: 'Guari Core', activities: { WORK: 4, BUY: 10 } });

    S.place({ id: 'um_pettai_home', kind: 'jj_puna_house', x: 140, z: 0, settlement: 'umapampa', district: 'Umapampa-Pettai', activities: { SLEEP: 16, REST: 16 } });
    S.place({ id: 'um_pettai_press', kind: 'jj_press_hall', x: 140, z: 0, settlement: 'umapampa', district: 'Umapampa-Pettai', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'um_dharmashala', kind: 'jj_dharmashala', x: 140, z: 0, settlement: 'umapampa', district: 'Umapampa-Pettai', activities: { SLEEP: 10 } });

    S.place({ id: 'um_vigil_hall', kind: 'jj_vigil_hall', x: 210, z: 0, settlement: 'umapampa', district: 'Sanctuary & Factors', open: [5, 22], activities: { WORSHIP: 60, VIGIL: 60 } });
    S.place({ id: 'um_observatory', kind: 'jj_observatory', x: 210, z: 0, settlement: 'umapampa', district: 'Sanctuary & Factors', open: [5, 23], activities: { WORSHIP: 30, VIGIL: 30, TRIAL: 12 } });
    S.place({ id: 'um_factor_talia', kind: 'jj_factor_house', x: 70, z: 0, settlement: 'umapampa', district: 'Sanctuary & Factors', activities: { SLEEP: 14 } });

    S.place({ id: 'um_camp_maidan', kind: 'jj_camp', x: 210, z: 0, settlement: 'umapampa', district: 'Maidan', closed: true, transient: true, activities: { SLEEP: 120 } });
    S.place({ id: 'um_maidan_fair', kind: 'um_pilgrim_market', x: 210, z: 0, settlement: 'umapampa', district: 'Maidan', closed: true, activities: { BUY: 40 } });

    // Satellite source settlements
    S.place({ id: 'kp_home', kind: 'gu_cancha', x: 0, z: 0, settlement: 'kallpamarca', activities: { SLEEP: 16 } });
    S.place({ id: 'kp_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'kallpamarca', activities: { WORK: 2 } });
    S.place({ id: 'ck_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'chakipunku', activities: { WORK: 2 } });

    // Economies & stocks
    var GOODS = {
      frostoat: {}, wool: {}, almanacs: {}, paper: {},
      salt: {}, dates: {}, oil: {}, wormwick: {}, instruments: {}, relics: {}
    };
    S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['frostoat'] } }, { settlement: 'umapampa' });
    S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['frostoat'] } }, { settlement: 'kallpamarca' });
    S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['dates', 'frostoat'] } }, { settlement: 'chakipunku' });

    S.store('um_guari_qollqa', { kind: 'warehouse' });
    S.store('um_maidan_fair', { kind: 'warehouse' });
    S.store('kp_wh', { kind: 'warehouse' });
    S.store('ck_wh', { kind: 'warehouse' });

    S.withEcon('umapampa', function () {
      S.produce('um_guari_qollqa', 'frostoat', 2000);
      S.produce('um_guari_qollqa', 'almanacs', 500);
    });
    S.withEcon('kallpamarca', function () {
      S.produce('kp_wh', 'frostoat', 900);
      S.produce('kp_wh', 'wool', 240);
    });
    S.withEcon('chakipunku', function () {
      S.produce('ck_wh', 'dates', 500);
      S.produce('ck_wh', 'salt', 500);
    });

    S.recipe('um_pettai_press', { out: ['almanacs'], rate: 2 });
    S.recipe('um_guari_loom', { out: ['wool'], rate: 2 });

    // Items & Currency
    S.items({
      kinds: {
        frostoat: { food: true, good: 'frostoat', per: 1 },
        talian_quadrant: { cat: 'tech', good: 'instruments' },
        rag_paper_ream: { cat: 'good', good: 'paper' },
        desert_pan_salt: { cat: 'good', good: 'salt' },
        dried_dates_bale: { cat: 'good', good: 'dates' },
        geomancer_stove_oil: { cat: 'reagent', good: 'oil' },
        drill_core_chart: { cat: 'tech', good: 'instruments' },
        spring_wormwick: { cat: 'reagent', good: 'wormwick' },
        hill_talei_blade: { cat: 'artifact', good: 'relics' },
        lacquer_astrolabe: { cat: 'tech', good: 'instruments' }
      },
      free: ['VIGIL', 'WORSHIP']
    });
    S.shop('um_guari_qollqa', ['frostoat']);

    S.money({ currencies: { talent: { name: 'Talent', talent: 1 } } });
    S.account({ id: 'treasury:umapampa', owner: 'umapampa', kind: 'treasury', currency: 'talent', settlement: 'umapampa' });
    S.account({ id: 'treasury:kallpamarca', owner: 'kallpamarca', kind: 'treasury', currency: 'talent', settlement: 'kallpamarca' });
    S.account({ id: 'org:sanctuary', owner: 'um_pettai', kind: 'guild', currency: 'talent', settlement: 'umapampa' });
    S.account({ id: 'player:traveler', owner: 'player', kind: 'player', currency: 'talent', settlement: 'umapampa' });
    S.mint('treasury:kallpamarca', 2000, 'opening');
    S.mint('player:traveler', 1500, 'opening');

    // Roles & Actors
    S.role({
      id: 'um_printer', org: 'um_pettai', settlement: 'umapampa',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      scheds: {
        work: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']],
        double_dark: [[0, 'SLEEP'], [6, 'VIGIL'], [22, 'SLEEP']]
      },
      when: { 'double-dark': 'double_dark', 'day-outside': 'double_dark' }
    });
    S.role({
      id: 'um_guari_weaver', org: 'um_guari', settlement: 'umapampa',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      sched: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']]
    });
    S.role({ id: 'stream_izani', org: 'izani_scholars', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'stream_dasri', org: 'dasri_caravan', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'stream_yuni', org: 'yuni_savants', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'stream_herder', org: 'um_guari', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'stream_apprentice', org: 'jj_circuit', sched: [[0, 'SLEEP'], [7, 'TRIAL'], [16, 'WORSHIP'], [20, 'SLEEP']] });

    S.actor({ id: 'printer1', role: 'um_printer', home: 'um_pettai_home', work: 'um_pettai_press' });
    S.actor({ id: 'printer2', role: 'um_printer', home: 'um_pettai_home', work: 'um_pettai_press' });
    S.actor({ id: 'weaver1', role: 'um_guari_weaver', home: 'um_guari_cancha', work: 'um_guari_loom' });
    S.actor({ id: 'weaver2', role: 'um_guari_weaver', home: 'um_guari_cancha', work: 'um_guari_loom' });
    S.actor({ id: 'traveler', role: 'stream_izani', home: 'um_factor_talia' });

    // Astronomical & Ceremonial Calendar
    S.calendar({
      year: { yearD: 365, startDay: 0, solsticeDay: 350 },
      latitude: -16.8,
      windows: { 'day-outside': [364, 365] },
      cycles: {
        'double-dark':           { periodD: 91, phase0: 0, spanD: 1 },
        'double-bright':         { periodD: 91, phase0: 45, spanD: 2 },
        'double-bright-fair':    { periodD: 91, phase0: 44, spanD: 4 },
        'rust-cinder-approach':  { periodD: 251, phase0: 10, spanD: 14 },
        'companion-hour':        { periodM: 1440, phase0: 1200, spanM: 120 }
      }
    });

    if (!opts.noObservance) {
      // Shuttering restricted to Umapampa-Pettai: Guari looms continue uninterrupted
      S.observance({
        id: 'um.double-dark-shutter',
        window: 'double-dark',
        settlement: 'umapampa',
        district: 'Umapampa-Pettai',
        forbidActs: ['CRAFT', 'WORK'],
        closeKinds: ['jj_press_hall'],
        holdRecipes: 'observance: double-dark',
        roleSched: 'double_dark',
        banners: 'double_dark',
        lamps: 0.15,
        priority: 100
      });
      S.observance({
        id: 'um.day-outside',
        window: 'day-outside',
        settlement: 'umapampa',
        district: 'Umapampa-Pettai',
        forbidActs: ['CRAFT', 'WORK'],
        holdRecipes: 'observance: day-outside',
        roleSched: 'double_dark',
        banners: 'day_outside',
        lamps: 0.25,
        priority: 95
      });
      S.observance({
        id: 'um.double-bright-vigil',
        window: 'double-bright',
        settlement: 'umapampa',
        openKinds: ['jj_vigil_hall', 'jj_observatory'],
        banners: 'double_bright',
        lamps: 1.0,
        priority: 80
      });
      S.observance({
        id: 'um.rust-cinder-trials',
        window: 'rust-cinder-approach',
        settlement: 'umapampa',
        openKinds: ['jj_observatory'],
        banners: 'rust_cinder',
        lamps: 0.9,
        priority: 75
      });
    }

    S.pilgrimage({
      id: 'um.eastern_pilgrims',
      to: 'umapampa',
      faction: 'tiguantin',
      baseMult: opts.flatFlood ? 0 : 0.15,
      leadDays: 0,
      windows: { 'double-bright-fair': 5.0, 'rust-cinder-approach': 6.0 },
      stayNights: [2, 3],
      partySize: [4, 5],
      lodging: {
        hostelKinds: ['jj_dharmashala'],
        overflowCamps: ['um_camp_maidan'],
        tentCap: 5
      },
      circuit: [
        { act: 'WORSHIP', kinds: ['jj_vigil_hall', 'jj_observatory'], weight: 1.0 }
      ],
      souvenirs: ['almanacs'],
      souvenirRate: 0.30,
      offering: { acct: 'org:sanctuary', currency: 'talent', perPersonDay: 2 },
      streams: [
        { id: 'izani_talia', fromPort: 'port_south_talia', faction: 'izani', basePerDay: 5, role: 'stream_izani', lodgePrefer: ['jj_factor_house'] },
        { id: 'dasri_desert', fromPort: 'port_east_chakipunku', faction: 'dasri', basePerDay: 4, role: 'stream_dasri' },
        { id: 'yuni_geomancers', fromPort: 'port_east_chakipunku', faction: 'geomancer', basePerDay: 3, role: 'stream_yuni' },
        { id: 'tiguantin_herders', fromSettlement: 'kallpamarca', basePerDay: 3, role: 'stream_herder' },
        { id: 'jj_apprentices', fromPort: 'port_south_talia', faction: 'jimjam', basePerDay: 2, role: 'stream_apprentice',
          circuitBoost: { kinds: ['jj_observatory'], mult: 3.5 } }
      ]
    });

    S.pilgrimMarket({
      id: 'um.eastern_fairs',
      pilgrimage: 'um.eastern_pilgrims',
      settlement: 'umapampa',
      place: 'um_maidan_fair',
      minPilgrims: 10,
      currency: 'talent',
      hostAcct: 'treasury:umapampa',
      treasuryTax: 0.10,
      pools: {
        izani_talia: [
          { id: 'quadrant', cat: 'tech', good: 'instruments', item: 'talian_quadrant', qty: [2, 4], price: 65, rarity: 1.0 },
          { id: 'rag_paper', cat: 'good', good: 'paper', item: 'rag_paper_ream', qty: [4, 6], price: 20, rarity: 1.0 }
        ],
        dasri_desert: [
          { id: 'pan_salt', cat: 'good', good: 'salt', item: 'desert_pan_salt', qty: [4, 6], price: 18, rarity: 1.0 },
          { id: 'dates_bale', cat: 'good', good: 'dates', item: 'dried_dates_bale', qty: [3, 5], price: 22, rarity: 1.0 }
        ],
        yuni_geomancers: [
          { id: 'stove_oil', cat: 'reagent', good: 'oil', item: 'geomancer_stove_oil', qty: [2, 4], price: 45, rarity: 1.0 },
          { id: 'core_chart', cat: 'tech', good: 'instruments', item: 'drill_core_chart', qty: [1, 2], price: 90, rarity: 1.0 }
        ],
        tiguantin_herders: [
          { id: 'wormwick', cat: 'reagent', good: 'wormwick', item: 'spring_wormwick', qty: [3, 5], price: 25, rarity: 1.0 },
          { id: 'talei_blade', cat: 'artifact', good: 'relics', item: 'hill_talei_blade', qty: [1, 1], price: 110, rarity: 1.0, covert: true }
        ],
        jj_apprentices: [
          { id: 'astrolabe', cat: 'tech', good: 'instruments', item: 'lacquer_astrolabe', qty: [1, 2], price: 75, rarity: 1.0 }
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

  root.UM_SIM = { build: build, stepMinutes: stepMinutes };
})(typeof window !== 'undefined' ? window : globalThis);
