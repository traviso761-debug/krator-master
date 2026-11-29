/* ======================== Interior set: the Kimr (kits/kimr) ========================
   The interiors of the Kimr pueblo kit (biomes/labyrinth/KIMR.md, kits/kimr/PLAN.md, LORE.md 6.24):
   `km-house` and its yard-width variants (`km-house#1`, `km-house#2`) in the builder's exact local frame
   (origin at the site centre on the ground, +z the front; the rock plinth rises `rock.h` above y = 0,
   the stepped U-plan adobe cells stand on the rock at `y = rock.h + r.y0`, and the sunken *Glib*-roofed
   `Rawnd` kiva stands below the rock's front-left foot at `y = 0`), plus standalone room items for the
   clan's specialized chambers (`km_rawnd`, `km_mask_house`, `km_hero_house`, `km_clan_home`,
   `km_corn_store`, `km_pottery_room`, `km_hide_workshop`, `km_funeral_cell`).

   STRICT MATERIAL LAW (KIMR.md section 4): ZERO metal, ZERO glass, ZERO coal, ZERO script, ZERO spirals.
   `IX.CULTURE_FAMILY.kimr = []` keeps every optional slot strictly within `krator-master-furniture-kimr.js`
   (22 pieces across poor, common, and court), and every `km_*` room kind requires only slots satisfied
   directly by `kimr` pieces so no fallback ever introduces metal.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const SEATS = IX.SEAT_TYPES, ITEM = IX.ITEM_ROLES, FOOD = IX.FOOD_ROLES, SURFACE = IX.SURFACE_GROUP;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  const POOR = 0.25, MID = 0.52, HERO = 0.85;

  /* Zero-metal isolation: never chain Kimr to generic/iron-bearing cultures. */
  IX.CULTURE_FAMILY.kimr = [];

  if (!IX.PROGRAMS.km_home) {
    const P = IX.PROGRAMS, A = IX.KIND_ALIAS, W = IX.KIND_WEIGHT;
    A.km_home = ['cottage', 'living', 'bedroom', 'kitchen', 'hall'];
    A.km_hero = ['hall', 'shrine', 'bedroom', 'living'];
    A.km_rawnd = ['shrine', 'hall'];
    A.km_mask_house = ['shrine', 'hall', 'store'];
    A.km_store = ['store', 'kitchen'];
    A.km_pottery = ['workshop', 'kitchen', 'store'];
    A.km_bier = ['shrine', 'hall'];
    W.km_home = 1.4; W.km_hero = 1.8; W.km_rawnd = 1.6; W.km_mask_house = 1.5;
    W.km_store = 1.0; W.km_pottery = 1.3; W.km_bier = 1.2;

    /* A matrilineal household's terrace room: hide pallet, dung hearth, coiled basket chest, olla/melyn food store */
    P.km_home = {
      require: [
        { need: 'bed', types: ['bed'], n: 1 },
        { need: 'hearth', types: ['stove'], n: 1 },
        { need: 'chest', types: ['storage'], roles: ITEM, n: 1 },
        { need: 'food', types: ['storage', 'vessel'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }
      ],
      optional: [
        { types: ['workstation'], max: 1 },
        { types: SEATS, max: 2 },
        { types: ['lamp'], max: 1 },
        { types: ['rack', 'weapon'], max: 1 },
        { types: ['art'], max: 2 },
        SURFACE
      ],
      extra: 4.5
    };

    /* The First Keepers' kaolin-washed upper room under the Awrog skull crest */
    P.km_hero = {
      require: [
        { need: 'bed', types: ['bed'], n: 1 },
        { need: 'throne', types: ['chair'], n: 1 },
        { need: 'chest', types: ['storage'], roles: ITEM, n: 1 },
        { need: 'food', types: ['storage', 'vessel'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }
      ],
      optional: [
        { types: ['weapon'], max: 1 },
        { types: ['board', 'art'], max: 2 },
        { types: ['shrine'], max: 1 },
        { types: ['lamp'], max: 2 }
      ],
      extra: 5
    };

    /* The sunken Rawnd kiva roofed with a Glib shell: hearth, tusker drum, mural/shrine, bone stools */
    P.km_rawnd = {
      require: [
        { need: 'shrine', types: ['shrine'], n: 1 },
        { need: 'hearth', types: ['stove'], n: 1 },
        { need: 'seats', types: SEATS, n: 2 }
      ],
      optional: [
        { types: ['art', 'board'], max: 3 },
        { types: ['lamp'], max: 2 },
        { types: ['vessel'], max: 1 }
      ],
      extra: 5
    };

    /* The Mask House where the Hirw masks, tally hides, and Ancestor ivory greatsword are kept */
    P.km_mask_house = {
      require: [
        { need: 'masks', types: ['rack'], n: 1 },
        { need: 'shrine', types: ['shrine'], n: 1 },
        { need: 'tally', types: ['board'], n: 1 }
      ],
      optional: [
        { types: ['weapon'], max: 2 },
        { types: ['storage'], roles: ITEM, max: 1 },
        { types: ['lamp'], max: 2 },
        { types: ['art'], max: 2 }
      ],
      extra: 5
    };

    /* Lower-storey corn, Melyn melon, and water-olla store */
    P.km_store = {
      require: [
        { need: 'food', types: ['storage', 'vessel'], roles: FOOD, anchors: ['floor', 'wall'], n: 2 },
        { need: 'baskets', types: ['storage'], roles: ITEM, n: 1 }
      ],
      optional: [
        { types: ['vessel'], max: 2 },
        { types: ['rack'], max: 1 },
        { types: ['workstation'], max: 1 }
      ],
      extra: 4.5
    };

    /* Coil-pottery, metate mealing, and hide-working room */
    P.km_pottery = {
      require: [
        { need: 'metate', types: ['workstation'], n: 1 },
        { need: 'hearth', types: ['stove'], n: 1 }
      ],
      optional: [
        { types: ['vessel', 'storage'], max: 3 },
        { types: ['rack'], max: 1 },
        { types: SEATS, max: 1 },
        { types: ['lamp'], max: 1 },
        SURFACE
      ],
      extra: 4.5
    };

    /* Bone-bier chamber before sky exposure on the mesa rim */
    P.km_bier = {
      require: [
        { need: 'bier', types: ['shrine'], n: 2 }
      ],
      optional: [
        { types: ['lamp'], max: 2 },
        { types: ['vessel'], max: 1 },
        { types: ['art'], max: 1 }
      ],
      extra: 5
    };
  }

  /* Inset a KPUEBLO cell's outer box [x0, x1, z0, z1] by 0.16 m adobe walls, keeping the front (+z) T-door on z1 */
  function pRoom(id, kind, x0, x1, z0, z1, y, doorX, wealth) {
    const w = 0.16, ix0 = +(x0 + w).toFixed(3), ix1 = +(x1 - w).toFixed(3);
    const iz0 = +(z0 + w).toFixed(3), iz1 = +(z1 - w).toFixed(3);
    const dx = Math.max(ix0 + 0.55, Math.min(ix1 - 0.55, doorX));
    return {
      id: id, kind: kind,
      poly: [[ix0, iz0], [ix1, iz0], [ix1, iz1], [ix0, iz1]],
      y: y, h: 2.46, wealth: wealth,
      doors: [{ at: [+dx.toFixed(3), iz1], w: 0.72, swing: 'none' }]
    };
  }

  function rawndRoom(cx, cz) {
    const r = 2.6;
    return {
      id: 'rawnd', kind: 'km_rawnd',
      poly: circle(r, 8, cx, cz),
      y: 0, h: 2.55, wealth: HERO,
      doors: [{ at: [cx, +(cz + r * Math.cos(Math.PI / 8)).toFixed(3)], w: 0.8, swing: 'none' }],
      fixtures: [{ id: 'kiva_ladder', kind: 'post', x: +(cx + 1.15).toFixed(3), z: +(cz + 1.05).toFixed(3), w: 0.42, d: 0.42, h: 2.45, reach: false }]
    };
  }

  const L = [];
  const add = function (it) {
    if (!it.culture) it.culture = 'kimr';
    L.push(it);
    return it;
  };

  /* ---------------- 1. THE KIT DEF: km-house (variants 0, 1, 2 from kits/kimr/src/44-km-plan.js & 46-km-draw.js) */
  add({
    key: 'km-house', name: "Kimr: a clan's pueblo on its rock", wealth: MID, types: MF, units: 6, lot: [46.42, 47.92],
    rooms: [
      pRoom('b1_1', 'km_home', -10.857, -6.514, -13.95, -9.35, 10.59, -8.409, MID),
      pRoom('b1_2', 'km_store', -6.514, -2.171, -13.95, -9.35, 10.59, -3.117, POOR),
      pRoom('b1_3', 'km_home', -2.171, 2.171, -13.95, -9.35, 10.59, 0.948, MID),
      pRoom('b1_4', 'km_pottery', 2.171, 6.514, -13.95, -9.35, 10.59, 3.843, MID),
      pRoom('b1_5', 'km_home', 6.514, 10.857, -13.95, -9.35, 10.59, 8.921, MID),
      pRoom('b1_6', 'km_store', 10.857, 15.2, -13.95, -9.35, 10.59, 14.19, POOR),
      pRoom('b2_1', 'km_home', -10.857, -6.514, -18.55, -13.95, 13.19, -9.357, MID),
      pRoom('b2_2', 'km_mask_house', -6.514, -2.171, -18.55, -13.95, 13.19, -5.246, HERO),
      pRoom('hero', 'km_hero', -2.171, 2.171, -18.55, -13.95, 13.19, 0.399, HERO),
      pRoom('b2_4', 'km_home', 2.171, 6.514, -18.55, -13.95, 13.19, 4.854, MID),
      pRoom('b2_5', 'km_home', 6.514, 10.857, -18.55, -13.95, 13.19, 9.101, MID),
      rawndRoom(-13.7, 19.128)
    ],
    note: 'variant 0 (12 m yard, rock h 7.99 m): the terrace-door household rooms, corn/melon stores, Mask House, kaolin-washed hero house under the Awrog crest, and sunken Glib-shell Rawnd kiva below the rock; blind hatch-only ground cells and mammoth-bone korl pen are left out'
  });

  add({
    key: 'km-house#1', name: "Kimr: a clan's pueblo on its rock (variant 2: 14 m yard)", wealth: MID, types: MF, units: 6, lot: [46.42, 47.92],
    rooms: [
      pRoom('b1_1', 'km_home', -12.15, -8.1, -13.95, -9.35, 11.48, -10.41, MID),
      pRoom('b1_2', 'km_store', -8.1, -4.05, -13.95, -9.35, 11.48, -6.418, POOR),
      pRoom('b1_3', 'km_home', -4.05, 0, -13.95, -9.35, 11.48, -1.514, MID),
      pRoom('b1_4', 'km_pottery', 0, 4.05, -13.95, -9.35, 11.48, 1.135, MID),
      pRoom('b1_5', 'km_home', 4.05, 8.1, -13.95, -9.35, 11.48, 6.609, MID),
      pRoom('b1_6', 'km_store', 8.1, 12.15, -13.95, -9.35, 11.48, 10.785, POOR),
      pRoom('b2_1', 'km_home', -12.15, -8.1, -18.55, -13.95, 14.08, -10.748, MID),
      pRoom('b2_2', 'km_mask_house', -8.1, -4.05, -18.55, -13.95, 14.08, -6.675, HERO),
      pRoom('hero', 'km_hero', -4.05, 0, -18.55, -13.95, 14.08, -2.744, HERO),
      pRoom('b2_4', 'km_home', 0, 4.05, -18.55, -13.95, 14.08, 1.72, MID),
      pRoom('b2_5', 'km_home', 4.05, 8.1, -18.55, -13.95, 14.08, 6.251, MID),
      rawndRoom(-14.7, 19.315)
    ],
    note: 'variant 1 (14 m yard, rock h 8.88 m): stepped back-block rooms and sunken Rawnd kiva'
  });

  add({
    key: 'km-house#2', name: "Kimr: a clan's pueblo on its rock (variant 3: 16 m yard)", wealth: MID, types: MF, units: 6, lot: [46.42, 47.92],
    rooms: [
      pRoom('b1_1', 'km_home', -12.9, -8.6, -13.95, -9.35, 10.74, -10.841, MID),
      pRoom('b1_3', 'km_home', -4.3, 0, -13.95, -9.35, 10.74, -2.596, MID),
      pRoom('b1_4', 'km_pottery', 0, 4.3, -13.95, -9.35, 10.74, 2.469, MID),
      pRoom('b1_5', 'km_store', 4.3, 8.6, -13.95, -9.35, 10.74, 5.675, POOR),
      pRoom('b1_6', 'km_home', 8.6, 12.9, -13.95, -9.35, 10.74, 10.341, MID),
      pRoom('b2_1', 'km_home', -12.9, -8.6, -18.55, -13.95, 13.34, -10.963, MID),
      pRoom('b2_2', 'km_mask_house', -8.6, -4.3, -18.55, -13.95, 10.74, -5.484, HERO),
      pRoom('hero', 'km_hero', -4.3, 0, -18.55, -13.95, 13.34, -1.509, HERO),
      pRoom('b2_4', 'km_home', 0, 4.3, -18.55, -13.95, 13.34, 2.334, MID),
      pRoom('b2_5', 'km_home', 4.3, 8.6, -18.55, -13.95, 13.34, 7.031, MID),
      rawndRoom(-15.7, 19.159)
    ],
    note: 'variant 2 (16 m yard, rock h 8.14 m): stepped back-block rooms and sunken Rawnd kiva'
  });

  /* ---------------- 2. STANDALONE KIMR CLAN CHAMBERS (kits/kimr/PLAN.md §3-4) */
  add({
    key: 'km_rawnd', name: 'Rawnd: sunken Glib-shell kiva', wealth: HERO, types: ['religious', 'civic'], lot: [7.6, 7.6],
    rooms: [rawndRoom(0, 0)],
    note: 'half-sunk circular kiva roofed with a giant glyptodont shell: Hirw murals, tusker drum, sloth-fat lamp, dung hearth'
  });

  add({
    key: 'km_mask_house', name: "Mask House of the Keepers", wealth: HERO, types: ['religious', 'civic'], lot: [6.4, 6.2],
    bodies: [{
      id: 'masks', poly: rect(4.8, 4.6), y: 0.2, levels: [{ h: 2.6 }], wall: 0.28, roof: 'flat', windows: false,
      doors: [{ at: [0, 2.3], w: 0.72, swing: 'none' }], program: ['km_mask_house']
    }],
    note: 'blind adobe chamber keeping the Hirw spirit masks, the First Keepers\' turquoise-and-white-strip mask, tally hides, and Ancestor ivory greatsword'
  });

  add({
    key: 'km_hero_house', name: "First Keeper's kaolin house", wealth: HERO, types: SF, lot: [6.8, 6.4],
    bodies: [{
      id: 'hero', poly: rect(5.2, 4.8), y: 0.25, levels: [{ h: 2.65 }], wall: 0.28, roof: 'flat',
      doors: [{ at: [0.4, 2.4], w: 0.75, swing: 'none' }], program: ['km_hero']
    }],
    note: 'kaolin-washed upper terrace dwelling with the Awrog skull throne, hide pallet, coiled baskets, and Melyn stores'
  });

  add({
    key: 'km_clan_home', name: 'Matrilineal terrace room', wealth: MID, types: SF, lot: [6.0, 6.0],
    bodies: [{
      id: 'home', poly: rect(4.5, 4.5), y: 0.2, levels: [{ h: 2.5 }], wall: 0.26, roof: 'flat',
      doors: [{ at: [0, 2.25], w: 0.72, swing: 'none' }], program: ['km_home']
    }],
    note: 'a daughter\'s adobe room: mammoth-fleece pallet, dung-cake hearth, three-bin metate, Dol rafter bar, coiled baskets, olla stand'
  });

  add({
    key: 'km_corn_store', name: 'Blind ground-storey corn and Melyn store', wealth: POOR, types: ['farm', 'industry'], lot: [5.6, 5.6],
    bodies: [{
      id: 'store', poly: rect(4.2, 4.2), y: 0.15, levels: [{ h: 2.4 }], wall: 0.28, roof: 'flat', windows: false,
      doors: [{ at: [0, 2.1], w: 0.7, swing: 'none' }], program: ['km_store']
    }],
    note: 'cool windowless lower cell stocked with Mimbres water ollas, Glib shell cistern, Melyn melon tub, and coiled baskets'
  });

  add({
    key: 'km_pottery_room', name: 'Mimbres coil-pottery and mealing room', wealth: MID, types: ['industry'], lot: [6.0, 5.8],
    bodies: [{
      id: 'pottery', poly: rect(4.6, 4.4), y: 0.2, levels: [{ h: 2.5 }], wall: 0.26, roof: 'flat',
      doors: [{ at: [-0.4, 2.2], w: 0.75, swing: 'none' }], program: ['km_pottery']
    }],
    note: 'three-stone mealing metate, dung firing hearth, sooty cookpot, and black-on-white stepped-terrace bowls'
  });

  add({
    key: 'km_bier_chamber', name: 'Sky-burial preparation chamber', wealth: HERO, types: ['funerary', 'religious'], lot: [6.0, 5.8],
    bodies: [{
      id: 'bier', poly: rect(4.6, 4.4), y: 0.2, levels: [{ h: 2.55 }], wall: 0.28, roof: 'flat', windows: false,
      doors: [{ at: [0, 2.2], w: 0.8, swing: 'none' }], program: ['km_bier']
    }],
    note: 'mammoth-bone funeral bier and pierced Mimbres kill-hole bowl shrine before exposure on the mesa rim'
  });

  IX.sets.add({ set: 'kimr', title: 'Kimr: Mesa Pueblos and Rawnd Kivas', culture: 'kimr', items: L });
})(KratorInteriors);
