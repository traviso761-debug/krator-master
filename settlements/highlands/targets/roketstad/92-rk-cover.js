// ================================================================= ROKETSTAD — the grass inside the town (core/groundcover: KGCOVER.fromTags)
// HANDOFF-REBUILD.md B1: the sward in the town's yards and open ground, never on its streets, squares, footprints or the
// port table. What stands where is the town's core/tags registry (KTAGS.page, filled by 91h-hl-tags.js once the world is
// built); its records are inspector discs, so the exact boxes the placement kept (OCC.list, 88: the buildings, plots,
// gardens and fields) stand in for them where a record's centre lies inside one. The paving is data too: ROADS (85),
// the house fronts' footpaths (RK_PATHS, 90b), the squares (court). The wall's 24 m band is a footprint. The port table
// and its pads are bare: no new grass on the ruined paving where the town stands on it, and outside the town the
// forest's thin understorey keeps creeping into the ruins as 86-bio-45-init.js lets it (the cover says none there).
// Inside the wall the town's own ground is open ground; outside it none, so the forest's mask and its grass stay as
// they were. The sward is started on the cover here, after the forest's bake (90b).
(function rkCover(){if(typeof KGCOVER==='undefined'||!KGCOVER.fromTags||!KTAGS.page)return;
 const t0=performance.now();
 try{
  const court=Object.values(SQUARES).map(S=>({x:S.x,z:S.z,r:S.r}));
  const bare=PORTX.pads.map(o=>({x:o.x,z:o.z,r:PAD_R})).concat([{x:PC.x,z:PC.z,r:PC.top+6}]);
  const o={records:KTAGS.page,within:townPoly(-12),base:'open',cell:1,ways:ROADS.concat(RK_PATHS),exact:OCC.list,
   extra:{court,bare,foot:[{pts:townPoly(0),w:24}]}};
  const C=KGCOVER.fromTags(o),S=KGCOVER.stats(C),g=S.area.open+S.area.yard+S.area.lawn+S.area.verge+S.area.orchard;
  const stats={cell:C.cell,nx:C.nx,nz:C.nz,claims:C.claims,grassHa:+(g/1e4).toFixed(1),area:S.area,ms:Math.round(performance.now()-t0)};
  window.RK_COVER={C,exact:KGCOVER.tagsExact(o),stats,BIO,grass:!!KGCOVER.sward(C,{BIO,camera})};
 }catch(e){reportErr('grass cover: '+(e.stack||e));}})();
