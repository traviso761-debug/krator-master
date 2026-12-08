// prefix: fu
// ================================================================= FULCRUM - the world: the ward's ground, its waters, quays, bridges and craft, and the
// buildings of its fill ([draw] + [web]). It draws FU's records (40-fu-plan.js) and decides nothing. The canal works and the vessels are
// kits/transit's (KCANAL); the water is core/water's still sheets; the ground is registered with core/drawn.

if (typeof groundM !== 'undefined' && groundM) scene.remove(groundM);
camera.far = 9000; camera.updateProjectionMatrix();
skyCam.far = 9000; skyCam.updateProjectionMatrix();
scene.fog.density = 0.00042;
{
  var fuSc = sun.shadow.camera;
  fuSc.left = -190; fuSc.right = 190; fuSc.top = 190; fuSc.bottom = -190; fuSc.near = 10; fuSc.far = 900;
  fuSc.updateProjectionMatrix();
}
autoViews = function () { return FU_VIEWS; };

var FU_DRAWN = { water: [], bridges: [], vessels: [], quayPieces: 0, trees: 0, ground: null };

function fuRegister(world, grp, cls, kind, key, name, x, y, z, ry, w, d, h, types) {
  grp.position.set(x, y, z); grp.rotation.y = ry; world.add(grp);
  var tid = null;
  if (SVTAGS) {
    tid = SVTAGS.add({ 'class': cls, kind: kind, key: key, name: name, at: [x, y, z], ry: ry, size: [w, d, h],
      tags: { culture: 'eternian', types: types || ['infrastructure'] }, frag: 'kits/transit/src/70-tr-canal-draw.js' }).id;
    grp.userData.tid = tid;
  }
  var bb = new THREE.Box3().setFromObject(grp);
  REG.push({ key: key, name: name, cls: cls, x: x, y: y, z: z, ry: ry, tid: tid, decl: { w: w, d: d, h: h, budget: 48000 },
    bbox: { mn: [bb.min.x, bb.min.y, bb.min.z], mx: [bb.max.x, bb.max.y, bb.max.z] }, tris: grp.userData.tris || 0,
    front: { x: 0, z: d * 0.5, yaw: 0 }, doorCount: 0, furniture: [], children: [] });
  return REG[REG.length - 1];
}

/* the ground: a heightfield over the ward and 96 m round it, coloured by what it is (a quay's paving, a yard's garden, the
   unbuilt ground of the wards not drawn yet, a canal's bed) */
