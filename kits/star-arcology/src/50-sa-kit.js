// ================================================================= STAR ARCOLOGY — materials & the faceted builder  [draw]
// The packed library families (materials.json -> tex/: dark Ancient hull metal, brushed facet roofing, gold trim,
// basalt flags, pale plaza paving, garden turf, the black cinder ground) and a merged-bucket builder: every star, the
// fort and the site go out as one mesh per material, with flat facet normals and outward winding by construction.
(function () {
  'use strict';

  var MATS = null;
  SA.mats = function () {
    if (MATS) return MATS;
    function fam(name, extra) {
      var P = (typeof KMAT !== 'undefined' && KMAT.mode === 'lib') ? KMAT.packed('star-arcology', name) : null;
      var T = P ? KMAT.textures(P, { aniso: 8 }) : {};
      return new THREE.MeshStandardMaterial(Object.assign({
        map: T.map || null, normalMap: T.normalMap || null, roughnessMap: T.roughnessMap || null,
        vertexColors: true, metalness: P ? (P.metal == null ? 0 : P.metal) : 0, roughness: 1.0
      }, extra || {}));
    }
    MATS = {
      hull: fam('hull', { color: 0x8a909a, metalness: 0.3, roughness: 0.6 }),
      roof: fam('roof', { color: 0xe2e6ea, metalness: 0.22, roughness: 0.5 }),
      gold: fam('gold', { color: 0xffd890, metalness: 0.45, roughness: 0.38, emissive: 0x3a2808, emissiveIntensity: 1.0 }),
      stone: fam('stone', { color: 0x8a8a88 }),
      pave: fam('pave', { color: 0xd8d6d0 }),
      turf: fam('turf', { color: 0x86a866 }),
      ground: fam('ground', { color: 0xffffff }),
      glass: new THREE.MeshStandardMaterial({ color: 0x0b1418, roughness: 0.12, metalness: 0.6, emissive: 0x0a1c22, emissiveIntensity: 0.6, vertexColors: true }),
      glassLit: new THREE.MeshStandardMaterial({ color: 0x141a1c, roughness: 0.14, metalness: 0.5, emissive: 0xffc87a, emissiveIntensity: 0.10, vertexColors: true }),
      gem: new THREE.MeshStandardMaterial({ color: 0x4fd8e8, emissive: 0x0fb8d0, emissiveIntensity: 0.85, roughness: 0.25, metalness: 0.0, vertexColors: true }),
      void: new THREE.MeshStandardMaterial({ color: 0x07090b, roughness: 0.95, metalness: 0.0, vertexColors: true, side: THREE.DoubleSide })
    };
    for (var k in MATS) MATS[k].name = 'sa.' + k;
    return MATS;
  };

  SA.setNight = function (k) {
    var nk = k == null ? 0 : k, M = SA.mats();
    M.glassLit.emissiveIntensity = 0.10 + 1.9 * nk;
    M.glass.emissiveIntensity = 0.6 + 0.6 * nk;
    M.gem.emissiveIntensity = 0.85 + 2.4 * nk;
    M.gold.emissiveIntensity = 1.0 + 1.2 * nk;
    return nk;
  };

  var NO_CAP = { glass: 1, glassLit: 1, gem: 1, void: 1 };

  SA.builder = function () {
    var B = { b: {} };
    function bucket(name) { return B.b[name] || (B.b[name] = { p: [], n: [], u: [], c: [], i: [] }); }
    function nrm(a, b, c) {
      var ux = b[0] - a[0], uy = b[1] - a[1], uz = b[2] - a[2], vx = c[0] - a[0], vy = c[1] - a[1], vz = c[2] - a[2];
      var x = uy * vz - uz * vy, y = uz * vx - ux * vz, z = ux * vy - uy * vx, L = Math.hypot(x, y, z) || 1;
      return [x / L, y / L, z / L];
    }
    B.nrm = nrm;

    // A planar polygon of 3 or 4 points, wound so it faces N (N given) or as given (N null: the winding's own normal)
    B.face = function (name, pts, N, opt) {
      opt = opt || {};
      var q = bucket(name), U = opt.uv == null ? 4.0 : opt.uv, cl = opt.col || [1, 1, 1];
      var n0 = nrm(pts[0], pts[1], pts[2]);
      if (N && n0[0] * N[0] + n0[1] * N[1] + n0[2] * N[2] < 0) { pts = pts.slice().reverse(); n0 = [-n0[0], -n0[1], -n0[2]]; }
      var Nn = N || n0;
      var ax = Math.abs(Nn[0]), ay = Math.abs(Nn[1]), az = Math.abs(Nn[2]);
      var v = q.p.length / 3;
      for (var k = 0; k < pts.length; k++) {
        var P = pts[k], uu, vv;
        if (ay >= ax && ay >= az) { uu = P[0] / U; vv = P[2] / U; }
        else if (ax >= az) { uu = P[2] / U; vv = P[1] / U; }
        else { uu = P[0] / U; vv = P[1] / U; }
        var vc = opt.colFn ? opt.colFn(P[0], P[1], P[2], cl) : cl;
        q.p.push(P[0], P[1], P[2]); q.n.push(n0[0], n0[1], n0[2]); q.u.push(uu, vv); q.c.push(vc[0], vc[1], vc[2]);
      }
      for (var t = 1; t + 1 < pts.length; t++) q.i.push(v, v + t, v + t + 1);
    };

    // Oriented box centred (cx, cy, cz), turned by yaw about y (local +x -> (cos, sin) in x/z)
    B.obox = function (name, cx, cy, cz, yaw, w, h, d, opt) {
      var c = Math.cos(yaw), s = Math.sin(yaw), hw = w / 2, hh = h / 2, hd = d / 2;
      function T(lx, ly, lz) { return [cx + lx * c - lz * s, cy + ly, cz + lx * s + lz * c]; }
      function N(nx, ny, nz) { return [nx * c - nz * s, ny, nx * s + nz * c]; }
      B.face(name, [T(-hw, -hh, hd), T(hw, -hh, hd), T(hw, hh, hd), T(-hw, hh, hd)], N(0, 0, 1), opt);
      B.face(name, [T(hw, -hh, -hd), T(-hw, -hh, -hd), T(-hw, hh, -hd), T(hw, hh, -hd)], N(0, 0, -1), opt);
      B.face(name, [T(hw, -hh, hd), T(hw, -hh, -hd), T(hw, hh, -hd), T(hw, hh, hd)], N(1, 0, 0), opt);
      B.face(name, [T(-hw, -hh, -hd), T(-hw, -hh, hd), T(-hw, hh, hd), T(-hw, hh, -hd)], N(-1, 0, 0), opt);
      B.face(name, [T(-hw, hh, hd), T(hw, hh, hd), T(hw, hh, -hd), T(-hw, hh, -hd)], [0, 1, 0], opt);
      if (!opt || opt.bottom !== false) B.face(name, [T(-hw, -hh, -hd), T(hw, -hh, -hd), T(hw, -hh, hd), T(-hw, -hh, hd)], [0, -1, 0], opt);
    };
    B.box = function (name, x0, x1, y0, y1, z0, z1, opt) {
      B.obox(name, (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, 0, x1 - x0, y1 - y0, z1 - z0, opt);
    };

    // A square-section bar from A to C ([x, y, z]), w across and h on its second axis
    B.beam = function (name, A, C, w, h, opt) {
      var dx = C[0] - A[0], dy = C[1] - A[1], dz = C[2] - A[2], L = Math.hypot(dx, dy, dz);
      if (L < 0.02) return;
      var f = [dx / L, dy / L, dz / L], up = Math.abs(f[1]) > 0.96 ? [1, 0, 0] : [0, 1, 0];
      var r = [up[1] * f[2] - up[2] * f[1], up[2] * f[0] - up[0] * f[2], up[0] * f[1] - up[1] * f[0]], rl = Math.hypot(r[0], r[1], r[2]) || 1;
      r = [r[0] / rl, r[1] / rl, r[2] / rl];
      var v = [f[1] * r[2] - f[2] * r[1], f[2] * r[0] - f[0] * r[2], f[0] * r[1] - f[1] * r[0]];
      var hw = w / 2, hh = (h == null ? w : h) / 2;
      function P(t, a, b) { return [A[0] + dx * t + r[0] * hw * a + v[0] * hh * b, A[1] + dy * t + r[1] * hw * a + v[1] * hh * b, A[2] + dz * t + r[2] * hw * a + v[2] * hh * b]; }
      B.face(name, [P(0, 1, -1), P(1, 1, -1), P(1, 1, 1), P(0, 1, 1)], r, opt);
      B.face(name, [P(1, -1, -1), P(0, -1, -1), P(0, -1, 1), P(1, -1, 1)], [-r[0], -r[1], -r[2]], opt);
      B.face(name, [P(0, -1, 1), P(1, -1, 1), P(1, 1, 1), P(0, 1, 1)], v, opt);
      B.face(name, [P(1, -1, -1), P(0, -1, -1), P(0, 1, -1), P(1, 1, -1)], [-v[0], -v[1], -v[2]], opt);
      if (!opt || opt.ends !== false) {
        B.face(name, [P(1, -1, -1), P(1, 1, -1), P(1, 1, 1), P(1, -1, 1)], f, opt);
        B.face(name, [P(0, 1, -1), P(0, -1, -1), P(0, -1, 1), P(0, 1, 1)], [-f[0], -f[1], -f[2]], opt);
      }
    };

    // A frustum (r1 = 0: a cone) from y0 to y1 about (cx, cz), closed
    B.cyl = function (name, cx, cz, y0, y1, r0, r1, segs, opt) {
      var n = segs || 12, a0 = opt && opt.a0 != null ? opt.a0 : 0;
      for (var i = 0; i < n; i++) {
        var t0 = a0 + i / n * Math.PI * 2, t1 = a0 + (i + 1) / n * Math.PI * 2, tm = (t0 + t1) / 2;
        var P0 = [cx + r0 * Math.cos(t0), y0, cz + r0 * Math.sin(t0)], P1 = [cx + r0 * Math.cos(t1), y0, cz + r0 * Math.sin(t1)];
        var P2 = [cx + r1 * Math.cos(t1), y1, cz + r1 * Math.sin(t1)], P3 = [cx + r1 * Math.cos(t0), y1, cz + r1 * Math.sin(t0)];
        var out = [Math.cos(tm), (r0 - r1) / Math.max(1e-6, Math.abs(y1 - y0)) * 0.5, Math.sin(tm)];
        if (r1 > 0.01) B.face(name, [P0, P1, P2, P3], out, opt); else B.face(name, [P0, P1, P2], out, opt);
        if (r1 > 0.01) B.face(name, [[cx, y1, cz], P3, P2], [0, 1, 0], opt);
        if (r0 > 0.01) B.face(name, [[cx, y0, cz], P1, P0], [0, -1, 0], opt);
      }
    };

    // A flat polygon fan from (cx, y, cz) over a star-shaped outline pts [[x, z], ...], facing up (or down)
    B.fan = function (name, pts, cx, cz, y, opt) {
      var down = opt && opt.down;
      for (var i = 0; i < pts.length; i++) {
        var a = pts[i], b = pts[(i + 1) % pts.length];
        B.face(name, [[cx, y, cz], [a[0], y, a[1]], [b[0], y, b[1]]], [0, down ? -1 : 1, 0], opt);
      }
    };

    // Vertical walls round an outline from y0 to y1, facing out of it
    B.walls = function (name, pts, y0, y1, opt) {
      for (var i = 0; i < pts.length; i++) {
        var a = pts[i], b = pts[(i + 1) % pts.length];
        var N = SA.edgeOut(pts, i);
        B.face(name, [[a[0], y0, a[1]], [b[0], y0, b[1]], [b[0], y1, b[1]], [a[0], y1, a[1]]], [N[0], 0, N[1]], opt);
      }
    };

    B.finish = function (prefix, label) {
      var G = new THREE.Group(), M = SA.mats(), tris = 0, calls = 0;
      G.name = prefix;
      for (var name in B.b) {
        var q = B.b[name];
        if (!q.i.length) continue;
        var g = new THREE.BufferGeometry();
        g.setAttribute('position', new THREE.Float32BufferAttribute(q.p, 3));
        g.setAttribute('normal', new THREE.Float32BufferAttribute(q.n, 3));
        g.setAttribute('uv', new THREE.Float32BufferAttribute(q.u, 2));
        g.setAttribute('color', new THREE.Float32BufferAttribute(q.c, 3));
        g.setIndex(q.p.length / 3 > 65535 ? new THREE.Uint32BufferAttribute(q.i, 1) : new THREE.Uint16BufferAttribute(q.i, 1));
        g.computeBoundingSphere();
        g.computeBoundingBox();
        var m = new THREE.Mesh(g, M[name]);
        m.name = prefix + '.' + name;
        m.userData.inspectLabel = (label || prefix) + ' (' + name + ')';
        if (!NO_CAP[name]) m.userData.cap = true;
        G.add(m);
        tris += q.i.length / 3;
        calls++;
      }
      G.userData = { tris: Math.round(tris), calls: calls };
      return G;
    };
    return B;
  };
})();
