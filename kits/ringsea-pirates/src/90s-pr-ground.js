// ================================================================= RING SEA BEACH GROUND, ATMOSPHERE & FOOTPRINT SPACE AUDIT
// [draw] (split: KDRAWN/KSPACE audit + sandy beach & ship-plank boardwalk streets).
// Registers flat coastal beach ground on KDRAWN, tunes bright tropical Ring Sea sea-haze,
// verifies non-overlapping site footprints via KSPACE, and lays coral-curbed ship-plank boardwalks between rows.

if(typeof KTAGS!=='undefined'&&KTAGS.VOCAB&&KTAGS.VOCAB.cultureAlias&&!KTAGS.VOCAB.cultureAlias.pirates){
 KTAGS.VOCAB.cultureAlias.pirates={culture:'post-apoc',style:'pirates'};
}

SKY.dens=1.12;
SKY.hour=qs.get('hour')?+qs.get('hour'):10.2;
scene.fog.density=.00072;
skyApply();

if(typeof KDRAWN!=='undefined'){
 KDRAWN.clear();
 KDRAWN.add(KDRAWN.grid({
  x0:-GROUND_SIZE*.5,
  z0:-GROUND_SIZE*.5,
  dx:GROUND_SIZE,
  dz:GROUND_SIZE,
  nx:1,
  nz:1,
  h:[0,0,0,0]
 }));
}

const prSpaceAudit=(function(){
 if(typeof KSPACE==='undefined')return{placed:0,clashes:0};
 const sp=KSPACE.create({cell:24});
 let placed=0,clashes=0;
 for(let i=0;i<SITES.length;i++){
  const s=SITES[i],d=DEFS[s.key];
  if(!d)continue;
  const rad=Math.min(d.w,d.d)*.45;
  if(sp.query(s.x,s.z,rad).length>0)clashes++;
  else{sp.insert(s,s.x,s.z,rad);placed++;}
 }
 return{placed,clashes};
})();
if(prSpaceAudit.clashes>0){
 reportErr('KSPACE site footprint clash count '+prSpaceAudit.clashes);
}

const prPrevBuildWorld=buildWorld;
buildWorld=function(){
 const w=prPrevBuildWorld();
 if(w&&!PLACE_DRY){
  const apB={},prevT=GTARGET;
  GTARGET=apB;
  resetCM();
  svNoWalk(()=>{
   for(let i=0;i<SITES.length;i++){
    const S=SITES[i],D=DEFS[S.key];
    if(!D)continue;
    box('sand',S.x,.003,S.z,D.w+2.4,.012,D.d+2.4,P('beachSand'));
    box('coral',S.x,.006,S.z,D.w+.7,.012,D.d+.7,P('coralWeathered'));
   }
   for(let r=0;r<ROWS.length;r++){
    const R=ROWS[r],sz=R.z+R.d*.5+3.2,sw=R.w+4.0;
    box('coral',0,.004,sz,sw,.014,3.4,P('coralWeathered'));
    box('deck',0,.010,sz,sw-.6,.018,2.2,P('boardwalk'));
    box('tarred',0,.012,sz+1.16,sw-.6,.024,.18,P('tarTimber'));
    box('tarred',0,.012,sz-1.16,sw-.6,.024,.18,P('tarTimber'));
   }
  });
  GTARGET=prevT;
  flushBuckets(apB,w,true);
  if(window._build)window._build.tris=Math.round(GSTAT.tris);
 }
 return w;
};
