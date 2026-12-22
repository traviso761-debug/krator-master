/* ==================== kits/yuni extra 59s: the Yuni sites' plans as records (YSITES; plain data, [G data]) ====================
   openworld/PLAN-YUNI-SITES.md sections 4.1 and 4.2 (Travis, 2026-12-15: "build Ranger HQ and Lasso"). A site is a record: its
   pin, its people, and every placed piece as {id, key, v, x, z, ry, y, role, kind, w, d, h}, in site metres (x east, z south,
   the origin the site's anchor: the fort's parade, Lasso's well); a piece's front (+z of its frame) faces (sin ry, cos ry).
   Walls, towers and gates are pieces too ('wall' kind: they may meet each other). The builder (71-yu-sites-draw.js) draws the
   records and decides nothing; the checks are plain functions here, run by the node test and by the page's verify.
   No three.js, no DOM. Seeds from core/rand (KRAND.child of the piece's stable id), never from draw order.
     YSITES.rangerHQ()   the Stalker-watch fort (catch-bowl/PLAN-SITES.md 10; PLAN-SIM.md 4a)
     YSITES.lasso()      the Guild's and the Geomancers' compounds at the last water (catch-bowl/PLAN-SITES.md 6)
     YSITES.upsprings()  the muster ground at the valley road's head (PLAN-YUNI-SITES 3.2; S2, 2026-12-21)
     YSITES.downback()   the switchback relay on the wall (3.3; S2): benches, the highway's legs, the toll gates
     YSITES.spindleFan() the frontier outpost on the loess fan, base for the Loom (5.1; S3)
     YSITES.darling()    the walled caravan relay on the Slabfields' basalt (5.2; S4, 2026-12-21)
     YSITES.ostrukh()    the lake town: terraces down to the polynya quay, the priory on top (5.3; S4)
     YSITES.sistaRiba()  the farm village on the river road, its Tabisti tenants at the east end (3.4; S5)
     YSITES.bissa()      the Geomancers' oil and coal patch on the delta (3.5; S5)
     YSITES.pitHead()    the Ropers' works: the maar-floor camp and the rim gantries, one site in two parts (5.4; S6)
     YSITES.check(S)     the site's rules: [] when sound, else the broken ones
   S2 and S3 sites carry S.ways (roads, lanes, tracks: {id, kind, w, pts:[[x, z, y]]}); a piece of kind 'ground' (a bench's fill,
   a ramp, the scarp, the leat, a field) is ground others may stand on (YSITES.support), never a building.                */
