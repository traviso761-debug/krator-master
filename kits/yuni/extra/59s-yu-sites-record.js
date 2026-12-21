/* ==================== kits/yuni extra 59s: the Yuni sites' plans as records (YSITES; plain data, [G data]) ====================
   openworld/PLAN-YUNI-SITES.md sections 4.1 and 4.2 (Travis, 2026-12-15: "build Ranger HQ and Lasso"). A site is a record: its
   pin, its people, and every placed piece as {id, key, v, x, z, ry, y, role, kind, w, d, h}, in site metres (x east, z south,
   the origin the site's anchor: the fort's parade, Lasso's well); a piece's front (+z of its frame) faces (sin ry, cos ry).
   Walls, towers and gates are pieces too ('wall' kind: they may meet each other). The builder (71-yu-sites-draw.js) draws the
   records and decides nothing; the checks are plain functions here, run by the node test and by the page's verify.
   No three.js, no DOM. Seeds from core/rand (KRAND.child of the piece's stable id), never from draw order.
     YSITES.rangerHQ()   the Stalker-watch fort (catch-bowl/PLAN-SITES.md 10; PLAN-SIM.md 4a)
     YSITES.lasso()      the Guild's and the Geomancers' compounds at the last water (catch-bowl/PLAN-SITES.md 6)
     YSITES.check(S)     the site's rules: [] when sound, else the broken ones                                          */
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
    trade_craft_shed: [13, 11, 6], poor_cone_cluster: [14, 12, 8], poor_egg_hut: [8, 9, 7.5]
  };
  var VARIANTS = { civic_bell_tower: 1, rich_tower_house: 2, yu_mod_middle: 6, yu_mod_poor: 6, mid_courtyard_house: 2, trade_smithy: 2,
    prop_hangar: 2, prop_animal_pen: 2, prop_market_tent: 2, trade_tavern: 2, mid_djenne_house: 3, mid_round_tower_house: 3,
    trade_craft_shed: 2, poor_cone_cluster: 3, poor_egg_hut: 3, site_watch_tower: 2, site_grove: 2 };
  var FACE = { n: Math.PI, s: 0, e: Math.PI / 2, w: -Math.PI / 2 };   /* the ry that turns a piece's front to a compass side */

  function site(id, o) { return { id: id, name: o.name, pin: o.pin, polity: o.polity, people: o.people, ground: o.ground, keepers: o.keepers || null,
    pieces: [], walls: [], yards: [], notes: o.notes || [] }; }
  function put(S, role, key, x, z, ry, o) {
    o = o || {}; var dm = DIMS[key]; if (!dm) throw new Error('YSITES: no dims for ' + key);
    var n = S.pieces.length, id = S.id + '.' + role + '.' + n;
    var nv = VARIANTS[key] || 1, v = o.v == null ? (KR ? KR.child(0x5951, id) >>> 0 : n * 7) % nv : o.v;
    var p = { id: id, key: key, v: v >>> 0, x: x, z: z, ry: ry || 0, y: o.y == null ? 0 : o.y, role: role, kind: o.kind || 'building',
      group: o.group || null, w: dm[0], d: dm[1], h: dm[2], seed: KR ? KR.child(0x5952, id) >>> 0 : n + 1 };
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
      P.forEach(function (p) { if (p.kind !== 'wall' && corners(p).some(function (q) { return q[0] > Y.x0 && q[0] < Y.x1 && q[1] > Y.z0 && q[1] < Y.z1; })) bad.push(p.id + ' stands on the ' + Y.group); }); });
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
    return bad;
  }

  var YSITES = { DIMS: DIMS, VARIANTS: VARIANTS, FACE: FACE, rangerHQ: rangerHQ, lasso: lasso, check: check, overlap: overlap, corners: corners,
    all: function () { return [rangerHQ(), lasso()]; } };
  root.YSITES = YSITES;
  if (typeof module !== 'undefined' && module.exports) module.exports = YSITES;
})(typeof globalThis !== 'undefined' ? globalThis : this);
