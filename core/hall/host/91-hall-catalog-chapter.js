/* ================================================================= core/hall host: an Order chapterhouse drawn on the catalog's asset engine (hccDraw)
   [draw] Step C4 of core/hall/PLAN-CHAPTERHOUSES.md. KHALL.drawChapter (core/hall/80) draws a chapter through an adapter; this is the
   adapter for the catalog's ASSET engine (core/catalog/krator-furniture-core.js: an ASSET's build(F) draws through its frame F,
   F.box, F.cyl, F.cone, F.ball, F.beam, F.lathe, F.hipRoof, by colour and material family; F.furn places a catalog piece in the
   building's own group), so Silkhead's chapter (kits/korona, the Korona kit's KH6 set) is core/hall's record drawn with that kit's
   families and helpers. Call it from an ASSET's build(F), in the asset's local frame (origin the footprint's centre on the ground,
   +z the front): the chapter is centred on it (KHALL.chapterFoot's oz).
     hccDraw(F, E, H, D, o)   F the asset frame, E the kit's spec (KHALL.spec), H the chapter's record, D the dress: KHALL.drawChapter's
                              hooks plus D.fam {wall, inner, plinth, stone, wood, timber, plaster, cloth, metal, bronze, glass, water,
                              tile, roof, earth: the kit's families; a missing one takes HCC_FAM's} and D.linear (false: the drawer's
                              sRGB colours go to the engine as they are; else they are made linear, as the catalog kits' palettes
                              are: korLin, brmLin); o.cut 'ground' | 'upper', o.lift (metres: the whole chapter raised; the dress
                              draws what holds it up). Returns the drawing's record.
     hccP(F, oz, fam, lin, lift, used)   the adapter itself; used (a Set) collects every family it drew with (a kit's taboo check)
   Open cylinders (the cut drum's wall, the drum's relief rings) are rings of staves, so they have a thickness; a closed cylinder
   or a cone wider than 1.2 m is a lathe of 36 sides (the engine's cylinders stop at 16); a round window's frame is a short
   cylinder turned to face out of the wall. Windows are a dark pane with a sill and a lintel; doors a leaf, recorded on F.doors as
   kits/korona's korWalls records them. The cut's catalog pieces (the Order's Oidong pieces: the page must bundle the catalog's
   oidong culture) are placed with F.furn into the building's group; the record goes to VNH_SITES and the count to window._hallFurn,
   the names the halls' checks read (kits/iziz-vernacular/hall_verify.py, chapters mode). The structure's mesh count before the
   pieces is kept on the group (_hallStructN), so a host can check the building apart from its furniture. */
var VNH_SITES = (typeof VNH_SITES !== 'undefined' && VNH_SITES) ? VNH_SITES : [];
if (typeof window !== 'undefined') window.VNH_SITES = VNH_SITES;
var HCC_FAM = { wall: 'stone', inner: 'plaster', plinth: 'stone', stone: 'stone', wood: 'wood', timber: 'wood', plaster: 'plaster', cloth: 'cloth',
  metal: 'metal', bronze: 'bronze', glass: 'glass', water: 'glass', tile: 'terracotta', roof: 'terracotta', earth: 'clay' };
