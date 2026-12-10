/* ==================== YUNI FRONTIER: the interiors drawn (PLAN-FRONTIER.md section 0; 2026-12-10) ==================== */
/* [web]. The frontier page plans and furnishes every house's interior (59f YFMOD.interior: one kits/interiors body a cell, the
   cells of a block joined by doorways) inside its hollow walls (59h, F.hollow), through core/furnish (KFURN) on the catalog
   (KratorFurniture) and the interiors core (KratorInteriors), both bundled by build.py --frontier as 65z, so this fragment sorts after it (66). On by default, as Girder's:
   ?interiors=0 draws the houses solid again, ?furniture=0 places nothing. The walls are 59h's; the plan's rooms, floors, walls
   and stairs go into core/walk (KWALK), and every planned door is counted in KDOORCUT ('yuni-frontier': a street door is a
   59g opening, a doorway between cells is cut by 59h), so the harness's doors-cut assert reads them.
   The sheet's take (targets/sheet/98-ys-take.js) asks `LOCF.interiors` whether rooms are planned on the page (then it blocks no
   footprint and the doors open); this page has no Locus fork, so YFF answers under that name (TODO.md: a neutral flag at the
   next rebuild of the sheet pages). */
var YFF = globalThis.YFF = null;
(function(){
  if(typeof KFURN === 'undefined' || typeof KratorFurniture === 'undefined' || typeof KratorInteriors === 'undefined') return;
  /* the sheet's fragments share one function scope, so the bundle's KratorInteriors is this scope's; a tool that hooks the
     page's window.KratorInteriors before it loads (tools/asbuilt xanadu.init.js) gets the core copied onto its object, and
     the page furnishes through that one */
  const W = globalThis.KratorInteriors, IX = W && W !== KratorInteriors ? Object.assign(W, KratorInteriors) : KratorInteriors;
  globalThis.KratorInteriors = IX;
  YFF = globalThis.YFF = KFURN.create(Object.assign(KFURN.flags(true), {
    catalog: KFURN.catalogOf(KratorFurniture), interiors: IX, walk: typeof KWALK !== 'undefined' ? KWALK : null,
    idPrefix: 'yff', seed: function(o, ctx, R, x, y, z){ return ((Math.round(x*11 + z*17) + 997) & 0xffff); } }));
  YFF.useInteriors = YFF.on && YFF.interiors;
  YFF.houses = []; YFF.fails = [];
  KFURN.useBatch(YFF, KratorFurniture, IX, { indexed: true });
  /* the plan in the house's own frame (the item's: origin at the lot centre, +z the front), for 59h to draw the upper floors,
     their stairwells and the ladders where the plan put them: [{level, y, thick, rect:[x0,x1,z0,z1], holes:[[x0,x1,z0,z1]]}],
     [{kind, foot, top, w, y0, y1, risers}] */
  YFF.local = function(H){
    if(!YFF.useInteriors || !H.interior) return null;
    const inst = IX.sets.instantiate(H.interior, 0, 0, 0, { baseY: 0, register: false, seed: H.seed & 0xffff, prefix: 'local.' });
    const box = P => { const xs = P.map(p => p[0]), zs = P.map(p => p[1]); return [Math.min.apply(null, xs), Math.max.apply(null, xs), Math.min.apply(null, zs), Math.max.apply(null, zs)]; };
    const floors = [], stairs = [];
    inst.buildings.forEach(function(B){
      (B.floors || []).forEach(function(f){ if(f.level > 0) floors.push({ level: f.level, y: f.y, thick: f.thick == null ? .25 : f.thick, rect: box(f.poly), holes: (f.holes || []).map(box) }); });
      (B.stairs || []).forEach(function(t){ stairs.push({ kind: t.kind, foot: t.foot, top: t.top, w: t.w, y0: t.y0, y1: t.y1, risers: t.risers }); }); });
    return { floors: floors, stairs: stairs };
  };
  /* one house: called by 59h after it draws the record, with the frame F (its world placement) */
  YFF.house = function(F, H){
    if(!YFF.useInteriors || !H.interior) return null;
    const fi = YFF.interior(H.interior, F.x, F.z, F.ry || 0, YFF.adapter, { baseY: F.y, prefix: 'yf.' + YFF.houses.length + '.', seed: H.seed & 0xffff });
    const r = fi.result, s = fi.summary;
    (r.residence && r.residence.fails || []).forEach(function(m){ YFF.fails.push(m); });
    const big = r.inst.rooms.slice().sort(function(a, b){ return (b.area || 0) - (a.area || 0); })[0];
    const ctr = big && big.poly ? big.poly.reduce(function(a, p){ return [a[0] + p[0]/big.poly.length, a[1] + (p[1] != null ? p[1] : p.z)/big.poly.length]; }, [0, 0]) : null;
    YFF.houses.push({ key: H.interior.key, id: H.id, rooms: s.rooms, pieces: s.pieces, at: ctr, y: big ? big.y : 0 });
    return fi;
  };
  /* the batch becomes meshes when the engine's buckets do (75-ys-emit.js calls emitBuckets() once, with no options) */
  const emit0 = emitBuckets;
  emitBuckets = function(opt){
    if(!opt && YFF.batch && !YFF.group){
      const g = YFF.batch.flush(scene); YFF.group = g;
      g.traverse(function(m){ if(!m.isMesh) return; KFURN.linearColours(m.geometry);   /* the batch's sRGB byte colours, linear (as Locus's emit) */
        if(m.material && !m.material.isMeshBasicMaterial && typeof nlMaterial === 'function') nlMaterial(m.material, 'kf-' + (m.material.userData.family || 'furn')); });
      window._furniture = { placed: YFF.placed.length, interiors: YFF.houses.length,
        rooms: YFF.houses.reduce(function(a, h){ return a + h.rooms; }, 0), pieces: YFF.houses.reduce(function(a, h){ return a + h.pieces; }, 0),
        missing: YFF.missing, residenceFails: YFF.fails.length, meshes: g.children.length, tris: Math.round(YFF.batch.tris || 0) };
    }
    return emit0(opt);
  };
  if(YFF.useInteriors && typeof LOCF === 'undefined') window.LOCF = YFF;
})();
