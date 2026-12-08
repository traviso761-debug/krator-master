// prefix: et
/* ================================================================= ETERNIAN: the comb granary, the record (ETGRAN)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM, no || numeric defaults.
   Fulcrum's bulk store (settlements/fulcrum/PLAN.md sections 8 and 12; the owner, 2026-12-08: "store goods to support its
   massive population"): seven hexagonal bins in a honeycomb, their walls shared, on piers over a discharge floor where
   barrows and carts load from the hoppers; a head house over the middle bin, fed by an elevator leg from the quay; chutes
   from the head house to the six bins round it. It stands on a flower of seven 12 m lots.
   A bin's holding is real (godot/krator/CARGO.md): its inner hexagon times its fill height, and the hopper under it, in
   cubic metres; times the good's bulk density in tonnes. Nothing is stored that a bin drawn here does not hold.

     ETGRAN.house({seed, wealth: 'state' | 'ward', id, world})   state: the Granary Office's; ward: a ward's own, lower
     ETGRAN.binsOf(H)            [{bin, x, z, R, y0, y1, m3}]: each bin's place in the building's frame and its volume
     ETGRAN.holds(H, kgM3)       tonnes the granary holds of a good of that bulk density (default GRAIN_KG_M3)
     ETGRAN.validate(H), ETGRAN.edit(H, {slot, part}), ETGRAN.signature(H)
   Slots: bins (the walls' make), head, leg, floor (the discharge floor: open, or screened with timber). */
