/* ================================================================= HIGHLANDS RUSTIC: modular houses, the record (88p)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), order-free per slot.
   Synthesizes Alpine / Norse / Carpathian village vernacular (round-log arestue with sod/turf roofs, Falu-red vertical
   board-and-batten with white trim & crossed-horn/dragon bargeboards, stone-weighted low-pitch Alpine chalets with geranium
   fretwork balconies, Bauernhaus house-and-byre) AND Scottish Baronial / Caucasus burgh vernacular (lime-harled stone with
   granite quoins, crow-stepped gables, corbelled pepperpot bartizans, Old Tbilisi fret-carved overhanging aivani balconies,
   vaulted pend closes, battered Svaneti koshki tower-houses) plus coherent hybrid mixes.
   Zero electric light anywhere in the Rustic branch (style.lit === false).
   Supports hillside plinth dial via o.slope -> frame.slopeDrop (0..2.5 m; 0 on flat showcase lots).
   Spec on core/modhouse/10-core-modhouse.js (KMODHOUSE.create):
     HLRUS_MOD.house({id, world, wealth, seed, slope, detailMix})
     HLRUS_MOD.validate(H), HLRUS_MOD.edit(H, delta), HLRUS_MOD.signature(H), HLRUS_MOD.setFit(fn)
   Avoids || on numeric defaults so tools/check_source.py passes with 0 findings. */
