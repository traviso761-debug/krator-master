// Stage N4 Pure-Node Nurzkeita North-Gate Pass Daylight Izani Iron-Tally vs Night Mule-Smuggling Sim
(function (root) {
  'use strict';

  function build(S, opts) {
    opts = opts || {};
    var clock = { m: 0, h: 0, d: 0, t: 0 };
    S.init({
      seed: opts.seed != null ? opts.seed : 43,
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
    S.settlement({ id: 'nurzkeita', faction: 'hill_talei', name: 'Nurzkeita' });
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

    S.org({ id: 'nk_tally_clerks', faction: 'iziz' });
    S.org({ id: 'nk_gate_wardens', faction: 'hill_talei' });
    S.org({ id: 'guari_muleteers', faction: 'tiguantin' });

    S.nav.layer('pedestrian', {
      nodes: [{ id: 0, x: 0, y: 0, z: 0 }, { id: 1, x: 75, y: 0, z: 0 }, { id: 2, x: 150, y: 0, z: 0 }],
      edges: [{ id: 0, a: 0, b: 1, kind: 'ground', len: 75, w: 6 }, { id: 1, a: 1, b: 2, kind: 'ground', len: 75, w: 6 }]
    });
    S.port({ id: 'port_nw_talia', x: 0, z: 0, layer: 'pedestrian', kind: 'road' });
    S.port({ id: 'port_nne_guari', x: 150, z: 0, layer: 'pedestrian', kind: 'road' });

    S.place({ id: 'nk_talia_gate', kind: 'gatehouse', x: 0, z: 0, settlement: 'nurzkeita', district: 'Pass Saddle', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'nk_warden_baserri', kind: 'ht_baserri', x: 0, z: 0, settlement: 'nurzkeita', district: 'Pass Saddle', activities: { SLEEP: 16, VIGIL: 16 } });
    S.place({ id: 'nk_pass_forge', kind: 'forge', x: 150, z: 0, settlement: 'nurzkeita', district: 'Guari Gate', open: [5, 22], activities: { WORK: 6, CRAFT: 6 } });
    S.place({ id: 'nk_council_hall', kind: 'council', x: 75, z: 0, settlement: 'nurzkeita', district: 'Guari Gate', activities: { SLEEP: 14, WORSHIP: 40 } });
    S.place({ id: 'nk_wh', kind: 'warehouse', x: 75, z: 0, settlement: 'nurzkeita', district: 'Pass Saddle', activities: { WORK: 4, BUY: 10 } });
    S.place({ id: 'nk_shrine', kind: 'shrine', x: 150, z: 0, settlement: 'nurzkeita', district: 'Guari Gate', open: [5, 22], activities: { WORSHIP: 50, VIGIL: 50 } });
    S.place({ id: 'nk_drove_camp', kind: 'fair_tent', x: 150, z: 0, settlement: 'nurzkeita', district: 'Guari Gate', closed: true, transient: true, activities: { SLEEP: 100 } });
    S.place({ id: 'nk_pass_mkt', kind: 'ht_pilgrim_market', x: 150, z: 0, settlement: 'nurzkeita', district: 'Guari Gate', closed: true, activities: { BUY: 40 } });

    S.place({ id: 'gu_home', kind: 'gu_cancha', x: 0, z: 0, settlement: 'guari', activities: { SLEEP: 16 } });
    S.place({ id: 'gu_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'guari', activities: { WORK: 2 } });

    var GOODS = { grain: {}, cheese: {}, iron: {}, contraband_iron: {}, salt: {}, cochineal: {} };
    ['nurzkeita', 'guari'].forEach(function (st) {
      S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['grain', 'cheese'] } }, { settlement: st });
    });
    S.store('nk_wh', { kind: 'warehouse' });
    S.store('nk_pass_mkt', { kind: 'warehouse' });
    S.store('gu_wh', { kind: 'warehouse' });

    S.withEcon('nurzkeita', function () {
      S.produce('nk_wh', 'grain', 1200);
      S.produce('nk_wh', 'cheese', 700);
      S.produce('nk_wh', 'iron', 450);
    });
    S.withEcon('guari', function () {
      S.produce('gu_wh', 'grain', 800);
      S.produce('gu_wh', 'cochineal', 300);
    });

    S.recipe('nk_talia_gate', { out: ['iron'], rate: 2 });
    S.recipe('nk_pass_forge', { out: ['cheese'], rate: 2 });

    S.items({
      kinds: {
        grain: { food: true, good: 'grain', per: 1 },
        talia_salt_sack: { cat: 'good', good: 'salt' },
        guari_cochineal_cake: { cat: 'good', good: 'cochineal' },
        night_iron_ingot: { cat: 'artifact', good: 'contraband_iron' }
      },
      free: ['VIGIL', 'WORSHIP']
    });
    S.shop('nk_wh', ['grain']);

    S.money({ currencies: { talent: { name: 'Talent', talent: 1 } } });
    S.account({ id: 'treasury:nurzkeita', owner: 'nurzkeita', kind: 'treasury', currency: 'talent', settlement: 'nurzkeita' });
    S.account({ id: 'treasury:guari', owner: 'guari', kind: 'treasury', currency: 'talent', settlement: 'guari' });
    S.account({ id: 'org:nk_gate', owner: 'nk_gate_wardens', kind: 'guild', currency: 'talent', settlement: 'nurzkeita' });
    S.account({ id: 'player:warden', owner: 'player', kind: 'player', currency: 'talent', settlement: 'nurzkeita' });
    S.mint('treasury:guari', 1800, 'opening');
    S.mint('player:warden', 1500, 'opening');

    S.role({
      id: 'nk_smith', org: 'nk_gate_wardens', settlement: 'nurzkeita',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      scheds: {
        work: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']],
        tally_vigil: [[0, 'SLEEP'], [6, 'VIGIL'], [22, 'SLEEP']]
      },
      when: { 'izani-tally-day': 'tally_vigil' }
    });
    S.role({
      id: 'nk_chandler', org: 'nk_gate_wardens', settlement: 'nurzkeita',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      sched: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']]
    });
    S.role({ id: 'izani_factor', org: 'nk_tally_clerks', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'guari_mule', org: 'guari_muleteers', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });

    S.actor({ id: 'smith1', role: 'nk_smith', home: 'nk_warden_baserri', work: 'nk_talia_gate' });
    S.actor({ id: 'chandler1', role: 'nk_chandler', home: 'nk_council_hall', work: 'nk_pass_forge' });
    S.actor({ id: 'warden', role: 'izani_factor', home: 'nk_council_hall' });

    S.calendar({
      year: { yearD: 365, startDay: 0, solsticeDay: 350 },
      latitude: -19.0,
      cycles: {
        'izani-tally-day': { periodD: 30, phase0: 0, spanD: 1 },
        'pass-convoy': { periodD: 30, phase0: 6, spanD: 4 }
      }
    });

    if (!opts.noObservance) {
      S.observance({
        id: 'nk.izani-tally-hold',
        window: 'izani-tally-day',
        settlement: 'nurzkeita',
        district: 'Pass Saddle',
        forbidActs: ['CRAFT', 'WORK'],
        closeKinds: ['gatehouse'],
        holdRecipes: 'observance: izani-tally-day',
        roleSched: 'tally_vigil',
        banners: 'izani_tally',
        lamps: 0.25,
        priority: 100
      });
    }

    S.pilgrimage({
      id: 'nk.pass_caravan',
      to: 'nurzkeita',
      faction: 'hill_talei',
      baseMult: opts.flatPass ? 0 : 0.14,
      leadDays: 0,
      windows: { 'pass-convoy': 5.5 },
      stayNights: [2, 3],
      partySize: [4, 5],
      lodging: { hostelKinds: ['council'], overflowCamps: ['nk_drove_camp'], tentCap: 5 },
      circuit: [{ act: 'WORSHIP', kinds: ['shrine'], weight: 1.0 }],
      souvenirs: ['iron'],
      souvenirRate: 0.25,
      offering: { acct: 'org:nk_gate', currency: 'talent', perPersonDay: 2 },
      streams: [
        { id: 'talia_trains', fromPort: 'port_nw_talia', faction: 'iziz', basePerDay: 6, role: 'izani_factor' },
        { id: 'guari_mules', fromSettlement: 'guari', basePerDay: 6, role: 'guari_mule' }
      ]
    });

    S.pilgrimMarket({
      id: 'nk.pass_exchange',
      pilgrimage: 'nk.pass_caravan',
      settlement: 'nurzkeita',
      place: 'nk_pass_mkt',
      minPilgrims: 10,
      currency: 'talent',
      hostAcct: 'treasury:nurzkeita',
      treasuryTax: 0.08,
      pools: {
        talia_trains: [
          { id: 'salt_sack', cat: 'good', good: 'salt', item: 'talia_salt_sack', qty: [4, 6], price: 20, rarity: 1.0 }
        ],
        guari_mules: [
          { id: 'cochineal', cat: 'good', good: 'cochineal', item: 'guari_cochineal_cake', qty: [3, 5], price: 28, rarity: 1.0 },
          { id: 'night_iron', cat: 'artifact', good: 'contraband_iron', item: 'night_iron_ingot', qty: [1, 2], price: 110, rarity: 1.0, covert: true }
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

  root.NK_SIM = { build: build, stepMinutes: stepMinutes };
})(typeof window !== 'undefined' ? window : globalThis);
