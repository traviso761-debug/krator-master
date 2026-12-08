// prefix: et
/* ================================================================= ETERNIAN: the towers, the record (ETTOWER)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM, no || numeric defaults.
   Fulcrum's low-rise skyscrapers (settlements/fulcrum/PLAN.md sections 6 and 8; the owner, 2026-12-08: "a few lower rise
   skyscrapers ... accessory govt buildings or suites of the favored human caste"). Three programmes on one hexagonal shaft:
     suite    the suite tower of the Favored, the Dutiful, the Preceptors: one suite a floor, or three; 9 to 16 storeys.
              The higher the floor, the higher the grade (the owner, 2026-12-08), as the Heirs' suites are ranked in the Sanctum
     bureau   accessory government: two shafts joined by a record bar; 8 to 12 storeys
     stack    the Registry's stack tower: a windowless shaft of paper with alabaster seams; 8 to 10 storeys
   KMODHOUSE's wealth axis carries the programme here (as kits/iziz-ancient carries its scale tier on it).
   A tower is a frame (plinth, a podium of two storeys, the shaft in bands that step back, a crown), a style, and one part a
   slot: podium, door, flutes, band.0 .. band.2 (the shaft between setbacks), terrace.0 / terrace.1 (a setback's ledge),
   crown, bridge. An edit is a delta by slot id. The floors (their level, radius, use and grade) are plain data in
   H.interior, for the city's census and the sim's beds and jobs.

     ETTOWER.house({seed, wealth: 'suite' | 'bureau' | 'stack', storeys, capH, id, world})
     ETTOWER.validate(H), ETTOWER.edit(H, {slot, part}), ETTOWER.signature(H)
     ETTOWER.CAP_H   the tallest a human roof may stand (62 m until the Sanctum's podium parapet is read: PLAN.md step F2) */
