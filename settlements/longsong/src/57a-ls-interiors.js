// ================================================================= LONGSONG — the interiors (the data): every room's pieces
// [web] ROOMS.md step 3 (PLAN.md P4): each record of 40c-ls-rooms.js furnished on kits/interiors (KratorInteriors: ROOM()
// and the placer, over the catalog's runtime adapter) from the catalog's Xanadu sets, the Order's own set (Yuni's, harvested
// into the catalog: the bookcases, the reading tables, the lecterns, the pupils' desks) and the generic goods. FURNITURE.md
// is the manifest; the pieces it marked NEW are in kits/catalog/krator-master-furniture-xanadu.js since 2026-10-19.
//
// A room's pieces come from two hands, both data:
//   the LAYOUT (LAYOUTS below, by the record's `layout`): what the Order arranges itself and a placer would not: the
//     Assembly Hall's ring of skylight columns and its rows of cushions facing the throne, the founders' chortens, the
//     archive's ranks of racks, the pupils' desks before the board, the council's round table. Each piece is set first
//     and handed to the placer as a fixture, so nothing is put on it or in its way;
//   the PLACER (furnishRoom, under the programmes in KINDS: a room kind's required and optional pieces, the catalog kinds
//     whose pieces it may take): the rest, against the walls, round the tables, on the tops, each piece reachable from
//     every door.
// The record (LSIX.record(id)): {pieces: [{id, key, v, seed, x, y, z, ry, need, by}], lights, report}. It comes from the
// BAKE (57b-ls-interiors-bake.js, which build.py writes from interiors-bake.json; bake_interiors.py makes that file from
// a loaded page) when the bake holds the room unchanged: the kit hash (the catalog and interiors bundle, 40c and this
// file) and the room's own fingerprint (its outline, doors, kind, tier, layout). Else it is computed here when the room
// is first wanted (87 asks, a storey at a time). Nothing here draws or reads the screen; ?interiors=0 turns it off.
(function(){'use strict';
const IX=KratorInteriors,KF=KratorFurniture,RM=LS.ROOMS;
// the Order's house: Xanadu's sets first, then the Order's own, the abyss's, the plain goods every chain ends in
IX.CULTURE_FAMILY.xanadu=['order','eastabyss','generic'];
IX.CULTURE_FAMILY.order=['xanadu','eastabyss','generic'];
const SEATS=IX.SEAT_TYPES,ITEM=IX.ITEM_ROLES,FOOD=IX.FOOD_ROLES,SURF=IX.SURFACE_GROUP,PI=Math.PI;
const LSIX=window.LSIX={on:!/[?&](interiors|furniture)=0\b/.test(location.search),rec:{},kit:null,bake:null,bakeState:'none',
 fromBake:0,computed:0,ms:0,fails:[],layoutOnly:{}};
LSIX.adapter=IX.runtimeAdapter(KF,KF.batch({indexed:true}));        // furnishing only: this adapter never builds
{const l0=LSIX.adapter.lights;LSIX.adapter.lights=(key,v)=>l0(key,v,{seed:1,wealth:.5});}

// ---------------------------------------------------------------- the room kinds: the catalog kinds each may draw on, and its programme
const D2=[{types:['lamp'],max:2},{types:['banner','art'],max:2}];
const K=(alias,require,optional,extra)=>({alias,prog:{require:require||[],optional:(optional||[]).concat([SURF]),extra:extra==null?6:extra}});
const KINDS={
 'corridor':     K(['hall','antechamber'],[],[{types:['bench'],max:3},{types:['banner','art'],max:5},{types:['lamp'],max:4},{types:['planter'],max:2},{types:['rug'],max:2}],8),
 'ls-cell':      K(['bedroom'],[{need:'bed',types:['bed'],n:1},{need:'chest',types:['storage'],roles:ITEM,n:1}],[{types:['lamp'],max:2},{types:['shelf'],max:2},{types:['desk','table'],max:1},{types:SEATS,max:1},{types:['rug'],max:2},{types:['banner','art'],max:2}],3),
 'ls-pillars':   K(['hall','shrine'],[],[{types:['bench'],max:6},{types:['board'],max:2},{types:['lamp'],max:10},{types:['banner'],max:10},{types:['art','statue'],max:4},{types:['rug'],max:4},{types:['planter'],max:4}],4),
 'ls-keepers':   K(['hall','study'],[{need:'table',types:['table'],n:1},{need:'seats',types:SEATS,n:2},{need:'board',types:['board'],n:1}],[{types:['shelf','storage'],max:5},{types:['desk'],max:2},{types:['rug'],max:2},{types:['banner','art'],max:3},{types:['lamp'],max:3}],4),
 'ls-workshop':  K(['workshop','smithy'],[{need:'benches',types:['workstation'],n:3}],[{types:['workstation','table'],max:5},{types:['rack','storage','shelf','stack'],max:8},{types:SEATS,max:3},{types:['lamp'],max:4}],4),
 'ls-store':     K(['store','kitchen'],[{need:'stores',types:['storage','shelf','stack'],n:3}],[{types:['storage','shelf','stack','rack','vessel'],max:16},{types:['table','workstation'],max:2},{types:['ladder'],max:2},{types:['lamp'],max:3}],2.5),
 'ls-cistern':   K(['store'],[{need:'jars',types:['storage','vessel'],n:2}],[{types:['storage','vessel','rack'],max:8},{types:['bench'],max:2},{types:['lamp'],max:2}],4),
 'ls-guard':     K(['barracks','hall'],[{need:'table',types:['table'],n:1},{need:'seats',types:SEATS,n:2},{need:'rack',types:['rack','weapon'],n:1}],[{types:['bed'],max:4},{types:['storage','shelf'],max:3},{types:['rack','weapon'],max:3},{types:['rug'],max:2},{types:['lamp'],max:2},{types:['banner'],max:2}],4),
 'ls-gate':      K(['hall','study','antechamber'],[{need:'threshold desk',types:['desk'],n:1},{need:'seat',types:['chair'],n:1}],[{types:['bench'],max:4},{types:['shelf','storage'],max:3},{types:['rack','weapon'],max:2},{types:['rug'],max:2},{types:['banner','art'],max:4},{types:['lamp'],max:3}],4),
 'ls-drill':     K(['hall','barracks','school'],[{need:'mats and staves',types:['rack','weapon'],n:2}],[{types:['rug'],max:8},{types:['rack','weapon'],max:5},{types:['bench'],max:4},{types:['banner','art'],max:4},{types:['lamp'],max:3}],4),
 'ls-master':    K(['study','bedroom'],[{need:'desk',types:['desk'],n:1},{need:'seat',types:['chair'],n:1},{need:'record',types:['shelf','storage'],n:1}],[{types:['bed'],max:1},{types:['shelf','storage'],max:3},{types:['table'],max:1},{types:['lamp'],max:2},{types:['rug'],max:2},{types:['screen'],max:1},{types:['art','banner'],max:2},{types:['planter'],max:1}],3.5),
 'ls-arrival':   K(['hall','antechamber'],[{need:'shoe racks',types:['rack'],n:2},{need:'welcome board',types:['board'],n:1}],[{types:['bench'],max:5},{types:['table'],max:1},{types:['rug'],max:3},{types:['lamp'],max:3},{types:['banner','art'],max:4},{types:['planter'],max:3}],4),
 'ls-servants':  K(['hall','tavern'],[{need:'tables',types:['table'],n:2},{need:'seats',types:SEATS,n:4}],[{types:['table'],max:3},{types:SEATS,max:6},{types:['storage','shelf','rack'],max:5},{types:['stove'],max:1},{types:['rug'],max:2},{types:['lamp'],max:3}],4),
 'ls-infirmary': K(['bedroom','dormitory'],[{need:'beds',types:['bed'],n:4},{need:'dispensary',types:['storage','shelf'],n:1}],[{types:['bed'],max:8},{types:['table','desk'],max:2},{types:['chair','bench'],max:4},{types:['shelf','storage'],max:4},{types:['screen'],max:3},{types:['rug'],max:2},{types:['lamp'],max:3}],3.5),
 'ls-bath':      K(['kitchen','hall'],[{need:'copper',types:['stove'],n:1}],[{types:['bench'],max:5},{types:['vessel','storage','shelf'],max:5},{types:['rack'],max:3},{types:['screen'],max:2},{types:['lamp'],max:2}],4),
 'ls-laundry':   K(['kitchen','workshop','store'],[{need:'copper',types:['stove'],n:1}],[{types:['rack'],max:5},{types:['storage','vessel','shelf'],max:5},{types:['table','workstation'],max:2},{types:['bench'],max:2},{types:['lamp'],max:2}],4),
 'ls-lecture':   K(['school','hall'],[],[{types:['banner','art'],max:6},{types:['shelf','storage'],max:4},{types:['planter'],max:2},{types:['rug'],max:2},{types:['lamp'],max:4}],6),
 'ls-study':     K(['study','library'],[{need:'desks',types:['desk'],n:2},{need:'shelves',types:['shelf'],n:2}],[{types:['desk'],max:3},{types:['chair'],max:5},{types:['shelf','storage'],max:6},{types:['table'],max:2},{types:['rug'],max:2},{types:['lamp'],max:3},{types:['banner','art'],max:3},{types:['planter'],max:1}],4),
 'ls-stair':     K(['hall','antechamber'],[],[{types:['bench'],max:2},{types:['storage','shelf'],max:2},{types:['lamp'],max:2},{types:['banner','art'],max:3},{types:['planter'],max:1}],8),
 'ls-court':     K(['court','yard'],[],[],40),
 'ls-assembly':  K(['shrine','hall'],[],[{types:['banner'],max:12},{types:['lamp'],max:8},{types:['planter'],max:6},{types:['statue','art'],max:4}],12),
 'ls-guests':    K(['bedroom','hall'],[{need:'beds',types:['bed'],n:3},{need:'chests',types:['storage'],roles:ITEM,n:2}],[{types:['bed'],max:4},{types:['table','desk'],max:3},{types:SEATS,max:5},{types:['shelf','storage'],max:4},{types:['rug'],max:3},{types:['screen'],max:3},{types:['lamp'],max:3},{types:['art','banner'],max:3},{types:['planter'],max:2}],4),
 'ls-welcome':   K(['antechamber','hall'],[{need:'guests\' seats',types:['seating','chair'],n:3},{need:'tea table',types:['table'],n:1},{need:'gift shelves',types:['shelf'],n:2}],[{types:['seating','chair','bench'],max:6},{types:['table'],max:2},{types:['shelf','storage'],max:4},{types:['rug'],max:3},{types:['planter'],max:3},{types:['screen'],max:2},{types:['lamp'],max:3},{types:['art','banner'],max:4}],4),
 'ls-tea':       K(['kitchen','store'],[{need:'tea copper',types:['stove'],n:1},{need:'stores',types:['storage','vessel','stack'],roles:FOOD,n:2}],[{types:['counter','workstation'],max:2},{types:['shelf','storage','vessel'],max:6},{types:['table'],max:2},{types:SEATS,max:3},{types:['lamp'],max:2}],3.5),
 'ls-refectory': K(['hall','tavern'],[],[{types:['banner','art'],max:8},{types:['shelf','storage'],max:4},{types:['lamp'],max:6}],10),
 'ls-kitchen':   K(['kitchen'],[{need:'hearth',types:['stove'],n:1},{need:'food',types:['storage','vessel','stack'],roles:FOOD,n:2}],[{types:['storage','shelf','rack','stack','vessel'],max:10},{types:['table','counter'],max:4},{types:['workstation'],max:3},{types:SEATS,max:2},{types:['lamp'],max:3}],3.5),
 'ls-testimony': K(['hall','study'],[],[{types:['rug'],max:3},{types:['banner','art'],max:6},{types:['planter'],max:3},{types:['lamp'],max:4},{types:['shelf','storage'],max:5}],5),
 'ls-gallery':   K(['hall','antechamber'],[],[{types:['art','banner'],max:6},{types:['bench','seating'],max:4},{types:['shelf','storage'],max:3},{types:['planter'],max:3},{types:['lamp'],max:4},{types:['rug'],max:3}],5),
 'ls-library':   K(['library','study'],[{need:'bookcases',types:['shelf'],n:4},{need:'reading tables',types:['table','desk'],n:2}],[{types:['shelf'],max:10},{types:['desk','table','ladder','statue'],max:5},{types:SEATS,max:6},{types:['rug'],max:3},{types:['banner','art'],max:4},{types:['lamp'],max:4}],4),
 'ls-scriptorium':K(['study','library'],[],[{types:['shelf','storage'],max:6},{types:['board'],max:2},{types:['rug'],max:2},{types:['lamp'],max:4}],6),
 'ls-restoration':K(['workshop','study','store'],[{need:'benches',types:['workstation','table'],n:3},{need:'relic cases',types:['storage'],n:3}],[{types:['storage'],max:6},{types:['shelf','rack'],max:6},{types:['workstation','table'],max:3},{types:['chair'],max:5},{types:['lamp'],max:5}],4),
 'ls-cold':      K(['store'],[{need:'insulated chests',types:['storage'],n:4}],[{types:['storage','vessel','stack'],max:14},{types:['shelf','rack'],max:6},{types:['table'],max:1},{types:['lamp'],max:2}],2.5),
 'ls-bindery':   K(['workshop','store'],[{need:'presses',types:['workstation'],n:2},{need:'shelves',types:['shelf'],n:2}],[{types:['workstation','table'],max:5},{types:['chair'],max:4},{types:['shelf','storage','rack'],max:6},{types:['lamp'],max:3}],4),
 'ls-loggia':    K(['court','yard','hall'],[{need:'benches',types:['bench'],n:3}],[{types:['planter'],max:6},{types:['bench'],max:5},{types:['lamp'],max:3}],6),
 'ls-vestibule': K(['antechamber','hall'],[],[{types:['bench','seating'],max:4},{types:['screen'],max:2},{types:['statue'],max:2},{types:['shelf','storage'],max:2},{types:['art','banner'],max:5},{types:['lamp'],max:4},{types:['planter'],max:3},{types:['rug'],max:2}],4),
 'ls-kora':      K(['shrine','hall'],[],[{types:['art','banner'],max:6},{types:['bench'],max:2},{types:['planter'],max:2},{types:['lamp'],max:4}],7),
 'ls-founders':  K(['shrine','hall'],[],[{types:['banner'],max:10},{types:['lamp'],max:8},{types:['rug'],max:4},{types:['planter'],max:4}],10),
 'ls-chapel':    K(['shrine','hall'],[],[{types:['rug'],max:2},{types:['banner','art'],max:3},{types:['bench','seating'],max:2},{types:['lamp'],max:2},{types:['planter'],max:2}],8),
 'ls-lamps':     K(['shrine','hall','workshop'],[{need:'the tender\'s bench',types:['workstation','table'],n:1},{need:'butter',types:['storage'],roles:FOOD,n:2}],[{types:['storage','shelf'],max:4},{types:['lamp'],max:3}],7),
 'ls-catalogue': K(['library','study'],[{need:'desks',types:['desk'],n:3},{need:'seats',types:['chair'],n:3}],[{types:['desk','table'],max:4},{types:['chair'],max:4},{types:['shelf'],max:4},{types:['rug'],max:2},{types:['lamp'],max:4},{types:['planter'],max:2}],5),
 'ls-archivist': K(['study','library'],[{need:'desk',types:['desk'],n:1},{need:'seat',types:['chair'],n:1},{need:'the seals',types:['storage'],roles:ITEM,n:1},{need:'shelves',types:['shelf'],n:2},{need:'board',types:['board'],n:1}],[{types:['shelf','storage'],max:4},{types:['rug'],max:2},{types:['art','banner'],max:2},{types:['lamp'],max:3},{types:['chair'],max:2}],4),
 'ls-stacks':    K(['library','study'],[],[{types:['desk'],max:5},{types:['chair'],max:5},{types:['ladder'],max:3},{types:['lamp'],max:6}],16),
 'ls-maproom':   K(['study','library'],[],[{types:['shelf','storage'],max:6},{types:['desk'],max:2},{types:['chair'],max:3},{types:['statue'],max:2},{types:['art','banner'],max:5},{types:['rug'],max:2},{types:['lamp'],max:4},{types:['planter'],max:2}],4),
 'ls-stillness': K(['shrine'],[],[],100),
 'ls-antechamber':K(['antechamber','hall'],[{need:'seats',types:['seating','chair'],n:3}],[{types:['seating','chair','bench'],max:6},{types:['table'],max:2},{types:['shelf','storage'],max:3},{types:['rug'],max:3},{types:['art','banner'],max:4},{types:['planter'],max:3},{types:['lamp'],max:3},{types:['screen'],max:2}],4),
 'ls-abbot-study':K(['study','library'],[{need:'desk',types:['desk'],n:1},{need:'seat',types:['chair'],n:1},{need:'bookcases',types:['shelf'],n:3},{need:'cabinet',types:['storage'],n:2}],[{types:['shelf','storage'],max:4},{types:['table'],max:1},{types:SEATS,max:2},{types:['rug'],max:3},{types:['art','banner'],max:4},{types:['planter'],max:2},{types:['lamp'],max:3},{types:['statue'],max:1}],4),
 'ls-abbot-bed': K(['bedroom'],[{need:'bed',types:['bed'],n:1},{need:'chest',types:['storage'],roles:ITEM,n:1}],[{types:['storage','shelf'],max:3},{types:['desk','table'],max:1},{types:['screen'],max:2},{types:['rug'],max:3},{types:['lamp'],max:3},{types:['art','banner'],max:3},{types:['seating'],max:2},{types:['planter'],max:1}],4),
 'ls-council':   K(['hall','study'],[],[{types:['shelf'],max:4},{types:['storage'],max:4},{types:['rug'],max:2},{types:['art','banner'],max:6},{types:['lamp'],max:4},{types:['planter'],max:3}],5),
 'ls-clerks':    K(['study','library'],[{need:'desks',types:['desk'],n:3},{need:'seats',types:['chair'],n:3},{need:'bookcases',types:['shelf'],n:2}],[{types:['desk'],max:2},{types:['chair'],max:2},{types:['board'],max:2},{types:['shelf','storage'],max:5},{types:['rug'],max:2},{types:['lamp'],max:3}],4),
 'ls-chronicle': K(['library','hall'],[],[{types:['shelf'],max:8},{types:['banner'],max:8},{types:['lamp'],max:6}],10),
 'ls-hours':     K(['study','hall'],[],[{types:['desk','table'],max:2},{types:['chair'],max:2},{types:['board'],max:2},{types:['shelf','storage'],max:3},{types:['rug'],max:2},{types:['banner','art'],max:3},{types:['lamp'],max:3}],5),
 'ls-observatory':K(['study','library'],[],[{types:['desk','table'],max:2},{types:['chair'],max:2},{types:['shelf','storage'],max:3},{types:['board'],max:2},{types:['rug'],max:1},{types:['lamp'],max:2}],5),
 'ls-watch':     K(['study','workshop'],[],[{types:['desk','table'],max:2},{types:['chair'],max:2},{types:['shelf','storage'],max:2},{types:['lamp'],max:2}],6),
 'ls-roofwalk':  K(['court','yard'],[],[{types:['bench'],max:4},{types:['planter'],max:4}],20),
 // the depths (2026-10-20: placed by the placer, no longer by hand in 66): only the pieces made for them (the catalog's
 // `rooms`: vault, quiet cell, unmaking), round what 66 builds into the rooms (40c hands it over as fixtures)
 'lv-closed':    K(['vault'],[{need:'sealed crates',types:['storage'],n:12}],[{types:['storage'],max:10}],2),
 'lv-open':      K(['vault','archive'],[],[{types:['storage'],max:8}],8),
 'lv-quiet':     K(['quiet cell'],[{need:'lead cases',types:['storage'],n:3}],[],6),
 // the Unmaking Room: the furnace, and along its walls what waits to be unmade (the vault's sealed crates and lead cases)
 'lv-unmaking':  K(['unmaking','vault'],[{need:'the furnace',types:['stove'],n:1}],[{types:['storage'],max:5}],8),
 'lv-cistern':   K(['store','vault'],[{need:'jars',types:['storage','vessel'],n:2}],[{types:['storage','vessel'],max:4}],6)};
for(const k in KINDS){IX.PROGRAMS[k]=KINDS[k].prog;IX.KIND_ALIAS[k]=KINDS[k].alias;}
LSIX.KINDS=KINDS;

// ---------------------------------------------------------------- the layouts: what the Order arranges itself (world poses)
// a piece: [key, variant, x, z, ry]; ry turns its front to (sin ry, cos ry); a wall piece's back is local -z
const P=(key,v,x,z,ry)=>({key,v,x,z,ry:ry||0});
// along a wall of a box room, every `step` m, the front facing in, keeping `gap` m from the corners and 1.4 m from a door
function alongWalls(r,key,v,step,sides,gap,d){const out=[],dm=d==null?.25:d,g=gap==null?1:gap;
 const clear=(x,z)=>!r.doors.some(o=>Math.hypot(o.x-x,o.z-z)<(o.w==null?1.2:o.w)/2+1.4);
 for(const s of sides){const horiz=s==='n'||s==='s',a0=horiz?r.x0:r.z0,a1=horiz?r.x1:r.z1,n=Math.floor((a1-a0-2*g)/step);
  for(let i=0;i<n;i++){const u=a0+g+(i+.5)*(a1-a0-2*g)/n;let x,z,ry;
   if(s==='n'){x=u;z=r.z0+dm;ry=0;}else if(s==='s'){x=u;z=r.z1-dm;ry=PI;}else if(s==='w'){x=r.x0+dm;z=u;ry=PI/2;}else{x=r.x1-dm;z=u;ry=-PI/2;}
   if(clear(x,z))out.push(P(key,v,x,z,ry));}}
 return out;}
// drying racks (variant v) in ranks: columns 6 m apart across the room, a rack every 3.6 m down it (its long side along
// z), clear of the doors' aisles by 3 m and of the walls by 1.6 m; `o` narrows the band (x0, x1, z0, z1)
function racks(r,v,o){o=o||{};const x0=o.x0==null?r.x0:o.x0,x1=o.x1==null?r.x1:o.x1,z0=o.z0==null?r.z0:o.z0,z1=o.z1==null?r.z1:o.z1,out=[],nc=Math.max(1,Math.floor((x1-x0-3.2)/6)+1);
 for(let c=0;c<nc;c++){const x=nc===1?(x0+x1)/2:x0+1.6+c*(x1-x0-3.2)/(nc-1);
  for(let z=z0+2.6;z<=z1-2.6;z+=3.6)out.push(P('xanadu_common_drying_rack',v,x,z,PI/2));}
 return out.filter(p=>!r.doors.some(d=>Math.abs(d.x-p.x)<3.4&&Math.abs(d.z-p.z)<3.4||(Math.abs(d.x-r.x0)<.1||Math.abs(d.x-r.x1)<.1?Math.abs(d.z-p.z)<1.8:Math.abs(d.x-p.x)<1.8)));}
const LAYOUTS={
 // the forty painted columns of the Hall of Pillars: two rows of twenty (drawn by 87 as the room's own columns)
 pillars(r){r.columns=[];for(const z of [r.z0+2,r.z1-2])for(let i=0;i<20;i++)r.columns.push([-41.8+i*4.4,z]);return [];},
 // the pupils' bench-desks in rows before the writing board, the master's chair beside it
 lecture(r){const out=[],xc=(r.x0+r.x1)/2;out.push(P('yuni_order_writing_board',0,xc,r.z0+.6,0),P('yuni_order_master_chair',0,xc+2.4,r.z0+2,0));
  for(let z=r.z0+5;z<r.z1-2;z+=2.3)for(let x=r.x0+2.6;x<r.x1-2.4;x+=3.2)out.push(P('yuni_order_pupil_desk',0,x,z,0));return out;},
 // the Assembly: the twelve skylight columns on a ring under the lantern, the abbot's throne and the register's great book
 // at the south, the rows of cushions (four to a platform) facing them across an aisle from the porch
 assembly(r){const C=r.circle,out=[];for(let k=0;k<12;k++){const a=(k+.5)/12*PI*2;out.push(P('xanadu_common_skylight_column',0,C.x+Math.cos(a)*7.4,C.z+Math.sin(a)*7.4,0));}
  out.push(P('xanadu_court_throne',0,C.x,C.z+C.r-1.6,PI),P('yuni_order_lectern',0,C.x+2.6,C.z+C.r-3.2,PI),P('xanadu_court_altar',0,C.x,C.z+C.r-.5,PI));
  const cols=out.slice(0,12);let row=0;
  for(let z=C.z-C.r+3.2;z<C.z+C.r-4.6;z+=1.75,row++)for(const s of [-1,1])for(let k=0;k<4;k++){const x=C.x+s*(1.4+1.65+k*3.35),z0=z;
   const ok=[[-1.65,-.5],[1.65,-.5],[-1.65,.5],[1.65,.5]].every(([dx,dz])=>Math.hypot(x+dx-C.x,z0+dz-C.z)<C.r-.6)&&cols.every(c=>Math.abs(c.x-x)>2.3||Math.abs(c.z-z0)>1.25);
   if(ok)out.push(P('xanadu_common_meditation_cushion',row%2,x,z0,PI));}
  return out;},
 // the Debate Court: the examiner's dais at the court's head, before the Assembly's porch, facing the clapping ground;
 // Xanadu timber benches and planters set cleanly inside the open courtyard clear of the curved brick arcade piers
 debate(r){const xc=(r.x0+r.x1)/2,zc=(r.z0+r.z1)/2,out=[P('xanadu_common_debate_dais',0,xc,r.z1-2,PI)];
  for(const s of [-1,1]){const bx=s<0?r.x0+1.4:r.x1-1.4,ry=s<0?PI/2:-PI/2;
   out.push(P('xanadu_common_bench',0,bx,zc-5,ry),P('xanadu_common_bench',0,bx,zc+5,ry),P('xanadu_common_planter',s<0?0:1,bx,zc,ry));}
  return out;},
 // the refectory: lines of low tables down the hall, a platform of cushions either side of each
 refectory(r){const out=[];for(let x=r.x0+3.4;x<r.x1-2.5;x+=5.2){for(let z=r.z0+2.6;z<r.z1-2;z+=1.05)out.push(P('xanadu_common_low_table',0,x,z,PI/2));
  for(let z=r.z0+4.2;z<r.z1-3;z+=3.35){out.push(P('xanadu_common_meditation_cushion',0,x-1.05,z,PI/2),P('xanadu_common_meditation_cushion',0,x+1.05,z,-PI/2));}}return out;},
 // the kitchen: the great tea coppers along its back wall
 kitchen(r){return [0,1,2].map(i=>P('xanadu_common_tea_copper',0,r.x1-.7,r.z0+5+i*4,-PI/2));},
 // Testimony: the evidence table, the witness's chair before the three scribes' desks (seen, said, inferred) on the north wall
 testimony(r){const xc=(r.x0+r.x1)/2,out=[P('xanadu_court_table',0,xc,r.z0+4.4,0),P('xanadu_common_chair',0,xc,r.z0+5.8,PI)];
  [-3,0,3].forEach(dx=>out.push(P('xanadu_court_desk',0,xc+dx,r.z0+.4,0),P('xanadu_common_chair',0,xc+dx,r.z0+1.5,PI)));return out;},
 // the scriptorium: desks along both long walls, a scribe's chair at each
 scriptorium(r){const out=[];for(let x=r.x0+1.6;x<r.x1-1.2;x+=2.2){out.push(P('xanadu_common_desk',0,x,r.z0+.36,0),P('xanadu_common_chair',0,x,r.z0+1.35,PI),
  P('xanadu_common_desk',0,x,r.z1-.36,PI),P('xanadu_common_chair',0,x,r.z1-1.35,0));}return out.filter(p=>!r.doors.some(d=>Math.hypot(d.x-p.x,d.z-p.z)<2.2));},
 // the inner kora: prayer wheels down its outer wall, between the doors
 kora(r){const side=r.id.slice(-1)==='n'?'n':r.id.slice(-1)==='s'?'s':r.id.slice(-1)==='w'?'w':'e';return alongWalls(r,'xanadu_common_prayer_wheels',0,2.5,[side],1.2,.22);},
 // the Founders: five chortens along the south wall, two down each side, the altar before the middle one, the relics in
 // their cases either side of it, racks of butter lamps along the north wall either side of the door
 founders(r){const xc=(r.x0+r.x1)/2,zs=r.z1-2.2,out=[];[-16,-8,0,8,16].forEach((dx,i)=>out.push(P('xanadu_court_chorten',i%2,xc+dx,zs,PI)));
  for(const s of [-1,1])for(const z of [r.z0+10,r.z0+18])out.push(P('xanadu_court_chorten',1,s<0?r.x0+2.2:r.x1-2.2,z,s<0?PI/2:-PI/2));
  out.push(P('xanadu_court_altar',0,xc,zs-2.6,PI),P('xanadu_common_relic_case',1,xc-4,zs-3,PI),P('xanadu_common_relic_case',1,xc+4,zs-3,PI));
  for(const s of [-1,1])for(let i=0;i<5;i++)out.push(P('xanadu_common_butter_lamp_rack',i%2,xc+s*(5+i*3.4),r.z0+.25,0));return out;},
 // the Chapel of the Lost Monastery: one lamp, and the names
 chapel(r){const zc=(r.z0+r.z1)/2;return [P('xanadu_common_lamp',0,(r.x0+r.x1)/2,zc,0)].concat([-3.5,0,3.5].map(dz=>P('xanadu_court_name_wall',0,r.x0+.12,zc+dz,PI/2)));},
 // the Lamp Hall: racks round the walls and two ranks back to back down the middle
 lamps(r){const out=alongWalls(r,'xanadu_common_butter_lamp_rack',0,2.1,['n','s','w','e'],1.4,.24),xc=(r.x0+r.x1)/2;
  for(let z=r.z0+5;z<r.z1-4;z+=2.1){out.push(P('xanadu_common_butter_lamp_rack',1,xc-.24,z,-PI/2),P('xanadu_common_butter_lamp_rack',1,xc+.24,z,PI/2));}return out;},
 // the Catalogue: card cabinets down both long walls
 catalogue(r){return alongWalls(r,'xanadu_court_card_cabinet',r.tier>=3?1:0,1.5,['w','e'],1.2,.29);},
 // the stacks: ranks of racks back to back, aisles between, a cross aisle every third of the length, clear of the doors
 stacks(r){const out=[],zs=[r.z0+3,r.z1-3],third=(zs[1]-zs[0])/3;
  for(let x=r.x0+3.4,j=0;x<r.x1-3;x+=4.6,j++){if(r.doors.some(d=>Math.abs(d.x-x)<3.6&&(Math.abs(d.x-r.x0)<.1||Math.abs(d.x-r.x1)<.1)))continue;
   for(let t=0;t<3;t++)for(let z=zs[0]+t*third+1;z+1.6<=zs[0]+(t+1)*third-.6;z+=1.65){const key=j%3===2?'xanadu_common_bookcase':'xanadu_common_scroll_rack';
    out.push(P(key,(j+t)%2,x-.26,z+.8,-PI/2),P(key,(j+t+1)%2,x+.26,z+.8,PI/2));}}
  return out.filter(p=>!r.doors.some(d=>Math.hypot(d.x-p.x,d.z-p.z)<3.2));},
 // the Library's reading rooms: the Order's reading tables down the middle, a reading lamp's worth apart
 reading(r){const out=[],alongX=(r.x1-r.x0)>=(r.z1-r.z0),L=alongX?r.x1-r.x0:r.z1-r.z0,n=Math.max(1,Math.floor((L-6)/7));
  for(let i=0;i<n;i++){const u=(alongX?r.x0:r.z0)+3+(i+.5)*(L-6)/n;out.push(P('yuni_order_reading_table',0,alongX?u:(r.x0+r.x1)/2,alongX?(r.z0+r.z1)/2:u,alongX?0:PI/2));}
  return out.filter(p=>!r.doors.some(d=>Math.hypot(d.x-p.x,d.z-p.z)<3));},
 // the Map Room: the great map table of Krator in the middle
 map(r){return [P('xanadu_court_map_table',0,(r.x0+r.x1)/2,(r.z0+r.z1)/2,0)];},
 // the Room of Slow Water: the basin (87 draws it) and a ring of cushions round it, each facing the held water; no more
 slowwater(r){const xm=(r.x0+r.x1)/2,zm=(r.z0+r.z1)/2,rad=Math.min(3.5,Math.min(r.x1-r.x0,r.z1-r.z0)-2.8)/2+1.5,out=[];
  for(let k=0;k<8;k++){const a=(k+.5)*PI/4,x=xm+Math.cos(a)*rad,z=zm+Math.sin(a)*rad;out.push(P('xanadu_common_meditation_cushion',2,x,z,Math.atan2(xm-x,zm-z)+PI));}
  return out.filter(p=>!r.doors.some(d=>Math.hypot(d.x-p.x,d.z-p.z)<1.6));},
 // the Hall of Stillness: an empty floor, one cushion
 stillness(r){return [P('xanadu_common_meditation_cushion',2,(r.x0+r.x1)/2,(r.z0+r.z1)/2+2,PI)];},
 // the Council: the round table, eleven chairs and the twelfth place left empty
 council(r){const xc=(r.x0+r.x1)/2,zc=(r.z0+r.z1)/2,out=[P('xanadu_court_council_table',0,xc,zc,0)];
  for(let k=0;k<11;k++){const a=k*PI*2/12;out.push(P('xanadu_common_chair',0,xc+Math.cos(a)*2.75,zc+Math.sin(a)*2.75,Math.atan2(-Math.cos(a),-Math.sin(a))));}return out;},
 // the Chronicle Hall: the Chronicle on its stand at the north end, the chroniclers' desks in rows facing it
 chronicle(r){const xc=(r.x0+r.x1)/2,out=[P('yuni_order_lectern',0,xc,r.z0+4,0),P('xanadu_court_carpet',0,xc,r.z0+4,0)];
  for(let z=r.z0+10;z<r.z1-6;z+=4.2)for(let x=xc-21;x<=xc+21.1;x+=3.5)if(Math.abs(x-xc)>1.6){out.push(P('xanadu_common_desk',0,x,z,0),P('xanadu_common_chair',0,x,z+1.05,PI));}return out;},
 // the Hall of Hours: the water clock and the Ancient clock under glass, facing the door
 hours(r){const C=r.circle;return [P('xanadu_common_water_clock',0,C.x-2.4,C.z+1.6,PI),P('xanadu_common_ancient_clock',0,C.x+2.6,C.z+1.6,PI)];},
 // the Observatory: the rings and the gnomon under the slit
 observatory(r){const C=r.circle;return [P('xanadu_court_armillary',0,C.x,C.z+.8,PI)];},
 // the Eastern Watch: the needle, the chime and the slow pendulum, round the room, facing in
 watch(r){const C=r.circle;return [0,1,2].map(i=>{const a=PI/2+i*PI*2/3,x=C.x+Math.cos(a)*(C.r-1.1),z=C.z+Math.sin(a)*(C.r-1.1);return P('xanadu_common_anomaly_instrument',i,x,z,Math.atan2(C.x-x,C.z-z));});},
 // the bath house: the sunken pool off the line between its doors, the tiled wall fountain on the far wall with a stone
 // basin either side of it (FURNITURE.md L2 15; the copper and the benches come from the placer)
 bath(r){const xd=r.doors.length?r.doors[0].x:(r.x0+r.x1)/2,w=r.x1-r.x0,zc=(r.z0+r.z1)/2,west=xd-r.x0>r.x1-xd,wx=west?r.x0:r.x1,s=west?1:-1,out=[];
  out.push(P('xanadu_court_bath_pool',0,wx+s*(.4+2+1.2),zc,PI/2));
  const fx=west?r.x1:r.x0,fs=-s;out.push(P('xanadu_court_wall_fountain',0,fx+fs*.3,zc,fs<0?-PI/2:PI/2));
  for(const dz of [-3.6,3.6])out.push(P('xanadu_common_bath_basin',0,fx+fs*.5,zc+dz,fs<0?-PI/2:PI/2));
  return w>=9?out:[];},
 // the laundry and its drying room: the racks (the robes drying: saffron, maroon, white) in ranks down the room, long side
 // along z, an aisle from each door kept clear, the far end left to the copper (FURNITURE.md L2 16)
 laundry(r){return racks(r,1,{z1:r.z1-4});},
 drying(r){return racks(r,1,{x0:r.x0+4,x1:r.x1-4});},
 // the bindery: the woodblock presses along its back wall, one with its rack of carved blocks behind it
 bindery(r){const out=[],far=r.doors.every(d=>Math.abs(d.x-r.x0)<.1);for(let i=0,z=r.z0+3;z<r.z1-2.4;z+=4.2,i++){const v=i%2;
   out.push(P('xanadu_common_press',v,far?r.x1-(v?.8:.6)-.15:r.x0+(v?.8:.6)+.15,z,far?-PI/2:PI/2));}
  return out.filter(p=>!r.doors.some(d=>Math.hypot(d.x-p.x,d.z-p.z)<3));},
 // the bindery's paper store: where the binders make their own paper for the repairs: two vats on the far wall, the
 // racks of sheets drying
 // the ward's works (2026-10-20): the printing house's presses down both long walls of its hall and the racks of carved
 // blocks in its store; the paper mill's vats along its vat room's walls; the drying lofts' racks of sheets
 presshall(r){const L=(r.x1-r.x0)>=(r.z1-r.z0);return alongWalls(r,'xanadu_common_press',0,4.2,[L?'n':'w'],2,.75).concat(alongWalls(r,'xanadu_common_press',1,4.2,[L?'s':'e'],2,.95));},
 woodblocks(r){const L=(r.x1-r.x0)>=(r.z1-r.z0);return alongWalls(r,'xanadu_common_scroll_rack',0,1.7,L?['n','s']:['w','e'],1,.35);},
 vatroom(r){const L=(r.x1-r.x0)>=(r.z1-r.z0);return alongWalls(r,'xanadu_common_paper_vat',0,3.2,L?['n','s']:['w','e'],1.6,.75);},
 paperloft(r){return racks(r,0);},
 paperstore(r){const far=r.doors.every(d=>Math.abs(d.x-r.x0)<.1),zc=(r.z0+r.z1)/2,xv=far?r.x1-.75:r.x0+.75,out=[];
  for(const dz of [-2.6,2.6])out.push(P('xanadu_common_paper_vat',0,xv,zc+dz,far?-PI/2:PI/2));
  return out.concat(racks(r,0,{x0:r.x0+2.5,x1:r.x1-3.2}));},
 // the roof walk: the conch and horn players' stations (benches), planters along the parapet
 roofwalk(r){const out=[];for(let x=r.x0+6;x<r.x1-5;x+=12)out.push(P('xanadu_common_bench',0,x,r.z0+.6,0),P('xanadu_common_planter',x%2?1:0,x+3,r.z0+.6,0));return out;}};
LSIX.LAYOUTS=LAYOUTS;

// ---------------------------------------------------------------- one room: its layout, then the placer
const R2=v=>Math.round(v*100)/100,R3=v=>Math.round(v*1000)/1000;
function hash(s){let h=0x811c9dc5;for(let i=0;i<s.length;i++){h^=s.charCodeAt(i);h=Math.imul(h,0x01000193);}return('0000000'+(h>>>0).toString(16)).slice(-8);}
// a room's fingerprint: what decides its plan
LSIX.fingerprint=r=>hash(JSON.stringify([r.poly,r.y,r.h,r.doors.map(d=>[d.x,d.z,d.w,d.to]),r.ix,r.tier,r.culture,r.layout||'',(r.fixtures||[]).map(f=>[f.x,f.z,f.w,f.d,f.ry])]));
const AD=LSIX.adapter;
function layoutOf(r){if(r._lay)return r._lay;const f=r.feature==='slowwater'?LAYOUTS.slowwater:r.layout&&LAYOUTS[r.layout];if(!f)return r._lay=[];
 return r._lay=f(r).filter(p=>{if(!KF.has(p.key)){LSIX.fails.push(r.id+': no piece '+p.key);return false;}return true;});}
// ---------------------------------------------------------------- the bays (FURNISH-PLAN.md, 2026-12-07): a big room is a grid of columns, a station in each bay
// The owner, on the as-built sheets: "a lot of these rooms just seem empty and bare". The placer furnishes walls and its
// caps did not grow with the room, so a 30 m hall held 28 pieces round an empty floor. Now a box room whose short span
// is over 9 m gets a column grid (pitch 3.2 m in the palaces, 4 m in the ward's houses, the lines 2.4 m in from the
// walls: the wall band stays the placer's), and each bay between four columns holds its room kind's STATION: the few
// pieces one person or one task uses. Columns give way to what the Order set by hand (the map table, the council's
// round table) and to a stair's opening; stations keep out of a door's lane. All of it is layout: fixtures to the placer.
const WARD=r=>/^ward\./.test(r.id);
const NOBAY_K=new Set(['corridor','ls-cell','ls-court','ls-loggia','ls-roofwalk','ls-assembly','ls-pillars','ls-stillness','ls-kora','ls-drill','ls-bath','ls-lamps','ls-chronicle','ls-refectory','ls-stacks','ls-lecture','ls-hours','ls-observatory','ls-watch','stable','smithy']);
const NOBAY_L=new Set(['laundry','drying','paperloft','paperstore','debate','roofwalk','stillness','chronicle','refectory','stacks','lecture','lamps','assembly','pillars']);
// the openings in a room's floor: the flights that come up into it (87 cuts the same boxes: its FLOOR_HOLES), and the
// Deep Stair's slot. Nothing is set over one (2026-12-07, the as-built run: a bench, planters and a lathe stood over them)
let FHOLES=null;
function floorHoles(r){if(!FHOLES){FHOLES={};const ds0=LS.VAULT&&LS.VAULT[0];if(ds0)FHOLES['rp.k0.deep-stair']=[{x0:ds0.x0+.12,x1:ds0.x1-.12,z0:ds0.z0+.12,z1:ds0.z0+12.8}];
  RM.list.forEach(q=>{if(q.flight&&q.flight.to&&typeof lsFlightHole==='function')(FHOLES[q.flight.to]=FHOLES[q.flight.to]||[]).push(lsFlightHole(q));});}
 return FHOLES[r.id]||[];}
LSIX.floorHoles=floorHoles;
function flightBox(r){const F=r.flight,fx=(F.a[0]+F.b[0])*.5,fz=(F.a[1]+F.b[1])*.5,fL=Math.hypot(F.b[0]-F.a[0],F.b[1]-F.a[1]),alongZ=Math.abs(F.b[1]-F.a[1])>Math.abs(F.b[0]-F.a[0]),w=alongZ?F.w+.6:fL+.8,d=alongZ?fL+.8:F.w+.6;
 return{x0:fx-w/2,x1:fx+w/2,z0:fz-d/2,z1:fz+d/2};}
const voids=r=>floorHoles(r).concat(r.flight?[flightBox(r)]:[]);
const inBox=(B,x,z,m)=>B.some(h=>x>h.x0-m&&x<h.x1+m&&z>h.z0-m&&z<h.z1+m);
// a piece's plan box (its footprint turned by the quarter)
function pbox(p){const d=AD.dims(p.key,p.v),q=Math.abs(Math.sin(p.ry))>.7,hw=(q?d.d:d.w)/2,hd=(q?d.w:d.d)/2;return{x0:p.x-hw,x1:p.x+hw,z0:p.z-hd,z1:p.z+hd};}
const hit=(a,b,m)=>a.x0<b.x1+m&&a.x1>b.x0-m&&a.z0<b.z1+m&&a.z1>b.z0-m;
// station pieces are written in the bay's own frame: [key, variant, x, z, ry]; +z is the sitter's side (a desk's front)
const has=k=>KF.has(k),first=(...ks)=>ks.find(has)||ks[0];
const b2b=(key,v)=>{const d=AD.dims(key,v).d/2+.02;return [[key,v,0,-d,PI],[key,v,0,d,0]];};          // two, back to back
const heap=(key,v,nx,nz)=>{const d=AD.dims(key,v),sx=d.w+.08,sz=d.d+.08,o=[];for(let i=0;i<nx;i++)for(let j=0;j<nz;j++)o.push([key,(v+i+j)%2,(i-(nx-1)/2)*sx,(j-(nz-1)/2)*sz,0]);return o;};
const seated=(tab,seat,top)=>{const d=AD.dims(tab,0),o=[[tab,0,0,0,0,top]],zs=d.d/2+.42;
 (d.w>=1.5?[-d.w/4,d.w/4]:[0]).forEach(x=>o.push([seat,0,x,zs,PI],[seat,0,x,-zs,0]));return o;};
const TOPS=['xanadu_common_books','xanadu_common_scroll','xanadu_common_bowl','xanadu_common_jug','xanadu_common_candle'];
const STATION={
 // the clerks and the Chroniclers: a desk and its chair, the book on a lectern beside it; every fourth bay the cards
 clerks(k,r){return k%4===3?b2b('xanadu_court_card_cabinet',r.tier>=3?1:0):[[k%2?first('xanadu_works_scribe_desk','xanadu_common_desk'):'xanadu_common_desk',0,-.35,-.35,0],['xanadu_common_chair',0,-.35,.7,PI],[first('xanadu_book_lectern','yuni_order_lectern'),0,1,-.3,0]];},
 // the reading rooms: the Order's reading table and its readers' seats; every third bay a low table to read cross-legged at
 study(k){return k%3===2?seated('xanadu_common_low_table','xanadu_common_stool',1):seated('yuni_order_reading_table',first('xanadu_common_reader_seat','xanadu_common_chair'),1);},
 library(k){return k%2?b2b('xanadu_common_bookcase',k%4>>1):seated('yuni_order_reading_table',first('xanadu_common_reader_seat','xanadu_common_chair'),1);},
 // the restorers, the binders, the ward's workshops: a bench and its stool, a press or a sorting table, the cases between
 bench(k,r){const m=k%3;return m===0?[[first('xanadu_common_workbench','xanadu_common_table'),0,0,-.35,0],['xanadu_common_stool',0,0,.75,PI]]
  :m===1?(r.ix==='ls-bindery'?[['xanadu_common_press',k%2,0,0,0]]:seated(first('xanadu_common_table','xanadu_common_low_table'),'xanadu_common_stool',1))
  :b2b(r.ix==='ls-workshop'?first('xanadu_trade_bin','xanadu_common_rack'):'xanadu_common_relic_case',1);},
 // the stores: sacks, jars, crates and barrels stacked in each bay, shelving back to back in every fifth
 store(k){const m=k%5;return m===0?heap('generic_sack',0,2,2):m===1?heap('generic_storage_jar',0,2,2):m===2?heap('generic_crate',0,2,2):m===3?heap(first('xanadu_trade_barrel','generic_barrel'),0,2,2):b2b(first('generic_pantry_shelf','xanadu_common_wall_shelves'),0);},
 cold(k){const m=k%4;return m===0?heap('xanadu_common_relic_crate',0,2,2):m===1?heap('xanadu_common_lead_case',0,2,1):m===2?heap('xanadu_common_chest',0,2,1):heap('generic_crate',0,2,2);},
 // the guards and the keepers: racks back to back, armour on its stands, a table to sit at
 guard(k){const m=k%3;return m===0?b2b(first('xanadu_trade_weapon_rack','xanadu_common_rack'),0):m===1?[[first('xanadu_trade_armour_stand','xanadu_common_rack'),0,-.6,0,0],[first('xanadu_trade_armour_stand','xanadu_common_rack'),1,.6,0,0]]:seated('xanadu_common_low_table','xanadu_common_stool',1);},
 mess(k){return seated(k%2?first('xanadu_common_table','xanadu_common_low_table'):'xanadu_common_low_table','xanadu_common_stool',1);},
 // the guests, the dormitories, the sick: a bed, a chest beside its head, a screen behind every other
 sleep(k,r){const bed=r.ix==='ls-infirmary'?first('xanadu_works_sickbed','xanadu_common_bed'):r.ix==='dormitory'?first('xanadu_trade_bunk','xanadu_common_bed'):'xanadu_common_bed',d=AD.dims(bed,0),o=[[bed,0,-.3,0,0],['xanadu_common_chest',0,-.3+d.w/2+.5,-d.d/2+.4,0]];
  if(k%2)o.push([first('xanadu_common_turning_screen','xanadu_common_screen'),0,-.3,-d.d/2-.22,0]);return o;},
 master(k){const m=k%3;return m===0?seated('xanadu_common_low_table','xanadu_common_stool',1):m===1?[[first('xanadu_court_divan','xanadu_common_bench'),0,0,-.55,0],['xanadu_common_low_table',0,0,.6,0,1]]:seated(first('xanadu_trade_tea_tasting_table','xanadu_common_low_table'),'xanadu_common_stool',1);},
 // the Abbot's and the Council's rooms, the antechambers: a divan and its table, cabinets, an instrument on its stand
 receive(k,r){const m=k%3,rich=r.tier>=3;return m===0?[[first(rich?'xanadu_court_divan':'xanadu_common_bench','xanadu_common_bench'),0,0,-.55,0],[first(rich?'xanadu_court_low_table':'xanadu_common_low_table','xanadu_common_low_table'),0,0,.6,0,1]]
  :m===1?b2b(first(rich?'xanadu_court_cabinet':'xanadu_common_chest','xanadu_common_chest'),0):[[first('yuni_order_globe_stand','xanadu_common_planter'),0,0,-.3,0],['xanadu_common_bench',0,0,.9,PI]];},
 gallery(k){return [[first('xanadu_expat_sample_vitrine_cabinet','xanadu_common_relic_case'),0,0,-.5,0],['xanadu_common_bench',0,0,.95,PI]];},
 kitchen(k){const m=k%3;return m===0?[[first('xanadu_works_butcher_block','xanadu_common_table'),0,0,0,0]]:m===1?heap('generic_storage_jar',0,2,1):seated(first('xanadu_common_table','xanadu_common_low_table'),'xanadu_common_stool',1);},
 // the shrines: rows of cushions facing the altar, bay after bay
 shrine(k,r,i,j){return [['xanadu_common_meditation_cushion',j%2,0,0,0]];},
 // the stairs' landings: a row of prayer wheels, a bench and a planter, the butter lamps
 stair(k){const m=k%3;return m===0?[['xanadu_common_prayer_wheels',0,0,0,0]]:m===1?[['xanadu_common_bench',0,-.3,0,0],['xanadu_common_planter',k%2,1,0,0]]:b2b('xanadu_common_butter_lamp_rack',k%2);},
 shop(k){return b2b(first('xanadu_trade_display','generic_trade_display'),0);}};
// a room kind's station, and how thick it is set: 1 every bay (the work rooms and the stores), 2 every other bay
// (the living and receiving rooms, the stairs), 3 every other row (the shrines)
const STATION_OF={'ls-clerks':['clerks',1],'ls-catalogue':['clerks',1],'ls-archivist':['clerks',2],'ls-scriptorium':['clerks',1],'ls-study':['study',1],'ls-testimony':['study',2],'ls-library':['library',1],
 'ls-restoration':['bench',2],'ls-bindery':['bench',1],'ls-workshop':['bench',1],'ls-store':['store',1],'ls-cistern':['store',1],'ls-cold':['cold',1],'ls-guard':['guard',2],'ls-gate':['guard',2],
 'ls-servants':['mess',2],'tavern':['mess',2],'hall':['mess',2],'cottage':['mess',2],'ls-guests':['sleep',2],'dormitory':['sleep',1],'ls-infirmary':['sleep',2],'ls-master':['master',2],
 'ls-council':['receive',2],'ls-abbot-study':['receive',2],'ls-maproom':['receive',2],'ls-antechamber':['receive',2],'ls-welcome':['receive',2],'ls-vestibule':['receive',2],'ls-abbot-bed':['receive',2],'ls-arrival':['receive',2],
 'ls-gallery':['gallery',2],'ls-kitchen':['kitchen',1],'ls-tea':['kitchen',1],'ls-laundry':['store',2],'ls-founders':['shrine',3],'ls-chapel':['shrine',3],'shrine':['shrine',3],'ls-stair':['stair',2],'shop':['shop',2]};
function bays(r){if(r._bays!==undefined)return r._bays;r._bays=null;
 if(r.furnish!==true||r.circle||!r.poly||r.poly.length!==4||r.feature||r.outdoor||NOBAY_K.has(r.ix)||NOBAY_L.has(r.layout||''))return null;
 const W=r.x1-r.x0,D=r.z1-r.z0;if(Math.min(W,D)<=9)return null;
 const pitch=WARD(r)?4:3.2,SB=2.4,line=(a0,L)=>{const n=Math.max(1,Math.round((L-2*SB)/pitch)),o=[];for(let i=0;i<=n;i++)o.push(R2(a0+SB+i*(L-2*SB)/n));return o;};
 const xs=line(r.x0,W),zs=line(r.z0,D),hand=layoutOf(r),hb=hand.map(pbox),V=voids(r),cols=[],st=[];
 xs.forEach(x=>zs.forEach(z=>{if(inBox(V,x,z,.7)||inBox(hb,x,z,.6))return;cols.push([x,z]);}));
 const S=STATION_OF[r.ix],gen=S&&STATION[S[0]],doors=r.doors.filter(d=>!d.inner);
 if(gen&&doors.length){
  // the bay's frame: the sitter looks at the wall opposite the room's first door (the room's head)
  const d0=doors[0],e=[Math.abs(d0.z-r.z1),Math.abs(d0.z-r.z0),Math.abs(d0.x-r.x0),Math.abs(d0.x-r.x1)],m=e.indexOf(Math.min(...e)),R=[0,PI,-PI/2,PI/2][m],c=Math.cos(R),sn=Math.sin(R);
  // a door's lane: the bays before it, to the room's middle (the shrines: to the far wall, the way to the altar)
  const lane=(x,z,bw,bd)=>doors.some(d=>{const ns=Math.min(Math.abs(d.z-r.z0),Math.abs(d.z-r.z1))<Math.min(Math.abs(d.x-r.x0),Math.abs(d.x-r.x1)),deep=S[1]===3?1e9:(ns?D:W)/2+.1;
   return ns?Math.abs(x-d.x)<bw/2&&Math.abs(z-d.z)<deep:Math.abs(z-d.z)<bd/2&&Math.abs(x-d.x)<deep;});
  const cb=cols.map(q=>({x0:q[0]-.45,x1:q[0]+.45,z0:q[1]-.45,z1:q[1]+.45}));
  for(let i=0;i<xs.length-1;i++)for(let j=0;j<zs.length-1;j++){const x=(xs[i]+xs[i+1])/2,z=(zs[j]+zs[j+1])/2,bw=xs[i+1]-xs[i],bd=zs[j+1]-zs[j];
   if(S[1]===2&&(i+j)%2||S[1]===3&&(m<2?j:i)%2)continue;
   if(lane(x,z,bw,bd)||inBox(V,x,z,pitch*.5)||inBox(hb,x,z,pitch*.55))continue;
   const base=st.length;let k0=-1;
   gen(i*7+j*3,r,i,j).forEach(q=>{if(!has(q[0]))return;const p=P(q[0],q[1],R3(x+q[2]*c+q[3]*sn),R3(z-q[2]*sn+q[3]*c),R+q[4]),b=pbox(p);
    if(b.x0<r.x0+.15||b.x1>r.x1-.15||b.z0<r.z0+.15||b.z1>r.z1-.15||cb.some(q2=>hit(b,q2,0))||st.slice(base).some(o=>hit(b,pbox(o),-.04)))return;
    st.push(p);if(q[5]&&k0<0)k0=st.length-1;});
   // something on the table: a book, a scroll, a bowl, a jug, a candle on every fifth
   if(k0>=0){const t=TOPS[(i*5+j*3)%TOPS.length];if(has(t))st.push(Object.assign(P(t,0,st[k0].x,st[k0].z,R+(i+j)*.7),{on:k0}));}}}
 return r._bays={cols,st};}
// the room's columns (87 draws them as the room's own; the placer takes them as fixtures)
LSIX.columns=function(r){if(r.layout==='pillars'){if(!r.columns)LAYOUTS.pillars(r);return r.columns;}
 if(!r.columns){const B=bays(r);if(B&&B.cols.length)r.columns=B.cols;}return r.columns||null;};
// the placer's caps grow with the room: a kind's optional maxima were tuned for a room of `ref` m2
const CAP_REF={'ls-cell':32,'ls-store':90,'ls-cold':90,'ls-stair':100,'corridor':120};
function scaled(r){const pr=IX.PROGRAMS[r.ix],s=Math.min(2,r.area/(CAP_REF[r.ix]||160));if(!pr||!(s>1.15))return null;
 return Object.assign({},pr,{optional:pr.optional.map(o=>o&&o.max!=null&&o!==SURF?Object.assign({},o,{max:Math.round(o.max*s)}):o)});}
// runners down the kept walks of the halls, the shrines and the Abbot's rooms: a rug every length of it along each
// straight walk from a door to the room's hub, clear of the rugs already there
const RUNNER=new Set(['receive','shrine','gallery','master','stair']);
function runners(r,walk,pieces){const S=STATION_OF[r.ix];if(!walk||!walk.d||!S||!RUNNER.has(S[0])||r.area<150)return [];
 const key=first(r.tier>=3?'xanadu_court_carpet':'xanadu_common_rug','xanadu_common_rug');if(!has(key))return [];
 const d=AD.dims(key,0),L=Math.max(d.w,d.d),turn=d.w>=d.d?PI/2:0,out=[],V=voids(r);
 const rugs=pieces.filter(p=>/rug|carpet|mat\b/.test(p.key)).map(p=>[p.x,p.z]);
 walk.d.forEach(path=>{if(!path)return;for(let i=0;i+1<path.length;i++){const a=path[i],b=path[i+1],dx=b[0]-a[0],dz=b[1]-a[1],len=Math.hypot(dx,dz);
   if(len<L+.6||Math.abs(dx)>.2&&Math.abs(dz)>.2)continue;const n=Math.floor((len-.4)/(L+.25)),az=Math.abs(dz)>Math.abs(dx);
   for(let q=0;q<n;q++){const t=(q+.5)/n,x=R3(a[0]+dx*t),z=R3(a[1]+dz*t);
    if(rugs.some(g=>Math.hypot(g[0]-x,g[1]-z)<L*.9)||inBox(V,x,z,L/2)||x-L/2<r.x0+.2||x+L/2>r.x1-.2||z-L/2<r.z0+.2||z+L/2>r.z1-.2)continue;
    rugs.push([x,z]);out.push(P(key,0,x,z,az?turn+PI/2:turn));}}});
 return out;}

// a FULL room (its layout fills it: the Chronicle Hall's desks, the refectory's tables, the stacks, Testimony's long
// table) is not handed to the placer's optional fill, whose walk-grid search over a big room crowded with fixtures takes
// minutes; its hangings and lamps come from this decor instead: hangings down the long walls every 6 m clear of the
// layout and the doors, lanterns hung in a grid every 8 m
const FULL=new Set(['chronicle','refectory','stacks','testimony','scriptorium']);
function decor(r,lay,walls){if(r.circle)return [];const rich=r.tier>=3,out=[],long=(r.x1-r.x0)>=(r.z1-r.z0)?['n','s']:['w','e'],V=voids(r);
 if(walls!==false)alongWalls(r,rich?'xanadu_court_tapestry':'xanadu_common_banner',0,6,long,2,.06).forEach(p=>{if(!inBox(V,p.x,p.z,.6)&&lay.every(q=>Math.hypot(q.x-p.x,q.z-p.z)>2.2))out.push(p);});
 const nx=Math.max(1,Math.round((r.x1-r.x0)/8)),nz=Math.max(1,Math.round((r.z1-r.z0)/8));
 for(let i=0;i<nx;i++)for(let j=0;j<nz;j++){const x=r.x0+(i+.5)*(r.x1-r.x0)/nx,z=r.z0+(j+.5)*(r.z1-r.z0)/nz;if(!inBox(V,x,z,.3))out.push(P(rich?'xanadu_court_hanging':'xanadu_common_hanging',0,x,z,0));}
 return out;}
// the room's walks, on the placer's grid (the cells it kept every door connected on): a hub (the free cell nearest the
// room's middle that the doors reach), from each door the path to the hub round the pieces (smoothed: the corners a
// straight walk cannot skip), and, in a room an indoor place stands in (LSS.placeRoom), standing spots on free cells
// (1.6 m apart; a cell or a small room: the hub alone). 40d walks these, not the room's middle (LSS.walkOf); [x, z] to
// 10 cm (the grid's cells are 12 and 25 cm)
function walks(R,plan,r){const g=plan.grid;if(!g||!R.doors.length)return null;
 const starts=R.doors.map(d=>g.doorCells(d)),B=g.bfs([].concat(...starts));
 const cx=r.circle?r.circle.x:(r.x0+r.x1)/2,cz=r.circle?r.circle.z:(r.z0+r.z1)/2,R1=v=>Math.round(v*10)/10,P=c=>[R1(c[0]),R1(c[1])];
 let hub=-1,bd=1e9;for(let k=0;k<g.nx*g.nz;k++){if(B.dist[k]<0)continue;const c=g.centre(k),d=Math.hypot(c[0]-cx,c[1]-cz);if(d<bd){bd=d;hub=k;}}
 if(hub<0)return null;
 const d=starts.map(st=>{if(!st.length)return null;const ks=g.route(st,[hub]);if(!ks)return null;return g.smooth(ks.map(k=>g.centre(k))).map(P);});
 const sp=[];if(typeof LSS!=='undefined'&&LSS.placeRoom&&!LSS.placeRoom(r));else if(r.cell||r.area<16)sp.push(P(g.centre(hub)));
 else{const step=1.6,taken=[];for(let k=0;k<g.nx*g.nz;k++){if(B.dist[k]<0)continue;const c=g.centre(k);
   if(taken.some(t=>Math.abs(t[0]-c[0])<step&&Math.abs(t[1]-c[1])<step))continue;taken.push(c);sp.push(P(c));}}
 return{h:P(g.centre(hub)),d,s:sp};}
function compute(r){const t0=performance.now(),seed=parseInt(hash(r.id),16)%100000,lay0=layoutOf(r),full=FULL.has(r.layout);
 LSIX.columns(r);
 // the stations of the room's bays after what the Order set by hand; a thing on a table (`on`) sits on its top
 const B=bays(r),n0=lay0.length,lay1=B?lay0.concat(B.st.map(p=>p.on==null?p:Object.assign({},p,{on:p.on+n0}))):lay0,S=STATION_OF[r.ix];
 const dec=full||r.area>150&&!r.circle&&r.furnish===true&&!r.outdoor&&r.ix!=='ls-court'&&r.ix!=='ls-roofwalk'&&r.ix!=='ls-loggia'&&r.ix!=='ls-stillness';
 const lay=dec?lay1.concat(decor(r,lay1,full||!!S&&(S[0]==='shrine'||S[0]==='receive'||S[0]==='gallery'))):lay1;
 const pieces=lay.map((p,i)=>{const dm=AD.dims(p.key,p.v),top=p.on==null?r.y:r.y+AD.dims(lay[p.on].key,lay[p.on].v).h,y=AD.anchorY(p.key,p.v,{floorY:r.y,ceilingY:r.y+r.h,surfaceY:top});
  return{id:r.id+'.L'+i,key:p.key,v:p.v,seed:seed+i,x:R3(p.x),y:R3(y),z:R3(p.z),ry:R3(p.ry),need:'layout',by:'layout',w:dm.w,d:dm.d,h:dm.h,on:p.on!=null};});
 let report=null,lights=[],walk=null;
 if(r.ix&&r.ix!=='none'&&IX.PROGRAMS[r.ix]){
  const fixtures=pieces.filter(p=>p.y<r.y+2.4&&!p.on).map(p=>({id:p.id,kind:'piece',x:p.x,z:p.z,ry:p.ry,w:p.w,d:p.d,h:p.h,clearance:{front:p.key.indexOf('cushion')>=0?.35:.5}}));
  // the columns of a hall (the Hall of Pillars), any room stairwell flight, and the slow-water central basin stand before anything is placed
  /* a column's fixture is the plinth 87 draws (0.84 m square; a ward house's post its 0.6 m pad, kept at 0.7) and 0.1 m
     round it: the placer's agent is 0.25 m and a walker's body 0.30 m (godot/oidong.gd), so a walk past it clears the stone */
  const colW=r.id.indexOf('ward.')===0?.7:1.04;
  (r.columns||[]).forEach((c,i)=>fixtures.push({id:r.id+'.col'+i,kind:'column',x:c[0],z:c[1],ry:0,w:colW,d:colW,h:r.h}));
  /* a flight stands on its room's floor only where a head does not pass under it: the slab's underside is open (87), so the
     fixture ends where the underside is 2.3 m up, and a door beside the flight's head opens under it */
  if(r.flight){const F=r.flight,fL=Math.hypot(F.b[0]-F.a[0],F.b[1]-F.a[1]),alongZ=Math.abs(F.b[1]-F.a[1])>Math.abs(F.b[0]-F.a[0]),uc=Math.min(1,2.52/(F.rise||r.h)),
    ux=(F.b[0]-F.a[0])/fL,uz=(F.b[1]-F.a[1])/fL,l0=-.4,l1=uc>=1?fL+.4:fL*uc,len=l1-l0,fx=F.a[0]+ux*(l0+l1)*.5,fz=F.a[1]+uz*(l0+l1)*.5;
   fixtures.push({id:r.id+'.flight',kind:'stair',x:fx,z:fz,ry:0,w:alongZ?F.w+.6:len,d:alongZ?len:F.w+.6,h:r.h});}
  if(r.feature==='slowwater'){const xm=(r.x0+r.x1)*.5,zm=(r.z0+r.z1)*.5,bw=Math.min(3.5,(r.x1-r.x0)-2.8)+.8,bd=Math.min(3.5,(r.z1-r.z0)-2.8)+.9;
   fixtures.push({id:r.id+'.slowwater',kind:'fountain',x:xm,z:zm,ry:0,w:bw,d:bd,h:3.4});}
  floorHoles(r).forEach((h,i)=>fixtures.push({id:r.id+'.hole'+i,kind:'stair',x:(h.x0+h.x1)/2,z:(h.z0+h.z1)/2,ry:0,w:Math.max(.3,h.x1-h.x0-.5),d:Math.max(.3,h.z1-h.z0-.5),h:1.1}));   /* (a quarter metre inside the opening's rim: a door beside it keeps its walkable cells) */
  (r.fixtures||[]).forEach(f=>fixtures.push(Object.assign({},f)));   // what the room's builder puts in it first (the depths': 40c)
  const doors=r.doors.filter(d=>!d.inner).map(d=>({id:d.id,   /* (an inner door is a flight's foot or head in mid-room, 40c: the walkers' way, not a wall's) */at:[d.x,d.z],w:Math.min(d.w,1.6),to:d.to,swing:'none',leaf:false}));
  const prog0=IX.PROGRAMS[r.ix],prog1=scaled(r);
  try{IX.clearRooms();if(prog1)IX.PROGRAMS[r.ix]=prog1;
   const R=ROOM({building:r.building,kind:r.ix,poly:r.poly,y:r.y,h:r.h,doors,windows:[],culture:r.culture,wealth:r.wealth,id:r.id,seed,level:r.storey||0,fixtures});
   const big=r.area>260,plan=furnishRoom(R,AD,{seed:7,cell:big?.25:.12,agent:.25,passes:big?1:3,backtrack:big?0:24,optional:!full});
   report={missing:plan.report.missing.map(m=>m.need+':'+m.reason),placed:plan.report.placed,fallbacks:plan.report.fallbacks.length};
   try{walk=walks(R,plan,r);}catch(e){LSIX.fails.push(r.id+': walks: '+(e.message||e));}
   plan.placements.forEach((q,i)=>{pieces.push({id:r.id+'.p'+i,key:q.key,v:q.variant,seed:q.seed,x:R3(q.x),y:R3(q.y),z:R3(q.z),ry:R3(q.ry),need:q.need||null,by:'placer'});});
   runners(r,walk,pieces).forEach((p,i)=>{pieces.push({id:r.id+'.R'+i,key:p.key,v:p.v,seed:seed+900+i,x:p.x,y:R3(AD.anchorY(p.key,p.v,{floorY:r.y,ceilingY:r.y+r.h,surfaceY:r.y})),z:p.z,ry:R3(p.ry),need:'layout',by:'layout'});});
  }catch(e){LSIX.fails.push(r.id+': '+(e.message||e));}
  finally{IX.PROGRAMS[r.ix]=prog0;}}
 // the lights every piece carries (lamps, the altar's butter lamps, the coppers' fires), in world space
 pieces.forEach(p=>{const L=AD.lights(p.key,p.v)||[],c=Math.cos(p.ry),s=Math.sin(p.ry);L.forEach(l=>lights.push([R2(p.x+l.lx*c+l.lz*s),R2(p.y+l.ly),R2(p.z-l.lx*s+l.lz*c),l.intensity,l.distance]));});
 pieces.forEach(p=>{delete p.w;delete p.d;delete p.h;delete p.on;});
 LSIX.ms+=performance.now()-t0;LSIX.computed++;
 return{fp:LSIX.fingerprint(r),pieces,lights,report,walk};}
// the record of a room: the bake's when it holds the room unchanged, else computed now (and kept)
// the rooms the placer furnishes: every furnished room, and the depths' that have a kind (66 draws those)
const placed=r=>r.furnish===true||r.furnish==='vault'&&!!r.ix&&r.ix!=='none';LSIX.placed=placed;
LSIX.record=function(id){if(LSIX.rec[id])return LSIX.rec[id];const r=RM.byId[id];if(!r||!placed(r))return null;
 LSIX.columns(r);
 const B=LSIX.bake&&LSIX.bake.rooms[id];
 if(B&&B.fp===LSIX.fingerprint(r)){LSIX.fromBake++;return LSIX.rec[id]={fp:B.fp,pieces:B.p.map((a,i)=>({id:id+'.'+i,key:a[0],v:a[1],seed:a[2],x:a[3],y:a[4],z:a[5],ry:a[6],need:a[7]||null,by:a[8]?'layout':'placer'})),
  lights:B.l||[],report:B.r||null,walk:B.w||null,baked:true};}
 return LSIX.rec[id]=compute(r);};
// every furnished room, in the bake's compact form (bake_interiors.py calls it; build.py inlines what it writes)
LSIX.bakeAll=function(){const out={kit:LSIX.kit,rooms:{}};LSIX.rec={};LSIX.bake=null;
 RM.list.forEach(r=>{if(!placed(r))return;const R=LSIX.record(r.id);
  out.rooms[r.id]={fp:R.fp,p:R.pieces.map(p=>[p.key,p.v,p.seed,p.x,p.y,p.z,p.ry,p.need,p.by==='layout'?1:0]),l:R.lights,r:R.report,w:R.walk||undefined};});
 return out;};
// a room's walks (above) when the bake holds the room unchanged; null otherwise (the walk graph then crosses the room
// by its middle): never computed here, the graph is built on the first frame
LSIX.walkOf=function(id){const B=LSIX.bake&&LSIX.bake.rooms[id],r=RM.byId[id];return B&&B.w&&r&&B.fp===LSIX.fingerprint(r)?B.w:null;};
LSIX.adoptBake=function(bake,kit){LSIX.kit=kit;if(!bake){LSIX.bakeState='none';return;}
 if(bake.kit!==kit){LSIX.bakeState='stale';return;}LSIX.bake=bake;LSIX.bakeState='adopted';};

// ---------------------------------------------------------------- the checks (verify.py --assert, through 64's monasteryChecks)
// every furnished room's required pieces placed; the rooms that must hold what ROOMS.md lists hold it; no piece outside
// its room; the bake holds every room it should
const MUST={'wp.assembly':['xanadu_common_skylight_column','xanadu_common_meditation_cushion','xanadu_court_throne','yuni_order_lectern'],
 'rp.k0.founders':['xanadu_court_chorten','xanadu_court_altar','xanadu_common_butter_lamp_rack'],'rp.k0.lost-chapel':['xanadu_court_name_wall'],
 'rp.k0.catalogue':['xanadu_court_card_cabinet'],'rp.k2.stacks-peoples':['xanadu_common_scroll_rack'],'rw.k2.map-room':['xanadu_court_map_table'],
 'rp.k5.council.council':['xanadu_court_council_table'],'rp.k7.chronicle':['yuni_order_lectern','xanadu_common_desk'],'lr.hours':['xanadu_common_water_clock','xanadu_common_ancient_clock'],
 'lr.observatory':['xanadu_court_armillary'],'lr.watch':['xanadu_common_anomaly_instrument'],'wp.court':['xanadu_common_debate_dais'],
 'wp.k0.w.out.cataclysm':['yuni_order_pupil_desk','yuni_order_writing_board'],'wp.k2.library':['yuni_order_reading_table'],
 // the ward's works and the depths' (2026-10-20)
 'ward.printing-house.k0.press-hall':['xanadu_common_press'],'ward.paper-mill.k0.vats':['xanadu_common_paper_vat'],
 'lv.closed-vault':['xanadu_common_relic_crate'],'lv.quiet-cells':['xanadu_common_lead_case'],'lv.unmaking':['xanadu_common_furnace']};
const IC={
 required(list){let n=0,miss=[];list.forEach(r=>{if(!placed(r))return;const R=LSIX.record(r.id);n++;if(R.report&&R.report.missing.length)miss.push(r.id+' ('+R.report.missing.join(', ')+')');});
  return{ok:n>0&&miss.length<=Math.floor(n*.02),detail:n+' rooms furnished; '+(miss.length?miss.length+' short of a required piece: '+miss.slice(0,5).join('; '):'every required piece placed')};},
 must(M){const bad=[];for(const id in M){const R=LSIX.record(id);const keys=new Set(R?R.pieces.map(p=>p.key):[]);M[id].forEach(k=>{if(!keys.has(k))bad.push(id+': '+k);});}
  return{ok:!bad.length,detail:bad.length?'missing: '+bad.join(', '):Object.keys(M).length+' rooms hold what ROOMS.md lists (the columns, the chortens, the card cabinets, the map table, the clocks ...)'};},
 inside(list){let n=0;const bad=[];list.forEach(r=>{if(!placed(r))return;const R=LSIX.record(r.id);R.pieces.forEach(p=>{n++;
   const inn=r.circle?Math.hypot(p.x-r.circle.x,p.z-r.circle.z)<r.circle.r+.05:p.x>r.x0-.05&&p.x<r.x1+.05&&p.z>r.z0-.05&&p.z<r.z1+.05;
   if(!inn||p.y<r.y-.05||p.y>r.y+r.h)bad.push(p.id);});});
  return{ok:n>0&&!bad.length,detail:n+' pieces'+(bad.length?'; '+bad.length+' outside their rooms: '+bad.slice(0,5).join(', '):', each inside its room')};},
 bake(){const n=RM.list.filter(placed).length;return{ok:LSIX.bakeState==='adopted'&&LSIX.computed===0,detail:'the bake '+LSIX.bakeState+'; '+LSIX.fromBake+' of '+n+' rooms from it, '+LSIX.computed+' computed in the page'};}};
LSIX.check=IC;
window.interiorChecks=function(add){RM.check.all(add);
 if(!LSIX.on)return;
 add('the rooms\' required pieces placed (kits/interiors)',IC.required(RM.list));
 add('the rooms hold what ROOMS.md lists',IC.must(MUST));
 add('every piece inside its room',IC.inside(RM.list));
 add('the interiors from the bake (bake_interiors.py)',IC.bake());};
window.interiorNegatives=function(add){RM.check.negatives(add);
 if(!LSIX.on)return;
 add('a room that must hold a piece it lacks',IC.must({'wp.assembly':['xanadu_court_bath_pool']}));
 add('a piece set outside its room',IC.inside([Object.assign({},RM.byId['rp.k0.lost-chapel'],{x1:-50})]));};})();
