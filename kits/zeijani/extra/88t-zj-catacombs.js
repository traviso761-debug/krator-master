/* ================================================================= ZEIJANI: procedural catacombs, drawer & defs (88t)
   [draw]. zjCataDraw(C) builds any ZJCATA record (88s) across all 4 Zeijani funerary topologies:
     1. 'cross_loculi'      (minor: arched/stepped portal, patSkel frieze, vaulted chapel, 2-3 bone-lined loculi wings)
     2. 'herringbone_crypt' (hall: axial funerary gallery, 2-3 paired loculi bone-bays, ancestral domed rotunda)
     3. 'guanche_lava_tube' (hall, basalt: Raufarholshellir lava tube, flow ledges, Guanche mummy shelves, crimson apse)
     4. 'tiered_hypogeum'   (hypogeum: monumental stepped facade, copper lamp pillars, 2-level pillared & clan vaults)
   Registers zj_mod_catacomb_minor (5821), zj_mod_catacomb_hall (5822), and zj_mod_catacomb_hypogeum (5823). */

function zjCataLoculiWall(lw,rock){
 const dx=lw.x1-lw.x0,dz=lw.z1-lw.z0,L=Math.hypot(dx,dz);
 if(L<.15)return;
 const mx=(lw.x0+lw.x1)*.5,mz=(lw.z0+lw.z1)*.5,ry=Math.atan2(dx,dz);
 const shelfMk=rock==='basalt'?'basaltPol':'tuffHewn';
 const shelfCol=rock==='basalt'?P('basaltDark'):P('tuffDark');
 /* Main bone-sheet panel (MAT.ossuary) + horizontal stone loculi shelf dividers */
 W(mx,lw.y,mz,ry,()=>{
  box('ossuary',0,.22,0,.06,lw.h,L,WHITE);
  const tiers=lw.tiers==null?3:lw.tiers;
  for(let k=0;k<=tiers;k++){
   const sy=.20+k*(lw.h/tiers);
   box(shelfMk,0,sy,0,.11,.05,L+.04,shelfCol);
  }
 });
}

function zjCataMummyShelf(ms,rock){
 const stoneMk=rock==='basalt'?'basaltPol':'tuffHewn';
 const stoneCol=rock==='basalt'?P('oxideRed'):P('tuffDark');
 W(ms.x,ms.y,ms.z,ms.ry||0,()=>{
  /* Carved stone shelf / Guanche basalt bench + reed mat + rope-bound hide mummy bundle */
  const sh=ms.ledge?.12:.42;
  box(stoneMk,0,0,0,ms.w,sh,ms.d,stoneCol);
  box('plank',0,sh,0,ms.w-.10,.03,ms.d-.08,P('thatch'));
  ellip('hide',0,sh+.16,0,ms.w*.42,.14,ms.d*.36,P('hide'),0,12);
  sph('hide',-ms.w*.32,sh+.17,0,.11,P('felt'),1,10);
  for(let k=-2;k<=2;k++){
   box('plain',k*(ms.w*.14),sh+.03,0,.03,.27,ms.d*.74,P('bone'));
  }
 });
}

function zjCataAltar(al){
 const mk=al.oxide?'basaltPol':'tuffPol';
 const col=al.oxide?P('oxideRed'):P('white');
 const acc=al.oxide?P('alecap'):P('cinnabar');
 W(al.x,al.y,al.z,al.ry||0,()=>{
  /* Sunken/stepped mortuary altar with smouldering resin bowl */
  box(mk,0,0,0,al.w+.24,.10,al.d+.24,P('basaltDark'));
  box(mk,0,.10,0,al.w,.26,al.d,col);
  box(mk,0,.36,-.05,al.w-.30,.22,al.d-.16,col);
  box('plain',0,.34,al.d*.5+.005,al.w-.06,.05,.02,acc);
  cyl('copper',0,.58,-.05,.16,.10,P('copper'),12);
  sph('glow',0,.68,-.05,.09,P('ember'),.4,10);
  cone('glow',0,.70,-.05,.04,.16,P('flame'),6);
  haloAt(al.x,al.y+.85,al.z,al.oxide?0xd04a2a:0xff9a44,false);
 });
}

