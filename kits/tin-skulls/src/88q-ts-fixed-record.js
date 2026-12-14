/* ================================================================= TIN-SKULLS: the wreck and the fixed pieces, the record (PLAN.md, step T3)
   [G data]: plain records and pure functions; no three.js, no DOM. 88s-ts-fixed.js draws from these numbers.
   THE WRECK (the owner, 2026-12-14: "a crashed Launch arcology smeared across the landscape ... near an oasis that's far off the
   main caravan trail"). The vehicle is the Ancients kit's Launch arcology (kits/ancients/src/87-launch.js: body y 88..600 at
   r 116.8 -> 58 with sixteen stringers and storeys on a 7.4 m pitch, six terraces at 152 ... 532, a payload shroud y 600..800,
   a blast skirt of rim r 242 over a thrust plug of r 150 carrying seven bells, the centre one r 10 -> 30 over 42 m, six more
   r 7 -> 24 over 38 m). Its numbers are copied here as data (LAUNCH) so the wreck is the same measured vehicle; the Ancients
   kit's pages are not touched. The body's radius is taken as linear in height between its two ends (87 flutes and crushes it).
   It came in from orbit nose first at a slant (the owner, 2026-12-14) and broke along a trail of about 6 km (TRAIL, metres
   along it; TSCRASH in 88u sets it), every piece half under the dunes:
     crater    the oblique gouge the nose dug, the shroud crushed into its far wall with the bridge in it; the spring at its
               floor: the oasis
     crumple   the top of the body accordioned against the nose (the salvage pile)
     segment   THE HQ: a body section of 150 m (storeys 260 .. 410 m of the standing tower) on its side, its axis at the sand,
               sand filling it to a level floor; the storey slabs stand on edge across it as bays 7.4 m deep; the band lives in
               the bays nearest its torn upper end (the mouth), each cut through at its foot by an arch on the gangway, a door in it
   terrace   torn terraces and galleries the air took off, strewn short of the gouge
   engines   the engine block at the trail's far end: the skirt dug in, the plug and the bells to the sky
   THE BAND'S PIECES (PIECES): the gate at the mouth, the crater cistern, the plate shop, the Oil Chapel in a bell's throat, the
   Listening Mast, the yard cages, the Declaration Post (at the engines, 6 km from the water), the picket line, the sand bed.
   THE HQ (hq): the shared outlaw HQ programme (core/camp/52-camp-outlaw-hq.js, KCAMP.outlawHQ; core/camp/PLAN-OUTLAW-HQ.md)
   on the 'shell' form: the segment's lived bay rooms are the shell's bays, so the boss, the vault, the cages, the store and the
   kit's rooms go in first and the rest spills into the yard before the mouth (the beds into TSMOD shanties).
   Front is +z; a piece's lot is centred on 0. */
