/* ======================== Interior set: Xanadu (kits/xanadu) ========================
   The Sultanate of Xanadu's interiors (2026-11-09): one item per XA.def key (kits/xanadu/src/74-87c, registry keys xa_*,
   and the `_palopo` twins 88-xa-dress.js makes, `like` their base). Local frame = the builder's: origin at the plot centre on
   the ground, +z the front. Furniture culture: xanadu (kits/catalog/krator-master-furniture-xanadu.js; its chain eastabyss,
   generic: IX.CULTURE_FAMILY), the poor tier through generic. Wealth from the def's tag: poor 0.2, middle 0.5, rich 0.8, civic
   0.65. sets/README.md says how an item is written.
   The bodies are the builders' own wall blocks, read off the kit (every xnWall / vB block 2.2 m tall or more, per def: the
   2026-11-09 probe of dist/xanadu.html). A battered block (xnWall) leans in by the kit's xnBatterK and a stepped one sets
   back, so such a body is INSET (inset(): every storey planned on the footprint they all share, the doors moved onto it); the
   kit's pages draw its hollow walls 0.35 m thick on the blocks' faces (69e6), so their lean never reaches a room, and the
   strip of floor between is the wall's foot. The kit's pages draw these bodies hollow with the interiors on (kits/iziz-vernacular 69e6: a block matching a storey
   here). THE CITADEL (the owner, 2026-11-09): its defs (the Sultan's Palace, the Pleasure Dome of the Bay, the Grand Vizier's
   palace, the palace gate; settlements/xanadu/citadel/BLUEPRINT.md) are built by the citadel sessions (the Bay's dome hollow by its
   builder, 78d; the rest kits/interiors/sets/xanadu-citadel.js), so they stay skipped here; the Garden Pleasure Dome's item is below.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect;
  const r3 = function (v) { return Math.round(v * 1000) / 1000; };
  const POOR = 0.2, MID = 0.5, RICH = 0.8, CIVIC = 0.65;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  const HELD = 'built by the citadel sessions (2026-11-09)';   /* the Pleasure Domes: -pleasuredome; the palace, the Vizier's, the gate: -citadel */
  const SEATS = IX.SEAT_TYPES, SURFACE = IX.SURFACE_GROUP;
  const xaKind = function (k, spec, alias, w) { if (!IX.PROGRAMS[k]) { IX.PROGRAMS[k] = spec; IX.KIND_ALIAS[k] = alias; IX.KIND_WEIGHT[k] = w || 1.4; } };
  xaKind('xa_dream_nave', {
    require: [{ need: 'altar', types: ['altar', 'shrine'], n: 1 }, { need: 'turning gear', types: ['workstation', 'monument'], n: 1 }],
    optional: [{ types: ['seating', 'bench'], max: 4 }, { types: ['screen'], max: 2 }, { types: ['lamp', 'brazier'], max: 3 }, { types: ['banner', 'art'], max: 2 }, { types: ['table'], max: 1 }, SURFACE],
    extra: 6
  }, ['dream turning', 'dream nave', 'shrine', 'hall'], 1.6);
  xaKind('xa_waking', {
    require: [{ need: 'cup table', types: ['table'], n: 1 }, { need: 'seats', types: SEATS, n: 2 }],
    optional: [{ types: ['screen'], max: 2 }, { types: ['bed'], max: 2 }, { types: ['storage', 'vessel', 'shelf'], max: 2 }, { types: ['lamp'], max: 2 }, SURFACE],
    extra: 5
  }, ['waking booths', 'cup house', 'fast hall', 'refectory', 'shrine', 'hall'], 1.2);
  xaKind('xa_theodiga', {
    require: [{ need: 'altar', types: ['altar', 'shrine'], n: 1 }, { need: 'sacred monument', types: ['monument'], n: 1 }],
    optional: [{ types: ['monument'], max: 3 }, { types: ['shrine'], max: 3 }, { types: ['lamp', 'brazier'], max: 4 }, { types: ['seating', 'bench'], max: 4 }, { types: ['banner', 'statue', 'art'], max: 3 }, { types: ['table'], max: 1 }, SURFACE],
    extra: 6
  }, ['sanctum', 'wheel house', 'offering hall', 'inner court', 'protectors', 'ancestors hall', 'founders', 'shrine', 'audience'], 1.8);
  xaKind('xa_prism_work', {
    require: [{ need: 'optical bench', types: ['workstation'], n: 1 }, { need: 'colour shelves', types: ['shelf', 'rack'], n: 1 }],
    optional: [{ types: ['workstation'], max: 2 }, { types: ['statue', 'monument', 'shrine'], max: 2 }, { types: ['screen', 'banner'], max: 2 }, { types: ['desk', 'table'], max: 2 }, { types: ['rack', 'storage'], max: 2 }, { types: ['lamp'], max: 2 }, SURFACE],
    extra: 5
  }, ['prism workshop', 'prism gallery', 'shrine bow', 'colour library', 'workshop', 'library', 'study'], 1.5);
  xaKind('xa_assay', {
    require: [{ need: 'assay furnace', types: ['stove'], n: 1 }, { need: 'bench', types: ['workstation'], n: 1 }],
    optional: [{ types: ['workstation'], max: 2 }, { types: ['storage', 'shelf', 'rack'], max: 3 }, { types: ['table', 'counter'], max: 1 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 5
  }, ['assay', 'mint', 'workshop', 'store'], 1.4);
  xaKind('xa_apothecary', {
    require: [{ need: 'still or press', types: ['workstation'], n: 1 }, { need: 'press cabinet', types: ['storage'], n: 1 }],
    optional: [{ types: ['storage', 'shelf', 'vessel', 'rack'], max: 4 }, { types: ['workstation'], max: 2 }, { types: ['table', 'desk'], max: 1 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 5
  }, ['still-room', 'apothecary', 'treasury', 'vault', 'workshop', 'study'], 1.4);
  xaKind('xa_fort_guard', {
    require: [{ need: 'arms', types: ['rack', 'weapon'], n: 1 }, { need: 'garrison monument', types: ['monument'], n: 1 }],
    optional: [{ types: ['monument'], max: 2 }, { types: ['workstation'], max: 2 }, { types: ['rack', 'weapon', 'storage'], max: 3 }, { types: ['stack'], max: 1 }, { types: SEATS, max: 2 }, { types: ['table'], max: 1 }, { types: ['banner', 'art'], max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 5
  }, ['gatehouse deep', 'gatehouse', 'muster', 'watch', 'drill court', 'bowyers', 'guard', 'barracks', 'armoury', 'vault', 'school'], 1.4);
  /* the kit's batter (72-xa-helpers.js xnBatterK): the top of a w x h x d block is k times its base */
  function batK(w, h, d) { const want = 1 - 2 * h * 0.088 / Math.min(w, d); return want > 0.94 ? 0.96 : want > 0.89 ? 0.92 : want > 0.83 ? 0.86 : 0.8; }
  /* a body planned INSIDE the builder's blocks (inset: kits/iziz-vernacular 69e6): every storey on the one footprint they all
     share (the top of a battered stack, the last stage of a stepped one), a 0.45 m wall; the doors drawn on the blocks' outer
     faces are moved in onto it, straight in from where they stand. P: [x0, x1, z0, z1] */
  function inset(P, id, o) {
    const w = r3(P[1] - P[0]), d = r3(P[3] - P[2]), cx = r3((P[0] + P[1]) / 2), cz = r3((P[2] + P[3]) / 2);
    const doors = (o.doors || []).map(function (D) {
      const x = D.at[0], z = D.at[1], ex = Math.min(Math.abs(x - P[0]), Math.abs(x - P[1])), ez = Math.min(Math.abs(z - P[2]), Math.abs(z - P[3]));
      const outX = x < P[0] || x > P[1], outZ = z < P[2] || z > P[3];
      const onX = outX && !outZ ? true : outZ && !outX ? false : ex < ez;
      const at = onX ? [x < cx ? P[0] : P[1], Math.max(P[2] + 0.6, Math.min(P[3] - 0.6, z))] : [Math.max(P[0] + 0.6, Math.min(P[1] - 0.6, x)), z < cz ? P[2] : P[3]];
      return Object.assign({}, D, { at: [r3(at[0]), r3(at[1])] });
    });
    return Object.assign({ id: id, poly: rect(w, d, cx, cz), y: o.y || 0, levels: o.hs.map(function (h) { return { h: h }; }), wall: o.wall == null ? 0.45 : o.wall,
      roof: o.roof || 'flat', doors: doors, program: o.program, inset: true }, o.windows === false ? { windows: false } : {});
  }
  /* a stack of battered storeys (xnStack, or xnWall blocks each on the last one's top) at (cx, cz), base w x d, storeys hs:
     planned on the top storey's top. o: {id, y, wall, roof, doors, program, flat: no batter (vB blocks), windows} */
  function stack(cx, cz, w, d, hs, o) {
    let ww = w, dd = d; if (!o.flat) hs.forEach(function (h) { const k = batK(ww, h, dd); ww *= k; dd *= k; });
    if (o.flat) return Object.assign({ id: o.id || 'house', poly: rect(w, d, cx, cz), y: o.y || 0, levels: hs.map(function (h) { return { h: h }; }),
      wall: o.wall == null ? 0.4 : o.wall, roof: o.roof || 'flat', doors: o.doors || [], program: o.program }, o.windows === false ? { windows: false } : {});
    return inset([cx - ww / 2, cx + ww / 2, cz - dd / 2, cz + dd / 2], o.id || 'house', Object.assign({}, o, { hs: hs }));
  }
  /* storeys that are separate blocks, each with its own base and centre ([[w, d, h, cx?, cz?], ...]): planned on the footprint
     every block holds (each battered block's top, unless o.flat) */
  function blocks(cx, cz, B, o) {
    const P = [-1e9, 1e9, -1e9, 1e9];
    B.forEach(function (b) { const k = o.flat ? 1 : batK(b[0], b[2], b[1]), x = b[3] == null ? cx : b[3], z = b[4] == null ? cz : b[4];
      P[0] = Math.max(P[0], x - b[0] * k / 2); P[1] = Math.min(P[1], x + b[0] * k / 2); P[2] = Math.max(P[2], z - b[1] * k / 2); P[3] = Math.min(P[3], z + b[1] * k / 2); });
    return inset(P, o.id || 'house', Object.assign({}, o, { hs: B.map(function (b) { return b[2]; }) }));
  }
  const L = [];
  const add = function (it) { L.push(Object.assign({ culture: 'xanadu' }, it)); return it; };
  const skip = function (key, name, types, why) { L.push({ key: key, name: name, types: types, skip: why }); };

  /* ================================================================ housing (74-xa-dwell.js) */
  add({ key: 'xa_poor_a', name: 'Earth farmhouse block', wealth: POOR, types: SF, lot: [18, 16],
    bodies: [stack(0, 0, 8.4, 7.2, [2.7, 2.6], { y: 0.5, doors: [{ at: [-1.6, 3.6], w: 1.4 }], program: [['living', 'store'], ['bedroom']] })],
    note: 'the earth block of two battered storeys; the upper door on the +x face (to the roof stair outside) is left to the plan\'s inner stair' });
  add({ key: 'xa_poor_b', name: 'Hill tenement row', wealth: POOR, types: MF, units: 3, lot: [20, 14],
    bodies: [stack(-5, 0, 5, 6.2, [2.5, 2.5], { id: 'unit1', y: 0.4, wall: 0.3, doors: [{ at: [-6.4, 3.1], w: 0.9 }], program: [['cottage'], ['bedroom']] }),
      stack(0, 0, 5, 6.6, [2.5, 2.5, 2.5], { id: 'unit2', y: 0.4, wall: 0.3, doors: [{ at: [-1.4, 3.3], w: 0.9 }], program: [['cottage'], ['bedroom'], ['store']] }),
      stack(5.2, 0, 5.4, 6.4, [2.5, 2.5], { id: 'unit3', y: 0.4, wall: 0.3, doors: [{ at: [3.6, 3.2], w: 0.9 }], program: [['cottage'], ['bedroom']] })],
    note: 'three narrow earth houses in a row, each its own body and household' });
  add({ key: 'xa_poor_c', name: 'Timber shack', wealth: POOR, types: SF, lot: [14, 13],
    bodies: [stack(0, 0, 6.4, 5.2, [2.5], { y: 0.6, flat: true, wall: 0.15, roof: 'gable', doors: [{ at: [-1.3, 2.6], w: 0.9 }], program: ['cottage'] })] });
  add({ key: 'xa_mid_a', name: 'Town house', wealth: MID, types: SF, lot: [14, 14],
    bodies: [stack(0, 0, 9.4, 8.8, [3.2, 3, 2.9], { y: 0.6, doors: [{ at: [-1.4, 4.4], w: 1.2 }], program: [['living', 'kitchen', 'store'], ['bedroom'], ['bedroom']] })] });
  add({ key: 'xa_mid_b', name: 'Courtyard house', wealth: MID, types: SF, lot: [19, 19],
    bodies: [stack(0, -3.4, 11, 7, [3.1, 3], { doors: [{ at: [0, 0.1], w: 1.3 }], program: [['living', 'kitchen'], ['bedroom', 'bedroom']] })],
    note: 'the house block at the back of its court; the court walls and the gate are left out' });
  add({ key: 'xa_mid_c', name: 'Tenement', wealth: MID, types: MF, units: 3, lot: [19, 16],
    bodies: [blocks(0, 0, [[13, 10, 3.6], [12.48, 9.6, 3], [11.98, 9.22, 3], [11.5, 8.85, 3]], { y: 0, doors: [{ at: [-6.5, -2], w: 1.1 }],
      program: [['shop', 'store'], ['living', 'bedroom'], ['living', 'bedroom'], ['living', 'bedroom']] })],
    note: 'a shop and three flats, each storey its own stepped block; the roof hut over the stair (2.8 m square) is left out' });
  add({ key: 'xa_rich_a', name: 'Manor', wealth: RICH, types: SF, lot: [26, 30],
    bodies: [stack(0, 0, 18, 13, [3.8, 3.6, 3.4], { y: 1.3, doors: [{ at: [0, 6.5], w: 1.6 }],
      program: [['hall', 'living', 'kitchen', 'store'], ['bedroom', 'bedroom', 'study', 'bath'], ['bedroom', 'bedroom', 'library']] })],
    note: 'the door stands in its porch 1.1 m out from the face; planned on the face' });
  add({ key: 'xa_rich_b', name: 'Hillside manor', wealth: RICH, types: SF, lot: [32, 26],
    bodies: [stack(5.5, 4.5, 11, 7, [3.4, 3], { id: 'lower', doors: [{ at: [3.5, 8], w: 1.4 }], program: [['hall', 'kitchen'], ['living', 'bedroom']] }),
      stack(-2, -6, 16, 10, [3.6, 3.4, 3.2], { id: 'upper', y: 3.2, doors: [{ at: [3, -1], w: 1.2 }], program: [['living', 'study', 'bath'], ['bedroom', 'bedroom'], ['bedroom', 'library']] })],
    note: 'the lower house on the street and the great house up the slope behind it; the great house\'s door onto the lower house\'s terrace is the plan\'s (the builder draws none: the kit cuts it, 69e6 vaPlanDoors); the roof pavilion is left out' });
  add({ key: 'xa_rich_c', name: "Merchant's konak", wealth: RICH, types: SF, lot: [32, 18],
    bodies: [blocks(0, 0, [[15, 11, 3.6], [15, 11, 3.4], [14.4, 10.56, 3.2]], { doors: [{ at: [0, 5.5], w: 1.4 }],
      program: [['hall', 'kitchen'], ['living', 'bedroom', 'study'], ['bedroom', 'bedroom', 'bath']] })],
    note: 'the builder draws its entrance under the cumba without a vnDoor: the plan\'s door is cut (69e6 vaPlanDoors)' });

  /* ================================================================ trade (75-xa-trade.js) */
  add({ key: 'xa_shops', name: 'Bazaar row', wealth: MID, types: ['market/shop', 'multi-family dwelling'], units: 1, lot: [22, 16],
    bodies: [{ id: 'row', poly: rect(15.6, 8), y: 0, wall: 0.4, roof: 'flat', levels: [{ h: 3.4, poly: rect(15.04, 7.44) }, { h: 2.9, poly: rect(15, 4.9, 0, -1.3) }],
      doors: [{ at: [-5.2, 4], w: 1.6 }, { at: [0, 4], w: 1.6 }, { at: [5.2, 4], w: 1.6 }], program: [['shop', 'shop', 'shop'], ['living', 'bedroom']] }],
    note: 'three open shop fronts (their counters on the street are the builder\'s); the shopkeepers\' flat over the back half' });
  add({ key: 'xa_workshop', name: 'Workshop', wealth: POOR, types: ['industry', 'market/shop'], lot: [22, 18],
    bodies: [stack(-4, -4, 10, 7, [3, 2.6], { doors: [{ at: [-2, -0.5], w: 1.1 }], program: [['workshop'], ['store', 'study']] })],
    note: 'the workshop, which sells from its bench, and its loft; the yard\'s open sheds are left out (2026-11-10: split into a workshop and a shop, the shop half had no wall for a counter beside the stair: the sets gate)' });
  skip('xa_smithy', 'Scrap smithy', ['industry'], 'a forge house open at the front between two piers (three rubble walls under a sheet roof): no enclosed room; the forge and anvil are the yard\'s furniture');

  /* ================================================================ farms and mills (76-xa-farm.js) */
  skip('xa_farm', 'Terraced fields', ['farm'], 'open terraced fields: nothing enclosed');
  add({ key: 'xa_farmhouse', name: 'Farmstead', wealth: POOR, types: ['farm', 'single-family dwelling'], lot: [30, 26],
    bodies: [stack(-5, -4, 11, 8, [2.9, 2.7], { y: 0.6, doors: [{ at: [-3.5, 0], w: 1.5 }], program: [['living', 'kitchen', 'store'], ['bedroom', 'bedroom']] }),
      stack(7, -6, 9, 5, [2.2], { id: 'byre', flat: true, wall: 0.45, doors: [{ at: [5, -3.5], w: 1.6 }, { at: [9, -3.5], w: 1.6 }], program: ['stable'] })],
    note: 'the farmhouse and the rubble byre beside it; the roof terrace with its fodder is left out' });
  add({ key: 'xa_granary', name: 'Granary', wealth: MID, types: ['farm'], lot: [16, 16],
    bodies: [stack(0, 0, 7, 9, [4.2], { y: 1.4, doors: [{ at: [0, 4.5], w: 1.1 }], program: ['store'], windows: false })] });
  add({ key: 'xa_windmill', name: 'Windmill (asbad)', wealth: MID, types: ['farm', 'industry'], lot: [20, 20],
    bodies: [stack(0, 0, 10, 8, [4.2], { y: 0.5, doors: [{ at: [-2.4, 4], w: 1.1 }], program: ['workshop', 'store'] })],
    note: 'the mill room under the two wind towers (the towers, open to the wind, are left out)' });
  skip('xa_pens', 'Stone pen', ['farm'], 'an open stone pen');
  skip('xa_corral', 'Corral (the dzo)', ['farm'], 'an open corral');
  add({ key: 'xa_dairy', name: 'Dairy', wealth: POOR, types: ['farm', 'industry'], lot: [10, 7],
    bodies: [stack(0, 0, 8, 5.6, [3.3], { y: 0.5, doors: [{ at: [-1.6, 2.8], w: 1 }], program: ['workshop', 'store'] })] });
  add({ key: 'xa_watermill', name: 'Watermill', wealth: MID, types: ['farm', 'industry'], lot: [20, 30],
    bodies: [stack(0, 0, 7, 8, [3.2], { y: 2.4, doors: [{ at: [1.5, 4], w: 1.1 }], program: ['workshop', 'store'] })],
    note: 'the mill room over the race (its wheel and the race are the builder\'s)' });

  /* ================================================================ sacred (77-xa-sacred.js, 83-xa-turk.js) */
  add({ key: 'xa_temple', name: 'Temple', wealth: CIVIC, types: ['religious'], lot: [34, 32],
    bodies: [blocks(0, 0, [[19, 14, 4.4], [18.24, 13.44, 3.8], [12, 8.5, 3.8]], { y: 1.2, doors: [{ at: [0, 7], w: 2.2 }],
      program: [['xa_theodiga', 'antechamber'], ['xa_prism_work', 'study'], ['shrine']] })],
    note: 'the assembly hall, the monks\' library storey and the upper shrine under the gilt roof' });
  add({ key: 'xa_monastery', name: 'Monastery', wealth: CIVIC, types: ['religious', 'multi-family dwelling'], units: 1, lot: [50, 50],
    bodies: [blocks(0, -10, [[16, 12, 4.2], [14.72, 11.04, 3.6], [10, 7.5, 3.6]], { id: 'hall', y: 4.5, doors: [{ at: [0, -4], w: 2 }],
      program: [['xa_dream_nave', 'library'], ['xa_waking', 'store'], ['xa_theodiga']] }),
      stack(-13.5, 10, 13, 7, [2.8, 2.6], { id: 'cells_w', doors: [{ at: [-7, 6.77], w: 0.8 }, { at: [-7, 9.1], w: 0.8 }, { at: [-7, 11.43], w: 0.8 }], program: [['kitchen', 'bedroom', 'bedroom'], ['dormitory']] }),
      stack(13.5, 10, 13, 7, [2.8, 2.6], { id: 'cells_e', doors: [{ at: [7, 6.77], w: 0.8 }, { at: [7, 9.1], w: 0.8 }, { at: [7, 11.43], w: 0.8 }], program: [['bedroom', 'bedroom', 'store'], ['dormitory']] })],
    note: 'the History Monks\' assembly hall on its terrace and the two ranges of cells round the court; the gate house (9 x 4) is a passage' });
  add({ key: 'xa_grand_temple', name: 'Grand Temple', wealth: CIVIC, types: ['religious', 'civic'], lot: [60, 64],
    bodies: [blocks(0, -6, [[44, 26, 5.4], [42.24, 24.96, 4.8], [40.55, 23.96, 4.4]], { y: 7.2, doors: [{ at: [0, 7], w: 2.4 }],
      program: [['xa_theodiga', 'xa_dream_nave', 'antechamber'], ['xa_prism_work', 'study', 'xa_waking'], ['xa_theodiga', 'store']] })],
    note: 'the temple on its dressed platform (the 52 x 42 x 6 m plinth is solid): the hall, the library storey and the upper rooms; the crowning shrine (24 x 15) and the corner chortens are left out. Its door is 7.2 m up: the builder\'s flights are its way in' });
  add({ key: 'xa_temple_ortakoy', name: 'Temple after Ortaköy', wealth: CIVIC, types: ['religious'], lot: [60, 44],
    bodies: [stack(0, -2, 19, 19, [15], { id: 'domehall', doors: [{ at: [0, 7.5], w: 2.6 }], program: ['shrine'] }),
      stack(-16, 3, 16, 10, [8.6], { id: 'madrasa', doors: [{ at: [-12.8, 8], w: 1.6 }], program: ['school', 'library'] })],
    note: 'the domed prayer hall, one room 15 m high; the madrasa wing beside it, one tall storey' });

  /* ================================================================ the Sultan (78-xa-palace.js, 86-xa-vizier.js, 87c-xa-erewhon.js): HELD */
  /* the citadel's own hollow buildings (2026-11-09) are other defs, planned room by room in sets/xanadu-citadel.js (xa_cit_*); these are
     the kit's older solid pieces, kept for the sheet and other worlds */
  skip('xa_palace', "Sultan's Palace", ['civic', 'military', 'single-family dwelling'], 'the kit\'s solid palace; Erewhon\'s citadel stands on xa_cit_palace (sets/xanadu-citadel.js)');
  /* the Pleasure Dome (the owner's references, 2026-11-09: settlements/xanadu/citadel/refs/pleasure-dome/STYLE.md; the hold is
     lifted for this def only). The builder draws the palace itself, hollow (kits/xanadu/src/78c-xa-dome-plan.js is the plan,
     78d draws it: walls, floors, stairs, doors and core/walk), so the item is explicit rooms only: every roofed room of the
     blueprint's sheets E3 and E4 on its plan outline (below), its doors where the plan cuts them (no leaf: the builder hangs
     its own). The two open courts are left to the builder's own few objects. Regenerate the list from the plan when the
     plan's rooms or doors change. */
  /* the rooms on the plan's own outlines (2026-12-07, the as-built review's C2: settlements/xanadu/citadel/asbuilt/REVIEW.md):
     each room the inner face of its plan rects (0.32 m in from a wall's line), L- and C-shaped where the plan is; the Hall of
     Feasts split at its pier line into the hall under the dome (to the crown) and the arcade round it, with the gallery over
     the arcade; the stairs, the North Door's passage and the great pool recorded as rooms of their own. Inner doors name the
     room they open into (the plan's doors, 78c XPDOME.doors); a door with no `to` opens onto a court or the garden. The
     builder's own objects (the piers, the planters, the pool, the flights) are fixtures, so nothing is placed into them.
     Rooms and furniture only: the builder (78d) draws the walls, so these rooms take a walk of their own (89y). */
  const PD = (function () {
    const I = 0.32, B = function (x0, x1, z0, z1) { return [[x0, z0], [x1, z0], [x1, z1], [x0, z1]]; };
    const fx = function (id, x, z, w, d) { return { id: id, kind: 'fixture', x: x, z: z, w: w, d: d, reach: false }; };
    const dr = function (x, z, w, to) { const d = { at: [x, z], w: w, swing: 'none' }; if (to) d.to = '.' + to; return d; };
    /* the Hall of Feasts' piers (78d xdomeHall: the dome's square, half 14 round (0, -20), five bays a face, 1.6 m piers) */
    const piers = [];
    for (let i = 0; i <= 5; i++) {
      const t = -14 + i * 5.6;
      [[t, -34], [t, -6], [-14, -20 + t], [14, -20 + t]].forEach(function (p) {
        if (!piers.some(function (q) { return Math.abs(q[0] - p[0]) < 0.05 && Math.abs(q[1] - p[1]) < 0.05; })) piers.push(p);
      });
    }
    const pierFx = piers.map(function (p, k) { return fx('pier' + k, r3(p[0]), r3(p[1]), 1.8, 1.8); });
    /* the arcade (ground) and the gallery (upper) round the dome's square: the aisles west, east and south of the pier line */
    const ring = function (ins) {
      return [[-20 + I, -40 + I], [-14 - ins, -40 + I], [-14 - ins, -6 + ins], [14 + ins, -6 + ins], [14 + ins, -40 + I], [20 - I, -40 + I],
        [20 - I, -I], [-20 + I, -I]];
    };
    const L = function (x0, x1, z0, z1, ax0, ax1, az0, az1) {   /* a rect and an arm along its z1 side: the music room's, the kitchen's */
      return ax0 > x0 ? [[x0, z0], [x1, z0], [x1, az1], [ax0, az1], [ax0, az0], [x0, az0]]
        : [[x0, z0], [x1, z0], [x1, az0], [ax1, az0], [ax1, az1], [x0, az1]];
    };
    return { I: I, B: B, fx: fx, dr: dr, pierFx: pierFx, ring: ring, L: L };
  })();
  xaKind('xc_dome_feast', {   /* the Feast hall's own programme (xc_feast, sets/xanadu-citadel.js) less its hung lamps: under the dome they would
                                 hang at its crown, 40 m up; the builder hangs the chandeliers (78d xdomeHall) */
    require: [{ need: 'the Great Divan', types: ['monument'], roles: ['great_divan'], n: 1 }, { need: 'the musicians', types: ['seating'], roles: ['musicians_dais'], n: 1 },
      { need: 'the caves of ice', types: ['table'], roles: ['sorbet_table'], n: 1 }, { need: 'dining couches', types: ['seating'], roles: ['dining_couch'], n: 6 },
      { need: 'tray tables', types: ['table'], roles: ['low_table'], n: 4 }],
    optional: [{ types: ['seating'], max: 8 }, { types: ['table'], max: 2 }, { types: ['brazier'], max: 6 }, { types: ['lamp'], anchor: 'floor', max: 6 },
      { types: ['fountain'], max: 3 }, { types: ['statue'], max: 4 }, { types: ['workstation'], max: 1 }, { types: ['rug'], max: 4 }, { types: ['planter'], max: 4 },
      { anchor: 'surface', max: 12 }], extra: 5
  }, ['xc_feast'], 1);
  xaKind('xc_dome_pool', {   /* the great pool's hall: seats and planters round the water (the builder draws the pool, its columns and fonts) */
    require: [], optional: [{ types: ['seating', 'bench'], max: 6 }, { types: ['planter'], max: 4 }, { types: ['lamp'], anchor: 'floor', max: 4 }, { types: ['brazier'], max: 2 }],
    extra: 4
  }, ['xc_bath', 'xc_court'], 1);
  xaKind('xc_dome_pass', { require: [], optional: [], extra: 0 }, [], 1);   /* the gallery stairs and the rotunda (the flights fill them) and the vestibule's two alcoves (passages from the music room and the kitchen to the North Door, closed off by the barrel: the builder draws no floor there): nothing is placed */
  add({ key: 'xa_pleasure_dome', name: 'Garden Pleasure Dome', wealth: 0.9, types: ['civic'], lot: [106, 112],
    rooms: [
      /* ---- ground (E3) */
      { id: 'hall', kind: 'xc_dome_feast', poly: PD.B(-14, 14, -40 + PD.I, -6), y: 0.3, h: 41.6, level: 0,   // E3.4 The Dome: Hall of Feasts, under the dome to its crown
        doors: [PD.dr(0, -40 + PD.I, 4, 'vest'), PD.dr(-10.5, -40 + PD.I, 1.8, 'music'), PD.dr(10.5, -40 + PD.I, 1.5, 'kitchen'),
          PD.dr(-14, -20, 4, 'arcade'), PD.dr(14, -20, 4, 'arcade'), PD.dr(0, -6, 4, 'arcade')],
        fixtures: PD.pierFx.concat([PD.fx('planterNW', -10.6, -30.6, 2.4, 2.4), PD.fx('planterNE', 10.6, -30.6, 2.4, 2.4), PD.fx('planterSW', -10.6, -9.4, 2.4, 2.4),
          PD.fx('planterSE', 10.6, -9.4, 2.4, 2.4), PD.fx('table', 0, -36.4, 3.8, 1.7)]) },
      { id: 'arcade', kind: 'xc_hall', poly: PD.ring(0), y: 0.3, h: 7.5, level: 0,   // E3.4 the Hall of Feasts' arcade: the aisles under the gallery
        doors: [PD.dr(-14, -20, 4, 'hall'), PD.dr(14, -20, 4, 'hall'), PD.dr(0, -6, 4, 'hall'), PD.dr(-20 + PD.I, -14, 2.6, 'valide'), PD.dr(-20 + PD.I, -34, 1.5, 'cage'),
          PD.dr(20 - PD.I, -32, 1.6), PD.dr(20 - PD.I, -17, 1.5, 'school'), PD.dr(20 - PD.I, -4, 1.5, 'concubines'), PD.dr(0, -PD.I, 4.4)],
        fixtures: PD.pierFx },
      /* E3.17 North Door (the Golden Way): the way through is the checkered orders' funnel (78d: eight rings stepping in from 11 m
         to the barrel's 4 m, their jambs to the floor) and the barrel; the plan's room round it is two alcoves beside the barrel,
         each reached only by the music room's or the kitchen's door (a dead end: the review, C2) */
      { id: 'vest', kind: 'xc_lobby', poly: [[-2, -57 + PD.I], [2, -57 + PD.I], [2, -45.3], [5.5, -40 - PD.I], [-5.5, -40 - PD.I], [-2, -45.3]], y: 0.3, h: 14.5, level: 0,
        doors: [PD.dr(0, -57 + PD.I, 3.4), PD.dr(0, -40 - PD.I, 4, 'hall')] },
      { id: 'alcoveW', kind: 'xc_dome_pass', poly: [[-7 + PD.I, -57 + PD.I], [-2.4, -57 + PD.I], [-2.4, -45.3], [-6, -40 - PD.I], [-7 + PD.I, -40 - PD.I]], y: 0.3, h: 14.5, level: 0,
        doors: [PD.dr(-7 + PD.I, -50, 1.3, 'music')] },
      { id: 'alcoveE', kind: 'xc_dome_pass', poly: [[2.4, -57 + PD.I], [7 - PD.I, -57 + PD.I], [7 - PD.I, -40 - PD.I], [6, -40 - PD.I], [2.4, -45.3]], y: 0.3, h: 14.5, level: 0,
        doors: [PD.dr(7 - PD.I, -50, 1.3, 'kitchen')] },
      { id: 'music', kind: 'xc_music', poly: PD.L(-20 + PD.I, -7 - PD.I, -53 + PD.I, -46 - PD.I, -14 + PD.I, -7 - PD.I, -46 - PD.I, -40 - PD.I), y: 0.3, h: 7.5, level: 0,   // E3.5 Hall of the Musicians
        doors: [PD.dr(-7 - PD.I, -50, 1.3, 'alcoveW'), PD.dr(-15, -53 + PD.I, 1.1, 'treasury'), PD.dr(-10.5, -40 - PD.I, 1.8, 'hall'), PD.dr(-14 + PD.I, -40.75, 1.0, 'stairW')] },
      { id: 'kitchen', kind: 'kitchen', poly: PD.L(7 + PD.I, 20 - PD.I, -53 + PD.I, -46 - PD.I, 7 + PD.I, 14 - PD.I, -46 - PD.I, -40 - PD.I), y: 0.3, h: 7.5, level: 0,   // E3.6 Harem Kitchens and Confectionery
        doors: [PD.dr(20 - PD.I, -50, 1.3), PD.dr(7 + PD.I, -50, 1.3, 'alcoveE'), PD.dr(10.5, -40 - PD.I, 1.5, 'hall'), PD.dr(14 - PD.I, -40.75, 1.0, 'stairK')] },
      { id: 'stairW', kind: 'xc_dome_pass', poly: PD.B(-20 + PD.I, -14 - PD.I, -46 + PD.I, -40 - PD.I), y: 0.3, h: 14.5, level: 0,   // E3.19 Gallery Stair (west), both storeys
        doors: [PD.dr(-14 - PD.I, -40.75, 1.0, 'music')],   /* its upper doors (the gallery, the box) are the upper rooms' records: a door has no height */
        },
      { id: 'stairK', kind: 'xc_dome_pass', poly: PD.B(14 + PD.I, 20 - PD.I, -46 + PD.I, -40 - PD.I), y: 0.3, h: 14.5, level: 0,   // E3.18 Gallery Stair (east), both storeys
        doors: [PD.dr(14 + PD.I, -40.75, 1.0, 'kitchen')],
        },
      { id: 'treasury', kind: 'xc_treasury', poly: PD.B(-20 + PD.I, -10 - PD.I, -57 + PD.I, -53 - PD.I), y: 0.3, h: 7.5, level: 0, doors: [PD.dr(-15, -53 - PD.I, 1.1, 'music')] },   // E3.20 Harem Treasury and Wardrobe
      { id: 'cage', kind: 'xc_cage', poly: PD.B(-51 + PD.I, -20 - PD.I, -53 + PD.I, -28 - PD.I), y: 0.3, h: 7.5, level: 0, doors: [PD.dr(-20 - PD.I, -34, 1.5, 'arcade'), PD.dr(-38, -28 - PD.I, 1.5)] },   // E3.11 Cage of the Princes
      { id: 'valide', kind: 'xc_harem', poly: PD.B(-28 + PD.I, -20 - PD.I, -28 + PD.I, -PD.I), y: 0.3, h: 7.5, level: 0, doors: [PD.dr(-20 - PD.I, -14, 2.4, 'arcade'), PD.dr(-28 + PD.I, -14, 2.4)] },   // E3.10 Valide's Apartments
      { id: 'consorts', kind: 'xc_harem', poly: [[-51 + PD.I, PD.I], [-20 - PD.I, PD.I], [-20 - PD.I, 25 - PD.I], [-37 + PD.I, 25 - PD.I], [-37 + PD.I, 18 - PD.I], [-51 + PD.I, 18 - PD.I]], y: 0.3, h: 7.5, level: 0,   // E3.8 Consorts' Apartments
        doors: [PD.dr(-20 - PD.I, 10, 1.7), PD.dr(-38, PD.I, 1.5), PD.dr(-44, 18 - PD.I, 2.4, 'stairR')] },
      { id: 'stairR', kind: 'xc_dome_pass', poly: PD.B(-51 + PD.I, -37 - PD.I, 18 + PD.I, 32 - PD.I), y: 0.3, h: 14.5, level: 0,   // the Stair Rotunda: the grand spiral stair, both storeys
        doors: [PD.dr(-44, 18 + PD.I, 2.4, 'consorts'), PD.dr(-44, 32 - PD.I, 2.4, 'hospital')],
        },
      { id: 'hospital', kind: 'dormitory', poly: [[-37 + PD.I, 25 + PD.I], [-20 - PD.I, 25 + PD.I], [-20 - PD.I, 50 - PD.I], [-51 + PD.I, 50 - PD.I], [-51 + PD.I, 32 + PD.I], [-37 + PD.I, 32 + PD.I]], y: 0.3, h: 7.5, level: 0,   // E3.7 Hospital of the Harem
        doors: [PD.dr(-20 - PD.I, 41, 1.7), PD.dr(-44, 32 + PD.I, 2.4, 'stairR')] },
      { id: 'eunuchs', kind: 'dormitory', poly: PD.B(40 + PD.I, 50 - PD.I, -53 + PD.I, -25 - PD.I), y: 0.3, h: 7.5, level: 0, doors: [PD.dr(40 + PD.I, -40, 1.3)] },   // E3.16 Eunuchs' Dormitory and the Chief Eunuch
      { id: 'school', kind: 'school', poly: PD.B(20 + PD.I, 50 - PD.I, -25 + PD.I, -10 - PD.I), y: 0.3, h: 7.5, level: 0,   // E3.14 Harem School
        doors: [PD.dr(20 + PD.I, -17, 1.5, 'arcade'), PD.dr(35, -10 - PD.I, 1.3, 'concubines'), PD.dr(30, -25 + PD.I, 1.3)] },
      { id: 'concubines', kind: 'xc_dorm', poly: PD.B(20 + PD.I, 50 - PD.I, -10 + PD.I, 3 - PD.I), y: 0.3, h: 7.5, level: 0,   // E3.13 Concubines' Dormitories
        doors: [PD.dr(20 + PD.I, -4, 1.5, 'arcade'), PD.dr(35, -10 + PD.I, 1.3, 'school'), PD.dr(26, 3 - PD.I, 2.2, 'stairE')] },
      { id: 'stairE', kind: 'xc_lobby', poly: PD.B(20 + PD.I, 50 - PD.I, 3 + PD.I, 15 - PD.I), y: 0.3, h: 14.5, level: 0,   // the Stair Hall: the sweeping stair, its landing (E4) inside it
        doors: [PD.dr(26, 3 + PD.I, 2.2, 'concubines'), PD.dr(20 + PD.I, 9, 2.6), PD.dr(26, 15 - PD.I, 2.2, 'baths')],
        fixtures: [PD.fx('flight', 37.5, 9, 15.6, 5.8), PD.fx('landing', 47.5, 9, 4.6, 11.2), PD.fx('p1', 23.5, 5.2, 1.9, 1.9), PD.fx('p2', 23.5, 12.8, 1.9, 1.9),
          PD.fx('p3', 28, 12.9, 1.9, 1.9), PD.fx('p4', 34, 12.9, 1.9, 1.9), PD.fx('p5', 40, 12.9, 1.9, 1.9), PD.fx('p6', 34, 5.1, 1.9, 1.9), PD.fx('p7', 40, 5.1, 1.9, 1.9)] },
      { id: 'baths', kind: 'xc_bath', poly: PD.B(20 + PD.I, 50 - PD.I, 15 + PD.I, 30 - PD.I), y: 0.3, h: 7.5, level: 0,   // E3.12 Baths of the Dome: warm and hot rooms
        doors: [PD.dr(26, 15 + PD.I, 2.2, 'stairE'), PD.dr(35, 30 - PD.I, 3.2, 'pool')],
        fixtures: [PD.fx('platform', 35, 22.5, 6.4, 6.4), PD.fx('b1', 24, 29, 1.2, 1.2), PD.fx('b2', 29, 29, 1.2, 1.2), PD.fx('b3', 41, 29, 1.2, 1.2), PD.fx('b4', 46, 29, 1.2, 1.2)] },
      { id: 'pool', kind: 'xc_dome_pool', poly: PD.B(20 + PD.I, 50 - PD.I, 30 + PD.I, 50 - PD.I), y: 0.3, h: 14.5, level: 0,   // E3.12 Baths of the Dome: the great pool under its three domes
        doors: [PD.dr(35, 30 + PD.I, 3.2, 'baths'), PD.dr(20 + PD.I, 40, 1.7)],
        fixtures: [PD.fx('water', 35, 40, 18.6, 11.2), PD.fx('c1', 26.4, 33.4, 1.2, 1.2), PD.fx('c2', 43.6, 33.4, 1.2, 1.2), PD.fx('c3', 26.4, 46.6, 1.2, 1.2), PD.fx('c4', 43.6, 46.6, 1.2, 1.2),
          PD.fx('f1', 24, 31, 1, 1), PD.fx('f2', 46, 31, 1, 1), PD.fx('f3', 24, 49, 1, 1), PD.fx('f4', 46, 49, 1, 1)] },
      /* ---- upper (E4) */
      { id: 'gallery', kind: 'xc_hall', poly: PD.ring(0), y: 8.3, h: 8, level: 1,   // E4.2 Hall of Feasts: the gallery over the arcade, open to the hall at its balustrade
        doors: [{ at: [-14.75, -40 + PD.I], w: 1.0, swing: 'none', to: '.stairW' }, { at: [14.75, -40 + PD.I], w: 1.0, swing: 'none', to: '.stairK' },
          PD.dr(-20 + PD.I, -14, 1.4, 'valideU'), PD.dr(20 - PD.I, -17, 1.4, 'mistress')],
        fixtures: PD.pierFx },
      { id: 'box', kind: 'xc_musicbox', poly: PD.L(-20 + PD.I, -7 - PD.I, -53 + PD.I, -46 - PD.I, -14 + PD.I, -7 - PD.I, -46 - PD.I, -40 - PD.I), y: 8.3, h: 6.5, level: 1,   // E4.3 Musicians' Box
        doors: [PD.dr(-14 + PD.I, -40.75, 1.0, 'stairW')] },
      { id: 'stores', kind: 'store', poly: PD.L(7 + PD.I, 20 - PD.I, -53 + PD.I, -46 - PD.I, 7 + PD.I, 14 - PD.I, -46 - PD.I, -40 - PD.I), y: 8.3, h: 6.5, level: 1,   // E4.4 Confectionery Stores
        doors: [PD.dr(14 - PD.I, -40.75, 1.0, 'stairK')] },
      { id: 'cageU', kind: 'xc_cage', poly: PD.B(-51 + PD.I, -20 - PD.I, -53 + PD.I, -28 - PD.I), y: 8.3, h: 6.5, level: 1, doors: [PD.dr(-24, -28 - PD.I, 1.2, 'valideU')] },   // E4.8 Cage: upper apartments
      { id: 'valideU', kind: 'xc_harem', poly: PD.B(-28 + PD.I, -20 - PD.I, -28 + PD.I, -PD.I), y: 8.3, h: 6.5, level: 1,   // E4.7 Valide's Upper Rooms
        doors: [PD.dr(-20 - PD.I, -14, 1.4, 'gallery'), PD.dr(-24, -28 + PD.I, 1.2, 'cageU'), PD.dr(-24, -PD.I, 1.3, 'favourites')] },
      { id: 'favourites', kind: 'xc_harem', poly: [[-51 + PD.I, PD.I], [-20 - PD.I, PD.I], [-20 - PD.I, 50 - PD.I], [-51 + PD.I, 50 - PD.I], [-51 + PD.I, 32 + PD.I],
        [-37 + PD.I, 32 + PD.I], [-37 + PD.I, 18 - PD.I], [-51 + PD.I, 18 - PD.I]], y: 8.3, h: 6.5, level: 1,   // E4.5 Favourites' Apartments, round the rotunda's well
        doors: [PD.dr(-24, PD.I, 1.3, 'valideU'), PD.dr(-37 + PD.I, 25, 2.2, 'stairR')] },
      { id: 'eunuchsU', kind: 'dormitory', poly: PD.B(40 + PD.I, 50 - PD.I, -53 + PD.I, -25 - PD.I), y: 8.3, h: 6.5, level: 1, doors: [PD.dr(45, -25 - PD.I, 1.2, 'mistress')] },   // E4.12 Eunuchs (upper)
      { id: 'mistress', kind: 'xc_study', poly: PD.B(20 + PD.I, 50 - PD.I, -25 + PD.I, -10 - PD.I), y: 8.3, h: 6.5, level: 1,   // E4.11 Mistress of the Harem
        doors: [PD.dr(20 + PD.I, -17, 1.4, 'gallery'), PD.dr(35, -10 - PD.I, 1.3, 'concubinesU'), PD.dr(45, -25 + PD.I, 1.2, 'eunuchsU')] },
      { id: 'concubinesU', kind: 'xc_dorm', poly: PD.B(20 + PD.I, 50 - PD.I, -10 + PD.I, 3 - PD.I), y: 8.3, h: 6.5, level: 1,   // E4.10 Concubines' Dormitories (upper)
        doors: [PD.dr(35, -10 + PD.I, 1.3, 'mistress'), PD.dr(47.5, 3 - PD.I, 1.4, 'stairE')] },
      { id: 'rest', kind: 'xc_harem', poly: PD.B(20 + PD.I, 50 - PD.I, 15 + PD.I, 30 - PD.I), y: 8.3, h: 6.5, level: 1, doors: [PD.dr(47.5, 15 + PD.I, 1.4, 'stairE')] },   // E4.9 Baths: rest rooms
    ],
    note: 'the harem palace of Erewhon\'s citadel (BLUEPRINT.md E3, E4), drawn hollow by its own builder in the black-and-white pattern system; the rooms here are for the furniture and the audits, each on its plan outline (78c XPDOME), on the citadel\'s room kinds xc_* (sets/xanadu-citadel.js; settlements/xanadu/citadel/FURNISHING.md, 2026-11-16)' });
  skip('xa_pleasure_dome_bay', 'Pleasure Dome of the Bay', ['civic'], 'one rotunda round a pool, drawn hollow by its own builder (kits/xanadu 78d xbayBuild): its few objects are the builder\'s, no catalog furniture');
  skip('xa_vizier', "Grand Vizier's palace", ['civic', 'single-family dwelling'], 'the kit\'s solid palace; Erewhon\'s citadel stands on xa_cit_vizier (sets/xanadu-citadel.js)');
  skip('xa_palace_gate', 'Palace gate', ['military', 'civic'], HELD);
  skip('xa_barge', "Sultan's pleasure barge", ['civic'], 'a barge: an open deck pavilion on the water');

  /* ================================================================ guilds (79-xa-guild.js, 87-xa-spicer.js) */
  const guild = function (key, name, w, d, hs, door, prog, note, extra) {
    add(Object.assign({ key: key, name: name, wealth: CIVIC, types: ['civic', 'industry'], bodies: [stack(0, 0, w, d, hs, { y: 0.8, doors: [{ at: door, w: 1.8 }], program: prog })], note: note }, extra || {}));
  };
  guild('xa_guild_farm', "Farmers' Guild", 16, 11, [3.6, 3.2], [0, 5.5], [['hall', 'study', 'store'], ['library', 'study']]);
  guild('xa_guild_mine', "Miners' Guild", 15, 11, [3.8, 3.4], [0, 5.5], [['hall', 'mine_tally_house', 'store'], ['library', 'study']],
    'the hall, the tally room where the camps\' ore and gold are booked (GOLD-PROPS-SCOPE.md 2), the store; the library and study above');
  guild('xa_guild_gold', "Goldsmiths' Guild", 14, 11, [4, 3.6], [0, 5.5], [['hall', 'xa_assay', 'store'], ['goldbeaters_shop', 'xa_prism_work']],
    'the hall and the workshop of the guild\'s masters, the goldbeaters\' shop over them (GOLD-PROPS-SCOPE.md 7); the dressed strong tower beside it (5 x 5 x 12) is left solid');
  guild('xa_guild_alch', "Alchemists' Guild", 12, 9, [3.6, 3.2], [0, 4.5], [['hall', 'xa_apothecary'], ['study', 'library']],
    'the guild house; the laboratory shed at -12 is left out');
  guild('xa_guild_mason', "Masons' Guild", 16, 11, [3.6, 3.2], [0, 5.5], [['hall', 'workshop'], ['study', 'library']]);
  skip('xa_generator', 'Generator', ['industry', 'infrastructure'], 'the turbine hall is open at the front round the machine (three rubble walls): no enclosed room');
  add({ key: 'xa_guild_spicer', name: "Spicers' Guild", wealth: CIVIC, types: ['civic', 'industry'], lot: [54, 40],
    bodies: [blocks(-9, 0, [[20, 14, 3.3, -9, 0], [17.6, 12.8, 3.3, -9, -0.6], [15.2, 11.6, 3.3, -9, -1.2], [12.8, 10.4, 3.3, -9, -1.8]], { id: 'tower', y: 1.3, flat: true,
      doors: [{ at: [-9, 7], w: 2.2 }], program: [['hall', 'shop', 'xa_apothecary'], ['counting_house', 'store'], ['library', 'study'], ['study']] })],
    note: 'the stepped guild tower (each storey set back toward the back); its top stage and the spice market\'s open hall are left out' });

  /* ================================================================ Gihon's gold (88h-xa-gihon.js; 2026-12-07, settlements/xanadu/
     GOLD-PROPS-SCOPE.md 6): the Sultan's Mint, the treasury and the assessors' hall, each the builder's xnStack on its dressed
     plinth (the plinth under 2.2 m, so not a body); their doors the builder's (the Mint's iwan door, the treasury's iron door,
     the assessors' portico door), moved in onto the stack's top footprint */
  add({ key: 'xa_mint_hall', name: "The Sultan's Mint", wealth: CIVIC, types: ['industry', 'civic'], lot: [36, 28],
    bodies: [stack(0, 0, 30, 20, [4.8, 4.2], { y: 1.2, doors: [{ at: [0, 10], w: 2.6 }],
      program: [['mint_workshop', 'assay_furnace_hall', 'strongroom'], ['assay_weighing_hall', 'counting_house', 'store']] })],
    note: 'the striking floor, the furnaces under the stacks along the back, the die room; above, the pyx and the clerks; the stacks and the gilt lantern stay solid' });
  add({ key: 'xa_treasury', name: 'The treasury', wealth: CIVIC, types: ['civic'], lot: [26, 24],
    bodies: [stack(0, 0, 20, 16, [4.4, 3.8], { y: 1.6, doors: [{ at: [0, 8], w: 2.2 }],
      program: [['assay_weighing_hall', 'strongroom', 'strongroom'], ['counting_house', 'strongroom']] })],
    note: 'the weighing room by the iron door, the strongrooms behind it; the gilt kiosk on the roof stays solid' });
  add({ key: 'xa_assessors_hall', name: "The assessors' hall", wealth: CIVIC, types: ['civic'], lot: [32, 32],
    bodies: [stack(0, -2, 26, 22, [5.2, 4.4], { y: 1.2, doors: [{ at: [0, 9], w: 2.4 }],
      program: [['assay_weighing_hall', 'counting_house', 'strongroom'], ['counting_house', 'study']] })],
    note: 'the weighing hall under the dome, the assessors\' counting rooms; the dome, its drum and the portico stay solid' });

  /* ================================================================ military (80-xa-military.js, 87c-xa-erewhon.js) */
  add({ key: 'xa_barracks', name: 'Barracks', wealth: CIVIC, types: ['military', 'multi-family dwelling'], units: 1, lot: [36, 34],
    bodies: [stack(0, 0, 28, 10, [3.4, 3.2], { y: 0.7, doors: [{ at: [-10.5, 5], w: 1.2 }, { at: [-3.5, 5], w: 1.2 }, { at: [3.5, 5], w: 1.2 }, { at: [10.5, 5], w: 1.2 }],
      program: [['barracks', 'hall', 'kitchen', 'xa_fort_guard'], ['barracks', 'barracks', 'store', 'barracks']] })],
    note: 'the garrison range: two barrack rooms, the mess and its kitchen below, four barrack rooms and the store above' });
  skip('xa_wall', 'City wall', ['military', 'infrastructure'], 'a curtain wall; its door at the wall-walk opens onto the walk, no room');
  skip('xa_gate', 'City gate', ['military', 'infrastructure'], 'the gate passage (5.4 m) runs through the gatehouse block; the guard chambers over it have no stair drawn');
  add({ key: 'xa_fortress', name: 'Fortress', wealth: CIVIC, types: ['military', 'civic'], lot: [62, 64],
    bodies: [blocks(0, -4, [[24, 17, 5.6], [23.04, 16.32, 5]], { id: 'keep', y: 4, doors: [{ at: [0, 4.5], w: 2 }],
      program: [['hall', 'xa_fort_guard', 'store'], ['study', 'barracks', 'xa_fort_guard']] }),
      stack(-14, -4, 6, 14, [3.2], { id: 'stores', y: 4, flat: true, doors: [{ at: [-11, -8], w: 1.4 }, { at: [-11, -4], w: 1.4 }], program: ['store', 'store'] })],
    note: 'the commandant\'s keep on the fortress terrace (4 m up: the builder\'s flights are the way in) and the three stores along its west side; the gate tower, the dressed watch tower and the keep\'s top stage are left out' });
  add({ key: 'xa_watch', name: 'City watch', wealth: CIVIC, types: ['military', 'civic'], lot: [26, 20],
    bodies: [stack(0, 0, 10, 10, [3.4, 3.2], { y: 0.9, doors: [{ at: [-1.5, 5], w: 1.4 }], program: [['xa_fort_guard', 'study', 'store'], ['barracks', 'study']] }),
      stack(-8.2, -1, 5.4, 7, [2.8], { id: 'lockup', flat: true, doors: [{ at: [-8.2, 2.5], w: 1 }], program: ['store'] })],
    note: 'the watch house and its lock-up (planned as a store: the catalog has no cell); the dressed watch tower is left solid' });
  skip('xa_muster', 'Mustering ground', ['military', 'civic'], 'an open parade ground');
  skip('xa_prison', 'The prison', ['military', 'civic'], 'cut into the rock face (xRockB blocks): the cells are not a body the builder draws; a carved-room plan (as zeijani.js writes them) is owed');

  /* ================================================================ public (81-xa-public.js, 84-xa-grandbath.js, 85-xa-water.js, 85b-xa-garden.js) */
  skip('xa_arena', 'Arena', ['civic'], 'an open bowl; the gate block is the arena\'s passage');
  add({ key: 'xa_amphitheatre', name: 'Amphitheatre', wealth: CIVIC, types: ['civic'], lot: [58, 46],
    bodies: [stack(-12.5, 8.5, 5, 7, [4.5], { id: 'green_w', flat: true, doors: [{ at: [-12.5, 5], w: 1.2 }], program: ['antechamber'] }),
      stack(12.5, 8.5, 5, 7, [4.5], { id: 'green_e', flat: true, doors: [{ at: [12.5, 5], w: 1.2 }], program: ['store'] })],
    note: 'the players\' rooms either side of the stage (a green room and the properties); the stage wall is 3.2 m deep, a facade' });
  add({ key: 'xa_bath', name: 'Public baths', wealth: CIVIC, types: ['civic', 'infrastructure'], lot: [34, 38],
    bodies: [stack(0, 0, 24, 16, [5.6], { y: 0.8, flat: true, doors: [{ at: [0, 8], w: 2 }], program: ['antechamber', 'bath', 'bath', 'bath'] }),
      stack(-6, -11, 7, 5, [3.4], { id: 'furnace', flat: true, doors: [{ at: [-6, -8.5], w: 1.4 }], program: ['workshop'] })],
    note: 'the bath hall (a hall of entry and three bath rooms) and the stoke room behind; the domes are the roof' });
  skip('xa_garden', 'Public garden', ['civic'], 'an open garden');
  skip('xa_hillside', 'Hillside quarter', ['multi-family dwelling', 'single-family dwelling'], 'a quarter of other defs (xnSub): each house is planned by its own item');
  skip('xa_grand_bath', 'Grand Baths', ['religious', 'infrastructure'], 'pools under open arcades and iwans: no wall block encloses a room (the 6 m tiled kiosk at the garden gate is a passage)');
  ['xa_rill', 'xa_rill_bend', 'xa_rill_cross', 'xa_rill_pool', 'xa_rill_fountain', 'xa_rill_garden', 'xa_rill_step', 'xa_rill_ramp', 'xa_rill_cascade', 'xa_rill_fall',
    'xa_rill_hill', 'xa_rill_tee', 'xa_rill_jets', 'xa_rill_weir', 'xa_star_court', 'xa_plunge_pool', 'xa_lily_pond', 'xa_cactus_court', 'xa_pergola', 'xa_brick_court',
    'xa_bath_pool', 'xa_gate_fall', 'xa_parterre'].forEach(function (k) { skip(k, k, ['infrastructure'], 'a water or garden tile: open'); });
  skip('xa_kiosk', 'Garden kiosk', ['infrastructure'], 'an open garden kiosk on columns');
  skip('xa_vault_pavilion', 'Painted-vault pavilion', ['infrastructure'], 'an open pavilion under a painted vault');

  /* ================================================================ the Turkish houses (83-xa-turk.js) */
  add({ key: 'xa_house_turk_a', name: 'Konak', wealth: MID, types: SF, lot: [22, 20],
    bodies: [stack(0, 0, 13, 10, [3.6, 3.4], { y: 0.6, flat: true, doors: [{ at: [-3.6, 5], w: 1.3 }], program: [['living', 'kitchen', 'store'], ['bedroom', 'bedroom', 'study']] })],
    note: 'stone ground storey, plastered timber upper storey; the upper door onto the cumba balcony is the builder\'s' });
  add({ key: 'xa_house_turk_b', name: 'Timber corner house', wealth: RICH, types: SF, lot: [20, 18],
    bodies: [stack(0, 0, 12, 11, [3.8, 3.4, 3.2], { y: 0.5, flat: true, doors: [{ at: [3.9, 5.5], w: 1.4 }], program: [['living', 'kitchen', 'store'], ['bedroom', 'bedroom'], ['study', 'bedroom']] })] });
  add({ key: 'xa_shop_turk_a', name: 'Turkish shop row', wealth: MID, types: ['market/shop', 'multi-family dwelling'], units: 1, lot: [24, 18],
    bodies: [stack(0, 0, 15, 9, [3.6, 3.2], { flat: true, doors: [{ at: [-5.9, 4.5], w: 0.95 }, { at: [-0.9, 4.5], w: 0.95 }, { at: [4.1, 4.5], w: 0.95 }],
      program: [['shop', 'shop', 'shop'], ['living', 'kitchen', 'bedroom']] })] });
  add({ key: 'xa_shop_turk_b', name: 'Corner café', wealth: MID, types: ['market/shop', 'tavern/inn'], lot: [20, 18],
    bodies: [stack(0, 0, 10, 9, [3.4, 3.2], { flat: true, doors: [{ at: [0.4, 4.5], w: 1 }], program: [['tavern', 'kitchen'], ['living', 'bedroom']] })] });
  skip('xa_lane', 'Lane of lights', ['infrastructure', 'market/shop'], 'a street with its lights: the shops along it are other defs');

  /* ================================================================ the Andean houses (87b-xa-andean.js) */
  add({ key: 'xa_andean_poor', name: 'Palopó shop-house', wealth: POOR, types: ['single-family dwelling', 'market/shop'], lot: [16, 14],
    bodies: [stack(0, 0, 8, 7, [3, 2.8], { y: 0.5, flat: true, wall: 0.3, doors: [{ at: [2.4, 3.5], w: 1 }], program: [['shop', 'kitchen'], ['living', 'bedroom']] })] });
  add({ key: 'xa_andean_mid', name: 'Cholet', wealth: MID, types: ['multi-family dwelling', 'market/shop'], units: 3, lot: [20, 16],
    bodies: [{ id: 'cholet', poly: rect(12, 10), y: 0.4, wall: 0.35, roof: 'flat',
      levels: [{ h: 3.2 }, { h: 3.2 }, { h: 3.2 }, { h: 3.2 }], doors: [{ at: [2.8, 5], w: 1.2 }],
      program: [['shop', 'store'], ['living', 'bedroom'], ['living', 'bedroom'], ['living', 'bedroom']] }],
    note: 'the shop and three flats; the owner\'s chalet on the roof (6.5 x 5.5, its door onto the roof) is left out: no stair fits up to it from the top flat' });
  add({ key: 'xa_andean_rich', name: 'Cholet palace', wealth: RICH, types: ['multi-family dwelling', 'tavern/inn'], units: 4, lot: [26, 20],
    bodies: [{ id: 'cholet', poly: rect(16, 13), y: 0.6, wall: 0.4, roof: 'flat',
      levels: [{ h: 3.3 }, { h: 3.3 }, { h: 3.3 }, { h: 3.3 }, { h: 3.3 }, { h: 3.3 }], doors: [{ at: [0, 6.5], w: 2 }],
      program: [['tavern', 'kitchen', 'store'], ['hall', 'living', 'store'], ['living', 'kitchen', 'bedroom', 'bedroom'], ['living', 'kitchen', 'bedroom', 'bedroom'],
        ['living', 'kitchen', 'bedroom', 'bedroom'], ['living', 'kitchen', 'bedroom', 'bedroom']] }],
    note: 'one 19.8 m block (the builder draws it whole): a ballroom tavern, a salon storey and four flats; the owner\'s chalet on the roof is left out (no stair fits up to it)' });

  /* ================================================================ Erewhon's pieces (87c-xa-erewhon.js) */
  skip('xa_quay', 'Quay', ['infrastructure', 'industry'], 'a stone quay');
  skip('xa_boatshed', 'Boat shed', ['industry'], 'an open shed on posts over the slip');
  add({ key: 'xa_warehouse', name: 'Warehouse', wealth: POOR, types: ['industry', 'market/shop'], lot: [30, 20],
    bodies: [stack(0, 0, 20, 12, [6], { y: 0.4, doors: [{ at: [-6.67, 6], w: 2.8 }, { at: [0, 6], w: 2.8 }, { at: [6.67, 6], w: 2.8 }], program: ['store', 'store', 'counting_house'], windows: false })],
    note: 'one 6 m storey: two bays of goods and the factor\'s counting room (30-programs.js counting_house, 2026-12-07)' });
  skip('xa_lighthouse', 'Lighthouse', ['infrastructure', 'civic'], 'an octagonal tower drawn as one lathe body (xOctS), not a block the auto bodies hollow; its stair would be a newel in a 2.8 m shaft');
  skip('xa_teahouse', 'Teahouse', ['tavern/inn'], 'an open garden pavilion');
  skip('xa_ice_cave', 'The Caves of Ice', ['religious', 'infrastructure'], 'a cave');
  skip('xa_bridge', 'Street bridge', ['infrastructure'], 'a bridge');

  /* ================================================================ the caravanserai (88c-xa-caravanserai.js)
     Until Stage 8 B9 (2026-11-24; T7) the set 'xanadu-extra' (kits/xanadu/extra/69dz-ix-xanadu-extra.js), moved here with its
     piece into the kit's src/. Each of the five ranges a body of two battered storeys (xnStack 3.8 + 3.2 m on a 0.6 m plinth),
     planned INSET on the top storey's footprint, its door on the court face. Below, the stores and the common room with its
     kitchen (the stables are the arcade's lean-to, outside the body); above, the travellers' rooms. The gate block and the four
     corner towers stay solid. range(): a battered range of storeys hs at (cx, cz), base w x d, its door moved onto its top
     footprint's court face (toward the court's middle, the plot's origin) */
  function range(id, cx, cz, w, d, hs, program) {
    let ww = w, dd = d; hs.forEach(function (h) { const k = batK(ww, h, dd); ww *= k; dd *= k; });
    const alongX = w > d, door = alongX ? [cx, r3(cz - Math.sign(cz) * dd / 2)] : [r3(cx - Math.sign(cx) * ww / 2), cz];
    return { id: id, poly: rect(r3(ww), r3(dd), cx, cz), y: 0.6, levels: hs.map(function (h) { return { h: h }; }), wall: 0.45, roof: 'flat',
      doors: [{ at: door, w: 1.4 }], program: program, inset: true };
  }
  const SERAI_HS = [3.8, 3.2];
  add({ key: 'xa_caravanserai', name: 'Caravanserai', wealth: MID, types: ['tavern/inn', 'market/shop'], lot: [54, 56],
    bodies: [range('back', 0, -20.5, 34, 7, SERAI_HS, [['tavern', 'kitchen', 'store'], ['bedroom', 'bedroom', 'bedroom', 'bedroom']]),
      range('east', 20.5, 0, 7, 34, SERAI_HS, [['store', 'store'], ['bedroom', 'bedroom', 'bedroom']]),
      range('west', -20.5, 0, 7, 34, SERAI_HS, [['store', 'store'], ['bedroom', 'bedroom', 'bedroom']]),
      range('front_e', 11.5, 20.5, 11, 7, SERAI_HS, [['store'], ['bedroom']]),
      range('front_w', -11.5, 20.5, 11, 7, SERAI_HS, [['store'], ['bedroom']])],
    note: 'five ranges round the court: the common room, its kitchen and the stores below, the travellers\' rooms above; the gate block and the corner towers solid' });
  /* the caravan stable (88m-xa-beast-stable.js, 2026-12-05): one tall room inside its upright walls (the builder draws them
     hollow: 15.2 x 17.4 m outside, 0.6 m thick), the 3.4 m gates at both ends of the aisle; its stalls are the catalog's
     xanadu_trade_glyptodont_stall */
  add({ key: 'xa_beast_stable', name: 'Caravan stable', wealth: MID, types: ['farm', 'industry'], lot: [20, 23],
    rooms: [{ id: 'stable', kind: 'stable', poly: rect(14, 16.2), y: 0.07, h: 4.6,
      doors: [{ at: [0, 8.1], w: 3.4, swing: 'none' }, { at: [0, -8.1], w: 3.4, swing: 'none' }] }] });

  /* ================================================================ homes, shrines & garden tiles (88m-xa-homes-shrines.js, 88n-xa-garden-pieces.js) */
  add({ key: 'xa_poor_d', name: 'One-room house', wealth: POOR, types: SF, lot: [10, 10],
    bodies: [stack(0, -1.2, 5, 4.4, [2.6], { y: 0.35, wall: 0.3, doors: [{ at: [-1.1, 1.0], w: 0.9 }], program: ['cottage'] })],
    note: 'one battered earth room behind its low rubble yard wall; variant 1\'s open lean-to byre stays outside' });
  add({ key: 'xa_mid_d', name: 'Roof-court house', wealth: MID, types: SF, lot: [18, 16],
    bodies: [stack(0, -1.2, 10, 9, [3.1], { id: 'ground', y: 0.4, doors: [{ at: [-1.5, 3.3], w: 1.1 }], program: ['living', 'kitchen', 'store'] }),
      stack(0, -2.89, 8.4, 4.4, [2.9], { id: 'upper', y: 3.85, wall: 0.35, doors: [{ at: [-3.0, -0.69], w: 0.95 }], program: ['bedroom', 'bedroom'] })],
    note: 'the ground storey and the set-back upper storey reached by the exterior stone stair onto the front roof terrace' });
  skip('xa_rich_d', 'Haveli', SF, 'four two-storey curtain-wedge ranges (xWallW / xWallE) round a closed chowk: not drawn through xnWall / vB');
  add({ key: 'xa_lhakhang', name: 'Village temple', wealth: CIVIC, types: ['religious'], lot: [20, 22],
    bodies: [stack(0, -2.6, 10, 8, [4.0], { y: 0.8, doors: [{ at: [0, 1.4], w: 1.6 }], program: ['xa_theodiga', 'shrine'] })],
    note: 'the whitewashed village prayer hall behind its painted-column portico; the red crowning turret on the roof stays solid' });
  skip('xa_stupa', 'Great chorten', ['religious'], 'a solid stepped reliquary chorten on its kora terrace');
  skip('xa_wheel_house', 'Prayer-wheel house', ['religious'], 'a 2.1 m spinning prayer wheel in an open pavilion, a small drum chapel or a ten-drum shed gallery');
  ['xa_garden_walk', 'xa_garden_beds', 'xa_planters', 'xa_garden_gate', 'xa_screen_wall', 'xa_baradari', 'xa_stepped_tank'].forEach(function (k) {
    skip(k, k, ['infrastructure'], 'an open garden walk, bed, planter, gate, screen, pavilion or kund');
  });

  /* ================================================================ the Palopó repaints (88-xa-dress.js): the base's rooms */
  ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_mid_a', 'xa_mid_b', 'xa_mid_c', 'xa_rich_a', 'xa_rich_b', 'xa_rich_c', 'xa_shops', 'xa_bath', 'xa_temple',
    'xa_house_turk_a', 'xa_house_turk_b', 'xa_shop_turk_a', 'xa_shop_turk_b', 'xa_andean_mid', 'xa_andean_rich'].forEach(function (k) {
    const b = L.find(function (it) { return it.key === k; });
    L.push({ key: k + '_palopo', name: b.name + ' (Palopó paint)', like: k });
  });

  /* ================================================================ Gihon's sacred dresses & badgir wind-catcher twins (88f, 88h) */
  L.push({ key: 'xa_grand_temple_gold', name: 'Grand Temple (gold and opal)', like: 'xa_grand_temple' });
  L.push({ key: 'xa_monastery_white', name: 'Monastery (White Monastery)', like: 'xa_monastery' });
  L.push({ key: 'xa_monastery_violet', name: 'Monastery (Violet Storm daughter house)', like: 'xa_monastery' });
  ['xa_poor_b', 'xa_mid_a', 'xa_mid_b', 'xa_rich_a', 'xa_rich_c', 'xa_house_turk_a', 'xa_house_turk_b'].forEach(function (k) {
    const b = L.find(function (it) { return it.key === k; });
    if (b) L.push({ key: k + '_badgir', name: b.name + ' (wind-catcher)', like: k });
  });

  /* ================================================================ harbour warehouse & customs house (88f, 88g) */
  add({ key: 'xa_harbour_warehouse', name: 'Harbour warehouse', wealth: MID, types: ['industry', 'market/shop'], lot: [33, 24],
    bodies: [blocks(0, 0, [[30, 16, 4.4], [29.6, 15.6, 3.4]], { y: 0.5, doors: [{ at: [0, 8], w: 2.8 }],
      program: [['store', 'store', 'counting_house'], ['store', 'store']] })],
    note: 'ground stone bay storey (4.4 m) and loft storey (3.4 m) under tiled gable roof' });
  add({ key: 'xa_harbour_warehouse#1', name: 'Harbour warehouse (two loft storeys)', wealth: MID, types: ['industry', 'market/shop'], lot: [33, 24],
    bodies: [blocks(0, 0, [[30, 16, 4.4], [29.6, 15.6, 3.4], [29.6, 15.6, 3.4]], { y: 0.5, doors: [{ at: [0, 8], w: 2.8 }],
      program: [['store', 'store', 'counting_house'], ['store', 'store'], ['store', 'store']] })],
    note: 'variant 1: ground stone bay storey plus two loft storeys' });
  L.push({ key: 'xa_harbour_warehouse#2', name: 'Harbour warehouse (timber arcade)', like: 'xa_harbour_warehouse' });
  add({ key: 'xa_customs_house', name: 'Customs house', wealth: CIVIC, types: ['civic', 'infrastructure'], lot: [22, 18],
    bodies: [stack(0, -3, 12, 8, [3.4, 3.0], { id: 'house', y: 0.4, doors: [{ at: [0, 1], w: 1.6 }],
        program: [['counting_house', 'antechamber'], ['office', 'study']] }),
      stack(-8.4, -2, 4.4, 5, [3.0], { id: 'tally', y: 0, doors: [{ at: [-8.4, 0.5], w: 1.2 }], program: ['office'] })],
    note: 'two-storey customs house on its 0.4 m plinth and the tally office beside it' });

  IX.sets.add({ set: 'xanadu', title: 'Xanadu: the Sultanate', culture: 'xanadu', items: L });
})(KratorInteriors);
