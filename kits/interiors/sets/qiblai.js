/* ======================== Interior set: Qiblai (kits/qiblai, settlements/qiblai) ========================
   The Sacred Temple-City of Qiblai under the Prismarchy of the Eight Spoke Monasteries (kits/qiblai/PLAN.md):
   all 30 habitable qb_* lot definitions across Houses (5), Trades (7), Guilds (4), Civic (4),
   Sacred & Monasteries (4), Pilgrims (3), and the Temple Mountain (3), plus explicit skips for
   open shrines, prayer-wheel houses/arcades, walls, stairs, and composite lots.
   Local frame = QB.def's builder frame: origin at plot centre on the ground, +x right, +z front, metres.
   Furniture culture: 'qiblai' (chains through 'xanadu', 'order', 'eastabyss', 'generic').
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect;
  const R3 = function (v) { return Math.round(v * 1000) / 1000; };
  const STEEP = { w: 0.88, riser: 0.2, tread: 0.22 };

  function qBatK(w, h, d) { return 1 - 2 * h * 0.025 / Math.min(w, d) > 0.97 ? 0.98 : 0.96; }
  function qStack(cx, cz, w, d, hs, o) {
    let ww = w, dd = d; hs.forEach(function (h) { const k = qBatK(ww, h, dd); ww *= k; dd *= k; });
    const P = [cx - ww / 2, cx + ww / 2, cz - dd / 2, cz + dd / 2];
    const doors = (o.doors || []).map(function (D) {
      const x = D.at[0], z = D.at[1], ex = Math.min(Math.abs(x - P[0]), Math.abs(x - P[1])), ez = Math.min(Math.abs(z - P[2]), Math.abs(z - P[3]));
      const outX = x < P[0] || x > P[1], outZ = z < P[2] || z > P[3];
      const onX = outX && !outZ ? true : outZ && !outX ? false : ex < ez;
      const at = onX ? [x < cx ? P[0] : P[1], Math.max(P[2] + 0.6, Math.min(P[3] - 0.6, z))] : [Math.max(P[0] + 0.6, Math.min(P[1] - 0.6, x)), z < cz ? P[2] : P[3]];
      return Object.assign({}, D, { at: [R3(at[0]), R3(at[1])] });
    });
    return Object.assign({ id: o.id || 'house', poly: rect(R3(ww), R3(dd), cx, cz), y: o.y == null ? 0 : o.y,
      levels: o.levels || hs.map(function (h) { return { h: h }; }), wall: o.wall == null ? 0.4 : o.wall,
      roof: o.roof || 'flat', doors: doors, program: o.program, inset: true },
      o.stair ? { stair: o.stair } : {}, o.windows === false ? { windows: false } : {});
  }

  // Mirror qnStack's batter (89q0-qb-helpers.js qnBatK): each storey shrinks by k (0.98 or 0.96) from the storey below
  // so VAUTO.match recognises upper storeys on wide buildings whose battered corners shift >0.6 m inside the base poly.
  function batLevels(w, d, cx, cz, hs) {
    let ww = w, dd = d;
    return hs.map(function (h) {
      const hd = typeof h === 'number' ? h : h.h;
      const k = (1 - 2 * (hd + 0.3) * 0.025 / Math.min(ww, dd) > 0.97) ? 0.98 : 0.96;
      const lv = { h: hd, poly: rect(R3(ww), R3(dd), cx, cz) };
      ww *= k; dd *= k;
      return lv;
    });
  }

  function gateMarketRanges(W, D) {
    const Dr = 6, P = 0.5, hs = [3.8, 2.9], halfW = R3((W - 4.4) / 2), cx = R3(2.2 + halfW / 2), sideL = D - 2 * Dr;
    return [
      { id: 'front-w', poly: rect(halfW, Dr, -cx, R3(D / 2 - Dr / 2)), y: P, levels: batLevels(halfW, Dr, -cx, R3(D / 2 - Dr / 2), hs), wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [-cx, R3(D / 2 - Dr)], w: 1.2 }], program: [['shop', 'store'], ['bedroom', 'store']] },
      { id: 'front-e', poly: rect(halfW, Dr, cx, R3(D / 2 - Dr / 2)), y: P, levels: batLevels(halfW, Dr, cx, R3(D / 2 - Dr / 2), hs), wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [cx, R3(D / 2 - Dr)], w: 1.2 }], program: [['shop', 'store'], ['bedroom', 'store']] },
      { id: 'back-w', poly: rect(halfW, Dr, -cx, R3(-D / 2 + Dr / 2)), y: P, levels: batLevels(halfW, Dr, -cx, R3(-D / 2 + Dr / 2), hs), wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [-cx, R3(-D / 2 + Dr)], w: 1.2 }], program: [['shop', 'store'], ['bedroom', 'store']] },
      { id: 'back-e', poly: rect(halfW, Dr, cx, R3(-D / 2 + Dr / 2)), y: P, levels: batLevels(halfW, Dr, cx, R3(-D / 2 + Dr / 2), hs), wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [cx, R3(-D / 2 + Dr)], w: 1.2 }], program: [['shop', 'store'], ['bedroom', 'store']] },
      { id: 'west-range', poly: rect(Dr, sideL, R3(-W / 2 + Dr / 2), 0), y: P, levels: batLevels(Dr, sideL, R3(-W / 2 + Dr / 2), 0, hs), wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [R3(-W / 2 + Dr), 0], w: 1.2 }], program: [['shop', 'shop', 'store'], ['bedroom', 'store']] },
      { id: 'east-range', poly: rect(Dr, sideL, R3(W / 2 - Dr / 2), 0), y: P, levels: batLevels(Dr, sideL, R3(W / 2 - Dr / 2), 0, hs), wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [R3(W / 2 - Dr), 0], w: 1.2 }], program: [['shop', 'shop', 'store'], ['bedroom', 'store']] }
    ];
  }

  function monasteryBodies(hospital) {
    const W = 52, D = 52, P = 1.2, Dr = 7, sideL = D - 2 * Dr;
    const fW = R3((W - 10) / 2), fX = R3(W / 4 + 2.5);
    const rangeProg = hospital
      ? [['qb_hospital', 'kitchen', 'store'], ['qb_hospital', 'study']]
      : [['shrine', 'kitchen', 'dormitory', 'store'], ['dormitory', 'study', 'dormitory']];
    const frontProg = hospital
      ? [['qb_hospital', 'store'], ['qb_hospital', 'study']]
      : [['shrine', 'dormitory'], ['dormitory', 'study']];
    return [
      { id: 'dukhang', poly: rect(24, 17, 0, -8.3), y: 1.8, levels: batLevels(24, 17, 0, -8.3, [4.7, 3.7, 3.3]), wall: 0.45, roof: 'flat',
        doors: [{ at: [0, 0.2], w: 2.6 }],
        program: hospital
          ? [['qb_dukhang', 'qb_hospital'], ['qb_hospital', 'workshop'], ['study', 'library']]
          : [['qb_dukhang', 'shrine'], ['library', 'study'], ['study', 'shrine']] },
      { id: 'back-cells', poly: rect(W, Dr, 0, R3(-D / 2 + Dr / 2)), y: P, levels: batLevels(W, Dr, 0, R3(-D / 2 + Dr / 2), [3.1, 2.8]), wall: 0.4, roof: 'flat', stair: STEEP,
        doors: [{ at: [-17.0, R3(-D / 2 + Dr)], w: 1.1 }], program: rangeProg },
      { id: 'west-cells', poly: rect(Dr, sideL, R3(-W / 2 + Dr / 2), 0), y: P, levels: batLevels(Dr, sideL, R3(-W / 2 + Dr / 2), 0, [3.1, 2.8]), wall: 0.4, roof: 'flat', stair: STEEP,
        doors: [{ at: [R3(-W / 2 + Dr), 0], w: 1.1 }], program: rangeProg },
      { id: 'east-cells', poly: rect(Dr, sideL, R3(W / 2 - Dr / 2), 0), y: P, levels: batLevels(Dr, sideL, R3(W / 2 - Dr / 2), 0, [3.1, 2.8]), wall: 0.4, roof: 'flat', stair: STEEP,
        doors: [{ at: [R3(W / 2 - Dr), 0], w: 1.1 }], program: rangeProg },
      { id: 'front-w-cells', poly: rect(fW, Dr, -fX, R3(D / 2 - Dr / 2)), y: P, levels: batLevels(fW, Dr, -fX, R3(D / 2 - Dr / 2), [3.1, 2.8]), wall: 0.4, roof: 'flat', stair: STEEP,
        doors: [{ at: [-fX, R3(D / 2 - Dr)], w: 1.1 }], program: frontProg },
      { id: 'front-e-cells', poly: rect(fW, Dr, fX, R3(D / 2 - Dr / 2)), y: P, levels: batLevels(fW, Dr, fX, R3(D / 2 - Dr / 2), [3.1, 2.8]), wall: 0.4, roof: 'flat', stair: STEEP,
        doors: [{ at: [fX, R3(D / 2 - Dr)], w: 1.1 }], program: frontProg }
    ];
  }

  IX.sets.add({ set: 'qiblai', title: 'Qiblai: the Sacred City of the Prismarchy and the Eight Spoke Monasteries', culture: 'qiblai', items: [
    /* ==================== HOUSES (5 — 89q1-qb-houses.js) ==================== */
    { key: 'qb_row_poor', name: 'Row house (poor)', wealth: 0.25, types: ['single-family dwelling'], lot: [7.2, 10],
      bodies: [{ id: 'house', poly: rect(7.2, 10.0, 0, 0), y: 0.45, levels: [{ h: 2.6 }, { h: 2.4 }], wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [-1.75, 5.0], w: 1.0 }], program: [['living', 'kitchen'], ['bedroom', 'store']] }],
      note: 'two-storey whitewashed row house on a 0.45 m rubble plinth (7.2 x 10, door at x -1.75); roof fodder parapet is open' },
    { key: 'qb_row_poor#1', name: 'Row house (poor, variant 2: shuttered windows and roof hut)', wealth: 0.25, types: ['single-family dwelling'], lot: [7.2, 10],
      bodies: [
        { id: 'house', poly: rect(7.2, 10.0, 0, 0), y: 0.45, levels: [{ h: 2.6 }, { h: 2.4 }], wall: 0.35, roof: 'flat', stair: STEEP,
          doors: [{ at: [-1.75, 5.0], w: 1.0 }], program: [['living', 'kitchen'], ['bedroom', 'store']] },
        { id: 'roof-hut', poly: rect(3.0, 2.6, 1.2, -3.5), y: 6.15, levels: [{ h: 2.1 }], wall: 0.22, roof: 'flat',
          doors: [{ at: [1.2, -2.2], w: 0.8 }], program: ['store'] }],
      note: 'variant 1 adds the small 3.0 x 2.6 roof room opening onto the terrace' },
    { key: 'qb_row_poor#2', name: 'Row house (poor, variant 3: three storeys)', wealth: 0.28, types: ['single-family dwelling'], lot: [7.2, 10],
      bodies: [{ id: 'house', poly: rect(7.2, 10.0, 0, 0), y: 0.45, levels: [{ h: 2.6 }, { h: 2.4 }, { h: 2.3 }], wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [-1.75, 5.0], w: 1.0 }], program: [['living', 'kitchen'], ['bedroom', 'store'], ['bedroom']] }],
      note: 'variant 2: three-storey poor row house' },

    { key: 'qb_row_mid', name: 'Row house (middle)', wealth: 0.5, types: ['single-family dwelling'], lot: [9, 12],
      bodies: [{ id: 'house', poly: rect(9.0, 12.0, 0, 0), y: 0.5, levels: [{ h: 3.0 }, { h: 2.8 }, { h: 2.7 }], wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [-1.7, 6.0], w: 1.1 }], program: [['living', 'kitchen'], ['bedroom', 'bedroom'], ['study', 'shrine']] }],
      note: 'three-storey lay row house (9 x 12 on 0.5 m plinth, valance windows); set-back roof terrace room is left open' },
    { key: 'qb_row_mid#1', name: 'Row house (middle, variant 2: ground-floor shopfront)', wealth: 0.52, types: ['single-family dwelling', 'market/shop'], lot: [9, 12],
      bodies: [{ id: 'house', poly: rect(9.0, 12.0, 0, 0), y: 0.5, levels: [{ h: 3.0 }, { h: 2.8 }, { h: 2.7 }], wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [-1.7, 6.0], w: 1.1 }], program: [['shop', 'kitchen'], ['living', 'bedroom'], ['bedroom', 'store']] }],
      note: 'variant 1: saffron-valanced ground shop window at x +1.6 with family quarters above' },
    { key: 'qb_row_mid#2', name: 'Row house (middle, variant 3: four storeys)', wealth: 0.54, types: ['single-family dwelling'], lot: [9, 12],
      bodies: [{ id: 'house', poly: rect(9.0, 12.0, 0, 0), y: 0.5, levels: [{ h: 3.0 }, { h: 2.8 }, { h: 2.7 }, { h: 2.6 }], wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [-1.7, 6.0], w: 1.1 }], program: [['living', 'kitchen'], ['hall', 'study'], ['bedroom', 'bedroom'], ['bedroom', 'shrine']] }],
      note: 'variant 2: four-storey middle row house' },

    { key: 'qb_corner_house', name: 'Corner house', wealth: 0.52, types: ['single-family dwelling', 'market/shop'], lot: [12, 12],
      bodies: [{ id: 'house', poly: rect(12.0, 12.0, 0, 0), y: 0.5, levels: [{ h: 3.2 }, { h: 2.8 }, { h: 2.7 }], wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [-3.3, 6.0], w: 1.1 }], program: [['shop', 'kitchen'], ['living', 'bedroom'], ['bedroom', 'shrine']] }],
      note: 'three-storey corner shop-house (12 x 12 on 0.5 m plinth, corner shop windows on +z and +x, street door at x -3.3)' },

    { key: 'qb_row_rich', name: 'Row house (rich)', wealth: 0.82, types: ['single-family dwelling'], lot: [13, 16],
      bodies: [{ id: 'house', poly: rect(13.0, 12.5, 0, -1.75), y: 0.9, levels: [{ h: 3.4 }, { h: 3.1 }, { h: 3.0 }], wall: 0.4, roof: 'flat',
        doors: [{ at: [0, 4.5], w: 1.5 }], program: [['hall', 'kitchen'], ['living', 'bedroom'], ['bedroom', 'shrine']] }],
      note: 'three-storey rich row house (13 x 12.5 at z -1.75 on 0.9 m ashlar plinth, painted portico and jharokha)' },
    { key: 'qb_row_rich#2', name: 'Row house (rich, variant 3: four storeys)', wealth: 0.85, types: ['single-family dwelling'], lot: [13, 16],
      bodies: [{ id: 'house', poly: rect(13.0, 12.5, 0, -1.75), y: 0.9, levels: [{ h: 3.4 }, { h: 3.1 }, { h: 3.0 }, { h: 2.8 }], wall: 0.4, roof: 'flat',
        doors: [{ at: [0, 4.5], w: 1.5 }], program: [['hall', 'kitchen'], ['audience', 'study'], ['living', 'bedroom'], ['bedroom', 'shrine']] }],
      note: 'variant 2: four-storey rich townhouse' },

    { key: 'qb_court_house', name: 'Courtyard house (rich)', wealth: 0.85, types: ['single-family dwelling'], lot: [26, 30],
      bodies: [
        { id: 'hall-range', poly: rect(26.0, 7.5, 0, -8.25), y: 0.6, levels: batLevels(26.0, 7.5, 0, -8.25, [3.4, 3.1, 3.0]), wall: 0.4, roof: 'flat',
          doors: [{ at: [0, -4.5], w: 1.6 }], program: [['hall', 'kitchen', 'store'], ['living', 'bedroom', 'study'], ['bedroom', 'bedroom', 'shrine']] },
        { id: 'gate-range', poly: rect(26.0, 5.0, 0, 9.5), y: 0.6, levels: batLevels(26.0, 5.0, 0, 9.5, [3.2, 2.9]), wall: 0.38, roof: 'flat', stair: STEEP,
          doors: [{ at: [0, 12.0], w: 2.2 }, { at: [4.5, 7.0], w: 1.1 }], program: [['antechamber', 'guard'], ['bedroom', 'store']] },
        { id: 'west-range', poly: rect(4.6, 11.5, -10.7, -1.25), y: 0.6, levels: batLevels(4.6, 11.5, -10.7, -1.25, [3.2, 2.9]), wall: 0.35, roof: 'flat', stair: STEEP,
          doors: [{ at: [-8.4, -1.25], w: 1.0 }], program: [['store', 'workshop'], ['bedroom']] },
        { id: 'east-range', poly: rect(4.6, 11.5, 10.7, -1.25), y: 0.6, levels: batLevels(4.6, 11.5, 10.7, -1.25, [3.2, 2.9]), wall: 0.35, roof: 'flat', stair: STEEP,
          doors: [{ at: [8.4, -1.25], w: 1.0 }], program: [['study', 'store'], ['bedroom']] }],
      note: 'four ranges round a paved incense-and-fountain court (26 x 24 on 0.6 m plinth): three-storey rear hall range, two-storey gate and side ranges' },

    /* ==================== TRADES (7 — 89q2-qb-trades.js) ==================== */
    { key: 'qb_shop_row', name: 'Shop row', wealth: 0.5, types: ['market/shop', 'multi-family dwelling'], units: 2, lot: [18, 13],
      bodies: [{ id: 'row', poly: rect(18.0, 11.0, 0, 0), y: 0.5, levels: [{ h: 3.2 }, { h: 2.8 }, { h: 2.7 }], wall: 0.38, roof: 'flat', stair: STEEP,
        doors: [{ at: [-6.0, 5.5], w: 2.6, swing: 'none' }, { at: [0, 5.5], w: 2.6, swing: 'none' }, { at: [6.0, 5.5], w: 2.6, swing: 'none' },
          { at: [-3.7, -5.5], w: 1.0 }, { at: [8.3, -5.5], w: 1.0 }],
        program: [['shop', 'shop', 'store'], ['living', 'bedroom', 'kitchen'], ['living', 'bedroom', 'store']] }],
      note: 'three ground shop bays on +z with two rear household doors and two storeys of apartments above (units = 2)' },

    { key: 'qb_workshop', name: 'Workshop yard', wealth: 0.3, types: ['industry', 'market/shop'], lot: [11, 14],
      bodies: [{ id: 'workshop', poly: rect(10.0, 8.0, 0, -2.0), y: 0.4, levels: [{ h: 3.0 }, { h: 2.5 }], wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [-2.0, 2.0], w: 1.8 }], program: [['workshop', 'store'], ['study', 'store']] }],
      note: 'two-storey craft workshop behind a low walled front workyard with timber lean-to' },

    { key: 'qb_bakery', name: 'Bakery', wealth: 0.5, types: ['market/shop'], lot: [11, 14],
      bodies: [{ id: 'bakehouse', poly: rect(10.0, 8.0, 0, -2.0), y: 0.4, levels: [{ h: 3.1 }, { h: 2.6 }], wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [-1.6, 2.0], w: 2.6, swing: 'none' }, { at: [3.0, 2.0], w: 1.0 }], program: [['kitchen', 'shop'], ['store', 'bedroom']] }],
      note: 'two-storey bakehouse (10 x 8 at z -2); the domed earth bread oven stands in the front yard at (-2.5, 4.4)' },

    { key: 'qb_butcher', name: "Butcher's", wealth: 0.5, types: ['market/shop'], lot: [9, 12],
      bodies: [{ id: 'butcher', poly: rect(8.0, 9.0, 0, -1.0), y: 0.4, levels: [{ h: 3.0 }, { h: 2.6 }], wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [-0.8, 3.5], w: 2.8, swing: 'none' }, { at: [2.9, 3.5], w: 0.95 }], program: [['shop', 'kitchen'], ['store', 'bedroom']] }],
      note: 'two-storey butcher\'s shop (8 x 9 at z -1) behind the hanging rail and chopping block' },

    { key: 'qb_weaver', name: "Weaver's and dyer's", wealth: 0.52, types: ['industry', 'market/shop'], lot: [17, 13],
      bodies: [{ id: 'loom-hall', poly: rect(16.0, 9.0, 0, -1.0), y: 0.45, levels: [{ h: 3.2 }, { h: 2.8 }], wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [0, 3.5], w: 1.4 }], program: [['workshop', 'shop'], ['workshop', 'store']] }],
      note: 'tall-windowed two-storey loom hall (16 x 9 at z -1) with roof drying racks and stone dye vats in front' },

    { key: 'qb_brewhouse', name: 'Brewhouse', wealth: 0.5, types: ['industry'], lot: [15, 14],
      bodies: [{ id: 'brewhouse', poly: rect(14.0, 11.0, 0, -1.0), y: 0.45, levels: [{ h: 3.6 }, { h: 2.8 }], wall: 0.38, roof: 'flat', stair: STEEP,
        doors: [{ at: [-3.0, 4.5], w: 2.2 }, { at: [3.0, 4.5], w: 2.4, swing: 'none' }], program: [['workshop', 'tavern'], ['store', 'store']] }],
      note: 'two-storey brewhouse and malting floor (14 x 11 at z -1) under a louvred roof kiln vent' },

    { key: 'qb_tannery', name: 'Tannery', wealth: 0.28, types: ['industry'], lot: [13, 16],
      bodies: [{ id: 'tannery', poly: rect(12.0, 7.0, 0, -4.0), y: 0.4, levels: [{ h: 2.8 }, { h: 2.4 }], wall: 0.35, roof: 'flat', stair: STEEP,
        doors: [{ at: [0, -0.5], w: 1.6 }], program: [['workshop', 'store'], ['store']] }],
      note: 'two-storey tannery and hide-drying loft (12 x 7 at z -4) behind eight stone soaking pits' },

    /* ==================== GUILDS (4 — 89q2-qb-trades.js) ==================== */
    { key: 'qb_guild_gold', name: "Goldsmiths' Hall", wealth: 0.82, types: ['civic', 'market/shop'], lot: [20, 20],
      bodies: [{ id: 'hall', poly: rect(20.0, 15.0, 0, -1.0), y: 1.0, levels: batLevels(20.0, 15.0, 0, -1.0, [4.2, 3.4, 3.2]), wall: 0.42, roof: 'flat',
        doors: [{ at: [0, 6.5], w: 1.8 }], program: [['hall', 'shop'], ['committee', 'study'], ['study', 'store']] }],
      note: 'three-storey Goldsmiths\' Hall on the kora square (20 x 15 on 1.0 m plinth, maroon twig band, portico and jharokha)' },

    { key: 'qb_guild_mason', name: "Masons' Hall", wealth: 0.75, types: ['civic'], lot: [22, 20],
      bodies: [{ id: 'hall', poly: rect(22.0, 14.0, 0, -1.0), y: 1.0, levels: [{ h: 4.2 }, { h: 3.4 }], wall: 0.42, roof: 'flat',
        doors: [{ at: [0, 6.0], w: 1.8 }], program: [['hall', 'workshop'], ['committee', 'study']] }],
      note: 'two-storey Masons\' Hall (22 x 14 on 1.0 m plinth) with stone-dressing yard in front' },

    { key: 'qb_guild_spice', name: "Spicers' Hall", wealth: 0.78, types: ['civic', 'market/shop'], lot: [18, 20],
      bodies: [{ id: 'hall', poly: rect(18.0, 14.0, 0, -1.0), y: 1.0, levels: [{ h: 4.0 }, { h: 3.2 }, { h: 3.0 }], wall: 0.4, roof: 'flat',
        doors: [{ at: [0, 6.0], w: 1.8 }], program: [['shop', 'hall'], ['committee', 'store'], ['study', 'store']] }],
      note: 'three-storey Spicers\' Hall (18 x 14 on 1.0 m plinth) with saffron spice stalls flanking the portico' },

    { key: 'qb_guild_lodge', name: 'Guild lodge', wealth: 0.7, types: ['civic'], lot: [14, 18],
      bodies: [{ id: 'lodge', poly: rect(14.0, 12.0, 0, -1.0), y: 1.0, levels: [{ h: 3.8 }, { h: 3.2 }], wall: 0.4, roof: 'flat',
        doors: [{ at: [0, 5.0], w: 1.8 }], program: [['workshop', 'hall'], ['committee', 'store']] }],
      note: 'two-storey guild lodge (14 x 12 on 1.0 m plinth: Farmers\', Miners\', and Alchemists\' dresses share one shell)' },
    { key: 'qb_guild_lodge#1', name: "Guild lodge (variant 2: Miners' Lodge)", like: 'qb_guild_lodge',
      note: 'Miners\' Lodge dress (ore carts beside portico)' },
    { key: 'qb_guild_lodge#2', name: "Guild lodge (variant 3: Alchemists' Lodge)", like: 'qb_guild_lodge',
      note: 'Alchemists\' Lodge dress (copper alembic beside portico)' },

    /* ==================== CIVIC (4 — 89q2-qb-trades.js) ==================== */
    { key: 'qb_gate_market', name: 'Gate market', wealth: 0.55, types: ['market', 'civic'], lot: [44, 48],
      bodies: gateMarketRanges(44, 44),
      note: 'four two-storey arcaded shop ranges round the 44 x 44 kora market square (front and back split by the 3.6 m gate passages)' },

    { key: 'qb_gate_market_half', name: 'Gate market (half)', wealth: 0.55, types: ['market', 'civic'], lot: [44, 36],
      bodies: gateMarketRanges(44, 32),
      note: 'half-block arcaded gate market (44 x 32) fronting an axial avenue' },

    { key: 'qb_bath', name: 'Baths', wealth: 0.68, types: ['infrastructure', 'civic'], lot: [24, 22],
      bodies: [{ id: 'baths', poly: rect(24.0, 16.0, 0, -3.0), y: 0.6, levels: [{ h: 4.4 }, { h: 2.8 }], wall: 0.42, roof: 'flat',
        doors: [{ at: [0, 5.0], w: 1.8 }], program: [['antechamber', 'bath', 'bath'], ['hall', 'store']] }],
      note: 'two-storey civic bathhouse (24 x 16 at z -3 on 0.6 m plinth) behind the turquoise-coped pool court' },

    { key: 'qb_granary', name: 'Temple granary', wealth: 0.62, types: ['infrastructure'], lot: [14, 16],
      bodies: [{ id: 'granary', poly: rect(14.0, 11.0, 0, -1.0), y: 1.4, levels: [{ h: 3.8 }, { h: 3.4 }, { h: 3.2 }], wall: 0.45, roof: 'flat', windows: false,
        doors: [{ at: [0, 4.5], w: 2.2 }], program: [['store', 'workshop'], ['store', 'store'], ['store', 'study']] }],
      note: 'three-storey temple estates\' granary and apiary/butter store on a 1.4 m stone plinth with cart ramp' },

    /* ==================== SACRED & PILGRIMS (7 habitable + 6 skips — 89q3, 89q3m) ==================== */
    { key: 'qb_monastery', name: 'Great monastery', wealth: 0.78, types: ['religious', 'multi-family dwelling'], units: 2, lot: [52, 56],
      bodies: monasteryBodies(false),
      note: 'spoke monastery (52 x 52 on 1.2 m plinth): three-storey assembly hall (dukhang) and cloistered two-storey monks\' cell ranges (equalized across all 8 Orders)' },
    { key: 'qb_monastery#7', name: 'Great monastery (spoke 7: Order of the White Lily hospital)', wealth: 0.8, types: ['religious', 'multi-family dwelling'], units: 2, lot: [52, 56],
      bodies: monasteryBodies(true),
      note: 'the white monastery of the Order of the White Lily (QSPOKE[7]): its cell ranges serve as the city\'s chirurgy and apothecary hospital wards' },

    { key: 'qb_monastery_half', name: 'Great monastery (astride its avenue)', wealth: 0.76, types: ['religious', 'multi-family dwelling'], units: 2, lot: [56, 35],
      bodies: [
        { id: 'dukhang', poly: rect(22.0, 12.0, 0, -3.4), y: 1.7, levels: batLevels(22.0, 12.0, 0, -3.4, [4.4, 3.6]), wall: 0.45, roof: 'flat',
          doors: [{ at: [0, 2.6], w: 2.4 }], program: [['qb_dukhang', 'shrine'], ['library', 'study']] },
        { id: 'back-cells', poly: rect(56.0, 6.0, 0, -13.0), y: 1.2, levels: batLevels(56.0, 6.0, 0, -13.0, [3.1, 2.8]), wall: 0.4, roof: 'flat', stair: STEEP,
          doors: [{ at: [-16.0, -10.0], w: 1.1 }], program: [['shrine', 'kitchen', 'dormitory', 'store'], ['dormitory', 'study']] },
        { id: 'west-cells', poly: rect(6.0, 26.0, -25.0, 3.0), y: 1.2, levels: batLevels(6.0, 26.0, -25.0, 3.0, [3.1, 2.8]), wall: 0.4, roof: 'flat', stair: STEEP,
          doors: [{ at: [-22.0, 3.0], w: 1.1 }], program: [['dormitory', 'store'], ['dormitory', 'study']] },
        { id: 'east-cells', poly: rect(6.0, 26.0, 25.0, 3.0), y: 1.2, levels: batLevels(6.0, 26.0, 25.0, 3.0, [3.1, 2.8]), wall: 0.4, roof: 'flat', stair: STEEP,
          doors: [{ at: [22.0, 3.0], w: 1.1 }], program: [['kitchen', 'dormitory'], ['dormitory', 'store']] }],
      note: 'half of an axial spoke monastery (56 x 32 on 1.2 m plinth) fronting the processional avenue; side ranges match 89q3 D-Dr = 26 m' },

    { key: 'qb_college', name: "Grammarians' college", wealth: 0.78, types: ['religious', 'civic'], lot: [34, 36],
      bodies: [
        qStack(0, -10.5, 30.0, 11.0, [4.6, 3.8], { id: 'library-hall', y: 1.0, levels: [{ h: 4.4 }, { h: 3.6 }], wall: 0.42,
          doors: [{ at: [0, -5.0], w: 2.0 }], program: [['school', 'library'], ['library', 'study']] }),
        qStack(-14.0, 2.0, 6.0, 22.0, [3.4, 3.0], { id: 'west-wing', y: 1.0, levels: [{ h: 3.2 }, { h: 2.8 }], wall: 0.38, stair: STEEP,
          doors: [{ at: [-11.0, 2.0], w: 1.1 }], program: [['school', 'study'], ['study', 'store']] }),
        qStack(14.0, 2.0, 6.0, 22.0, [3.4, 3.0], { id: 'east-wing', y: 1.0, levels: [{ h: 3.2 }, { h: 2.8 }], wall: 0.38, stair: STEEP,
          doors: [{ at: [11.0, 2.0], w: 1.1 }], program: [['school', 'shrine'], ['study', 'library']] })],
      note: 'the Grammarians\' College (34 x 32 on 1.0 m plinth) bearing the Sound-Grid Syllabary frieze along its library hall' },

    { key: 'qb_cell_range', name: 'Range of cells', wealth: 0.45, types: ['religious', 'multi-family dwelling'], units: 2, lot: [48, 10],
      bodies: [qStack(0, -1.5, 48.0, 6.6, [3.2], { id: 'cells', y: 0.5, levels: [{ h: 3.0 }], wall: 0.35,
        doors: Array.from({ length: 12 }, function (_, i) { return { at: [R3(-24 + 48 * (i + 0.5) / 12 + 0.85), 1.8], w: 0.9 }; }),
        program: [['dormitory', 'dormitory', 'bedroom', 'bedroom', 'bedroom', 'bedroom']] })],
      note: 'single-storey 48 m terrace range of twelve monks\' cells behind a prayer-drum cloister walk' },

    { key: 'qb_college_range', name: 'College range (house of studies)', wealth: 0.65, types: ['religious', 'civic'], lot: [80, 15],
      bodies: [qStack(0, -1.3, 80.0, 11.6, [3.4, 3.0], { id: 'college', y: 0.7, levels: [{ h: 3.2 }, { h: 2.8 }], wall: 0.4, stair: STEEP,
        doors: Array.from({ length: 6 }, function (_, i) { return { at: [R3(-40 + 80 * (i + 0.5) / 6), 4.5], w: 1.6 }; }),
        program: [['school', 'library', 'school', 'kitchen', 'store'], ['dormitory', 'dormitory', 'dormitory', 'study']] })],
      note: 'two-storey 80 m house-of-studies lecture and dormitory range with court cloister' },

    { key: 'qb_college_range_m', name: 'College range (house of studies, side)', wealth: 0.65, types: ['religious', 'multi-family dwelling'], units: 2, lot: [50, 15],
      bodies: [qStack(0, -1.3, 50.0, 11.6, [3.4, 3.0], { id: 'college-m', y: 0.7, levels: [{ h: 3.2 }, { h: 2.8 }], wall: 0.4, stair: STEEP,
        doors: Array.from({ length: 4 }, function (_, i) { return { at: [R3(-25 + 50 * (i + 0.5) / 4), 4.5], w: 1.6 }; }),
        program: [['school', 'library', 'kitchen', 'store'], ['dormitory', 'dormitory', 'study']] })],
      note: 'two-storey 50 m side college range' },

    { key: 'qb_college_range_s', name: 'College range (house of studies, gate side)', wealth: 0.65, types: ['religious', 'multi-family dwelling'], units: 2, lot: [31, 15],
      bodies: [qStack(0, -1.3, 31.0, 11.6, [3.4, 3.0], { id: 'college-s', y: 0.7, levels: [{ h: 3.2 }, { h: 2.8 }], wall: 0.4, stair: STEEP,
        doors: Array.from({ length: 2 }, function (_, i) { return { at: [R3(-15.5 + 31 * (i + 0.5) / 2), 4.5], w: 1.6 }; }),
        program: [['school', 'study', 'store'], ['dormitory', 'study']] })],
      note: 'two-storey 31 m gate-flanking college/refectory range' },

    { key: 'qb_gate_temple', name: 'Gate temple', wealth: 0.78, types: ['religious'], lot: [17, 20],
      bodies: [{ id: 'temple', poly: rect(16.0, 13.0, 0, -1.5), y: 1.4, levels: [{ h: 4.4 }, { h: 3.4 }], wall: 0.42, roof: 'flat',
        doors: [{ at: [0, 5.0], w: 2.0 }], program: [['qb_dukhang', 'antechamber'], ['shrine', 'study']] }],
      note: 'two-storey ring-gate temple (16 x 13 at z -1.5 on 1.4 m plinth) flanked by exterior kora prayer-wheel rows' },

    { key: 'qb_hostel', name: "Pilgrims' hostel", wealth: 0.5, types: ['tavern/inn', 'multi-family dwelling'], units: 2, lot: [24, 18],
      bodies: [{ id: 'hostel', poly: rect(24.0, 14.0, 0, -1.0), y: 0.7, levels: batLevels(24.0, 14.0, 0, -1.0, [3.4, 2.9, 2.8]), wall: 0.4, roof: 'flat',
        doors: [{ at: [0, 6.0], w: 1.8 }], program: [['tavern', 'kitchen', 'store'], ['dormitory', 'dormitory'], ['dormitory', 'bedroom']] }],
      note: 'three-storey kora pilgrims\' hostel (24 x 14 at z -1 on 0.7 m plinth) with prayer drums beside the portal' },

    { key: 'qb_caravanserai', name: 'Caravanserai', wealth: 0.52, types: ['tavern/inn', 'infrastructure'], lot: [44, 48],
      bodies: [
        { id: 'back-range', poly: rect(44.0, 6.5, 0, -18.75), y: 0.6, levels: batLevels(44.0, 6.5, 0, -18.75, [3.4, 2.8]), wall: 0.4, roof: 'flat', stair: STEEP,
          doors: [{ at: [-1.7, -15.5], w: 1.2 }], program: [['tavern', 'kitchen', 'store'], ['bedroom', 'bedroom', 'dormitory']] },
        { id: 'west-range', poly: rect(6.5, 31.0, -18.75, 0), y: 0.6, levels: batLevels(6.5, 31.0, -18.75, 0, [3.4, 2.8]), wall: 0.4, roof: 'flat', stair: STEEP,
          doors: [{ at: [-15.5, -1.7], w: 1.2 }], program: [['stable', 'store'], ['dormitory', 'bedroom']] },
        { id: 'east-range', poly: rect(6.5, 31.0, 18.75, 0), y: 0.6, levels: batLevels(6.5, 31.0, 18.75, 0, [3.4, 2.8]), wall: 0.4, roof: 'flat', stair: STEEP,
          doors: [{ at: [15.5, 1.7], w: 1.2 }], program: [['shop', 'store'], ['bedroom', 'bedroom']] }],
      note: 'road caravanserai (44 x 44 on 0.6 m plinth) with yak-stable lean-tos along the court and merchant rooms above' },

    { key: 'qb_ghats', name: 'Ghats', wealth: 0.72, types: ['religious', 'infrastructure'], lot: [48, 30],
      bodies: [{ id: 'ghat-shrine', poly: rect(8.0, 6.0, 0, -11.0), y: 4.8, levels: [{ h: 4.2 }], wall: 0.35, roof: 'flat',
        doors: [{ at: [0, -8.0], w: 1.6 }], program: ['shrine'] }],
      note: 'the whitewashed top-terrace shrine (8 x 6 at (0, -11), y 4.8) above the stepped ashlar bathing stairs to the sacred Alph' },

    { key: 'qb_chorten', name: 'Chorten', types: ['religious'], lot: [12, 12],
      skip: 'a solid stepped Buddhist/Dikri reliquary stupa surrounded by outdoor prayer drums: no interior room' },
    { key: 'qb_kora_arcade', name: 'Kora arcade', types: ['religious', 'infrastructure'], lot: [24.4, 6],
      skip: 'an open-fronted colonnaded prayer-wheel walk along the kora circuit' },
    { key: 'qb_kora_corner', name: 'Kora arcade corner', types: ['religious', 'infrastructure'], lot: [14, 14],
      skip: 'two open prayer-wheel arcade runs meeting at a solid chorten-capped corner pier' },
    { key: 'qb_wheel_house', name: 'Wheel house', types: ['religious'], lot: [12, 12],
      skip: 'an open-fronted three-walled pavilion housing a 5.2 m spinning Song drum drawn by the builder (qnWheelInside)' },
    { key: 'qb_shrine', name: 'Wayside shrine', types: ['religious'], lot: [6, 4],
      skip: 'a 2.2 x 1.8 m wayside devotional niche glazed on the front and already furnished inside by buildQbShrine' },
    { key: 'qb_meditation_garden', name: 'Meditation garden', types: ['religious'], lot: [78, 78],
      skip: 'an open 74 m walled garden of raked stone, lotus water, hedge rings, or 3.4 m solo meditation cells' },

    /* ==================== THE TEMPLE MOUNTAIN & WALLS (3 habitable + 6 skips — 89q4-qb-temple.js) ==================== */
    { key: 'qb_temple', name: 'Great temple (the Rainbow Temple)', wealth: 0.95, types: ['religious'], lot: [120, 120],
      bodies: [{ id: 'sanctum', poly: rect(28.0, 28.0, 0, 0), y: 18.9, levels: [{ h: 5.0 }], wall: 0.55, roof: 'flat',
        doors: [{ at: [0, 14.0], w: 2.6 }, { at: [0, -14.0], w: 2.6 }, { at: [14.0, 0], w: 2.6 }, { at: [-14.0, 0], w: 2.6 }],
        program: ['qb_dukhang', 'audience', 'shrine'] }],
      rooms: [
        { id: 'lantern-shrine', kind: 'shrine', level: 1, poly: rect(18.5, 9.1, 0, 4.6), y: 24.2, h: 4.4,
          doors: [{ at: [0, 0.05], w: 1.4, to: '.lantern-library', swing: 'out' }],
          fixtures: [{ id: 'lantern-well', kind: 'stairwell', x: -6.5, z: 4.6, ry: 0, w: 1.4, d: 2.2, h: 4.4, clearance: { front: 0.9 }, reach: true }] },
        { id: 'lantern-library', kind: 'library', level: 1, poly: rect(18.5, 9.1, 0, -4.6), y: 24.2, h: 4.4,
          doors: [{ at: [0, -0.05], w: 1.4, to: '.lantern-shrine', swing: 'in' }] }],
      note: 'the two-storey Rainbow Temple sanctum (28 x 28 dukhang/audience ground hall at y 18.9 plus the centered 19.6 x 19.6 red upper lantern shrine and scripture library at y 24.2) atop the three 6 m stepped platforms under the city\'s sole golden dome' },

    { key: 'qb_hall_decree', name: 'Hall of the Decree (the Prismarchy)', wealth: 0.94, types: ['civic', 'religious'], lot: [42, 42],
      bodies: [{ id: 'decree-hall', poly: rect(40.0, 28.0, 0, -3.0), y: 2.2, levels: batLevels(40.0, 28.0, 0, -3.0, [5.8, 4.4, 4.0]), wall: 0.55, roof: 'flat',
        doors: [{ at: [0, 11.0], w: 3.2 }, { at: [-9.0, 11.0], w: 1.8 }, { at: [9.0, 11.0], w: 1.8 }],
        program: [['audience', 'qb_dukhang', 'committee'], ['committee', 'library', 'study'], ['study', 'shrine', 'store']] }],
      note: 'seat of the Council of Eight Prismarchs (40 x 28 at z -3 on 2.2 m plinth, ten-column portico and eight spoke banners)' },

    { key: 'qb_treasury', name: 'Treasury', wealth: 0.88, types: ['civic'], lot: [24, 26],
      bodies: [qStack(0, -1.0, 24.0, 20.0, [5.0, 4.2, 3.8], { id: 'treasury', y: 1.6, levels: [{ h: 4.8 }, { h: 4.0 }, { h: 3.6 }], wall: 0.55, windows: false,
        doors: [{ at: [0, 9.0], w: 2.2 }], program: [['guard', 'magazine'], ['magazine', 'store'], ['study', 'store']] })],
      note: 'the iron-barred three-storey Treasury of the Faith (24 x 20 at z -1 on 1.6 m plinth, slit vents below top floor)' },

    { key: 'qb_great_wheel', name: 'Great wheel house', types: ['religious'], lot: [34, 28],
      skip: 'open on all four sides between corner piers around the 9 m water-driven Song wheel' },
    { key: 'qb_temple_mountain', name: 'The Temple Mountain', types: ['religious', 'civic'], lot: [312, 312],
      skip: 'ring-0 composite landmark placing qb_temple, qb_hall_decree, qb_treasury, qb_great_wheel, and qb_chorten (each furnished under its own key)' },
    { key: 'qb_wall', name: 'Ring wall', types: ['military', 'infrastructure'], lot: [30, 14],
      skip: 'solid battered ashlar-and-wash curtain wall with crenellated parapet walk' },
    { key: 'qb_wall_corner', name: 'Wall corner tower', types: ['military'], lot: [12, 12],
      skip: 'solid corner bastion with high arrow-slits and no ground room door' },
    { key: 'qb_terrace_stair', name: 'Terrace stair', types: ['infrastructure'], lot: [10, 24],
      skip: 'stepped exterior ashlar stair flights and landings between ring terraces' },
    { key: 'qb_wall_gate', name: 'Gate tower', types: ['military', 'infrastructure'], lot: [40, 16],
      skip: 'vaulted open gate passage between solid flanking bastion towers with no ground-level room doors' }
  ] });
})(KratorInteriors);
