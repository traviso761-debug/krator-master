/* ================================================================= HULLFALL: the record (kits/hullfall/PLAN.md; lore/PLAN-DASRI-SPLIT.md 4a)
   [G data]: plain records and pure functions; no three.js, no DOM. W9 Hullfall (Bowl Dasri Ḥalfawl, Free Hałfawł): a Dasri scrap
   village in the crater a piece of the Station dug about three centuries ago (Travis, 2026-12-14: "a village that's built in an
   impact crater where a segment of the orbiting Station fell to earth; curved hull plates form overhangs under which a thriving
   scrap industry village works"). 4x-hlf-*.js draw from these numbers.
     HLFIX.STATION      the Station as LORE.md gives it (a torus 24 km across, its tube 1.4 km) and what fell: the Tooth, 600 m of tube
     HLFIX.TOOTH        the Tooth's inventory by part (skin, frames, decks and fittings, the sealed compartment), masses from areal
                        and linear densities
     HLFIX.CRATER       the crater on the 5.1 model (pin px 1204,901): its rim, floor, wall slope, the road gaps, the buried core
     HLFIX.OVERHANGS    the hull plates that lean off the crater wall as overhangs, every one placed by a hash (never a draw count)
     HLFIX.history()    three centuries of cutting: the plate cut and carried off, from the cutters each year and what one cuts a day
     HLFIX.audit()      every tonne of the Tooth ends in one place (buried, burned, standing as overhangs, cut, still on the floor)
     HLFIX.trade()      a year's goods by kind and the caravans that carry them (every load by mass on a real bed: CARGO.md)
     HLFIX.PIECES       the kit's pieces: lot, height, role, tags, openings (each with its closer), rooms where lived in
     HLFIX.item(id), check(id), openings(p)    as DDVFIX's (kits/dust-devils): no black void (Travis, 2026-12-10)
     HLFIX.village(o)   the village laid on the crater: homes and works under the overhangs' shade, the market, the well, the yard and the
                        buyers' house on the floor, the rib gate at the road, the sealed compartment at the north wall
     HLFIX.yard()       the loading yard's stacks and the wagon bed: every stack held by its rack, the load within the bed
   Front is +z; a lot is centred on 0. Crater frame: x east, z south, metres from the crater's centre; a bearing is clockwise from
   north. Seeds: KRAND.hash of (9650, salt, index). */
