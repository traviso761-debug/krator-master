/* ================================================================= SALT-THIRSTERS: the band's shacks, the record (PLAN.md, step S1)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM.
   The Salt-Thirsters (BF-05, the Dust-Cloaks; boss Dry-Tongue): ruined caravaneers and Solta salt-pan debtors who rob for
   water, grain and salt before silver. They build nothing of a people's own: what a broken caravan and a fallen Ancient
   culvert leave them. Five frames:
     bay        a room partitioned inside one of the culvert's barrels (sack, mud or slab walls front and sides; the barrel's
                own concrete behind and over it); the HQ's dry-season quarters
     leanto     one cell against a wall (the culvert's, the embankment's): a high back wall, a mono-pitch roof on poles
     cartshack  one or two cells under a wrecked cart bed or wagon box laid on mud and sack walls
     tentshack  a patched caravan tent pitched over a low rubble or sack wall
     sackhut    one or two cells of salt-mud (kershef) and salt-sack walls under a frond roof: Solta's debtors only
   Standing: 'raider', 'sworn' (lieutenants and their households), 'court' (Dry-Tongue's own); mapped to poor / middle / rich
   for the shared hooks. Site: 'culvert' (the HQ), 'highway' (a road sub-camp), 'solta' (the debtors' sub-camp). Wear:
   'sound', 'patched', 'failing' (a shattered HQ or a struck sub-camp: core/ruins watches it on the page).
   Owner's rulings: no black voids (every doorway a leaf: hide, canvas, cart planks or a plank door in a slab wall; every
   window a flap, shutter or grille over solid wall); Dry-Tongue's mark is a cracked waterskin (2026-12-14); kershef at Solta
   and the culvert, never on the highway camp; scrap sheet is scarce.
     STHMOD.house({standing, seed, site, frame, wear, id}) -> H; STHMOD.validate(H); STHMOD.edit(H, d); STHMOD.signature(H)
   Test: node kits/salt-thirsters/tests/test-sth.js. */
const STHMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3}=KMH;

 const STANDINGS=['raider','sworn','court'];
 const TO_STANDING={poor:'raider',middle:'sworn',rich:'court',raider:'raider',sworn:'sworn',court:'court'};
 const TO_WEALTH={raider:'poor',sworn:'middle',court:'rich'};
 const SITES=['culvert','highway','solta'];
 const WEARS=['sound','patched','failing'];
 const FRAMES=['bay','leanto','cartshack','tentshack','sackhut'];
 /* the frames each site builds (PLAN.md section 6) */
 const SITE_FRAMES={culvert:['bay','leanto','cartshack','tentshack'],highway:['leanto','cartshack','tentshack'],solta:['sackhut','leanto']};
 /* the culvert's barrel, as the HQ's shell draws it (STHFIX, 88q): the bay is cut to fit it */
 const BARREL={w:5,h:4,wall:.6};
 const PASSAGE=1.5;          /* a bay leaves this much of the barrel's width clear for the passage */
 const DOOR_H_MIN=1.85,DOOR_W_MIN=.85,WALL_T=.3;

 const ALL=['raider','sworn','court'],SC=['sworn','court'],C=['court'];
 const PARTS={
  /* wall bodies (one a house) */
  sackWall:   {slot:'wall',wealth:ALL,tris:120,mk:'sack',name:'filled grain and salt sacks, stacked and mudded'},
  mudWall:    {slot:'wall',wealth:ALL,tris:80,mk:'mud',name:'silt mudbrick, mud-plastered'},
  slabWall:   {slot:'wall',wealth:ALL,tris:90,mk:'slab',name:'fallen culvert slabs set on edge'},
  rubbleWall: {slot:'wall',wealth:ALL,tris:110,mk:'rubble',name:'dry rubble and concrete lumps'},
  kershefWall:{slot:'wall',wealth:ALL,tris:90,mk:'kershef',sites:['solta','culvert'],name:'salt-mud (kershef) blocks'},
  canvasWall: {slot:'wall',wealth:ALL,tris:60,mk:'canvas',frames:['tentshack'],name:'caravan canvas on a low sack course'},
  /* doors: every one a leaf (no black voids) */
  hideDoor:   {slot:'door',wealth:ALL,tris:40,leaf:'hide',name:'a camel hide hung on a pole'},
  canvasDoor: {slot:'door',wealth:ALL,tris:40,leaf:'canvas',name:'a caravan canvas flap'},
  cartDoor:   {slot:'door',wealth:ALL,tris:70,leaf:'cart',name:'a leaf of cart planks on rope hinges'},
  slabDoor:   {slot:'door',wealth:SC,tris:90,leaf:'plank',name:'a plank door set in a slab frame'},
  grilleDoor: {slot:'door',wealth:C,tris:120,leaf:'grille',name:'a culvert trash-rack grille with a hide behind it'},
  openDoor:   {slot:'door',wealth:[],tris:0,leaf:null,forbidden:'black void',name:'an open hole (refused: no black voids)'},
  /* windows: every one covered */
  flapVent:   {slot:'win',wealth:ALL,tris:24,cover:'flap',name:'a sack flap over a vent'},
  shutterVent:{slot:'win',wealth:ALL,tris:40,cover:'shutter',name:'a cart-plank shutter'},
  grilleVent: {slot:'win',wealth:SC,tris:60,cover:'grille',name:'a scrap of Ancient grating, sacking behind'},
  noVent:     {slot:'win',wealth:ALL,tris:0,cover:'none',name:'no window (solid wall)'},
  openVent:   {slot:'win',wealth:[],tris:0,cover:null,forbidden:'black void',name:'a bare hole (refused)'},
  /* roofs (one a house, by frame) */
  shellRoof:  {slot:'roof',wealth:ALL,tris:0,frames:['bay'],name:'the barrel\'s own concrete'},
  frondRoof:  {slot:'roof',wealth:ALL,tris:160,frames:['leanto','sackhut'],name:'palm fronds on poles, mudded'},
  canvasRoof: {slot:'roof',wealth:ALL,tris:140,frames:['tentshack','leanto'],name:'a patched caravan tent'},
  cartRoof:   {slot:'roof',wealth:ALL,tris:220,frames:['cartshack'],name:'an upturned cart bed or wagon box'},
  sheetRoof:  {slot:'roof',wealth:ALL,tris:60,frames:['leanto','cartshack'],scrap:true,name:'a sheet of corrugated scrap, weighted with stones'},
  /* the annex: what the household keeps outside the door (every amount bounded by its containers) */
  annexNone:  {slot:'annex',wealth:ALL,tris:0,name:'nothing outside'},
  waterJars:  {slot:'annex',wealth:ALL,tris:90,holds:{good:'water',kg:25,n:[2,4]},name:'water jars under a sack shade'},
  grainJar:   {slot:'annex',wealth:ALL,tris:70,holds:{good:'grain',kg:40,n:[1,2]},name:'a sealed grain jar'},
  saltSacks:  {slot:'annex',wealth:ALL,tris:80,holds:{good:'salt',kg:50,n:[2,5]},name:'stolen Train salt sacks on a slab'},
  oven:       {slot:'annex',wealth:ALL,tris:110,name:'a mud bread oven'},
  saddleRack: {slot:'annex',wealth:SC,tris:120,name:'pack saddles and harness on a rack'},
  dryingRack: {slot:'annex',wealth:ALL,tris:100,name:'meat and hides drying on a pole frame'},
  /* dress: the band's marks */
  dressNone:  {slot:'dress',wealth:ALL,tris:0,name:'nothing'},
  cloak:      {slot:'dress',wealth:ALL,tris:40,name:'a dust-cloak hung on a pole (the band\'s banner)'},
  waterskin:  {slot:'dress',wealth:SC,tris:60,mark:true,name:'Dry-Tongue\'s mark: a cracked waterskin on a pole'},
  sealBoard:  {slot:'dress',wealth:SC,tris:50,name:'a stolen Train salt seal nailed over the door'},
  skins:      {slot:'dress',wealth:ALL,tris:50,name:'empty waterskins strung as trophies'},
  skull:      {slot:'dress',wealth:ALL,tris:60,name:'a pack beast\'s skull over the door'}
 };

 const MENU={
  raider:{
   frame:[['leanto',1]],
   sframe:{culvert:[['bay',4],['leanto',4],['cartshack',2]],highway:[['leanto',4],['cartshack',3],['tentshack',1]],solta:[['sackhut',5],['leanto',3]]},
   wall:[['sackWall',4],['mudWall',3],['rubbleWall',3],['slabWall',2]],door:[['hideDoor',4],['canvasDoor',3],['cartDoor',2]],
   win:[['flapVent',4],['noVent',3],['shutterVent',1]],annex:[['waterJars',3],['annexNone',3],['oven',1],['dryingRack',2],['grainJar',1]],
   dress:[['dressNone',4],['cloak',3],['skins',2],['skull',1]],wear:[['sound',3],['patched',5]]
  },
  sworn:{
   frame:[['cartshack',1]],
   sframe:{culvert:[['bay',4],['cartshack',3],['tentshack',3]],highway:[['cartshack',4],['tentshack',4]],solta:[['sackhut',5],['leanto',1]]},
   wall:[['slabWall',3],['mudWall',3],['sackWall',2],['rubbleWall',2]],door:[['cartDoor',4],['slabDoor',3],['hideDoor',1]],
   win:[['shutterVent',4],['flapVent',2],['grilleVent',2]],annex:[['waterJars',3],['saddleRack',3],['grainJar',2],['saltSacks',2]],
   dress:[['cloak',3],['sealBoard',2],['waterskin',2],['skins',1]],wear:[['sound',5],['patched',3]]
  },
  court:{
   frame:[['bay',1]],
   sframe:{culvert:[['bay',5],['tentshack',2]],highway:[['tentshack',1]],solta:[['sackhut',1]]},
   wall:[['slabWall',4],['mudWall',2]],door:[['slabDoor',3],['grilleDoor',2]],
   win:[['grilleVent',3],['shutterVent',2]],annex:[['waterJars',3],['saltSacks',2],['grainJar',2],['saddleRack',1]],
   dress:[['waterskin',1]],wear:[['sound',1]]
  }
 };
 const CAP={raider:16000,sworn:24000,court:34000};
 const FRAME_TRIS={raider:600,sworn:900,court:1300};
 const SCRAP_SHARE=1/6;   /* at most one shack in six carries a scrap sheet (PLAN.md section 6) */

 /* ---------------------------------------------------------------- the frame: cells in a row along x, the door side +z */
 function frameOf(seed,standing,kind0,o){
  o=o||{};
  const site=SITES.indexOf(o.site)>=0?o.site:SITES[irng(seed,'site',0,2)];
  const M=MENU[standing];
  const okFrame=f=>SITE_FRAMES[site].indexOf(f)>=0;
  const kind=o.frame&&okFrame(o.frame)?o.frame:pickW(seed,'sframe',M.sframe[site]);
  const wear=WEARS.indexOf(o.wear)>=0?o.wear:pickW(seed,'wear',M.wear);
  const big=standing==='court'?1.3:standing==='sworn'?1.12:1;
  const F={kind,site,wear,cells:[],big,doorH:r2(rng(seed,'doorH',1.86,1.95)),doorW:r2(rng(seed,'doorW',.86,.96)*(standing==='court'?1.1:1))};
  let n=1;
  if(kind==='bay')n=standing==='court'?2:1;
  else if(kind==='cartshack'||kind==='sackhut')n=standing==='raider'?1:irng(seed,'n',1,2);
  let x=0;
  for(let i=0;i<n;i++){
   let w,d,h;
   if(kind==='bay'){w=r2(rng(seed,'bw'+i,3.0,4.2)*(standing==='court'?1.15:1));d=r2(BARREL.w-PASSAGE);h=r2(rng(seed,'bh',2.3,2.6));}
   else if(kind==='leanto'){w=r2(rng(seed,'lw',2.6,3.4)*big);d=r2(rng(seed,'ld',2.2,2.7));h=r2(rng(seed,'lh',2.25,2.5));}
   else if(kind==='cartshack'){w=r2(rng(seed,'cw'+i,3.2,4.0));d=r2(rng(seed,'cd',2.2,2.5));h=r2(rng(seed,'ch',2.1,2.3));}   /* a cart bed spans its width */
   else if(kind==='tentshack'){w=r2(rng(seed,'tw',3.6,4.6)*big);d=r2(rng(seed,'td',3.0,3.6)*Math.min(big,1.15));h=r2(rng(seed,'th',.8,1.0));}  /* h: the low wall; the tent rises over it */
   else{w=r2(rng(seed,'sw'+i,2.8,3.6));d=r2(rng(seed,'sd',2.6,3.2));h=r2(rng(seed,'sh',2.2,2.4));}
   F.cells.push({id:'c'+i,x0:r2(x),x1:r2(x+w),z0:r2(-d/2),z1:r2(d/2),h});
   x+=w;
  }
  /* centre the row on the lot */
  const ox=-x/2;for(const c of F.cells){c.x0=r2(c.x0+ox);c.x1=r2(c.x1+ox);}
  if(kind==='bay'){const z0=-BARREL.w/2,z1=z0+F.cells[0].z1-F.cells[0].z0;for(const c of F.cells){c.z0=r2(z0);c.z1=r2(z1);}}
  if(kind==='tentshack')F.ridge=r2(Math.max(2.2,F.cells[0].h+(F.cells[0].z1-F.cells[0].z0)/2*rng(seed,'pitch',.75,.95)));
  F.width=r2(x);
  const pad=kind==='bay'?.6:1.6;
  const lotD=kind==='bay'?BARREL.w+2*BARREL.wall+.4:(F.cells[0].z1-F.cells[0].z0)+2*pad+1.2;
  return{lot:{w:r2(x+2*pad),d:r2(lotD)},frame:F};
 }

 /* ---------------------------------------------------------------- style and slots */
 function legalFor(id,F,standing){
  const P=PARTS[id];if(!P||P.forbidden)return false;
  if(P.wealth.indexOf(standing)<0)return false;
  if(P.sites&&P.sites.indexOf(F.site)<0)return false;
  if(P.frames&&P.frames.indexOf(F.kind)<0)return false;
  return true;
 }
 function pickLegal(seed,name,list,F,standing,fallback){
  const L=list.filter(e=>legalFor(e[0],F,standing));return L.length?pickW(seed,name,L):fallback;
 }
 function roofFor(seed,F){
  if(F.kind==='bay')return'shellRoof';
  if(F.kind==='tentshack')return'canvasRoof';
  if(F.kind==='sackhut')return'frondRoof';
  const scrap=u(seed,'scrap',1)<SCRAP_SHARE;
  if(F.kind==='cartshack')return scrap?'sheetRoof':'cartRoof';
  return scrap?'sheetRoof':(u(seed,'leanRoof',1)<.35?'canvasRoof':'frondRoof');
 }
 function styleOf(seed,standing,F,o){
  o=o||{};const M=MENU[standing];
  const S={site:F.site,wear:F.wear};
  let wl=M.wall;
  if(F.kind==='sackhut')wl=[['kershefWall',5],['sackWall',3]];
  else if(F.kind==='tentshack')wl=[['canvasWall',1]];
  else if(F.site==='culvert')wl=wl.concat([['kershefWall',1]]);
  S.wall=pickLegal(seed,'wall',wl,F,standing,'sackWall');
  S.door=pickLegal(seed,'door',M.door,F,standing,'hideDoor');
  S.win=pickLegal(seed,'win',M.win,F,standing,'flapVent');
  S.roof=roofFor(seed,F);
  S.annex=pickLegal(seed,'annex',F.site==='solta'?M.annex.concat([['saltSacks',3]]):M.annex,F,standing,'annexNone');
  S.dress=pickLegal(seed,'dress',M.dress,F,standing,'dressNone');
  /* colours: the culvert's grey slabs, the silt's mud, the salt flats' white crust */
  S.mud=pickW(seed,'mud',F.site==='solta'?[['saltMud',4],['silt',2]]:[['silt',4],['siltDark',3],['ochreMud',2]]);
  S.cloth=pickW(seed,'cloth',[['canvas',4],['stripe',3],['goathair',2]]);
  S.flip=u(seed,'flip',2)<.5?-1:1;
  const n=PARTS[S.annex].holds?PARTS[S.annex].holds.n:null;
  S.annexN=n?irng(seed,'annexN',n[0],n[1]):0;
  return S;
 }
 function fill(seed,standing,F,S){
  const slots={};
  slots.wall=S.wall;
  for(const c of F.cells){slots['door.'+c.id]=S.door;slots['win.'+c.id]=S.win;}
  slots.roof=S.roof;
  slots.annex=S.annex;
  slots.dress=S.dress;
  return slots;
 }
 function needOf(H){return{front:r2(H.frame.kind==='bay'?PASSAGE:1.4)};}
 function extraTris(H){return H.frame.cells.length*260+(H.frame.kind==='bay'?600:0);}

 /* ---------------------------------------------------------------- the rooms */
 function rect(x0,z0,x1,z1){return[[r3(x0),r3(z0)],[r3(x1),r3(z0)],[r3(x1),r3(z1)],[r3(x0),r3(z1)]];}
 function roomKinds(H){
  const n=H.frame.cells.length,S=H.style;
  return H.frame.cells.map((c,i)=>{
   if(i===0)return'cottage';
   if(S.annex==='saltSacks'||S.annex==='grainJar')return'store';
   return H.wealth==='court'?'bedroom':'store';
  });
 }
 function interior(H){
  const F=H.frame,ab=F.wear==='failing';
  const kinds=roomKinds(H),rooms=[];
  F.cells.forEach((c,i)=>{const t=WALL_T;
   const x0=c.x0+(i===0?t:t/2),x1=c.x1-(i===F.cells.length-1?t:t/2),z0=F.kind==='bay'?c.z0:c.z0+t,z1=c.z1-t;
   const h=F.kind==='tentshack'?r3(Math.min(2.6,F.ridge-.3)):r3(c.h);
   rooms.push({id:c.id,kind:kinds[i],poly:rect(x0,z0,x1,z1),y:0,h,level:0,
    doors:[{at:[r3((c.x0+c.x1)/2),r3(z1)],w:r3(Math.min(F.doorW,(x1-x0)*.6)),swing:'none',to:'street'}]});});
  const W={raider:.18,sworn:.4,court:.7}[H.wealth];
  return{
   key:'sth-mod-'+F.kind+'@'+H.wealth+'.'+F.site+'.'+F.wear+'.'+H.seed,
   name:'Salt-Thirster '+F.kind+' ('+H.wealth+', '+F.site+(ab?', failing':'')+')',
   set:'salt-thirsters',culture:'saltthirster',wealth:W,
   types:ab?['ruin']:['dwelling-single'],residence:!ab,house:true,units:1,
   lot:[H.lot.w,H.lot.d],bodies:[],rooms,
   skip:ab?'failing: a struck or shattered camp, no rooms planned':undefined
  };
 }
 /* what the annex holds, by good: never more than its containers (godot/krator/CARGO.md) */
 function holds(H){const P=PARTS[H.slots.annex];if(!P||!P.holds)return[];
  return[{good:P.holds.good,kg:P.holds.kg*H.style.annexN,containers:H.style.annexN,cap_kg:P.holds.kg}];}

 /* ---------------------------------------------------------------- the rules */
 const RULES={
  'standing-menu':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];
   if(!P)o.push(k+': unknown '+H.slots[k]);else if(P.forbidden)o.push(k+': '+H.slots[k]+' refused ('+P.forbidden+')');
   else if(P.wealth.indexOf(H.wealth)<0)o.push(k+': '+H.slots[k]+' not for a '+H.wealth);}return o;},
  'no-black-voids':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];if(!P)continue;
   if(k.indexOf('door.')===0&&!P.leaf)o.push(k+' has no leaf');if(k.indexOf('win.')===0&&!P.cover)o.push(k+' is uncovered');}return o;},
  'frames-by-site':H=>{const F=H.frame,o=[];if(SITE_FRAMES[F.site].indexOf(F.kind)<0)o.push('a '+F.kind+' is not built at the '+F.site);
   for(const k in H.slots){const P=PARTS[H.slots[k]];if(!P)continue;
    if(P.sites&&P.sites.indexOf(F.site)<0)o.push(k+': '+H.slots[k]+' is not used at the '+F.site);
    if(P.frames&&P.frames.indexOf(F.kind)<0)o.push(k+': '+H.slots[k]+' does not fit a '+F.kind);}
   if(F.kind==='sackhut'&&F.site!=='solta')o.push('a sackhut stands only at Solta');return o;},
  'bay-fits-the-barrel':H=>{const F=H.frame;if(F.kind!=='bay')return[];const o=[];
   for(const c of F.cells){if(c.z1-c.z0>BARREL.w-PASSAGE+.001)o.push(c.id+' leaves under '+PASSAGE+' m of passage');
    if(c.h>BARREL.h-.4)o.push(c.id+' partition '+c.h+' m reaches the barrel\'s vault');}
   return o;},
  'court-carries-the-mark':H=>H.wealth==='court'&&H.frame.wear!=='failing'&&!(PARTS[H.slots.dress]&&PARTS[H.slots.dress].mark)?['Dry-Tongue\'s house carries no cracked waterskin']:[],
  'doors-a-body-passes':H=>H.frame.doorH<DOOR_H_MIN-.001||H.frame.doorW<DOOR_W_MIN-.001?['door '+H.frame.doorW+' x '+H.frame.doorH+' under '+DOOR_W_MIN+' x '+DOOR_H_MIN]:[],
  /* the annex draws its containers (a jar, a sack) at full size, as many as it holds, and no more than its rack or shade takes */
  'stores-hold-what-their-containers-hold':H=>{const P=PARTS[H.slots.annex],n=H.style.annexN|0;if(!P||!P.holds)return n?['containers counted for an annex that holds nothing']:[];
   const o=[];if(n<P.holds.n[0]||n>P.holds.n[1])o.push(H.slots.annex+': '+n+' containers, its rack takes '+P.holds.n[0]+'-'+P.holds.n[1]);
   for(const h of holds(H))if(h.kg>h.cap_kg*h.containers+1e-6)o.push(h.good+' '+h.kg+' kg over '+h.containers+' x '+h.cap_kg);return o;},
  'rooms-hold-a-household':H=>{const I=H.interior;if(!I||!I.residence)return[];return I.rooms.some(r=>r.kind==='cottage')?[]:['no cottage room (bedroll, hearth, water)'];},
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const BASE=KMH.create({
  name:'STHMOD',kitId:'salt-thirsters',idPrefix:'sthmod-',defaultWealth:'raider',
  parts:PARTS,wealth:MENU,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior:null,rules:RULES,
  signature:H=>{const F=H.frame,S=H.style;const sk=Object.keys(H.slots).sort().map(k=>k+':'+H.slots[k]).join(',');
   return[H.wealth,F.site,F.kind,F.wear,F.cells.map(c=>r2(c.x1-c.x0)+'x'+r2(c.z1-c.z0)+'/'+c.h).join('+'),S.mud,S.cloth,S.annexN,sk].join('|');}
 });
 function enrich(H){H.standing=H.wealth;H.wealthTag=TO_WEALTH[H.wealth];H.site=H.frame.site;H.wear=H.frame.wear;H.state=H.frame.wear==='failing'?'abandoned':'thriving';
  H.kinds=roomKinds(H);H.interior=interior(H);H.holds=holds(H);return H;}
 const house0=BASE.house,edit0=BASE.edit;
 BASE.house=function(o){o=o||{};const st=TO_STANDING[o.standing||o.wealth||'raider']||'raider';
  return enrich(house0.call(BASE,Object.assign({},o,{wealth:st})));};
 BASE.edit=function(H,d){return enrich(edit0.call(BASE,H,d));};
 Object.assign(BASE,{STANDINGS,SITES,WEARS,FRAMES,SITE_FRAMES,BARREL,PASSAGE,DOOR_H_MIN,DOOR_W_MIN,WALL_T,SCRAP_SHARE,TO_WEALTH,TO_STANDING,holds,rect});
 return BASE;
})();
if(typeof module!=='undefined')module.exports=STHMOD;
