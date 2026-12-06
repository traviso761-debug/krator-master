/* ================================================================= DALAB SET: hollow walls & furnished interiors (?interiors=1)
   [web]. Plans and furnishes every modular Dalab house (dalab_mod_poor, dalab_mod_middle, dalab_mod_rich) from its own
   DMOD.interior record (G.userData.xmod.interior) through core/furnish (KFURN) and the Dalab catalog bundle, with
   prefix-cancelling stair seeds (dafPlanSeed) so hollow walls and furnished rooms plan the exact same house, plus
   storey cutaway units (DAF_UNITS, key X) on core/host. */
const DAF_UNITS=[];
if(typeof KratorFurniture!=='undefined'&&typeof KratorInteriors!=='undefined'&&typeof KFURN!=='undefined'){
 KratorFurniture.setDetail(.5);
 const DAF=KFURN.create(Object.assign(KFURN.flags(false),{
  catalog:KFURN.catalogOf(KratorFurniture),interiors:KratorInteriors,walk:KWALK,
  tags:(KTAGS.page=KTAGS.page||KTAGS.create({build:'dalab-set'})),
  seed:(o,ctx,R)=>R.placed.length+1,
  draw:(rec,ctx)=>{KFURN.drawRec(DAF,rec,ctx.wealth,{detail:1,after:.5});}
 }));
 KFURN.useBatch(DAF,KratorFurniture,KratorInteriors,{indexed:true});
 VERN.interiors=DAF.interiors;

 const dafPlanSeed=(it,pre)=>{
  const B=it&&it.bodies;if(!B)return 0;let id=null;
  for(let i=0;i<B.length;i++){
   const L=B[i].levels;if(!(typeof L==='number'?L>1:L&&L.length>1))continue;
   if(id!=null)return 0;id=B[i].id||('b'+i);
  }
  if(id==null)return 0;const h=KratorInteriors.hash;
  return(h(pre+it.key+'.'+id)^h('local.'+it.key+'.'+id))>>>0;
 };

 const place0=VERN.place;
 VERN.place=function(sc,key,x,z,ry,o){
  const top=!VERN.cur;
  /* only modular houses use dnDrumBody/vnBody hollow walls so far; build fixed Dalab landmarks solid */
  const isMod=/^dalab_mod_/.test(key);
  let G;
  if(top&&DAF.interiors&&!isMod){
   const I=VERN.interiors;VERN.interiors=false;
   try{G=place0.call(VERN,sc,key,x,z,ry,o);}finally{VERN.interiors=I;}
  }else{
   G=place0.call(VERN,sc,key,x,z,ry,o);
  }
  if(top&&G&&DAF.interiors&&isMod&&(!o||((o.scale==null?1:o.scale))===1)){
   const it=G.userData&&G.userData.xmod&&G.userData.xmod.interior;
   if(it&&!it.skip){
    const pre='da.'+DAF.buildings.length+'.',y0=(o&&o.y!=null)?o.y:0;
    try{
     const r=DAF.interior(it,x,z,ry||0,DAF.adapter,{baseY:y0,prefix:pre,seed:dafPlanSeed(it,pre)}).summary;
     G.userData.interior={rooms:r.rooms,pieces:r.pieces,residence:r.residence};
     /* cutaway levels for X key */
     const ys=[];
     for(const b of(it.bodies||[])){let yy=b.y||0;for(const l of(b.levels||[])){ys.push([yy,l.h||2.8]);yy+=l.h||2.8;}}
     for(const rm of(it.rooms||[]))ys.push([rm.y||0,rm.h||2.7]);
     ys.sort((a,b)=>a[0]-b[0]);
     const lv=[];
     for(const [yy,hh] of ys)if(!lv.length||yy-lv[lv.length-1].y0>1)lv.push({y:y0+yy,y0:yy,h:hh,name:lv.length?'storey '+(lv.length+1):'ground'});
     const D=VERN.defs[key];
     DAF_UNITS.push({id:'ix.'+DAF_UNITS.length,name:G.userData.xmod.id,x,z,ry:ry||0,w:(D&&D.w)||16,d:(D&&D.d)||18,levels:lv});
    }catch(e){reportErr('interior '+key+': '+((e&&e.message)||e));}
   }
  }
  return G;
 };

 const bake0=kbake;
 kbake=function(sc){
  if(DAF.interiors&&DAF.batch){
   const g=DAF.batch.flush(sc);g.userData.probeSkip=false;
   g.children.forEach(m=>{
    const prev=m.material.onBeforeCompile;
    m.material.onBeforeCompile=prev&&prev!==KFURN.srgbHook?function(sh){prev.call(this,sh);KFURN.srgbHook(sh);}:KFURN.srgbHook;
   });
   const S=DAF.summary();
   window._interiors={on:true,buildings:DAF.buildings.length,pieces:S.interiorPieces,hollow:typeof VHOLLOW!=='undefined'?VHOLLOW.bodies:0,walls:typeof VHOLLOW!=='undefined'?VHOLLOW.walls:0};
  }
  return bake0.apply(this,arguments);
 };
}
