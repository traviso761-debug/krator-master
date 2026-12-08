// ================================================================= FORBIDDEN CITY — interiors and furniture  [draw]
// The rooms of 42c-fc-rooms.js (every storey of every star and range) furnished from the catalogue's Eternian pieces (kits/catalog, bundled as
// KratorFurniture) by the shared placer (kits/interiors, bundled as KratorInteriors: ROOM, furnishRoom, IX.audit),
// every piece a core/furnish record (KFURN) and a core/tags record before it is drawn.
//   at load        FC.initInteriors: the room records, each registered in core/tags as a part of its building
//   on demand      FC.furnish(room): the placer's plan for one room, cached; a pure function of the room's record
//                  (its id, shape and seed), so furnishing a court late gives what furnishing it at load would have
//   on demand      FC.drawInteriors(group key): a court's rooms, whole (floors, walls to the ceiling cut for their
//                  doors, the doorways through the walls' depth, ceilings, stairs)
//   by distance    FC.LOD: a storey's furniture is batched by cells of the plan, the large pieces of a cell in one
//                  catalogue batch and the small in another, each built the first time the camera comes within its
//                  range and hidden beyond it (FC.interiorsLod)
//   the control    FC.setInteriors(on, key, storey): the roofs come off (the star and range shells are hidden) and the
//                  court the camera looks at is cut at a storey; the other courts as the camera reaches them
//   the as-built   FC.asbuilt / asbuiltPrepare / asbuiltShow / asbuiltSparse: what tools/asbuilt's adapter reads
(function () {
  'use strict';
  var IX = typeof KratorInteriors !== 'undefined' ? KratorInteriors : null, KF = typeof KratorFurniture !== 'undefined' ? KratorFurniture : null;
  var F = '57-fc-interiors.js';
  FC.INT = { ready: false, on: false, storey: 0, levels: 1, rooms: [], byGroup: {}, byB: {}, top: {}, star: {}, range: {}, cache: {}, drawn: {}, adapter: null, pass: null, root: null,
    stats: { furnished: 0, pieces: 0, auditFails: 0, missing: 0, fallbacks: 0, own: 0, ms: 0, errors: [] } };

  // which group a room is drawn with: its court's (the point's code), or the islands'
  function groupOf(plan, R) { return R.point == null ? 'islands' : plan.points[R.point].code; }
  function centroid(poly) { var x = 0, z = 0; poly.forEach(function (q) { x += q[0]; z += q[1]; }); return [x / poly.length, z / poly.length]; }

  FC.initInteriors = function (plan) {
    var I = FC.INT;
    if (I.ready || !IX || !KF || typeof KFURN === 'undefined') return I;
    // the precinct's own room kinds, into this page's furnisher: the programme, and the catalogue's room names it takes
    Object.keys(FC.PROGRAMS).forEach(function (k) {
      var P = FC.PROGRAMS[k];
      IX.PROGRAMS[k] = { require: P.require, optional: P.optional.map(function (g) { return g.anchor === 'surface' ? IX.SURFACE_GROUP : g; }), extra: P.extra };
      IX.KIND_ALIAS[k] = P.alias.slice();
    });
    I.rooms = (FC.STAGE && FC.STAGE.rooms) || FC.rooms(plan);
    I.plan = plan;
    plan.stars.forEach(function (s) { I.star[s.id] = s; });
    plan.ranges.forEach(function (r) { I.range[r.id] = r; });
    I.rooms.forEach(function (R) {
      var g = groupOf(plan, R), c = centroid(R.poly);
      (I.byGroup[g] = I.byGroup[g] || []).push(R);
      R.c = c; R.g = g;
      (I.byB[R.building] = I.byB[R.building] || []).push(R);
      if (!R.roof) { I.top[R.building] = Math.max(I.top[R.building] | 0, R.level); I.levels = Math.max(I.levels, R.level + 1); }
      TAGS.add({ 'class': 'part', kind: 'room', key: R.id, name: R.name + ' (' + R.building.replace(/^fc\./, '') + ')', at: [c[0], R.y, c[1]],
        size: [Math.sqrt(SA.polyArea(R.poly)), Math.sqrt(SA.polyArea(R.poly)), R.h],
        tags: { culture: 'eternian', room: R.kind, building: R.building, part: R.part, level: R.level, stratum: R.era, wealth: R.wealth }, frag: F });
    });
    I.adapter = IX.runtimeAdapter(KF, KF.batch({ indexed: true }));
    I.pass = KFURN.create({ catalog: KFURN.catalogOf(KF), interiors: IX, on: true, tags: TAGS, draw: null, idPrefix: 'fcfurn',
      seed: function (o, ctx, R, x, y, z) { return KRAND.hash(plan.seed, 62, Math.round(x * 10), Math.round(z * 10) + 7919 * Math.round(y * 10)); } });
    I.root = new THREE.Group();
    I.root.name = 'fc.interiors';
    I.root.visible = false;
    scene.add(I.root);
    I.ready = true;
    return I;
  };

  // A LARGE ROOM IS FURNISHED AS SEVERAL: kits/interiors' programmes are written for a room of a house (one desk, two
  // shelves), and a 400 m2 office under a hall would stand nearly empty on them. A room of 90 m2 or more takes its
  // kind's programme multiplied (k = its area / 75, at most 6: the required pieces up to twice over, the optional
  // ones k times; FC.FURN holds the measures), registered beside the kind as `<kind>@k` with the kind's own aliases, so the same pieces are drawn on.
  FC.FURN = { from: 75, per: 58, max: 9, req: 2, detail: 0.5 };
  function kindFor(R) {
    var U = FC.FURN, a = SA.polyArea(R.poly), k = a < U.from ? 1 : Math.max(2, Math.min(U.max, Math.round(a / U.per)));
    if (k === 1) return R.kind;
    var key = R.kind + '@' + k;
    if (!IX.PROGRAMS[key]) {
      var P0 = IX.PROGRAMS[R.kind] || IX.DEFAULT_PROGRAM;
      IX.PROGRAMS[key] = { require: P0.require.map(function (q) { var o = {}; for (var f in q) o[f] = q[f]; o.n = (q.n == null ? 1 : q.n) * Math.min(k, FC.FURN.req); return o; }),
        optional: P0.optional.map(function (g) { var o = {}; for (var f in g) o[f] = g[f]; o.max = (g.max == null ? 1 : g.max) * k; return o; }), extra: P0.extra };
      IX.KIND_ALIAS[key] = [R.kind].concat(IX.KIND_ALIAS[R.kind] || []);
    }
    return key;
  }
  // the placer's plan for one room: ROOM() registers it with kits/interiors (once: it throws on a second id), the
  // furnisher places from the Eternian pieces first, IX.audit proves every piece reachable; each placement becomes a
  // KFURN record (and through it a core/tags record). A large room is furnished on a coarser walk grid.
  FC.furnish = function (R) {
    var I = FC.INT, S = I.stats;
    if (I.cache[R.id]) return I.cache[R.id];
    var t0 = Date.now(), out = { R: R, room: null, plan: null, audit: null, recs: [], error: null };
    if (R.furnish === false || R.roof) return (I.cache[R.id] = out);
    try {
      var ar = SA.polyArea(R.poly), big = ar > 150, huge = ar > 600;
      out.room = ROOM({ building: R.building, kind: kindFor(R), poly: R.poly, y: R.y, h: R.h, doors: R.doors, windows: R.windows, culture: R.culture, wealth: R.wealth, id: R.id, seed: R.seed, level: R.level, fixtures: R.fixtures || [] });
      out.plan = furnishRoom(out.room, I.adapter, { seed: R.seed, cell: huge ? 0.3 : big ? 0.2 : 0.1, nbr: big ? 4 : 8, backtrack: 12 });
      out.audit = IX.audit(out.room, out.plan, I.adapter);
      out.plan.placements.forEach(function (p) {
        var rec = I.pass.place(p.key, p.x, p.y, p.z, p.ry, { v: p.variant | 0, setting: 'indoor', room: R.id }, null, { building: R.building, room: R.id });
        if (rec) out.recs.push(rec);
        if (p.culture === 'eternian') S.own++;
      });
      // what the plan dresses a dais with: fixed places, the same records as the furnisher's
      out.dress = (R.dress || []).map(function (p) {
        var q = { key: p.key, x: p.x, y: R.y + p.y, z: p.z, ry: p.ry, variant: 0, seed: R.seed, culture: 'eternian' };
        var rec = I.pass.place(q.key, q.x, q.y, q.z, q.ry, { v: 0, setting: 'indoor', room: R.id }, null, { building: R.building, room: R.id });
        if (rec) out.recs.push(rec);
        S.own++; S.pieces++; S.dress = (S.dress || 0) + 1;
        return q;
      });
      S.pieces += out.plan.placements.length;
      S.missing += (out.plan.report.missing || []).length;
      S.fallbacks += (out.plan.report.fallbacks || []).length;
      if (!out.audit.ok) S.auditFails++;
    } catch (e) {
      out.error = String(e && e.message || e);
      S.errors.push(R.id + ': ' + out.error);
    }
    S.furnished++;
    S.ms += Date.now() - t0;
    return (I.cache[R.id] = out);
  };
  FC.furnishAll = function () { FC.INT.rooms.forEach(FC.furnish); return FC.INT.stats; };

  // ROOFS OFF IS A PLAN CUT, ONE STOREY AT A TIME. Every room is drawn whole: its floor, its walls to the ceiling with a
  // gap for each door, the doorway's jambs, threshold and soffit through the wall's depth, its ceiling, its stair. What is
  // above the cut (CUT over the floor) goes in buckets marked `up`, hidden while the roofs are off; what only the cut
  // shows goes in buckets marked `cut`: the building's footprint at the cut, solid and dark where no room is (its walls'
  // depth), the faces of that solid down to the court, and the tiers under a storey as blocks. The as-built probe
  // (tools/asbuilt) reads the rooms whole: `up` shown, `cut` hidden, the shells on.
  // The rooms of a court are drawn in bands, one mesh set per (storey, the building's top storey): at storey N a
  // building shows its storey min(N, its top), so a low range beside a tall hall stays open at its own top floor.
  var CUT = 2.0, K = FC.ROOM, CAPC = [0.62, 0.6, 0.58];
  function bandOf(I, R) { return 'L' + R.level + 'T' + I.top[R.building]; }
  function inward(P, a, b) {
    var L = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1, nx = -(b[1] - a[1]) / L, nz = (b[0] - a[0]) / L, mx = (a[0] + b[0]) / 2, mz = (a[1] + b[1]) / 2;
    return SA.inPoly(mx + nx * 0.2, mz + nz * 0.2, P) ? [nx, nz] : [-nx, -nz];
  }
  // a wall of a room from a to b, facing in (n): cut for its doors, an alabaster pane in each window
  function wall(B, R, a, b, n, col) {
    var L = Math.hypot(b[0] - a[0], b[1] - a[1]), ux = (b[0] - a[0]) / L, uz = (b[1] - a[1]) / L, N = [n[0], 0, n[1]];
    var y0 = R.y, yc = R.y + Math.min(CUT, R.h), y1 = R.y + R.h, yd = R.y + Math.min(K.doorH, R.h - 0.2), tt = 0, gaps = [];
    function q(name, t0, t1, ya, yb, off, opt) {
      if (t1 - t0 < 0.02 || yb - ya < 0.02) return;
      var x0 = a[0] + ux * t0 + n[0] * off, z0 = a[1] + uz * t0 + n[1] * off, x1 = a[0] + ux * t1 + n[0] * off, z1 = a[1] + uz * t1 + n[1] * off;
      B.face(name, [[x0, ya, z0], [x1, ya, z1], [x1, yb, z1], [x0, yb, z0]], N, opt);
    }
    R.doors.forEach(function (d) {
      var t = (d.at[0] - a[0]) * ux + (d.at[1] - a[1]) * uz, off = Math.abs((d.at[0] - a[0]) * -uz + (d.at[1] - a[1]) * ux);
      if (off < 0.08 && t > 0 && t < L) gaps.push([Math.max(0.02, t - d.w / 2), Math.min(L - 0.02, t + d.w / 2)]);
    });
    gaps.sort(function (p, g) { return p[0] - g[0]; });
    var o = { uv: 3, col: col }, ou = { uv: 3, col: [col[0] * 0.94, col[1] * 0.94, col[2] * 0.94] };
    gaps.forEach(function (g) {
      q('white', tt, g[0], y0, yc, 0, o); q('white.up', tt, g[0], yc, y1, 0, ou);
      q('white.up', g[0], g[1], yd, y1, 0, ou);
      tt = Math.max(tt, g[1]);
    });
    q('white', tt, L, y0, yc, 0, o); q('white.up', tt, L, yc, y1, 0, ou);
    R.windows.forEach(function (w) {
      var t = (w.at[0] - a[0]) * ux + (w.at[1] - a[1]) * uz, off = Math.abs((w.at[0] - a[0]) * -uz + (w.at[1] - a[1]) * ux);
      if (off >= 0.08 || t <= 0 || t >= L) return;
      var ya = y0 + w.sill, yb = y0 + Math.min(w.sill + w.h, R.h - 0.2);
      q('alab', t - w.w / 2, t + w.w / 2, ya, Math.min(yb, yc), 0.04); q('alab.up', t - w.w / 2, t + w.w / 2, Math.max(ya, yc), yb, 0.04);
    });
  }
  // a doorway through the wall's depth (drawn once, by the room that leads): its two jambs, its threshold, its soffit
  function passage(B, R, d) {
    var n = d.n, ux = -n[1], uz = n[0], hw = d.w / 2, g = d.gap, y0 = R.y, yc = y0 + CUT, yd = y0 + Math.min(K.doorH, R.h - 0.2), o = { uv: 2, col: [0.9, 0.86, 0.78] };
    if (!(g > 0.02)) return;
    [-1, 1].forEach(function (sd) {
      var x = d.at[0] + ux * hw * sd, z = d.at[1] + uz * hw * sd, N = [-ux * sd, 0, -uz * sd];
      B.face('whiteDeep', [[x, y0, z], [x + n[0] * g, y0, z + n[1] * g], [x + n[0] * g, yc, z + n[1] * g], [x, yc, z]], N, o);
      B.face('whiteDeep.up', [[x, yc, z], [x + n[0] * g, yc, z + n[1] * g], [x + n[0] * g, yd, z + n[1] * g], [x, yd, z]], N, o);
    });
    var A0 = [d.at[0] - ux * hw, d.at[1] - uz * hw], A1 = [d.at[0] + ux * hw, d.at[1] + uz * hw];
    var quad = function (y) { return [[A0[0], y, A0[1]], [A1[0], y, A1[1]], [A1[0] + n[0] * g, y, A1[1] + n[1] * g], [A0[0] + n[0] * g, y, A0[1] + n[1] * g]]; };
    B.face('bronze', quad(y0), [0, 1, 0], { uv: 1.6 });
    B.face('whiteDeep.up', quad(yd), [0, -1, 0], o);
  }
  // the doorway's plan: a hole in the cut face, 2 cm short of each wall line (the triangulator wants its holes apart)
  function passageHole(d) {
    var n = d.n, ux = -n[1], uz = n[0], hw = d.w / 2, e = 0.02, g = d.gap - e;
    if (!(d.gap > 0.1)) return null;
    return [[d.at[0] - ux * hw + n[0] * e, d.at[1] - uz * hw + n[1] * e], [d.at[0] + ux * hw + n[0] * e, d.at[1] + uz * hw + n[1] * e],
      [d.at[0] + ux * hw + n[0] * g, d.at[1] + uz * hw + n[1] * g], [d.at[0] - ux * hw + n[0] * g, d.at[1] - uz * hw + n[1] * g]];
  }
  // a box on the floor frame of a fixture, split at the cut: below it in `name`, above it in `name.up`
  function splitBox(B, name, R, x, z, yaw, w, d, ya, yb, opt) {
    var yc = R.y + CUT;
    if (Math.min(yb, yc) - ya > 0.01) B.obox(name, x, (ya + Math.min(yb, yc)) / 2, z, yaw, w, Math.min(yb, yc) - ya, d, opt);
    if (yb - Math.max(ya, yc) > 0.01) B.obox(name + '.up', x, (Math.max(ya, yc) + yb) / 2, z, yaw, w, yb - Math.max(ya, yc), d, opt);
  }
  // a room's fixture: a column (a six-sided shaft on a bronze foot), a dais (two steps, a gilt edge), a stair's flight
  // (it climbs from its front to its back, to the ceiling), the well it comes up in (a dark opening and its rail)
  function fixture(B, R, f) {
    var yaw = -f.ry, i, c = Math.cos(f.ry), sn = Math.sin(f.ry);
    var at = function (lx, lz) { return [f.x + c * lx + sn * lz, f.z - sn * lx + c * lz]; };
    if (f.kind === 'dais') {
      B.obox('whiteDeep', f.x, R.y + f.h / 4, f.z, yaw, f.w, f.h / 2, f.d, { uv: 2.4 });
      B.obox('white', f.x, R.y + f.h * 0.75, f.z, yaw, f.w - 1.1, f.h / 2, f.d - 1.1, { uv: 2.4 });
      B.obox('trim', f.x, R.y + f.h - 0.04, f.z, yaw, f.w - 1.0, 0.06, f.d - 1.0, { uv: 1.2 });
      B.obox('white', f.x, R.y + f.h + 0.005, f.z, yaw, f.w - 1.3, 0.05, f.d - 1.3, { uv: 2.4, col: [0.96, 0.9, 0.78] });
      return;
    }
    if (f.kind === 'stair' || f.kind === 'ladder') {
      var n = f.kind === 'ladder' ? 1 : 14, top = R.h, run = f.d / n;
      if (f.kind === 'ladder') { splitBox(B, 'bronze', R, f.x, f.z, yaw, 0.6, 0.12, R.y, R.y + top, { uv: 1.2 }); return; }
      for (i = 0; i < n; i++) {
        var p = at(0, f.d / 2 - (i + 0.5) * run);
        splitBox(B, 'whiteDeep', R, p[0], p[1], yaw, f.w, run, R.y, R.y + top * (i + 1) / n, { uv: 2, col: [0.86, 0.82, 0.74], bottom: false });
      }
      return;
    }
    if (f.kind === 'stairwell' || f.kind === 'hatch') {
      var cnr = [at(-f.w / 2, -f.d / 2), at(f.w / 2, -f.d / 2), at(f.w / 2, f.d / 2), at(-f.w / 2, f.d / 2)];
      B.face('stone', cnr.map(function (q) { return [q[0], R.y + 0.012, q[1]]; }), [0, 1, 0], { uv: 6, col: [0.3, 0.29, 0.28] });
      // a rail on the three sides that are not the landing (the well's front)
      [[cnr[0], cnr[1]], [cnr[1], cnr[2]], [cnr[3], cnr[0]]].forEach(function (e) {
        B.beam('bronze', [e[0][0], R.y + 0.95, e[0][1]], [e[1][0], R.y + 0.95, e[1][1]], 0.08, 0.08);
        B.beam('bronze', [e[0][0], R.y, e[0][1]], [e[0][0], R.y + 0.95, e[0][1]], 0.08, 0.08);
      });
      return;
    }
    var r = f.w / 2, ring = [], foot = [], yc = R.y + Math.min(CUT, R.h), y1 = R.y + R.h;
    for (i = 0; i < 6; i++) {
      var a = f.ry + i * Math.PI / 3;
      ring.push([f.x + r * Math.cos(a), f.z + r * Math.sin(a)]);
      foot.push([f.x + r * 1.22 * Math.cos(a), f.z + r * 1.22 * Math.sin(a)]);
    }
    for (i = 0; i < 6; i++) {
      var p0 = ring[i], q0 = ring[(i + 1) % 6], g = foot[i], k = foot[(i + 1) % 6], N = [p0[0] + q0[0] - 2 * f.x, 0, p0[1] + q0[1] - 2 * f.z];
      B.face('white', [[p0[0], R.y + 0.35, p0[1]], [q0[0], R.y + 0.35, q0[1]], [q0[0], yc, q0[1]], [p0[0], yc, p0[1]]], N, { uv: 1.6 });
      B.face('white.up', [[p0[0], yc, p0[1]], [q0[0], yc, q0[1]], [q0[0], y1, q0[1]], [p0[0], y1, p0[1]]], N, { uv: 1.6 });
      B.face('bronze', [[g[0], R.y, g[1]], [k[0], R.y, k[1]], [q0[0], R.y + 0.35, q0[1]], [p0[0], R.y + 0.35, p0[1]]], N, { uv: 1.2 });
    }
    B.fan('stone.cut', ring, f.x, f.z, yc, { uv: 6, col: CAPC });
  }

  var FLOOR_COL = { e0: [0.74, 0.86, 0.9], e1: [0.8, 0.74, 0.66], e2: [1.0, 0.95, 0.84], e3: [0.94, 0.84, 0.72], e4: [0.86, 0.87, 0.86] };
  // one room, whole
  function room(B, R) {
    var c = R.c, P = R.poly, n = P.length, fc = FLOOR_COL[R.era] || [1, 1, 1];
    if (R.roof) { B.fan('whiteDeep.up', P, c[0], c[1], R.y, { uv: 2.4, col: [0.7, 0.68, 0.64] }); return; }   // a roof space: its floor; the roof is its walls
    B.fan('whiteDeep', P, c[0], c[1], R.y, { uv: 2.4, col: R.kind === 'gallery' ? [fc[0] * 0.9, fc[1] * 0.9, fc[2] * 0.9] : fc });
    B.fan('white.up', P, c[0], c[1], R.y + R.h, { uv: 2.4, down: true, col: [0.92, 0.9, 0.86] });
    for (var i = 0; i < n; i++) wall(B, R, P[i], P[(i + 1) % n], inward(P, P[i], P[(i + 1) % n]), R.part === 'cell' ? [0.9, 0.88, 0.84] : [1, 1, 1]);
    R.doors.forEach(function (d) { if (d.lead) passage(B, R, d); });
    R.fixtures.forEach(function (x) { fixture(B, R, x); });
  }
  // a storey of a building at the cut: its footprint less its rooms and doorways (dark: the walls' depth), the faces of
  // that solid down to the court, the tiers under it as blocks, and a hall that rises through it left open
  function massOf(I, U) {
    var B = U.band.B, st = I.star[U.id], rg = I.range[U.id], tier = U.rooms[0].tier | 0, hull = st ? SA.outline(st, tier, false) : rg.rect, y = U.rooms[0].y + CUT;
    var yLow = Math.min(FC.DIM.Y.plat, (st ? st.tiers[0].y0 : rg.y0)) - 0.2, V2 = function (q) { return new THREE.Vector2(q[0], q[1]); };
    var holes = U.rooms.map(function (R) { return R.poly; });
    U.rooms.forEach(function (R) { R.doors.forEach(function (d) { var h = d.lead ? passageHole(d) : null; if (h) holes.push(h); }); });
    // a room of a lower storey that rises through this one (a great hall's chamber): open, its walls and floor seen below
    I.byB[U.id].forEach(function (R) {
      if (R.roof || R.level >= U.level || R.y + R.h < y) return;
      holes.push(R.poly);
      B.fan('whiteDeep.cut', R.poly, R.c[0], R.c[1], R.y, { uv: 2.4, col: FLOOR_COL[R.era] || [1, 1, 1] });
      for (var i = 0; i < R.poly.length; i++) {
        var a = R.poly[i], b = R.poly[(i + 1) % R.poly.length], n = inward(R.poly, a, b);
        B.face('white.cut', [[a[0], R.y, a[1]], [b[0], R.y, b[1]], [b[0], y, b[1]], [a[0], y, a[1]]], [n[0], 0, n[1]], { uv: 3 });
      }
    });
    var C = hull.map(V2), H = holes.map(function (h) { return h.map(V2); });
    if (THREE.ShapeUtils.isClockWise(C)) C.reverse();
    H.forEach(function (h) { if (!THREE.ShapeUtils.isClockWise(h)) h.reverse(); });
    var all = C.concat.apply(C, H);
    THREE.ShapeUtils.triangulateShape(C, H).forEach(function (f) {
      B.face('stone.cut', [[all[f[0]].x, y, all[f[0]].y], [all[f[1]].x, y, all[f[1]].y], [all[f[2]].x, y, all[f[2]].y]], [0, 1, 0], { uv: 6, col: CAPC });
    });
    function sides(P, ya, yb) {
      for (var i = 0; i < P.length; i++) {
        var a = P[i], b = P[(i + 1) % P.length], n = inward(P, a, b);
        B.face('wall.cut', [[a[0], ya, a[1]], [b[0], ya, b[1]], [b[0], yb, b[1]], [a[0], yb, a[1]]], [-n[0], 0, -n[1]], { uv: 3 });
      }
    }
    sides(hull, yLow, y);
    for (var j = 0; st && j < tier; j++) {
      var Pj = SA.outline(st, j, false);
      sides(Pj, yLow, st.tiers[j].y1);
      B.fan('stone.cut', Pj, st.cx, st.cz, st.tiers[j].y1, { uv: 6, col: [0.78, 0.76, 0.72] });
    }
  }

  // a court's rooms, every storey: the shells of each band (the furniture comes when a band is first shown)
  FC.drawInteriors = function (key) {
    var I = FC.INT;
    if (!I.ready || I.drawn[key] || !I.byGroup[key]) return I.drawn[key] || null;
    var bands = {}, units = {}, order = [], cells = {}, corder = [], CS = FC.LOD.cell, G = new THREE.Group(), tris = 0;
    G.name = 'fc.int.' + key;
    I.byGroup[key].forEach(function (R) {
      var bk = bandOf(I, R), uk = R.building + '@' + R.level;
      var bd = bands[bk] || (bands[bk] = { key: bk, level: R.level, top: I.top[R.building], B: SA.builder(), rooms: [], g: null, furn: false, pieces: 0, furnTris: 0 });
      bd.rooms.push(R);
      if (!R.roof) { if (!units[uk]) { units[uk] = { key: uk, id: R.building, level: R.level, band: bd, rooms: [] }; order.push(uk); } units[uk].rooms.push(R); }
      if (!R.roof && R.furnish !== false) {
        var ck = uk + '#' + Math.floor(R.c[0] / CS) + ',' + Math.floor(R.c[1] / CS);
        if (!cells[ck]) { cells[ck] = { key: ck, unit: uk, level: R.level, band: bd, rooms: [], big: null, small: null, lod: 0 }; corder.push(ck); }
        cells[ck].rooms.push(R);
      }
      room(bd.B, R);
    });
    order.forEach(function (uk) { massOf(I, units[uk]); });
    corder.forEach(function (ck) {
      var u = cells[ck], x0 = 1e9, x1 = -1e9, z0 = 1e9, z1 = -1e9;
      u.rooms.forEach(function (R) { R.poly.forEach(function (q) { x0 = Math.min(x0, q[0]); x1 = Math.max(x1, q[0]); z0 = Math.min(z0, q[1]); z1 = Math.max(z1, q[1]); }); });
      u.c = [(x0 + x1) / 2, (z0 + z1) / 2]; u.r = Math.hypot(x1 - x0, z1 - z0) / 2; u.y = u.rooms[0].y;
    });
    Object.keys(bands).forEach(function (bk) {
      var bd = bands[bk], g = FC.finish(bd.B, 'fc.int.' + key + '.' + bk, 'Rooms', null);
      g.traverse(function (o) {
        if (!o.isMesh) return;
        o.userData.interior = true; o.userData.decor = true; o.userData.probeSkip = true;
        if (o.userData.cut) o.userData.cutOnly = true;
        else if (!/\.alab(\.up)?$/.test(o.name)) o.userData.shell = true;
        if (o.userData.up) { o.userData.ceiling = true; o.visible = false; }
      });
      tris += g.userData.tris;
      bd.g = g; bd.B = null;
      g.visible = false;
      G.add(g);
    });
    G.userData = { key: key, rooms: I.byGroup[key].length, buildings: Object.keys(units).length, bands: Object.keys(bands).length, shellTris: tris };
    I.root.add(G);
    return (I.drawn[key] = { key: key, G: G, bands: bands, units: units, order: order, cells: cells, corder: corder });
  };
  // FURNITURE BY DISTANCE (owner, 2026-12-08: "we can implement LOD, dont need to render stuff that's far away behind
  // walls"). A storey's furnished rooms are gathered into cells of the plan (`cell` m square, by the room's middle, one
  // building at a time); a cell's large pieces (what reads from over the court: desks, benches of work, beds, tables) are one
  // catalogue batch and its small pieces a second, each built the first time the camera comes within its range and
  // hidden beyond it. The ranges are from the camera to the cell's nearest edge, m: `all` every piece, `big` the large
  // ones only, nothing past it; `lowAll` and `lowBig` while the eye is under `eye` m over the storey's floor (a walker in
  // the court sees over a 2 m cut into the nearest rooms only: what is far is behind walls); `hyst` keeps a cell on a
  // little past the range it came on at; `ms` is what one tick may spend building while the camera is free (a preset
  // view builds what it shows at once). three.js culls each cell's batch against the view on its own.
  FC.LOD = { cell: 36, all: 140, big: 360, lowAll: 55, lowBig: 110, eye: 9, hyst: 1.12, ms: 28, bigFloor: 1.0, bigTall: 2.2, bigWide: 2.0 };
  FC.lodBig = function (p) { var U = FC.LOD; return !p.host && (p.w * p.d >= U.bigFloor || p.h >= U.bigTall || p.w >= U.bigWide); };
  function batchOf(u, which) {
    var g = new THREE.Group(), Bf = KF.batch({ indexed: true }), ft = 0, n = 0;
    g.name = 'fc.int.' + which + '.' + u.key;
    KF.setDetail(FC.FURN.detail);
    u.rooms.forEach(function (R) {
      var f = FC.furnish(R);
      if (!f || !f.plan) return;
      f.plan.placements.concat(f.dress || []).forEach(function (p) {
        if (FC.lodBig(p) !== (which === 'big')) return;
        Bf.place(p.key, p.x, p.y + 0.02, p.z, p.ry, { variant: p.variant | 0, seed: p.seed == null ? R.seed : p.seed, wealth: R.wealth, setting: 'indoor' });
        n++;
      });
    });
    if (n) Bf.flush(g);
    g.traverse(function (o) {
      if (!o.isMesh) return;
      o.userData.interior = true; o.userData.decor = true; o.userData.probeSkip = true; o.userData.furniture = true; o.userData.lod = which;
      KFURN.linearColours(o.geometry);
      ft += (o.geometry.index ? o.geometry.index.count : o.geometry.attributes.position.count) / 3;
    });
    u.band.g.add(g);
    return { g: g, pieces: n, tris: Math.round(ft) };
  }
  // what a cell shows from a point: 2 every piece, 1 its large pieces, 0 nothing
  FC.lodOf = function (u, p, was) {
    var U = FC.LOD, d = Math.max(0, Math.hypot(p[0] - u.c[0], p[1] - (u.y + 1), p[2] - u.c[1]) - u.r), low = p[1] < u.y + U.eye;
    return d < (low ? U.lowAll : U.all) * (was >= 2 ? U.hyst : 1) ? 2 : d < (low ? U.lowBig : U.big) * (was >= 1 ? U.hyst : 1) ? 1 : 0;
  };
  // the court's cells set to what the point `at` ([x, y, z]; the camera when not given) should see, the nearest built
  // first; `ms` the time it may spend building (none: everything in range now); opt.all: every cell of the storey whole
  FC.interiorsLod = function (at, ms, opt) {
    var I = FC.INT, D = I.drawn[I.key], t0 = Date.now(), todo = [], left = 0;
    if (!D || !I.on) return 0;
    var p = at || [camera.position.x, camera.position.y, camera.position.z];
    D.corder.forEach(function (ck) {
      var u = D.cells[ck];
      if (!u.band.g.visible) return;
      u.lod = (opt && opt.all) || u.unit === I.hold ? 2 : FC.lodOf(u, p, opt && opt.fresh ? 0 : u.lod);
      u.d = Math.hypot(p[0] - u.c[0], p[2] - u.c[1]);
      if (u.big) u.big.g.visible = u.lod >= 1;
      if (u.small) u.small.g.visible = u.lod >= 2;
      if ((u.lod >= 1 && !u.big) || (u.lod >= 2 && !u.small)) todo.push(u);
    });
    todo.sort(function (a, b) { return a.d - b.d; });
    todo.forEach(function (u) {
      if (ms != null && Date.now() - t0 > ms) { left++; return; }
      if (!u.big) u.big = batchOf(u, 'big');
      if (u.lod >= 2 && !u.small) u.small = batchOf(u, 'small');
    });
    return (I.lodLeft = left);
  };
  // what a court shows now: its rooms in the bands that are on, and the pieces and triangles of the cells in range
  FC.interiorStats = function (key) {
    var D = FC.INT.drawn[key], o = { key: key, storey: FC.INT.storey, rooms: 0, pieces: 0, furnTris: 0, shellTris: D ? D.G.userData.shellTris : 0, bands: 0, buildings: D ? D.G.userData.buildings : 0, cells: 0, shown: 0, whole: 0 };
    if (!D) return o;
    Object.keys(D.bands).forEach(function (bk) { var bd = D.bands[bk]; if (!bd.g.visible) return; o.bands++; o.rooms += bd.rooms.filter(function (R) { return !R.roof; }).length; });
    D.corder.forEach(function (ck) {
      var u = D.cells[ck];
      if (!u.band.g.visible) return;
      o.cells++;
      if (u.big && u.big.g.visible) { o.shown++; o.pieces += u.big.pieces; o.furnTris += u.big.tris; }
      if (u.small && u.small.g.visible) { o.whole++; o.pieces += u.small.pieces; o.furnTris += u.small.tris; }
    });
    return o;
  };

  // the court (or the islands) nearest a point of the ground
  FC.interiorKeyAt = function (x, z) {
    var I = FC.INT, plan = I.plan, best = 'islands', bd = Math.hypot(x, z) < plan.sanctum.RP + 140 ? 0 : 1e9;
    if (bd === 0 && Math.hypot(x, z) > 60) return 'islands';
    plan.points.forEach(function (pt) { var d = Math.hypot(x - pt.court.c[0], z - pt.court.c[1]); if (d < bd) { bd = d; best = pt.code; } });
    return best;
  };
  // roofs off (the style groups hidden, the rooms shown, cut at one storey), or back on; `key` a court's code, 'islands',
  // or none for the court the camera looks at; `storey` 0 the ground (kept when not given). One court's rooms are shown
  // at a time; its furniture comes by distance (FC.LOD) on the ticks that follow
  FC.setInteriors = function (on, key, storey) {
    var I = FC.INT;
    if (!I.ready) return false;
    I.on = !!on; I.hold = null;
    FC.STAGE.styles.forEach(function (k) { FC.STAGE.groups[k].visible = !I.on; });
    I.root.visible = I.on;
    if (!I.on) return false;
    if (storey != null) I.storey = Math.max(0, Math.min(I.levels - 1, storey | 0));
    I.key = key || FC.interiorKeyAt(I.target ? I.target[0] : 0, I.target ? I.target[1] : 600);
    var D = FC.drawInteriors(I.key);
    Object.keys(I.drawn).forEach(function (k) { I.drawn[k].G.visible = k === I.key; });
    Object.keys(D.bands).forEach(function (bk) {
      var bd = D.bands[bk], show = bd.level === Math.min(I.storey, bd.top);
      bd.g.visible = show;
      if (!show) return;
      bd.g.traverse(function (o) { if (o.userData.up) o.visible = false; else if (o.userData.cutOnly || o.userData.furniture) o.visible = true; });
    });
    last = 0;
    if (!I.pinned) FC.interiorsLod(null, FC.LOD.ms);
    return true;
  };
  // while the roofs are off: the court the camera looks at (where its axis meets the platform), a few times a second
  var V = null, last = 0;
  FC.interiorsTick = function () {
    var I = FC.INT, now = Date.now();
    if (!I.ready || !I.on || now - last < (I.lodLeft ? 0 : 250)) return;
    last = now;
    // a preset view (pinned) keeps its court and builds what it shows at once; a free camera a few units a tick
    if (I.pinned) { FC.interiorsLod(null, null); return; }
    V = V || new THREE.Vector3();
    camera.getWorldDirection(V);
    var p = camera.position, t = V.y < -0.05 ? (p.y - FC.DIM.Y.plat) / -V.y : 200;
    I.target = [p.x + V.x * t, p.z + V.z * t];
    var k = FC.interiorKeyAt(I.target[0], I.target[1]);
    if (k !== I.key) FC.setInteriors(true, k);
    else FC.interiorsLod(null, FC.LOD.ms);
  };
  // the room under a point of the ground on a storey (the ground when not given; or the one that holds the height y), and what the furnisher put in it
  FC.roomAt = function (x, z, level, y) {
    var L = FC.INT.rooms, lv = level | 0;
    for (var i = 0; i < L.length; i++) {
      var R = L[i];
      if (R.roof || (y == null ? R.level !== lv : y < R.y - 0.6 || y > R.y + R.h + 0.1)) continue;
      if (Math.hypot(x - R.c[0], z - R.c[1]) < 60 && SA.inPoly(x, z, R.poly)) return R;
    }
    return null;
  };

  // ---- for tools/asbuilt (adapters/forbidden-city.js): the page as the as-built probe reads it
  FC.asbuilt = function () {
    var I = FC.INT, order = Object.keys(I.byB), units = [], rooms = [];
    order.forEach(function (id) {
      var st = I.star[id], rg = I.range[id], hull = st ? SA.outline(st, 0, false) : rg.rect, x0 = 1e9, x1 = -1e9, z0 = 1e9, z1 = -1e9, ys = {};
      hull.forEach(function (q) { x0 = Math.min(x0, q[0]); x1 = Math.max(x1, q[0]); z0 = Math.min(z0, q[1]); z1 = Math.max(z1, q[1]); });
      I.byB[id].forEach(function (R) { if (!R.roof) ys[R.y] = R.level; });
      units.push({ id: id, name: (st || rg).name || id, rect: { x0: x0 - 3, x1: x1 + 3, z0: z0 - 3, z1: z1 + 3 },
        levels: Object.keys(ys).map(Number).sort(function (a, b) { return a - b; }).map(function (y, i) { return { y: y, name: i ? 'storey ' + (i + 1) : 'ground' }; }) });
    });
    I.rooms.forEach(function (R) {
      rooms.push({ id: R.id, name: R.name, use: R.kind, building: R.building, unit: R.building, drawn: true, y: R.y, h: R.h,
        poly: R.poly, circle: null, box: null, area: Math.round(SA.polyArea(R.poly) * 10) / 10, furnish: R.furnish !== false && !R.roof, outdoor: false, roof: !!R.roof, stair: false, storey: R.level,
        noCeil: !!R.roof, tall: !!R.tall, links: R.links,
        doors: R.doors.map(function (d, j) {
          var out = d.to === 'street';
          return { id: R.id + '>' + (out ? 'out' : String(d.to).split('.room.').pop()) + (j ? '#' + j : ''), x: d.at[0], z: d.at[1], w: d.w, to: out ? 'outside' : d.to, out: out, gap: d.gap == null ? 0 : d.gap };
        }) });
    });
    // WHAT IS NOT A ROOM BUT IS NOT A FINDING EITHER, said as records the probe claims space by and never checks (`drawn`
    // false): the strip under each building's eaves (outdoors: a doorstep under a roof's overhang is not a room no one
    // recorded), the solid core of each thick wall and each gatehouse (masonry: they are drawn as their faces), and the
    // slab between two storeys
    var solid = function (id, name, use, unit, poly, y, h) {
      rooms.push({ id: id, name: name, use: use, building: unit, unit: unit, drawn: false, y: y, h: h, poly: poly, circle: null, box: null, area: 0, furnish: false, outdoor: true, roof: true, stair: false,
        storey: 0, noCeil: true, links: [], doors: [] });
    };
    // the slab between a storey's ceilings and the floor over them, over the building's whole outline (the ceilings are
    // drawn room by room: over a wall's line the slab is not drawn)
    order.forEach(function (id) {
      var st = I.star[id], rg = I.range[id], tops = {};
      I.byB[id].forEach(function (R) { if (!R.roof && !R.tall) tops[R.level] = { y: Math.max(tops[R.level] ? tops[R.level].y : -1e9, R.y + R.h), tier: R.tier | 0 }; });
      Object.keys(tops).forEach(function (lv) { solid(id + '.slab.' + lv, 'the floor slab', 'solid', id, st ? SA.outline(st, tops[lv].tier, false) : rg.rect, tops[lv].y + 0.07, 0.28); });
    });
    // the walls' cores, none laid over another: an end that would run into a wall already laid is drawn back to its face
    var hard = [], laid = [], near = function (q, c) {
      var dx = c.b[0] - c.a[0], dz = c.b[1] - c.a[1], t = Math.max(0, Math.min(1, ((q[0] - c.a[0]) * dx + (q[1] - c.a[1]) * dz) / Math.max(1e-9, dx * dx + dz * dz)));
      return Math.hypot(q[0] - c.a[0] - dx * t, q[1] - c.a[1] - dz * t) < c.t / 2 + 0.03;
    };
    I.plan.walls.slice().sort(function (p, q) { return (p.kind === 'outer' ? 0 : 1) - (q.kind === 'outer' ? 0 : 1); }).forEach(function (w) {
      if (!(w.t >= 2)) return;
      var L = Math.hypot(w.b[0] - w.a[0], w.b[1] - w.a[1]), ux = (w.b[0] - w.a[0]) / L, uz = (w.b[1] - w.a[1]) / L, nx = -uz * w.t / 2, nz = ux * w.t / 2, y0 = FC.DIM.Y.plat;
      var at = function (t) { return [w.a[0] + ux * t, w.a[1] + uz * t]; };
      var hits = function (t) { var q = at(t); return laid.some(function (c) { return near(q, c) || near([q[0] + nx, q[1] + nz], c) || near([q[0] - nx, q[1] - nz], c); }); };
      var seg = function (t0, t1, tag) {
        for (var i = 0; i < 80 && t0 < t1 - 1 && hits(t0); i++) t0 += 0.25;
        for (i = 0; i < 80 && t1 > t0 + 1 && hits(t1); i++) t1 -= 0.25;
        if (t1 - t0 < 1.2) return;
        var a = at(t0), b = at(t1);
        solid(w.id + '.core' + tag, w.name + ', its core', 'solid', units[0].id, [[a[0] + nx, a[1] + nz], [b[0] + nx, b[1] + nz], [b[0] - nx, b[1] - nz], [a[0] - nx, a[1] - nz]], y0 - 2, w.h + 2.5);
        laid.push({ a: a, b: b, t: w.t }); hard.push(rooms[rooms.length - 1].poly);
      };
      if (w.door > 0) { seg(0, L / 2 - w.door / 2, '.a'); seg(L / 2 + w.door / 2, L, '.b'); } else seg(0, L, '');
    });
    // a gatehouse is its two piers and the mass over its arch (drawn as their faces; the passage is the court's ground)
    I.plan.gates.forEach(function (g) {
      var dx = Math.cos(g.th), dz = Math.sin(g.th), wx = -dz, wz = dx, hd = g.d / 2, top = g.wall + g.rise;
      var box = function (tag, x0, x1, y, h) {
        var q = function (u, v) { return [g.x + wx * u + dx * v, g.z + wz * u + dz * v]; };
        solid(g.id + '.' + tag, g.name + ', its ' + (tag === 'head' ? 'head over the arch' : 'pier'), 'solid', units[0].id, [q(x0, -hd), q(x1, -hd), q(x1, hd), q(x0, hd)], y, h);
        if (tag !== 'head') hard.push(rooms[rooms.length - 1].poly);
      };
      box('pier.a', -g.w / 2, -g.archW / 2, g.y0 - 0.5, top + 0.5);
      box('pier.b', g.archW / 2, g.w / 2, g.y0 - 0.5, top + 0.5);
      box('head', -g.archW / 2, g.archW / 2, g.y0 + g.archH, top - g.archH);
    });
    // under the eaves: a ring round the outline, each side as deep as the eaves (d) or as the masonry beside it lets it be
    var free = function (x, z) { return !hard.some(function (H) { return SA.inPoly(x, z, H); }); };
    var ringOf = function (P, d) {
      var n = P.length, c = centroid(P), N = [], D = [], O = [], i, j;
      for (i = 0; i < n; i++) {
        var a = P[i], b = P[(i + 1) % n], L = Math.hypot(b[0] - a[0], b[1] - a[1]), nx = (b[1] - a[1]) / L, nz = -(b[0] - a[0]) / L, di = d;
        if (nx * ((a[0] + b[0]) / 2 - c[0]) + nz * ((a[1] + b[1]) / 2 - c[1]) < 0) { nx = -nx; nz = -nz; }
        var ok = function (dd) {
          for (var t = 0.5; t < L; t += 1) for (var e = 0.1; e <= dd + 1e-6; e += 0.2) if (!free(a[0] + (b[0] - a[0]) * t / L + nx * e, a[1] + (b[1] - a[1]) * t / L + nz * e)) return false;
          return true;
        };
        while (di > 0.01 && !ok(di)) di -= 0.25;
        N.push([nx, nz]); D.push(Math.max(0, di - 0.02));
      }
      for (i = 0; i < n; i++) { j = (i + n - 1) % n; O.push([P[i][0] + N[j][0] * D[j] + N[i][0] * D[i], P[i][1] + N[j][1] * D[j] + N[i][1] * D[i]]); }
      return O.concat([O[0], P[0]], P.slice(1).reverse(), [P[0]]);
    };
    order.forEach(function (id) {
      var st = I.star[id], rg = I.range[id];
      if (rg) solid(id + '.eaves', 'under the eaves', 'eaves', id, ringOf(rg.rect, 1.5), rg.y0 - 1.5, rg.h + 2.2);
      else st.tiers.forEach(function (t, k) {
        var P = SA.outline(st, k, false), O = FC.offsetPoly(P, -1.2);
        solid(id + '.eaves.' + k, 'under the eaves', 'eaves', id, O.concat([O[0], P[0]], P.slice(1).reverse(), [P[0]]), t.y0 - (k ? 0 : 1.5), t.y1 - t.y0 + (k ? 0.6 : 2.1));
      });
    });
    return { units: units, rooms: rooms, pieces: function (id) {
      var f = I.cache[id];
      if (!f || !f.plan) return null;
      return f.plan.placements.concat(f.dress || []).map(function (p) { return { key: p.key, x: p.x, y: p.y, z: p.z, ry: p.ry }; });
    } };
  };
  // the floor a piece of a kind may stand alone on, m2 (the as-built `sparse` check): a great hall's chamber is kept open
  // on purpose (a floor for a court to stand on), a roof space and a gallery hold nothing
  FC.SPARSE = { fc_audience: 16, fc_shrine: 16, antechamber: 16, living: 14, school: 12, dormitory: 9, barracks: 10, bedroom: 12 };
  FC.asbuiltSparse = function (r) { return r.tall || r.roof ? null : FC.SPARSE[r.use] == null ? 11 : FC.SPARSE[r.use]; };
  // every room furnished (records) and every shell drawn whole, the roofs on: what stands
  FC.asbuiltPrepare = function () {
    var I = FC.INT;
    FC.furnishAll();
    FC.STAGE.styles.forEach(function (k) { FC.STAGE.groups[k].visible = true; });
    I.root.visible = true;
    I.on = false; I.pinned = true;
    Object.keys(I.byGroup).forEach(function (k) {
      var D = FC.drawInteriors(k);
      D.G.visible = true;
      Object.keys(D.bands).forEach(function (bk) { D.bands[bk].g.visible = true; D.bands[bk].g.traverse(function (o) { if (o.userData.cutOnly || o.userData.furniture) o.visible = false; else if (o.userData.up) o.visible = true; }); });
    });
    scene.updateMatrixWorld(true);
    return { rooms: I.rooms.length, pieces: I.stats.pieces };
  };
  // one building's storey for the picture: its court cut at that storey
  FC.asbuiltShow = function (uid, y) {
    var I = FC.INT, L = (I.byB[uid] || []).filter(function (q) { return !q.roof && Math.abs(q.y - y) < 0.01; })[0];
    if (!L) return;
    I.pinned = true;
    FC.setInteriors(true, L.g, L.level);
    // the picture's building whole, whatever the camera's height
    I.hold = uid + '@' + L.level;
    FC.interiorsLod(null, null);
  };
})();
