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

  /* Custom room kinds for Dalab's Scribes' Hall, Halls of Reformation, Flesh-shapers, Biogel Vats, Cryo-sanctums, Giant Hormone Dispensaries & Court of Return */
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
  if (!IX.PROGRAMS.dalab_flesh_clinic) {
    IX.KIND_ALIAS.dalab_flesh_clinic = ['dalab_prompt', 'lab', 'workshop', 'temple'];
    IX.KIND_WEIGHT.dalab_flesh_clinic = 1.8;
    IX.PROGRAMS.dalab_flesh_clinic = {
      require: [
        { need: 'grafting surgical table', types: ['table'], roles: ['surgery'], n: 1 },
        { need: 'reformation couch', types: ['workstation'], roles: ['reformation'], n: 1 },
        { need: 'seats', types: IX.SEAT_TYPES, n: 2 }
      ],
      optional: [
        { types: ['workstation'], max: 1 },
        { types: ['shelf', 'storage', 'desk'], max: 2 },
        { types: ['lamp', 'banner'], max: 2 },
        IX.SURFACE_GROUP
      ],
      extra: 7
    };
  }
  if (!IX.PROGRAMS.dalab_vat_hall) {
    IX.KIND_ALIAS.dalab_vat_hall = ['workshop', 'lab', 'store'];
    IX.KIND_WEIGHT.dalab_vat_hall = 1.6;
    IX.PROGRAMS.dalab_vat_hall = {
      require: [
        { need: 'biogel culture vats', types: ['workstation'], roles: ['vat'], n: 2 }
      ],
      optional: [
        { types: ['workstation'], max: 2 },
        { types: ['table', 'counter'], max: 1 },
        { types: ['storage', 'vessel', 'shelf'], max: 3 },
        { types: ['lamp', 'chair'], max: 2 },
        IX.SURFACE_GROUP
      ],
      extra: 7
    };
  }
  if (!IX.PROGRAMS.dalab_cryo) {
    IX.KIND_ALIAS.dalab_cryo = ['dalab_prompt', 'shrine', 'temple', 'lab'];
    IX.KIND_WEIGHT.dalab_cryo = 1.8;
    IX.PROGRAMS.dalab_cryo = {
      require: [
        { need: 'cryo dewar cradle', types: ['shrine'], roles: ['cryo'], n: 3 },
        { need: 'cabinet bank', types: ['shrine'], n: 2 },
        { need: 'examination stone table', types: ['table'], n: 2 },
        { need: 'seats', types: IX.SEAT_TYPES, n: 2 }
      ],
      optional: [
        { types: ['workstation', 'desk'], max: 2 },
        { types: ['lamp', 'banner', 'monument'], max: 4 },
        IX.SURFACE_GROUP
      ],
      extra: 8
    };
  }
  if (!IX.PROGRAMS.dalab_hormone) {
    IX.KIND_ALIAS.dalab_hormone = ['study', 'barracks', 'hall'];
    IX.KIND_WEIGHT.dalab_hormone = 1.5;
    IX.PROGRAMS.dalab_hormone = {
      require: [
        { need: 'hormone ration dispensary', types: ['table'], roles: ['hormone'], n: 1 },
        { need: 'storage or shelf', types: ['storage', 'shelf'], n: 1 }
      ],
      optional: [
        { types: IX.SEAT_TYPES, max: 2 },
        { types: ['lamp', 'vessel'], max: 2 },
        IX.SURFACE_GROUP
      ],
      extra: 6
    };
  }
  if (!IX.PROGRAMS.dalab_tholos) {
    IX.KIND_ALIAS.dalab_tholos = ['shrine', 'temple', 'hall'];
    IX.KIND_WEIGHT.dalab_tholos = 1.7;
    IX.PROGRAMS.dalab_tholos = {
      require: [
        { need: 'Thracian kline of Return', types: ['table'], roles: ['bier'], n: 1 },
        { need: 'sacred light or stele', types: ['lamp', 'monument', 'banner'], n: 2 }
      ],
      optional: [
        { types: ['vessel', 'chair'], max: 2 }
      ],
      extra: 7
    };
  }

  /* Round drum room with inner radius r - wall, door at builder angle `a` (0 = +z, +a toward +x) */
  function drumRoom(id, kind, cx, cz, r, y, h, doorA, doorW, o) {
    const ri = r3(r - 0.32), n = r >= 10 ? 24 : 16;
    const sx = Math.sin(doorA || 0), cz0 = Math.cos(doorA || 0);
    return Object.assign({
      id: id, kind: kind,
      poly: circle(ri, n, cx, cz),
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
      id: 'manor_hall', poly: rect(12.8, 7.8, 0, -4.8), y: 0.7, inset: true, levels: [{ h: 4.2 }], wall: 0.32, roof: 'gable', pitch: pt(0.75),
      doors: [{ at: [0, -0.9], w: 1.4 }], program: ['living', 'bedroom', 'study']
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
      id: 'warehouse', poly: rect(20.2, 9.2), y: 0.4, inset: true, levels: [{ h: 4.2 }], wall: 0.45, roof: 'gable', pitch: pt(0.64),
      doors: [{ at: [0, 4.6], w: 2.2 }, { at: [-10.1, 0], w: 1.0 }], program: ['store', 'store']
    }],
    note: 'battered rammed-earth warehouse with Ancient scrap-plate double doors and loading platform'
  });
  add({
    key: 'dalab_smithy', name: 'Scrap smithy', wealth: PEASANT, types: ['industry'], lot: [20, 14],
    rooms: [{
      id: 'smithy', kind: 'smithy', poly: rect(9.6, 5.4, 0, -0.8), y: 0.05, h: 3.1,
      doors: [{ at: [0, 1.9], w: 2.2, swing: 'none' }]
    }],
    note: 'rammed-earth three-wall open-fronted smithy shed under stone-weighted corrugate with beehive kiln and scrap anvil'
  });
  add({
    key: 'dalab_workshop', name: 'Workshop', wealth: MID, types: ['industry', 'market/shop'], lot: [17, 12],
    bodies: [{
      id: 'workshop', poly: rect(8.2, 6.4), y: 0.3, inset: true, levels: [{ h: 3.0 }], wall: 0.35, roof: 'hip', pitch: pt(0.67),
      doors: [{ at: [-1.2, 3.2], w: 1.1 }], program: ['workshop']
    }],
    note: 'rammed-earth craft block with drum back corners; the corrugate drying lean-to on +x is open'
  });
  add({
    key: 'dalab_shops', name: 'Shop row', wealth: MID, types: ['market/shop'], lot: [20, 14],
    bodies: [{
      id: 'shops', poly: rect(11.4, 6.4), y: 0.3, inset: true,
      levels: [{ h: 3.2 }, { h: 2.6, poly: rect(4.8, 5.6) }],
      wall: 0.32, roof: 'hip', pitch: pt(0.62),
      doors: [{ at: [-3.5, 3.2], w: 0.9 }, { at: [1.5, 3.2], w: 0.9 }, { at: [5.4, 3.2], w: 0.9 }],
      program: [['shop', 'shop', 'shop'], ['store']]
    }],
    note: 'three awninged counter shops in one rammed-earth block, the middle bay rising two storeys'
  });
  add({
    key: 'dalab_potter', name: "Potter's workshop", wealth: MID, types: ['industry', 'market/shop'], lot: [18, 14],
    rooms: [drumRoom('potter', 'workshop', -2.5, -1.0, 3.6, 0, 2.8, 0.6, 1.0)],
    note: 'the round earth throwing room; the beehive kiln, clay pit, and thatch pot-drying lean-to stand in the yard'
  });
  add({
    key: 'dalab_weaver', name: "Weaver's workshop", wealth: MID, types: ['industry', 'market/shop'], lot: [16, 18],
    rooms: [{
      id: 'loom_hall', kind: 'workshop', poly: rect(8.6, 5.8, 0.4, 0.2), y: 0.3, h: 3.0,
      doors: [{ at: [1.5, 3.1], w: 1.8, swing: 'none' }]
    }],
    note: 'half-open post-and-earth loom hall with dyed cloth lines out front'
  });
  add({
    key: 'dalab_dyer', name: "Dyer's yard", wealth: PEASANT, types: ['industry'], lot: [18, 12],
    bodies: [{
      id: 'dye_store', poly: rect(5.5, 4.6, -4.0, -2.0), y: 0, inset: true, levels: [{ h: 2.9 }], wall: 0.32, roof: 'hip', pitch: pt(0.68),
      doors: [{ at: [-4.0, 0.3], w: 1.0 }], program: ['store']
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
    bodies: [{
      id: 'terrace', poly: rect(16.0, 6.4), y: 0.3, inset: true, levels: [{ h: 2.6 }], wall: 0.3, roof: 'hip', pitch: pt(0.94),
      doors: [{ at: [-6.8, 3.2], w: 0.9 }, { at: [-1.2, 3.2], w: 0.9 }, { at: [4.4, 3.2], w: 0.9 }],
      program: ['cottage', 'cottage', 'cottage']
    }],
    note: 'three joined rammed-earth peasant cells separated by proud party walls under one shared thatch hip'
  });
  add({
    key: 'dalab_tenement', name: 'Stacked house', wealth: PEASANT, types: MF, units: 4, lot: [16, 14],
    bodies: [{
      id: 'tenement', poly: rect(10.4, 7.6), y: 0.3, inset: true,
      levels: [{ h: 2.8 }, { h: 2.6 }], wall: 0.3, roof: 'hip', pitch: pt(0.68),
      doors: [{ at: [-3.2, 3.8], w: 1.0 }, { at: [2.6, 3.8], w: 1.0 }],
      program: [['cottage', 'cottage'], ['cottage', 'cottage']]
    }],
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
      id: 'scribes', poly: rect(17.8, 8.8), y: 0.9, inset: true, levels: [{ h: 4.0 }], wall: 0.34, roof: 'gable', pitch: pt(0.71),
      doors: [{ at: [0, 4.4], w: 1.5 }], program: ['dalab_prompt', 'library', 'study']
    }],
    note: 'God-lit timber-and-stone hall behind the stele court where scribes copy reformed fixed-width prompts'
  });
  add({
    key: 'dalab_inn', name: "Travellers' inn", wealth: MID, types: ['market/shop', 'multi-family dwelling'], residence: false, lot: [32, 30],
    bodies: [{
      id: 'lodge', poly: rect(15.2, 6.6, 0, -7.3), y: 0, inset: true,
      levels: [{ h: 2.8 }, { h: 2.4 }], wall: 0.32, roof: 'hip', pitch: pt(0.85),
      doors: [{ at: [0, -4.0], w: 1.6 }],
      program: [['tavern', 'kitchen'], ['dormitory', 'dormitory']]
    }],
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
      id: 'guard_hall', poly: rect(16.8, 7.4, 0, -6.4), y: 0.5, inset: true, levels: [{ h: 5.4 }], wall: 0.4, roof: 'gable', pitch: pt(0.84),
      doors: [{ at: [-1.95, -2.7], w: 2.1 }], program: ['barracks', 'armoury']
    }],
    rooms: [drumRoom('giant_hut', 'barracks', 9.0, 3.0, 4.4, 0, 4.8, -Math.PI / 2, 1.8)],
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
    bodies: [
      {
        id: 'reading_hall', poly: rect(20.6, 10.2, 0, -8.5), y: 0.45, inset: true, levels: [{ h: 8.2 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [0, -3.4], w: 2.6 }], program: ['library', 'study', 'hall']
      },
      {
        id: 'archive_wing', poly: rect(4.8, 10.2, -15.3, 1.5), y: 0.45, inset: true, levels: [{ h: 4.4 }], wall: 0.36, roof: 'flat',
        doors: [{ at: [-12.9, 1.5], w: 1.5 }], program: ['library', 'store']
      },
      {
        id: 'scriptorium_wing', poly: rect(4.8, 10.2, 15.3, 1.5), y: 0.45, inset: true, levels: [{ h: 4.4 }], wall: 0.36, roof: 'flat',
        doors: [{ at: [12.9, 1.5], w: 1.5 }], program: ['study', 'study']
      }
    ],
    rooms: [
      drumRoom('drum_w', 'study', -14.6, 10.0, 3.1, 0.45, 5.2, Math.PI * 0.5 + 0.4, 1.2),
      drumRoom('drum_e', 'study', 14.6, 10.0, 3.1, 0.45, 5.2, -Math.PI * 0.5 - 0.4, 1.2)
    ],
    note: 'the Order of Historians\' battered reading hall, arcaded archive & scriptorium wings, and twin front drum pavilions'
  });
  add({
    key: 'dalab_halls', name: 'Halls of Reformation', wealth: PRIEST, types: ['civic', 'religious', 'industry'], lot: [146, 146],
    rooms: [
      drumRoom('great_rotunda', 'dalab_prompt', 0, 0, 18.0, 1.35, 9.0, 0, 3.0),
      drumRoom('wing_ne', 'dalab_flesh_clinic', 30, 26, 7.0, 0, 5.2, Math.atan2(-30, -26), 1.5),
      drumRoom('wing_nw', 'dalab_flesh_clinic', -30, 26, 7.0, 0, 5.2, Math.atan2(30, -26), 1.5),
      drumRoom('wing_se', 'dalab_vat_hall', 30, -26, 7.0, 0, 5.2, Math.atan2(-30, 26), 1.5),
      drumRoom('wing_sw', 'dalab_vat_hall', -30, -26, 7.0, 0, 5.2, Math.atan2(30, 26), 1.5),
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
      id: 'sanctum', poly: rect(9.8, 7.8), y: 1.35, inset: true, levels: [{ h: 4.8 }], wall: 0.42, roof: 'hip', pitch: pt(0.8),
      doors: [{ at: [-1.8, 3.9], w: 2.0 }], program: ['dalab_prompt']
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
      id: 'summit_temple', poly: rect(7.1, 5.65, 0, -3.5), y: 15.97, inset: true, levels: [{ h: 3.6 }], wall: 0.36, roof: 'hip', pitch: pt(0.8),
      doors: [{ at: [0, -0.68], w: 1.3 }], program: ['shrine']
    }],
    rooms: [drumRoom('summit_priest', 'study', -8.5, 4.5, 2.6, 15.0, 2.7, Math.PI * 0.6, 1.0)],
    note: 'summit temple (0.72x) and priest\'s drum house atop the 15 m dual-stair ceremonial earth mound'
  });
  add({
    key: 'dalab_high_mound', name: "High Priest's mound", wealth: PRIEST, types: ['religious', 'civic'], lot: [160, 170],
    bodies: [{
      id: 'high_temple', poly: rect(9.8, 7.8, 0, -6.0), y: 27.35, inset: true, levels: [{ h: 4.8 }], wall: 0.42, roof: 'hip', pitch: pt(0.8),
      doors: [{ at: [-1.8, -2.1], w: 2.0 }], program: ['dalab_prompt']
    }],
    rooms: [
      drumRoom('west_priest', 'study', -13, 6, 3.2, 26.0, 2.9, Math.PI * 0.55, 1.1),
      drumRoom('east_priest', 'bedroom', 13, 6, 3.2, 26.0, 2.9, -Math.PI * 0.55, 1.1)
    ],
    note: 'the High Priest\'s summit temple and twin flanking drum halls atop the 26 m Cahokian earthwork-ringed mound'
  });
  add({
    key: 'dalab_palace_mound', name: "High Priest's palace mound", wealth: PRIEST, types: ['religious', 'civic'], lot: [100, 110],
    bodies: [
      {
        id: 'lower_terrace', poly: rect(25.6, 6.3, 0, 30.25), y: 4.59, inset: true, levels: [{ h: 4.47 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [0, 33.4], w: 2.4 }], program: ['audience', 'guard', 'antechamber']
      },
      {
        id: 'mid_terrace', poly: rect(19.6, 5.8, 0, 26.0), y: 9.26, inset: true, levels: [{ h: 3.74 }], wall: 0.42, roof: 'flat',
        doors: [{ at: [0, 28.9], w: 1.8 }], program: ['hall', 'study']
      },
      {
        id: 'upper_terrace', poly: rect(15.6, 5.3, 0, 22.25), y: 13.21, inset: true, levels: [{ h: 4.1 }], wall: 0.42, roof: 'flat',
        doors: [{ at: [0, 24.9], w: 1.8 }], program: ['living', 'bedroom']
      },
      {
        id: 'palace_sanctum', poly: rect(10.3, 8.2, 0, -7.0), y: 18.42, inset: true, levels: [{ h: 4.8 }], wall: 0.42, roof: 'hip', pitch: pt(0.8),
        doors: [{ at: [-1.85, -2.9], w: 2.0 }], program: ['dalab_prompt']
      },
      {
        id: 'west_wing', poly: rect(6.8, 11.8, -12.5, -2.0), y: 17.0, inset: true, levels: [{ h: 4.4 }], wall: 0.4, roof: 'hip', pitch: pt(0.6),
        doors: [{ at: [-9.1, 1.5], w: 1.3 }], program: ['bedroom', 'study']
      },
      {
        id: 'east_wing', poly: rect(6.8, 11.8, 12.5, -2.0), y: 17.0, inset: true, levels: [{ h: 4.4 }], wall: 0.4, roof: 'hip', pitch: pt(0.6),
        doors: [{ at: [9.1, 1.5], w: 1.3 }], program: ['library', 'store']
      }
    ],
    note: 'three stepped stone ranges cut into the mound\'s front slope (each range\'s y and h are its drawn block\'s: the mound profile at its face, less 0.3 m, and the range height plus 0.3, the lower two held under the next range\'s body by their 0.2 m roofs; the as-built storey-y check, 2026-12-08; the mound hollowed round them, 2026-12-10) and the summit palace sanctum with its two wings'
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
      id: 'ward', poly: rect(19.8, 8.8), y: 0.6, inset: true, levels: [{ h: 4.4 }], wall: 0.4, roof: 'hip', pitch: pt(0.62),
      doors: [{ at: [0, 4.4], w: 1.8 }], program: ['dormitory', 'dalab_flesh_clinic']
    }],
    rooms: [drumRoom('dispensary', 'workshop', 13.2, -1.0, 2.8, 0.6, 3.8, 0.9, 1.0)],
    note: 'God-lit stone ward hall and adjoining round herb dispensary drum on a raised platform'
  });
  add({
    key: 'dalab_ranch', name: 'Ranch', wealth: MID, types: ['farm'], residence: true, units: 1, lot: [126, 126],
    bodies: [{
      id: 'ranch_house', poly: rect(9.4, 6.9, -30, 34), y: 0.7, inset: true, levels: [{ h: 2.8 }], wall: 0.24, roof: 'hip', pitch: pt(0.74),
      doors: [{ at: [-31.0, 37.45], w: 0.95 }], program: ['cottage']
    }],
    rooms: [{
      id: 'barn_front', kind: 'stable', poly: rect(20.6, 5.2, -30, 10.8), y: 0.3, h: 3.6,
      doors: [{ at: [-30, 13.4], w: 3.0, swing: 'none' }]
    }],
    note: 'the ranch house on its plinth and the open-sided thatch lizard barn; the four rail paddocks and stone monster pen are open'
  });

  /* ================================================================ 6. REVAMP GROWN WORKS, CLINICS, GIANT ORDER, LOGISTICS & CENSUS TRADES (74b..74f) */
  add({
    key: 'dalab_biogel_vat', name: 'Crop-vat biogel hall', wealth: MID, types: ['industry', 'civic'], lot: [30, 28],
    bodies: [{
      id: 'vat_hall', poly: rect(22.6, 15.2), y: 0.4, inset: true, levels: [{ h: 4.8 }], wall: 0.42, roof: 'gable', pitch: pt(0.31),
      doors: [{ at: [0, 7.6], w: 2.2 }], program: ['dalab_vat_hall', 'store']
    }],
    note: 'rammed-earth fermentation hall behind the open-slatted glazed stoneware biogel tun gallery'
  });
  add({
    key: 'dalab_cryo_sanctum', name: 'Cryo-sanctum', wealth: PRIEST, types: ['religious', 'civic'], lot: [30, 32],
    rooms: [drumRoom('cryo_rotunda', 'dalab_cryo', 0, 0, 11.5, 1.1, 6.2, 0, 2.2)],
    note: 'polygonal cyclopean rotunda housing salvaged Ancient cryo-vats under a two-order portal'
  });
  add({
    key: 'dalab_gene_garden', name: 'Gene garden', wealth: PRIEST, types: ['farm', 'civic'], lot: [34, 28],
    rooms: [drumRoom('specimen_drum', 'study', 8.0, -6.0, 3.8, 0, 3.2, -0.6, 1.1)],
    note: 'glazed stoneware specimen drum inside the walled cultivar beds, cultured-hide shades, and living root bridge'
  });
  add({
    key: 'dalab_seed_bank', name: 'Seed and specimen bank', wealth: PRIEST, types: ['civic', 'farm', 'infrastructure'], lot: [18, 20],
    rooms: [drumRoom('cold_store', 'store', 0, 0, 5.6, 0.65, 4.4, 0, 1.25)],
    note: 'sealed battered earth and glazed stoneware cold-vault storing seed amphorae and Dagod\'s Tokens'
  });
  add({
    key: 'dalab_specimen_house', name: 'Specimen and conditioning compound', wealth: PRIEST, types: ['civic'], lot: [38, 34],
    bodies: [{
      id: 'exp_ward', poly: rect(22.4, 9.6, 0, -7.45), y: 0.5, inset: true, levels: [{ h: 4.8 }], wall: 0.42, roof: 'flat',
      doors: [{ at: [-1.35, -2.65], w: 2.1 }], program: ['guard', 'dormitory', 'dalab_flesh_clinic']
    }],
    note: 'high-walled experimental ward and shock-troop conditioning compound'
  });
  add({
    key: 'dalab_reformation_clinic', name: "Flesh-shaper's clinic", wealth: CIVIC, types: ['civic', 'religious'], lot: [36, 28],
    rooms: [
      drumRoom('grafting_rotunda', 'dalab_flesh_clinic', 0, -3.2, 5.6, 0.65, 4.8, 0, 2.0),
      drumRoom('reagent_drum', 'dalab_vat_hall', 9.8, -3.4, 3.6, 0.65, 3.6, -0.55, 1.1)
    ],
    bodies: [{
      id: 'recovery_ward', poly: rect(7.6, 9.0, -9.8, -3.4), y: 0.65, inset: true, levels: [{ h: 3.9 }], wall: 0.36, roof: 'hip', pitch: pt(0.5),
      doors: [{ at: [-9.8, 1.1], w: 1.2 }], program: ['dormitory', 'study']
    }],
    note: 'cream-and-teal glazed grafting rotunda (flesh_shaper fitter), recovery ward, and copper-hooded reagent drum'
  });
  add({
    key: 'dalab_giant_hall', name: 'Giant clan longhouse', wealth: CIVIC, types: MF, residence: true, units: 4, lot: [36, 24],
    bodies: [{
      id: 'giant_longhouse', poly: rect(27.6, 11.8, 0, -1.2), y: 0.96, inset: true, levels: [{ h: 5.8 }], wall: 0.45, roof: 'gable', pitch: pt(0.62),
      doors: [{ at: [-2.85, 4.7], w: 2.1 }], program: ['barracks', 'hall', 'kitchen']
    }],
    rooms: [drumRoom('hormone_dispensary', 'dalab_hormone', 12.2, 5.2, 3.1, 0, 3.2, -Math.PI * 0.45, 1.0)],
    note: 'cyclopean-footed Giant batch longhouse and the priests\' exogenous hormone-ration dispensary drum'
  });
  add({
    key: 'dalab_giant_household', name: 'Giant lineage compound', wealth: CIVIC, types: MF, residence: true, units: 2, lot: [38, 34],
    rooms: [
      drumRoom('giant_drum_w', 'barracks', -8.2, -5.6, 5.4, 0.4, 5.2, 0.38, 2.0),
      drumRoom('giant_drum_e', 'bedroom', 8.2, -5.6, 5.4, 0.4, 5.2, -0.38, 2.0),
      drumRoom('steward_drum', 'dalab_hormone', 10.2, 6.8, 3.0, 0, 2.8, -Math.PI * 0.6, 1.0)
    ],
    note: 'four-armed Giant clan drums around a cyclopean yard with a human steward and ration house'
  });
  skip('dalab_capstan_yard', 'Giant capstan yard', 'open-air Giant capstan, greased megalith sledgeway, and shear-legs hoist', ['industry', 'civic'], [32, 28]);
  add({
    key: 'dalab_caravan_yard', name: 'Great Caravan staging yard', wealth: MID, types: ['market', 'infrastructure'], lot: [42, 36],
    bodies: [{
      id: 'weigh_house', poly: rect(11.8, 7.2, -9.5, -10.2), y: 0.4, inset: true, levels: [{ h: 3.2 }, { h: 2.8 }], wall: 0.35, roof: 'hip', pitch: pt(0.58),
      doors: [{ at: [-9.5, -6.6], w: 1.6 }], program: [['shop', 'store'], ['study', 'bedroom']]
    }],
    note: 'two-storey caravan counting house inside the walled pack-lizard staging court'
  });
  add({
    key: 'dalab_road_station', name: 'Road relay station', wealth: CIVIC, types: ['civic', 'infrastructure'], residence: true, units: 1, lot: [30, 26],
    bodies: [{
      id: 'relay_lodge', poly: rect(10.2, 6.2, -4.8, -6.4), y: 0, inset: true, levels: [{ h: 3.1 }], wall: 0.32, roof: 'hip', pitch: pt(0.62),
      doors: [{ at: [-4.8, -3.3], w: 1.25 }], program: ['cottage', 'store']
    }],
    note: 'courier lodge beside the changing stalls, granary pit, and 13.5 m heliograph signal-mirror mast'
  });
  add({
    key: 'dalab_tithe_barn', name: 'Realm tithe barn', wealth: CIVIC, types: ['civic', 'industry'], lot: [44, 24],
    bodies: [
      {
        id: 'tithe_barn', poly: rect(27.0, 13.0, -5.2, -1.0), y: 0.6, inset: true, levels: [{ h: 5.8 }], wall: 0.45, roof: 'gable', pitch: pt(0.58),
        doors: [{ at: [-5.2, 5.5], w: 2.1 }], program: ['store', 'store', 'workshop']
      },
      {
        id: 'counting_house', poly: rect(10.4, 14.6, 14.2, -0.5), y: 0.6, inset: true, levels: [{ h: 4.2 }, { h: 3.4 }], wall: 0.42, roof: 'hip', pitch: pt(0.4),
        doors: [{ at: [14.2, 6.8], w: 1.8 }], program: [['hall', 'study'], ['study', 'library']]
      }
    ],
    note: '30 m aisled tithe barn with Giant haulage doors and two-storey stone Counting House'
  });
  skip('dalab_causeway', 'Raised earth causeway', 'open raised ceremonial and caravan earth embankment with stone culverts', ['infrastructure', 'religious'], [16, 36]);
  add({
    key: 'dalab_bakehouse', name: 'Bake house', wealth: PEASANT, types: ['shop', 'industry'], lot: [20, 18],
    rooms: [drumRoom('knead_drum', 'kitchen', -4.4, -2.0, 3.8, 0, 2.8, 0.35, 1.1)],
    note: 'round earth kneading drum beside twin outdoor beehive clay ovens and slatted loaf-cooling pergola'
  });
  add({
    key: 'dalab_butcher', name: "Butcher's shop and yard", wealth: PEASANT, types: ['shop', 'industry'], lot: [20, 18],
    bodies: [{
      id: 'butcher_shop', poly: rect(7.0, 5.0, -4.2, 2.6), y: 0, inset: true, levels: [{ h: 3.0 }], wall: 0.28, roof: 'hip', pitch: pt(0.73),
      doors: [{ at: [-4.2, 5.1], w: 1.15 }], program: ['shop']
    }],
    note: 'front butcher shop in a walled lizard-dressing yard'
  });
  add({
    key: 'dalab_brewhouse', name: 'Brewhouse', wealth: MID, types: ['industry', 'shop'], lot: [24, 18],
    bodies: [{
      id: 'mash_hall', poly: rect(18.8, 8.0, 0, -2.8), y: 0.38, inset: true, levels: [{ h: 3.9 }], wall: 0.38, roof: 'gable', pitch: pt(0.56),
      doors: [{ at: [-2.5, 1.2], w: 1.5 }], program: ['dalab_vat_hall', 'store']
    }],
    note: 'mash and copper-kettle hall behind four glazed stoneware fermentation tuns'
  });
  skip('dalab_tannery', 'Tannery pit shed', 'open sunken mordant-pit court and open-sided fleshing shed', ['industry'], [24, 20]);
  skip('dalab_boatyard', 'River boatyard', 'open-fronted boatbuilding berth and greased launch skids', ['industry'], [20, 26]);
  add({
    key: 'dalab_guildhall', name: "Traders' guild hall", wealth: CIVIC, types: ['civic', 'market'], lot: [26, 20],
    bodies: [{
      id: 'guild_hall', poly: rect(20.6, 12.6), y: 0.85, inset: true, levels: [{ h: 4.0 }, { h: 3.2 }], wall: 0.42, roof: 'hip', pitch: pt(0.38),
      doors: [{ at: [0, 6.3], w: 1.75 }], program: [['hall', 'shop', 'store'], ['study', 'library', 'study']]
    }],
    note: 'two-storey colonnaded Traders\' and Caravaneers\' Guild Hall'
  });
  add({
    key: 'dalab_funerary_court', name: 'Court of Return', wealth: PRIEST, types: ['religious', 'civic'], lot: [34, 32],
    rooms: [drumRoom('return_tholos', 'dalab_tholos', 0, -7.8, 5.4, 0, 3.2, 0, 1.9)],
    note: 'Thracian crepis-ringed tumulus tholos chamber approached by a dromos inside the walled biocompost grove court'
  });
  skip('dalab_fishdock', 'River fishing dock', 'open timber pile-landing, drying racks, and beehive smoker', ['industry', 'farm'], [18, 24]);
  skip('dalab_minehead', 'Mine head', 'hillside adit portal, open shaft windlass, and ore sorting bins', ['industry'], [24, 22]);
  skip('dalab_quarry', 'Stone quarry', 'open stepped andesite quarry benches and open-sided masons\' shed', ['industry'], [28, 24]);
  add({
    key: 'dalab_dairy', name: 'Spring-house dairy', wealth: PEASANT, types: ['farm', 'industry'], lot: [20, 18],
    rooms: [drumRoom('spring_dairy', 'workshop', -3.6, -1.6, 3.8, 0.44, 2.8, 0, 1.1)],
    note: 'thick-walled turfed earth spring-house dairy beside the slatted cheese-press porch'
  });
  add({
    key: 'dalab_fowl_yard', name: 'Swine sty and duck yard', wealth: PEASANT, types: ['farm'], residence: true, units: 1, lot: [22, 20],
    rooms: [drumRoom('keeper_hut', 'cottage', -5.4, -4.4, 2.8, 0, 2.4, 0.5, 0.95)],
    note: 'keeper\'s round earth hut inside the walled swine sty and stilt-coop duck pond yard'
  });

  IX.sets.add({ set: 'dalab', title: 'Dalab: Theocracy of the Lowlands and Mound Cities', culture: 'dalab', items: L });
})(KratorInteriors);
