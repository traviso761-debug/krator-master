// ================================================================= YUSAR ENCLAVE GROUND, ATMOSPHERE & FOOTPRINT SPACE AUDIT
// [draw] (split: KDRAWN/KSPACE audit + Dark-Shibuya wet ferroconcrete & copper-conduit streets).
// Registers flat enclave ground on KDRAWN, tunes high-pressure Carcosa/Henge rim-basin atmosphere (1.52 atm),
// verifies non-overlapping site footprints via KSPACE, and lays ferroconcrete slabs with copper grounding trenches between rows.

SKY.dens=1.24;
SKY.hour=qs.get('hour')?+qs.get('hour'):15.4;
scene.fog.density=.00085;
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

const ysuSpaceAudit=(function(){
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
if(ysuSpaceAudit.clashes>0){
 reportErr('KSPACE site footprint clash count '+ysuSpaceAudit.clashes);
}

const ysuPrevBuildWorld=buildWorld;
buildWorld=function(){
 const w=ysuPrevBuildWorld();
 if(w&&!PLACE_DRY){
  const apB={},prevT=GTARGET;
  GTARGET=apB;
  resetCM();
  svNoWalk(()=>{
   for(let i=0;i<SITES.length;i++){
    const S=SITES[i],D=DEFS[S.key];
    if(!D)continue;
    box('slag',S.x,.003,S.z,D.w+2.2,.012,D.d+2.2,P('slagPlinth'));
    box('bunker',S.x,.006,S.z,D.w+.65,.012,D.d+.65,P('enclaveCurb'));
   }
   for(let r=0;r<ROWS.length;r++){
    const R=ROWS[r],sz=R.z+R.d*.5+3.2,sw=R.w+4.2;
    box('bunker',0,.004,sz,sw,.014,3.6,P('bunkerConcrete'));
    box('pave',0,.010,sz,sw-.6,.018,2.4,P('shibuyaSlab'));
    /* Twin recessed copper Faraday busbar & acid-drainage channels flanking every street */
    box('copper',0,.013,sz+1.24,sw-.6,.022,.14,P('faradayCopper'));
    box('copper',0,.013,sz-1.24,sw-.6,.022,.14,P('faradayCopper'));
   }
  });
  GTARGET=prevT;
  flushBuckets(apB,w,true);
  if(window._build)window._build.tris=Math.round(GSTAT.tris);
 }
 return w;
};
