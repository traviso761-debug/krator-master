/* ============================== CORE GROUNDCOVER: THE COVER GRID ([G data]) ==============================
   Where grass may grow inside a settlement (core/groundcover/README.md): one byte a cell, one class a cell, the
   classes and their densities below. No THREE, no DOM, no canvas, no randomness: geometry on plain records, so Godot
   reads the same grid (KGCOVER.export).

   KGCOVER.create({x0, z0, x1, z1, cell, density, wear}) -> C          an empty cover (every cell 'none')
   KGCOVER.stamp(C, shape, cls, grow)                                  a shape (README.md, "Shapes") into the grid
   KGCOVER.poly / seg / line / disc / box / obb(C, ..., cls, grow)     the same, by kind
   KGCOVER.finish(C) -> C                                              the wear (distance to the nearest denied cell)
   KGCOVER.at(C, x, z) -> code   .name(C, x, z)   .grass(C, x, z)   .density(C, x, z) -> 0..1 | null (none)
   KGCOVER.stats(C) -> {cell, cells, area: {name: m2}}
   KGCOVER.export(C) / KGCOVER.load(rec)

   A denied class (KGCOVER.DENY) is stamped grown by half the cell's diagonal, so every point of a grass cell, not
   only its centre, is clear of the shape. A stamp never lowers a cell's priority (KGCOVER.PRI). */
