/* ================================================================= JIMJAM: Modular Houses — The Record (JJMOD, 88p)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND) and KMODHOUSE, keyed
   by name (never by a count of draws). settlements/jimjam/PLAN-MODULAR-HOUSES.md (the owner's answers, 2026-12-14: every
   default). The ordinary houses of Jimjam, the brick city of 50,000 on the Great Trough Lake, and its hanḍu farm belt:
     - brick: red silt, yellow marl, over-fired dark clinker, banded courses; gypsum-ochre plaster on the poor; alabaster jalis;
       white marble only as the rich's trim and podium, never wall mass (PLAN.md 1.5: no marble within 50 km).
     - no scrap and no Ancient salvage on any house (LORE.md 6.14: the flood scoured the ruins away).
     - monsoon heat at 1.5 atm: thick walls, arcades, roof terraces slept on, spouts on every flat roof.
     - no black voids (the owner, 2026-12-10): every door a leaf, every window a shutter, jali, gut pane or (the rich, and a
       middle house's shop front) glass.
   Frames: chawl (poor, 2 to 4 storeys, 3 to 8 households, party walls, an outside stair to front galleries), yard (poor, one
   cell under a vault or a terracotta dome behind a walled yard), kiln (a potter's, glassmaker's or brickmaker's yard: clamp
   and drying hack), strand (the cove ward: net loft, boat shed, ghat steps), shophouse (middle: an arcaded shop below, party
   walls), tower (middle, 3 to 5 storeys, a chhatri on the terrace), gallery (middle: a galleried range round a small court),
   haveli (rich: four ranges round a court, jharokhas, a marble podium, a dome over a room), villa (rich: a lotus tank before
   it, chhatris on the roof), handu (the farm belt's farmstead: house, byre, threshing floor, granary).
   Axes: wealth, ward (lotus, avenue, kiln, strand, handu), trade (PLAN.md 2.3's census trades), storeys, state (new, kept,
   worn), fired (the household's birth-reading: rust, crown, ash, veil; it tints the banding and the door's wheel, never
   geometry). Houses grow by edit: JJMOD.grow adds a storey to a chawl, shophouse or tower, or a room over a yard.
   The house frame: origin at the lot centre on the ground, +z the front (the street), metres. Each body is a box of storeys
   {id, x, z, w, d, y, hs, roof, program, doors}; the planner (88q) draws its walls round the rooms of the interior item. */
const JJMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['poor','middle','rich'],PM=['poor','middle'],MR=['middle','rich'],R=['rich'],P=['poor'],M=['middle'];
 const WARDS=['lotus','avenue','kiln','strand','handu'];
 const STATES=['new','kept','worn'];
 const FIRED=['rust','crown','ash','veil'];
 const WALLS=['red','yellow','banded','clinker','plaster'];
 const TRADES=['tailor','weaver','dyer','potter','glassmaker','mason','chandler','butcher','fishmonger','miller','brewer','healer','inn','scribes','instrument_maker'];
 const KILN_TRADES=['potter','glassmaker','mason'];
 const T={poor:.38,middle:.45,rich:.5},SLAB=.25,DOOR_H_MIN=1.9,DOOR_W_MIN=.85;
 const STOREY={poor:3.0,middle:3.2,rich:3.6};
 const FRAMES={chawl:P,yard:P,kiln:P,strand:PM,handu:PM,shophouse:M,tower:M,gallery:M,haveli:R,villa:R};
 const PARTY_FRAMES=['chawl','shophouse','tower'];
 const GROWS=['chawl','shophouse','tower','yard'];

 const PARTS={
  /* plinths */
  plinthBrick:  {slot:'plinth',wealth:PM,tris:40,name:'a brick plinth with a clinker course'},
  plinthStone:  {slot:'plinth',wealth:MR,tris:60,name:'a dressed stone plinth'},
  plinthMarble: {slot:'plinth',wealth:R,tris:120,marble:true,name:'a stepped white marble podium (trim, not wall mass)'},
  /* doors: every one a leaf */
  doorPlank:    {slot:'door',wealth:ALL,tris:60,leaf:'plank',name:'a plank door in a brick frame'},
  doorStudded:  {slot:'door',wealth:MR,tris:110,leaf:'studded',wheel:true,name:'an iron-studded door with its painted birth-wheel'},
  doorCarved:   {slot:'door',wealth:R,tris:180,leaf:'carved',wheel:true,marble:true,name:'a carved teak door in a marble frame'},
  doorOpen:     {slot:'door',wealth:[],tris:0,leaf:null,forbidden:'black void',name:'an open doorway (refused: no black voids)'},
  /* windows: a row of one face and storey, each window covered */
  winShutter:   {slot:'win',wealth:ALL,tris:30,cover:'shutter',name:'plank shutters on pintles'},
  winJali:      {slot:'win',wealth:ALL,tris:44,cover:'jali',name:'an alabaster jali screen'},
  winGut:       {slot:'win',wealth:PM,tris:30,cover:'gut',name:'gut or oiled-paper panes in a lattice'},
  winPane:      {slot:'win',wealth:MR,tris:36,cover:'glass',glass:true,name:'glass panes (the rich; a middle house\'s shop front)'},
  winOpen:      {slot:'win',wealth:[],tris:0,cover:null,forbidden:'black void',name:'an open hole (refused: no black voids)'},
  /* roofs, one per body */
  flatParapet:  {slot:'roof',wealth:ALL,tris:60,flat:true,name:'a flat terrace behind a brick parapet'},
  flatCrenel:   {slot:'roof',wealth:MR,tris:120,flat:true,name:'a flat terrace behind a crenellated parapet'},
  vaultBrick:   {slot:'roof',wealth:P,tris:140,frames:['yard','kiln','handu'],name:'a brick barrel vault'},
  domeTerra:    {slot:'roof',wealth:ALL,tris:220,dome:true,name:'a terracotta dome on a drum'},
  domeOnion:    {slot:'roof',wealth:R,tris:420,dome:true,name:'a bulbous onion dome with a brass finial'},
  roofThatch:   {slot:'roof',wealth:PM,tris:90,frames:['handu'],name:'a reed-thatched hip (the byre\'s)'},
  /* the front's oriel */
  jharokha:     {slot:'oriel',wealth:MR,tris:260,name:'a jharokha: a corbelled oriel with a jali and a little roof'},
  orielNone:    {slot:'oriel',wealth:ALL,tris:0,name:'no oriel'},
  /* roof life */
  lifeCharpoy:  {slot:'life',wealth:PM,tris:120,name:'charpoys and washing lines on the terrace (slept on in the heat)'},
  lifePots:     {slot:'life',wealth:MR,tris:140,name:'potted herbs and a cane awning on the terrace'},
  lifePavilion: {slot:'life',wealth:R,tris:200,name:'a striped awning pavilion on the terrace'},
  lifeNone:     {slot:'life',wealth:ALL,tris:0,name:'a bare terrace'},
  /* chimney: the clustered stacks */
  stackSingle:  {slot:'chimney',wealth:PM,tris:60,name:'one brick stack'},
  stackPair:    {slot:'chimney',wealth:MR,tris:130,name:'a pair of twisted brick stacks'},
  stackCluster: {slot:'chimney',wealth:R,tris:260,name:'a cluster of four Tudor stacks on one plinth'},
  stackNone:    {slot:'chimney',wealth:ALL,tris:0,name:'no stack (a chulha vents through the wall)'},
  /* the way up */
  stairInside:  {slot:'stair',wealth:ALL,tris:0,name:'the stair inside (the planner\'s)'},
  stairOutside: {slot:'stair',wealth:P,tris:180,frames:['chawl'],name:'an outside brick stair to the front galleries'},
  /* the court */
  courtPlain:   {slot:'court',wealth:ALL,tris:30,name:'a swept brick court'},
  courtWell:    {slot:'court',wealth:ALL,tris:90,name:'a court round a step-well head'},
  courtTank:    {slot:'court',wealth:R,tris:160,name:'a court round a lotus tank'},
  courtNone:    {slot:'court',wealth:ALL,tris:0,name:'no court'},
  /* the shrine by the door */
  shrineAlmanac:{slot:'shrine',wealth:ALL,tris:40,name:'an almanac niche beside the door'},
  shrineWheel:  {slot:'shrine',wealth:MR,tris:60,name:'an 82-day count-wheel niche'},
  /* rain */
  spouts:       {slot:'gutter',wealth:ALL,tris:40,name:'terracotta spouts through the parapet'},
  gutterNone:   {slot:'gutter',wealth:ALL,tris:0,name:'no spouts'},
  /* the frame's own work, one feature a slot */
  shopArcade:   {slot:'feat',wealth:M,tris:220,frames:['shophouse'],name:'an arcaded shop front with its counter'},
  gallery:      {slot:'feat',wealth:PM,tris:200,frames:['chawl','gallery'],name:'timber galleries on brick brackets'},
  kilnClamp:    {slot:'feat',wealth:P,tris:180,frames:['kiln'],name:'a domed clamp kiln'},
  dryingHack:   {slot:'feat',wealth:P,tris:120,frames:['kiln'],name:'a drying hack of green ware or bricks'},
  netLoft:      {slot:'feat',wealth:PM,tris:150,frames:['strand'],name:'a net loft on the roof'},
  boatShed:     {slot:'feat',wealth:PM,tris:200,frames:['strand'],name:'a boat shed with its boat'},
  ghatSteps:    {slot:'feat',wealth:PM,tris:90,frames:['strand'],name:'ghat steps down to the water'},
  yardWall:     {slot:'feat',wealth:P,tris:80,frames:['yard','kiln'],name:'a walled yard with its gate'},
  byre:         {slot:'feat',wealth:PM,tris:160,frames:['handu'],name:'a byre for the oxen'},
  threshFloor:  {slot:'feat',wealth:PM,tris:40,frames:['handu'],name:'a threshing floor'},
  granary:      {slot:'feat',wealth:PM,tris:120,frames:['handu'],name:'a domed mud granary'},
  chhatri:      {slot:'feat',wealth:MR,tris:180,frames:['tower','villa','haveli'],name:'a chhatri: a domed pavilion on four posts'},
  lotusTank:    {slot:'feat',wealth:R,tris:160,frames:['villa'],name:'a lotus tank before the house'},
  gateway:      {slot:'feat',wealth:R,tris:200,frames:['haveli'],name:'a gateway arch through the front range'}
 };
 /* scrap and salvage are not parts at all: no part may carry them (the rule checks the record) */

 const WEALTH={
  poor:{frame:[['chawl',5],['yard',3],['kiln',1],['strand',1],['handu',1]],side:.6,back:.6},
  middle:{frame:[['shophouse',4],['tower',3],['gallery',3],['strand',1],['handu',1]],side:.6,back:.6},
  rich:{frame:[['haveli',3],['villa',2]],side:.8,back:.8}
 };
 const CAP={poor:60000,middle:90000,rich:150000};
 const FRAME_TRIS={poor:1400,middle:2200,rich:3200};

 /* ---------------------------------------------------------------- the frame */
 function pickWard(seed,o,kind){if(WARDS.indexOf(o.ward)>=0)return o.ward;
  if(kind==='strand')return'strand';if(kind==='handu')return'handu';if(kind==='kiln')return'kiln';
  return pickW(seed,'ward',[['lotus',3],['avenue',3],['kiln',1]]);}
 function frameKind(seed,wealth,kind0,o){
  if(o.frame&&FRAMES[o.frame]&&FRAMES[o.frame].indexOf(wealth)>=0)return o.frame;
  /* a ward pulls its own frame */
  if(o.ward==='strand'&&FRAMES.strand.indexOf(wealth)>=0)return'strand';
  if(o.ward==='handu'&&FRAMES.handu.indexOf(wealth)>=0)return'handu';
  if(o.ward==='kiln'&&wealth==='poor')return u(seed,'kilnward',2)<.6?'kiln':kind0==='kiln'?'yard':kind0;
  /* no ward asked: the outer frames only where their ward is */
  if(!o.ward&&(kind0==='strand'||kind0==='handu'))return wealth==='poor'?'chawl':'shophouse';
  return kind0;}
 function body(id,x,z,w,d,y,hs,program,doors,o){return Object.assign({id,x:r2(x),z:r2(z),w:r2(w),d:r2(d),y:r2(y),hs:hs.map(r2),program,doors:doors||[]},o||{});}
 function frameOf(seed,wealth,kind0,o){
  o=o||{};
  const kind=frameKind(seed,wealth,kind0,o),ward=pickWard(seed,o,kind),sh=STOREY[wealth],t=T[wealth];
  const F={kind,ward,bodies:[],party:false,households:1,storeys:1,plinth:wealth==='rich'?.9:wealth==='middle'?.5:.3,court:null,feats:[],t,grown:0};
  const pl=F.plinth;
  if(kind==='chawl'){
   const bays=irng(seed,'bays',3,6),bw=3.0,W=bays*bw,D=r2(rng(seed,'D',6.4,7.2)),st=o.storeys>=2&&o.storeys<=4?o.storeys|0:irng(seed,'st',2,4);
   F.party=true;F.storeys=st;F.bays=bays;F.bayW=bw;F.gallery=1.3;
   F.households=Math.max(3,Math.min(8,Math.round(bays*st*.6)));
   const per=Math.ceil(F.households/st),prog=[];for(let s=0;s<st;s++){const n=Math.min(per,F.households-s*per);prog.push(Array.from({length:Math.max(1,n)},()=>'jj_cottage'));}
   const doors=[];const nd=Math.min(bays,prog[0].length);for(let i=0;i<nd;i++){const x=-W/2+bw*(i+.5)*(bays/nd);doors.push({x:r2(x),face:'F'});}
   F.bodies.push(body('main',0,0,W,D,pl,Array(st).fill(sh),prog,doors));
   F.stairX=r2(W/2+1.1);
  }
  else if(kind==='yard'||kind==='kiln'){
   const W=r2(rng(seed,'W',4.4,5.6)),D=r2(rng(seed,'D',4.0,5.0)),yd=r2(rng(seed,'yd',3.6,4.6));
   F.court={x:0,z:r2(D/2+yd/2),w:r2(W+1.2),d:yd,walled:true};
   F.bodies.push(body('main',0,0,W,D,pl,[sh],[['jj_cottage']],[{x:0,face:'F'}]));
   if(kind==='kiln'){F.kilnX=r2(W/2+3.4);F.trade=KILN_TRADES.indexOf(o.trade)>=0?o.trade:pickW(seed,'ktrade',[['potter',3],['mason',2],['glassmaker',1]]);}
  }
  else if(kind==='strand'){
   const W=r2(rng(seed,'W',5.6,7.0)),D=r2(rng(seed,'D',5.4,6.4)),st=wealth==='middle'?2:irng(seed,'st',1,2);F.storeys=st;
   const prog=wealth==='middle'?[['jj_living','kitchen'],['bedroom','bedroom']]:st===2?[['jj_cottage','store'],['bedroom']]:[['jj_cottage','store']];
   F.bodies.push(body('main',0,0,W,D,pl,Array(st).fill(sh),prog,[{x:r2(-W/4),face:'F'}]));
   F.shedX=r2(-(W/2+2.6));F.trade='fishmonger';
  }
  else if(kind==='handu'){
   const W=r2(rng(seed,'W',6.0,8.0)),D=r2(rng(seed,'D',5.0,6.0)),st=wealth==='middle'?2:1;F.storeys=st;
   const prog=st===2?[['jj_living','kitchen'],['bedroom','bedroom']]:[['jj_cottage','kitchen']];
   F.bodies.push(body('main',0,0,W,D,pl,Array(st).fill(sh),prog,[{x:0,face:'F'}]));
   F.byre={x:r2(W/2+3.4),z:-.6,w:4.4,d:5.2};F.trade=o.trade||'miller';
  }
  else if(kind==='shophouse'){
   const bays=irng(seed,'bays',2,3),bw=3.2,W=bays*bw,D=r2(rng(seed,'D',8.4,10.0)),st=o.storeys>=2&&o.storeys<=4?o.storeys|0:irng(seed,'st',2,3);
   F.party=true;F.storeys=st;F.bays=bays;F.arcade=2.0;
   const prog=[['jj_shop','store']].concat(st>=2?[['jj_living','kitchen']]:[]).concat(st>=3?[['bedroom','bedroom']]:[]).concat(st>=4?[['bedroom','study']]:[]);
   F.bodies.push(body('main',0,0,W,D,pl,Array(st).fill(sh),prog,[{x:0,face:'F',shop:true}]));
   F.trade=TRADES.indexOf(o.trade)>=0?o.trade:pickW(seed,'trade',TRADES.map(t=>[t,1]));
  }
  else if(kind==='tower'){
   const W=r2(rng(seed,'W',5.4,6.6)),D=r2(rng(seed,'D',6.0,7.2)),st=o.storeys>=3&&o.storeys<=5?o.storeys|0:irng(seed,'st',3,5);
   F.party=u(seed,'party',3)<.5;F.storeys=st;
   const prog=[['jj_living']].concat([['kitchen'],['bedroom'],['bedroom'],['study']].slice(0,st-1));
   F.bodies.push(body('main',0,0,W,D,pl,Array(st).fill(sh),prog,[{x:0,face:'F'}]));
  }
  else if(kind==='gallery'){
   const W=r2(rng(seed,'W',10,12)),D=r2(rng(seed,'D',5.4,6.0)),cd=r2(rng(seed,'cd',5.0,6.4)),ww=3.6,side=u(seed,'side',4)<.5?-1:1;
   F.storeys=2;F.side=side;F.gallery=1.4;
   const zb=-cd/2;   /* the main range behind the court */
   F.bodies.push(body('main',0,zb,W,D,pl,[sh,sh],[['jj_living','kitchen'],['bedroom','bedroom','study']],[{x:0,face:'F'}]));
   F.bodies.push(body('wing',side*(W/2-ww/2),r2(zb+D/2+cd/2),ww,cd,pl,[sh],[['workshop']],[{z:0,face:side<0?'E':'W'}]));
   F.court={x:r2(-side*ww/2),z:r2(zb+D/2+cd/2),w:r2(W-ww),d:cd,walled:true,gate:true};
  }
  else if(kind==='haveli'){
   const C=r2(rng(seed,'C',7.0,9.0)),Dr=r2(rng(seed,'Dr',5.0,6.0)),Wt=r2(C+2*Dr);
   F.storeys=3;F.court={x:0,z:0,w:C,d:C,walled:false};
   F.bodies.push(body('back',0,r2(-C/2-Dr/2),Wt,Dr,pl,[sh,sh,sh],[['jj_living','kitchen'],['bedroom','bedroom'],['study','bedroom']],[{x:0,face:'F'}],{domeAt:0}));
   F.bodies.push(body('west',r2(-C/2-Dr/2),0,Dr,C,pl,[sh,sh],[['store'],['bedroom']],[{z:0,face:'E'}]));
   F.bodies.push(body('east',r2(C/2+Dr/2),0,Dr,C,pl,[sh,sh],[['kitchen'],['bedroom']],[{z:0,face:'W'}]));
   F.bodies.push(body('front',0,r2(C/2+Dr*.4),Wt,r2(Dr*.8),pl,[sh,sh],[['hall','store'],['study','bedroom']],[{x:0,face:'F'},{x:0,face:'B'}]));
  }
  else{ /* villa */
   const W=r2(rng(seed,'W',13,16)),D=r2(rng(seed,'D',8,10)),tk=r2(rng(seed,'tk',5.0,6.5));
   F.storeys=2;F.tank={x:0,z:r2(D/2+1.6+tk/2),w:r2(W*.6),d:tk};
   F.bodies.push(body('main',0,r2(-tk/2),W,D,pl,[sh,sh],[['jj_living','kitchen','hall'],['bedroom','bedroom','study']],[{x:0,face:'F'}],{domeAt:0}));
  }
  F.storeys=Math.max(...F.bodies.map(b=>b.hs.length));
  return{lot:lotOf(F),frame:F};
 }
 /* the reach of the bodies, the frame's work and a yard, centred on the lot */
 function extentOf(F){let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;const add=(x,z,w,d)=>{x0=Math.min(x0,x-w/2);x1=Math.max(x1,x+w/2);z0=Math.min(z0,z-d/2);z1=Math.max(z1,z+d/2);};
  for(const b of F.bodies)add(b.x,b.z,b.w,b.d);
  if(F.court)add(F.court.x,F.court.z,F.court.w,F.court.d);
  const m=F.bodies[0];
  if(F.kind==='chawl'){add(F.stairX,m.z,2.2,m.d);add(m.x,m.z+m.d/2+F.gallery/2,m.w,F.gallery);}
  if(F.kind==='shophouse')add(m.x,m.z+m.d/2+F.arcade/2,m.w,F.arcade);
  if(F.kind==='kiln')add(F.kilnX,0,3.6,6.0);
  if(F.kind==='strand'){add(F.shedX,0,4.2,m.d+1.0);add(0,m.z+m.d/2+2.4,m.w,2.4);}
  if(F.kind==='handu'){add(F.byre.x,F.byre.z,F.byre.w,F.byre.d);add(0,m.z+m.d/2+3.4,6.2,5.0);add(-(m.w/2+2.2),-m.d/2+1.2,2.6,2.6);}
  if(F.kind==='gallery')add(m.x,m.z+m.d/2+F.gallery/2,m.w,F.gallery);
  if(F.tank)add(F.tank.x,F.tank.z,F.tank.w+1.2,F.tank.d+1.2);
  /* the stoop or steps before every street door */
  for(const b of F.bodies)for(const d of b.doors)if(d.face==='F'&&b.id!=='back')add(b.x+(d.x||0),b.z+b.d/2+.8,1.6,1.6);
  return{x0,x1,z0,z1};}
 function lotOf(F){const e=extentOf(F),side=F.party?.2:1.4;return{w:r2(Math.max(e.x1,-e.x0)*2+2*side),d:r2(Math.max(e.z1,-e.z0)*2+2.4)};}

 /* ---------------------------------------------------------------- the style and the slots */
 function styleOf(seed,wealth,F,o){
  o=o||{};
  const S={};
  S.walls=WALLS.indexOf(o.walls)>=0?o.walls:pickW(seed,'walls',wealth==='poor'?[['plaster',3],['red',3],['clinker',2],['banded',1]]:
   wealth==='middle'?[['red',3],['banded',3],['yellow',2],['clinker',1]]:[['red',2],['banded',3],['yellow',2]]);
  S.trim=wealth==='rich'?'marble':S.walls==='plaster'?'brick':'plaster';
  S.fired=FIRED.indexOf(o.fired)>=0?o.fired:pickW(seed,'fired',[['rust',3],['crown',3],['ash',2],['veil',1]]);
  S.state=STATES.indexOf(o.state)>=0?o.state:pickW(seed,'state',[['new',1],['kept',4],['worn',wealth==='rich'?0:2]].filter(e=>e[1]>0));
  S.trade=F.trade||(TRADES.indexOf(o.trade)>=0?o.trade:null);
  return S;
 }
 const FACES=['F','B','E','W'];
 /* the faces of a body that carry windows: a party wall none, a face onto a neighbouring body none */
 function winFaces(F,b){const f=[];for(const k of FACES){
   if(F.party&&(k==='E'||k==='W'))continue;
   if(F.kind==='haveli'&&!(b.id==='back'&&k!=='B'||b.id==='front'&&(k==='F'||k==='B')||(b.id==='west'&&k==='E')||(b.id==='east'&&k==='W')))continue;
   if(F.kind==='gallery'&&b.id==='wing'&&k!==(F.side<0?'E':'W'))continue;
   if(F.kind==='gallery'&&b.id==='main'&&k!=='F'&&k!=='B')continue;
   f.push(k);}return f;}
 function legal(id,wealth,F){const p=PARTS[id];return !!p&&!p.forbidden&&p.wealth.indexOf(wealth)>=0&&(!p.frames||p.frames.indexOf(F.kind)>=0);}
 function pick(seed,key,wealth,F,menu,dflt){const L=menu.filter(e=>legal(e[0],wealth,F)&&e[1]>0);return L.length?pickW(seed,key,L):dflt;}
 function fill(seed,wealth,F,S){
  const slots={};
  slots.plinth=pick(seed,'plinth',wealth,F,[['plinthBrick',3],['plinthStone',wealth==='middle'?2:0],['plinthMarble',4]],'plinthBrick');
  const doorM=[['doorPlank',wealth==='poor'?1:1],['doorStudded',3],['doorCarved',4]];
  for(const b of F.bodies)b.doors.forEach((d,i)=>{slots['door.'+b.id+'.'+i]=pick(seed,'door.'+b.id+'.'+i,wealth,F,doorM,'doorPlank');});
  const winM=wealth==='poor'?[['winShutter',4],['winJali',2],['winGut',3]]:wealth==='middle'?[['winShutter',3],['winJali',3],['winGut',2]]:[['winJali',3],['winPane',3],['winShutter',1]];
  for(const b of F.bodies)for(const f of winFaces(F,b))for(let s=0;s<b.hs.length;s++){
   const k='win.'+b.id+'.'+f+'.'+s;
   /* a middle house's shop front is the one middle row that may be glazed */
   if(F.kind==='shophouse'&&f==='F'&&s===0){slots[k]=u(seed,k,7)<.5?'winPane':'winShutter';continue;}
   slots[k]=pickW(seed,k,winM);}
  for(const b of F.bodies){const k='roof.'+b.id;
   if(F.kind==='yard'||F.kind==='kiln')slots[k]=pick(seed,k,wealth,F,[['vaultBrick',3],['domeTerra',2]],'vaultBrick');
   else if(b.domeAt!=null)slots[k]=pick(seed,k,wealth,F,[['domeOnion',3],['domeTerra',1]],'domeTerra');
   else slots[k]=pick(seed,k,wealth,F,[['flatParapet',3],['flatCrenel',wealth==='poor'?0:2]],'flatParapet');}
  slots.oriel=wealth==='poor'||F.kind==='handu'||F.kind==='strand'?'orielNone':pick(seed,'oriel',wealth,F,[['jharokha',wealth==='rich'?4:1],['orielNone',wealth==='rich'?0:2]],'orielNone');
  slots.life=pick(seed,'life',wealth,F,[['lifeCharpoy',3],['lifePots',2],['lifePavilion',3],['lifeNone',1]],'lifeNone');
  slots.chimney=pick(seed,'chimney',wealth,F,[['stackSingle',2],['stackPair',3],['stackCluster',4],['stackNone',1]],'stackNone');
  slots.stair=F.kind==='chawl'?'stairOutside':'stairInside';
  slots.court=F.court?pick(seed,'court',wealth,F,[['courtPlain',2],['courtWell',2],['courtTank',wealth==='rich'?3:0]],'courtPlain'):'courtNone';
  slots.shrine=pick(seed,'shrine',wealth,F,[['shrineAlmanac',2],['shrineWheel',2]],'shrineAlmanac');
  slots.gutter=hasFlat(slots)?'spouts':'gutterNone';
  const feats={chawl:['gallery'],yard:['yardWall'],kiln:['yardWall','kilnClamp','dryingHack'],strand:['netLoft','boatShed','ghatSteps'],
   handu:['byre','threshFloor','granary'],shophouse:['shopArcade'],tower:['chhatri'],gallery:['gallery'],haveli:['gateway','chhatri'],villa:['lotusTank','chhatri']}[F.kind];
  feats.forEach((p,i)=>{if(legal(p,wealth,F))slots['feat.'+i]=p;});
  return slots;
 }
 function hasFlat(slots){return Object.keys(slots).some(k=>k.indexOf('roof.')===0&&PARTS[slots[k]]&&PARTS[slots[k]].flat);}
 function needOf(H){const e=extentOf(H.frame);return{w:r2(Math.max(e.x1,-e.x0)*2),d:r2(Math.max(e.z1,-e.z0)*2)};}
 function extraTris(H){const F=H.frame;let t=0;for(const b of F.bodies)t+=b.hs.length*(b.w+b.d)*30;if(F.court)t+=200;return Math.round(t);}

 /* ---------------------------------------------------------------- the door and window places (the planner and the item read these) */
 /* a door's point on its body's wall line, in the house frame */
 function doorAt(b,d){const hx=b.w/2,hz=b.d/2;
  if(d.face==='F')return[r3(b.x+(d.x||0)),r3(b.z+hz)];if(d.face==='B')return[r3(b.x+(d.x||0)),r3(b.z-hz)];
  if(d.face==='E')return[r3(b.x+hx),r3(b.z+(d.z||0))];return[r3(b.x-hx),r3(b.z+(d.z||0))];}
 function doorW(H,b,d){return r2(d.shop?1.4:H.wealth==='rich'?1.3:H.wealth==='middle'?1.05:.95);}
 function doorH(H){return r2(Math.max(DOOR_H_MIN,STOREY[H.wealth]-.9));}
 /* the windows of one face and storey: along-face offsets, kept off the doors and the corners */
 function windowsOf(H,b,face,s){const F=H.frame,L=face==='F'||face==='B'?b.w:b.d,step=F.kind==='chawl'?F.bayW:2.6,n=Math.max(1,Math.floor((L-1.2)/step));
  const xs=[];for(let i=0;i<n;i++)xs.push(r2(-L/2+L*(i+.5)/n));
  if(s===0)return xs.filter(x=>!b.doors.some(d=>d.face===face&&Math.abs((face==='F'||face==='B'?(d.x||0):(d.z||0))-x)<(doorW(H,b,d)/2+.75)));
  return xs;}

 /* ---------------------------------------------------------------- the interior item (kits/interiors set item, bodies) */
 const IXW={poor:.2,middle:.5,rich:.8};
 /* the house's stable key: the seed alone is not enough (a frame or storeys asked for give another plan from one seed) */
 function keyOf(H){const F=H.frame;return'jj_mod_'+H.wealth+'@'+H.seed+'.'+F.kind+'.'+F.bodies.map(b=>b.hs.length).join('');}
 function lvStack(hs){return hs.map((h,i)=>({h:r2(i<hs.length-1?h-SLAB:h)}));}
 function interior(H,E){
  const F=H.frame,t=T[H.wealth];
  const bodies=F.bodies.map(b=>({id:b.id,poly:rect(b.w,b.d,b.x,b.z),y:b.y,levels:lvStack(b.hs),wall:t,slab:SLAB,roof:'flat',
   doors:b.doors.map(d=>({at:doorAt(b,d),w:doorW(H,b,d)})),program:b.program.map(l=>l.slice())}));
  return{key:keyOf(H),set:'jimjam-mod',name:'Jimjam modular house, '+H.wealth+' ('+F.kind+')',culture:'jimjam',
   wealth:IXW[H.wealth],types:[F.households>1?'multi-family dwelling':'single-family dwelling'],lot:[H.lot.w,H.lot.d],bodies,rooms:[],
   units:F.households,residence:true,house:H.id};
 }

 /* ---------------------------------------------------------------- the rules */
 const RULES={
  'known part':H=>Object.keys(H.slots).filter(k=>!PARTS[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'part in its slot':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.slot!==k.split('.')[0];}).map(k=>k+' '+H.slots[k]),
  'wealth':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.wealth.indexOf(H.wealth)<0;}).map(k=>k+' '+H.slots[k]+' on '+H.wealth),
  'the frame\'s own parts':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.frames&&p.frames.indexOf(H.frame.kind)<0;}).map(k=>k+' '+H.slots[k]+' on '+H.frame.kind),
  'no black voids':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.forbidden;}).map(k=>k+' '+H.slots[k]),
  'every door and window has a slot':H=>{const bad=[],F=H.frame;
   for(const b of F.bodies){b.doors.forEach((d,i)=>{if(!H.slots['door.'+b.id+'.'+i])bad.push('door.'+b.id+'.'+i);});
    for(const f of winFaces(F,b))for(let s=0;s<b.hs.length;s++)if(windowsOf(H,b,f,s).length&&!H.slots['win.'+b.id+'.'+f+'.'+s])bad.push('win.'+b.id+'.'+f+'.'+s);}
   return bad;},
  'glass on the rich and the shop front only':H=>{if(H.wealth==='rich')return[];
   return Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];if(!p||!p.glass)return false;
    return !(H.wealth==='middle'&&H.frame.kind==='shophouse'&&k==='win.main.F.0');}).map(k=>k+' glass on '+H.wealth);},
  'marble is trim, never wall mass':H=>{const bad=[];if(H.style.walls==='marble')bad.push('marble walls');
   if(H.wealth!=='rich'){if(H.style.trim==='marble')bad.push('marble trim on '+H.wealth);
    for(const k in H.slots){const p=PARTS[H.slots[k]];if(p&&p.marble)bad.push(k+' '+H.slots[k]+' on '+H.wealth);}}
   return bad;},
  'no scrap and no salvage':H=>{const bad=[];if(H.style.scrap)bad.push('style.scrap');for(const k in H.slots)if(/scrap|salvage/i.test(H.slots[k]))bad.push(k+' '+H.slots[k]);return bad;},
  'party walls only on a row house':H=>H.frame.party&&PARTY_FRAMES.indexOf(H.frame.kind)<0?['party walls on '+H.frame.kind]:[],
  'spouts on every flat roof':H=>hasFlat(H.slots)&&H.slots.gutter!=='spouts'?['a flat roof with no spouts']:[],
  'a dome over a room, never a stair':H=>{const bad=[];for(const b of H.frame.bodies){const p=PARTS[H.slots['roof.'+b.id]];
   if(!p||!p.dome)continue;const top=b.program[b.program.length-1]||[];
   if(!top.length)bad.push(b.id+': a dome over no room');
   if(H.frame.kind==='chawl'||b.stair)bad.push(b.id+': a dome over the stair');}
   return bad;},
  'chawl households 3 to 8':H=>H.frame.kind==='chawl'&&!(H.frame.households>=3&&H.frame.households<=8)?['households '+H.frame.households]:[],
  'rooms hold the households':H=>{const n=H.frame.bodies.reduce((a,b)=>a+b.program.reduce((m,l)=>m+l.filter(k=>/cottage|living|bedroom/.test(k)).length,0),0);
   return n<H.frame.households?['rooms '+n+' < households '+H.frame.households]:[];},
  'a door a body passes':H=>{const bad=[];if(doorH(H)<DOOR_H_MIN)bad.push('door height '+doorH(H));
   for(const b of H.frame.bodies)for(const d of b.doors)if(doorW(H,b,d)<DOOR_W_MIN)bad.push(b.id+' door width '+doorW(H,b,d));return bad;},
  'the fired reading is colour only':H=>FIRED.indexOf(H.style.fired)<0?['fired '+H.style.fired]:[],
  'worn only, never abandoned':H=>STATES.indexOf(H.style.state)<0?['state '+H.style.state]:[],
  'on its lot':H=>{const n=H.need,bad=[];if(n.w>H.lot.w+1e-6)bad.push('width '+n.w+' > lot '+H.lot.w);if(n.d>H.lot.d+1e-6)bad.push('depth '+n.d+' > lot '+H.lot.d);return bad;},
  'under its cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > '+CAP[H.wealth]]:[]
 };

 function signature(H){const F=H.frame,S=H.style,ks=Object.keys(H.slots).sort();
  return[H.wealth,F.kind,F.ward,F.storeys,F.bodies.map(b=>b.id+':'+b.hs.length).join('+'),S.walls,S.fired,S.state].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',');}

 const E=KMH.create({name:'JJMOD',idPrefix:'jjmod-',kitId:'jimjam',defaultWealth:'middle',parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,signature});

 /* growth by edit (the owner's default, 2026-12-14): a row house or a tower takes a storey (the stair carries on), a yard house a
    room over its cell (one storey up, reached by the planner's stair); the new rows' windows get their parts, the item its key */
 function grow(H){const F=H.frame;if(GROWS.indexOf(F.kind)<0)return H;
  const max={chawl:4,shophouse:4,tower:5,yard:2}[F.kind],b=F.bodies[0];if(b.hs.length>=max)return H;
  const N=JSON.parse(JSON.stringify(H)),NF=N.frame,nb=NF.bodies[0],sh=nb.hs[nb.hs.length-1];
  nb.hs.push(sh);NF.storeys=nb.hs.length;NF.grown=(NF.grown|0)+1;
  if(NF.kind==='chawl'){nb.program.push(['jj_cottage','jj_cottage']);NF.households=Math.min(8,NF.households+2);}
  else if(NF.kind==='yard')nb.program.push(['bedroom']);
  else nb.program.push(['bedroom','study'].slice(0,NF.kind==='tower'?1:2));
  for(const f of winFaces(NF,nb)){const k='win.'+nb.id+'.'+f+'.'+(nb.hs.length-1),k0='win.'+nb.id+'.'+f+'.'+(nb.hs.length-2);if(!N.slots[k])N.slots[k]=N.slots[k0]==='winPane'&&N.wealth!=='rich'?'winShutter':(N.slots[k0]||'winShutter');}
  if(NF.kind==='yard'&&N.slots['roof.main']==='vaultBrick')N.slots['roof.main']='flatParapet';   /* the vault becomes the floor of the new room */
  N.slots.gutter=hasFlat(N.slots)?'spouts':'gutterNone';
  N.lot=lotOf(NF);N.need=needOf(N);N.tris=E.trisOf(N);N.interior=interior(N,E);return N;}
 return Object.assign(E,{interior,keyOf,grow,doorAt,doorW,doorH,windowsOf,winFaces,hasFlat,extentOf,
  WARDS,STATES,FIRED,WALLS,TRADES,KILN_TRADES,FRAMES,PARTY_FRAMES,GROWS,T,SLAB,STOREY,DOOR_H_MIN,DOOR_W_MIN});
})();
if(typeof module!=='undefined'&&module.exports)module.exports=JJMOD;