(function (root) {
  'use strict';
  var KR = root.KRAND;
  /* every key a site places, with the footprint its ASSET declares (the page asserts they agree: 59t, kits/yuni 56-59o) */
  var DIMS = {
    site_wall: [12, 3, 7.5], site_wall_low: [10, 1.6, 3.6], site_watch_tower: [9, 9, 17], site_fort_gate: [16, 10, 12],
    site_compound_gate: [8, 4, 6.5], site_rangers_hall: [28, 18, 13.6], site_storehouse: [22, 10, 6.6], site_cistern: [10, 10, 5.5],
    site_bounty_board: [3.5, 1.2, 3.2], site_gate_gun: [2, 2, 3], site_salvage_yard: [18, 14, 5], site_shared_well: [10, 10, 5],
    site_trough: [6, 2, 1.1], site_drum_store: [10, 6, 4.2], site_ley_stone: [3, 3, 2.6], site_barracks: [30, 12, 5.4], site_smithy: [12, 12, 7.6], site_infirmary: [12, 12, 5],
    site_commander_house: [14, 14, 7.2], site_officers_house: [12, 12, 5], site_family_row: [11, 11, 4.4], site_caravanserai: [14, 12, 5.2],
    site_counting_house: [11, 9, 6.4], site_survey_house: [13, 10, 9.6], site_geo_workshop: [13, 11, 5.4], site_hands_hut: [8, 9, 4], site_grove: [12, 12, 11],
    civic_bell_tower: [8, 8, 22], rich_tower_house: [14, 14, 29], yu_mod_middle: [14, 14, 13], yu_mod_poor: [11, 11, 9],
    mid_courtyard_house: [12, 12, 11], trade_smithy: [12, 12, 8], prop_hangar: [5, 4, 3], prop_animal_pen: [8, 8, 2.4],
    prop_market_tent: [5, 5, 3], trade_tavern: [14, 12, 13], mid_djenne_house: [11, 9, 11], mid_round_tower_house: [13, 10, 12],
    trade_craft_shed: [13, 11, 6], poor_cone_cluster: [14, 12, 8], poor_egg_hut: [8, 9, 7.5],
    /* S2 and S3 (2026-12-21): Upsprings, Downback, Spindle Fan */
    site_spring_head: [16, 10, 2.2], site_well_house: [16, 12, 10.5], site_serai_range: [14, 12, 5.2], site_stall_row: [28, 6, 3.2],
    site_gun_post: [3, 3, 7], site_shop_house: [12, 10, 5], site_village_house: [12, 12, 5], site_village_hut: [9, 9, 4],
    site_tabisti_house: [11, 10, 4.8], site_toll_gate: [12, 5, 6.5], site_bench_fill: [40, 12, 8], site_riser_fill: [20, 12, 8],
    site_scarp: [40, 6, 30], site_road_ramp: [40, 12, 8], site_seep: [3, 6, 1.2], site_waystation: [24, 16, 11.5], site_rope_store: [20, 9, 5],
    site_salt_shed: [10, 8, 4.6], site_granary: [14, 10, 7.8], site_homestead: [16, 14, 4.4], site_dugout: [9, 8, 3.4],
    site_leat: [40, 2.4, 0.6], site_field: [32, 22, 0.6], site_hedge: [40, 3, 11],
    /* S4 to S6 (2026-12-21): Darling, Ostrukh-on-Water, Sista Riba, Bissa, Pit-Head 04 */
    site_stone_homestead: [16, 14, 4.6], site_factor_house: [16, 14, 7], site_basalt_gate: [14, 6, 7], site_frontier_hall: [20, 14, 10.5],
    site_byre: [18, 10, 5.6], site_priory: [22, 16, 11], site_courtyard_house: [16, 16, 5], site_mill: [14, 10, 6.4],
    site_chapter_house: [14, 10, 9], site_still: [16, 10, 11], site_workers_line: [24, 8, 4.4], site_felt_claim: [7, 7, 4.2],
    site_ingot_store: [12, 8, 5], site_fodder_store: [14, 8, 5.2], site_windlass_house: [12, 10, 6.4], site_bothy: [9, 8, 4],
    site_dry_wall: [12, 2, 3.6], site_dry_corner: [2.2, 2.2, 3.8], site_terrace_fill: [40, 12, 6], site_water: [60, 40, 0.3], site_river: [40, 14, 0.3],
    site_quay: [40, 8, 1.2], site_qanat: [40, 4, 1.5], site_bridge: [8, 24, 1.6], site_threshing_floor: [14, 14, 0.6],
    site_pumpjack: [8, 3, 6], site_tank: [8, 8, 6], site_coal_drift: [12, 8, 6], site_spoil_tip: [20, 16, 7], site_kettles: [14, 8, 4],
    site_gantry_foot: [10, 10, 12], site_gantry_head: [12, 8, 10]
  };
  var VARIANTS = { civic_bell_tower: 1, rich_tower_house: 2, yu_mod_middle: 6, yu_mod_poor: 6, mid_courtyard_house: 2, trade_smithy: 2,
    prop_hangar: 2, prop_animal_pen: 2, prop_market_tent: 2, trade_tavern: 2, mid_djenne_house: 3, mid_round_tower_house: 3,
    trade_craft_shed: 2, poor_cone_cluster: 3, poor_egg_hut: 3, site_watch_tower: 2, site_grove: 2,
    site_shop_house: 4, site_village_house: 3, site_village_hut: 3, site_tabisti_house: 2, site_road_ramp: 4, site_field: 4, site_homestead: 3, site_dugout: 2,
    site_stone_homestead: 3, site_courtyard_house: 3, site_workers_line: 2, site_felt_claim: 3, site_terrace_fill: 3 };
  var FACE = { n: Math.PI, s: 0, e: Math.PI / 2, w: -Math.PI / 2 };   /* the ry that turns a piece's front to a compass side */

  function site(id, o) { return { id: id, name: o.name, pin: o.pin, polity: o.polity, people: o.people, ground: o.ground, keepers: o.keepers || null,
    pieces: [], walls: [], yards: [], ways: [], notes: o.notes || [] }; }
  function way(S, id, kind, w, pts) { S.ways.push({ id: S.id + '.' + id, kind: kind, w: w, pts: pts.map(function (q) { return [q[0], q[1], q[2] || 0]; }) }); }
  function put(S, role, key, x, z, ry, o) {
    o = o || {}; var dm = DIMS[key]; if (!dm) throw new Error('YSITES: no dims for ' + key);
    var n = S.pieces.length, id = S.id + '.' + role + '.' + n;
    var nv = VARIANTS[key] || 1, v = o.v == null ? (KR ? KR.child(0x5951, id) >>> 0 : n * 7) % nv : o.v;
    var p = { id: id, key: key, v: v >>> 0, x: x, z: z, ry: ry || 0, y: o.y == null ? 0 : o.y, role: role, kind: o.kind || 'building',
      group: o.group || null, w: dm[0], d: dm[1], h: dm[2], seed: KR ? KR.child(0x5952, id) >>> 0 : n + 1 };
    if (o.walk === false) p.walk = false;   /* ground no foot stands on (water, a scarp, a bridge's deck over its river) */
    S.pieces.push(p); return p;
  }
  /* a wall run from a to b (site metres), of `key` segments evenly spaced and overlapping where the run is not a whole number of them;
     the segment's front faces `out` */
  function wallRun(S, key, ax, az, bx, bz, out, group) {
    var L = Math.hypot(bx - ax, bz - az), seg = DIMS[key][0]; if (L < 1) return;
    var n = Math.max(1, Math.ceil(L / seg - 0.05)), along = Math.atan2(bx - ax, bz - az);
    for (var i = 0; i < n; i++) {
      var t = (i + 0.5) / n, x = ax + (bx - ax) * t, z = az + (bz - az) * t;
      put(S, 'wall', key, x, z, FACE[out], { kind: 'wall', group: group, v: 0 });
    }
    S.walls.push({ key: key, a: [ax, az], b: [bx, bz], out: out, group: group, along: along });
  }
  /* a rectangular enclosure: corners (and any feature: tower or gate) take their share of the side, the runs between are walls */
  function enclosure(S, o) {
    var x0 = o.cx - o.hw, x1 = o.cx + o.hw, z0 = o.cz - o.hd, z1 = o.cz + o.hd, cw = o.corner ? DIMS[o.corner][0] / 2 : 0;
    var sides = { n: [[x0, z0], [x1, z0]], s: [[x0, z1], [x1, z1]], w: [[x0, z0], [x0, z1]], e: [[x1, z0], [x1, z1]] };
    if (o.corner) [[x0, z0], [x1, z0], [x0, z1], [x1, z1]].forEach(function (c, i) {
      put(S, 'corner-tower', o.corner, c[0], c[1], [FACE.n, FACE.e, FACE.w, FACE.s][i], { kind: 'wall', group: o.group }); });
    Object.keys(sides).forEach(function (sd) {
      var A = sides[sd][0], B = sides[sd][1], horiz = sd === 'n' || sd === 's';
      var a = (horiz ? A[0] : A[1]) + cw, b = (horiz ? B[0] : B[1]) - cw, cuts = [];
      (o.features || []).filter(function (f) { return f.side === sd; }).forEach(function (f) {
        var hw = DIMS[f.key][0] / 2, at = f.at;
        var fx = horiz ? at : A[0], fz = horiz ? A[1] : at;
        var p = put(S, f.role, f.key, fx, fz, FACE[sd], { kind: 'wall', group: o.group, v: f.v });
        if (f.then) f.then(p);
        cuts.push([at - hw, at + hw]);
      });
      cuts.sort(function (p, q) { return p[0] - q[0]; });
      var from = a; cuts.concat([[b, b]]).forEach(function (c) {
        if (c[0] - from > 1) { if (horiz) wallRun(S, o.wall, from, A[1], c[0], A[1], sd, o.group); else wallRun(S, o.wall, A[0], from, A[0], c[0], sd, o.group); }
        from = Math.max(from, c[1]);
      });
    });
    S.yards.push({ group: o.group, x0: x0, x1: x1, z0: z0, z1: z1, kind: 'inside' });
  }

  /* ---- Ranger HQ (sz85a8i5js; 1420,1242; 1,982 m on Lake Vapora's shore; 500 people: the owner, 2026-11-24) ----
     A walled square on the valley's shoulder; the gate in the west wall, toward the road down the Stalker Gate to the Yuni
     valley; corner towers and two more on the east and south walls, whose lines east and south are the point of the place;
     the parade in the middle; the hall, the signal tower and the officers along the north wall; stores, smithy and salvage
     on the east; the families' rows along the south and west walls; the caravan yard outside the gate. */
  function rangerHQ() {
    var S = site('ranger_hq', { name: 'Ranger HQ', pin: { id: 'sz85a8i5js', px: [1420, 1242] }, polity: 'Yuni Emirate', people: 500,
      ground: { elev: 1982, slope_m_per_km: 16, note: 'drawn on flat ground; the lake is 2 km off, north' },
      notes: ['the gate faces west, to the Stalker Gate road down to the Yuni valley'] });
    enclosure(S, { group: 'fort', cx: 0, cz: 0, hw: 66, hd: 54, wall: 'site_wall', corner: 'site_watch_tower', features: [
      { side: 'w', at: 0, key: 'site_fort_gate', role: 'gate' },
      { side: 'e', at: 0, key: 'site_watch_tower', role: 'tower', v: 1 },
      { side: 's', at: 0, key: 'site_watch_tower', role: 'tower', v: 1 }] });
    /* the north range: the hall faces the parade, the signal tower beside it, the commander and the officers */
    put(S, 'hall', 'site_rangers_hall', 0, -33, FACE.s);
    put(S, 'signal-tower', 'civic_bell_tower', 21, -37, FACE.s);
    put(S, 'commander', 'site_commander_house', -24, -36, FACE.s);
    put(S, 'officers', 'site_officers_house', -41, -36, FACE.s);
    put(S, 'officers', 'site_officers_house', 42, -36, FACE.s);
    /* the east range: the quartermaster's store, the smithy, the charcoal, the salvage yard */
    put(S, 'stores', 'site_storehouse', 51, -10, FACE.w);
    put(S, 'smithy', 'site_smithy', 50, 13, FACE.w);
    put(S, 'charcoal', 'prop_hangar', 52, 26, FACE.w);
    put(S, 'salvage', 'site_salvage_yard', 29, 17, FACE.w);
    /* the south range: the families, the surgeon, the cistern */
    [-37].forEach(function (x) { put(S, 'families', 'site_family_row', x, 40, FACE.n); });
    [25, 38.5, 52].forEach(function (x) { put(S, 'families', 'site_family_row', x, 40, FACE.n); });
    put(S, 'surgeon', 'site_infirmary', -21, 40, FACE.n);
    put(S, 'cistern', 'site_cistern', 8, 38, FACE.n);
    /* the west range, either side of the gate's street: the rangers' barracks */
    put(S, 'barracks', 'site_barracks', -53, -26, FACE.e);
    put(S, 'barracks', 'site_barracks', -53, 26, FACE.e);
    put(S, 'store-shed', 'prop_hangar', -38, 14, FACE.e);
    /* outside the gate: the bounty board, the caravan yard where a train waits for its escort */
    put(S, 'bounty-board', 'site_bounty_board', -78, -9, FACE.w, { kind: 'fixture' });
    put(S, 'caravan-pen', 'prop_animal_pen', -96, -24, FACE.e);
    put(S, 'caravan-pen', 'prop_animal_pen', -96, 24, FACE.e);
    put(S, 'caravan-tent', 'prop_market_tent', -110, -10, FACE.e);
    put(S, 'caravan-tent', 'prop_market_tent', -110, 8, FACE.e);
    put(S, 'caravan-tent', 'prop_market_tent', -121, -1, FACE.e);
    put(S, 'caravan-shade', 'prop_hangar', -84, 21, FACE.e);
    put(S, 'trough', 'site_trough', -86, 12, FACE.e, { kind: 'fixture' });
    S.yards.push({ group: 'caravan-yard', x0: -128, x1: -72, z0: -32, z1: 32, kind: 'outside' });
    S.yards.push({ group: 'parade', x0: -26, x1: 18, z0: -20, z1: 26, kind: 'open' });
    S.sightlines = { towers: S.pieces.filter(function (p) { return p.key === 'site_watch_tower'; }).map(function (p) { return p.id; }), dirs: [[1, 0], [0, 1]], reach: 400 };
    return S;
  }

  /* ---- Lasso, "the last water" (Catch oasis; 1083,1474; 1,509 m; ~100 people; Yuni's Merchants' Guild and the Geomancers) ----
     Two compounds apart by more than their own width (catch-bowl/PLAN-SITES.md 12), one well between them that both draw on
     and neither owns, a caravan halt in season round the well, the hired hands' huts below. */
  function lasso() {
    var S = site('lasso', { name: 'Lasso', pin: { id: null, px: [1083, 1474], note: 'a Catch oasis, keepers Yuni' }, polity: 'Catch Oasis Stations', people: 100,
      ground: { elev: 1509, slope_m_per_km: 75, note: 'drawn on flat ground; on the map two shelves on a fan toe must be searched' },
      keepers: ['guild', 'geomancers'], notes: ['the hired hands\' huts are drawn in the Dasri manner on the Yuni engine (59v site_hands_hut): kits/dasri is not on this engine'] });
    enclosure(S, { group: 'guild', cx: -52, cz: 0, hw: 21, hd: 18, wall: 'site_wall_low', features: [
      { side: 'e', at: 0, key: 'site_compound_gate', role: 'gate' }] });
    put(S, 'lodging', 'site_caravanserai', -62, -8, FACE.e, { group: 'guild' });
    put(S, 'counting-house', 'site_counting_house', -63, 10, FACE.e, { group: 'guild' });
    put(S, 'water-store', 'site_cistern', -43, -10, FACE.s, { group: 'guild' });
    put(S, 'stable', 'prop_hangar', -42, 13, FACE.n, { group: 'guild' });
    put(S, 'stable-pen', 'prop_animal_pen', -49, 9, FACE.n, { group: 'guild' });
    enclosure(S, { group: 'geomancers', cx: 54, cz: -6, hw: 18, hd: 16, wall: 'site_wall_low', features: [
      { side: 'w', at: -6, key: 'site_compound_gate', role: 'gate' }] });
    put(S, 'survey-house', 'site_survey_house', 61, -13, FACE.w, { group: 'geomancers' });
    put(S, 'workshop', 'site_geo_workshop', 61, 2, FACE.n, { group: 'geomancers' });
    put(S, 'drum-store', 'site_drum_store', 44, -16, FACE.s, { group: 'geomancers' });
    put(S, 'eye-stone', 'site_ley_stone', 46, 3, FACE.w, { group: 'geomancers', kind: 'fixture' });
    /* the shared well and the halt round it */
    put(S, 'well', 'site_shared_well', 0, 0, FACE.s, { kind: 'well' });
    put(S, 'trough', 'site_trough', 0, 9, FACE.s, { kind: 'fixture' });
    put(S, 'trough', 'site_trough', 0, -9, FACE.n, { kind: 'fixture' });
    put(S, 'halt-tent', 'prop_market_tent', -14, 22, FACE.n);
    put(S, 'halt-tent', 'prop_market_tent', 0, 27, FACE.n);
    put(S, 'halt-tent', 'prop_market_tent', 14, 22, FACE.n);
    put(S, 'halt-pen', 'prop_animal_pen', 0, -24, FACE.s);
    put(S, 'halt-shade', 'prop_hangar', 16, -20, FACE.s);
    /* the palms and the reed-fringed seep the well was dug beside */
    put(S, 'grove', 'site_grove', -16, -22, FACE.s, { v: 0 });
    put(S, 'grove', 'site_grove', 18, 8, FACE.s, { v: 1 });
    put(S, 'grove', 'site_grove', -20, 6, FACE.s, { v: 0 });
    /* the hired hands, below the halt */
    put(S, 'hands', 'site_hands_hut', -12, 45, FACE.n);
    put(S, 'hands', 'site_hands_hut', 0, 47, FACE.n);
    put(S, 'hands', 'site_hands_hut', 12, 45, FACE.n);
    put(S, 'hands', 'site_hands_hut', 24, 42, FACE.n);
    S.well = { id: 'lasso.well', keepers: ['guild', 'geomancers'], piece: S.pieces.filter(function (p) { return p.role === 'well'; })[0].id };
    return S;
  }


  /* ---- Upsprings (supspring1; 1280,1106; 1,185 m on a fan falling 65 m/km south; 380 people: the owner, 2026-11-25) ----
     The spring head at the top of the fan, the Order's well-house over its outflow (the one Gaudi piece) and the spring square
     below it; the middling houses round the square; the road (to the Stalker Gate east, down the valley west) across the fan
     with the muster yard on it, a serai range either side of the yard to the north and the stall rows (a stall a beast) to the
     south, the gate gun on its post; the trades along the road; the poor houses down the fan round the lane loop. */
  function upsprings() {
    var S = site('upsprings', { name: 'Upsprings', pin: { id: 'supspring1', px: [1280, 1106] }, polity: 'Yuni Emirate', people: 380,
      ground: { elev: 1185, slope_m_per_km: 65, note: 'drawn on flat ground; on the map the fan falls south from the spring (north is up the fan)' },
      notes: ['trains wait in the muster yard for a Ranger escort up the Stalker Gate road (east)', 'the town is the plan\'s, drawn as a site record like Ranger HQ, not a KHAMLET village: the muster yard and the spring are the point of it'] });
    way(S, 'road', 'road', 6, [[-230, 20], [230, 20]]);
    way(S, 'lane-spring', 'lane', 5, [[0, -30], [0, 20]]);
    way(S, 'lane-down', 'lane', 5, [[-40, 20], [-40, 90], [40, 90], [40, 20]]);
    put(S, 'spring', 'site_spring_head', 0, -70, FACE.s, { kind: 'spring' });
    put(S, 'well-house', 'site_well_house', 0, -52, FACE.s);
    S.yards.push({ group: 'spring-square', x0: -14, x1: 14, z0: -44, z1: -30, kind: 'open', square: true });
    [[-30, -55, 'e'], [30, -55, 'w'], [-30, -36, 'e'], [30, -36, 'w']].forEach(function (h) { put(S, 'house', 'site_village_house', h[0], h[1], FACE[h[2]]); });
    /* the muster yard on the road, the serai ranges north of it, the stall rows south, the gun on its post at the east corner */
    S.yards.push({ group: 'muster-yard', x0: -30, x1: 30, z0: 8, z1: 36, kind: 'open', muster: true });
    put(S, 'serai', 'site_serai_range', -17, -1, FACE.s); put(S, 'serai', 'site_serai_range', 17, -1, FACE.s);
    put(S, 'stalls', 'site_stall_row', -17, 45, FACE.n); put(S, 'stalls', 'site_stall_row', 17, 45, FACE.n);
    put(S, 'gate-gun', 'site_gun_post', 36, 10, FACE.e, { kind: 'fixture' });
    put(S, 'trough', 'site_trough', -34, 30, FACE.s, { kind: 'fixture' }); put(S, 'trough', 'site_trough', 34, 30, FACE.s, { kind: 'fixture' });
    /* the trades on the road: harness maker, water-skins, chandler and cask maker in shop houses; the farrier in a smithy */
    put(S, 'harness', 'site_shop_house', -50, 8, FACE.s, { v: 0 }); put(S, 'water-skins', 'site_shop_house', -66, 8, FACE.s, { v: 1 });
    put(S, 'chandler', 'site_shop_house', 50, 8, FACE.s, { v: 2 }); put(S, 'casks', 'site_shop_house', 66, 8, FACE.s, { v: 3 });
    put(S, 'farrier', 'site_smithy', -50, 36, FACE.n); put(S, 'casks', 'site_shop_house', 50, 36, FACE.n, { v: 3 });
    /* the poor houses down the fan, round the lane loop and inside it */
    [-30, -15, 0, 15, 30].forEach(function (x) { put(S, 'house-poor', 'site_village_hut', x, 100, FACE.n); });
    [60, 75].forEach(function (z) { put(S, 'house-poor', 'site_village_hut', -52, z, FACE.e); put(S, 'house-poor', 'site_village_hut', 52, z, FACE.w); });
    put(S, 'house-poor', 'site_village_hut', -28, 70, FACE.w); put(S, 'house-poor', 'site_village_hut', 28, 70, FACE.e);
    put(S, 'house-poor', 'site_village_hut', -10, 78, FACE.s); put(S, 'house-poor', 'site_village_hut', 10, 78, FACE.s);
    return S;
  }

  /* ---- Downback (sdownback1; 1250,1065; -753 m on the wall, 113 m/km; 420 people: the owner, 2026-11-25) ----
     The switchback relay halfway down the Yuni-Locus highway: three benches cut into the wall (x along it, z downhill), the
     highway's legs on them joined by two ramps of 5% on their embankments. The lower bench (y 0) is the Tabisti quarter, the
     middle (y 8, the widest) the relay: the serai ranges, the stalls, the farrier and the Geomancers' drum shed for the oil
     going up; the upper (y 16) the Yuni houses and the cistern its seep feeds; a toll gate at each end of the road. */
  function downback() {
    var S = site('downback', { name: 'Downback', pin: { id: 'sdownback1', px: [1250, 1065] }, polity: 'Yuni Emirate', people: 420,
      ground: { elev: -753, slope_m_per_km: 113, note: 'drawn as three benches on a level base; on the map the wall falls about 1 in 9 (the plan\'s Q: keep it on the wall)' },
      notes: ['the Tabisti quarter is drawn in the Tabisti manner on the Yuni engine (59v site_tabisti_house): kits/eastern-abyssal is on Locus\'s frame',
        'the highway climbs on up the wall past the upper gate (west) and down to Locus past the lower (east)'] });
    S.benches = [{ id: 'lower', y: 0, z0: 10, z1: 40 }, { id: 'middle', y: 8, z0: -38, z1: -2 }, { id: 'upper', y: 16, z0: -74, z1: -50 }];
    way(S, 'highway', 'road', 7, [[150, 36, 0], [-85, 36, 0], [-85, 4, 0], [-80, 4, 0], [80, 4, 8], [85, 4, 8], [85, -6, 8], [-85, -6, 8], [-85, -44, 8],
      [-80, -44, 8], [80, -44, 16], [85, -44, 16], [85, -56, 16], [-98, -56, 16]]);
    var G = { kind: 'ground' };
    /* the fill: the middle bench, the risers under the ramps and their ends, the upper bench in two layers; the scarp behind */
    [-80, -40, 0, 40, 80].forEach(function (x) { [-8, -20, -32].forEach(function (z) { put(S, 'bench', 'site_bench_fill', x, z, FACE.s, G); }); });
    put(S, 'bench', 'site_riser_fill', 90, 4, FACE.s, G);
    [-60, -20, 20, 60].forEach(function (x) { put(S, 'bench', 'site_bench_fill', x, -44, FACE.s, G); });
    put(S, 'bench', 'site_riser_fill', -90, -44, FACE.s, G); put(S, 'bench', 'site_riser_fill', 90, -44, FACE.s, G);
    put(S, 'bench', 'site_riser_fill', 90, -44, FACE.s, { kind: 'ground', y: 8 });
    [0, 8].forEach(function (y) { [-80, -40, 0, 40, 80].forEach(function (x) { [-56, -68].forEach(function (z) { put(S, 'bench', 'site_bench_fill', x, z, FACE.s, { kind: 'ground', y: y }); }); }); });
    [-80, -40, 0, 40, 80].forEach(function (x) { put(S, 'scarp', 'site_scarp', x, -77, FACE.s, { kind: 'ground', walk: false }); });
    /* the two ramps, each four legs of 40 m rising 2 m (variant: which 2 m), west to east */
    [0, 1].forEach(function (r) { [-60, -20, 20, 60].forEach(function (x, k) { put(S, 'ramp', 'site_road_ramp', x, r ? -44 : 4, FACE.s, { kind: 'ground', y: r * 8, v: k }); }); });
    /* the toll gates, the passage along the road */
    put(S, 'gate', 'site_toll_gate', 92, 36, FACE.e, { y: 0 }); put(S, 'gate', 'site_toll_gate', -92, -56, FACE.w, { y: 16 });
    /* the lower bench: the Tabisti quarter */
    [-60, -38, -16, 6, 28, 50].forEach(function (x) { put(S, 'tabisti-house', 'site_tabisti_house', x, 22, FACE.s); });
    /* the middle bench: the relay */
    var M = { y: 8 };
    put(S, 'serai', 'site_serai_range', -50, -24, FACE.s, M); put(S, 'serai', 'site_serai_range', -28, -24, FACE.s, M);
    put(S, 'stalls', 'site_stall_row', 10, -30, FACE.s, M);
    put(S, 'drum-shed', 'site_drum_store', 50, -30, FACE.s, M);
    put(S, 'farrier', 'site_smithy', -75, -24, FACE.s, M);
    put(S, 'trough', 'site_trough', 35, -27, FACE.s, { y: 8, kind: 'fixture' });
    S.yards.push({ group: 'relay-yard', x0: -5, x1: 70, z0: -24, z1: -11, kind: 'open', y: 8, muster: true });
    /* the upper bench: the Yuni houses and the cistern its seep feeds */
    var U = { y: 16 };
    [-60, -35, -10, 15, 40].forEach(function (x) { put(S, 'house', 'site_village_house', x, -68, FACE.s, U); });
    put(S, 'cistern', 'site_cistern', 65, -67, FACE.s, U);
    put(S, 'seep', 'site_seep', 74, -68, FACE.w, { y: 16, kind: 'fixture' });
    return S;
  }

  /* ---- Spindle Fan (sloomspindle01; 1561,1140; 2,150 m, Cwb, a flat loess fan, 3 m/km; 300 people) ----
     The frontier outpost on the fan east of the Weavers' Cradle (Aina Bruk's spring 6 km west), base for the Loom: the road
     (the Cradle west, the Weave-Step east) with the waystation on it (the expedition base, civic, its Gaudi work), the cable
     crews' rope store, the salt shed and the granary; the leat below, the homesteads in a loose line along its downhill side,
     the fields below them behind a windbreak of introduced trees, the claims' dugouts at the edges. Rammed loess and flat mud
     roofs; drawn on site blocks (59u-59v), not YFMOD, which stays on its own page with the four frontier families. */
  function spindleFan() {
    var S = site('spindle_fan', { name: 'Spindle Fan', pin: { id: 'sloomspindle01', px: [1561, 1140] }, polity: 'Yuni Emirate', people: 300,
      ground: { elev: 2150, slope_m_per_km: 3, note: 'a flat loess fan (Cwb, 1.22 atm); the leat falls east, the fields lie south of it' },
      notes: ['the Cradle\'s farms (biomes/loom-chasms station 1) are the frontier row\'s village (core/hamlet ext/23) since 2026-12-21',
        'drawn on site blocks in banco and rammed loess, not the YFMOD kit: its basalt, rammed, turf and felt families stay on the frontier page until the all-builds rebuild (Travis, 2026-12-10)'] });
    way(S, 'road', 'road', 6, [[-260, -60], [260, -60]]);
    way(S, 'lane', 'lane', 4, [[0, -60], [0, -5]]);
    way(S, 'leat-track', 'track', 4, [[-230, -5], [230, -5]]);
    S.leat = { pts: [[-230, 0], [230, 0]], falls: 'east' };
    [-210, -170, -130, -90, -50, -10, 30, 70, 110, 150, 190].forEach(function (x) { put(S, 'leat', 'site_leat', x, 0, FACE.s, { kind: 'ground' }); });
    put(S, 'waystation', 'site_waystation', 0, -80, FACE.s);
    put(S, 'rope-store', 'site_rope_store', -40, -78, FACE.s);
    put(S, 'salt-shed', 'site_salt_shed', 32, -78, FACE.s);
    put(S, 'granary', 'site_granary', 62, -79, FACE.s);
    [[-150, 19], [-105, 22], [-60, 17], [-15, 21], [30, 18], [75, 23], [120, 20]].forEach(function (h) { put(S, 'homestead', 'site_homestead', h[0], h[1], FACE.n); });
    [-136, -102, -68, -34, 0, 34, 68, 102, 136].forEach(function (x) { put(S, 'field', 'site_field', x, 50, FACE.s, { kind: 'field' }); });
    [-140, -100, -60, -20, 20, 60, 100, 140].forEach(function (x) { put(S, 'windbreak', 'site_hedge', x, 66, FACE.s, { kind: 'fixture' }); });
    [[-190, 20], [-208, 36], [190, 22], [210, 38]].forEach(function (d) { put(S, 'claim', 'site_dugout', d[0], d[1], FACE.n); });
    return S;
  }


  /* ---- Darling (sc3dsw9tjl; 1582,1341; 2,026 m on a flat basalt bench of the Slabfields; 700 people) ----
     Walled against the basin's outlaws (Q8): a dry-stone basalt wall with a gate north and south on the Ranger HQ to Ostrukh
     road; the serai yard inside the south gate with a range either side; the square in the middle with the frontier hall and
     the waypost (the frontier waystation) on it; the granary, the cistern and the factor's big house to the north; the
     homesteads in basalt under sod along the walls inside; the claims and pens outside; the spring's leat coming in from the
     east. */
  function darling() {
    var S = site('darling', { name: 'Darling', pin: { id: 'sc3dsw9tjl', px: [1582, 1341] }, polity: 'Yuni Emirate', people: 700,
      ground: { elev: 2026, slope_m_per_km: 4, note: 'a flat basalt bench of the Slabfields; the Siphon-Breach maar springs 15 km SE' },
      notes: ['dry-stone basalt under sod is drawn in the Yuni engine\'s rock family: the frontier page\'s basalt family stays on that page until the all-builds rebuild',
        'the leat runs on from the spring off the drawn ground and under the east wall to the cistern'] });
    var D = { group: 'darling' };
    way(S, 'road', 'road', 6, [[0, -170], [0, 170]]);
    enclosure(S, { group: 'darling', cx: 0, cz: 0, hw: 70, hd: 60, wall: 'site_dry_wall', corner: 'site_dry_corner', features: [
      { side: 'n', at: 0, key: 'site_basalt_gate', role: 'gate' }, { side: 's', at: 0, key: 'site_basalt_gate', role: 'gate' }] });
    S.yards.push({ group: 'serai-yard', x0: -20, x1: 20, z0: 30, z1: 54, kind: 'open', serai: true });
    S.yards.push({ group: 'square', x0: -18, x1: 18, z0: -12, z1: 12, kind: 'open', square: true });
    put(S, 'serai', 'site_serai_range', -32, 42, FACE.e, D); put(S, 'serai', 'site_serai_range', 32, 42, FACE.w, D);
    put(S, 'hall', 'site_frontier_hall', -32, 0, FACE.e, D);
    put(S, 'waypost', 'site_waystation', 34, 0, FACE.w, D);
    put(S, 'granary', 'site_granary', -40, -38, FACE.s, D);
    put(S, 'factor', 'site_factor_house', 40, -38, FACE.s, D);
    put(S, 'cistern', 'site_cistern', -12, -40, FACE.s, D);
    [-36, -16, 4, 24].forEach(function (z) { put(S, 'homestead', 'site_stone_homestead', -56, z, FACE.e, D); put(S, 'homestead', 'site_stone_homestead', 56, z, FACE.w, D); });
    [92, 132].forEach(function (x) { put(S, 'leat', 'site_leat', x, -40, FACE.s, { kind: 'ground' }); });
    [[-100, -30], [-110, 10], [100, 30], [112, -6]].forEach(function (d) { put(S, 'claim', 'site_dugout', d[0], d[1], d[0] < 0 ? FACE.w : FACE.e); });
    [[-30, 90], [30, 90], [-30, -95], [30, -95]].forEach(function (q) { put(S, 'pen', 'prop_animal_pen', q[0], q[1], q[0] < 0 ? FACE.e : FACE.w); });
    return S;
  }

  /* ---- Ostrukh-on-Water (sostrukhyuni01; 1516,1471; 1,988 m on Lake Ostrukh; 300 people) ----
     Field terraces and their qanat stepping down to the shore (2, 4, 6 m; x along the shore, z toward the lake); the priory of
     the Order (HM-07) on the top terrace, the agronomist's big house on the middle; on the shore flat the granary and the
     older Yuni houses along the quay on the polynya; the staging yard for the Siphon Pits' trains west on the road with its
     serai range; the ghaunt-ox byres and the breaking yard east; the Geomancer factor's yard by the quay. */
  function ostrukh() {
    var S = site('ostrukh', { name: 'Ostrukh-on-Water', pin: { id: 'sostrukhyuni01', px: [1516, 1471] }, polity: 'Yuni Emirate', people: 300,
      ground: { elev: 1988, slope_m_per_km: 3, note: 'flat at the pin; the terraces are cut into the loess rise north-west of the shore' },
      notes: ['the priory is a site block here; its full plan is the chapters page\'s (kits/yuni --chapters, HM-07)', 'the geothermal polynya keeps the quay open in winter (the water is drawn plain)'] });
    way(S, 'road', 'road', 6, [[-185, -200], [-185, 34], [100, 34]]);
    [-150, -90, -30, 30, 90, 150].forEach(function (x) { put(S, 'lake', 'site_water', x, 66, FACE.s, { kind: 'ground', walk: false }); });
    [-40, 0, 40].forEach(function (x) { put(S, 'quay', 'site_quay', x, 42, FACE.s, { kind: 'fixture' }); });
    /* the terraces: level n (2n m) two rows of fill deep, from z -2 north */
    [1, 2, 3].forEach(function (n) { [-80, -40, 0, 40, 80].forEach(function (x) { [-2 - 24 * (n - 1) - 6, -2 - 24 * (n - 1) - 18].forEach(function (z) {
      put(S, 'terrace', 'site_terrace_fill', x, z, FACE.s, { kind: 'ground', v: n - 1 }); }); }); });
    S.terraces = [{ y: 2, z0: -26, z1: -2 }, { y: 4, z0: -50, z1: -26 }, { y: 6, z0: -74, z1: -50 }];
    [[-68, 2], [-34, 2], [0, 2], [34, 2], [68, 2], [-68, 4], [-34, 4], [0, 4], [34, 4], [-68, 6], [-34, 6], [34, 6], [68, 6]].forEach(function (f, i) {
      put(S, 'field', 'site_field', f[0], -14 - 24 * (f[1] / 2 - 1), FACE.s, { kind: 'field', y: f[1], v: i % 2 }); });
    put(S, 'priory', 'site_priory', 0, -62, FACE.s, { y: 6 });
    put(S, 'agronomist', 'site_factor_house', 68, -38, FACE.s, { y: 4 });
    [-40, 0, 40].forEach(function (x) { put(S, 'qanat', 'site_qanat', x, -84, FACE.s, { kind: 'fixture' }); });
    /* the shore */
    put(S, 'granary', 'site_granary', 0, 22, FACE.s);
    [-55, -30, 30, 55].forEach(function (x) { put(S, 'house', 'site_village_house', x, 24, FACE.s); });
    [[-130, -20], [-130, -50], [130, -20], [130, -50]].forEach(function (h) { put(S, 'homestead', 'site_homestead', h[0], h[1], FACE.s); });
    S.yards.push({ group: 'staging-yard', x0: -210, x1: -160, z0: -40, z1: 20, kind: 'open', staging: true });
    put(S, 'serai', 'site_serai_range', -150, -30, FACE.w);
    put(S, 'byre', 'site_byre', 155, 10, FACE.w); put(S, 'byre', 'site_byre', 155, -12, FACE.w);
    S.yards.push({ group: 'breaking-yard', x0: 170, x1: 210, z0: -25, z1: 20, kind: 'open' });
    put(S, 'pen', 'prop_animal_pen', 180, 32, FACE.n); put(S, 'pen', 'prop_animal_pen', 196, 32, FACE.n);
    put(S, 'factor-drums', 'site_drum_store', 85, 26, FACE.s); put(S, 'factor', 'site_survey_house', 108, 22, FACE.s);
    return S;
  }

  /* ---- Sista Riba (sr72acbono; 1311,982; 1,048 m, Csa; 600 people) ----
     Yuni landholders with a Tabisti tenant quarter (Q3). One river road (x along the valley, the Waita Riba south of it
     flowing east) with courtyard lots both sides; the Order's small chapter house mid-road; the lane over the bridge to the
     south bank; the mill on its leat at the west (upstream) end; the granary and the threshing floor at the downstream end;
     the Tabisti quarter east; orchards and vines on the valley side north. */
  function sistaRiba() {
    var S = site('sista_riba', { name: 'Sista Riba', pin: { id: 'sr72acbono', px: [1311, 982] }, polity: 'Yuni Emirate', people: 600,
      ground: { elev: 1048, slope_m_per_km: 20, note: 'drawn flat; on the map the valley side rises north of the road' },
      notes: ['the Tabisti tenants\' houses are drawn in the Tabisti manner on the Yuni engine (kits/eastern-abyssal is on Locus\'s frame)'] });
    way(S, 'road', 'road', 6, [[-240, 20], [240, 20]]);
    way(S, 'lane-bridge', 'lane', 5, [[0, 20], [0, 84]]);
    way(S, 'south-bank', 'track', 4, [[-120, 84], [120, 84]]);
    S.river = { z: 60, flows: 'east' };
    for (var x = -200; x <= 200; x += 40) put(S, 'river', 'site_river', x, 60, FACE.s, { kind: 'ground', walk: false });
    put(S, 'bridge', 'site_bridge', 0, 60, FACE.s, { kind: 'ground', walk: false });
    [-150, -120, -90, -60, -30, 30, 60, 90, 120].forEach(function (x) { put(S, 'courtyard', 'site_courtyard_house', x, 4, FACE.s); });
    [-120, -80, -40, 40, 80].forEach(function (x) { put(S, 'courtyard', 'site_courtyard_house', x, 36, FACE.n); });
    put(S, 'chapter', 'site_chapter_house', 0, 6, FACE.s);
    [150, 165, 180].forEach(function (x) { put(S, 'tabisti', 'site_tabisti_house', x, 9, FACE.s); });
    [120, 135, 150, 165].forEach(function (x) { put(S, 'tabisti', 'site_tabisti_house', x, 32, FACE.n); });
    put(S, 'granary', 'site_granary', 215, 6, FACE.s); put(S, 'threshing', 'site_threshing_floor', 215, 36, FACE.s, { kind: 'fixture' });
    put(S, 'mill', 'site_mill', -205, 34, FACE.n); put(S, 'leat', 'site_leat', -200, 47, FACE.s, { kind: 'ground' });
    [-136, -102, -68, -34, 0, 34, 68, 102, 136].forEach(function (x, i) { put(S, 'orchard', 'site_field', x, -40, FACE.s, { kind: 'field', v: 2 + i % 2 }); });
    return S;
  }

  /* ---- Bissa (syuninrth1; 1268,994; -1,887 m on the Bruk Lona delta; 850 people) ----
     The Geomancers' patch (Q9: a Geomancer town, drawn here in their manner on the Yuni engine; its kits/locus pieces are
     Locus's): the highway along the north; the workers' lines in rows off one street down to the bank; the tank farm and the
     still on the bank; the oil field east (pumpjacks); the coal drift and its tip west; the fenced Geomancer compound (the
     survey office with its relief table, the workshop); the drum yard on the highway for the trucks; the Emirate's tax man. */
  function bissa() {
    var S = site('bissa', { name: 'Bissa', pin: { id: 'syuninrth1', px: [1268, 994] }, polity: 'Yuni Emirate', people: 850,
      ground: { elev: -1887, slope_m_per_km: 8, note: 'the Bruk Lona delta, flat' },
      notes: ['a Geomancer patch (PLAN-YUNI-SITES Q9): drawn on the Yuni engine in the Geomancers\' manner; kits/locus\'s houses and pumpjack are on Locus\'s frame'] });
    way(S, 'highway', 'road', 7, [[-240, -40], [240, -40]]);
    way(S, 'street', 'lane', 5, [[0, -40], [0, 76]]);
    way(S, 'bank', 'track', 4, [[-200, 76], [240, 76]]);
    for (var x = -180; x <= 220; x += 40) put(S, 'river', 'site_river', x, 90, FACE.s, { kind: 'ground', walk: false });
    [-10, 18, 46].forEach(function (z) { put(S, 'workers', 'site_workers_line', -10, z, FACE.e); put(S, 'workers', 'site_workers_line', 10, z, FACE.w); });
    put(S, 'tax-man', 'site_village_house', -32, -20, FACE.e);
    S.yards.push({ group: 'drum-yard', x0: 60, x1: 120, z0: -34, z1: -14, kind: 'open', drums: true });
    put(S, 'drum-store', 'site_drum_store', 75, -6, FACE.n); put(S, 'drum-store', 'site_drum_store', 100, -6, FACE.n);
    [40, 52, 64, 76].forEach(function (x) { put(S, 'tank', 'site_tank', x, 64, FACE.s, { kind: 'fixture' }); });
    put(S, 'still', 'site_still', 100, 60, FACE.n);
    [[150, 0], [190, 0], [230, 0], [150, 40], [190, 40], [230, 40]].forEach(function (q) { put(S, 'pumpjack', 'site_pumpjack', q[0], q[1], FACE.s, { kind: 'fixture' }); });
    put(S, 'coal-drift', 'site_coal_drift', -150, -5, FACE.s, { kind: 'fixture' }); put(S, 'tip', 'site_spoil_tip', -150, 18, FACE.s, { kind: 'fixture' });
    enclosure(S, { group: 'compound', cx: -90, cz: 30, hw: 22, hd: 18, wall: 'site_wall_low', features: [{ side: 'e', at: 30, key: 'site_compound_gate', role: 'gate' }] });
    put(S, 'survey-office', 'site_survey_house', -98, 22, FACE.e, { group: 'compound' });
    put(S, 'workshop', 'site_geo_workshop', -99, 39, FACE.e, { group: 'compound' });
    return S;
  }

  /* ---- Pit-Head 04 / Siphon Maar Works (sk9e4psl4b; 1687,1555; 400 people) ----
     One site in two parts (Q4): the camp and the rendering works on the maar floor (2,277 m), the windlass gantries on the
     Arete Way rim (4,269 m), drawn beside the floor (north of it) since the page has no 2 km wall. On the floor: the kettles,
     the Ropers' felt claims round them, the ingot store bounded by its racks, the fodder and food store, the waystation, the
     gantry foot with its hoist basket; on the rim the gantry head, two windlass houses and the bothy. */
  function pitHead() {
    var S = site('pit_head', { name: 'Pit-Head 04 (Siphon Maar Works)', pin: { id: 'sk9e4psl4b', px: [1687, 1555], other_px: [1678, 1542] }, polity: 'Yuni Emirate', people: 400,
      ground: { elev: 2277, slope_m_per_km: 69, note: 'the maar floor; the rim part stands at 4,269 m on the Arete Way' },
      notes: ['the rim part (group rim) is drawn north of the floor at the same height: on the map it is 2 km above'] });
    S.parts = { floor: { elev: 2277 }, rim: { elev: 4269 } };
    var Fl = { group: 'floor' }, R = { group: 'rim' };
    way(S, 'floor-track', 'track', 5, [[0, 64], [0, -56]]);
    [[-20, -4], [20, -4], [-20, 12]].forEach(function (k) { put(S, 'kettles', 'site_kettles', k[0], k[1], FACE.s, { group: 'floor', kind: 'fixture' }); });
    [1, 2, 3, 4, 5, 7, 8, 9, 10, 11].forEach(function (i) { var a = i * Math.PI / 6, x = Math.round(42 * Math.sin(a) * 10) / 10, z = Math.round(42 * Math.cos(a) * 10) / 10;
      put(S, 'claim', 'site_felt_claim', x, z, a + Math.PI, Fl); });
    put(S, 'ingots', 'site_ingot_store', 14, -62, FACE.s, Fl); put(S, 'fodder', 'site_fodder_store', -16, -62, FACE.s, Fl);
    put(S, 'waystation', 'site_waystation', 46, -68, FACE.s, Fl);
    put(S, 'gantry-foot', 'site_gantry_foot', 0, 70, FACE.n, { group: 'floor', kind: 'fixture' });
    put(S, 'gantry-head', 'site_gantry_head', 0, -140, FACE.s, { group: 'rim', kind: 'fixture' });
    put(S, 'windlass', 'site_windlass_house', -20, -155, FACE.s, R); put(S, 'windlass', 'site_windlass_house', 20, -155, FACE.s, R);
    put(S, 'bothy', 'site_bothy', 0, -168, FACE.s, R);
    return S;
  }

  /* ---- the S2 and S3 rules: ground, ways ---- */
  function covers(p, x, z) {   /* does the piece's footprint cover (x, z) (its edge included), and where in its frame */
    var c = Math.cos(p.ry), s = Math.sin(p.ry), dx = x - p.x, dz = z - p.z, lx = dx * c - dz * s, lz = dx * s + dz * c;
    return Math.abs(lx) <= p.w / 2 + 0.01 && Math.abs(lz) <= p.d / 2 + 0.01 ? [lx, lz] : null;
  }
  /* the height a foot stands at: the top of the ground pieces under (x, z) (a ramp's slope along its x), else the base (0) */
  function support(S, x, z) {
    var y = 0;
    S.pieces.forEach(function (p) { if (p.kind !== 'ground' || p.walk === false) return; var l = covers(p, x, z); if (!l) return;
      var top = p.key === 'site_road_ramp' ? p.y + 2 * p.v + 2 * (l[0] + 20) / 40 : p.key === 'site_terrace_fill' ? p.y + 2 * (p.v + 1) :
        p.key === 'site_leat' || p.key === 'site_field' ? p.y : p.y + p.h;
      y = Math.max(y, top); });
    return y;
  }
  function onWay(S, x, z, not) {   /* on another way (within its half width), or inside a square or open yard */
    return S.ways.some(function (W) { if (W === not) return false;
      for (var i = 1; i < W.pts.length; i++) { var a = W.pts[i - 1], b = W.pts[i], ex = b[0] - a[0], ez = b[1] - a[1], L2 = ex * ex + ez * ez,
        t = L2 ? Math.max(0, Math.min(1, ((x - a[0]) * ex + (z - a[1]) * ez) / L2)) : 0;
        if (Math.hypot(a[0] + ex * t - x, a[1] + ez * t - z) <= W.w / 2 + 0.5) return true; }
      return false; }) || S.yards.some(function (Y) { return Y.kind === 'open' && x >= Y.x0 - 0.5 && x <= Y.x1 + 0.5 && z >= Y.z0 - 0.5 && z <= Y.z1 + 0.5; });
  }
  function wayStrips(W) {   /* each segment of a way as a rectangle a piece's footprint may not cross */
    var out = [];
    for (var i = 1; i < W.pts.length; i++) { var a = W.pts[i - 1], b = W.pts[i], L = Math.hypot(b[0] - a[0], b[1] - a[1]); if (L < 0.01) continue;
      out.push({ x: (a[0] + b[0]) / 2, z: (a[1] + b[1]) / 2, w: W.w, d: L, ry: Math.atan2(b[0] - a[0], b[1] - a[1]), y: Math.min(a[2], b[2]), y1: Math.max(a[2], b[2]) }); }
    return out;
  }
  var STANDS = { building: 1, fixture: 1, well: 1, spring: 1 };
  function checkWays(S, bad) {
    /* nothing stands on a road, a lane or a track (a gate stands across its road by design) */
    S.ways.forEach(function (W) { wayStrips(W).forEach(function (r) {
      S.pieces.forEach(function (p) { if (!STANDS[p.kind] || p.role === 'gate') return; if (p.y + p.h < r.y - 0.5 || p.y > r.y1 + 0.5) return;
        if (overlap(p, r)) bad.push(p.id + ' stands on ' + W.id); }); }); });
    /* every lane's two ends on another way */
    S.ways.filter(function (W) { return W.kind === 'lane'; }).forEach(function (W) { [W.pts[0], W.pts[W.pts.length - 1]].forEach(function (q) {
      if (!onWay(S, q[0], q[1], W)) bad.push(W.id + ' ends at ' + q[0] + ',' + q[1] + ' on no way'); }); });
    /* every way at grade: no stretch steeper than 1 in 12, and its height the ground's under it (every 2 m) */
    S.ways.forEach(function (W) { for (var i = 1; i < W.pts.length; i++) { var a = W.pts[i - 1], b = W.pts[i], L = Math.hypot(b[0] - a[0], b[1] - a[1]);
      if (L > 0.01 && Math.abs(b[2] - a[2]) / L > 1 / 12 + 1e-9) bad.push(W.id + ' climbs ' + (100 * Math.abs(b[2] - a[2]) / L).toFixed(1) + '% at ' + a[0] + ',' + a[1]);
      for (var t = 0; t <= L + 1e-6; t += 2) { var k = L ? t / L : 0, x = a[0] + (b[0] - a[0]) * k, z = a[1] + (b[1] - a[1]) * k, y = a[2] + (b[2] - a[2]) * k, g = support(S, x, z);
        if (Math.abs(g - y) > 0.35) { bad.push(W.id + ' off grade at ' + x.toFixed(0) + ',' + z.toFixed(0) + ' (' + y.toFixed(1) + ' over ground ' + g.toFixed(1) + ')'); break; } } } });
  }
  /* each building's stance: the ground under its corners and middle is the height it stands at */
  function checkStance(S, bad) {
    S.pieces.forEach(function (p) { if (!STANDS[p.kind] && p.role !== 'gate') return;
      var q = corners(p, -0.3).concat([[p.x, p.z]]), off = q.filter(function (c) { return Math.abs(support(S, c[0], c[1]) - p.y) > 0.3; });
      if (off.length) bad.push(p.id + ' stands at ' + p.y + ' but the ground under it is at ' + support(S, off[0][0], off[0][1]).toFixed(1)); });
  }
  function near(S, list, x, z) { return Math.min.apply(null, list.map(function (p) { return Math.hypot(p.x - x, p.z - z); })); }

  /* ---- the rules ---- */
  function corners(p, pad) {   /* the piece's footprint as four world corners, its front along (sin ry, cos ry) */
    var c = Math.cos(p.ry), s = Math.sin(p.ry), hw = p.w / 2 + (pad || 0), hd = p.d / 2 + (pad || 0);
    return [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd]].map(function (q) { return [p.x + q[0] * c + q[1] * s, p.z - q[0] * s + q[1] * c]; });
  }
  function overlap(a, b) {   /* separating axes on two oriented rectangles; touching is not overlap */
    var A = corners(a), B = corners(b), axes = [];
    [A, B].forEach(function (P) { for (var i = 0; i < 2; i++) { var e = [P[i + 1][0] - P[i][0], P[i + 1][1] - P[i][1]], L = Math.hypot(e[0], e[1]); axes.push([-e[1] / L, e[0] / L]); } });
    return axes.every(function (n) {
      var pa = A.map(function (q) { return q[0] * n[0] + q[1] * n[1]; }), pb = B.map(function (q) { return q[0] * n[0] + q[1] * n[1]; });
      return Math.min.apply(null, pa) < Math.max.apply(null, pb) - 0.05 && Math.min.apply(null, pb) < Math.max.apply(null, pa) - 0.05;
    });
  }
  function inside(p, Y) { return corners(p).every(function (q) { return q[0] > Y.x0 && q[0] < Y.x1 && q[1] > Y.z0 && q[1] < Y.z1; }); }
  function bbox(list) { var b = { x0: 1e9, x1: -1e9, z0: 1e9, z1: -1e9 };
    list.forEach(function (p) { corners(p).forEach(function (q) { b.x0 = Math.min(b.x0, q[0]); b.x1 = Math.max(b.x1, q[0]); b.z0 = Math.min(b.z0, q[1]); b.z1 = Math.max(b.z1, q[1]); }); }); return b; }
  /* a tower's line along dir, at its own top: blocked by any piece taller than the tower whose footprint the line crosses */
  function lineBlocked(S, t, dir, reach) {
    for (var i = 0; i < S.pieces.length; i++) {
      var p = S.pieces[i]; if (p === t || p.y + p.h <= t.y + t.h) continue;
      for (var s = t.w / 2 + 0.5; s <= reach; s += 1) { var x = t.x + dir[0] * s, z = t.z + dir[1] * s;
        if (overlap({ x: x, z: z, w: 0.2, d: 0.2, ry: 0 }, p)) return p.id; }
    }
    return null;
  }
  function check(S) {
    var bad = [], P = S.pieces;
    P.forEach(function (p) { if (!DIMS[p.key]) bad.push(p.id + ': no dims'); });
    for (var i = 0; i < P.length; i++) for (var j = i + 1; j < P.length; j++) {
      var a = P[i], b = P[j];
      if (a.kind === 'wall' && b.kind === 'wall') continue;      /* wall pieces meet each other */
      if (a.kind === 'ground' && b.kind === 'ground' && (a.walk === false || b.walk === false)) continue;   /* a bridge over its river */
      if (Math.abs(a.y - b.y) > 0.5 && (a.y > 0 || b.y > 0)) continue;   /* a gun on a tower's roof */
      if (overlap(a, b)) bad.push('overlap ' + a.id + ' x ' + b.id);
    }
    /* each enclosure: its own buildings inside its wall's inner face, nothing else inside */
    S.yards.filter(function (Y) { return Y.kind === 'inside'; }).forEach(function (Y) {
      var inner = { x0: Y.x0 + 2, x1: Y.x1 - 2, z0: Y.z0 + 2, z1: Y.z1 - 2 };
      P.forEach(function (p) { if (p.kind === 'wall' || p.y > 0) return;
        var mine = S.id === 'ranger_hq' ? (p.x > Y.x0 && p.x < Y.x1 && p.z > Y.z0 && p.z < Y.z1) : p.group === Y.group;
        if (mine && !inside(p, inner)) bad.push(p.id + ' crosses the ' + Y.group + ' wall');
        if (!mine && !(S.id === 'ranger_hq') && corners(p).some(function (q) { return q[0] > Y.x0 && q[0] < Y.x1 && q[1] > Y.z0 && q[1] < Y.z1; })) bad.push(p.id + ' stands inside the ' + Y.group + ' compound'); });
    });
    /* open yards stay open */
    S.yards.filter(function (Y) { return Y.kind === 'open'; }).forEach(function (Y) {
      P.forEach(function (p) { if (p.kind === 'wall' || p.kind === 'ground' || p.kind === 'field' || Math.abs(p.y - (Y.y || 0)) > 0.5) return;   /* the ground under a yard on a bench */
        if (corners(p).some(function (q) { return q[0] > Y.x0 && q[0] < Y.x1 && q[1] > Y.z0 && q[1] < Y.z1; })) bad.push(p.id + ' stands on the ' + Y.group); }); });
    if (S.id === 'ranger_hq') {
      var gates = P.filter(function (p) { return p.role === 'gate'; });
      if (gates.length !== 1 || Math.abs(gates[0].ry - FACE.w) > 1e-6) bad.push('the fort wants one gate, facing west to the road');
      var tw = P.filter(function (p) { return p.key === 'site_watch_tower'; });
      if (!tw.some(function (t) { return t.x > 60 && Math.abs(t.z) < 10; }) || !tw.some(function (t) { return t.z > 48 && Math.abs(t.x) < 10; })) bad.push('a tower on the east wall and one on the south wall');
      (S.sightlines ? tw : []).forEach(function (t) { S.sightlines.dirs.forEach(function (dv) { var b = lineBlocked(S, t, dv, S.sightlines.reach);
        if (b) bad.push(t.id + ' looks ' + (dv[0] ? 'east' : 'south') + ' into ' + b); }); });
      var Y = S.yards.filter(function (y) { return y.group === 'caravan-yard'; })[0], fort = S.yards.filter(function (y) { return y.group === 'fort'; })[0];
      if (!Y || Y.x1 > fort.x0) bad.push('the caravan yard lies outside the wall');
      if (!P.some(function (p) { return p.role === 'bounty-board' && p.x < fort.x0 && Math.abs(p.z) < 16; })) bad.push('the bounty board stands at the gate');
    }
    if (S.id === 'lasso') {
      var gb = bbox(P.filter(function (p) { return p.group === 'guild'; })), mb = bbox(P.filter(function (p) { return p.group === 'geomancers'; }));
      var gap = Math.max(mb.x0 - gb.x1, gb.x0 - mb.x1, mb.z0 - gb.z1, gb.z0 - mb.z1), width = Math.max(gb.x1 - gb.x0, gb.z1 - gb.z0, mb.x1 - mb.x0, mb.z1 - mb.z0);
      if (!(gap > width)) bad.push('the two compounds stand ' + gap.toFixed(1) + ' m apart, not more than their width ' + width.toFixed(1));
      var wells = P.filter(function (p) { return p.kind === 'well'; });
      if (wells.length !== 1 || !S.well || S.well.keepers.length !== 2 || wells[0].group) bad.push('one well, shared by both keepers, owned by neither');
      else { var w = wells[0], dg = Math.hypot(w.x - (gb.x0 + gb.x1) / 2, w.z - (gb.z0 + gb.z1) / 2), dm = Math.hypot(w.x - (mb.x0 + mb.x1) / 2, w.z - (mb.z0 + mb.z1) / 2);
        if (Math.abs(dg - dm) > 0.25 * Math.max(dg, dm)) bad.push('the well lies between the compounds (' + dg.toFixed(0) + ' m and ' + dm.toFixed(0) + ' m)'); }
      ['guild', 'geomancers'].forEach(function (g) { if (P.filter(function (p) { return p.group === g && p.role === 'gate'; }).length !== 1) bad.push('the ' + g + ' compound has one gate'); });
    }
    if (S.ways && S.ways.length) { checkWays(S, bad); checkStance(S, bad); }
    if (S.id === 'upsprings') {
      var Y = S.yards.filter(function (y) { return y.muster; })[0], sp = P.filter(function (p) { return p.kind === 'spring'; })[0];
      if (!Y || !sp) bad.push('a muster yard and a spring head');
      else { var d = Math.hypot((Y.x0 + Y.x1) / 2 - sp.x, (Y.z0 + Y.z1) / 2 - sp.z);
        if (d > 200) bad.push('the spring lies ' + d.toFixed(0) + ' m from the muster yard (200 at most)');
        if (!S.ways.some(function (W) { return W.kind === 'road' && wayStrips(W).some(function (r) { return overlap(r, { x: (Y.x0 + Y.x1) / 2, z: (Y.z0 + Y.z1) / 2, w: Y.x1 - Y.x0, d: Y.z1 - Y.z0, ry: 0 }); }); }))
          bad.push('the muster yard lies on the road'); }
      if (P.filter(function (p) { return p.key === 'site_well_house'; }).length !== 1) bad.push('one well-house, the Order\'s');
      if (!P.some(function (p) { return p.key === 'site_gun_post' && Y && Math.hypot(p.x - (Y.x0 + Y.x1) / 2, p.z - (Y.z0 + Y.z1) / 2) < 60; })) bad.push('a gate gun at the muster yard');
    }
    if (S.id === 'downback') {
      var gates = P.filter(function (p) { return p.role === 'gate'; }), R = S.ways.filter(function (W) { return W.kind === 'road'; })[0];
      if (gates.length !== 2 || !R) bad.push('a toll gate at each end of the highway');
      else [R.pts[0], R.pts[R.pts.length - 1]].forEach(function (e) { var g = gates.filter(function (p) { return Math.hypot(p.x - e[0], p.z - e[1]) < 70 && Math.abs(p.y - e[2]) < 0.5; });
        if (g.length !== 1) bad.push('no toll gate near the highway\'s end at ' + e[0] + ',' + e[1]); });
      (S.benches || []).forEach(function (b) { if (!P.some(function (p) { return STANDS[p.kind] && p.kind === 'building' && Math.abs(p.y - b.y) < 0.3 && p.z > b.z0 && p.z < b.z1; })) bad.push('nothing built on the ' + b.id + ' bench'); });
    }
    function front(p) { return [p.x + Math.sin(p.ry) * p.d / 2, p.z + Math.cos(p.ry) * p.d / 2]; }
    function distLine(W, x, z) { var m = 1e9; for (var i = 1; i < W.pts.length; i++) { var a = W.pts[i - 1], b = W.pts[i], ex = b[0] - a[0], ez = b[1] - a[1], L2 = ex * ex + ez * ez,
      t = L2 ? Math.max(0, Math.min(1, ((x - a[0]) * ex + (z - a[1]) * ez) / L2)) : 0; m = Math.min(m, Math.hypot(a[0] + ex * t - x, a[1] + ez * t - z)); } return m; }
    function wayOf(kind, id) { return S.ways.filter(function (W) { return W.kind === kind && (!id || W.id === S.id + '.' + id); })[0]; }
    if (S.id === 'darling') {
      var road = wayOf('road'), gs = P.filter(function (p) { return p.role === 'gate'; }), wallY = S.yards.filter(function (y) { return y.kind === 'inside'; })[0];
      if (gs.length !== 2 || gs.some(function (g) { return distLine(road, g.x, g.z) > 1.5; })) bad.push('two gates in the wall, both on the road');
      var sy = S.yards.filter(function (y) { return y.serai; })[0], sg = gs.filter(function (g) { return g.z > 0; })[0];
      if (!sy || !sg || sg.z - sy.z1 > 10 || sy.z0 < wallY.z0) bad.push('the serai yard lies inside the south gate');
      var sq = S.yards.filter(function (y) { return y.square; })[0], hall = P.filter(function (p) { return p.key === 'site_frontier_hall'; })[0];
      if (!hall || !sq || Math.max(sq.x0 - hall.x, hall.x - sq.x1, sq.z0 - hall.z, hall.z - sq.z1) > 25) bad.push('the frontier hall stands on the square');
      P.filter(function (p) { return p.key === 'site_dugout' || p.key === 'prop_animal_pen'; }).forEach(function (p) {
        if (p.x > wallY.x0 && p.x < wallY.x1 && p.z > wallY.z0 && p.z < wallY.z1) bad.push(p.id + ': claims and pens stand outside the wall'); });
      P.filter(function (p) { return p.key === 'site_stone_homestead'; }).forEach(function (p) { if (p.group !== 'darling') bad.push(p.id + ': the homesteads stand inside the wall'); });
    }
    if (S.id === 'ostrukh') {
      var fs = P.filter(function (p) { return p.key === 'site_field'; }), lv = {};
      fs.forEach(function (f) { lv[f.y] = 1; if (Math.abs(support(S, f.x, f.z) - f.y) > 0.3) bad.push(f.id + ' is not on its terrace');
        fs.forEach(function (g) { if (g.z > f.z + 1 && g.y > f.y) bad.push(g.id + ' is higher than ' + f.id + ' above it: the terraces step down to the shore'); }); });
      if (Object.keys(lv).length < 3) bad.push('three levels of terraces');
      var water = P.filter(function (p) { return p.key === 'site_water'; });
      P.filter(function (p) { return p.key === 'site_quay'; }).forEach(function (q) { var e = q.z + q.d / 2;
        if (!water.some(function (w) { return Math.abs(w.z - w.d / 2 - e) < 0.6 && q.x >= w.x - w.w / 2 - 20 && q.x <= w.x + w.w / 2 + 20; })) bad.push(q.id + ' does not meet the water'); });
      var pr = P.filter(function (p) { return p.key === 'site_priory'; })[0];
      if (!pr || pr.y !== Math.max.apply(null, S.terraces.map(function (t) { return t.y; }))) bad.push('the priory stands on the top terrace');
      var st = S.yards.filter(function (y) { return y.staging; })[0];
      if (!st || !(distLine(wayOf('road'), (st.x0 + st.x1) / 2, (st.z0 + st.z1) / 2) < Math.min(st.x1 - st.x0, st.z1 - st.z0) / 2)) bad.push('the staging yard lies on the road');
    }
    if (S.id === 'sista_riba') {
      var rd = wayOf('road'), cy = P.filter(function (p) { return p.key === 'site_courtyard_house'; }), tb = P.filter(function (p) { return p.key === 'site_tabisti_house'; });
      cy.concat(tb).forEach(function (p) { var f = front(p), dz = (rd.pts[0][1] - p.z); if (distLine(rd, f[0], f[1]) > 8 || Math.cos(p.ry) * Math.sign(dz) < 0.9) bad.push(p.id + ' does not front the road'); });
      var mill = P.filter(function (p) { return p.key === 'site_mill'; })[0], leat = P.filter(function (p) { return p.key === 'site_leat'; });
      if (!mill || !leat.some(function (l) { return Math.abs(l.z - mill.z) - (l.d + mill.d) / 2 < 12 && Math.abs(l.x - mill.x) < (l.w + mill.w) / 2; })) bad.push('the mill stands on its leat');
      var east = Math.max.apply(null, cy.concat(tb).map(function (p) { return p.x; }));
      P.filter(function (p) { return p.key === 'site_granary' || p.key === 'site_threshing_floor'; }).forEach(function (p) { if (p.x <= east) bad.push(p.id + ' is not at the downstream end'); });
      var xs = cy.map(function (p) { return p.x; }).sort(function (a, b) { return a - b; }), q3 = xs[Math.floor(xs.length * 0.75)];
      if (tb.length < 4 || tb.some(function (p) { return p.x <= q3; })) bad.push('the Tabisti quarter lies at the east end');
      var br = P.filter(function (p) { return p.key === 'site_bridge'; })[0];
      if (!br || br.z - br.d / 2 > S.river.z - 7 || br.z + br.d / 2 < S.river.z + 7) bad.push('a bridge spans the river');
    }
    if (S.id === 'bissa') {
      var homes = P.filter(function (p) { return /workers_line|village_house/.test(p.key); }), pj = P.filter(function (p) { return p.key === 'site_pumpjack'; });
      pj.forEach(function (j) { homes.forEach(function (h) { if (Math.hypot(j.x - h.x, j.z - h.z) < 30) bad.push(j.id + ' stands within 30 m of ' + h.id); }); });
      var rv = P.filter(function (p) { return p.key === 'site_river'; });
      P.filter(function (p) { return p.key === 'site_tank'; }).forEach(function (t) { if (!rv.some(function (r) { return Math.abs(r.x - t.x) < 24 && (r.z - r.d / 2) - (t.z + t.d / 2) < 25; })) bad.push(t.id + ' is not on the bank'); });
      var stt = wayOf('lane', 'street');
      P.filter(function (p) { return p.key === 'site_workers_line'; }).forEach(function (p) { var f = front(p); if (distLine(stt, f[0], f[1]) > 6) bad.push(p.id + ' does not front the street'); });
      if (P.filter(function (p) { return p.group === 'compound' && p.role === 'gate'; }).length !== 1) bad.push('the compound has one gate');
      var dy = S.yards.filter(function (y) { return y.drums; })[0];
      if (!dy || distLine(wayOf('road'), (dy.x0 + dy.x1) / 2, dy.z0) > 8) bad.push('the drum yard lies on the highway');
    }
    if (S.id === 'pit_head') {
      if (!P.some(function (p) { return p.key === 'site_gantry_foot' && p.group === 'floor'; }) || !P.some(function (p) { return p.key === 'site_gantry_head' && p.group === 'rim'; }))
        bad.push('a gantry foot on the floor and its head on the rim');
      if (P.filter(function (p) { return p.key === 'site_windlass_house' && p.group === 'rim'; }).length < 2) bad.push('the windlass houses on the rim');
      var kt = P.filter(function (p) { return p.key === 'site_kettles'; });
      P.filter(function (p) { return p.key === 'site_felt_claim'; }).forEach(function (c) { var d = Math.min.apply(null, kt.map(function (k) { return Math.hypot(k.x - c.x, k.z - c.z); }));
        if (d > 60) bad.push(c.id + ' is not round the kettles'); if (d < 14) bad.push(c.id + ' stands at the kettles\' fires'); });
      if (!P.some(function (p) { return p.key === 'site_ingot_store'; })) bad.push('the ingot store');
    }
    if (S.id === 'spindle_fan') {
      var lz = S.leat.pts[0][1], hs = P.filter(function (p) { return p.key === 'site_homestead'; }), ws = P.filter(function (p) { return p.key === 'site_waystation'; });
      hs.forEach(function (h) { var b = bbox([h]); if (!(b.z0 > lz) || b.z0 - lz > 35) bad.push(h.id + ' is not on the leat\'s downhill side, within 35 m'); });
      P.filter(function (p) { return p.key === 'site_field'; }).forEach(function (f) { var b = bbox([f]); if (!(b.z0 > lz) || b.z0 - lz > 80) bad.push(f.id + ' lies where the leat cannot water it'); });
      if (ws.length !== 1) bad.push('one waystation');
      else { var far = Math.max.apply(null, hs.map(function (h) { return Math.hypot(h.x - ws[0].x, h.z - ws[0].z); }));
        P.filter(function (p) { return p.key === 'site_dugout'; }).forEach(function (d) { if (Math.hypot(d.x - ws[0].x, d.z - ws[0].z) <= far) bad.push(d.id + ' is a claim in among the homesteads, not at the edge'); }); }
    }
    return bad;
  }

  var YSITES = { DIMS: DIMS, VARIANTS: VARIANTS, FACE: FACE, rangerHQ: rangerHQ, lasso: lasso, upsprings: upsprings, downback: downback, spindleFan: spindleFan,
    darling: darling, ostrukh: ostrukh, sistaRiba: sistaRiba, bissa: bissa, pitHead: pitHead, check: check, overlap: overlap, corners: corners, support: support, covers: covers,
    all: function () { return [rangerHQ(), lasso(), upsprings(), downback(), spindleFan(), darling(), ostrukh(), sistaRiba(), bissa(), pitHead()]; } };
  root.YSITES = YSITES;
  if (typeof module !== 'undefined' && module.exports) module.exports = YSITES;
})(typeof globalThis !== 'undefined' ? globalThis : this);
