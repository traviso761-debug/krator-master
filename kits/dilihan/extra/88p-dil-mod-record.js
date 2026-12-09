/* ================================================================= DILIHAN: Modular Houses — The Record (DILMOD)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND) & KMODHOUSE,
   strictly order-free.
   Architectural grammar (kits/dilihan/PLAN.md & VASSAL-KITS.md — -888.6 m ASL, 1.79 atm dense-air Am tropical monsoon):
     - Kiln-fired red, terracotta-orange, oxblood & golden-ochre brick over splash-proof dark basalt/laterite plinths.
     - Locked architectural slots: ['frame', 'F.roof', 'brick_bond', 'cooling'].
     - Mandatory passive tropical cooling feature on EVERY house ('dogtrot', 'jali', 'impluvium', 'monitor_roof', or 'malqaf').
     - Verdigris copper roofs, gilt Sun-Orb finials & electric lighting strictly locked to 'rich' only.
     - Hollow interiors keyed 'dil_mod_' + H.wealth + '@' + H.seed. */
const DILMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['poor','middle','rich'],MR=['middle','rich'],PM=['poor','middle'],RICH=['rich'];
 const VALID_BONDS=['red_flemish','terracotta_header','oxblood_band','ochre_kiln'];
 const VALID_COOL=['dogtrot','jali','impluvium','monitor_roof','malqaf'];

 const PARTS={
  /* Windows — tropical louvered jalousie windows & honeycomb brick jali screens */
  win_louver_hood:   {slot:'window',storeys:'any',minBay:1.6,proj:.74,wealth:PM,tris:135,name:'outward-propped teak louver window & slatted sun-hood'},
  win_louver_canvas: {slot:'window',storeys:'any',minBay:1.6,proj:.76,wealth:PM,tris:125,name:'louvered window under Iziz-orange canvas sun-hood'},
  win_brick_jali:    {slot:'window',storeys:'any',cooling:'jali',minBay:1.7,proj:.22,wealth:ALL,tris:150,name:'perforated honeycomb red-brick jali breeze-screen'},
  win_lit_louver:    {slot:'window',storeys:'any',lit:true,minBay:1.8,proj:.78,wealth:RICH,tris:155,name:'warm-lit louvered jalousie window with brise-soleil'},
  win_lit_brise:     {slot:'window',storeys:'any',lit:true,minBay:1.8,proj:.84,wealth:RICH,tris:165,name:'warm-lit jalousie window with deep terracotta brise-soleil'},
  win_lit_jali_arch: {slot:'window',storeys:'upper',cooling:'jali',lit:true,minBay:1.9,proj:.26,wealth:RICH,tris:175,name:'arched mortar-framed brick jali screen'},

  /* Doors / Portals */
  door_teak_porch:   {slot:'door',minBay:1.6,proj:1.1,wealth:PM,tris:155,name:'shaded teak doorway & laterite stoop'},
  door_bamboo_hood:  {slot:'door',minBay:1.6,proj:1.15,wealth:PM,tris:150,name:'teak door under slatted bamboo monsoon hood'},
  door_zaguan_gate:  {slot:'door',cooling:'jali',minBay:2.2,proj:.65,wealth:MR,tris:240,name:'zaguan breeze-gate with jali overlight & Sun-Orb'},
  door_loggia_arch:  {slot:'door',minBay:2.0,proj:.55,wealth:MR,tris:210,name:'recessed brick-arched loggia doorway'},
  door_portico_rich: {slot:'door',lit:true,gilt:true,minBay:2.4,proj:1.2,wealth:RICH,tris:320,name:'3-arch brick portico with gilt Sun-Orb & lamps'},
  door_breezeway_arch:{slot:'door',lit:true,gilt:true,minBay:1.9,proj:.95,wealth:RICH,tris:285,name:'arched brick breezeway portal with gilt Sun-Orb & lamps'},

  /* Locked Roofs (F.roof) */
  roof_tile_gable_mon: {slot:'roof',cooling:'monitor_roof',wealth:['poor'],tris:340,name:'deep-eaved terracotta gable roof with clerestory monitor'},
  roof_tile_hip:       {slot:'roof',wealth:PM,tris:240,name:'deep-eaved terracotta monsoon hip roof'},
  roof_tile_monitor:   {slot:'roof',cooling:'monitor_roof',wealth:ALL,tris:390,name:'terracotta hip roof with raised stack-effect ridge monitor'},
  roof_copper_monitor: {slot:'roof',cooling:'monitor_roof',copper:true,wealth:RICH,tris:440,name:'verdigris copper monsoon hip roof with clerestory monitor'},
  roof_copper_malqaf:  {slot:'roof',cooling:'malqaf',copper:true,wealth:RICH,tris:680,name:'verdigris copper roof crowned by twin brick malqaf wind-catchers'},

  /* Passive-Cooling Court / Rooftop / Yard Features (cool.*) */
  cool_dogtrot_zeer:   {slot:'cool',cooling:'dogtrot',wealth:['poor'],tris:220,name:'open central dogtrot breezeway & porous zeer water jars'},
  cool_jali_pergola:   {slot:'cool',cooling:'jali',wealth:['poor'],tris:340,name:'honeycomb brick jali yard wall & slatted bamboo pergola'},
  cool_impluvium_sails:{slot:'cool',cooling:'impluvium',wealth:MR,tris:460,name:'sunken turquoise impluvium rain-basin & taut Iziz-orange shade-sails'},
  cool_veranda_jali:   {slot:'cool',cooling:'jali',wealth:['middle'],tris:380,name:'upper sleeping veranda with brick jali rail & woven sun-blinds'},
  cool_windwell_court: {slot:'cool',cooling:'impluvium',wealth:['middle'],tris:490,name:'3-storey stack-effect wind-well court & cistern'},
  cool_silk_peristyle: {slot:'cool',cooling:'impluvium',gilt:true,wealth:RICH,tris:620,name:'4-sided peristyle impluvium pool & twin orange/cream silk sails'},
  cool_twin_malqaf:    {slot:'cool',cooling:'malqaf',gilt:true,wealth:RICH,tris:640,name:'twin rooftop brick malqaf wind-catcher towers & water-court pergolas'},

  /* Rooftop Finials & Monsoon Pennants (top.*) */
  top_banner_pair:     {slot:'top',wealth:MR,tris:140,name:'twin Iziz-orange rooftop monsoon pennants'},
  top_sun_orb:         {slot:'top',gilt:true,wealth:RICH,tris:120,name:'gilt rooftop Sun-Orb finial'},
  top_copper_lantern:  {slot:'top',lit:true,copper:true,wealth:RICH,tris:180,name:'verdigris copper rooftop ridge lantern'}
 };

 const WEALTH={
  poor:{
   lot:[11,11],front:1.8,back:.7,side:.6,
   frame:[['dogtrot_cottage',5],['jali_workyard',5]],
   brick_bond:[['red_flemish',5],['terracotta_header',4],['ochre_kiln',2]],
   gwin:[['win_louver_hood',5],['win_louver_canvas',3],['win_brick_jali',2]],
   uwin:[['win_louver_hood',6],['win_brick_jali',4]],
   door:[['door_teak_porch',5],['door_bamboo_hood',4]]
  },
  middle:{
   lot:[15,16],front:2.0,back:.8,side:.8,
   frame:[['impluvium_courtyard',4],['sleeping_veranda_house',4],['windwell_tenement',4]],
   brick_bond:[['terracotta_header',4],['oxblood_band',4],['ochre_kiln',3],['red_flemish',3]],
   gwin:[['win_louver_hood',4],['win_louver_canvas',4],['win_brick_jali',3]],
   uwin:[['win_louver_hood',5],['win_brick_jali',4],['win_louver_canvas',2]],
   door:[['door_zaguan_gate',4],['door_loggia_arch',4]]
  },
  rich:{
   lot:[26,26],front:2.4,back:1.0,side:1.0,
   frame:[['peristyle_impluvium_villa',5],['malqaf_factor_manor',5]],
   brick_bond:[['oxblood_band',5],['terracotta_header',4],['ochre_kiln',3],['red_flemish',2]],
   gwin:[['win_lit_louver',5],['win_lit_brise',4],['win_brick_jali',3]],
   uwin:[['win_lit_louver',4],['win_lit_brise',3],['win_lit_jali_arch',4]],
   door:[['door_portico_rich',5],['door_breezeway_arch',4]],
   top:[['top_sun_orb',4],['top_copper_lantern',3],['top_banner_pair',3],[null,2]]
  }
 };

 const CAP={poor:6500,middle:16000,rich:34000};
 const FRAME_TRIS={poor:520,middle:980,rich:1750};

 const LOCKED=['frame','F.roof','brick_bond','cooling'];
 const GRAFT_SLOTS={
  'G.awning':{category:'awning',allowDonors:['iziz-vernacular','pylon'],forbidTags:['brutalist','siege']},
  'G.window_grill':{category:'window_grill',allowDonors:['talia','marr','pylon'],forbidTags:['brutalist','siege']},
  'G.door_trim':{category:'door_trim',allowDonors:['iziz-vernacular','talia','marr'],forbidTags:['brutalist','siege']},
  'G.light':{category:'fixture_light',allowDonors:['iziz-vernacular','marr','pylon'],forbidTags:['brutalist','siege','fire'],when:w=>w==='rich'},
  'G.yard':{category:'yard_dress',allowDonors:['iziz-vernacular','pylon'],forbidTags:['brutalist','siege']}
 };

 function frameOf(seed,wealth,kind){
  if(kind==='dogtrot_cottage'){
   const lot={w:11,d:11},cabW=r2(rng(seed,'cabW',2.6,3.0)),breezewayW=r2(rng(seed,'bw',2.1,2.4));
   const W=r2(cabW*2+breezewayW),D=r2(rng(seed,'D',6.0,6.6)),plinth=r2(rng(seed,'plinth',.52,.62)),h0=r2(rng(seed,'h0',2.9,3.1));
   const cz=r2(lot.d/2-2.2-D/2);
   return{lot,frame:{kind,bays:2,bayW:cabW,W,D,cx:0,cz,plinth,hs:[h0],storeys:1,party:false,cabW,breezewayW}};
  }
  if(kind==='jali_workyard'){
   const lot={w:11,d:11},W=r2(rng(seed,'W',8.0,8.6)),D=r2(rng(seed,'D',4.4,4.8)),plinth=r2(rng(seed,'plinth',.42,.50)),h0=r2(rng(seed,'h0',2.95,3.15));
   const wingW=r2(rng(seed,'ww',3.6,4.0)),wingD=r2(rng(seed,'wd',3.6,4.0));
   const cz=r2(-lot.d/2+.8+D/2),yardSide=u(seed,'ys',1)<.5?1:-1;
   return{lot,frame:{kind,bays:2,bayW:r2(W/2),W,D,cx:0,cz,plinth,hs:[h0],storeys:1,party:false,
    yardSide,wing:{W:wingW,D:wingD,cx:r2(-yardSide*(W/2-wingW/2)),cz:r2(cz+D/2+wingD/2),h:r2(h0-.3)}}};
  }
  if(kind==='impluvium_courtyard'){
   const lot={w:15,d:15},W=r2(rng(seed,'W',11.6,12.6)),D=r2(rng(seed,'D',4.6,5.2)),courtD=r2(rng(seed,'cd',5.8,6.4));
   const plinth=.50,hs=[3.15,2.55],cz=r2(-lot.d/2+.9+D/2),wingW=3.3;
   return{lot,frame:{kind,bays:3,bayW:r2(W/3),W,D,cx:0,cz,plinth,hs,storeys:2,party:false,courtD,wingW}};
  }
  if(kind==='sleeping_veranda_house'){
   const lot={w:14,d:16},bays=irng(seed,'bays',3,4),bayW=r2(rng(seed,'bayW',2.6,3.0)),W=r2(bays*bayW);
   const verandaD=2.5,D=r2(rng(seed,'D',7.8,9.0)),plinth=.50,hs=[3.15,2.50];
   const cz=r2(lot.d/2-2.0-verandaD-D/2);
   return{lot,frame:{kind,bays,bayW,W,D,cx:0,cz,plinth,hs,storeys:2,party:false,verandaD}};
  }
  if(kind==='windwell_tenement'){
   const lot={w:16,d:17},W=r2(rng(seed,'W',12.4,13.6)),D=r2(rng(seed,'D',4.6,5.2)),wellD=r2(rng(seed,'wd',5.6,6.2));
   const plinth=.52,hs=[2.85,2.85,2.80],cz=r2(-lot.d/2+.9+D/2),wingW=3.5;
   return{lot,frame:{kind,bays:4,bayW:r2(W/4),W,D,cx:0,cz,plinth,hs,storeys:3,party:false,wellD,wingW}};
  }
  if(kind==='peristyle_impluvium_villa'){
   const lot={w:25,d:26},bays=irng(seed,'bays',4,5),W=r2(rng(seed,'W',19.2,21.0)),bayW=r2(W/bays),D=r2(rng(seed,'D',5.6,6.4));
   const courtD=r2(rng(seed,'cd',11.6,12.8)),plinth=.65,hs=[4.0,3.35],cz=r2(-lot.d/2+1.1+D/2),wingW=4.6;
   return{lot,frame:{kind,bays,bayW,W,D,cx:0,cz,plinth,hs,storeys:2,party:false,courtD,wingW}};
  }
  /* malqaf_factor_manor */
  const lot={w:26,d:25},bays=irng(seed,'bays',3,4),W=r2(rng(seed,'W',7.8,8.8)),bayW=r2(W/bays),D=r2(rng(seed,'D',16.8,18.8));
  const plinth=.65,hs=[3.95,3.20],cz=r2(rng(seed,'cz',-.6,-.2)),pavW=r2(rng(seed,'pw',4.6,5.0)),pavD=r2(rng(seed,'pd',9.8,11.0));
  return{lot,frame:{kind:'malqaf_factor_manor',bays,bayW,W,D,cx:0,cz,plinth,hs,storeys:2,party:false,pavW,pavD}};
 }

 function styleOf(seed,wealth,F){
  const M=WEALTH[wealth],S={};
  S.brick_bond=pickW(seed,'brick_bond',M.brick_bond);
  S.plinth='laterite';
  S.lit=wealth==='rich';
  S.copper=wealth==='rich';
  const pickedDoor=pickW(seed,'door',M.door);

  if(F.kind==='dogtrot_cottage'){
   S.cooling='dogtrot';
   S.roof=u(seed,'rf',2)<.7?'roof_tile_gable_mon':'roof_tile_hip';
   S.coolPart='cool_dogtrot_zeer';
   S.door=pickedDoor;
  }else if(F.kind==='jali_workyard'){
   S.cooling='jali';
   S.roof=u(seed,'rf',2)<.6?'roof_tile_monitor':'roof_tile_hip';
   S.coolPart='cool_jali_pergola';
   S.door=pickedDoor;
  }else if(F.kind==='impluvium_courtyard'){
   S.cooling='impluvium';
   S.roof='roof_tile_monitor';
   S.coolPart='cool_impluvium_sails';
   S.door=pickedDoor;
  }else if(F.kind==='sleeping_veranda_house'){
   S.cooling=u(seed,'cl',2)<.55?'monitor_roof':'jali';
   S.roof='roof_tile_monitor';
   S.coolPart='cool_veranda_jali';
   S.door=pickedDoor;
  }else if(F.kind==='windwell_tenement'){
   S.cooling=u(seed,'cl',2)<.6?'monitor_roof':'impluvium';
   S.roof='roof_tile_monitor';
   S.coolPart='cool_windwell_court';
   S.door=pickedDoor;
  }else if(F.kind==='peristyle_impluvium_villa'){
   S.cooling='impluvium';
   S.roof='roof_copper_monitor';
   S.coolPart='cool_silk_peristyle';
   S.door=pickedDoor;
  }else{
   S.cooling='malqaf';
   S.roof='roof_copper_malqaf';
   S.coolPart='cool_twin_malqaf';
   S.door=pickedDoor;
  }

  S.gwin=pickW(seed,'gwin',M.gwin);
  S.uwin=pickW(seed,'uwin',M.uwin);
  S.top=M.top?pickW(seed,'top',M.top):(u(seed,'mtop',5)<.3&&wealth==='middle'?'top_banner_pair':null);
  const n=F.bays;
  S.doorBay=n%2?(n-1)/2:(u(seed,'doorSide',4)<.5?n/2-1:n/2);
  return S;
 }

 function fill(seed,wealth,F,S){
  const slots={},n=F.bays;
  for(let b=0;b<n;b++)slots['F.0.'+b]=b===S.doorBay?S.door:S.gwin;
  for(let s=1;s<F.storeys;s++){
   for(let b=0;b<n;b++){
    let w=S.uwin;
    if(F.kind==='windwell_tenement'&&(b===0||b===n-1)&&s===1)w='win_brick_jali';
    slots['F.'+s+'.'+b]=w;
   }
  }
  for(const side of['E','W']){
   for(let s=0;s<F.storeys;s++){
    slots[side+'.'+s+'.0']=(s>0&&F.kind==='windwell_tenement')?'win_brick_jali':(s===0?S.gwin:S.uwin);
   }
  }
  slots['F.roof']=S.roof;
  slots['cool.0']=S.coolPart;
  if(S.top)slots['top.0']=S.top;
  return slots;
 }

 function needOf(H){
  const F=H.frame;
  let w=F.W,d=F.D,front=1.1;
  if(F.verandaD){d+=F.verandaD;front=1.4;}
  else if(F.courtD){d+=F.courtD+2.6;front=1.2;}
  else if(F.wellD){d+=F.wellD+3.6;front=1.2;}
  else if(F.wing){d+=F.wing.D;front=1.0;}
  else if(F.pavW){w=r2(F.W+2*F.pavW+4.4);front=1.8;}
  return{front:r2(front),w:r2(w),d:r2(d)};
 }

 function extraTris(H){
  const F=H.frame;
  let t=220;
  if(F.verandaD)t+=420;
  if(F.courtD)t+=780;
  if(F.wellD)t+=920;
  if(F.pavW)t+=860;
  return t;
 }

 /* ---- Hollow interior item (KratorInteriors set item) ---- */
 const WALL_T={poor:.30,middle:.30,rich:.32},SLAB=.25,IXW={poor:.2,middle:.5,rich:.8};
 function lvStack(hs){return hs.map((h,i)=>({h:r2(i<hs.length-1?h-SLAB:h)}));}

 function interior(H,E){
  const F=H.frame,t=WALL_T[H.wealth],key='dil_mod_'+H.wealth+'@'+H.seed;
  if(F.kind==='dogtrot_cottage'){
   const offX=r2(F.breezewayW/2+F.cabW/2);
   const bodies=[
    {id:'west',poly:rect(F.cabW,F.D,-offX,F.cz),y:F.plinth,levels:[{h:F.hs[0]}],wall:t,slab:SLAB,roof:'gable',
     doors:[{at:[r3(-F.breezewayW/2),r3(F.cz)],w:.92}],program:[['cottage']]},
    {id:'east',poly:rect(F.cabW,F.D,offX,F.cz),y:F.plinth,levels:[{h:F.hs[0]}],wall:t,slab:SLAB,roof:'gable',
     doors:[{at:[r3(F.breezewayW/2),r3(F.cz)],w:.92}],program:[['bedroom']]}
   ];
   return{key,set:'dilihan-mod',name:'Dilihan dogtrot cottage ('+H.seed+')',culture:'iziz',wealth:IXW.poor,
    types:['single-family dwelling'],lot:[H.lot.w,H.lot.d],bodies,rooms:[],units:1,residence:true,house:H.id};
  }
  if(F.kind==='jali_workyard'){
   const Wg=F.wing,dx=r2(F.yardSide*1.2);
   const bodies=[
    {id:'main',poly:rect(F.W,F.D,F.cx,F.cz),y:F.plinth,levels:[{h:F.hs[0]}],wall:t,slab:SLAB,roof:'hip',
     doors:[{at:[dx,r3(F.cz+F.D/2)],w:1.0}],program:[['cottage','kitchen']]},
    {id:'wing',poly:rect(Wg.W,Wg.D,Wg.cx,Wg.cz),y:F.plinth,levels:[{h:Wg.h}],wall:t,slab:SLAB,roof:'hip',
     doors:[{at:[r3(Wg.cx+F.yardSide*Wg.W/2),r3(Wg.cz)],w:.92}],program:[['bedroom']]}
   ];
   return{key,set:'dilihan-mod',name:'Dilihan jali workyard cottage ('+H.seed+')',culture:'iziz',wealth:IXW.poor,
    types:['single-family dwelling'],lot:[H.lot.w,H.lot.d],bodies,rooms:[],units:1,residence:true,house:H.id};
  }

  /* Multi-storey residences */
  const dw=H.wealth==='rich'?1.45:1.1,zf=r3(F.cz+F.D/2);
  const dx=r2(Math.max(F.cx-F.W/2+t+dw/2+.2,Math.min(F.cx+F.W/2-t-dw/2-.2,0)));
  const cands=[];
  if(H.wealth==='middle'){
   if(F.storeys===2)cands.push([['living','kitchen'],['bedroom','bedroom']],[['living','kitchen'],['bedroom']]);
   else cands.push([['living','kitchen'],['bedroom','bedroom'],['bedroom','study']],[['living','kitchen'],['bedroom'],['bedroom']]);
  }else{
   cands.push([['living','kitchen','hall'],['bedroom','bedroom','study']],[['living','kitchen'],['bedroom','bedroom']]);
  }
  const mk=prog=>({
   key,set:'dilihan-mod',name:'Dilihan modular house, '+H.wealth+' ('+F.kind+')',culture:'iziz',wealth:IXW[H.wealth],
   types:[F.kind==='windwell_tenement'?'multi-family dwelling':'single-family dwelling'],
   lot:[H.lot.w,H.lot.d],bodies:[{id:'main',poly:rect(F.W,F.D,F.cx,F.cz),y:F.plinth,levels:lvStack(F.hs),wall:t,slab:SLAB,roof:'hip',
    doors:[{at:[dx,zf],w:dw}],program:prog}],rooms:[],units:1,residence:true,house:H.id
  });
  for(const p of cands){const it=mk(p);if(E.fits(it))return it;}
  return mk(cands[cands.length-1]);
 }

 /* ---- Architectural & passive-cooling invariant rules ---- */
 const RULES={
  'known part':H=>Object.keys(H.slots).filter(k=>!PARTS[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'part in its slot':H=>Object.keys(H.slots).filter(k=>{
   const p=PARTS[H.slots[k]];if(!p)return false;
   if(k==='F.roof')return p.slot!=='roof';
   if(k.startsWith('cool.'))return p.slot!=='cool';
   if(k.startsWith('top.'))return p.slot!=='top';
   const a=k.split('.'),st=+a[1];
   if(p.slot==='door')return!(a[0]==='F'&&st===0);
   if(p.slot!=='window')return true;
   if(p.storeys==='upper'&&st<1)return true;
   return false;
  }),
  'wealth':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.wealth.indexOf(H.wealth)<0;}),
  'kiln-brick masonry & splash-proof laterite plinth':H=>{
   const bad=[];
   if(VALID_BONDS.indexOf(H.style.brick_bond)<0)bad.push('invalid brick_bond '+H.style.brick_bond);
   if(H.style.plinth!=='laterite')bad.push('plinth material '+H.style.plinth+' (must be laterite)');
   if(!(H.frame.plinth>=.40))bad.push('plinth height '+H.frame.plinth+' < 0.40 m monsoon splash minimum');
   return bad;
  },
  'mandatory passive tropical cooling':H=>{
   const bad=[];
   if(!H.style.cooling||VALID_COOL.indexOf(H.style.cooling)<0)bad.push('missing/invalid style.cooling: '+H.style.cooling);
   const hasCoolPart=Object.keys(H.slots).some(k=>{const p=PARTS[H.slots[k]];return p&&!!p.cooling;});
   if(!hasCoolPart)bad.push('zero passive-cooling slots (dogtrot/jali/impluvium/monitor_roof/malqaf) in H.slots');
   return bad;
  },
  'copper, gilt & electric light on rich only':H=>{
   if(H.wealth==='rich')return[];
   const bad=[];
   if(H.style.lit)bad.push('style.lit on '+H.wealth);
   if(H.style.copper)bad.push('style.copper on '+H.wealth);
   for(const k in H.slots){
    const p=PARTS[H.slots[k]];if(!p)continue;
    if(p.lit)bad.push(k+' lit ('+H.slots[k]+') on '+H.wealth);
    if(p.copper)bad.push(k+' copper ('+H.slots[k]+') on '+H.wealth);
    if(p.gilt)bad.push(k+' gilt ('+H.slots[k]+') on '+H.wealth);
   }
   if(H.grafts&&H.grafts['G.light'])bad.push('G.light graft on '+H.wealth);
   return bad;
  },
  'one front door':H=>{
   const d=Object.keys(H.slots).filter(k=>k.startsWith('F.0.')&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door');
   return d.length===1?[]:['front doors: '+d.length];
  },
  'on its lot':H=>{
   const n=H.need,M=WEALTH[H.wealth],bad=[];
   if(n.w>H.lot.w-2*M.side+.8+1e-9)bad.push('width '+n.w+' > lot '+H.lot.w);
   if(n.d>H.lot.d-M.back+.8+1e-9)bad.push('depth '+n.d+' > lot '+H.lot.d);
   return bad;
  },
  'under its cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > '+CAP[H.wealth]]:[]
 };

 function signature(H){
  const F=H.frame,S=H.style,ks=Object.keys(H.slots).sort();
  const gk=H.grafts?Object.keys(H.grafts).sort():[];
  const gStr=gk.length?'~'+gk.map(k=>k+'='+H.grafts[k]).join(','):'';
  return[H.wealth,F.kind,F.bays,F.storeys,S.brick_bond,S.cooling].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',')+gStr;
 }

 const E=KMH.create({
  name:'DILMOD',idPrefix:'dilmod-',kitId:'dilihan',defaultWealth:'middle',
  lockedSlots:LOCKED,graftSlots:GRAFT_SLOTS,
  parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,signature
 });
 return Object.assign(E,{interior,LOCKED,GRAFT_SLOTS,VALID_BONDS,VALID_COOL});
})();
if(typeof module!=='undefined')module.exports=DILMOD;