const TSFIX=(function(){
 'use strict';
 const r2=v=>Math.round(v*100)/100,r3=v=>Math.round(v*1000)/1000;
 const M=(typeof TSMOD!=='undefined')?TSMOD:(typeof require==='function'?require('./88p-ts-mod-record.js'):null);
 const DOOR_H=Math.max(M.DOOR_H_MIN,2.0),DOOR_W=Math.max(M.DOOR_W_MIN,1.0);

 /* ---------------------------------------------------------------- the vehicle (kits/ancients/src/87-launch.js) */
 const LAUNCH={bodyY0:88,bodyY1:600,r0:116.8,r1:58,storey:7.4,stringers:16,terraces:[152,228,304,380,456,532],
  shroudY0:600,shroudY1:800,skirtR:242,plugR:150,bellC:{r0:10,r1:30,L:42},bell:{r0:7,r1:24,L:38,n:6,ring:86},pilotMast:38};
 const rAt=y=>r3(LAUNCH.r0+(LAUNCH.r1-LAUNCH.r0)*(Math.min(LAUNCH.bodyY1,Math.max(LAUNCH.bodyY0,y))-LAUNCH.bodyY0)/(LAUNCH.bodyY1-LAUNCH.bodyY0));

 /* ---------------------------------------------------------------- the trail: where each piece lies (s along, n across, m) */
 const TRAIL={length:6000,heading:'away from the crater, down the line it came in on',pieces:[
  {id:'terrace1',s:-1900,n:110,piece:'tsw-terrace'},{id:'terrace2',s:-800,n:-330,piece:'tsw-terrace'},
  {id:'crater',s:0,n:0,piece:'tsw-crater'},
  {id:'crumple',s:150,n:-20,piece:'tsw-crumple'},
  {id:'segment',s:2750,n:60,piece:'tsw-segment'},
  {id:'engines',s:5950,n:90,piece:'tsw-engines'}]};
 /* the site (the owner's ruling and the defaults Travis kept, 2026-12-14) */
 const SITE={where:'the Catch floor east of the crossing, 40-80 km off the caravan trail, short of the Stalker Peaks (the pixel set on the scale model)',
  oasis:{kind:'crater spring',why:'(proposed) the nose broke the lake-bed clay over the aquifer the interior hills dam',name:null,
   bandName:'WELL 09'},cause:'left open, as Hub 01\'s madness is: a failed launch, a failed return or a shooting down all fit',
  known:'a semi-open secret: Stair\'s divers and the caravans speak of a sky-wreck out there; the Tin-Skulls have always driven looters off',
  subCamps:[{id:'godsgate',where:'the Godsgate highway\'s foot on the Catch side (1028,1246), not the saddle',site:'rim'},
   {id:'lasso',where:'out of sight of Lasso oasis',site:'rim'},{id:'qiblai-locus',where:'the Qiblai-Locus road, in the SE basin',site:'basin'}]};

 /* ---------------------------------------------------------------- the HQ segment and its bays */
 const SEG=(function(){
  const y0=260,y1=410,L=y1-y0,rBack=rAt(y0),rFront=rAt(y1);
  /* the slabs: the storeys of the standing tower inside the section, each a disc on edge at z (front +z = the upper end) */
  const slabs=[];const k0=Math.ceil((y0-LAUNCH.bodyY0)/LAUNCH.storey),k1=Math.floor((y1-LAUNCH.bodyY0)/LAUNCH.storey);
  for(let k=k0;k<=k1;k++){const y=LAUNCH.bodyY0+k*LAUNCH.storey;slabs.push({k,z:r3((y-y0)-L/2),r:rAt(y)});}
  const lip=4,arch={r:2.6,doorW:DOOR_W,doorH:2.1},gang=3.2,room={w:8,inset:.35,wallH:3.2,t:.12};
  /* the lived bays: the ten nearest the mouth; a room each side of the gangway */
  const bays=[];const order=slabs.slice().sort((a,b)=>b.z-a.z);
  for(let i=0;i<10&&i+1<order.length;i++){const zf=order[i].z,zb=order[i+1].z,zc=r3((zf+zb)/2),dep=r3(zf-zb-.4-2*room.inset);
   for(const side of[-1,1]){const xi=side*gang/2,xo=side*(gang/2+room.w);
    bays.push({id:'bay'+(i+1)+(side<0?'L':'R'),n:i+1,side,x0:r3(Math.min(xi,xo)),x1:r3(Math.max(xi,xo)),z0:r3(zc-dep/2),z1:r3(zc+dep/2),zc,
     door:{x:r3(xi),z:zc},area:r2(room.w*dep)});}}
  /* the gangway between the bay rooms, a passage a bay (kind court: open space under the hull, not furnished), each entered by the
     hatch in the slab arch at its front (the mouth's from the yard) */
  const gangs=[];for(let i=0;i<10&&i+1<order.length;i++){const zf=order[i].z,zb=order[i+1].z;
   gangs.push({id:'g'+(i+1),n:i+1,x0:r3(-gang/2+.1),x1:r3(gang/2-.1),z0:r3(zb+.3),z1:r3(zf-.3),door:{x:0,z:r3(zf-.3)},to:i?'g'+i:'street'});}
  return{y0,y1,L,rBack,rFront,slabs,lip,arch,gang,room,bays,gangs,
   lot:{w:r2(2*rBack+26),d:r2(L+2*lip+12)},h:r2(rBack+2)};
 })();

 /* the wreck's pieces as defs (lot, height); the segment's lot carries the yard before its mouth */
 const WRECK={
  'tsw-segment':{name:'the HQ segment: a body section of the Launch wreck on its side, half buried',w:SEG.lot.w,d:SEG.lot.d,h:SEG.h,types:['military'],role:'hq'},
  'tsw-crater':{name:'the gouge: the nose driven in at a slant round the spring, the bridge in it',w:300,d:560,h:70,   /* the gouge is drawn along z, its long axis */
  types:['infrastructure'],role:'oasis',
   craterR:136,craterLong:267,craterD:14,poolR:40},
  'tsw-engines':{name:'the engine block: the skirt dug in, the plug and the bells upended',w:560,d:560,h:200,   /* h: the box from the buried skirt's lowest point to the bells */
  types:['infrastructure'],role:'landmark',skirtTilt:.3},
  'tsw-crumple':{name:'the crumpled top of the body: a ridge of plates and stringers',w:240,d:160,h:62,types:['infrastructure'],role:'salvage'},
  'tsw-terrace':{name:'a terrace the air tore off, its glazed gallery',w:46,d:34,h:14,types:['infrastructure'],role:'wreck'},
  /* a shed hull panel (TSCRASH, 88u): two bays of one 32 m band from low on the body (r 113), come down on its edges as a vault,
     sunk 0.8 m; under it the band's shanties in its shade, two rows back to back, doors to the open ends where the wind goes through */
  'tsw-overhang':{name:'a hull panel come down as a vault, shanties in its shade',w:100,d:36,h:9,types:['dwelling-multi'],role:'dwelling',
   r:113,bays:2,band:32,sink:.8,headroom:.6}
 };
 {const O=WRECK['tsw-overhang'],a=O.bays*Math.PI/16;O.chord=r2(2*O.r*Math.sin(a));O.sag=r2(O.r*(1-Math.cos(a)));O.apex=r2(O.sag-O.sink);}

 /* ---------------------------------------------------------------- the band's pieces */
 const PIECES={
  gate:{name:'the gate: a ring section of the hull stood at the mouth, two Stalker-scrap totems',w:14,d:6,h:9,R:4.2,t:.5,types:['military'],role:'gate',
   door:{w:2.4,h:3.0}},
  cistern:{name:'the crater cistern: a cracked propellant tank on the crater floor, its hand pump and the channel from the spring',w:16,d:9,h:6.6,
   R:2.9,L:13,types:['infrastructure'],role:'cistern',holdsKg:null},
  plateshop:{name:'the Plate Shop under a torn terrace: forge, rivet press, quench trough, plate racks',w:12,d:9,h:5.2,types:['industry'],role:'smithy',job:'smithing',
   hazard:{kind:'fire',gap:20}},
  chapel:{name:'the Oil Chapel in a bell\'s throat: the wax cauldron, the anointing bench, the plated helmets',w:20,d:22,h:16,R:7.2,types:['religious'],role:'shrine',
   job:'worship',door:{w:1.2,h:2.2},room:'shrine'},
  mast:{name:'the Listening Mast: the shroud\'s pilot mast hung with plates and wire, a lookout\'s hide in cover below it',w:8,d:8,h:18,types:['military'],role:'lookout'},
  cages:{name:'the yard cages: grilles and plate doors on a frame of hull ribs',w:8,d:4.4,h:2.8,cells:3,types:['military'],role:'cages',
   door:{w:.9,h:1.9},room:'cell'},
  declare:{name:'the Declaration Post: a booth with a serial board and a weighing beam, where outsiders declare their cargo',w:9,d:7,h:4.4,
   types:['market'],role:'fence',job:'trading',door:{w:1.0,h:2.0},room:'shop'},
  picket:{name:'the picket line, its wind screen of hull panels',w:16,d:5,h:2.6,beasts:8,types:['farm'],role:'mounts'},
  sandbed:{name:'a sand bed: a Stalker-style ambush pit with a hide-and-plate lid under a hand of sand',w:3.4,d:1.8,h:.5,types:['military'],role:'ambush'}
 };
 /* the cistern holds what its tank's volume holds (godot/krator/CARGO.md: min(cap_kg, cap_m3 x density)); the tank is cracked
    above two thirds of its radius, so it fills to there */
 (function(){const P=PIECES.cistern,R=P.R,h=R*(1+.33),seg=R*R*Math.acos((R-h)/R)-(R-h)*Math.sqrt(2*R*h-h*h);P.holdsKg=Math.round(seg*P.L*1000);P.fillH=r2(h);})();

 /* the overhang's households: shanties (TSMOD, 88p) in two rows back to back under the vault, each where the vault clears its
    roof by the head room; row +1 faces +z, row -1 faces -z (yaw PI), both to the open ends. Seeded by (9585, row, slot). */
 const FRAMES_UNDER=['panel','lean','dugout','ribtent'],RANKS_UNDER=['unit','unit','senior','unit','prime','senior'];
 let OVH=null;
 function overhang(){if(OVH)return OVH;const O=WRECK['tsw-overhang'],yc=O.r*Math.cos(O.bays*Math.PI/16)+O.sink,homes=[];
  const under=x=>Math.sqrt(Math.max(0,O.r*O.r-x*x))-yc;   /* the vault's underside height over x */
  if(typeof TSMOD==='undefined')return OVH={homes,under,error:'TSMOD (88p) not loaded'};
  for(const row of[1,-1]){let x=-O.chord/2,k=0;
   while(k<40){const seed=KRAND.hash(9585,row+1,k),rank=RANKS_UNDER[KRAND.hash(9586,row+1,k)%RANKS_UNDER.length],
     frame=FRAMES_UNDER[KRAND.hash(9587,row+1,k)%FRAMES_UNDER.length];
    const H=TSMOD.house({rank,site:'wreck',seed,id:'tsw-overhang#'+(row>0?'n':'s')+k,frame});k++;
    const w=H.lot.w,d=H.lot.d,x0=x,x1=x+w;
    if(x1>O.chord/2)break;
    /* the roof's highest point anywhere on the lot must clear the vault by the head room; slide on until it does */
    if(Math.min(under(x0),under(x1))<H.frame.apex+O.headroom){x+=1;k--;if(x>O.chord/2)break;continue;}
    homes.push({id:H.id,house:H,x:r2((x0+x1)/2),z:r2(row*(d/2+.9)),yaw:row>0?0:Math.PI,w,d});x=x1+1.2;}}
  /* the item: every household's rooms, moved to where it stands */
  const rooms=[];
  for(const h of homes){if(!h.house.interior)continue;const f=h.yaw?-1:1,tp=([a,b])=>[r3(h.x+f*a),r3(h.z+f*b)];
   for(const r of h.house.interior.rooms)rooms.push(Object.assign({},r,{id:h.id.split('#')[1]+'-'+r.id,poly:r.poly.map(tp),
    doors:r.doors.map(dd=>Object.assign({},dd,{at:tp(dd.at)}))}));}
  return OVH={homes,under,yc:r2(yc),item:{key:'ts-fix-overhang',name:'Tin-Skull households under a hull vault',set:'tinskull',culture:'tinskull',wealth:.35,
   types:['dwelling-multi'],residence:true,house:true,units:homes.length,lot:[WRECK['tsw-overhang'].w,WRECK['tsw-overhang'].d],bodies:[],rooms}};}

 /* the items of the pieces with rooms */
 function rect(x0,z0,x1,z1){return[[r3(x0),r3(z0)],[r3(x1),r3(z0)],[r3(x1),r3(z1)],[r3(x0),r3(z1)]];}
 function item(id,kinds){
  if(id==='tsw-segment'){const ks=kinds||{};
   const rooms=[];
   for(const b of SEG.bays){const k=ks[b.id]||'barracks',to='g'+b.n;
    /* the cages' bay is three cells side by side along the gangway, each its own grille door */
    if(k==='cell'){const dz=(b.z1-b.z0)/3;for(let j=0;j<3;j++){const z0=b.z0+j*dz,z1=z0+dz;
      rooms.push({id:b.id+'abc'[j],kind:k,poly:rect(b.x0,r3(z0+(j?.06:0)),b.x1,r3(z1-(j<2?.06:0))),y:0,h:SEG.room.wallH,level:0,
       doors:[{at:[b.door.x,r3((z0+z1)/2)],w:DOOR_W,swing:'none',to}]});}}
    else rooms.push({id:b.id,kind:k,poly:rect(b.x0,b.z0,b.x1,b.z1),y:0,h:SEG.room.wallH,level:0,doors:[{at:[b.door.x,b.door.z],w:DOOR_W,swing:'none',to}]});}
   for(const g of SEG.gangs)rooms.push({id:g.id,kind:'court',poly:rect(g.x0,g.z0,g.x1,g.z1),y:0,h:SEG.room.wallH,level:0,
    doors:[{at:[g.door.x,g.door.z],w:SEG.arch.doorW,swing:'none',to:g.to}]});
   return{key:'ts-fix-segment',name:'Tin-Skull HQ in the Launch wreck',set:'tinskull',culture:'tinskull',wealth:.55,types:['military'],
    residence:true,house:false,units:1,lot:[SEG.lot.w,SEG.lot.d],bodies:[],rooms};}
  if(id==='tsw-overhang')return overhang().item||null;
  const P=PIECES[id];if(!P||!P.room)return null;let rooms;
  if(id==='chapel'){const r=P.R-.6;rooms=[{id:'main',kind:P.room,poly:M.circlePoly?M.circlePoly(r,14,0,0):circ(r,14),y:0,h:4.5,level:0,
   doors:[{at:[0,r3(r)],w:P.door.w,swing:'none',to:'street'}]}];}
  else if(id==='cages'){const cw=P.w/P.cells;rooms=[];for(let i=0;i<P.cells;i++)rooms.push({id:'cell'+i,kind:P.room,poly:rect(-P.w/2+i*cw+.12,-P.d/2+.12,-P.w/2+(i+1)*cw-.12,P.d/2-.12),
   y:0,h:2.4,level:0,doors:[{at:[r3(-P.w/2+(i+.5)*cw),r3(P.d/2-.12)],w:P.door.w,swing:'none',to:'street'}]});}
  else{rooms=[{id:'main',kind:P.room,poly:rect(-P.w/2+.6,-P.d/2+.6,P.w/2-.6,P.d/2-1.6),y:.2,h:2.8,level:0,doors:[{at:[0,r3(P.d/2-1.6)],w:P.door.w,swing:'none',to:'street'}]}];}
  return{key:'ts-fix-'+id,name:'Tin-Skull '+P.name.split(':')[0],set:'tinskull',culture:'tinskull',wealth:.4,types:P.types.slice(),residence:false,house:false,units:1,
   lot:[P.w,P.d],bodies:[],rooms};}
 function circ(r,n){const o=[];for(let i=0;i<n;i++){const a=i/n*Math.PI*2;o.push([r3(Math.sin(a)*r),r3(Math.cos(a)*r)]);}return o;}

 /* ---------------------------------------------------------------- the HQ programme laid into the wreck */
 const KIT_SLOTS=[{kind:'ts_galley',need:{area:40}},{kind:'ts_chapel',need:{area:120}},{kind:'ts_plateshop',need:{area:60},hazard:{kind:'fire',gap:20}}];
 /* the fills: a required slot by the kit's piece or by a room of the segment (named after the programme lays it) */
 const FILLS={gate:{fill:'piece',key:'tsf-gate'},fence:{fill:'piece',key:'tsf-declare'},tribute:{fill:'piece',key:'tsf-declare'},
  forge:{fill:'piece',key:'tsf-plateshop'},mounts:{fill:'piece',key:'tsf-picket'},lookouts:{fill:'piece',key:'tsf-mast'},
  beds:{fill:'piece',key:'ts-<frame>-<rank>'},store:{fill:'piece',key:'tsf-cistern'}};
 const ROOM_KIND={boss:'audience',vault:'store',cages:'cell',store:'store',ts_galley:'kitchen',ts_chapel:'shrine',ts_plateshop:'smithy',
  beds:'barracks',forge:'smithy',gate:'guard'};
 function hq(o){o=o||{};const K=typeof KCAMP!=='undefined'?KCAMP:o.KCAMP;if(!K||!K.outlawHQ)return{error:'core/camp/52-camp-outlaw-hq.js is not loaded'};
  /* the bays carry no position, so the programme keeps every hazard (the forge, the plate shop) out of them, in the yard */
  const shell=SEG.bays.map(b=>({id:b.id,area:b.area,h:SEG.room.wallH,openings:1}));
  /* the store's water and grain are in the cistern (water) and the galley's larder: the store slot is the cistern's piece; the
     galley is a kit room. The yard (the shell's mouth) is in front of the gate. */
  const rec=K.outlawHQ({id:o.id||'bf07-hq',world:o.world==null?7:o.world,faction:'BF-07',prefix:'ts_',stage:o.stage||'established',census:o.census,
   site:{form:'shell',x:0,z:r2(SEG.L/2+SEG.lip+45)},shell,kit:KIT_SLOTS,fills:FILLS,goods:{},containers:o.containers});
  if(rec.error)return rec;
  /* one room a slot: where the programme packed several slots into one bay, each after the first moves to the next free bay on
     the same side, nearest the mouth first from the deepest (the boss, the vault and the cages stay deep, away from the gate) */
  const kinds={},byBay={},free=SEG.bays.slice().sort((a,b)=>a.n-b.n);
  const used=new Set(rec.slots.filter(s=>s.at&&s.at.bay).map(s=>s.at.bay));
  for(const s of rec.slots){if(!(s.at&&s.at.bay))continue;
   if(byBay[s.at.bay]){const side=SEG.bays.find(b=>b.id===s.at.bay).side,deep=free.slice().reverse().find(b=>!used.has(b.id)&&b.side===side)||free.slice().reverse().find(b=>!used.has(b.id));
    if(deep){used.add(deep.id);s.at.bay=deep.id;}}
   byBay[s.at.bay]=(byBay[s.at.bay]||[]).concat(s.kind);kinds[s.at.bay]=kinds[s.at.bay]||ROOM_KIND[s.kind]||'store';
   const b=SEG.bays.find(q=>q.id===s.at.bay);s.at.x=r2((b.x0+b.x1)/2);s.at.z=b.zc;}
  /* the gate's guard room is the mouth bay on its side */
  const g=rec.slots.find(q=>q.kind==='gate'&&q.at&&q.at.bay);
  if(g){const gb=SEG.bays.find(b=>b.id===g.at.bay),m=SEG.bays.find(b=>b.n===1&&b.side===gb.side&&!kinds[b.id])||SEG.bays.find(b=>b.n===1&&!kinds[b.id]);
   if(m&&gb.n!==1){delete kinds[gb.id];byBay[gb.id]=byBay[gb.id].filter(x=>x!=='gate');if(!byBay[gb.id].length)delete byBay[gb.id];
    g.at.bay=m.id;g.at.x=r2((m.x0+m.x1)/2);g.at.z=m.zc;kinds[m.id]=ROOM_KIND.gate;byBay[m.id]=['gate'];}
   else if(!m&&gb.n!==1){/* both mouth bays taken: the gate swaps with the occupant of the mouth bay on its side */
    const mb=SEG.bays.find(b=>b.n===1&&b.side===gb.side),occ=rec.slots.filter(q=>q.at&&q.at.bay===mb.id);
    for(const q of occ){q.at.bay=gb.id;q.at.x=r2((gb.x0+gb.x1)/2);q.at.z=gb.zc;}
    byBay[gb.id]=occ.map(q=>q.kind);kinds[gb.id]=kinds[mb.id];
    g.at.bay=mb.id;g.at.x=r2((mb.x0+mb.x1)/2);g.at.z=mb.zc;kinds[mb.id]=ROOM_KIND.gate;byBay[mb.id]=['gate'];}}
  let k=0;for(const b of SEG.bays)if(!kinds[b.id])kinds[b.id]=(k++)%3===2?'store':'barracks';
  const racks=SEG.bays.filter(b=>kinds[b.id]==='barracks').length;
  /* the fence and the tribute: the Declaration Post stands at the engines, 6 km from the water, so no trader sees the oasis */
  const sh=TRAIL.pieces.find(p=>p.id==='engines');
  for(const s of rec.slots)if(s.kind==='fence'||s.kind==='tribute')s.at.trail={piece:'engines',s:sh.s,n:sh.n};
  return Object.assign(rec,{kinds,byBay,racks,racksBeds:racks*12});
 }
 /* the cistern holds the HQ's water: the programme's store need against the tank (the CARGO rule) */
 function cisternHolds(rec){const st=rec.slots.find(s=>s.kind==='store');if(!st)return{ok:false,why:'no store slot'};
  const w=st.need.goods.find(g=>g.good==='water');return{ok:!w||w.kg<=PIECES.cistern.holdsKg,need:w?w.kg:0,holds:PIECES.cistern.holdsKg};}

 /* the rules a piece keeps */
 function check(id){const o=[];const P=PIECES[id]||WRECK[id];if(!P)return['unknown piece '+id];
  if(P.door&&(P.door.h<M.DOOR_H_MIN||P.door.w<M.DOOR_W_MIN))o.push(id+': door '+P.door.w+' x '+P.door.h+' too small');
  if(id==='tsw-segment'){if(SEG.arch.r<SEG.arch.doorH+.3)o.push('the slab arch is lower than its door');
   for(const b of SEG.bays)if(b.z1-b.z0<5)o.push(b.id+' is under 5 m deep');
   if(SEG.bays.some(b=>Math.abs(b.x0)>SEG.rFront||Math.abs(b.x1)>SEG.rFront))o.push('a bay room runs past the hull');}
  if(id==='tsw-overhang'){const V=overhang();if(V.error)o.push(V.error);if(V.homes.length<6)o.push('only '+V.homes.length+' households under the vault');
   for(const h of V.homes){const lo=Math.min(V.under(h.x-h.w/2),V.under(h.x+h.w/2));if(lo<h.house.frame.apex+P.headroom-1e-6)o.push(h.id+' roof under the vault');}}
  if(id==='cistern'&&!(P.holdsKg>0))o.push('the cistern holds nothing');
  if(id==='declare'){const s=TRAIL.pieces.find(p=>p.id==='engines'),c=TRAIL.pieces.find(p=>p.id==='crater');if(s.s-c.s<5000)o.push('the Declaration Post is in sight of the water');}
  const it=item(id);if(it)for(const r of it.rooms)if(!r.doors.length)o.push(id+': room '+r.id+' has no door');
  return o;}
 const API={LAUNCH,rAt,TRAIL,SITE,SEG,WRECK,PIECES,overhang,wreckIds:Object.keys(WRECK),ids:Object.keys(PIECES),item,hq,cisternHolds,check,KIT_SLOTS,FILLS,ROOM_KIND,DOOR_H,DOOR_W};
 if(typeof module!=='undefined'&&module.exports)module.exports=API;
 return API;
})();
