/* ================================================================= DILIHAN FRONTIER: the north-basin homesteads, the record (DLFMOD)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND) and KMODHOUSE, order-free.
   kits/dilihan/PLAN-FRONTIER.md (step D0). A second spec on core/modhouse beside DILMOD (88p): Jimjam masons and Dilihan
   veterans' sons on the drained dam beds of the north basin, where brick is cheap (dense air, clamp kilns) and timber is not.
     - A house is a chain or ring of CELLS on a 0.6 m module, each one vault or dome wide (no vault over 3.6 m, no dome over
       4.2 m, 4.8 m rich on squinches; poplar and plate roofs no wider than 3.0 m). A hulkStead adds a cut hull section,
       stood on its keel, beside its cells.
     - Slots: <cell>.wall, <cell>.roof, <cell>.<edge>.<n> (openings), <cell>.top.<n>, hull.roof, hull.<edge>.0, cool.<n>,
       ann.<n>, yard.<edge>.<n>, dress.<n>.
     - Options (o): occupant (farmer herder breaker fisher burner veteran outlaw), site (bed strand lake bench steppe),
       bed (west east), nearBed, windward (N E S W), faction (free). Each defaults from the seed, order-free.
     - Hulks (the owner, 2026-12-09): a hulkStead is 1 house in 2 on the strandlines and 1 in 10 elsewhere on the bed, none
       off it; steel only. A plate scrap in about 1 house in 3 near the bed (guess).
   Not yet (later steps): the drawer (88t, 88u), interiors (D3), the civic plans (D3), Boatmurder's frames (D5).
   Test: node kits/dilihan/tests/test-frontier.js. */
const DLFMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3}=KMH;

 const ALL=['poor','middle','rich'],MR=['middle','rich'],PM=['poor','middle'],P=['poor'],R=['rich'];
 const MOD=.6,HALF=.3;
 const SPAN={vault:3.6,dome:4.2,domeRich:4.8,poplar:3.0};

 /* ---- the catalogue: 54 parts over nine slots (hulk: a hull part, only near the bed; reuse: the DILMOD part it draws as) */
 const PARTS={
  /* wall body (6) */
  mud:          {slot:'wall',wealth:ALL,masonry:true,thick:.6,tris:40,name:'sun-dried mud brick, mud plaster'},
  fired:        {slot:'wall',wealth:MR,masonry:true,fired:true,thick:.45,tris:60,name:'clamp-fired red brick'},
  bandedFired:  {slot:'wall',wealth:MR,masonry:true,fired:true,thick:.45,tris:90,name:'red and yellow brick in bands, gypsum string course'},
  clinker:      {slot:'wall',wealth:ALL,masonry:true,thick:.45,tris:70,name:'over-fired clinker brick, warped and blackened'},
  reed:         {slot:'wall',wealth:P,thick:.12,tris:50,name:'reed bundles on poplar posts, mud daub'},
  plate:        {slot:'wall',wealth:PM,hulk:true,thick:.02,tris:60,name:'rusted hull plate on poplar posts'},
  /* door (7) */
  poplarLintel: {slot:'door',wealth:ALL,tris:70,name:'plank leaf under a poplar lintel'},
  brickArch:    {slot:'door',wealth:ALL,tris:110,name:'brick-arched doorway, plank leaf'},
  curtain:      {slot:'door',wealth:P,tris:40,name:'tarp or oilskin door curtain'},
  plateLeaf:    {slot:'door',wealth:PM,hulk:true,tris:60,name:'a hull plate on strap hinges'},
  hatch:        {slot:'door',wealth:ALL,hulk:true,tris:90,name:"a ship's watertight door"},
  barred:       {slot:'door',wealth:ALL,barred:true,tris:110,name:'plank leaf, iron bars and a drop beam'},
  zaguan:       {slot:'door',wealth:R,reuse:'door_zaguan_gate',tris:240,name:'zaguan breeze-gate with jali overlight'},
  /* window (6) */
  slit:         {slot:'window',wealth:ALL,tris:20,name:'a slit under a poplar or slab head'},
  jaliMud:      {slot:'window',wealth:PM,tris:90,name:'honeycomb screen of mud brick'},
  jaliGypsum:   {slot:'window',wealth:MR,tris:110,name:'cast gypsum jali panel'},
  porthole:     {slot:'window',wealth:ALL,hulk:true,tris:60,name:"a ship's scuttle, brass ring"},
  plateShutter: {slot:'window',wealth:PM,hulk:true,tris:40,name:'a plate shutter on strap hinges'},
  louver:       {slot:'window',wealth:R,reuse:'win_lit_louver',tris:155,name:'imported louvered window'},
  /* roof (7): span is the widest cell side it may cover */
  vault:        {slot:'roof',wealth:ALL,cover:'vault',needsMasonry:true,span:SPAN.vault,tris:180,name:'mud-brick barrel vault, mud-plastered back'},
  dome:         {slot:'roof',wealth:ALL,cover:'dome',needsMasonry:true,span:SPAN.dome,tris:260,name:'mud-brick dome'},
  domeBanded:   {slot:'roof',wealth:MR,cover:'dome',needsMasonry:true,span:SPAN.dome,spanRich:SPAN.domeRich,tris:360,name:'fired-brick dome in rings, gypsum cap'},
  flatReed:     {slot:'roof',wealth:ALL,cover:'flat',span:SPAN.poplar,walkable:true,tris:90,name:'poplar poles, reed mats, mud over'},
  plateLean:    {slot:'roof',wealth:PM,cover:'lean',hulk:true,span:SPAN.poplar,tris:70,name:'one pitch of hull plate on poplar'},
  hullSection:  {slot:'hullRoof',wealth:ALL,hulk:true,tris:700,name:'a cut hull section stood on its keel'},
  tile:         {slot:'roof',wealth:R,cover:'pitch',needsMasonry:true,span:SPAN.vault,reuse:'roof_tile_hip',tris:240,name:'imported terracotta hip on Jimjam timber'},
  /* roof top (7) */
  vent:         {slot:'top',wealth:ALL,tris:30,name:'a pot vent in the crown'},
  malqaf:       {slot:'top',wealth:MR,tower:true,reuse:'cool_twin_malqaf',cooling:true,tris:320,name:'a brick wind-catcher'},
  funnelChimney:{slot:'top',wealth:ALL,hulk:true,flue:true,tris:110,name:"a hulk's funnel as a chimney"},
  chimney:      {slot:'top',wealth:ALL,flue:true,tris:80,name:'a plain Jimjam brick stack'},
  clusterChimney:{slot:'top',wealth:R,flue:true,tris:260,name:'two or three Tudor shafts under one cap'},
  ladder:       {slot:'top',wealth:ALL,needsFlat:true,tris:50,name:'a poplar ladder to the flat roof'},
  pennant:      {slot:'top',wealth:MR,veteran:true,reuse:'top_banner_pair',tris:140,name:'Iziz-orange muster pennants'},
  /* cooling (5) */
  zeer:         {slot:'cool',wealth:ALL,water:true,cooling:true,tris:120,name:'zeer jars by the door'},
  jaliYard:     {slot:'cool',wealth:ALL,cooling:true,tris:200,name:'a honeycomb screen wall across the yard'},
  sail:         {slot:'cool',wealth:MR,cooling:true,tris:90,name:'an orange or sailcloth shade sail'},
  cistern:      {slot:'cool',wealth:ALL,water:true,tris:140,name:'a vaulted cistern, its head and bucket'},
  windwell:     {slot:'cool',wealth:R,reuse:'cool_windwell_court',cooling:true,tris:420,name:'a stack-effect wind-well court'},
  /* annex (6) */
  leanTo:       {slot:'ann',wealth:ALL,tris:120,name:'a poplar lean-to'},
  byre:         {slot:'ann',wealth:ALL,tris:200,name:'a vaulted byre'},
  granary:      {slot:'ann',wealth:ALL,tris:220,name:'a domed granary on a plinth'},
  clamp:        {slot:'ann',wealth:ALL,tris:260,name:'the brick clamp, smoking or cold'},
  salvageYard:  {slot:'ann',wealth:ALL,hulk:true,tris:340,name:'stacked plate, a winch, a cutting bench'},
  wheelhouse:   {slot:'ann',wealth:ALL,hulk:true,tris:380,name:'a wheelhouse set down on a plinth as a room'},
  /* yard (5) */
  mudWall:      {slot:'yard',wealth:ALL,wall:true,tris:80,name:'a mud-brick yard wall'},
  plateFence:   {slot:'yard',wealth:ALL,wall:true,hulk:true,tris:70,name:'hull plate on posts'},
  reedFence:    {slot:'yard',wealth:ALL,wall:true,tris:60,name:'a reed fence'},
  gate:         {slot:'yard',wealth:ALL,tris:110,name:'a brick-arched yard gate'},
  pen:          {slot:'yard',wealth:ALL,pen:true,tris:90,name:'a stock pen'},
  /* dress (5) */
  dungStack:    {slot:'dress',wealth:ALL,fuel:true,tris:60,name:'the dung-cake fuel stack'},
  gypsumBand:   {slot:'dress',wealth:MR,tris:40,name:'a white gypsum string course'},
  sunDisc:      {slot:'dress',wealth:ALL,tris:40,name:"Jimjam's sun on the door head"},
  patch:        {slot:'dress',wealth:ALL,tris:50,name:'a mismatched repair'},
  rustVine:     {slot:'dress',wealth:ALL,needsHulk:true,tris:90,name:"the n semiarid kit's rust vine on the plate"},
  /* Boatmurder (section 8; D5): the Hull-Breakers' parts (bandit: on BF-01 houses only) and the settlers' */
  rampCut:      {slot:'door',wealth:ALL,hulk:true,bandit:true,tris:90,name:'a door cut low in a hull, a plate ramp'},
  gunPort:      {slot:'window',wealth:ALL,hulk:true,bandit:true,tris:50,name:'a gun port cut in the plating, its lid on a chain'},
  platePalisade:{slot:'yard',wealth:ALL,wall:true,hulk:true,tris:120,name:'tall plate on posts, a fighting palisade'},
  tollHouse:    {slot:'ann',wealth:ALL,hulk:true,bandit:true,tris:420,name:'a wheelhouse at the gate, a barrier pole: the "harbourmaster"'},
  still:        {slot:'ann',wealth:ALL,bandit:true,tris:160,name:'a copper still and its coil: the spirits run'},
  cuttingShed:  {slot:'ann',wealth:ALL,hulk:true,bandit:true,tris:220,name:'a plate-roofed shed where hull scrap is cut for the fence'},
  boardingNet:  {slot:'dress',wealth:ALL,needsHulk:true,bandit:true,tris:80,name:'a boarding net down a hull side'},
  ensign:       {slot:'dress',wealth:ALL,bandit:true,tris:30,name:"the Hull-Breakers' ensign over the door"},
  rankLamps:    {slot:'dress',wealth:ALL,bandit:true,tris:60,name:'rank lamps by the door, a ship rank for the house'},
  nameBoard:    {slot:'dress',wealth:ALL,needsHulk:true,tris:30,name:"the hull's painted name kept as the house's"},
  bellPost:     {slot:'dress',wealth:ALL,tris:70,name:"a ship's bell on a post, rung for the assembly"}
 };

 /* ---- who lives here, where, and which frames they build */
 const OCCUPANTS=['farmer','herder','breaker','fisher','burner','veteran','outlaw'];
 const OCC_BY_WEALTH={
  poor:  [['farmer',4],['herder',3],['breaker',3],['fisher',2],['burner',2],['outlaw',1]],
  middle:[['farmer',4],['herder',1],['breaker',1],['burner',1],['veteran',3],['outlaw',1]],
  rich:  [['farmer',2],['veteran',3],['breaker',1]]
 };
 const SITES=['bed','strand','lake','bench','steppe'];
 const SITE_OF={
  farmer:[['bed',4],['bench',1]], herder:[['steppe',7],['bench',3]], breaker:[['strand',1]], fisher:[['lake',1]],
  burner:[['bed',7],['bench',3]], veteran:[['bench',7],['bed',3]], outlaw:[['strand',3],['bed',2]]
 };
 const ON_BED={bed:true,strand:true,lake:true,bench:false,steppe:false};
 const NEAR_BED={bed:true,strand:true,lake:true,bench:true,steppe:false};
 /* the owner's hulk frequency: a hulkStead is 1 house in 2 on the strandlines, 1 in 10 elsewhere on the bed, none off it */
 const HULK_P={strand:.5,bed:.1,lake:.1,bench:0,steppe:0};
 const FRAME_WEALTH={vaultRow:PM,domeCourt:MR,windTower:MR,reedHouse:P,hulkStead:ALL,claim:P,musterTower:MR};
 const FRAMES_OF={
  farmer:[['vaultRow',4],['domeCourt',3],['reedHouse',1],['windTower',1]],
  herder:[['vaultRow',3],['claim',3],['domeCourt',1]],
  breaker:[['claim',3],['vaultRow',2],['domeCourt',1]],
  fisher:[['reedHouse',5],['vaultRow',2],['claim',1]],
  burner:[['vaultRow',4],['domeCourt',2]],
  veteran:[['musterTower',4],['domeCourt',4],['windTower',1]],
  outlaw:[['musterTower',3],['claim',3],['vaultRow',2]]
 };
 const FALLBACK={poor:'vaultRow',middle:'vaultRow',rich:'domeCourt'};
 /* what an occupant's house must have (slots' parts) */
 const MUST={farmer:['granary','cistern','pen'],herder:['pen'],breaker:['salvageYard'],fisher:['leanTo'],burner:['clamp'],
  veteran:['barred','cistern'],outlaw:['barred']};

 /* the engine needs a frame menu by wealth; the kind is re-picked in frameOf from the occupant's menu */
 const WEALTH={
  poor:{frame:[['vaultRow',4],['claim',2],['reedHouse',1]],side:1.2,front:1.8,back:1.0,h:2.7},
  middle:{frame:[['vaultRow',3],['domeCourt',3],['musterTower',1]],side:1.2,front:2.0,back:1.0,h:3.0},
  rich:{frame:[['domeCourt',4],['windTower',2],['musterTower',2]],side:1.5,front:2.4,back:1.2,h:3.0}
 };
 const CAP={poor:4000,middle:8000,rich:16000};   /* guess; measured with the drawer in D1 (a poor hulk house reaches 3,590 in the record) */
 const FRAME_TRIS={poor:200,middle:300,rich:400};
 const ANNEX=3.6,LOT_D=7.2;   /* the annex strip east of the house, and a lot's least depth (D1) */
 const HULLS={trawler:{L:[24,42],B:[6.5,9]},tug:{L:[18,28],B:[6,8]},barge:{L:[30,60],B:[8,9]}};

 /* ---- the context (occupant, site, ...): pure in (seed, wealth, o), so frameOf and styleOf agree */
 function ctxOf(seed,wealth,o){
  o=o||{};
  const occupant=OCCUPANTS.indexOf(o.occupant)>=0?o.occupant:pickW(seed,'occupant',OCC_BY_WEALTH[wealth]);
  const site=SITES.indexOf(o.site)>=0?o.site:pickW(seed,'site',SITE_OF[occupant]);
  const nearBed=o.nearBed==null?NEAR_BED[site]:!!o.nearBed;
  const bed=o.bed==='east'||o.bed==='west'?o.bed:(u(seed,'bed',1)<.5?'west':'east');
  const windward=['N','E','S','W'].indexOf(o.windward)>=0?o.windward:'W';   /* guess: the steppe's wind from the west */
  const faction=o.faction==='BF-01'?'BF-01':'free';
  const breakerShare=o.breakerShare==null?0:Math.max(0,Math.min(1,Math.round(+o.breakerShare*100)/100));
  return{occupant,site,nearBed,bed,windward,faction,breakerShare};
 }
 function kindOf(seed,wealth,C){
  if(C.nearBed&&ON_BED[C.site]&&u(seed,'hulk',1)<HULK_P[C.site])return'hulkStead';
  const menu=FRAMES_OF[C.occupant].filter(e=>FRAME_WEALTH[e[0]].indexOf(wealth)>=0)
   .map(e=>[e[0],e[0]==='windTower'&&C.bed==='east'?e[1]*2:e[1]]);
  return menu.length?pickW(seed,'kind',menu):FALLBACK[wealth];
 }

 /* ---- the frame: cells on the module */
 const mods=(seed,name,a,b)=>r2(MOD*irng(seed,name,Math.round(a/MOD),Math.round(b/MOD)));
 function cell(id,x,z,sx,sz,h,use,cover,storeys){return{id,x:r2(x),z:r2(z),sx,sz,h,storeys:storeys==null?1:storeys,use,cover};}
 /* a row of cells along x, all one depth, centred on x = x0 + total/2 */
 function row(seed,lens,depth,h,uses,covers,x0,z){const out=[];let x=x0;
  lens.forEach((len,i)=>{out.push(cell('c'+i,x+len/2,z,len,depth,h,uses[i]||'store',covers[i]||'vault'));x=r2(x+len);});return out;}
 function frameOf(seed,wealth,kindIn,o){
  const C=ctxOf(seed,wealth,o),M=WEALTH[wealth],h=M.h,kind=kindOf(seed,wealth,C);
  const F={kind,module:MOD,storeys:1,cells:[],doorCell:'c0'};
  const uses=['hearth','sleep','store','sleep'];
  if(kind==='vaultRow'||kind==='reedHouse'||kind==='claim'){
   const n=kind==='claim'?1:kind==='reedHouse'?irng(seed,'n',1,3):wealth==='poor'?irng(seed,'n',1,3):irng(seed,'n',2,4);
   const depth=kind==='vaultRow'?mods(seed,'span',2.4,3.6):mods(seed,'span',2.4,3.0);
   const lens=[];for(let i=0;i<n;i++)lens.push(mods(seed,'len'+i,2.4,kind==='claim'?3.6:4.8));
   const total=lens.reduce((a,b)=>a+b,0),cover=kind==='vaultRow'?'vault':kind==='reedHouse'?'flat':'any';
   F.cells=row(seed,lens,depth,h,uses,lens.map(()=>cover),-total/2,0);
   /* now and then the hearth cell of a row is a dome (a square cell) */
   if(kind==='vaultRow'&&u(seed,'dome0',1)<.25){F.cells[0].sx=depth;const t2=depth+lens.slice(1).reduce((a,b)=>a+b,0);
    F.cells=row(seed,[depth].concat(lens.slice(1)),depth,h,uses,['dome'].concat(lens.slice(1).map(()=>'vault')),-t2/2,0);}
  }else if(kind==='domeCourt'){
   const S=wealth==='rich'?mods(seed,'S',3.6,4.8):mods(seed,'S',3.6,4.2);
   const nb=irng(seed,'nb',1,wealth==='rich'?3:2),lens=[S];for(let i=0;i<nb;i++)lens.push(mods(seed,'bl'+i,2.4,3.6));
   const W=lens.reduce((a,b)=>a+b,0),CD=mods(seed,'CD',4.2,wealth==='rich'?7.2:6.0);
   F.cells=row(seed,lens,S,h,['hearth','sleep','store','sleep'],['dome'].concat(lens.slice(1).map(()=>'vault')),-W/2,-S/2);
   const ns=irng(seed,'ns',1,2),sw=mods(seed,'sw',2.4,3.0);let z=0;
   for(let i=0;i<ns;i++){const sd=mods(seed,'sd'+i,2.4,3.6);if(z+sd>CD)break;
    const wc=cell('c'+F.cells.length,-W/2+sw/2,z+sd/2,sw,sd,h,i?'store':'sleep','vault');wc.face='E';F.cells.push(wc);z=r2(z+sd);}
   F.court={x:0,z:r2(CD/2),sx:r2(W),sz:CD};
  }else if(kind==='windTower'){
   const T=mods(seed,'T',2.4,3.0),n=irng(seed,'n',1,3),lens=[T];for(let i=0;i<n;i++)lens.push(mods(seed,'len'+i,2.4,4.2));
   const depth=Math.max(T,mods(seed,'span',2.4,3.6)),total=lens.reduce((a,b)=>a+b,0);
   F.cells=row(seed,lens,depth,h,uses,['dome'].concat(lens.slice(1).map(()=>'vault')),-total/2,0);
   F.cells[0].sz=T;F.cells[0].z=r2((T-depth)/2);F.tower='c0';
  }else if(kind==='musterTower'){
   /* a domed tower at the dome's span (room inside for a ladder, D3), the low cells vaulted at 3.6 */
   const T=4.2,st=wealth==='rich'?irng(seed,'st',2,3):2,n=irng(seed,'n',1,3),lens=[T];
   for(let i=0;i<n;i++)lens.push(mods(seed,'len'+i,2.4,4.2));
   const depth=3.6,total=lens.reduce((a,b)=>a+b,0);
   F.cells=row(seed,lens,depth,h,['lookout','hearth','sleep','store'],['dome'].concat(lens.slice(1).map(()=>'vault')),-total/2,0);
   F.cells[0].sz=T;F.cells[0].z=r2((T-depth)/2);F.cells[0].storeys=st;F.storeys=st;F.tower='c0';
  }else{ /* hulkStead */
   const hk=pickW(seed,'hullKind',[['trawler',4],['tug',2],['barge',2]]),HK=HULLS[hk];
   const srcL=r2(rng(seed,'srcL',HK.L[0],HK.L[1])),maxLen=Math.min(13.8,MOD*Math.floor(.5*srcL/MOD));
   const len=r2(Math.max(6.0,Math.min(maxLen,mods(seed,'hullLen',6.0,13.8))));
   const beam=r2(rng(seed,'beam',HK.B[0],Math.min(9,HK.B[1]))),depth=r2(rng(seed,'depth',3.5,5.0));
   const a=Math.floor(Math.max(.25,Math.min(rng(seed,'cut',.3,.45),.75-len/srcL))*100)/100;
   const n=wealth==='poor'?irng(seed,'n',0,2):irng(seed,'n',1,3),lens=[];
   for(let i=0;i<n;i++)lens.push(mods(seed,'len'+i,2.4,3.6));
   const cw=lens.reduce((x,y)=>x+y,0),total=r2(len+cw),x0=-total/2,span=mods(seed,'span',2.4,3.0);
   F.hull={kind:hk,srcL,len,beam,depth,cut:[a,Math.min(.75,r2(a+len/srcL))],keelGap:r2(rng(seed,'keel',0,.2)),x:r2(x0+len/2),z:0};
   F.cells=row(seed,lens,span,h,['hearth','sleep','store'],lens.map(()=>'vault'),x0+len,0);
   F.doorCell='hull';
  }
  const ex=extents(F);
  /* the lot: the side, front and back margins, an annex strip on the east (D1: the drawer stacks the annexes and the pen
     there) and a depth that holds three of them */
  const lot={w:r2(Math.ceil((ex.x1-ex.x0+2*M.side+ANNEX)/MOD)*MOD),d:r2(Math.max(LOT_D,Math.ceil((ex.z1-ex.z0+M.front+M.back)/MOD)*MOD))};
  return{lot,frame:F};
 }
 function rects(F){const out=F.cells.map(c=>({id:c.id,x0:c.x-c.sx/2,x1:c.x+c.sx/2,z0:c.z-c.sz/2,z1:c.z+c.sz/2}));
  if(F.hull)out.push({id:'hull',x0:F.hull.x-F.hull.len/2,x1:F.hull.x+F.hull.len/2,z0:F.hull.z-F.hull.beam/2,z1:F.hull.z+F.hull.beam/2});
  return out;}
 function extents(F){const rs=rects(F);let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;
  for(const r of rs){x0=Math.min(x0,r.x0);x1=Math.max(x1,r.x1);z0=Math.min(z0,r.z0);z1=Math.max(z1,r.z1);}
  if(F.court){x0=Math.min(x0,F.court.x-F.court.sx/2);x1=Math.max(x1,F.court.x+F.court.sx/2);z1=Math.max(z1,F.court.z+F.court.sz/2);}
  return{x0:r3(x0),x1:r3(x1),z0:r3(z0),z1:r3(z1)};}

 /* ---- the style */
 function styleOf(seed,wealth,F,o){
  const C=ctxOf(seed,wealth,o),S=Object.assign({},C);
  S.age=pickW(seed,'age',F.kind==='claim'?[['claim',1]]:[['claim',1],['settled',5],['old',3]]);
  S.wear=pickW(seed,'wear',[['sound',5],['patched',4],['failing',C.occupant==='farmer'?.4:.2]]);
  S.wallMain=wealth==='poor'?pickW(seed,'wall',F.kind==='reedHouse'?[['mud',3],['reed',3]]:F.kind==='claim'?[['mud',3],['reed',2],['plate',C.nearBed?2:0],['clinker',1]]:[['mud',6],['clinker',1]])
   :wealth==='middle'?pickW(seed,'wall',[['mud',3],['fired',3],['bandedFired',1],['clinker',1]])
   :pickW(seed,'wall',[['fired',3],['bandedFired',4]]);
  S.wallAlt=wealth==='rich'?'fired':pickW(seed,'wallAlt',[['mud',3],['clinker',1]]);
  S.sill=C.occupant==='outlaw'||C.faction==='BF-01'?1.9:r2(rng(seed,'sill',.9,1.2));
  S.scrap=F.kind!=='hulkStead'&&C.nearBed&&u(seed,'scrap',1)<1/3?pickW(seed,'scrapKind',[['door',1],['window',2],['top',1],['yard',2]]):null;
  return S;
 }

 /* ---- the slots */
 function roofFor(seed,wealth,c,wall,S){
  const masonry=PARTS[wall].masonry;
  if(c.cover==='dome'&&masonry)return wealth==='poor'||(wealth==='middle'&&u(seed,'db:'+c.id,1)<.5)?'dome':'domeBanded';
  if(c.cover==='flat')return'flatReed';
  if(c.cover==='any'){if(!masonry)return Math.min(c.sx,c.sz)<=SPAN.poplar?(S.nearBed&&u(seed,'lean:'+c.id,1)<.5&&PARTS.plateLean.wealth.indexOf(wealth)>=0?'plateLean':'flatReed'):'flatReed';
   return u(seed,'claimRoof:'+c.id,1)<.6?'vault':'flatReed';}
  if(!masonry)return'flatReed';
  if(wealth==='rich'&&c.id!=='c0'&&u(seed,'tile:'+c.id,1)<.2)return'tile';
  return'vault';
 }
 function fill(seed,wealth,F,S,o){
  const slots={},hulkOK=S.nearBed;
  const win=wealth==='poor'?[['slit',3],['jaliMud',2]]:wealth==='middle'?[['slit',2],['jaliMud',2],['jaliGypsum',2]]:[['jaliGypsum',3],['louver',2],['slit',1]];
  F.cells.forEach((c,i)=>{
   let wall=i>0&&wealth!=='rich'&&u(seed,'mix:'+c.id,1)<.25?S.wallAlt:S.wallMain;
   if(!PARTS[wall].masonry&&c.cover!=='flat'&&c.cover!=='any')wall='mud';
   slots[c.id+'.wall']=wall;
   if(c.cover==='flat'&&wall==='reed'&&Math.min(c.sx,c.sz)>SPAN.poplar)slots[c.id+'.wall']='mud';
   slots[c.id+'.roof']=roofFor(seed,wealth,c,slots[c.id+'.wall'],S);
   /* every room opens onto the yard or the court (D3: each cell a room with its own door, the frontier's row of vaults);
      the front door is the door cell's, the others a plank leaf or a curtain; a window beside the door on a long face */
   const fc=c.face||'S',isDoor=F.doorCell===c.id,len=fc==='E'||fc==='W'?c.sz:c.sx;
   if(!isDoor)slots[c.id+'.'+fc+'.0']=wealth==='poor'&&u(seed,'inner:'+c.id,1)<.4?'curtain':'poplarLintel';
   if(len>=3.0)slots[c.id+'.'+fc+'.1']=pickW(KRAND.child(seed,c.id),'win',win);
   if(wealth!=='poor'&&u(seed,'back:'+c.id,1)<.35)slots[c.id+'.N.0']=pickW(KRAND.child(seed,c.id),'winN',win);
  });
  /* the front door */
  const door=S.occupant==='veteran'||S.occupant==='outlaw'?'barred'
   :wealth==='rich'?pickW(seed,'door',[['zaguan',2],['brickArch',3]])
   :wealth==='middle'?pickW(seed,'door',[['brickArch',3],['poplarLintel',2]])
   :pickW(seed,'door',[['poplarLintel',3],['brickArch',1],['curtain',2]]);
  if(F.hull){
   slots['hull.roof']='hullSection';
   slots['hull.S.0']=door==='barred'?'barred':pickW(seed,'hullDoor',wealth==='rich'?[['hatch',2],['brickArch',1]]:[['plateLeaf',2],['hatch',2],['curtain',wealth==='poor'?1:0]]);
   slots['hull.N.0']=pickW(seed,'hullWin',wealth==='rich'?[['porthole',3],['slit',1]]:[['porthole',3],['plateShutter',2],['slit',1]]);
  }else slots[F.doorCell+'.S.0']=door;
  /* the roof tops: a flue over the hearth, a ladder to any flat roof, the tower's wind-catcher or pennant */
  const hearth=F.cells.find(c=>c.use==='hearth')||F.cells[0];
  if(hearth){
   const flue=wealth==='rich'&&u(seed,'cluster',1)<.5?'clusterChimney':hulkOK&&u(seed,'funnel',1)<(F.hull?.6:.15)?'funnelChimney':u(seed,'vent',1)<.4?'vent':'chimney';
   slots[hearth.id+'.top.0']=flue;
  }
  if(F.kind==='windTower')slots[F.tower+'.top.1']='malqaf';
  if(S.occupant==='veteran'&&wealth!=='poor')slots[(F.tower||'c0')+'.top.2']='pennant';
  const flat=F.cells.find(c=>slots[c.id+'.roof']==='flatReed');
  if(flat)slots[flat.id+'.top.3']='ladder';
  /* cooling and water: every house keeps a zeer or a cistern */
  slots['cool.0']=S.occupant==='farmer'||S.occupant==='veteran'||(wealth==='rich'&&u(seed,'cis',1)<.6)?'cistern':'zeer';
  if(slots['cool.0']==='cistern'&&u(seed,'zeer2',1)<.6)slots['cool.1']='zeer';
  if(wealth!=='poor'&&u(seed,'cool2',1)<.5)slots['cool.2']=pickW(seed,'cool2p',wealth==='rich'?[['sail',2],['jaliYard',2],['windwell',1]]:[['sail',2],['jaliYard',2]]);
  else if(wealth==='poor'&&u(seed,'cool2',1)<.2)slots['cool.2']='jaliYard';
  /* annexes: the occupant's works first */
  let a=0;const ann=p=>{slots['ann.'+(a++)]=p;};
  if(S.occupant==='farmer'){ann('granary');if(u(seed,'byre',1)<.5)ann('byre');}
  else if(S.occupant==='herder'){if(u(seed,'byre',1)<.4)ann('byre');}
  else if(S.occupant==='breaker'){if(hulkOK)ann('salvageYard');else ann('leanTo');}
  else if(S.occupant==='fisher')ann('leanTo');
  else if(S.occupant==='burner')ann('clamp');
  if(hulkOK&&F.hull&&u(seed,'wh',1)<.25)ann('wheelhouse');
  else if(u(seed,'lean',1)<.25&&S.occupant!=='fisher')ann('leanTo');
  /* the yard: a wall on the windward side, a gate, the pen */
  const ww=S.windward;
  slots['yard.'+ww+'.0']=S.site==='lake'?'reedFence':'mudWall';
  if(F.court||wealth!=='poor'||u(seed,'gate',1)<.3)slots['yard.'+(ww==='S'?'N':'S')+'.0']='gate';
  if(S.occupant==='farmer'||S.occupant==='herder')slots['yard.'+({N:'S',S:'N',E:'W',W:'E'})[ww]+'.1']='pen';
  /* dress */
  slots['dress.0']='dungStack';
  slots['dress.1']=wealth!=='poor'&&u(seed,'band',1)<.6?'gypsumBand':'sunDisc';
  if(S.wear!=='sound')slots['dress.2']='patch';
  /* a plate scrap near the bed (about 1 house in 3; guess) */
  if(S.scrap==='door'&&!F.hull&&slots[F.doorCell+'.S.0']!=='barred'&&wealth!=='rich')slots[F.doorCell+'.S.0']='plateLeaf';
  else if(S.scrap==='window'){const k=Object.keys(slots).find(k=>PARTS[slots[k]]&&PARTS[slots[k]].slot==='window');if(k)slots[k]='porthole';}
  else if(S.scrap==='top'&&hearth)slots[hearth.id+'.top.0']='funnelChimney';
  else if(S.scrap==='yard'&&S.site!=='lake')slots['yard.'+ww+'.0']='plateFence';
  /* Boatmurder (D5). A Hull-Breaker house: its ensign and rank lamps, the settler's sun disc stripped; a hull's door cut low
     to a ramp and gun ports in its plating, a boarding net down its side; a palisade to windward near the bed; a still or a
     cutting shed. A settler's house in a quarter the Breakers are taking (breakerShare): a barred door and a plate shutter
     against the neighbours, about as often as the share. A settler's hulk keeps the hull's painted name. */
  if(S.faction==='BF-01'){
   slots['dress.1']=slots['dress.1']==='sunDisc'?'patch':slots['dress.1'];
   slots['dress.4']='ensign';slots['dress.5']='rankLamps';
   if(F.hull){if(slots['hull.S.0']!=='barred')slots['hull.S.0']='rampCut';slots['hull.N.0']='gunPort';slots['dress.6']='boardingNet';}
   if(hulkOK&&S.site!=='lake')slots['yard.'+ww+'.0']='platePalisade';
   const na=Object.keys(slots).filter(k=>k.startsWith('ann.')).length;
   if(wealth==='poor'&&F.hull){}   /* a poor hulk's annex strip is full (the cap) */
   else if(u(seed,'still',1)<.4)slots['ann.'+na]='still';
   else if(hulkOK&&S.occupant==='breaker')slots['ann.'+na]='cuttingShed';
  }else{
   if(S.breakerShare>0&&u(seed,'bar',1)<S.breakerShare){
    const dk=F.hull?'hull.S.0':F.doorCell+'.S.0';if(slots[dk]&&slots[dk]!=='zaguan')slots[dk]='barred';
    if(hulkOK&&wealth!=='rich'){const k=Object.keys(slots).find(k=>PARTS[slots[k]]&&PARTS[slots[k]].slot==='window');if(k)slots[k]='plateShutter';}}
   if(F.hull&&u(seed,'name',1)<.6)slots['dress.7']='nameBoard';
  }
  const hasHulk=Object.keys(slots).some(k=>PARTS[slots[k]]&&PARTS[slots[k]].hulk);
  if(hasHulk&&u(seed,'vine',1)<.4)slots['dress.3']='rustVine';
  return slots;
 }

 function needOf(H){const ex=extents(H.frame),M=WEALTH[H.wealth];
  return{front:M.front,w:r2(ex.x1-ex.x0),d:r2(ex.z1-ex.z0)};}
 function extraTris(H){const F=H.frame;let t=F.cells.length*160;F.cells.forEach(c=>{t+=(c.storeys-1)*260;});if(F.court)t+=200;return t;}

 /* ---- the interior (D3): a kits/interiors set item from the record, one body per room. A cell is a room inset by its wall,
    its floor on the plinth, a level per storey; a hull section is one room, its floor laid flat over the bilge. Every room
    has its own door on the face the record put it (the yard, or the court); the item is keyed dil_fr_<wealth>@<seed>. */
 const SLAB=.2,PLINTH=.3,PROG={hearth:'kitchen',sleep:'bedroom',store:'store',lookout:'guard',hall:'hall',shrine:'shrine',barracks:'barracks'};
 const IXW={poor:.2,middle:.5,rich:.8};
 const rectP=(w,d,x,z)=>[[r3(x-w/2),r3(z-d/2)],[r3(x+w/2),r3(z-d/2)],[r3(x+w/2),r3(z+d/2)],[r3(x-w/2),r3(z+d/2)]];
 function doorAt(H,id){const F=H.frame,k=Object.keys(H.slots).find(q=>q.split('.')[0]===id&&PARTS[H.slots[q]]&&PARTS[H.slots[q]].slot==='door');
  if(!k)return null;const a=k.split('.'),i=+a[2];let x,z,sx,sz;
  if(id==='hull'){x=F.hull.x;z=F.hull.z;sx=F.hull.len;sz=F.hull.beam*.8;}else{const c=F.cells.find(q=>q.id===id);x=c.x;z=c.z;sx=c.sx;sz=c.sz;}
  const lx=i===0?-.18:.22;
  return a[1]==='S'?[r3(x+lx*sx),r3(z+sz/2)]:a[1]==='N'?[r3(x-lx*sx),r3(z-sz/2)]:a[1]==='E'?[r3(x+sx/2),r3(z-lx*sz)]:[r3(x-sx/2),r3(z+lx*sz)];}
 function interior(H){
  const F=H.frame,M=WEALTH[H.wealth],bodies=[];
  /* one key a distinct house (a page plans an item once by its key): the civic building by its kind, a house by every option
     that changes it (E.keyOf) */
  const key=H.civic?'dil_fr_civic_'+H.civic+'@'+H.seed:E.keyOf(H).replace(/[:,]/g,'.');
  for(const c of F.cells){const wp=PARTS[H.slots[c.id+'.wall']]||PARTS.mud,lv=[],use=H.civic&&c.use==='store'&&H.civic!=='granaryYard'?'store':c.use;
   /* the ground storey from the plinth's top, so the rooms end where the walls do (the as-built read, 2026-12-10) */
   for(let st=0;st<c.storeys;st++)lv.push({h:r2((st<c.storeys-1?M.h-SLAB:M.h)-(st===0&&wp.masonry?PLINTH:0))});
   const d=doorAt(H,c.id);
   bodies.push({id:c.id,poly:rectP(c.sx,c.sz,c.x,c.z),y:wp.masonry?PLINTH:0,levels:lv,wall:c.storeys>1?.3:Math.min(.45,Math.max(.12,wp.thick==null?.3:wp.thick)),slab:SLAB,
    roof:'flat',doors:d?[{at:d,w:.9}]:[],program:lv.map((_,st)=>[st?(use==='lookout'?'guard':'store'):(PROG[use]||'store')])});}
  if(F.hull){const h=F.hull,d=doorAt(H,'hull');
   bodies.push({id:'hull',poly:rectP(h.len,r2(h.beam*.8),h.x,h.z),y:r2((h.keelGap==null?0:h.keelGap)+1.0),levels:[{h:r2(Math.max(1.9,h.depth-1.25))}],
    wall:.12,slab:SLAB,roof:'flat',doors:d?[{at:d,w:.9}]:[],program:[[H.civic?'hall':F.cells.length?'living':'cottage']]});}
  return{key,set:'dilihan-frontier',name:'Dilihan frontier homestead, '+H.wealth+' ('+F.kind+')',culture:'iziz',wealth:IXW[H.wealth]==null?.8:IXW[H.wealth],
   types:[H.civic?'civic':'single-family dwelling'],lot:[H.lot.w,H.lot.d],bodies,rooms:[],units:1,residence:!H.civic,house:H.id};}

 /* ---- the rules */
 const onGrid=(v,m)=>Math.abs(v/m-Math.round(v/m))<1e-6;
 const slotType=k=>{const a=k.split('.');
  if(a[0]==='cool')return'cool';if(a[0]==='ann')return'ann';if(a[0]==='yard')return'yard';if(a[0]==='dress')return'dress';
  if(a[0]==='hull')return a[1]==='roof'?'hullRoof':'opening';
  if(a[1]==='wall')return'wall';if(a[1]==='roof')return'roof';if(a[1]==='top')return'top';return'opening';};
 const partsOf=H=>Object.keys(H.slots).map(k=>H.slots[k]);
 const cellOf=(H,id)=>H.frame.cells.find(c=>c.id===id);
 const RULES={
  'known part':H=>Object.keys(H.slots).filter(k=>!PARTS[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'part in its slot':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];if(!p)return false;const t=slotType(k);
   return t==='opening'?(p.slot!=='door'&&p.slot!=='window'):p.slot!==t;}).map(k=>k+' '+H.slots[k]),
  'wealth':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.wealth.indexOf(H.wealth)<0;}).map(k=>k+' '+H.slots[k]+' on '+H.wealth),
  'every cell walled and roofed':H=>H.frame.cells.filter(c=>!H.slots[c.id+'.wall']||!H.slots[c.id+'.roof']).map(c=>c.id),
  'on the module':H=>{const bad=[];for(const c of H.frame.cells){
   if(!onGrid(c.sx,MOD)||!onGrid(c.sz,MOD))bad.push(c.id+' size '+c.sx+' x '+c.sz);
   if(!onGrid(c.x,HALF)||!onGrid(c.z,HALF))bad.push(c.id+' at '+c.x+', '+c.z);}return bad;},
  'spans':H=>{const bad=[];for(const c of H.frame.cells){const rp=PARTS[H.slots[c.id+'.roof']];if(!rp||rp.span==null)continue;
   const s=rp.cover==='dome'?Math.max(c.sx,c.sz):Math.min(c.sx,c.sz);
   const lim=rp.spanRich&&(H.wealth==='rich')?rp.spanRich:rp.span;
   if(s>lim+1e-9)bad.push(c.id+' '+H.slots[c.id+'.roof']+' spans '+s+' > '+lim);
   if(rp.cover==='dome'&&Math.abs(c.sx-c.sz)>MOD+1e-9)bad.push(c.id+' dome on a '+c.sx+' x '+c.sz+' cell');}return bad;},
  'vaults and domes on masonry':H=>H.frame.cells.filter(c=>{const rp=PARTS[H.slots[c.id+'.roof']],wp=PARTS[H.slots[c.id+'.wall']];
   return rp&&wp&&rp.needsMasonry&&!wp.masonry;}).map(c=>c.id+' '+H.slots[c.id+'.roof']+' on '+H.slots[c.id+'.wall']),
  'cells do not overlap':H=>{const rs=rects(H.frame),bad=[];
   for(let i=0;i<rs.length;i++)for(let j=i+1;j<rs.length;j++){const a=rs[i],b=rs[j];
    if(a.x0<b.x1-1e-6&&b.x0<a.x1-1e-6&&a.z0<b.z1-1e-6&&b.z0<a.z1-1e-6)bad.push(a.id+' x '+b.id);}return bad;},
  'the hull stands on its keel':H=>{const F=H.frame,bad=[];const has=H.slots['hull.roof']==='hullSection';
   if(!F.hull)return has?['hullSection with no hull']:[];
   if(!has)bad.push('hull without its hullSection');
   const K=HULLS[F.hull.kind];if(!K)return bad.concat('unknown hull '+F.hull.kind);
   if(F.hull.keelGap>.3+1e-9)bad.push('keel '+F.hull.keelGap+' m off the ground');
   if(F.hull.beam>9+1e-9||F.hull.beam<K.B[0]-1e-9)bad.push('beam '+F.hull.beam);
   if(F.hull.len<6-1e-9||F.hull.len>14+1e-9)bad.push('length '+F.hull.len);
   if(F.hull.cut[0]<.25-1e-9||F.hull.cut[1]>.75+1e-9)bad.push('cut '+F.hull.cut.join('-')+' outside the midbody');
   if(!H.slots['hull.S.0']||!H.slots['hull.N.0'])bad.push('an open end');
   return bad;},
  'hulk parts only near the bed':H=>H.style.nearBed?[]:Object.keys(H.slots).filter(k=>PARTS[H.slots[k]]&&PARTS[H.slots[k]].hulk).map(k=>k+' '+H.slots[k]),
  'one hull section and one wheelhouse at most':H=>{const p=partsOf(H),bad=[];
   if(p.filter(x=>x==='hullSection').length>1)bad.push('hullSection x'+p.filter(x=>x==='hullSection').length);
   if(p.filter(x=>x==='wheelhouse').length>1)bad.push('wheelhouse x'+p.filter(x=>x==='wheelhouse').length);return bad;},
  'hulkStead only on the bed':H=>H.frame.kind==='hulkStead'&&!(ON_BED[H.style.site]&&H.style.nearBed)?['hulkStead on '+H.style.site]:[],
  'a door to every room':H=>{const bad=[],ids=H.frame.cells.map(c=>c.id).concat(H.frame.hull?['hull']:[]);
   for(const id of ids){const d=Object.keys(H.slots).filter(k=>k.split('.')[0]===id&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door');
    if(d.length!==1)bad.push(id+' has '+d.length+' doors');}
   const fr=H.frame.doorCell,fd=Object.keys(H.slots).find(k=>k.split('.')[0]===fr&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door');
   if(!fd)bad.push('no front door on '+fr);return bad;},
  'fuel, water and a windward wall':H=>{const p=partsOf(H),bad=[];
   if(!p.some(x=>PARTS[x]&&PARTS[x].fuel))bad.push('no fuel stack');
   if(!p.some(x=>PARTS[x]&&PARTS[x].water))bad.push('no zeer or cistern');
   const w=H.slots['yard.'+H.style.windward+'.0'];if(!w||!PARTS[w]||!PARTS[w].wall)bad.push('no wall on the windward side ('+H.style.windward+')');
   return bad;},
  'a flue over the hearth':H=>{const c=H.frame.cells.find(x=>x.use==='hearth');if(!c)return[];
   return Object.keys(H.slots).some(k=>k.startsWith(c.id+'.top.')&&PARTS[H.slots[k]]&&(PARTS[H.slots[k]].flue||H.slots[k]==='vent'))?[]:['hearth '+c.id+' has no flue'];},
  'a ladder only to a flat roof':H=>Object.keys(H.slots).filter(k=>H.slots[k]==='ladder').filter(k=>{const id=k.split('.')[0];
   const rp=PARTS[H.slots[id+'.roof']];return!rp||!rp.walkable;}),
  'pennants for veterans, wind-catchers on towers':H=>{const bad=[];for(const k in H.slots){const p=PARTS[H.slots[k]];if(!p)continue;
   if(p.veteran&&H.style.occupant!=='veteran'&&H.civic!=='musterHall')bad.push(k+' pennant on a '+H.style.occupant);
   if(p.tower&&H.frame.tower!==k.split('.')[0])bad.push(k+' malqaf off the tower');}
   if(H.frame.kind==='windTower'&&!partsOf(H).includes('malqaf'))bad.push('windTower without its malqaf');return bad;},
  'bandit parts only on Hull-Breaker houses':H=>H.style.faction==='BF-01'||H.civic==='wreckCamp'?[]:Object.keys(H.slots).filter(k=>PARTS[H.slots[k]]&&PARTS[H.slots[k]].bandit).map(k=>k+' '+H.slots[k]+' on a '+H.style.faction+' house'),
  'a hull part needs a hull':H=>H.frame.hull?[]:Object.keys(H.slots).filter(k=>PARTS[H.slots[k]]&&PARTS[H.slots[k]].needsHulk&&H.slots[k]!=='rustVine').map(k=>k+' '+H.slots[k]),
  'rust vine only on plate':H=>partsOf(H).includes('rustVine')&&!partsOf(H).some(x=>PARTS[x]&&PARTS[x].hulk)?['rustVine with no hulk part']:[],
  'the tower stands two storeys':H=>H.frame.kind==='musterTower'&&!(cellOf(H,H.frame.tower)&&cellOf(H,H.frame.tower).storeys>=2)?['tower of one storey']:[],
  'outlaws keep high sills, veterans bar the door':H=>{const bad=[];
   if((H.style.occupant==='outlaw'||H.style.faction==='BF-01')&&!(H.style.sill>=1.8))bad.push('sill '+H.style.sill+' under 1.8 m');
   if(H.style.occupant==='veteran'&&!partsOf(H).includes('barred'))bad.push('veteran without a barred door');return bad;},
  'what the occupant needs':H=>{const p=partsOf(H),need=(MUST[H.style.occupant]||[]).filter(x=>!(x==='salvageYard'&&!H.style.nearBed));
   return need.filter(x=>p.indexOf(x)<0).map(x=>H.style.occupant+' without '+x);},
  'on its lot':H=>{const n=H.need,M=WEALTH[H.wealth],bad=[];
   if(n.w>H.lot.w-2*M.side+1e-6)bad.push('width '+n.w+' > lot '+H.lot.w);
   if(n.d>H.lot.d-M.front-M.back+1e-6)bad.push('depth '+n.d+' > lot '+H.lot.d);return bad;},
  'under its cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > '+CAP[H.wealth]]:[]
 };

 function signature(H){const F=H.frame,S=H.style,ks=Object.keys(H.slots).sort();
  return[H.wealth,F.kind,F.cells.length,F.hull?F.hull.kind:'-',S.occupant,S.site,S.faction].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');}

 /* ---- the civic buildings (section 7; D3): a fixed plan each, drawn and checked as a house of the rich menu */
 const CIVIC=['fireHouse','musterHall','granaryYard','hulkHall'];
 function civic(kind,seed){seed=seed>>>0;const wealth='rich',M=WEALTH[wealth],h=M.h;
  const F={kind:'civic',module:MOD,storeys:1,cells:[],doorCell:'c0'},slots={};
  const S={site:kind==='hulkHall'?'strand':'bed',occupant:'civic',nearBed:true,bed:'east',windward:'W',faction:'free',age:'old',wear:'sound',
   wallMain:'bandedFired',wallAlt:'fired',sill:1.2,scrap:null};
  if(kind==='fireHouse'){/* a banded-brick dome over the hearth lit from Jimjam's fire, a sun disc over the door */
   F.cells=[cell('c0',0,0,4.8,4.8,h,'shrine','dome')];
   Object.assign(slots,{'c0.wall':'bandedFired','c0.roof':'domeBanded','c0.S.0':'brickArch','c0.S.1':'jaliGypsum','c0.top.0':'chimney',
    'cool.0':'zeer','yard.W.0':'mudWall','yard.S.0':'gate','dress.0':'dungStack','dress.1':'sunDisc','dress.2':'gypsumBand'});}
  else if(kind==='musterHall'){/* a vaulted hall, a brick tower, orange pennants and an Iziz shade sail */
   F.cells=[cell('c0',-4.2,.3,4.2,4.2,h,'lookout','dome',2),cell('c1',1.8,0,7.8,3.6,h,'hall','vault')];F.storeys=2;F.tower='c0';F.doorCell='c1';
   Object.assign(slots,{'c0.wall':'fired','c0.roof':'domeBanded','c0.S.0':'barred','c0.top.2':'pennant','c1.wall':'bandedFired','c1.roof':'vault',
    'c1.S.0':'brickArch','c1.S.1':'jaliGypsum','c1.top.0':'chimney','cool.0':'cistern','cool.2':'sail','yard.W.0':'mudWall','yard.S.0':'gate',
    'dress.0':'dungStack','dress.1':'gypsumBand'});}
  else if(kind==='granaryYard'){/* domed granaries round a common clamp, the keeper's vaulted store */
   F.cells=[cell('c0',0,0,4.8,3.0,h,'store','vault')];
   Object.assign(slots,{'c0.wall':'fired','c0.roof':'vault','c0.S.0':'brickArch','c0.S.1':'slit','c0.top.0':'vent',
    'ann.0':'granary','ann.1':'granary','ann.2':'clamp','ann.3':'granary','cool.0':'cistern','yard.W.0':'mudWall','yard.S.0':'gate',
    'dress.0':'dungStack','dress.1':'sunDisc'});}
  else if(kind==='hulkHall'){/* a barge's midbody on its keel, ends walled, a market or meeting hall; a clerk's vault beside it */
   const srcL=30,len=13.2,beam=9,a=.28;
   F.hull={kind:'barge',srcL,len,beam,depth:4.2,cut:[a,r2(a+len/srcL)],keelGap:0,x:r2(-(len+3.0)/2+len/2),z:0};
   F.cells=[cell('c0',r2(-(len+3.0)/2+len+1.5),0,3.0,3.0,h,'store','vault')];F.doorCell='hull';
   Object.assign(slots,{'hull.roof':'hullSection','hull.S.0':'hatch','hull.N.0':'porthole','c0.wall':'fired','c0.roof':'vault','c0.S.0':'brickArch',
    'c0.top.0':'funnelChimney','cool.0':'cistern','yard.W.0':'plateFence','yard.S.0':'gate','dress.0':'dungStack','dress.1':'rustVine'});}
  else throw new Error('DLFMOD.civic: no civic building '+kind);
  const ex=extents(F);
  const lot={w:r2(Math.ceil((ex.x1-ex.x0+2*M.side+ANNEX)/MOD)*MOD),d:r2(Math.max(LOT_D,Math.ceil((ex.z1-ex.z0+M.front+M.back)/MOD)*MOD))};
  const H={id:'dlf-civic-'+kind+'-'+seed,world:0,wealth,seed,civic:kind,lot,frame:F,style:S,slots};
  H.need=needOf(H);H.tris=E.trisOf(H);H.interior=interior(H);return H;}

 const E=KMH.create({name:'DLFMOD',idPrefix:'dlf-',kitId:'dilihan-frontier',defaultWealth:'poor',
  parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,signature});
 /* the key every later step uses (interiors, the hamlet): it takes every option that changes the house */
 E.keyOf=H=>'dil_fr_'+H.wealth+'@'+H.seed+':'+[H.style.occupant,H.style.site,H.style.nearBed?1:0,H.style.faction,H.style.bed,H.style.windward,H.style.breakerShare==null?0:H.style.breakerShare].join(',');
 return Object.assign(E,{OCCUPANTS,SITES,HULK_P,HULLS,SPAN,MOD,ANNEX,WEALTH_M:WEALTH,CIVIC,civic,ctxOf,rects,extents});
})();
if(typeof module!=='undefined')module.exports=DLFMOD;