function fuBuildTerrain(world) {
  KDRAWN.clear();
  var b = FU.box, dx = 1.5, nx = Math.ceil((b[2] - b[0]) / dx), nz = Math.ceil((b[3] - b[1]) / dx);
  var geo = new THREE.PlaneGeometry(nx * dx, nz * dx, nx, nz);
  geo.rotateX(-PI / 2); geo.translate(b[0] + nx * dx * 0.5, 0, b[1] + nz * dx * 0.5);
  var pos = geo.attributes.position, nv = (nx + 1) * (nz + 1), Hh = new Float32Array(nv), col = new Float32Array(nv * 3);
  var yards = KSPACE.create({ cell: 24 }), lotBy = {}, i;
  for (i = 0; i < FU.S.lots.length; i++) if (FU.S.lots[i].ward === FU.WARD) lotBy[FU.S.lots[i].id] = FU.S.lots[i];
  for (i = 0; i < FU.F.yards.length; i++) { var yl = lotBy[FU.F.yards[i]]; if (yl) yards.insert(yl, yl.x, yl.z, 6); }
  /* the built lots' flagged pads, apart from the street's grey setts */
  var pads = KSPACE.create({ cell: 24 });
  for (i = 0; i < FU.F.sites.length; i++) { var sl = FU.F.sites[i].lots; for (var q = 0; q < sl.length; q++) { var pl = lotBy[sl[q]]; if (pl) pads.insert(pl, pl.x, pl.z, 6); } }
  for (var iz = 0; iz <= nz; iz++) {
    var z = b[1] + iz * dx;
    for (var ix = 0; ix <= nx; ix++) {
      var k = iz * (nx + 1) + ix, x = b[0] + ix * dx, e = FU.edge(x, z), y = FU.h(x, z);
      Hh[k] = y; pos.setY(k, y);
      var n = KRAND.vnoise(x * 0.21, 0, z * 0.21, 71) * 0.07 - 0.035, r, g, bl;
      if (e < 0.6) { r = 0.10; g = 0.11; bl = 0.10; n *= 0.5; }
      else if (FU.inWard(x, z)) {
        var gdn = yards.some(x, z, 0, function (L) { return Math.hypot(L.x - x, L.z - z) < 5.2; });
        if (gdn) { r = 0.13; g = 0.21; bl = 0.08; }
        else if (pads.some(x, z, 0, function (L) { return Math.hypot(L.x - x, L.z - z) < 5.7; })) { r = 0.36; g = 0.33; bl = 0.27; }
        else { r = 0.17; g = 0.165; bl = 0.155; n *= 0.8; }
      } else { r = 0.25; g = 0.21; bl = 0.14; n *= 1.2; }
      col[k * 3] = r + n; col[k * 3 + 1] = g + n; col[k * 3 + 2] = bl + n;
    }
  }
  geo.setAttribute('color', new THREE.BufferAttribute(col, 3));
  geo.computeVertexNormals();
  var mesh = new THREE.Mesh(geo, new THREE.MeshStandardMaterial({ vertexColors: true, roughness: 0.94, metalness: 0 }));
  mesh.receiveShadow = true; mesh.userData.isGround = true; mesh.userData.probeSkip = true; mesh.name = 'ground';
  world.add(mesh);
  KDRAWN.add(KDRAWN.grid({ x0: b[0], z0: b[1], dx: dx, dz: dx, nx: nx, nz: nz, h: Hh }));
  FU_DRAWN.ground = { nx: nx, nz: nz, tris: nx * nz * 2 };
}

/* the waters: a still sheet a reach (to its water's edge and a little under the quay wall), a round one a basin */
function fuBuildWater(world) {
  WATER.surfaces.length = 0;
  if (WATER.drawn) WATER.drawn.length = 0;
  FU_DRAWN.water.length = 0;
  var lv = FU.level.water, i;
  for (i = 0; i < FU.reaches.length; i++) {
    var r = FU.reaches[i], dx = r.b[0] - r.a[0], dz = r.b[1] - r.a[1], L = Math.hypot(dx, dz), hw = r.hw + 0.35, nx = -dz / L * hw, nz = dx / L * hw;
    var S = WATER.still({ name: r.id, level: lv, poly: [[r.a[0] - nx, r.a[1] - nz], [r.a[0] + nx, r.a[1] + nz], [r.b[0] + nx, r.b[1] + nz], [r.b[0] - nx, r.b[1] - nz]] });
    FU_DRAWN.water.push(WATER.drawStill(S, { scene: world, color: r.gauge === 'trunk' ? 0x1c3f3b : 0x214842, roughness: 0.06, metalness: 0.15 }));
  }
  for (i = 0; i < FU.forks.length; i++) {
    var f = FU.forks[i], poly = [];
    for (var a = 0; a < 28; a++) poly.push([f.x + Math.cos(a / 28 * TAU) * (f.r + 0.35), f.z + Math.sin(a / 28 * TAU) * (f.r + 0.35)]);
    var Sb = WATER.still({ name: f.id, level: lv + 0.006, poly: poly });
    FU_DRAWN.water.push(WATER.drawStill(Sb, { scene: world, color: 0x1c3f3b, roughness: 0.06, metalness: 0.15 }));
    if (SVTAGS) SVTAGS.add({ 'class': 'feature', kind: 'canal_basin', key: 'canal_fork', name: 'Basin ' + f.id, at: [f.x, lv, f.z], ry: 0, size: [f.r * 2, f.r * 2, 2],
      tags: { culture: 'eternian', types: ['infrastructure'] }, frag: KIT.frag });
  }
  if (SVTAGS) for (i = 0; i < FU.reaches.length; i++) { var q = FU.reaches[i];
    SVTAGS.add({ 'class': 'feature', kind: 'canal_reach', key: 'canal_' + q.gauge, name: q.id, at: [(q.a[0] + q.b[0]) / 2, lv, (q.a[1] + q.b[1]) / 2], ry: Math.atan2(q.b[0] - q.a[0], q.b[1] - q.a[1]),
      size: [q.hw * 2, Math.hypot(q.b[0] - q.a[0], q.b[1] - q.a[1]), 2], tags: { culture: 'eternian', types: ['infrastructure'] }, frag: KIT.frag }); }
}

