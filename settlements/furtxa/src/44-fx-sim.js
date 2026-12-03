// Stage F4 Pure-Node Furtxa Crest Iron Works, Izani 30-day Tally Observance,
// Night Smuggler Exchange & Dual-LOD SIM.ledger Sim
(function (root) {
  'use strict';

  function build(S, opts) {
    opts = opts || {};
    var clock = { m: 0, h: 0, d: 0, t: 0 };
    S.init({
      seed: opts.seed != null ? opts.seed : 31,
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
    S.settlement({ id: 'furtxa', faction: 'hill_talei', name: 'Furtxa' });
    S.settlement({ id: 'airuna', faction: 'hill_talei', name: 'Airuna' });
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

    S.org({ id: 'fx_bloomery_guild', faction: 'hill_talei' });
    S.org({ id: 'fx_nuraghe_watch', faction: 'hill_talei' });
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

    S.port({ id: 'port_south_airuna', x: 0, z: 0, layer: 'pedestrian', kind: 'road' });
    S.port({ id: 'port_north_samarfera', x: 160, z: 0, layer: 'pedestrian', kind: 'road' });

    S.place({ id: 'fx_wind_bloomeries', kind: 'wind_bloomery', x: 0, z: 0, settlement: 'furtxa', district: 'Crest Bloomery', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'fx_smith_baserri', kind: 'ht_baserri', x: 0, z: 0, settlement: 'furtxa', district: 'Crest Bloomery', activities: { SLEEP: 16, VIGIL: 16 } });
    S.place({ id: 'fx_burdinola_forge', kind: 'forge', x: 80, z: 0, settlement: 'furtxa', district: 'Forge Plaza', open: [5, 22], activities: { WORK: 6, CRAFT: 6 } });
    S.place({ id: 'fx_nuraghe', kind: 'nuraghe', x: 80, z: 0, settlement: 'furtxa', district: 'Forge Plaza', activities: { SLEEP: 12, WORSHIP: 40 } });
    S.place({ id: 'fx_tally_store', kind: 'warehouse', x: 80, z: 0, settlement: 'furtxa', district: 'Forge Plaza', activities: { WORK: 4, BUY: 10 } });
    S.place({ id: 'fx_shrine', kind: 'shrine', x: 160, z: 0, settlement: 'furtxa', district: 'Forge Plaza', open: [5, 22], activities: { WORSHIP: 50, VIGIL: 50 } });
    S.place({ id: 'fx_drove_camp', kind: 'fair_tent', x: 160, z: 0, settlement: 'furtxa', district: 'Forge Plaza', closed: true, transient: true, activities: { SLEEP: 100 } });
    S.place({ id: 'fx_tally_market', kind: 'ht_pilgrim_market', x: 160, z: 0, settlement: 'furtxa', district: 'Forge Plaza', closed: true, activities: { BUY: 40 } });

    S.place({ id: 'ai_home', kind: 'ht_baserri', x: 0, z: 0, settlement: 'airuna', activities: { SLEEP: 16 } });
    S.place({ id: 'ai_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'airuna', activities: { WORK: 2 } });
    S.place({ id: 'gu_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'guari', activities: { WORK: 2 } });

    var GOODS = { grain: {}, cheese: {}, iron: {}, contraband_iron: {}, charcoal: {}, salt: {} };
    ['furtxa', 'airuna', 'guari'].forEach(function (st) {
      S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['grain', 'cheese'] } }, { settlement: st });
    });

    S.store('fx_tally_store', { kind: 'warehouse' });
    S.store('fx_tally_market', { kind: 'warehouse' });
    S.store('ai_wh', { kind: 'warehouse' });
    S.store('gu_wh', { kind: 'warehouse' });

    S.withEcon('furtxa', function () {
      S.produce('fx_tally_store', 'grain', 1200);
      S.produce('fx_tally_store', 'cheese', 600);
      S.produce('fx_tally_store', 'iron', 500);
      S.produce('fx_tally_store', 'charcoal', 450);
    });
    S.withEcon('airuna', function () {
      S.produce('ai_wh', 'grain', 1200);
      S.produce('ai_wh', 'cheese', 800);
    });
    S.withEcon('guari', function () {
      S.produce('gu_wh', 'grain', 800);
    });

    S.recipe('fx_wind_bloomeries', { out: ['iron'], rate: 2 });
    S.recipe('fx_burdinola_forge', { out: ['charcoal'], rate: 2 });

    S.items({
      kinds: {
        grain: { food: true, good: 'grain', per: 1 },
        iron_tally_bar: { cat: 'good', good: 'iron' },
        charcoal_load: { cat: 'good', good: 'charcoal' },
        izani_salt_sack: { cat: 'good', good: 'salt' },
        smuggled_bloom_ingot: { cat: 'artifact', good: 'contraband_iron' }
      },
      free: ['VIGIL', 'WORSHIP']
    });
    S.shop('fx_tally_store', ['grain']);

    S.money({ currencies: { talent: { name: 'Talent', talent: 1 } } });
    S.account({ id: 'treasury:furtxa', owner: 'furtxa', kind: 'treasury', currency: 'talent', settlement: 'furtxa' });
    S.account({ id: 'treasury:airuna', owner: 'airuna', kind: 'treasury', currency: 'talent', settlement: 'airuna' });
    S.account({ id: 'org:fx_smiths', owner: 'fx_bloomery_guild', kind: 'guild', currency: 'talent', settlement: 'furtxa' });
    S.account({ id: 'player:factor', owner: 'player', kind: 'player', currency: 'talent', settlement: 'furtxa' });
    S.mint('treasury:airuna', 1800, 'opening');
    S.mint('player:factor', 1500, 'opening');

    S.role({
      id: 'fx_bloomer', org: 'fx_bloomery_guild', settlement: 'furtxa',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      scheds: {
        work: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']],
        tally_vigil: [[0, 'SLEEP'], [6, 'VIGIL'], [22, 'SLEEP']]
      },
      when: { 'izani-tally-day': 'tally_vigil' }
    });
    S.role({
      id: 'fx_warden', org: 'fx_nuraghe_watch', settlement: 'furtxa',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      sched: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']]
    });
    S.role({ id: 'izani_tallyman', org: 'izani_tallymen', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'airuna_carter', org: 'fx_bloomery_guild', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'guari_smuggler', org: 'guari_smugglers', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });

    S.actor({ id: 'bloomer1', role: 'fx_bloomer', home: 'fx_smith_baserri', work: 'fx_wind_bloomeries' });
    S.actor({ id: 'bloomer2', role: 'fx_bloomer', home: 'fx_smith_baserri', work: 'fx_wind_bloomeries' });
    S.actor({ id: 'warden1', role: 'fx_warden', home: 'fx_nuraghe', work: 'fx_burdinola_forge' });
    S.actor({ id: 'warden2', role: 'fx_warden', home: 'fx_nuraghe', work: 'fx_burdinola_forge' });
    S.actor({ id: 'factor', role: 'izani_tallyman', home: 'fx_nuraghe' });

    S.calendar({
      year: { yearD: 365, startDay: 0, solsticeDay: 350 },
      latitude: -19.5,
      cycles: {
        'izani-tally-day': { periodD: 30, phase0: 0, spanD: 1 },
        'ore-convoy': { periodD: 30, phase0: 7, spanD: 4 }
      }
    });

    if (!opts.noObservance) {
      S.observance({
        id: 'fx.izani-tally-hold',
        window: 'izani-tally-day',
        settlement: 'furtxa',
        district: 'Crest Bloomery',
        forbidActs: ['CRAFT', 'WORK'],
        closeKinds: ['wind_bloomery'],
        holdRecipes: 'observance: izani-tally-day',
        roleSched: 'tally_vigil',
        banners: 'izani_tally',
        lamps: 0.25,
        priority: 100
      });
    }

    S.pilgrimage({
      id: 'fx.iron_convoy',
      to: 'furtxa',
      faction: 'hill_talei',
      baseMult: opts.flatConvoy ? 0 : 0.14,
      leadDays: 0,
      windows: { 'ore-convoy': 5.5 },
      stayNights: [2, 3],
      partySize: [4, 5],
      lodging: {
        hostelKinds: ['nuraghe'],
        overflowCamps: ['fx_drove_camp'],
        tentCap: 5
      },
      circuit: [
        { act: 'WORSHIP', kinds: ['shrine'], weight: 1.0 }
      ],
      souvenirs: ['iron'],
      souvenirRate: 0.25,
      offering: { acct: 'org:fx_smiths', currency: 'talent', perPersonDay: 2 },
      streams: [
        { id: 'airuna_train', fromSettlement: 'airuna', basePerDay: 7, role: 'airuna_carter' },
        { id: 'izani_factors', fromPort: 'port_south_airuna', faction: 'iziz', basePerDay: 3, role: 'izani_tallyman' },
        { id: 'guari_smugglers', fromPort: 'port_north_samarfera', faction: 'tiguantin', basePerDay: 2, role: 'guari_smuggler' }
      ]
    });

    S.pilgrimMarket({
      id: 'fx.tally_exchange',
      pilgrimage: 'fx.iron_convoy',
      settlement: 'furtxa',
      place: 'fx_tally_market',
      minPilgrims: 10,
      currency: 'talent',
      hostAcct: 'treasury:furtxa',
      treasuryTax: 0.08,
      pools: {
        airuna_train: [
          { id: 'charcoal_sack', cat: 'good', good: 'charcoal', item: 'charcoal_load', qty: [3, 5], price: 20, rarity: 1.0 },
          { id: 'iron_bar', cat: 'good', good: 'iron', item: 'iron_tally_bar', qty: [4, 6], price: 28, rarity: 1.0 }
        ],
        izani_factors: [
          { id: 'salt_sack', cat: 'good', good: 'salt', item: 'izani_salt_sack', qty: [2, 4], price: 24, rarity: 1.0 }
        ],
        guari_smugglers: [
          { id: 'smuggled_bloom', cat: 'artifact', good: 'contraband_iron', item: 'smuggled_bloom_ingot', qty: [1, 2], price: 115, rarity: 1.0, covert: true }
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

  root.FX_SIM = { build: build, stepMinutes: stepMinutes };
})(typeof window !== 'undefined' ? window : globalThis);
