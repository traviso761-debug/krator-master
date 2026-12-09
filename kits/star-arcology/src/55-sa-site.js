// ================================================================= STAR ARCOLOGY — site: ground, terraces, fort, gardens  [draw]
// The black cinder plain (drawn heightfield, registered in KDRAWN), the two star plinths (the fort's terrace and the
// Grand Star's), the fort parapet with its turrets, the gate stair and the terrace stair, the processional's pool
// copings, diamond inlays and lamps, the garden beds and their trees (a biome kit read in place: the trees are the
// kit's, registered in core/tags), and every floor, stair and wall a walker meets (core/walk).
(function () {
  'use strict';

  // ---- the ground: the drawn heightfield, black cinder with dry grass streaks beyond the fort
  SA.buildGround = function () {
    var size = 7200, n = 240, x0 = -size / 2, z0 = -size / 2, dx = size / n, row = n + 1;
    var geo = new THREE.PlaneGeometry(size, size, n, n);
    geo.rotateX(-Math.PI / 2);
    geo.translate(0, 0, 0);
    var pos = geo.attributes.position, uv = geo.attributes.uv, H = new Float32Array(row * row), col = new Float32Array(pos.count * 3);
    for (var iz = 0; iz <= n; iz++) {
      for (var ix = 0; ix <= n; ix++) {
        var i = iz * row + ix, x = pos.getX(i), z = pos.getZ(i), y = SA.groundH(x, z);
        pos.setY(i, y); H[i] = y; uv.setXY(i, x / 12, z / 12);
        var d = Math.hypot(x, z), streak = KRAND.gfbm(x * 0.004 + z * 0.0012, z * 0.013, 3, 991);
        var grass = Math.max(0, Math.min(1, (streak - 0.1) * 2.2)) * Math.min(1, Math.max(0, (d - 700) / 300)) * (y < 60 ? 1 : 0.3);
        var snow = Math.max(0, Math.min(1, (y - 135) / 60));
        var c = 0.30 + 0.06 * KRAND.gfbm(x * 0.02, z * 0.02, 2, 993);
        snow *= 0.55 + 0.45 * Math.max(0, KRAND.gfbm(x * 0.03, z * 0.006, 2, 995));
        col[i * 3] = c + 0.42 * grass + snow * 0.6; col[i * 3 + 1] = c + 0.30 * grass + snow * 0.62; col[i * 3 + 2] = c * 1.02 + 0.06 * grass + snow * 0.66;
      }
    }
    geo.setAttribute('color', new THREE.BufferAttribute(col, 3));
    geo.computeVertexNormals();
    geo.computeBoundingSphere();
    KDRAWN.add(KDRAWN.grid({ x0: x0, z0: z0, dx: dx, dz: dx, nx: n, nz: n, h: H }));
    var m = new THREE.Mesh(geo, SA.mats().ground);
    m.name = 'sa.ground';
    m.userData.inspectLabel = 'Black cinder plain';
    m.receiveShadow = true;
    return m;
  };

  SA.buildSite = function (plan) {
    var B = SA.builder(), G = new THREE.Group(), D = SA.DIM;
    G.name = 'sa.site';
    var P0 = plan.plinths[0], P1 = plan.plinths[1];

    // 1. plinths: basalt walls; the fort terrace a lawn, the grand terrace paved (both registered as drawn ground)
    [P0, P1].forEach(function (p) {
      B.walls('stone', p.pts, p.y0 - 1.5, p.y1, { uv: 4, col: [0.62, 0.62, 0.62] });
      B.fan(p === P0 ? 'turf' : 'pave', p.pts, 0, 0, p.y1, { uv: p === P0 ? 5 : 7, col: p === P0 ? [0.92, 0.95, 0.9] : [0.8, 0.8, 0.8] });
      for (var i = 0; i < p.pts.length; i++) {
        var a = p.pts[i], b = p.pts[(i + 1) % p.pts.length], N = SA.edgeOut(p.pts, i);
        B.beam('gold', [a[0] + N[0] * 0.2, p.y1 - 0.35, a[1] + N[1] * 0.2], [b[0] + N[0] * 0.2, p.y1 - 0.35, b[1] + N[1] * 0.2], 0.4, 0.4, { ends: false });
      }
    });

    // 1b. paved ways on the lawn, raised a hand's breadth with basalt kerbs: the four avenues (the processional split
    // round its pools), the ring promenade, and an apron round every star
    var PV = 0.15, yP = P0.y1 + PV, kerb = { col: [0.42, 0.42, 0.44] };
    function slab(x0, x1, z0, z1, yaw) {
      var c = Math.cos(yaw), sn = Math.sin(yaw), mx = (x0 + x1) / 2, mz = (z0 + z1) / 2;
      B.obox('pave', mx * c - mz * sn, P0.y1 + PV / 2 - 0.2, mx * sn + mz * c, yaw, x1 - x0, PV + 0.4, z1 - z0, { bottom: false, col: [0.78, 0.78, 0.76], uv: 6 });
    }
    plan.axes.forEach(function (ax) {
      var yaw = ax.a - Math.PI / 2, r0 = P1.R - 16, r1 = P0.r + 2, hw = ax.w / 2;
      if (ax.id !== 'sa.axis.s') { slab(-hw, hw, r0, r1, yaw); return; }
      var pw = D.POOL.x + 1.2;
      slab(-hw - 6, -pw, r0, r1, yaw);
      slab(pw, hw + 6, r0, r1, yaw);
      var zc = r0;
      plan.pools.forEach(function (pl) { slab(-pw, pw, zc, pl.z0 - 1.2, yaw); zc = pl.z1 + 1.2; });
      slab(-pw, pw, zc, r1, yaw);
    });
    var RP = 440, RW = 10, NR = 96;
    for (var ri = 0; ri < NR; ri++) {
      var a0 = ri / NR * Math.PI * 2, a1 = (ri + 1) / NR * Math.PI * 2;
      var o0 = [(RP + RW / 2) * Math.cos(a0), (RP + RW / 2) * Math.sin(a0)], o1 = [(RP + RW / 2) * Math.cos(a1), (RP + RW / 2) * Math.sin(a1)];
      var i0 = [(RP - RW / 2) * Math.cos(a0), (RP - RW / 2) * Math.sin(a0)], i1 = [(RP - RW / 2) * Math.cos(a1), (RP - RW / 2) * Math.sin(a1)];
      B.face('pave', [[i0[0], yP, i0[1]], [o0[0], yP, o0[1]], [o1[0], yP, o1[1]], [i1[0], yP, i1[1]]], [0, 1, 0], { col: [0.78, 0.78, 0.76], uv: 6 });
      B.face('stone', [[o0[0], P0.y1 - 0.2, o0[1]], [o1[0], P0.y1 - 0.2, o1[1]], [o1[0], yP, o1[1]], [o0[0], yP, o0[1]]], [Math.cos((a0 + a1) / 2), 0, Math.sin((a0 + a1) / 2)], kerb);
      B.face('stone', [[i1[0], P0.y1 - 0.2, i1[1]], [i0[0], P0.y1 - 0.2, i0[1]], [i0[0], yP, i0[1]], [i1[0], yP, i1[1]]], [-Math.cos((a0 + a1) / 2), 0, -Math.sin((a0 + a1) / 2)], kerb);
    }
    plan.stars.forEach(function (st) {
      if (st.kind === 'grand') return;
      var ap = SA.scalePts(SA.footprint(st), 1 + 7 / st.tiers[0].R, st.cx, st.cz);
      B.fan('pave', ap, st.cx, st.cz, yP, { col: [0.62, 0.62, 0.62], uv: 6 });
      B.walls('stone', ap, P0.y1 - 0.2, yP, kerb);
    });

    // 2. the fort parapet: one wall per edge, set in from the edge, cut back at the gate and the three posterns
    var F = plan.fort, pts = P0.pts, nP = pts.length;
    var gaps = plan.axes.map(function (ax) {
      return { x: P0.r * Math.cos(ax.a), z: P0.r * Math.sin(ax.a), half: ax.id === 'sa.axis.s' ? F.gateHalf : 7 };
    });
    F.segments = [];
    for (var e = 0; e < nP; e++) {
      var a = pts[e], b = pts[(e + 1) % nP], N = SA.edgeOut(pts, e);
      var ia = [a[0] - N[0] * F.t / 2, a[1] - N[1] * F.t / 2], ib = [b[0] - N[0] * F.t / 2, b[1] - N[1] * F.t / 2];
      var L = Math.hypot(ib[0] - ia[0], ib[1] - ia[1]), t0 = 0, t1 = 1;
      gaps.forEach(function (g) {
        if (Math.hypot(a[0] - g.x, a[1] - g.z) < 1) t0 = g.half / L;
        if (Math.hypot(b[0] - g.x, b[1] - g.z) < 1) t1 = 1 - g.half / L;
      });
      var A = [ia[0] + (ib[0] - ia[0]) * t0, ia[1] + (ib[1] - ia[1]) * t0], C = [ia[0] + (ib[0] - ia[0]) * t1, ia[1] + (ib[1] - ia[1]) * t1];
      B.beam('hull', [A[0], (F.y0 + F.y1) / 2 - 1, A[1]], [C[0], (F.y0 + F.y1) / 2 - 1, C[1]], F.t, F.y1 - F.y0 + 2);
      B.beam('stone', [A[0], F.y1 + 0.2, A[1]], [C[0], F.y1 + 0.2, C[1]], F.t + 0.5, 0.4, { col: [0.5, 0.5, 0.52] });
      [-1, 1].forEach(function (sd) {
        var ox = N[0] * sd * (F.t / 2 + 0.25), oz = N[1] * sd * (F.t / 2 + 0.25);
        B.beam('gold', [A[0] + ox, F.y1 + 0.2, A[1] + oz], [C[0] + ox, F.y1 + 0.2, C[1] + oz], 0.22, 0.42, { ends: false });
      });
      F.segments.push({ a: A, b: C });
      // gems along the outer face
      var Lc = Math.hypot(C[0] - A[0], C[1] - A[1]), ng = Math.floor(Lc / 24);
      for (var gi = 1; gi < ng; gi++) {
        var q = [A[0] + (C[0] - A[0]) * gi / ng + N[0] * (F.t / 2 + 0.06), A[1] + (C[1] - A[1]) * gi / ng + N[1] * (F.t / 2 + 0.06)];
        var tx = -N[1], tz = N[0], yy = F.y0 + 3, s = 0.9;
        B.face('gem', [[q[0] - tx * s, yy, q[1] - tz * s], [q[0], yy - s * 1.4, q[1]], [q[0] + tx * s, yy, q[1] + tz * s], [q[0], yy + s * 1.4, q[1]]], [N[0], 0, N[1]]);
      }
    }
    F.turrets.forEach(function (t) { SA.drawTurret(t, F.y0, B); });

    // 3. stairs
    plan.stairs.forEach(function (s) {
      var dy = s.b[2] - s.a[2], dz = s.b[1] - s.a[1], nst = Math.max(2, Math.round(Math.abs(dy) / 0.2));
      for (var k = 0; k < nst; k++) {
        var za = s.a[1] + dz * k / nst, zb = s.a[1] + dz * (k + 1) / nst, yt = s.a[2] + dy * (k + 1) / nst;
        B.box('stone', -s.w / 2, s.w / 2, Math.min(s.a[2], s.b[2]) - 1.2, yt, Math.min(za, zb), Math.max(za, zb), { col: [0.7, 0.7, 0.7], bottom: false });
      }
      [-1, 1].forEach(function (sd) {
        B.beam('gold', [sd * (s.w / 2 + 0.4), s.a[2] + 1.1, s.a[1]], [sd * (s.w / 2 + 0.4), s.b[2] + 1.1, s.b[1]], 0.35, 0.35);
        B.beam('stone', [sd * (s.w / 2 + 0.4), s.a[2] + 0.4, s.a[1]], [sd * (s.w / 2 + 0.4), s.b[2] + 0.4, s.b[1]], 0.8, 1.0);
      });
    });

    // 4. the processional: pool copings, a diamond inlay between pools, lamps
    plan.pools.forEach(function (p) {
      var c = 1.2, y0 = P0.y1, y1 = p.rim;
      B.box('stone', p.x0 - c, p.x1 + c, y0, y1, p.z0 - c, p.z0, { col: [0.5, 0.5, 0.52] });
      B.box('stone', p.x0 - c, p.x1 + c, y0, y1, p.z1, p.z1 + c, { col: [0.5, 0.5, 0.52] });
      B.box('stone', p.x0 - c, p.x0, y0, y1, p.z0, p.z1, { col: [0.5, 0.5, 0.52] });
      B.box('stone', p.x1, p.x1 + c, y0, y1, p.z0, p.z1, { col: [0.5, 0.5, 0.52] });
      B.box('void', p.x0, p.x1, y0 - 0.02, y0 + 0.02, p.z0, p.z1, { bottom: false });
      B.beam('gold', [p.x0 - c, y1 + 0.06, p.z0 - c / 2], [p.x1 + c, y1 + 0.06, p.z0 - c / 2], 0.25, 0.12);
      B.beam('gold', [p.x0 - c, y1 + 0.06, p.z1 + c / 2], [p.x1 + c, y1 + 0.06, p.z1 + c / 2], 0.25, 0.12);
    });
    for (var di = 0; di + 1 < plan.pools.length; di++) {
      var mz = (plan.pools[di].z1 + plan.pools[di + 1].z0) / 2, yI = P0.y1 + 0.12, s = 5;
      B.face('stone', [[-s * 0.7, yI, mz], [0, yI, mz - s], [s * 0.7, yI, mz], [0, yI, mz + s]], [0, 1, 0], { col: [0.28, 0.28, 0.3] });
      B.face('gem', [[-1.1, yI + 0.04, mz], [0, yI + 0.04, mz - 1.5], [1.1, yI + 0.04, mz], [0, yI + 0.04, mz + 1.5]], [0, 1, 0]);
      B.box('stone', -s * 0.75, s * 0.75, P0.y1, yI, mz - s * 1.05, mz + s * 1.05, { col: [0.55, 0.55, 0.57], bottom: false });
    }
    plan.lamps.forEach(function (l) {
      B.cyl('hull', l.x, l.z, l.y0, l.y0 + l.h, 0.22, 0.18, 6);
      B.cyl('gold', l.x, l.z, l.y0 + l.h, l.y0 + l.h + 0.25, 0.3, 0.3, 6);
      B.cyl('gem', l.x, l.z, l.y0 + l.h + 0.25, l.y0 + l.h + 0.95, 0.22, 0, 4);
    });

    // 5. garden beds: diamond parterres, a basalt curb and turf
    plan.beds.forEach(function (bd) {
      var bp = SA.starPts(4, bd.R, bd.R * 0.46, bd.rot, bd.x, bd.z);
      B.walls('stone', bp, P0.y1 - 0.1, bd.y, { col: [0.72, 0.72, 0.7] });
      B.fan('turf', bp, bd.x, bd.z, bd.y, { uv: 3, col: [0.5, 0.66, 0.42] });
      var ib = SA.scalePts(bp, 0.55, bd.x, bd.z);   // an inner diamond of flowers: the gardens' colour
      B.fan('turf', ib, bd.x, bd.z, bd.y + 0.06, { uv: 2, col: [1.0, 0.62, 0.48] });
    });

    // 6. the gate and the Grand Star's portal
    SA.drawGate(plan.gate, B, { door: false });
    SA.drawGate(plan.portal, B, { door: true });

    var site = B.finish('sa.site', 'Star fort terrace');
    while (site.children.length) G.add(site.children[0]);
    G.userData.tris = site.userData.tris;
    G.userData.calls = site.userData.calls;
    // the plinth tops as drawn ground, so the audits measure the terraces as seen
    G.updateMatrixWorld(true);
    G.children.forEach(function (m) { if (m.name === 'sa.site.pave' || m.name === 'sa.site.turf') KDRAWN.add(KDRAWN.fromObject(m)); });

    // 7. tags: the plinths, fort, gate, pools, beds (before the flora is drawn into them)
    if (TAGS) {
      TAGS.add({ 'class': 'infrastructure', key: P0.id, name: 'Star fort terrace', at: [0, P0.y1, 0], size: [P0.R * 2, P0.R * 2, P0.y1], tags: { culture: 'ancient', types: ['infrastructure', 'civic'] }, frag: '55-sa-site.js' });
      TAGS.add({ 'class': 'infrastructure', key: P1.id, name: 'Grand terrace', at: [0, P1.y1, 0], size: [P1.R * 2, P1.R * 2, P1.y1 - P1.y0], tags: { culture: 'ancient', types: ['infrastructure', 'civic'] }, frag: '55-sa-site.js' });
      TAGS.add({ 'class': 'infrastructure', key: F.id, name: F.name, at: [0, F.y0, 0], size: [P0.R * 2, P0.R * 2, F.y1 - F.y0], tags: { culture: 'ancient', types: ['infrastructure', 'military'] }, frag: '55-sa-site.js' });
      F.turrets.forEach(function (t) { TAGS.add({ 'class': 'infrastructure', key: t.id, name: 'Fort turret', at: [t.x, F.y0, t.z], size: [t.r * 2, t.r * 2, t.h], tags: { culture: 'ancient', types: ['military'] }, frag: '55-sa-site.js' }); });
      [plan.gate, plan.portal].forEach(function (g) { TAGS.add({ 'class': 'building', key: g.id, name: g.name, at: [g.x, g.y0, g.z], size: [g.w, g.d, g.wall + g.rise], tags: { culture: 'ancient', types: ['civic', 'infrastructure'], landmark: g.id === 'sa.gate' }, frag: '55-sa-site.js' }); });
      plan.pools.forEach(function (p) { TAGS.add({ 'class': 'feature', key: p.id, name: p.name, at: [0, p.level, (p.z0 + p.z1) / 2], size: [p.x1 - p.x0, p.z1 - p.z0, 0.6], tags: { culture: 'ancient', types: ['park'] }, frag: '55-sa-site.js' }); });
      plan.lamps.forEach(function (l) { TAGS.add({ 'class': 'furniture', key: l.id, name: 'Processional lamp', at: [l.x, l.y0, l.z], size: [0.5, 0.5, l.h + 1], tags: { culture: 'ancient', types: ['infrastructure'], setting: 'outdoor', kind: 'lamp' }, frag: '55-sa-site.js' }); });
      plan.beds.forEach(function (bd) { TAGS.add({ 'class': 'feature', key: bd.id, name: 'Garden parterre', at: [bd.x, bd.y, bd.z], size: [bd.R * 2, bd.R * 2, 0.4], tags: { culture: 'ancient', types: ['park'] }, frag: '55-sa-site.js' }); });
    }
    return G;
  };

  // ---- the gardens' trees: the Northern Highlands kit's builders read in place (a placeholder biome: README.md says a
  // building set with no biome given takes one and expects it replaced when the arcology is placed on the map)
  SA.growFlora = function (plan) {
    var G = new THREE.Group();
    G.name = 'sa.flora';
    if (typeof BIO === 'undefined' || !BIO.kits || !BIO.kits.nhighlands) return G;
    var list = [];
    plan.beds.forEach(function (bd) { bd.trees.forEach(function (t) { list.push(t); }); });
    var saved = BIO.kits, sc = BIO.host.scene, o0 = BIO.owner, rg = BIO.range, planted = 0;
    BIO.owner = null; BIO.range = null;
    try {
      list.forEach(function (p) {
        var dot = p.ref.indexOf('.'), b = BIO.kitBuilder(p.ref.slice(0, dot), p.ref.slice(dot + 1));
        if (!b) return;
        if (BIO.fn && BIO.fn.reseed) BIO.fn.reseed(p.seed);
        var T = b.make(p.x, p.y, p.z);
        T.H *= p.scale; T.crownR *= p.scale; T.rb *= p.scale;
        b.grow(T, 2);
        planted++;
        if (TAGS) TAGS.add({ 'class': 'flora', key: p.ref, name: 'Garden ' + p.ref.split('.')[1], at: [p.x, p.y, p.z], size: [4, 4, 9],
          tags: { biome: 'nhighlands', climate: 'temperate', aridity: 'mild', abyssal: false, riparian: 'non', harvest: 'wood', placeholder: true }, frag: '55-sa-site.js' });
      });
      BIO.kits = { nhighlands: saved.nhighlands };
      BIO.host.scene = G;
      BIO.bake();
    } finally {
      BIO.kits = saved; BIO.host.scene = sc; BIO.owner = o0; BIO.range = rg;
    }
    G.traverse(function (m) { if (m.isMesh) m.userData.decor = true; });
    G.userData.planted = planted;
    return G;
  };

  // ---- core/walk: the terraces, the stairs, the pool copings, the parapet and every star's ground-floor walls
  SA.walkSync = function (plan) {
    if (typeof KWALK === 'undefined') return 0;
    var W = KWALK, n = 0;
    W.clear();
    plan.plinths.forEach(function (p) { W.poly({ pts: p.pts.map(function (q) { return [q[0], q[1], p.y1]; }), name: p.id, tag: 'terrace' }); n++; });
    plan.stairs.forEach(function (s) { W.strip({ a: s.a, b: s.b, w: s.w, name: s.name, tag: 'stair' }); n++; });
    function wallBlocks(a, b, y0, y1, t, tag) {
      var L = Math.hypot(b[0] - a[0], b[1] - a[1]), k = Math.max(1, Math.ceil(L / 3));
      for (var i = 0; i < k; i++) {
        var x = a[0] + (b[0] - a[0]) * (i + 0.5) / k, z = a[1] + (b[1] - a[1]) * (i + 0.5) / k, h = Math.max(t, L / k) / 2;
        W.block([x - h, x + h, z - h, z + h, y0, y1], tag); n++;
      }
    }
    plan.stars.forEach(function (st) {
      var P = SA.footprint(st), t0 = st.tiers[0];
      for (var i = 0; i < P.length; i++) wallBlocks(P[i], P[(i + 1) % P.length], t0.y0, t0.y1, 0.6, 'wall');
    });
    (plan.fort.segments || []).forEach(function (sg) { wallBlocks(sg.a, sg.b, plan.fort.y0, plan.fort.y1, plan.fort.t, 'wall'); });
    plan.pools.forEach(function (p) { W.block([p.x0 - 1.2, p.x1 + 1.2, p.z0 - 1.2, p.z1 + 1.2, SA.DIM.P0.y1, p.rim], 'wall'); n++; });
    return n;
  };
})();
