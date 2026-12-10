/* ================================================================= HIGHLANDS FRONTIER: modular homesteads, the record (88p)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), order-free: every
   draw is keyed by (seed, name, salt), the name carrying the cell or slot id.
   The Hajlandsk frontier of the north basin (kits/highlands/PLAN-FRONTIER.md; the owner's decisions of 2026-12-09):
   highlanders who build in logs, settling a steppe that has no logs. A house is a chain or ring of CELLS, each one roof span
   wide (poles reach 4.2 m, a log cell or the tower 4.8 m), on a 0.6 m module. Where timber is dear the warm room is the one
   log room; on the lush south shore (register 'rustic') more of the house is log. Columnar basalt posts, lintels and
   gateposts are the signature; Jimjam brick (stoves, chimneys) and Iziz trim (orange shutters, a veranda) are light accents;
   hulk salvage (kits/north-basin NBHULK) only within reach of the old lake beds.
   Spec on core/modhouse/10-core-modhouse.js (KMODHOUSE.create):
     HLFR_MOD.house({id, world, wealth, seed, occupant, ground, wet, lean, beds, failing})
       occupant  farmer | herder | veteran | fisher | salvager | outlaw     (drawn from the seed when absent)
       ground    basalt | silt | upland                                    (the lot's ground)
       wet       0..1, the lot's wetness: the lush south shore leans rustic
       lean      none | iziz | jimjam                                      (which accent the road brings)
       beds      true when the lot is within reach of the old lake beds (hulk salvage allowed)
       failing   true on an abandoned site or a struggling farm (wear 'failing')
     HLFR_MOD.validate(H), .edit(H, delta), .signature(H), .setFit(fn); HLFR_MOD.OCCUPANTS, .GROUNDS, .LEANS, .WALL_T
   Slots: '<cell>.wall', '<cell>.<edge>.<n>' (openings; S is the street face, +z), '<cell>.roof', '<cell>.flue',
   '<cell>.ridge', 'ann.<n>', 'yard.<edge>.<n>', 'dress.<n>'. The interiors item comes at step HF2.
   Test: node kits/highlands/tests/test-hl-frontier.js. (File: kits/highlands/extra/88p-hl-fr-mod-record.js) */
