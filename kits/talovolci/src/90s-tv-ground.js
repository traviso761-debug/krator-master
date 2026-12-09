// ================================================================= TALOVOLCI HIGHLAND GROUND, ATMOSPHERE & FOOTPRINT AUDIT
SKY.dens=.96;
SKY.hour=qs.get('hour')?+qs.get('hour'):10.2;
scene.fog.density=.00074;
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

const tvSpaceAudit=(function(){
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
if(tvSpaceAudit.clashes>0){
 reportErr('KSPACE site footprint clash count '+tvSpaceAudit.clashes);
}

const tvPrevBuildWorld=buildWorld;
buildWorld=function(){
 TV_SPIRALS.length=0;
 const w=tvPrevBuildWorld();
 if(w&&!PLACE_DRY){
  const apB={},prevT=GTARGET;
  GTARGET=apB;
  resetCM();
  svNoWalk(()=>{
   for(let i=0;i<SITES.length;i++){
    const S=SITES[i],D=DEFS[S.key];
    if(!D)continue;
    const pw=D.w+2.6,pd=D.d+2.6;
    const iz=D.tags&&D.tags.style===TV_STYLES.izani;
    box('cobble',S.x,.003,S.z,pw,.015,pd,P('cobble'));
    box(iz?'mosaic':'paving',S.x,.007,S.z,D.w+1.0,.015,D.d+1.0,P(iz?'mosaic':'paving'));
    box('granite',S.x,.004,S.z-pd*.5+.10,pw,.028,.20,P('granite'));
   }
   for(let r=0;r<ROWS.length;r++){
    const R=ROWS[r],sz=R.z+R.d*.5+3.1,sw=R.w+4.0;
    box('cobble',0,.003,sz,sw,.016,3.2,P('cobble'));
    box('paving',0,.007,sz,sw-.4,.015,.36,P('paving'));
   }
  });
  GTARGET=prevT;
  flushBuckets(apB,w,true);
  if(window._build)window._build.tris=Math.round(GSTAT.tris);
 }
 return w;
};
