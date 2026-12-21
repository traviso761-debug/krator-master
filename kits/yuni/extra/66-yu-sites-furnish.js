/* ==================== kits/yuni extra 66: the sites' interiors drawn (Travis, 2026-12-15: "build interiors") ====================
   [web]. The sites page plans and furnishes the rooms of every 59v building (YSROOMS.interior: one kits/interiors body a cell,
   the cells joined by the doorways 59v cuts) inside its hollow walls, through core/furnish (KFURN) on the catalog
   (KratorFurniture) and the interiors core (KratorInteriors), both bundled by build.py --sites as 65z, so this fragment sorts
   after it. The frontier page's glue (src/66-yf-frontier-furnish.js) is the pattern. On by default: ?interiors=0 draws the
   buildings solid with their doors locked, ?furniture=0 places nothing. The plan's rooms, floors and walls go into core/walk
   (KWALK). The sheet's take (targets/sheet/98-ys-take.js) asks `LOCF.interiors` whether rooms are planned on the page (then it
   blocks no footprint and the doors open); this page has no Locus fork, so YSF answers under that name, as YFF does. */
var YSF = globalThis.YSF = null;
(function(){
  if(typeof KFURN === 'undefined' || typeof KratorFurniture === 'undefined' || typeof KratorInteriors === 'undefined' || typeof YSROOMS === 'undefined') return;
  /* a tool that hooks window.KratorInteriors before the page loads (tools/asbuilt xanadu.init.js) gets the core copied onto its object */
  const W = globalThis.KratorInteriors, IX = W && W !== KratorInteriors ? Object.assign(W, KratorInteriors) : KratorInteriors;
  globalThis.KratorInteriors = IX;
  YSF = globalThis.YSF = KFURN.create(Object.assign(KFURN.flags(true), {
    catalog: KFURN.catalogOf(KratorFurniture), interiors: IX, walk: typeof KWALK !== 'undefined' ? KWALK : null,
    idPrefix: 'ysf', seed: function(o, ctx, R, x, y, z){ return ((Math.round(x*11 + z*17) + 997) & 0xffff); } }));
  YSF.useInteriors = YSF.on && YSF.interiors;
  YSF.houses = []; YSF.fails = [];
  KFURN.useBatch(YSF, KratorFurniture, IX, { indexed: true });
  /* one building: called by 59v after it draws the block, with the frame F (its world placement); the seed from where it stands */
  YSF.house = function(F, key){
    if(!YSF.useInteriors) return null;
    const item = YSROOMS.interior(key), seed = (Math.round(F.x*13 + F.z*7) + 4099) & 0xffff;
    const fi = YSF.interior(item, F.x, F.z, F.ry || 0, YSF.adapter, { baseY: F.y, prefix: 'ys.' + YSF.houses.length + '.', seed: seed });
    const r = fi.result, s = fi.summary;
    (r.residence && r.residence.fails || []).forEach(function(m){ YSF.fails.push(key + ': ' + m); });
    const empty = r.inst.rooms.filter(function(R){ const P = r.plans[R.id]; return !P || !P.placements.length; }).map(function(R){ return R.id; });
    YSF.houses.push({ key: key, rooms: s.rooms, pieces: s.pieces, empty: empty, x: F.x, z: F.z,
      kinds: item.bodies.map(function(b){ return b.program[0][0]; }) });
    return fi;
  };
  /* the batch becomes meshes when the engine's buckets do (75-ys-emit.js calls emitBuckets() once, with no options) */
  const emit0 = emitBuckets;
  emitBuckets = function(opt){
    if(!opt && YSF.batch && !YSF.group){
      const g = YSF.batch.flush(scene); YSF.group = g;
      g.traverse(function(m){ if(!m.isMesh) return; KFURN.linearColours(m.geometry);
        if(m.material && !m.material.isMeshBasicMaterial && typeof nlMaterial === 'function') nlMaterial(m.material, 'kf-' + (m.material.userData.family || 'furn')); });
      window._furniture = { placed: YSF.placed.length, interiors: YSF.houses.length,
        rooms: YSF.houses.reduce(function(a, h){ return a + h.rooms; }, 0), pieces: YSF.houses.reduce(function(a, h){ return a + h.pieces; }, 0),
        empty: YSF.houses.reduce(function(a, h){ return a + h.empty.length; }, 0),
        missing: YSF.missing, residenceFails: YSF.fails.length, meshes: g.children.length, tris: Math.round(YSF.batch.tris || 0) };
    }
    return emit0(opt);
  };
  if(YSF.useInteriors && typeof LOCF === 'undefined') window.LOCF = YSF;
})();