/* the quay walls, the bridges, the landing and its craft, the yards' trees (kits/transit's bucket and builders) */
function fuBuildWorks(world) {
  var G = KCANAL.geom, st = KCANAL.getStyle('eternian'), B = G.bucket(), lv = FU.level, i, k;
  FU_DRAWN.bridges.length = 0; FU_DRAWN.vessels.length = 0; FU_DRAWN.quayPieces = 0; FU_DRAWN.trees = 0;
  var wallH = lv.quay - lv.bed + 0.12;
  /* a wall piece at (x, z) along (ux, uz): dark stone to the bed, a pale coping */
  var piece = function (x, z, ux, uz, len) {
    var rot = [0, Math.atan2(-uz, ux), 0];
    G.box(B, 'stone', x, lv.bed, z, len, wallH, 1.1, st.stoneD, rot);
    G.box(B, 'stone', x, lv.quay + 0.12, z, len, 0.14, 1.3, st.stoneH, rot);
    FU_DRAWN.quayPieces++;
  };
  /* is a point in some water other than reach `skip`: then no wall stands there (a canal's mouth, a basin) */
  var wet = function (x, z, skip) {
    for (var j = 0; j < FU.reaches.length; j++) if (j !== skip && FU.segDist(x, z, FU.reaches[j].a, FU.reaches[j].b) < FU.reaches[j].hw + 0.75) return true;
    for (j = 0; j < FU.forks.length; j++) if (Math.hypot(x - FU.forks[j].x, z - FU.forks[j].z) < FU.forks[j].r + 0.15) return true;
    return false;
  };
  var b = FU.box, inBox = function (x, z) { return x > b[0] && x < b[2] && z > b[1] && z < b[3]; };
  for (i = 0; i < FU.reaches.length; i++) {
    var r = FU.reaches[i], dx = r.b[0] - r.a[0], dz = r.b[1] - r.a[1], L = Math.hypot(dx, dz), ux = dx / L, uz = dz / L, n = Math.max(1, Math.round(L / 3)), pl = L / n;
    for (k = 0; k < n; k++) for (var sd = -1; sd <= 1; sd += 2) {
      var t = (k + 0.5) * pl, off = sd * (r.hw + 0.25), x = r.a[0] + ux * t - uz * off, z = r.a[1] + uz * t + ux * off;
      if (inBox(x, z) && !wet(x, z, i)) piece(x, z, ux, uz, pl + 0.02);
    }
  }
  for (i = 0; i < FU.forks.length; i++) {
    var f = FU.forks[i], m = Math.max(12, Math.round(TAU * f.r / 2.6)), rr = f.r + 0.25, len = TAU * rr / m;
    for (k = 0; k < m; k++) { var a = (k + 0.5) / m * TAU, fx = f.x + Math.cos(a) * rr, fz = f.z + Math.sin(a) * rr, open = false;
      for (var j = 0; j < FU.reaches.length; j++) if (FU.segDist(fx, fz, FU.reaches[j].a, FU.reaches[j].b) < FU.reaches[j].hw + 0.75) open = true;
      if (!open && inBox(fx, fz)) piece(fx, fz, -Math.sin(a), Math.cos(a), len + 0.06); }
  }
  /* a yard's trees: one or two clipped cones a lot left open, seeded by the lot */
  var lotBy = {};
  for (i = 0; i < FU.S.lots.length; i++) if (FU.S.lots[i].ward === FU.WARD) lotBy[FU.S.lots[i].id] = FU.S.lots[i];
  for (i = 0; i < FU.F.yards.length; i++) { var yl = lotBy[FU.F.yards[i]]; if (!yl) continue;
    var hsh = KRAND.hash(FU.world, 41, Math.round(yl.x * 10), Math.round(yl.z * 10)), nt = 1 + (hsh & 1);
    for (k = 0; k < nt; k++) { var ta = KRAND.unit(KRAND.hash(hsh, k, 1)) * TAU, tr = 1.2 + KRAND.unit(KRAND.hash(hsh, k, 2)) * 2.2, th = 2.4 + KRAND.unit(KRAND.hash(hsh, k, 3)) * 1.6;
      var tx = yl.x + Math.cos(ta) * tr, tz = yl.z + Math.sin(ta) * tr;
      G.cyl(B, 'timber', tx, 0, tz, 0.1, 0.14, 1.1, st.timber, 6); G.cone(B, 'verdigris', tx, 1.0, tz, 1.15, th, 0x3e5e3a, 7); FU_DRAWN.trees++; } }
  var works = G.bake(B, null, 'fulcrum:quays');
  works.userData.probeSkip = true; world.add(works);

  /* the bridges: kits/transit's humpback, its deck across the water (local z) */
  for (i = 0; i < FU.bridges.length; i++) {
    var br = FU.bridges[i], tot = br.span + 2 * (br.kind === 'ring' ? 9 : 7.5);
    var bg = KCANAL.draw.bridge({ width: br.w, clearSpan: br.span, totalLen: tot, crownRise: 1.5 }, { style: 'eternian', seed: KRAND.hash(FU.world, 51, i) });
    fuRegister(world, bg, 'feature', 'canal_bridge', br.kind === 'ring' ? 'tr_cart_bridge' : 'et_bridge', 'Bridge ' + br.id, br.x, lv.quay, br.z, br.ry, br.w, tot, 4.5);
    FU_DRAWN.bridges.push(br.id);
    if (typeof KWALK !== 'undefined') { var sx = Math.sin(br.ry), cz = Math.cos(br.ry);
      KWALK.strip({ a: [br.x - sx * tot / 2, br.z - cz * tot / 2, lv.quay], b: [br.x, br.z, lv.quay + 1.85], w: br.w - 0.6, name: br.id + ':a', tag: 'bridge:ramp' });
      KWALK.strip({ a: [br.x, br.z, lv.quay + 1.85], b: [br.x + sx * tot / 2, br.z + cz * tot / 2, lv.quay], w: br.w - 0.6, name: br.id + ':b', tag: 'bridge:ramp' }); }
  }
  /* the landing: a stepped quay on the water it fronts, a barge and a scow at its berths */
  for (i = 0; i < FU.landings.length; i++) {
    var Ld = FU.landings[i], best = null, bd = 1e9;
    for (k = 0; k < FU.reaches.length; k++) { var d = FU.segDist(Ld.x, Ld.z, FU.reaches[k].a, FU.reaches[k].b); if (d < bd) { bd = d; best = FU.reaches[k]; } }
    var rx = best.b[0] - best.a[0], rz = best.b[1] - best.a[1], rl = Math.hypot(rx, rz); rx /= rl; rz /= rl;
    var tt = (Ld.x - best.a[0]) * rx + (Ld.z - best.a[1]) * rz, px = best.a[0] + rx * tt, pz = best.a[1] + rz * tt;
    var ox = Ld.x - px, oz = Ld.z - pz, ol = Math.hypot(ox, oz) || 1; ox /= ol; oz /= ol;          /* from the water to the ward */
    var qy = KCANAL.draw.quay({ len: 30, v: 1 }, { style: 'eternian', seed: KRAND.hash(FU.world, 52, i) });
    fuRegister(world, qy, 'feature', 'canal_landing', 'et_canal_landing', 'Landing ' + Ld.id, px + ox * (best.hw + 1.75), lv.water, pz + oz * (best.hw + 1.75), Math.atan2(-ox, -oz), 30, 3.2, 5);
    var craft = [['et_canal_barge', -9], ['et_tow_scow', 11]];
    for (k = 0; k < craft.length && k < Ld.berths; k++) {
      var built = KCANAL.buildVessel(craft[k][0], { v: 0 }); if (!built) continue;
      var off = best.hw - built.def.B / 2 - 0.7, vx = px + ox * off + rx * craft[k][1], vz = pz + oz * off + rz * craft[k][1], yaw = Math.atan2(-rz, rx);
      built.group.position.set(vx, lv.water, vz); built.group.rotation.y = yaw; world.add(built.group);
      var pose = { x: vx, y: lv.water, z: vz, yaw: yaw }, vt = KCANAL.registerVesselTag(SVTAGS, built.def, pose, { name: built.def.name + ' at ' + Ld.id });
      if (vt) built.group.userData.tid = vt.id;
      KCANAL.registerVesselWalk(typeof KWALK !== 'undefined' ? KWALK : null, built, pose, Ld.id + '.' + k);
      var vb = new THREE.Box3().setFromObject(built.group);
      REG.push({ key: craft[k][0], name: Ld.id + '.' + k, cls: 'vessel', x: vx, y: lv.water, z: vz, ry: yaw, tid: vt ? vt.id : null,
        decl: { w: built.def.L, d: built.def.B, h: built.def.H + built.def.draft, budget: 18000 }, bbox: { mn: [vb.min.x, vb.min.y, vb.min.z], mx: [vb.max.x, vb.max.y, vb.max.z] },
        tris: built.group.userData.tris || 0, front: { x: built.def.L * 0.5, z: 0, yaw: 0 }, doorCount: 0, furniture: [], children: [] });
      FU_DRAWN.vessels.push({ key: craft[k][0], x: vx, z: vz, edge: FU.edge(vx, vz) });
    }
  }
  /* the streets between the combs, as the walk's strips */
  if (typeof KWALK !== 'undefined') for (i = 0; i < FU.S.streets.length; i++) { var sr = FU.S.streets[i]; if (sr.ward !== FU.WARD) continue;
    KWALK.strip({ a: [sr.a[0], sr.a[1], lv.quay], b: [sr.b[0], sr.b[1], lv.quay], w: Math.max(3, sr.w * 0.6), name: sr.id, tag: 'street:lane' }); }
}

