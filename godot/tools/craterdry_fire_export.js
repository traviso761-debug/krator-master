/* godot/tools/craterdry_fire_export.js -- injected into biomes/crater-drylands' page by `tools/harness.py export --inject`
   (godot/README.md, "crater-drylands"): the page's preset wildfire (89-host-fire.js's st.P: upwind of the spine on old fuel, the
   one that runs farthest) as a core/hazard fire record, so Godot's KHazard runs it (KFIRE.run in krator/hazard/states/
   traps_fire_lava.gd, from the record's `front`, as core/hazard/GODOT.md's `fire` field says), and the history's ages and
   flame heights over the tile for the burn's looks. A contributor of its own to core/export's `hazards` section (the page
   does not load core/hazard), in KHAZ.export's shape. Reads only the page's globals (CRATERDRY, FIRE_WIND, TERR, BIO). */
(function () {
  if (typeof EXPORT === 'undefined' || typeof CRATERDRY === 'undefined') return;
  var TMAX = 2400;
  function preset() {
    var best = null;
    (BIO.host.origin || []).forEach(function (o) {
      var x = o[0] - FIRE_WIND[0] * 220, z = o[1] - FIRE_WIND[1] * 220;
      if (Math.hypot(x, z) > TERR.R * 0.8 || CRATERDRY.ageAt(x, z) < 7) return;
      var r = CRATERDRY.fireRun({ x: x, z: z, wind: FIRE_WIND, maxT: 420 });
      if (r.ok && (!best || r.order.length > best.n)) best = { x: r.x, z: r.z, n: r.order.length };
    });
    return best || { x: 0, z: 0, n: 0 };
  }
  window.CRATERDRY_FIRE_PRESET = preset();
  EXPORT.register('hazards', function (ctx) {
    var P = ctx.memo('craterdry-preset', function () { return window.CRATERDRY_FIRE_PRESET; });
    var r = CRATERDRY.fireRun({ x: P.x, z: P.z, wind: FIRE_WIND, maxT: TMAX });
    if (!r.ok) return null;
    var cells = [], arrive = [], H = [], x0 = Infinity, x1 = -Infinity, z0 = Infinity, z1 = -Infinity;
    r.order.forEach(function (c) {
      var i = c % r.N, j = (c - i) / r.N, x = r.x0 + i * r.cs, z = r.z0 + j * r.cs;
      if (ctx.box && !ctx.inBox(x, z)) return;
      cells.push(c); arrive.push(Math.round(r.arrive[c] * 100) / 100); H.push(Math.round(r.H[c] * 100) / 100);
      x0 = Math.min(x0, x); x1 = Math.max(x1, x); z0 = Math.min(z0, z); z1 = Math.max(z1, z);
    });
    if (!cells.length) return null;
    var hc = r.cs / 2, cx = (x0 + x1) / 2, cz = (z0 + z1) / 2, y = BIO.terrainH(cx, cz);
    /* the band holds the whole relief of the burning cells (a hillside fire is still in its record at the top and the foot) */
    var lo = Math.min.apply(null, H), relief = Math.max.apply(null, H) - lo;
    var hz = { kind: 'fire', effect: 'burn', danger: 0.9, dose: 5, falloff: 'none', stateFn: 'KFIRE.run', seed: null,
      fire: { lit: 0, burn: CRATERDRY.FIRE_SEC ? 30 : 30, smoulder: 400, smoulderK: 0.3, x: r.x, z: r.z, wind: FIRE_WIND.slice() },
      radiant: { reach: 10, dose: 1, danger: 0.3 }, shape: { type: 'box', w: x1 - x0 + 2 * hc, d: z1 - z0 + 2 * hc, h: 14 + relief, y0: -2 - (y - lo) },
      tell: { colour: '#ff9a30', fx: 'flame', sound: 'crackle', sign: null }, nav: { travel: 1, enter: 0, avoid: true, layer: 2 } };
    var rec = { id: 'craterdry:wildfire', uid: null, at: [cx, y, cz], ry: 0, hazard: hz,
      shape: { type: 'box', at: [cx, y, cz], ry: 0, w: hz.shape.w, d: hz.shape.d, h: hz.shape.h, y0: hz.shape.y0 },
      front: { N: r.N, cs: r.cs, x0: r.x0, z0: r.z0, cells: cells, arrive: arrive, H: H, flameH: CRATERDRY.FLAME_H, preset: [P.x, P.z] } };
    // the burn mosaic over the tile (the history's grid cropped: each cell's age in years since its last fire, NEVER = 60,
    // and its burnability), for Godot's burn-regrowth cycle (krator/fire/kburn_cycle.gd)
    var FH = CRATERDRY.FIRE, bx = ctx.box || [-1e9, -1e9, 1e9, 1e9];
    var i0 = Math.max(0, Math.floor((bx[0] - FH.x0) / FH.cs)), i1 = Math.min(FH.N - 1, Math.ceil((bx[2] - FH.x0) / FH.cs));
    var j0 = Math.max(0, Math.floor((bx[1] - FH.z0) / FH.cs)), j1 = Math.min(FH.N - 1, Math.ceil((bx[3] - FH.z0) / FH.cs));
    var age = [], base = [];
    for (var j = j0; j <= j1; j++) for (var i = i0; i <= i1; i++) {
      var c2 = j * FH.N + i; age.push(Math.round(FH.last[c2] * 100) / 100); base.push(Math.round(FH.base[c2] * 1000) / 1000);
    }
    rec.history = { cs: FH.cs, x0: FH.x0 + i0 * FH.cs, z0: FH.z0 + j0 * FH.cs, ni: i1 - i0 + 1, nj: j1 - j0 + 1, age: age, base: base, never: CRATERDRY.NEVER };
    return { format: 'krator-hazard', version: 1, convention: { units: 'm, s, kg', up: '+y', x: 'east', z: 'south' }, kinds: {}, layers: { walk: 1, avoid: 2 },
      records: [rec] };
  }, { by: 'craterdry-fire' });
})();
