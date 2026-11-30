/* ======================== Interior set: Dalab (settlements/dalab) ========================
   The interiors of the Theocracy of Dalab (`settlements/dalab`, src/70-74): one item per `dDef` key
   (`dalab_*`, 36 definitions). Local frame = the builder's: origin at the plot centre on the ground,
   +z the front, metres.

   CULTURAL & CASTE LIGHT LAW (settlements/dalab/DESIGN.md):
   - Peasant & middle-tier dwellings, taverns, shops, and workshops (`wealth` 0.22–0.52) are warm-hearth
     and oil-lamp lit; cold teal-white God-light (`dalab_court_*` / `lit: true`) appears ONLY in noble,
     civic, and priest-caste halls (`wealth` 0.72–0.90).
   - Foreign embassies (`dalab_embassy_iziz`, `dalab_embassy_voth`, `dalab_embassy_yuni`,
     `dalab_embassy_republic`) and the Historians' chapterhouse (`dalab_chapterhouse`) furnish in their
     guest idioms (`iziz`, `voth`, `yuni-common`, `republican`, `order`).
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const r3 = function (v) { return Math.round(v * 1000) / 1000; };
  const pt = function (r) { return Math.round(Math.atan(r) * 100) / 100; };
  const PEASANT = 0.24, MID = 0.50, CIVIC = 0.76, NOBLE = 0.82, PRIEST = 0.88;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];

  if (!IX.CULTURE_FAMILY.dalab) IX.CULTURE_FAMILY.dalab = ['generic', 'scrap'];

  /* Custom room kind for Dalab's Scribes' Hall, Halls of Reformation, and sacred prompt chambers */
  if (!IX.PROGRAMS.dalab_prompt) {
    IX.KIND_ALIAS.dalab_prompt = ['shrine', 'study', 'hall'];
    IX.KIND_WEIGHT.dalab_prompt = 1.6;
    IX.PROGRAMS.dalab_prompt = {
      require: [
        { need: 'altar or lectern', types: ['altar', 'shrine', 'desk'], n: 1 },
        { need: 'seats', types: IX.SEAT_TYPES, n: 2 }
      ],
      optional: [
        { types: ['desk', 'shelf'], max: 2 },
        { types: ['lamp', 'brazier'], max: 2 },
        { types: ['art', 'banner', 'statue'], max: 3 },
        IX.SURFACE_GROUP
      ],
      extra: 6
    };
  }

  /* Round drum room with inner radius r - wall, door at builder angle `a` (0 = +z, +a toward +x) */
  function drumRoom(id, kind, cx, cz, r, y, h, doorA, doorW, o) {
    const ri = r3(r - 0.32);
    const sx = Math.sin(doorA || 0), cz0 = Math.cos(doorA || 0);
    return Object.assign({
      id: id, kind: kind,
      poly: circle(ri, 12, cx, cz),
      y: r3(y), h: h,
      doors: [{ at: [r3(cx + sx * ri), r3(cz + cz0 * ri)], w: doorW || 1.0, swing: 'none' }]
    }, o || {});
  }

  const L = [];
  const add = function (it) {
    if (!it.culture) it.culture = 'dalab';
    L.push(it);
    return it;
  };
  const skip = function (key, name, why, types, lot) {
    return add({ key: key, name: name, types: types || ['civic'], lot: lot, skip: why });
  };

  /* ================================================================ 1. DWELLINGS (70-dalab-dwellings.js) */
  add({
    key: 'dalab_hut_a', name: 'Round earth hut', wealth: PEASANT, types: SF, lot: [10, 10],
    rooms: [drumRoom('hut', 'cottage', 0, 0, 3.2, 0, 2.5, 0, 0.95)],
    note: 'rammed-earth peasant drum under a steep thatch cone, hearth window and painted turquoise/red foot'
  });
  add({
    key: 'dalab_hut_b', name: 'Scrap hut', wealth: PEASANT, types: SF, lot: [12, 10],
    rooms: [drumRoom('hut', 'cottage', 0, 0, 3.0, 0.25, 2.4, 0, 0.95)],
    note: 'corrugate drum patched with Ancient plate on a stone pad; the tarp lean-to on +x is open'
  });
  add({
    key: 'dalab_hut_c', name: 'Post house', wealth: PEASANT, types: SF, lot: [12, 12],
    bodies: [{
      id: 'house', poly: rect(7.2, 5.6), y: 0.35, levels: [{ h: 2.6 }], wall: 0.22, roof: 'hip', pitch: pt(0.93),
      doors: [{ at: [-0.8, 2.8], w: 0.95 }], program: ['cottage']
    }],
    note: 'timber post hall with round rammed-earth back corners and front veranda'
  });
  add({
    key: 'dalab_compound', name: 'Family compound', wealth: PEASANT, types: MF, units: 2, lot: [20, 20],
    rooms: [
      drumRoom('west_hut', 'cottage', -4.2, -2.6, 2.8, 0, 2.3, 0.5, 0.9),
      drumRoom('east_hut', 'cottage', 4.0, -3.2, 2.4, 0, 2.2, -0.6, 0.9)
    ],
    note: 'two round earth huts sharing a walled peasant yard, hearth pit, and raised basket granary'
  });
  add({
    key: 'dalab_noble_a', name: 'Stone hall', wealth: NOBLE, types: SF, lot: [28, 26],
    bodies: [{
      id: 'hall', poly: rect(12.8, 9.8), y: 1.0, inset: true,
      levels: [{ h: 4.2 }, { h: 3.4 }], wall: 0.45, roof: 'hip', pitch: pt(0.42),
      doors: [{ at: [0, 4.9], w: 1.7 }],
      program: [['living', 'kitchen', 'store'], ['bedroom', 'bedroom', 'study']]
    }],
    note: 'two-storey grey ashlar noble hall on its stepped platform with Tiwanaku cornices and God-lit windows; corner drum tower left out'
  });
  add({
    key: 'dalab_noble_b', name: 'Great roundhouse', wealth: NOBLE, types: SF, lot: [34, 34],
    rooms: [
      drumRoom('great_drum', 'living', 0, 0, 8.0, 0.9, 4.8, 0, 1.6),
      drumRoom('bed_alcove', 'bedroom', 13.6, -3.5, 2.4, 0, 2.3, -0.9, 0.9, { wealth: MID })
    ],
    note: 'the great God-lit stone drum on its turfed platform and the round service/sleeping hut beside it'
  });
  add({
    key: 'dalab_noble_c', name: 'Earth-walled manor', wealth: NOBLE, types: SF, lot: [30, 28],
    bodies: [{
      id: 'manor_hall', poly: rect(13, 8, 0, -4.8), y: 0.7, levels: [{ h: 3.8 }], wall: 0.32, roof: 'gable', pitch: pt(0.75),
      doors: [{ at: [0, -0.8], w: 1.4 }], program: ['living', 'bedroom', 'study']
    }],
    rooms: [drumRoom('tower', 'bedroom', 8.8, 1.5, 2.8, 0, 3.6, Math.PI * 0.5 + 0.9, 1.0)],
    note: 'timber-and-stone noble hall at the back of the compound and the stone drum tower on +x'
  });

  /* ================================================================ 2. TRADE & INDUSTRY (71-dalab-trade.js) */
  add({
    key: 'dalab_tavern', name: 'Tavern', wealth: MID, types: ['tavern/inn'], lot: [26, 26],
    rooms: [drumRoom('tavern', 'tavern', 0, 0, 7.2, 1.0, 3.6, 0, 1.7)],
    note: 'wide timber-stave drum on a rammed-earth foot under a great smoke-capped thatch cone'
  });
  skip('dalab_market_small', 'Market (small)', 'open paved plaza with a ring of awning stalls round a stele', ['market/shop'], [28, 28]);
  skip('dalab_market_large', 'Market (large)', 'open three-ring plaza of market stalls round a stepped stele platform', ['market/shop'], [64, 64]);
  skip('dalab_granaries', 'Granaries', 'three small raised grain baskets and an open threshing pad, no walk-in room', ['farm', 'infrastructure'], [17, 14]);
  add({
    key: 'dalab_warehouse', name: 'Warehouse', wealth: MID, types: ['industry'], lot: [28, 20],
    bodies: [{
      id: 'warehouse', poly: rect(20.6, 9.4), y: 0.4, levels: [{ h: 4.2 }], wall: 0.45, roof: 'gable', pitch: pt(0.64),
      doors: [{ at: [0, 4.7], w: 2.2 }, { at: [-10.3, 0], w: 1.0 }], program: ['store', 'store']
    }],
    note: 'battered rammed-earth warehouse with Ancient scrap-plate double doors and loading platform'
  });
  add({
    key: 'dalab_smithy', name: 'Scrap smithy', wealth: PEASANT, types: ['industry'], lot: [20, 14],
    bodies: [{
      id: 'smithy', poly: rect(11.0, 6.8, 0, -0.6), y: 0.05, levels: [{ h: 3.2 }], wall: 0.35, roof: 'flat',
      doors: [{ at: [0, 2.8], w: 2.0, swing: 'none' }], program: ['smithy']
    }],
    note: 'rammed-earth three-wall smithy shed under stone-weighted corrugate with beehive kiln and scrap anvil'
  });
  add({
    key: 'dalab_workshop', name: 'Workshop', wealth: MID, types: ['industry', 'market/shop'], lot: [17, 12],
    bodies: [{
      id: 'workshop', poly: rect(8.5, 6.6), y: 0.3, levels: [{ h: 3.0 }], wall: 0.35, roof: 'hip', pitch: pt(0.67),
      doors: [{ at: [-1.2, 3.3], w: 1.1 }], program: ['workshop']
    }],
    note: 'rammed-earth craft block with drum back corners; the corrugate drying lean-to on +x is open'
  });
  add({
    key: 'dalab_shops', name: 'Shop row', wealth: MID, types: ['market/shop'], lot: [20, 14],
    bodies: [-5, 0, 5].map(function (x, i) {
      return {
        id: 'shop' + (i + 1), poly: rect(4.8, 6.4, x, 0), y: 0.3,
        levels: i === 1 ? [{ h: 3.2 }, { h: 2.6 }] : [{ h: 3.2 }],
        wall: 0.32, roof: 'hip', pitch: pt(0.62),
        doors: [{ at: [r3(x + 1.5), 3.2], w: 0.9 }],
        program: i === 1 ? [['shop'], ['store']] : ['shop']
      };
    }),
    note: 'three awninged counter shops in one rammed-earth block, the middle bay rising two storeys'
  });
  add({
    key: 'dalab_potter', name: "Potter's workshop", wealth: MID, types: ['industry', 'market/shop'], lot: [18, 14],
    rooms: [drumRoom('potter', 'workshop', -2.5, -1.0, 3.6, 0, 2.8, 0.6, 1.0)],
    note: 'the round earth throwing room; the beehive kiln, clay pit, and thatch pot-drying lean-to stand in the yard'
  });
  add({
    key: 'dalab_weaver', name: "Weaver's workshop", wealth: MID, types: ['industry', 'market/shop'], lot: [16, 18],
    bodies: [{
      id: 'loom_hall', poly: rect(10, 7), y: 0.3, levels: [{ h: 3.0 }], wall: 0.32, roof: 'hip', pitch: pt(0.68),
      doors: [{ at: [1.5, 3.5], w: 1.6, swing: 'none' }], program: ['workshop']
    }],
    note: 'half-open post-and-earth loom hall with dyed cloth lines out front'
  });
  add({
    key: 'dalab_dyer', name: "Dyer's yard", wealth: PEASANT, types: ['industry'], lot: [18, 12],
    bodies: [{
      id: 'dye_store', poly: rect(5.6, 4.7, -4.0, -2.0), y: 0, levels: [{ h: 2.9 }], wall: 0.32, roof: 'hip', pitch: pt(0.68),
      doors: [{ at: [-4.0, 0.35], w: 1.0 }], program: ['store']
    }],
    note: 'the battered rammed-earth dye store; the six colour vats stand under an open corrugate shed on +x'
  });
  add({
    key: 'dalab_windmill', name: 'Windmill', wealth: MID, types: ['farm', 'infrastructure', 'industry'], lot: [18, 18],
    rooms: [drumRoom('mill_base', 'store', 0, 0, 3.0, 0.9, 3.0, 0, 1.0)],
    note: 'ground-floor grain room of the rammed-earth windmill tower; upper axle cap and open millstone shed omitted'
  });

  /* ================================================================ 3. TOWN GRID TYPES (71c-dalab-town.js) */
  add({
    key: 'dalab_rowhouse', name: 'Terrace row', wealth: PEASANT, types: MF, units: 3, lot: [20, 14],
    bodies: [-5.6, 0, 5.6].map(function (x, i) {
      return {
        id: 'cell' + (i + 1), poly: rect(5.4, 6.4, x, 0), y: 0.3, levels: [{ h: 2.6 }], wall: 0.3, roof: 'hip', pitch: pt(0.94),
        doors: [{ at: [r3(x - 1.2), 3.2], w: 0.9 }], program: ['cottage']
      };
    }),
    note: 'three joined rammed-earth peasant cells separated by proud party walls under one shared thatch hip'
  });
  add({
    key: 'dalab_tenement', name: 'Stacked house', wealth: PEASANT, types: MF, units: 4, lot: [16, 14],
    bodies: [
      {
        id: 'ground_west', poly: rect(5.4, 7.8, -2.7, 0), y: 0.3, levels: [{ h: 2.8 }], wall: 0.32, roof: 'flat',
        doors: [{ at: [-3.2, 3.9], w: 1.0 }], program: ['cottage']
      },
      {
        id: 'ground_east', poly: rect(5.4, 7.8, 2.7, 0), y: 0.3, levels: [{ h: 2.8 }], wall: 0.32, roof: 'flat',
        doors: [{ at: [2.6, 3.9], w: 1.0 }], program: ['cottage']
      },
      {
        id: 'upper_west', poly: rect(5.3, 7.6, -2.65, 0), y: 3.1, levels: [{ h: 2.6 }], wall: 0.28, roof: 'hip', pitch: pt(0.68),
        doors: [{ at: [-3.6, 3.8], w: 0.9 }], program: ['cottage']
      },
      {
        id: 'upper_east', poly: rect(5.3, 7.6, 2.65, 0), y: 3.1, levels: [{ h: 2.6 }], wall: 0.28, roof: 'hip', pitch: pt(0.68),
        doors: [{ at: [3.6, 3.8], w: 0.9 }], program: ['cottage']
      }
    ],
    note: 'two-storey stacked rammed-earth house with external timber gallery and end stair'
  });
  skip('dalab_well', 'Well court', 'open paved court round a stone well-drum and sweep pole', ['infrastructure'], [10, 10]);
  add({
    key: 'dalab_bathhouse', name: 'Bath house', wealth: CIVIC, types: ['civic'], lot: [25, 23],
    rooms: [drumRoom('hot_drum', 'bath', 0, -2.0, 5.2, 0, 3.8, 0, 1.4)],
    note: 'the domed God-lit hot room at the back of the walled court; the steaming teal pool in front is open-air'
  });
  add({
    key: 'dalab_scribes', name: "Scribes' hall", wealth: CIVIC, types: ['civic', 'religious'], lot: [24, 20],
    bodies: [{
      id: 'scribes', poly: rect(18, 9), y: 0.9, levels: [{ h: 4.0 }], wall: 0.34, roof: 'gable', pitch: pt(0.71),
      doors: [{ at: [0, 4.5], w: 1.5 }], program: ['dalab_prompt', 'library', 'study']
    }],
    note: 'God-lit timber-and-stone hall behind the stele court where scribes copy reformed fixed-width prompts'
  });
  add({
    key: 'dalab_inn', name: "Travellers' inn", wealth: MID, types: ['market/shop', 'multi-family dwelling'], residence: false, lot: [32, 30],
    bodies: [
      {
        id: 'lodge_ground', poly: rect(15.6, 6.8, 0, -7.3), y: 0, levels: [{ h: 2.7 }], wall: 0.34, roof: 'flat',
        doors: [{ at: [0, -3.9], w: 1.6 }], program: ['tavern', 'kitchen']
      },
      {
        id: 'lodge_upper', poly: rect(15.4, 6.6, 0, -7.3), y: 2.7, levels: [{ h: 2.4 }], wall: 0.3, roof: 'hip', pitch: pt(0.85),
        doors: [{ at: [-5.0, -4.0], w: 0.9 }, { at: [1.7, -4.0], w: 0.9 }], program: ['dormitory', 'dormitory']
      }
    ],
    note: 'two-storey lodge at the back of the walled court; the open lizard-tether stalls stand along the +x wall'
  });
  skip('dalab_earthyard', 'Earth yard', 'fenced brickyard with an open four-post ramming shed and mud mixing pit', ['industry'], [20, 15]);
  skip('dalab_orchard', 'Orchard plot', 'fenced manzanita and skirt-palm grove with a cistern and tarp lean-to', ['farm'], [22, 22]);
  add({
    key: 'dalab_watchtower', name: 'Watch tower', wealth: CIVIC, types: ['civic', 'military'], lot: [12, 12],
    rooms: [drumRoom('guard_foot', 'guard', 0, 0, 2.6, 0.5, 3.0, 0, 0.9)],
    note: 'guard room in the foot of the battered earth watchtower; the bracketed timber lookout 11.5 m up is open'
  });

  /* ================================================================ 4. CIVIC & EMBASSIES (72-dalab-civic.js, 72b-dalab-marks.js) */
  add({
    key: 'dalab_barracks', name: "Guard's barracks", wealth: CIVIC, types: ['civic', 'military'], lot: [36, 30],
    bodies: [{
      id: 'guard_hall', poly: rect(17.4, 7.6, 0, -6.4), y: 0.4, levels: [{ h: 4.8 }], wall: 0.4, roof: 'gable', pitch: pt(0.84),
      doors: [{ at: [0, -2.6], w: 2.0 }], program: ['barracks', 'armoury']
    }],
    rooms: [drumRoom('giant_hut', 'barracks', 9.0, 3.0, 4.2, 0, 4.0, -Math.PI / 2, 1.6)],
    note: 'the God-lit main guard hall with giant-height portal and the round giant-scale quarters on +x'
  });
  add({
    key: 'dalab_embassy_iziz', name: 'Izizian embassy', culture: 'iziz', wealth: NOBLE, types: ['civic'], lot: [34, 32],
    bodies: [{
      id: 'embassy', poly: rect(12.4, 9.4, 0, -2.0), y: 0.5, inset: true,
      levels: [{ h: 3.6 }, { h: 3.2 }], wall: 0.35, roof: 'hip', pitch: pt(0.58),
      doors: [{ at: [0, 2.7], w: 1.5 }], program: [['audience', 'study'], ['bedroom', 'bedroom']]
    }],
    note: 'two-storey sand-plaster Izizian hall with copper pyramid roof inside a Dalab compound wall'
  });
  add({
    key: 'dalab_embassy_voth', name: 'Vothic embassy', culture: 'voth', wealth: NOBLE, types: ['civic'], lot: [34, 32],
    bodies: [{
      id: 'embassy', poly: rect(11.4, 9.4, 0, -2.0), y: 0.6, inset: true,
      levels: [{ h: 4.0 }, { h: 3.2 }], wall: 0.4, roof: 'hip', pitch: pt(0.32),
      doors: [{ at: [0, 2.7], w: 1.6 }], program: [['audience', 'hall'], ['bedroom', 'study']]
    }],
    note: 'grey-brown ashlar Vothic clan-hall under a gilt dome inside a Dalab compound'
  });
  add({
    key: 'dalab_embassy_yuni', name: 'Yuni embassy', culture: 'yuni-common', wealth: NOBLE, types: ['civic'], lot: [34, 32],
    rooms: [
      drumRoom('main_drum', 'audience', 0, -5.0, 6.2, 0, 4.6, 0, 1.5),
      drumRoom('west_drum', 'bedroom', -9.5, 3.0, 3.2, 0, 3.4, Math.PI, 1.1),
      drumRoom('east_drum', 'study', 9.5, 3.0, 3.2, 0, 3.4, Math.PI, 1.1)
    ],
    note: 'laterite Yuni drum hall and twin forecourt drums linked by an open banco arcade'
  });
  add({
    key: 'dalab_embassy_republic', name: 'Republican embassy', culture: 'republican', wealth: NOBLE, types: ['civic'], lot: [34, 32],
    bodies: [{
      id: 'villa', poly: rect(16, 11, 0, -2.0), y: 1.2,
      levels: [{ h: 3.8 }, { h: 3.2 }], wall: 0.35, roof: 'gable', pitch: pt(1.3),
      doors: [{ at: [0, 3.5], w: 1.5 }],
      program: [['hall', 'living', 'kitchen', 'store'], ['bedroom', 'bedroom', 'study', 'bedroom']]
    }],
    note: 'a Highlands Peles villa placed at (0, -2) inside a Dalab embassy compound'
  });
  add({
    key: 'dalab_chapterhouse', name: "Historians' chapterhouse", culture: 'order', wealth: NOBLE, types: ['civic', 'religious'], lot: [40, 38],
    rooms: [
      drumRoom('rotunda', 'library', 0, -3.0, 7.2, 0.5, 5.0, 0, 1.6),
      drumRoom('scriptorium_w', 'study', -10.5, 4.5, 3.4, 0, 3.5, Math.PI * 0.5, 1.1),
      drumRoom('scriptorium_e', 'study', 10.5, 4.5, 3.4, 0, 3.5, -Math.PI * 0.5, 1.1)
    ],
    note: 'the Order of Historians\' ported laterite rotunda and twin scriptorium drums'
  });
  add({
    key: 'dalab_halls', name: 'Halls of Reformation', wealth: PRIEST, types: ['civic', 'religious', 'industry'], lot: [146, 146],
    rooms: [
      drumRoom('great_rotunda', 'dalab_prompt', 0, 0, 17.5, 1.35, 9.0, 0, 3.0),
      drumRoom('wing_ne', 'workshop', 30, 26, 7.0, 0, 5.2, Math.atan2(-30, -26), 1.5),
      drumRoom('wing_nw', 'workshop', -30, 26, 7.0, 0, 5.2, Math.atan2(30, -26), 1.5),
      drumRoom('wing_se', 'workshop', 30, -26, 7.0, 0, 5.2, Math.atan2(-30, 26), 1.5),
      drumRoom('wing_sw', 'workshop', -30, -26, 7.0, 0, 5.2, Math.atan2(30, 26), 1.5),
      drumRoom('archive', 'library', 0, -46, 7.0, 0, 5.6, 0, 1.4)
    ],
    bodies: [-1, 1].map(function (s) {
      return {
        id: s < 0 ? 'cells_west' : 'cells_east', poly: rect(8, 36, s * 50, 0), y: 0, levels: [{ h: 3.6 }], wall: 0.4, roof: 'hip', pitch: pt(0.55),
        doors: [{ at: [s * 46, -12], w: 0.9 }, { at: [s * 46, 0], w: 0.9 }, { at: [s * 46, 12], w: 0.9 }],
        program: ['dormitory', 'dormitory', 'dormitory']
      };
    }),
    note: 'the genepriests\' central panel-domed rotunda, four diagonal bio-wing drums, lineage archive drum, and twin convalescent cell ranges'
  });
  skip('dalab_gate', 'Gate of the hold', 'parametric highway gate pylons and timber leaves with no enclosed room', ['civic', 'military'], [28, 6]);
  skip('dalab_banners', 'Banners of Dalab', 'stand of three sacred red banner poles on stone bases', ['religious'], [10, 2]);
  skip('dalab_post', 'Watch post', 'open stone-walled beacon and signal-mirror compound', ['civic', 'military'], [36, 36]);

  /* ================================================================ 5. SACRED & RANCH (73-dalab-sacred.js, 74-dalab-ranch.js) */
  add({
    key: 'dalab_temple', name: "Priests' temple", wealth: PRIEST, types: ['religious', 'civic'], lot: [26, 30],
    bodies: [{
      id: 'sanctum', poly: rect(10, 8), y: 1.35, levels: [{ h: 4.6 }], wall: 0.45, roof: 'hip', pitch: pt(0.8),
      doors: [{ at: [0, 4.0], w: 1.8 }], program: ['dalab_prompt']
    }],
    note: 'terracotta-and-cream temple on a three-course stepped platform with trilithon portal and God-lamps'
  });
  add({
    key: 'dalab_priest_house', name: "Priest's house", wealth: PRIEST, types: SF.concat(['religious']), lot: [14, 14],
    rooms: [drumRoom('priest_drum', 'cottage', 0, 0, 3.4, 0, 2.9, 0, 1.1)],
    note: 'round terracotta priest\'s dwelling with cream stepped-fret band and God-lit windows'
  });
  skip('dalab_shrine', 'Wayside shrine', 'open-air stepped stone dais with stele, offering slab, banner, and God-post', ['religious'], [8, 8]);
  add({
    key: 'dalab_mound', name: 'Ceremonial mound', wealth: PRIEST, types: ['religious', 'civic'], lot: [76, 90],
    bodies: [{
      id: 'summit_temple', poly: rect(7.2, 5.76, 0, -3.5), y: 13.97, levels: [{ h: 3.3 }], wall: 0.38, roof: 'hip', pitch: pt(0.8),
      doors: [{ at: [0, -0.62], w: 1.3 }], program: ['shrine']
    }],
    rooms: [drumRoom('summit_priest', 'study', -8.5, 4.5, 2.6, 13.0, 2.7, Math.PI * 0.6, 1.0)],
    note: 'summit temple (0.72x) and priest\'s drum house atop the 13 m ceremonial earth mound'
  });
  add({
    key: 'dalab_high_mound', name: "High Priest's mound", wealth: PRIEST, types: ['religious', 'civic'], lot: [160, 170],
    bodies: [{
      id: 'high_temple', poly: rect(10, 8, 0, -6.0), y: 21.35, levels: [{ h: 4.6 }], wall: 0.45, roof: 'hip', pitch: pt(0.8),
      doors: [{ at: [0, -2.0], w: 1.8 }], program: ['dalab_prompt']
    }],
    rooms: [
      drumRoom('west_priest', 'study', -13, 6, 3.2, 20.0, 2.9, Math.PI * 0.55, 1.1),
      drumRoom('east_priest', 'bedroom', 13, 6, 3.2, 20.0, 2.9, -Math.PI * 0.55, 1.1)
    ],
    note: 'the High Priest\'s summit temple and twin flanking drum halls atop the 20 m earthwork-ringed mound'
  });
  add({
    key: 'dalab_palace_mound', name: "High Priest's palace mound", wealth: PRIEST, types: ['religious', 'civic'], lot: [100, 110],
    bodies: [
      {
        id: 'lower_terrace', poly: rect(26, 6.5, 0, 30.25), y: 3.2, levels: [{ h: 4.2 }], wall: 0.48, roof: 'flat',
        doors: [{ at: [0, 33.5], w: 2.4 }], program: ['audience', 'guard', 'antechamber']
      },
      {
        id: 'mid_terrace', poly: rect(20, 6.0, 0, 26.0), y: 7.8, levels: [{ h: 4.0 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [0, 29.0], w: 1.8 }], program: ['hall', 'study']
      },
      {
        id: 'upper_terrace', poly: rect(16, 5.5, 0, 22.25), y: 12.2, levels: [{ h: 3.8 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [0, 25.0], w: 1.8 }], program: ['living', 'bedroom']
      },
      {
        id: 'palace_sanctum', poly: rect(10.5, 8.4, 0, -7.0), y: 18.42, levels: [{ h: 4.8 }], wall: 0.45, roof: 'hip', pitch: pt(0.8),
        doors: [{ at: [0, -2.8], w: 1.9 }], program: ['dalab_prompt']
      },
      {
        id: 'west_wing', poly: rect(7, 12, -12.5, -2.0), y: 17.0, levels: [{ h: 4.4 }], wall: 0.4, roof: 'hip', pitch: pt(0.6),
        doors: [{ at: [-9.0, 1.5], w: 1.3 }], program: ['bedroom', 'study']
      },
      {
        id: 'east_wing', poly: rect(7, 12, 12.5, -2.0), y: 17.0, levels: [{ h: 4.4 }], wall: 0.4, roof: 'hip', pitch: pt(0.6),
        doors: [{ at: [9.0, 1.5], w: 1.3 }], program: ['library', 'store']
      }
    ],
    note: 'three stepped stone ranges cut into the mound\'s front slope and the summit palace sanctum with its two wings'
  });
  add({
    key: 'dalab_priest_compound', name: "Priests' compound", wealth: PRIEST, types: ['religious', 'single-family dwelling'], units: 3, lot: [52, 52],
    rooms: [
      drumRoom('chapel', 'dalab_prompt', 0, 2.0, 4.6, 0, 4.8, 0, 1.4),
      drumRoom('house_w', 'cottage', -11.0, -6.0, 3.4, 0, 2.9, Math.PI * 0.35, 1.1),
      drumRoom('house_e', 'cottage', 11.0, -6.0, 3.4, 0, 2.9, -Math.PI * 0.35, 1.1),
      drumRoom('house_n', 'cottage', 0, -14.0, 3.0, 0, 2.9, 0, 1.1)
    ],
    note: 'ring-walled sacred compound containing three round priests\' houses and the central terracotta chapel drum'
  });
  add({
    key: 'dalab_healers', name: "Healers' hall", wealth: CIVIC, types: ['civic', 'religious'], lot: [36, 28],
    bodies: [{
      id: 'ward', poly: rect(20, 9), y: 0.6, levels: [{ h: 4.4 }], wall: 0.4, roof: 'hip', pitch: pt(0.62),
      doors: [{ at: [0, 4.5], w: 1.8 }], program: ['dormitory', 'study']
    }],
    rooms: [drumRoom('dispensary', 'workshop', 13.2, -1.0, 2.8, 0.6, 3.8, 0.9, 1.0)],
    note: 'God-lit stone ward hall and adjoining round herb dispensary drum on a raised platform'
  });
  add({
    key: 'dalab_ranch', name: 'Ranch', wealth: MID, types: ['farm'], residence: true, units: 1, lot: [126, 126],
    bodies: [
      {
        id: 'ranch_house', poly: rect(9.5, 7.0, -30, 34), y: 0.7, levels: [{ h: 2.8 }], wall: 0.24, roof: 'hip', pitch: pt(0.74),
        doors: [{ at: [-31.0, 37.5], w: 0.95 }], program: ['cottage']
      },
      {
        id: 'barn', poly: rect(22.0, 12.0, -30, 8), y: 0.3, levels: [{ h: 4.0 }], wall: 0.28, roof: 'gable', pitch: pt(0.6),
        doors: [{ at: [-30.0, 14.0], w: 2.4, swing: 'none' }], program: ['stable', 'store']
      }
    ],
    note: 'the ranch house on its plinth and the great thatch lizard barn; the four rail paddocks and stone monster pen are open'
  });

  IX.sets.add({ set: 'dalab', title: 'Dalab: Theocracy of the Lowlands and Mound Cities', culture: 'dalab', items: L });
})(KratorInteriors);
