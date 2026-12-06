/* ================================================================= DALAB: modular houses, the record (settlements/dalab/PLAN-REVAMP.md)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), order-free.
   Spec on core/modhouse (KMODHOUSE.create): round rammed-earth/stone drums (drum, cluster), poor terrace rows (row),
   stepped two-storey houses (stack), middle post-frame trader halls (hall), and rich courtyard/cyclopean compounds
   (court, platform).
   Honours the owner's 15 locked Dalab canon rulings (2026-12-05):
     - Living hedges, gourd arbours, bioluminescent yard plants, and tightly latticed tree canopies; NO grown buildings (#1).
     - Settlements lit by fire +/- bioluminescent plants; God-light panes only on rich/priest-blessed houses (#2).
     - Taboo + lost skill: no smooth white Relic domes on houses; salvage patches are rough (#3).
     - Realm regional transitions (#4): o.region = 'core' | 'shumar' (coursed Shumari stone) | 'south' (drystone & turf
       blending smoothly beside Fellgang houses).
     - Loyal Giants live apart in clan longhouses; ordinary civilian houses never take Giant 4.2m doors (#6).
     - Ordinary people paint simplified block letters ('simple_letters'); exact turquoise Relic friezes rich-only, red holy
       band priest-only and never on civilian houses (#9).
     - Copper finials and clear glazed windows available (#10); radiating all-seeing Eye disc on crowns/boards (#11).
     - Everyday sun-basking (#12): every house carries a sun bench, slatted pergola, roof sun terrace, or sun loggia.
     - Cohesive mound-quarter style (#14): o.quarter fixes register, roof family, and mural theme across a quarter. */
const DMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const R=KRAND;
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['poor','middle','rich'],PM=['poor','middle'],MR=['middle','rich'],RO=['rich'];
 const REGIONS=['core','shumar','south'];
 const LOTS={poor:{w:13,d:14},middle:{w:16,d:18},rich:{w:22,d:24}};
 const CAP={poor:6000,middle:14000,rich:32000};
 const FRAME_TRIS={poor:620,middle:1150,rich:1950};

 const PARTS={
  /* doors */
  earth_arch:     {slot:'door',wealth:PM,tris:110,w:1.0,h:2.0,name:'battered earth arch door'},
  post_door:      {slot:'door',wealth:ALL,tris:120,w:1.05,h:2.05,name:'oiled oak post door'},
  scrap_leaf:     {slot:'door',wealth:['poor'],tris:95,w:.95,h:1.95,name:'salvaged plate door'},
  double_timber:  {slot:'door',wealth:MR,tris:165,w:1.5,h:2.15,name:'carved double timber door'},
  shop_front:     {slot:'door',wealth:PM,tris:210,w:2.1,h:2.15,shop:true,name:'trader shuttered shop front'},
  trilithon_door: {slot:'door',wealth:RO,tris:260,w:1.65,h:2.35,stoneOnly:true,name:'cyclopean trilithon doorway'},
  giant_door:     {slot:'door',wealth:[],tris:320,w:2.0,h:4.3,giant:true,name:'Giant-order 4.3 m doorway (clan halls only)'},

  /* windows */
  win_none:       {slot:'window',wealth:ALL,tris:0,w:0,h:0,name:'blind sector'},
  hearth_win:     {slot:'window',wealth:PM,tris:65,w:.75,h:.7,fire:true,name:'warm hearth-lit window'},
  slit_win:       {slot:'window',wealth:ALL,tris:45,w:.42,h:.85,name:'deep battered slit window'},
  lattice_win:    {slot:'window',wealth:ALL,tris:85,w:.85,h:.8,name:'woven reed lattice window'},
  shutter_win:    {slot:'window',wealth:MR,tris:110,w:.92,h:.9,name:'timber shuttered window'},
  glazed_win:     {slot:'window',wealth:MR,tris:125,w:.95,h:.95,glass:true,name:'clear apothecary-glass window'},
  god_pane:       {slot:'window',wealth:RO,tris:145,w:1.0,h:1.05,lit:true,name:'teal God-light blessed pane'},

  /* roofs */
  thatch_cone:    {slot:'roof',wealth:PM,tris:340,cone:true,name:'steep thatch cone'},
  thatch_tier:    {slot:'roof',wealth:PM,tris:480,cone:true,name:'two-tier thatch cone'},
  shingle_cone:   {slot:'roof',wealth:ALL,tris:360,cone:true,name:'oiled shingle cone'},
  tile_cone:      {slot:'roof',wealth:MR,tris:380,cone:true,name:'terracotta tile cone'},
  turf_dome:      {slot:'roof',wealth:ALL,tris:420,cone:true,name:'turfed earth dome roof'},
  flat_terrace:   {slot:'roof',wealth:ALL,tris:260,flat:true,name:'rammed-earth sun-terrace roof'},
  stepped_pyr:    {slot:'roof',wealth:RO,tris:540,pyr:true,name:'stepped cornice shingle pyramid'},

  /* crowns */
  crown_none:     {slot:'crown',wealth:ALL,tris:0,name:'plain apex'},
  pot_finial:     {slot:'crown',wealth:PM,tris:65,name:'glazed clay pot finial'},
  copper_finial:  {slot:'crown',wealth:MR,tris:95,name:'hammered verdigris copper finial'},
  akroterion_crest:{slot:'crown',wealth:MR,tris:135,name:'bronze Thracian Phrygian-horn akroterion'},
  eye_disc:       {slot:'crown',wealth:ALL,tris:150,name:'radiating all-seeing Eye sun-disc'},
  banner_pole:    {slot:'crown',wealth:MR,tris:130,name:'crossbar realm banner pole'},
  zig_crest:      {slot:'crown',wealth:RO,tris:260,name:'three-step Amerindian-deco crest'},

  /* wall bands (no sacred priest red band on civilian houses: ruling #9) */
  band_none:      {slot:'band',wealth:ALL,tris:0,name:'unbanded earth'},
  paint_foot:     {slot:'band',wealth:PM,tris:60,name:'ochre foot & turquoise stripe'},
  simple_letters: {slot:'band',wealth:PM,tris:135,name:'simplified commoner painted letters'},
  mural_band:     {slot:'band',wealth:MR,tris:160,name:'painted Dalab mural frieze'},
  fret_relief:    {slot:'band',wealth:MR,tris:185,name:'carved stepped-fret relief band'},
  metope_pelta:   {slot:'band',wealth:MR,tris:195,name:'Thracian triglyph & bronze pelta shield frieze'},
  relic_frieze:   {slot:'band',wealth:RO,tris:220,name:'turquoise-inlaid holy monospace frieze'},
  red_priest_band:{slot:'band',wealth:[],tris:80,priestOnly:true,name:'sacred priest-only red band'},

  /* porches */
  porch_none:     {slot:'porch',wealth:ALL,tris:0,name:'flush threshold'},
  reed_shade:     {slot:'porch',wealth:PM,tris:130,name:'slatted reed shade on poles'},
  hide_awning:    {slot:'porch',wealth:PM,tris:140,name:'stretched cultured-hide awning'},
  timber_porch:   {slot:'porch',wealth:MR,tris:220,name:'carved oak post porch'},
  thracian_prostas:{slot:'porch',wealth:MR,tris:295,name:'Doric echinus-columned Thracian prostas porch'},
  stone_portico:  {slot:'porch',wealth:RO,tris:310,name:'cyclopean stone portico'},

  /* photosynthesis sun-basking features (ruling #12: every house has one) */
  sun_bench:      {slot:'sun',wealth:PM,tris:95,name:'warm rammed-earth sun bench'},
  slatted_pergola:{slot:'sun',wealth:PM,tris:175,name:'slatted basking pergola'},
  roof_terrace:   {slot:'sun',wealth:MR,tris:210,name:'parapeted roof sun terrace'},
  sun_loggia:     {slot:'sun',wealth:RO,tris:320,name:'stepped upper sun loggia'},

  /* living & bioluminescent features (rulings #1 & #2: hedges, arbours, latticed tree canopy, glowing flora) */
  liv_none:       {slot:'living',wealth:ALL,tris:0,name:'bare swept yard'},
  hedge_fence:    {slot:'living',wealth:ALL,tris:160,name:'pleached living hedgerow'},
  gourd_arbour:   {slot:'living',wealth:PM,tris:190,name:'ribbed gourd vine arbour'},
  glow_garden:    {slot:'living',wealth:ALL,tris:170,bioGlow:true,name:'bioluminescent night-plant bed'},
  lattice_canopy: {slot:'living',wealth:MR,tris:340,name:'tightly latticed living tree canopy'},

  /* yard props */
  yard_none:      {slot:'yard',wealth:ALL,tris:0,name:'clear yard'},
  granary_basket: {slot:'yard',wealth:PM,tris:130,name:'raised woven granary basket'},
  olla_stand:     {slot:'yard',wealth:ALL,tris:110,name:'glazed stoneware water ollas'},
  eye_board:      {slot:'yard',wealth:ALL,tris:120,name:'household radiating-Eye shrine board'},
  lizard_stall:   {slot:'yard',wealth:MR,tris:210,name:'pack-lizard tether & trough'},

  /* rough salvage patches (ruling #3: poor/middle only, never smooth Relic white domes) */
  patch_none:     {slot:'patch',wealth:ALL,tris:0,name:'unpatched wall'},
  corrugate_patch:{slot:'patch',wealth:['poor'],tris:75,name:'lashed corrugated scrap patch'},
  panel_patch:    {slot:'patch',wealth:PM,tris:85,name:'crooked salvaged Ancient plate patch'}
 };

 const WEALTH={
  poor:{
   frame:[['drum',5],['cluster',3],['row',2],['stack',2]],
   door:[['earth_arch',4],['post_door',3],['scrap_leaf',2],['shop_front',1]],
   win:[['hearth_win',4],['lattice_win',3],['slit_win',3],['win_none',2]],
   roof:[['thatch_cone',5],['thatch_tier',2],['turf_dome',2],['shingle_cone',1]],
   crown:[['pot_finial',4],['eye_disc',3],['crown_none',3]],
   band:[['paint_foot',5],['simple_letters',3],['band_none',3]],
   porch:[['reed_shade',4],['hide_awning',3],['porch_none',3]],
   sun:[['sun_bench',6],['slatted_pergola',4]],
   living:[['hedge_fence',4],['gourd_arbour',3],['glow_garden',2],['liv_none',2]],
   yard:[['granary_basket',4],['olla_stand',3],['eye_board',3],['yard_none',1]],
   patch:[['patch_none',4],['corrugate_patch',3],['panel_patch',2]]
  },
  middle:{
   frame:[['drum',2],['cluster',3],['stack',3],['hall',4]],
   door:[['post_door',4],['double_timber',3],['shop_front',3],['earth_arch',1]],
   win:[['shutter_win',4],['glazed_win',3],['lattice_win',2],['hearth_win',2],['win_none',1]],
   roof:[['shingle_cone',4],['thatch_tier',2],['tile_cone',3],['turf_dome',1]],
   crown:[['eye_disc',4],['akroterion_crest',3],['copper_finial',2],['banner_pole',2],['pot_finial',1]],
   band:[['mural_band',3],['metope_pelta',3],['simple_letters',3],['fret_relief',2],['paint_foot',1]],
   porch:[['timber_porch',3],['thracian_prostas',3],['reed_shade',2],['hide_awning',2],['porch_none',1]],
   sun:[['roof_terrace',5],['slatted_pergola',3],['sun_bench',2]],
   living:[['hedge_fence',3],['lattice_canopy',3],['glow_garden',3],['gourd_arbour',2]],
   yard:[['olla_stand',3],['eye_board',3],['lizard_stall',3],['granary_basket',2]],
   patch:[['patch_none',7],['panel_patch',2]]
  },
  rich:{
   frame:[['court',6],['platform',5]],
   door:[['double_timber',5],['trilithon_door',5]],
   win:[['glazed_win',5],['god_pane',3],['shutter_win',3],['slit_win',1]],
   roof:[['tile_cone',4],['shingle_cone',3],['stepped_pyr',3]],
   crown:[['zig_crest',3],['eye_disc',3],['akroterion_crest',3],['copper_finial',2],['banner_pole',1]],
   band:[['relic_frieze',3],['metope_pelta',3],['fret_relief',3],['mural_band',3]],
   porch:[['thracian_prostas',5],['stone_portico',4],['timber_porch',3]],
   sun:[['sun_loggia',6],['roof_terrace',4]],
   living:[['lattice_canopy',5],['glow_garden',3],['hedge_fence',3]],
   yard:[['eye_board',4],['lizard_stall',3],['olla_stand',3]],
   patch:[['patch_none',1]]
  }
 };

 function circlePoly(r,n,cx,cz){const out=[];for(let i=0;i<n;i++){const a=i/n*Math.PI*2;out.push([r3(cx+Math.sin(a)*r),r3(cz+Math.cos(a)*r)]);}return out;}

 /* ---------------------------------------------------------------- frame */
 function frameOf(seed,wealth,kind,o){o=o||{};
  const baseLot=LOTS[wealth],lot={w:o.w==null?baseLot.w:o.w,d:o.d==null?baseLot.d:o.d};
  const region=o.region&&REGIONS.indexOf(o.region)>=0?o.region:'core';
  const quarter=o.quarter==null?null:(o.quarter|0);
  const plinth=wealth==='rich'?r2(rng(seed,'plinth',.45,.85)):wealth==='middle'?r2(rng(seed,'plinth',.22,.42)):r2(rng(seed,'plinth',.12,.28));
  const facets=wealth==='rich'?24:wealth==='middle'?20:16;
  const wallT=wealth==='poor'?.28:.34;

  if(kind==='drum'){
   const r=r2(rng(seed,'r',wealth==='poor'?3.0:3.6,wealth==='poor'?3.9:4.5));
   const h=r2(rng(seed,'h',2.55,2.95));
   const sectors=wealth==='poor'?6:8;
   return{lot,frame:{kind,region,quarter,storeys:1,plinth,wallT,facets,sectors,cz:r2(-lot.d*.06),
    drums:[{id:'main',cx:0,cz:r2(-lot.d*.06),r,y:plinth,h,sectors}],boxes:[]}};
  }
  if(kind==='cluster'){
   const r0=r2(rng(seed,'r0',wealth==='poor'?2.8:3.3,wealth==='poor'?3.4:3.9));
   const r1=r2(rng(seed,'r1',2.2,2.75));
   const h0=r2(rng(seed,'h0',2.5,2.85)),h1=r2(rng(seed,'h1',2.3,2.6));
   const side=u(seed,'cside',1)<.5?-1:1;
   const cx0=r2(-side*1.55),cz0=r2(-.8),cx1=r2(side*(r0+r1-.55)),cz1=r2(-1.6);
   return{lot,frame:{kind,region,quarter,storeys:1,plinth,wallT,facets,sectors:6,cz:cz0,
    drums:[{id:'main',cx:cx0,cz:cz0,r:r0,y:plinth,h:h0,sectors:6},{id:'wing',cx:cx1,cz:cz1,r:r1,y:plinth,h:h1,sectors:6}],boxes:[]}};
  }
  if(kind==='row'){
   const W=r2(rng(seed,'rw',7.6,9.6)),D=r2(rng(seed,'rd',6.2,7.6)),h=r2(rng(seed,'rh',2.6,2.95));
   const bays=3,cz=r2(lot.d/2-D/2-1.8);
   return{lot,frame:{kind,region,quarter,storeys:1,plinth,wallT,facets,sectors:bays,bays,cz,
    drums:[],boxes:[{id:'main',cx:0,cz,W,D,y:plinth,h,bays}]}};
  }
  if(kind==='stack'){
   /* two-storey stepped house: rect lower body so internal stair always fits, plus tangent roof turret/terrace */
   const W=r2(rng(seed,'sw',6.8,8.4)),D=r2(rng(seed,'sd',6.8,8.2));
   const h0=r2(rng(seed,'sh0',2.75,3.0)),h1=r2(rng(seed,'sh1',2.55,2.8));
   const bays=3,cz=r2(-.5);
   return{lot,frame:{kind,region,quarter,storeys:2,plinth,wallT,facets,sectors:bays,bays,cz,
    drums:[],boxes:[{id:'main',cx:0,cz,W,D,y:plinth,h:h0,h1,bays}]}};
  }
  if(kind==='hall'){
   const two=u(seed,'h2',1)<.55;
   const W=r2(rng(seed,'hw',8.4,10.6)),D=r2(rng(seed,'hd',7.0,8.6));
   const h0=r2(rng(seed,'hh0',2.85,3.15)),h1=two?r2(rng(seed,'hh1',2.6,2.85)):0;
   const bays=3,cz=r2(-.6);
   return{lot,frame:{kind,region,quarter,storeys:two?2:1,plinth,wallT,facets,sectors:bays,bays,cz,
    drums:[],boxes:[{id:'main',cx:0,cz,W,D,y:plinth,h:h0,h1,bays}]}};
  }
  if(kind==='court'){
   const W=r2(rng(seed,'cw',9.6,11.6)),D=r2(rng(seed,'cd',6.8,8.0));
   const h0=r2(rng(seed,'ch0',3.05,3.35)),h1=r2(rng(seed,'ch1',2.75,3.0));
   const czM=r2(-lot.d/2+D/2+1.8),rS=r2(rng(seed,'crs',2.35,2.75)),hS=r2(rng(seed,'chs',2.55,2.85));
   const cxS=r2(lot.w/2-rS-1.4),czS=r2(czM+D/2+rS+.9);
   return{lot,frame:{kind,region,quarter,storeys:2,plinth,wallT,facets,sectors:3,bays:3,cz:czM,
    drums:[{id:'west_drum',cx:-cxS,cz:czS,r:rS,y:plinth,h:hS,sectors:6,doorA:Math.PI/2},
           {id:'east_drum',cx:cxS,cz:czS,r:rS,y:plinth,h:hS,sectors:6,doorA:-Math.PI/2}],
    boxes:[{id:'main',cx:0,cz:czM,W,D,y:plinth,h:h0,h1,bays:3}]}};
  }
  /* platform: cyclopean stone hall on raised earth/stone terrace with flanking rear drum */
  const W=r2(rng(seed,'pw',10.2,12.4)),D=r2(rng(seed,'pd',7.6,9.0));
  const h0=r2(rng(seed,'ph0',3.2,3.55)),h1=r2(rng(seed,'ph1',2.8,3.1));
  const czM=r2(-.8);
  return{lot,frame:{kind:'platform',region,quarter,storeys:2,plinth:r2(plinth+.35),wallT:.38,facets,sectors:3,bays:3,cz:czM,
   drums:[],boxes:[{id:'main',cx:0,cz:czM,W,D,y:r2(plinth+.35),h:h0,h1,bays:3}]}};
 }

 /* ---------------------------------------------------------------- style */
 function styleOf(seed,wealth,frame,o){o=o||{};
  const qSeed=frame.quarter!=null?R.hash(88401,frame.quarter,wealth==='poor'?0:wealth==='middle'?1:2):seed;
  const reg=frame.region;
  let register;
  if(frame.kind==='platform')register='cyclopean';
  else if(reg==='shumar')register=wealth==='poor'?pickW(qSeed,'qreg',[['earth',4],['shumar_stone',6]]):'shumar_stone';
  else if(reg==='south')register=wealth==='rich'?'shumar_stone':pickW(qSeed,'qreg',[['south_drystone',7],['earth',3]]);
  else register=frame.kind==='hall'?'timber':wealth==='rich'?pickW(qSeed,'qreg',[['earth',5],['shumar_stone',5]]):'earth';

  const mural=pickW(qSeed,'qmural',[['harvest',3],['lizards',3],['giants',2],['eye',3],['heroes',2]]);
  const roofPref=reg==='south'?'turf_dome':reg==='shumar'?(wealth==='poor'?'shingle_cone':'tile_cone'):null;
  const lit=wealth==='rich'&&u(seed,'lit',1)<.65;
  const doorBay=frame.boxes.length?irng(seed,'dbay',0,frame.boxes[0].bays-1):0;
  return{register,region:reg,quarter:frame.quarter,mural,roofPref,lit,doorBay};
 }

 /* ---------------------------------------------------------------- slots */
 function fill(seed,wealth,frame,S,o){
  const M=WEALTH[wealth],slots={};
  const ok=(id)=>{const P=PARTS[id];if(!P||P.wealth.indexOf(wealth)<0)return false;
   if(P.stoneOnly&&S.register!=='cyclopean'&&S.register!=='shumar_stone')return false;
   if(P.lit&&!S.lit)return false;
   if(P.shop&&frame.kind==='drum'&&wealth==='poor')return false; /* 1-storey poor drum cannot keep home above shop */
   if(P.shop&&frame.storeys<2&&frame.drums.length<2&&frame.kind!=='row')return false;
   return true;};
  const menu=list=>{const f=list.filter(e=>ok(e[0]));return f.length?f:list;};

  /* roof */
  if(frame.kind==='row'||frame.kind==='stack'){
   slots['R.roof']='flat_terrace';
  }else if(S.roofPref&&ok(S.roofPref)&&u(seed,'rpref',1)<.75){
   slots['R.roof']=S.roofPref;
  }else if(frame.kind==='platform'){
   slots['R.roof']=pickW(seed,'R.roof',menu([['stepped_pyr',6],['tile_cone',4]]));
  }else{
   slots['R.roof']=pickW(seed,'R.roof',menu(M.roof));
  }

  /* front door & windows */
  const doorId=pickW(seed,'door',menu(M.door));
  if(frame.boxes.length){
   const B=frame.boxes[0];
   for(let s=0;s<frame.storeys;s++){
    for(let b=0;b<B.bays;b++){
     const sk='F.'+s+'.'+b;
     if(s===0&&b===S.doorBay)slots[sk]=doorId;
     else slots[sk]=pickW(seed,sk,menu(M.win));
    }
   }
  }else{
   const D0=frame.drums[0];
   slots['R.0.0']=doorId;
   for(let sec=1;sec<D0.sectors;sec++){
    const sk='R.0.'+sec;
    slots[sk]=sec%2===0?pickW(seed,sk,menu(M.win)):'win_none';
   }
   if(frame.drums[1]){
    slots['W.0.0']=wealth==='poor'?'earth_arch':'post_door';
    slots['W.0.2']=pickW(seed,'W.0.2',menu(M.win));
   }
  }

  slots['R.crown']=slots['R.roof']==='flat_terrace'?(wealth==='rich'?'zig_crest':'eye_disc'):pickW(seed,'R.crown',menu(M.crown));
  slots['R.band.0']=pickW(seed,'R.band.0',menu(M.band));
  slots['R.porch']=doorId==='trilithon_door'?pickW(seed,'R.porch',[['thracian_prostas',5],['stone_portico',5]]):pickW(seed,'R.porch',menu(M.porch));

  /* basking feature (#12): roof_terrace only when there is a flat roof or court */
  const sunMenu=M.sun.filter(e=>e[0]!=='roof_terrace'||slots['R.roof']==='flat_terrace'||frame.kind==='court');
  slots['sun.0']=pickW(seed,'sun.0',sunMenu.length?sunMenu:[['sun_bench',1]]);
  slots['living.0']=pickW(seed,'living.0',menu(M.living));
  slots['yard.0']=pickW(seed,'yard.0',menu(M.yard));
  slots['patch.0']=S.register==='cyclopean'||S.register==='shumar_stone'?'patch_none':pickW(seed,'patch.0',menu(M.patch));
  return slots;
 }

 function needOf(H){const F=H.frame;
  let w=0,d=0;
  for(const dr of F.drums){w=Math.max(w,Math.abs(dr.cx)*2+dr.r*2.4);d=Math.max(d,Math.abs(dr.cz)*2+dr.r*2.4);}
  for(const bx of F.boxes){w=Math.max(w,bx.W+1.4);d=Math.max(d,Math.abs(bx.cz)*2+bx.D+2.4);}
  return{w:r2(Math.min(H.lot.w,w)),d:r2(Math.min(H.lot.d,d)),front:1.2};}

 function extraTris(H){return H.frame.drums.length*320+(H.frame.kind==='court'?480:0);}

 /* openings list for hollow bodies (dnDrumBody & vnBody): deterministic from H */
 function openings(H){const F=H.frame,S=H.style,ops=[];
  if(F.boxes.length){
   const B=F.boxes[0],bw=B.W/B.bays;
   for(let s=0;s<F.storeys;s++){
    const yBase=s===0?B.y:B.y+B.h;
    for(let b=0;b<B.bays;b++){
     const id=H.slots['F.'+s+'.'+b],P=PARTS[id];if(!P||!P.w)continue;
     const u=-B.W/2+bw*(b+.5),isDoor=P.slot==='door';
     ops.push({target:'main',shape:'box',face:0,storey:s,u:r3(u),w:P.w,y0:isDoor?0:.95,y1:isDoor?P.h:.95+P.h,door:isDoor,part:id});
    }
   }
  }else{
   const D0=F.drums[0];
   for(let sec=0;sec<D0.sectors;sec++){
    const id=H.slots['R.0.'+sec],P=PARTS[id];if(!P||!P.w)continue;
    const ry=sec/D0.sectors*Math.PI*2,isDoor=P.slot==='door';
    ops.push({target:'main',shape:'drum',ry:r3(ry),w:P.w,y0:isDoor?0:1.05,y1:isDoor?P.h:1.05+P.h,door:isDoor,part:id});
   }
   if(F.drums[1]){
    const D1=F.drums[1],dA=D1.cx>0?-Math.PI/3:Math.PI/3;
    const wId=H.slots['W.0.2'],WP=PARTS[wId];
    ops.push({target:'wing',shape:'drum',ry:r3(dA),w:.95,y0:0,y1:1.95,door:true,part:H.slots['W.0.0']||'earth_arch'});
    if(WP&&WP.w)ops.push({target:'wing',shape:'drum',ry:r3(dA+Math.PI*.65),w:WP.w,y0:1.05,y1:1.05+WP.h,door:false,part:wId});
   }
  }
  if(F.kind==='court'){
   for(const dr of F.drums){
    ops.push({target:dr.id,shape:'drum',ry:r3(dr.doorA==null?0:dr.doorA),w:1.0,y0:0,y1:2.0,door:true,part:'post_door'});
   }
  }
  return ops;
 }

 /* ---------------------------------------------------------------- interior (D-R3) */
 function hasShop(H){for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.shop)return true;}return false;}

 function interior(H){const F=H.frame,S=H.style,shop=hasShop(H);
  const wVal=H.wealth==='poor'?.24:H.wealth==='rich'?.82:.50;
  const key='dalab_mod_'+H.wealth+'@'+H.seed;
  const types=shop?['single-family dwelling','shop']:['single-family dwelling'];

  if(F.kind==='drum'){
   const D0=F.drums[0],ri=r3(D0.r-F.wallT);
   return{key,name:'Modular Dalab house ('+H.wealth+')',culture:'dalab',wealth:wVal,types,house:true,lot:[H.lot.w,H.lot.d],bodies:[],
    rooms:[{id:'drum0',kind:'cottage',poly:circlePoly(ri,12,D0.cx,D0.cz),y:D0.y,h:D0.h,
     doors:[{at:[D0.cx,r3(D0.cz+ri)],w:1.0,swing:'none'}]}]};
  }
  if(F.kind==='cluster'){
   const D0=F.drums[0],D1=F.drums[1],ri0=r3(D0.r-F.wallT),ri1=r3(D1.r-F.wallT);
   const dA=D1.cx>0?-Math.PI/3:Math.PI/3;
   return{key,name:'Modular Dalab cluster ('+H.wealth+')',culture:'dalab',wealth:wVal,types,house:true,lot:[H.lot.w,H.lot.d],bodies:[],
    rooms:[
     {id:'main',kind:shop?'shop':'living',poly:circlePoly(ri0,12,D0.cx,D0.cz),y:D0.y,h:D0.h,
      doors:[{at:[D0.cx,r3(D0.cz+ri0)],w:1.0,swing:'none'}]},
     {id:'wing',kind:shop?'cottage':'bedroom',poly:circlePoly(ri1,12,D1.cx,D1.cz),y:D1.y,h:D1.h,
      doors:[{at:[r3(D1.cx+Math.sin(dA)*ri1),r3(D1.cz+Math.cos(dA)*ri1)],w:.95,swing:'none'}]}
    ]};
  }
  /* box-backed frames (row, stack, hall, court, platform) */
  const B=F.boxes[0],bw=B.W/B.bays,doorX=r3(B.cx-B.W/2+bw*(S.doorBay+.5)),doorZ=r3(B.cz+B.D/2);
  let levels,program;
  if(F.storeys===1){
   program=H.wealth==='poor'?(shop?['shop','cottage']:['cottage','store']):(shop?['shop','living','bedroom']:['living','kitchen','bedroom']);
   levels=[{h:B.h}];
  }else{
   const gProg=H.wealth==='rich'?['hall','living','kitchen']:(shop?['shop','kitchen']:['living','kitchen']);
   const uProg=H.wealth==='rich'?['bedroom','bedroom','shrine']:['bedroom','store'];
   levels=[{h:B.h},{h:B.h1==null?2.7:B.h1}];
   program=[gProg,uProg];
  }
  const item={key,name:'Modular Dalab house ('+H.wealth+')',culture:'dalab',wealth:wVal,types,house:true,lot:[H.lot.w,H.lot.d],rooms:[],
   bodies:[{id:'main',poly:rect(B.W,B.D,B.cx,B.cz),y:B.y,wall:F.wallT,roof:'flat',
    doors:[{at:[doorX,doorZ],w:1.05}],levels,program}]};
  if(F.kind==='court'){
   item.rooms=F.drums.map((dr,i)=>{const ri=r3(dr.r-F.wallT),a=dr.doorA==null?0:dr.doorA;
    return{id:dr.id,kind:i===0?'study':'shrine',poly:circlePoly(ri,12,dr.cx,dr.cz),y:dr.y,h:dr.h,
     doors:[{at:[r3(dr.cx+Math.sin(a)*ri),r3(dr.cz+Math.cos(a)*ri)],w:1.0,swing:'none'}]};});
  }
  return item;
 }

 /* ---------------------------------------------------------------- rules */
 const RULES={
  oneStreetDoor(H){
   let n=0;
   for(const k in H.slots){if((k.startsWith('F.0.')||k==='R.0.0')&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door')n++;}
   return n===1?[]:['expected 1 primary front door, got '+n];
  },
  wealthAllowed(H){
   const bad=[];
   for(const k in H.slots){const id=H.slots[k],P=PARTS[id];
    if(!P)bad.push(k+' unknown part '+id);
    else if(P.wealth.indexOf(H.wealth)<0)bad.push(k+'='+id+' not allowed for '+H.wealth);}
   return bad;
  },
  noGiantDoorOnHouse(H){
   for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.giant)return[k+' carries a Giant 4.3 m door on a civilian house'];}
   return[];
  },
  noRedPriestBand(H){
   for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.priestOnly)return[k+' carries the priest-only red band'];}
   return[];
  },
  godLightRichOnly(H){
   const S=H.style;
   for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.lit&&(H.wealth!=='rich'||!S.lit))return[k+' has God-light on unblessed/non-rich house'];}
   return[];
  },
  trilithonOnStoneOnly(H){
   const S=H.style;
   for(const k in H.slots){if(H.slots[k]==='trilithon_door'&&S.register!=='cyclopean'&&S.register!=='shumar_stone')return['trilithon_door on '+S.register+' wall'];}
   return[];
  },
  hasSunBasking(H){
   const id=H.slots['sun.0'],P=PARTS[id];
   if(!P||P.slot!=='sun')return['missing sun-basking slot (ruling #12)'];
   if(id==='roof_terrace'&&H.slots['R.roof']!=='flat_terrace'&&H.frame.kind!=='court')return['roof_terrace without flat terrace or court'];
   return[];
  },
  shopKeepsHome(H){
   if(!hasShop(H))return[];
   if(H.frame.kind==='drum'&&H.wealth==='poor')return['1-storey poor drum with shop leaves no home'];
   return[];
  },
  fitsLot(H){
   return H.need.w<=H.lot.w+.01&&H.need.d<=H.lot.d+.01?[]:['need '+H.need.w+'x'+H.need.d+' exceeds lot '+H.lot.w+'x'+H.lot.d];
  },
  underCap(H){
   const cap=CAP[H.wealth];return H.tris<=cap?[]:['tris '+H.tris+' > cap '+cap];
  }
 };

 const E=KMH.create({
  name:'DMOD',idPrefix:'dmod-',defaultWealth:'middle',
  parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES
 });
 E.LOTS=LOTS;E.REGIONS=REGIONS;E.openings=openings;E.circlePoly=circlePoly;
 return E;
})();
if(typeof module!=='undefined')module.exports=DMOD;
