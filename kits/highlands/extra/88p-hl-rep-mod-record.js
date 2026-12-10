/* ================================================================= HIGHLANDS REPUBLICAN: modular houses, the record (88p)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), order-free per slot.
   Spec on core/modhouse/10-core-modhouse.js (KMODHOUSE.create):
     HLREP_MOD.house({id, world, wealth, seed, detailMix, slope}) -> {id, world, wealth, seed, lot, frame, style, slots, grafts, need, tris, interior}
     HLREP_MOD.validate(H), HLREP_MOD.edit(H, delta), HLREP_MOD.signature(H), HLREP_MOD.setFit(fn)
   Coherent mix of Carpathian/Saxon/Slavic timber-and-stucco + East Highland dougong/caihua bracket galleries.
   Avoids || on numeric defaults so tools/check_source.py passes with 0 warnings. */
const HLREP_MOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const R=typeof KRAND!=='undefined'?KRAND:require('../../../core/rand/08-core-rand.js');
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['poor','middle','rich'],PM=['poor','middle'],MR=['middle','rich'];

 const PARTS={
  /* windows & upper facade bays */
  win_nalichnik:   {slot:'window',storeys:'any',minBay:1.4,proj:.24,wealth:ALL,tris:118,name:'carved Slavic nalichnik window'},
  win_shutter:     {slot:'window',storeys:'any',minBay:1.4,proj:.28,wealth:ALL,tris:104,name:'Saxon painted-shutter casement'},
  win_lattice:     {slot:'window',storeys:'any',minBay:1.5,proj:.24,wealth:MR,tris:112,name:'East Highland lattice window with caihua head'},
  win_grille:      {slot:'window',storeys:'any',minBay:1.6,proj:.26,wealth:['rich'],lit:true,tris:148,name:'tall ashlar window with wrought-iron grille'},
  win_lit:         {slot:'window',storeys:'any',minBay:1.6,proj:.28,wealth:['rich'],lit:true,tris:132,name:'electrically lit villa casement'},
  bay_oriel:       {slot:'window',storeys:'upper',minBay:2.2,proj:1.05,bay:true,wealth:MR,tris:310,name:'jettied timber oriel bay window'},
  bay_dougong_gal: {slot:'window',storeys:'upper',minBay:2.2,proj:1.15,bay:true,wealth:MR,tris:360,name:'East Highland dougong bracket gallery bay'},
  bay_balcony:     {slot:'window',storeys:'upper',minBay:2.1,proj:1.05,bay:true,wealth:MR,tris:290,name:'carved Alpine flower-box balcony'},
  blank:           {slot:'window',storeys:'any',minBay:0,proj:0,wealth:ALL,tris:0,name:'blank wall bay'},

  /* doors & ground portals */
  door_izba:       {slot:'door',minBay:1.4,proj:.85,wealth:['poor'],tris:120,name:'timber plank door with porch stoop'},
  door_saxon:      {slot:'door',minBay:1.7,proj:.95,wealth:MR,tris:165,name:'arched Saxon timber portal'},
  door_carriage:   {slot:'door',minBay:2.2,proj:.60,wealth:['middle'],tris:220,name:'round-arched stone carriage gate'},
  door_kryltso:    {slot:'door',minBay:2.1,proj:2.25,wealth:MR,tris:360,name:'Slavic kryltso stair porch with bochka hood'},
  door_perron:     {slot:'door',minBay:2.3,proj:1.75,wealth:['rich'],tris:390,name:'dressed ashlar perron & gilded portal'},

  /* roofs (locked in lockedSlots: F.roof) */
  roof_shingle_gable: {slot:'roof',wealth:['poor'],tris:420,name:'steep aspen-shingle gable with prichelina lace'},
  roof_shingle_hip:   {slot:'roof',wealth:PM,tris:390,name:'steep shingle hip roof'},
  roof_scale_gable:   {slot:'roof',wealth:['middle'],tris:480,name:'steep painted-scale gable with Sibiu dormers'},
  roof_slate_hip:     {slot:'roof',wealth:MR,tris:460,name:'Peles slate hip roof with dormers'},
  roof_slate_gable:   {slot:'roof',wealth:MR,tris:510,name:'steep slate cross-gable roof with dormers'},
  roof_terem_bochka:  {slot:'roof',wealth:['rich'],tris:640,name:'terem scale hip roof with kokoshniks & bochka crest'},

  /* cornices & between-storey bands */
  cornice_prichelina: {slot:'cornice',wealth:PM,tris:120,name:'carved prichelina lace eave & timber band'},
  cornice_rospis:     {slot:'cornice',wealth:MR,tris:175,name:'Slavic rospis painted frieze & jetty brackets'},
  cornice_caihua:     {slot:'cornice',wealth:MR,tris:210,name:'East Highland caihua painted lintel & dougong row'},
  cornice_ashlar:     {slot:'cornice',wealth:['rich'],tris:260,name:'moulded limestone cornice & gilded dentils'},

  /* porches, arcades & awnings */
  awn_stoop:          {slot:'awn',proj:1.15,wealth:['poor'],tris:120,name:'shingled timber entry hood'},
  awn_caihua_hood:    {slot:'awn',proj:1.20,wealth:PM,tris:150,name:'caihua painted bracket door canopy'},
  awn_laube_arcade:   {slot:'awn',proj:1.55,wealth:['middle'],tris:340,name:'stone Laube ground-floor arcade'},
  awn_dougong_porch:  {slot:'awn',proj:1.75,wealth:MR,tris:360,name:'East Highland dougong bracketed timber porch'},
  awn_villa_loggia:   {slot:'awn',proj:2.05,wealth:['rich'],tris:440,name:'Peles stone-and-redwood entrance loggia'},

  /* yard & compound dress */
  yard_woodpile:      {slot:'yard',wealth:['poor'],tris:140,name:'stacked birch woodpile, barrel & timber fence'},
  yard_barrel_fence:  {slot:'yard',wealth:PM,tris:155,name:'coopered barrels, crate & rail fence'},
  yard_merchant:      {slot:'yard',wealth:['middle'],tris:220,name:'cobble forecourt, trade barrels & timber rail'},
  yard_planter_lamp:  {slot:'yard',wealth:MR,tris:240,name:'stone planters, cobble walk & wrought-iron lamp'},
  yard_patrician:     {slot:'yard',wealth:['rich'],lit:true,tris:540,name:'walled ashlar court, iron gate & wrought-iron lamps'},

  /* towers, finials & facade emblems */
  emb_chimney_twin:   {slot:'emblem',wealth:PM,tris:120,name:'dressed fieldstone chimney stack'},
  emb_rospis_crest:   {slot:'emblem',wealth:MR,tris:110,name:'carved solar rozetka & rospis gable crest'},
  emb_caihua_banner:  {slot:'emblem',wealth:MR,tris:125,name:'caihua frieze plaque & wrought-iron lantern'},
  emb_tower_tent:     {slot:'emblem',wealth:['rich'],lit:true,tris:520,name:'corner ashlar tower with shatior tent spire & gold finial'},
  emb_tower_onion:    {slot:'emblem',wealth:['rich'],lit:true,tris:560,name:'corner loggia tower with gilded onion dome'}
 };

 const WEALTH={
  poor:{
   lot:[14,14],front:2.4,back:1.2,
   frame:[['log_izba',4],['timber_row_cottage',3],['plank_lean_to',3]],
   wall:[['logs',5],['timber_board',3],['stucco_timber',2]],
   gwin:[['win_nalichnik',6],['win_shutter',4]],
   uwin:[['win_nalichnik',1]],
   door:[['door_izba',1]],
   feature:[['none',1]],
   roof:[['roof_shingle_gable',7],['roof_shingle_hip',3]],
   cornice:[['cornice_prichelina',1]],
   awn:[['awn_stoop',6],['awn_caihua_hood',4]],
   yard:[['yard_woodpile',6],['yard_barrel_fence',4]],
   emblem:[['emb_chimney_twin',7],['none',3]],
   palette:[['pine_white',4],['aged_teal',3],['pine_red',3]],
   fusion:[['carpathian',6],['hybrid',4]]
  },
  middle:{
   lot:[18,18],front:3.0,back:1.4,
   frame:[['saxon_townhouse',4],['merchant_podklet',3],['laube_arcade_house',3]],
   wall:[['saxon_fachwerk',4],['podklet_logs',3],['saxon_dougong',3]],
   gwin:[['win_shutter',5],['win_nalichnik',3],['win_lattice',2]],
   uwin:[['win_nalichnik',4],['win_shutter',3],['win_lattice',3]],
   door:[['door_saxon',4],['door_carriage',3],['door_kryltso',3]],
   feature:[['bay_dougong_gal',4],['bay_oriel',3],['bay_balcony',2],['none',2]],
   roof:[['roof_scale_gable',4],['roof_slate_hip',3],['roof_slate_gable',3]],
   cornice:[['cornice_rospis',4],['cornice_caihua',4],['cornice_prichelina',2]],
   awn:[['awn_dougong_porch',4],['awn_laube_arcade',3],['awn_caihua_hood',3]],
   yard:[['yard_merchant',5],['yard_planter_lamp',3],['yard_barrel_fence',2]],
   emblem:[['emb_rospis_crest',4],['emb_caihua_banner',4],['emb_chimney_twin',2]],
   palette:[['saxon_ochre',4],['carpathian_red',3],['highland_teal',3]],
   fusion:[['carpathian',4],['east_highland',3],['hybrid',5]]
  },
  rich:{
   lot:[24,22],front:4.2,back:1.6,
   frame:[['peles_villa',4],['terem_mansion',3],['patrician_courtyard',3]],
   wall:[['ashlar_fachwerk',4],['ashlar_dougong',4],['stucco_terem',2]],
   gwin:[['win_grille',5],['win_lit',3],['win_lattice',2]],
   uwin:[['win_lit',4],['win_grille',3],['win_lattice',3]],
   door:[['door_perron',6],['door_kryltso',3],['door_saxon',1]],
   feature:[['bay_dougong_gal',4],['bay_oriel',3],['bay_balcony',3]],
   roof:[['roof_slate_gable',4],['roof_terem_bochka',3],['roof_slate_hip',3]],
   cornice:[['cornice_caihua',4],['cornice_ashlar',4],['cornice_rospis',2]],
   awn:[['awn_villa_loggia',5],['awn_dougong_porch',5]],
   yard:[['yard_patrician',6],['yard_planter_lamp',4]],
   emblem:[['emb_tower_tent',5],['emb_tower_onion',4],['emb_rospis_crest',1]],
   palette:[['peles_slate',4],['terem_green',3],['imperial_redwood',3]],
   fusion:[['carpathian',3],['east_highland',3],['hybrid',6]]
  }
 };

 const CAP={poor:7500,middle:18000,rich:38000};
 const FRAME_TRIS={poor:560,middle:1120,rich:1920};

 function frameOf(seed,wealth,kind,opts){
  const M=WEALTH[wealth],lot={w:M.lot[0],d:M.lot[1]};
  const rawSlope=opts&&opts.slope!=null?Number(opts.slope):0;
  const slopeDrop=r2(Math.max(0,Math.min(2.5,isFinite(rawSlope)?rawSlope:0)));
  let storeys=1,bays=2,bayW=3.2,W=6.8,D=6.0,h0=2.65,h1=0,h2=0,plinth=.45,plinthKind='rubble',overhang=.75;
  let cx=0,cz=0,wing=null,court=null,jetty=0,arcade=false;

  if(wealth==='poor'){
   storeys=1;
   plinthKind='rubble';
   overhang=r2(rng(seed,'overhang',.60,.90));
   if(kind==='log_izba'){
    bays=irng(seed,'bays',2,3);
    bayW=r2(rng(seed,'bayW',bays===3?2.45:3.20,bays===3?2.95:3.65));
    W=r2(Math.max(6.4,Math.min(9.0,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',5.6,6.8));
    h0=r2(rng(seed,'h0',2.55,2.75));
    plinth=r2(rng(seed,'plinth',.40,.58));
    cz=r2(lot.d/2-M.front-D/2);
   }else if(kind==='timber_row_cottage'){
    bays=irng(seed,'bays',2,3);
    bayW=r2(rng(seed,'bayW',bays===3?2.55:3.35,bays===3?3.05:3.80));
    W=r2(Math.max(6.6,Math.min(9.2,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',5.4,6.6));
    h0=r2(rng(seed,'h0',2.60,2.80));
    plinth=r2(rng(seed,'plinth',.38,.52));
    cz=r2(lot.d/2-M.front-D/2);
   }else{ /* plank_lean_to */
    bays=2;
    bayW=r2(rng(seed,'bayW',3.20,3.60));
    W=r2(Math.max(6.4,Math.min(7.4,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',5.4,6.2));
    h0=r2(rng(seed,'h0',2.55,2.75));
    plinth=r2(rng(seed,'plinth',.35,.48));
    const ww=r2(rng(seed,'wingW',2.2,2.6)),wd=r2(D-.6);
    cx=r2(-ww/2);cz=r2(lot.d/2-M.front-D/2);
    wing={bays:1,W:ww,D:wd,cx:r2(cx+W/2+ww/2),cz:r2(cz),h:r2(h0-.30)};
   }
  }else if(wealth==='middle'){
   storeys=2;
   overhang=r2(rng(seed,'overhang',.65,.95));
   if(kind==='saxon_townhouse'){
    bays=irng(seed,'bays',3,4);
    bayW=r2(rng(seed,'bayW',bays===4?2.40:2.75,bays===4?2.85:3.40));
    W=r2(Math.max(8.0,Math.min(11.6,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',9.0,11.2));
    h0=r2(rng(seed,'h0',3.15,3.45));h1=r2(rng(seed,'h1',2.85,3.05));
    plinth=r2(rng(seed,'plinth',.55,.78));plinthKind='socle';jetty=.32;
    cz=r2(lot.d/2-M.front-D/2);
   }else if(kind==='merchant_podklet'){
    bays=irng(seed,'bays',3,4);
    bayW=r2(rng(seed,'bayW',bays===4?2.50:2.95,bays===4?2.95:3.55));
    W=r2(Math.max(8.6,Math.min(12.0,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',8.5,10.2));
    h0=r2(rng(seed,'h0',2.75,3.05));h1=r2(rng(seed,'h1',2.95,3.20));
    plinth=r2(rng(seed,'plinth',.65,.92));plinthKind='podklet';jetty=.26;
    cz=r2(lot.d/2-M.front-D/2-.4);
   }else{ /* laube_arcade_house */
    bays=irng(seed,'bays',3,4);
    bayW=r2(rng(seed,'bayW',bays===4?2.50:2.95,bays===4?2.95:3.50));
    W=r2(Math.max(8.6,Math.min(11.8,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',8.8,10.8));
    h0=r2(rng(seed,'h0',3.25,3.50));h1=r2(rng(seed,'h1',2.85,3.10));
    plinth=r2(rng(seed,'plinth',.48,.68));plinthKind='socle';jetty=.36;arcade=true;
    cz=r2(lot.d/2-M.front-D/2-.5);
   }
  }else{ /* rich */
   plinthKind='ashlar_socle';
   overhang=r2(rng(seed,'overhang',.80,1.15));
   bays=4;
   if(kind==='peles_villa'){
    storeys=u(seed,'richStoreys',3)<.45?3:2;
    W=r2(rng(seed,'width',13.2,16.2));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',10.2,12.0));
    h0=r2(rng(seed,'h0',3.65,3.95));h1=r2(rng(seed,'h1',3.10,3.35));
    h2=storeys===3?r2(rng(seed,'h2',2.75,2.95)):0;
    plinth=r2(rng(seed,'plinth',.95,1.25));jetty=.34;
    cz=r2(lot.d/2-M.front-D/2);
   }else if(kind==='terem_mansion'){
    storeys=u(seed,'richStoreys',5)<.55?3:2;
    W=r2(rng(seed,'width',12.6,15.6));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',10.0,11.8));
    h0=r2(rng(seed,'h0',3.55,3.85));h1=r2(rng(seed,'h1',3.05,3.30));
    h2=storeys===3?r2(rng(seed,'h2',2.70,2.90)):0;
    plinth=r2(rng(seed,'plinth',1.00,1.30));jetty=.30;
    cz=r2(lot.d/2-M.front-D/2);
   }else{ /* patrician_courtyard */
    storeys=2;
    W=r2(rng(seed,'width',12.8,15.4));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',10.0,11.4));
    h0=r2(rng(seed,'h0',3.65,3.90));h1=r2(rng(seed,'h1',3.15,3.35));
    plinth=r2(rng(seed,'plinth',.85,1.10));jetty=.28;
    cz=r2(-1.6);
    court={W:r2(Math.min(lot.w-1.2,W+6.2)),D:r2(Math.min(lot.d-1.2,D+7.4)),h:2.15};
   }
  }

  const hs=storeys===3?[h0,h1,h2]:storeys===2?[h0,h1]:[h0];
  const sb=D>=9.2?3:D>=6.6?2:1;
  const faces=[{id:'F',storeys,bays},{id:'E',storeys,bays:sb,side:1}];
  if(!wing)faces.push({id:'W',storeys,bays:sb,side:-1});
  else faces.push({id:'W',storeys,bays:sb,side:-1});
  if(wing)faces.push({id:'L',storeys:1,bays:1});
  return{lot,frame:{kind,bays,bayW,W,D,cx,cz,plinth,plinthKind,slopeDrop,overhang,hs,storeys,jetty,arcade,wing,court,faces}};
 }

 function styleOf(seed,wealth,F){
  const M=WEALTH[wealth],S={};
  S.fusion=pickW(seed,'fusion',M.fusion);
  S.palette=pickW(seed,'palette',M.palette);

  if(F.kind==='log_izba')S.wall='logs';
  else if(F.kind==='plank_lean_to')S.wall='timber_board';
  else if(F.kind==='merchant_podklet')S.wall=S.fusion==='east_highland'?'saxon_dougong':'podklet_logs';
  else if(F.kind==='laube_arcade_house')S.wall=S.fusion==='carpathian'?'saxon_fachwerk':'saxon_dougong';
  else if(F.kind==='terem_mansion')S.wall=S.fusion==='east_highland'?'ashlar_dougong':'stucco_terem';
  else S.wall=pickW(seed,'wall',M.wall);

  S.gwin=pickW(seed,'gwin',M.gwin);
  if(S.fusion==='east_highland'&&wealth!=='poor')S.uwin='win_lattice';
  else S.uwin=F.storeys>1?pickW(seed,'uwin',M.uwin):S.gwin;

  if(F.kind==='laube_arcade_house')S.door='door_carriage';
  else if(F.kind==='merchant_podklet')S.door=u(seed,'mDoor',7)<.65?'door_kryltso':'door_saxon';
  else if(F.kind==='terem_mansion')S.door=u(seed,'tDoor',7)<.55?'door_kryltso':'door_perron';
  else S.door=pickW(seed,'door',M.door.filter(e=>PARTS[e[0]].minBay<=F.bayW));

  if(F.kind==='log_izba'||F.kind==='plank_lean_to')S.roof='roof_shingle_gable';
  else if(F.kind==='terem_mansion')S.roof='roof_terem_bochka';
  else if(F.kind==='saxon_townhouse')S.roof=u(seed,'sxRoof',3)<.65?'roof_scale_gable':'roof_slate_gable';
  else S.roof=pickW(seed,'roof',M.roof);

  if(S.fusion==='east_highland'&&wealth!=='poor')S.cornice='cornice_caihua';
  else if(S.fusion==='hybrid'&&wealth!=='poor')S.cornice=u(seed,'hybCorn',5)<.6?'cornice_caihua':'cornice_rospis';
  else S.cornice=pickW(seed,'cornice',M.cornice);

  if(F.storeys>1){
   const fc=M.feature.filter(e=>e[0]==='none'||PARTS[e[0]].minBay<=F.bayW);
   if(S.fusion==='east_highland'&&PARTS.bay_dougong_gal.minBay<=F.bayW)S.feature='bay_dougong_gal';
   else S.feature=pickW(seed,'feature',fc);
  }else S.feature='none';

  if(F.arcade)S.awn='awn_laube_arcade';
  else if(S.fusion==='east_highland'&&wealth!=='poor')S.awn='awn_dougong_porch';
  else S.awn=pickW(seed,'awn',M.awn);

  if(F.kind==='patrician_courtyard')S.yard='yard_patrician';
  else if(F.kind==='log_izba')S.yard='yard_woodpile';
  else S.yard=pickW(seed,'yard',M.yard);

  if(wealth==='rich'){
   if(F.kind==='terem_mansion')S.emblem='emb_tower_onion';
   else S.emblem=pickW(seed,'emblem',M.emblem);
  }else if(S.fusion==='east_highland'&&wealth==='middle'){
   S.emblem='emb_caihua_banner';
  }else{
   S.emblem=pickW(seed,'emblem',M.emblem);
  }

  S.lit=wealth==='rich';
  const n=F.bays;
  S.doorBay=n%2?(n-1)/2:(u(seed,'doorSide',4)<.5?n/2-1:n/2);
  S.dormers=wealth==='poor'?0:(u(seed,'dormer',11)<.75?(S.roof==='roof_scale_gable'?2:1):0);
  S.chimneys=wealth==='poor'?1:2;
  return S;
 }

 function fill(seed,wealth,F,S){
  const slots={},n=F.bays;
  for(let b=0;b<n;b++)slots['F.0.'+b]=b===S.doorBay?S.door:S.gwin;
  for(let s=1;s<F.storeys;s++){
   for(let b=0;b<n;b++)slots['F.'+s+'.'+b]=S.uwin;
   if(s===1&&S.feature!=='none'){
    const fb=S.feature==='bay_oriel'?S.doorBay:(S.doorBay===0?n-1:0);
    slots['F.1.'+fb]=S.feature;
   }
  }
  for(const f of F.faces){
   if(f.id==='E'||f.id==='W'){
    for(let s=0;s<f.storeys;s++){
     if(f.id==='E'&&F.wing&&s===0)continue; /* wing joins east ground wall */
     for(let b=0;b<f.bays;b++)slots[f.id+'.'+s+'.'+b]=s===0?S.gwin:S.uwin;
    }
   }
  }
  if(F.wing)slots['L.0.0']='door_izba';
  slots['F.roof']=S.roof;
  slots['F.cornice']=S.cornice;
  slots['yard.0']=S.yard;
  if(S.emblem!=='none')slots['emblem.0']=S.emblem;

  if(S.awn==='awn_laube_arcade'||S.awn==='awn_villa_loggia'||S.awn==='awn_dougong_porch'){
   const up=F.storeys>1?slots['F.1.'+S.doorBay]:null;
   if(!(up&&PARTS[up]&&PARTS[up].bay))slots['F.awn.'+S.doorBay]=S.awn;
  }else if(S.door!=='door_kryltso'){
   const up=F.storeys>1?slots['F.1.'+S.doorBay]:null;
   if(!(up&&PARTS[up]&&PARTS[up].bay))slots['F.awn.'+S.doorBay]=S.awn;
  }
  return slots;
 }

 function needOf(H){
  const F=H.frame;let front=F.overhang;
  for(const k in H.slots){
   const p=PARTS[H.slots[k]];if(!p||k[0]!=='F'||p.proj==null)continue;
   if(p.proj>front)front=p.proj;
  }
  const wAll=F.court?F.court.W:(F.W+(F.wing?F.wing.W:0));
  const dAll=F.court?F.court.D:F.D;
  return{front:r2(front),w:r2(wAll),d:r2(dAll)};
 }

 function extraTris(H){
  const F=H.frame;
  let t=F.slopeDrop>0?260:110;
  if(F.wing)t+=360;
  if(F.court)t+=420;
  if(F.storeys>=3)t+=680;
  return t;
 }

 const WALL_T={poor:.22,middle:.30,rich:.36},SLAB=.26,IXW={poor:.25,middle:.55,rich:.85};
 const DOOR_W={door_izba:.95,door_saxon:1.15,door_carriage:1.65,door_kryltso:1.15,door_perron:1.45};

 function corniceRise(H){
  if(H.frame.storeys<2)return 0;
  const c=H.slots['F.cornice'];
  return c==='cornice_ashlar'?.36:c==='cornice_caihua'?.34:.28;
 }

 function makeInterior(H,variantIdx){
  const F=H.frame,t=WALL_T[H.wealth],cr=corniceRise(H);
  const bodies=[];
  const db=H.style.doorBay,dw=DOOR_W[H.style.door]==null?1.10:DOOR_W[H.style.door];
  const rawX=F.cx-F.W/2+F.bayW*(db+.5);
  const loX=F.cx-F.W/2+dw/2+.45,hiX=F.cx+F.W/2-dw/2-.45;
  const dx=r2(Math.max(loX,Math.min(hiX,rawX))),zf=r3(F.cz+F.D/2);
  const levels=F.hs.map((h,i)=>({h:r2(i+1<F.hs.length?h+cr-SLAB:h)}));
  let prog;
  if(H.wealth==='poor'){
   prog=[['cottage']];
  }else if(H.wealth==='middle'){
   if(F.kind==='merchant_podklet')prog=variantIdx===0?[['store','kitchen'],['living','bedroom','bedroom']]:[['store','kitchen'],['living','bedroom']];
   else prog=variantIdx===0?[['living','kitchen'],['bedroom','bedroom']]:[['living','kitchen'],['bedroom']];
  }else{
   if(F.storeys===3)prog=variantIdx===0?[['hall','living','kitchen'],['bedroom','bedroom','study'],['bedroom','store']]:[['living','kitchen'],['bedroom','bedroom'],['bedroom']];
   else prog=variantIdx===0?[['hall','living','kitchen'],['bedroom','bedroom','study']]:[['living','kitchen'],['bedroom','bedroom']];
  }
  bodies.push({id:'main',poly:rect(F.W,F.D,F.cx,F.cz),y:F.plinth,levels,wall:t,slab:SLAB,roof:'flat',
   doors:[{at:[dx,zf],w:dw}],program:prog});
  if(F.wing){
   const Wg=F.wing;
   bodies.push({id:'wing',poly:rect(Wg.W,Wg.D,Wg.cx,Wg.cz),y:F.plinth,levels:[{h:Wg.h}],wall:.20,slab:SLAB,roof:'flat',
    doors:[{at:[r2(Wg.cx),r3(Wg.cz+Wg.D/2)],w:.92}],program:[['store']]});
  }
  const types=F.kind==='merchant_podklet'?['single-family dwelling','market/shop']:['single-family dwelling'];
  return{
   key:'hl_rep_mod_'+H.wealth+'@'+H.seed,
   set:'highlands-republican-mod',
   name:'Highland Republican modular house, '+H.wealth+' ('+F.kind+')',
   culture:'highland-republican',
   wealth:IXW[H.wealth],
   types,
   lot:[H.lot.w,H.lot.d],
   bodies,
   rooms:[],
   units:1,
   residence:true,
   house:H.id,
   cr,
   note:'HLREP_MOD.interior ('+F.kind+', '+F.storeys+' st)'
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
   if(H.need.w>H.lot.w+.25)bad.push('width '+H.need.w+' > '+H.lot.w);
   if(H.need.d>H.lot.d+.25)bad.push('depth '+H.need.d+' > '+H.lot.d);
   return bad;
  },
  'poor has zero electric light':function(H){
   if(H.wealth!=='poor')return[];
   const bad=[];
   if(H.style.lit)bad.push('style.lit is true on poor');
   for(const sl in H.slots){const p=PARTS[H.slots[sl]];if(p&&p.lit)bad.push(sl+' uses electric part '+H.slots[sl]);}
   return bad;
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
  },
  'slope drop within 0..2.5 m':function(H){
   const sd=H.frame.slopeDrop;
   return sd>=0&&sd<=2.5?[]:['slopeDrop '+sd+' outside 0..2.5'];
  }
 };

 return KMH.create({
  name:'HLREP_MOD',
  kitId:'highlands',
  idPrefix:'hlrm-',
  defaultWealth:'middle',
  parts:PARTS,
  wealth:WEALTH,
  cap:CAP,
  frameTris:FRAME_TRIS,
  lockedSlots:['frame','F.roof','plinth'],
  graftSlots:{
   'G.awning':{category:'awning',allowDonors:['iziz-vernacular','pylon','dilihan']},
   'G.window_grill':{category:'window_grill',allowDonors:['marr','talia','iziz-vernacular']},
   'G.door_trim':{category:'door_trim',allowDonors:['marr','talia','iziz-vernacular']},
   'G.fixture_light':{category:'fixture_light',allowDonors:['marr','pylon','iziz-vernacular'],when:function(w){return w!=='poor';}},
   'G.yard_dress':{category:'yard_dress',allowDonors:['iziz-vernacular','dilihan']}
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
if(typeof module!=='undefined')module.exports=HLREP_MOD;
