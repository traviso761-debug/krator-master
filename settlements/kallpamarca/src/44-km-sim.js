// Stage K4 Pure-Node Kallpamarca Northern Bench Double-Dark Hold,
// Apu's Pasture Expedition Muster, Tower-Honey / Ragbark Charcoal / Smuggled Iron Exchange & Dual-LOD SIM.ledger Sim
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

    ['tiguantin', 'hill_talei'].forEach(function (f) {
      S.faction({ id: f, name: f });
    });
    S.settlement({ id: 'kallpamarca', faction: 'tiguantin', name: 'Kallpamarca' });
    S.settlement({ id: 'guari', faction: 'tiguantin', name: 'Guari' });

    if (opts.taleiClosed) {
      S.relation({ a: 'tiguantin', b: 'hill_talei', stance: 'hostile', trade: 'closed' });
      S.relation({ b: 'tiguantin', a: 'hill_talei', stance: 'hostile', trade: 'closed' });
    } else {
      S.relation({ a: 'tiguantin', b: 'hill_talei', stance: 'friendly' });
    }

    S.org({ id: 'km_charcoal_guild', faction: 'tiguantin' });
    S.org({ id: 'km_honey_keepers', faction: 'tiguantin' });
    S.org({ id: 'ausari_smugglers', faction: 'hill_talei' });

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

    S.port({ id: 'port_north_pasture', x: 180, z: 0, layer: 'pedestrian', kind: 'road' });
    S.port({ id: 'port_sw_viejo', x: 0, z: 0, layer: 'pedestrian', kind: 'road' });

    S.place({ id: 'km_charcoal_kiln', kind: 'km_charcoal_yard', x: 0, z: 0, settlement: 'kallpamarca', district: 'Charcoal Rim', open: [6, 18], activities: { CRAFT: 6, WORK: 6 } });
    S.place({ id: 'km_charcoal_cancha', kind: 'gu_cancha', x: 0, z: 0, settlement: 'kallpamarca', district: 'Charcoal Rim', activities: { SLEEP: 16, VIGIL: 16 } });
    S.place({ id: 'km_honey_vault', kind: 'km_honey_store', x: 90, z: 0, settlement: 'kallpamarca', district: 'Bench Town', open: [5, 22], activities: { WORK: 6, CRAFT: 6 } });
    S.place({ id: 'km_gate_hostel', kind: 'km_pasture_gate', x: 180, z: 0, settlement: 'kallpamarca', district: 'Pasture Gate', activities: { SLEEP: 10 } });
    S.place({ id: 'km_qollqa_wh', kind: 'warehouse', x: 90, z: 0, settlement: 'kallpamarca', district: 'Bench Town', activities: { WORK: 4, BUY: 10 } });
    S.place({ id: 'km_huaca', kind: 'km_northern_huaca', x: 90, z: 0, settlement: 'kallpamarca', district: 'Bench Town', open: [5, 22], activities: { WORSHIP: 50, VIGIL: 50 } });
    S.place({ id: 'km_muster_camp', kind: 'km_expedition_tent', x: 180, z: 0, settlement: 'kallpamarca', district: 'Pasture Gate', closed: true, transient: true, activities: { SLEEP: 110 } });
    S.place({ id: 'km_muster_mkt', kind: 'km_muster_market', x: 180, z: 0, settlement: 'kallpamarca', district: 'Pasture Gate', closed: true, activities: { BUY: 40 } });

    S.place({ id: 'gu_home', kind: 'gu_cancha', x: 0, z: 0, settlement: 'guari', activities: { SLEEP: 16 } });
    S.place({ id: 'gu_wh', kind: 'warehouse', x: 0, z: 0, settlement: 'guari', activities: { WORK: 2 } });

    var GOODS = { chuno: {}, charcoal: {}, honey: {}, wool: {}, iron_smuggled: {} };
    S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['chuno'] } }, { settlement: 'kallpamarca' });
    S.economy({ goods: GOODS, every: 60, meal: { per: 1, foods: ['chuno'] } }, { settlement: 'guari' });

    S.store('km_qollqa_wh', { kind: 'warehouse' });
    S.store('km_muster_mkt', { kind: 'warehouse' });
    S.store('gu_wh', { kind: 'warehouse' });

    S.withEcon('kallpamarca', function () {
      S.produce('km_qollqa_wh', 'chuno', 1800);
      S.produce('km_qollqa_wh', 'charcoal', 450);
      S.produce('km_qollqa_wh', 'honey', 220);
      S.produce('km_qollqa_wh', 'wool', 360);
    });
    S.withEcon('guari', function () {
      S.produce('gu_wh', 'chuno', 900);
      S.produce('gu_wh', 'wool', 300);
    });

    S.recipe('km_charcoal_kiln', { out: ['charcoal'], rate: 2 });
    S.recipe('km_honey_vault', { out: ['honey'], rate: 2 });

    S.items({
      kinds: {
        chuno: { food: true, good: 'chuno', per: 1 },
        ragbark_charcoal_sack: { cat: 'good', good: 'charcoal' },
        tower_honey_jar: { cat: 'good', good: 'honey' },
        cushion_wool_bale: { cat: 'good', good: 'wool' },
        contraband_iron_bloom: { cat: 'artifact', good: 'iron_smuggled' }
      },
      free: ['VIGIL', 'WORSHIP']
    });
    S.shop('km_qollqa_wh', ['chuno']);

    S.money({ currencies: { talent: { name: 'Talent', talent: 1 } } });
    S.account({ id: 'treasury:kallpamarca', owner: 'kallpamarca', kind: 'treasury', currency: 'talent', settlement: 'kallpamarca' });
    S.account({ id: 'treasury:guari', owner: 'guari', kind: 'treasury', currency: 'talent', settlement: 'guari' });
    S.account({ id: 'org:hanan_bench', owner: 'km_charcoal_guild', kind: 'guild', currency: 'talent', settlement: 'kallpamarca' });
    S.account({ id: 'player:warden', owner: 'player', kind: 'player', currency: 'talent', settlement: 'kallpamarca' });
    S.mint('treasury:guari', 1800, 'opening');
    S.mint('player:warden', 1500, 'opening');

    S.role({
      id: 'km_burner', org: 'km_charcoal_guild', settlement: 'kallpamarca',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      scheds: {
        work: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']],
        double_dark: [[0, 'SLEEP'], [6, 'VIGIL'], [22, 'SLEEP']]
      },
      when: { 'double-dark': 'double_dark' }
    });
    S.role({
      id: 'km_keeper', org: 'km_honey_keepers', settlement: 'kallpamarca',
      prefers: { WORK: { pin: 'work' }, CRAFT: { pin: 'work' }, SLEEP: { pin: 'home' } },
      sched: [[0, 'SLEEP'], [6, 'WORK'], [18, 'WORSHIP'], [21, 'SLEEP']]
    });
    S.role({ id: 'expedition_guari', org: 'km_charcoal_guild', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });
    S.role({ id: 'runner_talei', org: 'ausari_smugglers', sched: [[0, 'SLEEP'], [7, 'WORSHIP'], [20, 'SLEEP']] });

    S.actor({ id: 'burner1', role: 'km_burner', home: 'km_charcoal_cancha', work: 'km_charcoal_kiln' });
    S.actor({ id: 'burner2', role: 'km_burner', home: 'km_charcoal_cancha', work: 'km_charcoal_kiln' });
    S.actor({ id: 'keeper1', role: 'km_keeper', home: 'km_gate_hostel', work: 'km_honey_vault' });
    S.actor({ id: 'keeper2', role: 'km_keeper', home: 'km_gate_hostel', work: 'km_honey_vault' });
    S.actor({ id: 'warden', role: 'expedition_guari', home: 'km_gate_hostel' });

    S.calendar({
      year: { yearD: 365, startDay: 0, solsticeDay: 350 },
      latitude: -18.5,
      cycles: {
        'double-dark': { periodD: 91, phase0: 0, spanD: 1 },
        'pasture-muster': { periodD: 30, phase0: 8, spanD: 4 }
      }
    });

    if (!opts.noObservance) {
      S.observance({
        id: 'km.double-dark-hold',
        window: 'double-dark',
        settlement: 'kallpamarca',
        district: 'Charcoal Rim',
        forbidActs: ['CRAFT', 'WORK'],
        closeKinds: ['km_charcoal_yard'],
        holdRecipes: 'observance: double-dark',
        roleSched: 'double_dark',
        banners: 'double_dark',
        lamps: 0.18,
        priority: 100
      });
    }

    S.pilgrimage({
      id: 'km.pasture_expedition',
      to: 'kallpamarca',
      faction: 'tiguantin',
      baseMult: opts.flatMuster ? 0 : 0.14,
      leadDays: 0,
      windows: { 'pasture-muster': 5.5 },
      stayNights: [2, 3],
      partySize: [4, 5],
      lodging: {
        hostelKinds: ['km_pasture_gate'],
        overflowCamps: ['km_muster_camp'],
        tentCap: 5
      },
      circuit: [
        { act: 'WORSHIP', kinds: ['km_northern_huaca'], weight: 1.0 }
      ],
      souvenirs: ['wool'],
      souvenirRate: 0.25,
      offering: { acct: 'org:hanan_bench', currency: 'talent', perPersonDay: 2 },
      streams: [
        { id: 'guari_harvesters', fromSettlement: 'guari', basePerDay: 8, role: 'expedition_guari' },
        { id: 'pasture_scouts', fromPort: 'port_north_pasture', faction: 'tiguantin', basePerDay: 4, role: 'expedition_guari' },
        { id: 'talei_smugglers', fromPort: 'port_sw_viejo', faction: 'hill_talei', basePerDay: 2, role: 'runner_talei' }
      ]
    });

    S.pilgrimMarket({
      id: 'km.muster_exchange',
      pilgrimage: 'km.pasture_expedition',
      settlement: 'kallpamarca',
      place: 'km_muster_mkt',
      minPilgrims: 10,
      currency: 'talent',
      hostAcct: 'treasury:kallpamarca',
      treasuryTax: 0.08,
      pools: {
        guari_harvesters: [
          { id: 'charcoal_bundle', cat: 'good', good: 'charcoal', item: 'ragbark_charcoal_sack', qty: [4, 6], price: 18, rarity: 1.0 },
          { id: 'wool_bale', cat: 'good', good: 'wool', item: 'cushion_wool_bale', qty: [3, 5], price: 24, rarity: 1.0 }
        ],
        pasture_scouts: [
          { id: 'sealed_honey_jar', cat: 'good', good: 'honey', item: 'tower_honey_jar', qty: [2, 3], price: 36, rarity: 1.0 }
        ],
        talei_smugglers: [
          { id: 'smuggled_bloom', cat: 'artifact', good: 'iron_smuggled', item: 'contraband_iron_bloom', qty: [1, 2], price: 120, rarity: 1.0, covert: true }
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

  root.KM_SIM = { build: build, stepMinutes: stepMinutes };
})(typeof window !== 'undefined' ? window : globalThis);