const ETTOWER=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{pickW,rng,r2,r3}=KMH;
 const AP=Math.cos(Math.PI/6);
 const CAP_H=62;
 const RANGE={suite:[9,16],bureau:[8,12],stack:[8,10]};
 const FLOWER_R=16;   /* a podium this wide (corner to centre) still stands on a flower of seven 12 m lots */

 /* the catalogue: a part's slot, its triangles (an estimate the sheet's budget reads) and the programmes that may take it */
 const PARTS={
  podium_arcade:{slot:'podium',tris:2600,wealth:['suite','bureau']},
  podium_hall:{slot:'podium',tris:2200,wealth:['bureau','suite']},
  podium_blind:{slot:'podium',tris:900,wealth:['stack']},
  door_gold:{slot:'door',tris:900,wealth:['suite']},
  door_bronze:{slot:'door',tris:900,wealth:['suite','bureau','stack']},
  flutes_reeds:{slot:'flutes',tris:1400,wealth:['suite','bureau']},
  flutes_piers:{slot:'flutes',tris:500,wealth:['suite','bureau','stack']},
  band_suite_one:{slot:'band',tris:1800,wealth:['suite']},
  band_suite_three:{slot:'band',tris:2400,wealth:['suite']},
  band_office:{slot:'band',tris:2600,wealth:['bureau']},
  band_stack:{slot:'band',tris:700,wealth:['stack']},
  terrace_planted:{slot:'terrace',tris:900,wealth:['suite']},
  terrace_paved:{slot:'terrace',tris:500,wealth:['suite','bureau']},
  crown_stepped:{slot:'crown',tris:1200,wealth:['suite','bureau','stack']},
  crown_lantern:{slot:'crown',tris:1500,wealth:['suite','bureau']},
  crown_garden:{slot:'crown',tris:1700,wealth:['suite']},
  crown_ogee:{slot:'crown',tris:1300,wealth:['suite']},
  bridge_none:{slot:'bridge',tris:0,wealth:['suite','bureau','stack']},
  bridge_stub:{slot:'bridge',tris:700,wealth:['suite']}
 };
 const WEALTH={
  suite:{frame:[['shaft',1]],podium:[['podium_arcade',70],['podium_hall',30]],door:[['door_gold',60],['door_bronze',40]],
   flutes:[['flutes_reeds',75],['flutes_piers',25]],band:[['band_suite_one',55],['band_suite_three',45]],
   terrace:[['terrace_planted',60],['terrace_paved',40]],crown:[['crown_stepped',35],['crown_lantern',25],['crown_garden',25],['crown_ogee',15]],
   bridge:[['bridge_none',70],['bridge_stub',30]]},
  bureau:{frame:[['twin',1]],podium:[['podium_hall',70],['podium_arcade',30]],door:[['door_bronze',1]],
   flutes:[['flutes_piers',60],['flutes_reeds',40]],band:[['band_office',1]],terrace:[['terrace_paved',1]],
   crown:[['crown_stepped',60],['crown_lantern',40]],bridge:[['bridge_none',1]]},
  stack:{frame:[['stack',1]],podium:[['podium_blind',1]],door:[['door_bronze',1]],flutes:[['flutes_piers',1]],
   band:[['band_stack',1]],terrace:[['terrace_paved',1]],crown:[['crown_stepped',1]],bridge:[['bridge_none',1]]}
 };
 const FRAME_TRIS={suite:2200,bureau:3400,stack:1100};   /* a storey's walls, piers, floor and flight */

 function frameOf(seed,wealth,kind,o){
  o=o||{};
  const rg=RANGE[wealth],n=o.storeys==null?Math.min(rg[1],Math.floor(rng(seed,'n',rg[0],rg[1]+1))):Math.max(rg[0],Math.min(rg[1],o.storeys|0));
  const plinth=r2(rng(seed,'G',.8,1.0)),podSh=3.8,sh=wealth==='suite'?3.4:wealth==='bureau'?3.2:2.8;
  /* the shaft's radius grows with its height: a taller tower stands on a wider foot */
  const t=(n-rg[0])/Math.max(1,rg[1]-rg[0]);
  const R=wealth==='suite'?r2(9+3*t):wealth==='bureau'?r2(7.6+1.2*t):r2(7.6+.6*t);
  const shaftN=n-2,podR=r2(R+(wealth==='stack'?1.0:1.8));
  /* the bands: storeys (counted from the podium's top) at which the shaft steps back, and each band's radius */
  let bands;
  if(wealth==='suite'){const a=Math.max(2,Math.round(shaftN*.55)),b=Math.max(a+1,Math.round(shaftN*.82));
   bands=[{from:0,to:a,R},{from:a,to:b,R:r2(R-1.1)},{from:b,to:shaftN,R:r2(R-2.2)}];}
  else if(wealth==='bureau'){const a=Math.max(2,Math.round(shaftN*.7));
   bands=[{from:0,to:a,R},{from:a,to:shaftN,R:r2(R-.9)}];}
  else bands=[{from:0,to:shaftN,R}];
  bands=bands.filter(b=>b.to>b.from);
  const crownH=r2(rng(seed,'crown',3.6,4.6)),top=r2(plinth+2*podSh+shaftN*sh),height=r2(top+crownH);
  const gap=wealth==='bureau'?5:0,dz=wealth==='bureau'?r2(R*AP+gap/2):0;
  const F={kind,programme:wealth,storeys:n,plinth,podSh,sh,R,podR,bands,shaftN,crownH,top,height,capH:o.capH==null?CAP_H:o.capH,
   twin:wealth==='bureau'?{dz,gap,barW:5,barTo:bands[0].to}:null,
   door:{face:1,w:wealth==='stack'?1.4:1.8,h:2.9}};
  const w=r2(2*podR+1),d=r2(2*(dz+podR*AP)+3.2);
  return{lot:{w,d:wealth==='bureau'?d:w,h:height},frame:F};
 }
 function styleOf(seed,wealth){
  return{
   mk:wealth==='stack'?'block':pickW(seed,'mk',[['brick',55],['block',45]]),
   upMk:wealth==='stack'?'lime':pickW(seed,'upMk',[['lime',65],['brick',35]]),
   roofMk:pickW(seed,'roofMk',[['celadon',50],['verdigris',30],['tile',20]]),
   metal:wealth==='suite'?pickW(seed,'metal',[['gold',50],['bronze',30],['silver',20]]):'bronze'
  };
 }
 function fill(seed,wealth,F){
  const M=WEALTH[wealth],S={};
  S.podium=pickW(seed,'podium',M.podium);S.door=pickW(seed,'door',M.door);S.flutes=pickW(seed,'flutes',M.flutes);
  F.bands.forEach((b,i)=>{S['band.'+i]=pickW(seed,'band.'+i,M.band);});
  for(let i=1;i<F.bands.length;i++)S['terrace.'+(i-1)]=pickW(seed,'terrace.'+(i-1),M.terrace);
  S.crown=pickW(seed,'crown',M.crown);S.bridge=F.bands.length>1?pickW(seed,'bridge',M.bridge):'bridge_none';
  return S;
 }
 /* the floors, from the ground up: the podium's two, then the shaft's. A suite band of three a floor holds three households */
 function floorsOf(H){
  const F=H.frame,out=[];let grade=0;
  for(let s=0;s<2;s++)out.push({storey:s,y:r3(F.plinth+s*F.podSh),R:F.podR,use:s===0?'hall':(F.programme==='stack'?'reading':'office'),suites:0,grade:0});
  F.bands.forEach((b,i)=>{const part=H.slots['band.'+i];
   for(let k=b.from;k<b.to;k++){const use=part==='band_office'?'office':part==='band_stack'?'stack':'suite';
    if(use==='suite')grade++;
    out.push({storey:2+k,y:r3(F.plinth+2*F.podSh+k*F.sh),R:b.R,use,suites:use==='suite'?(part==='band_suite_three'?3:1):0,grade:use==='suite'?grade:0});}});
  return out;
 }
 function needOf(H){
  const fl=floorsOf(H),area=R=>1.5*Math.sqrt(3)*R*R,twin=H.frame.twin?2:1;
  const suites=fl.reduce((s,f)=>s+f.suites,0),office=fl.filter(f=>f.use==='office').reduce((s,f)=>s+area(f.R),0)*twin;
  const stack=fl.filter(f=>f.use==='stack').reduce((s,f)=>s+area(f.R),0);
  return{storeys:H.frame.storeys,height:H.frame.height,R:H.frame.podR,suites,
   /* a suite of one a floor is a household and its servants; of three, a household each */
   people:fl.reduce((s,f)=>s+(f.suites===1?7:f.suites*4),0),jobs:Math.round(office/14)+(H.wealth==='stack'?12:0)+(suites?4:0),
   stackM2:Math.round(stack)};
 }
 const interior=H=>({format:'et-tower-floors',floors:floorsOf(H)});
 const RULES={
  'the height is under the cap':H=>H.frame.height<=H.frame.capH?[]:['the roof stands '+H.frame.height+' m, over the cap of '+H.frame.capH+' m'],
  'the storeys are in the programme\'s range':H=>{const rg=RANGE[H.wealth];return H.frame.storeys>=rg[0]&&H.frame.storeys<=rg[1]?[]:[H.frame.storeys+' storeys outside '+rg.join(' to ')];},
  'the shaft steps back, never out':H=>{const b=H.frame.bands,bad=[];for(let i=1;i<b.length;i++)if(!(b[i].R<b[i-1].R))bad.push('band '+i+' is not narrower than the one below');
   if(b[b.length-1].R<5.2)bad.push('the top band is under 5.2 m: no room for a flight and a room');return bad;},
  'the podium stands on a flower of seven lots':H=>H.frame.podR<=FLOWER_R?[]:['podium radius '+H.frame.podR+' m over '+FLOWER_R+' m'],
  'every slot holds a part of its own slot and programme':H=>{const bad=[];for(const k in H.slots){const p=PARTS[H.slots[k]],sl=k.replace(/\.\d+$/,'');
   if(!p)bad.push(k+': no part '+H.slots[k]);else if(p.slot!==sl)bad.push(k+': '+H.slots[k]+' is a '+p.slot+' part');
   else if(p.wealth.indexOf(H.wealth)<0)bad.push(k+': '+H.slots[k]+' is not for a '+H.wealth+' tower');}return bad;},
  'a suite\'s grade rises with its floor':H=>{const f=floorsOf(H).filter(x=>x.use==='suite'),bad=[];
   for(let i=1;i<f.length;i++)if(!(f[i].grade>f[i-1].grade&&f[i].y>f[i-1].y))bad.push('storey '+f[i].storey+' does not outrank the one below');return bad;},
  'a stack has no windows':H=>H.wealth!=='stack'?[]:Object.keys(H.slots).filter(k=>/^band\./.test(k)&&H.slots[k]!=='band_stack').map(k=>k+' is glazed')
 };
 const E=KMH.create({name:'ETTOWER',idPrefix:'ettower-',kitId:'eternian',defaultWealth:'suite',
  parts:PARTS,wealth:WEALTH,frameTris:FRAME_TRIS,frameOf,styleOf,fill,needOf,interior,rules:RULES});
 E.CAP_H=CAP_H;E.RANGE=RANGE;E.PROGRAMMES=['suite','bureau','stack'];E.floorsOf=floorsOf;E.FLOWER_R=FLOWER_R;
 return E;
})();
if(typeof module!=='undefined')module.exports=ETTOWER;
