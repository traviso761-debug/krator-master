/* ================================================================= SHELL: modular brutalist & clamshell houses, record (88p)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), order-free per slot.
   Spec on core/modhouse/10-core-modhouse.js (KMODHOUSE.create):
     SHLMOD.house({id, world, wealth, seed, detailMix}) -> {id, world, wealth, seed, lot, frame, style, slots, grafts, need, tris, interior}
     SHLMOD.validate(H), SHLMOD.edit(H, delta), SHLMOD.signature(H), SHLMOD.setFit(fn)
   Avoids || on numeric defaults so tools/check_port.py passes with 0 warnings. */
const SHLMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['poor','middle','rich'],PM=['poor','middle'],MR=['middle','rich'];
 const PARTS={
  /* windows & upper casemate bays */
  win_slit:     {slot:'window',storeys:'any',minBay:1.3,proj:.18,wealth:ALL,tris:58,name:'battered ferrocrete embrasure slit'},
  win_barred:   {slot:'window',storeys:'any',minBay:1.4,proj:.24,wealth:ALL,tris:104,name:'spiked parkerized slab-iron barred window'},
  win_shutter:  {slot:'window',storeys:'any',minBay:1.6,proj:.28,wealth:MR,tris:118,name:'riveted iron blast-shutter casement'},
  win_lit:      {slot:'window',storeys:'any',minBay:1.7,proj:.30,wealth:['rich'],lit:true,tris:124,name:'lit armored officer casement'},
  casemate_bay: {slot:'window',storeys:'upper',minBay:2.2,proj:1.10,bay:true,wealth:MR,tris:360,name:'cantilevered slab-iron machicolated bay'},
  hoist_hatch:  {slot:'window',storeys:'upper',minBay:2.0,proj:1.15,bay:true,wealth:['middle'],tris:290,name:'slag-chain hoist & loading hatch'},
  blank:        {slot:'window',storeys:'any',minBay:0,proj:0,wealth:ALL,tris:0,name:'blank ferrocrete bay'},
  /* doors */
  door_iron:    {slot:'door',minBay:1.4,proj:.75,wealth:PM,tris:130,name:'riveted iron bunker door'},
  door_chevron: {slot:'door',minBay:1.8,proj:.95,wealth:MR,tris:195,name:'redlead hazard-chevron blast door'},
  door_foundry: {slot:'door',minBay:2.3,proj:1.15,wealth:['middle'],foundry:true,tris:310,name:'foundry forge-arch & side door'},
  door_keep:    {slot:'door',minBay:2.4,proj:1.65,wealth:['rich'],tris:410,name:'slag-basalt perron & bronze-bound keep portal'},
  /* roofs (locked in lockedSlots: F.roof) */
  roof_ferro_flat:      {slot:'roof',wealth:PM,tris:260,name:'battered ferrocrete bunker deck'},
  roof_slab_deck:       {slot:'roof',wealth:MR,tris:340,name:'parkerized slab-iron casemate deck'},
  roof_ziggurat_bunker: {slot:'roof',wealth:['rich'],tris:780,name:'stepped battered slab-iron command penthouse & gun-decks'},
  roof_forge_monitor:   {slot:'roof',wealth:['rich'],tris:820,name:'raked parkerized iron armor deck & clerestory forge monitor'},
  /* mandatory anti-flyer roof defenses (locked in lockedSlots: roof.antiflyer) */
  af_chevaux_spikes: {slot:'antiflyer',wealth:ALL,antiflyer:true,tris:220,name:'angled chevaux-de-frise iron roof spikes'},
  af_shear_fins:     {slot:'antiflyer',wealth:ALL,antiflyer:true,tris:260,name:'serrated slab-iron anti-landing shear-blades'},
  af_harpoon_pintle: {slot:'antiflyer',wealth:MR,antiflyer:true,tris:340,name:'rooftop swivel anti-flyer harpoon pintle & spikes'},
  /* scavenged clamshell arcology rib-shields (~35% on poor & middle) */
  clam_none:           {slot:'clam',wealth:ALL,clamshell:false,tris:0,name:'no scavenged shell shard'},
  clam_roof_shield:    {slot:'clam',wealth:PM,clamshell:true,tris:340,name:'scavenged curved clamshell arcology roof-shield'},
  clam_forge_hood:     {slot:'clam',wealth:PM,clamshell:true,tris:290,name:'scavenged clamshell rib-shard forge blast-hood'},
  clam_corner_bastion: {slot:'clam',wealth:PM,clamshell:true,tris:320,name:'scalloped clamshell corner bastion plates'},
  /* awnings & blast visors */
  awn_visor:    {slot:'awn',proj:.95,wealth:ALL,tris:120,name:'square-riveted parkerized slab-iron blast visor'},
  awn_chain:    {slot:'awn',proj:1.20,wealth:MR,tris:165,name:'chain-hung iron canopy with bronze gussets'},
  awn_casemate: {slot:'awn',proj:1.95,wealth:['rich'],tris:380,name:'armored ferrocrete & bronze-riveted pillbox portico'},
  /* yard & enclave dress */
  yard_slag_bin:    {slot:'yard',wealth:PM,tris:145,name:'slag-iron bin, coal heap & quench barrel'},
  yard_cresset:     {slot:'yard',wealth:ALL,tris:150,name:'Goto-coal fire cresset & iron bollard'},
  yard_stockade:    {slot:'yard',wealth:['middle'],tris:280,name:'spiked iron-bar stockade work-yard'},
  yard_bastion_wall:{slot:'yard',wealth:['rich'],lit:true,tris:580,name:'battered ferrocrete compound wall, iron gate & cressets'},
  /* heraldry & flues */
  emb_cohort:    {slot:'emblem',wealth:ALL,tris:75,name:'stark lime-white cohort numeral stencil'},
  emb_anvil_sun: {slot:'emblem',wealth:ALL,tris:135,name:'oxblood & bronze Anvil-Sun lintel boss'},
  emb_flue:      {slot:'emblem',wealth:MR,tris:195,name:'smoking fireclay & iron sulfur/coal flue'},
  emb_turret:    {slot:'emblem',wealth:['rich'],lit:true,tris:490,name:'armored corner watch-turret with harpoon slit'}
 };

 const WEALTH={
  poor:{
   lot:[12,13],front:2.4,back:1.0,
   frame:[['slag_bunker',4],['clamshell_hutch',2],['peon_barrack',4]],
   wall:[['ferrocrete',5],['sulfur_conc',3],['fireclay',2]],
   gwin:[['win_slit',5],['win_barred',5]],uwin:[['win_slit',1]],
   door:[['door_iron',1]],feature:[['none',1]],
   roof:[['roof_ferro_flat',1]],
   antiflyer:[['af_chevaux_spikes',6],['af_shear_fins',4]],
   clam:[['clam_none',81],['clam_roof_shield',7],['clam_forge_hood',6],['clam_corner_bastion',6]],
   awn:[['awn_visor',7],['none',3]],
   yard:[['yard_slag_bin',6],['yard_cresset',4]],
   emblem:[['emb_cohort',5],['emb_anvil_sun',5]],
   palette:[['oxblood_iron',5],['redlead_sulfur',5]]
  },
  middle:{
   lot:[16,17],front:3.0,back:1.2,
   frame:[['muster_blockhouse',4],['pit_foundry_house',3],['stockade_compound',3]],
   wall:[['ferrocrete',4],['sulfur_conc',3],['fireclay',3]],
   gwin:[['win_barred',5],['win_shutter',4],['win_slit',2]],
   uwin:[['win_shutter',5],['win_barred',4],['win_slit',2]],
   door:[['door_chevron',5],['door_iron',2],['door_foundry',3]],
   feature:[['none',4],['casemate_bay',4],['hoist_hatch',2]],
   roof:[['roof_ferro_flat',5],['roof_slab_deck',5]],
   antiflyer:[['af_chevaux_spikes',4],['af_shear_fins',3],['af_harpoon_pintle',3]],
   clam:[['clam_none',65],['clam_roof_shield',13],['clam_forge_hood',11],['clam_corner_bastion',11]],
   awn:[['awn_visor',5],['awn_chain',5]],
   yard:[['yard_stockade',4],['yard_slag_bin',3],['yard_cresset',3]],
   emblem:[['emb_anvil_sun',4],['emb_flue',4],['emb_cohort',2]],
   palette:[['oxblood_iron',5],['redlead_sulfur',3],['bronze_slate',2]]
  },
  rich:{
   lot:[26,24],front:4.6,back:1.6,
   frame:[['bastion_keep',4],['ziggurat_citadel',3],['iron_baron_keep',3]],
   wall:[['ferrocrete',5],['fireclay',2],['sulfur_conc',3]],
   gwin:[['win_lit',6],['win_shutter',3],['win_barred',2]],
   uwin:[['win_lit',6],['win_shutter',4]],
   door:[['door_keep',7],['door_chevron',2]],
   feature:[['casemate_bay',6],['none',4]],
   roof:[['roof_slab_deck',4],['roof_ziggurat_bunker',3],['roof_forge_monitor',3]],
   antiflyer:[['af_harpoon_pintle',6],['af_chevaux_spikes',2],['af_shear_fins',2]],
   clam:[['clam_none',1]],
   awn:[['awn_casemate',6],['awn_chain',4]],
   yard:[['yard_bastion_wall',7],['yard_cresset',3]],
   emblem:[['emb_turret',4],['emb_anvil_sun',4],['emb_flue',2]],
   palette:[['oxblood_iron',5],['bronze_slate',5]]
  }
 };

 const CAP={poor:7500,middle:17500,rich:38000};
 const FRAME_TRIS={poor:580,middle:1080,rich:1750};

 function frameOf(seed,wealth,kind){
  const M=WEALTH[wealth],lot={w:M.lot[0],d:M.lot[1]};
  let storeys=1,bays=2,bayW=3.0,W=6.0,D=5.8,h0=2.9,h1=0,plinth=.5,batterDeg=14;
  let cx=0,cz=0,wing=null,court=null;

  batterDeg=irng(seed,'batterDeg',11,17);
  if(wealth==='poor'){
   storeys=1;plinth=r2(rng(seed,'plinth',.42,.58));
   if(kind==='peon_barrack'){
    bays=3;bayW=r2(rng(seed,'bayW',2.35,2.55));W=r2(bays*bayW);D=r2(rng(seed,'depth',5.6,6.2));
    h0=r2(rng(seed,'h0',2.8,3.0));
   }else{
    bays=2;bayW=r2(rng(seed,'bayW',2.90,3.25));W=r2(bays*bayW);D=r2(rng(seed,'depth',5.5,6.2));
    h0=r2(rng(seed,'h0',2.85,3.10));
   }
   cz=r2(lot.d/2-M.front-D/2);
  }else if(wealth==='middle'){
   storeys=2;plinth=.55;
   h0=r2(rng(seed,'h0',3.35,3.55));h1=r2(rng(seed,'h1',2.95,3.15));
   if(kind==='stockade_compound'){
    bays=irng(seed,'bays',2,3);bayW=r2(rng(seed,'bayW',bays===2?3.45:2.60,bays===2?3.75:2.85));
    W=r2(bays*bayW);D=r2(rng(seed,'depth',7.8,8.6));
    const ww=r2(rng(seed,'wingW',3.8,4.3)),wd=r2(rng(seed,'wingD',5.4,6.0));
    const tot=W+ww;cx=r2(-tot/2+ww+W/2);cz=r2(lot.d/2-M.front-D/2-.4);
    wing={bays:1,W:ww,D:wd,cx:r2(-tot/2+ww/2),cz:r2(cz-D/2+wd/2),h:r2(h0-.25)};
   }else{
    bays=irng(seed,'bays',2,3);bayW=r2(rng(seed,'bayW',bays===2?3.55:2.85,bays===2?3.95:3.25));
    W=r2(bays*bayW);D=r2(rng(seed,'depth',7.8,8.9));
    cz=r2(lot.d/2-M.front-D/2);
   }
  }else{ /* rich */
   storeys=2;plinth=r2(rng(seed,'plinth',.78,.95));
   bays=irng(seed,'bays',3,4);bayW=r2(rng(seed,'bayW',bays===4?2.95:3.55,bays===4?3.25:3.95));
   W=r2(bays*bayW);D=r2(rng(seed,'depth',9.6,10.8));
   h0=r2(rng(seed,'h0',4.05,4.30));h1=r2(rng(seed,'h1',3.35,3.55));
   if(kind==='iron_baron_keep'){
    const ww=r2(rng(seed,'wingW',4.0,4.6)),wd=r2(rng(seed,'wingD',6.6,7.4));
    const tot=W+ww;cx=r2(-tot/2+ww+W/2);cz=r2(-1.1);
    wing={bays:1,W:ww,D:wd,cx:r2(-tot/2+ww/2),cz:r2(cz-D/2+wd/2),h:r2(h0-.20)};
    court={W:r2(Math.min(lot.w-1.2,tot+6.8)),D:r2(Math.min(lot.d-1.6,D+8.6)),h:2.35};
   }else if(kind==='bastion_keep'){
    cz=r2(-1.3);
    court={W:r2(Math.min(lot.w-1.4,W+8.4)),D:r2(Math.min(lot.d-1.6,D+9.0)),h:2.35};
   }else{ /* ziggurat_citadel: open approach plaza with Goto-coal cressets or compound wall */
    cz=r2(lot.d/2-M.front-D/2);
   }
  }

  const hs=storeys===2?[h0,h1]:[h0];
  const sb=D>=8.2?2:1;
  const faces=[{id:'F',storeys,bays},{id:'E',storeys,bays:sb,side:1}];
  if(!wing)faces.push({id:'W',storeys,bays:sb,side:-1});
  if(wing)faces.push({id:'L',storeys:1,bays:1});
  return{lot,frame:{kind,bays,bayW,W,D,cx,cz,plinth,batterDeg,hs,storeys,wing,court,faces}};
 }

 function styleOf(seed,wealth,F){
  const M=WEALTH[wealth],S={};
  S.wall=pickW(seed,'wall',M.wall);
  S.palette=pickW(seed,'palette',M.palette);
  S.gwin=pickW(seed,'gwin',M.gwin);
  S.uwin=F.storeys>1?pickW(seed,'uwin',M.uwin):S.gwin;
  if(F.kind==='pit_foundry_house')S.door='door_foundry';
  else S.door=pickW(seed,'door',M.door.filter(e=>PARTS[e[0]].minBay<=F.bayW&&!PARTS[e[0]].foundry));
  if(wealth==='rich'){
   S.roof=F.kind==='ziggurat_citadel'?'roof_ziggurat_bunker':F.kind==='iron_baron_keep'?'roof_forge_monitor':'roof_slab_deck';
  }else S.roof=pickW(seed,'roof',M.roof);
  S.antiflyer=pickW(seed,'antiflyer',M.antiflyer);
  if(F.kind==='clamshell_hutch')S.clam='clam_roof_shield';
  else S.clam=pickW(seed,'clam',M.clam);
  if(F.kind==='pit_foundry_house')S.feature=u(seed,'hoistRoll',6)<.65?'hoist_hatch':'casemate_bay';
  else if(F.storeys>1){
   const fc=M.feature.filter(e=>e[0]==='none'||(e[0]!=='hoist_hatch'&&PARTS[e[0]].minBay<=F.bayW));
   S.feature=pickW(seed,'feature',fc);
  }else S.feature='none';
  S.awn=pickW(seed,'awn',M.awn);
  if(F.kind==='stockade_compound')S.yard='yard_stockade';
  else if(F.court)S.yard='yard_bastion_wall';
  else S.yard=pickW(seed,'yard',M.yard);
  if(F.kind==='pit_foundry_house'||F.kind==='iron_baron_keep')S.emblem='emb_flue';
  else if(F.kind==='bastion_keep')S.emblem=u(seed,'keepEmb',8)<.68?'emb_turret':'emb_anvil_sun';
  else if(F.kind==='ziggurat_citadel')S.emblem=u(seed,'zigEmb',8)<.55?'emb_anvil_sun':'emb_turret';
  else S.emblem=pickW(seed,'emblem',M.emblem);
  S.lit=wealth==='rich';
  const n=F.bays;
  S.doorBay=S.door==='door_foundry'?(u(seed,'fndSide',4)<.5?0:n-1):(n%2?(n-1)/2:(u(seed,'doorSide',4)<.5?n/2-1:n/2));
  S.cohort=irng(seed,'cohort',0,3);
  return S;
 }

 function fill(seed,wealth,F,S){
  const slots={},n=F.bays;
  for(let b=0;b<n;b++)slots['F.0.'+b]=b===S.doorBay?S.door:S.gwin;
  if(F.storeys>1){
   for(let b=0;b<n;b++)slots['F.1.'+b]=S.uwin;
   if(S.feature!=='none'){
    const fb=S.feature==='hoist_hatch'?(n%2?(n-1)/2:0):(S.doorBay===0?n-1:0);
    slots['F.1.'+fb]=S.feature;
   }
  }
  for(const f of F.faces){
   if(f.id==='E'||f.id==='W'){
    for(let s=0;s<f.storeys;s++)for(let b=0;b<f.bays;b++)slots[f.id+'.'+s+'.'+b]=s===0?S.gwin:S.uwin;
   }
  }
  if(F.wing)slots['L.0.0']=wealth==='rich'?'door_chevron':'door_iron';
  slots['F.roof']=S.roof;
  slots['roof.antiflyer']=S.antiflyer;
  slots['clam.salvage']=S.clam;
  slots['yard.0']=S.yard;
  slots['emblem.0']=S.emblem;
  if(S.awn!=='none'){
   const up=F.storeys>1?slots['F.1.'+S.doorBay]:null;
   if(!(up&&PARTS[up]&&PARTS[up].bay))slots['F.awn.'+S.doorBay]=S.awn;
  }
  return slots;
 }

 function needOf(H){
  const F=H.frame;let front=.9;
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
  let t=220; /* slag plinth + battered corner cheeks */
  if(F.wing)t+=420;
  return t;
 }

 const WALL_T={poor:.28,middle:.32,rich:.36},SLAB=.25,IXW={poor:.2,middle:.5,rich:.8};
 const DOOR_W={door_iron:1.00,door_chevron:1.15,door_foundry:1.15,door_keep:1.55};
 const BAND_H=.32;

 function makeInterior(H,variantIdx){
  const F=H.frame,t=WALL_T[H.wealth];
  const db=H.style.doorBay,dw=DOOR_W[H.style.door]==null?1.10:DOOR_W[H.style.door];
  const rawX=F.cx-F.W/2+F.bayW*(db+.5);
  const loX=F.cx-F.W/2+dw/2+.42,hiX=F.cx+F.W/2-dw/2-.42;
  const dx=r2(Math.max(loX,Math.min(hiX,rawX))),zf=r3(F.cz+F.D/2);
  const levels=F.hs.map((h,i)=>({h:r2(i+1<F.hs.length?h+BAND_H-SLAB:h)}));
  const foundry=Object.keys(H.slots).some(k=>H.slots[k]==='door_foundry');

  let prog;
  if(H.wealth==='poor'){
   prog=[['cottage']];
  }else if(H.wealth==='middle'){
   if(foundry)prog=variantIdx===0?[['izwork_smith','kitchen'],['living','bedroom','bedroom']]:[['izwork_smith','kitchen'],['cottage']];
   else prog=variantIdx===0?[['living','kitchen'],['bedroom','bedroom']]:[['living','kitchen'],['bedroom']];
  }else{
   prog=variantIdx===0?[['hall','living','kitchen'],['bedroom','bedroom','study']]:[['living','kitchen'],['bedroom','bedroom']];
  }

  const bodies=[{id:'casemate',poly:rect(F.W,F.D,F.cx,F.cz),y:F.plinth,levels,wall:t,slab:SLAB,roof:'flat',
   doors:[{at:[dx,zf],w:dw}],program:prog}];
  if(F.wing){
   const Wg=F.wing;
   bodies.push({id:'wing',poly:rect(Wg.W,Wg.D,Wg.cx,Wg.cz),y:F.plinth,levels:[{h:Wg.h}],wall:.26,slab:SLAB,roof:'flat',
    doors:[{at:[r2(Wg.cx),r3(Wg.cz+Wg.D/2)],w:1.0}],program:[['store']]});
  }

  const types=foundry?['single-family dwelling','industry']:['single-family dwelling'];
  return{
   key:'shl_mod_'+H.wealth+'@'+H.seed,
   set:'shell-mod',
   name:'Modular Shell house, '+H.wealth+' ('+F.kind+')',
   culture:'iziz',
   wealth:IXW[H.wealth],
   types,
   lot:[H.lot.w,H.lot.d],
   bodies,
   rooms:[],
   units:1,
   residence:true,
   house:H.id,
   bandH:BAND_H,
   note:'SHLMOD.interior ('+F.kind+', '+F.storeys+' st)'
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
  'every roof carries anti-flyer defense':function(H){
   const af=H.slots['roof.antiflyer'],p=af?PARTS[af]:null;
   if(!p||!p.antiflyer)return['missing anti-flyer roof defense on roof.antiflyer'];
   return[];
  },
  'battered brutalist ferrocrete wall angle 10..18 deg':function(H){
   const b=H.frame.batterDeg;
   return b>=10&&b<=18?[]:['batterDeg '+b+' outside 10..18 deg'];
  },
  'poor has zero electric light':function(H){
   if(H.wealth!=='poor')return[];
   const bad=[];
   if(H.style.lit)bad.push('style.lit is true on poor');
   for(const sl in H.slots){const p=PARTS[H.slots[sl]];if(p&&p.lit)bad.push(sl+' uses electric part '+H.slots[sl]);}
   if(H.grafts&&H.grafts['G.fixture_light'])bad.push('poor house grafted fixture_light '+H.grafts['G.fixture_light']);
   return bad;
  },
  'rich frames carry matching brutalist roof crown':function(H){
   if(H.wealth!=='rich')return[];
   const rf=H.slots['F.roof'],want=H.frame.kind==='ziggurat_citadel'?'roof_ziggurat_bunker':H.frame.kind==='iron_baron_keep'?'roof_forge_monitor':'roof_slab_deck';
   return rf===want?[]:[H.frame.kind+' must carry '+want+', got '+rf];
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
  }
 };

 return KMH.create({
  name:'SHLMOD',
  kitId:'shell',
  idPrefix:'shlmod-',
  defaultWealth:'middle',
  parts:PARTS,
  wealth:WEALTH,
  cap:CAP,
  frameTris:FRAME_TRIS,
  lockedSlots:['frame','F.roof','plinth','roof.antiflyer'],
  graftSlots:{
   'G.awning':{category:'awning',allowDonors:['pylon','iziz-vernacular','dilihan']},
   'G.window_grill':{category:'window_grill',allowDonors:['pylon','marr','dilihan']},
   'G.door_trim':{category:'door_trim',allowDonors:['iziz-vernacular','marr','iziz-ancient']},
   'G.fixture_light':{category:'fixture_light',allowDonors:['pylon','iziz-vernacular','marr'],when:function(w){return w!=='poor';}},
   'G.yard_dress':{category:'yard_dress',allowDonors:['pylon','iziz-vernacular','dilihan']}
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
if(typeof module!=='undefined')module.exports=SHLMOD;
