// ================================================================= STAR ARCOLOGY — star geometry  [G data]
// Pure plane geometry of star plans: no THREE, no DOM. Every draw, audit and Godot export reads these.
//   SA.starPts(n, R, r, rot, cx, cz)   2n outline points [x, z], tip first (angle rot), alternating tip / valley
//   SA.scalePts(pts, s, cx, cz)        the outline scaled about its centre (a star is star-shaped about its centre)
//   SA.inPoly(x, z, pts)               point in polygon (even-odd)
//   SA.polyArea(pts)                   absolute shoelace area, m2
//   SA.polyInside(inner, outer, pad)   every inner vertex inside outer and at least pad from its edges: {ok, worst}
//   SA.segDist(px, pz, a, b)           distance from a point to the segment a-b
//   SA.starDist(x, z, pts)             distance to the outline (positive), with inPoly telling the side
// Axes: y up, metres, x east, z south (the repo convention); angle 0 is +x, angle PI/2 is +z (south).
var SA = (typeof SA !== 'undefined' && SA) ? SA : {};
(function () {
  'use strict';
  var TAU = Math.PI * 2;

  SA.TAU = TAU;
  SA.r3 = function (v) { return Math.round(v * 1000) / 1000; };

  SA.starPts = function (n, R, r, rot, cx, cz) {
    var out = [], ox = cx == null ? 0 : cx, oz = cz == null ? 0 : cz, a0 = rot == null ? 0 : rot;
    for (var i = 0; i < n * 2; i++) {
      var a = a0 + i * Math.PI / n, rad = i % 2 === 0 ? R : r;
      out.push([SA.r3(ox + rad * Math.cos(a)), SA.r3(oz + rad * Math.sin(a))]);
    }
    return out;
  };

  SA.scalePts = function (pts, s, cx, cz) {
    var ox = cx == null ? 0 : cx, oz = cz == null ? 0 : cz;
    return pts.map(function (p) { return [ox + (p[0] - ox) * s, oz + (p[1] - oz) * s]; });
  };

  SA.inPoly = function (x, z, pts) {
    var inside = false;
    for (var i = 0, j = pts.length - 1; i < pts.length; j = i++) {
      var xi = pts[i][0], zi = pts[i][1], xj = pts[j][0], zj = pts[j][1];
      if (((zi > z) !== (zj > z)) && (x < (xj - xi) * (z - zi) / (zj - zi) + xi)) inside = !inside;
    }
    return inside;
  };

  SA.polyArea = function (pts) {
    var a = 0;
    for (var i = 0, j = pts.length - 1; i < pts.length; j = i++) a += pts[j][0] * pts[i][1] - pts[i][0] * pts[j][1];
    return Math.abs(a) * 0.5;
  };

  SA.segDist = function (px, pz, a, b) {
    var dx = b[0] - a[0], dz = b[1] - a[1], L2 = dx * dx + dz * dz;
    var t = L2 > 0 ? ((px - a[0]) * dx + (pz - a[1]) * dz) / L2 : 0;
    t = t < 0 ? 0 : (t > 1 ? 1 : t);
    return Math.hypot(px - (a[0] + dx * t), pz - (a[1] + dz * t));
  };

  SA.starDist = function (x, z, pts) {
    var d = Infinity;
    for (var i = 0; i < pts.length; i++) d = Math.min(d, SA.segDist(x, z, pts[i], pts[(i + 1) % pts.length]));
    return d;
  };

  SA.polyInside = function (inner, outer, pad) {
    var p = pad == null ? 0 : pad, worst = Infinity;
    for (var i = 0; i < inner.length; i++) {
      var q = inner[i];
      var d = SA.starDist(q[0], q[1], outer) * (SA.inPoly(q[0], q[1], outer) ? 1 : -1);
      if (d < worst) worst = d;
    }
    return { ok: worst >= p, worst: SA.r3(worst) };
  };
})();