function zjCataFacade(C){
 const P0=C.portal;
 const isBas=C.rock==='basalt';
 const trimMk=isBas?'basaltPol':(C.tier==='minor'?'tuffHewn':'tuffPol');
 const trimCol=isBas?P('oxideRed'):P('white');
 const baseCol=isBas?P('basaltDark'):P('white');
 const pig=P(P0.pigment||'cinnabar');

 if(C.tier==='minor'){
  if(P0.style==='stepped'){
   for(const s of[-1,1])box(trimMk,s*(P0.w*.5+.14),0,.06,.28,P0.h,.28,baseCol);
   zfStepLintel('tuffPol',0,P0.h,.08,P0.w+.4,baseCol,{n:3,h:.24,d:.32});
  }else{
   zfArch(trimMk,0,0,.02,P0.w,P0.h,.42,baseCol,{key:true,keyMk:'basaltPol',keyCol:P('basaltDark')});
  }
  box(trimMk,0,0,.28,P0.w+.6,.12,.50,baseCol);
  box('tuffPol',0,3.25,.08,4.2,.80,.24,baseCol);
  zfBand('patSkel',0,3.30,.21,4.0,.70,0,WHITE);
  box('plain',0,4.12,.02,5.6,.08,.03,pig);
  return;
 }

 if(C.tier==='hall'){
  if(C.topology==='guanche_lava_tube'){
   /* Raufarholshellir basalt & polished red-oxide funerary portal */
   for(const s of[-1,1]){
    box('basaltPol',s*(P0.w*.5+.16),0,.08,.32,P0.h,.36,P('basaltDark'));
    zfColumn('basaltPol',s*2.45,0,.24,.24,4.2,trimCol,{square:true});
   }
   box('basaltPol',0,0,.30,P0.w+.8,.12,.54,P('basaltDark'));
   zfStepLintel('basaltPol',0,P0.h,.10,P0.w+.5,trimCol,{n:3,h:.26,d:.38});
   box('basaltPol',0,3.68,.10,5.2,.86,.28,P('basaltDark'));
   zfBand('patSkel',0,3.73,.25,4.9,.76,0,WHITE);
   box('plain',0,4.60,.04,6.4,.10,.03,P('alecap'));
   box('plain',0,4.74,.04,6.4,.06,.03,P('oxideRed'));
  }else{
   zfArch('tuffPol',0,0,.02,P0.w,P0.h,.44,baseCol,{key:true,keyMk:'basaltPol',keyCol:P('basaltDark')});
   box('tuffPol',0,0,.29,P0.w+.7,.12,.52,baseCol);
   for(const s of[-1,1])zfColumn('tuffPol',s*2.6,0,.26,.24,4.4,baseCol);
   box('tuffPol',0,3.35,.10,5.4,.84,.26,baseCol);
   zfBand('patSkel',0,3.40,.24,5.1,.74,0,WHITE);
   zfStepLintel('tuffPol',0,4.42,.12,4.2,baseCol,{n:2,h:.26,d:.36});
   box('plain',0,5.02,.02,6.8,.08,.03,pig);
  }
  return;
 }

 /* hypogeum: monumental stepped necropolis facade + copper funerary lamp pillars */
 for(const s of[-1,1])box(trimMk,s*(P0.w*.5+.16),0,.10,.32,P0.h,.40,trimCol);
 box(trimMk,0,0,.32,P0.w+.9,.14,.58,trimCol);
 zfStepLintel(trimMk,0,P0.h,.12,P0.w+.6,trimCol,{n:3,h:.28,d:.42});

 for(const x of[-5.4,-2.5,2.5,5.4]){
  zfColumn(trimMk,x,0,.32,.34,5.6,trimCol,{square:isBas});
 }
 box(trimMk,0,4.15,.10,4.4,.78,.28,baseCol);
 zfBand('patGlazed',0,4.20,.25,4.1,.68,0,WHITE);

 box(trimMk,0,5.60,.24,12.4,.38,.72,trimCol);
 box(trimMk,0,5.98,.16,11.8,.90,.50,baseCol);
 zfBand('patSkel',0,6.02,.42,11.4,.82,0,WHITE);
 box(trimMk,0,6.88,.26,13.0,.28,.82,trimCol);
 box('plain',0,6.85,.68,13.0,.06,.02,pig);
 zfStepLintel(trimMk,0,7.16,.16,6.8,trimCol,{n:3,h:.34,d:.48});
 cone('copper',0,8.18,.16,.22,.72,P('copper'),10);

 /* Flanking copper-crowned funerary lamp stambhas */
 for(const sx of[-1,1]){
  const px=sx*4.0,pz=1.05;
  zfColumn(trimMk,px,0,pz,.24,2.85,trimCol);
  cyl('copper',px,2.85,pz,.22,.16,P('copper'),10);
  sph('glow',px,3.12,pz,.14,P('flame'),1,10);
  haloAt(px,3.18,pz,0xffb04a,true);
  FURNISH('zeijani_glow_basin',sx*2.65,0,.85,0,{setting:'outdoor'});
 }
}