const ETGRAN=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{pickW,rng,r2,r3}=KMH;
 const AP=Math.cos(Math.PI/6);
 const FLOWER_R=16,BINS=7;
 const GRAIN_KG_M3=770;   /* threshed wheat in bulk; the sim's good density replaces it (holds(H, kgM3)) */

 const PARTS={
  bins_block:{slot:'bins',tris:900,wealth:['state','ward']},
  bins_brick:{slot:'bins',tris:900,wealth:['state','ward']},
  head_lantern:{slot:'head',tris:900,wealth:['state']},
  head_plain:{slot:'head',tris:500,wealth:['state','ward']},
  leg_bronze:{slot:'leg',tris:500,wealth:['state']},
  leg_timber:{slot:'leg',tris:500,wealth:['state','ward']},
  floor_open:{slot:'floor',tris:300,wealth:['state','ward']},
  floor_screened:{slot:'floor',tris:900,wealth:['state','ward']}
 };
 const WEALTH={
  state:{frame:[['honeycomb',1]],bins:[['bins_block',65],['bins_brick',35]],head:[['head_lantern',60],['head_plain',40]],
   leg:[['leg_bronze',55],['leg_timber',45]],floor:[['floor_open',55],['floor_screened',45]]},
  ward:{frame:[['honeycomb',1]],bins:[['bins_brick',60],['bins_block',40]],head:[['head_plain',1]],
   leg:[['leg_timber',1]],floor:[['floor_open',50],['floor_screened',50]]}
 };
 const FRAME_TRIS={state:5200,ward:4800};

 function frameOf(seed,wealth,kind){
  const Rb=wealth==='ward'?r2(rng(seed,'Rb',4.4,4.7)):r2(rng(seed,'Rb',4.8,5.0));
  const plinth=.4,clear=r2(rng(seed,'clear',3.2,3.5)),hop=1.4,binH=wealth==='ward'?r2(rng(seed,'binH',5.6,6.2)):r2(rng(seed,'binH',7.0,7.6));
  const yb=r2(plinth+clear),yt=r2(yb+binH),headH=r2(rng(seed,'head',3.4,4.0)),height=r2(yt+headH+2.4);
  const pitch=r2(2*Rb*AP),outer=r2(Math.sqrt(pitch*pitch+Rb*Rb+2*pitch*Rb*AP));
  const F={kind,bins:BINS,Rb,wall:.3,plinth,clear,hop,binH,yb,yt,headH,height,pitch,outer,freeboard:.6,
   leg:{x:0,z:r2(pitch+Rb*AP+.5),w:.9}};
  return{lot:{w:r2(2*(pitch*AP+Rb)+1),d:r2(2*(pitch+Rb*AP)+2.4),h:height},frame:F};
 }
 const styleOf=(seed,wealth)=>({roofMk:wealth==='state'?pickW(seed,'roofMk',[['celadon',45],['tile',35],['verdigris',20]]):'tile'});
 function fill(seed,wealth){
  const M=WEALTH[wealth];
  return{bins:pickW(seed,'bins',M.bins),head:pickW(seed,'head',M.head),leg:pickW(seed,'leg',M.leg),floor:pickW(seed,'floor',M.floor)};
 }
 /* the bins: the middle one and six round it, a face apart (their walls are one wall) */
 function binsOf(H){
  const F=H.frame,Ri=F.Rb-F.wall,area=1.5*Math.sqrt(3)*Ri*Ri,out=[];
  const m3=r2(area*(F.binH-F.freeboard)+area*F.hop/3);
  for(let i=0;i<F.bins;i++){const a=Math.PI/6+(i-1)*Math.PI/3,d=i?F.pitch:0;
   out.push({bin:i,x:r3(d*Math.cos(a)),z:r3(d*Math.sin(a)),R:F.Rb,y0:F.yb,y1:F.yt,m3});}
  return out;
 }
 const holds=(H,kgM3)=>Math.floor(binsOf(H).reduce((s,b)=>s+b.m3,0)*(kgM3==null?GRAIN_KG_M3:kgM3)/1000);
 function needOf(H){
  const b=binsOf(H);
  return{height:H.frame.height,R:H.frame.outer,bins:b.length,binM3:b[0].m3,storeM3:r2(b.reduce((s,x)=>s+x.m3,0)),grainT:holds(H),
   people:0,jobs:H.wealth==='state'?14:8};
 }
 const interior=H=>({format:'et-granary-bins',bins:binsOf(H)});
 const RULES={
  'the honeycomb stands on a flower of seven lots':H=>H.frame.outer<=FLOWER_R?[]:['the honeycomb is '+H.frame.outer+' m to its corner, over '+FLOWER_R+' m'],
  'the bins touch face to face':H=>Math.abs(H.frame.pitch-2*H.frame.Rb*AP)<.02?[]:['bins '+H.frame.pitch+' m apart, their faces '+r2(2*H.frame.Rb*AP)+' m'],
  'a cart passes under the hoppers':H=>H.frame.clear-H.frame.hop>=1.8?[]:['the spouts hang '+r2(H.frame.clear-H.frame.hop)+' m over the floor'],
  'a bin is filled to its freeboard, no higher':H=>{const Ri=H.frame.Rb-H.frame.wall,cap=1.5*Math.sqrt(3)*Ri*Ri*(H.frame.binH+H.frame.hop/3);
   return binsOf(H).every(b=>b.m3>0&&b.m3<cap)?[]:['a bin is said to hold more than its walls enclose'];},
  'the roof is under 20 m':H=>H.frame.height<=20?[]:['the head house stands '+H.frame.height+' m'],
  'every slot holds a part of its own slot and owner':H=>{const bad=[];for(const k in H.slots){const p=PARTS[H.slots[k]];
   if(!p)bad.push(k+': no part '+H.slots[k]);else if(p.slot!==k)bad.push(k+': '+H.slots[k]+' is a '+p.slot+' part');
   else if(p.wealth.indexOf(H.wealth)<0)bad.push(k+': '+H.slots[k]+' is not for a '+H.wealth+' granary');}return bad;}
 };
 const E=KMH.create({name:'ETGRAN',idPrefix:'etgran-',kitId:'eternian',defaultWealth:'state',
  parts:PARTS,wealth:WEALTH,frameTris:FRAME_TRIS,frameOf,styleOf,fill,needOf,interior,rules:RULES});
 E.OWNERS=['state','ward'];E.binsOf=binsOf;E.holds=holds;E.FLOWER_R=FLOWER_R;E.GRAIN_KG_M3=GRAIN_KG_M3;
 return E;
})();
if(typeof module!=='undefined')module.exports=ETGRAN;
