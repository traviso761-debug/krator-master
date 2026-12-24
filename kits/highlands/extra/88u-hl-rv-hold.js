/* ================================================================= RED-CHALK REIVERS: the hold and the lie-up (88u, RVHOLD)
   [G data]: plain records; no three.js, no DOM. kits/highlands/PLAN-REIVERS.md steps R3 and R5.
   RVHOLD.hold(o) fills the shared outlaw HQ programme (core/camp/52-camp-outlaw-hq.js, KCAMP.outlawHQ; the contract is
   core/camp/PLAN-OUTLAW-HQ.md) with the Reivers' pieces and lays them along a gorge: the mouth at x = 0, the head at +x,
   the road on z = 0, the cliffs at z = +-(width / 2). The programme's order is kept (gate and tribute at the mouth, the fence
   outside it, the calm slots, the beds, the boss and the vault toward the head, the foundry past the fire gap), every slot
   is written back with the stretch of spine its pieces take, and KCAMP.outlawHQ.validate checks the result.
     o = {id, world, stage, seed}: stage foothold | established | surge | bought-back | shattered
     -> {id, stage, hq (the programme, its slots laid), items [{id, slot, type: 'house'|'piece', wealth?, role?, kind?, o?,
         x, y, z, ry, lot:{w, d}}], gorge {len, width, cliff}, members, tallies, store [{good, kg, n, container}], faults}
   RVHOLD.lieUp(o) -> {id, stage, census, items, faults}: a sub-camp of 12 to 30 (the KCAMP.CULTURES.reivers row's band),
   pitched on its own ground in the same frame: tents, a picket line, a fire, a yield cairn on the road leg, two or three
   lookout cairns; a lie-up that has stood a season (o.visit >= 2) adds a shieling.
   Houses are RVMOD records (88p) by {wealth, seed, stage, role}; pieces are RVCODE pieces (88s) by {kind, seed, o}. */
