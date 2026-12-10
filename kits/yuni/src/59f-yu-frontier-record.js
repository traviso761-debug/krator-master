/* ================================================================= YUNI FRONTIER: homesteads of the SE basin, the record (kits/yuni/PLAN-FRONTIER.md)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), keyed by name.
   Spec on core/modhouse (KMODHOUSE.create), beside YMOD: Yuni settlers' homesteads in the Loom-Chasms, the Slabfields and
   the Siphon Pits, built from what the basin gives (basalt, loess, sod, a few imported poles, felt and hide).
   The one idea: timber is scarce, so no roofed span passes 3.6 m (4.2 m on a rich house or a civic building, with a post
   or a vault). A house is a set of CELLS on a 0.6 m grid, each one roof span wide, grouped in BLOCKS (one kits/interiors body a cell, the cells of a block joined by doorways: links).
   Owner's decisions (2026-12-09): roofs by site (sod on basalt, flat mud on loess); Gaudi only on civic buildings; occupants
   farmer, herder, roper, outlaw, salt worker; loess dugouts in; glass a rich-only import; salvage scarce; failing houses on
   abandoned sites and now and then on a struggling farm.
   Slot ids: <cell>.wall, <cell>.roof, <cell>.<edge>.<storey>.<n> (edges S front +z, N back, E +x, W -x), <cell>.top.<n>,
   ann.<n> (an annex at frame.spots[n]), yard.wall, yard.gate, yard.pen, dress.<n>. Wealth: poor (claim), middle
   (homestead), rich (big house), civic (the four Gaudi buildings). */
const YFMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3}=KMH;
 const H_LOT=w=>({w:LOT[w][0],d:LOT[w][1]});
 const MOD=.6,SPAN=3.6,SPAN_BIG=4.2,EPS=1e-6;
 const g6=x=>r2(Math.round(x/MOD)*MOD),gDown=x=>r2(Math.floor(x/MOD+EPS)*MOD);
 const onGrid=x=>Math.abs(x/MOD-Math.round(x/MOD))<1e-4;

 const P=['poor'],PM=['poor','middle'],MR=['middle','rich'],ALL=['poor','middle','rich'],ALLC=['poor','middle','rich','civic'],CIV=['civic'],RC=['rich','civic'];
 const PARTS={
  /* cell walls (the frame reads their thickness t) */
  rubble:   {slot:'wall',t:.6,wealth:ALLC,tris:0,heavy:true,name:'basalt rubble, mud-set'},
  tuff:     {slot:'wall',t:.5,wealth:RC,tris:0,heavy:true,name:'hewn tuff'},
  rammed:   {slot:'wall',t:.45,wealth:ALLC,tris:0,heavy:true,name:'rammed loess'},
  banco:    {slot:'wall',t:.35,wealth:ALL,tris:0,heavy:true,name:'banco brick, mud plaster'},
  wattle:   {slot:'wall',t:.15,wealth:PM,tris:0,light:true,name:'willow wattle and daub'},
  plank:    {slot:'wall',t:.08,wealth:PM,tris:0,light:true,timber:true,name:'imported planks'},
  felt:     {slot:'wall',t:.04,wealth:P,tris:0,light:true,name:'felt and hide on poles'},
  /* doors (one a block, the byre's end door beside it) */
  plankDoor:{slot:'door',w:.9,h:1.8,wealth:ALL,tris:80,name:'plank door on rope hinges'},
  feltDoor: {slot:'door',w:.8,h:1.7,wealth:P,tris:40,curtain:true,name:'felt curtain'},
  hideDoor: {slot:'door',w:.8,h:1.7,wealth:P,tris:40,curtain:true,name:'hide flap'},
  hurdle:   {slot:'door',w:1.2,h:1.6,wealth:PM,tris:60,name:'woven withy hurdle'},
  slabDoor: {slot:'door',w:.9,h:1.8,wealth:['middle','rich','civic'],tris:110,name:'basalt slab lintel over a plank leaf'},
  barred:   {slot:'door',w:.9,h:1.8,wealth:ALL,tris:120,name:'barred door with a spy slit'},
  salvageDoor:{slot:'door',w:.9,h:1.8,wealth:PM,tris:90,salvage:true,name:'one Ancient sheet on a pole frame'},
  parabDoor:{slot:'door',w:1.2,h:2.4,wealth:CIV,tris:260,gaudi:true,name:'parabolic tuff arch door'},
  /* windows */
  slit:     {slot:'window',w:.25,y0:1.85,y1:2.35,wealth:ALLC,tris:30,name:'slit'},
  vents:    {slot:'window',w:.6,y0:1.7,y1:2.1,wealth:ALLC,tris:40,name:'triangle vents'},
  blank:    {slot:'window',w:0,wealth:ALLC,tris:0,name:'blank wall'},
  shuttered:{slot:'window',w:.6,y0:1.0,y1:1.8,wealth:ALLC,tris:70,name:'plank or waxed-hide shutters'},
  gut:      {slot:'window',w:.5,y0:1.1,y1:1.7,wealth:ALLC,tris:40,name:'gut membrane pane'},
  glazed:   {slot:'window',w:.5,y0:1.1,y1:1.7,wealth:['rich'],tris:60,glass:true,name:'one small glass pane'},
  oculus:   {slot:'window',w:.8,y0:1.9,y1:2.7,wealth:CIV,tris:120,gaudi:true,name:'trencadis-ringed oculus'},
  /* roofs, a cell each */
  sod:      {slot:'roof',pitch:20,wealth:ALLC,tris:60,walls:['rubble','tuff','rammed','banco'],name:'sod on poles'},
  mud:      {slot:'roof',pitch:0,wealth:ALLC,tris:80,flat:true,walls:['rubble','tuff','rammed','banco'],name:'flat mud on poles and withy mat'},
  thatch:   {slot:'roof',pitch:40,wealth:ALLC,tris:60,walls:['rubble','tuff','rammed','banco','wattle','plank'],name:'braidstraw thatch, waxed'},
  feltRoof: {slot:'roof',pitch:15,wealth:P,tris:70,walls:['felt','wattle','plank'],frames:['claim'],name:'felt over a pole frame'},
  corbel:   {slot:'roof',pitch:0,wealth:P,tris:120,walls:['rubble'],frames:['corbel'],name:'corbelled basalt dome, turf cap'},
  earth:    {slot:'roof',pitch:0,wealth:PM,tris:40,walls:['rammed','banco','rubble'],frames:['dugout'],name:'the loess bank itself'},
  vault:    {slot:'roof',pitch:0,wealth:CIV,tris:220,walls:['tuff','rammed','rubble'],gaudi:true,vault:true,name:'catenary vault'},
  /* roof tops */
  chimney:  {slot:'top',wealth:ALLC,tris:24,hearth:true,name:'stone chimney stack'},
  potChimney:{slot:'top',wealth:ALLC,tris:32,hearth:true,name:'stacked clay pot chimney'},
  ladder:   {slot:'top',wealth:ALLC,tris:40,reach:true,flatOnly:true,name:'outside ladder'},
  jars:     {slot:'top',wealth:ALLC,tris:60,use:true,flatOnly:true,name:'water jars'},
  pergola:  {slot:'top',wealth:ALLC,tris:70,use:true,flatOnly:true,name:'reed pergola'},
  rack:     {slot:'top',wealth:ALLC,tris:50,use:true,flatOnly:true,name:'drying rack for dung, hides or cord'},
  weights:  {slot:'top',wealth:PM,tris:60,pitchedOnly:true,name:'stones on cords over the roof'},
  bellcote: {slot:'top',wealth:CIV,tris:160,gaudi:true,name:'trencadis bellcote'},
  /* annexes: each sits at one of frame.spots, against a cell's outer wall (sizes along the wall x out from it) */
  leanTo:   {slot:'ann',w:2.4,d:1.8,wealth:ALLC,tris:90,name:'lean-to of poles and sod'},
  byre:     {slot:'ann',w:3.0,d:3.0,wealth:PM,tris:120,name:'attached byre'},
  granary:  {slot:'ann',w:1.8,d:1.8,wealth:ALLC,tris:110,name:'raised mud granary bin'},
  cistern:  {slot:'ann',w:1.2,d:1.2,wealth:ALLC,tris:50,water:true,name:'sunk cistern jar under a spout'},
  waxShed:  {slot:'ann',w:3.0,d:2.4,wealth:ALL,tris:140,name:'wax-rendering shed'},
  hoist:    {slot:'ann',w:2.4,d:2.4,wealth:MR,tris:90,name:'cord hoist on an A-frame'},
  saltStore:{slot:'ann',w:2.4,d:2.4,wealth:ALL,tris:100,name:'salt store'},
  /* the yard */
  drystone: {slot:'yard.wall',h:1.1,t:.5,wealth:ALLC,tris:12,name:'dry-stone yard wall'},
  rammedWall:{slot:'yard.wall',h:1.8,t:.45,wealth:ALLC,tris:12,name:'rammed loess yard wall'},
  hurdleFence:{slot:'yard.wall',h:1.2,t:.1,wealth:PM,tris:12,name:'hurdle fence'},
  abatis:   {slot:'yard.wall',h:1.4,t:.8,wealth:ALL,tris:30,name:'abatis of thorn and slab'},
  gate:     {slot:'yard.gate',w:1.8,wealth:ALLC,tris:60,name:'plank gate on slab posts'},
  parabGate:{slot:'yard.gate',w:2.4,wealth:CIV,tris:240,gaudi:true,name:'parabolic gate'},
  pen:      {slot:'yard.pen',r:1.8,wealth:ALL,tris:100,name:'dry-stone pen'},
  /* dress */
  dungStack:{slot:'dress',wealth:ALLC,tris:40,fuel:true,name:'dung-cake fuel stack'},
  paint:    {slot:'dress',wealth:PM,tris:20,yuni:true,name:'Tiebele band round the door'},
  blueDoor: {slot:'dress',wealth:MR,tris:20,yuni:true,name:'blue-wash door surround'},
  torons:   {slot:'dress',wealth:['middle'],tris:40,yuni:true,name:'basalt pegs (torons in stone)'},
  pinnacles:{slot:'dress',wealth:MR,tris:40,yuni:true,gateOnly:true,name:'two mud cones at the gate'},
  patch:    {slot:'dress',wealth:PM,tris:20,name:'a mismatched repair'},
  trencadis:{slot:'dress',wealth:CIV,tris:30,gaudi:true,name:'trencadis band of broken pots'},
  wavy:     {slot:'dress',wealth:CIV,tris:120,gaudi:true,name:'wavy parapet'}
 };

 const OCC=['farmer','herder','roper','outlaw','salt'];
 const FRAMES={
  longhouse:{wealth:PM,site:['basalt','tuff']},
  compound:{wealth:ALL,site:['loess']},
  dugout:{wealth:P,site:['loess']},
  corbel:{wealth:P,site:['basalt']},
  claim:{wealth:P,site:['basalt','loess','tuff']},
  towerhouse:{wealth:MR,site:['basalt','tuff']}
 };
 const OCC_FRAMES={
  farmer:[['compound',4],['longhouse',4],['dugout',2],['towerhouse',2],['claim',1]],
  herder:[['corbel',5],['longhouse',3],['claim',2],['compound',1],['towerhouse',1]],
  roper:[['longhouse',4],['compound',3],['claim',3],['towerhouse',1]],
  outlaw:[['towerhouse',4],['dugout',3],['claim',3],['longhouse',1],['compound',1]],
  salt:[['claim',5],['compound',3],['longhouse',1]]
 };
 const OCC_SITE={farmer:[['loess',5],['basalt',4],['tuff',1]],herder:[['basalt',6],['loess',3],['tuff',1]],
  roper:[['basalt',5],['loess',4],['tuff',1]],outlaw:[['basalt',7],['loess',2],['tuff',1]],salt:[['loess',5],['basalt',4]]};
 const CIVIC=['waypost','granary','hall','waystation'];
 const LOT={poor:[14.4,13.2],middle:[16.8,15.6],rich:[20.4,18],civic:[21.6,19.2]};
 const WEALTH={
  poor:{frame:[['claim',1]],occ:[['farmer',4],['herder',3],['roper',2],['outlaw',1],['salt',2]],
   age:[['claim',3],['settled',5],['old',2]],wear:[['sound',3],['patched',5],['failing',1]],yuni:[['none',4],['door',4],['full',2]],
   h:2.7,win:[['shuttered',4],['slit',3],['gut',2],['vents',1]],blank:.35,door:[['plankDoor',4],['feltDoor',2],['hideDoor',1]],ntop:[0,1],extraAnn:[0,1]},
  middle:{frame:[['claim',1]],occ:[['farmer',4],['herder',2],['roper',3],['outlaw',1],['salt',1]],
   age:[['settled',6],['old',4]],wear:[['sound',6],['patched',4],['failing',.3]],yuni:[['none',2],['door',5],['full',3]],
   h:2.7,win:[['shuttered',4],['gut',3],['slit',2]],blank:.25,door:[['slabDoor',4],['plankDoor',3]],ntop:[0,2],extraAnn:[1,2]},
  rich:{frame:[['claim',1]],occ:[['farmer',3],['herder',2],['roper',2],['outlaw',1]],
   age:[['settled',4],['old',6]],wear:[['sound',8],['patched',2]],yuni:[['door',4],['full',6]],
   h:3.0,win:[['shuttered',5],['gut',3]],blank:.2,door:[['slabDoor',1]],ntop:[1,2],extraAnn:[1,3]},
  civic:{frame:[['claim',1]],occ:[['farmer',1]],age:[['old',1]],wear:[['sound',1]],yuni:[['full',1]],
   h:3.0,win:[['shuttered',3],['gut',2]],blank:.3,door:[['slabDoor',1]],ntop:[0,1],extraAnn:[0,1]}
 };
 const CAP={poor:3000,middle:7000,rich:14000,civic:20000};
 const FRAME_TRIS={poor:0,middle:0,rich:0,civic:0};
 const CELL_TRIS=160,STOREY_TRIS=120;

 /* ---------------------------------------------------------------- draws shared by frame and style (keyed by name) */
 function occOf(seed,wealth,o){return o.occupant&&OCC.indexOf(o.occupant)>=0?o.occupant:pickW(seed,'occ',WEALTH[wealth].occ);}
 function siteOf(seed,occ,o){return o.site&&['basalt','loess','tuff'].indexOf(o.site)>=0?o.site:pickW(seed,'site',OCC_SITE[occ]);}
 function ageOf(seed,wealth){return pickW(seed,'age',WEALTH[wealth].age);}
 function wearOf(seed,wealth,o){return o.abandoned?'failing':pickW(seed,'wear',WEALTH[wealth].wear);}
 function maxSpan(wealth){return wealth==='rich'||wealth==='civic'?SPAN_BIG:SPAN;}

 /* ---------------------------------------------------------------- cells and blocks */
 /* a cell: {id, block, x0,x1,z0,z1 (outer faces), h, storeys, round, wall, t, use, ext:{S,N,E,W} edges open to the air} */
 function cell(id,block,x0,z0,w,d,h,wall,use,o){o=o||{};return{id,block,x0:r2(x0),x1:r2(x0+w),z0:r2(z0),z1:r2(z0+d),h,storeys:o.storeys==null?1:o.storeys,
  round:!!o.round,wall,t:PARTS[wall].t,use,post:!!o.post};}
 const W_=c=>r2(c.x1-c.x0),D_=c=>r2(c.z1-c.z0);
 /* the clear span: the shorter inner dimension (the roof runs across it) */
 const spanOf=c=>r2(Math.min(W_(c),D_(c))-2*c.t);
 /* outer depth on the grid for a wished clear span and a wall */
 const outerFor=(span,wall)=>Math.max(MOD*4,gDown(span+2*PARTS[wall].t));
 function edgeLen(c,e){return e==='S'||e==='N'?W_(c):D_(c);}
 /* an edge is outside unless another cell's face lies on it over most of its length */
 function exterior(cells,c,e){if(c.round)return true;
  for(const q of cells){if(q===c)continue;
   let lineA,lineB,a0,a1,b0,b1;
   if(e==='S'){lineA=c.z1;lineB=q.z0;a0=c.x0;a1=c.x1;b0=q.x0;b1=q.x1;}
   else if(e==='N'){lineA=c.z0;lineB=q.z1;a0=c.x0;a1=c.x1;b0=q.x0;b1=q.x1;}
   else if(e==='E'){lineA=c.x1;lineB=q.x0;a0=c.z0;a1=c.z1;b0=q.z0;b1=q.z1;}
   else{lineA=c.x0;lineB=q.x1;a0=c.z0;a1=c.z1;b0=q.z0;b1=q.z1;}
   if(Math.abs(lineA-lineB)>1e-3)continue;
   const ov=Math.min(a1,b1)-Math.max(a0,b0);if(ov>(a1-a0)-.6)return false;}
  return true;}
 /* is a point along an edge (with half-width hw) behind another cell's wall? */
 function covered(cells,c,e,pos,hw){const line=e==='S'?c.z1:e==='N'?c.z0:e==='E'?c.x1:c.x0;
  for(const q of cells){if(q===c)continue;
   const opp=e==='S'?q.z0:e==='N'?q.z1:e==='E'?q.x0:q.x1;if(Math.abs(opp-line)>1e-3)continue;
   const a0=e==='S'||e==='N'?q.x0:q.z0,a1=e==='S'||e==='N'?q.x1:q.z1;if(pos+hw>a0+1e-3&&pos-hw<a1-1e-3)return true;}
  if(c.ext&&c.ext[e]===false)return true;return false;}
 function blocksOf(cells){const B={};for(const c of cells){const b=B[c.block]||(B[c.block]={id:c.block,cells:[],x0:1e9,x1:-1e9,z0:1e9,z1:-1e9,storeys:1,h:0,round:false});
  b.cells.push(c.id);b.x0=Math.min(b.x0,c.x0);b.x1=Math.max(b.x1,c.x1);b.z0=Math.min(b.z0,c.z0);b.z1=Math.max(b.z1,c.z1);
  b.storeys=Math.max(b.storeys,c.storeys);b.h=Math.max(b.h,c.h);b.round=b.round||c.round;b.t=c.t;}
  return Object.keys(B).sort().map(k=>B[k]);}

 /* ---------------------------------------------------------------- frames */
 function pickFrame(seed,wealth,occ,site){
  const ok=OCC_FRAMES[occ].filter(e=>FRAMES[e[0]].wealth.indexOf(wealth)>=0&&FRAMES[e[0]].site.indexOf(site)>=0);
  if(ok.length)return pickW(seed,'frameK',ok);
  return site==='loess'?'compound':(wealth==='rich'?'towerhouse':'longhouse');}
 function heavyWall(seed,wealth,site){
  if(site==='loess')return pickW(seed,'wallL',[['rammed',6],['banco',4]]);
  if(site==='tuff'&&(wealth==='rich'||wealth==='civic'))return pickW(seed,'wallT',[['tuff',6],['rubble',4]]);
  return'rubble';}
 const SPANS={poor:[[2.4,2],[3.0,4],[3.6,3]],middle:[[3.0,3],[3.6,5]],rich:[[3.0,2],[3.6,4],[4.2,3]],civic:[[3.6,3],[4.2,4]]};
 const spanPick=(seed,wealth,name,max)=>{const L=SPANS[wealth].filter(e=>e[0]<=max+EPS);return pickW(seed,name,L.length?L:[[2.4,1]]);};

 /* a row of cells along x in one block, its back face at z0 */
 function row(seed,wealth,name,blockId,n,D,z0,h,wall,uses,lens,xMid){
  const tot=lens.reduce((a,b)=>a+b,0);let x=g6(xMid-tot/2);const out=[];
  for(let i=0;i<n;i++){out.push(cell(name+i,blockId,x,z0,lens[i],D,h,wall,uses[i]));x=r2(x+lens[i]);}
  return out;}

 function frameOf(seed,wealth,kind,o){o=o||{};
  const M=WEALTH[wealth],lot={w:LOT[wealth][0],d:LOT[wealth][1]},hx=lot.w/2,hz=lot.d/2,side=.6,back=.6;
  const occ=wealth==='civic'?'civic':occOf(seed,wealth,o),site=siteOf(seed,wealth==='civic'?'farmer':occ,o);
  const age=ageOf(seed,wealth),h=M.h;
  let K=wealth==='civic'?'civic':(o.kind&&FRAMES[o.kind]&&FRAMES[o.kind].wealth.indexOf(wealth)>=0?o.kind:pickFrame(seed,wealth,occ,site));
  const building=wealth==='civic'?(o.building&&CIVIC.indexOf(o.building)>=0?o.building:CIVIC[irng(seed,'civic',0,3)]):null;
  let cells=[],yard=null,bank=null,frameKind=K;
  const wallH=heavyWall(seed,wealth,site);
  const usesFor=n=>{const byre=(occ==='farmer'||occ==='herder')&&n>=2&&wealth!=='rich';
   const base=n===1?['cottage']:n===2?(byre?['cottage','byre']:['hearth','sleep']):['hearth','sleep','store','sleep'].slice(0,n);
   if(byre&&n>=3)base[n-1]='byre';if(occ==='salt'&&n>=2)base[1]='bunk';return base;};
  const lenRange=wealth==='poor'?[4,7]:wealth==='middle'?[5,8]:[6,9];
  if(K==='longhouse'){
   const span=spanPick(seed,wealth,'span',maxSpan(wealth)),D=outerFor(span,wallH);
   let n=irng(seed,'cells',wealth==='poor'?2:3,wealth==='poor'?3:4);if(age==='claim')n=2;if(age==='old')n=Math.min(4,n+1);
   let lens=[];for(let i=0;i<n;i++)lens.push(r2(MOD*irng(seed,'len.'+i,lenRange[0],lenRange[1])));
   while(n>1&&lens.reduce((a,b)=>a+b,0)>lot.w-2*side-2*2.4){n--;lens.pop();}
   const z0=g6(-hz+back+2.4);
   cells=row(seed,wealth,'c','b0',n,D,z0,h,wallH,usesFor(n),lens,0);
  }else if(K==='claim'){
   const wall=pickW(seed,'wallC',site==='loess'?[['felt',5],['plank',3],['wattle',3]]:[['felt',5],['plank',3],['wattle',2]]);
   const span=spanPick(seed,wealth,'span',SPAN),D=outerFor(span,wall),len=r2(MOD*irng(seed,'len.0',5,7));
   cells=[cell('c0','b0',g6(-len/2),g6(-hz+back+2.4),len,D,2.4,wall,'cottage')];
  }else if(K==='corbel'){
   let n=age==='claim'?1:irng(seed,'cells',1,3);const Ds=[];
   for(let i=0;i<n;i++)Ds.push(outerFor(pickW(seed,'span.'+i,[[2.4,3],[3.0,4]]),'rubble'));
   while(Ds.length>1&&Ds.reduce((a,b)=>a+b,0)+(Ds.length-1)*MOD>lot.w-2*side)Ds.pop();n=Ds.length;
   const tot=Ds.reduce((a,b)=>a+b,0)+(n-1)*MOD;let x=g6(-tot/2);const z0=g6(-hz+back+2.4);
   const uses=n===1?['cottage']:n===2?['cottage','store']:['cottage','store','store'];
   for(let i=0;i<n;i++){cells.push(cell('c'+i,'b'+i,x,z0,Ds[i],Ds[i],2.1,'rubble',uses[i],{round:true}));x=r2(x+Ds[i]+MOD);}
  }else if(K==='dugout'){
   let n=age==='claim'?1:irng(seed,'cells',1,3);const wall='rammed',t=PARTS[wall].t;
   const span=spanPick(seed,wealth,'span',SPAN),W=outerFor(span,wall),dep=r2(MOD*irng(seed,'dep',8,10));
   while(n>1&&n*W+(n-1)*MOD>lot.w-2*side)n--;
   const tot=n*W+(n-1)*MOD;let x=g6(-tot/2);const z0=g6(-hz+back+1.2);
   const uses=n===1?['cottage']:n===2?['cottage','store']:['hearth','sleep','store'];
   for(let i=0;i<n;i++){cells.push(cell('c'+i,'b'+i,x,z0,W,dep,2.4,wall,uses[i]));x=r2(x+W+MOD);}
   bank={x0:r2(-hx+side),x1:r2(hx-side),z0:r2(-hz+back),z1:r2(z0+dep-MOD*2),top:r2(2.4+.9)};
   if(t>MOD)bank.t=t;
  }else if(K==='compound'||(K==='civic'&&building==='waystation')){
   frameKind=K==='civic'?'civic':'compound';
   const wall=K==='civic'?(site==='loess'?'rammed':'rubble'):(site==='loess'?wallH:'rammed');
   const span=spanPick(seed,wealth,'span',maxSpan(wealth)),D=outerFor(span,wall);
   let nb=irng(seed,'back',wealth==='poor'?1:2,wealth==='poor'?2:3);if(age==='claim')nb=1;
   let ns=age==='claim'?0:irng(seed,'sides',wealth==='poor'?0:1,2);
   const lens=[];for(let i=0;i<nb;i++)lens.push(r2(MOD*irng(seed,'len.'+i,lenRange[0],lenRange[1])));
   const fitW=()=>lens.reduce((a,b)=>a+b,0)+ns*D;
   while(fitW()>lot.w-2*side&&(lens.length>1||ns>0)){if(ns>0)ns--;else lens.pop();}
   nb=lens.length;
   const IW=Math.max(3.6,lens.reduce((a,b)=>a+b,0)),X0=g6(-(IW+ns*D)/2),X1=r2(X0+IW+ns*D),z0=g6(-hz+back+1.2);
   const n=nb+ns,uses=K==='civic'?['hearth','bunk','byre','store','bunk'].slice(0,n):usesFor(Math.max(1,n));
   const sideLen=r2(D+MOD*irng(seed,'slen',5,7)),zs=r2(z0+D);
   let x=r2(X0+(ns>=2?D:0));for(let i=0;i<nb;i++){cells.push(cell('c'+i,'b'+i,x,z0,lens[i],D,h,wall,uses[i]||'store'));x=r2(x+lens[i]);}
   if(ns>=1)cells.push(cell('c'+nb,'b'+nb,r2(X1-D),z0,D,sideLen,h,wall,uses[nb]||'store'));
   if(ns>=2)cells.push(cell('c'+(nb+1),'b'+(nb+1),X0,z0,D,sideLen,h,wall,uses[nb+1]||'store'));
   const zf=g6(Math.min(hz-1.2,z0+sideLen+2.4));
   yard={x0:X0,x1:X1,z0:zs,z1:zf};
  }else if(K==='towerhouse'||(K==='civic'&&building==='hall')){
   frameKind=K==='civic'?'civic':'towerhouse';
   const wall=K==='civic'?(site==='loess'?'rammed':'tuff'):wallH;
   const span=maxSpan(wealth),D=outerFor(span,wall),z0=g6(-hz+back+2.4); /* a tower's room holds its stair */
   const side1=u(seed,'twSide',1)<.5?-1:1,nw=irng(seed,'wing',1,wealth==='middle'?2:3);
   const spanW=spanPick(seed,wealth,'spanW',maxSpan(wealth)),Dw=outerFor(spanW,wall);
   const lens=[];for(let i=0;i<nw;i++)lens.push(r2(MOD*irng(seed,'len.'+i,lenRange[0],lenRange[1]-1)));
   while(lens.length>1&&D+lens.reduce((a,b)=>a+b,0)>lot.w-2*side)lens.pop();
   if(D+lens[0]>lot.w-2*side)lens[0]=gDown(lot.w-2*side-D);
   const nwing=lens.length,tot=D+lens.reduce((a,b)=>a+b,0);let x=g6(-tot/2);
   const uses=K==='civic'?['hall','sleep','store']:['hearth','sleep','store'];
   const tw=cell('t0','b0',side1<0?x:r2(x+tot-D),z0,D,D,h,wall,K==='civic'?'study':'lookout',{storeys:2});
   let wx=side1<0?r2(x+D):x;const wing=[];
   for(let i=0;i<nwing;i++){wing.push(cell('c'+i,'b1',wx,r2(z0+D-Dw),lens[i],Dw,h,wall,uses[i]));wx=r2(wx+lens[i]);}
   cells=[tw].concat(wing);
  }else{ /* civic: waypost (a shrine cell and a travellers' room) or the granary */
   frameKind='civic';const z0=g6(-hz+back+2.4);
   if(building==='granary'){const wall=site==='loess'?'rammed':'rubble',D=outerFor(SPAN_BIG,wall),len=r2(MOD*irng(seed,'len.0',9,11));
    cells=[cell('c0','b0',g6(-len/2),z0,len,D,3.3,wall,'granary')];}
   else{const wall=site==='loess'?'rammed':'tuff',D=outerFor(SPAN_BIG,wall),l0=r2(MOD*irng(seed,'len.0',7,9)),l1=r2(MOD*irng(seed,'len.1',6,7));
    cells=row(seed,wealth,'c','b0',2,D,z0,3.3,wall,['shrine','bunk'],[l0,l1],0);}
  }
  for(const c of cells){c.ext={};for(const e of['S','N','E','W'])c.ext[e]=exterior(cells,c,e);}
  if(bank)for(const c of cells){c.ext.N=false;c.ext.E=false;c.ext.W=false;}
  const blocks=blocksOf(cells);
  /* annex spots: outside a cell's outer edge, inside the lot's 0.6 m margin, not over a yard or the bank */
  const spots=[];
  const inLot=(x0,x1,z0,z1)=>x0>=-hx+side-EPS&&x1<=hx-side+EPS&&z0>=-hz+back-EPS&&z1<=hz-1.2+EPS;
  if(frameKind!=='dugout'){
   for(const c of cells){if(c.round)continue;
    for(const e of['N','E','W']){if(!c.ext[e])continue;
     let x0,x1,z0,z1;
     if(e==='N'){x0=c.x0;x1=c.x1;z1=c.z0;z0=r2(-hz+back);}
     else if(e==='E'){z0=c.z0;z1=c.z1;x0=c.x1;x1=r2(hx-side);}
     else{z0=c.z0;z1=c.z1;x1=c.x0;x0=r2(-hx+side);}
     const along=e==='N'?r2(x1-x0):r2(z1-z0),out=e==='N'?r2(z1-z0):r2(x1-x0);
     if(along>=1.2-EPS&&out>=1.2-EPS&&inLot(x0,x1,z0,z1))spots.push({cell:c.id,edge:e,x0,x1,z0,z1,along,out});}}}
  else{ /* a dugout's spots are in front of the bank, beside its doors */
   const zf=r2(cells[0].z1),z1=r2(hz-1.2);
   spots.push({cell:cells[0].id,edge:'S',x0:r2(-hx+side),x1:cells[0].x0,z0:zf,z1,along:r2(z1-zf),out:r2(cells[0].x0+hx-side)});
   const cl=cells[cells.length-1];spots.push({cell:cl.id,edge:'S',x0:cl.x1,x1:r2(hx-side),z0:zf,z1,along:r2(z1-zf),out:r2(hx-side-cl.x1)});}
  /* the front yard (pen, dung stack) between the cells and the lot front */
  const zFront=Math.max(...cells.map(c=>c.z1)),front={x0:r2(-hx+side),x1:r2(hx-side),z0:r2(zFront),z1:r2(hz-.6)};
  /* free-standing spots, last: the yard's front corners (a compound) or the front yard's */
  let R;
  if(yard){const sides=cells.filter(c=>c.z1>yard.z0+EPS);let fx0=yard.x0,fx1=yard.x1;
   for(const c of sides){if((c.x0+c.x1)/2<0)fx0=Math.max(fx0,c.x1);else fx1=Math.min(fx1,c.x0);}
   R={x0:r2(fx0),x1:r2(fx1),z0:yard.z0,z1:r2(yard.z1-.6),inYard:true};}
  else R={x0:front.x0,x1:front.x1,z0:r2(front.z0+1.2),z1:r2(front.z1-.3),inYard:false};
  if(R.x1-R.x0>=2.4&&R.z1-R.z0>=1.2)for(const sd of[-1,1])spots.push({cell:null,edge:'F',side:sd,x0:R.x0,x1:R.x1,z0:R.z0,z1:R.z1,
   along:r2(Math.min(3.6,(R.x1-R.x0)/2)),out:r2(R.z1-R.z0),inYard:R.inYard});
  const F={kind:frameKind,building,module:MOD,occupant:occ,site,age,cells,blocks,spots:spots.filter(s=>s.along>=1.2&&s.out>=1.2),yard,bank,front,
   storeys:Math.max(...cells.map(c=>c.storeys)),maxSpan:maxSpan(wealth)};
  return{lot,frame:F};}

 /* ---------------------------------------------------------------- style */
 function styleOf(seed,wealth,F,o){o=o||{};const M=WEALTH[wealth];
  const S={occupant:F.occupant,site:F.site,age:F.age,wear:wearOf(seed,wealth,o),yuni:pickW(seed,'yuni',M.yuni),building:F.building};
  if(o.abandoned)S.abandoned=true;
  S.win=pickW(seed,'win',M.win);
  S.door=F.occupant==='outlaw'?'barred':pickW(seed,'door',M.door);
  if((wealth==='poor'||wealth==='middle')&&F.occupant!=='outlaw'&&u(seed,'salvage',1)<1/12)S.door='salvageDoor';
  return S;}

 /* ---------------------------------------------------------------- slot filling */
 function roofFor(seed,c,F,wealth){
  if(F.kind==='corbel')return'corbel';if(F.kind==='dugout')return'earth';
  if(c.use==='shrine'||c.use==='granary')return'vault';
  const w=c.wall;
  if(PARTS[w].light)return w==='felt'?'feltRoof':pickW(seed,c.id+'.roof',[['feltRoof',5],['thatch',3]]);
  const thatchy=F.occupant==='farmer'?2:.5;
  if(c.storeys>1||F.occupant==='outlaw'&&F.kind==='towerhouse')return'mud';
  if(F.site==='loess')return pickW(seed,c.id+'.roof',[['mud',8],['thatch',thatchy]]);
  return pickW(seed,c.id+'.roof',[['sod',8],['thatch',thatchy]]);}

 function openingSlots(c,F){ /* [{key, edge, storey, n, of, len}] every opening slot of a cell */
  const out=[];
  for(const e of['S','N','E','W']){if(!c.ext[e])continue;
   const len=edgeLen(c,e),n=c.round?1:Math.max(1,Math.floor((len-2*c.t)/2.4+EPS)),inner=len-2*c.t;
   for(let i=0;i<n;i++){const uu=c.round?0:-inner/2+inner*(i+.5)/n,mid=e==='S'||e==='N'?(c.x0+c.x1)/2+uu:(c.z0+c.z1)/2+uu;
    if(covered(F.cells,c,e,mid,c.round?.4:Math.min(.75,inner/n/2)))continue;
    for(let s=0;s<c.storeys;s++)out.push({key:c.id+'.'+e+'.'+s+'.'+i,cell:c.id,edge:e,storey:s,n:i,of:n,len});}}
  return out;}
 /* the door edge of a block: toward the yard in a compound (the side cells face in), else the front */
 function doorEdge(c,F){if(F.yard&&c.z1>F.yard.z0+EPS&&D_(c)>W_(c)+EPS)return(c.x0+c.x1)/2>(F.yard.x0+F.yard.x1)/2?'W':'E';return'S';}

 function fill(seed,wealth,F,S){const slots={},cs=F.cells,byId={};for(const c of cs)byId[c.id]=c;
  for(const c of cs){slots[c.id+'.wall']=c.wall;slots[c.id+'.roof']=roofFor(seed,c,F,wealth);}
  /* doors: one a block, on its door cell's door edge at the slot nearest the middle; a byre's end door */
  const doorKeys={};
  for(const b of F.blocks){const bc=b.cells.map(id=>byId[id]);
   const dc=bc.find(c=>c.storeys>1)||bc.find(c=>c.use==='hearth'||c.use==='cottage'||c.use==='shrine'||c.use==='lookout'||c.use==='study')||bc[0];
   const e=doorEdge(dc,F),sl=openingSlots(dc,F).filter(q=>q.edge===e&&q.storey===0);if(!sl.length)continue;
   const q=sl[Math.floor((sl.length-1)/2)];
   let d=S.door;if(F.kind==='civic'&&(dc.use==='shrine'))d='parabDoor';
   else if(F.kind==='civic')d='slabDoor';
   else if(PARTS[dc.wall].light&&d==='slabDoor')d='plankDoor';
   else if(dc.wall==='felt'&&S.door!=='barred')d=pickW(seed,'feltD',[['feltDoor',3],['hideDoor',2]]);
   if(PARTS[d].wealth.indexOf(wealth)<0)d='plankDoor';
   if(d==='salvageDoor'&&Object.keys(slots).some(k=>slots[k]==='salvageDoor'))d='plankDoor';
   slots[q.key]=d;doorKeys[b.id]=q.key;
   const by=bc.find(c=>c.use==='byre');
   if(by&&by!==dc){const be=by.ext.E?'E':by.ext.W?'W':null;if(be){const bq=openingSlots(by,F).find(x=>x.edge===be&&x.storey===0);if(bq)slots[bq.key]='hurdle';}}}
  /* windows */
  for(const c of cs){const os=openingSlots(c,F),glassDone={};
   for(const q of os){if(slots[q.key])continue;
    let w=S.win;if(F.kind==='civic'&&c.use==='shrine')w='oculus';
    if(u(seed,'blank.'+q.key,3)<WEALTH[wealth].blank)w='blank';
    if(c.use==='byre'||c.use==='store'||c.use==='granary')w=u(seed,'vent.'+q.key,1)<.5?'vents':'blank';
    if(c.wall==='felt')w=w==='blank'?'blank':'gut';
    if(wealth==='rich'&&q.edge==='S'&&!glassDone[c.id]&&w!=='blank'&&c.use!=='byre'){w='glazed';glassDone[c.id]=1;}
    if(c.storeys>1&&q.storey>0&&F.occupant==='outlaw')w='slit';
    if(F.occupant==='outlaw'&&q.edge==='S'&&q.storey===0&&w!=='blank')w='slit';
    slots[q.key]=w;}}
  /* roof tops: a chimney over the hearth, reach for a used flat roof */
  for(const c of cs){const r=slots[c.id+'.roof'],flat=!!PARTS[r].flat;let n=0;const put=p=>{slots[c.id+'.top.'+(n++)]=p;};
   if(c.use==='hearth'||c.use==='cottage'||c.use==='lookout'||(F.kind==='civic'&&c.use==='bunk'))put(r==='corbel'||r==='earth'||r==='feltRoof'||c.wall==='banco'?'potChimney':'chimney');
   if(c.use==='shrine')put('bellcote');
   const nt=irng(seed,c.id+'.ntop',WEALTH[wealth].ntop[0],WEALTH[wealth].ntop[1]);
   if(flat&&c.storeys===1&&nt>0){const used=pickW(seed,c.id+'.use',[['jars',3],['rack',F.occupant==='herder'||F.occupant==='roper'?4:2],['pergola',1]]);put(used);put('ladder');}
   else if(!flat&&(r==='sod'||r==='feltRoof')&&nt>0&&wealth!=='rich'&&wealth!=='civic')put('weights');}
  /* annexes: what the occupant must have, then extras, at the free spots */
  const need={farmer:['granary','cistern'],herder:[],roper:['waxShed'],outlaw:[],salt:['saltStore'],civic:[]}[F.occupant].slice();
  if(F.occupant==='farmer'&&!cs.some(c=>c.use==='byre')&&wealth!=='rich')need.push('byre');
  if(F.occupant==='roper'&&wealth!=='poor'&&u(seed,'hoist',1)<.35)need.push('hoist');
  if(F.kind==='civic'&&F.building==='granary')need.push('cistern');
  const extras=pickW(seed,'nAnn',[[WEALTH[wealth].extraAnn[0],1],[WEALTH[wealth].extraAnn[1],1]])+(F.age==='old'?1:0);
  for(let i=0;i<extras;i++)need.push(pickW(seed,'ann.x'+i,[['leanTo',4],['cistern',2],['granary',1]]));
  const used={},placed=[],hx=H_LOT(wealth).w/2,hz=H_LOT(wealth).d/2;
  const clear=(r,s)=>r&&r.x0>=-hx+.6-EPS&&r.x1<=hx-.6+EPS&&r.z0>=-hz+.6-EPS&&r.z1<=hz-.6+EPS&&!cs.some(c=>overlap(r,c))&&
   !(F.yard&&!s.inYard&&overlap(r,F.yard))&&!(F.bank&&overlap(r,F.bank))&&!placed.some(q=>overlap(r,q));
  for(const p of need){const A=PARTS[p];if(A.wealth.indexOf(wealth)<0)continue;
   let best=-1;for(let k=0;k<F.spots.length;k++){if(used[k])continue;const s=F.spots[k];
    if(s.along>=A.w-EPS&&s.out>=A.d-EPS&&clear(rectAt(s,p),s)){best=k;break;}}
   if(best<0)continue;used[best]=1;placed.push(rectAt(F.spots[best],p));slots['ann.'+best]=p;}
  /* the yard */
  if(F.yard){slots['yard.wall']=F.site==='loess'?'rammedWall':'drystone';slots['yard.gate']=F.kind==='civic'?'parabGate':'gate';}
  else if(F.occupant==='outlaw')slots['yard.wall']='abatis',slots['yard.gate']='gate';
  else if(F.age!=='claim'&&u(seed,'fence',1)<(wealth==='poor'?.35:.6)){slots['yard.wall']=pickW(seed,'fenceK',F.site==='loess'?[['rammedWall',4],['hurdleFence',3]]:[['drystone',5],['hurdleFence',2]]);
   if(PARTS[slots['yard.wall']].wealth.indexOf(wealth)<0)slots['yard.wall']='drystone';slots['yard.gate']='gate';}
  const penRoom=['longhouse','corbel','claim','towerhouse'].indexOf(F.kind)>=0&&F.front.z1-F.front.z0>=2*PARTS.pen.r+.9&&
   !placed.some(q=>overlap(q,penBox(seed,F)));
  if(penRoom&&(F.occupant==='herder'||(F.occupant==='farmer'&&u(seed,'pen',1)<.3)))slots['yard.pen']='pen';
  /* dress */
  let di=0;const dress=p=>{slots['dress.'+(di++)]=p;};
  dress('dungStack');
  if(F.kind==='civic'){dress('trencadis');if(F.building==='hall')dress('wavy');}
  else{
   if(S.yuni!=='none'){dress(wealth==='poor'?'paint':'blueDoor');}
   if(S.yuni==='full'){if(wealth==='middle'&&(cs[0].wall==='rubble'||cs[0].wall==='rammed'))dress('torons');
    if(slots['yard.gate']&&wealth!=='poor')dress('pinnacles');}
   if(S.wear!=='sound'&&wealth!=='rich'){dress('patch');if(S.wear==='failing')dress('patch');}}
  return slots;}

 /* ---------------------------------------------------------------- geometry the drawer and the rules share */
 /* every opening as {slot, cell, edge, storey, x, z (on the outer face), u (along the edge from its middle), w, y0, y1, part} */
 function openings(H){const F=H.frame,out=[],byId={};for(const c of F.cells)byId[c.id]=c;
  for(const k in H.slots){const m=/^(\w+)\.([SNEW])\.(\d+)\.(\d+)$/.exec(k);if(!m)continue;
   const c=byId[m[1]],id=H.slots[k],p=PARTS[id];if(!c||!p||id==='blank')continue;
   const e=m[2],s=+m[3],i=+m[4],len=edgeLen(c,e),n=c.round?1:Math.max(1,Math.floor((len-2*c.t)/2.4+EPS));
   const inner=len-2*c.t,uu=c.round?0:-inner/2+inner*(i+.5)/n;
   let x,z;if(e==='S'||e==='N'){x=r3((c.x0+c.x1)/2+uu);z=e==='S'?c.z1:c.z0;}else{z=r3((c.z0+c.z1)/2+uu);x=e==='E'?c.x1:c.x0;}
   const y=s*c.h;
   if(p.slot==='door')out.push({slot:k,cell:c.id,edge:e,storey:s,x,z,u:r3(uu),w:p.w,y0:r3(y),y1:r3(y+p.h),part:id,door:true});
   else out.push({slot:k,cell:c.id,edge:e,storey:s,x,z,u:r3(uu),w:p.w,y0:r3(y+p.y0),y1:r3(y+Math.min(p.y1,c.h-.15)),part:id});}
  return out;}
 /* an annex's footprint at its spot: centred along the spot's edge, against the cell's wall */
 function rectAt(s,pid){const p=PARTS[pid];if(!s||!p)return null;
  if(s.edge==='N'){const cx=(s.x0+s.x1)/2;return{x0:r2(cx-p.w/2),x1:r2(cx+p.w/2),z0:r2(s.z1-p.d),z1:s.z1,edge:'N',part:pid};}
  if(s.edge==='E'){const cz=(s.z0+s.z1)/2;return{x0:s.x0,x1:r2(s.x0+p.d),z0:r2(cz-p.w/2),z1:r2(cz+p.w/2),edge:'E',part:pid};}
  if(s.edge==='W'){const cz=(s.z0+s.z1)/2;return{x0:r2(s.x1-p.d),x1:s.x1,z0:r2(cz-p.w/2),z1:r2(cz+p.w/2),edge:'W',part:pid};}
  if(s.edge==='F'){const z1=s.z1,x0=s.side<0?s.x0:r2(s.x1-p.w);return{x0,x1:r2(x0+p.w),z0:r2(z1-p.d),z1,edge:'F',part:pid};}
  /* a dugout's front spots: the annex stands in front of the bank, its back to it */
  const cx=(s.x0+s.x1)/2;return{x0:r2(cx-p.d/2),x1:r2(cx+p.d/2),z0:s.z0,z1:r2(s.z0+p.w),edge:'S',part:pid};}
 function annexRect(H,k){return rectAt(H.frame.spots[k],H.slots['ann.'+k]);}
 function annexes(H){const out=[];for(const k in H.slots){const m=/^ann\.(\d+)$/.exec(k);if(!m)continue;const r=annexRect(H,+m[1]);if(r){r.slot=k;out.push(r);}}return out;}
 /* the pen: a ring in a front corner of the front yard (or the yard's free side) */
 function penAt(seed,F){const r=PARTS.pen.r,fr=F.front,sx=u(seed,'penSide',1)<.5?-1:1;
  return{cx:r2(sx<0?fr.x0+r+.3:fr.x1-r-.3),cz:r2(fr.z1-r-.3),r};}
 function penBox(seed,F){const p=penAt(seed,F);return{x0:p.cx-p.r,x1:p.cx+p.r,z0:p.cz-p.r,z1:p.cz+p.r};}
 function penOf(H){return H.slots['yard.pen']?penAt(H.seed,H.frame):null;}

 function needOf(H){const F=H.frame;let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;
  const add=(a,b,c,d)=>{x0=Math.min(x0,a);x1=Math.max(x1,b);z0=Math.min(z0,c);z1=Math.max(z1,d);};
  for(const c of F.cells)add(c.x0,c.x1,c.z0,c.z1);
  for(const a of annexes(H))add(a.x0,a.x1,a.z0,a.z1);
  if(F.bank)add(F.bank.x0,F.bank.x1,F.bank.z0,F.bank.z1);
  return{w:r2(x1-x0),d:r2(z1-z0),x0:r2(x0),x1:r2(x1),z0:r2(z0),z1:r2(z1),front:r2(H.lot.d/2-z1)};}
 const extraTris=H=>{let t=0;for(const c of H.frame.cells)t+=CELL_TRIS+STOREY_TRIS*(c.storeys-1)+(c.round?120:0);
  if(H.frame.bank)t+=80;if(H.slots['yard.wall'])t+=PARTS[H.slots['yard.wall']].tris*12;return t;};

 /* ---------------------------------------------------------------- interior: one kits/interiors body a cell */
 const IXW={poor:.15,middle:.35,rich:.6,civic:.5};
 const KIND={cottage:'cottage',hearth:'living',sleep:'bedroom',store:'store',byre:'stable',bunk:'dormitory',lookout:'living',
  study:'study',hall:'hall',shrine:'hall',granary:'store'};
 function octagon(cx,cz,R){const out=[];for(let i=0;i<8;i++){const a=Math.PI/8+i*Math.PI/4,Rv=R/Math.cos(Math.PI/8);out.push([r3(cx+Rv*Math.sin(a)),r3(cz+Rv*Math.cos(a))]);}return out;}
 /* the doorways between the cells of one block: two rectangular cells of a block that share a wall line over 1.2 m or more get
    one door at the middle of the shared stretch (0.8 m wide, 1.9 m high). A drawer with hollow walls cuts it in both cells'
    walls and hangs one leaf; the interior lists it as a door of both bodies. Round cells stand alone. */
 const LINK_W=.8,LINK_H=1.9;
 function links(H){const C=H.frame.cells,out=[];
  for(let a=0;a<C.length;a++)for(let b=a+1;b<C.length;b++){const A=C[a],B=C[b];if(A.block!==B.block||A.round||B.round)continue;
   let e=null,f=null,x,z,lo,hi;
   if(Math.abs(A.x1-B.x0)<1e-6){e='E';f='W';x=A.x1;lo=Math.max(A.z0,B.z0);hi=Math.min(A.z1,B.z1);}
   else if(Math.abs(B.x1-A.x0)<1e-6){e='W';f='E';x=A.x0;lo=Math.max(A.z0,B.z0);hi=Math.min(A.z1,B.z1);}
   else if(Math.abs(A.z1-B.z0)<1e-6){e='S';f='N';z=A.z1;lo=Math.max(A.x0,B.x0);hi=Math.min(A.x1,B.x1);}
   else if(Math.abs(B.z1-A.z0)<1e-6){e='N';f='S';z=A.z0;lo=Math.max(A.x0,B.x0);hi=Math.min(A.x1,B.x1);}
   if(!e||hi-lo<1.2+2*Math.max(A.t,B.t)-1e-6)continue;
   const m=r3((lo+hi)/2);if(e==='E'||e==='W')z=m;else x=m;
   out.push({id:'link.'+A.id+'.'+B.id,a:A.id,b:B.id,ea:e,eb:f,x:r3(x),z:r3(z),w:LINK_W,y0:0,y1:LINK_H});}
  return out;}
 function interior(H){const F=H.frame,byId={};for(const c of F.cells)byId[c.id]=c;
  const ops=openings(H).filter(o=>o.door&&o.storey===0),L=links(H),bodies=[],resident=F.kind!=='civic'||F.building==='hall';
  /* the home's hearth room is a cottage (bed, hearth, food and chest in one), so the house is a home whatever its other cells hold */
  let home=null;if(resident){home=F.cells.find(c=>['hearth','cottage','lookout'].indexOf(c.use)>=0)||F.cells.find(c=>ops.some(o=>o.cell===c.id))||F.cells[0];}
  for(const c of F.cells){
   const poly=c.round?octagon((c.x0+c.x1)/2,(c.z0+c.z1)/2,(c.x1-c.x0)/2):[[c.x0,c.z0],[c.x1,c.z0],[c.x1,c.z1],[c.x0,c.z1]];
   const doors=ops.filter(o=>o.cell===c.id).map(o=>({at:[o.x,o.z],w:Math.min(1.1,o.w)}))
    .concat(L.filter(l=>l.a===c.id||l.b===c.id).map(l=>({at:[l.x,l.z],w:l.w,link:l.id})));
   const levels=[];for(let s=0;s<c.storeys;s++)levels.push({h:r2(c.h-(s+1<c.storeys?.25:0))});
   const k0=c===home?'cottage':KIND[c.use]||'store';
   const prog=c.storeys>1?[[k0]].concat(Array.from({length:c.storeys-1},()=>[F.kind==='civic'?'study':'bedroom'])):[[k0]];
   const roof=PARTS[H.slots[c.id+'.roof']]&&PARTS[H.slots[c.id+'.roof']].flat?'flat':'gable';
   bodies.push({id:c.id,poly,y:0,levels,wall:c.t,slab:.25,roof,pitch:.36,inset:true,doors,program:prog});}
  const S=H.style,occ=F.occupant;
  const key='yu_fr_'+H.wealth+'_'+(F.building||occ)+'_'+F.site+'@'+H.seed;
  return{key,set:'yuni-frontier',name:'Yuni frontier '+(F.building||occ)+' ('+F.kind+', '+H.wealth+')',culture:H.wealth==='poor'||H.wealth==='middle'?'yuni-poor':'yuni-common',wealth:IXW[H.wealth],
   types:resident?['single-family dwelling']:['civic'],lot:[H.lot.w,H.lot.d],bodies,rooms:[],units:1,residence:resident,house:H.id,links:L,
   note:'made from record (YFMOD.interior): '+F.kind+', '+F.cells.length+' cells, '+S.site+', '+S.wear};}

 /* ---------------------------------------------------------------- rules */
 const slotKind=k=>/^\w+\.wall$/.test(k)&&k!=='yard.wall'?'wall':/^\w+\.roof$/.test(k)?'roof':/^\w+\.[SNEW]\.\d+\.\d+$/.test(k)?'opening':
  /^\w+\.top\.\d+$/.test(k)?'top':/^ann\.\d+$/.test(k)?'ann':k==='yard.wall'?'yard.wall':k==='yard.gate'?'yard.gate':k==='yard.pen'?'yard.pen':/^dress\.\d+$/.test(k)?'dress':'?';
 const overlap=(a,b)=>Math.min(a.x1,b.x1)-Math.max(a.x0,b.x0)>1e-3&&Math.min(a.z1,b.z1)-Math.max(a.z0,b.z0)>1e-3;
 const cellOf=(H,k)=>H.frame.cells.find(c=>c.id===k.split('.')[0]);
 const RULES={
  'known part':H=>Object.keys(H.slots).filter(k=>!PARTS[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'part in its slot':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];if(!p)return false;const sk=slotKind(k);
   if(sk==='opening')return p.slot!=='door'&&p.slot!=='window';return p.slot!==sk;}),
  'wealth':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.wealth.indexOf(H.wealth)<0;}),
  'Gaudi only on civic buildings':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.gaudi&&H.wealth!=='civic';}),
  'cells on the 0.6 m grid':H=>H.frame.cells.filter(c=>![c.x0,c.x1,c.z0,c.z1].every(onGrid)).map(c=>c.id),
  'no span past the timber':H=>H.frame.cells.filter(c=>{const w=H.slots[c.id+'.wall'],t=PARTS[w]?PARTS[w].t:c.t,
   sp=r2(Math.min(W_(c),D_(c))-2*t),r=PARTS[H.slots[c.id+'.roof']];
   const max=r&&r.vault?SPAN_BIG+.6:H.frame.maxSpan;return sp>max+EPS;}).map(c=>c.id+' span '+spanOf(c)),
  'wall is the frame\'s':H=>H.frame.cells.filter(c=>{const w=H.slots[c.id+'.wall'];return!PARTS[w]||Math.abs(PARTS[w].t-c.t)>.051;}).map(c=>c.id+' '+H.slots[c.id+'.wall']),
  'roof follows its wall':H=>H.frame.cells.filter(c=>{const r=PARTS[H.slots[c.id+'.roof']],w=H.slots[c.id+'.wall'];if(!r)return true;
   if(r.walls.indexOf(w)<0)return true;if(r.frames&&r.frames.indexOf(H.frame.kind)<0)return true;
   if((H.frame.kind==='corbel'||H.frame.kind==='dugout')&&H.slots[c.id+'.roof']!==(H.frame.kind==='corbel'?'corbel':'earth'))return true;return false;})
   .map(c=>c.id+' '+H.slots[c.id+'.roof']+' on '+H.slots[c.id+'.wall']),
  'one door a block':H=>{const bad=[],F=H.frame;for(const b of F.blocks){const d=Object.keys(H.slots).filter(k=>slotKind(k)==='opening'&&b.cells.indexOf(k.split('.')[0])>=0&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door'&&H.slots[k]!=='hurdle');
   if(d.length!==1)bad.push(b.id+' doors '+d.length);}return bad;},
  'doors on the ground':H=>Object.keys(H.slots).filter(k=>slotKind(k)==='opening'&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door'&&k.split('.')[2]!=='0'),
  'opening fits its bay':H=>{const bad=[],F=H.frame;for(const o of openings(H)){const c=F.cells.find(q=>q.id===o.cell),len=edgeLen(c,o.edge);
   const n=c.round?1:Math.max(1,Math.floor((len-2*c.t)/2.4+EPS)),bay=(len-2*c.t)/n;if(o.w>bay-.2+EPS&&!c.round)bad.push(o.slot);
   if(o.y1>(o.storey+1)*c.h+EPS)bad.push(o.slot+' above the wall');}return bad;},
  'salvage scarce':H=>{const n=Object.keys(H.slots).filter(k=>PARTS[H.slots[k]]&&PARTS[H.slots[k]].salvage).length;return n>1?['salvage parts '+n]:[];},
  'glass only rich, one pane a cell':H=>{const bad=[],per={};for(const k in H.slots){const p=PARTS[H.slots[k]];if(!p||!p.glass)continue;
   if(H.wealth!=='rich')bad.push(k);const c=k.split('.')[0];per[c]=(per[c]||0)+1;if(per[c]>1)bad.push(k+' second pane');}return bad;},
  'a fuel stack':H=>Object.keys(H.slots).some(k=>H.slots[k]==='dungStack')?[]:['no dung stack'],
  'a farmer keeps water and grain':H=>{if(H.frame.occupant!=='farmer')return[];const v=Object.keys(H.slots).map(k=>H.slots[k]);
   return(v.indexOf('cistern')>=0?[]:['no cistern']).concat(v.indexOf('granary')>=0?[]:['no granary']);},
  'an outlaw sees out but not in':H=>{if(H.frame.occupant!=='outlaw')return[];return openings(H).filter(o=>o.edge==='S'&&!o.door&&o.y0<1.8-EPS).map(o=>o.slot);},
  'used flat roof has a ladder':H=>{const bad=[];for(const c of H.frame.cells){const tops=Object.keys(H.slots).filter(k=>k.indexOf(c.id+'.top.')===0).map(k=>H.slots[k]);
   const r=PARTS[H.slots[c.id+'.roof']];
   for(const t of tops){const p=PARTS[t];if(!p)continue;if(p.flatOnly&&!(r&&r.flat))bad.push(c.id+' '+t+' on a pitched roof');if(p.pitchedOnly&&r&&r.flat)bad.push(c.id+' '+t+' on a flat roof');}
   if(tops.some(t=>PARTS[t]&&PARTS[t].use)&&tops.indexOf('ladder')<0)bad.push(c.id+' used roof without a ladder');}return bad;},
  'annexes clear of the house and each other':H=>{const A=annexes(H),bad=[],F=H.frame;
   for(let i=0;i<A.length;i++){for(const c of F.cells)if(overlap(A[i],c))bad.push(A[i].slot+' over '+c.id);
    const sp=F.spots[+A[i].slot.split('.')[1]];if(F.yard&&!(sp&&sp.inYard)&&overlap(A[i],F.yard))bad.push(A[i].slot+' in the yard');
    for(let j=i+1;j<A.length;j++)if(overlap(A[i],A[j]))bad.push(A[i].slot+' over '+A[j].slot);}return bad;},
  'on its lot':H=>{const n=H.need,bad=[],hx=H.lot.w/2,hz=H.lot.d/2;
   if(n.x0<-hx+.6-EPS||n.x1>hx-.6+EPS)bad.push('width '+n.x0+'..'+n.x1);
   if(n.z0<-hz+.6-EPS||n.z1>hz-.6+EPS)bad.push('depth '+n.z0+'..'+n.z1);
   const pen=penOf(H);if(pen&&(pen.cz-pen.r<H.frame.front.z0-EPS))bad.push('pen over the house');return bad;},
  'under its cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' over '+CAP[H.wealth]]:[]
 };

 function signature(H){const F=H.frame,S=H.style,ks=Object.keys(H.slots).sort();
  return[H.wealth,F.kind,F.building||F.occupant,F.site,S.age,S.wear,S.yuni,F.cells.map(c=>c.id+':'+W_(c)+'x'+D_(c)).join(';')].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');}

 const E=KMH.create({name:'YFMOD',idPrefix:'yfmod-',defaultWealth:'poor',parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,signature});
 return Object.assign(E,{openings,annexes,annexRect,penOf,interior,links,spanOf,OCC,CIVIC,FRAMES,MOD,LOT});
})();
if(typeof module!=='undefined')module.exports=YFMOD;
