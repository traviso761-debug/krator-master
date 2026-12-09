// prefix: et
/* ================================================================= ETERNIAN: the comb house, the record (ETCOMB)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM, no || numeric defaults.
   Fulcrum's dense dwelling (settlements/fulcrum/PLAN.md sections 6 and 8): six houses in a hexagonal ring round a light
   court, on a flower of seven 12 m lots, party walls between them, one gate through the ring. A house is a wing: a trapezoid
   between the street face and the court face, three storeys, a flight a storey against its party wall. Its ground floor is a
   shop, a workroom or a dwelling (the gate's wing holds the gate hall); each storey over it is a household; its roof is a
   tiled loft, a drying roof or a roof garden.
   Two dresses on KMODHOUSE's wealth axis: `common` (cast block below, lime above, grey tile) and `poor` (silt brick, reed).

     ETCOMB.house({seed, wealth: 'common' | 'poor', id, world})
     ETCOMB.validate(H), ETCOMB.edit(H, {slot, part}), ETCOMB.signature(H)
     ETCOMB.roomsOf(H)   every room: {wing, storey, y, use: 'gate' | 'shop' | 'workroom' | 'dwelling', households}
   Slots: gate, court, upper, ground.0 .. ground.5, roof.0 .. roof.5 (a wing by its number; wing 0 holds the gate). */
