/* ================================================================= TIN-SKULLS: the shanties, the record (PLAN.md, step T1)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM.
   The Tin-Skulls (BF-07) build what they live in from what the Catch keeps and what they take: the Launch wreck's hull panels
   and skin, Stalker plates, yardang silt block (the SE basin's loess where there is no silt), tamarisk and poplar poles, hide,
   felt and reed mat, all of it smeared with machine-wax. A shanty is one to three rectangular cells in a row along x (each a
   room with its own door to the street, front +z), one of five frames:
     lean       a lean-to of panels against a backing (a wreck plate, a yardang face or a silt bank), a mono-pitch roof
     panel      a box shack on poles, a flat roof
     dugout     low block walls under a vault of curved hull skin (mud over pole ribs in the basin), the berm banked round it
     ribtent    hide and felt over bent ribs, a vault to the ground
     wingshade  an open bay under a slab of the wreck on posts, closed by hide screens (the wreck only)
   Sites: 'wreck' (the HQ: hull everywhere), 'rim' (the Catch rim's sub-camps: hull where the band carried it), 'basin' (the SE
   basin's sub-camp, where Ancient salvage is scarce: plates only on helmets and totems, no hull in a wall or a roof).
   Ranks: 'unit', 'senior', 'prime' (poor / middle / rich for the shared hooks). State: 'standing' or 'shattered' (a cleared
   camp: roofs off, walls half down; core/ruins watches it on the page, no rooms planned).
   Every standing shanty carries a stencilled serial, the band's mark; every doorway has a leaf and every vent a cover (the
   owner, 2026-12-10: no black voids); glass is an Ancient pane, a prime's only, and only at the wreck.
     TSMOD.house({rank, seed, site, state, frame, id}) -> H; TSMOD.validate(H); TSMOD.edit(H, d); TSMOD.signature(H)
   Test: node kits/tin-skulls/tests/test-tsmod.js. */
const TSMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3}=KMH;

 const RANKS=['unit','senior','prime'];
 const TO_RANK={poor:'unit',middle:'senior',rich:'prime',unit:'unit',senior:'senior',prime:'prime'};
 const TO_WEALTH={unit:'poor',senior:'middle',prime:'rich'};
 const SITES=['wreck','rim','basin'];
 const STATES=['standing','shattered'];
 const FRAMES=['lean','panel','dugout','ribtent','wingshade'];
 const SITE_FRAMES={wreck:['lean','panel','dugout','ribtent','wingshade'],rim:['lean','panel','dugout','ribtent'],basin:['panel','dugout','ribtent']};
 const VAULTS={dugout:1,ribtent:1};
 const GRID=.6,SPAN_MAX=3.6,DEPTH_MAX=4.2,DOOR_H_MIN=1.8,DOOR_W_MIN=.8,WALL_T=.25,HEAD=.3;

 const ALL=['unit','senior','prime'],SP=['senior','prime'],PR=['prime'];
 const HULL_SITES=['wreck','rim'];
 const PARTS={
  /* doorways: every one a leaf */
  hideFlap:    {slot:'door',wealth:ALL,tris:40,leaf:'hide',name:'hide flap on a rail'},
  plankDoor:   {slot:'door',wealth:ALL,tris:60,leaf:'plank',name:'tamarisk plank leaf on rope hinges'},
  plateDoor:   {slot:'door',wealth:SP,tris:90,leaf:'plate',plates:true,sites:HULL_SITES,name:'Stalker plates riveted on a pole frame'},
  hatchDoor:   {slot:'door',wealth:SP,tris:120,leaf:'hatch',hull:true,sites:HULL_SITES,name:'an Ancient hatch cut from the wreck, on its own hinges'},
  openDoor:    {slot:'door',wealth:[],tris:0,leaf:null,forbidden:'black void',name:'an open hole (refused: no black voids)'},
  /* vents: every one covered */
  hideScreen:  {slot:'vent',wealth:ALL,tris:24,cover:'hide',name:'hide screen with a slit'},
  plateShutter:{slot:'vent',wealth:ALL,tris:40,cover:'plate',name:'a plate shutter on a pin'},
  glazedPane:  {slot:'vent',wealth:PR,tris:60,cover:'glass',glass:true,sites:['wreck'],hull:true,name:'an Ancient pane in its own frame, cut from the wreck'},
  openVent:    {slot:'vent',wealth:[],tris:0,cover:null,forbidden:'black void',name:'an open hole (refused)'},
  /* the walls (every face of a shanty in one stuff) */
  hullWall:    {slot:'wall',wealth:ALL,tris:120,hull:true,sites:HULL_SITES,frames:['lean','panel','dugout'],stuff:'hull',name:'hull panels from the wreck'},
  siltWall:    {slot:'wall',wealth:ALL,tris:140,frames:['lean','panel','dugout'],stuff:'silt',name:'yardang silt block (loess in the basin)'},
  hideWall:    {slot:'wall',wealth:ALL,tris:80,frames:['ribtent','wingshade','panel'],stuff:'hide',name:'hide and felt on poles'},
  /* the roofs, by frame */
  monoHull:    {slot:'roof',wealth:ALL,tris:60,hull:true,sites:HULL_SITES,frames:['lean'],name:'a hull panel lean-to roof'},
  monoHide:    {slot:'roof',wealth:ALL,tris:60,frames:['lean'],name:'hide over poles, pitched off the backing'},
  flatHull:    {slot:'roof',wealth:ALL,tris:50,hull:true,sites:HULL_SITES,frames:['panel'],name:'a flat roof of hull panels, weighted with stones'},
  flatMat:     {slot:'roof',wealth:ALL,tris:70,frames:['panel'],name:'reed mat and mud on poles'},
  vaultSkin:   {slot:'roof',wealth:ALL,tris:220,hull:true,sites:HULL_SITES,frames:['dugout'],name:'a vault of curved hull skin'},
  vaultMud:    {slot:'roof',wealth:ALL,tris:200,frames:['dugout'],name:'a vault of mud over pole ribs'},
  vaultHide:   {slot:'roof',wealth:ALL,tris:220,frames:['ribtent'],name:'hide and felt over bent ribs'},
  wreckSlab:   {slot:'roof',wealth:ALL,tris:80,hull:true,sites:['wreck'],frames:['wingshade'],name:'a slab of the wreck on posts'},
  /* what a lean-to leans on */
  backPlate:   {slot:'backing',wealth:ALL,tris:40,hull:true,sites:HULL_SITES,frames:['lean'],name:'a wreck plate stood in the sand'},
  backRock:    {slot:'backing',wealth:ALL,tris:60,frames:['lean'],name:'a yardang face'},
  backBank:    {slot:'backing',wealth:ALL,tris:50,frames:['lean'],name:'a silt bank'},
  backNone:    {slot:'backing',wealth:ALL,tris:0,name:'nothing (a frame that stands alone)'},
  /* the plates: the Stalker-mimic's dress on a house */
  plateNone:   {slot:'plating',wealth:['unit'],tris:0,name:'no plates (a unit wears his own)'},
  plateHelms:  {slot:'plating',wealth:ALL,tris:120,name:'a row of plated helmets on pegs by the door'},
  plateTotem:  {slot:'plating',wealth:ALL,tris:160,name:'a totem of Stalker scrap at the door'},
  plateFront:  {slot:'plating',wealth:PR,tris:260,plates:true,front:true,sites:HULL_SITES,name:'Stalker plates riveted over the whole front'},
  /* the mark: a serial number stencilled by the door */
  serialStencil:{slot:'serial',wealth:ALL,tris:20,mark:true,name:'a stencilled serial number'},
  serialNone:  {slot:'serial',wealth:ALL,tris:0,name:'no serial (a ruin only)'},
  /* the floor */
  floorSand:   {slot:'floor',wealth:ALL,tris:0,name:'swept sand'},
  floorMat:    {slot:'floor',wealth:ALL,tris:20,name:'reed mats'},
  floorDeck:   {slot:'floor',wealth:SP,tris:30,hull:true,sites:HULL_SITES,name:'deck plate from the wreck'},
  /* the yard */
  yardNone:    {slot:'yard',wealth:ALL,tris:0,name:'swept sand'},
  waxPot:      {slot:'yard',wealth:ALL,tris:90,name:'a machine-wax pot on its hearth'},
  waterSkins:  {slot:'yard',wealth:ALL,tris:80,name:'water skins on a tripod'},
  beastHitch:  {slot:'yard',wealth:ALL,tris:70,name:'a hitching rail'},
  plateRack:   {slot:'yard',wealth:SP,tris:150,name:'a rack of Stalker plates and a riveting block'}
 };

 const MENU={
  unit:{
   frame:[['panel',1]],   /* the engine's pick; frameOf re-picks from the site's list */
   sframe:{wreck:[['lean',4],['panel',2],['dugout',3],['ribtent',3],['wingshade',2]],rim:[['lean',3],['panel',2],['dugout',3],['ribtent',4]],basin:[['ribtent',5],['dugout',3],['panel',2]]},
   cells:[[1,1]],door:[['hideFlap',5],['plankDoor',2]],vent:[['hideScreen',5],['plateShutter',1]],
   plating:[['plateNone',4],['plateHelms',2],['plateTotem',1]],yard:[['waxPot',3],['waterSkins',2],['beastHitch',2],['yardNone',2]],
   floor:[['floorSand',4],['floorMat',2]],state:[['standing',1]]
  },
  senior:{
   frame:[['panel',1]],
   sframe:{wreck:[['lean',3],['panel',4],['dugout',3],['wingshade',2]],rim:[['lean',3],['panel',4],['dugout',3]],basin:[['dugout',4],['panel',3],['ribtent',2]]},
   cells:[[1,3],[2,2]],door:[['hatchDoor',3],['plateDoor',3],['plankDoor',2]],vent:[['plateShutter',4],['hideScreen',2]],
   plating:[['plateHelms',3],['plateTotem',2]],yard:[['plateRack',2],['waxPot',2],['waterSkins',2],['beastHitch',1]],
   floor:[['floorMat',3],['floorDeck',2]],state:[['standing',1]]
  },
  prime:{
   frame:[['panel',1]],
   sframe:{wreck:[['panel',4],['dugout',2]],rim:[['panel',4],['dugout',2]],basin:[['dugout',3],['panel',3]]},
   cells:[[2,2],[3,2]],door:[['hatchDoor',3],['plateDoor',2],['plankDoor',1]],vent:[['plateShutter',3]],
   plating:[['plateFront',1]],yard:[['plateRack',3],['waxPot',1]],
   floor:[['floorDeck',3],['floorMat',1]],state:[['standing',1]]
  }
 };
 const CAP={unit:20000,senior:32000,prime:48000};
 const FRAME_TRIS={unit:500,senior:800,prime:1200};
 const snap=v=>r2(Math.round(v/GRID)*GRID);

 /* ---------------------------------------------------------------- the frame */
 function frameOf(seed,rank,kind0,o){
  o=o||{};
  const site=SITES.indexOf(o.site)>=0?o.site:SITES[irng(seed,'site',0,2)];
  const M=MENU[rank];
  const kind=o.frame&&SITE_FRAMES[site].indexOf(o.frame)>=0?o.frame:pickW(seed,'sframe',M.sframe[site]);
  const state=STATES.indexOf(o.state)>=0?o.state:'standing';
  let n=pickW(seed,'cells',M.cells);
  if(kind==='wingshade'||kind==='ribtent')n=Math.min(n,2);
  const vault=!!VAULTS[kind];
  const cells=[];let L=0;
  for(let i=0;i<n;i++){const w=snap(rng(seed,'cw'+i,vault?2.4:2.4,SPAN_MAX));cells.push({id:'c'+i,w});L+=w;}
  const D=snap(Math.min(rank==='prime'?DEPTH_MAX:SPAN_MAX,rng(seed,'D',3.0,rank==='prime'?DEPTH_MAX:SPAN_MAX)));
  let x=-L/2;for(const c of cells){c.x0=r3(x);c.x1=r3(x+c.w);c.cx=r3(x+c.w/2);x+=c.w;}
  const F={kind,site,state,cells,L:r2(L),D,storeys:1};
  F.doorH=r2(Math.max(DOOR_H_MIN,rng(seed,'doorH',1.82,1.95)));
  F.doorW=r2(Math.max(DOOR_W_MIN,rng(seed,'doorW',.82,.95)));
  if(kind==='lean'){F.frontH=r2(rng(seed,'fh',2.15,2.35));F.backH=r2(F.frontH+rng(seed,'pitch',.55,.85));F.wallH=F.frontH;}
  else if(kind==='panel'){F.wallH=r2(rng(seed,'wh',2.25,2.55));}
  else if(kind==='wingshade'){F.wallH=r2(rng(seed,'wh',2.3,2.6));F.slabY=r2(F.wallH+rng(seed,'slab',.35,.7));}
  else if(kind==='dugout'){F.wallH=r2(rng(seed,'wh',.9,1.2));F.vaultB=r2(rng(seed,'vb',1.3,1.6));F.berm=r2(rng(seed,'berm',.6,.9));}
  else{F.wallH=0;F.vaultB=r2(rng(seed,'vb',2.35,2.6));}
  /* the clear height a room has: under a vault, the height halfway from the ridge to the wall (the planner keeps tall pieces there) */
  F.clearH=vault?r2(F.wallH+F.vaultB*Math.sqrt(.75)):kind==='lean'?F.frontH:F.wallH;
  F.apex=vault?r2(F.wallH+F.vaultB):kind==='lean'?F.backH:kind==='wingshade'?F.slabY:F.wallH;
  const back=kind==='lean'?1.2:.6;
  return{lot:{w:r2(L+3.6),d:r2(D+back+3.6)},frame:F};
 }

 /* ---------------------------------------------------------------- style and slots */
 function legalFor(id,F,rank){
  const P=PARTS[id];if(!P||P.forbidden)return false;
  if(P.wealth.indexOf(rank)<0)return false;
  if(P.sites&&P.sites.indexOf(F.site)<0)return false;
  if(P.frames&&P.frames.indexOf(F.kind)<0)return false;
  return true;
 }
 function pickLegal(seed,name,list,F,rank,fallback){
  const L=list.filter(e=>legalFor(e[0],F,rank));return L.length?pickW(seed,name,L):fallback;
 }
 function styleOf(seed,rank,F,o){
  const M=MENU[rank],hull=HULL_SITES.indexOf(F.site)>=0;
  const S={site:F.site,state:F.state};
  S.door=pickLegal(seed,'door',M.door,F,rank,'hideFlap');
  S.vent=pickLegal(seed,'vent',M.vent,F,rank,'hideScreen');
  if(rank==='prime'&&F.site==='wreck'&&u(seed,'glass',1)<.5)S.vent='glazedPane';
  S.wall=F.kind==='ribtent'||F.kind==='wingshade'?'hideWall':
   pickLegal(seed,'wall',hull?(F.site==='wreck'?[['hullWall',5],['siltWall',2]]:[['hullWall',2],['siltWall',4]]):[['siltWall',1]],F,rank,'siltWall');
  const roofs={lean:hull?[['monoHull',3],['monoHide',2]]:[['monoHide',1]],panel:hull?[['flatHull',3],['flatMat',2]]:[['flatMat',1]],
   dugout:hull?[['vaultSkin',3],['vaultMud',1]]:[['vaultMud',1]],ribtent:[['vaultHide',1]],wingshade:[['wreckSlab',1]]};
  S.roof=pickLegal(seed,'roof',roofs[F.kind],F,rank,null);
  S.backing=F.kind==='lean'?pickLegal(seed,'backing',hull?[['backPlate',4],['backRock',2],['backBank',1]]:[['backRock',2],['backBank',2]],F,rank,'backBank'):'backNone';
  S.plating=F.site==='basin'&&rank==='prime'?'plateTotem':pickLegal(seed,'plating',M.plating,F,rank,'plateHelms');
  S.floor=pickLegal(seed,'floor',M.floor,F,rank,'floorSand');
  S.yard=pickLegal(seed,'yard',M.yard,F,rank,'yardNone');
  S.waxed=u(seed,'waxed',1)<(rank==='unit'?.4:.75);
  S.serial=String(1000+irng(seed,'serial',0,8999)).slice(0,4)+'-'+'ABCDEFGHJKLMNPRSTUVWXZ'[irng(seed,'serialL',0,21)];
  S.chirality=u(seed,'chir',2)<.5?-1:1;
  return S;
 }
 function fill(seed,rank,F,S){
  const slots={};
  for(const c of F.cells){slots['door.'+c.id]=S.door;slots['vent.'+c.id]=S.vent;}
  slots.wall=S.wall;slots.roof=S.roof;slots.backing=S.backing;slots.plating=S.plating;
  slots.serial=F.state==='shattered'?'serialNone':'serialStencil';
  slots.floor=S.floor;slots.yard=S.yard;
  return slots;
 }
 function needOf(H){return{front:1.6};}
 function extraTris(H){return H.frame.cells.length*(VAULTS[H.frame.kind]?500:300);}

 /* ---------------------------------------------------------------- the interior: a room a cell, its door on the front */
 function roomKinds(H){
  const F=H.frame,work=H.slots.yard==='plateRack';
  return F.cells.map((c,i)=>i===0?'cottage':i===1?(work?'workshop':'bedroom'):'store');
 }
 function interior(H){
  const F=H.frame,rank=H.wealth,sh=F.state==='shattered';
  const wNum=rank==='unit'?.22:rank==='senior'?.45:.7,kinds=roomKinds(H),rooms=[];
  const z0=-F.D/2+WALL_T,z1=F.D/2-WALL_T,h=r3(Math.max(2.0,Math.min(3.0,F.clearH)));
  F.cells.forEach((c,i)=>{const x0=r3(c.x0+WALL_T),x1=r3(c.x1-WALL_T);
   rooms.push({id:c.id,kind:kinds[i],poly:[[x0,r3(z0)],[x1,r3(z0)],[x1,r3(z1)],[x0,r3(z1)]],y:0,h,level:0,
    doors:[{at:[c.cx,r3(z1)],w:r3(Math.min(F.doorW,c.w-2*WALL_T-.3)),swing:'none',to:'street'}]});});
  return{
   key:'ts-mod-'+F.kind+'@'+rank+'.'+F.site+'.'+F.state+'.'+H.seed,
   name:'Tin-Skull '+F.kind+' ('+rank+', '+F.site+(sh?', shattered':'')+')',
   set:'tinskull',culture:'tinskull',wealth:wNum,
   types:sh?['ruin']:['dwelling-single'],residence:!sh,house:true,units:1,
   lot:[H.lot.w,H.lot.d],bodies:[],rooms,
   skip:sh?'shattered: a ruin, no rooms planned':undefined
  };
 }

 /* ---------------------------------------------------------------- the rules */
 const RULES={
  'rank-menu':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];
   if(!P)o.push(k+': unknown '+H.slots[k]);else if(P.forbidden)o.push(k+': '+H.slots[k]+' refused ('+P.forbidden+')');
   else if(P.wealth.indexOf(H.wealth)<0)o.push(k+': '+H.slots[k]+' not for a '+H.wealth);}return o;},
  'no-black-voids':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];if(!P)continue;
   if(k.indexOf('door.')===0&&!P.leaf)o.push(k+' has no leaf');if(k.indexOf('vent.')===0&&!P.cover)o.push(k+' is uncovered');}return o;},
  'glass-is-rare':H=>Object.keys(H.slots).filter(k=>{const P=PARTS[H.slots[k]];return P&&P.glass&&(H.wealth!=='prime'||H.frame.site!=='wreck');}).map(k=>k+' is glazed off a prime\'s house at the wreck'),
  'frame-by-site':H=>{const F=H.frame,o=[];if(SITE_FRAMES[F.site].indexOf(F.kind)<0)o.push(F.kind+' is not built at the '+F.site);
   for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.frames&&P.frames.indexOf(F.kind)<0)o.push(k+': '+H.slots[k]+' does not fit a '+F.kind);}
   if(!H.slots.roof)o.push('no roof');if(F.kind==='lean'&&H.slots.backing==='backNone')o.push('a lean-to leans on nothing');return o;},
  'salvage-by-site':H=>{const F=H.frame,o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];if(!P)continue;
   if(P.sites&&P.sites.indexOf(F.site)<0)o.push(k+': '+H.slots[k]+' is not to be had at the '+F.site+(F.site==='basin'?' (Ancient salvage is scarce in the SE basin)':''));}return o;},
  'the-serial-mark':H=>H.frame.state==='shattered'||PARTS[H.slots.serial]&&PARTS[H.slots.serial].mark?[]:['a standing shanty carries no serial'],
  'prime-front':H=>{if(H.wealth!=='prime'||H.frame.state==='shattered')return[];const o=[],d=Object.keys(H.slots).filter(k=>k.indexOf('door.')===0);
   if(H.frame.site!=='basin'&&H.slots.plating!=='plateFront')o.push('a prime\'s front is plated');
   if(H.frame.site==='basin'&&H.slots.plating!=='plateTotem')o.push('a prime in the basin keeps a totem');
   for(const k of d)if(['hatchDoor','plateDoor','plankDoor'].indexOf(H.slots[k])<0)o.push(k+': a prime does not live behind a hide flap');return o;},
  'cell-span':H=>{const F=H.frame,o=[];for(const c of F.cells)if(c.w>SPAN_MAX+1e-3)o.push(c.id+' spans '+c.w+' m');if(F.D>DEPTH_MAX+1e-3)o.push('depth '+F.D+' m');return o;},
  'doors-a-body-passes':H=>{const F=H.frame,o=[];if(F.doorH<DOOR_H_MIN-1e-3||F.doorW<DOOR_W_MIN-1e-3)o.push('door '+F.doorW+' x '+F.doorH+' under '+DOOR_W_MIN+' x '+DOOR_H_MIN);
   if(VAULTS[F.kind]){const w=Math.min(...F.cells.map(c=>c.w)),a=w/2,x=F.doorW/2,y=F.wallH+F.vaultB*Math.sqrt(Math.max(0,1-(x*x)/(a*a)));
    if(y<F.doorH+.1-1e-3)o.push('the vault is '+r2(y)+' m at the door jamb, under the door '+F.doorH+' m');}
   if(F.kind==='lean'&&F.frontH<F.doorH+.2-1e-3)o.push('the lean-to front is too low for its door');return o;},
  'headroom':H=>{const F=H.frame;return F.state==='shattered'||F.clearH>=2.0-1e-3?[]:['clear height '+F.clearH+' m under 2.0'];},
  'rooms-hold-a-household':H=>{const I=H.interior;if(!I||!I.residence)return[];return I.rooms.some(r=>r.kind==='cottage')?[]:['no cottage room'];},
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const BASE=KMH.create({
  name:'TSMOD',kitId:'tin-skulls',idPrefix:'tsmod-',defaultWealth:'senior',
  parts:PARTS,wealth:MENU,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior:null,rules:RULES,
  signature:H=>{const F=H.frame,S=H.style;const sk=Object.keys(H.slots).sort().map(k=>k+':'+H.slots[k]).join(',');
   return[H.wealth,F.site,F.kind,F.state,F.cells.map(c=>c.w).join('+'),F.D,S.waxed?1:0,S.serial,sk].join('|');}
 });
 function enrich(H){H.rank=H.wealth;H.wealthTag=TO_WEALTH[H.wealth];H.site=H.frame.site;H.state=H.frame.state;
  H.kinds=roomKinds(H);H.interior=interior(H);return H;}
 const house0=BASE.house,edit0=BASE.edit;
 BASE.house=function(o){o=o||{};const rk=TO_RANK[o.rank||o.wealth||'senior']||'senior';
  return enrich(house0.call(BASE,Object.assign({},o,{wealth:rk})));};
 BASE.edit=function(H,d){return enrich(edit0.call(BASE,H,d));};
 Object.assign(BASE,{RANKS,SITES,STATES,FRAMES,SITE_FRAMES,VAULTS,GRID,SPAN_MAX,DEPTH_MAX,DOOR_H_MIN,DOOR_W_MIN,WALL_T,TO_WEALTH,TO_RANK});
 return BASE;
})();
if(typeof module!=='undefined')module.exports=TSMOD;
