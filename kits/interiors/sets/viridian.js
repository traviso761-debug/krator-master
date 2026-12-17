/* ======================== Interior set: Viridian Thought (settlements/viridian) ========================
   The Order of Viridian Thought's tea works and herb houses (settlements/viridian/src/89qv-vt-works.js) and the estate's
   pieces (89qw-vt-estate.js), on the Qiblai qnStack / qnCube contract: each body is the builder's qnStack, its storeys
   battered as qnStack draws them, so the hollow pack (kits/xanadu 89yh, VAUTO) matches every storey and the builder's
   qnDoor cuts its door. Measures are the builders' own (origin at the plot centre, +z the front). 2026-12-16.
   Open pieces stay solid or open: the shade house, the log yard, the tasting pavilion, the tea terrace, the physic
   garden (its pavilion is open), the drying house's two rack halls, the still-room's Bitter Room (a locked cube with no
   doorway), the rolling hall's steaming room.
   Furniture culture: 'qiblai'.
   ====================================================================================================== */
(function (IX) {
  'use strict';
  if (!IX || !IX.sets || IX.sets.byName.viridian) return;
  const rect = IX.sets.shape.rect;
  const STEEP = { w: 0.88, riser: 0.22, tread: 0.22 };

  /* a qnStack(cx, y, cz, w, d, 0, hs) as a body, every storey planned on the ground storey's plan (as sets/qiblai.js
     plans its stacks): an upper storey's own battered plan (0.98 of the one below) leaves no strip along a wall that a
     flight fits on both floors, and its block still matches the shell (VAUTO.match: corners within 0.6 m) */
  /* the floor 1.5 cm over the builder's plinth or ground (the seating rule, PART_SEAT in core/engine/30-geo.js and
     core/modhouse; tools/check_coplanar.py): the hollow pass lays the floor at the body's y, which was the plinth's top; 1.2 cm stands on the check's own line */
  const SEAT = 0.015;
  /* a piece built on bare ground (the grange's lodge, the pluckers' shelter): its floor 15 cm up over a filled base (69e6's
     flush fills under a floor higher than its block's foot), clear of a pad levelled to the decimetre (the open world's
     terrace cuts), whose ground stood over the floor in the first shots */
  const GROUND_FLOOR = 0.15;
  function qBody(id, cx, cz, w, d, y, hs, doors, program, fixtures) {
    const levels = hs.map(function (h) { return { h: h }; });
    const b = { id: id, poly: rect(w, d, cx, cz), y: Math.round((y + SEAT) * 1000) / 1000, levels: levels, wall: 0.38, roof: 'flat', doors: doors, program: program, stair: STEEP };
    if (fixtures) b.fixtures = fixtures;
    return b;
  }

  IX.sets.add({
    set: 'viridian',
    title: 'Viridian Thought: the tea works, the herb houses and the estate',
    culture: 'qiblai',
    items: [
      /* the withering loft (V0, 60 m): the weighing floor under the louvred tray storeys (timber frame, not a block) */
      { key: 'qb_vt_wither', name: 'Withering loft', wealth: 0.45, types: ['industry'], lot: [62, 28],
        bodies: [qBody('floor', 0, 0, 60, 14, 0.6, [3.6],
          [{ at: [-24, 7], w: 2.0 }, { at: [0, 7], w: 2.0 }, { at: [24, 7], w: 2.0 }],
          [['workshop', 'store', 'workshop', 'store', 'workshop']])],   /* (five: four set a partition's end in the middle door) */
        note: 'the ground storey of the loft: the leaf weighed in and the trays carried up' },
      /* the rolling hall in front (its twenty drawn tables kept clear) and the firing hall behind (its stove bench and
         sixteen woks), the firing hall entered by its stoke door on the east end */
      { key: 'qb_vt_roll_fire', name: 'Rolling and firing hall', wealth: 0.5, types: ['industry'], lot: [54, 32],
        bodies: [
          qBody('rolling', 0, 8, 40, 14, 0.6, [4.6], [{ at: [0, 15], w: 2.4 }], [['workshop']],
            [{ id: 'tables-front', kind: 'bench', x: -0.35, z: 10.6, w: 35.6, d: 1.3, h: 0.85, reach: false },
             { id: 'tables-back', kind: 'bench', x: -0.35, z: 5.4, w: 35.6, d: 1.3, h: 0.85, reach: false }]),
          qBody('firing', 0, -7, 40, 16, 0.6, [5.4], [{ at: [20, -5], w: 1.6 }], [['workshop']],
            [{ id: 'stove-bench', kind: 'bench', x: 0, z: -7, w: 32.4, d: 3.0, h: 0.95, reach: false }])],
        note: 'twenty rolling tables; sixteen woks in the stove bench; the steaming room (a solid cube) at the west end' },

      { key: 'qb_vt_pack', name: 'Sorting and packing house', wealth: 0.5, types: ['industry', 'market/shop'], lot: [31, 18],
        bodies: [qBody('house', 0, -2, 30, 12, 0.6, [3.4, 3.0], [{ at: [0, 4], w: 2.0 }],
          [['workshop', 'workshop', 'store'], ['store', 'store']])],
        note: 'sieving and grading below, the graded tea stored above' },

      { key: 'qb_vt_still', name: 'Still-room and dispensary', wealth: 0.6, types: ['civic', 'industry'], lot: [33, 25],
        bodies: [qBody('house', -3, 0, 22, 16, 0.6, [3.6, 3.2], [{ at: [1.8, 8], w: 1.6 }],
          [['shop', 'workshop', 'kitchen'], ['store', 'study']],
          [{ id: 'simples', kind: 'bench', x: -5.4, z: 7.2, w: 4.6, d: 1.0, h: 2.4, reach: false }])],
        note: 'the dispensary behind its counter window, the stills and the syrup kitchen, the simples stored above' },

      { key: 'qb_vt_curing', name: 'Curing house', wealth: 0.35, types: ['industry'], lot: [21, 24],
        bodies: [qBody('house', 0, 0, 20, 14, 0.4, [2.8], [{ at: [0, 7], w: 1.4 }], [['store', 'store']])],
        note: 'the roots cured in sand beds in the dark' },

      { key: 'qb_vt_drying', name: 'Herb drying house (the store)', wealth: 0.35, types: ['industry', 'farm'], lot: [41, 31],
        bodies: [qBody('store', 0, -12, 24, 6, 0.5, [3.8], [{ at: [0, -9], w: 1.8 }], [['store', 'workshop']])],
        note: 'the closed store at the back of the court; the two rack halls are open' },

      { key: 'qb_vt_spring', name: 'Spring house and cistern', wealth: 0.5, types: ['religious', 'infrastructure'], lot: [12, 13],
        bodies: [qBody('house', 0, -2, 7, 6, 0.4, [3.2], [{ at: [0, 1], w: 1.2 }], [['shrine']])] },

      { key: 'qb_vt_grange', name: 'Dry garden grange (the lodge)', wealth: 0.35, types: ['farm', 'multi-family dwelling'], lot: [31, 27],
        bodies: [qBody('lodge', -6, -7.6, 14, 7.6, GROUND_FLOOR, [3.2, 2.8], [{ at: [-6, -3.8], w: 1.4 }],
          [['kitchen', 'living'], ['dormitory', 'dormitory']])],
        note: 'ten brothers: the hall and kitchen below, two dormitories above' },

      { key: 'qb_vt_shelter', name: 'Pluckers shelter', wealth: 0.25, types: ['farm', 'religious'], lot: [10, 8],
        bodies: [qBody('house', 0, -1.8, 6, 3.6, GROUND_FLOOR, [2.8], [{ at: [0, 0], w: 1.1 }], [['living']])] },

      { key: 'qb_vt_hermitage', name: 'Cloud hermitage', wealth: 0.2, types: ['religious'], lot: [6, 6],
        bodies: [qBody('cell', 0, -0.4, 3.6, 3.2, 0.5, [2.6], [{ at: [-0.6, 1.2], w: 0.8 }], [['cell']])] }
    ]
  });
})(typeof KratorInteriors !== 'undefined' ? KratorInteriors : null);