const HLFIX=(function(){
 'use strict';
 const r1=v=>Math.round(v*10)/10,r2=v=>Math.round(v*100)/100,r3=v=>Math.round(v*1000)/1000;
 const KR=(typeof KRAND!=='undefined')?KRAND:(typeof globalThis!=='undefined'&&globalThis.KRAND)?globalThis.KRAND:null;
 const SEED=9650,U=(...k)=>KR.unit(KR.hash(SEED,...k)),TAU=Math.PI*2,DEG=Math.PI/180;
 const DOOR_H_MIN=1.7,DOOR_W_MIN=.8;
 const CLOSERS=['hide','flap','leaf','plank','lattice','grille','mat','plate','hatch','shutter'];

 /* ---------------------------------------------------------------- the Station and the Tooth (LORE.md, "The station") */
 const STATION={R:12000,r:700,note:'a torus 24 km across, its tube 1.4 km; a sector torn out, its wreckage trailing it (the Broken Wheel)'};
 /* the Tooth: one piece of that trail, 600 m of tube with its skin, its ring frames every 30 m, its decks and the one compartment
    the impact sealed. Densities: the skin a 0.6 m composite of the Ancients' white hull (about 3 t/m3 with its shielding), the
    frames 6 x 3 m box rings at 9 t/m, decks and fittings 0.4 t/m2 over 6 decks of the tube's floor plan (a chord band 900 m
    wide inside the 1.4 km tube). */
 const TOOTH=(function(){
  const L=600,r=STATION.r,skinA=TAU*r*L,frames=Math.floor(L/30)+1,ringL=TAU*r;
  const P={skin:{what:'the hull skin, 0.6 m composite',area:Math.round(skinA),t:Math.round(skinA*1.8)},
   frames:{what:'ring frames, a box 6 x 3 m every 30 m',n:frames,t:Math.round(frames*ringL*9)},
   decks:{what:'six decks and their fittings',area:6*900*L,t:Math.round(6*900*L*.4)},
   sealed:{what:'the sealed compartment: one bay of a deck walled by two bulkheads, never opened',t:4200}};
  let t=0;for(const k in P)t+=P[k].t;return{L,r,parts:P,t};})();

 /* ---------------------------------------------------------------- the crater on the 5.1 model */
 const CRATER={pin:[1204,901],R:900,rimY:1430,floorY:1261,depth:169,wallRun:250,rain:125,
  /* the wall rises from the floor's edge (r = R - wallRun) to the rim over its run: about 34 degrees, steep enough to lean a plate on */
  roads:[{to:'Saltcross (W3)',bearing:35,w:14},{to:'Riceford (W4)',bearing:205,w:14}],
  /* the crushed core of the Tooth lies under the north wall, with the sealed compartment in it: no plate stands there */
  core:{bearing:0,half:28},
  water:{well:{x:0,z:120,depth:62},seep:{bearing:330}}};
 CRATER.slope=r1(Math.atan2(CRATER.depth,CRATER.wallRun)/DEG);
 const R0=CRATER.R-CRATER.wallRun;   /* the floor's edge, where the wall begins */
 function polar(bearing,rr){return{x:r2(Math.sin(bearing*DEG)*rr),z:r2(-Math.cos(bearing*DEG)*rr)};}
 const angDiff=(a,b)=>{let d=((a-b)%360+540)%360-180;return Math.abs(d);};
 function blocked(bearing,halfW){if(angDiff(bearing,CRATER.core.bearing)<CRATER.core.half+halfW)return'core';
  for(const rd of CRATER.roads)if(angDiff(bearing,rd.bearing)<halfW+(rd.w/2+20)/R0/DEG)return'road';return null;}

 /* ---------------------------------------------------------------- the overhangs: plates leaning off the wall
    A plate is a piece of the tube's skin, one 30 m frame bay long (its chord along the wall) or two, bent harder by the impact
    (its curve now 25-85 m in radius, never the tube's 700). Its top edge rests on the wall; it leans out over the floor, concave
    down, its lip on a ridge of debris and the cutters' props. Under it is shade: depth (how far it reaches from the wall's foot),
    chord, the lip's clearance. Placed round the floor's edge by a hash of their index, clear of the core and the two road gaps and
    of each other. */
 const OVH_N=16;
 const OVERHANGS=(function(){const out=[];let tries=0;
  for(let i=0;out.length<OVH_N&&tries<400;tries++){const k=tries;
   const bays=U(1,k)<.35?2:1,chord=r1(bays*30+U(2,k)*24),depth=r1(20+U(3,k)*30),lip=r1(6+U(4,k)*6),curve=r1(25+U(5,k)*60);
   const bearing=r1(U(6,k)*360),halfW=chord/2/R0/DEG;
   if(blocked(bearing,halfW))continue;
   if(out.some(o=>angDiff(o.bearing,bearing)<o.halfW+halfW+(8/R0/DEG)))continue;
   const shade=Math.round(chord*depth*.8),p=polar(bearing,R0);
   out.push({id:'ovh-'+(i++),bearing,halfW:r3(halfW),bays,chord,depth,lip,curve,top:r1(lip+6+depth*.25),
    shade,x:p.x,z:p.z,ry:r3(-bearing*DEG),t:Math.round(chord*(depth+lip)*1.15*1.8)});}
  return out.sort((a,b)=>a.bearing-b.bearing).map((o,j)=>Object.assign(o,{id:'ovh-'+j}));})();

 /* ---------------------------------------------------------------- the village's people (lore 4a: about 700, mixed) */
 const PEOPLE={pop:700,household:5.5,groups:{
   smiths:{share:.45,what:'Bowl Dasri smith families who own the cutting rights'},
   haulers:{share:.38,what:'Free Dasri haulers and plate-runners'},
   buyers:{share:.04,what:'the Izani buyers\' house'},
   others:{share:.13,what:'charcoal-burners, water-carriers, the caravan trade'}},
  workShare:.5};
 const census=(function(){const C={pop:PEOPLE.pop,households:Math.ceil(PEOPLE.pop/PEOPLE.household),workers:Math.round(PEOPLE.pop*PEOPLE.workShare)};
  C.cutters=Math.round(C.workers*.45);C.smiths=Math.round(C.workers*.2);C.haulers=Math.round(C.workers*.2);C.other=C.workers-C.cutters-C.smiths-C.haulers;
  /* a forge works 6 (a master, two hands at the lance, two at the bellows, a boy at the quench); a cutting ground 10 */
  C.forges=Math.ceil(C.smiths/6);C.cutting=Math.ceil(C.cutters/10);
  C.homes={smith:Math.round(C.households*PEOPLE.groups.smiths.share),hauler:Math.round(C.households*PEOPLE.groups.haulers.share)};
  C.homes.other=C.households-C.homes.smith-C.homes.hauler-1;C.homes.buyers=1;
  return C;})();

 /* ---------------------------------------------------------------- three centuries of cutting
    The crater was found and the first families came down to it about 290 years ago. Cutters grew from about 10 to today's,
    linearly; a cutter frees 0.04 t of plate a working day (the composite yields to heat slowly) (260 a year) with heat and the saltpeter-fed charcoal. */
 const HIST={years:290,cutters0:10,perDay:.04,days:260};
 function history(){const h=HIST,c1=census.cutters,avg=(h.cutters0+c1)/2;const cut=Math.round(avg*h.perDay*h.days*h.years);
  return{years:h.years,cutters:[h.cutters0,c1],perYearNow:Math.round(c1*h.perDay*h.days),cut};}

 /* ---------------------------------------------------------------- every tonne in one place */
 const FATE={buried:.56,burned:.07};   /* the crushed core under the north wall; the share the entry and the blast took */
 function audit(){const T=TOOTH.t,H=history(),ovh=OVERHANGS.reduce((a,o)=>a+o.t,0);
  const buried=Math.round(T*FATE.buried),burned=Math.round(T*FATE.burned),floor=T-buried-burned-ovh-H.cut;
  const out={total:T,buried,burned,overhangs:ovh,cut:H.cut,floor,shares:{}};
  for(const k of['buried','burned','overhangs','cut','floor'])out.shares[k]=r3(out[k]/T);
  out.ok=floor>=0&&buried+burned+ovh+H.cut+floor===T;return out;}

 /* ---------------------------------------------------------------- the trade: a year's goods and the caravans
    Of the plate cut, 55% leaves as goods (the rest is offcut remelted with the next and slag); charcoal 2.5 kg a kg of goods,
    saltpeter 0.08 kg a kg of charcoal (Starfall, W1). Beds (godot/krator/CARGO.md): an Izani wagon 1,400 kg, a camel 160 kg,
    a mule 100 kg. Six goods in shares of the mass. */
 const GOODS={roofing:{share:.42,what:'roofing sheet, 2 x 1 m, 18 kg'},wire:{share:.12,what:'drawn wire in 10 kg coils'},
  blades:{share:.14,what:'blades and knives'},arrows:{share:.06,what:'arrowheads, 100 to the 1 kg bag'},
  shields:{share:.1,what:'shield faces'},rivets:{share:.16,what:'rivets and well bracing'}};
 const BEDS={wagon:1400,camel:160,mule:100},CARRY={wagon:.6,camel:.3,mule:.1};
 function trade(){const H=history(),goods=Math.round(H.perYearNow*.55*1000),out={goodsKg:goods,byGood:{},loads:{},charcoalKg:Math.round(goods*2.5)};
  out.saltpeterKg=Math.round(out.charcoalKg*.08);
  for(const k in GOODS)out.byGood[k]=Math.round(goods*GOODS[k].share);
  for(const b in BEDS)out.loads[b]=Math.ceil(goods*CARRY[b]/BEDS[b]);
  /* the Dust-Devils' share: blades and arrowheads sold north, never raided for (lore 4a) */
  out.dustDevilsKg=Math.round((out.byGood.blades+out.byGood.arrows)*.3);return out;}

 /* ---------------------------------------------------------------- the pieces
    openings: {at: 'door' | 'vent' | 'gate' | 'hatch', closer (one of CLOSERS; null is a void and fails the rule)} */
 const O=(at,closer)=>({at,closer});
 const PIECES={
  smith:{name:'a smith family\'s house: mudbrick round a court, roofed with the plate they cut, the shop on the court',w:14,d:12,h:5.2,
   block:{w:11,d:5.2},wallH:3.0,shopW:4.4,types:['dwelling-single','industry'],role:'smith',job:'smithing',door:{w:1.0,h:1.9},
   rooms:[{id:'hall',kind:'hall'},{id:'shop',kind:'workshop'}],openings:[O('door','plank'),O('door','plate'),O('vent','shutter'),O('vent','shutter')],
   materials:['brick.mud.coursed','metal.ancient.white']},
  hauler:{name:'a hauler\'s house: a Free Dasri wickiup sheathed in offcut plate scales, a hide door',w:7,d:7,h:3.4,R:2.7,rise:2.9,
   types:['dwelling-single'],role:'hauler',door:{w:1.0,h:1.8},rooms:[{id:'main',kind:'bedroom'}],openings:[O('door','hide'),O('vent','plate')],
   materials:['metal.ancient.white','leather.buckskin']},
  buyers:{name:'the Izani buyers\' house: a whitewashed store and counting room, the steelyard at the door',w:13,d:10,h:5.6,
   block:{w:11,d:6.4},wallH:3.4,types:['market','shop'],role:'buyers',job:'trading',door:{w:1.2,h:2.1},
   rooms:[{id:'store',kind:'store'},{id:'count',kind:'study'}],openings:[O('door','plank'),O('door','plank'),O('vent','grille'),O('vent','grille')],
   materials:['earth.adobe.pale','metal.ancient.white']},
  forge:{name:'the cutting forge: a charcoal hearth fed saltpeter through clay pipes, the bellows, the quench, under a plate lean-to',
   w:12,d:9,h:6,shed:{w:10,d:6,h:4.2},types:['industry'],role:'forge',job:'smithing',hazard:{kind:'fire',gap:15},openings:[],
   materials:['metal.ancient.white','brick.mud.coursed','bark.lava.charcoal']},
  cutting:{name:'the cutting ground: a plate on trestle frames, the lance trench, the slag heap, the offcuts sorted by size',w:18,d:12,h:3.2,
   types:['industry'],role:'cutting',job:'mining',hazard:{kind:'fire',gap:15},openings:[],materials:['metal.ancient.white','metal.ancient']},
  yard:{name:'the loading yard: plate sheet stacked on racks by the kilogram, an Izani wagon loaded to its bed',w:20,d:14,h:3.6,
   types:['industry','infrastructure'],role:'yard',job:'warehousing',openings:[O('gate','lattice')],materials:['metal.ancient.white','bark.mesquite']},
  well:{name:'the deep well: 62 m to the water, a plate canopy, the windlass and its mule track',w:10,d:10,h:5.4,depth:62,
   types:['infrastructure'],role:'water',openings:[O('hatch','plate')],materials:['metal.ancient.white','rock.granite.tor']},
  rib:{name:'the rib gate: two torn ring frames of the Tooth standing into each other over the road',w:34,d:10,h:24,section:{w:6,d:3},
   types:['infrastructure'],role:'gate',openings:[],materials:['metal.ancient','metal.ancient.white']},
  sealed:{name:'the sealed compartment: a bulkhead in the north wall, its hatch shut and chained, offerings at its foot',w:30,d:16,h:26,
   hatch:{r:2.2},types:['religious'],role:'sealed',openings:[O('hatch','hatch')],materials:['metal.ancient.white','metal.etched']},
  overhang:{name:'a hull plate leaning off the crater wall, a street of houses and forges in its shade',w:66,d:52,h:40,
   types:['dwelling-multi','industry'],role:'overhang',openings:[],materials:['metal.ancient.white','rock']}
 };
 const ids=Object.keys(PIECES);

 /* ---------------------------------------------------------------- rooms */
 function rect(x0,z0,x1,z1){return[[r3(x0),r3(z0)],[r3(x1),r3(z0)],[r3(x1),r3(z1)],[r3(x0),r3(z1)]];}
 function circ(r,n){const o=[];for(let i=0;i<n;i++){const a=i/n*TAU;o.push([r3(Math.sin(a)*r),r3(Math.cos(a)*r)]);}return o;}
 /* the smith's and the buyers' block: a row of two rooms at the back of the lot, doors on the court (+z) */
 function blockRooms(P){const B=P.block,x0=-B.w/2,z0=-P.d/2+.6,z1=z0+B.d,sw=P.shopW||B.w*.42,mid=x0+B.w-sw;
  const A=P.rooms[0],S=P.rooms[1],y=.1,h=P.wallH-.15;
  return[{id:A.id,kind:A.kind,poly:rect(x0+.3,z0+.3,mid-.15,z1-.3),y,h,level:0,doors:[{at:[r3((x0+mid)/2),r3(z1-.3)],w:P.door.w,swing:'in',to:'court'}]},
   {id:S.id,kind:S.kind,poly:rect(mid+.15,z0+.3,x0+B.w-.3,z1-.3),y,h,level:0,doors:[{at:[r3(mid+sw/2),r3(z1-.3)],w:P.door.w,swing:'in',to:'court'}]}];}
 function blockFrame(P){const B=P.block,z0=-P.d/2+.6;return{x0:-B.w/2,x1:B.w/2,z0,z1:z0+B.d,mid:-B.w/2+B.w-(P.shopW||B.w*.42)};}
 function item(id){const P=PIECES[id];if(!P||!P.rooms)return null;let rooms;
  if(id==='hauler'){const r=P.R-.55;rooms=[{id:'main',kind:'bedroom',poly:circ(r,14),y:.05,h:1.9,level:0,doors:[{at:[0,r3(r)],w:P.door.w,swing:'none',to:'street'}]}];}
  else rooms=blockRooms(P);
  return{key:'hlf-fix-'+id,name:'Hullfall '+P.name.split(':')[0],set:'hullfall',culture:'hullfall',wealth:id==='buyers'?.6:id==='smith'?.5:.3,
   types:P.types.slice(),residence:id!=='buyers',house:id!=='buyers',units:1,lot:[P.w,P.d],bodies:[],rooms};}

 /* ---------------------------------------------------------------- the rules */
 function openings(P){const o=[];for(const q of(P.openings||[]))if(!q.closer||CLOSERS.indexOf(q.closer)<0)o.push((P.name||'a piece').split(':')[0]+': a '+q.at+' with no closer (a black void)');return o;}
 function check(id){const P=PIECES[id],o=[];if(!P)return['unknown piece '+id];
  if(P.door&&(P.door.h<DOOR_H_MIN||P.door.w<DOOR_W_MIN))o.push(id+': door '+P.door.w+' x '+P.door.h+' too small');
  o.push(...openings(P));
  if(P.rooms&&!(P.openings||[]).some(q=>q.at==='door'))o.push(id+': rooms with no door in its openings');
  const it=item(id);if(it)for(const r of it.rooms)if(!r.doors.length)o.push(id+': room '+r.id+' has no door');
  if(P.block&&P.block.w>P.w-1)o.push(id+': the block does not fit its lot');
  if(id==='hauler'&&P.rise<P.door.h+.4)o.push('the hauler\'s house is too low over its door');
  return o;}

 /* ---------------------------------------------------------------- the village laid on the crater
    Under each overhang (in its frame: x along the wall, z out from it, the wall's foot at z = -depth/2): a row of smith houses
    along the back where the plate is highest, a forge or two, the haulers' houses toward the lip where the shade is lower but the
    sun cannot reach; a home needs 3.2 m under the plate over its lot. What the shade does not take stands on the floor in
    lanes off the market (a hauler household can always live under its own brush). On the floor: the market, the well, the yard,
    the buyers' house, the cutting grounds by the plate scatter. The rib gate on the Saltcross road; the sealed compartment at the
    north wall. */
 function plateY(o,z){/* the underside of overhang o above the point z (its frame), on the arc from the wall to the lip */
  const D=o.depth,t=Math.min(1,Math.max(0,(z+D/2)/D)),yTop=o.lip+6+D*.25;
  const yl=yTop+(o.lip-yTop)*t,sag=Math.min(D*D/(8*o.curve),D*.2);return yl+sag*4*t*(1-t);}
 function underFits(o,x,z,w,d,h){/* the lot's four corners all clear the plate by the house's height plus 0.6 m */
  for(const cz of[z-d/2,z+d/2])if(plateY(o,cz)<h+.6)return false;
  const e=.02;   /* the lots are stored to the centimetre */
  return Math.abs(x)+w/2<=o.chord/2-1+e&&z-d/2>=-o.depth/2+1-e&&z+d/2<=o.depth/2-.5+e;}
 /* what one overhang shelters, in its own frame: rows across the shade from the wall (smiths where the plate is highest, then the
    forges, then the haulers toward the lip), each lot clear of the plate; takes from want ({smith, hauler, forge}: counts left) */
 function fill(ov,want){const out=[],rows=[{id:'smith',gap:2},{id:'forge',gap:3},{id:'hauler',gap:1.5}];let z=-ov.depth/2+1;
  for(const rw of rows){const P=PIECES[rw.id];if(!want[rw.id])continue;const zc=z+P.d/2;
   if(zc+P.d/2>ov.depth/2-.5)break;
   let x=-ov.chord/2+1+P.w/2,n=0;
   while(want[rw.id]>0&&x+P.w/2<=ov.chord/2-1){if(underFits(ov,x,zc,P.w,P.d,P.h)){out.push({id:rw.id,lx:r2(x),lz:r2(zc)});want[rw.id]--;n++;}x+=P.w+rw.gap;}
   if(n)z+=P.d+4;}
  return out;}
 /* the overhang the kit draws as a piece: a two-bay plate of middling reach */
 const SAMPLE_OVH={id:'ovh-sample',bays:2,chord:50,depth:32,lip:8.5,curve:45,back:12};
 function village(o){o=o||{};const C=census,rec=[],want={smith:C.homes.smith,hauler:C.homes.hauler+C.homes.other,forge:C.forges};   /* the others live as the haulers do */
  const put=(id,x,z,ry,extra)=>{const P=PIECES[id];rec.push(Object.assign({id:id+'#'+rec.length,piece:id,x:r2(x),z:r2(z),ry:r3(ry),w:P.w,d:P.d,h:P.h},extra||{}));};
  const toWorld=(ov,lx,lz)=>{const c=Math.cos(ov.ry),s=Math.sin(ov.ry),zz=lz+ov.depth/2;   /* the wall's foot is at the overhang's point */
   return{x:ov.x+lx*c+zz*s,z:ov.z-lx*s+zz*c};};
  for(const ov of OVERHANGS)for(const f of fill(ov,want)){const p=toWorld(ov,f.lx,f.lz);put(f.id,p.x,p.z,ov.ry,{under:ov.id,lx:f.lx,lz:f.lz});}
  /* the floor: the market ring round the well at the crater's middle, the buyers' house and the yard on it; the cutting grounds
     out toward the core where the plate scatter lies; the rest of the homes in lanes south of the market */
  const W=CRATER.water.well;put('well',W.x,W.z,0);
  put('buyers',W.x-26,W.z-4,Math.PI/2);put('yard',W.x+28,W.z-2,-Math.PI/2);
  for(let i=0;i<C.cutting;i++){const a=(-50+i*100/Math.max(1,C.cutting-1))*DEG,p={x:Math.sin(a)*(R0-90),z:-Math.cos(a)*(R0-90)};put('cutting',p.x,p.z,a+Math.PI);}
  let lane=0,cx=-120;const left=()=>want.smith+want.hauler+want.forge;
  while(left()>0&&lane<12){const id=want.forge?'forge':want.smith?'smith':'hauler',P=PIECES[id];
   if(cx+P.w>120){lane++;cx=-120;continue;}put(id,cx+P.w/2,W.z+60+lane*22,lane%2?Math.PI:0,{floor:true});want[id]--;cx+=P.w+3;}
  const g=CRATER.roads[0],gp=polar(g.bearing,R0-20);put('rib',gp.x,gp.z,-g.bearing*DEG+Math.PI);
  const cp=polar(CRATER.core.bearing,R0-6);put('sealed',cp.x,cp.z,0);
  return{records:rec,census:C,under:rec.filter(r=>r.under).length,floor:rec.filter(r=>r.floor).length,
   unplaced:Object.keys(want).filter(k=>want[k]>0).map(k=>k+' '+want[k])};}
 function overlaps(recs){const o=[];for(let i=0;i<recs.length;i++)for(let j=i+1;j<recs.length;j++){const a=recs[i],b=recs[j];
  const ra=Math.hypot(a.w,a.d)/2,rb=Math.hypot(b.w,b.d)/2;if(Math.hypot(a.x-b.x,a.z-b.z)<(ra+rb)*.72)o.push(a.id+' x '+b.id);}return o;}

 /* ---------------------------------------------------------------- the loading yard (CARGO.md: bounded by its racks and its bed) */
 const YARD={sheetKg:18,rack:{n:4,capKg:2400,sheetsPer:120},wagon:{bedKg:1400,bedM:[3.6,1.6]},stacks:[110,96,120,64]};
 function yard(Y){Y=Y||YARD;const e=[];Y.stacks.forEach((n,i)=>{if(n>Y.rack.sheetsPer)e.push('stack '+i+' over its rack ('+n+' sheets)');
   if(n*Y.sheetKg>Y.rack.capKg)e.push('stack '+i+' '+n*Y.sheetKg+' kg over '+Y.rack.capKg);});
  const load=Math.floor(Y.wagon.bedKg/Y.sheetKg);
  return{ok:!e.length&&Y.stacks.length<=Y.rack.n,errors:e,stockKg:Y.stacks.reduce((a,n)=>a+n*Y.sheetKg,0),wagonSheets:load,wagonKg:load*Y.sheetKg};}

 return{STATION,TOOTH,CRATER,OVERHANGS,PEOPLE,census,HIST,history,FATE,audit,GOODS,BEDS,trade,PIECES,ids,item,check,openings,
  village,fill,SAMPLE_OVH,overlaps,plateY,underFits,YARD,yard,polar,DOOR_H_MIN,DOOR_W_MIN,CLOSERS,blockFrame,R0};
})();
