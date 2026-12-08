// ================================================================= FORBIDDEN CITY — the rooms (records)  [G data]
// The ground floor of every star and range as room records a furnisher can read (kits/interiors ROOM(): a polygon in
// world metres on the inner face of its walls, a floor height, a clear height, doors and windows on its walls, a kind, a
// culture, a wealth). Nothing here places a piece of furniture and nothing here draws: FC.rooms(plan) is a pure
// function of the plan, so a room's id, shape and seed are the same in the page, in node and in a Godot port.
//   a star     its chamber (a hexagon set in the star's valleys, at most 15 m to a corner, 26 m in a great hall: a throne room, not a
//              drill hall) and, in a hall or a bureau, a room in each of its six points; the floor between is the
//              ambulatory every door opens on
//   a range    a row of rooms along it, each with a door and two windows on the court's side; a range of cells is cut
//              finer (the candidates' cells of the Brush, the cells of the Withdrawn)
// Only the ground floor is laid out (KNOWN_ISSUES.md): the upper decks are counted by FC.sizing and are not rooms yet.
(function () {
  'use strict';
  var PI = Math.PI;
  function r3(v) { return Math.round(v * 1000) / 1000; }

  // what a function's rooms are: [the chamber, the rooms round it (in turn)]: kinds of kits/interiors IX.PROGRAMS, or the
  // precinct's own (FC.PROGRAMS below: fc_audience, fc_archive, fc_shrine, fc_office)
  FC.ROOM_KINDS = {
    audience: ['fc_audience', ['antechamber', 'fc_office', 'fc_archive']], oracle: ['fc_shrine', ['antechamber']], petition: ['fc_audience', ['fc_office', 'antechamber']],
    household: ['living', ['bedroom', 'antechamber', 'kitchen', 'bedroom', 'fc_office', 'store']], kitchens: ['kitchen', ['store', 'kitchen']],
    stores: ['store', ['store']], bondservants: ['dormitory', ['dormitory', 'kitchen']], laundry: ['workshop', ['store']],
    physic: ['fc_office', ['store', 'bedroom']], power: ['workshop', ['store']],
    examination: ['school', ['et_exam_cell', 'fc_office', 'fc_archive']], records: ['fc_archive', ['fc_office']], printing: ['workshop', ['store']],
    tube: ['fc_office', ['store']], censorate: ['fc_audience', ['fc_office', 'fc_archive', 'antechamber']], armoury: ['barracks', ['store']],
    gaol: ['barracks', ['store']], ancestors: ['fc_shrine', ['fc_shrine', 'antechamber', 'et_withdrawn_cell']], withdrawal: ['et_withdrawn_cell', ['et_withdrawn_cell']],
    carving: ['workshop', ['store']], veiled: ['fc_shrine', ['antechamber']], call: ['fc_shrine', ['fc_archive', 'antechamber', 'school']],
    relics: ['fc_archive', ['store']], quarantine: ['dormitory', ['bedroom']], lodge: ['barracks', ['store']], furrow: ['fc_audience', ['store']],
    lineage: ['fc_archive', ['fc_office']], regalia: ['store', ['antechamber']], abstinence: ['et_withdrawn_cell', ['fc_shrine']], tutors: ['school', ['fc_office']],
    names: ['fc_archive', ['fc_shrine']]
  };
  // a range's rooms by its use (a row repeats the list), and a bureau's (every bureau is offices over its archive)
  FC.RANGE_KINDS = {
    household: ['bedroom', 'living', 'bedroom', 'kitchen', 'dormitory', 'store'], office: ['fc_office', 'fc_office', 'fc_archive', 'antechamber'],
    archive: ['fc_archive', 'fc_archive', 'fc_office'], guard: ['barracks', 'barracks', 'store', 'dormitory'], shrine: ['fc_shrine', 'antechamber', 'et_withdrawn_cell'],
    works: ['workshop', 'workshop', 'store', 'kitchen'], store: ['store'], ceremony: ['antechamber', 'fc_audience']
  };
  FC.BUREAU_KINDS = ['fc_office', ['fc_office', 'fc_archive', 'fc_office', 'antechamber', 'fc_archive', 'store']];
  // the precinct's own rooms: programmes the furnisher has none of (an audience hall is not a dining hall, an archive's
  // shelves are the catalogue's `storage`, a shrine here is a wall of ancestors). Plain data in the shape of
  // kits/interiors IX.PROGRAMS, with `alias`: the catalogue's room names a piece may carry to stand in such a room
  // (IX.KIND_ALIAS). 57-fc-interiors.js adds them to this page's furnisher; kits/interiors itself is not changed
  var SURFACE = { anchor: 'surface', max: 2 }, SEATS = ['chair', 'bench', 'stool'];
  FC.PROGRAMS = {
    fc_audience: { alias: ['hall', 'court', 'audience', 'antechamber', 'office', 'gallery'],
      require: [{ need: 'the chair of the one who hears', types: ['chair'], n: 1 }, { need: 'petition stands', types: ['desk'], n: 2 }, { need: 'gallery benches', types: ['bench'], n: 4 }],
      optional: [{ types: ['shrine', 'altar'], max: 6 }, { types: ['lamp', 'brazier'], max: 6 }, { types: ['screen', 'monument'], max: 3 }, { types: ['storage', 'workstation'], max: 3 }, { types: ['bench'], max: 4 }, SURFACE],
      extra: 5 },
    fc_archive: { alias: ['archive', 'library', 'office', 'study'],
      require: [{ need: 'archive shelves', types: ['storage', 'shelf'], n: 3 }, { need: 'a reading desk', types: ['desk', 'table'], n: 1 }],
      optional: [{ types: ['storage', 'shelf'], max: 4 }, { types: ['desk', 'workstation', 'monument'], max: 2 }, { types: SEATS, max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
      extra: 5 },
    fc_shrine: { alias: ['shrine', 'sanctuary', 'hall', 'antechamber', 'gallery', 'court'],
      require: [{ need: 'ancestor niches', types: ['shrine', 'altar'], n: 2 }],
      optional: [{ types: ['shrine', 'altar'], max: 4 }, { types: ['lamp', 'brazier'], max: 3 }, { types: ['screen', 'monument'], max: 2 }, { types: ['bench'], max: 2 }, { types: ['storage'], max: 1 }, SURFACE],
      extra: 5 },
    fc_office: { alias: ['office', 'study', 'archive'],
      require: [{ need: 'a register desk', types: ['desk'], n: 1 }, { need: 'a seat', types: SEATS, n: 1 }],
      optional: [{ types: ['storage', 'shelf'], max: 3 }, { types: ['workstation', 'monument'], max: 2 }, { types: ['desk'], max: 2 }, { types: ['lamp', 'brazier'], max: 1 }, SURFACE],
      extra: 5 }
  };
  FC.ROOM = { chamber: 15, chamberHall: 26, wall: 0.8, door: 1.6, bay: 15, most: 8, cell: 6.5, mostCells: 14 };

  function wealthOf(plan, point, kind) {
    var pt = point == null ? null : plan.points[point], w = 0.5 + (pt ? 0.07 * pt.rank + (pt.side === 'heirs' ? 0.1 : 0) : 0.3);
    if (kind === 'hall' || kind === 'pavilion') w += 0.12;
    return r3(Math.max(0.2, Math.min(0.98, w)));
  }

  // A GREAT HALL'S CHAMBER: two rows of five columns along the hall's axis, and in an audience hall a dais toward the
  // Sanctum (the Heir sits with the Sanctum at their back, behind an onyx screen: withdrawn, as the caste is). Both are
  // the room's fixtures in the kits/interiors sense (the furnisher keeps off them); what stands on the dais is the
  // room's `dress`: catalogue pieces at fixed places, [{key, x, z, y, ry}], y above the room's floor.
  FC.HALL = { col: 1.2, rows: 0.42, along: [-0.7, -0.35, 0, 0.35, 0.7], dais: { w: 9, d: 6, h: 0.6, at: 0.42 } };
  function greatHall(R, st, rot, Rc, ap) {
    var H = FC.HALL, ax = Math.cos(rot), az = Math.sin(rot);
    // u: along the axis toward the Sanctum (the origin); v: across it
    if (ax * -st.cx + az * -st.cz < 0) { ax = -ax; az = -az; }
    var vx = -az, vz = ax, ry = Math.atan2(-ax, -az), fx = [];
    [-1, 1].forEach(function (sd) {
      H.along.forEach(function (f, i) {
        fx.push({ id: R.id + '.column.' + (sd < 0 ? 'a' : 'b') + i, kind: 'column', x: r3(st.cx + ax * f * ap + vx * sd * H.rows * Rc), z: r3(st.cz + az * f * ap + vz * sd * H.rows * Rc),
          ry: r3(ry), w: H.col, d: H.col, reach: false });
      });
    });
    if (R.kind === 'fc_audience') {
      var D = H.dais, cx = st.cx + ax * D.at * ap, cz = st.cz + az * D.at * ap;
      fx.push({ id: R.id + '.dais', kind: 'dais', x: r3(cx), z: r3(cz), ry: r3(ry), w: D.w, d: D.d, h: D.h, reach: false });
      var at = function (u, v, key) { return { key: key, x: r3(cx + ax * u + vx * v), z: r3(cz + az * u + vz * v), y: D.h, ry: r3(ry) }; };
      R.dress = [at(D.d / 2 - 0.7, 0, 'et_court_withdrawn_screen'), at(D.d / 2 - 0.7, -2.2, 'et_court_withdrawn_screen'), at(D.d / 2 - 0.7, 2.2, 'et_court_withdrawn_screen'),
        at(0.3, 0, 'et_court_censorate_chair'), at(-1.6, -3.6, 'eternian_court_alabaster_lamp'), at(-1.6, 3.6, 'eternian_court_alabaster_lamp'),
        at(1.6, -3.6, 'eternian_court_alabaster_lamp'), at(1.6, 3.6, 'eternian_court_alabaster_lamp')];
    }
    R.fixtures = fx;
  }

  FC.rooms = function (plan) {
    var out = [], K = FC.ROOM, seed = plan.seed;
    function push(bid, n, kind, poly, y, h, doors, windows, point, wealth, part, era) {
      out.push({ id: bid + '.room.' + n, building: bid, kind: kind, poly: poly.map(function (q) { return [r3(q[0]), r3(q[1])]; }), y: r3(y), h: r3(h),
        doors: doors, windows: windows, culture: 'eternian', wealth: wealth, level: 0, part: part, point: point == null ? null : point, era: era,
        seed: KRAND.hash(seed, 61, KRAND.child(seed, bid), n) });
    }
    plan.stars.forEach(function (st) {
      if (st.state === 'building') return;                     // a star still in its scaffold has no rooms yet
      var t = st.tiers[0], d0 = t.decks[0], y = d0.y + 0.05, h = Math.min(6, d0.h - 0.4);
      var kinds = st.kind === 'bureau' ? FC.BUREAU_KINDS : (FC.ROOM_KINDS[st.fn] || ['fc_office', ['store']]), wl = wealthOf(plan, st.point, st.kind);
      // the chamber: its corners toward the star's valleys, so its walls face the six points; a door in the two walls on
      // the star's own axis (the points at rot and rot + 180 degrees)
      var Rc = Math.min(st.kind === 'hall' ? K.chamberHall : K.chamber, t.r - K.wall), a0 = t.rot + PI / 6, poly = [], doors = [], n = 0;
      for (var i = 0; i < 6; i++) poly.push([st.cx + Rc * Math.cos(a0 + i * PI / 3), st.cz + Rc * Math.sin(a0 + i * PI / 3)]);
      var ap = Rc * Math.cos(PI / 6);
      [0, 3].forEach(function (k) { var a = t.rot + k * PI / 3; doors.push({ at: [r3(st.cx + ap * Math.cos(a)), r3(st.cz + ap * Math.sin(a))], w: Rc > 8 ? 2.2 : K.door, to: 'street', swing: 'out' }); });
      push(st.id, n++, kinds[0], poly, y, h, doors, [], st.point, wl, 'chamber', st.era);
      if (st.kind === 'hall' && Rc >= 18) greatHall(out[out.length - 1], st, t.rot, Rc, ap);
      if (st.kind !== 'hall' && st.kind !== 'bureau') return;
      // a room in each point: a rectangle behind the chord between two valleys, as deep as the point allows; its door on
      // the ambulatory, a window in each side wall that looks out of the point
      var u0 = t.r * Math.cos(PI / 6) + K.wall, span = t.R - u0, dep = Math.min(11, span * 0.46), u1 = u0 + dep, hw = (t.r / 2) * (t.R - u1) / (t.R - t.r * Math.cos(PI / 6)) - K.wall;
      if (dep < 4 || hw < 2.2) return;
      for (var k = 0; k < 6; k++) {
        var a = t.rot + k * PI / 3, c = Math.cos(a), s = Math.sin(a);
        var W = function (u, v) { return [st.cx + u * c - v * s, st.cz + u * s + v * c]; };
        var dr = W(u0, 0), w1 = W((u0 + u1) / 2, hw), w2 = W((u0 + u1) / 2, -hw);
        push(st.id, n++, kinds[1][k % kinds[1].length], [W(u0, -hw), W(u1, -hw), W(u1, hw), W(u0, hw)], y, Math.min(4.6, h),
          [{ at: [r3(dr[0]), r3(dr[1])], w: K.door, to: 'street', swing: 'in' }],
          [{ at: [r3(w1[0]), r3(w1[1])], w: 1.2, sill: 1.0, h: 1.5 }, { at: [r3(w2[0]), r3(w2[1])], w: 1.2, sill: 1.0, h: 1.5 }], st.point, r3(wl - 0.06), 'point', st.era);
      }
    });
    plan.ranges.forEach(function (r) {
      // the range's frame: along its back from rect[0] to rect[1], its depth toward the court (rect[3] - rect[0])
      var a = r.rect[0], b = r.rect[1], e = r.rect[3], L = Math.hypot(b[0] - a[0], b[1] - a[1]), ux = (b[0] - a[0]) / L, uz = (b[1] - a[1]) / L;
      var dp = Math.hypot(e[0] - a[0], e[1] - a[1]), nx = (e[0] - a[0]) / dp, nz = (e[1] - a[1]) / dp;
      var P = function (t, d) { return [a[0] + ux * t + nx * d, a[1] + uz * t + nz * d]; };
      var cells = /\.cells\./.test(r.id), bay = cells ? K.cell : K.bay, nr = Math.max(1, Math.min(cells ? K.mostCells : K.most, Math.round(L / bay))), wd = L / nr;
      var kinds = cells ? [r.point != null && plan.points[r.point].fn === 'examination' ? 'et_exam_cell' : 'et_withdrawn_cell'] : (r.fn === 'petition' ? ['fc_office', 'antechamber', 'fc_office', 'fc_archive'] : FC.RANGE_KINDS[r.use] || ['fc_office']);
      var h = Math.min(4.4, r.h / r.storeys - 0.4), wl = wealthOf(plan, r.point, 'range');
      for (var i = 0; i < nr; i++) {
        var t0 = i * wd + K.wall / 2, t1 = (i + 1) * wd - K.wall / 2, tm = (t0 + t1) / 2, d0 = K.wall, d1 = dp - K.wall;
        var dr = P(tm, d1), q1 = P(tm - (t1 - t0) * 0.3, d1), q2 = P(tm + (t1 - t0) * 0.3, d1), wins = [];
        if (t1 - t0 > 5.5) wins = [{ at: [r3(q1[0]), r3(q1[1])], w: 1.1, sill: 0.9, h: 1.4 }, { at: [r3(q2[0]), r3(q2[1])], w: 1.1, sill: 0.9, h: 1.4 }];
        push(r.id, i, kinds[i % kinds.length], [P(t0, d0), P(t1, d0), P(t1, d1), P(t0, d1)], r.y0 + 0.05, h,
          [{ at: [r3(dr[0]), r3(dr[1])], w: cells ? 1.0 : 1.3, to: 'street', swing: 'in' }], wins, r.point, r3(wl - (cells ? 0.15 : 0.05)), cells ? 'cell' : 'bay', r.era);
      }
    });
    return out;
  };

  // the rooms' own audit, on the records alone: ids unique, every room inside its building, every door and window on a
  // wall, every kind one the furnisher has a programme for (kits/interiors src/30-programs.js: the list below is read
  // against IX.PROGRAMS in the page), every building of the plan roomed (but a star in its scaffold)
  FC.ROOM_PROGRAMS = ['bedroom', 'kitchen', 'workshop', 'store', 'school', 'barracks', 'antechamber', 'living', 'dormitory', 'et_withdrawn_cell', 'et_exam_cell'].concat(Object.keys(FC.PROGRAMS));
  function segD(p, a, b) {
    var dx = b[0] - a[0], dz = b[1] - a[1], l2 = dx * dx + dz * dz, t = l2 ? Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / l2)) : 0;
    return Math.hypot(p[0] - a[0] - dx * t, p[1] - a[1] - dz * t);
  }
  FC.auditRooms = function (plan, rooms) {
    var fails = [], ids = {}, by = {}, kinds = {};
    function fail(m) { fails.push(m); }
    var star = {}, range = {};
    plan.stars.forEach(function (s) { star[s.id] = s; });
    plan.ranges.forEach(function (r) { range[r.id] = r; });
    rooms.forEach(function (R) {
      if (ids[R.id]) fail(R.id + ' is given twice');
      ids[R.id] = 1; by[R.building] = (by[R.building] || 0) + 1; kinds[R.kind] = (kinds[R.kind] || 0) + 1;
      if (FC.ROOM_PROGRAMS.indexOf(R.kind) < 0) fail(R.id + ' is a kind no programme furnishes (' + R.kind + ')');
      if (R.culture !== 'eternian') fail(R.id + ' is not the Eternians\'');
      if (!(R.h >= 2.6)) fail(R.id + ' is too low to furnish (' + R.h + ' m)');
      if (R.poly.length < 3 || !(SA.polyArea(R.poly) > 9)) fail(R.id + ' is under 9 m2');
      var st = star[R.building], rg = range[R.building], hull = st ? SA.outline(st, 0, false) : rg ? rg.rect : null;
      if (!hull) { fail(R.id + ' belongs to no building of the plan'); return; }
      R.poly.forEach(function (q) { if (!SA.inPoly(q[0], q[1], hull)) fail(R.id + ' has a corner outside ' + R.building); });
      var onWall = function (o, what) {
        var best = 1e9;
        for (var i = 0; i < R.poly.length; i++) best = Math.min(best, segD(o.at, R.poly[i], R.poly[(i + 1) % R.poly.length]));
        if (best > 0.05) fail(R.id + ' has a ' + what + ' ' + best.toFixed(2) + ' m off its walls');
      };
      if (!R.doors.length) fail(R.id + ' has no door');
      R.doors.forEach(function (d) { onWall(d, 'door'); });
      R.windows.forEach(function (w) { onWall(w, 'window'); });
      // a room's fixtures (a great hall's columns, its dais) stand inside it and clear of its doors; its dress on a dais
      (R.fixtures || []).forEach(function (f) {
        var hw = f.w / 2, hd = f.d / 2, c = Math.cos(f.ry), sn = Math.sin(f.ry);
        [[-1, -1], [1, -1], [1, 1], [-1, 1]].forEach(function (g) {
          if (!SA.inPoly(f.x + c * hw * g[0] + sn * hd * g[1], f.z - sn * hw * g[0] + c * hd * g[1], R.poly)) fail(f.id + ' stands outside its room');
        });
        R.doors.forEach(function (d) { if (Math.hypot(d.at[0] - f.x, d.at[1] - f.z) < Math.max(f.w, f.d) / 2 + 2) fail(f.id + ' stands in a doorway'); });
      });
      (R.dress || []).forEach(function (p) {
        var on = (R.fixtures || []).filter(function (f) { return f.kind === 'dais' && Math.hypot(p.x - f.x, p.z - f.z) < Math.hypot(f.w, f.d) / 2; });
        if (!on.length) fail(R.id + ' has ' + p.key + ' dressed off its dais');
      });
    });
    // no two rooms of one building overlap: a corner of one inside another
    var byB = {};
    rooms.forEach(function (R) { (byB[R.building] = byB[R.building] || []).push(R); });
    Object.keys(byB).forEach(function (b) {
      var L = byB[b];
      for (var i = 0; i < L.length; i++) for (var j = 0; j < L.length; j++) {
        if (i === j) continue;
        if (L[i].poly.some(function (q) { return SA.inPoly(q[0], q[1], L[j].poly); })) fail(L[i].id + ' overlaps ' + L[j].id);
      }
    });
    plan.stars.forEach(function (s) { if (s.state !== 'building' && !by[s.id]) fail(s.id + ' has no room'); });
    plan.ranges.forEach(function (r) { if (!by[r.id]) fail(r.id + ' has no room'); });
    var fxn = 0, drn = 0;
    rooms.forEach(function (R) { fxn += (R.fixtures || []).length; drn += (R.dress || []).length; });
    return { ok: !fails.length, fails: fails, rooms: rooms.length, buildings: Object.keys(by).length, kinds: kinds, fixtures: fxn, dress: drn };
  };
})();
