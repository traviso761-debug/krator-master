/* ======================== Interior set: Hill Talei (kits/hill-talei/PLAN.md) ========================
   The interiors of the Hill Talei (Ausari, "the house-folk") of the south-western upland arm between
   the Guari and the Izani lowlands: Airuna ("the iron", ~7,500), Furtxa ("the forge"), Tumak ("the
   tombs"), the market villages (Samarfera, Nurzkeita, Uintarfera), the nuraghe tower-steadings, and
   the summer puna huts (txabola).

   STRICT CULTURAL & MATERIAL LAWS (kits/hill-talei/PLAN.md §3-6):
   - ZERO CLAY POTTERY: IX.CULTURE_FAMILY['hill-talei'] = [] isolates Hill Talei rooms from generic
     clay-pottery fallback sets so every room furnishes strictly from krator-master-furniture-hill-talei.js
     (19 masterwork pieces in dressed sandstone, granite, mortised oak/chestnut, smoky alder, painted
     timber, wrought iron, bronze, gold, ox-hide, wool, and wicker).
   - 100% pick-pool coverage across all 19 indoor/both htalei_* pieces:
       * Sacred & Divination: htalei_sacred_oxhide_altar, htalei_sacred_offering_table,
         htalei_sacred_seer_stool, htalei_landmark_warrior_stele, htalei_wall_sanflauara_lintel
       * Baserri & Tomb-Feast Seating: htalei_common_long_table, htalei_common_bench,
         htalei_sacred_ancestral_chair, htalei_court_banquet_couch, htalei_common_hearth_chain
       * Sleep, Kutxa & Artesa: htalei_common_box_bed, htalei_common_dowry_chest,
         htalei_common_kneading_trough
       * Burdinola Ironworks & Txabola Dairy: htalei_work_forge_bellows, htalei_work_anvil_quench,
         htalei_trade_iron_bloom_tally, htalei_work_cheese_press, htalei_common_cheese_rack
       * Herri Kirolak Rural Sports: htalei_sport_stones_and_log
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const r3 = function (v) { return Math.round(v * 1000) / 1000; };
  const pt = function (r) { return Math.round(Math.atan(r) * 100) / 100; };
  const SEATS = IX.SEAT_TYPES, ITEM = IX.ITEM_ROLES, FOOD = IX.FOOD_ROLES, SURFACE = IX.SURFACE_GROUP;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'], CIV = ['civic'];
  const HERDER = 0.34, HOUSE = 0.54, CIVIC = 0.74, LURTA = 0.86;

  /* Zero-clay isolation: keep Hill Talei rooms strictly on clay-free Ausari catalog pieces */
  IX.CULTURE_FAMILY['hill-talei'] = [];

  if (!IX.PROGRAMS.ht_baserri_hall) {
    const P = IX.PROGRAMS, A = IX.KIND_ALIAS, W = IX.KIND_WEIGHT;
    A.ht_baserri_hall = ['living', 'hall', 'kitchen'];
    A.ht_baserri_bedroom = ['bedroom', 'living'];
    A.ht_txabola = ['cottage', 'kitchen', 'living', 'bedroom'];
    A.ht_sanctuary = ['shrine', 'hall', 'audience'];
    A.ht_tomb_chamber = ['shrine', 'hall', 'bedroom'];
    A.ht_council_hall = ['hall', 'audience', 'committee'];
    A.ht_burdinola = ['smithy', 'workshop', 'store'];
    A.ht_iron_store = ['store', 'shop', 'workshop'];
    A.ht_fair_hall = ['hall', 'tavern', 'shop', 'barracks'];

    W.ht_baserri_hall = 1.7; W.ht_baserri_bedroom = 1.1; W.ht_txabola = 1.4;
    W.ht_sanctuary = 1.8; W.ht_tomb_chamber = 1.5; W.ht_council_hall = 2.0;
    W.ht_burdinola = 1.8; W.ht_iron_store = 1.1; W.ht_fair_hall = 1.8;

    /* Named stone baserri upper family hall: hearth & cauldron chain, chestnut refectory table, benches & ancestral chair, cheese rack, artesa kneading trough, Sanflauara lintel */
    P.ht_baserri_hall = {
      require: [
        { need: 'hearth', types: ['stove'], n: 1 },
        { need: 'table', types: ['table'], n: 1 },
        { need: 'seats', types: SEATS, n: 2 },
        { need: 'food', types: ['storage'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }
      ],
      optional: [
        { types: ['chair', 'seating'], max: 2 },
        { types: ['workstation'], max: 2 },
        { types: ['storage'], roles: ITEM, max: 1 },
        { types: ['art'], max: 2 },
        SURFACE
      ],
      extra: 5.5
    };

    /* Baserri sleeping chamber: carved box-bed, kutxa dowry chest, kline or bench, Sanflauara lintel */
    P.ht_baserri_bedroom = {
      require: [
        { need: 'bed', types: ['bed'], n: 1 },
        { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }
      ],
      optional: [
        { types: ['seating', 'chair', 'bench'], max: 2 },
        { types: ['art'], max: 1 }
      ],
      extra: 5.0
    };

    /* Summer puna herder's hut (txabola): hearth, box-bed, kutxa chest, smoky cheese rack, lever cheese press */
    P.ht_txabola = {
      require: [
        { need: 'bed', types: ['bed'], n: 1 },
        { need: 'hearth', types: ['stove'], n: 1 },
        { need: 'chest', types: ['storage'], roles: ITEM, n: 1 },
        { need: 'food', types: ['storage'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }
      ],
      optional: [
        { types: ['workstation'], max: 2 },
        { types: SEATS, max: 2 },
        { types: ['table'], max: 1 },
        { types: ['art'], max: 1 }
      ],
      extra: 4.8
    };

    /* Sanctuary of the Sun & Meri in Airuna: Cancho Roano ox-hide altar, offering table with bronze sheep-liver, Siarak curule stools, warrior stele, Sanflauara lintel */
    P.ht_sanctuary = {
      require: [
        { need: 'oxhide altar', types: ['altar'], n: 2 },
        { need: 'seer stools', types: ['chair'], n: 2 }
      ],
      optional: [
        { types: ['statue'], max: 2 },
        { types: ['seating', 'bench'], max: 3 },
        { types: ['art'], max: 2 }
      ],
      extra: 6.5
    };

    /* Rock-cut painted chamber tomb of Tumak: Etruscan kline banquet couches, ancestral chair, offering altar, warrior stele, kutxa chest */
    P.ht_tomb_chamber = {
      require: [
        { need: 'banquet couches', types: ['seating'], n: 2 },
        { need: 'offering table', types: ['altar'], n: 1 }
      ],
      optional: [
        { types: ['chair'], max: 1 },
        { types: ['statue'], max: 1 },
        { types: ['storage'], roles: ITEM, max: 1 },
        { types: ['art'], max: 2 }
      ],
      extra: 6.0
    };

    /* Council Hall of the House-Heads (where the Lurta is elected): ancestral seats, refectory tables, kline couches, benches, warrior stele */
    P.ht_council_hall = {
      require: [
        { need: 'council table', types: ['table'], n: 1 },
        { need: 'house-head seats', types: SEATS, n: 4 }
      ],
      optional: [
        { types: ['seating', 'chair', 'bench'], max: 4 },
        { types: ['altar'], max: 1 },
        { types: ['statue'], max: 2 },
        { types: ['stove'], max: 1 },
        { types: ['art'], max: 2 }
      ],
      extra: 6.0
    };

    /* Burdinola stream-side ironworks: twin concertina ox-hide forge bellows, iron-hooped stump anvil & quench trough, Iziz iron-bloom tally stacks */
    P.ht_burdinola = {
      require: [
        { need: 'forge bellows', types: ['workstation'], roles: ['forge'], n: 1 },
        { need: 'anvil and quench', types: ['workstation'], roles: ['anvil'], n: 1 }
      ],
      optional: [
        { types: ['stack'], max: 3 },
        { types: ['tool'], max: 1 },
        { types: ['bench'], max: 1 }
      ],
      extra: 6.0
    };

    /* Ground-storey forge-store / dairy cellar of a baserri or market house: iron tally bundles, cheese racks, cheese press, artesa */
    P.ht_iron_store = {
      require: [
        { need: 'iron or dairy stores', types: ['stack', 'storage'], n: 2 }
      ],
      optional: [
        { types: ['workstation'], max: 2 },
        { types: ['stack', 'storage'], max: 3 },
        { types: ['tool'], max: 1 },
        { types: ['art'], max: 1 }
      ],
      extra: 4.5
    };

    /* Autumn fair & market hall (Airuna, Samarfera, Nurzkeita, Uintarfera): refectory table, benches, hearth cauldron, harrijasotzaile lifting-stones & chopping log, iron & cheese stores */
    P.ht_fair_hall = {
      require: [
        { need: 'feast table', types: ['table'], n: 1 },
        { need: 'benches', types: ['bench', 'chair'], n: 2 },
        { need: 'rural sports gear', types: ['tool'], n: 1 }
      ],
      optional: [
        { types: ['stove'], max: 1 },
        { types: ['stack', 'storage'], max: 3 },
        { types: ['statue'], max: 1 },
        { types: ['art'], max: 2 }
      ],
      extra: 6.0
    };
  }

  /* Corbel-vaulted circular nuraghe room helper */
  function nuragheDrum(id, kind, r, y, h, doorA, doorW, wealth) {
    const ri = r3(r - 0.55);
    const sx = Math.sin(doorA || 0), cz = Math.cos(doorA || 0);
    return {
      id: id, kind: kind, wealth: wealth,
      poly: circle(ri, 10, 0, 0),
      y: r3(y), h: h,
      doors: [{ at: [r3(sx * ri), r3(cz * ri)], w: doorW || 0.95, swing: 'none' }]
    };
  }

  const L = [];
  const add = function (it) {
    if (!it.culture) it.culture = 'hill-talei';
    L.push(it);
    return it;
  };

  /* ---------------- 1. NAMED STONE HOUSES (BASERRI) & PASTORAL HUTS (TXABOLA) */
  add({
    key: 'ht_baserri_house', name: 'Ausari baserri named stone house', wealth: HOUSE, types: SF, lot: [15, 13],
    bodies: [{
      id: 'baserri', poly: rect(11.4, 9.4), y: 0.2,
      levels: [{ h: 2.85 }, { h: 2.95 }], wall: 0.42, roof: 'gable', pitch: pt(0.42),
      doors: [{ at: [0, 4.7], w: 1.25 }],
      program: [['ht_iron_store', 'ht_burdinola'], ['ht_baserri_hall', 'ht_baserri_bedroom']]
    }],
    note: 'broad two-storey drystone baserri under one low slab gable: iron-and-dairy store and workshop below, family hearth hall and box-bed chamber above under the carved Sanflauara house-name lintel'
  });

  add({
    key: 'ht_lurta_house', name: 'Etxe of the Lurta (Lord of the Year)', wealth: LURTA, types: SF.concat(CIV), lot: [20, 16],
    bodies: [{
      id: 'lurta_etxe', poly: rect(15.6, 11.6), y: 0.4,
      levels: [{ h: 3.4 }, { h: 3.2 }], wall: 0.45, roof: 'gable', pitch: pt(0.40),
      doors: [{ at: [0, 5.8], w: 1.5 }],
      program: [['ht_council_hall', 'ht_iron_store'], ['ht_baserri_hall', 'ht_baserri_bedroom', 'ht_baserri_bedroom']]
    }],
    note: 'great valley steading in Airuna: ground-floor house-head banquet and tribute store, upper hearth hall and carved box-bed suites'
  });

  add({
    key: 'ht_txabola_hut', name: 'Txabola summer shepherd hut on the puna', wealth: HERDER, types: SF, lot: [9, 8],
    bodies: [{
      id: 'txabola', poly: rect(6.6, 5.6), y: 0.15,
      levels: [{ h: 2.45 }], wall: 0.40, roof: 'gable', pitch: pt(0.46),
      doors: [{ at: [0.4, 2.8], w: 0.9 }],
      program: ['ht_txabola']
    }],
    note: 'corbelled slab-roofed summer stone hut reused each season by the same house: hearth cauldron, box-bed, kutxa, cheese press and smoky cheese racks'
  });

  add({
    key: 'ht_nuraghe_steading', name: 'Cyclopean nuraghe tower-steading', wealth: HOUSE, types: SF.concat(['military']), lot: [14, 14],
    rooms: [
      nuragheDrum('lower_corbel', 'ht_iron_store', 5.2, 0.2, 3.3, 0, 1.05, HOUSE),
      nuragheDrum('upper_corbel', 'ht_txabola', 4.6, 3.8, 2.9, 0, 0.95, HOUSE)
    ],
    note: 'truncated-cone cyclopean drystone tower guarding Furtxa and the passes: corbel-vaulted iron store below and clan dwelling above'
  });

  /* ---------------- 2. SANCTUARY, COUNCIL, BURDINOLA FORGES, FAIRS & PAINTED TOMBS */
  add({
    key: 'ht_airuna_sanctuary', name: 'Sanctuary of the Sun and Meri (Airuna)', wealth: LURTA, types: ['religious', 'civic'], lot: [22, 26],
    bodies: [{
      id: 'cella', poly: rect(13.6, 15.4, 0, -2.2), y: 1.1,
      levels: [{ h: 4.8 }], wall: 0.48, roof: 'gable', pitch: pt(0.52),
      doors: [{ at: [0, 5.5], w: 2.2 }],
      program: ['ht_sanctuary', 'ht_iron_store']
    }],
    note: 'Etruscan-style deep-porched temple in iron-red and charcoal painted timber over dressed ashlar: Cancho Roano ox-hide altar, bronze sheep-liver offering table, Siarak stools, warrior stele, and votive iron store'
  });

  add({
    key: 'ht_council_hall', name: 'Council Hall of the House-Heads (Airuna)', wealth: LURTA, types: CIV, lot: [24, 18],
    bodies: [{
      id: 'council', poly: rect(18.4, 11.8), y: 0.6,
      levels: [{ h: 4.4 }], wall: 0.45, roof: 'gable', pitch: pt(0.45),
      doors: [{ at: [0, 5.9], w: 1.8 }],
      program: ['ht_council_hall']
    }],
    note: 'spur-top assembly hall where the town and herder house-heads elect the Lurta and hold the autumn tribute feast'
  });

  add({
    key: 'ht_burdinola_forge', name: 'Burdinola stream-side bloomery forge-house', wealth: HOUSE, types: ['industry'], lot: [18, 14],
    bodies: [{
      id: 'forge_hall', poly: rect(13.8, 9.2), y: 0.15,
      levels: [{ h: 3.6 }], wall: 0.44, roof: 'gable', pitch: pt(0.48),
      doors: [{ at: [-2.0, 4.6], w: 1.6, swing: 'none' }, { at: [3.2, 4.6], w: 1.2 }],
      program: ['ht_burdinola', 'ht_iron_store']
    }],
    note: 'stream-side ironworks of Airuna and Furtxa: twin ox-hide forge bellows, iron-hooped stump anvil and granite quench trough, and bundled Iziz iron tally stores'
  });

  add({
    key: 'ht_market_hall', name: 'Drove-road market and fairground hall', wealth: CIVIC, types: ['market/shop', 'tavern/inn', 'civic'], residence: false, lot: [20, 15],
    bodies: [{
      id: 'fair_hall', poly: rect(15.2, 10.2), y: 0.25,
      levels: [{ h: 3.8 }], wall: 0.42, roof: 'gable', pitch: pt(0.44),
      doors: [{ at: [0, 5.1], w: 1.7 }],
      program: ['ht_fair_hall', 'ht_iron_store']
    }],
    note: 'permanent meeting hall at Samarfera, Nurzkeita and Uintarfera: feasting boards, harrijasotzaile lifting-stones and chopping logs, ewe-cheese racks and iron tallies'
  });

  add({
    key: 'ht_chamber_tomb', name: 'Tumak painted sandstone rock-cut chamber tomb', wealth: LURTA, types: ['funerary', 'religious'], lot: [12, 14],
    bodies: [{
      id: 'tomb_chamber', poly: rect(8.4, 9.6), y: 0,
      levels: [{ h: 3.1 }], wall: 0.50, roof: 'flat', windows: false,
      doors: [{ at: [0, 4.8], w: 1.2, swing: 'none' }],
      program: ['ht_tomb_chamber']
    }],
    note: 'cliff-cut necropolis chamber with house-name lintel over the door: Etruscan kline banquet couches, ancestral seat, offering table and Tartessian warrior stele'
  });

  IX.sets.add({ set: 'hill-talei', title: 'Hill Talei (Ausari): Baserri Steadings, Sanctuaries, Burdinola Forges & Cliff Tombs', culture: 'hill-talei', items: L });
})(KratorInteriors);
