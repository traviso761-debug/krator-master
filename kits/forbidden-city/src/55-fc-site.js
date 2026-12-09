// ================================================================= FORBIDDEN CITY — site: ground, platform, moats, courts  [draw]
// The level ground of Fulcrum (a drawn heightfield in KDRAWN), the precinct's platform by region (court, barbican, yard,
// ring avenue, apron), the berm and the outer moat's dike, the Mirror Moat's quays and islands, the hall terraces and
// their stairs; then, each into the builder of its own style, the walls, towers, gates and ranges; the bridges, heads,
// lamps, arches and scaffolds; the Sanctum's proxy; the trees (the Northwestern Lowlands kit, read in place: the
// Eternal State's own biome); and what a walker meets (core/walk). Draws what the plan says; decides nothing.
(function () {
  'use strict';

  FC.buildGround = function () {
    var size = 7200, n = 240, x0 = -size / 2, z0 = -size / 2, dx = size / n, row = n + 1;
    var geo = new THREE.PlaneGeometry(size, size, n, n);
    geo.rotateX(-Math.PI / 2);
    var pos = geo.attributes.position, uv = geo.attributes.uv, H = new Float32Array(row * row), col = new Float32Array(pos.count * 3);
    for (var iz = 0; iz <= n; iz++) {
      for (var ix = 0; ix <= n; ix++) {
        var i = iz * row + ix, x = pos.getX(i), z = pos.getZ(i), y = FC.groundH(x, z);
        pos.setY(i, y); H[i] = y; uv.setXY(i, x / 14, z / 14);
        // the bare ground the city keeps clear round the moat, then the lowland's green
        var d = Math.hypot(x, z), g = Math.max(0, Math.min(1, (d - 1250) / 500)), v = 0.92 + 0.14 * KRAND.gfbm(x * 0.006, z * 0.006, 3, 811);
        col[i * 3] = v * (1 - 0.42 * g); col[i * 3 + 1] = v * (1 - 0.18 * g); col[i * 3 + 2] = v * (1 - 0.52 * g);
      }
    }
    geo.setAttribute('color', new THREE.BufferAttribute(col, 3));
    geo.computeVertexNormals();
    geo.computeBoundingSphere();
    KDRAWN.add(KDRAWN.grid({ x0: x0, z0: z0, dx: dx, dz: dx, nx: n, nz: n, h: H }));
    var m = new THREE.Mesh(geo, FC.mats().ground);
    m.name = 'fc.ground';
    m.userData.inspectLabel = 'The bare ground round the moat';
    m.receiveShadow = true;
    return m;
  };

  function cen(pts) { var x = 0, z = 0; pts.forEach(function (p) { x += p[0]; z += p[1]; }); return [x / pts.length, z / pts.length]; }

  // styleB(style) -> the builder of that style. Returns the site's own group; fills the style builders.
  FC.buildSite = function (plan, styleB) {
    var B = SA.builder(), D = FC.DIM, Y = D.Y, PY = Y.plat, seed = plan.seed;
    var FLOOR = { court: ['pave', [1, 1, 1]], barbican: ['pave', [0.86, 0.86, 0.84]], avenue: ['pave', [0.93, 0.93, 0.9]], apron: ['pave', [1.12, 1.12, 1.1]], yard: ['turf', [0.95, 1, 0.95]] };

    // 1. the platform's floors
    plan.floors.forEach(function (f) { var c = cen(f.pts), k = FLOOR[f.kind]; B.fan(k[0], f.pts, c[0], c[1], f.y, { uv: 7, col: k[1] }); });
    var O = plan.outline, n = O.length, i;
    for (i = 0; i < n; i++) {
      var j = (i + 1) % n;
      // the berm outside the wall, then the outer moat's dike and its skirt to the bare ground
      B.face('turf', [[O[i][0], PY, O[i][1]], [O[j][0], PY, O[j][1]], [plan.berm[j][0], PY, plan.berm[j][1]], [plan.berm[i][0], PY, plan.berm[i][1]]], [0, 1, 0], { uv: 5, col: [0.86, 0.92, 0.84] });
      B.face('pave', [[plan.moat[i][0], Y.dike, plan.moat[i][1]], [plan.moat[j][0], Y.dike, plan.moat[j][1]], [plan.dike[j][0], Y.dike, plan.dike[j][1]], [plan.dike[i][0], Y.dike, plan.dike[i][1]]], [0, 1, 0], { uv: 6, col: [0.8, 0.8, 0.78] });
      var No = SA.edgeOut(plan.moat, i);
      B.face('stone', [[plan.moat[i][0], -1, plan.moat[i][1]], [plan.moat[j][0], -1, plan.moat[j][1]], [plan.moat[j][0], Y.dike, plan.moat[j][1]], [plan.moat[i][0], Y.dike, plan.moat[i][1]]], [-No[0], 0, -No[1]], { uv: 4 });
      B.face('turf', [[plan.dike[i][0], Y.dike, plan.dike[i][1]], [plan.dike[j][0], Y.dike, plan.dike[j][1]], [plan.skirt[j][0], -0.05, plan.skirt[j][1]], [plan.skirt[i][0], -0.05, plan.skirt[i][1]]], [No[0] * 0.3, 0.95, No[1] * 0.3], { uv: 5, col: [0.8, 0.86, 0.78] });
    }
    B.walls('stone', plan.berm, -1.5, PY, { uv: 4 });
    // 2. the Mirror Moat: the Sanctum's quay, the avenue's bank, the bed; the islands and the first furrow
    var ap = plan.inner.apron, bk = plan.inner.bank;
    B.walls('stone', ap, Y.moatInBed, PY, { uv: 4 });
    for (i = 0; i < 6; i++) {
      var j6 = (i + 1) % 6, Nb = SA.edgeOut(bk, i);
      B.face('stone', [[bk[i][0], Y.moatInBed, bk[i][1]], [bk[j6][0], Y.moatInBed, bk[j6][1]], [bk[j6][0], PY, bk[j6][1]], [bk[i][0], PY, bk[i][1]]], [-Nb[0], 0, -Nb[1]], { uv: 4 });
      B.face('void', [[ap[i][0], Y.moatInBed, ap[i][1]], [ap[j6][0], Y.moatInBed, ap[j6][1]], [bk[j6][0], Y.moatInBed, bk[j6][1]], [bk[i][0], Y.moatInBed, bk[i][1]]], [0, 1, 0]);
      B.beam('trim', [ap[i][0], PY + 0.12, ap[i][1]], [ap[j6][0], PY + 0.12, ap[j6][1]], 0.5, 0.24, { ends: false });
      B.beam('trim', [bk[i][0], PY + 0.12, bk[i][1]], [bk[j6][0], PY + 0.12, bk[j6][1]], 0.5, 0.24, { ends: false });
    }
    plan.islands.forEach(function (is) {
      B.walls('stone', is.pts, Y.moatInBed, is.y, { uv: 4 });
      B.fan('turf', is.pts, is.c[0], is.c[1], is.y, { uv: 4 });
      var ipv = SA.scalePts(is.pts, 0.62, is.c[0], is.c[1]);
      B.fan('pave', ipv, is.c[0], is.c[1], is.y + 0.08, { uv: 5, col: [1.05, 1.05, 1.03] });
      for (var e = 0; e < 6; e++) B.beam('trim', [is.pts[e][0], is.y + 0.1, is.pts[e][1]], [is.pts[(e + 1) % 6][0], is.y + 0.1, is.pts[(e + 1) % 6][1]], 0.36, 0.2, { ends: false });
    });
    plan.fields.forEach(function (f) {
      FC.xf(B, f.th - Math.PI / 2, f.c[0], f.y, f.c[1], function () {
        B.box('soil', -f.w / 2, f.w / 2, 0.02, 0.1, f.at - 0.6, f.at + f.d + 0.6, { bottom: false });
        for (var r = 0; r < f.rows; r++) { var z = f.at + (r + 0.5) * f.d / f.rows; B.box('soil', -f.w / 2 + 0.6, f.w / 2 - 0.6, 0.1, 0.34, z - 0.36, z + 0.36, { bottom: false, col: [1.25, 1.2, 1.15] }); }
      });
    });
    // 3. the hall terraces and their stairs
    plan.terraces.forEach(function (t) {
      B.walls('wall', t.pts, t.y0, t.y1, { uv: 5 });
      B.fan('pave', t.pts, t.c[0], t.c[1], t.y1, { uv: 7, col: [1.1, 1.1, 1.08] });
      for (var e = 0; e < 6; e++) B.beam('trim', [t.pts[e][0], t.y1 + 0.1, t.pts[e][1]], [t.pts[(e + 1) % 6][0], t.y1 + 0.1, t.pts[(e + 1) % 6][1]], 0.4, 0.22, { ends: false });
    });
    plan.stairs.forEach(function (s) {
      var dxs = s.b[0] - s.a[0], dzs = s.b[1] - s.a[1], run = Math.hypot(dxs, dzs), dy = s.b[2] - s.a[2], ns = Math.max(2, Math.round(dy / 0.2)), yaw = FC.yawTo(dxs / run, dzs / run);
      for (var k = 0; k < ns; k++) {
        var f = (k + 0.5) / ns, yt = s.a[2] + dy * (k + 1) / ns;
        B.obox('stone', s.a[0] + dxs * f, (s.a[2] - 0.3 + yt) / 2, s.a[1] + dzs * f, yaw, s.w, yt - s.a[2] + 0.3, run / ns, { bottom: false, col: [1.3, 1.3, 1.28] });
      }
    });
    // an apron of paving round every star that stands on a lawn
    plan.stars.forEach(function (st) {
      if (st.kind !== 'bureau' && st.kind !== 'pavilion') return;
      var apn = SA.scalePts(SA.footprint(st), 1 + 5 / st.tiers[0].R, st.cx, st.cz);
      B.fan('pave', apn, st.cx, st.cz, st.base + 0.12, { uv: 6, col: [0.9, 0.9, 0.88] });
    });

    // 4. walls, towers, gates and ranges, each in its stratum's style
    plan.walls.forEach(function (w) { FC.drawWall(styleB(FC.styleOf(w)), w, PY); });
    plan.turrets.forEach(function (t) { FC.drawTurret(styleB(FC.styleOf(t)), t, PY); });
    plan.gates.forEach(function (g) {
      var Bg = styleB(g.style);
      FC.xf(Bg, g.th - Math.PI / 2, g.x, 0, g.z, function () {
        SA.drawGate({ x: 0, z: 0, y0: g.y0, w: g.w, wall: g.wall, rise: g.rise, d: g.d, archW: g.archW, archH: g.archH }, Bg, { door: false });
      });
      // the Clock looks into its court: drawn in the gate's frame on the side away from the gate's own front
      if (g.clock) FC.xf(Bg, g.th - Math.PI / 2, g.x, g.y0, g.z, function () { FC.drawClock(Bg, g); });
    });
    plan.ranges.forEach(function (r) { FC.drawRange(styleB(r.style), r, seed, FC.STAGE.doors[r.id]); });

    // 5. bridges, heads, lamps, arches, scaffolds
    plan.bridges.forEach(function (b) { FC.drawBridge(B, b); });
    plan.heads.forEach(function (h) { FC.drawHead(B, h); });
    plan.statues.forEach(function (t) { FC.drawStatue(B, t); });
    plan.lamps.forEach(function (l) { FC.drawLamp(B, l); });
    plan.masts.forEach(function (m) { FC.drawMast(B, m); });
    plan.scaffolds.forEach(function (s) { FC.drawScaffold(B, s); });

    var G = FC.finish(B, 'fc.site', 'The precinct', null);
    G.updateMatrixWorld(true);
    G.children.forEach(function (m) { if (m.name === 'fc.site.pave' || m.name === 'fc.site.turf') KDRAWN.add(KDRAWN.fromObject(m)); });
    return G;
  };

  FC.buildSanctum = function (plan) {
    var B = SA.builder(), SP = SANCTUM.plan({}), info = null;
    var py = FC.DIM.Y.plat;
    FC.xf(B, 0, 0, py, 0, function () { info = FC.drawSanctum(B, SP, plan.seed); });
    info.heads.forEach(function (h) { FC.drawHead(B, Object.assign({}, h, { at: [h.at[0], h.at[1] + py, h.at[2]] })); });
    var G = FC.finish(B, 'fc.sanctum', 'The Sanctum (proxy from its plan)', null);
    G.userData.heads = info.heads.length;
    return G;
  };

  // ---- the trees: the Northwestern Lowlands kit's builders, read in place (LORE.md 6.19: the Eternal State's lowland)
  FC.growFlora = function (plan) {
    var G = new THREE.Group();
    G.name = 'fc.flora';
    if (typeof BIO === 'undefined' || !BIO.kits || !BIO.kits.nwlowlands) return G;
    var saved = BIO.kits, sc = BIO.host.scene, o0 = BIO.owner, rg = BIO.range, planted = 0;
    BIO.owner = null; BIO.range = null;
    try {
      plan.trees.forEach(function (p) {
        var dot = p.ref.indexOf('.'), b = BIO.kitBuilder(p.ref.slice(0, dot), p.ref.slice(dot + 1));
        if (!b) return;
        if (BIO.fn && BIO.fn.reseed) BIO.fn.reseed(p.seed);
        var T = b.make(p.x, p.y, p.z);
        T.H *= p.scale; T.crownR *= p.scale; T.rb *= p.scale;
        b.grow(T, 2);
        planted++;
        if (TAGS) TAGS.add({ 'class': 'flora', key: p.ref, name: 'Court ' + p.ref.split('.')[1], at: [p.x, p.y, p.z], size: [5, 5, 14],
          tags: { biome: 'nwlowlands', climate: 'subtropic', aridity: 'humid', abyssal: false, riparian: p.where === 'island' ? 'yes' : 'no', harvest: 'wood' }, frag: '55-fc-site.js' });
      });
      BIO.kits = { nwlowlands: saved.nwlowlands };
      BIO.host.scene = G;
      BIO.bake();
    } finally {
      BIO.kits = saved; BIO.host.scene = sc; BIO.owner = o0; BIO.range = rg;
    }
    G.traverse(function (m) { if (m.isMesh) m.userData.decor = true; });
    G.userData.planted = planted;
    return G;
  };

  // ---- core/walk: the platform's regions, islands, terraces, stairs and bridges; the walls a walker cannot pass
  FC.walkSync = function (plan) {
    if (typeof KWALK === 'undefined') return 0;
    var W = KWALK, n = 0, Y = FC.DIM.Y;
    W.clear();
    function poly(pts, y, id, tag) { W.poly({ pts: pts.map(function (q) { return [q[0], q[1], y]; }), name: id, tag: tag }); n++; }
    plan.floors.forEach(function (f) { poly(f.pts, f.y, f.id, f.kind); });
    for (var i = 0; i < plan.outline.length; i++) {
      var j = (i + 1) % plan.outline.length;
      poly([plan.outline[i], plan.outline[j], plan.berm[j], plan.berm[i]], Y.plat, 'fc.berm.' + i, 'berm');
      poly([plan.moat[i], plan.moat[j], plan.dike[j], plan.dike[i]], Y.dike, 'fc.dike.' + i, 'dike');
    }
    plan.islands.forEach(function (is) { poly(is.pts, is.y, is.id, 'island'); });
    plan.terraces.forEach(function (t) { poly(t.pts, t.y1, t.id, 'terrace'); });
    plan.stairs.forEach(function (s) { W.strip({ a: s.a, b: s.b, w: s.w, name: s.id, tag: 'stair' }); n++; });
    plan.bridges.forEach(function (b) { W.strip({ a: [b.a[0], b.a[1], b.y0], b: [b.b[0], b.b[1], b.y1], w: b.w, name: b.id, tag: 'bridge' }); n++; });
    function blocks(a, b, y0, y1, t, tag, skip) {
      var L = Math.hypot(b[0] - a[0], b[1] - a[1]), k = Math.max(1, Math.ceil(L / 4));
      for (var q = 0; q < k; q++) {
        var f = (q + 0.5) / k;
        if (skip && Math.abs(f - 0.5) * L < skip) continue;
        var x = a[0] + (b[0] - a[0]) * f, z = a[1] + (b[1] - a[1]) * f, h = Math.max(t, L / k) / 2;
        W.block([x - h, x + h, z - h, z + h, y0, y1], tag); n++;
      }
    }
    plan.stars.forEach(function (st) {
      var P = SA.footprint(st), t0 = st.tiers[0];
      for (var e = 0; e < P.length; e++) blocks(P[e], P[(e + 1) % P.length], t0.y0, t0.y1, 0.6, 'wall');
    });
    plan.ranges.forEach(function (r) { for (var e = 0; e < 4; e++) blocks(r.rect[e], r.rect[(e + 1) % 4], r.y0, r.y0 + r.h, 0.6, 'wall'); });
    plan.walls.forEach(function (w) { blocks(w.a, w.b, Y.plat, Y.plat + w.h, w.t, 'wall', w.door > 0 ? w.door / 2 : 0); });
    return n;
  };
})();