// Ear clipping for a simple polygon (the gate's notched gable): pts [[x, y], ...] in either winding -> [[i, j, k], ...]
// wound as the polygon is. Pure; used by the drawing and by a Godot port alike.
(function () {
  'use strict';
  function area2(p) { var a = 0; for (var i = 0, j = p.length - 1; i < p.length; j = i++) a += p[j][0] * p[i][1] - p[i][0] * p[j][1]; return a; }
  function inTri(p, a, b, c) {
    var d1 = (p[0] - b[0]) * (a[1] - b[1]) - (a[0] - b[0]) * (p[1] - b[1]);
    var d2 = (p[0] - c[0]) * (b[1] - c[1]) - (b[0] - c[0]) * (p[1] - c[1]);
    var d3 = (p[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (p[1] - a[1]);
    return !((d1 < 0 || d2 < 0 || d3 < 0) && (d1 > 0 || d2 > 0 || d3 > 0));
  }
  SA.earcut = function (pts) {
    var sgn = area2(pts) > 0 ? 1 : -1, V = pts.map(function (p, i) { return i; }), out = [], guard = 0;
    while (V.length > 3 && guard++ < 4000) {
      var cut = false;
      for (var k = 0; k < V.length; k++) {
        var ia = V[(k + V.length - 1) % V.length], ib = V[k], ic = V[(k + 1) % V.length];
        var a = pts[ia], b = pts[ib], c = pts[ic];
        var cr = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]);
        if (cr * sgn <= 1e-9) continue;
        var any = false;
        for (var m = 0; m < V.length && !any; m++) {
          var im = V[m];
          if (im === ia || im === ib || im === ic) continue;
          if (inTri(pts[im], a, b, c)) any = true;
        }
        if (any) continue;
        out.push([ia, ib, ic]);
        V.splice(k, 1);
        cut = true;
        break;
      }
      if (!cut) break;
    }
    if (V.length === 3) out.push([V[0], V[1], V[2]]);
    return out;
  };

  // The notched gable of a gate seen front-on: a pointed gable (wall, rise) with a pointed arch (archW, archH) cut from
  // its foot. Local x across, y up; counter-clockwise. Also the arch alone, for its trim.
  SA.gateFace = function (g) {
    var hw = g.w * 0.5, aw = g.archW * 0.5, spring = g.archH * 0.55, Hh = g.archH - spring;
    var c = (Hh * Hh - aw * aw) / (2 * aw), rho = c + aw, arch = [];
    var a1 = Math.atan2(Hh, -c);
    for (var i = 0; i <= 8; i++) {
      var t = Math.PI + (a1 - Math.PI) * (i / 8);
      arch.push([c + rho * Math.cos(t), spring + rho * Math.sin(t)]);
    }
    var right = arch.slice(0, 8).reverse().map(function (p) { return [-p[0], p[1]]; });
    var archPts = [[-aw, 0]].concat(arch, right, [[aw, 0]]);
    var face = [[-hw, 0], [-aw, 0]].concat(arch, right, [[aw, 0], [hw, 0], [hw, g.wall], [0, g.wall + g.rise], [-hw, g.wall]]);
    // left foot, over the arch, right foot, up the right side, the apex, down the left: counter-clockwise
    return { face: face, arch: archPts };
  };
})();

// The outward normal [nx, nz] of edge i (pts[i] -> pts[i+1]) of a simple polygon, whatever its winding
SA.edgeOut = function (pts, i) {
  var a = pts[i], b = pts[(i + 1) % pts.length], dx = b[0] - a[0], dz = b[1] - a[1], L = Math.hypot(dx, dz) || 1;
  var nx = dz / L, nz = -dx / L, mx = (a[0] + b[0]) / 2, mz = (a[1] + b[1]) / 2;
  if (SA.inPoly(mx + nx * 0.05, mz + nz * 0.05, pts)) { nx = -nx; nz = -nz; }
  return [nx, nz];
};
