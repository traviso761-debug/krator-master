/* ================================================================= IZIZ VERNACULAR: the desert tier, the record (88s)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), order-free per slot.
   The Izani houses of the Bowl and the eastern desert (kits/iziz-vernacular/PLAN-DESERT.md): a second spec on
   core/modhouse beside IZMOD (88p). A house is a set of CELLS (each one roof span wide: a barrel vault, a dome, a flat or
   walked roof on palm and poplar poles, a palm-frond shade roof), not a box cut into bays; its slots are keyed by cell:
     <cell>.wall  <cell>.roof  <cell>.<edge>.<n> (openings; edge S is the street, +z)  <cell>.top.0  cornice  shade.0
     ann.<n> (annexes in the back yard)  yard.0  dress.<n>
   Spec on core/modhouse/10-core-modhouse.js (KMODHOUSE.create):
     IZDMOD.house({id, world, wealth, seed, site, occupant, place, water, abandoned, weighyard})
       site      'salt' | 'oasis' | 'redrock'       (default drawn from the seed)
       occupant  'merchant' | 'tapper' | 'gardener' | 'warden' | 'keeper' | 'caravan' | 'salt' | 'hunter' | 'mercenary'
       kind      a frame to build (the sheet's rows); refused where the wealth or site does not take it
       place     'mantis' forbids kershef (the monsoon melts it); abandoned: true lets wear be 'failing'
       water     'cistern' | 'well' | 'channel'      (a well or channel in reach spares the cistern)
     -> {id, world, wealth, seed, lot, frame:{kind, site, occupant, cells:[...], court, storeys, ...}, style, slots, need, tris, interior}
     IZDMOD.validate(H), IZDMOD.edit(H, delta), IZDMOD.signature(H), IZDMOD.setFit(fn)
     IZDMOD.cellEdges(H) -> {c0: {S: {len, shared, rock, n}, ...}, ...}   the openings' edges (the drawer reads it)
   A cell is {id, x, z, w, l, h, storeys, axis ('x' | 'z': the vault's run), open, open2?, rock?}: x, z its centre, w along x,
   l along z, measured on the wall centre lines; a shared edge is one wall. Avoids || on numeric defaults (check_port). */
const IZDMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const R=typeof KRAND!=='undefined'?KRAND:require('../../../core/rand/08-core-rand.js');
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['poor','middle','rich'],PM=['poor','middle'],MR=['middle','rich'],RICH=['rich'];
 const SITES=['salt','oasis','redrock'];

 /* ------------------------------------------------------------------ the parts */
 const PARTS={
  /* wall bodies (one per cell) */
  wall_kershef:  {slot:'wall',wealth:PM,sites:['salt'],t:.60,tris:40,name:'salt-mud (kershef) block wall'},
  wall_mudbrick: {slot:'wall',wealth:ALL,t:.50,tris:40,name:'mudbrick wall, mud-plastered'},
  wall_dasri:    {slot:'wall',wealth:PM,t:.55,tris:70,name:'battered mudbrick wall with mud courses (the Dasri way)'},
  wall_rubble:   {slot:'wall',wealth:ALL,sites:['redrock','salt'],t:.60,tris:60,name:'red sandstone rubble wall, mud-set'},
  wall_ashlar:   {slot:'wall',wealth:RICH,t:.50,mark:true,tris:60,name:'red sandstone ashlar (the desert\'s orange ashlar)'},
  wall_frond:    {slot:'wall',wealth:['poor'],sites:['oasis','salt'],t:.10,tris:90,name:'palm poles and frond screens'},
  /* doors */
  door_curtain:  {slot:'door',wealth:['poor'],w:.85,tris:30,name:'goat-hair door curtain'},
  door_palmboard:{slot:'door',wealth:PM,w:.90,tris:50,name:'palm-board door'},
  door_barred:   {slot:'door',wealth:ALL,w:.90,tris:80,name:'barred palm-board door'},
  door_framed:   {slot:'door',wealth:MR,w:1.00,mark:true,tris:120,name:'imported hardwood door in an Iziz-orange surround'},
  door_iwan:     {slot:'door',wealth:MR,w:0,iwan:true,tris:160,name:'iwan: the vault open to the court'},
  door_perron:   {slot:'door',wealth:RICH,w:1.40,mark:true,tris:260,name:'ashlar perron and portal'},
  door_gate:     {slot:'door',wealth:MR,w:1.60,tris:150,name:'studded gate between posts'},
  /* windows */
  win_vent:      {slot:'window',wealth:ALL,tris:10,name:'vent hole high in the wall'},
  win_grille:    {slot:'window',wealth:ALL,tris:40,name:'fired-brick lattice'},
  win_shutter:   {slot:'window',wealth:MR,tris:60,name:'louvre-shuttered window'},
  win_glass:     {slot:'window',wealth:RICH,glass:true,tris:50,name:'glazed casement (an import)'},
  win_lit:       {slot:'window',wealth:RICH,lit:true,tris:70,name:'lamp-lit window'},
  win_blank:     {slot:'window',wealth:ALL,tris:0,name:'blank wall'},
  /* roofs (one per cell) */
  roof_flat:     {slot:'roof',wealth:ALL,span:3.0,spouts:true,tris:60,name:'flat mud roof on reed mats and palm poles'},
  roof_terrace:  {slot:'roof',wealth:ALL,span:3.0,walk:true,tris:90,name:'walked roof terrace behind a parapet'},
  roof_vault:    {slot:'roof',wealth:ALL,span:4.5,tris:180,name:'mudbrick barrel vault'},
  roof_dome:     {slot:'roof',wealth:ALL,span:4.5,dome:true,tris:220,name:'mudbrick dome'},
  roof_copperdome:{slot:'roof',wealth:RICH,span:6.0,dome:true,copper:true,mark:true,tris:420,name:'fired-brick dome under a verdigris copper cap'},
  roof_frond:    {slot:'roof',wealth:['poor'],span:3.0,tris:120,name:'palm-frond shade roof on poles'},
  /* roof tops */
  top_badgir:    {slot:'top',wealth:MR,tris:220,name:'one-sided wind-catcher'},
  top_badgir4:   {slot:'top',wealth:RICH,tris:480,name:'four-sided wind-catcher'},
  top_ladder:    {slot:'top',wealth:ALL,tris:40,name:'palm-pole ladder to the roof'},
  top_jars:      {slot:'top',wealth:ALL,tris:60,name:'water jars on the roof'},
  top_sleepframe:{slot:'top',wealth:ALL,tris:50,name:'palm-rib sleeping frame for hot nights'},
  top_dovecote:  {slot:'top',wealth:MR,tris:160,name:'mudbrick dovecote turret'},
  /* cornices (the parapet) */
  cornice_plain: {slot:'cornice',wealth:PM,tris:30,name:'plain mud parapet'},
  cornice_mudstep:{slot:'cornice',wealth:ALL,mark:true,tris:90,name:'stepped mudbrick parapet (the Izani step)'},
  cornice_ashlarstep:{slot:'cornice',wealth:RICH,mark:true,tris:160,name:'stepped ashlar parapet'},
  /* shade on the sun face */
  shade_frondporch:{slot:'shade',wealth:PM,proj:1.8,tris:90,name:'frond porch on palm posts'},
  shade_awning:  {slot:'shade',wealth:MR,proj:1.4,tris:70,name:'Iziz-orange striped canvas awning'},
  shade_loggia:  {slot:'shade',wealth:MR,proj:2.0,tris:200,name:'palm-rib loggia'},
  shade_arcade:  {slot:'shade',wealth:RICH,proj:2.2,tris:360,name:'ashlar arcade'},
  /* annexes in the back yard */
  ann_cistern:   {slot:'annex',wealth:ALL,water:true,tris:200,name:'domed cistern (ab-anbar)'},
  ann_oven:      {slot:'annex',wealth:ALL,tris:80,name:'bread oven'},
  ann_pen:       {slot:'annex',wealth:ALL,tris:90,name:'beast pen of mud walls and palm hurdles'},
  ann_resinstore:{slot:'annex',wealth:ALL,tris:110,name:'resin store'},
  ann_datestore: {slot:'annex',wealth:ALL,tris:110,name:'date store'},
  ann_saltstore: {slot:'annex',wealth:ALL,tris:100,name:'salt store'},
  ann_hideframe: {slot:'annex',wealth:ALL,tris:70,name:'hide-stretching frame'},
  /* the yard */
  yard_mudwall:  {slot:'yard',wealth:ALL,tris:80,name:'mud yard wall'},
  yard_palmfence:{slot:'yard',wealth:PM,tris:90,name:'palm-rib fence'},
  yard_court:    {slot:'yard',wealth:MR,tris:180,name:'court with a pool and planters'},
  yard_weighyard:{slot:'yard',wealth:MR,tris:220,name:'weigh yard with its beam'},
  /* dress */
  dress_ochreband:{slot:'dress',wealth:ALL,mark:true,tris:20,name:'ochre band round the door'},
  dress_sunorb:  {slot:'dress',wealth:MR,mark:true,tris:90,name:'Sun-and-Orb medallion over the door'},
  dress_banner:  {slot:'dress',wealth:MR,mark:true,tris:60,name:'Iziz-orange banner'},
  dress_trophy:  {slot:'dress',wealth:ALL,tris:140,name:'a Bowl mantis head over the door'},
  dress_saltcrust:{slot:'dress',wealth:ALL,sites:['salt'],tris:10,name:'white salt bloom on the wall foot'},
  dress_patch:   {slot:'dress',wealth:ALL,salvage:true,tris:30,name:'a patch of Ancient salvage sheet'}
 };

 /* ------------------------------------------------------------------ frames, occupants, menus */
 const FRAMES={
  arish:   {wealth:['poor'],sites:['oasis','salt']},
  vaultrow:{wealth:PM,sites:SITES},
  domecell:{wealth:['poor'],sites:['salt','redrock']},
  court:   {wealth:MR,sites:SITES},
  ledge:   {wealth:PM,sites:['redrock']},
  tower:   {wealth:RICH,sites:['oasis']}
 };
 const OCC={
  merchant: {frames:[['court',5],['tower',3],['vaultrow',2]],sites:SITES,must:['ann_cistern'],room:'study'},
  tapper:   {frames:[['arish',5],['vaultrow',3]],sites:['oasis','redrock'],must:['ann_resinstore']},
  gardener: {frames:[['vaultrow',4],['arish',3]],sites:['oasis'],must:['ann_datestore']},
  warden:   {frames:[['vaultrow',3],['domecell',3],['court',2]],sites:SITES,door:'door_barred',terrace:true},
  keeper:   {frames:[['domecell',5],['vaultrow',2]],sites:SITES,must:['ann_cistern']},
  caravan:  {frames:[['arish',3],['vaultrow',3]],sites:SITES,must:['ann_pen']},
  salt:     {frames:[['domecell',5],['arish',2]],sites:['salt'],must:['ann_saltstore']},
  hunter:   {frames:[['vaultrow',4],['court',2]],sites:SITES,must:['ann_hideframe','ann_pen'],dress:'dress_trophy'},
  mercenary:{frames:[['vaultrow',3],['court',3]],sites:SITES,door:'door_barred',terrace:true,room:'barracks'}
 };
 const WEALTH={
  poor:{
   lot:[13,15],
   frame:[['vaultrow',4],['domecell',3],['arish',3],['ledge',2]],
   occupant:[['tapper',3],['gardener',3],['warden',2],['keeper',2],['caravan',3],['salt',2],['hunter',1],['mercenary',1]],
   door:[['door_curtain',4],['door_palmboard',5]],
   win:[['win_vent',4],['win_grille',3]],side:[['win_vent',3],['win_blank',5]],
   cornice:[['cornice_plain',5],['cornice_mudstep',4]],
   shade:[['shade_frondporch',1]],
   yard:[['yard_mudwall',4],['yard_palmfence',4]],
   dasri:.5
  },
  middle:{
   lot:[21,21],
   frame:[['vaultrow',5],['court',4],['ledge',2]],
   occupant:[['merchant',3],['tapper',1],['gardener',2],['warden',2],['keeper',1],['caravan',1],['hunter',2],['mercenary',2]],
   door:[['door_framed',5],['door_palmboard',3]],
   win:[['win_shutter',5],['win_grille',3]],side:[['win_grille',3],['win_vent',3],['win_blank',3]],
   cornice:[['cornice_mudstep',7],['cornice_plain',2]],
   shade:[['shade_awning',4],['shade_loggia',3],['shade_frondporch',3]],
   yard:[['yard_mudwall',5],['yard_palmfence',2],['yard_court',3]],
   dasri:.25
  },
  rich:{
   lot:[28,31],
   frame:[['court',6],['tower',4]],
   occupant:[['merchant',6],['mercenary',2],['hunter',1]],
   door:[['door_perron',5],['door_framed',3]],
   win:[['win_shutter',4],['win_lit',4],['win_grille',2]],side:[['win_grille',4],['win_shutter',3],['win_blank',2]],
   cornice:[['cornice_ashlarstep',6],['cornice_mudstep',3]],
   shade:[['shade_arcade',5],['shade_loggia',3]],
   yard:[['yard_court',5],['yard_mudwall',2]],
   dasri:0
  }
 };
 const CAP={poor:4000,middle:9000,rich:18000};
 const FRAME_TRIS={poor:300,middle:600,rich:900};
 const SALVAGE=1/8;
 const MARKS={poor:1,middle:2,rich:3};

 const sub=(seed,name)=>R.child(seed>>>0,name);

 /* ------------------------------------------------------------------ the frame */
 function cell(id,x,z,w,l,h,o){const c={id,x:r2(x),z:r2(z),w:r2(w),l:r2(l),h:r2(h),storeys:1,axis:'z',open:'S'};
  return o?Object.assign(c,o):c;}

 function chooseSite(seed,wealth,o){
  if(o&&o.site){if(SITES.indexOf(o.site)<0)throw new Error('IZDMOD: no site '+o.site);return o.site;}
  return pickW(seed,'site',wealth==='rich'?[['oasis',6],['redrock',2],['salt',1]]:[['oasis',4],['salt',3],['redrock',3]]);
 }
 function chooseOccupant(seed,wealth,site,o){
  if(o&&o.occupant){if(!OCC[o.occupant])throw new Error('IZDMOD: no occupant '+o.occupant);return o.occupant;}
  const m=WEALTH[wealth].occupant.filter(e=>OCC[e[0]].sites.indexOf(site)>=0);
  return pickW(seed,'occupant',m.length?m:WEALTH[wealth].occupant);
 }
 function chooseKind(seed,wealth,site,occ,want){
  const ok=k=>FRAMES[k].wealth.indexOf(wealth)>=0&&FRAMES[k].sites.indexOf(site)>=0;
  if(want){if(!FRAMES[want])throw new Error('IZDMOD: no frame '+want);if(!ok(want))throw new Error('IZDMOD: '+want+' is not built '+wealth+' on '+site);return want;}
  let m=OCC[occ].frames.filter(e=>ok(e[0]));
  /* the red rock's ledges house anyone poor or middling who works there */
  if(site==='redrock'&&ok('ledge'))m=m.concat([['ledge',3]]);
  if(!m.length)m=WEALTH[wealth].frame.filter(e=>ok(e[0]));
  if(!m.length)m=[['vaultrow',1]];
  return pickW(seed,'kind',m);
 }

 function frameOf(seed,wealth,_kind,o){
  o=o||{};
  const site=chooseSite(seed,wealth,o),occupant=chooseOccupant(seed,wealth,site,o);
  const kind=chooseKind(seed,wealth,site,occupant,o.kind);
  const M=WEALTH[wealth],lot={w:M.lot[0],d:M.lot[1]};
  const cells=[];let court=null,storeys=1,plinth=r2(rng(seed,'plinth',.25,.45));
  const h1=r2(rng(seed,'h',wealth==='poor'?2.8:3.0,wealth==='rich'?3.4:3.2));

  if(kind==='arish'){
   const n=irng(seed,'n',1,2),l=r2(rng(seed,'l',2.6,3.0)),h=r2(rng(seed,'ha',2.3,2.5));
   const ws=[];for(let i=0;i<n;i++)ws.push(r2(rng(sub(seed,'c'+i),'w',3.0,4.2)));
   let x=-ws.reduce((a,b)=>a+b,0)/2;
   for(let i=0;i<n;i++){cells.push(cell('c'+i,x+ws[i]/2,0,ws[i],l,h,{axis:'x'}));x+=ws[i];}
   plinth=.1;
  }else if(kind==='vaultrow'){
   const n=wealth==='poor'?irng(seed,'n',2,3):irng(seed,'n',3,4);
   const l=r2(rng(seed,'l',4.5,6.0)),hi=wealth==='poor'?4.0:4.8;
   const ws=[];for(let i=0;i<n;i++)ws.push(r2(rng(sub(seed,'c'+i),'w',3.4,hi)));
   let x=-ws.reduce((a,b)=>a+b,0)/2;
   for(let i=0;i<n;i++){cells.push(cell('c'+i,x+ws[i]/2,0,ws[i],l,h1));x+=ws[i];}
  }else if(kind==='domecell'){
   const n=irng(seed,'n',1,3);
   const s=[];for(let i=0;i<n;i++)s.push(r2(rng(sub(seed,'c'+i),'s',3.4,4.2)));
   /* an L round a scrap of yard: c1 east of c0, their backs in line; c2 behind c0, its east side in line with c0's,
      opening east onto the yard behind c1 */
   cells.push(cell('c0',0,0,s[0],s[0],h1));
   if(n>1)cells.push(cell('c1',s[0]/2+s[1]/2,-s[0]/2+s[1]/2,s[1],s[1],h1));
   if(n>2)cells.push(cell('c2',s[0]/2-s[2]/2,-(s[0]/2+s[2]/2),s[2],s[2],h1,{open:'E'}));
  }else if(kind==='ledge'){
   const n=irng(seed,'n',1,3),l=r2(rng(seed,'l',3.6,5.0));
   const ws=[];for(let i=0;i<n;i++)ws.push(r2(rng(sub(seed,'c'+i),'w',3.0,3.5)));
   let x=-ws.reduce((a,b)=>a+b,0)/2;
   for(let i=0;i<n;i++){cells.push(cell('c'+i,x+ws[i]/2,0,ws[i],l,h1,{rock:'N',cut:r2(rng(sub(seed,'c'+i),'cut',1.2,2.4))}));x+=ws[i];}
  }else if(kind==='court'){
   const rich=wealth==='rich';
   /* the court is wide enough that every range keeps a run of wall on it: the front rooms either side of the entrance,
      the back rooms either side of the iwan (each at least 2.5 m on the court, a door's width inside its walls) */
   const cw=r2(rng(seed,'cw',rich?8.4:8.2,rich?9.6:8.8)),cl=r2(rng(seed,'cl',rich?6.0:4.6,rich?8.0:6.2));
   const dR=r2(rng(seed,'dR',3.8,4.9));
   const X=cw/2+dR,zF=cl/2+dR/2,zB=-(cl/2+dR/2);
   court={x:0,z:0,w:cw,l:cl};
   /* the front range: the entrance passage (a vault or a flat roof along z) and a room either side, out to the corners */
   const ew=r2(rng(seed,'ew',2.6,3.2));
   cells.push(cell('c0',0,zF,ew,dR,h1,{axis:'z',open:'S',open2:'N',entry:true}));
   const sideW=X-ew/2;
   cells.push(cell('c1',-(ew/2+sideW/2),zF,sideW,dR,h1,{axis:'x',open:'N'}));
   if(rich||u(seed,'fr2',1)<.5)cells.push(cell('c2',ew/2+sideW/2,zF,sideW,dR,h1,{axis:'x',open:'N'}));
   /* the back range: the iwan in the middle, rooms either side */
   const iw=r2(rng(seed,'iw',3.2,Math.min(4.6,cw-5.0)));   /* each back room keeps 2.5 m on the court: a door inside its walls */
   const bw=X-iw/2;
   cells.push(cell('c3',0,zB,iw,dR,r2(h1+(rich?.8:.4)),{axis:'z',open:'S',iwan:true}));
   cells.push(cell('c4',-(iw/2+bw/2),zB,bw,dR,h1,{axis:'x',open:'S'}));
   if(rich||u(seed,'br2',1)<.6)cells.push(cell('c5',iw/2+bw/2,zB,bw,dR,h1,{axis:'x',open:'S'}));
   /* the side ranges */
   if(rich||u(seed,'sl',1)<.4)cells.push(cell('c6',-(cw/2+dR/2),0,dR,cl,h1,{axis:'z',open:'E'}));
   if(rich)cells.push(cell('c7',cw/2+dR/2,0,dR,cl,h1,{axis:'z',open:'W'}));
   /* the rich hall behind the iwan, under a dome */
   if(rich){const s=r2(rng(seed,'hall',5.4,6.2));
    cells.push(cell('c8',0,r2(zB-dR/2-s/2),s,s,r2(h1+1.0),{open:'S',via:'c3',hall:true}));}
  }else{ /* tower */
   const s=r2(rng(seed,'s',4.6,5.0));storeys=irng(seed,'storeys',3,5);
   const zs=-1.0;
   cells.push(cell('c0',0,zs,s,s,3.0,{storeys,shaft:true}));
   const n=irng(seed,'n',1,3),l=r2(rng(seed,'l',4.5,5.4));
   const ws=[];for(let i=0;i<n;i++)ws.push(r2(rng(sub(seed,'f'+i),'w',3.4,4.4)));
   /* the low cells at the shaft's foot, east then west, their fronts in line with the shaft's */
   let xe=s/2,xw=-s/2;
   for(let i=0;i<n;i++){
    const zc=r2(zs+s/2-l/2);
    if(i%2===0){cells.push(cell('c'+(i+1),xe+ws[i]/2,zc,ws[i],l,h1));xe+=ws[i];}
    else{cells.push(cell('c'+(i+1),xw-ws[i]/2,zc,ws[i],l,h1));xw-=ws[i];}
   }
   plinth=r2(rng(seed,'plinth',.5,.8));
  }
  return{lot,frame:{kind,site,occupant,cells,court,storeys,plinth}};
 }

 /* which edges are shared, against rock, or open; how many opening slots each carries */
 const EDGES=['S','N','E','W'];
 function edgeLine(c,e){
  if(e==='S')return{axis:'x',at:c.z+c.l/2,a:c.x-c.w/2,b:c.x+c.w/2};
  if(e==='N')return{axis:'x',at:c.z-c.l/2,a:c.x-c.w/2,b:c.x+c.w/2};
  if(e==='E')return{axis:'z',at:c.x+c.w/2,a:c.z-c.l/2,b:c.z+c.l/2};
  return{axis:'z',at:c.x-c.w/2,a:c.z-c.l/2,b:c.z+c.l/2};
 }
 /* the parts of an edge no other cell's wall covers */
 function overlaps(cells,c,e){
  const L=edgeLine(c,e),out=[];
  for(const d of cells){if(d===c)continue;
   for(const f of EDGES){const M=edgeLine(d,f);
    if(M.axis!==L.axis||Math.abs(M.at-L.at)>.05)continue;
    const a=Math.max(L.a,M.a),b=Math.min(L.b,M.b);if(b-a>.05)out.push({a,b,cell:d.id});}}
  return out;
 }
 function freeRun(L,ov){
  const cuts=ov.slice().sort((p,q)=>p.a-q.a);let x=L.a,best={a:L.a,b:L.a};
  for(const o of cuts){if(o.a-x>best.b-best.a)best={a:x,b:o.a};x=Math.max(x,o.b);}
  if(L.b-x>best.b-best.a)best={a:x,b:L.b};
  return best;
 }
 /* each edge: its length, the run of it that is open (fa..fb), how many opening slots it carries (n). A cell that opens
    through a shared wall (c.via: the rich hall into the iwan) carries one door slot on the run it shares with that cell */
 function cellEdges(H){
  const out={},cells=H.frame.cells;
  for(const c of cells){const E={};
   for(const e of EDGES){const L=edgeLine(c,e),len=r2(L.b-L.a),ov=overlaps(cells,c,e),rock=c.rock===e;
    let run=freeRun(L,ov),n=0;
    if(c.via&&c.open===e){const v=ov.find(o=>o.cell===c.via);if(v){run={a:v.a,b:v.b};n=1;}}
    else if(!rock){
     /* the run an opening can use: inside the cell's own walls (a cell that yields a shared wall stands its own wall inside
        it, cellOuter) and clear of a neighbour's wall astride the run's end (the as-built probe found a back room's door cut
        half into the iwan's wall) */
     /* at the thickest wall a cell can take (TMAX), so the slots do not hang on which wall the fill picks */
     const t=TMAX,cells0=cells,idx=cells0.indexOf(c),yl=k=>overlaps(cells0,c,k).some(o=>cells0.findIndex(d=>d.id===o.cell)<idx);
     const k0=L.axis==='x'?'W':'N',k1=L.axis==='x'?'E':'S',e0=L.axis==='x'?c.x-c.w/2:c.z-c.l/2,e1=L.axis==='x'?c.x+c.w/2:c.z+c.l/2;
     const lo=e0+(yl(k0)?1.5*t:t/2),hi=e1-(yl(k1)?1.5*t:t/2);
     run={a:Math.max(run.a>L.a+1e-6?run.a+t/2:run.a,lo),b:Math.min(run.b<L.b-1e-6?run.b-t/2:run.b,hi)};
     const rl=run.b-run.a;n=rl<1.2?0:Math.max(1,Math.floor((rl-.4)/1.6));}
    const covered=ov.reduce((t,o)=>t+o.b-o.a,0);
    E[e]={len,shared:covered>=len*.5,rock,fa:r2(run.a),fb:r2(run.b),n};}
   out[c.id]=E;}
  return out;
 }

 /* the cell's drawn outline (its walls' outer faces): a wall on a free edge stands astride the centre line; a wall two cells
    share belongs to the lower-numbered cell, so the other stops flush against it. The interior plans in this outline */
 function cellOuter(H,c){
  const cells=H.frame.cells,t=wallT(H,c),idx=cells.indexOf(c),out={};
  for(const e of EDGES){const ov=overlaps(cells,c,e);
   const yields=ov.some(o=>cells.findIndex(d=>d.id===o.cell)<idx);
   out[e]=yields?-t/2:t/2;}
  const x0=c.x-c.w/2-out.W,x1=c.x+c.w/2+out.E,z0=c.z-c.l/2-out.N,z1=c.z+c.l/2+out.S;
  return{x0:r3(x0),x1:r3(x1),z0:r3(z0),z1:r3(z1),w:r3(x1-x0),l:r3(z1-z0),x:r3((x0+x1)/2),z:r3((z0+z1)/2),t};
 }
 const TMAX=.6;   /* the thickest wall part (kershef, rubble) */
 function wallT(H,c){const p=PARTS[H.slots&&H.slots[c.id+'.wall']];return p?p.t:.5;}

 /* ------------------------------------------------------------------ the style */
 function styleOf(seed,wealth,F,o){
  o=o||{};const M=WEALTH[wealth],S={site:F.site,occupant:F.occupant};
  S.place=o.place?String(o.place):null;
  S.abandoned=!!o.abandoned;
  const site=F.site;
  /* the wall: kershef only on the salt flats and never at Mantis; rubble on the red rock; ashlar for the rich */
  let wl;
  if(wealth==='rich')wl=[['wall_ashlar',5],['wall_mudbrick',3]];
  else if(site==='salt')wl=[['wall_kershef',S.place==='mantis'?0:5],['wall_mudbrick',3],['wall_rubble',1]];
  else if(site==='redrock')wl=[['wall_rubble',5],['wall_mudbrick',3]];
  else wl=[['wall_mudbrick',1]];
  S.wall=pickW(seed,'wall',wl);
  S.dasri=S.wall==='wall_mudbrick'&&u(seed,'dasri',1)<M.dasri;
  if(S.dasri)S.wall='wall_dasri';
  S.door=OCC[F.occupant].door&&wealth!=='rich'?OCC[F.occupant].door:pickW(seed,'door',M.door);
  S.win=pickW(seed,'win',M.win);
  S.side=pickW(seed,'side',M.side);
  S.cornice=pickW(seed,'cornice',M.cornice);
  S.shade=pickW(seed,'shade',M.shade);
  S.yard=o.weighyard&&wealth!=='poor'?'yard_weighyard':pickW(seed,'yard',M.yard);
  if(F.kind==='court'&&S.yard!=='yard_weighyard')S.yard='yard_court';
  if(wealth==='poor'&&S.yard==='yard_court')S.yard='yard_mudwall';
  const water=o.water?String(o.water):(site==='oasis'&&u(seed,'water',1)<.5?'channel':'cistern');
  S.water=water;
  S.salvage=u(seed,'salvage',1)<SALVAGE;
  S.wear=S.abandoned?pickW(seed,'wear',[['failing',6],['patched',2]]):
   pickW(seed,'wear',wealth==='poor'?[['sound',6],['patched',3]]:wealth==='middle'?[['sound',8],['patched',2]]:[['sound',1]]);
  S.mix=wealth==='poor'?1:wealth==='middle'?2:3;
  S.lit=wealth==='rich';
  return S;
 }

 /* ------------------------------------------------------------------ the slots */
 function roofFor(seed,wealth,F,c,S){
  if(F.kind==='arish')return'roof_frond';
  if(c.shaft)return'roof_vault';
  if(c.hall)return wealth==='rich'?'roof_copperdome':'roof_dome';
  if(F.kind==='domecell')return'roof_dome';
  if(F.kind==='ledge')return u(sub(seed,c.id),'roof',1)<.6?'roof_terrace':'roof_flat';
  if(c.entry)return pickW(sub(seed,c.id),'roof',[['roof_flat',1],['roof_vault',2]]);
  const span=Math.min(c.w,c.l)-PARTS[S.wall].t;
  if(span<=3.0&&u(sub(seed,c.id),'flat',1)<.35)return OCC[F.occupant].terrace?'roof_terrace':'roof_flat';
  return'roof_vault';
 }
 function vaultSpan(c,t){return c.axis==='x'?c.l-t:c.w-t;}

 function fill(seed,wealth,F,S,o){
  const slots={},E=cellEdges({frame:F}),M=WEALTH[wealth];
  const wallT=PARTS[S.wall].t;
  let glassLeft={};
  for(const c of F.cells){
   const cs=sub(seed,c.id);
   slots[c.id+'.wall']=F.kind==='arish'?'wall_frond':c.shaft&&wealth==='rich'?'wall_ashlar':S.wall;
   slots[c.id+'.roof']=roofFor(seed,wealth,F,c,S);
   glassLeft[c.id]=1;
   for(const e of EDGES){const ed=E[c.id][e];if(!ed.n)continue;
    const isOpen=c.open===e||c.open2===e,face=isOpen||e==='S';
    for(let i=0;i<ed.n;i++){
     const k=c.id+'.'+e+'.'+i;
     if(isOpen&&i===Math.floor(ed.n/2)){
      let d;
      if(c.iwan)d='door_iwan';
      else if(c.entry&&e==='S')d=S.door;
      else if(e==='S'&&(F.kind!=='court'))d=c.id==='c0'||c.shaft?S.door:(wealth==='poor'?'door_curtain':'door_palmboard');
      else d=wealth==='poor'?'door_curtain':'door_palmboard';
      if(wealth==='rich'&&d==='door_palmboard')d='door_framed';
      if(d==='door_curtain'&&wealth!=='poor')d='door_palmboard';
      slots[k]=d;continue;
     }
     if(c.iwan&&isOpen){slots[k]='win_blank';continue;}
     let w=face?S.win:S.side;
     if(wealth==='rich'&&face&&glassLeft[c.id]&&u(cs,'glass:'+k,1)<.35){w='win_glass';glassLeft[c.id]=0;}
     slots[k]=w;
    }
   }
  }
  /* the street door: the frames other than the court put it in c0's front (the shaft's, for a tower) */
  if(F.kind!=='court'){const c0=F.cells[0],ed=E[c0.id].S;if(ed.n){slots[c0.id+'.S.'+Math.floor(ed.n/2)]=S.door;}}
  /* roof tops */
  const walked=F.cells.filter(c=>PARTS[slots[c.id+'.roof']].walk);
  for(const c of walked)slots[c.id+'.top.0']=c.shaft?null:'top_ladder';
  if(F.kind==='tower'){slots['c0.top.0']='top_badgir4';}
  else if(wealth!=='poor'&&F.kind!=='arish'){
   const big=F.cells.filter(c=>!c.iwan&&!c.entry&&!PARTS[slots[c.id+'.roof']].walk).sort((a,b)=>b.w*b.l-a.w*a.l||(a.id<b.id?-1:1))[0];
   if(big&&(wealth==='rich'||u(seed,'badgir',1)<.6))slots[big.id+'.top.0']=wealth==='rich'?'top_badgir4':'top_badgir';
  }
  for(const c of F.cells){const k=c.id+'.top.0';if(slots[k]!==undefined&&slots[k]!==null)continue;
   const rf=slots[c.id+'.roof'];if(rf!=='roof_flat'||F.kind==='arish')continue;
   const x=u(sub(seed,c.id),'top',1);
   if(x<.25)slots[k]='top_jars';else if(x<.35&&wealth!=='poor')slots[k]='top_dovecote';}
  for(const c of walked){const k=c.id+'.top.1';if(!c.shaft&&u(sub(seed,c.id),'sleep',1)<.5)slots[k]='top_sleepframe';}
  for(const k of Object.keys(slots))if(slots[k]===null)delete slots[k];
  /* the parapet, the shade, the yard */
  if(F.kind!=='arish')slots.cornice=S.cornice;
  if(F.kind!=='court'&&F.kind!=='arish')slots['shade.0']=S.shade;
  else if(F.kind==='court'&&wealth==='rich')slots['shade.0']='shade_arcade';
  else if(F.kind==='court'&&u(seed,'loggia',1)<.5)slots['shade.0']='shade_loggia';
  slots['yard.0']=S.yard;
  /* a studded gate in the yard wall: the weigh yard's, and the caravan hand's beasts' */
  if(S.yard==='yard_weighyard'||(F.occupant==='caravan'&&wealth!=='poor'))slots['yard.gate']='door_gate';
  /* annexes: the occupant's must-haves, the cistern where no well or channel is in reach, then an oven now and then */
  const ann=[];const need=(OCC[F.occupant].must||[]).slice();
  if(S.water==='cistern'&&need.indexOf('ann_cistern')<0)need.push('ann_cistern');
  for(const a of need)ann.push(a);
  if(u(seed,'oven',1)<.5)ann.push('ann_oven');
  ann.forEach((a,i)=>{slots['ann.'+i]=a;});
  /* dress: the Izani mark (an ochre band, the medallion, the banner), the occupant's, the site's, the salvage */
  const dress=[];
  if(OCC[F.occupant].dress)dress.push(OCC[F.occupant].dress);
  if(F.site==='salt')dress.push('dress_saltcrust');
  if(S.salvage)dress.push('dress_patch');
  const marks=()=>Object.keys(slots).filter(k=>PARTS[slots[k]]&&PARTS[slots[k]].mark).length+dress.filter(d=>PARTS[d].mark).length;
  const offer=wealth==='poor'?['dress_ochreband']:['dress_sunorb','dress_banner','dress_ochreband'];
  for(const d of offer){if(marks()>=MARKS[wealth])break;dress.push(d);}
  if(wealth!=='poor'&&u(seed,'banner',1)<.4&&dress.indexOf('dress_banner')<0)dress.push('dress_banner');
  dress.forEach((d,i)=>{slots['dress.'+i]=d;});
  return slots;
 }

 /* ------------------------------------------------------------------ need, tris, interior */
 function bbox(F){let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;
  for(const c of F.cells){x0=Math.min(x0,c.x-c.w/2);x1=Math.max(x1,c.x+c.w/2);z0=Math.min(z0,c.z-c.l/2);z1=Math.max(z1,c.z+c.l/2);}
  return{x0,x1,z0,z1};}
 function needOf(H){
  const F=H.frame,b=bbox(F);let front=0;
  const sh=H.slots['shade.0'];if(sh&&F.kind!=='court')front=PARTS[sh].proj;
  let nAnn=0;for(const k in H.slots)if(k.indexOf('ann.')===0)nAnn++;
  const back=nAnn?3.2:.6,cut=F.kind==='ledge'?Math.max.apply(null,F.cells.map(c=>c.cut)):0;
  return{front:r2(front),back:r2(back+cut),w:r2(b.x1-b.x0+.6),d:r2(b.z1-b.z0+front+back+cut+.6)};
 }
 function extraTris(H){let t=0;for(const c of H.frame.cells)t+=120*c.storeys;return t;}

 const IXW={poor:.2,middle:.5,rich:.8};
 function programs(H){
  const F=H.frame,occ=OCC[F.occupant],n=F.cells.length,out={};
  const order=F.cells.filter(c=>!c.iwan).map(c=>c.id);
  if(F.kind==='tower'){
   const st=F.cells[0].storeys,p=[];for(let i=0;i<st;i++)p.push([i===0?'store':i===1?'living':i===st-1?'bedroom':'study']);
   out.c0=p;
  }
  const rest=order.filter(id=>!out[id]);
  const want=H.wealth==='poor'?['cottage','store','kitchen']:['living','kitchen','bedroom','bedroom','store','bedroom','study','store'];
  if(occ.room)want.splice(1,0,occ.room);
  rest.forEach((id,i)=>{out[id]=[[rest.length===1&&H.wealth==='poor'?'cottage':want[i%want.length]]];});
  for(const c of F.cells)if(c.iwan)out[c.id]=[['hall']];
  return out;
 }
 function doorAt(H,c,e,E,i){
  const O=cellOuter(H,c),ed=E[c.id][e],n=ed.n,at=ed.fa+(ed.fb-ed.fa)*(i+.5)/n;
  const face=e==='S'?O.z1:e==='N'?O.z0:e==='E'?O.x1:O.x0;
  return e==='S'||e==='N'?[r2(at),r3(face)]:[r3(face),r2(at)];
 }
 const OPP={S:'N',N:'S',E:'W',W:'E'};
 function makeInterior(H){
  const F=H.frame,E=cellEdges(H),prog=programs(H),bodies=[];
  for(const c of F.cells){
   const t=PARTS[H.slots[c.id+'.wall']].t;
   const doors=[];
   for(const e of EDGES){const n=E[c.id][e].n;for(let i=0;i<n;i++){const p=PARTS[H.slots[c.id+'.'+e+'.'+i]];
    if(p&&p.slot==='door')doors.push({at:doorAt(H,c,e,E,i),w:p.iwan?r2(Math.max(1.2,c.w-2*t-.4)):p.w});}}
   /* the cell a hall opens through (c.via) takes the same door in its own wall */
   for(const h of F.cells)if(h.via===c.id){const hd=doorAt(H,h,h.open,E,0),O=cellOuter(H,c),e=OPP[h.open];
    const face=e==='S'?O.z1:e==='N'?O.z0:e==='E'?O.x1:O.x0;
    doors.push({at:e==='S'||e==='N'?[hd[0],r3(face)]:[r3(face),hd[1]],w:PARTS.door_framed.w});}
   const levels=[];for(let s=0;s<c.storeys;s++)levels.push({h:r2(c.h-.3)});
   const O=cellOuter(H,c);
   bodies.push({id:c.id,poly:rect(O.w,O.l,O.x,O.z),y:F.plinth,levels,wall:t,slab:.25,roof:'flat',doors,program:prog[c.id]});
  }
  return{
   key:'vern_dz_'+H.wealth+'_'+F.kind+'_'+F.site+'_'+F.occupant+'@'+H.seed,
   set:'iziz-vernacular-desert',
   name:'Izani desert house, '+H.wealth+' ('+F.kind+', '+F.occupant+')',
   culture:'iziz',wealth:IXW[H.wealth],
   types:['single-family dwelling'],
   lot:[H.lot.w,H.lot.d],bodies,rooms:[],units:1,residence:true,house:H.id,
   note:'IZDMOD.interior ('+F.kind+', '+F.cells.length+' cells)'
  };
 }
 /* the fallen roof of a failing house (abandoned sites only, PLAN-DESERT.md): one vault or dome down, its room full of rubble
    and out of the plan. Never the entrance cell, an iwan, a hall, a shaft, a cell another opens through or a storey under
    another; the house's other rooms keep their own doors. -> the cell's id, or null */
 function collapsed(H){
  if(!H.style||H.style.wear!=='failing')return null;
  const F=H.frame,c0=F.cells[0]&&F.cells[0].id;
  const ok=F.cells.filter(c=>c.id!==c0&&!c.iwan&&!c.hall&&!c.shaft&&c.storeys===1&&!F.cells.some(h=>h.via===c.id)&&
   (H.slots[c.id+'.roof']==='roof_vault'||H.slots[c.id+'.roof']==='roof_dome'));
  if(!ok.length)return null;
  return ok[Math.min(ok.length-1,Math.floor(rng(H.seed,'collapse',0,ok.length)))].id;
 }
 function interior(H,E){const it=makeInterior(H),down=collapsed(H);
  if(down){it.bodies=it.bodies.filter(b=>b.id!==down);it.note+='; '+down+' fallen in (not planned)';}
  E.fits(it);return it;}

 /* ------------------------------------------------------------------ rules */
 const partsIn=(H,pred)=>Object.keys(H.slots).filter(k=>PARTS[H.slots[k]]&&pred(PARTS[H.slots[k]],k));
 const RULES={
  'within triangle cap':H=>H.tris<=CAP[H.wealth]?[]:[H.tris+' > '+CAP[H.wealth]],
  'fits on lot':H=>{const b=[];if(H.need.w>H.lot.w+.2)b.push('width '+H.need.w+' > '+H.lot.w);if(H.need.d>H.lot.d+.2)b.push('depth '+H.need.d+' > '+H.lot.d);return b;},
  'wealth-legal and site-legal parts':H=>{const b=[];
   for(const k in H.slots){const id=H.slots[k],p=PARTS[id];if(!p){b.push(k+': unknown part '+id);continue;}
    if(p.wealth.indexOf(H.wealth)<0)b.push(k+': '+id+' not for '+H.wealth);
    if(p.sites&&p.sites.indexOf(H.frame.site)<0)b.push(k+': '+id+' not on '+H.frame.site);}
   return b;},
  'the frame suits wealth and site':H=>{const f=FRAMES[H.frame.kind];if(!f)return['unknown frame '+H.frame.kind];const b=[];
   if(f.wealth.indexOf(H.wealth)<0)b.push(H.frame.kind+' not for '+H.wealth);
   if(f.sites.indexOf(H.frame.site)<0)b.push(H.frame.kind+' not on '+H.frame.site);return b;},
  'no roof spans past its limit':H=>{const b=[];
   for(const c of H.frame.cells){const p=PARTS[H.slots[c.id+'.roof']],t=PARTS[H.slots[c.id+'.wall']].t;if(!p)continue;
    let span;
    if(p.dome){span=Math.max(c.w,c.l)-t;if(Math.abs(c.w-c.l)>.25)b.push(c.id+': a dome on a cell '+c.w+' x '+c.l+' (not square)');}
    else if(H.slots[c.id+'.roof']==='roof_vault')span=vaultSpan(c,t);
    else span=Math.min(c.w,c.l)-t;
    const lim=p.dome&&span>4.5&&H.wealth!=='rich'?4.5:p.span;
    if(span>lim+1e-6)b.push(c.id+': '+H.slots[c.id+'.roof']+' spans '+r2(span)+' > '+lim);}
   return b;},
  'kershef only on the salt flats, never at Mantis':H=>{const k=partsIn(H,p=>p===PARTS.wall_kershef);
   if(!k.length)return[];const b=[];if(H.frame.site!=='salt')b.push('kershef on '+H.frame.site);if(H.style.place==='mantis')b.push('kershef at Mantis');return b;},
  'copper and glass for the rich, one pane a cell':H=>{const b=[];
   if(H.wealth!=='rich'){for(const k of partsIn(H,p=>p.copper||p.glass||p.lit))b.push(k+' on a '+H.wealth+' house');return b;}
   const per={};for(const k of partsIn(H,p=>p.glass)){const c=k.split('.')[0];per[c]=(per[c]|0)+1;if(per[c]>1)b.push(c+': more than one pane');}
   return b;},
  'water: a cistern, or a well or channel in reach':H=>{
   if(H.style.water==='well'||H.style.water==='channel')return[];
   return partsIn(H,p=>p.water).length?[]:['no cistern and no well or channel'];},
  'shade on the sun face':H=>{const k=H.frame.kind;if(k==='court'||k==='arish')return[];return H.slots['shade.0']?[]:['no shade on '+k];},
  'a wind-catcher stands over a room':H=>{const b=[];
   for(const k of partsIn(H,p=>p===PARTS.top_badgir||p===PARTS.top_badgir4)){const c=H.frame.cells.find(x=>x.id===k.split('.')[0]);
    if(!c)b.push(k+': over no cell');else if(c.iwan)b.push(k+': over the iwan');else if(H.slots[c.id+'.roof']==='roof_frond')b.push(k+': over a frond roof');}
   return b;},
  'a walked roof has a way up and a parapet':H=>{const b=[];const walked=H.frame.cells.filter(c=>PARTS[H.slots[c.id+'.roof']]&&PARTS[H.slots[c.id+'.roof']].walk);
   if(!walked.length)return b;
   if(!H.slots.cornice)b.push('a walked roof with no parapet');
   for(const c of walked)if(!c.shaft&&H.slots[c.id+'.top.0']!=='top_ladder')b.push(c.id+': walked roof with no ladder');
   return b;},
  'salvage: at most one part, only on a salvage house':H=>{const n=partsIn(H,p=>p.salvage).length;
   if(n>1)return['salvage parts '+n];if(n&&!H.style.salvage)return['salvage on a house that drew none'];return[];},
  'the Izani mark':H=>{const n=partsIn(H,p=>p.mark).length;return n>=MARKS[H.wealth]?[]:['marks '+n+' < '+MARKS[H.wealth]];},
  'the occupant\'s must-haves':H=>{const o=OCC[H.frame.occupant],b=[];if(!o)return['unknown occupant '+H.frame.occupant];
   const have=new Set(Object.values(H.slots));
   for(const m of o.must||[])if(!have.has(m))b.push('no '+m);
   if(o.dress&&!have.has(o.dress))b.push('no '+o.dress);
   if(o.door&&H.wealth!=='rich'){const sd=streetDoors(H);if(sd.length&&H.slots[sd[0]]!==o.door)b.push('street door '+H.slots[sd[0]]+', not '+o.door);}
   return b;},
  'the entry cell opens on the street':H=>streetDoors(H).length?[]:['no door on the entry cell\'s street side'],
  'failing only on abandoned sites':H=>H.style.wear==='failing'&&!H.style.abandoned?['failing wear on a lived-in house']:[],
  'poor houses keep no lamp':H=>H.wealth==='poor'&&(H.style.lit||partsIn(H,p=>p.lit).length)?['a lit part on a poor house']:[],
  'cells do not overlap':H=>{const b=[],C=H.frame.cells;
   for(let i=0;i<C.length;i++)for(let j=i+1;j<C.length;j++){const a=C[i],c=C[j];
    const ox=Math.min(a.x+a.w/2,c.x+c.w/2)-Math.max(a.x-a.w/2,c.x-c.w/2),oz=Math.min(a.z+a.l/2,c.z+c.l/2)-Math.max(a.z-a.l/2,c.z-c.l/2);
    if(ox>.05&&oz>.05)b.push(a.id+' overlaps '+c.id);}
   return b;},
  'every cell has a door':H=>{const b=[];for(const c of H.frame.cells){
   if(!partsIn(H,(p,k)=>p.slot==='door'&&k.split('.')[0]===c.id).length)b.push(c.id+' has no door');}return b;}
 };
 /* the house's own door: in the entry cell's street side (c0 in every frame: the court's entrance, the tower's shaft) */
 function streetDoors(H){
  return Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.slot==='door'&&/^c0\.S\./.test(k);});
 }

 function signature(H){
  const ks=Object.keys(H.slots).sort();
  return[H.wealth,H.frame.kind,H.frame.site,H.frame.occupant,H.style.wear].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');
 }

 const E=KMH.create({
  name:'IZDMOD',kitId:'iziz-vernacular-desert',idPrefix:'izdmod-',defaultWealth:'poor',
  parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,signature
 });
 E.cellEdges=cellEdges;
 E.collapsed=collapsed;
 E.cellOuter=cellOuter;
 E.edgeLine=edgeLine;
 E.FRAMES=FRAMES;
 E.OCC=OCC;
 E.SITES=SITES;
 return E;
})();
if(typeof module!=='undefined')module.exports=IZDMOD;
