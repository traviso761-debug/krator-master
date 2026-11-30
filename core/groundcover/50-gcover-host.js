/* ============================== CORE GROUNDCOVER: THE COVER ON THE PAGE'S SWARD (host) ==============================
   The only part of core/groundcover that knows core/biome. The cover (the [G data] fragments) decides where grass
   goes; this binds it to BIO.sward (core/biome/30-core-foliage.js), which scatters the clumps on its KRAND lattice.

   KGCOVER.sward(C, o) -> BIO.SWARD | false    o: {BIO, camera, ground(x, z), maxTris, gain, tip, root}
     density: the cover's (KGCOVER.density), outside the cover (class none) the sward's own grid of placed grass;
     skip: every class that grows none; the host mask (BIO.host.mask) wrapped to read the cover's grass as 1 and its
     other classes as 0, the page's own mask outside. CALL IT AFTER THE BAKE: the placement passes read the mask too.
   KGCOVER.auditSward(C, o) -> {n, inCover, byClass, bad, badExact, worst, tiles}
     every instance in the sward's tile cache, plus o.tiles fresh near tiles (default 240) where the cover's grass
     meets its denied ground; o.exact(x, z) -> reason | null the independent check (KGCOVER.cityExact, tagsExact);
     o.raw: the fresh tiles made with the cover's skip, density and mask switched off (the negative control). */
