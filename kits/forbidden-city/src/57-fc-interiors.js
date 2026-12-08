// ================================================================= FORBIDDEN CITY — interiors and furniture  [draw]
// The rooms of 42c-fc-rooms.js furnished from the catalogue's Eternian pieces (kits/catalog, bundled as
// KratorFurniture) by the shared placer (kits/interiors, bundled as KratorInteriors: ROOM, furnishRoom, IX.audit),
// every piece a core/furnish record (KFURN) and a core/tags record before it is drawn.
//   at load        FC.initInteriors: the room records, each registered in core/tags as a part of its building
//   on demand      FC.furnish(room): the placer's plan for one room, cached; a pure function of the room's record
//                  (its id, shape and seed), so furnishing a court late gives what furnishing it at load would have
//   on demand      FC.drawInteriors(group key): a court's rooms (floors, inward-facing walls with their door gaps,
//                  window panes) and their furniture in one catalogue batch
//   the control    FC.setInteriors(on): the roofs come off (the star and range shells are hidden) and the rooms of
//                  the court the camera looks at are drawn; the others as the camera reaches them
// The walls face inward only, so from above the near wall of a room is culled and the far wall shows: a doll's house.
(function () {
  'use strict';
  var IX = typeof KratorInteriors !== 'undefined' ? KratorInteriors : null, KF = typeof KratorFurniture !== 'undefined' ? KratorFurniture : null;
  var F = '57-fc-interiors.js';
  FC.INT = { ready: false, on: false, rooms: [], byGroup: {}, cache: {}, drawn: {}, adapter: null, pass: null, root: null,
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
    I.rooms = FC.rooms(plan);
    I.plan = plan;
    I.rooms.forEach(function (R) {
      var g = groupOf(plan, R), c = centroid(R.poly);
      (I.byGroup[g] = I.byGroup[g] || []).push(R);
      R.c = c;
      TAGS.add({ 'class': 'part', kind: 'room', key: R.id, name: R.kind.replace(/^et_/, '').replace(/_/g, ' ') + ' (' + R.building.replace(/^fc\./, '') + ')', at: [c[0], R.y, c[1]],
        size: [Math.sqrt(SA.polyArea(R.poly)), Math.sqrt(SA.polyArea(R.poly)), R.h],
        tags: { culture: 'eternian', room: R.kind, building: R.building, part: R.part, level: 0, stratum: R.era, wealth: R.wealth }, frag: F });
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

  // the placer's plan for one room: ROOM() registers it with kits/interiors (once: it throws on a second id), the
  // furnisher places from the Eternian pieces first, IX.audit proves every piece reachable; each placement becomes a
  // KFURN record (and through it a core/tags record). A hall is furnished on a coarser walk grid: it is 600 m2.
  FC.furnish = function (R) {
    var I = FC.INT, S = I.stats;
    if (I.cache[R.id]) return I.cache[R.id];
    var t0 = Date.now(), out = { R: R, room: null, plan: null, audit: null, recs: [], error: null };
    try {
      var big = SA.polyArea(R.poly) > 150;
      out.room = ROOM({ building: R.building, kind: R.kind, poly: R.poly, y: R.y, h: R.h, doors: R.doors, windows: R.windows, culture: R.culture, wealth: R.wealth, id: R.id, seed: R.seed, level: 0, fixtures: R.fixtures || [] });
      out.plan = furnishRoom(out.room, I.adapter, { seed: R.seed, cell: big ? 0.2 : 0.1, nbr: big ? 4 : 8, backtrack: 12 });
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

  // ROOFS OFF IS A PLAN CUT. Each building is drawn as its footprint (a star's lowest tier, a range's rectangle) standing
  // solid from the court to CUT above its floor, dark on the cut face as a drawn plan is, with its rooms carved into it:
  // pale floors, white wall faces, a bronze leaf in each door, an alabaster pane in each window. What is solid in the
  // cut is the part of the ground floor that has no room yet (KNOWN_ISSUES.md), and says so honestly.
  var CUT = 2.4;
  // a wall of a room from a to b, facing in (n), with its doors' leaves and its windows' panes, to the cut
  function wall(B, R, a, b, n, col) {
    var L = Math.hypot(b[0] - a[0], b[1] - a[1]), ux = (b[0] - a[0]) / L, uz = (b[1] - a[1]) / L, y0 = R.y, y1 = R.y + CUT, N = [n[0], 0, n[1]];
    function pane(name, t, w, ya, yb, off, opt) {
      if (yb - ya < 0.05) return;
      var x0 = a[0] + ux * (t - w / 2) + n[0] * off, z0 = a[1] + uz * (t - w / 2) + n[1] * off, x1 = a[0] + ux * (t + w / 2) + n[0] * off, z1 = a[1] + uz * (t + w / 2) + n[1] * off;
      B.face(name, [[x0, ya, z0], [x1, ya, z1], [x1, yb, z1], [x0, yb, z0]], N, opt);
    }
    B.face('white', [[a[0], y0, a[1]], [b[0], y0, b[1]], [b[0], y1, b[1]], [a[0], y1, a[1]]], N, { uv: 3, col: col });
    R.doors.forEach(function (d) {
      var t = (d.at[0] - a[0]) * ux + (d.at[1] - a[1]) * uz, off = Math.abs((d.at[0] - a[0]) * -uz + (d.at[1] - a[1]) * ux);
      if (off < 0.08 && t > 0 && t < L) pane('bronze', t, Math.min(d.w, L - 0.1), y0, y0 + Math.min(2.2, CUT - 0.12), 0.05, { uv: 1.6 });
    });
    R.windows.forEach(function (w) {
      var t = (w.at[0] - a[0]) * ux + (w.at[1] - a[1]) * uz, off = Math.abs((w.at[0] - a[0]) * -uz + (w.at[1] - a[1]) * ux);
      if (off < 0.08 && t > 0 && t < L) pane('alab', t, w.w, y0 + Math.min(w.sill, CUT - 0.9), y0 + Math.min(w.sill + w.h, CUT - 0.12), 0.04);
    });
  }
  // a building's footprint, solid to the cut: its outer faces from the court up, its cut face less the rooms
  function mass(B, hull, rooms, yLow) {
    var y = rooms[0].y + CUT, V2 = function (q) { return new THREE.Vector2(q[0], q[1]); };
    var C = hull.map(V2), H = rooms.map(function (R) { return R.poly.map(V2); });
    if (THREE.ShapeUtils.isClockWise(C)) C.reverse();
    H.forEach(function (h) { if (!THREE.ShapeUtils.isClockWise(h)) h.reverse(); });
    var all = C.concat.apply(C, H);
    THREE.ShapeUtils.triangulateShape(C, H).forEach(function (f) {
      B.face('stone', [[all[f[0]].x, y, all[f[0]].y], [all[f[1]].x, y, all[f[1]].y], [all[f[2]].x, y, all[f[2]].y]], [0, 1, 0], { uv: 6, col: [0.62, 0.6, 0.58] });
    });
    var cx = 0, cz = 0, n = hull.length;
    hull.forEach(function (q) { cx += q[0] / n; cz += q[1] / n; });
    for (var i = 0; i < n; i++) {
      var a = hull[i], b = hull[(i + 1) % n], nx = b[1] - a[1], nz = -(b[0] - a[0]), mx = (a[0] + b[0]) / 2, mz = (a[1] + b[1]) / 2;
      // outward: on a star's outline the centroid test fails in the valleys, so test a point just off the edge
      var L = Math.hypot(nx, nz) || 1;
      nx /= L; nz /= L;
      if (SA.inPoly(mx + nx * 0.2, mz + nz * 0.2, hull)) { nx = -nx; nz = -nz; }
      B.face('wall', [[a[0], yLow, a[1]], [b[0], yLow, b[1]], [b[0], y, b[1]], [a[0], y, a[1]]], [nx, 0, nz], { uv: 3 });
    }
  }

  // a room's fixture: a column (a six-sided shaft on a bronze foot, cut with the walls), a dais (two steps, a gilt edge)
  function fixture(B, R, f) {
    var yaw = -f.ry, i;
    if (f.kind === 'dais') {
      B.obox('whiteDeep', f.x, R.y + f.h / 4, f.z, yaw, f.w, f.h / 2, f.d, { uv: 2.4 });
      B.obox('white', f.x, R.y + f.h * 0.75, f.z, yaw, f.w - 1.1, f.h / 2, f.d - 1.1, { uv: 2.4 });
      B.obox('trim', f.x, R.y + f.h - 0.04, f.z, yaw, f.w - 1.0, 0.06, f.d - 1.0, { uv: 1.2 });
      B.obox('white', f.x, R.y + f.h + 0.005, f.z, yaw, f.w - 1.3, 0.05, f.d - 1.3, { uv: 2.4, col: [0.96, 0.9, 0.78] });
      return;
    }
    var r = f.w / 2, ring = [], foot = [];
    for (i = 0; i < 6; i++) {
      var a = f.ry + i * Math.PI / 3;
      ring.push([f.x + r * Math.cos(a), f.z + r * Math.sin(a)]);
      foot.push([f.x + r * 1.22 * Math.cos(a), f.z + r * 1.22 * Math.sin(a)]);
    }
    for (i = 0; i < 6; i++) {
      var p = ring[i], q = ring[(i + 1) % 6], g = foot[i], k = foot[(i + 1) % 6], N = [p[0] + q[0] - 2 * f.x, 0, p[1] + q[1] - 2 * f.z];
      B.face('white', [[p[0], R.y + 0.35, p[1]], [q[0], R.y + 0.35, q[1]], [q[0], R.y + CUT, q[1]], [p[0], R.y + CUT, p[1]]], N, { uv: 1.6 });
      B.face('bronze', [[g[0], R.y, g[1]], [k[0], R.y, k[1]], [q[0], R.y + 0.35, q[1]], [p[0], R.y + 0.35, p[1]]], N, { uv: 1.2 });
    }
    B.fan('stone', ring, f.x, f.z, R.y + CUT, { uv: 6, col: [0.62, 0.6, 0.58] });
  }

  var FLOOR_COL = { e0: [0.74, 0.86, 0.9], e1: [0.8, 0.74, 0.66], e2: [1.0, 0.95, 0.84], e3: [0.94, 0.84, 0.72], e4: [0.86, 0.87, 0.86] };
  FC.drawInteriors = function (key) {
    var I = FC.INT;
    if (!I.ready || I.drawn[key] || !I.byGroup[key]) return I.drawn[key] || null;
    var B = SA.builder(), Bf = KF.batch({ indexed: true }), pieces = 0, rooms = 0, by = {}, order = [], star = {}, range = {};
    I.plan.stars.forEach(function (s) { star[s.id] = s; });
    I.plan.ranges.forEach(function (r) { range[r.id] = r; });
    KF.setDetail(0.5);
    I.byGroup[key].forEach(function (R) {
      if (!by[R.building]) { by[R.building] = []; order.push(R.building); }
      by[R.building].push(R);
      var f = FC.furnish(R), c = R.c, P = R.poly, n = P.length, fc = FLOOR_COL[R.era] || [1, 1, 1];
      B.fan('whiteDeep', P, c[0], c[1], R.y, { uv: 2.4, col: fc });
      // a room's inward normal on each wall: toward its centroid (the rooms are convex)
      for (var i = 0; i < n; i++) {
        var a = P[i], b = P[(i + 1) % n], L = Math.hypot(b[0] - a[0], b[1] - a[1]), nx = -(b[1] - a[1]) / L, nz = (b[0] - a[0]) / L;
        if (nx * (c[0] - a[0]) + nz * (c[1] - a[1]) < 0) { nx = -nx; nz = -nz; }
        wall(B, R, a, b, [nx, nz], R.part === 'cell' ? [0.9, 0.88, 0.84] : [1, 1, 1]);
      }
      rooms++;
      if (!f.plan) return;
      f.plan.placements.concat(f.dress || []).forEach(function (p) {
        Bf.place(p.key, p.x, p.y + 0.02, p.z, p.ry, { variant: p.variant | 0, seed: p.seed == null ? R.seed : p.seed, wealth: R.wealth, setting: 'indoor' });
        pieces++;
      });
      (R.fixtures || []).forEach(function (x) { fixture(B, R, x); });
    });
    order.forEach(function (id) {
      var st = star[id], rg = range[id], hull = st ? SA.outline(st, 0, false) : rg ? rg.rect : null;
      if (hull) mass(B, hull, by[id], Math.min(FC.DIM.Y.plat, by[id][0].y) - 0.2);
    });
    var G = FC.finish(B, 'fc.int.' + key, 'Rooms', null), shell = G.userData.tris, fg = Bf.flush(G), ft = 0;
    G.traverse(function (o) {
      if (!o.isMesh) return;
      o.userData.interior = true; o.userData.decor = true; o.userData.probeSkip = true;
      if (!/^fc\.int\./.test(o.name)) { KFURN.linearColours(o.geometry); ft += (o.geometry.index ? o.geometry.index.count : o.geometry.attributes.position.count) / 3; }
    });
    G.userData = { key: key, rooms: rooms, pieces: pieces, buildings: order.length, shellTris: shell, furnTris: Math.round(ft), furn: !!fg };
    I.root.add(G);
    I.drawn[key] = G;
    return G;
  };

  // the court (or the islands) nearest a point of the ground
  FC.interiorKeyAt = function (x, z) {
    var I = FC.INT, plan = I.plan, best = 'islands', bd = Math.hypot(x, z) < plan.sanctum.RP + 140 ? 0 : 1e9;
    if (bd === 0 && Math.hypot(x, z) > 60) return 'islands';
    plan.points.forEach(function (pt) { var d = Math.hypot(x - pt.court.c[0], z - pt.court.c[1]); if (d < bd) { bd = d; best = pt.code; } });
    return best;
  };
  // roofs off (the style groups hidden, the rooms shown), or back on; `key` a court's code, 'islands', or none for the
  // court the camera looks at. One court's rooms are shown at a time: 900 pieces is 400 k triangles
  FC.setInteriors = function (on, key) {
    var I = FC.INT;
    if (!I.ready) return false;
    I.on = !!on;
    FC.STAGE.styles.forEach(function (k) { FC.STAGE.groups[k].visible = !I.on; });
    I.root.visible = I.on;
    if (!I.on) return false;
    I.key = key || FC.interiorKeyAt(I.target ? I.target[0] : 0, I.target ? I.target[1] : 600);
    FC.drawInteriors(I.key);
    Object.keys(I.drawn).forEach(function (k) { I.drawn[k].visible = k === I.key; });
    return true;
  };
  // while the roofs are off: the court the camera looks at (where its axis meets the platform), a few times a second
  var V = null, last = 0;
  FC.interiorsTick = function () {
    var I = FC.INT, now = Date.now();
    if (!I.ready || !I.on || I.pinned || now - last < 400) return;
    last = now;
    V = V || new THREE.Vector3();
    camera.getWorldDirection(V);
    var p = camera.position, t = V.y < -0.05 ? (p.y - FC.DIM.Y.plat) / -V.y : 200;
    I.target = [p.x + V.x * t, p.z + V.z * t];
    var k = FC.interiorKeyAt(I.target[0], I.target[1]);
    if (k !== I.key) FC.setInteriors(true, k);
  };
  // the room under a point of the ground, and what the furnisher put in it
  FC.roomAt = function (x, z) {
    var L = FC.INT.rooms;
    for (var i = 0; i < L.length; i++) if (Math.hypot(x - L[i].c[0], z - L[i].c[1]) < 40 && SA.inPoly(x, z, L[i].poly)) return L[i];
    return null;
  };
})();
