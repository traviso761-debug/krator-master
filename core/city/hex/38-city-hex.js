/* ============================== 5f. THE HEXAGONAL GRID: A CITY OF ISLAND WARDS ROUND A CORE ============================== */
/* [G data] A site generator for a city laid out on hexagons round a central landmark: Fulcrum's
   (settlements/fulcrum/PLAN.md sections 3 and 4; asked of core/city by the owner, 2026-12-08). Plain records keyed by
   stable ids, no THREE, no DOM, no draws, and nothing random: the grid is the plan. This file is the records half
   (plan and its queries), standing alone as 35-city-squares.js's does; the laying half (the steps on a bound instance,
   the infill by comb grammar) comes with the first drawn ward. It lives in core/city/hex, as cavern and float live in
   their own folders, so the builds that seal every numbered core/city fragment do not take it unasked.

   Four sizes of hexagon, each turned 30 degrees from the one below:
     lot    pitch `lot` (12 m): one building. Flat-topped: its corners on the water axes
     comb   pitch `comb` lots (7: 84 m): 37 lots in a hexagon of side 4. The block
     ward   pitch `ward` combs (5: 420 m): 19 combs in a hexagon of side 3. An island: a canal on every edge
     water  a straight ring canal, a hexagon whose corners stand k ward radii out on the water axes (k odd: it holds
            exactly k x k ward cells, halves along its edges)
   Two families of axes run through it all: six GATE axes (30 + 60 j degrees from +x towards +z; north is -z, so the
   south gate is at 90) and, between them, six WATER axes (60 j). Wards neighbour each other along the gate axes; a
   Way runs out each gate axis and a trunk canal out each water axis.

     KCITY.hex.plan(o) -> S     the site as records (format 'krator-hex'):
       o  {id ('hx': every record's id starts with it), centre ([0, 0]), lot (12), comb (7 lots), ward (5 combs),
           waters ([{k, built}]: the ring canals from the centre out; the first bounds the close, the last built one is
           the city's edge, one more may be decreed (built: false); KCITY.hex.WATERS: 5, 7 and 9 decreed),
           core ({valley, tip, moat, foot}: the landmark as a six-pointed star with its valleys on the water axes and
           its points on the gate axes, a moat round it, each point cut flat where a ramp's foot lands; or {poly}),
           gauge ({trunk: {row, water}, ward: {row, water}}: a canal's right of way and its water, KCANAL's numbers),
           way ({w: 30, by: {s: 22, n: 6}}: a Way's width, and a gate's own), square ({w: 240}: a gate square's width),
           harbour ({w: 60, inset: 70}: a trunk's basin through the ward it splits), inlet ({basin: 30}),
           basin ({ward: 12, trunk: 24}: the radius of the basin where canals meet), minLots (19: a comb cut below
           this is a strip, not a comb), lots (true: lot records; false: counts only)}
       S  {format, version, id, centre, lot, comb, ward, R (lot, comb and ward circumradii), gates, axes, core, waters,
           closes, squares, ways, trunks, inlets, harbours, watergates, reaches, forks, wards, combs, strips, lots,
           rows, streets, bridges, landings, count}
          gate      {id ('s' | 'sw' | 'nw' | 'n' | 'ne' | 'se'), th, dir}; axes: the six water axes the same way
          water     {id, k, r (its corners' radius), apothem, built, poly, len}
          close     {id, axis, poly, area, basin [x, z]}: the ground between the core and the first water, one a water axis
          square    {id, gate, kind: 'gate', poly, w, d}: the square a ramp's foot opens on, before its bridge
          way       {id, gate, kind: 'way', cls: 'avenue', w, pts}
          trunk     {id, axis, a, b, len}; inlet {id, axis, a, b, basin, r}; harbour {id, trunk, a, b, w};
          watergate {id, axis, x, z, ry}: where a trunk leaves the city's edge (a lock, a fort, the customs)
          reach     {id, kind ('ring' | 'trunk' | 'inlet' | 'ward'), gauge, a, b, len, water (a ring's), nodes [key, key]}
          fork      {id, x, z, deg, r, reaches}: a basin where three or more reaches meet
          ward      {id, q, r (its cell: centre q e1 + r e2 on the gate axes 30 and 90), n (its hexagonal norm: the cell
                    lies whole inside water k when n < k, on it when n = k), part ('close' | 'belt'), sector (a close's
                    or a sextant's id), kind ('close' | 'way' | 'harbour' | 'quay' | 'common'), whole, c, poly, area,
                    cell ([q, r]: its own KRAND cell), combs, lots}
          comb      {id, ward, a, b, c, lots, court (its centre lot's id, when it kept it), whole (all 37)}
          strip     {id, ward, of (the comb a corridor cut), lots}: ground beside a canal or a Way, for rows and quays
          row       {id, strip, ward, slot, x, z, ry, on}: a lot of a strip (with lots: true), turned by sixths to face
                    the nearest corridor that cut its comb (on: that corridor's id), or out from the comb's centre when
                    none did (on: null)
          lot       {id, comb, ward, slot (0 the centre, then outwards), x, z, rim (on its comb's edge: it fronts a
                    street)}
          street    {id, ward, w, a, b}: a comb's edge, the serrated street between two combs
          bridge    {id, kind ('ward' | 'way' | 'ring' | 'harbour'), over (a reach, a water or a trunk), x, z, ry, span, w}
          landing   {id, ward, on, x, z, ry, berths}
       A record's ry faces out: its front looks along [sin ry, cos ry] (a lot's convention).
     KCITY.hex.norm(S, x, z)     the hexagonal norm of a point in half ward pitches (water k is norm = k)
     KCITY.hex.cellOf(S, x, z)   [q, r]: the ward cell holding a point
     KCITY.hex.partOf(S, x, z)   {part: 'core' | 'close' | 'belt' | 'outer', sector} */