const HLFR_MOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,irng,r2,r3}=KMH;
 const MOD=.6,EPS=1e-6;
 const ALL=['poor','middle','rich'],PM=['poor','middle'],MR=['middle','rich'],R=['rich'];

 /* the catalogue: 56 parts. wall t = thickness (m); carve = carved board; salvage = an NBHULK part (nb = its key);
    sill = window sill height (m); w, d = an annex's footprint (m) */
 const PARTS={
  /* walls (8) */
  w_rubble:   {slot:'wall',wealth:ALL,tris:60,t:.6,name:'mud-set basalt rubble'},
  w_column:   {slot:'wall',wealth:ALL,tris:110,t:.6,name:'split columnar basalt posts, rubble between'},
  w_sod:      {slot:'wall',wealth:PM,tris:50,t:.6,name:'cut sod blocks'},
  w_rammed:   {slot:'wall',wealth:ALL,tris:40,t:.45,name:'rammed lake silt'},
  w_saman:    {slot:'wall',wealth:PM,tris:40,t:.4,name:'mud brick (saman)'},
  w_turluk:   {slot:'wall',wealth:ALL,tris:40,t:.2,name:'whitewashed wattle and daub (turluk)'},
  w_log:      {slot:'wall',wealth:ALL,tris:180,t:.25,name:'round logs, corner-notched'},
  w_diatomite:{slot:'wall',wealth:ALL,tris:50,t:.4,name:'sawn diatomite blocks'},
  /* doors (7) */
  d_plank:    {slot:'door',wealth:ALL,tris:90,name:'plank door'},
  d_carved:   {slot:'door',wealth:MR,tris:200,carve:true,name:'carved board door and casing'},
  d_felt:     {slot:'door',wealth:['poor'],tris:30,name:'felt door curtain'},
  d_hide:     {slot:'door',wealth:['poor'],tris:30,name:'hide door flap'},
  d_basalt:   {slot:'door',wealth:ALL,tris:140,name:'column jambs, slab lintel, plank leaf'},
  d_barred:   {slot:'door',wealth:ALL,tris:130,name:'barred plank door'},
  d_hatch:    {slot:'door',wealth:ALL,tris:120,salvage:true,nb:'hatch',name:'a hulk hatch for a door'},
  /* windows (6) */
  win_slit:     {slot:'window',wealth:ALL,tris:30,sill:1.8,name:'high slit'},
  win_gut:      {slot:'window',wealth:PM,tris:40,sill:1.0,name:'gut or oiled-hide pane'},
  win_shutter:  {slot:'window',wealth:ALL,tris:70,sill:1.0,name:'painted plank shutters'},
  win_nalichnik:{slot:'window',wealth:MR,tris:150,sill:1.0,carve:true,name:'carved nalichnik casing, gut or glass'},
  win_glazed:   {slot:'window',wealth:R,tris:90,sill:1.0,glass:true,name:'glazed casement (import)'},
  win_blank:    {slot:'window',wealth:ALL,tris:0,name:'blank wall'},
  /* roofs (6), per cell */
  r_sod:      {slot:'roof',wealth:ALL,tris:160,pitch:[15,25],name:'sod on poles'},
  r_reed:     {slot:'roof',wealth:ALL,tris:200,pitch:[40,50],name:'hipped reed thatch'},
  r_earth:    {slot:'roof',wealth:PM,tris:80,pitch:[3,3],name:'flat earth roof'},
  r_burdei:   {slot:'roof',wealth:['poor'],tris:120,pitch:[10,20],name:'earth mound over poles'},
  r_shingle:  {slot:'roof',wealth:MR,tris:220,pitch:[35,45],name:'split shingle'},
  r_sheet:    {slot:'roof',wealth:PM,tris:90,salvage:true,nb:'plateLeaf',pitch:[10,15],name:'salvaged hull-plate sheet'},
  /* flues (4) and ridges (3): the plan's seven ridge-and-top parts */
  fl_chimney: {slot:'flue',wealth:ALL,tris:120,brick:true,name:'Jimjam brick chimney'},
  fl_stack:   {slot:'flue',wealth:R,tris:320,brick:true,name:'clustered brick chimney stack'},
  fl_smokehole:{slot:'flue',wealth:PM,tris:20,name:'smoke hole'},
  fl_funnel:  {slot:'flue',wealth:ALL,tris:110,salvage:true,nb:'funnelChimney',name:'a hulk funnel for a chimney'},
  rg_okhlupen:{slot:'ridge',wealth:ALL,tris:140,carve:true,name:'horse-head okhlupen ridge log'},
  rg_rozetka: {slot:'ridge',wealth:ALL,tris:90,carve:true,name:'rozetka sun disc on the gable board'},
  rg_stones:  {slot:'ridge',wealth:PM,tris:80,name:'stones on cords, weighting the sod'},
  /* annexes (9) */
  an_byre:    {slot:'annex',wealth:ALL,tris:300,w:3.6,d:4.8,name:'byre'},
  an_barn:    {slot:'annex',wealth:MR,tris:340,w:4.2,d:4.8,name:'barn'},
  an_granary: {slot:'annex',wealth:ALL,tris:220,w:2.4,d:2.4,name:'granary on posts'},
  an_banya:   {slot:'annex',wealth:MR,tris:260,w:3.0,d:3.6,name:'bathhouse (banya)'},
  an_cellar:  {slot:'annex',wealth:ALL,tris:120,w:3.0,d:3.0,name:'cellar mound'},
  an_leanTo:  {slot:'annex',wealth:ALL,tris:120,w:2.4,d:3.6,name:'lean-to'},
  an_boatShed:{slot:'annex',wealth:ALL,tris:200,w:3.0,d:6.0,name:'boat shed'},
  an_plateShed:{slot:'annex',wealth:ALL,tris:240,w:3.6,d:4.2,salvage:true,nb:'plateLean',name:'hull-plate byre or shed'},
  an_watchtower:{slot:'annex',wealth:ALL,tris:380,w:3.0,d:3.0,guard:true,name:'watch tower'},
  /* yard (7) */
  y_wattle:   {slot:'yard',wealth:ALL,tris:120,name:'wattle fence'},
  y_rail:     {slot:'yard',wealth:ALL,tris:100,name:'rail fence'},
  y_drystone: {slot:'yard',wealth:ALL,tris:140,name:'drystone basalt wall'},
  y_rammed:   {slot:'yard',wealth:MR,tris:90,name:'rammed silt yard wall'},
  y_stockade: {slot:'yard',wealth:ALL,tris:260,guard:true,name:'stockade (palisade; hull plate near the beds)'},
  y_gate:     {slot:'yard',wealth:ALL,tris:120,name:'gate between basalt column posts'},
  y_well:     {slot:'yard',wealth:ALL,tris:110,name:'well with a sweep'},
  /* dress (6) */
  dr_shrine:  {slot:'dress',wealth:ALL,tris:120,carve:true,name:'kapliczka shrine post'},
  dr_dungStack:{slot:'dress',wealth:ALL,tris:60,name:'dung-cake fuel stack'},
  dr_woodpile:{slot:'dress',wealth:ALL,tris:80,name:'woodpile (saxaul on the steppe)'},
  dr_veranda: {slot:'dress',wealth:MR,tris:220,name:'post veranda in Iziz trim, road side'},
  dr_dayMark: {slot:'dress',wealth:ALL,tris:20,name:'Jimjam almanac day-mark over the door'},
  dr_patch:   {slot:'dress',wealth:ALL,tris:40,name:'a mismatched repair'}
 };
 for(const k in PARTS)PARTS[k].lit=false;

 const OCCUPANTS=['farmer','herder','veteran','fisher','salvager','outlaw'];
 const GROUNDS=['basalt','silt','upland'];
 const LEANS=['none','iziz','jimjam'];
 const FRAME_WEALTH={burdei:['poor'],soddy:PM,khata:ALL,izba:MR,dvor:MR,koshki:MR};
 const OCC_FRAMES={
  farmer:  [['khata',4],['dvor',3],['izba',3],['soddy',1]],
  herder:  [['soddy',4],['burdei',3],['khata',2]],
  veteran: [['koshki',4],['dvor',4],['izba',2]],
  fisher:  [['khata',4],['soddy',3],['burdei',3]],
  salvager:[['soddy',3],['burdei',3],['khata',2]],
  outlaw:  [['burdei',4],['koshki',3],['soddy',2]]
 };
 const OCC_WEIGHT=[['farmer',5],['herder',3],['veteran',1.5],['fisher',1.5],['salvager',1],['outlaw',1]];
 /* the engine draws a kind from these first; frameOf redraws by occupant and ground */
 const WEALTH={
  poor:  {lot:[20,16],front:2.0,frame:[['burdei',3],['soddy',4],['khata',3]]},
  middle:{lot:[24,22],front:2.6,frame:[['soddy',2],['khata',4],['izba',3],['dvor',3],['koshki',2]]},
  rich:  {lot:[30,28],front:3.2,frame:[['khata',2],['izba',4],['dvor',4],['koshki',3]]}
 };
 const CAP={poor:4000,middle:9000,rich:18000};
 const FRAME_TRIS={poor:0,middle:0,rich:0};
 const MAXSPAN=4.2,MAXSPAN_LOG=4.8;
 const SOD_ROOF_WALLS=['w_sod','w_rubble','w_column','w_rammed','w_log'];
 const EARTH_ROOF_WALLS=['w_rammed','w_saman','w_turluk','w_diatomite'];
 const FLUES=['fl_chimney','fl_stack','fl_smokehole','fl_funnel'];
 /* the guard rate for occupants that need none: tuned so about one homestead in four is guarded (rule, test) */
 const GUARD_P={poor:.08,middle:.07,rich:.06};

 const mods=(seed,name,a,b)=>r2(MOD*irng(seed,name,a,b));
 const clamp=(x,a,b)=>Math.max(a,Math.min(b,x));

 /* the lot's context: every option, drawn from the seed when the caller gives none */
 function ctx(seed,wealth,o){
  o=o||{};
  const occupant=OCCUPANTS.indexOf(o.occupant)>=0?o.occupant:pickW(seed,'occupant',OCC_WEIGHT);
  const ground=GROUNDS.indexOf(o.ground)>=0?o.ground:pickW(seed,'ground',[['basalt',4],['silt',4],['upland',2]]);
  const w0=ground==='upland'?.7:ground==='basalt'?.35:.3;
  const wet=o.wet!=null&&isFinite(+o.wet)?r2(clamp(+o.wet,0,1)):r2(clamp(w0+(u(seed,'wet',1)-.5)*.5,0,1));
  const lean=LEANS.indexOf(o.lean)>=0?o.lean:pickW(seed,'lean',[['none',5],['iziz',2],['jimjam',2]]);
  const beds=occupant==='salvager'?true:(o.beds!=null?!!o.beds:u(seed,'beds',1)<(ground==='silt'?.5:.15));
  const pr=clamp(wet*1.1-.15+(ground==='upland'?.25:0),.05,.95);
  const register=u(seed,'register',1)<pr?'rustic':'steppe';
  return{occupant,ground,wet,lean,beds,register,failing:!!o.failing};
 }

 function pickFrame(seed,wealth,C){
  let menu=OCC_FRAMES[C.occupant].filter(e=>FRAME_WEALTH[e[0]].indexOf(wealth)>=0).map(e=>{
   let w=e[1];
   if(e[0]==='soddy'&&C.ground==='upland')w*=.3;
   if(e[0]==='izba')w*=C.register==='rustic'?1.6:.6;
   if(e[0]==='khata'&&C.register==='steppe')w*=1.3;
   if(e[0]==='koshki'&&C.ground==='silt')w*=.5;
   return[e[0],w];});
  if(!menu.length)menu=wealth==='poor'?[['soddy',1],['khata',2]]:[['khata',2],['dvor',1]];
  return pickW(seed,'frameKind',menu);
 }

 /* a cell: x,z its min corner, dir the ridge's axis, len along it, span across it */
 function cell(id,x,z,dir,len,span,h,use,extra){
  const c={id,x:r3(x),z:r3(z),dir,len:r2(len),span:r2(span),w:r2(dir==='x'?len:span),d:r2(dir==='x'?span:len),h:r2(h),storeys:1,use};
  return extra?Object.assign(c,extra):c;
 }
 function rowX(seed,cells,x0,z0,n,span,h,uses,lenA,lenB,pfx){
  let x=x0;
  for(let i=0;i<n;i++){const id='c'+(cells.length);const len=mods(seed,(pfx||'len')+id,lenA,lenB);
   cells.push(cell(id,x,z0,'x',len,span,h,uses[i]||'store'));x+=len;}
  return x;
 }

 /* the shared edges: which part of each cell edge another cell covers (axis-aligned touching rectangles) */
 function edges(cells){
  const E={};
  for(const c of cells)E[c.id]={N:{len:c.w,cover:0},S:{len:c.w,cover:0},W:{len:c.d,cover:0},E:{len:c.d,cover:0}};
  const ov=(a0,a1,b0,b1)=>Math.max(0,Math.min(a1,b1)-Math.max(a0,b0));
  for(const a of cells)for(const b of cells){if(a===b)continue;
   if(Math.abs(a.z+a.d-b.z)<EPS)E[a.id].S.cover+=ov(a.x,a.x+a.w,b.x,b.x+b.w);
   if(Math.abs(a.z-(b.z+b.d))<EPS)E[a.id].N.cover+=ov(a.x,a.x+a.w,b.x,b.x+b.w);
   if(Math.abs(a.x+a.w-b.x)<EPS)E[a.id].E.cover+=ov(a.z,a.z+a.d,b.z,b.z+b.d);
   if(Math.abs(a.x-(b.x+b.w))<EPS)E[a.id].W.cover+=ov(a.z,a.z+a.d,b.z,b.z+b.d);}
  for(const id in E)for(const k in E[id]){const e=E[id][k];e.cover=r2(e.cover);e.free=r2(Math.max(0,e.len-e.cover));}
  return E;
 }

 function guardOf(seed,wealth,kind,C){
  if(kind==='koshki')return'tower';
  if(C.occupant==='veteran'||C.occupant==='outlaw')return u(seed,'guardKind',1)<.7?'stockade':'tower';
  return u(seed,'guard',1)<GUARD_P[wealth]?(u(seed,'guardKind',2)<(wealth==='rich'?.5:.75)?'stockade':'tower'):'none';
 }

 function frameOf(seed,wealth,kind0,o){
  const C=ctx(seed,wealth,o),M=WEALTH[wealth],lot={w:M.lot[0],d:M.lot[1]};
  const kind=pickFrame(seed,wealth,C);
  const ageMenu=wealth==='poor'?[['claim',5],['settled',4],['old',1]]:wealth==='middle'?[['claim',1],['settled',5],['old',3]]:[['settled',4],['old',5]];
  const age=pickW(seed,'age',ageMenu);
  const hh=wealth==='rich'?2.7:2.4;
  const cells=[];let pit=0,tower=null;
  if(kind==='burdei'){
   const n=age==='claim'?1:irng(seed,'n',1,2),span=pickW(seed,'span',[[3.0,1],[3.6,1]]);
   pit=.9;rowX(seed,cells,0,0,n,span,2.1,['warm','store'],n===1?6:5,n===1?8:7);
  }else if(kind==='soddy'){
   /* sod walls are 0.6 m thick: a soddy's cells are at least 3.6 m a side, so a room keeps 2.4 m clear (HF2) */
   const n=wealth==='poor'?irng(seed,'n',1,2):irng(seed,'n',2,3),span=pickW(seed,'span',[[3.6,2],[4.2,1]]);
   rowX(seed,cells,0,0,n,span,pickW(seed,'h',[[2.1,1],[2.4,2]]),['warm','sleep','byre'],n===1?7:6,n===1?9:8);   /* a one-room claim's room holds the whole household */
  }else if(kind==='khata'){
   const n=wealth==='poor'?2:wealth==='middle'?irng(seed,'n',2,3):3;
   const span=pickW(seed,'span',[[3.6,2],[4.2,2]]);
   rowX(seed,cells,0,0,n,span,hh,['warm','sleep','store'],6,8);
  }else if(kind==='izba'){
   const warmSpan=pickW(seed,'wspan',[[4.2,1],[4.8,2]]),warmLen=mods(seed,'wlen',8,10);
   cells.push(cell('c0',0,0,'x',warmLen,warmSpan,hh,'warm'));
   const n=wealth==='middle'?irng(seed,'n',1,2):irng(seed,'n',2,3),span=pickW(seed,'span',[[3.6,1],[4.2,1]]);
   rowX(seed,cells,warmLen,0,n,span,2.4,['sleep','store','byre'],6,8);
  }else if(kind==='dvor'){
   const span=pickW(seed,'span',[[3.6,1],[4.2,2]]),ws=pickW(seed,'wspan',[[3.6,1],[4.2,1]]);
   const nb=wealth==='middle'?2:3;
   const L=rowX(seed,cells,0,0,nb,span,hh,['warm','sleep','store'],7,10);
   const wingN=wealth==='middle'?1:irng(seed,'wingN',1,2);
   const wl=mods(seed,'wlenW',6,8),el=mods(seed,'wlenE',6,8);
   cells.push(cell('c'+cells.length,0,span,'z',wl,ws,2.4,'byre'));
   if(wingN>1)cells.push(cell('c'+cells.length,L-ws,span,'z',el,ws,2.4,'barn'));
   else if(L-2*ws>=3.6)cells.push(cell('c'+cells.length,L-ws,span,'z',el,ws,2.4,'store'));
  }else{ /* koshki: the tower and its low range */
   const ts=pickW(seed,'tspan',[[4.2,1],[4.8,1]]),st=wealth==='rich'?irng(seed,'tst',2,3):2;
   tower={id:'c0',storeys:st};
   cells.push(cell('c0',0,0,'x',ts,ts,2.7,'tower',{storeys:st}));
   const n=wealth==='middle'?irng(seed,'n',1,2):irng(seed,'n',2,3),span=pickW(seed,'span',[[3.6,1],[4.2,1]]);
   rowX(seed,cells,ts,0,n,span,2.4,['warm','sleep','store'],6,8);
  }
  /* centre on the lot, the street face (+z) a front margin in from the lot line */
  let x0=Infinity,x1=-Infinity,z0=Infinity,z1=-Infinity;
  for(const c of cells){x0=Math.min(x0,c.x);x1=Math.max(x1,c.x+c.w);z0=Math.min(z0,c.z);z1=Math.max(z1,c.z+c.d);}
  const W=r2(x1-x0),D=r2(z1-z0),dx=-x0-W/2,dz=lot.d/2-M.front-z1;
  for(const c of cells){c.x=r3(c.x+dx);c.z=r3(c.z+dz);}
  const guard=guardOf(seed,wealth,kind,C);
  const byreCell=cells.some(c=>c.use==='byre');
  const mustN=(C.occupant==='farmer'?(byreCell?1:2):(C.occupant==='fisher'||C.occupant==='salvager')?1:0)+(guard==='tower'&&kind!=='koshki'?1:0);
  const nAnn=Math.min(4,Math.max(mustN,{claim:1,settled:2,old:3}[age]+(wealth==='rich'?1:0)));
  const ann=[];for(let i=0;i<nAnn;i++)ann.push({id:'ann.'+i,side:['E','W','N','N'][i]});
  const frame={kind,module:MOD,cells,edges:edges(cells),W,D,cx:0,cz:r3(lot.d/2-M.front-D/2),
   storeys:tower?tower.storeys:1,pit,tower,ann,age,guard,ctx:C};
  return{lot,frame};
 }

 function styleOf(seed,wealth,F){
  const C=F.ctx,S={occupant:C.occupant,ground:C.ground,wet:C.wet,lean:C.lean,beds:C.beds,register:C.register,age:F.age,lit:false};
  S.wear=C.failing?'failing':(u(seed,'wear',1)<(wealth==='poor'?.55:wealth==='middle'?.35:.15)?'patched':'sound');
  S.guard=F.guard;
  S.trim=C.lean==='iziz'?'orange':(C.register==='rustic'?'red':'white');
  return S;
 }

 /* the wall of a cell: log where timber allows, else what the ground gives */
 function wallOf(seed,wealth,F,S,c,warmId){
  if(c.use==='tower')return u(seed,'twall'+c.id,1)<.6?'w_rubble':'w_column';
  if(F.kind==='burdei')return S.ground==='basalt'?'w_rubble':'w_sod';
  if(F.kind==='soddy')return'w_sod';
  if(c.span>MAXSPAN+EPS)return'w_log';
  const isWarm=c.id===warmId;
  const logOK=isWarm?(S.register==='rustic'||F.kind==='izba'||wealth==='rich'||(S.ground==='upland'&&wealth!=='poor')):
   (S.register==='rustic'&&wealth!=='poor'&&(F.kind==='izba'||F.kind==='khata')&&u(seed,'log'+c.id,1)<.7);
  if(logOK&&(isWarm?u(seed,'wlog'+c.id,1)<(S.register==='rustic'?.85:.55):true))return'w_log';
  const g=S.ground,menu=g==='basalt'?[['w_rubble',4],['w_column',3],['w_sod',wealth==='rich'?0:1]]:
   g==='upland'?[['w_rubble',2],['w_turluk',2],['w_rammed',1]]:
   [['w_turluk',3],['w_saman',wealth==='rich'?0:3],['w_rammed',2],['w_diatomite',S.beds?2:0],['w_sod',wealth==='poor'?1:0]];
  return pickW(seed,'wall'+c.id,menu);
 }
 function roofOf(seed,wealth,F,S,c,wall){
  if(F.kind==='burdei')return'r_burdei';
  if(wall==='w_sod')return'r_sod';
  const sodOK=SOD_ROOF_WALLS.indexOf(wall)>=0,earthOK=EARTH_ROOF_WALLS.indexOf(wall)>=0&&S.ground!=='upland'&&wealth!=='rich';
  if(S.beds&&wealth!=='rich'&&(c.use==='store'||c.use==='byre')&&u(seed,'sheet'+c.id,1)<(S.wear==='sound'?.08:.3))return'r_sheet';
  if(earthOK&&(c.use==='store'||c.use==='byre')&&u(seed,'earth'+c.id,1)<.4)return'r_earth';
  if(c.use==='tower')return wealth==='rich'?'r_shingle':(u(seed,'troof',1)<.5?'r_shingle':'r_sod');
  if(S.register==='rustic'&&wealth!=='poor'&&(wall==='w_log'||S.ground==='upland'))return u(seed,'shg'+c.id,1)<.6?'r_shingle':(sodOK?'r_sod':'r_reed');
  if(sodOK&&(S.ground==='basalt'||wall==='w_log'))return u(seed,'sod'+c.id,1)<.75?'r_sod':'r_reed';
  return'r_reed';
 }

 function fill(seed,wealth,F,S){
  const slots={},cells=F.cells,E=F.edges,poor=wealth==='poor';
  const warm=cells.find(c=>c.use==='warm')||cells[0];
  let carved=0;const carveOK=()=>!poor||carved<1;
  const take=(sl,p)=>{slots[sl]=p;if(PARTS[p].carve)carved++;};
  /* walls, roofs, flues, ridges */
  for(const c of cells){
   const wall=wallOf(seed,wealth,F,S,c,warm.id);slots[c.id+'.wall']=wall;
   slots[c.id+'.roof']=roofOf(seed,wealth,F,S,c,wall);
  }
  {const fs=poor?[['fl_smokehole',S.lean==='jimjam'?1:5],['fl_chimney',S.lean==='jimjam'?6:3],['fl_funnel',S.beds?2:0]]:
    wealth==='middle'?[['fl_chimney',8],['fl_funnel',S.beds?1:0]]:[['fl_stack',S.lean==='jimjam'?7:4],['fl_chimney',5]];
   slots[warm.id+'.flue']=pickW(seed,'flue',fs);
   if(F.kind==='koshki'&&wealth!=='poor')slots['c0.flue']='fl_chimney';}
  /* the door: the warm cell's street face, else the first cell with a free street face */
  const doorCell=(E[warm.id].S.free>=1.2?warm:cells.find(c=>E[c.id].S.free>=1.2))||warm;
  {let menu;
   if(S.occupant==='veteran'||S.occupant==='outlaw')menu=[['d_barred',1]];
   else if(poor)menu=[['d_plank',5],['d_felt',2],['d_hide',2],['d_basalt',S.ground==='basalt'?2:0],['d_hatch',S.beds?2:0]];
   else menu=[['d_plank',3],['d_carved',S.register==='rustic'?5:2],['d_basalt',S.ground==='basalt'?4:1],['d_hatch',S.beds&&wealth==='middle'?1:0]];
   let d=pickW(seed,'door',menu);if(PARTS[d].carve&&!carveOK())d='d_plank';
   take(doorCell.id+'.S.0',d);}
  /* a byre's own door */
  for(const c of cells)if(c.use==='byre'&&c!==doorCell){const ed=E[c.id].S.free>=1.2?'S':(E[c.id].N.free>=1.2?'N':null);if(ed)slots[c.id+'.'+ed+'.0']='d_plank';}
  /* windows on the free edges */
  const winMenu=c=>{
   if(c.use==='byre'||c.use==='store'||c.use==='barn')return[['win_slit',2],['win_blank',3]];
   if(F.kind==='burdei')return[['win_slit',3],['win_blank',2]];
   if(poor)return[['win_gut',4],['win_shutter',3],['win_slit',2]];
   if(wealth==='middle')return[['win_shutter',5],['win_gut',2],['win_nalichnik',S.register==='rustic'?4:2]];
   return[['win_shutter',4],['win_nalichnik',4],['win_glazed',3]];};
  for(const c of cells){
   let glazed=0;
   for(const ed of ['S','E','W','N']){
    const e=E[c.id][ed];let n=Math.floor((e.free-.3)/1.8);
    if(ed!=='S')n=Math.min(n,1);if(n<=0)continue;
    if(ed!=='S'&&u(seed,'side'+c.id+ed,1)<.45)continue;
    for(let i=0;i<n;i++){
     const sl=c.id+'.'+ed+'.'+i;if(slots[sl])continue;
     let p;
     if(ed==='S'&&S.occupant==='outlaw')p=c.h>=2.4&&c.use!=='byre'?'win_slit':'win_blank';
     else if(c.use==='tower')p=ed==='S'||i>0?'win_slit':'win_blank';
     else{p=pickW(seed,'win:'+sl,winMenu(c));
      if(p==='win_glazed'){if(glazed)p='win_shutter';else glazed++;}
      if(PARTS[p].carve&&!carveOK())p='win_shutter';}
     take(sl,p);
    }
   }
  }
  /* ridges: one carved finial on the warm cell or the gable, sod weights on sod roofs */
  for(const c of cells){
   const roof=slots[c.id+'.roof'];
   if(roof==='r_earth'||roof==='r_burdei'||roof==='r_sheet')continue;
   if(c===warm&&(S.register==='rustic'||!poor)&&carveOK()&&u(seed,'okh',1)<.75){take(c.id+'.ridge','rg_okhlupen');continue;}
   if(roof==='r_sod'&&!PARTS.rg_stones.wealth.includes(wealth))continue;
   if(roof==='r_sod'&&u(seed,'stones'+c.id,1)<.5){slots[c.id+'.ridge']='rg_stones';continue;}
   if(!poor&&c!==warm&&carveOK()&&u(seed,'roz'+c.id,1)<.25)take(c.id+'.ridge','rg_rozetka');
  }
  /* annexes: what the occupant must have first, then what the age adds */
  const must=[];
  const hasCell=use=>cells.some(c=>c.use===use);
  if(S.occupant==='farmer'){must.push('an_granary');if(!hasCell('byre'))must.push('an_byre');}
  if(S.occupant==='fisher')must.push('an_boatShed');
  if(S.occupant==='salvager')must.push('an_plateShed');
  if(S.guard==='tower'&&F.kind!=='koshki')must.unshift('an_watchtower');
  const extra=[['an_leanTo',3],['an_cellar',3],['an_granary',2],['an_byre',hasCell('byre')?0:2],['an_barn',poor?0:2],
   ['an_banya',poor?0:(S.register==='rustic'?3:1)],['an_plateShed',S.beds&&S.occupant!=='salvager'?1:0]];
  const used={};let ai=0;
  for(const a of F.ann){
   let p=must[ai]||null;
   if(!p){const m=extra.filter(e=>!used[e[0]]&&e[1]>0&&PARTS[e[0]].wealth.includes(wealth));
    if(!m.length||u(seed,'annSkip'+a.id,1)<.15)continue;p=pickW(seed,'ann:'+a.id,m);}
   slots[a.id]=p;used[p]=true;ai++;
  }
  /* the yard */
  if(S.guard==='stockade'){slots['yard.S.0']='y_stockade';slots['yard.N.0']='y_stockade';slots['yard.S.1']='y_gate';}
  else if(F.kind==='dvor'){slots['yard.S.0']=S.ground==='basalt'?'y_drystone':(wealth==='middle'&&u(seed,'yw',1)<.4?'y_wattle':'y_rammed');slots['yard.S.1']='y_gate';}
  else if(F.kind!=='burdei'||S.occupant==='herder'){
   const ym=S.ground==='basalt'?[['y_drystone',3],['y_wattle',2]]:S.ground==='upland'?[['y_rail',4],['y_wattle',1]]:[['y_wattle',4],['y_rammed',poor?0:2]];
   slots['yard.S.0']=pickW(seed,'yard',ym);
   if(!poor||u(seed,'gate',1)<.3)slots['yard.S.1']='y_gate';
  }
  if(S.occupant==='farmer'||u(seed,'well',1)<.35)slots['yard.N.1']='y_well';
  /* dress */
  const dr=[];
  if(S.occupant==='herder'||(S.register==='steppe'&&u(seed,'dung',1)<.5))dr.push('dr_dungStack');
  if(u(seed,'wood',1)<(S.register==='rustic'?.7:.35))dr.push('dr_woodpile');
  if(S.lean==='iziz'&&!poor&&u(seed,'veranda',1)<.7)dr.push('dr_veranda');
  if(S.lean==='jimjam'&&u(seed,'daymark',1)<.6)dr.push('dr_dayMark');
  if(S.wear!=='sound')dr.push('dr_patch');
  if(carveOK()&&u(seed,'shrine',1)<.4)dr.push('dr_shrine');
  dr.forEach((p,i)=>take('dress.'+i,p));
  return slots;
 }

 function needOf(H){
  const F=H.frame;let w=F.W,d=F.D,side={E:0,W:0,N:0};
  for(const a of F.ann){const p=PARTS[H.slots[a.id]];if(!p)continue;
   if(a.side==='N')side.N=Math.max(side.N,p.d+.6);else side[a.side]=Math.max(side[a.side],p.w+.6);}
  return{front:WEALTH[H.wealth].front,w:r2(w+side.E+side.W),d:r2(d+side.N)};
 }
 function extraTris(H){
  let t=0;for(const c of H.frame.cells)t+=90*c.storeys;
  if(H.frame.pit)t+=60;return t;
 }

 const isOpening=sl=>/^c\d+\.[NSEW]\.\d+$/.test(sl);
 const cellOf=(H,id)=>H.frame.cells.find(c=>c.id===id);
 const RULES={
  'within triangle cap':H=>H.tris<=CAP[H.wealth]?[]:[H.tris+' > '+CAP[H.wealth]],
  'fits on lot':H=>{const b=[];if(H.need.w>H.lot.w+.01)b.push('width '+H.need.w+' > '+H.lot.w);
   if(H.need.d+H.need.front>H.lot.d+.01)b.push('depth '+H.need.d+' + front '+H.need.front+' > '+H.lot.d);return b;},
  'wealth-legal parts in the right slots':H=>{const b=[];
   for(const sl in H.slots){const id=H.slots[sl],p=PARTS[id];
    if(!p){b.push(sl+': unknown part '+id);continue;}
    if(p.wealth.indexOf(H.wealth)<0)b.push(sl+': '+id+' not for '+H.wealth);
    const want=/\.wall$/.test(sl)?'wall':/\.roof$/.test(sl)?'roof':/\.flue$/.test(sl)?'flue':/\.ridge$/.test(sl)?'ridge':
     /^ann\./.test(sl)?'annex':/^yard\./.test(sl)?'yard':/^dress\./.test(sl)?'dress':isOpening(sl)?(p.slot==='door'?'door':'window'):null;
    if(want!==p.slot)b.push(sl+': '+id+' is a '+p.slot+' part');}
   return b;},
  'cells on the module':H=>{const b=[];for(const c of H.frame.cells)for(const k of ['len','span']){
   const q=c[k]/MOD;if(Math.abs(q-Math.round(q))>1e-6)b.push(c.id+' '+k+' '+c[k]+' off the 0.6 m module');}return b;},
  'no roofed span over 4.2 m, 4.8 m on a log cell or the tower':H=>{const b=[];for(const c of H.frame.cells){
   const max=(H.slots[c.id+'.wall']==='w_log'||c.use==='tower')?MAXSPAN_LOG:MAXSPAN;
   if(c.span>max+EPS)b.push(c.id+' spans '+c.span+' m on '+H.slots[c.id+'.wall']);}return b;},
  'roofs suit their walls and ground':H=>{const b=[];for(const c of H.frame.cells){
   const r=H.slots[c.id+'.roof'],w=H.slots[c.id+'.wall'];
   if(!r){b.push(c.id+' has no roof');continue;}
   if(r==='r_sod'&&SOD_ROOF_WALLS.indexOf(w)<0)b.push(c.id+': sod roof on '+w);
   if(r==='r_earth'&&(EARTH_ROOF_WALLS.indexOf(w)<0||H.style.ground==='upland'))b.push(c.id+': flat earth roof on '+w+' / '+H.style.ground);
   if(r==='r_reed'&&w==='w_sod'&&c.h>2.1+EPS)b.push(c.id+': reed thatch on a sod wall '+c.h+' m high');}return b;},
  'one warm room with a stove and a flue':H=>{const w=H.frame.cells.filter(c=>c.use==='warm');
   if(w.length!==1)return['warm rooms: '+w.length];const f=H.slots[w[0].id+'.flue'];
   return FLUES.indexOf(f)>=0?[]:['warm room '+w[0].id+' has no flue'];},
  'carving on boards, one carved board on a poor house':H=>{let n=0;const b=[];for(const sl in H.slots){const p=PARTS[H.slots[sl]];if(p&&p.carve)n++;}
   if(H.wealth==='poor'&&n>1)b.push(n+' carved parts on a poor house');return b;},
  'log walls by register':H=>{const b=[],warm=H.frame.cells.find(c=>c.use==='warm');
   for(const c of H.frame.cells){if(H.slots[c.id+'.wall']!=='w_log'||c===warm)continue;
    if(H.style.register==='steppe')b.push(c.id+': log beyond the warm room on the steppe');
    else if(H.wealth==='poor')b.push(c.id+': log beyond the warm room on a poor house');}return b;},
  'salvage only near the beds, one plate shed':H=>{const b=[];let sheds=0;
   for(const sl in H.slots){const p=PARTS[H.slots[sl]];if(!p||!p.salvage)continue;
    if(!H.style.beds)b.push(sl+': '+H.slots[sl]+' away from the beds');if(H.slots[sl]==='an_plateShed')sheds++;}
   if(sheds>1)b.push(sheds+' plate sheds');return b;},
  'glass only on rich houses, a pane a cell':H=>{const b=[],per={};
   for(const sl in H.slots){if(H.slots[sl]!=='win_glazed')continue;if(H.wealth!=='rich')b.push(sl+': glass on '+H.wealth);
    const c=sl.split('.')[0];per[c]=per[c]==null?1:per[c]+1;}
   for(const c in per)if(per[c]>1)b.push(c+': '+per[c]+' glazed panes');return b;},
  'Jimjam brick stacks only on rich houses':H=>{const b=[];for(const sl in H.slots)if(H.slots[sl]==='fl_stack'&&H.wealth!=='rich')b.push(sl);return b;},
  'guarded where the occupant needs it':H=>{const S=H.style,b=[];
   if((S.occupant==='veteran'||S.occupant==='outlaw')&&S.guard==='none')b.push(S.occupant+' unguarded');
   if(H.frame.kind==='koshki'&&S.guard!=='tower')b.push('koshki without guard tower');
   if(S.guard==='stockade'&&H.slots['yard.S.0']!=='y_stockade')b.push('stockade guard without a stockade');
   if(S.guard==='tower'&&H.frame.kind!=='koshki'&&!Object.keys(H.slots).some(k=>H.slots[k]==='an_watchtower'))b.push('tower guard without a tower');
   return b;},
  'barred doors and no low street windows on outlaws':H=>{const b=[];if(H.style.occupant!=='outlaw')return b;
   for(const sl in H.slots){if(!isOpening(sl))continue;const p=PARTS[H.slots[sl]];
    if(p.slot==='door'&&H.slots[sl]!=='d_barred'&&cellOf(H,sl.split('.')[0]).use==='warm')b.push(sl+': '+H.slots[sl]);
    if(p.slot==='window'&&sl.split('.')[1]==='S'&&p.sill!=null&&p.sill<1.8)b.push(sl+': '+H.slots[sl]+' sill '+p.sill);}
   return b;},
  'windows fit under the eaves':H=>{const b=[];for(const sl in H.slots){if(!isOpening(sl))continue;const p=PARTS[H.slots[sl]];
   if(p.slot!=='window'||p.sill==null)continue;const c=cellOf(H,sl.split('.')[0]);
   if(!c){b.push(sl+': no cell');continue;}if(p.sill+.3>c.h*c.storeys+EPS)b.push(sl+': sill '+p.sill+' over a '+c.h+' m wall');}return b;},
  'openings on free edges':H=>{const b=[];for(const sl in H.slots){if(!isOpening(sl))continue;const[c,ed,n]=sl.split('.');
   const e=H.frame.edges[c]&&H.frame.edges[c][ed];if(!e){b.push(sl+': no edge');continue;}
   if(PARTS[H.slots[sl]].slot==='door'&&e.free<1.2-EPS)b.push(sl+': door on '+e.free+' m of free edge');
   if(PARTS[H.slots[sl]].slot==='window'&&(+n+1)*1.8>e.free+.3+EPS)b.push(sl+': window '+n+' past '+e.free+' m of free edge');}return b;},
  'occupant must-haves':H=>{const S=H.style,b=[],has=p=>Object.keys(H.slots).some(k=>H.slots[k]===p),cell=u2=>H.frame.cells.some(c=>c.use===u2);
   if(S.occupant==='farmer'){if(!has('an_granary'))b.push('farmer without a granary');if(!cell('byre')&&!has('an_byre'))b.push('farmer without a byre');if(!has('y_well'))b.push('farmer without a well');}
   if(S.occupant==='herder'&&!has('dr_dungStack'))b.push('herder without a dung stack');
   if(S.occupant==='fisher'&&!has('an_boatShed'))b.push('fisher without a boat shed');
   if(S.occupant==='salvager'&&!has('an_plateShed'))b.push('salvager without a plate shed');
   return b;},
  'every room at least 2.2 m clear, a one-room home 3 m long (HF2)':H=>{const b=[];for(const R of (H.interior?H.interior.rooms:[])){const xs=R.poly.map(p=>p[0]),zs=R.poly.map(p=>p[1]);
   const w=Math.max(...xs)-Math.min(...xs),d=Math.max(...zs)-Math.min(...zs);if(w<2.2-1e-6||d<2.2-1e-6)b.push(R.id+' '+r2(w)+' x '+r2(d));
   if(H.interior.rooms.length===1&&Math.max(w,d)<3-1e-6)b.push(R.id+' (the whole household) '+r2(w)+' x '+r2(d)+': under 3 m long');}return b;},
  'zero electric light':H=>{const b=[];if(H.style.lit)b.push('style.lit');for(const sl in H.slots){const p=PARTS[H.slots[sl]];if(p&&p.lit)b.push(sl);}return b;}
 };

 function signature(H){
  const S=H.style,ks=Object.keys(H.slots).sort();
  return[H.wealth,H.frame.kind,S.occupant,S.ground,S.register,S.lean,S.guard,S.beds?'beds':'dry'].join('/')+'|'+
   H.frame.cells.map(c=>c.id+':'+c.len+'x'+c.span).join(',')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');
 }

 /* ---- the walls, openings and rooms (HF2): shared by interior() here and the planner (88q), so the rooms the interiors kit
    plans and the walls the page draws are one geometry. A cell's side either stands free (an outer wall, from the side's line
    inward by the wall's thickness t) or meets other cells (a party wall centred on the line, as thick as the thickest wall
    meeting there). A burdei's rooms are dug: their walls are the pit's lining, 0.25 m. A wall on a plinth (every wall but
    rubble, columns and sod) stands on 0.35 m of basalt; its rooms' floors are the plinth's top. */
 const PLINTH=.35,PIT_T=.25,LINING={w_rubble:1,w_column:1,w_sod:1};
 const wallT=(H,c)=>H.frame.pit?PIT_T:(PARTS[H.slots[c.id+'.wall']]||{t:.4}).t;
 const floorY=(H,c)=>(H.frame.pit||LINING[H.slots[c.id+'.wall']])?0:PLINTH;
 const cellH=c=>r2(c.h*(c.storeys||1));
 function lineOf(c,ed){
  return ed==='S'?{ax:'x',k:c.z+c.d,a:c.x,b:c.x+c.w,ry:0,n:[0,1]}:ed==='N'?{ax:'x',k:c.z,a:c.x,b:c.x+c.w,ry:Math.PI,n:[0,-1]}:
   ed==='E'?{ax:'z',k:c.x+c.w,a:c.z,b:c.z+c.d,ry:Math.PI/2,n:[1,0]}:{ax:'z',k:c.x,a:c.z,b:c.z+c.d,ry:-Math.PI/2,n:[-1,0]};
 }
 const OPP={N:'S',S:'N',E:'W',W:'E'};
 /* the other cells against a side: [{o, lo, hi}] along the side's line */
 function against(F,c,ed){
  const L=lineOf(c,ed),out=[];
  for(const o of F.cells){if(o===c)continue;const M=lineOf(o,OPP[ed]);if(Math.abs(M.k-L.k)>EPS)continue;
   const lo=Math.max(L.a,M.a),hi=Math.min(L.b,M.b);if(hi-lo>EPS)out.push({o,lo:r3(lo),hi:r3(hi)});}
  return out;
 }
 /* the free stretches of a side, longest first */
 function freeOf(F,c,ed){
  const L=lineOf(c,ed);let iv=[[L.a,L.b]];
  for(const A of against(F,c,ed)){const nx=[];for(const [a,b] of iv){if(A.hi<=a||A.lo>=b){nx.push([a,b]);continue;}
   if(A.lo>a)nx.push([a,A.lo]);if(A.hi<b)nx.push([A.hi,b]);}iv=nx;}
  return iv.filter(v=>v[1]-v[0]>.3).sort((p,q)=>(q[1]-q[0])-(p[1]-p[0]));
 }
 /* a side's wall: {centred, t} and how far its room stands in from the line */
 function sideWall(H,c,ed){
  const A=against(H.frame,c,ed);let t=wallT(H,c);
  if(!A.length)return{centred:false,t,inset:t};
  for(const x of A)t=Math.max(t,wallT(H,x.o));
  return{centred:true,t,inset:r3(t/2)};
 }
 /* the clear sizes of the openings: w, and the sill and head above the room's floor */
 const OPEN_SIZE={win_slit:{w:.5,y0:1.5,y1:1.8},win_gut:{w:.66,y0:.9,y1:1.6},win_shutter:{w:.7,y0:.9,y1:1.8},
  win_nalichnik:{w:.7,y0:.9,y1:1.8},win_glazed:{w:.76,y0:.9,y1:1.86}};
 const DOOR_W=.9,INNER_W=.8;
 /* every opening of the house: the record's door and window slots on their sides' longest free stretch, and a doorway
    through each party wall the house's rooms are joined by (a tree from the street door's cell, the widest shared stretch).
    {id, slot, part, kind: door | window | inner, cell, ed, x, z (on the side's line), ry (outward), w, y (the floor), y0, y1
    (above y), a, b (the cell ids an inner doorway joins)} */
 function openings(H){
  const F=H.frame,out=[],per={};
  const keys=Object.keys(H.slots).sort();
  for(const k of keys){const a=k.split('.');if(a.length===3&&/^c\d+$/.test(a[0])&&'NSEW'.indexOf(a[1])>=0){const e=a[0]+'.'+a[1];per[e]=Math.max(per[e]==null?0:per[e],+a[2]+1);}}
  for(const k of keys){const a=k.split('.'),p=H.slots[k];if(!(a.length===3&&per[a[0]+'.'+a[1]]))continue;
   if(p==='win_blank')continue;
   const c=F.cells.find(q=>q.id===a[0]),ed=a[1],L=lineOf(c,ed),n=per[a[0]+'.'+a[1]],iv=freeOf(F,c,ed)[0]||[L.a,L.b];
   const t=r3(iv[0]+(+a[2]+.5)*(iv[1]-iv[0])/n),y=floorY(H,c),h=cellH(c)>c.h?c.h:cellH(c);
   const isDoor=/^d_/.test(p),S=OPEN_SIZE[p]||{w:.7,y0:.9,y1:1.8};
   out.push({id:k,slot:k,part:p,kind:isDoor?'door':'window',cell:c.id,ed,x:L.ax==='x'?t:L.k,z:L.ax==='x'?L.k:t,ry:L.ry,
    w:isDoor?DOOR_W:S.w,y,y0:isDoor?0:S.y0,y1:isDoor?r2(Math.min(1.9,h-y-.25)):Math.min(S.y1,r2(h-y-.3))});
  }
  /* the inner doorways: a tree over the shared sides from the street door's cell */
  const street=out.find(o=>o.kind==='door'&&o.ed==='S'),root=street?street.cell:F.cells[0].id,seen={[root]:1},q=[root];
  while(q.length){const id=q.shift(),c=F.cells.find(x=>x.id===id);
   for(const ed of['S','N','E','W']){for(const A of against(F,c,ed).sort((p,r)=>(r.hi-r.lo)-(p.hi-p.lo))){
    if(seen[A.o.id]||A.hi-A.lo<INNER_W+.6)continue;seen[A.o.id]=1;q.push(A.o.id);
    const L=lineOf(c,ed),t=r3((A.lo+A.hi)/2),y=Math.max(floorY(H,c),floorY(H,A.o)),h=Math.min(c.h,A.o.h);
    out.push({id:'in.'+c.id+'.'+A.o.id,slot:null,part:null,kind:'inner',cell:c.id,ed,x:L.ax==='x'?t:L.k,z:L.ax==='x'?L.k:t,ry:L.ry,
     w:INNER_W,y,y0:0,y1:r2(Math.min(1.9,h-y-.2)),a:c.id,b:A.o.id});}}}
  return out;
 }
 /* the room kind of a cell's storey */
 function roomKind(H,c,s){
  const occ=H.style.occupant;
  if(c.use==='tower')return s===0?(occ==='veteran'||occ==='outlaw'?'armoury':'store'):s===1?'bedroom':'store';
  return{warm:'cottage',sleep:'bedroom',store:'store',byre:'stable',barn:'stable'}[c.use]||'store';
 }
 const IXW={poor:.2,middle:.5,rich:.8};
 /* the house's rooms as a kits/interiors set item (kits/interiors/sets/README.md: explicit rooms, the inner faces of the walls,
    a door listed in both rooms it joins, a tower's storeys joined by a ladder fixture in each) */
 function interior(H){
  const F=H.frame,rooms=[],O=openings(H);
  for(const c of F.cells){
   const iN=sideWall(H,c,'N').inset,iS=sideWall(H,c,'S').inset,iE=sideWall(H,c,'E').inset,iW=sideWall(H,c,'W').inset;
   const x0=r3(c.x+iW),x1=r3(c.x+c.w-iE),z0=r3(c.z+iN),z1=r3(c.z+c.d-iS);
   const st=c.storeys||1;
   for(let s=0;s<st;s++){
    const y=s?r3(c.h*s):floorY(H,c),top=r3(c.h*(s+1)-(s+1<st?.12:0));
    let kind=roomKind(H,c,s);if(kind==='stable'&&(x1-x0)*(z1-z0)<8)kind='store';   /* a byre too small for a stall is the fodder store (the catalog has no stable piece under 8 m²) */
    const R={id:c.id+(st>1?'s'+s:''),kind,poly:[[x0,z0],[x1,z0],[x1,z1],[x0,z1]],y,h:r2(top-y),doors:[],fixtures:[]};
    if(st>1)R.fixtures.push({id:'ladder',kind:'ladder',x:r3(x0+.45),z:r3(z0+.35),ry:0,w:.6,d:.5,h:R.h,reach:false});
    rooms.push(R);}
  }
  const roomOf=(cid,y)=>rooms.find(R=>R.id===cid||R.id===cid+'s0');
  for(const o of O){if(o.kind==='window')continue;
   const c=F.cells.find(x=>x.id===o.cell),sw=sideWall(H,c,o.ed),L=lineOf(c,o.ed);
   if(o.kind==='door'){const R=roomOf(o.cell);
    R.doors.push({id:o.id,at:[r3(o.x-L.n[0]*sw.inset),r3(o.z-L.n[1]*sw.inset)],w:o.w,to:'street'});continue;}
   const A=roomOf(o.a),B=roomOf(o.b);
   A.doors.push({id:o.id,at:[o.x,o.z],w:o.w,to:'.'+B.id});
   B.doors.push({id:o.id,at:[o.x,o.z],w:o.w,to:'.'+A.id,leaf:false,swing:'out'});
  }
  return{key:'hl_fr_'+H.wealth+'@'+H.seed,set:'highlands-frontier',name:'Highlander frontier homestead, '+H.wealth+' ('+F.kind+')',
   culture:'rustic',wealth:IXW[H.wealth],types:['single-family dwelling'],lot:[H.lot.w,H.lot.d],bodies:[],rooms,units:1,residence:true,
   house:H.id,note:'HLFR_MOD.interior ('+F.kind+', '+F.cells.length+' cells)'};
 }

 const E=KMH.create({
  name:'HLFR_MOD',kitId:'highlands-frontier',idPrefix:'hl-fr-',defaultWealth:'middle',
  parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,rules:RULES,signature,interior
 });
 E.OCCUPANTS=OCCUPANTS;E.GROUNDS=GROUNDS;E.LEANS=LEANS;
 E.WALL_T={};for(const k in PARTS)if(PARTS[k].slot==='wall')E.WALL_T[k]=PARTS[k].t;
 E.edgesOf=edges;
 E.OPP_ED=OPP;E.openings=openings;E.freeOf=freeOf;E.sideWall=sideWall;E.lineOf=lineOf;E.against=against;E.floorY=floorY;E.wallT=wallT;E.cellH=cellH;
 /* a house's stable key: its wealth, seed and the options that made it (the page's door ids and REG notes) */
 E.keyOf=H=>'hl_fr_'+H.wealth+'@'+H.seed+':'+[H.style.occupant,H.style.ground,H.style.wet,H.style.lean,H.style.beds?1:0,H.style.wear==='failing'?1:0].join(',');
 return E;
})();
if(typeof module!=='undefined')module.exports=HLFR_MOD;