(function () {
  'use strict';
  var root = typeof globalThis !== 'undefined' ? globalThis : this;
  var K = root.KGCOVER || (root.KGCOVER = {});
  K.version = 1;
  var CLS = K.CLS = { NONE: 0, OPEN: 1, YARD: 2, LAWN: 3, VERGE: 4, ORCHARD: 5, BARE: 6, COURT: 7, STREET: 8, FOOT: 9, FLOOR: 10, WATER: 11 };
  K.NAMES = ['none', 'open', 'yard', 'lawn', 'verge', 'orchard', 'bare', 'court', 'street', 'foot', 'floor', 'water'];
  K.PRI = [0, 1, 2, 3, 2, 3, 4, 5, 6, 7, 8, 9];
  K.GRASS = [false, true, true, true, true, true, false, false, false, false, false, false];
  K.DENY = [false, false, false, false, false, false, false, true, true, true, true, true];
  K.DENSITY = [0, 0.5, 0.7, 1, 0.6, 0.8, 0, 0, 0, 0, 0, 0];
  K.WEAR = 2.5;            /* metres over which grass thins toward a denied cell */
  K.WEAR_FLOOR = 0.3;      /* the density's share left at a denied cell's edge */

  /* a class by code or name ('yard', 'YARD', 2) */
  K.code = function (c) {
    if (typeof c === 'number') return c;
    var k = String(c).toUpperCase();
    if (!(k in CLS)) throw new Error('KGCOVER: no class ' + c);
    return CLS[k];
  };

  K.create = function (o) {
    var cell = o.cell == null ? 1 : +o.cell;
    if (!(cell > 0)) throw new Error('KGCOVER.create: cell must be > 0');
    var x0 = Math.floor(o.x0 / cell) * cell, z0 = Math.floor(o.z0 / cell) * cell;
    var nx = Math.max(1, Math.ceil((o.x1 - x0) / cell)), nz = Math.max(1, Math.ceil((o.z1 - z0) / cell));
    if (nx * nz > 32e6) throw new Error('KGCOVER.create: ' + nx + ' x ' + nz + ' cells is too many (cell ' + cell + ' m)');
    var den = K.DENSITY.slice();
    if (o.density) for (var k in o.density) den[K.code(k)] = +o.density[k];
    return { format: 'krator-gcover', x0: x0, z0: z0, cell: cell, nx: nx, nz: nz, hd: cell * Math.SQRT1_2,
      cls: new Uint8Array(nx * nz), dist: null, density: den, wear: o.wear == null ? K.WEAR : +o.wear };
  };

  /* ---------------------------------------------------------------- indices */
  K.idx = function (C, x, z) {
    var i = Math.floor((x - C.x0) / C.cell), j = Math.floor((z - C.z0) / C.cell);
    return (i >= 0 && j >= 0 && i < C.nx && j < C.nz) ? j * C.nx + i : -1;   /* NaN falls outside */
  };
  K.cx = function (C, i) { return C.x0 + (i + 0.5) * C.cell; };
  K.cz = function (C, j) { return C.z0 + (j + 0.5) * C.cell; };

  function put(C, k, code) { if (K.PRI[code] >= K.PRI[C.cls[k]]) C.cls[k] = code; }
  /* how far a stamp of this class reaches past its shape: denied classes by the half diagonal */
  function reach(C, code, grow) { return (grow == null ? 0 : +grow) + (K.DENY[code] ? C.hd : 0); }

  /* visit each cell whose centre lies inside polygon P (even-odd, the scanline of core/city's raster) */
  K.eachInPoly = function (C, P, fn) {
    if (!P || P.length < 3) return;
    var z0 = Infinity, z1 = -Infinity, n = P.length;
    for (var q = 0; q < n; q++) { z0 = Math.min(z0, P[q][1]); z1 = Math.max(z1, P[q][1]); }
    var j0 = Math.max(0, Math.floor((z0 - C.z0) / C.cell - 0.5)), j1 = Math.min(C.nz - 1, Math.ceil((z1 - C.z0) / C.cell - 0.5));
    for (var j = j0; j <= j1; j++) {
      var z = K.cz(C, j), xs = [];
      for (var a = 0, b = n - 1; a < n; b = a++) {
        var p = P[a], r = P[b];
        if ((p[1] > z) !== (r[1] > z)) xs.push(p[0] + (z - p[1]) * (r[0] - p[0]) / (r[1] - p[1]));
      }
      xs.sort(function (m, w) { return m - w; });
      for (var k = 0; k + 1 < xs.length; k += 2) {
        var i0 = Math.max(0, Math.ceil((xs[k] - C.x0) / C.cell - 0.5)), i1 = Math.min(C.nx - 1, Math.floor((xs[k + 1] - C.x0) / C.cell - 0.5));
        for (var i = i0; i <= i1; i++) fn(j * C.nx + i, i, j);
      }
    }
  };
  function segDist(px, pz, a, b) {
    var dx = b[0] - a[0], dz = b[1] - a[1], l2 = dx * dx + dz * dz;
    var t = l2 ? Math.max(0, Math.min(1, ((px - a[0]) * dx + (pz - a[1]) * dz) / l2)) : 0;
    return Math.hypot(px - a[0] - dx * t, pz - a[1] - dz * t);
  }
  K.segDist = segDist;
  /* visit each cell whose centre lies within r of segment ab */
  K.eachNearSeg = function (C, a, b, r, fn) {
    if (!(r > 0)) return;
    var i0 = Math.max(0, Math.floor((Math.min(a[0], b[0]) - r - C.x0) / C.cell)), i1 = Math.min(C.nx - 1, Math.floor((Math.max(a[0], b[0]) + r - C.x0) / C.cell));
    var j0 = Math.max(0, Math.floor((Math.min(a[1], b[1]) - r - C.z0) / C.cell)), j1 = Math.min(C.nz - 1, Math.floor((Math.max(a[1], b[1]) + r - C.z0) / C.cell));
    for (var j = j0; j <= j1; j++) { var z = K.cz(C, j); for (var i = i0; i <= i1; i++) if (segDist(K.cx(C, i), z, a, b) <= r) fn(j * C.nx + i, i, j); }
  };

  /* ---------------------------------------------------------------- stamps */
  K.poly = function (C, P, cls, grow) {
    var code = K.code(cls), g = reach(C, code, grow), f = function (k) { put(C, k, code); };
    K.eachInPoly(C, P, f);
    if (g > 0) for (var a = 0, b = P.length - 1; a < P.length; b = a++) K.eachNearSeg(C, P[b], P[a], g, f);
  };
  K.seg = function (C, a, b, r, cls, grow) {
    var code = K.code(cls);
    K.eachNearSeg(C, a, b, r + reach(C, code, grow), function (k) { put(C, k, code); });
  };
  K.line = function (C, pts, w, cls, grow) {
    if (!pts || !pts.length) return;
    if (pts.length === 1) { K.disc(C, pts[0][0], pts[0][1], w / 2, cls, grow); return; }
    for (var s = 1; s < pts.length; s++) K.seg(C, pts[s - 1], pts[s], w / 2, cls, grow);
  };
  K.disc = function (C, x, z, r, cls, grow) { K.seg(C, [x, z], [x, z], r, cls, grow); };
  /* an oriented box {x, z, hx, hz, ry}: three's yaw, local x to (cos ry, -sin ry), local z to (sin ry, cos ry) */
  K.boxCorners = function (o, grow) {
    var g = grow == null ? 0 : +grow, c = Math.cos(o.ry || 0), s = Math.sin(o.ry || 0), hx = o.hx + g, hz = o.hz + g;
    return [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(function (q) { return [o.x + q[0] * hx * c + q[1] * hz * s, o.z - q[0] * hx * s + q[1] * hz * c]; });
  };
  /* core/city's OBB {c, u, hw, hd} (v = perp(u) = [-u[1], u[0]]) */
  K.obbCorners = function (o, grow) {
    var g = grow == null ? 0 : +grow, u = o.u, v = [-u[1], u[0]], a = [u[0] * (o.hw + g), u[1] * (o.hw + g)], b = [v[0] * (o.hd + g), v[1] * (o.hd + g)], c = o.c;
    return [[c[0] + a[0] + b[0], c[1] + a[1] + b[1]], [c[0] - a[0] + b[0], c[1] - a[1] + b[1]], [c[0] - a[0] - b[0], c[1] - a[1] - b[1]], [c[0] + a[0] - b[0], c[1] + a[1] - b[1]]];
  };
  K.box = function (C, o, cls, grow) { K.poly(C, K.boxCorners(o), cls, grow); };
  K.obb = function (C, o, cls, grow) { K.poly(C, K.obbCorners(o), cls, grow); };
  /* any shape (README.md, "Shapes") */
  K.stamp = function (C, sh, cls, grow) {
    if (!sh) return;
    var g = (grow == null ? 0 : +grow) + (sh.grow == null ? 0 : +sh.grow);
    if (Array.isArray(sh)) K.poly(C, sh, cls, g);
    else if (sh.poly) K.poly(C, sh.poly, cls, g);
    else if (sh.pts) K.line(C, sh.pts, sh.w == null ? 1 : +sh.w, cls, g);
    else if (sh.c && sh.u) K.obb(C, sh, cls, g);
    else if (sh.hx != null) K.box(C, sh, cls, g);
    else if (sh.r != null) K.disc(C, sh.x, sh.z, +sh.r, cls, g);
    else throw new Error('KGCOVER.stamp: a shape needs poly, pts, c+u, hx+hz or r');
  };
  K.stampAll = function (C, list, cls, grow) { (list || []).forEach(function (sh) { K.stamp(C, sh, cls, grow); }); };
  /* the shape's exact distance test (no grid): is (x, z) within `pad` of it? */
  K.inShape = function (sh, x, z, pad) {
    pad = pad == null ? 0 : +pad;
    var g = pad + (sh.grow == null ? 0 : +sh.grow);
    var P = Array.isArray(sh) ? sh : sh.poly ? sh.poly : (sh.c && sh.u) ? K.obbCorners(sh) : sh.hx != null ? K.boxCorners(sh) : null;
    if (P) {
      if (K.inPoly(P, x, z)) return true;
      if (g > 0) for (var a = 0, b = P.length - 1; a < P.length; b = a++) if (segDist(x, z, P[b], P[a]) <= g) return true;
      return false;
    }
    if (sh.pts) { for (var s = 1; s < sh.pts.length; s++) if (segDist(x, z, sh.pts[s - 1], sh.pts[s]) <= (sh.w == null ? 1 : sh.w) / 2 + g) return true; return sh.pts.length === 1 && Math.hypot(x - sh.pts[0][0], z - sh.pts[0][1]) <= (sh.w == null ? 1 : sh.w) / 2 + g; }
    if (sh.r != null) return Math.hypot(x - sh.x, z - sh.z) <= sh.r + g;
    return false;
  };
  K.inPoly = function (P, x, z) {
    var inside = false;
    for (var a = 0, b = P.length - 1; a < P.length; b = a++) {
      var p = P[a], q = P[b];
      if ((p[1] > z) !== (q[1] > z) && x < p[0] + (z - p[1]) * (q[0] - p[0]) / (q[1] - p[1])) inside = !inside;
    }
    return inside;
  };

  /* ---------------------------------------------------------------- the wear: a chamfer distance (in tenths of a cell, one byte: it
     saturates at 25.5 cells, past any wear) to the nearest denied cell */
  K.finish = function (C) {
    var nx = C.nx, nz = C.nz, N = nx * nz, D = new Uint8Array(N), BIG = 255, A = 10, B = 14, cls = C.cls;
    for (var k = 0; k < N; k++) D[k] = K.DENY[cls[k]] ? 0 : BIG;
    var lo = function (k, v) { if (v < D[k]) D[k] = v; };
    for (var j = 0; j < nz; j++) for (var i = 0; i < nx; i++) {
      var q = j * nx + i, d = D[q];
      if (i > 0) d = Math.min(d, D[q - 1] + A);
      if (j > 0) { d = Math.min(d, D[q - nx] + A); if (i > 0) d = Math.min(d, D[q - nx - 1] + B); if (i < nx - 1) d = Math.min(d, D[q - nx + 1] + B); }
      D[q] = Math.min(BIG, d);
    }
    for (var j2 = nz - 1; j2 >= 0; j2--) for (var i2 = nx - 1; i2 >= 0; i2--) {
      var q2 = j2 * nx + i2, d2 = D[q2];
      if (i2 < nx - 1) d2 = Math.min(d2, D[q2 + 1] + A);
      if (j2 < nz - 1) { d2 = Math.min(d2, D[q2 + nx] + A); if (i2 < nx - 1) d2 = Math.min(d2, D[q2 + nx + 1] + B); if (i2 > 0) d2 = Math.min(d2, D[q2 + nx - 1] + B); }
      lo(q2, Math.min(BIG, d2));
    }
    C.dist = D;
    return C;
  };

  /* ---------------------------------------------------------------- queries */
  K.at = function (C, x, z) { var k = K.idx(C, x, z); return k < 0 ? CLS.NONE : C.cls[k]; };
  K.name = function (C, x, z) { return K.NAMES[K.at(C, x, z)]; };
  K.grass = function (C, x, z) { return K.GRASS[K.at(C, x, z)]; };
  K.denied = function (C, x, z) { return K.DENY[K.at(C, x, z)]; };
  /* the class's density times the wear; null on 'none' (the host's ground), 0 on every class that grows no grass */
  K.density = function (C, x, z) {
    var k = K.idx(C, x, z); if (k < 0) return null;
    var c = C.cls[k]; if (c === CLS.NONE) return null;
    if (!K.GRASS[c]) return 0;
    var d = C.density[c];
    if (C.dist && C.wear > 0) {
      var m = C.dist[k] * 0.1 * C.cell, t = Math.max(0, Math.min(1, m / C.wear));
      d *= K.WEAR_FLOOR + (1 - K.WEAR_FLOOR) * t * t * (3 - 2 * t);
    }
    return d;
  };
  K.stats = function (C) {
    var n = new Array(K.NAMES.length).fill(0), a = {}, cells = C.cls.length;
    for (var k = 0; k < cells; k++) n[C.cls[k]]++;
    K.NAMES.forEach(function (nm, i) { a[nm] = +(n[i] * C.cell * C.cell).toFixed(1); });
    return { cell: C.cell, nx: C.nx, nz: C.nz, cells: cells, area: a };
  };

  /* ---------------------------------------------------------------- export and load (the record Godot reads) */
  K.export = function (C) {
    var rle = [], cls = C.cls, N = cls.length, cur = cls[0], run = 0;
    for (var k = 0; k < N; k++) { if (cls[k] === cur) run++; else { rle.push(cur, run); cur = cls[k]; run = 1; } }
    if (N) rle.push(cur, run);
    return { format: 'krator-gcover', version: K.version, x0: C.x0, z0: C.z0, cell: C.cell, nx: C.nx, nz: C.nz,
      names: K.NAMES.slice(), density: C.density.slice(), wear: C.wear, rle: rle };
  };
  K.load = function (rec) {
    if (!rec || rec.format !== 'krator-gcover') throw new Error('KGCOVER.load: not a krator-gcover record');
    if (rec.version !== K.version) throw new Error('KGCOVER.load: version ' + rec.version + ', this reads ' + K.version);
    var C = K.create({ x0: rec.x0, z0: rec.z0, x1: rec.x0 + rec.nx * rec.cell, z1: rec.z0 + rec.nz * rec.cell, cell: rec.cell, wear: rec.wear });
    if (C.nx !== rec.nx || C.nz !== rec.nz) throw new Error('KGCOVER.load: the grid does not match its size');
    if (rec.density) C.density = rec.density.slice();
    var p = 0, R = rec.rle;
    for (var q = 0; q < R.length; q += 2) { C.cls.fill(R[q], p, p + R[q + 1]); p += R[q + 1]; }
    if (p !== C.cls.length) throw new Error('KGCOVER.load: the runs hold ' + p + ' cells, the grid ' + C.cls.length);
    return K.finish(C);
  };

  /* the bounds of a list of points and shapes, padded */
  K.bounds = function (pts, pad) {
    var b = [Infinity, Infinity, -Infinity, -Infinity], p = pad == null ? 0 : +pad;
    pts.forEach(function (q) { if (!q || !isFinite(q[0]) || !isFinite(q[1])) return; b[0] = Math.min(b[0], q[0]); b[1] = Math.min(b[1], q[1]); b[2] = Math.max(b[2], q[0]); b[3] = Math.max(b[3], q[1]); });
    if (!(b[0] <= b[2])) return null;
    return [b[0] - p, b[1] - p, b[2] + p, b[3] + p];
  };
  if (typeof module !== 'undefined' && module.exports) module.exports = K;
})();
