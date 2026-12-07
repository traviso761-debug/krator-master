// ================================================================= VRIVOLCI GREENSTEP TERRACE GROUND, ATMOSPHERE & AUDIT
SKY.dens=.92;
SKY.hour=qs.get('hour')?+qs.get('hour'):10.0;
scene.fog.density=.00072;
skyApply();

if(typeof groundMat!=='undefined'&&!groundMat.map&&typeof KMAT!=='undefined'&&KMAT.mode==='lib'){
 const Lg=KMAT.packed(KIT.pack,'earth');
 if(Lg){
  const Tg=KMAT.textures(Lg,{aniso:TEXANISO});
  for(const t of [Tg.map,Tg.normalMap,Tg.roughnessMap])if(t)t.repeat.set(GROUND_SIZE/Lg.scale[0],GROUND_SIZE/Lg.scale[1]);
  groundMat.map=Tg.map;groundMat.normalMap=Tg.normalMap;groundMat.roughnessMap=Tg.roughnessMap;
  matHook(groundMat,'lib'+KMAT.libKey(Lg),sh=>KMAT.libHooks(sh,Lg));
  groundMat.needsUpdate=true;
 }
}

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

const vrSpaceAudit=(function(){
 if(typeof KSPACE==='undefined')return {placed:0,clashes:0};
 const sp=KSPACE.create({cell:24});
 let placed=0,clashes=0;
 for(let i=0;i<SITES.length;i++){
  const s=SITES[i],d=DEFS[s.key];
  if(!d)continue;
  const rad=Math.min(d.w,d.d)*.45;
  if(sp.query(s.x,s.z,rad).length>0)clashes++;
  else{sp.insert(s,s.x,s.z,rad);placed++;}
 }
 return {placed,clashes};
})();
if(vrSpaceAudit.clashes>0){
 reportErr('KSPACE site footprint clash count '+vrSpaceAudit.clashes);
}

const vrPrevBuildWorld=buildWorld;
buildWorld=function(){
 VR_SPIRALS.length=0;
 const w=vrPrevBuildWorld();
 if(w&&!PLACE_DRY){
  const apB={},prevT=GTARGET;
  GTARGET=apB;
  resetCM();
  svNoWalk(()=>{
   for(let i=0;i<SITES.length;i++){
    const S=SITES[i],D=DEFS[S.key];
    if(!D)continue;
    const pw=D.w+2.8,pd=D.d+2.8;
    box('cobble',S.x,.003,S.z,pw,.015,pd,P('cobble'));
    box('paving',S.x,.007,S.z,D.w+1.1,.015,D.d+1.1,P('paving'));
    box('basalt',S.x,.004,S.z-pd*.5+.10,pw,.030,.22,P('basaltDark'));
   }
   for(let r=0;r<ROWS.length;r++){
    const R=ROWS[r],sz=R.z+R.d*.5+3.2,sw=R.w+4.0;
    box('cobble',0,.003,sz,sw,.016,3.4,P('cobble'));
    box('travertine',0,.007,sz,sw-.4,.015,.38,P('travShade'));
    box('basalt',0,.004,sz+1.62,sw,.032,.22,P('basaltDark'));
   }
  });
  GTARGET=prevT;
  flushBuckets(apB,w,true);
  if(window._build)window._build.tris=Math.round(GSTAT.tris);
 }
 return w;
};