/* SITES from the fill, then the engine's own buildWorld, then the ward's ground, water and works */
{
  var fuBaseBuildWorld = buildWorld;
  buildWorld = function () {
    if (typeof KWALK !== 'undefined') KWALK.clear();
    SITES.length = 0;
    for (var i = 0; i < FU.F.sites.length; i++) { var s = FU.F.sites[i];
      if (!DEFS[s.key]) { reportErr('fulcrum: the kit has no ' + s.key); continue; }
      var o = { y: FU.level.quay, v: s.v, name: s.id };
      if (s.o) for (var k in s.o) o[k] = s.o[k];
      /* a modular house takes its slots from its own lot's seed, not from one of the def's six variants */
      if (/^et_mod_(poor|common|ministry)$/.test(s.key) && o.seed == null) { o.seed = KRAND.child(FU.world, s.id); o.id = s.id; }
      SITES.push({ key: s.key, x: s.x, z: s.z, ry: s.ry, o: o }); }
    var w = fuBaseBuildWorld.apply(this, arguments), world = w || WORLD;
    fuBuildTerrain(world); fuBuildWater(world); fuBuildWorks(world);
    if (typeof nightRebuild === 'function') nightRebuild();
    KCANAL.setNightGlow(!!(typeof NIGHT !== 'undefined' && NIGHT.on));
    return world;
  };
}
FRAME_HOOKS.push(function () { if (typeof NIGHT !== 'undefined') KCANAL.setNightGlow(!!NIGHT.on); });
