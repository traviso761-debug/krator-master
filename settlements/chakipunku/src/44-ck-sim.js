// Stage C4 Pure-Node Chakipunku Autumn Dasri Salt Fair, Oasis Double-Dark Hold,
// Uncustomed Pan-Salt/Date/Hide Barter & Dual-LOD SIM.ledger Sim
(function (root) {
  'use strict';

  function build(S, opts) {
    opts = opts || {};
    var clock = { m: 0, h: 0, d: 0, t: 0 };
    S.init({
      seed: opts.seed != null ? opts.seed : 59,
      hour: function () { return clock.h; },
      day: function () { return clock.d; },
      t: function () { return clock.t; }
    });
    S.WAKE = true;
    S.LAG = 4;

    ['SLEEP', 'WORK', 'CRAFT', 'TRIAL', 'WORSHIP', 'VIGIL', 'EAT', 'BUY', 'DEPART'].forEach(function (a) {
      S.activity({ id: a, indoor: a === 'SLEEP' });
    });

    ['tiguantin', 'dasri', 'yuni'].forEach(function (f) {
      S.faction({ id: f, name: f });
    });
    S.settlement({ id: 'chakipunku', faction: 'tiguantin', name: 'Chakipunku' });
    S.settlement({ id: 'guari', faction: 'tiguantin', name: 'Guari' });

    if (opts.dasriClosed) {
      S.relation({ a: 'tiguantin', b: 'dasri', stance: 'hostile', trade: 'closed' });
      S.relation({ b: 'tiguantin', a: 'dasri', stance: 'hostile', trade: 'closed' });
    } else {
      S.relation({ a: 'tiguantin', b: 'dasri', stance: 'friendly' });
    }

    S.org({ id: 'ck_nitre_guild', faction: 'tiguantin' });
    S.org({ id: 'dasri_caravaneers', faction: 'dasri' });
    S.org({ id: 'yuni_eastern_factors', faction: 'yuni' });

    S.nav.layer('pedestrian', {
      nodes: [
        { id: 0, x: 0, y: 0, z: 0 },
        { id: 1, x: 90, y: 0, z: 0 },
        { id: 2, x: 180, y: 0, z: 0 }
      ],
      edges: [
        { id: 0, a: 0, b: 1, kind: 'ground', len: 90, w: 6 },
        { id: 1, a: 1, b: 2, kind: 'ground', len: 90, w: 6 }
      ]
    });

    S.port({ id: 'port_east_dasri', x: 180, z: 0, layer: 'pedestrian', kind: 'road' });
    S.port({ id: 'port_se_w4', x: 180, z: 0, layer: 'pedestrian', kind: 'road' });

    // Chakipunku places: Guari Nitre Rim/Looms vs Always-Open Dasri Caravan Serai & Salt-Fair Maidan
    S.place({ id: 'ck_nitre_vats', kind: 'ck_nitre_yard', x: 0, z: 0, settlement: 'chakipunku', district: 'Nitre Rim', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'ck_nitre_cancha', kind: 'gu_cancha', x: 0, z: 0, settlement: 'chakipunku', district: 'Nitre Rim', activities: { SLEEP: 16, VIGIL: 16 } });
    S.place({ id: 'ck_serai_gate', kind: 'gu_workshop', x: 90, z: 0, settlement: 'chakipunku', district: 'Dasri Gate', open: [5, 22], activities: { WORK: 6, CRAFT: 6 } });
    S.place({ id: 'ck_serai_hostel', kind: 'ck_dasri_serai', x: 180, z: 0, settlement: 'chakipunku', district: 'Dasri Gate', activities: { SLEEP: 10 } });
    S.place({ id: 'ck_qollqa_wh', kind: 'warehouse', x: 90, z: 0, settlement: 'chakipunku', district: 'Oasis Town', activities: { WORK: 4, BUY: 10 } });
    S.place({ id: 'ck_huaca', kind: 'ck_salt_huaca', x: 90, z: 0, settlement: 'chakipunku', district: 'Oasis Town', open: [5, 22], activities: { WORSHIP: 50, VIGIL: 50 } });
    S.place({ id: 'ck_fair_camp', kind: 'ck_dasri_tent', x: 180, z: 0, settlement: 'chakipunku', district: 'Dasri Gate', closed: true, transient: true, activities: { SLEEP: 100 } });
    S.place({ id: 'ck_salt_fair_mkt', kind: 'ck_salt_market', x: 180, z: 0, settlement: 'chakipunku', district: 'Dasri Gate', closed: true, activities: { BUY: 40 } });

    S.place({ id: 'gu_home', kind: 'gu_cancha', x: 0, z: 0, settlement: 'guari', activities: { SLEEP: 16 } });
    S.place({ id: 'gu_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'guari', activities: { WORK: 2 } });

    var GOODS = { chuno: {}, saltpeter: {}, wool: {}, salt: {}, dates: {}, hides: {}, contraband_steel: {} };
    S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['chuno', 'dates'] } }, { settlement: 'chakipunku' });
    S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['chuno', 'dates'] } }, { settlement: 'guari' });

    S.store('ck_qollqa_wh', { kind: 'warehouse' });
    S.store('ck_salt_fair_mkt', { kind: 'warehouse' });
    S.store('gu_wh', { kind: 'warehouse' });

    S.withEcon('chakipunku', function () {
      S.produce('ck_qollqa_wh', 'chuno', 1400);
      S.produce('ck_qollqa_wh', 'saltpeter', 400);
      S.produce('ck_qollqa_wh', 'wool', 250);
    });
    S.withEcon('guari', function () {
      S.produce('gu_wh', 'chuno', 800);
      S.produce('gu_wh', 'wool', 250);
    });

    S.recipe('ck_nitre_vats', { out: ['saltpeter'], rate: 2 });
    S.recipe('ck_serai_gate', { out: ['wool'], rate: 2 });

    S.items({
      kinds: {
        chuno: { food: true, good: 'chuno', per: 1 },
        dasri_salt_block: { cat: 'good', good: 'salt' },
        dasri_date_bale: { cat: 'food', good: 'dates' },
        dasri_camel_hide: { cat: 'good', good: 'hides' },
        nitre_sack: { cat: 'good', good: 'saltpeter' },
        izani_smuggled_blade: { cat: 'artifact', good: 'contraband_steel' }
      },
      free: ['VIGIL', 'WORSHIP']
    });
    S.shop('ck_qollqa_wh', ['chuno']);

    S.money({ currencies: { talent: { name: 'Talent', talent: 1 } } });
    S.account({ id: 'treasury:chakipunku', owner: 'chakipunku', kind: 'treasury', currency: 'talent', settlement: 'chakipunku' });
    S.account({ id: 'treasury:guari', owner: 'guari', kind: 'treasury', currency: 'talent', settlement: 'guari' });
    S.account({ id: 'org:chaki_bench', owner: 'ck_nitre_guild', kind: 'guild', currency: 'talent', settlement: 'chakipunku' });
    S.account({ id: 'player:factor', owner: 'player', kind: 'player', currency: 'talent', settlement: 'chakipunku' });
    S.mint('treasury:guari', 1800, 'opening');
    S.mint('player:factor', 1500, 'opening');

    S.role({
      id: 'ck_nitre_worker', org: 'ck_nitre_guild', settlement: 'chakipunku',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      scheds: {
        work: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']],
        double_dark: [[0, 'SLEEP'], [6, 'VIGIL'], [22, 'SLEEP']]
      },
      when: { 'double-dark': 'double_dark' }
    });
    S.role({
      id: 'ck_serai_factor', org: 'dasri_caravaneers', settlement: 'chakipunku',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      sched: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']]
    });
    S.role({ id: 'caravan_dasri', org: 'dasri_caravaneers', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'caravan_guari', org: 'ck_nitre_guild', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'factor_yuni', org: 'yuni_eastern_factors', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });

    S.actor({ id: 'nitre1', role: 'ck_nitre_worker', home: 'ck_nitre_cancha', work: 'ck_nitre_vats' });
    S.actor({ id: 'nitre2', role: 'ck_nitre_worker', home: 'ck_nitre_cancha', work: 'ck_nitre_vats' });
    S.actor({ id: 'serai1', role: 'ck_serai_factor', home: 'ck_serai_hostel', work: 'ck_serai_gate' });
    S.actor({ id: 'serai2', role: 'ck_serai_factor', home: 'ck_serai_hostel', work: 'ck_serai_gate' });
    S.actor({ id: 'factor', role: 'caravan_dasri', home: 'ck_serai_hostel' });

    S.calendar({
      year: { yearD: 365, startDay: 0, solsticeDay: 350 },
      latitude: -18.5,
      cycles: {
        'double-dark': { periodD: 91, phase0: 0, spanD: 1 },
        'dasri-salt-fair': { periodD: 30, phase0: 8, spanD: 4 }
      }
    });

    if (!opts.noObservance) {
      S.observance({
        id: 'ck.double-dark-hold',
        window: 'double-dark',
        settlement: 'chakipunku',
        district: 'Nitre Rim',
        forbidActs: ['CRAFT', 'WORK'],
        closeKinds: ['ck_nitre_yard'],
        holdRecipes: 'observance: double-dark',
        roleSched: 'double_dark',
        banners: 'double_dark',
        lamps: 0.18,
        priority: 100
      });
    }

    S.pilgrimage({
      id: 'ck.autumn_salt_fair',
      to: 'chakipunku',
      faction: 'tiguantin',
      baseMult: opts.flatCaravan ? 0 : 0.14,
      leadDays: 0,
      windows: { 'dasri-salt-fair': 5.5 },
      stayNights: [2, 3],
      partySize: [4, 5],
      lodging: {
        hostelKinds: ['ck_dasri_serai'],
        overflowCamps: ['ck_fair_camp'],
        tentCap: 5
      },
      circuit: [
        { act: 'WORSHIP', kinds: ['ck_salt_huaca'], weight: 1.0 }
      ],
      souvenirs: ['wool'],
      souvenirRate: 0.25,
      offering: { acct: 'org:chaki_bench', currency: 'talent', perPersonDay: 2 },
      streams: [
        { id: 'dasri_camel', fromPort: 'port_east_dasri', faction: 'dasri', basePerDay: 7, role: 'caravan_dasri' },
        { id: 'guari_wool', fromSettlement: 'guari', basePerDay: 4, role: 'caravan_guari' },
        { id: 'yuni_smuggle', fromPort: 'port_se_w4', faction: 'yuni', basePerDay: 2, role: 'factor_yuni' }
      ]
    });

    S.pilgrimMarket({
      id: 'ck.salt_fair_exchange',
      pilgrimage: 'ck.autumn_salt_fair',
      settlement: 'chakipunku',
      place: 'ck_salt_fair_mkt',
      minPilgrims: 10,
      currency: 'talent',
      hostAcct: 'treasury:chakipunku',
      treasuryTax: 0.08,
      pools: {
        dasri_camel: [
          { id: 'pan_salt_block', cat: 'good', good: 'salt', item: 'dasri_salt_block', qty: [4, 6], price: 18, rarity: 1.0 },
          { id: 'date_bale', cat: 'food', good: 'dates', item: 'dasri_date_bale', qty: [3, 5], price: 22, rarity: 1.0 },
          { id: 'camel_hide', cat: 'good', good: 'hides', item: 'dasri_camel_hide', qty: [2, 4], price: 28, rarity: 1.0 }
        ],
        guari_wool: [
          { id: 'nitre_pack', cat: 'good', good: 'saltpeter', item: 'nitre_sack', qty: [2, 3], price: 32, rarity: 1.0 }
        ],
        yuni_smuggle: [
          { id: 'smuggled_steel', cat: 'artifact', good: 'contraband_steel', item: 'izani_smuggled_blade', qty: [1, 2], price: 110, rarity: 1.0, covert: true }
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

  root.CK_SIM = { build: build, stepMinutes: stepMinutes };
})(typeof window !== 'undefined' ? window : globalThis);
