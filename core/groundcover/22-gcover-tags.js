/* ============================== CORE GROUNDCOVER: CORE/TAGS RECORDS TO A COVER ([G data]) ==============================
   KGCOVER.fromTags(o) -> C     o: {records (an array, or a core/tags registry), within (polygon), base, bounds, pad,
                                cell, ways: [{pts, w}], kerb, drip, exact: [{x, z, hx, hz, ry}], exactClass, extra,
                                water(x, z), density, wear}
   KGCOVER.tagClass(rec) -> class name | null      what a record claims (README.md, "Other settlements")
   KGCOVER.tagShape(rec, exact) -> shape | null    its footprint: the host's exact box holding its centre, else size+ry, else r
   KGCOVER.tagsExact(o) -> (x, z) -> reason | null the independent check: the ways, the records' and the boxes' footprints */
(function () {
  'use strict';
  var root = typeof globalThis !== 'undefined' ? globalThis : this;
  var K = root.KGCOVER;
  if (!K || !K.exactOf) throw new Error('core/groundcover: load 10-gcover-core.js and 20-gcover-city.js before 22-gcover-tags.js');
  var CLS = K.CLS;
  K.TAG_FOOT = ['building', 'landmark', 'infrastructure', 'fixture', 'furniture', 'prop'];
  K.TAG_NONE = ['part', 'flora', 'life', 'vessel', 'vehicle'];

  function list(r) { return r == null ? [] : Array.isArray(r) ? r : [r]; }
  function records(src) {
    var L = Array.isArray(src) ? src : src && Array.isArray(src.records) ? src.records : [];
    return L.filter(function (r) { return r && !r.removed && !r.set; });
  }
  K.tagRecords = records;
  K.tagClass = function (r) {
    var c = r['class'], t = r.tags || {}, types = list(t.types).concat(list(t.type)), text = [r.key, r.kind, r.name].join(' ');
    if (K.TAG_NONE.indexOf(c) >= 0) return null;
    if (/orchard/i.test(text)) return 'orchard';
    if (c === 'feature') {
      if (types.indexOf('park') >= 0) return 'lawn';
      if (types.indexOf('fountain') >= 0) return 'water';
      if (types.indexOf('plaza') >= 0 || types.indexOf('market') >= 0) return 'court';
      if (types.indexOf('farm') >= 0 || types.indexOf('garden') >= 0 || r.kind === 'farm-plot') return 'bare';
      return 'foot';
    }
    return K.TAG_FOOT.indexOf(c) >= 0 ? 'foot' : null;
  };
  function at(r) { var a = r.at || [r.x, r.y, r.z]; return [+a[0], +a[2]]; }
  function inBox(b, x, z) {
    var c = Math.cos(b.ry || 0), s = Math.sin(b.ry || 0), dx = x - b.x, dz = z - b.z;
    return Math.abs(dx * c - dz * s) <= b.hx && Math.abs(dx * s + dz * c) <= b.hz;
  }
  /* the host's exact boxes, bucketed for the centre lookup */
  function boxIndex(boxes) {
    var B = 24, H = new Map(), key = function (i, j) { return i * 1048576 + j; };
    boxes.forEach(function (b, n) {
      var e = Math.hypot(b.hx, b.hz);
      for (var i = Math.floor((b.x - e) / B); i <= Math.floor((b.x + e) / B); i++) for (var j = Math.floor((b.z - e) / B); j <= Math.floor((b.z + e) / B); j++) {
        var q = key(i, j), L = H.get(q); if (!L) H.set(q, L = []); L.push(n);
      }
    });
    return function (x, z) {
      var L = H.get(key(Math.floor(x / B), Math.floor(z / B))); if (!L) return -1;
      for (var n = 0; n < L.length; n++) if (inBox(boxes[L[n]], x, z)) return L[n];
      return -1;
    };
  }
  K.tagShape = function (r, exactAt, boxes) {
    var p = at(r);
    if (!isFinite(p[0]) || !isFinite(p[1])) return null;
    if (exactAt) { var n = exactAt(p[0], p[1]); if (n >= 0) return { box: n, shape: boxes[n] }; }
    if (r.size && r.size.length >= 2 && r.size[0] > 0 && r.size[1] > 0) return { box: -1, shape: { x: p[0], z: p[1], hx: r.size[0] / 2, hz: r.size[1] / 2, ry: r.ry || 0 } };
    if (r.r > 0) return { box: -1, shape: { x: p[0], z: p[1], r: +r.r } };
    return null;
  };
  /* each record's claim: [{cls, shape, rec, box}] */
  K.tagClaims = function (o) {
    var R = records(o.records), boxes = o.exact || [], ex = boxes.length ? boxIndex(boxes) : null, out = [];
    R.forEach(function (r) {
      var cls = K.tagClass(r); if (!cls) return;
      var s = K.tagShape(r, ex, boxes); if (!s) return;
      out.push({ cls: cls, shape: s.shape, rec: r, box: s.box });
    });
    return out;
  };

  K.fromTags = function (o) {
    var kerb = o.kerb == null ? 0.3 : +o.kerb, drip = o.drip == null ? 0.4 : +o.drip, boxes = o.exact || [];
    var claims = K.tagClaims(o), b = o.bounds;
    if (!b) {
      var pts = (o.within || []).slice();
      if (!pts.length) { claims.forEach(function (q) { pts.push([q.shape.x, q.shape.z]); }); (o.ways || []).forEach(function (w) { pts = pts.concat(w.pts); }); }
      b = K.bounds(pts, o.pad == null ? 24 : o.pad);
      if (!b) throw new Error('KGCOVER.fromTags: no bounds (no within, records or ways)');
    }
    var C = K.create({ x0: b[0], z0: b[1], x1: b[2], z1: b[3], cell: o.cell, density: o.density, wear: o.wear });
    /* the settlement's own ground */
    var base = K.code(o.base == null ? 'open' : o.base);
    if (o.within) K.poly(C, o.within, base); else C.cls.fill(base);
    /* the records, by their claims (a stamp never lowers a cell's priority, so the order does not matter) */
    var used = new Uint8Array(boxes.length);
    claims.forEach(function (q) {
      if (q.box >= 0) used[q.box] = 1;
      K.stamp(C, q.shape, q.cls, K.DENY[K.code(q.cls)] ? drip : 0);
    });
    /* a host box no record names: o.exactClass (default foot) */
    var xc = o.exactClass == null ? 'foot' : o.exactClass;
    boxes.forEach(function (bx, n) { if (!used[n] && xc) K.box(C, bx, xc, K.DENY[K.code(xc)] ? drip : 0); });
    (o.ways || []).forEach(function (w) { if (w.pts && w.pts.length) K.line(C, w.pts, w.w == null ? 4 : +w.w, CLS.STREET, kerb); });
    var ex = o.extra || {};
    K.EXTRA_ORDER.forEach(function (nm) { if (ex[nm]) K.stampAll(C, ex[nm], nm); });
    if (o.water) for (var k = 0; k < C.cls.length; k++) {
      if (!K.GRASS[C.cls[k]]) continue;
      var ii = k % C.nx, jj = (k - ii) / C.nx;
      if (o.water(K.cx(C, ii), K.cz(C, jj))) C.cls[k] = CLS.WATER;
    }
    C.src = 'core/tags';
    C.claims = claims.length;
    return K.finish(C);
  };

  K.tagsExact = function (o) {
    var claims = K.tagClaims(o), L = [], boxes = o.exact || [], used = {};
    claims.forEach(function (q) { if (q.box >= 0) used[q.box] = 1; if (K.DENY[K.code(q.cls)]) L.push({ shape: q.shape, why: q.cls + ':' + (q.rec.id || q.rec.name || '?') }); });
    var xc = o.exactClass == null ? 'foot' : o.exactClass;
    if (xc && K.DENY[K.code(xc)]) boxes.forEach(function (bx, n) { if (!used[n]) L.push({ shape: bx, why: xc + ':box' + n }); });
    (o.ways || []).forEach(function (w, i) { if (w.pts && w.pts.length) L.push({ shape: { pts: w.pts, w: w.w == null ? 4 : +w.w }, why: 'street:' + (w.id == null ? i : w.id) }); });
    var ex = o.extra || {};
    ['court', 'street', 'foot', 'floor', 'water'].forEach(function (nm) { (ex[nm] || []).forEach(function (sh, i) { L.push({ shape: sh, why: nm + ':extra' + i }); }); });
    return K.exactOf(L);
  };
})();