function zjCataDraw(C){
 cvFromItem(C.interior,{finish:C.finish,rock:C.rock});
 zfFixtures(C.interior);
 zjCataFacade(C);

 /* Tiered bone-sheet loculi walls */
 for(let i=0;i<C.loculiWalls.length;i++){
  zjCataLoculiWall(C.loculiWalls[i],C.rock);
 }
 /* Guanche mummy-bundle shelves */
 for(let i=0;i<C.mummyShelves.length;i++){
  zjCataMummyShelf(C.mummyShelves[i],C.rock);
 }
 /* Sunken mortuary altars */
 for(let i=0;i<C.altars.length;i++){
  zjCataAltar(C.altars[i]);
 }
 /* Underground patSkel skeleton friezes */
 for(let i=0;i<C.friezes.length;i++){
  const fz=C.friezes[i];
  W(fz.x,0,fz.z,fz.ry||0,()=>{
   box('plaster',0,fz.y-.05,-.06,fz.w+.18,fz.h+.10,.10,P('plaster'));
   zfBand(fz.mk,0,fz.y,0,fz.w,fz.h,0,WHITE);
  });
 }
 /* Portal & chamber funerary lamps */
 for(let i=0;i<C.lamps.length;i++){
  const L=C.lamps[i];
  if(L.outdoor){
   zfNiche(L.x,L.y,.02,.34,.44);
   FURNISH('zeijani_funerary_lamp',L.x,L.y,L.z,0,{setting:'outdoor'});
  }else{
   FURNISH('zeijani_funerary_lamp',L.x,L.y,L.z,0,{setting:'indoor'});
  }
 }

 door(0,0,0,0,C.portal.w);
}

function zjCataRunDef(key,seedNum,tier,o){
 const opt=o||{};
 const v=opt.v|0;
 const tIdx=tier==='minor'?1:(tier==='hall'?2:3);
 const cSeed=opt.seed!=null?opt.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seedNum,tIdx,v):KRAND.hash(seedNum,tIdx,v));
 const id=opt.id!=null?opt.id:(key+'#'+v);
 const C=opt.catacomb||ZJCATA.catacomb({
  tier:opt.tier||tier,
  topology:opt.topology,
  rock:opt.rock,
  wings:opt.wings,
  pairs:opt.pairs,
  seed:cSeed,
  id
 });
 if(typeof CURREC!=='undefined'&&CURREC){
  CURREC.ix=C.interior;
  CURREC.zjcata=C;
  CURREC.tags.rock=C.rock;
  CURREC.tags.finish=C.finish;
 }
 zjCataDraw(C);
 return C;
}

if(typeof defBuilding==='function'){
 defBuilding({key:'zj_mod_catacomb_minor',name:'Modular minor loculi catacomb',seed:5821,originFront:true,
  tags:{types:['funerary','religious'],wealth:'poor',style:'carved',rock:'tuff',finish:'hewn'},w:35,d:28,h:12.5,budget:118000,
  note:'procedural cross-loculi catacomb: funerary portal with skeleton frieze, descending stair, domed chapel, 2 to 3 bone-lined loculi corridors and Keeper cell',
  build(o){zjCataRunDef('zj_mod_catacomb_minor',5821,'minor',o);}});

 defBuilding({key:'zj_mod_catacomb_hall',name:'Modular hall and lava-tube catacomb',seed:5822,originFront:true,
  tags:{types:['funerary','religious'],wealth:'middle',style:'carved',rock:'tuff',finish:'plaster'},w:34,d:39,h:13.5,budget:120000,
  note:'procedural herringbone crypt or Raufarholshellir basalt Guanche lava-tube catacomb with mummy shelves, paired bone-bays and crimson apse',
  build(o){zjCataRunDef('zj_mod_catacomb_hall',5822,'hall',o);}});

 defBuilding({key:'zj_mod_catacomb_hypogeum',name:'Modular two-level hypogeum',seed:5823,originFront:true,
  tags:{types:['funerary','religious'],wealth:'rich',style:'carved',rock:'tuff',finish:'polished'},w:38,d:37,h:18.5,budget:135000,
  note:'procedural monumental two-level underground necropolis: stepped facade, copper lamp pillars, pillared upper chapel and deep clan ossuary vaults',
  build(o){zjCataRunDef('zj_mod_catacomb_hypogeum',5823,'hypogeum',o);}});
}

if(typeof module!=='undefined'){
 module.exports={zjCataDraw,zjCataRunDef};
}
