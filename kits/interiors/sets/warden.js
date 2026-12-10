/* ======================== Interior set: Warden Tribe — South Rim Cliff Towns ========================
   Vertical cliff-bridging cities of the South Rim (Sun-Shelf, High-Eave, Cleft-Town,
   Spire-Ledge, Vent-Gallery; openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md):
   rock-cut chaitya horseshoe sanctums, Mesa Verde ochre-sandstone alcove dwellings,
   circular Hall-of-Heroes civic kivas, 8-sided (octagonal) ochre-glazed cedar council
   platforms, mist-tea & saffron galleries, damp cave moon-cap cellars, and Spire-Ledge
   counterweight hoist houses. Furnished from the 16 bespoke Warden catalog pieces.
   ====================================================================== */
(function (IX) {
  'use strict';
  if (!IX || !IX.sets || IX.sets.byName.warden) return;
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const SEATS = IX.SEAT_TYPES, ITEM = IX.ITEM_ROLES, FOOD = IX.FOOD_ROLES, SURFACE = IX.SURFACE_GROUP;
  const POOR = 0.32, MID = 0.56, RICH = 0.84, CIVIC = 0.80;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];

  if (!IX.CULTURE_FAMILY.warden) IX.CULTURE_FAMILY.warden = ['xanadu', 'generic'];

  const wdKind = function (k, spec, alias, w) {
    if (!IX.PROGRAMS[k]) {
      IX.PROGRAMS[k] = spec;
      IX.KIND_ALIAS[k] = alias;
      IX.KIND_WEIGHT[k] = w == null ? 1.5 : w;
    }
  };

  wdKind('wd_alcove_home', {
    require: [
      { need: 'bed', types: ['bed'], n: 1 },
      { need: 'hearth', types: ['brazier', 'stove'], n: 1 },
      { need: 'chest', types: ['storage'], roles: ITEM, n: 1 },
      { need: 'food', types: ['storage', 'vessel'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }
    ],
    optional: [
      { types: ['table'], max: 1 },
      { types: SEATS, max: 2 },
      { types: ['vessel'], max: 1 },
      { types: ['screen'], max: 1 },
      { types: ['lamp'], max: 1 },
      { types: ['art'], max: 1 },
      SURFACE
    ],
    extra: 5
  }, ['cottage', 'living', 'bedroom', 'kitchen', 'hall'], 1.6);

  wdKind('wd_octagon_council', {
    require: [
      { need: 'tea_table', types: ['table'], n: 1 },
      { need: 'benches', types: SEATS, n: 2 },
      { need: 'brazier', types: ['brazier'], n: 1 }
    ],
    optional: [
      { types: ['lamp'], max: 2 },
      { types: ['screen'], max: 1 },
      { types: ['art', 'shrine'], max: 2 },
      SURFACE
    ],
    extra: 6
  }, ['hall', 'audience', 'living', 'study', 'shrine'], 1.9);

  wdKind('wd_chaitya_hall', {
    require: [
      { need: 'shrine', types: ['shrine'], n: 1 },
      { need: 'brazier', types: ['brazier'], n: 1 },
      { need: 'benches', types: SEATS, n: 2 }
    ],
    optional: [
      { types: ['lamp'], max: 2 },
      { types: ['vessel'], max: 1 },
      { types: ['art'], max: 2 },
      { types: ['screen'], max: 1 }
    ],
    extra: 6
  }, ['shrine', 'hall', 'audience', 'living'], 2.0);

  wdKind('wd_tea_gallery', {
    require: [
      { need: 'counter', types: ['counter'], n: 1 },
      { need: 'tea_table', types: ['table'], n: 1 },
      { need: 'seats', types: SEATS, n: 2 }
    ],
    optional: [
      { types: ['workstation'], max: 1 },
      { types: ['storage', 'vessel'], max: 2 },
      { types: ['screen'], max: 1 },
      { types: ['lamp', 'brazier'], max: 2 },
      SURFACE
    ],
    extra: 5.5
  }, ['tavern', 'shop', 'kitchen', 'hall', 'store'], 1.7);

  wdKind('wd_cliff_works', {
    require: [
      { need: 'saffron_frame', types: ['workstation'], n: 1 },
      { need: 'moon_caps', types: ['storage'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }
    ],
    optional: [
      { types: ['rack', 'ladder'], max: 2 },
      { types: ['counter', 'vessel'], max: 2 },
      { types: ['lamp'], max: 1 }
    ],
    extra: 5.5
  }, ['workshop', 'store', 'kitchen', 'hall'], 1.6);

  wdKind('wd_hoist_house', {
    require: [
      { need: 'rope_rack', types: ['rack'], n: 1 },
      { need: 'ladders', types: ['ladder'], n: 1 },
      { need: 'panniers', types: ['storage'], n: 2 }
    ],
    optional: [
      { types: ['counter'], max: 1 },
      { types: SEATS, max: 1 },
      { types: ['lamp', 'brazier'], max: 1 }
    ],
    extra: 5.5
  }, ['workshop', 'store', 'hall', 'guard', 'shop'], 1.6);

  const AP8 = Math.cos(Math.PI / 8);
  const AP12 = Math.cos(Math.PI / 12);
  const L = [];
  const add = function (it) { it.culture = 'warden'; L.push(it); return it; };

  const wdBody = function (id, w, d, n, program, o) {
    o = o || {};
    const cx = o.cx == null ? 0 : o.cx;
    const cz = o.cz == null ? 0 : o.cz;
    const sh = o.sh == null ? 3.2 : o.sh;
    const doorX = o.doorX == null ? 0 : o.doorX;
    const doorW = o.doorW == null ? 1.25 : o.doorW;
    return {
      id: id,
      poly: rect(w, d, cx, cz),
      y: o.G == null ? 0.35 : o.G,
      levels: Array.from({ length: n }, function () { return { h: sh }; }),
      wall: o.wall == null ? 0.30 : o.wall,
      roof: o.roof || 'flat',
      doors: o.doors || [{ at: [cx + doorX, cz + d / 2], w: doorW }],
      program: program
    };
  };

  add({
    key: 'wd-alcove-dwelling',
    name: 'South Rim Ochre-Sandstone Cliff Alcove Dwelling',
    wealth: MID, types: SF, lot: [14.0, 11.0],
    bodies: [wdBody('alcove', 9.8, 7.2, 1, ['wd_alcove_home'], { G: 0.4, sh: 3.1 })],
    note: 'rock-backed cliff pueblo home fitted with carved cedar sleeping alcove, ochre brazier, willow hoist chest, and spring-seep cistern'
  });

  add({
    key: 'wd-two-tier-bridge-house',
    name: 'Vertical Stair-Street Two-Tier Cliff Bridge House',
    wealth: RICH, types: MF, units: 2, lot: [16.0, 12.6],
    bodies: [wdBody('tier_house', 11.6, 8.4, 2, [['wd_alcove_home', 'kitchen'], ['wd_alcove_home', 'bedroom']], { G: 0.45, sh: 3.2, doorW: 1.35 })],
    note: 'stacked bench-bridging residence linking lower terrace kitchen to upper cedar sleeping alcoves'
  });

  add({
    key: 'wd-octagon-council-platform',
    name: 'Sun-Shelf Ochre-Glazed Octagonal Council Pavilion',
    wealth: CIVIC, types: ['civic'], residence: false, lot: [18.0, 18.0],
    bodies: [{
      id: 'octagon_deck', poly: circle(6.4, 8), y: 0.65,
      levels: [{ h: 3.8 }], wall: 0.28, roof: 'hip',
      doors: [{ at: [0, +(6.4 * AP8).toFixed(3)], w: 1.6 }],
      program: ['wd_octagon_council']
    }],
    note: 'eight-sided cave-madder cedar covered platform crowned with ochre-glazed tile and verdigris kalasha finials'
  });

  add({
    key: 'wd-chaitya-cave-sanctum',
    name: 'High-Eave Rock-Cut Chaitya Horseshoe Cave Sanctum',
    wealth: RICH, types: ['religious', 'civic'], residence: false, lot: [18.0, 20.0],
    bodies: [wdBody('chaitya_nave', 11.8, 14.4, 1, ['wd_chaitya_hall', 'wd_octagon_council'], { G: 0.5, sh: 4.2, wall: 0.42, doorW: 1.8 })],
    note: 'pillared rock-cut chaitya chamber housing gavaksa sandstone shrine niches, cedar incense braziers, and kalasha lamp posts'
  });

  add({
    key: 'wd-cliff-kiva-memorial',
    name: 'Hall-of-Heroes Circular Cliff Kiva Civic Memorial',
    wealth: CIVIC, types: ['religious', 'funerary'], residence: false, lot: [15.0, 15.0],
    bodies: [{
      id: 'kiva_drum', poly: circle(5.4, 12), y: 0.2,
      levels: [{ h: 3.4 }], wall: 0.36, roof: 'flat',
      doors: [{ at: [0, +(5.4 * AP12).toFixed(3)], w: 1.25 }],
      program: ['wd_chaitya_hall']
    }],
    note: 'circular kiva drum honoring master bridge-builders, cistern engineers, and storm rescuers borne west to the Hall of Heroes'
  });

  add({
    key: 'wd-mist-tea-and-saffron-gallery',
    name: 'Cantilevered Mist-Tea Tasting & Saffron Market Gallery',
    wealth: RICH, types: ['market/shop', 'tavern'], residence: false, lot: [18.0, 13.0],
    bodies: [wdBody('gallery', 13.4, 8.2, 1, ['wd_tea_gallery', 'wd_octagon_council'], { G: 0.6, sh: 3.4, doorW: 1.5 })],
    note: 'mid-wall market gallery serving cliff-mist tea alongside drying trays of Vale saffron, figs, and whorl-olive oil'
  });

  add({
    key: 'wd-wallhemp-and-mooncap-works',
    name: 'Spring-Seep Cave Moon-Cap Cellar & Wallhemp Ropewalk',
    wealth: POOR, types: ['industry', 'farm'], residence: false, lot: [17.0, 13.0],
    bodies: [wdBody('cave_works', 12.6, 8.4, 1, ['wd_cliff_works', 'wd_hoist_house'], { G: 0.3, sh: 3.2, doorW: 1.45 })],
    note: 'cool seep-line chamber cultivating luminescent cave moon-caps behind a wallhemp cliff-cable loft'
  });

  add({
    key: 'wd-spire-ledge-hoist-station',
    name: 'Spire-Ledge Counterweight Hoist & Tungang Barter House',
    wealth: MID, types: ['infrastructure', 'market/shop'], residence: false, lot: [16.0, 13.0],
    bodies: [wdBody('hoist_head', 11.4, 8.2, 1, ['wd_hoist_house', 'wd_tea_gallery'], { G: 0.5, sh: 3.5, doorW: 1.55 })],
    note: 'eastern cliff-head transfer post trading mist-tea and wallhemp cordage for Pile Tungang bronze sheaves'
  });

  IX.sets.add({
    set: 'warden',
    title: 'Warden Tribe: South Rim Cliff-Bridging Cities, Chaitya Caves & Octagonal Platforms',
    culture: 'warden',
    items: L
  });
})(KratorInteriors);
