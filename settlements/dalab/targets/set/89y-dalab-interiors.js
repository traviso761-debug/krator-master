/* ================================================================= DALAB SET: hollow walls & furnished interiors (ON by default; ?interiors=0 disables)
   [web]. Plans and furnishes EVERY Dalab building (both modular dalab_mod_* houses from G.userData.xmod.interior AND
   all fixed Dalab & guest landmarks from kits/interiors/sets/{dalab,highlands}.js) through core/furnish (KFURN),
   hollowing rectangular blocks (vB + battered dEarthBat/dEarthBatE/vpBanco7 via VAUTO) and circular drums (88o),
   with operable IZDOOR leaves ([E] nearby) and storey cutaway units (DAF_UNITS, key X) on core/host. */
const DAF_UNITS=[];
if(typeof KratorFurniture!=='undefined'&&typeof KratorInteriors!=='undefined'&&typeof KFURN!=='undefined'){
 KratorFurniture.setDetail(.5);
 const DAF=KFURN.create(Object.assign(KFURN.flags(true),{
  catalog:KFURN.catalogOf(KratorFurniture),interiors:KratorInteriors,walk:KWALK,
  tags:(KTAGS.page=KTAGS.page||KTAGS.create({build:'dalab-set'})),
  seed:(o,ctx,R)=>R.placed.length+1,
  draw:(rec,ctx)=>{KFURN.drawRec(DAF,rec,ctx.wealth,{detail:1,after:.5});}
 }));
 KFURN.useBatch(DAF,KratorFurniture,KratorInteriors,{indexed:true});
 VERN.interiors=DAF.interiors;

 /* Battered rammed-earth & banco blocks (dEarthBat, dEarthBatE, vpBanco7) hollow via 69e6 vaBattered */
 if(typeof vaBattered==='function'){
  const _kputBat0=kput,_batEul=new THREE.Euler();
  const BAT_FLAT={dEarthBat:['dEarth',.86],dEarthBatE:['dEarthE',.86],vpBanco7:['vpBancoB',.93]};
  kput=function(item,pos,q,sc,col){
   const bf=BAT_FLAT[item],C=VERN.cur;
   if(bf&&C&&C.hollow&&C.ixItem&&!VAUTO.busy&&Array.isArray(sc)){
    const ry=q?_batEul.setFromQuaternion(q,'YXZ').y:0;
    if(vaBattered(bf[0],pos[0],pos[1],pos[2],sc[0],sc[1],sc[2],ry,col,bf[1]))return;
   }
   return _kputBat0.apply(this,arguments);
  };
 }

 /* the as-built N2 storey-y check (2026-12-08, as-built session B): 69e6 floors the lowest hollow block of each planned shell at
    the higher of the block's foot and the plan's floor, so a block standing more than 0.35 m over the plan's storey draws the floor
    over the rooms' records and every piece placed at the record is sunk in it (the palace mound's terraces read 1.0-1.46 m).
    Published as KBUILDCHECK['storey-y'].dalab ({checked, bad, first}) for the verify harness */
 if(typeof vnHollowFlush==='function'){
  const KC=(globalThis.KBUILDCHECK=globalThis.KBUILDCHECK||{}),SY=(KC['storey-y']=KC['storey-y']||{}),M=SY.dalab=SY.dalab||{checked:0,bad:0,first:[]};
  const fl0=vnHollowFlush;vnHollowFlush=function(C){
   try{const low=new Map();for(const B of C.hollow||[])if(B.shell&&B.shell.floor!==false&&(!low.has(B.shell)||B.y<low.get(B.shell).y))low.set(B.shell,B);
    for(const [S,B] of low){M.checked++;const d=B.y-S.y;if(d<=.35)continue;M.bad++;
     if(M.first.length<8){const w=loc(C.x,C.z,B.x,B.z,C.ry||0);M.first.push({id:((C.D&&C.D.key)||'?')+' '+S.id,at:[+w[0].toFixed(2),+w[1].toFixed(2)],why:'floor drawn at the block foot '+d.toFixed(2)+' m over the plan\'s storey (y '+S.y+')'});}}}
   catch(e){reportErr('storey-y dalab: '+((e&&e.message)||e));}
   return fl0.apply(this,arguments);};
 }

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
  /* dalab_embassy_republic places hl_rep_house_rich_a via hnSub; let the child villa hollow & furnish in its own frame */
  const delegateChild=key==='dalab_embassy_republic';
  let G;
  if(top&&DAF.interiors&&delegateChild){
   const I=VERN.interiors;VERN.interiors=false;
   try{G=place0.call(VERN,sc,key,x,z,ry,o);}finally{VERN.interiors=I;}
   return G;
  }
  const allowSub=VERN.cur&&VERN.cur.D&&VERN.cur.D.key==='dalab_embassy_republic'&&key==='hl_rep_house_rich_a';
  if(allowSub&&DAF.interiors){
   const I=VERN.interiors;VERN.interiors=true;
   try{G=place0.call(VERN,sc,key,x,z,ry,o);}finally{VERN.interiors=I;}
  }else{
   G=place0.call(VERN,sc,key,x,z,ry,o);
  }
  if((top||allowSub)&&G&&DAF.interiors&&(!o||((o.scale==null?1:o.scale))===1)){
   const isMod=/^dalab_mod_/.test(key);
   const it=isMod?(G.userData&&G.userData.xmod&&G.userData.xmod.interior):(typeof vnIxItem==='function'?vnIxItem(key,(o&&o.v)|0):KratorInteriors.sets.find(key));
   if(it&&!it.skip){
    const pre='da.'+DAF.buildings.length+'.',y0=(o&&o.y!=null)?o.y:0;
    const job=(typeof VHOLLOW!=='undefined'&&VHOLLOW.jobs)?VHOLLOW.jobs.find(j=>j.key===key&&Math.hypot(j.x-x,j.z-z)<.5):null;
    try{
     const opt={baseY:y0,prefix:pre,seed:dafPlanSeed(it,pre)};
     if(job&&job.ops&&job.ops.length)opt.windows=job.ops;
     const r=DAF.interior(it,x,z,ry||0,DAF.adapter,opt).summary;
     G.userData.interior={rooms:r.rooms,pieces:r.pieces,residence:r.residence};
     /* cutaway levels for X key */
     const ys=[];
     for(const b of(it.bodies||[])){let yy=b.y==null?0:b.y;const L=Array.isArray(b.levels)?b.levels:[{h:3}];for(const l of L){const lh=l.h==null?2.8:l.h;ys.push([yy,lh]);yy+=lh;}}
     for(const rm of(it.rooms||[]))ys.push([rm.y==null?0:rm.y,rm.h==null?2.7:rm.h]);
     ys.sort((a,b)=>a[0]-b[0]);
     const lv=[];
     for(const [yy,hh] of ys)if(!lv.length||yy-lv[lv.length-1].y0>1)lv.push({y:y0+yy,y0:yy,h:hh,name:lv.length?'storey '+(lv.length+1):'ground'});
     const D=VERN.defs[key];
     DAF_UNITS.push({id:'ix.'+DAF_UNITS.length,name:(G.userData&&G.userData.xmod&&G.userData.xmod.id)||(D&&D.name)||key,x,z,ry:ry||0,w:(D&&D.w!=null)?D.w:20,d:(D&&D.d!=null)?D.d:20,levels:lv});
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
   window._interiors={on:true,buildings:DAF.buildings.length,pieces:S.interiorPieces,hollow:typeof VHOLLOW!=='undefined'?VHOLLOW.bodies:0,walls:typeof VHOLLOW!=='undefined'?VHOLLOW.walls:0,auto:typeof VAUTO!=='undefined'?VAUTO.matched:0};
  }
  const out=bake0.apply(this,arguments);
  if(typeof IZDOOR!=='undefined'){
   IZDOOR.finish(typeof KWALK!=='undefined'?KWALK:null);
   if(typeof KDOOR!=='undefined'&&typeof KWALK!=='undefined')KDOOR.clearDoorways(KWALK);
  }
  return out;
 };
 if(typeof IZDOOR!=='undefined'&&typeof BIO_TICKS!=='undefined'){
  BIO_TICKS.push(dt=>IZDOOR.tick(dt));
  addEventListener('keydown',e=>{
   if(e.target&&e.target.tagName==='TEXTAREA')return;
   if(e.key==='e'||e.key==='E'){
    const p=camera.position,d=IZDOOR.nearest(p.x,p.y,p.z,4.5);
    if(d)IZDOOR.toggle(d.id);
   }
  });
 }
}
