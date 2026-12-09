// ================================================================= LAKE SHIM LOWLAND GROUND, ATMOSPHERE & FOOTPRINT SPACE AUDIT
// [draw] (split: KDRAWN/KSPACE audit + sheet site aprons).
// Registers the flat Lake Shim lowland ground on KDRAWN, tunes warm humid SW shore haze,
// verifies non-overlapping site footprints via KSPACE, and lays mossy flagstone streets between rows.

SKY.dens=1.22;
SKY.hour=qs.get('hour')?+qs.get('hour'):9.6;
scene.fog.density=.00082;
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

const chSpaceAudit=(function(){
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
if(chSpaceAudit.clashes>0){
 reportErr('KSPACE site footprint clash count '+chSpaceAudit.clashes);
}

const chPrevBuildWorld=buildWorld;
buildWorld=function(){
 const w=chPrevBuildWorld();
 if(w&&!PLACE_DRY){
  const apB={},prevT=GTARGET;
  GTARGET=apB;
  resetCM();
  svNoWalk(()=>{
   for(let i=0;i<SITES.length;i++){
    const S=SITES[i],D=DEFS[S.key];
    if(!D)continue;
    const pw=D.w+2.4,pd=D.d+2.4;
    box('cobble',S.x,.003,S.z,pw,.012,pd,P('cobble'));
    box('paving',S.x,.006,S.z,D.w+.8,.012,D.d+.8,P('paving'));
   }
   for(let r=0;r<ROWS.length;r++){
    const R=ROWS[r],sz=R.z+R.d*.5+3.2,sw=R.w+4.0;
    box('cobble',0,.003,sz,sw,.014,3.2,P('cobble'));
    box('travertine',0,.007,sz,sw-.6,.013,.38,P('travertine'));
    box('moss',0,.005,sz+1.52,sw,.024,.24,P('mossDark'));
   }
  });
  GTARGET=prevT;
  flushBuckets(apB,w,true);
  if(window._build)window._build.tris=Math.round(GSTAT.tris);
 }
 return w;
};