var _hccLin = new Map();
function hccLin(c) {
  if (typeof c !== 'number') return c;
  let v = _hccLin.get(c);
  if (v == null) { v = new THREE.Color(c).convertSRGBToLinear().getHex(); _hccLin.set(c, v); }
  return v;
}
function hccP(F, oz, fam, lin, lift, used) {
  fam = fam || {}; lift = (lift == null ? 0 : lift);
  const f = m => { const r = fam[m] || HCC_FAM[m] || fam.wall || HCC_FAM.wall; if (used) used.add(r); return r; };
  const C = c => (lin === false ? c : hccLin(c));
  const Y = y => y + lift, Z = z => z + oz;
  /* a closed lathe: bottom cap, wall, top cap; the corner rows doubled so the rims stay sharp */
  const drum = (m, x, y, z, r, h, c, seg) => F.lathe(x, Y(y), Z(z), [[0, 0], [r, 0], [r, 0], [r, h], [r, h], [0, h]], 0, C(c), f(m), { nu: (seg == null ? 36 : seg), nv: 5 });
  return {
    box: (m, x, y, z, w, h, d, ry, c) => F.box(x, Y(y), Z(z), w, h, d, (ry == null ? 0 : ry), C(c), f(m)),
    cyl: (m, x, y, z, r, h, c, o) => { o = o || {};
      if (o.open) { const n = (o.seg == null ? 36 : o.seg), t = Math.max(.08, Math.min(.18, r * .04));   /* no caps: a ring of staves */
        for (let i = 0; i < n; i++) { const a = (i + .5) / n * Math.PI * 2;
          F.box(x + Math.sin(a) * (r - t / 2), Y(y), Z(z) + Math.cos(a) * (r - t / 2), 2 * Math.PI * r / n + .02, h, t, a, C(c), f(m)); }
        return; }
      if (r > 1.2) drum(m, x, y, z, r, h, c, o.seg); else F.cyl(x, Y(y), Z(z), r, h, 0, C(c), f(m)); },
    cone: (m, x, y, z, r, h, c) => { if (r > 1.2) F.lathe(x, Y(y), Z(z), [[0, 0], [r, 0], [r, 0], [0, h]], 0, C(c), f(m), { nu: 36, nv: 3 });
      else F.cone(x, Y(y), Z(z), r, h, 0, C(c), f(m)); },
    ball: (m, x, y, z, r, c) => F.ball(x, Y(y), Z(z), r, C(c), f(m)),
    /* a bar from the ground (the gate's arch springs from y 0) would dip its lower corners under it: its foot is drawn as a
       block of its own width and the bar starts on it, so the building's lowest point stays the ground (the catalog's rule) */
    beam: (m, a, b, w, c) => { if (b[1] < a[1]) { const t = a; a = b; b = t; }
      const dx = b[0] - a[0], dy = b[1] - a[1], dz = b[2] - a[2], L = Math.hypot(dx, dy, dz), hz = Math.hypot(dx, dz);
      if (a[1] < .001 && L > 1e-6 && hz > 1e-6 && dy > 1e-6) { const dip = w / 2 * hz / L, s = dip / (dy / L);
        if (s < L * .5) { F.box(a[0], Y(0), Z(a[2]), w, dip + .01, w, Math.atan2(dx, dz), C(c), f(m)); a = [a[0] + dx / L * s, a[1] + dy / L * s, a[2] + dz / L * s]; } }
      F.beam(a[0], Y(a[1]), Z(a[2]), b[0], Y(b[1]), Z(b[2]), w, w, C(c), f(m)); },
    /* a round frame standing in a wall facing ry: a short cylinder turned to lie along the wall's normal */
    disc: (m, x, y, z, ry, r, t, c) => {
      const cs = Math.cos(F.ry), sn = Math.sin(F.ry), lz = Z(z), wx = F.x + x * cs + lz * sn, wz = F.z - x * sn + lz * cs;
      const msh = mkCyl(wx, F.y + Y(y) - t / 2, wz, r, t, 0, C(c), f(m));
      if (msh) { msh.position.set(wx, F.y + Y(y), wz); msh.rotation.set(Math.PI / 2, F.ry + ry, 0, 'YXZ'); } },
    hip: (m, x, y, z, w, d, rise, ry, c) => F.hipRoof(x, Y(y), Z(z), w, rise, d, (ry == null ? 0 : ry), C(c), f(m)),
    window: (x, y, z, ry, w, h) => { const s = Math.sin(ry), q = Math.cos(ry), ax = Math.abs(q) > .5;
      F.box(x + s * .04, Y(y), Z(z) + q * .04, ax ? w : .06, h, ax ? .06 : w, 0, C(0x1c2a3a), f('glass'));
      F.box(x + s * .1, Y(y) - .1, Z(z) + q * .1, ax ? w + .3 : .2, .1, ax ? .2 : w + .3, 0, C(0x9a9082), f('stone'));
      F.box(x + s * .08, Y(y) + h, Z(z) + q * .08, ax ? w + .3 : .16, .18, ax ? .16 : w + .3, 0, C(0x9a9082), f('stone')); },
    door: (x, y, z, ry, w, h, c) => { const s = Math.sin(ry), q = Math.cos(ry), ax = Math.abs(q) > .5;
      F.box(x + s * .05, Y(y), Z(z) + q * .05, ax ? w + .04 : .07, h, ax ? .07 : w + .04, 0, C(c == null ? 0x4a3a2a : c), f('wood'));
      (F.doors || (F.doors = [])).push({ side: 'hall', x: +x.toFixed(3), y: +Y(y).toFixed(3), z: +Z(z).toFixed(3), w: w, h: h, ry: +(+ry).toFixed(4) }); },
    reg: (name, x, z, r, h) => { (F.hallRegs || (F.hallRegs = [])).push({ name: name, x: x, z: Z(z), r: r, h: h }); }
  };
}
function hccDraw(F, E, H, D, o) {
  o = o || {}; D = D || {};
  const ft = KHALL.chapterFoot(H), lift = (o.lift == null ? 0 : o.lift), cut = o.cut || null, Hc = cut ? Object.assign({}, H, { id: H.id + '.' + cut }) : H;
  const used = new Set(), L = E.layout(H), P = hccP(F, ft.oz, D.fam, D.linear, lift, used);
  const out = KHALL.drawChapter(H, L, P, D, { cut: cut });
  const g = (typeof _target !== 'undefined' && _target) ? _target : null;
  if (g) g._hallStructN = g.children.length;
  const S = (typeof window !== 'undefined') ? (window._hallFurn || (window._hallFurn = { on: true, pieces: 0, missing: [], errors: [] })) : { pieces: 0, missing: [], errors: [] };
  const site = { id: Hc.id, H: Hc, cut: cut, pieces: 0, layout: L, families: Array.from(used).sort() };
  for (const p of out.pieces) { site.pieces++;
    if (typeof FURN_BY_KEY === 'undefined' || !FURN_BY_KEY[p.key]) { if (S.missing.indexOf(p.key) < 0) S.missing.push(p.key); continue; }
    try { const r = F.furn(p.key, p.x, p.y + lift, p.z + ft.oz, p.ry, { setting: 'indoor' }); if (r) S.pieces++; else S.errors.push(p.key + ': not placed'); }
    catch (e) { S.errors.push(p.key + ': ' + (e && e.message || e)); } }
  out.families = site.families;
  VNH_SITES.push(site); return out;
}