(function () {
  'use strict';
  var root = typeof globalThis !== 'undefined' ? globalThis : this;
  var K = root.KGCOVER;
  if (!K || !K.density) throw new Error('core/groundcover: load 10-gcover-core.js before 50-gcover-host.js');

  function bio(o) {
    var B = (o && o.BIO) || root.BIO;
    if (!B || !B.sward || !B.SWARD || !B.host) throw new Error('KGCOVER.sward: needs core/biome (BIO) initialised');
    return B;
  }
  /* the sward's own density where the kits placed grass (BIO.swardDensity without a host density): its 4 m grid */
  function gridDensity(B, x, z) {
    var SW = B.SWARD; if (!SW.gridN) return 0;
    var C = B.SWARD_CELL, u = x / C - 0.5, v = z / C - 0.5, i = Math.floor(u), j = Math.floor(v), fu = u - i, fv = v - j;
    var g = function (a, b) { return SW.grid.get((a + 1048576) * 2097152 + (b + 1048576)) || 0; };
    var c = g(i, j) * (1 - fu) * (1 - fv) + g(i + 1, j) * fu * (1 - fv) + g(i, j + 1) * (1 - fu) * fv + g(i + 1, j + 1) * fu * fv;
    return 1 - Math.exp(-1.5 * c);
  }

  /* core/biome's update (BIO._swardUpdate) stops filling a ring at the first tile with no grass (`if(k<=0)break;`, meant
     for a full buffer): in open country no tile is empty, in a town the footprints make many, and the rings past the
     nearest one went bare. Until that line is fixed in core (TODO.md, the all-builds ride-along), an empty tile holds one
     placeholder: zero size, far off the map (KGCOVER.at reads it as none; the audit skips it). */
  K.FAR = 1e7;
  var HOLD = { m: new Float32Array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1e7, -1e7, 1e7, 1]), a: new Float32Array(4) };
  function wrapTiles(B) {
    if (B._gcoverTiles) return;
    var raw = B.swardTile;
    B.swardTile = function (L, tx, tz) { var t = raw(L, tx, tz); if (t && t.n === 0) { t.n = 1; t.m = HOLD.m; t.a = HOLD.a; t.hold = true; } return t; };
    B._gcoverTiles = raw;
  }

  K.sward = function (C, o) {
    o = o || {};
    var B = bio(o), NONE = K.CLS.NONE, G = K.GRASS, gain = o.gain == null ? 1 : +o.gain;
    wrapTiles(B);
    if (!B.host._gcoverMask) B.host._gcoverMask = B.host.mask;
    var orig = B.host._gcoverMask;
    B.host.mask = function (x, z) { var c = K.at(C, x, z); return c === NONE ? orig(x, z) : (G[c] ? 1 : 0); };
    var opt = {
      camera: o.camera,
      density: function (x, z) { var d = K.density(C, x, z); return d == null ? gridDensity(B, x, z) : d * gain; },
      skip: function (x, z) { var c = K.at(C, x, z); return c !== NONE && !G[c]; }
    };
    ['ground', 'maxTris', 'tip', 'root', 'seed', 'seed3'].forEach(function (k) { if (o[k] != null) opt[k] = o[k]; });
    var r = B.sward(opt);
    K.ON = { C: C, BIO: B, on: !!r, opt: opt };
    return r;
  };

  /* the near tiles where the cover's grass meets its denied ground, every k-th to about `want` */
  function edgeTiles(C, T, want) {
    var out = [], tx0 = Math.floor(C.x0 / T), tz0 = Math.floor(C.z0 / T), tx1 = Math.floor((C.x0 + C.nx * C.cell) / T), tz1 = Math.floor((C.z0 + C.nz * C.cell) / T);
    for (var tz = tz0; tz <= tz1; tz++) for (var tx = tx0; tx <= tx1; tx++) {
      var g = 0, d = 0;
      for (var a = 0.5; a < T; a += 2) for (var b = 0.5; b < T; b += 2) { var c = K.at(C, tx * T + a, tz * T + b); if (K.GRASS[c]) g++; else if (K.DENY[c]) d++; }
      if (g && d) out.push([tx, tz]);
    }
    var k = Math.max(1, Math.floor(out.length / Math.max(1, want)));
    return out.filter(function (t, i) { return i % k === 0; });
  }

  /* a view for the picture: the 40 m window (on a 20 m stride) holding the most grass beside both a street and a
     footprint, o.ok(x, z) admitting it; seen from o.dist (26 m) away and o.up (16 m) over o.ground, from whichever of
     eight bearings has the fewest footprint cells under its sightline -> [cx, cy, cz, tx, ty, tz] for KHOST.setView, or null */
  K.showcase = function (C, o) {
    o = o || {};
    var best = null, bs = -1, W = 40, st = 20, gnd = o.ground || function () { return 0; };
    for (var z = C.z0 + W / 2; z < C.z0 + C.nz * C.cell - W / 2; z += st) for (var x = C.x0 + W / 2; x < C.x0 + C.nx * C.cell - W / 2; x += st) {
      if (o.ok && !o.ok(x, z)) continue;
      var g = 0, s = 0, f = 0;
      for (var a = -W / 2; a < W / 2; a += 2) for (var b = -W / 2; b < W / 2; b += 2) {
        var c = K.at(C, x + a, z + b); if (K.GRASS[c]) g++; else if (c === K.CLS.STREET) s++; else if (c === K.CLS.FOOT) f++;
      }
      var sc = (s > 20 && f > 20) ? g * Math.min(s, f) : 0;
      if (sc > bs) { bs = sc; best = [x, z]; }
    }
    if (!best || bs <= 0) return null;
    var d = o.dist == null ? 26 : +o.dist, up = o.up == null ? 16 : +o.up, bd = null, bf = Infinity;
    for (var q = 0; q < 8; q++) {
      var ang = (q + 0.5) * Math.PI / 4, ux = Math.cos(ang), uz = Math.sin(ang), foot = 0;
      for (var t = 0.2; t <= 1.0001; t += 0.05) if (K.at(C, best[0] + ux * d * t, best[1] + uz * d * t) === K.CLS.FOOT) foot += t;   /* near the camera counts most */
      if (foot < bf) { bf = foot; bd = [ux, uz]; }
    }
    var cx = best[0] + bd[0] * d, cz = best[1] + bd[1] * d;
    return [cx, gnd(cx, cz) + up, cz, best[0], gnd(best[0], best[1]) + 1, best[1]];
  };

  K.auditSward = function (C, o) {
    o = o || {};
    var B = bio(o), SW = B.SWARD, res = { on: !!SW.on, n: 0, inCover: 0, byClass: {}, bad: 0, badExact: 0, worst: [], tiles: 0, cached: 0 };
    if (!SW.on || !SW.layers) return res;
    var look = function (t) {
      for (var i = 0; i < t.n; i++) {
        var x = t.m[i * 16 + 12], z = t.m[i * 16 + 14];
        if (Math.abs(x) >= K.FAR) { res.held = (res.held || 0) + 1; continue; }
        var c = K.at(C, x, z), nm = K.NAMES[c];
        res.n++; res.byClass[nm] = (res.byClass[nm] || 0) + 1;
        if (K.GRASS[c]) res.inCover++;
        var why = (!K.GRASS[c] && c !== K.CLS.NONE) ? nm : null, ex = o.exact ? o.exact(x, z) : null;
        if (why) res.bad++;
        if (ex) res.badExact++;
        if ((why || ex) && res.worst.length < 12) res.worst.push([+x.toFixed(2), +z.toFixed(2), why || nm, ex]);
      }
    };
    if (!o.raw) SW.cache.forEach(function (t) { res.cached++; look(t); });
    var want = o.tiles == null ? 240 : +o.tiles, keepO = SW.o, keepM = B.host.mask;
    if (o.raw) { SW.o = Object.assign({}, SW.o, { skip: null, density: function () { return 1; } }); B.host.mask = function () { return 1; }; }
    try {
      SW.layers.forEach(function (L) {
        edgeTiles(C, L.tile, want).forEach(function (t) { look(B.swardTile(L, t[0], t[1])); res.tiles++; });
      });
    } finally { SW.o = keepO; B.host.mask = keepM; }
    return res;
  };
})();
