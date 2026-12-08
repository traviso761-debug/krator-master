// ================================================================= FORBIDDEN CITY — the rooms (records)  [G data]
// The ground floor of every star and range as room records a furnisher can read (kits/interiors ROOM(): a polygon in
// world metres on the inner face of its walls, a floor height, a clear height, doors and windows on its walls, a kind, a
// culture, a wealth). Nothing here places a piece of furniture and nothing here draws: FC.rooms(plan) is a pure
// function of the plan, so a room's id, shape and seed are the same in the page, in node and in a Godot port.
//   a star     on every deck of every tier: its chamber (a hexagon set in the star's valleys, at most 15 m to a corner,
//              26 m in a court's great hall, where it rises through the lowest tier), six aisles round it (the ring
//              between the chamber and the points), and a room in each point (two where the point is deep); a star too
//              small for point rooms is one star-shaped room. The rooms fill the tier: what is left between them is wall
//   a range    a room to each drawn bay, its door on the court; over them a gallery along the back wall and a room over
//              each room; a range of cells has two cells to a bay
// A wide aisle or point is a row of rooms across it (FC.ROOM.across); over every tier, and under every pitched range roof,
// a roof space is recorded (`roof`: nothing stands in it, no one walks it).
// Doors are given twice, once in each room they join (`to` the other room's id, `gap` the wall's depth between the two
// wall lines); a way out is `to: 'street'`. Stairs are fixtures (kits/interiors) in the two rooms they join, and each
// room's `links` names the rooms a walker reaches by a stair. FC.openings gives the doorways the shells must be cut for.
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
  FC.ROOM = { chamber: 15, chamberHall: 26, wall: 0.8, part: 0.4, slab: 0.4, door: 1.6, doorH: 2.4, across: 9, gallery: 1.8, deep: 16, least: 9, cell: 36,
    ladder: { w: 0.9, d: 0.9 }, stair: { w: 3.0, d: 4.6 }, rstair: { w: 1.0, d: 3.0, margin: 0.04, clear: -1 } };
  // a range's drawn bay by stratum (53-fc-parts.js draws its piers and panes on it; the rooms' walls stand on its piers)
  FC.RANGE_BAY = { e0: 7.0, e1: 8.0, e2: 6.5, e3: 5.5, e4: 6.0 };
  // a range's roof by stratum: its rise per metre of depth (the roof space under it is a record too)
  FC.RANGE_PITCH = { e0: 0.50, e1: 0.28, e2: 0.42, e3: 0.52, e4: 0.07 };
  FC.rangeBays = function (r) { var n = Math.max(1, Math.floor(r.len / FC.RANGE_BAY[r.era])); return { n: n, w: r.len / n }; };

  function wealthOf(plan, point, kind) {
    var pt = point == null ? null : plan.points[point], w = 0.5 + (pt ? 0.07 * pt.rank + (pt.side === 'heirs' ? 0.1 : 0) : 0.3);
    if (kind === 'hall' || kind === 'pavilion') w += 0.12;
    return r3(Math.max(0.2, Math.min(0.98, w)));
  }
  function label(kind) { return kind.replace(/^(et|fc)_/, '').replace(/_/g, ' '); }
  function area(P) { return Math.abs(SA.polyArea(P)); }
  // a polygon moved in by d: each edge moved toward the inside, neighbours met (a star's outline, its points kept)
  function inset(P, d) {
    var n = P.length, sg = 0, i, L = [];
    for (i = 0; i < n; i++) sg += (P[(i + 1) % n][0] - P[i][0]) * (P[(i + 1) % n][1] + P[i][1]);
    var s = sg > 0 ? -1 : 1;                                    // the side the inside lies on
    for (i = 0; i < n; i++) {
      var a = P[i], b = P[(i + 1) % n], ex = b[0] - a[0], ez = b[1] - a[1], l = Math.hypot(ex, ez) || 1, nx = -ez / l * s, nz = ex / l * s;
      L.push([a[0] + nx * d, a[1] + nz * d, ex, ez]);
    }
    var out = [];
    for (i = 0; i < n; i++) {
      var p = L[(i + n - 1) % n], q = L[i], den = p[2] * q[3] - p[3] * q[2];
      if (Math.abs(den) < 1e-9) { out.push([q[0], q[1]]); continue; }
      var t = ((q[0] - p[0]) * q[3] - (q[1] - p[1]) * q[2]) / den;
      out.push([p[0] + p[2] * t, p[1] + p[3] * t]);
    }
    return out;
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
    var vx = -az, vz = ax, ry = Math.atan2(-ax, -az), fx = R.fixtures;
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
  }

  FC.rooms = function (plan) {
    var out = [], K = FC.ROOM, seed = plan.seed, W = K.wall, C30 = Math.cos(PI / 6), T30 = Math.tan(PI / 6);
    function mk(bid, n, kind, part, poly, y, h, level, o) {
      // a cell is small: a room of a cell's kind too large to be one is the hall the cells' people share
      if (/_cell$/.test(kind) && area(poly) > K.cell) kind = kind === 'et_exam_cell' ? 'school' : 'bedroom';
      var R = { id: bid + '.room.' + n, building: bid, kind: kind, name: label(kind) + ', ' + part, poly: poly.map(function (q) { return [r3(q[0]), r3(q[1])]; }), y: r3(y), h: r3(h),
        doors: [], windows: [], fixtures: [], links: [], culture: 'eternian', wealth: o.wealth, level: level, part: part.split(' ')[0], point: o.point == null ? null : o.point, era: o.era,
        tier: o.tier == null ? null : o.tier, furnish: o.furnish !== false, seed: KRAND.hash(seed, 61, KRAND.child(seed, bid), n) };
      out.push(R);
      return R;
    }
    // a doorway between two rooms: on A's wall at p, B's wall line `gap` further along n (out of A)
    function join(A, B, p, n, gap, w) {
      A.doors.push({ at: [r3(p[0]), r3(p[1])], w: w, to: B.id, gap: r3(gap), n: [r3(n[0]), r3(n[1])], lead: true });
      B.doors.push({ at: [r3(p[0] + n[0] * gap), r3(p[1] + n[1] * gap)], w: w, to: A.id, gap: r3(gap), n: [r3(-n[0]), r3(-n[1])] });
    }
    function exit(A, p, n, gap, w) { A.doors.push({ at: [r3(p[0]), r3(p[1])], w: w, to: 'street', swing: 'out', gap: r3(gap), n: [r3(n[0]), r3(n[1])], lead: true }); }
    function inRoom(R, x, z) { return SA.inPoly(x, z, R.poly); }
    // a stair between two storeys of a building: a place whose rectangle stands inside a room on both, tried in turn
    function stair(bid, lo, hi, cands, dim, k, ladder) {
      for (var c = 0; c < cands.length; c++) {
        var q = cands[c], cs = Math.cos(q.ry), sn = Math.sin(q.ry), mg = dim.margin == null ? (ladder ? 0.2 : 0.45) : dim.margin, hw = dim.w / 2 + mg, hd = dim.d / 2 + mg, dc = dim.clear == null ? (ladder ? 0.9 : 1.2) : dim.clear, fit = function (R) {
          return [[-1, -1], [1, -1], [1, 1], [-1, 1]].every(function (g) { return inRoom(R, q.x + cs * hw * g[0] + sn * hd * g[1], q.z - sn * hw * g[0] + cs * hd * g[1]); }) &&
            R.doors.every(function (d) { return Math.hypot(d.at[0] - q.x, d.at[1] - q.z) > Math.max(hw, hd) + dc; }) &&
            R.fixtures.every(function (f) { return Math.hypot(f.x - q.x, f.z - q.z) > Math.max(hw, hd) + Math.max(f.w, f.d) / 2 + 0.6; });
        };
        // a flight's foot and its head each open on floor of their own room: the foot before the flight, the head beyond it
        var land = function (R, sg) {
          return ladder || [-0.4, 0, 0.4].every(function (g) { return inRoom(R, q.x + sg * sn * (dim.d / 2 + 0.8) + cs * dim.w * g, q.z + sg * cs * (dim.d / 2 + 0.8) - sn * dim.w * g); });
        };
        var A = lo.filter(function (R) { return R.furnish !== false || R.kind === 'gallery'; }).filter(fit).filter(function (R) { return land(R, 1); })[0], B = hi.filter(fit).filter(function (R) { return land(R, -1); })[0];
        if (!A || !B || (A.tall && !ladder)) continue;
        var sid = bid + '.stair.' + k;
        if (ladder) {
          A.fixtures.push({ id: sid + '.ladder.foot', kind: 'ladder', x: r3(q.x), z: r3(q.z), ry: r3(q.ry), w: dim.w, d: dim.d, reach: false, stair: sid, end: 'foot', rise: r3(B.y - A.y) });
          B.fixtures.push({ id: sid + '.ladder.top', kind: 'hatch', x: r3(q.x), z: r3(q.z), ry: r3(q.ry), w: dim.w, d: dim.d, h: 1.0, reach: false, stair: sid, end: 'top' });
          A.links.push(B.id); B.links.push(A.id);
          return true;
        }
        A.fixtures.push({ id: sid + '.flight', kind: 'stair', x: r3(q.x), z: r3(q.z), ry: r3(q.ry), w: dim.w, d: dim.d, clearance: { front: 0.9 }, reach: true, stair: sid, end: 'foot', rise: r3(B.y - A.y) });
        B.fixtures.push({ id: sid + '.well', kind: 'stairwell', x: r3(q.x), z: r3(q.z), ry: r3(q.ry + PI), w: dim.w, d: dim.d, h: 1.0, clearance: { front: 0.9 }, reach: true, stair: sid, end: 'top' });
        A.links.push(B.id); B.links.push(A.id);
        return true;
      }
      return false;
    }

    plan.stars.forEach(function (st) {
      if (st.state === 'building') return;                     // a star still in its scaffold has no rooms yet
      var kinds = st.kind === 'bureau' ? FC.BUREAU_KINDS : (FC.ROOM_KINDS[st.fn] || ['fc_office', ['store']]), wl = wealthOf(plan, st.point, st.kind), ring = kinds[1];
      // a court's great hall: its chamber as wide as leaves a ring of rooms round it (at most 26 m to a corner, at least 18)
      var shut = false, t0 = st.tiers[0], capFit = (t0.r * C30 - W / 2 - 3 - W) / C30, great = st.kind === 'hall' && capFit >= 18, n = 0, L = 0, levels = [];
      // the front: the point that looks at its court (an island's star looks away from the Sanctum)
      var pt = st.point == null ? null : plan.points[st.point], tx = pt ? pt.court.c[0] - st.cx : st.cx, tz = pt ? pt.court.c[1] - st.cz : st.cz, front = 0, best = -2;
      if (Math.hypot(tx, tz) < 1) { tx = st.cx; tz = st.cz; }
      for (var f = 0; f < 6; f++) { var dd = (Math.cos(t0.rot + f * PI / 3) * tx + Math.sin(t0.rot + f * PI / 3) * tz) / (Math.hypot(tx, tz) || 1); if (dd > best) { best = dd; front = f; } }
      var outs = st.kind === 'hall' ? [0, 1, 2, 3, 4, 5] : st.kind === 'bureau' ? [front, (front + 2) % 6, (front + 4) % 6] : [front, (front + 3) % 6];
      st.tiers.forEach(function (t, k) {
        t.decks.forEach(function (d, di) {
          if (d.roof || shut) return;
          var y = d.y + 0.05, h = d.h - K.slab, R = t.R, r = t.r, rot = t.rot, o = { wealth: wl, point: st.point, era: st.era, tier: k }, rooms = [], ground = L === 0;
          var Wf = function (a, u, v) { var c = Math.cos(a), s = Math.sin(a); return [st.cx + u * c - v * s, st.cz + u * s + v * c]; };
          var Dn = R - r * C30, Lf = Math.hypot(Dn, r / 2), hwAt = function (u) { return (r / 2) * (R - u) / Dn - W * Lf / Dn; };
          var ub = r * C30 + W / 2, ut = R - (0.6 + W * Lf / Dn) * Dn / (r / 2), points = ut - ub >= 3 && (hwAt(ub) + 0.6) * (ut - ub) >= K.least;
          if (!points) {
            // one star-shaped room: the tier's outline, its walls' depth in
            var wp = inset(SA.outline(st, k, false), W);
            if (!(area(wp) > K.least + 1)) { shut = true; return; }  // too small to stand in: the lantern above is a void, not a room
            var whole = mk(st.id, n++, L === 0 ? kinds[0] : ring[(L - 1) % ring.length], 'the star', wp, y, h, L, o);
            rooms.push(whole);
            if (ground) outs.slice(0, 2).forEach(function (i) {
              var a = rot + i * PI / 3, ue = (r * C30 + R) / 2, c = Math.cos(a), s = Math.sin(a), nl = [(r / 2) / Lf, Dn / Lf];
              exit(whole, Wf(a, ue, (r / 2) * (R - ue) / Dn - W * Lf / Dn), [nl[0] * c - nl[1] * s, nl[0] * s + nl[1] * c], W, 1.2);
            });
            levels.push(rooms); L++;
            return;
          }
          var cap = k === 0 && great ? Math.min(K.chamberHall, capFit) : K.chamber, aisles = (r * C30 - W / 2) - (cap * C30 + W) >= 3;
          var Rc = aisles ? cap : r - 1.2 * W, ap = Rc * C30, uin = ap + W, uout = r * C30 - W / 2, e = (W / 2) / C30, tall = great && k === 0 && aisles, void0 = tall && di > 0, ch = null, i;
          if (!aisles) ub = ap + W;                              // no ring: the point rooms stand one wall's depth from the chamber
          // a trapezoid on a point's axis (half-width h0 at u0, h1 at u1) as a row of rooms across it: an odd number, so the
          // doors on the axis open into the middle one; a partition between two, and a door through it
          var row = function (a, u0, u1, h0, h1, kindAt, part, wOff) {
            var lim = Math.min(h0, h1), nn = Math.max(1, Math.round(2 * lim / K.across)), out = [], j;
            if (nn % 2 === 0) nn += 2 * lim / K.across > nn ? 1 : -1;
            while (nn > 1 && 2 * lim / nn < 4) nn -= 2;
            for (j = 0; j < nn; j++) {
              var cL = -lim + j * 2 * lim / nn + K.part / 2, cR = -lim + (j + 1) * 2 * lim / nn - K.part / 2;
              var Rm = mk(st.id, n++, kindAt(j), part + (nn > 1 ? ' ' + 'abcdefghi'.charAt(j) : ''),
                [Wf(a, u0, j ? cL : -h0), Wf(a, u1, j ? cL : -h1), Wf(a, u1, j < nn - 1 ? cR : h1), Wf(a, u0, j < nn - 1 ? cR : h0)], y, h, L, { wealth: r3(wl - wOff), point: st.point, era: st.era, tier: k });
              out.push(Rm); rooms.push(Rm);
              if (j) join(out[j - 1], Rm, Wf(a, (u0 + u1) / 2, cL - K.part), [-Math.sin(a), Math.cos(a)], K.part, K.door);
            }
            out.mid = out[(nn - 1) / 2];
            return out;
          };
          if (!void0) {
            var poly = [];
            for (i = 0; i < 6; i++) poly.push([st.cx + Rc * Math.cos(rot + PI / 6 + i * PI / 3), st.cz + Rc * Math.sin(rot + PI / 6 + i * PI / 3)]);
            ch = mk(st.id, n++, L === 0 ? kinds[0] : 'antechamber', L === 0 ? 'chamber' : 'upper hall', poly, y, tall ? t.y1 - y - K.slab : h, L, { wealth: wl, point: st.point, era: st.era, tier: k });
            if (tall) ch.tall = true;
            if (great && k === 0 && di === 0) greatHall(ch, st, rot, Rc, ap);
            rooms.push(ch);
          }
          var ais = [];
          for (i = 0; i < 6; i++) (function (i) {
            var a = rot + i * PI / 3, dir = [Math.cos(a), Math.sin(a)], inner = ch;
            if (aisles) {
              var A = row(a, uin, uout, uin * T30 - e, uout * T30 - e, function (j) { return ring[(i + L + j) % ring.length]; }, 'aisle ' + (i + 1), 0.03);
              ais.push(A);
              if (ch) join(ch, A.mid, Wf(a, ap, 0), dir, W, great && k === 0 ? 3.0 : 1.8);
              inner = A.mid;
            }
            var deep = ut - ub > K.deep, um = deep ? (ub + ut) / 2 : ut, ua1 = deep ? um - W / 2 : ut;
            var P1 = row(a, ub, ua1, hwAt(ub), hwAt(ua1), function (j) { return ring[(i + L + 1 + j) % ring.length]; }, 'point ' + (i + 1), 0.06);
            var side = function (rw, sd) { return sd > 0 ? rw[rw.length - 1] : rw[0]; };
            if (inner) join(inner, P1.mid, Wf(a, aisles ? uout : ap, 0), dir, aisles ? ub - uout : ub - ap, K.door);
            // a window in each flank that looks out of the point
            [1, -1].forEach(function (sd) { var uw = ub + (ua1 - ub) * 0.3, w = Wf(a, uw, sd * hwAt(uw)); side(P1, sd).windows.push({ at: [r3(w[0]), r3(w[1])], w: 1.2, sill: 1.0, h: 1.2 }); });
            if (deep) {
              var ub2 = um + W / 2, P2 = row(a, ub2, ut, hwAt(ub2), hwAt(ut), function (j) { return ring[(i + L + 2 + j) % ring.length]; }, 'tip ' + (i + 1), 0.08);
              join(P1.mid, P2.mid, Wf(a, ua1, 0), dir, W, K.door);
              [1, -1].forEach(function (sd) { var uw = (ub2 + ut) / 2, w = Wf(a, uw, sd * hwAt(uw)); side(P2, sd).windows.push({ at: [r3(w[0]), r3(w[1])], w: 1.2, sill: 1.0, h: 1.2 }); });
            }
            // a way out through the point's flank (the ground floor): the front point has one on each flank
            if (ground && outs.indexOf(i) >= 0) (i === front ? [1, -1] : [1]).forEach(function (sd) {
              var ue = ub + (ua1 - ub) * 0.62, c = dir[0], s = dir[1], nl = [(r / 2) / Lf, sd * Dn / Lf];
              exit(side(P1, sd), Wf(a, ue, sd * hwAt(ue)), [nl[0] * c - nl[1] * s, nl[0] * s + nl[1] * c], W, great ? 2.2 : K.door);
            });
          })(i);
          // the aisles join into a ring; without a chamber on this deck (the great hall's void) the ring is the way round
          if (aisles) for (i = 0; i < 6; i++) {
            var a2 = rot + i * PI / 3, umid = (uin + uout) / 2;
            join(ais[i][ais[i].length - 1], ais[(i + 1) % 6][0], Wf(a2, umid, umid * T30 - e), [Math.cos(a2 + 2 * PI / 3), Math.sin(a2 + 2 * PI / 3)], W, K.door);
          }
          levels.push(rooms); L++;
        });
        // the roof space over the tier: under its ring roof and the terrace the next tier stands on, or inside its crown
        var rise = t.ring ? t.ring.rise : t.crown ? t.crown.rise : 0, lp = SA.outline(st, k, false);
        if (!shut && L && rise >= 2.6 + 0.1 && area(lp) > K.least + 1)
          mk(st.id, n++, 'loft', 'roof space ' + (k + 1), lp, t.y1 + 0.05, rise - 0.1, L - 1, { wealth: wl, point: st.point, era: st.era, tier: k, furnish: false }).roof = true;
      });
      // a stair from each storey to the next: as far out as both storeys have a room for it, on a point's axis or beside it (the
      // doors stand on the axes), the flight along the axis or across it; failing that a ladder and its hatch
      for (var lv = 0; lv + 1 < levels.length; lv++) {
        var cands = [], Rmax = st.tiers[0].R, offs = [0, 3.2, -3.2, 6.4, -6.4, 9.6, -9.6];
        for (var u = Rmax; u >= 1; u -= 1.25) for (var j = 0; j < 6; j++) for (var oi = 0; oi < offs.length; oi++) for (var tr = 0; tr < 2; tr++) {
          var ia = (j + lv * 2 + 1) % 6, a3 = st.tiers[0].rot + ia * PI / 3, c3 = Math.cos(a3), s3 = Math.sin(a3);
          cands.push({ x: st.cx + u * c3 - offs[oi] * s3, z: st.cz + u * s3 + offs[oi] * c3, ry: Math.atan2(-c3, -s3) + tr * PI / 2 });
        }
        if (!stair(st.id, levels[lv], levels[lv + 1], cands, K.stair, lv)) {
          var near = [];
          for (var u2 = 0; u2 <= Rmax; u2 += 0.5) for (var j2 = 0; j2 < 12; j2++) near.push({ x: st.cx + u2 * Math.cos(st.tiers[0].rot + j2 * PI / 6), z: st.cz + u2 * Math.sin(st.tiers[0].rot + j2 * PI / 6), ry: 0 });
          stair(st.id, levels[lv], levels[lv + 1], near, K.ladder, lv, true);
        }
      }
    });

    plan.ranges.forEach(function (r) {
      // the range's frame: along its back from rect[0] to rect[1], its depth toward the court (rect[3] - rect[0])
      var a = r.rect[0], b = r.rect[1], e = r.rect[3], L = Math.hypot(b[0] - a[0], b[1] - a[1]), ux = (b[0] - a[0]) / L, uz = (b[1] - a[1]) / L;
      var dp = Math.hypot(e[0] - a[0], e[1] - a[1]), nx = (e[0] - a[0]) / dp, nz = (e[1] - a[1]) / dp;
      var P = function (t, d) { return [a[0] + ux * t + nx * d, a[1] + uz * t + nz * d]; };
      var cells = /\.cells\./.test(r.id), bays = FC.rangeBays(r), bw = bays.w, per = cells ? 2 : 1, nr = bays.n * per, sw = bw / per;
      var kinds = cells ? [r.point != null && plan.points[r.point].fn === 'examination' ? 'et_exam_cell' : 'et_withdrawn_cell'] : (r.fn === 'petition' ? ['fc_office', 'antechamber', 'fc_office', 'fc_archive'] : FC.RANGE_KINDS[r.use] || ['store']);
      var hs = r.h / r.storeys, h = Math.min(4.4, hs - K.slab), wl = wealthOf(plan, r.point, 'range'), n = 0, prev = null, ry = Math.atan2(ux, uz);
      for (var s = 0; s < r.storeys; s++) {
        var y = r.y0 + s * hs + 0.05, o = { wealth: r3(wl - (cells ? 0.15 : 0.05)), point: r.point, era: r.era }, rooms = [], gal = null;
        var dA = s ? W + K.gallery + K.part : W, dB = dp - W;
        if (s) { gal = mk(r.id, n++, 'gallery', 'gallery', [P(W / 2, W), P(L - W / 2, W), P(L - W / 2, W + K.gallery), P(W / 2, W + K.gallery)], y, h, s, { wealth: o.wealth, point: r.point, era: r.era, furnish: false }); rooms.push(gal); }
        for (var i = 0; i < nr; i++) {
          // a room a bay (a cell half a bay): a wall on each pier line, a partition between the two cells of a bay
          var pl = i % per === 0, pr = (i + 1) % per === 0, t0 = i * sw + (pl ? W / 2 : K.part / 2), t1 = (i + 1) * sw - (pr ? W / 2 : K.part / 2), tm = (i + 0.5) * sw;
          var R = mk(r.id, n++, kinds[(i + s) % kinds.length], (cells ? 'cell ' : 'bay ') + (i + 1), [P(t0, dA), P(t1, dA), P(t1, dB), P(t0, dB)], y, h, s, o);
          rooms.push(R);
          if (s) { var wq = P(tm, dB); R.windows.push({ at: [r3(wq[0]), r3(wq[1])], w: Math.min(1.6, sw * 0.4), sill: 1.0, h: 1.3 }); }
          if (!s) exit(R, P(tm, dB), [nx, nz], W, cells ? 1.0 : 1.3);
          else join(gal, R, P(tm, W + K.gallery), [nx, nz], K.part, 1.2);
        }
        if (s && prev) {
          // the stair: a steep flight along the back wall of the first room below, coming up in the gallery, the gallery ahead of it
          // (no stair, no link: FC.auditRooms then says the storey is cut off)
          var q = P(W / 2 + 1.1 + K.rstair.d / 2, W + 0.05 + K.rstair.w / 2);
          stair(r.id, [prev[prev[0].kind === 'gallery' ? 1 : 0]], [gal],
            [{ x: q[0], z: q[1], ry: ry + PI }], K.rstair, s - 1);
        }
        prev = rooms;
      }
      var rr = dp * FC.RANGE_PITCH[r.era];
      if (rr >= 2.6 + 0.1) mk(r.id, n++, 'loft', 'roof space', [P(0, 0), P(L, 0), P(L, dp), P(0, dp)], r.y0 + r.h + 0.05, rr - 0.1, r.storeys - 1,
        { wealth: wl, point: r.point, era: r.era, furnish: false }).roof = true;
    });
    return out;
  };

  // the doorways the shells must be cut for: every way out, on the line of its building's outer wall
  FC.offsetPoly = inset;                                         // a polygon moved in by d (out by -d)
  FC.openings = function (plan, rooms) {
    var by = {};
    rooms.forEach(function (R) {
      R.doors.forEach(function (d) {
        if (d.to !== 'street') return;
        (by[R.building] = by[R.building] || []).push({ x: r3(d.at[0] + d.n[0] * d.gap), z: r3(d.at[1] + d.n[1] * d.gap), n: d.n, w: d.w, h: FC.ROOM.doorH, y: R.y - 0.05, room: R.id });
      });
    });
    return by;
  };

  FC.ROOM_PROGRAMS = ['bedroom', 'kitchen', 'workshop', 'store', 'school', 'barracks', 'antechamber', 'living', 'dormitory', 'et_withdrawn_cell', 'et_exam_cell'].concat(Object.keys(FC.PROGRAMS));
  function segD(p, a, b) {
    var ex = b[0] - a[0], ez = b[1] - a[1], l2 = Math.max(1e-12, ex * ex + ez * ez), t = Math.max(0, Math.min(1, ((p[0] - a[0]) * ex + (p[1] - a[1]) * ez) / l2));
    return Math.hypot(p[0] - a[0] - ex * t, p[1] - a[1] - ez * t);
  }

  // the rooms' own audit, on the records alone: ids unique, every room inside its building's tier, every door and window
  // on a wall of its room, every door between two rooms given in both, no two rooms of a storey overlapping, every
  // fixture inside its room and clear of its doors, and every room reached from a way out by doors and stairs
  FC.auditRooms = function (plan, rooms) {
    var fails = [], ids = {}, by = {}, kinds = {}, K = FC.ROOM;
    function fail(m) { fails.push(m); }
    var star = {}, range = {};
    plan.stars.forEach(function (s) { star[s.id] = s; });
    plan.ranges.forEach(function (r) { range[r.id] = r; });
    rooms.forEach(function (R) { if (ids[R.id]) fail(R.id + ' is given twice'); ids[R.id] = R; });
    rooms.forEach(function (R) {
      by[R.building] = (by[R.building] || 0) + 1; kinds[R.kind] = (kinds[R.kind] || 0) + 1;
      if (R.furnish !== false && FC.ROOM_PROGRAMS.indexOf(R.kind) < 0) fail(R.id + ' is a kind no programme furnishes (' + R.kind + ')');
      if (R.culture !== 'eternian') fail(R.id + ' is not the Eternians\'');
      if (!(R.h >= 2.6)) fail(R.id + ' is too low to furnish (' + R.h + ' m)');
      if (R.poly.length < 3 || !(area(R.poly) > K.least)) fail(R.id + ' is under ' + K.least + ' m2');
      var st = star[R.building], rg = range[R.building], hull = st ? SA.outline(st, R.tier | 0, false) : rg ? rg.rect : null;
      if (!hull) { fail(R.id + ' belongs to no building of the plan'); return; }
      if (!R.roof) R.poly.forEach(function (q) { if (!SA.inPoly(q[0], q[1], hull)) fail(R.id + ' has a corner outside ' + R.building); });   // a roof space is the outline itself
      var onWall = function (o, what) {
        var best = 1e9;
        for (var i = 0; i < R.poly.length; i++) best = Math.min(best, segD(o.at, R.poly[i], R.poly[(i + 1) % R.poly.length]));
        if (best > 0.05) fail(R.id + ' has a ' + what + ' ' + best.toFixed(2) + ' m off its walls');
      };
      if (!R.roof && !R.doors.length && !(R.links || []).length) fail(R.id + ' has neither a door nor a stair');
      R.doors.forEach(function (d) {
        onWall(d, 'door');
        if (d.to === 'street') return;
        var T = ids[d.to];
        if (!T) { fail(R.id + ' has a door to ' + d.to + ', which is no room'); return; }
        if (!T.doors.some(function (q) { return q.to === R.id && Math.hypot(q.at[0] - d.at[0], q.at[1] - d.at[1]) < d.gap + 0.1; })) fail(R.id + ' has a door to ' + d.to + ' that ' + d.to + ' does not have');
      });
      R.windows.forEach(function (w) { onWall(w, 'window'); });
      // a room's fixtures (a great hall's columns, its dais, a stair) stand inside it and clear of its doors; its dress on a dais
      (R.fixtures || []).forEach(function (f) {
        var hw = f.w / 2, hd = f.d / 2, c = Math.cos(f.ry), sn = Math.sin(f.ry);
        [[-1, -1], [1, -1], [1, 1], [-1, 1]].forEach(function (g) {
          if (!SA.inPoly(f.x + c * hw * g[0] + sn * hd * g[1], f.z - sn * hw * g[0] + c * hd * g[1], R.poly)) fail(f.id + ' stands outside its room');
        });
        R.doors.forEach(function (d) {
          var dx = d.at[0] - f.x, dz = d.at[1] - f.z, lx = Math.abs(dx * c - dz * sn) - hw, lz = Math.abs(dx * sn + dz * c) - hd;
          if (Math.hypot(Math.max(lx, 0), Math.max(lz, 0)) < 0.6) fail(f.id + ' stands in a doorway');
        });
      });
      (R.dress || []).forEach(function (p) {
        var on = (R.fixtures || []).filter(function (f) { return f.kind === 'dais' && Math.hypot(p.x - f.x, p.z - f.z) < Math.hypot(f.w, f.d) / 2; });
        if (!on.length) fail(R.id + ' has ' + p.key + ' dressed off its dais');
      });
      (R.links || []).forEach(function (l) { if (!ids[l] || ids[l].links.indexOf(R.id) < 0) fail(R.id + ' has a stair to ' + l + ' that does not come back'); });
    });
    // no two rooms of one storey of a building overlap: a corner of one inside another
    var byB = {};
    rooms.forEach(function (R) { var k = R.building + '@' + R.level + (R.roof ? '@roof' : ''); (byB[k] = byB[k] || []).push(R); });
    Object.keys(byB).forEach(function (b) {
      var L = byB[b];
      for (var i = 0; i < L.length; i++) for (var j = 0; j < L.length; j++) {
        if (i === j) continue;
        if (L[i].poly.some(function (q) { return SA.inPoly(q[0], q[1], L[j].poly); })) fail(L[i].id + ' overlaps ' + L[j].id);
      }
    });
    plan.stars.forEach(function (s) { if (s.state !== 'building' && !by[s.id]) fail(s.id + ' has no room'); });
    plan.ranges.forEach(function (r) { if (!by[r.id]) fail(r.id + ' has no room'); });
    // reach: from every room with a way out, through the doors and up the stairs
    var seen = {}, Q = rooms.filter(function (R) { return R.doors.some(function (d) { return d.to === 'street'; }); }), exits = Q.length, levels = 0, stairs = 0;
    Q.forEach(function (R) { seen[R.id] = 1; });
    while (Q.length) {
      var R0 = Q.pop();
      R0.doors.map(function (d) { return d.to; }).concat(R0.links || []).forEach(function (t) { if (ids[t] && !seen[t]) { seen[t] = 1; Q.push(ids[t]); } });
    }
    var cut = rooms.filter(function (R) { return !seen[R.id] && !R.roof; });
    if (cut.length) fail(cut.length + ' rooms no way out reaches: ' + cut.slice(0, 4).map(function (R) { return R.id; }).join(', '));
    var fxn = 0, drn = 0;
    rooms.forEach(function (R) { fxn += (R.fixtures || []).length; drn += (R.dress || []).length; levels = Math.max(levels, R.level + 1); stairs += (R.fixtures || []).filter(function (f) { return f.kind === 'stair'; }).length; });
    return { ok: !fails.length, fails: fails, rooms: rooms.length, buildings: Object.keys(by).length, kinds: kinds, fixtures: fxn, dress: drn, exits: exits, levels: levels, stairs: stairs,
      lofts: rooms.filter(function (R) { return R.roof; }).length,
      floor: Math.round(rooms.reduce(function (s, R) { return s + (R.roof ? 0 : area(R.poly)); }, 0)) };
  };
})();
