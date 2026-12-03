/* ======================== Interior set: Noah's Regret (settlements/noahs-regret) ========================
   The Ancient mid-rises on the top deck of Noah's Regret, the grounded floating arcology of the Ring Sea, as Bloody
   Ruephus's pirates use them: the apartments and offices are BARRACKS, one office is the crew's MESS HALL, and the
   small laboratory (a reduced Reliquary) is RUEPHUS'S HEADQUARTERS. One item per def key of the build's deck buildings
   (settlements/noahs-regret/src/56-nr-anc-apt.js, 58-nr-anc-office.js, 60-nr-anc-lab.js); the mess hall is its own item
   (`nr-anc-office-lens-mess`, like the barracks office).
   Local frame = the builders': origin at the plot centre on the top deck, +z the front (the door side), metres. Each body
   is the GLAZING LINE of the building (the white ribbons, balconies and bookend towers outside it are not planned); the
   ground floor stands on a 0.3 m plinth and every storey is h + 0.25 (the slab) apart, the floors the builders draw.
   Furniture: the pirates furnish their captured Ancient towers with the bespoke Ring Sea Pirates set (`pirates`: Hooked-Sun
   sea-chest tables, tiered canvas hammock-berth racks, bronze lantaka & cutlass armory racks, coopered grog-puncheon
   counters, Bloody Ruephus's salvaged catamaran command-throne, hooded sulfur-lantern stands, prize-bullion steelyard
   tables, tarred rope-coil bollard seats, smuggler false-panel cabinets, and ship's-wheel wardroom tables), falling back
   through `post-apoc`, `scrap`, `islander`, and `generic`.

   ROOM KINDS this set adds (data for IX.PROGRAMS; a page that never loads this file never sees them):
     crew      a barracks room: three bunks/hammock-racks or more, a locker/cabinet, a lantaka weapon rack; seats & sea-chest table
     bunkroom  a crowded cabin: two hammock-berths and a sea-locker
     mess      the mess hall's room: a grog-puncheon servery counter, sea-chest tables, bollard seats, food stores
   sets/README.md says how an item is written.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect;
  const SEATS = IX.SEAT_TYPES, ITEM = IX.ITEM_ROLES, FOOD = IX.FOOD_ROLES, SURFACE = IX.SURFACE_GROUP;
  if (!IX.CULTURE_FAMILY.pirates) IX.CULTURE_FAMILY.pirates = ['post-apoc', 'scrap', 'islander', 'generic'];
  if (!IX.PROGRAMS.crew) {
    IX.PROGRAMS.crew = { require: [{ need: 'bunks', types: ['bed'], n: 3 }, { need: 'locker', types: ['storage'], roles: ITEM, n: 1 },
                                   { need: 'rack', types: ['rack', 'weapon'], n: 1 }],
      optional: [{ types: ['bed'], max: 5 }, { types: ['storage', 'workstation'], max: 3 }, { types: ['table'], max: 1 }, { types: SEATS, max: 2 },
                 { types: ['lamp'], max: 1 }, { types: ['banner', 'art'], max: 1 }, SURFACE],
      extra: 3.5 };
    IX.PROGRAMS.bunkroom = { require: [{ need: 'bunks', types: ['bed'], n: 2 }, { need: 'locker', types: ['storage'], roles: ITEM, n: 1 }],
      optional: [{ types: ['storage'], max: 1 }, { types: ['rack', 'weapon'], max: 1 }, { types: ['lamp'], max: 1 }, SURFACE],
      extra: 4 };
    IX.PROGRAMS.mess = { require: [{ need: 'servery', types: ['counter'], n: 1 }, { need: 'tables', types: ['table'], n: 2 },
                                   { need: 'seats', types: SEATS, n: 4 }, { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
      optional: [{ types: ['table'], max: 4 }, { types: SEATS, max: 10 }, { types: ['lamp', 'brazier'], max: 2 }, { types: ['storage', 'stack', 'rack', 'weapon'], max: 3 },
                 { types: ['banner', 'art'], max: 2 }, SURFACE],
      extra: 3 };
    IX.KIND_ALIAS.crew = ['barracks', 'dormitory', 'bedroom'];
    IX.KIND_ALIAS.bunkroom = ['barracks', 'dormitory', 'bedroom'];
    IX.KIND_ALIAS.mess = ['tavern', 'hall', 'kitchen', 'barracks'];
    IX.KIND_WEIGHT.crew = 1.6; IX.KIND_WEIGHT.bunkroom = 1.0; IX.KIND_WEIGHT.mess = 2.6;
  }
  const BARRACKS = ['dwelling-multi', 'military'], CIVIC = ['civic', 'military'];
  const PL = 0.3;   /* the plinth: the ground floor's top above the deck */
  IX.sets.add({ set: 'noahs-regret', title: "Noah's Regret: the Ancient mid-rises of the top deck, as Ruephus's pirates use them",
    culture: 'pirates', wealth: 0.45, items: [
    { key: 'nr-anc-apt-ribbon', name: 'Ribbon terrace (apartments; barracks)', culture: 'pirates', wealth: 0.42, types: BARRACKS, lot: [36, 16],
      bodies: [{ id: 'block', poly: rect(24, 12.4), y: PL, levels: 6, h: 3.1, wall: 0.25, roof: 'flat',
        doors: [{ at: [0, 6.2], w: 1.6 }, { at: [-7, -6.2], w: 1.2 }],
        program: [['crew', 'kitchen', 'crew'], ['crew', 'crew', 'crew'], ['crew', 'crew', 'crew'], ['crew', 'crew', 'crew'], ['crew', 'crew', 'crew'], ['crew', 'pir_prize_vault']] }],
      note: 'six storeys of apartments between two solid bookend towers; slung canvas hammock-berth racks, bronze lantaka racks, sea-chest tables and a galley/prize store' },
    { key: 'nr-anc-apt-drum', name: 'Drum tower (apartments; barracks)', culture: 'pirates', wealth: 0.42, types: BARRACKS, lot: [21, 21],
      bodies: [{ id: 'drum', poly: SH.circle(8.6, 8), y: PL, levels: 8, h: 3.1, wall: 0.25, roof: 'flat',
        doors: [{ at: [0, 7.95], w: 1.4 }],
        program: [['crew', 'kitchen']].concat([1, 2, 3, 4, 5, 6, 7].map(function () { return ['crew', 'crew']; })) }],
      note: 'eight storeys inside an octagonal glass drum fitted with tiered pirate hammock racks, rope-coil bollard stools and hooded sulfur lanterns' },
    { key: 'nr-anc-office-lens', name: 'Lens office (offices; barracks)', culture: 'pirates', wealth: 0.45, types: BARRACKS, lot: [30, 19],
      bodies: [{ id: 'office', poly: rect(24, 15), y: PL, levels: 5, h: 3.4, wall: 0.25, roof: 'flat',
        doors: [{ at: [0, 7.5], w: 2.0 }, { at: [6, -7.5], w: 1.2 }],
        program: [['crew', 'kitchen', 'pir_prize_vault'], ['crew', 'crew', 'crew'], ['crew', 'crew', 'crew'], ['crew', 'crew', 'crew'], ['crew', 'crew']] }],
      note: 'five office floors behind bowed Ancient glass converted to corsair berths, lantaka armouries and prize-bullion weighing rooms' },
    { key: 'nr-anc-office-lens-mess', name: 'Lens office (the mess hall)', like: 'nr-anc-office-lens', culture: 'pirates', wealth: 0.55, types: ['civic', 'tavern', 'military'],
      bodies: [{ id: 'office', poly: rect(24, 15), y: PL, levels: 5, h: 3.4, wall: 0.25, roof: 'flat',
        doors: [{ at: [0, 7.5], w: 2.0 }, { at: [6, -7.5], w: 1.2 }],
        program: [['mess', 'kitchen'], ['pir_corsair_mess', 'store'], ['crew', 'crew', 'crew'], ['crew', 'crew', 'crew'], ['crew', 'store']] }],
      residence: true, units: 1,
      note: 'the crew\'s mess: coopered grog-puncheon tavern counters, Hooked-Sun sea-chest tables, ship\'s-wheel wardroom tables and bollard seats below; hammock berths above' },
    { key: 'nr-anc-reliquary', name: "The small Reliquary (laboratory; Ruephus's headquarters)", culture: 'pirates', wealth: 0.88, types: CIVIC, lot: [44, 30],
      residence: true, units: 1,
      bodies: [{ id: 'reliquary', poly: SH.circle(12, 10), y: 0.5, levels: 3, h: 3.4, wall: 0.3, roof: 'flat',
        stair: { w: 1.0, riser: 0.19, tread: 0.26 },
        doors: [{ at: [0, 11.41], w: 2.0 }],
        program: [['pir_captain_cabin', 'kitchen', 'crew'], ['pir_prize_vault', 'bedroom', 'store'], ['pir_captain_cabin', 'bedroom', 'bedroom']] }],
      note: 'Bloody Ruephus\'s three-storey Reliquary headquarters: salvaged catamaran command-throne, ship\'s-wheel wardroom tables, prize-bullion steelyard assay room, smuggler false-panel sea-cabinets, lantaka armouries and officer cabins' }
  ] });
})(KratorInteriors);