(function (root) {
  'use strict';
  var K = root.KCITY || (root.KCITY = { version: 1 });
  var H = K.hex = {};
  var PI = Math.PI, S3 = Math.sqrt(3), EPS = 1e-6;
  var dflt = function (x, d) { return x == null ? d : x; };
  var merge = function () { var r = {}; for (var i = 0; i < arguments.length; i++) { var o = arguments[i]; if (o) for (var k in o) if (o[k] != null) r[k] = o[k]; } return r; };
  var r3 = function (v) { var w = Math.round(v * 1000) / 1000; return w === 0 ? 0 : w; };
  var P3 = function (p) { return [r3(p[0]), r3(p[1])]; };
  var dir = function (deg) { var t = deg * PI / 180; return [Math.cos(t), Math.sin(t)]; };
  var add = function (a, b, s) { s = dflt(s, 1); return [a[0] + b[0] * s, a[1] + b[1] * s]; };
  var dot = function (a, b) { return a[0] * b[0] + a[1] * b[1]; };
  var len = function (a, b) { return Math.hypot(a[0] - b[0], a[1] - b[1]); };
  var sg = function (v) { return v < 0 ? 'n' + (-v) : '' + v; };
  var key = function (p) { return Math.round(p[0] * 20) + ',' + Math.round(p[1] * 20); };

  H.GATES = [{ id: 's', th: 90 }, { id: 'sw', th: 150 }, { id: 'nw', th: 210 }, { id: 'n', th: 270 }, { id: 'ne', th: 330 }, { id: 'se', th: 30 }];
  H.AXES = [{ id: 'e', th: 0 }, { id: 'sse', th: 60 }, { id: 'ssw', th: 120 }, { id: 'w', th: 180 }, { id: 'nnw', th: 240 }, { id: 'nne', th: 300 }];
  /* Fulcrum's waters: the First bounds the close, the Second is the city's edge, the Third was decreed */
  H.WATERS = [{ k: 5, built: true }, { k: 7, built: true }, { k: 9, built: false }];
  /* the Forbidden City: valleys at 520 m and points at 900.7 m, a moat of 56 m, the ramps' feet 918 m out */
  H.CORE = { valley: 520, tip: 900.7, moat: 56, foot: 918 };
  H.GAUGE = { trunk: { row: 20, water: 11 }, ward: { row: 14, water: 7.6 } };

  /* ---------- polygons ---------- */
  var hexPoly = function (c, R, th0) { var p = []; for (var i = 0; i < 6; i++) p.push(add(c, dir(th0 + 60 * i), R)); return p; };
  var area = function (p) { var s = 0; for (var i = 0; i < p.length; i++) { var a = p[i], b = p[(i + 1) % p.length]; s += a[0] * b[1] - b[0] * a[1]; } return Math.abs(s) / 2; };
  var clip = function (p, n, d) {   /* the part of a convex polygon with p.n <= d */
    var out = [];
    for (var i = 0; i < p.length; i++) {
      var a = p[i], b = p[(i + 1) % p.length], da = dot(a, n) - d, db = dot(b, n) - d;
      if (da <= EPS) out.push(a);
      if ((da < -EPS && db > EPS) || (da > EPS && db < -EPS)) { var t = da / (da - db); out.push([a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]); }
    }
    return out;
  };
  var inside = function (p, x, z) {
    var c = false;
    for (var i = 0, j = p.length - 1; i < p.length; j = i++) {
      var a = p[i], b = p[j];
      if ((a[1] > z) !== (b[1] > z) && x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0]) c = !c;
    }
    return c;
  };
  var segDist = function (p, a, b) {
    var vx = b[0] - a[0], vz = b[1] - a[1], L = vx * vx + vz * vz, t = L ? ((p[0] - a[0]) * vx + (p[1] - a[1]) * vz) / L : 0;
    t = t < 0 ? 0 : t > 1 ? 1 : t;
    return Math.hypot(p[0] - a[0] - vx * t, p[1] - a[1] - vz * t);
  };

  /* a corridor {a, b, hw, flat}: nothing is built within hw of the segment (flat: none past its ends either) */
  var hits = function (p, k) {
    if (k.flat) {
      var vx = k.b[0] - k.a[0], vz = k.b[1] - k.a[1], L = vx * vx + vz * vz, t = ((p[0] - k.a[0]) * vx + (p[1] - k.a[1]) * vz) / L;
      if (t < 0 || t > 1) return false;
    }
    return segDist(p, k.a, k.b) < k.hw - EPS;
  };

  /* ---------- the frame ---------- */
  var frame = function (S) {
    if (S._f) return S._f;
    var F = { g: H.GATES.map(function (g) { return dir(g.th); }), a: H.AXES.map(function (a) { return dir(a.th); }) };
    F.e1 = [F.g[5][0] * S.ward, F.g[5][1] * S.ward];   /* the se gate axis (30) */
    F.e2 = [F.g[0][0] * S.ward, F.g[0][1] * S.ward];   /* the s gate axis (90) */
    Object.defineProperty(S, '_f', { value: F, enumerable: false });
    return F;
  };
  H.norm = function (S, x, z) {
    var F = frame(S), p = [x - S.centre[0], z - S.centre[1]], m = 0;
    for (var i = 0; i < 6; i++) m = Math.max(m, dot(p, F.g[i]));
    return m / (S.ward / 2);
  };
  var sectorOf = function (list, x, z, off) {   /* the nearest of six axes: list's ids, the first axis at `off` degrees */
    var t = Math.atan2(z, x) * 180 / PI, i = Math.round((t - off) / 60);
    return list[((i % 6) + 6) % 6];
  };
  H.cellOf = function (S, x, z) {
    var F = frame(S), px = x - S.centre[0], pz = z - S.centre[1];
    var det = F.e1[0] * F.e2[1] - F.e1[1] * F.e2[0], fq = (px * F.e2[1] - pz * F.e2[0]) / det, fr = (F.e1[0] * pz - F.e1[1] * px) / det;
    var best = null, bd = Infinity;
    for (var q = Math.floor(fq) - 1; q <= Math.floor(fq) + 2; q++) for (var r = Math.floor(fr) - 1; r <= Math.floor(fr) + 2; r++) {
      var d = Math.hypot(px - q * F.e1[0] - r * F.e2[0], pz - q * F.e1[1] - r * F.e2[1]);
      if (d < bd - 1e-9) { bd = d; best = [q, r]; }
    }
    return best;
  };
  H.partOf = function (S, x, z) {
    var n = H.norm(S, x, z), px = x - S.centre[0], pz = z - S.centre[1];
    var F = frame(S), kk = F.kk || (F.kk = S.waters.filter(function (w) { return w.built; }).map(function (w) { return w.k; }));
    if (n < kk[0]) {
      if (inside(S.core.poly, x, z)) return { part: 'core', sector: null };
      return { part: 'close', sector: sectorOf(H.AXES, px, pz, 0).id };
    }
    if (n < kk[kk.length - 1]) return { part: 'belt', sector: sectorOf(H.GATES, px, pz, 90).id };
    return { part: 'outer', sector: sectorOf(H.GATES, px, pz, 90).id };
  };

  /* the core's outline: the star's walls set out by the moat, each point cut flat at the ramp's foot */
  var corePoly = function (c, o) {
    var out = [], V = o.valley + o.moat / Math.sin(PI / 3);
    for (var j = 0; j < 6; j++) {
      var a0 = dir(60 * j), a1 = dir(60 * j + 60), g = dir(60 * j + 30);   /* a point between two valleys */
      var v0 = [a0[0] * V, a0[1] * V], v1 = [a1[0] * V, a1[1] * V];
      var e0 = [g[0] * o.tip - a0[0] * o.valley, g[1] * o.tip - a0[1] * o.valley];   /* the wall from valley j to the point */
      var e1 = [g[0] * o.tip - a1[0] * o.valley, g[1] * o.tip - a1[1] * o.valley];
      var t0 = (o.foot - dot(v0, g)) / dot(e0, g), t1 = (o.foot - dot(v1, g)) / dot(e1, g);
      out.push(add(c, v0), add(c, add(v0, e0, t0)), add(c, add(v1, e1, t1)));
    }
    return out;
  };

  H.plan = function (o) {
    o = o || {};
    var id = dflt(o.id, 'hx'), C = dflt(o.centre, [0, 0]), L = dflt(o.lot, 12), nComb = dflt(o.comb, 7), nWard = dflt(o.ward, 5);
    var CP = L * nComb, WP = CP * nWard, RL = L / S3, RC = CP / S3, RW = WP / S3;
    var waters = (o.waters || H.WATERS).map(function (w) { return { k: w.k, built: w.built !== false }; });
    var G = { trunk: merge(H.GAUGE.trunk, o.gauge && o.gauge.trunk), ward: merge(H.GAUGE.ward, o.gauge && o.gauge.ward) };
    var way = merge({ w: 30 }, o.way), wayBy = merge({ s: 22, n: 6 }, o.way && o.way.by);
    var sq = merge({ w: 240 }, o.square), hb = merge({ w: 60, inset: 70 }, o.harbour), inl = merge({ basin: 30 }, o.inlet);
    var bas = merge({ ward: 12, trunk: 24 }, o.basin), minLots = dflt(o.minLots, 19), wantLots = o.lots !== false;
    if (nComb !== 7) throw new Error('KCITY.hex: a comb is 7 lots across (a hexagon of side 4); other sizes are not written');
    if (nWard !== 5) throw new Error('KCITY.hex: a ward is 5 combs across (a hexagon of side 3); other sizes are not written');
    var built = waters.filter(function (w) { return w.built; });
    if (built.length < 2) throw new Error('KCITY.hex: two built waters at least (the close\'s and the city\'s edge)');
    waters.forEach(function (w, i) {
      if (w.k % 2 !== 1) throw new Error('KCITY.hex: a water\'s k must be odd (it then holds k x k ward cells)');
      if (i && w.k <= waters[i - 1].k) throw new Error('KCITY.hex: the waters run outwards');
      if (w.built && w.k % 3 === 0) throw new Error('KCITY.hex: a built water with k a multiple of 3 has its corners on ward centres');
      if (!w.built && waters.slice(i).some(function (x) { return x.built; })) throw new Error('KCITY.hex: a decreed water lies outside the built ones');
    });
    var K1 = built[0].k, K2 = built[built.length - 1].k, KX = waters[waters.length - 1].k;
    var S = { format: 'krator-hex', version: 1, id: id, centre: P3(C), lot: L, comb: CP, ward: WP, R: { lot: r3(RL), comb: r3(RC), ward: r3(RW) } };
    var F = frame(S), at = function (v, s) { return add(C, v, s); };
    var core = o.core && o.core.poly ? { poly: o.core.poly.map(P3), foot: dflt(o.core.foot, H.CORE.foot) } : merge(H.CORE, o.core);
    if (!core.poly) core.poly = corePoly(C, core).map(P3);
    if (core.poly.length !== 18) throw new Error('KCITY.hex: a core polygon has 18 corners: a valley, then the two corners of the point after it, six times from the east valley');
    if (core.foot + 20 > K1 * WP / 2) throw new Error('KCITY.hex: the first water (' + (K1 * WP / 2) + ' m out on a gate axis) is inside the core\'s ramp feet (' + core.foot + ' m)');
    S.gates = H.GATES.map(function (g, i) { return { id: g.id, th: g.th, dir: P3(F.g[i]) }; });
    S.axes = H.AXES.map(function (a, i) { return { id: a.id, th: a.th, dir: P3(F.a[i]) }; });
    S.core = core;
    var ap = function (k) { return k * WP / 2; }, rad = function (k) { return k * RW; };

    /* ---- the waters, the trunks, the inlets, the squares, the Ways ---- */
    S.waters = waters.map(function (w, i) {
      return { id: id + ':water.' + (i + 1), k: w.k, r: r3(rad(w.k)), apothem: r3(ap(w.k)), built: w.built, poly: hexPoly(C, rad(w.k), 0).map(P3), len: r3(6 * rad(w.k)) };
    });
    var corr = [];
    S.closes = []; S.inlets = []; S.trunks = []; S.harbours = []; S.watergates = [];
    H.AXES.forEach(function (ax, j) {
      var u = F.a[j], gA = F.g[(j + 4) % 6], gB = F.g[(j + 5) % 6];   /* the gate axes either side: 60 j - 30 and 60 j + 30 */
      var cp = core.poly, n = cp.length, v = (3 * j) % n;
      var close = { id: id + ':close.' + ax.id, axis: ax.id,
        poly: [cp[(v + n - 1) % n], cp[v], cp[(v + 1) % n], P3(at(gB, ap(K1))), P3(at(u, rad(K1))), P3(at(gA, ap(K1)))], basin: P3(at(u, rad(K1) - RW)) };
      close.area = r3(area(close.poly)); S.closes.push(close);
      var ia = at(u, rad(K1) - RW), ib = at(u, rad(K1)), ta = ib, tb = at(u, rad(K2));
      S.inlets.push({ id: id + ':inlet.' + ax.id, axis: ax.id, a: P3(ia), b: P3(ib), basin: P3(ia), r: inl.basin });
      corr.push({ a: ia, b: ib, hw: G.ward.row / 2, id: id + ':inlet.' + ax.id }, { a: ia, b: ia, hw: inl.basin, id: id + ':inlet.' + ax.id });
      S.trunks.push({ id: id + ':trunk.' + ax.id, axis: ax.id, a: P3(ta), b: P3(tb), len: r3(len(ta, tb)) });
      corr.push({ a: ta, b: tb, hw: G.trunk.row / 2, id: id + ':trunk.' + ax.id });
      var ha = add(ta, u, hb.inset), hbb = add(tb, u, -hb.inset);
      S.harbours.push({ id: id + ':harbour.' + ax.id, trunk: id + ':trunk.' + ax.id, a: P3(ha), b: P3(hbb), w: hb.w });
      corr.push({ a: ha, b: hbb, hw: hb.w / 2, id: id + ':harbour.' + ax.id });
      S.watergates.push({ id: id + ':watergate.' + ax.id, axis: ax.id, x: r3(tb[0]), z: r3(tb[1]), ry: r3(Math.atan2(u[0], u[1])) });
    });
    S.waters.forEach(function (w) { if (w.built) for (var i = 0; i < 6; i++) corr.push({ a: w.poly[i], b: w.poly[(i + 1) % 6], hw: G.trunk.row / 2, id: w.id }); });
    S.squares = []; S.ways = [];
    H.GATES.forEach(function (gt, i) {
      var g = F.g[i], t = [-g[1], g[0]], w = dflt(wayBy[gt.id], way.w), r0 = core.foot, r1 = ap(K1) - G.trunk.row / 2, r2 = ap(KX);
      var a = at(g, r0), b = at(g, r1), h = sq.w / 2;
      S.squares.push({ id: id + ':square.' + gt.id, gate: gt.id, kind: 'gate', w: sq.w, d: r3(r1 - r0),
        poly: [add(a, t, -h), add(a, t, h), add(b, t, h), add(b, t, -h)].map(P3) });
      corr.push({ a: a, b: b, hw: h, flat: true, id: id + ':square.' + gt.id });
      S.ways.push({ id: id + ':way.' + gt.id, gate: gt.id, kind: 'way', cls: 'avenue', w: w, pts: [P3(a), P3(at(g, r2))] });
      corr.push({ a: a, b: at(g, r2), hw: w / 2, id: id + ':way.' + gt.id });
    });

    /* ---- the ward cells ---- */
    var cells = [], NQ = Math.ceil(KX / 2) + 1;
    for (var q = -NQ; q <= NQ; q++) for (var r = -NQ; r <= NQ; r++) {
      var n = Math.max(Math.abs(2 * q + r), Math.abs(q + 2 * r), Math.abs(q - r));
      if (n > K2) continue;
      cells.push({ q: q, r: r, n: n, c: [C[0] + q * F.e1[0] + r * F.e2[0], C[1] + q * F.e1[1] + r * F.e2[1]] });
    }
    cells.sort(function (a, b) { return a.n - b.n || a.q - b.q || a.r - b.r; });
    var cellPoly = function (c) { return hexPoly(c.c, RW, 0); };
    /* a canal on every ward edge strictly between the first water and the city's edge */
    var wardEdges = [], seen = {};
    cells.forEach(function (c) {
      var p = cellPoly(c);
      for (var e = 0; e < 6; e++) {
        var a = p[e], b = p[(e + 1) % 6], m = [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2], k = key(m), nm = H.norm(S, m[0], m[1]);
        if (seen[k] || nm < K1 + 1e-6 || nm > K2 - 1e-6) continue;
        seen[k] = 1; wardEdges.push({ a: a, b: b, m: m });
      }
    });
    wardEdges.forEach(function (e) { corr.push({ a: e.a, b: e.b, hw: G.ward.row / 2, id: id + ':wardcanal' }); });
    var partOf = function (p) { return H.partOf(S, p[0], p[1]); };
    var gateIx = {}, axIx = {}; H.GATES.forEach(function (g, i) { gateIx[g.id] = i; }); H.AXES.forEach(function (a, i) { axIx[a.id] = i; });
    var wardPoly = function (c, part, sector) {   /* the cell cut to its part and its sector */
      var p = cellPoly(c).map(function (v) { return [v[0] - C[0], v[1] - C[1]]; }), i, best = 0, bd = -Infinity;
      for (i = 0; i < 6; i++) { var d = dot([c.c[0] - C[0], c.c[1] - C[1]], F.g[i]); if (d > bd) { bd = d; best = i; } }
      var inK = part === 'close' ? K1 : K2, outK = part === 'close' ? null : K1;
      for (i = 0; i < 6; i++) p = clip(p, F.g[i], ap(inK));
      if (outK != null && c.n === outK) p = clip(p, [-F.g[best][0], -F.g[best][1]], -ap(outK));
      var th = part === 'close' ? H.AXES[axIx[sector]].th : H.GATES[gateIx[sector]].th;
      p = clip(clip(p, dir(th + 120), 0), dir(th - 120), 0);   /* the 60 degree wedge round the sector's own axis */
      return p.map(function (v) { return [v[0] + C[0], v[1] + C[1]]; });
    };

    /* ---- combs and lots ---- */
    var u1 = [F.a[0][0] * CP, F.a[0][1] * CP], u2 = [F.a[1][0] * CP, F.a[1][1] * CP];     /* combs neighbour along the water axes */
    var l1 = [F.g[5][0] * L, F.g[5][1] * L], l2 = [F.g[0][0] * L, F.g[0][1] * L];         /* lots along the gate axes */
    var hexRing = function (m) { var out = []; for (var a = -m; a <= m; a++) for (var b = -m; b <= m; b++) if (Math.max(Math.abs(a), Math.abs(b), Math.abs(a + b)) <= m) out.push([a, b, Math.max(Math.abs(a), Math.abs(b), Math.abs(a + b))]); out.sort(function (x, y) { return x[2] - y[2] || x[0] - y[0] || x[1] - y[1]; }); return out; };
    var COMBS = hexRing(2), LOTS = hexRing(3);
    var samples = []; for (var si = 0; si < 6; si++) { samples.push(dir(60 * si).map(function (v) { return v * RL; })); samples.push(dir(60 * si + 30).map(function (v) { return v * L / 2; })); }
    var wards = {}, wardList = [], combs = [], strips = [], lots = [], rows = [], streets = [], streetSeen = {};
    var kindOf = function (c, part) {
      if (part === 'close') return 'close';
      if (c.n === K1 || c.n === K2) return 'quay';
      var t = Math.atan2(c.c[1] - C[1], c.c[0] - C[0]) * 180 / PI, m = ((t % 60) + 60) % 60;
      return Math.abs(m - 30) < 1e-6 ? 'way' : (m < 1e-6 || m > 60 - 1e-6) ? 'harbour' : 'common';
    };
    var wardOf = function (c, P) {
      var k = c.q + ',' + c.r + '|' + P.part + '|' + P.sector, w = wards[k];
      if (w) return w;
      w = wards[k] = { id: id + ':w.' + sg(c.q) + '.' + sg(c.r) + '.' + P.part.charAt(0) + '.' + P.sector, q: c.q, r: c.r, n: c.n, part: P.part, sector: P.sector,
        kind: kindOf(c, P.part), whole: false, c: P3(c.c), poly: null, area: 0, cell: [c.q, c.r], combs: 0, lots: 0 };
      var p = wardPoly(c, P.part, P.sector); w.poly = p.map(P3); w.area = r3(area(p));
      w.whole = Math.abs(w.area - S3 / 2 * WP * WP) < 1;
      wardList.push(w); return w;
    };
    cells.forEach(function (c) {
      var near = corr.filter(function (k) { return segDist(c.c, k.a, k.b) < RW + k.hw + RL; });
      COMBS.forEach(function (cb) {
        var cc = [c.c[0] + cb[0] * u1[0] + cb[1] * u2[0], c.c[1] + cb[0] * u1[1] + cb[1] * u2[1]];
        var cnear = near.filter(function (k) { return segDist(cc, k.a, k.b) < RC + k.hw + RL; });
        var groups = {}, order = [];
        LOTS.forEach(function (lt, slot) {
          var p = [cc[0] + lt[0] * l1[0] + lt[1] * l2[0], cc[1] + lt[0] * l1[1] + lt[1] * l2[1]];
          var P = partOf(p), s, k;
          if (P.part !== 'close' && P.part !== 'belt') return;
          for (s = 0; s < samples.length; s++) {
            var v = [p[0] + samples[s][0], p[1] + samples[s][1]], Q = partOf(v);
            if (Q.part !== P.part || Q.sector !== P.sector) return;
            for (k = 0; k < cnear.length; k++) if (hits(v, cnear[k])) return;
          }
          for (k = 0; k < cnear.length; k++) if (hits(p, cnear[k])) return;
          var gk = P.part + '|' + P.sector;
          if (!groups[gk]) { groups[gk] = { P: P, lots: [] }; order.push(gk); }
          groups[gk].lots.push({ slot: slot, p: p, rim: lt[2] === 3 });
        });
        order.forEach(function (gk) {
          var g = groups[gk], w = wardOf(c, g.P), cid = id + ':c.' + sg(c.q) + '.' + sg(c.r) + '.' + sg(cb[0]) + '.' + sg(cb[1]) + (order.length > 1 ? '.' + g.P.part.charAt(0) + '.' + g.P.sector : '');
          if (g.lots.length < minLots) {
            var sid = cid.replace(':c.', ':s.');
            strips.push({ id: sid, ward: w.id, of: cid, c: P3(cc), lots: g.lots.length });
            /* its lots face the water or the Way that cut them: the nearest corridor's edge, by sixths */
            if (wantLots) g.lots.forEach(function (lt) {
              var best = null, bd = Infinity;
              cnear.forEach(function (k) { var d = segDist(lt.p, k.a, k.b) - k.hw; if (d < bd - EPS || (Math.abs(d - bd) <= EPS && best && k.id < best.id)) { bd = d; best = k; } });
              var dx, dz;
              if (best) { var vx = best.b[0] - best.a[0], vz = best.b[1] - best.a[1], L2 = vx * vx + vz * vz, t = L2 ? ((lt.p[0] - best.a[0]) * vx + (lt.p[1] - best.a[1]) * vz) / L2 : 0;
                t = t < 0 ? 0 : t > 1 ? 1 : t; dx = best.a[0] + vx * t - lt.p[0]; dz = best.a[1] + vz * t - lt.p[1]; }
              else { dx = lt.p[0] - cc[0]; dz = lt.p[1] - cc[1]; }
              var ry = Math.abs(dx) + Math.abs(dz) < 1e-9 ? 0 : Math.round(Math.atan2(dx, dz) / (PI / 3)) * (PI / 3);
              rows.push({ id: sid.replace(':s.', ':r.') + '.' + lt.slot, strip: sid, ward: w.id, slot: lt.slot, x: r3(lt.p[0]), z: r3(lt.p[1]),
                ry: r3(ry), on: best ? best.id : null });
            });
            return;
          }
          var comb = { id: cid, ward: w.id, a: cb[0], b: cb[1], c: P3(cc), lots: g.lots.length, court: null, whole: g.lots.length === LOTS.length };
          w.combs++; w.lots += g.lots.length; combs.push(comb);
          g.lots.forEach(function (lt) {
            var lid = cid.replace(':c.', ':l.') + '.' + lt.slot;
            if (lt.slot === 0) comb.court = lid;
            if (wantLots) lots.push({ id: lid, comb: cid, ward: w.id, slot: lt.slot, x: r3(lt.p[0]), z: r3(lt.p[1]), rim: lt.rim });
          });
          var hp = hexPoly(cc, RC, 30);
          for (var e = 0; e < 6; e++) {
            var a = hp[e], b = hp[(e + 1) % 6], mk = key([(a[0] + b[0]) / 2, (a[1] + b[1]) / 2]);
            if (streetSeen[mk]) continue;
            streetSeen[mk] = 1;
            streets.push({ id: id + ':st.' + streets.length, ward: w.id, w: r3(CP - 2 * (3 * L * S3 / 2 + RL)), a: P3(a), b: P3(b) });
          }
        });
      });
    });
    wardList.sort(function (a, b) { return a.n - b.n || a.q - b.q || a.r - b.r || (a.id < b.id ? -1 : a.id > b.id ? 1 : 0); });
    S.wards = wardList; S.combs = combs; S.strips = strips; S.lots = lots; S.rows = rows; S.streets = streets;

    /* ---- the reaches: every canal as edges between nodes ---- */
    var nodes = {}, reaches = [];
    var node = function (p) { var k = key(p); if (!nodes[k]) nodes[k] = { key: k, p: p, reaches: [], trunk: false }; return nodes[k]; };
    var reach = function (kind, gauge, a, b, extra) {
      var R = merge({ id: id + ':reach.' + reaches.length, kind: kind, gauge: gauge, a: P3(a), b: P3(b), len: r3(len(a, b)) }, extra);
      var na = node(a), nb = node(b); R.nodes = [na.key, nb.key]; na.reaches.push(R.id); nb.reaches.push(R.id);
      if (gauge === 'trunk') { na.trunk = nb.trunk = true; }
      reaches.push(R); return R;
    };
    var onSeg = function (p, a, b) { return segDist(p, a, b) < 0.05; };
    var pts = [];
    wardEdges.forEach(function (e) { pts.push(e.a, e.b); });
    S.trunks.forEach(function (t) { pts.push(t.a, t.b); }); S.inlets.forEach(function (t) { pts.push(t.a, t.b); });
    S.waters.forEach(function (w) {
      if (!w.built) return;
      for (var i = 0; i < 6; i++) {
        var a = w.poly[i], b = w.poly[(i + 1) % 6], cut = {}, list = [a, b];
        pts.forEach(function (p) { if (onSeg(p, a, b) && !cut[key(p)]) { cut[key(p)] = 1; list.push(p); } });
        var uniq = {}, ordered = list.filter(function (p) { var k = key(p); if (uniq[k]) return false; uniq[k] = 1; return true; })
          .sort(function (p, q2) { return len(p, a) - len(q2, a); });
        for (var s = 0; s + 1 < ordered.length; s++) reach('ring', 'trunk', ordered[s], ordered[s + 1], { water: w.id });
      }
    });
    S.trunks.forEach(function (t) { reach('trunk', 'trunk', t.a, t.b, { trunk: t.id }); });
    S.inlets.forEach(function (t) { reach('inlet', 'ward', t.a, t.b, { inlet: t.id }); });
    var wardReach = wardEdges.map(function (e) { return reach('ward', 'ward', e.a, e.b); });
    S.reaches = reaches;
    S.forks = Object.keys(nodes).map(function (k) { return nodes[k]; }).filter(function (n) { return n.reaches.length >= 3; })
      .map(function (n, i) { return { id: id + ':fork.' + i, x: r3(n.p[0]), z: r3(n.p[1]), deg: n.reaches.length, r: n.trunk ? bas.trunk : bas.ward, reaches: n.reaches.slice() }; });

    /* ---- bridges and landings ---- */
    S.bridges = [];
    var bridge = function (kind, over, p, along, span, w) { S.bridges.push({ id: id + ':bridge.' + S.bridges.length, kind: kind, over: over, x: r3(p[0]), z: r3(p[1]), ry: r3(Math.atan2(along[0], along[1])), span: span, w: w }); };
    wardReach.forEach(function (R) { var d = [R.b[1] - R.a[1], -(R.b[0] - R.a[0])], l = Math.hypot(d[0], d[1]); bridge('ward', R.id, [(R.a[0] + R.b[0]) / 2, (R.a[1] + R.b[1]) / 2], [d[0] / l, d[1] / l], G.ward.water, 6); });
    S.waters.forEach(function (w) { if (!w.built) return; H.GATES.forEach(function (gt, i) { bridge('way', w.id, at(F.g[i], w.apothem), F.g[i], G.trunk.water, dflt(wayBy[gt.id], way.w)); }); });
    cells.forEach(function (c) {
      if (c.n !== K1 && c.n !== K2) return;
      var best = 0, bd = -Infinity; for (var i = 0; i < 6; i++) { var d = dot([c.c[0] - C[0], c.c[1] - C[1]], F.g[i]); if (d > bd) { bd = d; best = i; } }
      bridge('ring', S.waters.filter(function (w) { return w.k === c.n; })[0].id, c.c, F.g[best], G.trunk.water, 8);
    });
    S.harbours.forEach(function (h, j) { var u = F.a[j]; bridge('harbour', h.trunk, [(h.a[0] + h.b[0]) / 2, (h.a[1] + h.b[1]) / 2], [-u[1], u[0]], hb.w, 8); });
    S.landings = [];
    wardList.forEach(function (w) {
      if (w.part !== 'belt' || !w.combs) return;
      var c = [w.c[0], w.c[1]], g = F.g[gateIx[w.sector]], rel = [c[0] - C[0], c[1] - C[1]], p, face, on;
      if (w.kind === 'harbour') {   /* on the harbour, a quarter of the ward along it from the bridge, on this half's side */
        var t = Math.atan2(rel[1], rel[0]) * 180 / PI, j = ((Math.round(t / 60) % 6) + 6) % 6, u = F.a[j], sd = dot(g, [-u[1], u[0]]) > 0 ? 1 : -1;
        face = [-u[1] * -sd, u[0] * -sd]; p = add(add(c, u, RW / 2), [-u[1], u[0]], sd * hb.w / 2); on = S.harbours[j].id;
      } else {
        var best = 0, bd = -Infinity; for (var i = 0; i < 6; i++) { var d = dot(rel, F.g[i]); if (d > bd) { bd = d; best = i; } }
        var gb = F.g[best], tn = [-gb[1], gb[0]], wk, inward;
        if (w.kind === 'quay') { wk = w.n; inward = w.n === K2; p = add(add(c, tn, RW / 2), gb, (inward ? -1 : 1) * G.trunk.row / 2); face = inward ? gb : [-gb[0], -gb[1]]; }
        else { wk = w.n === K2 - 1 ? K2 : null; p = add(add(c, gb, WP / 2 - (wk ? G.trunk.row : G.ward.row) / 2), tn, RW / 4); face = gb; }
        on = wk == null ? null : S.waters.filter(function (x) { return x.k === wk; })[0].id;
      }
      S.landings.push({ id: id + ':landing.' + S.landings.length, ward: w.id, on: on, x: r3(p[0]), z: r3(p[1]), ry: r3(Math.atan2(face[0], face[1])), berths: 2 });
      if (w.kind === 'way' && w.n === K1 + 1) {   /* a Way ward fronts both waters: a second landing on the inner one, across the Way from the first */
        var g2 = F.g[gateIx[w.sector]], t2 = [-g2[1], g2[0]], p2 = add(add(c, g2, -(WP / 2 - G.trunk.row / 2)), t2, -RW / 4);
        S.landings.push({ id: id + ':landing.' + S.landings.length, ward: w.id, on: S.waters[0].id, x: r3(p2[0]), z: r3(p2[1]), ry: r3(Math.atan2(-g2[0], -g2[1])), berths: 2 });
      }
    });
    S.count = { cells: cells.length, wards: wardList.length, combs: combs.length, strips: strips.length, lots: combs.reduce(function (s, c) { return s + c.lots; }, 0), rows: rows.length,
      streets: streets.length, reaches: reaches.length, forks: S.forks.length, bridges: S.bridges.length, landings: S.landings.length };
    return S;
  };
})(typeof window !== 'undefined' ? window : globalThis);