const ETCOMB=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{pickW,rng,r2,r3}=KMH;
 const AP=Math.cos(Math.PI/6);
 const FLOWER_R=16;   /* a ring this wide (corner to centre) still stands on a flower of seven 12 m lots */
 const WINGS=6;

 const PARTS={
  gate_bronze:{slot:'gate',tris:700,wealth:['common']},
  gate_plank:{slot:'gate',tris:500,wealth:['common','poor']},
  court_well:{slot:'court',tris:500,wealth:['common','poor']},
  court_tree:{slot:'court',tris:300,wealth:['common','poor']},
  court_basin:{slot:'court',tris:400,wealth:['common']},
  upper_steel:{slot:'upper',tris:2400,wealth:['common']},
  upper_shutters:{slot:'upper',tris:2000,wealth:['common','poor']},
  ground_gate:{slot:'ground',tris:500,wealth:['common','poor']},
  ground_shop:{slot:'ground',tris:700,wealth:['common','poor']},
  ground_workroom:{slot:'ground',tris:600,wealth:['common','poor']},
  ground_dwelling:{slot:'ground',tris:500,wealth:['common','poor']},
  roof_loft:{slot:'roof',tris:500,wealth:['common','poor']},
  roof_rack:{slot:'roof',tris:600,wealth:['common','poor']},
  roof_garden:{slot:'roof',tris:700,wealth:['common']}
 };
 const WEALTH={
  common:{frame:[['ring',1]],gate:[['gate_bronze',55],['gate_plank',45]],court:[['court_well',40],['court_tree',35],['court_basin',25]],
   upper:[['upper_shutters',60],['upper_steel',40]],ground:[['ground_shop',45],['ground_workroom',30],['ground_dwelling',25]],
   roof:[['roof_loft',55],['roof_rack',25],['roof_garden',20]]},
  poor:{frame:[['ring',1]],gate:[['gate_plank',1]],court:[['court_well',65],['court_tree',35]],
   upper:[['upper_shutters',1]],ground:[['ground_dwelling',50],['ground_workroom',30],['ground_shop',20]],
   roof:[['roof_loft',50],['roof_rack',50]]}
 };
 const FRAME_TRIS={common:9000,poor:8000};   /* the ring's walls, party walls, floors and flights */

 function frameOf(seed,wealth,kind){
  const Ro=wealth==='poor'?r2(rng(seed,'Ro',13.4,14.0)):r2(rng(seed,'Ro',14.2,14.6)),Rc=r2(rng(seed,'Rc',5.0,5.6));
  const plinth=.3,gsh=wealth==='poor'?3.0:3.3,sh=wealth==='poor'?2.7:2.9,storeys=3;
  const top=r2(plinth+gsh+(storeys-1)*sh),roofH=r2(rng(seed,'roof',2.3,2.8)),height=r2(top+roofH+1.0);
  const F={kind,storeys,wings:WINGS,Ro,Rc,plinth,gsh,sh,top,roofH,height,gate:0,
   depth:r2((Ro-Rc)*AP),door:{w:wealth==='poor'?1.8:2.2,h:2.8}};
  return{lot:{w:r2(2*Ro+1),d:r2(2*Ro*AP+2),h:height},frame:F};
 }
 function styleOf(seed,wealth){
  return wealth==='poor'
   ?{mk:'silt',upMk:'silt',roofMk:pickW(seed,'roofMk',[['reed',60],['tile',40]])}
   :{mk:pickW(seed,'mk',[['block',70],['brick',30]]),upMk:pickW(seed,'upMk',[['lime',75],['brick',25]]),roofMk:pickW(seed,'roofMk',[['tile',80],['celadon',20]])};
 }
 function fill(seed,wealth,F){
  const M=WEALTH[wealth],S={};
  S.gate=pickW(seed,'gate',M.gate);S.court=pickW(seed,'court',M.court);S.upper=pickW(seed,'upper',M.upper);
  for(let k=0;k<F.wings;k++){S['ground.'+k]=k===F.gate?'ground_gate':pickW(seed,'ground.'+k,M.ground);S['roof.'+k]=pickW(seed,'roof.'+k,M.roof);}
  return S;
 }
 /* the rooms, a wing at a time from the ground up */
 function roomsOf(H){
  const F=H.frame,out=[];
  for(let k=0;k<F.wings;k++)for(let s=0;s<F.storeys;s++){
   const use=s>0?'dwelling':H.slots['ground.'+k].replace('ground_','');
   out.push({wing:k,storey:s,y:r3(F.plinth+(s?F.gsh+(s-1)*F.sh:0)),use,households:use==='dwelling'?1:0});}
  return out;
 }
 function needOf(H){
  const F=H.frame,rooms=roomsOf(H),hh=rooms.reduce((n,r)=>n+r.households,0);
  const shops=rooms.filter(r=>r.use==='shop').length,works=rooms.filter(r=>r.use==='workroom').length;
  /* a wing's floor: the trapezoid between the street face and the court face */
  const floor=(F.Ro+F.Rc)/2*F.depth;
  return{storeys:F.storeys,height:F.height,R:F.Ro,households:hh,people:hh*(H.wealth==='poor'?6:5),jobs:shops*2+works*4,
   shops,workrooms:works,floorM2:Math.round(floor),courtM2:Math.round(1.5*Math.sqrt(3)*F.Rc*F.Rc)};
 }
 const interior=H=>({format:'et-comb-rooms',rooms:roomsOf(H)});
 const RULES={
  'the ring stands on a flower of seven lots':H=>H.frame.Ro<=FLOWER_R?[]:['the ring is '+H.frame.Ro+' m to its corner, over '+FLOWER_R+' m'],
  'the court lets light in':H=>H.frame.Rc>=4.5&&H.frame.Rc*2*AP>=H.frame.top*.6?[]:['a court '+r2(H.frame.Rc*2*AP)+' m across under walls of '+H.frame.top+' m'],
  'a wing is deep enough for a room and a flight':H=>H.frame.depth>=6.5?[]:['a wing '+H.frame.depth+' m deep'],
  'one gate, in its own wing':H=>{const g=[];for(let k=0;k<H.frame.wings;k++)if(H.slots['ground.'+k]==='ground_gate')g.push(k);
   return g.length===1&&g[0]===H.frame.gate?[]:['the gate hall is in wing '+(g.length?g.join(' and '):'none')+', the gate in wing '+H.frame.gate];},
  'every wing has a ground floor and a roof':H=>{const bad=[];for(let k=0;k<H.frame.wings;k++){if(!H.slots['ground.'+k])bad.push('wing '+k+' has no ground floor');if(!H.slots['roof.'+k])bad.push('wing '+k+' has no roof');}return bad;},
  'every slot holds a part of its own slot and dress':H=>{const bad=[];for(const k in H.slots){const p=PARTS[H.slots[k]],sl=k.replace(/\.\d+$/,'');
   if(!p)bad.push(k+': no part '+H.slots[k]);else if(p.slot!==sl)bad.push(k+': '+H.slots[k]+' is a '+p.slot+' part');
   else if(p.wealth.indexOf(H.wealth)<0)bad.push(k+': '+H.slots[k]+' is not for a '+H.wealth+' comb house');}return bad;},
  'the roof is under five storeys':H=>H.frame.height<=17?[]:['the ridge stands '+H.frame.height+' m']
 };
 const E=KMH.create({name:'ETCOMB',idPrefix:'etcomb-',kitId:'eternian',defaultWealth:'common',
  parts:PARTS,wealth:WEALTH,frameTris:FRAME_TRIS,frameOf,styleOf,fill,needOf,interior,rules:RULES});
 E.DRESSES=['common','poor'];E.roomsOf=roomsOf;E.FLOWER_R=FLOWER_R;E.WINGS=WINGS;
 return E;
})();
if(typeof module!=='undefined')module.exports=ETCOMB;