const HLRUS_MOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['poor','middle','rich'],PM=['poor','middle'],MR=['middle','rich'];

 const PARTS={
  /* windows & upper facade bays (strictly lit:false) */
  win_open:       {slot:'window',storeys:'any',minBay:1.3,proj:.22,wealth:PM,tris:64,name:'unglazed timber casement'},
  win_shut:       {slot:'window',storeys:'any',minBay:1.3,proj:.20,wealth:PM,tris:76,name:'boarded storm-shutter window'},
  win_shutter:    {slot:'window',storeys:'any',minBay:1.6,proj:.34,wealth:MR,tris:118,name:'painted shuttered Alpine window'},
  win_casement:   {slot:'window',storeys:'any',minBay:1.6,proj:.30,wealth:MR,tris:98,name:'white-trimmed Norse casement'},
  win_mullion:    {slot:'window',storeys:'any',minBay:1.6,proj:.32,wealth:MR,tris:112,name:'granite-mullioned Baronial window'},
  win_loft_hatch: {slot:'window',storeys:'upper',minBay:1.4,proj:.24,wealth:ALL,tris:82,name:'gable loft shutter hatch'},
  blank:          {slot:'window',storeys:'any',minBay:0,proj:0,wealth:ALL,tris:0,name:'blank wall bay'},

  /* doors */
  door_plank:     {slot:'door',minBay:1.4,proj:.75,wealth:PM,tris:110,name:'weathered plank door'},
  door_carved:    {slot:'door',minBay:1.8,proj:.95,wealth:MR,tris:210,name:'formline carved timber portal'},
  door_baronial:  {slot:'door',minBay:1.8,proj:1.05,wealth:MR,tris:220,name:'granite-quoined burgh portal'},
  door_pend:      {slot:'door',minBay:2.2,proj:.60,wealth:MR,tris:260,name:'vaulted stone pend close & entry'},

  /* balconies (upper storey only) */
  balc_geranium:    {slot:'balcony',storeys:'upper',proj:1.35,wealth:MR,tris:340,name:'Alpine geranium fretwork balcony'},
  balc_aivani:      {slot:'balcony',storeys:'upper',proj:1.55,wealth:MR,tris:440,name:'Old Tbilisi overhanging aivani gallery'},
  balc_log_gallery: {slot:'balcony',storeys:'upper',proj:1.40,wealth:['rich'],tris:390,name:'carved tarred-log overhanging gallery'},

  /* roofs (locked in lockedSlots: F.roof) */
  roof_turf_gable:      {slot:'roof',wealth:['poor'],tris:420,name:'Norse sod-and-turf gable roof'},
  roof_shingle_gable:   {slot:'roof',wealth:PM,tris:380,name:'steep aspen shingle gable roof'},
  roof_alpine_weighted: {slot:'roof',wealth:MR,tris:480,name:'stone-weighted low-pitch Alpine chalet roof'},
  roof_falu_horn:       {slot:'roof',wealth:MR,tris:510,name:'crossed-horn bargeboard steep shingle roof'},
  roof_crow_slate:      {slot:'roof',wealth:MR,tris:560,name:'Scottish Baronial crow-stepped slate gable'},
  roof_dragon_turret:   {slot:'roof',wealth:['rich'],tris:690,name:'Borgund dragon-head shingle roof & smoke turret'},

  /* porches & entry hoods */
  porch_two_post:    {slot:'porch',proj:1.65,wealth:['poor'],tris:185,name:'two-post timber porch & plank deck'},
  porch_stoop:       {slot:'porch',proj:1.10,wealth:PM,tris:130,name:'fieldstone stoop & timber eave hood'},
  porch_cross_gable: {slot:'porch',proj:1.60,wealth:MR,tris:295,name:'cross-gable timber entry porch'},
  porch_baronial:    {slot:'porch',proj:1.35,wealth:MR,tris:240,name:'corbelled stone burgh hood & steps'},

  /* facade emblems, crests & towers */
  emb_crest:    {slot:'emblem',wealth:MR,tris:95,name:'carved gable crest board'},
  emb_shields:  {slot:'emblem',wealth:MR,tris:150,name:'painted highland clan shields'},
  emb_bartizan: {slot:'emblem',wealth:['rich'],tris:520,name:'corbelled corner pepperpot bartizan turret'},
  emb_koshki:   {slot:'emblem',wealth:['rich'],tris:780,name:'battered Svaneti koshki peel-tower wing'},

  /* yard & compound dress */
  yard_woodpile_fence: {slot:'yard',wealth:PM,tris:210,name:'stacked firewood, water butt & rail fence'},
  yard_woodshed:       {slot:'yard',wealth:PM,tris:250,name:'turf-roofed lean-to woodshed & water butt'},
  yard_trough_bench:   {slot:'yard',wealth:MR,tris:260,name:'fountain trough, woodpile & porch bench'},
  yard_burgh_court:    {slot:'yard',wealth:['rich'],tris:340,name:'cobbled burgh apron, trough & low stone wall'}
 };

 const WEALTH={
  poor:{
   lot:[11,11],front:2.2,back:1.0,
   frame:[['turf_arestue',4],['timber_croft',3],['harled_cottage',3]],
   wallGround:[['log',4],['falu_board',3],['harled_stone',3]],
   gwin:[['win_shut',5],['win_open',5]],
   uwin:[['win_open',1]],
   door:[['door_plank',1]],
   roof:[['roof_turf_gable',5],['roof_shingle_gable',5]],
   porch:[['porch_two_post',5],['porch_stoop',5]],
   balcony:[['none',1]],
   emblem:[['none',1]],
   yard:[['yard_woodpile_fence',6],['yard_woodshed',4]],
   palette:[['norse_aged',4],['falu_croft',3],['granite_harl',3]]
  },
  middle:{
   lot:[15,16],front:2.8,back:1.2,
   frame:[['alpine_chalet',4],['falu_board_house',3],['baronial_wynd',4]],
   wallGround:[['harled_stone',4],['rubble_stone',3],['falu_board',3]],
   wallUpper:[['log',4],['falu_board',3],['harled_stone',3]],
   gwin:[['win_shutter',4],['win_casement',3],['win_mullion',3]],
   uwin:[['win_shutter',4],['win_casement',3],['win_mullion',3]],
   door:[['door_carved',4],['door_baronial',4],['door_pend',2]],
   roof:[['roof_alpine_weighted',4],['roof_falu_horn',3],['roof_crow_slate',4],['roof_shingle_gable',2]],
   porch:[['porch_cross_gable',4],['porch_baronial',4],['porch_stoop',2]],
   balcony:[['balc_geranium',5],['balc_aivani',5],['none',2]],
   emblem:[['emb_crest',4],['emb_shields',3],['none',3]],
   yard:[['yard_trough_bench',5],['yard_woodpile_fence',3],['yard_woodshed',2]],
   palette:[['alpine_tar',3],['falu_white',3],['baronial_harl',3],['tbilisi_ochre',3]]
  },
  rich:{
   lot:[22,22],front:3.6,back:1.6,
   frame:[['alpine_bauernhaus',4],['chieftain_hall_house',3],['koshki_baronial_manor',4]],
   wallGround:[['harled_stone',5],['rubble_stone',3],['tar_log',2]],
   wallUpper:[['log',4],['tar_log',3],['harled_stone',4]],
   gwin:[['win_shutter',4],['win_mullion',4],['win_casement',2]],
   uwin:[['win_shutter',4],['win_mullion',4],['win_casement',2]],
   door:[['door_carved',5],['door_baronial',4],['door_pend',2]],
   roof:[['roof_alpine_weighted',3],['roof_dragon_turret',3],['roof_crow_slate',4],['roof_falu_horn',2]],
   porch:[['porch_cross_gable',4],['porch_baronial',5]],
   balcony:[['balc_geranium',4],['balc_aivani',4],['balc_log_gallery',3]],
   emblem:[['emb_bartizan',4],['emb_koshki',4],['emb_shields',2],['emb_crest',2]],
   yard:[['yard_burgh_court',5],['yard_trough_bench',5]],
   palette:[['alpine_tar',3],['baronial_harl',4],['tbilisi_ochre',3],['norse_chieftain',3]]
  }
 };

 const CAP={poor:6500,middle:16000,rich:34000};
 const FRAME_TRIS={poor:540,middle:1020,rich:1680};

 function frameOf(seed,wealth,kind,o){
  o=o||{};
  const M=WEALTH[wealth],lot={w:M.lot[0],d:M.lot[1]};
  const rawSlope=o.slope!=null?Number(o.slope):0;
  const slopeDrop=r2(Math.max(0,Math.min(2.5,isFinite(rawSlope)?rawSlope:0)));

  let storeys=1,bays=2,bayW=3.0,W=6.0,D=5.2,h0=2.45,h1=0,h2=0,plinth=.40,plinthKind='rubble',overhang=.65;
  let cx=0,cz=0,wing=null,tower=null,ridgeAlong='x';

  if(wealth==='poor'){
   storeys=1;
   overhang=r2(rng(seed,'overhang',.50,.75));
   if(kind==='turf_arestue'){
    bays=2;bayW=r2(rng(seed,'bayW',2.80,3.40));W=r2(bays*bayW);D=r2(rng(seed,'depth',4.8,5.6));
    h0=r2(rng(seed,'h0',2.30,2.55));plinth=r2(rng(seed,'plinth',.32,.44));plinthKind='rubble';
    ridgeAlong='z';
    cz=r2(lot.d/2-M.front-1.4-D/2);
   }else if(kind==='timber_croft'){
    bays=irng(seed,'bays',2,3);bayW=r2(rng(seed,'bayW',bays===3?2.25:2.90,bays===3?2.50:3.50));
    W=r2(Math.min(7.6,Math.max(5.4,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',4.6,5.8));
    h0=r2(rng(seed,'h0',2.40,2.70));plinth=r2(rng(seed,'plinth',.38,.52));plinthKind='rubble';
    ridgeAlong='x';
    cz=r2(lot.d/2-M.front-D/2);
   }else{ /* harled_cottage */
    bays=irng(seed,'bays',2,3);bayW=r2(rng(seed,'bayW',bays===3?2.20:2.85,bays===3?2.48:3.45));
    W=r2(Math.min(7.5,Math.max(5.5,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',4.8,6.2));
    h0=r2(rng(seed,'h0',2.45,2.75));plinth=r2(rng(seed,'plinth',.40,.55));plinthKind='socle';
    ridgeAlong='x';
    cz=r2(lot.d/2-M.front-D/2);
   }
  }else if(wealth==='middle'){
   storeys=2;
   h0=r2(rng(seed,'h0',2.85,3.15));
   h1=r2(rng(seed,'h1',2.65,2.95));
   if(kind==='alpine_chalet'){
    bays=irng(seed,'bays',3,4);
    const bwLo=bays===4?2.45:3.05,bwHi=bays===4?2.85:3.55;
    bayW=r2(rng(seed,'bayW',bwLo,bwHi));W=r2(Math.min(11.6,Math.max(9.0,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',8.2,10.0));
    plinth=r2(rng(seed,'plinth',.48,.64));plinthKind='rubble';
    overhang=r2(rng(seed,'overhang',1.15,1.55));
    ridgeAlong='z';
    cz=r2(lot.d/2-M.front-D/2);
   }else if(kind==='falu_board_house'){
    bays=irng(seed,'bays',3,4);
    const bwLo=bays===4?2.30:2.95,bwHi=bays===4?2.75:3.45;
    bayW=r2(rng(seed,'bayW',bwLo,bwHi));W=r2(Math.min(11.2,Math.max(8.8,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',7.2,8.6));
    plinth=r2(rng(seed,'plinth',.55,.72));plinthKind='socle';
    overhang=r2(rng(seed,'overhang',.55,.75));
    ridgeAlong='x';
    cz=r2(lot.d/2-M.front-D/2);
   }else{ /* baronial_wynd */
    bays=irng(seed,'bays',3,4);
    const bwLo=bays===4?2.35:2.90,bwHi=bays===4?2.80:3.50;
    bayW=r2(rng(seed,'bayW',bwLo,bwHi));W=r2(Math.min(11.4,Math.max(8.6,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',7.4,9.2));
    plinth=r2(rng(seed,'plinth',.50,.68));plinthKind='socle';
    overhang=r2(rng(seed,'overhang',.32,.48));
    ridgeAlong='x';
    cz=r2(lot.d/2-M.front-D/2);
   }
  }else{ /* rich */
   if(kind==='alpine_bauernhaus'){
    storeys=3;
    bays=irng(seed,'bays',4,5);
    const bwLo=bays===5?2.55:3.05,bwHi=bays===5?2.95:3.60;
    bayW=r2(rng(seed,'bayW',bwLo,bwHi));W=r2(Math.min(15.2,Math.max(12.2,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',10.0,11.8));
    h0=r2(rng(seed,'h0',3.00,3.25));h1=r2(rng(seed,'h1',2.75,2.95));h2=r2(rng(seed,'h2',2.55,2.75));
    plinth=r2(rng(seed,'plinth',.58,.75));plinthKind='socle';
    overhang=r2(rng(seed,'overhang',1.35,1.75));
    ridgeAlong='z';
    cz=r2(lot.d/2-M.front-D/2);
   }else if(kind==='chieftain_hall_house'){
    storeys=2;
    bays=irng(seed,'bays',4,5);
    const bwLo=bays===5?2.70:3.20,bwHi=bays===5?3.10:3.75;
    bayW=r2(rng(seed,'bayW',bwLo,bwHi));W=r2(Math.min(15.5,Math.max(12.5,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',9.5,11.0));
    h0=r2(rng(seed,'h0',3.15,3.45));h1=r2(rng(seed,'h1',2.80,3.05));
    plinth=r2(rng(seed,'plinth',.65,.82));plinthKind='socle';
    overhang=r2(rng(seed,'overhang',.75,1.05));
    ridgeAlong='x';
    cz=r2(lot.d/2-M.front-D/2);
   }else{ /* koshki_baronial_manor */
    storeys=u(seed,'manorSt',5)<.55?3:2;
    bays=irng(seed,'bays',4,5);
    const bwLo=bays===5?2.45:2.95,bwHi=bays===5?2.90:3.55;
    bayW=r2(rng(seed,'bayW',bwLo,bwHi));W=r2(Math.min(14.8,Math.max(11.6,bays*bayW)));bayW=r2(W/bays);
    D=r2(rng(seed,'depth',9.6,11.6));
    h0=r2(rng(seed,'h0',3.10,3.35));h1=r2(rng(seed,'h1',2.85,3.05));
    h2=storeys===3?r2(rng(seed,'h2',2.60,2.80)):0;
    plinth=r2(rng(seed,'plinth',.62,.80));plinthKind='socle';
    overhang=r2(rng(seed,'overhang',.35,.52));
    ridgeAlong='x';
    cx=r2(-.95);
    cz=r2(lot.d/2-M.front-D/2);
    const tw=r2(rng(seed,'koshkiW',3.6,4.2));
    tower={w:tw,h:r2(h0+h1+(storeys===3?h2:2.6)+3.4),cx:r2(cx+W/2+tw*.42),cz:r2(cz-D/2+tw*.55)};
   }
  }

  const hs=storeys===3?[h0,h1,h2]:storeys===2?[h0,h1]:[h0];
  const sb=D>=8.4?2:1;
  const faces=[
   {id:'F',storeys,bays},
   {id:'E',storeys,bays:sb,side:1},
   {id:'W',storeys,bays:sb,side:-1}
  ];
  return{lot,frame:{kind,bays,bayW,W,D,cx,cz,plinth,plinthKind,slopeDrop,overhang,hs,storeys,ridgeAlong,wing,tower,faces}};
 }

 function styleOf(seed,wealth,F){
  const M=WEALTH[wealth],S={};
  S.palette=pickW(seed,'palette',M.palette);

  /* coherent wall pairing: pure regional vernacular OR authentic Highland/Caucasus hybrids */
  if(wealth==='poor'){
   if(F.kind==='turf_arestue')S.wallGround='log';
   else if(F.kind==='timber_croft')S.wallGround=u(seed,'croftWall',7)<.65?'falu_board':'log';
   else S.wallGround='harled_stone';
   S.wallUpper=S.wallGround;
  }else if(wealth==='middle'){
   if(F.kind==='alpine_chalet'){
    S.wallGround=u(seed,'chalG',7)<.60?'harled_stone':'rubble_stone';
    S.wallUpper=u(seed,'chalU',8)<.78?'log':'tar_log';
   }else if(F.kind==='falu_board_house'){
    S.wallGround=u(seed,'faluG',7)<.70?'falu_board':'rubble_stone';
    S.wallUpper='falu_board';
   }else{ /* baronial_wynd — allows pure harled stone OR harled base + log/timber hybrid upper */
    S.wallGround='harled_stone';
    S.wallUpper=u(seed,'wyndU',8)<.72?'harled_stone':'log';
   }
  }else{ /* rich */
   if(F.kind==='alpine_bauernhaus'){
    S.wallGround=u(seed,'bauG',7)<.65?'harled_stone':'rubble_stone';
    S.wallUpper=u(seed,'bauU',8)<.75?'log':'tar_log';
   }else if(F.kind==='chieftain_hall_house'){
    S.wallGround=u(seed,'chG',7)<.65?'tar_log':'rubble_stone';
    S.wallUpper='tar_log';
   }else{ /* koshki_baronial_manor — harled stone base + harled or tarred-log hybrid upper */
    S.wallGround='harled_stone';
    S.wallUpper=u(seed,'manU',8)<.74?'harled_stone':'tar_log';
   }
  }

  /* windows */
  if(wealth==='poor'){
   S.gwin=pickW(seed,'gwin',M.gwin);
   S.uwin=S.gwin;
  }else{
   if(F.kind==='baronial_wynd'||F.kind==='koshki_baronial_manor'){
    S.gwin=u(seed,'barGW',9)<.65?'win_mullion':'win_shutter';
    S.uwin=u(seed,'barUW',10)<.60?'win_mullion':'win_shutter';
   }else if(F.kind==='falu_board_house'){
    S.gwin='win_casement';
    S.uwin='win_casement';
   }else{
    S.gwin=pickW(seed,'gwin',M.gwin);
    S.uwin=pickW(seed,'uwin',M.uwin);
   }
  }

  /* doors */
  const legalDoors=M.door.filter(e=>PARTS[e[0]].minBay<=F.bayW);
  if(wealth==='poor'){
   S.door='door_plank';
  }else if(F.kind==='baronial_wynd'||F.kind==='koshki_baronial_manor'){
   const barDoors=legalDoors.filter(e=>e[0]==='door_baronial'||e[0]==='door_pend'||e[0]==='door_carved');
   S.door=barDoors.length?pickW(seed,'door',barDoors):'door_baronial';
  }else if(F.kind==='chieftain_hall_house'){
   S.door='door_carved';
  }else{
   S.door=legalDoors.length?pickW(seed,'door',legalDoors):'door_carved';
  }

  /* roofs */
  if(F.kind==='turf_arestue')S.roof='roof_turf_gable';
  else if(F.kind==='timber_croft')S.roof=u(seed,'crRoof',11)<.45?'roof_turf_gable':'roof_shingle_gable';
  else if(F.kind==='harled_cottage')S.roof='roof_shingle_gable';
  else if(F.kind==='alpine_chalet'||F.kind==='alpine_bauernhaus')S.roof='roof_alpine_weighted';
  else if(F.kind==='falu_board_house')S.roof='roof_falu_horn';
  else if(F.kind==='baronial_wynd')S.roof=u(seed,'wyndRf',12)<.80?'roof_crow_slate':'roof_falu_horn';
  else if(F.kind==='chieftain_hall_house')S.roof='roof_dragon_turret';
  else if(F.kind==='koshki_baronial_manor')S.roof='roof_crow_slate';
  else S.roof=pickW(seed,'roof',M.roof);

  /* porches */
  if(F.kind==='turf_arestue')S.porch='porch_two_post';
  else if(wealth==='poor')S.porch=pickW(seed,'porch',M.porch);
  else if(F.kind==='baronial_wynd'||F.kind==='koshki_baronial_manor')S.porch='porch_baronial';
  else if(F.kind==='falu_board_house'||F.kind==='chieftain_hall_house')S.porch='porch_cross_gable';
  else S.porch=pickW(seed,'porch',M.porch);

  /* upper balcony (coherent regional + hybrid choices) */
  if(F.storeys<2){
   S.balcony='none';
  }else if(F.kind==='alpine_chalet'||F.kind==='alpine_bauernhaus'){
   S.balcony=u(seed,'alpBalc',13)<.78?'balc_geranium':'balc_aivani';
  }else if(F.kind==='baronial_wynd'||F.kind==='koshki_baronial_manor'){
   S.balcony=u(seed,'barBalc',13)<.72?'balc_aivani':'balc_geranium';
  }else if(F.kind==='chieftain_hall_house'){
   S.balcony=u(seed,'chBalc',13)<.68?'balc_log_gallery':'balc_geranium';
  }else{
   S.balcony=pickW(seed,'balcony',M.balcony);
  }

  /* emblems / turrets / koshki */
  if(wealth==='poor'){
   S.emblem='none';
  }else if(F.kind==='koshki_baronial_manor'){
   S.emblem=u(seed,'manEmb',14)<.55?'emb_koshki':'emb_bartizan';
  }else if(F.kind==='chieftain_hall_house'){
   S.emblem='emb_shields';
  }else if(F.kind==='alpine_bauernhaus'){
   S.emblem=u(seed,'bauEmb',14)<.55?'emb_crest':'emb_shields';
  }else{
   S.emblem=pickW(seed,'emblem',M.emblem);
  }

  /* yard */
  if(F.kind==='koshki_baronial_manor')S.yard='yard_burgh_court';
  else S.yard=pickW(seed,'yard',M.yard);

  /* STRICT: zero electric floodlights anywhere in Highlands Rustic */
  S.lit=false;

  const n=F.bays;
  S.doorBay=n%2?(n-1)/2:(u(seed,'doorSide',4)<.5?n/2-1:n/2);
  S.hasBartizan=(wealth==='rich'&&(F.kind==='koshki_baronial_manor'||S.emblem==='emb_bartizan'));
  return S;
 }

 function fill(seed,wealth,F,S){
  const slots={},n=F.bays;
  for(let b=0;b<n;b++)slots['F.0.'+b]=b===S.doorBay?S.door:S.gwin;

  for(let s=1;s<F.storeys;s++){
   for(let b=0;b<n;b++)slots['F.'+s+'.'+b]=S.uwin;
  }

  for(const f of F.faces){
   if(f.id==='E'||f.id==='W'){
    for(let s=0;s<f.storeys;s++){
     for(let b=0;b<f.bays;b++){
      slots[f.id+'.'+s+'.'+b]=s===0?S.gwin:S.uwin;
     }
    }
   }
  }

  slots['F.roof']=S.roof;
  slots['F.porch']=S.porch;
  if(S.balcony!=='none'&&F.storeys>=2)slots['F.balcony']=S.balcony;
  if(S.emblem!=='none')slots['emblem.0']=S.emblem;
  slots['yard.0']=S.yard;
  return slots;
 }

 function needOf(H){
  const F=H.frame;
  let front=F.overhang;
  for(const k in H.slots){
   const p=PARTS[H.slots[k]];
   if(!p||p.proj==null)continue;
   if((k[0]==='F'||k==='F.porch'||k==='F.balcony')&&p.proj>front)front=p.proj;
  }
  const twExtra=F.tower&&H.slots['emblem.0']==='emb_koshki'?F.tower.w*.85:0;
  return{front:r2(front),w:r2(F.W+twExtra),d:r2(F.D)};
 }

 function extraTris(H){
  const F=H.frame;
  let t=F.slopeDrop>0?260:110;
  if(F.storeys>=2)t+=240*(F.storeys-1);
  if(F.tower&&H.slots['emblem.0']==='emb_koshki')t+=420;
  return t;
 }

 const WALL_T={poor:.22,middle:.30,rich:.36};
 const SLAB=.24;
 const IXW={poor:.2,middle:.5,rich:.8};
 const DOOR_W={door_plank:.95,door_carved:1.12,door_baronial:1.15,door_pend:1.15};

 function makeInterior(H,variantIdx){
  const F=H.frame,t=WALL_T[H.wealth];
  const db=H.style.doorBay,dw=DOOR_W[H.style.door]==null?1.05:DOOR_W[H.style.door];
  const rawX=F.cx-F.W/2+F.bayW*(db+.5);
  const loX=F.cx-F.W/2+dw/2+.45,hiX=F.cx+F.W/2-dw/2-.45;
  const dx=r2(Math.max(loX,Math.min(hiX,rawX))),zf=r3(F.cz+F.D/2);
  const levels=F.hs.map((h,i)=>({h:r2(i+1<F.hs.length?h-SLAB:h)}));

  let prog;
  if(H.wealth==='poor'){
   prog=[['cottage']];
  }else if(H.wealth==='middle'){
   prog=variantIdx===0?[['living','kitchen'],['bedroom','bedroom']]:[['living','kitchen'],['bedroom']];
  }else if(F.storeys===3){
   prog=variantIdx===0
    ?[['hall','living','kitchen'],['bedroom','bedroom','study'],['bedroom','store']]
    :[['living','kitchen'],['bedroom','bedroom'],['bedroom']];
  }else{
   prog=variantIdx===0?[['hall','living','kitchen'],['bedroom','bedroom','study']]:[['living','kitchen'],['bedroom','bedroom']];
  }

  const bodies=[{
   id:'main',
   poly:rect(F.W,F.D,F.cx,F.cz),
   y:F.plinth,
   levels,
   wall:t,
   slab:SLAB,
   roof:'flat',
   doors:[{at:[dx,zf],w:dw}],
   program:prog
  }];

  return{
   key:'hl_rus_mod_'+H.wealth+'@'+H.seed,
   set:'highlands-rustic-mod',
   name:'Highlands Rustic modular house, '+H.wealth+' ('+F.kind+')',
   culture:'highland-rustic',
   wealth:IXW[H.wealth],
   types:['single-family dwelling'],
   lot:[H.lot.w,H.lot.d],
   bodies,
   rooms:[],
   units:1,
   residence:true,
   house:H.id,
   note:'HLRUS_MOD.interior ('+F.kind+', '+F.storeys+' st)'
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
  'zero electric light (traditional rustic)':function(H){
   const bad=[];
   if(H.style.lit)bad.push('style.lit must be false in Highlands Rustic');
   for(const sl in H.slots){
    const p=PARTS[H.slots[sl]];
    if(p&&p.lit)bad.push(sl+' uses electric part '+H.slots[sl]);
   }
   if(H.grafts&&H.grafts['G.fixture_light'])bad.push('rustic house grafted fixture_light '+H.grafts['G.fixture_light']);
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
    if(!/^[FEW]\.0\./.test(sl))continue;
    const p=PARTS[H.slots[sl]];
    if(p&&p.storeys==='upper')bad.push(sl+' carries upper-only '+H.slots[sl]);
   }
   return bad;
  },
  'front face carries street door':function(H){
   let nd=0;
   for(const sl in H.slots){
    if(/^F\.0\.\d+$/.test(sl)&&PARTS[H.slots[sl]]&&PARTS[H.slots[sl]].slot==='door')nd++;
   }
   return nd===1?[]:['expected 1 front door, got '+nd];
  },
  'slopeDrop within 0..2.5 m':function(H){
   const sd=H.frame.slopeDrop;
   return sd>=0&&sd<=2.5?[]:['slopeDrop '+sd+' outside 0..2.5'];
  },
  'multi-storey has valid interior levels':function(H){
   if(H.frame.storeys<2)return[];
   const b=H.interior&&H.interior.bodies&&H.interior.bodies[0];
   if(!b||!b.levels||b.levels.length!==H.frame.storeys){
    return['expected '+H.frame.storeys+' interior levels'];
   }
   return[];
  }
 };

 return KMH.create({
  name:'HLRUS_MOD',
  kitId:'highlands',
  idPrefix:'hlrus-',
  defaultWealth:'middle',
  parts:PARTS,
  wealth:WEALTH,
  cap:CAP,
  frameTris:FRAME_TRIS,
  lockedSlots:['frame','F.roof','plinth'],
  graftSlots:{
   'G.window_grill':{category:'window_grill',allowDonors:['marr','talia','dilihan']},
   'G.door_trim':{category:'door_trim',allowDonors:['marr','talia','iziz-ancient']},
   'G.yard_dress':{category:'yard_dress',allowDonors:['pylon','dilihan','shell']}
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
if(typeof module!=='undefined')module.exports=HLRUS_MOD;
