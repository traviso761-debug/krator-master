/* ================================================================= IZIZ VERNACULAR: modular houses, the record (88p)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), order-free per slot.
   Spec on core/modhouse/10-core-modhouse.js (KMODHOUSE.create):
     IZMOD.house({id, world, wealth, seed, detailMix}) -> {id, world, wealth, seed, lot, frame, style, slots, grafts, need, tris, interior}
     IZMOD.validate(H), IZMOD.edit(H, delta), IZMOD.signature(H), IZMOD.setFit(fn)
   Avoids || on numeric defaults so tools/check_port.py passes with 0 warnings. */
const IZMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const R=typeof KRAND!=='undefined'?KRAND:require('../../../core/rand/08-core-rand.js');
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['poor','middle','rich'],PM=['poor','middle'],MR=['middle','rich'];
 const PARTS={
  /* windows & upper facade bays */
  win_open:    {slot:'window',storeys:'any',minBay:1.3,proj:.22,wealth:ALL,tris:64,name:'unglazed timber window'},
  win_shut:    {slot:'window',storeys:'any',minBay:1.3,proj:.20,wealth:PM,tris:76,name:'boarded storm-shutter window'},
  win_shutter: {slot:'window',storeys:'any',minBay:1.6,proj:.34,wealth:MR,tris:112,name:'painted louvre-shuttered window'},
  win_strip:   {slot:'window',storeys:'any',minBay:1.4,proj:.28,wealth:MR,tris:132,name:'deco vertical shutter strip'},
  win_glass:   {slot:'window',storeys:'any',minBay:1.6,proj:.30,wealth:MR,tris:96,name:'clear-glazed casement'},
  win_lit:     {slot:'window',storeys:'any',minBay:1.7,proj:.34,wealth:['rich'],lit:true,tris:118,name:'electrically lit window'},
  gallery_bay: {slot:'window',storeys:'upper',minBay:2.1,proj:1.15,bay:true,wealth:MR,tris:340,name:'cantilevered timber gallery bay'},
  loft_hoist:  {slot:'window',storeys:'upper',minBay:2.0,proj:1.10,bay:true,wealth:['middle'],tris:260,name:'harbour pulley-gable hoist hatch'},
  blank:       {slot:'window',storeys:'any',minBay:0,proj:0,wealth:ALL,tris:0,name:'blank wall bay'},
  /* doors */
  door_board:  {slot:'door',minBay:1.4,proj:.75,wealth:PM,tris:110,name:'weathered board door'},
  door_framed: {slot:'door',minBay:1.7,proj:.90,wealth:MR,tris:150,name:'painted settler timber door'},
  door_shop:   {slot:'door',minBay:2.3,proj:1.10,wealth:['middle'],shop:true,tris:280,name:'shopfront counter & side door'},
  door_perron: {slot:'door',minBay:2.3,proj:1.60,wealth:['rich'],tris:360,name:'ashlar stone perron & portal'},
  /* roofs (locked in lockedSlots: F.roof) */
  roof_thatch_gable: {slot:'roof',wealth:['poor'],tris:420,name:'steep frond-thatch gable roof'},
  roof_corr_shed:    {slot:'roof',wealth:['poor'],tris:240,name:'stone-weighted corrugate shed roof'},
  roof_thatch_hip:   {slot:'roof',wealth:PM,tris:460,name:'double-course ragged thatch hip roof'},
  roof_corr_gable:   {slot:'roof',wealth:['middle'],tris:320,name:'salvaged-sheet gable roof'},
  roof_corr_hip:     {slot:'roof',wealth:['middle'],tris:300,name:'salvaged-sheet hip roof'},
  roof_shingle_hip:  {slot:'roof',wealth:MR,tris:380,name:'split-hardwood shingle hip roof'},
  roof_copper_hip:   {slot:'roof',wealth:['rich'],tris:440,name:'verdigris copper hip roof'},
  roof_copper_dome:  {slot:'roof',wealth:['rich'],tris:680,name:'ashlar drum & verdigris copper dome'},
  /* cornices */
  cornice_eave:       {slot:'cornice',wealth:PM,tris:60,name:'deep hyperjungle timber eave'},
  cornice_wood_step:  {slot:'cornice',wealth:MR,tris:165,name:'Mayan stepped timber cornice'},
  cornice_stone_step: {slot:'cornice',wealth:['rich'],tris:265,name:'Mayan 3-step ashlar cornice'},
  /* awnings & porches */
  awn_tarp:    {slot:'awn',proj:.95,wealth:['poor'],tris:56,name:'rolled woven tarp rain-blind'},
  awn_gourds:  {slot:'awn',proj:.85,wealth:PM,tris:76,name:'eave beam hung with drying gourds'},
  awn_striped: {slot:'awn',proj:1.25,wealth:MR,tris:96,name:'Iziz-orange & striped canvas awning'},
  awn_veranda: {slot:'awn',proj:1.85,wealth:PM,tris:265,name:'timber-post rain veranda'},
  awn_loggia:  {slot:'awn',proj:2.20,wealth:['rich'],tris:420,name:'colonnaded stone & hardwood loggia'},
  /* yard & compound dress */
  yard_butt:       {slot:'yard',wealth:ALL,tris:110,name:'coopered rain-butt & crate'},
  yard_rack:       {slot:'yard',wealth:PM,tris:120,name:'hyperjungle cloth drying rack'},
  yard_leanto:     {slot:'yard',wealth:['poor'],tris:155,name:'tarp lean-to & salvage barrels'},
  yard_craft:      {slot:'yard',wealth:['middle'],tris:240,name:'fenced craft yard with barrels & paving'},
  yard_planter:    {slot:'yard',wealth:MR,tris:180,name:'tropical fern planters & flagstone walk'},
  yard_lamp_court: {slot:'yard',wealth:['rich'],lit:true,tris:520,name:'walled ashlar court, iron gate & electric lamps'},
  /* facade emblems & turrets */
  emb_patch:   {slot:'emblem',wealth:['poor'],tris:64,name:'mismatched salvage sheet patchwork'},
  emb_sun_orb: {slot:'emblem',wealth:MR,tris:96,name:'carved Sun-and-Orb lintel medallion'},
  emb_banner:  {slot:'emblem',wealth:MR,tris:86,name:'Iziz-orange vertical facade banner'},
  emb_turret:  {slot:'emblem',wealth:['rich'],lit:true,tris:480,name:'corner stone turret with copper pyramid finial'}
 };

 const WEALTH={
  poor:{
   lot:[12,13],front:2.5,back:1.0,
   frame:[['stilt_box',4],['corr_shack',3],['panel_frame',3]],
   wall:[['board',4],['corrugate',3],['panel',3]],
   gwin:[['win_open',5],['win_shut',4]],uwin:[['win_open',1]],
   door:[['door_board',1]],feature:[['none',1]],
   roof:[['roof_thatch_gable',4],['roof_corr_shed',3],['roof_thatch_hip',3]],
   cornice:[['cornice_eave',1]],
   awn:[['awn_tarp',4],['awn_gourds',4],['awn_veranda',2]],
   yard:[['yard_butt',4],['yard_rack',3],['yard_leanto',3]],
   emblem:[['emb_patch',6],['none',3]],
   palette:[['driftwood',5],['salvage',5]]
  },
  middle:{
   lot:[16,17],front:3.2,back:1.1,
   frame:[['townhouse',3],['setback_duplex',2],['ell_yard',2],['veranda_shop',2],['dock_loft',2]],
   wall:[['sand_plaster',5],['adobe_plaster',4],['sawn_timber',2]],
   gwin:[['win_shutter',5],['win_open',3],['win_glass',2],['win_shut',1]],
   uwin:[['win_strip',4],['win_shutter',4],['win_glass',2]],
   door:[['door_framed',5],['door_board',2],['door_shop',3]],
   feature:[['none',3],['gallery_bay',4],['loft_hoist',2]],
   roof:[['roof_corr_gable',3],['roof_shingle_hip',4],['roof_corr_hip',2],['roof_thatch_hip',1]],
   cornice:[['cornice_wood_step',6],['cornice_eave',2]],
   awn:[['awn_striped',5],['awn_veranda',3],['awn_gourds',2]],
   yard:[['yard_planter',4],['yard_craft',3],['yard_butt',2],['yard_rack',2]],
   emblem:[['emb_sun_orb',5],['emb_banner',3],['none',2]],
   palette:[['iziz_orange',5],['sand_ochre',3],['harbour_teal',2]]
  },
  rich:{
   lot:[26,24],front:4.8,back:1.6,
   frame:[['battered_villa',5],['walled_manor',5]],
   wall:[['ashlar_hardwood',6],['ashlar_stone',4]],
   gwin:[['win_lit',6],['win_strip',3],['win_glass',2]],
   uwin:[['win_lit',5],['win_strip',3],['win_shutter',2]],
   door:[['door_perron',7],['door_framed',2]],
   feature:[['gallery_bay',6],['none',3]],
   roof:[['roof_copper_hip',5],['roof_copper_dome',3],['roof_shingle_hip',2]],
   cornice:[['cornice_stone_step',7],['cornice_wood_step',2]],
   awn:[['awn_loggia',5],['awn_striped',4]],
   yard:[['yard_lamp_court',6],['yard_planter',3]],
   emblem:[['emb_turret',5],['emb_sun_orb',3],['emb_banner',2]],
   palette:[['imperial_copper',5],['gilt_ashlar',4]]
  }
 };

 const CAP={poor:6500,middle:16000,rich:36000};
 const FRAME_TRIS={poor:520,middle:980,rich:1650};

 function frameOf(seed,wealth,kind){
  const M=WEALTH[wealth],lot={w:M.lot[0],d:M.lot[1]};
  let storeys=1,bays=2,bayW=2.9,W=5.8,D=5.8,h0=2.6,h1=0,plinth=.4,plinthKind='stone',overhang=.95;
  let cx=0,cz=0,upper=null,wing=null,court=null;

  if(wealth==='poor'){
   storeys=1;
   overhang=r2(rng(seed,'overhang',.85,1.20));
   if(kind==='stilt_box'){
    bays=2;bayW=r2(rng(seed,'bayW',2.8,3.1));W=r2(bays*bayW);D=r2(rng(seed,'depth',5.6,6.3));
    h0=r2(rng(seed,'h0',2.5,2.7));plinth=r2(rng(seed,'plinth',1.35,1.65));plinthKind='stilts';
    cz=r2(lot.d/2-M.front-1.4-D/2);
   }else if(kind==='corr_shack'){
    bays=2;bayW=r2(rng(seed,'bayW',2.85,3.15));W=r2(bays*bayW);D=r2(rng(seed,'depth',5.0,5.6));
    h0=r2(rng(seed,'h0',2.5,2.7));plinth=.35;plinthKind='rubble';
    cx=-.75;cz=r2(lot.d/2-M.front-D/2);
   }else{
    bays=irng(seed,'bays',2,3);bayW=r2(rng(seed,'bayW',bays===3?2.25:2.95,bays===3?2.45:3.25));
    W=r2(bays*bayW);D=r2(rng(seed,'depth',5.8,6.4));
    h0=r2(rng(seed,'h0',2.6,2.8));plinth=r2(rng(seed,'plinth',.55,.72));plinthKind='low_stilts';
    cz=r2(lot.d/2-M.front-1.5-D/2);
   }
  }else if(wealth==='middle'){
   storeys=2;plinth=.40;plinthKind='stone';overhang=r2(rng(seed,'overhang',.85,1.15));
   h0=r2(rng(seed,'h0',3.25,3.45));h1=r2(rng(seed,'h1',2.90,3.10));
   if(kind==='townhouse'){
    bays=irng(seed,'bays',2,4);
    const bwLo=bays===2?3.25:bays===3?2.70:2.50,bwHi=bays===2?3.55:bays===3?3.10:2.75;
    bayW=r2(rng(seed,'bayW',bwLo,bwHi));W=r2(bays*bayW);D=r2(rng(seed,'depth',7.8,9.0));
    cz=r2(lot.d/2-M.front-D/2);
   }else if(kind==='setback_duplex'){
    bays=irng(seed,'bays',3,4);bayW=r2(rng(seed,'bayW',bays===4?2.45:2.95,bays===4?2.65:3.25));
    W=r2(bays*bayW);D=r2(rng(seed,'depth',8.6,9.4));
    cz=r2(lot.d/2-M.front-D/2);
    const uw=r2(Math.max(6.2,W*.68)),ud=r2(Math.max(5.6,D*.64));
    upper={W:uw,D:ud,cx:0,cz:r2(cz-D/2+ud/2+.2),bays:2};
   }else if(kind==='ell_yard'){
    bays=irng(seed,'bays',2,3);bayW=r2(rng(seed,'bayW',bays===2?3.45:2.60,bays===2?3.75:2.85));
    W=r2(bays*bayW);D=r2(rng(seed,'depth',7.6,8.5));
    const ww=r2(rng(seed,'wingW',3.8,4.3)),wd=r2(rng(seed,'wingD',5.4,6.0));
    const tot=W+ww;cx=r2(-tot/2+ww+W/2);cz=r2(lot.d/2-M.front-D/2-.4);
    wing={bays:1,W:ww,D:wd,cx:r2(-tot/2+ww/2),cz:r2(cz-D/2+wd/2),h:r2(h0-.25)};
   }else if(kind==='veranda_shop'){
    bays=3;bayW=r2(rng(seed,'bayW',2.85,3.20));W=r2(bays*bayW);D=r2(rng(seed,'depth',7.8,8.8));
    cz=r2(lot.d/2-M.front-.9-D/2);
   }else{ /* dock_loft */
    bays=irng(seed,'bays',2,3);bayW=r2(rng(seed,'bayW',bays===2?3.55:2.70,bays===2?3.85:3.00));
    W=r2(bays*bayW);D=r2(rng(seed,'depth',8.0,9.0));
    cz=r2(lot.d/2-M.front-D/2);
   }
  }else{ /* rich */
   storeys=2;plinth=r2(rng(seed,'plinth',.75,.95));plinthKind='battered_stone';overhang=r2(rng(seed,'overhang',1.05,1.35));
   bays=irng(seed,'bays',3,4);bayW=r2(rng(seed,'bayW',bays===4?2.95:3.55,bays===4?3.25:3.95));
   W=r2(bays*bayW);D=r2(rng(seed,'depth',9.6,10.8));
   h0=r2(rng(seed,'h0',4.0,4.3));h1=r2(rng(seed,'h1',3.3,3.5));
   if(kind==='walled_manor'){
    cz=r2(-1.4);
    court={W:r2(Math.min(lot.w-1.4,W+8.4)),D:r2(Math.min(lot.d-1.6,D+9.2)),h:2.25};
   }else{
    cz=r2(lot.d/2-M.front-D/2);
   }
  }

  const hs=storeys===2?[h0,h1]:[h0];
  const sb=D>=8.2?2:1;
  const faces=[{id:'F',storeys,bays},{id:'E',storeys:kind==='setback_duplex'?1:storeys,bays:sb,side:1}];
  if(kind!=='ell_yard')faces.push({id:'W',storeys:kind==='setback_duplex'?1:storeys,bays:sb,side:-1});
  if(wing)faces.push({id:'L',storeys:1,bays:wing.bays});
  return{lot,frame:{kind,bays,bayW,W,D,cx,cz,plinth,plinthKind,overhang,hs,storeys,upper,wing,court,faces}};
 }

 function styleOf(seed,wealth,F){
  const M=WEALTH[wealth],S={};
  S.wall=pickW(seed,'wall',M.wall);
  if(F.kind==='stilt_box')S.wall='board';
  else if(F.kind==='corr_shack')S.wall='corrugate';
  else if(F.kind==='panel_frame')S.wall='panel';
  S.palette=pickW(seed,'palette',M.palette);
  S.gwin=pickW(seed,'gwin',M.gwin);
  S.uwin=F.storeys>1?pickW(seed,'uwin',M.uwin):S.gwin;
  if(F.kind==='veranda_shop')S.door='door_shop';
  else S.door=pickW(seed,'door',M.door.filter(e=>PARTS[e[0]].minBay<=F.bayW&&!PARTS[e[0]].shop));
  if(F.kind==='corr_shack')S.roof='roof_corr_shed';
  else if(F.kind==='stilt_box')S.roof='roof_thatch_gable';
  else if(F.kind==='panel_frame')S.roof='roof_thatch_hip';
  else if(F.kind==='dock_loft')S.roof='roof_corr_gable';
  else S.roof=pickW(seed,'roof',M.roof);
  S.cornice=pickW(seed,'cornice',M.cornice);
  if(F.kind==='dock_loft')S.feature='loft_hoist';
  else if(F.storeys>1&&F.kind!=='setback_duplex'){
   const fc=M.feature.filter(e=>e[0]==='none'||(e[0]!=='loft_hoist'&&PARTS[e[0]].minBay<=F.bayW));
   S.feature=pickW(seed,'feature',fc);
  }else S.feature='none';
  S.awn=F.kind==='veranda_shop'?'awn_veranda':pickW(seed,'awn',M.awn);
  if(F.kind==='corr_shack')S.yard='yard_leanto';
  else if(F.kind==='ell_yard')S.yard='yard_craft';
  else if(F.kind==='walled_manor')S.yard='yard_lamp_court';
  else S.yard=pickW(seed,'yard',M.yard);
  if(F.kind==='walled_manor')S.emblem=u(seed,'turretRoll',9)<.72?'emb_turret':'emb_sun_orb';
  else S.emblem=pickW(seed,'emblem',M.emblem);
  S.lit=wealth==='rich';
  const n=F.bays;
  S.doorBay=S.door==='door_shop'?(u(seed,'shopSide',4)<.5?0:n-1):(n%2?(n-1)/2:(u(seed,'doorSide',4)<.5?n/2-1:n/2));
  return S;
 }

 function fill(seed,wealth,F,S){
  const slots={},n=F.bays;
  for(let b=0;b<n;b++)slots['F.0.'+b]=b===S.doorBay?S.door:S.gwin;
  if(F.kind==='setback_duplex'&&n>=3){
   slots['F.0.0']='door_framed';slots['F.0.'+(n-1)]='door_framed';
   for(let b=1;b<n-1;b++)slots['F.0.'+b]=S.gwin;
  }
  if(F.storeys>1){
   const ub=F.upper?F.upper.bays:n;
   for(let b=0;b<ub;b++)slots['F.1.'+b]=S.uwin;
   if(S.feature!=='none'&&!F.upper){
    const fb=S.feature==='loft_hoist'?(n%2?(n-1)/2:0):(S.doorBay===0?n-1:0);
    slots['F.1.'+fb]=S.feature;
   }
  }
  for(const f of F.faces){
   if(f.id==='E'||f.id==='W'){
    for(let s=0;s<f.storeys;s++)for(let b=0;b<f.bays;b++)slots[f.id+'.'+s+'.'+b]=s===0?S.gwin:S.uwin;
   }
  }
  if(F.wing){slots['L.0.0']='door_board';}
  slots['F.roof']=S.roof;
  slots['F.cornice']=S.cornice;
  slots['yard.0']=S.yard;
  if(S.emblem!=='none')slots['emblem.0']=S.emblem;
  for(let b=0;b<n;b++){
   const up=F.storeys>1&&!F.upper?slots['F.1.'+b]:null;
   if(up&&PARTS[up]&&PARTS[up].bay)continue;
   if(b===S.doorBay||S.awn==='awn_veranda'||S.awn==='awn_loggia'){
    slots['F.awn.'+b]=S.awn;
    if(S.awn==='awn_veranda'||S.awn==='awn_loggia')break;
   }
  }
  return slots;
 }

 function needOf(H){
  const F=H.frame;let front=F.overhang;
  for(const k in H.slots){
   const p=PARTS[H.slots[k]];if(!p||k[0]!=='F'||p.proj==null)continue;
   if(p.proj>front)front=p.proj;
  }
  if(F.plinthKind==='stilts')front=Math.max(front,2.2);
  const wAll=F.court?F.court.W:(F.W+(F.wing?F.wing.W:0));
  const dAll=F.court?F.court.D:F.D;
  return{front:r2(front),w:r2(wAll),d:r2(dAll)};
 }

 function extraTris(H){
  const F=H.frame;
  let t=F.plinthKind==='stilts'?180:F.plinthKind==='battered_stone'?260:90;
  if(F.wing)t+=420;
  if(F.upper)t+=320;
  return t;
 }

 const WALL_T={poor:.15,middle:.28,rich:.35},SLAB=.25,IXW={poor:.2,middle:.5,rich:.8};
 const DOOR_W={door_board:.95,door_framed:1.10,door_shop:1.10,door_perron:1.50};

 function corniceRise(H){
  const c=H.slots['F.cornice'];
  if(H.frame.storeys<2)return 0;
  if(H.frame.kind==='setback_duplex')return .84; /* 2-step cornice (.64) + .20 terrace deck */
  return c==='cornice_stone_step'?1.22:.30;      /* stone 3-step (.96+.26) or timber string band (.30) */
 }

 function makeInterior(H,variantIdx){
  const F=H.frame,t=WALL_T[H.wealth],cr=corniceRise(H);
  const bodies=[];
  const shop=Object.keys(H.slots).some(k=>H.slots[k]==='door_shop');
  let units=1;

  if(F.kind==='setback_duplex'&&F.upper){
   units=2;
   const d0=r2(F.cx-F.W/2+F.bayW*.5),d1=r2(F.cx+F.W/2-F.bayW*.5),zf0=r3(F.cz+F.D/2);
   const prog0=variantIdx===0?[['living','kitchen','bedroom','bedroom']]:[['living','kitchen','bedroom']];
   bodies.push({id:'lower',poly:rect(F.W,F.D,F.cx,F.cz),y:F.plinth,levels:[{h:F.hs[0]}],wall:t,slab:SLAB,roof:'flat',
    doors:[{at:[d0,zf0],w:1.05},{at:[d1,zf0],w:1.05}],program:prog0});
   const U=F.upper,yU=r3(F.plinth+F.hs[0]+cr);
   bodies.push({id:'upper',poly:rect(U.W,U.D,U.cx,U.cz),y:yU,levels:[{h:F.hs[1]}],wall:.25,slab:SLAB,roof:'flat',
    doors:[{at:[r2(U.cx),r3(U.cz+U.D/2)],w:1.0}],program:[['cottage']]});
  }else{
   const db=H.style.doorBay,dw=DOOR_W[H.style.door]==null?1.05:DOOR_W[H.style.door];
   const rawX=F.cx-F.W/2+F.bayW*(db+.5);
   const loX=F.cx-F.W/2+dw/2+.40,hiX=F.cx+F.W/2-dw/2-.40;
   const dx=r2(Math.max(loX,Math.min(hiX,rawX))),zf=r3(F.cz+F.D/2);
   const levels=F.hs.map((h,i)=>({h:r2(i+1<F.hs.length?h+cr-SLAB:h)}));
   let prog;
   if(H.wealth==='poor'){
    prog=[['cottage']];
   }else if(H.wealth==='middle'){
    if(shop)prog=variantIdx===0?[['shop','kitchen'],['living','bedroom','bedroom']]:[['shop','kitchen'],['cottage']];
    else if(F.kind==='dock_loft')prog=variantIdx===0?[['living','kitchen'],['bedroom','store']]:[['living','kitchen'],['bedroom']];
    else prog=variantIdx===0?[['living','kitchen'],['bedroom','bedroom']]:[['living','kitchen'],['bedroom']];
   }else{
    prog=variantIdx===0?[['hall','living','kitchen'],['bedroom','bedroom','study']]:[['living','kitchen'],['bedroom','bedroom']];
   }
   bodies.push({id:'main',poly:rect(F.W,F.D,F.cx,F.cz),y:F.plinth,levels,wall:t,slab:SLAB,roof:'flat',
    doors:[{at:[dx,zf],w:dw}],program:prog});
   if(F.wing){
    const Wg=F.wing;
    bodies.push({id:'wing',poly:rect(Wg.W,Wg.D,Wg.cx,Wg.cz),y:F.plinth,levels:[{h:Wg.h}],wall:.24,slab:SLAB,roof:'flat',
     doors:[{at:[r2(Wg.cx),r3(Wg.cz+Wg.D/2)],w:.95}],program:[['store']]});
   }
  }

  const types=units>1?['multi-family dwelling']:(shop?['single-family dwelling','market/shop']:['single-family dwelling']);
  return{
   key:'vern_mod_'+H.wealth+'@'+H.seed,
   set:'iziz-vernacular-mod',
   name:'Modular vernacular house, '+H.wealth+' ('+F.kind+')',
   culture:'iziz',
   wealth:IXW[H.wealth],
   types,
   lot:[H.lot.w,H.lot.d],
   bodies,
   rooms:[],
   units,
   residence:true,
   house:H.id,
   cr,
   note:'IZMOD.interior ('+F.kind+', '+F.storeys+' st)'
  };
 }

 function interior(H,E){
  const c0=makeInterior(H,0);
  if(E.fits(c0))return c0;
  const c1=makeInterior(H,1);
  return E.fits(c1)?c1:c0;
 }

 const RULES={
  'within triangle cap':function(H){
   const cap=CAP[H.wealth];return H.tris<=cap?[]:[H.tris+' > '+cap];
  },
  'fits on lot':function(H){
   const bad=[];
   if(H.need.w>H.lot.w+.2)bad.push('width '+H.need.w+' > '+H.lot.w);
   if(H.need.d>H.lot.d+.2)bad.push('depth '+H.need.d+' > '+H.lot.d);
   return bad;
  },
  'poor has zero electric light':function(H){
   if(H.wealth!=='poor')return[];
   const bad=[];
   if(H.style.lit)bad.push('style.lit is true on poor');
   for(const sl in H.slots){const p=PARTS[H.slots[sl]];if(p&&p.lit)bad.push(sl+' uses electric part '+H.slots[sl]);}
   if(H.grafts&&H.grafts['G.fixture_light'])bad.push('poor house grafted fixture_light '+H.grafts['G.fixture_light']);
   return bad;
  },
  'hyperjungle rain overhang on poor':function(H){
   if(H.wealth!=='poor')return[];
   const ov=H.frame.overhang;
   return ov>=.8&&ov<=1.25?[]:['overhang '+ov+' outside 0.8..1.25 m'];
  },
  'wealth-legal parts in every slot':function(H){
   const bad=[];
   for(const sl in H.slots){
    const id=H.slots[sl],p=PARTS[id];
    if(!p){bad.push(sl+': unknown part '+id);continue;}
    if(p.wealth.indexOf(H.wealth)<0)bad.push(sl+': '+id+' disallowed for '+H.wealth);
   }
   return bad;
  },
  'upper-only parts never on ground storey':function(H){
   const bad=[];
   for(const sl in H.slots){
    if(!/^[FEWL]\.0\./.test(sl))continue;
    const p=PARTS[H.slots[sl]];
    if(p&&p.storeys==='upper')bad.push(sl+' carries upper-only '+H.slots[sl]);
   }
   return bad;
  },
  'front face carries street door':function(H){
   let nd=0;
   for(const sl in H.slots){if(/^F\.0\.\d+$/.test(sl)&&PARTS[H.slots[sl]]&&PARTS[H.slots[sl]].slot==='door')nd++;}
   if(H.frame.kind==='setback_duplex')return nd===2?[]:['setback_duplex expected 2 ground doors, got '+nd];
   return nd===1?[]:['expected 1 front door, got '+nd];
  },
  'no awning under projecting upper bay':function(H){
   const bad=[];
   for(const sl in H.slots){
    if(sl.indexOf('F.awn.')!==0)continue;
    const b=sl.split('.')[2],up=H.slots['F.1.'+b];
    if(up&&PARTS[up]&&PARTS[up].bay)bad.push(sl+' collides with '+up);
   }
   return bad;
  }
 };

 return KMH.create({
  name:'IZMOD',
  kitId:'iziz-vernacular',
  idPrefix:'izmod-',
  defaultWealth:'middle',
  parts:PARTS,
  wealth:WEALTH,
  cap:CAP,
  frameTris:FRAME_TRIS,
  lockedSlots:['frame','F.roof','plinth'],
  graftSlots:{
   'G.awning':{category:'awning',allowDonors:['pylon','dilihan','shell']},
   'G.window_grill':{category:'window_grill',allowDonors:['marr','pylon','talia','dilihan','shell']},
   'G.door_trim':{category:'door_trim',allowDonors:['marr','talia','shell','iziz-ancient']},
   'G.fixture_light':{category:'fixture_light',allowDonors:['marr','pylon','shell'],when:function(w){return w!=='poor';}},
   'G.yard_dress':{category:'yard_dress',allowDonors:['pylon','dilihan','shell']},
   'G.parapet_accent':{category:'parapet_accent',allowDonors:['marr','talia','iziz-ancient'],when:function(w,F){return w==='rich'||F.kind==='setback_duplex';}}
  },
  frameOf,
  styleOf,
  fill,
  needOf,
  extraTris,
  interior,
  rules:RULES
 });
})();
if(typeof module!=='undefined')module.exports=IZMOD;
