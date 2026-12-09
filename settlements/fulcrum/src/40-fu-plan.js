// prefix: fu
// ================================================================= FULCRUM - the plan, the grammars and the first ward's fill ([G data])
// PLAN.md sections 3 to 6, step F3. The whole city is one KCITY.hex plan (core/city/hex/38); this page fills and draws ONE
// ward of it at the city's own coordinates (the Forbidden City's centre is the origin, north is -z): the quay ward of the
// Petitions sextant that fronts the First Water west of the south gate. Plain records and pure functions: no THREE, no DOM.
//   FU.S        the city's plan            FU.ward     the ward's record          FU.F     its fill (KCITY.hex.infill)
//   FU.edge(x, z)   metres to the nearest water's edge (negative: in the water)   FU.h(x, z)   the ground
//   FU.inWard(x, z), FU.reaches, FU.forks, FU.bridges, FU.landings, FU.box (what the page draws round the ward)
var FU = (function () {
  'use strict';
  var H = KCITY.hex, WORLD = 75000, WARD = 'fu:w.n1.3.b.s';
  var S = H.plan({ id: 'fu' });
  var ward = null, i;
  for (i = 0; i < S.wards.length; i++) if (S.wards[i].id === WARD) ward = S.wards[i];
  if (!ward) throw new Error('FU: the plan has no ward ' + WARD);

  /* the pieces (kits/eternian): a key, a variant, who lives and works there (planning figures, PLAN.md section 12) */
  var P = {
    house:   { key: 'et_hex_house', use: 'dwelling', people: 7 },
    hut:     { key: 'et_hex_hut', use: 'dwelling', people: 4 },
    cell:    { key: 'et_mod_poor', v: [0, 3], use: 'dwelling', people: 5, o: { frame: 'hex_silt_cell' } },
    shop:    { key: 'et_shophouse', v: 1, use: 'shop', people: 4, jobs: 2 },
    bake:    { key: 'et_bakehouse', v: 1, use: 'food', jobs: 4 },
    brew:    { key: 'et_brewhouse', v: 1, use: 'food', jobs: 5 },
    weave:   { key: 'et_weaver', v: 1, use: 'trade', jobs: 6 },
    smith:   { key: 'et_smithy', v: 1, use: 'trade', jobs: 4 },
    print:   { key: 'et_printer', use: 'trade', jobs: 5 },
    tube:    { key: 'et_tube_station', use: 'civic', jobs: 2 },
    shrine:  { key: 'et_shrine_niche', use: 'faith' },
    tea:     { key: 'et_tea_house', use: 'food', jobs: 6 },
    villa:   { key: 'et_hex_villa', use: 'dwelling', people: 12 },
    suite:   { key: 'et_tower_suite', v: [0, 1, 2], use: 'dwelling', people: 80, jobs: 30 },
    stack:   { key: 'et_tower_stack', v: [0, 1], use: 'civic', jobs: 12 },
    comb:    { key: 'et_mod_comb', v: [0, 1, 3], use: 'dwelling', people: 65, jobs: 10 },
    combP:   { key: 'et_mod_comb', v: 2, use: 'dwelling', people: 85, jobs: 8 },
    market:  { key: 'et_market_hall', use: 'market', jobs: 40 },
    granary: { key: 'et_mod_granary', v: [0, 1], use: 'store', jobs: 14 },
    store:   { key: 'et_warehouse', use: 'store', jobs: 12 },
    /* the modular houses (kits/eternian/extra/88p, ETMOD on core/modhouse): a frame each, the slots seeded per lot by the page
       (90z), so no two come out alike. They stand among the kit's fixed houses, not in place of them */
    houseL:  { key: 'et_mod_common', use: 'dwelling', people: 7, o: { frame: 'hex_lantern_house' } },
    houseD:  { key: 'et_mod_common', use: 'dwelling', people: 7, o: { frame: 'deco_buttress_hex' } },
    houseE:  { key: 'et_mod_poor', use: 'dwelling', people: 6, o: { frame: 'elongated_hex_row' } },
    arcade:  { key: 'et_mod_common', use: 'shop', people: 4, jobs: 2, o: { frame: 'canal_arcade_infill' } },
    slot:    { key: 'et_mod_poor', use: 'shop', people: 3, jobs: 2, o: { frame: 'canal_infill_shophouse' } },
    palace:  { key: 'et_mod_ministry', use: 'dwelling', people: 12, o: { frame: 'double_eave_hex_palace' } },
    organ:   { key: 'et_mod_ministry', use: 'dwelling', people: 12, o: { frame: 'gothic_organ_hex_tower' } }
  };
  /* a grammar's house and shop weights spread over the fixed piece and the modular frames, in these shares */
  var SPREAD = [[P.house, [[P.house, 0.25], [P.houseL, 0.3], [P.houseD, 0.25], [P.houseE, 0.2]]],
                [P.shop, [[P.shop, 0.3], [P.arcade, 0.45], [P.slot, 0.25]]]];
  var spread = function (list) {
    var out = [];
    list.forEach(function (e) {
      var sp = null; SPREAD.forEach(function (s) { if (s[0] === e[0]) sp = s[1]; });
      if (sp) sp.forEach(function (s) { out.push([s[0], e[1] * s[1]]); }); else out.push(e);
    });
    return out;
  };
  /* the comb grammars this ward uses (PLAN.md section 6 names eleven) */
  var G = {
    comb: {
      court: [[P.shrine, 55], [null, 45]],
      quota: [{ piece: P.bake, n: 1, ring: 'rim' }, { piece: P.brew, n: 1, ring: 'rim' }, { piece: P.weave, n: 1, ring: 'inner' }],
      rim:   [[P.house, 58], [P.shop, 22], [P.cell, 8], [P.hut, 6], [null, 6]],
      inner: [[P.house, 52], [P.hut, 16], [P.cell, 12], [null, 20]]
    },
    /* the Petitions' own: three comb houses round the court (a comb of 37 lots holds three flowers beside its middle
       lot, not the five PLAN.md first wrote), shops and houses on the street lots left, cells and yards inside */
    dense: {
      blocks: [[P.comb, 70], [P.combP, 30]],
      court: [[P.shrine, 50], [null, 50]],
      quota: [{ piece: P.bake, n: 1, ring: 'rim' }, { piece: P.print, n: 1, ring: 'rim' }],
      rim:   [[P.shop, 45], [P.house, 40], [P.cell, 15]],
      inner: [[null, 60], [P.cell, 25], [P.hut, 15]]
    },
    tower: {
      flower: [[P.suite, 1]],
      quota: [{ piece: P.tube, n: 1, ring: 'rim' }, { piece: P.print, n: 1, ring: 'rim' }],
      rim:   [[P.house, 60], [P.shop, 30], [null, 10]],
      inner: [[null, 55], [P.house, 45]]
    },
    garden: {
      flower: [[P.villa, 1], [P.palace, 1], [P.organ, 1], [P.tea, 1]],
      rim:   [[P.house, 70], [P.shop, 10], [null, 20]],
      inner: [[null, 50], [P.house, 50]]
    },
    /* the bulk store on the landing's comb: a comb granary of the Granary Office on the middle flower */
    store: {
      flower: [[P.granary, 1]],
      quota: [{ piece: P.brew, n: 1, ring: 'rim' }, { piece: P.bake, n: 1, ring: 'rim' }],
      rim:   [[P.shop, 40], [P.house, 45], [null, 15]],
      inner: [[null, 60], [P.hut, 25], [P.cell, 15]]
    },
    /* the strips: the lots a canal or a Way cut off a comb, facing the water. Shops and houses along the quay with gaps
       of open apron where a boat ties up; houses and cells behind */
    quay: {
      row:  [[P.shop, 40], [P.house, 25], [P.bake, 5], [null, 30]],
      back: [[P.house, 50], [P.hut, 20], [P.cell, 15], [null, 15]]
    },
    market: {
      flower: [[P.market, 1]],
      quota: [{ piece: P.smith, n: 1, ring: 'rim' }, { piece: P.tube, n: 1, ring: 'rim' }],
      rim:   [[P.shop, 45], [P.house, 40], [null, 15]],
      inner: [[null, 45], [P.house, 35], [P.hut, 20]]
    }
  };
  Object.keys(G).forEach(function (g) { ['rim', 'inner', 'row', 'back'].forEach(function (r) { if (G[g][r]) G[g][r] = spread(G[g][r]); }); });
  /* which grammar a comb of this ward takes: the comb nearest the landing is the store (the granary by its quay), the next the market, the
     comb the seed ranks first of the rest holds the suite tower, the next a garden; the others are common */
  var landings = S.landings.filter(function (l) { return l.ward === WARD; });
  var combs = S.combs.filter(function (c) { return c.ward === WARD; });
  var gmap = {};
  (function () {
    var L = landings[0], near = combs.slice().sort(function (a, b) {
      return Math.hypot(a.c[0] - L.x, a.c[1] - L.z) - Math.hypot(b.c[0] - L.x, b.c[1] - L.z) || (a.id < b.id ? -1 : 1); });
    gmap[near[0].id] = 'store';
    gmap[near[1].id] = 'market';
    var rest = near.slice(2).filter(function (c) { return c.whole; }).sort(function (a, b) {
      return KRAND.hash(WORLD, 31, a.a, a.b) - KRAND.hash(WORLD, 31, b.a, b.b) || (a.id < b.id ? -1 : 1); });
    if (rest[0]) gmap[rest[0].id] = 'tower';
    if (rest[1]) gmap[rest[1].id] = 'garden';
    if (rest[2]) gmap[rest[2].id] = 'dense';
    if (rest[3]) gmap[rest[3].id] = 'dense';
  })();
  var grammarOf = function (w, c) { return gmap[c.id] || 'comb'; };
  /* the granary and the market hall face the landing: the granary's leg and the hall's front look to the quay */
  var faceOf = function (w, c) { var g = gmap[c.id]; return (g === 'store' || g === 'market') && landings[0] ? [landings[0].x, landings[0].z] : null; };
  /* a strip is built as a quay row only when every lot of it is within a porter's reach of the landing (PLAN.md section 12:
     300 m); one past it stays open apron until a landing nearer it is built */
  var REACH = 300, rowFar = {};
  if (landings[0]) S.rows.forEach(function (r) { if (r.ward === WARD && Math.hypot(r.x - landings[0].x, r.z - landings[0].z) > REACH) rowFar[r.strip] = 1; });
  var rowGrammarOf = function (w, st) { return landings[0] && !rowFar[st.id] ? 'quay' : null; };
  var F = H.infill(S, { world: WORLD, wards: [WARD], grammars: G, grammarOf: grammarOf, faceOf: faceOf, rowGrammarOf: rowGrammarOf });

  /* the ground the page draws: the ward and 90 m round it */
  var xs = ward.poly.map(function (p) { return p[0]; }), zs = ward.poly.map(function (p) { return p[1]; });
  var box = [Math.min.apply(null, xs) - 96, Math.min.apply(null, zs) - 96, Math.max.apply(null, xs) + 96, Math.max.apply(null, zs) + 96];
  var inBox = function (p, m) { return p[0] > box[0] - m && p[0] < box[2] + m && p[1] > box[1] - m && p[1] < box[3] + m; };
  var reaches = S.reaches.filter(function (r) { return inBox(r.a, 40) || inBox(r.b, 40) || inBox([(r.a[0] + r.b[0]) / 2, (r.a[1] + r.b[1]) / 2], 40); })
    .map(function (r) { return { id: r.id, kind: r.kind, gauge: r.gauge, a: r.a, b: r.b, hw: H.GAUGE[r.gauge].water / 2 }; });
  var forks = S.forks.filter(function (f) { return inBox([f.x, f.z], 40); });
  var bridges = S.bridges.filter(function (b) { return inBox([b.x, b.z], -60); });
  var LEVEL = { quay: 0, water: -1.4, bed: -3.6 };

  function segDist(x, z, a, b) {
    var dx = b[0] - a[0], dz = b[1] - a[1], L2 = dx * dx + dz * dz, t = L2 > 0 ? ((x - a[0]) * dx + (z - a[1]) * dz) / L2 : 0;
    t = t < 0 ? 0 : t > 1 ? 1 : t;
    return Math.hypot(x - a[0] - dx * t, z - a[1] - dz * t);
  }
  /* metres to the nearest water's edge: negative in a canal or a basin */
  function edge(x, z) {
    var e = 1e9, k, d;
    for (k = 0; k < reaches.length; k++) { d = segDist(x, z, reaches[k].a, reaches[k].b) - reaches[k].hw; if (d < e) e = d; }
    for (k = 0; k < forks.length; k++) { d = Math.hypot(x - forks[k].x, z - forks[k].z) - forks[k].r; if (d < e) e = d; }
    return e;
  }
  /* the ground: the quays level, the canal's bed under its water, a wall's width between them (the quay wall hides it) */
  function h(x, z) {
    var e = edge(x, z);
    if (e >= 0.6) return LEVEL.quay;
    if (e <= -0.2) return LEVEL.bed;
    return LEVEL.bed + (LEVEL.quay - LEVEL.bed) * (e + 0.2) / 0.8;
  }
  function inWard(x, z) {
    var c = H.cellOf(S, x, z);
    if (c[0] !== ward.cell[0] || c[1] !== ward.cell[1]) return false;
    var p = H.partOf(S, x, z);
    return p.part === ward.part && p.sector === ward.sector;
  }
  return { world: WORLD, WARD: WARD, S: S, ward: ward, pieces: P, grammars: G, grammarOf: grammarOf, gmap: gmap, F: F, combs: combs,
    landings: landings, reaches: reaches, forks: forks, bridges: bridges, box: box, level: LEVEL, edge: edge, h: h, inWard: inWard, segDist: segDist };
})();
