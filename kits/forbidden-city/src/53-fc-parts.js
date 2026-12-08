// ================================================================= FORBIDDEN CITY — ranges, walls, towers, heads, bridges  [draw]
// The parts that are not stars, each drawn from its record into a builder; the proportions of a range by its stratum.
// The heads and the statues are the Eternian kit's CAST ones (54-fc-cast.js, which replaces FC.drawHead: MakeHuman
// heads and deco-robed statues, kits/eternian/heads/HEADS.md); the faceted bust below is what a page without that
// kit's fragments falls back to.
(function () {
  'use strict';
  var PI = Math.PI;

  // a range's look by stratum: roof pitch (rise per depth), eave, bay width, glazed share of a bay, piers past the eave
  // (the bay and the pitch are the records': FC.RANGE_BAY and FC.RANGE_PITCH in 42c-fc-rooms.js, which the rooms stand on)
  var RANGE = {
    e0: { eave: 0.6, win: 0.60, pier: 0 },
    e1: { eave: 0.5, win: 0.20, pier: 0 },
    e2: { eave: 1.0, win: 0.60, pier: 0 },
    e3: { eave: 0.8, win: 0.50, pier: 1.5 },
    e4: { eave: 0.3, win: 0.86, pier: 0 }
  };
  Object.keys(RANGE).forEach(function (k) { RANGE[k].bay = FC.RANGE_BAY[k]; RANGE[k].pitch = FC.RANGE_PITCH[k]; });

  // `doors`: the range's ways out on its court side (FC.openings), each cut through the wall and the base course
  FC.drawRange = function (B, r, seed, doors) {
    var p0 = r.rect[0], p1 = r.rect[1], p3 = r.rect[3], L = r.len, dp = r.depth, y0 = r.y0, h = r.h, E = RANGE[r.era];
    var u = [(p1[0] - p0[0]) / L, (p1[1] - p0[1]) / L], n = [(p3[0] - p0[0]) / dp, (p3[1] - p0[1]) / dp];
    function P(t, e, y) { return [p0[0] + u[0] * t + n[0] * e, y, p0[1] + u[1] * t + n[1] * e]; }
    var Nf = [n[0], 0, n[1]], Nb = [-n[0], 0, -n[1]], yr = y0 + h;
    B.face('hull', [P(0, 0, y0), P(L, 0, y0), P(L, 0, yr), P(0, 0, yr)], Nb, { uv: 6 });
    var fa = [P(0, dp, 0)[0], P(0, dp, 0)[2]], fb = [P(L, dp, 0)[0], P(L, dp, 0)[2]], cuts = doors && doors.length ? SA.doorsOn(doors, fa, fb, n) : [];
    if (cuts.length) SA.wallWithDoors(B, 'hull', fa, fb, n, y0, yr, cuts, { uv: 6 });
    else B.face('hull', [P(0, dp, y0), P(L, dp, y0), P(L, dp, yr), P(0, dp, yr)], Nf, { uv: 6 });
    B.face('hull', [P(0, 0, y0), P(0, dp, y0), P(0, dp, yr), P(0, 0, yr)], [-u[0], 0, -u[1]], { uv: 6 });
    B.face('hull', [P(L, 0, y0), P(L, dp, y0), P(L, dp, yr), P(L, 0, yr)], [u[0], 0, u[1]], { uv: 6 });
    if (!cuts.length) B.beam('stone', P(0, dp + 0.2, y0 + 0.4), P(L, dp + 0.2, y0 + 0.4), 0.7, 0.8, { ends: false });
    else {
      var bt = 0;
      cuts.forEach(function (c) { if (c.t - c.w / 2 - 0.3 - bt > 0.05) B.beam('stone', P(bt, dp + 0.2, y0 + 0.4), P(c.t - c.w / 2 - 0.3, dp + 0.2, y0 + 0.4), 0.7, 0.8); bt = c.t + c.w / 2 + 0.3; });
      if (L - bt > 0.05) B.beam('stone', P(bt, dp + 0.2, y0 + 0.4), P(L, dp + 0.2, y0 + 0.4), 0.7, 0.8);
    }
    // the hipped roof (near flat in the latter days), a ridge line, a soffit
    var o = E.eave, rr = yr + dp * E.pitch, hip = Math.min(L / 2 - 0.2, dp / 2);
    var A0 = P(-o, -o, yr), A1 = P(L + o, -o, yr), A2 = P(L + o, dp + o, yr), A3 = P(-o, dp + o, yr), R0 = P(hip, dp / 2, rr), R1 = P(L - hip, dp / 2, rr);
    function up(a, b, c) { var N = B.nrm(a, b, c); return N[1] < 0 ? [-N[0], -N[1], -N[2]] : N; }
    var sh = 0.92 + 0.14 * KRAND.unit(KRAND.hash(seed, 71, KRAND.child(seed, r.id)));
    B.face('roof', [A3, A2, R1, R0], up(A3, A2, R1), { uv: 5, col: [sh, sh, sh] });
    B.face('roof', [A1, A0, R0, R1], up(A1, A0, R0), { uv: 5, col: [sh * 0.94, sh * 0.94, sh * 0.94] });
    B.face('roof', [A0, A3, R0], up(A0, A3, R0), { uv: 5, col: [sh * 0.9, sh * 0.9, sh * 0.9] });
    B.face('roof', [A2, A1, R1], up(A2, A1, R1), { uv: 5, col: [sh * 0.9, sh * 0.9, sh * 0.9] });
    B.face('hull', [A0, A1, A2, A3], [0, -1, 0], { col: [0.5, 0.5, 0.5] });
    B.beam('gold', [R0[0], R0[1] + 0.15, R0[2]], [R1[0], R1[1] + 0.15, R1[2]], 0.4, 0.4);
    // bays on the court side: lit panes between piers, a string course between the storeys
    var nb = Math.max(1, Math.floor(L / E.bay)), bw = L / nb, hs = h / r.storeys, e = dp + 0.1;
    for (var i = 0; i <= nb; i++) B.beam('stone', P(i * bw, e + 0.15, y0), P(i * bw, e + 0.15, yr + E.pier), 0.7, 0.5, { ends: E.pier > 0 });
    for (var b = 0; b < nb; b++) {
      var t0 = b * bw + bw * (1 - E.win) / 2, t1 = (b + 1) * bw - bw * (1 - E.win) / 2;
      for (var s = 0; s < r.storeys; s++) {
        var lit = KRAND.unit(KRAND.hash(seed, 72, KRAND.child(seed, r.id), b * 4 + s)) < 0.5;
        var gn = lit ? 'glassLit' : 'glass', ya = y0 + s * hs + 1.0, yb = y0 + (s + 1) * hs - 0.7, dc = s ? [] : cuts.filter(function (c) { return c.t + c.w / 2 + 0.5 > t0 && c.t - c.w / 2 - 0.5 < t1; });
        if (!dc.length) B.face(gn, [P(t0, e, ya), P(t1, e, ya), P(t1, e, yb), P(t0, e, yb)], Nf);
        else {
          // the pane, broken at the doorway (a light over the door where the storey has the height)
          var g0 = t0;
          dc.forEach(function (c) {
            SA.span(B, gn, fa, fb, n, 0.1, g0, Math.min(t1, c.t - c.w / 2 - 0.5), ya, yb);
            SA.span(B, gn, fa, fb, n, 0.1, Math.max(t0, c.t - c.w / 2), Math.min(t1, c.t + c.w / 2), c.y1 + 0.45, yb);
            g0 = Math.max(g0, c.t + c.w / 2 + 0.5);
          });
          SA.span(B, gn, fa, fb, n, 0.1, g0, t1, ya, yb);
        }
      }
    }
    for (var c = 1; c < r.storeys; c++) B.beam('gold', P(0, e + 0.12, y0 + c * hs), P(L, e + 0.12, y0 + c * hs), 0.3, 0.3, { ends: false });
    B.beam('gold', P(-o, dp + o, yr + 0.1), P(L + o, dp + o, yr + 0.1), 0.3, 0.3, { ends: false });
  };

  FC.drawWall = function (B, w, y0) {
    var a = w.a, b = w.b, L = Math.hypot(b[0] - a[0], b[1] - a[1]), ux = (b[0] - a[0]) / L, uz = (b[1] - a[1]) / L, nx = -uz, nz = ux;
    function seg(t0, t1) {
      var A = [a[0] + ux * t0, 0, a[1] + uz * t0], C = [a[0] + ux * t1, 0, a[1] + uz * t1];
      B.beam('hull', [A[0], y0 + w.h / 2 - 1, A[2]], [C[0], y0 + w.h / 2 - 1, C[2]], w.t, w.h + 2, { uv: 6 });
      B.beam('stone', [A[0], y0 + w.h + 0.2, A[2]], [C[0], y0 + w.h + 0.2, C[2]], w.t + 0.6, 0.4);
      if (w.kind === 'outer') {
        [-1, 1].forEach(function (sd) {
          var ox = nx * sd * (w.t / 2 - 0.3), oz = nz * sd * (w.t / 2 - 0.3);
          B.beam('hull', [A[0] + ox, y0 + w.h + 0.9, A[2] + oz], [C[0] + ox, y0 + w.h + 0.9, C[2] + oz], 0.6, 1.0, { ends: false });
          var gx = nx * sd * (w.t / 2 + 0.12), gz = nz * sd * (w.t / 2 + 0.12);
          B.beam('gold', [A[0] + gx, y0 + w.h - 0.6, A[2] + gz], [C[0] + gx, y0 + w.h - 0.6, C[2] + gz], 0.2, 0.3, { ends: false });
        });
        // the Founding walls are battered: a heavier foot
        if (w.era === 'e1') B.beam('stone', [A[0], y0 + w.h * 0.2 - 1, A[2]], [C[0], y0 + w.h * 0.2 - 1, C[2]], w.t + 2.4, w.h * 0.4 + 2, { col: [0.8, 0.8, 0.8] });
      }
    }
    if (w.door > 0) {
      seg(0, L / 2 - w.door / 2); seg(L / 2 + w.door / 2, L);
      var mx = a[0] + ux * L / 2, mz = a[1] + uz * L / 2;
      B.beam('stone', [mx - ux * (w.door / 2 + 0.6), y0 + w.h - 0.9, mz - uz * (w.door / 2 + 0.6)], [mx + ux * (w.door / 2 + 0.6), y0 + w.h - 0.9, mz + uz * (w.door / 2 + 0.6)], w.t + 0.4, 1.8);
    } else seg(0, L);
  };

  // a wall tower: a six-sided drum, a corner outward, under a six-pointed star roof; the corner pavilions carry a lantern
  FC.drawTurret = function (B, t, y0) {
    var a0 = Math.atan2(t.z, t.x), r = t.r, yc = y0 + t.h;
    B.cyl('hull', t.x, t.z, y0 - 3, yc, r, r * 0.93, 6, { a0: a0 });
    B.cyl('gold', t.x, t.z, yc - 1.5, yc - 0.9, r * 0.97, r * 0.97, 6, { a0: a0 });
    B.cyl('stone', t.x, t.z, y0 - 3, y0 + 1.2, r * 1.06, r * 1.06, 6, { a0: a0 });
    for (var k = 0; k < 6; k++) {
      var wa = a0 + PI / 6 + k * PI / 3, ap = r * 0.93 * Math.cos(PI / 6) + 0.05, tx = -Math.sin(wa), tz = Math.cos(wa);
      var cx = t.x + ap * Math.cos(wa), cz = t.z + ap * Math.sin(wa), hw = r * 0.16;
      B.face('glassLit', [[cx - tx * hw, yc - 6.5, cz - tz * hw], [cx + tx * hw, yc - 6.5, cz + tz * hw], [cx + tx * hw, yc - 2.4, cz + tz * hw], [cx - tx * hw, yc - 2.4, cz - tz * hw]], [Math.cos(wa), 0, Math.sin(wa)]);
    }
    function crown(R, yb, rise) {
      var st = SA.starPts(6, R, R * 0.6, a0, t.x, t.z), apex = [t.x, yb + rise, t.z];
      for (var i = 0; i < st.length; i++) {
        var p = st[i], q = st[(i + 1) % st.length], A = [p[0], yb, p[1]], C = [q[0], yb, q[1]], N = B.nrm(A, C, apex);
        if (N[1] < 0) N = [-N[0], -N[1], -N[2]];
        B.face('roof', [A, C, apex], N, { uv: 4 });
        if (i % 2 === 0) B.beam('gold', [p[0], yb + 0.1, p[1]], apex, 0.3, 0.25);
      }
      B.fan('hull', st, t.x, t.z, yb, { down: true, col: [0.5, 0.5, 0.5] });
      return apex;
    }
    var top;
    if (t.corner) {
      crown(r * 1.55, yc, 3.4);
      B.cyl('hull', t.x, t.z, yc + 1.2, yc + 7.5, r * 0.56, r * 0.52, 6, { a0: a0 });
      top = crown(r * 0.95, yc + 7.5, r * 0.95);
    } else top = crown(r * 1.5, yc, r * 1.05);
    B.cyl('gold', t.x, t.z, top[1] - 0.5, top[1] + 2.2, 0.4, 0, 6);
  };

  // a carved head on its plinth: closed lids (two dark bars under the brow), the metal its rank; a veiled one is a draped block
  FC.drawHead = function (B, hd) {
    var H = hd.h, pl = hd.plinth, m = 'head.' + hd.metal;
    FC.xf(B, FC.yawTo(hd.face[0], hd.face[1]), hd.at[0], hd.at[1], hd.at[2], function () {
      if (pl > 0) {
        B.box('stone', -0.36 * H, 0.36 * H, 0, pl, -0.36 * H, 0.36 * H, { bottom: false });
        B.box('trim', -0.37 * H, 0.37 * H, pl - 0.18, pl - 0.06, -0.37 * H, 0.37 * H, { bottom: false });
      }
      if (hd.veiled) { B.box('veil', -0.31 * H, 0.31 * H, pl, pl + 1.02 * H, -0.31 * H, 0.35 * H, { bottom: false }); return; }
      B.cyl(m, 0, 0, pl, pl + 0.16 * H, 0.30 * H, 0.19 * H, 6);
      B.cyl(m, 0, 0, pl + 0.16 * H, pl + 0.80 * H, 0.23 * H, 0.265 * H, 8);
      B.cyl(m, 0, 0, pl + 0.80 * H, pl + H, 0.265 * H, 0.13 * H, 8);
      B.box(m, -0.17 * H, 0.17 * H, pl + 0.22 * H, pl + 0.78 * H, 0.16 * H, 0.285 * H, { bottom: false });
      B.box(m, -0.195 * H, 0.195 * H, pl + 0.60 * H, pl + 0.665 * H, 0.2 * H, 0.33 * H);
      B.box(m, -0.035 * H, 0.035 * H, pl + 0.40 * H, pl + 0.62 * H, 0.28 * H, 0.345 * H);
      [-1, 1].forEach(function (sd) {
        B.box('void', sd * 0.045 * H, sd * 0.155 * H, pl + 0.548 * H, pl + 0.566 * H, 0.285 * H, 0.296 * H);
      });
      B.box('void', -0.075 * H, 0.075 * H, pl + 0.325 * H, pl + 0.338 * H, 0.285 * H, 0.296 * H);
    });
  };

  FC.drawLamp = function (B, l) {
    B.cyl('bronze', l.x, l.z, l.y, l.y + l.h, 0.2, 0.14, 6);
    B.cyl('bronze', l.x, l.z, l.y, l.y + 0.7, 0.45, 0.3, 6);
    B.cyl('lamp', l.x, l.z, l.y + l.h, l.y + l.h + 0.9, 0.42, 0.3, 6);
    B.cyl('bronze', l.x, l.z, l.y + l.h + 0.9, l.y + l.h + 1.2, 0.5, 0, 6);
  };

  // the listening arches: two lattice masts and a span between, celadon insulators from Lux strung along it
  FC.drawMast = function (B, m) {
    [m.a, m.b].forEach(function (p) {
      for (var c = 0; c < 4; c++) {
        var a = PI / 4 + c * PI / 2, a1 = a + PI / 2;
        B.beam('bronze', [p[0] + 2.2 * Math.cos(a), m.y0, p[1] + 2.2 * Math.sin(a)], [p[0] + 0.5 * Math.cos(a), m.y0 + m.h, p[1] + 0.5 * Math.sin(a)], 0.22, 0.22);
        for (var lv = 1; lv <= 4; lv++) {
          var f = lv / 5, rr = 2.2 - 1.7 * f, yy = m.y0 + m.h * f;
          B.beam('bronze', [p[0] + rr * Math.cos(a), yy, p[1] + rr * Math.sin(a)], [p[0] + rr * Math.cos(a1), yy, p[1] + rr * Math.sin(a1)], 0.12, 0.12);
        }
      }
      B.cyl('concrete', p[0], p[1], m.y0, m.y0 + 0.9, 3.6, 3.4, 8);
    });
    var A = [m.a[0], m.y0 + m.h, m.a[1]], C = [m.b[0], m.y0 + m.h, m.b[1]];
    B.beam('bronze', A, C, 0.3, 0.3);
    B.beam('bronze', [A[0], A[1] - 2.6, A[2]], [C[0], C[1] - 2.6, C[2]], 0.2, 0.2);
    for (var i = 1; i < 12; i++) {
      var x = A[0] + (C[0] - A[0]) * i / 12, z = A[2] + (C[2] - A[2]) * i / 12;
      B.beam('bronze', [x, A[1], z], [x, A[1] - 2.6, z], 0.1, 0.1);
      B.cyl('bossCeladon', x, z, A[1] - 3.5, A[1] - 2.7, 0.32, 0.18, 6);
    }
  };

  FC.drawScaffold = function (B, s) {
    var pts = [];
    for (var i = 0; i < s.n; i++) { var a = i / s.n * PI * 2; pts.push([s.c[0] + s.r * Math.cos(a), s.c[1] + s.r * Math.sin(a)]); }
    var lv = Math.max(2, Math.round(s.h / 4.5));
    pts.forEach(function (p, i) {
      var q = pts[(i + 1) % pts.length];
      B.beam('timber', [p[0], s.y0, p[1]], [p[0], s.y0 + s.h, p[1]], 0.2, 0.2);
      for (var k = 1; k <= lv; k++) {
        var y = s.y0 + s.h * k / lv - 0.6;
        B.beam('timber', [p[0], y, p[1]], [q[0], y, q[1]], 0.14, 0.14, { ends: false });
        if (k % 2) B.beam('timber', [p[0], y - s.h / lv + 0.6, p[1]], [q[0], y, q[1]], 0.1, 0.1, { ends: false });
      }
    });
  };

  FC.drawBridge = function (B, b) {
    var dx = b.b[0] - b.a[0], dz = b.b[1] - b.a[1], L = Math.hypot(dx, dz), ux = dx / L, uz = dz / L, nx = -uz, nz = ux;
    var A = [b.a[0], b.y0 - 0.3, b.a[1]], C = [b.b[0], b.y1 - 0.3, b.b[1]];
    B.beam('pave', A, C, b.w, 0.6, { uv: 6, col: [0.94, 0.94, 0.92] });
    if (b.kind === 'ramp') return;
    [-1, 1].forEach(function (sd) {
      var o = sd * (b.w / 2 - 0.25);
      B.beam('stone', [A[0] + nx * o, A[1] + 0.85, A[2] + nz * o], [C[0] + nx * o, C[1] + 0.85, C[2] + nz * o], 0.5, 1.1);
      B.beam('trim', [A[0] + nx * o, A[1] + 1.5, A[2] + nz * o], [C[0] + nx * o, C[1] + 1.5, C[2] + nz * o], 0.3, 0.2);
    });
    var np = Math.max(1, Math.round(L / 13));
    for (var i = 1; i <= np; i++) {
      var f = i / (np + 1), x = A[0] + dx * f, z = A[2] + dz * f, y = A[1] + (C[1] - A[1]) * f;
      B.obox('stone', x, (y - 0.3 - 1) / 2 + 0.2, z, Math.atan2(uz, ux), 2.2, y - 0.3 + 1 - 0.4, Math.max(1.2, b.w - 1.2), { bottom: false });
    }
  };

  // the Clock on the court face of its gate (drawn in the gate's frame, +z out along the axis): the Ancients' hours,
  // "only the sun and Krator's own system": the giant at the centre, six moons, the sun on the rim, and no planets
  FC.drawClock = function (B, g) {
    var z = -(g.d / 2 + 0.32), cy = g.archH + (g.wall + g.rise * 0.42 - g.archH) / 2 + 0.6, R = Math.min(4.6, (g.wall + g.rise - g.archH) * 0.36), N = [0, 0, -1];
    function disc(name, r, zz, n) {
      for (var i = 0; i < n; i++) {
        var a = i / n * PI * 2, a1 = (i + 1) / n * PI * 2;
        B.face(name, [[0, cy, zz], [r * Math.cos(a), cy + r * Math.sin(a), zz], [r * Math.cos(a1), cy + r * Math.sin(a1), zz]], N);
      }
    }
    function dia(name, x, y, s, zz) { B.face(name, [[x - s, y, zz], [x, y - s * 1.3, zz], [x + s, y, zz], [x, y + s * 1.3, zz]], N); }
    disc('gold', R, z, 24);
    disc('void', R * 0.88, z - 0.04, 24);
    dia('gem', 0, cy, R * 0.2, z - 0.08);
    for (var m = 0; m < 6; m++) dia('gem', R * 0.5 * Math.cos(m * PI / 3 + 0.4), cy + R * 0.5 * Math.sin(m * PI / 3 + 0.4), R * 0.07, z - 0.08);
    dia('gold', R * 0.74 * Math.cos(2.2), cy + R * 0.74 * Math.sin(2.2), R * 0.11, z - 0.08);
    B.beam('gold', [0, cy, z - 0.1], [R * 0.66 * Math.cos(1.1), cy + R * 0.66 * Math.sin(1.1), z - 0.1], 0.14, 0.1);
    B.beam('gold', [0, cy, z - 0.1], [R * 0.4 * Math.cos(3.6), cy + R * 0.4 * Math.sin(3.6), z - 0.1], 0.18, 0.1);
    g.clockAt = [0, cy, z];
  };

  // The Sanctum, as a PROXY from its own plan's records (SANCTUM.plan(): kits/ancients/targets/sanctum/8ar0, read in
  // place): the podium and its gates, the Six Ministries, the stalk, the solid with its bands and lancets, the roof
  // spire and towers, as the star the Sanctum is since 2026-12-08 (three tiers, a point over each gate). Its own
  // drawing (8ar3-sanctum-draw.js) runs on the Ancients core and is not read here. Returns the heads for the caller.
  FC.drawSanctum = function (B, SP, seed) {
    var D = SANCTUM.DIM, C = Math.cos, S = Math.sin, hexA = function (cx, cz, R, a0) { return FC.hexPts(cx, cz, R, a0); };
    B.cyl('white', 0, 0, -3, D.YP, D.RP, D.RP, 6, { a0: 0, uv: 9 });
    // The cornice is a band, not a lid: B.cyl closes its ends, and a bronze lid 0.4 m over the podium hid its courts.
    B.walls('bronze', hexA(0, 0, D.RP + 0.5, 0), D.YP - 1.4, D.YP + 0.4);
    // Courts and atria stand 0.9 m proud of the roof they are cut into: from 2 km up a 12 cm step fights for depth.
    SP.atria.forEach(function (a) { B.fan('void', hexA(a.c[0], a.c[1], a.R, a.th), a.c[0], a.c[1], D.YP + 0.9); });
    SP.courts.forEach(function (a) { B.fan('turf', hexA(a.c[0], a.c[1], a.R, a.th), a.c[0], a.c[1], D.YP + 0.9, { col: [0.8, 0.9, 0.8] }); });
    SP.gates.forEach(function (g) {
      FC.xf(B, g.th - PI / 2, 0, 0, 0, function () {
        var R = g.R, z = g.r + 0.2, hx = [];
        for (var i = 0; i < 6; i++) hx.push([R * C(i * PI / 3), R * S(i * PI / 3) + R * S(PI / 3), z]);
        for (var t = 1; t + 1 < 6; t++) B.face('void', [hx[0], hx[t], hx[t + 1]], [0, 0, 1]);
        for (var e = 0; e < 6; e++) B.beam('trim', [hx[e][0], hx[e][1], z + 0.2], [hx[(e + 1) % 6][0], hx[(e + 1) % 6][1], z + 0.2], 0.9, 0.7);
      });
    });
    // a star frustum (the Sanctum's towers and ministries): twelve faces from R0 at y0 to R1 at y1, a lit lancet up the
    // middle of each, then (roof > 0) twelve folded planes of bronze to the apex
    function starTower(c, R0, R1, y0, y1, roof, ov, a0, q, mat, lancet) {
      var p0 = SANCTUM.star12(c[0], c[1], R0, a0, q), p1 = SANCTUM.star12(c[0], c[1], R1, a0, q), j, k;
      for (j = 0; j < 12; j++) {
        k = (j + 1) % 12;
        var a = p0[j], b = p0[k], a1 = p1[j], b1 = p1[k], L = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1, nx = (b[1] - a[1]) / L, nz = -(b[0] - a[0]) / L;
        if (nx * (a[0] + b[0] - 2 * c[0]) + nz * (a[1] + b[1] - 2 * c[1]) < 0) { nx = -nx; nz = -nz; }
        B.face(mat, [[a[0], y0, a[1]], [b[0], y0, b[1]], [b1[0], y1, b1[1]], [a1[0], y1, a1[1]]], [nx, 0.05, nz], { uv: 9 });
        if (lancet) {
          var f0 = 0.38, f1 = 0.62, yb = y0 + (y1 - y0) * 0.06, yt = y0 + (y1 - y0) * 0.88, e = 0.25;
          var mix = function (u, v, f, t) { return [u[0] + (v[0] - u[0]) * f + nx * e, t, u[1] + (v[1] - u[1]) * f + nz * e]; };
          var lo = function (f) { var u = [a[0] + (a1[0] - a[0]) * 0.06, a[1] + (a1[1] - a[1]) * 0.06], v = [b[0] + (b1[0] - b[0]) * 0.06, b[1] + (b1[1] - b[1]) * 0.06]; return mix(u, v, f, yb); };
          var hi = function (f) { var u = [a[0] + (a1[0] - a[0]) * 0.88, a[1] + (a1[1] - a[1]) * 0.88], v = [b[0] + (b1[0] - b[0]) * 0.88, b[1] + (b1[1] - b[1]) * 0.88]; return mix(u, v, f, yt); };
          B.face(KRAND.unit(KRAND.hash(seed, 81, Math.round(c[0] * 7 + c[1] * 13 + y0), j)) < 0.5 ? 'alab' : 'onyx', [lo(f0), lo(f1), hi(f1), hi(f0)], [nx, 0.05, nz]);
        }
      }
      if (!(roof > 0)) { B.fan('whiteDeep', p1, c[0], c[1], y1); return; }
      var ev = SANCTUM.star12(c[0], c[1], R1 + ov, a0, q);
      for (j = 0; j < 12; j++) B.face('bronze', [[ev[j][0], y1, ev[j][1]], [ev[(j + 1) % 12][0], y1, ev[(j + 1) % 12][1]], [c[0], y1 + roof, c[1]]], [ev[j][0] + ev[(j + 1) % 12][0] - 2 * c[0], 4 * (R1 + ov), ev[j][1] + ev[(j + 1) % 12][1] - 2 * c[1]]);
    }
    SP.ministries.forEach(function (M) {
      M.tiers.forEach(function (t, i) { var last = i === M.tiers.length - 1; starTower(M.c, t.R0, t.R1, t.y0, t.y1, last ? M.roof : 0, last ? M.ov : 0, M.th, M.q, 'white', true); });
    });
    // the stalk and its corbel, stars both
    var K = SP.stalk, ks = SANCTUM.star12(0, 0, K.R, K.a0, K.q), kc = SANCTUM.star12(0, 0, K.cap.R, K.a0, K.q), j;
    B.walls('whiteDeep', ks, K.y0, K.cap.y0, { uv: 9 });
    for (j = 0; j < 12; j++) {
      var k2 = (j + 1) % 12;
      B.face('whiteDeep', [[ks[j][0], K.cap.y0, ks[j][1]], [ks[k2][0], K.cap.y0, ks[k2][1]], [kc[k2][0], K.y1, kc[k2][1]], [kc[j][0], K.y1, kc[j][1]]], [ks[j][0] + ks[k2][0], -80, ks[j][1] + ks[k2][1]], { uv: 9 });
    }
    // the solid: three star tiers from the plan's own face records; bronze prows with a lit strip, lit seams in the
    // valleys, a bronze band at every sixth storey and tall lancets on the long walls; a terrace on each step, the roof
    // garden a tray in the top tier's lid; the underside
    var T0 = SP.tiers[0].pts;
    for (j = 0; j < T0.length; j++) B.face('whiteDeep.ceiling', [[0, D.YS0, 0], [T0[j][0], D.YS0, T0[j][1]], [T0[(j + 1) % T0.length][0], D.YS0, T0[(j + 1) % T0.length][1]]], [0, -1, 0], { uv: 12 });
    SP.faces.forEach(function (f) {
      var n = [f.n[0], 0, f.n[1]], top = f.y1 + (f.tier === SP.tiers.length - 1 ? 0.6 : 1.1);
      var q4 = function (o, a, b, y0, y1) { return [[a[0] + n[0] * o, y0, a[1] + n[2] * o], [b[0] + n[0] * o, y0, b[1] + n[2] * o], [b[0] + n[0] * o, y1, b[1] + n[2] * o], [a[0] + n[0] * o, y1, a[1] + n[2] * o]]; };
      var at = function (t) { return [f.a[0] + (f.b[0] - f.a[0]) * t, f.a[1] + (f.b[1] - f.a[1]) * t]; };
      if (f.kind === 'wall') { B.face('white', q4(0, f.a, f.b, f.y0, top), n, { uv: 12 }); return; }
      if (f.kind === 'prow') {
        B.face('bronze', q4(0, f.a, f.b, f.y0, top), n);
        B.face('alab', q4(0.3, at(0.2), at(0.8), f.y0 + 3, f.y1 - 4), n);
        return;
      }
      B.face('alab', q4(0, f.a, f.b, f.y0, top), n);
    });
    SP.terraces.forEach(function (t) {
      for (var i = 0; i < t.outer.length; i++) {
        var k = (i + 1) % t.outer.length;
        B.face('turf', [[t.outer[i][0], t.y, t.outer[i][1]], [t.outer[k][0], t.y, t.outer[k][1]], [t.inner[k][0], t.y, t.inner[k][1]], [t.inner[i][0], t.y, t.inner[i][1]]], [0, 1, 0], { col: [0.8, 0.9, 0.8], uv: 8 });
      }
    });
    B.fan('turf', SP.tiers[SP.tiers.length - 1].pts, 0, 0, D.YS1, { col: [0.8, 0.9, 0.8], uv: 8 });
    SP.wells.forEach(function (w) { B.fan('void', hexA(w.c[0], w.c[1], w.R, w.th), w.c[0], w.c[1], D.YS1 + 0.5); });
    SP.bands.forEach(function (b) {
      var f = SP.faces[b.face], o = 1.2;
      B.beam('bronze', [f.a[0] + f.n[0] * o, b.y, f.a[1] + f.n[1] * o], [f.b[0] + f.n[0] * o, b.y, f.b[1] + f.n[1] * o], 2.4, 2.2, { ends: false });
    });
    SP.windows.forEach(function (w) {
      var f = SP.faces[w.face], tx = (f.b[0] - f.a[0]) / f.L, tz = (f.b[1] - f.a[1]) / f.L, step = f.L / w.n, hw = w.w / 2;
      for (var i = 0; i < w.n; i++) {
        var v = (i + 0.5) * step, cx = f.a[0] + tx * v + f.n[0] * 0.3, cz = f.a[1] + tz * v + f.n[1] * 0.3;
        var lit = KRAND.unit(KRAND.hash(seed, 82, KRAND.child(seed, w.id), i)) < 0.45;
        B.face(lit ? 'alab' : 'onyx', [[cx - tx * hw, w.y, cz - tz * hw], [cx + tx * hw, w.y, cz + tz * hw], [cx + tx * hw * 0.2, w.y + w.h, cz + tz * hw * 0.2], [cx - tx * hw * 0.2, w.y + w.h, cz - tz * hw * 0.2]], [f.n[0], 0, f.n[1]]);
      }
    });
    // the spire's two stars, a tower on each point of the roof, a pinnacle on each point of the upper terrace
    SP.tower.tiers.forEach(function (t, i) { var last = i === SP.tower.tiers.length - 1; starTower([0, 0], t.R0, t.R1, t.y0, t.y1, last ? SP.tower.roof : 0, last ? SP.tower.ov : 0, t.a0, SP.tower.q, 'white', true); });
    SP.corners.concat(SP.pinnacles).forEach(function (c) { starTower(c.c, c.R0, c.R1, c.y0, c.y0 + c.h, c.roof, c.ov, c.th, c.q, 'white', false); });
    // the heads on the podium's parapet, over the gates, on the ministries and on the star's lower points: returned, not
    // drawn here (the caller draws them in the world's frame; the heads inside the podium's courts are the Sanctum's own)
    var heads = [];
    SP.add.forEach(function (a) {
      if (a.kind !== 'head' || a.at[1] < D.YP - 1) return;
      heads.push({ id: a.id, at: a.at, face: [a.face[0], a.face[2]], h: a.h, plinth: a.plinth == null ? 0 : a.plinth, metal: a.metal, veiled: false });
    });
    return { heads: heads };
  };
})();
