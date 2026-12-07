/* ================================================================= core/hall host: an Order chapterhouse drawn on core/engine (hceDraw)
   [draw] Step C4 of core/hall/PLAN-CHAPTERHOUSES.md. KHALL.drawChapter (core/hall/80) draws a chapter through an adapter; this is
   the adapter for core/engine (core/engine/30-geo.js: box, cyl, cone, sph, beam by material key; door() and windowAt() record the
   openings; 91f-furnish.js FURNISH places a catalog piece), so the Islanders' chapter at Kautoa and the Eternians' at Lux are
   core/hall's record drawn with their kits' own materials and helpers. Call it from a def's build(o), in the def's local frame
   (origin the plot's centre on the ground, +z the front): the chapter is centred on it (KHALL.chapterFoot's oz).
     hceDraw(E, H, D, o)   E the kit's spec (KHALL.spec), H the chapter's record, D the dress: KHALL.drawChapter's hooks plus
                           D.mk {wall, inner, plinth, stone, wood, timber, plaster, cloth, metal, bronze, glass, water, tile, roof,
                           earth: the kit's material keys; a missing one takes wall's}; o.cut 'ground' | 'upper', o.lift (metres:
                           the whole chapter raised, as on piles; the dress draws what holds it up)
     hceP(mk, oz, lift)    the adapter itself
   The cut's catalog pieces (the Order's Oidong pieces: the page must bundle the catalog's oidong culture) are placed with FURNISH;
   the record goes to VNH_SITES and the count to window._hallFurn, the names the halls' checks read
   (kits/iziz-vernacular/hall_verify.py, chapters mode). A placed Oidong piece is retagged culture 'order', style 'oidong' in
   core/tags (hceTagOrder), as the Vernacular's halls tag them. */
var VNH_SITES = (typeof VNH_SITES !== 'undefined' && VNH_SITES) ? VNH_SITES : [];
if (typeof window !== 'undefined') window.VNH_SITES = VNH_SITES;
function hceP(mk, oz, lift) {
  lift = lift == null ? 0 : lift; const k = m => mk[m] || mk.wall;
  return {
    box: (m, x, y, z, w, h, d, ry, c) => box(k(m), x, y + lift, z + oz, w, h, d, c, ry || 0),
    cyl: (m, x, y, z, r, h, c, o) => { o = o || {};
      if (o.open) { const n = o.seg == null ? 36 : o.seg, t = Math.max(.08, Math.min(.18, r * .04));   /* no caps: a ring of staves */
        for (let i = 0; i < n; i++) { const a = (i + .5) / n * Math.PI * 2; box(k(m), x + Math.sin(a) * (r - t / 2), y + lift, z + oz + Math.cos(a) * (r - t / 2), 2 * Math.PI * r / n + .02, h, t, c, a); } return; }
      cyl(k(m), x, y + lift, z + oz, r, h, c, o.seg == null ? 24 : o.seg); },
    cone: (m, x, y, z, r, h, c) => cone(k(m), x, y + lift, z + oz, r, h, c, 24),
    ball: (m, x, y, z, r, c) => sph(k(m), x, y + lift, z + oz, r, c),
    beam: (m, a, b, w, c) => beam(k(m), [a[0], a[1] + lift, a[2] + oz], [b[0], b[1] + lift, b[2] + oz], w, c),
    window: (x, y, z, ry, w, h) => { const s = Math.sin(ry), q = Math.cos(ry);
      box(k('glass'), x + s * .05, y + lift, z + oz + q * .05, Math.abs(q) * w + .04, h, Math.abs(s) * w + .04, 0x1c2a3a, 0); windowAt(x, y + lift, z + oz, ry, w, h, 0); },
    door: (x, y, z, ry, w, h, c) => { const s = Math.sin(ry), q = Math.cos(ry);
      box(k('wood'), x + s * .05, y + lift, z + oz + q * .05, Math.abs(q) * w + .04, h, Math.abs(s) * w + .04, c, 0); door(x, y + lift, z + oz, ry, w, h); }
  };
}
/* the Order's Oidong pieces are tagged culture 'order', style 'oidong' in core/tags until the oidong culture joins its vocabulary
   (as kits/iziz-vernacular/extra/94h-vnh-hall-furnish.js tags them); the record's tags are read again at every audit */
function hceTagOrder(r) {
  const T = (typeof SVTAGS !== 'undefined' && SVTAGS) ? SVTAGS : null, q = T && r.id != null && T.get ? T.get(String(r.id)) : null;
  if (q && q.tags && q.tags.culture === 'oidong') { q.tags.culture = 'order'; if (q.tags.style == null) q.tags.style = 'oidong'; }
}
function hceDraw(E, H, D, o) {
  o = o || {}; const ft = KHALL.chapterFoot(H), lift = o.lift == null ? 0 : o.lift, cut = o.cut || null, Hc = cut ? Object.assign({}, H, { id: H.id + '.' + cut }) : H;
  const L = E.layout(H), out = KHALL.drawChapter(H, L, hceP(D.mk || {}, ft.oz, lift), D, { cut });
  const S = (typeof window !== 'undefined') ? (window._hallFurn || (window._hallFurn = { on: true, pieces: 0, missing: [], errors: [] })) : { pieces: 0, missing: [], errors: [] };
  const site = { id: Hc.id, H: Hc, cut, pieces: 0, layout: L };
  for (const p of out.pieces) { site.pieces++;
    if (typeof KratorFurniture === 'undefined' || !KratorFurniture.FURN_BY_KEY[p.key]) { if (S.missing.indexOf(p.key) < 0) S.missing.push(p.key); continue; }
    const r = FURNISH(p.key, p.x, p.y + lift, p.z + ft.oz, p.ry);
    if (r && !r.error) { S.pieces++; hceTagOrder(r); } else S.errors.push(p.key + ': ' + (r && r.error || 'not placed')); }
  VNH_SITES.push(site); return out;
}