const RVHOLD=(function(){
 'use strict';
 const NB=typeof NBHULK!=='undefined'?NBHULK:require('../../north-basin/src/40-nb-hulk-record.js');
 const RM=typeof RVMOD!=='undefined'?RVMOD:require('./88p-hl-rv-mod-record.js');
 const RC=typeof RVCODE!=='undefined'?RVCODE:require('./88s-hl-rv-code.js');
 const KC=()=>{if(typeof KCAMP==='undefined'||!KCAMP.outlawHQ)throw new Error('RVHOLD: core/camp (KCAMP.outlawHQ) is not loaded');return KCAMP;};
 const PI=Math.PI,WIDTH=46,ROAD=3.5,GAP=2.5;
 const r2=x=>Math.round(x*100)/100;
 const KIT=[{kind:'rv_toll'},{kind:'rv_arrears'},{kind:'rv_disc'},{kind:'rv_duel'},{kind:'rv_gun'},{kind:'rv_bell'}];
 /* the loot a stage holds besides the water and grain (kg; guess, measured when the sim fills it) */
 const LOOT={foothold:{silk:300,lodestone:160,brocade:40},established:{silk:1200,lodestone:640,brocade:200},
  surge:{silk:2400,lodestone:1200,brocade:480},'bought-back':{silk:600,lodestone:320,brocade:80},shattered:{}};

 function hold(o){
  o=o||{};const stage=RM.STAGES.indexOf(o.stage)>=0?o.stage:'established',seed=(o.seed==null?1:o.seed)>>>0,id=o.id||'bf04-hq';
  const u=(name,i)=>NB.u(seed,name,i==null?0:i);
  const drawStage=stage==='shattered'?'established':stage;   /* a shattered hold is the established one, burnt and empty */
  const goods=LOOT[stage];
  const spec={id,world:o.world==null?0:o.world,faction:'BF-04',prefix:'rv_',stage,site:{form:'canyon',x:0,z:0,axis:[1,0],width:WIDTH},
   kit:KIT,mountsPer:1.2,goods,density:RC.DENSITY,
   fills:{boss:{fill:'room',house:'rv_halfpeel',room:'c0s1'},cages:{fill:'room',house:'rv_bastle_ransom',room:'c0s0'},vault:{fill:'piece',key:'rv_vault'},
    store:{fill:'piece',key:'rv_store'},fence:{fill:'piece',key:'rv_booth'},forge:{fill:'piece',key:'rv_foundry'},beds:{fill:'piece',key:'rv_tent'},
    mounts:{fill:'piece',key:'rv_barmkin'},lookouts:{fill:'piece',key:'rv_lookout'},gate:{fill:'piece',key:'rv_toll'},tribute:{fill:'piece',key:'rv_yield'}}};
  const hq=KC().outlawHQ(spec);
  /* the census the pieces are sized by: a shattered hold is drawn for the band that held it */
  const C=stage==='shattered'?KC().outlawHQ(Object.assign({},spec,{stage:'established'})).census:hq.census;
  const R=C.roles,total=C.total;
  const items=[],by={};hq.slots.forEach(s=>{by[s.kind]=s;});
  let n=0;
  const house=(slot,wealth,role,extra)=>{const H=RM.house({wealth,seed:KRAND.hash(seed,++n,7)>>>0,stage,role});
   return Object.assign({id:id+':'+slot+':'+n,slot,type:'house',wealth,role:role||null,house:H,lot:{w:H.lot.w,d:H.lot.d}},extra||{});};
  const piece=(slot,kind,po,extra)=>{const ps=(seed+(++n)*131)>>>0,P0=RC.piece(kind,ps,po||{});
   return Object.assign({id:id+':'+slot+':'+n,slot,type:'piece',kind,seed:ps,o:po||{},lot:{w:P0.lot.w,d:P0.lot.d},counts:P0.counts},extra||{});};

  /* ---- what goes in each slot */
  const nBastle=Math.max(2,Math.min(5,Math.round(total/30))),bastleBeds=10*nBastle,peelBeds=6;
  const bedsNeed=total-R.captives,tentBeds=7,nTents=Math.max(0,Math.ceil((bedsNeed-bastleBeds-peelBeds)/tentBeds));
  const mounts=Math.round((R.boss+R.lieutenants+R.raiders+R.scouts)*1.2);
  const members=total-R.captives-R.followers,tallies=stage==='foothold'?14+Math.floor(u('tally')*16):stage==='surge'?120+Math.floor(u('tally')*60):60+Math.floor(u('tally')*50);
  const bought=stage==='bought-back',burnt=stage==='shattered',struck=bought||burnt;
  const storeGoods=(by.store.need.goods||[]).map(g=>({good:g.good,kg:g.kg}));
  const plan={
   gate:[piece('gate','toll',{road:ROAD*2},{ry:PI/2,side:0})],
   tribute:[piece('tribute','yield',{},{side:1})],
   rv_gun:[piece('rv_gun','gun',{},{ry:-PI/2,side:-1})],
   mounts:[piece('mounts','barmkin',{w:Math.max(14,Math.min(34,Math.sqrt(mounts*6)*1.3)),d:Math.max(10,Math.min(17,Math.sqrt(mounts*6)*.8)),mounts},{side:-1}),
    piece('mounts','picket',{len:10},{side:-1})],
   cages:[house('cages','middle','ransom',{side:1})],
   store:[house('store','middle','loot',{side:1}),piece('store','store',{goods:storeGoods,w:14},{side:-1})],
   rv_arrears:[piece('rv_arrears','arrears',{tallies,washed:bought},{side:-1,cliff:true})],
   rv_disc:[piece('rv_disc','disc',{members,upright:bought},{side:1})],
   rv_duel:[piece('rv_duel','duel',{},{side:1})],
   rv_bell:[piece('rv_bell','bell',{},{side:-1})],
   beds:[],
   boss:[house('boss','rich',null,{side:-1})],
   vault:[piece('vault','vault',{kg:by.vault.need.goods[0].kg},{side:1,cliff:true})],
   forge:[piece('forge','foundry',{},{side:-1})],
   fence:[piece('fence','booth',{},{side:1})]
  };
  {const B=plan.boss[0].house;by.boss.fill={fill:'room',house:plan.boss[0].id,room:'c0s'+(B.frame.cells[0].storeys-1)};
   by.cages.fill={fill:'room',house:plan.cages[0].id,room:'c0s0'};}
  for(let i=0;i<nBastle-2;i++)plan.beds.push(house('beds','middle','officer',{side:i%2?1:-1}));
  for(let i=0;i<nTents;i++)plan.beds.push(piece('beds','tent',{struck,len:4.2},{side:i%2?-1:1,tent:true}));
  const nKitchen=Math.max(1,Math.round(total/40));for(let i=0;i<nKitchen;i++)plan.beds.push(piece('beds','kitchen',{},{side:i%2?1:-1}));

  /* ---- the layout along the spine, in the programme's order: two cursors, one each side of the road */
  const order=hq.slots.filter(s=>s.kind!=='lookouts'&&s.kind!=='fence').sort((a,b)=>a.at.s0-b.at.s0||(a.id<b.id?-1:1)).map(s=>s.kind);
  let x=0;const cur={'-1':0,'1':0};
  const footprint=it=>{const turned=Math.abs(Math.sin(it.ry||0))>.5;return{len:turned?it.lot.d:it.lot.w,dep:turned?it.lot.w:it.lot.d};};
  const lay=(kind,list)=>{
   const s0=x;cur['-1']=x;cur['1']=x;
   for(const it of list){const F=footprint(it);
    if(it.side===0){const at=Math.max(cur['-1'],cur['1']);it.x=r2(at+F.len/2);it.z=0;cur['-1']=cur['1']=at+F.len+GAP;}
    else{const sd=String(it.side),half=WIDTH/2;
     it.x=r2(cur[sd]+F.len/2);
     it.z=r2(it.side*(it.cliff?half-F.dep/2:ROAD+F.dep/2));
     if(!it.cliff&&ROAD+F.dep>half){it.z=r2(it.side*(half-F.dep/2));}
     cur[sd]+=F.len+GAP;}
    /* a house's road face (+z in its frame) and a piece's front turn to the road */
    if(it.ry==null)it.ry=it.side>0?PI:0;
    items.push(it);}
   x=Math.max(cur['-1'],cur['1']);
   const sl=by[kind];if(sl)sl.at=Object.assign({},sl.at,{x:r2((s0+x)/2),z:0,r:r2((x-s0)/2),s0:r2(s0),s1:r2(x),side:0});
  };
  let lastHaz=false;
  for(const k of order){const sl=by[k];if(sl.hazard&&!lastHaz)x+=sl.hazard.gap+GAP;lastHaz=!!sl.hazard;lay(k,plan[k]||[]);}
  /* the fence's booth outside the gate, the lookouts on the rims above the mouth */
  {const it=plan.fence[0],F=footprint(it);it.x=r2(-6-F.len/2);it.z=r2(ROAD+F.dep/2);it.ry=PI;items.push(it);
   by.fence.at=Object.assign({},by.fence.at,{x:it.x,z:it.z,s0:r2(it.x-F.len/2),s1:r2(it.x+F.len/2),side:0});}
  const len=r2(x+12),cliff=16+Math.round(u('cliff')*6);
  const nLook=by.lookouts.need.n;
  for(let i=0;i<nLook;i++){const it=piece('lookouts','lookout',{},{side:i%2?1:-1});
   it.x=r2(4+i*14);it.z=r2(it.side*(WIDTH/2+3));it.y=cliff;it.ry=it.side>0?PI:0;items.push(it);}
  by.lookouts.at=Object.assign({},by.lookouts.at,{x:0,z:0,s0:0,s1:len,side:2});
  hq.spine=Object.assign({},hq.spine,{length:len,overrun:false});
  const store=RC.fill(storeGoods,RC.DENSITY);
  const containers={};containers[by.store.id]=store.map(f=>({good:f.good,cap_kg:RC.CONTAINERS[f.container].cap_kg,cap_m3:RC.CONTAINERS[f.container].cap_m3,n:f.n}));
  const vf=RC.fill(by.vault.need.goods.map(g=>({good:g.good,kg:g.kg})),RC.DENSITY);
  containers[by.vault.id]=vf.map(f=>({good:f.good,cap_kg:RC.CONTAINERS[f.container].cap_kg,cap_m3:RC.CONTAINERS[f.container].cap_m3,n:f.n}));
  const faults=KC().outlawHQ.validate(hq,Object.assign({},spec,{containers}));
  return{id,stage,hq,items,gorge:{len,width:WIDTH,cliff,road:ROAD},census:C,members,tallies,mounts,store,faults,
   counts:{bastles:nBastle,tents:nTents,kitchens:nKitchen,beds:bastleBeds+peelBeds+nTents*tentBeds,bedsNeed}};
 }

 /* ---- the lie-up: a sub-camp of 12 to 30 on its road leg (the road on z = 0, the camp north of it, out of sight) */
 function lieUp(o){
  o=o||{};const seed=(o.seed==null?1:o.seed)>>>0,id=o.id||'bf04-sub',u=(name,i)=>NB.u(seed,name,i==null?0:i);
  const stage=o.stage==='bought-back'||o.stage==='shattered'?o.stage:'established';
  /* the band's size from its core/camp row when the page loads it (core/camp/outlaws/54: KCAMP.CULTURES.reivers), else drawn */
  const row=typeof KCAMP!=='undefined'&&KCAMP.CULTURES&&KCAMP.CULTURES.reivers;
  const census=o.census!=null?o.census:row?KCAMP.census({id,world:o.world==null?0:o.world,culture:'reivers',program:row.program}).pop:12+Math.floor(u('census')*19);
  const items=[],struck=stage!=='established';let n=0;
  const piece=(kind,po,x,z,ry,extra)=>{const ps=(seed+(++n)*131)>>>0,P0=RC.piece(kind,ps,po||{});
   items.push(Object.assign({id:id+':'+kind+':'+n,slot:kind,type:'piece',kind,seed:ps,o:po||{},lot:P0.lot,x:r2(x),y:0,z:r2(z),ry},extra||{}));};
  const tents=Math.ceil(census/7);
  for(let i=0;i<tents;i++)piece('tent',{struck,len:4.2},-9+i*6.2,-18,0);
  piece('kitchen',{},-4,-10,0);
  piece('picket',{len:10},10,-12,0);
  piece('yield',{},0,4.5,PI);
  const nLook=u('look')<.5?2:3;for(let i=0;i<nLook;i++)piece('lookout',{},-14+i*14,-30,0,{look:true});
  if((o.visit|0)>=2){const H=RM.house({wealth:'poor',seed:KRAND.hash(seed,13,7)>>>0,stage:stage==='shattered'?'shattered':'established'});
   items.push({id:id+':shieling',slot:'beds',type:'house',wealth:'poor',house:H,lot:{w:H.lot.w,d:H.lot.d},x:16,y:0,z:-24,ry:0});}
  const faults=[];
  if(tents*7<census-(items.some(i=>i.type==='house')?0:0))faults.push('tents sleep '+tents*7+' of '+census);
  return{id,stage,census,items,faults,counts:{tents,lookouts:nLook}};
 }
 /* ---- the gorge itself, as primitives in the hold's frame: the floor, the road, the two cliffs in 12 m stretches, and the
    basalt dikes that cross them with their baked red-bole margins (where the chalk is dug) */
 function gorge(rec,seed){
  const P=NB.P,G=rec.gorge,out=[],u=(name,i)=>NB.u((seed==null?1:seed)>>>0,name,i==null?0:i),x0=-30,x1=G.len+10,half=G.width/2;
  out.push(P.box('rammed',(x0+x1)/2,0,0,x1-x0,.03,G.width,0,{c:'#8a7a62'}),P.box('rammed',(x0+x1)/2,.03,0,x1-x0,.02,G.road*2,0,{c:'#a08a6a'}));
  for(const s of[-1,1])for(let x=x0,i=0;x<x1;x+=12,i++){
   const h=G.cliff*(.8+.4*u('ch'+s,i)),dep=8+3*u('cd'+s,i),face=half+.3+1.2*u('cf'+s,i);
   out.push(P.box('basalt',x+6,0,s*(face+dep/2),12.4,h,dep,0,{c:'#6a655e'}));
   if(u('dike'+s,i)<.22){   /* a dike rib standing proud of the face, red at its margins */
    out.push(P.box('basalt',x+6,0,s*(face-.4),2.2,h+.6,1.2,0,{c:'#3e3b38'}));
    for(const e of[-1,1])out.push(P.box('plaster',x+6+e*1.2,0,s*(face-.35),.3,h,1.1,0,{c:'#9a3a28'}));}
  }
  return out;
 }
 /* the cliff top under a piece r wide at x on side s, as gorge(rec, seed) draws it: the lower of the stretches it spans
    (a piece across a step stands on the lower top against the higher one's face) */
 function rimAt(rec,seed,s,x,r){
  const G=rec.gorge,u=(name,i)=>NB.u((seed==null?1:seed)>>>0,name,i==null?0:i),x0=-30,hs=[];
  for(let i=Math.floor((x-(r||0)-x0)/12);i<=Math.floor((x+(r||0)-x0)/12);i++)hs.push(G.cliff*(.8+.4*u('ch'+s,i)));
  return Math.min(...hs);
 }
 return{hold,lieUp,gorge,rimAt,WIDTH,ROAD,LOOT};
})();
if(typeof module!=='undefined')module.exports=RVHOLD;
