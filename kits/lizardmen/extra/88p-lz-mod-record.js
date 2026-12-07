/* ================================================================= LIZARDMEN: modular houses, the record (PLAN-MODULAR-HOUSES.md)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM.
   Owner canon rulings (2026-12-05 — LOCKED):
     1. Standing ('outer', 'middle', 'inner') replaces wealth, mapped to poor/middle/rich only for shared engine/census hooks.
     2. Strictly ODD counts everywhere (3, 5, 7, 9, 11, 13) for cells, bays, ribs, horns, eyes, courses, and headcounts;
        supports smaller work gangs / reborn lines (5, 7, 9, 11) as well as larger communal cohorts.
     3. Mixed castes allowed as attendants (caste 1 Tenders) or guards (caste 4/6 warriors); NO nestedPortal — every house
        uses ONE clean triangular street entrance sized for the largest caste housed (lzDoorH(maxCaste)).
     4. Tail clearance 0.6 * H_max at sleeping troughs; low tail-friendly stools ARE permitted.
     5. Two-storey houses ('terrace') permitted on middle & inner (with caste-scaled ramp/stair, never ladders for castes 5/6;
        tower upper twisted courses stay solid). Green/polygonal basalt stone ('basalt', 'cyclo', 'stoneP') is RESERVED
        STRICTLY for Caiman, The Tubes, and Basilisk (o.site in ['caiman','the-tubes','basilisk']).
     6. Ectotherms: every house carries a sun-facing basking feature ('bask') and an indoor warming hearth ('lz_bask').
     7. Unglazed only (zero glass anywhere); vents sit >= 0.9 * H_max and may take cane lattice or brick claustra screens.
     8. Open unvalved triangular doorways ('openTriDoor', 'hoodedTriDoor') — no carapace valves blocking doorways.
     9. Procedural massing variation across whorl, carapace, ribhall, vault, tower, terrace, and court frames. */
const LMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const CASTE_H=[0,1.22,1.53,1.92,2.41,3.03,3.80];
 const DW=0.74;
 const GREEN_STONE_SITES=['caiman','the-tubes','basilisk'];
 const STANDINGS=['outer','middle','inner'];
 const WEALTH_TO_STANDING={poor:'outer',middle:'middle',rich:'inner',outer:'outer',inner:'inner'};
 const STANDING_TO_WEALTH={outer:'poor',middle:'middle',inner:'rich'};

 function doorH(c){return+Math.max(CASTE_H[c]*1.15,CASTE_H[c]+.34).toFixed(2);}
 function doorW(c){return+(doorH(c)*DW).toFixed(2);}
 function isGreenSite(site){return GREEN_STONE_SITES.indexOf(String(site||'').toLowerCase())>=0;}

 const ALL=['outer','middle','inner'],MI=['middle','inner'];
 const PARTS={
  /* ground entrances (open unvalved triangles sized for maxCaste; ruling #3 & #8) */
  openTriDoor:  {slot:'door',proj:.25,wealth:ALL,tris:120,openTri:true,name:'open caste-sized triangle entrance'},
  hoodedTriDoor:{slot:'door',proj:.38,wealth:MI,tris:240,openTri:true,name:'gable-hooded open triangle entrance'},
  nestedPortal: {slot:'door',proj:.45,wealth:[],tris:360,forbidden:'nested-portal',name:'nested portal (disallowed #3)'},
  valvedDoor:   {slot:'door',proj:.35,wealth:[],tris:320,forbidden:'valved-door',name:'valved carapace door (disallowed #8)'},

  /* high vents & blind relief panels (unglazed; sill >= 0.9 * H_max; ruling #7) */
  slitVent:     {slot:'vent',wealth:ALL,tris:60,name:'high triangular slit vent'},
  rhombVent:    {slot:'vent',wealth:ALL,tris:80,name:'mirrored rhombic vent'},
  caneScreen:   {slot:'vent',wealth:ALL,tris:140,screen:true,name:'woven cane lattice rain-screen vent'},
  claustraVent: {slot:'vent',wealth:MI,tris:180,screen:true,name:'baked-brick claustra rain-screen vent'},
  eyeOculus:    {slot:'vent',wealth:MI,tris:220,eye:true,name:'bronze spiral-eye oculus'},
  leiwenPanel:  {slot:'vent',wealth:ALL,tris:190,blind:true,name:'mirrored leiwen spiral panel (one flaw)'},
  glyphBand:    {slot:'vent',wealth:MI,tris:210,blind:true,name:'squared-spiral glyph band'},
  glassVent:    {slot:'vent',wealth:[],tris:100,glass:true,name:'glazed window (disallowed #7)'},

  /* roofs */
  ribRoof:      {slot:'roof',wealth:ALL,tris:950,name:'crossed-rib exoskeleton roof'},
  tuskVault:    {slot:'roof',wealth:ALL,tris:1350,name:'curling tusk-pair vault'},
  domeShell:    {slot:'roof',wealth:ALL,tris:850,name:'double-shell pointed whorl domes'},
  slabTerrace:  {slot:'roof',wealth:MI,tris:520,walk:true,name:'course-ringed flat slab roof'},
  twistCrown:   {slot:'roof',wealth:ALL,tris:1450,name:'twisted upper courses & exoskeleton'},

  /* roof tops (odd counts, zero clapper bells or banners) */
  topNone:      {slot:'top',wealth:ALL,tris:0,name:'bare crossed ribs'},
  crossedTusks: {slot:'top',wealth:ALL,tris:280,name:'gable crossed ivory/bone tusks'},
  hornCrown5:   {slot:'top',wealth:MI,tris:420,odd:5,name:'five-horn crown'},
  hornCrown7:   {slot:'top',wealth:['inner'],tris:580,odd:7,name:'seven-horn crown'},
  baskPergola:  {slot:'top',wealth:MI,tris:640,odd:5,name:'five-rib bone & mat roof pergola'},

  /* ectotherm sun-basking (#6: required on every house) */
  baskSlab:     {slot:'bask',wealth:ALL,tris:140,bask:true,name:'raised sun-facing basking slab'},
  baskTerrace:  {slot:'bask',wealth:MI,tris:260,bask:true,name:'stepped plinth basking terrace'},
  baskBalcony:  {slot:'bask',wealth:MI,tris:340,bask:true,name:'upper/rooftop basking deck'},

  /* rain & sun shades over entrances (>= 0.5 m overhang) */
  ribPorch:     {slot:'shade',proj:1.15,wealth:ALL,tris:320,overhang:.95,name:'three-rib projecting porch'},
  hideSail:     {slot:'shade',proj:1.35,wealth:ALL,tris:210,overhang:1.15,name:'stretched hide rain-sail on bone poles'},
  matScreen:    {slot:'shade',proj:.85,wealth:ALL,tris:160,overhang:.75,name:'woven reed-mat hood'},

  /* ornament & plinths */
  ornNone:      {slot:'orn',wealth:ALL,tris:0,name:'plain leaning wall'},
  hornButtress: {slot:'orn',wealth:ALL,tris:380,name:'odd horn buttress ring'},
  stelaPair:    {slot:'orn',wealth:MI,tris:440,name:'mirrored glyph-spiral stela pair'},
  leiwenFrieze: {slot:'orn',wealth:MI,tris:260,name:'lacquer & bronze leiwen band'},
  earthMound:   {slot:'plinth',wealth:ALL,tris:120,name:'rammed Rift-earth mound plinth'},
  brickPodium:  {slot:'plinth',wealth:MI,tris:220,name:'Mohenjo-daro baked-brick podium'},
  basaltPlinth: {slot:'plinth',wealth:['inner'],tris:280,greenStone:true,name:'polygonal green-basalt bronze-inlaid plinth'},

  /* caste trade yard pieces */
  yardNone:     {slot:'yard',wealth:ALL,tris:0,name:'clear yard'},
  goadRack:     {slot:'yard',wealth:ALL,tris:160,name:'bone & cane drover goad rack'},
  dryingRack:   {slot:'yard',wealth:ALL,tris:180,name:'hide & reed curing frame'},
  glazeVat:     {slot:'yard',wealth:MI,tris:150,name:'brick & turquoise-glaze craft vat'}
 };

 const STANDING_MENU={
  outer:{
   frame:[['carapace',4],['ribhall',3],['whorl',3],['vault',2],['tower',1]],
   door:[['openTriDoor',1]],
   vent:[['slitVent',4],['caneScreen',4],['rhombVent',3],['leiwenPanel',2]],
   top:[['topNone',4],['crossedTusks',5]],
   bask:[['baskSlab',1]],
   shade:[['ribPorch',4],['hideSail',4],['matScreen',3]],
   orn:[['ornNone',3],['hornButtress',5]],
   plinth:[['earthMound',1]],
   yard:[['yardNone',2],['goadRack',3],['dryingRack',3]],
   eyes:[0,1],lacquer:[['lacq',1]],wallMat:[['reed',4],['cane',4],['earth',3]],
   roofSkin:[['hideW',5],['thatch',3],['matW',3]],ribMat:[['bones',5],['cane',3]]
  },
  middle:{
   frame:[['carapace',3],['ribhall',3],['terrace',3],['whorl',2],['court',2],['vault',2],['tower',1]],
   door:[['openTriDoor',5],['hoodedTriDoor',4]],
   vent:[['caneScreen',3],['claustraVent',4],['eyeOculus',3],['leiwenPanel',3],['glyphBand',2]],
   top:[['crossedTusks',4],['hornCrown5',4],['baskPergola',3]],
   bask:[['baskTerrace',5],['baskSlab',3],['baskBalcony',3]],
   shade:[['ribPorch',5],['hideSail',3],['matScreen',2]],
   orn:[['hornButtress',4],['stelaPair',3],['leiwenFrieze',4]],
   plinth:[['brickPodium',6],['earthMound',2]],
   yard:[['yardNone',2],['goadRack',2],['dryingRack',2],['glazeVat',3]],
   eyes:[1,3],lacquer:[['lacq',4],['oxblood',5]],wallMat:[['brick',6],['earth',3],['cane',2]],
   roofSkin:[['hideW',4],['shingle',4],['matW',2]],ribMat:[['bones',6],['horn',4]]
  },
  inner:{
   frame:[['terrace',3],['court',3],['ribhall',3],['carapace',2],['whorl',2],['vault',2],['tower',2]],
   door:[['hoodedTriDoor',6],['openTriDoor',3]],
   vent:[['claustraVent',4],['eyeOculus',4],['leiwenPanel',3],['glyphBand',3]],
   top:[['hornCrown7',4],['hornCrown5',3],['baskPergola',3],['crossedTusks',2]],
   bask:[['baskTerrace',5],['baskBalcony',4]],
   shade:[['ribPorch',6],['hideSail',2]],
   orn:[['stelaPair',4],['leiwenFrieze',5],['hornButtress',3]],
   plinth:[['brickPodium',1]], /* upgraded to basaltPlinth only on Caiman/Tubes/Basilisk! */
   yard:[['yardNone',4],['glazeVat',3]],
   eyes:[3,5],lacquer:[['oxblood',5],['irid',4]],wallMat:[['brick',6],['lacq',3]],
   roofSkin:[['shingle',5],['scaleOlive',4],['hideW',2]],ribMat:[['ivory',5],['horn',3],['bronzeC',2]]
  }
 };

 const CAP={outer:75000,middle:95000,inner:135000};
 const FRAME_TRIS={outer:2400,middle:3600,inner:5200};

 /* allowed frame kinds per primary caste */
 const CASTE_FRAMES={
  1:['whorl','carapace'],
  2:['carapace','whorl','terrace','court','ribhall'],
  3:['ribhall','carapace','terrace','court'],
  4:['vault','ribhall','terrace'],
  5:['tower','court'],
  6:['vault']
 };

 function pickOdd(seed,tag,odds){return odds[irng(seed,tag,0,odds.length-1)];}

 /* ---------------------------------------------------------------- procedural massing (frameOf) */
 function frameOf(seed,standing,kind0,o){
  o=o||{};
  const caste=Math.max(1,Math.min(6,o.caste==null?irng(seed,'caste',1,6):o.caste|0));
  /* mixed castes (#3): attendants (caste 1) or guards (caste 4/6) */
  const castes=[caste];
  if(caste===4&&u(seed,'mixBulwark',2)<.55)castes.push(6);
  else if(caste===6&&u(seed,'mixLine',2)<.65)castes.push(4);
  else if(caste===5&&u(seed,'mixSeer',2)<.6)castes.push(u(seed,'seerKind',3)<.65?1:4);
  else if((caste===2||caste===3)&&standing!=='outer'&&u(seed,'mixAttend',2)<.35)castes.push(1);
  const maxCaste=Math.max.apply(null,castes),H=CASTE_H[maxCaste],Hown=CASTE_H[caste];

  /* resolve frame kind compatible with caste & standing */
  const allowed=CASTE_FRAMES[caste].filter(k=>(k!=='terrace'&&k!=='court')||standing!=='outer');
  let kind=allowed.indexOf(kind0)>=0?kind0:allowed[irng(seed,'cframe',0,allowed.length-1)];

  const rain=o.rain==null?2400:o.rain;
  const minPlinth=rain>2000?.32:.14;
  const plinth=r2(Math.max(minPlinth,rng(seed,'plinth',standing==='outer'?.32:.36,standing==='inner'?.56:.46)));
  const chir=u(seed,'chir',4)<.5?-1:1;
  const turn=u(seed,'turn',5)<.5?75:105;
  /* non-90° lean: always >= 1 positive (leans in) and >= 1 negative (leans out) */
  const lean={
   front:r2(rng(seed,'lnF',.06,.12)),
   back:r2(-rng(seed,'lnB',.04,.09)),
   left:r2(chir>0?rng(seed,'lnL',.05,.11):-rng(seed,'lnL',.04,.08)),
   right:r2(chir>0?-rng(seed,'lnR',.04,.08):rng(seed,'lnR',.05,.11))
  };
  /* procedural plan skew (non-90° subtle skew in radians, 5-12 deg) */
  const skew=r2(chir*rng(seed,'skew',.09,.19));

  /* odd headcount: smaller work gangs (5, 7, 9) or cohorts (11, 13, 15) */
  const totalHeads=pickOdd(seed,'heads',standing==='outer'?[5,7,9,11]:[5,7,9,11,13,15]);
  const holds={};
  if(castes.length===1)holds[caste]=totalHeads;
  else{
   const sec=castes[1],nSec=totalHeads>=9?3:1;
   holds[caste]=totalHeads-nSec;holds[sec]=nSec;
  }

  const F={kind,caste,castes,maxCaste,H,Hown,doorH:doorH(maxCaste),doorW:doorW(maxCaste),
   plinth,chir,turn,lean,skew,storeys:1,cells:[],halls:[],upper:null,courses:0};

  if(kind==='whorl'){
   const nCells=pickOdd(seed,'ncells',standing==='outer'?[3,5]:[5,7]);
   const ratio=r2(rng(seed,'wratio',1.18,1.27));
   const baseR=r2(Math.max(.95,H*.78*rng(seed,'wr0',.92,1.12)));
   const stepRad=turn*Math.PI/180;
   const rs=[];let rr0=baseR;
   for(let i=0;i<nCells;i++){rs.push(r2(rr0));if(i<nCells-1)rr0*=ratio;}
   let px=0,pz=0;const raw=[];
   for(let i=0;i<nCells;i++){
    const a=i*stepRad*chir+1.4;
    if(i>0){px+=Math.cos(a)*(rs[i-1]+rs[i])*.88;pz+=Math.sin(a)*(rs[i-1]+rs[i])*.88;}
    raw.push([px,pz,rs[i]]);
   }
   /* shift so largest cell sits toward +z street front & bounding box centres near origin */
   let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;
   for(const c of raw){const e=c[2]*1.25;if(c[0]-e<x0)x0=c[0]-e;if(c[0]+e>x1)x1=c[0]+e;if(c[1]-e<z0)z0=c[1]-e;if(c[1]+e>z1)z1=c[1]+e;}
   const mx=(x0+x1)/2,mz=(z0+z1)/2;
   const elong=r2(rng(seed,'elong',1.28,1.46));
   for(let i=0;i<nCells;i++){
    const c=raw[i],r=c[2];
    F.cells.push({id:'c'+i,cx:r2(c[0]-mx),cz:r2(c[1]-mz),r,h:r2(Math.max(H*1.52,r*elong)),lived:i>=nCells-2});
   }
   /* ensure biggest cell's +z front is clear for street entrance */
   const big=F.cells[nCells-1];big.doorA=0;
   const lotW=r2(Math.max(14,(x1-x0)+4.4)),lotD=r2(Math.max(14,(z1-z0)+5.0));
   F.ribs=pickOdd(seed,'horns',[5,7]);
   F.clearH=r2(big.h*.85);
   return{lot:{w:lotW,d:lotD},frame:F};
  }

  if(kind==='vault'){
   const pairs=pickOdd(seed,'pairs',[5,7,9]);
   const L=r2(Math.max(9.5,H*rng(seed,'vL',3.3,4.2))),W=r2(Math.max(6.4,H*rng(seed,'vW',2.2,2.75)));
   const ridge=r2(Math.max(F.doorH+1.1,H*rng(seed,'vH',2.25,2.65)));
   const eave=r2(Math.max(1.35,H*.52));
   /* vault runs along local z after -PI/2 turn, so frontage width is W, depth is L */
   F.halls.push({id:'vault',cx:0,cz:0,y:plinth,L,W,wallH:eave,ridgeH:ridge,tuskPairs:pairs});
   F.ribs=pairs;F.clearH=r2(ridge*.78);
   return{lot:{w:r2(W+5.2),d:r2(L+5.6)},frame:F};
  }

  if(kind==='tower'){
   const wB=r2(Math.max(6.8,H*rng(seed,'twW',2.35,2.85))),dB=r2(Math.max(6.4,wB*rng(seed,'twAsp',.86,1.06)));
   const wh=r2(Math.max(F.doorH+.65,H*rng(seed,'twH',1.42,1.65)));
   const courses=pickOdd(seed,'courses',[3,5,7]);
   const lh=r2(courses*rng(seed,'cH',1.35,1.65));
   const twist=r2(chir*rng(seed,'twist',.07,.12));
   F.courses=courses;F.ribs=pickOdd(seed,'exoribs',[5,7]);
   const hasAnnex=castes.length>1||u(seed,'twAnnex',6)<.45;
   const axOff=hasAnnex?r2(-chir*1.5):0;
   F.halls.push({id:'main',cx:axOff,cz:0,y:plinth,L:wB,W:dB,wallH:wh,ridgeH:wh,courses,upperH:lh,twist,
    lw0:r2(wB*.68),lw1:r2(wB*.42)});
   if(hasAnnex){
    const ar=r2(rng(seed,'twAr',2.05,2.55));
    F.cells.push({id:'annex',cx:r2(axOff+chir*(wB/2+ar*.78)),cz:r2(-.4),r:ar,h:r2(Math.max(2.6,ar*1.38)),lived:true,doorA:0});
   }
   F.clearH=r2(wh-.26);
   return{lot:{w:r2(wB+(hasAnnex?6.8:4.8)),d:r2(dB+5.2)},frame:F};
  }

  if(kind==='terrace'){
   F.storeys=2;
   const L=r2(Math.max(9.6,H*rng(seed,'trL',4.8,6.2))),W=r2(Math.max(6.8,H*rng(seed,'trW',3.4,4.2)));
   const h0=r2(Math.max(F.doorH+.55,H*rng(seed,'trH0',1.48,1.72)));
   const h1=r2(Math.max(doorH(caste)+.45,Hown*rng(seed,'trH1',1.38,1.58)));
   const uFrac=rng(seed,'trUF',.56,.72);
   const uL=r2(Math.max(5.2,L*uFrac)),uW=r2(Math.max(4.8,W*.82));
   /* flush with chir side & back wall so ramp/stair sits cleanly on -chir terrace side */
   const uCx=r2(chir*(L-uL)/2),uCz=r2(-(W-uW)/2);
   /* caste-scaled exterior stair/ramp (#5: riser <= 0.1 * H, tread >= 0.17 * H, never ladder) */
   const maxRiser=+(H*.095).toFixed(3),steps=Math.max(6,Math.ceil(h0/maxRiser));
   const riser=+(h0/steps).toFixed(3),tread=+(Math.max(H*.175,.32)).toFixed(3);
   F.halls.push({id:'main',cx:0,cz:0,y:plinth,L,W,wallH:h0,ridgeH:h0});
   F.upper={id:'upper',cx:uCx,cz:uCz,y:r2(plinth+h0+.28),L:uL,W:uW,wallH:h1,steps,riser,tread,
    stairX:r2(-chir*(L/2-.75)),stairZ:r2(W/2+.35)};
   F.ribs=pickOdd(seed,'trHorns',[5,7]);
   F.clearH=r2(h0-.24);
   return{lot:{w:r2(L+5.2),d:r2(W+5.6)},frame:F};
  }

  if(kind==='court'){
   const L=r2(Math.max(9.2,H*rng(seed,'ctL',4.4,5.6))),W=r2(Math.max(5.6,H*rng(seed,'ctW',2.6,3.2)));
   const wh=r2(Math.max(F.doorH+.45,H*rng(seed,'ctH',1.38,1.58)));
   const ribs=pickOdd(seed,'ctRibs',[7,9,11]);
   const rh=r2(wh+rng(seed,'ctRise',2.2,3.1));
   const mZ=r2(-2.2);
   F.halls.push({id:'main',cx:0,cz:mZ,y:plinth,L,W,wallH:wh,ridgeH:rh,ribs});
   /* 1 or 2 flanking wings/cells around sunlit front basking court */
   const wL=r2(Math.max(4.6,W*.78)),wW=r2(Math.max(4.2,H*2.1));
   F.halls.push({id:'wingA',cx:r2(chir*(L/2-wW/2+.4)),cz:r2(mZ+W/2+wL/2+.3),y:plinth,L:wW,W:wL,
    wallH:r2(Math.max(doorH(caste)+.35,wh*.88)),ridgeH:r2(wh+1.6),ribs:5,wingYaw:r2(-chir*.14)});
   if(u(seed,'ctDome',7)<.6){
    const dr=r2(rng(seed,'ctDr',1.95,2.45));
    F.cells.push({id:'kiln',cx:r2(-chir*(L/2-dr*.7)),cz:r2(mZ+W/2+dr+.5),r:dr,h:r2(Math.max(2.7,dr*1.42)),lived:true,doorA:0});
   }
   F.ribs=ribs;F.clearH=r2(Math.max(H*1.28,wh+.45));
   return{lot:{w:r2(L+5.8),d:r2(W+wL+6.2)},frame:F};
  }

  /* carapace or ribhall with procedural proportions, spine camber & optional budded workshop/gang annex */
  const bays=kind==='ribhall'?pickOdd(seed,'bays',[7,9,11,13]):pickOdd(seed,'bays',[5,7,9]);
  const baySpan=r2(H*rng(seed,'bayS',kind==='ribhall'?.82:.92,kind==='ribhall'?1.04:1.18));
  const L=r2(Math.max(6.6,(bays-1)*baySpan+1.6));
  const W=r2(Math.max(5.0,H*rng(seed,'cW',2.65,3.45)));
  const wh=r2(Math.max(H*1.05,rng(seed,'wh',1.55,2.35)));
  const rh=r2(Math.max(F.doorH+.95,H*1.35+.8,wh+rng(seed,'rise',2.2,3.4)));
  const hasAnnex=caste===2?u(seed,'mkWork',8)<.6:u(seed,'annex',8)<.35;
  const cx0=hasAnnex?r2(-chir*1.45):0;
  F.halls.push({id:'main',cx:cx0,cz:0,y:plinth,L,W,wallH:wh,ridgeH:rh,ribs:bays,
   past:r2(rng(seed,'past',.22,.48)),ext:r2(rng(seed,'ext',.36,.64))});
  if(hasAnnex){
   const ar=r2(rng(seed,'anR',1.95,2.45));
   F.cells.push({id:'annex',cx:r2(cx0+chir*(L/2+ar*.75)),cz:r2(.25),r:ar,h:r2(Math.max(2.6,ar*1.38)),lived:true,doorA:0,
    work:caste===2});
  }
  F.ribs=bays;
  F.clearH=r2(Math.max(H*1.28,rh*.72));
  return{lot:{w:r2(L+(hasAnnex?arSpan(F.cells):0)+5.0),d:r2(W+5.2)},frame:F};
 }
 function arSpan(cells){return cells.length?cells[0].r*1.8:0;}

 /* ---------------------------------------------------------------- style & slots */
 function styleOf(seed,standing,F,o){
  o=o||{};const M=STANDING_MENU[standing],greenOk=isGreenSite(o.site);
  const S={};
  S.site=o.site?String(o.site).toLowerCase():'rift';
  S.greenStone=greenOk&&standing==='inner'&&u(seed,'useGreen',1)<.75;
  S.chirality=F.chir>0?'cw':'ccw';
  S.turn=F.turn;
  S.count=F.ribs;
  S.lacquer=pickW(seed,'lacq',M.lacquer);
  S.wallMat=S.greenStone?(u(seed,'gwall',2)<.6?'cyclo':'stoneP'):pickW(seed,'wallMat',M.wallMat);
  S.roofSkin=S.greenStone&&u(seed,'groof',3)<.45?'basalt':pickW(seed,'roofSkin',M.roofSkin);
  S.ribMat=S.greenStone&&u(seed,'grib',4)<.45?'stoneP':pickW(seed,'ribMat',M.ribMat);
  S.door=pickW(seed,'door',M.door);
  S.vent=pickW(seed,'vent',M.vent);
  /* odd eye count (#2, tower >= 3) */
  if(F.kind==='tower')S.eyes=pickOdd(seed,'eyes',standing==='inner'?[3,5,7]:[3,5]);
  else if(standing==='outer')S.eyes=u(seed,'eye0',5)<.35?1:0;
  else if(standing==='middle')S.eyes=pickOdd(seed,'eyes',[1,3]);
  else S.eyes=pickOdd(seed,'eyes',[3,5]);
  S.flaw=irng(seed,'flaw',0,6);
  S.plinth=S.greenStone?'basaltPlinth':pickW(seed,'plinth',M.plinth);
  S.bask=F.kind==='terrace'?'baskBalcony':pickW(seed,'bask',M.bask);
  S.shade=pickW(seed,'shade',M.shade);
  S.top=F.kind==='whorl'||F.kind==='tower'?'topNone':F.kind==='terrace'?'baskPergola':pickW(seed,'top',M.top);
  S.orn=pickW(seed,'orn',M.orn);
  S.yard=pickW(seed,'yard',M.yard);
  return S;
 }

 function fill(seed,standing,F,S){
  const slots={};
  slots['F.0.0']=S.door;
  slots['F.vent.0']=S.vent;
  slots['F.vent.1']=S.eyes>0&&standing!=='outer'?'eyeOculus':S.vent;
  slots['B.vent.0']=S.vent==='eyeOculus'?'slitVent':S.vent;
  slots.roof=F.kind==='whorl'?'domeShell':F.kind==='vault'?'tuskVault':F.kind==='tower'?'twistCrown':F.kind==='terrace'?'slabTerrace':'ribRoof';
  slots['top.0']=S.top;
  slots.bask=S.bask;
  slots['shade.0']=S.shade;
  slots['orn.0']=S.orn;
  slots.plinth=S.plinth;
  slots['yard.0']=S.yard;
  return slots;
 }

 function needOf(H){
  const sh=PARTS[H.slots['shade.0']];
  return{front:r2((sh&&sh.proj||.8)+.4)};
 }

 function extraTris(H){
  const F=H.frame;
  return F.cells.length*950+F.halls.length*1400+(F.upper?1200:0)+F.courses*260+H.style.eyes*160;
 }

 /* ---------------------------------------------------------------- interiors (explicit physical rooms, 1-to-1 with hollow shells) */
 function circlePoly(r,n,cx,cz){
  const out=[];
  for(let i=0;i<n;i++){const a=i/n*Math.PI*2;out.push([r3(cx+Math.sin(a)*r),r3(cz+Math.cos(a)*r)]);}
  return out;
 }
 /* exact boundary point on circlePoly(r, n, cx, cz) along bearing a */
 function onRingAt(r,n,cx,cz,a){
  const step=Math.PI*2/n,da=(((a%step)+step)%step)-step/2,rad=r*Math.cos(step/2)/Math.cos(da);
  return[r3(cx+Math.sin(a)*rad),r3(cz+Math.cos(a)*rad)];
 }

 function interior(H){
  const F=H.frame,standing=H.wealth,wNum=standing==='outer'?.28:standing==='middle'?.54:.86;
  const rooms=[],dw=Math.min(1.8,F.doorW);
  const multiRoom=F.halls.length>1||F.cells.length>0||!!F.upper;
  const mainKind=(F.caste===4||F.caste===6)?'lz_garrison':(F.caste===5&&multiRoom)?'lz_eye':'lz_bask';

  if(F.kind==='whorl'){
   const lived=F.cells.filter(c=>c.lived);
   for(let i=0;i<lived.length;i++){
    const C=lived[i],rIn=r3(Math.max(1.15,C.r*.84)),last=i===lived.length-1;
    const poly=circlePoly(rIn,12,C.cx,C.cz),doors=[];
    if(last)doors.push({at:onRingAt(rIn,12,C.cx,C.cz,0),w:r3(Math.min(dw,rIn*1.1)),swing:'none',to:'street'});
    if(i>0){
     const P0=lived[i-1],a=Math.atan2(P0.cx-C.cx,P0.cz-C.cz);
     doors.push({at:onRingAt(rIn,12,C.cx,C.cz,a),w:.9,swing:'none',to:P0.id});
    }
    if(i<lived.length-1){
     const N0=lived[i+1],a=Math.atan2(N0.cx-C.cx,N0.cz-C.cz);
     doors.push({at:onRingAt(rIn,12,C.cx,C.cz,a),w:.9,swing:'none',to:N0.id});
    }
    rooms.push({id:C.id,kind:last?'lz_bask':'lz_store',poly,y:F.plinth,h:r3(Math.min(3.8,C.h*.82)),doors});
   }
  }else{
   const M0=F.halls[0];
   /* vault rotates -PI/2 so its width along x is M0.W and depth along z is M0.L */
   const wIn=r3(Math.max(2.6,(F.kind==='vault'?M0.W:M0.L)-.65));
   const dIn=r3(Math.max(2.6,(F.kind==='vault'?M0.L:M0.W)-.65));
   const hIn=r3(Math.min(4.6,Math.max(2.4,F.clearH)));
   rooms.push({
    id:M0.id,kind:mainKind,
    poly:rect(wIn,dIn,M0.cx,M0.cz),y:M0.y,h:hIn,level:0,
    doors:[{at:[r3(M0.cx),r3(M0.cz+dIn/2)],w:dw,swing:'none',to:'street'}]
   });
   /* if mainKind is lz_eye (Interpreter), add a sleeping/bask room in annex or second hall so residence holds! */
   if(F.halls[1]){
    const W1=F.halls[1],ww=r3(Math.max(2.4,W1.L-.6)),wd=r3(Math.max(2.4,W1.W-.6));
    const kind1=F.caste===2?'lz_work':F.caste===5?'lz_bask':'lz_store';
    rooms.push({
     id:W1.id,kind:kind1,poly:rect(ww,wd,W1.cx,W1.cz),y:W1.y,h:r3(Math.min(3.6,W1.wallH)),level:0,
     doors:[{at:[r3(W1.cx),r3(W1.cz-wd/2)],w:.95,swing:'none',to:'street'}]
    });
   }
   for(const C of F.cells){
    const rIn=r3(Math.max(1.25,C.r*.84)),poly=circlePoly(rIn,12,C.cx,C.cz);
    const cKind=C.work?'lz_work':F.caste===5?'lz_bask':'lz_store';
    rooms.push({
     id:C.id,kind:cKind,poly,y:F.plinth,h:r3(Math.min(3.6,C.h*.82)),level:0,
     doors:[{at:onRingAt(rIn,12,C.cx,C.cz,0),w:.95,swing:'none',to:'street'}]
    });
   }
   if(F.upper){
    const U=F.upper,uw=r3(Math.max(2.6,U.L-.6)),ud=r3(Math.max(2.6,U.W-.6));
    rooms.push({
     id:'upper',kind:'lz_bask',poly:rect(uw,ud,U.cx,U.cz),y:U.y,h:r3(Math.min(3.5,U.wallH)),level:1,
     doors:[{at:[r3(U.cx),r3(U.cz+ud/2)],w:r3(Math.min(1.4,doorW(F.caste))),swing:'none',to:'street'}]
    });
   }
  }

  return{
   key:'lz-mod-c'+F.caste+'@'+standing+'.'+H.seed,
   name:'Modular Lizardmen house (caste '+F.caste+', '+standing+', '+F.kind+')',
   set:'lizardmen',culture:'lizardmen',wealth:wNum,
   caste:F.caste,castes:F.castes.slice(),holds:Object.assign({},H.holds),
   agentRadius:r3(.2*F.H/1.75),
   types:F.castes.length>1||F.holdsTotal>7?['dwelling-multi']:['dwelling-single'],
   residence:true,house:true,units:1,
   lot:[H.lot.w,H.lot.d],
   bodies:[],rooms
  };
 }

 /* ---------------------------------------------------------------- rules */
 const RULES={
  'standing-menu':H=>{
   const o=[];
   for(const k in H.slots){
    const P=PARTS[H.slots[k]];
    if(!P)o.push(k+': unknown '+H.slots[k]);
    else{
     if(P.forbidden)o.push(k+': forbidden part '+H.slots[k]+' ('+P.forbidden+')');
     else if(P.wealth.indexOf(H.wealth)<0)o.push(k+': '+H.slots[k]+' not in '+H.wealth);
    }
   }
   return o;
  },
  'one-entrance-sized-for-all':H=>{
   const F=H.frame,maxC=Math.max.apply(null,F.castes),needH=doorH(maxC);
   const o=[];
   if(F.doorH+.001<needH)o.push('doorH '+F.doorH+' < max caste '+maxC+' doorH '+needH);
   const dPart=PARTS[H.slots['F.0.0']];
   if(!dPart||!dPart.openTri)o.push('street door must be single open triangle entrance (#3, #8)');
   return o;
  },
  'headroom-and-tail':H=>{
   const F=H.frame,minClear=+(F.H*1.22).toFixed(2);
   return F.clearH+.02<minClear?['clearH '+F.clearH+' < 1.22*H ('+minClear+')']:[];
  },
  'odd-counts-only':H=>{
   const F=H.frame,S=H.style,o=[];
   if(F.ribs%2===0)o.push('ribs/bays '+F.ribs+' is even');
   if(F.cells.length>1&&F.cells.length%2===0)o.push('whorl cell count '+F.cells.length+' is even');
   if(F.courses>0&&F.courses%2===0)o.push('tower courses '+F.courses+' is even');
   if(S.eyes>0&&S.eyes%2===0)o.push('eyes '+S.eyes+' is even');
   if(F.kind==='tower'&&S.eyes<3)o.push('tower has < 3 eyes ('+S.eyes+')');
   if(H.holdsTotal%2===0)o.push('total headcount '+H.holdsTotal+' is even');
   return o;
  },
  'non-orthogonal-lean':H=>{
   const L=H.frame.lean,vals=[L.front,L.back,L.left,L.right];
   if(!vals.some(v=>v>0)||!vals.some(v=>v<0))return['walls must lean both in and out'];
   if(H.frame.turn!==75&&H.frame.turn!==105)return['turn must be 75 or 105'];
   return[];
  },
  'green-stone-sites-only':H=>{
   const S=H.style,usesGreen=S.wallMat==='cyclo'||S.wallMat==='stoneP'||S.wallMat==='basalt'||
    S.roofSkin==='basalt'||S.ribMat==='stoneP'||H.slots.plinth==='basaltPlinth';
   if(usesGreen&&!isGreenSite(S.site))return['green basalt stone used on non-basalt site '+S.site+' (#5)'];
   return[];
  },
  'unglazed-and-high-vents':H=>{
   const o=[];
   for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.glass)o.push(k+' uses glass (#7)');}
   if(H.ventSill!=null&&H.ventSill<H.frame.H*.9-.02)o.push('vent sill '+H.ventSill+' < 0.9*H');
   return o;
  },
  'ectotherm-bask-and-rain':H=>{
   const o=[],bp=PARTS[H.slots.bask],sh=PARTS[H.slots['shade.0']];
   if(!bp||!bp.bask)o.push('missing sun-facing basking slot (#6)');
   if(!sh||sh.overhang<.5)o.push('entrance lacks >= 0.5 m rain/sun shade');
   if(H.frame.plinth<.3)o.push('plinth '+H.frame.plinth+' < 0.3 m rain floor');
   return o;
  },
  'caste-stairs-no-big-ladders':H=>{
   const U=H.frame.upper;if(!U)return[];
   const o=[];
   if(U.ladder&&H.frame.maxCaste>=5)o.push('ladder forbidden for caste 5/6');
   if(U.riser>H.frame.H*.1+.005)o.push('stair riser '+U.riser+' > 0.1*H');
   if(U.tread+.005<H.frame.H*.17)o.push('stair tread '+U.tread+' < 0.17*H');
   return o;
  },
  'work-keeps-bask':H=>{
   const kinds=(H.interior&&H.interior.rooms||[]).map(r=>r.kind);
   if(kinds.indexOf('lz_work')>=0&&kinds.indexOf('lz_bask')<0&&kinds.indexOf('lz_garrison')<0)
    return['workroom house lacks sleeping/basking hall'];
   return[];
  },
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const BASE=KMH.create({
  name:'LMOD',idPrefix:'lmod-',defaultWealth:'middle',
  parts:PARTS,wealth:STANDING_MENU,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior:null,rules:RULES,
  signature:H=>{
   const F=H.frame,S=H.style;
   const sk=Object.keys(H.slots).sort().map(k=>k+':'+H.slots[k]).join(',');
   const dim=F.halls[0]?(F.halls[0].L+'x'+F.halls[0].W):(F.cells.length+'c'+F.cells[F.cells.length-1].r);
   return[H.standing,F.caste,F.castes.join('+'),F.kind,dim,S.chirality,S.wallMat,S.roofSkin,S.lacquer,S.eyes,sk].join('|');
  }
 });

 function enrich(H,o){
  const F=H.frame;
  H.caste=F.caste;
  H.standing=H.wealth;
  H.wealthTag=STANDING_TO_WEALTH[H.standing]||'middle';
  /* compute odd holds map */
  const totalHeads=pickOdd(H.seed,'heads',H.standing==='outer'?[5,7,9,11]:[5,7,9,11,13,15]);
  const holds={};
  if(F.castes.length===1)holds[F.caste]=totalHeads;
  else{const nSec=totalHeads>=9?3:1;holds[F.caste]=totalHeads-nSec;holds[F.castes[1]]=nSec;}
  H.holds=holds;H.holdsTotal=totalHeads;
  H.ventSill=r2(Math.max(F.H*.95,(F.halls[0]?F.halls[0].wallH*.62:F.H*1.0)));
  H.interior=interior(H);
  return H;
 }

 const house0=BASE.house,edit0=BASE.edit;
 BASE.house=function(o){
  o=o||{};
  const st=WEALTH_TO_STANDING[o.standing||o.wealth||'middle']||'middle';
  const H=house0.call(BASE,Object.assign({},o,{wealth:st}));
  return enrich(H,o);
 };
 BASE.edit=function(H,d){
  const N=edit0.call(BASE,H,d);
  N.caste=H.caste;N.standing=H.standing;N.wealthTag=H.wealthTag;
  N.holds=Object.assign({},H.holds);N.holdsTotal=H.holdsTotal;
  N.ventSill=d.ventSill!=null?d.ventSill:H.ventSill;
  N.interior=interior(N);
  return N;
 };
 BASE.CASTE_H=CASTE_H;BASE.DW=DW;BASE.doorH=doorH;BASE.doorW=doorW;
 BASE.STANDINGS=STANDINGS;BASE.GREEN_STONE_SITES=GREEN_STONE_SITES;BASE.isGreenSite=isGreenSite;
 return BASE;
})();
if(typeof module!=='undefined')module.exports=LMOD;
