// ================================================================= STAR ARCOLOGY — the terraced stars & the gates  [draw]
// Draws a star record (41-sa-plan.js) into a builder: per tier the hull walls with a glazed ribbon and gold string
// course per deck and gold mullion fins, the gold eave, the faceted ring roof (one trapezoid per edge, gold ridges up
// the points, a cyan gem on each facet), the paved terrace the next tier stands on; on the top tier the faceted crown
// and the spire with its gold bands and cyan crystal; gold-capped finial pillars on the terrace tips (the owner's
// reference: the Ancient gate's pillar clusters). Draws what the record says; decides nothing.
// A caller with room records may pass the doorways of the lowest tier (`doors`: [{x, z, n: [nx, nz], w, h, y}], each on
// the tier's wall line): the wall, the base course and the glazed ribbon are cut for each, no fin stands in one, and it
// gets a gold frame and a leaf (bucket `bronze.door`). With no doors the star is drawn exactly as before.
(function () {
  'use strict';

  function lerp2(a, b, t) { return [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]; }
  function tone(seed, a, b, lo, hi) { return lo + (hi - lo) * KRAND.unit(KRAND.hash(seed, a, b)); }

  // the doorways that stand on the wall from a to b (N out of it): [{t along it, w, y0, y1}], in order
  SA.doorsOn = function (doors, a, b, N) {
    var L = Math.hypot(b[0] - a[0], b[1] - a[1]), ux = (b[0] - a[0]) / L, uz = (b[1] - a[1]) / L, out = [];
    (doors || []).forEach(function (o) {
      var t = (o.x - a[0]) * ux + (o.z - a[1]) * uz, off = Math.abs((o.x - a[0]) * N[0] + (o.z - a[1]) * N[1]);
      if (off < 0.35 && o.n[0] * N[0] + o.n[1] * N[1] > 0.7 && t - o.w / 2 > 0.3 && t + o.w / 2 < L - 0.3) out.push({ t: t, w: o.w, y0: o.y, y1: o.y + o.h });
    });
    return out.sort(function (p, q) { return p.t - q.t; });
  };
  // a wall's face from a toward b between t0 and t1, off the line by `off` along N
  SA.span = function (B, name, a, b, N, off, t0, t1, y0, y1, opt) {
    if (t1 - t0 < 0.02 || y1 - y0 < 0.02) return;
    var L = Math.hypot(b[0] - a[0], b[1] - a[1]), ux = (b[0] - a[0]) / L, uz = (b[1] - a[1]) / L, x = a[0] + N[0] * off, z = a[1] + N[1] * off;
    B.face(name, [[x + ux * t0, y0, z + uz * t0], [x + ux * t1, y0, z + uz * t1], [x + ux * t1, y1, z + uz * t1], [x + ux * t0, y1, z + uz * t0]], [N[0], 0, N[1]], opt);
  };
  // a wall with its doorways cut, and each doorway's frame, leaf and step
  SA.wallWithDoors = function (B, name, a, b, N, y0, y1, cuts, opt) {
    var L = Math.hypot(b[0] - a[0], b[1] - a[1]), ux = (b[0] - a[0]) / L, uz = (b[1] - a[1]) / L, tt = 0;
    function at(t, off, y) { return [a[0] + ux * t + N[0] * off, y, a[1] + uz * t + N[1] * off]; }
    cuts.forEach(function (c) {
      SA.span(B, name, a, b, N, 0, tt, c.t - c.w / 2, y0, y1, opt);
      SA.span(B, name, a, b, N, 0, c.t - c.w / 2, c.t + c.w / 2, c.y1, y1, opt);
      SA.span(B, name, a, b, N, 0, c.t - c.w / 2, c.t + c.w / 2, y0, c.y0, opt);
      tt = c.t + c.w / 2;
      B.beam('gold', at(c.t - c.w / 2 - 0.15, 0.16, c.y0), at(c.t - c.w / 2 - 0.15, 0.16, c.y1 + 0.3), 0.3, 0.36);
      B.beam('gold', at(c.t + c.w / 2 + 0.15, 0.16, c.y0), at(c.t + c.w / 2 + 0.15, 0.16, c.y1 + 0.3), 0.3, 0.36);
      B.beam('gold', at(c.t - c.w / 2 - 0.3, 0.16, c.y1 + 0.15), at(c.t + c.w / 2 + 0.3, 0.16, c.y1 + 0.15), 0.36, 0.3);
      SA.span(B, 'bronze.door', a, b, N, -0.2, c.t - c.w / 2, c.t + c.w / 2, c.y0, c.y1, { uv: 1.6 });
    });
    SA.span(B, name, a, b, N, 0, tt, L, y0, y1, opt);
  };

  SA.drawStar = function (st, B, seed, doors) {
    var cx = st.cx, cz = st.cz, big = st.tiers[0].R > 60;
    st.tiers.forEach(function (t, k) {
      var P = SA.outline(st, k, false), n2 = P.length, open = k === 0 && doors && doors.length ? doors : null;
      // 1. walls, decks: glazed ribbons, string courses, fins
      if (!open) B.walls('hull', P, t.y0, t.y1, { uv: 6 });
      for (var i = 0; i < n2; i++) {
        var a = P[i], b = P[(i + 1) % n2], N = SA.edgeOut(P, i), L = Math.hypot(b[0] - a[0], b[1] - a[1]);
        var cuts = open ? SA.doorsOn(open, a, b, N) : [];
        if (open) SA.wallWithDoors(B, 'hull', a, b, N, t.y0, t.y1, cuts, { uv: 6 });
        var o = 0.10, ax = a[0] + N[0] * o, az = a[1] + N[1] * o, bx = b[0] + N[0] * o, bz = b[1] + N[1] * o;
        var inset = Math.min(2.2, L * 0.2) / L;
        t.decks.forEach(function (d, di) {
          if (d.roof) return;
          if (st.kind !== 'kiosk' && k === 0 && di === 0 && (st.kind === 'grand' || st.kind === 'satellite')) return;
          var lit = KRAND.unit(KRAND.hash(seed, KRAND.child(seed, d.id), i)) < 0.55;
          var gy0 = d.y + Math.min(1.0, d.h * 0.22), gy1 = d.y + d.h - Math.min(0.9, d.h * 0.2);
          var p0 = lerp2([ax, az], [bx, bz], inset), p1 = lerp2([ax, az], [bx, bz], 1 - inset);
          if (cuts.length && di === 0) {
            // the ribbon, broken at each doorway
            var g0 = inset * L;
            cuts.forEach(function (c) { SA.span(B, lit ? 'glassLit' : 'glass', a, b, N, o, g0, Math.min(c.t - c.w / 2 - 0.5, L - inset * L), gy0, gy1); g0 = Math.max(g0, c.t + c.w / 2 + 0.5); });
            SA.span(B, lit ? 'glassLit' : 'glass', a, b, N, o, g0, L - inset * L, gy0, gy1);
          } else B.face(lit ? 'glassLit' : 'glass', [[p0[0], gy0, p0[1]], [p1[0], gy0, p1[1]], [p1[0], gy1, p1[1]], [p0[0], gy1, p0[1]]], [N[0], 0, N[1]]);
          if (di > 0) B.beam('gold', [a[0] + N[0] * 0.18, d.y, a[1] + N[1] * 0.18], [b[0] + N[0] * 0.18, d.y, b[1] + N[1] * 0.18], 0.32, 0.32, { ends: false });
        });
        // mullion fins every ~7 m (only on the big halls: the small ones read better plain)
        if (big || st.kind === 'satellite') {
          var nf = Math.max(1, Math.floor(L / 7));
          for (var f = 1; f < nf; f++) {
            var q = lerp2(a, b, f / nf), ft = f / nf * L;
            if (cuts.some(function (c) { return Math.abs(ft - c.t) < c.w / 2 + 0.6; })) continue;
            B.beam('gold', [q[0] + N[0] * 0.22, t.y0 + 0.6, q[1] + N[1] * 0.22], [q[0] + N[0] * 0.22, t.y1 - 0.4, q[1] + N[1] * 0.22], 0.22, 0.42, { ends: false });
          }
        }
        // eave and base courses
        B.beam('gold', [a[0] + N[0] * 0.3, t.y1, a[1] + N[1] * 0.3], [b[0] + N[0] * 0.3, t.y1, b[1] + N[1] * 0.3], 0.6, 0.6, { ends: false });
        if (k === 0 && !cuts.length) B.beam('stone', [a[0] + N[0] * 0.35, t.y0 + 0.45, a[1] + N[1] * 0.35], [b[0] + N[0] * 0.35, t.y0 + 0.45, b[1] + N[1] * 0.35], 0.9, 0.9, { ends: false });
        else if (k === 0) {
          // the base course, stopped each side of a doorway
          var bt = 0, ux = (b[0] - a[0]) / L, uz = (b[1] - a[1]) / L, seg = function (t0, t1, e0, e1) {
            if (t1 - t0 > 0.05) B.beam('stone', [a[0] + ux * t0 + N[0] * 0.35, t.y0 + 0.45, a[1] + uz * t0 + N[1] * 0.35], [a[0] + ux * t1 + N[0] * 0.35, t.y0 + 0.45, a[1] + uz * t1 + N[1] * 0.35], 0.9, 0.9, { ends: true });
          };
          cuts.forEach(function (c) { seg(bt, c.t - c.w / 2 - 0.3); bt = c.t + c.w / 2 + 0.3; });
          seg(bt, L);
        }
      }
      // 2. the folded ring roof and its terrace, or the crown. The ring folds once: a steep lower skirt with stepped
      // seams (the references' chevron steps) up to a gold fold line, then a shallower upper slope to the terrace.
      if (t.ring) {
        var Q = SA.outline(st, k, true), yr = t.ring.y;
        var sm = 1 - (1 - t.ring.s) * 0.42, ym = t.y1 + t.ring.rise * 0.62, Mf = SA.scalePts(P, sm, cx, cz);
        var steps = Math.max(1, Math.round(t.ring.rise * 0.62 / 3.2));
        for (var j = 0; j < n2; j++) {
          var jj = (j + 1) % n2, shade = tone(seed, j, k * 7 + 3, 0.9, 1.06);
          var A = [P[j][0], t.y1, P[j][1]], Bp = [P[jj][0], t.y1, P[jj][1]];
          var M0 = [Mf[j][0], ym, Mf[j][1]], M1 = [Mf[jj][0], ym, Mf[jj][1]];
          var C = [Q[jj][0], yr, Q[jj][1]], D = [Q[j][0], yr, Q[j][1]];
          var Nl = B.nrm(A, Bp, M1); if (Nl[1] < 0) Nl = [-Nl[0], -Nl[1], -Nl[2]];
          var Nu = B.nrm(M0, M1, C); if (Nu[1] < 0) Nu = [-Nu[0], -Nu[1], -Nu[2]];
          B.face('roof', [A, Bp, M1, M0], Nl, { col: [shade * 0.92, shade * 0.92, shade * 0.94], uv: 5 });
          B.face('roof', [M0, M1, C, D], Nu, { col: [shade, shade, shade], uv: 5 });
          // stepped seams across the skirt, parallel to the eave
          for (var sk = 1; sk < steps; sk++) {
            var f0 = sk / steps, lift = 0.12;
            var s0 = [A[0] + (M0[0] - A[0]) * f0 + Nl[0] * lift, A[1] + (M0[1] - A[1]) * f0 + Nl[1] * lift, A[2] + (M0[2] - A[2]) * f0 + Nl[2] * lift];
            var s1 = [Bp[0] + (M1[0] - Bp[0]) * f0 + Nl[0] * lift, Bp[1] + (M1[1] - Bp[1]) * f0 + Nl[1] * lift, Bp[2] + (M1[2] - Bp[2]) * f0 + Nl[2] * lift];
            B.beam('hull', s0, s1, 0.35, 0.3, { ends: false });
          }
          B.beam('gold', [M0[0], M0[1] + 0.1, M0[2]], [M1[0], M1[1] + 0.1, M1[2]], 0.45, 0.35, { ends: false });
          // a cyan gem diamond in a gold setting at the upper facet's middle, raised off it
          var mx = (M0[0] + M1[0] + C[0] + D[0]) / 4, my = (M0[1] + M1[1] + C[1] + D[1]) / 4, mz = (M0[2] + M1[2] + C[2] + D[2]) / 4;
          var ex = [M1[0] - M0[0], M1[1] - M0[1], M1[2] - M0[2]], el = Math.hypot(ex[0], ex[1], ex[2]) || 1;
          ex = [ex[0] / el, ex[1] / el, ex[2] / el];
          var ey = [Nu[1] * ex[2] - Nu[2] * ex[1], Nu[2] * ex[0] - Nu[0] * ex[2], Nu[0] * ex[1] - Nu[1] * ex[0]];
          var gs = Math.min(2.6, Math.max(0.7, t.ring.rise * 0.09));
          var gem0 = [mx + Nu[0] * 0.08, my + Nu[1] * 0.08, mz + Nu[2] * 0.08];
          var g = function (u, v, o) { return [gem0[0] + ex[0] * u + ey[0] * v + Nu[0] * o, gem0[1] + ex[1] * u + ey[1] * v + Nu[1] * o, gem0[2] + ex[2] * u + ey[2] * v + Nu[2] * o]; };
          B.face('gold', [g(-gs * 1.05, 0, 0), g(0, -gs * 1.45, 0), g(gs * 1.05, 0, 0), g(0, gs * 1.45, 0)], Nu);
          B.face('gem', [g(-gs * 0.7, 0, 0.05), g(0, -gs, 0.05), g(gs * 0.7, 0, 0.05), g(0, gs, 0.05)], Nu);
          // gold ridges up the points' creases
          if (j % 2 === 0) {
            B.beam('gold', [A[0], A[1] + 0.2, A[2]], [M0[0], M0[1] + 0.2, M0[2]], 0.7, 0.5);
            B.beam('gold', [M0[0], M0[1] + 0.2, M0[2]], [D[0], D[1] + 0.2, D[2]], 0.6, 0.45);
          }
        }
        B.fan('stone', Q, cx, cz, yr, { uv: 5, col: [0.8, 0.8, 0.82] });
        // a gold kerb round the terrace edge
        for (var e = 0; e < n2; e++) B.beam('gold', [Q[e][0], yr + 0.3, Q[e][1]], [Q[(e + 1) % n2][0], yr + 0.3, Q[(e + 1) % n2][1]], 0.5, 0.6, { ends: false });
        // finial pillars on the terrace tips
        for (var tp = 0; tp < n2; tp += 2) {
          var tq = lerp2(Q[tp], [cx, cz], Math.min(0.08, 4 / t.R));
          var ph = 3 + t.R * 0.05, pr = Math.max(0.35, t.R * 0.006);
          B.cyl('hull', tq[0], tq[1], yr, yr + ph, pr, pr * 0.85, 6);
          B.cyl('gold', tq[0], tq[1], yr + ph, yr + ph + pr * 2.4, pr * 1.25, 0, 6);
        }
      } else if (t.crown) {
        var yc = t.crown.y;
        for (var m = 0; m < n2; m++) {
          var ca = P[m], cb = P[(m + 1) % n2];
          var A2 = [ca[0], t.y1, ca[1]], B2 = [cb[0], t.y1, cb[1]], Cc = [cx, yc, cz];
          var N2 = B.nrm(A2, B2, Cc);
          if (N2[1] < 0) N2 = [-N2[0], -N2[1], -N2[2]];
          var sh = tone(seed, m, k * 7 + 5, 0.88, 1.06);
          B.face('roof', [A2, B2, Cc], N2, { col: [sh, sh, sh], uv: 5 });
          if (m % 2 === 0) B.beam('gold', [ca[0], t.y1 + 0.15, ca[1]], [cx, yc + 0.1, cz], Math.max(0.25, t.R * 0.02), Math.max(0.2, t.R * 0.015));
          else if (t.crown.rise > 8) {
            // a gem low on each valley face
            var gx = ca[0] + (cx - ca[0]) * 0.22, gz = ca[1] + (cz - ca[1]) * 0.22, gy = t.y1 + (yc - t.y1) * 0.22;
            var gn = N2, gsz = Math.max(0.5, t.crown.rise * 0.07);
            B.face('gem', [[gx - gn[2] * gsz, gy + 0.05, gz + gn[0] * gsz], [gx + gn[0] * 0.08, gy - gsz * 1.3, gz + gn[2] * 0.08],
              [gx + gn[2] * gsz, gy + 0.05, gz - gn[0] * gsz], [gx + gn[0] * 0.08, gy + gsz * 1.3, gz + gn[2] * 0.08]], gn);
          }
        }
      }
    });
    // 3. the spire
    var sp = st.spire, top = st.tiers[st.tiers.length - 1], sr = Math.max(0.25, top.R * 0.07);
    var s0 = sp.y0 - (top.crown ? top.crown.rise * 0.35 : 0);
    B.cyl('hull', cx, cz, s0, sp.y1 - sp.h * 0.18, sr, sr * 0.45, 8);
    var nb = Math.max(1, Math.round(sp.h / 9));
    for (var bi = 1; bi <= nb; bi++) {
      var by = sp.y0 + (sp.h * 0.75) * bi / (nb + 1), br = sr * (1 - 0.55 * (by - s0) / (sp.y1 - s0)) * 1.35;
      B.cyl('gold', cx, cz, by - 0.25, by + 0.25, br, br, 8);
    }
    B.cyl('gold', cx, cz, sp.y1 - sp.h * 0.18, sp.y1 - sp.h * 0.08, sr * 0.7, sr * 0.25, 8);
    B.cyl('gem', cx, cz, sp.y1 - sp.h * 0.08, sp.y1, sr * 0.55, 0, 4);
  };

  // A notched gable gate (SA.gateFace) facing +z at (x, z), base y0, depth d; with its gold frame, arch glow and gems.
  // opt.door: a glazed door leaf filling the arch at mid-depth (the Grand Star's portal); else the arch is open.
  SA.drawGate = function (g, B, opt) {
    opt = opt || {};
    var F = SA.gateFace(g), tri = SA.earcut(F.face), hd = g.d / 2, y0 = g.y0, X = g.x, Z = g.z;
    function W(p, zz) { return [X + p[0], y0 + p[1], Z + zz]; }
    tri.forEach(function (t) {
      B.face('hull', [W(F.face[t[0]], hd), W(F.face[t[1]], hd), W(F.face[t[2]], hd)], [0, 0, 1]);
      B.face('hull', [W(F.face[t[0]], -hd), W(F.face[t[2]], -hd), W(F.face[t[1]], -hd)], [0, 0, -1]);
    });
    for (var i = 0; i < F.face.length; i++) {
      var a = F.face[i], b = F.face[(i + 1) % F.face.length];
      var A = W(a, hd), Bq = W(b, hd), C = W(b, -hd), D = W(a, -hd);
      var ex = b[0] - a[0], ey = b[1] - a[1], N = [ey, -ex, 0];
      // the face polygon is counter-clockwise: (ey, -ex) points out of it
      B.face('hull', [A, Bq, C, D], N, { uv: 5 });
    }
    // gold frame: the gable's edges and the arch's, set proud of the front face; a second inner line, the glow line
    var fz = hd + 0.25, hw = g.w / 2;
    var gab = [[-hw, g.wall], [0, g.wall + g.rise], [hw, g.wall]];
    B.beam('gold', W(gab[0], fz), W(gab[1], fz), 0.9, 0.5);
    B.beam('gold', W(gab[1], fz), W(gab[2], fz), 0.9, 0.5);
    var inner = [[-hw + 3, g.wall - 1], [0, g.wall + g.rise - 4.2], [hw - 3, g.wall - 1]];
    B.beam('gold', W(inner[0], fz), W(inner[1], fz), 0.45, 0.4);
    B.beam('gold', W(inner[1], fz), W(inner[2], fz), 0.45, 0.4);
    B.beam('gold', W([-hw, 0.2], fz), W([-hw, g.wall], fz), 0.7, 0.5);
    B.beam('gold', W([hw, 0.2], fz), W([hw, g.wall], fz), 0.7, 0.5);
    for (var k = 0; k + 1 < F.arch.length; k++) {
      var p = F.arch[k], q = F.arch[k + 1];
      B.beam('gold', W([p[0] * 1.18 + (p[0] < 0 ? -0.6 : 0.6), p[1] * 1.04 + 0.6], fz), W([q[0] * 1.18 + (q[0] < 0 ? -0.6 : 0.6), q[1] * 1.04 + 0.6], fz), 0.8, 0.5);
      B.beam('gem', W([p[0] * 1.06 + (p[0] < 0 ? -0.15 : 0.15), p[1] * 1.015 + 0.2], fz - 0.05), W([q[0] * 1.06 + (q[0] < 0 ? -0.15 : 0.15), q[1] * 1.015 + 0.2], fz - 0.05), 0.28, 0.3);
    }
    // vertical gold lines up the gable (the reference's circuit lines) and gems down the piers
    for (var v = 1; v <= 3; v++) {
      [-1, 1].forEach(function (sd) {
        var x = sd * (g.archW / 2 + v * (hw - g.archW / 2) / 4.2);
        var ytop = g.wall + g.rise * (1 - Math.abs(x) / hw) - 2.5;
        B.beam('gold', W([x, 1.2], fz - 0.1), W([x, ytop], fz - 0.1), 0.22, 0.3);
      });
    }
    [-1, 1].forEach(function (sd) {
      var gx = sd * (g.archW / 2 + (hw - g.archW / 2) * 0.5);
      [0.25, 0.48, 0.71].forEach(function (f) {
        var gy = g.wall * f, s = Math.min(1.3, g.w * 0.025);
        B.face('gold', [W([gx - s * 1.3, gy], fz + 0.05), W([gx, gy - s * 1.8], fz + 0.05), W([gx + s * 1.3, gy], fz + 0.05), W([gx, gy + s * 1.8], fz + 0.05)], [0, 0, 1]);
        B.face('gem', [W([gx - s, gy], fz + 0.1), W([gx, gy - s * 1.4], fz + 0.1), W([gx + s, gy], fz + 0.1), W([gx, gy + s * 1.4], fz + 0.1)], [0, 0, 1]);
      });
    });
    var ap = W([0, g.wall + g.rise - 7.5], fz + 0.1), gsz = Math.min(2.2, g.w * 0.04);
    B.face('gem', [[ap[0] - gsz, ap[1], ap[2]], [ap[0], ap[1] - gsz * 1.4, ap[2]], [ap[0] + gsz, ap[1], ap[2]], [ap[0], ap[1] + gsz * 1.4, ap[2]]], [0, 0, 1]);
    // the apex finials: a pair of gold-capped spikes like the reference's twin pinnacles
    [-1.4, 1.4].forEach(function (dx) {
      var top = [X + dx, y0 + g.wall + g.rise - 0.6, Z];
      B.cyl('hull', top[0], top[2], top[1], top[1] + g.rise * 0.22, 0.45, 0.35, 6);
      B.cyl('gold', top[0], top[2], top[1] + g.rise * 0.22, top[1] + g.rise * 0.22 + 1.6, 0.7, 0, 6);
    });
    if (opt.door) {
      var dp = F.arch.map(function (p) { return W(p, 0); }), dt = SA.earcut(F.arch);
      dt.forEach(function (t) { B.face('glassLit', [dp[t[0]], dp[t[1]], dp[t[2]]], [0, 0, 1]); });
    }
  };

  // A fort turret: a hull drum with gold bands and a faceted eight-point crown
  SA.drawTurret = function (t, base, B) {
    B.cyl('hull', t.x, t.z, base - 4, base + t.h, t.r, t.r * 0.86, 12);
    B.cyl('gold', t.x, t.z, base + t.h - 1.4, base + t.h - 0.6, t.r * 0.95, t.r * 0.95, 12);
    B.cyl('gold', t.x, t.z, base + 2.4, base + 3.0, t.r * 1.02, t.r * 1.02, 12);
    var crown = SA.starPts(8, t.r * 1.35, t.r * 0.95, 0, t.x, t.z), yc = base + t.h, apex = [t.x, yc + 7, t.z];
    for (var i = 0; i < crown.length; i++) {
      var a = crown[i], b = crown[(i + 1) % crown.length];
      var A = [a[0], yc, a[1]], C = [b[0], yc, b[1]];
      var N = B.nrm(A, C, apex);
      if (N[1] < 0) N = [-N[0], -N[1], -N[2]];
      B.face('roof', [A, C, apex], N);
    }
    B.fan('roof', crown, t.x, t.z, yc, { down: true });
    B.cyl('gold', t.x, t.z, yc + 6.6, yc + 9, 0.45, 0, 6);
  };
})();
