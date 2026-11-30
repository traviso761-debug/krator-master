/* ============================== CORE GROUNDCOVER: A CORE/CITY PLAN TO A COVER ([G data]) ==============================
   KGCOVER.fromCity(o) -> C       o: {R, OCC, plan: {ways, lots, greens, zone}, cell, bounds, pad, free, court, kerb,
                                   drip, path, extra: {class: [shapes]}, water(x, z), density, wear}
   KGCOVER.cityExact(plan, o) -> (x, z) -> reason | null     the independent check: the ways and the footprints, no grid
   KGCOVER.exactOf(list) -> (x, z) -> reason | null          list: [{shape, why}], bucketed (README.md, "Shapes")
   core/groundcover/README.md, "core/city settlements", has the rules in order. Reads the raster through R.idx, R.occ
   and R.own and the plan's records; writes nothing back. */
(function () {
  'use strict';
  var root = typeof globalThis !== 'undefined' ? globalThis : this;
  var K = root.KGCOVER;
  if (!K || !K.create) throw new Error('core/groundcover: load 10-gcover-core.js before 20-gcover-city.js');
  var CLS = K.CLS;
  K.COURT_CLASSES = ['shop', 'tavern', 'inn', 'civic', 'landmark', 'market', 'temple'];
  /* the extras' stamping order does not matter (a stamp never lowers a cell's priority); this order reads well */
  K.EXTRA_ORDER = ['open', 'yard', 'verge', 'lawn', 'orchard', 'bare', 'court', 'street', 'foot', 'floor', 'water'];

  function nearestOn(P, c) {
    var best = Infinity, bp = P[0];
    for (var i = 0; i + 1 < P.length; i++) {
      var a = P[i], b = P[i + 1], dx = b[0] - a[0], dz = b[1] - a[1], l2 = dx * dx + dz * dz;
      var t = l2 ? Math.max(0, Math.min(1, ((c[0] - a[0]) * dx + (c[1] - a[1]) * dz) / l2)) : 0, q = [a[0] + dx * t, a[1] + dz * t];
      var d = Math.hypot(c[0] - q[0], c[1] - q[1]); if (d < best) { best = d; bp = q; }
    }
    return bp;
  }
  K.nearestOn = nearestOn;
  /* a lot's footprint OBB: the plan's own (L.bo), else one from its centre, size and the lot's frontage axis */
  K.lotFoot = function (L) { return L.bo || { c: [L.x, L.z], u: L.lot.u, hw: L.w / 2, hd: L.d / 2 }; };

  /* the lot split: a lot's front strip (toward its street), as {strip, path, foot}: OBBs in the lot's frame */
  K.lotParts = function (L, plan, o) {
    o = o || {};
    var lo = L.lot, bo = K.lotFoot(L), u = lo.u, v = [-u[1], u[0]], f = 1, way = plan.ways && plan.ways[L.way];
    if (way && way.pts && way.pts.length) { var p = nearestOn(way.pts, lo.c); f = ((p[0] - lo.c[0]) * v[0] + (p[1] - lo.c[1]) * v[1]) < 0 ? -1 : 1; }
    var fv = [v[0] * f, v[1] * f], tf = -Infinity, ua = Infinity, ub = -Infinity;
    K.obbCorners(bo).forEach(function (q) {
      var dx = q[0] - lo.c[0], dz = q[1] - lo.c[1];
      tf = Math.max(tf, dx * fv[0] + dz * fv[1]); var uu = dx * u[0] + dz * u[1]; ua = Math.min(ua, uu); ub = Math.max(ub, uu);
    });
    var depth = lo.hd - tf, out = { front: fv, foot: bo, strip: null, path: null };
    if (depth > 0.2) {
      var mid = (tf + lo.hd) / 2, cx = lo.c[0] + fv[0] * mid, cz = lo.c[1] + fv[1] * mid;
      out.strip = { c: [cx, cz], u: u, hw: lo.hw, hd: depth / 2 };
      var uc = (ua + ub) / 2, pw = o.path == null ? 1.4 : +o.path;
      out.path = { c: [cx + u[0] * uc, cz + u[1] * uc], u: u, hw: pw / 2, hd: depth / 2 };
    }
    return out;
  };

  /* core/city's raster codes (10-city-core.js OCC), for a page whose city sits in a closure that does not export OCC */
  K.CITY_OCC = { FREE: 0, STREET: 1, LOT: 2, HARD: 3, OUT: 4, RESERVE: 5, ALLEY: 6, GREEN: 7, VERGE: 8 };
  K.fromCity = function (o) {
    var R = o.R, OCC = o.OCC || K.CITY_OCC, plan = o.plan || {};
    if (!R) throw new Error('KGCOVER.fromCity needs the raster (R)');
    var cell = o.cell == null ? 1 : +o.cell, kerb = o.kerb == null ? 0.3 : +o.kerb, drip = o.drip == null ? 0.4 : +o.drip;
    var court = {}; (o.court || K.COURT_CLASSES).forEach(function (c) { court[c] = 1; });
    var lots = (plan.lots || []).filter(function (L) { return L.died == null && L.lot; }), ways = plan.ways || [], greens = plan.greens || [];
    var b = o.bounds;
    if (!b) {
      var pts = (plan.zone || []).slice();
      if (!pts.length) { lots.forEach(function (L) { pts = pts.concat(K.obbCorners(L.lot)); }); ways.forEach(function (w) { pts = pts.concat(w.pts); }); }
      b = K.bounds(pts, o.pad == null ? 24 : o.pad);
      if (!b) throw new Error('KGCOVER.fromCity: no bounds (no zone, lots or ways)');
    }
    var C = K.create({ x0: b[0], z0: b[1], x1: b[2], z1: b[3], cell: cell, density: o.density, wear: o.wear });
    /* 1. the raster's base */
    var free = o.free == null ? 'open' : o.free, freeFn = typeof free === 'function' ? free : null, freeCode = freeFn ? 0 : K.code(free);
    var blk = o.freeBlock == null ? 4 : +o.freeBlock, fcache = new Map();
    var freeAt = function (x, z) {
      if (!freeFn) return freeCode;
      var bi = Math.floor(x / blk), bj = Math.floor(z / blk), key = bi * 1048576 + bj, v = fcache.get(key);
      if (v === undefined) { v = K.code(freeFn((bi + 0.5) * blk, (bj + 0.5) * blk)); fcache.set(key, v); }
      return v;
    };
    var MAP = {}; MAP[OCC.STREET] = CLS.STREET; MAP[OCC.ALLEY] = CLS.STREET; MAP[OCC.LOT] = CLS.YARD; MAP[OCC.HARD] = CLS.COURT;
    MAP[OCC.OUT] = CLS.NONE; if (OCC.VERGE != null) MAP[OCC.VERGE] = CLS.VERGE;
    for (var j = 0; j < C.nz; j++) {
      var z = K.cz(C, j);
      for (var i = 0; i < C.nx; i++) {
        var x = K.cx(C, i), rk = R.idx(x, z), occ = rk < 0 ? OCC.OUT : R.occ[rk], c;
        if (occ === OCC.FREE || occ === OCC.RESERVE) c = freeAt(x, z);
        else if (occ === OCC.GREEN) { var own = R.own ? R.own[rk] : -1, G = own <= -2 ? greens[-2 - own] : null; c = (!G || G.kind === 'park') ? CLS.LAWN : CLS.COURT; }
        else c = MAP[occ] == null ? CLS.NONE : MAP[occ];
        C.cls[j * C.nx + i] = c;
      }
    }
    /* 2. each standing lot: yard, then its front court or path, then its footprint */
    lots.forEach(function (L) {
      K.eachInPoly(C, K.obbCorners(L.lot), function (k) { var c = C.cls[k]; if (c === CLS.YARD || c === CLS.COURT || c === CLS.OPEN) C.cls[k] = CLS.YARD; });
      var P = K.lotParts(L, plan, o);
      if (P.strip) K.obb(C, court[L.cls] ? P.strip : P.path, CLS.COURT);
      K.obb(C, P.foot, CLS.FOOT, drip);
    });
    /* 3. the greens from their records */
    greens.forEach(function (G) {
      if (!G.poly) return;
      K.poly(C, G.poly, G.kind === 'park' ? CLS.LAWN : CLS.COURT);
      if (G.art && G.art.x != null) K.disc(C, G.art.x, G.art.z, o.artR == null ? 1.5 : +o.artR, CLS.FOOT);
    });
    /* 4. every way out to its kerb */
    ways.forEach(function (w) { if (w.pts && w.pts.length) K.line(C, w.pts, w.w == null ? 4 : +w.w, CLS.STREET, kerb); });
    /* 5. the host's extras */
    var ex = o.extra || {};
    K.EXTRA_ORDER.forEach(function (nm) { if (ex[nm]) K.stampAll(C, ex[nm], nm); });
    /* 6. water under grass */
    if (o.water) for (var k = 0; k < C.cls.length; k++) {
      if (!K.GRASS[C.cls[k]]) continue;
      var ii = k % C.nx, jj = (k - ii) / C.nx;
      if (o.water(K.cx(C, ii), K.cz(C, jj))) C.cls[k] = CLS.WATER;
    }
    C.src = 'core/city';
    return K.finish(C);
  };

  /* ---------------------------------------------------------------- the exact check (no grid) */
  K.exactOf = function (list, bucket) {
    var B = bucket == null ? 32 : +bucket, H = new Map(), key = function (i, j) { return i * 1048576 + j; };
    list.forEach(function (e) {
      var sh = e.shape, P = Array.isArray(sh) ? sh : sh.poly ? sh.poly : (sh.c && sh.u) ? K.obbCorners(sh) : sh.hx != null ? K.boxCorners(sh) : sh.pts ? sh.pts : [[sh.x, sh.z]];
      var g = (sh.grow == null ? 0 : +sh.grow) + (e.pad == null ? 0 : +e.pad) + (sh.pts ? (sh.w == null ? 1 : sh.w) / 2 : 0) + (sh.r != null && !sh.pts && sh.hx == null && !sh.poly && !Array.isArray(sh) ? +sh.r : 0);
      var bb = K.bounds(P, g); if (!bb) return;
      for (var i = Math.floor(bb[0] / B); i <= Math.floor(bb[2] / B); i++) for (var j = Math.floor(bb[1] / B); j <= Math.floor(bb[3] / B); j++) {
        var q = key(i, j), L = H.get(q); if (!L) H.set(q, L = []); L.push(e);
      }
    });
    return function (x, z) {
      var L = H.get(key(Math.floor(x / B), Math.floor(z / B))); if (!L) return null;
      for (var n = 0; n < L.length; n++) if (K.inShape(L[n].shape, x, z, L[n].pad)) return L[n].why;
      return null;
    };
  };
  /* a core/city plan's denied ground straight from its records: every way's paving (to w / 2), every standing lot's
     footprint, a plaza's or market's polygon, and the host's denied extras (o.extra, as given) */
  K.cityExact = function (plan, o) {
    o = o || {};
    var list = [];
    (plan.ways || []).forEach(function (w) { if (w.pts && w.pts.length) list.push({ shape: { pts: w.pts, w: w.w == null ? 4 : +w.w }, why: 'street:' + w.id }); });
    (plan.lots || []).forEach(function (L) { if (L.died == null && L.lot) list.push({ shape: K.lotFoot(L), why: 'foot:' + L.id }); });
    (plan.greens || []).forEach(function (G) { if (G.poly && G.kind !== 'park') list.push({ shape: G.poly, why: G.kind + ':' + G.id }); });
    var ex = o.extra || {};
    ['court', 'street', 'foot', 'floor', 'water'].forEach(function (nm) { (ex[nm] || []).forEach(function (sh, i) { list.push({ shape: sh, why: nm + ':extra' + i }); }); });
    return K.exactOf(list);
  };
})();
